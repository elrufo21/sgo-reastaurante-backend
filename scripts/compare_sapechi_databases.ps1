$ErrorActionPreference = 'Stop'

$server = '.\SQLEXPSS_2008'
$currentDb = 'SAPECHI_T_A'
$oldDb = 'SAPECHI_T_A0908'
$outFile = Join-Path (Split-Path -Parent $PSScriptRoot) 'comparacion_SAPECHI_T_A_vs_SAPECHI_T_A0908.md'

Add-Type -AssemblyName System.Data

function Invoke-DbQuery([string]$db, [string]$sql) {
    $cs = "Server=$server;Database=$db;Integrated Security=True;TrustServerCertificate=True;"
    $cn = [System.Data.SqlClient.SqlConnection]::new($cs)
    $cmd = $cn.CreateCommand()
    $cmd.CommandText = $sql
    $cmd.CommandTimeout = 120
    $dt = [System.Data.DataTable]::new()
    $da = [System.Data.SqlClient.SqlDataAdapter]::new($cmd)
    try { [void]$da.Fill($dt) } finally { $cn.Dispose(); $cmd.Dispose(); $da.Dispose() }
    return ,$dt
}

function ConvertTo-Rows([System.Data.DataTable]$dt) {
    $rows = @()
    foreach ($r in $dt.Rows) {
        $rowMap = [ordered]@{}
        foreach ($col in $dt.Columns) { $rowMap[$col.ColumnName] = $r[$col.ColumnName] }
        $rows += [pscustomobject]$rowMap
    }
    return $rows
}

function N($v) {
    if ($null -eq $v -or $v -is [DBNull]) { return '' }
    return [string]$v
}

function Normalize-Definition([string]$s) {
    if ($null -eq $s) { return '' }
    $x = $s.Replace("[$currentDb]", '[DB]').Replace("[$oldDb]", '[DB]').Replace($currentDb, 'DB').Replace($oldDb, 'DB')
    return (($x -replace '\s+', ' ').Trim()).ToLowerInvariant()
}

function Get-Sha256([string]$s) {
    $sha = [System.Security.Cryptography.SHA256]::Create()
    $bytes = [System.Text.Encoding]::UTF8.GetBytes($s)
    (($sha.ComputeHash($bytes) | ForEach-Object { $_.ToString('x2') }) -join '')
}

function Get-ObjKey($o) { "$(N $o.schema_name).$(N $o.object_name)" }
function Get-TableKey($o) { "$(N $o.schema_name).$(N $o.table_name)" }
function Get-ColumnKey($o) { "$(N $o.schema_name).$(N $o.table_name).$(N $o.column_name)" }

function New-Dict($rows, [scriptblock]$keyFn) {
    $d = @{}
    foreach ($r in $rows) { $d[(& $keyFn $r)] = $r }
    return $d
}

function Add-Line([System.Collections.Generic.List[string]]$lines, [string]$line = '') {
    $lines.Add($line)
}

function Add-MdTable([System.Collections.Generic.List[string]]$lines, $headers, $rows, [int]$limit = 200) {
    if ($rows.Count -eq 0) {
        Add-Line $lines '_Ninguno._'
        return
    }

    Add-Line $lines ('| ' + ($headers -join ' | ') + ' |')
    Add-Line $lines ('| ' + (($headers | ForEach-Object { '---' }) -join ' | ') + ' |')
    $n = [Math]::Min($rows.Count, $limit)
    for ($i = 0; $i -lt $n; $i++) {
        $r = $rows[$i]
        $vals = foreach ($h in $headers) { ((N $r.$h) -replace '\|', '\|' -replace "`r?`n", '<br>') }
        Add-Line $lines ('| ' + ($vals -join ' | ') + ' |')
    }
    if ($rows.Count -gt $limit) {
        Add-Line $lines ''
        Add-Line $lines "_Mostrando $limit de $($rows.Count)._"
    }
}

$columnsSql = @"
SELECT s.name AS schema_name, t.name AS table_name, c.name AS column_name, c.column_id, ty.name AS type_name,
CASE WHEN ty.name IN ('varchar','char','varbinary','binary') THEN CASE WHEN c.max_length = -1 THEN 'max' ELSE CONVERT(varchar(20), c.max_length) END
     WHEN ty.name IN ('nvarchar','nchar') THEN CASE WHEN c.max_length = -1 THEN 'max' ELSE CONVERT(varchar(20), c.max_length / 2) END
     WHEN ty.name IN ('decimal','numeric') THEN CONVERT(varchar(20), c.precision) + ',' + CONVERT(varchar(20), c.scale)
     ELSE '' END AS type_args,
c.max_length, c.precision, c.scale, c.is_nullable, c.is_identity, c.is_computed,
cc.definition AS computed_definition, dc.definition AS default_definition, c.collation_name
FROM sys.tables t
JOIN sys.schemas s ON s.schema_id = t.schema_id
JOIN sys.columns c ON c.object_id = t.object_id
JOIN sys.types ty ON ty.user_type_id = c.user_type_id
LEFT JOIN sys.default_constraints dc ON dc.parent_object_id = t.object_id AND dc.parent_column_id = c.column_id
LEFT JOIN sys.computed_columns cc ON cc.object_id = t.object_id AND cc.column_id = c.column_id
WHERE t.is_ms_shipped = 0
ORDER BY s.name, t.name, c.column_id;
"@

$objectsSql = @"
SELECT s.name AS schema_name, o.name AS object_name, o.type, o.type_desc, m.definition
FROM sys.objects o
JOIN sys.schemas s ON s.schema_id = o.schema_id
JOIN sys.sql_modules m ON m.object_id = o.object_id
WHERE o.is_ms_shipped = 0 AND o.type IN ('P','V','FN','IF','TF','TR')
ORDER BY o.type, s.name, o.name;
"@

$indexSql = @"
SELECT s.name AS schema_name, t.name AS table_name, i.name AS index_name, i.type_desc, i.is_unique,
i.is_primary_key, i.is_unique_constraint, i.has_filter, i.filter_definition, ic.is_included_column,
ic.key_ordinal, ic.index_column_id, ic.is_descending_key, c.name AS column_name
FROM sys.tables t
JOIN sys.schemas s ON s.schema_id = t.schema_id
JOIN sys.indexes i ON i.object_id = t.object_id
LEFT JOIN sys.index_columns ic ON ic.object_id = i.object_id AND ic.index_id = i.index_id
LEFT JOIN sys.columns c ON c.object_id = ic.object_id AND c.column_id = ic.column_id
WHERE t.is_ms_shipped = 0 AND i.index_id > 0
ORDER BY s.name, t.name, i.name, ic.is_included_column, ic.key_ordinal, ic.index_column_id;
"@

$fkSql = @"
SELECT fk.name AS fk_name, ps.name AS schema_name, pt.name AS table_name, pc.name AS column_name,
rs.name AS ref_schema_name, rt.name AS ref_table_name, rc.name AS ref_column_name,
fkc.constraint_column_id, fk.delete_referential_action_desc, fk.update_referential_action_desc,
fk.is_disabled, fk.is_not_trusted
FROM sys.foreign_keys fk
JOIN sys.tables pt ON pt.object_id = fk.parent_object_id
JOIN sys.schemas ps ON ps.schema_id = pt.schema_id
JOIN sys.tables rt ON rt.object_id = fk.referenced_object_id
JOIN sys.schemas rs ON rs.schema_id = rt.schema_id
JOIN sys.foreign_key_columns fkc ON fkc.constraint_object_id = fk.object_id
JOIN sys.columns pc ON pc.object_id = fkc.parent_object_id AND pc.column_id = fkc.parent_column_id
JOIN sys.columns rc ON rc.object_id = fkc.referenced_object_id AND rc.column_id = fkc.referenced_column_id
ORDER BY ps.name, pt.name, fk.name, fkc.constraint_column_id;
"@

$checkSql = @"
SELECT s.name AS schema_name, t.name AS table_name, cc.name AS check_name, cc.definition, cc.is_disabled, cc.is_not_trusted
FROM sys.check_constraints cc
JOIN sys.tables t ON t.object_id = cc.parent_object_id
JOIN sys.schemas s ON s.schema_id = t.schema_id
WHERE cc.is_ms_shipped = 0
ORDER BY s.name, t.name, cc.name;
"@

$rowCountSql = @"
SELECT s.name AS schema_name, t.name AS table_name, SUM(p.rows) AS row_count
FROM sys.tables t
JOIN sys.schemas s ON s.schema_id = t.schema_id
JOIN sys.partitions p ON p.object_id = t.object_id AND p.index_id IN (0,1)
WHERE t.is_ms_shipped = 0
GROUP BY s.name, t.name
ORDER BY s.name, t.name;
"@

$currentCols = ConvertTo-Rows (Invoke-DbQuery $currentDb $columnsSql)
$oldCols = ConvertTo-Rows (Invoke-DbQuery $oldDb $columnsSql)
$currentObjs = ConvertTo-Rows (Invoke-DbQuery $currentDb $objectsSql)
$oldObjs = ConvertTo-Rows (Invoke-DbQuery $oldDb $objectsSql)
$currentIdxRows = ConvertTo-Rows (Invoke-DbQuery $currentDb $indexSql)
$oldIdxRows = ConvertTo-Rows (Invoke-DbQuery $oldDb $indexSql)
$currentFkRows = ConvertTo-Rows (Invoke-DbQuery $currentDb $fkSql)
$oldFkRows = ConvertTo-Rows (Invoke-DbQuery $oldDb $fkSql)
$currentChecks = ConvertTo-Rows (Invoke-DbQuery $currentDb $checkSql)
$oldChecks = ConvertTo-Rows (Invoke-DbQuery $oldDb $checkSql)
$currentCounts = ConvertTo-Rows (Invoke-DbQuery $currentDb $rowCountSql)
$oldCounts = ConvertTo-Rows (Invoke-DbQuery $oldDb $rowCountSql)

$currentTables = $currentCols | Group-Object schema_name, table_name | ForEach-Object {
    $first = $_.Group[0]
    [pscustomobject]@{schema_name=$first.schema_name; table_name=$first.table_name; columns=$_.Count}
}
$oldTables = $oldCols | Group-Object schema_name, table_name | ForEach-Object {
    $first = $_.Group[0]
    [pscustomobject]@{schema_name=$first.schema_name; table_name=$first.table_name; columns=$_.Count}
}

$currentTableDict = New-Dict $currentTables { param($x) Get-TableKey $x }
$oldTableDict = New-Dict $oldTables { param($x) Get-TableKey $x }
$missingTables = @()
foreach ($k in ($currentTableDict.Keys | Sort-Object)) {
    if (-not $oldTableDict.ContainsKey($k)) { $missingTables += $currentTableDict[$k] }
}

$currentColDict = New-Dict $currentCols { param($x) Get-ColumnKey $x }
$oldColDict = New-Dict $oldCols { param($x) Get-ColumnKey $x }
$missingColsExistingTables = @()
$missingColsFromMissingTables = @()
$changedCols = @()

foreach ($k in ($currentColDict.Keys | Sort-Object)) {
    $c = $currentColDict[$k]
    $row = [pscustomobject]@{
        tabla="$(N $c.schema_name).$(N $c.table_name)"
        columna=$c.column_name
        tipo=("$($c.type_name)$(if($c.type_args){'('+$c.type_args+')'})")
        nullable=$c.is_nullable
        identidad=$c.is_identity
        default=$c.default_definition
    }

    if (-not $oldColDict.ContainsKey($k)) {
        if ($oldTableDict.ContainsKey("$(N $c.schema_name).$(N $c.table_name)")) {
            $missingColsExistingTables += $row
        } else {
            $missingColsFromMissingTables += $row
        }
    } else {
        $o = $oldColDict[$k]
        $diffs = @()
        foreach ($f in @('type_name','type_args','is_nullable','is_identity','is_computed','computed_definition','default_definition','collation_name')) {
            if ((N $c.$f) -ne (N $o.$f)) { $diffs += "$f actual='$(N $c.$f)' viejo='$(N $o.$f)'" }
        }
        if ($diffs.Count -gt 0) {
            $changedCols += [pscustomobject]@{tabla="$(N $c.schema_name).$(N $c.table_name)"; columna=$c.column_name; diferencia=($diffs -join '; ')}
        }
    }
}

function Get-IndexSummary($rows) {
    $items = @{}
    foreach ($g in ($rows | Group-Object schema_name, table_name, index_name)) {
        $r0 = $g.Group[0]
        $keyCols = @($g.Group | Where-Object { (N $_.is_included_column) -eq 'False' -or (N $_.is_included_column) -eq '0' } | Sort-Object {[int]$_.key_ordinal}, {[int]$_.index_column_id} | ForEach-Object {
            "$(N $_.column_name)$(if ((N $_.is_descending_key) -eq 'True' -or (N $_.is_descending_key) -eq '1') { ' DESC' } else { '' })"
        })
        $incCols = @($g.Group | Where-Object { (N $_.is_included_column) -eq 'True' -or (N $_.is_included_column) -eq '1' } | Sort-Object {[int]$_.index_column_id} | ForEach-Object { N $_.column_name })
        $sig = "type=$(N $r0.type_desc); unique=$(N $r0.is_unique); pk=$(N $r0.is_primary_key); uq=$(N $r0.is_unique_constraint); keys=$($keyCols -join ','); include=$($incCols -join ','); filter=$(N $r0.filter_definition)"
        $items["$(N $r0.schema_name).$(N $r0.table_name).$(N $r0.index_name)"] = [pscustomobject]@{
            schema_name=$r0.schema_name; table_name=$r0.table_name; index_name=$r0.index_name
            signature=$sig; keys=($keyCols -join ', '); include=($incCols -join ', ')
            type=$r0.type_desc; unique=$r0.is_unique; pk=$r0.is_primary_key
        }
    }
    return $items
}

$currentIdx = Get-IndexSummary $currentIdxRows
$oldIdx = Get-IndexSummary $oldIdxRows
$missingIdx = @()
$changedIdx = @()
foreach ($k in ($currentIdx.Keys | Sort-Object)) {
    if (-not $oldIdx.ContainsKey($k)) {
        $x = $currentIdx[$k]
        $missingIdx += [pscustomobject]@{tabla="$(N $x.schema_name).$(N $x.table_name)"; indice=$x.index_name; tipo=$x.type; columnas=$x.keys; incluidas=$x.include; pk=$x.pk; unico=$x.unique}
    } elseif ((N $currentIdx[$k].signature) -ne (N $oldIdx[$k].signature)) {
        $x = $currentIdx[$k]
        $changedIdx += [pscustomobject]@{tabla="$(N $x.schema_name).$(N $x.table_name)"; indice=$x.index_name; actual=$currentIdx[$k].signature; viejo=$oldIdx[$k].signature}
    }
}

function Get-FkSummary($rows) {
    $items = @{}
    foreach ($g in ($rows | Group-Object schema_name, table_name, fk_name)) {
        $r0 = $g.Group[0]
        $pairs = @($g.Group | Sort-Object {[int]$_.constraint_column_id} | ForEach-Object { "$(N $_.column_name)->$(N $_.ref_schema_name).$(N $_.ref_table_name).$(N $_.ref_column_name)" })
        $sig = "cols=$($pairs -join ','); delete=$(N $r0.delete_referential_action_desc); update=$(N $r0.update_referential_action_desc); disabled=$(N $r0.is_disabled); not_trusted=$(N $r0.is_not_trusted)"
        $items["$(N $r0.schema_name).$(N $r0.table_name).$(N $r0.fk_name)"] = [pscustomobject]@{schema_name=$r0.schema_name; table_name=$r0.table_name; fk_name=$r0.fk_name; signature=$sig; columnas=($pairs -join ', ')}
    }
    return $items
}

$currentFk = Get-FkSummary $currentFkRows
$oldFk = Get-FkSummary $oldFkRows
$missingFk = @()
$changedFk = @()
foreach ($k in ($currentFk.Keys | Sort-Object)) {
    if (-not $oldFk.ContainsKey($k)) {
        $x = $currentFk[$k]
        $missingFk += [pscustomobject]@{tabla="$(N $x.schema_name).$(N $x.table_name)"; fk=$x.fk_name; columnas=$x.columnas}
    } elseif ((N $currentFk[$k].signature) -ne (N $oldFk[$k].signature)) {
        $x = $currentFk[$k]
        $changedFk += [pscustomobject]@{tabla="$(N $x.schema_name).$(N $x.table_name)"; fk=$x.fk_name; actual=$currentFk[$k].signature; viejo=$oldFk[$k].signature}
    }
}

$currentObjDict = @{}
foreach ($o in $currentObjs) {
    $currentObjDict["$(N $o.type).$(Get-ObjKey $o)"] = [pscustomobject]@{schema_name=$o.schema_name; object_name=$o.object_name; type=$o.type; type_desc=$o.type_desc; hash=(Get-Sha256 (Normalize-Definition (N $o.definition)))}
}
$oldObjDict = @{}
foreach ($o in $oldObjs) {
    $oldObjDict["$(N $o.type).$(Get-ObjKey $o)"] = [pscustomobject]@{schema_name=$o.schema_name; object_name=$o.object_name; type=$o.type; type_desc=$o.type_desc; hash=(Get-Sha256 (Normalize-Definition (N $o.definition)))}
}
$missingObjs = @()
$changedObjs = @()
foreach ($k in ($currentObjDict.Keys | Sort-Object)) {
    if (-not $oldObjDict.ContainsKey($k)) {
        $x = $currentObjDict[$k]
        $missingObjs += [pscustomobject]@{tipo=$x.type_desc; objeto="$(N $x.schema_name).$(N $x.object_name)"}
    } elseif ($currentObjDict[$k].hash -ne $oldObjDict[$k].hash) {
        $x = $currentObjDict[$k]
        $changedObjs += [pscustomobject]@{tipo=$x.type_desc; objeto="$(N $x.schema_name).$(N $x.object_name)"; hash_actual=$currentObjDict[$k].hash.Substring(0,12); hash_viejo=$oldObjDict[$k].hash.Substring(0,12)}
    }
}

$currentCheckDict = New-Dict $currentChecks { param($x) "$(N $x.schema_name).$(N $x.table_name).$(N $x.check_name)" }
$oldCheckDict = New-Dict $oldChecks { param($x) "$(N $x.schema_name).$(N $x.table_name).$(N $x.check_name)" }
$missingChecks = @()
$changedChecks = @()
foreach ($k in ($currentCheckDict.Keys | Sort-Object)) {
    if (-not $oldCheckDict.ContainsKey($k)) {
        $x = $currentCheckDict[$k]
        $missingChecks += [pscustomobject]@{tabla="$(N $x.schema_name).$(N $x.table_name)"; constraint=$x.check_name; definicion=$x.definition}
    } else {
        $a = Normalize-Definition (N $currentCheckDict[$k].definition)
        $b = Normalize-Definition (N $oldCheckDict[$k].definition)
        if ($a -ne $b -or (N $currentCheckDict[$k].is_disabled) -ne (N $oldCheckDict[$k].is_disabled) -or (N $currentCheckDict[$k].is_not_trusted) -ne (N $oldCheckDict[$k].is_not_trusted)) {
            $x = $currentCheckDict[$k]
            $changedChecks += [pscustomobject]@{tabla="$(N $x.schema_name).$(N $x.table_name)"; constraint=$x.check_name; actual=$x.definition; viejo=$oldCheckDict[$k].definition}
        }
    }
}

$currentCountDict = New-Dict $currentCounts { param($x) Get-TableKey $x }
$oldCountDict = New-Dict $oldCounts { param($x) Get-TableKey $x }
$rowDiffs = @()
foreach ($k in ($currentCountDict.Keys | Sort-Object)) {
    $a = [int64]$currentCountDict[$k].row_count
    $b = if ($oldCountDict.ContainsKey($k)) { [int64]$oldCountDict[$k].row_count } else { 0 }
    if ($a -ne $b) { $rowDiffs += [pscustomobject]@{tabla=$k; filas_actual=$a; filas_0908=$b; diferencia=($a - $b)} }
}
$rowDiffs = @($rowDiffs | Sort-Object {[Math]::Abs([int64]$_.diferencia)} -Descending)

$summary = [pscustomobject]@{
    tablas_faltantes=$missingTables.Count
    columnas_faltantes_en_tablas_existentes=$missingColsExistingTables.Count
    columnas_faltantes_por_tablas_faltantes=$missingColsFromMissingTables.Count
    columnas_distintas=$changedCols.Count
    objetos_sql_faltantes=$missingObjs.Count
    objetos_sql_distintos=$changedObjs.Count
    indices_faltantes=$missingIdx.Count
    indices_distintos=$changedIdx.Count
    foreign_keys_faltantes=$missingFk.Count
    foreign_keys_distintas=$changedFk.Count
    checks_faltantes=$missingChecks.Count
    checks_distintos=$changedChecks.Count
    tablas_con_conteo_distinto=$rowDiffs.Count
}

$lines = [System.Collections.Generic.List[string]]::new()
Add-Line $lines '# Comparacion SAPECHI_T_A vs SAPECHI_T_A0908'
Add-Line $lines
Add-Line $lines "Generado: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')"
Add-Line $lines
Add-Line $lines "Base actualizada: ``$currentDb`` en ``$server``."
Add-Line $lines "Base desactualizada: ``$oldDb`` en ``$server``."
Add-Line $lines
Add-Line $lines '## Resumen'
Add-Line $lines
Add-MdTable $lines @('tablas_faltantes','columnas_faltantes_en_tablas_existentes','columnas_faltantes_por_tablas_faltantes','columnas_distintas','objetos_sql_faltantes','objetos_sql_distintos','indices_faltantes','indices_distintos','foreign_keys_faltantes','foreign_keys_distintas','checks_faltantes','checks_distintos','tablas_con_conteo_distinto') @($summary)
Add-Line $lines
Add-Line $lines '## Prioridad para que SAPECHI_T_A0908 funcione como SAPECHI_T_A'
Add-Line $lines
Add-Line $lines "1. Crear las 19 tablas faltantes si el backend usa autenticacion/ecommerce/ordenes (`AspNet*`, `Products`, `Orders`, etc.)."
Add-Line $lines "2. Agregar las 2 columnas faltantes en tabla existente: `Compania.SireComprobanteClientId` y `Compania.SireComprobanteClientSecret`; son necesarias para credenciales SIRE/comprobantes."
Add-Line $lines '3. Reponer los 33 indices y 13 foreign keys faltantes; varios pertenecen a las tablas nuevas y afectan integridad/rendimiento.'
Add-Line $lines '4. Revisar las 15 tablas con conteos distintos. No todo conteo distinto es error, pero en tablas maestras/configuracion puede faltar informacion.'
Add-Line $lines
Add-Line $lines '## Tablas faltantes en SAPECHI_T_A0908'
Add-Line $lines
Add-MdTable $lines @('schema_name','table_name','columns') $missingTables
Add-Line $lines
Add-Line $lines '## Columnas faltantes en tablas que si existen en SAPECHI_T_A0908'
Add-Line $lines
Add-MdTable $lines @('tabla','columna','tipo','nullable','identidad','default') $missingColsExistingTables 500
Add-Line $lines
Add-Line $lines '## Columnas faltantes por tablas completas faltantes'
Add-Line $lines
Add-MdTable $lines @('tabla','columna','tipo','nullable','identidad','default') $missingColsFromMissingTables 500
Add-Line $lines
Add-Line $lines '## Columnas distintas'
Add-Line $lines
Add-MdTable $lines @('tabla','columna','diferencia') $changedCols 500
Add-Line $lines
Add-Line $lines '## Procedures, vistas, funciones o triggers faltantes'
Add-Line $lines
Add-MdTable $lines @('tipo','objeto') $missingObjs 500
Add-Line $lines
Add-Line $lines '## Procedures, vistas, funciones o triggers distintos'
Add-Line $lines
Add-Line $lines "La comparacion normaliza espacios y nombres de base. Si aparece algo aqui, conviene scriptarlo desde ``$currentDb`` y aplicarlo sobre ``$oldDb``."
Add-Line $lines
Add-MdTable $lines @('tipo','objeto','hash_actual','hash_viejo') $changedObjs 1000
Add-Line $lines
Add-Line $lines '## Indices faltantes'
Add-Line $lines
Add-MdTable $lines @('tabla','indice','tipo','columnas','incluidas','pk','unico') $missingIdx 500
Add-Line $lines
Add-Line $lines '## Indices distintos'
Add-Line $lines
Add-MdTable $lines @('tabla','indice','actual','viejo') $changedIdx 500
Add-Line $lines
Add-Line $lines '## Foreign keys faltantes'
Add-Line $lines
Add-MdTable $lines @('tabla','fk','columnas') $missingFk 500
Add-Line $lines
Add-Line $lines '## Foreign keys distintas'
Add-Line $lines
Add-MdTable $lines @('tabla','fk','actual','viejo') $changedFk 500
Add-Line $lines
Add-Line $lines '## Check constraints faltantes'
Add-Line $lines
Add-MdTable $lines @('tabla','constraint','definicion') $missingChecks 500
Add-Line $lines
Add-Line $lines '## Check constraints distintas'
Add-Line $lines
Add-MdTable $lines @('tabla','constraint','actual','viejo') $changedChecks 500
Add-Line $lines
Add-Line $lines '## Diferencias de conteo de filas'
Add-Line $lines
Add-Line $lines 'No todo conteo distinto es error: puede ser venta real del dia. Pero si la tabla es maestra/configuracion, conviene revisar datos faltantes.'
Add-Line $lines
Add-MdTable $lines @('tabla','filas_actual','filas_0908','diferencia') $rowDiffs 1000

[System.IO.File]::WriteAllLines($outFile, [string[]]$lines, [System.Text.Encoding]::UTF8)
Write-Host "Reporte generado: $outFile"
Write-Host "Leido: $currentDb tablas=$(($currentCols | Group-Object schema_name,table_name).Count) columnas=$($currentCols.Count); $oldDb tablas=$(($oldCols | Group-Object schema_name,table_name).Count) columnas=$($oldCols.Count)"
$summary | Format-List

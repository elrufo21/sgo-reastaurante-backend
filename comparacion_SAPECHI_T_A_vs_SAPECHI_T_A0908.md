# Comparacion SAPECHI_T_A vs SAPECHI_T_A0908

Generado: 2026-08-09 11:45:12

Base actualizada: `SAPECHI_T_A` en `.\SQLEXPSS_2008`.
Base desactualizada: `SAPECHI_T_A0908` en `.\SQLEXPSS_2008`.

## Resumen

| tablas_faltantes | columnas_faltantes_en_tablas_existentes | columnas_faltantes_por_tablas_faltantes | columnas_distintas | objetos_sql_faltantes | objetos_sql_distintos | indices_faltantes | indices_distintos | foreign_keys_faltantes | foreign_keys_distintas | checks_faltantes | checks_distintos | tablas_con_conteo_distinto |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 19 | 2 | 158 | 0 | 0 | 0 | 33 | 0 | 13 | 0 | 0 | 0 | 15 |

## Prioridad para que SAPECHI_T_A0908 funcione como SAPECHI_T_A

1. Crear las 19 tablas faltantes si el backend usa autenticacion/ecommerce/ordenes (AspNet*, Products, Orders, etc.).
2. Agregar las 2 columnas faltantes en tabla existente: Compania.SireComprobanteClientId y Compania.SireComprobanteClientSecret; son necesarias para credenciales SIRE/comprobantes.
3. Reponer los 33 indices y 13 foreign keys faltantes; varios pertenecen a las tablas nuevas y afectan integridad/rendimiento.
4. Revisar las 15 tablas con conteos distintos. No todo conteo distinto es error, pero en tablas maestras/configuracion puede faltar informacion.

## Tablas faltantes en SAPECHI_T_A0908

| schema_name | table_name | columns |
| --- | --- | --- |
| dbo | __EFMigrationsHistory | 2 |
| dbo | Addresses | 11 |
| dbo | AspNetRoleClaims | 4 |
| dbo | AspNetRoles | 4 |
| dbo | AspNetUserClaims | 4 |
| dbo | AspNetUserLogins | 4 |
| dbo | AspNetUserRoles | 2 |
| dbo | AspNetUsers | 20 |
| dbo | AspNetUserTokens | 4 |
| dbo | Categories | 6 |
| dbo | Countries | 8 |
| dbo | Images | 8 |
| dbo | OrderAddresses | 11 |
| dbo | OrderItems | 12 |
| dbo | Orders | 16 |
| dbo | Products | 13 |
| dbo | Reviews | 9 |
| dbo | ShoppingCartItems | 14 |
| dbo | ShoppingCarts | 6 |

## Columnas faltantes en tablas que si existen en SAPECHI_T_A0908

| tabla | columna | tipo | nullable | identidad | default |
| --- | --- | --- | --- | --- | --- |
| dbo.Compania | SireComprobanteClientId | varchar(250) | True | False |  |
| dbo.Compania | SireComprobanteClientSecret | varchar(500) | True | False |  |

## Columnas faltantes por tablas completas faltantes

| tabla | columna | tipo | nullable | identidad | default |
| --- | --- | --- | --- | --- | --- |
| dbo.__EFMigrationsHistory | MigrationId | nvarchar(150) | False | False |  |
| dbo.__EFMigrationsHistory | ProductVersion | nvarchar(32) | False | False |  |
| dbo.Addresses | Ciudad | nvarchar(max) | True | False |  |
| dbo.Addresses | CodigoPostal | nvarchar(max) | True | False |  |
| dbo.Addresses | CreatedBy | nvarchar(max) | True | False |  |
| dbo.Addresses | CreatedDate | datetime2 | True | False |  |
| dbo.Addresses | Departamento | nvarchar(max) | True | False |  |
| dbo.Addresses | Direccion | nvarchar(max) | True | False |  |
| dbo.Addresses | Id | int | False | True |  |
| dbo.Addresses | LastModifiedBy | nvarchar(max) | True | False |  |
| dbo.Addresses | LastModifiedDate | datetime2 | True | False |  |
| dbo.Addresses | Pais | nvarchar(max) | True | False |  |
| dbo.Addresses | Username | nvarchar(max) | True | False |  |
| dbo.AspNetRoleClaims | ClaimType | nvarchar(max) | True | False |  |
| dbo.AspNetRoleClaims | ClaimValue | nvarchar(max) | True | False |  |
| dbo.AspNetRoleClaims | Id | int | False | True |  |
| dbo.AspNetRoleClaims | RoleId | nvarchar(36) | False | False |  |
| dbo.AspNetRoles | ConcurrencyStamp | nvarchar(max) | True | False |  |
| dbo.AspNetRoles | Id | nvarchar(36) | False | False |  |
| dbo.AspNetRoles | Name | nvarchar(256) | True | False |  |
| dbo.AspNetRoles | NormalizedName | nvarchar(90) | True | False |  |
| dbo.AspNetUserClaims | ClaimType | nvarchar(max) | True | False |  |
| dbo.AspNetUserClaims | ClaimValue | nvarchar(max) | True | False |  |
| dbo.AspNetUserClaims | Id | int | False | True |  |
| dbo.AspNetUserClaims | UserId | nvarchar(36) | False | False |  |
| dbo.AspNetUserLogins | LoginProvider | nvarchar(450) | False | False |  |
| dbo.AspNetUserLogins | ProviderDisplayName | nvarchar(max) | True | False |  |
| dbo.AspNetUserLogins | ProviderKey | nvarchar(450) | False | False |  |
| dbo.AspNetUserLogins | UserId | nvarchar(36) | False | False |  |
| dbo.AspNetUserRoles | RoleId | nvarchar(36) | False | False |  |
| dbo.AspNetUserRoles | UserId | nvarchar(36) | False | False |  |
| dbo.AspNetUsers | AccessFailedCount | int | False | False |  |
| dbo.AspNetUsers | Apellido | nvarchar(max) | True | False |  |
| dbo.AspNetUsers | AvatarUrl | nvarchar(max) | True | False |  |
| dbo.AspNetUsers | ConcurrencyStamp | nvarchar(max) | True | False |  |
| dbo.AspNetUsers | Email | nvarchar(256) | True | False |  |
| dbo.AspNetUsers | EmailConfirmed | bit | False | False |  |
| dbo.AspNetUsers | Id | nvarchar(36) | False | False |  |
| dbo.AspNetUsers | IsActive | bit | False | False |  |
| dbo.AspNetUsers | LockoutEnabled | bit | False | False |  |
| dbo.AspNetUsers | LockoutEnd | datetimeoffset | True | False |  |
| dbo.AspNetUsers | Nombre | nvarchar(max) | True | False |  |
| dbo.AspNetUsers | NormalizedEmail | nvarchar(256) | True | False |  |
| dbo.AspNetUsers | NormalizedUserName | nvarchar(90) | True | False |  |
| dbo.AspNetUsers | PasswordHash | nvarchar(max) | True | False |  |
| dbo.AspNetUsers | PhoneNumber | nvarchar(max) | True | False |  |
| dbo.AspNetUsers | PhoneNumberConfirmed | bit | False | False |  |
| dbo.AspNetUsers | SecurityStamp | nvarchar(max) | True | False |  |
| dbo.AspNetUsers | Telefono | nvarchar(max) | True | False |  |
| dbo.AspNetUsers | TwoFactorEnabled | bit | False | False |  |
| dbo.AspNetUsers | UserName | nvarchar(256) | True | False |  |
| dbo.AspNetUserTokens | LoginProvider | nvarchar(450) | False | False |  |
| dbo.AspNetUserTokens | Name | nvarchar(450) | False | False |  |
| dbo.AspNetUserTokens | UserId | nvarchar(36) | False | False |  |
| dbo.AspNetUserTokens | Value | nvarchar(max) | True | False |  |
| dbo.Categories | CreatedBy | nvarchar(max) | True | False |  |
| dbo.Categories | CreatedDate | datetime2 | True | False |  |
| dbo.Categories | Id | int | False | True |  |
| dbo.Categories | LastModifiedBy | nvarchar(max) | True | False |  |
| dbo.Categories | LastModifiedDate | datetime2 | True | False |  |
| dbo.Categories | Nombre | nvarchar(100) | True | False |  |
| dbo.Countries | CreatedBy | nvarchar(max) | True | False |  |
| dbo.Countries | CreatedDate | datetime2 | True | False |  |
| dbo.Countries | Id | int | False | True |  |
| dbo.Countries | Iso2 | nvarchar(max) | True | False |  |
| dbo.Countries | Iso3 | nvarchar(max) | True | False |  |
| dbo.Countries | LastModifiedBy | nvarchar(max) | True | False |  |
| dbo.Countries | LastModifiedDate | datetime2 | True | False |  |
| dbo.Countries | Name | nvarchar(max) | True | False |  |
| dbo.Images | CreatedBy | nvarchar(max) | True | False |  |
| dbo.Images | CreatedDate | datetime2 | True | False |  |
| dbo.Images | Id | int | False | True |  |
| dbo.Images | LastModifiedBy | nvarchar(max) | True | False |  |
| dbo.Images | LastModifiedDate | datetime2 | True | False |  |
| dbo.Images | ProductId | int | False | False |  |
| dbo.Images | PublicCode | nvarchar(max) | True | False |  |
| dbo.Images | Url | nvarchar(4000) | True | False |  |
| dbo.OrderAddresses | Ciudad | nvarchar(max) | True | False |  |
| dbo.OrderAddresses | CodigoPostal | nvarchar(max) | True | False |  |
| dbo.OrderAddresses | CreatedBy | nvarchar(max) | True | False |  |
| dbo.OrderAddresses | CreatedDate | datetime2 | True | False |  |
| dbo.OrderAddresses | Departamento | nvarchar(max) | True | False |  |
| dbo.OrderAddresses | Direccion | nvarchar(max) | True | False |  |
| dbo.OrderAddresses | Id | int | False | True |  |
| dbo.OrderAddresses | LastModifiedBy | nvarchar(max) | True | False |  |
| dbo.OrderAddresses | LastModifiedDate | datetime2 | True | False |  |
| dbo.OrderAddresses | Pais | nvarchar(max) | True | False |  |
| dbo.OrderAddresses | Username | nvarchar(max) | True | False |  |
| dbo.OrderItems | Cantidad | int | False | False |  |
| dbo.OrderItems | CreatedBy | nvarchar(max) | True | False |  |
| dbo.OrderItems | CreatedDate | datetime2 | True | False |  |
| dbo.OrderItems | Id | int | False | True |  |
| dbo.OrderItems | ImagenUrl | nvarchar(max) | True | False |  |
| dbo.OrderItems | LastModifiedBy | nvarchar(max) | True | False |  |
| dbo.OrderItems | LastModifiedDate | datetime2 | True | False |  |
| dbo.OrderItems | OrderId | int | False | False |  |
| dbo.OrderItems | Precio | decimal(10,2) | False | False |  |
| dbo.OrderItems | ProductId | int | False | False |  |
| dbo.OrderItems | ProductItemId | int | False | False |  |
| dbo.OrderItems | ProductNombre | nvarchar(max) | True | False |  |
| dbo.Orders | ClientSecret | nvarchar(max) | True | False |  |
| dbo.Orders | CompradorNombre | nvarchar(max) | True | False |  |
| dbo.Orders | CompradorUsername | nvarchar(max) | True | False |  |
| dbo.Orders | CreatedBy | nvarchar(max) | True | False |  |
| dbo.Orders | CreatedDate | datetime2 | True | False |  |
| dbo.Orders | Id | int | False | True |  |
| dbo.Orders | Impuesto | decimal(10,2) | False | False |  |
| dbo.Orders | LastModifiedBy | nvarchar(max) | True | False |  |
| dbo.Orders | LastModifiedDate | datetime2 | True | False |  |
| dbo.Orders | OrderAddressId | int | True | False |  |
| dbo.Orders | PaymentIntentId | nvarchar(max) | True | False |  |
| dbo.Orders | PrecioEnvio | decimal(10,2) | False | False |  |
| dbo.Orders | Status | int | False | False |  |
| dbo.Orders | StripeApiKey | nvarchar(max) | True | False |  |
| dbo.Orders | Subtotal | decimal(10,2) | False | False |  |
| dbo.Orders | Total | decimal(10,2) | False | False |  |
| dbo.Products | CategoryId | int | False | False |  |
| dbo.Products | CreatedBy | nvarchar(max) | True | False |  |
| dbo.Products | CreatedDate | datetime2 | True | False |  |
| dbo.Products | Descripcion | nvarchar(4000) | True | False |  |
| dbo.Products | Id | int | False | True |  |
| dbo.Products | LastModifiedBy | nvarchar(max) | True | False |  |
| dbo.Products | LastModifiedDate | datetime2 | True | False |  |
| dbo.Products | Nombre | nvarchar(100) | True | False |  |
| dbo.Products | Precio | decimal(10,2) | False | False |  |
| dbo.Products | Rating | int | False | False |  |
| dbo.Products | Status | int | False | False |  |
| dbo.Products | Stock | int | False | False |  |
| dbo.Products | Vendedor | nvarchar(100) | True | False |  |
| dbo.Reviews | Comentario | nvarchar(4000) | True | False |  |
| dbo.Reviews | CreatedBy | nvarchar(max) | True | False |  |
| dbo.Reviews | CreatedDate | datetime2 | True | False |  |
| dbo.Reviews | Id | int | False | True |  |
| dbo.Reviews | LastModifiedBy | nvarchar(max) | True | False |  |
| dbo.Reviews | LastModifiedDate | datetime2 | True | False |  |
| dbo.Reviews | Nombre | nvarchar(100) | True | False |  |
| dbo.Reviews | ProductId | int | False | False |  |
| dbo.Reviews | Rating | int | False | False |  |
| dbo.ShoppingCartItems | Cantidad | int | False | False |  |
| dbo.ShoppingCartItems | Categoria | nvarchar(max) | True | False |  |
| dbo.ShoppingCartItems | CreatedBy | nvarchar(max) | True | False |  |
| dbo.ShoppingCartItems | CreatedDate | datetime2 | True | False |  |
| dbo.ShoppingCartItems | Id | int | False | True |  |
| dbo.ShoppingCartItems | Imagen | nvarchar(max) | True | False |  |
| dbo.ShoppingCartItems | LastModifiedBy | nvarchar(max) | True | False |  |
| dbo.ShoppingCartItems | LastModifiedDate | datetime2 | True | False |  |
| dbo.ShoppingCartItems | Precio | decimal(10,2) | False | False |  |
| dbo.ShoppingCartItems | ProductId | int | False | False |  |
| dbo.ShoppingCartItems | Producto | nvarchar(max) | True | False |  |
| dbo.ShoppingCartItems | ShoppingCartId | int | False | False |  |
| dbo.ShoppingCartItems | ShoppingCartMasterId | uniqueidentifier | True | False |  |
| dbo.ShoppingCartItems | Stock | int | False | False |  |
| dbo.ShoppingCarts | CreatedBy | nvarchar(max) | True | False |  |
| dbo.ShoppingCarts | CreatedDate | datetime2 | True | False |  |
| dbo.ShoppingCarts | Id | int | False | True |  |
| dbo.ShoppingCarts | LastModifiedBy | nvarchar(max) | True | False |  |
| dbo.ShoppingCarts | LastModifiedDate | datetime2 | True | False |  |
| dbo.ShoppingCarts | ShoppingCartMasterId | uniqueidentifier | True | False |  |

## Columnas distintas

_Ninguno._

## Procedures, vistas, funciones o triggers faltantes

_Ninguno._

## Procedures, vistas, funciones o triggers distintos

La comparacion normaliza espacios y nombres de base. Si aparece algo aqui, conviene scriptarlo desde `SAPECHI_T_A` y aplicarlo sobre `SAPECHI_T_A0908`.

_Ninguno._

## Indices faltantes

| tabla | indice | tipo | columnas | incluidas | pk | unico |
| --- | --- | --- | --- | --- | --- | --- |
| dbo.__EFMigrationsHistory | PK___EFMigrationsHistory | CLUSTERED | MigrationId |  | True | True |
| dbo.Addresses | PK_Addresses | CLUSTERED | Id |  | True | True |
| dbo.AspNetRoleClaims | IX_AspNetRoleClaims_RoleId | NONCLUSTERED | RoleId |  | False | False |
| dbo.AspNetRoleClaims | PK_AspNetRoleClaims | CLUSTERED | Id |  | True | True |
| dbo.AspNetRoles | PK_AspNetRoles | CLUSTERED | Id |  | True | True |
| dbo.AspNetRoles | RoleNameIndex | NONCLUSTERED | NormalizedName |  | False | True |
| dbo.AspNetUserClaims | IX_AspNetUserClaims_UserId | NONCLUSTERED | UserId |  | False | False |
| dbo.AspNetUserClaims | PK_AspNetUserClaims | CLUSTERED | Id |  | True | True |
| dbo.AspNetUserLogins | IX_AspNetUserLogins_UserId | NONCLUSTERED | UserId |  | False | False |
| dbo.AspNetUserLogins | PK_AspNetUserLogins | CLUSTERED | LoginProvider, ProviderKey |  | True | True |
| dbo.AspNetUserRoles | IX_AspNetUserRoles_RoleId | NONCLUSTERED | RoleId |  | False | False |
| dbo.AspNetUserRoles | PK_AspNetUserRoles | CLUSTERED | UserId, RoleId |  | True | True |
| dbo.AspNetUsers | EmailIndex | NONCLUSTERED | NormalizedEmail |  | False | False |
| dbo.AspNetUsers | PK_AspNetUsers | CLUSTERED | Id |  | True | True |
| dbo.AspNetUsers | UserNameIndex | NONCLUSTERED | NormalizedUserName |  | False | True |
| dbo.AspNetUserTokens | PK_AspNetUserTokens | CLUSTERED | UserId, LoginProvider, Name |  | True | True |
| dbo.Categories | PK_Categories | CLUSTERED | Id |  | True | True |
| dbo.Countries | PK_Countries | CLUSTERED | Id |  | True | True |
| dbo.Images | IX_Images_ProductId | NONCLUSTERED | ProductId |  | False | False |
| dbo.Images | PK_Images | CLUSTERED | Id |  | True | True |
| dbo.OrderAddresses | PK_OrderAddresses | CLUSTERED | Id |  | True | True |
| dbo.OrderItems | IX_OrderItems_OrderId | NONCLUSTERED | OrderId |  | False | False |
| dbo.OrderItems | IX_OrderItems_ProductId | NONCLUSTERED | ProductId |  | False | False |
| dbo.OrderItems | PK_OrderItems | CLUSTERED | Id |  | True | True |
| dbo.Orders | IX_Orders_OrderAddressId | NONCLUSTERED | OrderAddressId |  | False | False |
| dbo.Orders | PK_Orders | CLUSTERED | Id |  | True | True |
| dbo.Products | IX_Products_CategoryId | NONCLUSTERED | CategoryId |  | False | False |
| dbo.Products | PK_Products | CLUSTERED | Id |  | True | True |
| dbo.Reviews | IX_Reviews_ProductId | NONCLUSTERED | ProductId |  | False | False |
| dbo.Reviews | PK_Reviews | CLUSTERED | Id |  | True | True |
| dbo.ShoppingCartItems | IX_ShoppingCartItems_ShoppingCartId | NONCLUSTERED | ShoppingCartId |  | False | False |
| dbo.ShoppingCartItems | PK_ShoppingCartItems | CLUSTERED | Id |  | True | True |
| dbo.ShoppingCarts | PK_ShoppingCarts | CLUSTERED | Id |  | True | True |

## Indices distintos

_Ninguno._

## Foreign keys faltantes

| tabla | fk | columnas |
| --- | --- | --- |
| dbo.AspNetRoleClaims | FK_AspNetRoleClaims_AspNetRoles_RoleId | RoleId->dbo.AspNetRoles.Id |
| dbo.AspNetUserClaims | FK_AspNetUserClaims_AspNetUsers_UserId | UserId->dbo.AspNetUsers.Id |
| dbo.AspNetUserLogins | FK_AspNetUserLogins_AspNetUsers_UserId | UserId->dbo.AspNetUsers.Id |
| dbo.AspNetUserRoles | FK_AspNetUserRoles_AspNetRoles_RoleId | RoleId->dbo.AspNetRoles.Id |
| dbo.AspNetUserRoles | FK_AspNetUserRoles_AspNetUsers_UserId | UserId->dbo.AspNetUsers.Id |
| dbo.AspNetUserTokens | FK_AspNetUserTokens_AspNetUsers_UserId | UserId->dbo.AspNetUsers.Id |
| dbo.Images | FK_Images_Products_ProductId | ProductId->dbo.Products.Id |
| dbo.OrderItems | FK_OrderItems_Orders_OrderId | OrderId->dbo.Orders.Id |
| dbo.OrderItems | FK_OrderItems_Products_ProductId | ProductId->dbo.Products.Id |
| dbo.Orders | FK_Orders_OrderAddresses_OrderAddressId | OrderAddressId->dbo.OrderAddresses.Id |
| dbo.Products | FK_Products_Categories_CategoryId | CategoryId->dbo.Categories.Id |
| dbo.Reviews | FK_Reviews_Products_ProductId | ProductId->dbo.Products.Id |
| dbo.ShoppingCartItems | FK_ShoppingCartItems_ShoppingCarts_ShoppingCartId | ShoppingCartId->dbo.ShoppingCarts.Id |

## Foreign keys distintas

_Ninguno._

## Check constraints faltantes

_Ninguno._

## Check constraints distintas

_Ninguno._

## Diferencias de conteo de filas

No todo conteo distinto es error: puede ser venta real del dia. Pero si la tabla es maestra/configuracion, conviene revisar datos faltantes.

| tabla | filas_actual | filas_0908 | diferencia |
| --- | --- | --- | --- |
| dbo.Tbl_Detalle_Orden | 41796 | 45632 | -3836 |
| dbo.DetallePedido | 41185 | 44925 | -3740 |
| dbo.Kardex | 41369 | 45099 | -3730 |
| dbo.DetalleDocumento | 41186 | 44913 | -3727 |
| dbo.Tbl_Orden_Pedido | 11679 | 12728 | -1049 |
| dbo.Combinacion_Mesas | 11679 | 12728 | -1049 |
| dbo.NotaPedido | 11408 | 12421 | -1013 |
| dbo.CajaDetalle | 11410 | 12417 | -1007 |
| dbo.DocumentoVenta | 11414 | 12421 | -1007 |
| dbo.Caja | 798 | 858 | -60 |
| dbo.CajaPincipal | 797 | 857 | -60 |
| dbo.Cliente | 691 | 744 | -53 |
| dbo.ResumenBoletas | 682 | 733 | -51 |
| dbo.Producto | 217 | 220 | -3 |
| dbo.__EFMigrationsHistory | 1 | 0 | 1 |

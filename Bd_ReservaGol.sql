/****************************************************************
  Bd_ReservaGol - Script corregido y mejorado
  Basado en el script original, con:
   - Correccion de llaves foraneas mal orientadas
   - Tipos de dato correctos para dinero, telefono, NIT
   - Restriccion UNIQUE en correo
   - Relacion Canchas -> Empresas (multiempresa)
   - Indices en columnas FK
   - CHECK constraints para columnas de "Estado"
   - Nombres sin caracteres especiales problematicos
   - Sin modulo de pagos/facturacion (fuera de alcance del proyecto)
****************************************************************/

USE [master]
GO
CREATE DATABASE [Bd_ReservaGol]
 CONTAINMENT = NONE
 ON  PRIMARY 
( NAME = N'Bd_ReservaGol', FILENAME = N'C:\Program Files\Microsoft SQL Server\MSSQL16.MSSQLSERVER\MSSQL\DATA\Bd_ReservaGol.mdf' , SIZE = 16384KB , MAXSIZE = UNLIMITED, FILEGROWTH = 65536KB )
 LOG ON 
( NAME = N'Bd_ReservaGol_log', FILENAME = N'C:\Program Files\Microsoft SQL Server\MSSQL16.MSSQLSERVER\MSSQL\DATA\Bd_ReservaGol_log.ldf' , SIZE = 18432KB , MAXSIZE = 2048GB , FILEGROWTH = 65536KB )
 WITH CATALOG_COLLATION = DATABASE_DEFAULT, LEDGER = OFF
GO
ALTER DATABASE [Bd_ReservaGol] SET COMPATIBILITY_LEVEL = 150
GO
USE [Bd_ReservaGol]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

/* =========================================================
   ROLES  (sin cambios de estructura, solo typo corregido)
   ========================================================= */
CREATE TABLE [dbo].[Roles](
	[Id_Roles]      [uniqueidentifier] NOT NULL DEFAULT NEWID(),
	[Nombre_rol]    [nvarchar](50)  NOT NULL,
	[Descripcion]   [nvarchar](250) NOT NULL,
	[Nivel_acceso]  [int] NOT NULL,
	[Activo]        [bit] NOT NULL DEFAULT 1,
	[Fecha_creacion][datetime] NOT NULL DEFAULT GETDATE(),   -- antes: Creando_em
 CONSTRAINT [PK_Roles] PRIMARY KEY CLUSTERED ([Id_Roles] ASC)
)
GO

/* =========================================================
   USUARIOS
   - Correo con UNIQUE (evita duplicados)
   - Telefono como varchar (no int)
   - Contraseña renombrada sin ñ, y con longitud pensada para hash (bcrypt/argon2)
   ========================================================= */
CREATE TABLE [dbo].[Usuarios](
	[Id_Usuario]     [uniqueidentifier] NOT NULL DEFAULT NEWID(),
	[Id_Roles]       [uniqueidentifier] NOT NULL,
	[Nombre]         [varchar](100) NOT NULL,
	[Correo]         [varchar](150) NOT NULL,
	[Telefono]       [varchar](20)  NULL,
	[Password_Hash]  [varchar](255) NOT NULL,   -- antes: Contraseña
	[Fecha_registro] [datetime] NOT NULL DEFAULT GETDATE(),
 CONSTRAINT [PK_Usuarios] PRIMARY KEY CLUSTERED ([Id_Usuario] ASC),
 CONSTRAINT [UQ_Usuarios_Correo] UNIQUE ([Correo])
)
GO

/* =========================================================
   EMPRESAS
   ========================================================= */
CREATE TABLE [dbo].[Empresas](
	[Id_Empresa]     [uniqueidentifier] NOT NULL DEFAULT NEWID(),
	[Id_Usuario]     [uniqueidentifier] NOT NULL,
	[Nombre]         [nvarchar](100) NOT NULL,
	[Nit]            [varchar](20) NOT NULL,   -- antes: int (pierde ceros/guiones)
	[Direccion]      [nvarchar](100) NOT NULL,
	[Ciudad]         [nvarchar](70) NOT NULL,
	[Telefono]       [varchar](20) NOT NULL,   -- antes: int
	[Correo]         [nvarchar](250) NOT NULL,
	[Fecha_creacion] [datetime] NOT NULL DEFAULT GETDATE(),
	[Activo]         [bit] NOT NULL DEFAULT 1,
 CONSTRAINT [PK_Empresas] PRIMARY KEY CLUSTERED ([Id_Empresa] ASC),
 CONSTRAINT [UQ_Empresas_Nit] UNIQUE ([Nit])
)
GO

/* =========================================================
   CANCHAS
   - Ahora pertenece a una Empresa (antes no tenia dueño)
   - Precio_Hora con decimales reales
   ========================================================= */
CREATE TABLE [dbo].[Canchas](
	[Id_Canchas]   [uniqueidentifier] NOT NULL DEFAULT NEWID(),
	[Id_Empresa]   [uniqueidentifier] NOT NULL,      -- NUEVO
	[Nombre]       [nvarchar](100) NOT NULL,
	[Ubicacion]    [nvarchar](250) NOT NULL,
	[Dimensiones]  [nvarchar](50) NOT NULL,          -- antes: Dimenciones
	[Precio_Hora]  [decimal](10,2) NOT NULL,         -- antes: decimal(18,0)
	[Activo]       [bit] NOT NULL DEFAULT 1,
 CONSTRAINT [PK_Canchas] PRIMARY KEY CLUSTERED ([Id_Canchas] ASC)
)
GO

/* =========================================================
   EQUIPAMIENTOS
   ========================================================= */
CREATE TABLE [dbo].[Equipamientos](
	[Id_Equipo]      [uniqueidentifier] NOT NULL DEFAULT NEWID(),
	[Id_Empresa]     [uniqueidentifier] NOT NULL,
	[Nombre_equipo]  [nvarchar](100) NOT NULL,
	[Descripcion]    [nvarchar](250) NOT NULL,
	[Cantidad]       [int] NOT NULL,
	[Estado]         [nvarchar](50) NOT NULL,
 CONSTRAINT [PK_Equipamientos] PRIMARY KEY CLUSTERED ([Id_Equipo] ASC)
)
GO

/* =========================================================
   RESERVA
   - Estado restringido con CHECK
   ========================================================= */
CREATE TABLE [dbo].[Reserva](
	[Id_Reserva]    [uniqueidentifier] NOT NULL DEFAULT NEWID(),
	[Id_Usuario]    [uniqueidentifier] NOT NULL,
	[Id_Cancha]     [uniqueidentifier] NOT NULL,
	[Fecha_reserva] [datetime] NOT NULL,
	[Hora_inicio]   [time](7) NOT NULL,
	[Hora_fin]      [time](7) NOT NULL,
	[Estado]        [nvarchar](50) NOT NULL DEFAULT 'Pendiente',
 CONSTRAINT [PK_Reserva] PRIMARY KEY CLUSTERED ([Id_Reserva] ASC),
 CONSTRAINT [CK_Reserva_Estado] CHECK ([Estado] IN (N'Pendiente', N'Confirmada', N'Cancelada', N'Completada')),
 CONSTRAINT [CK_Reserva_Horas] CHECK ([Hora_fin] > [Hora_inicio])
)
GO

/* =========================================================
   EVENTOS_PROMOCIONES
   ========================================================= */
CREATE TABLE [dbo].[Eventos_Promociones](
	[Id_Evento]     [uniqueidentifier] NOT NULL DEFAULT NEWID(),
	[Id_Empresa]    [uniqueidentifier] NOT NULL,
	[Titulo]        [nvarchar](250) NOT NULL,
	[Descripcion]   [nvarchar](255) NOT NULL,
	[Fecha_inicio]  [datetime] NOT NULL,
	[Fecha_fin]     [datetime] NOT NULL,
	[Descuento]     [decimal](5,2) NOT NULL,   -- antes: decimal(18,0), ahora soporta ej. 15.50 (%)
	[Activo]        [bit] NOT NULL DEFAULT 1,
 CONSTRAINT [PK_Eventos_Promociones] PRIMARY KEY CLUSTERED ([Id_Evento] ASC),
 CONSTRAINT [CK_Eventos_Fechas] CHECK ([Fecha_fin] > [Fecha_inicio])
)
GO

/* =========================================================
   PQRS
   - Respuesta ahora permite NULL (aun no ha sido respondida)
   ========================================================= */
CREATE TABLE [dbo].[PQRS](
	[Id_Pqrs]       [uniqueidentifier] NOT NULL DEFAULT NEWID(),
	[Id_Usuario]    [uniqueidentifier] NOT NULL,
	[Tipo]          [nvarchar](150) NOT NULL,
	[Descripcion]   [nvarchar](250) NOT NULL,
	[Fecha_envio]   [datetime] NOT NULL DEFAULT GETDATE(),
	[Estado]        [nvarchar](50) NOT NULL DEFAULT 'Abierto',
	[Respuesta]     [nvarchar](250) NULL,       -- antes: NOT NULL
 CONSTRAINT [PK_PQRS] PRIMARY KEY CLUSTERED ([Id_Pqrs] ASC)
)
GO

/* =========================================================
   REPORTES_ESTADISTICOS
   ========================================================= */
CREATE TABLE [dbo].[Reportes_estadisticos](
	[Id_Reporte]           [uniqueidentifier] NOT NULL DEFAULT NEWID(),
	[Id_Empresa]           [uniqueidentifier] NOT NULL,   -- antes: IdEmpresas (nombre inconsistente)
	[Fecha_generacion]     [datetime] NOT NULL DEFAULT GETDATE(),
	[Tipo_reporte]         [nvarchar](200) NOT NULL,
	[Periodo_inicio]       [datetime] NOT NULL,
	[Periodo_fin]          [datetime] NOT NULL,
	[Total_reservas]       [int] NOT NULL DEFAULT 0,
	[Total_ingresos]       [decimal](12,2) NOT NULL DEFAULT 0,
	[Cancha_mas_reservada] [uniqueidentifier] NULL,  -- antes: nvarchar libre -> ahora FK real a Canchas
	[Usuario_mas_activo]   [uniqueidentifier] NULL,  -- antes: nvarchar libre -> ahora FK real a Usuarios
	[Tasa_ocupacion]       [decimal](5,2) NOT NULL DEFAULT 0,
	[Comentarios]          [nvarchar](max) NULL,
 CONSTRAINT [PK_Reportes_estadisticos] PRIMARY KEY CLUSTERED ([Id_Reporte] ASC)
)
GO

/* =========================================================
   LLAVES FORANEAS
   ========================================================= */

ALTER TABLE [dbo].[Usuarios] WITH CHECK ADD CONSTRAINT [FK_Usuarios_Roles]
	FOREIGN KEY([Id_Roles]) REFERENCES [dbo].[Roles]([Id_Roles])
GO

ALTER TABLE [dbo].[Empresas] WITH CHECK ADD CONSTRAINT [FK_Empresas_Usuarios]
	FOREIGN KEY([Id_Usuario]) REFERENCES [dbo].[Usuarios]([Id_Usuario])
GO

ALTER TABLE [dbo].[Canchas] WITH CHECK ADD CONSTRAINT [FK_Canchas_Empresas]
	FOREIGN KEY([Id_Empresa]) REFERENCES [dbo].[Empresas]([Id_Empresa])
GO

ALTER TABLE [dbo].[Equipamientos] WITH CHECK ADD CONSTRAINT [FK_Equipamientos_Empresas]
	FOREIGN KEY([Id_Empresa]) REFERENCES [dbo].[Empresas]([Id_Empresa])
GO

ALTER TABLE [dbo].[Reserva] WITH CHECK ADD CONSTRAINT [FK_Reserva_Usuarios]
	FOREIGN KEY([Id_Usuario]) REFERENCES [dbo].[Usuarios]([Id_Usuario])
GO
ALTER TABLE [dbo].[Reserva] WITH CHECK ADD CONSTRAINT [FK_Reserva_Canchas]
	FOREIGN KEY([Id_Cancha]) REFERENCES [dbo].[Canchas]([Id_Canchas])
GO

ALTER TABLE [dbo].[Eventos_Promociones] WITH CHECK ADD CONSTRAINT [FK_Eventos_Promociones_Empresas]
	FOREIGN KEY([Id_Empresa]) REFERENCES [dbo].[Empresas]([Id_Empresa])
GO

ALTER TABLE [dbo].[PQRS] WITH CHECK ADD CONSTRAINT [FK_PQRS_Usuarios]
	FOREIGN KEY([Id_Usuario]) REFERENCES [dbo].[Usuarios]([Id_Usuario])
GO

ALTER TABLE [dbo].[Reportes_estadisticos] WITH CHECK ADD CONSTRAINT [FK_Reportes_Empresas]
	FOREIGN KEY([Id_Empresa]) REFERENCES [dbo].[Empresas]([Id_Empresa])
GO
ALTER TABLE [dbo].[Reportes_estadisticos] WITH CHECK ADD CONSTRAINT [FK_Reportes_Canchas]
	FOREIGN KEY([Cancha_mas_reservada]) REFERENCES [dbo].[Canchas]([Id_Canchas])
GO
ALTER TABLE [dbo].[Reportes_estadisticos] WITH CHECK ADD CONSTRAINT [FK_Reportes_Usuarios]
	FOREIGN KEY([Usuario_mas_activo]) REFERENCES [dbo].[Usuarios]([Id_Usuario])
GO

/* =========================================================
   INDICES en columnas FK (mejoran rendimiento de JOINs/busquedas)
   ========================================================= */
CREATE INDEX [IX_Empresas_Usuario]        ON [dbo].[Empresas]([Id_Usuario])
CREATE INDEX [IX_Canchas_Empresa]         ON [dbo].[Canchas]([Id_Empresa])
CREATE INDEX [IX_Equipamientos_Empresa]   ON [dbo].[Equipamientos]([Id_Empresa])
CREATE INDEX [IX_Reserva_Usuario]         ON [dbo].[Reserva]([Id_Usuario])
CREATE INDEX [IX_Reserva_Cancha]          ON [dbo].[Reserva]([Id_Cancha])
CREATE INDEX [IX_Reserva_Fecha]           ON [dbo].[Reserva]([Fecha_reserva])
CREATE INDEX [IX_PQRS_Usuario]            ON [dbo].[PQRS]([Id_Usuario])
GO

USE [master]
GO
ALTER DATABASE [Bd_ReservaGol] SET READ_WRITE
GO

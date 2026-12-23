/* =============================================================================
   INTRANET JULIO CESAR TELLO - Base de datos completa (esquema + datos)
   Generada : 2026-12-23 14:56:44
   Contiene : schemas, tablas, PK/UQ/CHECK/DEFAULT, indices, FK, triggers,
              funciones, vistas, procedimientos y TODOS los datos vigentes.
   Ejecutar : completo en un servidor limpio (crea y puebla la base).
============================================================================= */
SET NOCOUNT ON;
USE master;
IF DB_ID(N'SistemaAcademicoJCT') IS NOT NULL DROP DATABASE SistemaAcademicoJCT;
CREATE DATABASE SistemaAcademicoJCT;
ALTER DATABASE SistemaAcademicoJCT SET RECOVERY FULL;
GO
USE SistemaAcademicoJCT;
GO
SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO
IF SCHEMA_ID(N'aca') IS NULL EXEC('CREATE SCHEMA [aca] AUTHORIZATION dbo;');
IF SCHEMA_ID(N'asi') IS NULL EXEC('CREATE SCHEMA [asi] AUTHORIZATION dbo;');
IF SCHEMA_ID(N'aud') IS NULL EXEC('CREATE SCHEMA [aud] AUTHORIZATION dbo;');
IF SCHEMA_ID(N'doc') IS NULL EXEC('CREATE SCHEMA [doc] AUTHORIZATION dbo;');
IF SCHEMA_ID(N'evl') IS NULL EXEC('CREATE SCHEMA [evl] AUTHORIZATION dbo;');
IF SCHEMA_ID(N'seg') IS NULL EXEC('CREATE SCHEMA [seg] AUTHORIZATION dbo;');
IF SCHEMA_ID(N'sis') IS NULL EXEC('CREATE SCHEMA [sis] AUTHORIZATION dbo;');
GO
GO

/* ============================================================================
   9. FUNCIONES, VISTAS, TRIGGERS Y PROCEDIMIENTOS
   ----------------------------------------------------------------------------
   IMPORTANTE: la FUENTE DE VERDAD de los cálculos (promedios, redondeo, DPI)
   es el dominio en C#, con sus pruebas. Las vistas sirven para reportes y para
   CONTRASTAR los resultados del código. Los triggers son una SEGUNDA barrera
   de seguridad por si algo se salta la aplicación.
   ============================================================================ */

-- Devuelve el valor numérico VIGENTE de una política en una fecha dada.
CREATE FUNCTION sis.fn_PoliticaDecimal (@Clave VARCHAR(60), @Fecha DATETIME2(3))
RETURNS DECIMAL(18,4)
AS
BEGIN
    RETURN (SELECT TOP (1) TRY_CAST(Valor AS DECIMAL(18,4))
            FROM sis.Politicas
            WHERE Clave = @Clave AND VigenteDesde <= @Fecha
            ORDER BY VigenteDesde DESC);
END;


GO
CREATE TABLE [aca].[AsignacionesDocentes](
    [Id] uniqueidentifier DEFAULT (newsequentialid()) NOT NULL,
    [SeccionId] uniqueidentifier NOT NULL,
    [DocenteId] uniqueidentifier NOT NULL,
    [FechaInicio] date NOT NULL,
    [FechaFin] date NULL,
    [Motivo] nvarchar(200) NULL,
    [AsignadaPorUsuarioId] uniqueidentifier NOT NULL,
    [FechaCreacionUtc] datetime2(3) DEFAULT (sysutcdatetime()) NOT NULL
);
CREATE TABLE [aca].[Docentes](
    [Id] uniqueidentifier DEFAULT (newsequentialid()) NOT NULL,
    [PersonaId] uniqueidentifier NOT NULL,
    [Especialidad] nvarchar(100) NULL,
    [EstaActivo] bit DEFAULT ((1)) NOT NULL
);
CREATE TABLE [aca].[Estudiantes](
    [Id] uniqueidentifier DEFAULT (newsequentialid()) NOT NULL,
    [PersonaId] uniqueidentifier NOT NULL,
    [ProgramaId] uniqueidentifier NOT NULL,
    [CodigoEstudiante] varchar(20) NOT NULL,
    [FechaIngreso] date NOT NULL,
    [Estado] varchar(10) DEFAULT ('Activo') NOT NULL
);
CREATE TABLE [aca].[Matriculas](
    [Id] uniqueidentifier DEFAULT (newsequentialid()) NOT NULL,
    [EstudianteId] uniqueidentifier NOT NULL,
    [SeccionId] uniqueidentifier NOT NULL,
    [Estado] varchar(15) DEFAULT ('Activa') NOT NULL,
    [FechaMatriculaUtc] datetime2(3) DEFAULT (sysutcdatetime()) NOT NULL
);
CREATE TABLE [aca].[ModulosFormativos](
    [Id] uniqueidentifier DEFAULT (newsequentialid()) NOT NULL,
    [ProgramaId] uniqueidentifier NOT NULL,
    [Codigo] varchar(20) NOT NULL,
    [Nombre] nvarchar(150) NOT NULL,
    [Orden] tinyint DEFAULT ((1)) NOT NULL,
    [EstaActivo] bit DEFAULT ((1)) NOT NULL
);
CREATE TABLE [aca].[MovimientosMatricula](
    [Id] uniqueidentifier DEFAULT (newsequentialid()) NOT NULL,
    [MatriculaId] uniqueidentifier NOT NULL,
    [Tipo] varchar(15) NOT NULL,
    [Motivo] nvarchar(300) NOT NULL,
    [FechaEfectiva] date NOT NULL,
    [RegistradoPorUsuarioId] uniqueidentifier NOT NULL,
    [FechaCreacionUtc] datetime2(3) DEFAULT (sysutcdatetime()) NOT NULL
);
CREATE TABLE [aca].[Periodos](
    [Id] uniqueidentifier DEFAULT (newsequentialid()) NOT NULL,
    [Nombre] nvarchar(30) NOT NULL,
    [Estado] varchar(15) DEFAULT ('Planificado') NOT NULL,
    [FechaInicio] date NOT NULL,
    [FechaFin] date NOT NULL
);
CREATE TABLE [aca].[Programas](
    [Id] uniqueidentifier DEFAULT (newsequentialid()) NOT NULL,
    [Codigo] varchar(20) NOT NULL,
    [Nombre] nvarchar(150) NOT NULL,
    [EstaActivo] bit DEFAULT ((1)) NOT NULL
);
CREATE TABLE [aca].[Secciones](
    [Id] uniqueidentifier DEFAULT (newsequentialid()) NOT NULL,
    [UnidadDidacticaId] uniqueidentifier NOT NULL,
    [PeriodoId] uniqueidentifier NOT NULL,
    [Codigo] varchar(10) DEFAULT ('A') NOT NULL,
    [CupoMaximo] smallint NOT NULL,
    [EstaActiva] bit DEFAULT ((1)) NOT NULL
);
CREATE TABLE [aca].[UnidadesDidacticas](
    [Id] uniqueidentifier DEFAULT (newsequentialid()) NOT NULL,
    [ModuloFormativoId] uniqueidentifier NOT NULL,
    [Codigo] varchar(20) NOT NULL,
    [Nombre] nvarchar(150) NOT NULL,
    [Ciclo] tinyint NULL,
    [Creditos] tinyint NOT NULL,
    [HorasTotales] smallint NOT NULL,
    [EstaActiva] bit DEFAULT ((1)) NOT NULL
);
CREATE TABLE [asi].[Asistencias](
    [Id] uniqueidentifier DEFAULT (newsequentialid()) NOT NULL,
    [SesionId] uniqueidentifier NOT NULL,
    [MatriculaId] uniqueidentifier NOT NULL,
    [Estado] varchar(10) NOT NULL,
    [RegistradaPorUsuarioId] uniqueidentifier NULL,
    [FechaRegistroUtc] datetime2(3) DEFAULT (sysutcdatetime()) NOT NULL
);
CREATE TABLE [asi].[JustificacionesInasistencia](
    [Id] uniqueidentifier DEFAULT (newsequentialid()) NOT NULL,
    [AsistenciaId] uniqueidentifier NOT NULL,
    [SolicitadaPorUsuarioId] uniqueidentifier NOT NULL,
    [Motivo] nvarchar(500) NOT NULL,
    [AdjuntoId] uniqueidentifier NOT NULL,
    [Estado] varchar(10) DEFAULT ('Pendiente') NOT NULL,
    [FechaSolicitudUtc] datetime2(3) DEFAULT (sysutcdatetime()) NOT NULL,
    [ResueltaPorUsuarioId] uniqueidentifier NULL,
    [FechaResolucionUtc] datetime2(3) NULL,
    [MotivoResolucion] nvarchar(500) NULL
);
CREATE TABLE [asi].[SesionesAsistencia](
    [Id] uniqueidentifier DEFAULT (newsequentialid()) NOT NULL,
    [SeccionId] uniqueidentifier NOT NULL,
    [Fecha] date NOT NULL,
    [HorasAcademicas] tinyint NOT NULL,
    [Tema] nvarchar(200) NULL,
    [EstadoRegistro] varchar(12) DEFAULT ('Pendiente') NOT NULL,
    [Anulada] bit DEFAULT ((0)) NOT NULL,
    [MotivoAnulacion] nvarchar(200) NULL
);
CREATE TABLE [aud].[Auditoria](
    [Id] bigint IDENTITY(1,1) NOT NULL,
    [UsuarioId] uniqueidentifier NULL,
    [Operacion] varchar(12) NOT NULL,
    [Entidad] varchar(100) NOT NULL,
    [EntidadId] varchar(100) NOT NULL,
    [ValoresAnteriores] nvarchar(max) NULL,
    [ValoresNuevos] nvarchar(max) NULL,
    [DireccionIp] varchar(45) NULL,
    [Observacion] nvarchar(300) NULL,
    [FechaUtc] datetime2(3) DEFAULT (sysutcdatetime()) NOT NULL
);
CREATE TABLE [aud].[EventosAcceso](
    [Id] bigint IDENTITY(1,1) NOT NULL,
    [UsuarioId] uniqueidentifier NULL,
    [CodigoIntentado] varchar(20) NULL,
    [Resultado] varchar(15) NOT NULL,
    [DireccionIp] varchar(45) NULL,
    [NombreEquipo] nvarchar(100) NULL,
    [FechaUtc] datetime2(3) DEFAULT (sysutcdatetime()) NOT NULL
);
CREATE TABLE [doc].[Adjuntos](
    [Id] uniqueidentifier DEFAULT (newsequentialid()) NOT NULL,
    [NombreOriginal] nvarchar(255) NOT NULL,
    [RutaArchivo] nvarchar(400) NOT NULL,
    [TipoContenido] varchar(100) NOT NULL,
    [TamanoBytes] int NOT NULL,
    [HashSha256] binary(32) NOT NULL,
    [SubidoPorUsuarioId] uniqueidentifier NOT NULL,
    [FechaSubidaUtc] datetime2(3) DEFAULT (sysutcdatetime()) NOT NULL
);
CREATE TABLE [doc].[Correlativos](
    [Tipo] varchar(12) NOT NULL,
    [Anio] smallint NOT NULL,
    [UltimoNumero] int DEFAULT ((0)) NOT NULL
);
CREATE TABLE [doc].[EmisionesDocumento](
    [Id] uniqueidentifier DEFAULT (newsequentialid()) NOT NULL,
    [Tipo] varchar(12) NOT NULL,
    [TipoActa] varchar(20) NULL,
    [Anio] smallint NOT NULL,
    [Numero] int NOT NULL,
    [SeccionId] uniqueidentifier NULL,
    [EstudianteId] uniqueidentifier NULL,
    [RutaArchivo] nvarchar(400) NOT NULL,
    [HashSha256] binary(32) NOT NULL,
    [EmitidaPorUsuarioId] uniqueidentifier NOT NULL,
    [FechaEmisionUtc] datetime2(3) DEFAULT (sysutcdatetime()) NOT NULL,
    [Estado] varchar(12) DEFAULT ('Vigente') NOT NULL,
    [ReemplazaAEmisionId] uniqueidentifier NULL,
    [MotivoAnulacion] nvarchar(300) NULL
);
CREATE TABLE [evl].[Evaluaciones](
    [Id] uniqueidentifier DEFAULT (newsequentialid()) NOT NULL,
    [IndicadorLogroId] uniqueidentifier NOT NULL,
    [Orden] tinyint NOT NULL,
    [Nombre] nvarchar(100) NOT NULL,
    [PesoInterno] decimal(5,2) NOT NULL,
    [EsObligatoria] bit DEFAULT ((1)) NOT NULL,
    [FechaPrevista] date NULL
);
CREATE TABLE [evl].[HistorialNotas](
    [Id] bigint IDENTITY(1,1) NOT NULL,
    [NotaId] uniqueidentifier NOT NULL,
    [Tipo] varchar(13) NOT NULL,
    [ValorAnterior] decimal(4,2) NULL,
    [ValorNuevo] decimal(4,2) NULL,
    [Motivo] nvarchar(1000) NULL,
    [SolicitudRectificacionId] uniqueidentifier NULL,
    [UsuarioId] uniqueidentifier NOT NULL,
    [FechaUtc] datetime2(3) DEFAULT (sysutcdatetime()) NOT NULL
);
CREATE TABLE [evl].[IndicadoresLogro](
    [Id] uniqueidentifier DEFAULT (newsequentialid()) NOT NULL,
    [RegistroAuxiliarId] uniqueidentifier NOT NULL,
    [Orden] tinyint NOT NULL,
    [Nombre] nvarchar(100) NOT NULL,
    [Descripcion] nvarchar(500) NULL,
    [Ponderacion] decimal(5,2) NOT NULL
);
CREATE TABLE [evl].[Notas](
    [Id] uniqueidentifier DEFAULT (newsequentialid()) NOT NULL,
    [MatriculaId] uniqueidentifier NOT NULL,
    [EvaluacionId] uniqueidentifier NOT NULL,
    [Valor] decimal(4,2) NULL,
    [RegistradaPorUsuarioId] uniqueidentifier NULL,
    [FechaRegistroUtc] datetime2(3) DEFAULT (sysutcdatetime()) NOT NULL,
    [FechaModificacionUtc] datetime2(3) NULL,
    [EstaPublicada] bit DEFAULT ((0)) NOT NULL,
    [PublicadaUtc] datetime2(3) NULL
);
CREATE TABLE [evl].[RegistrosAuxiliares](
    [Id] uniqueidentifier DEFAULT (newsequentialid()) NOT NULL,
    [SeccionId] uniqueidentifier NOT NULL,
    [Estado] varchar(12) DEFAULT ('Borrador') NOT NULL,
    [ConfiguradoUtc] datetime2(3) NULL,
    [CierreSolicitadoPorUsuarioId] uniqueidentifier NULL,
    [CierreSolicitadoUtc] datetime2(3) NULL,
    [CerradoPorUsuarioId] uniqueidentifier NULL,
    [CerradoUtc] datetime2(3) NULL,
    [HashCierre] binary(32) NULL,
    [PoliticasCierreJson] nvarchar(max) NULL,
    [ReabiertoPorUsuarioId] uniqueidentifier NULL,
    [ReabiertoUtc] datetime2(3) NULL,
    [MotivoReapertura] nvarchar(500) NULL
);
CREATE TABLE [evl].[ResultadosUnidad](
    [Id] uniqueidentifier DEFAULT (newsequentialid()) NOT NULL,
    [MatriculaId] uniqueidentifier NOT NULL,
    [PromedioPonderado] decimal(9,6) NULL,
    [NotaFinal] decimal(4,2) NULL,
    [PorcentajeInasistencia] decimal(7,4) NULL,
    [EstadoDpi] varchar(12) DEFAULT ('Ninguno') NOT NULL,
    [Situacion] varchar(12) DEFAULT ('Pendiente') NOT NULL,
    [CalculadoUtc] datetime2(3) DEFAULT (sysutcdatetime()) NOT NULL
);
CREATE TABLE [evl].[SolicitudesRectificacion](
    [Id] uniqueidentifier DEFAULT (newsequentialid()) NOT NULL,
    [NotaId] uniqueidentifier NOT NULL,
    [SolicitadaPorUsuarioId] uniqueidentifier NOT NULL,
    [ValorPropuesto] decimal(4,2) NOT NULL,
    [Motivo] nvarchar(1000) NOT NULL,
    [AdjuntoId] uniqueidentifier NULL,
    [Estado] varchar(12) DEFAULT ('Pendiente') NOT NULL,
    [FechaSolicitudUtc] datetime2(3) DEFAULT (sysutcdatetime()) NOT NULL,
    [RevisadaPorUsuarioId] uniqueidentifier NULL,
    [SegundoRevisorUsuarioId] uniqueidentifier NULL,
    [FechaResolucionUtc] datetime2(3) NULL,
    [MotivoResolucion] nvarchar(1000) NULL
);
CREATE TABLE [seg].[FotosPerfil](
    [Id] uniqueidentifier DEFAULT (newsequentialid()) NOT NULL,
    [PersonaId] uniqueidentifier NOT NULL,
    [RutaArchivo] nvarchar(400) NOT NULL,
    [RutaMiniatura] nvarchar(400) NOT NULL,
    [TipoContenido] varchar(30) NOT NULL,
    [TamanoBytes] int NOT NULL,
    [HashSha256] binary(32) NOT NULL,
    [EsVigente] bit DEFAULT ((1)) NOT NULL,
    [SubidaUtc] datetime2(3) DEFAULT (sysutcdatetime()) NOT NULL,
    [RetiradaUtc] datetime2(3) NULL,
    [RetiradaPorUsuarioId] uniqueidentifier NULL,
    [MotivoRetiro] nvarchar(300) NULL
);
CREATE TABLE [seg].[Permisos](
    [Id] uniqueidentifier DEFAULT (newsequentialid()) NOT NULL,
    [Clave] varchar(60) NOT NULL,
    [Modulo] varchar(30) NOT NULL,
    [Descripcion] nvarchar(200) NOT NULL
);
CREATE TABLE [seg].[Personas](
    [Id] uniqueidentifier DEFAULT (newsequentialid()) NOT NULL,
    [TipoDocumento] varchar(3) DEFAULT ('DNI') NOT NULL,
    [NumeroDocumento] varchar(20) NOT NULL,
    [Nombres] nvarchar(100) NOT NULL,
    [Apellidos] nvarchar(100) NOT NULL,
    [FechaNacimiento] date NULL,
    [Telefono] varchar(20) NULL,
    [CorreoPersonal] nvarchar(150) NULL,
    [EstaActivo] bit DEFAULT ((1)) NOT NULL,
    [FechaCreacionUtc] datetime2(3) DEFAULT (sysutcdatetime()) NOT NULL,
    [FechaModificacionUtc] datetime2(3) NULL
);
CREATE TABLE [seg].[Roles](
    [Id] uniqueidentifier DEFAULT (newsequentialid()) NOT NULL,
    [Nombre] nvarchar(50) NOT NULL,
    [Descripcion] nvarchar(200) NULL,
    [EsDelSistema] bit DEFAULT ((0)) NOT NULL
);
CREATE TABLE [seg].[RolesPermisos](
    [RolId] uniqueidentifier NOT NULL,
    [PermisoId] uniqueidentifier NOT NULL
);
CREATE TABLE [seg].[Sesiones](
    [Id] uniqueidentifier DEFAULT (newsequentialid()) NOT NULL,
    [UsuarioId] uniqueidentifier NOT NULL,
    [TokenHash] binary(32) NOT NULL,
    [CreadaUtc] datetime2(3) DEFAULT (sysutcdatetime()) NOT NULL,
    [ExpiraUtc] datetime2(3) NOT NULL,
    [RevocadaUtc] datetime2(3) NULL,
    [ReemplazadaPorId] uniqueidentifier NULL,
    [DireccionIp] varchar(45) NULL,
    [NombreEquipo] nvarchar(100) NULL
);
CREATE TABLE [seg].[SolicitudesCorreccionDatos](
    [Id] uniqueidentifier DEFAULT (newsequentialid()) NOT NULL,
    [PersonaId] uniqueidentifier NOT NULL,
    [Campo] varchar(40) NOT NULL,
    [ValorSolicitado] nvarchar(300) NOT NULL,
    [Motivo] nvarchar(500) NOT NULL,
    [Estado] varchar(12) DEFAULT ('Pendiente') NOT NULL,
    [FechaSolicitudUtc] datetime2(3) DEFAULT (sysutcdatetime()) NOT NULL,
    [ResueltaPorUsuarioId] uniqueidentifier NULL,
    [FechaResolucionUtc] datetime2(3) NULL,
    [MotivoResolucion] nvarchar(500) NULL
);
CREATE TABLE [seg].[TokensRecuperacion](
    [Id] uniqueidentifier NOT NULL,
    [UsuarioId] uniqueidentifier NOT NULL,
    [TokenHash] binary(32) NOT NULL,
    [TokenSalt] binary(32) NOT NULL,
    [CreadoUtc] datetime2(3) NOT NULL,
    [ExpiraUtc] datetime2(3) NOT NULL,
    [Intentos] tinyint DEFAULT ((0)) NOT NULL,
    [VerificadoUtc] datetime2(3) NULL,
    [UsadoUtc] datetime2(3) NULL
);
CREATE TABLE [seg].[Usuarios](
    [Id] uniqueidentifier DEFAULT (newsequentialid()) NOT NULL,
    [PersonaId] uniqueidentifier NOT NULL,
    [CodigoInstitucional] varchar(20) NOT NULL,
    [CorreoInstitucional] nvarchar(150) NULL,
    [PasswordHash] varbinary(64) NOT NULL,
    [PasswordSalt] varbinary(64) NOT NULL,
    [PasswordAlgoritmo] varchar(30) DEFAULT ('PBKDF2-HMAC-SHA256') NOT NULL,
    [PasswordIteraciones] int DEFAULT ((600000)) NOT NULL,
    [RequiereCambioPassword] bit DEFAULT ((1)) NOT NULL,
    [PasswordCambiadaUtc] datetime2(3) NULL,
    [IntentosFallidos] tinyint DEFAULT ((0)) NOT NULL,
    [BloqueadoHastaUtc] datetime2(3) NULL,
    [UltimoAccesoUtc] datetime2(3) NULL,
    [EstaActivo] bit DEFAULT ((1)) NOT NULL,
    [FechaCreacionUtc] datetime2(3) DEFAULT (sysutcdatetime()) NOT NULL,
    [FechaModificacionUtc] datetime2(3) NULL
);
CREATE TABLE [seg].[UsuariosRoles](
    [UsuarioId] uniqueidentifier NOT NULL,
    [RolId] uniqueidentifier NOT NULL,
    [AsignadoPorUsuarioId] uniqueidentifier NULL,
    [FechaAsignacionUtc] datetime2(3) DEFAULT (sysutcdatetime()) NOT NULL
);
CREATE TABLE [sis].[ColaCorreos](
    [Id] uniqueidentifier DEFAULT (newsequentialid()) NOT NULL,
    [NotificacionId] uniqueidentifier NULL,
    [Destinatario] nvarchar(150) NOT NULL,
    [Asunto] nvarchar(200) NOT NULL,
    [Cuerpo] nvarchar(max) NOT NULL,
    [Estado] varchar(10) DEFAULT ('Pendiente') NOT NULL,
    [Intentos] tinyint DEFAULT ((0)) NOT NULL,
    [ProximoIntentoUtc] datetime2(3) DEFAULT (sysutcdatetime()) NOT NULL,
    [UltimoError] nvarchar(500) NULL,
    [CreadaUtc] datetime2(3) DEFAULT (sysutcdatetime()) NOT NULL,
    [EnviadoUtc] datetime2(3) NULL
);
CREATE TABLE [sis].[Institucion](
    [Codigo] varchar(20) NOT NULL,
    [Nombre] nvarchar(200) NOT NULL,
    [Direccion] nvarchar(300) NOT NULL,
    [Telefono] nvarchar(100) NOT NULL,
    [Correo] nvarchar(150) NOT NULL,
    [FechaRegistroUtc] datetime2(3) DEFAULT (sysutcdatetime()) NOT NULL,
    [FechaModificacionUtc] datetime2(3) NULL
);
CREATE TABLE [sis].[Notificaciones](
    [Id] uniqueidentifier DEFAULT (newsequentialid()) NOT NULL,
    [UsuarioId] uniqueidentifier NOT NULL,
    [Tipo] varchar(40) NOT NULL,
    [Titulo] nvarchar(150) NOT NULL,
    [Mensaje] nvarchar(500) NOT NULL,
    [EntidadTipo] varchar(50) NULL,
    [EntidadId] uniqueidentifier NULL,
    [EsLeida] bit DEFAULT ((0)) NOT NULL,
    [LeidaUtc] datetime2(3) NULL,
    [CreadaUtc] datetime2(3) DEFAULT (sysutcdatetime()) NOT NULL
);
CREATE TABLE [sis].[Politicas](
    [Id] uniqueidentifier DEFAULT (newsequentialid()) NOT NULL,
    [Clave] varchar(60) NOT NULL,
    [Valor] nvarchar(200) NOT NULL,
    [TipoDato] varchar(10) NOT NULL,
    [Descripcion] nvarchar(300) NOT NULL,
    [DecisionId] varchar(6) NULL,
    [EsProvisional] bit DEFAULT ((1)) NOT NULL,
    [VigenteDesde] datetime2(3) NOT NULL,
    [ModificadaPorUsuarioId] uniqueidentifier NULL,
    [FechaCreacionUtc] datetime2(3) DEFAULT (sysutcdatetime()) NOT NULL
);
CREATE TABLE [sis].[PreferenciasNotificacion](
    [UsuarioId] uniqueidentifier NOT NULL,
    [RecibirCorreo] bit DEFAULT ((0)) NOT NULL,
    [AlertasAsistencia] bit DEFAULT ((1)) NOT NULL,
    [NotasPublicadas] bit DEFAULT ((1)) NOT NULL,
    [Solicitudes] bit DEFAULT ((1)) NOT NULL
);
CREATE TABLE [sis].[RegistroRespaldos](
    [Id] uniqueidentifier DEFAULT (newsequentialid()) NOT NULL,
    [Tipo] varchar(12) NOT NULL,
    [Origen] varchar(12) NOT NULL,
    [InicioUtc] datetime2(3) NOT NULL,
    [FinUtc] datetime2(3) NULL,
    [Resultado] varchar(10) NOT NULL,
    [RutaArchivo] nvarchar(400) NULL,
    [TamanoBytes] bigint NULL,
    [HashSha256] binary(32) NULL,
    [Error] nvarchar(1000) NULL,
    [EjecutadoPorUsuarioId] uniqueidentifier NULL
);
CREATE TABLE [sis].[VerificacionesRestauracion](
    [Id] uniqueidentifier DEFAULT (newsequentialid()) NOT NULL,
    [RespaldoId] uniqueidentifier NOT NULL,
    [InicioUtc] datetime2(3) NOT NULL,
    [FinUtc] datetime2(3) NULL,
    [Resultado] varchar(10) NOT NULL,
    [DetalleChecks] nvarchar(max) NULL,
    [Error] nvarchar(1000) NULL
);
GO
ALTER TABLE [evl].[RegistrosAuxiliares] ADD CONSTRAINT [PK_RegistrosAuxiliares] PRIMARY KEY ([Id]);
ALTER TABLE [evl].[ResultadosUnidad] ADD CONSTRAINT [PK_ResultadosUnidad] PRIMARY KEY ([Id]);
ALTER TABLE [evl].[SolicitudesRectificacion] ADD CONSTRAINT [PK_SolicitudesRectificacion] PRIMARY KEY ([Id]);
ALTER TABLE [seg].[FotosPerfil] ADD CONSTRAINT [PK_FotosPerfil] PRIMARY KEY ([Id]);
ALTER TABLE [seg].[Permisos] ADD CONSTRAINT [PK_Permisos] PRIMARY KEY ([Id]);
ALTER TABLE [seg].[Personas] ADD CONSTRAINT [PK_Personas] PRIMARY KEY ([Id]);
ALTER TABLE [seg].[Roles] ADD CONSTRAINT [PK_Roles] PRIMARY KEY ([Id]);
ALTER TABLE [seg].[RolesPermisos] ADD CONSTRAINT [PK_RolesPermisos] PRIMARY KEY ([RolId],[PermisoId]);
ALTER TABLE [seg].[Sesiones] ADD CONSTRAINT [PK_Sesiones] PRIMARY KEY ([Id]);
ALTER TABLE [seg].[SolicitudesCorreccionDatos] ADD CONSTRAINT [PK_SolicitudesCorreccion] PRIMARY KEY ([Id]);
ALTER TABLE [seg].[TokensRecuperacion] ADD CONSTRAINT [PK_TokensRecuperacion] PRIMARY KEY ([Id]);
ALTER TABLE [seg].[Usuarios] ADD CONSTRAINT [PK_Usuarios] PRIMARY KEY ([Id]);
ALTER TABLE [sis].[Institucion] ADD CONSTRAINT [PK_Institucion] PRIMARY KEY ([Codigo]);
ALTER TABLE [seg].[UsuariosRoles] ADD CONSTRAINT [PK_UsuariosRoles] PRIMARY KEY ([UsuarioId],[RolId]);
ALTER TABLE [sis].[ColaCorreos] ADD CONSTRAINT [PK_ColaCorreos] PRIMARY KEY ([Id]);
ALTER TABLE [sis].[Notificaciones] ADD CONSTRAINT [PK_Notificaciones] PRIMARY KEY ([Id]);
ALTER TABLE [sis].[Politicas] ADD CONSTRAINT [PK_Politicas] PRIMARY KEY ([Id]);
ALTER TABLE [sis].[PreferenciasNotificacion] ADD CONSTRAINT [PK_PrefNotif] PRIMARY KEY ([UsuarioId]);
ALTER TABLE [sis].[RegistroRespaldos] ADD CONSTRAINT [PK_RegistroRespaldos] PRIMARY KEY ([Id]);
ALTER TABLE [sis].[VerificacionesRestauracion] ADD CONSTRAINT [PK_VerifRestauracion] PRIMARY KEY ([Id]);
ALTER TABLE [aca].[AsignacionesDocentes] ADD CONSTRAINT [PK_AsignacionesDocentes] PRIMARY KEY ([Id]);
ALTER TABLE [aca].[Docentes] ADD CONSTRAINT [PK_Docentes] PRIMARY KEY ([Id]);
ALTER TABLE [aca].[Estudiantes] ADD CONSTRAINT [PK_Estudiantes] PRIMARY KEY ([Id]);
ALTER TABLE [aca].[Matriculas] ADD CONSTRAINT [PK_Matriculas] PRIMARY KEY ([Id]);
ALTER TABLE [aca].[ModulosFormativos] ADD CONSTRAINT [PK_ModulosFormativos] PRIMARY KEY ([Id]);
ALTER TABLE [aca].[MovimientosMatricula] ADD CONSTRAINT [PK_MovimientosMatricula] PRIMARY KEY ([Id]);
ALTER TABLE [aca].[Periodos] ADD CONSTRAINT [PK_Periodos] PRIMARY KEY ([Id]);
ALTER TABLE [aca].[Programas] ADD CONSTRAINT [PK_Programas] PRIMARY KEY ([Id]);
ALTER TABLE [aca].[Secciones] ADD CONSTRAINT [PK_Secciones] PRIMARY KEY ([Id]);
ALTER TABLE [aca].[UnidadesDidacticas] ADD CONSTRAINT [PK_UnidadesDidacticas] PRIMARY KEY ([Id]);
ALTER TABLE [asi].[Asistencias] ADD CONSTRAINT [PK_Asistencias] PRIMARY KEY ([Id]);
ALTER TABLE [asi].[JustificacionesInasistencia] ADD CONSTRAINT [PK_Justificaciones] PRIMARY KEY ([Id]);
ALTER TABLE [asi].[SesionesAsistencia] ADD CONSTRAINT [PK_SesionesAsistencia] PRIMARY KEY ([Id]);
ALTER TABLE [aud].[Auditoria] ADD CONSTRAINT [PK_Auditoria] PRIMARY KEY ([Id]);
ALTER TABLE [aud].[EventosAcceso] ADD CONSTRAINT [PK_EventosAcceso] PRIMARY KEY ([Id]);
ALTER TABLE [doc].[Adjuntos] ADD CONSTRAINT [PK_Adjuntos] PRIMARY KEY ([Id]);
ALTER TABLE [doc].[Correlativos] ADD CONSTRAINT [PK_Correlativos] PRIMARY KEY ([Tipo],[Anio]);
ALTER TABLE [doc].[EmisionesDocumento] ADD CONSTRAINT [PK_EmisionesDocumento] PRIMARY KEY ([Id]);
ALTER TABLE [evl].[Evaluaciones] ADD CONSTRAINT [PK_Evaluaciones] PRIMARY KEY ([Id]);
ALTER TABLE [evl].[HistorialNotas] ADD CONSTRAINT [PK_HistorialNotas] PRIMARY KEY ([Id]);
ALTER TABLE [evl].[IndicadoresLogro] ADD CONSTRAINT [PK_IndicadoresLogro] PRIMARY KEY ([Id]);
ALTER TABLE [evl].[Notas] ADD CONSTRAINT [PK_Notas] PRIMARY KEY ([Id]);
ALTER TABLE [evl].[RegistrosAuxiliares] ADD CONSTRAINT [UQ_RegAux_Seccion] UNIQUE ([SeccionId]);
ALTER TABLE [evl].[ResultadosUnidad] ADD CONSTRAINT [UQ_Resultados_Matricula] UNIQUE ([MatriculaId]);
ALTER TABLE [seg].[Permisos] ADD CONSTRAINT [UQ_Permisos_Clave] UNIQUE ([Clave]);
ALTER TABLE [seg].[Personas] ADD CONSTRAINT [UQ_Personas_Documento] UNIQUE ([TipoDocumento],[NumeroDocumento]);
ALTER TABLE [seg].[Roles] ADD CONSTRAINT [UQ_Roles_Nombre] UNIQUE ([Nombre]);
ALTER TABLE [seg].[Sesiones] ADD CONSTRAINT [UQ_Sesiones_TokenHash] UNIQUE ([TokenHash]);
ALTER TABLE [seg].[Usuarios] ADD CONSTRAINT [UQ_Usuarios_Persona] UNIQUE ([PersonaId]);
ALTER TABLE [sis].[Politicas] ADD CONSTRAINT [UQ_Politicas_Version] UNIQUE ([Clave],[VigenteDesde]);
ALTER TABLE [aca].[Docentes] ADD CONSTRAINT [UQ_Docentes_Persona] UNIQUE ([PersonaId]);
ALTER TABLE [aca].[Estudiantes] ADD CONSTRAINT [UQ_Estudiantes_Persona] UNIQUE ([PersonaId]);
ALTER TABLE [aca].[Matriculas] ADD CONSTRAINT [UQ_Matricula] UNIQUE ([EstudianteId],[SeccionId]);
ALTER TABLE [aca].[ModulosFormativos] ADD CONSTRAINT [UQ_Modulos_Codigo] UNIQUE ([ProgramaId],[Codigo]);
ALTER TABLE [aca].[Periodos] ADD CONSTRAINT [UQ_Periodos_Nombre] UNIQUE ([Nombre]);
ALTER TABLE [aca].[Programas] ADD CONSTRAINT [UQ_Programas_Codigo] UNIQUE ([Codigo]);
ALTER TABLE [aca].[Secciones] ADD CONSTRAINT [UQ_Secciones] UNIQUE ([UnidadDidacticaId],[PeriodoId],[Codigo]);
ALTER TABLE [aca].[UnidadesDidacticas] ADD CONSTRAINT [UQ_UD_Codigo] UNIQUE ([ModuloFormativoId],[Codigo]);
ALTER TABLE [asi].[Asistencias] ADD CONSTRAINT [UQ_Asistencia] UNIQUE ([SesionId],[MatriculaId]);
ALTER TABLE [doc].[EmisionesDocumento] ADD CONSTRAINT [UQ_Emisiones_Numero] UNIQUE ([Tipo],[Anio],[Numero]);
ALTER TABLE [evl].[Evaluaciones] ADD CONSTRAINT [UQ_Eval_Orden] UNIQUE ([IndicadorLogroId],[Orden]);
ALTER TABLE [evl].[IndicadoresLogro] ADD CONSTRAINT [UQ_IL_Orden] UNIQUE ([RegistroAuxiliarId],[Orden]);
ALTER TABLE [evl].[Notas] ADD CONSTRAINT [UQ_Notas] UNIQUE ([MatriculaId],[EvaluacionId]);
ALTER TABLE [seg].[Usuarios] ADD CONSTRAINT [UQ_Usuarios_Codigo] UNIQUE ([CodigoInstitucional]);
ALTER TABLE [aca].[Estudiantes] ADD CONSTRAINT [UQ_Estudiantes_Codigo] UNIQUE ([CodigoEstudiante]);
ALTER TABLE [aca].[AsignacionesDocentes] ADD CONSTRAINT [CK_Asig_Fechas] CHECK ([FechaFin] IS NULL OR [FechaFin]>=[FechaInicio]);
ALTER TABLE [aca].[Estudiantes] ADD CONSTRAINT [CK_Estudiantes_Estado] CHECK ([Estado]='Egresado' OR [Estado]='Retirado' OR [Estado]='Activo');
ALTER TABLE [aca].[Matriculas] ADD CONSTRAINT [CK_Matriculas_Estado] CHECK ([Estado]='Reincorporada' OR [Estado]='Retirada' OR [Estado]='Activa');
ALTER TABLE [aca].[MovimientosMatricula] ADD CONSTRAINT [CK_MovMat_Tipo] CHECK ([Tipo]='Reincorporacion' OR [Tipo]='Retiro');
ALTER TABLE [aca].[Periodos] ADD CONSTRAINT [CK_Periodos_Estado] CHECK ([Estado]='Cerrado' OR [Estado]='EnEvaluacion' OR [Estado]='Abierto' OR [Estado]='Planificado');
ALTER TABLE [aca].[Periodos] ADD CONSTRAINT [CK_Periodos_Fechas] CHECK ([FechaFin]>[FechaInicio]);
ALTER TABLE [aca].[Secciones] ADD CONSTRAINT [CK_Secciones_Cupo] CHECK ([CupoMaximo]>(0));
ALTER TABLE [aca].[UnidadesDidacticas] ADD CONSTRAINT [CK_UD_Creditos] CHECK ([Creditos]>(0));
ALTER TABLE [aca].[UnidadesDidacticas] ADD CONSTRAINT [CK_UD_Horas] CHECK ([HorasTotales]>(0));
ALTER TABLE [asi].[Asistencias] ADD CONSTRAINT [CK_Asistencias_Estado] CHECK ([Estado]='Justificada' OR [Estado]='Tardanza' OR [Estado]='Falta' OR [Estado]='Presente');
ALTER TABLE [asi].[JustificacionesInasistencia] ADD CONSTRAINT [CK_Justif_Estado] CHECK ([Estado]='Rechazada' OR [Estado]='Aprobada' OR [Estado]='Pendiente');
ALTER TABLE [asi].[JustificacionesInasistencia] ADD CONSTRAINT [CK_Justif_Resolucion] CHECK ([Estado]='Pendiente' OR [FechaResolucionUtc] IS NOT NULL AND [ResueltaPorUsuarioId] IS NOT NULL);
ALTER TABLE [asi].[SesionesAsistencia] ADD CONSTRAINT [CK_SesionesAsist_Anulacion] CHECK ([Anulada]=(0) OR [MotivoAnulacion] IS NOT NULL);
ALTER TABLE [asi].[SesionesAsistencia] ADD CONSTRAINT [CK_SesionesAsist_Estado] CHECK ([EstadoRegistro]='Cerrada' OR [EstadoRegistro]='EnRegistro' OR [EstadoRegistro]='Pendiente');
ALTER TABLE [asi].[SesionesAsistencia] ADD CONSTRAINT [CK_SesionesAsist_Horas] CHECK ([HorasAcademicas]>(0));
ALTER TABLE [aud].[Auditoria] ADD CONSTRAINT [CK_Auditoria_JsonAnt] CHECK ([ValoresAnteriores] IS NULL OR isjson([ValoresAnteriores])=(1));
ALTER TABLE [aud].[Auditoria] ADD CONSTRAINT [CK_Auditoria_JsonNue] CHECK ([ValoresNuevos] IS NULL OR isjson([ValoresNuevos])=(1));
ALTER TABLE [aud].[Auditoria] ADD CONSTRAINT [CK_Auditoria_Operacion] CHECK ([Operacion]='EVENTO' OR [Operacion]='SOFTDELETE' OR [Operacion]='DELETE' OR [Operacion]='UPDATE' OR [Operacion]='INSERT');
ALTER TABLE [aud].[EventosAcceso] ADD CONSTRAINT [CK_EventosAcceso_Resultado] CHECK ([Resultado]='CambioPassword' OR [Resultado]='CierreSesion' OR [Resultado]='Bloqueado' OR [Resultado]='Fallo' OR [Resultado]='Exito');
ALTER TABLE [doc].[Adjuntos] ADD CONSTRAINT [CK_Adjuntos_Tamano] CHECK ([TamanoBytes]>(0));
ALTER TABLE [doc].[Correlativos] ADD CONSTRAINT [CK_Correlativos_Numero] CHECK ([UltimoNumero]>=(0));
ALTER TABLE [doc].[Correlativos] ADD CONSTRAINT [CK_Correlativos_Tipo] CHECK ([Tipo]='Certificado' OR [Tipo]='Acta');
ALTER TABLE [doc].[EmisionesDocumento] ADD CONSTRAINT [CK_Emisiones_Destino] CHECK ([Tipo]='Acta' AND [SeccionId] IS NOT NULL AND [EstudianteId] IS NULL OR [Tipo]='Certificado' AND [EstudianteId] IS NOT NULL AND [SeccionId] IS NULL);
ALTER TABLE [doc].[EmisionesDocumento] ADD CONSTRAINT [CK_Emisiones_Estado] CHECK ([Estado]='Anulada' OR [Estado]='Reemplazada' OR [Estado]='Vigente');
ALTER TABLE [doc].[EmisionesDocumento] ADD CONSTRAINT [CK_Emisiones_Numero] CHECK ([Anio]>=(2000) AND [Numero]>(0));
ALTER TABLE [doc].[EmisionesDocumento] ADD CONSTRAINT [CK_Emisiones_Tipo] CHECK ([Tipo]='Certificado' OR [Tipo]='Acta');
ALTER TABLE [evl].[Evaluaciones] ADD CONSTRAINT [CK_Eval_Peso] CHECK ([PesoInterno]>(0) AND [PesoInterno]<=(100));
ALTER TABLE [evl].[HistorialNotas] ADD CONSTRAINT [CK_HistNotas_Motivo] CHECK ([Tipo]<>'Subsanacion' OR [Motivo] IS NOT NULL);
ALTER TABLE [evl].[HistorialNotas] ADD CONSTRAINT [CK_HistNotas_Tipo] CHECK ([Tipo]='Subsanacion' OR [Tipo]='Modificacion' OR [Tipo]='Registro');
ALTER TABLE [evl].[IndicadoresLogro] ADD CONSTRAINT [CK_IL_Ponderacion] CHECK ([Ponderacion]>(0) AND [Ponderacion]<=(100));
ALTER TABLE [evl].[Notas] ADD CONSTRAINT [CK_Notas_Publicacion] CHECK ([EstaPublicada]=(0) AND [PublicadaUtc] IS NULL OR [EstaPublicada]=(1) AND [Valor] IS NOT NULL AND [PublicadaUtc] IS NOT NULL);
ALTER TABLE [evl].[Notas] ADD CONSTRAINT [CK_Notas_Rango] CHECK ([Valor] IS NULL OR [Valor]>=(0) AND [Valor]<=(20));
ALTER TABLE [evl].[RegistrosAuxiliares] ADD CONSTRAINT [CK_RegAux_Cierre] CHECK ([Estado]<>'Cerrado' OR [CerradoPorUsuarioId] IS NOT NULL AND [CerradoUtc] IS NOT NULL AND [HashCierre] IS NOT NULL);
ALTER TABLE [evl].[RegistrosAuxiliares] ADD CONSTRAINT [CK_RegAux_Estado] CHECK ([Estado]='Reabierto' OR [Estado]='Cerrado' OR [Estado]='EnRegistro' OR [Estado]='Configurado' OR [Estado]='Borrador');
ALTER TABLE [evl].[RegistrosAuxiliares] ADD CONSTRAINT [CK_RegAux_PoliticasJson] CHECK ([PoliticasCierreJson] IS NULL OR isjson([PoliticasCierreJson])=(1));
ALTER TABLE [evl].[ResultadosUnidad] ADD CONSTRAINT [CK_Resultados_Dpi] CHECK ([EstadoDpi]='Confirmado' OR [EstadoDpi]='Provisional' OR [EstadoDpi]='Ninguno');
ALTER TABLE [evl].[ResultadosUnidad] ADD CONSTRAINT [CK_Resultados_NotaFinal] CHECK ([NotaFinal] IS NULL OR [NotaFinal]>=(0) AND [NotaFinal]<=(20));
ALTER TABLE [evl].[ResultadosUnidad] ADD CONSTRAINT [CK_Resultados_Situacion] CHECK ([Situacion]='DPI' OR [Situacion]='Desaprobado' OR [Situacion]='Aprobado' OR [Situacion]='Pendiente');
ALTER TABLE [evl].[SolicitudesRectificacion] ADD CONSTRAINT [CK_SolRect_Estado] CHECK ([Estado]='Rechazada' OR [Estado]='Aprobada' OR [Estado]='EnRevision' OR [Estado]='Pendiente');
ALTER TABLE [evl].[SolicitudesRectificacion] ADD CONSTRAINT [CK_SolRect_Motivo] CHECK (len(ltrim(rtrim([Motivo])))>=(20));
ALTER TABLE [evl].[SolicitudesRectificacion] ADD CONSTRAINT [CK_SolRect_Resolucion] CHECK (NOT ([Estado]='Rechazada' OR [Estado]='Aprobada') OR [FechaResolucionUtc] IS NOT NULL AND [RevisadaPorUsuarioId] IS NOT NULL);
ALTER TABLE [evl].[SolicitudesRectificacion] ADD CONSTRAINT [CK_SolRect_Valor] CHECK ([ValorPropuesto]>=(0) AND [ValorPropuesto]<=(20));
ALTER TABLE [seg].[FotosPerfil] ADD CONSTRAINT [CK_FotosPerfil_Retiro] CHECK ([EsVigente]=(1) OR [RetiradaUtc] IS NOT NULL);
ALTER TABLE [seg].[FotosPerfil] ADD CONSTRAINT [CK_FotosPerfil_Tamano] CHECK ([TamanoBytes]>(0));
ALTER TABLE [seg].[FotosPerfil] ADD CONSTRAINT [CK_FotosPerfil_Tipo] CHECK ([TipoContenido]='image/webp' OR [TipoContenido]='image/png' OR [TipoContenido]='image/jpeg');
ALTER TABLE [seg].[Personas] ADD CONSTRAINT [CK_Personas_FormatoDni] CHECK ([TipoDocumento]<>'DNI' OR len([NumeroDocumento])=(8) AND NOT [NumeroDocumento] like '%[^0-9]%');
ALTER TABLE [seg].[Personas] ADD CONSTRAINT [CK_Personas_TipoDocumento] CHECK ([TipoDocumento]='OTR' OR [TipoDocumento]='CPP' OR [TipoDocumento]='PAS' OR [TipoDocumento]='CE' OR [TipoDocumento]='DNI');
ALTER TABLE [seg].[Sesiones] ADD CONSTRAINT [CK_Sesiones_Vigencia] CHECK ([ExpiraUtc]>[CreadaUtc]);
ALTER TABLE [seg].[SolicitudesCorreccionDatos] ADD CONSTRAINT [CK_SolCorreccion_Estado] CHECK ([Estado]='Rechazada' OR [Estado]='Aprobada' OR [Estado]='Pendiente');
ALTER TABLE [seg].[TokensRecuperacion] ADD CONSTRAINT [CK_TokensRecuperacion_Intentos] CHECK ([Intentos]<=(5));
ALTER TABLE [seg].[TokensRecuperacion] ADD CONSTRAINT [CK_TokensRecuperacion_Vigencia] CHECK ([ExpiraUtc]>[CreadoUtc]);
ALTER TABLE [seg].[Usuarios] ADD CONSTRAINT [CK_Usuarios_Algoritmo] CHECK ([PasswordAlgoritmo]='SHA2-256-UTF8-SALT' OR [PasswordAlgoritmo]='SHA2-256' OR [PasswordAlgoritmo]='PBKDF2-HMAC-SHA256');
ALTER TABLE [seg].[Usuarios] ADD CONSTRAINT [CK_Usuarios_Iteraciones] CHECK ([PasswordIteraciones]>=(100000));
ALTER TABLE [sis].[ColaCorreos] ADD CONSTRAINT [CK_Cola_Estado] CHECK ([Estado]='Fallido' OR [Estado]='Enviado' OR [Estado]='Pendiente');
ALTER TABLE [sis].[Politicas] ADD CONSTRAINT [CK_Politicas_Porcentajes] CHECK (NOT ([Clave]='Asistencia_AlertaAvisoPorcentaje' OR [Clave]='Asistencia_AlertaCriticaPorcentaje' OR [Clave]='Asistencia_DpiPorcentaje') OR TRY_CAST([Valor] AS [decimal](18,4)) IS NOT NULL AND (TRY_CAST([Valor] AS [decimal](18,4))>=(0) AND TRY_CAST([Valor] AS [decimal](18,4))<=(100)));
ALTER TABLE [sis].[Politicas] ADD CONSTRAINT [CK_Politicas_TardanzasPositivas] CHECK ([Clave]<>'Asistencia_TardanzasPorFalta' OR TRY_CAST([Valor] AS [decimal](18,4)) IS NOT NULL AND TRY_CAST([Valor] AS [decimal](18,4))>(0));
ALTER TABLE [sis].[Politicas] ADD CONSTRAINT [CK_Politicas_Tipo] CHECK ([TipoDato]='Booleano' OR [TipoDato]='Texto' OR [TipoDato]='Decimal' OR [TipoDato]='Entero');
ALTER TABLE [sis].[Politicas] ADD CONSTRAINT [CK_Politicas_ValorSegunTipo] CHECK ([TipoDato]='Entero' AND TRY_CAST([Valor] AS [int]) IS NOT NULL OR [TipoDato]='Decimal' AND TRY_CAST([Valor] AS [decimal](18,4)) IS NOT NULL OR [TipoDato]='Booleano' AND ([Valor]=N'1' OR [Valor]=N'0') OR [TipoDato]='Texto');
ALTER TABLE [sis].[RegistroRespaldos] ADD CONSTRAINT [CK_Resp_Origen] CHECK ([Origen]='Manual' OR [Origen]='Programado');
ALTER TABLE [sis].[RegistroRespaldos] ADD CONSTRAINT [CK_Resp_Resultado] CHECK ([Resultado]='Fallido' OR [Resultado]='Exitoso' OR [Resultado]='EnCurso');
ALTER TABLE [sis].[RegistroRespaldos] ADD CONSTRAINT [CK_Resp_Tipo] CHECK ([Tipo]='Log' OR [Tipo]='Diferencial' OR [Tipo]='Completo');
ALTER TABLE [sis].[VerificacionesRestauracion] ADD CONSTRAINT [CK_Verif_Json] CHECK ([DetalleChecks] IS NULL OR isjson([DetalleChecks])=(1));
ALTER TABLE [sis].[VerificacionesRestauracion] ADD CONSTRAINT [CK_Verif_Resultado] CHECK ([Resultado]='Fallido' OR [Resultado]='Exitoso' OR [Resultado]='EnCurso');
GO
CREATE UNIQUE INDEX [UX_SolRect_Abierta] ON [evl].[SolicitudesRectificacion] ([NotaId]) WHERE ([Estado] IN ('Pendiente', 'EnRevision'));
CREATE UNIQUE INDEX [UX_FotosPerfil_Vigente] ON [seg].[FotosPerfil] ([PersonaId]) WHERE ([EsVigente]=(1));
CREATE INDEX [IX_Sesiones_Usuario] ON [seg].[Sesiones] ([UsuarioId],[CreadaUtc] DESC);
CREATE INDEX [IX_TokensRecuperacion_Usuario_Creado] ON [seg].[TokensRecuperacion] ([UsuarioId],[CreadoUtc] DESC);
CREATE UNIQUE INDEX [UX_Usuarios_Correo] ON [seg].[Usuarios] ([CorreoInstitucional]) WHERE ([CorreoInstitucional] IS NOT NULL);
CREATE INDEX [IX_ColaCorreos_Pendientes] ON [sis].[ColaCorreos] ([Estado],[ProximoIntentoUtc]);
CREATE INDEX [IX_Notif_Usuario] ON [sis].[Notificaciones] ([UsuarioId],[EsLeida],[CreadaUtc] DESC);
CREATE INDEX [IX_Asig_AsignadaPorUsuario] ON [aca].[AsignacionesDocentes] ([AsignadaPorUsuarioId]);
CREATE INDEX [IX_Asig_Docente] ON [aca].[AsignacionesDocentes] ([DocenteId]) WHERE ([FechaFin] IS NULL);
CREATE UNIQUE INDEX [UX_Asig_Vigente] ON [aca].[AsignacionesDocentes] ([SeccionId]) WHERE ([FechaFin] IS NULL);
CREATE INDEX [IX_Matriculas_Seccion] ON [aca].[Matriculas] ([SeccionId]);
CREATE INDEX [IX_Secciones_Periodo] ON [aca].[Secciones] ([PeriodoId]);
CREATE INDEX [IX_Asistencias_Matricula] ON [asi].[Asistencias] ([MatriculaId]);
CREATE UNIQUE INDEX [UX_Justif_Vigente] ON [asi].[JustificacionesInasistencia] ([AsistenciaId]) WHERE ([Estado] IN ('Pendiente', 'Aprobada'));
CREATE INDEX [IX_SesionesAsist_Seccion] ON [asi].[SesionesAsistencia] ([SeccionId],[EstadoRegistro],[Fecha]);
CREATE INDEX [IX_Auditoria_Entidad] ON [aud].[Auditoria] ([Entidad],[EntidadId],[FechaUtc]);
CREATE INDEX [IX_Auditoria_Usuario] ON [aud].[Auditoria] ([UsuarioId],[FechaUtc]);
CREATE INDEX [IX_EventosAcceso_Usuario] ON [aud].[EventosAcceso] ([UsuarioId],[FechaUtc] DESC);
CREATE INDEX [IX_Emisiones_Estudiante] ON [doc].[EmisionesDocumento] ([EstudianteId]) WHERE ([EstudianteId] IS NOT NULL);
CREATE INDEX [IX_Emisiones_Seccion] ON [doc].[EmisionesDocumento] ([SeccionId]) WHERE ([SeccionId] IS NOT NULL);
CREATE INDEX [IX_HistNotas_Nota] ON [evl].[HistorialNotas] ([NotaId],[FechaUtc]);
CREATE INDEX [IX_HistorialNotas_Usuario] ON [evl].[HistorialNotas] ([UsuarioId],[FechaUtc]);
CREATE INDEX [IX_Notas_Evaluacion] ON [evl].[Notas] ([EvaluacionId]);
CREATE INDEX [IX_Notas_RegistradaPorUsuario] ON [evl].[Notas] ([RegistradaPorUsuarioId]);
GO
INSERT INTO [aca].[Periodos] ([Id],[Nombre],[Estado],[FechaInicio],[FechaFin]) VALUES
('8e85c747-126a-4308-918e-e6a684efb154',N'2026-I',N'Abierto','2026-01-01T00:00:00.000','2026-07-31T00:00:00.000')
;
INSERT INTO [aca].[Programas] ([Id],[Codigo],[Nombre],[EstaActivo]) VALUES
('43161a48-ce37-4a91-1d3f-0597959adafa',N'J2662-3-001',N'Administración de Empresas',1),
('7831bd77-a904-3e98-56cc-241b57b946a3',N'J2662-3-002',N'Contabilidad',1),
('c46abb24-b8fd-f111-957b-28cdc462cb4c',N'ASIS-ADM',N'Asistencia Administrativa',1),
('c56abb24-b8fd-f111-957b-28cdc462cb4c',N'ELEC-IND',N'Electricidad Industrial',1),
('c66abb24-b8fd-f111-957b-28cdc462cb4c',N'MECA-AUT',N'Mecatrónica Automotriz',1),
('c76abb24-b8fd-f111-957b-28cdc462cb4c',N'MEC-PROD',N'Mecánica de Producción Industrial',1),
('ae83ddf8-2597-7418-d6ca-3e5f711918eb',N'J2662-3-003',N'Desarrollo de Sistemas de Información',1),
('380599d9-6d89-4370-8026-7f991d6014f1',N'OLD-380599D96D894370',N'Programa Académico',0)
;
SET IDENTITY_INSERT [aud].[EventosAcceso] ON;
INSERT INTO [aud].[EventosAcceso] ([Id],[UsuarioId],[CodigoIntentado],[Resultado],[DireccionIp],[NombreEquipo],[FechaUtc]) VALUES
(1,'9ec15782-a449-4356-aa76-b75cd6e5807b',N'DEMO-JCT50',N'Exito',NULL,N'AS75896529','2026-12-23T03:09:48.960'),
(2,'9ec15782-a449-4356-aa76-b75cd6e5807b',N'DEMO-JCT50',N'CambioPassword',NULL,N'AS75896529','2026-12-23T03:11:18.960'),
(3,'9ec15782-a449-4356-aa76-b75cd6e5807b',N'DEMO-JCT50',N'CierreSesion',NULL,N'AS75896529','2026-12-23T03:12:22.251'),
(4,NULL,N'9EC15782-A449-4356-A',N'Fallo',NULL,N'AS75896529','2026-12-23T03:13:42.420'),
(5,'9ec15782-a449-4356-aa76-b75cd6e5807b',N'DEMO-JCT50',N'Exito',NULL,N'AS75896529','2026-12-23T03:14:23.760'),
(6,'9ec15782-a449-4356-aa76-b75cd6e5807b',N'DEMO-JCT50',N'CierreSesion',NULL,N'AS75896529','2026-12-23T03:27:25.741'),
(7,'9ec15782-a449-4356-aa76-b75cd6e5807b',N'DEMO-JCT50',N'Fallo',NULL,N'AS75896529','2026-12-23T03:33:07.295'),
(8,'9ec15782-a449-4356-aa76-b75cd6e5807b',N'DEMO-JCT50',N'Fallo',NULL,N'AS75896529','2026-12-23T03:33:38.255'),
(9,'9ec15782-a449-4356-aa76-b75cd6e5807b',N'DEMO-JCT50',N'Exito',NULL,N'AS75896529','2026-12-23T03:34:23.698'),
(10,'9ec15782-a449-4356-aa76-b75cd6e5807b',N'DEMO-JCT50',N'CierreSesion',NULL,N'AS75896529','2026-12-23T04:06:00.350'),
(11,'9ec15782-a449-4356-aa76-b75cd6e5807b',N'DEMO-JCT50',N'Exito',NULL,N'AS75896529','2026-12-23T04:17:18.141'),
(12,'9ec15782-a449-4356-aa76-b75cd6e5807b',N'DEMO-JCT50',N'CierreSesion',NULL,N'AS75896529','2026-12-23T04:21:48.742'),
(13,'9ec15782-a449-4356-aa76-b75cd6e5807b',N'DEMO-JCT50',N'Fallo',NULL,N'AS75896529','2026-12-23T10:55:08.064'),
(14,'9ec15782-a449-4356-aa76-b75cd6e5807b',N'DEMO-JCT50',N'Exito',NULL,N'AS75896529','2026-12-23T10:55:20.331'),
(15,'9ec15782-a449-4356-aa76-b75cd6e5807b',N'DEMO-JCT50',N'CierreSesion',NULL,N'AS75896529','2026-12-23T10:58:53.694'),
(16,'9ec15782-a449-4356-aa76-b75cd6e5807b',N'DEMO-JCT50',N'Exito',NULL,N'AS75896529','2026-12-23T11:02:28.839'),
(17,'9ec15782-a449-4356-aa76-b75cd6e5807b',N'DEMO-JCT50',N'CierreSesion',NULL,N'AS75896529','2026-12-23T11:59:52.271'),
(18,'9ec15782-a449-4356-aa76-b75cd6e5807b',N'DEMO-JCT50',N'Exito',NULL,N'AS75896529','2026-12-23T12:00:36.632'),
(19,'9ec15782-a449-4356-aa76-b75cd6e5807b',N'DEMO-JCT50',N'CierreSesion',NULL,N'AS75896529','2026-12-23T12:18:17.638'),
(20,'9ec15782-a449-4356-aa76-b75cd6e5807b',N'DEMO-JCT50',N'Exito',NULL,N'AS75896529','2026-12-23T14:57:14.972'),
(21,'9ec15782-a449-4356-aa76-b75cd6e5807b',N'DEMO-JCT50',N'CierreSesion',NULL,N'AS75896529','2026-12-23T15:19:51.185'),
(22,'9ec15782-a449-4356-aa76-b75cd6e5807b',N'DEMO-JCT50',N'Exito',NULL,N'AS75896529','2026-12-23T15:20:42.145'),
(23,'9ec15782-a449-4356-aa76-b75cd6e5807b',N'DEMO-JCT50',N'CierreSesion',NULL,N'AS75896529','2026-12-23T15:37:42.428'),
(24,'9ec15782-a449-4356-aa76-b75cd6e5807b',N'DEMO-JCT50',N'Fallo',NULL,N'AS75896529','2026-12-23T15:47:30.403'),
(25,'9ec15782-a449-4356-aa76-b75cd6e5807b',N'DEMO-JCT50',N'Exito',NULL,N'AS75896529','2026-12-23T15:47:54.406'),
(26,'9ec15782-a449-4356-aa76-b75cd6e5807b',N'DEMO-JCT50',N'CierreSesion',NULL,N'AS75896529','2026-12-23T16:21:58.391'),
(27,'9ec15782-a449-4356-aa76-b75cd6e5807b',N'DEMO-JCT50',N'Exito',NULL,N'AS75896529','2026-12-23T16:23:40.208'),
(28,'9ec15782-a449-4356-aa76-b75cd6e5807b',N'DEMO-JCT50',N'CierreSesion',NULL,N'AS75896529','2026-12-23T16:26:34.571'),
(29,'9ec15782-a449-4356-aa76-b75cd6e5807b',N'DEMO-JCT50',N'Fallo',NULL,N'AS75896529','2026-12-23T17:33:03.873'),
(30,'9ec15782-a449-4356-aa76-b75cd6e5807b',N'DEMO-JCT50',N'Exito',NULL,N'AS75896529','2026-12-23T17:33:11.365'),
(31,'9ec15782-a449-4356-aa76-b75cd6e5807b',N'DEMO-JCT50',N'CierreSesion',NULL,N'AS75896529','2026-12-23T17:41:21.472')
;
SET IDENTITY_INSERT [aud].[EventosAcceso] OFF;
INSERT INTO [doc].[Correlativos] ([Tipo],[Anio],[UltimoNumero]) VALUES
(N'Acta',2026,0),
(N'Certificado',2026,0)
;
INSERT INTO [seg].[Permisos] ([Id],[Clave],[Modulo],[Descripcion]) VALUES
('506e0e98-25d0-f111-9518-28cdc462cb4c',N'Perfil.VerPropio',N'Perfil',N'Ver su propio perfil'),
('516e0e98-25d0-f111-9518-28cdc462cb4c',N'Perfil.EditarPropio',N'Perfil',N'Editar teléfono, correo personal y preferencias'),
('526e0e98-25d0-f111-9518-28cdc462cb4c',N'Perfil.SubirFoto',N'Perfil',N'Subir o cambiar su foto de perfil'),
('536e0e98-25d0-f111-9518-28cdc462cb4c',N'Perfil.ExportarMisDatos',N'Perfil',N'Exportar sus datos personales'),
('546e0e98-25d0-f111-9518-28cdc462cb4c',N'Perfil.SolicitarCorreccion',N'Perfil',N'Solicitar corrección de datos institucionales'),
('556e0e98-25d0-f111-9518-28cdc462cb4c',N'Perfil.VerDniCompleto',N'Perfil',N'Ver el DNI completo de otras personas'),
('566e0e98-25d0-f111-9518-28cdc462cb4c',N'Perfil.RetirarFotoAjena',N'Perfil',N'Retirar una foto inapropiada con motivo'),
('576e0e98-25d0-f111-9518-28cdc462cb4c',N'Usuarios.Ver',N'Seguridad',N'Consultar cuentas'),
('586e0e98-25d0-f111-9518-28cdc462cb4c',N'Usuarios.Gestionar',N'Seguridad',N'Crear, activar y desactivar cuentas'),
('596e0e98-25d0-f111-9518-28cdc462cb4c',N'Usuarios.RestablecerPassword',N'Seguridad',N'Restablecer contraseñas con clave temporal'),
('5a6e0e98-25d0-f111-9518-28cdc462cb4c',N'Roles.Gestionar',N'Seguridad',N'Crear roles y asignar permisos'),
('5b6e0e98-25d0-f111-9518-28cdc462cb4c',N'Academico.Ver',N'Academico',N'Consultar la estructura académica'),
('5c6e0e98-25d0-f111-9518-28cdc462cb4c',N'Academico.Gestionar',N'Academico',N'Gestionar periodos, programas, módulos y unidades'),
('5d6e0e98-25d0-f111-9518-28cdc462cb4c',N'Estudiantes.Gestionar',N'Academico',N'Registrar y editar estudiantes'),
('5e6e0e98-25d0-f111-9518-28cdc462cb4c',N'Docentes.Gestionar',N'Academico',N'Registrar y editar docentes'),
('5f6e0e98-25d0-f111-9518-28cdc462cb4c',N'Matriculas.Gestionar',N'Academico',N'Matricular, retirar y reincorporar'),
('606e0e98-25d0-f111-9518-28cdc462cb4c',N'Asignaciones.Gestionar',N'Academico',N'Asignar docentes a secciones'),
('616e0e98-25d0-f111-9518-28cdc462cb4c',N'Importacion.Ejecutar',N'Academico',N'Importación masiva desde Excel/CSV'),
('626e0e98-25d0-f111-9518-28cdc462cb4c',N'Registro.Configurar',N'Evaluacion',N'Configurar indicadores y ponderaciones'),
('636e0e98-25d0-f111-9518-28cdc462cb4c',N'Registro.SolicitarCierre',N'Evaluacion',N'Solicitar el cierre del registro'),
('646e0e98-25d0-f111-9518-28cdc462cb4c',N'Registro.Cerrar',N'Evaluacion',N'Cerrar registros académicos'),
('656e0e98-25d0-f111-9518-28cdc462cb4c',N'Registro.Reabrir',N'Evaluacion',N'Reabrir un registro cerrado (con motivo)'),
('666e0e98-25d0-f111-9518-28cdc462cb4c',N'Notas.Registrar',N'Evaluacion',N'Registrar notas de sus secciones'),
('676e0e98-25d0-f111-9518-28cdc462cb4c',N'Notas.VerSeccionPropia',N'Evaluacion',N'Ver notas de sus secciones'),
('686e0e98-25d0-f111-9518-28cdc462cb4c',N'Notas.VerPropias',N'Evaluacion',N'Ver sus propias notas publicadas'),
('696e0e98-25d0-f111-9518-28cdc462cb4c',N'Notas.VerTodas',N'Evaluacion',N'Ver todas las notas'),
('6a6e0e98-25d0-f111-9518-28cdc462cb4c',N'Notas.Publicar',N'Evaluacion',N'Publicar notas a los estudiantes'),
('6b6e0e98-25d0-f111-9518-28cdc462cb4c',N'Asistencia.Registrar',N'Asistencia',N'Registrar asistencia de sus secciones'),
('6c6e0e98-25d0-f111-9518-28cdc462cb4c',N'Asistencia.VerSeccionPropia',N'Asistencia',N'Ver asistencia de sus secciones'),
('6d6e0e98-25d0-f111-9518-28cdc462cb4c',N'Asistencia.VerPropia',N'Asistencia',N'Ver su propia asistencia'),
('6e6e0e98-25d0-f111-9518-28cdc462cb4c',N'Asistencia.VerTodas',N'Asistencia',N'Ver toda la asistencia'),
('6f6e0e98-25d0-f111-9518-28cdc462cb4c',N'Asistencia.AnularSesion',N'Asistencia',N'Anular una sesión con motivo'),
('706e0e98-25d0-f111-9518-28cdc462cb4c',N'Justificaciones.Solicitar',N'Asistencia',N'Solicitar justificación de una falta'),
('716e0e98-25d0-f111-9518-28cdc462cb4c',N'Justificaciones.Resolver',N'Asistencia',N'Aprobar o rechazar justificaciones'),
('726e0e98-25d0-f111-9518-28cdc462cb4c',N'Rectificaciones.Solicitar',N'Control',N'Solicitar rectificación de una nota'),
('736e0e98-25d0-f111-9518-28cdc462cb4c',N'Rectificaciones.Resolver',N'Control',N'Aprobar o rechazar rectificaciones'),
('746e0e98-25d0-f111-9518-28cdc462cb4c',N'Subsanaciones.Ejecutar',N'Control',N'Ejecutar una subsanación de nota'),
('756e0e98-25d0-f111-9518-28cdc462cb4c',N'Actas.Generar',N'Documentos',N'Generar actas oficiales'),
('766e0e98-25d0-f111-9518-28cdc462cb4c',N'Certificados.Generar',N'Documentos',N'Generar certificados de estudios'),
('776e0e98-25d0-f111-9518-28cdc462cb4c',N'Documentos.Verificar',N'Documentos',N'Verificar la autenticidad de un documento'),
('786e0e98-25d0-f111-9518-28cdc462cb4c',N'Reportes.Propios',N'Reportes',N'Reportes de sus propios cursos o datos'),
('796e0e98-25d0-f111-9518-28cdc462cb4c',N'Reportes.Todos',N'Reportes',N'Todos los reportes y exportaciones'),
('7a6e0e98-25d0-f111-9518-28cdc462cb4c',N'Notificaciones.VerPropias',N'Sistema',N'Ver su bandeja de notificaciones'),
('7b6e0e98-25d0-f111-9518-28cdc462cb4c',N'Auditoria.Ver',N'Sistema',N'Ver el historial completo de cambios académicos'),
('7c6e0e98-25d0-f111-9518-28cdc462cb4c',N'Auditoria.VerAcceso',N'Sistema',N'Ver solo eventos de acceso (sin datos académicos)'),
('7d6e0e98-25d0-f111-9518-28cdc462cb4c',N'Politicas.Gestionar',N'Sistema',N'Modificar políticas académicas configurables'),
('7e6e0e98-25d0-f111-9518-28cdc462cb4c',N'Sistema.Configurar',N'Sistema',N'Configuración técnica del sistema'),
('7f6e0e98-25d0-f111-9518-28cdc462cb4c',N'Respaldos.Ver',N'Sistema',N'Ver el estado de los respaldos'),
('806e0e98-25d0-f111-9518-28cdc462cb4c',N'Respaldos.Gestionar',N'Sistema',N'Crear respaldos y verificar restauraciones')
;
INSERT INTO [seg].[Personas] ([Id],[TipoDocumento],[NumeroDocumento],[Nombres],[Apellidos],[FechaNacimiento],[Telefono],[CorreoPersonal],[EstaActivo],[FechaCreacionUtc],[FechaModificacionUtc]) VALUES
('d1000001-0000-0000-0000-000000000001',N'DNI',N'42101001',N'Rosa Isabel',N'Flores Ramos','1979-03-14T00:00:00.000',N'987654201',N'rflores@iestpjctello.edu.pe',1,'2026-12-23T13:24:02.489',NULL),
('d1000001-0000-0000-0000-000000000002',N'DNI',N'42101002',N'Jorge Luis',N'Reyes Torres','1975-08-22T00:00:00.000',N'987654202',N'jreyes@iestpjctello.edu.pe',1,'2026-12-23T13:24:02.489',NULL),
('d1000001-0000-0000-0000-000000000003',N'DNI',N'42101003',N'Carmen Elena',N'Vargas Peña','1982-11-05T00:00:00.000',N'987654203',N'cvargas@iestpjctello.edu.pe',1,'2026-12-23T13:24:02.489',NULL),
('d1000001-0000-0000-0000-000000000004',N'DNI',N'42101004',N'Lucía del Pilar',N'Aguirre Soto','1980-04-19T00:00:00.000',N'987654204',N'laguirre@iestpjctello.edu.pe',1,'2026-12-23T13:24:02.489',NULL),
('d1000001-0000-0000-0000-000000000005',N'DNI',N'42101005',N'Milagros Patricia',N'Huanca Quispe','1983-07-30T00:00:00.000',N'987654205',N'mhuanca@iestpjctello.edu.pe',1,'2026-12-23T13:24:02.489',NULL),
('d1000001-0000-0000-0000-000000000006',N'DNI',N'42101006',N'César Augusto',N'Palomino Díaz','1977-01-25T00:00:00.000',N'987654206',N'cpalomino@iestpjctello.edu.pe',1,'2026-12-23T13:24:02.489',NULL),
('d1000001-0000-0000-0000-000000000007',N'DNI',N'42101007',N'Sandra Noemí',N'Ccapa Luque','1981-09-12T00:00:00.000',N'987654207',N'sccapa@iestpjctello.edu.pe',1,'2026-12-23T13:24:02.489',NULL),
('d1000001-0000-0000-0000-000000000008',N'DNI',N'42101008',N'Walter Enrique',N'Benites Milla','1976-06-08T00:00:00.000',N'987654208',N'wbenites@iestpjctello.edu.pe',1,'2026-12-23T13:24:02.489',NULL),
('d1000001-0000-0000-0000-000000000009',N'DNI',N'42101009',N'Marco Antonio',N'Yucra Coyla','1978-02-17T00:00:00.000',N'987654209',N'myucra@iestpjctello.edu.pe',1,'2026-12-23T13:24:02.489',NULL),
('d1000001-0000-0000-0000-000000000010',N'DNI',N'42101010',N'Angel David',N'Quispe Ccoa','1984-10-03T00:00:00.000',N'987654210',N'aquisce@iestpjctello.edu.pe',1,'2026-12-23T13:24:02.489',NULL),
('d1000001-0000-0000-0000-000000000011',N'DNI',N'42101011',N'Felicitas María',N'Condori Apaza','1979-12-20T00:00:00.000',N'987654211',N'fcondori@iestpjctello.edu.pe',1,'2026-12-23T13:24:02.489',NULL),
('d1000001-0000-0000-0000-000000000012',N'DNI',N'42101012',N'Roberto Carlos',N'Mamani Zarate','1972-05-28T00:00:00.000',N'987654212',N'rmamani@iestpjctello.edu.pe',1,'2026-12-23T13:24:02.489',NULL),
('d1000001-0000-0000-0000-000000000013',N'DNI',N'42101013',N'Dante Aurelio',N'Puma Ccari','1980-08-14T00:00:00.000',N'987654213',N'dpuma@iestpjctello.edu.pe',1,'2026-12-23T13:24:02.489',NULL),
('d1000001-0000-0000-0000-000000000014',N'DNI',N'42101014',N'Hugo Rolando',N'Coaquira Ticona','1975-03-07T00:00:00.000',N'987654214',N'hcoaquira@iestpjctello.edu.pe',1,'2026-12-23T13:24:02.489',NULL),
('d1000001-0000-0000-0000-000000000015',N'DNI',N'42101015',N'Juan Pablo',N'Lazo Medina','1978-11-29T00:00:00.000',N'987654215',N'jlazo@iestpjctello.edu.pe',1,'2026-12-23T13:24:02.489',NULL),
('d1000001-0000-0000-0000-000000000016',N'DNI',N'42101016',N'David Javier',N'Cahuana Ramos','1981-04-11T00:00:00.000',N'987654216',N'dcahuana@iestpjctello.edu.pe',1,'2026-12-23T13:24:02.489',NULL),
('d1000001-0000-0000-0000-000000000017',N'DNI',N'42101017',N'Enrique Martín',N'Sucari Luque','1976-07-23T00:00:00.000',N'987654217',N'esucari@iestpjctello.edu.pe',1,'2026-12-23T13:24:02.489',NULL),
('d1000001-0000-0000-0000-000000000018',N'DNI',N'42101018',N'Patricia Sofia',N'Villafuerte Cruz','1983-01-16T00:00:00.000',N'987654218',N'pvillafuerte@iestpjctello.edu.pe',1,'2026-12-23T13:24:02.489',NULL),
('1b8fdb57-00d5-457b-b662-02f0b3a0752f',N'DNI',N'87654400',N'Xiomara',N'Rodriguez Ramos','1996-07-07T00:00:00.000',N'97654400',N'xiomara.rodriguez@gmail.com',1,'2026-12-23T13:32:30.123',NULL),
('0f784dc6-17af-4166-9a0e-0578a7a8af57',N'DNI',N'87654410',N'Humberto',N'Coyla Huaman','2000-05-17T00:00:00.000',N'97654410',N'humberto.coyla@gmail.com',1,'2026-12-23T13:32:30.133',NULL),
('1652aaa1-7438-45c2-8773-05c75e4fec1d',N'DNI',N'87654362',N'Rodrigo',N'Garcia Huaman','2000-05-05T00:00:00.000',N'97654362',N'rodrigo.garcia@gmail.com',1,'2026-12-23T13:32:30.088',NULL),
('c2b66989-62c4-4650-87e3-070a434e1332',N'DNI',N'87654427',N'Angelica',N'Benites Medina','1999-04-16T00:00:00.000',N'97654427',N'angelica.benites@gmail.com',1,'2026-12-23T13:32:30.150',NULL),
('f058a7e7-22e8-48e3-9c9e-0a979233321e',N'DNI',N'87654425',N'Brayan',N'Puma Huaman','1997-02-14T00:00:00.000',N'97654425',N'brayan.puma@gmail.com',1,'2026-12-23T13:32:30.150',NULL),
('2664677f-cc4e-4288-92fc-0ee3db53fe0b',N'DNI',N'87654325',N'Daniela',N'Flores Leon','1999-04-04T00:00:00.000',N'97654325',N'daniela.flores@gmail.com',1,'2026-12-23T13:32:30.041',NULL),
('e8f21d33-8c54-424c-be5f-0f33f253895a',N'DNI',N'87654407',N'Brayan',N'Puma Apaza','1997-02-14T00:00:00.000',N'97654407',N'brayan.puma@gmail.com',1,'2026-12-23T13:32:30.128',NULL),
('e719b214-9d6b-41ff-a737-11749d424538',N'DNI',N'87654403',N'Wendy',N'Perez Leon','1999-10-10T00:00:00.000',N'97654403',N'wendy.perez@gmail.com',1,'2026-12-23T13:32:30.123',NULL),
('659a9d78-fb62-4393-a1ba-1472b5acdaec',N'DNI',N'87654358',N'Fiorella',N'Quispe Ccoa','1996-01-01T00:00:00.000',N'97654358',N'fiorella.quispe@gmail.com',1,'2026-12-23T13:32:30.083',NULL),
('7c995bc4-c57b-46ed-bde1-154eb01ddca5',N'DNI',N'87654422',N'Joel',N'Ccapa Apaza','2000-11-11T00:00:00.000',N'97654422',N'joel.ccapa@gmail.com',1,'2026-12-23T13:32:30.143',NULL),
('d4e6dab2-e2d0-4437-8226-156393f16524',N'DNI',N'87654369',N'Percy',N'Yucra Pena','2001-12-12T00:00:00.000',N'97654369',N'percy.yucra@gmail.com',1,'2026-12-23T13:32:30.093',NULL),
('c0fe07b7-8ae8-4338-8add-199db9852921',N'DNI',N'87654354',N'Renato',N'Lazo Pena','1998-03-15T00:00:00.000',N'97654354',N'renato.lazo@gmail.com',1,'2026-12-23T13:32:30.073',NULL),
('d9a8d9c2-688c-46ae-bf5f-1d930fc7cb3d',N'DNI',N'87654370',N'Yesenia',N'Condori Ramos','1996-01-13T00:00:00.000',N'97654370',N'yesenia.condori@gmail.com',1,'2026-12-23T13:32:30.093',NULL),
('c01fc855-fd6f-41c0-ab88-1f9673adb329',N'DNI',N'87654416',N'Rodrigo',N'Garcia Vega','2000-05-05T00:00:00.000',N'97654416',N'rodrigo.garcia@gmail.com',1,'2026-12-23T13:32:30.138',NULL),
('a80c9fb7-8fb2-4358-bb8a-1fe4a62f6ed2',N'DNI',N'87654414',N'Carlos',N'Huanca Pena','1998-03-03T00:00:00.000',N'97654414',N'carlos.huanca@gmail.com',1,'2026-12-23T13:32:30.133',NULL),
('7ce966c8-0134-40ec-a9e9-22d1fc9117fc',N'DNI',N'87654389',N'Brayan',N'Puma Morales','1997-02-14T00:00:00.000',N'97654389',N'brayan.puma@gmail.com',1,'2026-12-23T13:32:30.113',NULL),
('23299621-58e7-fc05-19a5-24849dc6ef62',N'DNI',N'78544846',N'KEVIN MICHEL',N'MATEO GOMEZ',NULL,NULL,N'78544846@iestpjctello.edu.pe',1,'2026-11-26T13:55:46.000',NULL),
('a3919eec-4e13-4aa3-8fbc-24860c590356',N'DNI',N'87654331',N'Wendy',N'Perez Soto','1999-10-10T00:00:00.000',N'97654331',N'wendy.perez@gmail.com',1,'2026-12-23T13:32:30.043',NULL),
('bd0cd90e-886c-43cb-ba0f-24c203ce6056',N'DNI',N'87654355',N'Angelica',N'Benites Ramos','1999-04-16T00:00:00.000',N'97654355',N'angelica.benites@gmail.com',1,'2026-12-23T13:32:30.083',NULL),
('5c3c9f90-07d4-480e-8694-25d5e66ab7f7',N'DNI',N'87654417',N'Aldo',N'Lopez Diaz','2001-06-06T00:00:00.000',N'97654417',N'aldo.lopez@gmail.com',1,'2026-12-23T13:32:30.139',NULL),
('7dd9f2d6-9dac-48f0-a3c4-26a27bc86421',N'DNI',N'87654335',N'Brayan',N'Puma Luque','1997-02-14T00:00:00.000',N'97654335',N'brayan.puma@gmail.com',1,'2026-12-23T13:32:30.050',NULL),
('7670a03f-fba6-4082-bf06-2a1d4cb76696',N'DNI',N'87654345',N'Aldo',N'Lopez Coaquira','2001-06-06T00:00:00.000',N'97654345',N'aldo.lopez@gmail.com',1,'2026-12-23T13:32:30.073',NULL),
('2fee65c0-ea3d-4bdd-bf36-2a249d4d1a68',N'DNI',N'87654420',N'Fabian',N'Sanchez Vargas','1998-09-09T00:00:00.000',N'97654420',N'fabian.sanchez@gmail.com',1,'2026-12-23T13:32:30.143',NULL),
('cada61eb-2626-42c9-ab5e-2aebfb453f71',N'DNI',N'87654351',N'Percy',N'Yucra Milla','2001-12-12T00:00:00.000',N'97654351',N'percy.yucra@gmail.com',1,'2026-12-23T13:32:30.073',NULL),
('28511d47-d642-96d0-08e6-2b0b024d2824',N'DNI',N'72656570',N'ANDY JORDAN',N'JAUREGUI DOLORIER',NULL,NULL,N'72656570@iestpjctello.edu.pe',1,'2026-11-26T13:55:46.000',NULL),
('f2139f8d-0f15-461b-ad28-2b55832c1143',N'DNI',N'87654371',N'Brayan',N'Puma Vega','1997-02-14T00:00:00.000',N'97654371',N'brayan.puma@gmail.com',1,'2026-12-23T13:32:30.093',NULL),
('23f6f8b7-c67a-4d47-b8b0-2ba0c809017c',N'DNI',N'87654397',N'Daniela',N'Flores Ticona','1999-04-04T00:00:00.000',N'97654397',N'daniela.flores@gmail.com',1,'2026-12-23T13:32:30.122',NULL),
('5c340213-83f7-40d2-b53e-2ef3694def34',N'DNI',N'87654334',N'Yesenia',N'Condori Medina','1996-01-13T00:00:00.000',N'97654334',N'yesenia.condori@gmail.com',1,'2026-12-23T13:32:30.043',NULL),
('cfc9fced-a285-ccc2-e0f2-2fe770c1f8ae',N'DNI',N'61802120',N'LEYDI XIOMARA',N'ANTEZANA HUAMANI',NULL,NULL,N'61802120@iestpjctello.edu.pe',1,'2026-11-26T13:55:46.000',NULL),
('cb4c92f7-afca-4f38-ac75-33290d11cc32',N'DNI',N'87654346',N'Xiomara',N'Rodriguez Soto','1996-07-07T00:00:00.000',N'97654346',N'xiomara.rodriguez@gmail.com',1,'2026-12-23T13:32:30.073',NULL),
('ab178197-7e1d-57a2-385d-33e9cde7b511',N'DNI',N'71001008',N'Elena Beatriz',N'Gómez Paredes',NULL,NULL,N'e.gomez@iestpjctello.edu.pe',1,'2026-11-26T09:42:38.000',NULL),
('0976efc7-b3ea-4d08-b412-35b9742fa0e0',N'DNI',N'87654350',N'Joel',N'Ccapa Luque','2000-11-11T00:00:00.000',N'97654350',N'joel.ccapa@gmail.com',1,'2026-12-23T13:32:30.073',NULL),
('1acd495d-38ea-51ec-997e-37087d5354ba',N'DNI',N'40889900',N'Leonard',N'Canales',NULL,NULL,N'lecanales@iestpjctello.edu.pe',1,'2026-11-29T10:31:51.000',NULL),
('695c3055-5083-0e58-947f-37a143a34059',N'DNI',N'12345678',N'Emiliano',N'Martínez Ramos',NULL,NULL,N'admin.evangelica@iestpjctello.edu.pe',1,'2026-11-26T09:42:38.000',NULL),
('98d6a615-1f7f-40fd-a11b-3c81cf04d173',N'DNI',N'87654347',N'Josue',N'Torres Huaman','1997-08-08T00:00:00.000',N'97654347',N'josue.torres@gmail.com',1,'2026-12-23T13:32:30.073',NULL),
('c6002e6b-68d0-34e4-ecb3-3d4aa68f9daf',N'DNI',N'60815266',N'KENNY ADAM',N'ALANYA CONDORI',NULL,NULL,N'60815266@iestpjctello.edu.pe',1,'2026-11-26T13:55:46.000',NULL),
('de4e3150-4297-416e-bb72-3d6ca7d5a2d6',N'DNI',N'87654429',N'Wilfredo',N'Mendoza Milla','2001-06-18T00:00:00.000',N'97654429',N'wilfredo.mendoza@gmail.com',1,'2026-12-23T13:32:30.154',NULL),
('6249cc0d-fe01-4666-b343-3dcac0faf9bc',N'DNI',N'87654384',N'Fabian',N'Sanchez Pena','1998-09-09T00:00:00.000',N'97654384',N'fabian.sanchez@gmail.com',1,'2026-12-23T13:32:30.107',NULL),
('db6e7e51-903d-40e0-ac1b-3f6a33df4bdf',N'DNI',N'87654391',N'Angelica',N'Benites Ccoa','1999-04-16T00:00:00.000',N'97654391',N'angelica.benites@gmail.com',1,'2026-12-23T13:32:30.113',NULL),
('71b07bc6-17a7-4706-9b28-409c47e251ab',N'DNI',N'87654357',N'Wilfredo',N'Mendoza Diaz','2001-06-18T00:00:00.000',N'97654357',N'wilfredo.mendoza@gmail.com',1,'2026-12-23T13:32:30.083',NULL),
('db212678-d9a0-479f-a950-4260aba7d9eb',N'DNI',N'87654363',N'Aldo',N'Lopez Ccari','2001-06-06T00:00:00.000',N'97654363',N'aldo.lopez@gmail.com',1,'2026-12-23T13:32:30.090',NULL),
('ed987f55-f27f-4181-9995-4274c4f14afc',N'DNI',N'87654401',N'Josue',N'Torres Vega','1997-08-08T00:00:00.000',N'97654401',N'josue.torres@gmail.com',1,'2026-12-23T13:32:30.123',NULL),
('7fd5bd37-88e6-4ce6-83f2-4488dbf14f3d',N'DNI',N'87654409',N'Angelica',N'Benites Soto','1999-04-16T00:00:00.000',N'97654409',N'angelica.benites@gmail.com',1,'2026-12-23T13:32:30.133',NULL),
('b8e0f00d-0431-86b7-414e-4624224403be',N'DNI',N'40334455',N'Miguel Ángel',N'Huamán Ccahuana',NULL,NULL,N'm.huaman@iestpjctello.edu.pe',1,'2026-11-26T09:42:38.000',NULL),
('0f6e31ea-894e-e272-5a06-469353334bfc',N'DNI',N'40667788',N'Carla',N'Ortiz',NULL,NULL,N'cortiz@iestpjctello.edu.pe',1,'2026-11-29T10:31:51.000',NULL),
('beae6bc5-a2de-46b9-bde4-47d460cef660',N'DNI',N'87654348',N'Fabian',N'Sanchez Ccari','1998-09-09T00:00:00.000',N'97654348',N'fabian.sanchez@gmail.com',1,'2026-12-23T13:32:30.073',NULL),
('186763aa-bc51-4363-bee5-48979d5d8276',N'DNI',N'87654405',N'Percy',N'Yucra Vargas','2001-12-12T00:00:00.000',N'97654405',N'percy.yucra@gmail.com',1,'2026-12-23T13:32:30.128',NULL),
('dd3b9d1f-1d2a-4056-8ef6-49d77d76ca14',N'DNI',N'87654326',N'Rodrigo',N'Garcia Morales','2000-05-05T00:00:00.000',N'97654326',N'rodrigo.garcia@gmail.com',1,'2026-12-23T13:32:30.041',NULL),
('e951ec71-8573-05e6-d62a-4a07e8d480bb',N'DNI',N'71361015',N'JORDAN ISMAEL',N'MORENO CUTIPA',NULL,NULL,N'71361015@iestpjctello.edu.pe',1,'2026-11-26T13:55:46.000',NULL),
('56177dba-9ec0-452f-9203-4a9fa34cf1ec',N'DNI',N'87654367',N'Wendy',N'Perez Ticona','1999-10-10T00:00:00.000',N'97654367',N'wendy.perez@gmail.com',1,'2026-12-23T13:32:30.093',NULL),
('0d49e3d0-5482-59ed-b883-4da9ad055c2a',N'DNI',N'71001007',N'Ricardo Alonso',N'Chávez Quispe',NULL,NULL,N'r.chavez@iestpjctello.edu.pe',1,'2026-11-26T09:42:38.000',NULL),
('1d8b014a-ee48-465e-9e5f-4f5ac9acde63',N'DNI',N'87654353',N'Brayan',N'Puma Zarate','1997-02-14T00:00:00.000',N'97654353',N'brayan.puma@gmail.com',1,'2026-12-23T13:32:30.073',NULL),
('852fa890-c055-4456-901d-50788c43b08b',N'DNI',N'87654411',N'Wilfredo',N'Mendoza Ccari','2001-06-18T00:00:00.000',N'97654411',N'wilfredo.mendoza@gmail.com',1,'2026-12-23T13:32:30.133',NULL),
('3226de72-3792-4153-8ce5-5162da03ac3e',N'DNI',N'87654423',N'Percy',N'Yucra Coaquira','2001-12-12T00:00:00.000',N'97654423',N'percy.yucra@gmail.com',1,'2026-12-23T13:32:30.143',NULL),
('9bc996d3-0a30-4f00-a91c-517bd51371a4',N'DNI',N'87654337',N'Angelica',N'Benites Ticona','1999-04-16T00:00:00.000',N'97654337',N'angelica.benites@gmail.com',1,'2026-12-23T13:32:30.050',NULL),
('43e6946e-386b-4b7f-a837-5190778e13d8',N'DNI',N'87654388',N'Yesenia',N'Condori Leon','1996-01-13T00:00:00.000',N'97654388',N'yesenia.condori@gmail.com',1,'2026-12-23T13:32:30.113',NULL),
('c7661d52-1e3f-40c4-adda-566a9d84ee4e',N'DNI',N'87654379',N'Daniela',N'Flores Medina','1999-04-04T00:00:00.000',N'97654379',N'daniela.flores@gmail.com',1,'2026-12-23T13:32:30.103',NULL),
('eb56cb59-a336-171a-816e-595e1bcdd773',N'DNI',N'71182369',N'ANGELINE MAILYN',N'LINDO GARCIA',NULL,NULL,N'71182369@iestpjctello.edu.pe',1,'2026-11-26T13:55:46.000',NULL),
('ce0d3638-2f3d-4a2c-94d1-5a22d402225b',N'DNI',N'87654393',N'Wilfredo',N'Mendoza Coaquira','2001-06-18T00:00:00.000',N'97654393',N'wilfredo.mendoza@gmail.com',1,'2026-12-23T13:32:30.113',NULL),
('14e78043-22fb-487d-aa08-6261b15b1eaf',N'DNI',N'87654381',N'Aldo',N'Lopez Milla','2001-06-06T00:00:00.000',N'97654381',N'aldo.lopez@gmail.com',1,'2026-12-23T13:32:30.107',NULL),
('def16335-9232-b439-c09b-630a5846f048',N'DNI',N'71429182',N'LUIS ALEJANDRO',N'BELLIDO TAPARA',NULL,NULL,N'71429182@iestpjctello.edu.pe',1,'2026-11-26T13:55:46.000',NULL),
('8775a953-0f19-43b5-9d94-65a8059dc3f7',N'DNI',N'87654376',N'Fiorella',N'Quispe Soto','1996-01-01T00:00:00.000',N'97654376',N'fiorella.quispe@gmail.com',1,'2026-12-23T13:32:30.093',NULL),
('c2602ce6-cc99-43d0-95c8-66d8e2ff49b5',N'DNI',N'87654340',N'Fiorella',N'Quispe Leon','1996-01-01T00:00:00.000',N'97654340',N'fiorella.quispe@gmail.com',1,'2026-12-23T13:32:30.053',NULL),
('aebbd516-ac4a-de93-f9de-6a216d9f1c39',N'DNI',N'40223344',N'Lucía Fernanda',N'Quispe Mamani',NULL,NULL,N'l.quispe@iestpjctello.edu.pe',1,'2026-11-26T09:42:38.000',NULL),
('cb678ea6-3dc6-8062-e937-6a9bfd3e5b57',N'DNI',N'41001122',N'Humberto Pablo',N'Vega Cruz',NULL,NULL,N'hvega@iestpjctello.edu.pe',1,'2026-11-29T10:31:51.000',NULL),
('aab8ef05-b716-46fd-bd13-6b47bce01265',N'DNI',N'87654408',N'Renato',N'Lazo Coaquira','1998-03-15T00:00:00.000',N'97654408',N'renato.lazo@gmail.com',1,'2026-12-23T13:32:30.128',NULL),
('9badad34-2cb0-4b09-b63f-6c0533246dd3',N'DNI',N'87654415',N'Daniela',N'Flores Ramos','1999-04-04T00:00:00.000',N'97654415',N'daniela.flores@gmail.com',1,'2026-12-23T13:32:30.137',NULL),
('1784ebf9-75b4-125d-d0f9-6c8dd7924458',N'DNI',N'40556677',N'Miguel Angel',N'Chipana Barrientos',NULL,NULL,N'mchipana@iestpjctello.edu.pe',1,'2026-11-29T10:31:51.000',NULL),
('59eebd14-4fae-4d46-7b70-7431a706f476',N'DNI',N'60814957',N'ANGHELLO GHERRARD',N'BALDARRAGO HERNANDEZ',NULL,NULL,N'60814957@iestpjctello.edu.pe',1,'2026-11-26T13:55:46.000',NULL),
('1441ab6c-39e9-4ad7-8d58-79ab04e10045',N'DNI',N'87654412',N'Fiorella',N'Quispe Ticona','1996-01-01T00:00:00.000',N'97654412',N'fiorella.quispe@gmail.com',1,'2026-12-23T13:32:30.133',NULL),
('4788e323-bf30-789b-813c-7af54a7d9901',N'DNI',N'71001004',N'Sofía Alejandra',N'Castillo Navarro',NULL,NULL,N's.castillo@iestpjctello.edu.pe',1,'2026-11-26T09:42:38.000',NULL),
('dbb67479-777f-7ad6-a2b1-7d139da53df5',N'DNI',N'75281680',N'ANDRES NICOLAS',N'CAMPOS DELGADO',NULL,NULL,N'75281680@iestpjctello.edu.pe',1,'2026-11-26T13:55:46.000',NULL),
('f2af393e-89d5-4c10-a99d-7e608df6961e',N'DNI',N'87654383',N'Josue',N'Torres Zarate','1997-08-08T00:00:00.000',N'97654383',N'josue.torres@gmail.com',1,'2026-12-23T13:32:30.107',NULL),
('2ceae6ac-c34a-3a89-20e8-7e6f5d4dd77f',N'DNI',N'61270751',N'JEFFERSON DANTE',N'CRUZ CCAHUAY',NULL,NULL,N'61270751@iestpjctello.edu.pe',1,'2026-11-26T13:55:46.000',NULL),
('7526ae98-5a6d-47b1-9fde-81512725763c',N'DNI',N'87654368',N'Joel',N'Ccapa Zarate','2000-11-11T00:00:00.000',N'97654368',N'joel.ccapa@gmail.com',1,'2026-12-23T13:32:30.093',NULL),
('db7991c0-dd4d-4e70-96cf-817609e65464',N'DNI',N'87654328',N'Xiomara',N'Rodriguez Ccoa','1996-07-07T00:00:00.000',N'97654328',N'xiomara.rodriguez@gmail.com',1,'2026-12-23T13:32:30.043',NULL),
('0929df07-09f2-4fcc-8e29-83d649ae57e9',N'DNI',N'87654360',N'Carlos',N'Huanca Coaquira','1998-03-03T00:00:00.000',N'97654360',N'carlos.huanca@gmail.com',1,'2026-12-23T13:32:30.087',NULL),
('d1b65a87-0d77-4736-b965-84b0fdb0eb24',N'DNI',N'70111204',N'Valeria Nicole',N'Santos Quispe',NULL,NULL,NULL,0,'2026-10-29T17:41:34.343',NULL),
('9e79e6d3-d415-4597-b0b8-8690c98eb62b',N'DNI',N'87654366',N'Fabian',N'Sanchez Milla','1998-09-09T00:00:00.000',N'97654366',N'fabian.sanchez@gmail.com',1,'2026-12-23T13:32:30.093',NULL),
('3fd65f0b-f9c2-4686-93e0-8cceccaede3a',N'DNI',N'87654338',N'Humberto',N'Coyla Zarate','2000-05-17T00:00:00.000',N'97654338',N'humberto.coyla@gmail.com',1,'2026-12-23T13:32:30.050',NULL),
('0120419b-dabe-3fcb-6d4c-8e8dc1b38317',N'DNI',N'71001003',N'Diego Armando',N'Torres Mendoza',NULL,NULL,N'd.torres@iestpjctello.edu.pe',1,'2026-11-26T09:42:38.000',NULL),
('4d58828f-1a9f-41d7-a37a-9023dc773f92',N'DNI',N'10000001',N'Carlos Alberto',N'Mendoza Ríos',NULL,NULL,NULL,0,'2026-10-29T17:41:34.343',NULL),
('3e67d10f-dc74-331f-63af-93754d9eb563',N'DNI',N'71001005',N'Kevin Anderson',N'Vargas Llosa',NULL,NULL,N'k.vargas@iestpjctello.edu.pe',1,'2026-11-26T09:42:38.000',NULL),
('e564dbb7-36f3-40a9-8fe3-95ab17774d9e',N'DNI',N'87654361',N'Daniela',N'Flores Soto','1999-04-04T00:00:00.000',N'97654361',N'daniela.flores@gmail.com',1,'2026-12-23T13:32:30.088',NULL),
('6b7c4fa6-3fcd-2f69-e861-960f706fa67e',N'DNI',N'75896529',N'CARLOS JAVIER',N'HILARIO QUISPE',NULL,NULL,N'75896529@iestpjctello.edu.pe',1,'2026-11-26T13:55:46.000',NULL),
('91fe989a-daff-c1da-a546-96516a66a79d',N'DNI',N'87654321',N'Rosa',N'Cáceres Vega',NULL,NULL,N'admin2@iestpjctello.edu.pe',1,'2026-12-10T08:16:35.000',NULL),
('13dec0b2-5c18-4afb-bf41-96bf53ffd5b8',N'DNI',N'87654377',N'Luis',N'Mamani Huaman','1997-02-02T00:00:00.000',N'97654377',N'luis.mamani@gmail.com',1,'2026-12-23T13:32:30.093',NULL),
('c7451c2d-58c4-42d4-9497-96f3d35b1d68',N'DNI',N'87654387',N'Percy',N'Yucra Diaz','2001-12-12T00:00:00.000',N'97654387',N'percy.yucra@gmail.com',1,'2026-12-23T13:32:30.107',NULL),
('76e66d7e-16a1-85b2-d818-97919fc1e26d',N'DNI',N'77249114',N'JHOSSEPH',N'LEONEL MAYHUA GARCIA',NULL,NULL,N'77249114@iestpjctello.edu.pe',1,'2026-11-26T13:55:46.000',NULL),
('5807af3f-9e67-4bcb-991e-980498080af6',N'DNI',N'87654406',N'Yesenia',N'Condori Ccoa','1996-01-13T00:00:00.000',N'97654406',N'yesenia.condori@gmail.com',1,'2026-12-23T13:32:30.128',NULL),
('54112026-c8af-cfac-1280-9807d07b9125',N'DNI',N'71684150',N'YARITZA LUCIANA',N'GARCIA COAQUIRA',NULL,NULL,N'71684150@iestpjctello.edu.pe',1,'2026-11-26T13:55:46.000',NULL),
('47b8acec-f974-4f4d-a59d-9946fac0985e',N'DNI',N'87654382',N'Xiomara',N'Rodriguez Ticona','1996-07-07T00:00:00.000',N'97654382',N'xiomara.rodriguez@gmail.com',1,'2026-12-23T13:32:30.107',NULL),
('08d46d58-5235-442d-8124-9c61c2bc39ac',N'DNI',N'87654374',N'Humberto',N'Coyla Morales','2000-05-17T00:00:00.000',N'97654374',N'humberto.coyla@gmail.com',1,'2026-12-23T13:32:30.093',NULL),
('510a4793-bccb-502e-376e-9d507435cbde',N'DNI',N'71001001',N'Juan Carlos',N'Pérez Gómez',NULL,NULL,N'j.perez@iestpjctello.edu.pe',1,'2026-11-26T09:42:38.000',NULL),
('12cdfe42-4f36-4cb4-b209-9d597e333683',N'DNI',N'87654356',N'Humberto',N'Coyla Vega','2000-05-17T00:00:00.000',N'97654356',N'humberto.coyla@gmail.com',1,'2026-12-23T13:32:30.083',NULL),
('82de618f-7fc0-4f5b-b56d-9ebcb39c8451',N'DNI',N'87654373',N'Angelica',N'Benites Leon','1999-04-16T00:00:00.000',N'97654373',N'angelica.benites@gmail.com',1,'2026-12-23T13:32:30.093',NULL),
('90ba2b31-38ca-bff6-ff21-a119e876b048',N'DNI',N'40445566',N'Rosa Elena',N'Salazar Paredes',NULL,NULL,N'r.salazar@iestpjctello.edu.pe',1,'2026-11-26T09:42:38.000',NULL),
('45ad18b2-37d7-0b55-541f-aa861711b203',N'DNI',N'73158095',N'CESAR JUSSEF JERONIMO',N'HIDALGO VARGAS',NULL,NULL,N'73158095@iestpjctello.edu.pe',1,'2026-11-26T13:55:46.000',NULL),
('09129886-15b2-4459-bc0d-abcab5e89ee5',N'DNI',N'87654380',N'Rodrigo',N'Garcia Luque','2000-05-05T00:00:00.000',N'97654380',N'rodrigo.garcia@gmail.com',1,'2026-12-23T13:32:30.105',NULL),
('a375d8bf-79a7-4ece-bf97-ac4b71349e73',N'DNI',N'87654402',N'Fabian',N'Sanchez Diaz','1998-09-09T00:00:00.000',N'97654402',N'fabian.sanchez@gmail.com',1,'2026-12-23T13:32:30.123',NULL),
('ed997b5c-1ace-463a-8971-ac515b9a8346',N'DNI',N'87654324',N'Carlos',N'Huanca Diaz','1998-03-03T00:00:00.000',N'97654324',N'carlos.huanca@gmail.com',1,'2026-12-23T13:32:30.038',NULL),
('9f074bd7-a0bd-301b-6c5b-ac96384a625c',N'DNI',N'70591858',N'LORENA PRISSILLA',N'EVANGELISTA VASQUEZ',NULL,NULL,N'70591858@iestpjctello.edu.pe',1,'2026-11-26T13:55:46.000',NULL),
('0f623e15-2ee2-4f19-8ae4-ad3d1153c3e9',N'DNI',N'87654385',N'Wendy',N'Perez Ramos','1999-10-10T00:00:00.000',N'97654385',N'wendy.perez@gmail.com',1,'2026-12-23T13:32:30.107',NULL),
('78679a5e-ff73-e511-0c30-ad9981415a7e',N'DNI',N'77539174',N'KEVIN',N'HUAMANI RIPAS',NULL,NULL,N'77539174@iestpjctello.edu.pe',1,'2026-11-26T13:55:46.000',NULL),
('0921b797-10dd-4ee9-8976-b0d4d8c57599',N'DNI',N'87654424',N'Yesenia',N'Condori Soto','1996-01-13T00:00:00.000',N'97654424',N'yesenia.condori@gmail.com',1,'2026-12-23T13:32:30.150',NULL),
('946cd51f-7824-4db6-bc1c-b18f8af5cfbf',N'DNI',N'87654352',N'Yesenia',N'Condori Ticona','1996-01-13T00:00:00.000',N'97654352',N'yesenia.condori@gmail.com',1,'2026-12-23T13:32:30.073',NULL),
('f1001f9e-dd61-7fba-91a0-b44fc8041a81',N'DNI',N'71001006',N'María Fernanda',N'Flores Cárdenas',NULL,NULL,N'm.flores@iestpjctello.edu.pe',0,'2026-11-26T09:42:38.000',NULL),
('4f98e73e-209a-47b7-aca7-b6017549ef4d',N'DNI',N'87654344',N'Rodrigo',N'Garcia Apaza','2000-05-05T00:00:00.000',N'97654344',N'rodrigo.garcia@gmail.com',1,'2026-12-23T13:32:30.072',NULL),
('71012307-af52-47c8-8910-b756a6385cee',N'DNI',N'87654419',N'Josue',N'Torres Morales','1997-08-08T00:00:00.000',N'97654419',N'josue.torres@gmail.com',1,'2026-12-23T13:32:30.143',NULL),
('d2ff4946-7d63-490d-9049-bb34cf3ae32e',N'DNI',N'87654322',N'Fiorella',N'Quispe Ramos','1996-01-01T00:00:00.000',N'97654322',N'fiorella.quispe@gmail.com',1,'2026-12-23T13:32:30.033',NULL),
('84c6925e-f4e7-4fc5-b55f-bb5d0dc8bcae',N'DNI',N'71001002',N'Ana María',N'Rojas Valdivia',NULL,NULL,N'a.rojas@iestpjctello.edu.pe',1,'2026-11-26T09:42:38.000',NULL),
('a27e6d8f-b8d9-4564-bd4a-bc3ac1593ba0',N'DNI',N'87654323',N'Luis',N'Mamani Vega','1997-02-02T00:00:00.000',N'97654323',N'luis.mamani@gmail.com',1,'2026-12-23T13:32:30.037',NULL),
('ad05b30d-05b4-4d4e-9817-bc90990d79e8',N'DNI',N'87654332',N'Joel',N'Ccapa Huaman','2000-11-11T00:00:00.000',N'97654332',N'joel.ccapa@gmail.com',1,'2026-12-23T13:32:30.043',NULL),
('014eab54-fa48-421e-93ee-bcad475c2b17',N'DNI',N'87654386',N'Joel',N'Ccapa Vega','2000-11-11T00:00:00.000',N'97654386',N'joel.ccapa@gmail.com',1,'2026-12-23T13:32:30.107',NULL),
('061e2440-decc-467e-95b3-be19141af391',N'DNI',N'87654342',N'Carlos',N'Huanca Vargas','1998-03-03T00:00:00.000',N'97654342',N'carlos.huanca@gmail.com',1,'2026-12-23T13:32:30.063',NULL),
('f753e9c8-c737-ff72-35ed-c29fe3fc87e9',N'DNI',N'40990011',N'Miguel Mauro',N'Culi Janampa',NULL,NULL,N'mculi@iestpjctello.edu.pe',1,'2026-11-29T10:31:51.000',NULL),
('198a22ab-bbe0-4e02-93af-c3dda3ff72e4',N'DNI',N'87654343',N'Daniela',N'Flores Ccoa','1999-04-04T00:00:00.000',N'97654343',N'daniela.flores@gmail.com',1,'2026-12-23T13:32:30.063',NULL),
('684c3690-06f6-4e2f-a81e-c76b9a6ba0cb',N'DNI',N'87654333',N'Percy',N'Yucra Ccari','2001-12-12T00:00:00.000',N'97654333',N'percy.yucra@gmail.com',1,'2026-12-23T13:32:30.043',NULL),
('57f0e9ac-cb13-977e-61c3-ca884f2e0436',N'DNI',N'40778899',N'J.',N'Zúñiga',NULL,NULL,N'jzuniga@iestpjctello.edu.pe',1,'2026-11-29T10:31:51.000',NULL),
('4f999c68-3314-4095-9ec0-cb5553f7fe3a',N'DNI',N'87654390',N'Renato',N'Lazo Vargas','1998-03-15T00:00:00.000',N'97654390',N'renato.lazo@gmail.com',1,'2026-12-23T13:32:30.113',NULL),
('7e3b4b19-92f2-4bdc-a313-cb96350a36f5',N'DNI',N'87654413',N'Luis',N'Mamani Zarate','1997-02-02T00:00:00.000',N'97654413',N'luis.mamani@gmail.com',1,'2026-12-23T13:32:30.133',NULL),
('a7dac53f-6829-41c6-9a35-cccb7c62ad87',N'DNI',N'87654327',N'Aldo',N'Lopez Vargas','2001-06-06T00:00:00.000',N'97654327',N'aldo.lopez@gmail.com',1,'2026-12-23T13:32:30.043',NULL),
('a66c8b76-3cde-a981-df9c-cd27f4596e3f',N'DNI',N'40112233',N'Carlos Alberto',N'Mendoza Ríos',NULL,NULL,N'c.mendoza@iestpjctello.edu.pe',1,'2026-11-26T09:42:38.000',NULL),
('ef1a1b70-6016-445b-9721-ce0363a5a9e6',N'DNI',N'87654372',N'Renato',N'Lazo Diaz','1998-03-15T00:00:00.000',N'97654372',N'renato.lazo@gmail.com',1,'2026-12-23T13:32:30.093',NULL),
('0193678d-a345-48c9-a8d5-d04783ec3601',N'DNI',N'87654359',N'Luis',N'Mamani Apaza','1997-02-02T00:00:00.000',N'97654359',N'luis.mamani@gmail.com',1,'2026-12-23T13:32:30.083',NULL),
('97be34de-a2fd-4219-8e60-d18c70804071',N'DNI',N'87654428',N'Humberto',N'Coyla Luque','2000-05-17T00:00:00.000',N'97654428',N'humberto.coyla@gmail.com',1,'2026-12-23T13:32:30.154',NULL),
('35ae3414-dfec-4007-b838-e1757680e697',N'DNI',N'87654392',N'Humberto',N'Coyla Apaza','2000-05-17T00:00:00.000',N'97654392',N'humberto.coyla@gmail.com',1,'2026-12-23T13:32:30.113',NULL),
('258a5ace-14c0-421e-ba61-e1efa8cb50d0',N'DNI',N'87654339',N'Wilfredo',N'Mendoza Pena','2001-06-18T00:00:00.000',N'97654339',N'wilfredo.mendoza@gmail.com',1,'2026-12-23T13:32:30.053',NULL),
('650f5c81-2a9e-47aa-9c93-e211a87d46ac',N'DNI',N'87654421',N'Wendy',N'Perez Ccoa','1999-10-10T00:00:00.000',N'97654421',N'wendy.perez@gmail.com',1,'2026-12-23T13:32:30.143',NULL),
('2fd239b8-ac51-467f-8425-e297fb50cbc1',N'DNI',N'87654394',N'Fiorella',N'Quispe Medina','1996-01-01T00:00:00.000',N'97654394',N'fiorella.quispe@gmail.com',1,'2026-12-23T13:32:30.113',NULL),
('434dcb20-1b71-4250-94b1-e3160dda383f',N'DNI',N'87654399',N'Aldo',N'Lopez Pena','2001-06-06T00:00:00.000',N'97654399',N'aldo.lopez@gmail.com',1,'2026-12-23T13:32:30.123',NULL),
('d1d1088e-e576-4fa0-ad20-e56fbf0b53a9',N'DNI',N'87654341',N'Luis',N'Mamani Morales','1997-02-02T00:00:00.000',N'97654341',N'luis.mamani@gmail.com',1,'2026-12-23T13:32:30.063',NULL),
('10c18aa8-7a76-46cb-9d74-e7f8e15587af',N'DNI',N'87654375',N'Wilfredo',N'Mendoza Vargas','2001-06-18T00:00:00.000',N'97654375',N'wilfredo.mendoza@gmail.com',1,'2026-12-23T13:32:30.093',NULL),
('28bfd258-4bfe-456a-87f3-e931c74c6ccb',N'DNI',N'87654426',N'Renato',N'Lazo Ccari','1998-03-15T00:00:00.000',N'97654426',N'renato.lazo@gmail.com',1,'2026-12-23T13:32:30.150',NULL),
('8f41d1db-5b6a-4ce3-96bc-e98445e5ed21',N'DNI',N'87654330',N'Fabian',N'Sanchez Coaquira','1998-09-09T00:00:00.000',N'97654330',N'fabian.sanchez@gmail.com',1,'2026-12-23T13:32:30.043',NULL),
('46c9ceae-ce59-41bd-9baa-e9a4ae0b59e0',N'OTR',N'DEMO-202650',N'Usuario de Prueba',N'Demostración Académica',NULL,NULL,N'pruebatello50@gmail.com',1,'2026-12-23T02:47:16.824',NULL),
('8da2ec56-8fc1-424b-86da-eb2fa8efd3a6',N'DNI',N'87654395',N'Luis',N'Mamani Luque','1997-02-02T00:00:00.000',N'97654395',N'luis.mamani@gmail.com',1,'2026-12-23T13:32:30.113',NULL),
('9af00b1b-7741-4b0f-9cf4-ebafe93de604',N'DNI',N'87654398',N'Rodrigo',N'Garcia Zarate','2000-05-05T00:00:00.000',N'97654398',N'rodrigo.garcia@gmail.com',1,'2026-12-23T13:32:30.123',NULL),
('02e8475c-e183-4537-9b37-ed1c8a84630e',N'DNI',N'87654365',N'Josue',N'Torres Luque','1997-08-08T00:00:00.000',N'97654365',N'josue.torres@gmail.com',1,'2026-12-23T13:32:30.090',NULL),
('ea0c0628-17d5-4ba3-b7e0-ef3094330348',N'DNI',N'87654396',N'Carlos',N'Huanca Milla','1998-03-03T00:00:00.000',N'97654396',N'carlos.huanca@gmail.com',1,'2026-12-23T13:32:30.121',NULL),
('4460c6bf-2279-4575-83e3-efd566362dc8',N'DNI',N'87654404',N'Joel',N'Ccapa Morales','2000-11-11T00:00:00.000',N'97654404',N'joel.ccapa@gmail.com',1,'2026-12-23T13:32:30.128',NULL),
('9c9a63d9-4851-20a8-bd9c-f6835b43b488',N'DNI',N'72801947',N'FIORELA ANGELA',N'LUQUE MALLQUI',NULL,NULL,N'72801947@iestpjctello.edu.pe',1,'2026-11-26T13:55:46.000',NULL),
('b9bb59b9-3151-4d91-a1d0-f6b9cc79aa28',N'DNI',N'87654329',N'Josue',N'Torres Apaza','1997-08-08T00:00:00.000',N'97654329',N'josue.torres@gmail.com',1,'2026-12-23T13:32:30.043',NULL),
('5992e249-5024-4390-a832-f76a54925697',N'DNI',N'87654418',N'Xiomara',N'Rodriguez Leon','1996-07-07T00:00:00.000',N'97654418',N'xiomara.rodriguez@gmail.com',1,'2026-12-23T13:32:30.141',NULL),
('6a9f3c8a-7d72-4371-b5f2-f9aa90b00a4c',N'DNI',N'40111222',N'María Elena',N'Quispe Huamán',NULL,NULL,NULL,0,'2026-10-29T17:41:34.343',NULL),
('70bd003e-0f85-438c-9ada-fa0ba9b6a660',N'DNI',N'87654336',N'Renato',N'Lazo Milla','1998-03-15T00:00:00.000',N'97654336',N'renato.lazo@gmail.com',1,'2026-12-23T13:32:30.050',NULL),
('e8eab4ca-7df2-4f06-b733-fde582c843dc',N'DNI',N'87654349',N'Wendy',N'Perez Medina','1999-10-10T00:00:00.000',N'97654349',N'wendy.perez@gmail.com',1,'2026-12-23T13:32:30.073',NULL),
('cb9299a5-f53d-4b0c-bf01-fe5787c72ecf',N'DNI',N'87654364',N'Xiomara',N'Rodriguez Medina','1996-07-07T00:00:00.000',N'97654364',N'xiomara.rodriguez@gmail.com',1,'2026-12-23T13:32:30.090',NULL),
('1206cd77-fcac-462e-bd41-feac282da61f',N'DNI',N'87654378',N'Carlos',N'Huanca Ccari','1998-03-03T00:00:00.000',N'97654378',N'carlos.huanca@gmail.com',1,'2026-12-23T13:32:30.103',NULL)
;
INSERT INTO [seg].[Roles] ([Id],[Nombre],[Descripcion],[EsDelSistema]) VALUES
('4c6e0e98-25d0-f111-9518-28cdc462cb4c',N'Alumno',N'Consulta solo su información académica y su perfil.',1),
('4d6e0e98-25d0-f111-9518-28cdc462cb4c',N'Docente',N'Registra notas y asistencia de sus secciones asignadas.',1),
('4f6e0e98-25d0-f111-9518-28cdc462cb4c',N'Administrador',N'Rol técnico: cuentas, respaldos y configuración. No ve ni edita notas.',1)
;
INSERT INTO [seg].[RolesPermisos] ([RolId],[PermisoId]) VALUES
('4c6e0e98-25d0-f111-9518-28cdc462cb4c','506e0e98-25d0-f111-9518-28cdc462cb4c'),
('4c6e0e98-25d0-f111-9518-28cdc462cb4c','516e0e98-25d0-f111-9518-28cdc462cb4c'),
('4c6e0e98-25d0-f111-9518-28cdc462cb4c','526e0e98-25d0-f111-9518-28cdc462cb4c'),
('4c6e0e98-25d0-f111-9518-28cdc462cb4c','536e0e98-25d0-f111-9518-28cdc462cb4c'),
('4c6e0e98-25d0-f111-9518-28cdc462cb4c','546e0e98-25d0-f111-9518-28cdc462cb4c'),
('4c6e0e98-25d0-f111-9518-28cdc462cb4c','686e0e98-25d0-f111-9518-28cdc462cb4c'),
('4c6e0e98-25d0-f111-9518-28cdc462cb4c','6d6e0e98-25d0-f111-9518-28cdc462cb4c'),
('4c6e0e98-25d0-f111-9518-28cdc462cb4c','706e0e98-25d0-f111-9518-28cdc462cb4c'),
('4c6e0e98-25d0-f111-9518-28cdc462cb4c','786e0e98-25d0-f111-9518-28cdc462cb4c'),
('4c6e0e98-25d0-f111-9518-28cdc462cb4c','7a6e0e98-25d0-f111-9518-28cdc462cb4c'),
('4d6e0e98-25d0-f111-9518-28cdc462cb4c','506e0e98-25d0-f111-9518-28cdc462cb4c'),
('4d6e0e98-25d0-f111-9518-28cdc462cb4c','516e0e98-25d0-f111-9518-28cdc462cb4c'),
('4d6e0e98-25d0-f111-9518-28cdc462cb4c','526e0e98-25d0-f111-9518-28cdc462cb4c'),
('4d6e0e98-25d0-f111-9518-28cdc462cb4c','536e0e98-25d0-f111-9518-28cdc462cb4c'),
('4d6e0e98-25d0-f111-9518-28cdc462cb4c','546e0e98-25d0-f111-9518-28cdc462cb4c'),
('4d6e0e98-25d0-f111-9518-28cdc462cb4c','5b6e0e98-25d0-f111-9518-28cdc462cb4c'),
('4d6e0e98-25d0-f111-9518-28cdc462cb4c','626e0e98-25d0-f111-9518-28cdc462cb4c'),
('4d6e0e98-25d0-f111-9518-28cdc462cb4c','636e0e98-25d0-f111-9518-28cdc462cb4c'),
('4d6e0e98-25d0-f111-9518-28cdc462cb4c','666e0e98-25d0-f111-9518-28cdc462cb4c'),
('4d6e0e98-25d0-f111-9518-28cdc462cb4c','676e0e98-25d0-f111-9518-28cdc462cb4c'),
('4d6e0e98-25d0-f111-9518-28cdc462cb4c','6b6e0e98-25d0-f111-9518-28cdc462cb4c'),
('4d6e0e98-25d0-f111-9518-28cdc462cb4c','6c6e0e98-25d0-f111-9518-28cdc462cb4c'),
('4d6e0e98-25d0-f111-9518-28cdc462cb4c','726e0e98-25d0-f111-9518-28cdc462cb4c'),
('4d6e0e98-25d0-f111-9518-28cdc462cb4c','786e0e98-25d0-f111-9518-28cdc462cb4c'),
('4d6e0e98-25d0-f111-9518-28cdc462cb4c','7a6e0e98-25d0-f111-9518-28cdc462cb4c'),
('4f6e0e98-25d0-f111-9518-28cdc462cb4c','506e0e98-25d0-f111-9518-28cdc462cb4c'),
('4f6e0e98-25d0-f111-9518-28cdc462cb4c','516e0e98-25d0-f111-9518-28cdc462cb4c'),
('4f6e0e98-25d0-f111-9518-28cdc462cb4c','526e0e98-25d0-f111-9518-28cdc462cb4c'),
('4f6e0e98-25d0-f111-9518-28cdc462cb4c','536e0e98-25d0-f111-9518-28cdc462cb4c'),
('4f6e0e98-25d0-f111-9518-28cdc462cb4c','546e0e98-25d0-f111-9518-28cdc462cb4c'),
('4f6e0e98-25d0-f111-9518-28cdc462cb4c','576e0e98-25d0-f111-9518-28cdc462cb4c'),
('4f6e0e98-25d0-f111-9518-28cdc462cb4c','586e0e98-25d0-f111-9518-28cdc462cb4c'),
('4f6e0e98-25d0-f111-9518-28cdc462cb4c','596e0e98-25d0-f111-9518-28cdc462cb4c'),
('4f6e0e98-25d0-f111-9518-28cdc462cb4c','5a6e0e98-25d0-f111-9518-28cdc462cb4c'),
('4f6e0e98-25d0-f111-9518-28cdc462cb4c','7a6e0e98-25d0-f111-9518-28cdc462cb4c'),
('4f6e0e98-25d0-f111-9518-28cdc462cb4c','7c6e0e98-25d0-f111-9518-28cdc462cb4c'),
('4f6e0e98-25d0-f111-9518-28cdc462cb4c','7d6e0e98-25d0-f111-9518-28cdc462cb4c'),
('4f6e0e98-25d0-f111-9518-28cdc462cb4c','7e6e0e98-25d0-f111-9518-28cdc462cb4c'),
('4f6e0e98-25d0-f111-9518-28cdc462cb4c','7f6e0e98-25d0-f111-9518-28cdc462cb4c'),
('4f6e0e98-25d0-f111-9518-28cdc462cb4c','806e0e98-25d0-f111-9518-28cdc462cb4c')
;
INSERT INTO [seg].[Usuarios] ([Id],[PersonaId],[CodigoInstitucional],[CorreoInstitucional],[PasswordHash],[PasswordSalt],[PasswordAlgoritmo],[PasswordIteraciones],[RequiereCambioPassword],[PasswordCambiadaUtc],[IntentosFallidos],[BloqueadoHastaUtc],[UltimoAccesoUtc],[EstaActivo],[FechaCreacionUtc],[FechaModificacionUtc]) VALUES
('547648ee-3f19-4c52-a8c8-02139e4776ab','71012307-af52-47c8-8910-b756a6385cee',N'E123',N'e123@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('ee994fc4-4b8d-4660-8081-03c2e00ee51b','ce0d3638-2f3d-4a2c-94d1-5a22d402225b',N'E97',N'e97@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('65d67c95-8150-47a0-a0e7-061d7c638f70','5c340213-83f7-40d2-b53e-2ef3694def34',N'E38',N'yesenia.condori@gmail.com',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T13:32:30.050',NULL),
('b5560400-1586-445c-a20e-09a1c10f7c7f','186763aa-bc51-4363-bee5-48979d5d8276',N'E109',N'e109@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('4a340380-4565-4d5b-a01c-0a7ee5bd13b8','d1000001-0000-0000-0000-000000000017',N'42101017',N'esucari@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,1,NULL,0,NULL,NULL,1,'2026-12-23T13:24:02.890',NULL),
('ca7e7131-b2f3-47d5-846f-0a95eea465fe','1441ab6c-39e9-4ad7-8d58-79ab04e10045',N'E116',N'e116@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('760b6d05-c1a2-46bb-87c5-0c404515eece','ed997b5c-1ace-463a-8971-ac515b9a8346',N'E28',N'carlos.huanca@gmail.com',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T13:32:30.040',NULL),
('14d76a4e-20e9-8ff9-e6cb-0e27731325be','510a4793-bccb-502e-376e-9d507435cbde',N'71001001',N'j.perez@iestpjctello.edu.pe',0xC88EEF3AE1BD5B51F57867F4DEE51F290105DD6D45E71FB73AE0EFE6FC70F543,0x3333333333333333333333333333333333333333333333333333333333333333,N'SHA2-256-UTF8-SALT',100000,0,NULL,0,NULL,'2026-11-28T20:32:21.000',1,'2026-11-26T09:42:38.000',NULL),
('dc56e4db-ac89-4958-badd-0ff8ae07ef20','d1000001-0000-0000-0000-000000000001',N'42101001',N'rflores@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,1,NULL,0,NULL,NULL,1,'2026-12-23T13:24:02.890',NULL),
('98ad0e18-a90e-4fdc-a3c4-100783e49665','d1000001-0000-0000-0000-000000000013',N'42101013',N'dpuma@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,1,NULL,0,NULL,NULL,1,'2026-12-23T13:24:02.890',NULL),
('e81152a2-91bf-41ab-8496-130659f510c4','198a22ab-bbe0-4e02-93af-c3dda3ff72e4',N'E47',N'e47@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('0692bd69-4395-31a2-a618-14d437c23c70','a66c8b76-3cde-a981-df9c-cd27f4596e3f',N'40112233',N'c.mendoza@iestpjctello.edu.pe',0x2F47A0E8E5F742F11A2AE6F5C14BF565636B72E40ACFDBFC277E828D9BDF877F,0x3232323232323232323232323232323232323232323232323232323232323232,N'SHA2-256-UTF8-SALT',100000,0,NULL,0,NULL,'2026-11-28T20:19:49.000',1,'2026-11-26T09:42:38.000',NULL),
('6dcfc733-d235-45db-be90-1737bc1307a9','82de618f-7fc0-4f5b-b56d-9ebcb39c8451',N'E77',N'e77@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('fa1df39e-7907-4582-aa35-1907caa274ea','9e79e6d3-d415-4597-b0b8-8690c98eb62b',N'E70',N'e70@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('ec98873d-dd66-4a0e-9604-2090743d4fee','4f98e73e-209a-47b7-aca7-b6017549ef4d',N'E48',N'e48@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('0fbf9924-6f8e-aa86-f1c6-21e917f5becb','c6002e6b-68d0-34e4-ecb3-3d4aa68f9daf',N'60815266',N'60815266@iestpjctello.edu.pe',0x9A5D0225BBBAC341BD6A3FB8134D65E5DC7B79B6B403928201A340B01F51DB90,0x3163656665623235373538653661323963313430346534313436623165333035,N'SHA2-256-UTF8-SALT',100000,0,NULL,0,NULL,NULL,1,'2026-11-26T13:55:46.000',NULL),
('91c050b4-f782-4f1d-9c07-251ed74e29d0','0193678d-a345-48c9-a8d5-d04783ec3601',N'E63',N'e63@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('5035527d-988a-47f0-ae58-2593e039449b','014eab54-fa48-421e-93ee-bcad475c2b17',N'E90',N'e90@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('f060c09e-a768-4fac-803b-28c145e799ae','d1000001-0000-0000-0000-000000000010',N'42101010',N'aquisce@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,1,NULL,0,NULL,NULL,1,'2026-12-23T13:24:02.890',NULL),
('0e11adee-1a76-4492-9fea-2929fb32c297','c0fe07b7-8ae8-4338-8add-199db9852921',N'E58',N'e58@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('d8576175-c09c-a6c7-5b2f-29ff830e8a45','dbb67479-777f-7ad6-a2b1-7d139da53df5',N'75281680',N'75281680@iestpjctello.edu.pe',0x0EB0316A5B5C5866B89FE22FDFAB2B8F1F3809A663D896CF30ADBCAEC3F00563,0x6439353936383134363937346435343230613833626435356235383136353261,N'SHA2-256-UTF8-SALT',100000,0,NULL,0,NULL,NULL,1,'2026-11-26T13:55:46.000',NULL),
('9714b034-5964-4cc5-933b-2d0f66af2107','434dcb20-1b71-4250-94b1-e3160dda383f',N'E103',N'e103@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('03b6197a-95dc-44c6-875c-2de77c184438','98d6a615-1f7f-40fd-a11b-3c81cf04d173',N'E51',N'e51@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('c740d787-ff64-603a-3b93-316f0a2a3d9d','0f6e31ea-894e-e272-5a06-469353334bfc',N'40667788',N'cortiz@iestpjctello.edu.pe',0xCFB825374619ADBAB6A0A2F4C56490EB52ECE0F468B9C6B6CE3F98139CFB6775,0x3865646630383431396164393433663831356165633765633062353361323863,N'SHA2-256-UTF8-SALT',100000,0,NULL,0,NULL,NULL,1,'2026-11-29T10:31:51.000',NULL),
('8b3a8e67-f7a2-411b-b7ff-3224622f0dc2','0921b797-10dd-4ee9-8976-b0d4d8c57599',N'E128',N'e128@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('d80b3712-1a10-4372-8d48-336299fe981f','b9bb59b9-3151-4d91-a1d0-f6b9cc79aa28',N'E33',N'josue.torres@gmail.com',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T13:32:30.043',NULL),
('3bc8772d-1c2e-bf8e-d215-33b5f0d36a8f','90ba2b31-38ca-bff6-ff21-a119e876b048',N'40445566',N'r.salazar@iestpjctello.edu.pe',0x7D8DAF3526011FB89C9CFDD287156E09934D20E5244CCC16448951B8065D37B3,0x3638323765306530656438616663643334613062613334373436383836653732,N'SHA2-256-UTF8-SALT',100000,0,NULL,0,NULL,NULL,1,'2026-11-26T09:42:38.000',NULL),
('c87775fc-3ce9-43b6-80cb-386658ba116d','dd3b9d1f-1d2a-4056-8ef6-49d77d76ca14',N'E30',N'rodrigo.garcia@gmail.com',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T13:32:30.043',NULL),
('286f2745-53cb-4886-bc59-39f058814e91','0f784dc6-17af-4166-9a0e-0578a7a8af57',N'E114',N'e114@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('673db061-d1d6-d18c-160d-3bb2ab8e452c','76e66d7e-16a1-85b2-d818-97919fc1e26d',N'77249114',N'77249114@iestpjctello.edu.pe',0x29CBEA59B009EE42A218EFDA85871C39377E664318B253E8199E572BB0A3B7F3,0x6636333936313265613765623432616531323339316534356635643332333066,N'SHA2-256-UTF8-SALT',100000,0,NULL,0,NULL,NULL,1,'2026-11-26T13:55:46.000',NULL),
('5908854d-613c-482a-8f97-3d9621f7384e','ea0c0628-17d5-4ba3-b7e0-ef3094330348',N'E100',N'e100@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('a04771e0-d248-d3bd-0a3c-3fd7cca0693b','0120419b-dabe-3fcb-6d4c-8e8dc1b38317',N'71001003',N'd.torres@iestpjctello.edu.pe',0xF6066BDA3B95837616FEBD9E35D9891C338FD87F7042F8315FAC8162751761C3,0x3838623638303036663964613634623136626264393061306435383430313233,N'SHA2-256-UTF8-SALT',100000,0,NULL,0,NULL,NULL,1,'2026-11-26T09:42:38.000',NULL),
('2d57e47d-45a6-4f3d-9d3c-4173fd6dc179','db7991c0-dd4d-4e70-96cf-817609e65464',N'E32',N'xiomara.rodriguez@gmail.com',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T13:32:30.043',NULL),
('b85f12da-e01e-40af-9174-42b3965f1167','12cdfe42-4f36-4cb4-b209-9d597e333683',N'E60',N'e60@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('9f508d51-70cd-4cae-98b9-448002164844','5807af3f-9e67-4bcb-991e-980498080af6',N'E110',N'e110@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('48bd36cf-6f3a-4105-81ac-44b5ba123bcc','a3919eec-4e13-4aa3-8fbc-24860c590356',N'E35',N'wendy.perez@gmail.com',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T13:32:30.043',NULL),
('f6f89eea-dd79-4349-b867-4964d91c0b51','5c3c9f90-07d4-480e-8694-25d5e66ab7f7',N'E121',N'e121@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('1e9a8952-86a0-4814-9bce-49b98245a37a','852fa890-c055-4456-901d-50788c43b08b',N'E115',N'e115@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('0912aef0-8f83-4360-b831-4bc1b661d557','10c18aa8-7a76-46cb-9d74-e7f8e15587af',N'E79',N'e79@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('92775f5c-2e7c-486c-b684-4e6bb33b7a24','02e8475c-e183-4537-9b37-ed1c8a84630e',N'E69',N'e69@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('39f1f66a-51d8-4003-9b6b-4f1bfecd99a2','23f6f8b7-c67a-4d47-b8b0-2ba0c809017c',N'E101',N'e101@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('e6a4ea01-fb2a-468c-5513-521866ecb957','59eebd14-4fae-4d46-7b70-7431a706f476',N'60814957',N'60814957@iestpjctello.edu.pe',0xBC62D158B47979511F2A03A5690F999D56E1859C8BDEEC19C89AB6FCA10C3BBF,0x3338653034626633323239656437343537303666336130393563383636316563,N'SHA2-256-UTF8-SALT',100000,0,NULL,0,NULL,NULL,1,'2026-11-26T13:55:46.000',NULL),
('47dbe834-ada8-4da4-982e-566b97058c81','ed987f55-f27f-4181-9995-4274c4f14afc',N'E105',N'e105@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('16d9d942-6ca0-8d20-2a61-57d1f39cf41f','54112026-c8af-cfac-1280-9807d07b9125',N'71684150',N'71684150@iestpjctello.edu.pe',0x762EA01301574995178B872A2DA447F46C7B2A9AAACD8C9CA61B5943C52B7C76,0x3362356533313761623430356163313565616266356462396534383330323938,N'SHA2-256-UTF8-SALT',100000,0,NULL,0,NULL,NULL,1,'2026-11-26T13:55:46.000',NULL),
('2f250d54-43e5-42f5-95fa-5858ffda704d','3226de72-3792-4153-8ce5-5162da03ac3e',N'E127',N'e127@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('3aeca78e-bc19-6184-f601-5d5014bc2360','f753e9c8-c737-ff72-35ed-c29fe3fc87e9',N'40990011',N'mculi@iestpjctello.edu.pe',0x4CD0ED17F340395831D7843239F72B32F1C75FA7E9A073872846EB1972B1AC11,0x6237616366383936653766323234653163303563663032613533383630373934,N'SHA2-256-UTF8-SALT',100000,0,NULL,0,NULL,NULL,1,'2026-11-29T10:31:51.000',NULL),
('24f07976-d64c-7e2e-1894-5e0f4d1746ab','57f0e9ac-cb13-977e-61c3-ca884f2e0436',N'40778899',N'jzuniga@iestpjctello.edu.pe',0x57A489EA2BBFD232BD3D5F382F162087B8FA4531510D9F62EFC223208E1E584D,0x3739333834386230343939323461346538346538643934656536303436646334,N'SHA2-256-UTF8-SALT',100000,0,NULL,0,NULL,NULL,1,'2026-11-29T10:31:51.000',NULL),
('bc3d1435-d81b-eb91-009f-600bbeeb9ab0','1784ebf9-75b4-125d-d0f9-6c8dd7924458',N'40556677',N'mchipana@iestpjctello.edu.pe',0x66F64B46EDBE6F15294B71F539AB0F69BD03808CC51B4B344413415EE5A42347,0x3561666633643865333963343963336138623131353733656662663734336633,N'SHA2-256-UTF8-SALT',100000,0,NULL,0,NULL,NULL,1,'2026-11-29T10:31:51.000',NULL),
('da51b876-7775-4506-bfc2-6101d94a541e','a375d8bf-79a7-4ece-bf97-ac4b71349e73',N'E106',N'e106@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('63e22adf-a790-408c-ba0d-613d5d2111ce','09129886-15b2-4459-bc0d-abcab5e89ee5',N'E84',N'e84@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('2e743cee-ddf4-41c7-8806-61566e065727','d1000001-0000-0000-0000-000000000004',N'42101004',N'laguirre@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,1,NULL,0,NULL,NULL,1,'2026-12-23T13:24:02.890',NULL),
('0b507c8e-871d-44c2-b152-6341a2ea98b7','14e78043-22fb-487d-aa08-6261b15b1eaf',N'E85',N'e85@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('194cb014-7c1d-4e4d-a011-63ccb39c5a9b','aebbd516-ac4a-de93-f9de-6a216d9f1c39',N'40223344',N'l.quispe@iestpjctello.edu.pe',0xCB65120C426C09D9A1193E49AEBB2D9567176558866B2261E384CE95BA5DEA3E,0x6365323030643463393330393537636530656165666336373564353839663439,N'SHA2-256-UTF8-SALT',100000,0,NULL,0,NULL,NULL,1,'2026-11-26T09:42:38.000',NULL),
('2ede6103-8670-dce6-f32b-64a15fa5db38','28511d47-d642-96d0-08e6-2b0b024d2824',N'72656570',N'72656570@iestpjctello.edu.pe',0x7B6D782A63AFA3A4E673FA00DA0521A3EE188794D39D209343ABE4CE2D01F41B,0x3862633932343334353938323034356334343866653965633634623666363434,N'SHA2-256-UTF8-SALT',100000,0,NULL,0,NULL,NULL,1,'2026-11-26T13:55:46.000',NULL),
('a6ee9a66-f2fc-4008-bb37-651328fac9d0','2664677f-cc4e-4288-92fc-0ee3db53fe0b',N'E29',N'daniela.flores@gmail.com',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T13:32:30.041',NULL),
('00f249da-d03f-47e9-a101-67747b89fe54','db6e7e51-903d-40e0-ac1b-3f6a33df4bdf',N'E95',N'e95@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('d624db20-1f81-4e1d-9988-690493e70a59','0f623e15-2ee2-4f19-8ae4-ad3d1153c3e9',N'E89',N'e89@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('5b84048a-e95d-4cc6-9297-6a8f054b2917','258a5ace-14c0-421e-ba61-e1efa8cb50d0',N'E43',N'wilfredo.mendoza@gmail.com',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T13:32:30.053',NULL),
('ff01ab36-c03d-4260-a6fb-6b2a929555ea','f2139f8d-0f15-461b-ad28-2b55832c1143',N'E75',N'e75@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('9ea6ac6e-c3aa-4317-aac3-6b6c7180fa9b','cb4c92f7-afca-4f38-ac75-33290d11cc32',N'E50',N'e50@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('bbb68851-38a2-4b99-ae19-6babc208ab89','43e6946e-386b-4b7f-a837-5190778e13d8',N'E92',N'e92@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('ba88f5df-fe89-ca95-f070-6c06656d4f8c','eb56cb59-a336-171a-816e-595e1bcdd773',N'71182369',N'71182369@iestpjctello.edu.pe',0xF74AA3BB5598091400CDE35AB7A384F969DDCD18BB83B14C99E88526B42C42FC,0x3064333762376530656633353064653563303665396534303362643730343930,N'SHA2-256-UTF8-SALT',100000,0,NULL,0,NULL,NULL,1,'2026-11-26T13:55:46.000',NULL),
('94595b7f-d1e1-92bb-645f-6cb4b0cc93e9','6b7c4fa6-3fcd-2f69-e861-960f706fa67e',N'75896529',N'75896529@iestpjctello.edu.pe',0x0BCBE0DB23266EF5397D7722A6345782C802D9031188AE0AF85E42FF864642D4,0x3262313034303362663834346139646533323733373339303161336431353530,N'SHA2-256-UTF8-SALT',100000,0,NULL,0,NULL,NULL,1,'2026-11-26T13:55:46.000',NULL),
('8d6a9606-62ba-4e42-a04d-6cbb972d7518','e8eab4ca-7df2-4f06-b733-fde582c843dc',N'E53',N'e53@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('ddca2e24-af68-4d4e-96fd-6f598125b437','8f41d1db-5b6a-4ce3-96bc-e98445e5ed21',N'E34',N'fabian.sanchez@gmail.com',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T13:32:30.043',NULL),
('319c0fe1-94d6-42f2-8572-702dfb86e8c4','d1b65a87-0d77-4736-b965-84b0fdb0eb24',N'OLD-319C0FE194D642F2',NULL,0xB7691D4FDE45B84143E1C732CDE97DEE4741146AE33D40F76C0BE2A1F38DC2E4,0x2122232425262728292A2B2C2D2E2F30,N'SHA2-256',100000,0,NULL,0,NULL,NULL,0,'2026-10-29T17:41:34.348',NULL),
('b6d243c8-67ef-4e99-bcff-7088193095ce','de4e3150-4297-416e-bb72-3d6ca7d5a2d6',N'E133',N'e133@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('496db377-3c46-4639-add7-70c2ebd1b0fc','7670a03f-fba6-4082-bf06-2a1d4cb76696',N'E49',N'e49@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('81bbf557-b271-4691-b87b-718c4f3d6d61','d1000001-0000-0000-0000-000000000005',N'42101005',N'mhuanca@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,1,NULL,0,NULL,NULL,1,'2026-12-23T13:24:02.890',NULL),
('de3c96e3-96cd-447d-849a-72efddb86820','8775a953-0f19-43b5-9d94-65a8059dc3f7',N'E80',N'e80@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('9dda21c1-fffd-265c-5a7b-72f817dec51c','b8e0f00d-0431-86b7-414e-4624224403be',N'40334455',N'm.huaman@iestpjctello.edu.pe',0xF4316622A6E7C06525A9211DAD53B3C2F929EDAF11417B61D45FC2215EB8961C,0x3936376430353261323562623637666330356364386534656562656164343764,N'SHA2-256-UTF8-SALT',100000,0,NULL,0,NULL,NULL,1,'2026-11-26T09:42:38.000',NULL),
('54a16901-8a09-47e9-9d59-72fed83b0f3a','7ce966c8-0134-40ec-a9e9-22d1fc9117fc',N'E93',N'e93@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('6f5101d5-4c4c-edc9-5b1f-735be56cc560','78679a5e-ff73-e511-0c30-ad9981415a7e',N'77539174',N'77539174@iestpjctello.edu.pe',0x8991B528FDE9D88237BCB4DB4B7EC30CEC836E3E2490E112A1EA080F5C830B2E,0x6163303437393932633930653430333237313532303664316365343364353466,N'SHA2-256-UTF8-SALT',100000,0,NULL,0,NULL,NULL,1,'2026-11-26T13:55:46.000',NULL),
('55762290-03fe-43e5-8716-7862c7d73817','71b07bc6-17a7-4706-9b28-409c47e251ab',N'E61',N'e61@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('0eeebfe4-a3b2-4641-85da-7b64747f3faf','d1000001-0000-0000-0000-000000000007',N'42101007',N'sccapa@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,1,NULL,0,NULL,NULL,1,'2026-12-23T13:24:02.890',NULL),
('5d7759fe-d2ad-445b-ab0e-7e3ce6eed6d3','13dec0b2-5c18-4afb-bf41-96bf53ffd5b8',N'E81',N'e81@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('82bc9dce-37da-4aa6-a675-82792cc4b69e','47b8acec-f974-4f4d-a59d-9946fac0985e',N'E86',N'e86@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('7aa43fa3-d604-8e37-7cc5-83dea04ca372','84c6925e-f4e7-4fc5-b55f-bb5d0dc8bcae',N'71001002',N'a.rojas@iestpjctello.edu.pe',0xCD8CAD7A498814E42814AFA28F17BE5997C79C3109318E59069EB6C78B0601E9,0x3564323532613030356663643233623366326262613134393033376364663732,N'SHA2-256-UTF8-SALT',100000,0,NULL,0,NULL,NULL,1,'2026-11-26T09:42:38.000',NULL),
('d0801e22-0085-4e7b-a5ad-84f2a387f6e3','c2b66989-62c4-4650-87e3-070a434e1332',N'E131',N'e131@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('3cb3c2de-4128-40ae-9755-85f24f3ed049','d1d1088e-e576-4fa0-ad20-e56fbf0b53a9',N'E45',N'e45@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('b315ad17-33a6-6233-25d0-8698181a57f4','def16335-9232-b439-c09b-630a5846f048',N'71429182',N'71429182@iestpjctello.edu.pe',0xA9B815149B201E6B2A140A34918CEE3E71E8B0C72424842BE60926C370019F89,0x6364306261383264393936643063363037653630313236366534383632646334,N'SHA2-256-UTF8-SALT',100000,0,NULL,0,NULL,NULL,1,'2026-11-26T13:55:46.000',NULL),
('37bc04a5-0325-4f30-82ac-8a370413388f','4d58828f-1a9f-41d7-a37a-9023dc773f92',N'OLD-37BC04A503254F30',NULL,0x5D6FA3AF4FB22B94103E6ED841ED4DD8A4B2FACE2152CE052403F41D938AA0FD,0x0102030405060708090A0B0C0D0E0F10,N'SHA2-256',100000,0,NULL,0,NULL,NULL,0,'2026-10-29T17:41:34.348',NULL),
('37ca0a9d-6f5f-4279-b66b-8b06b43b0747','97be34de-a2fd-4219-8e60-d18c70804071',N'E132',N'e132@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('1f8205c2-5987-cec1-2725-8b89af23bb5a','23299621-58e7-fc05-19a5-24849dc6ef62',N'78544846',N'78544846@iestpjctello.edu.pe',0x490D90D46B2A9352CC20E0E1103CDA92A7749B6B8F7A2C2D9EEEAB6737E61FF0,0x3530386537336665613738363938333231333261333566353438613231306631,N'SHA2-256-UTF8-SALT',100000,0,NULL,0,NULL,NULL,1,'2026-11-26T13:55:46.000',NULL),
('f2b211c9-2a5c-4504-894d-8e5d00ef2e8b','c7451c2d-58c4-42d4-9497-96f3d35b1d68',N'E91',N'e91@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('bcab85f0-bdbc-4e0a-9576-8f0e0e502eb4','7e3b4b19-92f2-4bdc-a313-cb96350a36f5',N'E117',N'e117@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('542272ca-4857-b852-9095-8f2aef25271f','2ceae6ac-c34a-3a89-20e8-7e6f5d4dd77f',N'61270751',N'61270751@iestpjctello.edu.pe',0x5B6BD7888928D425E34A5C4A2597956AE120B67FFA5AF9BDE2403C5E4D0D95CE,0x3535333463386661383833343137303733336266663734613236633333373237,N'SHA2-256-UTF8-SALT',100000,0,NULL,0,NULL,NULL,1,'2026-11-26T13:55:46.000',NULL),
('e7095a2d-671e-4938-88a1-8f7e1d69502b','5992e249-5024-4390-a832-f76a54925697',N'E122',N'e122@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('fe91e896-8edb-4bc9-a447-8f8123824daf','ef1a1b70-6016-445b-9721-ce0363a5a9e6',N'E76',N'e76@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('a82e544e-94ed-4e62-b0ba-8f90050111a2','c01fc855-fd6f-41c0-ab88-1f9673adb329',N'E120',N'e120@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('895e2d3a-6255-684e-17b3-96416d949fdb','9f074bd7-a0bd-301b-6c5b-ac96384a625c',N'70591858',N'70591858@iestpjctello.edu.pe',0x261F0F28C6C6F19D6E9AF78933BED825BB97C47C92AA71BD08F9F93F2142F348,0x6138396364306331353764653035633334323763346462623936353733363034,N'SHA2-256-UTF8-SALT',100000,0,NULL,0,NULL,'2026-11-29T07:45:33.000',1,'2026-11-26T13:55:46.000',NULL),
('2d55f191-2282-5440-7384-9838e9e7fcfb','cfc9fced-a285-ccc2-e0f2-2fe770c1f8ae',N'61802120',N'61802120@iestpjctello.edu.pe',0x43B02B9F8349C855109E035CDC05271D75C09E369C968507B302284C76AB645D,0x6336343033356461333131333166643334353335303037633465386138383163,N'SHA2-256-UTF8-SALT',100000,0,NULL,0,NULL,NULL,1,'2026-11-26T13:55:46.000',NULL),
('92d8bcb3-06a6-4398-ac06-9af8440e28a9','7fd5bd37-88e6-4ce6-83f2-4488dbf14f3d',N'E113',N'e113@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('4c1ecabd-54cd-4c99-ad27-9c33ea464b46','d2ff4946-7d63-490d-9049-bb34cf3ae32e',N'E26',N'fiorella.quispe@gmail.com',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T13:32:30.037',NULL),
('1a1bd4b3-3117-41a5-b08d-9c9abd6ae49e','28bfd258-4bfe-456a-87f3-e931c74c6ccb',N'E130',N'e130@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('3b71b613-6405-4c86-b22a-9d75d2b3bd76','4460c6bf-2279-4575-83e3-efd566362dc8',N'E108',N'e108@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('d9f18df9-0911-4984-8201-9f5c077444fc','7c995bc4-c57b-46ed-bde1-154eb01ddca5',N'E126',N'e126@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('fca50747-5db0-462d-88f3-a0185be0dc38','d1000001-0000-0000-0000-000000000008',N'42101008',N'wbenites@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,1,NULL,0,NULL,NULL,1,'2026-12-23T13:24:02.890',NULL),
('5bf66d5e-eae3-4bdc-8574-a260cf4d6aad','9badad34-2cb0-4b09-b63f-6c0533246dd3',N'E119',N'e119@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('6bd4bc2c-f26f-4520-ad55-a2ad0af9766a','e564dbb7-36f3-40a9-8fe3-95ab17774d9e',N'E65',N'e65@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('70dcfcb9-9b62-4fb1-9d11-a2b72ab21382','d1000001-0000-0000-0000-000000000018',N'42101018',N'pvillafuerte@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,1,NULL,0,NULL,NULL,1,'2026-12-23T13:24:02.890',NULL),
('d70fa3b9-0fe6-4f48-8e4b-a2cd5e82dc98','946cd51f-7824-4db6-bc1c-b18f8af5cfbf',N'E56',N'e56@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('5eb2d9bc-a563-2ed9-9422-a367a229c188','45ad18b2-37d7-0b55-541f-aa861711b203',N'73158095',N'73158095@iestpjctello.edu.pe',0xD30A4E6CBE475E7B00C9F0FE349D0592B933B5AE4079F5BE9C5A10CCE74C61BA,0x3565313531643361646135323765396537633565336165613330373933656332,N'SHA2-256-UTF8-SALT',100000,0,NULL,0,NULL,NULL,1,'2026-11-26T13:55:46.000',NULL),
('3c54ebd0-f3b4-48ce-81b6-a4b470d92604','c7661d52-1e3f-40c4-adda-566a9d84ee4e',N'E83',N'e83@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('55f296ed-5bb5-438e-907c-a4e25cb52840','d1000001-0000-0000-0000-000000000011',N'42101011',N'fcondori@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,1,NULL,0,NULL,NULL,1,'2026-12-23T13:24:02.890',NULL),
('f111747d-f666-4f38-844d-ab06d2d040da','0929df07-09f2-4fcc-8e29-83d649ae57e9',N'E64',N'e64@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('e0a0a8a4-f883-45d1-a989-ae7d8fad6e44','684c3690-06f6-4e2f-a81e-c76b9a6ba0cb',N'E37',N'percy.yucra@gmail.com',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T13:32:30.043',NULL),
('88cf2235-5f6e-470f-86ec-aea00681640b','1b8fdb57-00d5-457b-b662-02f0b3a0752f',N'E104',N'e104@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('1ffa0f6c-91da-4071-9ede-b13267d481b1','91fe989a-daff-c1da-a546-96516a66a79d',N'87654321',N'admin2@iestpjctello.edu.pe',0x2175D2E570C70E0BEC03A473220CBA92F8493946C8DF4E7E2EA3B67253BC07C9,0x3036303861666138363432383738383634393635626430383731633532356131,N'SHA2-256-UTF8-SALT',100000,0,NULL,0,NULL,NULL,1,'2026-12-10T08:16:35.000',NULL),
('114bf5bb-a53c-4aa2-aad0-b1d0a2db8a57','061e2440-decc-467e-95b3-be19141af391',N'E46',N'e46@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('76e35571-9317-412c-b390-b4ddb2afebd1','e8f21d33-8c54-424c-be5f-0f33f253895a',N'E111',N'e111@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('701c231d-d990-4da5-995c-b5d740b8227a','1652aaa1-7438-45c2-8773-05c75e4fec1d',N'E66',N'e66@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('9ec15782-a449-4356-aa76-b75cd6e5807b','46c9ceae-ce59-41bd-9baa-e9a4ae0b59e0',N'DEMO-JCT50',N'pruebatello50@gmail.com',0xD88780804282C3E10FB5BD4B8EFED6C8FA425F4B59DB4B27A00891C4FC5EEAE6,0xA4E97C32F655E320B866D8E502471DB2A33FE0EA533DA4606CDA6A7FEAE64482,N'PBKDF2-HMAC-SHA256',600000,0,'2026-12-23T03:11:18.955',0,NULL,'2026-12-23T17:33:11.364',1,'2026-12-23T02:47:16.824','2026-12-23T17:33:11.364'),
('cdeca917-2251-4f42-bdc1-bde15bffbecd','0976efc7-b3ea-4d08-b412-35b9742fa0e0',N'E54',N'e54@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('05150629-b576-4c9d-9603-bde2c54846d9','d1000001-0000-0000-0000-000000000015',N'42101015',N'jlazo@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,1,NULL,0,NULL,NULL,1,'2026-12-23T13:24:02.890',NULL),
('e0ae708e-c780-4c3c-aabb-bedd505277db','35ae3414-dfec-4007-b838-e1757680e697',N'E96',N'e96@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('337aa5e5-5d72-4fb7-abda-bef4b86e5bfa','d1000001-0000-0000-0000-000000000002',N'42101002',N'jreyes@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,1,NULL,0,NULL,NULL,1,'2026-12-23T13:24:02.890',NULL),
('f0807e93-e258-4e56-adb8-bf86ef9eca12','a80c9fb7-8fb2-4358-bb8a-1fe4a62f6ed2',N'E118',N'e118@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('0e06b180-01bf-2255-457e-bfce95c82a65','4788e323-bf30-789b-813c-7af54a7d9901',N'71001004',N's.castillo@iestpjctello.edu.pe',0x1AEF99846C38712DD3A6998BBA1F145DEEEDA75A37CB34093A39831A8B368B99,0x3536653738303265306531393165373165323062636561323030393733316565,N'SHA2-256-UTF8-SALT',100000,0,NULL,0,NULL,NULL,1,'2026-11-26T09:42:38.000',NULL),
('a2c5a513-87bd-41f2-865a-bfe38f6d82a4','a27e6d8f-b8d9-4564-bd4a-bc3ac1593ba0',N'E27',N'luis.mamani@gmail.com',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T13:32:30.038',NULL),
('b86f7123-74f0-474f-b578-c2765b8ce9e3','d1000001-0000-0000-0000-000000000003',N'42101003',N'cvargas@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,1,NULL,0,NULL,NULL,1,'2026-12-23T13:24:02.890',NULL),
('959d662b-dbd4-4619-a499-c39362fa2d19','2fee65c0-ea3d-4bdd-bf36-2a249d4d1a68',N'E124',N'e124@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('ea9fa2d7-35b0-c342-5351-c90823e585af','695c3055-5083-0e58-947f-37a143a34059',N'12345678',N'admin.evangelica@iestpjctello.edu.pe',0x777D8209CD4C9A41386FDE1250AD77DF13BC477B76214B992A35350F2EECEFDE,0x3639343039393837646331313964626331363636393336643631313430633465,N'SHA2-256-UTF8-SALT',100000,0,NULL,0,NULL,'2026-12-10T02:54:01.000',1,'2026-11-26T09:42:38.000',NULL),
('98f139bd-11d1-40dc-a031-c9179507cecd','1206cd77-fcac-462e-bd41-feac282da61f',N'E82',N'e82@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('a1314a76-2cd5-4e94-938c-c9377044a75a','2fd239b8-ac51-467f-8425-e297fb50cbc1',N'E98',N'e98@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('b10497a0-66f6-263e-66c1-c97a46673aff','3e67d10f-dc74-331f-63af-93754d9eb563',N'71001005',N'k.vargas@iestpjctello.edu.pe',0xC00BB418253A179D1C80AE93509AFEE5ED537A3A7BD8FC6A97D34C4A6E42863A,0x3635353936353231373030633233363333656265353834343937343864326435,N'SHA2-256-UTF8-SALT',100000,0,NULL,0,NULL,NULL,1,'2026-11-26T09:42:38.000',NULL),
('27b45b8f-4a87-4e86-8d37-cc4bf7d8bb36','d1000001-0000-0000-0000-000000000016',N'42101016',N'dcahuana@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,1,NULL,0,NULL,NULL,1,'2026-12-23T13:24:02.890',NULL),
('b1120f97-ee93-ea2d-337f-cee886d922fd','f1001f9e-dd61-7fba-91a0-b44fc8041a81',N'71001006',N'm.flores@iestpjctello.edu.pe',0xC268D9397AD6564FE88AE81D34008E91F9AA6882301E4374ADF07F99049357E2,0x3864383161303336346338646439303934336436626533396165653139316537,N'SHA2-256-UTF8-SALT',100000,0,NULL,0,NULL,NULL,0,'2026-11-26T09:42:38.000',NULL),
('49967ab6-3215-cf2d-6ac1-cf70a16d4568','ab178197-7e1d-57a2-385d-33e9cde7b511',N'71001008',N'e.gomez@iestpjctello.edu.pe',0x7B685D3BDEC2160B7672CEECA3F65748FCA5E568D671C7AE01468135E0785191,0x3235613135366637366463663563393436663637663266366635323566363563,N'SHA2-256-UTF8-SALT',100000,0,NULL,0,NULL,NULL,1,'2026-11-26T09:42:38.000',NULL),
('f9de7bdc-4150-40ac-bcb2-cfcec1aedabb','d4e6dab2-e2d0-4437-8226-156393f16524',N'E73',N'e73@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('23234b1c-445f-b617-b4c6-d09f3fd51806','9c9a63d9-4851-20a8-bd9c-f6835b43b488',N'72801947',N'72801947@iestpjctello.edu.pe',0x4E5B321CC9FA782A08D810D97BB8D9D56C3B20A5B841EC65ED32288919D23BBF,0x3366663333653661663166646432316162303331626537316131623830373933,N'SHA2-256-UTF8-SALT',100000,0,NULL,0,NULL,NULL,1,'2026-11-26T13:55:46.000',NULL),
('1166da75-8c1e-4806-b49b-d32cf815fe56','aab8ef05-b716-46fd-bd13-6b47bce01265',N'E112',N'e112@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('f9690bad-0f46-9a6d-1d19-d363f54a461e','0d49e3d0-5482-59ed-b883-4da9ad055c2a',N'71001007',N'r.chavez@iestpjctello.edu.pe',0x94D7B422745C34F3954A0EE650F3111DB6643580953582064145EB8D91CEB508,0x6463313032363134373938396133666464346463323236306631373633616233,N'SHA2-256-UTF8-SALT',100000,0,NULL,0,NULL,NULL,1,'2026-11-26T09:42:38.000',NULL),
('6fe64ae1-2ea0-405a-ba12-d41d87baef08','cada61eb-2626-42c9-ab5e-2aebfb453f71',N'E55',N'e55@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('8d1c8edb-5458-4c44-be09-d6f3ee955323','bd0cd90e-886c-43cb-ba0f-24c203ce6056',N'E59',N'e59@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('6403614a-57e8-2154-dad6-d908a39b35b0','e951ec71-8573-05e6-d62a-4a07e8d480bb',N'71361015',N'71361015@iestpjctello.edu.pe',0x19C0019F6F1F4499048A4B2300E24A1D142A1541671833A34ED59DBD3F6B15C2,0x3163373230636663383164383064366162663262363761363830343937613431,N'SHA2-256-UTF8-SALT',100000,0,NULL,0,NULL,NULL,1,'2026-11-26T13:55:46.000',NULL),
('0d94c28a-fb51-45e3-bdf4-dbf71505b5ea','8da2ec56-8fc1-424b-86da-eb2fa8efd3a6',N'E99',N'e99@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('c2fe5ac5-b7ac-4b72-ac9a-dc7109b8384f','d9a8d9c2-688c-46ae-bf5f-1d930fc7cb3d',N'E74',N'e74@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('89c941d7-cc29-4d5d-96c0-dfbeea1026c4','6249cc0d-fe01-4666-b343-3dcac0faf9bc',N'E88',N'e88@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('4f08bed3-6116-403b-98f0-e0696c404298','ad05b30d-05b4-4d4e-9817-bc90990d79e8',N'E36',N'joel.ccapa@gmail.com',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T13:32:30.043',NULL),
('51d84b0e-0edf-4278-8a20-e325e7ef7b5d','659a9d78-fb62-4393-a1ba-1472b5acdaec',N'E62',N'e62@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('50ad38ed-c2b2-4f3c-9d83-e38c460d84f3','d1000001-0000-0000-0000-000000000014',N'42101014',N'hcoaquira@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,1,NULL,0,NULL,NULL,1,'2026-12-23T13:24:02.890',NULL),
('4885e2ae-4592-4b0d-82ed-e3ab1424f21d','d1000001-0000-0000-0000-000000000012',N'42101012',N'rmamani@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,1,NULL,0,NULL,NULL,1,'2026-12-23T13:24:02.890',NULL),
('085e1863-50fe-4eee-9021-e3f0ca3a137b','3fd65f0b-f9c2-4686-93e0-8cceccaede3a',N'E42',N'humberto.coyla@gmail.com',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T13:32:30.053',NULL),
('863a8ea2-2c7f-4ed6-9cb4-e61e5b72267a','a7dac53f-6829-41c6-9a35-cccb7c62ad87',N'E31',N'aldo.lopez@gmail.com',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T13:32:30.043',NULL),
('8065e8f2-28ab-47bb-abdc-e63f1b5c11f3','650f5c81-2a9e-47aa-9c93-e211a87d46ac',N'E125',N'e125@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('7b40919c-1ae1-4ec1-bfc9-e6db58a45f85','f2af393e-89d5-4c10-a99d-7e608df6961e',N'E87',N'e87@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('88d82fa2-b555-442a-a78c-e73f513718ee','08d46d58-5235-442d-8124-9c61c2bc39ac',N'E78',N'e78@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('94fd9f71-6075-4657-a0cb-e7bb92a41f45','56177dba-9ec0-452f-9203-4a9fa34cf1ec',N'E71',N'e71@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('53147630-3a01-6aeb-41b0-e8c35226468b','cb678ea6-3dc6-8062-e937-6a9bfd3e5b57',N'41001122',N'hvega@iestpjctello.edu.pe',0x8F35AE3021DB3D5D9367C9E5915F6340F5F0913104BDCFFC2009D013B230AB31,0x3465306266623865393030393633653436383831653238383038633662376337,N'SHA2-256-UTF8-SALT',100000,0,NULL,0,NULL,NULL,1,'2026-11-29T10:31:51.000',NULL),
('03ab899b-d4e6-4301-ba04-e9399122efaf','c2602ce6-cc99-43d0-95c8-66d8e2ff49b5',N'E44',N'e44@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('18ba2b0e-227f-483e-bce8-ea409caf2f87','d1000001-0000-0000-0000-000000000006',N'42101006',N'cpalomino@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,1,NULL,0,NULL,NULL,1,'2026-12-23T13:24:02.890',NULL),
('2d46eb4f-9197-4444-a223-ebd4f667a927','e719b214-9d6b-41ff-a737-11749d424538',N'E107',N'e107@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('1bb6caa3-d67b-4673-81cc-ebe929b0ab98','db212678-d9a0-479f-a950-4260aba7d9eb',N'E67',N'e67@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('d997f2c7-061f-4216-90cf-eccf95dd6f68','cb9299a5-f53d-4b0c-bf01-fe5787c72ecf',N'E68',N'e68@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('dbd048da-82be-4d0a-9c48-ecd6bc00d954','70bd003e-0f85-438c-9ada-fa0ba9b6a660',N'E40',N'renato.lazo@gmail.com',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T13:32:30.050',NULL),
('b0b2f697-e0ad-4a62-9b4c-ef86c6e4147d','f058a7e7-22e8-48e3-9c9e-0a979233321e',N'E129',N'e129@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('3520a224-7c4e-46b0-8335-efd2729872e0','d1000001-0000-0000-0000-000000000009',N'42101009',N'myucra@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,1,NULL,0,NULL,NULL,1,'2026-12-23T13:24:02.890',NULL),
('e25dc760-f7eb-4778-805b-f0c23f1a4114','beae6bc5-a2de-46b9-bde4-47d460cef660',N'E52',N'e52@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('a6ef7d59-e79c-4e47-ac1a-f425e0821405','7526ae98-5a6d-47b1-9fde-81512725763c',N'E72',N'e72@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('dc787fc8-7b48-458c-a971-f559b9990edb','6a9f3c8a-7d72-4371-b5f2-f9aa90b00a4c',N'OLD-DC787FC87B48458C',NULL,0xF9E241931102E72CBEA9CE784486419432A65C439F73C822ACDC2992C967AD88,0x1112131415161718191A1B1C1D1E1F20,N'SHA2-256',100000,0,NULL,0,NULL,NULL,0,'2026-10-29T17:41:34.348',NULL),
('37441103-9386-40e3-af3c-f64697b97b44','9bc996d3-0a30-4f00-a91c-517bd51371a4',N'E41',N'angelica.benites@gmail.com',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T13:32:30.050',NULL),
('9547656b-b0b4-47fc-95e0-f85affb6ebba','9af00b1b-7741-4b0f-9cf4-ebafe93de604',N'E102',N'e102@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('f75eeeb5-0e22-4a21-91c3-fc5dbd881d18','7dd9f2d6-9dac-48f0-a3c4-26a27bc86421',N'E39',N'brayan.puma@gmail.com',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T13:32:30.050',NULL),
('254e86a1-bd42-a940-414f-fc7dde22583e','1acd495d-38ea-51ec-997e-37087d5354ba',N'40889900',N'lecanales@iestpjctello.edu.pe',0x36D5E876E4B78D3BA1A0618D037CA6DED5AA32FB541F3C9221A91B3E742960B1,0x6265333832366435396361363865353565356139663365633036626231363832,N'SHA2-256-UTF8-SALT',100000,0,NULL,0,NULL,'2026-11-29T09:51:00.000',1,'2026-11-29T10:31:51.000',NULL),
('5b8fd1e8-07d8-4523-8789-fd90044022c2','4f999c68-3314-4095-9ec0-cb5553f7fe3a',N'E94',N'e94@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL),
('69144773-31e6-4f8c-969f-feba65d8725c','1d8b014a-ee48-465e-9e5f-4f5ac9acde63',N'E57',N'e57@iestpjctello.edu.pe',0x5E884898DA28047151D0E56F8DC6292773603D0D6AABBDD62A11EF721D1542D8,0x0000000000000000000000000000000000000000000000000000000000CAFE00,N'SHA2-256',100000,0,NULL,0,NULL,NULL,1,'2026-12-23T17:42:04.185',NULL)
;
INSERT INTO [seg].[UsuariosRoles] ([UsuarioId],[RolId],[AsignadoPorUsuarioId],[FechaAsignacionUtc]) VALUES
('547648ee-3f19-4c52-a8c8-02139e4776ab','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('ee994fc4-4b8d-4660-8081-03c2e00ee51b','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('65d67c95-8150-47a0-a0e7-061d7c638f70','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:32:30.050'),
('b5560400-1586-445c-a20e-09a1c10f7c7f','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('4a340380-4565-4d5b-a01c-0a7ee5bd13b8','4d6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:24:03.023'),
('ca7e7131-b2f3-47d5-846f-0a95eea465fe','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('760b6d05-c1a2-46bb-87c5-0c404515eece','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:32:30.041'),
('14d76a4e-20e9-8ff9-e6cb-0e27731325be','4c6e0e98-25d0-f111-9518-28cdc462cb4c',NULL,'2026-12-22T02:39:54.066'),
('dc56e4db-ac89-4958-badd-0ff8ae07ef20','4d6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:24:03.023'),
('98ad0e18-a90e-4fdc-a3c4-100783e49665','4d6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:24:03.023'),
('e81152a2-91bf-41ab-8496-130659f510c4','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('0692bd69-4395-31a2-a618-14d437c23c70','4d6e0e98-25d0-f111-9518-28cdc462cb4c',NULL,'2026-12-22T02:39:53.950'),
('6dcfc733-d235-45db-be90-1737bc1307a9','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('fa1df39e-7907-4582-aa35-1907caa274ea','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('ec98873d-dd66-4a0e-9604-2090743d4fee','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('0fbf9924-6f8e-aa86-f1c6-21e917f5becb','4c6e0e98-25d0-f111-9518-28cdc462cb4c',NULL,'2026-12-22T02:39:54.181'),
('91c050b4-f782-4f1d-9c07-251ed74e29d0','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('5035527d-988a-47f0-ae58-2593e039449b','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('f060c09e-a768-4fac-803b-28c145e799ae','4d6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:24:03.023'),
('0e11adee-1a76-4492-9fea-2929fb32c297','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('d8576175-c09c-a6c7-5b2f-29ff830e8a45','4c6e0e98-25d0-f111-9518-28cdc462cb4c',NULL,'2026-12-22T02:39:54.173'),
('9714b034-5964-4cc5-933b-2d0f66af2107','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('03b6197a-95dc-44c6-875c-2de77c184438','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('c740d787-ff64-603a-3b93-316f0a2a3d9d','4d6e0e98-25d0-f111-9518-28cdc462cb4c',NULL,'2026-12-22T02:39:54.012'),
('8b3a8e67-f7a2-411b-b7ff-3224622f0dc2','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('d80b3712-1a10-4372-8d48-336299fe981f','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:32:30.043'),
('3bc8772d-1c2e-bf8e-d215-33b5f0d36a8f','4d6e0e98-25d0-f111-9518-28cdc462cb4c',NULL,'2026-12-22T02:39:53.989'),
('c87775fc-3ce9-43b6-80cb-386658ba116d','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:32:30.043'),
('286f2745-53cb-4886-bc59-39f058814e91','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('673db061-d1d6-d18c-160d-3bb2ab8e452c','4c6e0e98-25d0-f111-9518-28cdc462cb4c',NULL,'2026-12-22T02:39:54.201'),
('5908854d-613c-482a-8f97-3d9621f7384e','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('a04771e0-d248-d3bd-0a3c-3fd7cca0693b','4c6e0e98-25d0-f111-9518-28cdc462cb4c',NULL,'2026-12-22T02:39:54.082'),
('2d57e47d-45a6-4f3d-9d3c-4173fd6dc179','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:32:30.043'),
('b85f12da-e01e-40af-9174-42b3965f1167','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('9f508d51-70cd-4cae-98b9-448002164844','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('48bd36cf-6f3a-4105-81ac-44b5ba123bcc','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:32:30.043'),
('f6f89eea-dd79-4349-b867-4964d91c0b51','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('1e9a8952-86a0-4814-9bce-49b98245a37a','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('0912aef0-8f83-4360-b831-4bc1b661d557','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('92775f5c-2e7c-486c-b684-4e6bb33b7a24','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('39f1f66a-51d8-4003-9b6b-4f1bfecd99a2','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('e6a4ea01-fb2a-468c-5513-521866ecb957','4c6e0e98-25d0-f111-9518-28cdc462cb4c',NULL,'2026-12-22T02:39:54.230'),
('47dbe834-ada8-4da4-982e-566b97058c81','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('16d9d942-6ca0-8d20-2a61-57d1f39cf41f','4c6e0e98-25d0-f111-9518-28cdc462cb4c',NULL,'2026-12-22T02:39:54.147'),
('2f250d54-43e5-42f5-95fa-5858ffda704d','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('3aeca78e-bc19-6184-f601-5d5014bc2360','4d6e0e98-25d0-f111-9518-28cdc462cb4c',NULL,'2026-12-22T02:39:54.053'),
('24f07976-d64c-7e2e-1894-5e0f4d1746ab','4d6e0e98-25d0-f111-9518-28cdc462cb4c',NULL,'2026-12-22T02:39:54.029'),
('bc3d1435-d81b-eb91-009f-600bbeeb9ab0','4d6e0e98-25d0-f111-9518-28cdc462cb4c',NULL,'2026-12-22T02:39:54.001'),
('da51b876-7775-4506-bfc2-6101d94a541e','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('63e22adf-a790-408c-ba0d-613d5d2111ce','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('2e743cee-ddf4-41c7-8806-61566e065727','4d6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:24:03.023'),
('0b507c8e-871d-44c2-b152-6341a2ea98b7','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('194cb014-7c1d-4e4d-a011-63ccb39c5a9b','4d6e0e98-25d0-f111-9518-28cdc462cb4c',NULL,'2026-12-22T02:39:53.962'),
('2ede6103-8670-dce6-f32b-64a15fa5db38','4c6e0e98-25d0-f111-9518-28cdc462cb4c',NULL,'2026-12-22T02:39:54.190'),
('a6ee9a66-f2fc-4008-bb37-651328fac9d0','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:32:30.041'),
('00f249da-d03f-47e9-a101-67747b89fe54','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('d624db20-1f81-4e1d-9988-690493e70a59','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('5b84048a-e95d-4cc6-9297-6a8f054b2917','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:32:30.053'),
('ff01ab36-c03d-4260-a6fb-6b2a929555ea','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('9ea6ac6e-c3aa-4317-aac3-6b6c7180fa9b','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('bbb68851-38a2-4b99-ae19-6babc208ab89','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('ba88f5df-fe89-ca95-f070-6c06656d4f8c','4c6e0e98-25d0-f111-9518-28cdc462cb4c',NULL,'2026-12-22T02:39:54.249'),
('94595b7f-d1e1-92bb-645f-6cb4b0cc93e9','4c6e0e98-25d0-f111-9518-28cdc462cb4c',NULL,'2026-12-22T02:39:54.140'),
('8d6a9606-62ba-4e42-a04d-6cbb972d7518','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('ddca2e24-af68-4d4e-96fd-6f598125b437','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:32:30.043'),
('319c0fe1-94d6-42f2-8572-702dfb86e8c4','4c6e0e98-25d0-f111-9518-28cdc462cb4c',NULL,'2026-12-23T02:47:16.823'),
('b6d243c8-67ef-4e99-bcff-7088193095ce','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('496db377-3c46-4639-add7-70c2ebd1b0fc','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('81bbf557-b271-4691-b87b-718c4f3d6d61','4d6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:24:03.023'),
('de3c96e3-96cd-447d-849a-72efddb86820','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('9dda21c1-fffd-265c-5a7b-72f817dec51c','4d6e0e98-25d0-f111-9518-28cdc462cb4c',NULL,'2026-12-22T02:39:53.975'),
('54a16901-8a09-47e9-9d59-72fed83b0f3a','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('6f5101d5-4c4c-edc9-5b1f-735be56cc560','4c6e0e98-25d0-f111-9518-28cdc462cb4c',NULL,'2026-12-22T02:39:54.240'),
('55762290-03fe-43e5-8716-7862c7d73817','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('0eeebfe4-a3b2-4641-85da-7b64747f3faf','4d6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:24:03.023'),
('5d7759fe-d2ad-445b-ab0e-7e3ce6eed6d3','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('82bc9dce-37da-4aa6-a675-82792cc4b69e','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('7aa43fa3-d604-8e37-7cc5-83dea04ca372','4c6e0e98-25d0-f111-9518-28cdc462cb4c',NULL,'2026-12-22T02:39:54.074'),
('d0801e22-0085-4e7b-a5ad-84f2a387f6e3','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('3cb3c2de-4128-40ae-9755-85f24f3ed049','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('b315ad17-33a6-6233-25d0-8698181a57f4','4c6e0e98-25d0-f111-9518-28cdc462cb4c',NULL,'2026-12-22T02:39:54.155'),
('37bc04a5-0325-4f30-82ac-8a370413388f','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:41:45.749'),
('37ca0a9d-6f5f-4279-b66b-8b06b43b0747','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('1f8205c2-5987-cec1-2725-8b89af23bb5a','4c6e0e98-25d0-f111-9518-28cdc462cb4c',NULL,'2026-12-22T02:39:54.124'),
('f2b211c9-2a5c-4504-894d-8e5d00ef2e8b','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('bcab85f0-bdbc-4e0a-9576-8f0e0e502eb4','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('542272ca-4857-b852-9095-8f2aef25271f','4c6e0e98-25d0-f111-9518-28cdc462cb4c',NULL,'2026-12-22T02:39:54.131'),
('e7095a2d-671e-4938-88a1-8f7e1d69502b','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('fe91e896-8edb-4bc9-a447-8f8123824daf','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('a82e544e-94ed-4e62-b0ba-8f90050111a2','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('895e2d3a-6255-684e-17b3-96416d949fdb','4c6e0e98-25d0-f111-9518-28cdc462cb4c',NULL,'2026-12-22T02:39:54.117'),
('2d55f191-2282-5440-7384-9838e9e7fcfb','4c6e0e98-25d0-f111-9518-28cdc462cb4c',NULL,'2026-12-22T02:39:54.211'),
('92d8bcb3-06a6-4398-ac06-9af8440e28a9','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('4c1ecabd-54cd-4c99-ad27-9c33ea464b46','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:32:30.037'),
('1a1bd4b3-3117-41a5-b08d-9c9abd6ae49e','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('3b71b613-6405-4c86-b22a-9d75d2b3bd76','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('d9f18df9-0911-4984-8201-9f5c077444fc','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('fca50747-5db0-462d-88f3-a0185be0dc38','4d6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:24:03.023'),
('5bf66d5e-eae3-4bdc-8574-a260cf4d6aad','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('6bd4bc2c-f26f-4520-ad55-a2ad0af9766a','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('70dcfcb9-9b62-4fb1-9d11-a2b72ab21382','4d6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:24:03.023'),
('d70fa3b9-0fe6-4f48-8e4b-a2cd5e82dc98','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('5eb2d9bc-a563-2ed9-9422-a367a229c188','4c6e0e98-25d0-f111-9518-28cdc462cb4c',NULL,'2026-12-22T02:39:54.221'),
('3c54ebd0-f3b4-48ce-81b6-a4b470d92604','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('55f296ed-5bb5-438e-907c-a4e25cb52840','4d6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:24:03.023'),
('f111747d-f666-4f38-844d-ab06d2d040da','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('e0a0a8a4-f883-45d1-a989-ae7d8fad6e44','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:32:30.043'),
('88cf2235-5f6e-470f-86ec-aea00681640b','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('1ffa0f6c-91da-4071-9ede-b13267d481b1','4f6e0e98-25d0-f111-9518-28cdc462cb4c',NULL,'2026-12-22T02:39:53.939'),
('114bf5bb-a53c-4aa2-aad0-b1d0a2db8a57','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('76e35571-9317-412c-b390-b4ddb2afebd1','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('701c231d-d990-4da5-995c-b5d740b8227a','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('9ec15782-a449-4356-aa76-b75cd6e5807b','4f6e0e98-25d0-f111-9518-28cdc462cb4c',NULL,'2026-12-23T02:47:16.825'),
('cdeca917-2251-4f42-bdc1-bde15bffbecd','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('05150629-b576-4c9d-9603-bde2c54846d9','4d6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:24:03.023'),
('e0ae708e-c780-4c3c-aabb-bedd505277db','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('337aa5e5-5d72-4fb7-abda-bef4b86e5bfa','4d6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:24:03.023'),
('f0807e93-e258-4e56-adb8-bf86ef9eca12','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('0e06b180-01bf-2255-457e-bfce95c82a65','4c6e0e98-25d0-f111-9518-28cdc462cb4c',NULL,'2026-12-22T02:39:54.089'),
('a2c5a513-87bd-41f2-865a-bfe38f6d82a4','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:32:30.038'),
('b86f7123-74f0-474f-b578-c2765b8ce9e3','4d6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:24:03.023'),
('959d662b-dbd4-4619-a499-c39362fa2d19','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('ea9fa2d7-35b0-c342-5351-c90823e585af','4f6e0e98-25d0-f111-9518-28cdc462cb4c',NULL,'2026-12-22T02:39:53.926'),
('98f139bd-11d1-40dc-a031-c9179507cecd','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('a1314a76-2cd5-4e94-938c-c9377044a75a','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('b10497a0-66f6-263e-66c1-c97a46673aff','4c6e0e98-25d0-f111-9518-28cdc462cb4c',NULL,'2026-12-22T02:39:54.095'),
('27b45b8f-4a87-4e86-8d37-cc4bf7d8bb36','4d6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:24:03.023'),
('b1120f97-ee93-ea2d-337f-cee886d922fd','4c6e0e98-25d0-f111-9518-28cdc462cb4c',NULL,'2026-12-22T02:39:54.101'),
('49967ab6-3215-cf2d-6ac1-cf70a16d4568','4c6e0e98-25d0-f111-9518-28cdc462cb4c',NULL,'2026-12-22T02:39:54.112'),
('f9de7bdc-4150-40ac-bcb2-cfcec1aedabb','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('23234b1c-445f-b617-b4c6-d09f3fd51806','4c6e0e98-25d0-f111-9518-28cdc462cb4c',NULL,'2026-12-22T02:39:54.257'),
('1166da75-8c1e-4806-b49b-d32cf815fe56','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('f9690bad-0f46-9a6d-1d19-d363f54a461e','4c6e0e98-25d0-f111-9518-28cdc462cb4c',NULL,'2026-12-22T02:39:54.107'),
('6fe64ae1-2ea0-405a-ba12-d41d87baef08','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('8d1c8edb-5458-4c44-be09-d6f3ee955323','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('6403614a-57e8-2154-dad6-d908a39b35b0','4c6e0e98-25d0-f111-9518-28cdc462cb4c',NULL,'2026-12-22T02:39:54.164'),
('0d94c28a-fb51-45e3-bdf4-dbf71505b5ea','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('c2fe5ac5-b7ac-4b72-ac9a-dc7109b8384f','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('89c941d7-cc29-4d5d-96c0-dfbeea1026c4','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('4f08bed3-6116-403b-98f0-e0696c404298','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:32:30.043'),
('51d84b0e-0edf-4278-8a20-e325e7ef7b5d','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('50ad38ed-c2b2-4f3c-9d83-e38c460d84f3','4d6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:24:03.023'),
('4885e2ae-4592-4b0d-82ed-e3ab1424f21d','4d6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:24:03.023'),
('085e1863-50fe-4eee-9021-e3f0ca3a137b','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:32:30.053'),
('863a8ea2-2c7f-4ed6-9cb4-e61e5b72267a','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:32:30.043'),
('8065e8f2-28ab-47bb-abdc-e63f1b5c11f3','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('7b40919c-1ae1-4ec1-bfc9-e6db58a45f85','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('88d82fa2-b555-442a-a78c-e73f513718ee','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('94fd9f71-6075-4657-a0cb-e7bb92a41f45','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('53147630-3a01-6aeb-41b0-e8c35226468b','4d6e0e98-25d0-f111-9518-28cdc462cb4c',NULL,'2026-12-22T02:39:54.060'),
('03ab899b-d4e6-4301-ba04-e9399122efaf','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('18ba2b0e-227f-483e-bce8-ea409caf2f87','4d6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:24:03.023'),
('2d46eb4f-9197-4444-a223-ebd4f667a927','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('1bb6caa3-d67b-4673-81cc-ebe929b0ab98','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('d997f2c7-061f-4216-90cf-eccf95dd6f68','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('dbd048da-82be-4d0a-9c48-ecd6bc00d954','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:32:30.050'),
('b0b2f697-e0ad-4a62-9b4c-ef86c6e4147d','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('3520a224-7c4e-46b0-8335-efd2729872e0','4d6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:24:03.023'),
('e25dc760-f7eb-4778-805b-f0c23f1a4114','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('a6ef7d59-e79c-4e47-ac1a-f425e0821405','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('dc787fc8-7b48-458c-a971-f559b9990edb','4d6e0e98-25d0-f111-9518-28cdc462cb4c',NULL,'2026-12-23T02:47:16.821'),
('37441103-9386-40e3-af3c-f64697b97b44','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:32:30.050'),
('9547656b-b0b4-47fc-95e0-f85affb6ebba','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('f75eeeb5-0e22-4a21-91c3-fc5dbd881d18','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:32:30.050'),
('254e86a1-bd42-a940-414f-fc7dde22583e','4d6e0e98-25d0-f111-9518-28cdc462cb4c',NULL,'2026-12-22T02:39:54.042'),
('5b8fd1e8-07d8-4523-8789-fd90044022c2','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240'),
('69144773-31e6-4f8c-969f-feba65d8725c','4c6e0e98-25d0-f111-9518-28cdc462cb4c','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T17:42:04.240')
;
INSERT INTO [sis].[Institucion] ([Codigo],[Nombre],[Direccion],[Telefono],[Correo],[FechaRegistroUtc],[FechaModificacionUtc]) VALUES
(N'344106',N'Instituto de Educación Superior Tecnológico Público Julio César Tello',N'Av. Bolívar 100, Sector 3, Grupo 2, Villa El Salvador, Lima, Perú',N'(01) 287-3676 / (01) 287-8585 / (01) 287-9783',N'info@iestpjctello.edu.pe','2026-12-23T02:47:16.549',NULL)
;
INSERT INTO [sis].[Notificaciones] ([Id],[UsuarioId],[Tipo],[Titulo],[Mensaje],[EntidadTipo],[EntidadId],[EsLeida],[LeidaUtc],[CreadaUtc]) VALUES
('9c572038-eabc-42d7-a467-7d4524f2f1dc','9ec15782-a449-4356-aa76-b75cd6e5807b',N'Sistema',N'Cuenta de demostración lista',N'La cuenta de demostración requiere cambiar la contraseña antes de continuar.',NULL,NULL,0,NULL,'2026-12-23T02:47:16.825')
;
INSERT INTO [sis].[Politicas] ([Id],[Clave],[Valor],[TipoDato],[Descripcion],[DecisionId],[EsProvisional],[VigenteDesde],[ModificadaPorUsuarioId],[FechaCreacionUtc]) VALUES
('816e0e98-25d0-f111-9518-28cdc462cb4c',N'Notas_Minima',N'0',N'Decimal',N'Nota mínima de la escala',N'D-01',0,'2026-01-01T00:00:00.000',NULL,'2026-10-25T03:38:51.902'),
('826e0e98-25d0-f111-9518-28cdc462cb4c',N'Notas_Maxima',N'20',N'Decimal',N'Nota máxima de la escala',N'D-01',0,'2026-01-01T00:00:00.000',NULL,'2026-10-25T03:38:51.902'),
('836e0e98-25d0-f111-9518-28cdc462cb4c',N'Notas_MinimaAprobatoria',N'13',N'Decimal',N'Nota mínima para aprobar una unidad didáctica',N'D-01',0,'2026-01-01T00:00:00.000',NULL,'2026-10-25T03:38:51.902'),
('846e0e98-25d0-f111-9518-28cdc462cb4c',N'Notas_DecimalesEntrada',N'2',N'Entero',N'Decimales permitidos al registrar una nota',N'D-01',1,'2026-01-01T00:00:00.000',NULL,'2026-10-25T03:38:51.902'),
('856e0e98-25d0-f111-9518-28cdc462cb4c',N'Notas_DecimalesPromedioIndicador',N'2',N'Entero',N'Decimales mostrados en promedios de indicador',N'D-05',1,'2026-01-01T00:00:00.000',NULL,'2026-10-25T03:38:51.902'),
('866e0e98-25d0-f111-9518-28cdc462cb4c',N'Notas_DecimalesNotaFinal',N'0',N'Entero',N'Decimales de la nota final de la unidad (0 = entero)',N'D-05',1,'2026-01-01T00:00:00.000',NULL,'2026-10-25T03:38:51.902'),
('876e0e98-25d0-f111-9518-28cdc462cb4c',N'Notas_RedondeoModo',N'AwayFromZero',N'Texto',N'Redondeo: medio punto hacia arriba (15.5 => 16)',N'D-05',1,'2026-01-01T00:00:00.000',NULL,'2026-10-25T03:38:51.902'),
('886e0e98-25d0-f111-9518-28cdc462cb4c',N'Evaluacion_ObligatoriaPorDefecto',N'1',N'Booleano',N'Las evaluaciones nuevas son obligatorias por defecto',N'D-03',1,'2026-01-01T00:00:00.000',NULL,'2026-10-25T03:38:51.902'),
('896e0e98-25d0-f111-9518-28cdc462cb4c',N'Asistencia_TardanzasPorFalta',N'3',N'Decimal',N'Cantidad de tardanzas equivalentes a una falta',N'D-09',1,'2026-01-01T00:00:00.000',NULL,'2026-10-25T03:38:51.902'),
('8a6e0e98-25d0-f111-9518-28cdc462cb4c',N'Asistencia_DpiPorcentaje',N'30',N'Decimal',N'Porcentaje de inasistencias que activa el DPI',N'D-11',1,'2026-01-01T00:00:00.000',NULL,'2026-10-25T03:38:51.902'),
('8b6e0e98-25d0-f111-9518-28cdc462cb4c',N'Asistencia_DpiIncluyeIgual',N'1',N'Booleano',N'1 = el DPI se activa al ALCANZAR o superar el límite',N'D-11',1,'2026-01-01T00:00:00.000',NULL,'2026-10-25T03:38:51.902'),
('8c6e0e98-25d0-f111-9518-28cdc462cb4c',N'Asistencia_NotaFinalDpi',N'0',N'Decimal',N'Nota final asignada cuando se confirma el DPI',N'D-11',1,'2026-01-01T00:00:00.000',NULL,'2026-10-25T03:38:51.902'),
('8d6e0e98-25d0-f111-9518-28cdc462cb4c',N'Asistencia_AlertaAvisoPorcentaje',N'20',N'Decimal',N'Porcentaje que dispara el aviso preventivo',N'D-12',1,'2026-01-01T00:00:00.000',NULL,'2026-10-25T03:38:51.902'),
('8e6e0e98-25d0-f111-9518-28cdc462cb4c',N'Asistencia_AlertaCriticaPorcentaje',N'25',N'Decimal',N'Porcentaje que dispara la alerta crítica',N'D-12',1,'2026-01-01T00:00:00.000',NULL,'2026-10-25T03:38:51.902'),
('8f6e0e98-25d0-f111-9518-28cdc462cb4c',N'Justificacion_PlazoDiasHabiles',N'5',N'Entero',N'Días hábiles para solicitar justificación',N'D-13',1,'2026-01-01T00:00:00.000',NULL,'2026-10-25T03:38:51.902'),
('906e0e98-25d0-f111-9518-28cdc462cb4c',N'Justificacion_AdjuntoMaxMb',N'5',N'Entero',N'Tamaño máximo del documento adjunto (MB)',N'D-13',1,'2026-01-01T00:00:00.000',NULL,'2026-10-25T03:38:51.902'),
('916e0e98-25d0-f111-9518-28cdc462cb4c',N'Rectificacion_PlazoDiasCalendario',N'15',N'Entero',N'Plazo para solicitar rectificación desde el cierre',N'D-14',1,'2026-01-01T00:00:00.000',NULL,'2026-10-25T03:38:51.902'),
('926e0e98-25d0-f111-9518-28cdc462cb4c',N'Rectificacion_DobleAprobacion',N'0',N'Booleano',N'1 = exige un segundo aprobador',N'D-14',1,'2026-01-01T00:00:00.000',NULL,'2026-10-25T03:38:51.902'),
('936e0e98-25d0-f111-9518-28cdc462cb4c',N'Rectificacion_MotivoMinCaracteres',N'20',N'Entero',N'Longitud mínima del motivo',N'D-14',1,'2026-01-01T00:00:00.000',NULL,'2026-10-25T03:38:51.902'),
('946e0e98-25d0-f111-9518-28cdc462cb4c',N'Seguridad_PasswordMinLongitud',N'10',N'Entero',N'Longitud mínima de contraseña',N'D-19',1,'2026-01-01T00:00:00.000',NULL,'2026-10-25T03:38:51.902'),
('956e0e98-25d0-f111-9518-28cdc462cb4c',N'Seguridad_PbkdfIteraciones',N'600000',N'Entero',N'Iteraciones PBKDF2-HMAC-SHA256 para nuevas contraseñas',N'D-19',1,'2026-01-01T00:00:00.000',NULL,'2026-10-25T03:38:51.902'),
('966e0e98-25d0-f111-9518-28cdc462cb4c',N'Seguridad_MaxIntentosFallidos',N'5',N'Entero',N'Intentos fallidos antes del bloqueo',N'D-20',1,'2026-01-01T00:00:00.000',NULL,'2026-10-25T03:38:51.902'),
('976e0e98-25d0-f111-9518-28cdc462cb4c',N'Seguridad_BloqueoMinutos',N'15',N'Entero',N'Minutos de bloqueo base (progresivo)',N'D-20',1,'2026-01-01T00:00:00.000',NULL,'2026-10-25T03:38:51.902'),
('986e0e98-25d0-f111-9518-28cdc462cb4c',N'Seguridad_AccessTokenMinutos',N'15',N'Entero',N'Duración del token de acceso',N'D-20',1,'2026-01-01T00:00:00.000',NULL,'2026-10-25T03:38:51.902'),
('996e0e98-25d0-f111-9518-28cdc462cb4c',N'Seguridad_InactividadMinutos',N'20',N'Entero',N'Cierre de sesión por inactividad',N'D-20',1,'2026-01-01T00:00:00.000',NULL,'2026-10-25T03:38:51.902'),
('9a6e0e98-25d0-f111-9518-28cdc462cb4c',N'Cliente_VersionMinima',N'1.0.0',N'Texto',N'Versión mínima de la aplicación cliente aceptada',N'D-02',1,'2026-01-01T00:00:00.000',NULL,'2026-10-25T03:38:51.902'),
('9b6e0e98-25d0-f111-9518-28cdc462cb4c',N'Notificacion_ReintentosMax',N'3',N'Entero',N'Reintentos de envío de correo',N'D-23',1,'2026-01-01T00:00:00.000',NULL,'2026-10-25T03:38:51.902'),
('9c6e0e98-25d0-f111-9518-28cdc462cb4c',N'Notificacion_EsperaMinutos',N'1,5,15',N'Texto',N'Espera creciente entre reintentos (minutos)',N'D-23',1,'2026-01-01T00:00:00.000',NULL,'2026-10-25T03:38:51.902'),
('9d6e0e98-25d0-f111-9518-28cdc462cb4c',N'Retencion_AuditoriaAnios',N'10',N'Entero',N'Años de conservación de la auditoría',N'D-25',1,'2026-01-01T00:00:00.000',NULL,'2026-10-25T03:38:51.902'),
('9e6e0e98-25d0-f111-9518-28cdc462cb4c',N'Retencion_AsistenciaAnios',N'5',N'Entero',N'Años de conservación de la asistencia detallada',N'D-26',1,'2026-01-01T00:00:00.000',NULL,'2026-10-25T03:38:51.902'),
('9f6e0e98-25d0-f111-9518-28cdc462cb4c',N'Respaldo_CompletoHora',N'23:00',N'Texto',N'Hora del respaldo completo diario',N'D-27',1,'2026-01-01T00:00:00.000',NULL,'2026-10-25T03:38:51.902'),
('a06e0e98-25d0-f111-9518-28cdc462cb4c',N'Respaldo_DiferencialHoras',N'6',N'Entero',N'Cada cuántas horas se hace el respaldo diferencial',N'D-27',1,'2026-01-01T00:00:00.000',NULL,'2026-10-25T03:38:51.902'),
('a16e0e98-25d0-f111-9518-28cdc462cb4c',N'Respaldo_LogMinutos',N'30',N'Entero',N'Cada cuántos minutos se respalda el log de transacciones',N'D-27',1,'2026-01-01T00:00:00.000',NULL,'2026-10-25T03:38:51.902'),
('a26e0e98-25d0-f111-9518-28cdc462cb4c',N'Respaldo_RetencionDiariosDias',N'30',N'Entero',N'Días que se conservan los respaldos diarios',N'D-27',1,'2026-01-01T00:00:00.000',NULL,'2026-10-25T03:38:51.902'),
('a36e0e98-25d0-f111-9518-28cdc462cb4c',N'Respaldo_RetencionSemanales',N'12',N'Entero',N'Semanas que se conservan los respaldos semanales',N'D-27',1,'2026-01-01T00:00:00.000',NULL,'2026-10-25T03:38:51.902'),
('a46e0e98-25d0-f111-9518-28cdc462cb4c',N'Respaldo_RetencionMensuales',N'12',N'Entero',N'Meses que se conservan los respaldos mensuales',N'D-27',1,'2026-01-01T00:00:00.000',NULL,'2026-10-25T03:38:51.902'),
('a56e0e98-25d0-f111-9518-28cdc462cb4c',N'Respaldo_RetencionAnuales',N'5',N'Entero',N'Años que se conservan los respaldos anuales',N'D-27',1,'2026-01-01T00:00:00.000',NULL,'2026-10-25T03:38:51.902'),
('a66e0e98-25d0-f111-9518-28cdc462cb4c',N'Respaldo_VerificacionDias',N'7',N'Entero',N'Cada cuántos días se verifica una restauración',N'D-27',1,'2026-01-01T00:00:00.000',NULL,'2026-10-25T03:38:51.902'),
('a76e0e98-25d0-f111-9518-28cdc462cb4c',N'Foto_MaxMb',N'5',N'Entero',N'Tamaño máximo de la foto de perfil (MB)',NULL,1,'2026-01-01T00:00:00.000',NULL,'2026-10-25T03:38:51.902'),
('a86e0e98-25d0-f111-9518-28cdc462cb4c',N'Foto_CambiosPorDia',N'5',N'Entero',N'Cambios de foto permitidos por usuario por día',NULL,1,'2026-01-01T00:00:00.000',NULL,'2026-10-25T03:38:51.902'),
('a96e0e98-25d0-f111-9518-28cdc462cb4c',N'Foto_LadoPx',N'512',N'Entero',N'Lado de la imagen final (px)',NULL,1,'2026-01-01T00:00:00.000',NULL,'2026-10-25T03:38:51.902'),
('aa6e0e98-25d0-f111-9518-28cdc462cb4c',N'Foto_MiniaturaPx',N'128',N'Entero',N'Lado de la miniatura (px)',NULL,1,'2026-01-01T00:00:00.000',NULL,'2026-10-25T03:38:51.902'),
('ab6e0e98-25d0-f111-9518-28cdc462cb4c',N'Foto_MinPx',N'200',N'Entero',N'Dimensión mínima aceptada (px)',NULL,1,'2026-01-01T00:00:00.000',NULL,'2026-10-25T03:38:51.902'),
('ac6e0e98-25d0-f111-9518-28cdc462cb4c',N'Foto_MaxPx',N'6000',N'Entero',N'Dimensión máxima aceptada (px)',NULL,1,'2026-01-01T00:00:00.000',NULL,'2026-10-25T03:38:51.902'),
('e06abb24-b8fd-f111-957b-28cdc462cb4c',N'Institucion_Nombre',N'Instituto de Educación Superior Tecnológico Público "Julio César Tello"',N'Texto',N'Nombre oficial de la institución para actas y certificados',NULL,0,'2026-01-01T00:00:00.000',NULL,'2026-12-22T03:31:16.733'),
('e16abb24-b8fd-f111-957b-28cdc462cb4c',N'Institucion_CodigoModular',N'0623082',N'Texto',N'Código modular oficial del IESTP Julio César Tello (DRELM/convocatorias 2024-2026)',NULL,0,'2026-01-01T00:00:00.000',NULL,'2026-12-22T03:31:16.733'),
('e26abb24-b8fd-f111-957b-28cdc462cb4c',N'Institucion_Direccion',N'Mz. "A", Lote 1, Sector Tercero, Grupo Residencial 2 (Ref. Avenidas Bolívar y Central), Villa El Salvador, Lima',N'Texto',N'Dirección oficial institucional',NULL,0,'2026-01-01T00:00:00.000',NULL,'2026-12-22T03:31:16.734'),
('e36abb24-b8fd-f111-957b-28cdc462cb4c',N'Institucion_DirectorGeneral',N'Mg. Marcos Sandoval Yeren',N'Texto',N'Director General vigente desde enero de 2026',NULL,0,'2026-01-01T00:00:00.000',NULL,'2026-12-22T03:31:16.734'),
('e46abb24-b8fd-f111-957b-28cdc462cb4c',N'Institucion_Telefonos',N'(01) 287-3676 / (01) 287-8585 / (01) 287-9783',N'Texto',N'Teléfonos institucionales publicados en iestpjctello.edu.pe',NULL,0,'2026-01-01T00:00:00.000',NULL,'2026-12-22T03:31:16.734'),
('e56abb24-b8fd-f111-957b-28cdc462cb4c',N'Institucion_Correo',N'info@iestpjctello.edu.pe',N'Texto',N'Correo institucional de contacto',NULL,0,'2026-01-01T00:00:00.000',NULL,'2026-12-22T03:31:16.734'),
('e66abb24-b8fd-f111-957b-28cdc462cb4c',N'Institucion_HorarioAtencion',N'Lunes a viernes, 8:00 a. m. a 10:00 p. m.',N'Texto',N'Horario de atención publicado',NULL,0,'2026-01-01T00:00:00.000',NULL,'2026-12-22T03:31:16.734'),
('e76abb24-b8fd-f111-957b-28cdc462cb4c',N'Institucion_SitioWeb',N'https://iestpjctello.edu.pe/',N'Texto',N'Portal web oficial',NULL,0,'2026-01-01T00:00:00.000',NULL,'2026-12-22T03:31:16.734'),
('e86abb24-b8fd-f111-957b-28cdc462cb4c',N'Institucion_Turnos',N'Diurno, Nocturno',N'Texto',N'Turnos oficiales de estudio',NULL,0,'2026-01-01T00:00:00.000',NULL,'2026-12-22T03:31:16.734'),
('e96abb24-b8fd-f111-957b-28cdc462cb4c',N'Institucion_NivelDuracion',N'Profesional Técnico - 3 años / 6 semestres (ciclos I al VI)',N'Texto',N'Nivel formativo y duración',NULL,0,'2026-01-01T00:00:00.000',NULL,'2026-12-22T03:31:16.734'),
('ea6abb24-b8fd-f111-957b-28cdc462cb4c',N'Institucion_NormativaLAG',N'RVM N° 049-2022-MINEDU',N'Texto',N'Lineamientos Académicos Generales vigentes (escala vigesimal y nota mínima 13)',NULL,0,'2026-01-01T00:00:00.000',NULL,'2026-12-22T03:31:16.734')
;
INSERT INTO [sis].[PreferenciasNotificacion] ([UsuarioId],[RecibirCorreo],[AlertasAsistencia],[NotasPublicadas],[Solicitudes]) VALUES
('14d76a4e-20e9-8ff9-e6cb-0e27731325be',0,1,1,1),
('0692bd69-4395-31a2-a618-14d437c23c70',0,1,1,1),
('0fbf9924-6f8e-aa86-f1c6-21e917f5becb',0,1,1,1),
('d8576175-c09c-a6c7-5b2f-29ff830e8a45',0,1,1,1),
('c740d787-ff64-603a-3b93-316f0a2a3d9d',0,1,1,1),
('3bc8772d-1c2e-bf8e-d215-33b5f0d36a8f',0,1,1,1),
('673db061-d1d6-d18c-160d-3bb2ab8e452c',0,1,1,1),
('a04771e0-d248-d3bd-0a3c-3fd7cca0693b',0,1,1,1),
('e6a4ea01-fb2a-468c-5513-521866ecb957',0,1,1,1),
('16d9d942-6ca0-8d20-2a61-57d1f39cf41f',0,1,1,1),
('3aeca78e-bc19-6184-f601-5d5014bc2360',0,1,1,1),
('24f07976-d64c-7e2e-1894-5e0f4d1746ab',0,1,1,1),
('bc3d1435-d81b-eb91-009f-600bbeeb9ab0',0,1,1,1),
('194cb014-7c1d-4e4d-a011-63ccb39c5a9b',0,1,1,1),
('2ede6103-8670-dce6-f32b-64a15fa5db38',0,1,1,1),
('ba88f5df-fe89-ca95-f070-6c06656d4f8c',0,1,1,1),
('94595b7f-d1e1-92bb-645f-6cb4b0cc93e9',0,1,1,1),
('319c0fe1-94d6-42f2-8572-702dfb86e8c4',0,1,1,1),
('9dda21c1-fffd-265c-5a7b-72f817dec51c',0,1,1,1),
('6f5101d5-4c4c-edc9-5b1f-735be56cc560',0,1,1,1),
('7aa43fa3-d604-8e37-7cc5-83dea04ca372',0,1,1,1),
('b315ad17-33a6-6233-25d0-8698181a57f4',0,1,1,1),
('37bc04a5-0325-4f30-82ac-8a370413388f',0,1,1,1),
('1f8205c2-5987-cec1-2725-8b89af23bb5a',0,1,1,1),
('542272ca-4857-b852-9095-8f2aef25271f',0,1,1,1),
('895e2d3a-6255-684e-17b3-96416d949fdb',0,1,1,1),
('2d55f191-2282-5440-7384-9838e9e7fcfb',0,1,1,1),
('5eb2d9bc-a563-2ed9-9422-a367a229c188',0,1,1,1),
('1ffa0f6c-91da-4071-9ede-b13267d481b1',0,1,1,1),
('9ec15782-a449-4356-aa76-b75cd6e5807b',0,1,1,1),
('0e06b180-01bf-2255-457e-bfce95c82a65',0,1,1,1),
('ea9fa2d7-35b0-c342-5351-c90823e585af',0,1,1,1),
('b10497a0-66f6-263e-66c1-c97a46673aff',0,1,1,1),
('b1120f97-ee93-ea2d-337f-cee886d922fd',0,1,1,1),
('49967ab6-3215-cf2d-6ac1-cf70a16d4568',0,1,1,1),
('23234b1c-445f-b617-b4c6-d09f3fd51806',0,1,1,1),
('f9690bad-0f46-9a6d-1d19-d363f54a461e',0,1,1,1),
('6403614a-57e8-2154-dad6-d908a39b35b0',0,1,1,1),
('53147630-3a01-6aeb-41b0-e8c35226468b',0,1,1,1),
('dc787fc8-7b48-458c-a971-f559b9990edb',0,1,1,1),
('254e86a1-bd42-a940-414f-fc7dde22583e',0,1,1,1)
;
INSERT INTO [aca].[Docentes] ([Id],[PersonaId],[Especialidad],[EstaActivo]) VALUES
('dc100001-0000-0000-0000-000000000001','d1000001-0000-0000-0000-000000000001',N'Gestión Empresarial y RRHH',1),
('dc100001-0000-0000-0000-000000000002','d1000001-0000-0000-0000-000000000002',N'Finanzas y Administración',1),
('dc100001-0000-0000-0000-000000000003','d1000001-0000-0000-0000-000000000003',N'Marketing y Comercio',1),
('dc100001-0000-0000-0000-000000000004','d1000001-0000-0000-0000-000000000004',N'Secretariado y Gestión Documental',1),
('dc100001-0000-0000-0000-000000000005','d1000001-0000-0000-0000-000000000005',N'Administración Ejecutiva',1),
('dc100001-0000-0000-0000-000000000006','d1000001-0000-0000-0000-000000000006',N'Contabilidad y Tributación',1),
('dc100001-0000-0000-0000-000000000007','d1000001-0000-0000-0000-000000000007',N'Contabilidad de Costos y Auditoria',1),
('dc100001-0000-0000-0000-000000000008','d1000001-0000-0000-0000-000000000008',N'Finanzas y Estados Financieros',1),
('dc100001-0000-0000-0000-000000000009','d1000001-0000-0000-0000-000000000009',N'Instalaciones Eléctricas y Automatización',1),
('dc100001-0000-0000-0000-000000000010','d1000001-0000-0000-0000-000000000010',N'Máquinas Eléctricas y Control Industrial',1),
('dc100001-0000-0000-0000-000000000011','d1000001-0000-0000-0000-000000000011',N'Sistemas de Control y PLC',1),
('dc100001-0000-0000-0000-000000000012','d1000001-0000-0000-0000-000000000012',N'Mecanizado y CNC',1),
('dc100001-0000-0000-0000-000000000013','d1000001-0000-0000-0000-000000000013',N'Soldadura Industrial',1),
('dc100001-0000-0000-0000-000000000014','d1000001-0000-0000-0000-000000000014',N'Diseño Mecánico y Moldes',1),
('dc100001-0000-0000-0000-000000000015','d1000001-0000-0000-0000-000000000015',N'Motor y Transmisión Automotriz',1),
('dc100001-0000-0000-0000-000000000016','d1000001-0000-0000-0000-000000000016',N'Electrónica Automotriz y Diagnóstico',1),
('dc100001-0000-0000-0000-000000000017','d1000001-0000-0000-0000-000000000017',N'Sistemas de Frenos y Suspensión',1),
('dc100001-0000-0000-0000-000000000018','d1000001-0000-0000-0000-000000000018',N'Electrónica y Sistemas de Confort',1),
('0fac8716-1f0e-cc22-8785-1489058e2029','0f6e31ea-894e-e272-5a06-469353334bfc',N'Estructura de Datos',1),
('e58d3e64-304b-cb05-80b0-2badc2a40732','aebbd516-ac4a-de93-f9de-6a216d9f1c39',N'Desarrollo Web y Aplicaciones Móviles',1),
('5b1277be-3c72-8ff6-03b3-4605061819f9','1784ebf9-75b4-125d-d0f9-6c8dd7924458',N'Programación Matemática',1),
('2626b7ec-71f5-4399-d3e6-5aa547fc7bd9','57f0e9ac-cb13-977e-61c3-ca884f2e0436',N'Programación Distribuida',1),
('823713e5-2ae6-8ee6-a922-6877bba70d79','b8e0f00d-0431-86b7-414e-4624224403be',N'Redes, Servidores y Ciberseguridad',1),
('75c2e780-bc75-4416-8d2c-87407f8072cd','6a9f3c8a-7d72-4371-b5f2-f9aa90b00a4c',N'General',0),
('36aaadff-058e-a8a2-fcbe-9ae325b9799b','90ba2b31-38ca-bff6-ff21-a119e876b048',N'Análisis de Sistemas y Gestión TI',1),
('d0d0efc2-22e4-46b8-b5c6-a14e7f377d2c','f753e9c8-c737-ff72-35ed-c29fe3fc87e9',N'Administración de Base de Datos',1),
('1fbcad55-0672-1b91-73bd-a3c755897d4e','cb678ea6-3dc6-8062-e937-6a9bfd3e5b57',N'Modelamiento de Software',1),
('d269bbce-78cf-fb2a-e755-b32ab962f46b','a66c8b76-3cde-a981-df9c-cd27f4596e3f',N'Arquitectura de Software y Bases de Datos',1),
('e5492adb-8b6f-4334-bb3e-e0e8938e7742','1acd495d-38ea-51ec-997e-37087d5354ba',N'Programación Concurrente y Ofimática',1)
;
INSERT INTO [aca].[Estudiantes] ([Id],[PersonaId],[ProgramaId],[CodigoEstudiante],[FechaIngreso],[Estado]) VALUES
('4da6fc7b-fd6f-12d7-5440-027c2aeec1b3','eb56cb59-a336-171a-816e-595e1bcdd773','ae83ddf8-2597-7418-d6ca-3e5f711918eb',N'E024','2026-11-26T00:00:00.000',N'Activo'),
('b77f87d6-9002-4d09-81e6-047ec8b659fc','7c995bc4-c57b-46ed-bde1-154eb01ddca5','c66abb24-b8fd-f111-957b-28cdc462cb4c',N'E126','2026-01-16T00:00:00.000',N'Activo'),
('d9ce63ee-ffa6-4408-8225-04cb009cd34e','659a9d78-fb62-4393-a1ba-1472b5acdaec','7831bd77-a904-3e98-56cc-241b57b946a3',N'E62','2026-01-06T00:00:00.000',N'Activo'),
('cedacf6a-70a6-48b5-a327-061d3282659c','43e6946e-386b-4b7f-a837-5190778e13d8','c56abb24-b8fd-f111-957b-28cdc462cb4c',N'E92','2026-01-18T00:00:00.000',N'Activo'),
('8fd3eae2-1875-416f-9747-06bb7b8d87b0','23f6f8b7-c67a-4d47-b8b0-2ba0c809017c','c76abb24-b8fd-f111-957b-28cdc462cb4c',N'E101','2026-01-09T00:00:00.000',N'Activo'),
('8f5ca336-4c88-418f-8622-098b34a1c353','7fd5bd37-88e6-4ce6-83f2-4488dbf14f3d','c76abb24-b8fd-f111-957b-28cdc462cb4c',N'E113','2026-01-21T00:00:00.000',N'Activo'),
('5108acae-5385-4c26-af35-0c518c515074','684c3690-06f6-4e2f-a81e-c76b9a6ba0cb','43161a48-ce37-4a91-1d3f-0597959adafa',N'E37','2026-01-17T00:00:00.000',N'Activo'),
('526e22ba-ac7c-402a-af04-0cde97f3e6c3','f2af393e-89d5-4c10-a99d-7e608df6961e','c56abb24-b8fd-f111-957b-28cdc462cb4c',N'E87','2026-01-13T00:00:00.000',N'Activo'),
('41d2a329-2e96-4a9b-857a-0eef24fb9858','a3919eec-4e13-4aa3-8fbc-24860c590356','43161a48-ce37-4a91-1d3f-0597959adafa',N'E35','2026-01-15T00:00:00.000',N'Activo'),
('d897f1b8-a9ef-487a-8a3a-0f5316e203a9','cb9299a5-f53d-4b0c-bf01-fe5787c72ecf','7831bd77-a904-3e98-56cc-241b57b946a3',N'E68','2026-01-12T00:00:00.000',N'Activo'),
('1240f2ec-b0a2-43d8-ac7c-132b0d98ec54','ce0d3638-2f3d-4a2c-94d1-5a22d402225b','c56abb24-b8fd-f111-957b-28cdc462cb4c',N'E97','2026-01-23T00:00:00.000',N'Activo'),
('0baea420-f0c0-aae1-7b49-132e8be7cb25','78679a5e-ff73-e511-0c30-ad9981415a7e','ae83ddf8-2597-7418-d6ca-3e5f711918eb',N'E023','2026-11-26T00:00:00.000',N'Activo'),
('52341011-2a40-c95e-de6a-13b36a955f9c','c6002e6b-68d0-34e4-ecb3-3d4aa68f9daf','ae83ddf8-2597-7418-d6ca-3e5f711918eb',N'E017','2026-11-26T00:00:00.000',N'Activo'),
('5626d32c-dfce-429f-b922-176d0f7ed253','7e3b4b19-92f2-4bdc-a313-cb96350a36f5','c66abb24-b8fd-f111-957b-28cdc462cb4c',N'E117','2026-01-07T00:00:00.000',N'Activo'),
('779cfc42-52a6-4d82-a7c9-195bd0ab5bee','e8eab4ca-7df2-4f06-b733-fde582c843dc','c46abb24-b8fd-f111-957b-28cdc462cb4c',N'E53','2026-01-15T00:00:00.000',N'Activo'),
('3c35ac6e-af41-4273-a7c5-1a4a9ede2340','1d8b014a-ee48-465e-9e5f-4f5ac9acde63','c46abb24-b8fd-f111-957b-28cdc462cb4c',N'E57','2026-01-19T00:00:00.000',N'Activo'),
('acc0b633-c1a2-4b58-8f0b-1b1a5ec420c3','a7dac53f-6829-41c6-9a35-cccb7c62ad87','43161a48-ce37-4a91-1d3f-0597959adafa',N'E31','2026-01-11T00:00:00.000',N'Activo'),
('1fd06cf4-1dfa-430c-b8bf-2201519277cb','db6e7e51-903d-40e0-ac1b-3f6a33df4bdf','c56abb24-b8fd-f111-957b-28cdc462cb4c',N'E95','2026-01-21T00:00:00.000',N'Activo'),
('676d15ee-52e5-fa34-1e4c-22defa78de46','9c9a63d9-4851-20a8-bd9c-f6835b43b488','ae83ddf8-2597-7418-d6ca-3e5f711918eb',N'E025','2026-11-26T00:00:00.000',N'Activo'),
('220deab1-ebd8-4024-9921-2658c894201f','56177dba-9ec0-452f-9203-4a9fa34cf1ec','7831bd77-a904-3e98-56cc-241b57b946a3',N'E71','2026-01-15T00:00:00.000',N'Activo'),
('05de2cba-6697-4254-9f10-267a1268b590','de4e3150-4297-416e-bb72-3d6ca7d5a2d6','c66abb24-b8fd-f111-957b-28cdc462cb4c',N'E133','2026-01-23T00:00:00.000',N'Activo'),
('efb5229e-a95b-4a5d-b35d-27400d805862','f2139f8d-0f15-461b-ad28-2b55832c1143','7831bd77-a904-3e98-56cc-241b57b946a3',N'E75','2026-01-19T00:00:00.000',N'Activo'),
('fe1a8dfb-1962-473e-8247-27434eb3ba23','1652aaa1-7438-45c2-8773-05c75e4fec1d','7831bd77-a904-3e98-56cc-241b57b946a3',N'E66','2026-01-10T00:00:00.000',N'Activo'),
('3ffc4e6f-0485-4fa4-9aec-2acd9fddcfa9','c2b66989-62c4-4650-87e3-070a434e1332','c66abb24-b8fd-f111-957b-28cdc462cb4c',N'E131','2026-01-21T00:00:00.000',N'Activo'),
('416e8e78-0115-3a92-5072-2cff6b421220','4788e323-bf30-789b-813c-7af54a7d9901','ae83ddf8-2597-7418-d6ca-3e5f711918eb',N'E004','2026-11-26T00:00:00.000',N'Activo'),
('581b7b13-adfe-4482-ad61-2f6be6583548','e564dbb7-36f3-40a9-8fe3-95ab17774d9e','7831bd77-a904-3e98-56cc-241b57b946a3',N'E65','2026-01-09T00:00:00.000',N'Activo'),
('d7a297f3-4359-4431-a13b-2fedce35768a','061e2440-decc-467e-95b3-be19141af391','c46abb24-b8fd-f111-957b-28cdc462cb4c',N'E46','2026-01-08T00:00:00.000',N'Activo'),
('95ae7f78-1090-490d-bd20-31f38427d8f1','bd0cd90e-886c-43cb-ba0f-24c203ce6056','c46abb24-b8fd-f111-957b-28cdc462cb4c',N'E59','2026-01-21T00:00:00.000',N'Activo'),
('a85a8f6f-6b38-9728-0499-34af212a08cf','45ad18b2-37d7-0b55-541f-aa861711b203','ae83ddf8-2597-7418-d6ca-3e5f711918eb',N'E021','2026-11-26T00:00:00.000',N'Activo'),
('96ad81a0-22b8-4012-8352-34c8e1f73f0a','08d46d58-5235-442d-8124-9c61c2bc39ac','7831bd77-a904-3e98-56cc-241b57b946a3',N'E78','2026-01-22T00:00:00.000',N'Activo'),
('7926db74-3b17-4521-a553-3590e5488988','d9a8d9c2-688c-46ae-bf5f-1d930fc7cb3d','7831bd77-a904-3e98-56cc-241b57b946a3',N'E74','2026-01-18T00:00:00.000',N'Activo'),
('f008dc4b-33dc-4be8-b8bb-35b630b09f4c','014eab54-fa48-421e-93ee-bcad475c2b17','c56abb24-b8fd-f111-957b-28cdc462cb4c',N'E90','2026-01-16T00:00:00.000',N'Activo'),
('9d3249fb-e5ab-46c0-867c-370b0ec2e067','434dcb20-1b71-4250-94b1-e3160dda383f','c76abb24-b8fd-f111-957b-28cdc462cb4c',N'E103','2026-01-11T00:00:00.000',N'Activo'),
('5960d6df-7dfa-4da7-8689-37504d62d1e2','0976efc7-b3ea-4d08-b412-35b9742fa0e0','c46abb24-b8fd-f111-957b-28cdc462cb4c',N'E54','2026-01-16T00:00:00.000',N'Activo'),
('46a8dd16-8b84-405c-821f-379080ced578','a27e6d8f-b8d9-4564-bd4a-bc3ac1593ba0','43161a48-ce37-4a91-1d3f-0597959adafa',N'E27','2026-01-07T00:00:00.000',N'Activo'),
('2d780848-6cf2-41a3-adf6-389d65c3fb9a','b9bb59b9-3151-4d91-a1d0-f6b9cc79aa28','43161a48-ce37-4a91-1d3f-0597959adafa',N'E33','2026-01-13T00:00:00.000',N'Activo'),
('c179322d-6ffd-465d-8fb3-3a49d7da0022','8775a953-0f19-43b5-9d94-65a8059dc3f7','c56abb24-b8fd-f111-957b-28cdc462cb4c',N'E80','2026-01-06T00:00:00.000',N'Activo'),
('847d0c20-7f80-44ba-9328-3ad2578447ed','09129886-15b2-4459-bc0d-abcab5e89ee5','c56abb24-b8fd-f111-957b-28cdc462cb4c',N'E84','2026-01-10T00:00:00.000',N'Activo'),
('c940757a-80f7-4bf1-ad01-3f3e292c176e','c01fc855-fd6f-41c0-ab88-1f9673adb329','c66abb24-b8fd-f111-957b-28cdc462cb4c',N'E120','2026-01-10T00:00:00.000',N'Activo'),
('ca6f1672-e348-cbbf-36cc-40dbf6a55051','54112026-c8af-cfac-1280-9807d07b9125','ae83ddf8-2597-7418-d6ca-3e5f711918eb',N'E013','2026-11-26T00:00:00.000',N'Activo'),
('dcb01fc2-513e-43f5-b800-42a8abcec769','cada61eb-2626-42c9-ab5e-2aebfb453f71','c46abb24-b8fd-f111-957b-28cdc462cb4c',N'E55','2026-01-17T00:00:00.000',N'Activo'),
('4a574336-3d5b-a24d-97e4-482a0a66bb7d','59eebd14-4fae-4d46-7b70-7431a706f476','ae83ddf8-2597-7418-d6ca-3e5f711918eb',N'E022','2026-11-26T00:00:00.000',N'Activo'),
('9973337b-7e2a-4f1b-b6c6-4ba991c38f8f','3226de72-3792-4153-8ce5-5162da03ac3e','c66abb24-b8fd-f111-957b-28cdc462cb4c',N'E127','2026-01-17T00:00:00.000',N'Activo'),
('59a94d45-4a94-4e5a-b905-52265341789b','ef1a1b70-6016-445b-9721-ce0363a5a9e6','7831bd77-a904-3e98-56cc-241b57b946a3',N'E76','2026-01-20T00:00:00.000',N'Activo'),
('a8d88bdb-8ca5-4ae8-a870-52b24ada1158','cb4c92f7-afca-4f38-ac75-33290d11cc32','c46abb24-b8fd-f111-957b-28cdc462cb4c',N'E50','2026-01-12T00:00:00.000',N'Activo'),
('1777ce92-7fda-1005-8a15-544fe948adac','dbb67479-777f-7ad6-a2b1-7d139da53df5','ae83ddf8-2597-7418-d6ca-3e5f711918eb',N'E016','2026-11-26T00:00:00.000',N'Activo'),
('75275d84-b8d7-dc53-e746-568e12d291d0','0d49e3d0-5482-59ed-b883-4da9ad055c2a','7831bd77-a904-3e98-56cc-241b57b946a3',N'E007','2026-08-17T00:00:00.000',N'Activo'),
('4da49369-fc25-4462-9160-585cf0fdf471','9badad34-2cb0-4b09-b63f-6c0533246dd3','c66abb24-b8fd-f111-957b-28cdc462cb4c',N'E119','2026-01-09T00:00:00.000',N'Activo'),
('91ffb70e-9cad-435c-9878-5a1c35bf239b','5c3c9f90-07d4-480e-8694-25d5e66ab7f7','c66abb24-b8fd-f111-957b-28cdc462cb4c',N'E121','2026-01-11T00:00:00.000',N'Activo'),
('d10b2664-bcd4-4b6e-b7fc-5b90a46f802b','9e79e6d3-d415-4597-b0b8-8690c98eb62b','7831bd77-a904-3e98-56cc-241b57b946a3',N'E70','2026-01-14T00:00:00.000',N'Activo'),
('0cd7e5c4-2ebe-4025-9406-5c943c66817f','c7661d52-1e3f-40c4-adda-566a9d84ee4e','c56abb24-b8fd-f111-957b-28cdc462cb4c',N'E83','2026-01-09T00:00:00.000',N'Activo'),
('60e51452-d234-47de-a202-5ca2d19556c4','e719b214-9d6b-41ff-a737-11749d424538','c76abb24-b8fd-f111-957b-28cdc462cb4c',N'E107','2026-01-15T00:00:00.000',N'Activo'),
('3758fa65-27eb-4700-bd01-5ee280816fc8','d1d1088e-e576-4fa0-ad20-e56fbf0b53a9','c46abb24-b8fd-f111-957b-28cdc462cb4c',N'E45','2026-01-07T00:00:00.000',N'Activo'),
('c3d13ca1-8931-4cfe-997a-5f908cc507a6','71b07bc6-17a7-4706-9b28-409c47e251ab','c46abb24-b8fd-f111-957b-28cdc462cb4c',N'E61','2026-01-23T00:00:00.000',N'Activo'),
('6bd30820-7f2c-7ad5-12c1-612676b9d7b8','2ceae6ac-c34a-3a89-20e8-7e6f5d4dd77f','ae83ddf8-2597-7418-d6ca-3e5f711918eb',N'E011','2026-11-26T00:00:00.000',N'Activo'),
('3720420e-ed5f-4ae1-bcf8-6408da6039dd','47b8acec-f974-4f4d-a59d-9946fac0985e','c56abb24-b8fd-f111-957b-28cdc462cb4c',N'E86','2026-01-12T00:00:00.000',N'Activo'),
('b73b4c2f-b91c-4aa5-8dbe-640c167c588f','a375d8bf-79a7-4ece-bf97-ac4b71349e73','c76abb24-b8fd-f111-957b-28cdc462cb4c',N'E106','2026-01-14T00:00:00.000',N'Activo'),
('79e10497-d66d-445e-8528-67ab8b3f78f8','dd3b9d1f-1d2a-4056-8ef6-49d77d76ca14','43161a48-ce37-4a91-1d3f-0597959adafa',N'E30','2026-01-10T00:00:00.000',N'Activo'),
('0913bd68-707d-4a4f-9f4a-6b2544d57259','198a22ab-bbe0-4e02-93af-c3dda3ff72e4','c46abb24-b8fd-f111-957b-28cdc462cb4c',N'E47','2026-01-09T00:00:00.000',N'Activo'),
('61abf283-884b-43de-b64c-6c3d8577828a','852fa890-c055-4456-901d-50788c43b08b','c76abb24-b8fd-f111-957b-28cdc462cb4c',N'E115','2026-01-23T00:00:00.000',N'Activo'),
('54b5e538-8ef1-43f2-bc0b-7084ef3461d7','97be34de-a2fd-4219-8e60-d18c70804071','c66abb24-b8fd-f111-957b-28cdc462cb4c',N'E132','2026-01-22T00:00:00.000',N'Activo'),
('60503d79-7b3d-4aa9-94a3-70cdad67c945','7526ae98-5a6d-47b1-9fde-81512725763c','7831bd77-a904-3e98-56cc-241b57b946a3',N'E72','2026-01-16T00:00:00.000',N'Activo'),
('371f1267-41bd-4667-8f52-7589b6f3c8f5','8da2ec56-8fc1-424b-86da-eb2fa8efd3a6','c76abb24-b8fd-f111-957b-28cdc462cb4c',N'E99','2026-01-07T00:00:00.000',N'Activo'),
('4f51d84e-cea7-49a3-8738-7acc694f5811','2664677f-cc4e-4288-92fc-0ee3db53fe0b','43161a48-ce37-4a91-1d3f-0597959adafa',N'E29','2026-01-09T00:00:00.000',N'Activo'),
('278b68bf-0f18-4110-b22d-7ad20f384957','2fd239b8-ac51-467f-8425-e297fb50cbc1','c76abb24-b8fd-f111-957b-28cdc462cb4c',N'E98','2026-01-06T00:00:00.000',N'Activo'),
('e2159c4f-f102-46ab-8b86-7b2be751fe22','7670a03f-fba6-4082-bf06-2a1d4cb76696','c46abb24-b8fd-f111-957b-28cdc462cb4c',N'E49','2026-01-11T00:00:00.000',N'Activo'),
('f24b9308-0733-e649-2cad-803487706874','ab178197-7e1d-57a2-385d-33e9cde7b511','43161a48-ce37-4a91-1d3f-0597959adafa',N'E008','2026-08-17T00:00:00.000',N'Activo'),
('aa3e2733-664b-4114-be12-879dd786f0cd','9af00b1b-7741-4b0f-9cf4-ebafe93de604','c76abb24-b8fd-f111-957b-28cdc462cb4c',N'E102','2026-01-10T00:00:00.000',N'Activo'),
('b2e7a95f-2f08-4e81-ab75-8eb1577676ae','0921b797-10dd-4ee9-8976-b0d4d8c57599','c66abb24-b8fd-f111-957b-28cdc462cb4c',N'E128','2026-01-18T00:00:00.000',N'Activo'),
('c66a0377-8499-41b0-9957-8fe7a43a18b6','98d6a615-1f7f-40fd-a11b-3c81cf04d173','c46abb24-b8fd-f111-957b-28cdc462cb4c',N'E51','2026-01-13T00:00:00.000',N'Activo'),
('252109c1-9e48-457f-bcea-92360ad760b8','0193678d-a345-48c9-a8d5-d04783ec3601','7831bd77-a904-3e98-56cc-241b57b946a3',N'E63','2026-01-07T00:00:00.000',N'Activo'),
('1831e58c-19f7-45f1-9ca0-93b1f128295d','10c18aa8-7a76-46cb-9d74-e7f8e15587af','7831bd77-a904-3e98-56cc-241b57b946a3',N'E79','2026-01-23T00:00:00.000',N'Activo'),
('490debb7-7ec5-d909-7c50-93ec9be61319','cfc9fced-a285-ccc2-e0f2-2fe770c1f8ae','ae83ddf8-2597-7418-d6ca-3e5f711918eb',N'E020','2026-11-26T00:00:00.000',N'Activo'),
('e6f1671b-9d3e-43e7-b925-943ceff8bf02','1441ab6c-39e9-4ad7-8d58-79ab04e10045','c66abb24-b8fd-f111-957b-28cdc462cb4c',N'E116','2026-01-06T00:00:00.000',N'Activo'),
('bb49a37e-afc4-3a56-77cc-96370950c9a2','28511d47-d642-96d0-08e6-2b0b024d2824','ae83ddf8-2597-7418-d6ca-3e5f711918eb',N'E018','2026-11-26T00:00:00.000',N'Activo'),
('21b6bbc7-a99c-4671-8da3-992ba17a2b5d','d2ff4946-7d63-490d-9049-bb34cf3ae32e','43161a48-ce37-4a91-1d3f-0597959adafa',N'E26','2026-01-06T00:00:00.000',N'Activo'),
('51d2bb5b-ed91-e4f9-3e03-9a387c8481db','def16335-9232-b439-c09b-630a5846f048','ae83ddf8-2597-7418-d6ca-3e5f711918eb',N'E014','2026-11-26T00:00:00.000',N'Activo'),
('246eafe2-239f-460f-a079-9b600e55b96f','8f41d1db-5b6a-4ce3-96bc-e98445e5ed21','43161a48-ce37-4a91-1d3f-0597959adafa',N'E34','2026-01-14T00:00:00.000',N'Activo'),
('4911ca6e-cf97-4970-9117-9d9ce5a06866','5807af3f-9e67-4bcb-991e-980498080af6','c76abb24-b8fd-f111-957b-28cdc462cb4c',N'E110','2026-01-18T00:00:00.000',N'Activo'),
('d46995f6-fcea-4b23-a251-9f6c7e2a6fcf','946cd51f-7824-4db6-bc1c-b18f8af5cfbf','c46abb24-b8fd-f111-957b-28cdc462cb4c',N'E56','2026-01-18T00:00:00.000',N'Activo'),
('ce37ed95-3be9-4eec-92e9-a03933f8d4e0','02e8475c-e183-4537-9b37-ed1c8a84630e','7831bd77-a904-3e98-56cc-241b57b946a3',N'E69','2026-01-13T00:00:00.000',N'Activo'),
('d3199556-dad9-a1c6-9d5f-a5d693e35f20','0120419b-dabe-3fcb-6d4c-8e8dc1b38317','ae83ddf8-2597-7418-d6ca-3e5f711918eb',N'E003','2026-11-26T00:00:00.000',N'Activo'),
('1d2311a0-4aa2-4329-8620-a6a523c95031','3fd65f0b-f9c2-4686-93e0-8cceccaede3a','43161a48-ce37-4a91-1d3f-0597959adafa',N'E42','2026-01-22T00:00:00.000',N'Activo'),
('bf939368-3eef-4041-88dd-a88a84f83591','186763aa-bc51-4363-bee5-48979d5d8276','c76abb24-b8fd-f111-957b-28cdc462cb4c',N'E109','2026-01-17T00:00:00.000',N'Activo'),
('adcd8088-ff8c-44a3-8858-ab4bd702d222','650f5c81-2a9e-47aa-9c93-e211a87d46ac','c66abb24-b8fd-f111-957b-28cdc462cb4c',N'E125','2026-01-15T00:00:00.000',N'Activo'),
('a88a52ac-59f5-4021-8f15-ab77e46d7a1c','aab8ef05-b716-46fd-bd13-6b47bce01265','c76abb24-b8fd-f111-957b-28cdc462cb4c',N'E112','2026-01-20T00:00:00.000',N'Activo'),
('ebc402ac-10a6-4989-9f39-abad2be683c5','ed997b5c-1ace-463a-8971-ac515b9a8346','43161a48-ce37-4a91-1d3f-0597959adafa',N'E28','2026-01-08T00:00:00.000',N'Activo'),
('4049963b-e25e-419b-9dd9-ac0f532f64c4','ea0c0628-17d5-4ba3-b7e0-ef3094330348','c76abb24-b8fd-f111-957b-28cdc462cb4c',N'E100','2026-01-08T00:00:00.000',N'Activo'),
('52f8e7c5-3242-43cf-ba10-ac3c2ab33f33','7dd9f2d6-9dac-48f0-a3c4-26a27bc86421','43161a48-ce37-4a91-1d3f-0597959adafa',N'E39','2026-01-19T00:00:00.000',N'Activo'),
('b0eaf055-f890-4d0c-9cca-acbb6d70bfcf','f058a7e7-22e8-48e3-9c9e-0a979233321e','c66abb24-b8fd-f111-957b-28cdc462cb4c',N'E129','2026-01-19T00:00:00.000',N'Activo'),
('80342c16-ff45-4a9b-91f2-b0bbcf82afcf','70bd003e-0f85-438c-9ada-fa0ba9b6a660','43161a48-ce37-4a91-1d3f-0597959adafa',N'E40','2026-01-20T00:00:00.000',N'Activo'),
('af2ae2a7-52b1-4c96-9471-b32c9daa480a','1b8fdb57-00d5-457b-b662-02f0b3a0752f','c76abb24-b8fd-f111-957b-28cdc462cb4c',N'E104','2026-01-12T00:00:00.000',N'Activo'),
('44c1e2ca-5dab-43e9-913e-b41a867c1337','13dec0b2-5c18-4afb-bf41-96bf53ffd5b8','c56abb24-b8fd-f111-957b-28cdc462cb4c',N'E81','2026-01-07T00:00:00.000',N'Activo'),
('c950d0e1-30dc-4f32-9407-b43a025c27be','28bfd258-4bfe-456a-87f3-e931c74c6ccb','c66abb24-b8fd-f111-957b-28cdc462cb4c',N'E130','2026-01-20T00:00:00.000',N'Activo'),
('5b1af946-a3e4-49e6-8c9b-b8acabdd093b','1206cd77-fcac-462e-bd41-feac282da61f','c56abb24-b8fd-f111-957b-28cdc462cb4c',N'E82','2026-01-08T00:00:00.000',N'Activo'),
('b9c8f408-ef98-74fa-cdd8-b8b173be2af5','510a4793-bccb-502e-376e-9d507435cbde','ae83ddf8-2597-7418-d6ca-3e5f711918eb',N'E001','2026-11-26T00:00:00.000',N'Activo'),
('1cdb9514-7f11-41e7-a106-bb79d92c6d1e','beae6bc5-a2de-46b9-bde4-47d460cef660','c46abb24-b8fd-f111-957b-28cdc462cb4c',N'E52','2026-01-14T00:00:00.000',N'Activo'),
('cc030b92-9c8b-4e29-93fc-bc495b06447e','82de618f-7fc0-4f5b-b56d-9ebcb39c8451','7831bd77-a904-3e98-56cc-241b57b946a3',N'E77','2026-01-21T00:00:00.000',N'Activo'),
('4ee4e233-f823-4da6-baf8-be04fab4e044','258a5ace-14c0-421e-ba61-e1efa8cb50d0','43161a48-ce37-4a91-1d3f-0597959adafa',N'E43','2026-01-23T00:00:00.000',N'Activo'),
('78da8455-79d6-4f7b-8d45-c0e0947e0fea','6249cc0d-fe01-4666-b343-3dcac0faf9bc','c56abb24-b8fd-f111-957b-28cdc462cb4c',N'E88','2026-01-14T00:00:00.000',N'Activo'),
('fde1bc01-2694-4f96-844f-c1f16d238b85','d4e6dab2-e2d0-4437-8226-156393f16524','7831bd77-a904-3e98-56cc-241b57b946a3',N'E73','2026-01-17T00:00:00.000',N'Activo'),
('c58347d2-3e81-4ba8-b0ae-c2061e938663','5992e249-5024-4390-a832-f76a54925697','c66abb24-b8fd-f111-957b-28cdc462cb4c',N'E122','2026-01-12T00:00:00.000',N'Activo'),
('90680a89-6c06-4459-b22d-c241a15c292d','ad05b30d-05b4-4d4e-9817-bc90990d79e8','43161a48-ce37-4a91-1d3f-0597959adafa',N'E36','2026-01-16T00:00:00.000',N'Activo'),
('0daebe7f-43ee-444b-8465-c78414dadf07','c7451c2d-58c4-42d4-9497-96f3d35b1d68','c56abb24-b8fd-f111-957b-28cdc462cb4c',N'E91','2026-01-17T00:00:00.000',N'Activo'),
('30335619-eb45-4e4d-8406-cb7506811ce0','e8f21d33-8c54-424c-be5f-0f33f253895a','c76abb24-b8fd-f111-957b-28cdc462cb4c',N'E111','2026-01-19T00:00:00.000',N'Activo'),
('6b103a01-8a9d-e27a-e729-cd71157c2a97','76e66d7e-16a1-85b2-d818-97919fc1e26d','ae83ddf8-2597-7418-d6ca-3e5f711918eb',N'E019','2026-11-26T00:00:00.000',N'Activo'),
('e1b20322-a39a-4fad-b0d7-ce086fa2a887','0f784dc6-17af-4166-9a0e-0578a7a8af57','c76abb24-b8fd-f111-957b-28cdc462cb4c',N'E114','2026-01-22T00:00:00.000',N'Activo'),
('9ba9a5fb-c3b8-b2f1-1e78-ce7857bec81c','23299621-58e7-fc05-19a5-24849dc6ef62','ae83ddf8-2597-7418-d6ca-3e5f711918eb',N'E010','2026-11-26T00:00:00.000',N'Activo'),
('cfaa697f-a1cc-e739-5ff3-d0b1adbfff3a','e951ec71-8573-05e6-d62a-4a07e8d480bb','ae83ddf8-2597-7418-d6ca-3e5f711918eb',N'E015','2026-11-26T00:00:00.000',N'Activo'),
('2e836eb2-04c4-f662-5b3e-d1e8ba5b6791','3e67d10f-dc74-331f-63af-93754d9eb563','ae83ddf8-2597-7418-d6ca-3e5f711918eb',N'E005','2026-11-26T00:00:00.000',N'Activo'),
('51040a8b-c8cf-f38c-4c50-d458b3084edc','9f074bd7-a0bd-301b-6c5b-ac96384a625c','ae83ddf8-2597-7418-d6ca-3e5f711918eb',N'E009','2026-11-26T00:00:00.000',N'Activo'),
('17b5401d-f890-4dae-92b6-d46ca38a4acf','c2602ce6-cc99-43d0-95c8-66d8e2ff49b5','c46abb24-b8fd-f111-957b-28cdc462cb4c',N'E44','2026-01-06T00:00:00.000',N'Activo'),
('42f9e2e2-b145-4be5-b5bd-d61d4f0f399c','14e78043-22fb-487d-aa08-6261b15b1eaf','c56abb24-b8fd-f111-957b-28cdc462cb4c',N'E85','2026-01-11T00:00:00.000',N'Activo'),
('6fba10b1-3bc8-480a-9a3e-d78c3927e1b3','4460c6bf-2279-4575-83e3-efd566362dc8','c76abb24-b8fd-f111-957b-28cdc462cb4c',N'E108','2026-01-16T00:00:00.000',N'Activo'),
('2f301a64-a908-40dc-a7c2-da9c0463262e','5c340213-83f7-40d2-b53e-2ef3694def34','43161a48-ce37-4a91-1d3f-0597959adafa',N'E38','2026-01-18T00:00:00.000',N'Activo'),
('8a06e765-4fce-400a-9aa2-dbef18dd8847','a80c9fb7-8fb2-4358-bb8a-1fe4a62f6ed2','c66abb24-b8fd-f111-957b-28cdc462cb4c',N'E118','2026-01-08T00:00:00.000',N'Activo'),
('034bd479-ab86-94ae-50a9-e0f8b4b94a09','f1001f9e-dd61-7fba-91a0-b44fc8041a81','ae83ddf8-2597-7418-d6ca-3e5f711918eb',N'E006','2026-11-26T00:00:00.000',N'Retirado'),
('33628ca9-9227-4acb-a362-e3fa644f0b03','12cdfe42-4f36-4cb4-b209-9d597e333683','c46abb24-b8fd-f111-957b-28cdc462cb4c',N'E60','2026-01-22T00:00:00.000',N'Activo'),
('8ca69f6c-45b9-42a5-a629-e674089a02d2','7ce966c8-0134-40ec-a9e9-22d1fc9117fc','c56abb24-b8fd-f111-957b-28cdc462cb4c',N'E93','2026-01-19T00:00:00.000',N'Activo'),
('d73bc08c-06db-4ce0-b374-e676fad402b0','c0fe07b7-8ae8-4338-8add-199db9852921','c46abb24-b8fd-f111-957b-28cdc462cb4c',N'E58','2026-01-20T00:00:00.000',N'Activo'),
('dbffeaf0-c489-4f40-b502-e6d2ec4b815d','0929df07-09f2-4fcc-8e29-83d649ae57e9','7831bd77-a904-3e98-56cc-241b57b946a3',N'E64','2026-01-08T00:00:00.000',N'Activo'),
('f32b447b-e34e-0b56-fccc-e70e86ae614c','6b7c4fa6-3fcd-2f69-e861-960f706fa67e','ae83ddf8-2597-7418-d6ca-3e5f711918eb',N'E012','2026-11-26T00:00:00.000',N'Activo'),
('e13e1e19-1b1b-40ae-a659-e89301793f97','2fee65c0-ea3d-4bdd-bf36-2a249d4d1a68','c66abb24-b8fd-f111-957b-28cdc462cb4c',N'E124','2026-01-14T00:00:00.000',N'Activo'),
('a43e08e6-42e1-457c-989d-eb3ade465e1e','4f999c68-3314-4095-9ec0-cb5553f7fe3a','c56abb24-b8fd-f111-957b-28cdc462cb4c',N'E94','2026-01-20T00:00:00.000',N'Activo'),
('7b5711cd-4ed5-4c6f-b328-ed0b29c22b41','71012307-af52-47c8-8910-b756a6385cee','c66abb24-b8fd-f111-957b-28cdc462cb4c',N'E123','2026-01-13T00:00:00.000',N'Activo'),
('2452516d-5d24-4d9d-8299-ed8b2ab6fe86','9bc996d3-0a30-4f00-a91c-517bd51371a4','43161a48-ce37-4a91-1d3f-0597959adafa',N'E41','2026-01-21T00:00:00.000',N'Activo'),
('d3922825-5461-4360-952c-edb5e2aaea11','db7991c0-dd4d-4e70-96cf-817609e65464','43161a48-ce37-4a91-1d3f-0597959adafa',N'E32','2026-01-12T00:00:00.000',N'Activo'),
('0dc7865a-b3cb-4915-b952-edff4cae9e24','4f98e73e-209a-47b7-aca7-b6017549ef4d','c46abb24-b8fd-f111-957b-28cdc462cb4c',N'E48','2026-01-10T00:00:00.000',N'Activo'),
('74b39207-e54a-4645-a7db-f2f05b43155f','35ae3414-dfec-4007-b838-e1757680e697','c56abb24-b8fd-f111-957b-28cdc462cb4c',N'E96','2026-01-22T00:00:00.000',N'Activo'),
('f9e5c16b-bf0c-4381-a7a9-f6ed61cb031f','ed987f55-f27f-4181-9995-4274c4f14afc','c76abb24-b8fd-f111-957b-28cdc462cb4c',N'E105','2026-01-13T00:00:00.000',N'Activo'),
('c3f83ac4-3d04-46de-bc5d-fa8d8b7208b6','db212678-d9a0-479f-a950-4260aba7d9eb','7831bd77-a904-3e98-56cc-241b57b946a3',N'E67','2026-01-11T00:00:00.000',N'Activo'),
('4b6641c5-8aff-0667-f4e3-fabb17f172d9','84c6925e-f4e7-4fc5-b55f-bb5d0dc8bcae','ae83ddf8-2597-7418-d6ca-3e5f711918eb',N'E002','2026-11-26T00:00:00.000',N'Activo'),
('163831bc-4511-48c9-be10-fd1a2e8b3c0b','d1b65a87-0d77-4736-b965-84b0fdb0eb24','380599d9-6d89-4370-8026-7f991d6014f1',N'OLD-163831BC451148C9','2026-01-01T00:00:00.000',N'Retirado'),
('f7ed8694-ab64-42d0-b881-ff33d9b0ac36','0f623e15-2ee2-4f19-8ae4-ad3d1153c3e9','c56abb24-b8fd-f111-957b-28cdc462cb4c',N'E89','2026-01-15T00:00:00.000',N'Activo')
;
INSERT INTO [aca].[ModulosFormativos] ([Id],[ProgramaId],[Codigo],[Nombre],[Orden],[EstaActivo]) VALUES
('c86abb24-b8fd-f111-957b-28cdc462cb4c','43161a48-ce37-4a91-1d3f-0597959adafa',N'MOD-01',N'Tramitación y coordinación de actividades en la empresa',1,1),
('c96abb24-b8fd-f111-957b-28cdc462cb4c','43161a48-ce37-4a91-1d3f-0597959adafa',N'MOD-02',N'Supervisión y ejecución de actividades en la empresa',2,1),
('ca6abb24-b8fd-f111-957b-28cdc462cb4c','43161a48-ce37-4a91-1d3f-0597959adafa',N'MOD-03',N'Gestión y ejecución de planes',3,1),
('cb6abb24-b8fd-f111-957b-28cdc462cb4c','7831bd77-a904-3e98-56cc-241b57b946a3',N'MOD-01',N'Procesos Contables Básicos',1,1),
('cc6abb24-b8fd-f111-957b-28cdc462cb4c','7831bd77-a904-3e98-56cc-241b57b946a3',N'MOD-02',N'Supervisión del Proceso Contable Sectorial',2,1),
('cd6abb24-b8fd-f111-957b-28cdc462cb4c','7831bd77-a904-3e98-56cc-241b57b946a3',N'MOD-03',N'Análisis Financiero',3,1),
('ce6abb24-b8fd-f111-957b-28cdc462cb4c','ae83ddf8-2597-7418-d6ca-3e5f711918eb',N'MOD-01',N'Diseño de Sistemas de Información',1,1),
('cf6abb24-b8fd-f111-957b-28cdc462cb4c','ae83ddf8-2597-7418-d6ca-3e5f711918eb',N'MOD-02',N'Desarrollo de Software',2,1),
('d06abb24-b8fd-f111-957b-28cdc462cb4c','ae83ddf8-2597-7418-d6ca-3e5f711918eb',N'MOD-03',N'Gestión de Infraestructura TI',3,1),
('d16abb24-b8fd-f111-957b-28cdc462cb4c','c46abb24-b8fd-f111-957b-28cdc462cb4c',N'MOD-01',N'Administración de Actividades y Gestión Documentaria',1,1),
('d26abb24-b8fd-f111-957b-28cdc462cb4c','c46abb24-b8fd-f111-957b-28cdc462cb4c',N'MOD-02',N'Organización de Actividades Administrativas',2,1),
('d36abb24-b8fd-f111-957b-28cdc462cb4c','c46abb24-b8fd-f111-957b-28cdc462cb4c',N'MOD-03',N'Control de Actividades y Asistencia Gerencial',3,1),
('d46abb24-b8fd-f111-957b-28cdc462cb4c','c56abb24-b8fd-f111-957b-28cdc462cb4c',N'MOD-01',N'Instalación y Mantenimiento de Sistemas Eléctricos, Comunicaciones y Equipos Electrónicos',1,1),
('d56abb24-b8fd-f111-957b-28cdc462cb4c','c56abb24-b8fd-f111-957b-28cdc462cb4c',N'MOD-02',N'Instalación y Mantenimiento de Máquinas Eléctricas y Equipos para Suministro de Energía de Baja y Media Tensión',2,1),
('d66abb24-b8fd-f111-957b-28cdc462cb4c','c56abb24-b8fd-f111-957b-28cdc462cb4c',N'MOD-03',N'Gestión de Sistemas de Control y Automatización Industrial',3,1),
('d76abb24-b8fd-f111-957b-28cdc462cb4c','c66abb24-b8fd-f111-957b-28cdc462cb4c',N'MOD-01',N'Mantenimiento de los Sistemas de Suspensión, Dirección y Frenos con Control Electrónico Automotriz',1,1),
('d86abb24-b8fd-f111-957b-28cdc462cb4c','c66abb24-b8fd-f111-957b-28cdc462cb4c',N'MOD-02',N'Mantenimiento de los Sistemas Eléctricos y Electrónicos Automotrices',2,1),
('d96abb24-b8fd-f111-957b-28cdc462cb4c','c66abb24-b8fd-f111-957b-28cdc462cb4c',N'MOD-03',N'Mantenimiento del Sistema de Transmisión de Velocidad y Fuerza Automotriz',3,1),
('da6abb24-b8fd-f111-957b-28cdc462cb4c','c66abb24-b8fd-f111-957b-28cdc462cb4c',N'MOD-04',N'Mantenimiento del Motor de Combustión Interna con Control Electrónico',4,1),
('db6abb24-b8fd-f111-957b-28cdc462cb4c','c76abb24-b8fd-f111-957b-28cdc462cb4c',N'MOD-01',N'Diseño Mecánico',1,1),
('dc6abb24-b8fd-f111-957b-28cdc462cb4c','c76abb24-b8fd-f111-957b-28cdc462cb4c',N'MOD-02',N'Mecanizado con Máquinas Herramientas',2,1),
('dd6abb24-b8fd-f111-957b-28cdc462cb4c','c76abb24-b8fd-f111-957b-28cdc462cb4c',N'MOD-03',N'Procesos Industriales de Soldadura',3,1),
('de6abb24-b8fd-f111-957b-28cdc462cb4c','c76abb24-b8fd-f111-957b-28cdc462cb4c',N'MOD-04',N'Matricería y Fundición',4,1),
('df6abb24-b8fd-f111-957b-28cdc462cb4c','c76abb24-b8fd-f111-957b-28cdc462cb4c',N'MOD-05',N'Automatización y Mantenimiento Industrial',5,1),
('ffa39c09-c79f-4600-8899-b2a9ef6cc57d','380599d9-6d89-4370-8026-7f991d6014f1',N'MOD-001',N'Módulo Principal',1,0)
;
INSERT INTO [aca].[UnidadesDidacticas] ([Id],[ModuloFormativoId],[Codigo],[Nombre],[Ciclo],[Creditos],[HorasTotales],[EstaActiva]) VALUES
('a0010001-0000-0000-0000-000000000001','ce6abb24-b8fd-f111-957b-28cdc462cb4c',N'DSI-101',N'Algoritmos y Estructuras de Datos',1,3,80,1),
('a1010001-0000-0000-0000-000000000001','c86abb24-b8fd-f111-957b-28cdc462cb4c',N'ADM-101',N'Planeamiento Empresarial',1,5,90,1),
('a2010001-0000-0000-0000-000000000001','d16abb24-b8fd-f111-957b-28cdc462cb4c',N'ASA-101',N'Técnicas de Digitación',1,5,90,1),
('a3010001-0000-0000-0000-000000000001','cb6abb24-b8fd-f111-957b-28cdc462cb4c',N'CON-101',N'Contabilidad General',1,4,80,1),
('a5010001-0000-0000-0000-000000000001','d46abb24-b8fd-f111-957b-28cdc462cb4c',N'EI-101',N'Instalaciones Eléctricas en Edificaciones',1,3,64,1),
('a6010001-0000-0000-0000-000000000001','db6abb24-b8fd-f111-957b-28cdc462cb4c',N'MPI-101',N'Dibujo Mecánico',1,4,80,1),
('a7010001-0000-0000-0000-000000000001','d76abb24-b8fd-f111-957b-28cdc462cb4c',N'MAU-101',N'Fluidos y Lubricantes Automotrices',1,3,64,1),
('a1040001-0000-0000-0000-000000000001','c96abb24-b8fd-f111-957b-28cdc462cb4c',N'ADM-401',N'Procedimientos de Contratación Pública',4,3,64,1),
('a2040001-0000-0000-0000-000000000001','d26abb24-b8fd-f111-957b-28cdc462cb4c',N'ASA-401',N'Procedimientos Contables y Financieros',4,3,64,1),
('a3040001-0000-0000-0000-000000000001','cc6abb24-b8fd-f111-957b-28cdc462cb4c',N'CON-401',N'Contabilidad Financiera',4,3,64,1),
('a4040001-0000-0000-0000-000000000001','cf6abb24-b8fd-f111-957b-28cdc462cb4c',N'DSI-401',N'Gestión y Administración Web',4,3,64,1),
('a5040001-0000-0000-0000-000000000001','d56abb24-b8fd-f111-957b-28cdc462cb4c',N'EI-401',N'Controlador Lógico Programable',4,4,80,1),
('a1050001-0000-0000-0000-000000000001','ca6abb24-b8fd-f111-957b-28cdc462cb4c',N'ADM-501',N'Comercio Internacional',5,3,64,1),
('a2050001-0000-0000-0000-000000000001','d36abb24-b8fd-f111-957b-28cdc462cb4c',N'ASA-501',N'Protocolo y Planificación de Eventos',5,5,90,1),
('a3050001-0000-0000-0000-000000000001','cd6abb24-b8fd-f111-957b-28cdc462cb4c',N'CON-501',N'Formulación de Estados Financieros',5,4,80,1),
('a4050001-0000-0000-0000-000000000001','d06abb24-b8fd-f111-957b-28cdc462cb4c',N'DSI-501',N'Gestión de Entornos Virtuales',5,3,80,1),
('a5050001-0000-0000-0000-000000000001','d66abb24-b8fd-f111-957b-28cdc462cb4c',N'EI-501',N'Control de Procesos Industriales',5,4,80,1),
('a7050001-0000-0000-0000-000000000001','d96abb24-b8fd-f111-957b-28cdc462cb4c',N'MAU-501',N'Mantenimiento Mecánico de Motores Otto',5,4,80,1),
('a1060001-0000-0000-0000-000000000001','ca6abb24-b8fd-f111-957b-28cdc462cb4c',N'ADM-601',N'Control de Calidad en Procesos Administrativos',6,5,90,1),
('a2060001-0000-0000-0000-000000000001','d36abb24-b8fd-f111-957b-28cdc462cb4c',N'ASA-601',N'Control de Eventos',6,5,90,1),
('a3060001-0000-0000-0000-000000000001','cd6abb24-b8fd-f111-957b-28cdc462cb4c',N'CON-601',N'Cálculo Financiero',6,2,48,1),
('a4060001-0000-0000-0000-000000000001','d06abb24-b8fd-f111-957b-28cdc462cb4c',N'DSI-601',N'Administración de Servidores',6,3,64,1),
('a5060001-0000-0000-0000-000000000001','d66abb24-b8fd-f111-957b-28cdc462cb4c',N'EI-601',N'Proyectos de Automatización Industrial',6,3,64,1),
('a6060001-0000-0000-0000-000000000001','dd6abb24-b8fd-f111-957b-28cdc462cb4c',N'MPI-601',N'Matricería',6,4,80,1),
('a7060001-0000-0000-0000-000000000001','da6abb24-b8fd-f111-957b-28cdc462cb4c',N'MAU-601',N'Mantenimiento Mecánico de Motores Diesel',6,4,80,1),
('a6040003-0000-0000-0000-000000000001','dc6abb24-b8fd-f111-957b-28cdc462cb4c',N'MPI-401',N'Torno de Control Numérico Computarizado',4,4,80,1),
('a7040003-0000-0000-0000-000000000001','d86abb24-b8fd-f111-957b-28cdc462cb4c',N'MAU-401',N'Sistemas de Transmisión Automática',4,3,64,1),
('a6050003-0000-0000-0000-000000000001','dd6abb24-b8fd-f111-957b-28cdc462cb4c',N'MPI-501',N'Soldadura de Estructuras Metálicas',5,4,80,1),
('a0010001-0000-0000-0000-000000000002','ce6abb24-b8fd-f111-957b-28cdc462cb4c',N'DSI-102',N'Análisis y Requerimientos del Software',1,3,80,1),
('a1010001-0000-0000-0000-000000000002','c86abb24-b8fd-f111-957b-28cdc462cb4c',N'ADM-102',N'Tendencias Empresariales y de Mercados',1,3,64,1),
('a2010001-0000-0000-0000-000000000002','d16abb24-b8fd-f111-957b-28cdc462cb4c',N'ASA-102',N'Fundamentos de Administración',1,5,90,1),
('a3010001-0000-0000-0000-000000000002','cb6abb24-b8fd-f111-957b-28cdc462cb4c',N'CON-102',N'Dinámica del Plan Contable',1,4,80,1),
('a5010001-0000-0000-0000-000000000002','d46abb24-b8fd-f111-957b-28cdc462cb4c',N'EI-102',N'Fundamentos de Electricidad',1,4,80,1),
('a6010001-0000-0000-0000-000000000002','db6abb24-b8fd-f111-957b-28cdc462cb4c',N'MPI-102',N'Mecánica de Ajuste y Taller',1,4,80,1),
('a7010001-0000-0000-0000-000000000002','d76abb24-b8fd-f111-957b-28cdc462cb4c',N'MAU-102',N'Mantenimiento de Sistema de Suspensión Automotriz',1,3,64,1),
('a1040001-0000-0000-0000-000000000002','c96abb24-b8fd-f111-957b-28cdc462cb4c',N'ADM-402',N'Marketing Integrado',4,5,90,1),
('a2040001-0000-0000-0000-000000000002','d26abb24-b8fd-f111-957b-28cdc462cb4c',N'ASA-402',N'Administración del Talento Humano',4,2,48,1),
('a3040001-0000-0000-0000-000000000002','cc6abb24-b8fd-f111-957b-28cdc462cb4c',N'CON-402',N'Contabilidad de Sociedades',4,4,80,1),
('a4040001-0000-0000-0000-000000000002','cf6abb24-b8fd-f111-957b-28cdc462cb4c',N'DSI-402',N'Pruebas Unitarias y Análisis de Datos',4,3,80,1),
('a5040001-0000-0000-0000-000000000002','d56abb24-b8fd-f111-957b-28cdc462cb4c',N'EI-402',N'Control Electrónico de Motores',4,3,64,1),
('a6040001-0000-0000-0000-000000000002','dc6abb24-b8fd-f111-957b-28cdc462cb4c',N'MPI-402',N'Diseño Mecánico con Inventor',4,3,64,1),
('a1050001-0000-0000-0000-000000000002','ca6abb24-b8fd-f111-957b-28cdc462cb4c',N'ADM-502',N'Habilidades Directivas',5,3,64,1),
('a2050001-0000-0000-0000-000000000002','d36abb24-b8fd-f111-957b-28cdc462cb4c',N'ASA-502',N'Comunicación Comercial',5,3,64,1),
('a3050001-0000-0000-0000-000000000002','cd6abb24-b8fd-f111-957b-28cdc462cb4c',N'CON-502',N'Contabilidad de Entidades Financieras',5,3,64,1),
('a4050001-0000-0000-0000-000000000002','d06abb24-b8fd-f111-957b-28cdc462cb4c',N'DSI-502',N'Desarrollo de Aplicaciones Móviles',5,3,80,1),
('a5050001-0000-0000-0000-000000000002','d66abb24-b8fd-f111-957b-28cdc462cb4c',N'EI-502',N'Sistemas de Mando Neumático-Hidráulico',5,4,80,1),
('a6050001-0000-0000-0000-000000000002','dd6abb24-b8fd-f111-957b-28cdc462cb4c',N'MPI-502',N'Soldadura SMAW Aplicada a Estructuras',5,3,64,1),
('a7050001-0000-0000-0000-000000000002','d96abb24-b8fd-f111-957b-28cdc462cb4c',N'MAU-502',N'Sistema de Inyección de Motores Otto',5,3,64,1),
('a1060001-0000-0000-0000-000000000002','ca6abb24-b8fd-f111-957b-28cdc462cb4c',N'ADM-602',N'Auditoría Administrativa',6,4,80,1),
('a2060001-0000-0000-0000-000000000002','d36abb24-b8fd-f111-957b-28cdc462cb4c',N'ASA-602',N'Recursos Informáticos Empresariales',6,4,80,1),
('a3060001-0000-0000-0000-000000000002','cd6abb24-b8fd-f111-957b-28cdc462cb4c',N'CON-602',N'Auditoría Financiera',6,3,64,1),
('a4060001-0000-0000-0000-000000000002','d06abb24-b8fd-f111-957b-28cdc462cb4c',N'DSI-602',N'Herramientas de Auditoría Informática',6,3,80,1),
('a5060001-0000-0000-0000-000000000002','d66abb24-b8fd-f111-957b-28cdc462cb4c',N'EI-602',N'Sistemas de Control Industrial',6,4,80,1),
('a6060001-0000-0000-0000-000000000002','dd6abb24-b8fd-f111-957b-28cdc462cb4c',N'MPI-602',N'Fabricación de Moldes',6,4,80,1),
('a7060001-0000-0000-0000-000000000002','da6abb24-b8fd-f111-957b-28cdc462cb4c',N'MAU-602',N'Sistema de Inyección de Motores Diesel',6,2,48,1),
('a1030002-0000-0000-0000-000000000002','ca6abb24-b8fd-f111-957b-28cdc462cb4c',N'ADM-302',N'Tesorería y Flujo de Caja',3,3,64,1),
('a2030002-0000-0000-0000-000000000002','d36abb24-b8fd-f111-957b-28cdc462cb4c',N'ASA-302',N'Organización y Administración de Oficina',3,3,64,1),
('a3030002-0000-0000-0000-000000000002','cd6abb24-b8fd-f111-957b-28cdc462cb4c',N'CON-302',N'Contabilidad Gubernamental',3,4,80,1),
('a5030002-0000-0000-0000-000000000002','d66abb24-b8fd-f111-957b-28cdc462cb4c',N'EI-302',N'Electrónica de Potencia',3,3,64,1),
('a6030002-0000-0000-0000-000000000002','dd6abb24-b8fd-f111-957b-28cdc462cb4c',N'MPI-302',N'Soldadura MIG-MAG y TIG',3,3,64,1),
('a7030002-0000-0000-0000-000000000002','d96abb24-b8fd-f111-957b-28cdc462cb4c',N'MAU-302',N'Instrumentos y Equipos de Diagnóstico',3,3,64,1),
('a7040003-0000-0000-0000-000000000002','d86abb24-b8fd-f111-957b-28cdc462cb4c',N'MAU-402',N'Sistemas de Transmisión Auxiliar',4,2,48,1),
('a0010001-0000-0000-0000-000000000003','ce6abb24-b8fd-f111-957b-28cdc462cb4c',N'DSI-103',N'Base de Datos',1,3,64,1),
('a1010001-0000-0000-0000-000000000003','c86abb24-b8fd-f111-957b-28cdc462cb4c',N'ADM-103',N'Redacción Administrativa',1,3,64,1),
('a2010001-0000-0000-0000-000000000003','d16abb24-b8fd-f111-957b-28cdc462cb4c',N'ASA-103',N'Trámite Documentario',1,4,80,1),
('a3010001-0000-0000-0000-000000000003','cb6abb24-b8fd-f111-957b-28cdc462cb4c',N'CON-103',N'Documentación Comercial y Contable',1,3,64,1),
('a5010001-0000-0000-0000-000000000003','d46abb24-b8fd-f111-957b-28cdc462cb4c',N'EI-103',N'Circuitos y Dispositivos Electrónicos',1,4,80,1),
('a6010001-0000-0000-0000-000000000003','db6abb24-b8fd-f111-957b-28cdc462cb4c',N'MPI-103',N'Forja y Tratamientos Térmicos',1,3,64,1),
('a7010001-0000-0000-0000-000000000003','d76abb24-b8fd-f111-957b-28cdc462cb4c',N'MAU-103',N'Mecánica de Ajuste y Metrología',1,3,64,1),
('a1040001-0000-0000-0000-000000000003','c96abb24-b8fd-f111-957b-28cdc462cb4c',N'ADM-403',N'Ventas y Comercio Electrónico',4,3,64,1),
('a2040001-0000-0000-0000-000000000003','d26abb24-b8fd-f111-957b-28cdc462cb4c',N'ASA-403',N'Procesos de Logística',4,3,64,1),
('a3040001-0000-0000-0000-000000000003','cc6abb24-b8fd-f111-957b-28cdc462cb4c',N'CON-403',N'Contabilidad Gubernamental Aplicada',4,4,80,1),
('a4040001-0000-0000-0000-000000000003','cf6abb24-b8fd-f111-957b-28cdc462cb4c',N'DSI-403',N'Marketing Digital',4,3,80,1),
('a5040001-0000-0000-0000-000000000003','d56abb24-b8fd-f111-957b-28cdc462cb4c',N'EI-403',N'Sensores y Actuadores',4,3,64,1),
('a6040001-0000-0000-0000-000000000003','dc6abb24-b8fd-f111-957b-28cdc462cb4c',N'MPI-403',N'Técnicas de Fabricación',4,3,64,1),
('a7040001-0000-0000-0000-000000000003','d86abb24-b8fd-f111-957b-28cdc462cb4c',N'MAU-403',N'Sistema Diferencial',4,3,64,1),
('a1050001-0000-0000-0000-000000000003','ca6abb24-b8fd-f111-957b-28cdc462cb4c',N'ADM-503',N'Selección y Desarrollo de RR.HH.',5,4,80,1),
('a2050001-0000-0000-0000-000000000003','d36abb24-b8fd-f111-957b-28cdc462cb4c',N'ASA-503',N'Marketing Empresarial',5,3,64,1),
('a3050001-0000-0000-0000-000000000003','cd6abb24-b8fd-f111-957b-28cdc462cb4c',N'CON-503',N'Procesos de Auditoría',5,3,64,1),
('a4050001-0000-0000-0000-000000000003','d06abb24-b8fd-f111-957b-28cdc462cb4c',N'DSI-503',N'Seguridad Informática',5,3,80,1),
('a5050001-0000-0000-0000-000000000003','d66abb24-b8fd-f111-957b-28cdc462cb4c',N'EI-503',N'Redes Industriales',5,3,64,1),
('a6050001-0000-0000-0000-000000000003','dd6abb24-b8fd-f111-957b-28cdc462cb4c',N'MPI-503',N'Fabricación de Utillajes',5,3,64,1),
('a7050001-0000-0000-0000-000000000003','d96abb24-b8fd-f111-957b-28cdc462cb4c',N'MAU-503',N'Mantenimiento de Sistemas Microelectrónicos',5,3,64,1),
('a1060001-0000-0000-0000-000000000003','ca6abb24-b8fd-f111-957b-28cdc462cb4c',N'ADM-603',N'Liderazgo del Cambio y Transformación Cultural',6,4,80,1),
('a2060001-0000-0000-0000-000000000003','d36abb24-b8fd-f111-957b-28cdc462cb4c',N'ASA-603',N'Documentos de Alta Dirección',6,5,90,1),
('a3060001-0000-0000-0000-000000000003','cd6abb24-b8fd-f111-957b-28cdc462cb4c',N'CON-603',N'Análisis e Interpretación de Estados Financieros',6,3,64,1),
('a4060001-0000-0000-0000-000000000003','d06abb24-b8fd-f111-957b-28cdc462cb4c',N'DSI-603',N'Gestión de Servicios TI',6,3,80,1),
('a5060001-0000-0000-0000-000000000003','d66abb24-b8fd-f111-957b-28cdc462cb4c',N'EI-603',N'Cableado Estructurado',6,3,64,1),
('a6060001-0000-0000-0000-000000000003','dd6abb24-b8fd-f111-957b-28cdc462cb4c',N'MPI-603',N'Mantenimiento Industrial',6,3,64,1),
('a7060001-0000-0000-0000-000000000003','da6abb24-b8fd-f111-957b-28cdc462cb4c',N'MAU-603',N'Afinamiento Electrónico de Motores de Combustión Interna',6,3,64,1),
('a1030002-0000-0000-0000-000000000003','ca6abb24-b8fd-f111-957b-28cdc462cb4c',N'ADM-303',N'Almacenes e Inventario',3,4,80,1),
('a2030002-0000-0000-0000-000000000003','d36abb24-b8fd-f111-957b-28cdc462cb4c',N'ASA-303',N'Documentación Mercantil',3,3,64,1),
('a3030002-0000-0000-0000-000000000003','cd6abb24-b8fd-f111-957b-28cdc462cb4c',N'CON-303',N'Técnica Presupuestal',3,3,64,1),
('a5030002-0000-0000-0000-000000000003','d66abb24-b8fd-f111-957b-28cdc462cb4c',N'EI-303',N'Diseño Electrónico',3,3,64,1),
('a6030002-0000-0000-0000-000000000003','dd6abb24-b8fd-f111-957b-28cdc462cb4c',N'MPI-303',N'Procesos de Corte Térmico',3,3,64,1),
('a7030002-0000-0000-0000-000000000003','d96abb24-b8fd-f111-957b-28cdc462cb4c',N'MAU-303',N'Sistema de Encendido Electrónico',3,3,64,1),
('a0010001-0000-0000-0000-000000000004','ce6abb24-b8fd-f111-957b-28cdc462cb4c',N'DSI-104',N'Arquitectura de Computadoras',1,3,80,1),
('a1010001-0000-0000-0000-000000000004','c86abb24-b8fd-f111-957b-28cdc462cb4c',N'ADM-104',N'Matemática para los Negocios',1,4,80,1),
('a2010001-0000-0000-0000-000000000004','d16abb24-b8fd-f111-957b-28cdc462cb4c',N'ASA-104',N'Comunicación e Imagen Profesional',1,4,80,1),
('a3010001-0000-0000-0000-000000000004','cb6abb24-b8fd-f111-957b-28cdc462cb4c',N'CON-104',N'Legislación Comercial',1,3,64,1),
('a5010001-0000-0000-0000-000000000004','d46abb24-b8fd-f111-957b-28cdc462cb4c',N'EI-104',N'Instalación y Mantenimiento de Máquinas Eléctricas',1,3,64,1),
('a6010001-0000-0000-0000-000000000004','db6abb24-b8fd-f111-957b-28cdc462cb4c',N'MPI-104',N'Seguridad Ocupacional e Higiene Industrial',1,3,64,1),
('a7010001-0000-0000-0000-000000000004','d76abb24-b8fd-f111-957b-28cdc462cb4c',N'MAU-104',N'Fundamentos de Electricidad, Electrónica y Mediciones',1,2,48,1),
('a1040001-0000-0000-0000-000000000004','c96abb24-b8fd-f111-957b-28cdc462cb4c',N'ADM-404',N'Comportamiento Organizacional',4,3,64,1),
('a2040001-0000-0000-0000-000000000004','d26abb24-b8fd-f111-957b-28cdc462cb4c',N'ASA-404',N'Comunicación e Interpretación de Documentación en Inglés',4,4,80,1),
('a3040001-0000-0000-0000-000000000004','cc6abb24-b8fd-f111-957b-28cdc462cb4c',N'CON-404',N'Fundamentos de Auditoría Financiera',4,3,64,1),
('a4040001-0000-0000-0000-000000000004','cf6abb24-b8fd-f111-957b-28cdc462cb4c',N'DSI-404',N'Internet de las Cosas',4,3,80,1),
('a5040001-0000-0000-0000-000000000004','d56abb24-b8fd-f111-957b-28cdc462cb4c',N'EI-404',N'Introducción a la Robótica',4,3,64,1),
('a6040001-0000-0000-0000-000000000004','dc6abb24-b8fd-f111-957b-28cdc462cb4c',N'MPI-404',N'Procesos de Manufactura Mecanizada',4,3,64,1),
('a7040001-0000-0000-0000-000000000004','d86abb24-b8fd-f111-957b-28cdc462cb4c',N'MAU-404',N'Soldadura Aplicada a Mecanismos Automotrices',4,3,64,1),
('a1050001-0000-0000-0000-000000000004','ca6abb24-b8fd-f111-957b-28cdc462cb4c',N'ADM-504',N'Sistemas de la Administración Pública',5,5,90,1),
('a2050001-0000-0000-0000-000000000004','d36abb24-b8fd-f111-957b-28cdc462cb4c',N'ASA-504',N'Estrategias de Planeamiento Estratégico',5,4,80,1),
('a3050001-0000-0000-0000-000000000004','cd6abb24-b8fd-f111-957b-28cdc462cb4c',N'CON-504',N'Finanzas Privadas',5,3,64,1),
('a4050001-0000-0000-0000-000000000004','d06abb24-b8fd-f111-957b-28cdc462cb4c',N'DSI-504',N'Inteligencia de Negocios',5,3,64,1),
('a5050001-0000-0000-0000-000000000004','d66abb24-b8fd-f111-957b-28cdc462cb4c',N'EI-504',N'Aplicaciones con Controlador Lógico Programable',5,4,80,1),
('a6050001-0000-0000-0000-000000000004','dd6abb24-b8fd-f111-957b-28cdc462cb4c',N'MPI-504',N'Centro de Mecanizado',5,4,80,1),
('a7050001-0000-0000-0000-000000000004','d96abb24-b8fd-f111-957b-28cdc462cb4c',N'MAU-504',N'Redes y Sistemas Electrónicos Automotrices',5,3,64,1),
('a1060001-0000-0000-0000-000000000004','ca6abb24-b8fd-f111-957b-28cdc462cb4c',N'ADM-604',N'Desarrollo de Proyectos de Negocios Innovadores',6,2,48,1),
('a2060001-0000-0000-0000-000000000004','d36abb24-b8fd-f111-957b-28cdc462cb4c',N'ASA-604',N'Idioma Aplicativo Laboral',6,4,80,1),
('a3060001-0000-0000-0000-000000000004','cd6abb24-b8fd-f111-957b-28cdc462cb4c',N'CON-604',N'Contabilidad Sectorial',6,3,64,1),
('a4060001-0000-0000-0000-000000000004','d06abb24-b8fd-f111-957b-28cdc462cb4c',N'DSI-604',N'Gestión de la Calidad del Software',6,3,80,1),
('a5060001-0000-0000-0000-000000000004','d66abb24-b8fd-f111-957b-28cdc462cb4c',N'EI-604',N'Control Automático Industrial',6,4,80,1),
('a6060001-0000-0000-0000-000000000004','dd6abb24-b8fd-f111-957b-28cdc462cb4c',N'MPI-604',N'Automatización y Control Industrial',6,3,64,1),
('a7060001-0000-0000-0000-000000000004','da6abb24-b8fd-f111-957b-28cdc462cb4c',N'MAU-604',N'Sistema de Automotores Electrónicos e Híbridos',6,2,48,1),
('a1030002-0000-0000-0000-000000000004','ca6abb24-b8fd-f111-957b-28cdc462cb4c',N'ADM-304',N'Inglés para la Comunicación Oral',3,2,48,1),
('a2030002-0000-0000-0000-000000000004','d36abb24-b8fd-f111-957b-28cdc462cb4c',N'ASA-304',N'Herramientas Digitales Administrativas',3,3,64,1),
('a3030002-0000-0000-0000-000000000004','cd6abb24-b8fd-f111-957b-28cdc462cb4c',N'CON-304',N'Aplicativos Informáticos Contables',3,4,80,1),
('a5030002-0000-0000-0000-000000000004','d66abb24-b8fd-f111-957b-28cdc462cb4c',N'EI-304',N'Sistemas Embebidos',3,3,64,1),
('a6030002-0000-0000-0000-000000000004','dd6abb24-b8fd-f111-957b-28cdc462cb4c',N'MPI-304',N'Soldaduras con Gas y Semiautomáticas',3,4,80,1),
('a7030002-0000-0000-0000-000000000004','d96abb24-b8fd-f111-957b-28cdc462cb4c',N'MAU-304',N'Protección y Cuidado del Medio Ambiente',3,2,48,1),
('a0010001-0000-0000-0000-000000000005','cf6abb24-b8fd-f111-957b-28cdc462cb4c',N'DSI-201',N'Diseño de Sistemas',2,3,80,1),
('a1010001-0000-0000-0000-000000000005','c96abb24-b8fd-f111-957b-28cdc462cb4c',N'ADM-201',N'Diseño Organizacional',2,5,90,1),
('a2010001-0000-0000-0000-000000000005','d26abb24-b8fd-f111-957b-28cdc462cb4c',N'ASA-201',N'Administración de Archivos',2,4,80,1),
('a3010001-0000-0000-0000-000000000005','cc6abb24-b8fd-f111-957b-28cdc462cb4c',N'CON-201',N'Contabilidad y Tributos',2,4,80,1),
('a5010001-0000-0000-0000-000000000005','d56abb24-b8fd-f111-957b-28cdc462cb4c',N'EI-201',N'Electrónica Analógica',2,3,64,1),
('a6010001-0000-0000-0000-000000000005','dc6abb24-b8fd-f111-957b-28cdc462cb4c',N'MPI-201',N'Metrología Aplicada a la Mecánica Industrial',2,4,80,1),
('a7010001-0000-0000-0000-000000000005','d86abb24-b8fd-f111-957b-28cdc462cb4c',N'MAU-201',N'Sistema de Carga y Arranque',2,4,80,1),
('a0010001-0000-0000-0000-000000000006','cf6abb24-b8fd-f111-957b-28cdc462cb4c',N'DSI-202',N'Programación Web',2,3,80,1),
('a1010001-0000-0000-0000-000000000006','c96abb24-b8fd-f111-957b-28cdc462cb4c',N'ADM-202',N'Sistema de Compensación y Seguridad Laboral',2,4,80,1),
('a2010001-0000-0000-0000-000000000006','d26abb24-b8fd-f111-957b-28cdc462cb4c',N'ASA-202',N'Legislación Laboral y Tributaria',2,3,64,1),
('a3010001-0000-0000-0000-000000000006','cc6abb24-b8fd-f111-957b-28cdc462cb4c',N'CON-202',N'Legislación Tributaria',2,3,64,1),
('a5010001-0000-0000-0000-000000000006','d56abb24-b8fd-f111-957b-28cdc462cb4c',N'EI-202',N'Instalaciones Eléctricas Industriales',2,3,64,1),
('a6010001-0000-0000-0000-000000000006','dc6abb24-b8fd-f111-957b-28cdc462cb4c',N'MPI-202',N'Máquinas Herramientas Convencionales',2,4,80,1),
('a7010001-0000-0000-0000-000000000006','d86abb24-b8fd-f111-957b-28cdc462cb4c',N'MAU-202',N'Sistema de Luces Automotrices',2,3,64,1),
('a0010001-0000-0000-0000-000000000007','cf6abb24-b8fd-f111-957b-28cdc462cb4c',N'DSI-203',N'Modelamiento de Base de Datos',2,3,80,1),
('a1010001-0000-0000-0000-000000000007','c96abb24-b8fd-f111-957b-28cdc462cb4c',N'ADM-203',N'Investigación de Mercados de Consumo',2,5,90,1),
('a2010001-0000-0000-0000-000000000007','d26abb24-b8fd-f111-957b-28cdc462cb4c',N'ASA-203',N'Técnicas de Redacción',2,5,90,1),
('a3010001-0000-0000-0000-000000000007','cc6abb24-b8fd-f111-957b-28cdc462cb4c',N'CON-203',N'Fundamentos de Costos',2,3,64,1),
('a5010001-0000-0000-0000-000000000007','d56abb24-b8fd-f111-957b-28cdc462cb4c',N'EI-203',N'Tableros Industriales',2,3,64,1),
('a6010001-0000-0000-0000-000000000007','dc6abb24-b8fd-f111-957b-28cdc462cb4c',N'MPI-203',N'Diseño Mecánico con SolidWorks',2,4,80,1),
('a7010001-0000-0000-0000-000000000007','d86abb24-b8fd-f111-957b-28cdc462cb4c',N'MAU-203',N'Sistemas Auxiliares del Vehículo',2,3,64,1),
('a0010001-0000-0000-0000-000000000008','cf6abb24-b8fd-f111-957b-28cdc462cb4c',N'DSI-204',N'Desarrollo de Software',2,3,64,1),
('a1010001-0000-0000-0000-000000000008','c96abb24-b8fd-f111-957b-28cdc462cb4c',N'ADM-204',N'Logística Empresarial',2,4,80,1),
('a2010001-0000-0000-0000-000000000008','d26abb24-b8fd-f111-957b-28cdc462cb4c',N'ASA-204',N'Atención al Cliente',2,3,64,1),
('a3010001-0000-0000-0000-000000000008','cc6abb24-b8fd-f111-957b-28cdc462cb4c',N'CON-204',N'Matemática Financiera',2,3,64,1),
('a5010001-0000-0000-0000-000000000008','d56abb24-b8fd-f111-957b-28cdc462cb4c',N'EI-204',N'Sistemas Digitales',2,3,64,1),
('a6010001-0000-0000-0000-000000000008','dc6abb24-b8fd-f111-957b-28cdc462cb4c',N'MPI-204',N'Control de Calidad de Productos Maquinados',2,3,64,1),
('a7010001-0000-0000-0000-000000000008','d86abb24-b8fd-f111-957b-28cdc462cb4c',N'MAU-204',N'Sistema de Climatización y Confort',2,2,48,1),
('a0010001-0000-0000-0000-000000000009','d06abb24-b8fd-f111-957b-28cdc462cb4c',N'DSI-301',N'Administración de Base de Datos',3,3,80,1),
('a1010001-0000-0000-0000-000000000009','ca6abb24-b8fd-f111-957b-28cdc462cb4c',N'ADM-301',N'Presupuesto e Inversiones',3,3,64,1),
('a2010001-0000-0000-0000-000000000009','d36abb24-b8fd-f111-957b-28cdc462cb4c',N'ASA-301',N'Redacción Administrativa',3,5,90,1),
('a3010001-0000-0000-0000-000000000009','cd6abb24-b8fd-f111-957b-28cdc462cb4c',N'CON-301',N'Contabilidad de Costos',3,3,64,1),
('a5010001-0000-0000-0000-000000000009','d66abb24-b8fd-f111-957b-28cdc462cb4c',N'EI-301',N'Introducción a los Controladores Lógicos Programables',3,5,90,1),
('a6010001-0000-0000-0000-000000000009','dd6abb24-b8fd-f111-957b-28cdc462cb4c',N'MPI-301',N'Soldadura SMAW y Oxicorte',3,4,80,1),
('a7010001-0000-0000-0000-000000000009','d96abb24-b8fd-f111-957b-28cdc462cb4c',N'MAU-301',N'Sistemas de Transmisión Mecánica',3,4,80,1),
('a0010001-0000-0000-0000-000000000010','d06abb24-b8fd-f111-957b-28cdc462cb4c',N'DSI-302',N'Redes y Comunicaciones de Datos',3,3,80,1),
('a0010001-0000-0000-0000-000000000011','d06abb24-b8fd-f111-957b-28cdc462cb4c',N'DSI-303',N'Gestión de Proyectos',3,3,80,1),
('a0010001-0000-0000-0000-000000000012','d06abb24-b8fd-f111-957b-28cdc462cb4c',N'DSI-304',N'Arquitectura del Sistema de la Información',3,3,80,1),
('70bfdc87-3d54-4789-b94b-58a857e4369e','ffa39c09-c79f-4600-8899-b2a9ef6cc57d',N'UD-001',N'Unidad Principal',NULL,3,64,0)
;
INSERT INTO [seg].[TokensRecuperacion] ([Id],[UsuarioId],[TokenHash],[TokenSalt],[CreadoUtc],[ExpiraUtc],[Intentos],[VerificadoUtc],[UsadoUtc]) VALUES
('28986963-ae22-4e0c-af2c-441931c21d9e','94595b7f-d1e1-92bb-645f-6cb4b0cc93e9',0xDB8A45354ABDBFCD0D41C418008082483209196360BDBD3822A6C8CA3E6AEB6B,0x9DC81A1A5F0E073CF87E5BF5C9E3DE7877C1648AEF1197B34CDBF8BB91569302,'2026-12-22T16:05:34.531','2026-12-22T16:20:34.531',0,NULL,'2026-12-22T16:24:48.325'),
('db16149c-ae07-4e70-8275-69c501a6a93a','94595b7f-d1e1-92bb-645f-6cb4b0cc93e9',0xFD361B02F84C6251FF256D93D7B6F8208161D85664DE6974DBAF862CF310EAB3,0xE5BF3F2E305955770DC5D596AE4DE1D2D3B6EDBF18EC2E5D704F801304E3259D,'2026-12-22T16:29:28.037','2026-12-22T16:44:28.037',0,NULL,'2026-12-22T16:31:19.557'),
('159938cf-67da-4347-a15f-75c7bf9b1c21','94595b7f-d1e1-92bb-645f-6cb4b0cc93e9',0x05D4095DED7B4329927B87E9F8D57C4D3FBA0AF6C4025161E54093C88CE8EEA9,0x3ECB486270C7F048F17823AD693FB920CBA57A10F4538162AA6A1C342232F9A2,'2026-12-22T16:31:19.557','2026-12-22T16:46:19.557',0,NULL,'2026-12-22T17:50:43.684'),
('00faf647-7431-4199-b000-c3b53dd8426b','94595b7f-d1e1-92bb-645f-6cb4b0cc93e9',0xF2C430C2D2C69DD5B5C52A51422247D92397264569DCB27A8DCDEEDA16C34291,0x7527966FA9F1A0DE37686B2E716FA71439E7584088E77EBC8A9DF15740B5F8DB,'2026-12-22T16:03:52.754','2026-12-22T16:18:52.754',0,NULL,'2026-12-22T16:05:34.526'),
('e5b68c18-d83c-4d6c-a730-df06eaaac38f','94595b7f-d1e1-92bb-645f-6cb4b0cc93e9',0x896AED526593A4168AE133AD10A59823D620541B3F00D46A566026100587DBD6,0xFB09AB7EA7C34BF5636F1B7D31DBF6BBB82C61179D9926A363ABAFBC4318DB02,'2026-12-22T17:50:43.699','2026-12-22T18:05:43.699',0,NULL,NULL),
('5f286c59-470d-4aa6-9fef-e376faf80176','94595b7f-d1e1-92bb-645f-6cb4b0cc93e9',0x7152A719C8FD6980F51D38F4388994B43841751468C839EA4EB063782DB0003A,0xF48E52CFA62B49559D8563A97555F3884D5A66AF126D139487281E2346E2FB7E,'2026-12-22T16:24:48.325','2026-12-22T16:39:48.325',0,NULL,'2026-12-22T16:29:28.035')
;
INSERT INTO [sis].[ColaCorreos] ([Id],[NotificacionId],[Destinatario],[Asunto],[Cuerpo],[Estado],[Intentos],[ProximoIntentoUtc],[UltimoError],[CreadaUtc],[EnviadoUtc]) VALUES
('e37bab99-eda3-49e9-80c8-1a991358e1f5',NULL,N'75896529@iestpjctello.edu.pe',N'Código para recuperar su acceso',N'Su código de verificación es: 387612
Vence en 15 minutos. Si no solicitó este código, ignore este mensaje.',N'Enviado',0,'2026-12-22T16:46:31.035',NULL,'2026-12-22T16:05:34.533','2026-12-22T16:45:44.642'),
('904a7351-6bd7-4b41-a36f-6c186d90dd73',NULL,N'75896529@iestpjctello.edu.pe',N'Código para recuperar su acceso',N'Su código de verificación es: 576541
Vence en 15 minutos. Si no solicitó este código, ignore este mensaje.',N'Enviado',0,'2026-12-22T16:46:31.035',NULL,'2026-12-22T16:03:52.766','2026-12-22T16:45:37.769'),
('7f008767-641b-48a2-8718-9f6bbf49075d',NULL,N'75896529@iestpjctello.edu.pe',N'Código para recuperar su acceso',N'<!doctype html><html lang="es"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1.0"><meta http-equiv="x-ua-compatible" content="ie=edge"><title>Tu c&#243;digo de verificaci&#243;n</title></head><body style="margin:0;padding:0;background-color:#F1F5F9;"><div style="display:none;font-size:1px;line-height:1px;max-height:0;max-width:0;opacity:0;overflow:hidden;mso-hide:all;">Tu c&#243;digo de recuperaci&#243;n vence en 15 minutos.&#8203;&#847; &#847; &#847;</div><table role="presentation" width="100%" cellspacing="0" cellpadding="0" border="0" style="width:100%;background-color:#F1F5F9;"><tr><td align="center" style="padding:28px 12px;"><table role="presentation" width="600" cellspacing="0" cellpadding="0" border="0" style="width:100%;max-width:600px;background-color:#FFFFFF;border:1px solid #E2E8F0;border-radius:12px;overflow:hidden;"><tr><td style="padding:22px 26px;background-color:#0F2A4A;border-bottom:4px solid #D4A017;"><table role="presentation" width="100%" cellspacing="0" cellpadding="0" border="0"><tr><td width="72" valign="middle" style="width:72px;padding-right:16px;"><img src="cid:logo-jct" width="64" height="64" alt="Escudo del IESTP Julio César Tello" style="display:block;width:64px;height:64px;border:0;outline:none;text-decoration:none;"></td><td valign="middle" style="font-family:Arial,sans-serif;color:#FFFFFF;"><div style="font-size:18px;font-weight:bold;line-height:1.35;color:#FFFFFF;">IESTP Julio César Tello</div><div style="margin-top:4px;font-size:13px;line-height:1.4;color:#DCE7F2;">Intranet Académica</div></td></tr></table></td></tr><tr><td style="padding:30px 32px 32px 32px;"><div style="margin:0 0 12px 0;font-family:Arial,sans-serif;font-size:11px;font-weight:bold;letter-spacing:1px;text-transform:uppercase;color:#0F5087;">Recuperaci&#243;n de acceso</div><h1 style="margin:0 0 20px 0;font-family:Arial,sans-serif;font-size:24px;line-height:1.3;color:#0F2A4A;">Tu c&#243;digo de verificaci&#243;n</h1><p style="margin:0 0 12px 0;font-family:Arial,sans-serif;font-size:15px;line-height:1.6;color:#334155;">Usa este código de verificación para continuar con la recuperación de tu acceso:</p><table role="presentation" width="100%" cellspacing="0" cellpadding="0" style="width:100%;margin:24px 0;background-color:#F1F5F9;border:1px solid #E2E8F0;border-radius:8px;"><tr><td align="center" style="padding:24px 12px 12px 12px;"><div style="font-family:Consolas,''Courier New'',monospace;font-size:30px;font-weight:bold;letter-spacing:9px;line-height:1.4;color:#0F2A4A;">698143</div></td></tr><tr><td align="center" style="padding:0 12px 22px 12px;"><span style="display:inline-block;padding:6px 12px;border-radius:16px;background-color:#FFF7E0;color:#755400;font-family:Arial,sans-serif;font-size:13px;font-weight:bold;">Válido por 15 minutos</span></td></tr></table><p style="margin:0;font-family:Arial,sans-serif;font-size:14px;line-height:1.6;color:#475569;">Si no solicitaste este código, puedes ignorar este mensaje. No lo compartas con nadie; el personal del instituto nunca te lo pedirá.</p></td></tr><tr><td style="padding:20px 28px;background-color:#F8FAFC;border-top:1px solid #E2E8F0;font-family:Arial,sans-serif;"><div style="font-size:13px;font-weight:bold;line-height:1.5;color:#0F2A4A;">IESTP Julio César Tello</div><div style="margin-top:6px;font-size:12px;line-height:1.7;color:#475569;"><a href="mailto:info@iestpjctello.edu.pe" style="color:#0F5087;text-decoration:none;">info@iestpjctello.edu.pe</a><br>(01) 287-3676 &nbsp;·&nbsp; (01) 287-8585 &nbsp;·&nbsp; (01) 287-9783</div><div style="margin-top:12px;font-size:11px;line-height:1.5;color:#64748B;">Mensaje automático de la Intranet Académica. Por seguridad, no respondas a este correo.</div></td></tr></table></td></tr></table></body></html>',N'Enviado',0,'2026-12-22T17:51:43.762',NULL,'2026-12-22T17:50:43.739','2026-12-22T17:50:51.253'),
('b6a22270-19a1-4e7a-adaf-a3d1a95c5cf3',NULL,N'pruebatello50@gmail.com',N'ContraseÃ±a actualizada',N'La contraseÃ±a de su cuenta institucional fue actualizada. Si no realizÃ³ este cambio, comunÃ­quese con el Administrador.',N'Enviado',0,'2026-12-23T03:13:53.303',NULL,'2026-12-23T03:11:18.960','2026-12-23T03:12:59.271'),
('61ce33c3-9860-46ec-aa72-a43353832f26',NULL,N'75896529@iestpjctello.edu.pe',N'Código para recuperar su acceso',N'Su código de verificación es: 585803
Vence en 15 minutos. Si no solicitó este código, ignore este mensaje.',N'Enviado',0,'2026-12-22T16:46:31.035',NULL,'2026-12-22T16:24:48.333','2026-12-22T16:45:51.145'),
('fc039d2d-918e-4b86-9b4f-d30f3d9c5c1a',NULL,N'75896529@iestpjctello.edu.pe',N'Código para recuperar su acceso',N'Su código de verificación es: 357213
Vence en 15 minutos. Si no solicitó este código, ignore este mensaje.',N'Enviado',0,'2026-12-22T16:46:31.035',NULL,'2026-12-22T16:31:19.563','2026-12-22T16:46:04.022'),
('09b26ef6-a4cf-4e22-a5f2-edc8e7952c7d',NULL,N'75896529@iestpjctello.edu.pe',N'Código para recuperar su acceso',N'Su código de verificación es: 078961
Vence en 15 minutos. Si no solicitó este código, ignore este mensaje.',N'Enviado',0,'2026-12-22T16:46:31.035',NULL,'2026-12-22T16:29:28.043','2026-12-22T16:45:57.499')
;
INSERT INTO [aca].[Secciones] ([Id],[UnidadDidacticaId],[PeriodoId],[Codigo],[CupoMaximo],[EstaActiva]) VALUES
('c0010001-0000-0000-0000-000000000001','a1010001-0000-0000-0000-000000000001','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('b0020001-0000-0000-0000-000000000001','a0010001-0000-0000-0000-000000000001','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('c0020001-0000-0000-0000-000000000001','a2010001-0000-0000-0000-000000000001','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('c0030001-0000-0000-0000-000000000001','a3010001-0000-0000-0000-000000000001','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('c0050001-0000-0000-0000-000000000001','a5010001-0000-0000-0000-000000000001','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('c0060001-0000-0000-0000-000000000001','a6010001-0000-0000-0000-000000000001','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('c0070001-0000-0000-0000-000000000001','a7010001-0000-0000-0000-000000000001','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('c0010001-0000-0000-0000-000000000002','a1010001-0000-0000-0000-000000000002','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('b0020001-0000-0000-0000-000000000002','a0010001-0000-0000-0000-000000000002','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('c0020001-0000-0000-0000-000000000002','a2010001-0000-0000-0000-000000000002','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('c0030001-0000-0000-0000-000000000002','a3010001-0000-0000-0000-000000000002','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('c0050001-0000-0000-0000-000000000002','a5010001-0000-0000-0000-000000000002','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('c0060001-0000-0000-0000-000000000002','a6010001-0000-0000-0000-000000000002','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('c0070001-0000-0000-0000-000000000002','a7010001-0000-0000-0000-000000000002','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('c0010001-0000-0000-0000-000000000003','a1010001-0000-0000-0000-000000000003','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('b0020001-0000-0000-0000-000000000003','a0010001-0000-0000-0000-000000000003','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('c0020001-0000-0000-0000-000000000003','a2010001-0000-0000-0000-000000000003','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('c0030001-0000-0000-0000-000000000003','a3010001-0000-0000-0000-000000000003','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('c0050001-0000-0000-0000-000000000003','a5010001-0000-0000-0000-000000000003','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('c0060001-0000-0000-0000-000000000003','a6010001-0000-0000-0000-000000000003','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('c0070001-0000-0000-0000-000000000003','a7010001-0000-0000-0000-000000000003','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('c0010001-0000-0000-0000-000000000004','a1010001-0000-0000-0000-000000000004','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('b0020001-0000-0000-0000-000000000004','a0010001-0000-0000-0000-000000000004','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('c0020001-0000-0000-0000-000000000004','a2010001-0000-0000-0000-000000000004','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('c0030001-0000-0000-0000-000000000004','a3010001-0000-0000-0000-000000000004','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('c0050001-0000-0000-0000-000000000004','a5010001-0000-0000-0000-000000000004','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('c0060001-0000-0000-0000-000000000004','a6010001-0000-0000-0000-000000000004','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('c0070001-0000-0000-0000-000000000004','a7010001-0000-0000-0000-000000000004','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('c0010001-0000-0000-0000-000000000005','a1010001-0000-0000-0000-000000000005','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('b0020001-0000-0000-0000-000000000005','a0010001-0000-0000-0000-000000000005','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('c0020001-0000-0000-0000-000000000005','a2010001-0000-0000-0000-000000000005','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('c0030001-0000-0000-0000-000000000005','a3010001-0000-0000-0000-000000000005','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('c0050001-0000-0000-0000-000000000005','a5010001-0000-0000-0000-000000000005','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('c0060001-0000-0000-0000-000000000005','a6010001-0000-0000-0000-000000000005','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('c0070001-0000-0000-0000-000000000005','a7010001-0000-0000-0000-000000000005','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('c0010001-0000-0000-0000-000000000006','a1010001-0000-0000-0000-000000000006','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('b0020001-0000-0000-0000-000000000006','a0010001-0000-0000-0000-000000000006','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('c0020001-0000-0000-0000-000000000006','a2010001-0000-0000-0000-000000000006','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('c0030001-0000-0000-0000-000000000006','a3010001-0000-0000-0000-000000000006','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('c0050001-0000-0000-0000-000000000006','a5010001-0000-0000-0000-000000000006','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('c0060001-0000-0000-0000-000000000006','a6010001-0000-0000-0000-000000000006','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('c0070001-0000-0000-0000-000000000006','a7010001-0000-0000-0000-000000000006','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('c0010001-0000-0000-0000-000000000007','a1010001-0000-0000-0000-000000000007','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('b0020001-0000-0000-0000-000000000007','a0010001-0000-0000-0000-000000000007','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('c0020001-0000-0000-0000-000000000007','a2010001-0000-0000-0000-000000000007','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('c0030001-0000-0000-0000-000000000007','a3010001-0000-0000-0000-000000000007','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('c0050001-0000-0000-0000-000000000007','a5010001-0000-0000-0000-000000000007','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('c0060001-0000-0000-0000-000000000007','a6010001-0000-0000-0000-000000000007','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('c0070001-0000-0000-0000-000000000007','a7010001-0000-0000-0000-000000000007','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('c0010001-0000-0000-0000-000000000008','a1010001-0000-0000-0000-000000000008','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('b0020001-0000-0000-0000-000000000008','a0010001-0000-0000-0000-000000000008','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('c0020001-0000-0000-0000-000000000008','a2010001-0000-0000-0000-000000000008','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('c0030001-0000-0000-0000-000000000008','a3010001-0000-0000-0000-000000000008','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('c0050001-0000-0000-0000-000000000008','a5010001-0000-0000-0000-000000000008','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('c0060001-0000-0000-0000-000000000008','a6010001-0000-0000-0000-000000000008','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('c0070001-0000-0000-0000-000000000008','a7010001-0000-0000-0000-000000000008','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('c0010001-0000-0000-0000-000000000009','a1010001-0000-0000-0000-000000000009','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('b0020001-0000-0000-0000-000000000009','a0010001-0000-0000-0000-000000000009','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('c0020001-0000-0000-0000-000000000009','a2010001-0000-0000-0000-000000000009','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('c0030001-0000-0000-0000-000000000009','a3010001-0000-0000-0000-000000000009','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('c0050001-0000-0000-0000-000000000009','a5010001-0000-0000-0000-000000000009','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('c0060001-0000-0000-0000-000000000009','a6010001-0000-0000-0000-000000000009','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('c0070001-0000-0000-0000-000000000009','a7010001-0000-0000-0000-000000000009','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('b0020001-0000-0000-0000-000000000010','a0010001-0000-0000-0000-000000000010','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('b0020001-0000-0000-0000-000000000011','a0010001-0000-0000-0000-000000000011','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('b0020001-0000-0000-0000-000000000012','a0010001-0000-0000-0000-000000000012','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('cbec1b80-bc8c-4f4d-889a-02ffa985d5ab','a7030002-0000-0000-0000-000000000003','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('241bf23c-c6f0-4eaa-8f26-04f323b93c47','a2050001-0000-0000-0000-000000000001','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('741fc130-b89a-4b60-96a0-05953ff7cf83','a3030002-0000-0000-0000-000000000002','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('dbe34262-771a-4807-a417-0657eb66fd6b','a1060001-0000-0000-0000-000000000001','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('24dfceb4-516d-4929-b263-0c1b62a9275b','a7060001-0000-0000-0000-000000000001','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('15e92930-bebc-4a64-aad3-0c93a962f64f','a3050001-0000-0000-0000-000000000001','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('6565fc71-03ed-4bbc-b741-0d483368e6d1','a6060001-0000-0000-0000-000000000002','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('4ccb4255-dcdf-448e-9985-10b1fa8b1a53','a7060001-0000-0000-0000-000000000004','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('530f726e-2565-4eed-8960-126a26c9f44b','a4040001-0000-0000-0000-000000000004','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('eee1ed4d-43d6-4df8-af52-138e5ca46957','a1040001-0000-0000-0000-000000000002','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('a25bf876-cb5d-4f56-9033-1abc8b196c46','a7030002-0000-0000-0000-000000000002','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('1029af25-c609-4403-ab01-1bdd6173a2f6','a1050001-0000-0000-0000-000000000003','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('43e3a386-c6ee-4362-b059-25a64e6a0822','a3050001-0000-0000-0000-000000000003','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('d2214227-a5b1-4bc6-8547-2c4c07f282bf','a6060001-0000-0000-0000-000000000004','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('544c8345-e987-4a3e-86f2-2cfec9091061','a6040001-0000-0000-0000-000000000004','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('e5a0a915-443c-423a-8a54-2d0c16efaacc','a4050001-0000-0000-0000-000000000002','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('ed8ac79e-9474-4b82-a478-2eb095b06b13','a2040001-0000-0000-0000-000000000002','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('a413e956-3d1a-4f79-9266-2fc4ab710082','a2050001-0000-0000-0000-000000000003','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('5321cc86-ede0-495a-a489-322ca2d71af5','a2060001-0000-0000-0000-000000000003','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('226be970-e50f-4c50-b257-359d92b49767','a2060001-0000-0000-0000-000000000004','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('5c0eef9c-f526-4fcb-a3cc-3c035506ed80','a6060001-0000-0000-0000-000000000003','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('10fe18b5-5671-40f3-bf06-3d6f3a0a1f2d','a2060001-0000-0000-0000-000000000002','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('9e1e690f-bf76-43f1-ab07-44e3aac48aa9','a1050001-0000-0000-0000-000000000002','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('5e2a88c7-d4a1-495f-a3d2-482223350b2e','a1040001-0000-0000-0000-000000000001','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('6f34fe27-3a93-4693-b2ae-489b5633902b','a6040003-0000-0000-0000-000000000001','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('647f012f-3ead-441a-b308-4a319d8b1dc8','a6050001-0000-0000-0000-000000000004','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('88bc2a18-6331-4545-adc5-5083fb7b86ec','a1030002-0000-0000-0000-000000000003','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('da3d46b8-cb99-46b4-bdc9-51ad616467c6','a5060001-0000-0000-0000-000000000002','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('20343bcb-78f9-4151-923d-56049f795e32','a5050001-0000-0000-0000-000000000003','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('5bcadc37-9022-4108-b601-57347154ad27','a2040001-0000-0000-0000-000000000003','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('6630953c-02b5-44f1-beba-58df59279970','a1050001-0000-0000-0000-000000000004','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('ca72516a-3035-4272-8452-5c0704712b0d','a7050001-0000-0000-0000-000000000004','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('727e7150-4ade-4a25-870e-62af6ba50f52','a2030002-0000-0000-0000-000000000004','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('cc105f2f-7347-4f70-b941-6631e0fc92c8','a1030002-0000-0000-0000-000000000002','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('3e6d49fe-0082-43ca-b61a-663a984378b4','a7040003-0000-0000-0000-000000000001','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('cfd0ed0b-3753-4ce6-bb08-66d558019165','a7060001-0000-0000-0000-000000000003','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('c6f17af2-5e99-4d7a-bdeb-688f0e28536a','a5040001-0000-0000-0000-000000000004','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('11f0882c-ae9a-4b64-928b-698e03f6433a','a3060001-0000-0000-0000-000000000002','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('90bf7d17-4abe-4250-8aae-6a4cfbe04288','a5040001-0000-0000-0000-000000000001','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('fba26d5e-8ce4-49f5-ad39-6b411535cecc','70bfdc87-3d54-4789-b94b-58a857e4369e','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,0),
('6bc49248-b494-4ac5-bcad-6d74418343d5','a4050001-0000-0000-0000-000000000004','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('93318cda-351d-4196-a260-70e889d51276','a3050001-0000-0000-0000-000000000004','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('d7919b78-5505-446d-b710-7418b3c71122','a6050001-0000-0000-0000-000000000003','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('20418072-c776-4d01-b316-7460b6b42ee8','a1060001-0000-0000-0000-000000000002','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('1989f07c-aef2-4eda-b98a-7562984acb46','a4060001-0000-0000-0000-000000000001','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('d49a1f85-721d-479a-824a-791621b666be','a3030002-0000-0000-0000-000000000004','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('a352a788-b8b6-4057-b72d-797883f2f349','a1060001-0000-0000-0000-000000000003','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('b83894c5-bfff-41c7-9312-7b0dd1dcd1af','a3060001-0000-0000-0000-000000000001','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('97b82d1d-0f0c-4793-b771-7cb801ba66b4','a4040001-0000-0000-0000-000000000001','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('1f8b0c18-c99c-4ba3-8cb3-7f7ec30da2e0','a5040001-0000-0000-0000-000000000003','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('ec611e93-b251-4777-8a4a-7f8dba649e21','a4040001-0000-0000-0000-000000000003','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('c275b606-b8f9-4484-8485-800f214fd1f6','a2030002-0000-0000-0000-000000000002','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('c7286322-b0ad-4aa3-b080-811ceb0aad87','a7040003-0000-0000-0000-000000000002','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('869cf256-e07a-48a0-b9f5-81c20a71d968','a4060001-0000-0000-0000-000000000002','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('46d0564c-f2e7-4e7c-a4ec-82321ff02861','a4060001-0000-0000-0000-000000000004','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('2616b206-787a-4a53-9a13-85001582c72e','a7050001-0000-0000-0000-000000000001','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('ede33b1c-a357-4dc5-b6cd-8620e7a11ece','a1030002-0000-0000-0000-000000000004','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('819c09ad-402a-43b6-8175-879c0049ba19','a4060001-0000-0000-0000-000000000003','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('dc169575-5827-4609-9916-87fe7e632ade','a2040001-0000-0000-0000-000000000001','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('5bc41480-0156-407e-8e19-8c51128f58d6','a3040001-0000-0000-0000-000000000004','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('1a55ff35-85e6-4ba1-b17c-90bdd8c1453d','a3030002-0000-0000-0000-000000000003','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('2bc336ec-7170-46bc-b6f4-94a6c856e8b4','a2050001-0000-0000-0000-000000000004','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('f09983ca-abdd-496f-8b8a-973eabcb9a6e','a3060001-0000-0000-0000-000000000004','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('aa3bbf8b-17f4-45db-90d4-97c93cdbda57','a3040001-0000-0000-0000-000000000002','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('444aca47-67ca-4d06-a2ee-98764a86aa3a','a3040001-0000-0000-0000-000000000003','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('74007985-7ffe-4d00-99a0-999d3129f69d','a3060001-0000-0000-0000-000000000003','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('1b8c76c9-45d0-44e5-bc09-9d0946b1e18a','a1040001-0000-0000-0000-000000000003','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('1097e28c-4729-4809-ac8f-a231910e6426','a6060001-0000-0000-0000-000000000001','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('11c6d13f-c619-4df0-97c7-a27532223fb7','a4040001-0000-0000-0000-000000000002','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('5fb05b53-efbe-431c-b530-a2ef778d0840','a7030002-0000-0000-0000-000000000004','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('cc7d66c5-57cf-467e-9ea8-a2f584b13a4c','a5050001-0000-0000-0000-000000000001','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('23044873-faff-4710-aa90-a36099ade0ff','a5050001-0000-0000-0000-000000000004','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('83e76f4c-77e5-4b5d-be50-a4bfbd7fff33','a6030002-0000-0000-0000-000000000002','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('947c6dc3-658d-4411-a9a1-ac56e57457ac','a6030002-0000-0000-0000-000000000004','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('69841629-27b1-4106-96bf-ad0eab4e2833','a1040001-0000-0000-0000-000000000004','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('e3f1c60d-ce66-4b3b-acd5-ada29f18f9be','a5060001-0000-0000-0000-000000000003','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('379f69cd-2430-466d-b239-b170dd160c40','a5030002-0000-0000-0000-000000000003','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('21b2d80d-98ca-4ea3-8d86-b36272a12f95','a5030002-0000-0000-0000-000000000004','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('2d4d339b-dd50-4e76-8d4c-b3f1154a506a','a5060001-0000-0000-0000-000000000001','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('5b1b8234-ec00-49cf-88e7-b97e333b7506','a2050001-0000-0000-0000-000000000002','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('4dae1257-b9e6-4b87-ac22-bbf2efae0aa6','a7050001-0000-0000-0000-000000000002','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('3a2da7be-802e-4514-bb1f-bcc4b95b03f3','a5030002-0000-0000-0000-000000000002','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('c3eb502f-cecf-40fb-b988-c0282b872d7e','a5040001-0000-0000-0000-000000000002','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('7149eb5b-d162-47d8-9ae1-c2ab22b26f48','a7060001-0000-0000-0000-000000000002','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('5d82dee9-7dcc-4376-a433-c7754bba9df8','a3050001-0000-0000-0000-000000000002','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('98fd3450-5ffc-4079-9f5c-c935aa9bb6ea','a4050001-0000-0000-0000-000000000003','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('f8fec645-a22b-4e54-98e7-cb713d0e194c','a6030002-0000-0000-0000-000000000003','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('cddd8381-1d33-4f29-a9cc-cea3b0891478','a4050001-0000-0000-0000-000000000001','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('82df2b81-ce19-4760-b205-cf8abc114efe','a2060001-0000-0000-0000-000000000001','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('7063542d-09c9-4528-9321-d440971992f7','a7040001-0000-0000-0000-000000000004','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('68c832ad-5d21-44a3-9fe2-d736327cc76e','a6040001-0000-0000-0000-000000000002','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('a779321a-f271-430e-bb60-dfbefa94bd02','a3040001-0000-0000-0000-000000000001','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('7f6301dc-8ef2-4b05-8f6e-e566ce26f1f9','a5050001-0000-0000-0000-000000000002','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('4b9d2b71-cd75-4ce7-a528-e71be086e761','a2030002-0000-0000-0000-000000000003','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('7d87dc0f-47b5-4308-a9de-e75fbfbd3844','a6050003-0000-0000-0000-000000000001','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('2de9ff74-8edc-49a7-90d9-e9e0db5e36fb','a7050001-0000-0000-0000-000000000003','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('e3be6bff-a54c-4d8a-8496-ea02773dd551','a5060001-0000-0000-0000-000000000004','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('7efd5919-8184-4103-89b1-f339f585809e','a1050001-0000-0000-0000-000000000001','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('f2f4f83e-e8df-40db-a6f1-f45c775f3641','a1060001-0000-0000-0000-000000000004','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('88939ecd-7b36-4815-9a1d-f87d805c3236','a6050001-0000-0000-0000-000000000002','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('a0e4fac5-32b9-4366-bbd9-fc0cd4ad3732','a7040001-0000-0000-0000-000000000003','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('07c0ac10-5fa8-40e9-ab54-ff30892836b2','a2040001-0000-0000-0000-000000000004','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1),
('1bf03008-cc9c-4d98-9b39-ff4f79e635dc','a6040001-0000-0000-0000-000000000003','8e85c747-126a-4308-918e-e6a684efb154',N'A',30,1)
;
INSERT INTO [asi].[SesionesAsistencia] ([Id],[SeccionId],[Fecha],[HorasAcademicas],[Tema],[EstadoRegistro],[Anulada],[MotivoAnulacion]) VALUES
('d0040001-0000-0000-0000-000000000005','b0020001-0000-0000-0000-000000000001','2026-02-10T00:00:00.000',2,N'Revisión de avances y práctica grupal',N'EnRegistro',0,NULL),
('af16df10-632d-46a9-9dfa-08427120f57a','b0020001-0000-0000-0000-000000000001','2026-01-20T00:00:00.000',2,N'Ciclo de vida del desarrollo de software SDLC',N'Cerrada',0,NULL),
('a474550e-6661-4687-8692-15159b0bd4ac','b0020001-0000-0000-0000-000000000001','2026-02-03T00:00:00.000',2,N'Diagramas de casos de uso',N'Cerrada',0,NULL),
('45979e46-e454-4156-b3de-2e9222e685d6','b0020001-0000-0000-0000-000000000001','2026-01-13T00:00:00.000',2,N'Presentacion del curso e introduccion al analisis de sistemas',N'Cerrada',0,NULL),
('69e65149-0a82-474d-ab04-ccfb3a846edf','fba26d5e-8ce4-49f5-ad39-6b411535cecc','2026-03-01T00:00:00.000',2,NULL,N'Cerrada',0,NULL),
('dd62341f-3aec-45e9-9b6f-f9af6cea8d31','b0020001-0000-0000-0000-000000000001','2026-01-27T00:00:00.000',2,N'Levantamiento de requerimientos',N'Cerrada',0,NULL)
;
INSERT INTO [evl].[RegistrosAuxiliares] ([Id],[SeccionId],[Estado],[ConfiguradoUtc],[CierreSolicitadoPorUsuarioId],[CierreSolicitadoUtc],[CerradoPorUsuarioId],[CerradoUtc],[HashCierre],[PoliticasCierreJson],[ReabiertoPorUsuarioId],[ReabiertoUtc],[MotivoReapertura]) VALUES
('0f0eddac-011f-4152-a9b8-bcca91093287','fba26d5e-8ce4-49f5-ad39-6b411535cecc',N'Borrador',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL)
;
INSERT INTO [aca].[AsignacionesDocentes] ([Id],[SeccionId],[DocenteId],[FechaInicio],[FechaFin],[Motivo],[AsignadaPorUsuarioId],[FechaCreacionUtc]) VALUES
('c0030001-0000-0000-0000-000000000001','b0020001-0000-0000-0000-000000000001','d269bbce-78cf-fb2a-e755-b32ab962f46b','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:23:36.420'),
('c0030001-0000-0000-0000-000000000002','b0020001-0000-0000-0000-000000000002','1fbcad55-0672-1b91-73bd-a3c755897d4e','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:23:36.420'),
('c0030001-0000-0000-0000-000000000003','b0020001-0000-0000-0000-000000000003','d0d0efc2-22e4-46b8-b5c6-a14e7f377d2c','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:23:36.420'),
('c0030001-0000-0000-0000-000000000004','b0020001-0000-0000-0000-000000000004','e5492adb-8b6f-4334-bb3e-e0e8938e7742','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:23:36.420'),
('c0030001-0000-0000-0000-000000000005','b0020001-0000-0000-0000-000000000005','0fac8716-1f0e-cc22-8785-1489058e2029','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:23:36.420'),
('c0030001-0000-0000-0000-000000000006','b0020001-0000-0000-0000-000000000006','e58d3e64-304b-cb05-80b0-2badc2a40732','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:23:36.420'),
('c0030001-0000-0000-0000-000000000007','b0020001-0000-0000-0000-000000000007','d0d0efc2-22e4-46b8-b5c6-a14e7f377d2c','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:23:36.420'),
('c0030001-0000-0000-0000-000000000008','b0020001-0000-0000-0000-000000000008','e58d3e64-304b-cb05-80b0-2badc2a40732','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:23:36.420'),
('35c0ca23-2803-4040-babd-0278277daeb6','ed8ac79e-9474-4b82-a478-2eb095b06b13','dc100001-0000-0000-0000-000000000004','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('25febae9-12d7-4050-a1b2-0353e24448ca','11c6d13f-c619-4df0-97c7-a27532223fb7','e58d3e64-304b-cb05-80b0-2badc2a40732','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('90a2f3af-a7a6-4731-8af3-03cff12b0596','43e3a386-c6ee-4362-b059-25a64e6a0822','dc100001-0000-0000-0000-000000000006','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('d1133e18-684a-4e60-a85c-081090298d47','c0050001-0000-0000-0000-000000000006','dc100001-0000-0000-0000-000000000010','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:39:57.451'),
('70a3ac54-7c88-4635-a869-0a6313a5fe09','2de9ff74-8edc-49a7-90d9-e9e0db5e36fb','dc100001-0000-0000-0000-000000000016','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('82231aa1-5c42-4296-9c7a-0ba44111e8aa','c0070001-0000-0000-0000-000000000001','dc100001-0000-0000-0000-000000000015','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:39:57.453'),
('6e261a6e-4f8a-4610-9b5f-0d5d8e25838f','c0060001-0000-0000-0000-000000000008','dc100001-0000-0000-0000-000000000013','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:39:57.453'),
('bb0f383e-686d-4597-a48f-0ec1263d559b','1bf03008-cc9c-4d98-9b39-ff4f79e635dc','dc100001-0000-0000-0000-000000000014','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('7ee85800-d6ea-49a2-b868-0ec8e610772d','c0050001-0000-0000-0000-000000000004','dc100001-0000-0000-0000-000000000009','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:39:57.443'),
('20f676b2-2709-4edf-8078-11864bdbbc36','c6f17af2-5e99-4d7a-bdeb-688f0e28536a','dc100001-0000-0000-0000-000000000009','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('e8f32665-b12b-47fe-9a9e-13ef915ee79a','7f6301dc-8ef2-4b05-8f6e-e566ce26f1f9','dc100001-0000-0000-0000-000000000011','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('a2ba541d-12b9-4fec-806e-178cd4a0937a','cddd8381-1d33-4f29-a9cc-cea3b0891478','5b1277be-3c72-8ff6-03b3-4605061819f9','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('552f16e4-c3c2-4115-b548-17b6f8d85257','c0060001-0000-0000-0000-000000000004','dc100001-0000-0000-0000-000000000012','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:39:57.453'),
('e97c5ff7-a2bc-41f7-a1f8-1a608339f945','444aca47-67ca-4d06-a2ee-98764a86aa3a','dc100001-0000-0000-0000-000000000008','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('d82eb6f2-9099-46eb-bf0b-1a9ba464c79b','74007985-7ffe-4d00-99a0-999d3129f69d','dc100001-0000-0000-0000-000000000007','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('da3f3747-ed85-457f-b5ae-1c8405382cf2','c0010001-0000-0000-0000-000000000009','dc100001-0000-0000-0000-000000000003','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:39:57.433'),
('d150916f-86af-443f-b172-1dfe0e332a7c','cc105f2f-7347-4f70-b941-6631e0fc92c8','dc100001-0000-0000-0000-000000000001','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('81e02dae-24e1-48a8-a042-1e1b53117d2c','20343bcb-78f9-4151-923d-56049f795e32','dc100001-0000-0000-0000-000000000009','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('bddffd5f-2b35-4ef2-bb40-1ea66a036b2a','1989f07c-aef2-4eda-b98a-7562984acb46','d0d0efc2-22e4-46b8-b5c6-a14e7f377d2c','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('4a0b2126-93ba-4b62-9954-1f372ebea569','c0010001-0000-0000-0000-000000000004','dc100001-0000-0000-0000-000000000001','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:39:57.433'),
('0271f58b-5521-404f-981f-21d581d7d4bc','83e76f4c-77e5-4b5d-be50-a4bfbd7fff33','dc100001-0000-0000-0000-000000000012','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('49c7b795-6ba7-418a-80e2-2337f4642d6a','c0030001-0000-0000-0000-000000000009','dc100001-0000-0000-0000-000000000008','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:39:57.443'),
('2881a577-ad4c-462c-834e-23b7533ad346','c0010001-0000-0000-0000-000000000003','dc100001-0000-0000-0000-000000000001','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:39:57.432'),
('0e2ba760-75bc-4d04-b0d1-2530874dc057','cbec1b80-bc8c-4f4d-889a-02ffa985d5ab','dc100001-0000-0000-0000-000000000016','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('de63e8ba-ddfe-4fca-80dd-254ee6fce7fa','c0010001-0000-0000-0000-000000000002','dc100001-0000-0000-0000-000000000001','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:39:57.432'),
('6075cf15-7da4-45c0-ab78-265336c4a7e3','c0020001-0000-0000-0000-000000000002','dc100001-0000-0000-0000-000000000004','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:39:57.436'),
('c8d993ef-3b33-4619-8dca-274790439bae','3e6d49fe-0082-43ca-b61a-663a984378b4','dc100001-0000-0000-0000-000000000018','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('5fbcc53b-fdb9-492d-a558-297e9f0c3cd8','d2214227-a5b1-4bc6-8547-2c4c07f282bf','dc100001-0000-0000-0000-000000000014','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('7ead9082-0522-4e06-9571-2a2d6ee0dfea','c0010001-0000-0000-0000-000000000005','dc100001-0000-0000-0000-000000000002','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:39:57.433'),
('183e53e0-4722-47bd-a9d7-2ad4130b0ef9','dc169575-5827-4609-9916-87fe7e632ade','dc100001-0000-0000-0000-000000000005','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('0385ee2c-e301-4f7b-b65d-2deea63ac2a2','647f012f-3ead-441a-b308-4a319d8b1dc8','dc100001-0000-0000-0000-000000000013','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('99e9cfb2-f2fc-43f3-9c4d-2e58bec7a7d6','da3d46b8-cb99-46b4-bdc9-51ad616467c6','dc100001-0000-0000-0000-000000000009','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('68dd65d9-b5d1-44dd-9dc6-3524d4aa722a','c0050001-0000-0000-0000-000000000008','dc100001-0000-0000-0000-000000000010','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:39:57.451'),
('111bc7f5-937c-4d69-bbf1-3544d9b1c001','c0030001-0000-0000-0000-000000000007','dc100001-0000-0000-0000-000000000007','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:39:57.443'),
('6c29de3d-4b23-4275-8621-36813d1c85d1','c0060001-0000-0000-0000-000000000003','dc100001-0000-0000-0000-000000000012','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:39:57.453'),
('b6f65204-b260-4512-9a92-3ffd8a0da8dd','88939ecd-7b36-4815-9a1d-f87d805c3236','dc100001-0000-0000-0000-000000000014','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('af0c456d-8533-4d1c-8cd1-43d5062f0bef','1097e28c-4729-4809-ac8f-a231910e6426','dc100001-0000-0000-0000-000000000014','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('9c08ddd3-f86f-40a3-b2ca-48a0ba7e8777','d7919b78-5505-446d-b710-7418b3c71122','dc100001-0000-0000-0000-000000000012','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('c978c4f1-1c34-493a-9358-49882ed91231','c0020001-0000-0000-0000-000000000006','dc100001-0000-0000-0000-000000000004','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:39:57.436'),
('dbcabc2b-0f15-4724-8199-4cf5e6a90a2f','10fe18b5-5671-40f3-bf06-3d6f3a0a1f2d','dc100001-0000-0000-0000-000000000004','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('f963c573-3845-494e-8103-4f4de1c33d7b','c0060001-0000-0000-0000-000000000007','dc100001-0000-0000-0000-000000000013','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:39:57.453'),
('8c3acd82-1bb4-484e-8cb9-4ff426f9ac35','c0070001-0000-0000-0000-000000000007','dc100001-0000-0000-0000-000000000016','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:39:57.462'),
('16ec5ee0-5223-466b-82bb-52ac802fe8e8','727e7150-4ade-4a25-870e-62af6ba50f52','dc100001-0000-0000-0000-000000000004','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('f597b5fe-a1f5-4ca5-9c31-53821c511541','226be970-e50f-4c50-b257-359d92b49767','dc100001-0000-0000-0000-000000000004','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('496bf00d-1ae3-4052-bc7d-5470fceff3d6','5bc41480-0156-407e-8e19-8c51128f58d6','dc100001-0000-0000-0000-000000000006','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('9775ff14-461c-4390-bdad-54b94d33454b','b0020001-0000-0000-0000-000000000012','e5492adb-8b6f-4334-bb3e-e0e8938e7742','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('b3df3b1d-af49-4c10-b156-567cf6e8c2b2','a779321a-f271-430e-bb60-dfbefa94bd02','dc100001-0000-0000-0000-000000000006','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('7570b33b-967b-4278-a23f-59e88096b269','c0020001-0000-0000-0000-000000000003','dc100001-0000-0000-0000-000000000004','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:39:57.436'),
('b75e0807-38d8-49dc-9649-5a28bb593cf1','c0050001-0000-0000-0000-000000000009','dc100001-0000-0000-0000-000000000011','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:39:57.452'),
('080a2264-ba56-4272-a616-5a29e76838a4','68c832ad-5d21-44a3-9fe2-d736327cc76e','dc100001-0000-0000-0000-000000000013','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('0a69d673-04ee-4161-a0b8-5afd3ea348ef','07c0ac10-5fa8-40e9-ab54-ff30892836b2','dc100001-0000-0000-0000-000000000004','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('8949329c-d563-46ec-8a23-620ff25f39e1','c0020001-0000-0000-0000-000000000008','dc100001-0000-0000-0000-000000000005','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:39:57.436'),
('90653be9-b123-492a-aa3a-651d70e133c1','88bc2a18-6331-4545-adc5-5083fb7b86ec','dc100001-0000-0000-0000-000000000002','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('e9185084-ff5d-420b-bb96-67d92bdf3d29','c0010001-0000-0000-0000-000000000007','dc100001-0000-0000-0000-000000000002','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:39:57.433'),
('a378b7d6-3f3c-4684-a82f-69a0ff92963f','c0010001-0000-0000-0000-000000000001','dc100001-0000-0000-0000-000000000001','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:39:57.432'),
('5e8cb1f8-4700-4226-8199-69bad7192ad8','544c8345-e987-4a3e-86f2-2cfec9091061','dc100001-0000-0000-0000-000000000012','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('ed697c1c-0f12-4d90-a8a5-6c538a353df3','15e92930-bebc-4a64-aad3-0c93a962f64f','dc100001-0000-0000-0000-000000000007','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('bf5c3a45-8301-4138-816a-6d2189a700e1','c275b606-b8f9-4484-8485-800f214fd1f6','dc100001-0000-0000-0000-000000000004','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('abd36bd1-02da-4261-b0bc-6f63abcb15dc','4ccb4255-dcdf-448e-9985-10b1fa8b1a53','dc100001-0000-0000-0000-000000000017','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('84561812-c622-4252-a17a-713340d8b72e','c0070001-0000-0000-0000-000000000004','dc100001-0000-0000-0000-000000000018','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:39:57.453'),
('dbd68289-d1e4-4f3c-b0e7-73ac38bce114','c0060001-0000-0000-0000-000000000005','dc100001-0000-0000-0000-000000000013','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:39:57.453'),
('5f479285-5e6e-40fb-ad0b-788a844bdb55','6630953c-02b5-44f1-beba-58df59279970','dc100001-0000-0000-0000-000000000002','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('6ea98936-5bdd-4d5e-b1df-7aaab6c6fb60','c0070001-0000-0000-0000-000000000008','dc100001-0000-0000-0000-000000000016','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:39:57.462'),
('c13c9654-7fb6-4e4d-8d43-7c11247a676b','ec611e93-b251-4777-8a4a-7f8dba649e21','36aaadff-058e-a8a2-fcbe-9ae325b9799b','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('c7286fb0-ea6c-4a5b-a4a3-7d58127c89d6','4b9d2b71-cd75-4ce7-a528-e71be086e761','dc100001-0000-0000-0000-000000000005','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('23b5b1e3-e92e-4973-a519-7d59d711617d','c0030001-0000-0000-0000-000000000004','dc100001-0000-0000-0000-000000000006','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:39:57.443'),
('b21c411d-208c-4802-b749-7dd188431672','2d4d339b-dd50-4e76-8d4c-b3f1154a506a','dc100001-0000-0000-0000-000000000011','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('0c8c57e5-6458-4dd9-bc21-7e0c710e0d92','7149eb5b-d162-47d8-9ae1-c2ab22b26f48','dc100001-0000-0000-0000-000000000015','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('f04cf5db-1fe7-4713-863d-80245f8f6e92','c0030001-0000-0000-0000-000000000008','dc100001-0000-0000-0000-000000000007','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:39:57.443'),
('13244ce6-15fc-428f-aab2-819df1e978ca','fba26d5e-8ce4-49f5-ad39-6b411535cecc','75c2e780-bc75-4416-8d2c-87407f8072cd','2026-01-01T00:00:00.000',NULL,NULL,'37bc04a5-0325-4f30-82ac-8a370413388f','2026-10-29T17:41:34.350'),
('65f7463c-ddfb-41b7-a22b-81e2db365438','93318cda-351d-4196-a260-70e889d51276','dc100001-0000-0000-0000-000000000007','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('34c13754-9c16-4c84-b5e3-81ec1646e01b','1f8b0c18-c99c-4ba3-8cb3-7f7ec30da2e0','dc100001-0000-0000-0000-000000000011','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('85cd137b-9900-4d1c-b077-82c07d9c44e1','c0030001-0000-0000-0000-000000000001','dc100001-0000-0000-0000-000000000006','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:39:57.443'),
('3cece1da-fb68-4225-949d-83010264dd3c','a0e4fac5-32b9-4366-bbd9-fc0cd4ad3732','dc100001-0000-0000-0000-000000000016','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('dc5773f8-6bca-4531-b216-83db0b6c0f33','c0070001-0000-0000-0000-000000000006','dc100001-0000-0000-0000-000000000016','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:39:57.462'),
('5bb96857-d085-4acb-979a-84c76ab9cd42','f2f4f83e-e8df-40db-a6f1-f45c775f3641','dc100001-0000-0000-0000-000000000003','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('41bbce9b-bc5b-41ac-a030-85a800e5ea40','c0030001-0000-0000-0000-000000000003','dc100001-0000-0000-0000-000000000006','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:39:57.443'),
('2349e63d-fa0e-4747-80e8-86a8fbc05251','46d0564c-f2e7-4e7c-a4ec-82321ff02861','e58d3e64-304b-cb05-80b0-2badc2a40732','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('a56b418d-5437-40c4-be63-8ad5b151536c','a25bf876-cb5d-4f56-9033-1abc8b196c46','dc100001-0000-0000-0000-000000000015','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('9f16b5a6-21ba-48ff-ab25-8b40c8d0e38e','c7286322-b0ad-4aa3-b080-811ceb0aad87','dc100001-0000-0000-0000-000000000015','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('f1141aed-4673-458e-8fa3-8c5fc3e1fe2d','1b8c76c9-45d0-44e5-bc09-9d0946b1e18a','dc100001-0000-0000-0000-000000000003','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('9c9fcf32-df29-4f71-bc38-8ce95329b6f8','c0060001-0000-0000-0000-000000000009','dc100001-0000-0000-0000-000000000014','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:39:57.453'),
('fbfba209-72b0-46a9-b832-8e563a67fba0','c0060001-0000-0000-0000-000000000001','dc100001-0000-0000-0000-000000000012','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:39:57.453'),
('607208b3-bb15-43a9-80dc-904e5bac0442','90bf7d17-4abe-4250-8aae-6a4cfbe04288','dc100001-0000-0000-0000-000000000009','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('f495f40b-9826-4ae7-9b52-981f9548a39c','6f34fe27-3a93-4693-b2ae-489b5633902b','dc100001-0000-0000-0000-000000000012','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('c683ae5f-5666-4608-8cbd-9864ccde9f6b','c0070001-0000-0000-0000-000000000009','dc100001-0000-0000-0000-000000000017','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:39:57.462'),
('8b0ce304-a692-4f16-9db8-98cd1a4c7e03','c0050001-0000-0000-0000-000000000001','dc100001-0000-0000-0000-000000000009','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:39:57.443'),
('e8c97eb5-3d6d-41cd-af84-9aeebd367992','5b1b8234-ec00-49cf-88e7-b97e333b7506','dc100001-0000-0000-0000-000000000004','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('882e1186-c0c9-4144-81ea-9bb4c2d7e960','dbe34262-771a-4807-a417-0657eb66fd6b','dc100001-0000-0000-0000-000000000003','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('3d2c7b57-6e49-4dc8-bcef-9d9ec88b215b','c0070001-0000-0000-0000-000000000003','dc100001-0000-0000-0000-000000000015','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:39:57.453'),
('4b3cbe6f-54f1-4eaa-8020-9db0e0dac7ed','5321cc86-ede0-495a-a489-322ca2d71af5','dc100001-0000-0000-0000-000000000005','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('9d980c4e-8b6f-47b1-99e1-a0bcb5e82534','20418072-c776-4d01-b316-7460b6b42ee8','dc100001-0000-0000-0000-000000000001','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('000ab646-2ebc-4ca7-95ec-a137cb40d6cc','97b82d1d-0f0c-4793-b771-7cb801ba66b4','0fac8716-1f0e-cc22-8785-1489058e2029','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('7f2e4516-b79d-488c-874b-a396f4d46c10','c0050001-0000-0000-0000-000000000007','dc100001-0000-0000-0000-000000000010','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:39:57.451'),
('6a26e55e-a125-4703-8fb4-a53b7840ebe9','c0050001-0000-0000-0000-000000000003','dc100001-0000-0000-0000-000000000009','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:39:57.443'),
('b10a2757-bad2-4fe3-8f08-a550db488702','82df2b81-ce19-4760-b205-cf8abc114efe','dc100001-0000-0000-0000-000000000005','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('4224d06d-5e4d-4aa7-ad73-a64597525d0f','ca72516a-3035-4272-8452-5c0704712b0d','dc100001-0000-0000-0000-000000000017','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('a46b16a5-761b-47e9-8986-a75f3c911cfc','23044873-faff-4710-aa90-a36099ade0ff','dc100001-0000-0000-0000-000000000010','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('b97e8c0e-bcc3-40a6-a224-a97b4e003a7e','c0020001-0000-0000-0000-000000000005','dc100001-0000-0000-0000-000000000004','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:39:57.436'),
('a76c0190-91e7-4806-a42a-ac8dbb1b298e','c0070001-0000-0000-0000-000000000005','dc100001-0000-0000-0000-000000000016','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:39:57.453'),
('1d137e00-dc2f-44e8-8505-ae0cf51b02fc','9e1e690f-bf76-43f1-ab07-44e3aac48aa9','dc100001-0000-0000-0000-000000000003','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('c1746620-0fb9-468b-b47a-ae68b694ecde','d49a1f85-721d-479a-824a-791621b666be','dc100001-0000-0000-0000-000000000008','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('d4059767-ccf9-442c-b029-aecd3e9b660f','6565fc71-03ed-4bbc-b741-0d483368e6d1','dc100001-0000-0000-0000-000000000012','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('be9e9da6-ed97-40c2-9783-b1478180e53d','24dfceb4-516d-4929-b263-0c1b62a9275b','dc100001-0000-0000-0000-000000000018','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('104bac41-e642-4fc8-a59d-b167512294a5','e3f1c60d-ce66-4b3b-acd5-ada29f18f9be','dc100001-0000-0000-0000-000000000010','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('cdbc1c61-e556-4675-87f0-b3e4f6b57713','ede33b1c-a357-4dc5-b6cd-8620e7a11ece','dc100001-0000-0000-0000-000000000003','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('91f778d1-470f-4bd4-938c-b54131fcd4a0','b83894c5-bfff-41c7-9312-7b0dd1dcd1af','dc100001-0000-0000-0000-000000000008','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('b1c5b626-95b2-4b3d-a73c-b6b896504ff7','2616b206-787a-4a53-9a13-85001582c72e','dc100001-0000-0000-0000-000000000018','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('0a6bc223-ddd3-4401-af85-b814cf351fb8','1029af25-c609-4403-ab01-1bdd6173a2f6','dc100001-0000-0000-0000-000000000001','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('9c9c5d0a-a64e-4113-ad99-bbb8fb2029ce','21b2d80d-98ca-4ea3-8d86-b36272a12f95','dc100001-0000-0000-0000-000000000011','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('b64b135c-d5f4-43c9-bb05-bed1d8367f61','c0010001-0000-0000-0000-000000000006','dc100001-0000-0000-0000-000000000002','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:39:57.433'),
('ddb99bfb-ecee-40a5-a01b-c197f13989ea','c0030001-0000-0000-0000-000000000005','dc100001-0000-0000-0000-000000000007','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:39:57.443'),
('68dfa304-07aa-4a99-9806-c3b0d7e117e2','c0050001-0000-0000-0000-000000000005','dc100001-0000-0000-0000-000000000010','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:39:57.443'),
('fd336f32-6d23-4bf1-8b93-c3b6980dc5a8','7d87dc0f-47b5-4308-a9de-e75fbfbd3844','dc100001-0000-0000-0000-000000000013','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('c6714c7e-e322-4778-a79b-c4871fc98012','947c6dc3-658d-4411-a9a1-ac56e57457ac','dc100001-0000-0000-0000-000000000014','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('95895526-3f04-4286-921e-c54ebfdda9ad','7063542d-09c9-4528-9321-d440971992f7','dc100001-0000-0000-0000-000000000017','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('e3e7331c-a9e4-4cb4-8bc9-c5be1be2ef3c','c0020001-0000-0000-0000-000000000004','dc100001-0000-0000-0000-000000000004','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:39:57.436'),
('80049bf3-7e46-428a-827a-c6d787838d95','e5a0a915-443c-423a-8a54-2d0c16efaacc','2626b7ec-71f5-4399-d3e6-5aa547fc7bd9','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('39a38def-be9f-47ad-98af-c8e552f2ab73','69841629-27b1-4106-96bf-ad0eab4e2833','dc100001-0000-0000-0000-000000000001','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('93da68fb-b31e-45fe-aa36-c98a84e93076','c0030001-0000-0000-0000-000000000006','dc100001-0000-0000-0000-000000000007','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:39:57.443'),
('fd7fdf70-1fcf-44e8-9718-ca26e271bb93','a352a788-b8b6-4057-b72d-797883f2f349','dc100001-0000-0000-0000-000000000002','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('53e1fb8a-280a-4869-86a9-cc7e399cfa10','4dae1257-b9e6-4b87-ac22-bbf2efae0aa6','dc100001-0000-0000-0000-000000000015','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('b5b70293-0ca4-4a4b-bb0a-cd6b667bbb7c','eee1ed4d-43d6-4df8-af52-138e5ca46957','dc100001-0000-0000-0000-000000000002','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('d4155a92-efe6-496f-bbe3-cf27985e71d7','241bf23c-c6f0-4eaa-8f26-04f323b93c47','dc100001-0000-0000-0000-000000000005','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('c0c57a32-c574-4c1c-8933-cfa8dd37295b','11f0882c-ae9a-4b64-928b-698e03f6433a','dc100001-0000-0000-0000-000000000006','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('d8849660-3ff3-407a-8263-d463c0c959b2','cfd0ed0b-3753-4ce6-bb08-66d558019165','dc100001-0000-0000-0000-000000000016','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('8e2a8eef-7b23-4f92-b3e5-d508fb7f5a85','3a2da7be-802e-4514-bb1f-bcc4b95b03f3','dc100001-0000-0000-0000-000000000009','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('4ce4f33c-04d2-4209-99c6-d6de7a7f7c33','c0020001-0000-0000-0000-000000000001','dc100001-0000-0000-0000-000000000004','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:39:57.436'),
('a2229798-b711-4575-9468-d94049984e4c','aa3bbf8b-17f4-45db-90d4-97c93cdbda57','dc100001-0000-0000-0000-000000000007','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('34096c26-35a1-4caa-a7a6-d9e5cf2759ca','c0060001-0000-0000-0000-000000000002','dc100001-0000-0000-0000-000000000012','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:39:57.453'),
('a1b37385-30ec-4727-abde-da063f812a51','869cf256-e07a-48a0-b9f5-81c20a71d968','e5492adb-8b6f-4334-bb3e-e0e8938e7742','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('36f8477b-e5c9-4887-98ad-da2e3a807268','5d82dee9-7dcc-4376-a433-c7754bba9df8','dc100001-0000-0000-0000-000000000008','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('0a50e444-088d-4d2f-8bc2-ddc2bc9acafc','98fd3450-5ffc-4079-9f5c-c935aa9bb6ea','d269bbce-78cf-fb2a-e755-b32ab962f46b','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('1fa4d576-4468-4731-959d-dfd0816ec63e','e3be6bff-a54c-4d8a-8496-ea02773dd551','dc100001-0000-0000-0000-000000000011','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('e74bb7ad-af93-44a9-a0a5-e0f55c7a8069','6bc49248-b494-4ac5-bcad-6d74418343d5','1fbcad55-0672-1b91-73bd-a3c755897d4e','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('f878d0a3-226e-4f67-bfbd-e2dbb458147f','7efd5919-8184-4103-89b1-f339f585809e','dc100001-0000-0000-0000-000000000002','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('cbd83ed9-b375-48d1-af21-e35177d0bc0b','5bcadc37-9022-4108-b601-57347154ad27','dc100001-0000-0000-0000-000000000005','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('0bd19dfc-9790-4b2b-a3b6-e3ba3cbe2f57','cc7d66c5-57cf-467e-9ea8-a2f584b13a4c','dc100001-0000-0000-0000-000000000010','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('f8d0276a-9c3b-47c6-93ff-e42d78853fb0','741fc130-b89a-4b60-96a0-05953ff7cf83','dc100001-0000-0000-0000-000000000006','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('2597d1d5-615e-4bc2-8613-e4f972e7d99d','c0050001-0000-0000-0000-000000000002','dc100001-0000-0000-0000-000000000009','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:39:57.443'),
('5603a228-a9ce-43fa-9679-e6505ede3d64','379f69cd-2430-466d-b239-b170dd160c40','dc100001-0000-0000-0000-000000000010','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('70e75eef-de5f-45cd-b255-e752224488ad','5fb05b53-efbe-431c-b530-a2ef778d0840','dc100001-0000-0000-0000-000000000017','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('62b663ba-94e1-408d-9927-e82658a87526','5c0eef9c-f526-4fcb-a3cc-3c035506ed80','dc100001-0000-0000-0000-000000000013','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('906f2010-580e-4c67-a233-e925649cd0df','c0020001-0000-0000-0000-000000000007','dc100001-0000-0000-0000-000000000005','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:39:57.436'),
('49c3c201-d949-4177-8dc7-eae496e34f6c','5e2a88c7-d4a1-495f-a3d2-482223350b2e','dc100001-0000-0000-0000-000000000001','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('a6b939a3-2a7d-4756-89df-ec334d227865','b0020001-0000-0000-0000-000000000011','d0d0efc2-22e4-46b8-b5c6-a14e7f377d2c','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('1bf2ba32-a45f-4889-a63e-ec65cedf5cda','b0020001-0000-0000-0000-000000000009','d269bbce-78cf-fb2a-e755-b32ab962f46b','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('1e640586-49d3-4ec6-8ede-ed6d004c370e','c0020001-0000-0000-0000-000000000009','dc100001-0000-0000-0000-000000000005','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:39:57.436'),
('fe6cc9ee-f1ea-44e0-9f8d-edb48461deb9','b0020001-0000-0000-0000-000000000010','1fbcad55-0672-1b91-73bd-a3c755897d4e','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('8b74ea34-015a-4975-a019-f0e4a3ebffab','f8fec645-a22b-4e54-98e7-cb713d0e194c','dc100001-0000-0000-0000-000000000013','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('a2cc6165-abcb-4d7d-b862-f1fc51b113df','c0070001-0000-0000-0000-000000000002','dc100001-0000-0000-0000-000000000015','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:39:57.453'),
('153d01fa-62f3-49a8-b80b-f29401fc521f','530f726e-2565-4eed-8960-126a26c9f44b','823713e5-2ae6-8ee6-a922-6877bba70d79','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('2557c69a-bba8-4193-ae77-f3c74b72dedb','c0030001-0000-0000-0000-000000000002','dc100001-0000-0000-0000-000000000006','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:39:57.443'),
('43c8b4f6-6cc5-4cfb-9584-f55f2b50006c','819c09ad-402a-43b6-8175-879c0049ba19','0fac8716-1f0e-cc22-8785-1489058e2029','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('dce892e2-9d8a-4ee7-9fdd-f717d6e85be0','c0060001-0000-0000-0000-000000000006','dc100001-0000-0000-0000-000000000013','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:39:57.453'),
('437ac40c-d1f2-4dbf-bbb2-f7412e7243f3','c3eb502f-cecf-40fb-b988-c0282b872d7e','dc100001-0000-0000-0000-000000000010','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('0d9c1c3b-243b-4858-be35-f8809e399d99','c0010001-0000-0000-0000-000000000008','dc100001-0000-0000-0000-000000000002','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T13:39:57.433'),
('d5c66100-d2cb-4232-830c-fa6754926422','f09983ca-abdd-496f-8b8a-973eabcb9a6e','dc100001-0000-0000-0000-000000000008','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('92841869-2c77-4260-8a4d-fc7502c261e6','a413e956-3d1a-4f79-9266-2fc4ab710082','dc100001-0000-0000-0000-000000000005','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('436d59e9-c4b6-4231-94fa-fdcc723544a5','1a55ff35-85e6-4ba1-b17c-90bdd8c1453d','dc100001-0000-0000-0000-000000000007','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682'),
('56d27eaa-5a44-4930-925e-fdd36496ca12','2bc336ec-7170-46bc-b6f4-94a6c856e8b4','dc100001-0000-0000-0000-000000000004','2026-01-06T00:00:00.000',NULL,N'Asignación periodo 2026-I','1ffa0f6c-91da-4071-9ede-b13267d481b1','2026-12-23T14:31:55.682')
;
INSERT INTO [aca].[Matriculas] ([Id],[EstudianteId],[SeccionId],[Estado],[FechaMatriculaUtc]) VALUES
('1d0bf993-7d8c-4926-90ff-00268e1207b9','8fd3eae2-1875-416f-9747-06bb7b8d87b0','c0060001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('2000c86c-8606-4fd2-ae71-002f79cf6562','c66a0377-8499-41b0-9957-8fe7a43a18b6','c0020001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('68d08ab1-54e6-4120-bb53-004268255ff1','a43e08e6-42e1-457c-989d-eb3ade465e1e','e3be6bff-a54c-4d8a-8496-ea02773dd551',N'Activa','2026-12-23T14:31:55.067'),
('c6005882-1e11-48c1-be40-006d56b58317','6b103a01-8a9d-e27a-e729-cd71157c2a97','98fd3450-5ffc-4079-9f5c-c935aa9bb6ea',N'Activa','2026-12-23T14:31:55.067'),
('2bb17e96-b59a-4cd9-b1e3-008d4554a9cc','96ad81a0-22b8-4012-8352-34c8e1f73f0a','f09983ca-abdd-496f-8b8a-973eabcb9a6e',N'Activa','2026-12-23T14:31:55.067'),
('32adc3e2-ee8d-4164-a2f9-008f025fe129','246eafe2-239f-460f-a079-9b600e55b96f','c0010001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('60ea59b5-c367-4175-b601-00ac70cb4fd6','c179322d-6ffd-465d-8fb3-3a49d7da0022','90bf7d17-4abe-4250-8aae-6a4cfbe04288',N'Activa','2026-12-23T14:31:55.067'),
('0f1be9c2-37c7-4fa9-8e70-00b63c86f95c','90680a89-6c06-4459-b22d-c241a15c292d','c0010001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('2b0dcbfe-2b18-440e-b594-00be9a65206f','d3922825-5461-4360-952c-edb5e2aaea11','c0010001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('f37293db-baaa-4d1a-b875-00ca50898b81','d73bc08c-06db-4ce0-b374-e676fad402b0','ed8ac79e-9474-4b82-a478-2eb095b06b13',N'Activa','2026-12-23T14:31:55.067'),
('95c3adf3-5352-4ec0-b025-00ead2a0602d','e2159c4f-f102-46ab-8b86-7b2be751fe22','c0020001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('461b732b-6b20-44f4-a18d-00f104f75e94','3758fa65-27eb-4700-bd01-5ee280816fc8','c0020001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('1480a66b-9231-4bbe-af46-00f4c4446ec9','41d2a329-2e96-4a9b-857a-0eef24fb9858','c0010001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('96b9a6fd-ede0-4cac-839c-00f939e235bc','4049963b-e25e-419b-9dd9-ac0f532f64c4','947c6dc3-658d-4411-a9a1-ac56e57457ac',N'Activa','2026-12-23T14:31:55.067'),
('ca92be2f-c44c-4180-b7f5-01291f7dbb60','ebc402ac-10a6-4989-9f39-abad2be683c5','c0010001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('4dab76b5-3b0e-4a05-a1d2-0142e9b662a9','252109c1-9e48-457f-bcea-92360ad760b8','d49a1f85-721d-479a-824a-791621b666be',N'Activa','2026-12-23T14:31:55.067'),
('627ead3b-9ae9-48f9-a0db-014322d0c805','c66a0377-8499-41b0-9957-8fe7a43a18b6','ed8ac79e-9474-4b82-a478-2eb095b06b13',N'Activa','2026-12-23T14:31:55.067'),
('334af0ca-6960-4b09-86c6-0152747c4d88','f7ed8694-ab64-42d0-b881-ff33d9b0ac36','c0050001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('11c6a7f7-9288-4766-80d9-0153cc15d3fd','dbffeaf0-c489-4f40-b502-e6d2ec4b815d','a779321a-f271-430e-bb60-dfbefa94bd02',N'Activa','2026-12-23T14:31:55.067'),
('26aeec93-ed3c-4df8-9e2a-016436601760','4ee4e233-f823-4da6-baf8-be04fab4e044','c0010001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('09e26c44-aee1-4a98-83e3-01964727b8d6','52f8e7c5-3242-43cf-ba10-ac3c2ab33f33','1029af25-c609-4403-ab01-1bdd6173a2f6',N'Activa','2026-12-23T14:31:55.067'),
('6ac75ae7-43a3-4c1a-aaaa-01bddff785f2','51d2bb5b-ed91-e4f9-3e03-9a387c8481db','46d0564c-f2e7-4e7c-a4ec-82321ff02861',N'Activa','2026-12-23T14:31:55.067'),
('c3f78baf-baa5-443a-b3b6-01dd80d86724','d46995f6-fcea-4b23-a251-9f6c7e2a6fcf','2bc336ec-7170-46bc-b6f4-94a6c856e8b4',N'Activa','2026-12-23T14:31:55.067'),
('d0ac9932-5ef8-41a3-90c6-01f256dc5bf0','75275d84-b8d7-dc53-e746-568e12d291d0','444aca47-67ca-4d06-a2ee-98764a86aa3a',N'Activa','2026-12-23T14:31:55.067'),
('5d75662a-78ab-4749-89b7-01f7fbc11d70','30335619-eb45-4e4d-8406-cb7506811ce0','c0060001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('31c2cec3-e8f2-4f74-89d5-020845d42e0f','52341011-2a40-c95e-de6a-13b36a955f9c','ec611e93-b251-4777-8a4a-7f8dba649e21',N'Activa','2026-12-23T14:31:55.067'),
('9b76e15e-0804-416f-83e3-020d37308fec','90680a89-6c06-4459-b22d-c241a15c292d','1029af25-c609-4403-ab01-1bdd6173a2f6',N'Activa','2026-12-23T14:31:55.067'),
('7c307fea-34f4-476f-a94e-023765ae5d56','9973337b-7e2a-4f1b-b6c6-4ba991c38f8f','c0070001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('2c410d2c-40c7-46a4-b38e-025f5ecae438','33628ca9-9227-4acb-a362-e3fa644f0b03','c0020001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('a8f05c86-78c1-42ed-b383-0267be42bae6','371f1267-41bd-4667-8f52-7589b6f3c8f5','d7919b78-5505-446d-b710-7418b3c71122',N'Activa','2026-12-23T14:31:55.067'),
('80417c59-bd37-41e9-800e-0285fd77018e','e1b20322-a39a-4fad-b0d7-ce086fa2a887','c0060001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('783f9e20-88a1-443b-bb14-029f576edc9f','a88a52ac-59f5-4021-8f15-ab77e46d7a1c','d2214227-a5b1-4bc6-8547-2c4c07f282bf',N'Activa','2026-12-23T14:31:55.067'),
('0fccdc61-a665-4cbd-9372-02b42bb24189','8a06e765-4fce-400a-9aa2-dbef18dd8847','2de9ff74-8edc-49a7-90d9-e9e0db5e36fb',N'Activa','2026-12-23T14:31:55.067'),
('a9483777-ef04-416a-94d5-02dc869baadc','d46995f6-fcea-4b23-a251-9f6c7e2a6fcf','241bf23c-c6f0-4eaa-8f26-04f323b93c47',N'Activa','2026-12-23T14:31:55.067'),
('9ced082c-4233-4ada-be40-02f77ff7c526','0daebe7f-43ee-444b-8465-c78414dadf07','c0050001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('69cabbd1-4d50-4a4e-a9d1-0304b804e332','74b39207-e54a-4645-a7db-f2f05b43155f','c0050001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('e9498a3b-c8cd-470d-8638-03054179ff68','779cfc42-52a6-4d82-a7c9-195bd0ab5bee','82df2b81-ce19-4760-b205-cf8abc114efe',N'Activa','2026-12-23T14:31:55.067'),
('74a32f96-9987-42d9-8197-0310b1ef8ac7','8fd3eae2-1875-416f-9747-06bb7b8d87b0','c0060001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('fbabff4f-075f-4da0-9af7-03113a39b1c4','581b7b13-adfe-4482-ad61-2f6be6583548','11f0882c-ae9a-4b64-928b-698e03f6433a',N'Activa','2026-12-23T14:31:55.067'),
('a99d15e7-8252-4ce9-afea-0320c8f21b6e','e2159c4f-f102-46ab-8b86-7b2be751fe22','dc169575-5827-4609-9916-87fe7e632ade',N'Activa','2026-12-23T14:31:55.067'),
('ef2b265f-37fb-4c65-9355-0351467c62b1','54b5e538-8ef1-43f2-bc0b-7084ef3461d7','cfd0ed0b-3753-4ce6-bb08-66d558019165',N'Activa','2026-12-23T14:31:55.067'),
('d652016e-b89d-44b1-9f56-0379133ab595','aa3e2733-664b-4114-be12-879dd786f0cd','f8fec645-a22b-4e54-98e7-cb713d0e194c',N'Activa','2026-12-23T14:31:55.067'),
('1e587c2f-12de-4945-8469-039db3385c89','74b39207-e54a-4645-a7db-f2f05b43155f','3a2da7be-802e-4514-bb1f-bcc4b95b03f3',N'Activa','2026-12-23T14:31:55.067'),
('1f7ed457-8816-4666-9746-03a089328cdd','bb49a37e-afc4-3a56-77cc-96370950c9a2','b0020001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('6727b58a-d82a-4702-a34d-03a85045922c','e1b20322-a39a-4fad-b0d7-ce086fa2a887','c0060001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('59ad066c-8147-44d6-a810-03b62da07359','ca6f1672-e348-cbbf-36cc-40dbf6a55051','b0020001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('e4f88223-ba2e-42fb-9222-03d756acc04f','90680a89-6c06-4459-b22d-c241a15c292d','c0010001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('aaa94ff7-25f1-4a30-92f1-03fd566d6cf1','252109c1-9e48-457f-bcea-92360ad760b8','b83894c5-bfff-41c7-9312-7b0dd1dcd1af',N'Activa','2026-12-23T14:31:55.067'),
('acd10d15-bdc2-471b-8adf-03ff07cc8ed7','b0eaf055-f890-4d0c-9cca-acbb6d70bfcf','a0e4fac5-32b9-4366-bbd9-fc0cd4ad3732',N'Activa','2026-12-23T14:31:55.067'),
('f1daa0cf-6911-40c3-8343-0402fc386daf','d46995f6-fcea-4b23-a251-9f6c7e2a6fcf','ed8ac79e-9474-4b82-a478-2eb095b06b13',N'Activa','2026-12-23T14:31:55.067'),
('613f20e1-54d9-4686-bc66-0411590450cd','46a8dd16-8b84-405c-821f-379080ced578','c0010001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('3f752af4-7967-43cc-99b5-0418777afc3d','cc030b92-9c8b-4e29-93fc-bc495b06447e','c0030001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('c490fb1a-c01f-4383-91e1-0423c67e1a57','dcb01fc2-513e-43f5-b800-42a8abcec769','c0020001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('4057e42b-090e-4625-ac52-0443159c7198','0dc7865a-b3cb-4915-b952-edff4cae9e24','5b1b8234-ec00-49cf-88e7-b97e333b7506',N'Activa','2026-12-23T14:31:55.067'),
('d27981b4-b3f4-441f-9d82-044c805e0e19','526e22ba-ac7c-402a-af04-0cde97f3e6c3','c0050001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('30a56842-b084-4959-b580-047bb963577c','1240f2ec-b0a2-43d8-ac7c-132b0d98ec54','379f69cd-2430-466d-b239-b170dd160c40',N'Activa','2026-12-23T14:31:55.067'),
('3f591e23-d99d-48f5-8c24-04cfc86cd7fd','2f301a64-a908-40dc-a7c2-da9c0463262e','c0010001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('e4730e46-e468-4bfa-9f9f-04da4d6fdad0','0baea420-f0c0-aae1-7b49-132e8be7cb25','1989f07c-aef2-4eda-b98a-7562984acb46',N'Activa','2026-12-23T14:31:55.067'),
('242dc565-7725-43a5-9e07-04ec77777fdb','3ffc4e6f-0485-4fa4-9aec-2acd9fddcfa9','24dfceb4-516d-4929-b263-0c1b62a9275b',N'Activa','2026-12-23T14:31:55.067'),
('c75231fe-d89a-4dbe-8e11-050beb6816c5','acc0b633-c1a2-4b58-8f0b-1b1a5ec420c3','88bc2a18-6331-4545-adc5-5083fb7b86ec',N'Activa','2026-12-23T14:31:55.067'),
('6646e122-869a-49c3-b053-052cf3548bad','33628ca9-9227-4acb-a362-e3fa644f0b03','241bf23c-c6f0-4eaa-8f26-04f323b93c47',N'Activa','2026-12-23T14:31:55.067'),
('8a37dc68-d24d-432d-8440-05357092a219','676d15ee-52e5-fa34-1e4c-22defa78de46','b0020001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('6cebcc2a-d595-4498-96a6-053f862d7435','7926db74-3b17-4521-a553-3590e5488988','a779321a-f271-430e-bb60-dfbefa94bd02',N'Activa','2026-12-23T14:31:55.067'),
('8ca9c8e7-723e-40ce-878b-05491e91f1e6','1cdb9514-7f11-41e7-a106-bb79d92c6d1e','241bf23c-c6f0-4eaa-8f26-04f323b93c47',N'Activa','2026-12-23T14:31:55.067'),
('8e68470b-878d-4ab6-bf00-054e47ebbd8a','75275d84-b8d7-dc53-e746-568e12d291d0','741fc130-b89a-4b60-96a0-05953ff7cf83',N'Activa','2026-12-23T14:31:55.067'),
('ba8173f6-9024-4c0a-b965-05544da4f44c','fde1bc01-2694-4f96-844f-c1f16d238b85','93318cda-351d-4196-a260-70e889d51276',N'Activa','2026-12-23T14:31:55.067'),
('8948a1ec-ec5e-4b1b-8902-05790ef2a985','21b6bbc7-a99c-4671-8da3-992ba17a2b5d','ede33b1c-a357-4dc5-b6cd-8620e7a11ece',N'Activa','2026-12-23T14:31:55.067'),
('76a6dcbe-6538-421e-8c88-057be118af15','d73bc08c-06db-4ce0-b374-e676fad402b0','c0020001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('b0e52fc1-c3e0-4fb8-8f90-058039623cab','252109c1-9e48-457f-bcea-92360ad760b8','a779321a-f271-430e-bb60-dfbefa94bd02',N'Activa','2026-12-23T14:31:55.067'),
('5ef7ccb5-8d6e-412e-a374-0580700d02f3','95ae7f78-1090-490d-bd20-31f38427d8f1','c0020001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('f3f1f7f9-46cf-4163-b05d-058ab2b3fcd8','f7ed8694-ab64-42d0-b881-ff33d9b0ac36','c0050001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('49ce8fe5-7034-4a24-a6c9-058e98e25ebd','a8d88bdb-8ca5-4ae8-a870-52b24ada1158','2bc336ec-7170-46bc-b6f4-94a6c856e8b4',N'Activa','2026-12-23T14:31:55.067'),
('95e636fd-0ebc-4573-b34a-0591274dccd7','33628ca9-9227-4acb-a362-e3fa644f0b03','ed8ac79e-9474-4b82-a478-2eb095b06b13',N'Activa','2026-12-23T14:31:55.067'),
('82bf755f-4f3d-41e7-bd1a-05be61be131c','bf939368-3eef-4041-88dd-a88a84f83591','f8fec645-a22b-4e54-98e7-cb713d0e194c',N'Activa','2026-12-23T14:31:55.067'),
('d7b3617e-4f38-4d8a-9d2c-05d53c95cbd0','51d2bb5b-ed91-e4f9-3e03-9a387c8481db','e5a0a915-443c-423a-8a54-2d0c16efaacc',N'Activa','2026-12-23T14:31:55.067'),
('04f83496-d25f-45e9-9f1f-05dbba1d6cad','b0eaf055-f890-4d0c-9cca-acbb6d70bfcf','4ccb4255-dcdf-448e-9985-10b1fa8b1a53',N'Activa','2026-12-23T14:31:55.067'),
('372de164-24c0-4665-92b6-05ef8425a328','3ffc4e6f-0485-4fa4-9aec-2acd9fddcfa9','a25bf876-cb5d-4f56-9033-1abc8b196c46',N'Activa','2026-12-23T14:31:55.067'),
('825ecbfa-d1a7-4c22-97a7-05fa9845209b','aa3e2733-664b-4114-be12-879dd786f0cd','c0060001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('cf8560bb-d565-4d35-b386-063b53bfce96','6fba10b1-3bc8-480a-9a3e-d78c3927e1b3','88939ecd-7b36-4815-9a1d-f87d805c3236',N'Activa','2026-12-23T14:31:55.067'),
('f18df262-aeab-4885-a656-06534963c463','2e836eb2-04c4-f662-5b3e-d1e8ba5b6791','b0020001-0000-0000-0000-000000000008',N'Activa','2026-12-23T14:31:55.067'),
('bf328d7d-efe7-4dc3-a403-0656a4cf3501','c3d13ca1-8931-4cfe-997a-5f908cc507a6','c0020001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('cd930214-37af-462a-805a-0660043c9ee7','4a574336-3d5b-a24d-97e4-482a0a66bb7d','530f726e-2565-4eed-8960-126a26c9f44b',N'Activa','2026-12-23T14:31:55.067'),
('56c5bcb6-f292-4a23-9278-0663d0f3dcde','c58347d2-3e81-4ba8-b0ae-c2061e938663','a25bf876-cb5d-4f56-9033-1abc8b196c46',N'Activa','2026-12-23T14:31:55.067'),
('b1eb2fef-7403-4497-bd09-06771e83ff8c','4f51d84e-cea7-49a3-8738-7acc694f5811','dbe34262-771a-4807-a417-0657eb66fd6b',N'Activa','2026-12-23T14:31:55.067'),
('bff8c934-a931-4538-a235-0696cd6f09f5','6bd30820-7f2c-7ad5-12c1-612676b9d7b8','b0020001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('31595c39-8c04-4f1f-89ad-06a1ce44b95d','252109c1-9e48-457f-bcea-92360ad760b8','5bc41480-0156-407e-8e19-8c51128f58d6',N'Activa','2026-12-23T14:31:55.067'),
('16685bbf-8ba6-488b-ad32-06b651f8f101','4f51d84e-cea7-49a3-8738-7acc694f5811','c0010001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('9b37a1fd-b414-45f3-8f47-06f82d6bff42','75275d84-b8d7-dc53-e746-568e12d291d0','b83894c5-bfff-41c7-9312-7b0dd1dcd1af',N'Activa','2026-12-23T14:31:55.067'),
('f5689fd5-f270-45e1-9f8c-0702d3d439c9','8a06e765-4fce-400a-9aa2-dbef18dd8847','4dae1257-b9e6-4b87-ac22-bbf2efae0aa6',N'Activa','2026-12-23T14:31:55.067'),
('c12dc582-01e9-4968-b767-071818f6be9d','c66a0377-8499-41b0-9957-8fe7a43a18b6','c0020001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('87061019-b499-4d8f-9806-0738cdc69b3e','4da6fc7b-fd6f-12d7-5440-027c2aeec1b3','46d0564c-f2e7-4e7c-a4ec-82321ff02861',N'Activa','2026-12-23T14:31:55.067'),
('1e5f8d3b-b9fa-4c38-b73c-078971b9cf69','60503d79-7b3d-4aa9-94a3-70cdad67c945','5bc41480-0156-407e-8e19-8c51128f58d6',N'Activa','2026-12-23T14:31:55.067'),
('0c590056-f182-49ab-8da1-078eb5df4337','6fba10b1-3bc8-480a-9a3e-d78c3927e1b3','1097e28c-4729-4809-ac8f-a231910e6426',N'Activa','2026-12-23T14:31:55.067'),
('2280da99-3e54-4791-a41d-07b0f3e76737','61abf283-884b-43de-b64c-6c3d8577828a','6565fc71-03ed-4bbc-b741-0d483368e6d1',N'Activa','2026-12-23T14:31:55.067'),
('74969957-c555-4386-ad1d-07bf3a5e705b','f008dc4b-33dc-4be8-b8bb-35b630b09f4c','23044873-faff-4710-aa90-a36099ade0ff',N'Activa','2026-12-23T14:31:55.067'),
('f3281a2f-69ce-441a-9f1f-07e1b127a897','b77f87d6-9002-4d09-81e6-047ec8b659fc','cbec1b80-bc8c-4f4d-889a-02ffa985d5ab',N'Activa','2026-12-23T14:31:55.067'),
('93fc2fe3-c0ad-4389-93be-0806c5de4dd1','8fd3eae2-1875-416f-9747-06bb7b8d87b0','1bf03008-cc9c-4d98-9b39-ff4f79e635dc',N'Activa','2026-12-23T14:31:55.067'),
('d801377b-5ae8-4b6b-b463-0834ed004a96','cfaa697f-a1cc-e739-5ff3-d0b1adbfff3a','b0020001-0000-0000-0000-000000000008',N'Activa','2026-12-23T14:31:55.067'),
('0f8d31db-c28a-4183-a4ec-084809d6981d','1831e58c-19f7-45f1-9ca0-93b1f128295d','c0030001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('4117b3d1-c206-4126-a33e-0848eb6ab4d7','21b6bbc7-a99c-4671-8da3-992ba17a2b5d','c0010001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('355fb11c-6acf-49ff-86ec-085a90192b19','9ba9a5fb-c3b8-b2f1-1e78-ce7857bec81c','b0020001-0000-0000-0000-000000000010',N'Activa','2026-12-23T14:31:55.067'),
('b101be2c-ba32-4435-87c8-08757461dbf6','8fd3eae2-1875-416f-9747-06bb7b8d87b0','83e76f4c-77e5-4b5d-be50-a4bfbd7fff33',N'Activa','2026-12-23T14:31:55.067'),
('0a133a0e-7953-4572-b8d3-087f7c5f1542','46a8dd16-8b84-405c-821f-379080ced578','eee1ed4d-43d6-4df8-af52-138e5ca46957',N'Activa','2026-12-23T14:31:55.067'),
('bfff803e-a7ae-42f6-9355-08826455c02f','44c1e2ca-5dab-43e9-913e-b41a867c1337','90bf7d17-4abe-4250-8aae-6a4cfbe04288',N'Activa','2026-12-23T14:31:55.067'),
('d76212d7-6255-40e1-af07-088c56546a2a','4ee4e233-f823-4da6-baf8-be04fab4e044','69841629-27b1-4106-96bf-ad0eab4e2833',N'Activa','2026-12-23T14:31:55.067'),
('b96d51f9-3e11-4149-9707-0897e89d446c','416e8e78-0115-3a92-5072-2cff6b421220','b0020001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('5248bf1e-20fc-4fe4-93e5-08a647e154c6','30335619-eb45-4e4d-8406-cb7506811ce0','c0060001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('43c71c97-66d1-4e73-81ba-08bb229a1713','c3f83ac4-3d04-46de-bc5d-fa8d8b7208b6','c0030001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('dce128ad-bf23-4bf2-b6fc-08bf3de1a102','51d2bb5b-ed91-e4f9-3e03-9a387c8481db','b0020001-0000-0000-0000-000000000009',N'Activa','2026-12-23T14:31:55.067'),
('25479bcb-9846-49cf-a44f-08d153ae6317','a85a8f6f-6b38-9728-0499-34af212a08cf','b0020001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('0dee3b53-1a76-4487-9299-08dec1f0397b','a43e08e6-42e1-457c-989d-eb3ade465e1e','e3f1c60d-ce66-4b3b-acd5-ada29f18f9be',N'Activa','2026-12-23T14:31:55.067'),
('a0688f3b-0a9e-47c3-a074-08ed71323778','dcb01fc2-513e-43f5-b800-42a8abcec769','c275b606-b8f9-4484-8485-800f214fd1f6',N'Activa','2026-12-23T14:31:55.067'),
('e79883be-aeed-42ab-97d0-094228d5956f','f32b447b-e34e-0b56-fccc-e70e86ae614c','1989f07c-aef2-4eda-b98a-7562984acb46',N'Activa','2026-12-23T14:31:55.067'),
('c539dcd9-d99b-4faa-a73c-094cd06226a5','d73bc08c-06db-4ce0-b374-e676fad402b0','5b1b8234-ec00-49cf-88e7-b97e333b7506',N'Activa','2026-12-23T14:31:55.067'),
('fbf3c2d0-3c6f-4237-a921-095ac149a407','f7ed8694-ab64-42d0-b881-ff33d9b0ac36','c0050001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('3bfc9a29-81e3-487a-bc2e-0970cf03aa03','5960d6df-7dfa-4da7-8689-37504d62d1e2','c0020001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('eb541a83-e283-48df-8b15-097714bfa1a7','fe1a8dfb-1962-473e-8247-27434eb3ba23','f09983ca-abdd-496f-8b8a-973eabcb9a6e',N'Activa','2026-12-23T14:31:55.067'),
('8f314e95-c87b-4481-874f-09b039b70d6f','b0eaf055-f890-4d0c-9cca-acbb6d70bfcf','2de9ff74-8edc-49a7-90d9-e9e0db5e36fb',N'Activa','2026-12-23T14:31:55.067'),
('f1baf1a0-d6ae-4dc9-8def-09b8f24d7a08','c66a0377-8499-41b0-9957-8fe7a43a18b6','c0020001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('cef69fc8-2901-4c3c-9131-09c513bdf212','c66a0377-8499-41b0-9957-8fe7a43a18b6','07c0ac10-5fa8-40e9-ab54-ff30892836b2',N'Activa','2026-12-23T14:31:55.067'),
('63f11759-e09b-4ab4-8cec-09d60833ad27','6fba10b1-3bc8-480a-9a3e-d78c3927e1b3','c0060001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('d84c4ee0-30f5-4081-841a-09e288af056f','90680a89-6c06-4459-b22d-c241a15c292d','9e1e690f-bf76-43f1-ab07-44e3aac48aa9',N'Activa','2026-12-23T14:31:55.067'),
('a456bc8b-9541-4f59-bd7a-09e4fe9c8712','90680a89-6c06-4459-b22d-c241a15c292d','eee1ed4d-43d6-4df8-af52-138e5ca46957',N'Activa','2026-12-23T14:31:55.067'),
('8accaaeb-7d30-4a5d-8f87-0a1467d2c665','bf939368-3eef-4041-88dd-a88a84f83591','c0060001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('ad1d5350-106b-4b55-b477-0a3d6b0b1333','05de2cba-6697-4254-9f10-267a1268b590','c0070001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('225c0e9f-b45a-473e-bc7b-0a63e19be1af','f7ed8694-ab64-42d0-b881-ff33d9b0ac36','c0050001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('067265ee-0aef-4b81-86f2-0a640c348174','220deab1-ebd8-4024-9921-2658c894201f','c0030001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('06859063-5cd1-4bf8-bbf6-0a6580680a6f','1240f2ec-b0a2-43d8-ac7c-132b0d98ec54','90bf7d17-4abe-4250-8aae-6a4cfbe04288',N'Activa','2026-12-23T14:31:55.067'),
('0daeedb2-a9db-4294-b50f-0a66e6ec2e47','a8d88bdb-8ca5-4ae8-a870-52b24ada1158','ed8ac79e-9474-4b82-a478-2eb095b06b13',N'Activa','2026-12-23T14:31:55.067'),
('4f6689fd-6dbb-483f-b98c-0a6bfbcfbf63','05de2cba-6697-4254-9f10-267a1268b590','cbec1b80-bc8c-4f4d-889a-02ffa985d5ab',N'Activa','2026-12-23T14:31:55.067'),
('19345ce8-7455-4add-9116-0a8c6326cf1f','4da49369-fc25-4462-9160-585cf0fdf471','c7286322-b0ad-4aa3-b080-811ceb0aad87',N'Activa','2026-12-23T14:31:55.067'),
('700687ec-bade-4c95-8c7f-0aa8e6357a3b','78da8455-79d6-4f7b-8d45-c0e0947e0fea','20343bcb-78f9-4151-923d-56049f795e32',N'Activa','2026-12-23T14:31:55.067'),
('fac7519f-c693-49a8-b041-0ac7b5afeb19','ce37ed95-3be9-4eec-92e9-a03933f8d4e0','74007985-7ffe-4d00-99a0-999d3129f69d',N'Activa','2026-12-23T14:31:55.067'),
('3f6f5ec9-2251-4273-ac40-0ade56dd7d57','96ad81a0-22b8-4012-8352-34c8e1f73f0a','c0030001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('52385c2c-2cca-4e83-a458-0adf42734e84','a85a8f6f-6b38-9728-0499-34af212a08cf','b0020001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('89323d11-5b61-4301-8212-0ae32a920b84','95ae7f78-1090-490d-bd20-31f38427d8f1','727e7150-4ade-4a25-870e-62af6ba50f52',N'Activa','2026-12-23T14:31:55.067'),
('b62fc166-f7fc-4639-9d77-0aef5a5b317e','78da8455-79d6-4f7b-8d45-c0e0947e0fea','3a2da7be-802e-4514-bb1f-bcc4b95b03f3',N'Activa','2026-12-23T14:31:55.067'),
('c1891b5e-b354-46b3-9295-0b28d8def892','2d780848-6cf2-41a3-adf6-389d65c3fb9a','c0010001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('b0357fe9-478e-443d-8cfe-0b322f8c1d36','c58347d2-3e81-4ba8-b0ae-c2061e938663','c0070001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('ee6fcad1-30cd-4dc6-a32d-0b3af3c92d06','46a8dd16-8b84-405c-821f-379080ced578','69841629-27b1-4106-96bf-ad0eab4e2833',N'Activa','2026-12-23T14:31:55.067'),
('428860c7-b6aa-4f52-ba2b-0b737dd3fc65','e6f1671b-9d3e-43e7-b925-943ceff8bf02','c0070001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('dd7814f9-53a8-42ee-b396-0b81224abb02','d7a297f3-4359-4431-a13b-2fedce35768a','c0020001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('7a04aee2-acb4-44d8-be0f-0bc515339719','246eafe2-239f-460f-a079-9b600e55b96f','a352a788-b8b6-4057-b72d-797883f2f349',N'Activa','2026-12-23T14:31:55.067'),
('fab6d6b3-5140-4c6b-a4be-0bccff9b0780','3ffc4e6f-0485-4fa4-9aec-2acd9fddcfa9','c0070001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('3a4c7829-e900-4b38-bc89-0c069892aedd','2452516d-5d24-4d9d-8299-ed8b2ab6fe86','c0010001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('6ab6ce36-ffd6-4952-b5fd-0c0cc99045e0','60503d79-7b3d-4aa9-94a3-70cdad67c945','74007985-7ffe-4d00-99a0-999d3129f69d',N'Activa','2026-12-23T14:31:55.067'),
('d9bcbdb2-08fa-4a59-a153-0c1a945d84ed','1777ce92-7fda-1005-8a15-544fe948adac','b0020001-0000-0000-0000-000000000012',N'Activa','2026-12-23T14:31:55.067'),
('d8410fb4-5747-43a0-8835-0c30cd9c9692','60503d79-7b3d-4aa9-94a3-70cdad67c945','c0030001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('61430da3-b6b0-4ab5-9ff7-0c45e22bee9e','bb49a37e-afc4-3a56-77cc-96370950c9a2','e5a0a915-443c-423a-8a54-2d0c16efaacc',N'Activa','2026-12-23T14:31:55.067'),
('d797dddc-3fbe-4e3d-9712-0c51ba459a8e','a43e08e6-42e1-457c-989d-eb3ade465e1e','c0050001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('d1808cf8-224e-4e42-8472-0c7664bd4e77','2e836eb2-04c4-f662-5b3e-d1e8ba5b6791','b0020001-0000-0000-0000-000000000010',N'Activa','2026-12-23T14:31:55.067'),
('110b1845-c39d-452a-b9fd-0c7b83880545','54b5e538-8ef1-43f2-bc0b-7084ef3461d7','2de9ff74-8edc-49a7-90d9-e9e0db5e36fb',N'Activa','2026-12-23T14:31:55.067'),
('6a4ac93e-a215-4004-9bf2-0c82ec097f8b','91ffb70e-9cad-435c-9878-5a1c35bf239b','c7286322-b0ad-4aa3-b080-811ceb0aad87',N'Activa','2026-12-23T14:31:55.067'),
('b07ab143-6d3e-4684-ba62-0c8f52204b80','b2e7a95f-2f08-4e81-ab75-8eb1577676ae','c0070001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('7340f8a9-879a-464f-9bbf-0c964c209d33','4ee4e233-f823-4da6-baf8-be04fab4e044','eee1ed4d-43d6-4df8-af52-138e5ca46957',N'Activa','2026-12-23T14:31:55.067'),
('99c070d8-5776-449d-a756-0ccce8bf97c7','bb49a37e-afc4-3a56-77cc-96370950c9a2','b0020001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('e28433c6-16d3-4570-beee-0cd45919fd6c','a85a8f6f-6b38-9728-0499-34af212a08cf','97b82d1d-0f0c-4793-b771-7cb801ba66b4',N'Activa','2026-12-23T14:31:55.067'),
('66cbcc64-166f-44c8-97bb-0ce7bdfa7222','6bd30820-7f2c-7ad5-12c1-612676b9d7b8','b0020001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('67adc6e9-eadc-496a-8801-0cf3466d4a1c','d897f1b8-a9ef-487a-8a3a-0f5316e203a9','5d82dee9-7dcc-4376-a433-c7754bba9df8',N'Activa','2026-12-23T14:31:55.067'),
('5c04046f-4099-47be-8902-0cf5ddfb451b','60e51452-d234-47de-a202-5ca2d19556c4','6f34fe27-3a93-4693-b2ae-489b5633902b',N'Activa','2026-12-23T14:31:55.067'),
('098c51f0-25b1-43ba-8a21-0d4816699e2b','cc030b92-9c8b-4e29-93fc-bc495b06447e','c0030001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('93f163ce-b260-4002-9e79-0d498e93c443','d9ce63ee-ffa6-4408-8225-04cb009cd34e','d49a1f85-721d-479a-824a-791621b666be',N'Activa','2026-12-23T14:31:55.067'),
('1507fa7e-e5cc-4e1c-9112-0d5571bc3fc4','4f51d84e-cea7-49a3-8738-7acc694f5811','69841629-27b1-4106-96bf-ad0eab4e2833',N'Activa','2026-12-23T14:31:55.067'),
('eeabc752-cca6-4ce7-964f-0d8af2d15089','5626d32c-dfce-429f-b922-176d0f7ed253','c0070001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('65a918c8-ede6-4fb4-be8f-0d958df7de9d','6b103a01-8a9d-e27a-e729-cd71157c2a97','e5a0a915-443c-423a-8a54-2d0c16efaacc',N'Activa','2026-12-23T14:31:55.067'),
('cd13a4e6-5e0c-40b2-bd85-0dcdc7a6523b','f008dc4b-33dc-4be8-b8bb-35b630b09f4c','c0050001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('60ae506a-1dcd-43e6-a624-0df4462edde1','52341011-2a40-c95e-de6a-13b36a955f9c','b0020001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('1585d499-aa58-41a2-8ae7-0e151fe61e7b','676d15ee-52e5-fa34-1e4c-22defa78de46','b0020001-0000-0000-0000-000000000011',N'Activa','2026-12-23T14:31:55.067'),
('317817b2-9415-44e2-8bb2-0e1cde5d3135','4a574336-3d5b-a24d-97e4-482a0a66bb7d','b0020001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('128d9e51-adb6-4fc2-852e-0e1e4231dca6','59a94d45-4a94-4e5a-b905-52265341789b','5d82dee9-7dcc-4376-a433-c7754bba9df8',N'Activa','2026-12-23T14:31:55.067'),
('5b0259ae-6774-4090-a3bc-0e395d47a9de','78da8455-79d6-4f7b-8d45-c0e0947e0fea','2d4d339b-dd50-4e76-8d4c-b3f1154a506a',N'Activa','2026-12-23T14:31:55.067'),
('ab6045d9-d8dd-44ee-944a-0e5e574a5a68','1240f2ec-b0a2-43d8-ac7c-132b0d98ec54','21b2d80d-98ca-4ea3-8d86-b36272a12f95',N'Activa','2026-12-23T14:31:55.067'),
('04988dc3-9d9d-4f21-b21a-0e65ec5692c4','f7ed8694-ab64-42d0-b881-ff33d9b0ac36','cc7d66c5-57cf-467e-9ea8-a2f584b13a4c',N'Activa','2026-12-23T14:31:55.067'),
('f9046f6b-863c-4409-b3ee-0ea977516d9c','ebc402ac-10a6-4989-9f39-abad2be683c5','c0010001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('578a31d8-004c-47fd-8292-0ec97cd5587c','61abf283-884b-43de-b64c-6c3d8577828a','647f012f-3ead-441a-b308-4a319d8b1dc8',N'Activa','2026-12-23T14:31:55.067'),
('907ad9a7-1044-470f-9f1e-0ee78413219a','6b103a01-8a9d-e27a-e729-cd71157c2a97','869cf256-e07a-48a0-b9f5-81c20a71d968',N'Activa','2026-12-23T14:31:55.067'),
('a61081a9-96db-48db-a4b6-0ef2ac5e389f','252109c1-9e48-457f-bcea-92360ad760b8','15e92930-bebc-4a64-aad3-0c93a962f64f',N'Activa','2026-12-23T14:31:55.067'),
('ed73eb16-f423-40a6-b304-0ef7607ce0d4','4ee4e233-f823-4da6-baf8-be04fab4e044','c0010001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('5657e825-63b3-4247-9217-0f1e170fc2a8','0913bd68-707d-4a4f-9f4a-6b2544d57259','5b1b8234-ec00-49cf-88e7-b97e333b7506',N'Activa','2026-12-23T14:31:55.067'),
('c4dd2826-2465-468f-8065-0f1ed2006a96','dcb01fc2-513e-43f5-b800-42a8abcec769','82df2b81-ce19-4760-b205-cf8abc114efe',N'Activa','2026-12-23T14:31:55.067'),
('3782001f-eb99-445e-8cc5-0f206b0aa9aa','e2159c4f-f102-46ab-8b86-7b2be751fe22','07c0ac10-5fa8-40e9-ab54-ff30892836b2',N'Activa','2026-12-23T14:31:55.067'),
('9bae5efe-d3b8-4359-8396-0f393bc80117','f008dc4b-33dc-4be8-b8bb-35b630b09f4c','e3f1c60d-ce66-4b3b-acd5-ada29f18f9be',N'Activa','2026-12-23T14:31:55.067'),
('f98b2707-3b6a-44ce-a0ba-0f4f6bd2bdae','4ee4e233-f823-4da6-baf8-be04fab4e044','c0010001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('d7863039-ab16-4015-92cc-0f4f761490fd','9d3249fb-e5ab-46c0-867c-370b0ec2e067','647f012f-3ead-441a-b308-4a319d8b1dc8',N'Activa','2026-12-23T14:31:55.067'),
('06b47972-8b1d-460d-94f2-0f92bc8dbef8','efb5229e-a95b-4a5d-b35d-27400d805862','15e92930-bebc-4a64-aad3-0c93a962f64f',N'Activa','2026-12-23T14:31:55.067'),
('d767a849-c856-483e-9a92-0f94937e298a','f24b9308-0733-e649-2cad-803487706874','5e2a88c7-d4a1-495f-a3d2-482223350b2e',N'Activa','2026-12-23T14:31:55.067'),
('df1a3f23-b977-4a03-8967-0f94e03df3ee','51d2bb5b-ed91-e4f9-3e03-9a387c8481db','97b82d1d-0f0c-4793-b771-7cb801ba66b4',N'Activa','2026-12-23T14:31:55.067'),
('ab08113d-a616-4057-8b53-0f9c2f9610b9','1fd06cf4-1dfa-430c-b8bf-2201519277cb','3a2da7be-802e-4514-bb1f-bcc4b95b03f3',N'Activa','2026-12-23T14:31:55.067'),
('48ce653d-3ce3-4959-884f-0fa5ba37c338','0dc7865a-b3cb-4915-b952-edff4cae9e24','c275b606-b8f9-4484-8485-800f214fd1f6',N'Activa','2026-12-23T14:31:55.067'),
('bdc81d20-0acd-4bab-b177-0fcac3be2cf9','2452516d-5d24-4d9d-8299-ed8b2ab6fe86','c0010001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('9003532c-c3ba-4e97-a2a8-0fcad6423c35','220deab1-ebd8-4024-9921-2658c894201f','11f0882c-ae9a-4b64-928b-698e03f6433a',N'Activa','2026-12-23T14:31:55.067'),
('0d48b04d-a13a-44b1-8e64-0fd5441f644f','c58347d2-3e81-4ba8-b0ae-c2061e938663','c7286322-b0ad-4aa3-b080-811ceb0aad87',N'Activa','2026-12-23T14:31:55.067'),
('7a9e50fe-4aca-4e95-a911-0ff7b10f571f','d73bc08c-06db-4ce0-b374-e676fad402b0','241bf23c-c6f0-4eaa-8f26-04f323b93c47',N'Activa','2026-12-23T14:31:55.067'),
('68f946f3-2609-4009-ae0d-102f8c18a9ed','dcb01fc2-513e-43f5-b800-42a8abcec769','a413e956-3d1a-4f79-9266-2fc4ab710082',N'Activa','2026-12-23T14:31:55.067'),
('c24a534e-4e31-48e8-8d91-10492260ee68','c58347d2-3e81-4ba8-b0ae-c2061e938663','a0e4fac5-32b9-4366-bbd9-fc0cd4ad3732',N'Activa','2026-12-23T14:31:55.067'),
('3a91cc73-cb97-446b-8a9a-10494dda181d','371f1267-41bd-4667-8f52-7589b6f3c8f5','7d87dc0f-47b5-4308-a9de-e75fbfbd3844',N'Activa','2026-12-23T14:31:55.067'),
('a3dac1c8-7858-4197-b42d-10541a4e92a7','f24b9308-0733-e649-2cad-803487706874','6630953c-02b5-44f1-beba-58df59279970',N'Activa','2026-12-23T14:31:55.067'),
('12fbb177-ef18-493d-ade5-105a877a1706','21b6bbc7-a99c-4671-8da3-992ba17a2b5d','c0010001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('f23eafb5-2c62-44ce-abab-106e2917479c','52f8e7c5-3242-43cf-ba10-ac3c2ab33f33','c0010001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('89bc19bf-a39d-4123-9d2e-1075a9664144','d897f1b8-a9ef-487a-8a3a-0f5316e203a9','1a55ff35-85e6-4ba1-b17c-90bdd8c1453d',N'Activa','2026-12-23T14:31:55.067'),
('6a33800c-ee94-4e5b-9e5c-1081e1b1c295','80342c16-ff45-4a9b-91f2-b0bbcf82afcf','a352a788-b8b6-4057-b72d-797883f2f349',N'Activa','2026-12-23T14:31:55.067'),
('5b232914-8f57-408f-9563-109eab78c14b','bf939368-3eef-4041-88dd-a88a84f83591','5c0eef9c-f526-4fcb-a3cc-3c035506ed80',N'Activa','2026-12-23T14:31:55.067'),
('073ebeac-0c62-4073-a8bf-10b737d75c47','30335619-eb45-4e4d-8406-cb7506811ce0','c0060001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('e1ae6d56-a276-495b-b502-10c85912415d','d73bc08c-06db-4ce0-b374-e676fad402b0','2bc336ec-7170-46bc-b6f4-94a6c856e8b4',N'Activa','2026-12-23T14:31:55.067'),
('54f46f56-d06d-4be4-9922-10d52e07a456','96ad81a0-22b8-4012-8352-34c8e1f73f0a','74007985-7ffe-4d00-99a0-999d3129f69d',N'Activa','2026-12-23T14:31:55.067'),
('370e0208-fce9-481b-accc-1107328f91eb','e6f1671b-9d3e-43e7-b925-943ceff8bf02','a25bf876-cb5d-4f56-9033-1abc8b196c46',N'Activa','2026-12-23T14:31:55.067'),
('9e69f53a-fe8d-43eb-8540-110fcf7c276e','4049963b-e25e-419b-9dd9-ac0f532f64c4','7d87dc0f-47b5-4308-a9de-e75fbfbd3844',N'Activa','2026-12-23T14:31:55.067'),
('5b552518-586a-4fc3-87ee-1111277c87c9','b0eaf055-f890-4d0c-9cca-acbb6d70bfcf','7063542d-09c9-4528-9321-d440971992f7',N'Activa','2026-12-23T14:31:55.067'),
('83b3dba1-6eb9-4b89-8211-112be8d811d2','96ad81a0-22b8-4012-8352-34c8e1f73f0a','11f0882c-ae9a-4b64-928b-698e03f6433a',N'Activa','2026-12-23T14:31:55.067'),
('6c778b66-d20a-4923-a7ba-112c4733c346','a43e08e6-42e1-457c-989d-eb3ade465e1e','7f6301dc-8ef2-4b05-8f6e-e566ce26f1f9',N'Activa','2026-12-23T14:31:55.067'),
('302f649e-f707-4db8-874a-1174886c9443','60503d79-7b3d-4aa9-94a3-70cdad67c945','43e3a386-c6ee-4362-b059-25a64e6a0822',N'Activa','2026-12-23T14:31:55.067'),
('5b272151-bde3-4211-aa67-117908a48772','cedacf6a-70a6-48b5-a327-061d3282659c','c0050001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('8981487d-f397-40a1-93f6-1181b6159dac','7926db74-3b17-4521-a553-3590e5488988','c0030001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('fe34f2f8-d66f-40a5-a0ee-11a276d9302b','4b6641c5-8aff-0667-f4e3-fabb17f172d9','b0020001-0000-0000-0000-000000000009',N'Activa','2026-12-23T14:31:55.067'),
('f737fef1-42ec-4702-9c91-11af695f01dc','96ad81a0-22b8-4012-8352-34c8e1f73f0a','43e3a386-c6ee-4362-b059-25a64e6a0822',N'Activa','2026-12-23T14:31:55.067'),
('2105a147-7a83-471f-86c9-11c2a4e33a3e','cfaa697f-a1cc-e739-5ff3-d0b1adbfff3a','b0020001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('3c5f44e5-cef1-41cc-84f0-1208b4326dd5','6fba10b1-3bc8-480a-9a3e-d78c3927e1b3','947c6dc3-658d-4411-a9a1-ac56e57457ac',N'Activa','2026-12-23T14:31:55.067'),
('0f08bbd5-5b5d-455d-aa6d-1226cf8c293a','adcd8088-ff8c-44a3-8858-ab4bd702d222','24dfceb4-516d-4929-b263-0c1b62a9275b',N'Activa','2026-12-23T14:31:55.067'),
('62fb021b-39e9-4cbe-b5a0-124f58a6d420','cfaa697f-a1cc-e739-5ff3-d0b1adbfff3a','b0020001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('a1c40891-1f3b-41bc-abb1-125df49a2d7b','9d3249fb-e5ab-46c0-867c-370b0ec2e067','f8fec645-a22b-4e54-98e7-cb713d0e194c',N'Activa','2026-12-23T14:31:55.067'),
('096ce551-2cbc-4b79-a0d8-127e555f4757','490debb7-7ec5-d909-7c50-93ec9be61319','b0020001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('89dfb872-0d42-43f6-8699-128b39fa24d6','c940757a-80f7-4bf1-ad01-3f3e292c176e','2de9ff74-8edc-49a7-90d9-e9e0db5e36fb',N'Activa','2026-12-23T14:31:55.067'),
('5e000a34-6efb-45c0-9bd4-12934e84f8b8','75275d84-b8d7-dc53-e746-568e12d291d0','43e3a386-c6ee-4362-b059-25a64e6a0822',N'Activa','2026-12-23T14:31:55.067'),
('90f9aeee-fa2e-436c-8ebe-12af0809ddc2','490debb7-7ec5-d909-7c50-93ec9be61319','b0020001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('3d116fc8-7f79-47f3-81b0-12d2a121ccfb','52341011-2a40-c95e-de6a-13b36a955f9c','11c6d13f-c619-4df0-97c7-a27532223fb7',N'Activa','2026-12-23T14:31:55.067'),
('407d63d4-832b-43d2-955c-12f0268c8bd1','9ba9a5fb-c3b8-b2f1-1e78-ce7857bec81c','e5a0a915-443c-423a-8a54-2d0c16efaacc',N'Activa','2026-12-23T14:31:55.067'),
('c9407f6e-cb3a-4a04-8757-12f7d7a2e362','54b5e538-8ef1-43f2-bc0b-7084ef3461d7','c0070001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('4b130931-ece8-4524-88a6-12f81eda0998','0dc7865a-b3cb-4915-b952-edff4cae9e24','c0020001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('6bd65e18-f627-4e9c-9bcb-132158a07388','4da49369-fc25-4462-9160-585cf0fdf471','4ccb4255-dcdf-448e-9985-10b1fa8b1a53',N'Activa','2026-12-23T14:31:55.067'),
('9a1444c0-521a-4b4f-8fac-132e270d4898','96ad81a0-22b8-4012-8352-34c8e1f73f0a','c0030001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('817520f0-b07b-4fa4-8228-133142e53f0c','3758fa65-27eb-4700-bd01-5ee280816fc8','c0020001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('bed7ec0f-5901-4ed9-a4f5-135fd21388fc','1777ce92-7fda-1005-8a15-544fe948adac','b0020001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('8742f105-eabd-42d9-a3a7-1360701f55fa','490debb7-7ec5-d909-7c50-93ec9be61319','b0020001-0000-0000-0000-000000000009',N'Activa','2026-12-23T14:31:55.067'),
('6c01e8d9-0b23-4f43-96e0-1363a969e2c6','6bd30820-7f2c-7ad5-12c1-612676b9d7b8','e5a0a915-443c-423a-8a54-2d0c16efaacc',N'Activa','2026-12-23T14:31:55.067'),
('b9251c76-84b5-4a5b-82af-1389e956f8a3','2f301a64-a908-40dc-a7c2-da9c0463262e','9e1e690f-bf76-43f1-ab07-44e3aac48aa9',N'Activa','2026-12-23T14:31:55.067'),
('0fe850d4-34d8-411e-b979-13afeaba8467','5b1af946-a3e4-49e6-8c9b-b8acabdd093b','379f69cd-2430-466d-b239-b170dd160c40',N'Activa','2026-12-23T14:31:55.067'),
('1204d575-e321-4863-93ac-13d841b17b3a','fde1bc01-2694-4f96-844f-c1f16d238b85','c0030001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('f52742f1-106e-41ca-bf25-13e3e796771d','f32b447b-e34e-0b56-fccc-e70e86ae614c','46d0564c-f2e7-4e7c-a4ec-82321ff02861',N'Activa','2026-12-23T14:31:55.067'),
('d13e8d2c-dec9-4cca-ac15-13ede69f68d9','52f8e7c5-3242-43cf-ba10-ac3c2ab33f33','69841629-27b1-4106-96bf-ad0eab4e2833',N'Activa','2026-12-23T14:31:55.067'),
('b57622ec-a14a-4c35-844b-140b77752ece','c66a0377-8499-41b0-9957-8fe7a43a18b6','dc169575-5827-4609-9916-87fe7e632ade',N'Activa','2026-12-23T14:31:55.067'),
('edb223b6-963e-4074-af8d-141342df6be0','cc030b92-9c8b-4e29-93fc-bc495b06447e','741fc130-b89a-4b60-96a0-05953ff7cf83',N'Activa','2026-12-23T14:31:55.067'),
('e080e55f-ede8-49a8-b021-141d7a0d8532','1cdb9514-7f11-41e7-a106-bb79d92c6d1e','c275b606-b8f9-4484-8485-800f214fd1f6',N'Activa','2026-12-23T14:31:55.067'),
('c29e74f8-1201-4ecb-9642-1421d11f948d','adcd8088-ff8c-44a3-8858-ab4bd702d222','c0070001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('a76474d6-466b-401f-8b82-14229dd60c2c','05de2cba-6697-4254-9f10-267a1268b590','c0070001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('6b13bdfa-d049-44b9-8dbc-142ac3623183','1fd06cf4-1dfa-430c-b8bf-2201519277cb','c0050001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('fb4e64c7-afa0-46ca-b4ec-143fc881a02c','490debb7-7ec5-d909-7c50-93ec9be61319','b0020001-0000-0000-0000-000000000011',N'Activa','2026-12-23T14:31:55.067'),
('49709909-fbb4-4b46-8b6f-144c31dca436','a88a52ac-59f5-4021-8f15-ab77e46d7a1c','f8fec645-a22b-4e54-98e7-cb713d0e194c',N'Activa','2026-12-23T14:31:55.067'),
('44e52f5f-8a69-46c6-8e39-144c4f36a107','d10b2664-bcd4-4b6e-b7fc-5b90a46f802b','c0030001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('3876dedf-f73a-40ff-8633-144f04d3dfdc','42f9e2e2-b145-4be5-b5bd-d61d4f0f399c','cc7d66c5-57cf-467e-9ea8-a2f584b13a4c',N'Activa','2026-12-23T14:31:55.067'),
('54031032-f6a8-428d-bbab-1450d0ef9cd4','2d780848-6cf2-41a3-adf6-389d65c3fb9a','a352a788-b8b6-4057-b72d-797883f2f349',N'Activa','2026-12-23T14:31:55.067')
;
INSERT INTO [aca].[Matriculas] ([Id],[EstudianteId],[SeccionId],[Estado],[FechaMatriculaUtc]) VALUES
('ef7a1212-f37a-43c8-b8e1-14575b3654f3','9973337b-7e2a-4f1b-b6c6-4ba991c38f8f','c0070001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('882a218b-dbca-4842-8d80-146cf9464b27','c179322d-6ffd-465d-8fb3-3a49d7da0022','c0050001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('5247f36e-7821-4c57-84ca-148f5cd6960a','b0eaf055-f890-4d0c-9cca-acbb6d70bfcf','ca72516a-3035-4272-8452-5c0704712b0d',N'Activa','2026-12-23T14:31:55.067'),
('9d549e89-cb6e-42cd-9a47-14940baf95b6','91ffb70e-9cad-435c-9878-5a1c35bf239b','c0070001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('7b7ad7e2-26d2-4a1a-870c-149c9aa2a20c','8a06e765-4fce-400a-9aa2-dbef18dd8847','24dfceb4-516d-4929-b263-0c1b62a9275b',N'Activa','2026-12-23T14:31:55.067'),
('b6a29fea-7bf4-4c03-86ad-14ac0118476f','3c35ac6e-af41-4273-a7c5-1a4a9ede2340','5b1b8234-ec00-49cf-88e7-b97e333b7506',N'Activa','2026-12-23T14:31:55.067'),
('7fe4242d-f6ce-4369-b8c3-14b64e3c8abd','dbffeaf0-c489-4f40-b502-e6d2ec4b815d','c0030001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('8b675187-cbac-4f4d-ac75-14c38ef89cdb','0baea420-f0c0-aae1-7b49-132e8be7cb25','530f726e-2565-4eed-8960-126a26c9f44b',N'Activa','2026-12-23T14:31:55.067'),
('2182b403-6bae-44d5-960d-14d3eb58e650','c66a0377-8499-41b0-9957-8fe7a43a18b6','c0020001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('b428f14e-194b-4c38-ae76-14e8728dd2d7','4f51d84e-cea7-49a3-8738-7acc694f5811','1b8c76c9-45d0-44e5-bc09-9d0946b1e18a',N'Activa','2026-12-23T14:31:55.067'),
('6a6b83d1-c00d-4830-a7c5-14f2068ce1f9','2e836eb2-04c4-f662-5b3e-d1e8ba5b6791','b0020001-0000-0000-0000-000000000012',N'Activa','2026-12-23T14:31:55.067'),
('29df0dce-7298-498d-a2f0-1513de865df2','aa3e2733-664b-4114-be12-879dd786f0cd','88939ecd-7b36-4815-9a1d-f87d805c3236',N'Activa','2026-12-23T14:31:55.067'),
('068cbe01-f67d-48dc-ba37-15281ea7e44e','4911ca6e-cf97-4970-9117-9d9ce5a06866','c0060001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('5064b28b-7c63-4216-9976-159ff349ce4f','41d2a329-2e96-4a9b-857a-0eef24fb9858','7efd5919-8184-4103-89b1-f339f585809e',N'Activa','2026-12-23T14:31:55.067'),
('b3db77a0-bb23-4c03-a610-15a9ae41d077','54b5e538-8ef1-43f2-bc0b-7084ef3461d7','cbec1b80-bc8c-4f4d-889a-02ffa985d5ab',N'Activa','2026-12-23T14:31:55.067'),
('83ecab78-5b0d-4900-9d47-15b10431a883','51d2bb5b-ed91-e4f9-3e03-9a387c8481db','cddd8381-1d33-4f29-a9cc-cea3b0891478',N'Activa','2026-12-23T14:31:55.067'),
('173b5c44-abb3-4743-afae-15b6c2f394d9','278b68bf-0f18-4110-b22d-7ad20f384957','7d87dc0f-47b5-4308-a9de-e75fbfbd3844',N'Activa','2026-12-23T14:31:55.067'),
('e19c0312-3025-4aaa-80f4-15c2600569e9','d7a297f3-4359-4431-a13b-2fedce35768a','241bf23c-c6f0-4eaa-8f26-04f323b93c47',N'Activa','2026-12-23T14:31:55.067'),
('2d79b00a-bdc1-46ce-bd39-15c48031809c','d3199556-dad9-a1c6-9d5f-a5d693e35f20','530f726e-2565-4eed-8960-126a26c9f44b',N'Activa','2026-12-23T14:31:55.067'),
('e2c3705e-b9ce-456f-81d7-15cb418af07d','c3d13ca1-8931-4cfe-997a-5f908cc507a6','727e7150-4ade-4a25-870e-62af6ba50f52',N'Activa','2026-12-23T14:31:55.067'),
('bc00c3a1-16e2-4131-a39d-15d397415268','44c1e2ca-5dab-43e9-913e-b41a867c1337','c0050001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('dd0a4599-55d4-494a-89d0-15e866f22863','d3922825-5461-4360-952c-edb5e2aaea11','5e2a88c7-d4a1-495f-a3d2-482223350b2e',N'Activa','2026-12-23T14:31:55.067'),
('d384a33d-e199-46f5-9f39-160b5dbddb7a','1fd06cf4-1dfa-430c-b8bf-2201519277cb','379f69cd-2430-466d-b239-b170dd160c40',N'Activa','2026-12-23T14:31:55.067'),
('d8c9ee4e-7de1-4a77-862d-16304385b3cf','05de2cba-6697-4254-9f10-267a1268b590','5fb05b53-efbe-431c-b530-a2ef778d0840',N'Activa','2026-12-23T14:31:55.067'),
('e9d42274-f08d-4b6d-b35d-1644bb27ddb9','581b7b13-adfe-4482-ad61-2f6be6583548','c0030001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('446c41bd-27e7-462f-b86b-164ae9bea6b8','f7ed8694-ab64-42d0-b881-ff33d9b0ac36','c0050001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('ecc573d5-b2af-49a5-b81a-164b7be4138b','4b6641c5-8aff-0667-f4e3-fabb17f172d9','b0020001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('6cc24a55-3d63-4984-992f-165885e65c49','8a06e765-4fce-400a-9aa2-dbef18dd8847','c0070001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('30ce80c6-a8ff-4263-b1ef-1665d5e2abee','33628ca9-9227-4acb-a362-e3fa644f0b03','4b9d2b71-cd75-4ce7-a528-e71be086e761',N'Activa','2026-12-23T14:31:55.067'),
('9fa24282-0f32-4fea-b37e-169c175e6a9d','3c35ac6e-af41-4273-a7c5-1a4a9ede2340','c0020001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('6182df0a-62fa-4855-bf8f-16bbab0771c0','c58347d2-3e81-4ba8-b0ae-c2061e938663','c0070001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('73461027-a3e4-4323-9704-16c3b1b53d91','46a8dd16-8b84-405c-821f-379080ced578','dbe34262-771a-4807-a417-0657eb66fd6b',N'Activa','2026-12-23T14:31:55.067'),
('9fbea8dd-36f9-4b43-9311-16e17a8259b6','371f1267-41bd-4667-8f52-7589b6f3c8f5','1bf03008-cc9c-4d98-9b39-ff4f79e635dc',N'Activa','2026-12-23T14:31:55.067'),
('975386e0-bde4-4cd1-b415-16e871716468','4b6641c5-8aff-0667-f4e3-fabb17f172d9','1989f07c-aef2-4eda-b98a-7562984acb46',N'Activa','2026-12-23T14:31:55.067'),
('5684bd96-dfd8-422a-b2ce-16f96256442e','a88a52ac-59f5-4021-8f15-ab77e46d7a1c','d7919b78-5505-446d-b710-7418b3c71122',N'Activa','2026-12-23T14:31:55.067'),
('a903cd2d-5af0-4ef7-82f4-17310d14e15f','52341011-2a40-c95e-de6a-13b36a955f9c','b0020001-0000-0000-0000-000000000009',N'Activa','2026-12-23T14:31:55.067'),
('da15082a-6af4-4299-a22d-1731c202828f','b73b4c2f-b91c-4aa5-8dbe-640c167c588f','c0060001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('8bf56d63-0f5e-45a9-921e-173c12430056','d46995f6-fcea-4b23-a251-9f6c7e2a6fcf','5321cc86-ede0-495a-a489-322ca2d71af5',N'Activa','2026-12-23T14:31:55.067'),
('6d4760e3-fc95-441b-8fb5-175ec3a83817','75275d84-b8d7-dc53-e746-568e12d291d0','c0030001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('3ac9e915-ccad-4460-8178-176df5d4a4e2','4da49369-fc25-4462-9160-585cf0fdf471','c0070001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('88d535ff-fdbd-4181-9151-177d9e9dd873','91ffb70e-9cad-435c-9878-5a1c35bf239b','cfd0ed0b-3753-4ce6-bb08-66d558019165',N'Activa','2026-12-23T14:31:55.067'),
('fa1c415c-5766-46f6-9ac5-17ac0590e8a5','676d15ee-52e5-fa34-1e4c-22defa78de46','b0020001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('90db5a27-68a0-4d7e-98f4-17bcff2f04de','b73b4c2f-b91c-4aa5-8dbe-640c167c588f','c0060001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('79ef9a1f-7796-4250-9128-17c01218e096','fe1a8dfb-1962-473e-8247-27434eb3ba23','74007985-7ffe-4d00-99a0-999d3129f69d',N'Activa','2026-12-23T14:31:55.067'),
('5264b88e-81da-4c57-bc1e-17dae4de0c5d','d73bc08c-06db-4ce0-b374-e676fad402b0','5321cc86-ede0-495a-a489-322ca2d71af5',N'Activa','2026-12-23T14:31:55.067'),
('39a17ced-93b7-4e67-9f32-17dcaba451db','4911ca6e-cf97-4970-9117-9d9ce5a06866','c0060001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('3ba143e7-a7c8-4b69-911c-17e9d466ef97','0cd7e5c4-2ebe-4025-9406-5c943c66817f','21b2d80d-98ca-4ea3-8d86-b36272a12f95',N'Activa','2026-12-23T14:31:55.067'),
('e5649eac-861d-450c-b791-17e9e1921194','d7a297f3-4359-4431-a13b-2fedce35768a','ed8ac79e-9474-4b82-a478-2eb095b06b13',N'Activa','2026-12-23T14:31:55.067'),
('49931399-d12e-46ea-bd03-1809a45da01b','d3922825-5461-4360-952c-edb5e2aaea11','69841629-27b1-4106-96bf-ad0eab4e2833',N'Activa','2026-12-23T14:31:55.067'),
('2ad7cfbc-5dea-4ca8-891f-182623029b8f','4a574336-3d5b-a24d-97e4-482a0a66bb7d','b0020001-0000-0000-0000-000000000010',N'Activa','2026-12-23T14:31:55.067'),
('f226d065-2a15-42f9-ba7c-182dc9f1b722','416e8e78-0115-3a92-5072-2cff6b421220','b0020001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('5e2634b9-320c-4d62-b358-183b734426cd','246eafe2-239f-460f-a079-9b600e55b96f','88bc2a18-6331-4545-adc5-5083fb7b86ec',N'Activa','2026-12-23T14:31:55.067'),
('db393eab-1b6e-40c0-9f10-1872a433c599','220deab1-ebd8-4024-9921-2658c894201f','c0030001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('30716c8c-1055-4755-afd1-188c1329f5c5','4f51d84e-cea7-49a3-8738-7acc694f5811','20418072-c776-4d01-b316-7460b6b42ee8',N'Activa','2026-12-23T14:31:55.067'),
('c18e0fba-540a-4f02-bb6b-1890b6479d09','d46995f6-fcea-4b23-a251-9f6c7e2a6fcf','c0020001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('7590fcb4-9a04-44dc-9e71-18b90b6f0843','46a8dd16-8b84-405c-821f-379080ced578','1029af25-c609-4403-ab01-1bdd6173a2f6',N'Activa','2026-12-23T14:31:55.067'),
('27d5b377-edd5-4d3d-8709-18d5b7f2eb26','1777ce92-7fda-1005-8a15-544fe948adac','e5a0a915-443c-423a-8a54-2d0c16efaacc',N'Activa','2026-12-23T14:31:55.067'),
('bd7b71aa-9cd0-4027-a8ff-1944aaed8928','5626d32c-dfce-429f-b922-176d0f7ed253','cbec1b80-bc8c-4f4d-889a-02ffa985d5ab',N'Activa','2026-12-23T14:31:55.067'),
('d017cac5-9a25-492d-ad70-194d24c5ad66','4da6fc7b-fd6f-12d7-5440-027c2aeec1b3','b0020001-0000-0000-0000-000000000010',N'Activa','2026-12-23T14:31:55.067'),
('3d74ab3e-a066-471d-b6a1-195e4963400b','75275d84-b8d7-dc53-e746-568e12d291d0','d49a1f85-721d-479a-824a-791621b666be',N'Activa','2026-12-23T14:31:55.067'),
('239854a9-b4af-4d49-b8a7-196323882aa8','74b39207-e54a-4645-a7db-f2f05b43155f','c0050001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('8fe86cde-4246-46d4-a251-196ddae5b95f','bf939368-3eef-4041-88dd-a88a84f83591','1bf03008-cc9c-4d98-9b39-ff4f79e635dc',N'Activa','2026-12-23T14:31:55.067'),
('4a586388-3046-41f4-a0f8-196fac4e2201','2e836eb2-04c4-f662-5b3e-d1e8ba5b6791','b0020001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('6801404f-c7b6-4cdf-9eba-1974cfd870b8','21b6bbc7-a99c-4671-8da3-992ba17a2b5d','69841629-27b1-4106-96bf-ad0eab4e2833',N'Activa','2026-12-23T14:31:55.067'),
('ff2159bd-4dc3-430e-97cc-1975d46df6fd','d46995f6-fcea-4b23-a251-9f6c7e2a6fcf','c0020001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('ea666104-7c78-43f0-b1b7-1979fc736cff','c3f83ac4-3d04-46de-bc5d-fa8d8b7208b6','b83894c5-bfff-41c7-9312-7b0dd1dcd1af',N'Activa','2026-12-23T14:31:55.067'),
('408ff378-6a90-45ad-9d14-1989660ebe1f','17b5401d-f890-4dae-92b6-d46ca38a4acf','c0020001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('f6e7e28c-85e0-4cd3-b5b6-19bea09b0abd','d3199556-dad9-a1c6-9d5f-a5d693e35f20','b0020001-0000-0000-0000-000000000011',N'Activa','2026-12-23T14:31:55.067'),
('dd53c378-aeef-4b31-9034-19e38c78a32e','b77f87d6-9002-4d09-81e6-047ec8b659fc','c0070001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('277cff8c-c07d-497f-b185-19f1487ae879','d46995f6-fcea-4b23-a251-9f6c7e2a6fcf','dc169575-5827-4609-9916-87fe7e632ade',N'Activa','2026-12-23T14:31:55.067'),
('a5f9772b-8a83-4ec8-a9a4-1a170332e466','1831e58c-19f7-45f1-9ca0-93b1f128295d','b83894c5-bfff-41c7-9312-7b0dd1dcd1af',N'Activa','2026-12-23T14:31:55.067'),
('8e9c1f18-6b93-42e8-9902-1a1ec0145aa2','44c1e2ca-5dab-43e9-913e-b41a867c1337','da3d46b8-cb99-46b4-bdc9-51ad616467c6',N'Activa','2026-12-23T14:31:55.067'),
('e9111931-fd18-4484-bb93-1a2825b249cb','4da6fc7b-fd6f-12d7-5440-027c2aeec1b3','1989f07c-aef2-4eda-b98a-7562984acb46',N'Activa','2026-12-23T14:31:55.067'),
('552a9dc9-fbd7-42b6-a624-1a483a50f6ae','847d0c20-7f80-44ba-9328-3ad2578447ed','20343bcb-78f9-4151-923d-56049f795e32',N'Activa','2026-12-23T14:31:55.067'),
('c724596f-a5e7-4782-9107-1a63caa81915','af2ae2a7-52b1-4c96-9471-b32c9daa480a','5c0eef9c-f526-4fcb-a3cc-3c035506ed80',N'Activa','2026-12-23T14:31:55.067'),
('e794b9bf-be23-4c5a-bcd7-1ad88741d12e','a43e08e6-42e1-457c-989d-eb3ade465e1e','379f69cd-2430-466d-b239-b170dd160c40',N'Activa','2026-12-23T14:31:55.067'),
('8c26f091-1505-45a9-8e5e-1ae9bdb72aa2','90680a89-6c06-4459-b22d-c241a15c292d','c0010001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('76774db1-f069-4795-8840-1afb9717d964','e13e1e19-1b1b-40ae-a659-e89301793f97','7063542d-09c9-4528-9321-d440971992f7',N'Activa','2026-12-23T14:31:55.067'),
('17e962ef-42a7-4065-8459-1b1357251223','2452516d-5d24-4d9d-8299-ed8b2ab6fe86','c0010001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('bc6b7779-4dcf-45b4-8571-1b1e49d3b506','80342c16-ff45-4a9b-91f2-b0bbcf82afcf','6630953c-02b5-44f1-beba-58df59279970',N'Activa','2026-12-23T14:31:55.067'),
('d139379b-7b7d-43b7-8b95-1b26ea4f4da0','5b1af946-a3e4-49e6-8c9b-b8acabdd093b','c0050001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('c728fde9-a3f5-4790-8b62-1b2a98f04b04','60e51452-d234-47de-a202-5ca2d19556c4','5c0eef9c-f526-4fcb-a3cc-3c035506ed80',N'Activa','2026-12-23T14:31:55.067'),
('aac10b0e-cdfa-4d7f-9d43-1b474e6bc6de','59a94d45-4a94-4e5a-b905-52265341789b','1a55ff35-85e6-4ba1-b17c-90bdd8c1453d',N'Activa','2026-12-23T14:31:55.067'),
('27eb32f5-e1d9-4167-8581-1b4cac0d86ee','b9c8f408-ef98-74fa-cdd8-b8b173be2af5','530f726e-2565-4eed-8960-126a26c9f44b',N'Activa','2026-12-23T14:31:55.067'),
('4e73066c-67a5-48b3-aa7e-1b58ab5dbf01','5960d6df-7dfa-4da7-8689-37504d62d1e2','c0020001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('9e8a98cc-a081-4d6e-90d9-1b6d11d72aba','80342c16-ff45-4a9b-91f2-b0bbcf82afcf','c0010001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('194be25c-c2e3-4cf9-8359-1b6d257bf129','d9ce63ee-ffa6-4408-8225-04cb009cd34e','c0030001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('108ff595-0be8-4750-8b8d-1b7a12ce0065','cc030b92-9c8b-4e29-93fc-bc495b06447e','f09983ca-abdd-496f-8b8a-973eabcb9a6e',N'Activa','2026-12-23T14:31:55.067'),
('fe423296-bafa-40ee-bb47-1b9ed34f7d2d','0baea420-f0c0-aae1-7b49-132e8be7cb25','b0020001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('04541238-4f54-4a49-9c29-1bf5f3ab1a35','d3922825-5461-4360-952c-edb5e2aaea11','c0010001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('8bf73844-279a-4dd2-8b03-1c0819cfd25a','bb49a37e-afc4-3a56-77cc-96370950c9a2','11c6d13f-c619-4df0-97c7-a27532223fb7',N'Activa','2026-12-23T14:31:55.067'),
('31a653d2-4ac2-4d20-9b08-1c0900ac14a7','0cd7e5c4-2ebe-4025-9406-5c943c66817f','cc7d66c5-57cf-467e-9ea8-a2f584b13a4c',N'Activa','2026-12-23T14:31:55.067'),
('efa4a7b9-53a0-4def-b53c-1c2011f9c1f0','e6f1671b-9d3e-43e7-b925-943ceff8bf02','c0070001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('fcf80f7b-c747-486a-b779-1c25bd62f8e6','676d15ee-52e5-fa34-1e4c-22defa78de46','b0020001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('e2ab5a5b-2758-4f3e-a873-1c3c92cd696a','bb49a37e-afc4-3a56-77cc-96370950c9a2','b0020001-0000-0000-0000-000000000011',N'Activa','2026-12-23T14:31:55.067'),
('370156b1-b79c-468e-906f-1c3d177e1080','d3199556-dad9-a1c6-9d5f-a5d693e35f20','ec611e93-b251-4777-8a4a-7f8dba649e21',N'Activa','2026-12-23T14:31:55.067'),
('6c409020-090d-4127-8a18-1c46f6cbc3c6','7b5711cd-4ed5-4c6f-b328-ed0b29c22b41','5fb05b53-efbe-431c-b530-a2ef778d0840',N'Activa','2026-12-23T14:31:55.067'),
('65a5b49f-1bdc-4a52-90cb-1c4e58ed1afd','c179322d-6ffd-465d-8fb3-3a49d7da0022','c0050001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('13d23248-685e-45bd-a1cc-1c5a36f25dd9','c3d13ca1-8931-4cfe-997a-5f908cc507a6','c0020001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('10bf9842-62af-4c95-8e31-1c5b100fba3d','dbffeaf0-c489-4f40-b502-e6d2ec4b815d','d49a1f85-721d-479a-824a-791621b666be',N'Activa','2026-12-23T14:31:55.067'),
('390890ea-9d4a-4aba-ad73-1c935fdbc5b7','d7a297f3-4359-4431-a13b-2fedce35768a','c0020001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('e84fd5d9-c626-48f8-9bc7-1ca52c4b263e','5108acae-5385-4c26-af35-0c518c515074','5e2a88c7-d4a1-495f-a3d2-482223350b2e',N'Activa','2026-12-23T14:31:55.067'),
('98e98da4-00f0-45c1-8c61-1cade18fada9','54b5e538-8ef1-43f2-bc0b-7084ef3461d7','4ccb4255-dcdf-448e-9985-10b1fa8b1a53',N'Activa','2026-12-23T14:31:55.067'),
('b7293b21-dc28-471c-9dec-1cbd04d68674','b9c8f408-ef98-74fa-cdd8-b8b173be2af5','e5a0a915-443c-423a-8a54-2d0c16efaacc',N'Activa','2026-12-23T14:31:55.067'),
('f00b9912-44a8-4839-9df2-1cc47bb16491','3758fa65-27eb-4700-bd01-5ee280816fc8','5b1b8234-ec00-49cf-88e7-b97e333b7506',N'Activa','2026-12-23T14:31:55.067'),
('baf6a468-b46b-408f-b273-1cc72bff8802','21b6bbc7-a99c-4671-8da3-992ba17a2b5d','c0010001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('fcceb699-1ebe-47c2-b105-1ccdca4bd5fd','d897f1b8-a9ef-487a-8a3a-0f5316e203a9','a779321a-f271-430e-bb60-dfbefa94bd02',N'Activa','2026-12-23T14:31:55.067'),
('065eba50-22f3-4b25-a2b5-1cd2e37ea77b','5626d32c-dfce-429f-b922-176d0f7ed253','c0070001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('285e3277-857f-477e-970e-1cfc9094a52e','581b7b13-adfe-4482-ad61-2f6be6583548','c0030001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('455def11-4815-41c2-b635-1d2a35f735a3','8a06e765-4fce-400a-9aa2-dbef18dd8847','c7286322-b0ad-4aa3-b080-811ceb0aad87',N'Activa','2026-12-23T14:31:55.067'),
('4c89f585-377c-4f49-a0b9-1d60771a76fc','54b5e538-8ef1-43f2-bc0b-7084ef3461d7','c7286322-b0ad-4aa3-b080-811ceb0aad87',N'Activa','2026-12-23T14:31:55.067'),
('d2b50182-45a8-4adb-8713-1d8ae67a0a6e','9ba9a5fb-c3b8-b2f1-1e78-ce7857bec81c','b0020001-0000-0000-0000-000000000007',N'Activa','2026-12-23T14:31:55.067'),
('61e6de30-a9d5-488f-97ff-1d98966c4f97','e2159c4f-f102-46ab-8b86-7b2be751fe22','241bf23c-c6f0-4eaa-8f26-04f323b93c47',N'Activa','2026-12-23T14:31:55.067'),
('2151fb7d-3999-438c-b542-1da205a9b9c9','4b6641c5-8aff-0667-f4e3-fabb17f172d9','819c09ad-402a-43b6-8175-879c0049ba19',N'Activa','2026-12-23T14:31:55.067'),
('969087b0-f9fb-47da-b172-1da89262dfc3','d9ce63ee-ffa6-4408-8225-04cb009cd34e','a779321a-f271-430e-bb60-dfbefa94bd02',N'Activa','2026-12-23T14:31:55.067'),
('3cf0a756-315d-4772-8c0f-1db74892a990','4b6641c5-8aff-0667-f4e3-fabb17f172d9','b0020001-0000-0000-0000-000000000012',N'Activa','2026-12-23T14:31:55.067'),
('84db04a6-c6f0-431c-8e3d-1dd96f42549e','acc0b633-c1a2-4b58-8f0b-1b1a5ec420c3','dbe34262-771a-4807-a417-0657eb66fd6b',N'Activa','2026-12-23T14:31:55.067'),
('fe1c0b55-cf5e-4bb8-bf1b-1df4de30d36e','8f5ca336-4c88-418f-8622-098b34a1c353','544c8345-e987-4a3e-86f2-2cfec9091061',N'Activa','2026-12-23T14:31:55.067'),
('6b63130e-36fa-4059-a31c-1e0cc1caf23e','5b1af946-a3e4-49e6-8c9b-b8acabdd093b','c0050001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('9c334f2b-191c-464b-8a9a-1e1fdf8871d8','59a94d45-4a94-4e5a-b905-52265341789b','74007985-7ffe-4d00-99a0-999d3129f69d',N'Activa','2026-12-23T14:31:55.067'),
('d1ad69f2-8dc9-4ecc-957c-1e3470be035b','371f1267-41bd-4667-8f52-7589b6f3c8f5','5c0eef9c-f526-4fcb-a3cc-3c035506ed80',N'Activa','2026-12-23T14:31:55.067'),
('65659b4f-12e7-4f6c-a855-1e4da52d549d','33628ca9-9227-4acb-a362-e3fa644f0b03','2bc336ec-7170-46bc-b6f4-94a6c856e8b4',N'Activa','2026-12-23T14:31:55.067'),
('806bdb43-6316-45e2-b991-1e5c9ebd2bc7','54b5e538-8ef1-43f2-bc0b-7084ef3461d7','c0070001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('681df5bd-1149-4a14-b0d0-1e91d1e47b9c','efb5229e-a95b-4a5d-b35d-27400d805862','741fc130-b89a-4b60-96a0-05953ff7cf83',N'Activa','2026-12-23T14:31:55.067'),
('428dd7a4-91f0-42fa-9674-1eca079b899f','847d0c20-7f80-44ba-9328-3ad2578447ed','c0050001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('553ab1fc-a198-468d-ad61-1ecdc31162d8','3ffc4e6f-0485-4fa4-9aec-2acd9fddcfa9','c0070001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('218dbeb3-2090-4aef-85a3-1ede236f7ab9','cedacf6a-70a6-48b5-a327-061d3282659c','1f8b0c18-c99c-4ba3-8cb3-7f7ec30da2e0',N'Activa','2026-12-23T14:31:55.067'),
('22fd626b-b11c-44fb-ba40-1ef3686af32c','a8d88bdb-8ca5-4ae8-a870-52b24ada1158','07c0ac10-5fa8-40e9-ab54-ff30892836b2',N'Activa','2026-12-23T14:31:55.067'),
('75c78862-73dc-4c4b-82d2-1f028ba1618d','a43e08e6-42e1-457c-989d-eb3ade465e1e','23044873-faff-4710-aa90-a36099ade0ff',N'Activa','2026-12-23T14:31:55.067'),
('991c4191-db36-40f3-97f5-1f11045ca998','cedacf6a-70a6-48b5-a327-061d3282659c','c0050001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('c97af084-fbdb-46df-8c96-1f19878aadc1','c950d0e1-30dc-4f32-9407-b43a025c27be','4dae1257-b9e6-4b87-ac22-bbf2efae0aa6',N'Activa','2026-12-23T14:31:55.067'),
('fd09782f-e82a-4458-9f85-1f2d5953b042','4ee4e233-f823-4da6-baf8-be04fab4e044','c0010001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('f8aa98e8-bafe-4d88-9de4-1f4b70502410','dbffeaf0-c489-4f40-b502-e6d2ec4b815d','c0030001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('a8ed8177-5e99-444b-9625-1f5263d43648','b2e7a95f-2f08-4e81-ab75-8eb1577676ae','c0070001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('08f990f9-3674-4b9b-8aac-1f57c7ce6784','3720420e-ed5f-4ae1-bcf8-6408da6039dd','c0050001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('ac2a9797-ac10-4057-aad3-1f66b7e8f008','246eafe2-239f-460f-a079-9b600e55b96f','eee1ed4d-43d6-4df8-af52-138e5ca46957',N'Activa','2026-12-23T14:31:55.067'),
('4e716a14-8ed2-4691-b6c3-1f871522124b','6b103a01-8a9d-e27a-e729-cd71157c2a97','b0020001-0000-0000-0000-000000000011',N'Activa','2026-12-23T14:31:55.067'),
('7d84cd26-dba0-4f93-83d5-1f8b525e549e','8a06e765-4fce-400a-9aa2-dbef18dd8847','a0e4fac5-32b9-4366-bbd9-fc0cd4ad3732',N'Activa','2026-12-23T14:31:55.067'),
('f3e94183-5e78-4cbb-b7ab-1f9987c1e772','7926db74-3b17-4521-a553-3590e5488988','74007985-7ffe-4d00-99a0-999d3129f69d',N'Activa','2026-12-23T14:31:55.067'),
('872339d4-c5d1-46ab-a7a2-1fc11fc570b6','aa3e2733-664b-4114-be12-879dd786f0cd','1097e28c-4729-4809-ac8f-a231910e6426',N'Activa','2026-12-23T14:31:55.067'),
('61199437-8ac0-4106-8a29-204c85eef7b1','3720420e-ed5f-4ae1-bcf8-6408da6039dd','da3d46b8-cb99-46b4-bdc9-51ad616467c6',N'Activa','2026-12-23T14:31:55.067'),
('53eb5a8b-31f8-43b9-8ce6-2051f89ea132','78da8455-79d6-4f7b-8d45-c0e0947e0fea','c0050001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('8e5df496-e7c4-4d19-9362-2072aa2dcb11','5108acae-5385-4c26-af35-0c518c515074','cc105f2f-7347-4f70-b941-6631e0fc92c8',N'Activa','2026-12-23T14:31:55.067'),
('24fcf8de-cdc3-48a8-9c37-207c52449072','8a06e765-4fce-400a-9aa2-dbef18dd8847','c0070001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('acf99353-e28e-4938-b83a-20b7d2b4356f','c940757a-80f7-4bf1-ad01-3f3e292c176e','c0070001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('68299c4f-6738-4bff-a6f5-20beee70f57c','8a06e765-4fce-400a-9aa2-dbef18dd8847','7149eb5b-d162-47d8-9ae1-c2ab22b26f48',N'Activa','2026-12-23T14:31:55.067'),
('571aa933-3103-49b6-9b4c-20c27c77872c','1d2311a0-4aa2-4329-8620-a6a523c95031','c0010001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('5634b52a-365e-4279-8345-20dc26f74811','2e836eb2-04c4-f662-5b3e-d1e8ba5b6791','b0020001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('851d7994-6f72-49c5-93c7-20e578ef1853','cedacf6a-70a6-48b5-a327-061d3282659c','c0050001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('6a045836-1eb9-471d-a50e-20efaa19025a','bb49a37e-afc4-3a56-77cc-96370950c9a2','b0020001-0000-0000-0000-000000000010',N'Activa','2026-12-23T14:31:55.067'),
('cdf5f654-09e7-4608-85c6-210aeb0e6580','1cdb9514-7f11-41e7-a106-bb79d92c6d1e','07c0ac10-5fa8-40e9-ab54-ff30892836b2',N'Activa','2026-12-23T14:31:55.067'),
('f89db7aa-6b8b-4972-91bd-2140070b37c3','d3922825-5461-4360-952c-edb5e2aaea11','eee1ed4d-43d6-4df8-af52-138e5ca46957',N'Activa','2026-12-23T14:31:55.067'),
('3c689191-f8f9-4ba8-a891-214b1450790c','4a574336-3d5b-a24d-97e4-482a0a66bb7d','46d0564c-f2e7-4e7c-a4ec-82321ff02861',N'Activa','2026-12-23T14:31:55.067'),
('d4fa97fd-c804-46ce-ac58-2153d49ed0f9','0dc7865a-b3cb-4915-b952-edff4cae9e24','2bc336ec-7170-46bc-b6f4-94a6c856e8b4',N'Activa','2026-12-23T14:31:55.067'),
('a4116a67-8517-44d4-8afd-217b537bfabe','1d2311a0-4aa2-4329-8620-a6a523c95031','69841629-27b1-4106-96bf-ad0eab4e2833',N'Activa','2026-12-23T14:31:55.067'),
('c526e82b-1d7c-4fe0-ba55-217f05d45e0b','acc0b633-c1a2-4b58-8f0b-1b1a5ec420c3','c0010001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('7e5d111f-2b03-4810-b3cc-218271167461','fde1bc01-2694-4f96-844f-c1f16d238b85','15e92930-bebc-4a64-aad3-0c93a962f64f',N'Activa','2026-12-23T14:31:55.067'),
('6f5aa5af-334c-46fe-8745-21952d6f3f43','acc0b633-c1a2-4b58-8f0b-1b1a5ec420c3','c0010001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('6c523b7d-b193-44e3-a7e1-21a59d1cab89','c66a0377-8499-41b0-9957-8fe7a43a18b6','c275b606-b8f9-4484-8485-800f214fd1f6',N'Activa','2026-12-23T14:31:55.067'),
('5556e65e-a8cf-4fc8-b175-21cd01d6a331','6bd30820-7f2c-7ad5-12c1-612676b9d7b8','b0020001-0000-0000-0000-000000000009',N'Activa','2026-12-23T14:31:55.067'),
('ce29086f-d920-45c2-b035-2205c1f2206e','95ae7f78-1090-490d-bd20-31f38427d8f1','82df2b81-ce19-4760-b205-cf8abc114efe',N'Activa','2026-12-23T14:31:55.067'),
('ff3f98ea-0603-4455-8afc-2207030c6d57','90680a89-6c06-4459-b22d-c241a15c292d','f2f4f83e-e8df-40db-a6f1-f45c775f3641',N'Activa','2026-12-23T14:31:55.067'),
('35a3e6e3-7c9a-4f5d-99ba-220a51e98466','d3922825-5461-4360-952c-edb5e2aaea11','c0010001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('d46bf965-558f-4272-a561-222c42450699','4911ca6e-cf97-4970-9117-9d9ce5a06866','1bf03008-cc9c-4d98-9b39-ff4f79e635dc',N'Activa','2026-12-23T14:31:55.067'),
('96c1871c-e764-4e9f-8a9e-22421f9a4cee','41d2a329-2e96-4a9b-857a-0eef24fb9858','a352a788-b8b6-4057-b72d-797883f2f349',N'Activa','2026-12-23T14:31:55.067'),
('e20f6d44-6405-4284-abe9-224c6c9a2726','0baea420-f0c0-aae1-7b49-132e8be7cb25','869cf256-e07a-48a0-b9f5-81c20a71d968',N'Activa','2026-12-23T14:31:55.067'),
('fd4cf6e5-8371-4cb3-b371-22843c6d6b65','74b39207-e54a-4645-a7db-f2f05b43155f','c0050001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('3059f76b-fe0e-4a7f-97c4-22ebf96db02c','847d0c20-7f80-44ba-9328-3ad2578447ed','21b2d80d-98ca-4ea3-8d86-b36272a12f95',N'Activa','2026-12-23T14:31:55.067'),
('2587f515-36d1-4f67-bcc9-2320ceaff135','30335619-eb45-4e4d-8406-cb7506811ce0','d2214227-a5b1-4bc6-8547-2c4c07f282bf',N'Activa','2026-12-23T14:31:55.067'),
('417c295d-1b52-4dba-b8d6-2321ba1ea882','4ee4e233-f823-4da6-baf8-be04fab4e044','c0010001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('06a91941-585c-4647-b5a5-2327de4f9170','2d780848-6cf2-41a3-adf6-389d65c3fb9a','1029af25-c609-4403-ab01-1bdd6173a2f6',N'Activa','2026-12-23T14:31:55.067'),
('2918cf0d-8c0a-4a3d-82b7-233b04302e26','a43e08e6-42e1-457c-989d-eb3ade465e1e','90bf7d17-4abe-4250-8aae-6a4cfbe04288',N'Activa','2026-12-23T14:31:55.067'),
('4ee2a93f-43f1-45c4-ab16-236df96208c3','0baea420-f0c0-aae1-7b49-132e8be7cb25','11c6d13f-c619-4df0-97c7-a27532223fb7',N'Activa','2026-12-23T14:31:55.067'),
('c59d9641-7ed4-4755-befe-236dfacc2758','60503d79-7b3d-4aa9-94a3-70cdad67c945','1a55ff35-85e6-4ba1-b17c-90bdd8c1453d',N'Activa','2026-12-23T14:31:55.067'),
('dc89513d-1d3b-41a8-b295-237a78c4a8c8','cfaa697f-a1cc-e739-5ff3-d0b1adbfff3a','6bc49248-b494-4ac5-bcad-6d74418343d5',N'Activa','2026-12-23T14:31:55.067'),
('98c1f723-307b-4c9b-861d-23a9f05463ad','fe1a8dfb-1962-473e-8247-27434eb3ba23','c0030001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('1b17e25c-4287-4fa4-b7e1-23b2e5f53656','847d0c20-7f80-44ba-9328-3ad2578447ed','3a2da7be-802e-4514-bb1f-bcc4b95b03f3',N'Activa','2026-12-23T14:31:55.067'),
('363cdbf4-cb68-481d-84dc-23b6bb2a2d78','d73bc08c-06db-4ce0-b374-e676fad402b0','c275b606-b8f9-4484-8485-800f214fd1f6',N'Activa','2026-12-23T14:31:55.067'),
('c4b149cc-82c1-46d8-9513-23d275c0a36f','59a94d45-4a94-4e5a-b905-52265341789b','43e3a386-c6ee-4362-b059-25a64e6a0822',N'Activa','2026-12-23T14:31:55.067'),
('8254cb51-2ee1-4933-8de7-23f23c78dc23','a8d88bdb-8ca5-4ae8-a870-52b24ada1158','226be970-e50f-4c50-b257-359d92b49767',N'Activa','2026-12-23T14:31:55.067'),
('27c66086-1e85-414d-9d08-23f557abe054','f24b9308-0733-e649-2cad-803487706874','20418072-c776-4d01-b316-7460b6b42ee8',N'Activa','2026-12-23T14:31:55.067'),
('f1466853-b691-4bc6-9488-2436d4fedc7c','30335619-eb45-4e4d-8406-cb7506811ce0','c0060001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('5f85653a-2541-42be-8489-243ec94cbbf8','b77f87d6-9002-4d09-81e6-047ec8b659fc','c0070001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('49db768e-eeba-4ed8-babd-243ee2f4567e','a43e08e6-42e1-457c-989d-eb3ade465e1e','c0050001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('714009e7-4541-45de-a672-24451ffad802','05de2cba-6697-4254-9f10-267a1268b590','c0070001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('638abe1c-ce9b-49e3-9f36-246ad907f7a2','4ee4e233-f823-4da6-baf8-be04fab4e044','ede33b1c-a357-4dc5-b6cd-8620e7a11ece',N'Activa','2026-12-23T14:31:55.067'),
('536ac9ed-358b-47b8-9673-24882705e923','2452516d-5d24-4d9d-8299-ed8b2ab6fe86','20418072-c776-4d01-b316-7460b6b42ee8',N'Activa','2026-12-23T14:31:55.067'),
('8340c6db-2bc8-4483-8ce6-24c4b83dc123','5b1af946-a3e4-49e6-8c9b-b8acabdd093b','c0050001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('94739d09-0529-43a4-bcac-24d2eba4ee55','efb5229e-a95b-4a5d-b35d-27400d805862','c0030001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('ef9bb435-f929-4fc3-be11-24ed08b9fd47','4da6fc7b-fd6f-12d7-5440-027c2aeec1b3','11c6d13f-c619-4df0-97c7-a27532223fb7',N'Activa','2026-12-23T14:31:55.067'),
('798204db-f647-47c5-89f4-24ffbba099ec','51d2bb5b-ed91-e4f9-3e03-9a387c8481db','b0020001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('d92465df-4cfb-4300-9fbf-251be254956c','7926db74-3b17-4521-a553-3590e5488988','c0030001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('8822b4a6-7a58-4c95-a989-2533a1c82fc2','c179322d-6ffd-465d-8fb3-3a49d7da0022','c0050001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('407bed03-9529-4a68-91eb-2539d48bdb15','416e8e78-0115-3a92-5072-2cff6b421220','ec611e93-b251-4777-8a4a-7f8dba649e21',N'Activa','2026-12-23T14:31:55.067'),
('6fe14a2c-b90d-4454-a6bd-253d961b12b9','220deab1-ebd8-4024-9921-2658c894201f','f09983ca-abdd-496f-8b8a-973eabcb9a6e',N'Activa','2026-12-23T14:31:55.067'),
('18413ce4-c164-45b9-8f73-256e963fd117','a88a52ac-59f5-4021-8f15-ab77e46d7a1c','c0060001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('2552e58d-7374-455b-bc63-25715adb696c','79e10497-d66d-445e-8528-67ab8b3f78f8','c0010001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('f3281e2f-6113-4c1b-b0f5-259b4aef6409','f008dc4b-33dc-4be8-b8bb-35b630b09f4c','c6f17af2-5e99-4d7a-bdeb-688f0e28536a',N'Activa','2026-12-23T14:31:55.067'),
('a7a80fdf-5ccf-4a69-983a-25acf0c23230','f7ed8694-ab64-42d0-b881-ff33d9b0ac36','c6f17af2-5e99-4d7a-bdeb-688f0e28536a',N'Activa','2026-12-23T14:31:55.067'),
('1da15648-3a4e-4527-b0aa-25ba01b49ce0','efb5229e-a95b-4a5d-b35d-27400d805862','c0030001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('368eafe5-ae93-4f2a-8a0b-25c1aef93138','90680a89-6c06-4459-b22d-c241a15c292d','20418072-c776-4d01-b316-7460b6b42ee8',N'Activa','2026-12-23T14:31:55.067'),
('c49b0400-7b7c-4a0d-9e4b-25d310fd1f0d','252109c1-9e48-457f-bcea-92360ad760b8','5d82dee9-7dcc-4376-a433-c7754bba9df8',N'Activa','2026-12-23T14:31:55.067'),
('c0ea3546-ce48-42f0-9a86-26008e8d2841','bf939368-3eef-4041-88dd-a88a84f83591','647f012f-3ead-441a-b308-4a319d8b1dc8',N'Activa','2026-12-23T14:31:55.067'),
('5d4ec946-9f58-4040-9003-260482538754','a43e08e6-42e1-457c-989d-eb3ade465e1e','c0050001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('5d9dbc39-13f4-4664-8bb0-2607ebbd6bd8','b2e7a95f-2f08-4e81-ab75-8eb1577676ae','7063542d-09c9-4528-9321-d440971992f7',N'Activa','2026-12-23T14:31:55.067'),
('31604013-4715-4556-a1f8-2638f93f0e9c','54b5e538-8ef1-43f2-bc0b-7084ef3461d7','2616b206-787a-4a53-9a13-85001582c72e',N'Activa','2026-12-23T14:31:55.067'),
('82a3dc1a-c729-4571-a96e-2693a774b6f7','1fd06cf4-1dfa-430c-b8bf-2201519277cb','e3be6bff-a54c-4d8a-8496-ea02773dd551',N'Activa','2026-12-23T14:31:55.067'),
('1e57bf52-f53f-450b-9ea2-26f341a86857','581b7b13-adfe-4482-ad61-2f6be6583548','15e92930-bebc-4a64-aad3-0c93a962f64f',N'Activa','2026-12-23T14:31:55.067'),
('ea1f4173-8da3-4ef2-a7a0-270a7248aa51','cedacf6a-70a6-48b5-a327-061d3282659c','3a2da7be-802e-4514-bb1f-bcc4b95b03f3',N'Activa','2026-12-23T14:31:55.067'),
('37740a0f-2cc7-4efc-b88c-2711a826d2b3','416e8e78-0115-3a92-5072-2cff6b421220','b0020001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('c8f53891-b49a-4c78-92d3-27158c8ef89e','bb49a37e-afc4-3a56-77cc-96370950c9a2','b0020001-0000-0000-0000-000000000009',N'Activa','2026-12-23T14:31:55.067'),
('4c89489f-06c8-4ad7-bf91-271ce05a15e4','5108acae-5385-4c26-af35-0c518c515074','69841629-27b1-4106-96bf-ad0eab4e2833',N'Activa','2026-12-23T14:31:55.067'),
('a1c47aa6-8816-4c67-a064-2733b245f57c','51d2bb5b-ed91-e4f9-3e03-9a387c8481db','819c09ad-402a-43b6-8175-879c0049ba19',N'Activa','2026-12-23T14:31:55.067'),
('9439a041-bed8-42f3-8dba-27514d7dba99','c950d0e1-30dc-4f32-9407-b43a025c27be','5fb05b53-efbe-431c-b530-a2ef778d0840',N'Activa','2026-12-23T14:31:55.067'),
('332aa04f-5ed2-41e4-8d75-277e7525430e','3758fa65-27eb-4700-bd01-5ee280816fc8','a413e956-3d1a-4f79-9266-2fc4ab710082',N'Activa','2026-12-23T14:31:55.067'),
('623ea7f9-aa17-4ed7-b6be-2799056771f5','74b39207-e54a-4645-a7db-f2f05b43155f','cc7d66c5-57cf-467e-9ea8-a2f584b13a4c',N'Activa','2026-12-23T14:31:55.067'),
('07878107-68a3-4ea0-84da-27b6ab829188','5626d32c-dfce-429f-b922-176d0f7ed253','2616b206-787a-4a53-9a13-85001582c72e',N'Activa','2026-12-23T14:31:55.067'),
('a0701a16-db5c-4a09-885d-27d5cf50ff23','278b68bf-0f18-4110-b22d-7ad20f384957','1bf03008-cc9c-4d98-9b39-ff4f79e635dc',N'Activa','2026-12-23T14:31:55.067'),
('da29013d-6d15-46a4-94a9-27e3a1cc3108','cfaa697f-a1cc-e739-5ff3-d0b1adbfff3a','e5a0a915-443c-423a-8a54-2d0c16efaacc',N'Activa','2026-12-23T14:31:55.067'),
('6b5cd280-0d72-43a1-91b9-280424df555d','5108acae-5385-4c26-af35-0c518c515074','c0010001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('fb870ab8-750b-41dd-8b51-282656eee29c','a43e08e6-42e1-457c-989d-eb3ade465e1e','c0050001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('4ce588ae-b9cc-4a7c-994c-282897acc6e9','d10b2664-bcd4-4b6e-b7fc-5b90a46f802b','15e92930-bebc-4a64-aad3-0c93a962f64f',N'Activa','2026-12-23T14:31:55.067'),
('e9794a30-cb4b-4718-b9ef-282c66b193fe','cc030b92-9c8b-4e29-93fc-bc495b06447e','a779321a-f271-430e-bb60-dfbefa94bd02',N'Activa','2026-12-23T14:31:55.067'),
('468911b2-5644-4dab-9f33-284c67153634','42f9e2e2-b145-4be5-b5bd-d61d4f0f399c','c0050001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('4a7283a2-fc54-41ca-b11f-2850ec7f5ccf','80342c16-ff45-4a9b-91f2-b0bbcf82afcf','c0010001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('18983bbe-5c86-4548-b577-286c83afaa10','7926db74-3b17-4521-a553-3590e5488988','c0030001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('62fbf2b3-dd90-4a22-bf0b-286ed126891b','d7a297f3-4359-4431-a13b-2fedce35768a','a413e956-3d1a-4f79-9266-2fc4ab710082',N'Activa','2026-12-23T14:31:55.067'),
('2a36c5de-d6d3-409d-8ab0-2885d1332035','c58347d2-3e81-4ba8-b0ae-c2061e938663','4dae1257-b9e6-4b87-ac22-bbf2efae0aa6',N'Activa','2026-12-23T14:31:55.067'),
('501fca96-8759-4952-a8dd-28ae228add38','05de2cba-6697-4254-9f10-267a1268b590','cfd0ed0b-3753-4ce6-bb08-66d558019165',N'Activa','2026-12-23T14:31:55.067'),
('e1299fde-cd3f-4ce7-95cb-28bedd2edced','bf939368-3eef-4041-88dd-a88a84f83591','947c6dc3-658d-4411-a9a1-ac56e57457ac',N'Activa','2026-12-23T14:31:55.067'),
('fca5d88e-88eb-4c44-bdb0-28c33b0f9b59','0dc7865a-b3cb-4915-b952-edff4cae9e24','10fe18b5-5671-40f3-bf06-3d6f3a0a1f2d',N'Activa','2026-12-23T14:31:55.067'),
('6ea40e43-bf81-41d0-ac17-28c39ab41051','74b39207-e54a-4645-a7db-f2f05b43155f','2d4d339b-dd50-4e76-8d4c-b3f1154a506a',N'Activa','2026-12-23T14:31:55.067'),
('331de232-2fde-4d74-9704-28d951a1a2fd','8f5ca336-4c88-418f-8622-098b34a1c353','1bf03008-cc9c-4d98-9b39-ff4f79e635dc',N'Activa','2026-12-23T14:31:55.067'),
('0415fc73-db61-4d68-85b5-28f74dba503e','f9e5c16b-bf0c-4381-a7a9-f6ed61cb031f','68c832ad-5d21-44a3-9fe2-d736327cc76e',N'Activa','2026-12-23T14:31:55.067'),
('0d450e31-d2ff-49b2-a0fe-29043da00eec','1240f2ec-b0a2-43d8-ac7c-132b0d98ec54','c0050001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('af087835-e14f-4576-88e2-290ab3737036','60e51452-d234-47de-a202-5ca2d19556c4','c0060001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('9ac1c3dc-6b8c-4b53-8382-2910bca0f3c8','f24b9308-0733-e649-2cad-803487706874','88bc2a18-6331-4545-adc5-5083fb7b86ec',N'Activa','2026-12-23T14:31:55.067'),
('3e17f257-8a18-470e-8d45-2910dd21e809','61abf283-884b-43de-b64c-6c3d8577828a','83e76f4c-77e5-4b5d-be50-a4bfbd7fff33',N'Activa','2026-12-23T14:31:55.067'),
('7aacedf6-2dab-4603-b339-2910ec7f9026','8fd3eae2-1875-416f-9747-06bb7b8d87b0','c0060001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('fd07d887-c188-4724-a8c5-2918a4bdfa79','fde1bc01-2694-4f96-844f-c1f16d238b85','741fc130-b89a-4b60-96a0-05953ff7cf83',N'Activa','2026-12-23T14:31:55.067'),
('7c55d1de-388d-45eb-b765-292401618a87','59a94d45-4a94-4e5a-b905-52265341789b','11f0882c-ae9a-4b64-928b-698e03f6433a',N'Activa','2026-12-23T14:31:55.067'),
('19ab7d6c-96a1-42b3-bec3-294c79c0ea66','d3199556-dad9-a1c6-9d5f-a5d693e35f20','46d0564c-f2e7-4e7c-a4ec-82321ff02861',N'Activa','2026-12-23T14:31:55.067'),
('c17aae7b-2a03-44e2-86e5-2979b233e01f','b73b4c2f-b91c-4aa5-8dbe-640c167c588f','d7919b78-5505-446d-b710-7418b3c71122',N'Activa','2026-12-23T14:31:55.067'),
('ef497893-9bdf-4cdd-aaa9-297a58c31e1b','75275d84-b8d7-dc53-e746-568e12d291d0','c0030001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('adefcbe8-8682-43c5-a2a0-29a335c95cae','1777ce92-7fda-1005-8a15-544fe948adac','530f726e-2565-4eed-8960-126a26c9f44b',N'Activa','2026-12-23T14:31:55.067'),
('8e947ab4-cd63-43f5-9649-29bc40b86db3','adcd8088-ff8c-44a3-8858-ab4bd702d222','c0070001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('96a68765-fa8c-4b5f-af6e-2a09eebc7524','7b5711cd-4ed5-4c6f-b328-ed0b29c22b41','c0070001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('02879dd5-7a26-4076-9bcc-2a1cbc7dfc01','8fd3eae2-1875-416f-9747-06bb7b8d87b0','7d87dc0f-47b5-4308-a9de-e75fbfbd3844',N'Activa','2026-12-23T14:31:55.067'),
('feda56c0-1b81-4dcb-9e7a-2a2f4b5c88d4','278b68bf-0f18-4110-b22d-7ad20f384957','6565fc71-03ed-4bbc-b741-0d483368e6d1',N'Activa','2026-12-23T14:31:55.067'),
('3224588e-d903-45a2-bf4b-2a58d5d64820','0913bd68-707d-4a4f-9f4a-6b2544d57259','ed8ac79e-9474-4b82-a478-2eb095b06b13',N'Activa','2026-12-23T14:31:55.067')
;
INSERT INTO [aca].[Matriculas] ([Id],[EstudianteId],[SeccionId],[Estado],[FechaMatriculaUtc]) VALUES
('11956365-1ec6-4b65-9376-2a59e17924b2','74b39207-e54a-4645-a7db-f2f05b43155f','21b2d80d-98ca-4ea3-8d86-b36272a12f95',N'Activa','2026-12-23T14:31:55.067'),
('13daf013-ed0f-46aa-a548-2a5d35e30a72','d7a297f3-4359-4431-a13b-2fedce35768a','5bcadc37-9022-4108-b601-57347154ad27',N'Activa','2026-12-23T14:31:55.067'),
('bb4f0e44-6590-4f37-a015-2a6ddf2bc55f','5626d32c-dfce-429f-b922-176d0f7ed253','c0070001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('77820139-1237-4b48-ba3b-2aae6ca7faf5','676d15ee-52e5-fa34-1e4c-22defa78de46','98fd3450-5ffc-4079-9f5c-c935aa9bb6ea',N'Activa','2026-12-23T14:31:55.067'),
('e671db0f-79c7-4f36-a662-2ac7ff79ee38','aa3e2733-664b-4114-be12-879dd786f0cd','c0060001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('2bf1adbd-c00e-4784-82bc-2aed1a30bf23','2452516d-5d24-4d9d-8299-ed8b2ab6fe86','c0010001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('90ea42a3-e54c-4588-b976-2af00d95d772','581b7b13-adfe-4482-ad61-2f6be6583548','c0030001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('ab1eb63e-51a7-46c5-8d56-2b18de1e8c81','8ca69f6c-45b9-42a5-a629-e674089a02d2','7f6301dc-8ef2-4b05-8f6e-e566ce26f1f9',N'Activa','2026-12-23T14:31:55.067'),
('c6068d84-9a6c-42ee-a703-2b1a112dfe56','21b6bbc7-a99c-4671-8da3-992ba17a2b5d','88bc2a18-6331-4545-adc5-5083fb7b86ec',N'Activa','2026-12-23T14:31:55.067'),
('637df970-94d6-4e22-bc86-2b1bfbf3f6e2','9973337b-7e2a-4f1b-b6c6-4ba991c38f8f','c7286322-b0ad-4aa3-b080-811ceb0aad87',N'Activa','2026-12-23T14:31:55.067'),
('55973b63-1d89-437e-b98c-2b2ee7cf8825','2e836eb2-04c4-f662-5b3e-d1e8ba5b6791','46d0564c-f2e7-4e7c-a4ec-82321ff02861',N'Activa','2026-12-23T14:31:55.067'),
('de61f244-6729-4609-b82c-2b3995106828','3758fa65-27eb-4700-bd01-5ee280816fc8','07c0ac10-5fa8-40e9-ab54-ff30892836b2',N'Activa','2026-12-23T14:31:55.067'),
('1cb64639-0798-40fe-b958-2b455991333f','ebc402ac-10a6-4989-9f39-abad2be683c5','6630953c-02b5-44f1-beba-58df59279970',N'Activa','2026-12-23T14:31:55.067'),
('f0c4288e-cc9e-4e36-a895-2b6c2128ddc2','05de2cba-6697-4254-9f10-267a1268b590','4dae1257-b9e6-4b87-ac22-bbf2efae0aa6',N'Activa','2026-12-23T14:31:55.067'),
('870f91fd-d2d4-4801-88f2-2b7e6fe33428','cfaa697f-a1cc-e739-5ff3-d0b1adbfff3a','b0020001-0000-0000-0000-000000000011',N'Activa','2026-12-23T14:31:55.067'),
('1736ae14-9470-4865-99ec-2b90960b7f02','9973337b-7e2a-4f1b-b6c6-4ba991c38f8f','7149eb5b-d162-47d8-9ae1-c2ab22b26f48',N'Activa','2026-12-23T14:31:55.067'),
('d3bacd4d-9f2b-4c3f-95d1-2b95b736d7eb','d3199556-dad9-a1c6-9d5f-a5d693e35f20','b0020001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('80643f99-a24f-4525-995c-2ba2e52918c7','91ffb70e-9cad-435c-9878-5a1c35bf239b','5fb05b53-efbe-431c-b530-a2ef778d0840',N'Activa','2026-12-23T14:31:55.067'),
('09c51c80-143c-4208-b574-2ba82b201b0e','252109c1-9e48-457f-bcea-92360ad760b8','741fc130-b89a-4b60-96a0-05953ff7cf83',N'Activa','2026-12-23T14:31:55.067'),
('13219c64-f2e5-44d0-8a36-2bb84a379593','4049963b-e25e-419b-9dd9-ac0f532f64c4','6f34fe27-3a93-4693-b2ae-489b5633902b',N'Activa','2026-12-23T14:31:55.067'),
('dfc9806a-c0df-40ef-8950-2bcfc62249ba','60e51452-d234-47de-a202-5ca2d19556c4','c0060001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('e8e01d89-620f-4653-bc43-2bd85f5ff584','b73b4c2f-b91c-4aa5-8dbe-640c167c588f','c0060001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('de183c9c-63a7-460c-a9a2-2bd88ca343ab','b0eaf055-f890-4d0c-9cca-acbb6d70bfcf','a25bf876-cb5d-4f56-9033-1abc8b196c46',N'Activa','2026-12-23T14:31:55.067'),
('289639b5-6fc6-4c78-a57d-2c4b4ddc0172','90680a89-6c06-4459-b22d-c241a15c292d','c0010001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('34455bbd-bacf-4683-9dd7-2c5c0adfc8fa','0cd7e5c4-2ebe-4025-9406-5c943c66817f','2d4d339b-dd50-4e76-8d4c-b3f1154a506a',N'Activa','2026-12-23T14:31:55.067'),
('92006910-2319-4fee-9554-2c71b60538e7','d7a297f3-4359-4431-a13b-2fedce35768a','c0020001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('9e3f82c6-5fa2-4c70-8201-2ca6605d9c64','ebc402ac-10a6-4989-9f39-abad2be683c5','c0010001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('f64ffdc3-f495-4cc9-b7dd-2cbe2ab5df50','e13e1e19-1b1b-40ae-a659-e89301793f97','5fb05b53-efbe-431c-b530-a2ef778d0840',N'Activa','2026-12-23T14:31:55.067'),
('6edacf11-a06c-4e7a-9510-2cbf66043517','4049963b-e25e-419b-9dd9-ac0f532f64c4','c0060001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('58f48b2e-7f53-41ab-9149-2ccaa4ee8bd0','526e22ba-ac7c-402a-af04-0cde97f3e6c3','c6f17af2-5e99-4d7a-bdeb-688f0e28536a',N'Activa','2026-12-23T14:31:55.067'),
('a024bd9a-cb95-46f8-bb62-2cfe4cdaf2ec','acc0b633-c1a2-4b58-8f0b-1b1a5ec420c3','7efd5919-8184-4103-89b1-f339f585809e',N'Activa','2026-12-23T14:31:55.067'),
('f6e9d14d-be01-44f1-8fb3-2d04dfbdcd2b','dbffeaf0-c489-4f40-b502-e6d2ec4b815d','444aca47-67ca-4d06-a2ee-98764a86aa3a',N'Activa','2026-12-23T14:31:55.067'),
('c287bbdf-f51b-4f5d-95ad-2d0ed9fcd4ed','51d2bb5b-ed91-e4f9-3e03-9a387c8481db','b0020001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('28140de6-bbf2-4f63-9a70-2d20ae4c65ab','490debb7-7ec5-d909-7c50-93ec9be61319','1989f07c-aef2-4eda-b98a-7562984acb46',N'Activa','2026-12-23T14:31:55.067'),
('4ef5fbec-82c4-455c-84aa-2d3adaa58d08','a43e08e6-42e1-457c-989d-eb3ade465e1e','3a2da7be-802e-4514-bb1f-bcc4b95b03f3',N'Activa','2026-12-23T14:31:55.067'),
('60fc4c13-cac7-44c4-8741-2d3e341166b5','4b6641c5-8aff-0667-f4e3-fabb17f172d9','869cf256-e07a-48a0-b9f5-81c20a71d968',N'Activa','2026-12-23T14:31:55.067'),
('4dd40d5e-b96b-40c1-b507-2d6d957326a4','91ffb70e-9cad-435c-9878-5a1c35bf239b','2de9ff74-8edc-49a7-90d9-e9e0db5e36fb',N'Activa','2026-12-23T14:31:55.067'),
('f5d36832-84ee-484c-80b9-2d8bed6b1937','1d2311a0-4aa2-4329-8620-a6a523c95031','1029af25-c609-4403-ab01-1bdd6173a2f6',N'Activa','2026-12-23T14:31:55.067'),
('d2b7ded1-eed6-4031-a7be-2daffada7736','0dc7865a-b3cb-4915-b952-edff4cae9e24','07c0ac10-5fa8-40e9-ab54-ff30892836b2',N'Activa','2026-12-23T14:31:55.067'),
('34c3f5fc-dcbb-4de9-8998-2db0c12e6527','1240f2ec-b0a2-43d8-ac7c-132b0d98ec54','c0050001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('9cc141b9-56af-4159-8639-2db1edea9f00','42f9e2e2-b145-4be5-b5bd-d61d4f0f399c','379f69cd-2430-466d-b239-b170dd160c40',N'Activa','2026-12-23T14:31:55.067'),
('c04f51d5-42ba-4f39-83ea-2db454e3fe39','3ffc4e6f-0485-4fa4-9aec-2acd9fddcfa9','2616b206-787a-4a53-9a13-85001582c72e',N'Activa','2026-12-23T14:31:55.067'),
('c8d9f199-b444-412c-8c43-2df52af53bb6','e1b20322-a39a-4fad-b0d7-ce086fa2a887','68c832ad-5d21-44a3-9fe2-d736327cc76e',N'Activa','2026-12-23T14:31:55.067'),
('2341fc2d-ffdb-4fbb-8d28-2e0f1c6a7555','0baea420-f0c0-aae1-7b49-132e8be7cb25','b0020001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('d3b81d97-536e-41b1-8373-2e4bb864da90','490debb7-7ec5-d909-7c50-93ec9be61319','b0020001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('b7a5e31d-ba39-48b6-9c3f-2e5fab00160c','cedacf6a-70a6-48b5-a327-061d3282659c','e3f1c60d-ce66-4b3b-acd5-ada29f18f9be',N'Activa','2026-12-23T14:31:55.067'),
('256fb774-89f9-4a9a-9a4c-2e653ce4f035','41d2a329-2e96-4a9b-857a-0eef24fb9858','cc105f2f-7347-4f70-b941-6631e0fc92c8',N'Activa','2026-12-23T14:31:55.067'),
('dd81bbd0-57aa-469b-a760-2e69c6eb1cea','d897f1b8-a9ef-487a-8a3a-0f5316e203a9','c0030001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('60c59502-7ce4-4480-852c-2e6cce83b622','adcd8088-ff8c-44a3-8858-ab4bd702d222','ca72516a-3035-4272-8452-5c0704712b0d',N'Activa','2026-12-23T14:31:55.067'),
('b35221d1-7e42-4b64-ba2e-2e95c183a6db','1cdb9514-7f11-41e7-a106-bb79d92c6d1e','c0020001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('36a03117-b7cc-415e-aba2-2e98c7bbb8d5','d897f1b8-a9ef-487a-8a3a-0f5316e203a9','c0030001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('1db0f997-f187-4c8c-8f66-2e9df4049a6d','8fd3eae2-1875-416f-9747-06bb7b8d87b0','947c6dc3-658d-4411-a9a1-ac56e57457ac',N'Activa','2026-12-23T14:31:55.067'),
('d7f43cb2-5085-4775-86f2-2ed8239c4cf6','b0eaf055-f890-4d0c-9cca-acbb6d70bfcf','c0070001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('696589ef-3f1a-4b47-aaa4-2ee6109d4b0a','c179322d-6ffd-465d-8fb3-3a49d7da0022','cc7d66c5-57cf-467e-9ea8-a2f584b13a4c',N'Activa','2026-12-23T14:31:55.067'),
('3121fe5a-5ad6-4dc4-b285-2ee73afbdf66','aa3e2733-664b-4114-be12-879dd786f0cd','544c8345-e987-4a3e-86f2-2cfec9091061',N'Activa','2026-12-23T14:31:55.067'),
('bbf56035-595c-4f09-926d-2ee86bc8b077','c940757a-80f7-4bf1-ad01-3f3e292c176e','ca72516a-3035-4272-8452-5c0704712b0d',N'Activa','2026-12-23T14:31:55.067'),
('bc1d6582-c0c4-49ae-8f7a-2f19cf6d2a32','75275d84-b8d7-dc53-e746-568e12d291d0','15e92930-bebc-4a64-aad3-0c93a962f64f',N'Activa','2026-12-23T14:31:55.067'),
('7fe5affa-714e-4f63-a1ff-2f246ca1ea9b','2f301a64-a908-40dc-a7c2-da9c0463262e','dbe34262-771a-4807-a417-0657eb66fd6b',N'Activa','2026-12-23T14:31:55.067'),
('75522f96-0ab9-490a-9bd7-2f309d594204','1cdb9514-7f11-41e7-a106-bb79d92c6d1e','226be970-e50f-4c50-b257-359d92b49767',N'Activa','2026-12-23T14:31:55.067'),
('43dd5e4b-1563-4904-9bdc-2f3bb6a9c922','3758fa65-27eb-4700-bd01-5ee280816fc8','226be970-e50f-4c50-b257-359d92b49767',N'Activa','2026-12-23T14:31:55.067'),
('97a25988-6631-44c3-a2bb-2f4d85acbfd2','efb5229e-a95b-4a5d-b35d-27400d805862','c0030001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('64973c25-3093-4db7-919b-2f6503813b3e','af2ae2a7-52b1-4c96-9471-b32c9daa480a','647f012f-3ead-441a-b308-4a319d8b1dc8',N'Activa','2026-12-23T14:31:55.067'),
('1ade52d1-a532-4c0c-8167-2f9973205d8e','adcd8088-ff8c-44a3-8858-ab4bd702d222','c0070001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('38907346-5575-432b-b142-2fae84fd3529','efb5229e-a95b-4a5d-b35d-27400d805862','c0030001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('6bb8c165-06c6-426d-b5b2-2ffd9eeb434f','4911ca6e-cf97-4970-9117-9d9ce5a06866','83e76f4c-77e5-4b5d-be50-a4bfbd7fff33',N'Activa','2026-12-23T14:31:55.067'),
('f55d0e97-21ba-4c42-b8f4-300e56778c78','b9c8f408-ef98-74fa-cdd8-b8b173be2af5','b0020001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('86fccf03-c9c0-4b40-af26-301174c96c89','0daebe7f-43ee-444b-8465-c78414dadf07','cc7d66c5-57cf-467e-9ea8-a2f584b13a4c',N'Activa','2026-12-23T14:31:55.067'),
('9c49be47-f016-45cf-82c2-304d8ff8db41','371f1267-41bd-4667-8f52-7589b6f3c8f5','d2214227-a5b1-4bc6-8547-2c4c07f282bf',N'Activa','2026-12-23T14:31:55.067'),
('fef0ea33-111c-49c1-81e1-3063a1b64b1e','d9ce63ee-ffa6-4408-8225-04cb009cd34e','c0030001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('5764358c-3c27-4a8f-a3d6-3097558a4bd3','c950d0e1-30dc-4f32-9407-b43a025c27be','ca72516a-3035-4272-8452-5c0704712b0d',N'Activa','2026-12-23T14:31:55.067'),
('ae45e43c-1b05-49b9-9a0e-30a10f603753','220deab1-ebd8-4024-9921-2658c894201f','c0030001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('5e03e80d-753e-4f6c-ad28-30a1e2d1a493','80342c16-ff45-4a9b-91f2-b0bbcf82afcf','20418072-c776-4d01-b316-7460b6b42ee8',N'Activa','2026-12-23T14:31:55.067'),
('3103d13e-8936-468c-8d6a-30a46637c8ff','dcb01fc2-513e-43f5-b800-42a8abcec769','c0020001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('c3c076ee-d3f8-4f5b-8277-30b82649c132','41d2a329-2e96-4a9b-857a-0eef24fb9858','1b8c76c9-45d0-44e5-bc09-9d0946b1e18a',N'Activa','2026-12-23T14:31:55.067'),
('c9cc17fc-d7b4-4b58-9252-30d9678fabb0','1831e58c-19f7-45f1-9ca0-93b1f128295d','c0030001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('530a0626-4238-4e82-aab0-30edc2c2bd10','0dc7865a-b3cb-4915-b952-edff4cae9e24','c0020001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('c1c60d7a-1812-4a3d-90e3-31068546120b','7926db74-3b17-4521-a553-3590e5488988','f09983ca-abdd-496f-8b8a-973eabcb9a6e',N'Activa','2026-12-23T14:31:55.067'),
('05ac5774-4ab1-422f-9e05-311263da3203','9d3249fb-e5ab-46c0-867c-370b0ec2e067','c0060001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('da14f74f-e015-4a52-ba43-313921a9ac30','f9e5c16b-bf0c-4381-a7a9-f6ed61cb031f','c0060001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('a8f989cf-12da-4c22-87d1-31557f76fe25','af2ae2a7-52b1-4c96-9471-b32c9daa480a','947c6dc3-658d-4411-a9a1-ac56e57457ac',N'Activa','2026-12-23T14:31:55.067'),
('e74746b4-4dc5-4ee2-be4f-315883dc8993','2d780848-6cf2-41a3-adf6-389d65c3fb9a','c0010001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('99c078b7-d5e8-41b1-93c5-31835d0aab95','8f5ca336-4c88-418f-8622-098b34a1c353','c0060001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('37503c10-b6ea-4cf3-b119-3192fa8fe1f6','5b1af946-a3e4-49e6-8c9b-b8acabdd093b','7f6301dc-8ef2-4b05-8f6e-e566ce26f1f9',N'Activa','2026-12-23T14:31:55.067'),
('768ff89c-52ca-4ad5-9855-3194e443b9bc','5626d32c-dfce-429f-b922-176d0f7ed253','cfd0ed0b-3753-4ce6-bb08-66d558019165',N'Activa','2026-12-23T14:31:55.067'),
('580245c4-3247-47db-a021-3195c10625b6','bb49a37e-afc4-3a56-77cc-96370950c9a2','6bc49248-b494-4ac5-bcad-6d74418343d5',N'Activa','2026-12-23T14:31:55.067'),
('b2157383-c764-471a-8bb3-31a69fb87615','efb5229e-a95b-4a5d-b35d-27400d805862','c0030001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('706d1cea-8063-431d-a4c6-31ab9972eaf1','8fd3eae2-1875-416f-9747-06bb7b8d87b0','6565fc71-03ed-4bbc-b741-0d483368e6d1',N'Activa','2026-12-23T14:31:55.067'),
('e73617f9-b9c1-4e99-8585-31b6d1affb06','51040a8b-c8cf-f38c-4c50-d458b3084edc','b0020001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('d32b6e49-9482-494c-9c4c-31c0ecfa753d','ebc402ac-10a6-4989-9f39-abad2be683c5','7efd5919-8184-4103-89b1-f339f585809e',N'Activa','2026-12-23T14:31:55.067'),
('f965d901-f3b0-46d3-821b-31c3d50c5dcb','ca6f1672-e348-cbbf-36cc-40dbf6a55051','ec611e93-b251-4777-8a4a-7f8dba649e21',N'Activa','2026-12-23T14:31:55.067'),
('4b4c72c9-3452-4906-8ffc-31e0815cadef','b9c8f408-ef98-74fa-cdd8-b8b173be2af5','46d0564c-f2e7-4e7c-a4ec-82321ff02861',N'Activa','2026-12-23T14:31:55.067'),
('f44d6f25-b034-438f-a832-31e4d3d999f2','6b103a01-8a9d-e27a-e729-cd71157c2a97','b0020001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('6d6a298f-ee44-4cfd-a62d-31e6d3fc096a','78da8455-79d6-4f7b-8d45-c0e0947e0fea','90bf7d17-4abe-4250-8aae-6a4cfbe04288',N'Activa','2026-12-23T14:31:55.067'),
('625baa10-5d63-44e9-9317-321062489eb3','e6f1671b-9d3e-43e7-b925-943ceff8bf02','cfd0ed0b-3753-4ce6-bb08-66d558019165',N'Activa','2026-12-23T14:31:55.067'),
('34a124cf-3674-4600-acc7-32124b139c4c','d3199556-dad9-a1c6-9d5f-a5d693e35f20','b0020001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('88cf0846-328a-4764-8725-3218edfcb623','3720420e-ed5f-4ae1-bcf8-6408da6039dd','c3eb502f-cecf-40fb-b988-c0282b872d7e',N'Activa','2026-12-23T14:31:55.067'),
('29186a5a-12ed-4dfc-a24e-3264f3b9af68','59a94d45-4a94-4e5a-b905-52265341789b','c0030001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('f635ffb9-bef1-44d7-a443-3273b1824f35','bf939368-3eef-4041-88dd-a88a84f83591','7d87dc0f-47b5-4308-a9de-e75fbfbd3844',N'Activa','2026-12-23T14:31:55.067'),
('b6944b2b-c1be-46c7-bbc2-3292c0f60a5e','d10b2664-bcd4-4b6e-b7fc-5b90a46f802b','b83894c5-bfff-41c7-9312-7b0dd1dcd1af',N'Activa','2026-12-23T14:31:55.067'),
('ab754cee-b2f4-4875-a637-32a9fa6850cd','44c1e2ca-5dab-43e9-913e-b41a867c1337','e3be6bff-a54c-4d8a-8496-ea02773dd551',N'Activa','2026-12-23T14:31:55.067'),
('5ce0b132-fe19-4381-86b6-32c6a7596d1a','5b1af946-a3e4-49e6-8c9b-b8acabdd093b','c6f17af2-5e99-4d7a-bdeb-688f0e28536a',N'Activa','2026-12-23T14:31:55.067'),
('5989a207-cea8-46bb-b8cb-32dab7a654eb','41d2a329-2e96-4a9b-857a-0eef24fb9858','c0010001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('e0b529b4-bbf8-4a39-9de6-32e02ca7aef7','0dc7865a-b3cb-4915-b952-edff4cae9e24','c0020001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('12c0e77c-4340-4ca4-b005-32e7d1ade022','42f9e2e2-b145-4be5-b5bd-d61d4f0f399c','c6f17af2-5e99-4d7a-bdeb-688f0e28536a',N'Activa','2026-12-23T14:31:55.067'),
('5daf9d14-5f6d-448e-b900-330969013b40','3758fa65-27eb-4700-bd01-5ee280816fc8','c0020001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('7dc8a653-7ba2-4fc0-98be-3317f6efcd07','5626d32c-dfce-429f-b922-176d0f7ed253','c0070001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('9a20fea1-a457-4c75-9804-331cac893b37','4a574336-3d5b-a24d-97e4-482a0a66bb7d','869cf256-e07a-48a0-b9f5-81c20a71d968',N'Activa','2026-12-23T14:31:55.067'),
('19018081-7c82-48ad-bf29-331e1bc612d3','676d15ee-52e5-fa34-1e4c-22defa78de46','e5a0a915-443c-423a-8a54-2d0c16efaacc',N'Activa','2026-12-23T14:31:55.067'),
('3d330b97-c021-48d0-b2cf-331edc1fcccd','c179322d-6ffd-465d-8fb3-3a49d7da0022','da3d46b8-cb99-46b4-bdc9-51ad616467c6',N'Activa','2026-12-23T14:31:55.067'),
('b2f585f2-8080-40d8-9246-3342a45149f1','c940757a-80f7-4bf1-ad01-3f3e292c176e','c0070001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('dd0d5c70-5ce8-4182-9f1a-334b00b8d5b7','75275d84-b8d7-dc53-e746-568e12d291d0','5d82dee9-7dcc-4376-a433-c7754bba9df8',N'Activa','2026-12-23T14:31:55.067'),
('4152e601-7caf-447e-8571-3366e9a405d4','d73bc08c-06db-4ce0-b374-e676fad402b0','07c0ac10-5fa8-40e9-ab54-ff30892836b2',N'Activa','2026-12-23T14:31:55.067'),
('b3281c22-2b27-485c-b1bb-3371239eb383','ca6f1672-e348-cbbf-36cc-40dbf6a55051','6bc49248-b494-4ac5-bcad-6d74418343d5',N'Activa','2026-12-23T14:31:55.067'),
('d4b52b09-d819-4b09-baf2-33722c0a3c85','51d2bb5b-ed91-e4f9-3e03-9a387c8481db','1989f07c-aef2-4eda-b98a-7562984acb46',N'Activa','2026-12-23T14:31:55.067'),
('b31ecb27-0988-4905-bb1a-3385336c172b','aa3e2733-664b-4114-be12-879dd786f0cd','83e76f4c-77e5-4b5d-be50-a4bfbd7fff33',N'Activa','2026-12-23T14:31:55.067'),
('7ffb1d12-d23a-4b0c-b41a-338f35f9a4ae','79e10497-d66d-445e-8528-67ab8b3f78f8','dbe34262-771a-4807-a417-0657eb66fd6b',N'Activa','2026-12-23T14:31:55.067'),
('b65f88b8-52b8-4c9b-92c9-33aaa41e2e0c','b2e7a95f-2f08-4e81-ab75-8eb1577676ae','2de9ff74-8edc-49a7-90d9-e9e0db5e36fb',N'Activa','2026-12-23T14:31:55.067'),
('e4366529-a5e9-4d8e-b417-33b27317262b','676d15ee-52e5-fa34-1e4c-22defa78de46','b0020001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('0a9e1eda-988a-4469-b9de-33bd14c72460','44c1e2ca-5dab-43e9-913e-b41a867c1337','7f6301dc-8ef2-4b05-8f6e-e566ce26f1f9',N'Activa','2026-12-23T14:31:55.067'),
('752e5490-50db-4b19-8361-33c91d202986','9ba9a5fb-c3b8-b2f1-1e78-ce7857bec81c','46d0564c-f2e7-4e7c-a4ec-82321ff02861',N'Activa','2026-12-23T14:31:55.067'),
('8aaca52d-ddde-48f6-9f12-33dfde89665a','4049963b-e25e-419b-9dd9-ac0f532f64c4','c0060001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('9dfbcb08-1415-4068-baf9-33e05b8c8881','efb5229e-a95b-4a5d-b35d-27400d805862','aa3bbf8b-17f4-45db-90d4-97c93cdbda57',N'Activa','2026-12-23T14:31:55.067'),
('1667cc3e-e38e-4ce0-82b2-33e820e13f7a','41d2a329-2e96-4a9b-857a-0eef24fb9858','c0010001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('e9a9dd8b-36c2-495c-8331-33f3e581cfdc','278b68bf-0f18-4110-b22d-7ad20f384957','d7919b78-5505-446d-b710-7418b3c71122',N'Activa','2026-12-23T14:31:55.067'),
('cea68e79-6d82-4f9f-a06a-33fedf34fa21','4a574336-3d5b-a24d-97e4-482a0a66bb7d','6bc49248-b494-4ac5-bcad-6d74418343d5',N'Activa','2026-12-23T14:31:55.067'),
('338ee850-c1c1-4439-b1f7-33ff71b84693','4049963b-e25e-419b-9dd9-ac0f532f64c4','1bf03008-cc9c-4d98-9b39-ff4f79e635dc',N'Activa','2026-12-23T14:31:55.067'),
('979100e4-2c85-4867-a5e1-340fab927e4e','a88a52ac-59f5-4021-8f15-ab77e46d7a1c','947c6dc3-658d-4411-a9a1-ac56e57457ac',N'Activa','2026-12-23T14:31:55.067'),
('83178869-bfb6-43d6-a81d-341828cbfe1f','6fba10b1-3bc8-480a-9a3e-d78c3927e1b3','647f012f-3ead-441a-b308-4a319d8b1dc8',N'Activa','2026-12-23T14:31:55.067'),
('d7d84fe6-6626-4b90-9b17-3428b6ac22c5','f7ed8694-ab64-42d0-b881-ff33d9b0ac36','7f6301dc-8ef2-4b05-8f6e-e566ce26f1f9',N'Activa','2026-12-23T14:31:55.067'),
('9e347985-ed29-454c-a6f0-344565992fe6','4da49369-fc25-4462-9160-585cf0fdf471','2616b206-787a-4a53-9a13-85001582c72e',N'Activa','2026-12-23T14:31:55.067'),
('e4a63f0b-9b11-418f-975e-344a6c656722','3720420e-ed5f-4ae1-bcf8-6408da6039dd','c0050001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('e6141a1f-d0d5-4899-b286-344f580fad48','a88a52ac-59f5-4021-8f15-ab77e46d7a1c','88939ecd-7b36-4815-9a1d-f87d805c3236',N'Activa','2026-12-23T14:31:55.067'),
('43595ee7-8ac1-43b6-97dd-346cac894d33','e13e1e19-1b1b-40ae-a659-e89301793f97','c0070001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('3c12881a-72ea-48c6-863a-348398593961','7b5711cd-4ed5-4c6f-b328-ed0b29c22b41','c7286322-b0ad-4aa3-b080-811ceb0aad87',N'Activa','2026-12-23T14:31:55.067'),
('8e0383a7-f355-4b68-947a-34c4de6a6dfc','f9e5c16b-bf0c-4381-a7a9-f6ed61cb031f','c0060001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('c3ab3239-98ff-4e24-b059-34ca844b4361','b2e7a95f-2f08-4e81-ab75-8eb1577676ae','3e6d49fe-0082-43ca-b61a-663a984378b4',N'Activa','2026-12-23T14:31:55.067'),
('67abbbe2-de99-49a1-ae51-34ce272c393a','c179322d-6ffd-465d-8fb3-3a49d7da0022','2d4d339b-dd50-4e76-8d4c-b3f1154a506a',N'Activa','2026-12-23T14:31:55.067'),
('0060754a-f91d-4f85-9865-34e1e55a0786','95ae7f78-1090-490d-bd20-31f38427d8f1','c275b606-b8f9-4484-8485-800f214fd1f6',N'Activa','2026-12-23T14:31:55.067'),
('f858b4a0-4d7f-4f44-b3a5-34fe3b78d437','8f5ca336-4c88-418f-8622-098b34a1c353','d2214227-a5b1-4bc6-8547-2c4c07f282bf',N'Activa','2026-12-23T14:31:55.067'),
('a4ccaa16-f65e-49b9-9181-3504c3dfb335','8ca69f6c-45b9-42a5-a629-e674089a02d2','e3f1c60d-ce66-4b3b-acd5-ada29f18f9be',N'Activa','2026-12-23T14:31:55.067'),
('5680bf6d-147d-441e-a641-35073aff4cd0','17b5401d-f890-4dae-92b6-d46ca38a4acf','a413e956-3d1a-4f79-9266-2fc4ab710082',N'Activa','2026-12-23T14:31:55.067'),
('cb36bdb5-c596-4b11-b2b0-35274f5c1fd3','79e10497-d66d-445e-8528-67ab8b3f78f8','c0010001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('1248bf7c-f272-49df-83e8-3547d94ec136','2e836eb2-04c4-f662-5b3e-d1e8ba5b6791','b0020001-0000-0000-0000-000000000009',N'Activa','2026-12-23T14:31:55.067'),
('96fb897a-4616-4eec-bf3a-357b8185b2df','3c35ac6e-af41-4273-a7c5-1a4a9ede2340','82df2b81-ce19-4760-b205-cf8abc114efe',N'Activa','2026-12-23T14:31:55.067'),
('cd76ea5b-9c48-4a24-aefe-35a276a8e95a','ce37ed95-3be9-4eec-92e9-a03933f8d4e0','43e3a386-c6ee-4362-b059-25a64e6a0822',N'Activa','2026-12-23T14:31:55.067'),
('fbb178a4-05b7-46d3-9355-35a4bd585e60','5b1af946-a3e4-49e6-8c9b-b8acabdd093b','23044873-faff-4710-aa90-a36099ade0ff',N'Activa','2026-12-23T14:31:55.067'),
('37015242-952d-453d-b411-35a5a1ce831d','4da6fc7b-fd6f-12d7-5440-027c2aeec1b3','b0020001-0000-0000-0000-000000000011',N'Activa','2026-12-23T14:31:55.067'),
('88430f20-4055-46d8-8eb9-35bdf3cde785','f32b447b-e34e-0b56-fccc-e70e86ae614c','b0020001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('cf4357f6-350d-44c5-8998-35cb622bc101','a85a8f6f-6b38-9728-0499-34af212a08cf','b0020001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('aece8cdd-012d-4f7b-afe8-35d0235ebc27','416e8e78-0115-3a92-5072-2cff6b421220','b0020001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('7fcde5d9-fffc-48c7-822a-35d9de571936','79e10497-d66d-445e-8528-67ab8b3f78f8','c0010001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('f3ffde38-a424-4bd9-9d26-35da9275e34f','6fba10b1-3bc8-480a-9a3e-d78c3927e1b3','c0060001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('4df40b19-216e-453d-ae08-35df8a9c9aac','d10b2664-bcd4-4b6e-b7fc-5b90a46f802b','c0030001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('cecbbc65-1960-4c0c-b6e6-35e0f45baea2','af2ae2a7-52b1-4c96-9471-b32c9daa480a','544c8345-e987-4a3e-86f2-2cfec9091061',N'Activa','2026-12-23T14:31:55.067'),
('190153d6-5e42-47be-9592-35eac1977b39','4b6641c5-8aff-0667-f4e3-fabb17f172d9','b0020001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('da20e727-1d43-45a6-917e-35ec1063baa5','2d780848-6cf2-41a3-adf6-389d65c3fb9a','c0010001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('c66644e8-f117-4cbd-ac64-35f80207237c','779cfc42-52a6-4d82-a7c9-195bd0ab5bee','241bf23c-c6f0-4eaa-8f26-04f323b93c47',N'Activa','2026-12-23T14:31:55.067'),
('eac8d742-5a54-4339-87a3-35fd75ee3567','4911ca6e-cf97-4970-9117-9d9ce5a06866','c0060001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('c272fa40-e266-4560-a548-361d887c9189','52f8e7c5-3242-43cf-ba10-ac3c2ab33f33','1b8c76c9-45d0-44e5-bc09-9d0946b1e18a',N'Activa','2026-12-23T14:31:55.067'),
('d7d86daa-12d7-4951-9e27-362046e7b22b','f24b9308-0733-e649-2cad-803487706874','c0010001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('13fdb996-b857-4648-8285-3622176587ca','5960d6df-7dfa-4da7-8689-37504d62d1e2','5b1b8234-ec00-49cf-88e7-b97e333b7506',N'Activa','2026-12-23T14:31:55.067'),
('b1e91353-2a8e-4f42-9816-36263ce97814','581b7b13-adfe-4482-ad61-2f6be6583548','c0030001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('686a3270-b65f-49d3-a5f7-363eb1a675fa','f7ed8694-ab64-42d0-b881-ff33d9b0ac36','20343bcb-78f9-4151-923d-56049f795e32',N'Activa','2026-12-23T14:31:55.067'),
('b64d8ff9-0686-4d75-afb3-365d676d1d28','4f51d84e-cea7-49a3-8738-7acc694f5811','c0010001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('883e03fa-a99f-4002-9e38-368ebd5bfd37','6bd30820-7f2c-7ad5-12c1-612676b9d7b8','b0020001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('4a3d4025-d9ef-4b89-b337-36aeddb707f2','0913bd68-707d-4a4f-9f4a-6b2544d57259','727e7150-4ade-4a25-870e-62af6ba50f52',N'Activa','2026-12-23T14:31:55.067'),
('98469968-d553-426f-ae43-36bf047f279c','bb49a37e-afc4-3a56-77cc-96370950c9a2','46d0564c-f2e7-4e7c-a4ec-82321ff02861',N'Activa','2026-12-23T14:31:55.067'),
('ff3eb653-a237-4570-984e-36d5e12400fc','52341011-2a40-c95e-de6a-13b36a955f9c','819c09ad-402a-43b6-8175-879c0049ba19',N'Activa','2026-12-23T14:31:55.067'),
('b38c78f6-1a7a-484a-9416-373677c1d811','ca6f1672-e348-cbbf-36cc-40dbf6a55051','b0020001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('7747b51b-cd82-48f8-99ec-375e34ef4cff','f008dc4b-33dc-4be8-b8bb-35b630b09f4c','c0050001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('6b472c97-35a1-42fb-8e0f-376ea5c270c1','ca6f1672-e348-cbbf-36cc-40dbf6a55051','b0020001-0000-0000-0000-000000000011',N'Activa','2026-12-23T14:31:55.067'),
('d69b9c0f-2ed9-46fa-ba4e-37943f8cefca','8f5ca336-4c88-418f-8622-098b34a1c353','c0060001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('8e0a7f62-d5af-4654-8aca-3796589291a5','676d15ee-52e5-fa34-1e4c-22defa78de46','1989f07c-aef2-4eda-b98a-7562984acb46',N'Activa','2026-12-23T14:31:55.067'),
('48e87e21-6dd9-4131-a23c-37c3e92bc02e','acc0b633-c1a2-4b58-8f0b-1b1a5ec420c3','1029af25-c609-4403-ab01-1bdd6173a2f6',N'Activa','2026-12-23T14:31:55.067'),
('15828c7b-a5f5-4a86-b8c1-37cb27d8ad38','e13e1e19-1b1b-40ae-a659-e89301793f97','c0070001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('0a865de8-3379-42c3-949c-37cfc9ad935a','61abf283-884b-43de-b64c-6c3d8577828a','5c0eef9c-f526-4fcb-a3cc-3c035506ed80',N'Activa','2026-12-23T14:31:55.067'),
('ca025d20-98b7-41cf-9153-37d6da3bb140','6bd30820-7f2c-7ad5-12c1-612676b9d7b8','11c6d13f-c619-4df0-97c7-a27532223fb7',N'Activa','2026-12-23T14:31:55.067'),
('cb23d175-cb59-4351-be00-37e40b394215','0dc7865a-b3cb-4915-b952-edff4cae9e24','4b9d2b71-cd75-4ce7-a528-e71be086e761',N'Activa','2026-12-23T14:31:55.067'),
('09087279-0673-42d7-8bb2-388c9b364882','c3f83ac4-3d04-46de-bc5d-fa8d8b7208b6','a779321a-f271-430e-bb60-dfbefa94bd02',N'Activa','2026-12-23T14:31:55.067'),
('7ef87c38-4dca-404e-96a9-3898540e751d','d73bc08c-06db-4ce0-b374-e676fad402b0','c0020001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('cc74bf07-f7bb-4fde-a267-389c8d2cf44b','526e22ba-ac7c-402a-af04-0cde97f3e6c3','23044873-faff-4710-aa90-a36099ade0ff',N'Activa','2026-12-23T14:31:55.067'),
('cf477cf1-772f-4e1f-b21d-38a6b55c7104','17b5401d-f890-4dae-92b6-d46ca38a4acf','10fe18b5-5671-40f3-bf06-3d6f3a0a1f2d',N'Activa','2026-12-23T14:31:55.067'),
('19d99325-eced-494b-a5f3-38a8c5639c27','9ba9a5fb-c3b8-b2f1-1e78-ce7857bec81c','cddd8381-1d33-4f29-a9cc-cea3b0891478',N'Activa','2026-12-23T14:31:55.067'),
('6238de5c-c2ec-444f-a56d-38d786feb302','79e10497-d66d-445e-8528-67ab8b3f78f8','c0010001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('45cc9a40-2bc4-4926-b8de-39122b3d05a3','c58347d2-3e81-4ba8-b0ae-c2061e938663','cbec1b80-bc8c-4f4d-889a-02ffa985d5ab',N'Activa','2026-12-23T14:31:55.067'),
('8fd6f465-1d29-4e9b-bb50-3916fd6dd796','1831e58c-19f7-45f1-9ca0-93b1f128295d','c0030001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('b430eaac-9816-4262-b2fc-39246b06f5c6','1831e58c-19f7-45f1-9ca0-93b1f128295d','c0030001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('8cb3e48b-c186-4225-96c2-393bc716388a','fe1a8dfb-1962-473e-8247-27434eb3ba23','d49a1f85-721d-479a-824a-791621b666be',N'Activa','2026-12-23T14:31:55.067'),
('e5dcad92-1aff-444d-9416-395660c631c1','779cfc42-52a6-4d82-a7c9-195bd0ab5bee','c0020001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('70be1dfa-7975-4832-9b47-395d2515e515','b73b4c2f-b91c-4aa5-8dbe-640c167c588f','544c8345-e987-4a3e-86f2-2cfec9091061',N'Activa','2026-12-23T14:31:55.067'),
('8448f3e2-4987-498a-8644-396d0812b028','6fba10b1-3bc8-480a-9a3e-d78c3927e1b3','7d87dc0f-47b5-4308-a9de-e75fbfbd3844',N'Activa','2026-12-23T14:31:55.067'),
('b99b9f72-eca7-4f25-a64c-396da8c0f9d8','60e51452-d234-47de-a202-5ca2d19556c4','c0060001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('0bb52b5c-d6c7-46d1-a69f-3977c81a346e','c179322d-6ffd-465d-8fb3-3a49d7da0022','7f6301dc-8ef2-4b05-8f6e-e566ce26f1f9',N'Activa','2026-12-23T14:31:55.067'),
('8015197b-d077-46d3-a0ce-398abf455af3','54b5e538-8ef1-43f2-bc0b-7084ef3461d7','c0070001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('c2f368cb-218c-4702-be31-39acd47ff4e9','fe1a8dfb-1962-473e-8247-27434eb3ba23','93318cda-351d-4196-a260-70e889d51276',N'Activa','2026-12-23T14:31:55.067'),
('7e3ab39f-323b-4054-b268-39d21346e325','96ad81a0-22b8-4012-8352-34c8e1f73f0a','444aca47-67ca-4d06-a2ee-98764a86aa3a',N'Activa','2026-12-23T14:31:55.067'),
('b718525d-ea3a-40c2-82ae-39e6776c7c60','6bd30820-7f2c-7ad5-12c1-612676b9d7b8','b0020001-0000-0000-0000-000000000012',N'Activa','2026-12-23T14:31:55.067'),
('930675e2-7429-4dad-b709-39f7dfb8c4a3','371f1267-41bd-4667-8f52-7589b6f3c8f5','c0060001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('606d70e2-f657-4e76-8e67-3a106bd9214b','1777ce92-7fda-1005-8a15-544fe948adac','b0020001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('691de03f-62aa-4dee-93da-3a1a4cb62483','e6f1671b-9d3e-43e7-b925-943ceff8bf02','4dae1257-b9e6-4b87-ac22-bbf2efae0aa6',N'Activa','2026-12-23T14:31:55.067'),
('61e844c8-dd08-4f17-aa77-3a1c98c19045','dbffeaf0-c489-4f40-b502-e6d2ec4b815d','c0030001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('fbe74580-883a-48c7-ba22-3a4cff9d6306','6fba10b1-3bc8-480a-9a3e-d78c3927e1b3','c0060001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('21b4979a-1eb4-44e5-bfb6-3a53060b82c4','0cd7e5c4-2ebe-4025-9406-5c943c66817f','c0050001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('f834d80b-b214-44b4-9af7-3a5c78a9ac3d','d897f1b8-a9ef-487a-8a3a-0f5316e203a9','aa3bbf8b-17f4-45db-90d4-97c93cdbda57',N'Activa','2026-12-23T14:31:55.067'),
('a2d53e59-d0ee-42fb-82db-3a6628ffbdb1','252109c1-9e48-457f-bcea-92360ad760b8','c0030001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('5163bf27-0652-49b1-b4eb-3a666d233d9b','1fd06cf4-1dfa-430c-b8bf-2201519277cb','e3f1c60d-ce66-4b3b-acd5-ada29f18f9be',N'Activa','2026-12-23T14:31:55.067'),
('d0feae5c-64b0-4a34-a758-3a7f38ac3ea3','8a06e765-4fce-400a-9aa2-dbef18dd8847','c0070001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('d6aa42a1-67d3-489f-a307-3a95dd4c716c','30335619-eb45-4e4d-8406-cb7506811ce0','544c8345-e987-4a3e-86f2-2cfec9091061',N'Activa','2026-12-23T14:31:55.067'),
('56b549bf-eb1a-4680-8185-3a9aba55872b','0daebe7f-43ee-444b-8465-c78414dadf07','20343bcb-78f9-4151-923d-56049f795e32',N'Activa','2026-12-23T14:31:55.067'),
('573710d2-7f90-4754-ba16-3aa05d7aceef','33628ca9-9227-4acb-a362-e3fa644f0b03','c0020001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('c13673a5-edb8-4510-a786-3aa134f31f79','d7a297f3-4359-4431-a13b-2fedce35768a','c275b606-b8f9-4484-8485-800f214fd1f6',N'Activa','2026-12-23T14:31:55.067'),
('ca1352e2-5573-402a-998a-3abc44d41c23','7b5711cd-4ed5-4c6f-b328-ed0b29c22b41','c0070001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('e29aef8f-6289-4e2d-8d1a-3abe54cd37ae','a88a52ac-59f5-4021-8f15-ab77e46d7a1c','c0060001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('ac2ffd1e-8ec8-4a39-9aa1-3ac4f0206b74','52341011-2a40-c95e-de6a-13b36a955f9c','1989f07c-aef2-4eda-b98a-7562984acb46',N'Activa','2026-12-23T14:31:55.067'),
('21f8f25b-668f-429b-9a8a-3acd2de2fd9c','8f5ca336-4c88-418f-8622-098b34a1c353','c0060001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('7f1fb4a8-1b23-4061-9c16-3ad5a1f26862','3c35ac6e-af41-4273-a7c5-1a4a9ede2340','ed8ac79e-9474-4b82-a478-2eb095b06b13',N'Activa','2026-12-23T14:31:55.067'),
('6399f0f2-fafe-479f-9824-3adeb9c68d48','8f5ca336-4c88-418f-8622-098b34a1c353','c0060001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('541a4053-8218-44ec-bf57-3aff91b9b87d','f9e5c16b-bf0c-4381-a7a9-f6ed61cb031f','d7919b78-5505-446d-b710-7418b3c71122',N'Activa','2026-12-23T14:31:55.067'),
('d510d12b-5119-4a32-91a6-3b0e56d3891e','44c1e2ca-5dab-43e9-913e-b41a867c1337','c6f17af2-5e99-4d7a-bdeb-688f0e28536a',N'Activa','2026-12-23T14:31:55.067'),
('2d70ca04-69b7-4574-8cae-3b206cfe0a2f','4ee4e233-f823-4da6-baf8-be04fab4e044','dbe34262-771a-4807-a417-0657eb66fd6b',N'Activa','2026-12-23T14:31:55.067'),
('af014388-0a91-42e2-8466-3b2266b7707e','526e22ba-ac7c-402a-af04-0cde97f3e6c3','21b2d80d-98ca-4ea3-8d86-b36272a12f95',N'Activa','2026-12-23T14:31:55.067'),
('41c1a2a1-1821-402f-be01-3b2a58f63f91','30335619-eb45-4e4d-8406-cb7506811ce0','d7919b78-5505-446d-b710-7418b3c71122',N'Activa','2026-12-23T14:31:55.067'),
('54c21e5b-5489-4a85-b8c5-3b32dd518bbe','21b6bbc7-a99c-4671-8da3-992ba17a2b5d','c0010001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('8862bc90-32eb-468e-bb9a-3b39f5bc0066','bb49a37e-afc4-3a56-77cc-96370950c9a2','819c09ad-402a-43b6-8175-879c0049ba19',N'Activa','2026-12-23T14:31:55.067'),
('3734befb-da21-43f7-af4c-3b3ff5f35e55','17b5401d-f890-4dae-92b6-d46ca38a4acf','c0020001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('07a57751-7717-48a5-945c-3bb01ac80337','17b5401d-f890-4dae-92b6-d46ca38a4acf','c275b606-b8f9-4484-8485-800f214fd1f6',N'Activa','2026-12-23T14:31:55.067'),
('4e9406f3-13bf-47ca-8664-3bb77b8e2314','1d2311a0-4aa2-4329-8620-a6a523c95031','5e2a88c7-d4a1-495f-a3d2-482223350b2e',N'Activa','2026-12-23T14:31:55.067'),
('2e1c2ebe-a48a-4895-8076-3bbe0f85f55d','fde1bc01-2694-4f96-844f-c1f16d238b85','a779321a-f271-430e-bb60-dfbefa94bd02',N'Activa','2026-12-23T14:31:55.067'),
('a0c1c3d9-b06b-4cb8-953b-3bc1c46f9936','af2ae2a7-52b1-4c96-9471-b32c9daa480a','c0060001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('c5be466a-bc9a-4b1a-959b-3bfb613ea6ee','90680a89-6c06-4459-b22d-c241a15c292d','7efd5919-8184-4103-89b1-f339f585809e',N'Activa','2026-12-23T14:31:55.067'),
('5d37fa52-5a56-4dc2-bb8b-3bfb7b439bec','f9e5c16b-bf0c-4381-a7a9-f6ed61cb031f','c0060001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('6b1e0d34-de08-43a6-ae4a-3c036b4d203f','e6f1671b-9d3e-43e7-b925-943ceff8bf02','2de9ff74-8edc-49a7-90d9-e9e0db5e36fb',N'Activa','2026-12-23T14:31:55.067'),
('54c827a9-93ab-47dd-a177-3c0a2d6bc5fd','80342c16-ff45-4a9b-91f2-b0bbcf82afcf','c0010001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('756551e7-c5e5-4589-af2f-3c0b10925bd4','05de2cba-6697-4254-9f10-267a1268b590','c0070001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('58e5e4ba-04fe-4957-8086-3c1943abcd67','7b5711cd-4ed5-4c6f-b328-ed0b29c22b41','c0070001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('26739e09-edd9-485c-9462-3c1c05a4a941','c179322d-6ffd-465d-8fb3-3a49d7da0022','c0050001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('3ec8a2e4-d082-438a-a9bf-3c1d867bb544','17b5401d-f890-4dae-92b6-d46ca38a4acf','727e7150-4ade-4a25-870e-62af6ba50f52',N'Activa','2026-12-23T14:31:55.067'),
('43174668-22c4-443f-bdb6-3c23e36de1bb','bb49a37e-afc4-3a56-77cc-96370950c9a2','530f726e-2565-4eed-8960-126a26c9f44b',N'Activa','2026-12-23T14:31:55.067'),
('fe64dbd7-4a0c-48b7-b5a8-3c2bc78246df','adcd8088-ff8c-44a3-8858-ab4bd702d222','c7286322-b0ad-4aa3-b080-811ceb0aad87',N'Activa','2026-12-23T14:31:55.067'),
('0327684f-5e34-4511-9bc2-3c2f9861d409','9973337b-7e2a-4f1b-b6c6-4ba991c38f8f','7063542d-09c9-4528-9321-d440971992f7',N'Activa','2026-12-23T14:31:55.067'),
('310e2dc5-50cb-4a6d-8a14-3c372d8e3960','526e22ba-ac7c-402a-af04-0cde97f3e6c3','da3d46b8-cb99-46b4-bdc9-51ad616467c6',N'Activa','2026-12-23T14:31:55.067'),
('3c5767a6-0726-46c7-83a6-3c3f4eee1797','80342c16-ff45-4a9b-91f2-b0bbcf82afcf','1b8c76c9-45d0-44e5-bc09-9d0946b1e18a',N'Activa','2026-12-23T14:31:55.067'),
('0785a511-08c2-4000-b6ab-3c528cc36276','4da49369-fc25-4462-9160-585cf0fdf471','24dfceb4-516d-4929-b263-0c1b62a9275b',N'Activa','2026-12-23T14:31:55.067'),
('ac19cab7-1cb3-4fcc-a88f-3c595d6b27f9','6b103a01-8a9d-e27a-e729-cd71157c2a97','ec611e93-b251-4777-8a4a-7f8dba649e21',N'Activa','2026-12-23T14:31:55.067'),
('194ad36e-c353-433d-8e97-3c78047aef40','4911ca6e-cf97-4970-9117-9d9ce5a06866','c0060001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('12d4a2fe-b5eb-452a-a9e7-3c7c84f358b6','60e51452-d234-47de-a202-5ca2d19556c4','c0060001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('41eb3201-536c-4816-931f-3c8293a2af5a','3c35ac6e-af41-4273-a7c5-1a4a9ede2340','5321cc86-ede0-495a-a489-322ca2d71af5',N'Activa','2026-12-23T14:31:55.067'),
('25288ca2-8b94-4fb6-9ab3-3c893b5aa8ba','f32b447b-e34e-0b56-fccc-e70e86ae614c','b0020001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('0cfa21a2-80d2-4d6c-9e31-3c986aa385ba','0913bd68-707d-4a4f-9f4a-6b2544d57259','c0020001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('ebc39145-fce7-4d2b-873d-3cbe34a209d2','526e22ba-ac7c-402a-af04-0cde97f3e6c3','c0050001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000')
;
INSERT INTO [aca].[Matriculas] ([Id],[EstudianteId],[SeccionId],[Estado],[FechaMatriculaUtc]) VALUES
('03f2ff8c-ef1f-43c9-a68c-3cd39f46186c','a85a8f6f-6b38-9728-0499-34af212a08cf','cddd8381-1d33-4f29-a9cc-cea3b0891478',N'Activa','2026-12-23T14:31:55.067'),
('7c060372-e2d1-4e10-9218-3d030e1c6462','4b6641c5-8aff-0667-f4e3-fabb17f172d9','97b82d1d-0f0c-4793-b771-7cb801ba66b4',N'Activa','2026-12-23T14:31:55.067'),
('dff8cc26-771c-47c6-948f-3d0e53cebf90','3c35ac6e-af41-4273-a7c5-1a4a9ede2340','07c0ac10-5fa8-40e9-ab54-ff30892836b2',N'Activa','2026-12-23T14:31:55.067'),
('60c8e7f5-bbbb-46c8-8f36-3d1b83a1ba8c','59a94d45-4a94-4e5a-b905-52265341789b','c0030001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('cbd3c7dd-c1ba-4efd-9ec5-3d6c64f0e005','bf939368-3eef-4041-88dd-a88a84f83591','68c832ad-5d21-44a3-9fe2-d736327cc76e',N'Activa','2026-12-23T14:31:55.067'),
('ac5fa971-1819-4532-b240-3d7990858b25','cfaa697f-a1cc-e739-5ff3-d0b1adbfff3a','b0020001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('8c405b62-b2ca-4ec6-8e07-3d7c14424200','d46995f6-fcea-4b23-a251-9f6c7e2a6fcf','07c0ac10-5fa8-40e9-ab54-ff30892836b2',N'Activa','2026-12-23T14:31:55.067'),
('3bd16ce6-8d12-4128-b399-3d84c3a907cb','1777ce92-7fda-1005-8a15-544fe948adac','b0020001-0000-0000-0000-000000000011',N'Activa','2026-12-23T14:31:55.067'),
('1f10a54c-c6bd-4971-8905-3d85b08cd28f','51d2bb5b-ed91-e4f9-3e03-9a387c8481db','b0020001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('f31fb955-0b58-4643-9d73-3d8fa53927fa','51d2bb5b-ed91-e4f9-3e03-9a387c8481db','530f726e-2565-4eed-8960-126a26c9f44b',N'Activa','2026-12-23T14:31:55.067'),
('e6eaa76c-4291-4ec9-994f-3d93c248fd6a','52f8e7c5-3242-43cf-ba10-ac3c2ab33f33','c0010001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('9e67924e-35cc-465f-8fee-3db18135f394','bb49a37e-afc4-3a56-77cc-96370950c9a2','ec611e93-b251-4777-8a4a-7f8dba649e21',N'Activa','2026-12-23T14:31:55.067'),
('c17fedbe-1157-48a9-8242-3db9640f6974','4049963b-e25e-419b-9dd9-ac0f532f64c4','d7919b78-5505-446d-b710-7418b3c71122',N'Activa','2026-12-23T14:31:55.067'),
('33b78aac-4105-49ce-99b0-3dcc15abeb56','847d0c20-7f80-44ba-9328-3ad2578447ed','2d4d339b-dd50-4e76-8d4c-b3f1154a506a',N'Activa','2026-12-23T14:31:55.067'),
('69627676-9b5b-4651-80c4-3df9a3ec6ae9','af2ae2a7-52b1-4c96-9471-b32c9daa480a','d7919b78-5505-446d-b710-7418b3c71122',N'Activa','2026-12-23T14:31:55.067'),
('93af73dc-67b0-4993-8de8-3dfc64501e49','9ba9a5fb-c3b8-b2f1-1e78-ce7857bec81c','869cf256-e07a-48a0-b9f5-81c20a71d968',N'Activa','2026-12-23T14:31:55.067'),
('81d12e33-59ba-4672-a62e-3e10ded74324','416e8e78-0115-3a92-5072-2cff6b421220','b0020001-0000-0000-0000-000000000010',N'Activa','2026-12-23T14:31:55.067'),
('9e424777-d1d6-47e3-8e79-3e1f6be4077f','59a94d45-4a94-4e5a-b905-52265341789b','741fc130-b89a-4b60-96a0-05953ff7cf83',N'Activa','2026-12-23T14:31:55.067'),
('7cb4870e-4b11-4bb9-8c1f-3e247979932f','d3922825-5461-4360-952c-edb5e2aaea11','7efd5919-8184-4103-89b1-f339f585809e',N'Activa','2026-12-23T14:31:55.067'),
('01327130-4edc-49fd-8f13-3e25d34f29d2','d9ce63ee-ffa6-4408-8225-04cb009cd34e','74007985-7ffe-4d00-99a0-999d3129f69d',N'Activa','2026-12-23T14:31:55.067'),
('9ab8354d-378d-4d03-9478-3e4040181864','d7a297f3-4359-4431-a13b-2fedce35768a','c0020001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('29b3886d-9bcc-4082-a02b-3e55fe396115','9ba9a5fb-c3b8-b2f1-1e78-ce7857bec81c','b0020001-0000-0000-0000-000000000009',N'Activa','2026-12-23T14:31:55.067'),
('5eeced94-4d93-4143-b236-3e704e419293','e2159c4f-f102-46ab-8b86-7b2be751fe22','c0020001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('d40acdb2-02f1-4de6-a212-3e7c8ebe6cc3','17b5401d-f890-4dae-92b6-d46ca38a4acf','5321cc86-ede0-495a-a489-322ca2d71af5',N'Activa','2026-12-23T14:31:55.067'),
('e01755ab-667c-4ccd-967e-3eaed3a45f02','bb49a37e-afc4-3a56-77cc-96370950c9a2','b0020001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('3995f1d9-f22d-43ee-8654-3eb6d878c260','cc030b92-9c8b-4e29-93fc-bc495b06447e','c0030001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('dbe0703e-32fa-49a0-a68b-3eed681ae8ac','581b7b13-adfe-4482-ad61-2f6be6583548','c0030001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('6e96f9f2-3922-4751-adca-3f0b54f1365d','42f9e2e2-b145-4be5-b5bd-d61d4f0f399c','1f8b0c18-c99c-4ba3-8cb3-7f7ec30da2e0',N'Activa','2026-12-23T14:31:55.067'),
('0b6e6e0f-fe00-4738-b92c-3f5f89640b17','44c1e2ca-5dab-43e9-913e-b41a867c1337','c0050001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('b9ffd6d8-7f01-4a3b-8bf8-3f6ee004f443','51d2bb5b-ed91-e4f9-3e03-9a387c8481db','6bc49248-b494-4ac5-bcad-6d74418343d5',N'Activa','2026-12-23T14:31:55.067'),
('8bfbb469-4d19-40e6-9ee9-3f950ce0051a','60503d79-7b3d-4aa9-94a3-70cdad67c945','c0030001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('ba93040f-cde0-4a3c-a4c3-3fb539eddd08','44c1e2ca-5dab-43e9-913e-b41a867c1337','e3f1c60d-ce66-4b3b-acd5-ada29f18f9be',N'Activa','2026-12-23T14:31:55.067'),
('b2ffe372-85ea-4f90-9c79-3fb9e49c609a','b9c8f408-ef98-74fa-cdd8-b8b173be2af5','6bc49248-b494-4ac5-bcad-6d74418343d5',N'Activa','2026-12-23T14:31:55.067'),
('e902d8f7-98d2-4c9c-9647-3fd643b24edd','dcb01fc2-513e-43f5-b800-42a8abcec769','c0020001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('22f8267d-7e00-477d-9d50-3fe5ad48dd00','ca6f1672-e348-cbbf-36cc-40dbf6a55051','98fd3450-5ffc-4079-9f5c-c935aa9bb6ea',N'Activa','2026-12-23T14:31:55.067'),
('1463c516-10e8-4ddd-b326-3ffb8427073a','b77f87d6-9002-4d09-81e6-047ec8b659fc','7063542d-09c9-4528-9321-d440971992f7',N'Activa','2026-12-23T14:31:55.067'),
('c2410c76-f713-4f40-bbd9-3fff63809377','acc0b633-c1a2-4b58-8f0b-1b1a5ec420c3','c0010001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('9281f1eb-32cf-47a1-9a78-4006f602bc41','1240f2ec-b0a2-43d8-ac7c-132b0d98ec54','c0050001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('3cbd6c8e-69f0-436f-9450-400832881b1b','9ba9a5fb-c3b8-b2f1-1e78-ce7857bec81c','b0020001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('cd48be10-5ce4-474a-8c37-40154f78f231','79e10497-d66d-445e-8528-67ab8b3f78f8','1b8c76c9-45d0-44e5-bc09-9d0946b1e18a',N'Activa','2026-12-23T14:31:55.067'),
('f3c2f916-efe1-4793-b722-4017541cfd54','9d3249fb-e5ab-46c0-867c-370b0ec2e067','1097e28c-4729-4809-ac8f-a231910e6426',N'Activa','2026-12-23T14:31:55.067'),
('dd0de393-d039-425b-b278-402759992770','c3d13ca1-8931-4cfe-997a-5f908cc507a6','dc169575-5827-4609-9916-87fe7e632ade',N'Activa','2026-12-23T14:31:55.067'),
('d4088118-6687-4e13-ac70-40406b416b5e','fe1a8dfb-1962-473e-8247-27434eb3ba23','c0030001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('37e2959b-2ee4-44d0-921a-406f75743309','c3f83ac4-3d04-46de-bc5d-fa8d8b7208b6','c0030001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('4aea12bb-6cb3-4118-b96f-4075ac3fad2a','5108acae-5385-4c26-af35-0c518c515074','f2f4f83e-e8df-40db-a6f1-f45c775f3641',N'Activa','2026-12-23T14:31:55.067'),
('55fc8376-fa22-4638-8b41-40af2f48b21d','a43e08e6-42e1-457c-989d-eb3ade465e1e','c0050001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('d3fdde54-9c27-4330-9e1b-40b31f70f538','8f5ca336-4c88-418f-8622-098b34a1c353','c0060001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('3038514f-2c9d-4801-97d0-40e4c06649dd','b0eaf055-f890-4d0c-9cca-acbb6d70bfcf','c0070001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('19c68d8b-3476-4ed1-aba7-40f639bec808','51040a8b-c8cf-f38c-4c50-d458b3084edc','98fd3450-5ffc-4079-9f5c-c935aa9bb6ea',N'Activa','2026-12-23T14:31:55.067'),
('dd020f54-aee3-4565-96ae-40fe6b763a73','c3f83ac4-3d04-46de-bc5d-fa8d8b7208b6','43e3a386-c6ee-4362-b059-25a64e6a0822',N'Activa','2026-12-23T14:31:55.067'),
('dfbe94f6-50ad-464d-8000-41121e7f3c60','3ffc4e6f-0485-4fa4-9aec-2acd9fddcfa9','c0070001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('1bcca6c3-496c-4a3c-b924-413e02fba5c2','a8d88bdb-8ca5-4ae8-a870-52b24ada1158','10fe18b5-5671-40f3-bf06-3d6f3a0a1f2d',N'Activa','2026-12-23T14:31:55.067'),
('7e80c5c0-86c3-4b7f-affc-413e86c84acb','b73b4c2f-b91c-4aa5-8dbe-640c167c588f','c0060001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('06d09145-7eff-4181-a027-4180d24d0453','d7a297f3-4359-4431-a13b-2fedce35768a','5321cc86-ede0-495a-a489-322ca2d71af5',N'Activa','2026-12-23T14:31:55.067'),
('9549b538-e10f-4d89-94aa-418a752f7eec','0daebe7f-43ee-444b-8465-c78414dadf07','c0050001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('421e4741-aea7-4c83-9004-41adfb78dbcd','61abf283-884b-43de-b64c-6c3d8577828a','c0060001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('5c68f85b-257b-4945-89c0-41e1b4ac035a','490debb7-7ec5-d909-7c50-93ec9be61319','530f726e-2565-4eed-8960-126a26c9f44b',N'Activa','2026-12-23T14:31:55.067'),
('043e6ef0-16b0-481f-82eb-41e4e5108398','6bd30820-7f2c-7ad5-12c1-612676b9d7b8','46d0564c-f2e7-4e7c-a4ec-82321ff02861',N'Activa','2026-12-23T14:31:55.067'),
('bc845e32-3714-4260-840e-41f04f2251b9','ce37ed95-3be9-4eec-92e9-a03933f8d4e0','93318cda-351d-4196-a260-70e889d51276',N'Activa','2026-12-23T14:31:55.067'),
('56656a73-0268-4808-babf-41f519d6f6a7','b73b4c2f-b91c-4aa5-8dbe-640c167c588f','c0060001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('56e7426b-cb75-4b9f-9f31-41f96d1686a3','1cdb9514-7f11-41e7-a106-bb79d92c6d1e','10fe18b5-5671-40f3-bf06-3d6f3a0a1f2d',N'Activa','2026-12-23T14:31:55.067'),
('d978af73-1b47-44d0-8937-41fb7b8e5d80','fe1a8dfb-1962-473e-8247-27434eb3ba23','741fc130-b89a-4b60-96a0-05953ff7cf83',N'Activa','2026-12-23T14:31:55.067'),
('df814680-e1bd-4e7c-b2f2-42000a1cada3','2f301a64-a908-40dc-a7c2-da9c0463262e','c0010001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('1e9f20ce-0c1d-47c0-b991-42079eb74d4d','1777ce92-7fda-1005-8a15-544fe948adac','46d0564c-f2e7-4e7c-a4ec-82321ff02861',N'Activa','2026-12-23T14:31:55.067'),
('d6885041-b492-4e0e-b89d-420b3385dbbf','42f9e2e2-b145-4be5-b5bd-d61d4f0f399c','c3eb502f-cecf-40fb-b988-c0282b872d7e',N'Activa','2026-12-23T14:31:55.067'),
('f33faca8-0d97-4863-ac5b-42312b3c11c9','efb5229e-a95b-4a5d-b35d-27400d805862','c0030001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('2e93bd4b-ed6c-45b8-bed9-424b3bdad8ad','a88a52ac-59f5-4021-8f15-ab77e46d7a1c','c0060001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('ff520b1a-5b72-4c50-af48-4256f0458c0f','e1b20322-a39a-4fad-b0d7-ce086fa2a887','c0060001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('7716ba8c-9661-47e7-a2c9-426b97f3e6a5','41d2a329-2e96-4a9b-857a-0eef24fb9858','5e2a88c7-d4a1-495f-a3d2-482223350b2e',N'Activa','2026-12-23T14:31:55.067'),
('ee209ae0-da44-47b4-847f-4284ab3b1fb0','7926db74-3b17-4521-a553-3590e5488988','c0030001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('3a5ec18f-c1ba-46bc-a58a-4293c2405a4f','0baea420-f0c0-aae1-7b49-132e8be7cb25','97b82d1d-0f0c-4793-b771-7cb801ba66b4',N'Activa','2026-12-23T14:31:55.067'),
('1a8e6a4c-8836-4fe7-a76a-429a5379cf84','7b5711cd-4ed5-4c6f-b328-ed0b29c22b41','c0070001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('c8396c29-d0c3-4bdb-876e-429e7f21df10','ebc402ac-10a6-4989-9f39-abad2be683c5','69841629-27b1-4106-96bf-ad0eab4e2833',N'Activa','2026-12-23T14:31:55.067'),
('035ece89-1fea-4e8a-ab3a-42a72871a545','3c35ac6e-af41-4273-a7c5-1a4a9ede2340','4b9d2b71-cd75-4ce7-a528-e71be086e761',N'Activa','2026-12-23T14:31:55.067'),
('4775c18e-fa27-4fae-8ce4-42a7f8f9865a','74b39207-e54a-4645-a7db-f2f05b43155f','c0050001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('b3dc80e5-11d2-4330-ad62-42ab4e2edf5c','59a94d45-4a94-4e5a-b905-52265341789b','93318cda-351d-4196-a260-70e889d51276',N'Activa','2026-12-23T14:31:55.067'),
('7867f709-a053-41a3-89b7-42dd733202da','80342c16-ff45-4a9b-91f2-b0bbcf82afcf','eee1ed4d-43d6-4df8-af52-138e5ca46957',N'Activa','2026-12-23T14:31:55.067'),
('889c330e-2bdb-4e10-bcbf-4302fb66046f','60503d79-7b3d-4aa9-94a3-70cdad67c945','f09983ca-abdd-496f-8b8a-973eabcb9a6e',N'Activa','2026-12-23T14:31:55.067'),
('ea803a6c-2c95-4a78-83df-431423de32ef','416e8e78-0115-3a92-5072-2cff6b421220','97b82d1d-0f0c-4793-b771-7cb801ba66b4',N'Activa','2026-12-23T14:31:55.067'),
('be0913bc-4eb8-4184-9f17-4324e590601c','0daebe7f-43ee-444b-8465-c78414dadf07','c0050001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('70fbfd3e-f945-4e86-b9ac-432a160be5dd','52341011-2a40-c95e-de6a-13b36a955f9c','b0020001-0000-0000-0000-000000000010',N'Activa','2026-12-23T14:31:55.067'),
('7f2905e2-b430-4d53-b2b5-4357a81ade9a','278b68bf-0f18-4110-b22d-7ad20f384957','c0060001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('1760d2f6-9bb3-41f4-a0d2-4367eee5b617','9ba9a5fb-c3b8-b2f1-1e78-ce7857bec81c','97b82d1d-0f0c-4793-b771-7cb801ba66b4',N'Activa','2026-12-23T14:31:55.067'),
('ca3e51b3-8c2a-4710-b741-436eb67e1272','1831e58c-19f7-45f1-9ca0-93b1f128295d','11f0882c-ae9a-4b64-928b-698e03f6433a',N'Activa','2026-12-23T14:31:55.067'),
('661f91c7-ef29-4593-995e-4376177fb5b2','c66a0377-8499-41b0-9957-8fe7a43a18b6','c0020001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('588c0171-d5c4-4173-8e8b-437f2292601e','ebc402ac-10a6-4989-9f39-abad2be683c5','20418072-c776-4d01-b316-7460b6b42ee8',N'Activa','2026-12-23T14:31:55.067'),
('b6b6f6e5-4b69-43d6-a9fa-43805a028240','1d2311a0-4aa2-4329-8620-a6a523c95031','c0010001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('5913d725-e49e-41cd-9a08-438a3d26b1cd','2452516d-5d24-4d9d-8299-ed8b2ab6fe86','88bc2a18-6331-4545-adc5-5083fb7b86ec',N'Activa','2026-12-23T14:31:55.067'),
('4294b40e-6455-4612-925f-439002020b08','0913bd68-707d-4a4f-9f4a-6b2544d57259','5bcadc37-9022-4108-b601-57347154ad27',N'Activa','2026-12-23T14:31:55.067'),
('2cf6e854-f905-47f5-a4ad-439655177a29','c940757a-80f7-4bf1-ad01-3f3e292c176e','24dfceb4-516d-4929-b263-0c1b62a9275b',N'Activa','2026-12-23T14:31:55.067'),
('489e4512-71e6-44dc-847d-439a4516bb60','c3d13ca1-8931-4cfe-997a-5f908cc507a6','07c0ac10-5fa8-40e9-ab54-ff30892836b2',N'Activa','2026-12-23T14:31:55.067'),
('63129ee8-1c2f-4d32-821a-439d7fe3f892','46a8dd16-8b84-405c-821f-379080ced578','c0010001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('ffdbda5f-5e92-4ff6-a47b-43a82f1d1981','416e8e78-0115-3a92-5072-2cff6b421220','869cf256-e07a-48a0-b9f5-81c20a71d968',N'Activa','2026-12-23T14:31:55.067'),
('511e810c-10a9-403e-bd18-43c20c5735d8','5108acae-5385-4c26-af35-0c518c515074','c0010001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('24795d17-b942-470e-8ab2-43c34dbf378b','d7a297f3-4359-4431-a13b-2fedce35768a','226be970-e50f-4c50-b257-359d92b49767',N'Activa','2026-12-23T14:31:55.067'),
('7a5908ff-3945-4a0d-8653-43c926d3e08d','526e22ba-ac7c-402a-af04-0cde97f3e6c3','90bf7d17-4abe-4250-8aae-6a4cfbe04288',N'Activa','2026-12-23T14:31:55.067'),
('f6e5282f-d0e6-4791-a69a-43e0c98cfd92','78da8455-79d6-4f7b-8d45-c0e0947e0fea','7f6301dc-8ef2-4b05-8f6e-e566ce26f1f9',N'Activa','2026-12-23T14:31:55.067'),
('392da4b3-84a7-4250-b95d-43e369ab6a6d','0913bd68-707d-4a4f-9f4a-6b2544d57259','82df2b81-ce19-4760-b205-cf8abc114efe',N'Activa','2026-12-23T14:31:55.067'),
('de437420-a37e-47f8-9bff-43ee446fab72','80342c16-ff45-4a9b-91f2-b0bbcf82afcf','69841629-27b1-4106-96bf-ad0eab4e2833',N'Activa','2026-12-23T14:31:55.067'),
('98d97641-107e-4b4b-9571-440d76561589','f24b9308-0733-e649-2cad-803487706874','f2f4f83e-e8df-40db-a6f1-f45c775f3641',N'Activa','2026-12-23T14:31:55.067'),
('f89b74d9-a803-4e02-b16a-4427c336ee36','4da6fc7b-fd6f-12d7-5440-027c2aeec1b3','b0020001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('87ca772f-ebf7-48ad-b25d-442e49b3647a','ebc402ac-10a6-4989-9f39-abad2be683c5','a352a788-b8b6-4057-b72d-797883f2f349',N'Activa','2026-12-23T14:31:55.067'),
('5d38f934-cac8-4a49-a803-4430bd269934','80342c16-ff45-4a9b-91f2-b0bbcf82afcf','dbe34262-771a-4807-a417-0657eb66fd6b',N'Activa','2026-12-23T14:31:55.067'),
('40a7b5d9-ea6d-4a5f-ae0b-444f89ba493b','2e836eb2-04c4-f662-5b3e-d1e8ba5b6791','b0020001-0000-0000-0000-000000000011',N'Activa','2026-12-23T14:31:55.067'),
('9dca1693-30bb-433d-8ec6-445fcfca2e7f','95ae7f78-1090-490d-bd20-31f38427d8f1','5bcadc37-9022-4108-b601-57347154ad27',N'Activa','2026-12-23T14:31:55.067'),
('bc216d46-39a3-4239-9b74-4460d1be58dd','0daebe7f-43ee-444b-8465-c78414dadf07','1f8b0c18-c99c-4ba3-8cb3-7f7ec30da2e0',N'Activa','2026-12-23T14:31:55.067'),
('aa717f0f-7d06-48cc-950b-447129f42592','581b7b13-adfe-4482-ad61-2f6be6583548','c0030001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('1def3f14-c22b-4f51-a32b-448e2fab416f','59a94d45-4a94-4e5a-b905-52265341789b','b83894c5-bfff-41c7-9312-7b0dd1dcd1af',N'Activa','2026-12-23T14:31:55.067'),
('da681e31-7e7f-4c32-8593-449192473aea','fe1a8dfb-1962-473e-8247-27434eb3ba23','c0030001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('e39fbab7-db43-4f4f-8bab-449ced406f5d','779cfc42-52a6-4d82-a7c9-195bd0ab5bee','c0020001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('df0a957e-1529-4936-9eb3-44a47a8f246e','4a574336-3d5b-a24d-97e4-482a0a66bb7d','1989f07c-aef2-4eda-b98a-7562984acb46',N'Activa','2026-12-23T14:31:55.067'),
('c87d87d2-8a26-4396-a9cf-44d758276d54','4b6641c5-8aff-0667-f4e3-fabb17f172d9','b0020001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('16bdfcf7-a0c3-4852-b292-44db62c3108a','0913bd68-707d-4a4f-9f4a-6b2544d57259','241bf23c-c6f0-4eaa-8f26-04f323b93c47',N'Activa','2026-12-23T14:31:55.067'),
('dd690d05-a6ee-4bb8-9496-44e8791f9ca2','79e10497-d66d-445e-8528-67ab8b3f78f8','88bc2a18-6331-4545-adc5-5083fb7b86ec',N'Activa','2026-12-23T14:31:55.067'),
('f8278864-04ec-4d2b-993d-44eafb001f5c','416e8e78-0115-3a92-5072-2cff6b421220','1989f07c-aef2-4eda-b98a-7562984acb46',N'Activa','2026-12-23T14:31:55.067'),
('7dad695f-0c8c-4853-8c56-44f62ba84a26','d9ce63ee-ffa6-4408-8225-04cb009cd34e','c0030001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('3a6e57e3-d5ce-4936-be99-44fe5e075ec7','3c35ac6e-af41-4273-a7c5-1a4a9ede2340','10fe18b5-5671-40f3-bf06-3d6f3a0a1f2d',N'Activa','2026-12-23T14:31:55.067'),
('a9ede8bb-c24d-402e-89f4-45111077287e','dbffeaf0-c489-4f40-b502-e6d2ec4b815d','aa3bbf8b-17f4-45db-90d4-97c93cdbda57',N'Activa','2026-12-23T14:31:55.067'),
('dfd985ef-8f16-4c66-a6b9-454ea7288a11','0baea420-f0c0-aae1-7b49-132e8be7cb25','b0020001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('945bef49-0b03-4c4f-b593-4550f610d612','b77f87d6-9002-4d09-81e6-047ec8b659fc','c0070001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('56d07647-16bf-43d3-b823-455eb65c47cc','f9e5c16b-bf0c-4381-a7a9-f6ed61cb031f','c0060001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('6f3cde0f-aa95-4daa-ba86-456b746da616','2e836eb2-04c4-f662-5b3e-d1e8ba5b6791','819c09ad-402a-43b6-8175-879c0049ba19',N'Activa','2026-12-23T14:31:55.067'),
('51e3a1be-8777-4dae-9b6e-4576dfbf7664','51040a8b-c8cf-f38c-4c50-d458b3084edc','b0020001-0000-0000-0000-000000000010',N'Activa','2026-12-23T14:31:55.067'),
('17a76981-af4e-4014-bdf0-458aeb1389d9','60503d79-7b3d-4aa9-94a3-70cdad67c945','11f0882c-ae9a-4b64-928b-698e03f6433a',N'Activa','2026-12-23T14:31:55.067'),
('c102fccc-9812-4041-befa-458d70b6e2cb','91ffb70e-9cad-435c-9878-5a1c35bf239b','3e6d49fe-0082-43ca-b61a-663a984378b4',N'Activa','2026-12-23T14:31:55.067'),
('2cc70322-a75e-42bd-883b-459270f72c86','f008dc4b-33dc-4be8-b8bb-35b630b09f4c','2d4d339b-dd50-4e76-8d4c-b3f1154a506a',N'Activa','2026-12-23T14:31:55.067'),
('fc7d8876-7610-4619-b072-45aee9fcd73e','246eafe2-239f-460f-a079-9b600e55b96f','1029af25-c609-4403-ab01-1bdd6173a2f6',N'Activa','2026-12-23T14:31:55.067'),
('d25c9fba-e316-4b7d-b13f-45b98771c018','1d2311a0-4aa2-4329-8620-a6a523c95031','ede33b1c-a357-4dc5-b6cd-8620e7a11ece',N'Activa','2026-12-23T14:31:55.067'),
('a1baf6cc-8fd6-470c-858d-45c17ceed8c1','3ffc4e6f-0485-4fa4-9aec-2acd9fddcfa9','7149eb5b-d162-47d8-9ae1-c2ab22b26f48',N'Activa','2026-12-23T14:31:55.067'),
('b6a4b359-9c73-49ab-bec5-45ca61849295','4049963b-e25e-419b-9dd9-ac0f532f64c4','83e76f4c-77e5-4b5d-be50-a4bfbd7fff33',N'Activa','2026-12-23T14:31:55.067'),
('bef3e051-72cc-435a-8393-45de41801867','c66a0377-8499-41b0-9957-8fe7a43a18b6','82df2b81-ce19-4760-b205-cf8abc114efe',N'Activa','2026-12-23T14:31:55.067'),
('eefd7aec-1184-46ad-8ce3-45e9342e433b','4b6641c5-8aff-0667-f4e3-fabb17f172d9','cddd8381-1d33-4f29-a9cc-cea3b0891478',N'Activa','2026-12-23T14:31:55.067'),
('69c8264c-cd94-4b59-8a2a-45fb872e8902','f9e5c16b-bf0c-4381-a7a9-f6ed61cb031f','88939ecd-7b36-4815-9a1d-f87d805c3236',N'Activa','2026-12-23T14:31:55.067'),
('710a4802-f51e-4c85-9869-4615f6f50fcf','44c1e2ca-5dab-43e9-913e-b41a867c1337','cc7d66c5-57cf-467e-9ea8-a2f584b13a4c',N'Activa','2026-12-23T14:31:55.067'),
('f645d219-0be0-4678-8d3f-463ce746e924','246eafe2-239f-460f-a079-9b600e55b96f','c0010001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('81956295-4b0b-4e76-bf3f-4650f69e1c53','8a06e765-4fce-400a-9aa2-dbef18dd8847','5fb05b53-efbe-431c-b530-a2ef778d0840',N'Activa','2026-12-23T14:31:55.067'),
('e37665b8-fb44-4edd-9e81-467e5610aafc','ca6f1672-e348-cbbf-36cc-40dbf6a55051','cddd8381-1d33-4f29-a9cc-cea3b0891478',N'Activa','2026-12-23T14:31:55.067'),
('05b71c21-918d-4db2-a379-46846d99cd1d','6fba10b1-3bc8-480a-9a3e-d78c3927e1b3','d2214227-a5b1-4bc6-8547-2c4c07f282bf',N'Activa','2026-12-23T14:31:55.067'),
('268b90f6-50cb-4f43-987d-468b1fa36429','b73b4c2f-b91c-4aa5-8dbe-640c167c588f','83e76f4c-77e5-4b5d-be50-a4bfbd7fff33',N'Activa','2026-12-23T14:31:55.067'),
('a0abfe6f-9457-49c4-b6c5-46a94e7af648','d9ce63ee-ffa6-4408-8225-04cb009cd34e','aa3bbf8b-17f4-45db-90d4-97c93cdbda57',N'Activa','2026-12-23T14:31:55.067'),
('5ad5b9e0-c833-43c2-bdf6-46b6fd638a5b','f32b447b-e34e-0b56-fccc-e70e86ae614c','b0020001-0000-0000-0000-000000000009',N'Activa','2026-12-23T14:31:55.067'),
('41ba02e7-b07a-4343-ab4d-46b9c6a60cd9','8ca69f6c-45b9-42a5-a629-e674089a02d2','c0050001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('d9dd7468-7f5f-4cce-aadc-46dbd25da858','3ffc4e6f-0485-4fa4-9aec-2acd9fddcfa9','c0070001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('62435139-c389-4d40-9321-46e1716a4699','a43e08e6-42e1-457c-989d-eb3ade465e1e','c3eb502f-cecf-40fb-b988-c0282b872d7e',N'Activa','2026-12-23T14:31:55.067'),
('3cbaf415-ef78-41ee-9308-46f875954423','416e8e78-0115-3a92-5072-2cff6b421220','819c09ad-402a-43b6-8175-879c0049ba19',N'Activa','2026-12-23T14:31:55.067'),
('e3ad06a7-659d-4a66-9aba-470134ed2df9','4da49369-fc25-4462-9160-585cf0fdf471','c0070001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('05348f80-2e2a-4132-ba1c-470fd937bc29','60e51452-d234-47de-a202-5ca2d19556c4','83e76f4c-77e5-4b5d-be50-a4bfbd7fff33',N'Activa','2026-12-23T14:31:55.067'),
('1c60eb55-0900-44d3-a0bf-472bf742f86e','b73b4c2f-b91c-4aa5-8dbe-640c167c588f','d2214227-a5b1-4bc6-8547-2c4c07f282bf',N'Activa','2026-12-23T14:31:55.067'),
('399fe449-9b57-4cc8-ba5b-4736f173f056','5108acae-5385-4c26-af35-0c518c515074','20418072-c776-4d01-b316-7460b6b42ee8',N'Activa','2026-12-23T14:31:55.067'),
('3d7a4fec-fd3b-452f-9c38-475cfc0fd27d','3758fa65-27eb-4700-bd01-5ee280816fc8','82df2b81-ce19-4760-b205-cf8abc114efe',N'Activa','2026-12-23T14:31:55.067'),
('e8c40cc4-db0b-4037-a9b4-4761afe7ffa7','ebc402ac-10a6-4989-9f39-abad2be683c5','c0010001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('1569721f-cbe1-4b64-b867-4771dca9de4b','3720420e-ed5f-4ae1-bcf8-6408da6039dd','379f69cd-2430-466d-b239-b170dd160c40',N'Activa','2026-12-23T14:31:55.067'),
('65a4b8bc-315a-4767-932e-477ad25019d1','2f301a64-a908-40dc-a7c2-da9c0463262e','c0010001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('48aa989c-8def-461c-be7b-4793d0d13aaf','a88a52ac-59f5-4021-8f15-ab77e46d7a1c','c0060001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('c42d8eae-c904-4271-ad4f-47983bf43819','51d2bb5b-ed91-e4f9-3e03-9a387c8481db','b0020001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('60cb12ba-05a6-4aed-8407-47b27cceeb07','4049963b-e25e-419b-9dd9-ac0f532f64c4','c0060001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('5fcdaa60-a0f8-4c81-b54c-47b51ee21921','3ffc4e6f-0485-4fa4-9aec-2acd9fddcfa9','7063542d-09c9-4528-9321-d440971992f7',N'Activa','2026-12-23T14:31:55.067'),
('ab911581-7f8b-489f-a7d4-47eda6b7da08','95ae7f78-1090-490d-bd20-31f38427d8f1','c0020001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('512ee2d6-e93f-4bfa-abec-48110a7de77b','1240f2ec-b0a2-43d8-ac7c-132b0d98ec54','c0050001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('38f9229c-12b5-41e4-98d2-4820ea3cf650','30335619-eb45-4e4d-8406-cb7506811ce0','1bf03008-cc9c-4d98-9b39-ff4f79e635dc',N'Activa','2026-12-23T14:31:55.067'),
('af43bfe4-abbf-46e5-97e0-482848e7a3fa','f7ed8694-ab64-42d0-b881-ff33d9b0ac36','3a2da7be-802e-4514-bb1f-bcc4b95b03f3',N'Activa','2026-12-23T14:31:55.067'),
('2eb92ba0-9112-4f02-9668-482ae7db3d12','fe1a8dfb-1962-473e-8247-27434eb3ba23','a779321a-f271-430e-bb60-dfbefa94bd02',N'Activa','2026-12-23T14:31:55.067'),
('9c68e95e-2fbf-4c69-9cff-48473f5aebf0','c58347d2-3e81-4ba8-b0ae-c2061e938663','c0070001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('c49dd950-65fa-4ed8-97cb-485c76a66b95','dcb01fc2-513e-43f5-b800-42a8abcec769','c0020001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('f9f82e6c-a1e8-4cff-8237-4870c93d4f1a','220deab1-ebd8-4024-9921-2658c894201f','a779321a-f271-430e-bb60-dfbefa94bd02',N'Activa','2026-12-23T14:31:55.067'),
('d7de479a-94d3-46d1-b0c0-487c2c5821b4','f008dc4b-33dc-4be8-b8bb-35b630b09f4c','20343bcb-78f9-4151-923d-56049f795e32',N'Activa','2026-12-23T14:31:55.067'),
('dd6feba9-3287-4f95-9052-48a18ae2b502','75275d84-b8d7-dc53-e746-568e12d291d0','5bc41480-0156-407e-8e19-8c51128f58d6',N'Activa','2026-12-23T14:31:55.067'),
('e27a6d0f-72f5-4fed-a1e6-48b930bb2b50','ce37ed95-3be9-4eec-92e9-a03933f8d4e0','444aca47-67ca-4d06-a2ee-98764a86aa3a',N'Activa','2026-12-23T14:31:55.067'),
('7edd56dd-57a7-4055-9aa7-48bb125618b5','f24b9308-0733-e649-2cad-803487706874','1029af25-c609-4403-ab01-1bdd6173a2f6',N'Activa','2026-12-23T14:31:55.067'),
('5c0f84e4-cf10-4392-8845-48c2f9b591e5','d10b2664-bcd4-4b6e-b7fc-5b90a46f802b','c0030001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('1247470f-426f-4850-a3fc-48dfda2359d8','1831e58c-19f7-45f1-9ca0-93b1f128295d','c0030001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('a85e914e-600f-4e48-a628-48e5282f0e71','52341011-2a40-c95e-de6a-13b36a955f9c','b0020001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('df042e21-1ae8-4944-9461-48e58132011e','b9c8f408-ef98-74fa-cdd8-b8b173be2af5','b0020001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('923d629b-cd8e-4246-a1b2-48e751fa7df6','4a574336-3d5b-a24d-97e4-482a0a66bb7d','b0020001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('5eb88899-ed9d-4b4e-a9b4-48f333c813ef','0913bd68-707d-4a4f-9f4a-6b2544d57259','c275b606-b8f9-4484-8485-800f214fd1f6',N'Activa','2026-12-23T14:31:55.067'),
('309f0308-9802-423a-b3b0-49000bb8d715','371f1267-41bd-4667-8f52-7589b6f3c8f5','f8fec645-a22b-4e54-98e7-cb713d0e194c',N'Activa','2026-12-23T14:31:55.067'),
('88941246-e89c-40f2-81a0-4901902e116c','526e22ba-ac7c-402a-af04-0cde97f3e6c3','c0050001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('6430c32c-f907-407a-bed4-4902917c8c89','60e51452-d234-47de-a202-5ca2d19556c4','d2214227-a5b1-4bc6-8547-2c4c07f282bf',N'Activa','2026-12-23T14:31:55.067'),
('c451deaf-7bb9-4f00-bb69-494f513b2bf7','a85a8f6f-6b38-9728-0499-34af212a08cf','819c09ad-402a-43b6-8175-879c0049ba19',N'Activa','2026-12-23T14:31:55.067'),
('fb26c81a-4dd5-4179-8cfa-49acba45c65a','5b1af946-a3e4-49e6-8c9b-b8acabdd093b','1f8b0c18-c99c-4ba3-8cb3-7f7ec30da2e0',N'Activa','2026-12-23T14:31:55.067'),
('f1bb5fca-b950-4e47-b456-49c3108335b3','b77f87d6-9002-4d09-81e6-047ec8b659fc','c0070001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('c9ab68a4-d88b-47a8-91af-49dbf9dada5b','5960d6df-7dfa-4da7-8689-37504d62d1e2','82df2b81-ce19-4760-b205-cf8abc114efe',N'Activa','2026-12-23T14:31:55.067'),
('7f3a7563-4251-44c9-8126-49dc0e54dfbf','d897f1b8-a9ef-487a-8a3a-0f5316e203a9','444aca47-67ca-4d06-a2ee-98764a86aa3a',N'Activa','2026-12-23T14:31:55.067'),
('43ea69ff-f261-4e2e-9202-49e586810fdf','a88a52ac-59f5-4021-8f15-ab77e46d7a1c','83e76f4c-77e5-4b5d-be50-a4bfbd7fff33',N'Activa','2026-12-23T14:31:55.067'),
('2876196e-dc25-4aca-9ca1-49e8cc572446','05de2cba-6697-4254-9f10-267a1268b590','ca72516a-3035-4272-8452-5c0704712b0d',N'Activa','2026-12-23T14:31:55.067'),
('3e4e623c-ca6c-40e9-802c-4a26e537b51d','a85a8f6f-6b38-9728-0499-34af212a08cf','b0020001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('ad402af4-ae02-40c7-88c4-4a5f2e8e4e0e','b77f87d6-9002-4d09-81e6-047ec8b659fc','c0070001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('f3b2e19c-9b39-4629-b711-4a816a7723e7','17b5401d-f890-4dae-92b6-d46ca38a4acf','4b9d2b71-cd75-4ce7-a528-e71be086e761',N'Activa','2026-12-23T14:31:55.067'),
('eb3755cb-24ad-4873-bbed-4a82230fcc77','779cfc42-52a6-4d82-a7c9-195bd0ab5bee','c0020001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('ccb77660-9896-44af-82a4-4a90f8ccb13f','30335619-eb45-4e4d-8406-cb7506811ce0','5c0eef9c-f526-4fcb-a3cc-3c035506ed80',N'Activa','2026-12-23T14:31:55.067'),
('13d70c36-1a69-4528-bb33-4a9bbf32f99d','d897f1b8-a9ef-487a-8a3a-0f5316e203a9','74007985-7ffe-4d00-99a0-999d3129f69d',N'Activa','2026-12-23T14:31:55.067'),
('c7acb605-ef52-40a1-b605-4a9dec64fec8','779cfc42-52a6-4d82-a7c9-195bd0ab5bee','5321cc86-ede0-495a-a489-322ca2d71af5',N'Activa','2026-12-23T14:31:55.067'),
('8be9bb8a-4e85-497c-b8e7-4aa5f7af2a7b','ce37ed95-3be9-4eec-92e9-a03933f8d4e0','d49a1f85-721d-479a-824a-791621b666be',N'Activa','2026-12-23T14:31:55.067'),
('d1f73732-622d-4673-b0e8-4ab5bd94e171','2e836eb2-04c4-f662-5b3e-d1e8ba5b6791','b0020001-0000-0000-0000-000000000007',N'Activa','2026-12-23T14:31:55.067'),
('4591fdeb-b9a5-4a08-9263-4abe401b5959','b77f87d6-9002-4d09-81e6-047ec8b659fc','4dae1257-b9e6-4b87-ac22-bbf2efae0aa6',N'Activa','2026-12-23T14:31:55.067'),
('9195b44f-d7de-4c4b-9c2d-4acb43d67cfc','676d15ee-52e5-fa34-1e4c-22defa78de46','b0020001-0000-0000-0000-000000000008',N'Activa','2026-12-23T14:31:55.067'),
('3381669b-ff4d-4343-85c6-4acf1762fa2e','9ba9a5fb-c3b8-b2f1-1e78-ce7857bec81c','11c6d13f-c619-4df0-97c7-a27532223fb7',N'Activa','2026-12-23T14:31:55.067'),
('26760dfe-1fb4-46f2-8518-4add373624e1','371f1267-41bd-4667-8f52-7589b6f3c8f5','83e76f4c-77e5-4b5d-be50-a4bfbd7fff33',N'Activa','2026-12-23T14:31:55.067'),
('7088c992-8a94-4a4f-b7a8-4b0596920b87','cc030b92-9c8b-4e29-93fc-bc495b06447e','93318cda-351d-4196-a260-70e889d51276',N'Activa','2026-12-23T14:31:55.067'),
('73abeb7a-e6f8-4723-aa09-4b11bebe1f0d','f9e5c16b-bf0c-4381-a7a9-f6ed61cb031f','6f34fe27-3a93-4693-b2ae-489b5633902b',N'Activa','2026-12-23T14:31:55.067'),
('1c34ba2a-0f02-40f4-8f5b-4b22a9c557dc','e13e1e19-1b1b-40ae-a659-e89301793f97','cfd0ed0b-3753-4ce6-bb08-66d558019165',N'Activa','2026-12-23T14:31:55.067'),
('9bca7622-0980-4476-8ab3-4b81feb9c689','75275d84-b8d7-dc53-e746-568e12d291d0','c0030001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('847f6164-cf0d-4898-aa6a-4b8ff2689291','e13e1e19-1b1b-40ae-a659-e89301793f97','7149eb5b-d162-47d8-9ae1-c2ab22b26f48',N'Activa','2026-12-23T14:31:55.067'),
('1513b205-8bbc-4a31-a574-4b92427a648f','44c1e2ca-5dab-43e9-913e-b41a867c1337','379f69cd-2430-466d-b239-b170dd160c40',N'Activa','2026-12-23T14:31:55.067'),
('391050b5-c801-4d7b-b748-4b9c5337e688','4f51d84e-cea7-49a3-8738-7acc694f5811','1029af25-c609-4403-ab01-1bdd6173a2f6',N'Activa','2026-12-23T14:31:55.067'),
('a256fdf7-55f9-40e6-8049-4bed2d235a57','4ee4e233-f823-4da6-baf8-be04fab4e044','c0010001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('492574b8-ef58-478e-98f2-4c01cd84e038','3c35ac6e-af41-4273-a7c5-1a4a9ede2340','241bf23c-c6f0-4eaa-8f26-04f323b93c47',N'Activa','2026-12-23T14:31:55.067'),
('686e20e6-63f5-416c-9465-4c2b7e21ba27','3c35ac6e-af41-4273-a7c5-1a4a9ede2340','c275b606-b8f9-4484-8485-800f214fd1f6',N'Activa','2026-12-23T14:31:55.067'),
('c3d9170a-4c29-4600-bbe9-4c47aad97d4b','60503d79-7b3d-4aa9-94a3-70cdad67c945','c0030001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('f9f84bd1-2f95-46e4-8078-4c6159f2b2ee','3ffc4e6f-0485-4fa4-9aec-2acd9fddcfa9','c0070001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('e5567681-4cc2-482b-905b-4c708dcbf998','d3922825-5461-4360-952c-edb5e2aaea11','6630953c-02b5-44f1-beba-58df59279970',N'Activa','2026-12-23T14:31:55.067'),
('6ffe988d-2300-4d9d-8cf3-4c77b9cd3d87','8f5ca336-4c88-418f-8622-098b34a1c353','f8fec645-a22b-4e54-98e7-cb713d0e194c',N'Activa','2026-12-23T14:31:55.067'),
('e44cab04-4d00-40d3-886c-4c799f7ffe29','278b68bf-0f18-4110-b22d-7ad20f384957','c0060001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('ac796d9d-f50e-4d89-a35b-4c924f94cbfc','74b39207-e54a-4645-a7db-f2f05b43155f','e3f1c60d-ce66-4b3b-acd5-ada29f18f9be',N'Activa','2026-12-23T14:31:55.067'),
('9e729616-b4cd-4ff7-a576-4ca4ede3c4c5','b77f87d6-9002-4d09-81e6-047ec8b659fc','7149eb5b-d162-47d8-9ae1-c2ab22b26f48',N'Activa','2026-12-23T14:31:55.067'),
('855a0bd9-d36e-48ce-8924-4ca92e278a71','e6f1671b-9d3e-43e7-b925-943ceff8bf02','c0070001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('4251a169-a809-4c2f-951d-4cadfe1f09da','9973337b-7e2a-4f1b-b6c6-4ba991c38f8f','c0070001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('5a59e43b-6901-4d90-9c5d-4cd4e0cf3051','581b7b13-adfe-4482-ad61-2f6be6583548','74007985-7ffe-4d00-99a0-999d3129f69d',N'Activa','2026-12-23T14:31:55.067'),
('f663e5eb-bbd1-42eb-ae45-4cd774602396','d10b2664-bcd4-4b6e-b7fc-5b90a46f802b','5d82dee9-7dcc-4376-a433-c7754bba9df8',N'Activa','2026-12-23T14:31:55.067'),
('74714add-320f-4a54-81b6-4d0e46492a4d','c950d0e1-30dc-4f32-9407-b43a025c27be','c0070001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('9aeebcee-5e66-45d4-a9b2-4d0ecc68523e','b0eaf055-f890-4d0c-9cca-acbb6d70bfcf','5fb05b53-efbe-431c-b530-a2ef778d0840',N'Activa','2026-12-23T14:31:55.067'),
('efa71f83-1796-43d1-b932-4d6f2803750d','95ae7f78-1090-490d-bd20-31f38427d8f1','ed8ac79e-9474-4b82-a478-2eb095b06b13',N'Activa','2026-12-23T14:31:55.067'),
('83246b2d-b739-4259-8b32-4d9e6e61018e','f9e5c16b-bf0c-4381-a7a9-f6ed61cb031f','7d87dc0f-47b5-4308-a9de-e75fbfbd3844',N'Activa','2026-12-23T14:31:55.067'),
('4ca9ca86-29e5-41c3-b432-4da524a53290','6bd30820-7f2c-7ad5-12c1-612676b9d7b8','6bc49248-b494-4ac5-bcad-6d74418343d5',N'Activa','2026-12-23T14:31:55.067'),
('52ba8cbc-d2c7-4e8c-a1dd-4db1c63a2f76','fde1bc01-2694-4f96-844f-c1f16d238b85','5d82dee9-7dcc-4376-a433-c7754bba9df8',N'Activa','2026-12-23T14:31:55.067'),
('29d2ce5b-c4e5-4cfe-be49-4ddb19e11cb9','2d780848-6cf2-41a3-adf6-389d65c3fb9a','1b8c76c9-45d0-44e5-bc09-9d0946b1e18a',N'Activa','2026-12-23T14:31:55.067'),
('7e5113b5-c10c-48a3-8da3-4df00a1c0c7d','1fd06cf4-1dfa-430c-b8bf-2201519277cb','da3d46b8-cb99-46b4-bdc9-51ad616467c6',N'Activa','2026-12-23T14:31:55.067'),
('6de1c53e-2cc7-45c6-91ee-4df37b4be9bd','bb49a37e-afc4-3a56-77cc-96370950c9a2','b0020001-0000-0000-0000-000000000012',N'Activa','2026-12-23T14:31:55.067'),
('ff65c5b0-5763-422e-8edf-4dfcf2649258','60e51452-d234-47de-a202-5ca2d19556c4','647f012f-3ead-441a-b308-4a319d8b1dc8',N'Activa','2026-12-23T14:31:55.067'),
('3000b5c6-c286-4868-9260-4e06f53d6241','2452516d-5d24-4d9d-8299-ed8b2ab6fe86','1029af25-c609-4403-ab01-1bdd6173a2f6',N'Activa','2026-12-23T14:31:55.067'),
('593131c8-f202-40b0-a75d-4e18cc7dc639','0baea420-f0c0-aae1-7b49-132e8be7cb25','b0020001-0000-0000-0000-000000000012',N'Activa','2026-12-23T14:31:55.067'),
('1d91eea4-2ade-446d-989a-4e1dbd3b964c','42f9e2e2-b145-4be5-b5bd-d61d4f0f399c','e3be6bff-a54c-4d8a-8496-ea02773dd551',N'Activa','2026-12-23T14:31:55.067'),
('974becbb-e742-4077-8993-4e2a9a4c19eb','2e836eb2-04c4-f662-5b3e-d1e8ba5b6791','e5a0a915-443c-423a-8a54-2d0c16efaacc',N'Activa','2026-12-23T14:31:55.067'),
('f57b56a0-83c5-4f26-a260-4e515074a091','41d2a329-2e96-4a9b-857a-0eef24fb9858','c0010001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('540a0ebe-29fd-4ba0-871e-4eaf6ac3e1e5','fe1a8dfb-1962-473e-8247-27434eb3ba23','c0030001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('838b5bd7-a34b-4545-b9bc-4ec9d4165104','d3922825-5461-4360-952c-edb5e2aaea11','a352a788-b8b6-4057-b72d-797883f2f349',N'Activa','2026-12-23T14:31:55.067'),
('eaae77cc-563e-45f8-9f89-4ee1c7c73077','9ba9a5fb-c3b8-b2f1-1e78-ce7857bec81c','b0020001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('646653b4-64a8-44e0-801c-4eeb1c00be9e','3c35ac6e-af41-4273-a7c5-1a4a9ede2340','c0020001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('2e3cca94-452b-437d-b0ef-4f0152572882','0daebe7f-43ee-444b-8465-c78414dadf07','2d4d339b-dd50-4e76-8d4c-b3f1154a506a',N'Activa','2026-12-23T14:31:55.067'),
('e59f1ee9-0f3c-4889-af96-4f0ffbace09b','b9c8f408-ef98-74fa-cdd8-b8b173be2af5','11c6d13f-c619-4df0-97c7-a27532223fb7',N'Activa','2026-12-23T14:31:55.067'),
('ec4e4bb9-506a-4a08-b08e-4f12dd1444c1','c58347d2-3e81-4ba8-b0ae-c2061e938663','c0070001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('39157518-1a37-475e-9bd2-4f1b45313cf1','33628ca9-9227-4acb-a362-e3fa644f0b03','c275b606-b8f9-4484-8485-800f214fd1f6',N'Activa','2026-12-23T14:31:55.067'),
('39948810-7f15-4bab-bd44-4f8bdd12a6b8','05de2cba-6697-4254-9f10-267a1268b590','a0e4fac5-32b9-4366-bbd9-fc0cd4ad3732',N'Activa','2026-12-23T14:31:55.067'),
('db8db6cd-77a5-4b2b-8f70-4f91d128f8a2','acc0b633-c1a2-4b58-8f0b-1b1a5ec420c3','c0010001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('266d38a5-7599-48c6-a1a0-4f9230b9dacc','bf939368-3eef-4041-88dd-a88a84f83591','6f34fe27-3a93-4693-b2ae-489b5633902b',N'Activa','2026-12-23T14:31:55.067'),
('d8a14f44-2dff-45b3-a8b0-4f9d85ed35f8','490debb7-7ec5-d909-7c50-93ec9be61319','98fd3450-5ffc-4079-9f5c-c935aa9bb6ea',N'Activa','2026-12-23T14:31:55.067'),
('fd3df511-ee77-4e73-aef8-4f9df460c157','e2159c4f-f102-46ab-8b86-7b2be751fe22','ed8ac79e-9474-4b82-a478-2eb095b06b13',N'Activa','2026-12-23T14:31:55.067'),
('98bc082b-921b-49b8-a922-4fad6a9790c8','b77f87d6-9002-4d09-81e6-047ec8b659fc','a25bf876-cb5d-4f56-9033-1abc8b196c46',N'Activa','2026-12-23T14:31:55.067'),
('ca62ce81-2211-4665-8825-4fce5a4d3279','9d3249fb-e5ab-46c0-867c-370b0ec2e067','88939ecd-7b36-4815-9a1d-f87d805c3236',N'Activa','2026-12-23T14:31:55.067'),
('c091eb53-668f-4678-a07f-4fce62f496c3','efb5229e-a95b-4a5d-b35d-27400d805862','93318cda-351d-4196-a260-70e889d51276',N'Activa','2026-12-23T14:31:55.067')
;
INSERT INTO [aca].[Matriculas] ([Id],[EstudianteId],[SeccionId],[Estado],[FechaMatriculaUtc]) VALUES
('4551dc43-a85d-4dfd-845d-505ae3151226','1d2311a0-4aa2-4329-8620-a6a523c95031','f2f4f83e-e8df-40db-a6f1-f45c775f3641',N'Activa','2026-12-23T14:31:55.067'),
('34db9e0b-2419-42da-9af5-506390b1c9b1','2d780848-6cf2-41a3-adf6-389d65c3fb9a','c0010001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('1ffbdb59-315c-4c0f-bba7-506a385f8097','526e22ba-ac7c-402a-af04-0cde97f3e6c3','7f6301dc-8ef2-4b05-8f6e-e566ce26f1f9',N'Activa','2026-12-23T14:31:55.067'),
('28572c40-ac76-419c-ba30-506de9df7ca2','9d3249fb-e5ab-46c0-867c-370b0ec2e067','947c6dc3-658d-4411-a9a1-ac56e57457ac',N'Activa','2026-12-23T14:31:55.067'),
('bd24c65a-f5fe-4457-a1fe-50719aa4e4eb','7926db74-3b17-4521-a553-3590e5488988','c0030001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('bc3251ae-fdf4-436d-a1a8-509114f275ce','4f51d84e-cea7-49a3-8738-7acc694f5811','c0010001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('eeb993c8-46c7-4210-96d5-50a078a8541d','0dc7865a-b3cb-4915-b952-edff4cae9e24','c0020001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('8bae8eac-8cf7-4f1c-a498-5127050293e4','2452516d-5d24-4d9d-8299-ed8b2ab6fe86','6630953c-02b5-44f1-beba-58df59279970',N'Activa','2026-12-23T14:31:55.067'),
('1ece2c66-9ff5-4471-9eea-516ec4525cb0','0cd7e5c4-2ebe-4025-9406-5c943c66817f','c0050001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('ada61052-de4f-4476-86d0-518ebe2c4307','af2ae2a7-52b1-4c96-9471-b32c9daa480a','c0060001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('7c7020cd-3d4a-4270-8ad6-519c1af5f66a','d10b2664-bcd4-4b6e-b7fc-5b90a46f802b','74007985-7ffe-4d00-99a0-999d3129f69d',N'Activa','2026-12-23T14:31:55.067'),
('762b1836-89f8-4ff0-9cc7-51b67be72a7d','4da6fc7b-fd6f-12d7-5440-027c2aeec1b3','b0020001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('60264972-9259-4e82-a44b-51befb725437','17b5401d-f890-4dae-92b6-d46ca38a4acf','dc169575-5827-4609-9916-87fe7e632ade',N'Activa','2026-12-23T14:31:55.067'),
('0aab44c4-76ee-4931-a235-51c81ac306e2','74b39207-e54a-4645-a7db-f2f05b43155f','20343bcb-78f9-4151-923d-56049f795e32',N'Activa','2026-12-23T14:31:55.067'),
('80ee4222-ef8d-4510-81c3-51d417cdb3b8','371f1267-41bd-4667-8f52-7589b6f3c8f5','6f34fe27-3a93-4693-b2ae-489b5633902b',N'Activa','2026-12-23T14:31:55.067'),
('4c4edf57-3838-455c-955f-51d72bd0c8cd','c950d0e1-30dc-4f32-9407-b43a025c27be','c7286322-b0ad-4aa3-b080-811ceb0aad87',N'Activa','2026-12-23T14:31:55.067'),
('b3a74f91-93fc-4b31-a60c-51e061ba62a8','42f9e2e2-b145-4be5-b5bd-d61d4f0f399c','20343bcb-78f9-4151-923d-56049f795e32',N'Activa','2026-12-23T14:31:55.067'),
('e8e678b9-724f-4bcd-85ac-51f2a44ba38b','d897f1b8-a9ef-487a-8a3a-0f5316e203a9','93318cda-351d-4196-a260-70e889d51276',N'Activa','2026-12-23T14:31:55.067'),
('85e67a07-95b5-4005-b201-520d78e41fe9','e6f1671b-9d3e-43e7-b925-943ceff8bf02','c0070001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('7663ce41-7fd4-46f4-ad08-5232d8847f92','80342c16-ff45-4a9b-91f2-b0bbcf82afcf','ede33b1c-a357-4dc5-b6cd-8620e7a11ece',N'Activa','2026-12-23T14:31:55.067'),
('9be88741-99f1-42f4-9142-525472d5061b','2452516d-5d24-4d9d-8299-ed8b2ab6fe86','eee1ed4d-43d6-4df8-af52-138e5ca46957',N'Activa','2026-12-23T14:31:55.067'),
('65046f61-f596-438e-9b24-525c4f2c0fa2','f9e5c16b-bf0c-4381-a7a9-f6ed61cb031f','5c0eef9c-f526-4fcb-a3cc-3c035506ed80',N'Activa','2026-12-23T14:31:55.067'),
('c7c0720c-bf19-4c28-b7d8-5286602e9353','6fba10b1-3bc8-480a-9a3e-d78c3927e1b3','c0060001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('eba95d0b-b6e0-4da4-8089-528aac05c5d6','f7ed8694-ab64-42d0-b881-ff33d9b0ac36','c0050001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('17df4598-1a2f-444b-8911-52a493f4646f','74b39207-e54a-4645-a7db-f2f05b43155f','c6f17af2-5e99-4d7a-bdeb-688f0e28536a',N'Activa','2026-12-23T14:31:55.067'),
('925c8c95-8ccb-4d4b-8982-52b13c72558d','4f51d84e-cea7-49a3-8738-7acc694f5811','c0010001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('5e4721c3-0f0d-4912-91e8-52ba4eb0be3f','51040a8b-c8cf-f38c-4c50-d458b3084edc','b0020001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('5f55170c-04ae-44b9-91e0-52dba338dfaf','17b5401d-f890-4dae-92b6-d46ca38a4acf','5b1b8234-ec00-49cf-88e7-b97e333b7506',N'Activa','2026-12-23T14:31:55.067'),
('5a97c92f-ee20-4af1-8fab-52e1d95e7120','80342c16-ff45-4a9b-91f2-b0bbcf82afcf','7efd5919-8184-4103-89b1-f339f585809e',N'Activa','2026-12-23T14:31:55.067'),
('39b736ea-7740-4146-b7e2-52e56d76b6b2','676d15ee-52e5-fa34-1e4c-22defa78de46','46d0564c-f2e7-4e7c-a4ec-82321ff02861',N'Activa','2026-12-23T14:31:55.067'),
('cb494a9b-1d8a-4013-bf7a-52e69a5f3160','cc030b92-9c8b-4e29-93fc-bc495b06447e','c0030001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('1cccf8a3-ee8d-469f-821c-53000d75374f','d897f1b8-a9ef-487a-8a3a-0f5316e203a9','c0030001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('0e0d3934-efc5-4563-8d19-53417791413e','96ad81a0-22b8-4012-8352-34c8e1f73f0a','93318cda-351d-4196-a260-70e889d51276',N'Activa','2026-12-23T14:31:55.067'),
('c6a1955e-93aa-4cd1-8148-534283c19a9a','8a06e765-4fce-400a-9aa2-dbef18dd8847','3e6d49fe-0082-43ca-b61a-663a984378b4',N'Activa','2026-12-23T14:31:55.067'),
('57e69585-c750-4f6e-9c84-5344b4e119f0','e13e1e19-1b1b-40ae-a659-e89301793f97','c0070001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('ca69108b-dd0f-4ecf-a3bd-534548e27f51','490debb7-7ec5-d909-7c50-93ec9be61319','819c09ad-402a-43b6-8175-879c0049ba19',N'Activa','2026-12-23T14:31:55.067'),
('55964188-41fa-4095-bca0-534fea2b214e','526e22ba-ac7c-402a-af04-0cde97f3e6c3','c3eb502f-cecf-40fb-b988-c0282b872d7e',N'Activa','2026-12-23T14:31:55.067'),
('e106a4ac-6500-4c84-8240-535ed73d69cb','d897f1b8-a9ef-487a-8a3a-0f5316e203a9','43e3a386-c6ee-4362-b059-25a64e6a0822',N'Activa','2026-12-23T14:31:55.067'),
('09ec5bae-4eec-4788-b344-53b219e9340c','78da8455-79d6-4f7b-8d45-c0e0947e0fea','e3f1c60d-ce66-4b3b-acd5-ada29f18f9be',N'Activa','2026-12-23T14:31:55.067'),
('d18d945f-6cc2-41b1-b6e1-53b539ddb559','d10b2664-bcd4-4b6e-b7fc-5b90a46f802b','f09983ca-abdd-496f-8b8a-973eabcb9a6e',N'Activa','2026-12-23T14:31:55.067'),
('a7095530-fcba-4bcb-93db-53ec7b72b782','278b68bf-0f18-4110-b22d-7ad20f384957','6f34fe27-3a93-4693-b2ae-489b5633902b',N'Activa','2026-12-23T14:31:55.067'),
('d077816d-ea1b-4f82-8757-5406f857ead4','5960d6df-7dfa-4da7-8689-37504d62d1e2','2bc336ec-7170-46bc-b6f4-94a6c856e8b4',N'Activa','2026-12-23T14:31:55.067'),
('776e6512-c01a-43e7-a68b-540c79f19be3','4b6641c5-8aff-0667-f4e3-fabb17f172d9','b0020001-0000-0000-0000-000000000010',N'Activa','2026-12-23T14:31:55.067'),
('0e63d269-18c0-4191-9fed-543a75996473','1831e58c-19f7-45f1-9ca0-93b1f128295d','c0030001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('b7a5aac0-5bd2-4fcd-a9de-543ff976f304','f32b447b-e34e-0b56-fccc-e70e86ae614c','869cf256-e07a-48a0-b9f5-81c20a71d968',N'Activa','2026-12-23T14:31:55.067'),
('20d71111-9aff-49ab-856b-5442212cf6c5','676d15ee-52e5-fa34-1e4c-22defa78de46','6bc49248-b494-4ac5-bcad-6d74418343d5',N'Activa','2026-12-23T14:31:55.067'),
('6ed00da1-8191-442b-8a46-545908e23083','c940757a-80f7-4bf1-ad01-3f3e292c176e','5fb05b53-efbe-431c-b530-a2ef778d0840',N'Activa','2026-12-23T14:31:55.067'),
('3d6cd3fd-4a86-4c1a-9323-54835d5e33ae','05de2cba-6697-4254-9f10-267a1268b590','2616b206-787a-4a53-9a13-85001582c72e',N'Activa','2026-12-23T14:31:55.067'),
('d2c5a587-d7c2-4660-8e39-549611191cd6','91ffb70e-9cad-435c-9878-5a1c35bf239b','cbec1b80-bc8c-4f4d-889a-02ffa985d5ab',N'Activa','2026-12-23T14:31:55.067'),
('a9862f78-140c-4cbd-8ca7-549ffc457322','252109c1-9e48-457f-bcea-92360ad760b8','c0030001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('23367767-e82c-4ffe-bff3-54f0c7b535e7','4b6641c5-8aff-0667-f4e3-fabb17f172d9','e5a0a915-443c-423a-8a54-2d0c16efaacc',N'Activa','2026-12-23T14:31:55.067'),
('ab1b6e53-fa13-4374-8e7a-54ffc51b1dec','490debb7-7ec5-d909-7c50-93ec9be61319','11c6d13f-c619-4df0-97c7-a27532223fb7',N'Activa','2026-12-23T14:31:55.067'),
('fda7c1e6-fc95-439c-96e8-55329ec3b6f8','61abf283-884b-43de-b64c-6c3d8577828a','6f34fe27-3a93-4693-b2ae-489b5633902b',N'Activa','2026-12-23T14:31:55.067'),
('72253842-bd6f-44cd-a456-55438962af66','cfaa697f-a1cc-e739-5ff3-d0b1adbfff3a','1989f07c-aef2-4eda-b98a-7562984acb46',N'Activa','2026-12-23T14:31:55.067'),
('c219830e-e53c-4b21-8b52-5570e952b83a','2452516d-5d24-4d9d-8299-ed8b2ab6fe86','9e1e690f-bf76-43f1-ab07-44e3aac48aa9',N'Activa','2026-12-23T14:31:55.067'),
('fd0d8852-e344-4d30-9f6c-558e8ac54bb3','1240f2ec-b0a2-43d8-ac7c-132b0d98ec54','c0050001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('765074a2-f8ad-44c2-bfdf-5599e171e0a1','3758fa65-27eb-4700-bd01-5ee280816fc8','c0020001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('c0876cf5-8beb-4868-ab5b-559f4806f8ca','7b5711cd-4ed5-4c6f-b328-ed0b29c22b41','a25bf876-cb5d-4f56-9033-1abc8b196c46',N'Activa','2026-12-23T14:31:55.067'),
('a43d71ae-c3e8-4fbe-877d-559fa794ff5e','6fba10b1-3bc8-480a-9a3e-d78c3927e1b3','83e76f4c-77e5-4b5d-be50-a4bfbd7fff33',N'Activa','2026-12-23T14:31:55.067'),
('8f5d86a0-b7dd-41f9-b1e1-55a144694a08','f7ed8694-ab64-42d0-b881-ff33d9b0ac36','e3f1c60d-ce66-4b3b-acd5-ada29f18f9be',N'Activa','2026-12-23T14:31:55.067'),
('fa79ce12-59a0-41e3-86cc-55c712a08245','c58347d2-3e81-4ba8-b0ae-c2061e938663','c0070001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('c4750e41-b58e-40a1-8db3-55c809c72ed0','17b5401d-f890-4dae-92b6-d46ca38a4acf','c0020001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('1d968d0a-2f2f-4459-8695-55cb75fd9f0a','79e10497-d66d-445e-8528-67ab8b3f78f8','c0010001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('89d50346-d60e-4d59-821b-55ed3d415283','fde1bc01-2694-4f96-844f-c1f16d238b85','c0030001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('4da0f763-1101-4bcd-86bf-55f99e89c974','220deab1-ebd8-4024-9921-2658c894201f','d49a1f85-721d-479a-824a-791621b666be',N'Activa','2026-12-23T14:31:55.067'),
('a2f2d5c1-5da6-496a-a9ca-55ffc186da8b','bb49a37e-afc4-3a56-77cc-96370950c9a2','97b82d1d-0f0c-4793-b771-7cb801ba66b4',N'Activa','2026-12-23T14:31:55.067'),
('b215d1af-295e-4e35-a736-5608e0ca1462','d10b2664-bcd4-4b6e-b7fc-5b90a46f802b','444aca47-67ca-4d06-a2ee-98764a86aa3a',N'Activa','2026-12-23T14:31:55.067'),
('d86b7fa7-4792-4136-977f-5627ca22d88e','f008dc4b-33dc-4be8-b8bb-35b630b09f4c','3a2da7be-802e-4514-bb1f-bcc4b95b03f3',N'Activa','2026-12-23T14:31:55.067'),
('30cf97e5-844d-4969-b6bb-562cb5e61051','1cdb9514-7f11-41e7-a106-bb79d92c6d1e','c0020001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('6904190a-c805-4257-a35b-56554d309e7e','60503d79-7b3d-4aa9-94a3-70cdad67c945','15e92930-bebc-4a64-aad3-0c93a962f64f',N'Activa','2026-12-23T14:31:55.067'),
('c83dd90a-5f0a-468b-9c7e-5663f8e64079','6b103a01-8a9d-e27a-e729-cd71157c2a97','97b82d1d-0f0c-4793-b771-7cb801ba66b4',N'Activa','2026-12-23T14:31:55.067'),
('b3bd55af-9b30-4d37-9a9e-567c16dbdc78','59a94d45-4a94-4e5a-b905-52265341789b','aa3bbf8b-17f4-45db-90d4-97c93cdbda57',N'Activa','2026-12-23T14:31:55.067'),
('4a943814-aadb-487a-9830-569d1a0d7632','6b103a01-8a9d-e27a-e729-cd71157c2a97','cddd8381-1d33-4f29-a9cc-cea3b0891478',N'Activa','2026-12-23T14:31:55.067'),
('6f2278dc-49d0-4606-bea4-56ca495f2aff','f008dc4b-33dc-4be8-b8bb-35b630b09f4c','c0050001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('eb1aee17-713d-4c43-a137-56ccd00d7026','c66a0377-8499-41b0-9957-8fe7a43a18b6','5321cc86-ede0-495a-a489-322ca2d71af5',N'Activa','2026-12-23T14:31:55.067'),
('9f4941de-47c1-4f8c-a3b1-56d0e4e39dc8','95ae7f78-1090-490d-bd20-31f38427d8f1','241bf23c-c6f0-4eaa-8f26-04f323b93c47',N'Activa','2026-12-23T14:31:55.067'),
('7ddb2a61-fe84-45bd-9038-56d26938f708','e13e1e19-1b1b-40ae-a659-e89301793f97','4dae1257-b9e6-4b87-ac22-bbf2efae0aa6',N'Activa','2026-12-23T14:31:55.067'),
('0c8fbb65-b725-47eb-b623-56dd6a129fd0','95ae7f78-1090-490d-bd20-31f38427d8f1','2bc336ec-7170-46bc-b6f4-94a6c856e8b4',N'Activa','2026-12-23T14:31:55.067'),
('b8bb6b90-6ae0-4db3-a08a-56e264213a81','2452516d-5d24-4d9d-8299-ed8b2ab6fe86','cc105f2f-7347-4f70-b941-6631e0fc92c8',N'Activa','2026-12-23T14:31:55.067'),
('e982b69f-8158-412f-9b1f-56f666ee8760','b2e7a95f-2f08-4e81-ab75-8eb1577676ae','ca72516a-3035-4272-8452-5c0704712b0d',N'Activa','2026-12-23T14:31:55.067'),
('1319e1a7-de72-405a-aaa9-56fe5bec0215','cfaa697f-a1cc-e739-5ff3-d0b1adbfff3a','97b82d1d-0f0c-4793-b771-7cb801ba66b4',N'Activa','2026-12-23T14:31:55.067'),
('a689c64a-4a3e-46ca-9454-572cc285af36','d46995f6-fcea-4b23-a251-9f6c7e2a6fcf','a413e956-3d1a-4f79-9266-2fc4ab710082',N'Activa','2026-12-23T14:31:55.067'),
('f9634b93-b92c-4a0f-9117-573a8ff5471b','5b1af946-a3e4-49e6-8c9b-b8acabdd093b','2d4d339b-dd50-4e76-8d4c-b3f1154a506a',N'Activa','2026-12-23T14:31:55.067'),
('d896459b-ac9c-4a06-8918-5751cf3154ec','ce37ed95-3be9-4eec-92e9-a03933f8d4e0','c0030001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('760e6c83-bbab-41d8-b4e0-57600714024a','4049963b-e25e-419b-9dd9-ac0f532f64c4','88939ecd-7b36-4815-9a1d-f87d805c3236',N'Activa','2026-12-23T14:31:55.067'),
('cd57bf7a-6540-4acd-8078-57635275bcd6','d9ce63ee-ffa6-4408-8225-04cb009cd34e','c0030001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('1417c98a-a671-4f25-8921-57841d0c237d','51040a8b-c8cf-f38c-4c50-d458b3084edc','b0020001-0000-0000-0000-000000000009',N'Activa','2026-12-23T14:31:55.067'),
('575ab68c-d5cd-4565-b786-57bf1493bc39','f7ed8694-ab64-42d0-b881-ff33d9b0ac36','90bf7d17-4abe-4250-8aae-6a4cfbe04288',N'Activa','2026-12-23T14:31:55.067'),
('16bd40b6-9290-4184-b422-57c79f9292c4','f008dc4b-33dc-4be8-b8bb-35b630b09f4c','21b2d80d-98ca-4ea3-8d86-b36272a12f95',N'Activa','2026-12-23T14:31:55.067'),
('7b4809f1-96c4-4011-a86a-57cbfc1f3952','c3d13ca1-8931-4cfe-997a-5f908cc507a6','c0020001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('b99f3a21-5da8-4807-bbae-57e5d25f3226','1777ce92-7fda-1005-8a15-544fe948adac','b0020001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('7a58f810-c98c-4a0b-a3dd-57f61f2dddc5','4049963b-e25e-419b-9dd9-ac0f532f64c4','544c8345-e987-4a3e-86f2-2cfec9091061',N'Activa','2026-12-23T14:31:55.067'),
('95586eb3-8da6-498f-8d36-57ff290126bc','efb5229e-a95b-4a5d-b35d-27400d805862','c0030001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('c44f2b7c-d750-4436-8cb5-5821aad4d3af','5108acae-5385-4c26-af35-0c518c515074','c0010001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('887c1b97-0048-4822-8f4d-5855d7fb19e7','4911ca6e-cf97-4970-9117-9d9ce5a06866','7d87dc0f-47b5-4308-a9de-e75fbfbd3844',N'Activa','2026-12-23T14:31:55.067'),
('81c93d48-010a-4101-89cb-585d35810e25','7b5711cd-4ed5-4c6f-b328-ed0b29c22b41','c0070001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('412a5b73-d6f0-4534-998b-5885fc6dce54','371f1267-41bd-4667-8f52-7589b6f3c8f5','c0060001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('59d35471-7436-4d81-be62-5894df53d5a7','cfaa697f-a1cc-e739-5ff3-d0b1adbfff3a','b0020001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('a0ee0b8e-5f80-445e-942b-58c35a7a9b16','33628ca9-9227-4acb-a362-e3fa644f0b03','a413e956-3d1a-4f79-9266-2fc4ab710082',N'Activa','2026-12-23T14:31:55.067'),
('2dbddb55-d6e3-4f46-af71-58da94114ef7','8ca69f6c-45b9-42a5-a629-e674089a02d2','379f69cd-2430-466d-b239-b170dd160c40',N'Activa','2026-12-23T14:31:55.067'),
('dbc8e202-311e-40b9-b9fe-58e2834c1fe7','0dc7865a-b3cb-4915-b952-edff4cae9e24','c0020001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('1af1075d-fe27-42a8-9135-58e52828a45e','5108acae-5385-4c26-af35-0c518c515074','a352a788-b8b6-4057-b72d-797883f2f349',N'Activa','2026-12-23T14:31:55.067'),
('6fa6a936-e292-4ae4-a150-58eaa1ca6460','8f5ca336-4c88-418f-8622-098b34a1c353','647f012f-3ead-441a-b308-4a319d8b1dc8',N'Activa','2026-12-23T14:31:55.067'),
('81506ad5-f2be-4ac5-8e26-58ed361bca1a','74b39207-e54a-4645-a7db-f2f05b43155f','c3eb502f-cecf-40fb-b988-c0282b872d7e',N'Activa','2026-12-23T14:31:55.067'),
('21ef1813-68b6-45ca-b2d1-58f0d32e760a','4a574336-3d5b-a24d-97e4-482a0a66bb7d','ec611e93-b251-4777-8a4a-7f8dba649e21',N'Activa','2026-12-23T14:31:55.067'),
('d0088703-3d7e-4b96-a282-58fa5e08470d','220deab1-ebd8-4024-9921-2658c894201f','74007985-7ffe-4d00-99a0-999d3129f69d',N'Activa','2026-12-23T14:31:55.067'),
('044e447e-4958-48cd-b7b3-58fc5035e401','b0eaf055-f890-4d0c-9cca-acbb6d70bfcf','c0070001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('12e7a4f1-7af7-48dc-b9da-58fcc3f7377f','74b39207-e54a-4645-a7db-f2f05b43155f','379f69cd-2430-466d-b239-b170dd160c40',N'Activa','2026-12-23T14:31:55.067'),
('d87a6142-e01c-4904-8072-59049400addd','4da49369-fc25-4462-9160-585cf0fdf471','c0070001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('321b9275-1ee2-499f-b604-59083fd845d1','e1b20322-a39a-4fad-b0d7-ce086fa2a887','947c6dc3-658d-4411-a9a1-ac56e57457ac',N'Activa','2026-12-23T14:31:55.067'),
('656803ab-d1c2-42f5-8674-590abed95064','d9ce63ee-ffa6-4408-8225-04cb009cd34e','5bc41480-0156-407e-8e19-8c51128f58d6',N'Activa','2026-12-23T14:31:55.067'),
('6a0fa6ce-e3bd-4875-9709-590e5741d917','60e51452-d234-47de-a202-5ca2d19556c4','1bf03008-cc9c-4d98-9b39-ff4f79e635dc',N'Activa','2026-12-23T14:31:55.067'),
('3e998d94-7e1a-42f6-88e5-590f36abec98','e2159c4f-f102-46ab-8b86-7b2be751fe22','10fe18b5-5671-40f3-bf06-3d6f3a0a1f2d',N'Activa','2026-12-23T14:31:55.067'),
('16f59968-70ef-4ca5-9632-593b158c67ae','b0eaf055-f890-4d0c-9cca-acbb6d70bfcf','c0070001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('8f121bc1-41f9-42c7-a1d0-59430bedbf81','44c1e2ca-5dab-43e9-913e-b41a867c1337','c0050001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('5e6969fa-bbac-4c69-a455-59487ff9fd2e','b9c8f408-ef98-74fa-cdd8-b8b173be2af5','ec611e93-b251-4777-8a4a-7f8dba649e21',N'Activa','2026-12-23T14:31:55.067'),
('2149f2ec-d8be-4963-b435-5965e5859646','e6f1671b-9d3e-43e7-b925-943ceff8bf02','c0070001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('8795291c-396e-4d45-bd9d-5972166830a3','e1b20322-a39a-4fad-b0d7-ce086fa2a887','5c0eef9c-f526-4fcb-a3cc-3c035506ed80',N'Activa','2026-12-23T14:31:55.067'),
('f13a2ff2-7377-4e8b-be06-599944aa79b6','416e8e78-0115-3a92-5072-2cff6b421220','530f726e-2565-4eed-8960-126a26c9f44b',N'Activa','2026-12-23T14:31:55.067'),
('07977474-fd76-4002-8e47-59cde0010e67','4da49369-fc25-4462-9160-585cf0fdf471','cbec1b80-bc8c-4f4d-889a-02ffa985d5ab',N'Activa','2026-12-23T14:31:55.067'),
('8a3ca1f1-617a-4757-a31e-59cfb38cb756','9973337b-7e2a-4f1b-b6c6-4ba991c38f8f','24dfceb4-516d-4929-b263-0c1b62a9275b',N'Activa','2026-12-23T14:31:55.067'),
('6b5bd4eb-8f45-437d-88df-59f7a4316ff8','779cfc42-52a6-4d82-a7c9-195bd0ab5bee','5bcadc37-9022-4108-b601-57347154ad27',N'Activa','2026-12-23T14:31:55.067'),
('fa266692-3423-4463-a536-5a318681fb93','aa3e2733-664b-4114-be12-879dd786f0cd','c0060001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('58d4242f-8ac3-40c2-ac62-5a32a93f3d12','4ee4e233-f823-4da6-baf8-be04fab4e044','20418072-c776-4d01-b316-7460b6b42ee8',N'Activa','2026-12-23T14:31:55.067'),
('a4cc79c0-4024-4a55-a59d-5a332a3201cb','b9c8f408-ef98-74fa-cdd8-b8b173be2af5','b0020001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('13379e18-e7a3-4c4a-aa46-5a35094ab6df','f32b447b-e34e-0b56-fccc-e70e86ae614c','e5a0a915-443c-423a-8a54-2d0c16efaacc',N'Activa','2026-12-23T14:31:55.067'),
('31f355cb-83db-4685-a475-5a4a1819b69e','0daebe7f-43ee-444b-8465-c78414dadf07','c0050001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('7ed5710b-9f6b-4047-bcd2-5a6a7f1c138b','42f9e2e2-b145-4be5-b5bd-d61d4f0f399c','c0050001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('a881f112-8573-4937-b3a5-5a843529e582','0cd7e5c4-2ebe-4025-9406-5c943c66817f','20343bcb-78f9-4151-923d-56049f795e32',N'Activa','2026-12-23T14:31:55.067'),
('eb8920be-3e7a-44ec-b135-5a8a365ab1ef','2d780848-6cf2-41a3-adf6-389d65c3fb9a','7efd5919-8184-4103-89b1-f339f585809e',N'Activa','2026-12-23T14:31:55.067'),
('3c859538-f1eb-4770-8318-5a9437e10112','371f1267-41bd-4667-8f52-7589b6f3c8f5','1097e28c-4729-4809-ac8f-a231910e6426',N'Activa','2026-12-23T14:31:55.067'),
('8060a5dc-d743-4ef9-a203-5a98eaf67633','80342c16-ff45-4a9b-91f2-b0bbcf82afcf','c0010001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('73045f57-9684-4a62-a459-5ab0a3681ca8','526e22ba-ac7c-402a-af04-0cde97f3e6c3','c0050001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('f7757edb-b9a7-4858-883d-5ab4e2117f6a','aa3e2733-664b-4114-be12-879dd786f0cd','d2214227-a5b1-4bc6-8547-2c4c07f282bf',N'Activa','2026-12-23T14:31:55.067'),
('f71f6831-d527-493c-9a26-5abfb939f31d','21b6bbc7-a99c-4671-8da3-992ba17a2b5d','9e1e690f-bf76-43f1-ab07-44e3aac48aa9',N'Activa','2026-12-23T14:31:55.067'),
('a8c6ece6-08d8-4aec-83f9-5adb3cd9b604','c950d0e1-30dc-4f32-9407-b43a025c27be','a25bf876-cb5d-4f56-9033-1abc8b196c46',N'Activa','2026-12-23T14:31:55.067'),
('a51969ff-94e9-4b68-8f31-5b3e84237f17','f32b447b-e34e-0b56-fccc-e70e86ae614c','819c09ad-402a-43b6-8175-879c0049ba19',N'Activa','2026-12-23T14:31:55.067'),
('03b1e543-7f8a-4a25-9caf-5b41374214ee','6bd30820-7f2c-7ad5-12c1-612676b9d7b8','b0020001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('e90fbd62-8f97-413e-ba43-5b6334874957','4da6fc7b-fd6f-12d7-5440-027c2aeec1b3','98fd3450-5ffc-4079-9f5c-c935aa9bb6ea',N'Activa','2026-12-23T14:31:55.067'),
('ef896c84-790a-482d-a285-5b8571ce6b95','416e8e78-0115-3a92-5072-2cff6b421220','b0020001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('a7450961-c5ef-4de0-aac8-5b863b4bf348','416e8e78-0115-3a92-5072-2cff6b421220','b0020001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('1d824b18-ea86-4746-9b34-5bdc21a96d4a','d7a297f3-4359-4431-a13b-2fedce35768a','4b9d2b71-cd75-4ce7-a528-e71be086e761',N'Activa','2026-12-23T14:31:55.067'),
('4ea0225c-63aa-4af1-9e9e-5be520abe6d4','f24b9308-0733-e649-2cad-803487706874','c0010001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('575ff193-1a37-4ac8-a665-5bfabda5f839','d73bc08c-06db-4ce0-b374-e676fad402b0','4b9d2b71-cd75-4ce7-a528-e71be086e761',N'Activa','2026-12-23T14:31:55.067'),
('ebc3cf27-077e-4fd4-b694-5bff35b9ae1a','a85a8f6f-6b38-9728-0499-34af212a08cf','e5a0a915-443c-423a-8a54-2d0c16efaacc',N'Activa','2026-12-23T14:31:55.067'),
('2aca23ec-60ba-4ee9-80a5-5c0622473d00','278b68bf-0f18-4110-b22d-7ad20f384957','c0060001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('55ec0028-7491-43c9-8be5-5c54108ac15b','7926db74-3b17-4521-a553-3590e5488988','43e3a386-c6ee-4362-b059-25a64e6a0822',N'Activa','2026-12-23T14:31:55.067'),
('31200090-8b4e-4a14-9dc2-5c81761c33fe','1cdb9514-7f11-41e7-a106-bb79d92c6d1e','5b1b8234-ec00-49cf-88e7-b97e333b7506',N'Activa','2026-12-23T14:31:55.067'),
('6fe880f0-4cc2-471b-b083-5c969873005a','4b6641c5-8aff-0667-f4e3-fabb17f172d9','98fd3450-5ffc-4079-9f5c-c935aa9bb6ea',N'Activa','2026-12-23T14:31:55.067'),
('2f632544-588c-4ae7-821c-5ca3aabe2244','60e51452-d234-47de-a202-5ca2d19556c4','c0060001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('1dd28807-dfd3-4b0a-9b20-5cb52b88c651','8ca69f6c-45b9-42a5-a629-e674089a02d2','2d4d339b-dd50-4e76-8d4c-b3f1154a506a',N'Activa','2026-12-23T14:31:55.067'),
('97a72761-72fe-48cb-9c81-5cd73352e3f7','371f1267-41bd-4667-8f52-7589b6f3c8f5','647f012f-3ead-441a-b308-4a319d8b1dc8',N'Activa','2026-12-23T14:31:55.067'),
('33365630-dc11-4ecc-80d8-5cd9243bd22e','c179322d-6ffd-465d-8fb3-3a49d7da0022','c0050001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('a7c38e20-9cd0-4b8f-8952-5cdb8446ffd8','90680a89-6c06-4459-b22d-c241a15c292d','c0010001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('55f6b916-0207-47fd-b7be-5ce40cc5063e','95ae7f78-1090-490d-bd20-31f38427d8f1','dc169575-5827-4609-9916-87fe7e632ade',N'Activa','2026-12-23T14:31:55.067'),
('960e6dcd-0c2b-4195-8625-5d3e374a91b6','a88a52ac-59f5-4021-8f15-ab77e46d7a1c','68c832ad-5d21-44a3-9fe2-d736327cc76e',N'Activa','2026-12-23T14:31:55.067'),
('ab5d629a-87c2-46cc-9344-5d71975648bf','51040a8b-c8cf-f38c-4c50-d458b3084edc','1989f07c-aef2-4eda-b98a-7562984acb46',N'Activa','2026-12-23T14:31:55.067'),
('1b7d1831-6e80-40bc-8db2-5d729aa3021d','91ffb70e-9cad-435c-9878-5a1c35bf239b','2616b206-787a-4a53-9a13-85001582c72e',N'Activa','2026-12-23T14:31:55.067'),
('e459310c-6287-4ae6-a9ef-5d7d1453b456','1cdb9514-7f11-41e7-a106-bb79d92c6d1e','c0020001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('20615e65-eb5c-4561-9874-5d7f828046b8','a8d88bdb-8ca5-4ae8-a870-52b24ada1158','4b9d2b71-cd75-4ce7-a528-e71be086e761',N'Activa','2026-12-23T14:31:55.067'),
('3cedd02d-2fec-4834-a567-5d8eeb0c7dae','9973337b-7e2a-4f1b-b6c6-4ba991c38f8f','ca72516a-3035-4272-8452-5c0704712b0d',N'Activa','2026-12-23T14:31:55.067'),
('b8c9f289-8552-4b00-94fe-5d9ca0681847','e6f1671b-9d3e-43e7-b925-943ceff8bf02','c0070001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('05261956-48e1-4866-8a1c-5daa7c8e8dd4','ca6f1672-e348-cbbf-36cc-40dbf6a55051','97b82d1d-0f0c-4793-b771-7cb801ba66b4',N'Activa','2026-12-23T14:31:55.067'),
('c2c55c8b-dbac-411f-ac82-5dd9d5ffc6ca','d10b2664-bcd4-4b6e-b7fc-5b90a46f802b','741fc130-b89a-4b60-96a0-05953ff7cf83',N'Activa','2026-12-23T14:31:55.067'),
('64cbbed4-9687-4334-8faf-5e17abebd6db','60503d79-7b3d-4aa9-94a3-70cdad67c945','c0030001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('1aa8e6a0-7dd4-46aa-a065-5e3c5eb699da','52341011-2a40-c95e-de6a-13b36a955f9c','b0020001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('e49fbbf6-cce5-472d-aaf0-5e508c9ed494','4f51d84e-cea7-49a3-8738-7acc694f5811','c0010001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('bf95e8f5-ca3b-44a1-bc92-5e77c39d70ae','e1b20322-a39a-4fad-b0d7-ce086fa2a887','d2214227-a5b1-4bc6-8547-2c4c07f282bf',N'Activa','2026-12-23T14:31:55.067'),
('f5bef9d9-2e4b-4f90-9663-5e92035faa9f','f7ed8694-ab64-42d0-b881-ff33d9b0ac36','c3eb502f-cecf-40fb-b988-c0282b872d7e',N'Activa','2026-12-23T14:31:55.067'),
('ab7926f9-a50e-4322-a8cd-5eaa662a18fc','33628ca9-9227-4acb-a362-e3fa644f0b03','727e7150-4ade-4a25-870e-62af6ba50f52',N'Activa','2026-12-23T14:31:55.067'),
('052e6066-5da2-4d4b-a10e-5eb54353fd8a','2452516d-5d24-4d9d-8299-ed8b2ab6fe86','ede33b1c-a357-4dc5-b6cd-8620e7a11ece',N'Activa','2026-12-23T14:31:55.067'),
('9ab4ad4a-534b-41b9-a5a5-5ebcd0b321a1','54b5e538-8ef1-43f2-bc0b-7084ef3461d7','a0e4fac5-32b9-4366-bbd9-fc0cd4ad3732',N'Activa','2026-12-23T14:31:55.067'),
('298af7c7-120a-479d-b531-5ed344426714','8fd3eae2-1875-416f-9747-06bb7b8d87b0','c0060001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('951f9f80-b1b6-45db-ba63-5f14cc00f4b7','779cfc42-52a6-4d82-a7c9-195bd0ab5bee','4b9d2b71-cd75-4ce7-a528-e71be086e761',N'Activa','2026-12-23T14:31:55.067'),
('10793705-66bb-4558-930b-5f3c84994c7b','c3d13ca1-8931-4cfe-997a-5f908cc507a6','4b9d2b71-cd75-4ce7-a528-e71be086e761',N'Activa','2026-12-23T14:31:55.067'),
('f21fabe6-a39f-4c60-a42e-5f4196fbad9e','a8d88bdb-8ca5-4ae8-a870-52b24ada1158','c0020001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('35009292-b2ba-424a-a8d8-5f42b3c886c2','e1b20322-a39a-4fad-b0d7-ce086fa2a887','c0060001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('04b229de-0af8-4760-8cc6-5f4af73eb3ed','95ae7f78-1090-490d-bd20-31f38427d8f1','c0020001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('17b22548-68b2-4952-8c95-5f5cadc83299','adcd8088-ff8c-44a3-8858-ab4bd702d222','cfd0ed0b-3753-4ce6-bb08-66d558019165',N'Activa','2026-12-23T14:31:55.067'),
('983b1d1f-e6d0-4e3b-816e-5f5eda0dd6a3','dbffeaf0-c489-4f40-b502-e6d2ec4b815d','741fc130-b89a-4b60-96a0-05953ff7cf83',N'Activa','2026-12-23T14:31:55.067'),
('e12377aa-92b6-41bb-a423-5f630bc745f8','cedacf6a-70a6-48b5-a327-061d3282659c','c0050001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('cf7f35d7-9400-4734-a746-5f66523ab02b','f24b9308-0733-e649-2cad-803487706874','9e1e690f-bf76-43f1-ab07-44e3aac48aa9',N'Activa','2026-12-23T14:31:55.067'),
('d4b570a6-9280-409e-a48d-5f835eb5600f','2d780848-6cf2-41a3-adf6-389d65c3fb9a','6630953c-02b5-44f1-beba-58df59279970',N'Activa','2026-12-23T14:31:55.067'),
('bf16840f-d2bb-45a6-81cc-5f8dd22b2af3','adcd8088-ff8c-44a3-8858-ab4bd702d222','cbec1b80-bc8c-4f4d-889a-02ffa985d5ab',N'Activa','2026-12-23T14:31:55.067'),
('913b2dbc-e17f-49eb-91a2-5fab3b9235e0','52f8e7c5-3242-43cf-ba10-ac3c2ab33f33','20418072-c776-4d01-b316-7460b6b42ee8',N'Activa','2026-12-23T14:31:55.067'),
('318a8428-dfb9-4fc4-b5da-5fbe01a25f27','41d2a329-2e96-4a9b-857a-0eef24fb9858','c0010001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('bb2f7fbd-e415-4053-abf6-5fc8781e22df','4049963b-e25e-419b-9dd9-ac0f532f64c4','c0060001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('c9604776-b230-42c4-aa9a-5fcbae85f072','d3199556-dad9-a1c6-9d5f-a5d693e35f20','b0020001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('6411b307-7134-41c5-b0fd-5fdbe3d23adf','41d2a329-2e96-4a9b-857a-0eef24fb9858','6630953c-02b5-44f1-beba-58df59279970',N'Activa','2026-12-23T14:31:55.067'),
('6fe42cfc-b6c1-465a-9860-5ff832413ed7','59a94d45-4a94-4e5a-b905-52265341789b','c0030001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('5aee7539-4710-460b-84a7-600cd2587ca7','d3199556-dad9-a1c6-9d5f-a5d693e35f20','1989f07c-aef2-4eda-b98a-7562984acb46',N'Activa','2026-12-23T14:31:55.067'),
('751aa603-7c41-42be-815f-6023bc2c9ff3','d10b2664-bcd4-4b6e-b7fc-5b90a46f802b','93318cda-351d-4196-a260-70e889d51276',N'Activa','2026-12-23T14:31:55.067'),
('57c076ff-4ac2-4966-83a2-603bfdc309c8','8f5ca336-4c88-418f-8622-098b34a1c353','68c832ad-5d21-44a3-9fe2-d736327cc76e',N'Activa','2026-12-23T14:31:55.067'),
('d674ff3c-22c0-4cb9-b65d-607836b18215','dcb01fc2-513e-43f5-b800-42a8abcec769','dc169575-5827-4609-9916-87fe7e632ade',N'Activa','2026-12-23T14:31:55.067'),
('bbb2b019-9ec3-43d9-a493-608de2dbebec','c3d13ca1-8931-4cfe-997a-5f908cc507a6','ed8ac79e-9474-4b82-a478-2eb095b06b13',N'Activa','2026-12-23T14:31:55.067'),
('e0dee9cd-6f37-45d0-bd85-60a5a90c52b5','6bd30820-7f2c-7ad5-12c1-612676b9d7b8','819c09ad-402a-43b6-8175-879c0049ba19',N'Activa','2026-12-23T14:31:55.067'),
('6006b3be-4478-40dc-bd6c-60bb6f5eb5a9','252109c1-9e48-457f-bcea-92360ad760b8','444aca47-67ca-4d06-a2ee-98764a86aa3a',N'Activa','2026-12-23T14:31:55.067'),
('c10df809-3617-4d9a-84b7-60beef99ec0f','f008dc4b-33dc-4be8-b8bb-35b630b09f4c','c0050001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('53bc06cc-de19-4649-9a51-60c13eec6af8','bf939368-3eef-4041-88dd-a88a84f83591','d2214227-a5b1-4bc6-8547-2c4c07f282bf',N'Activa','2026-12-23T14:31:55.067'),
('18fe3923-0461-476f-b18c-60e1dcbed388','0cd7e5c4-2ebe-4025-9406-5c943c66817f','c0050001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('1aef89dc-e00d-4275-905d-60e3f6dce520','779cfc42-52a6-4d82-a7c9-195bd0ab5bee','c0020001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('d02080ea-beca-4beb-92e4-60f84a7e3fa6','847d0c20-7f80-44ba-9328-3ad2578447ed','c0050001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('e1f877c2-9107-412c-a23b-612407ff2c26','61abf283-884b-43de-b64c-6c3d8577828a','88939ecd-7b36-4815-9a1d-f87d805c3236',N'Activa','2026-12-23T14:31:55.067'),
('ae9cae07-ca5d-4de1-8a26-612b560f225b','9973337b-7e2a-4f1b-b6c6-4ba991c38f8f','2616b206-787a-4a53-9a13-85001582c72e',N'Activa','2026-12-23T14:31:55.067'),
('b6cfb067-c386-4248-80eb-612d0e6b6cc1','3c35ac6e-af41-4273-a7c5-1a4a9ede2340','c0020001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('6e1ef59f-4571-48a4-823e-617c8dbb7ae9','d10b2664-bcd4-4b6e-b7fc-5b90a46f802b','a779321a-f271-430e-bb60-dfbefa94bd02',N'Activa','2026-12-23T14:31:55.067'),
('3a91a053-fc36-41a5-a8ac-6183e4da182c','676d15ee-52e5-fa34-1e4c-22defa78de46','11c6d13f-c619-4df0-97c7-a27532223fb7',N'Activa','2026-12-23T14:31:55.067'),
('0291ceab-a06a-4c1b-ba6e-6199f1a28af4','54b5e538-8ef1-43f2-bc0b-7084ef3461d7','c0070001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('e2e14e21-0dec-432a-8a3f-61a35afc7fc4','af2ae2a7-52b1-4c96-9471-b32c9daa480a','c0060001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('84bb085a-2dc2-4545-bd2e-61b14f1f1e98','adcd8088-ff8c-44a3-8858-ab4bd702d222','c0070001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('a3b8a11b-903b-426a-b2b9-61b77be611c5','6fba10b1-3bc8-480a-9a3e-d78c3927e1b3','c0060001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('9ecf4a32-4bb4-4289-80d3-61c373720bea','74b39207-e54a-4645-a7db-f2f05b43155f','c0050001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('7583560c-5d96-42b1-b1d8-61fb9b6bae9a','2452516d-5d24-4d9d-8299-ed8b2ab6fe86','69841629-27b1-4106-96bf-ad0eab4e2833',N'Activa','2026-12-23T14:31:55.067'),
('fa8bfaad-bf6b-48da-8c2c-6205304de9e8','e2159c4f-f102-46ab-8b86-7b2be751fe22','c0020001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('909503d5-3b32-4173-817d-6208824fec18','0daebe7f-43ee-444b-8465-c78414dadf07','c6f17af2-5e99-4d7a-bdeb-688f0e28536a',N'Activa','2026-12-23T14:31:55.067'),
('40acc86d-72af-4157-a065-6235d32fe1da','5108acae-5385-4c26-af35-0c518c515074','c0010001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('488a05aa-53ca-4993-b14c-62535037f843','f24b9308-0733-e649-2cad-803487706874','c0010001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('67de6e6c-eb4a-40fc-baee-625c9dc98815','95ae7f78-1090-490d-bd20-31f38427d8f1','c0020001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('3afd9bd1-235f-409b-a33a-625d3c739d0c','e1b20322-a39a-4fad-b0d7-ce086fa2a887','c0060001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('f16d15c5-62e8-4821-86a5-6273f8b45540','278b68bf-0f18-4110-b22d-7ad20f384957','c0060001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('9d30cdaf-420f-4e85-bf84-627565b8f01e','c179322d-6ffd-465d-8fb3-3a49d7da0022','c0050001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('bb94b5af-b7b0-4da4-b128-627f5f490fcb','dcb01fc2-513e-43f5-b800-42a8abcec769','5321cc86-ede0-495a-a489-322ca2d71af5',N'Activa','2026-12-23T14:31:55.067'),
('228bb8fb-3464-4681-b9ce-627ffd2e2e82','96ad81a0-22b8-4012-8352-34c8e1f73f0a','c0030001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('5459dc33-0628-4aa2-9560-629e012aa956','60e51452-d234-47de-a202-5ca2d19556c4','947c6dc3-658d-4411-a9a1-ac56e57457ac',N'Activa','2026-12-23T14:31:55.067'),
('2903f540-69f2-4521-9a8b-62eb3fe4c967','fde1bc01-2694-4f96-844f-c1f16d238b85','43e3a386-c6ee-4362-b059-25a64e6a0822',N'Activa','2026-12-23T14:31:55.067'),
('fd15b4a5-d52a-4729-932a-62fe1c78217f','52f8e7c5-3242-43cf-ba10-ac3c2ab33f33','6630953c-02b5-44f1-beba-58df59279970',N'Activa','2026-12-23T14:31:55.067'),
('2b9835be-d215-4440-8a98-630ce4a93c74','526e22ba-ac7c-402a-af04-0cde97f3e6c3','c0050001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('94133049-9cf7-4bd7-9e4d-63146b017bf1','4da49369-fc25-4462-9160-585cf0fdf471','3e6d49fe-0082-43ca-b61a-663a984378b4',N'Activa','2026-12-23T14:31:55.067'),
('76d3b998-6b32-4fa9-868a-633fd3886dfd','5b1af946-a3e4-49e6-8c9b-b8acabdd093b','da3d46b8-cb99-46b4-bdc9-51ad616467c6',N'Activa','2026-12-23T14:31:55.067'),
('d5e0aa32-7b3e-45ed-a972-634b906fe59c','fde1bc01-2694-4f96-844f-c1f16d238b85','b83894c5-bfff-41c7-9312-7b0dd1dcd1af',N'Activa','2026-12-23T14:31:55.067'),
('c94f92ac-d093-4667-a7f8-635803e15f87','4b6641c5-8aff-0667-f4e3-fabb17f172d9','6bc49248-b494-4ac5-bcad-6d74418343d5',N'Activa','2026-12-23T14:31:55.067'),
('09c75ae5-cbda-4b55-8a20-635eb320c03c','46a8dd16-8b84-405c-821f-379080ced578','6630953c-02b5-44f1-beba-58df59279970',N'Activa','2026-12-23T14:31:55.067'),
('09f100de-891d-4f76-8a73-63709e1896c0','dcb01fc2-513e-43f5-b800-42a8abcec769','07c0ac10-5fa8-40e9-ab54-ff30892836b2',N'Activa','2026-12-23T14:31:55.067'),
('7f106041-49bd-4c6a-9fa9-6371c2e59269','ca6f1672-e348-cbbf-36cc-40dbf6a55051','e5a0a915-443c-423a-8a54-2d0c16efaacc',N'Activa','2026-12-23T14:31:55.067'),
('3bde4f3d-a5b5-4e31-8a6a-639095b4f198','e6f1671b-9d3e-43e7-b925-943ceff8bf02','4ccb4255-dcdf-448e-9985-10b1fa8b1a53',N'Activa','2026-12-23T14:31:55.067'),
('92efac8c-b9f8-460c-9da1-63b6519bef16','5b1af946-a3e4-49e6-8c9b-b8acabdd093b','3a2da7be-802e-4514-bb1f-bcc4b95b03f3',N'Activa','2026-12-23T14:31:55.067'),
('c6b027a9-639f-405a-988f-640fcd6e70d9','1777ce92-7fda-1005-8a15-544fe948adac','b0020001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('1fb240b8-9986-4450-b4ac-641287020bbb','3758fa65-27eb-4700-bd01-5ee280816fc8','2bc336ec-7170-46bc-b6f4-94a6c856e8b4',N'Activa','2026-12-23T14:31:55.067'),
('59713921-6f89-44fd-a087-6426805dc6c4','490debb7-7ec5-d909-7c50-93ec9be61319','b0020001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('5070b4a8-8d9f-44e0-84fc-6429f972d120','e2159c4f-f102-46ab-8b86-7b2be751fe22','5bcadc37-9022-4108-b601-57347154ad27',N'Activa','2026-12-23T14:31:55.067'),
('7de2b9f5-3b91-4bec-80e5-642c8d4a7096','b73b4c2f-b91c-4aa5-8dbe-640c167c588f','1bf03008-cc9c-4d98-9b39-ff4f79e635dc',N'Activa','2026-12-23T14:31:55.067'),
('42fb2141-eb69-4bb9-bfaa-643cd01a0b81','3c35ac6e-af41-4273-a7c5-1a4a9ede2340','c0020001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('5479c7e2-1c5a-4270-b358-64414aa077c8','ca6f1672-e348-cbbf-36cc-40dbf6a55051','b0020001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('19ccca8b-b835-443f-ba8c-644e16d456cb','ce37ed95-3be9-4eec-92e9-a03933f8d4e0','b83894c5-bfff-41c7-9312-7b0dd1dcd1af',N'Activa','2026-12-23T14:31:55.067'),
('3597da99-080f-4537-8ec8-645552d4a4ab','4b6641c5-8aff-0667-f4e3-fabb17f172d9','46d0564c-f2e7-4e7c-a4ec-82321ff02861',N'Activa','2026-12-23T14:31:55.067'),
('8f544157-ff59-4a65-b762-6458f9d41212','7926db74-3b17-4521-a553-3590e5488988','d49a1f85-721d-479a-824a-791621b666be',N'Activa','2026-12-23T14:31:55.067'),
('0dd49fb1-112d-4d4a-8e94-6467cbb50242','79e10497-d66d-445e-8528-67ab8b3f78f8','69841629-27b1-4106-96bf-ad0eab4e2833',N'Activa','2026-12-23T14:31:55.067'),
('b565d98f-e873-4726-9269-647881fdb8a5','4b6641c5-8aff-0667-f4e3-fabb17f172d9','b0020001-0000-0000-0000-000000000007',N'Activa','2026-12-23T14:31:55.067'),
('fedcacf4-b0fc-4c22-83ef-6483b06e211b','52341011-2a40-c95e-de6a-13b36a955f9c','cddd8381-1d33-4f29-a9cc-cea3b0891478',N'Activa','2026-12-23T14:31:55.067'),
('9e2577be-339c-4eaf-ace4-649292ab0e97','46a8dd16-8b84-405c-821f-379080ced578','c0010001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000')
;
INSERT INTO [aca].[Matriculas] ([Id],[EstudianteId],[SeccionId],[Estado],[FechaMatriculaUtc]) VALUES
('13d6a41c-0a20-4eea-809f-64c6f0286c1c','d3199556-dad9-a1c6-9d5f-a5d693e35f20','b0020001-0000-0000-0000-000000000007',N'Activa','2026-12-23T14:31:55.067'),
('81d189b5-5114-4ac7-9010-64d43219588c','a88a52ac-59f5-4021-8f15-ab77e46d7a1c','7d87dc0f-47b5-4308-a9de-e75fbfbd3844',N'Activa','2026-12-23T14:31:55.067'),
('d55d374e-96b9-40cb-80f7-64fd3ef4fce5','6bd30820-7f2c-7ad5-12c1-612676b9d7b8','b0020001-0000-0000-0000-000000000011',N'Activa','2026-12-23T14:31:55.067'),
('a5f68c52-5d32-4339-bb23-651fec252124','e13e1e19-1b1b-40ae-a659-e89301793f97','c0070001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('89d57d77-9444-4cc2-a65d-652359de570b','a85a8f6f-6b38-9728-0499-34af212a08cf','98fd3450-5ffc-4079-9f5c-c935aa9bb6ea',N'Activa','2026-12-23T14:31:55.067'),
('a0cb33b7-e6de-4641-8eb2-65243204c53b','a8d88bdb-8ca5-4ae8-a870-52b24ada1158','727e7150-4ade-4a25-870e-62af6ba50f52',N'Activa','2026-12-23T14:31:55.067'),
('0bd2ff06-e1a0-449a-969e-652549e32209','4049963b-e25e-419b-9dd9-ac0f532f64c4','c0060001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('dc2f88de-7a77-48bb-add5-6532f05bdc2f','1777ce92-7fda-1005-8a15-544fe948adac','b0020001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('e2590185-e1c3-46de-b6bd-653fb89f2ef1','3ffc4e6f-0485-4fa4-9aec-2acd9fddcfa9','4ccb4255-dcdf-448e-9985-10b1fa8b1a53',N'Activa','2026-12-23T14:31:55.067'),
('882d32e8-11ae-476e-9bb9-6560921eb800','42f9e2e2-b145-4be5-b5bd-d61d4f0f399c','c0050001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('3aad81db-e5bf-4e4e-b9cf-6562ce209bea','5626d32c-dfce-429f-b922-176d0f7ed253','5fb05b53-efbe-431c-b530-a2ef778d0840',N'Activa','2026-12-23T14:31:55.067'),
('5b4b040e-5031-418a-8bb9-658d6624ef4c','0baea420-f0c0-aae1-7b49-132e8be7cb25','cddd8381-1d33-4f29-a9cc-cea3b0891478',N'Activa','2026-12-23T14:31:55.067'),
('8712da99-f42c-40f7-b5c2-65a7665da615','f008dc4b-33dc-4be8-b8bb-35b630b09f4c','e3be6bff-a54c-4d8a-8496-ea02773dd551',N'Activa','2026-12-23T14:31:55.067'),
('215e815c-e656-4faa-8bd6-65acfca50893','95ae7f78-1090-490d-bd20-31f38427d8f1','5321cc86-ede0-495a-a489-322ca2d71af5',N'Activa','2026-12-23T14:31:55.067'),
('3a12d776-a878-4a74-b513-65b19e48f2f3','a8d88bdb-8ca5-4ae8-a870-52b24ada1158','c0020001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('9abd4792-1a14-4f22-996d-65b6392bdaf6','ce37ed95-3be9-4eec-92e9-a03933f8d4e0','c0030001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('0e4834ae-37b0-4e2b-ac49-65b9e6f0223e','46a8dd16-8b84-405c-821f-379080ced578','7efd5919-8184-4103-89b1-f339f585809e',N'Activa','2026-12-23T14:31:55.067'),
('b8171813-e2f6-4de1-8c6f-65dc7d767776','f24b9308-0733-e649-2cad-803487706874','cc105f2f-7347-4f70-b941-6631e0fc92c8',N'Activa','2026-12-23T14:31:55.067'),
('ebb53c1d-a7d3-4aa5-9356-65de96797d5f','acc0b633-c1a2-4b58-8f0b-1b1a5ec420c3','cc105f2f-7347-4f70-b941-6631e0fc92c8',N'Activa','2026-12-23T14:31:55.067'),
('fd8c3ea2-38af-48ff-8165-65ee9bc8a4fc','9d3249fb-e5ab-46c0-867c-370b0ec2e067','d7919b78-5505-446d-b710-7418b3c71122',N'Activa','2026-12-23T14:31:55.067'),
('ce891e8d-2faa-4cad-801d-6646a1876315','ce37ed95-3be9-4eec-92e9-a03933f8d4e0','c0030001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('f83bf45f-288c-4bd7-8950-664a43e7bcf5','0913bd68-707d-4a4f-9f4a-6b2544d57259','10fe18b5-5671-40f3-bf06-3d6f3a0a1f2d',N'Activa','2026-12-23T14:31:55.067'),
('cb4ab064-efd2-4e51-976f-665b2fa3afc7','bf939368-3eef-4041-88dd-a88a84f83591','c0060001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('94d36fce-ce5e-4177-8bf6-665d3926ecac','0dc7865a-b3cb-4915-b952-edff4cae9e24','a413e956-3d1a-4f79-9266-2fc4ab710082',N'Activa','2026-12-23T14:31:55.067'),
('6459f4d8-391f-49e3-ba7c-6677c4042cf2','0daebe7f-43ee-444b-8465-c78414dadf07','e3f1c60d-ce66-4b3b-acd5-ada29f18f9be',N'Activa','2026-12-23T14:31:55.067'),
('54ff6b2e-378a-48d2-91f0-668ee62e6d98','b0eaf055-f890-4d0c-9cca-acbb6d70bfcf','c0070001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('02092613-77de-4cbc-b48a-66a0ac153c0d','e1b20322-a39a-4fad-b0d7-ce086fa2a887','c0060001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('1349d3d3-3dca-4718-95d1-66a9d810445e','3c35ac6e-af41-4273-a7c5-1a4a9ede2340','a413e956-3d1a-4f79-9266-2fc4ab710082',N'Activa','2026-12-23T14:31:55.067'),
('4c1dcb68-688d-4e7d-91f3-66ceb8740694','252109c1-9e48-457f-bcea-92360ad760b8','c0030001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('f56e4e4e-a18b-48a6-882f-66e6993b7ca1','3758fa65-27eb-4700-bd01-5ee280816fc8','c0020001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('f4c0b057-91e2-4dec-874b-66ff0e01e44c','163831bc-4511-48c9-be10-fd1a2e8b3c0b','fba26d5e-8ce4-49f5-ad39-6b411535cecc',N'Retirada','2026-10-29T17:41:34.352'),
('1e7489b3-ae14-4071-af0d-67020dff1af0','371f1267-41bd-4667-8f52-7589b6f3c8f5','c0060001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('798d10a8-fa66-4f4f-a49b-670898e4e2d3','ebc402ac-10a6-4989-9f39-abad2be683c5','c0010001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('80202c64-7785-457b-96b9-67131fbf42c3','af2ae2a7-52b1-4c96-9471-b32c9daa480a','c0060001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('58d757c9-f968-420b-86db-673cda0945b9','90680a89-6c06-4459-b22d-c241a15c292d','c0010001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('22642be1-ec98-404c-b041-674ed5206598','b9c8f408-ef98-74fa-cdd8-b8b173be2af5','b0020001-0000-0000-0000-000000000011',N'Activa','2026-12-23T14:31:55.067'),
('eb4fa697-00f3-4133-982f-67527c7315ca','c179322d-6ffd-465d-8fb3-3a49d7da0022','21b2d80d-98ca-4ea3-8d86-b36272a12f95',N'Activa','2026-12-23T14:31:55.067'),
('30fc37ff-c7d4-40a6-9af8-67566d99bc41','30335619-eb45-4e4d-8406-cb7506811ce0','947c6dc3-658d-4411-a9a1-ac56e57457ac',N'Activa','2026-12-23T14:31:55.067'),
('213e6048-270f-4a91-b9a5-676f860d20de','17b5401d-f890-4dae-92b6-d46ca38a4acf','226be970-e50f-4c50-b257-359d92b49767',N'Activa','2026-12-23T14:31:55.067'),
('279851e7-f567-4201-a4ca-679bf6571a53','4a574336-3d5b-a24d-97e4-482a0a66bb7d','b0020001-0000-0000-0000-000000000009',N'Activa','2026-12-23T14:31:55.067'),
('0c66e5a9-db0c-447f-8aaa-679cf95be8f3','90680a89-6c06-4459-b22d-c241a15c292d','1b8c76c9-45d0-44e5-bc09-9d0946b1e18a',N'Activa','2026-12-23T14:31:55.067'),
('5a94cada-2a3e-4a5b-a116-67b2201af234','3ffc4e6f-0485-4fa4-9aec-2acd9fddcfa9','c0070001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('ca9ea14f-1c00-41f2-8a65-67b7288d6a80','0dc7865a-b3cb-4915-b952-edff4cae9e24','c0020001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('721c199f-7328-4160-a18d-67c98266ccea','dcb01fc2-513e-43f5-b800-42a8abcec769','c0020001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('370590eb-c05c-4461-a147-67eb3e7e16a3','490debb7-7ec5-d909-7c50-93ec9be61319','46d0564c-f2e7-4e7c-a4ec-82321ff02861',N'Activa','2026-12-23T14:31:55.067'),
('6522e671-3872-4398-87ae-6810e70fd8f0','1d2311a0-4aa2-4329-8620-a6a523c95031','20418072-c776-4d01-b316-7460b6b42ee8',N'Activa','2026-12-23T14:31:55.067'),
('70273897-62a2-4bbf-b7f4-682fc4028012','52f8e7c5-3242-43cf-ba10-ac3c2ab33f33','88bc2a18-6331-4545-adc5-5083fb7b86ec',N'Activa','2026-12-23T14:31:55.067'),
('f67fe386-b942-483a-a33e-683b3b6463f5','b9c8f408-ef98-74fa-cdd8-b8b173be2af5','869cf256-e07a-48a0-b9f5-81c20a71d968',N'Activa','2026-12-23T14:31:55.067'),
('7a020028-fbf7-4113-b2f3-684fa4ef6ee9','1777ce92-7fda-1005-8a15-544fe948adac','11c6d13f-c619-4df0-97c7-a27532223fb7',N'Activa','2026-12-23T14:31:55.067'),
('9aca37f2-f42d-4173-9c33-68b4c1379db9','d3922825-5461-4360-952c-edb5e2aaea11','c0010001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('e98cd2fe-30f8-466d-b3f1-6911b0a37018','9ba9a5fb-c3b8-b2f1-1e78-ce7857bec81c','b0020001-0000-0000-0000-000000000012',N'Activa','2026-12-23T14:31:55.067'),
('08559f23-da3d-47da-8064-6914e5cfddf4','490debb7-7ec5-d909-7c50-93ec9be61319','cddd8381-1d33-4f29-a9cc-cea3b0891478',N'Activa','2026-12-23T14:31:55.067'),
('00fbdee5-375d-4d84-9b7f-6930469363c7','c3d13ca1-8931-4cfe-997a-5f908cc507a6','226be970-e50f-4c50-b257-359d92b49767',N'Activa','2026-12-23T14:31:55.067'),
('41cb646f-2fdd-47ff-a50c-6947bfc5204b','581b7b13-adfe-4482-ad61-2f6be6583548','b83894c5-bfff-41c7-9312-7b0dd1dcd1af',N'Activa','2026-12-23T14:31:55.067'),
('ef70c9e0-4c99-4ab3-91d0-695588b89090','30335619-eb45-4e4d-8406-cb7506811ce0','c0060001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('bf18d977-3175-49f4-b096-696f54324b8a','ca6f1672-e348-cbbf-36cc-40dbf6a55051','b0020001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('ca3579ed-c750-4948-bfa2-6986d6735bc4','a88a52ac-59f5-4021-8f15-ab77e46d7a1c','1bf03008-cc9c-4d98-9b39-ff4f79e635dc',N'Activa','2026-12-23T14:31:55.067'),
('691c6622-ad78-4d8a-9b0f-699202c0d1f1','52341011-2a40-c95e-de6a-13b36a955f9c','869cf256-e07a-48a0-b9f5-81c20a71d968',N'Activa','2026-12-23T14:31:55.067'),
('65c0f0c9-263d-4184-9346-699ea064c2a9','3c35ac6e-af41-4273-a7c5-1a4a9ede2340','c0020001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('56cead54-16a7-4e25-a5e9-69c0ce15fe33','41d2a329-2e96-4a9b-857a-0eef24fb9858','eee1ed4d-43d6-4df8-af52-138e5ca46957',N'Activa','2026-12-23T14:31:55.067'),
('7e697c5f-e47f-448b-a9df-69cac2e9bf99','4f51d84e-cea7-49a3-8738-7acc694f5811','f2f4f83e-e8df-40db-a6f1-f45c775f3641',N'Activa','2026-12-23T14:31:55.067'),
('c387ac86-6cec-49ad-9630-69e5ac5c4ccd','3ffc4e6f-0485-4fa4-9aec-2acd9fddcfa9','5fb05b53-efbe-431c-b530-a2ef778d0840',N'Activa','2026-12-23T14:31:55.067'),
('1d1cc4c7-6681-4331-a26d-69eadaed5c17','dcb01fc2-513e-43f5-b800-42a8abcec769','727e7150-4ade-4a25-870e-62af6ba50f52',N'Activa','2026-12-23T14:31:55.067'),
('6cd12c08-6665-4246-b00f-69f4bacf74de','3720420e-ed5f-4ae1-bcf8-6408da6039dd','2d4d339b-dd50-4e76-8d4c-b3f1154a506a',N'Activa','2026-12-23T14:31:55.067'),
('fa662783-91d7-433a-8423-6a00e03044c1','a88a52ac-59f5-4021-8f15-ab77e46d7a1c','544c8345-e987-4a3e-86f2-2cfec9091061',N'Activa','2026-12-23T14:31:55.067'),
('22e5fb73-3021-45a8-8558-6a092ea9f3b4','526e22ba-ac7c-402a-af04-0cde97f3e6c3','c0050001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('35e4e844-3dc8-4b15-aacd-6a166d610a38','1d2311a0-4aa2-4329-8620-a6a523c95031','c0010001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('624519e9-edad-44d2-824e-6a27da828578','3758fa65-27eb-4700-bd01-5ee280816fc8','c275b606-b8f9-4484-8485-800f214fd1f6',N'Activa','2026-12-23T14:31:55.067'),
('3f243536-04e6-4554-aba8-6a32b4e81b8b','79e10497-d66d-445e-8528-67ab8b3f78f8','f2f4f83e-e8df-40db-a6f1-f45c775f3641',N'Activa','2026-12-23T14:31:55.067'),
('58939860-bf4d-4d58-ac22-6a35eececaf7','54b5e538-8ef1-43f2-bc0b-7084ef3461d7','4dae1257-b9e6-4b87-ac22-bbf2efae0aa6',N'Activa','2026-12-23T14:31:55.067'),
('4c371e0e-b61b-4d08-b4bb-6a375116fe1e','1240f2ec-b0a2-43d8-ac7c-132b0d98ec54','c0050001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('8230836c-857f-4eee-9c35-6a384467ea80','1fd06cf4-1dfa-430c-b8bf-2201519277cb','c0050001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('b84b0b5a-c05a-4e68-9c40-6a47a4961fb6','d897f1b8-a9ef-487a-8a3a-0f5316e203a9','11f0882c-ae9a-4b64-928b-698e03f6433a',N'Activa','2026-12-23T14:31:55.067'),
('6cae0eec-f35d-45c4-82e9-6a4843e07177','a43e08e6-42e1-457c-989d-eb3ade465e1e','c0050001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('26bbdeb3-8820-480c-b503-6a4db7b0a60d','2452516d-5d24-4d9d-8299-ed8b2ab6fe86','a352a788-b8b6-4057-b72d-797883f2f349',N'Activa','2026-12-23T14:31:55.067'),
('a4a4ca9c-1086-4143-8942-6a5258762e32','52f8e7c5-3242-43cf-ba10-ac3c2ab33f33','dbe34262-771a-4807-a417-0657eb66fd6b',N'Activa','2026-12-23T14:31:55.067'),
('5326126d-f4bc-4963-8625-6a5e8a3c3a45','246eafe2-239f-460f-a079-9b600e55b96f','ede33b1c-a357-4dc5-b6cd-8620e7a11ece',N'Activa','2026-12-23T14:31:55.067'),
('d9697ac5-a802-4e4a-8157-6a649bc0bae6','61abf283-884b-43de-b64c-6c3d8577828a','d2214227-a5b1-4bc6-8547-2c4c07f282bf',N'Activa','2026-12-23T14:31:55.067'),
('bf632cc4-4c12-40ea-ae69-6a8782b5d67e','278b68bf-0f18-4110-b22d-7ad20f384957','68c832ad-5d21-44a3-9fe2-d736327cc76e',N'Activa','2026-12-23T14:31:55.067'),
('f4fb5f5e-0b72-4919-8280-6aa2e5f9b276','c940757a-80f7-4bf1-ad01-3f3e292c176e','c7286322-b0ad-4aa3-b080-811ceb0aad87',N'Activa','2026-12-23T14:31:55.067'),
('0c530025-21f2-47e2-b600-6aa638fdb7d8','a8d88bdb-8ca5-4ae8-a870-52b24ada1158','241bf23c-c6f0-4eaa-8f26-04f323b93c47',N'Activa','2026-12-23T14:31:55.067'),
('fa27a31b-1cf5-48ad-8f1e-6ac22e5167af','cc030b92-9c8b-4e29-93fc-bc495b06447e','d49a1f85-721d-479a-824a-791621b666be',N'Activa','2026-12-23T14:31:55.067'),
('5e601b3a-777e-4592-a324-6afadf2a1707','b77f87d6-9002-4d09-81e6-047ec8b659fc','ca72516a-3035-4272-8452-5c0704712b0d',N'Activa','2026-12-23T14:31:55.067'),
('f6b75191-239c-4d65-9f42-6b3967cf3c64','c179322d-6ffd-465d-8fb3-3a49d7da0022','e3be6bff-a54c-4d8a-8496-ea02773dd551',N'Activa','2026-12-23T14:31:55.067'),
('72e6bcce-2509-40e6-84ff-6b5f194cf65d','46a8dd16-8b84-405c-821f-379080ced578','c0010001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('efab304b-7ce8-42e3-ba77-6b5fcc6bc0cc','d46995f6-fcea-4b23-a251-9f6c7e2a6fcf','10fe18b5-5671-40f3-bf06-3d6f3a0a1f2d',N'Activa','2026-12-23T14:31:55.067'),
('a85586dd-e06a-41d3-b3c3-6b74a98b4462','b2e7a95f-2f08-4e81-ab75-8eb1577676ae','c0070001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('740a5d61-8567-4857-836d-6b753f2afc36','1cdb9514-7f11-41e7-a106-bb79d92c6d1e','c0020001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('9007d03b-99b5-49d9-8cc0-6b831819328f','1240f2ec-b0a2-43d8-ac7c-132b0d98ec54','23044873-faff-4710-aa90-a36099ade0ff',N'Activa','2026-12-23T14:31:55.067'),
('e93d97d5-84fc-4fb6-a778-6b9a8f60397f','8ca69f6c-45b9-42a5-a629-e674089a02d2','c0050001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('107a5698-b45e-4f59-97aa-6ba7c0648212','c58347d2-3e81-4ba8-b0ae-c2061e938663','ca72516a-3035-4272-8452-5c0704712b0d',N'Activa','2026-12-23T14:31:55.067'),
('433f1ff7-73a3-4bb8-9c08-6baeafd0dc34','2452516d-5d24-4d9d-8299-ed8b2ab6fe86','c0010001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('1846f03e-3d83-4a0b-93e0-6bbbebb5eeee','79e10497-d66d-445e-8528-67ab8b3f78f8','ede33b1c-a357-4dc5-b6cd-8620e7a11ece',N'Activa','2026-12-23T14:31:55.067'),
('99027371-b24d-4645-a35d-6bcb7ba6e3e2','17b5401d-f890-4dae-92b6-d46ca38a4acf','82df2b81-ce19-4760-b205-cf8abc114efe',N'Activa','2026-12-23T14:31:55.067'),
('b9390d95-5bf3-475f-a1bd-6be0a0dcac29','c950d0e1-30dc-4f32-9407-b43a025c27be','c0070001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('4f20e7bb-9963-40a3-810d-6bec840bb6d8','9d3249fb-e5ab-46c0-867c-370b0ec2e067','544c8345-e987-4a3e-86f2-2cfec9091061',N'Activa','2026-12-23T14:31:55.067'),
('e26b0654-4175-45d7-bfd0-6bf801a9b644','1831e58c-19f7-45f1-9ca0-93b1f128295d','a779321a-f271-430e-bb60-dfbefa94bd02',N'Activa','2026-12-23T14:31:55.067'),
('3f951224-342e-426a-8cb6-6c0e005aaba3','676d15ee-52e5-fa34-1e4c-22defa78de46','cddd8381-1d33-4f29-a9cc-cea3b0891478',N'Activa','2026-12-23T14:31:55.067'),
('cd934b44-0fc5-4476-9da7-6c1054fab21d','4911ca6e-cf97-4970-9117-9d9ce5a06866','544c8345-e987-4a3e-86f2-2cfec9091061',N'Activa','2026-12-23T14:31:55.067'),
('69b095ff-12b2-4b73-b93f-6c179ede7221','246eafe2-239f-460f-a079-9b600e55b96f','c0010001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('e65bd533-cf7a-430b-a587-6c219897edcf','4da6fc7b-fd6f-12d7-5440-027c2aeec1b3','b0020001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('314748f5-5354-4706-92c3-6c286a2d4e82','f32b447b-e34e-0b56-fccc-e70e86ae614c','98fd3450-5ffc-4079-9f5c-c935aa9bb6ea',N'Activa','2026-12-23T14:31:55.067'),
('b3808bb1-26d5-47f7-8bfc-6c40d747f87c','847d0c20-7f80-44ba-9328-3ad2578447ed','c0050001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('04d55445-c0b6-4606-811c-6c49424a7c0e','581b7b13-adfe-4482-ad61-2f6be6583548','741fc130-b89a-4b60-96a0-05953ff7cf83',N'Activa','2026-12-23T14:31:55.067'),
('98bfb0a1-aac7-4f7f-8ce5-6c4985c8bf2a','5626d32c-dfce-429f-b922-176d0f7ed253','a25bf876-cb5d-4f56-9033-1abc8b196c46',N'Activa','2026-12-23T14:31:55.067'),
('77764fc6-214d-4b60-ba51-6c9101e3ae87','7b5711cd-4ed5-4c6f-b328-ed0b29c22b41','4dae1257-b9e6-4b87-ac22-bbf2efae0aa6',N'Activa','2026-12-23T14:31:55.067'),
('7caa49fb-7631-4700-8b8e-6c935cec431f','220deab1-ebd8-4024-9921-2658c894201f','741fc130-b89a-4b60-96a0-05953ff7cf83',N'Activa','2026-12-23T14:31:55.067'),
('2d3c5ef3-a84e-482e-8e70-6ccf3b6c3f4a','60503d79-7b3d-4aa9-94a3-70cdad67c945','aa3bbf8b-17f4-45db-90d4-97c93cdbda57',N'Activa','2026-12-23T14:31:55.067'),
('f7cbefff-ec08-42c8-a261-6ce3e254951d','b0eaf055-f890-4d0c-9cca-acbb6d70bfcf','c0070001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('826916a3-a176-4070-94a0-6ceec8d1402c','d897f1b8-a9ef-487a-8a3a-0f5316e203a9','741fc130-b89a-4b60-96a0-05953ff7cf83',N'Activa','2026-12-23T14:31:55.067'),
('d645bb4b-99be-4dc5-b8dc-6cef38f3a155','526e22ba-ac7c-402a-af04-0cde97f3e6c3','c0050001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('0f75f07c-bdec-4cbd-9002-6cf0d17bbba8','bf939368-3eef-4041-88dd-a88a84f83591','6565fc71-03ed-4bbc-b741-0d483368e6d1',N'Activa','2026-12-23T14:31:55.067'),
('416de1d2-483b-4bcc-a278-6cf838639532','74b39207-e54a-4645-a7db-f2f05b43155f','e3be6bff-a54c-4d8a-8496-ea02773dd551',N'Activa','2026-12-23T14:31:55.067'),
('e7668ee3-5d2b-4139-bcc2-6d03cc34a50f','3720420e-ed5f-4ae1-bcf8-6408da6039dd','cc7d66c5-57cf-467e-9ea8-a2f584b13a4c',N'Activa','2026-12-23T14:31:55.067'),
('5da2c6c6-dbd8-421c-95f1-6d72dc63995a','4da6fc7b-fd6f-12d7-5440-027c2aeec1b3','819c09ad-402a-43b6-8175-879c0049ba19',N'Activa','2026-12-23T14:31:55.067'),
('a7fa3e4f-609d-418c-bb9d-6d8625154cfb','33628ca9-9227-4acb-a362-e3fa644f0b03','07c0ac10-5fa8-40e9-ab54-ff30892836b2',N'Activa','2026-12-23T14:31:55.067'),
('c7db9c9c-e015-438d-ac30-6dcbae417530','7926db74-3b17-4521-a553-3590e5488988','5d82dee9-7dcc-4376-a433-c7754bba9df8',N'Activa','2026-12-23T14:31:55.067'),
('0acf8a8f-7593-4780-9a42-6df43cf278cf','96ad81a0-22b8-4012-8352-34c8e1f73f0a','741fc130-b89a-4b60-96a0-05953ff7cf83',N'Activa','2026-12-23T14:31:55.067'),
('a66b7506-db79-4511-9ead-6df74642886f','3ffc4e6f-0485-4fa4-9aec-2acd9fddcfa9','2de9ff74-8edc-49a7-90d9-e9e0db5e36fb',N'Activa','2026-12-23T14:31:55.067'),
('8649179d-f78c-4e34-bb02-6e0dcf3d5e73','c950d0e1-30dc-4f32-9407-b43a025c27be','c0070001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('889e977e-bd18-49cd-8a57-6e2bdbc59882','4da49369-fc25-4462-9160-585cf0fdf471','c0070001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('b5e32ebc-74fe-4952-922e-6e2f5b99d3e3','bb49a37e-afc4-3a56-77cc-96370950c9a2','b0020001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('aa337bcd-100b-4bdc-86bb-6e38c2952775','52f8e7c5-3242-43cf-ba10-ac3c2ab33f33','c0010001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('1237a10a-eae3-4744-ba76-6e5939f96f65','2d780848-6cf2-41a3-adf6-389d65c3fb9a','c0010001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('5c43b970-9322-41bb-9dc2-6e62c52c978b','96ad81a0-22b8-4012-8352-34c8e1f73f0a','d49a1f85-721d-479a-824a-791621b666be',N'Activa','2026-12-23T14:31:55.067'),
('9ab26a33-5cb9-497c-8e80-6e69245ba7fd','246eafe2-239f-460f-a079-9b600e55b96f','f2f4f83e-e8df-40db-a6f1-f45c775f3641',N'Activa','2026-12-23T14:31:55.067'),
('855df818-362c-4e35-9628-6e7577f05462','6bd30820-7f2c-7ad5-12c1-612676b9d7b8','ec611e93-b251-4777-8a4a-7f8dba649e21',N'Activa','2026-12-23T14:31:55.067'),
('29502dd7-b8d7-42b1-a89c-6ea61404ae2c','cc030b92-9c8b-4e29-93fc-bc495b06447e','c0030001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('4372637c-9588-4cb2-bb87-6eb055b5a405','779cfc42-52a6-4d82-a7c9-195bd0ab5bee','07c0ac10-5fa8-40e9-ab54-ff30892836b2',N'Activa','2026-12-23T14:31:55.067'),
('4eb15384-f7b6-49d3-9a29-6ec86bbbb541','8a06e765-4fce-400a-9aa2-dbef18dd8847','ca72516a-3035-4272-8452-5c0704712b0d',N'Activa','2026-12-23T14:31:55.067'),
('3420b7ae-30d3-4bf6-bb7a-6edaa744b2bd','f32b447b-e34e-0b56-fccc-e70e86ae614c','b0020001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('5d505791-8f7b-4478-ac6b-6ef3994eabf2','e6f1671b-9d3e-43e7-b925-943ceff8bf02','24dfceb4-516d-4929-b263-0c1b62a9275b',N'Activa','2026-12-23T14:31:55.067'),
('b97b824c-a843-4807-b370-6ef40d8659e2','7b5711cd-4ed5-4c6f-b328-ed0b29c22b41','c0070001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('42162269-af24-465d-b8f2-6f29dc639628','526e22ba-ac7c-402a-af04-0cde97f3e6c3','c0050001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('a9f1dd82-0464-4497-9041-6f514b0cf464','51d2bb5b-ed91-e4f9-3e03-9a387c8481db','11c6d13f-c619-4df0-97c7-a27532223fb7',N'Activa','2026-12-23T14:31:55.067'),
('4cfa391d-0b9a-4035-90eb-6f57e8a1f3e5','a88a52ac-59f5-4021-8f15-ab77e46d7a1c','5c0eef9c-f526-4fcb-a3cc-3c035506ed80',N'Activa','2026-12-23T14:31:55.067'),
('ea2d3f2b-ca8e-4ed3-8310-6f688f28d2c7','8a06e765-4fce-400a-9aa2-dbef18dd8847','c0070001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('7947dcb9-7499-4172-8a05-6f6d1d9ee6d5','cfaa697f-a1cc-e739-5ff3-d0b1adbfff3a','cddd8381-1d33-4f29-a9cc-cea3b0891478',N'Activa','2026-12-23T14:31:55.067'),
('c0738121-a84c-4d63-be7c-6f803e876c4e','847d0c20-7f80-44ba-9328-3ad2578447ed','e3f1c60d-ce66-4b3b-acd5-ada29f18f9be',N'Activa','2026-12-23T14:31:55.067'),
('89490bc6-2c9a-4df1-9c25-6fbb9394f143','5626d32c-dfce-429f-b922-176d0f7ed253','c0070001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('16856994-84c8-4e04-814a-6fbe2ec8cd07','3720420e-ed5f-4ae1-bcf8-6408da6039dd','1f8b0c18-c99c-4ba3-8cb3-7f7ec30da2e0',N'Activa','2026-12-23T14:31:55.067'),
('4e403c08-6103-402d-ac8f-6fdc90ac2530','847d0c20-7f80-44ba-9328-3ad2578447ed','cc7d66c5-57cf-467e-9ea8-a2f584b13a4c',N'Activa','2026-12-23T14:31:55.067'),
('ecd321f8-f94f-4f56-904b-70246380788b','f7ed8694-ab64-42d0-b881-ff33d9b0ac36','c0050001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('672279ad-9ee0-41f7-9f7f-70258fd2d107','c940757a-80f7-4bf1-ad01-3f3e292c176e','c0070001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('93e7ed34-5615-4ed5-8940-7029a6dc9226','b9c8f408-ef98-74fa-cdd8-b8b173be2af5','1989f07c-aef2-4eda-b98a-7562984acb46',N'Activa','2026-12-23T14:31:55.067'),
('6088af53-81ed-438f-bfff-7046ac7a12af','6bd30820-7f2c-7ad5-12c1-612676b9d7b8','b0020001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('98e5a420-6435-4403-99f5-704ddd0de7d1','7b5711cd-4ed5-4c6f-b328-ed0b29c22b41','3e6d49fe-0082-43ca-b61a-663a984378b4',N'Activa','2026-12-23T14:31:55.067'),
('d0e4de32-c88e-420d-98a6-706c33755176','d10b2664-bcd4-4b6e-b7fc-5b90a46f802b','c0030001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('d6f182e9-817b-4dea-909f-707177420ffb','6fba10b1-3bc8-480a-9a3e-d78c3927e1b3','f8fec645-a22b-4e54-98e7-cb713d0e194c',N'Activa','2026-12-23T14:31:55.067'),
('60c161c8-57dc-4d50-bfe6-70787067f17c','91ffb70e-9cad-435c-9878-5a1c35bf239b','24dfceb4-516d-4929-b263-0c1b62a9275b',N'Activa','2026-12-23T14:31:55.067'),
('2a7a1e54-2051-4c54-ab0e-708353cbfe1c','51d2bb5b-ed91-e4f9-3e03-9a387c8481db','b0020001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('41f9928c-6767-41f5-a55e-70bb21c11357','0cd7e5c4-2ebe-4025-9406-5c943c66817f','c0050001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('2790448e-18de-41e5-9422-70bcb36b1b38','41d2a329-2e96-4a9b-857a-0eef24fb9858','c0010001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('b882bb7c-2430-4321-9323-70ce3f9ee978','d7a297f3-4359-4431-a13b-2fedce35768a','c0020001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('c5af01d4-16ec-40c0-a97e-70d604300125','2e836eb2-04c4-f662-5b3e-d1e8ba5b6791','cddd8381-1d33-4f29-a9cc-cea3b0891478',N'Activa','2026-12-23T14:31:55.067'),
('58dfb07e-de0a-4370-8fc4-70e2c3c72bc7','74b39207-e54a-4645-a7db-f2f05b43155f','1f8b0c18-c99c-4ba3-8cb3-7f7ec30da2e0',N'Activa','2026-12-23T14:31:55.067'),
('edf5e682-ac7c-476c-80f5-70effe9e2ca4','6b103a01-8a9d-e27a-e729-cd71157c2a97','b0020001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('c2a07e70-8af0-4853-a644-7115893fcfb7','7926db74-3b17-4521-a553-3590e5488988','c0030001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('b99cdf89-404b-4b78-a207-711f7cb7c490','9ba9a5fb-c3b8-b2f1-1e78-ce7857bec81c','b0020001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('75aa661d-c36c-4b89-b800-712b3342558d','33628ca9-9227-4acb-a362-e3fa644f0b03','c0020001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('adb88178-25e3-4841-9ab4-715563090ec6','41d2a329-2e96-4a9b-857a-0eef24fb9858','20418072-c776-4d01-b316-7460b6b42ee8',N'Activa','2026-12-23T14:31:55.067'),
('d249b4bf-726c-4a73-b5af-716232f9fd3e','60503d79-7b3d-4aa9-94a3-70cdad67c945','c0030001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('32fb645e-d960-4c6c-ac32-717060e63576','4049963b-e25e-419b-9dd9-ac0f532f64c4','6565fc71-03ed-4bbc-b741-0d483368e6d1',N'Activa','2026-12-23T14:31:55.067'),
('12404e40-5a31-484e-90f9-717ddfd8313e','f7ed8694-ab64-42d0-b881-ff33d9b0ac36','21b2d80d-98ca-4ea3-8d86-b36272a12f95',N'Activa','2026-12-23T14:31:55.067'),
('d3491899-f300-4b68-9165-718235366e6a','2f301a64-a908-40dc-a7c2-da9c0463262e','6630953c-02b5-44f1-beba-58df59279970',N'Activa','2026-12-23T14:31:55.067'),
('2dd4d4a4-0421-45fb-9aaa-7193f60015c6','a85a8f6f-6b38-9728-0499-34af212a08cf','1989f07c-aef2-4eda-b98a-7562984acb46',N'Activa','2026-12-23T14:31:55.067'),
('a0035696-4ea8-4404-b427-720a35dd656d','4911ca6e-cf97-4970-9117-9d9ce5a06866','c0060001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('f95e6d34-1b58-4dd1-a2d2-721f2b8e63b1','252109c1-9e48-457f-bcea-92360ad760b8','aa3bbf8b-17f4-45db-90d4-97c93cdbda57',N'Activa','2026-12-23T14:31:55.067'),
('1990e6f3-5a07-4813-9c43-7264098291d8','c3f83ac4-3d04-46de-bc5d-fa8d8b7208b6','c0030001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('2db83db7-36b0-4b83-9e69-7265887b716f','5108acae-5385-4c26-af35-0c518c515074','7efd5919-8184-4103-89b1-f339f585809e',N'Activa','2026-12-23T14:31:55.067'),
('4424ed36-0750-4ad8-b317-7275484a153e','4049963b-e25e-419b-9dd9-ac0f532f64c4','f8fec645-a22b-4e54-98e7-cb713d0e194c',N'Activa','2026-12-23T14:31:55.067'),
('ba39c6b8-22af-417a-bb00-7289083773df','79e10497-d66d-445e-8528-67ab8b3f78f8','c0010001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('3852da81-64ef-43d3-abb1-72c46836d692','51d2bb5b-ed91-e4f9-3e03-9a387c8481db','b0020001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('98e1411b-8ef0-426e-9b77-72dfdcdb06d2','17b5401d-f890-4dae-92b6-d46ca38a4acf','ed8ac79e-9474-4b82-a478-2eb095b06b13',N'Activa','2026-12-23T14:31:55.067'),
('686ceefc-302d-413b-9e4a-730ba023dcb4','5b1af946-a3e4-49e6-8c9b-b8acabdd093b','c0050001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('d19df54d-d5db-4b79-8064-7328375474d2','c58347d2-3e81-4ba8-b0ae-c2061e938663','4ccb4255-dcdf-448e-9985-10b1fa8b1a53',N'Activa','2026-12-23T14:31:55.067'),
('98513a9f-e6b4-4fb1-883f-733c41e19c46','1240f2ec-b0a2-43d8-ac7c-132b0d98ec54','2d4d339b-dd50-4e76-8d4c-b3f1154a506a',N'Activa','2026-12-23T14:31:55.067'),
('84a08cdb-218c-45e7-b352-734c96e3d6c1','79e10497-d66d-445e-8528-67ab8b3f78f8','6630953c-02b5-44f1-beba-58df59279970',N'Activa','2026-12-23T14:31:55.067'),
('4de6cbe5-ed97-4022-96d3-735724a51e3a','1cdb9514-7f11-41e7-a106-bb79d92c6d1e','c0020001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('113ee947-5c0c-47d1-959c-7359b1dd9d67','aa3e2733-664b-4114-be12-879dd786f0cd','d7919b78-5505-446d-b710-7418b3c71122',N'Activa','2026-12-23T14:31:55.067'),
('e4830b24-ca9b-425e-bb06-736e21961724','779cfc42-52a6-4d82-a7c9-195bd0ab5bee','c0020001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('614fe471-cccd-439e-89c0-7372ebf9b113','ca6f1672-e348-cbbf-36cc-40dbf6a55051','b0020001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('0ca141b8-b282-4cf1-bc77-73836ce7b91e','8ca69f6c-45b9-42a5-a629-e674089a02d2','c0050001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('73b7b480-4499-4a5b-9bc4-73945a73323d','0cd7e5c4-2ebe-4025-9406-5c943c66817f','90bf7d17-4abe-4250-8aae-6a4cfbe04288',N'Activa','2026-12-23T14:31:55.067'),
('821b1181-ce87-475c-9ecf-739e82533b54','42f9e2e2-b145-4be5-b5bd-d61d4f0f399c','2d4d339b-dd50-4e76-8d4c-b3f1154a506a',N'Activa','2026-12-23T14:31:55.067'),
('652b1e78-352a-4c67-964c-73a14062ee4d','78da8455-79d6-4f7b-8d45-c0e0947e0fea','da3d46b8-cb99-46b4-bdc9-51ad616467c6',N'Activa','2026-12-23T14:31:55.067'),
('30874b38-1c64-4d3a-a2ee-73a58ffbb367','30335619-eb45-4e4d-8406-cb7506811ce0','c0060001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('78688d13-9d18-4fdf-a138-73acf944b06d','52341011-2a40-c95e-de6a-13b36a955f9c','b0020001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('7fab6b10-d528-4037-b679-73bd93a7e9cf','220deab1-ebd8-4024-9921-2658c894201f','1a55ff35-85e6-4ba1-b17c-90bdd8c1453d',N'Activa','2026-12-23T14:31:55.067'),
('5f4afe46-04c1-4f28-9ab7-73c2ccf752da','7926db74-3b17-4521-a553-3590e5488988','741fc130-b89a-4b60-96a0-05953ff7cf83',N'Activa','2026-12-23T14:31:55.067'),
('7e44822a-53f8-424b-b865-73ccc1c8c869','ca6f1672-e348-cbbf-36cc-40dbf6a55051','b0020001-0000-0000-0000-000000000010',N'Activa','2026-12-23T14:31:55.067'),
('876020c9-9428-4a9c-9ecb-73e664eba350','4ee4e233-f823-4da6-baf8-be04fab4e044','88bc2a18-6331-4545-adc5-5083fb7b86ec',N'Activa','2026-12-23T14:31:55.067'),
('2d4aead4-fafd-420e-a310-73e75ce85bbc','0baea420-f0c0-aae1-7b49-132e8be7cb25','819c09ad-402a-43b6-8175-879c0049ba19',N'Activa','2026-12-23T14:31:55.067'),
('f2ab3168-3f26-4a3d-bda3-73f62c4b28ee','60e51452-d234-47de-a202-5ca2d19556c4','c0060001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('adb2b0ad-b222-4ef2-b45d-73fdc5bff6ae','8f5ca336-4c88-418f-8622-098b34a1c353','83e76f4c-77e5-4b5d-be50-a4bfbd7fff33',N'Activa','2026-12-23T14:31:55.067'),
('67a79c99-0844-498f-b6b2-73fe81764554','d73bc08c-06db-4ce0-b374-e676fad402b0','c0020001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('2c474004-728b-4498-9fff-74049c035c6b','f9e5c16b-bf0c-4381-a7a9-f6ed61cb031f','c0060001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('3eb88e9e-d412-4ab8-b003-74260b95041a','44c1e2ca-5dab-43e9-913e-b41a867c1337','c3eb502f-cecf-40fb-b988-c0282b872d7e',N'Activa','2026-12-23T14:31:55.067'),
('f71e5081-8bde-465c-a8e7-744f247bd286','a8d88bdb-8ca5-4ae8-a870-52b24ada1158','c0020001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('3c798302-bf1d-409c-a08d-7468f001fa95','95ae7f78-1090-490d-bd20-31f38427d8f1','226be970-e50f-4c50-b257-359d92b49767',N'Activa','2026-12-23T14:31:55.067'),
('8b3b4db4-a692-4c57-a4ba-7476ae1656c6','8f5ca336-4c88-418f-8622-098b34a1c353','c0060001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('aafab106-95b6-4fad-b054-748bb291283f','33628ca9-9227-4acb-a362-e3fa644f0b03','5321cc86-ede0-495a-a489-322ca2d71af5',N'Activa','2026-12-23T14:31:55.067'),
('20515c95-3e29-4493-bc59-748c8a33f146','4a574336-3d5b-a24d-97e4-482a0a66bb7d','819c09ad-402a-43b6-8175-879c0049ba19',N'Activa','2026-12-23T14:31:55.067'),
('7ccfb193-297c-47ec-9134-74979328ce66','95ae7f78-1090-490d-bd20-31f38427d8f1','07c0ac10-5fa8-40e9-ab54-ff30892836b2',N'Activa','2026-12-23T14:31:55.067'),
('9cd6f750-af27-4ee0-9266-74b1626c59a9','1fd06cf4-1dfa-430c-b8bf-2201519277cb','20343bcb-78f9-4151-923d-56049f795e32',N'Activa','2026-12-23T14:31:55.067'),
('38a800f6-bdec-4ef2-89c9-74baa8f1647b','adcd8088-ff8c-44a3-8858-ab4bd702d222','c0070001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('e592c0f8-3015-4345-a80a-74ccf39bec0f','8a06e765-4fce-400a-9aa2-dbef18dd8847','4ccb4255-dcdf-448e-9985-10b1fa8b1a53',N'Activa','2026-12-23T14:31:55.067'),
('caa8b783-a051-4643-b605-74ed1c1cec35','d73bc08c-06db-4ce0-b374-e676fad402b0','c0020001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('099ec050-01cc-4c65-9fa2-75065d32e0ae','0913bd68-707d-4a4f-9f4a-6b2544d57259','c0020001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('6ed2fe83-a9d3-4556-bbc2-750ad7251a16','adcd8088-ff8c-44a3-8858-ab4bd702d222','4dae1257-b9e6-4b87-ac22-bbf2efae0aa6',N'Activa','2026-12-23T14:31:55.067'),
('a72f81b9-64fb-49b9-b974-751b8de2be78','6bd30820-7f2c-7ad5-12c1-612676b9d7b8','869cf256-e07a-48a0-b9f5-81c20a71d968',N'Activa','2026-12-23T14:31:55.067'),
('3094b777-56dc-47c7-aff8-752555904daf','c66a0377-8499-41b0-9957-8fe7a43a18b6','241bf23c-c6f0-4eaa-8f26-04f323b93c47',N'Activa','2026-12-23T14:31:55.067'),
('e7afe5d9-0724-48a9-97b1-759d45946acf','59a94d45-4a94-4e5a-b905-52265341789b','15e92930-bebc-4a64-aad3-0c93a962f64f',N'Activa','2026-12-23T14:31:55.067'),
('a3e76409-1ed8-43ca-9707-75b4d2bb06d6','7926db74-3b17-4521-a553-3590e5488988','5bc41480-0156-407e-8e19-8c51128f58d6',N'Activa','2026-12-23T14:31:55.067'),
('be445499-619a-445f-81fe-75e8b5a0ccba','252109c1-9e48-457f-bcea-92360ad760b8','74007985-7ffe-4d00-99a0-999d3129f69d',N'Activa','2026-12-23T14:31:55.067'),
('90a5a17d-e860-43ff-816f-75e96c65c1de','4a574336-3d5b-a24d-97e4-482a0a66bb7d','b0020001-0000-0000-0000-000000000011',N'Activa','2026-12-23T14:31:55.067'),
('d0f12b14-bc07-4c2c-80dc-7602851061a3','4911ca6e-cf97-4970-9117-9d9ce5a06866','68c832ad-5d21-44a3-9fe2-d736327cc76e',N'Activa','2026-12-23T14:31:55.067'),
('481940b4-f19c-4f8a-a061-7616e92cbd74','21b6bbc7-a99c-4671-8da3-992ba17a2b5d','c0010001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('dc2cae43-6c3a-4d59-b051-762f286897b0','9ba9a5fb-c3b8-b2f1-1e78-ce7857bec81c','b0020001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('4f61249d-6e78-49d5-a98c-7630cc0d586f','4ee4e233-f823-4da6-baf8-be04fab4e044','9e1e690f-bf76-43f1-ab07-44e3aac48aa9',N'Activa','2026-12-23T14:31:55.067'),
('60464b12-bf7c-4b91-b36b-766b425b03b3','9d3249fb-e5ab-46c0-867c-370b0ec2e067','c0060001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('6cdf443e-0c7f-48bd-abc5-767107d03976','9d3249fb-e5ab-46c0-867c-370b0ec2e067','d2214227-a5b1-4bc6-8547-2c4c07f282bf',N'Activa','2026-12-23T14:31:55.067'),
('7dc767c6-7be7-4d00-bba9-767d87c2fe60','4f51d84e-cea7-49a3-8738-7acc694f5811','c0010001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('fb2cf225-55fd-4b2d-83eb-768493bf2bfa','ebc402ac-10a6-4989-9f39-abad2be683c5','5e2a88c7-d4a1-495f-a3d2-482223350b2e',N'Activa','2026-12-23T14:31:55.067'),
('821d2e3d-1170-45f0-b655-7698b184115f','c58347d2-3e81-4ba8-b0ae-c2061e938663','cfd0ed0b-3753-4ce6-bb08-66d558019165',N'Activa','2026-12-23T14:31:55.067'),
('5dbb61a8-d5b8-4c47-b0f6-769beff644b1','4b6641c5-8aff-0667-f4e3-fabb17f172d9','b0020001-0000-0000-0000-000000000008',N'Activa','2026-12-23T14:31:55.067'),
('2f9287ac-3f6f-4f1b-8fd1-76bd28bb5129','60503d79-7b3d-4aa9-94a3-70cdad67c945','c0030001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('8b85bc70-8981-4c54-b728-76c235fa338f','b77f87d6-9002-4d09-81e6-047ec8b659fc','c0070001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('5e57e9dc-0dae-440e-938b-76c6d1c2451e','e13e1e19-1b1b-40ae-a659-e89301793f97','4ccb4255-dcdf-448e-9985-10b1fa8b1a53',N'Activa','2026-12-23T14:31:55.067'),
('eb0ffbd3-a503-452c-ac43-76ca8bc03c4b','d897f1b8-a9ef-487a-8a3a-0f5316e203a9','5bc41480-0156-407e-8e19-8c51128f58d6',N'Activa','2026-12-23T14:31:55.067'),
('47be4e4a-895d-4a16-9aa1-76d2a02182ba','21b6bbc7-a99c-4671-8da3-992ba17a2b5d','f2f4f83e-e8df-40db-a6f1-f45c775f3641',N'Activa','2026-12-23T14:31:55.067'),
('e35e38ce-e423-41ea-be49-76e6cd4bb1eb','490debb7-7ec5-d909-7c50-93ec9be61319','6bc49248-b494-4ac5-bcad-6d74418343d5',N'Activa','2026-12-23T14:31:55.067'),
('c1442e2f-bef4-4fa3-b78b-76fe1901dd60','0daebe7f-43ee-444b-8465-c78414dadf07','c0050001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('40b397ba-1b2c-4141-b126-7724820762af','4da49369-fc25-4462-9160-585cf0fdf471','c0070001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('245e57d9-fe5c-4078-9bf4-7724db15dfd2','f7ed8694-ab64-42d0-b881-ff33d9b0ac36','379f69cd-2430-466d-b239-b170dd160c40',N'Activa','2026-12-23T14:31:55.067'),
('545e6442-82df-4cab-9a9e-7727f8066628','1fd06cf4-1dfa-430c-b8bf-2201519277cb','c0050001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('46d47a9e-0e3f-4d7c-87d5-773785d6686e','f24b9308-0733-e649-2cad-803487706874','eee1ed4d-43d6-4df8-af52-138e5ca46957',N'Activa','2026-12-23T14:31:55.067'),
('10ed3bb9-61a1-4422-a0d0-773a009b289e','b9c8f408-ef98-74fa-cdd8-b8b173be2af5','b0020001-0000-0000-0000-000000000010',N'Activa','2026-12-23T14:31:55.067'),
('5f38bd20-7847-4e29-9812-7747245c5da0','60e51452-d234-47de-a202-5ca2d19556c4','c0060001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('13c37081-6c0b-4a07-a48e-774bf04b5ca8','d10b2664-bcd4-4b6e-b7fc-5b90a46f802b','c0030001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('59358bf0-3b58-4b98-b096-7750a1784f1e','0daebe7f-43ee-444b-8465-c78414dadf07','c0050001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('80a487ec-a3ad-4ed8-b607-77590c307df6','bf939368-3eef-4041-88dd-a88a84f83591','83e76f4c-77e5-4b5d-be50-a4bfbd7fff33',N'Activa','2026-12-23T14:31:55.067'),
('94844d39-96f1-46d4-8cf9-776c7afcbd5f','51040a8b-c8cf-f38c-4c50-d458b3084edc','b0020001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('cf2197e3-b06e-4a62-b963-77d998c4f9ed','1d2311a0-4aa2-4329-8620-a6a523c95031','c0010001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('c1692052-f3d4-40bf-9f54-78090e6058d8','d73bc08c-06db-4ce0-b374-e676fad402b0','82df2b81-ce19-4760-b205-cf8abc114efe',N'Activa','2026-12-23T14:31:55.067'),
('d782a0bd-ed53-4cd9-8503-78109da4bab9','44c1e2ca-5dab-43e9-913e-b41a867c1337','c0050001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('a6503bf7-d596-4bf2-af10-7822a6ea891e','05de2cba-6697-4254-9f10-267a1268b590','7149eb5b-d162-47d8-9ae1-c2ab22b26f48',N'Activa','2026-12-23T14:31:55.067'),
('3bb1ff2a-7ad9-4cf5-bbec-782c36d9348b','7b5711cd-4ed5-4c6f-b328-ed0b29c22b41','ca72516a-3035-4272-8452-5c0704712b0d',N'Activa','2026-12-23T14:31:55.067'),
('ac69a119-8e04-4c61-aeed-785c1f210d6d','79e10497-d66d-445e-8528-67ab8b3f78f8','9e1e690f-bf76-43f1-ab07-44e3aac48aa9',N'Activa','2026-12-23T14:31:55.067'),
('11e94dee-22ba-4d3b-a977-785ef9601871','371f1267-41bd-4667-8f52-7589b6f3c8f5','c0060001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000')
;
INSERT INTO [aca].[Matriculas] ([Id],[EstudianteId],[SeccionId],[Estado],[FechaMatriculaUtc]) VALUES
('e2c0925b-6c62-4a3c-b948-7896e17a9853','5960d6df-7dfa-4da7-8689-37504d62d1e2','4b9d2b71-cd75-4ce7-a528-e71be086e761',N'Activa','2026-12-23T14:31:55.067'),
('3af11149-daff-43cd-b21b-78b6a10f4b76','1240f2ec-b0a2-43d8-ac7c-132b0d98ec54','1f8b0c18-c99c-4ba3-8cb3-7f7ec30da2e0',N'Activa','2026-12-23T14:31:55.067'),
('c7fc31f7-ef00-4704-93af-78bb6ed7eccc','51040a8b-c8cf-f38c-4c50-d458b3084edc','e5a0a915-443c-423a-8a54-2d0c16efaacc',N'Activa','2026-12-23T14:31:55.067'),
('371ff9b1-0961-4c28-9288-78c10734f980','91ffb70e-9cad-435c-9878-5a1c35bf239b','c0070001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('7ecabaf1-1f59-44dc-af59-78debc1bbae0','f008dc4b-33dc-4be8-b8bb-35b630b09f4c','1f8b0c18-c99c-4ba3-8cb3-7f7ec30da2e0',N'Activa','2026-12-23T14:31:55.067'),
('1d936b41-6561-479e-a73b-78e2404d587e','0913bd68-707d-4a4f-9f4a-6b2544d57259','c0020001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('d99c8c4f-84ad-4661-ab88-78ebf90282ef','51d2bb5b-ed91-e4f9-3e03-9a387c8481db','b0020001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('fa8f8bd1-7dc0-4633-a39a-78f21b0bf881','5b1af946-a3e4-49e6-8c9b-b8acabdd093b','cc7d66c5-57cf-467e-9ea8-a2f584b13a4c',N'Activa','2026-12-23T14:31:55.067'),
('59355d1a-e7a3-4c6d-9f4b-790ad8026746','f24b9308-0733-e649-2cad-803487706874','dbe34262-771a-4807-a417-0657eb66fd6b',N'Activa','2026-12-23T14:31:55.067'),
('50dbddaf-af07-4a2a-b0bd-79302083206b','8f5ca336-4c88-418f-8622-098b34a1c353','1097e28c-4729-4809-ac8f-a231910e6426',N'Activa','2026-12-23T14:31:55.067'),
('91c24bac-524a-4d15-a19d-793b9122960c','61abf283-884b-43de-b64c-6c3d8577828a','947c6dc3-658d-4411-a9a1-ac56e57457ac',N'Activa','2026-12-23T14:31:55.067'),
('60978fce-9688-46a8-af60-793e13617f62','c179322d-6ffd-465d-8fb3-3a49d7da0022','3a2da7be-802e-4514-bb1f-bcc4b95b03f3',N'Activa','2026-12-23T14:31:55.067'),
('997a9a68-01b1-4f74-bcb4-794312ec1ee4','1d2311a0-4aa2-4329-8620-a6a523c95031','7efd5919-8184-4103-89b1-f339f585809e',N'Activa','2026-12-23T14:31:55.067'),
('c061e972-6646-4a85-a067-794313ed8d19','efb5229e-a95b-4a5d-b35d-27400d805862','f09983ca-abdd-496f-8b8a-973eabcb9a6e',N'Activa','2026-12-23T14:31:55.067'),
('b2db6b77-a14b-44d0-b261-7955d31b0291','252109c1-9e48-457f-bcea-92360ad760b8','f09983ca-abdd-496f-8b8a-973eabcb9a6e',N'Activa','2026-12-23T14:31:55.067'),
('f5ce7162-5038-4fa0-9725-795a56cda97a','7b5711cd-4ed5-4c6f-b328-ed0b29c22b41','2616b206-787a-4a53-9a13-85001582c72e',N'Activa','2026-12-23T14:31:55.067'),
('d00c9bb4-26b2-4cbc-9f8d-79913d975a46','490debb7-7ec5-d909-7c50-93ec9be61319','b0020001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('9b6fb5e7-72b0-4e4e-98ca-799d8ac30751','7b5711cd-4ed5-4c6f-b328-ed0b29c22b41','7149eb5b-d162-47d8-9ae1-c2ab22b26f48',N'Activa','2026-12-23T14:31:55.067'),
('7207ea68-1fe6-4ace-96f9-79a2f2c38bcf','fe1a8dfb-1962-473e-8247-27434eb3ba23','c0030001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('100b68ec-fb59-4379-90e6-79a68aa12278','3720420e-ed5f-4ae1-bcf8-6408da6039dd','e3be6bff-a54c-4d8a-8496-ea02773dd551',N'Activa','2026-12-23T14:31:55.067'),
('2c743463-c989-4e32-9f81-79d38252e899','adcd8088-ff8c-44a3-8858-ab4bd702d222','3e6d49fe-0082-43ca-b61a-663a984378b4',N'Activa','2026-12-23T14:31:55.067'),
('4bd20b06-0af5-43bc-a074-79fbd7b89f93','5626d32c-dfce-429f-b922-176d0f7ed253','4dae1257-b9e6-4b87-ac22-bbf2efae0aa6',N'Activa','2026-12-23T14:31:55.067'),
('cc88f126-29c3-4f6e-8300-79fdeb0e09a6','847d0c20-7f80-44ba-9328-3ad2578447ed','da3d46b8-cb99-46b4-bdc9-51ad616467c6',N'Activa','2026-12-23T14:31:55.067'),
('ec6cc80d-b60e-44ff-bf1c-7a017fa3a03d','5626d32c-dfce-429f-b922-176d0f7ed253','ca72516a-3035-4272-8452-5c0704712b0d',N'Activa','2026-12-23T14:31:55.067'),
('fd70cee2-a723-4efa-b753-7a20be6adee0','c950d0e1-30dc-4f32-9407-b43a025c27be','7149eb5b-d162-47d8-9ae1-c2ab22b26f48',N'Activa','2026-12-23T14:31:55.067'),
('b04c2403-9898-455a-bcd3-7a34f3d531be','30335619-eb45-4e4d-8406-cb7506811ce0','68c832ad-5d21-44a3-9fe2-d736327cc76e',N'Activa','2026-12-23T14:31:55.067'),
('98de50ce-e7fb-4672-894f-7a375e7cb5a5','ebc402ac-10a6-4989-9f39-abad2be683c5','eee1ed4d-43d6-4df8-af52-138e5ca46957',N'Activa','2026-12-23T14:31:55.067'),
('f6a00217-fafa-4923-8758-7a4f02d4a117','8f5ca336-4c88-418f-8622-098b34a1c353','d7919b78-5505-446d-b710-7418b3c71122',N'Activa','2026-12-23T14:31:55.067'),
('f80652d8-c86d-4a51-925f-7a768f7df85f','e13e1e19-1b1b-40ae-a659-e89301793f97','ca72516a-3035-4272-8452-5c0704712b0d',N'Activa','2026-12-23T14:31:55.067'),
('46e87773-7f51-4fa1-b453-7a7ed03f6cdb','a8d88bdb-8ca5-4ae8-a870-52b24ada1158','dc169575-5827-4609-9916-87fe7e632ade',N'Activa','2026-12-23T14:31:55.067'),
('41089fe8-aecb-4fac-9737-7a8aca94822c','cc030b92-9c8b-4e29-93fc-bc495b06447e','c0030001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('b74917dd-634f-4adf-afa3-7acd06e085c0','30335619-eb45-4e4d-8406-cb7506811ce0','c0060001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('c10eb69e-8c9e-42ef-a208-7acf302ab0ce','1fd06cf4-1dfa-430c-b8bf-2201519277cb','90bf7d17-4abe-4250-8aae-6a4cfbe04288',N'Activa','2026-12-23T14:31:55.067'),
('30ddc1ae-9b4d-49f5-a532-7ad6bb745016','526e22ba-ac7c-402a-af04-0cde97f3e6c3','e3be6bff-a54c-4d8a-8496-ea02773dd551',N'Activa','2026-12-23T14:31:55.067'),
('561ee393-e97e-4c7a-ad5f-7adc6729a739','54b5e538-8ef1-43f2-bc0b-7084ef3461d7','5fb05b53-efbe-431c-b530-a2ef778d0840',N'Activa','2026-12-23T14:31:55.067'),
('5d70bc00-aa30-44c4-80d8-7af49fe85899','0daebe7f-43ee-444b-8465-c78414dadf07','c0050001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('860e2753-5d1d-426d-8ed8-7b0565ec0c0e','8f5ca336-4c88-418f-8622-098b34a1c353','88939ecd-7b36-4815-9a1d-f87d805c3236',N'Activa','2026-12-23T14:31:55.067'),
('96bd2cf9-2c2a-43a1-932b-7b082136d0a6','52f8e7c5-3242-43cf-ba10-ac3c2ab33f33','c0010001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('a6493f07-5cdc-43f8-8db4-7b1cc15e718d','78da8455-79d6-4f7b-8d45-c0e0947e0fea','379f69cd-2430-466d-b239-b170dd160c40',N'Activa','2026-12-23T14:31:55.067'),
('bd8871f7-915a-4fbc-9d4e-7b26a7f6e90b','9973337b-7e2a-4f1b-b6c6-4ba991c38f8f','5fb05b53-efbe-431c-b530-a2ef778d0840',N'Activa','2026-12-23T14:31:55.067'),
('c67c1a88-2fce-423f-9b0d-7b34e55a8348','05de2cba-6697-4254-9f10-267a1268b590','7063542d-09c9-4528-9321-d440971992f7',N'Activa','2026-12-23T14:31:55.067'),
('6b50dcc6-91fd-477f-b2f4-7b5e5d277dc0','d9ce63ee-ffa6-4408-8225-04cb009cd34e','c0030001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('57209ad3-b5bc-4261-8f02-7b61da798e3e','416e8e78-0115-3a92-5072-2cff6b421220','e5a0a915-443c-423a-8a54-2d0c16efaacc',N'Activa','2026-12-23T14:31:55.067'),
('45c0aa2e-30cb-49ce-b3f6-7b6fc244f956','b9c8f408-ef98-74fa-cdd8-b8b173be2af5','b0020001-0000-0000-0000-000000000009',N'Activa','2026-12-23T14:31:55.067'),
('a356fba8-3dc9-4227-b70b-7b78bb95cf0b','5626d32c-dfce-429f-b922-176d0f7ed253','c0070001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('7be9b006-ed33-4193-99c5-7bb67448d70c','cc030b92-9c8b-4e29-93fc-bc495b06447e','aa3bbf8b-17f4-45db-90d4-97c93cdbda57',N'Activa','2026-12-23T14:31:55.067'),
('0c130f19-2962-435c-8678-7bc2db724b7c','b2e7a95f-2f08-4e81-ab75-8eb1577676ae','a0e4fac5-32b9-4366-bbd9-fc0cd4ad3732',N'Activa','2026-12-23T14:31:55.067'),
('45728f92-8622-47a6-a617-7bd3ac55db9c','0baea420-f0c0-aae1-7b49-132e8be7cb25','b0020001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('949aae12-dc31-4fd4-8c78-7bdc07f0d9bb','1fd06cf4-1dfa-430c-b8bf-2201519277cb','c0050001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('ab5e20cf-466d-45ec-a98a-7be91b82796b','d73bc08c-06db-4ce0-b374-e676fad402b0','c0020001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('15e26edb-c8ab-4028-95cf-7bf17d31effa','416e8e78-0115-3a92-5072-2cff6b421220','b0020001-0000-0000-0000-000000000012',N'Activa','2026-12-23T14:31:55.067'),
('99fb7993-d4a9-4760-8938-7c2adc086927','1831e58c-19f7-45f1-9ca0-93b1f128295d','5d82dee9-7dcc-4376-a433-c7754bba9df8',N'Activa','2026-12-23T14:31:55.067'),
('37f1939d-3255-496f-9f04-7c329c8bb7e8','b9c8f408-ef98-74fa-cdd8-b8b173be2af5','b0020001-0000-0000-0000-000000000012',N'Activa','2026-12-23T14:31:55.067'),
('45949c51-d4a8-4796-a05f-7c37cfe1eb18','4a574336-3d5b-a24d-97e4-482a0a66bb7d','b0020001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('2f333db5-3ea8-429a-a230-7c46c906ba0c','2e836eb2-04c4-f662-5b3e-d1e8ba5b6791','b0020001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('8acc17dd-0f3c-40d6-9d33-7c647ce5deba','4911ca6e-cf97-4970-9117-9d9ce5a06866','c0060001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('49f81496-211c-4449-a879-7c7264013839','d7a297f3-4359-4431-a13b-2fedce35768a','c0020001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('eb37f205-6b4a-4db5-a46d-7c755b34c1c4','d73bc08c-06db-4ce0-b374-e676fad402b0','727e7150-4ade-4a25-870e-62af6ba50f52',N'Activa','2026-12-23T14:31:55.067'),
('1e5799b4-5c70-4ab8-ad8c-7c77cae8badf','4911ca6e-cf97-4970-9117-9d9ce5a06866','647f012f-3ead-441a-b308-4a319d8b1dc8',N'Activa','2026-12-23T14:31:55.067'),
('43821d49-589a-47aa-b093-7c7bc40dc45f','80342c16-ff45-4a9b-91f2-b0bbcf82afcf','c0010001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('e17dbddb-0be9-4916-a6dc-7c7fd4f12c61','d897f1b8-a9ef-487a-8a3a-0f5316e203a9','d49a1f85-721d-479a-824a-791621b666be',N'Activa','2026-12-23T14:31:55.067'),
('b0f78156-77a8-47e3-adcb-7c82dec9edc4','d3922825-5461-4360-952c-edb5e2aaea11','1b8c76c9-45d0-44e5-bc09-9d0946b1e18a',N'Activa','2026-12-23T14:31:55.067'),
('49cdbc56-7d9e-4c8e-beec-7c85e1f61a1f','aa3e2733-664b-4114-be12-879dd786f0cd','647f012f-3ead-441a-b308-4a319d8b1dc8',N'Activa','2026-12-23T14:31:55.067'),
('833f151d-91fe-43ef-992b-7c92e3ef02c0','b2e7a95f-2f08-4e81-ab75-8eb1577676ae','cfd0ed0b-3753-4ce6-bb08-66d558019165',N'Activa','2026-12-23T14:31:55.067'),
('c581037c-ae1d-4dcd-944c-7cbb1912454c','60503d79-7b3d-4aa9-94a3-70cdad67c945','a779321a-f271-430e-bb60-dfbefa94bd02',N'Activa','2026-12-23T14:31:55.067'),
('2e77ffcc-dfa4-4102-9b3c-7cbdd04fd14b','78da8455-79d6-4f7b-8d45-c0e0947e0fea','23044873-faff-4710-aa90-a36099ade0ff',N'Activa','2026-12-23T14:31:55.067'),
('348ec2e1-4b5e-4b2d-8118-7cc34f20ab74','75275d84-b8d7-dc53-e746-568e12d291d0','f09983ca-abdd-496f-8b8a-973eabcb9a6e',N'Activa','2026-12-23T14:31:55.067'),
('ee82fb82-5c83-4cd6-a99f-7cee32b489d6','b77f87d6-9002-4d09-81e6-047ec8b659fc','c0070001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('6d964d6b-e68f-4a44-b67f-7d1a828a5550','95ae7f78-1090-490d-bd20-31f38427d8f1','5b1b8234-ec00-49cf-88e7-b97e333b7506',N'Activa','2026-12-23T14:31:55.067'),
('d83ab508-87bb-4bcb-a4ae-7d215dd8dae6','54b5e538-8ef1-43f2-bc0b-7084ef3461d7','c0070001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('4fe59c6d-a4fa-4997-be5f-7d24ae468171','e6f1671b-9d3e-43e7-b925-943ceff8bf02','5fb05b53-efbe-431c-b530-a2ef778d0840',N'Activa','2026-12-23T14:31:55.067'),
('7671f70c-6a72-49c5-9ad2-7d2d1919495a','4049963b-e25e-419b-9dd9-ac0f532f64c4','c0060001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('d454b9fb-5f9d-42a8-ae66-7d4e301d954f','b73b4c2f-b91c-4aa5-8dbe-640c167c588f','c0060001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('f031aa64-fe91-4ee1-beed-7dad99eb1a99','30335619-eb45-4e4d-8406-cb7506811ce0','7d87dc0f-47b5-4308-a9de-e75fbfbd3844',N'Activa','2026-12-23T14:31:55.067'),
('c78aebac-960c-4ca2-aa27-7de5bbd97db2','9d3249fb-e5ab-46c0-867c-370b0ec2e067','83e76f4c-77e5-4b5d-be50-a4bfbd7fff33',N'Activa','2026-12-23T14:31:55.067'),
('5a154bc1-c8f9-4c6c-aaf1-7ded21cd863a','80342c16-ff45-4a9b-91f2-b0bbcf82afcf','f2f4f83e-e8df-40db-a6f1-f45c775f3641',N'Activa','2026-12-23T14:31:55.067'),
('494d3b3d-1466-4a54-96f9-7df7dd832286','52f8e7c5-3242-43cf-ba10-ac3c2ab33f33','f2f4f83e-e8df-40db-a6f1-f45c775f3641',N'Activa','2026-12-23T14:31:55.067'),
('fb3e0142-7ba3-48b2-8628-7e1f9778535a','f32b447b-e34e-0b56-fccc-e70e86ae614c','b0020001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('cf6754d8-5dbd-4d99-bc7c-7e31fbbe516b','1831e58c-19f7-45f1-9ca0-93b1f128295d','741fc130-b89a-4b60-96a0-05953ff7cf83',N'Activa','2026-12-23T14:31:55.067'),
('aecc3de0-762b-43fe-aa31-7e323171ce0a','d7a297f3-4359-4431-a13b-2fedce35768a','dc169575-5827-4609-9916-87fe7e632ade',N'Activa','2026-12-23T14:31:55.067'),
('1e0122fa-fff6-4b74-9aa3-7e451245b89c','8f5ca336-4c88-418f-8622-098b34a1c353','c0060001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('53768c0e-c15d-43f2-b6cd-7e4f7a7d417c','f32b447b-e34e-0b56-fccc-e70e86ae614c','b0020001-0000-0000-0000-000000000011',N'Activa','2026-12-23T14:31:55.067'),
('54a30446-8bb6-4fe7-bf54-7e6874a2547f','e2159c4f-f102-46ab-8b86-7b2be751fe22','c0020001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('8a41ed06-5379-441c-a7de-7e816e1393a5','acc0b633-c1a2-4b58-8f0b-1b1a5ec420c3','69841629-27b1-4106-96bf-ad0eab4e2833',N'Activa','2026-12-23T14:31:55.067'),
('71b1dbbb-e5d5-4cd4-bcc2-7e8428ccd5e7','17b5401d-f890-4dae-92b6-d46ca38a4acf','c0020001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('8225d76c-f7ad-44b2-9682-7ea34568e407','416e8e78-0115-3a92-5072-2cff6b421220','b0020001-0000-0000-0000-000000000011',N'Activa','2026-12-23T14:31:55.067'),
('e5233696-4dee-4ac5-b8af-7ea9f7a950f4','8f5ca336-4c88-418f-8622-098b34a1c353','6f34fe27-3a93-4693-b2ae-489b5633902b',N'Activa','2026-12-23T14:31:55.067'),
('897b8bc8-e520-4c2c-ae73-7edd67a69faa','0dc7865a-b3cb-4915-b952-edff4cae9e24','727e7150-4ade-4a25-870e-62af6ba50f52',N'Activa','2026-12-23T14:31:55.067'),
('1b5a9ad7-adf5-4b87-95a9-7f00a4e1010d','779cfc42-52a6-4d82-a7c9-195bd0ab5bee','c0020001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('d54899b0-5cb3-4861-aa15-7f065aede879','d897f1b8-a9ef-487a-8a3a-0f5316e203a9','c0030001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('3124212c-2638-4d04-ac75-7f527dce30bc','59a94d45-4a94-4e5a-b905-52265341789b','c0030001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('0e422049-179e-49c3-b96b-7fcc38c8e16a','5960d6df-7dfa-4da7-8689-37504d62d1e2','c275b606-b8f9-4484-8485-800f214fd1f6',N'Activa','2026-12-23T14:31:55.067'),
('2936f15a-37db-4bb1-b4eb-7fd5a9049ddc','246eafe2-239f-460f-a079-9b600e55b96f','c0010001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('32f2e516-267a-4212-acc6-7fd60209fc00','b73b4c2f-b91c-4aa5-8dbe-640c167c588f','7d87dc0f-47b5-4308-a9de-e75fbfbd3844',N'Activa','2026-12-23T14:31:55.067'),
('f6bc56bb-7925-4ae9-8f15-8002ccebd605','d7a297f3-4359-4431-a13b-2fedce35768a','07c0ac10-5fa8-40e9-ab54-ff30892836b2',N'Activa','2026-12-23T14:31:55.067'),
('41401e27-2b6c-4639-bc48-8016560b23e7','bb49a37e-afc4-3a56-77cc-96370950c9a2','98fd3450-5ffc-4079-9f5c-c935aa9bb6ea',N'Activa','2026-12-23T14:31:55.067'),
('a53dc52b-e493-4513-8ff1-80223dfcddc5','ebc402ac-10a6-4989-9f39-abad2be683c5','1029af25-c609-4403-ab01-1bdd6173a2f6',N'Activa','2026-12-23T14:31:55.067'),
('5f6eb35c-3b53-4ee6-8a83-802d94f99c5e','cfaa697f-a1cc-e739-5ff3-d0b1adbfff3a','869cf256-e07a-48a0-b9f5-81c20a71d968',N'Activa','2026-12-23T14:31:55.067'),
('b3d77c2d-6922-49a4-bd93-803584e38934','c179322d-6ffd-465d-8fb3-3a49d7da0022','23044873-faff-4710-aa90-a36099ade0ff',N'Activa','2026-12-23T14:31:55.067'),
('5c4b938c-ccea-4100-9237-806195af6328','a85a8f6f-6b38-9728-0499-34af212a08cf','869cf256-e07a-48a0-b9f5-81c20a71d968',N'Activa','2026-12-23T14:31:55.067'),
('4a757a04-5e67-4242-bef5-8081cb1b6966','cc030b92-9c8b-4e29-93fc-bc495b06447e','c0030001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('4c8cc669-35f3-4b36-b226-80a2089e70f5','3ffc4e6f-0485-4fa4-9aec-2acd9fddcfa9','4dae1257-b9e6-4b87-ac22-bbf2efae0aa6',N'Activa','2026-12-23T14:31:55.067'),
('1eec5a3d-8e75-47c6-ab36-80ca6e11007a','4049963b-e25e-419b-9dd9-ac0f532f64c4','d2214227-a5b1-4bc6-8547-2c4c07f282bf',N'Activa','2026-12-23T14:31:55.067'),
('2d0585da-6a0b-4acd-a8f2-812aa4d4ef8d','33628ca9-9227-4acb-a362-e3fa644f0b03','82df2b81-ce19-4760-b205-cf8abc114efe',N'Activa','2026-12-23T14:31:55.067'),
('47948289-8115-4a7c-87f5-8160a2dd1a28','21b6bbc7-a99c-4671-8da3-992ba17a2b5d','1029af25-c609-4403-ab01-1bdd6173a2f6',N'Activa','2026-12-23T14:31:55.067'),
('0fe74bb8-9e9d-4fec-91de-816eebfac19b','6b103a01-8a9d-e27a-e729-cd71157c2a97','11c6d13f-c619-4df0-97c7-a27532223fb7',N'Activa','2026-12-23T14:31:55.067'),
('401f06ee-35d1-49d1-a36c-81ac7341f2d5','2452516d-5d24-4d9d-8299-ed8b2ab6fe86','f2f4f83e-e8df-40db-a6f1-f45c775f3641',N'Activa','2026-12-23T14:31:55.067'),
('eb62c631-7cc5-4baf-b226-81b474e56a2f','d3199556-dad9-a1c6-9d5f-a5d693e35f20','b0020001-0000-0000-0000-000000000009',N'Activa','2026-12-23T14:31:55.067'),
('92c217dd-99e8-4c98-be17-82092e23257c','1240f2ec-b0a2-43d8-ac7c-132b0d98ec54','c3eb502f-cecf-40fb-b988-c0282b872d7e',N'Activa','2026-12-23T14:31:55.067'),
('2b4295f3-c4c3-4b78-9ff1-820f6328e929','4ee4e233-f823-4da6-baf8-be04fab4e044','1029af25-c609-4403-ab01-1bdd6173a2f6',N'Activa','2026-12-23T14:31:55.067'),
('9ebee466-d7fe-4001-88f9-82224e7fde41','6fba10b1-3bc8-480a-9a3e-d78c3927e1b3','c0060001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('e37834c2-5548-45e0-8800-8224bcc1089e','3720420e-ed5f-4ae1-bcf8-6408da6039dd','21b2d80d-98ca-4ea3-8d86-b36272a12f95',N'Activa','2026-12-23T14:31:55.067'),
('a45d4307-9f02-49ef-bd5d-8277f5eb5397','416e8e78-0115-3a92-5072-2cff6b421220','b0020001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('d80f17d0-6d55-42ad-8439-8295cff50d25','779cfc42-52a6-4d82-a7c9-195bd0ab5bee','a413e956-3d1a-4f79-9266-2fc4ab710082',N'Activa','2026-12-23T14:31:55.067'),
('9c4b0e7a-0c1b-458e-bd39-82a18ece9309','90680a89-6c06-4459-b22d-c241a15c292d','cc105f2f-7347-4f70-b941-6631e0fc92c8',N'Activa','2026-12-23T14:31:55.067'),
('1b270245-5801-4838-af4b-82c29a6d3f60','371f1267-41bd-4667-8f52-7589b6f3c8f5','c0060001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('2a26b4b6-a884-4cfc-8761-82ddbf4531b8','c3f83ac4-3d04-46de-bc5d-fa8d8b7208b6','c0030001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('a81838ea-4189-4559-a7b3-83172b8e786b','33628ca9-9227-4acb-a362-e3fa644f0b03','c0020001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('ce06efde-36c1-48ac-90f9-831a54f2a0b7','2d780848-6cf2-41a3-adf6-389d65c3fb9a','69841629-27b1-4106-96bf-ad0eab4e2833',N'Activa','2026-12-23T14:31:55.067'),
('10174f4d-be85-4094-bef1-837805b27a05','bf939368-3eef-4041-88dd-a88a84f83591','c0060001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('05adb565-1612-49d8-bc3e-8380d2985aaf','1cdb9514-7f11-41e7-a106-bb79d92c6d1e','c0020001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('a557f525-7f28-4598-bd54-83aa11bc61f1','4ee4e233-f823-4da6-baf8-be04fab4e044','c0010001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('9d42f7d2-efc6-4046-9e73-83c333e31678','c58347d2-3e81-4ba8-b0ae-c2061e938663','c0070001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('bcb4e0fb-123a-42f6-8f5f-83dcc7d67c12','a8d88bdb-8ca5-4ae8-a870-52b24ada1158','5b1b8234-ec00-49cf-88e7-b97e333b7506',N'Activa','2026-12-23T14:31:55.067'),
('bea2e5a3-b95d-48dc-97e2-83e0c26905d2','21b6bbc7-a99c-4671-8da3-992ba17a2b5d','7efd5919-8184-4103-89b1-f339f585809e',N'Activa','2026-12-23T14:31:55.067'),
('052207c0-64c9-4e26-92ff-83e9bcf0f503','f7ed8694-ab64-42d0-b881-ff33d9b0ac36','e3be6bff-a54c-4d8a-8496-ea02773dd551',N'Activa','2026-12-23T14:31:55.067'),
('df66824d-7180-4352-b751-841359628ec0','4f51d84e-cea7-49a3-8738-7acc694f5811','cc105f2f-7347-4f70-b941-6631e0fc92c8',N'Activa','2026-12-23T14:31:55.067'),
('6b9230d3-0001-4be8-b2ae-844243bc9369','cedacf6a-70a6-48b5-a327-061d3282659c','379f69cd-2430-466d-b239-b170dd160c40',N'Activa','2026-12-23T14:31:55.067'),
('b597281f-b641-4a74-a7c6-844d626de206','4da49369-fc25-4462-9160-585cf0fdf471','c0070001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('72c56388-fba8-4999-91e4-8450f3c7cd21','278b68bf-0f18-4110-b22d-7ad20f384957','947c6dc3-658d-4411-a9a1-ac56e57457ac',N'Activa','2026-12-23T14:31:55.067'),
('ca2eb351-d97c-41e2-91b7-84abfdbcfc6b','c3f83ac4-3d04-46de-bc5d-fa8d8b7208b6','15e92930-bebc-4a64-aad3-0c93a962f64f',N'Activa','2026-12-23T14:31:55.067'),
('ffc3d749-8548-4f85-a06d-84d7b4f41d5b','c940757a-80f7-4bf1-ad01-3f3e292c176e','2616b206-787a-4a53-9a13-85001582c72e',N'Activa','2026-12-23T14:31:55.067'),
('d58d5f19-e5c3-4513-99d8-84e0de9c0ace','f008dc4b-33dc-4be8-b8bb-35b630b09f4c','7f6301dc-8ef2-4b05-8f6e-e566ce26f1f9',N'Activa','2026-12-23T14:31:55.067'),
('039c2eab-ccea-488a-a9f4-84e7509b6454','44c1e2ca-5dab-43e9-913e-b41a867c1337','23044873-faff-4710-aa90-a36099ade0ff',N'Activa','2026-12-23T14:31:55.067'),
('f9e6fbf9-81d1-4d27-9c63-84f1d3543740','a43e08e6-42e1-457c-989d-eb3ade465e1e','c0050001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('965dfde4-428b-46f8-ba91-84f50bfa1e1b','c950d0e1-30dc-4f32-9407-b43a025c27be','c0070001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('0e4dbed1-2bde-4d7d-bb46-8506bf2cd435','a85a8f6f-6b38-9728-0499-34af212a08cf','b0020001-0000-0000-0000-000000000009',N'Activa','2026-12-23T14:31:55.067'),
('db7fb623-c57a-43a6-8ad3-851b99c5664f','d9ce63ee-ffa6-4408-8225-04cb009cd34e','11f0882c-ae9a-4b64-928b-698e03f6433a',N'Activa','2026-12-23T14:31:55.067'),
('29672667-9140-49d8-b459-852841383ca4','c940757a-80f7-4bf1-ad01-3f3e292c176e','4ccb4255-dcdf-448e-9985-10b1fa8b1a53',N'Activa','2026-12-23T14:31:55.067'),
('cc41ed8a-d20e-4f11-b307-853a6b33f179','d3922825-5461-4360-952c-edb5e2aaea11','1029af25-c609-4403-ab01-1bdd6173a2f6',N'Activa','2026-12-23T14:31:55.067'),
('fda51dfa-57c8-45b1-9b9a-853ff704e778','9d3249fb-e5ab-46c0-867c-370b0ec2e067','c0060001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('8a7aa0a5-a2f0-4436-a29d-85468097fc82','51040a8b-c8cf-f38c-4c50-d458b3084edc','819c09ad-402a-43b6-8175-879c0049ba19',N'Activa','2026-12-23T14:31:55.067'),
('c2ef1dc6-e477-4120-8aac-854d76594399','9ba9a5fb-c3b8-b2f1-1e78-ce7857bec81c','ec611e93-b251-4777-8a4a-7f8dba649e21',N'Activa','2026-12-23T14:31:55.067'),
('64b6883e-64a5-40b6-88bd-854ff85522d7','17b5401d-f890-4dae-92b6-d46ca38a4acf','2bc336ec-7170-46bc-b6f4-94a6c856e8b4',N'Activa','2026-12-23T14:31:55.067'),
('bcbbd16a-f7cf-4835-9736-855afaa7a54e','79e10497-d66d-445e-8528-67ab8b3f78f8','eee1ed4d-43d6-4df8-af52-138e5ca46957',N'Activa','2026-12-23T14:31:55.067'),
('1825fb3f-8534-4b09-aee1-856b6d6b554c','61abf283-884b-43de-b64c-6c3d8577828a','c0060001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('8a53f99b-9dcb-4d02-9336-856bf4b3ca1b','278b68bf-0f18-4110-b22d-7ad20f384957','d2214227-a5b1-4bc6-8547-2c4c07f282bf',N'Activa','2026-12-23T14:31:55.067'),
('052d2257-008a-4a81-aacb-857b06d5e152','2f301a64-a908-40dc-a7c2-da9c0463262e','c0010001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('62ba5369-4b8b-42d1-b21e-85807ced7965','1777ce92-7fda-1005-8a15-544fe948adac','97b82d1d-0f0c-4793-b771-7cb801ba66b4',N'Activa','2026-12-23T14:31:55.067'),
('940aa85c-83a4-456e-ad78-858edf7e089b','d3922825-5461-4360-952c-edb5e2aaea11','20418072-c776-4d01-b316-7460b6b42ee8',N'Activa','2026-12-23T14:31:55.067'),
('cc87d796-1c48-447c-b2c8-85910c7e401f','c3d13ca1-8931-4cfe-997a-5f908cc507a6','c0020001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('cad4df97-5f89-4f4e-bee2-85c9e641a22a','ce37ed95-3be9-4eec-92e9-a03933f8d4e0','5bc41480-0156-407e-8e19-8c51128f58d6',N'Activa','2026-12-23T14:31:55.067'),
('2d215def-094d-4c20-b972-862581288902','33628ca9-9227-4acb-a362-e3fa644f0b03','c0020001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('2eb2a8e3-3de1-4de8-999d-8641e21052d4','c940757a-80f7-4bf1-ad01-3f3e292c176e','a0e4fac5-32b9-4366-bbd9-fc0cd4ad3732',N'Activa','2026-12-23T14:31:55.067'),
('82a4cee9-3d94-42d8-9d25-8650caea77dd','1d2311a0-4aa2-4329-8620-a6a523c95031','c0010001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('ada883f3-b156-4c28-851f-865db9c129fe','f9e5c16b-bf0c-4381-a7a9-f6ed61cb031f','c0060001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('823b61ec-1f6c-4531-a46b-8662a2e8eed6','f24b9308-0733-e649-2cad-803487706874','7efd5919-8184-4103-89b1-f339f585809e',N'Activa','2026-12-23T14:31:55.067'),
('ed2c5ea3-21c2-46f0-b891-86661ee5fee0','5108acae-5385-4c26-af35-0c518c515074','1b8c76c9-45d0-44e5-bc09-9d0946b1e18a',N'Activa','2026-12-23T14:31:55.067'),
('2e010ac8-b06c-4b7a-848b-8666f7ce54c8','54b5e538-8ef1-43f2-bc0b-7084ef3461d7','7063542d-09c9-4528-9321-d440971992f7',N'Activa','2026-12-23T14:31:55.067'),
('80a4061d-b182-4fed-8223-8673a0ff8c06','60503d79-7b3d-4aa9-94a3-70cdad67c945','444aca47-67ca-4d06-a2ee-98764a86aa3a',N'Activa','2026-12-23T14:31:55.067'),
('050e14d7-4b15-4e97-89e6-8674820dd53c','b73b4c2f-b91c-4aa5-8dbe-640c167c588f','88939ecd-7b36-4815-9a1d-f87d805c3236',N'Activa','2026-12-23T14:31:55.067'),
('1df1a229-00ce-42f5-bbc2-8676cf5f4e6e','d46995f6-fcea-4b23-a251-9f6c7e2a6fcf','c0020001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('58de5084-e065-4207-affc-86c3007fb19a','6bd30820-7f2c-7ad5-12c1-612676b9d7b8','b0020001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('b60f3941-79df-43ec-af10-86e1db7c00a0','b9c8f408-ef98-74fa-cdd8-b8b173be2af5','819c09ad-402a-43b6-8175-879c0049ba19',N'Activa','2026-12-23T14:31:55.067'),
('e592f497-541e-4b6c-9f93-86f032466dc1','676d15ee-52e5-fa34-1e4c-22defa78de46','b0020001-0000-0000-0000-000000000010',N'Activa','2026-12-23T14:31:55.067'),
('f77c21ee-06f8-4310-8059-86f32529e833','c3f83ac4-3d04-46de-bc5d-fa8d8b7208b6','c0030001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('a9c0458e-b536-4cf5-baa3-8709274e1a4a','7926db74-3b17-4521-a553-3590e5488988','15e92930-bebc-4a64-aad3-0c93a962f64f',N'Activa','2026-12-23T14:31:55.067'),
('2d37d909-025a-407d-a46e-871229031aa6','c940757a-80f7-4bf1-ad01-3f3e292c176e','c0070001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('700c61b1-8436-4e67-b2ee-871715cf30f2','1240f2ec-b0a2-43d8-ac7c-132b0d98ec54','20343bcb-78f9-4151-923d-56049f795e32',N'Activa','2026-12-23T14:31:55.067'),
('2f7665f1-a458-4cfa-8919-8719fea23a87','779cfc42-52a6-4d82-a7c9-195bd0ab5bee','226be970-e50f-4c50-b257-359d92b49767',N'Activa','2026-12-23T14:31:55.067'),
('cf1e5394-ea48-4c23-b268-8723e6ea4358','2d780848-6cf2-41a3-adf6-389d65c3fb9a','9e1e690f-bf76-43f1-ab07-44e3aac48aa9',N'Activa','2026-12-23T14:31:55.067'),
('a6212d11-3201-4038-9881-875fe9a2f37b','d10b2664-bcd4-4b6e-b7fc-5b90a46f802b','5bc41480-0156-407e-8e19-8c51128f58d6',N'Activa','2026-12-23T14:31:55.067'),
('812d1d4a-c283-494b-a195-87727e77f851','e6f1671b-9d3e-43e7-b925-943ceff8bf02','ca72516a-3035-4272-8452-5c0704712b0d',N'Activa','2026-12-23T14:31:55.067'),
('32e5a2f8-bc14-47be-8c30-879dd4805568','cfaa697f-a1cc-e739-5ff3-d0b1adbfff3a','b0020001-0000-0000-0000-000000000007',N'Activa','2026-12-23T14:31:55.067'),
('50a98ea0-a033-4d04-bf36-87a07f880057','ce37ed95-3be9-4eec-92e9-a03933f8d4e0','aa3bbf8b-17f4-45db-90d4-97c93cdbda57',N'Activa','2026-12-23T14:31:55.067'),
('618e7ebf-337c-448d-a2fa-87b6f401f6b0','ebc402ac-10a6-4989-9f39-abad2be683c5','1b8c76c9-45d0-44e5-bc09-9d0946b1e18a',N'Activa','2026-12-23T14:31:55.067'),
('727afab7-ada8-4aee-8c5e-87ba74d11b70','847d0c20-7f80-44ba-9328-3ad2578447ed','c0050001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('e2f586bb-8422-4b07-9dac-87bf1b2501e7','f32b447b-e34e-0b56-fccc-e70e86ae614c','6bc49248-b494-4ac5-bcad-6d74418343d5',N'Activa','2026-12-23T14:31:55.067'),
('39cac4d6-7db6-491b-94b2-87e33d4dee58','b0eaf055-f890-4d0c-9cca-acbb6d70bfcf','7149eb5b-d162-47d8-9ae1-c2ab22b26f48',N'Activa','2026-12-23T14:31:55.067'),
('e93adcd4-19e0-46b0-82ba-87e3737b2caa','0dc7865a-b3cb-4915-b952-edff4cae9e24','dc169575-5827-4609-9916-87fe7e632ade',N'Activa','2026-12-23T14:31:55.067'),
('7c7af246-30da-413e-b868-87ed34db32b3','7b5711cd-4ed5-4c6f-b328-ed0b29c22b41','24dfceb4-516d-4929-b263-0c1b62a9275b',N'Activa','2026-12-23T14:31:55.067'),
('12ef5b89-1c69-4f0a-8708-87fb00e4916d','4da6fc7b-fd6f-12d7-5440-027c2aeec1b3','e5a0a915-443c-423a-8a54-2d0c16efaacc',N'Activa','2026-12-23T14:31:55.067'),
('bd968a98-4042-413a-bf82-8806b33ac5b1','dbffeaf0-c489-4f40-b502-e6d2ec4b815d','43e3a386-c6ee-4362-b059-25a64e6a0822',N'Activa','2026-12-23T14:31:55.067'),
('4c779df0-26e7-411d-97c4-880e3b6ca129','cfaa697f-a1cc-e739-5ff3-d0b1adbfff3a','11c6d13f-c619-4df0-97c7-a27532223fb7',N'Activa','2026-12-23T14:31:55.067'),
('4f086c3e-eb28-429d-b645-883e0e4c0c6c','581b7b13-adfe-4482-ad61-2f6be6583548','d49a1f85-721d-479a-824a-791621b666be',N'Activa','2026-12-23T14:31:55.067'),
('b24a7ed2-1cb8-428a-93bc-884538ac41e3','c58347d2-3e81-4ba8-b0ae-c2061e938663','7149eb5b-d162-47d8-9ae1-c2ab22b26f48',N'Activa','2026-12-23T14:31:55.067'),
('e21637bf-c992-46ab-9b02-885173d7cedb','4049963b-e25e-419b-9dd9-ac0f532f64c4','c0060001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('903a11df-eb19-4a80-8ec5-8877451aec63','7926db74-3b17-4521-a553-3590e5488988','11f0882c-ae9a-4b64-928b-698e03f6433a',N'Activa','2026-12-23T14:31:55.067'),
('5c1ac81a-5b3e-4ce9-a64e-88a6c773101b','74b39207-e54a-4645-a7db-f2f05b43155f','c0050001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('e12282dc-cfd7-4276-9a03-88bd23deeb46','e13e1e19-1b1b-40ae-a659-e89301793f97','24dfceb4-516d-4929-b263-0c1b62a9275b',N'Activa','2026-12-23T14:31:55.067'),
('258b9ee8-40c0-4735-85c6-88cbc0156b0e','4da49369-fc25-4462-9160-585cf0fdf471','c0070001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('3b5c3110-4af7-44c9-b415-88d3319d4465','fde1bc01-2694-4f96-844f-c1f16d238b85','c0030001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('92707c5c-584a-4094-a21d-88d7adc8029e','af2ae2a7-52b1-4c96-9471-b32c9daa480a','83e76f4c-77e5-4b5d-be50-a4bfbd7fff33',N'Activa','2026-12-23T14:31:55.067'),
('2849e76f-19b2-4f90-9a9f-88f71de4a6dc','b2e7a95f-2f08-4e81-ab75-8eb1577676ae','4ccb4255-dcdf-448e-9985-10b1fa8b1a53',N'Activa','2026-12-23T14:31:55.067'),
('17456731-64ca-4884-9358-88f903f89072','fde1bc01-2694-4f96-844f-c1f16d238b85','d49a1f85-721d-479a-824a-791621b666be',N'Activa','2026-12-23T14:31:55.067'),
('c02741d9-50f2-49bb-bfcb-891a29a3df19','e13e1e19-1b1b-40ae-a659-e89301793f97','cbec1b80-bc8c-4f4d-889a-02ffa985d5ab',N'Activa','2026-12-23T14:31:55.067'),
('92ca6568-4fef-445c-9de8-89342d7619d0','d3199556-dad9-a1c6-9d5f-a5d693e35f20','97b82d1d-0f0c-4793-b771-7cb801ba66b4',N'Activa','2026-12-23T14:31:55.067'),
('6747e2d7-eb72-4bf3-b952-8935e510e532','b2e7a95f-2f08-4e81-ab75-8eb1577676ae','c0070001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('84c1ba5a-bccc-438b-80ac-8964c99e5c6a','61abf283-884b-43de-b64c-6c3d8577828a','7d87dc0f-47b5-4308-a9de-e75fbfbd3844',N'Activa','2026-12-23T14:31:55.067'),
('50c3cc66-22e2-427a-9b8f-8970c782e398','6b103a01-8a9d-e27a-e729-cd71157c2a97','b0020001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('eb162320-4246-4e58-8980-899503472aaf','b77f87d6-9002-4d09-81e6-047ec8b659fc','3e6d49fe-0082-43ca-b61a-663a984378b4',N'Activa','2026-12-23T14:31:55.067'),
('c76a8e1e-eda0-43be-adb6-89b17987b466','80342c16-ff45-4a9b-91f2-b0bbcf82afcf','c0010001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('bec1aee3-f900-4f54-bbd1-89bac7201f48','d9ce63ee-ffa6-4408-8225-04cb009cd34e','15e92930-bebc-4a64-aad3-0c93a962f64f',N'Activa','2026-12-23T14:31:55.067'),
('fd603a91-e0ad-420a-8bde-89bc610a839d','2e836eb2-04c4-f662-5b3e-d1e8ba5b6791','869cf256-e07a-48a0-b9f5-81c20a71d968',N'Activa','2026-12-23T14:31:55.067'),
('059cd9fd-064e-426c-9ba1-89dfb432e1ca','90680a89-6c06-4459-b22d-c241a15c292d','6630953c-02b5-44f1-beba-58df59279970',N'Activa','2026-12-23T14:31:55.067'),
('a4e4d1e7-4265-48dd-a342-89e533d5d587','33628ca9-9227-4acb-a362-e3fa644f0b03','10fe18b5-5671-40f3-bf06-3d6f3a0a1f2d',N'Activa','2026-12-23T14:31:55.067'),
('46e28f6e-33d8-47a2-8a4b-89e579093523','278b68bf-0f18-4110-b22d-7ad20f384957','83e76f4c-77e5-4b5d-be50-a4bfbd7fff33',N'Activa','2026-12-23T14:31:55.067'),
('8a2d65c0-98ae-4bb5-9ffb-89edf97daca9','a8d88bdb-8ca5-4ae8-a870-52b24ada1158','c0020001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('73a12c3c-70e8-447e-b401-8a042f31455b','acc0b633-c1a2-4b58-8f0b-1b1a5ec420c3','1b8c76c9-45d0-44e5-bc09-9d0946b1e18a',N'Activa','2026-12-23T14:31:55.067'),
('273e6e3c-608d-4db9-8cd2-8a2b567b51cf','dbffeaf0-c489-4f40-b502-e6d2ec4b815d','15e92930-bebc-4a64-aad3-0c93a962f64f',N'Activa','2026-12-23T14:31:55.067'),
('4759390c-ba9c-4d78-b869-8a4db68e9269','d46995f6-fcea-4b23-a251-9f6c7e2a6fcf','c0020001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('d3197634-c260-4cfd-99e0-8a7fcb768975','ebc402ac-10a6-4989-9f39-abad2be683c5','9e1e690f-bf76-43f1-ab07-44e3aac48aa9',N'Activa','2026-12-23T14:31:55.067'),
('8671676e-aede-4f95-b302-8a8710f9c3bd','af2ae2a7-52b1-4c96-9471-b32c9daa480a','c0060001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('784431df-5656-469f-ae47-8a893afe4f6a','252109c1-9e48-457f-bcea-92360ad760b8','c0030001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('aadb6a97-0a93-45aa-8cf2-8aa87de43e62','f24b9308-0733-e649-2cad-803487706874','ede33b1c-a357-4dc5-b6cd-8620e7a11ece',N'Activa','2026-12-23T14:31:55.067'),
('8b609f10-5260-43a9-9201-8ac1669f4b03','676d15ee-52e5-fa34-1e4c-22defa78de46','b0020001-0000-0000-0000-000000000009',N'Activa','2026-12-23T14:31:55.067'),
('088bca85-8d83-491c-b15d-8ac5178b8a53','9d3249fb-e5ab-46c0-867c-370b0ec2e067','c0060001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('7f8d5f5a-6e05-4208-90f0-8acc14a2253a','f32b447b-e34e-0b56-fccc-e70e86ae614c','ec611e93-b251-4777-8a4a-7f8dba649e21',N'Activa','2026-12-23T14:31:55.067'),
('5a734c7c-daaa-473f-8eb1-8b0af66f7d91','acc0b633-c1a2-4b58-8f0b-1b1a5ec420c3','ede33b1c-a357-4dc5-b6cd-8620e7a11ece',N'Activa','2026-12-23T14:31:55.067'),
('64ac05fc-ced5-4009-9250-8b0e6ab756ee','8a06e765-4fce-400a-9aa2-dbef18dd8847','c0070001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('4c7f47d8-842c-44e9-9728-8b3e31a81449','9d3249fb-e5ab-46c0-867c-370b0ec2e067','7d87dc0f-47b5-4308-a9de-e75fbfbd3844',N'Activa','2026-12-23T14:31:55.067'),
('fb2ac021-7e3d-4567-a745-8b55c8f63649','cedacf6a-70a6-48b5-a327-061d3282659c','c3eb502f-cecf-40fb-b988-c0282b872d7e',N'Activa','2026-12-23T14:31:55.067'),
('81ae7687-51f7-40a4-b1c7-8b75f340e019','42f9e2e2-b145-4be5-b5bd-d61d4f0f399c','e3f1c60d-ce66-4b3b-acd5-ada29f18f9be',N'Activa','2026-12-23T14:31:55.067'),
('39030868-e26e-471f-b50a-8b832c374579','aa3e2733-664b-4114-be12-879dd786f0cd','6565fc71-03ed-4bbc-b741-0d483368e6d1',N'Activa','2026-12-23T14:31:55.067'),
('8333213a-12bb-453c-92d5-8bb6abae3e19','0daebe7f-43ee-444b-8465-c78414dadf07','c0050001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('94d4a927-28fa-4ea8-90df-8bca12f6b850','4f51d84e-cea7-49a3-8738-7acc694f5811','7efd5919-8184-4103-89b1-f339f585809e',N'Activa','2026-12-23T14:31:55.067'),
('8b250ae0-9654-4467-94b2-8bcf27898d34','30335619-eb45-4e4d-8406-cb7506811ce0','647f012f-3ead-441a-b308-4a319d8b1dc8',N'Activa','2026-12-23T14:31:55.067'),
('8c31e546-b17d-4374-bbe4-8bee718cd9da','3ffc4e6f-0485-4fa4-9aec-2acd9fddcfa9','c7286322-b0ad-4aa3-b080-811ceb0aad87',N'Activa','2026-12-23T14:31:55.067'),
('63d1bf58-bc20-41b2-b67a-8bf61214db76','b73b4c2f-b91c-4aa5-8dbe-640c167c588f','c0060001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('253eee15-1d9b-4477-813f-8bfd2dac329f','96ad81a0-22b8-4012-8352-34c8e1f73f0a','aa3bbf8b-17f4-45db-90d4-97c93cdbda57',N'Activa','2026-12-23T14:31:55.067'),
('f13083b5-c13c-4317-907d-8c061c77726d','60e51452-d234-47de-a202-5ca2d19556c4','68c832ad-5d21-44a3-9fe2-d736327cc76e',N'Activa','2026-12-23T14:31:55.067'),
('30070c43-e329-4c9b-b8f0-8c20999531ff','59a94d45-4a94-4e5a-b905-52265341789b','a779321a-f271-430e-bb60-dfbefa94bd02',N'Activa','2026-12-23T14:31:55.067'),
('33ff3bea-32af-4ae1-9cdb-8c37911be6ad','b9c8f408-ef98-74fa-cdd8-b8b173be2af5','b0020001-0000-0000-0000-000000000007',N'Activa','2026-12-23T14:31:55.067'),
('3af4ac67-223a-46d0-8b32-8c40c901963b','d10b2664-bcd4-4b6e-b7fc-5b90a46f802b','c0030001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('988448a0-0e61-433d-90b0-8c46ace322ad','cc030b92-9c8b-4e29-93fc-bc495b06447e','43e3a386-c6ee-4362-b059-25a64e6a0822',N'Activa','2026-12-23T14:31:55.067'),
('cdcdf1a5-fa7d-4c66-a0f9-8c5407d8ccb0','4f51d84e-cea7-49a3-8738-7acc694f5811','c0010001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('8fe1fd59-a05b-4c33-a63f-8c5a4621070f','0baea420-f0c0-aae1-7b49-132e8be7cb25','b0020001-0000-0000-0000-000000000009',N'Activa','2026-12-23T14:31:55.067'),
('ca7f1c2a-40e9-4073-93e2-8c7ed0995ead','9ba9a5fb-c3b8-b2f1-1e78-ce7857bec81c','b0020001-0000-0000-0000-000000000008',N'Activa','2026-12-23T14:31:55.067'),
('e662d7c1-80f6-467c-aeb6-8c9610f1586b','cc030b92-9c8b-4e29-93fc-bc495b06447e','444aca47-67ca-4d06-a2ee-98764a86aa3a',N'Activa','2026-12-23T14:31:55.067'),
('45f73734-f19a-4438-8c29-8cb8bbc5936a','4da6fc7b-fd6f-12d7-5440-027c2aeec1b3','b0020001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('608cc37e-e08f-484a-b437-8cbeff3d3f8f','42f9e2e2-b145-4be5-b5bd-d61d4f0f399c','7f6301dc-8ef2-4b05-8f6e-e566ce26f1f9',N'Activa','2026-12-23T14:31:55.067'),
('452491e7-1413-47eb-bbae-8ccaaac74b73','d3199556-dad9-a1c6-9d5f-a5d693e35f20','b0020001-0000-0000-0000-000000000012',N'Activa','2026-12-23T14:31:55.067'),
('ec4faa02-3c70-4526-b2dc-8cccbdd0ff56','acc0b633-c1a2-4b58-8f0b-1b1a5ec420c3','a352a788-b8b6-4057-b72d-797883f2f349',N'Activa','2026-12-23T14:31:55.067'),
('a3a6c81a-ff96-453f-be6a-8cd1d9e59678','371f1267-41bd-4667-8f52-7589b6f3c8f5','c0060001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('2330b3ef-a2f9-48e1-9e83-8cd85ba65d45','b73b4c2f-b91c-4aa5-8dbe-640c167c588f','1097e28c-4729-4809-ac8f-a231910e6426',N'Activa','2026-12-23T14:31:55.067'),
('560c5277-2600-4f2b-b01a-8cd9c5d8d65f','3720420e-ed5f-4ae1-bcf8-6408da6039dd','c0050001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('b2e93975-27bc-4dbb-9791-8cda99ff5f59','3ffc4e6f-0485-4fa4-9aec-2acd9fddcfa9','cbec1b80-bc8c-4f4d-889a-02ffa985d5ab',N'Activa','2026-12-23T14:31:55.067'),
('40c57d5d-600a-4026-aa51-8cf376b50571','d46995f6-fcea-4b23-a251-9f6c7e2a6fcf','c0020001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('90f2a4b2-42ca-436e-a8e8-8cf3d610d96d','b0eaf055-f890-4d0c-9cca-acbb6d70bfcf','c0070001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('53d23921-fc97-45b6-9722-8d2571fe2ca1','ce37ed95-3be9-4eec-92e9-a03933f8d4e0','a779321a-f271-430e-bb60-dfbefa94bd02',N'Activa','2026-12-23T14:31:55.067')
;
INSERT INTO [aca].[Matriculas] ([Id],[EstudianteId],[SeccionId],[Estado],[FechaMatriculaUtc]) VALUES
('263c3a18-4ca4-4c4e-bdd0-8d2e17182f03','1831e58c-19f7-45f1-9ca0-93b1f128295d','43e3a386-c6ee-4362-b059-25a64e6a0822',N'Activa','2026-12-23T14:31:55.067'),
('e28e2df5-7ebd-498b-8fef-8d316dba62d5','61abf283-884b-43de-b64c-6c3d8577828a','c0060001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('aebe2cdc-c6ea-45b5-a612-8d36e13f4708','0baea420-f0c0-aae1-7b49-132e8be7cb25','b0020001-0000-0000-0000-000000000010',N'Activa','2026-12-23T14:31:55.067'),
('3e36bfbe-b22f-4431-b4d6-8d375f868316','8ca69f6c-45b9-42a5-a629-e674089a02d2','c3eb502f-cecf-40fb-b988-c0282b872d7e',N'Activa','2026-12-23T14:31:55.067'),
('e407a05e-76e0-4315-a943-8d47aed93e0c','b2e7a95f-2f08-4e81-ab75-8eb1577676ae','c0070001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('cd70a671-c70b-4674-809e-8d6101c09155','779cfc42-52a6-4d82-a7c9-195bd0ab5bee','c0020001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('6569b927-faf3-46ab-8d85-8d71f2e471ee','f7ed8694-ab64-42d0-b881-ff33d9b0ac36','c0050001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('2f4c153b-d6bf-4551-94d3-8d9b9846e5ce','d897f1b8-a9ef-487a-8a3a-0f5316e203a9','c0030001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('ac3f739d-4ae1-4cd6-b51a-8d9e20578963','3ffc4e6f-0485-4fa4-9aec-2acd9fddcfa9','ca72516a-3035-4272-8452-5c0704712b0d',N'Activa','2026-12-23T14:31:55.067'),
('cfcac9ac-e69a-4551-a006-8dab8c243fad','8a06e765-4fce-400a-9aa2-dbef18dd8847','c0070001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('3878bfcb-c21d-4dde-83eb-8db2fa8ffb97','fe1a8dfb-1962-473e-8247-27434eb3ba23','c0030001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('07aeb7b1-8ec8-4de1-b856-8dc5b228fb94','cfaa697f-a1cc-e739-5ff3-d0b1adbfff3a','b0020001-0000-0000-0000-000000000012',N'Activa','2026-12-23T14:31:55.067'),
('26e75dec-24de-49e9-983e-8ddcb397520c','0913bd68-707d-4a4f-9f4a-6b2544d57259','a413e956-3d1a-4f79-9266-2fc4ab710082',N'Activa','2026-12-23T14:31:55.067'),
('948d7ec0-0126-4fb5-988f-8e0f5c222ff5','30335619-eb45-4e4d-8406-cb7506811ce0','c0060001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('3d4b7893-fdf8-48a0-943a-8e1fbba65e16','5960d6df-7dfa-4da7-8689-37504d62d1e2','ed8ac79e-9474-4b82-a478-2eb095b06b13',N'Activa','2026-12-23T14:31:55.067'),
('39582f3d-3161-410e-8fb3-8e33c8bf256a','1240f2ec-b0a2-43d8-ac7c-132b0d98ec54','c6f17af2-5e99-4d7a-bdeb-688f0e28536a',N'Activa','2026-12-23T14:31:55.067'),
('79c66c5a-9148-46ab-9f87-8e9f163464a6','2f301a64-a908-40dc-a7c2-da9c0463262e','5e2a88c7-d4a1-495f-a3d2-482223350b2e',N'Activa','2026-12-23T14:31:55.067'),
('c6b3dae5-6660-4c5f-bb4a-8ea84453e1b9','f24b9308-0733-e649-2cad-803487706874','c0010001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('b6cfa63b-aa24-472b-b09f-8ecfc3c82491','c940757a-80f7-4bf1-ad01-3f3e292c176e','4dae1257-b9e6-4b87-ac22-bbf2efae0aa6',N'Activa','2026-12-23T14:31:55.067'),
('4918e173-0837-4190-9375-8ed486c2c251','e2159c4f-f102-46ab-8b86-7b2be751fe22','727e7150-4ade-4a25-870e-62af6ba50f52',N'Activa','2026-12-23T14:31:55.067'),
('bc67d091-9fa7-48c3-adf2-8eecae81ee5d','6b103a01-8a9d-e27a-e729-cd71157c2a97','b0020001-0000-0000-0000-000000000009',N'Activa','2026-12-23T14:31:55.067'),
('f030e441-5ddf-4f08-91bf-8f24d8d71510','51040a8b-c8cf-f38c-4c50-d458b3084edc','b0020001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('b4ebd641-358a-4c84-aea5-8f3d247c5834','b2e7a95f-2f08-4e81-ab75-8eb1577676ae','2616b206-787a-4a53-9a13-85001582c72e',N'Activa','2026-12-23T14:31:55.067'),
('ceba6d14-bfa9-44a9-a0f4-8f3ea280a565','c58347d2-3e81-4ba8-b0ae-c2061e938663','2616b206-787a-4a53-9a13-85001582c72e',N'Activa','2026-12-23T14:31:55.067'),
('e58e099d-6e37-4810-a95d-8f4141cb3a84','d10b2664-bcd4-4b6e-b7fc-5b90a46f802b','c0030001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('0060134b-7d86-4db5-acc0-8f4f0da2c05c','c58347d2-3e81-4ba8-b0ae-c2061e938663','c0070001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('eff27c27-51dc-4d58-b8d0-8f530771baa0','e2159c4f-f102-46ab-8b86-7b2be751fe22','226be970-e50f-4c50-b257-359d92b49767',N'Activa','2026-12-23T14:31:55.067'),
('1b4bf3e1-ea4d-43fd-a4a1-8f5d8f62dc59','d73bc08c-06db-4ce0-b374-e676fad402b0','a413e956-3d1a-4f79-9266-2fc4ab710082',N'Activa','2026-12-23T14:31:55.067'),
('ddb035c1-0528-49e2-91f4-8f6949267735','5b1af946-a3e4-49e6-8c9b-b8acabdd093b','21b2d80d-98ca-4ea3-8d86-b36272a12f95',N'Activa','2026-12-23T14:31:55.067'),
('19365dff-0814-4b0e-ae66-8f7ee69e49fa','33628ca9-9227-4acb-a362-e3fa644f0b03','c0020001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('e9a3acd6-6794-46fd-82e4-8f8c464477fd','60503d79-7b3d-4aa9-94a3-70cdad67c945','c0030001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('6dea2b1b-38fa-4c69-bc0f-8fa66eded24d','cfaa697f-a1cc-e739-5ff3-d0b1adbfff3a','ec611e93-b251-4777-8a4a-7f8dba649e21',N'Activa','2026-12-23T14:31:55.067'),
('40689137-4b9e-462d-9a84-8fb897f7f7c8','dbffeaf0-c489-4f40-b502-e6d2ec4b815d','5bc41480-0156-407e-8e19-8c51128f58d6',N'Activa','2026-12-23T14:31:55.067'),
('51a89a63-85b6-4f23-9cd0-8fbd4ec298ab','fde1bc01-2694-4f96-844f-c1f16d238b85','11f0882c-ae9a-4b64-928b-698e03f6433a',N'Activa','2026-12-23T14:31:55.067'),
('05bb5ab1-ec26-472b-8117-8fbe03bea4ea','246eafe2-239f-460f-a079-9b600e55b96f','6630953c-02b5-44f1-beba-58df59279970',N'Activa','2026-12-23T14:31:55.067'),
('791268a1-0dce-473c-bb10-8fc758d0447e','490debb7-7ec5-d909-7c50-93ec9be61319','ec611e93-b251-4777-8a4a-7f8dba649e21',N'Activa','2026-12-23T14:31:55.067'),
('ab284819-5372-4d48-9863-8fca0086c9bb','21b6bbc7-a99c-4671-8da3-992ba17a2b5d','eee1ed4d-43d6-4df8-af52-138e5ca46957',N'Activa','2026-12-23T14:31:55.067'),
('05cf884a-66c5-47e5-a9b3-8feaa9de8c67','ce37ed95-3be9-4eec-92e9-a03933f8d4e0','c0030001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('33b20315-0f08-4a27-8871-8ffd4ea1bee0','4911ca6e-cf97-4970-9117-9d9ce5a06866','f8fec645-a22b-4e54-98e7-cb713d0e194c',N'Activa','2026-12-23T14:31:55.067'),
('809f34ac-0762-464a-a1b1-9015bf2ba195','9973337b-7e2a-4f1b-b6c6-4ba991c38f8f','a25bf876-cb5d-4f56-9033-1abc8b196c46',N'Activa','2026-12-23T14:31:55.067'),
('655d9a9b-2b5b-48df-b610-9019715efcd7','5626d32c-dfce-429f-b922-176d0f7ed253','c7286322-b0ad-4aa3-b080-811ceb0aad87',N'Activa','2026-12-23T14:31:55.067'),
('298e2535-d575-4566-898b-902879897df5','60e51452-d234-47de-a202-5ca2d19556c4','6565fc71-03ed-4bbc-b741-0d483368e6d1',N'Activa','2026-12-23T14:31:55.067'),
('66704007-7032-441c-bb72-9035ba6b5933','0daebe7f-43ee-444b-8465-c78414dadf07','da3d46b8-cb99-46b4-bdc9-51ad616467c6',N'Activa','2026-12-23T14:31:55.067'),
('a04cdf94-9463-418c-8270-903fa48736d5','5108acae-5385-4c26-af35-0c518c515074','c0010001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('c597c182-a19f-4b30-adc5-9040bca7e912','779cfc42-52a6-4d82-a7c9-195bd0ab5bee','c0020001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('f0c61650-e231-41a9-a86b-90415a4009be','2e836eb2-04c4-f662-5b3e-d1e8ba5b6791','98fd3450-5ffc-4079-9f5c-c935aa9bb6ea',N'Activa','2026-12-23T14:31:55.067'),
('4e2f8323-fc43-4e80-bdb8-906548ffc58a','a8d88bdb-8ca5-4ae8-a870-52b24ada1158','a413e956-3d1a-4f79-9266-2fc4ab710082',N'Activa','2026-12-23T14:31:55.067'),
('8d655fd0-771b-41ec-9f0b-907998787583','c950d0e1-30dc-4f32-9407-b43a025c27be','24dfceb4-516d-4929-b263-0c1b62a9275b',N'Activa','2026-12-23T14:31:55.067'),
('2be199bd-c130-4596-8881-909d56144026','91ffb70e-9cad-435c-9878-5a1c35bf239b','c0070001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('5e6937cd-7880-41ca-8ded-90ce55b95f58','0baea420-f0c0-aae1-7b49-132e8be7cb25','46d0564c-f2e7-4e7c-a4ec-82321ff02861',N'Activa','2026-12-23T14:31:55.067'),
('3ae9724d-dc88-4a39-90c0-90f93884b57e','90680a89-6c06-4459-b22d-c241a15c292d','dbe34262-771a-4807-a417-0657eb66fd6b',N'Activa','2026-12-23T14:31:55.067'),
('766582ed-1038-4d9c-a438-90f9533d46a6','e6f1671b-9d3e-43e7-b925-943ceff8bf02','cbec1b80-bc8c-4f4d-889a-02ffa985d5ab',N'Activa','2026-12-23T14:31:55.067'),
('4df86ca9-8bcc-44d5-a8e8-913c21486504','8fd3eae2-1875-416f-9747-06bb7b8d87b0','c0060001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('4282ac73-f23f-4982-bd24-91a6ac19dd73','3758fa65-27eb-4700-bd01-5ee280816fc8','5321cc86-ede0-495a-a489-322ca2d71af5',N'Activa','2026-12-23T14:31:55.067'),
('26f2435d-5b07-410b-befe-91cf2a6f086f','61abf283-884b-43de-b64c-6c3d8577828a','c0060001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('0c6b7e53-6198-4291-993c-91fd7750a40c','5108acae-5385-4c26-af35-0c518c515074','1029af25-c609-4403-ab01-1bdd6173a2f6',N'Activa','2026-12-23T14:31:55.067'),
('e5d101cc-3fdc-44f1-8568-920f773c573e','e2159c4f-f102-46ab-8b86-7b2be751fe22','5321cc86-ede0-495a-a489-322ca2d71af5',N'Activa','2026-12-23T14:31:55.067'),
('9e8dbec7-bdd4-4327-95f3-921d1b84af0d','cc030b92-9c8b-4e29-93fc-bc495b06447e','15e92930-bebc-4a64-aad3-0c93a962f64f',N'Activa','2026-12-23T14:31:55.067'),
('dec48218-8df9-4969-a309-9226d2124e24','60e51452-d234-47de-a202-5ca2d19556c4','544c8345-e987-4a3e-86f2-2cfec9091061',N'Activa','2026-12-23T14:31:55.067'),
('834430e7-bbf0-4a18-bcc2-922bca79e0d4','a88a52ac-59f5-4021-8f15-ab77e46d7a1c','c0060001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('7dc525e5-dcd9-4508-9985-92476e7c1584','46a8dd16-8b84-405c-821f-379080ced578','cc105f2f-7347-4f70-b941-6631e0fc92c8',N'Activa','2026-12-23T14:31:55.067'),
('5ab629ef-1e65-4940-9c2c-9250a13c8d36','cedacf6a-70a6-48b5-a327-061d3282659c','23044873-faff-4710-aa90-a36099ade0ff',N'Activa','2026-12-23T14:31:55.067'),
('10259485-6014-4d22-9d45-9281c2f9cf24','d3922825-5461-4360-952c-edb5e2aaea11','9e1e690f-bf76-43f1-ab07-44e3aac48aa9',N'Activa','2026-12-23T14:31:55.067'),
('c60b4c1d-4311-4be6-96a6-92b42c79ebec','1777ce92-7fda-1005-8a15-544fe948adac','cddd8381-1d33-4f29-a9cc-cea3b0891478',N'Activa','2026-12-23T14:31:55.067'),
('81780915-32de-4563-b95d-92d71ce950de','2d780848-6cf2-41a3-adf6-389d65c3fb9a','c0010001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('b48f980f-7304-4465-81b3-92dd4e9a9558','95ae7f78-1090-490d-bd20-31f38427d8f1','c0020001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('657dcf18-ab1e-44ce-8b49-92e574d1cbc4','0cd7e5c4-2ebe-4025-9406-5c943c66817f','da3d46b8-cb99-46b4-bdc9-51ad616467c6',N'Activa','2026-12-23T14:31:55.067'),
('035f870a-4c01-4f5f-aff1-92f0a4f1d3b3','ca6f1672-e348-cbbf-36cc-40dbf6a55051','b0020001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('e5911751-fd91-4d87-9eb4-92f96549d43d','aa3e2733-664b-4114-be12-879dd786f0cd','c0060001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('b0a46c70-9b5d-452f-96ab-9304890ec91f','e2159c4f-f102-46ab-8b86-7b2be751fe22','4b9d2b71-cd75-4ce7-a528-e71be086e761',N'Activa','2026-12-23T14:31:55.067'),
('d1cd86bf-a916-4a91-8f7c-93116c5d9c91','0913bd68-707d-4a4f-9f4a-6b2544d57259','4b9d2b71-cd75-4ce7-a528-e71be086e761',N'Activa','2026-12-23T14:31:55.067'),
('b824b1cc-6691-4557-bbd4-93127163360c','59a94d45-4a94-4e5a-b905-52265341789b','c0030001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('85c74b2e-7488-40ab-987b-9320db74ca04','2e836eb2-04c4-f662-5b3e-d1e8ba5b6791','b0020001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('7030df5c-a343-4975-b948-93214aefd969','9d3249fb-e5ab-46c0-867c-370b0ec2e067','c0060001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('8fb15223-3cd9-4e40-9f5c-933f4449c567','f008dc4b-33dc-4be8-b8bb-35b630b09f4c','da3d46b8-cb99-46b4-bdc9-51ad616467c6',N'Activa','2026-12-23T14:31:55.067'),
('ba2bbc8c-3003-40fd-8a33-9349f0ae7725','c66a0377-8499-41b0-9957-8fe7a43a18b6','2bc336ec-7170-46bc-b6f4-94a6c856e8b4',N'Activa','2026-12-23T14:31:55.067'),
('aa3dc71f-6331-43ed-8ca0-9361119e3b61','2f301a64-a908-40dc-a7c2-da9c0463262e','c0010001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('215bb12d-98ef-4de1-aa01-936d925f16c1','6b103a01-8a9d-e27a-e729-cd71157c2a97','b0020001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('b9fd61be-d6d4-44ad-863b-937611a99b65','b73b4c2f-b91c-4aa5-8dbe-640c167c588f','6565fc71-03ed-4bbc-b741-0d483368e6d1',N'Activa','2026-12-23T14:31:55.067'),
('88b9257d-c8dc-4b22-8394-938df04b1aa9','52f8e7c5-3242-43cf-ba10-ac3c2ab33f33','a352a788-b8b6-4057-b72d-797883f2f349',N'Activa','2026-12-23T14:31:55.067'),
('614fb29e-4b2e-4211-b030-93913e50c17d','21b6bbc7-a99c-4671-8da3-992ba17a2b5d','c0010001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('c9e4c51a-7d9b-4c1c-82a8-9392075fb901','17b5401d-f890-4dae-92b6-d46ca38a4acf','c0020001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('807b3e0f-bf7b-40a3-a75f-93aa1844f006','75275d84-b8d7-dc53-e746-568e12d291d0','c0030001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('48375254-d2ac-4e4a-9247-93df431114fc','4b6641c5-8aff-0667-f4e3-fabb17f172d9','11c6d13f-c619-4df0-97c7-a27532223fb7',N'Activa','2026-12-23T14:31:55.067'),
('810ca10b-ab7e-4ecd-a796-93e8bfcf739a','676d15ee-52e5-fa34-1e4c-22defa78de46','97b82d1d-0f0c-4793-b771-7cb801ba66b4',N'Activa','2026-12-23T14:31:55.067'),
('3eacdf69-9c40-4606-acff-941086a059a8','96ad81a0-22b8-4012-8352-34c8e1f73f0a','c0030001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('626cc5dd-4d81-4bf3-806c-9432be0ef346','21b6bbc7-a99c-4671-8da3-992ba17a2b5d','cc105f2f-7347-4f70-b941-6631e0fc92c8',N'Activa','2026-12-23T14:31:55.067'),
('58101aa9-ec56-4044-8bd9-94342d9187a0','d73bc08c-06db-4ce0-b374-e676fad402b0','c0020001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('3f17ca96-ca27-4bb9-8ae9-94408deae64f','4911ca6e-cf97-4970-9117-9d9ce5a06866','c0060001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('152a6304-e097-4bd9-9f94-9462338fd74c','c66a0377-8499-41b0-9957-8fe7a43a18b6','5bcadc37-9022-4108-b601-57347154ad27',N'Activa','2026-12-23T14:31:55.067'),
('afe4e656-a809-4d13-a5eb-9474d3ed2146','33628ca9-9227-4acb-a362-e3fa644f0b03','dc169575-5827-4609-9916-87fe7e632ade',N'Activa','2026-12-23T14:31:55.067'),
('51a71430-bcf3-4a70-adfa-94c9d1b32f64','42f9e2e2-b145-4be5-b5bd-d61d4f0f399c','90bf7d17-4abe-4250-8aae-6a4cfbe04288',N'Activa','2026-12-23T14:31:55.067'),
('703d779b-fb9f-4105-8e3a-94e4dff455d1','79e10497-d66d-445e-8528-67ab8b3f78f8','c0010001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('2e306223-99d1-4418-b733-955cd5122b5a','17b5401d-f890-4dae-92b6-d46ca38a4acf','241bf23c-c6f0-4eaa-8f26-04f323b93c47',N'Activa','2026-12-23T14:31:55.067'),
('747c4765-2ee3-4689-9412-95cfb4a282ca','51040a8b-c8cf-f38c-4c50-d458b3084edc','b0020001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('04c258ef-5a28-48c6-92a7-95cfce9ade14','220deab1-ebd8-4024-9921-2658c894201f','c0030001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('95004baa-8e33-4f73-9ba4-95e2c1b63809','9973337b-7e2a-4f1b-b6c6-4ba991c38f8f','a0e4fac5-32b9-4366-bbd9-fc0cd4ad3732',N'Activa','2026-12-23T14:31:55.067'),
('79844314-b1c6-4499-ba17-95ece2acbdef','a43e08e6-42e1-457c-989d-eb3ade465e1e','1f8b0c18-c99c-4ba3-8cb3-7f7ec30da2e0',N'Activa','2026-12-23T14:31:55.067'),
('e0c9bf21-d4fb-4039-b605-9629ed6e5cb8','ebc402ac-10a6-4989-9f39-abad2be683c5','c0010001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('398931a7-0abb-487f-81b1-9650142a29f4','1240f2ec-b0a2-43d8-ac7c-132b0d98ec54','c0050001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('f4384f5b-ee77-4802-ae6c-9650bd82b89d','b2e7a95f-2f08-4e81-ab75-8eb1577676ae','c0070001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('343bc833-8cc8-44c3-9deb-965496a83e58','e1b20322-a39a-4fad-b0d7-ce086fa2a887','c0060001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('5e74a51d-0f2f-4f4c-bfdd-96573bc6cff2','2e836eb2-04c4-f662-5b3e-d1e8ba5b6791','b0020001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('c4053a00-73de-49ac-8dbb-965ce63a4aab','78da8455-79d6-4f7b-8d45-c0e0947e0fea','cc7d66c5-57cf-467e-9ea8-a2f584b13a4c',N'Activa','2026-12-23T14:31:55.067'),
('1587d7c9-aa41-4634-a5bd-9667494e4b49','2d780848-6cf2-41a3-adf6-389d65c3fb9a','c0010001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('682d6c9c-489b-41ae-895e-96761245dce1','59a94d45-4a94-4e5a-b905-52265341789b','f09983ca-abdd-496f-8b8a-973eabcb9a6e',N'Activa','2026-12-23T14:31:55.067'),
('31712c1d-8fee-4d1d-bfd7-968c12d6281c','42f9e2e2-b145-4be5-b5bd-d61d4f0f399c','c0050001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('06eb16bb-f759-45b0-bd1a-96a8c75cf88c','ce37ed95-3be9-4eec-92e9-a03933f8d4e0','11f0882c-ae9a-4b64-928b-698e03f6433a',N'Activa','2026-12-23T14:31:55.067'),
('783098da-4caa-45e8-b060-96b3c290df87','c950d0e1-30dc-4f32-9407-b43a025c27be','c0070001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('cedc6488-180f-4d94-927f-96b456071bc8','4ee4e233-f823-4da6-baf8-be04fab4e044','c0010001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('6875f801-9c72-4f61-b621-96c89b0d0393','4f51d84e-cea7-49a3-8738-7acc694f5811','88bc2a18-6331-4545-adc5-5083fb7b86ec',N'Activa','2026-12-23T14:31:55.067'),
('4f71a152-3a7e-4b74-8d47-96ca6cc89008','e13e1e19-1b1b-40ae-a659-e89301793f97','c7286322-b0ad-4aa3-b080-811ceb0aad87',N'Activa','2026-12-23T14:31:55.067'),
('5cce4844-e40a-448f-8103-96edfcf8eb50','bb49a37e-afc4-3a56-77cc-96370950c9a2','869cf256-e07a-48a0-b9f5-81c20a71d968',N'Activa','2026-12-23T14:31:55.067'),
('0f8eaaad-213c-4dac-b1dc-970a0d7befcc','1d2311a0-4aa2-4329-8620-a6a523c95031','c0010001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('f918ddf0-0481-42d7-8ef0-971369b51270','6fba10b1-3bc8-480a-9a3e-d78c3927e1b3','d7919b78-5505-446d-b710-7418b3c71122',N'Activa','2026-12-23T14:31:55.067'),
('e41491a8-4715-4d22-a134-971679fb717c','79e10497-d66d-445e-8528-67ab8b3f78f8','c0010001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('6ae4da26-f233-48d1-bec5-972a3ccab0cd','c66a0377-8499-41b0-9957-8fe7a43a18b6','727e7150-4ade-4a25-870e-62af6ba50f52',N'Activa','2026-12-23T14:31:55.067'),
('6a6d3a49-c597-4cb9-bf21-976bbe47ff99','efb5229e-a95b-4a5d-b35d-27400d805862','d49a1f85-721d-479a-824a-791621b666be',N'Activa','2026-12-23T14:31:55.067'),
('5898b5d0-a31c-4639-9891-978edd3ed400','526e22ba-ac7c-402a-af04-0cde97f3e6c3','e3f1c60d-ce66-4b3b-acd5-ada29f18f9be',N'Activa','2026-12-23T14:31:55.067'),
('17a85a0a-345d-4822-97ea-97aae5c28153','42f9e2e2-b145-4be5-b5bd-d61d4f0f399c','c0050001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('d4d0fd95-95bb-4601-9ea4-97c5c4ed02f3','33628ca9-9227-4acb-a362-e3fa644f0b03','c0020001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('3d46a39e-ea3e-4822-93f0-97f651ea56d5','30335619-eb45-4e4d-8406-cb7506811ce0','1097e28c-4729-4809-ac8f-a231910e6426',N'Activa','2026-12-23T14:31:55.067'),
('fa55f9cd-57bd-481f-89ea-97fa29960b10','b0eaf055-f890-4d0c-9cca-acbb6d70bfcf','3e6d49fe-0082-43ca-b61a-663a984378b4',N'Activa','2026-12-23T14:31:55.067'),
('6233a44e-ebcc-4fdd-8da9-98208617218c','847d0c20-7f80-44ba-9328-3ad2578447ed','c0050001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('37d457a9-ed7d-425a-9112-982922f80036','c3f83ac4-3d04-46de-bc5d-fa8d8b7208b6','11f0882c-ae9a-4b64-928b-698e03f6433a',N'Activa','2026-12-23T14:31:55.067'),
('7fe10763-6419-4da1-9f10-9837a01c9543','0913bd68-707d-4a4f-9f4a-6b2544d57259','2bc336ec-7170-46bc-b6f4-94a6c856e8b4',N'Activa','2026-12-23T14:31:55.067'),
('5587be31-91a8-43cf-87d4-9838ee693905','74b39207-e54a-4645-a7db-f2f05b43155f','c0050001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('b2fbb5cc-d21c-4920-8808-9842ab21b2e8','b9c8f408-ef98-74fa-cdd8-b8b173be2af5','97b82d1d-0f0c-4793-b771-7cb801ba66b4',N'Activa','2026-12-23T14:31:55.067'),
('eab740f4-f4c5-48fa-9070-98561983f80a','b9c8f408-ef98-74fa-cdd8-b8b173be2af5','b0020001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('a1d85069-db16-42c7-8788-986f1e93b8fb','d9ce63ee-ffa6-4408-8225-04cb009cd34e','93318cda-351d-4196-a260-70e889d51276',N'Activa','2026-12-23T14:31:55.067'),
('66fca773-97cf-42cb-8b30-988d42cd9e22','8a06e765-4fce-400a-9aa2-dbef18dd8847','c0070001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('44d67d71-d30d-43a7-8756-98a0f014cd11','6b103a01-8a9d-e27a-e729-cd71157c2a97','b0020001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('b19af4f8-e45a-4dc9-9da8-98afb372e5ff','278b68bf-0f18-4110-b22d-7ad20f384957','1097e28c-4729-4809-ac8f-a231910e6426',N'Activa','2026-12-23T14:31:55.067'),
('38d4878a-1a85-42ee-8996-98b98ed6901a','3720420e-ed5f-4ae1-bcf8-6408da6039dd','c0050001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('bc15f817-2648-40a0-b242-98cd6ef4b3cd','91ffb70e-9cad-435c-9878-5a1c35bf239b','7149eb5b-d162-47d8-9ae1-c2ab22b26f48',N'Activa','2026-12-23T14:31:55.067'),
('6564791e-f95e-4cd1-8e90-98ffc4b59f4a','d3922825-5461-4360-952c-edb5e2aaea11','c0010001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('8b5051b7-acda-496b-87e0-990a1e0d708a','779cfc42-52a6-4d82-a7c9-195bd0ab5bee','ed8ac79e-9474-4b82-a478-2eb095b06b13',N'Activa','2026-12-23T14:31:55.067'),
('596dfd85-2525-4226-8b9f-990c843c9ffe','d46995f6-fcea-4b23-a251-9f6c7e2a6fcf','5bcadc37-9022-4108-b601-57347154ad27',N'Activa','2026-12-23T14:31:55.067'),
('b122b53e-7d17-436f-b6e8-99160d114781','e1b20322-a39a-4fad-b0d7-ce086fa2a887','c0060001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('2ca61add-5f2c-4d6e-981e-99283ca6d022','1cdb9514-7f11-41e7-a106-bb79d92c6d1e','a413e956-3d1a-4f79-9266-2fc4ab710082',N'Activa','2026-12-23T14:31:55.067'),
('d1082c5e-f83f-4fc6-bcd2-992bb6c76b29','e6f1671b-9d3e-43e7-b925-943ceff8bf02','c0070001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('fc27c0c8-066b-4027-ae57-992bebd54995','8ca69f6c-45b9-42a5-a629-e674089a02d2','c0050001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('e4f2721f-6945-449b-b491-994d29d631fb','4049963b-e25e-419b-9dd9-ac0f532f64c4','c0060001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('f7139931-6f41-46e8-bbf3-9968b9c18fb9','91ffb70e-9cad-435c-9878-5a1c35bf239b','4ccb4255-dcdf-448e-9985-10b1fa8b1a53',N'Activa','2026-12-23T14:31:55.067'),
('2068027f-f33a-40de-9b5b-999f270a8f5d','b73b4c2f-b91c-4aa5-8dbe-640c167c588f','647f012f-3ead-441a-b308-4a319d8b1dc8',N'Activa','2026-12-23T14:31:55.067'),
('fee3c992-23a2-4e4c-a66d-99a94d915ccf','ca6f1672-e348-cbbf-36cc-40dbf6a55051','46d0564c-f2e7-4e7c-a4ec-82321ff02861',N'Activa','2026-12-23T14:31:55.067'),
('7ae1685a-fd53-4dd3-b3a6-99c39cbbd791','bb49a37e-afc4-3a56-77cc-96370950c9a2','cddd8381-1d33-4f29-a9cc-cea3b0891478',N'Activa','2026-12-23T14:31:55.067'),
('5910e533-c8fe-4384-af32-99c93c0f7deb','490debb7-7ec5-d909-7c50-93ec9be61319','b0020001-0000-0000-0000-000000000012',N'Activa','2026-12-23T14:31:55.067'),
('90ceb51e-7106-426f-b6ea-99dbab1b82fc','526e22ba-ac7c-402a-af04-0cde97f3e6c3','2d4d339b-dd50-4e76-8d4c-b3f1154a506a',N'Activa','2026-12-23T14:31:55.067'),
('0fddd86a-b6df-4364-9a7b-99dfb62862ac','4a574336-3d5b-a24d-97e4-482a0a66bb7d','b0020001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('e60da87b-01f3-4133-bd96-99ff70a1fd10','60503d79-7b3d-4aa9-94a3-70cdad67c945','b83894c5-bfff-41c7-9312-7b0dd1dcd1af',N'Activa','2026-12-23T14:31:55.067'),
('d6310adb-29f9-4e2e-86c3-9a02f0d1650a','d3922825-5461-4360-952c-edb5e2aaea11','c0010001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('73c0e86a-949a-4416-8747-9a0a6356a341','c950d0e1-30dc-4f32-9407-b43a025c27be','cfd0ed0b-3753-4ce6-bb08-66d558019165',N'Activa','2026-12-23T14:31:55.067'),
('389c1cad-7158-435e-b1b1-9a2addffbf8c','e2159c4f-f102-46ab-8b86-7b2be751fe22','82df2b81-ce19-4760-b205-cf8abc114efe',N'Activa','2026-12-23T14:31:55.067'),
('1d9f73c6-3807-46ad-962c-9a31778d7074','5b1af946-a3e4-49e6-8c9b-b8acabdd093b','c0050001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('9be63519-f181-4e2f-8300-9a6eb6e04165','79e10497-d66d-445e-8528-67ab8b3f78f8','5e2a88c7-d4a1-495f-a3d2-482223350b2e',N'Activa','2026-12-23T14:31:55.067'),
('b3ff7403-fdb1-4add-a14c-9a710ed5b972','e13e1e19-1b1b-40ae-a659-e89301793f97','c0070001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('b58ec03c-b8d7-43f2-af4c-9a8aae0482cc','0cd7e5c4-2ebe-4025-9406-5c943c66817f','c0050001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('9c9322f3-8db9-4088-bed7-9a8e95d2038a','4a574336-3d5b-a24d-97e4-482a0a66bb7d','e5a0a915-443c-423a-8a54-2d0c16efaacc',N'Activa','2026-12-23T14:31:55.067'),
('cfb27f9a-ae83-48bf-b304-9aa36663f7bc','44c1e2ca-5dab-43e9-913e-b41a867c1337','20343bcb-78f9-4151-923d-56049f795e32',N'Activa','2026-12-23T14:31:55.067'),
('3c6b8eed-3120-4d90-86eb-9abd54f65bef','8ca69f6c-45b9-42a5-a629-e674089a02d2','c6f17af2-5e99-4d7a-bdeb-688f0e28536a',N'Activa','2026-12-23T14:31:55.067'),
('9963c378-3770-40f6-8a8f-9acdff4ad12a','fde1bc01-2694-4f96-844f-c1f16d238b85','74007985-7ffe-4d00-99a0-999d3129f69d',N'Activa','2026-12-23T14:31:55.067'),
('94009103-1bee-446e-b8b5-9adcd0a4e04d','3c35ac6e-af41-4273-a7c5-1a4a9ede2340','c0020001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('32f0ad62-b643-478c-8b32-9aeb671a466c','8ca69f6c-45b9-42a5-a629-e674089a02d2','c0050001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('a38c76c0-6b38-4263-9e3c-9b12fc3e86a1','46a8dd16-8b84-405c-821f-379080ced578','c0010001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('b1b8be10-d1ee-48f6-8df1-9b14741b0428','80342c16-ff45-4a9b-91f2-b0bbcf82afcf','c0010001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('775c6774-375c-4667-8444-9b586b9a0468','adcd8088-ff8c-44a3-8858-ab4bd702d222','a25bf876-cb5d-4f56-9033-1abc8b196c46',N'Activa','2026-12-23T14:31:55.067'),
('58328d9d-5703-4c7d-a86a-9b7d73c85f81','2d780848-6cf2-41a3-adf6-389d65c3fb9a','88bc2a18-6331-4545-adc5-5083fb7b86ec',N'Activa','2026-12-23T14:31:55.067'),
('d7ebdbf2-1fee-4418-9baf-9b809668a941','8ca69f6c-45b9-42a5-a629-e674089a02d2','3a2da7be-802e-4514-bb1f-bcc4b95b03f3',N'Activa','2026-12-23T14:31:55.067'),
('2d2a1aaf-383f-49a0-9aaa-9b9202ffaf74','fe1a8dfb-1962-473e-8247-27434eb3ba23','c0030001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('774b937a-ddad-4db9-b3d7-9b94dab40425','b9c8f408-ef98-74fa-cdd8-b8b173be2af5','b0020001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('00ca640d-760c-460b-a9cc-9b9ec32d1dc7','c179322d-6ffd-465d-8fb3-3a49d7da0022','379f69cd-2430-466d-b239-b170dd160c40',N'Activa','2026-12-23T14:31:55.067'),
('43bc7b09-f380-41a9-bfeb-9bad5ff420d4','c66a0377-8499-41b0-9957-8fe7a43a18b6','c0020001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('330b9dd5-9ae1-492d-b40e-9bd42fed36d3','6b103a01-8a9d-e27a-e729-cd71157c2a97','530f726e-2565-4eed-8960-126a26c9f44b',N'Activa','2026-12-23T14:31:55.067'),
('e0e4fce6-2541-4765-be79-9bd6fc8c06e8','c950d0e1-30dc-4f32-9407-b43a025c27be','cbec1b80-bc8c-4f4d-889a-02ffa985d5ab',N'Activa','2026-12-23T14:31:55.067'),
('f3a2244c-0bb0-439f-a743-9bea02b8d358','e13e1e19-1b1b-40ae-a659-e89301793f97','2616b206-787a-4a53-9a13-85001582c72e',N'Activa','2026-12-23T14:31:55.067'),
('be450134-6115-43b5-b8fe-9bf379472314','e1b20322-a39a-4fad-b0d7-ce086fa2a887','88939ecd-7b36-4815-9a1d-f87d805c3236',N'Activa','2026-12-23T14:31:55.067'),
('f5f4a560-eeb6-44ba-a4a2-9bf46a5835b7','220deab1-ebd8-4024-9921-2658c894201f','15e92930-bebc-4a64-aad3-0c93a962f64f',N'Activa','2026-12-23T14:31:55.067'),
('ff0be9d2-0b0c-45b1-9b70-9c06438eb9f3','3720420e-ed5f-4ae1-bcf8-6408da6039dd','c0050001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('46bf6d31-53bd-4c7b-9499-9c146ed38462','2d780848-6cf2-41a3-adf6-389d65c3fb9a','eee1ed4d-43d6-4df8-af52-138e5ca46957',N'Activa','2026-12-23T14:31:55.067'),
('35d31735-b279-43d9-8914-9c16992a5d9b','0daebe7f-43ee-444b-8465-c78414dadf07','90bf7d17-4abe-4250-8aae-6a4cfbe04288',N'Activa','2026-12-23T14:31:55.067'),
('f0c6a0ec-87e5-4576-9312-9c278cda38b9','b73b4c2f-b91c-4aa5-8dbe-640c167c588f','5c0eef9c-f526-4fcb-a3cc-3c035506ed80',N'Activa','2026-12-23T14:31:55.067'),
('dc36075a-af7a-4908-af16-9c508cd1cb9f','0cd7e5c4-2ebe-4025-9406-5c943c66817f','c0050001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('a857765a-2f3a-4463-8815-9c5851da7598','cedacf6a-70a6-48b5-a327-061d3282659c','cc7d66c5-57cf-467e-9ea8-a2f584b13a4c',N'Activa','2026-12-23T14:31:55.067'),
('d597833d-6103-48fc-9dba-9c74abb859cc','5960d6df-7dfa-4da7-8689-37504d62d1e2','226be970-e50f-4c50-b257-359d92b49767',N'Activa','2026-12-23T14:31:55.067'),
('1b1a41f3-ac8e-41d8-bb07-9c76db460b99','581b7b13-adfe-4482-ad61-2f6be6583548','43e3a386-c6ee-4362-b059-25a64e6a0822',N'Activa','2026-12-23T14:31:55.067'),
('8b067a9c-3b62-41b1-b116-9ca3cec3899b','17b5401d-f890-4dae-92b6-d46ca38a4acf','c0020001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('aa2d32ca-56fc-4cfe-b1b8-9ca513c8b9fe','af2ae2a7-52b1-4c96-9471-b32c9daa480a','f8fec645-a22b-4e54-98e7-cb713d0e194c',N'Activa','2026-12-23T14:31:55.067'),
('2e43783b-a808-4383-bf62-9cab0285891a','aa3e2733-664b-4114-be12-879dd786f0cd','c0060001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('0927ee6b-508b-4a53-8eb8-9cc4015125ec','60e51452-d234-47de-a202-5ca2d19556c4','1097e28c-4729-4809-ac8f-a231910e6426',N'Activa','2026-12-23T14:31:55.067'),
('e9843c30-33cd-4ef9-b677-9cc467478ada','5960d6df-7dfa-4da7-8689-37504d62d1e2','5bcadc37-9022-4108-b601-57347154ad27',N'Activa','2026-12-23T14:31:55.067'),
('e5c8d1e7-d059-481a-8eb9-9cc98c7d3404','1cdb9514-7f11-41e7-a106-bb79d92c6d1e','2bc336ec-7170-46bc-b6f4-94a6c856e8b4',N'Activa','2026-12-23T14:31:55.067'),
('6328f0d3-9b5d-43bf-aaec-9cd67803b26f','54b5e538-8ef1-43f2-bc0b-7084ef3461d7','c0070001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('2871dc60-dbba-4118-94e8-9cd704d050b9','278b68bf-0f18-4110-b22d-7ad20f384957','5c0eef9c-f526-4fcb-a3cc-3c035506ed80',N'Activa','2026-12-23T14:31:55.067'),
('9b107ef4-031a-4dec-93a7-9cdc716dfea2','fde1bc01-2694-4f96-844f-c1f16d238b85','c0030001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('8b996e7d-003d-48f6-b26c-9ce4d6892965','4a574336-3d5b-a24d-97e4-482a0a66bb7d','b0020001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('ed773870-1cf8-4680-aa09-9ce8a5dff0c4','b77f87d6-9002-4d09-81e6-047ec8b659fc','c0070001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('0d73d1c3-782c-4a8f-a23e-9ceae98cc06d','d7a297f3-4359-4431-a13b-2fedce35768a','c0020001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('3d7e594d-f647-4960-b539-9cf1bbb58f0c','252109c1-9e48-457f-bcea-92360ad760b8','c0030001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('bf42667c-14f1-4f6d-bacf-9d0d7bdf7c17','2d780848-6cf2-41a3-adf6-389d65c3fb9a','dbe34262-771a-4807-a417-0657eb66fd6b',N'Activa','2026-12-23T14:31:55.067'),
('613d322a-e5d8-49ac-b157-9d0dee73c539','96ad81a0-22b8-4012-8352-34c8e1f73f0a','c0030001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('6ec55eda-d3b4-4ddd-9bef-9d1518f45294','b73b4c2f-b91c-4aa5-8dbe-640c167c588f','68c832ad-5d21-44a3-9fe2-d736327cc76e',N'Activa','2026-12-23T14:31:55.067'),
('a8e006a5-a6f5-4950-9453-9d224d7dad22','278b68bf-0f18-4110-b22d-7ad20f384957','544c8345-e987-4a3e-86f2-2cfec9091061',N'Activa','2026-12-23T14:31:55.067'),
('eb752a1e-6a91-453c-8a20-9d27809bfc88','c58347d2-3e81-4ba8-b0ae-c2061e938663','24dfceb4-516d-4929-b263-0c1b62a9275b',N'Activa','2026-12-23T14:31:55.067'),
('bc4d013b-eb23-41cb-802f-9d3568710d00','371f1267-41bd-4667-8f52-7589b6f3c8f5','c0060001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('139c65ba-0092-464e-a65c-9d73f3175868','61abf283-884b-43de-b64c-6c3d8577828a','c0060001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('8ac10bc9-4a30-45cc-b0c0-9d7ec81452b4','aa3e2733-664b-4114-be12-879dd786f0cd','6f34fe27-3a93-4693-b2ae-489b5633902b',N'Activa','2026-12-23T14:31:55.067'),
('ef0ab6ac-edb4-4b62-bba0-9d81bae7a38b','1777ce92-7fda-1005-8a15-544fe948adac','b0020001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('0d31ccf1-b348-47c4-9f61-9d8640f65ac3','b73b4c2f-b91c-4aa5-8dbe-640c167c588f','6f34fe27-3a93-4693-b2ae-489b5633902b',N'Activa','2026-12-23T14:31:55.067'),
('66d426ec-0adc-4010-992b-9d989d804241','e2159c4f-f102-46ab-8b86-7b2be751fe22','c0020001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('54e4066f-5e4a-44be-9dd4-9d9a2f26e4ab','d46995f6-fcea-4b23-a251-9f6c7e2a6fcf','c275b606-b8f9-4484-8485-800f214fd1f6',N'Activa','2026-12-23T14:31:55.067'),
('f1532a52-69aa-4caf-921b-9da3ad176e93','371f1267-41bd-4667-8f52-7589b6f3c8f5','c0060001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('a9dc8420-f7a4-4866-a573-9da94137c5f1','b2e7a95f-2f08-4e81-ab75-8eb1577676ae','a25bf876-cb5d-4f56-9033-1abc8b196c46',N'Activa','2026-12-23T14:31:55.067'),
('bd804c11-f3c3-4780-a16d-9dae11eede12','e1b20322-a39a-4fad-b0d7-ce086fa2a887','6f34fe27-3a93-4693-b2ae-489b5633902b',N'Activa','2026-12-23T14:31:55.067'),
('72e38878-5d4d-4ccb-a71b-9dcd1683195d','a8d88bdb-8ca5-4ae8-a870-52b24ada1158','5bcadc37-9022-4108-b601-57347154ad27',N'Activa','2026-12-23T14:31:55.067'),
('d19fffc7-2879-4093-b3da-9ddf371b7c27','5b1af946-a3e4-49e6-8c9b-b8acabdd093b','c0050001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('a96e5690-eabc-4769-bc17-9df97472f34f','a85a8f6f-6b38-9728-0499-34af212a08cf','b0020001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('7fee3f28-2da8-4d8b-a684-9dfd559025ab','41d2a329-2e96-4a9b-857a-0eef24fb9858','ede33b1c-a357-4dc5-b6cd-8620e7a11ece',N'Activa','2026-12-23T14:31:55.067'),
('bbdbb0df-d355-48b0-857f-9e155c007e47','5b1af946-a3e4-49e6-8c9b-b8acabdd093b','e3f1c60d-ce66-4b3b-acd5-ada29f18f9be',N'Activa','2026-12-23T14:31:55.067'),
('620212ad-2026-4df3-8e71-9e56a8088768','4da6fc7b-fd6f-12d7-5440-027c2aeec1b3','6bc49248-b494-4ac5-bcad-6d74418343d5',N'Activa','2026-12-23T14:31:55.067'),
('71a3d2ba-d6cf-4c48-bc1f-9e627f4d75a7','80342c16-ff45-4a9b-91f2-b0bbcf82afcf','1029af25-c609-4403-ab01-1bdd6173a2f6',N'Activa','2026-12-23T14:31:55.067'),
('dec7059b-6d58-4304-88f7-9e653198fc8d','b73b4c2f-b91c-4aa5-8dbe-640c167c588f','c0060001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('a5805827-a0df-495d-88e3-9e6be6784a01','2452516d-5d24-4d9d-8299-ed8b2ab6fe86','dbe34262-771a-4807-a417-0657eb66fd6b',N'Activa','2026-12-23T14:31:55.067'),
('82be71fc-9886-40b3-9008-9e7049b8f337','42f9e2e2-b145-4be5-b5bd-d61d4f0f399c','c0050001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('5c8479bb-a843-40fc-94a8-9e9622b6e404','4da6fc7b-fd6f-12d7-5440-027c2aeec1b3','b0020001-0000-0000-0000-000000000009',N'Activa','2026-12-23T14:31:55.067'),
('dddda2e8-1893-4799-b8b0-9ebacc84b0fc','ca6f1672-e348-cbbf-36cc-40dbf6a55051','b0020001-0000-0000-0000-000000000009',N'Activa','2026-12-23T14:31:55.067'),
('0367ff93-d14e-4b71-b270-9ee77e82d79c','96ad81a0-22b8-4012-8352-34c8e1f73f0a','a779321a-f271-430e-bb60-dfbefa94bd02',N'Activa','2026-12-23T14:31:55.067'),
('9c352e5b-c28e-489a-a179-9f0ba5eaa845','51040a8b-c8cf-f38c-4c50-d458b3084edc','11c6d13f-c619-4df0-97c7-a27532223fb7',N'Activa','2026-12-23T14:31:55.067'),
('757ef2c3-332d-4b89-8a93-9f189dbdf532','51040a8b-c8cf-f38c-4c50-d458b3084edc','530f726e-2565-4eed-8960-126a26c9f44b',N'Activa','2026-12-23T14:31:55.067'),
('fa1e9d61-4d6d-4e31-b8b1-9f26a5b62980','5960d6df-7dfa-4da7-8689-37504d62d1e2','c0020001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('8ee51325-f8c7-4843-8aea-9f2b871f8b34','581b7b13-adfe-4482-ad61-2f6be6583548','f09983ca-abdd-496f-8b8a-973eabcb9a6e',N'Activa','2026-12-23T14:31:55.067'),
('4e40566a-e749-43d2-9bc4-9f3f6fd1b7e3','d46995f6-fcea-4b23-a251-9f6c7e2a6fcf','5b1b8234-ec00-49cf-88e7-b97e333b7506',N'Activa','2026-12-23T14:31:55.067'),
('85848574-db43-460f-92d8-9f47165a7486','3ffc4e6f-0485-4fa4-9aec-2acd9fddcfa9','c0070001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('80219de0-2f16-47b6-82f2-9f47f6cb82df','4da6fc7b-fd6f-12d7-5440-027c2aeec1b3','b0020001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('d147d0c8-b77c-4a4e-ad10-9f55151da822','af2ae2a7-52b1-4c96-9471-b32c9daa480a','c0060001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('31f72d38-86a1-482e-8749-9f6666bd138f','7926db74-3b17-4521-a553-3590e5488988','aa3bbf8b-17f4-45db-90d4-97c93cdbda57',N'Activa','2026-12-23T14:31:55.067'),
('0ece9b5a-939b-41f4-a4d9-9f745efff293','8ca69f6c-45b9-42a5-a629-e674089a02d2','23044873-faff-4710-aa90-a36099ade0ff',N'Activa','2026-12-23T14:31:55.067'),
('3a5167df-c5fa-4ff1-ad86-9f8c2e983004','847d0c20-7f80-44ba-9328-3ad2578447ed','e3be6bff-a54c-4d8a-8496-ea02773dd551',N'Activa','2026-12-23T14:31:55.067'),
('ee0418a9-6a5c-44fe-bb2c-9faaeee759a6','af2ae2a7-52b1-4c96-9471-b32c9daa480a','6f34fe27-3a93-4693-b2ae-489b5633902b',N'Activa','2026-12-23T14:31:55.067'),
('7e16ff93-fe18-4568-811d-9fc345d0a589','278b68bf-0f18-4110-b22d-7ad20f384957','c0060001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('3ce93540-b604-4e90-a952-9fca30785e3f','78da8455-79d6-4f7b-8d45-c0e0947e0fea','21b2d80d-98ca-4ea3-8d86-b36272a12f95',N'Activa','2026-12-23T14:31:55.067'),
('ac18eed0-534a-4a0e-bbf7-9fd501b251a0','d897f1b8-a9ef-487a-8a3a-0f5316e203a9','f09983ca-abdd-496f-8b8a-973eabcb9a6e',N'Activa','2026-12-23T14:31:55.067'),
('b65b11e1-ff7f-41d5-9581-9fe42a01b70b','b2e7a95f-2f08-4e81-ab75-8eb1577676ae','5fb05b53-efbe-431c-b530-a2ef778d0840',N'Activa','2026-12-23T14:31:55.067'),
('a0d203e9-dc69-4077-9cd4-9fff0b64ec40','46a8dd16-8b84-405c-821f-379080ced578','a352a788-b8b6-4057-b72d-797883f2f349',N'Activa','2026-12-23T14:31:55.067'),
('4f450d23-4f18-4901-93ce-a020c66a98a2','46a8dd16-8b84-405c-821f-379080ced578','ede33b1c-a357-4dc5-b6cd-8620e7a11ece',N'Activa','2026-12-23T14:31:55.067'),
('70053ada-8f4e-4d42-aa41-a036a85ea0fe','51040a8b-c8cf-f38c-4c50-d458b3084edc','46d0564c-f2e7-4e7c-a4ec-82321ff02861',N'Activa','2026-12-23T14:31:55.067'),
('c7fc65d0-44d7-4779-bcb0-a048cfdbd12a','e2159c4f-f102-46ab-8b86-7b2be751fe22','c0020001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('9991fbd0-5ab5-46a7-9293-a054520d7cd6','4da6fc7b-fd6f-12d7-5440-027c2aeec1b3','b0020001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('c23ef4f3-f20c-40a6-89b7-a08e16fcaf9c','80342c16-ff45-4a9b-91f2-b0bbcf82afcf','c0010001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('d6d963c2-01f0-4134-a1c3-a09289289fa7','8a06e765-4fce-400a-9aa2-dbef18dd8847','a25bf876-cb5d-4f56-9033-1abc8b196c46',N'Activa','2026-12-23T14:31:55.067')
;
INSERT INTO [aca].[Matriculas] ([Id],[EstudianteId],[SeccionId],[Estado],[FechaMatriculaUtc]) VALUES
('8dfd72e4-39b9-4556-bb03-a0c94ff136a6','51d2bb5b-ed91-e4f9-3e03-9a387c8481db','b0020001-0000-0000-0000-000000000012',N'Activa','2026-12-23T14:31:55.067'),
('e5af027a-c54d-4ae3-b44b-a0d7d6f92e62','1831e58c-19f7-45f1-9ca0-93b1f128295d','1a55ff35-85e6-4ba1-b17c-90bdd8c1453d',N'Activa','2026-12-23T14:31:55.067'),
('6e436631-b677-480d-b68b-a113fa3bc5ae','42f9e2e2-b145-4be5-b5bd-d61d4f0f399c','23044873-faff-4710-aa90-a36099ade0ff',N'Activa','2026-12-23T14:31:55.067'),
('d0131d89-0931-4796-a255-a12200631217','b2e7a95f-2f08-4e81-ab75-8eb1577676ae','cbec1b80-bc8c-4f4d-889a-02ffa985d5ab',N'Activa','2026-12-23T14:31:55.067'),
('89ead197-1c38-4db8-aa78-a127d3f679f9','ce37ed95-3be9-4eec-92e9-a03933f8d4e0','1a55ff35-85e6-4ba1-b17c-90bdd8c1453d',N'Activa','2026-12-23T14:31:55.067'),
('e234e11a-b788-403d-bfcd-a127f76e7c5b','1fd06cf4-1dfa-430c-b8bf-2201519277cb','c0050001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('b4ee5d73-4eb4-4d1c-a273-a13510c3a35e','ebc402ac-10a6-4989-9f39-abad2be683c5','dbe34262-771a-4807-a417-0657eb66fd6b',N'Activa','2026-12-23T14:31:55.067'),
('1de40652-90b3-4df4-ac85-a13eb8993014','1fd06cf4-1dfa-430c-b8bf-2201519277cb','c6f17af2-5e99-4d7a-bdeb-688f0e28536a',N'Activa','2026-12-23T14:31:55.067'),
('ff55170e-049d-4316-9897-a14c239878e7','2f301a64-a908-40dc-a7c2-da9c0463262e','f2f4f83e-e8df-40db-a6f1-f45c775f3641',N'Activa','2026-12-23T14:31:55.067'),
('74c3d27d-7445-4c2b-af70-a188d06a72e0','220deab1-ebd8-4024-9921-2658c894201f','c0030001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('68251262-7666-4c77-8ef0-a19206652cb7','0dc7865a-b3cb-4915-b952-edff4cae9e24','82df2b81-ce19-4760-b205-cf8abc114efe',N'Activa','2026-12-23T14:31:55.067'),
('ebe21392-e1ad-486f-b3db-a1ab8ba148f3','c3f83ac4-3d04-46de-bc5d-fa8d8b7208b6','1a55ff35-85e6-4ba1-b17c-90bdd8c1453d',N'Activa','2026-12-23T14:31:55.067'),
('fa7d537a-f51b-4fac-9553-a1b208aef7c8','7b5711cd-4ed5-4c6f-b328-ed0b29c22b41','7063542d-09c9-4528-9321-d440971992f7',N'Activa','2026-12-23T14:31:55.067'),
('1402c349-9404-46dd-b674-a1d8b8884e33','c66a0377-8499-41b0-9957-8fe7a43a18b6','5b1b8234-ec00-49cf-88e7-b97e333b7506',N'Activa','2026-12-23T14:31:55.067'),
('03a5427a-05c6-4f79-9abb-a1eb1340d3dc','fde1bc01-2694-4f96-844f-c1f16d238b85','c0030001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('45d0078f-956a-4f94-8ad1-a1fa70eb6c4e','f32b447b-e34e-0b56-fccc-e70e86ae614c','b0020001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('bb8034ec-975e-42a9-ae96-a1fd1539f50f','3758fa65-27eb-4700-bd01-5ee280816fc8','10fe18b5-5671-40f3-bf06-3d6f3a0a1f2d',N'Activa','2026-12-23T14:31:55.067'),
('810a05d6-3d64-4dda-9d2f-a2085693292c','1831e58c-19f7-45f1-9ca0-93b1f128295d','d49a1f85-721d-479a-824a-791621b666be',N'Activa','2026-12-23T14:31:55.067'),
('e08e5944-9b18-47b0-b7a6-a20f6956cbbf','4911ca6e-cf97-4970-9117-9d9ce5a06866','c0060001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('dd5aed2e-5fc1-4e4f-88e5-a225deb24018','220deab1-ebd8-4024-9921-2658c894201f','c0030001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('9caf1c2f-df63-47f6-8a10-a26a9c0969ff','a43e08e6-42e1-457c-989d-eb3ade465e1e','c0050001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('a8ecefdb-c9d1-4064-8e9b-a27396b77b28','2f301a64-a908-40dc-a7c2-da9c0463262e','7efd5919-8184-4103-89b1-f339f585809e',N'Activa','2026-12-23T14:31:55.067'),
('b7adc0be-c75c-4d95-acf3-a2817582cc34','4f51d84e-cea7-49a3-8738-7acc694f5811','c0010001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('9728026f-b5e4-458d-bcf1-a28f1ad03535','78da8455-79d6-4f7b-8d45-c0e0947e0fea','c0050001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('7ec09e36-9bf5-4511-9031-a292b2e449cb','ce37ed95-3be9-4eec-92e9-a03933f8d4e0','15e92930-bebc-4a64-aad3-0c93a962f64f',N'Activa','2026-12-23T14:31:55.067'),
('fbc48e9c-664e-4ee2-8a8e-a299259ff2fe','1d2311a0-4aa2-4329-8620-a6a523c95031','eee1ed4d-43d6-4df8-af52-138e5ca46957',N'Activa','2026-12-23T14:31:55.067'),
('dde4e72c-899d-40be-a8de-a2a747010dce','1831e58c-19f7-45f1-9ca0-93b1f128295d','c0030001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('e76066fc-cedf-4636-bcb3-a2b08207169d','7b5711cd-4ed5-4c6f-b328-ed0b29c22b41','c0070001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('5e98437b-29e5-4ae1-b403-a2b788cf4ff4','46a8dd16-8b84-405c-821f-379080ced578','c0010001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('52a4d3b3-e9f6-418d-a838-a2ccc9a2557c','6bd30820-7f2c-7ad5-12c1-612676b9d7b8','1989f07c-aef2-4eda-b98a-7562984acb46',N'Activa','2026-12-23T14:31:55.067'),
('2e82eaca-4f0b-41dd-96ea-a2ebc23396d4','c179322d-6ffd-465d-8fb3-3a49d7da0022','e3f1c60d-ce66-4b3b-acd5-ada29f18f9be',N'Activa','2026-12-23T14:31:55.067'),
('81dcaf88-bb21-4e8b-b317-a31678c4c637','e6f1671b-9d3e-43e7-b925-943ceff8bf02','3e6d49fe-0082-43ca-b61a-663a984378b4',N'Activa','2026-12-23T14:31:55.067'),
('b05b19ac-13e3-4eb7-92af-a318e74d4858','d9ce63ee-ffa6-4408-8225-04cb009cd34e','b83894c5-bfff-41c7-9312-7b0dd1dcd1af',N'Activa','2026-12-23T14:31:55.067'),
('dad5d92b-d64f-4b46-8a77-a324602e4450','676d15ee-52e5-fa34-1e4c-22defa78de46','819c09ad-402a-43b6-8175-879c0049ba19',N'Activa','2026-12-23T14:31:55.067'),
('9b14682a-f5e5-4eba-a0f4-a3290fa71132','581b7b13-adfe-4482-ad61-2f6be6583548','c0030001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('bf9d17a8-04ee-4fe8-80e7-a32ad97c0092','75275d84-b8d7-dc53-e746-568e12d291d0','c0030001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('fd9cee81-c2a8-46f1-b589-a33066e2383d','b9c8f408-ef98-74fa-cdd8-b8b173be2af5','b0020001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('6d4c0689-c273-45ab-8594-a3329d77a2f8','54b5e538-8ef1-43f2-bc0b-7084ef3461d7','ca72516a-3035-4272-8452-5c0704712b0d',N'Activa','2026-12-23T14:31:55.067'),
('222db763-2840-4c45-96a9-a33f4f35c1c6','cfaa697f-a1cc-e739-5ff3-d0b1adbfff3a','46d0564c-f2e7-4e7c-a4ec-82321ff02861',N'Activa','2026-12-23T14:31:55.067'),
('fcd7bc72-8741-499c-986b-a35b8f160de4','ebc402ac-10a6-4989-9f39-abad2be683c5','c0010001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('479c25dd-a76c-459b-aa1a-a363dc6e6caf','5960d6df-7dfa-4da7-8689-37504d62d1e2','a413e956-3d1a-4f79-9266-2fc4ab710082',N'Activa','2026-12-23T14:31:55.067'),
('747d6272-6038-4594-be71-a3a7d9169d5b','246eafe2-239f-460f-a079-9b600e55b96f','dbe34262-771a-4807-a417-0657eb66fd6b',N'Activa','2026-12-23T14:31:55.067'),
('4886f137-e1ef-4826-b759-a406e25cd93d','6fba10b1-3bc8-480a-9a3e-d78c3927e1b3','5c0eef9c-f526-4fcb-a3cc-3c035506ed80',N'Activa','2026-12-23T14:31:55.067'),
('5f6b8c6c-d901-476e-8f59-a41837d80d27','bf939368-3eef-4041-88dd-a88a84f83591','c0060001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('cf65b916-8b53-40bc-81a1-a425a0b430fa','ebc402ac-10a6-4989-9f39-abad2be683c5','c0010001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('e522c6bd-4ca5-4408-ad98-a43328645f05','1fd06cf4-1dfa-430c-b8bf-2201519277cb','c0050001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('8a61ffb5-c8f3-4bea-9f9a-a4423dcccb08','2f301a64-a908-40dc-a7c2-da9c0463262e','20418072-c776-4d01-b316-7460b6b42ee8',N'Activa','2026-12-23T14:31:55.067'),
('36796de2-37ba-4172-86dd-a4493230a880','0913bd68-707d-4a4f-9f4a-6b2544d57259','dc169575-5827-4609-9916-87fe7e632ade',N'Activa','2026-12-23T14:31:55.067'),
('64c3bc24-2d73-4080-80d1-a44ce613e5d2','252109c1-9e48-457f-bcea-92360ad760b8','c0030001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('3ff8337f-fa89-4a2e-81a0-a4520261bca5','f32b447b-e34e-0b56-fccc-e70e86ae614c','b0020001-0000-0000-0000-000000000010',N'Activa','2026-12-23T14:31:55.067'),
('acaa3d19-c73c-4a5b-9fbe-a4596b5d57d5','f32b447b-e34e-0b56-fccc-e70e86ae614c','b0020001-0000-0000-0000-000000000012',N'Activa','2026-12-23T14:31:55.067'),
('c1c511b7-7cf7-4d92-a3b8-a4716e2e46e6','dbffeaf0-c489-4f40-b502-e6d2ec4b815d','c0030001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('cbbe59c3-0277-40a9-af1e-a4c941682110','5960d6df-7dfa-4da7-8689-37504d62d1e2','c0020001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('913f10d8-1b5a-4a01-8fa4-a4d255133100','efb5229e-a95b-4a5d-b35d-27400d805862','c0030001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('2cfdbef9-9e15-49bc-9de9-a4daa3481ec9','0913bd68-707d-4a4f-9f4a-6b2544d57259','07c0ac10-5fa8-40e9-ab54-ff30892836b2',N'Activa','2026-12-23T14:31:55.067'),
('3066a736-b9b3-472e-a5e3-a51f101da4ef','52341011-2a40-c95e-de6a-13b36a955f9c','e5a0a915-443c-423a-8a54-2d0c16efaacc',N'Activa','2026-12-23T14:31:55.067'),
('1bef96da-ba63-403b-b4ba-a5244f991d2e','d3922825-5461-4360-952c-edb5e2aaea11','ede33b1c-a357-4dc5-b6cd-8620e7a11ece',N'Activa','2026-12-23T14:31:55.067'),
('af7cb96e-55bd-4bab-862b-a528d7d9acc1','90680a89-6c06-4459-b22d-c241a15c292d','a352a788-b8b6-4057-b72d-797883f2f349',N'Activa','2026-12-23T14:31:55.067'),
('800b31be-3a12-4841-94de-a54b6ada8ff6','a43e08e6-42e1-457c-989d-eb3ade465e1e','21b2d80d-98ca-4ea3-8d86-b36272a12f95',N'Activa','2026-12-23T14:31:55.067'),
('d87c78e5-cf2a-4edd-93a6-a553518b59ed','ca6f1672-e348-cbbf-36cc-40dbf6a55051','b0020001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('268ee633-188f-4790-8349-a576eca8524c','581b7b13-adfe-4482-ad61-2f6be6583548','aa3bbf8b-17f4-45db-90d4-97c93cdbda57',N'Activa','2026-12-23T14:31:55.067'),
('369c1af3-5565-4e54-bade-a59188e7e1f9','c3f83ac4-3d04-46de-bc5d-fa8d8b7208b6','f09983ca-abdd-496f-8b8a-973eabcb9a6e',N'Activa','2026-12-23T14:31:55.067'),
('20c19f4a-9728-4f2b-8984-a59d68e9d5dd','44c1e2ca-5dab-43e9-913e-b41a867c1337','c0050001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('bca31b4a-2a76-4946-a334-a5b0f5bbf579','d3922825-5461-4360-952c-edb5e2aaea11','c0010001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('e7b7ef11-845c-47bb-9163-a5ea0eb56846','acc0b633-c1a2-4b58-8f0b-1b1a5ec420c3','eee1ed4d-43d6-4df8-af52-138e5ca46957',N'Activa','2026-12-23T14:31:55.067'),
('1bf39b7a-5492-43eb-9dee-a5f4dd8ba9df','dbffeaf0-c489-4f40-b502-e6d2ec4b815d','c0030001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('373e5ed5-edaa-4043-8b1c-a5f793dda352','cc030b92-9c8b-4e29-93fc-bc495b06447e','b83894c5-bfff-41c7-9312-7b0dd1dcd1af',N'Activa','2026-12-23T14:31:55.067'),
('85ed7540-8750-424a-abaa-a604477e3766','1fd06cf4-1dfa-430c-b8bf-2201519277cb','23044873-faff-4710-aa90-a36099ade0ff',N'Activa','2026-12-23T14:31:55.067'),
('f26df41c-63e4-4ae2-b067-a634776cddcc','adcd8088-ff8c-44a3-8858-ab4bd702d222','7063542d-09c9-4528-9321-d440971992f7',N'Activa','2026-12-23T14:31:55.067'),
('18fdda14-85e4-4a60-a25b-a63be0d3e89b','6bd30820-7f2c-7ad5-12c1-612676b9d7b8','cddd8381-1d33-4f29-a9cc-cea3b0891478',N'Activa','2026-12-23T14:31:55.067'),
('85fdcade-09d4-40f5-b9df-a6792994a69b','91ffb70e-9cad-435c-9878-5a1c35bf239b','4dae1257-b9e6-4b87-ac22-bbf2efae0aa6',N'Activa','2026-12-23T14:31:55.067'),
('6c522c4e-c4ae-4376-9b8a-a695ec2b82f8','dbffeaf0-c489-4f40-b502-e6d2ec4b815d','c0030001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('b56e85a3-f5ca-4eef-9d5f-a6ab2699b533','0dc7865a-b3cb-4915-b952-edff4cae9e24','c0020001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('f51ff6a6-811a-4b85-bb27-a6b948de6ce1','52f8e7c5-3242-43cf-ba10-ac3c2ab33f33','c0010001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('1bf4b931-0b67-4d6c-be6d-a6bfbb0ffde4','51040a8b-c8cf-f38c-4c50-d458b3084edc','97b82d1d-0f0c-4793-b771-7cb801ba66b4',N'Activa','2026-12-23T14:31:55.067'),
('6be2b5b3-19c0-4a5d-979a-a6dc8ec5d8b0','7926db74-3b17-4521-a553-3590e5488988','c0030001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('7351e5aa-b3f2-47af-89fd-a72b854341da','17b5401d-f890-4dae-92b6-d46ca38a4acf','07c0ac10-5fa8-40e9-ab54-ff30892836b2',N'Activa','2026-12-23T14:31:55.067'),
('05182f0a-03e1-4811-b747-a72cc5c8952f','8a06e765-4fce-400a-9aa2-dbef18dd8847','7063542d-09c9-4528-9321-d440971992f7',N'Activa','2026-12-23T14:31:55.067'),
('a101250e-99bf-4c58-bac8-a73a9e457dac','a85a8f6f-6b38-9728-0499-34af212a08cf','b0020001-0000-0000-0000-000000000011',N'Activa','2026-12-23T14:31:55.067'),
('f1dd607b-077d-48cd-896f-a744ebf72f52','dcb01fc2-513e-43f5-b800-42a8abcec769','10fe18b5-5671-40f3-bf06-3d6f3a0a1f2d',N'Activa','2026-12-23T14:31:55.067'),
('73db2769-8625-413f-8ae9-a74fba3efdc8','b2e7a95f-2f08-4e81-ab75-8eb1577676ae','c0070001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('8211a320-ca53-4c9b-bd8e-a7550654bd2c','ce37ed95-3be9-4eec-92e9-a03933f8d4e0','5d82dee9-7dcc-4376-a433-c7754bba9df8',N'Activa','2026-12-23T14:31:55.067'),
('4fc0eab6-cff4-4f07-8b03-a76f2c3b2e07','1fd06cf4-1dfa-430c-b8bf-2201519277cb','2d4d339b-dd50-4e76-8d4c-b3f1154a506a',N'Activa','2026-12-23T14:31:55.067'),
('53840d53-c294-4673-a411-a7777af00bf4','1cdb9514-7f11-41e7-a106-bb79d92c6d1e','727e7150-4ade-4a25-870e-62af6ba50f52',N'Activa','2026-12-23T14:31:55.067'),
('4c3b4dd6-812e-444b-9a15-a77ab1dd799c','90680a89-6c06-4459-b22d-c241a15c292d','69841629-27b1-4106-96bf-ad0eab4e2833',N'Activa','2026-12-23T14:31:55.067'),
('485ef9fa-cd66-48b6-a06f-a7853e9ac5d8','3720420e-ed5f-4ae1-bcf8-6408da6039dd','c0050001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('8882689a-6d52-4a1f-b28c-a7870ee814bf','e2159c4f-f102-46ab-8b86-7b2be751fe22','5b1b8234-ec00-49cf-88e7-b97e333b7506',N'Activa','2026-12-23T14:31:55.067'),
('dce197e0-ac3c-494b-a6f6-a78c4520b37b','8ca69f6c-45b9-42a5-a629-e674089a02d2','c0050001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('4c43d260-2e54-421a-bdad-a79a51dbd7b8','c3f83ac4-3d04-46de-bc5d-fa8d8b7208b6','aa3bbf8b-17f4-45db-90d4-97c93cdbda57',N'Activa','2026-12-23T14:31:55.067'),
('e94d6658-da66-49be-92cb-a79aeac192bb','e13e1e19-1b1b-40ae-a659-e89301793f97','c0070001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('b7dce9dc-4398-4fd7-bbb6-a7b31ecbc9ff','91ffb70e-9cad-435c-9878-5a1c35bf239b','c0070001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('a72fa53d-1099-4461-af95-a7b33e550beb','adcd8088-ff8c-44a3-8858-ab4bd702d222','a0e4fac5-32b9-4366-bbd9-fc0cd4ad3732',N'Activa','2026-12-23T14:31:55.067'),
('65c3debf-63ec-4586-867c-a7ca049b5fd6','1240f2ec-b0a2-43d8-ac7c-132b0d98ec54','3a2da7be-802e-4514-bb1f-bcc4b95b03f3',N'Activa','2026-12-23T14:31:55.067'),
('05bf071f-7ec9-40e7-8671-a7f3a695881f','4da49369-fc25-4462-9160-585cf0fdf471','2de9ff74-8edc-49a7-90d9-e9e0db5e36fb',N'Activa','2026-12-23T14:31:55.067'),
('0d7650cc-88a6-4de3-afe0-a8030b166f5b','0cd7e5c4-2ebe-4025-9406-5c943c66817f','3a2da7be-802e-4514-bb1f-bcc4b95b03f3',N'Activa','2026-12-23T14:31:55.067'),
('94a963cc-aaf3-4d90-a86e-a8058507fe3c','acc0b633-c1a2-4b58-8f0b-1b1a5ec420c3','20418072-c776-4d01-b316-7460b6b42ee8',N'Activa','2026-12-23T14:31:55.067'),
('8a0a6b6d-0837-4541-9274-a80ef9bce2dc','e2159c4f-f102-46ab-8b86-7b2be751fe22','a413e956-3d1a-4f79-9266-2fc4ab710082',N'Activa','2026-12-23T14:31:55.067'),
('4d1b78b4-60d2-47a6-832e-a81215b5b0b7','8a06e765-4fce-400a-9aa2-dbef18dd8847','cfd0ed0b-3753-4ce6-bb08-66d558019165',N'Activa','2026-12-23T14:31:55.067'),
('61d031a3-8573-40a7-a549-a8391230cc16','2f301a64-a908-40dc-a7c2-da9c0463262e','eee1ed4d-43d6-4df8-af52-138e5ca46957',N'Activa','2026-12-23T14:31:55.067'),
('150ae3fb-0122-4dab-987b-a86691015951','0dc7865a-b3cb-4915-b952-edff4cae9e24','5321cc86-ede0-495a-a489-322ca2d71af5',N'Activa','2026-12-23T14:31:55.067'),
('ac4926ab-83b4-4235-a023-a86720c5c201','676d15ee-52e5-fa34-1e4c-22defa78de46','869cf256-e07a-48a0-b9f5-81c20a71d968',N'Activa','2026-12-23T14:31:55.067'),
('33137c47-e526-4110-b93b-a87c585cd6bb','d73bc08c-06db-4ce0-b374-e676fad402b0','5bcadc37-9022-4108-b601-57347154ad27',N'Activa','2026-12-23T14:31:55.067'),
('515f8110-ca47-44fd-a8ec-a8845711da4c','bb49a37e-afc4-3a56-77cc-96370950c9a2','b0020001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('c524f65b-f19a-4246-bbbc-a89a5e0dcd0e','d3922825-5461-4360-952c-edb5e2aaea11','cc105f2f-7347-4f70-b941-6631e0fc92c8',N'Activa','2026-12-23T14:31:55.067'),
('178fb907-e95b-4b71-9dca-a8ba835c03c3','c950d0e1-30dc-4f32-9407-b43a025c27be','4ccb4255-dcdf-448e-9985-10b1fa8b1a53',N'Activa','2026-12-23T14:31:55.067'),
('a6d8dc38-8bed-4e3b-a5d7-a8cf2f7953d6','f7ed8694-ab64-42d0-b881-ff33d9b0ac36','c0050001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('b16f7f59-f9d5-42ea-bca9-a8d9e2c3605d','4da49369-fc25-4462-9160-585cf0fdf471','7149eb5b-d162-47d8-9ae1-c2ab22b26f48',N'Activa','2026-12-23T14:31:55.067'),
('369e4273-1411-4938-93c4-a8dbe190d623','6b103a01-8a9d-e27a-e729-cd71157c2a97','6bc49248-b494-4ac5-bcad-6d74418343d5',N'Activa','2026-12-23T14:31:55.067'),
('21a352ce-450a-469c-a382-a8de22675d6f','5626d32c-dfce-429f-b922-176d0f7ed253','c0070001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('cfdaf7ff-bfe0-4497-9ce6-a8e7b3227764','1d2311a0-4aa2-4329-8620-a6a523c95031','1b8c76c9-45d0-44e5-bc09-9d0946b1e18a',N'Activa','2026-12-23T14:31:55.067'),
('3234d945-cee4-4bb4-8719-a8f09322b00e','c940757a-80f7-4bf1-ad01-3f3e292c176e','7149eb5b-d162-47d8-9ae1-c2ab22b26f48',N'Activa','2026-12-23T14:31:55.067'),
('53405f8e-1b1e-4e5c-acfd-a92c985c9813','2452516d-5d24-4d9d-8299-ed8b2ab6fe86','c0010001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('4dc7356b-91a3-4cab-80c5-a946d001b3da','f32b447b-e34e-0b56-fccc-e70e86ae614c','530f726e-2565-4eed-8960-126a26c9f44b',N'Activa','2026-12-23T14:31:55.067'),
('c3913f5d-8b14-4c09-b9b4-a962699430fa','d9ce63ee-ffa6-4408-8225-04cb009cd34e','444aca47-67ca-4d06-a2ee-98764a86aa3a',N'Activa','2026-12-23T14:31:55.067'),
('33936722-7a30-49fd-80f0-a97ac3db8d1a','1fd06cf4-1dfa-430c-b8bf-2201519277cb','1f8b0c18-c99c-4ba3-8cb3-7f7ec30da2e0',N'Activa','2026-12-23T14:31:55.067'),
('3aa9d20d-949d-4596-99b0-a994f5a356d1','5626d32c-dfce-429f-b922-176d0f7ed253','7063542d-09c9-4528-9321-d440971992f7',N'Activa','2026-12-23T14:31:55.067'),
('0e500a6f-8dbe-4eb5-8b03-a9a5101bb289','60e51452-d234-47de-a202-5ca2d19556c4','7d87dc0f-47b5-4308-a9de-e75fbfbd3844',N'Activa','2026-12-23T14:31:55.067'),
('25e22555-abce-4c8e-af9c-a9bdf13017fb','6b103a01-8a9d-e27a-e729-cd71157c2a97','b0020001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('394c0e82-a23a-4465-ab8c-a9d62aa1c54d','9973337b-7e2a-4f1b-b6c6-4ba991c38f8f','4ccb4255-dcdf-448e-9985-10b1fa8b1a53',N'Activa','2026-12-23T14:31:55.067'),
('e4beb1a9-4c4c-4977-a215-a9e1cf97b6a7','b77f87d6-9002-4d09-81e6-047ec8b659fc','4ccb4255-dcdf-448e-9985-10b1fa8b1a53',N'Activa','2026-12-23T14:31:55.067'),
('2babaad3-b036-4087-b79b-a9e4fc2abdeb','61abf283-884b-43de-b64c-6c3d8577828a','d7919b78-5505-446d-b710-7418b3c71122',N'Activa','2026-12-23T14:31:55.067'),
('3e0fc7ec-491a-47af-a005-a9f77b396943','b0eaf055-f890-4d0c-9cca-acbb6d70bfcf','4dae1257-b9e6-4b87-ac22-bbf2efae0aa6',N'Activa','2026-12-23T14:31:55.067'),
('3d8c4d14-289e-4bca-b510-aa1d71328630','ce37ed95-3be9-4eec-92e9-a03933f8d4e0','c0030001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('1e9ea274-0b89-447a-ba9e-aa8931c45589','4911ca6e-cf97-4970-9117-9d9ce5a06866','1097e28c-4729-4809-ac8f-a231910e6426',N'Activa','2026-12-23T14:31:55.067'),
('ea1c80f5-92f2-4c84-8ef2-aa95aed1dac1','95ae7f78-1090-490d-bd20-31f38427d8f1','c0020001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('5bfa8304-78b9-42ac-8d58-aaaa24bcd8dd','6b103a01-8a9d-e27a-e729-cd71157c2a97','b0020001-0000-0000-0000-000000000010',N'Activa','2026-12-23T14:31:55.067'),
('fdd54dd9-b121-4e51-9c26-aabb2ba0cced','2452516d-5d24-4d9d-8299-ed8b2ab6fe86','5e2a88c7-d4a1-495f-a3d2-482223350b2e',N'Activa','2026-12-23T14:31:55.067'),
('744528c3-b5b9-4358-8200-aacd2e89aac2','05de2cba-6697-4254-9f10-267a1268b590','2de9ff74-8edc-49a7-90d9-e9e0db5e36fb',N'Activa','2026-12-23T14:31:55.067'),
('173d31fc-9da9-4932-8353-aad8e5936731','cedacf6a-70a6-48b5-a327-061d3282659c','da3d46b8-cb99-46b4-bdc9-51ad616467c6',N'Activa','2026-12-23T14:31:55.067'),
('cbaa8f4e-7e38-4239-80f4-aafe18154fab','0dc7865a-b3cb-4915-b952-edff4cae9e24','241bf23c-c6f0-4eaa-8f26-04f323b93c47',N'Activa','2026-12-23T14:31:55.067'),
('44d52e8b-b83d-44d3-9d50-ab1a4642695d','0daebe7f-43ee-444b-8465-c78414dadf07','23044873-faff-4710-aa90-a36099ade0ff',N'Activa','2026-12-23T14:31:55.067'),
('747bd152-1b91-4d2b-a5d5-ab38ded00290','4ee4e233-f823-4da6-baf8-be04fab4e044','1b8c76c9-45d0-44e5-bc09-9d0946b1e18a',N'Activa','2026-12-23T14:31:55.067'),
('cda21bea-727c-4ef1-a0be-ab46b21f345a','60503d79-7b3d-4aa9-94a3-70cdad67c945','741fc130-b89a-4b60-96a0-05953ff7cf83',N'Activa','2026-12-23T14:31:55.067'),
('f99dc1b7-7532-4751-a28b-ab5a93ca6a24','59a94d45-4a94-4e5a-b905-52265341789b','5bc41480-0156-407e-8e19-8c51128f58d6',N'Activa','2026-12-23T14:31:55.067'),
('65f2b42d-e50b-4551-ae72-ab7433de4dbd','79e10497-d66d-445e-8528-67ab8b3f78f8','c0010001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('463b885d-39e2-4442-b95b-abaeb98fe7a8','dbffeaf0-c489-4f40-b502-e6d2ec4b815d','c0030001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('323d3e6a-9f2c-451e-9c39-abd569a961a9','adcd8088-ff8c-44a3-8858-ab4bd702d222','4ccb4255-dcdf-448e-9985-10b1fa8b1a53',N'Activa','2026-12-23T14:31:55.067'),
('1ed488ca-6469-458c-a560-abeb1a4c7bcc','efb5229e-a95b-4a5d-b35d-27400d805862','5d82dee9-7dcc-4376-a433-c7754bba9df8',N'Activa','2026-12-23T14:31:55.067'),
('6bb9856f-636f-4c47-bd5e-abebcd53acc7','cedacf6a-70a6-48b5-a327-061d3282659c','c0050001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('9003020b-f49b-4486-a582-ac1babce0f31','f9e5c16b-bf0c-4381-a7a9-f6ed61cb031f','647f012f-3ead-441a-b308-4a319d8b1dc8',N'Activa','2026-12-23T14:31:55.067'),
('095bab29-e125-42df-98ff-ac1bfd89bfaf','17b5401d-f890-4dae-92b6-d46ca38a4acf','5bcadc37-9022-4108-b601-57347154ad27',N'Activa','2026-12-23T14:31:55.067'),
('1d263c97-b82c-4ae1-b13b-ac23950aacdb','4f51d84e-cea7-49a3-8738-7acc694f5811','eee1ed4d-43d6-4df8-af52-138e5ca46957',N'Activa','2026-12-23T14:31:55.067'),
('07f6649e-f5e0-4f30-af72-ac3322bb743c','60503d79-7b3d-4aa9-94a3-70cdad67c945','c0030001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('17f0a2b2-9671-4b9c-9df5-ac5525d0b49d','e6f1671b-9d3e-43e7-b925-943ceff8bf02','c0070001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('f3936611-10f8-44ab-9e52-aca17d51634f','46a8dd16-8b84-405c-821f-379080ced578','5e2a88c7-d4a1-495f-a3d2-482223350b2e',N'Activa','2026-12-23T14:31:55.067'),
('428aac3e-327a-48a5-b83a-aca67043732a','dbffeaf0-c489-4f40-b502-e6d2ec4b815d','c0030001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('ef6edec8-468e-4144-93d7-acd06a4ae5a8','bf939368-3eef-4041-88dd-a88a84f83591','d7919b78-5505-446d-b710-7418b3c71122',N'Activa','2026-12-23T14:31:55.067'),
('5a89a695-c632-4daa-8531-ad0aed382287','9d3249fb-e5ab-46c0-867c-370b0ec2e067','1bf03008-cc9c-4d98-9b39-ff4f79e635dc',N'Activa','2026-12-23T14:31:55.067'),
('53ff8b38-b316-4cb3-b832-ad746a001af5','bb49a37e-afc4-3a56-77cc-96370950c9a2','b0020001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('3f3e95c9-8494-4d42-99e2-ad930d1a1b02','cfaa697f-a1cc-e739-5ff3-d0b1adbfff3a','530f726e-2565-4eed-8960-126a26c9f44b',N'Activa','2026-12-23T14:31:55.067'),
('3d563761-c780-45d4-a423-ad9fc5269fa3','33628ca9-9227-4acb-a362-e3fa644f0b03','5b1b8234-ec00-49cf-88e7-b97e333b7506',N'Activa','2026-12-23T14:31:55.067'),
('7b9d4a77-906b-4517-8959-add21a45ce22','3758fa65-27eb-4700-bd01-5ee280816fc8','727e7150-4ade-4a25-870e-62af6ba50f52',N'Activa','2026-12-23T14:31:55.067'),
('eeda1248-063c-49e7-a888-adff4b1f9ddf','d3199556-dad9-a1c6-9d5f-a5d693e35f20','b0020001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('37bd7200-6825-4482-b934-ae111f050f4e','676d15ee-52e5-fa34-1e4c-22defa78de46','ec611e93-b251-4777-8a4a-7f8dba649e21',N'Activa','2026-12-23T14:31:55.067'),
('f0214bcb-f39e-4dc8-aa4e-ae1c10026e98','b77f87d6-9002-4d09-81e6-047ec8b659fc','a0e4fac5-32b9-4366-bbd9-fc0cd4ad3732',N'Activa','2026-12-23T14:31:55.067'),
('2e1dff70-1995-44db-a071-ae2332201f90','60e51452-d234-47de-a202-5ca2d19556c4','88939ecd-7b36-4815-9a1d-f87d805c3236',N'Activa','2026-12-23T14:31:55.067'),
('2911292b-00df-4b77-b3fd-ae27ac411063','c3d13ca1-8931-4cfe-997a-5f908cc507a6','10fe18b5-5671-40f3-bf06-3d6f3a0a1f2d',N'Activa','2026-12-23T14:31:55.067'),
('b024703c-4f49-4210-bc22-ae2aae0dca2a','4f51d84e-cea7-49a3-8738-7acc694f5811','6630953c-02b5-44f1-beba-58df59279970',N'Activa','2026-12-23T14:31:55.067'),
('467d5f7e-c097-4404-b0d5-ae2f2525488f','52f8e7c5-3242-43cf-ba10-ac3c2ab33f33','5e2a88c7-d4a1-495f-a3d2-482223350b2e',N'Activa','2026-12-23T14:31:55.067'),
('661ed5ba-723c-4046-9a33-ae3da79dcf04','aa3e2733-664b-4114-be12-879dd786f0cd','1bf03008-cc9c-4d98-9b39-ff4f79e635dc',N'Activa','2026-12-23T14:31:55.067'),
('95fe4536-7217-46fc-aba9-ae440428cd7a','d7a297f3-4359-4431-a13b-2fedce35768a','2bc336ec-7170-46bc-b6f4-94a6c856e8b4',N'Activa','2026-12-23T14:31:55.067'),
('0dfcc1b9-9489-4bfe-b4f4-ae5c756121ff','d3199556-dad9-a1c6-9d5f-a5d693e35f20','e5a0a915-443c-423a-8a54-2d0c16efaacc',N'Activa','2026-12-23T14:31:55.067'),
('d24eba80-71ea-464e-b152-ae5f0e832113','3720420e-ed5f-4ae1-bcf8-6408da6039dd','23044873-faff-4710-aa90-a36099ade0ff',N'Activa','2026-12-23T14:31:55.067'),
('f5f9919d-aba8-45bb-97f4-ae7d4e7c1376','5108acae-5385-4c26-af35-0c518c515074','88bc2a18-6331-4545-adc5-5083fb7b86ec',N'Activa','2026-12-23T14:31:55.067'),
('9ac708ff-2a9f-4237-aad5-ae9d97b2f361','1831e58c-19f7-45f1-9ca0-93b1f128295d','444aca47-67ca-4d06-a2ee-98764a86aa3a',N'Activa','2026-12-23T14:31:55.067'),
('b30a587e-388b-49b4-97f3-aea2a3886b8b','4da49369-fc25-4462-9160-585cf0fdf471','5fb05b53-efbe-431c-b530-a2ef778d0840',N'Activa','2026-12-23T14:31:55.067'),
('243649d3-2b82-4fd1-879d-aec281d50538','526e22ba-ac7c-402a-af04-0cde97f3e6c3','379f69cd-2430-466d-b239-b170dd160c40',N'Activa','2026-12-23T14:31:55.067'),
('1b4f26ad-16c7-429a-8b9e-aec55f8c8f34','d10b2664-bcd4-4b6e-b7fc-5b90a46f802b','c0030001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('9f658ca8-b92b-4f0c-b502-af1a30c1db8d','75275d84-b8d7-dc53-e746-568e12d291d0','74007985-7ffe-4d00-99a0-999d3129f69d',N'Activa','2026-12-23T14:31:55.067'),
('bea39f41-b4c2-4abe-8019-af1ec71723b2','ca6f1672-e348-cbbf-36cc-40dbf6a55051','819c09ad-402a-43b6-8175-879c0049ba19',N'Activa','2026-12-23T14:31:55.067'),
('2ebece23-f5ea-43a9-a59e-af24a0020fe4','8ca69f6c-45b9-42a5-a629-e674089a02d2','20343bcb-78f9-4151-923d-56049f795e32',N'Activa','2026-12-23T14:31:55.067'),
('92a06002-ca3b-4ee3-aa00-af25df3990de','f32b447b-e34e-0b56-fccc-e70e86ae614c','97b82d1d-0f0c-4793-b771-7cb801ba66b4',N'Activa','2026-12-23T14:31:55.067'),
('72b6f208-fafb-4f0e-b32d-af3754c2453b','5960d6df-7dfa-4da7-8689-37504d62d1e2','c0020001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('c0f67754-7c06-42bc-bc04-af3867594f12','2f301a64-a908-40dc-a7c2-da9c0463262e','c0010001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('9e873e13-374e-43ad-9a08-af3a80871fca','60503d79-7b3d-4aa9-94a3-70cdad67c945','5d82dee9-7dcc-4376-a433-c7754bba9df8',N'Activa','2026-12-23T14:31:55.067'),
('994b5a7b-d4f9-46a9-9b10-af3b920bc59a','4049963b-e25e-419b-9dd9-ac0f532f64c4','647f012f-3ead-441a-b308-4a319d8b1dc8',N'Activa','2026-12-23T14:31:55.067'),
('58d1abe5-d31e-4cf9-9e6f-af498078657c','59a94d45-4a94-4e5a-b905-52265341789b','c0030001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('3d56362e-3d78-4dd3-bd96-af4ad152c827','246eafe2-239f-460f-a079-9b600e55b96f','7efd5919-8184-4103-89b1-f339f585809e',N'Activa','2026-12-23T14:31:55.067'),
('339962a7-a39f-43bb-8723-af4f02a93363','dbffeaf0-c489-4f40-b502-e6d2ec4b815d','f09983ca-abdd-496f-8b8a-973eabcb9a6e',N'Activa','2026-12-23T14:31:55.067'),
('93274340-30d6-43e6-96b0-af71a2185fb6','51d2bb5b-ed91-e4f9-3e03-9a387c8481db','b0020001-0000-0000-0000-000000000010',N'Activa','2026-12-23T14:31:55.067'),
('e5e9814d-8b1c-4d5a-8923-af8091af458c','d9ce63ee-ffa6-4408-8225-04cb009cd34e','5d82dee9-7dcc-4376-a433-c7754bba9df8',N'Activa','2026-12-23T14:31:55.067'),
('7b46bd17-1ee1-4d32-8bf5-af94dd9b6289','4da6fc7b-fd6f-12d7-5440-027c2aeec1b3','97b82d1d-0f0c-4793-b771-7cb801ba66b4',N'Activa','2026-12-23T14:31:55.067'),
('70ef3816-5e2d-4dd9-9617-afb56042f3f5','f9e5c16b-bf0c-4381-a7a9-f6ed61cb031f','f8fec645-a22b-4e54-98e7-cb713d0e194c',N'Activa','2026-12-23T14:31:55.067'),
('0dacc0b8-5dba-4e57-a9e4-afb95be49018','1d2311a0-4aa2-4329-8620-a6a523c95031','c0010001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('4667382c-f174-435a-949c-b00f96d98562','fe1a8dfb-1962-473e-8247-27434eb3ba23','444aca47-67ca-4d06-a2ee-98764a86aa3a',N'Activa','2026-12-23T14:31:55.067'),
('5028d43a-a36d-4272-8ba2-b014011b5877','4a574336-3d5b-a24d-97e4-482a0a66bb7d','98fd3450-5ffc-4079-9f5c-c935aa9bb6ea',N'Activa','2026-12-23T14:31:55.067'),
('11574b21-e2ba-42c2-8020-b079c38453f4','af2ae2a7-52b1-4c96-9471-b32c9daa480a','1bf03008-cc9c-4d98-9b39-ff4f79e635dc',N'Activa','2026-12-23T14:31:55.067'),
('28642358-46a2-4a80-898a-b08423b8f795','1777ce92-7fda-1005-8a15-544fe948adac','b0020001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('3688f292-88a5-4baf-bb32-b090df2b4a66','490debb7-7ec5-d909-7c50-93ec9be61319','97b82d1d-0f0c-4793-b771-7cb801ba66b4',N'Activa','2026-12-23T14:31:55.067'),
('64d84c5d-d885-4fc2-bd0a-b09a67a18d4f','d897f1b8-a9ef-487a-8a3a-0f5316e203a9','c0030001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('4cdd3317-5b9f-428d-858c-b09e9398d422','416e8e78-0115-3a92-5072-2cff6b421220','cddd8381-1d33-4f29-a9cc-cea3b0891478',N'Activa','2026-12-23T14:31:55.067'),
('535b4120-1024-424e-be30-b0ca5febe2a8','e1b20322-a39a-4fad-b0d7-ce086fa2a887','83e76f4c-77e5-4b5d-be50-a4bfbd7fff33',N'Activa','2026-12-23T14:31:55.067'),
('06210cae-f788-4a29-a08b-b0dc02d611ce','dcb01fc2-513e-43f5-b800-42a8abcec769','ed8ac79e-9474-4b82-a478-2eb095b06b13',N'Activa','2026-12-23T14:31:55.067'),
('cfd1cf4b-93c0-4298-ba40-b0de557aa9e9','51040a8b-c8cf-f38c-4c50-d458b3084edc','b0020001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('b87b4a7d-5b2f-48ac-8636-b0e1e3a2bcf8','f7ed8694-ab64-42d0-b881-ff33d9b0ac36','1f8b0c18-c99c-4ba3-8cb3-7f7ec30da2e0',N'Activa','2026-12-23T14:31:55.067'),
('a475b084-79fd-42f2-8147-b10181ac5209','ce37ed95-3be9-4eec-92e9-a03933f8d4e0','f09983ca-abdd-496f-8b8a-973eabcb9a6e',N'Activa','2026-12-23T14:31:55.067'),
('60d69cbe-e76a-494e-9d1c-b11c243069e1','ebc402ac-10a6-4989-9f39-abad2be683c5','f2f4f83e-e8df-40db-a6f1-f45c775f3641',N'Activa','2026-12-23T14:31:55.067'),
('ccc13b1f-954e-44f7-bd03-b1301b45d349','0baea420-f0c0-aae1-7b49-132e8be7cb25','b0020001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('7781b9aa-3896-4433-9b40-b132b298f3d2','c3d13ca1-8931-4cfe-997a-5f908cc507a6','c0020001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('01b0187f-db81-460c-aa8b-b17e7e7691f9','2e836eb2-04c4-f662-5b3e-d1e8ba5b6791','11c6d13f-c619-4df0-97c7-a27532223fb7',N'Activa','2026-12-23T14:31:55.067'),
('b4e43dcf-d32f-48cc-8a82-b1d9bba7e017','2e836eb2-04c4-f662-5b3e-d1e8ba5b6791','1989f07c-aef2-4eda-b98a-7562984acb46',N'Activa','2026-12-23T14:31:55.067'),
('c4f5d9a7-ae83-40e5-ac53-b1e5efc825e3','6fba10b1-3bc8-480a-9a3e-d78c3927e1b3','6f34fe27-3a93-4693-b2ae-489b5633902b',N'Activa','2026-12-23T14:31:55.067'),
('f841936d-a59c-4526-b4d5-b1eb9fe833cb','90680a89-6c06-4459-b22d-c241a15c292d','ede33b1c-a357-4dc5-b6cd-8620e7a11ece',N'Activa','2026-12-23T14:31:55.067'),
('68e07e0e-848e-49ce-a07a-b1f148e5ef54','7926db74-3b17-4521-a553-3590e5488988','444aca47-67ca-4d06-a2ee-98764a86aa3a',N'Activa','2026-12-23T14:31:55.067'),
('eb6cf662-8f51-4611-982f-b1f939021eff','17b5401d-f890-4dae-92b6-d46ca38a4acf','c0020001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('a4e1b6ce-1dfe-4b33-bcf8-b2023a287f53','46a8dd16-8b84-405c-821f-379080ced578','f2f4f83e-e8df-40db-a6f1-f45c775f3641',N'Activa','2026-12-23T14:31:55.067'),
('41bcadec-c46e-43b0-b41f-b20d5fc0af71','c3f83ac4-3d04-46de-bc5d-fa8d8b7208b6','5bc41480-0156-407e-8e19-8c51128f58d6',N'Activa','2026-12-23T14:31:55.067'),
('28fc02ef-a61c-414c-8465-b21cbfc0a4a4','78da8455-79d6-4f7b-8d45-c0e0947e0fea','c0050001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('7805be1d-1e30-461c-bde0-b2255ff34a35','52f8e7c5-3242-43cf-ba10-ac3c2ab33f33','c0010001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('5e8d7641-e478-41d3-b327-b2522386ed8c','a8d88bdb-8ca5-4ae8-a870-52b24ada1158','c0020001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('c8bd8ae4-c1b6-4b8f-97b6-b2645cef31e3','d3922825-5461-4360-952c-edb5e2aaea11','88bc2a18-6331-4545-adc5-5083fb7b86ec',N'Activa','2026-12-23T14:31:55.067'),
('11815f07-17ed-4f95-aa57-b26f4dcf363d','b77f87d6-9002-4d09-81e6-047ec8b659fc','2616b206-787a-4a53-9a13-85001582c72e',N'Activa','2026-12-23T14:31:55.067'),
('a1297943-e751-45b7-8e4e-b26f583bba4d','fde1bc01-2694-4f96-844f-c1f16d238b85','5bc41480-0156-407e-8e19-8c51128f58d6',N'Activa','2026-12-23T14:31:55.067'),
('3c835a01-4078-4a19-9a0c-b2718e602db2','cedacf6a-70a6-48b5-a327-061d3282659c','2d4d339b-dd50-4e76-8d4c-b3f1154a506a',N'Activa','2026-12-23T14:31:55.067'),
('a4916924-3141-42ee-8046-b2a231a3284d','0baea420-f0c0-aae1-7b49-132e8be7cb25','b0020001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('e243473b-2504-48cc-b977-b2b0acf45373','416e8e78-0115-3a92-5072-2cff6b421220','98fd3450-5ffc-4079-9f5c-c935aa9bb6ea',N'Activa','2026-12-23T14:31:55.067'),
('ad27c9f3-c89f-46ff-b867-b2d235b67baa','6bd30820-7f2c-7ad5-12c1-612676b9d7b8','98fd3450-5ffc-4079-9f5c-c935aa9bb6ea',N'Activa','2026-12-23T14:31:55.067'),
('477ea1ab-f47e-4b92-b612-b2d9282a0e3a','8ca69f6c-45b9-42a5-a629-e674089a02d2','e3be6bff-a54c-4d8a-8496-ea02773dd551',N'Activa','2026-12-23T14:31:55.067'),
('4774b781-6616-4d67-81d6-b2e63f94de7e','c3d13ca1-8931-4cfe-997a-5f908cc507a6','c275b606-b8f9-4484-8485-800f214fd1f6',N'Activa','2026-12-23T14:31:55.067'),
('3db5747a-e4ed-4981-a95d-b306afc749c8','41d2a329-2e96-4a9b-857a-0eef24fb9858','88bc2a18-6331-4545-adc5-5083fb7b86ec',N'Activa','2026-12-23T14:31:55.067'),
('3ac9487a-bdc7-4dfc-86b0-b306ff8b2244','8a06e765-4fce-400a-9aa2-dbef18dd8847','cbec1b80-bc8c-4f4d-889a-02ffa985d5ab',N'Activa','2026-12-23T14:31:55.067'),
('30a53b1e-a522-487d-b8b4-b307249d85c5','91ffb70e-9cad-435c-9878-5a1c35bf239b','c0070001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('d7ef4277-f902-4188-a3c3-b31329f918b6','a8d88bdb-8ca5-4ae8-a870-52b24ada1158','c0020001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('34b262de-efe8-4d99-a8c1-b3614797d0a0','a85a8f6f-6b38-9728-0499-34af212a08cf','11c6d13f-c619-4df0-97c7-a27532223fb7',N'Activa','2026-12-23T14:31:55.067'),
('3f37e8c6-64d0-4b0a-9a22-b3660aff9256','f7ed8694-ab64-42d0-b881-ff33d9b0ac36','2d4d339b-dd50-4e76-8d4c-b3f1154a506a',N'Activa','2026-12-23T14:31:55.067'),
('a9fe5a2a-2326-43ab-9f10-b382c7a2bdf8','3758fa65-27eb-4700-bd01-5ee280816fc8','dc169575-5827-4609-9916-87fe7e632ade',N'Activa','2026-12-23T14:31:55.067'),
('84912885-23e1-422e-93bd-b3880c16c16b','d9ce63ee-ffa6-4408-8225-04cb009cd34e','c0030001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('637a0507-8c07-4bb4-8c09-b3902dfb7332','44c1e2ca-5dab-43e9-913e-b41a867c1337','c0050001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('585af31d-eaed-4650-98a0-b393679cb57c','1777ce92-7fda-1005-8a15-544fe948adac','b0020001-0000-0000-0000-000000000010',N'Activa','2026-12-23T14:31:55.067'),
('34bf2ddf-47fe-4001-b716-b395f8d9df9e','2d780848-6cf2-41a3-adf6-389d65c3fb9a','f2f4f83e-e8df-40db-a6f1-f45c775f3641',N'Activa','2026-12-23T14:31:55.067'),
('4726332e-070d-40a0-bc44-b398d47a5013','9ba9a5fb-c3b8-b2f1-1e78-ce7857bec81c','1989f07c-aef2-4eda-b98a-7562984acb46',N'Activa','2026-12-23T14:31:55.067'),
('1d0218b4-7052-49fd-98e4-b39ad0846136','78da8455-79d6-4f7b-8d45-c0e0947e0fea','c6f17af2-5e99-4d7a-bdeb-688f0e28536a',N'Activa','2026-12-23T14:31:55.067'),
('5f617a80-39fe-43a2-84c4-b3c4ab1c615a','74b39207-e54a-4645-a7db-f2f05b43155f','da3d46b8-cb99-46b4-bdc9-51ad616467c6',N'Activa','2026-12-23T14:31:55.067'),
('afabde4a-e486-4355-afad-b3de2c3d1c36','95ae7f78-1090-490d-bd20-31f38427d8f1','c0020001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('8ea839e8-9f5e-4309-a10d-b3df45cd9b9f','6b103a01-8a9d-e27a-e729-cd71157c2a97','b0020001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('d0c346e9-3825-40f2-b348-b42725aa91ca','4911ca6e-cf97-4970-9117-9d9ce5a06866','c0060001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('e8d96917-11fc-452a-b146-b427f4077e72','a43e08e6-42e1-457c-989d-eb3ade465e1e','20343bcb-78f9-4151-923d-56049f795e32',N'Activa','2026-12-23T14:31:55.067'),
('799a81bc-5c1a-4422-9bba-b44ad21e8f42','cfaa697f-a1cc-e739-5ff3-d0b1adbfff3a','98fd3450-5ffc-4079-9f5c-c935aa9bb6ea',N'Activa','2026-12-23T14:31:55.067'),
('7f2460b8-12bc-4973-8037-b44c8d4bf639','5960d6df-7dfa-4da7-8689-37504d62d1e2','c0020001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('09786030-55b5-4b11-aa38-b450709ce0fa','05de2cba-6697-4254-9f10-267a1268b590','24dfceb4-516d-4929-b263-0c1b62a9275b',N'Activa','2026-12-23T14:31:55.067'),
('bb047466-0056-4233-b705-b457f06d093c','8ca69f6c-45b9-42a5-a629-e674089a02d2','c0050001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('fc59a6f6-8ed0-4c26-8fa3-b460e6ea8b9a','a88a52ac-59f5-4021-8f15-ab77e46d7a1c','6565fc71-03ed-4bbc-b741-0d483368e6d1',N'Activa','2026-12-23T14:31:55.067'),
('1726ac9e-21aa-4247-9529-b466e3324a76','4f51d84e-cea7-49a3-8738-7acc694f5811','5e2a88c7-d4a1-495f-a3d2-482223350b2e',N'Activa','2026-12-23T14:31:55.067'),
('f9adb926-5c47-4e3d-b3ed-b486a83e9f3b','220deab1-ebd8-4024-9921-2658c894201f','b83894c5-bfff-41c7-9312-7b0dd1dcd1af',N'Activa','2026-12-23T14:31:55.067'),
('b67229a6-7890-4543-b8da-b496eaf0c88d','4da6fc7b-fd6f-12d7-5440-027c2aeec1b3','cddd8381-1d33-4f29-a9cc-cea3b0891478',N'Activa','2026-12-23T14:31:55.067'),
('b95f8a04-c127-4054-b8ae-b4a6d6de5917','75275d84-b8d7-dc53-e746-568e12d291d0','c0030001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('69591d34-384a-4fd9-8df9-b4adeda9cccd','5108acae-5385-4c26-af35-0c518c515074','c0010001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('b70b2e38-a93c-4fa9-bc49-b4c79c478192','adcd8088-ff8c-44a3-8858-ab4bd702d222','2de9ff74-8edc-49a7-90d9-e9e0db5e36fb',N'Activa','2026-12-23T14:31:55.067'),
('7b6ab26a-43dc-43fc-bdb1-b4c8bdf3a951','5108acae-5385-4c26-af35-0c518c515074','9e1e690f-bf76-43f1-ab07-44e3aac48aa9',N'Activa','2026-12-23T14:31:55.067'),
('f8e92aa3-2e16-4e5d-a1e0-b4c9156e31de','dbffeaf0-c489-4f40-b502-e6d2ec4b815d','b83894c5-bfff-41c7-9312-7b0dd1dcd1af',N'Activa','2026-12-23T14:31:55.067')
;
INSERT INTO [aca].[Matriculas] ([Id],[EstudianteId],[SeccionId],[Estado],[FechaMatriculaUtc]) VALUES
('b90bd603-475b-4731-956d-b4cb6c3159ad','1fd06cf4-1dfa-430c-b8bf-2201519277cb','7f6301dc-8ef2-4b05-8f6e-e566ce26f1f9',N'Activa','2026-12-23T14:31:55.067'),
('6bf3bc9a-09e5-4a02-897e-b4cf5f0d0d57','6bd30820-7f2c-7ad5-12c1-612676b9d7b8','b0020001-0000-0000-0000-000000000010',N'Activa','2026-12-23T14:31:55.067'),
('07801d1f-9e9d-44f7-8987-b4d70f052f25','adcd8088-ff8c-44a3-8858-ab4bd702d222','7149eb5b-d162-47d8-9ae1-c2ab22b26f48',N'Activa','2026-12-23T14:31:55.067'),
('ce4207e1-6723-4bd1-a7cf-b4e03d0d2d34','52f8e7c5-3242-43cf-ba10-ac3c2ab33f33','cc105f2f-7347-4f70-b941-6631e0fc92c8',N'Activa','2026-12-23T14:31:55.067'),
('c8da0da2-89a6-4097-b448-b4fe1b31a989','8fd3eae2-1875-416f-9747-06bb7b8d87b0','647f012f-3ead-441a-b308-4a319d8b1dc8',N'Activa','2026-12-23T14:31:55.067'),
('d47bf164-4860-46b7-9eca-b50efcbca454','c950d0e1-30dc-4f32-9407-b43a025c27be','c0070001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('0e6e3034-c257-4772-a4d8-b514764f5988','96ad81a0-22b8-4012-8352-34c8e1f73f0a','5d82dee9-7dcc-4376-a433-c7754bba9df8',N'Activa','2026-12-23T14:31:55.067'),
('a2026024-569c-428d-97d2-b5251cb8e6fb','0daebe7f-43ee-444b-8465-c78414dadf07','c3eb502f-cecf-40fb-b988-c0282b872d7e',N'Activa','2026-12-23T14:31:55.067'),
('676328c8-2d59-4f7c-a0c7-b550734713f8','4da6fc7b-fd6f-12d7-5440-027c2aeec1b3','b0020001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('39c43af9-92ef-4629-9252-b560374057ac','c66a0377-8499-41b0-9957-8fe7a43a18b6','10fe18b5-5671-40f3-bf06-3d6f3a0a1f2d',N'Activa','2026-12-23T14:31:55.067'),
('4284141d-10ee-4080-a731-b5686e706271','c3f83ac4-3d04-46de-bc5d-fa8d8b7208b6','74007985-7ffe-4d00-99a0-999d3129f69d',N'Activa','2026-12-23T14:31:55.067'),
('278e1714-1e23-48d9-bb92-b57e8570666c','3720420e-ed5f-4ae1-bcf8-6408da6039dd','c0050001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('247ed7f7-0b53-4d88-9d38-b593da9af70b','78da8455-79d6-4f7b-8d45-c0e0947e0fea','c0050001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('21101974-7ce3-4760-b8bf-b5f2f786705f','c3f83ac4-3d04-46de-bc5d-fa8d8b7208b6','444aca47-67ca-4d06-a2ee-98764a86aa3a',N'Activa','2026-12-23T14:31:55.067'),
('1dc2aaeb-b37c-4384-9224-b66a9e35de23','0baea420-f0c0-aae1-7b49-132e8be7cb25','e5a0a915-443c-423a-8a54-2d0c16efaacc',N'Activa','2026-12-23T14:31:55.067'),
('d7a486d5-7591-4629-84f0-b67eee89aa67','676d15ee-52e5-fa34-1e4c-22defa78de46','530f726e-2565-4eed-8960-126a26c9f44b',N'Activa','2026-12-23T14:31:55.067'),
('9ffc563e-78ae-41bb-850e-b6863ef7c29f','779cfc42-52a6-4d82-a7c9-195bd0ab5bee','5b1b8234-ec00-49cf-88e7-b97e333b7506',N'Activa','2026-12-23T14:31:55.067'),
('6c5f2e98-7db9-49e3-a23b-b68a412253bc','c66a0377-8499-41b0-9957-8fe7a43a18b6','226be970-e50f-4c50-b257-359d92b49767',N'Activa','2026-12-23T14:31:55.067'),
('fd3448bd-2463-401d-a38b-b68e5c4c2e67','0baea420-f0c0-aae1-7b49-132e8be7cb25','98fd3450-5ffc-4079-9f5c-c935aa9bb6ea',N'Activa','2026-12-23T14:31:55.067'),
('0909e0a3-8e93-4f2b-a7d6-b6b8983887d5','1831e58c-19f7-45f1-9ca0-93b1f128295d','aa3bbf8b-17f4-45db-90d4-97c93cdbda57',N'Activa','2026-12-23T14:31:55.067'),
('7584da04-052e-4036-abdc-b6be266aef25','41d2a329-2e96-4a9b-857a-0eef24fb9858','c0010001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('00ebd425-a9e4-435c-8b9a-b6e58a7090dd','d73bc08c-06db-4ce0-b374-e676fad402b0','226be970-e50f-4c50-b257-359d92b49767',N'Activa','2026-12-23T14:31:55.067'),
('481b9d1e-b5ee-4619-842f-b6efaa1e75cf','8ca69f6c-45b9-42a5-a629-e674089a02d2','1f8b0c18-c99c-4ba3-8cb3-7f7ec30da2e0',N'Activa','2026-12-23T14:31:55.067'),
('c550aaaa-188d-4b9e-8de0-b6f0137a5c0c','e1b20322-a39a-4fad-b0d7-ce086fa2a887','1097e28c-4729-4809-ac8f-a231910e6426',N'Activa','2026-12-23T14:31:55.067'),
('b0d9dae1-5e57-40c4-9d3c-b7050da31cf5','dcb01fc2-513e-43f5-b800-42a8abcec769','5b1b8234-ec00-49cf-88e7-b97e333b7506',N'Activa','2026-12-23T14:31:55.067'),
('636bf2b6-d107-4c77-8378-b72463042dea','78da8455-79d6-4f7b-8d45-c0e0947e0fea','c0050001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('9342f37a-d03f-42fe-a8bb-b72e258b5ddc','9973337b-7e2a-4f1b-b6c6-4ba991c38f8f','3e6d49fe-0082-43ca-b61a-663a984378b4',N'Activa','2026-12-23T14:31:55.067'),
('7618c26b-4062-432e-97eb-b7a2b11a1cf5','1831e58c-19f7-45f1-9ca0-93b1f128295d','93318cda-351d-4196-a260-70e889d51276',N'Activa','2026-12-23T14:31:55.067'),
('43776112-c47c-490e-9b82-b7afc387fac2','cedacf6a-70a6-48b5-a327-061d3282659c','c0050001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('ce553f7f-793c-45ca-b3a6-b7c36e2f127e','4911ca6e-cf97-4970-9117-9d9ce5a06866','947c6dc3-658d-4411-a9a1-ac56e57457ac',N'Activa','2026-12-23T14:31:55.067'),
('c979f998-351d-4d51-be1c-b7c6b224521f','b2e7a95f-2f08-4e81-ab75-8eb1577676ae','c7286322-b0ad-4aa3-b080-811ceb0aad87',N'Activa','2026-12-23T14:31:55.067'),
('81fd68ca-f7d3-48b9-b8c9-b7ca8e1f57e7','51040a8b-c8cf-f38c-4c50-d458b3084edc','b0020001-0000-0000-0000-000000000011',N'Activa','2026-12-23T14:31:55.067'),
('545c2049-4a62-4c6c-9765-b7cb73381129','1d2311a0-4aa2-4329-8620-a6a523c95031','6630953c-02b5-44f1-beba-58df59279970',N'Activa','2026-12-23T14:31:55.067'),
('4f4a2c37-383f-4db8-a9d9-b81a8a4b524a','f008dc4b-33dc-4be8-b8bb-35b630b09f4c','90bf7d17-4abe-4250-8aae-6a4cfbe04288',N'Activa','2026-12-23T14:31:55.067'),
('038d5afb-76e4-45b8-8beb-b82d2b56194a','5108acae-5385-4c26-af35-0c518c515074','c0010001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('8852b6a7-0b97-4738-9cdd-b84021e7b85f','8fd3eae2-1875-416f-9747-06bb7b8d87b0','f8fec645-a22b-4e54-98e7-cb713d0e194c',N'Activa','2026-12-23T14:31:55.067'),
('8940aa2b-dbe4-4487-a8ba-b846f621fdd4','0cd7e5c4-2ebe-4025-9406-5c943c66817f','e3be6bff-a54c-4d8a-8496-ea02773dd551',N'Activa','2026-12-23T14:31:55.067'),
('3fda82ff-31cd-4ef7-b0ea-b852a6b2a568','7b5711cd-4ed5-4c6f-b328-ed0b29c22b41','a0e4fac5-32b9-4366-bbd9-fc0cd4ad3732',N'Activa','2026-12-23T14:31:55.067'),
('cc613fa2-795d-40ba-8c6f-b855e5597614','2f301a64-a908-40dc-a7c2-da9c0463262e','cc105f2f-7347-4f70-b941-6631e0fc92c8',N'Activa','2026-12-23T14:31:55.067'),
('e09d6a41-8e8e-45cb-b2ab-b87f2307906f','4da6fc7b-fd6f-12d7-5440-027c2aeec1b3','869cf256-e07a-48a0-b9f5-81c20a71d968',N'Activa','2026-12-23T14:31:55.067'),
('59f3e67e-5951-4bc4-b9ef-b8e24822065b','96ad81a0-22b8-4012-8352-34c8e1f73f0a','1a55ff35-85e6-4ba1-b17c-90bdd8c1453d',N'Activa','2026-12-23T14:31:55.067'),
('852d59a7-110b-457b-aacd-b91ca9522c5f','e13e1e19-1b1b-40ae-a659-e89301793f97','a25bf876-cb5d-4f56-9033-1abc8b196c46',N'Activa','2026-12-23T14:31:55.067'),
('00ecd9da-601e-4bdb-93e8-b9545f7c4e17','91ffb70e-9cad-435c-9878-5a1c35bf239b','c0070001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('3de867d4-cab6-4f18-af33-b97ae6e91e42','4a574336-3d5b-a24d-97e4-482a0a66bb7d','11c6d13f-c619-4df0-97c7-a27532223fb7',N'Activa','2026-12-23T14:31:55.067'),
('c582bc30-4837-487f-87d3-b97f0977cf9f','c179322d-6ffd-465d-8fb3-3a49d7da0022','c3eb502f-cecf-40fb-b988-c0282b872d7e',N'Activa','2026-12-23T14:31:55.067'),
('94a83e8e-6951-4f1f-9ba3-b982fa38fdfe','5626d32c-dfce-429f-b922-176d0f7ed253','2de9ff74-8edc-49a7-90d9-e9e0db5e36fb',N'Activa','2026-12-23T14:31:55.067'),
('d1927054-46fa-4441-9ade-b99e67a80254','a85a8f6f-6b38-9728-0499-34af212a08cf','ec611e93-b251-4777-8a4a-7f8dba649e21',N'Activa','2026-12-23T14:31:55.067'),
('6c75a289-0b6a-4f84-b9cc-b9bf41b4062b','d3199556-dad9-a1c6-9d5f-a5d693e35f20','869cf256-e07a-48a0-b9f5-81c20a71d968',N'Activa','2026-12-23T14:31:55.067'),
('691523ec-2465-4916-b087-b9e9b282c18e','2f301a64-a908-40dc-a7c2-da9c0463262e','c0010001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('3f7f6b96-9ec0-476a-97a8-b9fb6c41e863','8f5ca336-4c88-418f-8622-098b34a1c353','7d87dc0f-47b5-4308-a9de-e75fbfbd3844',N'Activa','2026-12-23T14:31:55.067'),
('cd134442-ab8e-462f-bfaa-ba1978f68e11','33628ca9-9227-4acb-a362-e3fa644f0b03','c0020001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('1c7335bd-4f52-47c4-a509-ba38a62dc4cf','7b5711cd-4ed5-4c6f-b328-ed0b29c22b41','2de9ff74-8edc-49a7-90d9-e9e0db5e36fb',N'Activa','2026-12-23T14:31:55.067'),
('5cdea8fc-cd89-450a-93b6-ba548a0874fa','d3922825-5461-4360-952c-edb5e2aaea11','c0010001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('6362da42-fb5d-4c58-b5f6-ba9159efe89e','46a8dd16-8b84-405c-821f-379080ced578','1b8c76c9-45d0-44e5-bc09-9d0946b1e18a',N'Activa','2026-12-23T14:31:55.067'),
('c641f533-955c-4fe6-9b1d-baaceea0f596','847d0c20-7f80-44ba-9328-3ad2578447ed','379f69cd-2430-466d-b239-b170dd160c40',N'Activa','2026-12-23T14:31:55.067'),
('64701014-1b75-469c-a709-bab7818abf9c','3720420e-ed5f-4ae1-bcf8-6408da6039dd','c0050001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('64720e64-c259-4707-9387-babc78c1ca52','33628ca9-9227-4acb-a362-e3fa644f0b03','c0020001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('68eddf6c-9e41-4704-b66b-bad223ac5d98','e2159c4f-f102-46ab-8b86-7b2be751fe22','c0020001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('c8508bf7-e504-4f3e-b2d5-badb7f5d2928','2f301a64-a908-40dc-a7c2-da9c0463262e','ede33b1c-a357-4dc5-b6cd-8620e7a11ece',N'Activa','2026-12-23T14:31:55.067'),
('65dac9ff-c928-4456-874d-baff5d2686a3','4911ca6e-cf97-4970-9117-9d9ce5a06866','d7919b78-5505-446d-b710-7418b3c71122',N'Activa','2026-12-23T14:31:55.067'),
('257a1b2f-9f21-447f-b639-bb031724b6f0','aa3e2733-664b-4114-be12-879dd786f0cd','c0060001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('ea31c7ba-0e38-42f7-ac48-bb235c48f5a5','4ee4e233-f823-4da6-baf8-be04fab4e044','7efd5919-8184-4103-89b1-f339f585809e',N'Activa','2026-12-23T14:31:55.067'),
('558ffab5-cf18-449e-8f8d-bb5b98aa8e82','c3d13ca1-8931-4cfe-997a-5f908cc507a6','5b1b8234-ec00-49cf-88e7-b97e333b7506',N'Activa','2026-12-23T14:31:55.067'),
('9ed122a4-891c-4ddf-bd13-bb65158ac415','2e836eb2-04c4-f662-5b3e-d1e8ba5b6791','97b82d1d-0f0c-4793-b771-7cb801ba66b4',N'Activa','2026-12-23T14:31:55.067'),
('44750758-34c6-4c0b-815b-bb882fe9ce9c','526e22ba-ac7c-402a-af04-0cde97f3e6c3','3a2da7be-802e-4514-bb1f-bcc4b95b03f3',N'Activa','2026-12-23T14:31:55.067'),
('6473d3d4-f9d3-4134-8e76-bb8952fec8a0','52341011-2a40-c95e-de6a-13b36a955f9c','530f726e-2565-4eed-8960-126a26c9f44b',N'Activa','2026-12-23T14:31:55.067'),
('30f3ee58-77f6-4765-ad98-bbb8a614f7bf','220deab1-ebd8-4024-9921-2658c894201f','43e3a386-c6ee-4362-b059-25a64e6a0822',N'Activa','2026-12-23T14:31:55.067'),
('327cfbb8-4818-455a-9149-bc0c217a8b39','ca6f1672-e348-cbbf-36cc-40dbf6a55051','b0020001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('50c0a78d-6c90-483b-82a6-bc1040605443','a88a52ac-59f5-4021-8f15-ab77e46d7a1c','6f34fe27-3a93-4693-b2ae-489b5633902b',N'Activa','2026-12-23T14:31:55.067'),
('211a3fd2-2e09-4be5-9627-bc1bd5fa393d','fe1a8dfb-1962-473e-8247-27434eb3ba23','43e3a386-c6ee-4362-b059-25a64e6a0822',N'Activa','2026-12-23T14:31:55.067'),
('288a5029-a832-4b39-b0a6-bc1e55e85eab','1777ce92-7fda-1005-8a15-544fe948adac','98fd3450-5ffc-4079-9f5c-c935aa9bb6ea',N'Activa','2026-12-23T14:31:55.067'),
('9a546483-1b74-4de2-9a11-bc26a8189cd9','5108acae-5385-4c26-af35-0c518c515074','dbe34262-771a-4807-a417-0657eb66fd6b',N'Activa','2026-12-23T14:31:55.067'),
('0e9666a1-7e8a-4060-b4ec-bc33d8fc87a0','9ba9a5fb-c3b8-b2f1-1e78-ce7857bec81c','b0020001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('fc630360-b656-4234-a207-bc8f0015d63a','ce37ed95-3be9-4eec-92e9-a03933f8d4e0','c0030001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('48c03eae-40b2-4b9e-b606-bcb318db3532','05de2cba-6697-4254-9f10-267a1268b590','c0070001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('8ae54999-1270-43ef-a38e-bcd56c613e9e','779cfc42-52a6-4d82-a7c9-195bd0ab5bee','2bc336ec-7170-46bc-b6f4-94a6c856e8b4',N'Activa','2026-12-23T14:31:55.067'),
('75c4fb2b-b4ae-4df3-be7a-bced5f2c988e','af2ae2a7-52b1-4c96-9471-b32c9daa480a','88939ecd-7b36-4815-9a1d-f87d805c3236',N'Activa','2026-12-23T14:31:55.067'),
('91e0db90-e344-40a4-84a3-bd2cb0147da5','1d2311a0-4aa2-4329-8620-a6a523c95031','88bc2a18-6331-4545-adc5-5083fb7b86ec',N'Activa','2026-12-23T14:31:55.067'),
('6c598179-a300-40b4-8cc4-bd3c8340abd6','b0eaf055-f890-4d0c-9cca-acbb6d70bfcf','cbec1b80-bc8c-4f4d-889a-02ffa985d5ab',N'Activa','2026-12-23T14:31:55.067'),
('38681304-aebc-446a-b351-bd5327270fa4','252109c1-9e48-457f-bcea-92360ad760b8','c0030001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('11905a9f-a1ce-4ea9-9560-bd68a6c145eb','3720420e-ed5f-4ae1-bcf8-6408da6039dd','20343bcb-78f9-4151-923d-56049f795e32',N'Activa','2026-12-23T14:31:55.067'),
('a3b29ce8-1279-40c7-ad43-bd6c575c0495','e2159c4f-f102-46ab-8b86-7b2be751fe22','c0020001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('eb28a952-73c8-4a41-b3e2-bd8667d4faf7','847d0c20-7f80-44ba-9328-3ad2578447ed','90bf7d17-4abe-4250-8aae-6a4cfbe04288',N'Activa','2026-12-23T14:31:55.067'),
('99899fda-1c6e-495e-a5b5-bd870eed4f67','41d2a329-2e96-4a9b-857a-0eef24fb9858','c0010001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('44619545-1378-40ba-85b7-bd90ddf73645','a85a8f6f-6b38-9728-0499-34af212a08cf','6bc49248-b494-4ac5-bcad-6d74418343d5',N'Activa','2026-12-23T14:31:55.067'),
('038486f2-4d60-4a45-874f-bd94cf306d9f','91ffb70e-9cad-435c-9878-5a1c35bf239b','c0070001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('3907bde4-690d-48f1-8582-bdb9f91dd28e','3c35ac6e-af41-4273-a7c5-1a4a9ede2340','c0020001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('a2d525ef-88fd-4b38-a377-bdc84058bed0','d9ce63ee-ffa6-4408-8225-04cb009cd34e','c0030001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('0a4e3ebc-ab32-47c0-838c-bde03690f192','42f9e2e2-b145-4be5-b5bd-d61d4f0f399c','c0050001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('f0d6e494-79a1-4ad1-8fb2-bdf60d5af8d7','278b68bf-0f18-4110-b22d-7ad20f384957','c0060001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('cf519abe-e1a2-4ba8-bd49-be02481b4b12','51d2bb5b-ed91-e4f9-3e03-9a387c8481db','ec611e93-b251-4777-8a4a-7f8dba649e21',N'Activa','2026-12-23T14:31:55.067'),
('510cf81a-c3a9-4aff-8e28-be0f58a571ae','278b68bf-0f18-4110-b22d-7ad20f384957','647f012f-3ead-441a-b308-4a319d8b1dc8',N'Activa','2026-12-23T14:31:55.067'),
('77c97412-d397-4add-9960-be3cf6a89a69','7b5711cd-4ed5-4c6f-b328-ed0b29c22b41','c0070001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('c232097a-4705-4b06-916e-be3e8dbe52c0','9973337b-7e2a-4f1b-b6c6-4ba991c38f8f','c0070001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('8ef0cd82-518a-4f36-aeb0-be77a33fad4b','efb5229e-a95b-4a5d-b35d-27400d805862','1a55ff35-85e6-4ba1-b17c-90bdd8c1453d',N'Activa','2026-12-23T14:31:55.067'),
('5792a62c-9589-466a-a3e2-be835bf35abe','4da49369-fc25-4462-9160-585cf0fdf471','c0070001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('6abec377-676a-4bb0-b20c-be92f66492ae','dcb01fc2-513e-43f5-b800-42a8abcec769','c0020001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('29cb5bcf-ef9a-4209-b038-be99bab56944','8fd3eae2-1875-416f-9747-06bb7b8d87b0','d2214227-a5b1-4bc6-8547-2c4c07f282bf',N'Activa','2026-12-23T14:31:55.067'),
('22c2c369-0519-4c5c-bd42-be9e482d4c76','676d15ee-52e5-fa34-1e4c-22defa78de46','b0020001-0000-0000-0000-000000000007',N'Activa','2026-12-23T14:31:55.067'),
('0f4e88c3-3ec1-4257-b8a1-bea333ba8232','416e8e78-0115-3a92-5072-2cff6b421220','46d0564c-f2e7-4e7c-a4ec-82321ff02861',N'Activa','2026-12-23T14:31:55.067'),
('16420075-a7a2-448c-9e1b-bea84a2c5c15','95ae7f78-1090-490d-bd20-31f38427d8f1','c0020001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('b13f94d9-fc04-4ea1-8d40-beb164b05d1a','2f301a64-a908-40dc-a7c2-da9c0463262e','88bc2a18-6331-4545-adc5-5083fb7b86ec',N'Activa','2026-12-23T14:31:55.067'),
('32c51c41-7b42-4248-aeb3-bef62588717f','c3f83ac4-3d04-46de-bc5d-fa8d8b7208b6','741fc130-b89a-4b60-96a0-05953ff7cf83',N'Activa','2026-12-23T14:31:55.067'),
('7eace3a5-8638-4bf5-ad97-bf2b8040f4af','52f8e7c5-3242-43cf-ba10-ac3c2ab33f33','c0010001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('f9ddffa9-783a-478c-817d-bf52db04467d','21b6bbc7-a99c-4671-8da3-992ba17a2b5d','c0010001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('fcd8ea14-ba5a-4eed-add2-bf91f2316f98','af2ae2a7-52b1-4c96-9471-b32c9daa480a','1097e28c-4729-4809-ac8f-a231910e6426',N'Activa','2026-12-23T14:31:55.067'),
('f2bab84d-2b70-4477-8eb7-bfbd7072faf7','246eafe2-239f-460f-a079-9b600e55b96f','9e1e690f-bf76-43f1-ab07-44e3aac48aa9',N'Activa','2026-12-23T14:31:55.067'),
('f55785f8-def2-4b21-8caa-bfdc00202ca4','5626d32c-dfce-429f-b922-176d0f7ed253','a0e4fac5-32b9-4366-bbd9-fc0cd4ad3732',N'Activa','2026-12-23T14:31:55.067'),
('fee42f92-d441-4505-ae46-bfe1e4a9bc53','c179322d-6ffd-465d-8fb3-3a49d7da0022','c0050001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('81d24a5e-c59c-4ed4-9a96-c013abfe6b80','51040a8b-c8cf-f38c-4c50-d458b3084edc','6bc49248-b494-4ac5-bcad-6d74418343d5',N'Activa','2026-12-23T14:31:55.067'),
('055da44f-05bc-47f1-905c-c0168b87376f','d9ce63ee-ffa6-4408-8225-04cb009cd34e','c0030001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('7fb60746-53f6-43a4-89fb-c02162f98612','5b1af946-a3e4-49e6-8c9b-b8acabdd093b','e3be6bff-a54c-4d8a-8496-ea02773dd551',N'Activa','2026-12-23T14:31:55.067'),
('f5884f4c-a3fb-4afd-9dce-c03561200e85','0daebe7f-43ee-444b-8465-c78414dadf07','e3be6bff-a54c-4d8a-8496-ea02773dd551',N'Activa','2026-12-23T14:31:55.067'),
('30d53bd2-2d6f-4936-a6c9-c03ce28b004b','54b5e538-8ef1-43f2-bc0b-7084ef3461d7','c0070001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('e1d3ea44-83f2-49c3-9535-c048eeee2b0f','cc030b92-9c8b-4e29-93fc-bc495b06447e','11f0882c-ae9a-4b64-928b-698e03f6433a',N'Activa','2026-12-23T14:31:55.067'),
('32a5db02-4c9c-4e62-9f13-c05064e44dc5','278b68bf-0f18-4110-b22d-7ad20f384957','c0060001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('b339474a-c3b6-4b32-83f2-c0675cea1a3b','cedacf6a-70a6-48b5-a327-061d3282659c','e3be6bff-a54c-4d8a-8496-ea02773dd551',N'Activa','2026-12-23T14:31:55.067'),
('6df87ce8-8f1c-43df-8658-c06ff2768567','1240f2ec-b0a2-43d8-ac7c-132b0d98ec54','c0050001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('98df54f6-26ee-4269-9a4b-c0748c034c69','cfaa697f-a1cc-e739-5ff3-d0b1adbfff3a','b0020001-0000-0000-0000-000000000009',N'Activa','2026-12-23T14:31:55.067'),
('7edadfb4-a0dc-424a-8ea7-c08d123df3df','30335619-eb45-4e4d-8406-cb7506811ce0','6f34fe27-3a93-4693-b2ae-489b5633902b',N'Activa','2026-12-23T14:31:55.067'),
('11d1fae9-42cd-4639-936b-c0a942929c97','af2ae2a7-52b1-4c96-9471-b32c9daa480a','c0060001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('454f8358-b4de-4cb2-bec3-c0b7abaedf9b','c940757a-80f7-4bf1-ad01-3f3e292c176e','c0070001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('7162d3cb-4472-4cc4-a39a-c0f3bd618d4e','52f8e7c5-3242-43cf-ba10-ac3c2ab33f33','ede33b1c-a357-4dc5-b6cd-8620e7a11ece',N'Activa','2026-12-23T14:31:55.067'),
('ebd641f7-8dd5-4dfd-8409-c1051af24631','e1b20322-a39a-4fad-b0d7-ce086fa2a887','1bf03008-cc9c-4d98-9b39-ff4f79e635dc',N'Activa','2026-12-23T14:31:55.067'),
('8b4a218c-6f63-450f-ba3e-c10b8ee38bc6','74b39207-e54a-4645-a7db-f2f05b43155f','c0050001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('bff59b81-954d-4003-ab1a-c1149f7344a4','7b5711cd-4ed5-4c6f-b328-ed0b29c22b41','c0070001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('22408e30-6e42-4354-814b-c12c6f29d3f2','fe1a8dfb-1962-473e-8247-27434eb3ba23','b83894c5-bfff-41c7-9312-7b0dd1dcd1af',N'Activa','2026-12-23T14:31:55.067'),
('d32dc307-dd5d-49f9-b308-c137ccefe05e','416e8e78-0115-3a92-5072-2cff6b421220','b0020001-0000-0000-0000-000000000009',N'Activa','2026-12-23T14:31:55.067'),
('e18328c6-6746-441b-91b5-c165865b2d1d','60503d79-7b3d-4aa9-94a3-70cdad67c945','d49a1f85-721d-479a-824a-791621b666be',N'Activa','2026-12-23T14:31:55.067'),
('cf9912f7-06c4-471b-9bd3-c16def29eb42','b0eaf055-f890-4d0c-9cca-acbb6d70bfcf','2616b206-787a-4a53-9a13-85001582c72e',N'Activa','2026-12-23T14:31:55.067'),
('7187f19b-6829-4b3f-8b01-c16e65d617a2','1831e58c-19f7-45f1-9ca0-93b1f128295d','5bc41480-0156-407e-8e19-8c51128f58d6',N'Activa','2026-12-23T14:31:55.067'),
('87427efc-7955-4398-97aa-c171442099d8','6fba10b1-3bc8-480a-9a3e-d78c3927e1b3','c0060001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('f43d66df-e517-4d83-b263-c1740498505d','75275d84-b8d7-dc53-e746-568e12d291d0','1a55ff35-85e6-4ba1-b17c-90bdd8c1453d',N'Activa','2026-12-23T14:31:55.067'),
('43334c90-c896-4184-8450-c17f90413a87','d7a297f3-4359-4431-a13b-2fedce35768a','5b1b8234-ec00-49cf-88e7-b97e333b7506',N'Activa','2026-12-23T14:31:55.067'),
('1755f46c-86c3-406b-9f8c-c1821126d06a','51d2bb5b-ed91-e4f9-3e03-9a387c8481db','b0020001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('546304c0-ca1c-4bca-acc3-c19279e55ca0','d46995f6-fcea-4b23-a251-9f6c7e2a6fcf','c0020001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('624dfeac-942f-4a72-a55e-c1db634e0af2','5108acae-5385-4c26-af35-0c518c515074','c0010001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('17694fad-9611-48c5-921a-c201358232b8','96ad81a0-22b8-4012-8352-34c8e1f73f0a','c0030001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('f3498f3e-84fd-4b62-89de-c21a0b8e9b1f','246eafe2-239f-460f-a079-9b600e55b96f','20418072-c776-4d01-b316-7460b6b42ee8',N'Activa','2026-12-23T14:31:55.067'),
('9c9bdb3b-5cfa-4976-9bf1-c23e6e61c794','9973337b-7e2a-4f1b-b6c6-4ba991c38f8f','c0070001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('de708152-7017-45f3-a5de-c246d7173757','a43e08e6-42e1-457c-989d-eb3ade465e1e','c6f17af2-5e99-4d7a-bdeb-688f0e28536a',N'Activa','2026-12-23T14:31:55.067'),
('de2e3997-a197-430b-a0c8-c2692f85887d','acc0b633-c1a2-4b58-8f0b-1b1a5ec420c3','c0010001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('a803530e-e10a-4d1d-b50f-c26a96eb1b40','6fba10b1-3bc8-480a-9a3e-d78c3927e1b3','1bf03008-cc9c-4d98-9b39-ff4f79e635dc',N'Activa','2026-12-23T14:31:55.067'),
('446245c6-5605-4beb-9469-c283208893e0','61abf283-884b-43de-b64c-6c3d8577828a','1097e28c-4729-4809-ac8f-a231910e6426',N'Activa','2026-12-23T14:31:55.067'),
('cc6c3cda-e347-45b3-aace-c286bd24b7c6','c940757a-80f7-4bf1-ad01-3f3e292c176e','c0070001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('41e9d4ac-8d35-4d7f-860d-c2f33c13f03e','c3d13ca1-8931-4cfe-997a-5f908cc507a6','c0020001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('5e7b822d-e205-42fa-9dbb-c32e81a879c0','e2159c4f-f102-46ab-8b86-7b2be751fe22','c275b606-b8f9-4484-8485-800f214fd1f6',N'Activa','2026-12-23T14:31:55.067'),
('41b5da73-1726-4fff-b03c-c336db6a3fbf','1240f2ec-b0a2-43d8-ac7c-132b0d98ec54','da3d46b8-cb99-46b4-bdc9-51ad616467c6',N'Activa','2026-12-23T14:31:55.067'),
('a50a339a-ac2a-4a9f-9e5e-c3445e96c449','52f8e7c5-3242-43cf-ba10-ac3c2ab33f33','eee1ed4d-43d6-4df8-af52-138e5ca46957',N'Activa','2026-12-23T14:31:55.067'),
('b15f5af7-d702-47ac-85c4-c3719d524727','30335619-eb45-4e4d-8406-cb7506811ce0','f8fec645-a22b-4e54-98e7-cb713d0e194c',N'Activa','2026-12-23T14:31:55.067'),
('b567b9b3-ecc0-4177-83e4-c3721a45fdca','1d2311a0-4aa2-4329-8620-a6a523c95031','c0010001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('be2786ad-be2e-4440-a053-c3799c707254','4a574336-3d5b-a24d-97e4-482a0a66bb7d','b0020001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('9a5020bd-5a0f-4d01-be6c-c39fb1027875','30335619-eb45-4e4d-8406-cb7506811ce0','83e76f4c-77e5-4b5d-be50-a4bfbd7fff33',N'Activa','2026-12-23T14:31:55.067'),
('a9defa00-e346-4665-8dbc-c3be8192166c','d46995f6-fcea-4b23-a251-9f6c7e2a6fcf','4b9d2b71-cd75-4ce7-a528-e71be086e761',N'Activa','2026-12-23T14:31:55.067'),
('f1f1ad40-cf66-4c27-b118-c3d5ffee025d','05de2cba-6697-4254-9f10-267a1268b590','3e6d49fe-0082-43ca-b61a-663a984378b4',N'Activa','2026-12-23T14:31:55.067'),
('485d68e6-b8d0-4474-8a97-c3e2f0fd9bd2','5b1af946-a3e4-49e6-8c9b-b8acabdd093b','20343bcb-78f9-4151-923d-56049f795e32',N'Activa','2026-12-23T14:31:55.067'),
('856647e2-e063-452a-9dc2-c3e9c2095213','6fba10b1-3bc8-480a-9a3e-d78c3927e1b3','c0060001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('d186c61b-fad1-4268-9306-c3f374f03a87','490debb7-7ec5-d909-7c50-93ec9be61319','b0020001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('78986cfa-3947-4a38-88c3-c403fa08f56e','1831e58c-19f7-45f1-9ca0-93b1f128295d','15e92930-bebc-4a64-aad3-0c93a962f64f',N'Activa','2026-12-23T14:31:55.067'),
('b2718094-a45b-4a5d-996b-c405a62d9856','3758fa65-27eb-4700-bd01-5ee280816fc8','c0020001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('3a6b4171-13d9-4bc7-beb3-c40f98960598','1240f2ec-b0a2-43d8-ac7c-132b0d98ec54','e3be6bff-a54c-4d8a-8496-ea02773dd551',N'Activa','2026-12-23T14:31:55.067'),
('2b8f1b42-4750-43bf-a4cf-c4286eb23c8d','54b5e538-8ef1-43f2-bc0b-7084ef3461d7','3e6d49fe-0082-43ca-b61a-663a984378b4',N'Activa','2026-12-23T14:31:55.067'),
('bf339eb5-673c-4360-b2da-c431c1733cd9','41d2a329-2e96-4a9b-857a-0eef24fb9858','1029af25-c609-4403-ab01-1bdd6173a2f6',N'Activa','2026-12-23T14:31:55.067'),
('ad1b7253-1244-432a-9449-c446d47e4f04','c3f83ac4-3d04-46de-bc5d-fa8d8b7208b6','93318cda-351d-4196-a260-70e889d51276',N'Activa','2026-12-23T14:31:55.067'),
('bfedbe17-7814-4414-a459-c4653802514a','b0eaf055-f890-4d0c-9cca-acbb6d70bfcf','c0070001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('1291fba1-169c-46c6-99f9-c481787037d1','cedacf6a-70a6-48b5-a327-061d3282659c','c6f17af2-5e99-4d7a-bdeb-688f0e28536a',N'Activa','2026-12-23T14:31:55.067'),
('61f301a3-6070-4476-ac49-c49aa6be0672','05de2cba-6697-4254-9f10-267a1268b590','4ccb4255-dcdf-448e-9985-10b1fa8b1a53',N'Activa','2026-12-23T14:31:55.067'),
('256b6d55-d02a-4fe9-909d-c4a40ba43471','61abf283-884b-43de-b64c-6c3d8577828a','f8fec645-a22b-4e54-98e7-cb713d0e194c',N'Activa','2026-12-23T14:31:55.067'),
('2e68ff0c-bcce-4b36-8c19-c4a575efdad6','c940757a-80f7-4bf1-ad01-3f3e292c176e','cfd0ed0b-3753-4ce6-bb08-66d558019165',N'Activa','2026-12-23T14:31:55.067'),
('5b4b4f28-c816-4236-b18e-c4c6c15abdd2','0daebe7f-43ee-444b-8465-c78414dadf07','379f69cd-2430-466d-b239-b170dd160c40',N'Activa','2026-12-23T14:31:55.067'),
('413d80e9-515e-452a-8103-c4cf0c1635fe','779cfc42-52a6-4d82-a7c9-195bd0ab5bee','10fe18b5-5671-40f3-bf06-3d6f3a0a1f2d',N'Activa','2026-12-23T14:31:55.067'),
('3d93492c-b42a-491f-b47f-c4d68ca8a66c','1d2311a0-4aa2-4329-8620-a6a523c95031','a352a788-b8b6-4057-b72d-797883f2f349',N'Activa','2026-12-23T14:31:55.067'),
('f5a8459d-0879-4290-bd7f-c51167b6caea','4ee4e233-f823-4da6-baf8-be04fab4e044','cc105f2f-7347-4f70-b941-6631e0fc92c8',N'Activa','2026-12-23T14:31:55.067'),
('6a5d77d3-f96c-4be7-a252-c5451d2b82dd','4a574336-3d5b-a24d-97e4-482a0a66bb7d','b0020001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('a12316f4-90fc-4f56-8f29-c55208d68e9a','4f51d84e-cea7-49a3-8738-7acc694f5811','ede33b1c-a357-4dc5-b6cd-8620e7a11ece',N'Activa','2026-12-23T14:31:55.067'),
('d24e6ae9-9c98-400f-94cb-c55e0b2a5e1b','e6f1671b-9d3e-43e7-b925-943ceff8bf02','a0e4fac5-32b9-4366-bbd9-fc0cd4ad3732',N'Activa','2026-12-23T14:31:55.067'),
('6d61e735-d073-44ba-97da-c5633520a5e2','52f8e7c5-3242-43cf-ba10-ac3c2ab33f33','c0010001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('419dad51-0f20-45df-8cf0-c57f935235e4','acc0b633-c1a2-4b58-8f0b-1b1a5ec420c3','c0010001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('e32f3606-0006-45b6-aaeb-c589684e8c8b','78da8455-79d6-4f7b-8d45-c0e0947e0fea','1f8b0c18-c99c-4ba3-8cb3-7f7ec30da2e0',N'Activa','2026-12-23T14:31:55.067'),
('bd1fee91-47f1-4b58-87a7-c58ae7987773','4ee4e233-f823-4da6-baf8-be04fab4e044','c0010001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('a3d0c71c-df54-42d5-a6e7-c59453b300a1','1777ce92-7fda-1005-8a15-544fe948adac','ec611e93-b251-4777-8a4a-7f8dba649e21',N'Activa','2026-12-23T14:31:55.067'),
('6d391d01-0414-4661-9864-c5a5e61e16e8','a88a52ac-59f5-4021-8f15-ab77e46d7a1c','1097e28c-4729-4809-ac8f-a231910e6426',N'Activa','2026-12-23T14:31:55.067'),
('8f2e6b92-47cc-44e2-b004-c5ca810f7f81','79e10497-d66d-445e-8528-67ab8b3f78f8','cc105f2f-7347-4f70-b941-6631e0fc92c8',N'Activa','2026-12-23T14:31:55.067'),
('10094109-755b-4e59-a9dd-c5cc44867a68','2f301a64-a908-40dc-a7c2-da9c0463262e','c0010001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('5de9ea35-4c71-4147-9003-c5cee8c299ef','0cd7e5c4-2ebe-4025-9406-5c943c66817f','1f8b0c18-c99c-4ba3-8cb3-7f7ec30da2e0',N'Activa','2026-12-23T14:31:55.067'),
('0a996e8f-3b13-4d22-b615-c5dbae60b35c','0913bd68-707d-4a4f-9f4a-6b2544d57259','c0020001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('01cc5acd-613f-4ef9-936e-c5f13a8af975','d9ce63ee-ffa6-4408-8225-04cb009cd34e','741fc130-b89a-4b60-96a0-05953ff7cf83',N'Activa','2026-12-23T14:31:55.067'),
('03909886-a6b5-437a-9390-c5fab4f39563','21b6bbc7-a99c-4671-8da3-992ba17a2b5d','c0010001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('ec93a265-64c0-45c9-a64f-c607f138c908','21b6bbc7-a99c-4671-8da3-992ba17a2b5d','20418072-c776-4d01-b316-7460b6b42ee8',N'Activa','2026-12-23T14:31:55.067'),
('ae2ae002-43ec-4095-8f88-c651c16da910','e1b20322-a39a-4fad-b0d7-ce086fa2a887','d7919b78-5505-446d-b710-7418b3c71122',N'Activa','2026-12-23T14:31:55.067'),
('2b56549a-cbb4-47ee-8adf-c65c439fcac3','21b6bbc7-a99c-4671-8da3-992ba17a2b5d','6630953c-02b5-44f1-beba-58df59279970',N'Activa','2026-12-23T14:31:55.067'),
('b8397176-7d38-4d9c-b290-c664bca0492f','d3199556-dad9-a1c6-9d5f-a5d693e35f20','cddd8381-1d33-4f29-a9cc-cea3b0891478',N'Activa','2026-12-23T14:31:55.067'),
('1b794913-c3c6-483c-a247-c6926f5f85df','e1b20322-a39a-4fad-b0d7-ce086fa2a887','647f012f-3ead-441a-b308-4a319d8b1dc8',N'Activa','2026-12-23T14:31:55.067'),
('4dd0d8cd-5c97-46ba-8c55-c6ab5e019fca','96ad81a0-22b8-4012-8352-34c8e1f73f0a','c0030001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('1e6be55d-5ec6-4a7e-82dc-c6b5bb19d933','78da8455-79d6-4f7b-8d45-c0e0947e0fea','c0050001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('240be014-c224-42df-aed2-c6b9ea90e767','7b5711cd-4ed5-4c6f-b328-ed0b29c22b41','4ccb4255-dcdf-448e-9985-10b1fa8b1a53',N'Activa','2026-12-23T14:31:55.067'),
('a1b05e2c-5f35-4515-99f7-c6c05c48d55c','a8d88bdb-8ca5-4ae8-a870-52b24ada1158','c0020001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('de797c78-a290-4b89-a819-c6d2891ec55a','490debb7-7ec5-d909-7c50-93ec9be61319','b0020001-0000-0000-0000-000000000010',N'Activa','2026-12-23T14:31:55.067'),
('892f1893-9899-4c45-a8e1-c6ff067b8141','c58347d2-3e81-4ba8-b0ae-c2061e938663','7063542d-09c9-4528-9321-d440971992f7',N'Activa','2026-12-23T14:31:55.067'),
('0723b29f-0d37-4e49-ba10-c718d6c42bfc','2452516d-5d24-4d9d-8299-ed8b2ab6fe86','1b8c76c9-45d0-44e5-bc09-9d0946b1e18a',N'Activa','2026-12-23T14:31:55.067'),
('18cc5ff1-7041-4bdf-93bd-c7195394a127','d73bc08c-06db-4ce0-b374-e676fad402b0','10fe18b5-5671-40f3-bf06-3d6f3a0a1f2d',N'Activa','2026-12-23T14:31:55.067'),
('816b4ca9-b52c-4868-9895-c71a6f28d01f','af2ae2a7-52b1-4c96-9471-b32c9daa480a','c0060001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('70ed2038-69ea-4cb1-9359-c764f287a1bd','b9c8f408-ef98-74fa-cdd8-b8b173be2af5','cddd8381-1d33-4f29-a9cc-cea3b0891478',N'Activa','2026-12-23T14:31:55.067'),
('b026289c-b5d6-483d-9d2e-c77859fe87d1','51d2bb5b-ed91-e4f9-3e03-9a387c8481db','b0020001-0000-0000-0000-000000000011',N'Activa','2026-12-23T14:31:55.067'),
('bcc0ec74-8699-407d-ac6f-c7832d094a2e','cfaa697f-a1cc-e739-5ff3-d0b1adbfff3a','b0020001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('233c07ff-4814-468b-816b-c784fd09371f','74b39207-e54a-4645-a7db-f2f05b43155f','c0050001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('e702e477-4f62-452e-9da0-c7a5e3d1253a','5626d32c-dfce-429f-b922-176d0f7ed253','c0070001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('4f642c47-c426-4924-8f60-c7ca2ac2b4c7','9973337b-7e2a-4f1b-b6c6-4ba991c38f8f','c0070001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('3f4107d5-7602-4cc5-84c4-c7e39099eb06','05de2cba-6697-4254-9f10-267a1268b590','c7286322-b0ad-4aa3-b080-811ceb0aad87',N'Activa','2026-12-23T14:31:55.067'),
('2cd3fe98-77a0-4047-aa39-c7f7d38c5ac1','0daebe7f-43ee-444b-8465-c78414dadf07','c0050001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('4d53b5c8-e627-4382-b1ba-c82cb5a14acc','5960d6df-7dfa-4da7-8689-37504d62d1e2','727e7150-4ade-4a25-870e-62af6ba50f52',N'Activa','2026-12-23T14:31:55.067'),
('03a002de-0d98-4708-b566-c888d74f588d','46a8dd16-8b84-405c-821f-379080ced578','c0010001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('e5616ecb-292f-43dd-b058-c88f4703db5e','dcb01fc2-513e-43f5-b800-42a8abcec769','5bcadc37-9022-4108-b601-57347154ad27',N'Activa','2026-12-23T14:31:55.067'),
('0efdd1ec-73a1-418d-a405-c894e6512817','dcb01fc2-513e-43f5-b800-42a8abcec769','2bc336ec-7170-46bc-b6f4-94a6c856e8b4',N'Activa','2026-12-23T14:31:55.067'),
('dc94a69c-5d5e-4283-ab77-c8a6022eae06','af2ae2a7-52b1-4c96-9471-b32c9daa480a','6565fc71-03ed-4bbc-b741-0d483368e6d1',N'Activa','2026-12-23T14:31:55.067'),
('a70f5723-fd83-4efa-9133-c8aede9370d7','51040a8b-c8cf-f38c-4c50-d458b3084edc','b0020001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('377e0bf3-0d7d-431b-991a-c8b715ec66b4','a85a8f6f-6b38-9728-0499-34af212a08cf','46d0564c-f2e7-4e7c-a4ec-82321ff02861',N'Activa','2026-12-23T14:31:55.067'),
('c198b23b-fa2b-4cce-a88e-c8b84d2648bf','a43e08e6-42e1-457c-989d-eb3ade465e1e','da3d46b8-cb99-46b4-bdc9-51ad616467c6',N'Activa','2026-12-23T14:31:55.067'),
('ad1a54e5-0b52-4b36-ad70-c8d60b3559bd','9973337b-7e2a-4f1b-b6c6-4ba991c38f8f','c0070001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('e642ef4f-ad6d-4a47-b8fc-c8dab20897b5','adcd8088-ff8c-44a3-8858-ab4bd702d222','c0070001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('1988165f-a98c-43e9-b163-c8e3e5b4f3dc','52341011-2a40-c95e-de6a-13b36a955f9c','b0020001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('b8d1ffdf-ff7b-4fd6-acbb-c9004114fde3','aa3e2733-664b-4114-be12-879dd786f0cd','c0060001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('a2111ea8-d68d-4812-a83b-c91477136f6b','a8d88bdb-8ca5-4ae8-a870-52b24ada1158','82df2b81-ce19-4760-b205-cf8abc114efe',N'Activa','2026-12-23T14:31:55.067'),
('43950e50-90fe-4769-aaeb-c91e68ff2fa4','0913bd68-707d-4a4f-9f4a-6b2544d57259','5321cc86-ede0-495a-a489-322ca2d71af5',N'Activa','2026-12-23T14:31:55.067'),
('9daf3d01-ded8-41e4-9738-c9213c1e58fe','46a8dd16-8b84-405c-821f-379080ced578','20418072-c776-4d01-b316-7460b6b42ee8',N'Activa','2026-12-23T14:31:55.067'),
('7edaf5de-1d8c-4839-a477-c946c6b64255','fde1bc01-2694-4f96-844f-c1f16d238b85','1a55ff35-85e6-4ba1-b17c-90bdd8c1453d',N'Activa','2026-12-23T14:31:55.067'),
('52519bd6-283c-4d65-bc3e-c949eb4dbeb9','e13e1e19-1b1b-40ae-a659-e89301793f97','c0070001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('7917c532-23a0-41ea-b6fd-c94db46085a9','8fd3eae2-1875-416f-9747-06bb7b8d87b0','5c0eef9c-f526-4fcb-a3cc-3c035506ed80',N'Activa','2026-12-23T14:31:55.067'),
('cecb9241-0955-4f2b-9e1b-c97758554c78','dbffeaf0-c489-4f40-b502-e6d2ec4b815d','c0030001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('1c0392c4-047b-4e61-8669-c9afa92e48a5','ce37ed95-3be9-4eec-92e9-a03933f8d4e0','741fc130-b89a-4b60-96a0-05953ff7cf83',N'Activa','2026-12-23T14:31:55.067'),
('1362898e-67ca-434f-8a64-c9de92516f13','c3d13ca1-8931-4cfe-997a-5f908cc507a6','c0020001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('bc7562b9-beb3-48e1-ab63-c9fb598a4182','6b103a01-8a9d-e27a-e729-cd71157c2a97','b0020001-0000-0000-0000-000000000012',N'Activa','2026-12-23T14:31:55.067'),
('271a5a45-a5bf-4119-9d04-ca0c49b4b7ba','1777ce92-7fda-1005-8a15-544fe948adac','1989f07c-aef2-4eda-b98a-7562984acb46',N'Activa','2026-12-23T14:31:55.067'),
('8cf4ccd0-26a2-4439-b0ce-ca21e205f59d','f9e5c16b-bf0c-4381-a7a9-f6ed61cb031f','1097e28c-4729-4809-ac8f-a231910e6426',N'Activa','2026-12-23T14:31:55.067'),
('9f28c002-08fe-4f6f-975f-ca225151ca4c','52341011-2a40-c95e-de6a-13b36a955f9c','b0020001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('4a176323-7b41-4be9-bbf1-ca3772e2d423','f24b9308-0733-e649-2cad-803487706874','69841629-27b1-4106-96bf-ad0eab4e2833',N'Activa','2026-12-23T14:31:55.067'),
('10c09c39-df6c-47dd-be48-ca3949311138','5960d6df-7dfa-4da7-8689-37504d62d1e2','5321cc86-ede0-495a-a489-322ca2d71af5',N'Activa','2026-12-23T14:31:55.067'),
('7f439c5a-7527-4f67-9201-ca63df2f9463','1240f2ec-b0a2-43d8-ac7c-132b0d98ec54','7f6301dc-8ef2-4b05-8f6e-e566ce26f1f9',N'Activa','2026-12-23T14:31:55.067'),
('15e6baf5-37b0-4e25-bdc3-ca88214ef982','371f1267-41bd-4667-8f52-7589b6f3c8f5','6565fc71-03ed-4bbc-b741-0d483368e6d1',N'Activa','2026-12-23T14:31:55.067'),
('3dbb26e0-2475-45aa-87bf-caa5a433d9fb','5108acae-5385-4c26-af35-0c518c515074','ede33b1c-a357-4dc5-b6cd-8620e7a11ece',N'Activa','2026-12-23T14:31:55.067'),
('fabe22af-22e8-495e-8435-cabe2b0a8d66','3758fa65-27eb-4700-bd01-5ee280816fc8','241bf23c-c6f0-4eaa-8f26-04f323b93c47',N'Activa','2026-12-23T14:31:55.067'),
('7cb949cf-84ad-4ad3-8df2-cad2e8a81f2a','0dc7865a-b3cb-4915-b952-edff4cae9e24','c0020001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('9a5307de-c86a-42f3-9a75-cadb9738e84d','5960d6df-7dfa-4da7-8689-37504d62d1e2','c0020001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('c5385c61-47f4-4422-9b81-cb1d6af88159','21b6bbc7-a99c-4671-8da3-992ba17a2b5d','a352a788-b8b6-4057-b72d-797883f2f349',N'Activa','2026-12-23T14:31:55.067'),
('66d6023e-661e-4a2f-b1bd-cb22d8fbe5bf','af2ae2a7-52b1-4c96-9471-b32c9daa480a','d2214227-a5b1-4bc6-8547-2c4c07f282bf',N'Activa','2026-12-23T14:31:55.067'),
('735d540a-431e-4b7d-98ac-cb502d1b196e','b0eaf055-f890-4d0c-9cca-acbb6d70bfcf','24dfceb4-516d-4929-b263-0c1b62a9275b',N'Activa','2026-12-23T14:31:55.067'),
('bd6503fc-3a8e-4d1d-b435-cb595d105f56','c3f83ac4-3d04-46de-bc5d-fa8d8b7208b6','c0030001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('88061fb0-2acd-440f-ad8f-cb74952a69cd','b0eaf055-f890-4d0c-9cca-acbb6d70bfcf','c0070001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('e944def8-9d73-4feb-96d1-cb761f3e8c4a','52341011-2a40-c95e-de6a-13b36a955f9c','6bc49248-b494-4ac5-bcad-6d74418343d5',N'Activa','2026-12-23T14:31:55.067'),
('18ca6964-635d-40cf-99bc-cb7f2ea35871','0cd7e5c4-2ebe-4025-9406-5c943c66817f','c6f17af2-5e99-4d7a-bdeb-688f0e28536a',N'Activa','2026-12-23T14:31:55.067')
;
INSERT INTO [aca].[Matriculas] ([Id],[EstudianteId],[SeccionId],[Estado],[FechaMatriculaUtc]) VALUES
('b73252ba-9668-4bac-aeef-cb9694018f76','4049963b-e25e-419b-9dd9-ac0f532f64c4','5c0eef9c-f526-4fcb-a3cc-3c035506ed80',N'Activa','2026-12-23T14:31:55.067'),
('4598cbf0-a5c8-4a1d-bd67-cbab3c10ffcb','246eafe2-239f-460f-a079-9b600e55b96f','5e2a88c7-d4a1-495f-a3d2-482223350b2e',N'Activa','2026-12-23T14:31:55.067'),
('1b5db4fb-77d3-46f9-8647-cbea583b50a9','d10b2664-bcd4-4b6e-b7fc-5b90a46f802b','aa3bbf8b-17f4-45db-90d4-97c93cdbda57',N'Activa','2026-12-23T14:31:55.067'),
('e28fc287-9990-46e8-b42b-cbf8cb107f5e','1831e58c-19f7-45f1-9ca0-93b1f128295d','74007985-7ffe-4d00-99a0-999d3129f69d',N'Activa','2026-12-23T14:31:55.067'),
('5593262d-fe61-4fb1-995a-cc0b51101a2c','d7a297f3-4359-4431-a13b-2fedce35768a','c0020001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('91e04be3-6507-4058-b961-cc17576babb5','fe1a8dfb-1962-473e-8247-27434eb3ba23','5bc41480-0156-407e-8e19-8c51128f58d6',N'Activa','2026-12-23T14:31:55.067'),
('ba8a9089-04e3-41f8-91a6-cc5b6ca0c6a0','efb5229e-a95b-4a5d-b35d-27400d805862','11f0882c-ae9a-4b64-928b-698e03f6433a',N'Activa','2026-12-23T14:31:55.067'),
('9aa57cc2-af33-429d-9a05-cc6def99f41b','61abf283-884b-43de-b64c-6c3d8577828a','c0060001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('47064e51-d0c6-4339-a4d7-cc70560e452b','c66a0377-8499-41b0-9957-8fe7a43a18b6','4b9d2b71-cd75-4ce7-a528-e71be086e761',N'Activa','2026-12-23T14:31:55.067'),
('0ea3de2f-b403-4727-87d8-cc7454cda7fa','278b68bf-0f18-4110-b22d-7ad20f384957','f8fec645-a22b-4e54-98e7-cb713d0e194c',N'Activa','2026-12-23T14:31:55.067'),
('3940168e-7061-4dfc-a2e9-cc751a76342c','efb5229e-a95b-4a5d-b35d-27400d805862','43e3a386-c6ee-4362-b059-25a64e6a0822',N'Activa','2026-12-23T14:31:55.067'),
('127e1753-001d-4a87-9db1-cc76c29f0fc8','90680a89-6c06-4459-b22d-c241a15c292d','c0010001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('cdca1849-f4ef-4893-9fd8-cc7a1f807aca','c3d13ca1-8931-4cfe-997a-5f908cc507a6','c0020001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('5c10c405-597d-4287-8c84-cc7fb4988a62','4b6641c5-8aff-0667-f4e3-fabb17f172d9','b0020001-0000-0000-0000-000000000011',N'Activa','2026-12-23T14:31:55.067'),
('3f44aa3c-9f51-49c6-9005-cc7ff664a07f','dcb01fc2-513e-43f5-b800-42a8abcec769','c0020001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('69758c4e-2a80-493d-a47b-cca3d375991c','42f9e2e2-b145-4be5-b5bd-d61d4f0f399c','3a2da7be-802e-4514-bb1f-bcc4b95b03f3',N'Activa','2026-12-23T14:31:55.067'),
('47606872-d633-4e08-9dda-ccc2b714c437','c58347d2-3e81-4ba8-b0ae-c2061e938663','3e6d49fe-0082-43ca-b61a-663a984378b4',N'Activa','2026-12-23T14:31:55.067'),
('afe7c104-9ed8-42aa-bbeb-ccc6b5d4b276','0baea420-f0c0-aae1-7b49-132e8be7cb25','6bc49248-b494-4ac5-bcad-6d74418343d5',N'Activa','2026-12-23T14:31:55.067'),
('8e3c1a73-ea4a-4805-a9d8-ccdc97858c0d','d9ce63ee-ffa6-4408-8225-04cb009cd34e','c0030001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('80f4e5db-665d-4767-8d14-cd0503e5c5c1','371f1267-41bd-4667-8f52-7589b6f3c8f5','68c832ad-5d21-44a3-9fe2-d736327cc76e',N'Activa','2026-12-23T14:31:55.067'),
('a75fcd3d-6ef0-4527-ac00-cd24ea2c97d3','9d3249fb-e5ab-46c0-867c-370b0ec2e067','6f34fe27-3a93-4693-b2ae-489b5633902b',N'Activa','2026-12-23T14:31:55.067'),
('3b64d244-58af-4859-a26c-cd4625fa7914','75275d84-b8d7-dc53-e746-568e12d291d0','11f0882c-ae9a-4b64-928b-698e03f6433a',N'Activa','2026-12-23T14:31:55.067'),
('69c02ca5-dd2d-485f-8c28-cd7dfbdd8bc9','7926db74-3b17-4521-a553-3590e5488988','93318cda-351d-4196-a260-70e889d51276',N'Activa','2026-12-23T14:31:55.067'),
('52d2b8d8-ed8d-4234-9671-cd7e8f348000','52341011-2a40-c95e-de6a-13b36a955f9c','b0020001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('c851b8fb-9b86-402c-b9d9-cd8570be158f','c66a0377-8499-41b0-9957-8fe7a43a18b6','c0020001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('ec296e7c-3ac5-43f9-8cb4-cda293449702','416e8e78-0115-3a92-5072-2cff6b421220','6bc49248-b494-4ac5-bcad-6d74418343d5',N'Activa','2026-12-23T14:31:55.067'),
('94123618-02e4-435d-95d9-cda345271b1f','51040a8b-c8cf-f38c-4c50-d458b3084edc','ec611e93-b251-4777-8a4a-7f8dba649e21',N'Activa','2026-12-23T14:31:55.067'),
('01f5a494-d345-4d33-aca7-cdb7d8b20317','8fd3eae2-1875-416f-9747-06bb7b8d87b0','c0060001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('9eca767c-492b-475e-8707-cdcd7e22cb4c','cedacf6a-70a6-48b5-a327-061d3282659c','20343bcb-78f9-4151-923d-56049f795e32',N'Activa','2026-12-23T14:31:55.067'),
('3352a10b-e729-4af7-b8dd-cdd4189441e3','2e836eb2-04c4-f662-5b3e-d1e8ba5b6791','6bc49248-b494-4ac5-bcad-6d74418343d5',N'Activa','2026-12-23T14:31:55.067'),
('ac963188-f923-4a94-a61f-cdd71892e2a3','0baea420-f0c0-aae1-7b49-132e8be7cb25','ec611e93-b251-4777-8a4a-7f8dba649e21',N'Activa','2026-12-23T14:31:55.067'),
('c5830c7f-5868-43a8-b4de-cdde5bee9a9f','3c35ac6e-af41-4273-a7c5-1a4a9ede2340','dc169575-5827-4609-9916-87fe7e632ade',N'Activa','2026-12-23T14:31:55.067'),
('eecfd86a-9290-418f-8e51-cde215ad4082','adcd8088-ff8c-44a3-8858-ab4bd702d222','c0070001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('8471716a-37e5-4970-93e2-cdf61de2605e','0cd7e5c4-2ebe-4025-9406-5c943c66817f','c0050001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('fb69a81c-c5b1-4606-a163-ce157d907851','4da6fc7b-fd6f-12d7-5440-027c2aeec1b3','b0020001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('e8250060-81ba-4a79-896b-ce1f69e40d18','f32b447b-e34e-0b56-fccc-e70e86ae614c','b0020001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('99c14ab7-180a-402e-81c2-ce2cc5446a88','246eafe2-239f-460f-a079-9b600e55b96f','c0010001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('a36f1965-2f21-490c-bd6a-ce4f8e98ac65','91ffb70e-9cad-435c-9878-5a1c35bf239b','c0070001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('9aa975ac-8167-4c26-9c2c-ce6b9c3a78a8','c950d0e1-30dc-4f32-9407-b43a025c27be','c0070001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('788c48a4-1d01-4ec2-bb37-ce8a7bb65039','fe1a8dfb-1962-473e-8247-27434eb3ba23','11f0882c-ae9a-4b64-928b-698e03f6433a',N'Activa','2026-12-23T14:31:55.067'),
('4558411d-6377-4e0c-98bf-ce9efbf91d81','41d2a329-2e96-4a9b-857a-0eef24fb9858','f2f4f83e-e8df-40db-a6f1-f45c775f3641',N'Activa','2026-12-23T14:31:55.067'),
('5187c3cc-98f9-4381-9b84-cea593eaf03e','0cd7e5c4-2ebe-4025-9406-5c943c66817f','c0050001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('7df74a5d-a6fd-44e8-b992-ceb949eee13c','c3d13ca1-8931-4cfe-997a-5f908cc507a6','241bf23c-c6f0-4eaa-8f26-04f323b93c47',N'Activa','2026-12-23T14:31:55.067'),
('ac25e6ca-8caf-4571-b780-cec37819ba5d','52341011-2a40-c95e-de6a-13b36a955f9c','b0020001-0000-0000-0000-000000000012',N'Activa','2026-12-23T14:31:55.067'),
('2efe41dc-26b0-474d-914a-cec894aa78cb','f24b9308-0733-e649-2cad-803487706874','c0010001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('d206c30d-e394-4eb0-b982-ced5784b09e9','60503d79-7b3d-4aa9-94a3-70cdad67c945','93318cda-351d-4196-a260-70e889d51276',N'Activa','2026-12-23T14:31:55.067'),
('845368c7-f3f1-4409-966a-cf00a8763b10','95ae7f78-1090-490d-bd20-31f38427d8f1','c0020001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('7a08f5a3-95ba-4578-871b-cf070aefd700','cedacf6a-70a6-48b5-a327-061d3282659c','90bf7d17-4abe-4250-8aae-6a4cfbe04288',N'Activa','2026-12-23T14:31:55.067'),
('74b598ef-49bc-4e7e-ace8-cf15c76634a5','80342c16-ff45-4a9b-91f2-b0bbcf82afcf','5e2a88c7-d4a1-495f-a3d2-482223350b2e',N'Activa','2026-12-23T14:31:55.067'),
('d7235c3a-9ca0-47ee-9c89-cf1f8721d6a4','5960d6df-7dfa-4da7-8689-37504d62d1e2','10fe18b5-5671-40f3-bf06-3d6f3a0a1f2d',N'Activa','2026-12-23T14:31:55.067'),
('e8d8f835-2c06-47b3-97d7-cf5220a8e659','d73bc08c-06db-4ce0-b374-e676fad402b0','c0020001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('7082a261-3d1f-4548-b423-cf56c1a48842','fde1bc01-2694-4f96-844f-c1f16d238b85','c0030001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('750659d1-4fed-40c3-915e-cf6782c5e2b1','0baea420-f0c0-aae1-7b49-132e8be7cb25','b0020001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('536b0dcc-475b-4ff4-87c2-cf682e507a45','acc0b633-c1a2-4b58-8f0b-1b1a5ec420c3','5e2a88c7-d4a1-495f-a3d2-482223350b2e',N'Activa','2026-12-23T14:31:55.067'),
('9b3beea1-944b-4f92-a8c5-cf8306f04dfb','847d0c20-7f80-44ba-9328-3ad2578447ed','c0050001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('c94a67b1-d7da-4907-a536-cf833edd56cf','220deab1-ebd8-4024-9921-2658c894201f','c0030001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('59c7e5c4-0296-439f-ae8c-cfaab89418aa','5b1af946-a3e4-49e6-8c9b-b8acabdd093b','90bf7d17-4abe-4250-8aae-6a4cfbe04288',N'Activa','2026-12-23T14:31:55.067'),
('2d505e51-c16c-4a3a-ac86-cfac2b2c0790','bb49a37e-afc4-3a56-77cc-96370950c9a2','1989f07c-aef2-4eda-b98a-7562984acb46',N'Activa','2026-12-23T14:31:55.067'),
('d94b6c64-4b1e-4759-8060-cfbb5b4045ed','aa3e2733-664b-4114-be12-879dd786f0cd','68c832ad-5d21-44a3-9fe2-d736327cc76e',N'Activa','2026-12-23T14:31:55.067'),
('322579e0-3d10-4afa-820e-cfbd89e0641a','f008dc4b-33dc-4be8-b8bb-35b630b09f4c','379f69cd-2430-466d-b239-b170dd160c40',N'Activa','2026-12-23T14:31:55.067'),
('0f2aed45-517d-49e9-871e-cfe8ac9ad108','f32b447b-e34e-0b56-fccc-e70e86ae614c','11c6d13f-c619-4df0-97c7-a27532223fb7',N'Activa','2026-12-23T14:31:55.067'),
('8aacb131-f70d-42ca-ab8e-cff8271519d3','51040a8b-c8cf-f38c-4c50-d458b3084edc','869cf256-e07a-48a0-b9f5-81c20a71d968',N'Activa','2026-12-23T14:31:55.067'),
('d471e9a0-ee70-4102-a1cb-d021fe6de634','246eafe2-239f-460f-a079-9b600e55b96f','cc105f2f-7347-4f70-b941-6631e0fc92c8',N'Activa','2026-12-23T14:31:55.067'),
('83f19e08-ea6f-423c-bf57-d077c0c8d346','44c1e2ca-5dab-43e9-913e-b41a867c1337','3a2da7be-802e-4514-bb1f-bcc4b95b03f3',N'Activa','2026-12-23T14:31:55.067'),
('5422424b-6dca-469d-bff5-d0966e5cad4b','c950d0e1-30dc-4f32-9407-b43a025c27be','7063542d-09c9-4528-9321-d440971992f7',N'Activa','2026-12-23T14:31:55.067'),
('3109e0b4-c931-4214-a20f-d096c7f62f14','f24b9308-0733-e649-2cad-803487706874','c0010001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('59f780dd-de18-4256-a5af-d0a698b13247','fde1bc01-2694-4f96-844f-c1f16d238b85','c0030001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('3e1a829c-1b08-4e7b-9073-d0a83fd0863a','52f8e7c5-3242-43cf-ba10-ac3c2ab33f33','9e1e690f-bf76-43f1-ab07-44e3aac48aa9',N'Activa','2026-12-23T14:31:55.067'),
('bff00a93-3b63-44fa-8818-d0bcd6c7899e','e6f1671b-9d3e-43e7-b925-943ceff8bf02','7063542d-09c9-4528-9321-d440971992f7',N'Activa','2026-12-23T14:31:55.067'),
('ea6529f4-71a1-43ac-80fd-d0eebdaa975b','5108acae-5385-4c26-af35-0c518c515074','c0010001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('4c9ce0e4-e951-4f08-a50b-d0f34048d8e8','60e51452-d234-47de-a202-5ca2d19556c4','f8fec645-a22b-4e54-98e7-cb713d0e194c',N'Activa','2026-12-23T14:31:55.067'),
('5feb716e-9e12-4165-b15c-d0fece2393e0','6bd30820-7f2c-7ad5-12c1-612676b9d7b8','530f726e-2565-4eed-8960-126a26c9f44b',N'Activa','2026-12-23T14:31:55.067'),
('5d3f7a57-3953-4ca2-9d0c-d146fc0d2c1e','54b5e538-8ef1-43f2-bc0b-7084ef3461d7','a25bf876-cb5d-4f56-9033-1abc8b196c46',N'Activa','2026-12-23T14:31:55.067'),
('1d1e25c3-2cd8-4571-a03b-d17c771cd1b1','0dc7865a-b3cb-4915-b952-edff4cae9e24','5bcadc37-9022-4108-b601-57347154ad27',N'Activa','2026-12-23T14:31:55.067'),
('962881c9-2722-4bf7-9df2-d17cc74d0991','847d0c20-7f80-44ba-9328-3ad2578447ed','c0050001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('639773c5-87f0-4ee9-9248-d1899182409b','d897f1b8-a9ef-487a-8a3a-0f5316e203a9','c0030001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('ee4d4975-36c5-497c-a7c3-d1a271ece664','278b68bf-0f18-4110-b22d-7ad20f384957','c0060001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('3e55c69e-e72d-4c45-856a-d1a7aca130ae','44c1e2ca-5dab-43e9-913e-b41a867c1337','c0050001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('8e99da5c-df74-4fc2-992e-d1c5562d7bf0','d3199556-dad9-a1c6-9d5f-a5d693e35f20','b0020001-0000-0000-0000-000000000008',N'Activa','2026-12-23T14:31:55.067'),
('a1010df5-d54d-48a0-965d-d1c87b1b1167','d3922825-5461-4360-952c-edb5e2aaea11','f2f4f83e-e8df-40db-a6f1-f45c775f3641',N'Activa','2026-12-23T14:31:55.067'),
('a643a31c-32d8-4e66-ad7a-d1e9f7dc2611','2d780848-6cf2-41a3-adf6-389d65c3fb9a','ede33b1c-a357-4dc5-b6cd-8620e7a11ece',N'Activa','2026-12-23T14:31:55.067'),
('98f51ca5-5cdc-4f28-9426-d1ecd1db3225','d73bc08c-06db-4ce0-b374-e676fad402b0','c0020001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('fe4c5fdf-6d06-4376-ae09-d21d5d1b8655','51040a8b-c8cf-f38c-4c50-d458b3084edc','b0020001-0000-0000-0000-000000000012',N'Activa','2026-12-23T14:31:55.067'),
('e6ef5ca9-c1e5-4b27-80a4-d21e28bcb05a','d9ce63ee-ffa6-4408-8225-04cb009cd34e','f09983ca-abdd-496f-8b8a-973eabcb9a6e',N'Activa','2026-12-23T14:31:55.067'),
('420e4660-ca0a-4203-830c-d265a051adb6','371f1267-41bd-4667-8f52-7589b6f3c8f5','947c6dc3-658d-4411-a9a1-ac56e57457ac',N'Activa','2026-12-23T14:31:55.067'),
('8d43952e-f826-42d2-9859-d27545e21e8a','1831e58c-19f7-45f1-9ca0-93b1f128295d','c0030001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('6199c628-77e0-4bd3-a7ff-d276063d82ef','d46995f6-fcea-4b23-a251-9f6c7e2a6fcf','226be970-e50f-4c50-b257-359d92b49767',N'Activa','2026-12-23T14:31:55.067'),
('395147bf-3de1-400b-a796-d29727839725','3720420e-ed5f-4ae1-bcf8-6408da6039dd','c0050001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('d3da85f6-abe4-4491-88f5-d2aa28530805','779cfc42-52a6-4d82-a7c9-195bd0ab5bee','dc169575-5827-4609-9916-87fe7e632ade',N'Activa','2026-12-23T14:31:55.067'),
('aa375317-13ac-4bc8-9d9f-d2c0713b50be','0cd7e5c4-2ebe-4025-9406-5c943c66817f','379f69cd-2430-466d-b239-b170dd160c40',N'Activa','2026-12-23T14:31:55.067'),
('d18b56ab-2ea9-4be8-a3a9-d2dbc2da6552','1777ce92-7fda-1005-8a15-544fe948adac','b0020001-0000-0000-0000-000000000009',N'Activa','2026-12-23T14:31:55.067'),
('ee793049-2188-4505-8053-d2e3496251c9','42f9e2e2-b145-4be5-b5bd-d61d4f0f399c','21b2d80d-98ca-4ea3-8d86-b36272a12f95',N'Activa','2026-12-23T14:31:55.067'),
('da832c1b-3440-4c04-8c27-d310229c6394','fe1a8dfb-1962-473e-8247-27434eb3ba23','aa3bbf8b-17f4-45db-90d4-97c93cdbda57',N'Activa','2026-12-23T14:31:55.067'),
('14b30649-b920-42f2-a16b-d329a8de5827','cedacf6a-70a6-48b5-a327-061d3282659c','7f6301dc-8ef2-4b05-8f6e-e566ce26f1f9',N'Activa','2026-12-23T14:31:55.067'),
('92fb706e-f1c5-4bc7-b056-d34d25fdb15c','fde1bc01-2694-4f96-844f-c1f16d238b85','c0030001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('36c06734-33a5-498f-bd29-d3556326299d','9ba9a5fb-c3b8-b2f1-1e78-ce7857bec81c','6bc49248-b494-4ac5-bcad-6d74418343d5',N'Activa','2026-12-23T14:31:55.067'),
('ee3d2d0d-0348-4832-921a-d379668bd439','1cdb9514-7f11-41e7-a106-bb79d92c6d1e','dc169575-5827-4609-9916-87fe7e632ade',N'Activa','2026-12-23T14:31:55.067'),
('44434606-ddaa-40e3-b3a9-d381ab56607b','21b6bbc7-a99c-4671-8da3-992ba17a2b5d','5e2a88c7-d4a1-495f-a3d2-482223350b2e',N'Activa','2026-12-23T14:31:55.067'),
('c51d0cf6-6bba-4f5a-9882-d39b87bedfc3','f24b9308-0733-e649-2cad-803487706874','c0010001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('ff7a2e18-64aa-42c7-b741-d3ac8ed38a9b','d73bc08c-06db-4ce0-b374-e676fad402b0','c0020001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('88e363c9-1809-4bb7-9250-d3b569daf25c','51d2bb5b-ed91-e4f9-3e03-9a387c8481db','869cf256-e07a-48a0-b9f5-81c20a71d968',N'Activa','2026-12-23T14:31:55.067'),
('c55495d6-e4f9-43f7-bf31-d3bc26a1c0a7','75275d84-b8d7-dc53-e746-568e12d291d0','aa3bbf8b-17f4-45db-90d4-97c93cdbda57',N'Activa','2026-12-23T14:31:55.067'),
('34a492e8-f0f6-41c0-9e9e-d3d9d91485e0','52f8e7c5-3242-43cf-ba10-ac3c2ab33f33','c0010001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('16ca3c69-717f-4936-b57d-d3f390c0c482','acc0b633-c1a2-4b58-8f0b-1b1a5ec420c3','9e1e690f-bf76-43f1-ab07-44e3aac48aa9',N'Activa','2026-12-23T14:31:55.067'),
('dd105c06-39f3-4ef5-9323-d3fc84df9e31','f24b9308-0733-e649-2cad-803487706874','c0010001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('b41db280-ae52-49ea-97a1-d40c392cc8f6','59a94d45-4a94-4e5a-b905-52265341789b','d49a1f85-721d-479a-824a-791621b666be',N'Activa','2026-12-23T14:31:55.067'),
('46f6f494-0fd0-45fb-b462-d44c47fc70dc','e13e1e19-1b1b-40ae-a659-e89301793f97','2de9ff74-8edc-49a7-90d9-e9e0db5e36fb',N'Activa','2026-12-23T14:31:55.067'),
('f9c35489-f7d2-471d-9713-d4584953d15c','bf939368-3eef-4041-88dd-a88a84f83591','c0060001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('302fa16c-c79f-4697-b75c-d4b7febb88fa','c940757a-80f7-4bf1-ad01-3f3e292c176e','c0070001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('3de93e9c-ed41-4cd4-bce7-d4b826522278','2d780848-6cf2-41a3-adf6-389d65c3fb9a','c0010001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('0448c494-f6dc-4c67-93ee-d4d0a20e17fa','dcb01fc2-513e-43f5-b800-42a8abcec769','c0020001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('73f1e17e-89ad-42c8-b4a7-d500aed98062','96ad81a0-22b8-4012-8352-34c8e1f73f0a','c0030001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('1e8463e9-f0da-4446-b3d4-d512533088ef','ca6f1672-e348-cbbf-36cc-40dbf6a55051','1989f07c-aef2-4eda-b98a-7562984acb46',N'Activa','2026-12-23T14:31:55.067'),
('094d8efe-9e37-4234-a523-d51777512c30','79e10497-d66d-445e-8528-67ab8b3f78f8','7efd5919-8184-4103-89b1-f339f585809e',N'Activa','2026-12-23T14:31:55.067'),
('1dfd8968-0d69-4b4c-a528-d53146e1e892','c950d0e1-30dc-4f32-9407-b43a025c27be','3e6d49fe-0082-43ca-b61a-663a984378b4',N'Activa','2026-12-23T14:31:55.067'),
('ded331ec-df06-40c0-8811-d54aac1010ac','e13e1e19-1b1b-40ae-a659-e89301793f97','a0e4fac5-32b9-4366-bbd9-fc0cd4ad3732',N'Activa','2026-12-23T14:31:55.067'),
('352c73f3-fd29-4d95-ab73-d5521ab431b4','8f5ca336-4c88-418f-8622-098b34a1c353','c0060001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('8fd1c0b4-d116-41db-9b50-d589524d5d04','d7a297f3-4359-4431-a13b-2fedce35768a','82df2b81-ce19-4760-b205-cf8abc114efe',N'Activa','2026-12-23T14:31:55.067'),
('f6027869-47a7-4927-8cb5-d5ab4ea80d03','371f1267-41bd-4667-8f52-7589b6f3c8f5','88939ecd-7b36-4815-9a1d-f87d805c3236',N'Activa','2026-12-23T14:31:55.067'),
('dfb9304b-6c23-4647-8c9c-d5b545027365','ce37ed95-3be9-4eec-92e9-a03933f8d4e0','c0030001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('0c3df102-1efb-46a1-8de0-d5e218aebb43','2452516d-5d24-4d9d-8299-ed8b2ab6fe86','c0010001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('2aea61eb-37b2-4be7-8364-d600a8cfd8c5','8ca69f6c-45b9-42a5-a629-e674089a02d2','cc7d66c5-57cf-467e-9ea8-a2f584b13a4c',N'Activa','2026-12-23T14:31:55.067'),
('6b2810ac-6f19-46a0-8ec4-d60b02ae76be','278b68bf-0f18-4110-b22d-7ad20f384957','c0060001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('a2c10d61-e8db-4a6d-b1da-d611b7d26a18','9973337b-7e2a-4f1b-b6c6-4ba991c38f8f','cbec1b80-bc8c-4f4d-889a-02ffa985d5ab',N'Activa','2026-12-23T14:31:55.067'),
('ac824c35-82b0-4a9d-92ac-d6212c5b950b','af2ae2a7-52b1-4c96-9471-b32c9daa480a','68c832ad-5d21-44a3-9fe2-d736327cc76e',N'Activa','2026-12-23T14:31:55.067'),
('bee1b717-8af6-409c-bc1a-d623248800cb','61abf283-884b-43de-b64c-6c3d8577828a','68c832ad-5d21-44a3-9fe2-d736327cc76e',N'Activa','2026-12-23T14:31:55.067'),
('297c2b41-dd11-4b35-b536-d624055f7723','52341011-2a40-c95e-de6a-13b36a955f9c','46d0564c-f2e7-4e7c-a4ec-82321ff02861',N'Activa','2026-12-23T14:31:55.067'),
('a0f03afe-6481-470f-be20-d63760568c1d','1cdb9514-7f11-41e7-a106-bb79d92c6d1e','c0020001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('7719b184-6e81-436f-bfc2-d642e8aaf5fd','581b7b13-adfe-4482-ad61-2f6be6583548','5d82dee9-7dcc-4376-a433-c7754bba9df8',N'Activa','2026-12-23T14:31:55.067'),
('1e81ed90-7f03-49ec-ac1f-d64513be7fa9','78da8455-79d6-4f7b-8d45-c0e0947e0fea','c0050001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('247b9d8e-6cbc-4a76-a908-d64941c71d40','cedacf6a-70a6-48b5-a327-061d3282659c','21b2d80d-98ca-4ea3-8d86-b36272a12f95',N'Activa','2026-12-23T14:31:55.067'),
('03fe5c61-9bf0-437a-8f99-d661d17bc209','74b39207-e54a-4645-a7db-f2f05b43155f','23044873-faff-4710-aa90-a36099ade0ff',N'Activa','2026-12-23T14:31:55.067'),
('f78bd14b-9732-4020-8e0e-d6890f5cb9d4','2452516d-5d24-4d9d-8299-ed8b2ab6fe86','7efd5919-8184-4103-89b1-f339f585809e',N'Activa','2026-12-23T14:31:55.067'),
('df484bba-b9d1-4307-b1cf-d6ca9cd4c3d8','efb5229e-a95b-4a5d-b35d-27400d805862','5bc41480-0156-407e-8e19-8c51128f58d6',N'Activa','2026-12-23T14:31:55.067'),
('16a59957-f242-4a57-b263-d6e73c0df3b4','1cdb9514-7f11-41e7-a106-bb79d92c6d1e','4b9d2b71-cd75-4ce7-a528-e71be086e761',N'Activa','2026-12-23T14:31:55.067'),
('919e1a8f-6336-4d9d-b4a3-d6ed61d397a1','5626d32c-dfce-429f-b922-176d0f7ed253','7149eb5b-d162-47d8-9ae1-c2ab22b26f48',N'Activa','2026-12-23T14:31:55.067'),
('53de5d8b-cd7d-430a-98aa-d701614427ba','78da8455-79d6-4f7b-8d45-c0e0947e0fea','c0050001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('b7d9adfa-e35b-4745-b013-d7062afc0ba4','cfaa697f-a1cc-e739-5ff3-d0b1adbfff3a','b0020001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('84588e32-5f82-47f9-8afc-d71ecb5457d4','8fd3eae2-1875-416f-9747-06bb7b8d87b0','c0060001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('277e1290-7fe5-4200-ab4d-d7389360e7c1','9ba9a5fb-c3b8-b2f1-1e78-ce7857bec81c','b0020001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('d82d3d5e-5224-4c40-9b59-d7427153eae1','c66a0377-8499-41b0-9957-8fe7a43a18b6','c0020001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('dd8f6261-bceb-45ce-95fc-d75fbe8bf394','f9e5c16b-bf0c-4381-a7a9-f6ed61cb031f','c0060001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('937241c2-0a06-4230-9418-d763c466106a','6fba10b1-3bc8-480a-9a3e-d78c3927e1b3','c0060001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('5c6b9744-1256-421f-96f7-d76cdea8eca1','4da49369-fc25-4462-9160-585cf0fdf471','cfd0ed0b-3753-4ce6-bb08-66d558019165',N'Activa','2026-12-23T14:31:55.067'),
('662fd670-f9e8-42f8-a653-d77532f8f857','d897f1b8-a9ef-487a-8a3a-0f5316e203a9','15e92930-bebc-4a64-aad3-0c93a962f64f',N'Activa','2026-12-23T14:31:55.067'),
('dfd9f55a-1e9c-4d9d-bf03-d77a8fa3048f','e6f1671b-9d3e-43e7-b925-943ceff8bf02','7149eb5b-d162-47d8-9ae1-c2ab22b26f48',N'Activa','2026-12-23T14:31:55.067'),
('7f87311f-3346-44e0-8041-d78ac5208b72','dbffeaf0-c489-4f40-b502-e6d2ec4b815d','74007985-7ffe-4d00-99a0-999d3129f69d',N'Activa','2026-12-23T14:31:55.067'),
('6633e299-6d1e-4d73-a799-d7d6e46cce5d','d46995f6-fcea-4b23-a251-9f6c7e2a6fcf','c0020001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('bc76997b-aac0-4bc9-91ec-d7d82690365a','2f301a64-a908-40dc-a7c2-da9c0463262e','1b8c76c9-45d0-44e5-bc09-9d0946b1e18a',N'Activa','2026-12-23T14:31:55.067'),
('3f1a0c3d-71f2-4cd4-b473-d7e197ad2900','96ad81a0-22b8-4012-8352-34c8e1f73f0a','5bc41480-0156-407e-8e19-8c51128f58d6',N'Activa','2026-12-23T14:31:55.067'),
('ddcbd8e7-b4ae-41b2-9def-d80434a26082','a85a8f6f-6b38-9728-0499-34af212a08cf','b0020001-0000-0000-0000-000000000010',N'Activa','2026-12-23T14:31:55.067'),
('d86d5af7-8f20-42e7-97de-d80ac3d5d6e7','526e22ba-ac7c-402a-af04-0cde97f3e6c3','cc7d66c5-57cf-467e-9ea8-a2f584b13a4c',N'Activa','2026-12-23T14:31:55.067'),
('6940606e-9542-4133-b46d-d82682297518','6b103a01-8a9d-e27a-e729-cd71157c2a97','1989f07c-aef2-4eda-b98a-7562984acb46',N'Activa','2026-12-23T14:31:55.067'),
('6b80504f-c726-4d16-b0f3-d838f4f81382','252109c1-9e48-457f-bcea-92360ad760b8','43e3a386-c6ee-4362-b059-25a64e6a0822',N'Activa','2026-12-23T14:31:55.067'),
('c34a9859-a491-4e7c-86bd-d85b825b2613','05de2cba-6697-4254-9f10-267a1268b590','c0070001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('ab18a518-a694-4c27-a7f8-d8628fb0f9a3','847d0c20-7f80-44ba-9328-3ad2578447ed','1f8b0c18-c99c-4ba3-8cb3-7f7ec30da2e0',N'Activa','2026-12-23T14:31:55.067'),
('8336f239-4bd4-4bdd-abf8-d86cbabc7d6c','1cdb9514-7f11-41e7-a106-bb79d92c6d1e','ed8ac79e-9474-4b82-a478-2eb095b06b13',N'Activa','2026-12-23T14:31:55.067'),
('0422cde0-7aac-4dae-bebd-d87335af86b0','adcd8088-ff8c-44a3-8858-ab4bd702d222','c0070001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('5d5877be-9844-4bb2-a6f5-d87dc5c089ef','220deab1-ebd8-4024-9921-2658c894201f','c0030001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('4b4b133f-3d82-4bc1-acfb-d8a4b56e1ebf','6fba10b1-3bc8-480a-9a3e-d78c3927e1b3','6565fc71-03ed-4bbc-b741-0d483368e6d1',N'Activa','2026-12-23T14:31:55.067'),
('74df29b4-a6b7-4f64-8260-d8bd06eafcd8','4911ca6e-cf97-4970-9117-9d9ce5a06866','d2214227-a5b1-4bc6-8547-2c4c07f282bf',N'Activa','2026-12-23T14:31:55.067'),
('089cd799-ab6f-4955-bf2e-d8d7a9c02adc','2452516d-5d24-4d9d-8299-ed8b2ab6fe86','c0010001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('e66ec3c0-d5e4-4e84-83c2-d8dae64e6dee','5626d32c-dfce-429f-b922-176d0f7ed253','4ccb4255-dcdf-448e-9985-10b1fa8b1a53',N'Activa','2026-12-23T14:31:55.067'),
('8e5b6cbe-be8d-4625-9f95-d904d65ec20d','2d780848-6cf2-41a3-adf6-389d65c3fb9a','20418072-c776-4d01-b316-7460b6b42ee8',N'Activa','2026-12-23T14:31:55.067'),
('2d8b83d5-2cda-4be9-8a0d-d939a03b3122','0dc7865a-b3cb-4915-b952-edff4cae9e24','226be970-e50f-4c50-b257-359d92b49767',N'Activa','2026-12-23T14:31:55.067'),
('af810dd0-4709-496c-ad92-d93e128ae716','9d3249fb-e5ab-46c0-867c-370b0ec2e067','c0060001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('7df698af-a564-4232-9403-d95f626a1d29','9973337b-7e2a-4f1b-b6c6-4ba991c38f8f','c0070001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('a5d0c7e7-43e0-403b-8b51-d96b9fcb8833','581b7b13-adfe-4482-ad61-2f6be6583548','a779321a-f271-430e-bb60-dfbefa94bd02',N'Activa','2026-12-23T14:31:55.067'),
('0032326c-dac0-45f7-8d07-d978f06b5e2f','4ee4e233-f823-4da6-baf8-be04fab4e044','a352a788-b8b6-4057-b72d-797883f2f349',N'Activa','2026-12-23T14:31:55.067'),
('b1edca5d-cb21-4490-9c70-d9794e442bc5','adcd8088-ff8c-44a3-8858-ab4bd702d222','5fb05b53-efbe-431c-b530-a2ef778d0840',N'Activa','2026-12-23T14:31:55.067'),
('16c33f72-b7d3-4db1-8517-d9838b3af549','f32b447b-e34e-0b56-fccc-e70e86ae614c','b0020001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('dd6ae030-89a0-4779-9df7-d984e1c07c67','4da49369-fc25-4462-9160-585cf0fdf471','a25bf876-cb5d-4f56-9033-1abc8b196c46',N'Activa','2026-12-23T14:31:55.067'),
('216cb0a9-60fa-4692-8bfe-d996e70a8cdf','4f51d84e-cea7-49a3-8738-7acc694f5811','c0010001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('d4e53bc6-ba19-4c6d-b5d4-d99eb0df46b2','91ffb70e-9cad-435c-9878-5a1c35bf239b','a0e4fac5-32b9-4366-bbd9-fc0cd4ad3732',N'Activa','2026-12-23T14:31:55.067'),
('1e3f01bb-d8e9-4f9f-aedf-d9c60682e867','f9e5c16b-bf0c-4381-a7a9-f6ed61cb031f','544c8345-e987-4a3e-86f2-2cfec9091061',N'Activa','2026-12-23T14:31:55.067'),
('7526f97b-72e5-4a2f-beab-d9f45e74fff8','8ca69f6c-45b9-42a5-a629-e674089a02d2','21b2d80d-98ca-4ea3-8d86-b36272a12f95',N'Activa','2026-12-23T14:31:55.067'),
('18f74d2a-70c7-48a0-b397-da07054cdf4c','246eafe2-239f-460f-a079-9b600e55b96f','1b8c76c9-45d0-44e5-bc09-9d0946b1e18a',N'Activa','2026-12-23T14:31:55.067'),
('e33035b1-d653-4a71-939b-da111936e9c9','d897f1b8-a9ef-487a-8a3a-0f5316e203a9','b83894c5-bfff-41c7-9312-7b0dd1dcd1af',N'Activa','2026-12-23T14:31:55.067'),
('8a0df58f-bb78-41cb-8caf-da17bee3559b','9ba9a5fb-c3b8-b2f1-1e78-ce7857bec81c','530f726e-2565-4eed-8960-126a26c9f44b',N'Activa','2026-12-23T14:31:55.067'),
('f6600d35-1298-459a-8c19-da1fc6a448dd','416e8e78-0115-3a92-5072-2cff6b421220','b0020001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('8bd1c74a-aadc-4f56-a3aa-da3996cab298','581b7b13-adfe-4482-ad61-2f6be6583548','5bc41480-0156-407e-8e19-8c51128f58d6',N'Activa','2026-12-23T14:31:55.067'),
('e7ff756c-19df-4989-a718-da65665df7eb','f24b9308-0733-e649-2cad-803487706874','a352a788-b8b6-4057-b72d-797883f2f349',N'Activa','2026-12-23T14:31:55.067'),
('d6411d77-d4c7-46ee-9928-daa46c7bc46e','52341011-2a40-c95e-de6a-13b36a955f9c','98fd3450-5ffc-4079-9f5c-c935aa9bb6ea',N'Activa','2026-12-23T14:31:55.067'),
('7d2fb831-063e-433c-a741-dad513676717','b77f87d6-9002-4d09-81e6-047ec8b659fc','c0070001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('4df4d007-e31a-49be-8ed2-dadc6e0c1cf5','52f8e7c5-3242-43cf-ba10-ac3c2ab33f33','7efd5919-8184-4103-89b1-f339f585809e',N'Activa','2026-12-23T14:31:55.067'),
('b212b0b5-1453-4e4f-a493-daeb61679784','aa3e2733-664b-4114-be12-879dd786f0cd','947c6dc3-658d-4411-a9a1-ac56e57457ac',N'Activa','2026-12-23T14:31:55.067'),
('e9dc74cb-06ea-4775-b512-db01041cc5a8','a8d88bdb-8ca5-4ae8-a870-52b24ada1158','c0020001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('48db08f5-5534-49bf-8bd9-db0b838ec515','b9c8f408-ef98-74fa-cdd8-b8b173be2af5','98fd3450-5ffc-4079-9f5c-c935aa9bb6ea',N'Activa','2026-12-23T14:31:55.067'),
('4e951b4c-3cbb-4509-b7a2-db285d2d08f2','79e10497-d66d-445e-8528-67ab8b3f78f8','a352a788-b8b6-4057-b72d-797883f2f349',N'Activa','2026-12-23T14:31:55.067'),
('29681249-6e32-4ef8-a950-db4556c95efe','581b7b13-adfe-4482-ad61-2f6be6583548','444aca47-67ca-4d06-a2ee-98764a86aa3a',N'Activa','2026-12-23T14:31:55.067'),
('efe5df33-0001-4605-a8af-db4737f6dfe4','c950d0e1-30dc-4f32-9407-b43a025c27be','a0e4fac5-32b9-4366-bbd9-fc0cd4ad3732',N'Activa','2026-12-23T14:31:55.067'),
('324b6535-96c6-4059-9906-db5d9ac12cc1','d3922825-5461-4360-952c-edb5e2aaea11','c0010001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('cbd6192b-2c5a-4c76-9036-db68be084083','9973337b-7e2a-4f1b-b6c6-4ba991c38f8f','c0070001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('07532d83-63d6-4713-8cd7-db80bdcf0a91','676d15ee-52e5-fa34-1e4c-22defa78de46','b0020001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('f2680732-3ebc-46bb-b358-db826404030e','30335619-eb45-4e4d-8406-cb7506811ce0','6565fc71-03ed-4bbc-b741-0d483368e6d1',N'Activa','2026-12-23T14:31:55.067'),
('3b59c1a9-d4cc-4beb-a733-db9d58bb6c41','c950d0e1-30dc-4f32-9407-b43a025c27be','2616b206-787a-4a53-9a13-85001582c72e',N'Activa','2026-12-23T14:31:55.067'),
('aace920c-3945-47f0-88c7-dbb768e7692c','4ee4e233-f823-4da6-baf8-be04fab4e044','5e2a88c7-d4a1-495f-a3d2-482223350b2e',N'Activa','2026-12-23T14:31:55.067'),
('6969dc97-ed89-496d-bc85-dbc3ca1e78c2','75275d84-b8d7-dc53-e746-568e12d291d0','c0030001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('062a3204-e1bf-4bfd-9d80-dbc4a7f0bd67','7b5711cd-4ed5-4c6f-b328-ed0b29c22b41','cfd0ed0b-3753-4ce6-bb08-66d558019165',N'Activa','2026-12-23T14:31:55.067'),
('2f6a0864-2520-4e9f-bb78-dbd07bdc09e2','59a94d45-4a94-4e5a-b905-52265341789b','c0030001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('2550372e-3a45-45b1-9dc0-dbdd6d59bab9','cc030b92-9c8b-4e29-93fc-bc495b06447e','74007985-7ffe-4d00-99a0-999d3129f69d',N'Activa','2026-12-23T14:31:55.067'),
('dfba9abc-345e-49b8-993b-dbe741587554','581b7b13-adfe-4482-ad61-2f6be6583548','93318cda-351d-4196-a260-70e889d51276',N'Activa','2026-12-23T14:31:55.067'),
('e590eb43-a086-48c5-9656-dbf1a1c628e5','2e836eb2-04c4-f662-5b3e-d1e8ba5b6791','ec611e93-b251-4777-8a4a-7f8dba649e21',N'Activa','2026-12-23T14:31:55.067'),
('8fa55a80-8e64-488e-8649-dbf883cbefc9','581b7b13-adfe-4482-ad61-2f6be6583548','c0030001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('3e4a4111-582b-4156-91bd-dc0032756a5f','4f51d84e-cea7-49a3-8738-7acc694f5811','a352a788-b8b6-4057-b72d-797883f2f349',N'Activa','2026-12-23T14:31:55.067'),
('53678f29-a28e-40cb-85c8-dc2b00a07ebb','490debb7-7ec5-d909-7c50-93ec9be61319','b0020001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('dd7e6575-e9d0-4710-aa41-dc33615158b9','3c35ac6e-af41-4273-a7c5-1a4a9ede2340','c0020001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('87948458-4b35-44a2-bd2b-dc3c4f592e83','8ca69f6c-45b9-42a5-a629-e674089a02d2','da3d46b8-cb99-46b4-bdc9-51ad616467c6',N'Activa','2026-12-23T14:31:55.067'),
('6ec362ad-6b3c-4e04-8ea7-dc8a9bd5b342','acc0b633-c1a2-4b58-8f0b-1b1a5ec420c3','c0010001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('9807d0d6-24f7-4885-b1a9-dc9ed2dd1f26','246eafe2-239f-460f-a079-9b600e55b96f','c0010001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('5ab804a0-3134-457c-9193-dcad15f59c8c','9d3249fb-e5ab-46c0-867c-370b0ec2e067','6565fc71-03ed-4bbc-b741-0d483368e6d1',N'Activa','2026-12-23T14:31:55.067'),
('57f9700f-76c3-4018-a21a-dcb5bedb93f7','3ffc4e6f-0485-4fa4-9aec-2acd9fddcfa9','cfd0ed0b-3753-4ce6-bb08-66d558019165',N'Activa','2026-12-23T14:31:55.067'),
('7d06cd9f-4c19-4d3c-a4d1-dcd571174315','61abf283-884b-43de-b64c-6c3d8577828a','1bf03008-cc9c-4d98-9b39-ff4f79e635dc',N'Activa','2026-12-23T14:31:55.067'),
('ee748ba5-840a-4eb6-b8cb-dcd5aa1d7963','6b103a01-8a9d-e27a-e729-cd71157c2a97','819c09ad-402a-43b6-8175-879c0049ba19',N'Activa','2026-12-23T14:31:55.067'),
('aa69f807-6ceb-409b-b9cb-dcd96328e392','0cd7e5c4-2ebe-4025-9406-5c943c66817f','c3eb502f-cecf-40fb-b988-c0282b872d7e',N'Activa','2026-12-23T14:31:55.067'),
('55cec7ff-c5e7-4ff3-a0db-dce106a93411','f008dc4b-33dc-4be8-b8bb-35b630b09f4c','c0050001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('8efbc9bb-cb0d-4d85-8017-dcff850412f0','3ffc4e6f-0485-4fa4-9aec-2acd9fddcfa9','c0070001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('ff67ec5c-dc16-4ee8-84ab-dd105919a745','41d2a329-2e96-4a9b-857a-0eef24fb9858','c0010001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('a6147218-0330-4705-be20-dd1a5ecc5555','1d2311a0-4aa2-4329-8620-a6a523c95031','c0010001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('91ab9c2d-acfa-4ffa-b79a-dd1f0b566d9c','3ffc4e6f-0485-4fa4-9aec-2acd9fddcfa9','a0e4fac5-32b9-4366-bbd9-fc0cd4ad3732',N'Activa','2026-12-23T14:31:55.067'),
('4c30097b-cb17-4fde-b862-dd3d4ee59c42','e13e1e19-1b1b-40ae-a659-e89301793f97','3e6d49fe-0082-43ca-b61a-663a984378b4',N'Activa','2026-12-23T14:31:55.067'),
('f4750211-b751-42fe-ad29-dd41a45d7ec6','e1b20322-a39a-4fad-b0d7-ce086fa2a887','f8fec645-a22b-4e54-98e7-cb713d0e194c',N'Activa','2026-12-23T14:31:55.067'),
('105fbabb-5903-488c-8319-dd4fe83bb4b2','aa3e2733-664b-4114-be12-879dd786f0cd','5c0eef9c-f526-4fcb-a3cc-3c035506ed80',N'Activa','2026-12-23T14:31:55.067'),
('26ba89da-c62d-48e3-8bc4-dd579f8d54d6','246eafe2-239f-460f-a079-9b600e55b96f','c0010001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('2978c274-4569-4107-8857-dd68b4b91944','4b6641c5-8aff-0667-f4e3-fabb17f172d9','b0020001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('ab666ca9-5fed-4984-8ab5-dd7de61c6082','1777ce92-7fda-1005-8a15-544fe948adac','819c09ad-402a-43b6-8175-879c0049ba19',N'Activa','2026-12-23T14:31:55.067'),
('189a2a0b-547e-444e-afdb-ddc3408e0c38','3758fa65-27eb-4700-bd01-5ee280816fc8','5bcadc37-9022-4108-b601-57347154ad27',N'Activa','2026-12-23T14:31:55.067'),
('421ea111-c293-461f-bafc-ddcc805975e6','252109c1-9e48-457f-bcea-92360ad760b8','c0030001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('b0ad1c08-fbc4-4463-baf6-dde8d2f9dff3','b0eaf055-f890-4d0c-9cca-acbb6d70bfcf','c7286322-b0ad-4aa3-b080-811ceb0aad87',N'Activa','2026-12-23T14:31:55.067'),
('b9c607f7-2181-44f6-a64e-de030c3ea6c6','3758fa65-27eb-4700-bd01-5ee280816fc8','ed8ac79e-9474-4b82-a478-2eb095b06b13',N'Activa','2026-12-23T14:31:55.067'),
('bb147273-f034-4f13-865c-de169869d154','42f9e2e2-b145-4be5-b5bd-d61d4f0f399c','c0050001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('1a9b5ba0-322a-4d7f-9985-de21082b09af','f008dc4b-33dc-4be8-b8bb-35b630b09f4c','c3eb502f-cecf-40fb-b988-c0282b872d7e',N'Activa','2026-12-23T14:31:55.067'),
('156e555c-f81f-440d-9ef7-de4a6ffd8f9a','1fd06cf4-1dfa-430c-b8bf-2201519277cb','c0050001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('8937f4bf-a448-47b7-9fb7-de6cd792c79e','c179322d-6ffd-465d-8fb3-3a49d7da0022','1f8b0c18-c99c-4ba3-8cb3-7f7ec30da2e0',N'Activa','2026-12-23T14:31:55.067'),
('18b2844f-3ac2-435c-9022-de8eb36d501c','0913bd68-707d-4a4f-9f4a-6b2544d57259','c0020001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('6dd99c4d-259f-4d12-b1a5-de99178fa7bb','ebc402ac-10a6-4989-9f39-abad2be683c5','c0010001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('72a0dc21-b0c2-4978-a0fc-debdbd046987','8a06e765-4fce-400a-9aa2-dbef18dd8847','c0070001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('8d06ae63-c0bc-4d55-8201-dec0deaf7892','acc0b633-c1a2-4b58-8f0b-1b1a5ec420c3','c0010001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('495c5a88-525f-4bdc-a15e-ded126acf006','8fd3eae2-1875-416f-9747-06bb7b8d87b0','88939ecd-7b36-4815-9a1d-f87d805c3236',N'Activa','2026-12-23T14:31:55.067'),
('3c9a07f5-bca3-497f-8d9c-ded3ed39eb6a','8ca69f6c-45b9-42a5-a629-e674089a02d2','c0050001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('418ffd36-3f59-4c0e-bcdc-defdb10e393c','252109c1-9e48-457f-bcea-92360ad760b8','93318cda-351d-4196-a260-70e889d51276',N'Activa','2026-12-23T14:31:55.067'),
('5a20b383-e5f0-4e8b-b3cd-df15f0a0077a','220deab1-ebd8-4024-9921-2658c894201f','444aca47-67ca-4d06-a2ee-98764a86aa3a',N'Activa','2026-12-23T14:31:55.067'),
('a398b285-3f46-4795-8308-df1f5ce4c2dc','a85a8f6f-6b38-9728-0499-34af212a08cf','b0020001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('58e38c35-9703-459b-99c8-df2aa0c475ee','d3199556-dad9-a1c6-9d5f-a5d693e35f20','b0020001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('12470078-4334-471c-b953-df3eb30fb635','b73b4c2f-b91c-4aa5-8dbe-640c167c588f','f8fec645-a22b-4e54-98e7-cb713d0e194c',N'Activa','2026-12-23T14:31:55.067'),
('b633763b-fedb-4eb8-9383-df557c7a6af0','847d0c20-7f80-44ba-9328-3ad2578447ed','c3eb502f-cecf-40fb-b988-c0282b872d7e',N'Activa','2026-12-23T14:31:55.067'),
('cac2cbb2-44e9-4a58-8566-df7d0d212084','8a06e765-4fce-400a-9aa2-dbef18dd8847','2616b206-787a-4a53-9a13-85001582c72e',N'Activa','2026-12-23T14:31:55.067'),
('6ceadd0a-a5c6-40f0-b4e7-df8df57bea23','33628ca9-9227-4acb-a362-e3fa644f0b03','5bcadc37-9022-4108-b601-57347154ad27',N'Activa','2026-12-23T14:31:55.067'),
('9446f6da-c8dc-48a6-a000-df95f831d62d','779cfc42-52a6-4d82-a7c9-195bd0ab5bee','727e7150-4ade-4a25-870e-62af6ba50f52',N'Activa','2026-12-23T14:31:55.067'),
('b6105c59-62d5-4a81-aa84-dfc12300bf83','33628ca9-9227-4acb-a362-e3fa644f0b03','226be970-e50f-4c50-b257-359d92b49767',N'Activa','2026-12-23T14:31:55.067')
;
INSERT INTO [aca].[Matriculas] ([Id],[EstudianteId],[SeccionId],[Estado],[FechaMatriculaUtc]) VALUES
('f262b779-c29c-4551-92d6-dfdb5ca34635','59a94d45-4a94-4e5a-b905-52265341789b','c0030001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('d1ed9139-55e4-447e-a5db-dfe5223b3982','526e22ba-ac7c-402a-af04-0cde97f3e6c3','20343bcb-78f9-4151-923d-56049f795e32',N'Activa','2026-12-23T14:31:55.067'),
('30bb3fa5-e51c-44d0-a848-dfe83018be83','c179322d-6ffd-465d-8fb3-3a49d7da0022','c6f17af2-5e99-4d7a-bdeb-688f0e28536a',N'Activa','2026-12-23T14:31:55.067'),
('987b2bf7-6a7c-4d1e-8558-e00d5afc1233','0913bd68-707d-4a4f-9f4a-6b2544d57259','c0020001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('2186b1d3-4a64-4d81-829f-e01159287b81','1777ce92-7fda-1005-8a15-544fe948adac','6bc49248-b494-4ac5-bcad-6d74418343d5',N'Activa','2026-12-23T14:31:55.067'),
('6a39487f-63d4-453e-9d68-e01a59dbcd6e','c3f83ac4-3d04-46de-bc5d-fa8d8b7208b6','5d82dee9-7dcc-4376-a433-c7754bba9df8',N'Activa','2026-12-23T14:31:55.067'),
('d4de6004-d494-416a-ae1a-e0490033f46d','cedacf6a-70a6-48b5-a327-061d3282659c','c0050001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('ff8f609e-606a-4796-b1ed-e05ca90ad945','17b5401d-f890-4dae-92b6-d46ca38a4acf','c0020001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('05e77e02-c04d-45a5-8c5e-e076d48d52e9','96ad81a0-22b8-4012-8352-34c8e1f73f0a','c0030001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('e9824779-ee6c-4c95-86dd-e07aa956d236','581b7b13-adfe-4482-ad61-2f6be6583548','1a55ff35-85e6-4ba1-b17c-90bdd8c1453d',N'Activa','2026-12-23T14:31:55.067'),
('871a8cc4-6bb7-4cac-90c0-e089868d6dbd','75275d84-b8d7-dc53-e746-568e12d291d0','c0030001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('a310e4f4-99d8-4382-9c1a-e0ade9987678','f32b447b-e34e-0b56-fccc-e70e86ae614c','cddd8381-1d33-4f29-a9cc-cea3b0891478',N'Activa','2026-12-23T14:31:55.067'),
('41ee7431-b97c-4993-9a38-e0b71c661060','4b6641c5-8aff-0667-f4e3-fabb17f172d9','b0020001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('5e384b1d-de02-4d4d-97be-e0c4a5f39bfa','dbffeaf0-c489-4f40-b502-e6d2ec4b815d','93318cda-351d-4196-a260-70e889d51276',N'Activa','2026-12-23T14:31:55.067'),
('2b40a955-103d-4186-9c88-e0ccb12417fb','78da8455-79d6-4f7b-8d45-c0e0947e0fea','c3eb502f-cecf-40fb-b988-c0282b872d7e',N'Activa','2026-12-23T14:31:55.067'),
('de8b2bf8-7611-4649-a51f-e0d00e1ecadb','4ee4e233-f823-4da6-baf8-be04fab4e044','6630953c-02b5-44f1-beba-58df59279970',N'Activa','2026-12-23T14:31:55.067'),
('5dc0d9cf-08f2-44ec-85a2-e0da501f4f8d','b77f87d6-9002-4d09-81e6-047ec8b659fc','5fb05b53-efbe-431c-b530-a2ef778d0840',N'Activa','2026-12-23T14:31:55.067'),
('20a8a956-1ddd-4ba5-afc0-e0e632f88134','efb5229e-a95b-4a5d-b35d-27400d805862','444aca47-67ca-4d06-a2ee-98764a86aa3a',N'Activa','2026-12-23T14:31:55.067'),
('d2438b94-8a89-4f35-b182-e0ea4614d6b1','41d2a329-2e96-4a9b-857a-0eef24fb9858','69841629-27b1-4106-96bf-ad0eab4e2833',N'Activa','2026-12-23T14:31:55.067'),
('ae3ac4a5-055d-42b8-91d4-e0f9191456a4','54b5e538-8ef1-43f2-bc0b-7084ef3461d7','c0070001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('134f2a94-337a-4ff3-ae36-e1010421afbb','41d2a329-2e96-4a9b-857a-0eef24fb9858','dbe34262-771a-4807-a417-0657eb66fd6b',N'Activa','2026-12-23T14:31:55.067'),
('913e5925-e77d-4bae-a249-e11f84046ee7','0cd7e5c4-2ebe-4025-9406-5c943c66817f','c0050001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('62903239-6af6-4c54-a6b6-e132212d64d7','1d2311a0-4aa2-4329-8620-a6a523c95031','cc105f2f-7347-4f70-b941-6631e0fc92c8',N'Activa','2026-12-23T14:31:55.067'),
('666f669a-b95b-4a4d-a634-e14de699ef63','6bd30820-7f2c-7ad5-12c1-612676b9d7b8','b0020001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('f98ded82-84f1-4d5a-bde1-e16d9734f954','b2e7a95f-2f08-4e81-ab75-8eb1577676ae','c0070001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('cdc37e65-ee9d-4d82-aa9e-e186000a59af','676d15ee-52e5-fa34-1e4c-22defa78de46','b0020001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('14e0952a-7350-475d-ba09-e1b15cca5425','af2ae2a7-52b1-4c96-9471-b32c9daa480a','c0060001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('d9fb475b-2b8d-4eb2-97ae-e1d3ea205661','c66a0377-8499-41b0-9957-8fe7a43a18b6','a413e956-3d1a-4f79-9266-2fc4ab710082',N'Activa','2026-12-23T14:31:55.067'),
('664ba5a0-5687-48d3-8350-e1dcff52c8ce','4b6641c5-8aff-0667-f4e3-fabb17f172d9','530f726e-2565-4eed-8960-126a26c9f44b',N'Activa','2026-12-23T14:31:55.067'),
('7e4c250e-ce0b-4188-b180-e1e981da902f','4da6fc7b-fd6f-12d7-5440-027c2aeec1b3','530f726e-2565-4eed-8960-126a26c9f44b',N'Activa','2026-12-23T14:31:55.067'),
('7fd39869-fae9-4c8d-b848-e1f3f666b74a','51040a8b-c8cf-f38c-4c50-d458b3084edc','b0020001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('9a8a4fa9-7cd0-4605-9a9d-e25eb466ec06','3c35ac6e-af41-4273-a7c5-1a4a9ede2340','226be970-e50f-4c50-b257-359d92b49767',N'Activa','2026-12-23T14:31:55.067'),
('be092683-2331-4bc4-8368-e27249c491ec','8fd3eae2-1875-416f-9747-06bb7b8d87b0','6f34fe27-3a93-4693-b2ae-489b5633902b',N'Activa','2026-12-23T14:31:55.067'),
('e8780d1a-cd8a-4963-bb3e-e28a11eb42a1','75275d84-b8d7-dc53-e746-568e12d291d0','c0030001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('582ced16-a399-4808-b7a3-e28c0d055a8c','0dc7865a-b3cb-4915-b952-edff4cae9e24','ed8ac79e-9474-4b82-a478-2eb095b06b13',N'Activa','2026-12-23T14:31:55.067'),
('d762c947-6687-4d3d-b277-e2bc35d05b8c','9d3249fb-e5ab-46c0-867c-370b0ec2e067','c0060001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('7a0aa32b-8b9c-45f2-a82a-e2cd50653a04','526e22ba-ac7c-402a-af04-0cde97f3e6c3','c0050001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('dc8feffe-926b-4245-a2c0-e2fcb4be21d7','44c1e2ca-5dab-43e9-913e-b41a867c1337','1f8b0c18-c99c-4ba3-8cb3-7f7ec30da2e0',N'Activa','2026-12-23T14:31:55.067'),
('cafc5310-efaa-4492-aa36-e2fd1b3d1158','ce37ed95-3be9-4eec-92e9-a03933f8d4e0','c0030001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('7a621fd6-f72a-4c68-851a-e30b3ea9781d','a43e08e6-42e1-457c-989d-eb3ade465e1e','2d4d339b-dd50-4e76-8d4c-b3f1154a506a',N'Activa','2026-12-23T14:31:55.067'),
('bc7f250e-c0a5-417e-a1ae-e31b69ca3d80','5960d6df-7dfa-4da7-8689-37504d62d1e2','dc169575-5827-4609-9916-87fe7e632ade',N'Activa','2026-12-23T14:31:55.067'),
('47538fcd-9423-41c6-a799-e31d10919e9a','05de2cba-6697-4254-9f10-267a1268b590','a25bf876-cb5d-4f56-9033-1abc8b196c46',N'Activa','2026-12-23T14:31:55.067'),
('b8dff59f-6562-4d9e-b7b3-e31d1a793a88','a88a52ac-59f5-4021-8f15-ab77e46d7a1c','647f012f-3ead-441a-b308-4a319d8b1dc8',N'Activa','2026-12-23T14:31:55.067'),
('48d64440-7e83-4d84-a0fa-e3389e27180d','b2e7a95f-2f08-4e81-ab75-8eb1577676ae','7149eb5b-d162-47d8-9ae1-c2ab22b26f48',N'Activa','2026-12-23T14:31:55.067'),
('dccc554f-1610-488f-aff2-e35e21a4e058','a88a52ac-59f5-4021-8f15-ab77e46d7a1c','c0060001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('201f1f16-5669-46c7-9050-e3789ebffd07','61abf283-884b-43de-b64c-6c3d8577828a','c0060001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('b30be053-dd50-4acd-a1ff-e37bb4864eee','79e10497-d66d-445e-8528-67ab8b3f78f8','1029af25-c609-4403-ab01-1bdd6173a2f6',N'Activa','2026-12-23T14:31:55.067'),
('119aedc7-a416-4360-9711-e389ed48ec0d','46a8dd16-8b84-405c-821f-379080ced578','c0010001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('01777cb5-8fce-4b74-83b3-e396e3e475df','af2ae2a7-52b1-4c96-9471-b32c9daa480a','7d87dc0f-47b5-4308-a9de-e75fbfbd3844',N'Activa','2026-12-23T14:31:55.067'),
('2c008746-f445-49ac-b9f1-e3acf7de600a','c58347d2-3e81-4ba8-b0ae-c2061e938663','c0070001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('0ea3162b-3039-4a8a-9639-e3c0d5ffaf19','246eafe2-239f-460f-a079-9b600e55b96f','c0010001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('b68b00da-187a-4e47-98f3-e3cf71b8affb','0daebe7f-43ee-444b-8465-c78414dadf07','21b2d80d-98ca-4ea3-8d86-b36272a12f95',N'Activa','2026-12-23T14:31:55.067'),
('b1bad4f6-b690-4ffa-bcf1-e3d1a21ab72e','fe1a8dfb-1962-473e-8247-27434eb3ba23','1a55ff35-85e6-4ba1-b17c-90bdd8c1453d',N'Activa','2026-12-23T14:31:55.067'),
('11eee012-850c-4f05-bd71-e3d33cfc57c9','30335619-eb45-4e4d-8406-cb7506811ce0','88939ecd-7b36-4815-9a1d-f87d805c3236',N'Activa','2026-12-23T14:31:55.067'),
('70ae0789-247a-4bc9-88b4-e3e0c68a0a49','05de2cba-6697-4254-9f10-267a1268b590','c0070001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('45d2a063-6b41-4273-906c-e409a63cc046','5960d6df-7dfa-4da7-8689-37504d62d1e2','c0020001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('744c7a86-08dc-463f-b278-e424fc67e27f','74b39207-e54a-4645-a7db-f2f05b43155f','7f6301dc-8ef2-4b05-8f6e-e566ce26f1f9',N'Activa','2026-12-23T14:31:55.067'),
('2c32f0f0-664c-4c3d-a145-e42efdedeb1c','dbffeaf0-c489-4f40-b502-e6d2ec4b815d','1a55ff35-85e6-4ba1-b17c-90bdd8c1453d',N'Activa','2026-12-23T14:31:55.067'),
('6e1e591a-54c8-4269-a4a9-e43baabf541d','8fd3eae2-1875-416f-9747-06bb7b8d87b0','1097e28c-4729-4809-ac8f-a231910e6426',N'Activa','2026-12-23T14:31:55.067'),
('a3e94672-ab18-4dc8-b87e-e43d78b2cc16','0cd7e5c4-2ebe-4025-9406-5c943c66817f','7f6301dc-8ef2-4b05-8f6e-e566ce26f1f9',N'Activa','2026-12-23T14:31:55.067'),
('6f460a97-c5a8-458b-b075-e44e83f8b924','8fd3eae2-1875-416f-9747-06bb7b8d87b0','68c832ad-5d21-44a3-9fe2-d736327cc76e',N'Activa','2026-12-23T14:31:55.067'),
('c1284bdd-df92-481a-818d-e4512ff8ee6e','8ca69f6c-45b9-42a5-a629-e674089a02d2','c0050001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('cbc0d56e-ce34-4e0f-8191-e456b4dc3b94','1fd06cf4-1dfa-430c-b8bf-2201519277cb','c0050001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('76cc791c-0718-43f0-bb97-e45a2eb982b1','490debb7-7ec5-d909-7c50-93ec9be61319','b0020001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('87585c68-f5b1-47bc-a825-e4631c44aab7','cfaa697f-a1cc-e739-5ff3-d0b1adbfff3a','b0020001-0000-0000-0000-000000000010',N'Activa','2026-12-23T14:31:55.067'),
('c2736a81-0b5a-401c-af1b-e4698f53d00e','59a94d45-4a94-4e5a-b905-52265341789b','c0030001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('21b8413f-3468-4935-b3df-e4763ab018af','e1b20322-a39a-4fad-b0d7-ce086fa2a887','c0060001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('ef5c9fcd-2759-47f3-aedf-e479af84d6a7','ce37ed95-3be9-4eec-92e9-a03933f8d4e0','c0030001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('20c72376-2b75-495f-9004-e4857a252168','2d780848-6cf2-41a3-adf6-389d65c3fb9a','cc105f2f-7347-4f70-b941-6631e0fc92c8',N'Activa','2026-12-23T14:31:55.067'),
('2f5972f3-9897-4c9b-a6fc-e4c0d780318d','1fd06cf4-1dfa-430c-b8bf-2201519277cb','21b2d80d-98ca-4ea3-8d86-b36272a12f95',N'Activa','2026-12-23T14:31:55.067'),
('8660c5cf-e039-41f0-9837-e4dc76c4a263','e6f1671b-9d3e-43e7-b925-943ceff8bf02','c7286322-b0ad-4aa3-b080-811ceb0aad87',N'Activa','2026-12-23T14:31:55.067'),
('033aec2f-ba53-41d9-a0f8-e524b3b1c5e1','b77f87d6-9002-4d09-81e6-047ec8b659fc','c7286322-b0ad-4aa3-b080-811ceb0aad87',N'Activa','2026-12-23T14:31:55.067'),
('7470f043-19fc-4012-86c5-e535e137a7bd','3758fa65-27eb-4700-bd01-5ee280816fc8','c0020001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('5aaee6af-d9ea-49ee-941c-e535f6b5b355','ca6f1672-e348-cbbf-36cc-40dbf6a55051','869cf256-e07a-48a0-b9f5-81c20a71d968',N'Activa','2026-12-23T14:31:55.067'),
('6379ed88-a938-4f94-b862-e536d9766938','526e22ba-ac7c-402a-af04-0cde97f3e6c3','1f8b0c18-c99c-4ba3-8cb3-7f7ec30da2e0',N'Activa','2026-12-23T14:31:55.067'),
('43f85ada-4f8f-469b-b7d8-e58f7c9a9276','1777ce92-7fda-1005-8a15-544fe948adac','869cf256-e07a-48a0-b9f5-81c20a71d968',N'Activa','2026-12-23T14:31:55.067'),
('9a0abad5-9ffa-4bc1-8c04-e598ac02a8c4','0cd7e5c4-2ebe-4025-9406-5c943c66817f','23044873-faff-4710-aa90-a36099ade0ff',N'Activa','2026-12-23T14:31:55.067'),
('03f6d339-ce93-45a3-82f5-e59f4ef99ed2','4ee4e233-f823-4da6-baf8-be04fab4e044','f2f4f83e-e8df-40db-a6f1-f45c775f3641',N'Activa','2026-12-23T14:31:55.067'),
('196d7671-2f12-4bcb-b766-e5ae855b8c66','f7ed8694-ab64-42d0-b881-ff33d9b0ac36','23044873-faff-4710-aa90-a36099ade0ff',N'Activa','2026-12-23T14:31:55.067'),
('0ca888ec-b301-458b-8677-e5b576346331','7926db74-3b17-4521-a553-3590e5488988','b83894c5-bfff-41c7-9312-7b0dd1dcd1af',N'Activa','2026-12-23T14:31:55.067'),
('d22f04a8-9a38-4503-86a3-e5be293d4968','95ae7f78-1090-490d-bd20-31f38427d8f1','10fe18b5-5671-40f3-bf06-3d6f3a0a1f2d',N'Activa','2026-12-23T14:31:55.067'),
('c6403005-1e45-4883-829b-e5d22f791d76','371f1267-41bd-4667-8f52-7589b6f3c8f5','c0060001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('0d969fcc-aa00-49fd-8573-e5d9c0c36e30','1831e58c-19f7-45f1-9ca0-93b1f128295d','c0030001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('fea74da8-f372-4dbd-a800-e5edeef64fcf','60503d79-7b3d-4aa9-94a3-70cdad67c945','c0030001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('80c0c77b-377a-4b3f-98eb-e611c6e01547','9d3249fb-e5ab-46c0-867c-370b0ec2e067','c0060001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('4530630f-4aeb-49b5-ad80-e61a3e4dff00','52341011-2a40-c95e-de6a-13b36a955f9c','b0020001-0000-0000-0000-000000000011',N'Activa','2026-12-23T14:31:55.067'),
('711b5377-6380-44c7-826e-e626624c38a7','aa3e2733-664b-4114-be12-879dd786f0cd','c0060001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('6b1d915e-2be8-4975-89d1-e62e219e1576','42f9e2e2-b145-4be5-b5bd-d61d4f0f399c','c0050001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('b482e9f5-c8e3-40a0-87d8-e631e8912973','4049963b-e25e-419b-9dd9-ac0f532f64c4','c0060001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('79fe78d2-face-47f4-833a-e63bd55b9e37','efb5229e-a95b-4a5d-b35d-27400d805862','b83894c5-bfff-41c7-9312-7b0dd1dcd1af',N'Activa','2026-12-23T14:31:55.067'),
('81fe5408-fb50-408c-a351-e63fab13ddfe','cc030b92-9c8b-4e29-93fc-bc495b06447e','5bc41480-0156-407e-8e19-8c51128f58d6',N'Activa','2026-12-23T14:31:55.067'),
('c4df84d1-195d-4857-ae3a-e666d718e6a2','416e8e78-0115-3a92-5072-2cff6b421220','11c6d13f-c619-4df0-97c7-a27532223fb7',N'Activa','2026-12-23T14:31:55.067'),
('cd1e63ce-43dd-41f1-8b05-e6697d8a646e','2f301a64-a908-40dc-a7c2-da9c0463262e','a352a788-b8b6-4057-b72d-797883f2f349',N'Activa','2026-12-23T14:31:55.067'),
('fb5eb6c1-d7cd-443f-8b10-e67857c00eb0','3c35ac6e-af41-4273-a7c5-1a4a9ede2340','2bc336ec-7170-46bc-b6f4-94a6c856e8b4',N'Activa','2026-12-23T14:31:55.067'),
('95ceb201-efd0-47ef-b380-e68738c9ea2f','efb5229e-a95b-4a5d-b35d-27400d805862','a779321a-f271-430e-bb60-dfbefa94bd02',N'Activa','2026-12-23T14:31:55.067'),
('ab733a60-3e20-4c52-832d-e68848385d65','2f301a64-a908-40dc-a7c2-da9c0463262e','c0010001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('6f9a3e83-1a82-466d-a831-e691aa18bc6c','e1b20322-a39a-4fad-b0d7-ce086fa2a887','7d87dc0f-47b5-4308-a9de-e75fbfbd3844',N'Activa','2026-12-23T14:31:55.067'),
('91ea69ae-774b-46c6-86ec-e692aeefc1fc','5626d32c-dfce-429f-b922-176d0f7ed253','3e6d49fe-0082-43ca-b61a-663a984378b4',N'Activa','2026-12-23T14:31:55.067'),
('858d2504-246f-4bbd-8f21-e6a0a63ae33e','d7a297f3-4359-4431-a13b-2fedce35768a','727e7150-4ade-4a25-870e-62af6ba50f52',N'Activa','2026-12-23T14:31:55.067'),
('7dccdf5c-ef5f-440b-8043-e6a1a3d20d17','75275d84-b8d7-dc53-e746-568e12d291d0','a779321a-f271-430e-bb60-dfbefa94bd02',N'Activa','2026-12-23T14:31:55.067'),
('467da7f5-0545-429a-83d5-e6b1b08ea1ce','30335619-eb45-4e4d-8406-cb7506811ce0','c0060001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('dac6a2c8-9c51-41bc-83da-e6ff1a04c323','cc030b92-9c8b-4e29-93fc-bc495b06447e','c0030001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('a671abba-1462-4136-8590-e70403f041e3','1cdb9514-7f11-41e7-a106-bb79d92c6d1e','c0020001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('327a6227-7dcd-407e-8754-e71b406fe195','8ca69f6c-45b9-42a5-a629-e674089a02d2','90bf7d17-4abe-4250-8aae-6a4cfbe04288',N'Activa','2026-12-23T14:31:55.067'),
('0965b3d5-7455-4a59-b61a-e761c8bc73b8','1fd06cf4-1dfa-430c-b8bf-2201519277cb','cc7d66c5-57cf-467e-9ea8-a2f584b13a4c',N'Activa','2026-12-23T14:31:55.067'),
('59f1cfbe-a109-459c-8e69-e77a79fd6575','c940757a-80f7-4bf1-ad01-3f3e292c176e','7063542d-09c9-4528-9321-d440971992f7',N'Activa','2026-12-23T14:31:55.067'),
('d6010531-edac-4048-a56b-e785d2671313','b73b4c2f-b91c-4aa5-8dbe-640c167c588f','947c6dc3-658d-4411-a9a1-ac56e57457ac',N'Activa','2026-12-23T14:31:55.067'),
('5b1ed5a9-7824-4a97-aecc-e78a9c067618','3ffc4e6f-0485-4fa4-9aec-2acd9fddcfa9','c0070001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('667be216-4906-4bc3-b417-e78e5cc1960e','cc030b92-9c8b-4e29-93fc-bc495b06447e','c0030001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('ffde5281-4dcb-41a6-b41e-e7978315adaa','46a8dd16-8b84-405c-821f-379080ced578','c0010001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('19210f6a-4f13-4860-bf68-e7a906aeaa74','fde1bc01-2694-4f96-844f-c1f16d238b85','444aca47-67ca-4d06-a2ee-98764a86aa3a',N'Activa','2026-12-23T14:31:55.067'),
('2d660e86-7c08-4574-8d27-e7b178215f13','0913bd68-707d-4a4f-9f4a-6b2544d57259','c0020001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('74beda3f-cd06-4b0a-a8b8-e7b20c8f2bac','60e51452-d234-47de-a202-5ca2d19556c4','c0060001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('2db16cd0-3d4a-40aa-8c7e-e7b9311a1d39','5960d6df-7dfa-4da7-8689-37504d62d1e2','07c0ac10-5fa8-40e9-ab54-ff30892836b2',N'Activa','2026-12-23T14:31:55.067'),
('8979f561-fd76-43b7-84b9-e81d8948bcf3','220deab1-ebd8-4024-9921-2658c894201f','93318cda-351d-4196-a260-70e889d51276',N'Activa','2026-12-23T14:31:55.067'),
('09b95852-dff7-4e35-921d-e82d3f542458','d73bc08c-06db-4ce0-b374-e676fad402b0','dc169575-5827-4609-9916-87fe7e632ade',N'Activa','2026-12-23T14:31:55.067'),
('4999eaf1-f6a3-47f4-8676-e831ab21bf71','fde1bc01-2694-4f96-844f-c1f16d238b85','f09983ca-abdd-496f-8b8a-973eabcb9a6e',N'Activa','2026-12-23T14:31:55.067'),
('0a1b2818-f44a-4b6e-b91d-e833969eceea','f008dc4b-33dc-4be8-b8bb-35b630b09f4c','c0050001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('56daaec0-041b-4bab-b13f-e833bb8bc56c','1cdb9514-7f11-41e7-a106-bb79d92c6d1e','5321cc86-ede0-495a-a489-322ca2d71af5',N'Activa','2026-12-23T14:31:55.067'),
('e162b105-711c-4fc6-8d54-e84a58666645','80342c16-ff45-4a9b-91f2-b0bbcf82afcf','cc105f2f-7347-4f70-b941-6631e0fc92c8',N'Activa','2026-12-23T14:31:55.067'),
('fbc6d1cb-5a92-444d-a9c7-e87280ec8194','220deab1-ebd8-4024-9921-2658c894201f','5d82dee9-7dcc-4376-a433-c7754bba9df8',N'Activa','2026-12-23T14:31:55.067'),
('f7d581cc-abc9-40a8-8f98-e895dc6bfb81','61abf283-884b-43de-b64c-6c3d8577828a','544c8345-e987-4a3e-86f2-2cfec9091061',N'Activa','2026-12-23T14:31:55.067'),
('58cfafb8-6177-455d-bccc-e89abd772141','e2159c4f-f102-46ab-8b86-7b2be751fe22','2bc336ec-7170-46bc-b6f4-94a6c856e8b4',N'Activa','2026-12-23T14:31:55.067'),
('ef0fb28a-a6d6-44fe-80ee-e8ae4f08fc0d','46a8dd16-8b84-405c-821f-379080ced578','88bc2a18-6331-4545-adc5-5083fb7b86ec',N'Activa','2026-12-23T14:31:55.067'),
('61449195-4d3f-4103-a516-e8b0beeac534','4a574336-3d5b-a24d-97e4-482a0a66bb7d','b0020001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('80aad3fe-ffa4-4929-8e6b-e8e07059e15e','8fd3eae2-1875-416f-9747-06bb7b8d87b0','544c8345-e987-4a3e-86f2-2cfec9091061',N'Activa','2026-12-23T14:31:55.067'),
('40d16671-5643-4c09-8f16-e8e213d5a37e','e13e1e19-1b1b-40ae-a659-e89301793f97','c0070001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('b35bea22-ba52-4604-a439-e8eace69ffa5','1777ce92-7fda-1005-8a15-544fe948adac','b0020001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('d7149214-a23d-48dc-9618-e90ae07cbe69','52341011-2a40-c95e-de6a-13b36a955f9c','b0020001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('1e3ed0b1-c453-4af4-bf86-e933cc946aa8','91ffb70e-9cad-435c-9878-5a1c35bf239b','7063542d-09c9-4528-9321-d440971992f7',N'Activa','2026-12-23T14:31:55.067'),
('f0e92ded-442f-49ff-bdae-e934e057cbe3','1831e58c-19f7-45f1-9ca0-93b1f128295d','f09983ca-abdd-496f-8b8a-973eabcb9a6e',N'Activa','2026-12-23T14:31:55.067'),
('97019ec8-e19e-43a3-a6bf-e93a7a15cae1','c3d13ca1-8931-4cfe-997a-5f908cc507a6','2bc336ec-7170-46bc-b6f4-94a6c856e8b4',N'Activa','2026-12-23T14:31:55.067'),
('3c3b496b-be19-427b-b180-e93ece0462d9','8f5ca336-4c88-418f-8622-098b34a1c353','947c6dc3-658d-4411-a9a1-ac56e57457ac',N'Activa','2026-12-23T14:31:55.067'),
('4c3b1b57-6ae3-48f0-92a8-e988f7a87b9b','dcb01fc2-513e-43f5-b800-42a8abcec769','241bf23c-c6f0-4eaa-8f26-04f323b93c47',N'Activa','2026-12-23T14:31:55.067'),
('2eaca8b5-1625-45bd-8c5f-e98cfacbe62f','d3922825-5461-4360-952c-edb5e2aaea11','dbe34262-771a-4807-a417-0657eb66fd6b',N'Activa','2026-12-23T14:31:55.067'),
('63e7de8c-a4a2-4dc5-ad0e-e9a7ca7cc261','d3199556-dad9-a1c6-9d5f-a5d693e35f20','11c6d13f-c619-4df0-97c7-a27532223fb7',N'Activa','2026-12-23T14:31:55.067'),
('1003ad01-fa82-407e-89fd-e9c2d52dd7ec','0baea420-f0c0-aae1-7b49-132e8be7cb25','b0020001-0000-0000-0000-000000000011',N'Activa','2026-12-23T14:31:55.067'),
('e0d10a7e-7e45-4da9-b8b4-e9c4313cd2fb','d46995f6-fcea-4b23-a251-9f6c7e2a6fcf','82df2b81-ce19-4760-b205-cf8abc114efe',N'Activa','2026-12-23T14:31:55.067'),
('f6581428-68ad-4dce-b9b9-e9e98f1be25f','44c1e2ca-5dab-43e9-913e-b41a867c1337','21b2d80d-98ca-4ea3-8d86-b36272a12f95',N'Activa','2026-12-23T14:31:55.067'),
('d154ea20-6c80-4000-bbc3-ea0a8cb04b09','f9e5c16b-bf0c-4381-a7a9-f6ed61cb031f','c0060001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('dbeb43a5-3f9b-41c7-b4fb-ea1608236612','f9e5c16b-bf0c-4381-a7a9-f6ed61cb031f','1bf03008-cc9c-4d98-9b39-ff4f79e635dc',N'Activa','2026-12-23T14:31:55.067'),
('6b617816-3b88-4477-b7af-ea19390cbbb0','c940757a-80f7-4bf1-ad01-3f3e292c176e','c0070001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('aaf51bd5-a4c0-4287-b397-ea41e1bd04be','54b5e538-8ef1-43f2-bc0b-7084ef3461d7','7149eb5b-d162-47d8-9ae1-c2ab22b26f48',N'Activa','2026-12-23T14:31:55.067'),
('c02c0e0c-1c9a-476e-9bd0-ea4e6b00d36c','c66a0377-8499-41b0-9957-8fe7a43a18b6','c0020001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('fa7b8768-dc15-438b-8705-ea54854f3a27','d10b2664-bcd4-4b6e-b7fc-5b90a46f802b','d49a1f85-721d-479a-824a-791621b666be',N'Activa','2026-12-23T14:31:55.067'),
('43200900-10ed-43c8-99e1-ea582e205655','c950d0e1-30dc-4f32-9407-b43a025c27be','c0070001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('8aa5e584-d646-4694-a376-ea60c59240ab','5108acae-5385-4c26-af35-0c518c515074','eee1ed4d-43d6-4df8-af52-138e5ca46957',N'Activa','2026-12-23T14:31:55.067'),
('28d71da3-c448-405a-a20e-ea6166eba0b1','a8d88bdb-8ca5-4ae8-a870-52b24ada1158','5321cc86-ede0-495a-a489-322ca2d71af5',N'Activa','2026-12-23T14:31:55.067'),
('35efa860-1791-48f5-b8d3-ea8d5b536724','d897f1b8-a9ef-487a-8a3a-0f5316e203a9','c0030001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('1b7ed8a7-4dd9-498c-b7db-eaba39ea9e60','f008dc4b-33dc-4be8-b8bb-35b630b09f4c','c0050001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('90e78360-08c4-4b1c-995c-eacb0ed707ec','c950d0e1-30dc-4f32-9407-b43a025c27be','2de9ff74-8edc-49a7-90d9-e9e0db5e36fb',N'Activa','2026-12-23T14:31:55.067'),
('71f4df8a-a46c-43ec-8842-ead126d4c9ab','4911ca6e-cf97-4970-9117-9d9ce5a06866','6565fc71-03ed-4bbc-b741-0d483368e6d1',N'Activa','2026-12-23T14:31:55.067'),
('98c146b6-a92d-4018-9f0e-ead572d687ca','bf939368-3eef-4041-88dd-a88a84f83591','c0060001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('5e3b2bdf-6f37-4c9c-a61a-ead78d84f52d','46a8dd16-8b84-405c-821f-379080ced578','9e1e690f-bf76-43f1-ab07-44e3aac48aa9',N'Activa','2026-12-23T14:31:55.067'),
('6e524380-3451-4de2-a53f-eadba8d67ea9','2f301a64-a908-40dc-a7c2-da9c0463262e','1029af25-c609-4403-ab01-1bdd6173a2f6',N'Activa','2026-12-23T14:31:55.067'),
('4fbc5daf-0263-4cca-a031-eb051c71bfd8','c179322d-6ffd-465d-8fb3-3a49d7da0022','c0050001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('0c8e7939-e0b3-420c-9252-eb082599e975','3720420e-ed5f-4ae1-bcf8-6408da6039dd','c6f17af2-5e99-4d7a-bdeb-688f0e28536a',N'Activa','2026-12-23T14:31:55.067'),
('f276b21b-16f3-49e5-999c-eb893c0e0c59','2f301a64-a908-40dc-a7c2-da9c0463262e','69841629-27b1-4106-96bf-ad0eab4e2833',N'Activa','2026-12-23T14:31:55.067'),
('721b9b23-1a75-4013-a683-eba1f3b7a1e5','9973337b-7e2a-4f1b-b6c6-4ba991c38f8f','4dae1257-b9e6-4b87-ac22-bbf2efae0aa6',N'Activa','2026-12-23T14:31:55.067'),
('b587aa20-2c2f-4556-81f4-ebcf782696f8','60e51452-d234-47de-a202-5ca2d19556c4','c0060001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('93e92700-8f60-4b0e-97ba-ebd96edb8e61','278b68bf-0f18-4110-b22d-7ad20f384957','88939ecd-7b36-4815-9a1d-f87d805c3236',N'Activa','2026-12-23T14:31:55.067'),
('7b20e192-0ba6-4d91-a7aa-ebdd723ce29d','4049963b-e25e-419b-9dd9-ac0f532f64c4','68c832ad-5d21-44a3-9fe2-d736327cc76e',N'Activa','2026-12-23T14:31:55.067'),
('06ac6c4a-d76f-4022-b29f-ebe001d789ec','44c1e2ca-5dab-43e9-913e-b41a867c1337','2d4d339b-dd50-4e76-8d4c-b3f1154a506a',N'Activa','2026-12-23T14:31:55.067'),
('676c4eb5-92d0-4eeb-96b3-ebf33a3fd4d6','f24b9308-0733-e649-2cad-803487706874','c0010001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('cfe8e61c-695b-4091-bbd3-ebfd5d6abe06','a8d88bdb-8ca5-4ae8-a870-52b24ada1158','c0020001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('a6adfe1e-ee98-4f47-9734-ebfe3b581700','fe1a8dfb-1962-473e-8247-27434eb3ba23','15e92930-bebc-4a64-aad3-0c93a962f64f',N'Activa','2026-12-23T14:31:55.067'),
('2a6a9ed5-f7d5-48e9-b5bf-ec0e22089acc','847d0c20-7f80-44ba-9328-3ad2578447ed','23044873-faff-4710-aa90-a36099ade0ff',N'Activa','2026-12-23T14:31:55.067'),
('510c154a-5d7a-4a3a-a1a5-ec18d72467b4','bf939368-3eef-4041-88dd-a88a84f83591','544c8345-e987-4a3e-86f2-2cfec9091061',N'Activa','2026-12-23T14:31:55.067'),
('b5842ce2-683f-4f35-82c6-ec1bb7311ddb','4a574336-3d5b-a24d-97e4-482a0a66bb7d','b0020001-0000-0000-0000-000000000012',N'Activa','2026-12-23T14:31:55.067'),
('0ac05ae9-e3ab-4daa-9b59-ec40375528cf','96ad81a0-22b8-4012-8352-34c8e1f73f0a','15e92930-bebc-4a64-aad3-0c93a962f64f',N'Activa','2026-12-23T14:31:55.067'),
('c8ebe1b4-5582-4681-8d94-ec40c0b28caa','fde1bc01-2694-4f96-844f-c1f16d238b85','c0030001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('c8648b41-b96b-404d-aa8c-ec49b8098885','5b1af946-a3e4-49e6-8c9b-b8acabdd093b','c0050001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('5254ad91-ea27-4e1e-873b-ec59efb48468','f7ed8694-ab64-42d0-b881-ff33d9b0ac36','da3d46b8-cb99-46b4-bdc9-51ad616467c6',N'Activa','2026-12-23T14:31:55.067'),
('ef8465bd-de90-4dfe-a462-ec99a4907500','3ffc4e6f-0485-4fa4-9aec-2acd9fddcfa9','3e6d49fe-0082-43ca-b61a-663a984378b4',N'Activa','2026-12-23T14:31:55.067'),
('83afcb7e-f0b5-4277-92cc-eceed78b17e3','c940757a-80f7-4bf1-ad01-3f3e292c176e','cbec1b80-bc8c-4f4d-889a-02ffa985d5ab',N'Activa','2026-12-23T14:31:55.067'),
('f4e5ea88-eab1-4921-8834-ecf3e902bc47','6fba10b1-3bc8-480a-9a3e-d78c3927e1b3','68c832ad-5d21-44a3-9fe2-d736327cc76e',N'Activa','2026-12-23T14:31:55.067'),
('a0217788-dd94-4790-82df-ecf72c49fbbd','ca6f1672-e348-cbbf-36cc-40dbf6a55051','530f726e-2565-4eed-8960-126a26c9f44b',N'Activa','2026-12-23T14:31:55.067'),
('95985b5b-0de0-450c-a53b-ed1bee1873ff','8a06e765-4fce-400a-9aa2-dbef18dd8847','c0070001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('b7ce38ed-4f43-4f59-9b1d-ed2dc9f7b452','8f5ca336-4c88-418f-8622-098b34a1c353','c0060001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('9764ef1e-e4a1-4f6c-bc42-ed30f3016c74','490debb7-7ec5-d909-7c50-93ec9be61319','869cf256-e07a-48a0-b9f5-81c20a71d968',N'Activa','2026-12-23T14:31:55.067'),
('874449be-0459-47c6-b09d-ed38ecf83e9a','246eafe2-239f-460f-a079-9b600e55b96f','c0010001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('c7763657-88fb-4d07-a0a8-ed479e7e086a','cedacf6a-70a6-48b5-a327-061d3282659c','c0050001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('82c20928-30cb-4578-becb-ed87c0b2c1dc','f9e5c16b-bf0c-4381-a7a9-f6ed61cb031f','947c6dc3-658d-4411-a9a1-ac56e57457ac',N'Activa','2026-12-23T14:31:55.067'),
('fc0726b3-80d3-4c9e-afcf-eda141da2018','220deab1-ebd8-4024-9921-2658c894201f','aa3bbf8b-17f4-45db-90d4-97c93cdbda57',N'Activa','2026-12-23T14:31:55.067'),
('629bafb4-4ae6-4805-ad84-eda698bbfa0a','d9ce63ee-ffa6-4408-8225-04cb009cd34e','43e3a386-c6ee-4362-b059-25a64e6a0822',N'Activa','2026-12-23T14:31:55.067'),
('c0cdbe72-1140-49c2-b021-edc0f56ad579','f32b447b-e34e-0b56-fccc-e70e86ae614c','b0020001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('c5042451-d23d-49f4-88ed-eddf6bbbc29b','4911ca6e-cf97-4970-9117-9d9ce5a06866','88939ecd-7b36-4815-9a1d-f87d805c3236',N'Activa','2026-12-23T14:31:55.067'),
('506a5b8d-d6c9-4dbf-bb6a-ee0771a5751c','bf939368-3eef-4041-88dd-a88a84f83591','c0060001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('1f9bd882-fcab-417f-b040-ee17a844718a','c940757a-80f7-4bf1-ad01-3f3e292c176e','3e6d49fe-0082-43ca-b61a-663a984378b4',N'Activa','2026-12-23T14:31:55.067'),
('b95ba6cb-827e-41b3-aa5c-ee35f1ae1c35','4911ca6e-cf97-4970-9117-9d9ce5a06866','6f34fe27-3a93-4693-b2ae-489b5633902b',N'Activa','2026-12-23T14:31:55.067'),
('5a565a00-bec9-4b18-bd40-ee64bb85713e','0baea420-f0c0-aae1-7b49-132e8be7cb25','b0020001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('8242effb-c904-413b-844b-ee9635b014f2','1240f2ec-b0a2-43d8-ac7c-132b0d98ec54','cc7d66c5-57cf-467e-9ea8-a2f584b13a4c',N'Activa','2026-12-23T14:31:55.067'),
('f792b4eb-5b30-4269-9cf2-ee986f39c0e3','42f9e2e2-b145-4be5-b5bd-d61d4f0f399c','da3d46b8-cb99-46b4-bdc9-51ad616467c6',N'Activa','2026-12-23T14:31:55.067'),
('1fef97a3-aef1-425d-b4b0-eea179958bc7','c3d13ca1-8931-4cfe-997a-5f908cc507a6','c0020001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('23d5a666-1871-4a59-b4b1-eea569a7d647','4da49369-fc25-4462-9160-585cf0fdf471','7063542d-09c9-4528-9321-d440971992f7',N'Activa','2026-12-23T14:31:55.067'),
('609b3871-7be7-444f-a6c8-eeac83c33e76','847d0c20-7f80-44ba-9328-3ad2578447ed','c6f17af2-5e99-4d7a-bdeb-688f0e28536a',N'Activa','2026-12-23T14:31:55.067'),
('296c4c2c-8efc-48ab-9f5d-eeb4e13939d7','90680a89-6c06-4459-b22d-c241a15c292d','88bc2a18-6331-4545-adc5-5083fb7b86ec',N'Activa','2026-12-23T14:31:55.067'),
('6f3f7911-a7b0-45cf-b13e-eeb80255429f','b77f87d6-9002-4d09-81e6-047ec8b659fc','24dfceb4-516d-4929-b263-0c1b62a9275b',N'Activa','2026-12-23T14:31:55.067'),
('1fb93978-92bb-43ad-b641-eef9ae57e7ab','2e836eb2-04c4-f662-5b3e-d1e8ba5b6791','530f726e-2565-4eed-8960-126a26c9f44b',N'Activa','2026-12-23T14:31:55.067'),
('6b71a943-b0c1-4120-a85d-eeff44782d7c','6bd30820-7f2c-7ad5-12c1-612676b9d7b8','b0020001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('f0cbceb0-928b-4cdb-8087-ef1e26006935','3c35ac6e-af41-4273-a7c5-1a4a9ede2340','727e7150-4ade-4a25-870e-62af6ba50f52',N'Activa','2026-12-23T14:31:55.067'),
('56906ed7-4229-4532-8a58-ef29a229bb55','e13e1e19-1b1b-40ae-a659-e89301793f97','c0070001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('e27c6f80-a1cd-4d59-beef-ef39054f35a6','3720420e-ed5f-4ae1-bcf8-6408da6039dd','3a2da7be-802e-4514-bb1f-bcc4b95b03f3',N'Activa','2026-12-23T14:31:55.067'),
('c33f05d9-7db0-48f1-a59c-ef3e562b2760','51040a8b-c8cf-f38c-4c50-d458b3084edc','cddd8381-1d33-4f29-a9cc-cea3b0891478',N'Activa','2026-12-23T14:31:55.067'),
('c881d21a-f0c6-4fa6-a3bb-ef4f6f9822a9','8fd3eae2-1875-416f-9747-06bb7b8d87b0','c0060001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('a41fce0e-9c50-4d3a-a997-ef5ba12959a2','ca6f1672-e348-cbbf-36cc-40dbf6a55051','11c6d13f-c619-4df0-97c7-a27532223fb7',N'Activa','2026-12-23T14:31:55.067'),
('49505205-b5c4-4017-9e25-ef5fdcd63768','4049963b-e25e-419b-9dd9-ac0f532f64c4','1097e28c-4729-4809-ac8f-a231910e6426',N'Activa','2026-12-23T14:31:55.067'),
('e2b46640-f45b-4701-8c71-ef6797ba5a2a','acc0b633-c1a2-4b58-8f0b-1b1a5ec420c3','f2f4f83e-e8df-40db-a6f1-f45c775f3641',N'Activa','2026-12-23T14:31:55.067'),
('2de1f9f6-a825-404f-85c1-ef72ac91a418','96ad81a0-22b8-4012-8352-34c8e1f73f0a','b83894c5-bfff-41c7-9312-7b0dd1dcd1af',N'Activa','2026-12-23T14:31:55.067'),
('b4d2e11c-b2ac-4828-9c83-ef866efbce7b','1240f2ec-b0a2-43d8-ac7c-132b0d98ec54','e3f1c60d-ce66-4b3b-acd5-ada29f18f9be',N'Activa','2026-12-23T14:31:55.067'),
('a85671f4-81df-4666-8e0e-efa818f42a2e','c179322d-6ffd-465d-8fb3-3a49d7da0022','c0050001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('f9985a5a-d928-4c20-88d5-efcb51c66433','78da8455-79d6-4f7b-8d45-c0e0947e0fea','e3be6bff-a54c-4d8a-8496-ea02773dd551',N'Activa','2026-12-23T14:31:55.067'),
('119c4700-910d-464a-b4f1-efe6e25c5f0e','c179322d-6ffd-465d-8fb3-3a49d7da0022','20343bcb-78f9-4151-923d-56049f795e32',N'Activa','2026-12-23T14:31:55.067'),
('e91fdae3-2fe1-4d67-8507-f0094ec80474','80342c16-ff45-4a9b-91f2-b0bbcf82afcf','88bc2a18-6331-4545-adc5-5083fb7b86ec',N'Activa','2026-12-23T14:31:55.067'),
('91b4a3e5-5dd7-4fcd-9917-f00b9c5e8fad','fe1a8dfb-1962-473e-8247-27434eb3ba23','c0030001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('eeb253a3-0a95-437e-b2e1-f01fc391aa95','1cdb9514-7f11-41e7-a106-bb79d92c6d1e','c0020001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('2eae323f-133f-450c-bbcc-f022f1a74446','9ba9a5fb-c3b8-b2f1-1e78-ce7857bec81c','819c09ad-402a-43b6-8175-879c0049ba19',N'Activa','2026-12-23T14:31:55.067'),
('8d5d1bc4-4e8c-4d38-9fad-f023764a1266','d10b2664-bcd4-4b6e-b7fc-5b90a46f802b','c0030001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('d87f0d46-db68-4056-8d39-f036c91c311d','4a574336-3d5b-a24d-97e4-482a0a66bb7d','97b82d1d-0f0c-4793-b771-7cb801ba66b4',N'Activa','2026-12-23T14:31:55.067'),
('c6d79f48-4708-4b46-8f9b-f038b9d88433','52341011-2a40-c95e-de6a-13b36a955f9c','97b82d1d-0f0c-4793-b771-7cb801ba66b4',N'Activa','2026-12-23T14:31:55.067'),
('07017909-603f-4e63-af3f-f0467e4aef6b','4da49369-fc25-4462-9160-585cf0fdf471','4dae1257-b9e6-4b87-ac22-bbf2efae0aa6',N'Activa','2026-12-23T14:31:55.067'),
('325aed92-1df7-40d3-be5f-f05a596579bb','cfaa697f-a1cc-e739-5ff3-d0b1adbfff3a','819c09ad-402a-43b6-8175-879c0049ba19',N'Activa','2026-12-23T14:31:55.067'),
('a103160f-fe4a-4cb4-8bb1-f0864e318987','220deab1-ebd8-4024-9921-2658c894201f','5bc41480-0156-407e-8e19-8c51128f58d6',N'Activa','2026-12-23T14:31:55.067'),
('c7f1d061-2d47-4548-8d13-f0d09f7dd2bb','d46995f6-fcea-4b23-a251-9f6c7e2a6fcf','727e7150-4ade-4a25-870e-62af6ba50f52',N'Activa','2026-12-23T14:31:55.067'),
('925e330a-8ddb-4f33-b630-f0eb58957920','2452516d-5d24-4d9d-8299-ed8b2ab6fe86','c0010001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('897f35b8-8875-4a4b-97e1-f0ee8bc7bed4','44c1e2ca-5dab-43e9-913e-b41a867c1337','c0050001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('409965fb-e476-4a25-893f-f130061dc370','a85a8f6f-6b38-9728-0499-34af212a08cf','b0020001-0000-0000-0000-000000000012',N'Activa','2026-12-23T14:31:55.067'),
('abe29cc3-02d9-4a40-b7ba-f1368e312b65','252109c1-9e48-457f-bcea-92360ad760b8','11f0882c-ae9a-4b64-928b-698e03f6433a',N'Activa','2026-12-23T14:31:55.067'),
('51518e94-8e5c-486e-9eb9-f13a7944a229','3758fa65-27eb-4700-bd01-5ee280816fc8','c0020001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('cb094adb-d840-4ec1-a8fa-f152ee1aeb35','d7a297f3-4359-4431-a13b-2fedce35768a','10fe18b5-5671-40f3-bf06-3d6f3a0a1f2d',N'Activa','2026-12-23T14:31:55.067'),
('37e410c6-10f8-4fb0-8509-f187a29234cc','c58347d2-3e81-4ba8-b0ae-c2061e938663','c0070001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('55ebd66d-c9ef-4df5-888f-f1f9f7b96b33','4da49369-fc25-4462-9160-585cf0fdf471','ca72516a-3035-4272-8452-5c0704712b0d',N'Activa','2026-12-23T14:31:55.067'),
('9c075c46-5d82-4078-bc88-f22b6ff9e93f','78da8455-79d6-4f7b-8d45-c0e0947e0fea','c0050001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('40d668ae-8a8b-4e5b-a6b6-f23c752277fe','9ba9a5fb-c3b8-b2f1-1e78-ce7857bec81c','98fd3450-5ffc-4079-9f5c-c935aa9bb6ea',N'Activa','2026-12-23T14:31:55.067'),
('a04889b3-ac47-41d3-bc2e-f250d313fcfe','3720420e-ed5f-4ae1-bcf8-6408da6039dd','e3f1c60d-ce66-4b3b-acd5-ada29f18f9be',N'Activa','2026-12-23T14:31:55.067'),
('456a4d3d-b183-4e17-89f0-f2677d7518c0','54b5e538-8ef1-43f2-bc0b-7084ef3461d7','c0070001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('338096ce-30bb-4405-aa51-f278048281f7','4911ca6e-cf97-4970-9117-9d9ce5a06866','5c0eef9c-f526-4fcb-a3cc-3c035506ed80',N'Activa','2026-12-23T14:31:55.067'),
('63c17cd8-c5b8-4057-9399-f2cbdf7e8e13','f24b9308-0733-e649-2cad-803487706874','1b8c76c9-45d0-44e5-bc09-9d0946b1e18a',N'Activa','2026-12-23T14:31:55.067'),
('eb63b7e7-6c69-4e9e-9202-f2e3d82b436a','5b1af946-a3e4-49e6-8c9b-b8acabdd093b','c0050001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('6ccb3dd7-4843-4bd9-bd28-f2e485625dde','a43e08e6-42e1-457c-989d-eb3ade465e1e','cc7d66c5-57cf-467e-9ea8-a2f584b13a4c',N'Activa','2026-12-23T14:31:55.067'),
('dc05fdfa-2972-4c52-a5da-f2ec882445a6','847d0c20-7f80-44ba-9328-3ad2578447ed','7f6301dc-8ef2-4b05-8f6e-e566ce26f1f9',N'Activa','2026-12-23T14:31:55.067'),
('ac646aa8-401e-4b52-9c0d-f2f5ac3af328','aa3e2733-664b-4114-be12-879dd786f0cd','7d87dc0f-47b5-4308-a9de-e75fbfbd3844',N'Activa','2026-12-23T14:31:55.067'),
('3256430f-565b-47a8-8aeb-f30b7811a5a0','bf939368-3eef-4041-88dd-a88a84f83591','c0060001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('de607014-24ef-4685-bef7-f3349409eb13','7926db74-3b17-4521-a553-3590e5488988','c0030001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('931352dc-b221-4462-9ed9-f33a39fe1036','dbffeaf0-c489-4f40-b502-e6d2ec4b815d','11f0882c-ae9a-4b64-928b-698e03f6433a',N'Activa','2026-12-23T14:31:55.067'),
('a82523b4-dd9e-46ca-8fc3-f33e5eb72711','e1b20322-a39a-4fad-b0d7-ce086fa2a887','6565fc71-03ed-4bbc-b741-0d483368e6d1',N'Activa','2026-12-23T14:31:55.067'),
('4fb36ffd-ef87-4391-ab4e-f36a58a7796d','80342c16-ff45-4a9b-91f2-b0bbcf82afcf','9e1e690f-bf76-43f1-ab07-44e3aac48aa9',N'Activa','2026-12-23T14:31:55.067'),
('0d7ff136-e763-4b4b-afa2-f3752eb73e03','5960d6df-7dfa-4da7-8689-37504d62d1e2','c0020001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('d584d023-72aa-4207-bcf5-f37664062025','d9ce63ee-ffa6-4408-8225-04cb009cd34e','1a55ff35-85e6-4ba1-b17c-90bdd8c1453d',N'Activa','2026-12-23T14:31:55.067'),
('0d88015f-adca-47db-9021-f37b451a5cca','4f51d84e-cea7-49a3-8738-7acc694f5811','9e1e690f-bf76-43f1-ab07-44e3aac48aa9',N'Activa','2026-12-23T14:31:55.067')
;
INSERT INTO [aca].[Matriculas] ([Id],[EstudianteId],[SeccionId],[Estado],[FechaMatriculaUtc]) VALUES
('0e2cbc1f-4732-4109-b332-f386ea24755e','bb49a37e-afc4-3a56-77cc-96370950c9a2','b0020001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('ae011bbb-6192-4615-8b25-f3aaf40e6605','a88a52ac-59f5-4021-8f15-ab77e46d7a1c','c0060001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('cf5ea3d9-c3f7-48ef-a24b-f3c3298c95c1','dcb01fc2-513e-43f5-b800-42a8abcec769','226be970-e50f-4c50-b257-359d92b49767',N'Activa','2026-12-23T14:31:55.067'),
('59127d8b-6fbc-4962-8b25-f3cb895f73b0','d3199556-dad9-a1c6-9d5f-a5d693e35f20','b0020001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('5870d7c7-36ec-4e29-95fa-f3eae7febc57','dcb01fc2-513e-43f5-b800-42a8abcec769','c0020001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('ea1271f5-f758-493d-9c3b-f3f4dc00f890','91ffb70e-9cad-435c-9878-5a1c35bf239b','a25bf876-cb5d-4f56-9033-1abc8b196c46',N'Activa','2026-12-23T14:31:55.067'),
('549ffd83-69e7-43ed-8538-f40407897177','aa3e2733-664b-4114-be12-879dd786f0cd','c0060001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('93281394-9db9-4c1f-b963-f41b6802ac9d','f008dc4b-33dc-4be8-b8bb-35b630b09f4c','c0050001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('968af212-f976-4007-96ef-f41e95604acf','bb49a37e-afc4-3a56-77cc-96370950c9a2','b0020001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('1c0bb11e-6f1e-4c2f-b7c0-f435be840e30','2d780848-6cf2-41a3-adf6-389d65c3fb9a','5e2a88c7-d4a1-495f-a3d2-482223350b2e',N'Activa','2026-12-23T14:31:55.067'),
('ff5b90e1-be60-4546-b6c2-f4387a0e2ff6','1fd06cf4-1dfa-430c-b8bf-2201519277cb','c3eb502f-cecf-40fb-b988-c0282b872d7e',N'Activa','2026-12-23T14:31:55.067'),
('7d6672bc-bcbe-40f9-8799-f4464fd37b1a','2d780848-6cf2-41a3-adf6-389d65c3fb9a','c0010001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('5c25878a-383f-4aae-a369-f464cbff53c6','d3199556-dad9-a1c6-9d5f-a5d693e35f20','819c09ad-402a-43b6-8175-879c0049ba19',N'Activa','2026-12-23T14:31:55.067'),
('8a9efda1-7b1e-4f81-a5a6-f46e22f078df','21b6bbc7-a99c-4671-8da3-992ba17a2b5d','1b8c76c9-45d0-44e5-bc09-9d0946b1e18a',N'Activa','2026-12-23T14:31:55.067'),
('63eaa47e-dbe8-473f-8bee-f47df68f107a','a88a52ac-59f5-4021-8f15-ab77e46d7a1c','c0060001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('a239b912-2e81-4e26-b052-f4803915023d','b73b4c2f-b91c-4aa5-8dbe-640c167c588f','c0060001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('fe284ff6-f3a6-4bc6-94b4-f483fc823891','dcb01fc2-513e-43f5-b800-42a8abcec769','4b9d2b71-cd75-4ce7-a528-e71be086e761',N'Activa','2026-12-23T14:31:55.067'),
('5298909f-120f-4663-b8a0-f48c6decbb29','fe1a8dfb-1962-473e-8247-27434eb3ba23','5d82dee9-7dcc-4376-a433-c7754bba9df8',N'Activa','2026-12-23T14:31:55.067'),
('b04c5d8e-27ae-411c-a0c9-f4d8cc2ad720','cedacf6a-70a6-48b5-a327-061d3282659c','c0050001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('35e9453c-61d4-4a7b-af47-f4fbbde85639','4b6641c5-8aff-0667-f4e3-fabb17f172d9','b0020001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('d76e04e3-26fa-4c68-a056-f501591ce9aa','c3f83ac4-3d04-46de-bc5d-fa8d8b7208b6','c0030001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('04a11f99-0a82-4b0f-8651-f529855f9aa2','1cdb9514-7f11-41e7-a106-bb79d92c6d1e','82df2b81-ce19-4760-b205-cf8abc114efe',N'Activa','2026-12-23T14:31:55.067'),
('8e54eb45-29e9-4368-8605-f529b638cb56','e1b20322-a39a-4fad-b0d7-ce086fa2a887','544c8345-e987-4a3e-86f2-2cfec9091061',N'Activa','2026-12-23T14:31:55.067'),
('161a1326-5fcf-4588-b9be-f534c90e2ea8','c940757a-80f7-4bf1-ad01-3f3e292c176e','a25bf876-cb5d-4f56-9033-1abc8b196c46',N'Activa','2026-12-23T14:31:55.067'),
('e4d2bf1f-1a0e-4e99-ba36-f55c264d886f','b77f87d6-9002-4d09-81e6-047ec8b659fc','cfd0ed0b-3753-4ce6-bb08-66d558019165',N'Activa','2026-12-23T14:31:55.067'),
('290d3209-1e2f-4676-88c1-f55efc5d7f0d','fe1a8dfb-1962-473e-8247-27434eb3ba23','c0030001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('88e0ad30-2893-45be-b294-f580d1607ad4','847d0c20-7f80-44ba-9328-3ad2578447ed','c0050001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('d9d9be20-86c7-4c50-8ae9-f589d8cccc42','2e836eb2-04c4-f662-5b3e-d1e8ba5b6791','b0020001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('36000dd7-5b56-46da-8a49-f5b4b0326182','ebc402ac-10a6-4989-9f39-abad2be683c5','cc105f2f-7347-4f70-b941-6631e0fc92c8',N'Activa','2026-12-23T14:31:55.067'),
('aa41508c-7477-4bd9-b34e-f5cbfc42fb16','4b6641c5-8aff-0667-f4e3-fabb17f172d9','ec611e93-b251-4777-8a4a-7f8dba649e21',N'Activa','2026-12-23T14:31:55.067'),
('ce3e5af4-2b18-4ea7-b547-f5ccc872a589','ca6f1672-e348-cbbf-36cc-40dbf6a55051','b0020001-0000-0000-0000-000000000012',N'Activa','2026-12-23T14:31:55.067'),
('6b0f81ef-9783-4baa-b23b-f621c8925329','0cd7e5c4-2ebe-4025-9406-5c943c66817f','e3f1c60d-ce66-4b3b-acd5-ada29f18f9be',N'Activa','2026-12-23T14:31:55.067'),
('76921645-b672-43ab-ae5a-f64d534b53b5','59a94d45-4a94-4e5a-b905-52265341789b','444aca47-67ca-4d06-a2ee-98764a86aa3a',N'Activa','2026-12-23T14:31:55.067'),
('1d7e0f37-391b-42c2-a3c4-f65151d62772','cc030b92-9c8b-4e29-93fc-bc495b06447e','1a55ff35-85e6-4ba1-b17c-90bdd8c1453d',N'Activa','2026-12-23T14:31:55.067'),
('bb36c959-64b6-401f-8d0e-f655f533141f','9973337b-7e2a-4f1b-b6c6-4ba991c38f8f','2de9ff74-8edc-49a7-90d9-e9e0db5e36fb',N'Activa','2026-12-23T14:31:55.067'),
('40e0e748-c7a5-4d0b-8ad8-f663c87be4c4','1d2311a0-4aa2-4329-8620-a6a523c95031','9e1e690f-bf76-43f1-ab07-44e3aac48aa9',N'Activa','2026-12-23T14:31:55.067'),
('c5ad42b3-d79a-45f0-a8fb-f669a2672442','d46995f6-fcea-4b23-a251-9f6c7e2a6fcf','c0020001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('646806dd-9c31-4e35-8ea6-f66ab6510524','9973337b-7e2a-4f1b-b6c6-4ba991c38f8f','cfd0ed0b-3753-4ce6-bb08-66d558019165',N'Activa','2026-12-23T14:31:55.067'),
('c378cd22-dbcc-4def-ad56-f66ff2d82c78','5626d32c-dfce-429f-b922-176d0f7ed253','c0070001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('6ef3cabe-c279-439c-87ea-f6826317a757','f008dc4b-33dc-4be8-b8bb-35b630b09f4c','c0050001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('4b08ba71-6118-471d-af93-f6a5d6a42523','60e51452-d234-47de-a202-5ca2d19556c4','d7919b78-5505-446d-b710-7418b3c71122',N'Activa','2026-12-23T14:31:55.067'),
('2cb01a5d-760b-47e1-84fd-f6cef3f999fa','f008dc4b-33dc-4be8-b8bb-35b630b09f4c','cc7d66c5-57cf-467e-9ea8-a2f584b13a4c',N'Activa','2026-12-23T14:31:55.067'),
('85aa1c78-f841-4232-bb6f-f6d00e6b0ba8','b2e7a95f-2f08-4e81-ab75-8eb1577676ae','4dae1257-b9e6-4b87-ac22-bbf2efae0aa6',N'Activa','2026-12-23T14:31:55.067'),
('cea5e76e-defd-4761-8177-f6e1595f05cd','4da49369-fc25-4462-9160-585cf0fdf471','a0e4fac5-32b9-4366-bbd9-fc0cd4ad3732',N'Activa','2026-12-23T14:31:55.067'),
('76b1b7b6-ae7f-49e5-8b74-f6e2e3d7397d','d7a297f3-4359-4431-a13b-2fedce35768a','c0020001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('b46afff1-2bba-4bc5-9f5e-f6e9273e1f71','3758fa65-27eb-4700-bd01-5ee280816fc8','c0020001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('3e7596bf-9f1d-4322-823d-f701bc3a213f','e6f1671b-9d3e-43e7-b925-943ceff8bf02','2616b206-787a-4a53-9a13-85001582c72e',N'Activa','2026-12-23T14:31:55.067'),
('ca3a4b00-96a4-40b9-a7c0-f70b3719abbe','c3f83ac4-3d04-46de-bc5d-fa8d8b7208b6','d49a1f85-721d-479a-824a-791621b666be',N'Activa','2026-12-23T14:31:55.067'),
('0a1165a4-679f-4312-9442-f714b9b188cf','a85a8f6f-6b38-9728-0499-34af212a08cf','b0020001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('f179c8b3-caea-47c1-a845-f71cf3a268d2','371f1267-41bd-4667-8f52-7589b6f3c8f5','544c8345-e987-4a3e-86f2-2cfec9091061',N'Activa','2026-12-23T14:31:55.067'),
('e48bb5b7-650b-4191-9c71-f72f695ee32d','5960d6df-7dfa-4da7-8689-37504d62d1e2','241bf23c-c6f0-4eaa-8f26-04f323b93c47',N'Activa','2026-12-23T14:31:55.067'),
('a78f6d98-6542-41ee-8ca3-f73a130fad56','efb5229e-a95b-4a5d-b35d-27400d805862','74007985-7ffe-4d00-99a0-999d3129f69d',N'Activa','2026-12-23T14:31:55.067'),
('c66db5e5-1478-4934-83f8-f76ce73f0bf3','acc0b633-c1a2-4b58-8f0b-1b1a5ec420c3','c0010001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('0a158890-3e4e-4cf8-a0d8-f7781c3d30fa','41d2a329-2e96-4a9b-857a-0eef24fb9858','9e1e690f-bf76-43f1-ab07-44e3aac48aa9',N'Activa','2026-12-23T14:31:55.067'),
('d4ad5bd1-41a6-4938-b5d1-f781ad6394e2','0dc7865a-b3cb-4915-b952-edff4cae9e24','c0020001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('c449bb5e-fe52-4ed9-8dcc-f7973d060e8e','90680a89-6c06-4459-b22d-c241a15c292d','c0010001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('20758a8d-ce1a-446c-8ef1-f7a113923324','4da6fc7b-fd6f-12d7-5440-027c2aeec1b3','ec611e93-b251-4777-8a4a-7f8dba649e21',N'Activa','2026-12-23T14:31:55.067'),
('f0f6af89-3ec7-4291-8c53-f7c597265bd0','1cdb9514-7f11-41e7-a106-bb79d92c6d1e','5bcadc37-9022-4108-b601-57347154ad27',N'Activa','2026-12-23T14:31:55.067'),
('c2af9ff2-06d5-48a0-a392-f7fb0f627743','5b1af946-a3e4-49e6-8c9b-b8acabdd093b','c3eb502f-cecf-40fb-b988-c0282b872d7e',N'Activa','2026-12-23T14:31:55.067'),
('95f67075-a97c-42c6-8439-f80d2db5becd','0913bd68-707d-4a4f-9f4a-6b2544d57259','c0020001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('ef57c9f4-32b8-4f99-96a2-f80faf3f47e3','0913bd68-707d-4a4f-9f4a-6b2544d57259','c0020001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('f1b08059-ff11-4d78-8b68-f81efe243eeb','5108acae-5385-4c26-af35-0c518c515074','6630953c-02b5-44f1-beba-58df59279970',N'Activa','2026-12-23T14:31:55.067'),
('fb1b4f32-6451-49a1-aba8-f8312116b9fe','bf939368-3eef-4041-88dd-a88a84f83591','88939ecd-7b36-4815-9a1d-f87d805c3236',N'Activa','2026-12-23T14:31:55.067'),
('f0f0748f-d02b-44a9-b0c7-f836ba2ac5ba','efb5229e-a95b-4a5d-b35d-27400d805862','c0030001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('dc6e2b93-901e-415d-8d7c-f85d5ce6a713','75275d84-b8d7-dc53-e746-568e12d291d0','93318cda-351d-4196-a260-70e889d51276',N'Activa','2026-12-23T14:31:55.067'),
('931447fa-1b40-4211-b941-f86eaa0311ef','d10b2664-bcd4-4b6e-b7fc-5b90a46f802b','11f0882c-ae9a-4b64-928b-698e03f6433a',N'Activa','2026-12-23T14:31:55.067'),
('8dce124e-e9d8-4d51-8883-f87edfb94f6d','e6f1671b-9d3e-43e7-b925-943ceff8bf02','c0070001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('9be4efe8-2d29-41f1-b8ba-f87f99598841','95ae7f78-1090-490d-bd20-31f38427d8f1','a413e956-3d1a-4f79-9266-2fc4ab710082',N'Activa','2026-12-23T14:31:55.067'),
('404796e5-7829-419e-aa73-f88bf64f78cf','54b5e538-8ef1-43f2-bc0b-7084ef3461d7','24dfceb4-516d-4929-b263-0c1b62a9275b',N'Activa','2026-12-23T14:31:55.067'),
('6ca48d3d-c4d9-4768-8846-f8ae13cca44b','a8d88bdb-8ca5-4ae8-a870-52b24ada1158','c275b606-b8f9-4484-8485-800f214fd1f6',N'Activa','2026-12-23T14:31:55.067'),
('c04c734e-e41a-4e35-a2ef-f8b4f10f3e97','05de2cba-6697-4254-9f10-267a1268b590','c0070001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('1fd829b6-0543-45f1-8554-f8d1702a1f7a','44c1e2ca-5dab-43e9-913e-b41a867c1337','c0050001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('f3fe35e1-d161-4a2b-97ba-f8de436b390d','d10b2664-bcd4-4b6e-b7fc-5b90a46f802b','1a55ff35-85e6-4ba1-b17c-90bdd8c1453d',N'Activa','2026-12-23T14:31:55.067'),
('7273fce8-4653-47f2-a286-f90b2a8a9b3b','c950d0e1-30dc-4f32-9407-b43a025c27be','c0070001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('066e7a9c-b904-4c1a-a388-f93000fb8019','c58347d2-3e81-4ba8-b0ae-c2061e938663','5fb05b53-efbe-431c-b530-a2ef778d0840',N'Activa','2026-12-23T14:31:55.067'),
('8a44c017-a382-4b8f-ae70-f9aee8c1ce88','d3199556-dad9-a1c6-9d5f-a5d693e35f20','b0020001-0000-0000-0000-000000000010',N'Activa','2026-12-23T14:31:55.067'),
('14dd6b57-2df4-42f4-84f0-f9ddce52d029','05de2cba-6697-4254-9f10-267a1268b590','c0070001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('1b73b537-ddd6-4c42-bd97-f9e1a18557f7','79e10497-d66d-445e-8528-67ab8b3f78f8','20418072-c776-4d01-b316-7460b6b42ee8',N'Activa','2026-12-23T14:31:55.067'),
('b6fa7d74-fda9-40ab-8bb2-f9e676015cca','9d3249fb-e5ab-46c0-867c-370b0ec2e067','5c0eef9c-f526-4fcb-a3cc-3c035506ed80',N'Activa','2026-12-23T14:31:55.067'),
('e88602bd-b1e8-4957-a732-f9f5d6969570','5b1af946-a3e4-49e6-8c9b-b8acabdd093b','c0050001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('f335624c-5361-4b44-8018-f9fa392ad121','c3f83ac4-3d04-46de-bc5d-fa8d8b7208b6','c0030001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('18dbd4fa-469f-44a9-a079-fa1f2a80326e','80342c16-ff45-4a9b-91f2-b0bbcf82afcf','c0010001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('7efa7b3a-15a7-4b12-a254-fa237fdb0805','c3d13ca1-8931-4cfe-997a-5f908cc507a6','a413e956-3d1a-4f79-9266-2fc4ab710082',N'Activa','2026-12-23T14:31:55.067'),
('9af840c3-b5c3-4992-960a-fa2bde8a139b','d10b2664-bcd4-4b6e-b7fc-5b90a46f802b','43e3a386-c6ee-4362-b059-25a64e6a0822',N'Activa','2026-12-23T14:31:55.067'),
('9caf41ff-fc82-4c51-bcc9-fa307fdd1c81','c58347d2-3e81-4ba8-b0ae-c2061e938663','2de9ff74-8edc-49a7-90d9-e9e0db5e36fb',N'Activa','2026-12-23T14:31:55.067'),
('6aef128c-02f9-4528-8ac5-fa370e604421','f9e5c16b-bf0c-4381-a7a9-f6ed61cb031f','c0060001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('492b57d6-2114-409b-8c8b-fa4a8cae34ac','ebc402ac-10a6-4989-9f39-abad2be683c5','ede33b1c-a357-4dc5-b6cd-8620e7a11ece',N'Activa','2026-12-23T14:31:55.067'),
('e31502de-4539-4624-a8a3-fa601fd76035','a85a8f6f-6b38-9728-0499-34af212a08cf','530f726e-2565-4eed-8960-126a26c9f44b',N'Activa','2026-12-23T14:31:55.067'),
('225b1102-62d7-4a26-8d2f-faf4289c7099','d3199556-dad9-a1c6-9d5f-a5d693e35f20','98fd3450-5ffc-4079-9f5c-c935aa9bb6ea',N'Activa','2026-12-23T14:31:55.067'),
('d8950be1-b6db-415c-b122-fb0b4178fb88','f9e5c16b-bf0c-4381-a7a9-f6ed61cb031f','d2214227-a5b1-4bc6-8547-2c4c07f282bf',N'Activa','2026-12-23T14:31:55.067'),
('c3ff878f-d9b7-4225-bdf5-fb1930ff3ef7','bf939368-3eef-4041-88dd-a88a84f83591','c0060001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('74588139-cc13-4b16-b36e-fb2e5cfbdc50','246eafe2-239f-460f-a079-9b600e55b96f','69841629-27b1-4106-96bf-ad0eab4e2833',N'Activa','2026-12-23T14:31:55.067'),
('4361e959-c89b-4566-ac44-fb445fd5a53c','b77f87d6-9002-4d09-81e6-047ec8b659fc','2de9ff74-8edc-49a7-90d9-e9e0db5e36fb',N'Activa','2026-12-23T14:31:55.067'),
('87adf635-85d3-48ac-b466-fb4ebf972c2c','847d0c20-7f80-44ba-9328-3ad2578447ed','c0050001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('ca086e3a-da52-4c16-a227-fb56d140901f','3720420e-ed5f-4ae1-bcf8-6408da6039dd','90bf7d17-4abe-4250-8aae-6a4cfbe04288',N'Activa','2026-12-23T14:31:55.067'),
('333bafc5-6a94-47d4-beb9-fb628b07e741','252109c1-9e48-457f-bcea-92360ad760b8','c0030001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('f6736fa1-ed2d-4187-8d92-fb6ae2775174','adcd8088-ff8c-44a3-8858-ab4bd702d222','2616b206-787a-4a53-9a13-85001582c72e',N'Activa','2026-12-23T14:31:55.067'),
('50032354-e425-43a4-b8e3-fb77a5460aff','3c35ac6e-af41-4273-a7c5-1a4a9ede2340','c0020001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('b4df1a05-995e-41e5-94d7-fbba3ef16497','0913bd68-707d-4a4f-9f4a-6b2544d57259','226be970-e50f-4c50-b257-359d92b49767',N'Activa','2026-12-23T14:31:55.067'),
('6826d271-f9a8-446f-b94b-fbbb6971cdb4','b0eaf055-f890-4d0c-9cca-acbb6d70bfcf','cfd0ed0b-3753-4ce6-bb08-66d558019165',N'Activa','2026-12-23T14:31:55.067'),
('55d8bcf5-3b20-4226-b1d3-fbcb0261109c','779cfc42-52a6-4d82-a7c9-195bd0ab5bee','c275b606-b8f9-4484-8485-800f214fd1f6',N'Activa','2026-12-23T14:31:55.067'),
('41847b59-76ec-4f05-962b-fbd4cdde862f','acc0b633-c1a2-4b58-8f0b-1b1a5ec420c3','6630953c-02b5-44f1-beba-58df59279970',N'Activa','2026-12-23T14:31:55.067'),
('df1b147a-07e4-47ad-a0fa-fbd6825e30aa','9d3249fb-e5ab-46c0-867c-370b0ec2e067','c0060001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('2280ddf9-dad8-469b-adfe-fbe6ebd84e5d','21b6bbc7-a99c-4671-8da3-992ba17a2b5d','dbe34262-771a-4807-a417-0657eb66fd6b',N'Activa','2026-12-23T14:31:55.067'),
('2042cba3-6b9d-4fb9-8e8c-fbf94c7ddb25','c3f83ac4-3d04-46de-bc5d-fa8d8b7208b6','c0030001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('3a766848-cfa4-4517-aa42-fbfc42effdd8','dbffeaf0-c489-4f40-b502-e6d2ec4b815d','5d82dee9-7dcc-4376-a433-c7754bba9df8',N'Activa','2026-12-23T14:31:55.067'),
('01087782-f50b-448a-b690-fc18c7d66ba5','0daebe7f-43ee-444b-8465-c78414dadf07','7f6301dc-8ef2-4b05-8f6e-e566ce26f1f9',N'Activa','2026-12-23T14:31:55.067'),
('87730e29-f3e5-47c6-9d2b-fc19b7cc7de6','95ae7f78-1090-490d-bd20-31f38427d8f1','4b9d2b71-cd75-4ce7-a528-e71be086e761',N'Activa','2026-12-23T14:31:55.067'),
('476bb65e-7d63-447c-8478-fc19cb684c2e','17b5401d-f890-4dae-92b6-d46ca38a4acf','c0020001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('808dabd1-c34f-441d-be45-fc4f7a0058a1','7b5711cd-4ed5-4c6f-b328-ed0b29c22b41','cbec1b80-bc8c-4f4d-889a-02ffa985d5ab',N'Activa','2026-12-23T14:31:55.067'),
('c50e5036-86ca-4322-8731-fc5b9f456ff1','c3d13ca1-8931-4cfe-997a-5f908cc507a6','5321cc86-ede0-495a-a489-322ca2d71af5',N'Activa','2026-12-23T14:31:55.067'),
('1910a029-0929-42e6-95ad-fc681463e06a','6b103a01-8a9d-e27a-e729-cd71157c2a97','b0020001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('7f829d7c-87f3-4864-9f70-fc8a1d32a8b2','8f5ca336-4c88-418f-8622-098b34a1c353','5c0eef9c-f526-4fcb-a3cc-3c035506ed80',N'Activa','2026-12-23T14:31:55.067'),
('7e955fa4-0106-4658-b051-fc8b3b12e8c5','4da6fc7b-fd6f-12d7-5440-027c2aeec1b3','b0020001-0000-0000-0000-000000000012',N'Activa','2026-12-23T14:31:55.067'),
('0b276f5e-37ec-43e2-9cad-fc9d6f155465','fde1bc01-2694-4f96-844f-c1f16d238b85','aa3bbf8b-17f4-45db-90d4-97c93cdbda57',N'Activa','2026-12-23T14:31:55.067'),
('b1a6e9a8-71c2-4049-a076-fc9e34f77952','8fd3eae2-1875-416f-9747-06bb7b8d87b0','c0060001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('8df57de1-d4c3-44dd-b930-fcb1497b6b62','252109c1-9e48-457f-bcea-92360ad760b8','1a55ff35-85e6-4ba1-b17c-90bdd8c1453d',N'Activa','2026-12-23T14:31:55.067'),
('1a8927b9-d955-4af8-a6f5-fcb890e06528','ebc402ac-10a6-4989-9f39-abad2be683c5','88bc2a18-6331-4545-adc5-5083fb7b86ec',N'Activa','2026-12-23T14:31:55.067'),
('0ff9590c-5412-4da0-a7b6-fcba1ebde7da','b9c8f408-ef98-74fa-cdd8-b8b173be2af5','b0020001-0000-0000-0000-000000000008',N'Activa','2026-12-23T14:31:55.067'),
('50d922f5-09ca-4255-9305-fcbe42d7f9f1','3758fa65-27eb-4700-bd01-5ee280816fc8','4b9d2b71-cd75-4ce7-a528-e71be086e761',N'Activa','2026-12-23T14:31:55.067'),
('9166826c-4f4a-48b9-823f-fce832069d63','bf939368-3eef-4041-88dd-a88a84f83591','1097e28c-4729-4809-ac8f-a231910e6426',N'Activa','2026-12-23T14:31:55.067'),
('048af814-02a4-4ab1-b849-fce8639e5134','a88a52ac-59f5-4021-8f15-ab77e46d7a1c','c0060001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('e5b6bff7-2212-44f5-9eb6-fcfa086655e9','51d2bb5b-ed91-e4f9-3e03-9a387c8481db','98fd3450-5ffc-4079-9f5c-c935aa9bb6ea',N'Activa','2026-12-23T14:31:55.067'),
('3f9c4625-595e-4f95-bc0d-fd1ec36b00ad','90680a89-6c06-4459-b22d-c241a15c292d','c0010001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('72861f74-7c62-4622-b8a0-fd2b76188522','6fba10b1-3bc8-480a-9a3e-d78c3927e1b3','544c8345-e987-4a3e-86f2-2cfec9091061',N'Activa','2026-12-23T14:31:55.067'),
('9fa5704c-b788-48b9-b99c-fd2dd18129c3','a85a8f6f-6b38-9728-0499-34af212a08cf','b0020001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('d2c3df5e-eefe-4a91-aac0-fd3261510ecc','779cfc42-52a6-4d82-a7c9-195bd0ab5bee','c0020001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('23982995-0440-47c7-8f27-fd3a2c1cb310','61abf283-884b-43de-b64c-6c3d8577828a','c0060001-0000-0000-0000-000000000006',N'Activa','2026-01-06T08:00:00.000'),
('329c6637-30ea-4f81-8056-fd4d35079b7e','9d3249fb-e5ab-46c0-867c-370b0ec2e067','68c832ad-5d21-44a3-9fe2-d736327cc76e',N'Activa','2026-12-23T14:31:55.067'),
('db9ef69a-2869-43da-95b8-fd6033170163','220deab1-ebd8-4024-9921-2658c894201f','c0030001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('83d585f2-aa65-48ad-bbf8-fd6107f5afdc','f9e5c16b-bf0c-4381-a7a9-f6ed61cb031f','83e76f4c-77e5-4b5d-be50-a4bfbd7fff33',N'Activa','2026-12-23T14:31:55.067'),
('f5623868-7c42-4c45-871d-fd810284b3c1','adcd8088-ff8c-44a3-8858-ab4bd702d222','c0070001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('54d3e903-09a7-413e-b7fc-fd8c540568fc','6bd30820-7f2c-7ad5-12c1-612676b9d7b8','97b82d1d-0f0c-4793-b771-7cb801ba66b4',N'Activa','2026-12-23T14:31:55.067'),
('de1063f8-ff5f-4c65-8876-fdac2a33304a','d3199556-dad9-a1c6-9d5f-a5d693e35f20','6bc49248-b494-4ac5-bcad-6d74418343d5',N'Activa','2026-12-23T14:31:55.067'),
('e37d7bd8-eca4-43be-af17-fdb142a8a8ea','21b6bbc7-a99c-4671-8da3-992ba17a2b5d','c0010001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('4d8b8cdf-360b-4c50-9ab8-fdb7abf78679','7926db74-3b17-4521-a553-3590e5488988','1a55ff35-85e6-4ba1-b17c-90bdd8c1453d',N'Activa','2026-12-23T14:31:55.067'),
('ddcbb114-18f9-4232-bf18-fdb9d7328b60','0daebe7f-43ee-444b-8465-c78414dadf07','3a2da7be-802e-4514-bb1f-bcc4b95b03f3',N'Activa','2026-12-23T14:31:55.067'),
('5485725f-29e7-4d23-bc3d-fdd5b8644d64','6b103a01-8a9d-e27a-e729-cd71157c2a97','46d0564c-f2e7-4e7c-a4ec-82321ff02861',N'Activa','2026-12-23T14:31:55.067'),
('66888398-e7d8-410e-b0cb-fde899e8e789','7926db74-3b17-4521-a553-3590e5488988','c0030001-0000-0000-0000-000000000004',N'Activa','2026-01-06T08:00:00.000'),
('d96ab0c9-bf58-45d2-b496-fdec5db511f1','c3d13ca1-8931-4cfe-997a-5f908cc507a6','5bcadc37-9022-4108-b601-57347154ad27',N'Activa','2026-12-23T14:31:55.067'),
('fb1edf94-13ee-4eb8-9cb1-fe0153b7e330','61abf283-884b-43de-b64c-6c3d8577828a','c0060001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('5caeada1-80e3-4d30-bec0-fe15689edea6','3c35ac6e-af41-4273-a7c5-1a4a9ede2340','5bcadc37-9022-4108-b601-57347154ad27',N'Activa','2026-12-23T14:31:55.067'),
('afcfc3f2-c35b-452a-a446-fe2a27fbb60c','8f5ca336-4c88-418f-8622-098b34a1c353','6565fc71-03ed-4bbc-b741-0d483368e6d1',N'Activa','2026-12-23T14:31:55.067'),
('7b1c9147-6f9c-4c64-88a3-fe3d620ce575','b2e7a95f-2f08-4e81-ab75-8eb1577676ae','c0070001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('2baa1842-a4d2-495d-9280-fe4e4f85dd27','91ffb70e-9cad-435c-9878-5a1c35bf239b','c0070001-0000-0000-0000-000000000002',N'Activa','2026-01-06T08:00:00.000'),
('36b43c28-4930-482a-bc0b-fe64dc60f3e8','f9e5c16b-bf0c-4381-a7a9-f6ed61cb031f','6565fc71-03ed-4bbc-b741-0d483368e6d1',N'Activa','2026-12-23T14:31:55.067'),
('7a0de82b-4a94-4d7b-b72b-fe703a9f72e8','9ba9a5fb-c3b8-b2f1-1e78-ce7857bec81c','b0020001-0000-0000-0000-000000000011',N'Activa','2026-12-23T14:31:55.067'),
('db74493d-622e-41ca-b087-fe762e2aaa6d','c3d13ca1-8931-4cfe-997a-5f908cc507a6','82df2b81-ce19-4760-b205-cf8abc114efe',N'Activa','2026-12-23T14:31:55.067'),
('ba25b04a-b431-4ae3-b382-fe7e7a54bae5','1d2311a0-4aa2-4329-8620-a6a523c95031','dbe34262-771a-4807-a417-0657eb66fd6b',N'Activa','2026-12-23T14:31:55.067'),
('a08d9eb1-b470-427d-ab07-fe97aa1f5663','90680a89-6c06-4459-b22d-c241a15c292d','5e2a88c7-d4a1-495f-a3d2-482223350b2e',N'Activa','2026-12-23T14:31:55.067'),
('e5c91077-e787-485c-a449-feb25148b834','74b39207-e54a-4645-a7db-f2f05b43155f','90bf7d17-4abe-4250-8aae-6a4cfbe04288',N'Activa','2026-12-23T14:31:55.067'),
('ba3be0df-c110-4b54-83b0-feb369caa8b0','1240f2ec-b0a2-43d8-ac7c-132b0d98ec54','c0050001-0000-0000-0000-000000000009',N'Activa','2026-01-06T08:00:00.000'),
('234a0475-97c4-4de5-9987-feb946eb9630','676d15ee-52e5-fa34-1e4c-22defa78de46','b0020001-0000-0000-0000-000000000012',N'Activa','2026-12-23T14:31:55.067'),
('f03bd00e-d3a9-49b0-91b9-fefda3e3d89a','4da49369-fc25-4462-9160-585cf0fdf471','c0070001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('2eb27347-6cde-4cc1-bd97-ff1203460773','1fd06cf4-1dfa-430c-b8bf-2201519277cb','c0050001-0000-0000-0000-000000000003',N'Activa','2026-01-06T08:00:00.000'),
('375af777-4348-42d6-95a9-ff2047b57cd2','3720420e-ed5f-4ae1-bcf8-6408da6039dd','7f6301dc-8ef2-4b05-8f6e-e566ce26f1f9',N'Activa','2026-12-23T14:31:55.067'),
('24f0426a-d480-4f79-95f0-ff43e6148a13','581b7b13-adfe-4482-ad61-2f6be6583548','c0030001-0000-0000-0000-000000000007',N'Activa','2026-01-06T08:00:00.000'),
('6d99b529-bef2-48a7-86d3-ff4893ecf576','c940757a-80f7-4bf1-ad01-3f3e292c176e','c0070001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('6418c83d-a92f-4b94-97e1-ff4d33387fbf','91ffb70e-9cad-435c-9878-5a1c35bf239b','ca72516a-3035-4272-8452-5c0704712b0d',N'Activa','2026-12-23T14:31:55.067'),
('ef9e8a4f-03b2-437f-adfc-ff5dcfb9f265','8fd3eae2-1875-416f-9747-06bb7b8d87b0','d7919b78-5505-446d-b710-7418b3c71122',N'Activa','2026-12-23T14:31:55.067'),
('4b03c515-a186-4782-bc31-ff60d872d0fe','d897f1b8-a9ef-487a-8a3a-0f5316e203a9','c0030001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('392a76dd-8138-4789-a60a-ff6ec8b4aaf4','5626d32c-dfce-429f-b922-176d0f7ed253','24dfceb4-516d-4929-b263-0c1b62a9275b',N'Activa','2026-12-23T14:31:55.067'),
('e7dd1376-f927-41c0-93e5-ff6fe5f47911','d46995f6-fcea-4b23-a251-9f6c7e2a6fcf','c0020001-0000-0000-0000-000000000008',N'Activa','2026-01-06T08:00:00.000'),
('5d2f890c-dca4-47f9-95a1-ff73571b2da4','4a574336-3d5b-a24d-97e4-482a0a66bb7d','cddd8381-1d33-4f29-a9cc-cea3b0891478',N'Activa','2026-12-23T14:31:55.067'),
('027b7ae5-31db-4e69-b208-ff7605d136df','cc030b92-9c8b-4e29-93fc-bc495b06447e','5d82dee9-7dcc-4376-a433-c7754bba9df8',N'Activa','2026-12-23T14:31:55.067'),
('fe46e602-7b26-4e02-aa37-ff911b71bf9b','b2e7a95f-2f08-4e81-ab75-8eb1577676ae','24dfceb4-516d-4929-b263-0c1b62a9275b',N'Activa','2026-12-23T14:31:55.067'),
('5285594d-7815-4e81-8865-ffc6121c298f','e2159c4f-f102-46ab-8b86-7b2be751fe22','c0020001-0000-0000-0000-000000000005',N'Activa','2026-01-06T08:00:00.000'),
('b3d3567f-28c3-4dca-920b-ffc7418e1f4f','a43e08e6-42e1-457c-989d-eb3ade465e1e','c0050001-0000-0000-0000-000000000001',N'Activa','2026-01-06T08:00:00.000'),
('56402f12-ae74-49e1-aa5c-ffdd3aa4eee6','490debb7-7ec5-d909-7c50-93ec9be61319','e5a0a915-443c-423a-8a54-2d0c16efaacc',N'Activa','2026-12-23T14:31:55.067')
;
INSERT INTO [asi].[Asistencias] ([Id],[SesionId],[MatriculaId],[Estado],[RegistradaPorUsuarioId],[FechaRegistroUtc]) VALUES
('9f58e7b0-dadb-4b37-a188-0df1a00576ea','a474550e-6661-4687-8692-15159b0bd4ac','eab740f4-f4c5-48fa-9070-98561983f80a',N'Presente','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.220'),
('2856498a-463f-4d5e-bea3-113785de7085','45979e46-e454-4156-b3de-2e9222e685d6','85c74b2e-7488-40ab-987b-9320db74ca04',N'Presente','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.150'),
('56af380e-c876-43dc-a5ed-11ca29fa9f95','45979e46-e454-4156-b3de-2e9222e685d6','88430f20-4055-46d8-8eb9-35bdf3cde785',N'Presente','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.144'),
('539337ae-44e6-47e2-85f5-19a4182ddaa1','a474550e-6661-4687-8692-15159b0bd4ac','58e38c35-9703-459b-99c8-df2aa0c475ee',N'Presente','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.230'),
('a500955e-cad3-420f-afdd-1c5cbd836502','af16df10-632d-46a9-9dfa-08427120f57a','dfd985ef-8f16-4c66-a6b9-454ea7288a11',N'Presente','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.180'),
('107f5d6d-be20-45ee-850b-20adc90eccce','45979e46-e454-4156-b3de-2e9222e685d6','c287bbdf-f51b-4f5d-95ad-2d0ed9fcd4ed',N'Presente','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.139'),
('dd0f7ac2-438b-4725-93d7-2290ddfde66b','69e65149-0a82-474d-ab04-ccfb3a846edf','f4c0b057-91e2-4dec-874b-66ff0e01e44c',N'Presente','dc787fc8-7b48-458c-a971-f559b9990edb','2026-10-29T17:41:34.716'),
('4eef873d-cdd2-441f-aaef-2337b9c47de1','dd62341f-3aec-45e9-9b6f-f9af6cea8d31','b99cdf89-404b-4b78-a207-711f7cb7c490',N'Presente','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.200'),
('1e3a40dd-1b6a-4d77-ab80-2438d72724f8','a474550e-6661-4687-8692-15159b0bd4ac','0a1165a4-679f-4312-9442-f714b9b188cf',N'Tardanza','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.232'),
('ed4122ef-ce5b-4c76-811f-258476c2b17e','af16df10-632d-46a9-9dfa-08427120f57a','6088af53-81ed-438f-bfff-7046ac7a12af',N'Presente','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.181'),
('5d6b4f87-7089-49bc-b46d-25b61a437c1f','a474550e-6661-4687-8692-15159b0bd4ac','096ce551-2cbc-4b79-a0d8-127e555f4757',N'Presente','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.215'),
('70adc767-e44b-4b34-828f-277885c27c80','45979e46-e454-4156-b3de-2e9222e685d6','606d70e2-f657-4e76-8e67-3a106bd9214b',N'Presente','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.146'),
('f367ff16-58f5-4335-853f-311ca9ab71d9','dd62341f-3aec-45e9-9b6f-f9af6cea8d31','606d70e2-f657-4e76-8e67-3a106bd9214b',N'Presente','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.198'),
('519a7b93-37e2-4b72-8806-31c674113a3a','dd62341f-3aec-45e9-9b6f-f9af6cea8d31','a45d4307-9f02-49ef-bd5d-8277f5eb5397',N'Presente','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.200'),
('ba299e1c-27b5-4b54-bc73-352d982f3761','af16df10-632d-46a9-9dfa-08427120f57a','80219de0-2f16-47b6-82f2-9f47f6cb82df',N'Presente','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.184'),
('aa501837-bdfe-4011-8398-3c06eced37a0','a474550e-6661-4687-8692-15159b0bd4ac','88430f20-4055-46d8-8eb9-35bdf3cde785',N'Presente','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.216'),
('90015b67-d5e9-4973-a721-3c5201e3e144','dd62341f-3aec-45e9-9b6f-f9af6cea8d31','bcc0ec74-8699-407d-ac6f-c7832d094a2e',N'Presente','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.200'),
('ad290942-b95e-492f-8645-3cf7ef128809','45979e46-e454-4156-b3de-2e9222e685d6','6088af53-81ed-438f-bfff-7046ac7a12af',N'Presente','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.150'),
('a90b54b1-e607-4f2a-82ce-4326477f7790','af16df10-632d-46a9-9dfa-08427120f57a','606d70e2-f657-4e76-8e67-3a106bd9214b',N'Presente','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.179'),
('3473b8df-a434-476f-b9b0-43b4631225aa','af16df10-632d-46a9-9dfa-08427120f57a','88430f20-4055-46d8-8eb9-35bdf3cde785',N'Presente','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.170'),
('0938fe74-81a0-4503-b66f-458509b0927f','a474550e-6661-4687-8692-15159b0bd4ac','8b996e7d-003d-48f6-b26c-9ce4d6892965',N'Presente','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.220'),
('4535a00c-17dd-45a6-83a5-497ec4b84787','45979e46-e454-4156-b3de-2e9222e685d6','968af212-f976-4007-96ef-f41e95604acf',N'Falta','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.150'),
('789baff2-47f9-4594-82aa-498a26f88fc9','45979e46-e454-4156-b3de-2e9222e685d6','096ce551-2cbc-4b79-a0d8-127e555f4757',N'Presente','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.139'),
('1698c9dd-b156-4108-9ceb-4f1cef6a59d5','af16df10-632d-46a9-9dfa-08427120f57a','8a37dc68-d24d-432d-8440-05357092a219',N'Presente','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.170'),
('fbd1a055-a311-49c9-98b1-50b75c168b16','45979e46-e454-4156-b3de-2e9222e685d6','0a1165a4-679f-4312-9442-f714b9b188cf',N'Tardanza','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.159'),
('4013aa12-c46a-4f22-b01c-536f7d3925f8','45979e46-e454-4156-b3de-2e9222e685d6','bcc0ec74-8699-407d-ac6f-c7832d094a2e',N'Presente','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.150'),
('a33dc97c-e25c-47ef-b261-5a5a0f3b1329','dd62341f-3aec-45e9-9b6f-f9af6cea8d31','88430f20-4055-46d8-8eb9-35bdf3cde785',N'Presente','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.198'),
('28e2b9e1-fc62-4ee5-ad23-5aa50a89161f','af16df10-632d-46a9-9dfa-08427120f57a','8b996e7d-003d-48f6-b26c-9ce4d6892965',N'Presente','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.184'),
('16357f5b-d98c-4e7d-9a82-5c4aab43b428','a474550e-6661-4687-8692-15159b0bd4ac','606d70e2-f657-4e76-8e67-3a106bd9214b',N'Presente','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.216'),
('2ecdfe60-2ceb-45e2-9bb2-5ff88933b679','a474550e-6661-4687-8692-15159b0bd4ac','59ad066c-8147-44d6-a810-03b62da07359',N'Presente','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.214'),
('03dd934a-6ced-4778-b062-617bb9926549','af16df10-632d-46a9-9dfa-08427120f57a','1aa8e6a0-7dd4-46aa-a065-5e3c5eb699da',N'Presente','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.181'),
('5a06f444-0c4e-41dc-811c-61d214e90dab','af16df10-632d-46a9-9dfa-08427120f57a','bcc0ec74-8699-407d-ac6f-c7832d094a2e',N'Presente','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.184'),
('10e8a80a-04f1-4139-a91f-6272ebc1d685','dd62341f-3aec-45e9-9b6f-f9af6cea8d31','c287bbdf-f51b-4f5d-95ad-2d0ed9fcd4ed',N'Presente','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.194'),
('f54cbe46-02c6-4a05-a404-62e84591cb14','af16df10-632d-46a9-9dfa-08427120f57a','eab740f4-f4c5-48fa-9070-98561983f80a',N'Presente','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.184'),
('3ce0932b-72bf-4921-9f33-6477eca6f00c','45979e46-e454-4156-b3de-2e9222e685d6','a45d4307-9f02-49ef-bd5d-8277f5eb5397',N'Presente','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.150'),
('f8987fcd-8acb-4c2f-a184-67d29fd3f072','dd62341f-3aec-45e9-9b6f-f9af6cea8d31','59ad066c-8147-44d6-a810-03b62da07359',N'Presente','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.189'),
('1eee4cef-8b8e-43c8-bc19-68627dc99d9e','dd62341f-3aec-45e9-9b6f-f9af6cea8d31','80219de0-2f16-47b6-82f2-9f47f6cb82df',N'Presente','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.200'),
('eeb2ea38-21ab-428e-b146-6a6cf77dfa8d','a474550e-6661-4687-8692-15159b0bd4ac','968af212-f976-4007-96ef-f41e95604acf',N'Falta','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.231'),
('0cf00fd1-2da6-4037-8f5e-6ab159db6754','45979e46-e454-4156-b3de-2e9222e685d6','eab740f4-f4c5-48fa-9070-98561983f80a',N'Presente','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.150'),
('f71c601a-025d-4e5f-8021-6ac8c9c3fbe9','45979e46-e454-4156-b3de-2e9222e685d6','190153d6-5e42-47be-9592-35eac1977b39',N'Presente','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.145'),
('a46728ea-142a-40dd-8cea-6b5aa80c303d','dd62341f-3aec-45e9-9b6f-f9af6cea8d31','0a1165a4-679f-4312-9442-f714b9b188cf',N'Tardanza','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.200'),
('f30f85d6-d9c1-4791-a3b8-6eeda424c635','45979e46-e454-4156-b3de-2e9222e685d6','dfd985ef-8f16-4c66-a6b9-454ea7288a11',N'Presente','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.146'),
('8f42ba40-bf0f-45f7-b304-74e5cca086ef','af16df10-632d-46a9-9dfa-08427120f57a','0a1165a4-679f-4312-9442-f714b9b188cf',N'Tardanza','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.189'),
('ff388dd7-537d-4e8e-8361-75b611c6184f','dd62341f-3aec-45e9-9b6f-f9af6cea8d31','1aa8e6a0-7dd4-46aa-a065-5e3c5eb699da',N'Presente','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.200'),
('9161cc9b-0b87-408f-b99f-7f76c8b7f944','a474550e-6661-4687-8692-15159b0bd4ac','8a37dc68-d24d-432d-8440-05357092a219',N'Presente','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.214'),
('ead0e6cc-8876-43bd-a49b-803e42352d36','a474550e-6661-4687-8692-15159b0bd4ac','b99cdf89-404b-4b78-a207-711f7cb7c490',N'Presente','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.220'),
('5cf0388e-543f-4c5d-8f5c-847ec86a7f7c','45979e46-e454-4156-b3de-2e9222e685d6','b99cdf89-404b-4b78-a207-711f7cb7c490',N'Presente','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.150'),
('1bf1484c-b140-4a85-90b3-926e220940a0','af16df10-632d-46a9-9dfa-08427120f57a','f44d6f25-b034-438f-a832-31e4d3d999f2',N'Presente','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.170'),
('e26f5a7a-bd42-4d98-b8f0-940c5f545277','af16df10-632d-46a9-9dfa-08427120f57a','85c74b2e-7488-40ab-987b-9320db74ca04',N'Presente','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.184'),
('5d6e3145-7ade-45bb-8f2c-94469b8d4281','a474550e-6661-4687-8692-15159b0bd4ac','190153d6-5e42-47be-9592-35eac1977b39',N'Presente','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.216'),
('63af6f42-4fe2-4645-ad95-94adb0bd2a66','af16df10-632d-46a9-9dfa-08427120f57a','59ad066c-8147-44d6-a810-03b62da07359',N'Presente','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.170'),
('bf6427ca-de42-461e-a781-954315cc6901','45979e46-e454-4156-b3de-2e9222e685d6','94844d39-96f1-46d4-8cf9-776c7afcbd5f',N'Presente','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.150'),
('abe0b856-77ed-4b28-a960-9614a46d1df8','af16df10-632d-46a9-9dfa-08427120f57a','58e38c35-9703-459b-99c8-df2aa0c475ee',N'Presente','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.184'),
('e194ce62-d14c-4c8f-b227-967df3c31d41','45979e46-e454-4156-b3de-2e9222e685d6','58e38c35-9703-459b-99c8-df2aa0c475ee',N'Presente','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.150'),
('1bbf3ffa-760b-411a-855b-9aa5b579c102','45979e46-e454-4156-b3de-2e9222e685d6','8a37dc68-d24d-432d-8440-05357092a219',N'Presente','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.134'),
('0ec2ff16-0bba-4695-a0df-9e48bc9a0b0a','a474550e-6661-4687-8692-15159b0bd4ac','a45d4307-9f02-49ef-bd5d-8277f5eb5397',N'Presente','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.220'),
('e9a5fea3-a29f-4959-a662-9f1e30ad97a3','af16df10-632d-46a9-9dfa-08427120f57a','968af212-f976-4007-96ef-f41e95604acf',N'Falta','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.184'),
('367dd070-a374-404b-9643-a05777677248','a474550e-6661-4687-8692-15159b0bd4ac','c287bbdf-f51b-4f5d-95ad-2d0ed9fcd4ed',N'Presente','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.216'),
('7ce4a09b-44a4-4aba-9562-a3946f220b9b','af16df10-632d-46a9-9dfa-08427120f57a','94844d39-96f1-46d4-8cf9-776c7afcbd5f',N'Presente','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.183'),
('bbce1414-a803-4285-9f7e-a6d00a324a13','45979e46-e454-4156-b3de-2e9222e685d6','80219de0-2f16-47b6-82f2-9f47f6cb82df',N'Presente','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.150'),
('b371bb10-a0a4-4266-9334-aba9cad34e28','a474550e-6661-4687-8692-15159b0bd4ac','f44d6f25-b034-438f-a832-31e4d3d999f2',N'Presente','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.216'),
('f4584197-15d0-4024-b3b0-b1fd2a7d085c','dd62341f-3aec-45e9-9b6f-f9af6cea8d31','190153d6-5e42-47be-9592-35eac1977b39',N'Presente','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.198'),
('d6e07b55-3285-4bcf-8eb7-b55379148441','dd62341f-3aec-45e9-9b6f-f9af6cea8d31','6088af53-81ed-438f-bfff-7046ac7a12af',N'Presente','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.200'),
('17ecfb32-c92a-46b9-87b6-b60e47a650f6','dd62341f-3aec-45e9-9b6f-f9af6cea8d31','f44d6f25-b034-438f-a832-31e4d3d999f2',N'Presente','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.194'),
('696d2471-2e96-4a82-b27c-bbc445439ed6','a474550e-6661-4687-8692-15159b0bd4ac','85c74b2e-7488-40ab-987b-9320db74ca04',N'Presente','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.220'),
('8c10e5c9-aa0b-4049-92a6-bc7e653bf508','dd62341f-3aec-45e9-9b6f-f9af6cea8d31','eab740f4-f4c5-48fa-9070-98561983f80a',N'Presente','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.200'),
('a255a77a-d4e8-4d80-bc32-bcb6877c633f','af16df10-632d-46a9-9dfa-08427120f57a','c287bbdf-f51b-4f5d-95ad-2d0ed9fcd4ed',N'Presente','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.170'),
('1424dac3-9ef4-472b-96b8-bd6ff10fadc6','a474550e-6661-4687-8692-15159b0bd4ac','dfd985ef-8f16-4c66-a6b9-454ea7288a11',N'Presente','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.216'),
('9aa43d48-2699-4721-baf7-bfe7056c6750','45979e46-e454-4156-b3de-2e9222e685d6','1aa8e6a0-7dd4-46aa-a065-5e3c5eb699da',N'Presente','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.146'),
('12b8a814-8e6b-4793-b4a0-c852258ec2ae','a474550e-6661-4687-8692-15159b0bd4ac','1aa8e6a0-7dd4-46aa-a065-5e3c5eb699da',N'Presente','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.220'),
('ea31e47a-4310-4d71-98b8-c8f27a74f6b3','dd62341f-3aec-45e9-9b6f-f9af6cea8d31','dfd985ef-8f16-4c66-a6b9-454ea7288a11',N'Presente','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.200'),
('dd7062a7-da6d-40ce-b37f-c9f72ce5c1cf','a474550e-6661-4687-8692-15159b0bd4ac','94844d39-96f1-46d4-8cf9-776c7afcbd5f',N'Presente','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.220'),
('3360d0e9-7409-403b-b4d8-d136e0fe36a1','45979e46-e454-4156-b3de-2e9222e685d6','59ad066c-8147-44d6-a810-03b62da07359',N'Presente','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.119'),
('329ad593-2711-4b16-bb89-d1fc9ddb14f9','dd62341f-3aec-45e9-9b6f-f9af6cea8d31','968af212-f976-4007-96ef-f41e95604acf',N'Falta','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.200'),
('fe343c8d-f4e7-4421-bac1-d2fe4c9a722f','af16df10-632d-46a9-9dfa-08427120f57a','a45d4307-9f02-49ef-bd5d-8277f5eb5397',N'Presente','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.183'),
('19677023-609d-4714-89ce-db7cf8e2e236','dd62341f-3aec-45e9-9b6f-f9af6cea8d31','85c74b2e-7488-40ab-987b-9320db74ca04',N'Presente','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.200'),
('10f4c3b8-a6a7-416a-a5e4-dca1d3b32302','dd62341f-3aec-45e9-9b6f-f9af6cea8d31','94844d39-96f1-46d4-8cf9-776c7afcbd5f',N'Presente','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.200'),
('841f4460-6d9d-4572-b39b-dedc68f01704','dd62341f-3aec-45e9-9b6f-f9af6cea8d31','8b996e7d-003d-48f6-b26c-9ce4d6892965',N'Presente','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.200'),
('b3efc59a-1ca9-4250-bc42-df6df016df3d','dd62341f-3aec-45e9-9b6f-f9af6cea8d31','096ce551-2cbc-4b79-a0d8-127e555f4757',N'Presente','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.194'),
('ad0b1a82-287c-4639-894b-e01857480a72','45979e46-e454-4156-b3de-2e9222e685d6','8b996e7d-003d-48f6-b26c-9ce4d6892965',N'Presente','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.150'),
('1c7d9a9b-525b-4a43-8c6d-e066d5b7bc4d','a474550e-6661-4687-8692-15159b0bd4ac','80219de0-2f16-47b6-82f2-9f47f6cb82df',N'Presente','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.220'),
('25228bb8-b9db-4eff-90be-e3c23b618fe2','af16df10-632d-46a9-9dfa-08427120f57a','096ce551-2cbc-4b79-a0d8-127e555f4757',N'Presente','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.170'),
('ae08bd74-e461-4caf-b658-e8d4f4044551','45979e46-e454-4156-b3de-2e9222e685d6','f44d6f25-b034-438f-a832-31e4d3d999f2',N'Presente','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.139'),
('d4c50b96-faaf-405d-a53a-ee2171363585','dd62341f-3aec-45e9-9b6f-f9af6cea8d31','58e38c35-9703-459b-99c8-df2aa0c475ee',N'Presente','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.200'),
('852a3174-e1b0-4cf4-87f8-f05d9590f622','af16df10-632d-46a9-9dfa-08427120f57a','b99cdf89-404b-4b78-a207-711f7cb7c490',N'Presente','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.182'),
('6114905f-94ad-432d-9c5c-f65f73e87d77','af16df10-632d-46a9-9dfa-08427120f57a','190153d6-5e42-47be-9592-35eac1977b39',N'Presente','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.177'),
('c6ecad9d-7c1f-494e-bb37-f8e427e1c0b7','a474550e-6661-4687-8692-15159b0bd4ac','6088af53-81ed-438f-bfff-7046ac7a12af',N'Presente','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.220'),
('677f3354-fff5-4dbf-98fd-f9261d783fdf','a474550e-6661-4687-8692-15159b0bd4ac','bcc0ec74-8699-407d-ac6f-c7832d094a2e',N'Presente','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.227'),
('af15702c-2020-40ce-b040-fee049e82fcc','dd62341f-3aec-45e9-9b6f-f9af6cea8d31','8a37dc68-d24d-432d-8440-05357092a219',N'Presente','14d76a4e-20e9-8ff9-e6cb-0e27731325be','2026-12-23T04:24:21.194')
;
INSERT INTO [evl].[IndicadoresLogro] ([Id],[RegistroAuxiliarId],[Orden],[Nombre],[Descripcion],[Ponderacion]) VALUES
('46fa952e-73a4-4fa6-9f98-0389a7b16e3a','0f0eddac-011f-4152-a9b8-bcca91093287',1,N'Indicador general',NULL,100.00)
;
INSERT INTO [evl].[Evaluaciones] ([Id],[IndicadorLogroId],[Orden],[Nombre],[PesoInterno],[EsObligatoria],[FechaPrevista]) VALUES
('31d6c544-71b1-4a7f-973b-fa6ca3599187','46fa952e-73a4-4fa6-9f98-0389a7b16e3a',1,N'Evaluación final',100.00,1,NULL)
;
INSERT INTO [evl].[Notas] ([Id],[MatriculaId],[EvaluacionId],[Valor],[RegistradaPorUsuarioId],[FechaRegistroUtc],[FechaModificacionUtc],[EstaPublicada],[PublicadaUtc]) VALUES
('45c44852-40b4-4014-93e8-0687eb7fb5b7','f4c0b057-91e2-4dec-874b-66ff0e01e44c','31d6c544-71b1-4a7f-973b-fa6ca3599187',16.00,'dc787fc8-7b48-458c-a971-f559b9990edb','2026-10-29T17:41:34.666',NULL,0,NULL)
;
SET IDENTITY_INSERT [evl].[HistorialNotas] ON;
INSERT INTO [evl].[HistorialNotas] ([Id],[NotaId],[Tipo],[ValorAnterior],[ValorNuevo],[Motivo],[SolicitudRectificacionId],[UsuarioId],[FechaUtc]) VALUES
(1,'45c44852-40b4-4014-93e8-0687eb7fb5b7',N'Registro',NULL,16.00,NULL,NULL,'dc787fc8-7b48-458c-a971-f559b9990edb','2026-10-29T17:41:34.707')
;
SET IDENTITY_INSERT [evl].[HistorialNotas] OFF;
INSERT INTO [seg].[Sesiones] ([Id],[UsuarioId],[TokenHash],[CreadaUtc],[ExpiraUtc],[RevocadaUtc],[ReemplazadaPorId],[DireccionIp],[NombreEquipo]) VALUES
('eddc351b-319b-4d56-9d18-17f42441afc5','9ec15782-a449-4356-aa76-b75cd6e5807b',0xA590B541B187FC3D753C48E0FB111EEDAC627DE6B494EEA65D0D15202F6D1352,'2026-12-23T17:33:11.397','2026-12-23T17:48:11.396','2026-12-23T17:41:21.471',NULL,NULL,N'AS75896529'),
('27d85554-0627-48a0-97e2-37feba8d94c9','9ec15782-a449-4356-aa76-b75cd6e5807b',0x937880FA99AF93DC33B9BD34B2F279AD5A10DFAF9E6CE8F4D9D2DEECB25E82E5,'2026-12-23T12:00:36.651','2026-12-23T12:15:36.651','2026-12-23T12:18:17.635',NULL,NULL,N'AS75896529'),
('d9b7dc45-00d2-4fbc-a0a6-43d085860faa','9ec15782-a449-4356-aa76-b75cd6e5807b',0xC8D50E144781015E410041808D11259916265080DBA10ED7D1D636ED39843E54,'2026-12-23T03:14:23.780','2026-12-23T03:29:23.780','2026-12-23T03:27:25.737',NULL,NULL,N'AS75896529'),
('61162446-6c13-440c-9c32-51fb2c2c45b0','9ec15782-a449-4356-aa76-b75cd6e5807b',0xF3A43BD61CECA44C404BC958E3FA30B1B6503BD571449FC1E12671854DB8CDD4,'2026-12-23T10:55:20.375','2026-12-23T11:10:20.373','2026-12-23T10:58:53.684',NULL,NULL,N'AS75896529'),
('e4a6c202-dd5c-40c0-8ee8-6f8a7e092b47','9ec15782-a449-4356-aa76-b75cd6e5807b',0x4A61C18BD6B0B6CDD8AD7B279ACAC0993F82DA76743F6658B10F45CA25FDC4A0,'2026-12-23T15:20:42.162','2026-12-23T15:35:42.162','2026-12-23T15:37:42.428',NULL,NULL,N'AS75896529'),
('5bbdebd8-7a57-4c7f-9437-a2ee9e75658d','9ec15782-a449-4356-aa76-b75cd6e5807b',0xF772326905527B445F32A7D1E2ACFA209A369A00BA3FD7B6B9A549F3C9A3AAD0,'2026-12-23T03:11:19.025','2026-12-23T03:26:19.025','2026-12-23T03:12:22.251',NULL,NULL,N'AS75896529'),
('20651a1f-39ca-4f86-b67d-a3ab63ceea9a','9ec15782-a449-4356-aa76-b75cd6e5807b',0x8DAF38D61D2799DDA8308D8FE0BF6106DAE2581A8FDA0310BEB47DE82F69557A,'2026-12-23T14:57:14.991','2026-12-23T15:12:14.991','2026-12-23T15:19:51.183',NULL,NULL,N'AS75896529'),
('3dd43308-1881-403b-9cfa-a3b3684b213b','9ec15782-a449-4356-aa76-b75cd6e5807b',0x23980E449A1F0A1608E32C6FF2A39262BBAC9147F760D98A3FA5092283F585A1,'2026-12-23T04:17:18.161','2026-12-23T04:32:18.160','2026-12-23T04:21:48.732',NULL,NULL,N'AS75896529'),
('81deca1f-6091-40ab-8754-a7f735382e73','9ec15782-a449-4356-aa76-b75cd6e5807b',0xB8C71CA700A5F71E6CFFBADF8E80E0B448DFA0369212631A49181B18BFCE28C8,'2026-12-23T15:47:54.423','2026-12-23T16:02:54.423','2026-12-23T16:21:58.390',NULL,NULL,N'AS75896529'),
('d5bafd23-8fd4-49a9-8c8d-aa034a6b0c74','9ec15782-a449-4356-aa76-b75cd6e5807b',0xF44ACAA675E9243EDCA5808453E9C2DC6ACFCC3A145482328379A284B092B4CA,'2026-12-23T16:23:40.226','2026-12-23T16:38:40.226','2026-12-23T16:26:34.571',NULL,NULL,N'AS75896529'),
('a6edca49-b7a6-4af6-b7b6-ba5fe761faf8','9ec15782-a449-4356-aa76-b75cd6e5807b',0x860098BEB1D1F32CB26C1B3D7342ADBDC4921506DC660A503B9FA7B063221635,'2026-12-23T03:34:23.724','2026-12-23T03:49:23.724','2026-12-23T04:06:00.340',NULL,NULL,N'AS75896529'),
('8f8d54ac-8269-489e-b6bf-e22e6c7f9b8c','9ec15782-a449-4356-aa76-b75cd6e5807b',0x26AF024F1CF40C938C7C69FD2DE1AAD136D98B072F1724B9D169AAD811AB65B6,'2026-12-23T11:02:28.856','2026-12-23T11:17:28.856','2026-12-23T11:59:52.268',NULL,NULL,N'AS75896529')
;
GO
ALTER TABLE [sis].[VerificacionesRestauracion] WITH CHECK ADD CONSTRAINT [FK_Verif_Respaldos] FOREIGN KEY ([RespaldoId]) REFERENCES [sis].[RegistroRespaldos] ([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [aca].[AsignacionesDocentes] WITH CHECK ADD CONSTRAINT [FK_Asig_AsignadaPor] FOREIGN KEY ([AsignadaPorUsuarioId]) REFERENCES [seg].[Usuarios] ([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [aca].[AsignacionesDocentes] WITH CHECK ADD CONSTRAINT [FK_Asig_Docentes] FOREIGN KEY ([DocenteId]) REFERENCES [aca].[Docentes] ([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [aca].[AsignacionesDocentes] WITH CHECK ADD CONSTRAINT [FK_Asig_Secciones] FOREIGN KEY ([SeccionId]) REFERENCES [aca].[Secciones] ([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [aca].[Docentes] WITH CHECK ADD CONSTRAINT [FK_Docentes_Personas] FOREIGN KEY ([PersonaId]) REFERENCES [seg].[Personas] ([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [aca].[Estudiantes] WITH CHECK ADD CONSTRAINT [FK_Estudiantes_Personas] FOREIGN KEY ([PersonaId]) REFERENCES [seg].[Personas] ([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [aca].[Estudiantes] WITH CHECK ADD CONSTRAINT [FK_Estudiantes_Programas] FOREIGN KEY ([ProgramaId]) REFERENCES [aca].[Programas] ([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [aca].[Matriculas] WITH CHECK ADD CONSTRAINT [FK_Matriculas_Estudiantes] FOREIGN KEY ([EstudianteId]) REFERENCES [aca].[Estudiantes] ([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [aca].[Matriculas] WITH CHECK ADD CONSTRAINT [FK_Matriculas_Secciones] FOREIGN KEY ([SeccionId]) REFERENCES [aca].[Secciones] ([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [aca].[ModulosFormativos] WITH CHECK ADD CONSTRAINT [FK_Modulos_Programas] FOREIGN KEY ([ProgramaId]) REFERENCES [aca].[Programas] ([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [aca].[MovimientosMatricula] WITH CHECK ADD CONSTRAINT [FK_MovMat_Matriculas] FOREIGN KEY ([MatriculaId]) REFERENCES [aca].[Matriculas] ([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [aca].[MovimientosMatricula] WITH CHECK ADD CONSTRAINT [FK_MovMat_Usuarios] FOREIGN KEY ([RegistradoPorUsuarioId]) REFERENCES [seg].[Usuarios] ([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [aca].[Secciones] WITH CHECK ADD CONSTRAINT [FK_Secciones_Periodos] FOREIGN KEY ([PeriodoId]) REFERENCES [aca].[Periodos] ([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [aca].[Secciones] WITH CHECK ADD CONSTRAINT [FK_Secciones_UD] FOREIGN KEY ([UnidadDidacticaId]) REFERENCES [aca].[UnidadesDidacticas] ([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [aca].[UnidadesDidacticas] WITH CHECK ADD CONSTRAINT [FK_UD_Modulos] FOREIGN KEY ([ModuloFormativoId]) REFERENCES [aca].[ModulosFormativos] ([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [asi].[Asistencias] WITH CHECK ADD CONSTRAINT [FK_Asistencias_Matriculas] FOREIGN KEY ([MatriculaId]) REFERENCES [aca].[Matriculas] ([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [asi].[Asistencias] WITH CHECK ADD CONSTRAINT [FK_Asistencias_RegistradaPor] FOREIGN KEY ([RegistradaPorUsuarioId]) REFERENCES [seg].[Usuarios] ([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [asi].[Asistencias] WITH CHECK ADD CONSTRAINT [FK_Asistencias_Sesiones] FOREIGN KEY ([SesionId]) REFERENCES [asi].[SesionesAsistencia] ([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [asi].[JustificacionesInasistencia] WITH CHECK ADD CONSTRAINT [FK_Justif_Adjuntos] FOREIGN KEY ([AdjuntoId]) REFERENCES [doc].[Adjuntos] ([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [asi].[JustificacionesInasistencia] WITH CHECK ADD CONSTRAINT [FK_Justif_Asistencias] FOREIGN KEY ([AsistenciaId]) REFERENCES [asi].[Asistencias] ([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [asi].[JustificacionesInasistencia] WITH CHECK ADD CONSTRAINT [FK_Justif_Resolutor] FOREIGN KEY ([ResueltaPorUsuarioId]) REFERENCES [seg].[Usuarios] ([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [asi].[JustificacionesInasistencia] WITH CHECK ADD CONSTRAINT [FK_Justif_Solicitante] FOREIGN KEY ([SolicitadaPorUsuarioId]) REFERENCES [seg].[Usuarios] ([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [asi].[SesionesAsistencia] WITH CHECK ADD CONSTRAINT [FK_Sesiones_Secciones] FOREIGN KEY ([SeccionId]) REFERENCES [aca].[Secciones] ([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [doc].[Adjuntos] WITH CHECK ADD CONSTRAINT [FK_Adjuntos_Usuarios] FOREIGN KEY ([SubidoPorUsuarioId]) REFERENCES [seg].[Usuarios] ([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [doc].[EmisionesDocumento] WITH CHECK ADD CONSTRAINT [FK_Emisiones_Estudiantes] FOREIGN KEY ([EstudianteId]) REFERENCES [aca].[Estudiantes] ([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [doc].[EmisionesDocumento] WITH CHECK ADD CONSTRAINT [FK_Emisiones_Reemplaza] FOREIGN KEY ([ReemplazaAEmisionId]) REFERENCES [doc].[EmisionesDocumento] ([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [doc].[EmisionesDocumento] WITH CHECK ADD CONSTRAINT [FK_Emisiones_Secciones] FOREIGN KEY ([SeccionId]) REFERENCES [aca].[Secciones] ([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [doc].[EmisionesDocumento] WITH CHECK ADD CONSTRAINT [FK_Emisiones_Usuarios] FOREIGN KEY ([EmitidaPorUsuarioId]) REFERENCES [seg].[Usuarios] ([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [evl].[Evaluaciones] WITH CHECK ADD CONSTRAINT [FK_Eval_IL] FOREIGN KEY ([IndicadorLogroId]) REFERENCES [evl].[IndicadoresLogro] ([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [evl].[HistorialNotas] WITH CHECK ADD CONSTRAINT [FK_HistNotas_Notas] FOREIGN KEY ([NotaId]) REFERENCES [evl].[Notas] ([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [evl].[HistorialNotas] WITH CHECK ADD CONSTRAINT [FK_HistNotas_Solicitud] FOREIGN KEY ([SolicitudRectificacionId]) REFERENCES [evl].[SolicitudesRectificacion] ([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [evl].[HistorialNotas] WITH CHECK ADD CONSTRAINT [FK_HistNotas_Usuarios] FOREIGN KEY ([UsuarioId]) REFERENCES [seg].[Usuarios] ([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [evl].[IndicadoresLogro] WITH CHECK ADD CONSTRAINT [FK_IL_RegAux] FOREIGN KEY ([RegistroAuxiliarId]) REFERENCES [evl].[RegistrosAuxiliares] ([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [evl].[Notas] WITH CHECK ADD CONSTRAINT [FK_Notas_Evaluaciones] FOREIGN KEY ([EvaluacionId]) REFERENCES [evl].[Evaluaciones] ([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [evl].[Notas] WITH CHECK ADD CONSTRAINT [FK_Notas_Matriculas] FOREIGN KEY ([MatriculaId]) REFERENCES [aca].[Matriculas] ([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [evl].[Notas] WITH CHECK ADD CONSTRAINT [FK_Notas_RegistradaPor] FOREIGN KEY ([RegistradaPorUsuarioId]) REFERENCES [seg].[Usuarios] ([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [evl].[RegistrosAuxiliares] WITH CHECK ADD CONSTRAINT [FK_RegAux_CerradoPor] FOREIGN KEY ([CerradoPorUsuarioId]) REFERENCES [seg].[Usuarios] ([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [evl].[RegistrosAuxiliares] WITH CHECK ADD CONSTRAINT [FK_RegAux_ReabiertoPor] FOREIGN KEY ([ReabiertoPorUsuarioId]) REFERENCES [seg].[Usuarios] ([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [evl].[RegistrosAuxiliares] WITH CHECK ADD CONSTRAINT [FK_RegAux_Secciones] FOREIGN KEY ([SeccionId]) REFERENCES [aca].[Secciones] ([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [evl].[RegistrosAuxiliares] WITH CHECK ADD CONSTRAINT [FK_RegAux_SolicitaCierre] FOREIGN KEY ([CierreSolicitadoPorUsuarioId]) REFERENCES [seg].[Usuarios] ([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [evl].[ResultadosUnidad] WITH CHECK ADD CONSTRAINT [FK_Resultados_Matriculas] FOREIGN KEY ([MatriculaId]) REFERENCES [aca].[Matriculas] ([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [evl].[SolicitudesRectificacion] WITH CHECK ADD CONSTRAINT [FK_SolRect_Adjuntos] FOREIGN KEY ([AdjuntoId]) REFERENCES [doc].[Adjuntos] ([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [evl].[SolicitudesRectificacion] WITH CHECK ADD CONSTRAINT [FK_SolRect_Notas] FOREIGN KEY ([NotaId]) REFERENCES [evl].[Notas] ([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [evl].[SolicitudesRectificacion] WITH CHECK ADD CONSTRAINT [FK_SolRect_Revisor] FOREIGN KEY ([RevisadaPorUsuarioId]) REFERENCES [seg].[Usuarios] ([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [evl].[SolicitudesRectificacion] WITH CHECK ADD CONSTRAINT [FK_SolRect_Revisor2] FOREIGN KEY ([SegundoRevisorUsuarioId]) REFERENCES [seg].[Usuarios] ([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [evl].[SolicitudesRectificacion] WITH CHECK ADD CONSTRAINT [FK_SolRect_Solicitante] FOREIGN KEY ([SolicitadaPorUsuarioId]) REFERENCES [seg].[Usuarios] ([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [seg].[FotosPerfil] WITH CHECK ADD CONSTRAINT [FK_FotosPerfil_Personas] FOREIGN KEY ([PersonaId]) REFERENCES [seg].[Personas] ([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [seg].[FotosPerfil] WITH CHECK ADD CONSTRAINT [FK_FotosPerfil_RetiradaPor] FOREIGN KEY ([RetiradaPorUsuarioId]) REFERENCES [seg].[Usuarios] ([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [seg].[RolesPermisos] WITH CHECK ADD CONSTRAINT [FK_RolesPermisos_Permisos] FOREIGN KEY ([PermisoId]) REFERENCES [seg].[Permisos] ([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [seg].[RolesPermisos] WITH CHECK ADD CONSTRAINT [FK_RolesPermisos_Roles] FOREIGN KEY ([RolId]) REFERENCES [seg].[Roles] ([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [seg].[Sesiones] WITH CHECK ADD CONSTRAINT [FK_Sesiones_Reemplazo] FOREIGN KEY ([ReemplazadaPorId]) REFERENCES [seg].[Sesiones] ([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [seg].[Sesiones] WITH CHECK ADD CONSTRAINT [FK_Sesiones_Usuarios] FOREIGN KEY ([UsuarioId]) REFERENCES [seg].[Usuarios] ([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [seg].[SolicitudesCorreccionDatos] WITH CHECK ADD CONSTRAINT [FK_SolCorreccion_Personas] FOREIGN KEY ([PersonaId]) REFERENCES [seg].[Personas] ([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [seg].[SolicitudesCorreccionDatos] WITH CHECK ADD CONSTRAINT [FK_SolCorreccion_ResueltaPor] FOREIGN KEY ([ResueltaPorUsuarioId]) REFERENCES [seg].[Usuarios] ([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [seg].[TokensRecuperacion] WITH CHECK ADD CONSTRAINT [FK_TokensRecuperacion_Usuarios] FOREIGN KEY ([UsuarioId]) REFERENCES [seg].[Usuarios] ([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [seg].[Usuarios] WITH CHECK ADD CONSTRAINT [FK_Usuarios_Personas] FOREIGN KEY ([PersonaId]) REFERENCES [seg].[Personas] ([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [seg].[UsuariosRoles] WITH CHECK ADD CONSTRAINT [FK_UsuariosRoles_AsignadoPor] FOREIGN KEY ([AsignadoPorUsuarioId]) REFERENCES [seg].[Usuarios] ([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [seg].[UsuariosRoles] WITH CHECK ADD CONSTRAINT [FK_UsuariosRoles_Roles] FOREIGN KEY ([RolId]) REFERENCES [seg].[Roles] ([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [seg].[UsuariosRoles] WITH CHECK ADD CONSTRAINT [FK_UsuariosRoles_Usuarios] FOREIGN KEY ([UsuarioId]) REFERENCES [seg].[Usuarios] ([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [sis].[ColaCorreos] WITH CHECK ADD CONSTRAINT [FK_Cola_Notif] FOREIGN KEY ([NotificacionId]) REFERENCES [sis].[Notificaciones] ([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [sis].[Notificaciones] WITH CHECK ADD CONSTRAINT [FK_Notif_Usuarios] FOREIGN KEY ([UsuarioId]) REFERENCES [seg].[Usuarios] ([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [sis].[Politicas] WITH CHECK ADD CONSTRAINT [FK_Politicas_Usuarios] FOREIGN KEY ([ModificadaPorUsuarioId]) REFERENCES [seg].[Usuarios] ([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [sis].[PreferenciasNotificacion] WITH CHECK ADD CONSTRAINT [FK_PrefNotif_Usuarios] FOREIGN KEY ([UsuarioId]) REFERENCES [seg].[Usuarios] ([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [sis].[RegistroRespaldos] WITH CHECK ADD CONSTRAINT [FK_Resp_Usuarios] FOREIGN KEY ([EjecutadoPorUsuarioId]) REFERENCES [seg].[Usuarios] ([Id]) ON DELETE NO ACTION ON UPDATE NO ACTION;
GO
GO
CREATE TRIGGER [aca].[trg_Matriculas_ValidarPrograma]
ON [aca].[Matriculas]
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN aca.Estudiantes e ON e.Id = i.EstudianteId
        JOIN aca.Secciones s ON s.Id = i.SeccionId
        JOIN aca.UnidadesDidacticas ud ON ud.Id = s.UnidadDidacticaId
        JOIN aca.ModulosFormativos mf ON mf.Id = ud.ModuloFormativoId
        WHERE e.ProgramaId <> mf.ProgramaId
    )
        THROW 50050, N'La matrícula no es válida: el programa del estudiante no coincide con el programa de la unidad didáctica.', 1;

    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN aca.Estudiantes e ON e.Id = i.EstudianteId
        JOIN aca.Secciones s ON s.Id = i.SeccionId
        WHERE i.Estado IN ('Activa','Reincorporada')
          AND (e.Estado <> 'Activo' OR s.EstaActiva = 0)
    )
        THROW 50051, N'No se puede activar una matrícula: el estudiante o la sección no está activo.', 1;
END;


GO
GO

-- (4) Integridad de asistencia: la sesión y la matrícula deben pertenecer a la
-- misma sección. No se modifica el pase de lista después de cerrarlo salvo que
-- el caso de uso autorizado establezca PermitirCorreccionAsistencia = 1 dentro
-- de una transacción y lo restablezca a 0 antes de devolver la conexión al pool.
CREATE TRIGGER [asi].[trg_Asistencias_Validar]
ON [asi].[Asistencias]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
        THROW 50060, N'No se permite eliminar asistencias físicamente. Corrija el estado mediante el procedimiento autorizado.', 1;

    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN asi.SesionesAsistencia s ON s.Id = i.SesionId
        JOIN aca.Matriculas m ON m.Id = i.MatriculaId
        WHERE s.SeccionId <> m.SeccionId OR s.Anulada = 1
    )
        THROW 50061, N'La asistencia no es válida: la sesión y la matrícula deben pertenecer a la misma sección y la sesión no debe estar anulada.', 1;

    IF ISNULL(TRY_CONVERT(INT, SESSION_CONTEXT(N'PermitirCorreccionAsistencia')), 0) = 0
       AND EXISTS (
        SELECT 1
        FROM inserted i
        JOIN asi.SesionesAsistencia s ON s.Id = i.SesionId
        WHERE s.EstadoRegistro = 'Cerrada'
    )
        THROW 50062, N'La asistencia pertenece a una sesión cerrada. Se requiere una corrección autorizada.', 1;
END;


GO
GO

-- Una sesión solo se puede cerrar si se registró asistencia para cada matrícula
-- activa/reincorporada. Así, una sesión no pasada no se computa como presente.
CREATE TRIGGER [asi].[trg_SesionesAsistencia_ValidarCierre]
ON [asi].[SesionesAsistencia]
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted s
        JOIN aca.Matriculas m
          ON m.SeccionId = s.SeccionId
         AND m.Estado IN ('Activa','Reincorporada')
        LEFT JOIN asi.Asistencias a
          ON a.SesionId = s.Id AND a.MatriculaId = m.Id
        WHERE s.EstadoRegistro = 'Cerrada'
          AND s.Anulada = 0
          AND a.Id IS NULL
    )
        THROW 50063, N'No se puede cerrar el pase de lista: falta registrar la asistencia de uno o más estudiantes matriculados.', 1;
END;


GO
GO

-- La auditoría tampoco se edita. La única salida es la PURGA por retención
-- (10 años), que debe activar explícitamente PermitirPurgaAuditoria = 1.
-- IMPORTANTE: evl.HistorialNotas debe insertarse desde el servicio C# en la MISMA
-- transacción que cambia evl.Notas; el trigger de inmutabilidad no crea historial.
CREATE TRIGGER [aud].[trg_Auditoria_Inmutable]
ON [aud].[Auditoria]
INSTEAD OF UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    IF ISNULL(CAST(SESSION_CONTEXT(N'PermitirPurgaAuditoria') AS INT), 0) = 1
       AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        DELETE a FROM aud.Auditoria a JOIN deleted d ON d.Id = a.Id;
        RETURN;
    END;
    THROW 50020, N'La auditoría es inmutable: no se puede modificar ni eliminar.', 1;
END;


GO
GO

CREATE TRIGGER [evl].[trg_Evaluaciones_Bloqueo]
ON [evl].[Evaluaciones]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1
               FROM (SELECT IndicadorLogroId FROM inserted UNION SELECT IndicadorLogroId FROM deleted) x
               JOIN evl.IndicadoresLogro il ON il.Id = x.IndicadorLogroId
               JOIN evl.RegistrosAuxiliares ra ON ra.Id = il.RegistroAuxiliarId
               WHERE ra.Estado = 'Cerrado')
        THROW 50041, N'El registro está cerrado: no se pueden modificar las evaluaciones.', 1;
END;


GO
GO

-- (7) Tablas de solo-agregar: el historial de notas no se edita ni se borra.
CREATE TRIGGER [evl].[trg_HistorialNotas_Inmutable]
ON [evl].[HistorialNotas]
INSTEAD OF UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    THROW 50021, N'El historial de notas es inmutable: no se puede modificar ni eliminar.', 1;
END;


GO
GO

-- (2) Con el registro CERRADO no se editan indicadores ni evaluaciones.
CREATE TRIGGER [evl].[trg_IndicadoresLogro_Bloqueo]
ON [evl].[IndicadoresLogro]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1
               FROM (SELECT RegistroAuxiliarId FROM inserted UNION SELECT RegistroAuxiliarId FROM deleted) x
               JOIN evl.RegistrosAuxiliares ra ON ra.Id = x.RegistroAuxiliarId
               WHERE ra.Estado = 'Cerrado')
        THROW 50040, N'El registro está cerrado: no se pueden modificar los indicadores de logro.', 1;
END;


GO
GO

-- (6) Historial automático de cambios en notas. La app/API debe establecer
-- SESSION_CONTEXT('UsuarioId') con el ID del usuario autenticado antes de escribir.
-- Para una subsanación también debe establecer PermitirSubsanacion=1 y MotivoCambioNota.
-- Estos contextos se deben limpiar en un bloque finally antes de devolver la conexión
-- al pool. El historial se inserta en la misma transacción que la modificación.
CREATE TRIGGER [evl].[trg_Notas_Historial]
ON [evl].[Notas]
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @UsuarioId UNIQUEIDENTIFIER = TRY_CONVERT(UNIQUEIDENTIFIER, SESSION_CONTEXT(N'UsuarioId'));
    DECLARE @EsSubsanacion BIT = ISNULL(TRY_CONVERT(BIT, SESSION_CONTEXT(N'PermitirSubsanacion')), 0);
    DECLARE @Motivo NVARCHAR(1000) = TRY_CONVERT(NVARCHAR(1000), SESSION_CONTEXT(N'MotivoCambioNota'));
    DECLARE @SolicitudId UNIQUEIDENTIFIER = TRY_CONVERT(UNIQUEIDENTIFIER, SESSION_CONTEXT(N'SolicitudRectificacionId'));

    IF @UsuarioId IS NULL
        THROW 50022, N'No se puede guardar la calificación: falta el contexto del usuario autenticado.', 1;

    IF @EsSubsanacion = 1 AND NULLIF(LTRIM(RTRIM(@Motivo)), N'') IS NULL
        THROW 50023, N'Toda subsanación debe incluir una justificación.', 1;

    INSERT INTO evl.HistorialNotas
        (NotaId, Tipo, ValorAnterior, ValorNuevo, Motivo, SolicitudRectificacionId, UsuarioId, FechaUtc)
    SELECT
        i.Id,
        CASE
            WHEN d.Id IS NULL THEN 'Registro'
            WHEN @EsSubsanacion = 1 THEN 'Subsanacion'
            ELSE 'Modificacion'
        END,
        d.Valor,
        i.Valor,
        NULLIF(LTRIM(RTRIM(@Motivo)), N''),
        @SolicitudId,
        @UsuarioId,
        SYSUTCDATETIME()
    FROM inserted i
    LEFT JOIN deleted d ON d.Id = i.Id
    WHERE d.Id IS NULL
       OR ISNULL(d.Valor, -1) <> ISNULL(i.Valor, -1);
END;


GO
GO

-- (5) Reglas de las notas:
--     a) La matrícula y la evaluación deben pertenecer a la MISMA sección.
--     b) Registro cerrado: la edición ordinaria se bloquea. La subsanación
--        autorizada debe activar, dentro de SU transacción:
--            EXEC sp_set_session_context N'PermitirSubsanacion', 1;
--        (la conexión lo reinicia a 0 al terminar la operación).
--     c) No se crean notas nuevas para una matrícula retirada.
CREATE TRIGGER [evl].[trg_Notas_Reglas]
ON [evl].[Notas]
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (SELECT 1
               FROM inserted i
               JOIN aca.Matriculas m  ON m.Id  = i.MatriculaId
               JOIN evl.Evaluaciones ev ON ev.Id = i.EvaluacionId
               JOIN evl.IndicadoresLogro il ON il.Id = ev.IndicadorLogroId
               JOIN evl.RegistrosAuxiliares ra ON ra.Id = il.RegistroAuxiliarId
               WHERE ra.SeccionId <> m.SeccionId)
        THROW 50030, N'La nota no es válida: la evaluación y la matrícula pertenecen a secciones distintas.', 1;

    IF ISNULL(CAST(SESSION_CONTEXT(N'PermitirSubsanacion') AS INT), 0) = 0
       AND EXISTS (SELECT 1
                   FROM inserted i
                   JOIN evl.Evaluaciones ev ON ev.Id = i.EvaluacionId
                   JOIN evl.IndicadoresLogro il ON il.Id = ev.IndicadorLogroId
                   JOIN evl.RegistrosAuxiliares ra ON ra.Id = il.RegistroAuxiliarId
                   WHERE ra.Estado = 'Cerrado')
        THROW 50031, N'El registro está cerrado: las notas solo pueden cambiar mediante una subsanación autorizada.', 1;

    IF EXISTS (SELECT 1
               FROM inserted i
               JOIN aca.Matriculas m ON m.Id = i.MatriculaId
               WHERE m.Estado = 'Retirada'
                 AND NOT EXISTS (SELECT 1 FROM deleted d WHERE d.Id = i.Id))
        THROW 50032, N'No se pueden registrar notas nuevas para una matrícula retirada.', 1;
END;


GO
GO

/* ---------------------------- TRIGGERS ------------------------------------ */

-- (1) Antes de pasar de 'Borrador' a un estado activo, las ponderaciones deben
--     sumar exactamente 100.00, tanto los IL como los pesos internos de cada IL.
CREATE TRIGGER [evl].[trg_RegistrosAuxiliares_Validar]
ON [evl].[RegistrosAuxiliares]
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT UPDATE(Estado) RETURN;

    IF EXISTS (SELECT 1 FROM inserted i
               WHERE i.Estado IN ('Configurado','EnRegistro','Cerrado')
                 AND (SELECT ISNULL(SUM(il.Ponderacion), 0) FROM evl.IndicadoresLogro il
                      WHERE il.RegistroAuxiliarId = i.Id) <> 100.00)
        THROW 50001, N'La suma de las ponderaciones de los indicadores de logro debe ser exactamente 100.00 %.', 1;

    IF EXISTS (SELECT 1 FROM inserted i
               JOIN evl.IndicadoresLogro il ON il.RegistroAuxiliarId = i.Id
               WHERE i.Estado IN ('Configurado','EnRegistro','Cerrado')
                 AND (SELECT ISNULL(SUM(ev.PesoInterno), 0) FROM evl.Evaluaciones ev
                      WHERE ev.IndicadorLogroId = il.Id) <> 100.00)
        THROW 50002, N'Los pesos internos de las evaluaciones de cada indicador deben sumar exactamente 100.00 %.', 1;
END;


GO
GO

CREATE TRIGGER [sis].[TR_Institucion_FechaModificacion]
ON [sis].[Institucion]
AFTER UPDATE
AS
BEGIN
	SET NOCOUNT ON;
	IF TRIGGER_NESTLEVEL() > 1 RETURN;

	UPDATE institucion
	SET FechaModificacionUtc = SYSUTCDATETIME()
	FROM [sis].[Institucion] AS institucion
	INNER JOIN inserted AS nuevo ON nuevo.Codigo = institucion.Codigo;
END;

GO
GO

-- Promedio de cada indicador de logro por matrícula (D-03, D-04).
-- Reglas: si falta una evaluación OBLIGATORIA => NULL (pendiente).
-- Las evaluaciones NO obligatorias sin nota se ignoran y los pesos se reajustan
-- (comportamiento PROVISIONAL: confirmar con la institución).
CREATE VIEW evl.vw_PromedioIndicador
AS
SELECT  m.Id  AS MatriculaId,
        il.Id AS IndicadorLogroId,
        il.Ponderacion,
        CASE
            WHEN SUM(CASE WHEN ev.EsObligatoria = 1 AND n.Valor IS NULL THEN 1 ELSE 0 END) > 0 THEN NULL
            WHEN SUM(CASE WHEN n.Valor IS NOT NULL THEN ev.PesoInterno ELSE 0 END) = 0 THEN NULL
            ELSE CAST(SUM(n.Valor * ev.PesoInterno)
                      / SUM(CASE WHEN n.Valor IS NOT NULL THEN ev.PesoInterno END) AS DECIMAL(9,6))
        END AS Promedio
FROM aca.Matriculas m
JOIN evl.RegistrosAuxiliares ra ON ra.SeccionId = m.SeccionId
JOIN evl.IndicadoresLogro il    ON il.RegistroAuxiliarId = ra.Id
LEFT JOIN evl.Evaluaciones ev    ON ev.IndicadorLogroId = il.Id
LEFT JOIN evl.Notas n           ON n.MatriculaId = m.Id AND n.EvaluacionId = ev.Id
GROUP BY m.Id, il.Id, il.Ponderacion;


GO
GO

-- Promedio ponderado de la unidad: suma(promedio_IL * ponderación) / 100.
-- Si algún IL está pendiente, el promedio de la unidad es NULL (nunca 0).
-- Ejemplo del documento: 16*0.30 + 18*0.30 + 14*0.40 = 15.8
CREATE VIEW evl.vw_PromedioUnidad
AS
SELECT  MatriculaId,
        CASE WHEN COUNT(*) <> COUNT(Promedio) THEN NULL
             ELSE CAST(SUM(Promedio * Ponderacion) / 100.0 AS DECIMAL(9,6)) END AS PromedioPonderado
FROM evl.vw_PromedioIndicador
GROUP BY MatriculaId;


GO
GO

-- Porcentaje de inasistencias (D-08 a D-10):
--  * Horas contabilizables = horas de sesiones NO anuladas.
--  * Falta = todas las horas de la sesión; Tardanza = horas / tardanzas-por-falta.
--  * Justificada y Presente no suman. Sin marcar = no suma.
--  * Sin sesiones => NULL (no 0).
CREATE VIEW asi.vw_PorcentajeInasistencia
AS
WITH detalle AS (
    SELECT  m.Id AS MatriculaId, m.SeccionId, s.HorasAcademicas AS Horas,
            CASE a.Estado
                WHEN 'Falta'    THEN CAST(s.HorasAcademicas AS DECIMAL(9,4))
                WHEN 'Tardanza' THEN CAST(s.HorasAcademicas AS DECIMAL(9,4)) / NULLIF(p.TardanzasPorFalta, 0)
                ELSE CAST(0 AS DECIMAL(9,4))
            END AS HorasInasistencia
    FROM aca.Matriculas m
    CROSS JOIN (SELECT sis.fn_PoliticaDecimal('Asistencia_TardanzasPorFalta', SYSUTCDATETIME()) AS TardanzasPorFalta) p
    LEFT JOIN asi.SesionesAsistencia s ON s.SeccionId = m.SeccionId
                                             AND s.Anulada = 0
                                             AND s.EstadoRegistro = 'Cerrada'
    LEFT JOIN asi.Asistencias a        ON a.SesionId = s.Id AND a.MatriculaId = m.Id
)
SELECT  MatriculaId, SeccionId,
        ISNULL(SUM(Horas), 0)             AS HorasContabilizables,
        ISNULL(SUM(HorasInasistencia), 0) AS HorasInasistencia,
        CAST(100.0 * SUM(HorasInasistencia) / NULLIF(SUM(Horas), 0) AS DECIMAL(7,4)) AS PorcentajeInasistencia
FROM detalle
GROUP BY MatriculaId, SeccionId;


GO
GO

-- Nivel de alerta por matrícula: Normal < Aviso (20 %) < Critica (25 %) < DPI (30 %).
-- Con DpiIncluyeIgual = 1, el DPI se activa al ALCANZAR o superar el límite (D-11).
CREATE VIEW asi.vw_SituacionAsistencia
AS
SELECT  i.MatriculaId, i.SeccionId, i.HorasContabilizables, i.HorasInasistencia, i.PorcentajeInasistencia,
        CASE
            WHEN i.PorcentajeInasistencia IS NULL THEN 'SinDatos'
            WHEN i.PorcentajeInasistencia > t.Dpi
              OR (t.IncluyeIgual = 1 AND i.PorcentajeInasistencia = t.Dpi) THEN 'DPI'
            WHEN i.PorcentajeInasistencia >= t.Critica THEN 'Critica'
            WHEN i.PorcentajeInasistencia >= t.Aviso   THEN 'Aviso'
            ELSE 'Normal'
        END AS Nivel
FROM asi.vw_PorcentajeInasistencia i
CROSS JOIN (SELECT sis.fn_PoliticaDecimal('Asistencia_DpiPorcentaje',        SYSUTCDATETIME()) AS Dpi,
                   sis.fn_PoliticaDecimal('Asistencia_DpiIncluyeIgual',      SYSUTCDATETIME()) AS IncluyeIgual,
                   sis.fn_PoliticaDecimal('Asistencia_AlertaCriticaPorcentaje', SYSUTCDATETIME()) AS Critica,
                   sis.fn_PoliticaDecimal('Asistencia_AlertaAvisoPorcentaje',   SYSUTCDATETIME()) AS Aviso) t;


GO
GO

CREATE   VIEW [evl].[vw_ReporteGeneral]
AS
WITH FaltasPorMatricula AS (
    SELECT a.MatriculaId, COUNT(*) AS Faltas
    FROM asi.Asistencias a
    JOIN asi.SesionesAsistencia sa ON sa.Id = a.SesionId
    WHERE a.Estado = 'Falta' AND sa.Anulada = 0 AND sa.EstadoRegistro = 'Cerrada'
    GROUP BY a.MatriculaId
)
SELECT m.Id AS MatriculaId, e.CodigoEstudiante, p.Nombres, p.Apellidos,
       ud.Codigo AS UnidadCodigo, ud.Nombre AS Unidad, ru.NotaFinal,
       CAST(ISNULL(fpm.Faltas, 0) AS int) AS Faltas,
       CASE
           WHEN ru.Situacion = 'DPI' THEN N'Desaprobado por DPI'
           WHEN ru.Situacion = 'Aprobado' THEN N'Aprobado'
           WHEN ru.Situacion = 'Desaprobado' THEN N'Desaprobado'
           WHEN ru.NotaFinal IS NULL THEN N'Sin calificar'
           ELSE N'Pendiente'
       END AS EstadoFinal,
       s.Id AS SeccionId,
       pr.Nombre AS ProgramaEstudio,
       mf.Codigo AS ModuloCodigo,
       mf.Nombre AS ModuloNombre,
       ud.Ciclo AS Semestre,
       ud.Creditos,
       ud.HorasTotales,
       docente.NombreCompleto AS Docente,
       s.Codigo AS Seccion,
       per.Nombre AS Periodo,
       asistencia.PorcentajeInasistencia,
       pu.PromedioPonderado AS Promedio,
       ISNULL((SELECT STUFF((
           SELECT N' | ' + CONVERT(nvarchar(10), sa.Fecha, 103) + N': ' + a.Estado
           FROM asi.Asistencias a
           INNER JOIN asi.SesionesAsistencia sa ON sa.Id = a.SesionId
           WHERE a.MatriculaId = m.Id AND sa.Anulada = 0 AND sa.EstadoRegistro = 'Cerrada'
           ORDER BY sa.Fecha
           FOR XML PATH(''), TYPE).value('.', 'nvarchar(max)'), 1, 3, N'')), N'') AS AsistenciaDetalle,
       ISNULL((SELECT STUFF((
           SELECT N' | ' + CONVERT(nvarchar(3), il.Orden) + N'. ' + il.Nombre + N': ' +
                  ISNULL(CONVERT(nvarchar(20), pi.Promedio), N'—')
           FROM evl.vw_PromedioIndicador pi
           INNER JOIN evl.IndicadoresLogro il ON il.Id = pi.IndicadorLogroId
           WHERE pi.MatriculaId = m.Id
           ORDER BY il.Orden
           FOR XML PATH(''), TYPE).value('.', 'nvarchar(max)'), 1, 3, N'')), N'') AS IndicadoresLogro
FROM aca.Matriculas m
JOIN aca.Estudiantes e ON e.Id = m.EstudianteId
JOIN seg.Personas p ON p.Id = e.PersonaId
JOIN aca.Secciones s ON s.Id = m.SeccionId
JOIN aca.Periodos per ON per.Id = s.PeriodoId
JOIN aca.UnidadesDidacticas ud ON ud.Id = s.UnidadDidacticaId
JOIN aca.ModulosFormativos mf ON mf.Id = ud.ModuloFormativoId
JOIN aca.Programas pr ON pr.Id = e.ProgramaId
LEFT JOIN evl.ResultadosUnidad ru ON ru.MatriculaId = m.Id
LEFT JOIN evl.vw_PromedioUnidad pu ON pu.MatriculaId = m.Id
LEFT JOIN asi.vw_PorcentajeInasistencia asistencia ON asistencia.MatriculaId = m.Id
LEFT JOIN FaltasPorMatricula fpm ON fpm.MatriculaId = m.Id
OUTER APPLY (
    SELECT TOP (1) perdoc.Nombres + N' ' + perdoc.Apellidos AS NombreCompleto
    FROM aca.AsignacionesDocentes ad
    INNER JOIN aca.Docentes doc ON doc.Id = ad.DocenteId
    INNER JOIN seg.Personas perdoc ON perdoc.Id = doc.PersonaId
    WHERE ad.SeccionId = s.Id
      AND ad.FechaInicio <= per.FechaFin
      AND (ad.FechaFin IS NULL OR ad.FechaFin >= per.FechaInicio)
    ORDER BY ad.FechaInicio DESC
) docente;


GO
GO
CREATE   PROCEDURE dbo.sp_Login @NombreUsuario VARCHAR(20), @Rol NVARCHAR(100)
	AS
	BEGIN
		SET NOCOUNT ON;
		SELECT u.Id AS UsuarioId,p.NumeroDocumento,p.Nombres,p.Apellidos,r.Nombre AS Rol,
			   u.PasswordHash,u.PasswordSalt,u.PasswordAlgoritmo,u.PasswordIteraciones,
			   u.BloqueadoHastaUtc,u.RequiereCambioPassword
		FROM seg.Usuarios u
		INNER JOIN seg.Personas p ON p.Id=u.PersonaId
		INNER JOIN seg.UsuariosRoles ur ON ur.UsuarioId=u.Id
		INNER JOIN seg.Roles r ON r.Id=ur.RolId
		WHERE u.CodigoInstitucional=@NombreUsuario AND u.EstaActivo=1 AND p.EstaActivo=1 AND r.Nombre=@Rol;
	END;

GO
GO

/* ------------------------- PROCEDIMIENTOS --------------------------------- */

-- Siguiente número correlativo de acta/certificado, sin huecos ni duplicados
-- aunque dos usuarios emitan a la vez. Llamar DENTRO de la transacción de emisión.
CREATE PROCEDURE doc.usp_SiguienteCorrelativo
    @Tipo   VARCHAR(12),
    @Anio   SMALLINT,
    @Numero INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @@TRANCOUNT = 0
        THROW 50070, N'Llame a doc.usp_SiguienteCorrelativo dentro de la transacción de emisión del documento.', 1;

    IF @Tipo NOT IN ('Acta','Certificado') OR @Anio < 2000
        THROW 50071, N'Tipo o año no válido para el correlativo del documento.', 1;

    -- UPDLOCK + HOLDLOCK dentro de la transacción protege también el caso en
    -- que todavía no existe la fila del año/tipo solicitado.
    IF NOT EXISTS (
        SELECT 1 FROM doc.Correlativos WITH (UPDLOCK, HOLDLOCK)
        WHERE Tipo = @Tipo AND Anio = @Anio
    )
        INSERT INTO doc.Correlativos (Tipo, Anio, UltimoNumero) VALUES (@Tipo, @Anio, 0);

    UPDATE doc.Correlativos
       SET UltimoNumero = UltimoNumero + 1
     WHERE Tipo = @Tipo AND Anio = @Anio;

    SELECT @Numero = UltimoNumero
    FROM doc.Correlativos
    WHERE Tipo = @Tipo AND Anio = @Anio;
END;


GO
GO
CREATE   PROCEDURE seg.usp_BuscarUsuarioPorIdentificador @Identificador NVARCHAR(300)
	AS
	BEGIN
		SET NOCOUNT ON;
		SELECT TOP (1) u.Id AS UsuarioId, u.CodigoInstitucional,
			   CASE WHEN u.CodigoInstitucional=@Identificador
					THEN COALESCE(NULLIF(LTRIM(RTRIM(u.CorreoInstitucional)), N''), NULLIF(LTRIM(RTRIM(p.CorreoPersonal)), N''))
					WHEN u.CorreoInstitucional=@Identificador THEN NULLIF(LTRIM(RTRIM(u.CorreoInstitucional)), N'')
					ELSE NULLIF(LTRIM(RTRIM(p.CorreoPersonal)), N'') END AS Correo,
			   p.Nombres, p.Apellidos
		FROM seg.Usuarios u JOIN seg.Personas p ON p.Id = u.PersonaId
		WHERE u.EstaActivo = 1 AND p.EstaActivo = 1
		  AND (u.CodigoInstitucional = @Identificador OR u.CorreoInstitucional = @Identificador OR p.CorreoPersonal = @Identificador)
		ORDER BY CASE WHEN u.CodigoInstitucional = @Identificador THEN 0 ELSE 1 END;
	END;

GO
GO
CREATE   PROCEDURE seg.usp_CrearTokenRecuperacion
		@UsuarioId UNIQUEIDENTIFIER, @TokenHash BINARY(32), @TokenSalt BINARY(32),
		@TokenId UNIQUEIDENTIFIER OUTPUT, @Permitido BIT OUTPUT
	AS
	BEGIN
		SET NOCOUNT ON;
		SET XACT_ABORT ON;
		SET @Permitido = 0;
		BEGIN TRANSACTION;
		IF NOT EXISTS (SELECT 1 FROM seg.Usuarios u WITH (UPDLOCK, HOLDLOCK) JOIN seg.Personas p ON p.Id=u.PersonaId
					   WHERE u.Id=@UsuarioId AND u.EstaActivo=1 AND p.EstaActivo=1
						 AND (NULLIF(LTRIM(RTRIM(u.CorreoInstitucional)), N'') IS NOT NULL OR NULLIF(LTRIM(RTRIM(p.CorreoPersonal)), N'') IS NOT NULL))
		BEGIN COMMIT TRANSACTION; RETURN; END;
		IF EXISTS (SELECT 1 FROM seg.TokensRecuperacion WITH (UPDLOCK, HOLDLOCK) WHERE UsuarioId=@UsuarioId AND CreadoUtc > DATEADD(SECOND,-60,SYSUTCDATETIME()))
		BEGIN COMMIT TRANSACTION; RETURN; END;
		IF (SELECT COUNT_BIG(*) FROM seg.TokensRecuperacion WITH (UPDLOCK, HOLDLOCK) WHERE UsuarioId=@UsuarioId AND CreadoUtc > DATEADD(HOUR,-1,SYSUTCDATETIME())) >= 5
		BEGIN COMMIT TRANSACTION; RETURN; END;
		UPDATE seg.TokensRecuperacion SET UsadoUtc=SYSUTCDATETIME()
		 WHERE UsuarioId=@UsuarioId AND UsadoUtc IS NULL;
		SET @TokenId=NEWID();
		INSERT seg.TokensRecuperacion(Id, UsuarioId, TokenHash, TokenSalt, CreadoUtc, ExpiraUtc, Intentos)
		VALUES (@TokenId, @UsuarioId, @TokenHash, @TokenSalt, SYSUTCDATETIME(), DATEADD(MINUTE,15,SYSUTCDATETIME()), 0);
		COMMIT TRANSACTION;
		SET @Permitido=1;
	END;

GO
GO
CREATE   PROCEDURE seg.usp_EncolarCorreo
		@Destinatario NVARCHAR(300), @Asunto NVARCHAR(200), @Cuerpo NVARCHAR(MAX)
	AS
	BEGIN
		SET NOCOUNT ON;
		INSERT sis.ColaCorreos(Id, Destinatario, Asunto, Cuerpo, Estado, Intentos, ProximoIntentoUtc, CreadaUtc)
		VALUES (NEWID(), @Destinatario, @Asunto, @Cuerpo, 'Pendiente', 0, SYSUTCDATETIME(), SYSUTCDATETIME());
	END;

GO
GO
CREATE   PROCEDURE seg.usp_ObtenerTokenRecuperacion @TokenId UNIQUEIDENTIFIER
	AS
	BEGIN
		SET NOCOUNT ON;
		SELECT UsuarioId, TokenHash, TokenSalt, ExpiraUtc, Intentos, VerificadoUtc, UsadoUtc
		FROM seg.TokensRecuperacion WHERE Id=@TokenId;
	END;

GO
GO
CREATE   PROCEDURE seg.usp_RegistrarEventoAcceso
		@UsuarioId UNIQUEIDENTIFIER = NULL, @CodigoIntentado VARCHAR(20) = NULL,
		@Resultado VARCHAR(15), @NombreEquipo NVARCHAR(100) = NULL
	AS
	BEGIN
		SET NOCOUNT ON;
		INSERT aud.EventosAcceso(UsuarioId, CodigoIntentado, Resultado, NombreEquipo, FechaUtc)
		VALUES (@UsuarioId, @CodigoIntentado, @Resultado, @NombreEquipo, SYSUTCDATETIME());
	END;

GO
GO
CREATE   PROCEDURE seg.usp_RevocarSesionesUsuario @UsuarioId UNIQUEIDENTIFIER
	AS
	BEGIN
		SET NOCOUNT ON;
		UPDATE seg.Sesiones SET RevocadaUtc = SYSUTCDATETIME()
		WHERE UsuarioId = @UsuarioId AND RevocadaUtc IS NULL AND ExpiraUtc > SYSUTCDATETIME();
	END;

GO
GO
CREATE   PROCEDURE seg.usp_VerificarTokenRecuperacion
		@TokenId UNIQUEIDENTIFIER, @Coincide BIT, @Verificado BIT OUTPUT
	AS
	BEGIN
		SET NOCOUNT ON;
		SET @Verificado=0;
		BEGIN TRANSACTION;
		DECLARE @Intentos TINYINT, @ExpiraUtc DATETIME2(3), @UsadoUtc DATETIME2(3);
		SELECT @Intentos=Intentos,@ExpiraUtc=ExpiraUtc,@UsadoUtc=UsadoUtc
		FROM seg.TokensRecuperacion WITH (UPDLOCK, ROWLOCK) WHERE Id=@TokenId;
		IF @Intentos IS NULL OR @UsadoUtc IS NOT NULL OR @ExpiraUtc <= SYSUTCDATETIME() OR @Intentos >= 5
		BEGIN COMMIT TRANSACTION; RETURN; END;
		IF @Coincide=1
		BEGIN
			UPDATE seg.TokensRecuperacion SET VerificadoUtc=SYSUTCDATETIME() WHERE Id=@TokenId AND UsadoUtc IS NULL;
			SET @Verificado=1;
		END
		ELSE
		BEGIN
			UPDATE seg.TokensRecuperacion SET Intentos=Intentos+1,
				UsadoUtc=CASE WHEN Intentos+1 >= 5 THEN SYSUTCDATETIME() ELSE UsadoUtc END
			WHERE Id=@TokenId AND UsadoUtc IS NULL;
		END;
		COMMIT TRANSACTION;
	END;

GO
GO
CREATE   PROCEDURE seg.usp_CambiarPassword
		@UsuarioId UNIQUEIDENTIFIER, @PasswordHash VARBINARY(64), @PasswordSalt VARBINARY(64),
		@PasswordAlgoritmo VARCHAR(30), @PasswordIteraciones INT, @TokenId UNIQUEIDENTIFIER = NULL,
		@NombreEquipo NVARCHAR(100) = NULL
	AS
	BEGIN
		SET NOCOUNT ON;
		SET XACT_ABORT ON;
		IF @PasswordAlgoritmo <> 'PBKDF2-HMAC-SHA256' OR @PasswordIteraciones NOT BETWEEN 600000 AND 2000000
		   OR DATALENGTH(@PasswordHash) <> 32 OR DATALENGTH(@PasswordSalt) < 16
			THROW 51003, N'Formato de contraseÃ±a no vÃ¡lido.', 1;
		BEGIN TRANSACTION;
		IF NOT EXISTS (SELECT 1 FROM seg.Usuarios WITH (UPDLOCK, ROWLOCK)
					   WHERE Id=@UsuarioId AND EstaActivo=1
						 AND ((@TokenId IS NULL AND RequiereCambioPassword=1) OR @TokenId IS NOT NULL))
			THROW 51004, N'No se autorizÃ³ el cambio de contraseÃ±a.', 1;
		IF @TokenId IS NOT NULL AND NOT EXISTS
			(SELECT 1 FROM seg.TokensRecuperacion WITH (UPDLOCK, ROWLOCK)
			 WHERE Id=@TokenId AND UsuarioId=@UsuarioId AND UsadoUtc IS NULL
			   AND ExpiraUtc>SYSUTCDATETIME() AND Intentos<5 AND VerificadoUtc IS NOT NULL
			   AND VerificadoUtc>DATEADD(MINUTE,-15,SYSUTCDATETIME()))
			THROW 51005, N'El cÃ³digo de recuperaciÃ³n expirÃ³ o ya fue utilizado.', 1;
		UPDATE seg.Usuarios SET PasswordHash=@PasswordHash,PasswordSalt=@PasswordSalt,
			PasswordAlgoritmo=@PasswordAlgoritmo,PasswordIteraciones=@PasswordIteraciones,
			RequiereCambioPassword=0,PasswordCambiadaUtc=SYSUTCDATETIME(),FechaModificacionUtc=SYSUTCDATETIME(),
			IntentosFallidos=0,BloqueadoHastaUtc=NULL WHERE Id=@UsuarioId AND EstaActivo=1;
		IF @TokenId IS NOT NULL UPDATE seg.TokensRecuperacion SET UsadoUtc=SYSUTCDATETIME() WHERE Id=@TokenId;
		EXEC seg.usp_RevocarSesionesUsuario @UsuarioId=@UsuarioId;
		INSERT aud.EventosAcceso(UsuarioId,CodigoIntentado,Resultado,NombreEquipo,FechaUtc)
		SELECT u.Id,u.CodigoInstitucional,'CambioPassword',@NombreEquipo,SYSUTCDATETIME()
		FROM seg.Usuarios u WHERE u.Id=@UsuarioId;
		DECLARE @Correo NVARCHAR(300);
		SELECT @Correo=COALESCE(NULLIF(LTRIM(RTRIM(u.CorreoInstitucional)),N''),NULLIF(LTRIM(RTRIM(p.CorreoPersonal)),N''))
		FROM seg.Usuarios u JOIN seg.Personas p ON p.Id=u.PersonaId WHERE u.Id=@UsuarioId;
		IF @Correo IS NOT NULL
			INSERT sis.ColaCorreos(Id,Destinatario,Asunto,Cuerpo,Estado,Intentos,ProximoIntentoUtc,CreadaUtc)
			VALUES(NEWID(),@Correo,N'ContraseÃ±a actualizada',N'La contraseÃ±a de su cuenta institucional fue actualizada. Si no realizÃ³ este cambio, comunÃ­quese con el Administrador.',N'Pendiente',0,SYSUTCDATETIME(),SYSUTCDATETIME());
		COMMIT TRANSACTION;
	END;

GO
GO
CREATE   PROCEDURE seg.usp_CrearSesion
		@UsuarioId UNIQUEIDENTIFIER, @TokenHash BINARY(32), @NombreEquipo NVARCHAR(100),
		@SesionId UNIQUEIDENTIFIER OUTPUT, @ExpiraUtc DATETIME2(3) OUTPUT
	AS
	BEGIN
		SET NOCOUNT ON;
		IF NOT EXISTS (SELECT 1 FROM seg.Usuarios u JOIN seg.Personas p ON p.Id=u.PersonaId
					   WHERE u.Id=@UsuarioId AND u.EstaActivo=1 AND p.EstaActivo=1)
			THROW 51007, N'La cuenta no estÃ¡ activa.', 1;
		DECLARE @Minutos INT = TRY_CONVERT(INT, sis.fn_PoliticaDecimal('Seguridad_AccessTokenMinutos', SYSUTCDATETIME()));
		IF @Minutos IS NULL OR @Minutos < 1 THROW 51002, N'La vigencia de sesiÃ³n no estÃ¡ configurada.', 1;
		SET @SesionId = NEWID();
		SET @ExpiraUtc = DATEADD(MINUTE, @Minutos, SYSUTCDATETIME());
		INSERT seg.Sesiones(Id, UsuarioId, TokenHash, CreadaUtc, ExpiraUtc, NombreEquipo)
		VALUES (@SesionId, @UsuarioId, @TokenHash, SYSUTCDATETIME(), @ExpiraUtc, @NombreEquipo);
	END;

GO
GO
CREATE   PROCEDURE seg.usp_RegistrarResultadoLogin
		@NombreUsuario VARCHAR(20), @Autenticado BIT
	AS
	BEGIN
		SET NOCOUNT ON;
		DECLARE @MaxIntentos INT = CONVERT(INT, sis.fn_PoliticaDecimal('Seguridad_MaxIntentosFallidos', SYSUTCDATETIME()));
		DECLARE @BloqueoMinutos INT = CONVERT(INT, sis.fn_PoliticaDecimal('Seguridad_BloqueoMinutos', SYSUTCDATETIME()));
		DECLARE @Ahora DATETIME2(3) = SYSUTCDATETIME();
		IF @MaxIntentos IS NULL OR @MaxIntentos < 1 OR @BloqueoMinutos IS NULL OR @BloqueoMinutos < 1
			THROW 51006, N'Las polÃ­ticas de bloqueo no estÃ¡n configuradas correctamente.', 1;
		UPDATE u
		   SET IntentosFallidos = CASE WHEN @Autenticado=1 THEN 0 WHEN u.IntentosFallidos<255 THEN u.IntentosFallidos+1 ELSE 255 END,
			   BloqueadoHastaUtc = CASE WHEN @Autenticado=1 THEN NULL
					WHEN u.IntentosFallidos>=@MaxIntentos-1 THEN DATEADD(MINUTE,@BloqueoMinutos,@Ahora)
					ELSE u.BloqueadoHastaUtc END,
			   UltimoAccesoUtc = CASE WHEN @Autenticado=1 THEN @Ahora ELSE u.UltimoAccesoUtc END,
			   FechaModificacionUtc = @Ahora
		  FROM seg.Usuarios u INNER JOIN seg.Personas p ON p.Id=u.PersonaId
		 WHERE u.CodigoInstitucional=@NombreUsuario AND u.EstaActivo=1 AND p.EstaActivo=1
		   AND (@Autenticado=1 OR u.BloqueadoHastaUtc IS NULL OR u.BloqueadoHastaUtc<=@Ahora);
	END;

GO
GO
CREATE PROCEDURE dbo.sp_ReporteGeneral
	@SeccionId UNIQUEIDENTIFIER = NULL,
	@SoloActivos BIT = 0,
	@UsuarioId UNIQUEIDENTIFIER = NULL,
	@Rol NVARCHAR(50) = NULL
AS
BEGIN
	SET NOCOUNT ON;

	IF @UsuarioId IS NULL OR @Rol IS NULL
	   OR NOT EXISTS (
		   SELECT 1
		   FROM seg.Usuarios u
		   INNER JOIN seg.UsuariosRoles ur ON ur.UsuarioId = u.Id
		   INNER JOIN seg.Roles r ON r.Id = ur.RolId
		   WHERE u.Id = @UsuarioId AND u.EstaActivo = 1 AND r.Nombre = @Rol
	   )
		THROW 51001, N'La sesiÃ³n no tiene un rol acadÃ©mico activo para consultar el reporte.', 1;

	SELECT reporte.*
	FROM evl.vw_ReporteGeneral reporte
	INNER JOIN aca.Matriculas matricula ON matricula.Id = reporte.MatriculaId
	WHERE (@SeccionId IS NULL OR matricula.SeccionId = @SeccionId)
	  AND (@SoloActivos = 0 OR matricula.Estado = 'Activa')
	  AND (
		  @Rol = N'Administrador'
		  OR (@Rol = N'Alumno' AND EXISTS (
			  SELECT 1
			  FROM aca.Estudiantes estudiante
			  INNER JOIN seg.Usuarios usuario ON usuario.PersonaId = estudiante.PersonaId
			  WHERE estudiante.Id = matricula.EstudianteId AND usuario.Id = @UsuarioId
		  ))
		  OR (@Rol = N'Docente' AND EXISTS (
			  SELECT 1
			  FROM aca.AsignacionesDocentes asignacion
			  INNER JOIN aca.Docentes docente ON docente.Id = asignacion.DocenteId
			  INNER JOIN seg.Usuarios usuario ON usuario.PersonaId = docente.PersonaId
			  INNER JOIN aca.Secciones seccion ON seccion.Id = asignacion.SeccionId
			  INNER JOIN aca.Periodos periodo ON periodo.Id = seccion.PeriodoId
			  WHERE asignacion.SeccionId = matricula.SeccionId
				AND usuario.Id = @UsuarioId
				AND asignacion.FechaInicio <= periodo.FechaFin
				AND (asignacion.FechaFin IS NULL OR asignacion.FechaFin >= periodo.FechaInicio)
		  ))
	  )
	ORDER BY reporte.Apellidos, reporte.Nombres, reporte.CodigoEstudiante;
END

GO

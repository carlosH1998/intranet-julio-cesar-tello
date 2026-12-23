-- Full schema and data export; generated locally from SistemaAcademicoJCT.
CREATE DATABASE [SistemaAcademicoJCT] COLLATE Modern_Spanish_100_CI_AI;
GO
USE [SistemaAcademicoJCT];
GO
CREATE SCHEMA [aca];
GO
CREATE SCHEMA [asi];
GO
CREATE SCHEMA [aud];
GO
CREATE SCHEMA [doc];
GO
CREATE SCHEMA [evl];
GO
CREATE SCHEMA [seg];
GO
CREATE SCHEMA [sis];
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [aca].[AsignacionesDocentes](
	[Id] [uniqueidentifier] NOT NULL,
	[SeccionId] [uniqueidentifier] NOT NULL,
	[DocenteId] [uniqueidentifier] NOT NULL,
	[FechaInicio] [date] NOT NULL,
	[FechaFin] [date] NULL,
	[Motivo] [nvarchar](200) COLLATE Modern_Spanish_100_CI_AI NULL,
	[AsignadaPorUsuarioId] [uniqueidentifier] NOT NULL,
	[FechaCreacionUtc] [datetime2](3) NOT NULL,
 CONSTRAINT [PK_AsignacionesDocentes] PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [aca].[Docentes](
	[Id] [uniqueidentifier] NOT NULL,
	[PersonaId] [uniqueidentifier] NOT NULL,
	[Especialidad] [nvarchar](100) COLLATE Modern_Spanish_100_CI_AI NULL,
	[EstaActivo] [bit] NOT NULL,
	[RowVersion] [timestamp] NOT NULL,
 CONSTRAINT [PK_Docentes] PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
 CONSTRAINT [UQ_Docentes_Persona] UNIQUE NONCLUSTERED 
(
	[PersonaId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [aca].[Estudiantes](
	[Id] [uniqueidentifier] NOT NULL,
	[PersonaId] [uniqueidentifier] NOT NULL,
	[ProgramaId] [uniqueidentifier] NOT NULL,
	[CodigoEstudiante] [varchar](20) COLLATE Modern_Spanish_100_CI_AI NOT NULL,
	[FechaIngreso] [date] NOT NULL,
	[Estado] [varchar](10) COLLATE Modern_Spanish_100_CI_AI NOT NULL,
	[RowVersion] [timestamp] NOT NULL,
 CONSTRAINT [PK_Estudiantes] PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
 CONSTRAINT [UQ_Estudiantes_Codigo] UNIQUE NONCLUSTERED 
(
	[CodigoEstudiante] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
 CONSTRAINT [UQ_Estudiantes_Persona] UNIQUE NONCLUSTERED 
(
	[PersonaId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [aca].[Matriculas](
	[Id] [uniqueidentifier] NOT NULL,
	[EstudianteId] [uniqueidentifier] NOT NULL,
	[SeccionId] [uniqueidentifier] NOT NULL,
	[Estado] [varchar](15) COLLATE Modern_Spanish_100_CI_AI NOT NULL,
	[FechaMatriculaUtc] [datetime2](3) NOT NULL,
	[RowVersion] [timestamp] NOT NULL,
 CONSTRAINT [PK_Matriculas] PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
 CONSTRAINT [UQ_Matricula] UNIQUE NONCLUSTERED 
(
	[EstudianteId] ASC,
	[SeccionId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [aca].[ModulosFormativos](
	[Id] [uniqueidentifier] NOT NULL,
	[ProgramaId] [uniqueidentifier] NOT NULL,
	[Codigo] [varchar](20) COLLATE Modern_Spanish_100_CI_AI NOT NULL,
	[Nombre] [nvarchar](150) COLLATE Modern_Spanish_100_CI_AI NOT NULL,
	[Orden] [tinyint] NOT NULL,
	[EstaActivo] [bit] NOT NULL,
 CONSTRAINT [PK_ModulosFormativos] PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
 CONSTRAINT [UQ_Modulos_Codigo] UNIQUE NONCLUSTERED 
(
	[ProgramaId] ASC,
	[Codigo] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [aca].[MovimientosMatricula](
	[Id] [uniqueidentifier] NOT NULL,
	[MatriculaId] [uniqueidentifier] NOT NULL,
	[Tipo] [varchar](15) COLLATE Modern_Spanish_100_CI_AI NOT NULL,
	[Motivo] [nvarchar](300) COLLATE Modern_Spanish_100_CI_AI NOT NULL,
	[FechaEfectiva] [date] NOT NULL,
	[RegistradoPorUsuarioId] [uniqueidentifier] NOT NULL,
	[FechaCreacionUtc] [datetime2](3) NOT NULL,
 CONSTRAINT [PK_MovimientosMatricula] PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [aca].[Periodos](
	[Id] [uniqueidentifier] NOT NULL,
	[Nombre] [nvarchar](30) COLLATE Modern_Spanish_100_CI_AI NOT NULL,
	[Estado] [varchar](15) COLLATE Modern_Spanish_100_CI_AI NOT NULL,
	[FechaInicio] [date] NOT NULL,
	[FechaFin] [date] NOT NULL,
	[RowVersion] [timestamp] NOT NULL,
 CONSTRAINT [PK_Periodos] PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
 CONSTRAINT [UQ_Periodos_Nombre] UNIQUE NONCLUSTERED 
(
	[Nombre] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [aca].[Programas](
	[Id] [uniqueidentifier] NOT NULL,
	[Codigo] [varchar](20) COLLATE Modern_Spanish_100_CI_AI NOT NULL,
	[Nombre] [nvarchar](150) COLLATE Modern_Spanish_100_CI_AI NOT NULL,
	[EstaActivo] [bit] NOT NULL,
 CONSTRAINT [PK_Programas] PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
 CONSTRAINT [UQ_Programas_Codigo] UNIQUE NONCLUSTERED 
(
	[Codigo] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [aca].[Secciones](
	[Id] [uniqueidentifier] NOT NULL,
	[UnidadDidacticaId] [uniqueidentifier] NOT NULL,
	[PeriodoId] [uniqueidentifier] NOT NULL,
	[Codigo] [varchar](10) COLLATE Modern_Spanish_100_CI_AI NOT NULL,
	[CupoMaximo] [smallint] NOT NULL,
	[EstaActiva] [bit] NOT NULL,
	[RowVersion] [timestamp] NOT NULL,
 CONSTRAINT [PK_Secciones] PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
 CONSTRAINT [UQ_Secciones] UNIQUE NONCLUSTERED 
(
	[UnidadDidacticaId] ASC,
	[PeriodoId] ASC,
	[Codigo] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [aca].[UnidadesDidacticas](
	[Id] [uniqueidentifier] NOT NULL,
	[ModuloFormativoId] [uniqueidentifier] NOT NULL,
	[Codigo] [varchar](20) COLLATE Modern_Spanish_100_CI_AI NOT NULL,
	[Nombre] [nvarchar](150) COLLATE Modern_Spanish_100_CI_AI NOT NULL,
	[Ciclo] [tinyint] NULL,
	[Creditos] [tinyint] NOT NULL,
	[HorasTotales] [smallint] NOT NULL,
	[EstaActiva] [bit] NOT NULL,
 CONSTRAINT [PK_UnidadesDidacticas] PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
 CONSTRAINT [UQ_UD_Codigo] UNIQUE NONCLUSTERED 
(
	[ModuloFormativoId] ASC,
	[Codigo] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [asi].[Asistencias](
	[Id] [uniqueidentifier] NOT NULL,
	[SesionId] [uniqueidentifier] NOT NULL,
	[MatriculaId] [uniqueidentifier] NOT NULL,
	[Estado] [varchar](10) COLLATE Modern_Spanish_100_CI_AI NOT NULL,
	[RegistradaPorUsuarioId] [uniqueidentifier] NULL,
	[FechaRegistroUtc] [datetime2](3) NOT NULL,
	[RowVersion] [timestamp] NOT NULL,
 CONSTRAINT [PK_Asistencias] PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
 CONSTRAINT [UQ_Asistencia] UNIQUE NONCLUSTERED 
(
	[SesionId] ASC,
	[MatriculaId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [asi].[JustificacionesInasistencia](
	[Id] [uniqueidentifier] NOT NULL,
	[AsistenciaId] [uniqueidentifier] NOT NULL,
	[SolicitadaPorUsuarioId] [uniqueidentifier] NOT NULL,
	[Motivo] [nvarchar](500) COLLATE Modern_Spanish_100_CI_AI NOT NULL,
	[AdjuntoId] [uniqueidentifier] NOT NULL,
	[Estado] [varchar](10) COLLATE Modern_Spanish_100_CI_AI NOT NULL,
	[FechaSolicitudUtc] [datetime2](3) NOT NULL,
	[ResueltaPorUsuarioId] [uniqueidentifier] NULL,
	[FechaResolucionUtc] [datetime2](3) NULL,
	[MotivoResolucion] [nvarchar](500) COLLATE Modern_Spanish_100_CI_AI NULL,
	[RowVersion] [timestamp] NOT NULL,
 CONSTRAINT [PK_Justificaciones] PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [asi].[SesionesAsistencia](
	[Id] [uniqueidentifier] NOT NULL,
	[SeccionId] [uniqueidentifier] NOT NULL,
	[Fecha] [date] NOT NULL,
	[HorasAcademicas] [tinyint] NOT NULL,
	[Tema] [nvarchar](200) COLLATE Modern_Spanish_100_CI_AI NULL,
	[EstadoRegistro] [varchar](12) COLLATE Modern_Spanish_100_CI_AI NOT NULL,
	[Anulada] [bit] NOT NULL,
	[MotivoAnulacion] [nvarchar](200) COLLATE Modern_Spanish_100_CI_AI NULL,
	[RowVersion] [timestamp] NOT NULL,
 CONSTRAINT [PK_SesionesAsistencia] PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [aud].[Auditoria](
	[Id] [bigint] IDENTITY(1,1) NOT NULL,
	[UsuarioId] [uniqueidentifier] NULL,
	[Operacion] [varchar](12) COLLATE Modern_Spanish_100_CI_AI NOT NULL,
	[Entidad] [varchar](100) COLLATE Modern_Spanish_100_CI_AI NOT NULL,
	[EntidadId] [varchar](100) COLLATE Modern_Spanish_100_CI_AI NOT NULL,
	[ValoresAnteriores] [nvarchar](max) COLLATE Modern_Spanish_100_CI_AI NULL,
	[ValoresNuevos] [nvarchar](max) COLLATE Modern_Spanish_100_CI_AI NULL,
	[DireccionIp] [varchar](45) COLLATE Modern_Spanish_100_CI_AI NULL,
	[Observacion] [nvarchar](300) COLLATE Modern_Spanish_100_CI_AI NULL,
	[FechaUtc] [datetime2](3) NOT NULL,
 CONSTRAINT [PK_Auditoria] PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [aud].[EventosAcceso](
	[Id] [bigint] IDENTITY(1,1) NOT NULL,
	[UsuarioId] [uniqueidentifier] NULL,
	[CodigoIntentado] [varchar](20) COLLATE Modern_Spanish_100_CI_AI NULL,
	[Resultado] [varchar](15) COLLATE Modern_Spanish_100_CI_AI NOT NULL,
	[DireccionIp] [varchar](45) COLLATE Modern_Spanish_100_CI_AI NULL,
	[NombreEquipo] [nvarchar](100) COLLATE Modern_Spanish_100_CI_AI NULL,
	[FechaUtc] [datetime2](3) NOT NULL,
 CONSTRAINT [PK_EventosAcceso] PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [doc].[Adjuntos](
	[Id] [uniqueidentifier] NOT NULL,
	[NombreOriginal] [nvarchar](255) COLLATE Modern_Spanish_100_CI_AI NOT NULL,
	[RutaArchivo] [nvarchar](400) COLLATE Modern_Spanish_100_CI_AI NOT NULL,
	[TipoContenido] [varchar](100) COLLATE Modern_Spanish_100_CI_AI NOT NULL,
	[TamanoBytes] [int] NOT NULL,
	[HashSha256] [binary](32) NOT NULL,
	[SubidoPorUsuarioId] [uniqueidentifier] NOT NULL,
	[FechaSubidaUtc] [datetime2](3) NOT NULL,
 CONSTRAINT [PK_Adjuntos] PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [doc].[Correlativos](
	[Tipo] [varchar](12) COLLATE Modern_Spanish_100_CI_AI NOT NULL,
	[Anio] [smallint] NOT NULL,
	[UltimoNumero] [int] NOT NULL,
 CONSTRAINT [PK_Correlativos] PRIMARY KEY CLUSTERED 
(
	[Tipo] ASC,
	[Anio] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [doc].[EmisionesDocumento](
	[Id] [uniqueidentifier] NOT NULL,
	[Tipo] [varchar](12) COLLATE Modern_Spanish_100_CI_AI NOT NULL,
	[TipoActa] [varchar](20) COLLATE Modern_Spanish_100_CI_AI NULL,
	[Anio] [smallint] NOT NULL,
	[Numero] [int] NOT NULL,
	[SeccionId] [uniqueidentifier] NULL,
	[EstudianteId] [uniqueidentifier] NULL,
	[RutaArchivo] [nvarchar](400) COLLATE Modern_Spanish_100_CI_AI NOT NULL,
	[HashSha256] [binary](32) NOT NULL,
	[EmitidaPorUsuarioId] [uniqueidentifier] NOT NULL,
	[FechaEmisionUtc] [datetime2](3) NOT NULL,
	[Estado] [varchar](12) COLLATE Modern_Spanish_100_CI_AI NOT NULL,
	[ReemplazaAEmisionId] [uniqueidentifier] NULL,
	[MotivoAnulacion] [nvarchar](300) COLLATE Modern_Spanish_100_CI_AI NULL,
 CONSTRAINT [PK_EmisionesDocumento] PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
 CONSTRAINT [UQ_Emisiones_Numero] UNIQUE NONCLUSTERED 
(
	[Tipo] ASC,
	[Anio] ASC,
	[Numero] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [evl].[Evaluaciones](
	[Id] [uniqueidentifier] NOT NULL,
	[IndicadorLogroId] [uniqueidentifier] NOT NULL,
	[Orden] [tinyint] NOT NULL,
	[Nombre] [nvarchar](100) COLLATE Modern_Spanish_100_CI_AI NOT NULL,
	[PesoInterno] [decimal](5, 2) NOT NULL,
	[EsObligatoria] [bit] NOT NULL,
	[FechaPrevista] [date] NULL,
	[RowVersion] [timestamp] NOT NULL,
 CONSTRAINT [PK_Evaluaciones] PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
 CONSTRAINT [UQ_Eval_Orden] UNIQUE NONCLUSTERED 
(
	[IndicadorLogroId] ASC,
	[Orden] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [evl].[HistorialNotas](
	[Id] [bigint] IDENTITY(1,1) NOT NULL,
	[NotaId] [uniqueidentifier] NOT NULL,
	[Tipo] [varchar](13) COLLATE Modern_Spanish_100_CI_AI NOT NULL,
	[ValorAnterior] [decimal](4, 2) NULL,
	[ValorNuevo] [decimal](4, 2) NULL,
	[Motivo] [nvarchar](1000) COLLATE Modern_Spanish_100_CI_AI NULL,
	[SolicitudRectificacionId] [uniqueidentifier] NULL,
	[UsuarioId] [uniqueidentifier] NOT NULL,
	[FechaUtc] [datetime2](3) NOT NULL,
 CONSTRAINT [PK_HistorialNotas] PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [evl].[IndicadoresLogro](
	[Id] [uniqueidentifier] NOT NULL,
	[RegistroAuxiliarId] [uniqueidentifier] NOT NULL,
	[Orden] [tinyint] NOT NULL,
	[Nombre] [nvarchar](100) COLLATE Modern_Spanish_100_CI_AI NOT NULL,
	[Descripcion] [nvarchar](500) COLLATE Modern_Spanish_100_CI_AI NULL,
	[Ponderacion] [decimal](5, 2) NOT NULL,
	[RowVersion] [timestamp] NOT NULL,
 CONSTRAINT [PK_IndicadoresLogro] PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
 CONSTRAINT [UQ_IL_Orden] UNIQUE NONCLUSTERED 
(
	[RegistroAuxiliarId] ASC,
	[Orden] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [evl].[Notas](
	[Id] [uniqueidentifier] NOT NULL,
	[MatriculaId] [uniqueidentifier] NOT NULL,
	[EvaluacionId] [uniqueidentifier] NOT NULL,
	[Valor] [decimal](4, 2) NULL,
	[RegistradaPorUsuarioId] [uniqueidentifier] NULL,
	[FechaRegistroUtc] [datetime2](3) NOT NULL,
	[FechaModificacionUtc] [datetime2](3) NULL,
	[EstaPublicada] [bit] NOT NULL,
	[PublicadaUtc] [datetime2](3) NULL,
	[RowVersion] [timestamp] NOT NULL,
 CONSTRAINT [PK_Notas] PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
 CONSTRAINT [UQ_Notas] UNIQUE NONCLUSTERED 
(
	[MatriculaId] ASC,
	[EvaluacionId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [evl].[RegistrosAuxiliares](
	[Id] [uniqueidentifier] NOT NULL,
	[SeccionId] [uniqueidentifier] NOT NULL,
	[Estado] [varchar](12) COLLATE Modern_Spanish_100_CI_AI NOT NULL,
	[ConfiguradoUtc] [datetime2](3) NULL,
	[CierreSolicitadoPorUsuarioId] [uniqueidentifier] NULL,
	[CierreSolicitadoUtc] [datetime2](3) NULL,
	[CerradoPorUsuarioId] [uniqueidentifier] NULL,
	[CerradoUtc] [datetime2](3) NULL,
	[HashCierre] [binary](32) NULL,
	[PoliticasCierreJson] [nvarchar](max) COLLATE Modern_Spanish_100_CI_AI NULL,
	[ReabiertoPorUsuarioId] [uniqueidentifier] NULL,
	[ReabiertoUtc] [datetime2](3) NULL,
	[MotivoReapertura] [nvarchar](500) COLLATE Modern_Spanish_100_CI_AI NULL,
	[RowVersion] [timestamp] NOT NULL,
 CONSTRAINT [PK_RegistrosAuxiliares] PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
 CONSTRAINT [UQ_RegAux_Seccion] UNIQUE NONCLUSTERED 
(
	[SeccionId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [evl].[ResultadosUnidad](
	[Id] [uniqueidentifier] NOT NULL,
	[MatriculaId] [uniqueidentifier] NOT NULL,
	[PromedioPonderado] [decimal](9, 6) NULL,
	[NotaFinal] [decimal](4, 2) NULL,
	[PorcentajeInasistencia] [decimal](7, 4) NULL,
	[EstadoDpi] [varchar](12) COLLATE Modern_Spanish_100_CI_AI NOT NULL,
	[Situacion] [varchar](12) COLLATE Modern_Spanish_100_CI_AI NOT NULL,
	[CalculadoUtc] [datetime2](3) NOT NULL,
	[RowVersion] [timestamp] NOT NULL,
 CONSTRAINT [PK_ResultadosUnidad] PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
 CONSTRAINT [UQ_Resultados_Matricula] UNIQUE NONCLUSTERED 
(
	[MatriculaId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [evl].[SolicitudesRectificacion](
	[Id] [uniqueidentifier] NOT NULL,
	[NotaId] [uniqueidentifier] NOT NULL,
	[SolicitadaPorUsuarioId] [uniqueidentifier] NOT NULL,
	[ValorPropuesto] [decimal](4, 2) NOT NULL,
	[Motivo] [nvarchar](1000) COLLATE Modern_Spanish_100_CI_AI NOT NULL,
	[AdjuntoId] [uniqueidentifier] NULL,
	[Estado] [varchar](12) COLLATE Modern_Spanish_100_CI_AI NOT NULL,
	[FechaSolicitudUtc] [datetime2](3) NOT NULL,
	[RevisadaPorUsuarioId] [uniqueidentifier] NULL,
	[SegundoRevisorUsuarioId] [uniqueidentifier] NULL,
	[FechaResolucionUtc] [datetime2](3) NULL,
	[MotivoResolucion] [nvarchar](1000) COLLATE Modern_Spanish_100_CI_AI NULL,
	[RowVersion] [timestamp] NOT NULL,
 CONSTRAINT [PK_SolicitudesRectificacion] PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [seg].[FotosPerfil](
	[Id] [uniqueidentifier] NOT NULL,
	[PersonaId] [uniqueidentifier] NOT NULL,
	[RutaArchivo] [nvarchar](400) COLLATE Modern_Spanish_100_CI_AI NOT NULL,
	[RutaMiniatura] [nvarchar](400) COLLATE Modern_Spanish_100_CI_AI NOT NULL,
	[TipoContenido] [varchar](30) COLLATE Modern_Spanish_100_CI_AI NOT NULL,
	[TamanoBytes] [int] NOT NULL,
	[HashSha256] [binary](32) NOT NULL,
	[EsVigente] [bit] NOT NULL,
	[SubidaUtc] [datetime2](3) NOT NULL,
	[RetiradaUtc] [datetime2](3) NULL,
	[RetiradaPorUsuarioId] [uniqueidentifier] NULL,
	[MotivoRetiro] [nvarchar](300) COLLATE Modern_Spanish_100_CI_AI NULL,
 CONSTRAINT [PK_FotosPerfil] PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [seg].[Permisos](
	[Id] [uniqueidentifier] NOT NULL,
	[Clave] [varchar](60) COLLATE Modern_Spanish_100_CI_AI NOT NULL,
	[Modulo] [varchar](30) COLLATE Modern_Spanish_100_CI_AI NOT NULL,
	[Descripcion] [nvarchar](200) COLLATE Modern_Spanish_100_CI_AI NOT NULL,
 CONSTRAINT [PK_Permisos] PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
 CONSTRAINT [UQ_Permisos_Clave] UNIQUE NONCLUSTERED 
(
	[Clave] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [seg].[Personas](
	[Id] [uniqueidentifier] NOT NULL,
	[TipoDocumento] [varchar](3) COLLATE Modern_Spanish_100_CI_AI NOT NULL,
	[NumeroDocumento] [varchar](20) COLLATE Modern_Spanish_100_CI_AI NOT NULL,
	[Nombres] [nvarchar](100) COLLATE Modern_Spanish_100_CI_AI NOT NULL,
	[Apellidos] [nvarchar](100) COLLATE Modern_Spanish_100_CI_AI NOT NULL,
	[FechaNacimiento] [date] NULL,
	[Telefono] [varchar](20) COLLATE Modern_Spanish_100_CI_AI NULL,
	[CorreoPersonal] [nvarchar](150) COLLATE Modern_Spanish_100_CI_AI NULL,
	[EstaActivo] [bit] NOT NULL,
	[FechaCreacionUtc] [datetime2](3) NOT NULL,
	[FechaModificacionUtc] [datetime2](3) NULL,
	[RowVersion] [timestamp] NOT NULL,
 CONSTRAINT [PK_Personas] PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
 CONSTRAINT [UQ_Personas_Documento] UNIQUE NONCLUSTERED 
(
	[TipoDocumento] ASC,
	[NumeroDocumento] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [seg].[Roles](
	[Id] [uniqueidentifier] NOT NULL,
	[Nombre] [nvarchar](50) COLLATE Modern_Spanish_100_CI_AI NOT NULL,
	[Descripcion] [nvarchar](200) COLLATE Modern_Spanish_100_CI_AI NULL,
	[EsDelSistema] [bit] NOT NULL,
 CONSTRAINT [PK_Roles] PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
 CONSTRAINT [UQ_Roles_Nombre] UNIQUE NONCLUSTERED 
(
	[Nombre] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [seg].[RolesPermisos](
	[RolId] [uniqueidentifier] NOT NULL,
	[PermisoId] [uniqueidentifier] NOT NULL,
 CONSTRAINT [PK_RolesPermisos] PRIMARY KEY CLUSTERED 
(
	[RolId] ASC,
	[PermisoId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [seg].[Sesiones](
	[Id] [uniqueidentifier] NOT NULL,
	[UsuarioId] [uniqueidentifier] NOT NULL,
	[TokenHash] [binary](32) NOT NULL,
	[CreadaUtc] [datetime2](3) NOT NULL,
	[ExpiraUtc] [datetime2](3) NOT NULL,
	[RevocadaUtc] [datetime2](3) NULL,
	[ReemplazadaPorId] [uniqueidentifier] NULL,
	[DireccionIp] [varchar](45) COLLATE Modern_Spanish_100_CI_AI NULL,
	[NombreEquipo] [nvarchar](100) COLLATE Modern_Spanish_100_CI_AI NULL,
 CONSTRAINT [PK_Sesiones] PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
 CONSTRAINT [UQ_Sesiones_TokenHash] UNIQUE NONCLUSTERED 
(
	[TokenHash] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [seg].[SolicitudesCorreccionDatos](
	[Id] [uniqueidentifier] NOT NULL,
	[PersonaId] [uniqueidentifier] NOT NULL,
	[Campo] [varchar](40) COLLATE Modern_Spanish_100_CI_AI NOT NULL,
	[ValorSolicitado] [nvarchar](300) COLLATE Modern_Spanish_100_CI_AI NOT NULL,
	[Motivo] [nvarchar](500) COLLATE Modern_Spanish_100_CI_AI NOT NULL,
	[Estado] [varchar](12) COLLATE Modern_Spanish_100_CI_AI NOT NULL,
	[FechaSolicitudUtc] [datetime2](3) NOT NULL,
	[ResueltaPorUsuarioId] [uniqueidentifier] NULL,
	[FechaResolucionUtc] [datetime2](3) NULL,
	[MotivoResolucion] [nvarchar](500) COLLATE Modern_Spanish_100_CI_AI NULL,
	[RowVersion] [timestamp] NOT NULL,
 CONSTRAINT [PK_SolicitudesCorreccion] PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [seg].[TokensRecuperacion](
	[Id] [uniqueidentifier] NOT NULL,
	[UsuarioId] [uniqueidentifier] NOT NULL,
	[TokenHash] [binary](32) NOT NULL,
	[TokenSalt] [binary](32) NOT NULL,
	[CreadoUtc] [datetime2](3) NOT NULL,
	[ExpiraUtc] [datetime2](3) NOT NULL,
	[Intentos] [tinyint] NOT NULL,
	[VerificadoUtc] [datetime2](3) NULL,
	[UsadoUtc] [datetime2](3) NULL,
 CONSTRAINT [PK_TokensRecuperacion] PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [seg].[Usuarios](
	[Id] [uniqueidentifier] NOT NULL,
	[PersonaId] [uniqueidentifier] NOT NULL,
	[CodigoInstitucional] [varchar](20) COLLATE Modern_Spanish_100_CI_AI NOT NULL,
	[CorreoInstitucional] [nvarchar](150) COLLATE Modern_Spanish_100_CI_AI NULL,
	[PasswordHash] [varbinary](64) NOT NULL,
	[PasswordSalt] [varbinary](64) NOT NULL,
	[PasswordAlgoritmo] [varchar](30) COLLATE Modern_Spanish_100_CI_AI NOT NULL,
	[PasswordIteraciones] [int] NOT NULL,
	[RequiereCambioPassword] [bit] NOT NULL,
	[PasswordCambiadaUtc] [datetime2](3) NULL,
	[IntentosFallidos] [tinyint] NOT NULL,
	[BloqueadoHastaUtc] [datetime2](3) NULL,
	[UltimoAccesoUtc] [datetime2](3) NULL,
	[EstaActivo] [bit] NOT NULL,
	[FechaCreacionUtc] [datetime2](3) NOT NULL,
	[FechaModificacionUtc] [datetime2](3) NULL,
	[RowVersion] [timestamp] NOT NULL,
 CONSTRAINT [PK_Usuarios] PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
 CONSTRAINT [UQ_Usuarios_Codigo] UNIQUE NONCLUSTERED 
(
	[CodigoInstitucional] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
 CONSTRAINT [UQ_Usuarios_Persona] UNIQUE NONCLUSTERED 
(
	[PersonaId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [seg].[UsuariosRoles](
	[UsuarioId] [uniqueidentifier] NOT NULL,
	[RolId] [uniqueidentifier] NOT NULL,
	[AsignadoPorUsuarioId] [uniqueidentifier] NULL,
	[FechaAsignacionUtc] [datetime2](3) NOT NULL,
 CONSTRAINT [PK_UsuariosRoles] PRIMARY KEY CLUSTERED 
(
	[UsuarioId] ASC,
	[RolId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [sis].[ColaCorreos](
	[Id] [uniqueidentifier] NOT NULL,
	[NotificacionId] [uniqueidentifier] NULL,
	[Destinatario] [nvarchar](150) COLLATE Modern_Spanish_100_CI_AI NOT NULL,
	[Asunto] [nvarchar](200) COLLATE Modern_Spanish_100_CI_AI NOT NULL,
	[Cuerpo] [nvarchar](max) COLLATE Modern_Spanish_100_CI_AI NOT NULL,
	[Estado] [varchar](10) COLLATE Modern_Spanish_100_CI_AI NOT NULL,
	[Intentos] [tinyint] NOT NULL,
	[ProximoIntentoUtc] [datetime2](3) NOT NULL,
	[UltimoError] [nvarchar](500) COLLATE Modern_Spanish_100_CI_AI NULL,
	[CreadaUtc] [datetime2](3) NOT NULL,
	[EnviadoUtc] [datetime2](3) NULL,
 CONSTRAINT [PK_ColaCorreos] PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [sis].[Notificaciones](
	[Id] [uniqueidentifier] NOT NULL,
	[UsuarioId] [uniqueidentifier] NOT NULL,
	[Tipo] [varchar](40) COLLATE Modern_Spanish_100_CI_AI NOT NULL,
	[Titulo] [nvarchar](150) COLLATE Modern_Spanish_100_CI_AI NOT NULL,
	[Mensaje] [nvarchar](500) COLLATE Modern_Spanish_100_CI_AI NOT NULL,
	[EntidadTipo] [varchar](50) COLLATE Modern_Spanish_100_CI_AI NULL,
	[EntidadId] [uniqueidentifier] NULL,
	[EsLeida] [bit] NOT NULL,
	[LeidaUtc] [datetime2](3) NULL,
	[CreadaUtc] [datetime2](3) NOT NULL,
 CONSTRAINT [PK_Notificaciones] PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [sis].[Politicas](
	[Id] [uniqueidentifier] NOT NULL,
	[Clave] [varchar](60) COLLATE Modern_Spanish_100_CI_AI NOT NULL,
	[Valor] [nvarchar](200) COLLATE Modern_Spanish_100_CI_AI NOT NULL,
	[TipoDato] [varchar](10) COLLATE Modern_Spanish_100_CI_AI NOT NULL,
	[Descripcion] [nvarchar](300) COLLATE Modern_Spanish_100_CI_AI NOT NULL,
	[DecisionId] [varchar](6) COLLATE Modern_Spanish_100_CI_AI NULL,
	[EsProvisional] [bit] NOT NULL,
	[VigenteDesde] [datetime2](3) NOT NULL,
	[ModificadaPorUsuarioId] [uniqueidentifier] NULL,
	[FechaCreacionUtc] [datetime2](3) NOT NULL,
 CONSTRAINT [PK_Politicas] PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
 CONSTRAINT [UQ_Politicas_Version] UNIQUE NONCLUSTERED 
(
	[Clave] ASC,
	[VigenteDesde] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [sis].[PreferenciasNotificacion](
	[UsuarioId] [uniqueidentifier] NOT NULL,
	[RecibirCorreo] [bit] NOT NULL,
	[AlertasAsistencia] [bit] NOT NULL,
	[NotasPublicadas] [bit] NOT NULL,
	[Solicitudes] [bit] NOT NULL,
 CONSTRAINT [PK_PrefNotif] PRIMARY KEY CLUSTERED 
(
	[UsuarioId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [sis].[RegistroRespaldos](
	[Id] [uniqueidentifier] NOT NULL,
	[Tipo] [varchar](12) COLLATE Modern_Spanish_100_CI_AI NOT NULL,
	[Origen] [varchar](12) COLLATE Modern_Spanish_100_CI_AI NOT NULL,
	[InicioUtc] [datetime2](3) NOT NULL,
	[FinUtc] [datetime2](3) NULL,
	[Resultado] [varchar](10) COLLATE Modern_Spanish_100_CI_AI NOT NULL,
	[RutaArchivo] [nvarchar](400) COLLATE Modern_Spanish_100_CI_AI NULL,
	[TamanoBytes] [bigint] NULL,
	[HashSha256] [binary](32) NULL,
	[Error] [nvarchar](1000) COLLATE Modern_Spanish_100_CI_AI NULL,
	[EjecutadoPorUsuarioId] [uniqueidentifier] NULL,
 CONSTRAINT [PK_RegistroRespaldos] PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [sis].[VerificacionesRestauracion](
	[Id] [uniqueidentifier] NOT NULL,
	[RespaldoId] [uniqueidentifier] NOT NULL,
	[InicioUtc] [datetime2](3) NOT NULL,
	[FinUtc] [datetime2](3) NULL,
	[Resultado] [varchar](10) COLLATE Modern_Spanish_100_CI_AI NOT NULL,
	[DetalleChecks] [nvarchar](max) COLLATE Modern_Spanish_100_CI_AI NULL,
	[Error] [nvarchar](1000) COLLATE Modern_Spanish_100_CI_AI NULL,
 CONSTRAINT [PK_VerifRestauracion] PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
 ) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [sis].[Institucion](
	[Codigo] [varchar](20) COLLATE Modern_Spanish_100_CI_AI NOT NULL,
	[Nombre] [nvarchar](200) COLLATE Modern_Spanish_100_CI_AI NOT NULL,
	[Direccion] [nvarchar](300) COLLATE Modern_Spanish_100_CI_AI NOT NULL,
	[Telefono] [nvarchar](100) COLLATE Modern_Spanish_100_CI_AI NOT NULL,
	[Correo] [nvarchar](150) COLLATE Modern_Spanish_100_CI_AI NOT NULL,
	[FechaRegistroUtc] [datetime2](3) NOT NULL CONSTRAINT [DF_Institucion_FechaRegistroUtc] DEFAULT (sysutcdatetime()),
	[FechaModificacionUtc] [datetime2](3) NULL,
 CONSTRAINT [PK_Institucion] PRIMARY KEY CLUSTERED
 (
	[Codigo] ASC
 )WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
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
CREATE NONCLUSTERED INDEX [IX_Asig_AsignadaPorUsuario] ON [aca].[AsignacionesDocentes]
(
	[AsignadaPorUsuarioId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Asig_Docente] ON [aca].[AsignacionesDocentes]
(
	[DocenteId] ASC
)
WHERE ([FechaFin] IS NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
CREATE UNIQUE NONCLUSTERED INDEX [UX_Asig_Vigente] ON [aca].[AsignacionesDocentes]
(
	[SeccionId] ASC
)
WHERE ([FechaFin] IS NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON

GO
CREATE UNIQUE NONCLUSTERED INDEX [UX_Estudiantes_CodigoEstudiante] ON [aca].[Estudiantes]
(
	[CodigoEstudiante] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Matriculas_Seccion] ON [aca].[Matriculas]
(
	[SeccionId] ASC
)
INCLUDE([EstudianteId],[Estado]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON

GO
CREATE UNIQUE NONCLUSTERED INDEX [UX_Programas_Codigo] ON [aca].[Programas]
(
	[Codigo] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Secciones_Periodo] ON [aca].[Secciones]
(
	[PeriodoId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Asistencias_Matricula] ON [asi].[Asistencias]
(
	[MatriculaId] ASC
)
INCLUDE([SesionId],[Estado]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
CREATE UNIQUE NONCLUSTERED INDEX [UX_Justif_Vigente] ON [asi].[JustificacionesInasistencia]
(
	[AsistenciaId] ASC
)
WHERE ([Estado] IN ('Pendiente', 'Aprobada'))
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON

GO
CREATE NONCLUSTERED INDEX [IX_SesionesAsist_Seccion] ON [asi].[SesionesAsistencia]
(
	[SeccionId] ASC,
	[EstadoRegistro] ASC,
	[Fecha] ASC
)
INCLUDE([HorasAcademicas],[Anulada]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON

GO
CREATE NONCLUSTERED INDEX [IX_Auditoria_Entidad] ON [aud].[Auditoria]
(
	[Entidad] ASC,
	[EntidadId] ASC,
	[FechaUtc] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Auditoria_Usuario] ON [aud].[Auditoria]
(
	[UsuarioId] ASC,
	[FechaUtc] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_EventosAcceso_Usuario] ON [aud].[EventosAcceso]
(
	[UsuarioId] ASC,
	[FechaUtc] DESC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Emisiones_Estudiante] ON [doc].[EmisionesDocumento]
(
	[EstudianteId] ASC
)
WHERE ([EstudianteId] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Emisiones_Seccion] ON [doc].[EmisionesDocumento]
(
	[SeccionId] ASC
)
WHERE ([SeccionId] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_HistNotas_Nota] ON [evl].[HistorialNotas]
(
	[NotaId] ASC,
	[FechaUtc] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_HistorialNotas_Usuario] ON [evl].[HistorialNotas]
(
	[UsuarioId] ASC,
	[FechaUtc] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Notas_Evaluacion] ON [evl].[Notas]
(
	[EvaluacionId] ASC
)
INCLUDE([MatriculaId],[Valor]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Notas_RegistradaPorUsuario] ON [evl].[Notas]
(
	[RegistradaPorUsuarioId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
CREATE UNIQUE NONCLUSTERED INDEX [UX_SolRect_Abierta] ON [evl].[SolicitudesRectificacion]
(
	[NotaId] ASC
)
WHERE ([Estado] IN ('Pendiente', 'EnRevision'))
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
CREATE UNIQUE NONCLUSTERED INDEX [UX_FotosPerfil_Vigente] ON [seg].[FotosPerfil]
(
	[PersonaId] ASC
)
WHERE ([EsVigente]=(1))
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Sesiones_Usuario] ON [seg].[Sesiones]
(
	[UsuarioId] ASC,
	[CreadaUtc] DESC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_TokensRecuperacion_Usuario_Creado] ON [seg].[TokensRecuperacion]
(
	[UsuarioId] ASC,
	[CreadoUtc] DESC
)
INCLUDE([ExpiraUtc],[UsadoUtc],[Intentos]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON

GO
CREATE UNIQUE NONCLUSTERED INDEX [UX_Usuarios_CodigoInstitucional] ON [seg].[Usuarios]
(
	[CodigoInstitucional] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON

GO
CREATE UNIQUE NONCLUSTERED INDEX [UX_Usuarios_Correo] ON [seg].[Usuarios]
(
	[CorreoInstitucional] ASC
)
WHERE ([CorreoInstitucional] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Cola_Pendientes] ON [sis].[ColaCorreos]
(
	[ProximoIntentoUtc] ASC
)
WHERE ([Estado]='Pendiente')
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON

GO
CREATE NONCLUSTERED INDEX [IX_ColaCorreos_Pendientes] ON [sis].[ColaCorreos]
(
	[Estado] ASC,
	[ProximoIntentoUtc] ASC
)
INCLUDE([Intentos],[CreadaUtc]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Notif_Usuario] ON [sis].[Notificaciones]
(
	[UsuarioId] ASC,
	[EsLeida] ASC,
	[CreadaUtc] DESC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
ALTER TABLE [aca].[AsignacionesDocentes] ADD  DEFAULT (newsequentialid()) FOR [Id]
GO
ALTER TABLE [aca].[AsignacionesDocentes] ADD  DEFAULT (sysutcdatetime()) FOR [FechaCreacionUtc]
GO
ALTER TABLE [aca].[Docentes] ADD  DEFAULT (newsequentialid()) FOR [Id]
GO
ALTER TABLE [aca].[Docentes] ADD  DEFAULT ((1)) FOR [EstaActivo]
GO
ALTER TABLE [aca].[Estudiantes] ADD  DEFAULT (newsequentialid()) FOR [Id]
GO
ALTER TABLE [aca].[Estudiantes] ADD  DEFAULT ('Activo') FOR [Estado]
GO
ALTER TABLE [aca].[Matriculas] ADD  DEFAULT (newsequentialid()) FOR [Id]
GO
ALTER TABLE [aca].[Matriculas] ADD  DEFAULT ('Activa') FOR [Estado]
GO
ALTER TABLE [aca].[Matriculas] ADD  DEFAULT (sysutcdatetime()) FOR [FechaMatriculaUtc]
GO
ALTER TABLE [aca].[ModulosFormativos] ADD  DEFAULT (newsequentialid()) FOR [Id]
GO
ALTER TABLE [aca].[ModulosFormativos] ADD  DEFAULT ((1)) FOR [Orden]
GO
ALTER TABLE [aca].[ModulosFormativos] ADD  DEFAULT ((1)) FOR [EstaActivo]
GO
ALTER TABLE [aca].[MovimientosMatricula] ADD  DEFAULT (newsequentialid()) FOR [Id]
GO
ALTER TABLE [aca].[MovimientosMatricula] ADD  DEFAULT (sysutcdatetime()) FOR [FechaCreacionUtc]
GO
ALTER TABLE [aca].[Periodos] ADD  DEFAULT (newsequentialid()) FOR [Id]
GO
ALTER TABLE [aca].[Periodos] ADD  DEFAULT ('Planificado') FOR [Estado]
GO
ALTER TABLE [aca].[Programas] ADD  DEFAULT (newsequentialid()) FOR [Id]
GO
ALTER TABLE [aca].[Programas] ADD  DEFAULT ((1)) FOR [EstaActivo]
GO
ALTER TABLE [aca].[Secciones] ADD  DEFAULT (newsequentialid()) FOR [Id]
GO
ALTER TABLE [aca].[Secciones] ADD  DEFAULT ('A') FOR [Codigo]
GO
ALTER TABLE [aca].[Secciones] ADD  DEFAULT ((1)) FOR [EstaActiva]
GO
ALTER TABLE [aca].[UnidadesDidacticas] ADD  DEFAULT (newsequentialid()) FOR [Id]
GO
ALTER TABLE [aca].[UnidadesDidacticas] ADD  DEFAULT ((1)) FOR [EstaActiva]
GO
ALTER TABLE [asi].[Asistencias] ADD  DEFAULT (newsequentialid()) FOR [Id]
GO
ALTER TABLE [asi].[Asistencias] ADD  DEFAULT (sysutcdatetime()) FOR [FechaRegistroUtc]
GO
ALTER TABLE [asi].[JustificacionesInasistencia] ADD  DEFAULT (newsequentialid()) FOR [Id]
GO
ALTER TABLE [asi].[JustificacionesInasistencia] ADD  DEFAULT ('Pendiente') FOR [Estado]
GO
ALTER TABLE [asi].[JustificacionesInasistencia] ADD  DEFAULT (sysutcdatetime()) FOR [FechaSolicitudUtc]
GO
ALTER TABLE [asi].[SesionesAsistencia] ADD  DEFAULT (newsequentialid()) FOR [Id]
GO
ALTER TABLE [asi].[SesionesAsistencia] ADD  DEFAULT ('Pendiente') FOR [EstadoRegistro]
GO
ALTER TABLE [asi].[SesionesAsistencia] ADD  DEFAULT ((0)) FOR [Anulada]
GO
ALTER TABLE [aud].[Auditoria] ADD  DEFAULT (sysutcdatetime()) FOR [FechaUtc]
GO
ALTER TABLE [aud].[EventosAcceso] ADD  DEFAULT (sysutcdatetime()) FOR [FechaUtc]
GO
ALTER TABLE [doc].[Adjuntos] ADD  DEFAULT (newsequentialid()) FOR [Id]
GO
ALTER TABLE [doc].[Adjuntos] ADD  DEFAULT (sysutcdatetime()) FOR [FechaSubidaUtc]
GO
ALTER TABLE [doc].[Correlativos] ADD  DEFAULT ((0)) FOR [UltimoNumero]
GO
ALTER TABLE [doc].[EmisionesDocumento] ADD  DEFAULT (newsequentialid()) FOR [Id]
GO
ALTER TABLE [doc].[EmisionesDocumento] ADD  DEFAULT (sysutcdatetime()) FOR [FechaEmisionUtc]
GO
ALTER TABLE [doc].[EmisionesDocumento] ADD  DEFAULT ('Vigente') FOR [Estado]
GO
ALTER TABLE [evl].[Evaluaciones] ADD  DEFAULT (newsequentialid()) FOR [Id]
GO
ALTER TABLE [evl].[Evaluaciones] ADD  DEFAULT ((1)) FOR [EsObligatoria]
GO
ALTER TABLE [evl].[HistorialNotas] ADD  DEFAULT (sysutcdatetime()) FOR [FechaUtc]
GO
ALTER TABLE [evl].[IndicadoresLogro] ADD  DEFAULT (newsequentialid()) FOR [Id]
GO
ALTER TABLE [evl].[Notas] ADD  DEFAULT (newsequentialid()) FOR [Id]
GO
ALTER TABLE [evl].[Notas] ADD  DEFAULT (sysutcdatetime()) FOR [FechaRegistroUtc]
GO
ALTER TABLE [evl].[Notas] ADD  DEFAULT ((0)) FOR [EstaPublicada]
GO
ALTER TABLE [evl].[RegistrosAuxiliares] ADD  DEFAULT (newsequentialid()) FOR [Id]
GO
ALTER TABLE [evl].[RegistrosAuxiliares] ADD  DEFAULT ('Borrador') FOR [Estado]
GO
ALTER TABLE [evl].[ResultadosUnidad] ADD  DEFAULT (newsequentialid()) FOR [Id]
GO
ALTER TABLE [evl].[ResultadosUnidad] ADD  DEFAULT ('Ninguno') FOR [EstadoDpi]
GO
ALTER TABLE [evl].[ResultadosUnidad] ADD  DEFAULT ('Pendiente') FOR [Situacion]
GO
ALTER TABLE [evl].[ResultadosUnidad] ADD  DEFAULT (sysutcdatetime()) FOR [CalculadoUtc]
GO
ALTER TABLE [evl].[SolicitudesRectificacion] ADD  DEFAULT (newsequentialid()) FOR [Id]
GO
ALTER TABLE [evl].[SolicitudesRectificacion] ADD  DEFAULT ('Pendiente') FOR [Estado]
GO
ALTER TABLE [evl].[SolicitudesRectificacion] ADD  DEFAULT (sysutcdatetime()) FOR [FechaSolicitudUtc]
GO
ALTER TABLE [seg].[FotosPerfil] ADD  DEFAULT (newsequentialid()) FOR [Id]
GO
ALTER TABLE [seg].[FotosPerfil] ADD  DEFAULT ((1)) FOR [EsVigente]
GO
ALTER TABLE [seg].[FotosPerfil] ADD  DEFAULT (sysutcdatetime()) FOR [SubidaUtc]
GO
ALTER TABLE [seg].[Permisos] ADD  DEFAULT (newsequentialid()) FOR [Id]
GO
ALTER TABLE [seg].[Personas] ADD  DEFAULT (newsequentialid()) FOR [Id]
GO
ALTER TABLE [seg].[Personas] ADD  DEFAULT ('DNI') FOR [TipoDocumento]
GO
ALTER TABLE [seg].[Personas] ADD  DEFAULT ((1)) FOR [EstaActivo]
GO
ALTER TABLE [seg].[Personas] ADD  DEFAULT (sysutcdatetime()) FOR [FechaCreacionUtc]
GO
ALTER TABLE [seg].[Roles] ADD  DEFAULT (newsequentialid()) FOR [Id]
GO
ALTER TABLE [seg].[Roles] ADD  DEFAULT ((0)) FOR [EsDelSistema]
GO
ALTER TABLE [seg].[Sesiones] ADD  DEFAULT (newsequentialid()) FOR [Id]
GO
ALTER TABLE [seg].[Sesiones] ADD  DEFAULT (sysutcdatetime()) FOR [CreadaUtc]
GO
ALTER TABLE [seg].[SolicitudesCorreccionDatos] ADD  DEFAULT (newsequentialid()) FOR [Id]
GO
ALTER TABLE [seg].[SolicitudesCorreccionDatos] ADD  DEFAULT ('Pendiente') FOR [Estado]
GO
ALTER TABLE [seg].[SolicitudesCorreccionDatos] ADD  DEFAULT (sysutcdatetime()) FOR [FechaSolicitudUtc]
GO
ALTER TABLE [seg].[TokensRecuperacion] ADD  CONSTRAINT [DF_TokensRecuperacion_Intentos]  DEFAULT ((0)) FOR [Intentos]
GO
ALTER TABLE [seg].[Usuarios] ADD  DEFAULT (newsequentialid()) FOR [Id]
GO
ALTER TABLE [seg].[Usuarios] ADD  DEFAULT ('PBKDF2-HMAC-SHA256') FOR [PasswordAlgoritmo]
GO
ALTER TABLE [seg].[Usuarios] ADD  DEFAULT ((600000)) FOR [PasswordIteraciones]
GO
ALTER TABLE [seg].[Usuarios] ADD  DEFAULT ((1)) FOR [RequiereCambioPassword]
GO
ALTER TABLE [seg].[Usuarios] ADD  DEFAULT ((0)) FOR [IntentosFallidos]
GO
ALTER TABLE [seg].[Usuarios] ADD  DEFAULT ((1)) FOR [EstaActivo]
GO
ALTER TABLE [seg].[Usuarios] ADD  DEFAULT (sysutcdatetime()) FOR [FechaCreacionUtc]
GO
ALTER TABLE [seg].[UsuariosRoles] ADD  DEFAULT (sysutcdatetime()) FOR [FechaAsignacionUtc]
GO
ALTER TABLE [sis].[ColaCorreos] ADD  DEFAULT (newsequentialid()) FOR [Id]
GO
ALTER TABLE [sis].[ColaCorreos] ADD  DEFAULT ('Pendiente') FOR [Estado]
GO
ALTER TABLE [sis].[ColaCorreos] ADD  DEFAULT ((0)) FOR [Intentos]
GO
ALTER TABLE [sis].[ColaCorreos] ADD  DEFAULT (sysutcdatetime()) FOR [ProximoIntentoUtc]
GO
ALTER TABLE [sis].[ColaCorreos] ADD  DEFAULT (sysutcdatetime()) FOR [CreadaUtc]
GO
ALTER TABLE [sis].[Notificaciones] ADD  DEFAULT (newsequentialid()) FOR [Id]
GO
ALTER TABLE [sis].[Notificaciones] ADD  DEFAULT ((0)) FOR [EsLeida]
GO
ALTER TABLE [sis].[Notificaciones] ADD  DEFAULT (sysutcdatetime()) FOR [CreadaUtc]
GO
ALTER TABLE [sis].[Politicas] ADD  DEFAULT (newsequentialid()) FOR [Id]
GO
ALTER TABLE [sis].[Politicas] ADD  DEFAULT ((1)) FOR [EsProvisional]
GO
ALTER TABLE [sis].[Politicas] ADD  DEFAULT (sysutcdatetime()) FOR [FechaCreacionUtc]
GO
ALTER TABLE [sis].[PreferenciasNotificacion] ADD  DEFAULT ((0)) FOR [RecibirCorreo]
GO
ALTER TABLE [sis].[PreferenciasNotificacion] ADD  DEFAULT ((1)) FOR [AlertasAsistencia]
GO
ALTER TABLE [sis].[PreferenciasNotificacion] ADD  DEFAULT ((1)) FOR [NotasPublicadas]
GO
ALTER TABLE [sis].[PreferenciasNotificacion] ADD  DEFAULT ((1)) FOR [Solicitudes]
GO
ALTER TABLE [sis].[RegistroRespaldos] ADD  DEFAULT (newsequentialid()) FOR [Id]
GO
ALTER TABLE [sis].[VerificacionesRestauracion] ADD  DEFAULT (newsequentialid()) FOR [Id]
GO
ALTER TABLE [aca].[AsignacionesDocentes]  WITH CHECK ADD  CONSTRAINT [CK_Asig_Fechas] CHECK  (([FechaFin] IS NULL OR [FechaFin]>=[FechaInicio]))
GO
ALTER TABLE [aca].[AsignacionesDocentes] CHECK CONSTRAINT [CK_Asig_Fechas]
GO
ALTER TABLE [aca].[Estudiantes]  WITH CHECK ADD  CONSTRAINT [CK_Estudiantes_Estado] CHECK  (([Estado]='Egresado' OR [Estado]='Retirado' OR [Estado]='Activo'))
GO
ALTER TABLE [aca].[Estudiantes] CHECK CONSTRAINT [CK_Estudiantes_Estado]
GO
ALTER TABLE [aca].[Matriculas]  WITH CHECK ADD  CONSTRAINT [CK_Matriculas_Estado] CHECK  (([Estado]='Reincorporada' OR [Estado]='Retirada' OR [Estado]='Activa'))
GO
ALTER TABLE [aca].[Matriculas] CHECK CONSTRAINT [CK_Matriculas_Estado]
GO
ALTER TABLE [aca].[MovimientosMatricula]  WITH CHECK ADD  CONSTRAINT [CK_MovMat_Tipo] CHECK  (([Tipo]='Reincorporacion' OR [Tipo]='Retiro'))
GO
ALTER TABLE [aca].[MovimientosMatricula] CHECK CONSTRAINT [CK_MovMat_Tipo]
GO
ALTER TABLE [aca].[Periodos]  WITH CHECK ADD  CONSTRAINT [CK_Periodos_Estado] CHECK  (([Estado]='Cerrado' OR [Estado]='EnEvaluacion' OR [Estado]='Abierto' OR [Estado]='Planificado'))
GO
ALTER TABLE [aca].[Periodos] CHECK CONSTRAINT [CK_Periodos_Estado]
GO
ALTER TABLE [aca].[Periodos]  WITH CHECK ADD  CONSTRAINT [CK_Periodos_Fechas] CHECK  (([FechaFin]>[FechaInicio]))
GO
ALTER TABLE [aca].[Periodos] CHECK CONSTRAINT [CK_Periodos_Fechas]
GO
ALTER TABLE [aca].[Secciones]  WITH CHECK ADD  CONSTRAINT [CK_Secciones_Cupo] CHECK  (([CupoMaximo]>(0)))
GO
ALTER TABLE [aca].[Secciones] CHECK CONSTRAINT [CK_Secciones_Cupo]
GO
ALTER TABLE [aca].[UnidadesDidacticas]  WITH CHECK ADD  CONSTRAINT [CK_UD_Creditos] CHECK  (([Creditos]>(0)))
GO
ALTER TABLE [aca].[UnidadesDidacticas] CHECK CONSTRAINT [CK_UD_Creditos]
GO
ALTER TABLE [aca].[UnidadesDidacticas]  WITH CHECK ADD  CONSTRAINT [CK_UD_Horas] CHECK  (([HorasTotales]>(0)))
GO
ALTER TABLE [aca].[UnidadesDidacticas] CHECK CONSTRAINT [CK_UD_Horas]
GO
ALTER TABLE [asi].[Asistencias]  WITH CHECK ADD  CONSTRAINT [CK_Asistencias_Estado] CHECK  (([Estado]='Justificada' OR [Estado]='Tardanza' OR [Estado]='Falta' OR [Estado]='Presente'))
GO
ALTER TABLE [asi].[Asistencias] CHECK CONSTRAINT [CK_Asistencias_Estado]
GO
ALTER TABLE [asi].[JustificacionesInasistencia]  WITH CHECK ADD  CONSTRAINT [CK_Justif_Estado] CHECK  (([Estado]='Rechazada' OR [Estado]='Aprobada' OR [Estado]='Pendiente'))
GO
ALTER TABLE [asi].[JustificacionesInasistencia] CHECK CONSTRAINT [CK_Justif_Estado]
GO
ALTER TABLE [asi].[JustificacionesInasistencia]  WITH CHECK ADD  CONSTRAINT [CK_Justif_Resolucion] CHECK  (([Estado]='Pendiente' OR [FechaResolucionUtc] IS NOT NULL AND [ResueltaPorUsuarioId] IS NOT NULL))
GO
ALTER TABLE [asi].[JustificacionesInasistencia] CHECK CONSTRAINT [CK_Justif_Resolucion]
GO
ALTER TABLE [asi].[SesionesAsistencia]  WITH CHECK ADD  CONSTRAINT [CK_SesionesAsist_Anulacion] CHECK  (([Anulada]=(0) OR [MotivoAnulacion] IS NOT NULL))
GO
ALTER TABLE [asi].[SesionesAsistencia] CHECK CONSTRAINT [CK_SesionesAsist_Anulacion]
GO
ALTER TABLE [asi].[SesionesAsistencia]  WITH CHECK ADD  CONSTRAINT [CK_SesionesAsist_Estado] CHECK  (([EstadoRegistro]='Cerrada' OR [EstadoRegistro]='EnRegistro' OR [EstadoRegistro]='Pendiente'))
GO
ALTER TABLE [asi].[SesionesAsistencia] CHECK CONSTRAINT [CK_SesionesAsist_Estado]
GO
ALTER TABLE [asi].[SesionesAsistencia]  WITH CHECK ADD  CONSTRAINT [CK_SesionesAsist_Horas] CHECK  (([HorasAcademicas]>(0)))
GO
ALTER TABLE [asi].[SesionesAsistencia] CHECK CONSTRAINT [CK_SesionesAsist_Horas]
GO
ALTER TABLE [aud].[Auditoria]  WITH CHECK ADD  CONSTRAINT [CK_Auditoria_JsonAnt] CHECK  (([ValoresAnteriores] IS NULL OR isjson([ValoresAnteriores])=(1)))
GO
ALTER TABLE [aud].[Auditoria] CHECK CONSTRAINT [CK_Auditoria_JsonAnt]
GO
ALTER TABLE [aud].[Auditoria]  WITH CHECK ADD  CONSTRAINT [CK_Auditoria_JsonNue] CHECK  (([ValoresNuevos] IS NULL OR isjson([ValoresNuevos])=(1)))
GO
ALTER TABLE [aud].[Auditoria] CHECK CONSTRAINT [CK_Auditoria_JsonNue]
GO
ALTER TABLE [aud].[Auditoria]  WITH CHECK ADD  CONSTRAINT [CK_Auditoria_Operacion] CHECK  (([Operacion]='EVENTO' OR [Operacion]='SOFTDELETE' OR [Operacion]='DELETE' OR [Operacion]='UPDATE' OR [Operacion]='INSERT'))
GO
ALTER TABLE [aud].[Auditoria] CHECK CONSTRAINT [CK_Auditoria_Operacion]
GO
ALTER TABLE [aud].[EventosAcceso]  WITH CHECK ADD  CONSTRAINT [CK_EventosAcceso_Resultado] CHECK  (([Resultado]='CambioPassword' OR [Resultado]='CierreSesion' OR [Resultado]='Bloqueado' OR [Resultado]='Fallo' OR [Resultado]='Exito'))
GO
ALTER TABLE [aud].[EventosAcceso] CHECK CONSTRAINT [CK_EventosAcceso_Resultado]
GO
ALTER TABLE [doc].[Adjuntos]  WITH CHECK ADD  CONSTRAINT [CK_Adjuntos_Tamano] CHECK  (([TamanoBytes]>(0)))
GO
ALTER TABLE [doc].[Adjuntos] CHECK CONSTRAINT [CK_Adjuntos_Tamano]
GO
ALTER TABLE [doc].[Correlativos]  WITH CHECK ADD  CONSTRAINT [CK_Correlativos_Numero] CHECK  (([UltimoNumero]>=(0)))
GO
ALTER TABLE [doc].[Correlativos] CHECK CONSTRAINT [CK_Correlativos_Numero]
GO
ALTER TABLE [doc].[Correlativos]  WITH CHECK ADD  CONSTRAINT [CK_Correlativos_Tipo] CHECK  (([Tipo]='Certificado' OR [Tipo]='Acta'))
GO
ALTER TABLE [doc].[Correlativos] CHECK CONSTRAINT [CK_Correlativos_Tipo]
GO
ALTER TABLE [doc].[EmisionesDocumento]  WITH CHECK ADD  CONSTRAINT [CK_Emisiones_Destino] CHECK  (([Tipo]='Acta' AND [SeccionId] IS NOT NULL AND [EstudianteId] IS NULL OR [Tipo]='Certificado' AND [EstudianteId] IS NOT NULL AND [SeccionId] IS NULL))
GO
ALTER TABLE [doc].[EmisionesDocumento] CHECK CONSTRAINT [CK_Emisiones_Destino]
GO
ALTER TABLE [doc].[EmisionesDocumento]  WITH CHECK ADD  CONSTRAINT [CK_Emisiones_Estado] CHECK  (([Estado]='Anulada' OR [Estado]='Reemplazada' OR [Estado]='Vigente'))
GO
ALTER TABLE [doc].[EmisionesDocumento] CHECK CONSTRAINT [CK_Emisiones_Estado]
GO
ALTER TABLE [doc].[EmisionesDocumento]  WITH CHECK ADD  CONSTRAINT [CK_Emisiones_Numero] CHECK  (([Anio]>=(2000) AND [Numero]>(0)))
GO
ALTER TABLE [doc].[EmisionesDocumento] CHECK CONSTRAINT [CK_Emisiones_Numero]
GO
ALTER TABLE [doc].[EmisionesDocumento]  WITH CHECK ADD  CONSTRAINT [CK_Emisiones_Tipo] CHECK  (([Tipo]='Certificado' OR [Tipo]='Acta'))
GO
ALTER TABLE [doc].[EmisionesDocumento] CHECK CONSTRAINT [CK_Emisiones_Tipo]
GO
ALTER TABLE [evl].[Evaluaciones]  WITH CHECK ADD  CONSTRAINT [CK_Eval_Peso] CHECK  (([PesoInterno]>(0) AND [PesoInterno]<=(100)))
GO
ALTER TABLE [evl].[Evaluaciones] CHECK CONSTRAINT [CK_Eval_Peso]
GO
ALTER TABLE [evl].[HistorialNotas]  WITH CHECK ADD  CONSTRAINT [CK_HistNotas_Motivo] CHECK  (([Tipo]<>'Subsanacion' OR [Motivo] IS NOT NULL))
GO
ALTER TABLE [evl].[HistorialNotas] CHECK CONSTRAINT [CK_HistNotas_Motivo]
GO
ALTER TABLE [evl].[HistorialNotas]  WITH CHECK ADD  CONSTRAINT [CK_HistNotas_Tipo] CHECK  (([Tipo]='Subsanacion' OR [Tipo]='Modificacion' OR [Tipo]='Registro'))
GO
ALTER TABLE [evl].[HistorialNotas] CHECK CONSTRAINT [CK_HistNotas_Tipo]
GO
ALTER TABLE [evl].[IndicadoresLogro]  WITH CHECK ADD  CONSTRAINT [CK_IL_Ponderacion] CHECK  (([Ponderacion]>(0) AND [Ponderacion]<=(100)))
GO
ALTER TABLE [evl].[IndicadoresLogro] CHECK CONSTRAINT [CK_IL_Ponderacion]
GO
ALTER TABLE [evl].[Notas]  WITH CHECK ADD  CONSTRAINT [CK_Notas_Publicacion] CHECK  (([EstaPublicada]=(0) AND [PublicadaUtc] IS NULL OR [EstaPublicada]=(1) AND [Valor] IS NOT NULL AND [PublicadaUtc] IS NOT NULL))
GO
ALTER TABLE [evl].[Notas] CHECK CONSTRAINT [CK_Notas_Publicacion]
GO
ALTER TABLE [evl].[Notas]  WITH CHECK ADD  CONSTRAINT [CK_Notas_Rango] CHECK  (([Valor] IS NULL OR [Valor]>=(0) AND [Valor]<=(20)))
GO
ALTER TABLE [evl].[Notas] CHECK CONSTRAINT [CK_Notas_Rango]
GO
ALTER TABLE [evl].[RegistrosAuxiliares]  WITH CHECK ADD  CONSTRAINT [CK_RegAux_Cierre] CHECK  (([Estado]<>'Cerrado' OR [CerradoPorUsuarioId] IS NOT NULL AND [CerradoUtc] IS NOT NULL AND [HashCierre] IS NOT NULL))
GO
ALTER TABLE [evl].[RegistrosAuxiliares] CHECK CONSTRAINT [CK_RegAux_Cierre]
GO
ALTER TABLE [evl].[RegistrosAuxiliares]  WITH CHECK ADD  CONSTRAINT [CK_RegAux_Estado] CHECK  (([Estado]='Reabierto' OR [Estado]='Cerrado' OR [Estado]='EnRegistro' OR [Estado]='Configurado' OR [Estado]='Borrador'))
GO
ALTER TABLE [evl].[RegistrosAuxiliares] CHECK CONSTRAINT [CK_RegAux_Estado]
GO
ALTER TABLE [evl].[RegistrosAuxiliares]  WITH CHECK ADD  CONSTRAINT [CK_RegAux_PoliticasJson] CHECK  (([PoliticasCierreJson] IS NULL OR isjson([PoliticasCierreJson])=(1)))
GO
ALTER TABLE [evl].[RegistrosAuxiliares] CHECK CONSTRAINT [CK_RegAux_PoliticasJson]
GO
ALTER TABLE [evl].[ResultadosUnidad]  WITH CHECK ADD  CONSTRAINT [CK_Resultados_Dpi] CHECK  (([EstadoDpi]='Confirmado' OR [EstadoDpi]='Provisional' OR [EstadoDpi]='Ninguno'))
GO
ALTER TABLE [evl].[ResultadosUnidad] CHECK CONSTRAINT [CK_Resultados_Dpi]
GO
ALTER TABLE [evl].[ResultadosUnidad]  WITH CHECK ADD  CONSTRAINT [CK_Resultados_NotaFinal] CHECK  (([NotaFinal] IS NULL OR [NotaFinal]>=(0) AND [NotaFinal]<=(20)))
GO
ALTER TABLE [evl].[ResultadosUnidad] CHECK CONSTRAINT [CK_Resultados_NotaFinal]
GO
ALTER TABLE [evl].[ResultadosUnidad]  WITH CHECK ADD  CONSTRAINT [CK_Resultados_Situacion] CHECK  (([Situacion]='DPI' OR [Situacion]='Desaprobado' OR [Situacion]='Aprobado' OR [Situacion]='Pendiente'))
GO
ALTER TABLE [evl].[ResultadosUnidad] CHECK CONSTRAINT [CK_Resultados_Situacion]
GO
ALTER TABLE [evl].[SolicitudesRectificacion]  WITH CHECK ADD  CONSTRAINT [CK_SolRect_Estado] CHECK  (([Estado]='Rechazada' OR [Estado]='Aprobada' OR [Estado]='EnRevision' OR [Estado]='Pendiente'))
GO
ALTER TABLE [evl].[SolicitudesRectificacion] CHECK CONSTRAINT [CK_SolRect_Estado]
GO
ALTER TABLE [evl].[SolicitudesRectificacion]  WITH CHECK ADD  CONSTRAINT [CK_SolRect_Motivo] CHECK  ((len(ltrim(rtrim([Motivo])))>=(20)))
GO
ALTER TABLE [evl].[SolicitudesRectificacion] CHECK CONSTRAINT [CK_SolRect_Motivo]
GO
ALTER TABLE [evl].[SolicitudesRectificacion]  WITH CHECK ADD  CONSTRAINT [CK_SolRect_Resolucion] CHECK  ((NOT ([Estado]='Rechazada' OR [Estado]='Aprobada') OR [FechaResolucionUtc] IS NOT NULL AND [RevisadaPorUsuarioId] IS NOT NULL))
GO
ALTER TABLE [evl].[SolicitudesRectificacion] CHECK CONSTRAINT [CK_SolRect_Resolucion]
GO
ALTER TABLE [evl].[SolicitudesRectificacion]  WITH CHECK ADD  CONSTRAINT [CK_SolRect_Valor] CHECK  (([ValorPropuesto]>=(0) AND [ValorPropuesto]<=(20)))
GO
ALTER TABLE [evl].[SolicitudesRectificacion] CHECK CONSTRAINT [CK_SolRect_Valor]
GO
ALTER TABLE [seg].[FotosPerfil]  WITH CHECK ADD  CONSTRAINT [CK_FotosPerfil_Retiro] CHECK  (([EsVigente]=(1) OR [RetiradaUtc] IS NOT NULL))
GO
ALTER TABLE [seg].[FotosPerfil] CHECK CONSTRAINT [CK_FotosPerfil_Retiro]
GO
ALTER TABLE [seg].[FotosPerfil]  WITH CHECK ADD  CONSTRAINT [CK_FotosPerfil_Tamano] CHECK  (([TamanoBytes]>(0)))
GO
ALTER TABLE [seg].[FotosPerfil] CHECK CONSTRAINT [CK_FotosPerfil_Tamano]
GO
ALTER TABLE [seg].[FotosPerfil]  WITH CHECK ADD  CONSTRAINT [CK_FotosPerfil_Tipo] CHECK  (([TipoContenido]='image/webp' OR [TipoContenido]='image/png' OR [TipoContenido]='image/jpeg'))
GO
ALTER TABLE [seg].[FotosPerfil] CHECK CONSTRAINT [CK_FotosPerfil_Tipo]
GO
ALTER TABLE [seg].[Personas]  WITH CHECK ADD  CONSTRAINT [CK_Personas_FormatoDni] CHECK  (([TipoDocumento]<>'DNI' OR len([NumeroDocumento])=(8) AND NOT [NumeroDocumento] like '%[^0-9]%'))
GO
ALTER TABLE [seg].[Personas] CHECK CONSTRAINT [CK_Personas_FormatoDni]
GO
ALTER TABLE [seg].[Personas]  WITH CHECK ADD  CONSTRAINT [CK_Personas_TipoDocumento] CHECK  (([TipoDocumento]='OTR' OR [TipoDocumento]='CPP' OR [TipoDocumento]='PAS' OR [TipoDocumento]='CE' OR [TipoDocumento]='DNI'))
GO
ALTER TABLE [seg].[Personas] CHECK CONSTRAINT [CK_Personas_TipoDocumento]
GO
ALTER TABLE [seg].[Sesiones]  WITH CHECK ADD  CONSTRAINT [CK_Sesiones_Vigencia] CHECK  (([ExpiraUtc]>[CreadaUtc]))
GO
ALTER TABLE [seg].[Sesiones] CHECK CONSTRAINT [CK_Sesiones_Vigencia]
GO
ALTER TABLE [seg].[SolicitudesCorreccionDatos]  WITH CHECK ADD  CONSTRAINT [CK_SolCorreccion_Estado] CHECK  (([Estado]='Rechazada' OR [Estado]='Aprobada' OR [Estado]='Pendiente'))
GO
ALTER TABLE [seg].[SolicitudesCorreccionDatos] CHECK CONSTRAINT [CK_SolCorreccion_Estado]
GO
ALTER TABLE [seg].[TokensRecuperacion]  WITH CHECK ADD  CONSTRAINT [CK_TokensRecuperacion_Intentos] CHECK  (([Intentos]<=(5)))
GO
ALTER TABLE [seg].[TokensRecuperacion] CHECK CONSTRAINT [CK_TokensRecuperacion_Intentos]
GO
ALTER TABLE [seg].[TokensRecuperacion]  WITH CHECK ADD  CONSTRAINT [CK_TokensRecuperacion_Vigencia] CHECK  (([ExpiraUtc]>[CreadoUtc]))
GO
ALTER TABLE [seg].[TokensRecuperacion] CHECK CONSTRAINT [CK_TokensRecuperacion_Vigencia]
GO
ALTER TABLE [seg].[Usuarios]  WITH CHECK ADD  CONSTRAINT [CK_Usuarios_Algoritmo] CHECK  (([PasswordAlgoritmo]='SHA2-256-UTF8-SALT' OR [PasswordAlgoritmo]='SHA2-256' OR [PasswordAlgoritmo]='PBKDF2-HMAC-SHA256'))
GO
ALTER TABLE [seg].[Usuarios] CHECK CONSTRAINT [CK_Usuarios_Algoritmo]
GO
ALTER TABLE [seg].[Usuarios]  WITH CHECK ADD  CONSTRAINT [CK_Usuarios_Iteraciones] CHECK  (([PasswordIteraciones]>=(100000)))
GO
ALTER TABLE [seg].[Usuarios] CHECK CONSTRAINT [CK_Usuarios_Iteraciones]
GO
ALTER TABLE [sis].[ColaCorreos]  WITH CHECK ADD  CONSTRAINT [CK_Cola_Estado] CHECK  (([Estado]='Fallido' OR [Estado]='Enviado' OR [Estado]='Pendiente'))
GO
ALTER TABLE [sis].[ColaCorreos] CHECK CONSTRAINT [CK_Cola_Estado]
GO
ALTER TABLE [sis].[Politicas]  WITH CHECK ADD  CONSTRAINT [CK_Politicas_Porcentajes] CHECK  ((NOT ([Clave]='Asistencia_AlertaAvisoPorcentaje' OR [Clave]='Asistencia_AlertaCriticaPorcentaje' OR [Clave]='Asistencia_DpiPorcentaje') OR TRY_CAST([Valor] AS [decimal](18,4)) IS NOT NULL AND (TRY_CAST([Valor] AS [decimal](18,4))>=(0) AND TRY_CAST([Valor] AS [decimal](18,4))<=(100))))
GO
ALTER TABLE [sis].[Politicas] CHECK CONSTRAINT [CK_Politicas_Porcentajes]
GO
ALTER TABLE [sis].[Politicas]  WITH CHECK ADD  CONSTRAINT [CK_Politicas_TardanzasPositivas] CHECK  (([Clave]<>'Asistencia_TardanzasPorFalta' OR TRY_CAST([Valor] AS [decimal](18,4)) IS NOT NULL AND TRY_CAST([Valor] AS [decimal](18,4))>(0)))
GO
ALTER TABLE [sis].[Politicas] CHECK CONSTRAINT [CK_Politicas_TardanzasPositivas]
GO
ALTER TABLE [sis].[Politicas]  WITH CHECK ADD  CONSTRAINT [CK_Politicas_Tipo] CHECK  (([TipoDato]='Booleano' OR [TipoDato]='Texto' OR [TipoDato]='Decimal' OR [TipoDato]='Entero'))
GO
ALTER TABLE [sis].[Politicas] CHECK CONSTRAINT [CK_Politicas_Tipo]
GO
ALTER TABLE [sis].[Politicas]  WITH CHECK ADD  CONSTRAINT [CK_Politicas_ValorSegunTipo] CHECK  (([TipoDato]='Entero' AND TRY_CAST([Valor] AS [int]) IS NOT NULL OR [TipoDato]='Decimal' AND TRY_CAST([Valor] AS [decimal](18,4)) IS NOT NULL OR [TipoDato]='Booleano' AND ([Valor]=N'1' OR [Valor]=N'0') OR [TipoDato]='Texto'))
GO
ALTER TABLE [sis].[Politicas] CHECK CONSTRAINT [CK_Politicas_ValorSegunTipo]
GO
ALTER TABLE [sis].[RegistroRespaldos]  WITH CHECK ADD  CONSTRAINT [CK_Resp_Origen] CHECK  (([Origen]='Manual' OR [Origen]='Programado'))
GO
ALTER TABLE [sis].[RegistroRespaldos] CHECK CONSTRAINT [CK_Resp_Origen]
GO
ALTER TABLE [sis].[RegistroRespaldos]  WITH CHECK ADD  CONSTRAINT [CK_Resp_Resultado] CHECK  (([Resultado]='Fallido' OR [Resultado]='Exitoso' OR [Resultado]='EnCurso'))
GO
ALTER TABLE [sis].[RegistroRespaldos] CHECK CONSTRAINT [CK_Resp_Resultado]
GO
ALTER TABLE [sis].[RegistroRespaldos]  WITH CHECK ADD  CONSTRAINT [CK_Resp_Tipo] CHECK  (([Tipo]='Log' OR [Tipo]='Diferencial' OR [Tipo]='Completo'))
GO
ALTER TABLE [sis].[RegistroRespaldos] CHECK CONSTRAINT [CK_Resp_Tipo]
GO
ALTER TABLE [sis].[VerificacionesRestauracion]  WITH CHECK ADD  CONSTRAINT [CK_Verif_Json] CHECK  (([DetalleChecks] IS NULL OR isjson([DetalleChecks])=(1)))
GO
ALTER TABLE [sis].[VerificacionesRestauracion] CHECK CONSTRAINT [CK_Verif_Json]
GO
ALTER TABLE [sis].[VerificacionesRestauracion]  WITH CHECK ADD  CONSTRAINT [CK_Verif_Resultado] CHECK  (([Resultado]='Fallido' OR [Resultado]='Exitoso' OR [Resultado]='EnCurso'))
GO
ALTER TABLE [sis].[VerificacionesRestauracion] CHECK CONSTRAINT [CK_Verif_Resultado]
GO
ALTER TABLE [aca].[AsignacionesDocentes]  WITH CHECK ADD  CONSTRAINT [FK_Asig_AsignadaPor] FOREIGN KEY([AsignadaPorUsuarioId])
REFERENCES [seg].[Usuarios] ([Id])
GO
ALTER TABLE [aca].[AsignacionesDocentes] CHECK CONSTRAINT [FK_Asig_AsignadaPor]
GO
ALTER TABLE [aca].[AsignacionesDocentes]  WITH CHECK ADD  CONSTRAINT [FK_Asig_Docentes] FOREIGN KEY([DocenteId])
REFERENCES [aca].[Docentes] ([Id])
GO
ALTER TABLE [aca].[AsignacionesDocentes] CHECK CONSTRAINT [FK_Asig_Docentes]
GO
ALTER TABLE [aca].[AsignacionesDocentes]  WITH CHECK ADD  CONSTRAINT [FK_Asig_Secciones] FOREIGN KEY([SeccionId])
REFERENCES [aca].[Secciones] ([Id])
GO
ALTER TABLE [aca].[AsignacionesDocentes] CHECK CONSTRAINT [FK_Asig_Secciones]
GO
ALTER TABLE [aca].[Docentes]  WITH CHECK ADD  CONSTRAINT [FK_Docentes_Personas] FOREIGN KEY([PersonaId])
REFERENCES [seg].[Personas] ([Id])
GO
ALTER TABLE [aca].[Docentes] CHECK CONSTRAINT [FK_Docentes_Personas]
GO
ALTER TABLE [aca].[Estudiantes]  WITH CHECK ADD  CONSTRAINT [FK_Estudiantes_Personas] FOREIGN KEY([PersonaId])
REFERENCES [seg].[Personas] ([Id])
GO
ALTER TABLE [aca].[Estudiantes] CHECK CONSTRAINT [FK_Estudiantes_Personas]
GO
ALTER TABLE [aca].[Estudiantes]  WITH CHECK ADD  CONSTRAINT [FK_Estudiantes_Programas] FOREIGN KEY([ProgramaId])
REFERENCES [aca].[Programas] ([Id])
GO
ALTER TABLE [aca].[Estudiantes] CHECK CONSTRAINT [FK_Estudiantes_Programas]
GO
ALTER TABLE [aca].[Matriculas]  WITH CHECK ADD  CONSTRAINT [FK_Matriculas_Estudiantes] FOREIGN KEY([EstudianteId])
REFERENCES [aca].[Estudiantes] ([Id])
GO
ALTER TABLE [aca].[Matriculas] CHECK CONSTRAINT [FK_Matriculas_Estudiantes]
GO
ALTER TABLE [aca].[Matriculas]  WITH CHECK ADD  CONSTRAINT [FK_Matriculas_Secciones] FOREIGN KEY([SeccionId])
REFERENCES [aca].[Secciones] ([Id])
GO
ALTER TABLE [aca].[Matriculas] CHECK CONSTRAINT [FK_Matriculas_Secciones]
GO
ALTER TABLE [aca].[ModulosFormativos]  WITH CHECK ADD  CONSTRAINT [FK_Modulos_Programas] FOREIGN KEY([ProgramaId])
REFERENCES [aca].[Programas] ([Id])
GO
ALTER TABLE [aca].[ModulosFormativos] CHECK CONSTRAINT [FK_Modulos_Programas]
GO
ALTER TABLE [aca].[MovimientosMatricula]  WITH CHECK ADD  CONSTRAINT [FK_MovMat_Matriculas] FOREIGN KEY([MatriculaId])
REFERENCES [aca].[Matriculas] ([Id])
GO
ALTER TABLE [aca].[MovimientosMatricula] CHECK CONSTRAINT [FK_MovMat_Matriculas]
GO
ALTER TABLE [aca].[MovimientosMatricula]  WITH CHECK ADD  CONSTRAINT [FK_MovMat_Usuarios] FOREIGN KEY([RegistradoPorUsuarioId])
REFERENCES [seg].[Usuarios] ([Id])
GO
ALTER TABLE [aca].[MovimientosMatricula] CHECK CONSTRAINT [FK_MovMat_Usuarios]
GO
ALTER TABLE [aca].[Secciones]  WITH CHECK ADD  CONSTRAINT [FK_Secciones_Periodos] FOREIGN KEY([PeriodoId])
REFERENCES [aca].[Periodos] ([Id])
GO
ALTER TABLE [aca].[Secciones] CHECK CONSTRAINT [FK_Secciones_Periodos]
GO
ALTER TABLE [aca].[Secciones]  WITH CHECK ADD  CONSTRAINT [FK_Secciones_UD] FOREIGN KEY([UnidadDidacticaId])
REFERENCES [aca].[UnidadesDidacticas] ([Id])
GO
ALTER TABLE [aca].[Secciones] CHECK CONSTRAINT [FK_Secciones_UD]
GO
ALTER TABLE [aca].[UnidadesDidacticas]  WITH CHECK ADD  CONSTRAINT [FK_UD_Modulos] FOREIGN KEY([ModuloFormativoId])
REFERENCES [aca].[ModulosFormativos] ([Id])
GO
ALTER TABLE [aca].[UnidadesDidacticas] CHECK CONSTRAINT [FK_UD_Modulos]
GO
ALTER TABLE [asi].[Asistencias]  WITH CHECK ADD  CONSTRAINT [FK_Asistencias_Matriculas] FOREIGN KEY([MatriculaId])
REFERENCES [aca].[Matriculas] ([Id])
GO
ALTER TABLE [asi].[Asistencias] CHECK CONSTRAINT [FK_Asistencias_Matriculas]
GO
ALTER TABLE [asi].[Asistencias]  WITH CHECK ADD  CONSTRAINT [FK_Asistencias_RegistradaPor] FOREIGN KEY([RegistradaPorUsuarioId])
REFERENCES [seg].[Usuarios] ([Id])
GO
ALTER TABLE [asi].[Asistencias] CHECK CONSTRAINT [FK_Asistencias_RegistradaPor]
GO
ALTER TABLE [asi].[Asistencias]  WITH CHECK ADD  CONSTRAINT [FK_Asistencias_Sesiones] FOREIGN KEY([SesionId])
REFERENCES [asi].[SesionesAsistencia] ([Id])
GO
ALTER TABLE [asi].[Asistencias] CHECK CONSTRAINT [FK_Asistencias_Sesiones]
GO
ALTER TABLE [asi].[JustificacionesInasistencia]  WITH CHECK ADD  CONSTRAINT [FK_Justif_Adjuntos] FOREIGN KEY([AdjuntoId])
REFERENCES [doc].[Adjuntos] ([Id])
GO
ALTER TABLE [asi].[JustificacionesInasistencia] CHECK CONSTRAINT [FK_Justif_Adjuntos]
GO
ALTER TABLE [asi].[JustificacionesInasistencia]  WITH CHECK ADD  CONSTRAINT [FK_Justif_Asistencias] FOREIGN KEY([AsistenciaId])
REFERENCES [asi].[Asistencias] ([Id])
GO
ALTER TABLE [asi].[JustificacionesInasistencia] CHECK CONSTRAINT [FK_Justif_Asistencias]
GO
ALTER TABLE [asi].[JustificacionesInasistencia]  WITH CHECK ADD  CONSTRAINT [FK_Justif_Resolutor] FOREIGN KEY([ResueltaPorUsuarioId])
REFERENCES [seg].[Usuarios] ([Id])
GO
ALTER TABLE [asi].[JustificacionesInasistencia] CHECK CONSTRAINT [FK_Justif_Resolutor]
GO
ALTER TABLE [asi].[JustificacionesInasistencia]  WITH CHECK ADD  CONSTRAINT [FK_Justif_Solicitante] FOREIGN KEY([SolicitadaPorUsuarioId])
REFERENCES [seg].[Usuarios] ([Id])
GO
ALTER TABLE [asi].[JustificacionesInasistencia] CHECK CONSTRAINT [FK_Justif_Solicitante]
GO
ALTER TABLE [asi].[SesionesAsistencia]  WITH CHECK ADD  CONSTRAINT [FK_Sesiones_Secciones] FOREIGN KEY([SeccionId])
REFERENCES [aca].[Secciones] ([Id])
GO
ALTER TABLE [asi].[SesionesAsistencia] CHECK CONSTRAINT [FK_Sesiones_Secciones]
GO
ALTER TABLE [doc].[Adjuntos]  WITH CHECK ADD  CONSTRAINT [FK_Adjuntos_Usuarios] FOREIGN KEY([SubidoPorUsuarioId])
REFERENCES [seg].[Usuarios] ([Id])
GO
ALTER TABLE [doc].[Adjuntos] CHECK CONSTRAINT [FK_Adjuntos_Usuarios]
GO
ALTER TABLE [doc].[EmisionesDocumento]  WITH CHECK ADD  CONSTRAINT [FK_Emisiones_Estudiantes] FOREIGN KEY([EstudianteId])
REFERENCES [aca].[Estudiantes] ([Id])
GO
ALTER TABLE [doc].[EmisionesDocumento] CHECK CONSTRAINT [FK_Emisiones_Estudiantes]
GO
ALTER TABLE [doc].[EmisionesDocumento]  WITH CHECK ADD  CONSTRAINT [FK_Emisiones_Reemplaza] FOREIGN KEY([ReemplazaAEmisionId])
REFERENCES [doc].[EmisionesDocumento] ([Id])
GO
ALTER TABLE [doc].[EmisionesDocumento] CHECK CONSTRAINT [FK_Emisiones_Reemplaza]
GO
ALTER TABLE [doc].[EmisionesDocumento]  WITH CHECK ADD  CONSTRAINT [FK_Emisiones_Secciones] FOREIGN KEY([SeccionId])
REFERENCES [aca].[Secciones] ([Id])
GO
ALTER TABLE [doc].[EmisionesDocumento] CHECK CONSTRAINT [FK_Emisiones_Secciones]
GO
ALTER TABLE [doc].[EmisionesDocumento]  WITH CHECK ADD  CONSTRAINT [FK_Emisiones_Usuarios] FOREIGN KEY([EmitidaPorUsuarioId])
REFERENCES [seg].[Usuarios] ([Id])
GO
ALTER TABLE [doc].[EmisionesDocumento] CHECK CONSTRAINT [FK_Emisiones_Usuarios]
GO
ALTER TABLE [evl].[Evaluaciones]  WITH CHECK ADD  CONSTRAINT [FK_Eval_IL] FOREIGN KEY([IndicadorLogroId])
REFERENCES [evl].[IndicadoresLogro] ([Id])
GO
ALTER TABLE [evl].[Evaluaciones] CHECK CONSTRAINT [FK_Eval_IL]
GO
ALTER TABLE [evl].[HistorialNotas]  WITH CHECK ADD  CONSTRAINT [FK_HistNotas_Notas] FOREIGN KEY([NotaId])
REFERENCES [evl].[Notas] ([Id])
GO
ALTER TABLE [evl].[HistorialNotas] CHECK CONSTRAINT [FK_HistNotas_Notas]
GO
ALTER TABLE [evl].[HistorialNotas]  WITH CHECK ADD  CONSTRAINT [FK_HistNotas_Solicitud] FOREIGN KEY([SolicitudRectificacionId])
REFERENCES [evl].[SolicitudesRectificacion] ([Id])
GO
ALTER TABLE [evl].[HistorialNotas] CHECK CONSTRAINT [FK_HistNotas_Solicitud]
GO
ALTER TABLE [evl].[HistorialNotas]  WITH CHECK ADD  CONSTRAINT [FK_HistNotas_Usuarios] FOREIGN KEY([UsuarioId])
REFERENCES [seg].[Usuarios] ([Id])
GO
ALTER TABLE [evl].[HistorialNotas] CHECK CONSTRAINT [FK_HistNotas_Usuarios]
GO
ALTER TABLE [evl].[IndicadoresLogro]  WITH CHECK ADD  CONSTRAINT [FK_IL_RegAux] FOREIGN KEY([RegistroAuxiliarId])
REFERENCES [evl].[RegistrosAuxiliares] ([Id])
GO
ALTER TABLE [evl].[IndicadoresLogro] CHECK CONSTRAINT [FK_IL_RegAux]
GO
ALTER TABLE [evl].[Notas]  WITH CHECK ADD  CONSTRAINT [FK_Notas_Evaluaciones] FOREIGN KEY([EvaluacionId])
REFERENCES [evl].[Evaluaciones] ([Id])
GO
ALTER TABLE [evl].[Notas] CHECK CONSTRAINT [FK_Notas_Evaluaciones]
GO
ALTER TABLE [evl].[Notas]  WITH CHECK ADD  CONSTRAINT [FK_Notas_Matriculas] FOREIGN KEY([MatriculaId])
REFERENCES [aca].[Matriculas] ([Id])
GO
ALTER TABLE [evl].[Notas] CHECK CONSTRAINT [FK_Notas_Matriculas]
GO
ALTER TABLE [evl].[Notas]  WITH CHECK ADD  CONSTRAINT [FK_Notas_RegistradaPor] FOREIGN KEY([RegistradaPorUsuarioId])
REFERENCES [seg].[Usuarios] ([Id])
GO
ALTER TABLE [evl].[Notas] CHECK CONSTRAINT [FK_Notas_RegistradaPor]
GO
ALTER TABLE [evl].[RegistrosAuxiliares]  WITH CHECK ADD  CONSTRAINT [FK_RegAux_CerradoPor] FOREIGN KEY([CerradoPorUsuarioId])
REFERENCES [seg].[Usuarios] ([Id])
GO
ALTER TABLE [evl].[RegistrosAuxiliares] CHECK CONSTRAINT [FK_RegAux_CerradoPor]
GO
ALTER TABLE [evl].[RegistrosAuxiliares]  WITH CHECK ADD  CONSTRAINT [FK_RegAux_ReabiertoPor] FOREIGN KEY([ReabiertoPorUsuarioId])
REFERENCES [seg].[Usuarios] ([Id])
GO
ALTER TABLE [evl].[RegistrosAuxiliares] CHECK CONSTRAINT [FK_RegAux_ReabiertoPor]
GO
ALTER TABLE [evl].[RegistrosAuxiliares]  WITH CHECK ADD  CONSTRAINT [FK_RegAux_Secciones] FOREIGN KEY([SeccionId])
REFERENCES [aca].[Secciones] ([Id])
GO
ALTER TABLE [evl].[RegistrosAuxiliares] CHECK CONSTRAINT [FK_RegAux_Secciones]
GO
ALTER TABLE [evl].[RegistrosAuxiliares]  WITH CHECK ADD  CONSTRAINT [FK_RegAux_SolicitaCierre] FOREIGN KEY([CierreSolicitadoPorUsuarioId])
REFERENCES [seg].[Usuarios] ([Id])
GO
ALTER TABLE [evl].[RegistrosAuxiliares] CHECK CONSTRAINT [FK_RegAux_SolicitaCierre]
GO
ALTER TABLE [evl].[ResultadosUnidad]  WITH CHECK ADD  CONSTRAINT [FK_Resultados_Matriculas] FOREIGN KEY([MatriculaId])
REFERENCES [aca].[Matriculas] ([Id])
GO
ALTER TABLE [evl].[ResultadosUnidad] CHECK CONSTRAINT [FK_Resultados_Matriculas]
GO
ALTER TABLE [evl].[SolicitudesRectificacion]  WITH CHECK ADD  CONSTRAINT [FK_SolRect_Adjuntos] FOREIGN KEY([AdjuntoId])
REFERENCES [doc].[Adjuntos] ([Id])
GO
ALTER TABLE [evl].[SolicitudesRectificacion] CHECK CONSTRAINT [FK_SolRect_Adjuntos]
GO
ALTER TABLE [evl].[SolicitudesRectificacion]  WITH CHECK ADD  CONSTRAINT [FK_SolRect_Notas] FOREIGN KEY([NotaId])
REFERENCES [evl].[Notas] ([Id])
GO
ALTER TABLE [evl].[SolicitudesRectificacion] CHECK CONSTRAINT [FK_SolRect_Notas]
GO
ALTER TABLE [evl].[SolicitudesRectificacion]  WITH CHECK ADD  CONSTRAINT [FK_SolRect_Revisor] FOREIGN KEY([RevisadaPorUsuarioId])
REFERENCES [seg].[Usuarios] ([Id])
GO
ALTER TABLE [evl].[SolicitudesRectificacion] CHECK CONSTRAINT [FK_SolRect_Revisor]
GO
ALTER TABLE [evl].[SolicitudesRectificacion]  WITH CHECK ADD  CONSTRAINT [FK_SolRect_Revisor2] FOREIGN KEY([SegundoRevisorUsuarioId])
REFERENCES [seg].[Usuarios] ([Id])
GO
ALTER TABLE [evl].[SolicitudesRectificacion] CHECK CONSTRAINT [FK_SolRect_Revisor2]
GO
ALTER TABLE [evl].[SolicitudesRectificacion]  WITH CHECK ADD  CONSTRAINT [FK_SolRect_Solicitante] FOREIGN KEY([SolicitadaPorUsuarioId])
REFERENCES [seg].[Usuarios] ([Id])
GO
ALTER TABLE [evl].[SolicitudesRectificacion] CHECK CONSTRAINT [FK_SolRect_Solicitante]
GO
ALTER TABLE [seg].[FotosPerfil]  WITH CHECK ADD  CONSTRAINT [FK_FotosPerfil_Personas] FOREIGN KEY([PersonaId])
REFERENCES [seg].[Personas] ([Id])
GO
ALTER TABLE [seg].[FotosPerfil] CHECK CONSTRAINT [FK_FotosPerfil_Personas]
GO
ALTER TABLE [seg].[FotosPerfil]  WITH CHECK ADD  CONSTRAINT [FK_FotosPerfil_RetiradaPor] FOREIGN KEY([RetiradaPorUsuarioId])
REFERENCES [seg].[Usuarios] ([Id])
GO
ALTER TABLE [seg].[FotosPerfil] CHECK CONSTRAINT [FK_FotosPerfil_RetiradaPor]
GO
ALTER TABLE [seg].[RolesPermisos]  WITH CHECK ADD  CONSTRAINT [FK_RolesPermisos_Permisos] FOREIGN KEY([PermisoId])
REFERENCES [seg].[Permisos] ([Id])
GO
ALTER TABLE [seg].[RolesPermisos] CHECK CONSTRAINT [FK_RolesPermisos_Permisos]
GO
ALTER TABLE [seg].[RolesPermisos]  WITH CHECK ADD  CONSTRAINT [FK_RolesPermisos_Roles] FOREIGN KEY([RolId])
REFERENCES [seg].[Roles] ([Id])
GO
ALTER TABLE [seg].[RolesPermisos] CHECK CONSTRAINT [FK_RolesPermisos_Roles]
GO
ALTER TABLE [seg].[Sesiones]  WITH CHECK ADD  CONSTRAINT [FK_Sesiones_Reemplazo] FOREIGN KEY([ReemplazadaPorId])
REFERENCES [seg].[Sesiones] ([Id])
GO
ALTER TABLE [seg].[Sesiones] CHECK CONSTRAINT [FK_Sesiones_Reemplazo]
GO
ALTER TABLE [seg].[Sesiones]  WITH CHECK ADD  CONSTRAINT [FK_Sesiones_Usuarios] FOREIGN KEY([UsuarioId])
REFERENCES [seg].[Usuarios] ([Id])
GO
ALTER TABLE [seg].[Sesiones] CHECK CONSTRAINT [FK_Sesiones_Usuarios]
GO
ALTER TABLE [seg].[SolicitudesCorreccionDatos]  WITH CHECK ADD  CONSTRAINT [FK_SolCorreccion_Personas] FOREIGN KEY([PersonaId])
REFERENCES [seg].[Personas] ([Id])
GO
ALTER TABLE [seg].[SolicitudesCorreccionDatos] CHECK CONSTRAINT [FK_SolCorreccion_Personas]
GO
ALTER TABLE [seg].[SolicitudesCorreccionDatos]  WITH CHECK ADD  CONSTRAINT [FK_SolCorreccion_ResueltaPor] FOREIGN KEY([ResueltaPorUsuarioId])
REFERENCES [seg].[Usuarios] ([Id])
GO
ALTER TABLE [seg].[SolicitudesCorreccionDatos] CHECK CONSTRAINT [FK_SolCorreccion_ResueltaPor]
GO
ALTER TABLE [seg].[TokensRecuperacion]  WITH CHECK ADD  CONSTRAINT [FK_TokensRecuperacion_Usuarios] FOREIGN KEY([UsuarioId])
REFERENCES [seg].[Usuarios] ([Id])
GO
ALTER TABLE [seg].[TokensRecuperacion] CHECK CONSTRAINT [FK_TokensRecuperacion_Usuarios]
GO
ALTER TABLE [seg].[Usuarios]  WITH CHECK ADD  CONSTRAINT [FK_Usuarios_Personas] FOREIGN KEY([PersonaId])
REFERENCES [seg].[Personas] ([Id])
GO
ALTER TABLE [seg].[Usuarios] CHECK CONSTRAINT [FK_Usuarios_Personas]
GO
ALTER TABLE [seg].[UsuariosRoles]  WITH CHECK ADD  CONSTRAINT [FK_UsuariosRoles_AsignadoPor] FOREIGN KEY([AsignadoPorUsuarioId])
REFERENCES [seg].[Usuarios] ([Id])
GO
ALTER TABLE [seg].[UsuariosRoles] CHECK CONSTRAINT [FK_UsuariosRoles_AsignadoPor]
GO
ALTER TABLE [seg].[UsuariosRoles]  WITH CHECK ADD  CONSTRAINT [FK_UsuariosRoles_Roles] FOREIGN KEY([RolId])
REFERENCES [seg].[Roles] ([Id])
GO
ALTER TABLE [seg].[UsuariosRoles] CHECK CONSTRAINT [FK_UsuariosRoles_Roles]
GO
ALTER TABLE [seg].[UsuariosRoles]  WITH CHECK ADD  CONSTRAINT [FK_UsuariosRoles_Usuarios] FOREIGN KEY([UsuarioId])
REFERENCES [seg].[Usuarios] ([Id])
GO
ALTER TABLE [seg].[UsuariosRoles] CHECK CONSTRAINT [FK_UsuariosRoles_Usuarios]
GO
ALTER TABLE [sis].[ColaCorreos]  WITH CHECK ADD  CONSTRAINT [FK_Cola_Notif] FOREIGN KEY([NotificacionId])
REFERENCES [sis].[Notificaciones] ([Id])
GO
ALTER TABLE [sis].[ColaCorreos] CHECK CONSTRAINT [FK_Cola_Notif]
GO
ALTER TABLE [sis].[Notificaciones]  WITH CHECK ADD  CONSTRAINT [FK_Notif_Usuarios] FOREIGN KEY([UsuarioId])
REFERENCES [seg].[Usuarios] ([Id])
GO
ALTER TABLE [sis].[Notificaciones] CHECK CONSTRAINT [FK_Notif_Usuarios]
GO
ALTER TABLE [sis].[Politicas]  WITH CHECK ADD  CONSTRAINT [FK_Politicas_Usuarios] FOREIGN KEY([ModificadaPorUsuarioId])
REFERENCES [seg].[Usuarios] ([Id])
GO
ALTER TABLE [sis].[Politicas] CHECK CONSTRAINT [FK_Politicas_Usuarios]
GO
ALTER TABLE [sis].[PreferenciasNotificacion]  WITH CHECK ADD  CONSTRAINT [FK_PrefNotif_Usuarios] FOREIGN KEY([UsuarioId])
REFERENCES [seg].[Usuarios] ([Id])
GO
ALTER TABLE [sis].[PreferenciasNotificacion] CHECK CONSTRAINT [FK_PrefNotif_Usuarios]
GO
ALTER TABLE [sis].[RegistroRespaldos]  WITH CHECK ADD  CONSTRAINT [FK_Resp_Usuarios] FOREIGN KEY([EjecutadoPorUsuarioId])
REFERENCES [seg].[Usuarios] ([Id])
GO
ALTER TABLE [sis].[RegistroRespaldos] CHECK CONSTRAINT [FK_Resp_Usuarios]
GO
ALTER TABLE [sis].[VerificacionesRestauracion]  WITH CHECK ADD  CONSTRAINT [FK_Verif_Respaldos] FOREIGN KEY([RespaldoId])
REFERENCES [sis].[RegistroRespaldos] ([Id])
GO
ALTER TABLE [sis].[VerificacionesRestauracion] CHECK CONSTRAINT [FK_Verif_Respaldos]
GO
ALTER TABLE [aca].[AsignacionesDocentes] NOCHECK CONSTRAINT ALL;
GO
ALTER TABLE [aca].[Docentes] NOCHECK CONSTRAINT ALL;
GO
ALTER TABLE [aca].[Estudiantes] NOCHECK CONSTRAINT ALL;
GO
ALTER TABLE [aca].[Matriculas] NOCHECK CONSTRAINT ALL;
GO
ALTER TABLE [aca].[ModulosFormativos] NOCHECK CONSTRAINT ALL;
GO
ALTER TABLE [aca].[MovimientosMatricula] NOCHECK CONSTRAINT ALL;
GO
ALTER TABLE [aca].[Periodos] NOCHECK CONSTRAINT ALL;
GO
ALTER TABLE [aca].[Programas] NOCHECK CONSTRAINT ALL;
GO
ALTER TABLE [aca].[Secciones] NOCHECK CONSTRAINT ALL;
GO
ALTER TABLE [aca].[UnidadesDidacticas] NOCHECK CONSTRAINT ALL;
GO
ALTER TABLE [asi].[Asistencias] NOCHECK CONSTRAINT ALL;
GO
ALTER TABLE [asi].[JustificacionesInasistencia] NOCHECK CONSTRAINT ALL;
GO
ALTER TABLE [asi].[SesionesAsistencia] NOCHECK CONSTRAINT ALL;
GO
ALTER TABLE [aud].[Auditoria] NOCHECK CONSTRAINT ALL;
GO
ALTER TABLE [aud].[EventosAcceso] NOCHECK CONSTRAINT ALL;
GO
ALTER TABLE [doc].[Adjuntos] NOCHECK CONSTRAINT ALL;
GO
ALTER TABLE [doc].[Correlativos] NOCHECK CONSTRAINT ALL;
GO
ALTER TABLE [doc].[EmisionesDocumento] NOCHECK CONSTRAINT ALL;
GO
ALTER TABLE [evl].[Evaluaciones] NOCHECK CONSTRAINT ALL;
GO
ALTER TABLE [evl].[HistorialNotas] NOCHECK CONSTRAINT ALL;
GO
ALTER TABLE [evl].[IndicadoresLogro] NOCHECK CONSTRAINT ALL;
GO
ALTER TABLE [evl].[Notas] NOCHECK CONSTRAINT ALL;
GO
ALTER TABLE [evl].[RegistrosAuxiliares] NOCHECK CONSTRAINT ALL;
GO
ALTER TABLE [evl].[ResultadosUnidad] NOCHECK CONSTRAINT ALL;
GO
ALTER TABLE [evl].[SolicitudesRectificacion] NOCHECK CONSTRAINT ALL;
GO
ALTER TABLE [seg].[FotosPerfil] NOCHECK CONSTRAINT ALL;
GO
ALTER TABLE [seg].[Permisos] NOCHECK CONSTRAINT ALL;
GO
ALTER TABLE [seg].[Personas] NOCHECK CONSTRAINT ALL;
GO
ALTER TABLE [seg].[Roles] NOCHECK CONSTRAINT ALL;
GO
ALTER TABLE [seg].[RolesPermisos] NOCHECK CONSTRAINT ALL;
GO
ALTER TABLE [seg].[Sesiones] NOCHECK CONSTRAINT ALL;
GO
ALTER TABLE [seg].[SolicitudesCorreccionDatos] NOCHECK CONSTRAINT ALL;
GO
ALTER TABLE [seg].[TokensRecuperacion] NOCHECK CONSTRAINT ALL;
GO
ALTER TABLE [seg].[Usuarios] NOCHECK CONSTRAINT ALL;
GO
ALTER TABLE [seg].[UsuariosRoles] NOCHECK CONSTRAINT ALL;
GO
ALTER TABLE [sis].[ColaCorreos] NOCHECK CONSTRAINT ALL;
GO
ALTER TABLE [sis].[Notificaciones] NOCHECK CONSTRAINT ALL;
GO
ALTER TABLE [sis].[Politicas] NOCHECK CONSTRAINT ALL;
GO
ALTER TABLE [sis].[PreferenciasNotificacion] NOCHECK CONSTRAINT ALL;
GO
ALTER TABLE [sis].[RegistroRespaldos] NOCHECK CONSTRAINT ALL;
GO
ALTER TABLE [sis].[VerificacionesRestauracion] NOCHECK CONSTRAINT ALL;
GO
-- Data
INSERT INTO [aca].[AsignacionesDocentes] ([Id], [SeccionId], [DocenteId], [FechaInicio], [FechaFin], [Motivo], [AsignadaPorUsuarioId], [FechaCreacionUtc]) VALUES ('13244ce6-15fc-428f-aab2-819df1e978ca', 'fba26d5e-8ce4-49f5-ad39-6b411535cecc', '75c2e780-bc75-4416-8d2c-87407f8072cd', CONVERT(date,N'2026-01-01',23), NULL, NULL, '37bc04a5-0325-4f30-82ac-8a370413388f', CONVERT(datetime2,N'2026-10-29T17:41:34.3500000',126));
GO
INSERT INTO [aca].[Docentes] ([Id], [PersonaId], [Especialidad], [EstaActivo]) VALUES ('0fac8716-1f0e-cc22-8785-1489058e2029', '0f6e31ea-894e-e272-5a06-469353334bfc', N'Estructura de Datos', 1);
INSERT INTO [aca].[Docentes] ([Id], [PersonaId], [Especialidad], [EstaActivo]) VALUES ('e58d3e64-304b-cb05-80b0-2badc2a40732', 'aebbd516-ac4a-de93-f9de-6a216d9f1c39', N'Desarrollo Web y Aplicaciones Móviles', 1);
INSERT INTO [aca].[Docentes] ([Id], [PersonaId], [Especialidad], [EstaActivo]) VALUES ('5b1277be-3c72-8ff6-03b3-4605061819f9', '1784ebf9-75b4-125d-d0f9-6c8dd7924458', N'Programación Matemática', 1);
INSERT INTO [aca].[Docentes] ([Id], [PersonaId], [Especialidad], [EstaActivo]) VALUES ('2626b7ec-71f5-4399-d3e6-5aa547fc7bd9', '57f0e9ac-cb13-977e-61c3-ca884f2e0436', N'Programación Distribuida', 1);
INSERT INTO [aca].[Docentes] ([Id], [PersonaId], [Especialidad], [EstaActivo]) VALUES ('823713e5-2ae6-8ee6-a922-6877bba70d79', 'b8e0f00d-0431-86b7-414e-4624224403be', N'Redes, Servidores y Ciberseguridad', 1);
INSERT INTO [aca].[Docentes] ([Id], [PersonaId], [Especialidad], [EstaActivo]) VALUES ('75c2e780-bc75-4416-8d2c-87407f8072cd', '6a9f3c8a-7d72-4371-b5f2-f9aa90b00a4c', N'General', 0);
INSERT INTO [aca].[Docentes] ([Id], [PersonaId], [Especialidad], [EstaActivo]) VALUES ('36aaadff-058e-a8a2-fcbe-9ae325b9799b', '90ba2b31-38ca-bff6-ff21-a119e876b048', N'Análisis de Sistemas y Gestión TI', 1);
INSERT INTO [aca].[Docentes] ([Id], [PersonaId], [Especialidad], [EstaActivo]) VALUES ('d0d0efc2-22e4-46b8-b5c6-a14e7f377d2c', 'f753e9c8-c737-ff72-35ed-c29fe3fc87e9', N'Administración de Base de Datos', 1);
INSERT INTO [aca].[Docentes] ([Id], [PersonaId], [Especialidad], [EstaActivo]) VALUES ('1fbcad55-0672-1b91-73bd-a3c755897d4e', 'cb678ea6-3dc6-8062-e937-6a9bfd3e5b57', N'Modelamiento de Software', 1);
INSERT INTO [aca].[Docentes] ([Id], [PersonaId], [Especialidad], [EstaActivo]) VALUES ('d269bbce-78cf-fb2a-e755-b32ab962f46b', 'a66c8b76-3cde-a981-df9c-cd27f4596e3f', N'Arquitectura de Software y Bases de Datos', 1);
INSERT INTO [aca].[Docentes] ([Id], [PersonaId], [Especialidad], [EstaActivo]) VALUES ('e5492adb-8b6f-4334-bb3e-e0e8938e7742', '1acd495d-38ea-51ec-997e-37087d5354ba', N'Programación Concurrente y Ofimática', 1);
GO
INSERT INTO [aca].[Estudiantes] ([Id], [PersonaId], [ProgramaId], [CodigoEstudiante], [FechaIngreso], [Estado]) VALUES ('4da6fc7b-fd6f-12d7-5440-027c2aeec1b3', 'eb56cb59-a336-171a-816e-595e1bcdd773', 'ae83ddf8-2597-7418-d6ca-3e5f711918eb', N'E024', CONVERT(date,N'2026-11-26',23), N'Activo');
INSERT INTO [aca].[Estudiantes] ([Id], [PersonaId], [ProgramaId], [CodigoEstudiante], [FechaIngreso], [Estado]) VALUES ('0baea420-f0c0-aae1-7b49-132e8be7cb25', '78679a5e-ff73-e511-0c30-ad9981415a7e', 'ae83ddf8-2597-7418-d6ca-3e5f711918eb', N'E023', CONVERT(date,N'2026-11-26',23), N'Activo');
INSERT INTO [aca].[Estudiantes] ([Id], [PersonaId], [ProgramaId], [CodigoEstudiante], [FechaIngreso], [Estado]) VALUES ('52341011-2a40-c95e-de6a-13b36a955f9c', 'c6002e6b-68d0-34e4-ecb3-3d4aa68f9daf', 'ae83ddf8-2597-7418-d6ca-3e5f711918eb', N'E017', CONVERT(date,N'2026-11-26',23), N'Activo');
INSERT INTO [aca].[Estudiantes] ([Id], [PersonaId], [ProgramaId], [CodigoEstudiante], [FechaIngreso], [Estado]) VALUES ('676d15ee-52e5-fa34-1e4c-22defa78de46', '9c9a63d9-4851-20a8-bd9c-f6835b43b488', 'ae83ddf8-2597-7418-d6ca-3e5f711918eb', N'E025', CONVERT(date,N'2026-11-26',23), N'Activo');
INSERT INTO [aca].[Estudiantes] ([Id], [PersonaId], [ProgramaId], [CodigoEstudiante], [FechaIngreso], [Estado]) VALUES ('416e8e78-0115-3a92-5072-2cff6b421220', '4788e323-bf30-789b-813c-7af54a7d9901', 'ae83ddf8-2597-7418-d6ca-3e5f711918eb', N'E004', CONVERT(date,N'2026-11-26',23), N'Activo');
INSERT INTO [aca].[Estudiantes] ([Id], [PersonaId], [ProgramaId], [CodigoEstudiante], [FechaIngreso], [Estado]) VALUES ('a85a8f6f-6b38-9728-0499-34af212a08cf', '45ad18b2-37d7-0b55-541f-aa861711b203', 'ae83ddf8-2597-7418-d6ca-3e5f711918eb', N'E021', CONVERT(date,N'2026-11-26',23), N'Activo');
INSERT INTO [aca].[Estudiantes] ([Id], [PersonaId], [ProgramaId], [CodigoEstudiante], [FechaIngreso], [Estado]) VALUES ('ca6f1672-e348-cbbf-36cc-40dbf6a55051', '54112026-c8af-cfac-1280-9807d07b9125', 'ae83ddf8-2597-7418-d6ca-3e5f711918eb', N'E013', CONVERT(date,N'2026-11-26',23), N'Activo');
INSERT INTO [aca].[Estudiantes] ([Id], [PersonaId], [ProgramaId], [CodigoEstudiante], [FechaIngreso], [Estado]) VALUES ('4a574336-3d5b-a24d-97e4-482a0a66bb7d', '59eebd14-4fae-4d46-7b70-7431a706f476', 'ae83ddf8-2597-7418-d6ca-3e5f711918eb', N'E022', CONVERT(date,N'2026-11-26',23), N'Activo');
INSERT INTO [aca].[Estudiantes] ([Id], [PersonaId], [ProgramaId], [CodigoEstudiante], [FechaIngreso], [Estado]) VALUES ('1777ce92-7fda-1005-8a15-544fe948adac', 'dbb67479-777f-7ad6-a2b1-7d139da53df5', 'ae83ddf8-2597-7418-d6ca-3e5f711918eb', N'E016', CONVERT(date,N'2026-11-26',23), N'Activo');
INSERT INTO [aca].[Estudiantes] ([Id], [PersonaId], [ProgramaId], [CodigoEstudiante], [FechaIngreso], [Estado]) VALUES ('75275d84-b8d7-dc53-e746-568e12d291d0', '0d49e3d0-5482-59ed-b883-4da9ad055c2a', '7831bd77-a904-3e98-56cc-241b57b946a3', N'E007', CONVERT(date,N'2026-08-17',23), N'Activo');
INSERT INTO [aca].[Estudiantes] ([Id], [PersonaId], [ProgramaId], [CodigoEstudiante], [FechaIngreso], [Estado]) VALUES ('6bd30820-7f2c-7ad5-12c1-612676b9d7b8', '2ceae6ac-c34a-3a89-20e8-7e6f5d4dd77f', 'ae83ddf8-2597-7418-d6ca-3e5f711918eb', N'E011', CONVERT(date,N'2026-11-26',23), N'Activo');
INSERT INTO [aca].[Estudiantes] ([Id], [PersonaId], [ProgramaId], [CodigoEstudiante], [FechaIngreso], [Estado]) VALUES ('f24b9308-0733-e649-2cad-803487706874', 'ab178197-7e1d-57a2-385d-33e9cde7b511', '43161a48-ce37-4a91-1d3f-0597959adafa', N'E008', CONVERT(date,N'2026-08-17',23), N'Activo');
INSERT INTO [aca].[Estudiantes] ([Id], [PersonaId], [ProgramaId], [CodigoEstudiante], [FechaIngreso], [Estado]) VALUES ('490debb7-7ec5-d909-7c50-93ec9be61319', 'cfc9fced-a285-ccc2-e0f2-2fe770c1f8ae', 'ae83ddf8-2597-7418-d6ca-3e5f711918eb', N'E020', CONVERT(date,N'2026-11-26',23), N'Activo');
INSERT INTO [aca].[Estudiantes] ([Id], [PersonaId], [ProgramaId], [CodigoEstudiante], [FechaIngreso], [Estado]) VALUES ('bb49a37e-afc4-3a56-77cc-96370950c9a2', '28511d47-d642-96d0-08e6-2b0b024d2824', 'ae83ddf8-2597-7418-d6ca-3e5f711918eb', N'E018', CONVERT(date,N'2026-11-26',23), N'Activo');
INSERT INTO [aca].[Estudiantes] ([Id], [PersonaId], [ProgramaId], [CodigoEstudiante], [FechaIngreso], [Estado]) VALUES ('51d2bb5b-ed91-e4f9-3e03-9a387c8481db', 'def16335-9232-b439-c09b-630a5846f048', 'ae83ddf8-2597-7418-d6ca-3e5f711918eb', N'E014', CONVERT(date,N'2026-11-26',23), N'Activo');
INSERT INTO [aca].[Estudiantes] ([Id], [PersonaId], [ProgramaId], [CodigoEstudiante], [FechaIngreso], [Estado]) VALUES ('d3199556-dad9-a1c6-9d5f-a5d693e35f20', '0120419b-dabe-3fcb-6d4c-8e8dc1b38317', 'ae83ddf8-2597-7418-d6ca-3e5f711918eb', N'E003', CONVERT(date,N'2026-11-26',23), N'Activo');
INSERT INTO [aca].[Estudiantes] ([Id], [PersonaId], [ProgramaId], [CodigoEstudiante], [FechaIngreso], [Estado]) VALUES ('b9c8f408-ef98-74fa-cdd8-b8b173be2af5', '510a4793-bccb-502e-376e-9d507435cbde', 'ae83ddf8-2597-7418-d6ca-3e5f711918eb', N'E001', CONVERT(date,N'2026-11-26',23), N'Activo');
INSERT INTO [aca].[Estudiantes] ([Id], [PersonaId], [ProgramaId], [CodigoEstudiante], [FechaIngreso], [Estado]) VALUES ('6b103a01-8a9d-e27a-e729-cd71157c2a97', '76e66d7e-16a1-85b2-d818-97919fc1e26d', 'ae83ddf8-2597-7418-d6ca-3e5f711918eb', N'E019', CONVERT(date,N'2026-11-26',23), N'Activo');
INSERT INTO [aca].[Estudiantes] ([Id], [PersonaId], [ProgramaId], [CodigoEstudiante], [FechaIngreso], [Estado]) VALUES ('9ba9a5fb-c3b8-b2f1-1e78-ce7857bec81c', '23299621-58e7-fc05-19a5-24849dc6ef62', 'ae83ddf8-2597-7418-d6ca-3e5f711918eb', N'E010', CONVERT(date,N'2026-11-26',23), N'Activo');
INSERT INTO [aca].[Estudiantes] ([Id], [PersonaId], [ProgramaId], [CodigoEstudiante], [FechaIngreso], [Estado]) VALUES ('cfaa697f-a1cc-e739-5ff3-d0b1adbfff3a', 'e951ec71-8573-05e6-d62a-4a07e8d480bb', 'ae83ddf8-2597-7418-d6ca-3e5f711918eb', N'E015', CONVERT(date,N'2026-11-26',23), N'Activo');
INSERT INTO [aca].[Estudiantes] ([Id], [PersonaId], [ProgramaId], [CodigoEstudiante], [FechaIngreso], [Estado]) VALUES ('2e836eb2-04c4-f662-5b3e-d1e8ba5b6791', '3e67d10f-dc74-331f-63af-93754d9eb563', 'ae83ddf8-2597-7418-d6ca-3e5f711918eb', N'E005', CONVERT(date,N'2026-11-26',23), N'Activo');
INSERT INTO [aca].[Estudiantes] ([Id], [PersonaId], [ProgramaId], [CodigoEstudiante], [FechaIngreso], [Estado]) VALUES ('51040a8b-c8cf-f38c-4c50-d458b3084edc', '9f074bd7-a0bd-301b-6c5b-ac96384a625c', 'ae83ddf8-2597-7418-d6ca-3e5f711918eb', N'E009', CONVERT(date,N'2026-11-26',23), N'Activo');
INSERT INTO [aca].[Estudiantes] ([Id], [PersonaId], [ProgramaId], [CodigoEstudiante], [FechaIngreso], [Estado]) VALUES ('034bd479-ab86-94ae-50a9-e0f8b4b94a09', 'f1001f9e-dd61-7fba-91a0-b44fc8041a81', 'ae83ddf8-2597-7418-d6ca-3e5f711918eb', N'E006', CONVERT(date,N'2026-11-26',23), N'Retirado');
INSERT INTO [aca].[Estudiantes] ([Id], [PersonaId], [ProgramaId], [CodigoEstudiante], [FechaIngreso], [Estado]) VALUES ('f32b447b-e34e-0b56-fccc-e70e86ae614c', '6b7c4fa6-3fcd-2f69-e861-960f706fa67e', 'ae83ddf8-2597-7418-d6ca-3e5f711918eb', N'E012', CONVERT(date,N'2026-11-26',23), N'Activo');
INSERT INTO [aca].[Estudiantes] ([Id], [PersonaId], [ProgramaId], [CodigoEstudiante], [FechaIngreso], [Estado]) VALUES ('4b6641c5-8aff-0667-f4e3-fabb17f172d9', '84c6925e-f4e7-4fc5-b55f-bb5d0dc8bcae', 'ae83ddf8-2597-7418-d6ca-3e5f711918eb', N'E002', CONVERT(date,N'2026-11-26',23), N'Activo');
INSERT INTO [aca].[Estudiantes] ([Id], [PersonaId], [ProgramaId], [CodigoEstudiante], [FechaIngreso], [Estado]) VALUES ('163831bc-4511-48c9-be10-fd1a2e8b3c0b', 'd1b65a87-0d77-4736-b965-84b0fdb0eb24', '380599d9-6d89-4370-8026-7f991d6014f1', N'OLD-163831BC451148C9', CONVERT(date,N'2026-01-01',23), N'Retirado');
GO
INSERT INTO [aca].[Matriculas] ([Id], [EstudianteId], [SeccionId], [Estado], [FechaMatriculaUtc]) VALUES ('f4c0b057-91e2-4dec-874b-66ff0e01e44c', '163831bc-4511-48c9-be10-fd1a2e8b3c0b', 'fba26d5e-8ce4-49f5-ad39-6b411535cecc', N'Retirada', CONVERT(datetime2,N'2026-10-29T17:41:34.3520000',126));
GO
INSERT INTO [aca].[ModulosFormativos] ([Id], [ProgramaId], [Codigo], [Nombre], [Orden], [EstaActivo]) VALUES ('c86abb24-b8fd-f111-957b-28cdc462cb4c', '43161a48-ce37-4a91-1d3f-0597959adafa', N'MOD-01', N'Tramitación y coordinación de actividades en la empresa', 1, 1);
INSERT INTO [aca].[ModulosFormativos] ([Id], [ProgramaId], [Codigo], [Nombre], [Orden], [EstaActivo]) VALUES ('c96abb24-b8fd-f111-957b-28cdc462cb4c', '43161a48-ce37-4a91-1d3f-0597959adafa', N'MOD-02', N'Supervisión y ejecución de actividades en la empresa', 2, 1);
INSERT INTO [aca].[ModulosFormativos] ([Id], [ProgramaId], [Codigo], [Nombre], [Orden], [EstaActivo]) VALUES ('ca6abb24-b8fd-f111-957b-28cdc462cb4c', '43161a48-ce37-4a91-1d3f-0597959adafa', N'MOD-03', N'Gestión y ejecución de planes', 3, 1);
INSERT INTO [aca].[ModulosFormativos] ([Id], [ProgramaId], [Codigo], [Nombre], [Orden], [EstaActivo]) VALUES ('cb6abb24-b8fd-f111-957b-28cdc462cb4c', '7831bd77-a904-3e98-56cc-241b57b946a3', N'MOD-01', N'Procesos Contables Básicos', 1, 1);
INSERT INTO [aca].[ModulosFormativos] ([Id], [ProgramaId], [Codigo], [Nombre], [Orden], [EstaActivo]) VALUES ('cc6abb24-b8fd-f111-957b-28cdc462cb4c', '7831bd77-a904-3e98-56cc-241b57b946a3', N'MOD-02', N'Supervisión del Proceso Contable Sectorial', 2, 1);
INSERT INTO [aca].[ModulosFormativos] ([Id], [ProgramaId], [Codigo], [Nombre], [Orden], [EstaActivo]) VALUES ('cd6abb24-b8fd-f111-957b-28cdc462cb4c', '7831bd77-a904-3e98-56cc-241b57b946a3', N'MOD-03', N'Análisis Financiero', 3, 1);
INSERT INTO [aca].[ModulosFormativos] ([Id], [ProgramaId], [Codigo], [Nombre], [Orden], [EstaActivo]) VALUES ('ce6abb24-b8fd-f111-957b-28cdc462cb4c', 'ae83ddf8-2597-7418-d6ca-3e5f711918eb', N'MOD-01', N'Diseño de Sistemas de Información', 1, 1);
INSERT INTO [aca].[ModulosFormativos] ([Id], [ProgramaId], [Codigo], [Nombre], [Orden], [EstaActivo]) VALUES ('cf6abb24-b8fd-f111-957b-28cdc462cb4c', 'ae83ddf8-2597-7418-d6ca-3e5f711918eb', N'MOD-02', N'Desarrollo de Software', 2, 1);
INSERT INTO [aca].[ModulosFormativos] ([Id], [ProgramaId], [Codigo], [Nombre], [Orden], [EstaActivo]) VALUES ('d06abb24-b8fd-f111-957b-28cdc462cb4c', 'ae83ddf8-2597-7418-d6ca-3e5f711918eb', N'MOD-03', N'Gestión de Infraestructura TI', 3, 1);
INSERT INTO [aca].[ModulosFormativos] ([Id], [ProgramaId], [Codigo], [Nombre], [Orden], [EstaActivo]) VALUES ('d16abb24-b8fd-f111-957b-28cdc462cb4c', 'c46abb24-b8fd-f111-957b-28cdc462cb4c', N'MOD-01', N'Administración de Actividades y Gestión Documentaria', 1, 1);
INSERT INTO [aca].[ModulosFormativos] ([Id], [ProgramaId], [Codigo], [Nombre], [Orden], [EstaActivo]) VALUES ('d26abb24-b8fd-f111-957b-28cdc462cb4c', 'c46abb24-b8fd-f111-957b-28cdc462cb4c', N'MOD-02', N'Organización de Actividades Administrativas', 2, 1);
INSERT INTO [aca].[ModulosFormativos] ([Id], [ProgramaId], [Codigo], [Nombre], [Orden], [EstaActivo]) VALUES ('d36abb24-b8fd-f111-957b-28cdc462cb4c', 'c46abb24-b8fd-f111-957b-28cdc462cb4c', N'MOD-03', N'Control de Actividades y Asistencia Gerencial', 3, 1);
INSERT INTO [aca].[ModulosFormativos] ([Id], [ProgramaId], [Codigo], [Nombre], [Orden], [EstaActivo]) VALUES ('d46abb24-b8fd-f111-957b-28cdc462cb4c', 'c56abb24-b8fd-f111-957b-28cdc462cb4c', N'MOD-01', N'Instalación y Mantenimiento de Sistemas Eléctricos, Comunicaciones y Equipos Electrónicos', 1, 1);
INSERT INTO [aca].[ModulosFormativos] ([Id], [ProgramaId], [Codigo], [Nombre], [Orden], [EstaActivo]) VALUES ('d56abb24-b8fd-f111-957b-28cdc462cb4c', 'c56abb24-b8fd-f111-957b-28cdc462cb4c', N'MOD-02', N'Instalación y Mantenimiento de Máquinas Eléctricas y Equipos para Suministro de Energía de Baja y Media Tensión', 2, 1);
INSERT INTO [aca].[ModulosFormativos] ([Id], [ProgramaId], [Codigo], [Nombre], [Orden], [EstaActivo]) VALUES ('d66abb24-b8fd-f111-957b-28cdc462cb4c', 'c56abb24-b8fd-f111-957b-28cdc462cb4c', N'MOD-03', N'Gestión de Sistemas de Control y Automatización Industrial', 3, 1);
INSERT INTO [aca].[ModulosFormativos] ([Id], [ProgramaId], [Codigo], [Nombre], [Orden], [EstaActivo]) VALUES ('d76abb24-b8fd-f111-957b-28cdc462cb4c', 'c66abb24-b8fd-f111-957b-28cdc462cb4c', N'MOD-01', N'Mantenimiento de los Sistemas de Suspensión, Dirección y Frenos con Control Electrónico Automotriz', 1, 1);
INSERT INTO [aca].[ModulosFormativos] ([Id], [ProgramaId], [Codigo], [Nombre], [Orden], [EstaActivo]) VALUES ('d86abb24-b8fd-f111-957b-28cdc462cb4c', 'c66abb24-b8fd-f111-957b-28cdc462cb4c', N'MOD-02', N'Mantenimiento de los Sistemas Eléctricos y Electrónicos Automotrices', 2, 1);
INSERT INTO [aca].[ModulosFormativos] ([Id], [ProgramaId], [Codigo], [Nombre], [Orden], [EstaActivo]) VALUES ('d96abb24-b8fd-f111-957b-28cdc462cb4c', 'c66abb24-b8fd-f111-957b-28cdc462cb4c', N'MOD-03', N'Mantenimiento del Sistema de Transmisión de Velocidad y Fuerza Automotriz', 3, 1);
INSERT INTO [aca].[ModulosFormativos] ([Id], [ProgramaId], [Codigo], [Nombre], [Orden], [EstaActivo]) VALUES ('da6abb24-b8fd-f111-957b-28cdc462cb4c', 'c66abb24-b8fd-f111-957b-28cdc462cb4c', N'MOD-04', N'Mantenimiento del Motor de Combustión Interna con Control Electrónico', 4, 1);
INSERT INTO [aca].[ModulosFormativos] ([Id], [ProgramaId], [Codigo], [Nombre], [Orden], [EstaActivo]) VALUES ('db6abb24-b8fd-f111-957b-28cdc462cb4c', 'c76abb24-b8fd-f111-957b-28cdc462cb4c', N'MOD-01', N'Diseño Mecánico', 1, 1);
INSERT INTO [aca].[ModulosFormativos] ([Id], [ProgramaId], [Codigo], [Nombre], [Orden], [EstaActivo]) VALUES ('dc6abb24-b8fd-f111-957b-28cdc462cb4c', 'c76abb24-b8fd-f111-957b-28cdc462cb4c', N'MOD-02', N'Mecanizado con Máquinas Herramientas', 2, 1);
INSERT INTO [aca].[ModulosFormativos] ([Id], [ProgramaId], [Codigo], [Nombre], [Orden], [EstaActivo]) VALUES ('dd6abb24-b8fd-f111-957b-28cdc462cb4c', 'c76abb24-b8fd-f111-957b-28cdc462cb4c', N'MOD-03', N'Procesos Industriales de Soldadura', 3, 1);
INSERT INTO [aca].[ModulosFormativos] ([Id], [ProgramaId], [Codigo], [Nombre], [Orden], [EstaActivo]) VALUES ('de6abb24-b8fd-f111-957b-28cdc462cb4c', 'c76abb24-b8fd-f111-957b-28cdc462cb4c', N'MOD-04', N'Matricería y Fundición', 4, 1);
INSERT INTO [aca].[ModulosFormativos] ([Id], [ProgramaId], [Codigo], [Nombre], [Orden], [EstaActivo]) VALUES ('df6abb24-b8fd-f111-957b-28cdc462cb4c', 'c76abb24-b8fd-f111-957b-28cdc462cb4c', N'MOD-05', N'Automatización y Mantenimiento Industrial', 5, 1);
INSERT INTO [aca].[ModulosFormativos] ([Id], [ProgramaId], [Codigo], [Nombre], [Orden], [EstaActivo]) VALUES ('ffa39c09-c79f-4600-8899-b2a9ef6cc57d', '380599d9-6d89-4370-8026-7f991d6014f1', N'MOD-001', N'Módulo Principal', 1, 0);
GO
GO
INSERT INTO [aca].[Periodos] ([Id], [Nombre], [Estado], [FechaInicio], [FechaFin]) VALUES ('8e85c747-126a-4308-918e-e6a684efb154', N'2026-I', N'Abierto', CONVERT(date,N'2026-01-01',23), CONVERT(date,N'2026-07-31',23));
GO
INSERT INTO [aca].[Programas] ([Id], [Codigo], [Nombre], [EstaActivo]) VALUES ('43161a48-ce37-4a91-1d3f-0597959adafa', N'J2662-3-001', N'Administración de Empresas', 1);
INSERT INTO [aca].[Programas] ([Id], [Codigo], [Nombre], [EstaActivo]) VALUES ('7831bd77-a904-3e98-56cc-241b57b946a3', N'J2662-3-002', N'Contabilidad', 1);
INSERT INTO [aca].[Programas] ([Id], [Codigo], [Nombre], [EstaActivo]) VALUES ('c46abb24-b8fd-f111-957b-28cdc462cb4c', N'ASIS-ADM', N'Asistencia Administrativa', 1);
INSERT INTO [aca].[Programas] ([Id], [Codigo], [Nombre], [EstaActivo]) VALUES ('c56abb24-b8fd-f111-957b-28cdc462cb4c', N'ELEC-IND', N'Electricidad Industrial', 1);
INSERT INTO [aca].[Programas] ([Id], [Codigo], [Nombre], [EstaActivo]) VALUES ('c66abb24-b8fd-f111-957b-28cdc462cb4c', N'MECA-AUT', N'Mecatrónica Automotriz', 1);
INSERT INTO [aca].[Programas] ([Id], [Codigo], [Nombre], [EstaActivo]) VALUES ('c76abb24-b8fd-f111-957b-28cdc462cb4c', N'MEC-PROD', N'Mecánica de Producción Industrial', 1);
INSERT INTO [aca].[Programas] ([Id], [Codigo], [Nombre], [EstaActivo]) VALUES ('ae83ddf8-2597-7418-d6ca-3e5f711918eb', N'J2662-3-003', N'Desarrollo de Sistemas de Información', 1);
INSERT INTO [aca].[Programas] ([Id], [Codigo], [Nombre], [EstaActivo]) VALUES ('380599d9-6d89-4370-8026-7f991d6014f1', N'OLD-380599D96D894370', N'Programa Académico', 0);
GO
INSERT INTO [aca].[Secciones] ([Id], [UnidadDidacticaId], [PeriodoId], [Codigo], [CupoMaximo], [EstaActiva]) VALUES ('fba26d5e-8ce4-49f5-ad39-6b411535cecc', '70bfdc87-3d54-4789-b94b-58a857e4369e', '8e85c747-126a-4308-918e-e6a684efb154', N'A', 30, 0);
GO
INSERT INTO [aca].[UnidadesDidacticas] ([Id], [ModuloFormativoId], [Codigo], [Nombre], [Ciclo], [Creditos], [HorasTotales], [EstaActiva]) VALUES ('70bfdc87-3d54-4789-b94b-58a857e4369e', 'ffa39c09-c79f-4600-8899-b2a9ef6cc57d', N'UD-001', N'Unidad Principal', NULL, 3, 64, 0);
GO
INSERT INTO [asi].[Asistencias] ([Id], [SesionId], [MatriculaId], [Estado], [RegistradaPorUsuarioId], [FechaRegistroUtc]) VALUES ('dd0f7ac2-438b-4725-93d7-2290ddfde66b', '69e65149-0a82-474d-ab04-ccfb3a846edf', 'f4c0b057-91e2-4dec-874b-66ff0e01e44c', N'Presente', 'dc787fc8-7b48-458c-a971-f559b9990edb', CONVERT(datetime2,N'2026-10-29T17:41:34.7160000',126));
GO
GO
INSERT INTO [asi].[SesionesAsistencia] ([Id], [SeccionId], [Fecha], [HorasAcademicas], [Tema], [EstadoRegistro], [Anulada], [MotivoAnulacion]) VALUES ('69e65149-0a82-474d-ab04-ccfb3a846edf', 'fba26d5e-8ce4-49f5-ad39-6b411535cecc', CONVERT(date,N'2026-03-01',23), 2, NULL, N'Cerrada', 0, NULL);
GO
SET IDENTITY_INSERT [aud].[Auditoria] ON;
SET IDENTITY_INSERT [aud].[Auditoria] OFF;
GO
SET IDENTITY_INSERT [aud].[EventosAcceso] ON;
SET IDENTITY_INSERT [aud].[EventosAcceso] OFF;
GO
GO
GO
GO
INSERT INTO [evl].[Evaluaciones] ([Id], [IndicadorLogroId], [Orden], [Nombre], [PesoInterno], [EsObligatoria], [FechaPrevista]) VALUES ('31d6c544-71b1-4a7f-973b-fa6ca3599187', '46fa952e-73a4-4fa6-9f98-0389a7b16e3a', 1, N'Evaluación final', 100.00, 1, NULL);
GO
SET IDENTITY_INSERT [evl].[HistorialNotas] ON;
INSERT INTO [evl].[HistorialNotas] ([Id], [NotaId], [Tipo], [ValorAnterior], [ValorNuevo], [Motivo], [SolicitudRectificacionId], [UsuarioId], [FechaUtc]) VALUES (1, '45c44852-40b4-4014-93e8-0687eb7fb5b7', N'Registro', NULL, 16.00, NULL, NULL, 'dc787fc8-7b48-458c-a971-f559b9990edb', CONVERT(datetime2,N'2026-10-29T17:41:34.7070000',126));
SET IDENTITY_INSERT [evl].[HistorialNotas] OFF;
GO
INSERT INTO [evl].[IndicadoresLogro] ([Id], [RegistroAuxiliarId], [Orden], [Nombre], [Descripcion], [Ponderacion]) VALUES ('46fa952e-73a4-4fa6-9f98-0389a7b16e3a', '0f0eddac-011f-4152-a9b8-bcca91093287', 1, N'Indicador general', NULL, 100.00);
GO
INSERT INTO [evl].[Notas] ([Id], [MatriculaId], [EvaluacionId], [Valor], [RegistradaPorUsuarioId], [FechaRegistroUtc], [FechaModificacionUtc], [EstaPublicada], [PublicadaUtc]) VALUES ('45c44852-40b4-4014-93e8-0687eb7fb5b7', 'f4c0b057-91e2-4dec-874b-66ff0e01e44c', '31d6c544-71b1-4a7f-973b-fa6ca3599187', 16.00, 'dc787fc8-7b48-458c-a971-f559b9990edb', CONVERT(datetime2,N'2026-10-29T17:41:34.6660000',126), NULL, 0, NULL);
GO
INSERT INTO [evl].[RegistrosAuxiliares] ([Id], [SeccionId], [Estado], [ConfiguradoUtc], [CierreSolicitadoPorUsuarioId], [CierreSolicitadoUtc], [CerradoPorUsuarioId], [CerradoUtc], [HashCierre], [PoliticasCierreJson], [ReabiertoPorUsuarioId], [ReabiertoUtc], [MotivoReapertura]) VALUES ('0f0eddac-011f-4152-a9b8-bcca91093287', 'fba26d5e-8ce4-49f5-ad39-6b411535cecc', N'Borrador', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
GO
GO
GO
GO
INSERT INTO [seg].[Permisos] ([Id], [Clave], [Modulo], [Descripcion]) VALUES ('506e0e98-25d0-f111-9518-28cdc462cb4c', N'Perfil.VerPropio', N'Perfil', N'Ver su propio perfil');
INSERT INTO [seg].[Permisos] ([Id], [Clave], [Modulo], [Descripcion]) VALUES ('516e0e98-25d0-f111-9518-28cdc462cb4c', N'Perfil.EditarPropio', N'Perfil', N'Editar teléfono, correo personal y preferencias');
INSERT INTO [seg].[Permisos] ([Id], [Clave], [Modulo], [Descripcion]) VALUES ('526e0e98-25d0-f111-9518-28cdc462cb4c', N'Perfil.SubirFoto', N'Perfil', N'Subir o cambiar su foto de perfil');
INSERT INTO [seg].[Permisos] ([Id], [Clave], [Modulo], [Descripcion]) VALUES ('536e0e98-25d0-f111-9518-28cdc462cb4c', N'Perfil.ExportarMisDatos', N'Perfil', N'Exportar sus datos personales');
INSERT INTO [seg].[Permisos] ([Id], [Clave], [Modulo], [Descripcion]) VALUES ('546e0e98-25d0-f111-9518-28cdc462cb4c', N'Perfil.SolicitarCorreccion', N'Perfil', N'Solicitar corrección de datos institucionales');
INSERT INTO [seg].[Permisos] ([Id], [Clave], [Modulo], [Descripcion]) VALUES ('556e0e98-25d0-f111-9518-28cdc462cb4c', N'Perfil.VerDniCompleto', N'Perfil', N'Ver el DNI completo de otras personas');
INSERT INTO [seg].[Permisos] ([Id], [Clave], [Modulo], [Descripcion]) VALUES ('566e0e98-25d0-f111-9518-28cdc462cb4c', N'Perfil.RetirarFotoAjena', N'Perfil', N'Retirar una foto inapropiada con motivo');
INSERT INTO [seg].[Permisos] ([Id], [Clave], [Modulo], [Descripcion]) VALUES ('576e0e98-25d0-f111-9518-28cdc462cb4c', N'Usuarios.Ver', N'Seguridad', N'Consultar cuentas');
INSERT INTO [seg].[Permisos] ([Id], [Clave], [Modulo], [Descripcion]) VALUES ('586e0e98-25d0-f111-9518-28cdc462cb4c', N'Usuarios.Gestionar', N'Seguridad', N'Crear, activar y desactivar cuentas');
INSERT INTO [seg].[Permisos] ([Id], [Clave], [Modulo], [Descripcion]) VALUES ('596e0e98-25d0-f111-9518-28cdc462cb4c', N'Usuarios.RestablecerPassword', N'Seguridad', N'Restablecer contraseñas con clave temporal');
INSERT INTO [seg].[Permisos] ([Id], [Clave], [Modulo], [Descripcion]) VALUES ('5a6e0e98-25d0-f111-9518-28cdc462cb4c', N'Roles.Gestionar', N'Seguridad', N'Crear roles y asignar permisos');
INSERT INTO [seg].[Permisos] ([Id], [Clave], [Modulo], [Descripcion]) VALUES ('5b6e0e98-25d0-f111-9518-28cdc462cb4c', N'Academico.Ver', N'Academico', N'Consultar la estructura académica');
INSERT INTO [seg].[Permisos] ([Id], [Clave], [Modulo], [Descripcion]) VALUES ('5c6e0e98-25d0-f111-9518-28cdc462cb4c', N'Academico.Gestionar', N'Academico', N'Gestionar periodos, programas, módulos y unidades');
INSERT INTO [seg].[Permisos] ([Id], [Clave], [Modulo], [Descripcion]) VALUES ('5d6e0e98-25d0-f111-9518-28cdc462cb4c', N'Estudiantes.Gestionar', N'Academico', N'Registrar y editar estudiantes');
INSERT INTO [seg].[Permisos] ([Id], [Clave], [Modulo], [Descripcion]) VALUES ('5e6e0e98-25d0-f111-9518-28cdc462cb4c', N'Docentes.Gestionar', N'Academico', N'Registrar y editar docentes');
INSERT INTO [seg].[Permisos] ([Id], [Clave], [Modulo], [Descripcion]) VALUES ('5f6e0e98-25d0-f111-9518-28cdc462cb4c', N'Matriculas.Gestionar', N'Academico', N'Matricular, retirar y reincorporar');
INSERT INTO [seg].[Permisos] ([Id], [Clave], [Modulo], [Descripcion]) VALUES ('606e0e98-25d0-f111-9518-28cdc462cb4c', N'Asignaciones.Gestionar', N'Academico', N'Asignar docentes a secciones');
INSERT INTO [seg].[Permisos] ([Id], [Clave], [Modulo], [Descripcion]) VALUES ('616e0e98-25d0-f111-9518-28cdc462cb4c', N'Importacion.Ejecutar', N'Academico', N'Importación masiva desde Excel/CSV');
INSERT INTO [seg].[Permisos] ([Id], [Clave], [Modulo], [Descripcion]) VALUES ('626e0e98-25d0-f111-9518-28cdc462cb4c', N'Registro.Configurar', N'Evaluacion', N'Configurar indicadores y ponderaciones');
INSERT INTO [seg].[Permisos] ([Id], [Clave], [Modulo], [Descripcion]) VALUES ('636e0e98-25d0-f111-9518-28cdc462cb4c', N'Registro.SolicitarCierre', N'Evaluacion', N'Solicitar el cierre del registro');
INSERT INTO [seg].[Permisos] ([Id], [Clave], [Modulo], [Descripcion]) VALUES ('646e0e98-25d0-f111-9518-28cdc462cb4c', N'Registro.Cerrar', N'Evaluacion', N'Cerrar registros académicos');
INSERT INTO [seg].[Permisos] ([Id], [Clave], [Modulo], [Descripcion]) VALUES ('656e0e98-25d0-f111-9518-28cdc462cb4c', N'Registro.Reabrir', N'Evaluacion', N'Reabrir un registro cerrado (con motivo)');
INSERT INTO [seg].[Permisos] ([Id], [Clave], [Modulo], [Descripcion]) VALUES ('666e0e98-25d0-f111-9518-28cdc462cb4c', N'Notas.Registrar', N'Evaluacion', N'Registrar notas de sus secciones');
INSERT INTO [seg].[Permisos] ([Id], [Clave], [Modulo], [Descripcion]) VALUES ('676e0e98-25d0-f111-9518-28cdc462cb4c', N'Notas.VerSeccionPropia', N'Evaluacion', N'Ver notas de sus secciones');
INSERT INTO [seg].[Permisos] ([Id], [Clave], [Modulo], [Descripcion]) VALUES ('686e0e98-25d0-f111-9518-28cdc462cb4c', N'Notas.VerPropias', N'Evaluacion', N'Ver sus propias notas publicadas');
INSERT INTO [seg].[Permisos] ([Id], [Clave], [Modulo], [Descripcion]) VALUES ('696e0e98-25d0-f111-9518-28cdc462cb4c', N'Notas.VerTodas', N'Evaluacion', N'Ver todas las notas');
INSERT INTO [seg].[Permisos] ([Id], [Clave], [Modulo], [Descripcion]) VALUES ('6a6e0e98-25d0-f111-9518-28cdc462cb4c', N'Notas.Publicar', N'Evaluacion', N'Publicar notas a los estudiantes');
INSERT INTO [seg].[Permisos] ([Id], [Clave], [Modulo], [Descripcion]) VALUES ('6b6e0e98-25d0-f111-9518-28cdc462cb4c', N'Asistencia.Registrar', N'Asistencia', N'Registrar asistencia de sus secciones');
INSERT INTO [seg].[Permisos] ([Id], [Clave], [Modulo], [Descripcion]) VALUES ('6c6e0e98-25d0-f111-9518-28cdc462cb4c', N'Asistencia.VerSeccionPropia', N'Asistencia', N'Ver asistencia de sus secciones');
INSERT INTO [seg].[Permisos] ([Id], [Clave], [Modulo], [Descripcion]) VALUES ('6d6e0e98-25d0-f111-9518-28cdc462cb4c', N'Asistencia.VerPropia', N'Asistencia', N'Ver su propia asistencia');
INSERT INTO [seg].[Permisos] ([Id], [Clave], [Modulo], [Descripcion]) VALUES ('6e6e0e98-25d0-f111-9518-28cdc462cb4c', N'Asistencia.VerTodas', N'Asistencia', N'Ver toda la asistencia');
INSERT INTO [seg].[Permisos] ([Id], [Clave], [Modulo], [Descripcion]) VALUES ('6f6e0e98-25d0-f111-9518-28cdc462cb4c', N'Asistencia.AnularSesion', N'Asistencia', N'Anular una sesión con motivo');
INSERT INTO [seg].[Permisos] ([Id], [Clave], [Modulo], [Descripcion]) VALUES ('706e0e98-25d0-f111-9518-28cdc462cb4c', N'Justificaciones.Solicitar', N'Asistencia', N'Solicitar justificación de una falta');
INSERT INTO [seg].[Permisos] ([Id], [Clave], [Modulo], [Descripcion]) VALUES ('716e0e98-25d0-f111-9518-28cdc462cb4c', N'Justificaciones.Resolver', N'Asistencia', N'Aprobar o rechazar justificaciones');
INSERT INTO [seg].[Permisos] ([Id], [Clave], [Modulo], [Descripcion]) VALUES ('726e0e98-25d0-f111-9518-28cdc462cb4c', N'Rectificaciones.Solicitar', N'Control', N'Solicitar rectificación de una nota');
INSERT INTO [seg].[Permisos] ([Id], [Clave], [Modulo], [Descripcion]) VALUES ('736e0e98-25d0-f111-9518-28cdc462cb4c', N'Rectificaciones.Resolver', N'Control', N'Aprobar o rechazar rectificaciones');
INSERT INTO [seg].[Permisos] ([Id], [Clave], [Modulo], [Descripcion]) VALUES ('746e0e98-25d0-f111-9518-28cdc462cb4c', N'Subsanaciones.Ejecutar', N'Control', N'Ejecutar una subsanación de nota');
INSERT INTO [seg].[Permisos] ([Id], [Clave], [Modulo], [Descripcion]) VALUES ('756e0e98-25d0-f111-9518-28cdc462cb4c', N'Actas.Generar', N'Documentos', N'Generar actas oficiales');
INSERT INTO [seg].[Permisos] ([Id], [Clave], [Modulo], [Descripcion]) VALUES ('766e0e98-25d0-f111-9518-28cdc462cb4c', N'Certificados.Generar', N'Documentos', N'Generar certificados de estudios');
INSERT INTO [seg].[Permisos] ([Id], [Clave], [Modulo], [Descripcion]) VALUES ('776e0e98-25d0-f111-9518-28cdc462cb4c', N'Documentos.Verificar', N'Documentos', N'Verificar la autenticidad de un documento');
INSERT INTO [seg].[Permisos] ([Id], [Clave], [Modulo], [Descripcion]) VALUES ('786e0e98-25d0-f111-9518-28cdc462cb4c', N'Reportes.Propios', N'Reportes', N'Reportes de sus propios cursos o datos');
INSERT INTO [seg].[Permisos] ([Id], [Clave], [Modulo], [Descripcion]) VALUES ('796e0e98-25d0-f111-9518-28cdc462cb4c', N'Reportes.Todos', N'Reportes', N'Todos los reportes y exportaciones');
INSERT INTO [seg].[Permisos] ([Id], [Clave], [Modulo], [Descripcion]) VALUES ('7a6e0e98-25d0-f111-9518-28cdc462cb4c', N'Notificaciones.VerPropias', N'Sistema', N'Ver su bandeja de notificaciones');
INSERT INTO [seg].[Permisos] ([Id], [Clave], [Modulo], [Descripcion]) VALUES ('7b6e0e98-25d0-f111-9518-28cdc462cb4c', N'Auditoria.Ver', N'Sistema', N'Ver el historial completo de cambios académicos');
INSERT INTO [seg].[Permisos] ([Id], [Clave], [Modulo], [Descripcion]) VALUES ('7c6e0e98-25d0-f111-9518-28cdc462cb4c', N'Auditoria.VerAcceso', N'Sistema', N'Ver solo eventos de acceso (sin datos académicos)');
INSERT INTO [seg].[Permisos] ([Id], [Clave], [Modulo], [Descripcion]) VALUES ('7d6e0e98-25d0-f111-9518-28cdc462cb4c', N'Politicas.Gestionar', N'Sistema', N'Modificar políticas académicas configurables');
INSERT INTO [seg].[Permisos] ([Id], [Clave], [Modulo], [Descripcion]) VALUES ('7e6e0e98-25d0-f111-9518-28cdc462cb4c', N'Sistema.Configurar', N'Sistema', N'Configuración técnica del sistema');
INSERT INTO [seg].[Permisos] ([Id], [Clave], [Modulo], [Descripcion]) VALUES ('7f6e0e98-25d0-f111-9518-28cdc462cb4c', N'Respaldos.Ver', N'Sistema', N'Ver el estado de los respaldos');
INSERT INTO [seg].[Permisos] ([Id], [Clave], [Modulo], [Descripcion]) VALUES ('806e0e98-25d0-f111-9518-28cdc462cb4c', N'Respaldos.Gestionar', N'Sistema', N'Crear respaldos y verificar restauraciones');
GO
INSERT INTO [seg].[Personas] ([Id], [TipoDocumento], [NumeroDocumento], [Nombres], [Apellidos], [FechaNacimiento], [Telefono], [CorreoPersonal], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc]) VALUES ('23299621-58e7-fc05-19a5-24849dc6ef62', N'DNI', N'78544846', N'KEVIN MICHEL', N'MATEO GOMEZ', NULL, NULL, N'78544846@iestpjctello.edu.pe', 1, CONVERT(datetime2,N'2026-11-26T13:55:46.0000000',126), NULL);
INSERT INTO [seg].[Personas] ([Id], [TipoDocumento], [NumeroDocumento], [Nombres], [Apellidos], [FechaNacimiento], [Telefono], [CorreoPersonal], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc]) VALUES ('28511d47-d642-96d0-08e6-2b0b024d2824', N'DNI', N'72656570', N'ANDY JORDAN', N'JAUREGUI DOLORIER', NULL, NULL, N'72656570@iestpjctello.edu.pe', 1, CONVERT(datetime2,N'2026-11-26T13:55:46.0000000',126), NULL);
INSERT INTO [seg].[Personas] ([Id], [TipoDocumento], [NumeroDocumento], [Nombres], [Apellidos], [FechaNacimiento], [Telefono], [CorreoPersonal], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc]) VALUES ('cfc9fced-a285-ccc2-e0f2-2fe770c1f8ae', N'DNI', N'61802120', N'LEYDI XIOMARA', N'ANTEZANA HUAMANI', NULL, NULL, N'61802120@iestpjctello.edu.pe', 1, CONVERT(datetime2,N'2026-11-26T13:55:46.0000000',126), NULL);
INSERT INTO [seg].[Personas] ([Id], [TipoDocumento], [NumeroDocumento], [Nombres], [Apellidos], [FechaNacimiento], [Telefono], [CorreoPersonal], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc]) VALUES ('ab178197-7e1d-57a2-385d-33e9cde7b511', N'DNI', N'71001008', N'Elena Beatriz', N'Gómez Paredes', NULL, NULL, N'e.gomez@iestpjctello.edu.pe', 1, CONVERT(datetime2,N'2026-11-26T09:42:38.0000000',126), NULL);
INSERT INTO [seg].[Personas] ([Id], [TipoDocumento], [NumeroDocumento], [Nombres], [Apellidos], [FechaNacimiento], [Telefono], [CorreoPersonal], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc]) VALUES ('1acd495d-38ea-51ec-997e-37087d5354ba', N'DNI', N'40889900', N'Leonard', N'Canales', NULL, NULL, N'lecanales@iestpjctello.edu.pe', 1, CONVERT(datetime2,N'2026-11-29T10:31:51.0000000',126), NULL);
INSERT INTO [seg].[Personas] ([Id], [TipoDocumento], [NumeroDocumento], [Nombres], [Apellidos], [FechaNacimiento], [Telefono], [CorreoPersonal], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc]) VALUES ('695c3055-5083-0e58-947f-37a143a34059', N'DNI', N'12345678', N'Emiliano', N'Martínez Ramos', NULL, NULL, N'admin.evangelica@iestpjctello.edu.pe', 1, CONVERT(datetime2,N'2026-11-26T09:42:38.0000000',126), NULL);
INSERT INTO [seg].[Personas] ([Id], [TipoDocumento], [NumeroDocumento], [Nombres], [Apellidos], [FechaNacimiento], [Telefono], [CorreoPersonal], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc]) VALUES ('c6002e6b-68d0-34e4-ecb3-3d4aa68f9daf', N'DNI', N'60815266', N'KENNY ADAM', N'ALANYA CONDORI', NULL, NULL, N'60815266@iestpjctello.edu.pe', 1, CONVERT(datetime2,N'2026-11-26T13:55:46.0000000',126), NULL);
INSERT INTO [seg].[Personas] ([Id], [TipoDocumento], [NumeroDocumento], [Nombres], [Apellidos], [FechaNacimiento], [Telefono], [CorreoPersonal], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc]) VALUES ('b8e0f00d-0431-86b7-414e-4624224403be', N'DNI', N'40334455', N'Miguel Ángel', N'Huamán Ccahuana', NULL, NULL, N'm.huaman@iestpjctello.edu.pe', 1, CONVERT(datetime2,N'2026-11-26T09:42:38.0000000',126), NULL);
INSERT INTO [seg].[Personas] ([Id], [TipoDocumento], [NumeroDocumento], [Nombres], [Apellidos], [FechaNacimiento], [Telefono], [CorreoPersonal], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc]) VALUES ('0f6e31ea-894e-e272-5a06-469353334bfc', N'DNI', N'40667788', N'Carla', N'Ortiz', NULL, NULL, N'cortiz@iestpjctello.edu.pe', 1, CONVERT(datetime2,N'2026-11-29T10:31:51.0000000',126), NULL);
INSERT INTO [seg].[Personas] ([Id], [TipoDocumento], [NumeroDocumento], [Nombres], [Apellidos], [FechaNacimiento], [Telefono], [CorreoPersonal], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc]) VALUES ('e951ec71-8573-05e6-d62a-4a07e8d480bb', N'DNI', N'71361015', N'JORDAN ISMAEL', N'MORENO CUTIPA', NULL, NULL, N'71361015@iestpjctello.edu.pe', 1, CONVERT(datetime2,N'2026-11-26T13:55:46.0000000',126), NULL);
INSERT INTO [seg].[Personas] ([Id], [TipoDocumento], [NumeroDocumento], [Nombres], [Apellidos], [FechaNacimiento], [Telefono], [CorreoPersonal], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc]) VALUES ('0d49e3d0-5482-59ed-b883-4da9ad055c2a', N'DNI', N'71001007', N'Ricardo Alonso', N'Chávez Quispe', NULL, NULL, N'r.chavez@iestpjctello.edu.pe', 1, CONVERT(datetime2,N'2026-11-26T09:42:38.0000000',126), NULL);
INSERT INTO [seg].[Personas] ([Id], [TipoDocumento], [NumeroDocumento], [Nombres], [Apellidos], [FechaNacimiento], [Telefono], [CorreoPersonal], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc]) VALUES ('eb56cb59-a336-171a-816e-595e1bcdd773', N'DNI', N'71182369', N'ANGELINE MAILYN', N'LINDO GARCIA', NULL, NULL, N'71182369@iestpjctello.edu.pe', 1, CONVERT(datetime2,N'2026-11-26T13:55:46.0000000',126), NULL);
INSERT INTO [seg].[Personas] ([Id], [TipoDocumento], [NumeroDocumento], [Nombres], [Apellidos], [FechaNacimiento], [Telefono], [CorreoPersonal], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc]) VALUES ('def16335-9232-b439-c09b-630a5846f048', N'DNI', N'71429182', N'LUIS ALEJANDRO', N'BELLIDO TAPARA', NULL, NULL, N'71429182@iestpjctello.edu.pe', 1, CONVERT(datetime2,N'2026-11-26T13:55:46.0000000',126), NULL);
INSERT INTO [seg].[Personas] ([Id], [TipoDocumento], [NumeroDocumento], [Nombres], [Apellidos], [FechaNacimiento], [Telefono], [CorreoPersonal], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc]) VALUES ('aebbd516-ac4a-de93-f9de-6a216d9f1c39', N'DNI', N'40223344', N'Lucía Fernanda', N'Quispe Mamani', NULL, NULL, N'l.quispe@iestpjctello.edu.pe', 1, CONVERT(datetime2,N'2026-11-26T09:42:38.0000000',126), NULL);
INSERT INTO [seg].[Personas] ([Id], [TipoDocumento], [NumeroDocumento], [Nombres], [Apellidos], [FechaNacimiento], [Telefono], [CorreoPersonal], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc]) VALUES ('cb678ea6-3dc6-8062-e937-6a9bfd3e5b57', N'DNI', N'41001122', N'Humberto Pablo', N'Vega Cruz', NULL, NULL, N'hvega@iestpjctello.edu.pe', 1, CONVERT(datetime2,N'2026-11-29T10:31:51.0000000',126), NULL);
INSERT INTO [seg].[Personas] ([Id], [TipoDocumento], [NumeroDocumento], [Nombres], [Apellidos], [FechaNacimiento], [Telefono], [CorreoPersonal], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc]) VALUES ('1784ebf9-75b4-125d-d0f9-6c8dd7924458', N'DNI', N'40556677', N'Miguel Angel', N'Chipana Barrientos', NULL, NULL, N'mchipana@iestpjctello.edu.pe', 1, CONVERT(datetime2,N'2026-11-29T10:31:51.0000000',126), NULL);
INSERT INTO [seg].[Personas] ([Id], [TipoDocumento], [NumeroDocumento], [Nombres], [Apellidos], [FechaNacimiento], [Telefono], [CorreoPersonal], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc]) VALUES ('59eebd14-4fae-4d46-7b70-7431a706f476', N'DNI', N'60814957', N'ANGHELLO GHERRARD', N'BALDARRAGO HERNANDEZ', NULL, NULL, N'60814957@iestpjctello.edu.pe', 1, CONVERT(datetime2,N'2026-11-26T13:55:46.0000000',126), NULL);
INSERT INTO [seg].[Personas] ([Id], [TipoDocumento], [NumeroDocumento], [Nombres], [Apellidos], [FechaNacimiento], [Telefono], [CorreoPersonal], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc]) VALUES ('4788e323-bf30-789b-813c-7af54a7d9901', N'DNI', N'71001004', N'Sofía Alejandra', N'Castillo Navarro', NULL, NULL, N's.castillo@iestpjctello.edu.pe', 1, CONVERT(datetime2,N'2026-11-26T09:42:38.0000000',126), NULL);
INSERT INTO [seg].[Personas] ([Id], [TipoDocumento], [NumeroDocumento], [Nombres], [Apellidos], [FechaNacimiento], [Telefono], [CorreoPersonal], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc]) VALUES ('dbb67479-777f-7ad6-a2b1-7d139da53df5', N'DNI', N'75281680', N'ANDRES NICOLAS', N'CAMPOS DELGADO', NULL, NULL, N'75281680@iestpjctello.edu.pe', 1, CONVERT(datetime2,N'2026-11-26T13:55:46.0000000',126), NULL);
INSERT INTO [seg].[Personas] ([Id], [TipoDocumento], [NumeroDocumento], [Nombres], [Apellidos], [FechaNacimiento], [Telefono], [CorreoPersonal], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc]) VALUES ('2ceae6ac-c34a-3a89-20e8-7e6f5d4dd77f', N'DNI', N'61270751', N'JEFFERSON DANTE', N'CRUZ CCAHUAY', NULL, NULL, N'61270751@iestpjctello.edu.pe', 1, CONVERT(datetime2,N'2026-11-26T13:55:46.0000000',126), NULL);
INSERT INTO [seg].[Personas] ([Id], [TipoDocumento], [NumeroDocumento], [Nombres], [Apellidos], [FechaNacimiento], [Telefono], [CorreoPersonal], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc]) VALUES ('d1b65a87-0d77-4736-b965-84b0fdb0eb24', N'DNI', N'70111204', N'Valeria Nicole', N'Santos Quispe', NULL, NULL, NULL, 0, CONVERT(datetime2,N'2026-10-29T17:41:34.3430000',126), NULL);
INSERT INTO [seg].[Personas] ([Id], [TipoDocumento], [NumeroDocumento], [Nombres], [Apellidos], [FechaNacimiento], [Telefono], [CorreoPersonal], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc]) VALUES ('0120419b-dabe-3fcb-6d4c-8e8dc1b38317', N'DNI', N'71001003', N'Diego Armando', N'Torres Mendoza', NULL, NULL, N'd.torres@iestpjctello.edu.pe', 1, CONVERT(datetime2,N'2026-11-26T09:42:38.0000000',126), NULL);
INSERT INTO [seg].[Personas] ([Id], [TipoDocumento], [NumeroDocumento], [Nombres], [Apellidos], [FechaNacimiento], [Telefono], [CorreoPersonal], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc]) VALUES ('4d58828f-1a9f-41d7-a37a-9023dc773f92', N'DNI', N'10000001', N'Carlos Alberto', N'Mendoza Ríos', NULL, NULL, NULL, 0, CONVERT(datetime2,N'2026-10-29T17:41:34.3430000',126), NULL);
INSERT INTO [seg].[Personas] ([Id], [TipoDocumento], [NumeroDocumento], [Nombres], [Apellidos], [FechaNacimiento], [Telefono], [CorreoPersonal], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc]) VALUES ('3e67d10f-dc74-331f-63af-93754d9eb563', N'DNI', N'71001005', N'Kevin Anderson', N'Vargas Llosa', NULL, NULL, N'k.vargas@iestpjctello.edu.pe', 1, CONVERT(datetime2,N'2026-11-26T09:42:38.0000000',126), NULL);
INSERT INTO [seg].[Personas] ([Id], [TipoDocumento], [NumeroDocumento], [Nombres], [Apellidos], [FechaNacimiento], [Telefono], [CorreoPersonal], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc]) VALUES ('6b7c4fa6-3fcd-2f69-e861-960f706fa67e', N'DNI', N'75896529', N'CARLOS JAVIER', N'HILARIO QUISPE', NULL, NULL, N'75896529@iestpjctello.edu.pe', 1, CONVERT(datetime2,N'2026-11-26T13:55:46.0000000',126), NULL);
INSERT INTO [seg].[Personas] ([Id], [TipoDocumento], [NumeroDocumento], [Nombres], [Apellidos], [FechaNacimiento], [Telefono], [CorreoPersonal], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc]) VALUES ('91fe989a-daff-c1da-a546-96516a66a79d', N'DNI', N'87654321', N'Rosa', N'Cáceres Vega', NULL, NULL, N'admin2@iestpjctello.edu.pe', 1, CONVERT(datetime2,N'2026-12-10T08:16:35.0000000',126), NULL);
INSERT INTO [seg].[Personas] ([Id], [TipoDocumento], [NumeroDocumento], [Nombres], [Apellidos], [FechaNacimiento], [Telefono], [CorreoPersonal], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc]) VALUES ('76e66d7e-16a1-85b2-d818-97919fc1e26d', N'DNI', N'77249114', N'JHOSSEPH', N'LEONEL MAYHUA GARCIA', NULL, NULL, N'77249114@iestpjctello.edu.pe', 1, CONVERT(datetime2,N'2026-11-26T13:55:46.0000000',126), NULL);
INSERT INTO [seg].[Personas] ([Id], [TipoDocumento], [NumeroDocumento], [Nombres], [Apellidos], [FechaNacimiento], [Telefono], [CorreoPersonal], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc]) VALUES ('54112026-c8af-cfac-1280-9807d07b9125', N'DNI', N'71684150', N'YARITZA LUCIANA', N'GARCIA COAQUIRA', NULL, NULL, N'71684150@iestpjctello.edu.pe', 1, CONVERT(datetime2,N'2026-11-26T13:55:46.0000000',126), NULL);
INSERT INTO [seg].[Personas] ([Id], [TipoDocumento], [NumeroDocumento], [Nombres], [Apellidos], [FechaNacimiento], [Telefono], [CorreoPersonal], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc]) VALUES ('510a4793-bccb-502e-376e-9d507435cbde', N'DNI', N'71001001', N'Juan Carlos', N'Pérez Gómez', NULL, NULL, N'j.perez@iestpjctello.edu.pe', 1, CONVERT(datetime2,N'2026-11-26T09:42:38.0000000',126), NULL);
INSERT INTO [seg].[Personas] ([Id], [TipoDocumento], [NumeroDocumento], [Nombres], [Apellidos], [FechaNacimiento], [Telefono], [CorreoPersonal], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc]) VALUES ('90ba2b31-38ca-bff6-ff21-a119e876b048', N'DNI', N'40445566', N'Rosa Elena', N'Salazar Paredes', NULL, NULL, N'r.salazar@iestpjctello.edu.pe', 1, CONVERT(datetime2,N'2026-11-26T09:42:38.0000000',126), NULL);
INSERT INTO [seg].[Personas] ([Id], [TipoDocumento], [NumeroDocumento], [Nombres], [Apellidos], [FechaNacimiento], [Telefono], [CorreoPersonal], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc]) VALUES ('45ad18b2-37d7-0b55-541f-aa861711b203', N'DNI', N'73158095', N'CESAR JUSSEF JERONIMO', N'HIDALGO VARGAS', NULL, NULL, N'73158095@iestpjctello.edu.pe', 1, CONVERT(datetime2,N'2026-11-26T13:55:46.0000000',126), NULL);
INSERT INTO [seg].[Personas] ([Id], [TipoDocumento], [NumeroDocumento], [Nombres], [Apellidos], [FechaNacimiento], [Telefono], [CorreoPersonal], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc]) VALUES ('9f074bd7-a0bd-301b-6c5b-ac96384a625c', N'DNI', N'70591858', N'LORENA PRISSILLA', N'EVANGELISTA VASQUEZ', NULL, NULL, N'70591858@iestpjctello.edu.pe', 1, CONVERT(datetime2,N'2026-11-26T13:55:46.0000000',126), NULL);
INSERT INTO [seg].[Personas] ([Id], [TipoDocumento], [NumeroDocumento], [Nombres], [Apellidos], [FechaNacimiento], [Telefono], [CorreoPersonal], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc]) VALUES ('78679a5e-ff73-e511-0c30-ad9981415a7e', N'DNI', N'77539174', N'KEVIN', N'HUAMANI RIPAS', NULL, NULL, N'77539174@iestpjctello.edu.pe', 1, CONVERT(datetime2,N'2026-11-26T13:55:46.0000000',126), NULL);
INSERT INTO [seg].[Personas] ([Id], [TipoDocumento], [NumeroDocumento], [Nombres], [Apellidos], [FechaNacimiento], [Telefono], [CorreoPersonal], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc]) VALUES ('f1001f9e-dd61-7fba-91a0-b44fc8041a81', N'DNI', N'71001006', N'María Fernanda', N'Flores Cárdenas', NULL, NULL, N'm.flores@iestpjctello.edu.pe', 0, CONVERT(datetime2,N'2026-11-26T09:42:38.0000000',126), NULL);
INSERT INTO [seg].[Personas] ([Id], [TipoDocumento], [NumeroDocumento], [Nombres], [Apellidos], [FechaNacimiento], [Telefono], [CorreoPersonal], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc]) VALUES ('84c6925e-f4e7-4fc5-b55f-bb5d0dc8bcae', N'DNI', N'71001002', N'Ana María', N'Rojas Valdivia', NULL, NULL, N'a.rojas@iestpjctello.edu.pe', 1, CONVERT(datetime2,N'2026-11-26T09:42:38.0000000',126), NULL);
INSERT INTO [seg].[Personas] ([Id], [TipoDocumento], [NumeroDocumento], [Nombres], [Apellidos], [FechaNacimiento], [Telefono], [CorreoPersonal], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc]) VALUES ('f753e9c8-c737-ff72-35ed-c29fe3fc87e9', N'DNI', N'40990011', N'Miguel Mauro', N'Culi Janampa', NULL, NULL, N'mculi@iestpjctello.edu.pe', 1, CONVERT(datetime2,N'2026-11-29T10:31:51.0000000',126), NULL);
INSERT INTO [seg].[Personas] ([Id], [TipoDocumento], [NumeroDocumento], [Nombres], [Apellidos], [FechaNacimiento], [Telefono], [CorreoPersonal], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc]) VALUES ('57f0e9ac-cb13-977e-61c3-ca884f2e0436', N'DNI', N'40778899', N'J.', N'Zúñiga', NULL, NULL, N'jzuniga@iestpjctello.edu.pe', 1, CONVERT(datetime2,N'2026-11-29T10:31:51.0000000',126), NULL);
INSERT INTO [seg].[Personas] ([Id], [TipoDocumento], [NumeroDocumento], [Nombres], [Apellidos], [FechaNacimiento], [Telefono], [CorreoPersonal], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc]) VALUES ('a66c8b76-3cde-a981-df9c-cd27f4596e3f', N'DNI', N'40112233', N'Carlos Alberto', N'Mendoza Ríos', NULL, NULL, N'c.mendoza@iestpjctello.edu.pe', 1, CONVERT(datetime2,N'2026-11-26T09:42:38.0000000',126), NULL);
INSERT INTO [seg].[Personas] ([Id], [TipoDocumento], [NumeroDocumento], [Nombres], [Apellidos], [FechaNacimiento], [Telefono], [CorreoPersonal], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc]) VALUES ('9c9a63d9-4851-20a8-bd9c-f6835b43b488', N'DNI', N'72801947', N'FIORELA ANGELA', N'LUQUE MALLQUI', NULL, NULL, N'72801947@iestpjctello.edu.pe', 1, CONVERT(datetime2,N'2026-11-26T13:55:46.0000000',126), NULL);
INSERT INTO [seg].[Personas] ([Id], [TipoDocumento], [NumeroDocumento], [Nombres], [Apellidos], [FechaNacimiento], [Telefono], [CorreoPersonal], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc]) VALUES ('6a9f3c8a-7d72-4371-b5f2-f9aa90b00a4c', N'DNI', N'40111222', N'María Elena', N'Quispe Huamán', NULL, NULL, NULL, 0, CONVERT(datetime2,N'2026-10-29T17:41:34.3430000',126), NULL);
GO
INSERT INTO [seg].[Roles] ([Id], [Nombre], [Descripcion], [EsDelSistema]) VALUES ('4c6e0e98-25d0-f111-9518-28cdc462cb4c', N'Alumno', N'Consulta solo su información académica y su perfil.', 1);
INSERT INTO [seg].[Roles] ([Id], [Nombre], [Descripcion], [EsDelSistema]) VALUES ('4d6e0e98-25d0-f111-9518-28cdc462cb4c', N'Docente', N'Registra notas y asistencia de sus secciones asignadas.', 1);
INSERT INTO [seg].[Roles] ([Id], [Nombre], [Descripcion], [EsDelSistema]) VALUES ('4f6e0e98-25d0-f111-9518-28cdc462cb4c', N'Administrador', N'Rol técnico: cuentas, respaldos y configuración. No ve ni edita notas.', 1);
GO
INSERT INTO [seg].[RolesPermisos] ([RolId], [PermisoId]) VALUES ('4c6e0e98-25d0-f111-9518-28cdc462cb4c', '506e0e98-25d0-f111-9518-28cdc462cb4c');
INSERT INTO [seg].[RolesPermisos] ([RolId], [PermisoId]) VALUES ('4c6e0e98-25d0-f111-9518-28cdc462cb4c', '516e0e98-25d0-f111-9518-28cdc462cb4c');
INSERT INTO [seg].[RolesPermisos] ([RolId], [PermisoId]) VALUES ('4c6e0e98-25d0-f111-9518-28cdc462cb4c', '526e0e98-25d0-f111-9518-28cdc462cb4c');
INSERT INTO [seg].[RolesPermisos] ([RolId], [PermisoId]) VALUES ('4c6e0e98-25d0-f111-9518-28cdc462cb4c', '536e0e98-25d0-f111-9518-28cdc462cb4c');
INSERT INTO [seg].[RolesPermisos] ([RolId], [PermisoId]) VALUES ('4c6e0e98-25d0-f111-9518-28cdc462cb4c', '546e0e98-25d0-f111-9518-28cdc462cb4c');
INSERT INTO [seg].[RolesPermisos] ([RolId], [PermisoId]) VALUES ('4c6e0e98-25d0-f111-9518-28cdc462cb4c', '686e0e98-25d0-f111-9518-28cdc462cb4c');
INSERT INTO [seg].[RolesPermisos] ([RolId], [PermisoId]) VALUES ('4c6e0e98-25d0-f111-9518-28cdc462cb4c', '6d6e0e98-25d0-f111-9518-28cdc462cb4c');
INSERT INTO [seg].[RolesPermisos] ([RolId], [PermisoId]) VALUES ('4c6e0e98-25d0-f111-9518-28cdc462cb4c', '706e0e98-25d0-f111-9518-28cdc462cb4c');
INSERT INTO [seg].[RolesPermisos] ([RolId], [PermisoId]) VALUES ('4c6e0e98-25d0-f111-9518-28cdc462cb4c', '786e0e98-25d0-f111-9518-28cdc462cb4c');
INSERT INTO [seg].[RolesPermisos] ([RolId], [PermisoId]) VALUES ('4c6e0e98-25d0-f111-9518-28cdc462cb4c', '7a6e0e98-25d0-f111-9518-28cdc462cb4c');
INSERT INTO [seg].[RolesPermisos] ([RolId], [PermisoId]) VALUES ('4d6e0e98-25d0-f111-9518-28cdc462cb4c', '506e0e98-25d0-f111-9518-28cdc462cb4c');
INSERT INTO [seg].[RolesPermisos] ([RolId], [PermisoId]) VALUES ('4d6e0e98-25d0-f111-9518-28cdc462cb4c', '516e0e98-25d0-f111-9518-28cdc462cb4c');
INSERT INTO [seg].[RolesPermisos] ([RolId], [PermisoId]) VALUES ('4d6e0e98-25d0-f111-9518-28cdc462cb4c', '526e0e98-25d0-f111-9518-28cdc462cb4c');
INSERT INTO [seg].[RolesPermisos] ([RolId], [PermisoId]) VALUES ('4d6e0e98-25d0-f111-9518-28cdc462cb4c', '536e0e98-25d0-f111-9518-28cdc462cb4c');
INSERT INTO [seg].[RolesPermisos] ([RolId], [PermisoId]) VALUES ('4d6e0e98-25d0-f111-9518-28cdc462cb4c', '546e0e98-25d0-f111-9518-28cdc462cb4c');
INSERT INTO [seg].[RolesPermisos] ([RolId], [PermisoId]) VALUES ('4d6e0e98-25d0-f111-9518-28cdc462cb4c', '5b6e0e98-25d0-f111-9518-28cdc462cb4c');
INSERT INTO [seg].[RolesPermisos] ([RolId], [PermisoId]) VALUES ('4d6e0e98-25d0-f111-9518-28cdc462cb4c', '626e0e98-25d0-f111-9518-28cdc462cb4c');
INSERT INTO [seg].[RolesPermisos] ([RolId], [PermisoId]) VALUES ('4d6e0e98-25d0-f111-9518-28cdc462cb4c', '636e0e98-25d0-f111-9518-28cdc462cb4c');
INSERT INTO [seg].[RolesPermisos] ([RolId], [PermisoId]) VALUES ('4d6e0e98-25d0-f111-9518-28cdc462cb4c', '666e0e98-25d0-f111-9518-28cdc462cb4c');
INSERT INTO [seg].[RolesPermisos] ([RolId], [PermisoId]) VALUES ('4d6e0e98-25d0-f111-9518-28cdc462cb4c', '676e0e98-25d0-f111-9518-28cdc462cb4c');
INSERT INTO [seg].[RolesPermisos] ([RolId], [PermisoId]) VALUES ('4d6e0e98-25d0-f111-9518-28cdc462cb4c', '6b6e0e98-25d0-f111-9518-28cdc462cb4c');
INSERT INTO [seg].[RolesPermisos] ([RolId], [PermisoId]) VALUES ('4d6e0e98-25d0-f111-9518-28cdc462cb4c', '6c6e0e98-25d0-f111-9518-28cdc462cb4c');
INSERT INTO [seg].[RolesPermisos] ([RolId], [PermisoId]) VALUES ('4d6e0e98-25d0-f111-9518-28cdc462cb4c', '726e0e98-25d0-f111-9518-28cdc462cb4c');
INSERT INTO [seg].[RolesPermisos] ([RolId], [PermisoId]) VALUES ('4d6e0e98-25d0-f111-9518-28cdc462cb4c', '786e0e98-25d0-f111-9518-28cdc462cb4c');
INSERT INTO [seg].[RolesPermisos] ([RolId], [PermisoId]) VALUES ('4d6e0e98-25d0-f111-9518-28cdc462cb4c', '7a6e0e98-25d0-f111-9518-28cdc462cb4c');
INSERT INTO [seg].[RolesPermisos] ([RolId], [PermisoId]) VALUES ('4f6e0e98-25d0-f111-9518-28cdc462cb4c', '506e0e98-25d0-f111-9518-28cdc462cb4c');
INSERT INTO [seg].[RolesPermisos] ([RolId], [PermisoId]) VALUES ('4f6e0e98-25d0-f111-9518-28cdc462cb4c', '516e0e98-25d0-f111-9518-28cdc462cb4c');
INSERT INTO [seg].[RolesPermisos] ([RolId], [PermisoId]) VALUES ('4f6e0e98-25d0-f111-9518-28cdc462cb4c', '526e0e98-25d0-f111-9518-28cdc462cb4c');
INSERT INTO [seg].[RolesPermisos] ([RolId], [PermisoId]) VALUES ('4f6e0e98-25d0-f111-9518-28cdc462cb4c', '536e0e98-25d0-f111-9518-28cdc462cb4c');
INSERT INTO [seg].[RolesPermisos] ([RolId], [PermisoId]) VALUES ('4f6e0e98-25d0-f111-9518-28cdc462cb4c', '546e0e98-25d0-f111-9518-28cdc462cb4c');
INSERT INTO [seg].[RolesPermisos] ([RolId], [PermisoId]) VALUES ('4f6e0e98-25d0-f111-9518-28cdc462cb4c', '576e0e98-25d0-f111-9518-28cdc462cb4c');
INSERT INTO [seg].[RolesPermisos] ([RolId], [PermisoId]) VALUES ('4f6e0e98-25d0-f111-9518-28cdc462cb4c', '586e0e98-25d0-f111-9518-28cdc462cb4c');
INSERT INTO [seg].[RolesPermisos] ([RolId], [PermisoId]) VALUES ('4f6e0e98-25d0-f111-9518-28cdc462cb4c', '596e0e98-25d0-f111-9518-28cdc462cb4c');
INSERT INTO [seg].[RolesPermisos] ([RolId], [PermisoId]) VALUES ('4f6e0e98-25d0-f111-9518-28cdc462cb4c', '5a6e0e98-25d0-f111-9518-28cdc462cb4c');
INSERT INTO [seg].[RolesPermisos] ([RolId], [PermisoId]) VALUES ('4f6e0e98-25d0-f111-9518-28cdc462cb4c', '7a6e0e98-25d0-f111-9518-28cdc462cb4c');
INSERT INTO [seg].[RolesPermisos] ([RolId], [PermisoId]) VALUES ('4f6e0e98-25d0-f111-9518-28cdc462cb4c', '7c6e0e98-25d0-f111-9518-28cdc462cb4c');
INSERT INTO [seg].[RolesPermisos] ([RolId], [PermisoId]) VALUES ('4f6e0e98-25d0-f111-9518-28cdc462cb4c', '7d6e0e98-25d0-f111-9518-28cdc462cb4c');
INSERT INTO [seg].[RolesPermisos] ([RolId], [PermisoId]) VALUES ('4f6e0e98-25d0-f111-9518-28cdc462cb4c', '7e6e0e98-25d0-f111-9518-28cdc462cb4c');
INSERT INTO [seg].[RolesPermisos] ([RolId], [PermisoId]) VALUES ('4f6e0e98-25d0-f111-9518-28cdc462cb4c', '7f6e0e98-25d0-f111-9518-28cdc462cb4c');
INSERT INTO [seg].[RolesPermisos] ([RolId], [PermisoId]) VALUES ('4f6e0e98-25d0-f111-9518-28cdc462cb4c', '806e0e98-25d0-f111-9518-28cdc462cb4c');
GO
GO
GO
INSERT INTO [seg].[TokensRecuperacion] ([Id], [UsuarioId], [TokenHash], [TokenSalt], [CreadoUtc], [ExpiraUtc], [Intentos], [VerificadoUtc], [UsadoUtc]) VALUES ('28986963-ae22-4e0c-af2c-441931c21d9e', '94595b7f-d1e1-92bb-645f-6cb4b0cc93e9', 0xDB8A45354ABDBFCD0D41C418008082483209196360BDBD3822A6C8CA3E6AEB6B, 0x9DC81A1A5F0E073CF87E5BF5C9E3DE7877C1648AEF1197B34CDBF8BB91569302, CONVERT(datetime2,N'2026-12-22T16:05:34.5310000',126), CONVERT(datetime2,N'2026-12-22T16:20:34.5310000',126), 0, NULL, CONVERT(datetime2,N'2026-12-22T16:24:48.3250000',126));
INSERT INTO [seg].[TokensRecuperacion] ([Id], [UsuarioId], [TokenHash], [TokenSalt], [CreadoUtc], [ExpiraUtc], [Intentos], [VerificadoUtc], [UsadoUtc]) VALUES ('db16149c-ae07-4e70-8275-69c501a6a93a', '94595b7f-d1e1-92bb-645f-6cb4b0cc93e9', 0xFD361B02F84C6251FF256D93D7B6F8208161D85664DE6974DBAF862CF310EAB3, 0xE5BF3F2E305955770DC5D596AE4DE1D2D3B6EDBF18EC2E5D704F801304E3259D, CONVERT(datetime2,N'2026-12-22T16:29:28.0370000',126), CONVERT(datetime2,N'2026-12-22T16:44:28.0370000',126), 0, NULL, CONVERT(datetime2,N'2026-12-22T16:31:19.5570000',126));
INSERT INTO [seg].[TokensRecuperacion] ([Id], [UsuarioId], [TokenHash], [TokenSalt], [CreadoUtc], [ExpiraUtc], [Intentos], [VerificadoUtc], [UsadoUtc]) VALUES ('159938cf-67da-4347-a15f-75c7bf9b1c21', '94595b7f-d1e1-92bb-645f-6cb4b0cc93e9', 0x05D4095DED7B4329927B87E9F8D57C4D3FBA0AF6C4025161E54093C88CE8EEA9, 0x3ECB486270C7F048F17823AD693FB920CBA57A10F4538162AA6A1C342232F9A2, CONVERT(datetime2,N'2026-12-22T16:31:19.5570000',126), CONVERT(datetime2,N'2026-12-22T16:46:19.5570000',126), 0, NULL, CONVERT(datetime2,N'2026-12-22T17:50:43.6840000',126));
INSERT INTO [seg].[TokensRecuperacion] ([Id], [UsuarioId], [TokenHash], [TokenSalt], [CreadoUtc], [ExpiraUtc], [Intentos], [VerificadoUtc], [UsadoUtc]) VALUES ('00faf647-7431-4199-b000-c3b53dd8426b', '94595b7f-d1e1-92bb-645f-6cb4b0cc93e9', 0xF2C430C2D2C69DD5B5C52A51422247D92397264569DCB27A8DCDEEDA16C34291, 0x7527966FA9F1A0DE37686B2E716FA71439E7584088E77EBC8A9DF15740B5F8DB, CONVERT(datetime2,N'2026-12-22T16:03:52.7540000',126), CONVERT(datetime2,N'2026-12-22T16:18:52.7540000',126), 0, NULL, CONVERT(datetime2,N'2026-12-22T16:05:34.5260000',126));
INSERT INTO [seg].[TokensRecuperacion] ([Id], [UsuarioId], [TokenHash], [TokenSalt], [CreadoUtc], [ExpiraUtc], [Intentos], [VerificadoUtc], [UsadoUtc]) VALUES ('e5b68c18-d83c-4d6c-a730-df06eaaac38f', '94595b7f-d1e1-92bb-645f-6cb4b0cc93e9', 0x896AED526593A4168AE133AD10A59823D620541B3F00D46A566026100587DBD6, 0xFB09AB7EA7C34BF5636F1B7D31DBF6BBB82C61179D9926A363ABAFBC4318DB02, CONVERT(datetime2,N'2026-12-22T17:50:43.6990000',126), CONVERT(datetime2,N'2026-12-22T18:05:43.6990000',126), 0, NULL, NULL);
INSERT INTO [seg].[TokensRecuperacion] ([Id], [UsuarioId], [TokenHash], [TokenSalt], [CreadoUtc], [ExpiraUtc], [Intentos], [VerificadoUtc], [UsadoUtc]) VALUES ('5f286c59-470d-4aa6-9fef-e376faf80176', '94595b7f-d1e1-92bb-645f-6cb4b0cc93e9', 0x7152A719C8FD6980F51D38F4388994B43841751468C839EA4EB063782DB0003A, 0xF48E52CFA62B49559D8563A97555F3884D5A66AF126D139487281E2346E2FB7E, CONVERT(datetime2,N'2026-12-22T16:24:48.3250000',126), CONVERT(datetime2,N'2026-12-22T16:39:48.3250000',126), 0, NULL, CONVERT(datetime2,N'2026-12-22T16:29:28.0350000',126));
GO
INSERT INTO [seg].[Usuarios] ([Id], [PersonaId], [CodigoInstitucional], [CorreoInstitucional], [PasswordHash], [PasswordSalt], [PasswordAlgoritmo], [PasswordIteraciones], [RequiereCambioPassword], [PasswordCambiadaUtc], [IntentosFallidos], [BloqueadoHastaUtc], [UltimoAccesoUtc], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc]) VALUES ('14d76a4e-20e9-8ff9-e6cb-0e27731325be', '510a4793-bccb-502e-376e-9d507435cbde', N'71001001', N'j.perez@iestpjctello.edu.pe', 0xC88EEF3AE1BD5B51F57867F4DEE51F290105DD6D45E71FB73AE0EFE6FC70F543, 0x3333333333333333333333333333333333333333333333333333333333333333, N'SHA2-256-UTF8-SALT', 100000, 0, NULL, 0, NULL, CONVERT(datetime2,N'2026-11-28T20:32:21.0000000',126), 1, CONVERT(datetime2,N'2026-11-26T09:42:38.0000000',126), NULL);
INSERT INTO [seg].[Usuarios] ([Id], [PersonaId], [CodigoInstitucional], [CorreoInstitucional], [PasswordHash], [PasswordSalt], [PasswordAlgoritmo], [PasswordIteraciones], [RequiereCambioPassword], [PasswordCambiadaUtc], [IntentosFallidos], [BloqueadoHastaUtc], [UltimoAccesoUtc], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc]) VALUES ('0692bd69-4395-31a2-a618-14d437c23c70', 'a66c8b76-3cde-a981-df9c-cd27f4596e3f', N'40112233', N'c.mendoza@iestpjctello.edu.pe', 0x2F47A0E8E5F742F11A2AE6F5C14BF565636B72E40ACFDBFC277E828D9BDF877F, 0x3232323232323232323232323232323232323232323232323232323232323232, N'SHA2-256-UTF8-SALT', 100000, 0, NULL, 0, NULL, CONVERT(datetime2,N'2026-11-28T20:19:49.0000000',126), 1, CONVERT(datetime2,N'2026-11-26T09:42:38.0000000',126), NULL);
INSERT INTO [seg].[Usuarios] ([Id], [PersonaId], [CodigoInstitucional], [CorreoInstitucional], [PasswordHash], [PasswordSalt], [PasswordAlgoritmo], [PasswordIteraciones], [RequiereCambioPassword], [PasswordCambiadaUtc], [IntentosFallidos], [BloqueadoHastaUtc], [UltimoAccesoUtc], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc]) VALUES ('0fbf9924-6f8e-aa86-f1c6-21e917f5becb', 'c6002e6b-68d0-34e4-ecb3-3d4aa68f9daf', N'60815266', N'60815266@iestpjctello.edu.pe', 0x9A5D0225BBBAC341BD6A3FB8134D65E5DC7B79B6B403928201A340B01F51DB90, 0x3163656665623235373538653661323963313430346534313436623165333035, N'SHA2-256-UTF8-SALT', 100000, 0, NULL, 0, NULL, NULL, 1, CONVERT(datetime2,N'2026-11-26T13:55:46.0000000',126), NULL);
INSERT INTO [seg].[Usuarios] ([Id], [PersonaId], [CodigoInstitucional], [CorreoInstitucional], [PasswordHash], [PasswordSalt], [PasswordAlgoritmo], [PasswordIteraciones], [RequiereCambioPassword], [PasswordCambiadaUtc], [IntentosFallidos], [BloqueadoHastaUtc], [UltimoAccesoUtc], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc]) VALUES ('d8576175-c09c-a6c7-5b2f-29ff830e8a45', 'dbb67479-777f-7ad6-a2b1-7d139da53df5', N'75281680', N'75281680@iestpjctello.edu.pe', 0x0EB0316A5B5C5866B89FE22FDFAB2B8F1F3809A663D896CF30ADBCAEC3F00563, 0x6439353936383134363937346435343230613833626435356235383136353261, N'SHA2-256-UTF8-SALT', 100000, 0, NULL, 0, NULL, NULL, 1, CONVERT(datetime2,N'2026-11-26T13:55:46.0000000',126), NULL);
INSERT INTO [seg].[Usuarios] ([Id], [PersonaId], [CodigoInstitucional], [CorreoInstitucional], [PasswordHash], [PasswordSalt], [PasswordAlgoritmo], [PasswordIteraciones], [RequiereCambioPassword], [PasswordCambiadaUtc], [IntentosFallidos], [BloqueadoHastaUtc], [UltimoAccesoUtc], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc]) VALUES ('c740d787-ff64-603a-3b93-316f0a2a3d9d', '0f6e31ea-894e-e272-5a06-469353334bfc', N'40667788', N'cortiz@iestpjctello.edu.pe', 0xCFB825374619ADBAB6A0A2F4C56490EB52ECE0F468B9C6B6CE3F98139CFB6775, 0x3865646630383431396164393433663831356165633765633062353361323863, N'SHA2-256-UTF8-SALT', 100000, 0, NULL, 0, NULL, NULL, 1, CONVERT(datetime2,N'2026-11-29T10:31:51.0000000',126), NULL);
INSERT INTO [seg].[Usuarios] ([Id], [PersonaId], [CodigoInstitucional], [CorreoInstitucional], [PasswordHash], [PasswordSalt], [PasswordAlgoritmo], [PasswordIteraciones], [RequiereCambioPassword], [PasswordCambiadaUtc], [IntentosFallidos], [BloqueadoHastaUtc], [UltimoAccesoUtc], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc]) VALUES ('3bc8772d-1c2e-bf8e-d215-33b5f0d36a8f', '90ba2b31-38ca-bff6-ff21-a119e876b048', N'40445566', N'r.salazar@iestpjctello.edu.pe', 0x7D8DAF3526011FB89C9CFDD287156E09934D20E5244CCC16448951B8065D37B3, 0x3638323765306530656438616663643334613062613334373436383836653732, N'SHA2-256-UTF8-SALT', 100000, 0, NULL, 0, NULL, NULL, 1, CONVERT(datetime2,N'2026-11-26T09:42:38.0000000',126), NULL);
INSERT INTO [seg].[Usuarios] ([Id], [PersonaId], [CodigoInstitucional], [CorreoInstitucional], [PasswordHash], [PasswordSalt], [PasswordAlgoritmo], [PasswordIteraciones], [RequiereCambioPassword], [PasswordCambiadaUtc], [IntentosFallidos], [BloqueadoHastaUtc], [UltimoAccesoUtc], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc]) VALUES ('673db061-d1d6-d18c-160d-3bb2ab8e452c', '76e66d7e-16a1-85b2-d818-97919fc1e26d', N'77249114', N'77249114@iestpjctello.edu.pe', 0x29CBEA59B009EE42A218EFDA85871C39377E664318B253E8199E572BB0A3B7F3, 0x6636333936313265613765623432616531323339316534356635643332333066, N'SHA2-256-UTF8-SALT', 100000, 0, NULL, 0, NULL, NULL, 1, CONVERT(datetime2,N'2026-11-26T13:55:46.0000000',126), NULL);
INSERT INTO [seg].[Usuarios] ([Id], [PersonaId], [CodigoInstitucional], [CorreoInstitucional], [PasswordHash], [PasswordSalt], [PasswordAlgoritmo], [PasswordIteraciones], [RequiereCambioPassword], [PasswordCambiadaUtc], [IntentosFallidos], [BloqueadoHastaUtc], [UltimoAccesoUtc], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc]) VALUES ('a04771e0-d248-d3bd-0a3c-3fd7cca0693b', '0120419b-dabe-3fcb-6d4c-8e8dc1b38317', N'71001003', N'd.torres@iestpjctello.edu.pe', 0xF6066BDA3B95837616FEBD9E35D9891C338FD87F7042F8315FAC8162751761C3, 0x3838623638303036663964613634623136626264393061306435383430313233, N'SHA2-256-UTF8-SALT', 100000, 0, NULL, 0, NULL, NULL, 1, CONVERT(datetime2,N'2026-11-26T09:42:38.0000000',126), NULL);
INSERT INTO [seg].[Usuarios] ([Id], [PersonaId], [CodigoInstitucional], [CorreoInstitucional], [PasswordHash], [PasswordSalt], [PasswordAlgoritmo], [PasswordIteraciones], [RequiereCambioPassword], [PasswordCambiadaUtc], [IntentosFallidos], [BloqueadoHastaUtc], [UltimoAccesoUtc], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc]) VALUES ('e6a4ea01-fb2a-468c-5513-521866ecb957', '59eebd14-4fae-4d46-7b70-7431a706f476', N'60814957', N'60814957@iestpjctello.edu.pe', 0xBC62D158B47979511F2A03A5690F999D56E1859C8BDEEC19C89AB6FCA10C3BBF, 0x3338653034626633323239656437343537303666336130393563383636316563, N'SHA2-256-UTF8-SALT', 100000, 0, NULL, 0, NULL, NULL, 1, CONVERT(datetime2,N'2026-11-26T13:55:46.0000000',126), NULL);
INSERT INTO [seg].[Usuarios] ([Id], [PersonaId], [CodigoInstitucional], [CorreoInstitucional], [PasswordHash], [PasswordSalt], [PasswordAlgoritmo], [PasswordIteraciones], [RequiereCambioPassword], [PasswordCambiadaUtc], [IntentosFallidos], [BloqueadoHastaUtc], [UltimoAccesoUtc], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc]) VALUES ('16d9d942-6ca0-8d20-2a61-57d1f39cf41f', '54112026-c8af-cfac-1280-9807d07b9125', N'71684150', N'71684150@iestpjctello.edu.pe', 0x762EA01301574995178B872A2DA447F46C7B2A9AAACD8C9CA61B5943C52B7C76, 0x3362356533313761623430356163313565616266356462396534383330323938, N'SHA2-256-UTF8-SALT', 100000, 0, NULL, 0, NULL, NULL, 1, CONVERT(datetime2,N'2026-11-26T13:55:46.0000000',126), NULL);
INSERT INTO [seg].[Usuarios] ([Id], [PersonaId], [CodigoInstitucional], [CorreoInstitucional], [PasswordHash], [PasswordSalt], [PasswordAlgoritmo], [PasswordIteraciones], [RequiereCambioPassword], [PasswordCambiadaUtc], [IntentosFallidos], [BloqueadoHastaUtc], [UltimoAccesoUtc], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc]) VALUES ('3aeca78e-bc19-6184-f601-5d5014bc2360', 'f753e9c8-c737-ff72-35ed-c29fe3fc87e9', N'40990011', N'mculi@iestpjctello.edu.pe', 0x4CD0ED17F340395831D7843239F72B32F1C75FA7E9A073872846EB1972B1AC11, 0x6237616366383936653766323234653163303563663032613533383630373934, N'SHA2-256-UTF8-SALT', 100000, 0, NULL, 0, NULL, NULL, 1, CONVERT(datetime2,N'2026-11-29T10:31:51.0000000',126), NULL);
INSERT INTO [seg].[Usuarios] ([Id], [PersonaId], [CodigoInstitucional], [CorreoInstitucional], [PasswordHash], [PasswordSalt], [PasswordAlgoritmo], [PasswordIteraciones], [RequiereCambioPassword], [PasswordCambiadaUtc], [IntentosFallidos], [BloqueadoHastaUtc], [UltimoAccesoUtc], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc]) VALUES ('24f07976-d64c-7e2e-1894-5e0f4d1746ab', '57f0e9ac-cb13-977e-61c3-ca884f2e0436', N'40778899', N'jzuniga@iestpjctello.edu.pe', 0x57A489EA2BBFD232BD3D5F382F162087B8FA4531510D9F62EFC223208E1E584D, 0x3739333834386230343939323461346538346538643934656536303436646334, N'SHA2-256-UTF8-SALT', 100000, 0, NULL, 0, NULL, NULL, 1, CONVERT(datetime2,N'2026-11-29T10:31:51.0000000',126), NULL);
INSERT INTO [seg].[Usuarios] ([Id], [PersonaId], [CodigoInstitucional], [CorreoInstitucional], [PasswordHash], [PasswordSalt], [PasswordAlgoritmo], [PasswordIteraciones], [RequiereCambioPassword], [PasswordCambiadaUtc], [IntentosFallidos], [BloqueadoHastaUtc], [UltimoAccesoUtc], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc]) VALUES ('bc3d1435-d81b-eb91-009f-600bbeeb9ab0', '1784ebf9-75b4-125d-d0f9-6c8dd7924458', N'40556677', N'mchipana@iestpjctello.edu.pe', 0x66F64B46EDBE6F15294B71F539AB0F69BD03808CC51B4B344413415EE5A42347, 0x3561666633643865333963343963336138623131353733656662663734336633, N'SHA2-256-UTF8-SALT', 100000, 0, NULL, 0, NULL, NULL, 1, CONVERT(datetime2,N'2026-11-29T10:31:51.0000000',126), NULL);
INSERT INTO [seg].[Usuarios] ([Id], [PersonaId], [CodigoInstitucional], [CorreoInstitucional], [PasswordHash], [PasswordSalt], [PasswordAlgoritmo], [PasswordIteraciones], [RequiereCambioPassword], [PasswordCambiadaUtc], [IntentosFallidos], [BloqueadoHastaUtc], [UltimoAccesoUtc], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc]) VALUES ('194cb014-7c1d-4e4d-a011-63ccb39c5a9b', 'aebbd516-ac4a-de93-f9de-6a216d9f1c39', N'40223344', N'l.quispe@iestpjctello.edu.pe', 0xCB65120C426C09D9A1193E49AEBB2D9567176558866B2261E384CE95BA5DEA3E, 0x6365323030643463393330393537636530656165666336373564353839663439, N'SHA2-256-UTF8-SALT', 100000, 0, NULL, 0, NULL, NULL, 1, CONVERT(datetime2,N'2026-11-26T09:42:38.0000000',126), NULL);
INSERT INTO [seg].[Usuarios] ([Id], [PersonaId], [CodigoInstitucional], [CorreoInstitucional], [PasswordHash], [PasswordSalt], [PasswordAlgoritmo], [PasswordIteraciones], [RequiereCambioPassword], [PasswordCambiadaUtc], [IntentosFallidos], [BloqueadoHastaUtc], [UltimoAccesoUtc], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc]) VALUES ('2ede6103-8670-dce6-f32b-64a15fa5db38', '28511d47-d642-96d0-08e6-2b0b024d2824', N'72656570', N'72656570@iestpjctello.edu.pe', 0x7B6D782A63AFA3A4E673FA00DA0521A3EE188794D39D209343ABE4CE2D01F41B, 0x3862633932343334353938323034356334343866653965633634623666363434, N'SHA2-256-UTF8-SALT', 100000, 0, NULL, 0, NULL, NULL, 1, CONVERT(datetime2,N'2026-11-26T13:55:46.0000000',126), NULL);
INSERT INTO [seg].[Usuarios] ([Id], [PersonaId], [CodigoInstitucional], [CorreoInstitucional], [PasswordHash], [PasswordSalt], [PasswordAlgoritmo], [PasswordIteraciones], [RequiereCambioPassword], [PasswordCambiadaUtc], [IntentosFallidos], [BloqueadoHastaUtc], [UltimoAccesoUtc], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc]) VALUES ('ba88f5df-fe89-ca95-f070-6c06656d4f8c', 'eb56cb59-a336-171a-816e-595e1bcdd773', N'71182369', N'71182369@iestpjctello.edu.pe', 0xF74AA3BB5598091400CDE35AB7A384F969DDCD18BB83B14C99E88526B42C42FC, 0x3064333762376530656633353064653563303665396534303362643730343930, N'SHA2-256-UTF8-SALT', 100000, 0, NULL, 0, NULL, NULL, 1, CONVERT(datetime2,N'2026-11-26T13:55:46.0000000',126), NULL);
INSERT INTO [seg].[Usuarios] ([Id], [PersonaId], [CodigoInstitucional], [CorreoInstitucional], [PasswordHash], [PasswordSalt], [PasswordAlgoritmo], [PasswordIteraciones], [RequiereCambioPassword], [PasswordCambiadaUtc], [IntentosFallidos], [BloqueadoHastaUtc], [UltimoAccesoUtc], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc]) VALUES ('94595b7f-d1e1-92bb-645f-6cb4b0cc93e9', '6b7c4fa6-3fcd-2f69-e861-960f706fa67e', N'75896529', N'75896529@iestpjctello.edu.pe', 0x0BCBE0DB23266EF5397D7722A6345782C802D9031188AE0AF85E42FF864642D4, 0x3262313034303362663834346139646533323733373339303161336431353530, N'SHA2-256-UTF8-SALT', 100000, 0, NULL, 0, NULL, NULL, 1, CONVERT(datetime2,N'2026-11-26T13:55:46.0000000',126), NULL);
INSERT INTO [seg].[Usuarios] ([Id], [PersonaId], [CodigoInstitucional], [CorreoInstitucional], [PasswordHash], [PasswordSalt], [PasswordAlgoritmo], [PasswordIteraciones], [RequiereCambioPassword], [PasswordCambiadaUtc], [IntentosFallidos], [BloqueadoHastaUtc], [UltimoAccesoUtc], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc]) VALUES ('319c0fe1-94d6-42f2-8572-702dfb86e8c4', 'd1b65a87-0d77-4736-b965-84b0fdb0eb24', N'OLD-319C0FE194D642F2', NULL, 0xB7691D4FDE45B84143E1C732CDE97DEE4741146AE33D40F76C0BE2A1F38DC2E4, 0x2122232425262728292A2B2C2D2E2F30, N'SHA2-256', 100000, 0, NULL, 0, NULL, NULL, 0, CONVERT(datetime2,N'2026-10-29T17:41:34.3480000',126), NULL);
INSERT INTO [seg].[Usuarios] ([Id], [PersonaId], [CodigoInstitucional], [CorreoInstitucional], [PasswordHash], [PasswordSalt], [PasswordAlgoritmo], [PasswordIteraciones], [RequiereCambioPassword], [PasswordCambiadaUtc], [IntentosFallidos], [BloqueadoHastaUtc], [UltimoAccesoUtc], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc]) VALUES ('9dda21c1-fffd-265c-5a7b-72f817dec51c', 'b8e0f00d-0431-86b7-414e-4624224403be', N'40334455', N'm.huaman@iestpjctello.edu.pe', 0xF4316622A6E7C06525A9211DAD53B3C2F929EDAF11417B61D45FC2215EB8961C, 0x3936376430353261323562623637666330356364386534656562656164343764, N'SHA2-256-UTF8-SALT', 100000, 0, NULL, 0, NULL, NULL, 1, CONVERT(datetime2,N'2026-11-26T09:42:38.0000000',126), NULL);
INSERT INTO [seg].[Usuarios] ([Id], [PersonaId], [CodigoInstitucional], [CorreoInstitucional], [PasswordHash], [PasswordSalt], [PasswordAlgoritmo], [PasswordIteraciones], [RequiereCambioPassword], [PasswordCambiadaUtc], [IntentosFallidos], [BloqueadoHastaUtc], [UltimoAccesoUtc], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc]) VALUES ('6f5101d5-4c4c-edc9-5b1f-735be56cc560', '78679a5e-ff73-e511-0c30-ad9981415a7e', N'77539174', N'77539174@iestpjctello.edu.pe', 0x8991B528FDE9D88237BCB4DB4B7EC30CEC836E3E2490E112A1EA080F5C830B2E, 0x6163303437393932633930653430333237313532303664316365343364353466, N'SHA2-256-UTF8-SALT', 100000, 0, NULL, 0, NULL, NULL, 1, CONVERT(datetime2,N'2026-11-26T13:55:46.0000000',126), NULL);
INSERT INTO [seg].[Usuarios] ([Id], [PersonaId], [CodigoInstitucional], [CorreoInstitucional], [PasswordHash], [PasswordSalt], [PasswordAlgoritmo], [PasswordIteraciones], [RequiereCambioPassword], [PasswordCambiadaUtc], [IntentosFallidos], [BloqueadoHastaUtc], [UltimoAccesoUtc], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc]) VALUES ('7aa43fa3-d604-8e37-7cc5-83dea04ca372', '84c6925e-f4e7-4fc5-b55f-bb5d0dc8bcae', N'71001002', N'a.rojas@iestpjctello.edu.pe', 0xCD8CAD7A498814E42814AFA28F17BE5997C79C3109318E59069EB6C78B0601E9, 0x3564323532613030356663643233623366326262613134393033376364663732, N'SHA2-256-UTF8-SALT', 100000, 0, NULL, 0, NULL, NULL, 1, CONVERT(datetime2,N'2026-11-26T09:42:38.0000000',126), NULL);
INSERT INTO [seg].[Usuarios] ([Id], [PersonaId], [CodigoInstitucional], [CorreoInstitucional], [PasswordHash], [PasswordSalt], [PasswordAlgoritmo], [PasswordIteraciones], [RequiereCambioPassword], [PasswordCambiadaUtc], [IntentosFallidos], [BloqueadoHastaUtc], [UltimoAccesoUtc], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc]) VALUES ('b315ad17-33a6-6233-25d0-8698181a57f4', 'def16335-9232-b439-c09b-630a5846f048', N'71429182', N'71429182@iestpjctello.edu.pe', 0xA9B815149B201E6B2A140A34918CEE3E71E8B0C72424842BE60926C370019F89, 0x6364306261383264393936643063363037653630313236366534383632646334, N'SHA2-256-UTF8-SALT', 100000, 0, NULL, 0, NULL, NULL, 1, CONVERT(datetime2,N'2026-11-26T13:55:46.0000000',126), NULL);
INSERT INTO [seg].[Usuarios] ([Id], [PersonaId], [CodigoInstitucional], [CorreoInstitucional], [PasswordHash], [PasswordSalt], [PasswordAlgoritmo], [PasswordIteraciones], [RequiereCambioPassword], [PasswordCambiadaUtc], [IntentosFallidos], [BloqueadoHastaUtc], [UltimoAccesoUtc], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc]) VALUES ('37bc04a5-0325-4f30-82ac-8a370413388f', '4d58828f-1a9f-41d7-a37a-9023dc773f92', N'OLD-37BC04A503254F30', NULL, 0x5D6FA3AF4FB22B94103E6ED841ED4DD8A4B2FACE2152CE052403F41D938AA0FD, 0x0102030405060708090A0B0C0D0E0F10, N'SHA2-256', 100000, 0, NULL, 0, NULL, NULL, 0, CONVERT(datetime2,N'2026-10-29T17:41:34.3480000',126), NULL);
INSERT INTO [seg].[Usuarios] ([Id], [PersonaId], [CodigoInstitucional], [CorreoInstitucional], [PasswordHash], [PasswordSalt], [PasswordAlgoritmo], [PasswordIteraciones], [RequiereCambioPassword], [PasswordCambiadaUtc], [IntentosFallidos], [BloqueadoHastaUtc], [UltimoAccesoUtc], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc]) VALUES ('1f8205c2-5987-cec1-2725-8b89af23bb5a', '23299621-58e7-fc05-19a5-24849dc6ef62', N'78544846', N'78544846@iestpjctello.edu.pe', 0x490D90D46B2A9352CC20E0E1103CDA92A7749B6B8F7A2C2D9EEEAB6737E61FF0, 0x3530386537336665613738363938333231333261333566353438613231306631, N'SHA2-256-UTF8-SALT', 100000, 0, NULL, 0, NULL, NULL, 1, CONVERT(datetime2,N'2026-11-26T13:55:46.0000000',126), NULL);
INSERT INTO [seg].[Usuarios] ([Id], [PersonaId], [CodigoInstitucional], [CorreoInstitucional], [PasswordHash], [PasswordSalt], [PasswordAlgoritmo], [PasswordIteraciones], [RequiereCambioPassword], [PasswordCambiadaUtc], [IntentosFallidos], [BloqueadoHastaUtc], [UltimoAccesoUtc], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc]) VALUES ('542272ca-4857-b852-9095-8f2aef25271f', '2ceae6ac-c34a-3a89-20e8-7e6f5d4dd77f', N'61270751', N'61270751@iestpjctello.edu.pe', 0x5B6BD7888928D425E34A5C4A2597956AE120B67FFA5AF9BDE2403C5E4D0D95CE, 0x3535333463386661383833343137303733336266663734613236633333373237, N'SHA2-256-UTF8-SALT', 100000, 0, NULL, 0, NULL, NULL, 1, CONVERT(datetime2,N'2026-11-26T13:55:46.0000000',126), NULL);
INSERT INTO [seg].[Usuarios] ([Id], [PersonaId], [CodigoInstitucional], [CorreoInstitucional], [PasswordHash], [PasswordSalt], [PasswordAlgoritmo], [PasswordIteraciones], [RequiereCambioPassword], [PasswordCambiadaUtc], [IntentosFallidos], [BloqueadoHastaUtc], [UltimoAccesoUtc], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc]) VALUES ('895e2d3a-6255-684e-17b3-96416d949fdb', '9f074bd7-a0bd-301b-6c5b-ac96384a625c', N'70591858', N'70591858@iestpjctello.edu.pe', 0x261F0F28C6C6F19D6E9AF78933BED825BB97C47C92AA71BD08F9F93F2142F348, 0x6138396364306331353764653035633334323763346462623936353733363034, N'SHA2-256-UTF8-SALT', 100000, 0, NULL, 0, NULL, CONVERT(datetime2,N'2026-11-29T07:45:33.0000000',126), 1, CONVERT(datetime2,N'2026-11-26T13:55:46.0000000',126), NULL);
INSERT INTO [seg].[Usuarios] ([Id], [PersonaId], [CodigoInstitucional], [CorreoInstitucional], [PasswordHash], [PasswordSalt], [PasswordAlgoritmo], [PasswordIteraciones], [RequiereCambioPassword], [PasswordCambiadaUtc], [IntentosFallidos], [BloqueadoHastaUtc], [UltimoAccesoUtc], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc]) VALUES ('2d55f191-2282-5440-7384-9838e9e7fcfb', 'cfc9fced-a285-ccc2-e0f2-2fe770c1f8ae', N'61802120', N'61802120@iestpjctello.edu.pe', 0x43B02B9F8349C855109E035CDC05271D75C09E369C968507B302284C76AB645D, 0x6336343033356461333131333166643334353335303037633465386138383163, N'SHA2-256-UTF8-SALT', 100000, 0, NULL, 0, NULL, NULL, 1, CONVERT(datetime2,N'2026-11-26T13:55:46.0000000',126), NULL);
INSERT INTO [seg].[Usuarios] ([Id], [PersonaId], [CodigoInstitucional], [CorreoInstitucional], [PasswordHash], [PasswordSalt], [PasswordAlgoritmo], [PasswordIteraciones], [RequiereCambioPassword], [PasswordCambiadaUtc], [IntentosFallidos], [BloqueadoHastaUtc], [UltimoAccesoUtc], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc]) VALUES ('5eb2d9bc-a563-2ed9-9422-a367a229c188', '45ad18b2-37d7-0b55-541f-aa861711b203', N'73158095', N'73158095@iestpjctello.edu.pe', 0xD30A4E6CBE475E7B00C9F0FE349D0592B933B5AE4079F5BE9C5A10CCE74C61BA, 0x3565313531643361646135323765396537633565336165613330373933656332, N'SHA2-256-UTF8-SALT', 100000, 0, NULL, 0, NULL, NULL, 1, CONVERT(datetime2,N'2026-11-26T13:55:46.0000000',126), NULL);
INSERT INTO [seg].[Usuarios] ([Id], [PersonaId], [CodigoInstitucional], [CorreoInstitucional], [PasswordHash], [PasswordSalt], [PasswordAlgoritmo], [PasswordIteraciones], [RequiereCambioPassword], [PasswordCambiadaUtc], [IntentosFallidos], [BloqueadoHastaUtc], [UltimoAccesoUtc], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc]) VALUES ('1ffa0f6c-91da-4071-9ede-b13267d481b1', '91fe989a-daff-c1da-a546-96516a66a79d', N'87654321', N'admin2@iestpjctello.edu.pe', 0x2175D2E570C70E0BEC03A473220CBA92F8493946C8DF4E7E2EA3B67253BC07C9, 0x3036303861666138363432383738383634393635626430383731633532356131, N'SHA2-256-UTF8-SALT', 100000, 0, NULL, 0, NULL, NULL, 1, CONVERT(datetime2,N'2026-12-10T08:16:35.0000000',126), NULL);
INSERT INTO [seg].[Usuarios] ([Id], [PersonaId], [CodigoInstitucional], [CorreoInstitucional], [PasswordHash], [PasswordSalt], [PasswordAlgoritmo], [PasswordIteraciones], [RequiereCambioPassword], [PasswordCambiadaUtc], [IntentosFallidos], [BloqueadoHastaUtc], [UltimoAccesoUtc], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc]) VALUES ('0e06b180-01bf-2255-457e-bfce95c82a65', '4788e323-bf30-789b-813c-7af54a7d9901', N'71001004', N's.castillo@iestpjctello.edu.pe', 0x1AEF99846C38712DD3A6998BBA1F145DEEEDA75A37CB34093A39831A8B368B99, 0x3536653738303265306531393165373165323062636561323030393733316565, N'SHA2-256-UTF8-SALT', 100000, 0, NULL, 0, NULL, NULL, 1, CONVERT(datetime2,N'2026-11-26T09:42:38.0000000',126), NULL);
INSERT INTO [seg].[Usuarios] ([Id], [PersonaId], [CodigoInstitucional], [CorreoInstitucional], [PasswordHash], [PasswordSalt], [PasswordAlgoritmo], [PasswordIteraciones], [RequiereCambioPassword], [PasswordCambiadaUtc], [IntentosFallidos], [BloqueadoHastaUtc], [UltimoAccesoUtc], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc]) VALUES ('ea9fa2d7-35b0-c342-5351-c90823e585af', '695c3055-5083-0e58-947f-37a143a34059', N'12345678', N'admin.evangelica@iestpjctello.edu.pe', 0x777D8209CD4C9A41386FDE1250AD77DF13BC477B76214B992A35350F2EECEFDE, 0x3639343039393837646331313964626331363636393336643631313430633465, N'SHA2-256-UTF8-SALT', 100000, 0, NULL, 0, NULL, CONVERT(datetime2,N'2026-12-10T02:54:01.0000000',126), 1, CONVERT(datetime2,N'2026-11-26T09:42:38.0000000',126), NULL);
INSERT INTO [seg].[Usuarios] ([Id], [PersonaId], [CodigoInstitucional], [CorreoInstitucional], [PasswordHash], [PasswordSalt], [PasswordAlgoritmo], [PasswordIteraciones], [RequiereCambioPassword], [PasswordCambiadaUtc], [IntentosFallidos], [BloqueadoHastaUtc], [UltimoAccesoUtc], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc]) VALUES ('b10497a0-66f6-263e-66c1-c97a46673aff', '3e67d10f-dc74-331f-63af-93754d9eb563', N'71001005', N'k.vargas@iestpjctello.edu.pe', 0xC00BB418253A179D1C80AE93509AFEE5ED537A3A7BD8FC6A97D34C4A6E42863A, 0x3635353936353231373030633233363333656265353834343937343864326435, N'SHA2-256-UTF8-SALT', 100000, 0, NULL, 0, NULL, NULL, 1, CONVERT(datetime2,N'2026-11-26T09:42:38.0000000',126), NULL);
INSERT INTO [seg].[Usuarios] ([Id], [PersonaId], [CodigoInstitucional], [CorreoInstitucional], [PasswordHash], [PasswordSalt], [PasswordAlgoritmo], [PasswordIteraciones], [RequiereCambioPassword], [PasswordCambiadaUtc], [IntentosFallidos], [BloqueadoHastaUtc], [UltimoAccesoUtc], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc]) VALUES ('b1120f97-ee93-ea2d-337f-cee886d922fd', 'f1001f9e-dd61-7fba-91a0-b44fc8041a81', N'71001006', N'm.flores@iestpjctello.edu.pe', 0xC268D9397AD6564FE88AE81D34008E91F9AA6882301E4374ADF07F99049357E2, 0x3864383161303336346338646439303934336436626533396165653139316537, N'SHA2-256-UTF8-SALT', 100000, 0, NULL, 0, NULL, NULL, 0, CONVERT(datetime2,N'2026-11-26T09:42:38.0000000',126), NULL);
INSERT INTO [seg].[Usuarios] ([Id], [PersonaId], [CodigoInstitucional], [CorreoInstitucional], [PasswordHash], [PasswordSalt], [PasswordAlgoritmo], [PasswordIteraciones], [RequiereCambioPassword], [PasswordCambiadaUtc], [IntentosFallidos], [BloqueadoHastaUtc], [UltimoAccesoUtc], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc]) VALUES ('49967ab6-3215-cf2d-6ac1-cf70a16d4568', 'ab178197-7e1d-57a2-385d-33e9cde7b511', N'71001008', N'e.gomez@iestpjctello.edu.pe', 0x7B685D3BDEC2160B7672CEECA3F65748FCA5E568D671C7AE01468135E0785191, 0x3235613135366637366463663563393436663637663266366635323566363563, N'SHA2-256-UTF8-SALT', 100000, 0, NULL, 0, NULL, NULL, 1, CONVERT(datetime2,N'2026-11-26T09:42:38.0000000',126), NULL);
INSERT INTO [seg].[Usuarios] ([Id], [PersonaId], [CodigoInstitucional], [CorreoInstitucional], [PasswordHash], [PasswordSalt], [PasswordAlgoritmo], [PasswordIteraciones], [RequiereCambioPassword], [PasswordCambiadaUtc], [IntentosFallidos], [BloqueadoHastaUtc], [UltimoAccesoUtc], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc]) VALUES ('23234b1c-445f-b617-b4c6-d09f3fd51806', '9c9a63d9-4851-20a8-bd9c-f6835b43b488', N'72801947', N'72801947@iestpjctello.edu.pe', 0x4E5B321CC9FA782A08D810D97BB8D9D56C3B20A5B841EC65ED32288919D23BBF, 0x3366663333653661663166646432316162303331626537316131623830373933, N'SHA2-256-UTF8-SALT', 100000, 0, NULL, 0, NULL, NULL, 1, CONVERT(datetime2,N'2026-11-26T13:55:46.0000000',126), NULL);
INSERT INTO [seg].[Usuarios] ([Id], [PersonaId], [CodigoInstitucional], [CorreoInstitucional], [PasswordHash], [PasswordSalt], [PasswordAlgoritmo], [PasswordIteraciones], [RequiereCambioPassword], [PasswordCambiadaUtc], [IntentosFallidos], [BloqueadoHastaUtc], [UltimoAccesoUtc], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc]) VALUES ('f9690bad-0f46-9a6d-1d19-d363f54a461e', '0d49e3d0-5482-59ed-b883-4da9ad055c2a', N'71001007', N'r.chavez@iestpjctello.edu.pe', 0x94D7B422745C34F3954A0EE650F3111DB6643580953582064145EB8D91CEB508, 0x6463313032363134373938396133666464346463323236306631373633616233, N'SHA2-256-UTF8-SALT', 100000, 0, NULL, 0, NULL, NULL, 1, CONVERT(datetime2,N'2026-11-26T09:42:38.0000000',126), NULL);
INSERT INTO [seg].[Usuarios] ([Id], [PersonaId], [CodigoInstitucional], [CorreoInstitucional], [PasswordHash], [PasswordSalt], [PasswordAlgoritmo], [PasswordIteraciones], [RequiereCambioPassword], [PasswordCambiadaUtc], [IntentosFallidos], [BloqueadoHastaUtc], [UltimoAccesoUtc], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc]) VALUES ('6403614a-57e8-2154-dad6-d908a39b35b0', 'e951ec71-8573-05e6-d62a-4a07e8d480bb', N'71361015', N'71361015@iestpjctello.edu.pe', 0x19C0019F6F1F4499048A4B2300E24A1D142A1541671833A34ED59DBD3F6B15C2, 0x3163373230636663383164383064366162663262363761363830343937613431, N'SHA2-256-UTF8-SALT', 100000, 0, NULL, 0, NULL, NULL, 1, CONVERT(datetime2,N'2026-11-26T13:55:46.0000000',126), NULL);
INSERT INTO [seg].[Usuarios] ([Id], [PersonaId], [CodigoInstitucional], [CorreoInstitucional], [PasswordHash], [PasswordSalt], [PasswordAlgoritmo], [PasswordIteraciones], [RequiereCambioPassword], [PasswordCambiadaUtc], [IntentosFallidos], [BloqueadoHastaUtc], [UltimoAccesoUtc], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc]) VALUES ('53147630-3a01-6aeb-41b0-e8c35226468b', 'cb678ea6-3dc6-8062-e937-6a9bfd3e5b57', N'41001122', N'hvega@iestpjctello.edu.pe', 0x8F35AE3021DB3D5D9367C9E5915F6340F5F0913104BDCFFC2009D013B230AB31, 0x3465306266623865393030393633653436383831653238383038633662376337, N'SHA2-256-UTF8-SALT', 100000, 0, NULL, 0, NULL, NULL, 1, CONVERT(datetime2,N'2026-11-29T10:31:51.0000000',126), NULL);
INSERT INTO [seg].[Usuarios] ([Id], [PersonaId], [CodigoInstitucional], [CorreoInstitucional], [PasswordHash], [PasswordSalt], [PasswordAlgoritmo], [PasswordIteraciones], [RequiereCambioPassword], [PasswordCambiadaUtc], [IntentosFallidos], [BloqueadoHastaUtc], [UltimoAccesoUtc], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc]) VALUES ('dc787fc8-7b48-458c-a971-f559b9990edb', '6a9f3c8a-7d72-4371-b5f2-f9aa90b00a4c', N'OLD-DC787FC87B48458C', NULL, 0xF9E241931102E72CBEA9CE784486419432A65C439F73C822ACDC2992C967AD88, 0x1112131415161718191A1B1C1D1E1F20, N'SHA2-256', 100000, 0, NULL, 0, NULL, NULL, 0, CONVERT(datetime2,N'2026-10-29T17:41:34.3480000',126), NULL);
INSERT INTO [seg].[Usuarios] ([Id], [PersonaId], [CodigoInstitucional], [CorreoInstitucional], [PasswordHash], [PasswordSalt], [PasswordAlgoritmo], [PasswordIteraciones], [RequiereCambioPassword], [PasswordCambiadaUtc], [IntentosFallidos], [BloqueadoHastaUtc], [UltimoAccesoUtc], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc]) VALUES ('254e86a1-bd42-a940-414f-fc7dde22583e', '1acd495d-38ea-51ec-997e-37087d5354ba', N'40889900', N'lecanales@iestpjctello.edu.pe', 0x36D5E876E4B78D3BA1A0618D037CA6DED5AA32FB541F3C9221A91B3E742960B1, 0x6265333832366435396361363865353565356139663365633036626231363832, N'SHA2-256-UTF8-SALT', 100000, 0, NULL, 0, NULL, CONVERT(datetime2,N'2026-11-29T09:51:00.0000000',126), 1, CONVERT(datetime2,N'2026-11-29T10:31:51.0000000',126), NULL);
GO
INSERT INTO [seg].[UsuariosRoles] ([UsuarioId], [RolId], [AsignadoPorUsuarioId], [FechaAsignacionUtc]) VALUES ('14d76a4e-20e9-8ff9-e6cb-0e27731325be', '4c6e0e98-25d0-f111-9518-28cdc462cb4c', NULL, CONVERT(datetime2,N'2026-12-22T02:39:54.0660000',126));
INSERT INTO [seg].[UsuariosRoles] ([UsuarioId], [RolId], [AsignadoPorUsuarioId], [FechaAsignacionUtc]) VALUES ('0692bd69-4395-31a2-a618-14d437c23c70', '4d6e0e98-25d0-f111-9518-28cdc462cb4c', NULL, CONVERT(datetime2,N'2026-12-22T02:39:53.9500000',126));
INSERT INTO [seg].[UsuariosRoles] ([UsuarioId], [RolId], [AsignadoPorUsuarioId], [FechaAsignacionUtc]) VALUES ('0fbf9924-6f8e-aa86-f1c6-21e917f5becb', '4c6e0e98-25d0-f111-9518-28cdc462cb4c', NULL, CONVERT(datetime2,N'2026-12-22T02:39:54.1810000',126));
INSERT INTO [seg].[UsuariosRoles] ([UsuarioId], [RolId], [AsignadoPorUsuarioId], [FechaAsignacionUtc]) VALUES ('d8576175-c09c-a6c7-5b2f-29ff830e8a45', '4c6e0e98-25d0-f111-9518-28cdc462cb4c', NULL, CONVERT(datetime2,N'2026-12-22T02:39:54.1730000',126));
INSERT INTO [seg].[UsuariosRoles] ([UsuarioId], [RolId], [AsignadoPorUsuarioId], [FechaAsignacionUtc]) VALUES ('c740d787-ff64-603a-3b93-316f0a2a3d9d', '4d6e0e98-25d0-f111-9518-28cdc462cb4c', NULL, CONVERT(datetime2,N'2026-12-22T02:39:54.0120000',126));
INSERT INTO [seg].[UsuariosRoles] ([UsuarioId], [RolId], [AsignadoPorUsuarioId], [FechaAsignacionUtc]) VALUES ('3bc8772d-1c2e-bf8e-d215-33b5f0d36a8f', '4d6e0e98-25d0-f111-9518-28cdc462cb4c', NULL, CONVERT(datetime2,N'2026-12-22T02:39:53.9890000',126));
INSERT INTO [seg].[UsuariosRoles] ([UsuarioId], [RolId], [AsignadoPorUsuarioId], [FechaAsignacionUtc]) VALUES ('673db061-d1d6-d18c-160d-3bb2ab8e452c', '4c6e0e98-25d0-f111-9518-28cdc462cb4c', NULL, CONVERT(datetime2,N'2026-12-22T02:39:54.2010000',126));
INSERT INTO [seg].[UsuariosRoles] ([UsuarioId], [RolId], [AsignadoPorUsuarioId], [FechaAsignacionUtc]) VALUES ('a04771e0-d248-d3bd-0a3c-3fd7cca0693b', '4c6e0e98-25d0-f111-9518-28cdc462cb4c', NULL, CONVERT(datetime2,N'2026-12-22T02:39:54.0820000',126));
INSERT INTO [seg].[UsuariosRoles] ([UsuarioId], [RolId], [AsignadoPorUsuarioId], [FechaAsignacionUtc]) VALUES ('e6a4ea01-fb2a-468c-5513-521866ecb957', '4c6e0e98-25d0-f111-9518-28cdc462cb4c', NULL, CONVERT(datetime2,N'2026-12-22T02:39:54.2300000',126));
INSERT INTO [seg].[UsuariosRoles] ([UsuarioId], [RolId], [AsignadoPorUsuarioId], [FechaAsignacionUtc]) VALUES ('16d9d942-6ca0-8d20-2a61-57d1f39cf41f', '4c6e0e98-25d0-f111-9518-28cdc462cb4c', NULL, CONVERT(datetime2,N'2026-12-22T02:39:54.1470000',126));
INSERT INTO [seg].[UsuariosRoles] ([UsuarioId], [RolId], [AsignadoPorUsuarioId], [FechaAsignacionUtc]) VALUES ('3aeca78e-bc19-6184-f601-5d5014bc2360', '4d6e0e98-25d0-f111-9518-28cdc462cb4c', NULL, CONVERT(datetime2,N'2026-12-22T02:39:54.0530000',126));
INSERT INTO [seg].[UsuariosRoles] ([UsuarioId], [RolId], [AsignadoPorUsuarioId], [FechaAsignacionUtc]) VALUES ('24f07976-d64c-7e2e-1894-5e0f4d1746ab', '4d6e0e98-25d0-f111-9518-28cdc462cb4c', NULL, CONVERT(datetime2,N'2026-12-22T02:39:54.0290000',126));
INSERT INTO [seg].[UsuariosRoles] ([UsuarioId], [RolId], [AsignadoPorUsuarioId], [FechaAsignacionUtc]) VALUES ('bc3d1435-d81b-eb91-009f-600bbeeb9ab0', '4d6e0e98-25d0-f111-9518-28cdc462cb4c', NULL, CONVERT(datetime2,N'2026-12-22T02:39:54.0010000',126));
INSERT INTO [seg].[UsuariosRoles] ([UsuarioId], [RolId], [AsignadoPorUsuarioId], [FechaAsignacionUtc]) VALUES ('194cb014-7c1d-4e4d-a011-63ccb39c5a9b', '4d6e0e98-25d0-f111-9518-28cdc462cb4c', NULL, CONVERT(datetime2,N'2026-12-22T02:39:53.9620000',126));
INSERT INTO [seg].[UsuariosRoles] ([UsuarioId], [RolId], [AsignadoPorUsuarioId], [FechaAsignacionUtc]) VALUES ('2ede6103-8670-dce6-f32b-64a15fa5db38', '4c6e0e98-25d0-f111-9518-28cdc462cb4c', NULL, CONVERT(datetime2,N'2026-12-22T02:39:54.1900000',126));
INSERT INTO [seg].[UsuariosRoles] ([UsuarioId], [RolId], [AsignadoPorUsuarioId], [FechaAsignacionUtc]) VALUES ('ba88f5df-fe89-ca95-f070-6c06656d4f8c', '4c6e0e98-25d0-f111-9518-28cdc462cb4c', NULL, CONVERT(datetime2,N'2026-12-22T02:39:54.2490000',126));
INSERT INTO [seg].[UsuariosRoles] ([UsuarioId], [RolId], [AsignadoPorUsuarioId], [FechaAsignacionUtc]) VALUES ('94595b7f-d1e1-92bb-645f-6cb4b0cc93e9', '4c6e0e98-25d0-f111-9518-28cdc462cb4c', NULL, CONVERT(datetime2,N'2026-12-22T02:39:54.1400000',126));
INSERT INTO [seg].[UsuariosRoles] ([UsuarioId], [RolId], [AsignadoPorUsuarioId], [FechaAsignacionUtc]) VALUES ('9dda21c1-fffd-265c-5a7b-72f817dec51c', '4d6e0e98-25d0-f111-9518-28cdc462cb4c', NULL, CONVERT(datetime2,N'2026-12-22T02:39:53.9750000',126));
INSERT INTO [seg].[UsuariosRoles] ([UsuarioId], [RolId], [AsignadoPorUsuarioId], [FechaAsignacionUtc]) VALUES ('6f5101d5-4c4c-edc9-5b1f-735be56cc560', '4c6e0e98-25d0-f111-9518-28cdc462cb4c', NULL, CONVERT(datetime2,N'2026-12-22T02:39:54.2400000',126));
INSERT INTO [seg].[UsuariosRoles] ([UsuarioId], [RolId], [AsignadoPorUsuarioId], [FechaAsignacionUtc]) VALUES ('7aa43fa3-d604-8e37-7cc5-83dea04ca372', '4c6e0e98-25d0-f111-9518-28cdc462cb4c', NULL, CONVERT(datetime2,N'2026-12-22T02:39:54.0740000',126));
INSERT INTO [seg].[UsuariosRoles] ([UsuarioId], [RolId], [AsignadoPorUsuarioId], [FechaAsignacionUtc]) VALUES ('b315ad17-33a6-6233-25d0-8698181a57f4', '4c6e0e98-25d0-f111-9518-28cdc462cb4c', NULL, CONVERT(datetime2,N'2026-12-22T02:39:54.1550000',126));
INSERT INTO [seg].[UsuariosRoles] ([UsuarioId], [RolId], [AsignadoPorUsuarioId], [FechaAsignacionUtc]) VALUES ('1f8205c2-5987-cec1-2725-8b89af23bb5a', '4c6e0e98-25d0-f111-9518-28cdc462cb4c', NULL, CONVERT(datetime2,N'2026-12-22T02:39:54.1240000',126));
INSERT INTO [seg].[UsuariosRoles] ([UsuarioId], [RolId], [AsignadoPorUsuarioId], [FechaAsignacionUtc]) VALUES ('542272ca-4857-b852-9095-8f2aef25271f', '4c6e0e98-25d0-f111-9518-28cdc462cb4c', NULL, CONVERT(datetime2,N'2026-12-22T02:39:54.1310000',126));
INSERT INTO [seg].[UsuariosRoles] ([UsuarioId], [RolId], [AsignadoPorUsuarioId], [FechaAsignacionUtc]) VALUES ('895e2d3a-6255-684e-17b3-96416d949fdb', '4c6e0e98-25d0-f111-9518-28cdc462cb4c', NULL, CONVERT(datetime2,N'2026-12-22T02:39:54.1170000',126));
INSERT INTO [seg].[UsuariosRoles] ([UsuarioId], [RolId], [AsignadoPorUsuarioId], [FechaAsignacionUtc]) VALUES ('2d55f191-2282-5440-7384-9838e9e7fcfb', '4c6e0e98-25d0-f111-9518-28cdc462cb4c', NULL, CONVERT(datetime2,N'2026-12-22T02:39:54.2110000',126));
INSERT INTO [seg].[UsuariosRoles] ([UsuarioId], [RolId], [AsignadoPorUsuarioId], [FechaAsignacionUtc]) VALUES ('5eb2d9bc-a563-2ed9-9422-a367a229c188', '4c6e0e98-25d0-f111-9518-28cdc462cb4c', NULL, CONVERT(datetime2,N'2026-12-22T02:39:54.2210000',126));
INSERT INTO [seg].[UsuariosRoles] ([UsuarioId], [RolId], [AsignadoPorUsuarioId], [FechaAsignacionUtc]) VALUES ('1ffa0f6c-91da-4071-9ede-b13267d481b1', '4f6e0e98-25d0-f111-9518-28cdc462cb4c', NULL, CONVERT(datetime2,N'2026-12-22T02:39:53.9390000',126));
INSERT INTO [seg].[UsuariosRoles] ([UsuarioId], [RolId], [AsignadoPorUsuarioId], [FechaAsignacionUtc]) VALUES ('0e06b180-01bf-2255-457e-bfce95c82a65', '4c6e0e98-25d0-f111-9518-28cdc462cb4c', NULL, CONVERT(datetime2,N'2026-12-22T02:39:54.0890000',126));
INSERT INTO [seg].[UsuariosRoles] ([UsuarioId], [RolId], [AsignadoPorUsuarioId], [FechaAsignacionUtc]) VALUES ('ea9fa2d7-35b0-c342-5351-c90823e585af', '4f6e0e98-25d0-f111-9518-28cdc462cb4c', NULL, CONVERT(datetime2,N'2026-12-22T02:39:53.9260000',126));
INSERT INTO [seg].[UsuariosRoles] ([UsuarioId], [RolId], [AsignadoPorUsuarioId], [FechaAsignacionUtc]) VALUES ('b10497a0-66f6-263e-66c1-c97a46673aff', '4c6e0e98-25d0-f111-9518-28cdc462cb4c', NULL, CONVERT(datetime2,N'2026-12-22T02:39:54.0950000',126));
INSERT INTO [seg].[UsuariosRoles] ([UsuarioId], [RolId], [AsignadoPorUsuarioId], [FechaAsignacionUtc]) VALUES ('b1120f97-ee93-ea2d-337f-cee886d922fd', '4c6e0e98-25d0-f111-9518-28cdc462cb4c', NULL, CONVERT(datetime2,N'2026-12-22T02:39:54.1010000',126));
INSERT INTO [seg].[UsuariosRoles] ([UsuarioId], [RolId], [AsignadoPorUsuarioId], [FechaAsignacionUtc]) VALUES ('49967ab6-3215-cf2d-6ac1-cf70a16d4568', '4c6e0e98-25d0-f111-9518-28cdc462cb4c', NULL, CONVERT(datetime2,N'2026-12-22T02:39:54.1120000',126));
INSERT INTO [seg].[UsuariosRoles] ([UsuarioId], [RolId], [AsignadoPorUsuarioId], [FechaAsignacionUtc]) VALUES ('23234b1c-445f-b617-b4c6-d09f3fd51806', '4c6e0e98-25d0-f111-9518-28cdc462cb4c', NULL, CONVERT(datetime2,N'2026-12-22T02:39:54.2570000',126));
INSERT INTO [seg].[UsuariosRoles] ([UsuarioId], [RolId], [AsignadoPorUsuarioId], [FechaAsignacionUtc]) VALUES ('f9690bad-0f46-9a6d-1d19-d363f54a461e', '4c6e0e98-25d0-f111-9518-28cdc462cb4c', NULL, CONVERT(datetime2,N'2026-12-22T02:39:54.1070000',126));
INSERT INTO [seg].[UsuariosRoles] ([UsuarioId], [RolId], [AsignadoPorUsuarioId], [FechaAsignacionUtc]) VALUES ('6403614a-57e8-2154-dad6-d908a39b35b0', '4c6e0e98-25d0-f111-9518-28cdc462cb4c', NULL, CONVERT(datetime2,N'2026-12-22T02:39:54.1640000',126));
INSERT INTO [seg].[UsuariosRoles] ([UsuarioId], [RolId], [AsignadoPorUsuarioId], [FechaAsignacionUtc]) VALUES ('53147630-3a01-6aeb-41b0-e8c35226468b', '4d6e0e98-25d0-f111-9518-28cdc462cb4c', NULL, CONVERT(datetime2,N'2026-12-22T02:39:54.0600000',126));
INSERT INTO [seg].[UsuariosRoles] ([UsuarioId], [RolId], [AsignadoPorUsuarioId], [FechaAsignacionUtc]) VALUES ('254e86a1-bd42-a940-414f-fc7dde22583e', '4d6e0e98-25d0-f111-9518-28cdc462cb4c', NULL, CONVERT(datetime2,N'2026-12-22T02:39:54.0420000',126));
GO
INSERT INTO [sis].[ColaCorreos] ([Id], [NotificacionId], [Destinatario], [Asunto], [Cuerpo], [Estado], [Intentos], [ProximoIntentoUtc], [UltimoError], [CreadaUtc], [EnviadoUtc]) VALUES ('e37bab99-eda3-49e9-80c8-1a991358e1f5', NULL, N'75896529@iestpjctello.edu.pe', N'Código para recuperar su acceso', N'Su código de verificación es: 387612'+NCHAR(13)+N''+NCHAR(10)+N'Vence en 15 minutos. Si no solicitó este código, ignore este mensaje.', N'Enviado', 0, CONVERT(datetime2,N'2026-12-22T16:46:31.0350000',126), NULL, CONVERT(datetime2,N'2026-12-22T16:05:34.5330000',126), CONVERT(datetime2,N'2026-12-22T16:45:44.6420000',126));
INSERT INTO [sis].[ColaCorreos] ([Id], [NotificacionId], [Destinatario], [Asunto], [Cuerpo], [Estado], [Intentos], [ProximoIntentoUtc], [UltimoError], [CreadaUtc], [EnviadoUtc]) VALUES ('904a7351-6bd7-4b41-a36f-6c186d90dd73', NULL, N'75896529@iestpjctello.edu.pe', N'Código para recuperar su acceso', N'Su código de verificación es: 576541'+NCHAR(13)+N''+NCHAR(10)+N'Vence en 15 minutos. Si no solicitó este código, ignore este mensaje.', N'Enviado', 0, CONVERT(datetime2,N'2026-12-22T16:46:31.0350000',126), NULL, CONVERT(datetime2,N'2026-12-22T16:03:52.7660000',126), CONVERT(datetime2,N'2026-12-22T16:45:37.7690000',126));
INSERT INTO [sis].[ColaCorreos] ([Id], [NotificacionId], [Destinatario], [Asunto], [Cuerpo], [Estado], [Intentos], [ProximoIntentoUtc], [UltimoError], [CreadaUtc], [EnviadoUtc]) VALUES ('7f008767-641b-48a2-8718-9f6bbf49075d', NULL, N'75896529@iestpjctello.edu.pe', N'Código para recuperar su acceso', N'<!doctype html><html lang="es"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1.0"><meta http-equiv="x-ua-compatible" content="ie=edge"><title>Tu c&#243;digo de verificaci&#243;n</title></head><body style="margin:0;padding:0;background-color:#F1F5F9;"><div style="display:none;font-size:1px;line-height:1px;max-height:0;max-width:0;opacity:0;overflow:hidden;mso-hide:all;">Tu c&#243;digo de recuperaci&#243;n vence en 15 minutos.&#8203;&#847; &#847; &#847;</div><table role="presentation" width="100%" cellspacing="0" cellpadding="0" border="0" style="width:100%;background-color:#F1F5F9;"><tr><td align="center" style="padding:28px 12px;"><table role="presentation" width="600" cellspacing="0" cellpadding="0" border="0" style="width:100%;max-width:600px;background-color:#FFFFFF;border:1px solid #E2E8F0;border-radius:12px;overflow:hidden;"><tr><td style="padding:22px 26px;background-color:#0F2A4A;border-bottom:4px solid #D4A017;"><table role="presentation" width="100%" cellspacing="0" cellpadding="0" border="0"><tr><td width="72" valign="middle" style="width:72px;padding-right:16px;"><img src="cid:logo-jct" width="64" height="64" alt="Escudo del IESTP Julio César Tello" style="display:block;width:64px;height:64px;border:0;outline:none;text-decoration:none;"></td><td valign="middle" style="font-family:Arial,sans-serif;color:#FFFFFF;"><div style="font-size:18px;font-weight:bold;line-height:1.35;color:#FFFFFF;">IESTP Julio César Tello</div><div style="margin-top:4px;font-size:13px;line-height:1.4;color:#DCE7F2;">Intranet Académica</div></td></tr></table></td></tr><tr><td style="padding:30px 32px 32px 32px;"><div style="margin:0 0 12px 0;font-family:Arial,sans-serif;font-size:11px;font-weight:bold;letter-spacing:1px;text-transform:uppercase;color:#0F5087;">Recuperaci&#243;n de acceso</div><h1 style="margin:0 0 20px 0;font-family:Arial,sans-serif;font-size:24px;line-height:1.3;color:#0F2A4A;">Tu c&#243;digo de verificaci&#243;n</h1><p style="margin:0 0 12px 0;font-family:Arial,sans-serif;font-size:15px;line-height:1.6;color:#334155;">Usa este código de verificación para continuar con la recuperación de tu acceso:</p><table role="presentation" width="100%" cellspacing="0" cellpadding="0" style="width:100%;margin:24px 0;background-color:#F1F5F9;border:1px solid #E2E8F0;border-radius:8px;"><tr><td align="center" style="padding:24px 12px 12px 12px;"><div style="font-family:Consolas,''Courier New'',monospace;font-size:30px;font-weight:bold;letter-spacing:9px;line-height:1.4;color:#0F2A4A;">698143</div></td></tr><tr><td align="center" style="padding:0 12px 22px 12px;"><span style="display:inline-block;padding:6px 12px;border-radius:16px;background-color:#FFF7E0;color:#755400;font-family:Arial,sans-serif;font-size:13px;font-weight:bold;">Válido por 15 minutos</span></td></tr></table><p style="margin:0;font-family:Arial,sans-serif;font-size:14px;line-height:1.6;color:#475569;">Si no solicitaste este código, puedes ignorar este mensaje. No lo compartas con nadie; el personal del instituto nunca te lo pedirá.</p></td></tr><tr><td style="padding:20px 28px;background-color:#F8FAFC;border-top:1px solid #E2E8F0;font-family:Arial,sans-serif;"><div style="font-size:13px;font-weight:bold;line-height:1.5;color:#0F2A4A;">IESTP Julio César Tello</div><div style="margin-top:6px;font-size:12px;line-height:1.7;color:#475569;"><a href="mailto:info@iestpjctello.edu.pe" style="color:#0F5087;text-decoration:none;">info@iestpjctello.edu.pe</a><br>(01) 287-3676 &nbsp;·&nbsp; (01) 287-8585 &nbsp;·&nbsp; (01) 287-9783</div><div style="margin-top:12px;font-size:11px;line-height:1.5;color:#64748B;">Mensaje automático de la Intranet Académica. Por seguridad, no respondas a este correo.</div></td></tr></table></td></tr></table></body></html>', N'Enviado', 0, CONVERT(datetime2,N'2026-12-22T17:51:43.7620000',126), NULL, CONVERT(datetime2,N'2026-12-22T17:50:43.7390000',126), CONVERT(datetime2,N'2026-12-22T17:50:51.2530000',126));
INSERT INTO [sis].[ColaCorreos] ([Id], [NotificacionId], [Destinatario], [Asunto], [Cuerpo], [Estado], [Intentos], [ProximoIntentoUtc], [UltimoError], [CreadaUtc], [EnviadoUtc]) VALUES ('61ce33c3-9860-46ec-aa72-a43353832f26', NULL, N'75896529@iestpjctello.edu.pe', N'Código para recuperar su acceso', N'Su código de verificación es: 585803'+NCHAR(13)+N''+NCHAR(10)+N'Vence en 15 minutos. Si no solicitó este código, ignore este mensaje.', N'Enviado', 0, CONVERT(datetime2,N'2026-12-22T16:46:31.0350000',126), NULL, CONVERT(datetime2,N'2026-12-22T16:24:48.3330000',126), CONVERT(datetime2,N'2026-12-22T16:45:51.1450000',126));
INSERT INTO [sis].[ColaCorreos] ([Id], [NotificacionId], [Destinatario], [Asunto], [Cuerpo], [Estado], [Intentos], [ProximoIntentoUtc], [UltimoError], [CreadaUtc], [EnviadoUtc]) VALUES ('fc039d2d-918e-4b86-9b4f-d30f3d9c5c1a', NULL, N'75896529@iestpjctello.edu.pe', N'Código para recuperar su acceso', N'Su código de verificación es: 357213'+NCHAR(13)+N''+NCHAR(10)+N'Vence en 15 minutos. Si no solicitó este código, ignore este mensaje.', N'Enviado', 0, CONVERT(datetime2,N'2026-12-22T16:46:31.0350000',126), NULL, CONVERT(datetime2,N'2026-12-22T16:31:19.5630000',126), CONVERT(datetime2,N'2026-12-22T16:46:04.0220000',126));
INSERT INTO [sis].[ColaCorreos] ([Id], [NotificacionId], [Destinatario], [Asunto], [Cuerpo], [Estado], [Intentos], [ProximoIntentoUtc], [UltimoError], [CreadaUtc], [EnviadoUtc]) VALUES ('09b26ef6-a4cf-4e22-a5f2-edc8e7952c7d', NULL, N'75896529@iestpjctello.edu.pe', N'Código para recuperar su acceso', N'Su código de verificación es: 078961'+NCHAR(13)+N''+NCHAR(10)+N'Vence en 15 minutos. Si no solicitó este código, ignore este mensaje.', N'Enviado', 0, CONVERT(datetime2,N'2026-12-22T16:46:31.0350000',126), NULL, CONVERT(datetime2,N'2026-12-22T16:29:28.0430000',126), CONVERT(datetime2,N'2026-12-22T16:45:57.4990000',126));
GO
GO
INSERT INTO [sis].[Politicas] ([Id], [Clave], [Valor], [TipoDato], [Descripcion], [DecisionId], [EsProvisional], [VigenteDesde], [ModificadaPorUsuarioId], [FechaCreacionUtc]) VALUES ('816e0e98-25d0-f111-9518-28cdc462cb4c', N'Notas_Minima', N'0', N'Decimal', N'Nota mínima de la escala', N'D-01', 0, CONVERT(datetime2,N'2026-01-01T00:00:00.0000000',126), NULL, CONVERT(datetime2,N'2026-10-25T03:38:51.9020000',126));
INSERT INTO [sis].[Politicas] ([Id], [Clave], [Valor], [TipoDato], [Descripcion], [DecisionId], [EsProvisional], [VigenteDesde], [ModificadaPorUsuarioId], [FechaCreacionUtc]) VALUES ('826e0e98-25d0-f111-9518-28cdc462cb4c', N'Notas_Maxima', N'20', N'Decimal', N'Nota máxima de la escala', N'D-01', 0, CONVERT(datetime2,N'2026-01-01T00:00:00.0000000',126), NULL, CONVERT(datetime2,N'2026-10-25T03:38:51.9020000',126));
INSERT INTO [sis].[Politicas] ([Id], [Clave], [Valor], [TipoDato], [Descripcion], [DecisionId], [EsProvisional], [VigenteDesde], [ModificadaPorUsuarioId], [FechaCreacionUtc]) VALUES ('836e0e98-25d0-f111-9518-28cdc462cb4c', N'Notas_MinimaAprobatoria', N'13', N'Decimal', N'Nota mínima para aprobar una unidad didáctica', N'D-01', 0, CONVERT(datetime2,N'2026-01-01T00:00:00.0000000',126), NULL, CONVERT(datetime2,N'2026-10-25T03:38:51.9020000',126));
INSERT INTO [sis].[Politicas] ([Id], [Clave], [Valor], [TipoDato], [Descripcion], [DecisionId], [EsProvisional], [VigenteDesde], [ModificadaPorUsuarioId], [FechaCreacionUtc]) VALUES ('846e0e98-25d0-f111-9518-28cdc462cb4c', N'Notas_DecimalesEntrada', N'2', N'Entero', N'Decimales permitidos al registrar una nota', N'D-01', 1, CONVERT(datetime2,N'2026-01-01T00:00:00.0000000',126), NULL, CONVERT(datetime2,N'2026-10-25T03:38:51.9020000',126));
INSERT INTO [sis].[Politicas] ([Id], [Clave], [Valor], [TipoDato], [Descripcion], [DecisionId], [EsProvisional], [VigenteDesde], [ModificadaPorUsuarioId], [FechaCreacionUtc]) VALUES ('856e0e98-25d0-f111-9518-28cdc462cb4c', N'Notas_DecimalesPromedioIndicador', N'2', N'Entero', N'Decimales mostrados en promedios de indicador', N'D-05', 1, CONVERT(datetime2,N'2026-01-01T00:00:00.0000000',126), NULL, CONVERT(datetime2,N'2026-10-25T03:38:51.9020000',126));
INSERT INTO [sis].[Politicas] ([Id], [Clave], [Valor], [TipoDato], [Descripcion], [DecisionId], [EsProvisional], [VigenteDesde], [ModificadaPorUsuarioId], [FechaCreacionUtc]) VALUES ('866e0e98-25d0-f111-9518-28cdc462cb4c', N'Notas_DecimalesNotaFinal', N'0', N'Entero', N'Decimales de la nota final de la unidad (0 = entero)', N'D-05', 1, CONVERT(datetime2,N'2026-01-01T00:00:00.0000000',126), NULL, CONVERT(datetime2,N'2026-10-25T03:38:51.9020000',126));
INSERT INTO [sis].[Politicas] ([Id], [Clave], [Valor], [TipoDato], [Descripcion], [DecisionId], [EsProvisional], [VigenteDesde], [ModificadaPorUsuarioId], [FechaCreacionUtc]) VALUES ('876e0e98-25d0-f111-9518-28cdc462cb4c', N'Notas_RedondeoModo', N'AwayFromZero', N'Texto', N'Redondeo: medio punto hacia arriba (15.5 => 16)', N'D-05', 1, CONVERT(datetime2,N'2026-01-01T00:00:00.0000000',126), NULL, CONVERT(datetime2,N'2026-10-25T03:38:51.9020000',126));
INSERT INTO [sis].[Politicas] ([Id], [Clave], [Valor], [TipoDato], [Descripcion], [DecisionId], [EsProvisional], [VigenteDesde], [ModificadaPorUsuarioId], [FechaCreacionUtc]) VALUES ('886e0e98-25d0-f111-9518-28cdc462cb4c', N'Evaluacion_ObligatoriaPorDefecto', N'1', N'Booleano', N'Las evaluaciones nuevas son obligatorias por defecto', N'D-03', 1, CONVERT(datetime2,N'2026-01-01T00:00:00.0000000',126), NULL, CONVERT(datetime2,N'2026-10-25T03:38:51.9020000',126));
INSERT INTO [sis].[Politicas] ([Id], [Clave], [Valor], [TipoDato], [Descripcion], [DecisionId], [EsProvisional], [VigenteDesde], [ModificadaPorUsuarioId], [FechaCreacionUtc]) VALUES ('896e0e98-25d0-f111-9518-28cdc462cb4c', N'Asistencia_TardanzasPorFalta', N'3', N'Decimal', N'Cantidad de tardanzas equivalentes a una falta', N'D-09', 1, CONVERT(datetime2,N'2026-01-01T00:00:00.0000000',126), NULL, CONVERT(datetime2,N'2026-10-25T03:38:51.9020000',126));
INSERT INTO [sis].[Politicas] ([Id], [Clave], [Valor], [TipoDato], [Descripcion], [DecisionId], [EsProvisional], [VigenteDesde], [ModificadaPorUsuarioId], [FechaCreacionUtc]) VALUES ('8a6e0e98-25d0-f111-9518-28cdc462cb4c', N'Asistencia_DpiPorcentaje', N'30', N'Decimal', N'Porcentaje de inasistencias que activa el DPI', N'D-11', 1, CONVERT(datetime2,N'2026-01-01T00:00:00.0000000',126), NULL, CONVERT(datetime2,N'2026-10-25T03:38:51.9020000',126));
INSERT INTO [sis].[Politicas] ([Id], [Clave], [Valor], [TipoDato], [Descripcion], [DecisionId], [EsProvisional], [VigenteDesde], [ModificadaPorUsuarioId], [FechaCreacionUtc]) VALUES ('8b6e0e98-25d0-f111-9518-28cdc462cb4c', N'Asistencia_DpiIncluyeIgual', N'1', N'Booleano', N'1 = el DPI se activa al ALCANZAR o superar el límite', N'D-11', 1, CONVERT(datetime2,N'2026-01-01T00:00:00.0000000',126), NULL, CONVERT(datetime2,N'2026-10-25T03:38:51.9020000',126));
INSERT INTO [sis].[Politicas] ([Id], [Clave], [Valor], [TipoDato], [Descripcion], [DecisionId], [EsProvisional], [VigenteDesde], [ModificadaPorUsuarioId], [FechaCreacionUtc]) VALUES ('8c6e0e98-25d0-f111-9518-28cdc462cb4c', N'Asistencia_NotaFinalDpi', N'0', N'Decimal', N'Nota final asignada cuando se confirma el DPI', N'D-11', 1, CONVERT(datetime2,N'2026-01-01T00:00:00.0000000',126), NULL, CONVERT(datetime2,N'2026-10-25T03:38:51.9020000',126));
INSERT INTO [sis].[Politicas] ([Id], [Clave], [Valor], [TipoDato], [Descripcion], [DecisionId], [EsProvisional], [VigenteDesde], [ModificadaPorUsuarioId], [FechaCreacionUtc]) VALUES ('8d6e0e98-25d0-f111-9518-28cdc462cb4c', N'Asistencia_AlertaAvisoPorcentaje', N'20', N'Decimal', N'Porcentaje que dispara el aviso preventivo', N'D-12', 1, CONVERT(datetime2,N'2026-01-01T00:00:00.0000000',126), NULL, CONVERT(datetime2,N'2026-10-25T03:38:51.9020000',126));
INSERT INTO [sis].[Politicas] ([Id], [Clave], [Valor], [TipoDato], [Descripcion], [DecisionId], [EsProvisional], [VigenteDesde], [ModificadaPorUsuarioId], [FechaCreacionUtc]) VALUES ('8e6e0e98-25d0-f111-9518-28cdc462cb4c', N'Asistencia_AlertaCriticaPorcentaje', N'25', N'Decimal', N'Porcentaje que dispara la alerta crítica', N'D-12', 1, CONVERT(datetime2,N'2026-01-01T00:00:00.0000000',126), NULL, CONVERT(datetime2,N'2026-10-25T03:38:51.9020000',126));
INSERT INTO [sis].[Politicas] ([Id], [Clave], [Valor], [TipoDato], [Descripcion], [DecisionId], [EsProvisional], [VigenteDesde], [ModificadaPorUsuarioId], [FechaCreacionUtc]) VALUES ('8f6e0e98-25d0-f111-9518-28cdc462cb4c', N'Justificacion_PlazoDiasHabiles', N'5', N'Entero', N'Días hábiles para solicitar justificación', N'D-13', 1, CONVERT(datetime2,N'2026-01-01T00:00:00.0000000',126), NULL, CONVERT(datetime2,N'2026-10-25T03:38:51.9020000',126));
INSERT INTO [sis].[Politicas] ([Id], [Clave], [Valor], [TipoDato], [Descripcion], [DecisionId], [EsProvisional], [VigenteDesde], [ModificadaPorUsuarioId], [FechaCreacionUtc]) VALUES ('906e0e98-25d0-f111-9518-28cdc462cb4c', N'Justificacion_AdjuntoMaxMb', N'5', N'Entero', N'Tamaño máximo del documento adjunto (MB)', N'D-13', 1, CONVERT(datetime2,N'2026-01-01T00:00:00.0000000',126), NULL, CONVERT(datetime2,N'2026-10-25T03:38:51.9020000',126));
INSERT INTO [sis].[Politicas] ([Id], [Clave], [Valor], [TipoDato], [Descripcion], [DecisionId], [EsProvisional], [VigenteDesde], [ModificadaPorUsuarioId], [FechaCreacionUtc]) VALUES ('916e0e98-25d0-f111-9518-28cdc462cb4c', N'Rectificacion_PlazoDiasCalendario', N'15', N'Entero', N'Plazo para solicitar rectificación desde el cierre', N'D-14', 1, CONVERT(datetime2,N'2026-01-01T00:00:00.0000000',126), NULL, CONVERT(datetime2,N'2026-10-25T03:38:51.9020000',126));
INSERT INTO [sis].[Politicas] ([Id], [Clave], [Valor], [TipoDato], [Descripcion], [DecisionId], [EsProvisional], [VigenteDesde], [ModificadaPorUsuarioId], [FechaCreacionUtc]) VALUES ('926e0e98-25d0-f111-9518-28cdc462cb4c', N'Rectificacion_DobleAprobacion', N'0', N'Booleano', N'1 = exige un segundo aprobador', N'D-14', 1, CONVERT(datetime2,N'2026-01-01T00:00:00.0000000',126), NULL, CONVERT(datetime2,N'2026-10-25T03:38:51.9020000',126));
INSERT INTO [sis].[Politicas] ([Id], [Clave], [Valor], [TipoDato], [Descripcion], [DecisionId], [EsProvisional], [VigenteDesde], [ModificadaPorUsuarioId], [FechaCreacionUtc]) VALUES ('936e0e98-25d0-f111-9518-28cdc462cb4c', N'Rectificacion_MotivoMinCaracteres', N'20', N'Entero', N'Longitud mínima del motivo', N'D-14', 1, CONVERT(datetime2,N'2026-01-01T00:00:00.0000000',126), NULL, CONVERT(datetime2,N'2026-10-25T03:38:51.9020000',126));
INSERT INTO [sis].[Politicas] ([Id], [Clave], [Valor], [TipoDato], [Descripcion], [DecisionId], [EsProvisional], [VigenteDesde], [ModificadaPorUsuarioId], [FechaCreacionUtc]) VALUES ('946e0e98-25d0-f111-9518-28cdc462cb4c', N'Seguridad_PasswordMinLongitud', N'10', N'Entero', N'Longitud mínima de contraseña', N'D-19', 1, CONVERT(datetime2,N'2026-01-01T00:00:00.0000000',126), NULL, CONVERT(datetime2,N'2026-10-25T03:38:51.9020000',126));
INSERT INTO [sis].[Politicas] ([Id], [Clave], [Valor], [TipoDato], [Descripcion], [DecisionId], [EsProvisional], [VigenteDesde], [ModificadaPorUsuarioId], [FechaCreacionUtc]) VALUES ('956e0e98-25d0-f111-9518-28cdc462cb4c', N'Seguridad_PbkdfIteraciones', N'600000', N'Entero', N'Iteraciones PBKDF2-HMAC-SHA256 para nuevas contraseñas', N'D-19', 1, CONVERT(datetime2,N'2026-01-01T00:00:00.0000000',126), NULL, CONVERT(datetime2,N'2026-10-25T03:38:51.9020000',126));
INSERT INTO [sis].[Politicas] ([Id], [Clave], [Valor], [TipoDato], [Descripcion], [DecisionId], [EsProvisional], [VigenteDesde], [ModificadaPorUsuarioId], [FechaCreacionUtc]) VALUES ('966e0e98-25d0-f111-9518-28cdc462cb4c', N'Seguridad_MaxIntentosFallidos', N'5', N'Entero', N'Intentos fallidos antes del bloqueo', N'D-20', 1, CONVERT(datetime2,N'2026-01-01T00:00:00.0000000',126), NULL, CONVERT(datetime2,N'2026-10-25T03:38:51.9020000',126));
INSERT INTO [sis].[Politicas] ([Id], [Clave], [Valor], [TipoDato], [Descripcion], [DecisionId], [EsProvisional], [VigenteDesde], [ModificadaPorUsuarioId], [FechaCreacionUtc]) VALUES ('976e0e98-25d0-f111-9518-28cdc462cb4c', N'Seguridad_BloqueoMinutos', N'15', N'Entero', N'Minutos de bloqueo base (progresivo)', N'D-20', 1, CONVERT(datetime2,N'2026-01-01T00:00:00.0000000',126), NULL, CONVERT(datetime2,N'2026-10-25T03:38:51.9020000',126));
INSERT INTO [sis].[Politicas] ([Id], [Clave], [Valor], [TipoDato], [Descripcion], [DecisionId], [EsProvisional], [VigenteDesde], [ModificadaPorUsuarioId], [FechaCreacionUtc]) VALUES ('986e0e98-25d0-f111-9518-28cdc462cb4c', N'Seguridad_AccessTokenMinutos', N'15', N'Entero', N'Duración del token de acceso', N'D-20', 1, CONVERT(datetime2,N'2026-01-01T00:00:00.0000000',126), NULL, CONVERT(datetime2,N'2026-10-25T03:38:51.9020000',126));
INSERT INTO [sis].[Politicas] ([Id], [Clave], [Valor], [TipoDato], [Descripcion], [DecisionId], [EsProvisional], [VigenteDesde], [ModificadaPorUsuarioId], [FechaCreacionUtc]) VALUES ('996e0e98-25d0-f111-9518-28cdc462cb4c', N'Seguridad_InactividadMinutos', N'20', N'Entero', N'Cierre de sesión por inactividad', N'D-20', 1, CONVERT(datetime2,N'2026-01-01T00:00:00.0000000',126), NULL, CONVERT(datetime2,N'2026-10-25T03:38:51.9020000',126));
INSERT INTO [sis].[Politicas] ([Id], [Clave], [Valor], [TipoDato], [Descripcion], [DecisionId], [EsProvisional], [VigenteDesde], [ModificadaPorUsuarioId], [FechaCreacionUtc]) VALUES ('9a6e0e98-25d0-f111-9518-28cdc462cb4c', N'Cliente_VersionMinima', N'1.0.0', N'Texto', N'Versión mínima de la aplicación cliente aceptada', N'D-02', 1, CONVERT(datetime2,N'2026-01-01T00:00:00.0000000',126), NULL, CONVERT(datetime2,N'2026-10-25T03:38:51.9020000',126));
INSERT INTO [sis].[Politicas] ([Id], [Clave], [Valor], [TipoDato], [Descripcion], [DecisionId], [EsProvisional], [VigenteDesde], [ModificadaPorUsuarioId], [FechaCreacionUtc]) VALUES ('9b6e0e98-25d0-f111-9518-28cdc462cb4c', N'Notificacion_ReintentosMax', N'3', N'Entero', N'Reintentos de envío de correo', N'D-23', 1, CONVERT(datetime2,N'2026-01-01T00:00:00.0000000',126), NULL, CONVERT(datetime2,N'2026-10-25T03:38:51.9020000',126));
INSERT INTO [sis].[Politicas] ([Id], [Clave], [Valor], [TipoDato], [Descripcion], [DecisionId], [EsProvisional], [VigenteDesde], [ModificadaPorUsuarioId], [FechaCreacionUtc]) VALUES ('9c6e0e98-25d0-f111-9518-28cdc462cb4c', N'Notificacion_EsperaMinutos', N'1,5,15', N'Texto', N'Espera creciente entre reintentos (minutos)', N'D-23', 1, CONVERT(datetime2,N'2026-01-01T00:00:00.0000000',126), NULL, CONVERT(datetime2,N'2026-10-25T03:38:51.9020000',126));
INSERT INTO [sis].[Politicas] ([Id], [Clave], [Valor], [TipoDato], [Descripcion], [DecisionId], [EsProvisional], [VigenteDesde], [ModificadaPorUsuarioId], [FechaCreacionUtc]) VALUES ('9d6e0e98-25d0-f111-9518-28cdc462cb4c', N'Retencion_AuditoriaAnios', N'10', N'Entero', N'Años de conservación de la auditoría', N'D-25', 1, CONVERT(datetime2,N'2026-01-01T00:00:00.0000000',126), NULL, CONVERT(datetime2,N'2026-10-25T03:38:51.9020000',126));
INSERT INTO [sis].[Politicas] ([Id], [Clave], [Valor], [TipoDato], [Descripcion], [DecisionId], [EsProvisional], [VigenteDesde], [ModificadaPorUsuarioId], [FechaCreacionUtc]) VALUES ('9e6e0e98-25d0-f111-9518-28cdc462cb4c', N'Retencion_AsistenciaAnios', N'5', N'Entero', N'Años de conservación de la asistencia detallada', N'D-26', 1, CONVERT(datetime2,N'2026-01-01T00:00:00.0000000',126), NULL, CONVERT(datetime2,N'2026-10-25T03:38:51.9020000',126));
INSERT INTO [sis].[Politicas] ([Id], [Clave], [Valor], [TipoDato], [Descripcion], [DecisionId], [EsProvisional], [VigenteDesde], [ModificadaPorUsuarioId], [FechaCreacionUtc]) VALUES ('9f6e0e98-25d0-f111-9518-28cdc462cb4c', N'Respaldo_CompletoHora', N'23:00', N'Texto', N'Hora del respaldo completo diario', N'D-27', 1, CONVERT(datetime2,N'2026-01-01T00:00:00.0000000',126), NULL, CONVERT(datetime2,N'2026-10-25T03:38:51.9020000',126));
INSERT INTO [sis].[Politicas] ([Id], [Clave], [Valor], [TipoDato], [Descripcion], [DecisionId], [EsProvisional], [VigenteDesde], [ModificadaPorUsuarioId], [FechaCreacionUtc]) VALUES ('a06e0e98-25d0-f111-9518-28cdc462cb4c', N'Respaldo_DiferencialHoras', N'6', N'Entero', N'Cada cuántas horas se hace el respaldo diferencial', N'D-27', 1, CONVERT(datetime2,N'2026-01-01T00:00:00.0000000',126), NULL, CONVERT(datetime2,N'2026-10-25T03:38:51.9020000',126));
INSERT INTO [sis].[Politicas] ([Id], [Clave], [Valor], [TipoDato], [Descripcion], [DecisionId], [EsProvisional], [VigenteDesde], [ModificadaPorUsuarioId], [FechaCreacionUtc]) VALUES ('a16e0e98-25d0-f111-9518-28cdc462cb4c', N'Respaldo_LogMinutos', N'30', N'Entero', N'Cada cuántos minutos se respalda el log de transacciones', N'D-27', 1, CONVERT(datetime2,N'2026-01-01T00:00:00.0000000',126), NULL, CONVERT(datetime2,N'2026-10-25T03:38:51.9020000',126));
INSERT INTO [sis].[Politicas] ([Id], [Clave], [Valor], [TipoDato], [Descripcion], [DecisionId], [EsProvisional], [VigenteDesde], [ModificadaPorUsuarioId], [FechaCreacionUtc]) VALUES ('a26e0e98-25d0-f111-9518-28cdc462cb4c', N'Respaldo_RetencionDiariosDias', N'30', N'Entero', N'Días que se conservan los respaldos diarios', N'D-27', 1, CONVERT(datetime2,N'2026-01-01T00:00:00.0000000',126), NULL, CONVERT(datetime2,N'2026-10-25T03:38:51.9020000',126));
INSERT INTO [sis].[Politicas] ([Id], [Clave], [Valor], [TipoDato], [Descripcion], [DecisionId], [EsProvisional], [VigenteDesde], [ModificadaPorUsuarioId], [FechaCreacionUtc]) VALUES ('a36e0e98-25d0-f111-9518-28cdc462cb4c', N'Respaldo_RetencionSemanales', N'12', N'Entero', N'Semanas que se conservan los respaldos semanales', N'D-27', 1, CONVERT(datetime2,N'2026-01-01T00:00:00.0000000',126), NULL, CONVERT(datetime2,N'2026-10-25T03:38:51.9020000',126));
INSERT INTO [sis].[Politicas] ([Id], [Clave], [Valor], [TipoDato], [Descripcion], [DecisionId], [EsProvisional], [VigenteDesde], [ModificadaPorUsuarioId], [FechaCreacionUtc]) VALUES ('a46e0e98-25d0-f111-9518-28cdc462cb4c', N'Respaldo_RetencionMensuales', N'12', N'Entero', N'Meses que se conservan los respaldos mensuales', N'D-27', 1, CONVERT(datetime2,N'2026-01-01T00:00:00.0000000',126), NULL, CONVERT(datetime2,N'2026-10-25T03:38:51.9020000',126));
INSERT INTO [sis].[Politicas] ([Id], [Clave], [Valor], [TipoDato], [Descripcion], [DecisionId], [EsProvisional], [VigenteDesde], [ModificadaPorUsuarioId], [FechaCreacionUtc]) VALUES ('a56e0e98-25d0-f111-9518-28cdc462cb4c', N'Respaldo_RetencionAnuales', N'5', N'Entero', N'Años que se conservan los respaldos anuales', N'D-27', 1, CONVERT(datetime2,N'2026-01-01T00:00:00.0000000',126), NULL, CONVERT(datetime2,N'2026-10-25T03:38:51.9020000',126));
INSERT INTO [sis].[Politicas] ([Id], [Clave], [Valor], [TipoDato], [Descripcion], [DecisionId], [EsProvisional], [VigenteDesde], [ModificadaPorUsuarioId], [FechaCreacionUtc]) VALUES ('a66e0e98-25d0-f111-9518-28cdc462cb4c', N'Respaldo_VerificacionDias', N'7', N'Entero', N'Cada cuántos días se verifica una restauración', N'D-27', 1, CONVERT(datetime2,N'2026-01-01T00:00:00.0000000',126), NULL, CONVERT(datetime2,N'2026-10-25T03:38:51.9020000',126));
INSERT INTO [sis].[Politicas] ([Id], [Clave], [Valor], [TipoDato], [Descripcion], [DecisionId], [EsProvisional], [VigenteDesde], [ModificadaPorUsuarioId], [FechaCreacionUtc]) VALUES ('a76e0e98-25d0-f111-9518-28cdc462cb4c', N'Foto_MaxMb', N'5', N'Entero', N'Tamaño máximo de la foto de perfil (MB)', NULL, 1, CONVERT(datetime2,N'2026-01-01T00:00:00.0000000',126), NULL, CONVERT(datetime2,N'2026-10-25T03:38:51.9020000',126));
INSERT INTO [sis].[Politicas] ([Id], [Clave], [Valor], [TipoDato], [Descripcion], [DecisionId], [EsProvisional], [VigenteDesde], [ModificadaPorUsuarioId], [FechaCreacionUtc]) VALUES ('a86e0e98-25d0-f111-9518-28cdc462cb4c', N'Foto_CambiosPorDia', N'5', N'Entero', N'Cambios de foto permitidos por usuario por día', NULL, 1, CONVERT(datetime2,N'2026-01-01T00:00:00.0000000',126), NULL, CONVERT(datetime2,N'2026-10-25T03:38:51.9020000',126));
INSERT INTO [sis].[Politicas] ([Id], [Clave], [Valor], [TipoDato], [Descripcion], [DecisionId], [EsProvisional], [VigenteDesde], [ModificadaPorUsuarioId], [FechaCreacionUtc]) VALUES ('a96e0e98-25d0-f111-9518-28cdc462cb4c', N'Foto_LadoPx', N'512', N'Entero', N'Lado de la imagen final (px)', NULL, 1, CONVERT(datetime2,N'2026-01-01T00:00:00.0000000',126), NULL, CONVERT(datetime2,N'2026-10-25T03:38:51.9020000',126));
INSERT INTO [sis].[Politicas] ([Id], [Clave], [Valor], [TipoDato], [Descripcion], [DecisionId], [EsProvisional], [VigenteDesde], [ModificadaPorUsuarioId], [FechaCreacionUtc]) VALUES ('aa6e0e98-25d0-f111-9518-28cdc462cb4c', N'Foto_MiniaturaPx', N'128', N'Entero', N'Lado de la miniatura (px)', NULL, 1, CONVERT(datetime2,N'2026-01-01T00:00:00.0000000',126), NULL, CONVERT(datetime2,N'2026-10-25T03:38:51.9020000',126));
INSERT INTO [sis].[Politicas] ([Id], [Clave], [Valor], [TipoDato], [Descripcion], [DecisionId], [EsProvisional], [VigenteDesde], [ModificadaPorUsuarioId], [FechaCreacionUtc]) VALUES ('ab6e0e98-25d0-f111-9518-28cdc462cb4c', N'Foto_MinPx', N'200', N'Entero', N'Dimensión mínima aceptada (px)', NULL, 1, CONVERT(datetime2,N'2026-01-01T00:00:00.0000000',126), NULL, CONVERT(datetime2,N'2026-10-25T03:38:51.9020000',126));
INSERT INTO [sis].[Politicas] ([Id], [Clave], [Valor], [TipoDato], [Descripcion], [DecisionId], [EsProvisional], [VigenteDesde], [ModificadaPorUsuarioId], [FechaCreacionUtc]) VALUES ('ac6e0e98-25d0-f111-9518-28cdc462cb4c', N'Foto_MaxPx', N'6000', N'Entero', N'Dimensión máxima aceptada (px)', NULL, 1, CONVERT(datetime2,N'2026-01-01T00:00:00.0000000',126), NULL, CONVERT(datetime2,N'2026-10-25T03:38:51.9020000',126));
INSERT INTO [sis].[Politicas] ([Id], [Clave], [Valor], [TipoDato], [Descripcion], [DecisionId], [EsProvisional], [VigenteDesde], [ModificadaPorUsuarioId], [FechaCreacionUtc]) VALUES ('e06abb24-b8fd-f111-957b-28cdc462cb4c', N'Institucion_Nombre', N'Instituto de Educación Superior Tecnológico Público "Julio César Tello"', N'Texto', N'Nombre oficial de la institución para actas y certificados', NULL, 0, CONVERT(datetime2,N'2026-01-01T00:00:00.0000000',126), NULL, CONVERT(datetime2,N'2026-12-22T03:31:16.7330000',126));
INSERT INTO [sis].[Politicas] ([Id], [Clave], [Valor], [TipoDato], [Descripcion], [DecisionId], [EsProvisional], [VigenteDesde], [ModificadaPorUsuarioId], [FechaCreacionUtc]) VALUES ('e16abb24-b8fd-f111-957b-28cdc462cb4c', N'Institucion_CodigoModular', N'0623082', N'Texto', N'Código modular oficial del IESTP Julio César Tello (DRELM/convocatorias 2024-2026)', NULL, 0, CONVERT(datetime2,N'2026-01-01T00:00:00.0000000',126), NULL, CONVERT(datetime2,N'2026-12-22T03:31:16.7330000',126));
INSERT INTO [sis].[Politicas] ([Id], [Clave], [Valor], [TipoDato], [Descripcion], [DecisionId], [EsProvisional], [VigenteDesde], [ModificadaPorUsuarioId], [FechaCreacionUtc]) VALUES ('e26abb24-b8fd-f111-957b-28cdc462cb4c', N'Institucion_Direccion', N'Mz. "A", Lote 1, Sector Tercero, Grupo Residencial 2 (Ref. Avenidas Bolívar y Central), Villa El Salvador, Lima', N'Texto', N'Dirección oficial institucional', NULL, 0, CONVERT(datetime2,N'2026-01-01T00:00:00.0000000',126), NULL, CONVERT(datetime2,N'2026-12-22T03:31:16.7340000',126));
INSERT INTO [sis].[Politicas] ([Id], [Clave], [Valor], [TipoDato], [Descripcion], [DecisionId], [EsProvisional], [VigenteDesde], [ModificadaPorUsuarioId], [FechaCreacionUtc]) VALUES ('e36abb24-b8fd-f111-957b-28cdc462cb4c', N'Institucion_DirectorGeneral', N'Mg. Marcos Sandoval Yeren', N'Texto', N'Director General vigente desde enero de 2026', NULL, 0, CONVERT(datetime2,N'2026-01-01T00:00:00.0000000',126), NULL, CONVERT(datetime2,N'2026-12-22T03:31:16.7340000',126));
INSERT INTO [sis].[Politicas] ([Id], [Clave], [Valor], [TipoDato], [Descripcion], [DecisionId], [EsProvisional], [VigenteDesde], [ModificadaPorUsuarioId], [FechaCreacionUtc]) VALUES ('e46abb24-b8fd-f111-957b-28cdc462cb4c', N'Institucion_Telefonos', N'(01) 287-3676 / (01) 287-8585 / (01) 287-9783', N'Texto', N'Teléfonos institucionales publicados en iestpjctello.edu.pe', NULL, 0, CONVERT(datetime2,N'2026-01-01T00:00:00.0000000',126), NULL, CONVERT(datetime2,N'2026-12-22T03:31:16.7340000',126));
INSERT INTO [sis].[Politicas] ([Id], [Clave], [Valor], [TipoDato], [Descripcion], [DecisionId], [EsProvisional], [VigenteDesde], [ModificadaPorUsuarioId], [FechaCreacionUtc]) VALUES ('e56abb24-b8fd-f111-957b-28cdc462cb4c', N'Institucion_Correo', N'info@iestpjctello.edu.pe', N'Texto', N'Correo institucional de contacto', NULL, 0, CONVERT(datetime2,N'2026-01-01T00:00:00.0000000',126), NULL, CONVERT(datetime2,N'2026-12-22T03:31:16.7340000',126));
INSERT INTO [sis].[Politicas] ([Id], [Clave], [Valor], [TipoDato], [Descripcion], [DecisionId], [EsProvisional], [VigenteDesde], [ModificadaPorUsuarioId], [FechaCreacionUtc]) VALUES ('e66abb24-b8fd-f111-957b-28cdc462cb4c', N'Institucion_HorarioAtencion', N'Lunes a viernes, 8:00 a. m. a 10:00 p. m.', N'Texto', N'Horario de atención publicado', NULL, 0, CONVERT(datetime2,N'2026-01-01T00:00:00.0000000',126), NULL, CONVERT(datetime2,N'2026-12-22T03:31:16.7340000',126));
INSERT INTO [sis].[Politicas] ([Id], [Clave], [Valor], [TipoDato], [Descripcion], [DecisionId], [EsProvisional], [VigenteDesde], [ModificadaPorUsuarioId], [FechaCreacionUtc]) VALUES ('e76abb24-b8fd-f111-957b-28cdc462cb4c', N'Institucion_SitioWeb', N'https://iestpjctello.edu.pe/', N'Texto', N'Portal web oficial', NULL, 0, CONVERT(datetime2,N'2026-01-01T00:00:00.0000000',126), NULL, CONVERT(datetime2,N'2026-12-22T03:31:16.7340000',126));
INSERT INTO [sis].[Politicas] ([Id], [Clave], [Valor], [TipoDato], [Descripcion], [DecisionId], [EsProvisional], [VigenteDesde], [ModificadaPorUsuarioId], [FechaCreacionUtc]) VALUES ('e86abb24-b8fd-f111-957b-28cdc462cb4c', N'Institucion_Turnos', N'Diurno, Nocturno', N'Texto', N'Turnos oficiales de estudio', NULL, 0, CONVERT(datetime2,N'2026-01-01T00:00:00.0000000',126), NULL, CONVERT(datetime2,N'2026-12-22T03:31:16.7340000',126));
INSERT INTO [sis].[Politicas] ([Id], [Clave], [Valor], [TipoDato], [Descripcion], [DecisionId], [EsProvisional], [VigenteDesde], [ModificadaPorUsuarioId], [FechaCreacionUtc]) VALUES ('e96abb24-b8fd-f111-957b-28cdc462cb4c', N'Institucion_NivelDuracion', N'Profesional Técnico - 3 años / 6 semestres (ciclos I al VI)', N'Texto', N'Nivel formativo y duración', NULL, 0, CONVERT(datetime2,N'2026-01-01T00:00:00.0000000',126), NULL, CONVERT(datetime2,N'2026-12-22T03:31:16.7340000',126));
INSERT INTO [sis].[Politicas] ([Id], [Clave], [Valor], [TipoDato], [Descripcion], [DecisionId], [EsProvisional], [VigenteDesde], [ModificadaPorUsuarioId], [FechaCreacionUtc]) VALUES ('ea6abb24-b8fd-f111-957b-28cdc462cb4c', N'Institucion_NormativaLAG', N'RVM N° 049-2022-MINEDU', N'Texto', N'Lineamientos Académicos Generales vigentes (escala vigesimal y nota mínima 13)', NULL, 0, CONVERT(datetime2,N'2026-01-01T00:00:00.0000000',126), NULL, CONVERT(datetime2,N'2026-12-22T03:31:16.7340000',126));
GO
GO
GO
GO
-- Código de local y dirección: https://www.deperu.com/educacion/instituto-educacion-superior/instituto-julio-cesar-tello-villa-el-salvador-8345
-- Teléfonos y correo institucional: https://iestpjctello.edu.pe/contacto/
INSERT INTO [sis].[Institucion] ([Codigo], [Nombre], [Direccion], [Telefono], [Correo], [FechaRegistroUtc], [FechaModificacionUtc])
VALUES ('344106', N'Instituto de Educación Superior Tecnológico Público Julio César Tello', N'Av. Bolívar 100, Sector 3, Grupo 2, Villa El Salvador, Lima, Perú', N'(01) 287-3676 / (01) 287-8585 / (01) 287-9783', N'info@iestpjctello.edu.pe', SYSUTCDATETIME(), NULL);
GO
IF NOT EXISTS (SELECT 1 FROM [seg].[Roles] WHERE [Nombre] = N'Alumno')
	INSERT INTO [seg].[Roles] ([Id], [Nombre], [Descripcion], [EsDelSistema]) VALUES ('4c6e0e98-25d0-f111-9518-28cdc462cb4c', N'Alumno', N'Consulta solo su información académica y su perfil.', 1);
IF NOT EXISTS (SELECT 1 FROM [seg].[Roles] WHERE [Nombre] = N'Docente')
	INSERT INTO [seg].[Roles] ([Id], [Nombre], [Descripcion], [EsDelSistema]) VALUES ('4d6e0e98-25d0-f111-9518-28cdc462cb4c', N'Docente', N'Registra notas y asistencia de sus secciones asignadas.', 1);
IF NOT EXISTS (SELECT 1 FROM [seg].[Roles] WHERE [Nombre] = N'Administrador')
	INSERT INTO [seg].[Roles] ([Id], [Nombre], [Descripcion], [EsDelSistema]) VALUES ('4f6e0e98-25d0-f111-9518-28cdc462cb4c', N'Administrador', N'Rol técnico: cuentas, respaldos y configuración. No ve ni edita notas.', 1);
DECLARE @RolAlumnoId uniqueidentifier = (SELECT [Id] FROM [seg].[Roles] WHERE [Nombre] = N'Alumno');
DECLARE @RolDocenteId uniqueidentifier = (SELECT [Id] FROM [seg].[Roles] WHERE [Nombre] = N'Docente');
DECLARE @RolAdministradorId uniqueidentifier = (SELECT [Id] FROM [seg].[Roles] WHERE [Nombre] = N'Administrador');
IF @RolAlumnoId IS NULL OR @RolDocenteId IS NULL OR @RolAdministradorId IS NULL
BEGIN
	THROW 51100, N'No se encontraron los roles institucionales requeridos.', 1;
END;
INSERT INTO [seg].[UsuariosRoles] ([UsuarioId], [RolId], [AsignadoPorUsuarioId], [FechaAsignacionUtc])
SELECT DISTINCT usuario.[Id], @RolDocenteId, NULL, SYSUTCDATETIME()
FROM [seg].[Usuarios] AS usuario
INNER JOIN [aca].[Docentes] AS docente ON docente.[PersonaId] = usuario.[PersonaId]
WHERE NOT EXISTS (SELECT 1 FROM [seg].[UsuariosRoles] AS asignacion WHERE asignacion.[UsuarioId] = usuario.[Id] AND asignacion.[RolId] = @RolDocenteId);
INSERT INTO [seg].[UsuariosRoles] ([UsuarioId], [RolId], [AsignadoPorUsuarioId], [FechaAsignacionUtc])
SELECT DISTINCT usuario.[Id], @RolAlumnoId, NULL, SYSUTCDATETIME()
FROM [seg].[Usuarios] AS usuario
INNER JOIN [aca].[Estudiantes] AS estudiante ON estudiante.[PersonaId] = usuario.[PersonaId]
WHERE NOT EXISTS (SELECT 1 FROM [seg].[UsuariosRoles] AS asignacion WHERE asignacion.[UsuarioId] = usuario.[Id] AND asignacion.[RolId] = @RolAlumnoId);
DECLARE @DemoPersonaId uniqueidentifier = NEWID();
DECLARE @DemoUsuarioId uniqueidentifier = NEWID();
IF EXISTS (SELECT 1 FROM [seg].[Usuarios] WHERE [CodigoInstitucional] = 'DEMO-JCT50' OR [CorreoInstitucional] = N'pruebatello50@gmail.com')
BEGIN
	THROW 51101, N'El código o correo de demostración ya está asignado.', 1;
END;
IF EXISTS (SELECT 1 FROM [seg].[Personas] WHERE [TipoDocumento] = 'OTR' AND [NumeroDocumento] = 'DEMO-202650')
BEGIN
	THROW 51102, N'El documento ficticio de demostración ya está asignado.', 1;
END;
INSERT INTO [seg].[Personas] ([Id], [TipoDocumento], [NumeroDocumento], [Nombres], [Apellidos], [FechaNacimiento], [Telefono], [CorreoPersonal], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc])
VALUES (@DemoPersonaId, 'OTR', 'DEMO-202650', N'Usuario de Prueba', N'Demostración Académica', NULL, NULL, N'pruebatello50@gmail.com', 1, SYSUTCDATETIME(), NULL);
INSERT INTO [seg].[Usuarios] ([Id], [PersonaId], [CodigoInstitucional], [CorreoInstitucional], [PasswordHash], [PasswordSalt], [PasswordAlgoritmo], [PasswordIteraciones], [RequiereCambioPassword], [PasswordCambiadaUtc], [IntentosFallidos], [BloqueadoHastaUtc], [UltimoAccesoUtc], [EstaActivo], [FechaCreacionUtc], [FechaModificacionUtc])
VALUES (@DemoUsuarioId, @DemoPersonaId, 'DEMO-JCT50', N'pruebatello50@gmail.com', 0x032F0888DBDDF59DE8BDCF9968AEB5B980F0695B7F93012583A1E55BE2291B23, 0xC1CAA8BC7FF2C583DD087DE1F576B2E7E43AFCFFC0EB5A5FCAA2AA1921BF7FCB, 'PBKDF2-HMAC-SHA256', 600000, 1, NULL, 0, NULL, NULL, 1, SYSUTCDATETIME(), NULL);
INSERT INTO [seg].[UsuariosRoles] ([UsuarioId], [RolId], [AsignadoPorUsuarioId], [FechaAsignacionUtc])
VALUES (@DemoUsuarioId, @RolAdministradorId, NULL, SYSUTCDATETIME());
INSERT INTO [sis].[Notificaciones] ([Id], [UsuarioId], [Tipo], [Titulo], [Mensaje], [EntidadTipo], [EntidadId], [EsLeida], [LeidaUtc], [CreadaUtc])
VALUES (NEWID(), @DemoUsuarioId, 'Sistema', N'Cuenta de demostración lista', N'La cuenta de demostración requiere cambiar la contraseña antes de continuar.', NULL, NULL, 0, NULL, SYSUTCDATETIME());
INSERT INTO [sis].[PreferenciasNotificacion] ([UsuarioId], [RecibirCorreo], [AlertasAsistencia], [NotasPublicadas], [Solicitudes])
SELECT usuario.[Id], 0, 1, 1, 1
FROM [seg].[Usuarios] AS usuario
WHERE NOT EXISTS (SELECT 1 FROM [sis].[PreferenciasNotificacion] AS preferencia WHERE preferencia.[UsuarioId] = usuario.[Id]);
INSERT INTO [doc].[Correlativos] ([Tipo], [Anio], [UltimoNumero])
SELECT tipo.[Nombre], YEAR(SYSUTCDATETIME()), 0
FROM (VALUES ('Acta'), ('Certificado')) AS tipo ([Nombre])
WHERE NOT EXISTS (SELECT 1 FROM [doc].[Correlativos] AS correlativo WHERE correlativo.[Tipo] = tipo.[Nombre] AND correlativo.[Anio] = YEAR(SYSUTCDATETIME()));
IF EXISTS (
	SELECT 1 FROM [seg].[Usuarios] AS usuario
	INNER JOIN [seg].[Personas] AS persona ON persona.[Id] = usuario.[PersonaId]
	WHERE usuario.[EstaActivo] = 1 AND persona.[EstaActivo] = 1
	AND NOT EXISTS (SELECT 1 FROM [seg].[UsuariosRoles] AS asignacion WHERE asignacion.[UsuarioId] = usuario.[Id])
)
BEGIN
	THROW 51103, N'Hay usuarios activos sin rol asignado.', 1;
END;
IF EXISTS (
	SELECT 1 FROM [seg].[Usuarios] AS usuario
	INNER JOIN [aca].[Docentes] AS docente ON docente.[PersonaId] = usuario.[PersonaId]
	WHERE NOT EXISTS (SELECT 1 FROM [seg].[UsuariosRoles] AS asignacion WHERE asignacion.[UsuarioId] = usuario.[Id] AND asignacion.[RolId] = @RolDocenteId)
)
BEGIN
	THROW 51104, N'Hay cuentas docentes sin el rol Docente.', 1;
END;
IF EXISTS (
	SELECT 1 FROM [seg].[Usuarios] AS usuario
	INNER JOIN [aca].[Estudiantes] AS estudiante ON estudiante.[PersonaId] = usuario.[PersonaId]
	WHERE NOT EXISTS (SELECT 1 FROM [seg].[UsuariosRoles] AS asignacion WHERE asignacion.[UsuarioId] = usuario.[Id] AND asignacion.[RolId] = @RolAlumnoId)
)
BEGIN
	THROW 51105, N'Hay cuentas de estudiantes sin el rol Alumno.', 1;
END;
GO
ALTER TABLE [aca].[AsignacionesDocentes] WITH CHECK CHECK CONSTRAINT ALL;
GO
ALTER TABLE [aca].[Docentes] WITH CHECK CHECK CONSTRAINT ALL;
GO
ALTER TABLE [aca].[Estudiantes] WITH CHECK CHECK CONSTRAINT ALL;
GO
ALTER TABLE [aca].[Matriculas] WITH CHECK CHECK CONSTRAINT ALL;
GO
ALTER TABLE [aca].[ModulosFormativos] WITH CHECK CHECK CONSTRAINT ALL;
GO
ALTER TABLE [aca].[MovimientosMatricula] WITH CHECK CHECK CONSTRAINT ALL;
GO
ALTER TABLE [aca].[Periodos] WITH CHECK CHECK CONSTRAINT ALL;
GO
ALTER TABLE [aca].[Programas] WITH CHECK CHECK CONSTRAINT ALL;
GO
ALTER TABLE [aca].[Secciones] WITH CHECK CHECK CONSTRAINT ALL;
GO
ALTER TABLE [aca].[UnidadesDidacticas] WITH CHECK CHECK CONSTRAINT ALL;
GO
ALTER TABLE [asi].[Asistencias] WITH CHECK CHECK CONSTRAINT ALL;
GO
ALTER TABLE [asi].[JustificacionesInasistencia] WITH CHECK CHECK CONSTRAINT ALL;
GO
ALTER TABLE [asi].[SesionesAsistencia] WITH CHECK CHECK CONSTRAINT ALL;
GO
ALTER TABLE [aud].[Auditoria] WITH CHECK CHECK CONSTRAINT ALL;
GO
ALTER TABLE [aud].[EventosAcceso] WITH CHECK CHECK CONSTRAINT ALL;
GO
ALTER TABLE [doc].[Adjuntos] WITH CHECK CHECK CONSTRAINT ALL;
GO
ALTER TABLE [doc].[Correlativos] WITH CHECK CHECK CONSTRAINT ALL;
GO
ALTER TABLE [doc].[EmisionesDocumento] WITH CHECK CHECK CONSTRAINT ALL;
GO
ALTER TABLE [evl].[Evaluaciones] WITH CHECK CHECK CONSTRAINT ALL;
GO
ALTER TABLE [evl].[HistorialNotas] WITH CHECK CHECK CONSTRAINT ALL;
GO
ALTER TABLE [evl].[IndicadoresLogro] WITH CHECK CHECK CONSTRAINT ALL;
GO
ALTER TABLE [evl].[Notas] WITH CHECK CHECK CONSTRAINT ALL;
GO
ALTER TABLE [evl].[RegistrosAuxiliares] WITH CHECK CHECK CONSTRAINT ALL;
GO
ALTER TABLE [evl].[ResultadosUnidad] WITH CHECK CHECK CONSTRAINT ALL;
GO
ALTER TABLE [evl].[SolicitudesRectificacion] WITH CHECK CHECK CONSTRAINT ALL;
GO
ALTER TABLE [seg].[FotosPerfil] WITH CHECK CHECK CONSTRAINT ALL;
GO
ALTER TABLE [seg].[Permisos] WITH CHECK CHECK CONSTRAINT ALL;
GO
ALTER TABLE [seg].[Personas] WITH CHECK CHECK CONSTRAINT ALL;
GO
ALTER TABLE [seg].[Roles] WITH CHECK CHECK CONSTRAINT ALL;
GO
ALTER TABLE [seg].[RolesPermisos] WITH CHECK CHECK CONSTRAINT ALL;
GO
ALTER TABLE [seg].[Sesiones] WITH CHECK CHECK CONSTRAINT ALL;
GO
ALTER TABLE [seg].[SolicitudesCorreccionDatos] WITH CHECK CHECK CONSTRAINT ALL;
GO
ALTER TABLE [seg].[TokensRecuperacion] WITH CHECK CHECK CONSTRAINT ALL;
GO
ALTER TABLE [seg].[Usuarios] WITH CHECK CHECK CONSTRAINT ALL;
GO
ALTER TABLE [seg].[UsuariosRoles] WITH CHECK CHECK CONSTRAINT ALL;
GO
ALTER TABLE [sis].[ColaCorreos] WITH CHECK CHECK CONSTRAINT ALL;
GO
ALTER TABLE [sis].[Notificaciones] WITH CHECK CHECK CONSTRAINT ALL;
GO
ALTER TABLE [sis].[Politicas] WITH CHECK CHECK CONSTRAINT ALL;
GO
ALTER TABLE [sis].[PreferenciasNotificacion] WITH CHECK CHECK CONSTRAINT ALL;
GO
ALTER TABLE [sis].[RegistroRespaldos] WITH CHECK CHECK CONSTRAINT ALL;
GO
ALTER TABLE [sis].[VerificacionesRestauracion] WITH CHECK CHECK CONSTRAINT ALL;
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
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
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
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
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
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
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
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
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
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
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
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
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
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
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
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
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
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
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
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
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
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
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE seg.usp_ObtenerTokenRecuperacion @TokenId UNIQUEIDENTIFIER
	AS
	BEGIN
		SET NOCOUNT ON;
		SELECT UsuarioId, TokenHash, TokenSalt, ExpiraUtc, Intentos, VerificadoUtc, UsadoUtc
		FROM seg.TokensRecuperacion WHERE Id=@TokenId;
	END;
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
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
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE seg.usp_RevocarSesionesUsuario @UsuarioId UNIQUEIDENTIFIER
	AS
	BEGIN
		SET NOCOUNT ON;
		UPDATE seg.Sesiones SET RevocadaUtc = SYSUTCDATETIME()
		WHERE UsuarioId = @UsuarioId AND RevocadaUtc IS NULL AND ExpiraUtc > SYSUTCDATETIME();
	END;
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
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
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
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
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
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
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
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
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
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
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

-- (3) Integridad de matrículas: la unidad didáctica debe corresponder al programa
-- del estudiante. Los cupos se deben validar en C# dentro de una transacción con
-- bloqueo apropiado, para evitar que dos matriculaciones simultáneas excedan el cupo.
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

	CREATE FUNCTION dbo.fn_diagramobjects() 
	RETURNS int
	WITH EXECUTE AS N'dbo'
	AS
	BEGIN
		declare @id_upgraddiagrams		int
		declare @id_sysdiagrams			int
		declare @id_helpdiagrams		int
		declare @id_helpdiagramdefinition	int
		declare @id_creatediagram	int
		declare @id_renamediagram	int
		declare @id_alterdiagram 	int 
		declare @id_dropdiagram		int
		declare @InstalledObjects	int

		select @InstalledObjects = 0

		select 	@id_upgraddiagrams = object_id(N'dbo.sp_upgraddiagrams'),
			@id_sysdiagrams = object_id(N'dbo.sysdiagrams'),
			@id_helpdiagrams = object_id(N'dbo.sp_helpdiagrams'),
			@id_helpdiagramdefinition = object_id(N'dbo.sp_helpdiagramdefinition'),
			@id_creatediagram = object_id(N'dbo.sp_creatediagram'),
			@id_renamediagram = object_id(N'dbo.sp_renamediagram'),
			@id_alterdiagram = object_id(N'dbo.sp_alterdiagram'), 
			@id_dropdiagram = object_id(N'dbo.sp_dropdiagram')

		if @id_upgraddiagrams is not null
			select @InstalledObjects = @InstalledObjects + 1
		if @id_sysdiagrams is not null
			select @InstalledObjects = @InstalledObjects + 2
		if @id_helpdiagrams is not null
			select @InstalledObjects = @InstalledObjects + 4
		if @id_helpdiagramdefinition is not null
			select @InstalledObjects = @InstalledObjects + 8
		if @id_creatediagram is not null
			select @InstalledObjects = @InstalledObjects + 16
		if @id_renamediagram is not null
			select @InstalledObjects = @InstalledObjects + 32
		if @id_alterdiagram  is not null
			select @InstalledObjects = @InstalledObjects + 64
		if @id_dropdiagram is not null
			select @InstalledObjects = @InstalledObjects + 128
		
		return @InstalledObjects 
	END
	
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
ALTER TABLE [aca].[Matriculas] ENABLE TRIGGER [trg_Matriculas_ValidarPrograma]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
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
ALTER TABLE [asi].[Asistencias] ENABLE TRIGGER [trg_Asistencias_Validar]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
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
ALTER TABLE [asi].[SesionesAsistencia] ENABLE TRIGGER [trg_SesionesAsistencia_ValidarCierre]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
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
ALTER TABLE [aud].[Auditoria] ENABLE TRIGGER [trg_Auditoria_Inmutable]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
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
ALTER TABLE [evl].[Evaluaciones] ENABLE TRIGGER [trg_Evaluaciones_Bloqueo]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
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
ALTER TABLE [evl].[HistorialNotas] ENABLE TRIGGER [trg_HistorialNotas_Inmutable]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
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
ALTER TABLE [evl].[IndicadoresLogro] ENABLE TRIGGER [trg_IndicadoresLogro_Bloqueo]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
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
ALTER TABLE [evl].[Notas] ENABLE TRIGGER [trg_Notas_Historial]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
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
ALTER TABLE [evl].[Notas] ENABLE TRIGGER [trg_Notas_Reglas]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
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
ALTER TABLE [evl].[RegistrosAuxiliares] ENABLE TRIGGER [trg_RegistrosAuxiliares_Validar]
GO
GO

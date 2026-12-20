# Esquema de la base de datos SistemaAcademicoJCT

- Servidor: `(localdb)\MSSQLLocalDB`
- Base de datos: `SistemaAcademicoJCT`
- Autenticación: Windows (`Integrated Security=True`)
- Fecha de reconocimiento: 2026-10-29
- Fuente: vistas de catálogo `sys.schemas`, `sys.tables`, `sys.columns`, `sys.types`,
  `sys.key_constraints`, `sys.index_columns`, `sys.foreign_keys`, `sys.views`,
  `sys.procedures`, `sys.parameters` y `sys.sql_modules`.
- Solo lectura: no se modificó ningún objeto ni dato de la base.
- No se exportaron filas de datos ni contraseñas. Solo se documenta la estructura.

## 1. Inventario de objetos

| Esquema | Tablas | Vistas | Procedimientos |
|---|---:|---:|---:|
| aca | 10 | 0 | 0 |
| asi | 3 | 2 | 0 |
| aud | 2 | 0 | 0 |
| doc | 3 | 0 | 1 |
| evl | 7 | 3 | 0 |
| seg | 9 | 0 | 0 |
| sis | 6 | 0 | 0 |
| dbo | 0 | 0 | 2 |
| **Total** | **40** | **5** | **3** |

Otros objetos relevantes:

- Función escalar: `sis.fn_PoliticaDecimal`.
- Disparadores: `aca.trg_Matriculas_ValidarPrograma`, `asi.trg_Asistencias_Validar`,
  `asi.trg_SesionesAsistencia_ValidarCierre`, `aud.trg_Auditoria_Inmutable`,
  `evl.trg_Evaluaciones_Bloqueo`, `evl.trg_HistorialNotas_Inmutable`,
  `evl.trg_IndicadoresLogro_Bloqueo`, `evl.trg_Notas_Historial`, `evl.trg_Notas_Reglas`,
  `evl.trg_RegistrosAuxiliares_Validar`.
- No hay propiedades extendidas (`MS_Description`) registradas.

## 2. Convenciones

- Las claves primarias `uniqueidentifier` usan `newsequentialid()` por defecto.
- El tipo `timestamp` es `rowversion`: no es una fecha; se usa para concurrencia.
- Las fechas de auditoría terminadas en `Utc` son `datetime2` y usan `sysutcdatetime()` por defecto.
- Todas las claves foráneas son `NO_ACTION` al borrar y al actualizar.
- En las longitudes: `varchar`, `char`, `binary` y `varbinary` se expresan en bytes;
  `nvarchar` y `nchar` en caracteres; `decimal`/`numeric` como `precision,escala`.
- La columna `Nulo` indica si el campo admite `NULL`.
- La columna `Identidad` indica si es `IDENTITY`.
- Las restricciones `CHECK` se resumen por tabla; su definición exacta vive en la base.

## 3. Mapa de relaciones principales

```text
seg.Personas 1---1 seg.Usuarios 1---N seg.UsuariosRoles N---1 seg.Roles
seg.Personas 1---1 aca.Docentes 1---N aca.AsignacionesDocentes N---1 aca.Secciones
seg.Personas 1---1 aca.Estudiantes 1---N aca.Matriculas N---1 aca.Secciones

aca.Programas 1---N aca.ModulosFormativos 1---N aca.UnidadesDidacticas 1---N aca.Secciones
aca.Periodos 1---N aca.Secciones

aca.Matriculas 1---N evl.Notas N---1 evl.Evaluaciones N---1 evl.IndicadoresLogro
evl.IndicadoresLogro N---1 evl.RegistrosAuxiliares N---1 aca.Secciones
aca.Matriculas 1---N asi.Asistencias N---1 asi.SesionesAsistencia N---1 aca.Secciones
aca.Matriculas 1---1 evl.ResultadosUnidad
```

Ruta docente -> estudiantes y unidades:

```text
seg.Usuarios (PersonaId) -> aca.Docentes (PersonaId)
aca.Docentes (Id) -> aca.AsignacionesDocentes (DocenteId)
aca.AsignacionesDocentes (SeccionId) -> aca.Secciones
aca.Secciones (Id) -> aca.Matriculas (SeccionId) -> aca.Estudiantes -> seg.Personas
aca.Secciones (UnidadDidacticaId) -> aca.UnidadesDidacticas -> aca.ModulosFormativos -> aca.Programas
```

## 4. Tablas

### 4.1 Esquema `aca` - Académico

Organización académica: programas, módulos, unidades didácticas, periodos, secciones,
docentes, estudiantes, matrículas y movimientos de matrícula.

#### aca.Programas

| Columna | Tipo | Longitud | Nulo | Identidad | Default |
|---|---|---|---|---|---|
| Id | uniqueidentifier | - | No | - | `(newsequentialid())` |
| Codigo | varchar | 20 | No | - | - |
| Nombre | nvarchar | 150 | No | - | - |
| EstaActivo | bit | - | No | - | `((1))` |

- **PK:** `PK_Programas` (`Id`).
- **FK:** sin claves foráneas.
- **Únicas:** `UQ_Programas_Codigo` (`Codigo`).
- **CHECK:** sin restricciones CHECK.

#### aca.ModulosFormativos

| Columna | Tipo | Longitud | Nulo | Identidad | Default |
|---|---|---|---|---|---|
| Id | uniqueidentifier | - | No | - | `(newsequentialid())` |
| ProgramaId | uniqueidentifier | - | No | - | - |
| Codigo | varchar | 20 | No | - | - |
| Nombre | nvarchar | 150 | No | - | - |
| Orden | tinyint | - | No | - | `((1))` |
| EstaActivo | bit | - | No | - | `((1))` |

- **PK:** `PK_ModulosFormativos` (`Id`).
- **FK:** `FK_Modulos_Programas` (`ProgramaId` -> `aca.Programas.Id`).
- **Únicas:** `UQ_Modulos_Codigo` (`ProgramaId`, `Codigo`).
- **CHECK:** sin restricciones CHECK.

#### aca.UnidadesDidacticas

| Columna | Tipo | Longitud | Nulo | Identidad | Default |
|---|---|---|---|---|---|
| Id | uniqueidentifier | - | No | - | `(newsequentialid())` |
| ModuloFormativoId | uniqueidentifier | - | No | - | - |
| Codigo | varchar | 20 | No | - | - |
| Nombre | nvarchar | 150 | No | - | - |
| Ciclo | tinyint | - | Sí | - | - |
| Creditos | tinyint | - | No | - | - |
| HorasTotales | smallint | - | No | - | - |
| EstaActiva | bit | - | No | - | `((1))` |

- **PK:** `PK_UnidadesDidacticas` (`Id`).
- **FK:** `FK_UD_Modulos` (`ModuloFormativoId` -> `aca.ModulosFormativos.Id`).
- **Únicas:** `UQ_UD_Codigo` (`ModuloFormativoId`, `Codigo`).
- **CHECK:** `CK_UD_Creditos` (`Creditos > 0`); `CK_UD_Horas` (`HorasTotales > 0`).

#### aca.Periodos

| Columna | Tipo | Longitud | Nulo | Identidad | Default |
|---|---|---|---|---|---|
| Id | uniqueidentifier | - | No | - | `(newsequentialid())` |
| Nombre | nvarchar | 30 | No | - | - |
| Estado | varchar | 15 | No | - | `('Planificado')` |
| FechaInicio | date | - | No | - | - |
| FechaFin | date | - | No | - | - |
| RowVersion | timestamp | - | No | - | - |

- **PK:** `PK_Periodos` (`Id`).
- **FK:** sin claves foráneas.
- **Únicas:** `UQ_Periodos_Nombre` (`Nombre`).
- **CHECK:** `CK_Periodos_Estado` (`Planificado`, `Abierto`, `EnEvaluacion`, `Cerrado`);
  `CK_Periodos_Fechas` (`FechaFin > FechaInicio`).

#### aca.Secciones

| Columna | Tipo | Longitud | Nulo | Identidad | Default |
|---|---|---|---|---|---|
| Id | uniqueidentifier | - | No | - | `(newsequentialid())` |
| UnidadDidacticaId | uniqueidentifier | - | No | - | - |
| PeriodoId | uniqueidentifier | - | No | - | - |
| Codigo | varchar | 10 | No | - | `('A')` |
| CupoMaximo | smallint | - | No | - | - |
| EstaActiva | bit | - | No | - | `((1))` |
| RowVersion | timestamp | - | No | - | - |

- **PK:** `PK_Secciones` (`Id`).
- **FK:** `FK_Secciones_UD` (`UnidadDidacticaId` -> `aca.UnidadesDidacticas.Id`);
  `FK_Secciones_Periodos` (`PeriodoId` -> `aca.Periodos.Id`).
- **Únicas:** `UQ_Secciones` (`UnidadDidacticaId`, `PeriodoId`, `Codigo`).
- **Índices no únicos:** `IX_Secciones_Periodo` (`PeriodoId`).
- **CHECK:** `CK_Secciones_Cupo` (`CupoMaximo > 0`).

#### aca.Docentes

| Columna | Tipo | Longitud | Nulo | Identidad | Default |
|---|---|---|---|---|---|
| Id | uniqueidentifier | - | No | - | `(newsequentialid())` |
| PersonaId | uniqueidentifier | - | No | - | - |
| Especialidad | nvarchar | 100 | Sí | - | - |
| EstaActivo | bit | - | No | - | `((1))` |
| RowVersion | timestamp | - | No | - | - |

- **PK:** `PK_Docentes` (`Id`).
- **FK:** `FK_Docentes_Personas` (`PersonaId` -> `seg.Personas.Id`).
- **Únicas:** `UQ_Docentes_Persona` (`PersonaId`). Una persona solo puede ser un docente.
- **CHECK:** sin restricciones CHECK.

#### aca.Estudiantes

| Columna | Tipo | Longitud | Nulo | Identidad | Default |
|---|---|---|---|---|---|
| Id | uniqueidentifier | - | No | - | `(newsequentialid())` |
| PersonaId | uniqueidentifier | - | No | - | - |
| ProgramaId | uniqueidentifier | - | No | - | - |
| CodigoEstudiante | varchar | 20 | No | - | - |
| FechaIngreso | date | - | No | - | - |
| Estado | varchar | 10 | No | - | `('Activo')` |
| RowVersion | timestamp | - | No | - | - |

- **PK:** `PK_Estudiantes` (`Id`).
- **FK:** `FK_Estudiantes_Personas` (`PersonaId` -> `seg.Personas.Id`);
  `FK_Estudiantes_Programas` (`ProgramaId` -> `aca.Programas.Id`).
- **Únicas:** `UQ_Estudiantes_Codigo` (`CodigoEstudiante`); `UQ_Estudiantes_Persona` (`PersonaId`).
- **CHECK:** `CK_Estudiantes_Estado` (`Activo`, `Retirado`, `Egresado`).

#### aca.Matriculas

| Columna | Tipo | Longitud | Nulo | Identidad | Default |
|---|---|---|---|---|---|
| Id | uniqueidentifier | - | No | - | `(newsequentialid())` |
| EstudianteId | uniqueidentifier | - | No | - | - |
| SeccionId | uniqueidentifier | - | No | - | - |
| Estado | varchar | 15 | No | - | `('Activa')` |
| FechaMatriculaUtc | datetime2 | - | No | - | `(sysutcdatetime())` |
| RowVersion | timestamp | - | No | - | - |

- **PK:** `PK_Matriculas` (`Id`).
- **FK:** `FK_Matriculas_Estudiantes` (`EstudianteId` -> `aca.Estudiantes.Id`);
  `FK_Matriculas_Secciones` (`SeccionId` -> `aca.Secciones.Id`).
- **Únicas:** `UQ_Matricula` (`EstudianteId`, `SeccionId`). Una matrícula por estudiante y sección.
- **Índices no únicos:** `IX_Matriculas_Seccion` (`SeccionId`).
- **CHECK:** `CK_Matriculas_Estado` (`Activa`, `Retirada`, `Reincorporada`).

#### aca.AsignacionesDocentes

| Columna | Tipo | Longitud | Nulo | Identidad | Default |
|---|---|---|---|---|---|
| Id | uniqueidentifier | - | No | - | `(newsequentialid())` |
| SeccionId | uniqueidentifier | - | No | - | - |
| DocenteId | uniqueidentifier | - | No | - | - |
| FechaInicio | date | - | No | - | - |
| FechaFin | date | - | Sí | - | - |
| Motivo | nvarchar | 200 | Sí | - | - |
| AsignadaPorUsuarioId | uniqueidentifier | - | No | - | - |
| FechaCreacionUtc | datetime2 | - | No | - | `(sysutcdatetime())` |

- **PK:** `PK_AsignacionesDocentes` (`Id`).
- **FK:** `FK_Asig_Secciones` (`SeccionId` -> `aca.Secciones.Id`);
  `FK_Asig_Docentes` (`DocenteId` -> `aca.Docentes.Id`);
  `FK_Asig_AsignadaPor` (`AsignadaPorUsuarioId` -> `seg.Usuarios.Id`).
- **Únicas:** `UX_Asig_Vigente` (`SeccionId`) WHERE `FechaFin IS NULL`. Solo puede haber
  una asignación activa por sección. Un docente puede tener varias secciones.
- **Índices no únicos:** `IX_Asig_Docente` (`DocenteId`) WHERE `FechaFin IS NULL`;
  `IX_Asig_AsignadaPorUsuario` (`AsignadaPorUsuarioId`).
- **CHECK:** `CK_Asig_Fechas` (`FechaFin IS NULL OR FechaFin >= FechaInicio`).

#### aca.MovimientosMatricula

| Columna | Tipo | Longitud | Nulo | Identidad | Default |
|---|---|---|---|---|---|
| Id | uniqueidentifier | - | No | - | `(newsequentialid())` |
| MatriculaId | uniqueidentifier | - | No | - | - |
| Tipo | varchar | 15 | No | - | - |
| Motivo | nvarchar | 300 | No | - | - |
| FechaEfectiva | date | - | No | - | - |
| RegistradoPorUsuarioId | uniqueidentifier | - | No | - | - |
| FechaCreacionUtc | datetime2 | - | No | - | `(sysutcdatetime())` |

- **PK:** `PK_MovimientosMatricula` (`Id`).
- **FK:** `FK_MovMat_Matriculas` (`MatriculaId` -> `aca.Matriculas.Id`);
  `FK_MovMat_Usuarios` (`RegistradoPorUsuarioId` -> `seg.Usuarios.Id`).
- **Únicas:** sin restricciones únicas adicionales.
- **CHECK:** `CK_MovMat_Tipo` (`Retiro`, `Reincorporacion`).

### 4.2 Esquema `asi` - Asistencia

Sesiones de asistencia, registro por matrícula y justificaciones de inasistencia.

#### asi.SesionesAsistencia

| Columna | Tipo | Longitud | Nulo | Identidad | Default |
|---|---|---|---|---|---|
| Id | uniqueidentifier | - | No | - | `(newsequentialid())` |
| SeccionId | uniqueidentifier | - | No | - | - |
| Fecha | date | - | No | - | - |
| HorasAcademicas | tinyint | - | No | - | - |
| Tema | nvarchar | 200 | Sí | - | - |
| EstadoRegistro | varchar | 12 | No | - | `('Pendiente')` |
| Anulada | bit | - | No | - | `((0))` |
| MotivoAnulacion | nvarchar | 200 | Sí | - | - |
| RowVersion | timestamp | - | No | - | - |

- **PK:** `PK_SesionesAsistencia` (`Id`).
- **FK:** `FK_Sesiones_Secciones` (`SeccionId` -> `aca.Secciones.Id`).
- **Únicas:** sin restricciones únicas adicionales.
- **Índices no únicos:** `IX_SesionesAsist_Seccion` (`SeccionId`, `EstadoRegistro`, `Fecha`).
- **CHECK:** `CK_SesionesAsist_Estado` (`Pendiente`, `EnRegistro`, `Cerrada`);
  `CK_SesionesAsist_Horas` (`HorasAcademicas > 0`);
  `CK_SesionesAsist_Anulacion` (`Anulada = 0 OR MotivoAnulacion IS NOT NULL`).

#### asi.Asistencias

| Columna | Tipo | Longitud | Nulo | Identidad | Default |
|---|---|---|---|---|---|
| Id | uniqueidentifier | - | No | - | `(newsequentialid())` |
| SesionId | uniqueidentifier | - | No | - | - |
| MatriculaId | uniqueidentifier | - | No | - | - |
| Estado | varchar | 10 | No | - | - |
| RegistradaPorUsuarioId | uniqueidentifier | - | Sí | - | - |
| FechaRegistroUtc | datetime2 | - | No | - | `(sysutcdatetime())` |
| RowVersion | timestamp | - | No | - | - |

- **PK:** `PK_Asistencias` (`Id`).
- **FK:** `FK_Asistencias_Sesiones` (`SesionId` -> `asi.SesionesAsistencia.Id`);
  `FK_Asistencias_Matriculas` (`MatriculaId` -> `aca.Matriculas.Id`);
  `FK_Asistencias_RegistradaPor` (`RegistradaPorUsuarioId` -> `seg.Usuarios.Id`).
- **Únicas:** `UQ_Asistencia` (`SesionId`, `MatriculaId`).
- **Índices no únicos:** `IX_Asistencias_Matricula` (`MatriculaId`).
- **CHECK:** `CK_Asistencias_Estado` (`Presente`, `Tardanza`, `Falta`, `Justificada`).

#### asi.JustificacionesInasistencia

| Columna | Tipo | Longitud | Nulo | Identidad | Default |
|---|---|---|---|---|---|
| Id | uniqueidentifier | - | No | - | `(newsequentialid())` |
| AsistenciaId | uniqueidentifier | - | No | - | - |
| SolicitadaPorUsuarioId | uniqueidentifier | - | No | - | - |
| Motivo | nvarchar | 500 | No | - | - |
| AdjuntoId | uniqueidentifier | - | No | - | - |
| Estado | varchar | 10 | No | - | `('Pendiente')` |
| FechaSolicitudUtc | datetime2 | - | No | - | `(sysutcdatetime())` |
| ResueltaPorUsuarioId | uniqueidentifier | - | Sí | - | - |
| FechaResolucionUtc | datetime2 | - | Sí | - | - |
| MotivoResolucion | nvarchar | 500 | Sí | - | - |
| RowVersion | timestamp | - | No | - | - |

- **PK:** `PK_Justificaciones` (`Id`).
- **FK:** `FK_Justif_Asistencias` (`AsistenciaId` -> `asi.Asistencias.Id`);
  `FK_Justif_Solicitante` (`SolicitadaPorUsuarioId` -> `seg.Usuarios.Id`);
  `FK_Justif_Adjuntos` (`AdjuntoId` -> `doc.Adjuntos.Id`);
  `FK_Justif_Resolutor` (`ResueltaPorUsuarioId` -> `seg.Usuarios.Id`).
- **Únicas:** `UX_Justif_Vigente` (`AsistenciaId`) WHERE `Estado IN ('Pendiente', 'Aprobada')`.
- **CHECK:** `CK_Justif_Estado` (`Pendiente`, `Aprobada`, `Rechazada`);
  `CK_Justif_Resolucion` (si no esta `Pendiente`, exige `FechaResolucionUtc` y `ResueltaPorUsuarioId`).

### 4.3 Esquema `aud` - Auditoría

Registro de cambios y de eventos de acceso.

#### aud.Auditoria

| Columna | Tipo | Longitud | Nulo | Identidad | Default |
|---|---|---|---|---|---|
| Id | bigint | - | No | Sí | - |
| UsuarioId | uniqueidentifier | - | Sí | - | - |
| Operacion | varchar | 12 | No | - | - |
| Entidad | varchar | 100 | No | - | - |
| EntidadId | varchar | 100 | No | - | - |
| ValoresAnteriores | nvarchar | max | Sí | - | - |
| ValoresNuevos | nvarchar | max | Sí | - | - |
| DireccionIp | varchar | 45 | Sí | - | - |
| Observacion | nvarchar | 300 | Sí | - | - |
| FechaUtc | datetime2 | - | No | - | `(sysutcdatetime())` |

- **PK:** `PK_Auditoria` (`Id`).
- **FK:** sin claves foráneas; `UsuarioId` no tiene FK declarada.
- **Únicas:** sin restricciones únicas adicionales.
- **Índices no únicos:** `IX_Auditoria_Entidad` (`Entidad`, `EntidadId`, `FechaUtc`);
  `IX_Auditoria_Usuario` (`UsuarioId`, `FechaUtc`).
- **CHECK:** `CK_Auditoria_Operacion` (`INSERT`, `UPDATE`, `DELETE`, `SOFTDELETE`, `EVENTO`);
  `CK_Auditoria_JsonAnt` y `CK_Auditoria_JsonNue` (si hay valor, debe ser JSON válido).

#### aud.EventosAcceso

| Columna | Tipo | Longitud | Nulo | Identidad | Default |
|---|---|---|---|---|---|
| Id | bigint | - | No | Sí | - |
| UsuarioId | uniqueidentifier | - | Sí | - | - |
| CodigoIntentado | varchar | 20 | Sí | - | - |
| Resultado | varchar | 15 | No | - | - |
| DireccionIp | varchar | 45 | Sí | - | - |
| NombreEquipo | nvarchar | 100 | Sí | - | - |
| FechaUtc | datetime2 | - | No | - | `(sysutcdatetime())` |

- **PK:** `PK_EventosAcceso` (`Id`).
- **FK:** sin claves foráneas; `UsuarioId` no tiene FK declarada.
- **Únicas:** sin restricciones únicas adicionales.
- **Índices no únicos:** `IX_EventosAcceso_Usuario` (`UsuarioId`, `FechaUtc`).
- **CHECK:** `CK_EventosAcceso_Resultado` (`Exito`, `Fallo`, `Bloqueado`, `CierreSesion`, `CambioPassword`).

### 4.4 Esquema `doc` - Documentos

Adjuntos, correlativos y emisiones de actas y certificados.

#### doc.Adjuntos

| Columna | Tipo | Longitud | Nulo | Identidad | Default |
|---|---|---|---|---|---|
| Id | uniqueidentifier | - | No | - | `(newsequentialid())` |
| NombreOriginal | nvarchar | 255 | No | - | - |
| RutaArchivo | nvarchar | 400 | No | - | - |
| TipoContenido | varchar | 100 | No | - | - |
| TamanoBytes | int | - | No | - | - |
| HashSha256 | binary | 32 | No | - | - |
| SubidoPorUsuarioId | uniqueidentifier | - | No | - | - |
| FechaSubidaUtc | datetime2 | - | No | - | `(sysutcdatetime())` |

- **PK:** `PK_Adjuntos` (`Id`).
- **FK:** `FK_Adjuntos_Usuarios` (`SubidoPorUsuarioId` -> `seg.Usuarios.Id`).
- **Únicas:** sin restricciones únicas adicionales.
- **CHECK:** `CK_Adjuntos_Tamano` (`TamanoBytes > 0`).

#### doc.Correlativos

| Columna | Tipo | Longitud | Nulo | Identidad | Default |
|---|---|---|---|---|---|
| Tipo | varchar | 12 | No | - | - |
| Anio | smallint | - | No | - | - |
| UltimoNumero | int | - | No | - | `((0))` |

- **PK:** `PK_Correlativos` (`Tipo`, `Anio`).
- **FK:** sin claves foráneas.
- **Únicas:** la PK compuesta es la única restricción.
- **CHECK:** `CK_Correlativos_Tipo` (`Acta`, `Certificado`);
  `CK_Correlativos_Numero` (`UltimoNumero >= 0`).

#### doc.EmisionesDocumento

| Columna | Tipo | Longitud | Nulo | Identidad | Default |
|---|---|---|---|---|---|
| Id | uniqueidentifier | - | No | - | `(newsequentialid())` |
| Tipo | varchar | 12 | No | - | - |
| TipoActa | varchar | 20 | Sí | - | - |
| Anio | smallint | - | No | - | - |
| Numero | int | - | No | - | - |
| SeccionId | uniqueidentifier | - | Sí | - | - |
| EstudianteId | uniqueidentifier | - | Sí | - | - |
| RutaArchivo | nvarchar | 400 | No | - | - |
| HashSha256 | binary | 32 | No | - | - |
| EmitidaPorUsuarioId | uniqueidentifier | - | No | - | - |
| FechaEmisionUtc | datetime2 | - | No | - | `(sysutcdatetime())` |
| Estado | varchar | 12 | No | - | `('Vigente')` |
| ReemplazaAEmisionId | uniqueidentifier | - | Sí | - | - |
| MotivoAnulacion | nvarchar | 300 | Sí | - | - |

- **PK:** `PK_EmisionesDocumento` (`Id`).
- **FK:** `FK_Emisiones_Secciones` (`SeccionId` -> `aca.Secciones.Id`);
  `FK_Emisiones_Estudiantes` (`EstudianteId` -> `aca.Estudiantes.Id`);
  `FK_Emisiones_Usuarios` (`EmitidaPorUsuarioId` -> `seg.Usuarios.Id`);
  `FK_Emisiones_Reemplaza` (`ReemplazaAEmisionId` -> `doc.EmisionesDocumento.Id`).
- **Únicas:** `UQ_Emisiones_Numero` (`Tipo`, `Anio`, `Numero`).
- **Índices no únicos:** `IX_Emisiones_Seccion` (`SeccionId`) WHERE `SeccionId IS NOT NULL`;
  `IX_Emisiones_Estudiante` (`EstudianteId`) WHERE `EstudianteId IS NOT NULL`.
- **CHECK:** `CK_Emisiones_Tipo` (`Acta`, `Certificado`);
  `CK_Emisiones_Destino` (Acta exige `SeccionId` y no `EstudianteId`; Certificado exige
  `EstudianteId` y no `SeccionId`); `CK_Emisiones_Estado` (`Vigente`, `Reemplazada`, `Anulada`);
  `CK_Emisiones_Numero` (`Anio >= 2000` y `Numero > 0`).

### 4.5 Esquema `evl` - Evaluación

Registros auxiliares, indicadores, evaluaciones, notas, historial, resultados y solicitudes
de rectificación.

#### evl.RegistrosAuxiliares

| Columna | Tipo | Longitud | Nulo | Identidad | Default |
|---|---|---|---|---|---|
| Id | uniqueidentifier | - | No | - | `(newsequentialid())` |
| SeccionId | uniqueidentifier | - | No | - | - |
| Estado | varchar | 12 | No | - | `('Borrador')` |
| ConfiguradoUtc | datetime2 | - | Sí | - | - |
| CierreSolicitadoPorUsuarioId | uniqueidentifier | - | Sí | - | - |
| CierreSolicitadoUtc | datetime2 | - | Sí | - | - |
| CerradoPorUsuarioId | uniqueidentifier | - | Sí | - | - |
| CerradoUtc | datetime2 | - | Sí | - | - |
| HashCierre | binary | 32 | Sí | - | - |
| PoliticasCierreJson | nvarchar | max | Sí | - | - |
| ReabiertoPorUsuarioId | uniqueidentifier | - | Sí | - | - |
| ReabiertoUtc | datetime2 | - | Sí | - | - |
| MotivoReapertura | nvarchar | 500 | Sí | - | - |
| RowVersion | timestamp | - | No | - | - |

- **PK:** `PK_RegistrosAuxiliares` (`Id`).
- **FK:** `FK_RegAux_Secciones` (`SeccionId` -> `aca.Secciones.Id`);
  `FK_RegAux_SolicitaCierre` (`CierreSolicitadoPorUsuarioId` -> `seg.Usuarios.Id`);
  `FK_RegAux_CerradoPor` (`CerradoPorUsuarioId` -> `seg.Usuarios.Id`);
  `FK_RegAux_ReabiertoPor` (`ReabiertoPorUsuarioId` -> `seg.Usuarios.Id`).
- **Únicas:** `UQ_RegAux_Seccion` (`SeccionId`). Un registro auxiliar por sección.
- **CHECK:** `CK_RegAux_Estado` (`Borrador`, `Configurado`, `EnRegistro`, `Cerrado`, `Reabierto`);
  `CK_RegAux_Cierre` (si esta `Cerrado`, exige usuario, fecha y hash de cierre);
  `CK_RegAux_PoliticasJson` (si hay valor, debe ser JSON válido).

#### evl.IndicadoresLogro

| Columna | Tipo | Longitud | Nulo | Identidad | Default |
|---|---|---|---|---|---|
| Id | uniqueidentifier | - | No | - | `(newsequentialid())` |
| RegistroAuxiliarId | uniqueidentifier | - | No | - | - |
| Orden | tinyint | - | No | - | - |
| Nombre | nvarchar | 100 | No | - | - |
| Descripcion | nvarchar | 500 | Sí | - | - |
| Ponderacion | decimal | 5,2 | No | - | - |
| RowVersion | timestamp | - | No | - | - |

- **PK:** `PK_IndicadoresLogro` (`Id`).
- **FK:** `FK_IL_RegAux` (`RegistroAuxiliarId` -> `evl.RegistrosAuxiliares.Id`).
- **Únicas:** `UQ_IL_Orden` (`RegistroAuxiliarId`, `Orden`).
- **CHECK:** `CK_IL_Ponderacion` (`Ponderacion > 0` y `<= 100`).

#### evl.Evaluaciones

| Columna | Tipo | Longitud | Nulo | Identidad | Default |
|---|---|---|---|---|---|
| Id | uniqueidentifier | - | No | - | `(newsequentialid())` |
| IndicadorLogroId | uniqueidentifier | - | No | - | - |
| Orden | tinyint | - | No | - | - |
| Nombre | nvarchar | 100 | No | - | - |
| PesoInterno | decimal | 5,2 | No | - | - |
| EsObligatoria | bit | - | No | - | `((1))` |
| FechaPrevista | date | - | Sí | - | - |
| RowVersion | timestamp | - | No | - | - |

- **PK:** `PK_Evaluaciones` (`Id`).
- **FK:** `FK_Eval_IL` (`IndicadorLogroId` -> `evl.IndicadoresLogro.Id`).
- **Únicas:** `UQ_Eval_Orden` (`IndicadorLogroId`, `Orden`).
- **CHECK:** `CK_Eval_Peso` (`PesoInterno > 0` y `<= 100`).

#### evl.Notas

| Columna | Tipo | Longitud | Nulo | Identidad | Default |
|---|---|---|---|---|---|
| Id | uniqueidentifier | - | No | - | `(newsequentialid())` |
| MatriculaId | uniqueidentifier | - | No | - | - |
| EvaluacionId | uniqueidentifier | - | No | - | - |
| Valor | decimal | 4,2 | Sí | - | - |
| RegistradaPorUsuarioId | uniqueidentifier | - | Sí | - | - |
| FechaRegistroUtc | datetime2 | - | No | - | `(sysutcdatetime())` |
| FechaModificacionUtc | datetime2 | - | Sí | - | - |
| EstaPublicada | bit | - | No | - | `((0))` |
| PublicadaUtc | datetime2 | - | Sí | - | - |
| RowVersion | timestamp | - | No | - | - |

- **PK:** `PK_Notas` (`Id`).
- **FK:** `FK_Notas_Matriculas` (`MatriculaId` -> `aca.Matriculas.Id`);
  `FK_Notas_Evaluaciones` (`EvaluacionId` -> `evl.Evaluaciones.Id`);
  `FK_Notas_RegistradaPor` (`RegistradaPorUsuarioId` -> `seg.Usuarios.Id`).
- **Únicas:** `UQ_Notas` (`MatriculaId`, `EvaluacionId`). Una nota por matrícula y evaluación.
- **Índices no únicos:** `IX_Notas_Evaluacion` (`EvaluacionId`);
  `IX_Notas_RegistradaPorUsuario` (`RegistradaPorUsuarioId`).
- **CHECK:** `CK_Notas_Rango` (`Valor` entre 0 y 20, o `NULL`);
  `CK_Notas_Publicacion` (si `EstaPublicada = 1`, exige `Valor` y `PublicadaUtc`).

#### evl.HistorialNotas

| Columna | Tipo | Longitud | Nulo | Identidad | Default |
|---|---|---|---|---|---|
| Id | bigint | - | No | Sí | - |
| NotaId | uniqueidentifier | - | No | - | - |
| Tipo | varchar | 13 | No | - | - |
| ValorAnterior | decimal | 4,2 | Sí | - | - |
| ValorNuevo | decimal | 4,2 | Sí | - | - |
| Motivo | nvarchar | 1000 | Sí | - | - |
| SolicitudRectificacionId | uniqueidentifier | - | Sí | - | - |
| UsuarioId | uniqueidentifier | - | No | - | - |
| FechaUtc | datetime2 | - | No | - | `(sysutcdatetime())` |

- **PK:** `PK_HistorialNotas` (`Id`).
- **FK:** `FK_HistNotas_Notas` (`NotaId` -> `evl.Notas.Id`);
  `FK_HistNotas_Solicitud` (`SolicitudRectificacionId` -> `evl.SolicitudesRectificacion.Id`);
  `FK_HistNotas_Usuarios` (`UsuarioId` -> `seg.Usuarios.Id`).
- **Únicas:** sin restricciones únicas adicionales.
- **Índices no únicos:** `IX_HistNotas_Nota` (`NotaId`, `FechaUtc`);
  `IX_HistorialNotas_Usuario` (`UsuarioId`, `FechaUtc`).
- **CHECK:** `CK_HistNotas_Tipo` (`Registro`, `Modificacion`, `Subsanacion`);
  `CK_HistNotas_Motivo` (si es `Subsanacion`, exige `Motivo`).

#### evl.ResultadosUnidad

| Columna | Tipo | Longitud | Nulo | Identidad | Default |
|---|---|---|---|---|---|
| Id | uniqueidentifier | - | No | - | `(newsequentialid())` |
| MatriculaId | uniqueidentifier | - | No | - | - |
| PromedioPonderado | decimal | 9,6 | Sí | - | - |
| NotaFinal | decimal | 4,2 | Sí | - | - |
| PorcentajeInasistencia | decimal | 7,4 | Sí | - | - |
| EstadoDpi | varchar | 12 | No | - | `('Ninguno')` |
| Situacion | varchar | 12 | No | - | `('Pendiente')` |
| CalculadoUtc | datetime2 | - | No | - | `(sysutcdatetime())` |
| RowVersion | timestamp | - | No | - | - |

- **PK:** `PK_ResultadosUnidad` (`Id`).
- **FK:** `FK_Resultados_Matriculas` (`MatriculaId` -> `aca.Matriculas.Id`).
- **Únicas:** `UQ_Resultados_Matricula` (`MatriculaId`).
- **CHECK:** `CK_Resultados_Dpi` (`Ninguno`, `Provisional`, `Confirmado`);
  `CK_Resultados_NotaFinal` (`NotaFinal` entre 0 y 20, o `NULL`);
  `CK_Resultados_Situacion` (`Pendiente`, `Aprobado`, `Desaprobado`, `DPI`).

#### evl.SolicitudesRectificacion

| Columna | Tipo | Longitud | Nulo | Identidad | Default |
|---|---|---|---|---|---|
| Id | uniqueidentifier | - | No | - | `(newsequentialid())` |
| NotaId | uniqueidentifier | - | No | - | - |
| SolicitadaPorUsuarioId | uniqueidentifier | - | No | - | - |
| ValorPropuesto | decimal | 4,2 | No | - | - |
| Motivo | nvarchar | 1000 | No | - | - |
| AdjuntoId | uniqueidentifier | - | Sí | - | - |
| Estado | varchar | 12 | No | - | `('Pendiente')` |
| FechaSolicitudUtc | datetime2 | - | No | - | `(sysutcdatetime())` |
| RevisadaPorUsuarioId | uniqueidentifier | - | Sí | - | - |
| SegundoRevisorUsuarioId | uniqueidentifier | - | Sí | - | - |
| FechaResolucionUtc | datetime2 | - | Sí | - | - |
| MotivoResolucion | nvarchar | 1000 | Sí | - | - |
| RowVersion | timestamp | - | No | - | - |

- **PK:** `PK_SolicitudesRectificacion` (`Id`).
- **FK:** `FK_SolRect_Notas` (`NotaId` -> `evl.Notas.Id`);
  `FK_SolRect_Solicitante` (`SolicitadaPorUsuarioId` -> `seg.Usuarios.Id`);
  `FK_SolRect_Adjuntos` (`AdjuntoId` -> `doc.Adjuntos.Id`);
  `FK_SolRect_Revisor` (`RevisadaPorUsuarioId` -> `seg.Usuarios.Id`);
  `FK_SolRect_Revisor2` (`SegundoRevisorUsuarioId` -> `seg.Usuarios.Id`).
- **Únicas:** `UX_SolRect_Abierta` (`NotaId`) WHERE `Estado IN ('Pendiente', 'EnRevision')`.
- **CHECK:** `CK_SolRect_Estado` (`Pendiente`, `EnRevision`, `Aprobada`, `Rechazada`);
  `CK_SolRect_Valor` (`ValorPropuesto` entre 0 y 20);
  `CK_SolRect_Motivo` (motivo con al menos 20 caracteres);
  `CK_SolRect_Resolucion` (si esta aprobada o rechazada, exige fecha y revisor).

### 4.6 Esquema `seg` - Seguridad

Personas, usuarios, roles, permisos, sesiones, fotos de perfil y solicitudes de corrección.

#### seg.Personas

| Columna | Tipo | Longitud | Nulo | Identidad | Default |
|---|---|---|---|---|---|
| Id | uniqueidentifier | - | No | - | `(newsequentialid())` |
| TipoDocumento | varchar | 3 | No | - | `('DNI')` |
| NumeroDocumento | varchar | 12 | No | - | - |
| Nombres | nvarchar | 100 | No | - | - |
| Apellidos | nvarchar | 100 | No | - | - |
| FechaNacimiento | date | - | Sí | - | - |
| Telefono | varchar | 20 | Sí | - | - |
| CorreoPersonal | nvarchar | 150 | Sí | - | - |
| EstaActivo | bit | - | No | - | `((1))` |
| FechaCreacionUtc | datetime2 | - | No | - | `(sysutcdatetime())` |
| FechaModificacionUtc | datetime2 | - | Sí | - | - |
| RowVersion | timestamp | - | No | - | - |

- **PK:** `PK_Personas` (`Id`).
- **FK:** sin claves foráneas.
- **Únicas:** `UQ_Personas_Documento` (`TipoDocumento`, `NumeroDocumento`).
- **CHECK:** `CK_Personas_TipoDocumento` (`DNI`, `CE`, `PAS`);
  `CK_Personas_FormatoDni` (si es `DNI`, exige 8 dígitos numéricos).

#### seg.Usuarios

| Columna | Tipo | Longitud | Nulo | Identidad | Default |
|---|---|---|---|---|---|
| Id | uniqueidentifier | - | No | - | `(newsequentialid())` |
| PersonaId | uniqueidentifier | - | No | - | - |
| CodigoInstitucional | varchar | 20 | No | - | - |
| CorreoInstitucional | nvarchar | 150 | Sí | - | - |
| PasswordHash | varbinary | 64 | No | - | - |
| PasswordSalt | varbinary | 64 | No | - | - |
| PasswordAlgoritmo | varchar | 30 | No | - | `('PBKDF2-HMAC-SHA256')` |
| PasswordIteraciones | int | - | No | - | `((600000))` |
| RequiereCambioPassword | bit | - | No | - | `((1))` |
| PasswordCambiadaUtc | datetime2 | - | Sí | - | - |
| IntentosFallidos | tinyint | - | No | - | `((0))` |
| BloqueadoHastaUtc | datetime2 | - | Sí | - | - |
| UltimoAccesoUtc | datetime2 | - | Sí | - | - |
| EstaActivo | bit | - | No | - | `((1))` |
| FechaCreacionUtc | datetime2 | - | No | - | `(sysutcdatetime())` |
| FechaModificacionUtc | datetime2 | - | Sí | - | - |
| RowVersion | timestamp | - | No | - | - |

- **PK:** `PK_Usuarios` (`Id`).
- **FK:** `FK_Usuarios_Personas` (`PersonaId` -> `seg.Personas.Id`).
- **Únicas:** `UQ_Usuarios_Codigo` (`CodigoInstitucional`); `UQ_Usuarios_Persona` (`PersonaId`);
  `UX_Usuarios_Correo` (`CorreoInstitucional`) WHERE `CorreoInstitucional IS NOT NULL`.
- **CHECK:** `CK_Usuarios_Iteraciones` (`PasswordIteraciones >= 100000`).
- **Nota:** no se documentan valores de hash, salt ni contraseñas; solo la estructura.

#### seg.Roles

| Columna | Tipo | Longitud | Nulo | Identidad | Default |
|---|---|---|---|---|---|
| Id | uniqueidentifier | - | No | - | `(newsequentialid())` |
| Nombre | nvarchar | 50 | No | - | - |
| Descripcion | nvarchar | 200 | Sí | - | - |
| EsDelSistema | bit | - | No | - | `((0))` |

- **PK:** `PK_Roles` (`Id`).
- **FK:** sin claves foráneas.
- **Únicas:** `UQ_Roles_Nombre` (`Nombre`).
- **CHECK:** sin restricciones CHECK.

#### seg.Permisos

| Columna | Tipo | Longitud | Nulo | Identidad | Default |
|---|---|---|---|---|---|
| Id | uniqueidentifier | - | No | - | `(newsequentialid())` |
| Clave | varchar | 60 | No | - | - |
| Modulo | varchar | 30 | No | - | - |
| Descripcion | nvarchar | 200 | No | - | - |

- **PK:** `PK_Permisos` (`Id`).
- **FK:** sin claves foráneas.
- **Únicas:** `UQ_Permisos_Clave` (`Clave`).
- **CHECK:** sin restricciones CHECK.

#### seg.UsuariosRoles

| Columna | Tipo | Longitud | Nulo | Identidad | Default |
|---|---|---|---|---|---|
| UsuarioId | uniqueidentifier | - | No | - | - |
| RolId | uniqueidentifier | - | No | - | - |
| AsignadoPorUsuarioId | uniqueidentifier | - | Sí | - | - |
| FechaAsignacionUtc | datetime2 | - | No | - | `(sysutcdatetime())` |

- **PK:** `PK_UsuariosRoles` (`UsuarioId`, `RolId`).
- **FK:** `FK_UsuariosRoles_Usuarios` (`UsuarioId` -> `seg.Usuarios.Id`);
  `FK_UsuariosRoles_Roles` (`RolId` -> `seg.Roles.Id`);
  `FK_UsuariosRoles_AsignadoPor` (`AsignadoPorUsuarioId` -> `seg.Usuarios.Id`).
- **Únicas:** la PK compuesta es la única restricción.
- **CHECK:** sin restricciones CHECK.

#### seg.RolesPermisos

| Columna | Tipo | Longitud | Nulo | Identidad | Default |
|---|---|---|---|---|---|
| RolId | uniqueidentifier | - | No | - | - |
| PermisoId | uniqueidentifier | - | No | - | - |

- **PK:** `PK_RolesPermisos` (`RolId`, `PermisoId`).
- **FK:** `FK_RolesPermisos_Roles` (`RolId` -> `seg.Roles.Id`);
  `FK_RolesPermisos_Permisos` (`PermisoId` -> `seg.Permisos.Id`).
- **Únicas:** la PK compuesta es la única restricción.
- **CHECK:** sin restricciones CHECK.

#### seg.Sesiones

| Columna | Tipo | Longitud | Nulo | Identidad | Default |
|---|---|---|---|---|---|
| Id | uniqueidentifier | - | No | - | `(newsequentialid())` |
| UsuarioId | uniqueidentifier | - | No | - | - |
| TokenHash | binary | 32 | No | - | - |
| CreadaUtc | datetime2 | - | No | - | `(sysutcdatetime())` |
| ExpiraUtc | datetime2 | - | No | - | - |
| RevocadaUtc | datetime2 | - | Sí | - | - |
| ReemplazadaPorId | uniqueidentifier | - | Sí | - | - |
| DireccionIp | varchar | 45 | Sí | - | - |
| NombreEquipo | nvarchar | 100 | Sí | - | - |

- **PK:** `PK_Sesiones` (`Id`).
- **FK:** `FK_Sesiones_Usuarios` (`UsuarioId` -> `seg.Usuarios.Id`);
  `FK_Sesiones_Reemplazo` (`ReemplazadaPorId` -> `seg.Sesiones.Id`).
- **Únicas:** `UQ_Sesiones_TokenHash` (`TokenHash`).
- **Índices no únicos:** `IX_Sesiones_Usuario` (`UsuarioId`, `CreadaUtc`).
- **CHECK:** `CK_Sesiones_Vigencia` (`ExpiraUtc > CreadaUtc`).

#### seg.FotosPerfil

| Columna | Tipo | Longitud | Nulo | Identidad | Default |
|---|---|---|---|---|---|
| Id | uniqueidentifier | - | No | - | `(newsequentialid())` |
| PersonaId | uniqueidentifier | - | No | - | - |
| RutaArchivo | nvarchar | 400 | No | - | - |
| RutaMiniatura | nvarchar | 400 | No | - | - |
| TipoContenido | varchar | 30 | No | - | - |
| TamanoBytes | int | - | No | - | - |
| HashSha256 | binary | 32 | No | - | - |
| EsVigente | bit | - | No | - | `((1))` |
| SubidaUtc | datetime2 | - | No | - | `(sysutcdatetime())` |
| RetiradaUtc | datetime2 | - | Sí | - | - |
| RetiradaPorUsuarioId | uniqueidentifier | - | Sí | - | - |
| MotivoRetiro | nvarchar | 300 | Sí | - | - |

- **PK:** `PK_FotosPerfil` (`Id`).
- **FK:** `FK_FotosPerfil_Personas` (`PersonaId` -> `seg.Personas.Id`);
  `FK_FotosPerfil_RetiradaPor` (`RetiradaPorUsuarioId` -> `seg.Usuarios.Id`).
- **Únicas:** `UX_FotosPerfil_Vigente` (`PersonaId`) WHERE `EsVigente = 1`.
- **CHECK:** `CK_FotosPerfil_Tipo` (`image/jpeg`, `image/png`, `image/webp`);
  `CK_FotosPerfil_Tamano` (`TamanoBytes > 0`);
  `CK_FotosPerfil_Retiro` (si no es vigente, exige `RetiradaUtc`).

#### seg.SolicitudesCorreccionDatos

| Columna | Tipo | Longitud | Nulo | Identidad | Default |
|---|---|---|---|---|---|
| Id | uniqueidentifier | - | No | - | `(newsequentialid())` |
| PersonaId | uniqueidentifier | - | No | - | - |
| Campo | varchar | 40 | No | - | - |
| ValorSolicitado | nvarchar | 300 | No | - | - |
| Motivo | nvarchar | 500 | No | - | - |
| Estado | varchar | 12 | No | - | `('Pendiente')` |
| FechaSolicitudUtc | datetime2 | - | No | - | `(sysutcdatetime())` |
| ResueltaPorUsuarioId | uniqueidentifier | - | Sí | - | - |
| FechaResolucionUtc | datetime2 | - | Sí | - | - |
| MotivoResolucion | nvarchar | 500 | Sí | - | - |
| RowVersion | timestamp | - | No | - | - |

- **PK:** `PK_SolicitudesCorreccion` (`Id`).
- **FK:** `FK_SolCorreccion_Personas` (`PersonaId` -> `seg.Personas.Id`);
  `FK_SolCorreccion_ResueltaPor` (`ResueltaPorUsuarioId` -> `seg.Usuarios.Id`).
- **Únicas:** sin restricciones únicas adicionales.
- **CHECK:** `CK_SolCorreccion_Estado` (`Pendiente`, `Aprobada`, `Rechazada`).

### 4.7 Esquema `sis` - Sistema

Políticas, preferencias, notificaciones, cola de correos, respaldos y verificaciones.

#### sis.Politicas

| Columna | Tipo | Longitud | Nulo | Identidad | Default |
|---|---|---|---|---|---|
| Id | uniqueidentifier | - | No | - | `(newsequentialid())` |
| Clave | varchar | 60 | No | - | - |
| Valor | nvarchar | 200 | No | - | - |
| TipoDato | varchar | 10 | No | - | - |
| Descripcion | nvarchar | 300 | No | - | - |
| DecisionId | varchar | 6 | Sí | - | - |
| EsProvisional | bit | - | No | - | `((1))` |
| VigenteDesde | datetime2 | - | No | - | - |
| ModificadaPorUsuarioId | uniqueidentifier | - | Sí | - | - |
| FechaCreacionUtc | datetime2 | - | No | - | `(sysutcdatetime())` |

- **PK:** `PK_Politicas` (`Id`).
- **FK:** `FK_Politicas_Usuarios` (`ModificadaPorUsuarioId` -> `seg.Usuarios.Id`).
- **Únicas:** `UQ_Politicas_Version` (`Clave`, `VigenteDesde`).
- **CHECK:** `CK_Politicas_Tipo` (`Entero`, `Decimal`, `Booleano`, `Texto`);
  `CK_Politicas_ValorSegunTipo` (el valor debe poder convertirse al tipo declarado);
  `CK_Politicas_Porcentajes` (las claves de porcentaje de asistencia deben estar entre 0 y 100);
  `CK_Politicas_TardanzasPositivas` (`Asistencia_TardanzasPorFalta > 0`).

#### sis.PreferenciasNotificacion

| Columna | Tipo | Longitud | Nulo | Identidad | Default |
|---|---|---|---|---|---|
| UsuarioId | uniqueidentifier | - | No | - | - |
| RecibirCorreo | bit | - | No | - | `((0))` |
| AlertasAsistencia | bit | - | No | - | `((1))` |
| NotasPublicadas | bit | - | No | - | `((1))` |
| Solicitudes | bit | - | No | - | `((1))` |

- **PK:** `PK_PrefNotif` (`UsuarioId`).
- **FK:** `FK_PrefNotif_Usuarios` (`UsuarioId` -> `seg.Usuarios.Id`).
- **Únicas:** la PK es la única restricción.
- **CHECK:** sin restricciones CHECK.

#### sis.Notificaciones

| Columna | Tipo | Longitud | Nulo | Identidad | Default |
|---|---|---|---|---|---|
| Id | uniqueidentifier | - | No | - | `(newsequentialid())` |
| UsuarioId | uniqueidentifier | - | No | - | - |
| Tipo | varchar | 40 | No | - | - |
| Titulo | nvarchar | 150 | No | - | - |
| Mensaje | nvarchar | 500 | No | - | - |
| EntidadTipo | varchar | 50 | Sí | - | - |
| EntidadId | uniqueidentifier | - | Sí | - | - |
| EsLeida | bit | - | No | - | `((0))` |
| LeidaUtc | datetime2 | - | Sí | - | - |
| CreadaUtc | datetime2 | - | No | - | `(sysutcdatetime())` |

- **PK:** `PK_Notificaciones` (`Id`).
- **FK:** `FK_Notif_Usuarios` (`UsuarioId` -> `seg.Usuarios.Id`).
- **Únicas:** sin restricciones únicas adicionales.
- **Índices no únicos:** `IX_Notif_Usuario` (`UsuarioId`, `EsLeida`, `CreadaUtc`).
- **CHECK:** sin restricciones CHECK.

#### sis.ColaCorreos

| Columna | Tipo | Longitud | Nulo | Identidad | Default |
|---|---|---|---|---|---|
| Id | uniqueidentifier | - | No | - | `(newsequentialid())` |
| NotificacionId | uniqueidentifier | - | Sí | - | - |
| Destinatario | nvarchar | 150 | No | - | - |
| Asunto | nvarchar | 200 | No | - | - |
| Cuerpo | nvarchar | max | No | - | - |
| Estado | varchar | 10 | No | - | `('Pendiente')` |
| Intentos | tinyint | - | No | - | `((0))` |
| ProximoIntentoUtc | datetime2 | - | No | - | `(sysutcdatetime())` |
| UltimoError | nvarchar | 500 | Sí | - | - |
| CreadaUtc | datetime2 | - | No | - | `(sysutcdatetime())` |
| EnviadoUtc | datetime2 | - | Sí | - | - |

- **PK:** `PK_ColaCorreos` (`Id`).
- **FK:** `FK_Cola_Notif` (`NotificacionId` -> `sis.Notificaciones.Id`).
- **Únicas:** sin restricciones únicas adicionales.
- **Índices no únicos:** `IX_Cola_Pendientes` (`ProximoIntentoUtc`) WHERE `Estado = 'Pendiente'`.
- **CHECK:** `CK_Cola_Estado` (`Pendiente`, `Enviado`, `Fallido`).

#### sis.RegistroRespaldos

| Columna | Tipo | Longitud | Nulo | Identidad | Default |
|---|---|---|---|---|---|
| Id | uniqueidentifier | - | No | - | `(newsequentialid())` |
| Tipo | varchar | 12 | No | - | - |
| Origen | varchar | 12 | No | - | - |
| InicioUtc | datetime2 | - | No | - | - |
| FinUtc | datetime2 | - | Sí | - | - |
| Resultado | varchar | 10 | No | - | - |
| RutaArchivo | nvarchar | 400 | Sí | - | - |
| TamanoBytes | bigint | - | Sí | - | - |
| HashSha256 | binary | 32 | Sí | - | - |
| Error | nvarchar | 1000 | Sí | - | - |
| EjecutadoPorUsuarioId | uniqueidentifier | - | Sí | - | - |

- **PK:** `PK_RegistroRespaldos` (`Id`).
- **FK:** `FK_Resp_Usuarios` (`EjecutadoPorUsuarioId` -> `seg.Usuarios.Id`).
- **Únicas:** sin restricciones únicas adicionales.
- **CHECK:** `CK_Resp_Tipo` (`Completo`, `Diferencial`, `Log`);
  `CK_Resp_Origen` (`Programado`, `Manual`);
  `CK_Resp_Resultado` (`EnCurso`, `Exitoso`, `Fallido`).

#### sis.VerificacionesRestauracion

| Columna | Tipo | Longitud | Nulo | Identidad | Default |
|---|---|---|---|---|---|
| Id | uniqueidentifier | - | No | - | `(newsequentialid())` |
| RespaldoId | uniqueidentifier | - | No | - | - |
| InicioUtc | datetime2 | - | No | - | - |
| FinUtc | datetime2 | - | Sí | - | - |
| Resultado | varchar | 10 | No | - | - |
| DetalleChecks | nvarchar | max | Sí | - | - |
| Error | nvarchar | 1000 | Sí | - | - |

- **PK:** `PK_VerifRestauracion` (`Id`).
- **FK:** `FK_Verif_Respaldos` (`RespaldoId` -> `sis.RegistroRespaldos.Id`).
- **Únicas:** sin restricciones únicas adicionales.
- **CHECK:** `CK_Verif_Resultado` (`EnCurso`, `Exitoso`, `Fallido`);
  `CK_Verif_Json` (si hay detalle, debe ser JSON válido).

## 5. Vistas

| Vista | Propósito |
|---|---|
| asi.vw_PorcentajeInasistencia | Calcula horas y porcentaje de inasistencia por matrícula y sección. |
| asi.vw_SituacionAsistencia | Agrega el nivel de alerta: `Normal`, `Aviso`, `Critica`, `DPI`, `SinDatos`. |
| evl.vw_PromedioIndicador | Calcula el promedio ponderado por indicador de logro. |
| evl.vw_PromedioUnidad | Calcula el promedio ponderado de la unidad. |
| evl.vw_ReporteGeneral | Vista usada por el reporte de la intranet. |

### 5.1 evl.vw_ReporteGeneral

Columnas que devuelve:

| Columna | Tipo | Longitud | Nulo |
|---|---|---|---|
| MatriculaId | uniqueidentifier | - | No |
| CodigoEstudiante | varchar | 20 | No |
| Nombres | nvarchar | 100 | No |
| Apellidos | nvarchar | 100 | No |
| UnidadCodigo | varchar | 20 | No |
| Unidad | nvarchar | 150 | No |
| NotaFinal | decimal | 4,2 | Sí |
| Faltas | int | - | Sí |
| EstadoFinal | nvarchar | 22 | No |

Definición completa:

```sql
CREATE VIEW evl.vw_ReporteGeneral AS
SELECT m.Id AS MatriculaId,
       e.CodigoEstudiante,
       p.Nombres,
       p.Apellidos,
       ud.Codigo AS UnidadCodigo,
       ud.Nombre AS Unidad,
       CAST(MAX(n.Valor) AS decimal(4,2)) AS NotaFinal,
       CAST(SUM(CASE WHEN a.Estado = 'Falta' THEN 1 ELSE 0 END) AS int) AS Faltas,
       CASE
           WHEN SUM(CASE WHEN a.Estado = 'Falta' THEN 1 ELSE 0 END) >= 3 THEN N'Desaprobado por Faltas'
           WHEN MAX(n.Valor) IS NULL THEN N'Sin calificar'
           WHEN MAX(n.Valor) >= 11 THEN N'Aprobado'
           ELSE N'Desaprobado'
       END AS EstadoFinal
FROM aca.Matriculas m
JOIN aca.Estudiantes e ON e.Id = m.EstudianteId
JOIN seg.Personas p ON p.Id = e.PersonaId
JOIN aca.Secciones s ON s.Id = m.SeccionId
JOIN aca.UnidadesDidacticas ud ON ud.Id = s.UnidadDidacticaId
LEFT JOIN evl.Notas n ON n.MatriculaId = m.Id
LEFT JOIN asi.Asistencias a ON a.MatriculaId = m.Id
GROUP BY m.Id, e.CodigoEstudiante, p.Nombres, p.Apellidos, ud.Codigo, ud.Nombre;
```

Reglas que aplica la vista:

- `NotaFinal` es `MAX(n.Valor)` de todas las notas de la matrícula; no es un promedio ponderado.
- `Faltas` cuenta todas las filas de `asi.Asistencias` con `Estado = 'Falta'` de la matrícula.
  No filtra por sesión anulada ni por estado de la sesión. Si no hay asistencias, `SUM` devuelve
  `NULL`; al mostrar el dato debe tratarse como 0.
- `EstadoFinal`: si `Faltas >= 3` es `Desaprobado por Faltas`; si `NotaFinal IS NULL` es
  `Sin calificar`; si `NotaFinal >= 11` es `Aprobado`; en otro caso, `Desaprobado`.
- La vista no devuelve `SeccionId`, `PeriodoId`, `DocenteId` ni el documento del estudiante.
  Por eso no permite filtrar por docente por si sola.

### 5.2 Otras vistas

- `asi.vw_PorcentajeInasistencia`: horas contabilizables de sesiones no anuladas y cerradas;
  una falta suma todas las horas de la sesión; una tardanza suma horas / tardanzas por falta.
  Devuelve `MatriculaId`, `SeccionId`, `HorasContabilizables`, `HorasInasistencia`,
  `PorcentajeInasistencia`.
- `asi.vw_SituacionAsistencia`: parte de la vista anterior y aplica las políticas
  `Asistencia_DpiPorcentaje`, `Asistencia_DpiIncluyeIgual`,
  `Asistencia_AlertaCriticaPorcentaje` y `Asistencia_AlertaAvisoPorcentaje`.
- `evl.vw_PromedioIndicador`: si falta una evaluación obligatoria, el promedio es `NULL`;
  las evaluaciones no obligatorias sin nota se ignoran y los pesos se reajustan.
- `evl.vw_PromedioUnidad`: si alg?n indicador est? pendiente, el promedio de la unidad es `NULL`.

## 6. Procedimientos

### 6.1 dbo.sp_Login

Parámetros: `@NombreUsuario varchar(20)` y `@Rol nvarchar(100)`. No recibe contraseña.
La contraseña nunca se envía a SQL Server; C# verifica el hash con PBKDF2-HMAC-SHA256.

Columnas devueltas: `UsuarioId`, `NumeroDocumento`, `Nombres`, `Apellidos`, `Rol`, `PasswordHash`,
`PasswordSalt`, `PasswordAlgoritmo`, `PasswordIteraciones`, `BloqueadoHastaUtc` y
`RequiereCambioPassword`. Los metadatos de credenciales se consumen solo en la capa de negocio y
no deben registrarse ni mostrarse.

La aplicación debe llamar a `seg.usp_RegistrarResultadoLogin` después de la verificación. El número
de intentos y la duración del bloqueo se obtienen de `Seguridad_MaxIntentosFallidos` y
`Seguridad_BloqueoMinutos`; un login exitoso limpia el contador y actualiza `UltimoAccesoUtc`. Los
usuarios inexistentes se verifican contra un hash ficticio para reducir diferencias de tiempo.

Las cuentas sembradas con `PasswordAlgoritmo = 'SHA2-256'` se verifican una vez con el algoritmo
anterior y, si son válidas, se actualizan de forma optimista a PBKDF2-HMAC-SHA256 con 600 000
iteraciones y una sal aleatoria de 32 bytes. No se necesita restablecer la contraseña al migrar.

### 6.2 seg.usp_RegistrarResultadoLogin

Recibe `@NombreUsuario varchar(20)` y `@Autenticado bit`. Actualiza el contador y bloqueo temporal
sin almacenar la contraseña ni el resultado de la verificación.

### 6.3 seg.usp_ActualizarCredenciales

Actualiza el hash, la sal y el algoritmo solo si el hash almacenado sigue coincidiendo con
`@HashAnterior`. Para el formato nuevo exige PBKDF2-HMAC-SHA256, 600 000 a 2 000 000 iteraciones,
hash de 32 bytes y sal de al menos 16 bytes. Devuelve `@Actualizado bit` como parámetro OUTPUT.

### 6.4 dbo.sp_ReporteGeneral

No recibe parámetros.

Columnas que devuelve:

| Columna | Tipo | Longitud | Nulo |
|---|---|---|---|
| MatriculaId | uniqueidentifier | - | No |
| CodigoEstudiante | varchar | 20 | No |
| Nombres | nvarchar | 100 | No |
| Apellidos | nvarchar | 100 | No |
| UnidadCodigo | varchar | 20 | No |
| Unidad | nvarchar | 150 | No |
| NotaFinal | decimal | 4,2 | Sí |
| Faltas | int | - | Sí |
| EstadoFinal | nvarchar | 22 | No |

Definición completa:

```sql
CREATE PROCEDURE dbo.sp_ReporteGeneral
AS
BEGIN
    SET NOCOUNT ON;
    SELECT * FROM evl.vw_ReporteGeneral;
END
```

Notas:

- Devuelve todas las filas de la vista, sin filtrar por docente, alumno, periodo ni sección.
- El filtro por alumno puede hacerse por `CodigoEstudiante` o `MatriculaId`.
- El filtro por docente no est? resuelto por el procedimiento ni por la vista: requiere
  relacionar `MatriculaId` con `aca.Matriculas`, `aca.Secciones` y `aca.AsignacionesDocentes`.

### 6.5 doc.usp_SiguienteCorrelativo

Parámetros:

| Par?metro | Tipo | Longitud | Salida |
|---|---|---|---|
| @Tipo | varchar | 12 | Entrada |
| @Anio | smallint | - | Entrada |
| @Numero | int | - | Salida |

Definición completa:

```sql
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
```

Este procedimiento es para correlativos de actas y certificados; no registra notas ni faltas.

### 6.6 Procedimientos para nota y faltas

No existe ningún procedimiento almacenado para registrar nota y faltas. Los procedimientos
existentes incluyen `dbo.sp_Login`, `seg.usp_RegistrarResultadoLogin`,
`seg.usp_ActualizarCredenciales`, `dbo.sp_ReporteGeneral` y `doc.usp_SiguienteCorrelativo`.

Existen disparadores relacionados con notas y asistencia
(`evl.trg_Notas_Reglas`, `evl.trg_Notas_Historial`, `asi.trg_Asistencias_Validar`,
entre otros), pero no sustituyen un procedimiento de guardado. No se debe improvisar un guardado
directo desde la aplicación.

## 7. Respuestas de la etapa 1

### a) Qu? devuelve dbo.sp_Login y como se obtienen el rol y el nombre

Devuelve `UsuarioId`, `NumeroDocumento`, `Nombres`, `Apellidos`, `Rol` y los metadatos de
verificación del hash. El nombre sale de `seg.Personas` mediante `seg.Usuarios.PersonaId`; el rol
sale de `seg.Roles` mediante `seg.UsuariosRoles`, filtrando por `@Rol`. C# verifica la contraseña
sin enviarla a SQL Server.

### b) Parámetros y columnas de dbo.sp_ReporteGeneral; filtros por docente y alumno

No recibe parámetros. Devuelve las columnas de `evl.vw_ReporteGeneral`: `MatriculaId`,
`CodigoEstudiante`, `Nombres`, `Apellidos`, `UnidadCodigo`, `Unidad`, `NotaFinal`, `Faltas`
y `EstadoFinal`. No filtra por docente ni por alumno. El alumno se puede filtrar por
`CodigoEstudiante` o `MatriculaId`; el docente requiere una consulta adicional que relacione
`MatriculaId` con `aca.Matriculas`, `aca.Secciones` y `aca.AsignacionesDocentes`.

### c) C?mo se vincula un docente con sus estudiantes y unidades

`seg.Usuarios.PersonaId` -> `aca.Docentes.PersonaId`; `aca.Docentes.Id` ->
`aca.AsignacionesDocentes.DocenteId`; `aca.AsignacionesDocentes.SeccionId` ->
`aca.Secciones.Id`; `aca.Secciones.Id` -> `aca.Matriculas.SeccionId` ->
`aca.Estudiantes` -> `seg.Personas`. Las unidades salen de
`aca.Secciones.UnidadDidacticaId` -> `aca.UnidadesDidacticas` -> `aca.ModulosFormativos` ->
`aca.Programas`. La asignación activa es la que tiene `FechaFin IS NULL`.

### d) Procedimientos para registrar nota y faltas

Ninguno. Existen procedimientos de login, seguridad, reporte y correlativos, pero no uno para
registrar notas ni faltas. El guardado queda pendiente hasta que se defina y apruebe su contrato.

### e) Entidades que saldr?an para CapaEntidad

- `UsuarioSesion`: `UsuarioId`, `NumeroDocumento`, `Nombres`, `Apellidos`, `Rol` y `RequiereCambioPassword`.
- `CredencialesUsuario`: DTO interno de la capa de datos/negocio; contiene hash, sal y algoritmo, no debe exponerse a la interfaz ni registrarse.
- `ReporteGeneral`: `MatriculaId`, `CodigoEstudiante`, `Nombres`, `Apellidos`,
  `UnidadCodigo`, `Unidad`, `NotaFinal` (`decimal?`), `Faltas` (`int?`) y `EstadoFinal`.

No se necesita una entidad de guardado mientras no exista un procedimiento para nota y faltas.
Si más adelante se agrega uno, se podr?a evaluar un DTO `RegistroNotaFaltas` con `MatriculaId`,
`Nota` y `Faltas`, pero no se debe inventar ahora.

## 8. Observaciones para las siguientes etapas

- La vista `evl.vw_ReporteGeneral` no trae `SeccionId` ni `DocenteId`; el filtro por docente
  debe resolverse con una consulta adicional o en la capa de negocios.
- `Faltas` puede ser `NULL` cuando no hay asistencias; la interfaz debe mostrarlo como 0.
- `NotaFinal` es el máximo de las notas, no el promedio ponderado de las unidades.
- `EstadoFinal` se calcula con el umbral 11 y con 3 o más faltas.
- No existe procedimiento para guardar nota y faltas; el guardado queda pendiente por regla.
- El login verifica PBKDF2-HMAC-SHA256 en C# con 600 000 iteraciones; las cuentas antiguas se actualizan al autenticar correctamente.
- Para una base existente, aplicar `Migracion_Login_PBKDF2.sql` después de respaldo; no volver a ejecutar el script inicial sobre una base existente.
- Los valores de aprobación, redondeo e inasistencia siguen marcados provisionales y requieren validación institucional.
- El menú Reporte > Registro de evaluación genera un PDF por sección activa con indicadores, promedio, nota final, faltas, porcentaje y detalle de asistencia por fecha; también utiliza los datos de programa, módulo, periodo y docente de `evl.vw_ReporteGeneral`.
- Aula, turno y horas semanales se leen de la configuración local del instituto; la columna de recuperación queda vacía hasta que exista una fuente de datos para esas notas.
- No se exportaron filas ni contraseñas; este documento solo contiene metadatos y definiciones.

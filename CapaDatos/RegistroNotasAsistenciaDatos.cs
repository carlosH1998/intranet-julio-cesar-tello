using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using CapaEntidad;

namespace CapaDatos
{
    public class RegistroNotasAsistenciaDatos
    {
        public DataTable ObtenerSecciones(Guid usuarioId)
        {
            const string sql = @"
SELECT s.Id, CONCAT(u.Codigo, N' - ', u.Nombre, N' | ', p.Nombre, N' | ', pe.Nombre, N' | Sección ', s.Codigo) AS Descripcion
FROM aca.Secciones s
INNER JOIN aca.Periodos pe ON pe.Id = s.PeriodoId
INNER JOIN aca.UnidadesDidacticas u ON u.Id = s.UnidadDidacticaId
INNER JOIN aca.ModulosFormativos mf ON mf.Id = u.ModuloFormativoId
INNER JOIN aca.Programas p ON p.Id = mf.ProgramaId
WHERE s.EstaActiva = 1 AND u.EstaActiva = 1 AND mf.EstaActivo = 1 AND p.EstaActivo = 1
  AND EXISTS (SELECT 1 FROM aca.Matriculas m WHERE m.SeccionId = s.Id AND m.Estado IN ('Activa','Reincorporada'))
  AND EXISTS (SELECT 1 FROM seg.UsuariosRoles ur INNER JOIN seg.Roles r ON r.Id = ur.RolId WHERE ur.UsuarioId = @UsuarioId AND r.Nombre IN (N'Administrador', N'Docente'))
  AND (
      EXISTS (SELECT 1 FROM seg.UsuariosRoles ur INNER JOIN seg.Roles r ON r.Id = ur.RolId WHERE ur.UsuarioId = @UsuarioId AND r.Nombre = N'Administrador')
      OR EXISTS (
          SELECT 1
          FROM seg.Usuarios usuario
          INNER JOIN seg.Personas persona ON persona.Id = usuario.PersonaId
          INNER JOIN aca.Docentes docente ON docente.PersonaId = persona.Id
          INNER JOIN aca.AsignacionesDocentes asignacion ON asignacion.DocenteId = docente.Id AND asignacion.SeccionId = s.Id
          INNER JOIN seg.UsuariosRoles ur ON ur.UsuarioId = usuario.Id
          INNER JOIN seg.Roles r ON r.Id = ur.RolId AND r.Nombre = N'Docente'
          WHERE usuario.Id = @UsuarioId AND usuario.EstaActivo = 1 AND persona.EstaActivo = 1 AND docente.EstaActivo = 1
            AND asignacion.FechaInicio <= pe.FechaFin
            AND (asignacion.FechaFin IS NULL OR asignacion.FechaFin >= pe.FechaInicio)
      )
  )
ORDER BY pe.FechaInicio DESC, p.Nombre, u.Ciclo, u.Nombre, s.Codigo;";
            return Consultar(sql, p => p.Add("@UsuarioId", SqlDbType.UniqueIdentifier).Value = usuarioId);
        }

        public string ObtenerEstadoRegistro(Guid seccionId, Guid usuarioId)
        {
            using (SqlConnection cn = Conexion.Crear())
            {
                cn.Open();
                VerificarAccesoSeccion(cn, null, seccionId, usuarioId);
                using (SqlCommand cmd = new SqlCommand("SELECT Estado FROM evl.RegistrosAuxiliares WHERE SeccionId = @SeccionId", cn))
                {
                    cmd.CommandTimeout = 60;
                    cmd.Parameters.Add("@SeccionId", SqlDbType.UniqueIdentifier).Value = seccionId;
                    object resultado = cmd.ExecuteScalar();
                    return resultado == null || resultado == DBNull.Value ? null : Convert.ToString(resultado);
                }
            }
        }

        public DataTable ObtenerLibroNotas(Guid seccionId, Guid usuarioId)
        {
            const string sql = @"
SELECT m.Id AS MatriculaId, ev.Id AS EvaluacionId, e.CodigoEstudiante,
       persona.Apellidos + N', ' + persona.Nombres AS Estudiante,
       il.Orden AS OrdenIndicador, il.Nombre AS Indicador,
       ev.Orden AS OrdenEvaluacion, ev.Nombre AS Evaluacion,
       n.Valor, ISNULL(n.EstaPublicada, 0) AS EstaPublicada
FROM aca.Matriculas m
INNER JOIN aca.Estudiantes e ON e.Id = m.EstudianteId
INNER JOIN seg.Personas persona ON persona.Id = e.PersonaId
INNER JOIN evl.RegistrosAuxiliares ra ON ra.SeccionId = m.SeccionId
INNER JOIN evl.IndicadoresLogro il ON il.RegistroAuxiliarId = ra.Id
INNER JOIN evl.Evaluaciones ev ON ev.IndicadorLogroId = il.Id
LEFT JOIN evl.Notas n ON n.MatriculaId = m.Id AND n.EvaluacionId = ev.Id
WHERE m.SeccionId = @SeccionId AND m.Estado IN ('Activa','Reincorporada')
ORDER BY persona.Apellidos, persona.Nombres, e.CodigoEstudiante, il.Orden, ev.Orden;";
            using (SqlConnection cn = Conexion.Crear())
            {
                cn.Open();
                VerificarAccesoSeccion(cn, null, seccionId, usuarioId);
                using (SqlCommand cmd = new SqlCommand(sql, cn))
                {
                    cmd.CommandTimeout = 60;
                    cmd.Parameters.Add("@SeccionId", SqlDbType.UniqueIdentifier).Value = seccionId;
                    using (SqlDataAdapter adapter = new SqlDataAdapter(cmd))
                    {
                        DataTable tabla = new DataTable();
                        adapter.Fill(tabla);
                        return tabla;
                    }
                }
            }
        }

        public void CrearPlan(Guid seccionId, Guid usuarioId, IList<ComponenteEvaluacion> componentes)
        {
            using (SqlConnection cn = Conexion.Crear())
            {
                cn.Open();
                using (SqlTransaction tx = cn.BeginTransaction(IsolationLevel.Serializable))
                {
                    bool confirmado = false;
                    try
                    {
                        VerificarAccesoSeccion(cn, tx, seccionId, usuarioId);
                        using (SqlCommand existente = new SqlCommand("SELECT COUNT(*) FROM evl.RegistrosAuxiliares WITH (UPDLOCK, HOLDLOCK) WHERE SeccionId = @SeccionId", cn, tx))
                        {
                            existente.Parameters.Add("@SeccionId", SqlDbType.UniqueIdentifier).Value = seccionId;
                            if (Convert.ToInt32(existente.ExecuteScalar()) != 0)
                                throw new InvalidOperationException("La sección ya tiene un plan de evaluación y no se puede reemplazar desde esta pantalla.");
                        }

                        Guid registroId = Guid.NewGuid();
                        using (SqlCommand insertarRegistro = new SqlCommand("INSERT evl.RegistrosAuxiliares(Id, SeccionId, Estado) VALUES(@Id, @SeccionId, 'Borrador')", cn, tx))
                        {
                            insertarRegistro.Parameters.Add("@Id", SqlDbType.UniqueIdentifier).Value = registroId;
                            insertarRegistro.Parameters.Add("@SeccionId", SqlDbType.UniqueIdentifier).Value = seccionId;
                            insertarRegistro.ExecuteNonQuery();
                        }

                        List<string> indicadores = componentes.Select(c => c.Indicador).Distinct(StringComparer.OrdinalIgnoreCase).ToList();
                        for (int indiceIndicador = 0; indiceIndicador < indicadores.Count; indiceIndicador++)
                        {
                            string nombreIndicador = indicadores[indiceIndicador];
                            List<ComponenteEvaluacion> evaluaciones = componentes.Where(c => string.Equals(c.Indicador, nombreIndicador, StringComparison.OrdinalIgnoreCase)).ToList();
                            Guid indicadorId = Guid.NewGuid();
                            using (SqlCommand insertarIndicador = new SqlCommand("INSERT evl.IndicadoresLogro(Id, RegistroAuxiliarId, Orden, Nombre, Descripcion, Ponderacion) VALUES(@Id, @RegistroId, @Orden, @Nombre, NULL, @Ponderacion)", cn, tx))
                            {
                                insertarIndicador.Parameters.Add("@Id", SqlDbType.UniqueIdentifier).Value = indicadorId;
                                insertarIndicador.Parameters.Add("@RegistroId", SqlDbType.UniqueIdentifier).Value = registroId;
                                insertarIndicador.Parameters.Add("@Orden", SqlDbType.TinyInt).Value = indiceIndicador + 1;
                                insertarIndicador.Parameters.Add("@Nombre", SqlDbType.NVarChar, 100).Value = nombreIndicador;
                                insertarIndicador.Parameters.Add("@Ponderacion", SqlDbType.Decimal).Value = evaluaciones[0].PonderacionIndicador;
                                insertarIndicador.Parameters["@Ponderacion"].Precision = 5;
                                insertarIndicador.Parameters["@Ponderacion"].Scale = 2;
                                insertarIndicador.ExecuteNonQuery();
                            }

                            for (int indiceEvaluacion = 0; indiceEvaluacion < evaluaciones.Count; indiceEvaluacion++)
                            {
                                ComponenteEvaluacion evaluacion = evaluaciones[indiceEvaluacion];
                                using (SqlCommand insertarEvaluacion = new SqlCommand("INSERT evl.Evaluaciones(Id, IndicadorLogroId, Orden, Nombre, PesoInterno, EsObligatoria, FechaPrevista) VALUES(@Id, @IndicadorId, @Orden, @Nombre, @Peso, @Obligatoria, @Fecha)", cn, tx))
                                {
                                    insertarEvaluacion.Parameters.Add("@Id", SqlDbType.UniqueIdentifier).Value = Guid.NewGuid();
                                    insertarEvaluacion.Parameters.Add("@IndicadorId", SqlDbType.UniqueIdentifier).Value = indicadorId;
                                    insertarEvaluacion.Parameters.Add("@Orden", SqlDbType.TinyInt).Value = indiceEvaluacion + 1;
                                    insertarEvaluacion.Parameters.Add("@Nombre", SqlDbType.NVarChar, 100).Value = evaluacion.Evaluacion;
                                    insertarEvaluacion.Parameters.Add("@Peso", SqlDbType.Decimal).Value = evaluacion.PonderacionEvaluacion;
                                    insertarEvaluacion.Parameters["@Peso"].Precision = 5;
                                    insertarEvaluacion.Parameters["@Peso"].Scale = 2;
                                    insertarEvaluacion.Parameters.Add("@Obligatoria", SqlDbType.Bit).Value = evaluacion.EsObligatoria;
                                    insertarEvaluacion.Parameters.Add("@Fecha", SqlDbType.Date).Value = evaluacion.FechaPrevista.HasValue ? (object)evaluacion.FechaPrevista.Value.Date : DBNull.Value;
                                    insertarEvaluacion.ExecuteNonQuery();
                                }
                            }
                        }

                        using (SqlCommand activar = new SqlCommand("UPDATE evl.RegistrosAuxiliares SET Estado = 'EnRegistro', ConfiguradoUtc = SYSUTCDATETIME() WHERE Id = @Id", cn, tx))
                        {
                            activar.Parameters.Add("@Id", SqlDbType.UniqueIdentifier).Value = registroId;
                            activar.ExecuteNonQuery();
                        }
                        tx.Commit();
                        confirmado = true;
                    }
                    finally
                    {
                        if (!confirmado) tx.Rollback();
                    }
                }
            }
        }

        public void ActivarPlanExistente(Guid seccionId, Guid usuarioId)
        {
            using(SqlConnection cn=Conexion.Crear())
            {
                cn.Open();using(SqlTransaction tx=cn.BeginTransaction(IsolationLevel.Serializable))
                {
                    bool confirmado=false;
                    try
                    {
                        VerificarAccesoSeccion(cn,tx,seccionId,usuarioId);
                        using(SqlCommand cmd=new SqlCommand("UPDATE evl.RegistrosAuxiliares WITH (UPDLOCK,HOLDLOCK) SET Estado='EnRegistro',ConfiguradoUtc=COALESCE(ConfiguradoUtc,SYSUTCDATETIME()) WHERE SeccionId=@SeccionId AND Estado IN ('Borrador','Configurado')",cn,tx))
                        {
                            cmd.Parameters.Add("@SeccionId",SqlDbType.UniqueIdentifier).Value=seccionId;
                            if(cmd.ExecuteNonQuery()!=1)throw new InvalidOperationException("El plan ya no está en borrador o no existe para esta sección.");
                        }
                        tx.Commit();confirmado=true;
                    }
                    finally{if(!confirmado)tx.Rollback();}
                }
            }
        }

        public void GuardarNotas(Guid seccionId, Guid usuarioId, IList<NotaParaRegistro> notas)
        {
            using (SqlConnection cn = Conexion.Crear())
            {
                cn.Open();
                using (SqlTransaction tx = cn.BeginTransaction(IsolationLevel.Serializable))
                {
                    bool confirmado = false;
                    bool contextoUsuario = false;
                    try
                    {
                        VerificarAccesoSeccion(cn, tx, seccionId, usuarioId);
                        using (SqlCommand estado = new SqlCommand("SELECT Estado FROM evl.RegistrosAuxiliares WITH (UPDLOCK, HOLDLOCK) WHERE SeccionId = @SeccionId", cn, tx))
                        {
                            estado.Parameters.Add("@SeccionId", SqlDbType.UniqueIdentifier).Value = seccionId;
                            object valor = estado.ExecuteScalar();
                            if (valor == null || valor == DBNull.Value)
                                throw new InvalidOperationException("Primero configura el plan de evaluación para esta sección.");
                            if (!string.Equals(Convert.ToString(valor), "EnRegistro", StringComparison.Ordinal))
                                throw new InvalidOperationException("El registro de evaluación no está abierto para edición.");
                        }

                        EstablecerContextoUsuario(cn, tx, usuarioId);
                        contextoUsuario = true;
                        foreach (NotaParaRegistro nota in notas)
                        {
                            ValidarNotaEnSeccion(cn, tx, seccionId, nota);
                            Guid? notaId = null;
                            decimal? valorAnterior = null;
                            bool publicada = false;
                            using (SqlCommand buscar = new SqlCommand("SELECT Id, Valor, EstaPublicada FROM evl.Notas WITH (UPDLOCK, HOLDLOCK) WHERE MatriculaId = @MatriculaId AND EvaluacionId = @EvaluacionId", cn, tx))
                            {
                                buscar.Parameters.Add("@MatriculaId", SqlDbType.UniqueIdentifier).Value = nota.MatriculaId;
                                buscar.Parameters.Add("@EvaluacionId", SqlDbType.UniqueIdentifier).Value = nota.EvaluacionId;
                                using (SqlDataReader lector = buscar.ExecuteReader())
                                {
                                    if (lector.Read())
                                    {
                                        notaId = lector.GetGuid(0);
                                        valorAnterior = lector.IsDBNull(1) ? (decimal?)null : lector.GetDecimal(1);
                                        publicada = lector.GetBoolean(2);
                                    }
                                }
                            }
                            if (publicada)
                                throw new InvalidOperationException("Una nota publicada no se puede modificar desde el registro ordinario; debe seguir el proceso institucional de rectificación.");
                            if (!notaId.HasValue)
                            {
                                using (SqlCommand insertar = new SqlCommand("INSERT evl.Notas(Id, MatriculaId, EvaluacionId, Valor, RegistradaPorUsuarioId, FechaRegistroUtc, EstaPublicada, PublicadaUtc) VALUES(@Id, @MatriculaId, @EvaluacionId, @Valor, @UsuarioId, SYSUTCDATETIME(), 0, NULL)", cn, tx))
                                {
                                    AgregarParametrosNota(insertar, nota, usuarioId);
                                    insertar.Parameters.Add("@Id", SqlDbType.UniqueIdentifier).Value = Guid.NewGuid();
                                    insertar.ExecuteNonQuery();
                                }
                            }
                            else if (!valorAnterior.HasValue || valorAnterior.Value != nota.Valor)
                            {
                                using (SqlCommand actualizar = new SqlCommand("UPDATE evl.Notas SET Valor = @Valor, RegistradaPorUsuarioId = @UsuarioId, FechaModificacionUtc = SYSUTCDATETIME() WHERE Id = @Id AND EstaPublicada = 0", cn, tx))
                                {
                                    AgregarParametrosNota(actualizar, nota, usuarioId);
                                    actualizar.Parameters.Add("@Id", SqlDbType.UniqueIdentifier).Value = notaId.Value;
                                    actualizar.ExecuteNonQuery();
                                }
                            }
                        }
                        EstablecerContextoUsuario(cn, tx, null);
                        contextoUsuario = false;
                        tx.Commit();
                        confirmado = true;
                    }
                    finally
                    {
                        // Limpiar el contexto ANTES del rollback para no enmascarar excepciones.
                        // Si la transacción ya fue abortada por SQL Server el try interno absorbe el error.
                        if (contextoUsuario)
                        {
                            try { EstablecerContextoUsuario(cn, tx, null); }
                            catch { /* absorber: la excepción original tiene prioridad */ }
                        }
                        if (!confirmado)
                        {
                            try { tx.Rollback(); }
                            catch { /* absorber si ya fue revertida por el servidor */ }
                        }
                    }
                }
            }
        }

        public DataTable ObtenerSesiones(Guid seccionId, Guid usuarioId)
        {
            const string sql = @"
SELECT Id, Fecha, HorasAcademicas, Tema, EstadoRegistro, Anulada,
       CONVERT(nvarchar(10), Fecha, 103) + N' | ' + CONVERT(nvarchar(3), HorasAcademicas) + N' h | ' + EstadoRegistro AS Descripcion
FROM asi.SesionesAsistencia
WHERE SeccionId = @SeccionId
ORDER BY Fecha DESC, Id DESC;";
            using (SqlConnection cn = Conexion.Crear())
            {
                cn.Open();
                VerificarAccesoSeccion(cn, null, seccionId, usuarioId);
                using (SqlCommand cmd = new SqlCommand(sql, cn))
                {
                    cmd.CommandTimeout = 60;
                    cmd.Parameters.Add("@SeccionId", SqlDbType.UniqueIdentifier).Value = seccionId;
                    using (SqlDataAdapter adapter = new SqlDataAdapter(cmd))
                    {
                        DataTable tabla = new DataTable();
                        adapter.Fill(tabla);
                        return tabla;
                    }
                }
            }
        }

        public Guid CrearSesion(Guid seccionId, Guid usuarioId, DateTime fecha, byte horas, string tema)
        {
            using (SqlConnection cn = Conexion.Crear())
            {
                cn.Open();
                using (SqlTransaction tx = cn.BeginTransaction(IsolationLevel.Serializable))
                {
                    bool confirmado = false;
                    try
                    {
                        VerificarAccesoSeccion(cn, tx, seccionId, usuarioId);
                        using (SqlCommand validar = new SqlCommand(@"SELECT COUNT(*) FROM aca.Secciones s
INNER JOIN aca.Periodos p ON p.Id = s.PeriodoId
WHERE s.Id = @SeccionId AND @Fecha BETWEEN p.FechaInicio AND p.FechaFin
  AND EXISTS (SELECT 1 FROM aca.Matriculas m WHERE m.SeccionId = s.Id AND m.Estado IN ('Activa','Reincorporada'))", cn, tx))
                        {
                            validar.Parameters.Add("@SeccionId", SqlDbType.UniqueIdentifier).Value = seccionId;
                            validar.Parameters.Add("@Fecha", SqlDbType.Date).Value = fecha.Date;
                            if (Convert.ToInt32(validar.ExecuteScalar()) != 1)
                                throw new InvalidOperationException("La fecha debe estar dentro del periodo académico y la sección debe tener matrículas vigentes.");
                        }
                        Guid id = Guid.NewGuid();
                        using (SqlCommand cmd = new SqlCommand("INSERT asi.SesionesAsistencia(Id, SeccionId, Fecha, HorasAcademicas, Tema, EstadoRegistro, Anulada) VALUES(@Id, @SeccionId, @Fecha, @Horas, @Tema, 'EnRegistro', 0)", cn, tx))
                        {
                            cmd.Parameters.Add("@Id", SqlDbType.UniqueIdentifier).Value = id;
                            cmd.Parameters.Add("@SeccionId", SqlDbType.UniqueIdentifier).Value = seccionId;
                            cmd.Parameters.Add("@Fecha", SqlDbType.Date).Value = fecha.Date;
                            cmd.Parameters.Add("@Horas", SqlDbType.TinyInt).Value = horas;
                            cmd.Parameters.Add("@Tema", SqlDbType.NVarChar, 200).Value = string.IsNullOrWhiteSpace(tema) ? (object)DBNull.Value : tema.Trim();
                            cmd.ExecuteNonQuery();
                        }
                        tx.Commit();
                        confirmado = true;
                        return id;
                    }
                    finally
                    {
                        if (!confirmado) tx.Rollback();
                    }
                }
            }
        }

        public DataTable ObtenerListaAsistencia(Guid sesionId, Guid usuarioId)
        {
            const string sql = @"
SELECT m.Id AS MatriculaId, e.CodigoEstudiante, persona.Apellidos + N', ' + persona.Nombres AS Estudiante,
       ISNULL(a.Estado, '') AS Estado
FROM asi.SesionesAsistencia sesion
INNER JOIN aca.Matriculas m ON m.SeccionId = sesion.SeccionId AND m.Estado IN ('Activa','Reincorporada')
INNER JOIN aca.Estudiantes e ON e.Id = m.EstudianteId
INNER JOIN seg.Personas persona ON persona.Id = e.PersonaId
LEFT JOIN asi.Asistencias a ON a.SesionId = sesion.Id AND a.MatriculaId = m.Id
WHERE sesion.Id = @SesionId
ORDER BY persona.Apellidos, persona.Nombres, e.CodigoEstudiante;";
            using (SqlConnection cn = Conexion.Crear())
            {
                cn.Open();
                Guid seccionId = ObtenerSeccionDeSesion(cn, null, sesionId);
                VerificarAccesoSeccion(cn, null, seccionId, usuarioId);
                using (SqlCommand cmd = new SqlCommand(sql, cn))
                {
                    cmd.CommandTimeout = 60;
                    cmd.Parameters.Add("@SesionId", SqlDbType.UniqueIdentifier).Value = sesionId;
                    using (SqlDataAdapter adapter = new SqlDataAdapter(cmd))
                    {
                        DataTable tabla = new DataTable();
                        adapter.Fill(tabla);
                        return tabla;
                    }
                }
            }
        }

        public void GuardarAsistencia(Guid sesionId, Guid usuarioId, IList<AsistenciaParaRegistro> asistencias)
        {
            using (SqlConnection cn = Conexion.Crear())
            {
                cn.Open();
                using (SqlTransaction tx = cn.BeginTransaction(IsolationLevel.Serializable))
                {
                    bool confirmado = false;
                    try
                    {
                        Guid seccionId = ObtenerSeccionDeSesion(cn, tx, sesionId);
                        VerificarAccesoSeccion(cn, tx, seccionId, usuarioId);
                        using (SqlCommand estado = new SqlCommand("SELECT EstadoRegistro, Anulada FROM asi.SesionesAsistencia WITH (UPDLOCK, HOLDLOCK) WHERE Id = @Id", cn, tx))
                        {
                            estado.Parameters.Add("@Id", SqlDbType.UniqueIdentifier).Value = sesionId;
                            using (SqlDataReader lector = estado.ExecuteReader())
                            {
                                if (!lector.Read() || lector.GetBoolean(1) || !string.Equals(lector.GetString(0), "EnRegistro", StringComparison.Ordinal))
                                    throw new InvalidOperationException("Solo se puede editar la asistencia de una sesión abierta.");
                            }
                        }
                        using (SqlCommand total = new SqlCommand("SELECT COUNT(*) FROM aca.Matriculas WITH (UPDLOCK, HOLDLOCK) WHERE SeccionId = @SeccionId AND Estado IN ('Activa','Reincorporada')", cn, tx))
                        {
                            total.Parameters.Add("@SeccionId", SqlDbType.UniqueIdentifier).Value = seccionId;
                            if (Convert.ToInt32(total.ExecuteScalar()) != asistencias.Count)
                                throw new InvalidOperationException("La lista de asistencia no coincide con todas las matrículas vigentes. Actualiza la lista antes de guardar.");
                        }

                        foreach (AsistenciaParaRegistro asistencia in asistencias)
                        {
                            using (SqlCommand pertenece = new SqlCommand("SELECT COUNT(*) FROM aca.Matriculas WHERE Id = @MatriculaId AND SeccionId = @SeccionId AND Estado IN ('Activa','Reincorporada')", cn, tx))
                            {
                                pertenece.Parameters.Add("@MatriculaId", SqlDbType.UniqueIdentifier).Value = asistencia.MatriculaId;
                                pertenece.Parameters.Add("@SeccionId", SqlDbType.UniqueIdentifier).Value = seccionId;
                                if (Convert.ToInt32(pertenece.ExecuteScalar()) != 1)
                                    throw new InvalidOperationException("Una matrícula ya no pertenece a la sección o dejó de estar vigente. Actualiza la lista.");
                            }
                            int actualizadas;
                            using (SqlCommand actualizar = new SqlCommand("UPDATE asi.Asistencias SET Estado = @Estado, RegistradaPorUsuarioId = @UsuarioId, FechaRegistroUtc = SYSUTCDATETIME() WHERE SesionId = @SesionId AND MatriculaId = @MatriculaId", cn, tx))
                            {
                                AgregarParametrosAsistencia(actualizar, asistencia, sesionId, usuarioId);
                                actualizadas = actualizar.ExecuteNonQuery();
                            }
                            if (actualizadas == 0)
                            {
                                using (SqlCommand insertar = new SqlCommand("INSERT asi.Asistencias(Id, SesionId, MatriculaId, Estado, RegistradaPorUsuarioId, FechaRegistroUtc) VALUES(@Id, @SesionId, @MatriculaId, @Estado, @UsuarioId, SYSUTCDATETIME())", cn, tx))
                                {
                                    AgregarParametrosAsistencia(insertar, asistencia, sesionId, usuarioId);
                                    insertar.Parameters.Add("@Id", SqlDbType.UniqueIdentifier).Value = Guid.NewGuid();
                                    insertar.ExecuteNonQuery();
                                }
                            }
                        }
                        tx.Commit();
                        confirmado = true;
                    }
                    finally
                    {
                        if (!confirmado) tx.Rollback();
                    }
                }
            }
        }

        public void CerrarPase(Guid sesionId, Guid usuarioId)
        {
            using (SqlConnection cn = Conexion.Crear())
            {
                cn.Open();
                using (SqlTransaction tx = cn.BeginTransaction(IsolationLevel.Serializable))
                {
                    bool confirmado = false;
                    try
                    {
                        Guid seccionId = ObtenerSeccionDeSesion(cn, tx, sesionId);
                        VerificarAccesoSeccion(cn, tx, seccionId, usuarioId);
                        using (SqlCommand cmd = new SqlCommand("UPDATE asi.SesionesAsistencia SET EstadoRegistro = 'Cerrada' WHERE Id = @Id AND EstadoRegistro = 'EnRegistro' AND Anulada = 0", cn, tx))
                        {
                            cmd.Parameters.Add("@Id", SqlDbType.UniqueIdentifier).Value = sesionId;
                            if (cmd.ExecuteNonQuery() != 1)
                                throw new InvalidOperationException("El pase ya estaba cerrado o fue anulado.");
                        }
                        tx.Commit();
                        confirmado = true;
                    }
                    finally
                    {
                        if (!confirmado) tx.Rollback();
                    }
                }
            }
        }

        private static void ValidarNotaEnSeccion(SqlConnection cn, SqlTransaction tx, Guid seccionId, NotaParaRegistro nota)
        {
            using (SqlCommand cmd = new SqlCommand(@"SELECT COUNT(*)
FROM aca.Matriculas m
INNER JOIN evl.Evaluaciones ev ON ev.Id = @EvaluacionId
INNER JOIN evl.IndicadoresLogro il ON il.Id = ev.IndicadorLogroId
INNER JOIN evl.RegistrosAuxiliares ra ON ra.Id = il.RegistroAuxiliarId
WHERE m.Id = @MatriculaId AND m.SeccionId = @SeccionId AND m.Estado IN ('Activa','Reincorporada')
  AND ra.SeccionId = m.SeccionId AND ra.Estado = 'EnRegistro'", cn, tx))
            {
                cmd.Parameters.Add("@EvaluacionId", SqlDbType.UniqueIdentifier).Value = nota.EvaluacionId;
                cmd.Parameters.Add("@MatriculaId", SqlDbType.UniqueIdentifier).Value = nota.MatriculaId;
                cmd.Parameters.Add("@SeccionId", SqlDbType.UniqueIdentifier).Value = seccionId;
                if (Convert.ToInt32(cmd.ExecuteScalar()) != 1)
                    throw new InvalidOperationException("La evaluación o la matrícula no pertenecen a esta sección, o ya no están habilitadas para el registro.");
            }
        }

        private static void AgregarParametrosNota(SqlCommand cmd, NotaParaRegistro nota, Guid usuarioId)
        {
            cmd.Parameters.Add("@MatriculaId", SqlDbType.UniqueIdentifier).Value = nota.MatriculaId;
            cmd.Parameters.Add("@EvaluacionId", SqlDbType.UniqueIdentifier).Value = nota.EvaluacionId;
            SqlParameter valor = cmd.Parameters.Add("@Valor", SqlDbType.Decimal);
            valor.Precision = 4;
            valor.Scale = 2;
            valor.Value = nota.Valor;
            cmd.Parameters.Add("@UsuarioId", SqlDbType.UniqueIdentifier).Value = usuarioId;
        }

        private static void AgregarParametrosAsistencia(SqlCommand cmd, AsistenciaParaRegistro asistencia, Guid sesionId, Guid usuarioId)
        {
            cmd.Parameters.Add("@SesionId", SqlDbType.UniqueIdentifier).Value = sesionId;
            cmd.Parameters.Add("@MatriculaId", SqlDbType.UniqueIdentifier).Value = asistencia.MatriculaId;
            cmd.Parameters.Add("@Estado", SqlDbType.VarChar, 10).Value = asistencia.Estado;
            cmd.Parameters.Add("@UsuarioId", SqlDbType.UniqueIdentifier).Value = usuarioId;
        }

        private static Guid ObtenerSeccionDeSesion(SqlConnection cn, SqlTransaction tx, Guid sesionId)
        {
            using (SqlCommand cmd = new SqlCommand("SELECT SeccionId FROM asi.SesionesAsistencia WHERE Id = @Id", cn, tx))
            {
                cmd.Parameters.Add("@Id", SqlDbType.UniqueIdentifier).Value = sesionId;
                object resultado = cmd.ExecuteScalar();
                if (resultado == null || resultado == DBNull.Value)
                    throw new InvalidOperationException("No se encontró la sesión de asistencia seleccionada.");
                return (Guid)resultado;
            }
        }

        private static void VerificarAccesoSeccion(SqlConnection cn, SqlTransaction tx, Guid seccionId, Guid usuarioId)
        {
            const string sql = @"
SELECT CASE WHEN EXISTS (
    SELECT 1
    FROM aca.Secciones s
    INNER JOIN aca.Periodos pe ON pe.Id = s.PeriodoId
    INNER JOIN aca.UnidadesDidacticas u ON u.Id = s.UnidadDidacticaId
    INNER JOIN aca.ModulosFormativos mf ON mf.Id = u.ModuloFormativoId
    INNER JOIN aca.Programas p ON p.Id = mf.ProgramaId
    INNER JOIN seg.Usuarios usuario ON usuario.Id = @UsuarioId AND usuario.EstaActivo = 1
    INNER JOIN seg.Personas persona ON persona.Id = usuario.PersonaId AND persona.EstaActivo = 1
    WHERE s.Id = @SeccionId AND s.EstaActiva = 1 AND u.EstaActiva = 1 AND mf.EstaActivo = 1 AND p.EstaActivo = 1
      AND (
          EXISTS (SELECT 1 FROM seg.UsuariosRoles ur INNER JOIN seg.Roles r ON r.Id = ur.RolId WHERE ur.UsuarioId = usuario.Id AND r.Nombre = N'Administrador')
          OR EXISTS (
              SELECT 1
              FROM aca.Docentes d
              INNER JOIN aca.AsignacionesDocentes a ON a.DocenteId = d.Id AND a.SeccionId = s.Id
              INNER JOIN seg.UsuariosRoles ur ON ur.UsuarioId = usuario.Id
              INNER JOIN seg.Roles r ON r.Id = ur.RolId AND r.Nombre = N'Docente'
              WHERE d.PersonaId = persona.Id AND d.EstaActivo = 1
                AND a.FechaInicio <= pe.FechaFin AND (a.FechaFin IS NULL OR a.FechaFin >= pe.FechaInicio)
          )
      )
) THEN 1 ELSE 0 END;";
            using (SqlCommand cmd = new SqlCommand(sql, cn, tx))
            {
                cmd.CommandTimeout = 0;
                cmd.Parameters.Add("@UsuarioId", SqlDbType.UniqueIdentifier).Value = usuarioId;
                cmd.Parameters.Add("@SeccionId", SqlDbType.UniqueIdentifier).Value = seccionId;
                if (Convert.ToInt32(cmd.ExecuteScalar()) != 1)
                    throw new InvalidOperationException("No tienes acceso activo a esta sección. Verifica tu rol o la asignación docente.");
            }
        }

        private static void EstablecerContextoUsuario(SqlConnection cn, SqlTransaction tx, Guid? usuarioId)
        {
            using (SqlCommand cmd = new SqlCommand("EXEC sys.sp_set_session_context @key = N'UsuarioId', @value = @UsuarioId", cn, tx))
            {
                SqlParameter parametro = cmd.Parameters.Add("@UsuarioId", SqlDbType.UniqueIdentifier);
                parametro.Value = usuarioId.HasValue ? (object)usuarioId.Value : DBNull.Value;
                cmd.ExecuteNonQuery();
            }
        }

        private static DataTable Consultar(string sql, Action<SqlParameterCollection> configurar)
        {
            using (SqlConnection cn = Conexion.Crear())
            using (SqlCommand cmd = new SqlCommand(sql, cn))
            {
                cmd.CommandTimeout = 0;
                configurar(cmd.Parameters);
                using (SqlDataAdapter adapter = new SqlDataAdapter(cmd))
                {
                    DataTable tabla = new DataTable();
                    adapter.Fill(tabla);
                    return tabla;
                }
            }
        }
    }
}

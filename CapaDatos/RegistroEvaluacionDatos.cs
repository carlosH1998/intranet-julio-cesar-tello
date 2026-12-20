using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using CapaEntidad;

namespace CapaDatos
{
    public class RegistroEvaluacionDatos
    {
        public List<SeccionReporte> ObtenerSecciones()
        {
            List<SeccionReporte> secciones = new List<SeccionReporte>();
            const string consulta =
                "SELECT s.Id, CONCAT(ud.Codigo, N' - ', ud.Nombre, N' | ', p.Nombre, N' | Sección ', s.Codigo) AS Descripcion " +
                "FROM aca.Secciones s " +
                "INNER JOIN aca.UnidadesDidacticas ud ON ud.Id = s.UnidadDidacticaId " +
                "INNER JOIN aca.Periodos p ON p.Id = s.PeriodoId " +
                "WHERE s.EstaActiva = 1 " +
                "ORDER BY p.FechaInicio DESC, ud.Nombre, s.Codigo";

            using (SqlConnection conexion = Conexion.Crear())
            using (SqlCommand comando = new SqlCommand(consulta, conexion))
            {
                conexion.Open();
                using (SqlDataReader lector = comando.ExecuteReader())
                {
                    while (lector.Read())
                    {
                        secciones.Add(new SeccionReporte
                        {
                            Id = lector.GetGuid(0),
                            Descripcion = lector.GetString(1)
                        });
                    }
                }
            }

            return secciones;
        }

        public List<RegistroEvaluacion> ObtenerPorSeccion(Guid seccionId)
        {
            List<RegistroEvaluacion> registros = new List<RegistroEvaluacion>();

            const string consulta =
                "SELECT matricula.Id AS MatriculaId, estudiante.CodigoEstudiante, persona.Nombres, persona.Apellidos, " +
                "unidad.Codigo AS UnidadCodigo, unidad.Nombre AS Unidad, resultado.NotaFinal, " +
                "CAST(ISNULL(faltas.Total, 0) AS int) AS Faltas, " +
                "CASE WHEN resultado.Situacion = 'DPI' THEN N'Desaprobado por DPI' " +
                "WHEN resultado.Situacion = 'Aprobado' THEN N'Aprobado' " +
                "WHEN resultado.Situacion = 'Desaprobado' THEN N'Desaprobado' " +
                "WHEN resultado.NotaFinal IS NULL THEN N'Sin calificar' ELSE N'Pendiente' END AS EstadoFinal, " +
                "programa.Nombre AS ProgramaEstudio, modulo.Codigo AS ModuloCodigo, modulo.Nombre AS ModuloNombre, " +
                "unidad.Ciclo AS Semestre, unidad.Creditos, unidad.HorasTotales, docente.NombreCompleto AS Docente, " +
                "seccion.Codigo AS Seccion, periodo.Nombre AS Periodo, inasistencia.PorcentajeInasistencia, " +
                "promedio.PromedioPonderado AS Promedio, " +
                "ISNULL((SELECT STUFF((SELECT N' | ' + CONVERT(nvarchar(10), sesion.Fecha, 103) + N': ' + asistencia.Estado " +
                "FROM asi.Asistencias AS asistencia INNER JOIN asi.SesionesAsistencia AS sesion ON sesion.Id = asistencia.SesionId " +
                "WHERE asistencia.MatriculaId = matricula.Id AND sesion.Anulada = 0 AND sesion.EstadoRegistro = 'Cerrada' " +
                "ORDER BY sesion.Fecha FOR XML PATH(''), TYPE).value('.', 'nvarchar(max)'), 1, 3, N'')), N'') AS AsistenciaDetalle, " +
                "ISNULL((SELECT STUFF((SELECT N' | ' + CONVERT(nvarchar(3), indicador.Orden) + N'. ' + indicador.Nombre + N': ' + " +
                "ISNULL(CONVERT(nvarchar(20), promedioIndicador.Promedio), N'') " +
                "FROM evl.vw_PromedioIndicador AS promedioIndicador " +
                "INNER JOIN evl.IndicadoresLogro AS indicador ON indicador.Id = promedioIndicador.IndicadorLogroId " +
                "WHERE promedioIndicador.MatriculaId = matricula.Id ORDER BY indicador.Orden " +
                "FOR XML PATH(''), TYPE).value('.', 'nvarchar(max)'), 1, 3, N'')), N'') AS IndicadoresLogro " +
                "FROM aca.Matriculas AS matricula " +
                "INNER JOIN aca.Estudiantes AS estudiante ON estudiante.Id = matricula.EstudianteId " +
                "INNER JOIN seg.Personas AS persona ON persona.Id = estudiante.PersonaId " +
                "INNER JOIN aca.Secciones AS seccion ON seccion.Id = matricula.SeccionId " +
                "INNER JOIN aca.Periodos AS periodo ON periodo.Id = seccion.PeriodoId " +
                "INNER JOIN aca.UnidadesDidacticas AS unidad ON unidad.Id = seccion.UnidadDidacticaId " +
                "INNER JOIN aca.ModulosFormativos AS modulo ON modulo.Id = unidad.ModuloFormativoId " +
                "INNER JOIN aca.Programas AS programa ON programa.Id = modulo.ProgramaId " +
                "LEFT JOIN evl.ResultadosUnidad AS resultado ON resultado.MatriculaId = matricula.Id " +
                "LEFT JOIN evl.vw_PromedioUnidad AS promedio ON promedio.MatriculaId = matricula.Id " +
                "LEFT JOIN asi.vw_PorcentajeInasistencia AS inasistencia ON inasistencia.MatriculaId = matricula.Id " +
                "OUTER APPLY (SELECT COUNT(*) AS Total FROM asi.Asistencias AS a " +
                "INNER JOIN asi.SesionesAsistencia AS sa ON sa.Id = a.SesionId " +
                "WHERE a.MatriculaId = matricula.Id AND a.Estado = 'Falta' AND sa.Anulada = 0 AND sa.EstadoRegistro = 'Cerrada') AS faltas " +
                "OUTER APPLY (SELECT TOP (1) personaDocente.Nombres + N' ' + personaDocente.Apellidos AS NombreCompleto " +
                "FROM aca.AsignacionesDocentes AS asignacion " +
                "INNER JOIN aca.Docentes AS docenteAsignado ON docenteAsignado.Id = asignacion.DocenteId " +
                "INNER JOIN seg.Personas AS personaDocente ON personaDocente.Id = docenteAsignado.PersonaId " +
                "WHERE asignacion.SeccionId = seccion.Id AND asignacion.FechaInicio <= periodo.FechaFin " +
                "AND (asignacion.FechaFin IS NULL OR asignacion.FechaFin >= periodo.FechaInicio) " +
                "ORDER BY asignacion.FechaInicio DESC) AS docente " +
                "WHERE matricula.SeccionId = @SeccionId AND matricula.Estado = 'Activa' " +
                "ORDER BY persona.Apellidos, persona.Nombres, estudiante.CodigoEstudiante";

            using (SqlConnection conexion = Conexion.Crear())
            using (SqlCommand comando = new SqlCommand(consulta, conexion))
            {
                comando.Parameters.Add("@SeccionId", SqlDbType.UniqueIdentifier).Value = seccionId;
                conexion.Open();

                using (SqlDataReader lector = comando.ExecuteReader())
                {
                    while (lector.Read())
                    {
                        string apellidos = LeerTexto(lector, "Apellidos");
                        string nombres = LeerTexto(lector, "Nombres");
                        string indicadores = LeerTexto(lector, "IndicadoresLogro");

                        registros.Add(new RegistroEvaluacion
                        {
                            CodigoUnidad = LeerTexto(lector, "UnidadCodigo"),
                            Unidad = LeerTexto(lector, "Unidad"),
                            Periodo = LeerTexto(lector, "Periodo"),
                            Seccion = LeerTexto(lector, "Seccion"),
                            Docente = LeerTexto(lector, "Docente"),
                            CodigoEstudiante = LeerTexto(lector, "CodigoEstudiante"),
                            NombreCompleto = (apellidos + " " + nombres).Trim(),
                            IndicadoresLogro = string.IsNullOrWhiteSpace(indicadores) ? "Sin indicadores configurados" : indicadores,
                            NotaFinal = LeerDecimal(lector, "NotaFinal"),
                            Faltas = LeerEntero(lector, "Faltas") ?? 0,
                            EstadoFinal = LeerTexto(lector, "EstadoFinal"),
                            AsistenciaDetalle = LeerTexto(lector, "AsistenciaDetalle"),
                            PorcentajeInasistencia = LeerDecimal(lector, "PorcentajeInasistencia"),
                            Promedio = LeerDecimal(lector, "Promedio"),
                            ProgramaEstudio = LeerTexto(lector, "ProgramaEstudio"),
                            ModuloCodigo = LeerTexto(lector, "ModuloCodigo"),
                            ModuloNombre = LeerTexto(lector, "ModuloNombre"),
                            Semestre = LeerEntero(lector, "Semestre"),
                            Creditos = LeerEntero(lector, "Creditos"),
                            HorasTotales = LeerEntero(lector, "HorasTotales")
                        });
                    }
                }
            }

            return registros;
        }

        private static string LeerTexto(SqlDataReader lector, params string[] nombres)
        {
            int indice = ObtenerOrdinal(lector, nombres);
            return indice < 0 || lector.IsDBNull(indice)
                ? string.Empty
                : Convert.ToString(lector.GetValue(indice));
        }

        private static decimal? LeerDecimal(SqlDataReader lector, params string[] nombres)
        {
            int indice = ObtenerOrdinal(lector, nombres);
            return indice < 0 || lector.IsDBNull(indice)
                ? (decimal?)null
                : Convert.ToDecimal(lector.GetValue(indice));
        }

        private static int? LeerEntero(SqlDataReader lector, params string[] nombres)
        {
            int indice = ObtenerOrdinal(lector, nombres);
            return indice < 0 || lector.IsDBNull(indice)
                ? (int?)null
                : Convert.ToInt32(lector.GetValue(indice));
        }

        private static int ObtenerOrdinal(SqlDataReader lector, string[] nombres)
        {
            for (int indice = 0; indice < lector.FieldCount; indice++)
            {
                for (int nombre = 0; nombre < nombres.Length; nombre++)
                {
                    if (string.Equals(lector.GetName(indice), nombres[nombre], StringComparison.OrdinalIgnoreCase))
                    {
                        return indice;
                    }
                }
            }

            return -1;
        }
    }
}

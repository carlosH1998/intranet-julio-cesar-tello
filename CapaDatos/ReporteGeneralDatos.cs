using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using CapaEntidad;

namespace CapaDatos
{
    public class ReporteGeneralDatos
    {
        public List<ReporteGeneral> ObtenerTodos(Guid usuarioId, string rol)
        {
            List<ReporteGeneral> reporte = new List<ReporteGeneral>();

            using (SqlConnection conexion = Conexion.Crear())
            using (SqlCommand comando = new SqlCommand("dbo.sp_ReporteGeneral", conexion))
            {
                comando.CommandType = CommandType.StoredProcedure;
                comando.Parameters.Add("@SoloActivos", SqlDbType.Bit).Value = true;
                comando.Parameters.Add("@UsuarioId", SqlDbType.UniqueIdentifier).Value = usuarioId;
                comando.Parameters.Add("@Rol", SqlDbType.NVarChar, 50).Value = rol;

                conexion.Open();

                using (SqlDataReader lector = comando.ExecuteReader())
                {
                    while (lector.Read())
                    {
                        reporte.Add(new ReporteGeneral
                        {
                            // Leer por nombre para que la adición de columnas a la vista
                            // no desplace silenciosamente los valores (hallazgo auditoría #2)
                            MatriculaId      = lector.GetGuid(lector.GetOrdinal("MatriculaId")),
                            CodigoEstudiante = lector.GetString(lector.GetOrdinal("CodigoEstudiante")),
                            Nombres          = lector.GetString(lector.GetOrdinal("Nombres")),
                            Apellidos        = lector.GetString(lector.GetOrdinal("Apellidos")),
                            UnidadCodigo     = lector.GetString(lector.GetOrdinal("UnidadCodigo")),
                            Unidad           = lector.GetString(lector.GetOrdinal("Unidad")),
                            NotaFinal        = lector.IsDBNull(lector.GetOrdinal("NotaFinal"))
                                                   ? (decimal?)null
                                                   : lector.GetDecimal(lector.GetOrdinal("NotaFinal")),
                            Faltas           = lector.IsDBNull(lector.GetOrdinal("Faltas"))
                                                   ? (int?)null
                                                   : lector.GetInt32(lector.GetOrdinal("Faltas")),
                            EstadoFinal      = lector.GetString(lector.GetOrdinal("EstadoFinal")),
                            ProgramaEstudio  = LeerTexto(lector, "ProgramaEstudio", "Programa", "NombrePrograma"),
                            ModuloCodigo     = LeerTexto(lector, "ModuloCodigo",    "CodigoModulo"),
                            ModuloNombre     = LeerTexto(lector, "ModuloNombre",    "NombreModulo"),
                            Semestre         = LeerEntero(lector, "Semestre"),
                            Creditos         = LeerEntero(lector, "Creditos"),
                            HorasTotales     = LeerEntero(lector, "HorasTotales"),
                            Docente          = LeerTexto(lector, "Docente"),
                            Seccion          = LeerTexto(lector, "Seccion"),
                            Periodo          = LeerTexto(lector, "Periodo"),
                            AsistenciaDetalle       = LeerTexto(lector, "AsistenciaDetalle"),
                            PorcentajeInasistencia  = LeerDecimal(lector, "PorcentajeInasistencia"),
                            Promedio                = LeerDecimal(lector, "Promedio"),
                            IndicadoresLogro        = LeerTexto(lector, "IndicadoresLogro")
                        });
                    }
                }
            }

            return reporte;
        }

        private static string LeerTexto(SqlDataReader lector, params string[] nombres)
        {
            int indice = ObtenerOrdinal(lector, nombres);
            return indice < 0 || lector.IsDBNull(indice)
                ? string.Empty
                : Convert.ToString(lector.GetValue(indice));
        }

        private static int? LeerEntero(SqlDataReader lector, params string[] nombres)
        {
            int indice = ObtenerOrdinal(lector, nombres);
            return indice < 0 || lector.IsDBNull(indice)
                ? (int?)null
                : Convert.ToInt32(lector.GetValue(indice));
        }

        private static decimal? LeerDecimal(SqlDataReader lector, params string[] nombres)
        {
            int indice = ObtenerOrdinal(lector, nombres);
            return indice < 0 || lector.IsDBNull(indice)
                ? (decimal?)null
                : Convert.ToDecimal(lector.GetValue(indice));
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

        public string ObtenerCodigoEstudiante(Guid usuarioId)
        {
            using (SqlConnection conexion = Conexion.Crear())
            using (SqlCommand comando = new SqlCommand(
                "SELECT e.CodigoEstudiante " +
                "FROM seg.Usuarios u " +
                "INNER JOIN aca.Estudiantes e ON e.PersonaId = u.PersonaId " +
                "WHERE u.Id = @UsuarioId", conexion))
            {
                comando.Parameters.Add("@UsuarioId", SqlDbType.UniqueIdentifier).Value = usuarioId;

                conexion.Open();

                object resultado = comando.ExecuteScalar();
                if (resultado == null || resultado == DBNull.Value)
                {
                    return null;
                }

                return Convert.ToString(resultado);
            }
        }
    }
}

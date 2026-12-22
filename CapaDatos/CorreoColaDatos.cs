using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;

namespace CapaDatos
{
    public sealed class CorreoPendiente
    {
        public Guid Id { get; set; }
        public string Destinatario { get; set; }
        public string Asunto { get; set; }
        public string Cuerpo { get; set; }
        public byte Intentos { get; set; }
    }

    public class CorreoColaDatos
    {
        private const int LongitudMaxError = 500;

        public List<CorreoPendiente> ReclamarPendientes(int cantidad)
        {
            List<CorreoPendiente> mensajes = new List<CorreoPendiente>();
            if (cantidad <= 0)
            {
                return mensajes;
            }

            const string sql = @";WITH Pendientes AS
                (
                    SELECT TOP (@Cantidad) Id, Destinatario, Asunto, Cuerpo, Intentos, ProximoIntentoUtc
                    FROM sis.ColaCorreos WITH (UPDLOCK, READPAST, ROWLOCK)
                    WHERE Estado = 'Pendiente' AND ProximoIntentoUtc <= SYSUTCDATETIME()
                    ORDER BY ProximoIntentoUtc, CreadaUtc
                )
                UPDATE Pendientes
                SET ProximoIntentoUtc = DATEADD(MINUTE, 1, SYSUTCDATETIME())
                OUTPUT inserted.Id, inserted.Destinatario, inserted.Asunto, inserted.Cuerpo, inserted.Intentos;";

            using (SqlConnection conexion = Conexion.Crear())
            using (SqlCommand comando = new SqlCommand(sql, conexion))
            {
                comando.Parameters.Add("@Cantidad", SqlDbType.Int).Value = cantidad;
                conexion.Open();
                using (SqlDataReader lector = comando.ExecuteReader())
                {
                    while (lector.Read())
                    {
                        mensajes.Add(new CorreoPendiente
                        {
                            Id = lector.GetGuid(0),
                            Destinatario = lector.GetString(1),
                            Asunto = lector.GetString(2),
                            Cuerpo = lector.GetString(3),
                            Intentos = lector.GetByte(4)
                        });
                    }
                }
            }

            return mensajes;
        }

        public void MarcarEnviado(Guid id)
        {
            ActualizarEstado(id, true, null, 0, 0);
        }

        public void MarcarFallo(Guid id, string error, int reintentosMax, int esperaMinutos)
        {
            ActualizarEstado(id, false, error, reintentosMax, esperaMinutos);
        }

        private static void ActualizarEstado(Guid id, bool enviado, string error, int reintentosMax, int esperaMinutos)
        {
            const string sql = @"UPDATE sis.ColaCorreos
                SET Intentos = CASE WHEN @Enviado = 1 THEN Intentos ELSE CASE WHEN Intentos < 255 THEN Intentos + 1 ELSE 255 END END,
                    Estado = CASE WHEN @Enviado = 1 THEN 'Enviado'
                                  WHEN Intentos + 1 >= @ReintentosMax THEN 'Fallido' ELSE 'Pendiente' END,
                    ProximoIntentoUtc = CASE WHEN @Enviado = 1 THEN ProximoIntentoUtc ELSE DATEADD(MINUTE, @EsperaMinutos, SYSUTCDATETIME()) END,
                    UltimoError = CASE WHEN @Enviado = 1 THEN NULL ELSE @Error END,
                    EnviadoUtc = CASE WHEN @Enviado = 1 THEN SYSUTCDATETIME() ELSE EnviadoUtc END
                WHERE Id = @Id;";

            string errorRecortado = error;
            if (errorRecortado != null && errorRecortado.Length > LongitudMaxError)
            {
                errorRecortado = errorRecortado.Substring(0, LongitudMaxError);
            }

            using (SqlConnection conexion = Conexion.Crear())
            using (SqlCommand comando = new SqlCommand(sql, conexion))
            {
                comando.Parameters.Add("@Enviado", SqlDbType.Bit).Value = enviado;
                comando.Parameters.Add("@ReintentosMax", SqlDbType.Int).Value = reintentosMax;
                comando.Parameters.Add("@EsperaMinutos", SqlDbType.Int).Value = esperaMinutos;
                comando.Parameters.Add("@Error", SqlDbType.NVarChar, LongitudMaxError).Value = errorRecortado == null ? (object)DBNull.Value : errorRecortado;
                comando.Parameters.Add("@Id", SqlDbType.UniqueIdentifier).Value = id;
                conexion.Open();
                comando.ExecuteNonQuery();
            }
        }
    }
}
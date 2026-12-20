using System;
using System.Data;
using System.Data.SqlClient;
using CapaEntidad;

namespace CapaDatos
{
    public class LoginDatos
    {
        public CredencialesUsuario ObtenerCredenciales(string usuario, string rol)
        {
            using (SqlConnection conexion = Conexion.Crear())
            using (SqlCommand comando = new SqlCommand("dbo.sp_Login", conexion))
            {
                comando.CommandType = CommandType.StoredProcedure;
                comando.Parameters.Add("@NombreUsuario", SqlDbType.VarChar, 20).Value = usuario;
                comando.Parameters.Add("@Rol", SqlDbType.NVarChar, 100).Value = rol;

                conexion.Open();

                using (SqlDataReader lector = comando.ExecuteReader())
                {
                    if (!lector.Read())
                    {
                        return null;
                    }

                    return new CredencialesUsuario
                    {
                        UsuarioId = lector.GetGuid(0),
                        NumeroDocumento = lector.GetString(1),
                        Nombres = lector.GetString(2),
                        Apellidos = lector.GetString(3),
                        Rol = lector.GetString(4),
                        PasswordHash = (byte[])lector[5],
                        PasswordSalt = (byte[])lector[6],
                        PasswordAlgoritmo = lector.GetString(7),
                        PasswordIteraciones = lector.GetInt32(8),
                        BloqueadoHastaUtc = lector.IsDBNull(9) ? (DateTime?)null : lector.GetDateTime(9),
                        RequiereCambioPassword = lector.GetBoolean(10)
                    };
                }
            }
        }

        public void RegistrarResultadoLogin(string usuario, bool autenticado)
        {
            using (SqlConnection conexion = Conexion.Crear())
            using (SqlCommand comando = new SqlCommand("seg.usp_RegistrarResultadoLogin", conexion))
            {
                comando.CommandType = CommandType.StoredProcedure;
                comando.Parameters.Add("@NombreUsuario", SqlDbType.VarChar, 20).Value = usuario;
                comando.Parameters.Add("@Autenticado", SqlDbType.Bit).Value = autenticado;

                conexion.Open();
                comando.ExecuteNonQuery();
            }
        }

        public bool ActualizarCredenciales(CredencialesUsuario credenciales, byte[] hashAnterior, byte[] hashNuevo, byte[] salNueva, int iteraciones)
        {
            using (SqlConnection conexion = Conexion.Crear())
            using (SqlCommand comando = new SqlCommand("seg.usp_ActualizarCredenciales", conexion))
            {
                comando.CommandType = CommandType.StoredProcedure;
                comando.Parameters.Add("@UsuarioId", SqlDbType.UniqueIdentifier).Value = credenciales.UsuarioId;
                comando.Parameters.Add("@HashAnterior", SqlDbType.VarBinary, 64).Value = hashAnterior;
                comando.Parameters.Add("@PasswordHash", SqlDbType.VarBinary, 64).Value = hashNuevo;
                comando.Parameters.Add("@PasswordSalt", SqlDbType.VarBinary, 64).Value = salNueva;
                comando.Parameters.Add("@PasswordAlgoritmo", SqlDbType.VarChar, 30).Value = "PBKDF2-HMAC-SHA256";
                comando.Parameters.Add("@PasswordIteraciones", SqlDbType.Int).Value = iteraciones;
                SqlParameter actualizado = comando.Parameters.Add("@Actualizado", SqlDbType.Bit);
                actualizado.Direction = ParameterDirection.Output;

                conexion.Open();
                comando.ExecuteNonQuery();
                return (bool)actualizado.Value;
            }
        }
    }
}

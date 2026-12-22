using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using CapaEntidad;

namespace CapaDatos
{
    public class SeguridadAccesoDatos
    {
        public DateTime? ObtenerBloqueoActivo(string codigo)
        {
            using (SqlConnection conexion = Conexion.Crear())
            using (SqlCommand comando = new SqlCommand("SELECT u.BloqueadoHastaUtc FROM seg.Usuarios u INNER JOIN seg.Personas p ON p.Id=u.PersonaId WHERE u.CodigoInstitucional=@Codigo AND u.EstaActivo=1 AND p.EstaActivo=1", conexion))
            {
                comando.Parameters.Add("@Codigo", SqlDbType.VarChar, 20).Value = codigo;
                conexion.Open();
                object resultado = comando.ExecuteScalar();
                return resultado == null || resultado == DBNull.Value ? (DateTime?)null : Convert.ToDateTime(resultado);
            }
        }

        public void RegistrarEvento(Guid? usuarioId, string codigo, string resultado, string equipo)
        {
            using (SqlConnection conexion = Conexion.Crear())
            using (SqlCommand comando = new SqlCommand("seg.usp_RegistrarEventoAcceso", conexion))
            {
                comando.CommandType = CommandType.StoredProcedure;
                comando.Parameters.Add("@UsuarioId", SqlDbType.UniqueIdentifier).Value = usuarioId.HasValue ? (object)usuarioId.Value : DBNull.Value;
                comando.Parameters.Add("@CodigoIntentado", SqlDbType.VarChar, 20).Value = string.IsNullOrWhiteSpace(codigo) ? (object)DBNull.Value : codigo;
                comando.Parameters.Add("@Resultado", SqlDbType.VarChar, 15).Value = resultado;
                comando.Parameters.Add("@NombreEquipo", SqlDbType.NVarChar, 100).Value = equipo;
                conexion.Open();
                comando.ExecuteNonQuery();
            }
        }

        public Guid CrearSesion(Guid usuarioId, byte[] tokenHash, string equipo, out DateTime expiraUtc)
        {
            using (SqlConnection conexion = Conexion.Crear())
            using (SqlCommand comando = new SqlCommand("seg.usp_CrearSesion", conexion))
            {
                comando.CommandType = CommandType.StoredProcedure;
                comando.Parameters.Add("@UsuarioId", SqlDbType.UniqueIdentifier).Value = usuarioId;
                comando.Parameters.Add("@TokenHash", SqlDbType.Binary, 32).Value = tokenHash;
                comando.Parameters.Add("@NombreEquipo", SqlDbType.NVarChar, 100).Value = equipo;
                SqlParameter id = comando.Parameters.Add("@SesionId", SqlDbType.UniqueIdentifier);
                id.Direction = ParameterDirection.Output;
                SqlParameter expira = comando.Parameters.Add("@ExpiraUtc", SqlDbType.DateTime2);
                expira.Scale = 3;
                expira.Direction = ParameterDirection.Output;
                conexion.Open();
                comando.ExecuteNonQuery();
                expiraUtc = (DateTime)expira.Value;
                return (Guid)id.Value;
            }
        }

        public List<string> ObtenerPermisos(Guid usuarioId, string rol)
        {
            List<string> permisos = new List<string>();
            const string sql = @"SELECT DISTINCT p.Clave
                FROM seg.UsuariosRoles ur
                INNER JOIN seg.Roles r ON r.Id=ur.RolId
                INNER JOIN seg.RolesPermisos rp ON rp.RolId=r.Id
                INNER JOIN seg.Permisos p ON p.Id=rp.PermisoId
                WHERE ur.UsuarioId=@UsuarioId AND r.Nombre=@Rol ORDER BY p.Clave;";
            using (SqlConnection conexion = Conexion.Crear())
            using (SqlCommand comando = new SqlCommand(sql, conexion))
            {
                comando.Parameters.Add("@UsuarioId", SqlDbType.UniqueIdentifier).Value = usuarioId;
                comando.Parameters.Add("@Rol", SqlDbType.NVarChar, 100).Value = rol;
                conexion.Open();
                using (SqlDataReader lector = comando.ExecuteReader())
                {
                    while (lector.Read())
                    {
                        permisos.Add(lector.GetString(0));
                    }
                }
            }
            return permisos;
        }

        public CuentaRecuperacion BuscarUsuarioPorIdentificador(string identificador)
        {
            using (SqlConnection conexion = Conexion.Crear())
            using (SqlCommand comando = new SqlCommand("seg.usp_BuscarUsuarioPorIdentificador", conexion))
            {
                comando.CommandType = CommandType.StoredProcedure;
                comando.Parameters.Add("@Identificador", SqlDbType.NVarChar, 300).Value = identificador;
                conexion.Open();
                using (SqlDataReader lector = comando.ExecuteReader())
                {
                    if (!lector.Read()) return null;
                    return new CuentaRecuperacion
                    {
                        UsuarioId = lector.GetGuid(0),
                        CodigoInstitucional = lector.GetString(1),
                        Correo = lector.IsDBNull(2) ? null : lector.GetString(2),
                        Nombres = lector.GetString(3),
                        Apellidos = lector.GetString(4)
                    };
                }
            }
        }

        public Guid? CrearTokenRecuperacion(Guid usuarioId, byte[] hash, byte[] salt)
        {
            using (SqlConnection conexion = Conexion.Crear())
            using (SqlCommand comando = new SqlCommand("seg.usp_CrearTokenRecuperacion", conexion))
            {
                comando.CommandType = CommandType.StoredProcedure;
                comando.Parameters.Add("@UsuarioId", SqlDbType.UniqueIdentifier).Value = usuarioId;
                comando.Parameters.Add("@TokenHash", SqlDbType.Binary, 32).Value = hash;
                comando.Parameters.Add("@TokenSalt", SqlDbType.Binary, 32).Value = salt;
                SqlParameter tokenId = comando.Parameters.Add("@TokenId", SqlDbType.UniqueIdentifier);
                tokenId.Direction = ParameterDirection.Output;
                SqlParameter permitido = comando.Parameters.Add("@Permitido", SqlDbType.Bit);
                permitido.Direction = ParameterDirection.Output;
                conexion.Open();
                comando.ExecuteNonQuery();
                return (bool)permitido.Value ? (Guid?)tokenId.Value : null;
            }
        }

        public TokenRecuperacion ObtenerTokenRecuperacion(Guid tokenId)
        {
            using (SqlConnection conexion = Conexion.Crear())
            using (SqlCommand comando = new SqlCommand("seg.usp_ObtenerTokenRecuperacion", conexion))
            {
                comando.CommandType = CommandType.StoredProcedure;
                comando.Parameters.Add("@TokenId", SqlDbType.UniqueIdentifier).Value = tokenId;
                conexion.Open();
                using (SqlDataReader lector = comando.ExecuteReader())
                {
                    if (!lector.Read()) return null;
                    return new TokenRecuperacion
                    {
                        UsuarioId = lector.GetGuid(0),
                        Hash = (byte[])lector[1],
                        Salt = (byte[])lector[2],
                        ExpiraUtc = lector.GetDateTime(3),
                        Intentos = lector.GetByte(4),
                        VerificadoUtc = lector.IsDBNull(5) ? (DateTime?)null : lector.GetDateTime(5),
                        UsadoUtc = lector.IsDBNull(6) ? (DateTime?)null : lector.GetDateTime(6)
                    };
                }
            }
        }

        public bool RegistrarVerificacionToken(Guid tokenId, bool coincide)
        {
            using (SqlConnection conexion = Conexion.Crear())
            using (SqlCommand comando = new SqlCommand("seg.usp_VerificarTokenRecuperacion", conexion))
            {
                comando.CommandType = CommandType.StoredProcedure;
                comando.Parameters.Add("@TokenId", SqlDbType.UniqueIdentifier).Value = tokenId;
                comando.Parameters.Add("@Coincide", SqlDbType.Bit).Value = coincide;
                SqlParameter verificado = comando.Parameters.Add("@Verificado", SqlDbType.Bit);
                verificado.Direction = ParameterDirection.Output;
                conexion.Open();
                comando.ExecuteNonQuery();
                return (bool)verificado.Value;
            }
        }

        public void CambiarPassword(Guid usuarioId, byte[] hash, byte[] salt, int iteraciones, Guid? tokenId, string equipo)
        {
            using (SqlConnection conexion = Conexion.Crear())
            using (SqlCommand comando = new SqlCommand("seg.usp_CambiarPassword", conexion))
            {
                comando.CommandType = CommandType.StoredProcedure;
                comando.Parameters.Add("@UsuarioId", SqlDbType.UniqueIdentifier).Value = usuarioId;
                comando.Parameters.Add("@PasswordHash", SqlDbType.VarBinary, 64).Value = hash;
                comando.Parameters.Add("@PasswordSalt", SqlDbType.VarBinary, 64).Value = salt;
                comando.Parameters.Add("@PasswordAlgoritmo", SqlDbType.VarChar, 30).Value = "PBKDF2-HMAC-SHA256";
                comando.Parameters.Add("@PasswordIteraciones", SqlDbType.Int).Value = iteraciones;
                comando.Parameters.Add("@TokenId", SqlDbType.UniqueIdentifier).Value = tokenId.HasValue ? (object)tokenId.Value : DBNull.Value;
                comando.Parameters.Add("@NombreEquipo", SqlDbType.NVarChar, 100).Value = equipo;
                conexion.Open();
                comando.ExecuteNonQuery();
            }
        }

        public void EncolarCorreo(string destinatario, string asunto, string cuerpo)
        {
            using (SqlConnection conexion = Conexion.Crear())
            using (SqlCommand comando = new SqlCommand("seg.usp_EncolarCorreo", conexion))
            {
                comando.CommandType = CommandType.StoredProcedure;
                comando.Parameters.Add("@Destinatario", SqlDbType.NVarChar, 300).Value = destinatario;
                comando.Parameters.Add("@Asunto", SqlDbType.NVarChar, 200).Value = asunto;
                comando.Parameters.Add("@Cuerpo", SqlDbType.NVarChar, -1).Value = cuerpo;
                conexion.Open();
                comando.ExecuteNonQuery();
            }
        }

        public string ObtenerPolitica(string clave)
        {
            const string sql = @"SELECT TOP (1) Valor FROM sis.Politicas
                WHERE Clave=@Clave AND VigenteDesde<=SYSUTCDATETIME()
                ORDER BY VigenteDesde DESC, FechaCreacionUtc DESC;";
            using (SqlConnection conexion = Conexion.Crear())
            using (SqlCommand comando = new SqlCommand(sql, conexion))
            {
                comando.Parameters.Add("@Clave", SqlDbType.VarChar, 60).Value = clave;
                conexion.Open();
                object valor = comando.ExecuteScalar();
                return valor == null || valor == DBNull.Value ? null : Convert.ToString(valor);
            }
        }

        public DateTime ObtenerVigenciaSesion(Guid sesionId)
        {
            using (SqlConnection conexion = Conexion.Crear())
            using (SqlCommand comando = new SqlCommand("SELECT ExpiraUtc FROM seg.Sesiones WHERE Id=@SesionId", conexion))
            {
                comando.Parameters.Add("@SesionId", SqlDbType.UniqueIdentifier).Value = sesionId;
                conexion.Open();
                object valor = comando.ExecuteScalar();
                return valor == null || valor == DBNull.Value ? DateTime.UtcNow : Convert.ToDateTime(valor);
            }
        }

        public void CerrarSesion(Guid sesionId, Guid usuarioId, string codigo, string equipo)
        {
            using (SqlConnection conexion = Conexion.Crear())
            using (SqlCommand comando = new SqlCommand("UPDATE seg.Sesiones SET RevocadaUtc=SYSUTCDATETIME() WHERE Id=@SesionId AND UsuarioId=@UsuarioId AND RevocadaUtc IS NULL", conexion))
            {
                comando.Parameters.Add("@SesionId", SqlDbType.UniqueIdentifier).Value = sesionId;
                comando.Parameters.Add("@UsuarioId", SqlDbType.UniqueIdentifier).Value = usuarioId;
                conexion.Open();
                comando.ExecuteNonQuery();
            }
            RegistrarEvento(usuarioId, codigo, "CierreSesion", equipo);
        }
    }
}

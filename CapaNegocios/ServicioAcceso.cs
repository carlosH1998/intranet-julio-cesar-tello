using System;
using System.Collections.Generic;
using System.Globalization;
using System.Security.Cryptography;
using System.Text;
using System.Threading.Tasks;
using CapaDatos;
using CapaEntidad;

namespace CapaNegocios
{
    public sealed class ServicioAcceso
    {
        private const string MensajeGenericoRecuperacion = "Si los datos coinciden con una cuenta activa con correo registrado, hemos enviado un código de verificación.";
        private const string MensajeGenericoUsuario = "Si el correo coincide con una cuenta activa, enviaremos el usuario institucional registrado.";
        private readonly LoginDatos loginDatos = new LoginDatos();
        private readonly SeguridadAccesoDatos seguridadDatos = new SeguridadAccesoDatos();
        private readonly CorreoDespachador correoDespachador = new CorreoDespachador();

        public Task<ResultadoLogin> AutenticarAsync(string codigo, string contrasena, string rol)
        {
            return Task.Run(() => Autenticar(codigo, contrasena, rol));
        }

        private ResultadoLogin Autenticar(string codigo, string contrasena, string rol)
        {
            if (string.IsNullOrWhiteSpace(codigo) || codigo.Trim().Length > 20 || string.IsNullOrEmpty(contrasena) || contrasena.Length > 200 || string.IsNullOrWhiteSpace(rol))
                return new ResultadoLogin { Mensaje = "Ingrese usuario, contraseña y rol." };

            string codigoNormalizado = codigo.Trim();
            DateTime? bloqueoPrevio = seguridadDatos.ObtenerBloqueoActivo(codigoNormalizado);
            if (bloqueoPrevio.HasValue && bloqueoPrevio.Value > DateTime.UtcNow)
            {
                CuentaRecuperacion cuentaBloqueada = seguridadDatos.BuscarUsuarioPorIdentificador(codigoNormalizado);
                seguridadDatos.RegistrarEvento(cuentaBloqueada == null ? (Guid?)null : cuentaBloqueada.UsuarioId,
                    codigoNormalizado, "Bloqueado", Environment.MachineName);
                return ResultadoFallido(bloqueoPrevio);
            }

            CredencialesUsuario credenciales = loginDatos.ObtenerCredenciales(codigoNormalizado, rol);
            if (credenciales == null)
            {
                PasswordHasher.PerformDummyVerification(contrasena);
                loginDatos.RegistrarResultadoLogin(codigoNormalizado, false);
                DateTime? bloqueoPorCodigo = seguridadDatos.ObtenerBloqueoActivo(codigoNormalizado);
                CuentaRecuperacion cuentaIntentada = seguridadDatos.BuscarUsuarioPorIdentificador(codigoNormalizado);
                seguridadDatos.RegistrarEvento(cuentaIntentada == null ? (Guid?)null : cuentaIntentada.UsuarioId, codigoNormalizado,
                    bloqueoPorCodigo.HasValue && bloqueoPorCodigo.Value > DateTime.UtcNow ? "Bloqueado" : "Fallo", Environment.MachineName);
                return ResultadoFallido(bloqueoPorCodigo);
            }

            try
            {
                if (credenciales.BloqueadoHastaUtc.HasValue && credenciales.BloqueadoHastaUtc.Value > DateTime.UtcNow)
                {
                    seguridadDatos.RegistrarEvento(credenciales.UsuarioId, codigo.Trim(), "Bloqueado", Environment.MachineName);
                    return ResultadoFallido(credenciales.BloqueadoHastaUtc);
                }

                int iteracionesPolitica = ObtenerIteracionesPbkdf2();
                bool autenticado = PasswordHasher.Verify(contrasena, credenciales.PasswordHash, credenciales.PasswordSalt,
                    credenciales.PasswordAlgoritmo, credenciales.PasswordIteraciones);
                if (!autenticado)
                {
                    int iteracionesDummy = iteracionesPolitica;
                    if (string.Equals(credenciales.PasswordAlgoritmo, PasswordHasher.CurrentAlgorithm, StringComparison.Ordinal)
                        && credenciales.PasswordIteraciones >= 100000 && credenciales.PasswordIteraciones <= 2000000)
                        iteracionesDummy = Math.Max(0, iteracionesPolitica - credenciales.PasswordIteraciones);
                    if (iteracionesDummy > 0) PasswordHasher.PerformDummyVerification(contrasena, iteracionesDummy);
                    loginDatos.RegistrarResultadoLogin(codigo.Trim(), false);
                    DateTime? bloqueo = seguridadDatos.ObtenerBloqueoActivo(codigo.Trim());
                    seguridadDatos.RegistrarEvento(credenciales.UsuarioId, codigo.Trim(),
                        bloqueo.HasValue && bloqueo.Value > DateTime.UtcNow ? "Bloqueado" : "Fallo", Environment.MachineName);
                    return ResultadoFallido(bloqueo);
                }

                if (PasswordHasher.NeedsUpgrade(credenciales.PasswordAlgoritmo, credenciales.PasswordIteraciones, iteracionesPolitica))
                {
                    byte[] saltNuevo = PasswordHasher.CreateSalt();
                    byte[] hashNuevo = PasswordHasher.Derive(contrasena, saltNuevo, iteracionesPolitica);
                    try
                    {
                        if (!loginDatos.ActualizarCredenciales(credenciales, credenciales.PasswordHash, hashNuevo, saltNuevo, iteracionesPolitica))
                            return new ResultadoLogin { Mensaje = "No se pudo actualizar la seguridad de la cuenta. Inténtelo nuevamente." };
                    }
                    finally
                    {
                        Array.Clear(hashNuevo, 0, hashNuevo.Length);
                        Array.Clear(saltNuevo, 0, saltNuevo.Length);
                    }
                }

                loginDatos.RegistrarResultadoLogin(codigo.Trim(), true);
                seguridadDatos.RegistrarEvento(credenciales.UsuarioId, codigo.Trim(), "Exito", Environment.MachineName);
                return new ResultadoLogin
                {
                    Usuario = new UsuarioSesion
                    {
                        UsuarioId = credenciales.UsuarioId,
                        NumeroDocumento = credenciales.NumeroDocumento,
                        CodigoInstitucional = codigoNormalizado,
                        Nombres = credenciales.Nombres,
                        Apellidos = credenciales.Apellidos,
                        Rol = credenciales.Rol,
                        RequiereCambioPassword = credenciales.RequiereCambioPassword
                    }
                };
            }
            finally
            {
                if (credenciales.PasswordHash != null) Array.Clear(credenciales.PasswordHash, 0, credenciales.PasswordHash.Length);
                if (credenciales.PasswordSalt != null) Array.Clear(credenciales.PasswordSalt, 0, credenciales.PasswordSalt.Length);
            }
        }

        private static ResultadoLogin ResultadoFallido(DateTime? bloqueo)
        {
            if (!bloqueo.HasValue || bloqueo.Value <= DateTime.UtcNow)
                return new ResultadoLogin { Mensaje = "Usuario, contraseña o rol incorrectos." };
            int minutos = Math.Max(1, (int)Math.Ceiling((bloqueo.Value - DateTime.UtcNow).TotalMinutes));
            return new ResultadoLogin
            {
                Bloqueado = true,
                MinutosRestantes = minutos,
                Mensaje = "La cuenta está bloqueada. Intente nuevamente en " + minutos.ToString(CultureInfo.InvariantCulture) + " minuto(s)."
            };
        }

        public Task<bool> CompletarInicioSesionAsync(UsuarioSesion usuario)
        {
            return Task.Run(() => CompletarInicioSesion(usuario));
        }

        private bool CompletarInicioSesion(UsuarioSesion usuario)
        {
            if (usuario == null || usuario.RequiereCambioPassword) return false;
            byte[] token = new byte[32];
            byte[] hash = null;
            using (RandomNumberGenerator random = RandomNumberGenerator.Create()) random.GetBytes(token);
            try
            {
                using (SHA256 sha256 = SHA256.Create()) hash = sha256.ComputeHash(token);
                usuario.Permisos = new HashSet<string>(seguridadDatos.ObtenerPermisos(usuario.UsuarioId, usuario.Rol), StringComparer.OrdinalIgnoreCase);
                DateTime expiraUtc;
                usuario.SesionId = seguridadDatos.CrearSesion(usuario.UsuarioId, hash, Environment.MachineName, out expiraUtc);
                usuario.TokenSesion = Convert.ToBase64String(token);
                usuario.ExpiraUtc = expiraUtc;
                return true;
            }
            finally
            {
                Array.Clear(token, 0, token.Length);
                if (hash != null) Array.Clear(hash, 0, hash.Length);
            }
        }

        public Task CerrarSesionAsync(UsuarioSesion usuario)
        {
            return Task.Run(() =>
            {
                if (usuario != null && usuario.SesionId.HasValue)
                {
                    seguridadDatos.CerrarSesion(usuario.SesionId.Value, usuario.UsuarioId, usuario.CodigoInstitucional, Environment.MachineName);
                    usuario.TokenSesion = null;
                }
            });
        }

        public Task<bool> CambiarPasswordObligatorioAsync(UsuarioSesion usuario, string nuevaPassword)
        {
            return Task.Run(() => CambiarPassword(usuario == null ? Guid.Empty : usuario.UsuarioId, nuevaPassword, null));
        }

        public Task<bool> CambiarPasswordRecuperadoAsync(Guid tokenId, string nuevaPassword)
        {
            return Task.Run(() =>
            {
                TokenRecuperacion token = seguridadDatos.ObtenerTokenRecuperacion(tokenId);
                if (token == null || token.UsadoUtc.HasValue || !token.VerificadoUtc.HasValue || token.ExpiraUtc <= DateTime.UtcNow)
                    return false;
                return CambiarPassword(token.UsuarioId, nuevaPassword, tokenId);
            });
        }

        private bool CambiarPassword(Guid usuarioId, string nuevaPassword, Guid? tokenId)
        {
            if (usuarioId == Guid.Empty || !EsPasswordValida(nuevaPassword)) return false;
            int iteraciones = ObtenerIteracionesPbkdf2();
            byte[] salt = PasswordHasher.CreateSalt();
            byte[] hash = PasswordHasher.Derive(nuevaPassword, salt, iteraciones);
            try
            {
                seguridadDatos.CambiarPassword(usuarioId, hash, salt, iteraciones, tokenId, Environment.MachineName);
                return true;
            }
            finally
            {
                Array.Clear(hash, 0, hash.Length);
                Array.Clear(salt, 0, salt.Length);
            }
        }

        private int ObtenerIteracionesPbkdf2()
        {
            int iteraciones;
            string valor = seguridadDatos.ObtenerPolitica("Seguridad_PbkdfIteraciones");
            if (!int.TryParse(valor, NumberStyles.Integer, CultureInfo.InvariantCulture, out iteraciones)
                || iteraciones < PasswordHasher.CurrentIterations || iteraciones > 2000000)
                throw new InvalidOperationException("La política PBKDF2 del instituto no está configurada dentro del rango seguro.");
            return iteraciones;
        }

        public bool EsPasswordValida(string password)
        {
            if (string.IsNullOrEmpty(password)) return false;
            int longitudMinima = ObtenerLongitudMinimaPassword();
            bool mayuscula = false;
            bool minuscula = false;
            bool numero = false;
            bool simbolo = false;
            foreach (char caracter in password)
            {
                mayuscula |= char.IsUpper(caracter);
                minuscula |= char.IsLower(caracter);
                numero |= char.IsDigit(caracter);
                simbolo |= !char.IsLetterOrDigit(caracter) && !char.IsWhiteSpace(caracter);
            }
            return password.Length >= longitudMinima && password.Length <= 200 && mayuscula && minuscula && numero && simbolo;
        }

        public int ObtenerLongitudMinimaPassword()
        {
            int longitud;
            if (!int.TryParse(seguridadDatos.ObtenerPolitica("Seguridad_PasswordMinLongitud"), NumberStyles.Integer, CultureInfo.InvariantCulture, out longitud)
                || longitud < 10 || longitud > 200)
                throw new InvalidOperationException("La política de longitud mínima de contraseña no es válida.");
            return longitud;
        }

        public Task<int> ObtenerLongitudMinimaPasswordAsync()
        {
            return Task.Run(() => ObtenerLongitudMinimaPassword());
        }

        public Task<bool> EsPasswordValidaAsync(string password)
        {
            return Task.Run(() => EsPasswordValida(password));
        }

        public Task<string> ObtenerInstitucionNombreAsync()
        {
            return Task.Run(() => seguridadDatos.ObtenerPolitica("Institucion_Nombre"));
        }

        public Task<string> ObtenerContactoSoporteAsync()
        {
            return Task.Run(() => ObtenerContactoSoporte());
        }

        public Task<int> DespacharCorreosAsync()
        {
            return correoDespachador.ProcesarPendientesAsync(seguridadDatos);
        }

        public Task<Guid?> SolicitarCodigoRecuperacionAsync(string identificador)
        {
            return Task.Run(() =>
            {
                if (string.IsNullOrWhiteSpace(identificador) || identificador.Trim().Length > 300) return (Guid?)null;
                CuentaRecuperacion cuenta = seguridadDatos.BuscarUsuarioPorIdentificador(identificador.Trim());
                if (cuenta == null || string.IsNullOrWhiteSpace(cuenta.Correo)) return (Guid?)null;
                string codigo = GenerarCodigoOtp();
                byte[] salt = PasswordHasher.CreateSalt();
                byte[] hash = HashOtp(codigo, salt);
                try
                {
                    Guid? tokenId = seguridadDatos.CrearTokenRecuperacion(cuenta.UsuarioId, hash, salt);
                    if (tokenId.HasValue)
                    {
                        seguridadDatos.EncolarCorreo(cuenta.Correo, "Código para recuperar su acceso", "Su código de verificación es: " + codigo + Environment.NewLine +
                            "Vence en 15 minutos. Si no solicitó este código, ignore este mensaje.");
                        correoDespachador.ProcesarPendientes(seguridadDatos);
                    }
                    return tokenId;
                }
                finally
                {
                    Array.Clear(hash, 0, hash.Length);
                    Array.Clear(salt, 0, salt.Length);
                }
            });
        }

        public Task<bool> VerificarCodigoRecuperacionAsync(Guid? tokenId, string codigo)
        {
            return Task.Run(() =>
            {
                if (!tokenId.HasValue)
                {
                    byte[] dummy = HashOtp("000000", new byte[32]);
                    Array.Clear(dummy, 0, dummy.Length);
                    return false;
                }
                TokenRecuperacion token = seguridadDatos.ObtenerTokenRecuperacion(tokenId.Value);
                if (token == null) return false;
                bool coincide = false;
                byte[] calculado = HashOtp(codigo ?? string.Empty, token.Salt);
                try
                {
                    coincide = token.Intentos < 5 && !token.UsadoUtc.HasValue && token.ExpiraUtc > DateTime.UtcNow
                        && CompararTiempoConstante(calculado, token.Hash);
                    return seguridadDatos.RegistrarVerificacionToken(tokenId.Value, coincide);
                }
                finally
                {
                    Array.Clear(calculado, 0, calculado.Length);
                    Array.Clear(token.Hash, 0, token.Hash.Length);
                    Array.Clear(token.Salt, 0, token.Salt.Length);
                }
            });
        }

        public Task<string> SolicitarRecordatorioUsuarioAsync(string correo)
        {
            return Task.Run(() =>
            {
                if (!string.IsNullOrWhiteSpace(correo) && correo.Trim().Length <= 300)
                {
                    CuentaRecuperacion cuenta = seguridadDatos.BuscarUsuarioPorIdentificador(correo.Trim());
                    if (cuenta != null && !string.IsNullOrWhiteSpace(cuenta.Correo))
                    {
                        seguridadDatos.EncolarCorreo(cuenta.Correo, "Recordatorio de usuario institucional",
                            "Su usuario institucional es: " + cuenta.CodigoInstitucional + Environment.NewLine +
                            "Si no solicitó este mensaje, comuníquese con el Administrador.");
                        correoDespachador.ProcesarPendientes(seguridadDatos);
                    }
                }
                return MensajeGenericoUsuario;
            });
        }

        public string ObtenerContactoSoporte()
        {
            string correo = seguridadDatos.ObtenerPolitica("Institucion_Correo");
            string telefonos = seguridadDatos.ObtenerPolitica("Institucion_Telefonos");
            return "Soporte: " + (string.IsNullOrWhiteSpace(correo) ? "correo no disponible" : correo) +
                " · " + (string.IsNullOrWhiteSpace(telefonos) ? "teléfono no disponible" : telefonos) +
                ". Si no tiene correo registrado, solicite al Administrador un restablecimiento temporal de contraseña (permiso Usuarios.RestablecerPassword).";
        }

        private static string GenerarCodigoOtp()
        {
            const uint rango = 1000000;
            uint limite = (uint.MaxValue / rango) * rango;
            byte[] bytes = new byte[4];
            uint valor;
            using (RandomNumberGenerator random = RandomNumberGenerator.Create())
            {
                do
                {
                    random.GetBytes(bytes);
                    valor = BitConverter.ToUInt32(bytes, 0);
                } while (valor >= limite);
            }
            Array.Clear(bytes, 0, bytes.Length);
            return (valor % rango).ToString("D6", CultureInfo.InvariantCulture);
        }

        private static byte[] HashOtp(string codigo, byte[] salt)
        {
            byte[] texto = Encoding.UTF8.GetBytes(codigo ?? string.Empty);
            byte[] entrada = new byte[salt.Length + texto.Length];
            Buffer.BlockCopy(salt, 0, entrada, 0, salt.Length);
            Buffer.BlockCopy(texto, 0, entrada, salt.Length, texto.Length);
            try
            {
                using (SHA256 sha = SHA256.Create()) return sha.ComputeHash(entrada);
            }
            finally
            {
                Array.Clear(texto, 0, texto.Length);
                Array.Clear(entrada, 0, entrada.Length);
            }
        }

        private static bool CompararTiempoConstante(byte[] izquierda, byte[] derecha)
        {
            if (izquierda == null || derecha == null || izquierda.Length != derecha.Length) return false;
            int diferencia = 0;
            for (int indice = 0; indice < izquierda.Length; indice++) diferencia |= izquierda[indice] ^ derecha[indice];
            return diferencia == 0;
        }

        public static string MensajeConfirmacionRecuperacion { get { return MensajeGenericoRecuperacion; } }
    }
}

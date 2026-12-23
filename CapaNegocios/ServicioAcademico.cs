using System;
using System.Collections.Generic;
using CapaDatos;
using CapaEntidad;

namespace CapaNegocios
{
    public class ServicioAcademico
    {
        private readonly LoginDatos loginDatos = new LoginDatos();
        private readonly ReporteGeneralDatos reporteGeneralDatos = new ReporteGeneralDatos();
        private readonly RegistroEvaluacionDatos registroEvaluacionDatos = new RegistroEvaluacionDatos();
        private readonly ParametrosInstitutoNegocios parametrosInstitutoNegocios = new ParametrosInstitutoNegocios();

        // IniciarSesion es un helper simplificado que carece de registro de eventos,
        // lectura de política PBKDF2 desde BD y bloqueo previo.
        // Usar ServicioAcceso.AutenticarAsync para autenticación completa.
        [System.Obsolete("Usar ServicioAcceso.AutenticarAsync para autenticación completa con auditoría y bloqueo.")]
        public UsuarioSesion IniciarSesion(string usuario, string contrasena, string rol)
        {
            if (string.IsNullOrWhiteSpace(usuario) || string.IsNullOrEmpty(contrasena) || contrasena.Length > 200 || string.IsNullOrWhiteSpace(rol))
            {
                return null;
            }

            CredencialesUsuario credenciales = loginDatos.ObtenerCredenciales(usuario, rol);
            if (credenciales == null)
            {
                PasswordHasher.PerformDummyVerification(contrasena);
                return null;
            }

            try
            {
                if (credenciales.BloqueadoHastaUtc.HasValue && credenciales.BloqueadoHastaUtc.Value > DateTime.UtcNow)
                {
                    PasswordHasher.PerformDummyVerification(contrasena);
                    return null;
                }

                bool autenticado = PasswordHasher.Verify(
                    contrasena,
                    credenciales.PasswordHash,
                    credenciales.PasswordSalt,
                    credenciales.PasswordAlgoritmo,
                    credenciales.PasswordIteraciones);

                if (!autenticado)
                {
                    if (string.Equals(credenciales.PasswordAlgoritmo, "SHA2-256", StringComparison.Ordinal)
                        || string.Equals(credenciales.PasswordAlgoritmo, "SHA2-256-UTF8-SALT", StringComparison.Ordinal))
                    {
                        PasswordHasher.PerformDummyVerification(contrasena);
                    }

                    loginDatos.RegistrarResultadoLogin(usuario, false);
                    return null;
                }

                if (PasswordHasher.NeedsUpgrade(credenciales.PasswordAlgoritmo, credenciales.PasswordIteraciones))
                {
                    byte[] saltNuevo = PasswordHasher.CreateSalt();
                    byte[] hashNuevo = PasswordHasher.Derive(contrasena, saltNuevo, PasswordHasher.CurrentIterations);
                    try
                    {
                        if (!loginDatos.ActualizarCredenciales(
                            credenciales,
                            credenciales.PasswordHash,
                            hashNuevo,
                            saltNuevo,
                            PasswordHasher.CurrentIterations))
                        {
                            return null;
                        }
                    }
                    finally
                    {
                        Array.Clear(hashNuevo, 0, hashNuevo.Length);
                        Array.Clear(saltNuevo, 0, saltNuevo.Length);
                    }
                }

                loginDatos.RegistrarResultadoLogin(usuario, true);
                return new UsuarioSesion
                {
                    UsuarioId = credenciales.UsuarioId,
                    NumeroDocumento = credenciales.NumeroDocumento,
                    Nombres = credenciales.Nombres,
                    Apellidos = credenciales.Apellidos,
                    Rol = credenciales.Rol,
                    RequiereCambioPassword = credenciales.RequiereCambioPassword
                };
            }
            finally
            {
                if (credenciales.PasswordHash != null)
                {
                    Array.Clear(credenciales.PasswordHash, 0, credenciales.PasswordHash.Length);
                }

                if (credenciales.PasswordSalt != null)
                {
                    Array.Clear(credenciales.PasswordSalt, 0, credenciales.PasswordSalt.Length);
                }
            }
        }

        public List<ReporteGeneral> ObtenerReporteGeneral(Guid usuarioId, string rol)
        {
            return reporteGeneralDatos.ObtenerTodos(usuarioId, rol);
        }

        public List<SeccionReporte> ObtenerSeccionesReporte()
        {
            return registroEvaluacionDatos.ObtenerSecciones();
        }

        public List<RegistroEvaluacion> ObtenerRegistroEvaluacion(Guid seccionId)
        {
            return registroEvaluacionDatos.ObtenerPorSeccion(seccionId);
        }

        public ParametrosInstituto ObtenerParametrosInstituto()
        {
            return parametrosInstitutoNegocios.Obtener();
        }

        public void GuardarParametrosInstituto(ParametrosInstituto parametros)
        {
            parametrosInstitutoNegocios.Guardar(parametros);
        }

        public void GuardarParametrosInstituto(ParametrosInstituto parametros, Guid? usuarioId)
        {
            parametrosInstitutoNegocios.Guardar(parametros, usuarioId);
        }

        public string ObtenerCodigoEstudiante(Guid usuarioId)
        {
            return reporteGeneralDatos.ObtenerCodigoEstudiante(usuarioId);
        }
    }
}

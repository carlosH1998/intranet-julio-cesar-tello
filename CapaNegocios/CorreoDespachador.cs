using System;
using System.Configuration;
using System.Globalization;
using System.IO;
using System.Net;
using System.Net.Mail;
using System.Net.Mime;
using System.Text;
using System.Text.RegularExpressions;
using System.Threading.Tasks;
using CapaDatos;

namespace CapaNegocios
{
    public sealed class CorreoDespachador
    {
        // Claves no sensibles en CapaPresentacion/App.config
        private const string KeySmtpHost = "SmtpHost";
        private const string KeySmtpPort = "SmtpPort";
        private const string KeySmtpEnableSsl = "SmtpEnableSsl";
        private const string KeySmtpFrom = "SmtpFrom";

        // Variables de entorno de Windows (credenciales y sobrescritura opcional)
        private const string EnvSmtpHost = "INTRANET_SMTP_HOST";
        private const string EnvSmtpPort = "INTRANET_SMTP_PORT";
        private const string EnvSmtpEnableSsl = "INTRANET_SMTP_SSL";
        private const string EnvSmtpFrom = "INTRANET_SMTP_FROM";
        private const string EnvSmtpUser = "INTRANET_SMTP_USER";
        private const string EnvSmtpPassword = "INTRANET_SMTP_PASSWORD";

        private const int TamanoLote = 20;
        private const int TimeoutEnvioMs = 15000;
        private const string NombreRemitente = "Intranet Académica - IESTP JCT";
        private const string RecursoLogo = "CapaNegocios.Resources.logo-jct.png";

        private readonly CorreoColaDatos datos = new CorreoColaDatos();

        public Task<int> ProcesarPendientesAsync(SeguridadAccesoDatos seguridad)
        {
            return Task.Run(() => ProcesarPendientes(seguridad));
        }

        public int ProcesarPendientes(SeguridadAccesoDatos seguridad)
        {
            if (seguridad == null)
                throw new ArgumentNullException("seguridad");

            string errorConfiguracion;
            ConfiguracionSmtp configuracion = ObtenerConfiguracion(out errorConfiguracion);
            if (configuracion == null)
                return 0;

            int maximo;
            if (!int.TryParse(seguridad.ObtenerPolitica("Notificacion_ReintentosMax"), NumberStyles.Integer, CultureInfo.InvariantCulture, out maximo)
                || maximo < 1 || maximo > 255)
                throw new InvalidOperationException("La política de reintentos de correo no está configurada correctamente.");

            int[] esperas = ObtenerEsperas(seguridad.ObtenerPolitica("Notificacion_EsperaMinutos"));
            int enviados = 0;

            foreach (CorreoPendiente mensaje in datos.ReclamarPendientes(TamanoLote))
            {
                try
                {
                    EnviarMensaje(configuracion, mensaje);
                    datos.MarcarEnviado(mensaje.Id);
                    enviados++;
                }
                catch (SmtpException ex)
                {
                    MarcarFallo(mensaje, maximo, esperas, ex.GetType().Name + ": " + ex.StatusCode);
                }
                catch (InvalidOperationException ex)
                {
                    MarcarFallo(mensaje, maximo, esperas, ex.GetType().Name);
                }
                catch (FormatException ex)
                {
                    MarcarFallo(mensaje, maximo, esperas, ex.GetType().Name);
                }
                catch (ArgumentException ex)
                {
                    MarcarFallo(mensaje, maximo, esperas, ex.GetType().Name);
                }
            }

            return enviados;
        }

        /// <summary>
        /// Devuelve null si la configuracion SMTP es valida, o un mensaje seguro
        /// (sin credenciales) indicando que falta corregir.
        /// </summary>
        public static string DiagnosticarConfiguracion()
        {
            string error;
            ConfiguracionSmtp configuracion = ObtenerConfiguracion(out error);
            return configuracion != null ? null : error;
        }

        private static void EnviarMensaje(ConfiguracionSmtp configuracion, CorreoPendiente mensaje)
        {
            using (MailMessage correo = new MailMessage())
            {
                correo.From = new MailAddress(configuracion.Remitente, NombreRemitente, Encoding.UTF8);
                correo.To.Add(new MailAddress(mensaje.Destinatario));
                correo.Subject = mensaje.Asunto;
                correo.SubjectEncoding = Encoding.UTF8;
                correo.BodyEncoding = Encoding.UTF8;
                correo.HeadersEncoding = Encoding.UTF8;

                string cuerpo = mensaje.Cuerpo ?? string.Empty;
                if (!EsHtml(cuerpo))
                {
                    correo.Body = cuerpo;
                    correo.IsBodyHtml = false;
                    EnviarPorSmtp(configuracion, correo);
                    return;
                }

                string textoPlano = ConvertirHtmlATextoPlano(cuerpo);
                correo.Body = textoPlano;
                correo.IsBodyHtml = false;
                using (AlternateView vistaTexto = AlternateView.CreateAlternateViewFromString(textoPlano, Encoding.UTF8, MediaTypeNames.Text.Plain))
                using (AlternateView vistaHtml = AlternateView.CreateAlternateViewFromString(cuerpo, Encoding.UTF8, MediaTypeNames.Text.Html))
                {
                    correo.AlternateViews.Add(vistaTexto);
                    correo.AlternateViews.Add(vistaHtml);
                    if (cuerpo.IndexOf("cid:logo-jct", StringComparison.OrdinalIgnoreCase) >= 0)
                    {
                        using (Stream logoStream = typeof(CorreoDespachador).Assembly.GetManifestResourceStream(RecursoLogo))
                        {
                            if (logoStream == null)
                                throw new InvalidOperationException("No se encontró el recurso institucional requerido para el correo.");
                            using (LinkedResource logo = new LinkedResource(logoStream, "image/png"))
                            {
                                logo.ContentId = "logo-jct";
                                logo.TransferEncoding = TransferEncoding.Base64;
                                vistaHtml.LinkedResources.Add(logo);
                                EnviarPorSmtp(configuracion, correo);
                            }
                        }
                    }
                    else
                    {
                        EnviarPorSmtp(configuracion, correo);
                    }
                }
            }
        }

        private static void EnviarPorSmtp(ConfiguracionSmtp configuracion, MailMessage correo)
        {
            using (SmtpClient cliente = new SmtpClient(configuracion.Host, configuracion.Puerto))
            {
                cliente.EnableSsl = configuracion.Ssl;
                cliente.DeliveryMethod = SmtpDeliveryMethod.Network;
                cliente.Timeout = TimeoutEnvioMs;
                cliente.UseDefaultCredentials = false;
                if (configuracion.Usuario != null)
                    cliente.Credentials = new NetworkCredential(configuracion.Usuario, configuracion.Contrasena);
                cliente.Send(correo);
            }
        }

        private static bool EsHtml(string cuerpo)
        {
            return Regex.IsMatch(cuerpo, @"(?is)<(?:!doctype|html|body|table)\b");
        }

        private static string ConvertirHtmlATextoPlano(string html)
        {
            string texto = Regex.Replace(html, @"(?is)<(script|style)\b[^>]*>.*?</\1\s*>", " ");
            texto = Regex.Replace(texto, @"(?i)<br\s*/?>|</(p|div|tr|h[1-6]|table)\s*>", Environment.NewLine);
            texto = Regex.Replace(texto, @"<[^>]+>", " ");
            texto = WebUtility.HtmlDecode(texto);
            texto = Regex.Replace(texto, @"[ \t]+\r?\n", Environment.NewLine);
            texto = Regex.Replace(texto, @"(\r?\n){3,}", Environment.NewLine + Environment.NewLine);
            return texto.Trim();
        }

        private void MarcarFallo(CorreoPendiente mensaje, int maximo, int[] esperas, string detalleError)
        {
            int indice = Math.Max(0, Math.Min(mensaje.Intentos, esperas.Length - 1));
            datos.MarcarFallo(mensaje.Id, "No se pudo entregar el correo (" + detalleError + ").", maximo, esperas[indice]);
        }

        private static ConfiguracionSmtp ObtenerConfiguracion(out string error)
        {
            error = null;

            // 1. Configuracion del servidor: variable de entorno -> App.config
            string host = LeerValor(EnvSmtpHost, KeySmtpHost);
            string puertoTexto = LeerValor(EnvSmtpPort, KeySmtpPort);
            string sslTexto = LeerValor(EnvSmtpEnableSsl, KeySmtpEnableSsl);

            if (string.IsNullOrWhiteSpace(host))
            {
                error = "Falta configurar SmtpHost (o INTRANET_SMTP_HOST).";
                return null;
            }

            int puerto;
            if (!int.TryParse(puertoTexto, NumberStyles.Integer, CultureInfo.InvariantCulture, out puerto)
                || puerto < 1 || puerto > 65535)
            {
                error = "SmtpPort (o INTRANET_SMTP_PORT) debe ser un puerto entre 1 y 65535.";
                return null;
            }

            bool ssl;
            if (!bool.TryParse(sslTexto, out ssl))
            {
                error = "SmtpEnableSsl (o INTRANET_SMTP_SSL) debe ser true o false.";
                return null;
            }

            // 2. Credenciales: exclusivamente desde variables de entorno
            string usuario = LeerVariableEntorno(EnvSmtpUser);
            string contrasena = LeerVariableEntorno(EnvSmtpPassword);
            bool tieneUsuario = !string.IsNullOrWhiteSpace(usuario);
            bool tieneContrasena = !string.IsNullOrWhiteSpace(contrasena);
            if (tieneUsuario != tieneContrasena)
            {
                error = "Debes configurar ambas variables: INTRANET_SMTP_USER e INTRANET_SMTP_PASSWORD.";
                return null;
            }

            // 3. Remitente: INTRANET_SMTP_FROM -> App.config SmtpFrom -> INTRANET_SMTP_USER
            string remitente = LeerValor(EnvSmtpFrom, KeySmtpFrom);
            if (string.IsNullOrWhiteSpace(remitente))
                remitente = usuario;

            if (string.IsNullOrWhiteSpace(remitente))
            {
                error = "Falta el remitente: configura INTRANET_SMTP_USER o SmtpFrom.";
                return null;
            }

            try
            {
                MailAddress validarRemitente = new MailAddress(remitente);
                return new ConfiguracionSmtp
                {
                    Host = host,
                    Puerto = puerto,
                    Ssl = ssl,
                    Remitente = validarRemitente.Address,
                    Usuario = tieneUsuario ? usuario : null,
                    Contrasena = tieneContrasena ? contrasena : null
                };
            }
            catch (FormatException)
            {
                error = "El correo remitente no tiene un formato válido.";
                return null;
            }
        }

        private static string LeerVariableEntorno(string nombre)
        {
            string valor = Environment.GetEnvironmentVariable(nombre, EnvironmentVariableTarget.Process);
            if (string.IsNullOrWhiteSpace(valor))
                valor = Environment.GetEnvironmentVariable(nombre, EnvironmentVariableTarget.User);
            if (string.IsNullOrWhiteSpace(valor))
                valor = Environment.GetEnvironmentVariable(nombre, EnvironmentVariableTarget.Machine);

            return string.IsNullOrWhiteSpace(valor) ? null : valor.Trim();
        }

        private static string LeerValor(string variableEntorno, string claveAppConfig)
        {
            string valor = LeerVariableEntorno(variableEntorno);
            if (!string.IsNullOrWhiteSpace(valor))
                return valor;

            string config = ConfigurationManager.AppSettings[claveAppConfig];
            return string.IsNullOrWhiteSpace(config) ? null : config.Trim();
        }

        private static int[] ObtenerEsperas(string valor)
        {
            if (string.IsNullOrWhiteSpace(valor))
                throw new InvalidOperationException("La política de espera para reintentos de correo no está configurada.");

            string[] partes = valor.Split(',');
            int[] resultado = new int[partes.Length];
            for (int indice = 0; indice < partes.Length; indice++)
            {
                if (!int.TryParse(partes[indice].Trim(), NumberStyles.Integer, CultureInfo.InvariantCulture, out resultado[indice])
                    || resultado[indice] < 1)
                    throw new InvalidOperationException("La política de espera para reintentos de correo no es válida.");
            }

            return resultado;
        }

        private sealed class ConfiguracionSmtp
        {
            public string Host { get; set; }
            public int Puerto { get; set; }
            public bool Ssl { get; set; }
            public string Remitente { get; set; }
            public string Usuario { get; set; }
            public string Contrasena { get; set; }
        }
    }
}
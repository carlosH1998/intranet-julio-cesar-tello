using System;
using System.Configuration;
using System.Globalization;
using System.Net;
using System.Net.Mail;
using System.Threading.Tasks;
using CapaDatos;

namespace CapaNegocios
{
    public sealed class CorreoDespachador
    {
        private readonly CorreoColaDatos datos = new CorreoColaDatos();

        public Task<int> ProcesarPendientesAsync(SeguridadAccesoDatos seguridad)
        {
            return Task.Run(() => ProcesarPendientes(seguridad));
        }

        public int ProcesarPendientes(SeguridadAccesoDatos seguridad)
        {
            ConfiguracionSmtp configuracion = ObtenerConfiguracion();
            if (configuracion == null) return 0;

            int maximo;
            if (!int.TryParse(seguridad.ObtenerPolitica("Notificacion_ReintentosMax"), NumberStyles.Integer, CultureInfo.InvariantCulture, out maximo)
                || maximo < 1 || maximo > 255)
                throw new InvalidOperationException("La política de reintentos de correo no está configurada correctamente.");
            int[] esperas = ObtenerEsperas(seguridad.ObtenerPolitica("Notificacion_EsperaMinutos"));
            int enviados = 0;

            foreach (CorreoPendiente mensaje in datos.ReclamarPendientes(20))
            {
                try
                {
                    using (MailMessage correo = new MailMessage(configuracion.Remitente, mensaje.Destinatario, mensaje.Asunto, mensaje.Cuerpo))
                    {
                        correo.SubjectEncoding = System.Text.Encoding.UTF8;
                        correo.BodyEncoding = System.Text.Encoding.UTF8;
                        correo.IsBodyHtml = false;
                        using (SmtpClient cliente = new SmtpClient(configuracion.Host, configuracion.Puerto))
                        {
                            cliente.EnableSsl = configuracion.Ssl;
                            cliente.DeliveryMethod = SmtpDeliveryMethod.Network;
                            cliente.Timeout = 15000;
                            if (configuracion.Usuario != null)
                                cliente.Credentials = new NetworkCredential(configuracion.Usuario, configuracion.Contrasena);
                            cliente.Send(correo);
                        }
                    }
                    datos.MarcarEnviado(mensaje.Id);
                    enviados++;
                }
                catch (SmtpException ex)
                {
                    MarcarFallo(mensaje, maximo, esperas, ex.GetType().Name);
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

        private void MarcarFallo(CorreoPendiente mensaje, int maximo, int[] esperas, string tipoError)
        {
            int indice = Math.Min(mensaje.Intentos, esperas.Length - 1);
            datos.MarcarFallo(mensaje.Id, "No se pudo entregar el correo (" + tipoError + ").", maximo, esperas[indice]);
        }

        private static ConfiguracionSmtp ObtenerConfiguracion()
        {
            string host = ConfigurationManager.AppSettings["SmtpHost"];
            string remitente = ConfigurationManager.AppSettings["SmtpFrom"];
            int puerto;
            bool ssl;
            if (string.IsNullOrWhiteSpace(host) || string.IsNullOrWhiteSpace(remitente)
                || !int.TryParse(ConfigurationManager.AppSettings["SmtpPort"], out puerto) || puerto < 1 || puerto > 65535
                || !bool.TryParse(ConfigurationManager.AppSettings["SmtpEnableSsl"], out ssl))
                return null;

            try
            {
                MailAddress validarRemitente = new MailAddress(remitente);
                string usuario = Environment.GetEnvironmentVariable("INTRANET_SMTP_USER");
                string contrasena = Environment.GetEnvironmentVariable("INTRANET_SMTP_PASSWORD");
                if (string.IsNullOrWhiteSpace(usuario) != string.IsNullOrWhiteSpace(contrasena)) return null;
                return new ConfiguracionSmtp
                {
                    Host = host,
                    Puerto = puerto,
                    Ssl = ssl,
                    Remitente = validarRemitente.Address,
                    Usuario = string.IsNullOrWhiteSpace(usuario) ? null : usuario,
                    Contrasena = string.IsNullOrWhiteSpace(contrasena) ? null : contrasena
                };
            }
            catch (FormatException)
            {
                return null;
            }
        }

        private static int[] ObtenerEsperas(string valor)
        {
            if (string.IsNullOrWhiteSpace(valor))
                throw new InvalidOperationException("La política de espera para reintentos de correo no está configurada.");
            string[] partes = valor.Split(',');
            int[] resultado = new int[partes.Length];
            for (int indice = 0; indice < partes.Length; indice++)
            {
                if (!int.TryParse(partes[indice].Trim(), NumberStyles.Integer, CultureInfo.InvariantCulture, out resultado[indice]) || resultado[indice] < 1)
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

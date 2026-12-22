using System;
using System.Globalization;
using System.Net;
using System.Text;

namespace CapaNegocios
{
    public static class PlantillaCorreo
    {
        private const string AzulMarino = "#0F2A4A";
        private const string AzulInstitucional = "#0F5087";
        private const string Dorado = "#D4A017";
        private const string Fondo = "#F1F5F9";
        private const string Borde = "#E2E8F0";

        public static string CodigoRecuperacion(string codigo, int minutosVigencia)
        {
            string codigoSeguro = WebUtility.HtmlEncode(codigo ?? string.Empty);
            string minutos = Math.Max(1, minutosVigencia).ToString(CultureInfo.InvariantCulture);
            string bloque = "<table role=\"presentation\" width=\"100%\" cellspacing=\"0\" cellpadding=\"0\" style=\"width:100%;margin:24px 0;background-color:#F1F5F9;border:1px solid #E2E8F0;border-radius:8px;\"><tr><td align=\"center\" style=\"padding:24px 12px 12px 12px;\"><div style=\"font-family:Consolas,'Courier New',monospace;font-size:30px;font-weight:bold;letter-spacing:9px;line-height:1.4;color:#0F2A4A;\">" + codigoSeguro + "</div></td></tr><tr><td align=\"center\" style=\"padding:0 12px 22px 12px;\"><span style=\"display:inline-block;padding:6px 12px;border-radius:16px;background-color:#FFF7E0;color:#755400;font-family:Arial,sans-serif;font-size:13px;font-weight:bold;\">Válido por " + minutos + " minutos</span></td></tr></table>";
            string cuerpo = "<p style=\"margin:0 0 12px 0;font-family:Arial,sans-serif;font-size:15px;line-height:1.6;color:#334155;\">Usa este código de verificación para continuar con la recuperación de tu acceso:</p>" + bloque +
                "<p style=\"margin:0;font-family:Arial,sans-serif;font-size:14px;line-height:1.6;color:#475569;\">Si no solicitaste este código, puedes ignorar este mensaje. No lo compartas con nadie; el personal del instituto nunca te lo pedirá.</p>";
            return CrearMarco("Recuperación de acceso", "Tu código de verificación", cuerpo,
                "Tu código de recuperación vence en " + minutos + " minutos.");
        }

        public static string RecordatorioUsuario(string codigoInstitucional)
        {
            string codigoSeguro = WebUtility.HtmlEncode(codigoInstitucional ?? string.Empty);
            string cuerpo = "<p style=\"margin:0 0 18px 0;font-family:Arial,sans-serif;font-size:15px;line-height:1.6;color:#334155;\">Recibimos una solicitud para recordar tu usuario institucional. Tu código de acceso es:</p>" +
                "<table role=\"presentation\" width=\"100%\" cellspacing=\"0\" cellpadding=\"0\" style=\"width:100%;margin:20px 0;background-color:#F1F5F9;border:1px solid #E2E8F0;border-radius:8px;\"><tr><td align=\"center\" style=\"padding:22px 12px;font-family:Consolas,'Courier New',monospace;font-size:22px;font-weight:bold;color:#0F2A4A;\">" + codigoSeguro + "</td></tr></table>" +
                "<p style=\"margin:0;font-family:Arial,sans-serif;font-size:14px;line-height:1.6;color:#475569;\">Si no solicitaste este recordatorio, ignora el mensaje. Si te preocupa la seguridad de tu cuenta, comunícate con soporte.</p>";
            return CrearMarco("Recuperación de acceso", "Recordatorio de usuario", cuerpo,
                "Te enviamos un recordatorio de tu usuario institucional.");
        }

        private static string CrearMarco(string etiqueta, string titulo, string cuerpo, string preheader)
        {
            string etiquetaSegura = WebUtility.HtmlEncode(etiqueta);
            string tituloSeguro = WebUtility.HtmlEncode(titulo);
            string preheaderSeguro = WebUtility.HtmlEncode(preheader);
            StringBuilder html = new StringBuilder(5000);
            html.Append("<!doctype html><html lang=\"es\"><head><meta charset=\"utf-8\"><meta name=\"viewport\" content=\"width=device-width, initial-scale=1.0\"><meta http-equiv=\"x-ua-compatible\" content=\"ie=edge\"><title>");
            html.Append(tituloSeguro);
            html.Append("</title></head><body style=\"margin:0;padding:0;background-color:").Append(Fondo).Append(";\">");
            html.Append("<div style=\"display:none;font-size:1px;line-height:1px;max-height:0;max-width:0;opacity:0;overflow:hidden;mso-hide:all;\">").Append(preheaderSeguro).Append("&#8203;&#847; &#847; &#847;</div>");
            html.Append("<table role=\"presentation\" width=\"100%\" cellspacing=\"0\" cellpadding=\"0\" border=\"0\" style=\"width:100%;background-color:").Append(Fondo).Append(";\"><tr><td align=\"center\" style=\"padding:28px 12px;\">");
            html.Append("<table role=\"presentation\" width=\"600\" cellspacing=\"0\" cellpadding=\"0\" border=\"0\" style=\"width:100%;max-width:600px;background-color:#FFFFFF;border:1px solid ").Append(Borde).Append(";border-radius:12px;overflow:hidden;\">");
            html.Append("<tr><td style=\"padding:22px 26px;background-color:").Append(AzulMarino).Append(";border-bottom:4px solid ").Append(Dorado).Append(";\">");
            html.Append("<table role=\"presentation\" width=\"100%\" cellspacing=\"0\" cellpadding=\"0\" border=\"0\"><tr><td width=\"72\" valign=\"middle\" style=\"width:72px;padding-right:16px;\"><img src=\"cid:logo-jct\" width=\"64\" height=\"64\" alt=\"Escudo del IESTP Julio César Tello\" style=\"display:block;width:64px;height:64px;border:0;outline:none;text-decoration:none;\"></td>");
            html.Append("<td valign=\"middle\" style=\"font-family:Arial,sans-serif;color:#FFFFFF;\"><div style=\"font-size:18px;font-weight:bold;line-height:1.35;color:#FFFFFF;\">IESTP Julio César Tello</div><div style=\"margin-top:4px;font-size:13px;line-height:1.4;color:#DCE7F2;\">Intranet Académica</div></td></tr></table></td></tr>");
            html.Append("<tr><td style=\"padding:30px 32px 32px 32px;\"><div style=\"margin:0 0 12px 0;font-family:Arial,sans-serif;font-size:11px;font-weight:bold;letter-spacing:1px;text-transform:uppercase;color:").Append(AzulInstitucional).Append(";\">").Append(etiquetaSegura).Append("</div>");
            html.Append("<h1 style=\"margin:0 0 20px 0;font-family:Arial,sans-serif;font-size:24px;line-height:1.3;color:").Append(AzulMarino).Append(";\">").Append(tituloSeguro).Append("</h1>");
            html.Append(cuerpo);
            html.Append("</td></tr><tr><td style=\"padding:20px 28px;background-color:#F8FAFC;border-top:1px solid ").Append(Borde).Append(";font-family:Arial,sans-serif;\">");
            html.Append("<div style=\"font-size:13px;font-weight:bold;line-height:1.5;color:").Append(AzulMarino).Append(";\">IESTP Julio César Tello</div>");
            html.Append("<div style=\"margin-top:6px;font-size:12px;line-height:1.7;color:#475569;\"><a href=\"mailto:info@iestpjctello.edu.pe\" style=\"color:").Append(AzulInstitucional).Append(";text-decoration:none;\">info@iestpjctello.edu.pe</a><br>(01) 287-3676 &nbsp;·&nbsp; (01) 287-8585 &nbsp;·&nbsp; (01) 287-9783</div>");
            html.Append("<div style=\"margin-top:12px;font-size:11px;line-height:1.5;color:#64748B;\">Mensaje automático de la Intranet Académica. Por seguridad, no respondas a este correo.</div></td></tr></table>");
            html.Append("</td></tr></table></body></html>");
            return html.ToString();
        }
    }
}

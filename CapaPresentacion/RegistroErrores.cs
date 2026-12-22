using System;
using System.Data.SqlClient;
using System.Diagnostics;
using System.IO;
using System.Text;
using System.Windows.Forms;

namespace CapaPresentacion
{
    internal static class RegistroErrores
    {
        public static void Registrar(Exception error)
        {
            if (error == null) return;
            try
            {
                string directorio = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), "IntranetJCT", "Logs");
                Directory.CreateDirectory(directorio);
                string ruta = Path.Combine(directorio, "errores.log");
                SqlException errorSql = error as SqlException;
                string codigoSql = errorSql == null ? string.Empty : " | SqlError=" + errorSql.Number;
                string detalle = DateTime.UtcNow.ToString("o") + " | " + error.GetType().FullName + codigoSql + Environment.NewLine +
                    error.StackTrace + Environment.NewLine;
                File.AppendAllText(ruta, detalle, Encoding.UTF8);
            }
            catch (IOException ex)
            {
                Trace.WriteLine("No se pudo escribir el log local (" + ex.GetType().Name + ").");
            }
            catch (UnauthorizedAccessException ex)
            {
                Trace.WriteLine("No hay permiso para escribir el log local (" + ex.GetType().Name + ").");
            }
        }

        public static void MostrarErrorTecnico(Exception error)
        {
            Registrar(error);
            MessageBox.Show("No se pudo completar la operación. Inténtelo nuevamente o contacte al Administrador.",
                "Intranet académica", MessageBoxButtons.OK, MessageBoxIcon.Error);
        }
    }
}

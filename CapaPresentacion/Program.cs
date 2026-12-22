using System;
using System.Windows.Forms;

namespace CapaPresentacion
{
    internal static class Program
    {
        [STAThread]
        private static void Main()
        {
            Application.EnableVisualStyles();
            Application.SetCompatibleTextRenderingDefault(false);

            using (FormLogin formularioLogin = new FormLogin())
            {
                if (formularioLogin.ShowDialog() != DialogResult.OK)
                {
                    return;
                }

                Application.Run(new FormPrincipal(formularioLogin.UsuarioAutenticado));
            }
        }
    }
}

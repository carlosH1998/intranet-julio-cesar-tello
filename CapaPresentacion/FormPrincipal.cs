using System;
using System.Data.SqlClient;
using System.Windows.Forms;
using CapaEntidad;
using CapaNegocios;

namespace CapaPresentacion
{
    public partial class FormPrincipal : Form
    {
        private readonly UsuarioSesion usuario;

        public FormPrincipal() : this(null)
        {
        }

        public FormPrincipal(UsuarioSesion usuario)
        {
            InitializeComponent();
            this.usuario = usuario;
            Text = usuario == null
                ? "Intranet - Instituto Julio César Tello"
                : "Intranet - " + usuario.Nombres + " " + usuario.Apellidos + " (" + usuario.Rol + ")";
            StartPosition = FormStartPosition.CenterScreen;
            FormClosed += FormPrincipal_FormClosed;
            parametrosToolStripMenuItem.Click += parametrosToolStripMenuItem_Click;
            reporteNotasToolStripMenuItem.Click += reporteNotasToolStripMenuItem_Click;
            reporteAsistenciaToolStripMenuItem.Click += reporteAsistenciaToolStripMenuItem_Click;
            registroEvaluacionToolStripMenuItem.Click += registroEvaluacionToolStripMenuItem_Click;

            bool esAdministrador = usuario != null && usuario.Rol == "Administrador";
            bool esDocente = usuario != null && usuario.Rol == "Docente";
            archivoToolStripMenuItem.Visible = esAdministrador;
            mantenimientoToolStripMenuItem.Visible = esAdministrador;
            gestionToolStripMenuItem.Visible = esAdministrador;
            notasToolStripMenuItem.Visible = esAdministrador || esDocente;
            reporteToolStripMenuItem.Visible = usuario != null;
            registroEvaluacionToolStripMenuItem.Visible = esAdministrador || esDocente;
        }

        private void FormPrincipal_FormClosed(object sender, FormClosedEventArgs e)
        {
            if (usuario == null) return;
            try
            {
                new ServicioAcceso().CerrarSesionAsync(usuario).GetAwaiter().GetResult();
            }
            catch (SqlException ex)
            {
                RegistroErrores.Registrar(ex);
            }
            catch (InvalidOperationException ex)
            {
                RegistroErrores.Registrar(ex);
            }
        }

        private void parametrosToolStripMenuItem_Click(object sender, EventArgs e)
        {
            using (FormParametrosInstituto formulario = new FormParametrosInstituto())
            {
                formulario.ShowDialog(this);
            }
        }

        private void reporteNotasToolStripMenuItem_Click(object sender, EventArgs e)
        {
            AbrirReporte(false);
        }

        private void reporteAsistenciaToolStripMenuItem_Click(object sender, EventArgs e)
        {
            AbrirReporte(true);
        }

        private void registroEvaluacionToolStripMenuItem_Click(object sender, EventArgs e)
        {
            using (FormRegistroEvaluacion formulario = new FormRegistroEvaluacion())
            {
                formulario.ShowDialog(this);
            }
        }

        private void AbrirReporte(bool esReporteAsistencia)
        {
            if (usuario == null)
            {
                return;
            }

            using (FormReporteGeneral formulario = new FormReporteGeneral(esReporteAsistencia, usuario))
            {
                formulario.ShowDialog(this);
            }
        }
    }
}

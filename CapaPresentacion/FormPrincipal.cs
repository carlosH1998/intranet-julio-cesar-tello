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
            parametrosToolStripMenuItem.Text = "Institución";
            gestionToolStripMenuItem.Text = "Gestión";
            programaEstudioToolStripMenuItem.Text = "Programas de estudio";
            alumnoCursoToolStripMenuItem.Text = "Alumno a curso";
            docenteCursoToolStripMenuItem.Text = "Docente a curso";
            parametrosToolStripMenuItem.Click += parametrosToolStripMenuItem_Click;
            programaEstudioToolStripMenuItem.Click += programaEstudioToolStripMenuItem_Click;
            cursosToolStripMenuItem.Click += cursosToolStripMenuItem_Click;
            alumnosToolStripMenuItem.Click += alumnosToolStripMenuItem_Click;
            docentesToolStripMenuItem.Click += docentesToolStripMenuItem_Click;
            alumnoCursoToolStripMenuItem.Click += alumnoCursoToolStripMenuItem_Click;
            docenteCursoToolStripMenuItem.Click += docenteCursoToolStripMenuItem_Click;
            reporteNotasToolStripMenuItem.Click += reporteNotasToolStripMenuItem_Click;
            reporteAsistenciaToolStripMenuItem.Click += reporteAsistenciaToolStripMenuItem_Click;
            registroEvaluacionToolStripMenuItem.Click += registroEvaluacionToolStripMenuItem_Click;
            notasToolStripMenuItem.Text = "Notas";
            registroNotasToolStripMenuItem.Text = "Notas y Asistencia";
            asistenciaToolStripMenuItem.Text = "Asistencia (acceso directo)";
            registroNotasToolStripMenuItem.Click += (s, e) => AbrirRegistro(false);
            asistenciaToolStripMenuItem.Click += (s, e) => AbrirRegistro(true);

            bool esAdministrador = usuario != null && usuario.Rol == "Administrador";
            bool esDocente = usuario != null && usuario.Rol == "Docente";
            archivoToolStripMenuItem.Visible = esAdministrador;
            mantenimientoToolStripMenuItem.Visible = esAdministrador;
            gestionToolStripMenuItem.Visible = esAdministrador;
            notasToolStripMenuItem.Visible = esAdministrador || esDocente;
            reporteToolStripMenuItem.Visible = usuario != null;
            registroEvaluacionToolStripMenuItem.Visible = esAdministrador || esDocente;
            registroNotasToolStripMenuItem.Visible = esAdministrador || esDocente;
            asistenciaToolStripMenuItem.Visible = esAdministrador || esDocente;
        }

        private void AbrirRegistro(bool abrirAsistencia)
        {
            if (usuario == null) return;
            using (FormRegistroNotasAsistencia formulario = new FormRegistroNotasAsistencia(usuario, abrirAsistencia))
                formulario.ShowDialog(this);
        }

        private void FormPrincipal_FormClosed(object sender, FormClosedEventArgs e)
        {
            if (usuario == null) return;
            try
            {
                // Ejecutar en el thread pool para evitar deadlock con SynchronizationContext de WinForms
                System.Threading.Tasks.Task.Run(() => new ServicioAcceso().CerrarSesionAsync(usuario))
                    .GetAwaiter().GetResult();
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
            if (usuario == null) return;
            using (FormInstitucion formulario = new FormInstitucion(usuario)) formulario.ShowDialog(this);
        }

        private void programaEstudioToolStripMenuItem_Click(object sender, EventArgs e)
        {
            using (FormProgramasEstudio formulario = new FormProgramasEstudio()) formulario.ShowDialog(this);
        }

        private void cursosToolStripMenuItem_Click(object sender, EventArgs e)
        {
            using (FormCursos formulario = new FormCursos()) formulario.ShowDialog(this);
        }

        private void alumnosToolStripMenuItem_Click(object sender, EventArgs e)
        {
            using (FormAlumnos formulario = new FormAlumnos()) formulario.ShowDialog(this);
        }

        private void docentesToolStripMenuItem_Click(object sender, EventArgs e)
        {
            using (FormDocentes formulario = new FormDocentes()) formulario.ShowDialog(this);
        }

        private void alumnoCursoToolStripMenuItem_Click(object sender, EventArgs e)
        {
            using (FormGestionAlumnoCurso formulario = new FormGestionAlumnoCurso(usuario)) formulario.ShowDialog(this);
        }

        private void docenteCursoToolStripMenuItem_Click(object sender, EventArgs e)
        {
            using (FormGestionDocenteCurso formulario = new FormGestionDocenteCurso(usuario)) formulario.ShowDialog(this);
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

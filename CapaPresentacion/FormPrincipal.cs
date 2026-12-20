using System;
using System.Windows.Forms;

namespace CapaPresentacion
{
    public partial class FormPrincipal : Form
    {
        public FormPrincipal()
        {
            InitializeComponent();
            Text = "Intranet - Instituto Julio César Tello";
            StartPosition = FormStartPosition.CenterScreen;
            parametrosToolStripMenuItem.Click += parametrosToolStripMenuItem_Click;
            reporteNotasToolStripMenuItem.Click += reporteNotasToolStripMenuItem_Click;
            reporteAsistenciaToolStripMenuItem.Click += reporteAsistenciaToolStripMenuItem_Click;
            registroEvaluacionToolStripMenuItem.Click += registroEvaluacionToolStripMenuItem_Click;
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
            using (FormReporteGeneral formulario = new FormReporteGeneral(esReporteAsistencia))
            {
                formulario.ShowDialog(this);
            }
        }
    }
}

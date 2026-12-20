using System;
using System.Drawing;
using System.IO;
using System.Windows.Forms;
using CapaEntidad;
using CapaNegocios;

namespace CapaPresentacion
{
    public partial class FormParametrosInstituto : Form
    {
        private readonly ServicioAcademico servicio = new ServicioAcademico();

        public FormParametrosInstituto()
        {
            InitializeComponent();
            CargarParametros();
        }

        private void CargarParametros()
        {
            try
            {
                ParametrosInstituto parametros = servicio.ObtenerParametrosInstituto();
                txtNombreInstituto.Text = parametros.NombreInstituto;
                txtSubtitulo.Text = parametros.Subtitulo;
                txtTituloReporte.Text = parametros.TituloReporte;
                txtRutaLogo.Text = parametros.RutaLogo;
                txtProgramaEstudio.Text = string.IsNullOrWhiteSpace(parametros.ProgramaEstudio) ? "DESARROLLO DE SISTEMAS DE INFORMACIÓN" : parametros.ProgramaEstudio;
                txtHorasSemanales.Text = parametros.HorasSemanales;
                txtAula.Text = parametros.Aula;
                txtTurno.Text = string.IsNullOrWhiteSpace(parametros.Turno) ? "NOCTURNO" : parametros.Turno;
                txtPeriodo.Text = string.IsNullOrWhiteSpace(parametros.Periodo) ? "2026 - II" : parametros.Periodo;
                CargarVistaLogo(parametros.RutaLogo);
            }
            catch (IOException ex)
            {
                MostrarError("No se pudieron leer los parámetros del instituto. " + ex.Message);
            }
            catch (UnauthorizedAccessException ex)
            {
                MostrarError("No hay permiso para leer los parámetros del instituto. " + ex.Message);
            }
            catch (InvalidOperationException ex)
            {
                MostrarError("El archivo de parámetros no tiene un formato válido. " + ex.Message);
            }
        }

        private void btnSeleccionarLogo_Click(object sender, EventArgs e)
        {
            if (openFileDialogLogo.ShowDialog(this) != DialogResult.OK)
            {
                return;
            }

            txtRutaLogo.Text = openFileDialogLogo.FileName;
            CargarVistaLogo(txtRutaLogo.Text);
        }

        private void btnGuardar_Click(object sender, EventArgs e)
        {
            if (string.IsNullOrWhiteSpace(txtNombreInstituto.Text) ||
                string.IsNullOrWhiteSpace(txtTituloReporte.Text))
            {
                MostrarError("Ingresa el nombre del instituto y el título del reporte.");
                return;
            }

            if (!string.IsNullOrWhiteSpace(txtRutaLogo.Text) && !File.Exists(txtRutaLogo.Text))
            {
                MostrarError("La ruta del logotipo no existe. Selecciona una imagen válida o deja el campo vacío.");
                return;
            }

            ParametrosInstituto parametros = new ParametrosInstituto
            {
                NombreInstituto = txtNombreInstituto.Text.Trim(),
                Subtitulo = txtSubtitulo.Text.Trim(),
                TituloReporte = txtTituloReporte.Text.Trim(),
                RutaLogo = txtRutaLogo.Text.Trim(),
                ProgramaEstudio = txtProgramaEstudio.Text.Trim(),
                HorasSemanales = txtHorasSemanales.Text.Trim(),
                Aula = txtAula.Text.Trim(),
                Turno = txtTurno.Text.Trim(),
                Periodo = txtPeriodo.Text.Trim()
            };

            try
            {
                servicio.GuardarParametrosInstituto(parametros);
                lblAviso.Text = "Parámetros guardados.";
            }
            catch (IOException ex)
            {
                MostrarError("No se pudieron guardar los parámetros. " + ex.Message);
            }
            catch (UnauthorizedAccessException ex)
            {
                MostrarError("No hay permiso para guardar los parámetros. " + ex.Message);
            }
            catch (InvalidOperationException ex)
            {
                MostrarError("No se pudieron serializar los parámetros. " + ex.Message);
            }
        }

        private void CargarVistaLogo(string ruta)
        {
            if (string.IsNullOrWhiteSpace(ruta))
            {
                LimpiarVistaLogo();
                return;
            }

            if (!File.Exists(ruta))
            {
                txtRutaLogo.Clear();
                LimpiarVistaLogo();
                MostrarError("La ruta del logotipo no existe. Selecciona una imagen válida o deja el campo vacío.");
                return;
            }

            try
            {
                using (Image imagen = Image.FromFile(ruta))
                {
                    Image anterior = picLogo.Image;
                    picLogo.Image = new Bitmap(imagen);
                    if (anterior != null)
                    {
                        anterior.Dispose();
                    }
                }
            }
            catch (ArgumentException ex)
            {
                txtRutaLogo.Clear();
                LimpiarVistaLogo();
                MostrarError("El archivo seleccionado no es una imagen válida. " + ex.Message);
            }
            catch (OutOfMemoryException ex)
            {
                txtRutaLogo.Clear();
                LimpiarVistaLogo();
                MostrarError("No se pudo cargar la imagen seleccionada. " + ex.Message);
            }
            catch (IOException ex)
            {
                txtRutaLogo.Clear();
                LimpiarVistaLogo();
                MostrarError("No se pudo leer el logotipo. " + ex.Message);
            }
            catch (UnauthorizedAccessException ex)
            {
                txtRutaLogo.Clear();
                LimpiarVistaLogo();
                MostrarError("No hay permiso para leer el logotipo. " + ex.Message);
            }
        }

        private void LimpiarVistaLogo()
        {
            if (picLogo.Image != null)
            {
                picLogo.Image.Dispose();
                picLogo.Image = null;
            }
        }

        private void MostrarError(string mensaje)
        {
            lblAviso.Text = mensaje;
        }
    }
}

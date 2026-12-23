using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.IO;
using System.Linq;
using System.Windows.Forms;
using CapaEntidad;
using CapaNegocios;
using Microsoft.Reporting.WinForms;

namespace CapaPresentacion
{
    public partial class FormReporteGeneral : Form
    {
        private readonly ServicioAcademico servicio = new ServicioAcademico();
        // servicioParametros eliminado — era una segunda instancia idéntica innecesaria.
        private readonly bool esReporteAsistencia;
        private readonly UsuarioSesion usuario;
        private List<ReporteGeneral> filas = new List<ReporteGeneral>();
        private ParametrosInstituto parametrosInstituto;

        private sealed class UnidadReporte
        {
            public string Codigo { get; set; }
            public string Nombre { get; set; }
        }

        public FormReporteGeneral(bool esReporteAsistencia, UsuarioSesion usuario)
        {
            if (usuario == null)
            {
                throw new ArgumentNullException(nameof(usuario));
            }

            InitializeComponent();
            this.usuario = usuario;
            this.esReporteAsistencia = esReporteAsistencia;
            Text = esReporteAsistencia ? "Registro de evaluación y asistencia" : "Registro de evaluación y notas";
            lblTitulo.Text = Text;
            cmbUnidad.SelectedIndexChanged += cmbUnidad_SelectedIndexChanged;
            Load += FormReporteGeneral_Load;
        }

        private void FormReporteGeneral_Load(object sender, EventArgs e)
        {
            try
            {
                parametrosInstituto = servicio.ObtenerParametrosInstituto();
                lblNombreInstituto.Text = parametrosInstituto.NombreInstituto;
                lblSubtituloInstituto.Text = parametrosInstituto.Subtitulo;
                CargarReporte();
            }
            catch (SqlException ex)
            {
                RegistroErrores.Registrar(ex);
                MostrarError("No se pudieron leer los datos institucionales desde la base de datos.");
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
                MostrarError("No se pudo cargar la configuración del reporte. " + ex.Message);
            }
        }

        private void btnActualizar_Click(object sender, EventArgs e)
        {
            CargarReporte();
        }

        private void CargarReporte()
        {
            btnExportarPdf.Enabled = false;
            btnExportarExcel.Enabled = false;
            lblAviso.Text = "Consultando el reporte...";

            try
            {
                filas = servicio.ObtenerReporteGeneral(usuario.UsuarioId, usuario.Rol);
                CargarUnidades();
                MostrarFilasSeleccionadas();
            }
            catch (SqlException ex)
            {
                filas.Clear();
                dgvReporte.DataSource = null;
                cmbUnidad.DataSource = null;
                MostrarError("No se pudo consultar dbo.sp_ReporteGeneral. " + ex.Message);
            }
            catch (InvalidOperationException ex)
            {
                filas.Clear();
                dgvReporte.DataSource = null;
                cmbUnidad.DataSource = null;
                MostrarError("El resultado de dbo.sp_ReporteGeneral no tiene el formato esperado. " + ex.Message);
            }
        }

        private void CargarUnidades()
        {
            string codigoSeleccionado = cmbUnidad.SelectedValue as string;
            List<UnidadReporte> unidades = filas
                .GroupBy(fila => fila.UnidadCodigo)
                .Select(grupo => grupo.First())
                .OrderBy(fila => fila.Unidad)
                .Select(fila => new UnidadReporte { Codigo = fila.UnidadCodigo, Nombre = fila.Unidad })
                .ToList();

            cmbUnidad.DataSource = null;
            cmbUnidad.DisplayMember = "Nombre";
            cmbUnidad.ValueMember = "Codigo";
            cmbUnidad.DataSource = unidades;
            if (!string.IsNullOrEmpty(codigoSeleccionado))
            {
                cmbUnidad.SelectedValue = codigoSeleccionado;
            }
        }

        private List<ReporteGeneral> ObtenerFilasSeleccionadas()
        {
            string codigoUnidad = cmbUnidad.SelectedValue as string;
            return filas
                .Where(fila => string.IsNullOrEmpty(codigoUnidad) || fila.UnidadCodigo == codigoUnidad)
                .OrderBy(fila => fila.Apellidos)
                .ThenBy(fila => fila.Nombres)
                .ToList();
        }

        private void MostrarFilasSeleccionadas()
        {
            List<ReporteGeneral> seleccionadas = ObtenerFilasSeleccionadas();
            dgvReporte.DataSource = null;
            dgvReporte.DataSource = seleccionadas;
            btnExportarPdf.Enabled = parametrosInstituto != null && seleccionadas.Count > 0;
            btnExportarExcel.Enabled = parametrosInstituto != null && seleccionadas.Count > 0;
            lblAviso.Text = seleccionadas.Count == 0
                ? "No hay registros para la unidad seleccionada."
                : "Registros de la unidad: " + seleccionadas.Count;
        }

        private void cmbUnidad_SelectedIndexChanged(object sender, EventArgs e)
        {
            MostrarFilasSeleccionadas();
        }

        private void btnExportarPdf_Click(object sender, EventArgs e)
        {
            Exportar("PDF", ".pdf", "Documento PDF|*.pdf");
        }

        private void btnExportarExcel_Click(object sender, EventArgs e)
        {
            Exportar("EXCELOPENXML", ".xlsx", "Libro de Excel|*.xlsx");
        }

        private void Exportar(string formato, string extension, string filtro)
        {
            if (ObtenerFilasSeleccionadas().Count == 0)
            {
                MostrarError("No hay registros para exportar en la unidad seleccionada.");
                return;
            }

            using (SaveFileDialog dialogo = new SaveFileDialog())
            {
                dialogo.AddExtension = true;
                dialogo.DefaultExt = extension.TrimStart('.');
                dialogo.FileName = (esReporteAsistencia ? "ReporteAsistencia_" : "ReporteNotas_") +
                    DateTime.Now.ToString("yyyyMMdd_HHmm");
                dialogo.Filter = filtro;
                dialogo.Title = esReporteAsistencia ? "Guardar reporte de asistencia" : "Guardar reporte de notas";

                if (dialogo.ShowDialog(this) != DialogResult.OK)
                {
                    return;
                }

                try
                {
                    byte[] contenido = GenerarArchivo(formato);
                    File.WriteAllBytes(dialogo.FileName, contenido);
                    lblAviso.Text = "Reporte guardado en: " + dialogo.FileName;
                }
                catch (FileNotFoundException ex)
                {
                    MostrarError("El logotipo configurado no está disponible. " + ex.Message);
                }
                catch (IOException ex)
                {
                    MostrarError("No se pudo escribir el archivo. " + ex.Message);
                }
                catch (UnauthorizedAccessException ex)
                {
                    MostrarError("No hay permiso para guardar el archivo seleccionado. " + ex.Message);
                }
                catch (LocalProcessingException ex)
                {
                    MostrarError("No se pudo generar el reporte. " + ex.Message);
                }
                catch (InvalidOperationException ex)
                {
                    MostrarError("La definición del reporte no es válida. " + ex.Message);
                }
            }
        }

        private byte[] GenerarArchivo(string formato)
        {
            List<ReporteGeneral> seleccionadas = ObtenerFilasSeleccionadas();

            using (LocalReport reporte = new LocalReport())
            {
                reporte.ReportPath = Path.Combine(Application.StartupPath, "Reportes", "ReporteGeneral.rdlc");
                reporte.DataSources.Add(new ReportDataSource("ReporteGeneralDataSet", CrearTablaReporte(seleccionadas)));
                reporte.EnableExternalImages = true;
                reporte.SetParameters(new ReportParameter[]
                {
                    new ReportParameter("NombreInstituto", parametrosInstituto.NombreInstituto ?? string.Empty),
                    new ReportParameter("SubtituloInstituto", parametrosInstituto.Subtitulo ?? string.Empty),
                    new ReportParameter("TituloReporte", parametrosInstituto.TituloReporte ?? string.Empty),
                    new ReportParameter("TipoReporte", esReporteAsistencia ? "Asistencia" : "Notas"),
                    new ReportParameter("RutaLogo", string.Empty)
                });

                string tipoContenido;
                string codificacion;
                string extension;
                string[] flujos;
                Warning[] advertencias;
                return reporte.Render(formato, null, out tipoContenido, out codificacion, out extension, out flujos, out advertencias);
            }
        }

        private DataTable CrearTablaReporte(List<ReporteGeneral> seleccionadas)
        {
            DataTable tabla = new DataTable("ReporteGeneralDataSet");
            tabla.Columns.Add("NroOrden", typeof(int));
            tabla.Columns.Add("CodigoEstudiante", typeof(string));
            tabla.Columns.Add("NombreCompleto", typeof(string));
            tabla.Columns.Add("UnidadCodigo", typeof(string));
            tabla.Columns.Add("Unidad", typeof(string));
            tabla.Columns.Add("NotaFinal", typeof(decimal));
            tabla.Columns.Add("Promedio", typeof(decimal));
            tabla.Columns.Add("Recuperacion", typeof(string));
            tabla.Columns.Add("Faltas", typeof(int));
            tabla.Columns.Add("PorcentajeInasistencia", typeof(decimal));
            tabla.Columns.Add("AsistenciaDetalle", typeof(string));
            tabla.Columns.Add("IndicadoresLogro", typeof(string));
            tabla.Columns.Add("EstadoFinal", typeof(string));

            for (int indice = 0; indice < seleccionadas.Count; indice++)
            {
                ReporteGeneral fila = seleccionadas[indice];
                DataRow nuevaFila = tabla.NewRow();
                nuevaFila["NroOrden"] = indice + 1;
                nuevaFila["CodigoEstudiante"] = fila.CodigoEstudiante ?? string.Empty;
                nuevaFila["NombreCompleto"] = fila.NombreCompleto;
                nuevaFila["UnidadCodigo"] = fila.UnidadCodigo ?? string.Empty;
                nuevaFila["Unidad"] = fila.Unidad ?? string.Empty;
                nuevaFila["NotaFinal"] = fila.NotaFinal.HasValue ? (object)fila.NotaFinal.Value : DBNull.Value;
                nuevaFila["Promedio"] = fila.Promedio.HasValue ? (object)fila.Promedio.Value : DBNull.Value;
                nuevaFila["Recuperacion"] = string.Empty;
                nuevaFila["Faltas"] = fila.Faltas.HasValue ? (object)fila.Faltas.Value : DBNull.Value;
                nuevaFila["PorcentajeInasistencia"] = fila.PorcentajeInasistencia.HasValue ? (object)fila.PorcentajeInasistencia.Value : DBNull.Value;
                nuevaFila["AsistenciaDetalle"] = fila.AsistenciaDetalle ?? string.Empty;
                nuevaFila["IndicadoresLogro"] = fila.IndicadoresLogro ?? string.Empty;
                nuevaFila["EstadoFinal"] = fila.EstadoFinal ?? string.Empty;
                tabla.Rows.Add(nuevaFila);
            }

            return tabla;
        }

        private void MostrarError(string mensaje)
        {
            lblAviso.Text = mensaje;
            MessageBox.Show(this, mensaje, "Reporte", MessageBoxButtons.OK, MessageBoxIcon.Error);
        }
    }
}

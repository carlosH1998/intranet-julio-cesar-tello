using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.IO;
using System.Windows.Forms;
using CapaEntidad;
using CapaNegocios;
using Microsoft.Reporting.WinForms;

namespace CapaPresentacion
{
    public class FormRegistroEvaluacion : Form
    {
        private readonly ServicioAcademico servicio = new ServicioAcademico();
        private readonly ComboBox comboSeccion = new ComboBox();
        private readonly Button btnVistaPrevia = new Button();
        private readonly Button btnExportarPdf = new Button();
        private readonly Label lblAviso = new Label();
        private ParametrosInstituto parametrosInstituto;

        public FormRegistroEvaluacion()
        {
            Text = "Registro de evaluación";
            StartPosition = FormStartPosition.CenterParent;
            FormBorderStyle = FormBorderStyle.FixedDialog;
            MaximizeBox = false;
            MinimizeBox = false;
            ClientSize = new System.Drawing.Size(760, 220);

            Label lblTitulo = new Label
            {
                AutoSize = true,
                Font = new System.Drawing.Font("Segoe UI", 16F, System.Drawing.FontStyle.Bold),
                Location = new System.Drawing.Point(24, 20),
                Text = "Generar registro de evaluación"
            };
            Label lblSeccion = new Label
            {
                AutoSize = true,
                Location = new System.Drawing.Point(27, 82),
                Text = "Unidad / sección:"
            };

            comboSeccion.DropDownStyle = ComboBoxStyle.DropDownList;
            comboSeccion.Location = new System.Drawing.Point(145, 78);
            comboSeccion.Size = new System.Drawing.Size(585, 24);
            comboSeccion.Anchor = AnchorStyles.Top | AnchorStyles.Left | AnchorStyles.Right;

            btnVistaPrevia.Enabled = false;
            btnVistaPrevia.Location = new System.Drawing.Point(330, 125);
            btnVistaPrevia.Size = new System.Drawing.Size(190, 36);
            btnVistaPrevia.Text = "Vista previa";
            btnVistaPrevia.Click += btnVistaPrevia_Click;

            btnExportarPdf.Enabled = false;
            btnExportarPdf.Location = new System.Drawing.Point(535, 125);
            btnExportarPdf.Size = new System.Drawing.Size(195, 36);
            btnExportarPdf.Text = "Exportar PDF";
            btnExportarPdf.Click += btnExportarPdf_Click;

            lblAviso.AutoSize = false;
            lblAviso.Location = new System.Drawing.Point(27, 174);
            lblAviso.Size = new System.Drawing.Size(703, 32);
            lblAviso.Text = "Selecciona una sección para generar el formato.";

            Controls.Add(lblTitulo);
            Controls.Add(lblSeccion);
            Controls.Add(comboSeccion);
            Controls.Add(btnVistaPrevia);
            Controls.Add(btnExportarPdf);
            Controls.Add(lblAviso);
            Load += FormRegistroEvaluacion_Load;
        }

        private void FormRegistroEvaluacion_Load(object sender, EventArgs e)
        {
            try
            {
                parametrosInstituto = servicio.ObtenerParametrosInstituto();
                List<SeccionReporte> secciones = servicio.ObtenerSeccionesReporte();
                comboSeccion.DataSource = secciones;
                comboSeccion.DisplayMember = "Descripcion";
                comboSeccion.ValueMember = "Id";
                btnVistaPrevia.Enabled = secciones.Count > 0;
                btnExportarPdf.Enabled = secciones.Count > 0;
                lblAviso.Text = secciones.Count == 0
                    ? "No hay secciones activas disponibles."
                    : "El PDF incluirá notas e inasistencias existentes para la sección seleccionada.";
                // Mostrar conteo preventivo al cambiar selección
                comboSeccion.SelectedIndexChanged += (s2, e2) => ActualizarInfoSeccion();
            }
            catch (SqlException ex)
            {
                MostrarError("No se pudieron consultar las secciones. " + ex.Message);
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

        private void btnVistaPrevia_Click(object sender, EventArgs e)
        {
            List<RegistroEvaluacion> registros = ObtenerRegistrosSeleccionados();
            if (registros == null)
            {
                return;
            }

            string rutaRdlc = Path.Combine(Application.StartupPath, "RegistroEvaluacion.rdlc");

            try
            {
                using (DataTable tabla = CrearTabla(registros))
                using (FormVistaPreviaRegistro vista = new FormVistaPreviaRegistro(
                    rutaRdlc,
                    tabla,
                    CrearParametros(registros[0])))
                {
                    vista.ShowDialog(this);
                }
            }
            catch (LocalProcessingException ex)
            {
                MostrarError("No se pudo mostrar la vista previa. " + ex.Message);
            }
            catch (InvalidOperationException ex)
            {
                MostrarError("La definición del reporte no es válida. " + ex.Message);
            }
        }

        private void btnExportarPdf_Click(object sender, EventArgs e)
        {
            List<RegistroEvaluacion> registros = ObtenerRegistrosSeleccionados();
            if (registros == null)
            {
                return;
            }

            using (SaveFileDialog dialogo = new SaveFileDialog())
            {
                dialogo.AddExtension = true;
                dialogo.DefaultExt = "pdf";
                dialogo.FileName = "RegistroEvaluacion_" + DateTime.Now.ToString("yyyyMMdd_HHmm");
                dialogo.Filter = "Documento PDF|*.pdf";
                dialogo.Title = "Guardar registro de evaluación";

                if (dialogo.ShowDialog(this) != DialogResult.OK)
                {
                    return;
                }

                try
                {
                    byte[] contenido = GenerarPdf(registros);
                    File.WriteAllBytes(dialogo.FileName, contenido);
                    lblAviso.Text = "PDF guardado en: " + dialogo.FileName;
                }
                catch (FileNotFoundException ex)
                {
                    MostrarError("No se encontró la plantilla RegistroEvaluacion.rdlc. " + ex.Message);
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
                    MostrarError("No se pudo generar el PDF. " + ex.Message);
                }
                catch (InvalidOperationException ex)
                {
                    MostrarError("La definición del reporte no es válida. " + ex.Message);
                }
            }
        }

        private List<RegistroEvaluacion> ObtenerRegistrosSeleccionados()
        {
            SeccionReporte seccion = comboSeccion.SelectedItem as SeccionReporte;
            if (seccion == null)
            {
                MostrarError("Selecciona una sección antes de generar el reporte.");
                return null;
            }

            try
            {
                List<RegistroEvaluacion> registros = servicio.ObtenerRegistroEvaluacion(seccion.Id);
                registros.Sort(delegate(RegistroEvaluacion primero, RegistroEvaluacion segundo)
                {
                    return StringComparer.CurrentCultureIgnoreCase.Compare(primero.NombreCompleto, segundo.NombreCompleto);
                });

                if (registros.Count > 40)
                {
                    MostrarError("El formato oficial admite hasta 40 estudiantes por sección; no se generó un PDF incompleto.");
                    return null;
                }

                if (registros.Count == 0)
                {
                    lblAviso.Text = "La sección seleccionada no tiene matrículas activas para incluir.";
                    return null;
                }

                return registros;
            }
            catch (SqlException ex)
            {
                MostrarError("No se pudo consultar el registro de evaluación. " + ex.Message);
            }
            catch (InvalidOperationException ex)
            {
                MostrarError("El resultado de la consulta del registro no tiene el formato esperado. " + ex.Message);
            }

            return null;
        }

        private DataTable CrearTabla(List<RegistroEvaluacion> registros)
        {
            DataTable tabla = new DataTable("RegistroEvaluacionDataSet");
            tabla.Columns.Add("NroOrden", typeof(int));
            tabla.Columns.Add("CodigoEstudiante", typeof(string));
            tabla.Columns.Add("NombreCompleto", typeof(string));
            tabla.Columns.Add("IndicadoresLogro", typeof(string));
            tabla.Columns.Add("NotaFinal", typeof(decimal));
            tabla.Columns.Add("Promedio", typeof(decimal));
            tabla.Columns.Add("Recuperacion", typeof(string));
            tabla.Columns.Add("Faltas", typeof(int));
            tabla.Columns.Add("PorcentajeInasistencia", typeof(decimal));
            tabla.Columns.Add("AsistenciaDetalle", typeof(string));
            tabla.Columns.Add("EstadoFinal", typeof(string));

            for (int indice = 0; indice < registros.Count; indice++)
            {
                RegistroEvaluacion registro = registros[indice];
                DataRow fila = tabla.NewRow();
                fila["NroOrden"] = indice + 1;
                fila["CodigoEstudiante"] = registro.CodigoEstudiante;
                fila["NombreCompleto"] = registro.NombreCompleto;
                fila["IndicadoresLogro"] = registro.IndicadoresLogro;
                fila["NotaFinal"] = registro.NotaFinal.HasValue ? (object)registro.NotaFinal.Value : DBNull.Value;
                fila["Promedio"] = registro.Promedio.HasValue ? (object)registro.Promedio.Value : DBNull.Value;
                fila["Recuperacion"] = string.Empty;
                fila["Faltas"] = registro.Faltas;
                fila["PorcentajeInasistencia"] = registro.PorcentajeInasistencia.HasValue ? (object)registro.PorcentajeInasistencia.Value : DBNull.Value;
                fila["AsistenciaDetalle"] = registro.AsistenciaDetalle ?? string.Empty;
                fila["EstadoFinal"] = registro.EstadoFinal;
                tabla.Rows.Add(fila);
            }

            while (tabla.Rows.Count < 40)
            {
                DataRow filaVacia = tabla.NewRow();
                filaVacia["NroOrden"] = tabla.Rows.Count + 1;
                filaVacia["CodigoEstudiante"] = string.Empty;
                filaVacia["NombreCompleto"] = string.Empty;
                filaVacia["IndicadoresLogro"] = string.Empty;
                filaVacia["NotaFinal"] = DBNull.Value;
                filaVacia["Promedio"] = DBNull.Value;
                filaVacia["Recuperacion"] = string.Empty;
                filaVacia["Faltas"] = DBNull.Value;
                filaVacia["PorcentajeInasistencia"] = DBNull.Value;
                filaVacia["AsistenciaDetalle"] = string.Empty;
                filaVacia["EstadoFinal"] = string.Empty;
                tabla.Rows.Add(filaVacia);
            }

            return tabla;
        }

        private byte[] GenerarPdf(List<RegistroEvaluacion> registros)
        {
            DataTable tabla = CrearTabla(registros);
            using (LocalReport reporte = new LocalReport())
            {
                ConfigurarReporte(reporte, tabla, CrearParametros(registros[0]));
                string tipoContenido;
                string codificacion;
                string extension;
                string[] flujos;
                Warning[] advertencias;
                return reporte.Render("PDF", null, out tipoContenido, out codificacion, out extension, out flujos, out advertencias);
            }
        }

        private ReportParameter[] CrearParametros(RegistroEvaluacion cabecera)
        {
            return new ReportParameter[]
                {
                    new ReportParameter("NombreInstituto", parametrosInstituto.NombreInstituto ?? string.Empty),
                    new ReportParameter("SubtituloInstituto", parametrosInstituto.Subtitulo ?? string.Empty),
                    new ReportParameter("Titulo", parametrosInstituto.TituloReporte ?? "REGISTRO DE EVALUACIÓN Y NOTAS"),
                    new ReportParameter("Unidad", cabecera.CodigoUnidad + " - " + cabecera.Unidad),
                    new ReportParameter("Periodo", string.IsNullOrWhiteSpace(parametrosInstituto.Periodo) ? cabecera.Periodo : parametrosInstituto.Periodo),
                    new ReportParameter("Seccion", cabecera.Seccion),
                    new ReportParameter("Docente", cabecera.Docente),
                    new ReportParameter("ProgramaEstudio", string.IsNullOrWhiteSpace(parametrosInstituto.ProgramaEstudio) ? cabecera.ProgramaEstudio : parametrosInstituto.ProgramaEstudio),
                    new ReportParameter("ModuloNumero", cabecera.ModuloCodigo ?? string.Empty),
                    new ReportParameter("ModuloDenominacion", cabecera.ModuloNombre ?? string.Empty),
                    new ReportParameter("Semestre", cabecera.Semestre.HasValue ? cabecera.Semestre.Value.ToString() : string.Empty),
                    new ReportParameter("Creditos", cabecera.Creditos.HasValue ? cabecera.Creditos.Value.ToString() : string.Empty),
                    new ReportParameter("HorasTotales", cabecera.HorasTotales.HasValue ? cabecera.HorasTotales.Value.ToString() : string.Empty),
                    new ReportParameter("HorasSemanales", parametrosInstituto.HorasSemanales ?? string.Empty),
                    new ReportParameter("Aula", parametrosInstituto.Aula ?? string.Empty),
                    new ReportParameter("Turno", parametrosInstituto.Turno ?? string.Empty),
                    new ReportParameter("FechaLugar", "Villa El Salvador, " + DateTime.Now.ToString("MMMM yyyy", new System.Globalization.CultureInfo("es-PE"))),
                    new ReportParameter("LogoPeru", Path.Combine(Application.StartupPath, "Resources", "LogoPeru.jpeg")),
                    new ReportParameter("LogoDrelm", Path.Combine(Application.StartupPath, "Resources", "LogoDrelm.png")),
                    new ReportParameter("LogoInstituto", Path.Combine(Application.StartupPath, "Resources", "LogoInstituto.png"))
                };
        }

        private static void ConfigurarReporte(LocalReport reporte, DataTable tabla, ReportParameter[] parametros)
        {
            reporte.ReportPath = Path.Combine(Application.StartupPath, "RegistroEvaluacion.rdlc");
            reporte.EnableExternalImages = true;
            reporte.DataSources.Add(new ReportDataSource("RegistroEvaluacionDataSet", tabla));
            reporte.SetParameters(parametros);
        }

        private void ActualizarInfoSeccion()
        {
            SeccionReporte seccion = comboSeccion.SelectedItem as SeccionReporte;
            if (seccion == null) return;
            try
            {
                List<RegistroEvaluacion> registros = servicio.ObtenerRegistroEvaluacion(seccion.Id);
                int total = registros.Count;
                if (total == 0)
                    lblAviso.Text = "La sección seleccionada no tiene matrículas activas.";
                else if (total > 40)
                    lblAviso.Text = $"⚠  Esta sección tiene {total} alumnos. El formato PDF admite máximo 40; no se podrá generar el acta.";
                else
                    lblAviso.Text = $"✔  {total} alumno(s) matriculados. El PDF puede generarse correctamente.";
            }
            catch { /* silenciar: el error se mostrará al intentar generar */ }
        }

        private void MostrarError(string mensaje)
        {
            lblAviso.Text = mensaje;
            MessageBox.Show(this, mensaje, "Registro de evaluación", MessageBoxButtons.OK, MessageBoxIcon.Error);
        }

        private sealed class FormVistaPreviaRegistro : Form
        {
            public FormVistaPreviaRegistro(string rutaReporte, DataTable tabla, ReportParameter[] parametros)
            {
                Text = "Vista previa - Registro de evaluación";
                StartPosition = FormStartPosition.CenterParent;
                WindowState = FormWindowState.Maximized;

                ReportViewer visor = new ReportViewer
                {
                    Dock = DockStyle.Fill,
                    ProcessingMode = ProcessingMode.Local
                };
                visor.LocalReport.ReportPath = rutaReporte;
                visor.LocalReport.EnableExternalImages = true;
                visor.LocalReport.DataSources.Add(new ReportDataSource("RegistroEvaluacionDataSet", tabla));
                visor.LocalReport.SetParameters(parametros);
                visor.SetDisplayMode(DisplayMode.PrintLayout);
                visor.ZoomMode = ZoomMode.PageWidth;
                Controls.Add(visor);
                visor.RefreshReport();
            }
        }

        // InitializeComponent eliminado: este formulario construye su UI
        // íntegramente en el constructor y no usa el designer de WinForms.
        // El método generado por el designer sobreescribía ClientSize y
        // causaba que la ventana se abriera con un tamaño incorrecto.
    }
}

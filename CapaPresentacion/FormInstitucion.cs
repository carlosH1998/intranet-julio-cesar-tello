using System;
using System.Collections.Generic;
using System.Data.SqlClient;
using System.Drawing;
using System.Threading.Tasks;
using System.Windows.Forms;
using CapaEntidad;
using CapaNegocios;

namespace CapaPresentacion
{
    public sealed class FormInstitucion : Form
    {
        private readonly ServicioAcademico servicio = new ServicioAcademico();
        private readonly UsuarioSesion usuario;
        private readonly Dictionary<string, TextBox> campos = new Dictionary<string, TextBox>();
        private readonly Label aviso = new Label();
        private readonly Button guardar = new Button();
        private bool cargando;

        public FormInstitucion(UsuarioSesion usuario)
        {
            if (usuario == null) throw new ArgumentNullException(nameof(usuario));
            this.usuario = usuario;
            ConstruirInterfaz();
            Load += FormInstitucion_Load;
        }

        private void ConstruirInterfaz()
        {
            Text = "Datos de la institución";
            StartPosition = FormStartPosition.CenterParent;
            FormBorderStyle = FormBorderStyle.Sizable;
            MinimumSize = new Size(760, 650);
            ClientSize = new Size(900, 760);
            AutoScaleMode = AutoScaleMode.Font;
            Font = new Font("Segoe UI", 9.5F);
            BackColor = Color.FromArgb(241, 245, 249);

            Panel encabezado = new Panel { Dock = DockStyle.Top, Height = 112, BackColor = Color.FromArgb(15, 42, 74), Padding = new Padding(28, 20, 28, 14) };
            Label titulo = new Label { Text = "Institución", Dock = DockStyle.Top, Height = 38, Font = new Font("Segoe UI", 20F, FontStyle.Bold), ForeColor = Color.White };
            Label subtitulo = new Label { Text = "Administra los datos institucionales que utiliza la intranet y sus reportes.", Dock = DockStyle.Top, Height = 28, Font = new Font("Segoe UI", 9.5F), ForeColor = Color.FromArgb(219, 229, 240) };
            encabezado.Controls.Add(subtitulo);
            encabezado.Controls.Add(titulo);

            Panel pie = new Panel { Dock = DockStyle.Bottom, Height = 74, BackColor = Color.White, Padding = new Padding(24, 12, 24, 12) };
            guardar.Text = "Guardar cambios";
            guardar.Dock = DockStyle.Right;
            guardar.Width = 160;
            guardar.Height = 42;
            guardar.FlatStyle = FlatStyle.Flat;
            guardar.FlatAppearance.BorderSize = 0;
            guardar.BackColor = Color.FromArgb(15, 80, 135);
            guardar.ForeColor = Color.White;
            guardar.Font = new Font("Segoe UI", 9.5F, FontStyle.Bold);
            guardar.Cursor = Cursors.Hand;
            guardar.Click += guardar_Click;
            aviso.Dock = DockStyle.Fill;
            aviso.TextAlign = ContentAlignment.MiddleLeft;
            aviso.ForeColor = Color.FromArgb(22, 101, 52);
            aviso.Padding = new Padding(4, 0, 12, 0);
            pie.Controls.Add(aviso);
            pie.Controls.Add(guardar);

            Panel desplazable = new Panel { Dock = DockStyle.Fill, AutoScroll = true, Padding = new Padding(24) };
            TableLayoutPanel formulario = new TableLayoutPanel
            {
                Dock = DockStyle.Top,
                AutoSize = true,
                ColumnCount = 2,
                RowCount = 6,
                BackColor = Color.White,
                Padding = new Padding(22),
                CellBorderStyle = TableLayoutPanelCellBorderStyle.None
            };
            formulario.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 50F));
            formulario.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 50F));
            for (int fila = 0; fila < 6; fila++) formulario.RowStyles.Add(new RowStyle(SizeType.Absolute, fila >= 2 ? 112F : 82F));
            formulario.Controls.Add(CrearCampo("Nombre oficial", "Institucion_Nombre", false), 0, 0);
            formulario.Controls.Add(CrearCampo("Código modular", "Institucion_CodigoModular", false), 1, 0);
            formulario.Controls.Add(CrearCampo("Correo institucional", "Institucion_Correo", false), 0, 1);
            formulario.Controls.Add(CrearCampo("Teléfonos institucionales", "Institucion_Telefonos", false), 1, 1);
            formulario.Controls.Add(CrearCampo("Dirección", "Institucion_Direccion", true), 0, 2);
            formulario.Controls.Add(CrearCampo("Director general", "Institucion_DirectorGeneral", false), 1, 2);
            formulario.Controls.Add(CrearCampo("Horario de atención", "Institucion_HorarioAtencion", true), 0, 3);
            formulario.Controls.Add(CrearCampo("Sitio web oficial", "Institucion_SitioWeb", false), 1, 3);
            formulario.Controls.Add(CrearCampo("Turnos", "Institucion_Turnos", false), 0, 4);
            formulario.Controls.Add(CrearCampo("Nivel y duración", "Institucion_NivelDuracion", true), 1, 4);
            formulario.Controls.Add(CrearCampo("Normativa académica", "Institucion_NormativaLAG", true), 0, 5);
            desplazable.Controls.Add(formulario);
            Controls.Add(desplazable);
            Controls.Add(pie);
            Controls.Add(encabezado);
            AcceptButton = guardar;
        }

        private Control CrearCampo(string etiqueta, string clave, bool multilinea)
        {
            Panel grupo = new Panel { Dock = DockStyle.Fill, Padding = new Padding(7, 5, 7, 5), BackColor = Color.White };
            Label label = new Label { Text = etiqueta, Dock = DockStyle.Top, Height = 24, ForeColor = Color.FromArgb(51, 65, 85), Font = new Font("Segoe UI", 9F, FontStyle.Bold) };
            TextBox campo = new TextBox
            {
                Dock = DockStyle.Fill,
                Multiline = multilinea,
                ScrollBars = multilinea ? ScrollBars.Vertical : ScrollBars.None,
                MaxLength = 200,
                Font = new Font("Segoe UI", 9.5F),
                BorderStyle = BorderStyle.FixedSingle,
                Tag = clave
            };
            campos.Add(clave, campo);
            grupo.Controls.Add(campo);
            grupo.Controls.Add(label);
            return grupo;
        }

        private async void FormInstitucion_Load(object sender, EventArgs e)
        {
            cargando = true;
            guardar.Enabled = false;
            try
            {
                ParametrosInstituto datos = await Task.Run(() => servicio.ObtenerParametrosInstituto());
                CargarCampo("Institucion_Nombre", datos.NombreInstituto);
                CargarCampo("Institucion_CodigoModular", datos.CodigoModular);
                CargarCampo("Institucion_Correo", datos.CorreoInstitucional);
                CargarCampo("Institucion_Telefonos", datos.Telefonos);
                CargarCampo("Institucion_Direccion", datos.Direccion);
                CargarCampo("Institucion_DirectorGeneral", datos.DirectorGeneral);
                CargarCampo("Institucion_HorarioAtencion", datos.HorarioAtencion);
                CargarCampo("Institucion_SitioWeb", datos.SitioWeb);
                CargarCampo("Institucion_Turnos", datos.TurnosInstitucionales);
                CargarCampo("Institucion_NivelDuracion", datos.NivelDuracion);
                CargarCampo("Institucion_NormativaLAG", datos.Normativa);
                MostrarAviso("Datos cargados desde la base institucional.", false);
            }
            catch (SqlException ex)
            {
                RegistroErrores.Registrar(ex);
                MostrarAviso("No se pudieron cargar los datos de la institución. Verifica la conexión a la base de datos.", true);
            }
            catch (InvalidOperationException ex)
            {
                RegistroErrores.Registrar(ex);
                MostrarAviso("No se pudieron cargar los datos de la institución. Verifica la configuración del sistema.", true);
            }
            finally
            {
                cargando = false;
                guardar.Enabled = true;
            }
        }

        private async void guardar_Click(object sender, EventArgs e)
        {
            if (cargando) return;
            string nombre = ObtenerCampo("Institucion_Nombre");
            if (string.IsNullOrWhiteSpace(nombre))
            {
                MostrarAviso("El nombre oficial de la institución es obligatorio.", true);
                campos["Institucion_Nombre"].Focus();
                return;
            }
            foreach (KeyValuePair<string, TextBox> campo in campos)
            {
                if (campo.Value.Text.Trim().Length > 200)
                {
                    MostrarAviso("Cada dato institucional debe tener como máximo 200 caracteres.", true);
                    campo.Value.Focus();
                    return;
                }
            }

            ParametrosInstituto datos = new ParametrosInstituto
            {
                NombreInstituto = nombre,
                CodigoModular = ObtenerCampo("Institucion_CodigoModular"),
                CorreoInstitucional = ObtenerCampo("Institucion_Correo"),
                Telefonos = ObtenerCampo("Institucion_Telefonos"),
                Direccion = ObtenerCampo("Institucion_Direccion"),
                DirectorGeneral = ObtenerCampo("Institucion_DirectorGeneral"),
                HorarioAtencion = ObtenerCampo("Institucion_HorarioAtencion"),
                SitioWeb = ObtenerCampo("Institucion_SitioWeb"),
                TurnosInstitucionales = ObtenerCampo("Institucion_Turnos"),
                NivelDuracion = ObtenerCampo("Institucion_NivelDuracion"),
                Normativa = ObtenerCampo("Institucion_NormativaLAG")
            };

            guardar.Enabled = false;
            try
            {
                await Task.Run(() => servicio.GuardarParametrosInstituto(datos, usuario.UsuarioId));
                MostrarAviso("Cambios institucionales guardados correctamente.", false);
            }
            catch (SqlException ex)
            {
                RegistroErrores.Registrar(ex);
                MostrarAviso("No se pudieron guardar los cambios institucionales. Inténtalo nuevamente.", true);
            }
            catch (InvalidOperationException ex)
            {
                RegistroErrores.Registrar(ex);
                MostrarAviso("No se pudieron guardar los cambios institucionales. Verifica la configuración del sistema.", true);
            }
            finally
            {
                guardar.Enabled = true;
            }
        }

        private void CargarCampo(string clave, string valor)
        {
            campos[clave].Text = valor ?? string.Empty;
        }

        private string ObtenerCampo(string clave)
        {
            return campos[clave].Text.Trim();
        }

        private void MostrarAviso(string texto, bool error)
        {
            aviso.Text = texto;
            aviso.ForeColor = error ? Color.FromArgb(153, 27, 27) : Color.FromArgb(22, 101, 52);
        }
    }
}

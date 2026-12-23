using System;
using System.Collections.Generic;
using System.Data;
using System.Drawing;
using System.IO;
using System.Linq;
using System.Reflection;
using System.Text;
using System.Windows.Forms;
using CapaEntidad;
using CapaNegocios;

namespace CapaPresentacion
{
    // =========================================================================
    //  TEMA COMPARTIDO — colores, fuentes, botones y grillas uniformes
    // =========================================================================
    internal static class EstilosUI
    {
        public static readonly Color Fondo = Color.FromArgb(244, 247, 251);
        public static readonly Color Panel = Color.White;
        public static readonly Color Titulo = Color.FromArgb(27, 49, 75);
        public static readonly Color Subtitulo = Color.FromArgb(80, 98, 118);
        public static readonly Color EncabezadoGrilla = Color.FromArgb(232, 239, 246);
        public static readonly Color Seleccion = Color.FromArgb(214, 235, 232);
        public static readonly Color FilaInactiva = Color.FromArgb(253, 243, 240);
        public static readonly Color FilaActiva = Color.FromArgb(234, 250, 246);
        public static readonly Color Verde = Color.FromArgb(22, 125, 112);      // acción primaria
        public static readonly Color Azul = Color.FromArgb(43, 91, 142);       // acción secundaria
        public static readonly Color Gris = Color.FromArgb(76, 93, 112);       // acción neutra
        public static readonly Color Rojo = Color.FromArgb(183, 84, 70);      // acción destructiva
        public static readonly Color AmarilloAviso = Color.FromArgb(176, 100, 13);

        public static readonly Font FuenteBase = new Font("Segoe UI", 9F);
        public static readonly Font FuenteCuerpo = new Font("Segoe UI", 9.5F);
        public static readonly Font FuenteBoton = new Font("Segoe UI Semibold", 9F);
        public static readonly Font FuenteEncabezadoGrilla = new Font("Segoe UI Semibold", 9F);
        public static readonly Font FuenteTitulo = new Font("Segoe UI", 16F, FontStyle.Bold);
        public static readonly Font FuentePanel = new Font("Segoe UI Semibold", 10F);

        /// <summary>Botón plano con jerarquía de color y estados hover/disabled.</summary>
        public static Button Boton(string texto, Color color, EventHandler accion)
        {
            Button b = new Button
            {
                Text = texto,
                BackColor = color,
                ForeColor = Color.White,
                FlatStyle = FlatStyle.Flat,
                Height = 36,
                AutoSize = true,
                Padding = new Padding(14, 0, 14, 0),
                Margin = new Padding(0, 0, 10, 0),
                Cursor = Cursors.Hand,
                Font = FuenteBoton
            };
            b.FlatAppearance.BorderSize = 0;
            b.FlatAppearance.MouseOverBackColor = Controlar(color, 18);
            b.EnabledChanged += delegate { b.BackColor = b.Enabled ? color : Color.FromArgb(150, 158, 167); };
            if (accion != null) b.Click += accion;
            return b;
        }

        private static Color Controlar(Color baseColor, int cantidad)
        {
            return Color.FromArgb(
                Math.Min(255, baseColor.R + cantidad),
                Math.Min(255, baseColor.G + cantidad),
                Math.Min(255, baseColor.B + cantidad));
        }

        /// <summary>Grilla estándar con doble buffer, sin parpadeos al filtrar.</summary>
        public static DataGridView Grilla(bool multiSeleccion)
        {
            DataGridView dgv = new DataGridView
            {
                BackgroundColor = Panel,
                BorderStyle = BorderStyle.None,
                AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.Fill,
                AllowUserToAddRows = false,
                AllowUserToDeleteRows = false,
                AllowUserToResizeRows = false,
                ReadOnly = true,
                MultiSelect = multiSeleccion,
                SelectionMode = DataGridViewSelectionMode.FullRowSelect,
                RowHeadersVisible = false,
                EnableHeadersVisualStyles = false,
                Font = FuenteCuerpo
            };
            dgv.RowTemplate.Height = 34;
            dgv.ColumnHeadersDefaultCellStyle.BackColor = EncabezadoGrilla;
            dgv.ColumnHeadersDefaultCellStyle.ForeColor = Titulo;
            dgv.ColumnHeadersDefaultCellStyle.Font = FuenteEncabezadoGrilla;
            dgv.ColumnHeadersHeight = 36;
            dgv.ColumnHeadersDefaultCellStyle.Padding = new Padding(4, 0, 4, 0);
            dgv.DefaultCellStyle.SelectionBackColor = Seleccion;
            dgv.DefaultCellStyle.SelectionForeColor = Titulo;
            dgv.AlternatingRowsDefaultCellStyle.BackColor = Color.FromArgb(248, 250, 253);
            dgv.DataError += delegate (object sender, DataGridViewDataErrorEventArgs e) { e.ThrowException = false; };
            DobleBuffer(dgv);
            return dgv;
        }

        /// <summary>Activa DoubleBuffered por reflexión (propiedad protegida de Control).</summary>
        public static void DobleBuffer(Control control)
        {
            try
            {
                PropertyInfo propiedad = typeof(Control).GetProperty("DoubleBuffered", BindingFlags.Instance | BindingFlags.NonPublic);
                if (propiedad != null) propiedad.SetValue(control, true, null);
            }
            catch { /* best effort: sin doble buffer la grilla solo parpadea */ }
        }

        /// <summary>Encabezado blanco con título grande y subtítulo, acoplado arriba.</summary>
        public static Panel Encabezado(string titulo, string subtitulo)
        {
            Panel enc = new Panel { Dock = DockStyle.Top, Height = 96, BackColor = Panel, Padding = new Padding(24, 12, 14, 6) };
            Label lblTitulo = new Label { Text = titulo, Font = FuenteTitulo, ForeColor = Titulo, Dock = DockStyle.Top, Height = 36 };
            Label lblSub = new Label { Text = subtitulo, ForeColor = Subtitulo, Dock = DockStyle.Fill, Font = FuenteBase, Padding = new Padding(0, 4, 8, 0), AutoEllipsis = true };
            enc.Controls.Add(lblSub);
            enc.Controls.Add(lblTitulo);
            DobleBuffer(enc);
            return enc;
        }

        /// <summary>Combo desplegable estándar.</summary>
        public static ComboBox Combo(int ancho)
        {
            ComboBox c = new ComboBox
            {
                DropDownStyle = ComboBoxStyle.DropDownList,
                Width = ancho,
                Font = FuenteCuerpo,
                FlatStyle = FlatStyle.Flat
            };
            return c;
        }

        /// <summary>Etiqueta de sección de panel (título pequeño en negrita).</summary>
        public static Label TituloPanel(string texto)
        {
            return new Label { Text = texto, Font = FuentePanel, ForeColor = Titulo, Dock = DockStyle.Top, Height = 28 };
        }

        /// <summary>Etiqueta informativa al pie de grilla.</summary>
        public static Label EtiquetaInfo()
        {
            return new Label { Dock = DockStyle.Bottom, Height = 32, ForeColor = Subtitulo, Padding = new Padding(4, 0, 0, 0), TextAlign = ContentAlignment.MiddleLeft, Font = FuenteBase };
        }

        /// <summary>Diálogo modal con esqueleto título/contenido/pie alineado.</summary>
        public static TableLayoutPanel EsqueletoDialogo(Form formulario, string titulo, int anchoEtiqueta, params int[] alturasFilas)
        {
            formulario.Text = titulo;
            formulario.StartPosition = FormStartPosition.CenterParent;
            formulario.FormBorderStyle = FormBorderStyle.FixedDialog;
            formulario.MaximizeBox = false;
            formulario.MinimizeBox = false;
            formulario.ShowInTaskbar = false;
            formulario.BackColor = Fondo;
            formulario.Font = FuenteCuerpo;

            TableLayoutPanel tl = new TableLayoutPanel { Dock = DockStyle.Fill, Padding = new Padding(20), ColumnCount = 2, RowCount = alturasFilas.Length + 1 };
            tl.ColumnStyles.Add(new ColumnStyle(SizeType.Absolute, anchoEtiqueta));
            tl.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 100));
            foreach (int altura in alturasFilas) tl.RowStyles.Add(new RowStyle(SizeType.Absolute, altura));
            tl.RowStyles.Add(new RowStyle(SizeType.Percent, 100));
            formulario.Controls.Add(tl);
            return tl;
        }

        /// <summary>Pie de diálogo con botones primario (derecha) y cancelar.</summary>
        public static Button[] PieDialogo(TableLayoutPanel contenedor, int fila, string textoPrimario, Color colorPrimario, EventHandler alAceptar)
        {
            FlowLayoutPanel pie = new FlowLayoutPanel { Dock = DockStyle.Fill, FlowDirection = FlowDirection.RightToLeft, Padding = new Padding(0, 6, 0, 0), WrapContents = false };
            Button aceptar = new Button { Text = textoPrimario, Width = 140, Height = 34, BackColor = colorPrimario, ForeColor = Color.White, FlatStyle = FlatStyle.Flat, Font = FuenteBoton, Cursor = Cursors.Hand };
            aceptar.FlatAppearance.BorderSize = 0;
            if (alAceptar != null) aceptar.Click += alAceptar;
            Button cancelar = new Button { Text = "Cancelar", DialogResult = DialogResult.Cancel, Width = 100, Height = 34, Font = FuenteBoton };
            pie.Controls.Add(cancelar);   // queda a la derecha del primario
            pie.Controls.Add(aceptar);
            contenedor.Controls.Add(pie, 1, fila);
            return new Button[] { aceptar, cancelar };
        }

        /// <summary>Configura un SplitContainer sin riesgo de SplitterDistance inválida.</summary>
        public static void PrepararSplitter(SplitContainer split)
        {
            split.Panel1MinSize = 0;
            split.Panel2MinSize = 0;
            split.Orientation = Orientation.Vertical;
            split.BackColor = Fondo;
        }

        /// <summary>Ajusta SplitterDistance cuando el ancho real ya es suficiente (Load/Shown/Resize).</summary>
        public static void AjustarSplitter(SplitContainer split, ref bool ajustado)
        {
            if (ajustado || split == null) return;
            int minPanel1 = 300;
            int minPanel2 = 260;
            int ancho = split.Width;
            if (ancho <= minPanel1 + minPanel2 + split.SplitterWidth) return;

            int maxDistancia = ancho - minPanel2 - split.SplitterWidth;
            int distancia = Math.Max(minPanel1, Math.Min((ancho - split.SplitterWidth) / 2, maxDistancia));
            try
            {
                split.SplitterDistance = distancia;
                split.Panel1MinSize = minPanel1;
                split.Panel2MinSize = minPanel2;
                ajustado = true;
            }
            catch (InvalidOperationException)
            {
                // El ancho aún no es válido (DPI/creación temprana): se reintentará en el próximo Resize.
            }
        }

        /// <summary>Selecciona en el combo la Eleccion cuyo Id coincide; si no, índice 0.</summary>
        public static void SeleccionarPorValor(ComboBox combo, string valorId)
        {
            if (combo == null || combo.Items.Count == 0) return;
            for (int i = 0; i < combo.Items.Count; i++)
            {
                Eleccion item = combo.Items[i] as Eleccion;
                if (item != null && string.Equals(item.Id, valorId, StringComparison.OrdinalIgnoreCase)) { combo.SelectedIndex = i; return; }
            }
            combo.SelectedIndex = 0;
        }

        /// <summary>Manejo de errores uniforme para acciones de UI.</summary>
        public static void EjecutarAccion(Form padre, Action accion)
        {
            try { accion(); }
            catch (ArgumentException ex) { MessageBox.Show(padre, ex.Message, "Revisa los datos", MessageBoxButtons.OK, MessageBoxIcon.Warning); }
            catch (InvalidOperationException ex) { MessageBox.Show(padre, ex.Message, "No se pudo completar", MessageBoxButtons.OK, MessageBoxIcon.Information); }
            catch (Exception ex)
            {
                RegistroErrores.Registrar(ex);
                MessageBox.Show(padre, "Ocurrió un error inesperado. El detalle quedó registrado en el log local.",
                    "Error", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }
    }

    // =========================================================================
    //  1. FormMantenimientoAcademico — base de listado CRUD con filtros y atajos
    // =========================================================================
    public abstract class FormMantenimientoAcademico : Form
    {
        private readonly TextBox busqueda = new TextBox();
        private readonly DataGridView grilla;
        private readonly Label estado = new Label();
        private List<object> registros = new List<object>();
        private Dictionary<Guid, object> registrosPorId = new Dictionary<Guid, object>();
        private static readonly Dictionary<Type, PropertyInfo[]> cachePropiedades = new Dictionary<Type, PropertyInfo[]>();

        private Button btnNuevo;
        private Button btnEditar;
        private Button btnDesactivar;
        private Button btnReactivar;
        private Button btnActualizar;
        private Button btnLimpiar;

        protected FormMantenimientoAcademico(string titulo)
        {
            Text = titulo;
            MinimumSize = new Size(820, 540);
            Size = new Size(1120, 700);
            StartPosition = FormStartPosition.CenterParent;
            BackColor = EstilosUI.Fondo;
            Font = EstilosUI.FuenteCuerpo;
            KeyPreview = true;

            grilla = EstilosUI.Grilla(false);
            ConstruirInterfaz(titulo);

            Shown += delegate { Actualizar(); };
            KeyDown += FormMantenimiento_KeyDown;
        }

        protected DataGridView Grilla { get { return grilla; } }
        protected abstract IList<object> Consultar();
        protected abstract void CrearRegistro();
        protected abstract void EditarRegistro(object registro);
        protected abstract void DesactivarRegistro(object registro);
        protected virtual void PrepararGrilla() { }
        protected virtual bool PermiteReactivar { get { return false; } }
        protected virtual void ReactivarRegistro(object registro) { }
        protected virtual bool PermiteEditar { get { return true; } }

        /// <summary>Etiqueta legible del registro para confirmaciones ("Código — Nombre").</summary>
        protected virtual string EtiquetaRegistro(object registro) { return "el registro seleccionado"; }

        /// <summary>Indica si el registro está inactivo/retirado (fila atenuada y Reactivar habilitado).</summary>
        protected virtual bool EsRegistroInactivo(object registro) { return false; }

        /// <summary>Registro actualmente seleccionado (robusto ante filtros, orden y grilla vacía).</summary>
        protected object RegistroSeleccionado
        {
            get
            {
                Guid id;
                if (!TryObtenerIdFilaSeleccionada(out id)) return null;
                object directo;
                if (registrosPorId.TryGetValue(id, out directo)) return directo;
                return null;
            }
        }

        private bool TryObtenerIdFilaSeleccionada(out Guid id)
        {
            id = Guid.Empty;
            DataGridViewRow fila = grilla.CurrentRow;
            if (fila == null || !grilla.Columns.Contains("Id")) return false;
            object valor = fila.Cells["Id"].Value;
            if (valor == null || valor == DBNull.Value) return false;
            return Guid.TryParse(Convert.ToString(valor), out id) && id != Guid.Empty;
        }

        protected void Actualizar()
        {
            EstilosUI.EjecutarAccion(this, delegate
            {
                Guid idPrevio;
                bool habiaSeleccion = TryObtenerIdFilaSeleccionada(out idPrevio);
                registros = Consultar().ToList();
                registrosPorId = new Dictionary<Guid, object>();
                foreach (object item in registros)
                {
                    Guid idItem = ExtraerId(item);
                    if (idItem != Guid.Empty && !registrosPorId.ContainsKey(idItem)) registrosPorId[idItem] = item;
                }
                Filtrar();
                if (habiaSeleccion) RestaurarSeleccion(idPrevio);
            });
        }

        private static Guid ExtraerId(object item)
        {
            PropertyInfo propiedad = PropiedadesDe(item.GetType()).FirstOrDefault(p => p.Name == "Id");
            if (propiedad == null) return Guid.Empty;
            object valor = propiedad.GetValue(item, null);
            Guid id;
            return valor is Guid && Guid.TryParse(Convert.ToString(valor), out id) ? id : Guid.Empty;
        }

        private static PropertyInfo[] PropiedadesDe(Type tipo)
        {
            PropertyInfo[] lista;
            if (!cachePropiedades.TryGetValue(tipo, out lista))
            {
                lista = tipo.GetProperties();
                cachePropiedades[tipo] = lista;
            }
            return lista;
        }

        protected static void Ejecutar(Action accion)
        {
            EstilosUI.EjecutarAccion(null, accion);
        }

        protected static void EjecutarEnForm(Form padre, Action accion)
        {
            EstilosUI.EjecutarAccion(padre, accion);
        }

        protected static bool Confirmar(string mensaje)
        {
            return MessageBox.Show(mensaje, "Confirmar acción", MessageBoxButtons.YesNo, MessageBoxIcon.Question) == DialogResult.Yes;
        }

        private void ConstruirInterfaz(string titulo)
        {
            TableLayoutPanel layout = new TableLayoutPanel { Dock = DockStyle.Fill, Padding = new Padding(20), ColumnCount = 1, RowCount = 3 };
            // Encabezado y botonera con alto suficiente para dos líneas de botones (evita recortar «Actualizar»).
            layout.RowStyles.Add(new RowStyle(SizeType.Absolute, 96));
            layout.RowStyles.Add(new RowStyle(SizeType.Absolute, 96));
            layout.RowStyles.Add(new RowStyle(SizeType.Percent, 100));
            Controls.Add(layout);

            Panel encabezado = new Panel { Dock = DockStyle.Fill, BackColor = EstilosUI.Panel, Padding = new Padding(18, 10, 14, 6) };
            Label tituloLabel = new Label { Text = titulo, Font = EstilosUI.FuenteTitulo, ForeColor = EstilosUI.Titulo, Dock = DockStyle.Top, Height = 36 };
            Label subtitulo = new Label { Text = "Administración académica · los registros con historial se conservan mediante desactivación", ForeColor = EstilosUI.Subtitulo, Dock = DockStyle.Fill, Font = EstilosUI.FuenteBase };
            encabezado.Controls.Add(subtitulo);
            encabezado.Controls.Add(tituloLabel);
            EstilosUI.DobleBuffer(encabezado);
            layout.Controls.Add(encabezado, 0, 0);

            FlowLayoutPanel acciones = new FlowLayoutPanel { Dock = DockStyle.Fill, FlowDirection = FlowDirection.LeftToRight, WrapContents = true, AutoScroll = true, Padding = new Padding(0, 8, 0, 0) };
            busqueda.Width = 280;
            busqueda.Font = new Font("Segoe UI", 10F);
            busqueda.Margin = new Padding(0, 3, 10, 0);
            busqueda.PlaceholderTextCompat("Buscar por código, nombre o dato...");
            busqueda.TextChanged += delegate { Filtrar(); };
            acciones.Controls.Add(busqueda);

            btnLimpiar = EstilosUI.Boton("Limpiar búsqueda", EstilosUI.Gris, delegate { busqueda.Clear(); busqueda.Focus(); });
            btnNuevo = EstilosUI.Boton("Nuevo", EstilosUI.Verde, delegate { EstilosUI.EjecutarAccion(this, CrearRegistro); });
            btnEditar = EstilosUI.Boton("Editar", EstilosUI.Azul, delegate
            {
                object registro = RegistroSeleccionado;
                if (registro != null) EstilosUI.EjecutarAccion(this, delegate { EditarRegistro(registro); });
            });
            btnEditar.Visible = PermiteEditar;
            btnDesactivar = EstilosUI.Boton("Desactivar / Retirar", EstilosUI.Rojo, delegate
            {
                object registro = RegistroSeleccionado;
                if (registro != null) EstilosUI.EjecutarAccion(this, delegate { DesactivarRegistro(registro); });
            });
            if (PermiteReactivar)
                btnReactivar = EstilosUI.Boton("Reactivar", EstilosUI.Verde, delegate
                {
                    object registro = RegistroSeleccionado;
                    if (registro != null) EstilosUI.EjecutarAccion(this, delegate { ReactivarRegistro(registro); });
                });
            btnActualizar = EstilosUI.Boton("Actualizar", EstilosUI.Gris, delegate { Actualizar(); });
            acciones.Controls.Add(btnLimpiar);
            acciones.Controls.Add(btnNuevo);
            acciones.Controls.Add(btnEditar);
            acciones.Controls.Add(btnDesactivar);
            if (btnReactivar != null) acciones.Controls.Add(btnReactivar);
            acciones.Controls.Add(BotonExportarCsv());
            acciones.Controls.Add(btnActualizar);
            layout.Controls.Add(acciones, 0, 1);

            Panel cuerpo = new Panel { Dock = DockStyle.Fill, BackColor = EstilosUI.Panel, Padding = new Padding(1) };
            grilla.Dock = DockStyle.Fill;
            grilla.AutoGenerateColumns = true;
            grilla.DataBindingComplete += delegate { PrepararGrilla(); RefrescarBotones(); };
            grilla.SelectionChanged += delegate { RefrescarBotones(); };
            grilla.RowPrePaint += ColorearFilasInactivas;
            grilla.CellDoubleClick += delegate (object sender, DataGridViewCellEventArgs e)
            {
                if (e.RowIndex < 0 || !PermiteEditar) return;
                object registro = RegistroSeleccionado;
                if (registro != null) EstilosUI.EjecutarAccion(this, delegate { EditarRegistro(registro); });
            };
            cuerpo.Controls.Add(grilla);
            estado.Dock = DockStyle.Bottom;
            estado.Height = 28;
            estado.TextAlign = ContentAlignment.MiddleLeft;
            estado.ForeColor = EstilosUI.Subtitulo;
            estado.Font = EstilosUI.FuenteBase;
            cuerpo.Controls.Add(estado);
            layout.Controls.Add(cuerpo, 0, 2);
        }

        private Button BotonExportarCsv()
        {
            Button boton = EstilosUI.Boton("Exportar CSV", EstilosUI.Gris, null);
            boton.Click += delegate { ExportarCsv(); };
            return boton;
        }

        private void FormMantenimiento_KeyDown(object sender, KeyEventArgs e)
        {
            if (e.KeyCode == Keys.F5) { e.SuppressKeyPress = true; Actualizar(); }
            else if (e.Control && e.KeyCode == Keys.F) { e.SuppressKeyPress = true; busqueda.Focus(); busqueda.SelectAll(); }
            else if (e.KeyCode == Keys.Enter && grilla.Focused)
            {
                object registro = RegistroSeleccionado;
                if (PermiteEditar && registro != null)
                {
                    e.SuppressKeyPress = true;
                    EstilosUI.EjecutarAccion(this, delegate { EditarRegistro(registro); });
                }
            }
            else if (e.KeyCode == Keys.Escape)
            {
                if (!string.IsNullOrEmpty(busqueda.Text)) { e.SuppressKeyPress = true; busqueda.Clear(); }
            }
        }

        private void ColorearFilasInactivas(object sender, DataGridViewRowPrePaintEventArgs e)
        {
            if (e.RowIndex < 0 || !grilla.Columns.Contains("Id")) return;
            Guid id;
            object valor = grilla.Rows[e.RowIndex].Cells["Id"].Value;
            if (valor == null || !Guid.TryParse(Convert.ToString(valor), out id)) return;
            object registro;
            if (!registrosPorId.TryGetValue(id, out registro)) return;
            if (EsRegistroInactivo(registro)) grilla.Rows[e.RowIndex].DefaultCellStyle.BackColor = EstilosUI.FilaInactiva;
            else grilla.Rows[e.RowIndex].DefaultCellStyle.BackColor = Color.Empty;
        }

        private void RefrescarBotones()
        {
            object registro = RegistroSeleccionado;
            bool haySeleccion = registro != null;
            bool inactivo = haySeleccion && EsRegistroInactivo(registro);
            btnEditar.Enabled = PermiteEditar && haySeleccion && !inactivo;
            btnDesactivar.Enabled = haySeleccion && !inactivo;
            if (btnReactivar != null) btnReactivar.Enabled = haySeleccion && inactivo;
        }

        private void Filtrar()
        {
            string filtro = (busqueda.Text ?? string.Empty).Trim();
            IEnumerable<object> seleccion = filtro.Length == 0 ? registros : registros.Where(delegate (object x) { return Coincide(x, filtro); });
            List<object> lista = seleccion.ToList();
            grilla.DataSource = CrearTabla(lista);
            if (lista.Count == 0)
                estado.Text = registros.Count == 0
                    ? "Sin registros todavía. Usa «Nuevo» para crear el primero."
                    : "El filtro no arroja resultados. Limpia la búsqueda para ver los " + registros.Count + " registros.";
            else
                estado.Text = lista.Count + " de " + registros.Count + " registro(s) mostrados";
            RefrescarBotones();
        }

        private void RestaurarSeleccion(Guid idPrevio)
        {
            if (idPrevio == Guid.Empty || !grilla.Columns.Contains("Id")) return;
            foreach (DataGridViewRow fila in grilla.Rows)
            {
                Guid idFila;
                object valor = fila.Cells["Id"].Value;
                if (valor != null && Guid.TryParse(Convert.ToString(valor), out idFila) && idFila == idPrevio)
                {
                    fila.Selected = true;
                    grilla.CurrentCell = fila.Cells[grilla.FirstDisplayedScrollingColumnIndex];
                    return;
                }
            }
        }

        private void ExportarCsv()
        {
            if (grilla.RowCount == 0)
            {
                MessageBox.Show(this, "No hay filas visibles para exportar.", "Exportar CSV", MessageBoxButtons.OK, MessageBoxIcon.Information);
                return;
            }
            using (SaveFileDialog dialogo = new SaveFileDialog())
            {
                dialogo.AddExtension = true;
                dialogo.DefaultExt = "csv";
                dialogo.FileName = Text.Replace(' ', '_') + "_" + DateTime.Now.ToString("yyyyMMdd_HHmm");
                dialogo.Filter = "Archivo CSV|*.csv";
                dialogo.Title = "Exportar lista filtrada";
                if (dialogo.ShowDialog(this) != DialogResult.OK) return;
                try
                {
                    StringBuilder csv = new StringBuilder();
                    List<string> encabezados = new List<string>();
                    foreach (DataGridViewColumn columna in grilla.Columns)
                        if (columna.Visible) encabezados.Add(columna.HeaderText.Replace(';', ','));
                    csv.AppendLine(string.Join(";", encabezados.ToArray()));
                    foreach (DataGridViewRow fila in grilla.Rows)
                    {
                        List<string> celdas = new List<string>();
                        foreach (DataGridViewColumn columna in grilla.Columns)
                        {
                            if (!columna.Visible) continue;
                            object valor = fila.Cells[columna.Index].FormattedValue;
                            celdas.Add(valor == null ? string.Empty : valor.ToString().Replace(';', ',').Replace("\r", " ").Replace("\n", " "));
                        }
                        csv.AppendLine(string.Join(";", celdas.ToArray()));
                    }
                    File.WriteAllText(dialogo.FileName, csv.ToString(), new UTF8Encoding(true));
                    estado.Text = "CSV guardado en " + dialogo.FileName;
                }
                catch (IOException ex) { RegistroErrores.Registrar(ex); MessageBox.Show(this, "No se pudo escribir el archivo CSV.", "Exportar CSV", MessageBoxButtons.OK, MessageBoxIcon.Error); }
                catch (UnauthorizedAccessException ex) { RegistroErrores.Registrar(ex); MessageBox.Show(this, "No hay permiso para guardar en esa ubicación.", "Exportar CSV", MessageBoxButtons.OK, MessageBoxIcon.Error); }
            }
        }

        private static DataTable CrearTabla(IList<object> items)
        {
            DataTable tabla = new DataTable();
            if (items.Count == 0) return tabla;
            PropertyInfo[] propiedades = PropiedadesDe(items[0].GetType());
            foreach (PropertyInfo propiedad in propiedades)
            {
                if (propiedad.PropertyType == typeof(PersonaAcademica)) continue;
                Type tipo = Nullable.GetUnderlyingType(propiedad.PropertyType) ?? propiedad.PropertyType;
                if (tipo == typeof(bool)) tipo = typeof(string);       // booleans legibles ("Sí"/"No")
                tabla.Columns.Add(propiedad.Name, tipo.IsEnum ? typeof(string) : tipo);
            }
            bool conPersona = propiedades.Any(delegate (PropertyInfo p) { return p.PropertyType == typeof(PersonaAcademica); });
            if (conPersona)
            {
                tabla.Columns.Add("TipoDocumento", typeof(string));
                tabla.Columns.Add("NumeroDocumento", typeof(string));
                tabla.Columns.Add("Nombres", typeof(string));
                tabla.Columns.Add("Apellidos", typeof(string));
                tabla.Columns.Add("FechaNacimiento", typeof(DateTime));
                tabla.Columns.Add("Telefono", typeof(string));
                tabla.Columns.Add("CorreoPersonal", typeof(string));
                tabla.Columns.Add("PersonaEstaActiva", typeof(string));
            }
            foreach (object item in items)
            {
                DataRow fila = tabla.NewRow();
                foreach (PropertyInfo propiedad in propiedades)
                {
                    object valor = propiedad.GetValue(item, null);
                    if (propiedad.PropertyType == typeof(PersonaAcademica))
                    {
                        PersonaAcademica datos = valor as PersonaAcademica;
                        if (datos != null)
                        {
                            fila["TipoDocumento"] = datos.TipoDocumento ?? string.Empty;
                            fila["NumeroDocumento"] = datos.NumeroDocumento ?? string.Empty;
                            fila["Nombres"] = datos.Nombres ?? string.Empty;
                            fila["Apellidos"] = datos.Apellidos ?? string.Empty;
                            fila["FechaNacimiento"] = datos.FechaNacimiento.HasValue ? (object)datos.FechaNacimiento.Value : DBNull.Value;
                            fila["Telefono"] = datos.Telefono ?? string.Empty;
                            fila["CorreoPersonal"] = datos.CorreoPersonal ?? string.Empty;
                            fila["PersonaEstaActiva"] = datos.EstaActivo ? "Sí" : "No";
                        }
                    }
                    else if (valor == null)
                    {
                        fila[propiedad.Name] = DBNull.Value;
                    }
                    else if (propiedad.PropertyType.IsEnum)
                    {
                        fila[propiedad.Name] = valor.ToString();
                    }
                    else if (valor is bool)
                    {
                        fila[propiedad.Name] = (bool)valor ? "Sí" : "No";
                    }
                    else
                    {
                        fila[propiedad.Name] = valor;
                    }
                }
                tabla.Rows.Add(fila);
            }
            return tabla;
        }

        private static bool Coincide(object item, string filtro)
        {
            foreach (PropertyInfo propiedad in PropiedadesDe(item.GetType()))
            {
                object valor = propiedad.GetValue(item, null);
                if (valor == null) continue;
                PersonaAcademica persona = valor as PersonaAcademica;
                if (persona != null)
                {
                    if ((persona.Nombres + " " + persona.Apellidos + " " + persona.NumeroDocumento).IndexOf(filtro, StringComparison.CurrentCultureIgnoreCase) >= 0) return true;
                }
                else if (valor.ToString().IndexOf(filtro, StringComparison.CurrentCultureIgnoreCase) >= 0) return true;
            }
            return false;
        }

        /// <summary>Oculta columnas internas (ids y objetos).</summary>
        protected void OcultarColumnas(params string[] nombres)
        {
            foreach (string nombre in nombres)
                if (grilla.Columns.Contains(nombre)) grilla.Columns[nombre].Visible = false;
        }

        /// <summary>Renombbra encabezados de columnas a texto legible.</summary>
        protected void RenombrarColumnas(params string[] paresNombreEncabezado)
        {
            for (int i = 0; i + 1 < paresNombreEncabezado.Length; i += 2)
                if (grilla.Columns.Contains(paresNombreEncabezado[i])) grilla.Columns[paresNombreEncabezado[i]].HeaderText = paresNombreEncabezado[i + 1];
        }

        /// <summary>Aplica formato dd/MM/yyyy a todas las columnas de fecha.</summary>
        protected void FormatearFechas()
        {
            foreach (DataGridViewColumn columna in grilla.Columns)
                if (columna.ValueType == typeof(DateTime)) columna.DefaultCellStyle.Format = "dd/MM/yyyy";
        }
    }

    // =========================================================================
    //  2. FormDocentes
    // =========================================================================
    public class FormDocentes : FormMantenimientoAcademico
    {
        private readonly ServicioMantenimientoAcademico servicio = new ServicioMantenimientoAcademico();

        public FormDocentes() : base("Docentes") { }

        protected override IList<object> Consultar() { return servicio.ObtenerDocentes().Cast<object>().ToList(); }

        protected override void PrepararGrilla()
        {
            OcultarColumnas("Id", "PersonaId", "Persona", "PersonaEstaActiva");
            RenombrarColumnas(
                "Especialidad", "Especialidad",
                "EstaActivo", "Activo",
                "TipoDocumento", "Doc.",
                "NumeroDocumento", "N.º documento",
                "Nombres", "Nombres",
                "Apellidos", "Apellidos",
                "FechaNacimiento", "Fec. nacimiento",
                "Telefono", "Teléfono",
                "CorreoPersonal", "Correo personal",
                "NombreCompleto", "Nombre completo");
            FormatearFechas();
        }

        protected override bool PermiteReactivar { get { return true; } }

        protected override string EtiquetaRegistro(object registro)
        {
            DocenteAcademico d = registro as DocenteAcademico;
            return d == null ? "el docente seleccionado" : d.NombreCompleto;
        }

        protected override bool EsRegistroInactivo(object registro)
        {
            DocenteAcademico d = registro as DocenteAcademico;
            return d != null && !d.EstaActivo;
        }

        protected override void ReactivarRegistro(object registro)
        {
            DocenteAcademico d = (DocenteAcademico)registro;
            if (Confirmar("Se reactivará el perfil del docente " + EtiquetaRegistro(d) + " y su persona para permitir nuevamente el acceso. ¿Continuar?"))
            {
                EstilosUI.EjecutarAccion(this, delegate { servicio.ActivarDocente(d.Id, d.PersonaId); });
                Actualizar();
            }
        }

        protected override void CrearRegistro()
        {
            DocenteAcademico d = new DocenteAcademico { EstaActivo = true, Persona = new PersonaAcademica { EstaActivo = true } };
            if (EditorPersona(d, true))
            {
                EstilosUI.EjecutarAccion(this, delegate { servicio.GuardarDocente(d); });
                Actualizar();
            }
        }

        protected override void EditarRegistro(object registro)
        {
            DocenteAcademico d = (DocenteAcademico)registro;
            d.Persona.Id = d.PersonaId;
            if (EditorPersona(d, false))
            {
                EstilosUI.EjecutarAccion(this, delegate { servicio.GuardarDocente(d); });
                Actualizar();
            }
        }

        protected override void DesactivarRegistro(object registro)
        {
            DocenteAcademico d = (DocenteAcademico)registro;
            if (Confirmar("Se desactivará al docente " + EtiquetaRegistro(d) + " sin borrar sus asignaciones académicas. ¿Continuar?"))
            {
                EstilosUI.EjecutarAccion(this, delegate { servicio.DesactivarDocente(d.Id, d.PersonaId); });
                Actualizar();
            }
        }

        private bool EditorPersona(DocenteAcademico d, bool nuevo)
        {
            using (EditorAcademico e = new EditorAcademico(nuevo ? "Nuevo docente" : "Editar docente"))
            {
                PersonaAcademica p = d.Persona;
                e.Texto("Tipo de documento", p.TipoDocumento, "TipoDocumento", 20, true);
                e.Texto("Número de documento", p.NumeroDocumento, "NumeroDocumento", 20, true);
                e.Texto("Nombres", p.Nombres, "Nombres", 100, true);
                e.Texto("Apellidos", p.Apellidos, "Apellidos", 100, true);
                e.FechaOpcional("Fecha de nacimiento", p.FechaNacimiento, "Nacimiento");
                e.Texto("Teléfono", p.Telefono, "Telefono", 20);
                e.Texto("Correo personal", p.CorreoPersonal, "Correo", 150);
                e.Texto("Especialidad", d.Especialidad, "Especialidad", 100);
                if (e.ShowDialog(this) != DialogResult.OK) return false;
                p.TipoDocumento = e.Valor("TipoDocumento");
                p.NumeroDocumento = e.Valor("NumeroDocumento");
                p.Nombres = e.Valor("Nombres");
                p.Apellidos = e.Valor("Apellidos");
                p.FechaNacimiento = e.Fecha("Nacimiento");
                p.Telefono = e.Valor("Telefono");
                p.CorreoPersonal = e.Valor("Correo");
                d.Especialidad = e.Valor("Especialidad");
                return true;
            }
        }
    }

    // =========================================================================
    //  3. FormAlumnos
    // =========================================================================
    public class FormAlumnos : FormMantenimientoAcademico
    {
        private readonly ServicioMantenimientoAcademico servicio = new ServicioMantenimientoAcademico();

        public FormAlumnos() : base("Alumnos") { }

        protected override IList<object> Consultar() { return servicio.ObtenerEstudiantes().Cast<object>().ToList(); }

        protected override void PrepararGrilla()
        {
            OcultarColumnas("Id", "PersonaId", "ProgramaId", "Persona", "PersonaEstaActiva", "NombreCompleto");
            RenombrarColumnas(
                "CodigoEstudiante", "Código",
                "FechaIngreso", "Fec. ingreso",
                "Estado", "Estado",
                "Programa", "Programa",
                "TipoDocumento", "Doc.",
                "NumeroDocumento", "N.º documento",
                "Nombres", "Nombres",
                "Apellidos", "Apellidos",
                "FechaNacimiento", "Fec. nacimiento",
                "Telefono", "Teléfono",
                "CorreoPersonal", "Correo personal");
            FormatearFechas();
        }

        protected override bool PermiteReactivar { get { return true; } }

        protected override string EtiquetaRegistro(object registro)
        {
            EstudianteAcademico a = registro as EstudianteAcademico;
            return a == null ? "el alumno seleccionado" : a.NombreCompleto + " (" + a.CodigoEstudiante + ")";
        }

        protected override bool EsRegistroInactivo(object registro)
        {
            EstudianteAcademico a = registro as EstudianteAcademico;
            return a != null && a.Estado != EstadoEstudiante.Activo;
        }

        protected override void ReactivarRegistro(object registro)
        {
            EstudianteAcademico a = (EstudianteAcademico)registro;
            if (Confirmar("El alumno " + EtiquetaRegistro(a) + " volverá al estado Activo y se reactivará su persona para permitir el acceso. ¿Continuar?"))
            {
                EstilosUI.EjecutarAccion(this, delegate { servicio.ActivarEstudiante(a.Id, a.PersonaId); });
                Actualizar();
            }
        }

        protected override void CrearRegistro()
        {
            EstudianteAcademico a = new EstudianteAcademico { Estado = EstadoEstudiante.Activo, FechaIngreso = DateTime.Today, Persona = new PersonaAcademica { EstaActivo = true } };
            if (Editor(a, true))
            {
                EstilosUI.EjecutarAccion(this, delegate { servicio.GuardarEstudiante(a); });
                Actualizar();
            }
        }

        protected override void EditarRegistro(object registro)
        {
            EstudianteAcademico a = (EstudianteAcademico)registro;
            a.Persona.Id = a.PersonaId;
            if (Editor(a, false))
            {
                EstilosUI.EjecutarAccion(this, delegate { servicio.GuardarEstudiante(a); });
                Actualizar();
            }
        }

        protected override void DesactivarRegistro(object registro)
        {
            EstudianteAcademico a = (EstudianteAcademico)registro;
            if (Confirmar("El alumno " + EtiquetaRegistro(a) + " quedará en estado Retirado y su persona se desactivará. No se borrarán matrículas ni historial. ¿Continuar?"))
            {
                EstilosUI.EjecutarAccion(this, delegate { servicio.DesactivarEstudiante(a.Id, a.PersonaId); });
                Actualizar();
            }
        }

        private bool Editor(EstudianteAcademico alumno, bool nuevo)
        {
            IList<ProgramaAcademico> programas = servicio.ObtenerProgramasActivos();
            if (programas.Count == 0)
                throw new InvalidOperationException("No hay programas de estudios activos. Registra o reactiva un programa antes de crear alumnos.");
            using (EditorAcademico e = new EditorAcademico(nuevo ? "Nuevo alumno" : "Editar alumno"))
            {
                PersonaAcademica p = alumno.Persona;
                e.Texto("Tipo de documento", p.TipoDocumento, "TipoDocumento", 20, true);
                e.Texto("Número de documento", p.NumeroDocumento, "NumeroDocumento", 20, true);
                e.Texto("Nombres", p.Nombres, "Nombres", 100, true);
                e.Texto("Apellidos", p.Apellidos, "Apellidos", 100, true);
                e.FechaOpcional("Fecha de nacimiento", p.FechaNacimiento, "Nacimiento");
                e.Texto("Teléfono", p.Telefono, "Telefono", 20);
                e.Texto("Correo personal", p.CorreoPersonal, "Correo", 150);
                e.Texto("Código estudiante", alumno.CodigoEstudiante, "Codigo", 20, true);
                e.Fecha("Fecha de ingreso", alumno.FechaIngreso, "Ingreso");
                e.Opciones("Programa", programas.Select(delegate (ProgramaAcademico x) { return new Eleccion(x.Id, x.Codigo + " - " + x.Nombre); }).ToList(), alumno.ProgramaId, "Programa", true);
                e.Opciones("Estado", Enum.GetValues(typeof(EstadoEstudiante)).Cast<EstadoEstudiante>().Select(delegate (EstadoEstudiante x) { return new Eleccion(x.ToString(), x.ToString()); }).ToList(), alumno.Estado.ToString(), "Estado");
                if (e.ShowDialog(this) != DialogResult.OK) return false;
                p.TipoDocumento = e.Valor("TipoDocumento");
                p.NumeroDocumento = e.Valor("NumeroDocumento");
                p.Nombres = e.Valor("Nombres");
                p.Apellidos = e.Valor("Apellidos");
                p.FechaNacimiento = e.Fecha("Nacimiento");
                p.Telefono = e.Valor("Telefono");
                p.CorreoPersonal = e.Valor("Correo");
                alumno.CodigoEstudiante = e.Valor("Codigo");
                alumno.FechaIngreso = e.Fecha("Ingreso").Value;
                Guid programaId;
                if (!Guid.TryParse(e.Valor("Programa"), out programaId))
                    throw new ArgumentException("Selecciona un programa de estudios válido.");
                alumno.ProgramaId = programaId;
                alumno.Estado = (EstadoEstudiante)Enum.Parse(typeof(EstadoEstudiante), e.Valor("Estado"));
                return true;
            }
        }
    }

    // =========================================================================
    //  4. FormCursos (unidades didácticas)
    // =========================================================================
    public class FormCursos : FormMantenimientoAcademico
    {
        private readonly ServicioMantenimientoAcademico servicio = new ServicioMantenimientoAcademico();

        public FormCursos() : base("Unidades didácticas") { }

        protected override IList<object> Consultar() { return servicio.ObtenerCursos().Cast<object>().ToList(); }

        protected override void PrepararGrilla()
        {
            OcultarColumnas("Id", "ModuloFormativoId", "EstaActiva");
            RenombrarColumnas(
                "Codigo", "Código",
                "Nombre", "Unidad didáctica",
                "Ciclo", "Ciclo",
                "Creditos", "Créditos",
                "HorasTotales", "Horas",
                "Modulo", "Módulo",
                "Programa", "Programa");
        }

        protected override bool PermiteReactivar { get { return true; } }

        protected override string EtiquetaRegistro(object registro)
        {
            CursoAcademico c = registro as CursoAcademico;
            return c == null ? "la unidad didáctica seleccionada" : c.Codigo + " — " + c.Nombre;
        }

        protected override bool EsRegistroInactivo(object registro)
        {
            CursoAcademico c = registro as CursoAcademico;
            return c != null && !c.EstaActiva;
        }

        protected override void ReactivarRegistro(object registro)
        {
            CursoAcademico c = (CursoAcademico)registro;
            if (Confirmar("Se reactivará la unidad didáctica " + EtiquetaRegistro(c) + ". ¿Continuar?"))
            {
                EstilosUI.EjecutarAccion(this, delegate { servicio.ActivarCurso(c.Id); });
                Actualizar();
            }
        }

        protected override void CrearRegistro()
        {
            CursoAcademico c = new CursoAcademico { EstaActiva = true };
            if (Editor(c, true))
            {
                EstilosUI.EjecutarAccion(this, delegate { servicio.GuardarCurso(c); });
                Actualizar();
            }
        }

        protected override void EditarRegistro(object registro)
        {
            CursoAcademico c = (CursoAcademico)registro;
            if (Editor(c, false))
            {
                EstilosUI.EjecutarAccion(this, delegate { servicio.GuardarCurso(c); });
                Actualizar();
            }
        }

        protected override void DesactivarRegistro(object registro)
        {
            CursoAcademico c = (CursoAcademico)registro;
            if (Confirmar("La unidad didáctica " + EtiquetaRegistro(c) + " se desactivará sin borrar sus secciones o evaluaciones. ¿Continuar?"))
            {
                EstilosUI.EjecutarAccion(this, delegate { servicio.DesactivarCurso(c.Id); });
                Actualizar();
            }
        }

        private bool Editor(CursoAcademico c, bool nuevo)
        {
            IList<ModuloAcademico> modulos = servicio.ObtenerModulosActivos();
            if (modulos.Count == 0)
                throw new InvalidOperationException("No hay módulos formativos asociados a programas activos. Registra primero un programa con módulos.");
            using (EditorAcademico e = new EditorAcademico(nuevo ? "Nueva unidad didáctica" : "Editar unidad didáctica"))
            {
                e.Texto("Código", c.Codigo, "Codigo", 20, true);
                e.Texto("Nombre", c.Nombre, "Nombre", 150, true);
                e.Opciones("Módulo y programa", modulos.Select(delegate (ModuloAcademico x) { return new Eleccion(x.Id, x.Descripcion); }).ToList(), c.ModuloFormativoId, "Modulo", true);
                e.Texto("Ciclo (1 a 6, opcional)", c.Ciclo.HasValue ? c.Ciclo.Value.ToString() : string.Empty, "Ciclo", 1);
                e.Texto("Créditos", c.Creditos == 0 ? string.Empty : c.Creditos.ToString(), "Creditos", 3);
                e.Texto("Horas totales", c.HorasTotales == 0 ? string.Empty : c.HorasTotales.ToString(), "Horas", 5);
                if (e.ShowDialog(this) != DialogResult.OK) return false;
                c.Codigo = e.Valor("Codigo");
                c.Nombre = e.Valor("Nombre");
                Guid moduloId;
                if (!Guid.TryParse(e.Valor("Modulo"), out moduloId))
                    throw new ArgumentException("Selecciona un módulo válido.");
                c.ModuloFormativoId = moduloId;

                string cicloTexto = e.Valor("Ciclo");
                if (string.IsNullOrWhiteSpace(cicloTexto)) c.Ciclo = null;
                else
                {
                    int ciclo;
                    if (!int.TryParse(cicloTexto, out ciclo) || ciclo < 1 || ciclo > 6)
                        throw new ArgumentException("El ciclo debe ser un número entre 1 y 6, o quedar vacío.");
                    c.Ciclo = (byte)ciclo;
                }
                int creditos;
                if (!int.TryParse(e.Valor("Creditos"), out creditos) || creditos < 1 || creditos > 10)
                    throw new ArgumentException("Ingresa los créditos como un número entre 1 y 10.");
                int horas;
                if (!int.TryParse(e.Valor("Horas"), out horas) || horas < 1 || horas > 500)
                    throw new ArgumentException("Ingresa las horas totales como un número entre 1 y 500.");
                c.Creditos = (byte)creditos;
                c.HorasTotales = (short)horas;
                return true;
            }
        }
    }

    // =========================================================================
    //  5. FormProgramasEstudio
    // =========================================================================
    public class FormProgramasEstudio : FormMantenimientoAcademico
    {
        private readonly ServicioMantenimientoAcademico servicio = new ServicioMantenimientoAcademico();

        public FormProgramasEstudio() : base("Programas de estudio") { }

        protected override IList<object> Consultar() { return servicio.ObtenerProgramas().Cast<object>().ToList(); }

        protected override void PrepararGrilla()
        {
            OcultarColumnas("Id", "EstaActivo");
            RenombrarColumnas("Codigo", "Código", "Nombre", "Programa de estudios");
        }

        protected override bool PermiteReactivar { get { return true; } }

        protected override string EtiquetaRegistro(object registro)
        {
            ProgramaAcademico p = registro as ProgramaAcademico;
            return p == null ? "el programa seleccionado" : p.Codigo + " — " + p.Nombre;
        }

        protected override bool EsRegistroInactivo(object registro)
        {
            ProgramaAcademico p = registro as ProgramaAcademico;
            return p != null && !p.EstaActivo;
        }

        protected override void ReactivarRegistro(object registro)
        {
            ProgramaAcademico p = (ProgramaAcademico)registro;
            if (Confirmar("Se reactivará el programa de estudios " + EtiquetaRegistro(p) + ". ¿Continuar?"))
            {
                EstilosUI.EjecutarAccion(this, delegate { servicio.ActivarPrograma(p.Id); });
                Actualizar();
            }
        }

        protected override void CrearRegistro()
        {
            ProgramaAcademico p = new ProgramaAcademico();
            if (Editor(p, "Nuevo programa"))
            {
                EstilosUI.EjecutarAccion(this, delegate { servicio.GuardarPrograma(p); });
                Actualizar();
            }
        }

        protected override void EditarRegistro(object registro)
        {
            ProgramaAcademico p = (ProgramaAcademico)registro;
            if (Editor(p, "Editar programa"))
            {
                EstilosUI.EjecutarAccion(this, delegate { servicio.GuardarPrograma(p); });
                Actualizar();
            }
        }

        protected override void DesactivarRegistro(object registro)
        {
            ProgramaAcademico p = (ProgramaAcademico)registro;
            if (Confirmar("El programa " + EtiquetaRegistro(p) + " se marcará inactivo. Los módulos, estudiantes e historial se conservarán. ¿Continuar?"))
            {
                EstilosUI.EjecutarAccion(this, delegate { servicio.DesactivarPrograma(p.Id); });
                Actualizar();
            }
        }

        private bool Editor(ProgramaAcademico p, string titulo)
        {
            using (EditorAcademico e = new EditorAcademico(titulo))
            {
                e.Texto("Código", p.Codigo, "Codigo", 20, true);
                e.Texto("Nombre", p.Nombre, "Nombre", 150, true);
                if (e.ShowDialog(this) != DialogResult.OK) return false;
                p.Codigo = e.Valor("Codigo");
                p.Nombre = e.Valor("Nombre");
                return true;
            }
        }
    }

    // =========================================================================
    //  6. FormGestionAlumnoCurso — matrículas alumno ⇄ sección
    // =========================================================================
    public class FormGestionAlumnoCurso : Form
    {
        private readonly ServicioMantenimientoAcademico _svc = new ServicioMantenimientoAcademico();
        private readonly Guid _actor;
        private bool _cargando;
        private string _programaSeleccionado = Guid.Empty.ToString();
        private string _alumnoSeleccionado = Guid.Empty.ToString();

        private ComboBox _cboPrograma;
        private ComboBox _cboAlumno;
        private TextBox _txtFiltroSeccion;
        private DataGridView _dgvSecciones;
        private DataGridView _dgvMatriculas;
        private Button _btnMatricular;
        private Button _btnRetirar;
        private Button _btnActualizar;
        private Label _lblInfoSecciones;
        private Label _lblInfoMatriculas;
        private SplitContainer _split;
        private bool _splitterAjustado;

        private IList<EstudianteAcademico> _alumnos = new List<EstudianteAcademico>();
        private IList<SeccionAcademica> _secciones = new List<SeccionAcademica>();
        private IList<MatriculaAcademica> _matriculas = new List<MatriculaAcademica>();
        private DataTable _tablaSecciones;
        private DataTable _tablaMatriculas;

        public FormGestionAlumnoCurso() : this(Guid.Empty) { }   // mantener por compatibilidad; en runtime usar ctor(UsuarioSesion)
        public FormGestionAlumnoCurso(Guid actorId)
        {
            _actor = actorId;
            Text = "Gestión de matrículas — Alumno a sección";
            StartPosition = FormStartPosition.CenterParent;
            MinimumSize = new Size(1000, 640);
            Size = new Size(1280, 780);
            BackColor = EstilosUI.Fondo;
            Font = EstilosUI.FuenteCuerpo;
            ConstruirUI();
            Load += delegate { EstilosUI.AjustarSplitter(_split, ref _splitterAjustado); };
            _split.Resize += delegate { EstilosUI.AjustarSplitter(_split, ref _splitterAjustado); };
            Shown += delegate { EstilosUI.AjustarSplitter(_split, ref _splitterAjustado); EstilosUI.EjecutarAccion(this, Cargar); };
        }
        public FormGestionAlumnoCurso(UsuarioSesion usuario) : this(usuario == null ? Guid.Empty : usuario.UsuarioId) { }

        private void ConstruirUI()
        {
            Controls.Add(CrearEncabezado());
            Controls.Add(CrearBarraFiltros());
            Controls.Add(CrearBotonera());

            _split = new SplitContainer { Dock = DockStyle.Fill };
            EstilosUI.PrepararSplitter(_split);

            // Panel izquierdo: secciones disponibles + filtro rápido
            _split.Panel1.Padding = new Padding(20, 8, 10, 10);
            _split.Panel1.Controls.Add(CrearGrillaSecciones());
            _split.Panel1.Controls.Add(CrearFilaFiltroSeccion());
            _split.Panel1.Controls.Add(EstilosUI.TituloPanel("Secciones disponibles (con vacantes)"));

            // Panel derecho: matrículas del alumno
            _split.Panel2.Padding = new Padding(10, 8, 20, 10);
            _lblInfoMatriculas = EstilosUI.EtiquetaInfo();
            _dgvMatriculas = EstilosUI.Grilla(false);
            _dgvMatriculas.Dock = DockStyle.Fill;
            _dgvMatriculas.RowPrePaint += ColorearEstadoMatricula;
            _dgvMatriculas.SelectionChanged += RefrescarBotonesAccion;
            _split.Panel2.Controls.Add(_dgvMatriculas);
            _split.Panel2.Controls.Add(_lblInfoMatriculas);
            _split.Panel2.Controls.Add(EstilosUI.TituloPanel("Matrículas del alumno seleccionado"));

            // Orden de acoplamiento: Fill primero y paneles Top del inferior al superior.
            Controls.Add(_split);
        }

        private Panel CrearEncabezado()
        {
            string subtitulo = _actor == Guid.Empty
                ? "Selecciona un alumno y elige la sección para matricularlo. Advertencia: sin sesión autenticada no será posible retirar matrículas."
                : "Selecciona un alumno y elige la sección para matricularlo. Puedes registrar una o varias secciones a la vez.";
            return EstilosUI.Encabezado("Matrículas — Alumno a sección", subtitulo);
        }

        private Panel CrearBarraFiltros()
        {
            Panel barra = new Panel { Dock = DockStyle.Top, Height = 54, BackColor = EstilosUI.Fondo, Padding = new Padding(20, 10, 10, 6) };
            Label lProg = new Label { Text = "Programa:", AutoSize = true, Location = new Point(0, 16), ForeColor = EstilosUI.Titulo };
            _cboPrograma = EstilosUI.Combo(300);
            _cboPrograma.Location = new Point(74, 12);
            Label lAlumno = new Label { Text = "Alumno:", AutoSize = true, Location = new Point(390, 16), ForeColor = EstilosUI.Titulo };
            _cboAlumno = EstilosUI.Combo(460);
            _cboAlumno.Location = new Point(448, 12);
            _cboPrograma.SelectedIndexChanged += delegate { if (!_cargando) EstilosUI.EjecutarAccion(this, FiltrarAlumnos); };
            _cboAlumno.SelectedIndexChanged += delegate { if (!_cargando) EstilosUI.EjecutarAccion(this, CargarDatosAlumno); };
            barra.Controls.AddRange(new Control[] { lProg, _cboPrograma, lAlumno, _cboAlumno });
            return barra;
        }

        private FlowLayoutPanel CrearBotonera()
        {
            FlowLayoutPanel barra = new FlowLayoutPanel { Dock = DockStyle.Top, Height = 96, BackColor = EstilosUI.Fondo, Padding = new Padding(20, 8, 0, 0), WrapContents = true, AutoScroll = false };
            _btnMatricular = EstilosUI.Boton("Matricular en selección", EstilosUI.Verde, BtnMatricular_Click);
            _btnRetirar = EstilosUI.Boton("Retirar matrícula", EstilosUI.Rojo, BtnRetirar_Click);
            _btnActualizar = EstilosUI.Boton("Actualizar", EstilosUI.Gris, delegate { EstilosUI.EjecutarAccion(this, Cargar); });
            barra.Controls.Add(_btnMatricular);
            barra.Controls.Add(_btnRetirar);
            barra.Controls.Add(_btnActualizar);
            return barra;
        }

        private Panel CrearFilaFiltroSeccion()
        {
            Panel fila = new Panel { Dock = DockStyle.Top, Height = 34, BackColor = EstilosUI.Fondo, Padding = new Padding(0, 4, 0, 0) };
            Label lbl = new Label { Text = "Filtrar sección:", AutoSize = true, Location = new Point(0, 6), ForeColor = EstilosUI.Subtitulo };
            _txtFiltroSeccion = new TextBox { Width = 320, Location = new Point(100, 3), Font = EstilosUI.FuenteCuerpo };
            _txtFiltroSeccion.PlaceholderTextCompat("Curso, programa, periodo o docente...");
            _txtFiltroSeccion.TextChanged += delegate { AplicarFiltroSecciones(); };
            fila.Controls.Add(lbl);
            fila.Controls.Add(_txtFiltroSeccion);
            return fila;
        }

        private Panel CrearGrillaSecciones()
        {
            Panel contenedor = new Panel { Dock = DockStyle.Fill };
            _lblInfoSecciones = EstilosUI.EtiquetaInfo();
            _dgvSecciones = EstilosUI.Grilla(true);
            _dgvSecciones.Dock = DockStyle.Fill;
            _dgvSecciones.SelectionChanged += RefrescarBotonesAccion;
            contenedor.Controls.Add(_dgvSecciones);
            contenedor.Controls.Add(_lblInfoSecciones);
            return contenedor;
        }

        private void Cargar()
        {
            _cargando = true;
            try
            {
                _alumnos = _svc.ObtenerEstudiantesActivos();
                List<Eleccion> programas = _svc.ObtenerProgramasActivos()
                    .Select(delegate (ProgramaAcademico p) { return new Eleccion(p.Id, p.Codigo + " — " + p.Nombre); })
                    .ToList();
                programas.Insert(0, new Eleccion(Guid.Empty, "(Todos los programas)"));

                _cboPrograma.DataSource = null;
                _cboPrograma.DisplayMember = "Nombre";
                _cboPrograma.ValueMember = "Id";
                _cboPrograma.DataSource = programas;
                EstilosUI.SeleccionarPorValor(_cboPrograma, _programaSeleccionado);

                FiltrarAlumnos();
            }
            finally { _cargando = false; }
            EstilosUI.EjecutarAccion(this, CargarDatosAlumno);
        }

        private void FiltrarAlumnos()
        {
            Guid progId = Guid.Empty;
            if (_cboPrograma.SelectedValue != null) Guid.TryParse(Convert.ToString(_cboPrograma.SelectedValue), out progId);
            _programaSeleccionado = progId.ToString();

            List<EstudianteAcademico> filtrados = progId == Guid.Empty
                ? _alumnos.ToList()
                : _alumnos.Where(delegate (EstudianteAcademico a) { return a.ProgramaId == progId; }).ToList();

            List<Eleccion> items = filtrados
                .Select(delegate (EstudianteAcademico a) { return new Eleccion(a.Id, a.CodigoEstudiante + " — " + a.NombreCompleto + " · " + a.Programa); })
                .ToList();
            items.Insert(0, new Eleccion(Guid.Empty, "(Selecciona un alumno)"));

            _cargando = true;
            try
            {
                _cboAlumno.DataSource = null;
                _cboAlumno.DisplayMember = "Nombre";
                _cboAlumno.ValueMember = "Id";
                _cboAlumno.DataSource = items;
                string objetivo = _alumnoSeleccionado;
                if (string.IsNullOrEmpty(objetivo) || objetivo == Guid.Empty.ToString())
                {
                    // conservar alumno previo solo si sigue visible tras el filtro de programa
                    EstilosUI.SeleccionarPorValor(_cboAlumno, _alumnoSeleccionado);
                }
                else
                {
                    EstilosUI.SeleccionarPorValor(_cboAlumno, objetivo);
                }
            }
            finally { _cargando = false; }
            CargarDatosAlumno();
        }

        private void CargarDatosAlumno()
        {
            Guid alumnoId = Guid.Empty;
            if (_cboAlumno.SelectedValue != null) Guid.TryParse(Convert.ToString(_cboAlumno.SelectedValue), out alumnoId);
            _alumnoSeleccionado = alumnoId.ToString();

            if (alumnoId == Guid.Empty)
            {
                _tablaSecciones = null;
                _tablaMatriculas = null;
                _dgvSecciones.DataSource = null;
                _dgvMatriculas.DataSource = null;
                _lblInfoSecciones.Text = "Selecciona un alumno para ver las secciones disponibles.";
                _lblInfoMatriculas.Text = string.Empty;
                RefrescarBotonesAccion();
                return;
            }

            EstudianteAcademico alumno = _alumnos.FirstOrDefault(delegate (EstudianteAcademico a) { return a.Id == alumnoId; });
            if (alumno == null) return;

            _matriculas = _svc.ObtenerMatriculas().Where(delegate (MatriculaAcademica m) { return m.EstudianteId == alumnoId; }).ToList();
            HashSet<Guid> registradas = new HashSet<Guid>(_matriculas.Select(delegate (MatriculaAcademica m) { return m.SeccionId; }));

            _tablaMatriculas = new DataTable();
            _tablaMatriculas.Columns.Add("SeccionId", typeof(Guid));
            _tablaMatriculas.Columns.Add("MatriculaId", typeof(Guid));
            _tablaMatriculas.Columns.Add("Sección", typeof(string));
            _tablaMatriculas.Columns.Add("Estado", typeof(string));
            _tablaMatriculas.Columns.Add("Fecha matrícula", typeof(string));
            foreach (MatriculaAcademica m in _matriculas)
                _tablaMatriculas.Rows.Add(m.SeccionId, m.Id, m.Seccion, m.Estado, m.FechaMatriculaUtc.ToLocalTime().ToString("dd/MM/yyyy"));
            _dgvMatriculas.DataSource = _tablaMatriculas;
            AplicarColumnasMatriculas();
            _lblInfoMatriculas.Text = _matriculas.Count + " matrícula(s) registradas para este alumno.";

            _secciones = _svc.ObtenerSeccionesActivas()
                .Where(delegate (SeccionAcademica s) { return s.Vacantes > 0 && s.ProgramaId == alumno.ProgramaId && !registradas.Contains(s.Id); })
                .ToList();

            _tablaSecciones = new DataTable();
            _tablaSecciones.Columns.Add("Id", typeof(Guid));
            _tablaSecciones.Columns.Add("Sección", typeof(string));
            _tablaSecciones.Columns.Add("Programa", typeof(string));
            _tablaSecciones.Columns.Add("Periodo", typeof(string));
            _tablaSecciones.Columns.Add("Vacantes", typeof(int));
            _tablaSecciones.Columns.Add("Cupo", typeof(int));
            _tablaSecciones.Columns.Add("Docente", typeof(string));
            foreach (SeccionAcademica s in _secciones)
                _tablaSecciones.Rows.Add(s.Id, s.Curso + " · Secc. " + s.Descripcion, s.Programa, s.Periodo, s.Vacantes, s.Cupo, s.TieneDocenteAsignado ? "Asignado" : "— Sin docente");
            _dgvSecciones.DataSource = _tablaSecciones;
            AplicarColumnasSecciones();
            AplicarFiltroSecciones();
            _lblInfoSecciones.Text = _secciones.Count > 0
                ? _secciones.Count + " sección(es) disponibles para el programa del alumno."
                : "No hay secciones activas con vacantes para el programa de este alumno.";

            RefrescarBotonesAccion();
        }

        private void AplicarColumnasSecciones()
        {
            if (_dgvSecciones.Columns.Contains("Id")) _dgvSecciones.Columns["Id"].Visible = false;
            if (_dgvSecciones.Columns.Contains("Sección")) _dgvSecciones.Columns["Sección"].AutoSizeMode = DataGridViewAutoSizeColumnMode.Fill;
        }

        private void AplicarColumnasMatriculas()
        {
            if (_dgvMatriculas.Columns.Contains("SeccionId")) _dgvMatriculas.Columns["SeccionId"].Visible = false;
            if (_dgvMatriculas.Columns.Contains("MatriculaId")) _dgvMatriculas.Columns["MatriculaId"].Visible = false;
            if (_dgvMatriculas.Columns.Contains("Sección")) _dgvMatriculas.Columns["Sección"].AutoSizeMode = DataGridViewAutoSizeColumnMode.Fill;
        }

        private void AplicarFiltroSecciones()
        {
            if (_tablaSecciones == null) return;
            string texto = (_txtFiltroSeccion == null ? string.Empty : _txtFiltroSeccion.Text ?? string.Empty).Trim();
            DataView vista = _tablaSecciones.DefaultView;
            vista.RowFilter = texto.Length == 0 ? string.Empty : EscaparFiltro(texto);
            _dgvSecciones.DataSource = vista;
            AplicarColumnasSecciones();
            if (_lblInfoSecciones != null && texto.Length > 0)
                _lblInfoSecciones.Text = _dgvSecciones.RowCount + " sección(es) coinciden con el filtro.";
        }

        private static string EscaparFiltro(string texto)
        {
            string seguro = texto.Replace("'", "''").Replace("[", "[[]").Replace("%", "[%]").Replace("*", "[*]");
            return "CONVERT([Sección], 'System.String') LIKE '%" + seguro + "%'" +
                   " OR CONVERT([Programa], 'System.String') LIKE '%" + seguro + "%'" +
                   " OR CONVERT([Periodo], 'System.String') LIKE '%" + seguro + "%'" +
                   " OR CONVERT([Docente], 'System.String') LIKE '%" + seguro + "%'";
        }

        private void RefrescarBotonesAccion(object sender, EventArgs e) { RefrescarBotonesAccion(); }

        private void RefrescarBotonesAccion()
        {
            Guid alumnoId = Guid.Empty;
            if (_cboAlumno != null && _cboAlumno.SelectedValue != null) Guid.TryParse(Convert.ToString(_cboAlumno.SelectedValue), out alumnoId);
            int seleccionadas = _dgvSecciones == null ? 0 : _dgvSecciones.SelectedRows.Count;
            _btnMatricular.Enabled = alumnoId != Guid.Empty && seleccionadas > 0;
            _btnMatricular.Text = seleccionadas > 1
                ? "Matricular en selección (" + seleccionadas + ")"
                : "Matricular en selección";

            DataGridViewRow fila = _dgvMatriculas == null ? null : _dgvMatriculas.CurrentRow;
            bool retirable = false;
            if (fila != null && _dgvMatriculas.Columns.Contains("Estado"))
            {
                string est = Convert.ToString(fila.Cells["Estado"].Value);
                retirable = string.Equals(est, "Activa", StringComparison.OrdinalIgnoreCase) || string.Equals(est, "Reincorporada", StringComparison.OrdinalIgnoreCase);
            }
            _btnRetirar.Enabled = _actor != Guid.Empty && retirable;
        }

        private void BtnMatricular_Click(object sender, EventArgs e)
        {
            EstilosUI.EjecutarAccion(this, delegate
            {
                Guid alumnoId = Guid.Empty;
                if (_cboAlumno.SelectedValue == null || !Guid.TryParse(Convert.ToString(_cboAlumno.SelectedValue), out alumnoId) || alumnoId == Guid.Empty)
                    throw new InvalidOperationException("Selecciona un alumno antes de matricular.");

                List<Guid> seleccionadas = new List<Guid>();
                foreach (DataGridViewRow fila in _dgvSecciones.SelectedRows)
                {
                    object id = fila.Cells["Id"].Value;
                    Guid sid;
                    if (id != null && Guid.TryParse(Convert.ToString(id), out sid)) seleccionadas.Add(sid);
                }
                if (seleccionadas.Count == 0)
                    throw new InvalidOperationException("Selecciona al menos una sección en la grilla izquierda (usa Ctrl o Shift para elegir varias).");

                EstudianteAcademico alumno = _alumnos.FirstOrDefault(delegate (EstudianteAcademico a) { return a.Id == alumnoId; });
                string nombre = alumno == null ? "el alumno" : alumno.NombreCompleto;
                if (!ConfirmarMatricula(nombre, seleccionadas.Count)) return;

                _svc.Matricular(alumnoId, seleccionadas);
                CargarDatosAlumno();
                MessageBox.Show(this, "Se registró la matrícula en " + seleccionadas.Count + " sección(es) correctamente.",
                    "Matrícula registrada", MessageBoxButtons.OK, MessageBoxIcon.Information);
            });
        }

        private bool ConfirmarMatricula(string nombreAlumno, int cantidad)
        {
            return MessageBox.Show(this,
                "Se matriculará a " + nombreAlumno + " en " + cantidad + " sección(es). ¿Continuar?",
                "Confirmar matrícula", MessageBoxButtons.YesNo, MessageBoxIcon.Question) == DialogResult.Yes;
        }

        private void BtnRetirar_Click(object sender, EventArgs e)
        {
            EstilosUI.EjecutarAccion(this, delegate
            {
                if (_actor == Guid.Empty)
                    throw new ArgumentException("Para retirar matrículas se requiere el usuario autenticado (abra el formulario desde una sesión iniciada).");

                DataGridViewRow filaM = _dgvMatriculas.CurrentRow;
                if (filaM == null) throw new InvalidOperationException("Selecciona una matrícula de la lista derecha para retirarla.");

                string estado = Convert.ToString(filaM.Cells["Estado"].Value);
                if (!string.Equals(estado, "Activa", StringComparison.OrdinalIgnoreCase) &&
                    !string.Equals(estado, "Reincorporada", StringComparison.OrdinalIgnoreCase))
                    throw new InvalidOperationException("Solo se pueden retirar matrículas en estado Activa o Reincorporada.");

                Guid matriculaId;
                object valor = filaM.Cells["MatriculaId"].Value;
                if (valor == null || !Guid.TryParse(Convert.ToString(valor), out matriculaId))
                    throw new InvalidOperationException("La matrícula seleccionada no es válida. Actualiza la lista e inténtalo de nuevo.");

                string resumen = Convert.ToString(filaM.Cells["Sección"].Value);
                MatriculaAcademica matricula = _matriculas.FirstOrDefault(delegate (MatriculaAcademica m) { return m.Id == matriculaId; });
                using (FormRetirarMatricula dlg = new FormRetirarMatricula(resumen))
                {
                    if (dlg.ShowDialog(this) != DialogResult.OK) return;
                    _svc.RetirarMatricula(matriculaId, _actor, dlg.FechaEfectiva, dlg.Motivo);
                    CargarDatosAlumno();
                    MessageBox.Show(this, "Matrícula retirada. El historial quedó registrado.", "Retiro completado", MessageBoxButtons.OK, MessageBoxIcon.Information);
                }
            });
        }

        private void ColorearEstadoMatricula(object sender, DataGridViewRowPrePaintEventArgs e)
        {
            DataGridView dgv = _dgvMatriculas;
            if (e.RowIndex < 0 || !dgv.Columns.Contains("Estado")) return;
            string est = Convert.ToString(dgv.Rows[e.RowIndex].Cells["Estado"].Value);
            dgv.Rows[e.RowIndex].DefaultCellStyle.BackColor =
                string.Equals(est, "Activa", StringComparison.OrdinalIgnoreCase) || string.Equals(est, "Reincorporada", StringComparison.OrdinalIgnoreCase)
                    ? EstilosUI.FilaActiva
                    : EstilosUI.FilaInactiva;
        }
    }

    // =========================================================================
    //  7. FormRetirarMatricula — diálogo con validación y contador
    // =========================================================================
    internal class FormRetirarMatricula : Form
    {
        private readonly DateTimePicker _fecha = new DateTimePicker();
        private readonly TextBox _motivo = new TextBox();
        private readonly Label _contador = new Label();

        public DateTime FechaEfectiva { get { return _fecha.Value.Date; } }
        public string Motivo { get { return _motivo.Text.Trim(); } }

        public FormRetirarMatricula() : this(null) { }

        public FormRetirarMatricula(string resumenMatricula)
        {
            TableLayoutPanel tl = EstilosUI.EsqueletoDialogo(this, "Retirar matrícula", 150, 30, 76, 30, 0);
            if (!string.IsNullOrEmpty(resumenMatricula))
            {
                Label lblResumen = new Label
                {
                    Text = "Matrícula: " + resumenMatricula,
                    Dock = DockStyle.Fill,
                    ForeColor = EstilosUI.Titulo,
                    Font = EstilosUI.FuentePanel,
                    TextAlign = ContentAlignment.MiddleLeft
                };
                tl.Controls.Add(lblResumen, 0, 0);
                tl.SetColumnSpan(lblResumen, 2);
            }

            _fecha.Format = DateTimePickerFormat.Short;
            _fecha.Value = DateTime.Today;
            _fecha.Width = 170;
            _motivo.Multiline = true;
            _motivo.Dock = DockStyle.Fill;
            _motivo.MaxLength = 300;
            _motivo.Font = EstilosUI.FuenteCuerpo;

            tl.Controls.Add(new Label { Text = "Fecha efectiva:", AutoSize = true, Anchor = AnchorStyles.Left, ForeColor = EstilosUI.Titulo }, 0, 1);
            tl.Controls.Add(_fecha, 1, 1);
            tl.Controls.Add(new Label { Text = "Motivo (obligatorio):", AutoSize = true, Anchor = AnchorStyles.Top | AnchorStyles.Left, ForeColor = EstilosUI.Titulo }, 0, 2);
            tl.Controls.Add(_motivo, 1, 2);

            _contador.Dock = DockStyle.Fill;
            _contador.ForeColor = EstilosUI.Subtitulo;
            _contador.TextAlign = ContentAlignment.MiddleLeft;
            _contador.Text = "0/300";
            _motivo.TextChanged += delegate { _contador.Text = _motivo.Text.Length + "/300"; };
            tl.Controls.Add(_contador, 1, 3);

            Button[] pie = EstilosUI.PieDialogo(tl, 4, "Retirar matrícula", EstilosUI.Rojo, delegate
            {
                if (string.IsNullOrWhiteSpace(_motivo.Text))
                {
                    MessageBox.Show(this, "El motivo es obligatorio para retirar una matrícula.", "Campo requerido", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                    _motivo.Focus();
                    return;
                }
                if (_fecha.Value.Date > DateTime.Today)
                {
                    MessageBox.Show(this, "La fecha efectiva no puede ser futura.", "Fecha no válida", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                    _fecha.Focus();
                    return;
                }
                DialogResult = DialogResult.OK;
                Close();
            });
            AcceptButton = pie[0];
            CancelButton = pie[1];
            ClientSize = new Size(560, 320);
        }
    }

    // =========================================================================
    //  8. FormGestionDocenteCurso — asignaciones docente ⇄ sección
    // =========================================================================
    public class FormGestionDocenteCurso : Form
    {
        private readonly ServicioMantenimientoAcademico _svc = new ServicioMantenimientoAcademico();
        private readonly Guid _actor;
        private bool _cargando;
        private string _docenteSeleccionado = Guid.Empty.ToString();

        private ComboBox _cboDocente;
        private ComboBox _cboEstado;
        private TextBox _txtFiltroSeccion;
        private DataGridView _dgvSinDocente;
        private DataGridView _dgvAsignaciones;
        private Button _btnAsignar;
        private Button _btnCerrar;
        private Button _btnActualizar;
        private Label _lblInfoDisp;
        private Label _lblInfoAsig;
        private SplitContainer _split;
        private bool _splitterAjustado;

        private IList<DocenteAcademico> _docentes = new List<DocenteAcademico>();
        private IList<SeccionAcademica> _sinDocente = new List<SeccionAcademica>();
        private IList<AsignacionDocenteAcademica> _asignaciones = new List<AsignacionDocenteAcademica>();
        private DataTable _tablaSinDocente;
        private DataTable _tablaAsignaciones;

        private const string FiltroTodas = "Todas";
        private const string FiltroVigentes = "Vigentes";
        private const string FiltroCerradas = "Cerradas";

        public FormGestionDocenteCurso() : this(Guid.Empty) { }   // mantener por compatibilidad; en runtime usar ctor(UsuarioSesion)
        public FormGestionDocenteCurso(Guid actorId)
        {
            _actor = actorId;
            Text = "Gestión de asignaciones — Docente a sección";
            StartPosition = FormStartPosition.CenterParent;
            MinimumSize = new Size(1000, 640);
            Size = new Size(1280, 780);
            BackColor = EstilosUI.Fondo;
            Font = EstilosUI.FuenteCuerpo;
            ConstruirUI();
            Load += delegate { EstilosUI.AjustarSplitter(_split, ref _splitterAjustado); };
            _split.Resize += delegate { EstilosUI.AjustarSplitter(_split, ref _splitterAjustado); };
            Shown += delegate { EstilosUI.AjustarSplitter(_split, ref _splitterAjustado); EstilosUI.EjecutarAccion(this, Cargar); };
        }
        public FormGestionDocenteCurso(UsuarioSesion usuario) : this(usuario == null ? Guid.Empty : usuario.UsuarioId) { }

        private void ConstruirUI()
        {
            Controls.Add(CrearEncabezado());
            Controls.Add(CrearBarraFiltros());
            Controls.Add(CrearBotonera());

            _split = new SplitContainer { Dock = DockStyle.Fill };
            EstilosUI.PrepararSplitter(_split);

            // Panel izquierdo: secciones sin docente + filtro rápido
            _split.Panel1.Padding = new Padding(20, 8, 10, 10);
            _split.Panel1.Controls.Add(CrearPanelSecciones());
            _split.Panel1.Controls.Add(CrearFilaFiltroSeccion());
            _split.Panel1.Controls.Add(EstilosUI.TituloPanel("Secciones sin docente asignado"));

            // Panel derecho: historial de asignaciones + filtro de estado
            _split.Panel2.Padding = new Padding(10, 8, 20, 10);
            _split.Panel2.Controls.Add(CrearPanelAsignaciones());
            _split.Panel2.Controls.Add(CrearFilaFiltroEstado());
            _split.Panel2.Controls.Add(EstilosUI.TituloPanel("Historial de asignaciones"));

            Controls.Add(_split);
        }

        private Panel CrearEncabezado()
        {
            string subtitulo = _actor == Guid.Empty
                ? "Asigna docentes a secciones libres. Advertencia: sin sesión autenticada no será posible asignar ni cerrar asignaciones."
                : "Selecciona el docente, elige las secciones sin docente y confirma la asignación. Puedes cubrir varias secciones en una sola operación.";
            return EstilosUI.Encabezado("Asignaciones — Docente a sección", subtitulo);
        }

        private Panel CrearBarraFiltros()
        {
            Panel barra = new Panel { Dock = DockStyle.Top, Height = 54, BackColor = EstilosUI.Fondo, Padding = new Padding(20, 10, 10, 6) };
            Label lDoc = new Label { Text = "Docente:", AutoSize = true, Location = new Point(0, 16), ForeColor = EstilosUI.Titulo };
            _cboDocente = EstilosUI.Combo(470);
            _cboDocente.Location = new Point(68, 12);
            _cboDocente.SelectedIndexChanged += delegate { if (!_cargando) EstilosUI.EjecutarAccion(this, CargarAsignaciones); };
            barra.Controls.Add(lDoc);
            barra.Controls.Add(_cboDocente);
            return barra;
        }

        private FlowLayoutPanel CrearBotonera()
        {
            FlowLayoutPanel barra = new FlowLayoutPanel { Dock = DockStyle.Top, Height = 96, BackColor = EstilosUI.Fondo, Padding = new Padding(20, 8, 0, 0), WrapContents = true, AutoScroll = false };
            _btnAsignar = EstilosUI.Boton("Asignar docente en selección", EstilosUI.Azul, BtnAsignar_Click);
            _btnCerrar = EstilosUI.Boton("Cerrar asignación", EstilosUI.Rojo, BtnCerrar_Click);
            _btnActualizar = EstilosUI.Boton("Actualizar", EstilosUI.Gris, delegate { EstilosUI.EjecutarAccion(this, Cargar); });
            barra.Controls.Add(_btnAsignar);
            barra.Controls.Add(_btnCerrar);
            barra.Controls.Add(_btnActualizar);
            return barra;
        }

        private Panel CrearFilaFiltroSeccion()
        {
            Panel fila = new Panel { Dock = DockStyle.Top, Height = 34, BackColor = EstilosUI.Fondo, Padding = new Padding(0, 4, 0, 0) };
            Label lbl = new Label { Text = "Filtrar sección:", AutoSize = true, Location = new Point(0, 6), ForeColor = EstilosUI.Subtitulo };
            _txtFiltroSeccion = new TextBox { Width = 320, Location = new Point(100, 3), Font = EstilosUI.FuenteCuerpo };
            _txtFiltroSeccion.PlaceholderTextCompat("Curso, programa o periodo...");
            _txtFiltroSeccion.TextChanged += delegate { AplicarFiltroSecciones(); };
            fila.Controls.Add(lbl);
            fila.Controls.Add(_txtFiltroSeccion);
            return fila;
        }

        private Panel CrearFilaFiltroEstado()
        {
            Panel fila = new Panel { Dock = DockStyle.Top, Height = 36, BackColor = EstilosUI.Fondo, Padding = new Padding(0, 4, 0, 0) };
            Label lbl = new Label { Text = "Estado:", AutoSize = true, Location = new Point(0, 7), ForeColor = EstilosUI.Subtitulo };
            _cboEstado = EstilosUI.Combo(140);
            _cboEstado.Location = new Point(58, 4);
            _cboEstado.Items.AddRange(new object[] { FiltroTodas, FiltroVigentes, FiltroCerradas });
            _cboEstado.SelectedIndex = (int)0;
            _cboEstado.SelectedIndexChanged += delegate { EstilosUI.EjecutarAccion(this, CargarAsignaciones); };
            fila.Controls.Add(lbl);
            fila.Controls.Add(_cboEstado);
            return fila;
        }

        private Panel CrearPanelSecciones()
        {
            Panel contenedor = new Panel { Dock = DockStyle.Fill };
            _lblInfoDisp = EstilosUI.EtiquetaInfo();
            _dgvSinDocente = EstilosUI.Grilla(true);
            _dgvSinDocente.Dock = DockStyle.Fill;
            _dgvSinDocente.SelectionChanged += RefrescarBotonesAccion;
            contenedor.Controls.Add(_dgvSinDocente);
            contenedor.Controls.Add(_lblInfoDisp);
            return contenedor;
        }

        private Panel CrearPanelAsignaciones()
        {
            Panel contenedor = new Panel { Dock = DockStyle.Fill };
            _lblInfoAsig = EstilosUI.EtiquetaInfo();
            _dgvAsignaciones = EstilosUI.Grilla(false);
            _dgvAsignaciones.Dock = DockStyle.Fill;
            _dgvAsignaciones.RowPrePaint += ColorearAsignacion;
            _dgvAsignaciones.SelectionChanged += RefrescarBotonesAccion;
            contenedor.Controls.Add(_dgvAsignaciones);
            contenedor.Controls.Add(_lblInfoAsig);
            return contenedor;
        }

        private void Cargar()
        {
            _cargando = true;
            try
            {
                _docentes = _svc.ObtenerDocentesActivos();
                List<Eleccion> items = _docentes
                    .Select(delegate (DocenteAcademico d) { return new Eleccion(d.Id, d.NombreCompleto + " — " + d.Especialidad); })
                    .ToList();
                items.Insert(0, new Eleccion(Guid.Empty, "(Selecciona un docente)"));

                _cboDocente.DataSource = null;
                _cboDocente.DisplayMember = "Nombre";
                _cboDocente.ValueMember = "Id";
                _cboDocente.DataSource = items;
                EstilosUI.SeleccionarPorValor(_cboDocente, _docenteSeleccionado);
            }
            finally { _cargando = false; }

            CargarAsignaciones();
            CargarSeccionesSinDocente();
        }

        private void CargarAsignaciones()
        {
            Guid docId = Guid.Empty;
            if (_cboDocente.SelectedValue != null) Guid.TryParse(Convert.ToString(_cboDocente.SelectedValue), out docId);
            _docenteSeleccionado = docId.ToString();

            _asignaciones = _svc.ObtenerAsignaciones();
            List<AsignacionDocenteAcademica> filtradas = _asignaciones
                .Where(delegate (AsignacionDocenteAcademica a) { return docId == Guid.Empty || a.DocenteId == docId; })
                .ToList();

            string estadoFiltro = _cboEstado == null || _cboEstado.SelectedItem == null ? FiltroTodas : Convert.ToString(_cboEstado.SelectedItem);
            if (estadoFiltro == FiltroVigentes) filtradas = filtradas.Where(delegate (AsignacionDocenteAcademica a) { return !a.FechaFin.HasValue; }).ToList();
            else if (estadoFiltro == FiltroCerradas) filtradas = filtradas.Where(delegate (AsignacionDocenteAcademica a) { return a.FechaFin.HasValue; }).ToList();

            _tablaAsignaciones = new DataTable();
            _tablaAsignaciones.Columns.Add("Id", typeof(Guid));
            _tablaAsignaciones.Columns.Add("Sección", typeof(string));
            _tablaAsignaciones.Columns.Add("Docente", typeof(string));
            _tablaAsignaciones.Columns.Add("Inicio", typeof(string));
            _tablaAsignaciones.Columns.Add("Fin", typeof(string));
            _tablaAsignaciones.Columns.Add("Estado", typeof(string));
            _tablaAsignaciones.Columns.Add("Motivo", typeof(string));
            foreach (AsignacionDocenteAcademica a in filtradas)
                _tablaAsignaciones.Rows.Add(a.Id, a.Seccion, a.Docente,
                    a.FechaInicio.ToString("dd/MM/yyyy"),
                    a.FechaFin.HasValue ? a.FechaFin.Value.ToString("dd/MM/yyyy") : "— Vigente",
                    a.FechaFin.HasValue ? "Cerrada" : "Vigente",
                    a.Motivo);
            _dgvAsignaciones.DataSource = _tablaAsignaciones;
            if (_dgvAsignaciones.Columns.Contains("Id")) _dgvAsignaciones.Columns["Id"].Visible = false;
            if (_dgvAsignaciones.Columns.Contains("Sección")) _dgvAsignaciones.Columns["Sección"].AutoSizeMode = DataGridViewAutoSizeColumnMode.Fill;
            if (_dgvAsignaciones.Columns.Contains("Motivo")) _dgvAsignaciones.Columns["Motivo"].AutoSizeMode = DataGridViewAutoSizeColumnMode.Fill;
            _lblInfoAsig.Text = filtradas.Count + " asignación(es)" + (docId == Guid.Empty ? string.Empty : " del docente seleccionado") +
                ". Selecciona una vigente y usa «Cerrar asignación» para finalizarla.";
            RefrescarBotonesAccion();
        }

        private void ColorearAsignacion(object sender, DataGridViewRowPrePaintEventArgs e)
        {
            DataGridView dgv = _dgvAsignaciones;
            if (e.RowIndex < 0 || !dgv.Columns.Contains("Estado")) return;
            string est = Convert.ToString(dgv.Rows[e.RowIndex].Cells["Estado"].Value);
            dgv.Rows[e.RowIndex].DefaultCellStyle.BackColor =
                string.Equals(est, "Vigente", StringComparison.Ordinal) ? EstilosUI.FilaActiva : Color.Empty;
        }

        private void CargarSeccionesSinDocente()
        {
            _sinDocente = _svc.ObtenerSeccionesActivas().Where(delegate (SeccionAcademica s) { return !s.TieneDocenteAsignado; }).ToList();

            _tablaSinDocente = new DataTable();
            _tablaSinDocente.Columns.Add("Id", typeof(Guid));
            _tablaSinDocente.Columns.Add("Sección", typeof(string));
            _tablaSinDocente.Columns.Add("Programa", typeof(string));
            _tablaSinDocente.Columns.Add("Periodo", typeof(string));
            _tablaSinDocente.Columns.Add("Matriculados", typeof(int));
            _tablaSinDocente.Columns.Add("Cupo", typeof(int));
            foreach (SeccionAcademica s in _sinDocente)
                _tablaSinDocente.Rows.Add(s.Id, s.Curso, s.Programa, s.Periodo, s.Matriculados, s.Cupo);
            _dgvSinDocente.DataSource = _tablaSinDocente;
            AplicarColumnasSecciones();
            AplicarFiltroSecciones();
            _lblInfoDisp.Text = _sinDocente.Count > 0
                ? _sinDocente.Count + " sección(es) sin docente. Selecciona una o varias y presiona «Asignar docente en selección»."
                : "Todas las secciones activas tienen docente asignado.";
        }

        private void AplicarColumnasSecciones()
        {
            if (_dgvSinDocente.Columns.Contains("Id")) _dgvSinDocente.Columns["Id"].Visible = false;
            if (_dgvSinDocente.Columns.Contains("Sección")) _dgvSinDocente.Columns["Sección"].AutoSizeMode = DataGridViewAutoSizeColumnMode.Fill;
        }

        private void AplicarFiltroSecciones()
        {
            if (_tablaSinDocente == null) return;
            string texto = (_txtFiltroSeccion == null ? string.Empty : _txtFiltroSeccion.Text ?? string.Empty).Trim();
            DataView vista = _tablaSinDocente.DefaultView;
            vista.RowFilter = texto.Length == 0 ? string.Empty : EscaparFiltro(texto);
            _dgvSinDocente.DataSource = vista;
            AplicarColumnasSecciones();
            if (_lblInfoDisp != null && texto.Length > 0)
                _lblInfoDisp.Text = _dgvSinDocente.RowCount + " sección(es) coinciden con el filtro.";
            RefrescarBotonesAccion();
        }

        private static string EscaparFiltro(string texto)
        {
            string seguro = texto.Replace("'", "''").Replace("[", "[[]").Replace("%", "[%]").Replace("*", "[*]");
            return "CONVERT([Sección], 'System.String') LIKE '%" + seguro + "%'" +
                   " OR CONVERT([Programa], 'System.String') LIKE '%" + seguro + "%'" +
                   " OR CONVERT([Periodo], 'System.String') LIKE '%" + seguro + "%'";
        }

        private void RefrescarBotonesAccion(object sender, EventArgs e) { RefrescarBotonesAccion(); }

        private void RefrescarBotonesAccion()
        {
            Guid docId = Guid.Empty;
            if (_cboDocente != null && _cboDocente.SelectedValue != null) Guid.TryParse(Convert.ToString(_cboDocente.SelectedValue), out docId);
            int seleccionadas = _dgvSinDocente == null ? 0 : _dgvSinDocente.SelectedRows.Count;
            _btnAsignar.Enabled = _actor != Guid.Empty && docId != Guid.Empty && seleccionadas > 0;
            _btnAsignar.Text = seleccionadas > 1
                ? "Asignar docente en selección (" + seleccionadas + ")"
                : "Asignar docente en selección";

            DataGridViewRow fila = _dgvAsignaciones == null ? null : _dgvAsignaciones.CurrentRow;
            bool vigente = false;
            if (fila != null && _dgvAsignaciones.Columns.Contains("Estado"))
                vigente = string.Equals(Convert.ToString(fila.Cells["Estado"].Value), "Vigente", StringComparison.Ordinal);
            _btnCerrar.Enabled = _actor != Guid.Empty && vigente;
        }

        private void BtnAsignar_Click(object sender, EventArgs e)
        {
            EstilosUI.EjecutarAccion(this, delegate
            {
                if (_actor == Guid.Empty)
                    throw new ArgumentException("Para asignar docentes se requiere el usuario autenticado (abra el formulario desde una sesión iniciada).");

                Guid docId = Guid.Empty;
                if (_cboDocente.SelectedValue == null || !Guid.TryParse(Convert.ToString(_cboDocente.SelectedValue), out docId) || docId == Guid.Empty)
                    throw new InvalidOperationException("Selecciona un docente antes de asignar.");

                List<Guid> seleccionadas = new List<Guid>();
                foreach (DataGridViewRow fila in _dgvSinDocente.SelectedRows)
                {
                    object id = fila.Cells["Id"].Value;
                    Guid sid;
                    if (id != null && Guid.TryParse(Convert.ToString(id), out sid)) seleccionadas.Add(sid);
                }
                if (seleccionadas.Count == 0)
                    throw new InvalidOperationException("Selecciona al menos una sección en la grilla izquierda (usa Ctrl o Shift para elegir varias).");

                DocenteAcademico docente = _docentes.FirstOrDefault(delegate (DocenteAcademico d) { return d.Id == docId; });
                string nombreDocente = docente == null ? "el docente seleccionado" : docente.NombreCompleto;
                using (FormAsignarDocente dlg = new FormAsignarDocente(nombreDocente, seleccionadas.Count))
                {
                    if (dlg.ShowDialog(this) != DialogResult.OK) return;
                    _svc.AsignarDocente(seleccionadas, docId, dlg.FechaInicio, dlg.Motivo, _actor);
                    CargarSeccionesSinDocente();
                    CargarAsignaciones();
                    MessageBox.Show(this, "Se asignó a " + nombreDocente + " en " + seleccionadas.Count + " sección(es) correctamente.",
                        "Asignación registrada", MessageBoxButtons.OK, MessageBoxIcon.Information);
                }
            });
        }

        private void BtnCerrar_Click(object sender, EventArgs e)
        {
            EstilosUI.EjecutarAccion(this, delegate
            {
                if (_actor == Guid.Empty)
                    throw new ArgumentException("Para cerrar asignaciones se requiere el usuario autenticado (abra el formulario desde una sesión iniciada).");

                DataGridViewRow fila = _dgvAsignaciones.CurrentRow;
                if (fila == null) throw new InvalidOperationException("Selecciona una asignación de la lista derecha.");

                string estado = Convert.ToString(fila.Cells["Estado"].Value);
                if (!string.Equals(estado, "Vigente", StringComparison.Ordinal))
                    throw new InvalidOperationException("Solo se pueden cerrar asignaciones vigentes.");

                Guid asigId;
                object valor = fila.Cells["Id"].Value;
                if (valor == null || !Guid.TryParse(Convert.ToString(valor), out asigId))
                    throw new InvalidOperationException("La asignación seleccionada no es válida. Actualiza la lista e inténtalo de nuevo.");

                string resumen = Convert.ToString(fila.Cells["Sección"].Value);
                AsignacionDocenteAcademica asig = _asignaciones.FirstOrDefault(delegate (AsignacionDocenteAcademica a) { return a.Id == asigId; });
                DateTime? inicio = asig == null ? (DateTime?)null : asig.FechaInicio;
                using (FormCerrarAsignacion dlg = new FormCerrarAsignacion(resumen, inicio))
                {
                    if (dlg.ShowDialog(this) != DialogResult.OK) return;
                    _svc.CerrarAsignacion(asigId, dlg.FechaFin, dlg.Motivo, _actor);
                    CargarAsignaciones();
                    CargarSeccionesSinDocente();
                    MessageBox.Show(this, "Asignación cerrada correctamente.", "Cierre registrado", MessageBoxButtons.OK, MessageBoxIcon.Information);
                }
            });
        }
    }

    // =========================================================================
    //  9. FormAsignarDocente — confirmación con contexto
    // =========================================================================
    internal class FormAsignarDocente : Form
    {
        private readonly DateTimePicker _inicio = new DateTimePicker();
        private readonly TextBox _motivo = new TextBox();
        private readonly Label _contador = new Label();

        public DateTime FechaInicio { get { return _inicio.Value.Date; } }
        public string Motivo { get { return _motivo.Text.Trim(); } }

        public FormAsignarDocente() : this(null, 0) { }

        public FormAsignarDocente(string nombreDocente, int cantidadSecciones)
        {
            TableLayoutPanel tl = EstilosUI.EsqueletoDialogo(this, "Confirmar asignación docente", 150, 30, 44, 44, 30, 0);
            if (!string.IsNullOrEmpty(nombreDocente))
            {
                Label lblResumen = new Label
                {
                    Text = "Docente: " + nombreDocente + "  ·  Secciones: " + cantidadSecciones,
                    Dock = DockStyle.Fill,
                    ForeColor = EstilosUI.Titulo,
                    Font = EstilosUI.FuentePanel,
                    TextAlign = ContentAlignment.MiddleLeft
                };
                tl.Controls.Add(lblResumen, 0, 0);
                tl.SetColumnSpan(lblResumen, 2);
            }

            _inicio.Format = DateTimePickerFormat.Short;
            _inicio.Value = DateTime.Today;
            _inicio.Width = 170;
            _motivo.MaxLength = 200;
            _motivo.Dock = DockStyle.Fill;

            tl.Controls.Add(new Label { Text = "Fecha de inicio:", AutoSize = true, Anchor = AnchorStyles.Left, ForeColor = EstilosUI.Titulo }, 0, 1);
            tl.Controls.Add(_inicio, 1, 1);
            tl.Controls.Add(new Label { Text = "Motivo (opcional):", AutoSize = true, Anchor = AnchorStyles.Left, ForeColor = EstilosUI.Titulo }, 0, 2);
            tl.Controls.Add(_motivo, 1, 2);

            _contador.Dock = DockStyle.Fill;
            _contador.ForeColor = EstilosUI.Subtitulo;
            _contador.TextAlign = ContentAlignment.MiddleLeft;
            _contador.Text = "0/200";
            _motivo.TextChanged += delegate { _contador.Text = _motivo.Text.Length + "/200"; };
            tl.Controls.Add(_contador, 1, 3);

            Button[] pie = EstilosUI.PieDialogo(tl, 4, "Confirmar asignación", EstilosUI.Azul, delegate { DialogResult = DialogResult.OK; Close(); });
            AcceptButton = pie[0];
            CancelButton = pie[1];
            ClientSize = new Size(560, 300);
        }
    }

    // =========================================================================
    //  10. FormCerrarAsignacion — con tope de fecha según inicio
    // =========================================================================
    internal class FormCerrarAsignacion : Form
    {
        private readonly DateTimePicker _fin = new DateTimePicker();
        private readonly TextBox _motivo = new TextBox();
        private readonly Label _contador = new Label();

        public DateTime FechaFin { get { return _fin.Value.Date; } }
        public string Motivo { get { return _motivo.Text.Trim(); } }

        public FormCerrarAsignacion() : this(null, null) { }

        public FormCerrarAsignacion(string resumenSeccion, DateTime? fechaInicio)
        {
            TableLayoutPanel tl = EstilosUI.EsqueletoDialogo(this, "Cerrar asignación docente", 150, 30, 44, 44, 30, 0);
            if (!string.IsNullOrEmpty(resumenSeccion))
            {
                Label lblResumen = new Label
                {
                    Text = "Sección: " + resumenSeccion,
                    Dock = DockStyle.Fill,
                    ForeColor = EstilosUI.Titulo,
                    Font = EstilosUI.FuentePanel,
                    TextAlign = ContentAlignment.MiddleLeft
                };
                tl.Controls.Add(lblResumen, 0, 0);
                tl.SetColumnSpan(lblResumen, 2);
            }

            _fin.Format = DateTimePickerFormat.Short;
            _fin.Value = DateTime.Today;
            _fin.Width = 170;
            if (fechaInicio.HasValue)
            {
                DateTime minimo = fechaInicio.Value.Date;
                if (minimo < DateTimePicker.MinimumDateTime) minimo = DateTimePicker.MinimumDateTime;
                if (minimo > DateTimePicker.MaximumDateTime) minimo = DateTimePicker.MaximumDateTime;
                _fin.MinDate = minimo;   // impide cerrar con fecha anterior al inicio real de la asignación
            }
            _motivo.MaxLength = 200;
            _motivo.Dock = DockStyle.Fill;

            tl.Controls.Add(new Label { Text = "Fecha de cierre:", AutoSize = true, Anchor = AnchorStyles.Left, ForeColor = EstilosUI.Titulo }, 0, 1);
            tl.Controls.Add(_fin, 1, 1);
            tl.Controls.Add(new Label { Text = "Motivo (opcional):", AutoSize = true, Anchor = AnchorStyles.Left, ForeColor = EstilosUI.Titulo }, 0, 2);
            tl.Controls.Add(_motivo, 1, 2);

            _contador.Dock = DockStyle.Fill;
            _contador.ForeColor = EstilosUI.Subtitulo;
            _contador.TextAlign = ContentAlignment.MiddleLeft;
            _contador.Text = "0/200";
            _motivo.TextChanged += delegate { _contador.Text = _motivo.Text.Length + "/200"; };
            tl.Controls.Add(_contador, 1, 3);

            Button[] pie = EstilosUI.PieDialogo(tl, 4, "Cerrar asignación", EstilosUI.Rojo, delegate
            {
                if (fechaInicio.HasValue && _fin.Value.Date < fechaInicio.Value.Date)
                {
                    MessageBox.Show(this, "La fecha de cierre no puede ser anterior al inicio de la asignación (" + fechaInicio.Value.ToString("dd/MM/yyyy") + ").",
                        "Fecha no válida", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                    _fin.Focus();
                    return;
                }
                DialogResult = DialogResult.OK;
                Close();
            });
            AcceptButton = pie[0];
            CancelButton = pie[1];
            ClientSize = new Size(560, 300);
        }
    }

    // =========================================================================
    //  11. Eleccion — item de combo con Id estable y conversión segura a Guid
    // =========================================================================
    internal sealed class Eleccion
    {
        public string Id { get; private set; }
        public string Nombre { get; private set; }

        public Eleccion(Guid id, string nombre) { Id = id.ToString(); Nombre = nombre; }
        public Eleccion(string id, string nombre) { Id = id; Nombre = nombre; }

        /// <summary>Guid del ítem (Guid.Empty si el Id no es convertible).</summary>
        public Guid GuidValor()
        {
            Guid g;
            return Guid.TryParse(Id, out g) ? g : Guid.Empty;
        }

        /// <summary>Convierte el SelectedValue de un combo en Guid de forma segura.</summary>
        public static Guid ComoGuid(object selectedValue)
        {
            Guid g;
            return selectedValue == null ? Guid.Empty : (Guid.TryParse(Convert.ToString(selectedValue), out g) ? g : Guid.Empty);
        }

        public override string ToString() { return Nombre; }

        public override bool Equals(object obj)
        {
            Eleccion otro = obj as Eleccion;
            return otro != null && string.Equals(Id, otro.Id, StringComparison.OrdinalIgnoreCase);
        }

        public override int GetHashCode() { return Id == null ? 0 : StringComparer.OrdinalIgnoreCase.GetHashCode(Id); }
    }

    // =========================================================================
    //  12. SelectorMultipleAcademico — selección múltiple con buscador y contador
    // =========================================================================
    internal sealed class SelectorMultipleAcademico : Form
    {
        private readonly CheckedListBox opciones = new CheckedListBox();
        private readonly TextBox buscador = new TextBox();
        private readonly Label contador = new Label();
        private readonly List<Eleccion> todos = new List<Eleccion>();

        public IList<Guid> Seleccionados
        {
            get { return opciones.CheckedItems.Cast<Eleccion>().Select(delegate (Eleccion x) { return Guid.Parse(x.Id); }).ToList(); }
        }

        public SelectorMultipleAcademico(string titulo, string instruccion, IList<Eleccion> elementos)
        {
            if (elementos != null) todos.AddRange(elementos);

            Text = titulo;
            StartPosition = FormStartPosition.CenterParent;
            FormBorderStyle = FormBorderStyle.Sizable;
            MinimumSize = new Size(650, 460);
            Size = new Size(840, 580);
            ShowInTaskbar = false;
            BackColor = EstilosUI.Fondo;
            Font = EstilosUI.FuenteCuerpo;

            TableLayoutPanel layout = new TableLayoutPanel { Dock = DockStyle.Fill, Padding = new Padding(18), ColumnCount = 1, RowCount = 5 };
            layout.RowStyles.Add(new RowStyle(SizeType.Absolute, 52));   // instrucción
            layout.RowStyles.Add(new RowStyle(SizeType.Absolute, 40));   // buscador
            layout.RowStyles.Add(new RowStyle(SizeType.Percent, 100));  // lista
            layout.RowStyles.Add(new RowStyle(SizeType.Absolute, 26));   // contador
            layout.RowStyles.Add(new RowStyle(SizeType.Absolute, 54));   // pie de botones
            Controls.Add(layout);

            Label ayuda = new Label { Text = instruccion + " Marca una o varias opciones.", Dock = DockStyle.Fill, ForeColor = EstilosUI.Subtitulo, TextAlign = ContentAlignment.MiddleLeft, Font = EstilosUI.FuenteBase };
            layout.Controls.Add(ayuda, 0, 0);

            buscador.Dock = DockStyle.Fill;
            buscador.Font = EstilosUI.FuenteCuerpo;
            buscador.Margin = new Padding(0, 6, 0, 6);
            buscador.PlaceholderTextCompat("Buscar en la lista...");
            buscador.TextChanged += delegate { Repoblar(); };
            layout.Controls.Add(buscador, 0, 1);

            opciones.Dock = DockStyle.Fill;
            opciones.CheckOnClick = true;
            opciones.IntegralHeight = false;
            opciones.BorderStyle = BorderStyle.FixedSingle;
            opciones.BackColor = Color.White;
            opciones.Font = new Font("Segoe UI", 10F);
            opciones.ItemCheck += delegate { BeginInvoke((MethodInvoker)delegate { ActualizarContador(); }); };
            opciones.DoubleClick += delegate
            {
                int indice = opciones.SelectedIndex;
                if (indice >= 0) opciones.SetItemChecked(indice, !opciones.GetItemChecked(indice));
            };
            Repoblar();
            layout.Controls.Add(opciones, 0, 2);

            contador.Dock = DockStyle.Fill;
            contador.ForeColor = EstilosUI.Titulo;
            contador.TextAlign = ContentAlignment.MiddleLeft;
            contador.Font = EstilosUI.FuentePanel;
            ActualizarContador();
            layout.Controls.Add(contador, 0, 3);

            FlowLayoutPanel pie = new FlowLayoutPanel { Dock = DockStyle.Fill, FlowDirection = FlowDirection.RightToLeft, Padding = new Padding(0, 10, 0, 0), WrapContents = false };
            Button aceptar = EstilosUI.Boton("Confirmar selección", EstilosUI.Verde, delegate
            {
                if (opciones.CheckedItems.Count == 0)
                {
                    MessageBox.Show(this, "Selecciona al menos una opción para continuar.", "Selección requerida", MessageBoxButtons.OK, MessageBoxIcon.Information);
                    return;
                }
                DialogResult = DialogResult.OK;
                Close();
            });
            Button cancelar = new Button { Text = "Cancelar", DialogResult = DialogResult.Cancel, Width = 100, Height = 36, Font = EstilosUI.FuenteBoton };
            Button limpiar = EstilosUI.Boton("Limpiar", EstilosUI.Gris, delegate { ForzarEstados(false); });
            Button marcarTodos = EstilosUI.Boton("Seleccionar todos", EstilosUI.Azul, delegate { ForzarEstados(true); });
            pie.Controls.Add(cancelar);
            pie.Controls.Add(aceptar);
            pie.Controls.Add(limpiar);
            pie.Controls.Add(marcarTodos);
            layout.Controls.Add(pie, 0, 4);
            AcceptButton = aceptar;
            CancelButton = cancelar;
        }

        private void ForzarEstados(bool marcados)
        {
            for (int i = 0; i < opciones.Items.Count; i++) opciones.SetItemChecked(i, marcados);
        }

        private void Repoblar()
        {
            // conservar los ítems ya marcados al filtrar
            HashSet<string> marcados = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
            foreach (object item in opciones.CheckedItems)
            {
                Eleccion e = item as Eleccion;
                if (e != null) marcados.Add(e.Id);
            }
            opciones.BeginUpdate();
            opciones.Items.Clear();
            string texto = (buscador.Text ?? string.Empty).Trim();
            foreach (Eleccion e in todos)
            {
                if (texto.Length > 0 && e.Nombre.IndexOf(texto, StringComparison.CurrentCultureIgnoreCase) < 0) continue;
                bool marcado = marcados.Contains(e.Id);
                opciones.Items.Add(e, marcado);
            }
            opciones.EndUpdate();
            ActualizarContador();
        }

        private void ActualizarContador()
        {
            contador.Text = opciones.CheckedItems.Count + " de " + opciones.Items.Count + " seleccionados";
        }
    }

    // =========================================================================
    //  13. EditorAcademico — formulario de campos con validación sin perder datos
    // =========================================================================
    internal sealed class EditorAcademico : Form
    {
        private readonly TableLayoutPanel raiz = new TableLayoutPanel();
        private readonly TableLayoutPanel campos = new TableLayoutPanel();
        private readonly Label aviso = new Label();
        private readonly FlowLayoutPanel pie = new FlowLayoutPanel();
        private Panel lienzoCampos;
        private int filas;
        private readonly Dictionary<string, Control> controles = new Dictionary<string, Control>();
        private readonly Dictionary<string, string> etiquetas = new Dictionary<string, string>();
        private readonly HashSet<string> requeridos = new HashSet<string>(StringComparer.Ordinal);
        private readonly Dictionary<string, DateTimePicker> fechas = new Dictionary<string, DateTimePicker>();
        private readonly Dictionary<string, DateTimePicker> fechasOpcionales = new Dictionary<string, DateTimePicker>();
        private readonly Dictionary<string, CheckBox> fechaMarcada = new Dictionary<string, CheckBox>();
        private readonly List<string> ordenCampos = new List<string>();
        private int fila;

        public EditorAcademico(string titulo)
        {
            Text = titulo;
            StartPosition = FormStartPosition.CenterParent;
            FormBorderStyle = FormBorderStyle.FixedDialog;
            MaximizeBox = false;
            MinimizeBox = false;
            ShowInTaskbar = false;
            BackColor = EstilosUI.Fondo;
            Font = EstilosUI.FuenteCuerpo;
            MinimumSize = new Size(560, 240);
            Width = 560;

            // Tres bandas: aviso arriba, campos con scroll al centro, pie fijo abajo.
            raiz.Dock = DockStyle.Fill;
            raiz.ColumnCount = 1;
            raiz.RowCount = 3;
            raiz.RowStyles.Add(new RowStyle(SizeType.Absolute, 32));   // aviso
            raiz.RowStyles.Add(new RowStyle(SizeType.Percent, 100));   // campos
            raiz.RowStyles.Add(new RowStyle(SizeType.Absolute, 62));  // pie
            Controls.Add(raiz);

            aviso.Dock = DockStyle.Fill;
            aviso.Visible = false;
            aviso.BackColor = Color.FromArgb(253, 243, 240);
            aviso.ForeColor = EstilosUI.Rojo;
            aviso.TextAlign = ContentAlignment.MiddleLeft;
            aviso.Padding = new Padding(8, 0, 8, 0);
            aviso.Font = EstilosUI.FuenteBase;
            raiz.Controls.Add(aviso, 0, 0);

            lienzoCampos = new Panel { Dock = DockStyle.Fill, AutoScroll = true, BackColor = EstilosUI.Fondo, Padding = new Padding(0, 4, 0, 8) };
            campos.Dock = DockStyle.Top;
            campos.AutoSize = true;
            campos.Padding = new Padding(20, 6, 20, 10);
            campos.ColumnCount = 2;
            campos.ColumnStyles.Add(new ColumnStyle(SizeType.Absolute, 165));
            campos.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 100));
            lienzoCampos.Controls.Add(campos);
            raiz.Controls.Add(lienzoCampos, 0, 1);

            pie.Dock = DockStyle.Fill;
            pie.FlowDirection = FlowDirection.RightToLeft;
            pie.Padding = new Padding(12, 10, 12, 8);
            pie.BackColor = EstilosUI.Panel;

            Button guardar = new Button { Text = "Guardar", Width = 110, Height = 34, BackColor = EstilosUI.Verde, ForeColor = Color.White, FlatStyle = FlatStyle.Flat, Font = EstilosUI.FuenteBoton, Cursor = Cursors.Hand };
            guardar.FlatAppearance.BorderSize = 0;
            guardar.Click += ValidarYAceptar;
            Button cancelar = new Button { Text = "Cancelar", DialogResult = DialogResult.Cancel, Width = 100, Height = 34, Font = EstilosUI.FuenteBoton };
            pie.Controls.Add(cancelar);
            pie.Controls.Add(guardar);
            raiz.Controls.Add(pie, 0, 2);
            AcceptButton = guardar;
            CancelButton = cancelar;

            Shown += delegate { AjustarAltoSegunCampos(); EnfocarPrimerCampo(); };
        }

        private void AjustarAltoSegunCampos()
        {
            // Alto determinista: aviso + pie + filas de campos (40 px cada una) + márgenes.
            int altoCampos = Math.Max(campos.PreferredSize.Height, filas * 40 + 16);
            int altoTotal = 32 + 62 + altoCampos + 52;   // aviso + pie + campos + bordes/form
            Rectangle area = Screen.FromControl(this).Bounds;
            int altoMaximo = Math.Max(320, area.Height - 160);
            ClientSize = new Size(560, Math.Min(altoTotal, altoMaximo));
            CenterToScreen();
        }

        private void ValidarYAceptar(object sender, EventArgs e)
        {
            foreach (string clave in ordenCampos)
            {
                if (!requeridos.Contains(clave)) continue;
                Control control;
                if (!controles.TryGetValue(clave, out control)) continue;

                TextBox texto = control as TextBox;
                if (texto != null && string.IsNullOrWhiteSpace(texto.Text))
                {
                    Rechazar(clave, control);
                    return;
                }
                ComboBox combo = control as ComboBox;
                if (combo != null)
                {
                    Guid g;
                    if (combo.SelectedValue == null || !Guid.TryParse(Convert.ToString(combo.SelectedValue), out g) || g == Guid.Empty)
                    {
                        Rechazar(clave, control);
                        return;
                    }
                }
            }
            aviso.Visible = false;
            DialogResult = DialogResult.OK;
            Close();
        }

        private void Rechazar(string clave, Control control)
        {
            string etiqueta;
            etiquetas.TryGetValue(clave, out etiqueta);
            aviso.Text = "Complete el campo obligatorio: " + (string.IsNullOrEmpty(etiqueta) ? clave : etiqueta.Replace(" *", string.Empty));
            aviso.Visible = true;
            control.Focus();
            TextBox texto = control as TextBox;
            if (texto != null) texto.SelectAll();
        }

        private void EnfocarPrimerCampo()
        {
            foreach (string clave in ordenCampos)
            {
                Control control;
                if (controles.TryGetValue(clave, out control) && control.CanFocus) { control.Focus(); return; }
            }
        }

        /// <summary>Campo de texto. El parámetro maxLength reemplaza al antiguo "ancho".</summary>
        public void Texto(string etiqueta, string valor, string clave, int maxLength) { Texto(etiqueta, valor, clave, maxLength, false); }

        public void Texto(string etiqueta, string valor, string clave, int maxLength, bool obligatorio)
        {
            Fila(etiqueta, obligatorio);
            TextBox t = new TextBox { Dock = DockStyle.Fill, Text = valor ?? string.Empty, Margin = new Padding(3, 4, 3, 4), Font = EstilosUI.FuenteCuerpo };
            if (maxLength > 0) t.MaxLength = maxLength;
            campos.Controls.Add(t, 1, fila - 1);
            controles[clave] = t;
            Registrar(clave, etiqueta, obligatorio);
        }

        public void Fecha(string etiqueta, DateTime? valor, string clave)
        {
            Fila(etiqueta, false);
            DateTimePicker d = new DateTimePicker
            {
                Dock = DockStyle.Left,
                Width = 200,
                Format = DateTimePickerFormat.Short,
                Font = EstilosUI.FuenteCuerpo,
                Value = valor.HasValue && valor.Value >= DateTimePicker.MinimumDateTime && valor.Value <= DateTimePicker.MaximumDateTime ? valor.Value : DateTime.Today
            };
            campos.Controls.Add(d, 1, fila - 1);
            fechas[clave] = d;
            Registrar(clave, etiqueta, false);
        }

        public void FechaOpcional(string etiqueta, DateTime? valor, string clave)
        {
            Fila(etiqueta, false);
            FlowLayoutPanel panel = new FlowLayoutPanel { Dock = DockStyle.Fill, Height = 34, WrapContents = false };
            CheckBox check = new CheckBox { Text = "Informar", Checked = valor.HasValue, AutoSize = true, Margin = new Padding(3, 7, 8, 0) };
            DateTimePicker d = new DateTimePicker { Format = DateTimePickerFormat.Short, Width = 160, Enabled = valor.HasValue, Font = EstilosUI.FuenteCuerpo, Value = valor.HasValue && valor.Value >= DateTimePicker.MinimumDateTime && valor.Value <= DateTimePicker.MaximumDateTime ? valor.Value : DateTime.Today };
            check.CheckedChanged += delegate { d.Enabled = check.Checked; };
            panel.Controls.Add(check);
            panel.Controls.Add(d);
            campos.Controls.Add(panel, 1, fila - 1);
            fechasOpcionales[clave] = d;
            fechaMarcada[clave] = check;
            Registrar(clave, etiqueta, false);
        }

        public void Opciones(string etiqueta, IList<Eleccion> items, Guid valor, string clave) { Opciones(etiqueta, items, valor == Guid.Empty ? string.Empty : valor.ToString(), clave, false); }

        public void Opciones(string etiqueta, IList<Eleccion> items, Guid valor, string clave, bool obligatorio) { Opciones(etiqueta, items, valor == Guid.Empty ? string.Empty : valor.ToString(), clave, obligatorio); }

        public void Opciones(string etiqueta, IList<Eleccion> items, string valor, string clave) { Opciones(etiqueta, items, valor, clave, false); }

        public void Opciones(string etiqueta, IList<Eleccion> items, string valor, string clave, bool obligatorio)
        {
            Fila(etiqueta, obligatorio);
            ComboBox c = new ComboBox { Dock = DockStyle.Fill, DropDownStyle = ComboBoxStyle.DropDownList, Margin = new Padding(3, 4, 3, 4), Font = EstilosUI.FuenteCuerpo, FlatStyle = FlatStyle.Flat };
            // DataSource al final: evita que DisplayMember/ValueMember se pierdan al enlazar.
            if (items != null && items.Count > 0)
            {
                c.DisplayMember = "Nombre";
                c.ValueMember = "Id";
                c.DataSource = items;
                Guid g;
                if (!string.IsNullOrEmpty(valor) && Guid.TryParse(valor, out g))
                {
                    // Si el valor inicial no existe en la lista se deja la primera opción visible.
                    EstilosUI.SeleccionarPorValor(c, valor);
                }
            }
            campos.Controls.Add(c, 1, fila - 1);
            controles[clave] = c;
            Registrar(clave, etiqueta, obligatorio);
        }

        public string Valor(string clave)
        {
            Control c;
            if (!controles.TryGetValue(clave, out c) || c == null) return string.Empty;
            ComboBox combo = c as ComboBox;
            return combo == null ? ((TextBox)c).Text : Convert.ToString(combo.SelectedValue);
        }

        public DateTime? Fecha(string clave)
        {
            DateTimePicker d;
            if (fechas.TryGetValue(clave, out d)) return d.Value.Date;
            CheckBox check;
            if (fechaMarcada.TryGetValue(clave, out check))
            {
                DateTimePicker opcional;
                return check.Checked && fechasOpcionales.TryGetValue(clave, out opcional) ? (DateTime?)opcional.Value.Date : null;
            }
            return null;
        }

        private void Registrar(string clave, string etiqueta, bool obligatorio)
        {
            etiquetas[clave] = etiqueta;
            if (obligatorio) requeridos.Add(clave);
            if (!ordenCampos.Contains(clave)) ordenCampos.Add(clave);
        }

        private void Fila(string etiqueta, bool obligatorio)
        {
            campos.RowStyles.Add(new RowStyle(SizeType.Absolute, 40));
            filas++;
            Label l = new Label
            {
                Text = obligatorio ? etiqueta + " *" : etiqueta,
                AutoSize = false,
                Dock = DockStyle.Fill,
                TextAlign = ContentAlignment.MiddleLeft,
                ForeColor = obligatorio ? EstilosUI.Titulo : EstilosUI.Subtitulo,
                Font = EstilosUI.FuenteBase
            };
            campos.Controls.Add(l, 0, fila);
            fila++;
        }
    }

    // =========================================================================
    //  14. TextBoxCompat — placeholder real vía EM_SETCUEBANNER
    // =========================================================================
    internal static class TextBoxCompat
    {
        private const int EM_SETCUEBANNER = 0x1501;

        [System.Runtime.InteropServices.DllImport("user32.dll", CharSet = System.Runtime.InteropServices.CharSet.Unicode, SetLastError = false)]
        private static extern IntPtr SendMessage(IntPtr hWnd, int msg, IntPtr wParam, string lParam);

        /// <summary>Establece un placeholder nativo (cue banner) en el TextBox.</summary>
        public static void PlaceholderTextCompat(this TextBox textbox, string value)
        {
            if (textbox == null || textbox.Multiline) return;   // el cue banner no aplica a TextBox multilínea
            string texto = value ?? string.Empty;
            if (texto.Length == 0) return;

            if (textbox.IsHandleCreated) Aplicar(textbox, texto);
            else
            {
                EventHandler pendiente = null;
                pendiente = delegate
                {
                    textbox.HandleCreated -= pendiente;
                    Aplicar(textbox, texto);
                };
                textbox.HandleCreated += pendiente;
            }
        }

        private static void Aplicar(TextBox textbox, string texto)
        {
            try { SendMessage(textbox.Handle, EM_SETCUEBANNER, (IntPtr)1, texto); }
            catch { /* sin placeholder la búsqueda sigue siendo usable */ }
        }
    }
}

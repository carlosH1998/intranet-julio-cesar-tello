using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Drawing;
using System.Globalization;
using System.Linq;
using System.Windows.Forms;
using CapaEntidad;
using CapaNegocios;

namespace CapaPresentacion
{
    // =========================================================================
    //  1. FormRegistroNotasAsistencia — registro de calificaciones y asistencia
    //     Solo para Administrador o Docente autenticado (mismo contrato actual).
    // =========================================================================
    public class FormRegistroNotasAsistencia : Form
    {
        private readonly UsuarioSesion _usuario;
        private readonly ServicioNotasAsistencia _svc = new ServicioNotasAsistencia();
        private bool _cargando;
        private bool _notasSucias;
        private bool _asistenciaSucia;
        private bool _cambiandoPestanna;
        private string _seccionNotasId = string.Empty;
        private string _seccionAsistenciaId = string.Empty;
        private string _sesionId = string.Empty;
        private string _estadoRegistro;

        // ── pestaña Calificaciones ────────────────────────────────────────────
        private ComboBox _cboSeccionNotas;
        private Button _btnConfigurarPlan;
        private Button _btnActivarPlan;
        private Button _btnGuardarNotas;
        private Button _btnActualizarNotas;
        private Label _lblEstadoPlan;
        private DataGridView _dgvNotas;
        private Label _lblResumenNotas;

        // ── pestaña Asistencia ────────────────────────────────────────────────
        private ComboBox _cboSeccionAsistencia;
        private ComboBox _cboSesiones;
        private Button _btnNuevaSesion;
        private Button _btnGuardarPase;
        private Button _btnCerrarPase;
        private Button _btnMarcarPresentes;
        private Button _btnActualizarAsistencia;
        private DataGridView _dgvAsistencia;
        private Label _lblResumenAsistencia;

        // Constantes de negocio (idénticas a las validadas por ServicioNotasAsistencia).
        private const decimal NotaMinima = 0m;
        private const decimal NotaMaxima = 20m;
        private const decimal NotaAprobatoria = 13m;

        public FormRegistroNotasAsistencia(UsuarioSesion usuario) : this(usuario, false) { }

        public FormRegistroNotasAsistencia(UsuarioSesion usuario, bool abrirAsistencia)
        {
            if (usuario == null || usuario.UsuarioId == Guid.Empty ||
                (usuario.Rol != "Administrador" && usuario.Rol != "Docente"))
                throw new InvalidOperationException(
                    "Solo un administrador o docente autenticado puede registrar notas y asistencia.");

            _usuario = usuario;
            Text = "Registro de notas y asistencia";
            StartPosition = FormStartPosition.CenterParent;
            MinimumSize = new Size(960, 600);
            Size = new Size(1200, 740);
            BackColor = EstilosUI.Fondo;
            Font = EstilosUI.FuenteCuerpo;
            KeyPreview = true;

            TabControl pestanas = new TabControl
            {
                Dock = DockStyle.Fill,
                Font = EstilosUI.FuentePanel,
                Padding = new Point(12, 6)
            };
            TabPage pgNotas = new TabPage("Calificaciones") { BackColor = EstilosUI.Fondo };
            TabPage pgAsistencia = new TabPage("Asistencia") { BackColor = EstilosUI.Fondo };
            pgNotas.Controls.Add(ConstruirPanelNotas());
            pgAsistencia.Controls.Add(ConstruirPanelAsistencia());
            pestanas.TabPages.Add(pgNotas);
            pestanas.TabPages.Add(pgAsistencia);
            pestanas.SelectedIndex = abrirAsistencia ? 1 : 0;

            // Eventos registrados una sola vez (nunca dentro de recargas).
            _cboSeccionNotas.SelectedIndexChanged += CboSeccionNotas_Selected;
            _cboSeccionAsistencia.SelectedIndexChanged += CboSeccionAsistencia_Selected;
            _cboSesiones.SelectedIndexChanged += CboSesiones_Selected;
            pestanas.SelectedIndexChanged += Pestannas_Selected;
            _dgvNotas.CellBeginEdit += DgvNotas_CellBeginEdit;
            _dgvNotas.CellValidating += DgvNotas_CellValidating;
            _dgvNotas.CellEndEdit += DgvNotas_CellEndEdit;
            _dgvNotas.CellValueChanged += DgvNotas_CellValueChanged;
            _dgvNotas.CellFormatting += DgvNotas_CellFormatting;
            _dgvAsistencia.CellValueChanged += DgvAsistencia_CellValueChanged;
            KeyDown += FormRegistro_KeyDown;
            FormClosing += FormRegistro_FormClosing;

            // Orden de acoplamiento: Fill primero, encabezado Top al final.
            Controls.Add(pestanas);
            Controls.Add(EstilosUI.Encabezado(
                "Registro de notas y asistencia",
                usuario.Nombres + " " + usuario.Apellidos + " · rol " + usuario.Rol +
                " · la escala institucional es 0 a 20 (aprobatorio " + NotaAprobatoria.ToString("0") + ")."));

            Shown += delegate { EstilosUI.EjecutarAccion(this, CargarSecciones); };
        }

        // ═══════════════════════════════════════════════════════════════════
        //  Construcción de UI
        // ═══════════════════════════════════════════════════════════════════
        private Control ConstruirPanelNotas()
        {
            TableLayoutPanel raiz = new TableLayoutPanel { Dock = DockStyle.Fill, ColumnCount = 1, RowCount = 4 };
            raiz.RowStyles.Add(new RowStyle(SizeType.Absolute, 96));    // encabezado de pestaña + combo
            raiz.RowStyles.Add(new RowStyle(SizeType.Absolute, 96));    // botonera
            raiz.RowStyles.Add(new RowStyle(SizeType.Percent, 100));    // grilla
            raiz.RowStyles.Add(new RowStyle(SizeType.Absolute, 32));    // resumen

            Panel superior = new Panel { Dock = DockStyle.Fill, BackColor = EstilosUI.Fondo, Padding = new Padding(16, 10, 16, 4) };
            Label titulo = new Label { Text = "Calificaciones por sección", Font = EstilosUI.FuenteTitulo, ForeColor = EstilosUI.Titulo, Dock = DockStyle.Top, Height = 34 };
            FlowLayoutPanel filaCombo = new FlowLayoutPanel { Dock = DockStyle.Fill, WrapContents = true, Padding = new Padding(0, 8, 0, 0) };
            Label lblSeccion = new Label { Text = "Sección:", AutoSize = true, Margin = new Padding(0, 9, 6, 0), ForeColor = EstilosUI.Titulo };
            _cboSeccionNotas = EstilosUI.Combo(470);
            _cboSeccionNotas.Margin = new Padding(0, 5, 12, 0);
            _cboSeccionNotas.DropDownWidth = 720;
            _lblEstadoPlan = new Label
            {
                AutoSize = false,
                Size = new Size(210, 28),
                Margin = new Padding(0, 6, 0, 0),
                TextAlign = ContentAlignment.MiddleCenter,
                BackColor = EstilosUI.Gris,
                ForeColor = Color.White,
                Font = EstilosUI.FuenteBoton,
                Text = "SIN PLAN"
            };
            filaCombo.Controls.Add(lblSeccion);
            filaCombo.Controls.Add(_cboSeccionNotas);
            filaCombo.Controls.Add(_lblEstadoPlan);
            superior.Controls.Add(filaCombo);
            superior.Controls.Add(titulo);
            raiz.Controls.Add(superior, 0, 0);

            FlowLayoutPanel botonera = new FlowLayoutPanel { Dock = DockStyle.Fill, FlowDirection = FlowDirection.LeftToRight, WrapContents = true, Padding = new Padding(16, 10, 0, 0) };
            _btnConfigurarPlan = EstilosUI.Boton("Configurar plan de evaluación", EstilosUI.Azul, BtnConfigurarPlan_Click);
            _btnActivarPlan = EstilosUI.Boton("Activar plan existente", EstilosUI.Azul, BtnActivarPlan_Click);
            _btnGuardarNotas = EstilosUI.Boton("Guardar notas (Ctrl+S)", EstilosUI.Verde, BtnGuardarNotas_Click);
            _btnActualizarNotas = EstilosUI.Boton("Actualizar", EstilosUI.Gris, delegate { RecargarTodo(); });
            botonera.Controls.Add(_btnConfigurarPlan);
            botonera.Controls.Add(_btnActivarPlan);
            botonera.Controls.Add(_btnGuardarNotas);
            botonera.Controls.Add(_btnActualizarNotas);
            raiz.Controls.Add(botonera, 0, 1);

            Panel cuerpo = new Panel { Dock = DockStyle.Fill, BackColor = EstilosUI.Panel, Padding = new Padding(16, 0, 16, 6) };
            _dgvNotas = EstilosUI.Grilla(false);
            _dgvNotas.ReadOnly = false;                       // solo la columna Valor será editable
            _dgvNotas.Dock = DockStyle.Fill;
            _lblResumenNotas = EstilosUI.EtiquetaInfo();
            _lblResumenNotas.Font = EstilosUI.FuentePanel;
            _lblResumenNotas.ForeColor = EstilosUI.Titulo;
            // Fill primero, Bottom después.
            cuerpo.Controls.Add(_dgvNotas);
            cuerpo.Controls.Add(_lblResumenNotas);
            raiz.Controls.Add(cuerpo, 0, 2);
            return raiz;
        }

        private Control ConstruirPanelAsistencia()
        {
            TableLayoutPanel raiz = new TableLayoutPanel { Dock = DockStyle.Fill, ColumnCount = 1, RowCount = 4 };
            raiz.RowStyles.Add(new RowStyle(SizeType.Absolute, 96));
            raiz.RowStyles.Add(new RowStyle(SizeType.Absolute, 96));
            raiz.RowStyles.Add(new RowStyle(SizeType.Percent, 100));
            raiz.RowStyles.Add(new RowStyle(SizeType.Absolute, 32));

            Panel superior = new Panel { Dock = DockStyle.Fill, BackColor = EstilosUI.Fondo, Padding = new Padding(16, 10, 16, 4) };
            Label titulo = new Label { Text = "Pase de lista por sesión", Font = EstilosUI.FuenteTitulo, ForeColor = EstilosUI.Titulo, Dock = DockStyle.Top, Height = 34 };
            FlowLayoutPanel filaCombos = new FlowLayoutPanel { Dock = DockStyle.Fill, WrapContents = true, Padding = new Padding(0, 8, 0, 0) };
            Label lblSeccion = new Label { Text = "Sección:", AutoSize = true, Margin = new Padding(0, 9, 6, 0), ForeColor = EstilosUI.Titulo };
            _cboSeccionAsistencia = EstilosUI.Combo(360);
            _cboSeccionAsistencia.Margin = new Padding(0, 5, 14, 0);
            _cboSeccionAsistencia.DropDownWidth = 720;
            Label lblSesion = new Label { Text = "Sesión:", AutoSize = true, Margin = new Padding(0, 9, 6, 0), ForeColor = EstilosUI.Titulo };
            _cboSesiones = EstilosUI.Combo(300);
            _cboSesiones.Margin = new Padding(0, 5, 0, 0);
            _cboSesiones.DropDownWidth = 560;
            filaCombos.Controls.Add(lblSeccion);
            filaCombos.Controls.Add(_cboSeccionAsistencia);
            filaCombos.Controls.Add(lblSesion);
            filaCombos.Controls.Add(_cboSesiones);
            superior.Controls.Add(filaCombos);
            superior.Controls.Add(titulo);
            raiz.Controls.Add(superior, 0, 0);

            FlowLayoutPanel botonera = new FlowLayoutPanel { Dock = DockStyle.Fill, FlowDirection = FlowDirection.LeftToRight, WrapContents = true, Padding = new Padding(16, 10, 0, 0) };
            _btnNuevaSesion = EstilosUI.Boton("Nueva sesión", EstilosUI.Azul, BtnNuevaSesion_Click);
            _btnMarcarPresentes = EstilosUI.Boton("Marcar todos presentes", EstilosUI.Gris, BtnMarcarPresentes_Click);
            _btnGuardarPase = EstilosUI.Boton("Guardar pase (Ctrl+S)", EstilosUI.Verde, BtnGuardarPase_Click);
            _btnCerrarPase = EstilosUI.Boton("Cerrar pase", EstilosUI.Rojo, BtnCerrarPase_Click);
            _btnActualizarAsistencia = EstilosUI.Boton("Actualizar", EstilosUI.Gris, delegate { RecargarTodo(); });
            botonera.Controls.Add(_btnNuevaSesion);
            botonera.Controls.Add(_btnMarcarPresentes);
            botonera.Controls.Add(_btnGuardarPase);
            botonera.Controls.Add(_btnCerrarPase);
            botonera.Controls.Add(_btnActualizarAsistencia);
            raiz.Controls.Add(botonera, 0, 1);

            Panel cuerpo = new Panel { Dock = DockStyle.Fill, BackColor = EstilosUI.Panel, Padding = new Padding(16, 0, 16, 6) };
            _dgvAsistencia = EstilosUI.Grilla(false);
            _dgvAsistencia.ReadOnly = false;
            _dgvAsistencia.AutoGenerateColumns = false;
            _dgvAsistencia.Dock = DockStyle.Fill;
            ConstruirColumnasAsistencia();
            _lblResumenAsistencia = EstilosUI.EtiquetaInfo();
            _lblResumenAsistencia.Font = EstilosUI.FuentePanel;
            _lblResumenAsistencia.ForeColor = EstilosUI.Titulo;
            cuerpo.Controls.Add(_dgvAsistencia);
            cuerpo.Controls.Add(_lblResumenAsistencia);
            raiz.Controls.Add(cuerpo, 0, 2);
            return raiz;
        }

        private void ConstruirColumnasAsistencia()
        {
            // Columnas definidas una sola vez: estado con combo limitado a los valores reales del negocio.
            DataGridViewTextBoxColumn colCodigo = new DataGridViewTextBoxColumn
            {
                Name = "CodigoEstudiante",
                DataPropertyName = "CodigoEstudiante",
                HeaderText = "Código",
                ReadOnly = true,
                MinimumWidth = 100,
                Width = 110,
                AutoSizeMode = DataGridViewAutoSizeColumnMode.None
            };
            DataGridViewTextBoxColumn colEstudiante = new DataGridViewTextBoxColumn
            {
                Name = "Estudiante",
                DataPropertyName = "Estudiante",
                HeaderText = "Estudiante",
                ReadOnly = true,
                MinimumWidth = 220
            };
            DataGridViewComboBoxColumn colEstado = new DataGridViewComboBoxColumn
            {
                Name = "Estado",
                DataPropertyName = "Estado",
                HeaderText = "Asistencia",
                MinimumWidth = 130,
                Width = 140,
                FlatStyle = FlatStyle.Flat
            };
            colEstado.DataSource = new string[] { string.Empty, "Presente", "Tardanza", "Falta" };
            DataGridViewTextBoxColumn colMatricula = new DataGridViewTextBoxColumn
            {
                Name = "MatriculaId",
                DataPropertyName = "MatriculaId",
                Visible = false,
                ReadOnly = true
            };
            _dgvAsistencia.Columns.AddRange(new DataGridViewColumn[] { colCodigo, colEstudiante, colEstado, colMatricula });
        }

        // ═══════════════════════════════════════════════════════════════════
        //  Carga y preservación de contexto
        // ═══════════════════════════════════════════════════════════════════
        private void CargarSecciones()
        {
            _cargando = true;
            try
            {
                DataTable secciones = _svc.ObtenerSecciones(_usuario.UsuarioId);
                bool hay = secciones != null && secciones.Rows.Count > 0;

                EnlazarCombo(_cboSeccionNotas, hay ? secciones.Copy() : TablaVaciaSecciones());
                EnlazarCombo(_cboSeccionAsistencia, hay ? secciones.Copy() : TablaVaciaSecciones());

                _btnConfigurarPlan.Enabled = hay;
                _btnNuevaSesion.Enabled = hay;

                if (!hay)
                {
                    _estadoRegistro = null;
                    PintarEstadoPlan();
                    _dgvNotas.DataSource = null;
                    _dgvAsistencia.DataSource = null;
                    _cboSesiones.DataSource = null;
                    _lblResumenNotas.Text = "No hay secciones activas con matrículas vigentes asignadas a tu usuario.";
                    _lblResumenAsistencia.Text = "No hay secciones activas con matrículas vigentes asignadas a tu usuario.";
                    _notasSucias = false;
                    _asistenciaSucia = false;
                    RefrescarBotones();
                    return;
                }

                SeleccionarItemPorCampo(_cboSeccionNotas, "Id", _seccionNotasId);
                SeleccionarItemPorCampo(_cboSeccionAsistencia, "Id", _seccionAsistenciaId);
            }
            finally { _cargando = false; }

            CargarLibroNotas();
            CargarSesiones();
        }

        private static DataTable TablaVaciaSecciones()
        {
            DataTable t = new DataTable();
            t.Columns.Add("Id", typeof(Guid));
            t.Columns.Add("Descripcion", typeof(string));
            return t;
        }

        private static void EnlazarCombo(ComboBox combo, DataTable fuente)
        {
            combo.DataSource = null;
            combo.DisplayMember = "Descripcion";
            combo.ValueMember = "Id";
            combo.DataSource = fuente;
        }

        private static void SeleccionarItemPorCampo(ComboBox combo, string campo, string valor)
        {
            if (combo == null || combo.Items.Count == 0) return;
            if (string.IsNullOrEmpty(valor)) { combo.SelectedIndex = 0; return; }
            for (int i = 0; i < combo.Items.Count; i++)
            {
                DataRowView fila = combo.Items[i] as DataRowView;
                if (fila == null || !fila.Row.Table.Columns.Contains(campo)) continue;
                if (string.Equals(Convert.ToString(fila[campo]), valor, StringComparison.OrdinalIgnoreCase))
                {
                    combo.SelectedIndex = i;
                    return;
                }
            }
            combo.SelectedIndex = 0;
        }

        private void CargarLibroNotas()
        {
            Guid seccionId;
            if (!GuidDeCombo(_cboSeccionNotas, out seccionId))
            {
                _estadoRegistro = null;
                _dgvNotas.DataSource = null;
                PintarEstadoPlan();
                _lblResumenNotas.Text = "Selecciona una sección para ver su libro de calificaciones.";
                RefrescarBotones();
                return;
            }
            _seccionNotasId = seccionId.ToString();
            _estadoRegistro = _svc.ObtenerEstadoRegistro(seccionId, _usuario.UsuarioId);
            DataTable libro = _svc.ObtenerLibroNotas(seccionId, _usuario.UsuarioId);
            _dgvNotas.DataSource = libro;
            PrepararColumnasNotas();
            _notasSucias = false;
            PintarEstadoPlan();
            ActualizarResumenNotas();
            RefrescarBotones();
        }

        private void PrepararColumnasNotas()
        {
            foreach (DataGridViewColumn columna in _dgvNotas.Columns) columna.ReadOnly = true;
            OcultarColumnasNotas();
            RenombrarYDimensionarNotas();
            BloquearNotasPublicadas();
        }

        private void OcultarColumnasNotas()
        {
            string[] ocultas = new string[] { "MatriculaId", "EvaluacionId", "OrdenIndicador", "OrdenEvaluacion" };
            foreach (string nombre in ocultas)
                if (_dgvNotas.Columns.Contains(nombre)) _dgvNotas.Columns[nombre].Visible = false;
        }

        private void RenombrarYDimensionarNotas()
        {
            if (_dgvNotas.Columns.Contains("CodigoEstudiante"))
            {
                _dgvNotas.Columns["CodigoEstudiante"].HeaderText = "Código";
                _dgvNotas.Columns["CodigoEstudiante"].MinimumWidth = 90;
                _dgvNotas.Columns["CodigoEstudiante"].AutoSizeMode = DataGridViewAutoSizeColumnMode.None;
                _dgvNotas.Columns["CodigoEstudiante"].Width = 100;
            }
            if (_dgvNotas.Columns.Contains("Estudiante"))
            {
                _dgvNotas.Columns["Estudiante"].HeaderText = "Estudiante";
                _dgvNotas.Columns["Estudiante"].MinimumWidth = 220;
            }
            if (_dgvNotas.Columns.Contains("Indicador"))
            {
                _dgvNotas.Columns["Indicador"].HeaderText = "Indicador de logro";
                _dgvNotas.Columns["Indicador"].MinimumWidth = 200;
            }
            if (_dgvNotas.Columns.Contains("Evaluacion"))
            {
                _dgvNotas.Columns["Evaluacion"].HeaderText = "Evaluación";
                _dgvNotas.Columns["Evaluacion"].MinimumWidth = 160;
            }
            if (_dgvNotas.Columns.Contains("Valor"))
            {
                DataGridViewColumn col = _dgvNotas.Columns["Valor"];
                col.HeaderText = "Nota (0–20)";
                col.ReadOnly = false;
                col.MinimumWidth = 110;
                col.Width = 120;
                col.AutoSizeMode = DataGridViewAutoSizeColumnMode.None;
                col.DefaultCellStyle.Alignment = DataGridViewContentAlignment.MiddleCenter;
                col.DefaultCellStyle.Font = EstilosUI.FuentePanel;
            }
            if (_dgvNotas.Columns.Contains("EstaPublicada"))
            {
                _dgvNotas.Columns["EstaPublicada"].HeaderText = "Publicada";
                _dgvNotas.Columns["EstaPublicada"].MinimumWidth = 80;
                _dgvNotas.Columns["EstaPublicada"].Width = 90;
                _dgvNotas.Columns["EstaPublicada"].AutoSizeMode = DataGridViewAutoSizeColumnMode.None;
            }
        }

        private void BloquearNotasPublicadas()
        {
            if (!_dgvNotas.Columns.Contains("Valor") || !_dgvNotas.Columns.Contains("EstaPublicada")) return;
            foreach (DataGridViewRow fila in _dgvNotas.Rows)
            {
                object publicada = fila.Cells["EstaPublicada"].Value;
                bool esPublicada = publicada != null && publicada != DBNull.Value && Convert.ToBoolean(publicada);
                fila.Cells["Valor"].ReadOnly = esPublicada;
            }
        }

        private void PintarEstadoPlan()
        {
            string estado = _estadoRegistro ?? "Sin plan";
            string etiqueta;
            Color color;
            if (string.Equals(estado, "EnRegistro", StringComparison.Ordinal)) { etiqueta = "EN REGISTRO"; color = EstilosUI.Verde; }
            else if (string.Equals(estado, "Borrador", StringComparison.Ordinal) || string.Equals(estado, "Configurado", StringComparison.Ordinal)) { etiqueta = "BORRADOR"; color = EstilosUI.AmarilloAviso; }
            else if (string.Equals(estado, "Cerrado", StringComparison.Ordinal)) { etiqueta = "CERRADO"; color = EstilosUI.Gris; }
            else { etiqueta = "SIN PLAN"; color = EstilosUI.Rojo; }
            _lblEstadoPlan.Text = etiqueta;
            _lblEstadoPlan.BackColor = color;
        }

        private void CargarSesiones()
        {
            Guid seccionId;
            if (!GuidDeCombo(_cboSeccionAsistencia, out seccionId))
            {
                _cboSesiones.DataSource = null;
                _dgvAsistencia.DataSource = null;
                _lblResumenAsistencia.Text = "Selecciona una sección para ver sus sesiones de asistencia.";
                RefrescarBotones();
                return;
            }
            _seccionAsistenciaId = seccionId.ToString();

            _cargando = true;
            try
            {
                DataTable sesiones = _svc.ObtenerSesiones(seccionId, _usuario.UsuarioId);
                bool hay = sesiones != null && sesiones.Rows.Count > 0;
                DataTable fuente = hay ? sesiones : TablaVaciaSesiones();
                _cboSesiones.DataSource = null;
                _cboSesiones.DisplayMember = "Descripcion";
                _cboSesiones.ValueMember = "Id";
                _cboSesiones.DataSource = fuente;
                SeleccionarItemPorCampo(_cboSesiones, "Id", _sesionId);
            }
            finally { _cargando = false; }

            _btnNuevaSesion.Enabled = true;
            CargarListaAsistencia();
        }

        private static DataTable TablaVaciaSesiones()
        {
            DataTable t = new DataTable();
            t.Columns.Add("Id", typeof(Guid));
            t.Columns.Add("Descripcion", typeof(string));
            return t;
        }

        private void CargarListaAsistencia()
        {
            DataRowView sel = _cboSesiones.SelectedItem as DataRowView;
            Guid sesionId = Guid.Empty;
            string estadoSesion = null;
            bool anulada = false;
            if (sel != null && sel.Row.Table.Columns.Contains("Id"))
            {
                Guid.TryParse(Convert.ToString(sel["Id"]), out sesionId);
                if (sel.Row.Table.Columns.Contains("EstadoRegistro")) estadoSesion = Convert.ToString(sel["EstadoRegistro"]);
                if (sel.Row.Table.Columns.Contains("Anulada")) anulada = Convert.ToString(sel["Anulada"]) == bool.TrueString || Convert.ToInt32(sel["Anulada"]) != 0;
            }
            _sesionId = sesionId == Guid.Empty ? string.Empty : sesionId.ToString();

            if (sesionId == Guid.Empty)
            {
                _dgvAsistencia.DataSource = null;
                _asistenciaSucia = false;
                _lblResumenAsistencia.Text = "No hay sesiones registradas para esta sección. Usa «Nueva sesión» para crear la primera.";
                RefrescarBotones();
                return;
            }

            DataTable lista = _svc.ObtenerListaAsistencia(sesionId, _usuario.UsuarioId);
            _dgvAsistencia.DataSource = lista;
            _asistenciaSucia = false;
            bool abierta = string.Equals(estadoSesion, "EnRegistro", StringComparison.Ordinal) && !anulada;
            foreach (DataGridViewColumn columna in _dgvAsistencia.Columns) columna.ReadOnly = true;
            if (_dgvAsistencia.Columns.Contains("Estado")) _dgvAsistencia.Columns["Estado"].ReadOnly = !abierta;
            ActualizarResumenAsistencia();
            RefrescarBotones();
        }

        private void ActualizarResumenAsistencia()
        {
            DataTable tabla = _dgvAsistencia.DataSource as DataTable;
            if (tabla == null || tabla.Rows.Count == 0)
            {
                _lblResumenAsistencia.Text = "Sin alumnos matriculados para esta sesión.";
                return;
            }
            int presentes = 0, tardanzas = 0, faltas = 0, sinRegistro = 0;
            foreach (DataRow fila in tabla.Rows)
            {
                string est = fila.IsNull("Estado") ? string.Empty : Convert.ToString(fila["Estado"]);
                if (est == "Presente") presentes++;
                else if (est == "Tardanza") tardanzas++;
                else if (est == "Falta") faltas++;
                else sinRegistro++;
            }
            _lblResumenAsistencia.Text = "Alumnos: " + tabla.Rows.Count + " · Presentes: " + presentes +
                " · Tardanzas: " + tardanzas + " · Faltas: " + faltas + " · Sin registrar: " + sinRegistro;
        }

        private void ActualizarResumenNotas()
        {
            DataTable tabla = _dgvNotas.DataSource as DataTable;
            if (tabla == null || tabla.Rows.Count == 0)
            {
                _lblResumenNotas.Text = "Sin celdas de calificación. Configura el plan de evaluación de la sección.";
                return;
            }
            HashSet<Guid> alumnos = new HashSet<Guid>();
            int registradas = 0, desaprobadas = 0;
            decimal suma = 0m;
            foreach (DataRow fila in tabla.Rows)
            {
                Guid matricula;
                if (Guid.TryParse(Convert.ToString(fila["MatriculaId"]), out matricula)) alumnos.Add(matricula);
                if (!fila.IsNull("Valor"))
                {
                    decimal v;
                    if (decimal.TryParse(Convert.ToString(fila["Valor"]), NumberStyles.Number, CultureInfo.InvariantCulture, out v))
                    {
                        registradas++;
                        suma += v;
                        if (v < NotaAprobatoria) desaprobadas++;
                    }
                }
            }
            int total = tabla.Rows.Count;
            decimal promedio = registradas > 0 ? Math.Round(suma / registradas, 2) : 0m;
            _lblResumenNotas.Text = "Alumnos: " + alumnos.Count + " · Celdas: " + total +
                " · Registradas: " + registradas + " · Pendientes: " + (total - registradas) +
                " · Desaprobadas(<" + NotaAprobatoria.ToString("0") + "): " + desaprobadas +
                (registradas > 0 ? " · Promedio de registradas: " + promedio.ToString("0.00", CultureInfo.InvariantCulture) : string.Empty);
        }

        private void RefrescarBotones()
        {
            Guid seccionId;
            bool seccionNotasValida = GuidDeCombo(_cboSeccionNotas, out seccionId);
            bool abierto = string.Equals(_estadoRegistro, "EnRegistro", StringComparison.Ordinal);
            bool borrador = string.Equals(_estadoRegistro, "Borrador", StringComparison.Ordinal) ||
                            string.Equals(_estadoRegistro, "Configurado", StringComparison.Ordinal);
            _btnConfigurarPlan.Enabled = seccionNotasValida && _estadoRegistro == null;
            _btnActivarPlan.Enabled = seccionNotasValida && borrador;
            _btnGuardarNotas.Enabled = seccionNotasValida && abierto && _dgvNotas.Rows.Count > 0;

            bool sesionAbierta = false;
            DataRowView sel = _cboSesiones == null ? null : _cboSesiones.SelectedItem as DataRowView;
            if (sel != null && sel.Row.Table.Columns.Contains("EstadoRegistro"))
            {
                bool anulada = sel.Row.Table.Columns.Contains("Anulada") &&
                    (Convert.ToString(sel["Anulada"]) == bool.TrueString || Convert.ToInt32(sel["Anulada"]) != 0);
                sesionAbierta = string.Equals(Convert.ToString(sel["EstadoRegistro"]), "EnRegistro", StringComparison.Ordinal) && !anulada;
            }
            bool hayFilas = _dgvAsistencia != null && _dgvAsistencia.Rows.Count > 0;
            bool sesionValida = !string.IsNullOrEmpty(_sesionId);
            _btnGuardarPase.Enabled = sesionValida && sesionAbierta && hayFilas;
            _btnCerrarPase.Enabled = sesionValida && sesionAbierta && hayFilas;
            _btnMarcarPresentes.Enabled = sesionValida && sesionAbierta && hayFilas;
            _btnNuevaSesion.Enabled = GuidDeCombo(_cboSeccionAsistencia, out seccionId);
        }

        private static bool GuidDeCombo(ComboBox combo, out Guid id)
        {
            id = Guid.Empty;
            return combo != null && combo.SelectedValue != null &&
                Guid.TryParse(Convert.ToString(combo.SelectedValue), out id) && id != Guid.Empty;
        }

        // ═══════════════════════════════════════════════════════════════════
        //  Eventos de selección y cambios sin guardar
        // ═══════════════════════════════════════════════════════════════════
        private void CboSeccionNotas_Selected(object sender, EventArgs e)
        {
            if (_cargando) return;
            if (!ConfirmarPerdidaCambios(true)) return;
            EstilosUI.EjecutarAccion(this, CargarLibroNotas);
        }

        private void CboSeccionAsistencia_Selected(object sender, EventArgs e)
        {
            if (_cargando) return;
            if (!ConfirmarPerdidaCambios(false)) return;
            _sesionId = string.Empty;   // al cambiar de sección se vuelve a la primera sesión disponible
            EstilosUI.EjecutarAccion(this, CargarSesiones);
        }

        private void CboSesiones_Selected(object sender, EventArgs e)
        {
            if (_cargando) return;
            if (!ConfirmarPerdidaCambios(false)) return;
            EstilosUI.EjecutarAccion(this, CargarListaAsistencia);
        }

        private void Pestannas_Selected(object sender, EventArgs e)
        {
            if (_cambiandoPestanna) return;
            // Al salir de una pestaña con cambios sin guardar se pide confirmación;
            // si el usuario cancela, se regresa a la pestaña con cambios.
            if (_notasSucias || _asistenciaSucia)
            {
                DialogResult r = MessageBox.Show(this,
                    "Hay cambios sin guardar en la pestaña actual. ¿Deseas descartarlos y cambiar de pestaña?",
                    "Cambios sin guardar", MessageBoxButtons.YesNo, MessageBoxIcon.Question);
                if (r == DialogResult.No)
                {
                    _cambiandoPestanna = true;
                    TabControl pestanas = (TabControl)sender;
                    pestanas.SelectedIndex = _notasSucias ? 0 : 1;
                    _cambiandoPestanna = false;
                    return;
                }
                _notasSucias = false;
                _asistenciaSucia = false;
            }
        }

        private void FormRegistro_KeyDown(object sender, KeyEventArgs e)
        {
            if (e.KeyCode == Keys.F5)
            {
                e.SuppressKeyPress = true;
                RecargarTodo();
            }
            else if (e.Control && e.KeyCode == Keys.S)
            {
                e.SuppressKeyPress = true;
                GuardarPestannaActiva();
            }
        }

        private void FormRegistro_FormClosing(object sender, FormClosingEventArgs e)
        {
            if ((_notasSucias || _asistenciaSucia) &&
                MessageBox.Show(this, "Hay cambios sin guardar. ¿Deseas cerrar de todas formas y perderlos?",
                    "Cambios sin guardar", MessageBoxButtons.YesNo, MessageBoxIcon.Question) == DialogResult.No)
                e.Cancel = true;
        }

        private bool ConfirmarPerdidaCambios(bool contextoNotas)
        {
            bool sucio = contextoNotas ? _notasSucias : _asistenciaSucia;
            if (!sucio) return true;
            DialogResult r = MessageBox.Show(this,
                "Hay cambios sin guardar en esta vista. ¿Deseas descartarlos y continuar?",
                "Cambios sin guardar", MessageBoxButtons.YesNo, MessageBoxIcon.Question);
            if (r == DialogResult.Yes)
            {
                _notasSucias = false;
                _asistenciaSucia = false;
                return true;
            }
            // Restaurar el combo a la selección previa conservada.
            if (contextoNotas) SeleccionarItemPorCampo(_cboSeccionNotas, "Id", _seccionNotasId);
            else if (!string.IsNullOrEmpty(_sesionId)) SeleccionarItemPorCampo(_cboSesiones, "Id", _sesionId);
            else SeleccionarItemPorCampo(_cboSeccionAsistencia, "Id", _seccionAsistenciaId);
            return false;
        }

        private void RecargarTodo()
        {
            if ((_notasSucias || _asistenciaSucia) &&
                MessageBox.Show(this, "Hay cambios sin guardar. ¿Actualizar de todas formas y perderlos?",
                    "Cambios sin guardar", MessageBoxButtons.YesNo, MessageBoxIcon.Question) == DialogResult.No)
                return;
            _notasSucias = false;
            _asistenciaSucia = false;
            EstilosUI.EjecutarAccion(this, CargarSecciones);
        }

        private void GuardarPestannaActiva()
        {
            TabControl pestanas = Controls.OfType<TabControl>().FirstOrDefault();
            if (pestanas == null) return;
            if (pestanas.SelectedIndex == 0) BtnGuardarNotas_Click(_btnGuardarNotas, EventArgs.Empty);
            else BtnGuardarPase_Click(_btnGuardarPase, EventArgs.Empty);
        }

        // ═══════════════════════════════════════════════════════════════════
        //  Acciones: calificaciones
        // ═══════════════════════════════════════════════════════════════════
        private void BtnConfigurarPlan_Click(object sender, EventArgs e)
        {
            EstilosUI.EjecutarAccion(this, delegate
            {
                Guid seccionId;
                if (!GuidDeCombo(_cboSeccionNotas, out seccionId))
                    throw new InvalidOperationException("Selecciona una sección antes de configurar su plan.");
                if (_svc.ObtenerEstadoRegistro(seccionId, _usuario.UsuarioId) != null)
                    throw new InvalidOperationException("Esta sección ya tiene un plan de evaluación configurado.");

                using (FormPlanEvaluacion dlg = new FormPlanEvaluacion())
                {
                    if (dlg.ShowDialog(this) != DialogResult.OK) return;
                    _svc.CrearPlan(seccionId, _usuario.UsuarioId, dlg.Componentes);
                }
                CargarLibroNotas();
                MessageBox.Show(this, "Plan de evaluación creado y activado correctamente.",
                    "Plan registrado", MessageBoxButtons.OK, MessageBoxIcon.Information);
            });
        }

        private void BtnActivarPlan_Click(object sender, EventArgs e)
        {
            EstilosUI.EjecutarAccion(this, delegate
            {
                Guid seccionId;
                if (!GuidDeCombo(_cboSeccionNotas, out seccionId))
                    throw new InvalidOperationException("Selecciona una sección antes de activar su plan.");
                if (MessageBox.Show(this,
                    "Se validarán las ponderaciones y se abrirá el registro ordinario de notas. ¿Continuar?",
                    "Activar plan", MessageBoxButtons.YesNo, MessageBoxIcon.Question) != DialogResult.Yes) return;
                _svc.ActivarPlanExistente(seccionId, _usuario.UsuarioId);
                CargarLibroNotas();
                MessageBox.Show(this, "Plan activado. Ya puedes registrar calificaciones.",
                    "Plan activado", MessageBoxButtons.OK, MessageBoxIcon.Information);
            });
        }

        private void BtnGuardarNotas_Click(object sender, EventArgs e)
        {
            EstilosUI.EjecutarAccion(this, delegate
            {
                _dgvNotas.EndEdit();
                DataTable libro = _dgvNotas.DataSource as DataTable;
                if (libro == null) throw new InvalidOperationException("No hay un libro de notas cargado.");
                Guid seccionId;
                if (!GuidDeCombo(_cboSeccionNotas, out seccionId))
                    throw new InvalidOperationException("Selecciona una sección antes de guardar.");

                List<NotaParaRegistro> notas = new List<NotaParaRegistro>();
                foreach (DataRow fila in libro.Rows)
                {
                    if (fila.IsNull("Valor")) continue;
                    decimal valor;
                    if (!decimal.TryParse(Convert.ToString(fila["Valor"]), NumberStyles.Number, CultureInfo.InvariantCulture, out valor) &&
                        !decimal.TryParse(Convert.ToString(fila["Valor"]).Replace(',', '.'), NumberStyles.Number, CultureInfo.InvariantCulture, out valor))
                        throw new ArgumentException("Hay una nota con formato no válido. Revisa la columna «Nota (0–20)».");
                    notas.Add(new NotaParaRegistro
                    {
                        MatriculaId = (Guid)fila["MatriculaId"],
                        EvaluacionId = (Guid)fila["EvaluacionId"],
                        Valor = valor
                    });
                }
                if (notas.Count == 0)
                    throw new InvalidOperationException("No hay notas ingresadas para guardar. Ingresa al menos una calificación.");

                _svc.GuardarNotas(seccionId, _usuario.UsuarioId, notas);
                _notasSucias = false;
                CargarLibroNotas();
                MessageBox.Show(this, "Calificaciones guardadas correctamente. El historial de cambios quedó registrado.",
                    "Notas guardadas", MessageBoxButtons.OK, MessageBoxIcon.Information);
            });
        }

        // ═══════════════════════════════════════════════════════════════════
        //  Grilla de notas: edición y validación en origen
        // ═══════════════════════════════════════════════════════════════════
        private void DgvNotas_CellBeginEdit(object sender, DataGridViewCellCancelEventArgs e)
        {
            if (e.RowIndex < 0) return;
            if (!_dgvNotas.Columns.Contains("EstaPublicada") || !_dgvNotas.Columns.Contains("Valor")) return;
            if (e.ColumnIndex != _dgvNotas.Columns["Valor"].Index) { e.Cancel = true; return; }
            object publicada = _dgvNotas.Rows[e.RowIndex].Cells["EstaPublicada"].Value;
            if (publicada != null && publicada != DBNull.Value && Convert.ToBoolean(publicada))
            {
                e.Cancel = true;
                _lblResumenNotas.Text = "La nota publicada requiere el proceso institucional de rectificación.";
            }
        }

        private void DgvNotas_CellValidating(object sender, DataGridViewCellValidatingEventArgs e)
        {
            if (e.RowIndex < 0 || !_dgvNotas.Columns.Contains("Valor")) return;
            if (e.ColumnIndex != _dgvNotas.Columns["Valor"].Index) return;
            string texto = Convert.ToString(e.FormattedValue);
            if (string.IsNullOrWhiteSpace(texto))
            {
                _dgvNotas.Rows[e.RowIndex].ErrorText = null;   // vacío = pendiente de calificar (válido)
                return;
            }
            decimal valor;
            string normalizado = texto.Trim().Replace(',', '.');
            if (!decimal.TryParse(normalizado, NumberStyles.Number, CultureInfo.InvariantCulture, out valor) ||
                valor < NotaMinima || valor > NotaMaxima ||
                decimal.Round(valor, 2) != valor)
            {
                e.Cancel = true;
                _dgvNotas.Rows[e.RowIndex].ErrorText = "Ingresa una nota entre 0 y 20 con hasta dos decimales (usa punto o coma).";
            }
            else
            {
                _dgvNotas.Rows[e.RowIndex].ErrorText = null;
            }
        }

        private void DgvNotas_CellEndEdit(object sender, DataGridViewCellEventArgs e)
        {
            if (e.RowIndex < 0) return;
            _dgvNotas.Rows[e.RowIndex].ErrorText = null;
        }

        private void DgvNotas_CellValueChanged(object sender, DataGridViewCellEventArgs e)
        {
            if (e.RowIndex < 0 || !_dgvNotas.Columns.Contains("Valor")) return;
            if (e.ColumnIndex != _dgvNotas.Columns["Valor"].Index) return;
            _notasSucias = true;
            ActualizarResumenNotas();
        }

        private void DgvNotas_CellFormatting(object sender, DataGridViewCellFormattingEventArgs e)
        {
            if (e.RowIndex < 0 || !_dgvNotas.Columns.Contains("Valor")) return;
            if (e.ColumnIndex != _dgvNotas.Columns["Valor"].Index) return;
            if (e.CellStyle == null) return;
            if (e.Value == null || e.Value == DBNull.Value || string.IsNullOrEmpty(Convert.ToString(e.Value)))
            {
                e.CellStyle.BackColor = Color.FromArgb(255, 249, 231);   // pendiente
                e.CellStyle.ForeColor = EstilosUI.Subtitulo;
            }
            else
            {
                decimal v;
                string texto = Convert.ToString(e.Value).Replace(',', '.');
                if (decimal.TryParse(texto, NumberStyles.Number, CultureInfo.InvariantCulture, out v))
                {
                    if (v < NotaAprobatoria) { e.CellStyle.BackColor = Color.FromArgb(253, 243, 240); e.CellStyle.ForeColor = EstilosUI.Rojo; }
                    else { e.CellStyle.BackColor = Color.FromArgb(234, 250, 246); e.CellStyle.ForeColor = EstilosUI.Verde; }
                }
            }
        }

        // ═══════════════════════════════════════════════════════════════════
        //  Acciones: asistencia
        // ═══════════════════════════════════════════════════════════════════
        private void BtnNuevaSesion_Click(object sender, EventArgs e)
        {
            EstilosUI.EjecutarAccion(this, delegate
            {
                Guid seccionId;
                if (!GuidDeCombo(_cboSeccionAsistencia, out seccionId))
                    throw new InvalidOperationException("Selecciona una sección antes de crear una sesión.");

                DateTime fechaPreset = DateTime.Today;
                int horasPreset = 2;
                string temaPreset = string.Empty;
                bool confirmado = false;
                Guid nuevaSesion = Guid.Empty;

                // Reintenta el diálogo conservando los datos si el guardado falla por regla de negocio.
                while (!confirmado)
                {
                    using (FormCrearSesion dlg = new FormCrearSesion(fechaPreset, horasPreset, temaPreset))
                    {
                        if (dlg.ShowDialog(this) != DialogResult.OK) return;
                        fechaPreset = dlg.Fecha;
                        horasPreset = dlg.HorasAcademicas;
                        temaPreset = dlg.Tema;
                        try
                        {
                            nuevaSesion = _svc.CrearSesion(seccionId, _usuario.UsuarioId, dlg.Fecha, dlg.HorasAcademicas, dlg.Tema);
                            confirmado = true;
                        }
                        catch (ArgumentException ex) { MessageBox.Show(this, ex.Message, "Revisa los datos", MessageBoxButtons.OK, MessageBoxIcon.Warning); }
                        catch (InvalidOperationException ex) { MessageBox.Show(this, ex.Message, "No se pudo completar", MessageBoxButtons.OK, MessageBoxIcon.Information); }
                    }
                }

                if (nuevaSesion != Guid.Empty) _sesionId = nuevaSesion.ToString();
                CargarSesiones();
                MessageBox.Show(this, "Sesión creada. Registra el pase de lista y ciérralo al terminar.",
                    "Sesión creada", MessageBoxButtons.OK, MessageBoxIcon.Information);
            });
        }

        private void BtnMarcarPresentes_Click(object sender, EventArgs e)
        {
            EstilosUI.EjecutarAccion(this, delegate
            {
                DataTable tabla = _dgvAsistencia.DataSource as DataTable;
                if (tabla == null || tabla.Rows.Count == 0)
                    throw new InvalidOperationException("No hay lista de asistencia cargada para marcar.");
                foreach (DataRow fila in tabla.Rows) fila["Estado"] = "Presente";
                _asistenciaSucia = true;
                _dgvAsistencia.Refresh();
                ActualizarResumenAsistencia();
                _lblResumenAsistencia.Text = "Todos los alumnos marcados como presentes. Recuerda guardar el pase.";
            });
        }

        private List<string> ValidarEstadosCompletos()
        {
            DataTable tabla = _dgvAsistencia.DataSource as DataTable;
            List<string> sinEstado = new List<string>();
            if (tabla == null) return sinEstado;
            foreach (DataRow fila in tabla.Rows)
            {
                string est = fila.IsNull("Estado") ? string.Empty : Convert.ToString(fila["Estado"]).Trim();
                if (est.Length == 0) sinEstado.Add(Convert.ToString(fila["CodigoEstudiante"]));
            }
            return sinEstado;
        }

        private string DescribirFaltantes(List<string> sinEstado)
        {
            List<string> muestra = sinEstado.Take(5).ToList();
            return sinEstado.Count + " estudiante(s) sin estado (" + string.Join(", ", muestra.ToArray()) +
                   (sinEstado.Count > 5 ? "…" : string.Empty) + "). Asigna Presente, Tardanza o Falta a todos antes de continuar.";
        }

        private void BtnGuardarPase_Click(object sender, EventArgs e)
        {
            EstilosUI.EjecutarAccion(this, delegate
            {
                _dgvAsistencia.EndEdit();
                DataTable tabla = _dgvAsistencia.DataSource as DataTable;
                if (tabla == null) throw new InvalidOperationException("No hay lista de asistencia cargada.");
                DataRowView sel = _cboSesiones.SelectedItem as DataRowView;
                if (sel == null || !sel.Row.Table.Columns.Contains("Id"))
                    throw new InvalidOperationException("Selecciona una sesión antes de guardar el pase.");

                List<string> sinEstado = ValidarEstadosCompletos();
                if (sinEstado.Count > 0)
                    throw new ArgumentException(DescribirFaltantes(sinEstado));

                Guid sesionId;
                if (!Guid.TryParse(Convert.ToString(sel["Id"]), out sesionId) || sesionId == Guid.Empty)
                    throw new InvalidOperationException("La sesión seleccionada no es válida. Actualiza la lista.");

                List<AsistenciaParaRegistro> asistencias = new List<AsistenciaParaRegistro>();
                foreach (DataRow fila in tabla.Rows)
                    asistencias.Add(new AsistenciaParaRegistro
                    {
                        MatriculaId = (Guid)fila["MatriculaId"],
                        Estado = Convert.ToString(fila["Estado"])
                    });

                _svc.GuardarAsistencia(sesionId, _usuario.UsuarioId, asistencias);
                _asistenciaSucia = false;
                CargarListaAsistencia();
                MessageBox.Show(this, "Pase de asistencia guardado correctamente.",
                    "Pase guardado", MessageBoxButtons.OK, MessageBoxIcon.Information);
            });
        }

        private void BtnCerrarPase_Click(object sender, EventArgs e)
        {
            EstilosUI.EjecutarAccion(this, delegate
            {
                DataRowView sel = _cboSesiones.SelectedItem as DataRowView;
                if (sel == null || !sel.Row.Table.Columns.Contains("Id"))
                    throw new InvalidOperationException("Selecciona una sesión antes de cerrar el pase.");

                List<string> sinEstado = ValidarEstadosCompletos();
                if (sinEstado.Count > 0)
                    throw new ArgumentException(DescribirFaltantes(sinEstado));

                if (MessageBox.Show(this,
                    "Al cerrar el pase quedará bloqueado para edición y se incluirá en el cálculo de inasistencias. ¿Deseas continuar?",
                    "Cerrar pase de lista", MessageBoxButtons.YesNo, MessageBoxIcon.Question) != DialogResult.Yes) return;

                _dgvAsistencia.EndEdit();
                DataTable tabla = _dgvAsistencia.DataSource as DataTable;
                Guid sesionId;
                if (!Guid.TryParse(Convert.ToString(sel["Id"]), out sesionId) || sesionId == Guid.Empty)
                    throw new InvalidOperationException("La sesión seleccionada no es válida. Actualiza la lista.");

                if (tabla != null)
                {
                    List<AsistenciaParaRegistro> asistencias = new List<AsistenciaParaRegistro>();
                    foreach (DataRow fila in tabla.Rows)
                        asistencias.Add(new AsistenciaParaRegistro
                        {
                            MatriculaId = (Guid)fila["MatriculaId"],
                            Estado = Convert.ToString(fila["Estado"])
                        });
                    _svc.GuardarAsistencia(sesionId, _usuario.UsuarioId, asistencias);
                }
                _svc.CerrarPase(sesionId, _usuario.UsuarioId);
                _asistenciaSucia = false;
                CargarSesiones();
                MessageBox.Show(this, "Pase cerrado. La asistencia ahora forma parte del cálculo oficial de inasistencias.",
                    "Pase cerrado", MessageBoxButtons.OK, MessageBoxIcon.Information);
            });
        }

        private void DgvAsistencia_CellValueChanged(object sender, DataGridViewCellEventArgs e)
        {
            if (e.RowIndex < 0 || !_dgvAsistencia.Columns.Contains("Estado")) return;
            if (e.ColumnIndex != _dgvAsistencia.Columns["Estado"].Index) return;
            _asistenciaSucia = true;
            ActualizarResumenAsistencia();
        }
    }

    // =========================================================================
    //  2. FormPlanEvaluacion — plan de indicadores y evaluaciones con validación
    //     interna (reglas idénticas a ServicioNotasAsistencia.CrearPlan).
    // =========================================================================
    internal class FormPlanEvaluacion : Form
    {
        private readonly DataTable _tabla = new DataTable();
        private readonly DataGridView _grilla;
        private readonly Label _resumenPesos;

        public IList<ComponenteEvaluacion> Componentes { get; private set; }

        public FormPlanEvaluacion()
        {
            Text = "Configurar plan de evaluación";
            StartPosition = FormStartPosition.CenterParent;
            FormBorderStyle = FormBorderStyle.Sizable;
            MinimumSize = new Size(880, 520);
            Size = new Size(1040, 620);
            ShowInTaskbar = false;
            BackColor = EstilosUI.Fondo;
            Font = EstilosUI.FuenteCuerpo;

            _tabla.Columns.Add("Indicador", typeof(string));
            _tabla.Columns.Add("PonderacionIndicador", typeof(decimal));
            _tabla.Columns.Add("Evaluacion", typeof(string));
            _tabla.Columns.Add("PonderacionEvaluacion", typeof(decimal));
            _tabla.Columns.Add("EsObligatoria", typeof(bool));
            DataColumn fecha = _tabla.Columns.Add("FechaPrevista", typeof(DateTime));
            fecha.AllowDBNull = true;

            TableLayoutPanel raiz = new TableLayoutPanel { Dock = DockStyle.Fill, ColumnCount = 1, RowCount = 5 };
            raiz.RowStyles.Add(new RowStyle(SizeType.Absolute, 64));    // instrucción
            raiz.RowStyles.Add(new RowStyle(SizeType.Absolute, 52));    // botones de filas
            raiz.RowStyles.Add(new RowStyle(SizeType.Percent, 100));   // grilla
            raiz.RowStyles.Add(new RowStyle(SizeType.Absolute, 30));    // resumen de pesos
            raiz.RowStyles.Add(new RowStyle(SizeType.Absolute, 60));    // pie

            Label instruccion = new Label
            {
                Dock = DockStyle.Fill,
                Text = "Cada fila es una evaluación. Agrupa bajo el mismo indicador sus evaluaciones; los pesos de las evaluaciones de cada indicador deben sumar 100.00 % y las ponderaciones de los indicadores deben sumar 100.00 %.",
                ForeColor = EstilosUI.Subtitulo,
                TextAlign = ContentAlignment.MiddleLeft,
                Font = EstilosUI.FuenteBase,
                Padding = new Padding(4, 0, 4, 0)
            };
            raiz.Controls.Add(instruccion, 0, 0);

            FlowLayoutPanel acciones = new FlowLayoutPanel { Dock = DockStyle.Fill, FlowDirection = FlowDirection.LeftToRight, WrapContents = true, Padding = new Padding(4, 8, 0, 0) };
            Button agregar = EstilosUI.Boton("Agregar evaluación", EstilosUI.Azul, delegate { AgregarFila(); });
            Button eliminar = EstilosUI.Boton("Quitar fila seleccionada", EstilosUI.Rojo, delegate { QuitarFilaSeleccionada(); });
            acciones.Controls.Add(agregar);
            acciones.Controls.Add(eliminar);
            raiz.Controls.Add(acciones, 0, 1);

            Panel cuerpo = new Panel { Dock = DockStyle.Fill, BackColor = EstilosUI.Panel, Padding = new Padding(4) };
            _grilla = EstilosUI.Grilla(false);
            _grilla.ReadOnly = false;
            _grilla.Dock = DockStyle.Fill;
            _grilla.AllowUserToAddRows = false;
            _grilla.AllowUserToDeleteRows = false;
            ConstruirColumnasPlan();
            _grilla.DataSource = _tabla;
            _grilla.DataError += Grilla_DataError;
            _grilla.CellEndEdit += delegate { ActualizarResumenPesos(); };
            _grilla.RowsAdded += delegate { ActualizarResumenPesos(); };
            _grilla.RowsRemoved += delegate { ActualizarResumenPesos(); };
            cuerpo.Controls.Add(_grilla);
            raiz.Controls.Add(cuerpo, 0, 2);

            _resumenPesos = new Label
            {
                Dock = DockStyle.Fill,
                TextAlign = ContentAlignment.MiddleLeft,
                ForeColor = EstilosUI.Titulo,
                Font = EstilosUI.FuentePanel,
                Padding = new Padding(4, 0, 0, 0)
            };
            raiz.Controls.Add(_resumenPesos, 0, 3);

            FlowLayoutPanel pie = new FlowLayoutPanel { Dock = DockStyle.Fill, FlowDirection = FlowDirection.RightToLeft, Padding = new Padding(4, 10, 4, 8), WrapContents = false };
            Button aceptar = EstilosUI.Boton("Guardar plan", EstilosUI.Verde, delegate { GuardarPlan(); });
            Button cancelar = new Button { Text = "Cancelar", DialogResult = DialogResult.Cancel, Width = 100, Height = 34, Font = EstilosUI.FuenteBoton };
            pie.Controls.Add(cancelar);
            pie.Controls.Add(aceptar);
            raiz.Controls.Add(pie, 0, 4);
            Controls.Add(raiz);   // único control raíz (Fill)

            AgregarFila();         // fila inicial lista para editar
            AcceptButton = aceptar;
            CancelButton = cancelar;
            Shown += delegate { if (_grilla.RowCount > 0) _grilla.CurrentCell = _grilla.Rows[0].Cells["Indicador"]; };
        }

        private void ConstruirColumnasPlan()
        {
            DataGridViewColumn cIndicador = ColumnaTexto("Indicador", "Indicador de logro", 240);
            DataGridViewColumn cPonderacionIndicador = ColumnaTexto("PonderacionIndicador", "Peso indicador (%)", 120);
            DataGridViewColumn cEvaluacion = ColumnaTexto("Evaluacion", "Evaluación", 220);
            DataGridViewColumn cPonderacionEvaluacion = ColumnaTexto("PonderacionEvaluacion", "Peso evaluación (%)", 130);
            DataGridViewColumn cObligatoria = ColumnaTexto("EsObligatoria", "Obligatoria", 90);
            DataGridViewColumn cFecha = ColumnaTexto("FechaPrevista", "Fecha prevista", 110);
            _grilla.Columns.AddRange(new DataGridViewColumn[] { cIndicador, cPonderacionIndicador, cEvaluacion, cPonderacionEvaluacion, cObligatoria, cFecha });
        }

        private static DataGridViewColumn ColumnaTexto(string nombre, string encabezado, int minimo)
        {
            return new DataGridViewTextBoxColumn
            {
                Name = nombre,
                DataPropertyName = nombre,
                HeaderText = encabezado,
                MinimumWidth = minimo,
                SortMode = DataGridViewColumnSortMode.NotSortable
            };
        }

        private void AgregarFila()
        {
            DataRow fila = _tabla.NewRow();
            fila["Indicador"] = string.Empty;
            fila["PonderacionIndicador"] = 0m;
            fila["Evaluacion"] = string.Empty;
            fila["PonderacionEvaluacion"] = 0m;
            fila["EsObligatoria"] = true;
            fila["FechaPrevista"] = DBNull.Value;
            _tabla.Rows.Add(fila);
            ActualizarResumenPesos();
        }

        private void QuitarFilaSeleccionada()
        {
            DataGridViewRow fila = _grilla.CurrentRow;
            if (fila == null)
            {
                MessageBox.Show(this, "Selecciona la fila que deseas quitar del plan.", "Quitar fila", MessageBoxButtons.OK, MessageBoxIcon.Information);
                return;
            }
            if (MessageBox.Show(this, "¿Quitar del plan la fila seleccionada?", "Quitar fila", MessageBoxButtons.YesNo, MessageBoxIcon.Question) != DialogResult.Yes) return;
            if (fila.IsNewRow) return;
            _grilla.Rows.Remove(fila);
            ActualizarResumenPesos();
        }

        private void Grilla_DataError(object sender, DataGridViewDataErrorEventArgs e)
        {
            e.ThrowException = false;
            MessageBox.Show(this, "El dato ingresado no tiene el tipo o formato esperado (usa números con punto o coma). Corrige la celda indicada.",
                "Dato no válido", MessageBoxButtons.OK, MessageBoxIcon.Warning);
        }

        private void ActualizarResumenPesos()
        {
            // Resumen en vivo: suma de indicadores y detalle por indicador (sin cerrar el diálogo).
            Dictionary<string, decimal> sumaIndicadores = new Dictionary<string, decimal>(StringComparer.OrdinalIgnoreCase);
            Dictionary<string, decimal> pesosEvaluaciones = new Dictionary<string, decimal>(StringComparer.OrdinalIgnoreCase);
            foreach (DataRow fila in _tabla.Rows)
            {
                if (fila.RowState == DataRowState.Deleted) continue;
                string indicador = fila.IsNull("Indicador") ? string.Empty : Convert.ToString(fila["Indicador"]).Trim();
                decimal pesoIndicador = ComoDecimal(fila["PonderacionIndicador"]);
                decimal pesoEvaluacion = ComoDecimal(fila["PonderacionEvaluacion"]);
                if (indicador.Length == 0) continue;
                sumaIndicadores[indicador] = pesoIndicador;
                if (!pesosEvaluaciones.ContainsKey(indicador)) pesosEvaluaciones[indicador] = 0m;
                pesosEvaluaciones[indicador] += pesoEvaluacion;
            }
            decimal totalIndicadores = sumaIndicadores.Values.Sum();
            List<string> indicadoresIncompletos = pesosEvaluaciones
                .Where(delegate (KeyValuePair<string, decimal> p) { return p.Value != 100.00m; })
                .Select(delegate (KeyValuePair<string, decimal> p) { return p.Key; })
                .ToList();
            bool indicadoresOk = totalIndicadores == 100.00m && indicadoresIncompletos.Count == 0;
            _resumenPesos.ForeColor = indicadoresOk ? EstilosUI.Verde : EstilosUI.Rojo;
            _resumenPesos.Text = "Σ indicadores: " + totalIndicadores.ToString("0.00", CultureInfo.InvariantCulture) + " % · indicadores con Σ evaluaciones = 100 %: " +
                (pesosEvaluaciones.Count - indicadoresIncompletos.Count) + " de " + pesosEvaluaciones.Count;
        }

        private static decimal ComoDecimal(object valor)
        {
            if (valor == null || valor == DBNull.Value) return 0m;
            decimal d;
            string texto = Convert.ToString(valor).Trim().Replace(',', '.');
            return decimal.TryParse(texto, NumberStyles.Number, CultureInfo.InvariantCulture, out d) ? d : 0m;
        }

        private void GuardarPlan()
        {
            _grilla.EndEdit();
            List<ComponenteEvaluacion> items = new List<ComponenteEvaluacion>();
            foreach (DataRow fila in _tabla.Rows)
            {
                if (fila.RowState == DataRowState.Deleted) continue;
                string indicador = fila.IsNull("Indicador") ? string.Empty : Convert.ToString(fila["Indicador"]).Trim();
                string evaluacion = fila.IsNull("Evaluacion") ? string.Empty : Convert.ToString(fila["Evaluacion"]).Trim();
                if (indicador.Length == 0 && evaluacion.Length == 0) continue;   // fila completamente vacía: se ignora
                if (indicador.Length == 0) { Rechazar("Indicador", "Indica el indicador de logro en todas las filas con contenido."); return; }
                if (evaluacion.Length == 0) { Rechazar("Evaluacion", "Indica el nombre de la evaluación en todas las filas con contenido."); return; }
                items.Add(new ComponenteEvaluacion
                {
                    Indicador = indicador,
                    PonderacionIndicador = ComoDecimal(fila["PonderacionIndicador"]),
                    Evaluacion = evaluacion,
                    PonderacionEvaluacion = ComoDecimal(fila["PonderacionEvaluacion"]),
                    EsObligatoria = !fila.IsNull("EsObligatoria") && Convert.ToBoolean(fila["EsObligatoria"]),
                    FechaPrevista = fila.IsNull("FechaPrevista") ? (DateTime?)null : Convert.ToDateTime(fila["FechaPrevista"])
                });
            }
            if (items.Count == 0) { Rechazar("Indicador", "Agrega al menos una evaluación al plan."); return; }

            // Validación idéntica a ServicioNotasAsistencia.CrearPlan (sin delegarla al error en BD).
            Dictionary<string, List<ComponenteEvaluacion>> grupos = new Dictionary<string, List<ComponenteEvaluacion>>(StringComparer.OrdinalIgnoreCase);
            decimal totalIndicadores = 0m;
            HashSet<string> vistas = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
            foreach (ComponenteEvaluacion item in items)
            {
                if (item.PonderacionIndicador <= 0m || item.PonderacionIndicador > 100m)
                { Rechazar("PonderacionIndicador", "El peso del indicador debe estar entre 0.01 y 100.00."); return; }
                if (item.PonderacionEvaluacion <= 0m || item.PonderacionEvaluacion > 100m)
                { Rechazar("PonderacionEvaluacion", "El peso de la evaluación debe estar entre 0.01 y 100.00."); return; }
                if (!grupos.ContainsKey(item.Indicador)) grupos[item.Indicador] = new List<ComponenteEvaluacion>();
                grupos[item.Indicador].Add(item);
            }
            foreach (KeyValuePair<string, List<ComponenteEvaluacion>> grupo in grupos)
            {
                decimal ponderacionIndicador = grupo.Value[0].PonderacionIndicador;
                foreach (ComponenteEvaluacion item in grupo.Value)
                    if (item.PonderacionIndicador != ponderacionIndicador)
                    { Rechazar("PonderacionIndicador", "Todas las filas del indicador «" + grupo.Key + "» deben usar la misma ponderación."); return; }
                decimal sumaEvaluaciones = grupo.Value.Sum(delegate (ComponenteEvaluacion x) { return x.PonderacionEvaluacion; });
                if (sumaEvaluaciones != 100.00m)
                {
                    Rechazar("PonderacionEvaluacion", "Las evaluaciones del indicador «" + grupo.Key + "» suman " +
                        sumaEvaluaciones.ToString("0.00", CultureInfo.InvariantCulture) + " % y deben sumar 100.00 %.");
                    return;
                }
                if (!vistas.Add(grupo.Key)) continue;
                totalIndicadores += ponderacionIndicador;
            }
            if (totalIndicadores != 100.00m)
            {
                Rechazar("PonderacionIndicador", "Las ponderaciones de los indicadores suman " +
                    totalIndicadores.ToString("0.00", CultureInfo.InvariantCulture) + " % y deben sumar 100.00 %.");
                return;
            }

            Componentes = items;
            DialogResult = DialogResult.OK;
            Close();
        }

        private void Rechazar(string columna, string mensaje)
        {
            MessageBox.Show(this, mensaje, "Plan incompleto", MessageBoxButtons.OK, MessageBoxIcon.Warning);
            ActualizarResumenPesos();
            foreach (DataGridViewRow fila in _grilla.Rows)
            {
                if (fila.IsNewRow) continue;
                _grilla.CurrentCell = fila.Cells[columna];
                break;
            }
        }
    }

    // =========================================================================
    //  3. FormCrearSesion — nueva sesión de asistencia con reintento amable
    // =========================================================================
    internal class FormCrearSesion : Form
    {
        private readonly DateTimePicker _fecha = new DateTimePicker();
        private readonly NumericUpDown _horas = new NumericUpDown();
        private readonly TextBox _tema = new TextBox();
        private readonly Label _aviso = new Label();

        public DateTime Fecha { get { return _fecha.Value.Date; } }
        public int HorasAcademicas { get { return decimal.ToInt32(_horas.Value); } }
        public string Tema { get { return _tema.Text.Trim(); } }

        public FormCrearSesion() : this(DateTime.Today, 2, string.Empty) { }

        public FormCrearSesion(DateTime fechaPreset, int horasPreset, string temaPreset)
        {
            Text = "Nueva sesión de asistencia";
            StartPosition = FormStartPosition.CenterParent;
            FormBorderStyle = FormBorderStyle.FixedDialog;
            MaximizeBox = false;
            MinimizeBox = false;
            ShowInTaskbar = false;
            BackColor = EstilosUI.Fondo;
            Font = EstilosUI.FuenteCuerpo;
            MinimumSize = new Size(540, 300);
            ClientSize = new Size(560, 300);

            TableLayoutPanel raiz = new TableLayoutPanel { Dock = DockStyle.Fill, ColumnCount = 1, RowCount = 4 };
            raiz.RowStyles.Add(new RowStyle(SizeType.Absolute, 34));   // aviso
            raiz.RowStyles.Add(new RowStyle(SizeType.Percent, 100));  // campos
            raiz.RowStyles.Add(new RowStyle(SizeType.Absolute, 0));   // separador
            raiz.RowStyles.Add(new RowStyle(SizeType.Absolute, 60));  // pie
            Controls.Add(raiz);

            _aviso.Dock = DockStyle.Fill;
            _aviso.Visible = false;
            _aviso.BackColor = Color.FromArgb(253, 243, 240);
            _aviso.ForeColor = EstilosUI.Rojo;
            _aviso.TextAlign = ContentAlignment.MiddleLeft;
            _aviso.Padding = new Padding(8, 0, 8, 0);
            raiz.Controls.Add(_aviso, 0, 0);

            TableLayoutPanel campos = new TableLayoutPanel { Dock = DockStyle.Fill, Padding = new Padding(20, 8, 20, 10), ColumnCount = 2, RowCount = 3 };
            campos.ColumnStyles.Add(new ColumnStyle(SizeType.Absolute, 150));
            campos.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 100));
            campos.RowStyles.Add(new RowStyle(SizeType.Absolute, 44));
            campos.RowStyles.Add(new RowStyle(SizeType.Absolute, 44));
            campos.RowStyles.Add(new RowStyle(SizeType.Absolute, 52));

            _fecha.Format = DateTimePickerFormat.Short;
            _fecha.Value = fechaPreset >= DateTimePicker.MinimumDateTime && fechaPreset <= DateTimePicker.MaximumDateTime ? fechaPreset : DateTime.Today;
            _fecha.Width = 180;
            _fecha.Font = EstilosUI.FuenteCuerpo;
            _horas.Minimum = 1;
            _horas.Maximum = 255;
            _horas.Value = Math.Max(1, Math.Min(255, horasPreset));
            _horas.Width = 90;
            _horas.Font = EstilosUI.FuenteCuerpo;
            _tema.MaxLength = 200;
            _tema.Dock = DockStyle.Fill;
            _tema.Font = EstilosUI.FuenteCuerpo;
            _tema.Text = temaPreset ?? string.Empty;
            _tema.PlaceholderTextCompat("Tema de la sesión (opcional, hasta 200 caracteres)");

            campos.Controls.Add(new Label { Text = "Fecha:", AutoSize = true, Anchor = AnchorStyles.Left, ForeColor = EstilosUI.Titulo }, 0, 0);
            campos.Controls.Add(_fecha, 1, 0);
            campos.Controls.Add(new Label { Text = "Horas académicas:", AutoSize = true, Anchor = AnchorStyles.Left, ForeColor = EstilosUI.Titulo }, 0, 1);
            campos.Controls.Add(_horas, 1, 1);
            campos.Controls.Add(new Label { Text = "Tema:", AutoSize = true, Anchor = AnchorStyles.Top | AnchorStyles.Left, ForeColor = EstilosUI.Titulo }, 0, 2);
            campos.Controls.Add(_tema, 1, 2);
            raiz.Controls.Add(campos, 0, 1);

            FlowLayoutPanel pie = new FlowLayoutPanel { Dock = DockStyle.Fill, FlowDirection = FlowDirection.RightToLeft, Padding = new Padding(20, 8, 20, 8), WrapContents = false };
            Button aceptar = EstilosUI.Boton("Crear sesión", EstilosUI.Azul, delegate { ValidarYAceptar(); });
            Button cancelar = new Button { Text = "Cancelar", DialogResult = DialogResult.Cancel, Width = 100, Height = 34, Font = EstilosUI.FuenteBoton };
            pie.Controls.Add(cancelar);
            pie.Controls.Add(aceptar);
            raiz.Controls.Add(pie, 0, 3);
            AcceptButton = aceptar;
            CancelButton = cancelar;
            Shown += delegate { _tema.Focus(); };
        }

        private void ValidarYAceptar()
        {
            // La fecha y las horas ya son válidas por control; el tema es opcional según la regla del servicio.
            if (_fecha.Value.Date < new DateTime(2000, 1, 1))
            {
                _aviso.Text = "La fecha de la sesión no es válida.";
                _aviso.Visible = true;
                _fecha.Focus();
                return;
            }
            if (_horas.Value < 1 || _horas.Value > 255)
            {
                _aviso.Text = "Las horas académicas deben estar entre 1 y 255.";
                _aviso.Visible = true;
                _horas.Focus();
                return;
            }
            _aviso.Visible = false;
            DialogResult = DialogResult.OK;
            Close();
        }
    }
}

using System;
using System.Data.SqlClient;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.IO;
using System.Reflection;
using System.Text;
using System.Threading.Tasks;
using System.Windows.Forms;
using CapaEntidad;
using CapaNegocios;

namespace CapaPresentacion
{
    public partial class FormLogin : Form
    {
        private readonly ServicioAcceso servicio = new ServicioAcceso();
        private readonly CheckBox chkRecordarUsuario = new CheckBox();
        private readonly LinkLabel lnkRecuperar = new LinkLabel();
        private readonly Label lblInstitucion = new Label();
        private readonly Label lblAcceso = new Label();
        private readonly Label lblEncabezado = new Label();
        private readonly Label lblAyuda = new Label();
        private readonly Button btnMostrar = new Button();
        private readonly Panel pnlUsuario = new Panel();
        private readonly Panel pnlContrasena = new Panel();
        private readonly Panel pnlRol = new Panel();
        private readonly TableLayoutPanel formulario = new TableLayoutPanel();
        private Color colorBordeAviso = Color.FromArgb(147, 197, 253);
        private bool validando; 
        private Image logoInstitucional;

        public UsuarioSesion UsuarioAutenticado { get; private set; }

        public FormLogin()
        {
            InitializeComponent();
            ConfigurarInterfazModerna();
            CargarLogoInstitucional();
            FormClosed += delegate
            {
                if (logoInstitucional != null)
                {
                    logoInstitucional.Dispose();
                    logoInstitucional = null;
                }
            };
            if (cboRol.Items.Count > 0) cboRol.SelectedIndex = 0;
            AcceptButton = btnIngresar;
            btnIngresar.Click += btnIngresar_Click;
            checkBox1.CheckedChanged += checkBox1_CheckedChanged;
            lnkRecuperar.LinkClicked += lnkRecuperar_LinkClicked;
            Load += FormLogin_Load;
            Shown += FormLogin_Shown;
            txtContrasena.UseSystemPasswordChar = true;
            CargarUsuarioRecordado();
        }

        private void ConfigurarInterfazModerna()
        {
            SuspendLayout();

            FormBorderStyle = FormBorderStyle.FixedSingle;
            MaximizeBox = false;
            MinimizeBox = false;
            StartPosition = FormStartPosition.CenterScreen;
            BackColor = Color.White;
            Font = new Font("Segoe UI", 9.75F);
            Text = "Iniciar sesión - Intranet Julio César Tello";
            ClientSize = new Size(920, 560);

            pnlFranja.Controls.Clear();
            pnlTarjeta.Controls.Clear();
            Controls.Clear();

            // Panel izquierdo institucional
            pnlFranja.Dock = DockStyle.Left;
            pnlFranja.Width = 355;
            pnlFranja.BackColor = Color.FromArgb(11, 37, 69);
            pnlFranja.Paint += pnlFranja_Paint;
            HabilitarDobleBuffer(pnlFranja);

            lblTitulo.Text = "IESTP\r\nJulio César Tello";
            lblTitulo.Font = new Font("Segoe UI", 19.5F, FontStyle.Bold);
            lblTitulo.ForeColor = Color.White;
            lblTitulo.BackColor = Color.Transparent;
            lblTitulo.AutoSize = false;
            lblTitulo.Location = new Point(40, 174);
            lblTitulo.Size = new Size(280, 78);

            lblSubtitulo.Text = "Intranet Académica\r\nSistema de Gestión de Notas";
            lblSubtitulo.Font = new Font("Segoe UI", 11F);
            lblSubtitulo.ForeColor = Color.FromArgb(219, 229, 240);
            lblSubtitulo.BackColor = Color.Transparent;
            lblSubtitulo.AutoSize = false;
            lblSubtitulo.Location = new Point(40, 286);
            lblSubtitulo.Size = new Size(280, 54);

            lblInstitucion.Text = "Instituto de Educación Superior\r\nTecnológico Público \"Julio César Tello\"";
            lblInstitucion.Font = new Font("Segoe UI", 9.5F, FontStyle.Bold);
            lblInstitucion.ForeColor = Color.FromArgb(230, 184, 77);
            lblInstitucion.BackColor = Color.Transparent;
            lblInstitucion.AutoSize = false;
            lblInstitucion.Location = new Point(40, 368);
            lblInstitucion.Size = new Size(280, 72);

            lblAcceso.Text = "Acceso exclusivo para usuarios autorizados.";
            lblAcceso.Font = new Font("Segoe UI", 8.75F);
            lblAcceso.ForeColor = Color.FromArgb(191, 210, 230);
            lblAcceso.BackColor = Color.Transparent;
            lblAcceso.AutoSize = false;
            lblAcceso.Location = new Point(40, 508);
            lblAcceso.Size = new Size(280, 28);
            lblAcceso.Anchor = AnchorStyles.Left | AnchorStyles.Right | AnchorStyles.Bottom;
            lblAcceso.TextAlign = ContentAlignment.MiddleLeft;

            pnlFranja.Controls.AddRange(new Control[] { lblTitulo, lblSubtitulo, lblInstitucion, lblAcceso });
            pnlFranja.Resize += delegate { lblAcceso.Top = Math.Max(450, pnlFranja.ClientSize.Height - lblAcceso.Height - 24); };

            // Panel derecho del formulario
            pnlTarjeta.Dock = DockStyle.Fill;
            pnlTarjeta.BackColor = Color.White;
            HabilitarDobleBuffer(pnlTarjeta);
            panel1.Visible = false;

            lblEncabezado.Text = "Iniciar sesión";
            lblEncabezado.Font = new Font("Segoe UI", 21F, FontStyle.Bold);
            lblEncabezado.ForeColor = Color.FromArgb(15, 42, 74);
            lblEncabezado.AutoSize = false;
            lblEncabezado.Dock = DockStyle.Fill;
            lblEncabezado.TextAlign = ContentAlignment.BottomLeft;
            lblEncabezado.Margin = Padding.Empty;

            lblAyuda.Text = "Ingresa tus credenciales institucionales para continuar.";
            lblAyuda.Font = new Font("Segoe UI", 9.5F);
            lblAyuda.ForeColor = Color.FromArgb(100, 116, 139);
            lblAyuda.AutoSize = false;
            lblAyuda.Dock = DockStyle.Fill;
            lblAyuda.TextAlign = ContentAlignment.MiddleLeft;
            lblAyuda.Margin = Padding.Empty;

            lblUsuario.Text = "Usuario / código institucional";
            lblContrasena.Text = "Contraseña";
            lblRol.Text = "Rol de acceso";
            foreach (Label etiqueta in new[] { lblUsuario, lblContrasena, lblRol })
            {
                etiqueta.AutoSize = false;
                etiqueta.Font = new Font("Segoe UI", 9.25F, FontStyle.Bold);
                etiqueta.ForeColor = Color.FromArgb(51, 65, 85);
                etiqueta.Dock = DockStyle.Fill;
                etiqueta.TextAlign = ContentAlignment.BottomLeft;
                etiqueta.Padding = new Padding(0, 0, 0, 4);
                etiqueta.Margin = Padding.Empty;
            }

            // Campos
            PrepararTextBox(txtUsuario, 0);
            txtUsuario.MaxLength = 20;

            PrepararTextBox(txtContrasena, 0);
            txtContrasena.UseSystemPasswordChar = true;

            checkBox1.Visible = false;
            checkBox1.TabStop = false;

            btnMostrar.Text = "Mostrar";
            btnMostrar.Font = new Font("Segoe UI", 8.75F, FontStyle.Bold);
            btnMostrar.ForeColor = Color.FromArgb(15, 76, 129);
            btnMostrar.BackColor = Color.White;
            btnMostrar.UseVisualStyleBackColor = false;
            btnMostrar.FlatStyle = FlatStyle.Flat;
            btnMostrar.FlatAppearance.BorderSize = 0;
            btnMostrar.FlatAppearance.MouseOverBackColor = Color.FromArgb(241, 245, 249);
            btnMostrar.FlatAppearance.MouseDownBackColor = Color.FromArgb(226, 232, 240);
            btnMostrar.Cursor = Cursors.Hand;
            btnMostrar.Dock = DockStyle.Right;
            btnMostrar.Width = 66;
            btnMostrar.TabIndex = 1;
            btnMostrar.Click += delegate { checkBox1.Checked = !checkBox1.Checked; };

            PrepararContenedorCampo(pnlUsuario, txtUsuario, null);
            PrepararContenedorCampo(pnlContrasena, txtContrasena, btnMostrar);

            cboRol.Font = new Font("Segoe UI", 10.5F);
            cboRol.ForeColor = Color.FromArgb(15, 23, 42);
            cboRol.BackColor = Color.White;
            cboRol.DropDownStyle = ComboBoxStyle.DropDownList;
            cboRol.FlatStyle = FlatStyle.Flat;
            cboRol.DrawMode = DrawMode.OwnerDrawFixed;
            cboRol.ItemHeight = 26;
            cboRol.TabIndex = 0;
            cboRol.DrawItem += cboRol_DrawItem;
            PrepararContenedorCombo(pnlRol, cboRol);

            chkRecordarUsuario.Text = "Recordar mi usuario";
            chkRecordarUsuario.Font = new Font("Segoe UI", 9F);
            chkRecordarUsuario.ForeColor = Color.FromArgb(71, 85, 105);
            chkRecordarUsuario.AutoSize = false;
            chkRecordarUsuario.Dock = DockStyle.Fill;
            chkRecordarUsuario.CheckAlign = ContentAlignment.MiddleLeft;
            chkRecordarUsuario.TextAlign = ContentAlignment.MiddleLeft;
            chkRecordarUsuario.Margin = Padding.Empty;
            chkRecordarUsuario.TabIndex = 3;

            lblAviso.Text = string.Empty;
            lblAviso.Visible = false;
            lblAviso.AutoSize = false;
            lblAviso.Font = new Font("Segoe UI", 8.75F);
            lblAviso.Dock = DockStyle.Fill;
            lblAviso.Margin = new Padding(0, 6, 0, 8);
            lblAviso.Padding = new Padding(12, 4, 12, 4);
            lblAviso.TextAlign = ContentAlignment.MiddleLeft;
            lblAviso.AutoEllipsis = true;
            lblAviso.Paint += lblAviso_Paint;

            btnIngresar.Text = "Iniciar sesión";
            btnIngresar.Dock = DockStyle.Fill;
            btnIngresar.Margin = Padding.Empty;
            btnIngresar.Font = new Font("Segoe UI", 10.5F, FontStyle.Bold);
            btnIngresar.BackColor = Color.FromArgb(15, 76, 129);
            btnIngresar.ForeColor = Color.White;
            btnIngresar.FlatStyle = FlatStyle.Flat;
            btnIngresar.FlatAppearance.BorderSize = 0;
            btnIngresar.Cursor = Cursors.Hand;
            btnIngresar.TabIndex = 4;
            btnIngresar.MouseEnter += delegate { if (btnIngresar.Enabled) btnIngresar.BackColor = Color.FromArgb(22, 94, 155); };
            btnIngresar.MouseLeave += delegate { btnIngresar.BackColor = btnIngresar.Enabled ? Color.FromArgb(15, 76, 129) : Color.FromArgb(148, 163, 184); };
            btnIngresar.MouseDown += delegate { if (btnIngresar.Enabled) btnIngresar.BackColor = Color.FromArgb(11, 57, 96); };
            btnIngresar.MouseUp += delegate { if (btnIngresar.Enabled) btnIngresar.BackColor = Color.FromArgb(22, 94, 155); };
            btnIngresar.EnabledChanged += delegate { btnIngresar.BackColor = btnIngresar.Enabled ? Color.FromArgb(15, 76, 129) : Color.FromArgb(148, 163, 184); };
            btnIngresar.Paint += btnIngresar_Paint;

            lnkRecuperar.Text = "¿Olvidaste tu contraseña o tu usuario?";
            lnkRecuperar.LinkColor = Color.FromArgb(15, 76, 129);
            lnkRecuperar.ActiveLinkColor = Color.FromArgb(22, 94, 155);
            lnkRecuperar.LinkBehavior = LinkBehavior.NeverUnderline;
            lnkRecuperar.Font = new Font("Segoe UI", 9F);
            lnkRecuperar.AutoSize = false;
            lnkRecuperar.Dock = DockStyle.Fill;
            lnkRecuperar.TextAlign = ContentAlignment.MiddleCenter;
            lnkRecuperar.Margin = Padding.Empty;
            lnkRecuperar.TabIndex = 5;
            lnkRecuperar.MouseEnter += delegate { lnkRecuperar.LinkBehavior = LinkBehavior.AlwaysUnderline; };
            lnkRecuperar.MouseLeave += delegate { lnkRecuperar.LinkBehavior = LinkBehavior.NeverUnderline; };

            // Grilla principal del formulario (380 x 472)
            formulario.SuspendLayout();
            formulario.Controls.Clear();
            formulario.ColumnStyles.Clear();
            formulario.RowStyles.Clear();
            formulario.ColumnCount = 1;
            formulario.RowCount = 17;
            formulario.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 100F));

            int[] alturas = { 44, 26, 12, 24, 42, 12, 24, 42, 12, 24, 42, 6, 26, 58, 44, 8, 26 };
            int altoTotal = 0;
            foreach (int altura in alturas)
            {
                formulario.RowStyles.Add(new RowStyle(SizeType.Absolute, altura));
                altoTotal += altura;
            }

            formulario.Size = new Size(380, altoTotal);
            formulario.Margin = Padding.Empty;
            formulario.Padding = Padding.Empty;
            formulario.BackColor = Color.White;

            formulario.Controls.Add(lblEncabezado, 0, 0);
            formulario.Controls.Add(lblAyuda, 0, 1);
            formulario.Controls.Add(CrearEspaciador(), 0, 2);
            formulario.Controls.Add(lblUsuario, 0, 3);
            formulario.Controls.Add(pnlUsuario, 0, 4);
            formulario.Controls.Add(CrearEspaciador(), 0, 5);
            formulario.Controls.Add(lblContrasena, 0, 6);
            formulario.Controls.Add(pnlContrasena, 0, 7);
            formulario.Controls.Add(CrearEspaciador(), 0, 8);
            formulario.Controls.Add(lblRol, 0, 9);
            formulario.Controls.Add(pnlRol, 0, 10);
            formulario.Controls.Add(CrearEspaciador(), 0, 11);
            formulario.Controls.Add(chkRecordarUsuario, 0, 12);
            formulario.Controls.Add(lblAviso, 0, 13);
            formulario.Controls.Add(btnIngresar, 0, 14);
            formulario.Controls.Add(CrearEspaciador(), 0, 15);
            formulario.Controls.Add(lnkRecuperar, 0, 16);

            pnlUsuario.TabIndex = 0;
            pnlContrasena.TabIndex = 1;
            pnlRol.TabIndex = 2;

            formulario.ResumeLayout(false);

            // Agregar primero al Form para que Dock resuelva el ancho real de pnlTarjeta (565 x 560)
            Controls.Add(pnlTarjeta);
            Controls.Add(pnlFranja);
            pnlTarjeta.Controls.Add(formulario);

            pnlTarjeta.Resize += delegate { CentrarFormulario(); };
            formulario.Resize += delegate { CentrarFormulario(); };

            ResumeLayout(false);
            PerformLayout();

            lblAcceso.Top = Math.Max(450, pnlFranja.ClientSize.Height - lblAcceso.Height - 24);
            CentrarFormulario();
        }

        private static Control CrearEspaciador()
        {
            return new Panel { Dock = DockStyle.Fill, BackColor = Color.White, Margin = Padding.Empty };
        }

        private static void HabilitarDobleBuffer(Control control)
        {
            PropertyInfo propiedad = typeof(Control).GetProperty(
                "DoubleBuffered",
                BindingFlags.Instance | BindingFlags.NonPublic);
            if (propiedad != null) propiedad.SetValue(control, true, null);
        }

        private void CentrarFormulario()
        {
            if (pnlTarjeta.ClientSize.Width <= 0 || pnlTarjeta.ClientSize.Height <= 0) return;
            formulario.Left = Math.Max(16, (pnlTarjeta.ClientSize.Width - formulario.Width) / 2);
            formulario.Top = Math.Max(16, (pnlTarjeta.ClientSize.Height - formulario.Height) / 2);
        }

        private static void PrepararTextBox(TextBox campo, int tabIndex)
        {
            campo.Dock = DockStyle.None;
            campo.Margin = Padding.Empty;
            campo.BorderStyle = BorderStyle.None;
            campo.Font = new Font("Segoe UI", 10.5F);
            campo.ForeColor = Color.FromArgb(15, 23, 42);
            campo.BackColor = Color.White;
            campo.AutoSize = true;
            campo.TabIndex = tabIndex;
        }

        private static void PrepararContenedorCampo(Panel contenedor, TextBox campo, Button botonDerecho)
        {
            contenedor.Dock = DockStyle.Fill;
            contenedor.Margin = Padding.Empty;
            contenedor.BackColor = Color.White;
            contenedor.Cursor = Cursors.IBeam;
            contenedor.Padding = botonDerecho != null ? new Padding(0, 4, 4, 4) : Padding.Empty;
            HabilitarDobleBuffer(contenedor);

            if (botonDerecho != null) contenedor.Controls.Add(botonDerecho);
            contenedor.Controls.Add(campo);

            EventHandler ajustar = delegate
            {
                int margenIzq = 12;
                int margenDer = botonDerecho != null ? botonDerecho.Width + 12 : 12;
                campo.Left = margenIzq;
                campo.Width = Math.Max(60, contenedor.ClientSize.Width - margenIzq - margenDer);
                int altoCampo = campo.PreferredSize.Height > 0 ? campo.PreferredSize.Height : campo.Height;
                campo.Top = Math.Max(2, (contenedor.ClientSize.Height - altoCampo) / 2);
            };

            contenedor.Resize += ajustar;
            contenedor.Layout += delegate { ajustar(contenedor, EventArgs.Empty); };
            contenedor.Click += delegate { campo.Focus(); };
            contenedor.Paint += delegate (object sender, PaintEventArgs e)
            {
                Panel panel = (Panel)sender;
                bool enfocado = panel.ContainsFocus;
                using (Pen borde = new Pen(enfocado ? Color.FromArgb(18, 78, 140) : Color.FromArgb(203, 213, 225), enfocado ? 1.5F : 1F))
                {
                    e.Graphics.DrawRectangle(borde, 0, 0, panel.Width - 1, panel.Height - 1);
                }
            };

            campo.Enter += delegate { contenedor.Invalidate(); };
            campo.Leave += delegate { contenedor.Invalidate(); };
            if (botonDerecho != null)
            {
                botonDerecho.Enter += delegate { contenedor.Invalidate(); };
                botonDerecho.Leave += delegate { contenedor.Invalidate(); };
            }

            ajustar(contenedor, EventArgs.Empty);
        }

        private static void PrepararContenedorCombo(Panel contenedor, ComboBox combo)
        {
            contenedor.Dock = DockStyle.Fill;
            contenedor.Margin = Padding.Empty;
            contenedor.BackColor = Color.White;
            HabilitarDobleBuffer(contenedor);
            contenedor.Controls.Add(combo);

            EventHandler ajustar = delegate
            {
                combo.Left = 6;
                combo.Width = Math.Max(60, contenedor.ClientSize.Width - 12);
                combo.Top = Math.Max(2, (contenedor.ClientSize.Height - combo.Height) / 2);
            };

            contenedor.Resize += ajustar;
            contenedor.Layout += delegate { ajustar(contenedor, EventArgs.Empty); };
            contenedor.Paint += delegate (object sender, PaintEventArgs e)
            {
                Panel panel = (Panel)sender;
                bool enfocado = panel.ContainsFocus;
                using (Pen borde = new Pen(enfocado ? Color.FromArgb(18, 78, 140) : Color.FromArgb(203, 213, 225), enfocado ? 1.5F : 1F))
                {
                    e.Graphics.DrawRectangle(borde, 0, 0, panel.Width - 1, panel.Height - 1);
                }
            };

            combo.Enter += delegate { contenedor.Invalidate(); };
            combo.Leave += delegate { contenedor.Invalidate(); };
            ajustar(contenedor, EventArgs.Empty);
        }

        private void cboRol_DrawItem(object sender, DrawItemEventArgs e)
        {
            if (e.Index < 0) return;

            ComboBox combo = (ComboBox)sender;
            bool seleccionado = (e.State & DrawItemState.Selected) == DrawItemState.Selected;
            Color fondo = seleccionado ? Color.FromArgb(239, 246, 255) : Color.White;
            Color texto = seleccionado ? Color.FromArgb(15, 76, 129) : Color.FromArgb(15, 23, 42);

            using (SolidBrush pincelFondo = new SolidBrush(fondo))
            {
                e.Graphics.FillRectangle(pincelFondo, e.Bounds);
            }

            Rectangle areaTexto = new Rectangle(e.Bounds.Left + 6, e.Bounds.Top, Math.Max(0, e.Bounds.Width - 10), e.Bounds.Height);
            TextRenderer.DrawText(
                e.Graphics,
                combo.GetItemText(combo.Items[e.Index]),
                combo.Font,
                areaTexto,
                texto,
                TextFormatFlags.Left | TextFormatFlags.VerticalCenter | TextFormatFlags.EndEllipsis);
        }

        private void CargarLogoInstitucional()
        {
            try
            {
                Assembly ensamblado = typeof(FormLogin).Assembly;
                const string nombreRecurso = "CapaPresentacion.Resources.logo_jct.png";

                using (Stream flujo = ensamblado.GetManifestResourceStream(nombreRecurso))
                {
                    if (flujo == null) return;
                    using (Image original = Image.FromStream(flujo))
                    {
                        logoInstitucional = new Bitmap(original);
                    }
                }
            }
            catch (ArgumentException ex)
            {
                RegistroErrores.Registrar(ex);
            }
            catch (IOException ex)
            {
                RegistroErrores.Registrar(ex);
            }
        }

        private void pnlFranja_Paint(object sender, PaintEventArgs e)
        {
            if (pnlFranja.ClientRectangle.Width <= 0 || pnlFranja.ClientRectangle.Height <= 0) return;

            using (LinearGradientBrush fondo = new LinearGradientBrush(
                pnlFranja.ClientRectangle,
                Color.FromArgb(11, 37, 69),
                Color.FromArgb(20, 58, 102),
                LinearGradientMode.Vertical))
            {
                e.Graphics.FillRectangle(fondo, pnlFranja.ClientRectangle);
            }

            e.Graphics.SmoothingMode = SmoothingMode.AntiAlias;

            if (logoInstitucional != null)
            {
                Rectangle areaLogo = new Rectangle(40, 62, 92, 92);
                e.Graphics.CompositingQuality = CompositingQuality.HighQuality;
                e.Graphics.InterpolationMode = InterpolationMode.HighQualityBicubic;
                e.Graphics.PixelOffsetMode = PixelOffsetMode.HighQuality;
                e.Graphics.DrawImage(logoInstitucional, areaLogo);
            }
            else
            {
                Rectangle emblema = new Rectangle(40, 72, 72, 72);
                using (SolidBrush relleno = new SolidBrush(Color.FromArgb(24, 230, 184, 77)))
                {
                    e.Graphics.FillEllipse(relleno, emblema);
                }
                using (Pen contorno = new Pen(Color.FromArgb(230, 184, 77), 2F))
                {
                    e.Graphics.DrawEllipse(contorno, emblema);
                }
                using (Font monograma = new Font("Segoe UI", 16.5F, FontStyle.Bold, GraphicsUnit.Point))
                using (Brush dorado = new SolidBrush(Color.FromArgb(230, 184, 77)))
                using (StringFormat centro = new StringFormat { Alignment = StringAlignment.Center, LineAlignment = StringAlignment.Center })
                {
                    e.Graphics.DrawString("JCT", monograma, dorado, emblema, centro);
                }
            }

            using (Brush dorado = new SolidBrush(Color.FromArgb(230, 184, 77)))
            {
                e.Graphics.FillRectangle(dorado, 40, 266, 54, 3);
            }
            using (Pen separador = new Pen(Color.FromArgb(226, 232, 240), 1F))
            {
                e.Graphics.DrawLine(separador, pnlFranja.Width - 1, 0, pnlFranja.Width - 1, pnlFranja.Height);
            }
        }



        private void btnIngresar_Paint(object sender, PaintEventArgs e)
        {
            Button boton = (Button)sender;
            if (boton.Width <= 1 || boton.Height <= 1) return;

            e.Graphics.SmoothingMode = SmoothingMode.AntiAlias;
            e.Graphics.Clear(boton.Parent != null ? boton.Parent.BackColor : Color.White);
            Rectangle rect = new Rectangle(0, 0, boton.Width - 1, boton.Height - 1);

            using (GraphicsPath ruta = CrearRutaRedondeada(rect, 7))
            using (SolidBrush fondo = new SolidBrush(boton.Enabled ? boton.BackColor : Color.FromArgb(148, 163, 184)))
            using (StringFormat formato = new StringFormat { Alignment = StringAlignment.Center, LineAlignment = StringAlignment.Center })
            using (Brush texto = new SolidBrush(boton.ForeColor))
            {
                e.Graphics.FillPath(fondo, ruta);
                e.Graphics.DrawString(boton.Text, boton.Font, texto, rect, formato);
            }
        }

        private void lblAviso_Paint(object sender, PaintEventArgs e)
        {
            if (!lblAviso.Visible || lblAviso.Width <= 1 || lblAviso.Height <= 1) return;
            using (Pen borde = new Pen(colorBordeAviso, 1F))
            {
                e.Graphics.DrawRectangle(borde, 0, 0, lblAviso.Width - 1, lblAviso.Height - 1);
            }
        }

        private static GraphicsPath CrearRutaRedondeada(Rectangle rect, int radio)
        {
            int diametro = radio * 2;
            GraphicsPath ruta = new GraphicsPath();
            ruta.AddArc(rect.Left, rect.Top, diametro, diametro, 180, 90);
            ruta.AddArc(rect.Right - diametro, rect.Top, diametro, diametro, 270, 90);
            ruta.AddArc(rect.Right - diametro, rect.Bottom - diametro, diametro, diametro, 0, 90);
            ruta.AddArc(rect.Left, rect.Bottom - diametro, diametro, diametro, 90, 90);
            ruta.CloseFigure();
            return ruta;
        }

        private void FormLogin_Shown(object sender, EventArgs e)
        {
            CentrarFormulario();
            if (string.IsNullOrWhiteSpace(txtUsuario.Text)) txtUsuario.Focus();
            else txtContrasena.Focus();
        }

        private async void FormLogin_Load(object sender, EventArgs e)
        {
            try
            {
                string nombre = await servicio.ObtenerInstitucionNombreAsync();
                if (!string.IsNullOrWhiteSpace(nombre)) lblInstitucion.Text = nombre;
            }
            catch (SqlException ex)
            {
                RegistroErrores.Registrar(ex);
            }
            catch (InvalidOperationException ex)
            {
                RegistroErrores.Registrar(ex);
            }
            // Despachar correos en segundo plano sin bloquear la UI ni propagar excepciones al usuario
            _ = Task.Run(() => servicio.DespacharCorreosAsync())
                    .ContinueWith(t =>
                    {
                        if (t.Exception != null)
                            RegistroErrores.Registrar(t.Exception.InnerException ?? t.Exception);
                    }, System.Threading.Tasks.TaskContinuationOptions.OnlyOnFaulted);
        }

        private async void btnIngresar_Click(object sender, EventArgs e)
        {
            if (validando) return;
            if (cboRol.Items.Count == 0 || cboRol.SelectedItem == null)
            {
                MostrarAviso("No hay roles disponibles para iniciar sesión.", Color.FromArgb(176, 100, 13));
                return;
            }
            validando = true;
            btnIngresar.Enabled = false;
            btnIngresar.Text = "Validando...";
            MostrarAviso("Validando credenciales...", Color.FromArgb(15, 80, 135));
            try
            {
                ResultadoLogin resultado = await servicio.AutenticarAsync(txtUsuario.Text.Trim(), txtContrasena.Text, cboRol.SelectedItem.ToString());
                if (resultado == null || resultado.Usuario == null)
                {
                    MostrarAviso(resultado == null ? "No se pudo validar el acceso." : resultado.Mensaje,
                        resultado != null && resultado.Bloqueado ? Color.FromArgb(176, 100, 13) : Color.FromArgb(180, 45, 45));
                    txtContrasena.Clear();
                    txtContrasena.Focus();
                    return;
                }

                UsuarioSesion usuario = resultado.Usuario;
                if (usuario.RequiereCambioPassword)
                {
                    MostrarAviso("Debes cambiar tu contraseña antes de continuar.", Color.FromArgb(176, 100, 13));
                    using (FormCambiarContrasena formularioCambio = new FormCambiarContrasena(servicio, usuario))
                    {
                        if (formularioCambio.ShowDialog(this) != DialogResult.OK)
                        {
                            MostrarAviso("El cambio de contraseña es obligatorio para ingresar.", Color.FromArgb(176, 100, 13));
                            return;
                        }
                    }
                    usuario.RequiereCambioPassword = false;
                }

                if (!await servicio.CompletarInicioSesionAsync(usuario))
                {
                    MostrarAviso("No se pudo crear una sesión segura. Inténtelo nuevamente.", Color.FromArgb(180, 45, 45));
                    return;
                }
                UsuarioAutenticado = usuario;
                GuardarUsuarioRecordado();
                MostrarAviso("Acceso autorizado.", Color.FromArgb(36, 128, 75));
                DialogResult = DialogResult.OK;
                Close();
            }
            catch (SqlException ex)
            {
                RegistroErrores.Registrar(ex);
                MostrarAviso("No se pudo conectar con el sistema académico. Inténtelo nuevamente.", Color.FromArgb(180, 45, 45));
            }
            catch (InvalidOperationException ex)
            {
                RegistroErrores.Registrar(ex);
                MostrarAviso("No se pudo iniciar sesión. Verifique la configuración del sistema.", Color.FromArgb(180, 45, 45));
            }
            finally
            {
                validando = false;
                if (!IsDisposed)
                {
                    btnIngresar.Enabled = true;
                    btnIngresar.Text = "Iniciar sesión";
                }
            }
        }

        private void checkBox1_CheckedChanged(object sender, EventArgs e)
        {
            txtContrasena.UseSystemPasswordChar = !checkBox1.Checked;
            btnMostrar.Text = checkBox1.Checked ? "Ocultar" : "Mostrar";
        }

        private void lnkRecuperar_LinkClicked(object sender, LinkLabelLinkClickedEventArgs e)
        {
            using (FormRecuperarAcceso formularioRecuperar = new FormRecuperarAcceso(servicio))
                formularioRecuperar.ShowDialog(this);
        }

        private void MostrarAviso(string mensaje, Color color)
        {
            lblAviso.Text = mensaje ?? string.Empty;
            lblAviso.Visible = !string.IsNullOrWhiteSpace(mensaje);
            if (color.R >= 150 && color.G >= 70 && color.G < 125)
            {
                lblAviso.ForeColor = Color.FromArgb(133, 77, 14);
                lblAviso.BackColor = Color.FromArgb(255, 251, 235);
                colorBordeAviso = Color.FromArgb(252, 211, 77);
            }
            else if (color.R >= 150 && color.G < 70)
            {
                lblAviso.ForeColor = Color.FromArgb(153, 27, 27);
                lblAviso.BackColor = Color.FromArgb(254, 242, 242);
                colorBordeAviso = Color.FromArgb(252, 165, 165);
            }
            else if (color.G >= 120 && color.R < 100)
            {
                lblAviso.ForeColor = Color.FromArgb(22, 101, 52);
                lblAviso.BackColor = Color.FromArgb(240, 253, 244);
                colorBordeAviso = Color.FromArgb(134, 239, 172);
            }
            else
            {
                lblAviso.ForeColor = Color.FromArgb(15, 76, 129);
                lblAviso.BackColor = Color.FromArgb(239, 246, 255);
                colorBordeAviso = Color.FromArgb(147, 197, 253);
            }
            lblAviso.Invalidate();
        }

        private string RutaPreferencias
        {
            get { return Path.Combine(Application.UserAppDataPath, "login.pref"); }
        }

        private void CargarUsuarioRecordado()
        {
            try
            {
                if (!File.Exists(RutaPreferencias)) return;
                string[] datos = File.ReadAllLines(RutaPreferencias, Encoding.UTF8);
                if (datos.Length < 2) return;
                txtUsuario.Text = datos[0].Length <= 20 ? datos[0] : string.Empty;
                int indice = cboRol.Items.IndexOf(datos[1]);
                if (indice >= 0) cboRol.SelectedIndex = indice;
                chkRecordarUsuario.Checked = true;
            }
            catch (IOException ex)
            {
                RegistroErrores.Registrar(ex);
            }
            catch (UnauthorizedAccessException ex)
            {
                RegistroErrores.Registrar(ex);
            }
        }

        private void GuardarUsuarioRecordado()
        {
            try
            {
                if (chkRecordarUsuario.Checked && cboRol.SelectedItem != null)
                {
                    Directory.CreateDirectory(Application.UserAppDataPath);
                    File.WriteAllLines(RutaPreferencias, new[] { txtUsuario.Text.Trim(), cboRol.SelectedItem.ToString() }, Encoding.UTF8);
                }
                else if (File.Exists(RutaPreferencias))
                {
                    File.Delete(RutaPreferencias);
                }
            }
            catch (IOException ex)
            {
                RegistroErrores.Registrar(ex);
            }
            catch (UnauthorizedAccessException ex)
            {
                RegistroErrores.Registrar(ex);
            }
        }

        protected override bool ProcessCmdKey(ref Message msg, Keys keyData)
        {
            if (keyData == Keys.Escape && !validando)
            {
                DialogResult = DialogResult.Cancel;
                Close();
                return true;
            }
            return base.ProcessCmdKey(ref msg, keyData);
        }

        private void txtUsuario_TextChanged(object sender, EventArgs e)
        {
        }
    }
}
using System;
using System.Drawing;
using System.Data.SqlClient;
using System.Windows.Forms;
using CapaNegocios;

namespace CapaPresentacion
{
    public sealed class FormRecuperarAcceso : Form
    {
        private readonly ServicioAcceso servicio;
        private readonly TabControl pestañas = new TabControl();
        private readonly TabPage tabPassword = new TabPage("Restablecer contraseña");
        private readonly TabPage tabUsuario = new TabPage("Recordar mi usuario");
        private readonly Label lblPaso = new Label();
        private readonly Label lblAvisoPassword = new Label();
        private readonly Label lblCuentaAtras = new Label();
        private readonly TextBox txtIdentificador = new TextBox();
        private readonly TextBox txtCodigo = new TextBox();
        private readonly TextBox txtCorreo = new TextBox();
        private readonly Button btnSolicitar = new Button();
        private readonly Button btnVerificar = new Button();
        private readonly Button btnReenviar = new Button();
        private readonly Button btnRecordar = new Button();
        private readonly Timer timer = new Timer();
        private readonly Label lblSoporte = new Label();
        private Guid? tokenId;
        private DateTime expiraUtc;
        private DateTime reenviarUtc;
        private int paso = 1;

        public FormRecuperarAcceso(ServicioAcceso servicio)
        {
            if (servicio == null) throw new ArgumentNullException(nameof(servicio));
            this.servicio = servicio;
            ConstruirInterfaz();
            Load += FormRecuperarAcceso_Load;
        }

        private void ConstruirInterfaz()
        {
            Text = "Recuperar acceso";
            StartPosition = FormStartPosition.CenterParent;
            FormBorderStyle = FormBorderStyle.FixedDialog;
            MaximizeBox = false;
            MinimizeBox = false;
            ClientSize = new Size(650, 555);
            BackColor = Color.White;
            Font = new Font("Segoe UI", 10F);
            pestañas.Location = new Point(22, 20);
            pestañas.Size = new Size(606, 395);
            pestañas.Controls.Add(tabPassword);
            pestañas.Controls.Add(tabUsuario);
            PrepararPasswordTab();
            PrepararUsuarioTab();
            lblSoporte.Location = new Point(32, 434);
            lblSoporte.Size = new Size(586, 95);
            lblSoporte.ForeColor = Color.FromArgb(82, 95, 110);
            lblSoporte.Text = "Cargando datos de soporte...";
            lblSoporte.AutoSize = false;
            lblSoporte.Font = new Font("Segoe UI", 9F);
            Controls.Add(pestañas);
            Controls.Add(lblSoporte);
            timer.Interval = 1000;
            timer.Tick += timer_Tick;
            timer.Start();
            FormClosed += delegate { timer.Stop(); timer.Dispose(); };
        }

        private void PrepararPasswordTab()
        {
            Label titulo = new Label { Text = "Restablece tu contraseña", Font = new Font("Segoe UI Semibold", 16F), ForeColor = Color.FromArgb(15, 42, 74), Location = new Point(26, 24), AutoSize = true };
            lblPaso.Text = "Paso 1 de 3 · Indica tu código institucional o correo registrado.";
            lblPaso.Location = new Point(28, 65);
            lblPaso.Size = new Size(540, 30);
            Label lblIdentificador = new Label { Text = "Código o correo", Location = new Point(28, 112), AutoSize = true, Tag = "lblIdentificador" };
            Panel pnlIdentificador = PrepararCampo(txtIdentificador, 28, 139, 530);
            txtIdentificador.MaxLength = 300;
            btnSolicitar.Text = "Solicitar código";
            EstilizarBoton(btnSolicitar, 28, 184, 220, 42);
            btnSolicitar.Click += btnSolicitar_Click;
            Label lblCodigo = new Label { Text = "Código de 6 dígitos", Location = new Point(28, 112), AutoSize = true, Visible = false };
            Panel pnlCodigo = PrepararCampo(txtCodigo, 28, 139, 530);
            txtCodigo.MaxLength = 6;
            pnlCodigo.Visible = false;
            pnlIdentificador.Tag = "txtIdentificador";
            pnlCodigo.Tag = "txtCodigo";
            btnVerificar.Text = "Verificar código";
            EstilizarBoton(btnVerificar, 28, 184, 220, 42);
            btnVerificar.Visible = false;
            btnVerificar.Click += btnVerificar_Click;
            btnReenviar.Text = "Reenviar código (60 s)";
            btnReenviar.Location = new Point(268, 184);
            btnReenviar.Size = new Size(190, 42);
            btnReenviar.Enabled = false;
            btnReenviar.Visible = false;
            btnReenviar.Click += btnReenviar_Click;
            lblCuentaAtras.Location = new Point(28, 240);
            lblCuentaAtras.Size = new Size(530, 28);
            lblCuentaAtras.ForeColor = Color.FromArgb(85, 96, 110);
            lblCuentaAtras.Visible = false;
            lblAvisoPassword.Location = new Point(28, 276);
            lblAvisoPassword.Size = new Size(530, 58);
            lblAvisoPassword.ForeColor = Color.FromArgb(15, 80, 135);
            ControlsForPasswordTab = new Control[] { titulo, lblPaso, lblIdentificador, pnlIdentificador, btnSolicitar, lblCodigo, pnlCodigo, btnVerificar, btnReenviar, lblCuentaAtras, lblAvisoPassword };
            foreach (Control control in ControlsForPasswordTab) tabPassword.Controls.Add(control);
            lblCodigo.Tag = "lblCodigo";
        }

        private Control[] ControlsForPasswordTab;

        private void PrepararUsuarioTab()
        {
            Label titulo = new Label { Text = "Recordar mi usuario", Font = new Font("Segoe UI Semibold", 16F), ForeColor = Color.FromArgb(15, 42, 74), Location = new Point(26, 24), AutoSize = true };
            Label ayuda = new Label { Text = "Ingresa el correo registrado en tu cuenta institucional.", Location = new Point(28, 68), Size = new Size(530, 32) };
            Label lblCorreo = new Label { Text = "Correo electrónico", Location = new Point(28, 122), AutoSize = true };
            Panel pnlCorreo = PrepararCampo(txtCorreo, 28, 149, 530);
            txtCorreo.MaxLength = 300;
            btnRecordar.Text = "Enviar recordatorio";
            EstilizarBoton(btnRecordar, 28, 198, 240, 42);
            btnRecordar.Click += btnRecordar_Click;
            tabUsuario.Controls.AddRange(new Control[] { titulo, ayuda, lblCorreo, pnlCorreo, btnRecordar });
        }

        private static Panel PrepararCampo(TextBox campo, int x, int y, int ancho)
        {
            Panel contenedor = new Panel
            {
                Location = new Point(x, y),
                Size = new Size(ancho, 40),
                Padding = new Padding(11, 5, 11, 5),
                BackColor = Color.White
            };
            campo.Dock = DockStyle.Fill;
            campo.Margin = Padding.Empty;
            campo.BorderStyle = BorderStyle.None;
            campo.Font = new Font("Segoe UI", 10.5F);
            campo.AutoSize = false;
            contenedor.Controls.Add(campo);
            contenedor.Paint += delegate(object sender, PaintEventArgs e)
            {
                Panel panel = (Panel)sender;
                using (Pen borde = new Pen(panel.ContainsFocus ? Color.FromArgb(18, 78, 140) : Color.FromArgb(203, 213, 225), 1F))
                    e.Graphics.DrawRectangle(borde, 0, 0, panel.Width - 1, panel.Height - 1);
            };
            campo.Enter += delegate { contenedor.Invalidate(); };
            campo.Leave += delegate { contenedor.Invalidate(); };
            return contenedor;
        }

        private static void EstilizarBoton(Button boton, int x, int y, int ancho, int alto)
        {
            boton.Location = new Point(x, y);
            boton.Size = new Size(ancho, alto);
            boton.BackColor = Color.FromArgb(15, 80, 135);
            boton.ForeColor = Color.White;
            boton.FlatStyle = FlatStyle.Flat;
            boton.FlatAppearance.BorderSize = 0;
            boton.Cursor = Cursors.Hand;
        }

        private async void btnSolicitar_Click(object sender, EventArgs e)
        {
            await SolicitarCodigoAsync();
        }

        private async void btnReenviar_Click(object sender, EventArgs e)
        {
            await SolicitarCodigoAsync();
        }

        private async System.Threading.Tasks.Task SolicitarCodigoAsync()
        {
            btnSolicitar.Enabled = false;
            btnReenviar.Enabled = false;
            try
            {
                tokenId = await servicio.SolicitarCodigoRecuperacionAsync(txtIdentificador.Text.Trim());
                lblAvisoPassword.Text = ServicioAcceso.MensajeConfirmacionRecuperacion;
                paso = 2;
                lblPaso.Text = "Paso 2 de 3 · Ingresa el código recibido. Si no llega, verifica tu correo o solicita uno nuevo.";
                btnSolicitar.Visible = false;
                foreach (Control control in tabPassword.Controls)
                {
                    if (control.Tag != null && ((string)control.Tag == "lblIdentificador" || (string)control.Tag == "txtIdentificador")) control.Visible = false;
                    if (control.Tag != null && (string)control.Tag == "lblCodigo") control.Visible = true;
                    if (control.Tag != null && (string)control.Tag == "txtCodigo") control.Visible = true;
                }
                btnVerificar.Visible = true;
                btnReenviar.Visible = true;
                lblCuentaAtras.Visible = true;
                expiraUtc = DateTime.UtcNow.AddMinutes(15);
                reenviarUtc = DateTime.UtcNow.AddSeconds(60);
                timer_Tick(this, EventArgs.Empty);
            }
            catch (SqlException ex)
            {
                RegistroErrores.Registrar(ex);
                lblAvisoPassword.Text = "No se pudo procesar la solicitud. Inténtelo nuevamente.";
            }
            catch (InvalidOperationException ex)
            {
                RegistroErrores.Registrar(ex);
                lblAvisoPassword.Text = "No se pudo procesar la solicitud. Inténtelo nuevamente.";
            }
            finally
            {
                btnSolicitar.Enabled = true;
                btnReenviar.Enabled = false;
            }
        }

        private async void btnVerificar_Click(object sender, EventArgs e)
        {
            btnVerificar.Enabled = false;
            try
            {
                bool verificado = await servicio.VerificarCodigoRecuperacionAsync(tokenId, txtCodigo.Text.Trim());
                if (!verificado)
                {
                    lblAvisoPassword.Text = "El código no es válido o venció. Solicita uno nuevo e inténtalo otra vez.";
                    return;
                }
                paso = 3;
                using (FormCambiarContrasena formulario = new FormCambiarContrasena(servicio, null, tokenId))
                {
                    if (formulario.ShowDialog(this) == DialogResult.OK)
                    {
                        lblAvisoPassword.Text = "La contraseña se actualizó. Ya puedes iniciar sesión.";
                        btnVerificar.Visible = false;
                        btnReenviar.Visible = false;
                    }
                }
            }
            catch (SqlException ex)
            {
                RegistroErrores.Registrar(ex);
                lblAvisoPassword.Text = "No se pudo validar el código. Inténtelo nuevamente.";
            }
            catch (InvalidOperationException ex)
            {
                RegistroErrores.Registrar(ex);
                lblAvisoPassword.Text = "No se pudo validar el código. Inténtelo nuevamente.";
            }
            finally
            {
                btnVerificar.Enabled = true;
            }
        }

        private async void btnRecordar_Click(object sender, EventArgs e)
        {
            btnRecordar.Enabled = false;
            try
            {
                string mensaje = await servicio.SolicitarRecordatorioUsuarioAsync(txtCorreo.Text.Trim());
                MessageBox.Show(this, mensaje, "Recuperar usuario", MessageBoxButtons.OK, MessageBoxIcon.Information);
            }
            catch (SqlException ex)
            {
                RegistroErrores.Registrar(ex);
                MessageBox.Show(this, "No se pudo procesar la solicitud. Inténtelo nuevamente.", "Recuperar usuario", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
            catch (InvalidOperationException ex)
            {
                RegistroErrores.Registrar(ex);
                MessageBox.Show(this, "No se pudo procesar la solicitud. Inténtelo nuevamente.", "Recuperar usuario", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
            finally
            {
                btnRecordar.Enabled = true;
            }
        }

        private async void FormRecuperarAcceso_Load(object sender, EventArgs e)
        {
            try
            {
                lblSoporte.Text = await servicio.ObtenerContactoSoporteAsync();
            }
            catch (SqlException ex)
            {
                RegistroErrores.Registrar(ex);
                lblSoporte.Text = "Si no tiene correo registrado, solicite al Administrador un restablecimiento temporal de contraseña.";
            }
            catch (InvalidOperationException ex)
            {
                RegistroErrores.Registrar(ex);
                lblSoporte.Text = "Si no tiene correo registrado, solicite al Administrador un restablecimiento temporal de contraseña.";
            }
        }

        private void timer_Tick(object sender, EventArgs e)
        {
            if (paso != 2) return;
            TimeSpan restante = expiraUtc - DateTime.UtcNow;
            if (restante < TimeSpan.Zero) restante = TimeSpan.Zero;
            TimeSpan cooldown = reenviarUtc - DateTime.UtcNow;
            btnReenviar.Enabled = cooldown <= TimeSpan.Zero;
            btnReenviar.Text = cooldown > TimeSpan.Zero
                ? "Reenviar código (" + Math.Ceiling(cooldown.TotalSeconds).ToString("0") + " s)"
                : "Reenviar código";
            lblCuentaAtras.Text = restante <= TimeSpan.Zero
                ? "El código venció. Solicita uno nuevo."
                : "Vigencia restante: " + restante.ToString(@"mm\:ss");
        }
    }
}

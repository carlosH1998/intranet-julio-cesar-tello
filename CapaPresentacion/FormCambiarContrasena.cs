using System;
using System.Drawing;
using System.Data.SqlClient;
using System.Windows.Forms;
using CapaEntidad;
using CapaNegocios;

namespace CapaPresentacion
{
    public sealed class FormCambiarContrasena : Form
    {
        private readonly ServicioAcceso servicio;
        private readonly UsuarioSesion usuario;
        private readonly Guid? tokenRecuperacion;
        private readonly TextBox txtNueva = new TextBox();
        private readonly TextBox txtConfirmar = new TextBox();
        private readonly CheckBox chkMostrar = new CheckBox();
        private readonly Label lblReglas = new Label();
        private readonly Label lblAviso = new Label();
        private readonly ProgressBar fortaleza = new ProgressBar();
        private readonly Button btnGuardar = new Button();
        private int longitudMinima = 10;

        public FormCambiarContrasena(ServicioAcceso servicio, UsuarioSesion usuario)
            : this(servicio, usuario, null)
        {
        }

        public FormCambiarContrasena(ServicioAcceso servicio, UsuarioSesion usuario, Guid? tokenRecuperacion)
        {
            if (servicio == null) throw new ArgumentNullException(nameof(servicio));
            this.servicio = servicio;
            this.usuario = usuario;
            this.tokenRecuperacion = tokenRecuperacion;
            ConstruirInterfaz();
            Load += FormCambiarContrasena_Load;
        }

        private void ConstruirInterfaz()
        {
            Text = "Cambiar contraseña";
            StartPosition = FormStartPosition.CenterParent;
            FormBorderStyle = FormBorderStyle.FixedDialog;
            MaximizeBox = false;
            MinimizeBox = false;
            ClientSize = new Size(500, 475);
            BackColor = Color.White;
            Font = new Font("Segoe UI", 10F);

            Label titulo = new Label { Text = "Crear una nueva contraseña", Font = new Font("Segoe UI Semibold", 18F), ForeColor = Color.FromArgb(15, 42, 74), AutoSize = true, Location = new Point(36, 28) };
            Label ayuda = new Label { Text = "Usa una contraseña segura que no hayas utilizado antes.", ForeColor = Color.FromArgb(90, 102, 116), AutoSize = true, Location = new Point(38, 72) };
            Label lblNueva = new Label { Text = "Nueva contraseña", AutoSize = true, Location = new Point(40, 120) };
            Label lblConfirmar = new Label { Text = "Confirmar contraseña", AutoSize = true, Location = new Point(40, 192) };
            Panel pnlNueva = PrepararCampo(txtNueva, 40, 146);
            Panel pnlConfirmar = PrepararCampo(txtConfirmar, 40, 218);
            chkMostrar.Text = "Mostrar contraseñas";
            chkMostrar.AutoSize = true;
            chkMostrar.Location = new Point(40, 258);
            chkMostrar.CheckedChanged += delegate { txtNueva.UseSystemPasswordChar = !chkMostrar.Checked; txtConfirmar.UseSystemPasswordChar = !chkMostrar.Checked; };
            fortaleza.Location = new Point(40, 296);
            fortaleza.Size = new Size(420, 13);
            fortaleza.Maximum = 5;
            lblReglas.Location = new Point(40, 318);
            lblReglas.Size = new Size(420, 48);
            lblReglas.ForeColor = Color.FromArgb(75, 86, 100);
            lblAviso.Location = new Point(40, 366);
            lblAviso.Size = new Size(420, 30);
            lblAviso.ForeColor = Color.FromArgb(180, 45, 45);
            btnGuardar.Text = "Guardar contraseña";
            btnGuardar.Location = new Point(40, 414);
            btnGuardar.Size = new Size(420, 40);
            btnGuardar.BackColor = Color.FromArgb(15, 80, 135);
            btnGuardar.ForeColor = Color.White;
            btnGuardar.FlatStyle = FlatStyle.Flat;
            btnGuardar.FlatAppearance.BorderSize = 0;
            btnGuardar.Click += btnGuardar_Click;
            txtNueva.TextChanged += txtNueva_TextChanged;
            txtConfirmar.TextChanged += txtNueva_TextChanged;
            Controls.AddRange(new Control[] { titulo, ayuda, lblNueva, lblConfirmar, pnlNueva, pnlConfirmar, chkMostrar, fortaleza, lblReglas, lblAviso, btnGuardar });
            AcceptButton = btnGuardar;
            CancelButton = CrearBotonCancelar();
            ActualizarFortaleza();
        }

        private Button CrearBotonCancelar()
        {
            Button cancelar = new Button { Text = "Cancelar", Visible = false, DialogResult = DialogResult.Cancel };
            Controls.Add(cancelar);
            return cancelar;
        }

        private static Panel PrepararCampo(TextBox campo, int x, int y)
        {
            Panel contenedor = new Panel
            {
                Location = new Point(x, y),
                Size = new Size(420, 40),
                Padding = new Padding(11, 5, 11, 5),
                BackColor = Color.White
            };
            campo.Dock = DockStyle.Fill;
            campo.Margin = Padding.Empty;
            campo.BorderStyle = BorderStyle.None;
            campo.Font = new Font("Segoe UI", 10.5F);
            campo.AutoSize = false;
            campo.UseSystemPasswordChar = true;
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

        private async void FormCambiarContrasena_Load(object sender, EventArgs e)
        {
            try
            {
                longitudMinima = await servicio.ObtenerLongitudMinimaPasswordAsync();
                ActualizarFortaleza();
            }
            catch (SqlException ex)
            {
                RegistroErrores.Registrar(ex);
                lblAviso.Text = "No se pudo leer la política de contraseña del instituto.";
            }
            catch (InvalidOperationException ex)
            {
                RegistroErrores.Registrar(ex);
                lblAviso.Text = "No se pudo leer la política de contraseña del instituto.";
            }
        }

        private void txtNueva_TextChanged(object sender, EventArgs e)
        {
            ActualizarFortaleza();
        }

        private void ActualizarFortaleza()
        {
            int reglas = 0;
            string password = txtNueva.Text;
            if (password.Length >= longitudMinima) reglas++;
            if (password.Length > 0 && Contiene(password, char.IsUpper)) reglas++;
            if (password.Length > 0 && Contiene(password, char.IsLower)) reglas++;
            if (password.Length > 0 && Contiene(password, char.IsDigit)) reglas++;
            if (password.Length > 0 && Contiene(password, c => !char.IsLetterOrDigit(c) && !char.IsWhiteSpace(c))) reglas++;
            fortaleza.Value = reglas;
            lblReglas.Text = (password.Length >= longitudMinima ? "✓" : "○") + " Longitud mínima: " + longitudMinima +
                "   " + (Contiene(password, char.IsUpper) ? "✓" : "○") + " mayúscula   " + (Contiene(password, char.IsLower) ? "✓" : "○") + " minúscula   " +
                (Contiene(password, char.IsDigit) ? "✓" : "○") + " número   " + (Contiene(password, c => !char.IsLetterOrDigit(c) && !char.IsWhiteSpace(c)) ? "✓" : "○") + " símbolo";
            if (txtConfirmar.TextLength > 0 && txtNueva.Text != txtConfirmar.Text)
                lblAviso.Text = "Las contraseñas no coinciden.";
            else
                lblAviso.Text = string.Empty;
        }

        private static bool Contiene(string texto, Func<char, bool> criterio)
        {
            foreach (char caracter in texto) if (criterio(caracter)) return true;
            return false;
        }

        private async void btnGuardar_Click(object sender, EventArgs e)
        {
            if (txtNueva.Text != txtConfirmar.Text)
            {
                lblAviso.Text = "Las contraseñas no coinciden.";
                return;
            }
            btnGuardar.Enabled = false;
            btnGuardar.Text = "Actualizando...";
            try
            {
                if (!await servicio.EsPasswordValidaAsync(txtNueva.Text))
                {
                    lblAviso.Text = "La contraseña debe cumplir todas las reglas indicadas.";
                    return;
                }
                bool actualizado = tokenRecuperacion.HasValue
                    ? await servicio.CambiarPasswordRecuperadoAsync(tokenRecuperacion.Value, txtNueva.Text)
                    : await servicio.CambiarPasswordObligatorioAsync(usuario, txtNueva.Text);
                if (!actualizado)
                {
                    lblAviso.Text = "No se pudo validar el cambio. Solicite un nuevo código o vuelva a iniciar sesión.";
                    return;
                }
                DialogResult = DialogResult.OK;
                Close();
            }
            catch (SqlException ex)
            {
                RegistroErrores.Registrar(ex);
                lblAviso.Text = "No se pudo actualizar la contraseña. Inténtelo nuevamente.";
            }
            catch (InvalidOperationException ex)
            {
                RegistroErrores.Registrar(ex);
                lblAviso.Text = "No se pudo actualizar la contraseña. Inténtelo nuevamente.";
            }
            finally
            {
                btnGuardar.Enabled = true;
                btnGuardar.Text = "Guardar contraseña";
            }
        }
    }
}

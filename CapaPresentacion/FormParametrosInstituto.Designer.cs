namespace CapaPresentacion
{
    partial class FormParametrosInstituto
    {
        private System.ComponentModel.IContainer components = null;

        protected override void Dispose(bool disposing)
        {
            if (disposing && components != null)
            {
                components.Dispose();
            }
            base.Dispose(disposing);
        }

        private void InitializeComponent()
        {
            this.components = new System.ComponentModel.Container();
            this.lblEncabezado = new System.Windows.Forms.Label();
            this.lblNombreInstituto = new System.Windows.Forms.Label();
            this.txtNombreInstituto = new System.Windows.Forms.TextBox();
            this.lblSubtitulo = new System.Windows.Forms.Label();
            this.txtSubtitulo = new System.Windows.Forms.TextBox();
            this.lblTituloReporte = new System.Windows.Forms.Label();
            this.txtTituloReporte = new System.Windows.Forms.TextBox();
            this.lblProgramaEstudio = new System.Windows.Forms.Label();
            this.txtProgramaEstudio = new System.Windows.Forms.TextBox();
            this.lblRutaLogo = new System.Windows.Forms.Label();
            this.txtRutaLogo = new System.Windows.Forms.TextBox();
            this.lblHorasSemanales = new System.Windows.Forms.Label();
            this.txtHorasSemanales = new System.Windows.Forms.TextBox();
            this.lblAula = new System.Windows.Forms.Label();
            this.txtAula = new System.Windows.Forms.TextBox();
            this.lblTurno = new System.Windows.Forms.Label();
            this.txtTurno = new System.Windows.Forms.TextBox();
            this.lblPeriodo = new System.Windows.Forms.Label();
            this.txtPeriodo = new System.Windows.Forms.TextBox();
            this.btnSeleccionarLogo = new System.Windows.Forms.Button();
            this.picLogo = new System.Windows.Forms.PictureBox();
            this.btnGuardar = new System.Windows.Forms.Button();
            this.btnCerrar = new System.Windows.Forms.Button();
            this.lblAviso = new System.Windows.Forms.Label();
            this.openFileDialogLogo = new System.Windows.Forms.OpenFileDialog();
            ((System.ComponentModel.ISupportInitialize)(this.picLogo)).BeginInit();
            this.SuspendLayout();
            // 
            // lblEncabezado
            // 
            this.lblEncabezado.AutoSize = true;
            this.lblEncabezado.Font = new System.Drawing.Font("Segoe UI", 16F, System.Drawing.FontStyle.Bold);
            this.lblEncabezado.Location = new System.Drawing.Point(28, 22);
            this.lblEncabezado.Name = "lblEncabezado";
            this.lblEncabezado.Size = new System.Drawing.Size(341, 30);
            this.lblEncabezado.TabIndex = 0;
            this.lblEncabezado.Text = "Parámetros del encabezado";
            // 
            // lblNombreInstituto
            // 
            this.lblNombreInstituto.AutoSize = true;
            this.lblNombreInstituto.Location = new System.Drawing.Point(32, 83);
            this.lblNombreInstituto.Name = "lblNombreInstituto";
            this.lblNombreInstituto.Size = new System.Drawing.Size(113, 15);
            this.lblNombreInstituto.TabIndex = 1;
            this.lblNombreInstituto.Text = "Nombre del instituto";
            // 
            // txtNombreInstituto
            // 
            this.txtNombreInstituto.Anchor = ((System.Windows.Forms.AnchorStyles)(((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Left) | System.Windows.Forms.AnchorStyles.Right)));
            this.txtNombreInstituto.Location = new System.Drawing.Point(35, 104);
            this.txtNombreInstituto.MaxLength = 180;
            this.txtNombreInstituto.Name = "txtNombreInstituto";
            this.txtNombreInstituto.Size = new System.Drawing.Size(688, 23);
            this.txtNombreInstituto.TabIndex = 2;
            // 
            // lblSubtitulo
            // 
            this.lblSubtitulo.AutoSize = true;
            this.lblSubtitulo.Location = new System.Drawing.Point(32, 145);
            this.lblSubtitulo.Name = "lblSubtitulo";
            this.lblSubtitulo.Size = new System.Drawing.Size(101, 15);
            this.lblSubtitulo.TabIndex = 3;
            this.lblSubtitulo.Text = "Subtítulo / nombre";
            // 
            // txtSubtitulo
            // 
            this.txtSubtitulo.Anchor = ((System.Windows.Forms.AnchorStyles)(((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Left) | System.Windows.Forms.AnchorStyles.Right)));
            this.txtSubtitulo.Location = new System.Drawing.Point(35, 166);
            this.txtSubtitulo.MaxLength = 180;
            this.txtSubtitulo.Name = "txtSubtitulo";
            this.txtSubtitulo.Size = new System.Drawing.Size(688, 23);
            this.txtSubtitulo.TabIndex = 4;
            // 
            // lblTituloReporte
            // 
            this.lblTituloReporte.AutoSize = true;
            this.lblTituloReporte.Location = new System.Drawing.Point(32, 207);
            this.lblTituloReporte.Name = "lblTituloReporte";
            this.lblTituloReporte.Size = new System.Drawing.Size(102, 15);
            this.lblTituloReporte.TabIndex = 5;
            this.lblTituloReporte.Text = "Título del reporte";
            // 
            // txtTituloReporte
            // 
            this.txtTituloReporte.Anchor = ((System.Windows.Forms.AnchorStyles)(((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Left) | System.Windows.Forms.AnchorStyles.Right)));
            this.txtTituloReporte.Location = new System.Drawing.Point(35, 228);
            this.txtTituloReporte.MaxLength = 180;
            this.txtTituloReporte.Name = "txtTituloReporte";
            this.txtTituloReporte.Size = new System.Drawing.Size(688, 23);
            this.txtTituloReporte.TabIndex = 6;
            // 
            // lblProgramaEstudio
            // 
            this.lblProgramaEstudio.AutoSize = true;
            this.lblProgramaEstudio.Location = new System.Drawing.Point(32, 269);
            this.lblProgramaEstudio.Name = "lblProgramaEstudio";
            this.lblProgramaEstudio.Size = new System.Drawing.Size(103, 15);
            this.lblProgramaEstudio.TabIndex = 22;
            this.lblProgramaEstudio.Text = "Programa de estudio";
            // 
            // txtProgramaEstudio
            // 
            this.txtProgramaEstudio.Anchor = ((System.Windows.Forms.AnchorStyles)(((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Left) | System.Windows.Forms.AnchorStyles.Right)));
            this.txtProgramaEstudio.Location = new System.Drawing.Point(35, 290);
            this.txtProgramaEstudio.MaxLength = 180;
            this.txtProgramaEstudio.Name = "txtProgramaEstudio";
            this.txtProgramaEstudio.Size = new System.Drawing.Size(688, 23);
            this.txtProgramaEstudio.TabIndex = 23;
            // 
            // lblRutaLogo
            // 
            this.lblRutaLogo.AutoSize = true;
            this.lblRutaLogo.Location = new System.Drawing.Point(32, 325);
            this.lblRutaLogo.Name = "lblRutaLogo";
            this.lblRutaLogo.Size = new System.Drawing.Size(123, 15);
            this.lblRutaLogo.TabIndex = 7;
            this.lblRutaLogo.Text = "Logotipo (opcional)";
            // 
            // txtRutaLogo
            // 
            this.txtRutaLogo.Anchor = ((System.Windows.Forms.AnchorStyles)(((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Left) | System.Windows.Forms.AnchorStyles.Right)));
            this.txtRutaLogo.Location = new System.Drawing.Point(35, 346);
            this.txtRutaLogo.Name = "txtRutaLogo";
            this.txtRutaLogo.ReadOnly = true;
            this.txtRutaLogo.Size = new System.Drawing.Size(504, 23);
            this.txtRutaLogo.TabIndex = 8;
            // 
            // lblHorasSemanales
            // 
            this.lblHorasSemanales.AutoSize = true;
            this.lblHorasSemanales.Location = new System.Drawing.Point(32, 390);
            this.lblHorasSemanales.Name = "lblHorasSemanales";
            this.lblHorasSemanales.Size = new System.Drawing.Size(98, 15);
            this.lblHorasSemanales.TabIndex = 14;
            this.lblHorasSemanales.Text = "Horas por semana";
            // 
            // txtHorasSemanales
            // 
            this.txtHorasSemanales.Location = new System.Drawing.Point(35, 411);
            this.txtHorasSemanales.MaxLength = 20;
            this.txtHorasSemanales.Name = "txtHorasSemanales";
            this.txtHorasSemanales.Size = new System.Drawing.Size(130, 23);
            this.txtHorasSemanales.TabIndex = 15;
            // 
            // lblAula
            // 
            this.lblAula.AutoSize = true;
            this.lblAula.Location = new System.Drawing.Point(188, 390);
            this.lblAula.Name = "lblAula";
            this.lblAula.Size = new System.Drawing.Size(31, 15);
            this.lblAula.TabIndex = 16;
            this.lblAula.Text = "Aula";
            // 
            // txtAula
            // 
            this.txtAula.Location = new System.Drawing.Point(191, 411);
            this.txtAula.MaxLength = 50;
            this.txtAula.Name = "txtAula";
            this.txtAula.Size = new System.Drawing.Size(150, 23);
            this.txtAula.TabIndex = 17;
            // 
            // lblTurno
            // 
            this.lblTurno.AutoSize = true;
            this.lblTurno.Location = new System.Drawing.Point(358, 390);
            this.lblTurno.Name = "lblTurno";
            this.lblTurno.Size = new System.Drawing.Size(39, 15);
            this.lblTurno.TabIndex = 18;
            this.lblTurno.Text = "Turno";
            // 
            // txtTurno
            // 
            this.txtTurno.Location = new System.Drawing.Point(361, 411);
            this.txtTurno.MaxLength = 40;
            this.txtTurno.Name = "txtTurno";
            this.txtTurno.Size = new System.Drawing.Size(150, 23);
            this.txtTurno.TabIndex = 19;
            // 
            // lblPeriodo
            // 
            this.lblPeriodo.AutoSize = true;
            this.lblPeriodo.Location = new System.Drawing.Point(528, 390);
            this.lblPeriodo.Name = "lblPeriodo";
            this.lblPeriodo.Size = new System.Drawing.Size(46, 15);
            this.lblPeriodo.TabIndex = 20;
            this.lblPeriodo.Text = "Periodo";
            // 
            // txtPeriodo
            // 
            this.txtPeriodo.Location = new System.Drawing.Point(531, 411);
            this.txtPeriodo.MaxLength = 30;
            this.txtPeriodo.Name = "txtPeriodo";
            this.txtPeriodo.Size = new System.Drawing.Size(192, 23);
            this.txtPeriodo.TabIndex = 21;
            // 
            // btnSeleccionarLogo
            // 
            this.btnSeleccionarLogo.Anchor = ((System.Windows.Forms.AnchorStyles)((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Right)));
            this.btnSeleccionarLogo.Location = new System.Drawing.Point(553, 342);
            this.btnSeleccionarLogo.Name = "btnSeleccionarLogo";
            this.btnSeleccionarLogo.Size = new System.Drawing.Size(170, 32);
            this.btnSeleccionarLogo.TabIndex = 9;
            this.btnSeleccionarLogo.Text = "Seleccionar imagen";
            this.btnSeleccionarLogo.UseVisualStyleBackColor = true;
            this.btnSeleccionarLogo.Click += new System.EventHandler(this.btnSeleccionarLogo_Click);
            // 
            // picLogo
            // 
            this.picLogo.BorderStyle = System.Windows.Forms.BorderStyle.FixedSingle;
            this.picLogo.Location = new System.Drawing.Point(35, 449);
            this.picLogo.Name = "picLogo";
            this.picLogo.Size = new System.Drawing.Size(120, 90);
            this.picLogo.SizeMode = System.Windows.Forms.PictureBoxSizeMode.Zoom;
            this.picLogo.TabIndex = 10;
            this.picLogo.TabStop = false;
            // 
            // btnGuardar
            // 
            this.btnGuardar.Anchor = ((System.Windows.Forms.AnchorStyles)((System.Windows.Forms.AnchorStyles.Bottom | System.Windows.Forms.AnchorStyles.Right)));
            this.btnGuardar.Location = new System.Drawing.Point(553, 535);
            this.btnGuardar.Name = "btnGuardar";
            this.btnGuardar.Size = new System.Drawing.Size(170, 36);
            this.btnGuardar.TabIndex = 11;
            this.btnGuardar.Text = "Guardar parámetros";
            this.btnGuardar.UseVisualStyleBackColor = true;
            this.btnGuardar.Click += new System.EventHandler(this.btnGuardar_Click);
            // 
            // btnCerrar
            // 
            this.btnCerrar.Anchor = ((System.Windows.Forms.AnchorStyles)((System.Windows.Forms.AnchorStyles.Bottom | System.Windows.Forms.AnchorStyles.Right)));
            this.btnCerrar.DialogResult = System.Windows.Forms.DialogResult.Cancel;
            this.btnCerrar.Location = new System.Drawing.Point(377, 535);
            this.btnCerrar.Name = "btnCerrar";
            this.btnCerrar.Size = new System.Drawing.Size(160, 36);
            this.btnCerrar.TabIndex = 12;
            this.btnCerrar.Text = "Cerrar";
            this.btnCerrar.UseVisualStyleBackColor = true;
            // 
            // lblAviso
            // 
            this.lblAviso.Anchor = ((System.Windows.Forms.AnchorStyles)(((System.Windows.Forms.AnchorStyles.Bottom | System.Windows.Forms.AnchorStyles.Left) | System.Windows.Forms.AnchorStyles.Right)));
            this.lblAviso.Location = new System.Drawing.Point(174, 455);
            this.lblAviso.Name = "lblAviso";
            this.lblAviso.Size = new System.Drawing.Size(549, 58);
            this.lblAviso.TabIndex = 13;
            this.lblAviso.TextAlign = System.Drawing.ContentAlignment.MiddleLeft;
            // 
            // openFileDialogLogo
            // 
            this.openFileDialogLogo.Filter = "Imágenes|*.png;*.jpg;*.jpeg;*.bmp|Todos los archivos|*.*";
            this.openFileDialogLogo.Title = "Seleccionar logotipo del instituto";
            // 
            // FormParametrosInstituto
            // 
            this.AcceptButton = this.btnGuardar;
            this.AutoScaleDimensions = new System.Drawing.SizeF(7F, 15F);
            this.AutoScaleMode = System.Windows.Forms.AutoScaleMode.Font;
            this.CancelButton = this.btnCerrar;
            this.ClientSize = new System.Drawing.Size(760, 600);
            this.Controls.Add(this.lblAviso);
            this.Controls.Add(this.btnCerrar);
            this.Controls.Add(this.btnGuardar);
            this.Controls.Add(this.picLogo);
            this.Controls.Add(this.btnSeleccionarLogo);
            this.Controls.Add(this.txtPeriodo);
            this.Controls.Add(this.lblPeriodo);
            this.Controls.Add(this.txtTurno);
            this.Controls.Add(this.lblTurno);
            this.Controls.Add(this.txtAula);
            this.Controls.Add(this.lblAula);
            this.Controls.Add(this.txtHorasSemanales);
            this.Controls.Add(this.lblHorasSemanales);
            this.Controls.Add(this.txtRutaLogo);
            this.Controls.Add(this.lblRutaLogo);
            this.Controls.Add(this.txtProgramaEstudio);
            this.Controls.Add(this.lblProgramaEstudio);
            this.Controls.Add(this.txtTituloReporte);
            this.Controls.Add(this.lblTituloReporte);
            this.Controls.Add(this.txtSubtitulo);
            this.Controls.Add(this.lblSubtitulo);
            this.Controls.Add(this.txtNombreInstituto);
            this.Controls.Add(this.lblNombreInstituto);
            this.Controls.Add(this.lblEncabezado);
            this.FormBorderStyle = System.Windows.Forms.FormBorderStyle.FixedDialog;
            this.MaximizeBox = false;
            this.MinimizeBox = false;
            this.Name = "FormParametrosInstituto";
            this.Text = "Parámetros del instituto";
            ((System.ComponentModel.ISupportInitialize)(this.picLogo)).EndInit();
            this.ResumeLayout(false);
            this.PerformLayout();
        }

        private System.Windows.Forms.Label lblEncabezado;
        private System.Windows.Forms.Label lblNombreInstituto;
        private System.Windows.Forms.TextBox txtNombreInstituto;
        private System.Windows.Forms.Label lblSubtitulo;
        private System.Windows.Forms.TextBox txtSubtitulo;
        private System.Windows.Forms.Label lblTituloReporte;
        private System.Windows.Forms.TextBox txtTituloReporte;
        private System.Windows.Forms.Label lblRutaLogo;
        private System.Windows.Forms.TextBox txtRutaLogo;
        private System.Windows.Forms.Label lblProgramaEstudio;
        private System.Windows.Forms.TextBox txtProgramaEstudio;
        private System.Windows.Forms.Label lblHorasSemanales;
        private System.Windows.Forms.TextBox txtHorasSemanales;
        private System.Windows.Forms.Label lblAula;
        private System.Windows.Forms.TextBox txtAula;
        private System.Windows.Forms.Label lblTurno;
        private System.Windows.Forms.TextBox txtTurno;
        private System.Windows.Forms.Label lblPeriodo;
        private System.Windows.Forms.TextBox txtPeriodo;
        private System.Windows.Forms.Button btnSeleccionarLogo;
        private System.Windows.Forms.PictureBox picLogo;
        private System.Windows.Forms.Button btnGuardar;
        private System.Windows.Forms.Button btnCerrar;
        private System.Windows.Forms.Label lblAviso;
        private System.Windows.Forms.OpenFileDialog openFileDialogLogo;
    }
}

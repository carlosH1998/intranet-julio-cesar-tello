namespace CapaPresentacion
{
    partial class FormReporteGeneral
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
            this.pnlEncabezado = new System.Windows.Forms.Panel();
            this.lblSubtituloInstituto = new System.Windows.Forms.Label();
            this.lblNombreInstituto = new System.Windows.Forms.Label();
            this.lblTitulo = new System.Windows.Forms.Label();
            this.dgvReporte = new System.Windows.Forms.DataGridView();
            this.colCodigoEstudiante = new System.Windows.Forms.DataGridViewTextBoxColumn();
            this.colNombreCompleto = new System.Windows.Forms.DataGridViewTextBoxColumn();
            this.colUnidadCodigo = new System.Windows.Forms.DataGridViewTextBoxColumn();
            this.colUnidad = new System.Windows.Forms.DataGridViewTextBoxColumn();
            this.colNotaFinal = new System.Windows.Forms.DataGridViewTextBoxColumn();
            this.colFaltas = new System.Windows.Forms.DataGridViewTextBoxColumn();
            this.colEstadoFinal = new System.Windows.Forms.DataGridViewTextBoxColumn();
            this.btnActualizar = new System.Windows.Forms.Button();
            this.btnExportarPdf = new System.Windows.Forms.Button();
            this.btnExportarExcel = new System.Windows.Forms.Button();
            this.lblAviso = new System.Windows.Forms.Label();
            this.lblUnidad = new System.Windows.Forms.Label();
            this.cmbUnidad = new System.Windows.Forms.ComboBox();
            this.pnlEncabezado.SuspendLayout();
            ((System.ComponentModel.ISupportInitialize)(this.dgvReporte)).BeginInit();
            this.SuspendLayout();
            // 
            // pnlEncabezado
            // 
            this.pnlEncabezado.Controls.Add(this.lblSubtituloInstituto);
            this.pnlEncabezado.Controls.Add(this.lblNombreInstituto);
            this.pnlEncabezado.Controls.Add(this.lblTitulo);
            this.pnlEncabezado.Dock = System.Windows.Forms.DockStyle.Top;
            this.pnlEncabezado.Location = new System.Drawing.Point(0, 0);
            this.pnlEncabezado.Name = "pnlEncabezado";
            this.pnlEncabezado.Size = new System.Drawing.Size(1100, 116);
            this.pnlEncabezado.TabIndex = 0;
            // 
            // lblSubtituloInstituto
            // 
            this.lblSubtituloInstituto.AutoSize = true;
            this.lblSubtituloInstituto.Location = new System.Drawing.Point(30, 43);
            this.lblSubtituloInstituto.Name = "lblSubtituloInstituto";
            this.lblSubtituloInstituto.Size = new System.Drawing.Size(0, 15);
            this.lblSubtituloInstituto.TabIndex = 2;
            // 
            // lblNombreInstituto
            // 
            this.lblNombreInstituto.AutoSize = true;
            this.lblNombreInstituto.Location = new System.Drawing.Point(30, 18);
            this.lblNombreInstituto.Name = "lblNombreInstituto";
            this.lblNombreInstituto.Size = new System.Drawing.Size(0, 15);
            this.lblNombreInstituto.TabIndex = 1;
            // 
            // lblTitulo
            // 
            this.lblTitulo.AutoSize = true;
            this.lblTitulo.Font = new System.Drawing.Font("Segoe UI", 17F, System.Drawing.FontStyle.Bold);
            this.lblTitulo.Location = new System.Drawing.Point(28, 68);
            this.lblTitulo.Name = "lblTitulo";
            this.lblTitulo.Size = new System.Drawing.Size(82, 31);
            this.lblTitulo.TabIndex = 0;
            this.lblTitulo.Text = "Reporte";
            // 
            // lblUnidad
            // 
            this.lblUnidad.AutoSize = true;
            this.lblUnidad.Location = new System.Drawing.Point(28, 132);
            this.lblUnidad.Name = "lblUnidad";
            this.lblUnidad.Size = new System.Drawing.Size(99, 15);
            this.lblUnidad.TabIndex = 6;
            this.lblUnidad.Text = "Unidad didáctica:";
            // 
            // cmbUnidad
            // 
            this.cmbUnidad.Anchor = ((System.Windows.Forms.AnchorStyles)(((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Left) | System.Windows.Forms.AnchorStyles.Right)));
            this.cmbUnidad.DropDownStyle = System.Windows.Forms.ComboBoxStyle.DropDownList;
            this.cmbUnidad.FormattingEnabled = true;
            this.cmbUnidad.Location = new System.Drawing.Point(135, 128);
            this.cmbUnidad.Name = "cmbUnidad";
            this.cmbUnidad.Size = new System.Drawing.Size(937, 23);
            this.cmbUnidad.TabIndex = 7;
            // 
            // dgvReporte
            // 
            this.dgvReporte.AllowUserToAddRows = false;
            this.dgvReporte.AllowUserToDeleteRows = false;
            this.dgvReporte.Anchor = ((System.Windows.Forms.AnchorStyles)((((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Bottom) | System.Windows.Forms.AnchorStyles.Left) | System.Windows.Forms.AnchorStyles.Right)));
            this.dgvReporte.AutoGenerateColumns = false;
            this.dgvReporte.ColumnHeadersHeightSizeMode = System.Windows.Forms.DataGridViewColumnHeadersHeightSizeMode.AutoSize;
            this.dgvReporte.Columns.AddRange(new System.Windows.Forms.DataGridViewColumn[] {
            this.colCodigoEstudiante,
            this.colNombreCompleto,
            this.colUnidadCodigo,
            this.colUnidad,
            this.colNotaFinal,
            this.colFaltas,
            this.colEstadoFinal});
            this.dgvReporte.Location = new System.Drawing.Point(28, 166);
            this.dgvReporte.MultiSelect = false;
            this.dgvReporte.Name = "dgvReporte";
            this.dgvReporte.ReadOnly = true;
            this.dgvReporte.SelectionMode = System.Windows.Forms.DataGridViewSelectionMode.FullRowSelect;
            this.dgvReporte.Size = new System.Drawing.Size(1044, 396);
            this.dgvReporte.TabIndex = 1;
            // 
            // colCodigoEstudiante
            // 
            this.colCodigoEstudiante.DataPropertyName = "CodigoEstudiante";
            this.colCodigoEstudiante.HeaderText = "Código";
            this.colCodigoEstudiante.Name = "colCodigoEstudiante";
            this.colCodigoEstudiante.ReadOnly = true;
            // 
            // colNombreCompleto
            // 
            this.colNombreCompleto.DataPropertyName = "NombreCompleto";
            this.colNombreCompleto.HeaderText = "Estudiante";
            this.colNombreCompleto.Name = "colNombreCompleto";
            this.colNombreCompleto.ReadOnly = true;
            // 
            // colUnidadCodigo
            // 
            this.colUnidadCodigo.DataPropertyName = "UnidadCodigo";
            this.colUnidadCodigo.HeaderText = "Código unidad";
            this.colUnidadCodigo.Name = "colUnidadCodigo";
            this.colUnidadCodigo.ReadOnly = true;
            // 
            // colUnidad
            // 
            this.colUnidad.DataPropertyName = "Unidad";
            this.colUnidad.HeaderText = "Unidad didáctica";
            this.colUnidad.Name = "colUnidad";
            this.colUnidad.ReadOnly = true;
            // 
            // colNotaFinal
            // 
            this.colNotaFinal.DataPropertyName = "NotaFinal";
            this.colNotaFinal.HeaderText = "Nota final";
            this.colNotaFinal.Name = "colNotaFinal";
            this.colNotaFinal.ReadOnly = true;
            // 
            // colFaltas
            // 
            this.colFaltas.DataPropertyName = "Faltas";
            this.colFaltas.HeaderText = "Faltas";
            this.colFaltas.Name = "colFaltas";
            this.colFaltas.ReadOnly = true;
            // 
            // colEstadoFinal
            // 
            this.colEstadoFinal.DataPropertyName = "EstadoFinal";
            this.colEstadoFinal.HeaderText = "Estado";
            this.colEstadoFinal.Name = "colEstadoFinal";
            this.colEstadoFinal.ReadOnly = true;
            // 
            // btnActualizar
            // 
            this.btnActualizar.Anchor = ((System.Windows.Forms.AnchorStyles)((System.Windows.Forms.AnchorStyles.Bottom | System.Windows.Forms.AnchorStyles.Right)));
            this.btnActualizar.Location = new System.Drawing.Point(550, 595);
            this.btnActualizar.Name = "btnActualizar";
            this.btnActualizar.Size = new System.Drawing.Size(145, 36);
            this.btnActualizar.TabIndex = 2;
            this.btnActualizar.Text = "Actualizar";
            this.btnActualizar.UseVisualStyleBackColor = true;
            this.btnActualizar.Click += new System.EventHandler(this.btnActualizar_Click);
            // 
            // btnExportarPdf
            // 
            this.btnExportarPdf.Anchor = ((System.Windows.Forms.AnchorStyles)((System.Windows.Forms.AnchorStyles.Bottom | System.Windows.Forms.AnchorStyles.Right)));
            this.btnExportarPdf.Enabled = false;
            this.btnExportarPdf.Location = new System.Drawing.Point(710, 595);
            this.btnExportarPdf.Name = "btnExportarPdf";
            this.btnExportarPdf.Size = new System.Drawing.Size(170, 36);
            this.btnExportarPdf.TabIndex = 3;
            this.btnExportarPdf.Text = "Exportar a PDF";
            this.btnExportarPdf.UseVisualStyleBackColor = true;
            this.btnExportarPdf.Click += new System.EventHandler(this.btnExportarPdf_Click);
            // 
            // btnExportarExcel
            // 
            this.btnExportarExcel.Anchor = ((System.Windows.Forms.AnchorStyles)((System.Windows.Forms.AnchorStyles.Bottom | System.Windows.Forms.AnchorStyles.Right)));
            this.btnExportarExcel.Enabled = false;
            this.btnExportarExcel.Location = new System.Drawing.Point(895, 595);
            this.btnExportarExcel.Name = "btnExportarExcel";
            this.btnExportarExcel.Size = new System.Drawing.Size(177, 36);
            this.btnExportarExcel.TabIndex = 4;
            this.btnExportarExcel.Text = "Exportar a Excel";
            this.btnExportarExcel.UseVisualStyleBackColor = true;
            this.btnExportarExcel.Click += new System.EventHandler(this.btnExportarExcel_Click);
            // 
            // lblAviso
            // 
            this.lblAviso.Anchor = ((System.Windows.Forms.AnchorStyles)(((System.Windows.Forms.AnchorStyles.Bottom | System.Windows.Forms.AnchorStyles.Left) | System.Windows.Forms.AnchorStyles.Right)));
            this.lblAviso.Location = new System.Drawing.Point(28, 580);
            this.lblAviso.Name = "lblAviso";
            this.lblAviso.Size = new System.Drawing.Size(500, 60);
            this.lblAviso.TabIndex = 5;
            this.lblAviso.TextAlign = System.Drawing.ContentAlignment.MiddleLeft;
            // 
            // FormReporteGeneral
            // 
            this.AutoScaleDimensions = new System.Drawing.SizeF(7F, 15F);
            this.AutoScaleMode = System.Windows.Forms.AutoScaleMode.Font;
            this.ClientSize = new System.Drawing.Size(1100, 660);
            this.Controls.Add(this.lblAviso);
            this.Controls.Add(this.btnExportarExcel);
            this.Controls.Add(this.btnExportarPdf);
            this.Controls.Add(this.btnActualizar);
            this.Controls.Add(this.dgvReporte);
            this.Controls.Add(this.cmbUnidad);
            this.Controls.Add(this.lblUnidad);
            this.Controls.Add(this.pnlEncabezado);
            this.MinimumSize = new System.Drawing.Size(900, 600);
            this.Name = "FormReporteGeneral";
            this.Text = "Reporte";
            this.pnlEncabezado.ResumeLayout(false);
            this.pnlEncabezado.PerformLayout();
            ((System.ComponentModel.ISupportInitialize)(this.dgvReporte)).EndInit();
            this.ResumeLayout(false);
        }

        private System.Windows.Forms.Panel pnlEncabezado;
        private System.Windows.Forms.Label lblSubtituloInstituto;
        private System.Windows.Forms.Label lblNombreInstituto;
        private System.Windows.Forms.Label lblTitulo;
        private System.Windows.Forms.DataGridView dgvReporte;
        private System.Windows.Forms.Label lblUnidad;
        private System.Windows.Forms.ComboBox cmbUnidad;
        private System.Windows.Forms.DataGridViewTextBoxColumn colCodigoEstudiante;
        private System.Windows.Forms.DataGridViewTextBoxColumn colNombreCompleto;
        private System.Windows.Forms.DataGridViewTextBoxColumn colUnidadCodigo;
        private System.Windows.Forms.DataGridViewTextBoxColumn colUnidad;
        private System.Windows.Forms.DataGridViewTextBoxColumn colNotaFinal;
        private System.Windows.Forms.DataGridViewTextBoxColumn colFaltas;
        private System.Windows.Forms.DataGridViewTextBoxColumn colEstadoFinal;
        private System.Windows.Forms.Button btnActualizar;
        private System.Windows.Forms.Button btnExportarPdf;
        private System.Windows.Forms.Button btnExportarExcel;
        private System.Windows.Forms.Label lblAviso;
    }
}

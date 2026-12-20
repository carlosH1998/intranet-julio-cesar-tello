namespace CapaEntidad
{
    public class RegistroEvaluacion
    {
        public string CodigoUnidad { get; set; }
        public string Unidad { get; set; }
        public string Periodo { get; set; }
        public string Seccion { get; set; }
        public string Docente { get; set; }
        public string CodigoEstudiante { get; set; }
        public string NombreCompleto { get; set; }
        public string IndicadoresLogro { get; set; }
        public decimal? NotaFinal { get; set; }
        public int Faltas { get; set; }
        public string EstadoFinal { get; set; }
        public string AsistenciaDetalle { get; set; }
        public decimal? PorcentajeInasistencia { get; set; }
        public decimal? Promedio { get; set; }
        public string ProgramaEstudio { get; set; }
        public string ModuloCodigo { get; set; }
        public string ModuloNombre { get; set; }
        public int? Semestre { get; set; }
        public int? Creditos { get; set; }
        public int? HorasTotales { get; set; }
    }
}

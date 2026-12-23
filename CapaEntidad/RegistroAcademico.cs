using System;

namespace CapaEntidad
{
    public class ComponenteEvaluacion
    {
        public string Indicador { get; set; }
        public decimal PonderacionIndicador { get; set; }
        public string Evaluacion { get; set; }
        public decimal PonderacionEvaluacion { get; set; }
        public bool EsObligatoria { get; set; }
        public DateTime? FechaPrevista { get; set; }
    }

    public class NotaParaRegistro
    {
        public Guid MatriculaId { get; set; }
        public Guid EvaluacionId { get; set; }
        public decimal Valor { get; set; }
    }

    public class AsistenciaParaRegistro
    {
        public Guid MatriculaId { get; set; }
        public string Estado { get; set; }
    }
}

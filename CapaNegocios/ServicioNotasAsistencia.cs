using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using CapaDatos;
using CapaEntidad;

namespace CapaNegocios
{
    public class ServicioNotasAsistencia
    {
        private static readonly HashSet<string> EstadosAsistencia = new HashSet<string>(StringComparer.Ordinal)
        {
            "Presente", "Falta", "Tardanza"
        };

        private readonly RegistroNotasAsistenciaDatos datos = new RegistroNotasAsistenciaDatos();

        public DataTable ObtenerSecciones(Guid usuarioId)
        {
            RequerirUsuario(usuarioId);
            return Ejecutar(() => datos.ObtenerSecciones(usuarioId));
        }

        public string ObtenerEstadoRegistro(Guid seccionId, Guid usuarioId)
        {
            RequerirId(seccionId);
            RequerirUsuario(usuarioId);
            return Ejecutar(() => datos.ObtenerEstadoRegistro(seccionId, usuarioId));
        }

        public DataTable ObtenerLibroNotas(Guid seccionId, Guid usuarioId)
        {
            RequerirId(seccionId);
            RequerirUsuario(usuarioId);
            return Ejecutar(() => datos.ObtenerLibroNotas(seccionId, usuarioId));
        }

        public void CrearPlan(Guid seccionId, Guid usuarioId, IList<ComponenteEvaluacion> componentes)
        {
            RequerirId(seccionId);
            RequerirUsuario(usuarioId);
            Requerir(componentes != null && componentes.Count > 0 && componentes.Count <= 255, "Agrega entre 1 y 255 evaluaciones al plan.");
            foreach (ComponenteEvaluacion item in componentes)
            {
                Requerir(item != null, "El plan contiene una fila vacía.");
                item.Indicador = Texto(item.Indicador, "Cada evaluación debe pertenecer a un indicador de logro.", 100);
                item.Evaluacion = Texto(item.Evaluacion, "El nombre de cada evaluación es obligatorio.", 100);
                ValidarPonderacion(item.PonderacionIndicador, "La ponderación del indicador debe estar entre 0.01 y 100.00.");
                ValidarPonderacion(item.PonderacionEvaluacion, "La ponderación de la evaluación debe estar entre 0.01 y 100.00.");
            }

            List<IGrouping<string, ComponenteEvaluacion>> indicadores = componentes.GroupBy(c => c.Indicador, StringComparer.OrdinalIgnoreCase).ToList();
            Requerir(indicadores.Count <= 255, "El plan admite hasta 255 indicadores de logro.");
            decimal totalIndicadores = 0;
            foreach (IGrouping<string, ComponenteEvaluacion> indicador in indicadores)
            {
                List<ComponenteEvaluacion> evaluaciones = indicador.ToList();
                decimal ponderacionIndicador = evaluaciones[0].PonderacionIndicador;
                Requerir(evaluaciones.All(e => e.PonderacionIndicador == ponderacionIndicador), "Todas las filas del mismo indicador deben usar la misma ponderación.");
                Requerir(evaluaciones.Sum(e => e.PonderacionEvaluacion) == 100.00m, "Las evaluaciones de cada indicador deben sumar exactamente 100.00 %.");
                totalIndicadores += ponderacionIndicador;
            }
            Requerir(totalIndicadores == 100.00m, "Las ponderaciones de los indicadores deben sumar exactamente 100.00 %.");
            Ejecutar(() => datos.CrearPlan(seccionId, usuarioId, componentes));
        }

        public void ActivarPlanExistente(Guid seccionId,Guid usuarioId)
        {
            RequerirId(seccionId);RequerirUsuario(usuarioId);Ejecutar(()=>datos.ActivarPlanExistente(seccionId,usuarioId));
        }

        public void GuardarNotas(Guid seccionId, Guid usuarioId, IList<NotaParaRegistro> notas)
        {
            RequerirId(seccionId);
            RequerirUsuario(usuarioId);
            Requerir(notas != null && notas.Count > 0, "Ingresa al menos una nota para guardar.");
            HashSet<string> claves = new HashSet<string>(StringComparer.Ordinal);
            foreach (NotaParaRegistro nota in notas)
            {
                Requerir(nota != null && nota.MatriculaId != Guid.Empty && nota.EvaluacionId != Guid.Empty, "Hay una nota con una matrícula o evaluación no válida.");
                Requerir(nota.Valor >= 0m && nota.Valor <= 20m && nota.Valor == decimal.Round(nota.Valor, 2), "Las notas deben estar entre 0.00 y 20.00 y admitir como máximo dos decimales.");
                Requerir(claves.Add(nota.MatriculaId.ToString("N") + nota.EvaluacionId.ToString("N")), "La lista contiene una nota duplicada.");
            }
            Ejecutar(() => datos.GuardarNotas(seccionId, usuarioId, notas));
        }

        public DataTable ObtenerSesiones(Guid seccionId, Guid usuarioId)
        {
            RequerirId(seccionId);
            RequerirUsuario(usuarioId);
            return Ejecutar(() => datos.ObtenerSesiones(seccionId, usuarioId));
        }

        public Guid CrearSesion(Guid seccionId, Guid usuarioId, DateTime fecha, int horas, string tema)
        {
            RequerirId(seccionId);
            RequerirUsuario(usuarioId);
            Requerir(fecha != DateTime.MinValue, "Indica la fecha de la sesión.");
            Requerir(horas >= 1 && horas <= byte.MaxValue, "Las horas académicas deben estar entre 1 y 255.");
            tema = Limitar(tema, 200, "El tema admite hasta 200 caracteres.");
            return Ejecutar(() => datos.CrearSesion(seccionId, usuarioId, fecha.Date, (byte)horas, tema));
        }

        public DataTable ObtenerListaAsistencia(Guid sesionId, Guid usuarioId)
        {
            RequerirId(sesionId);
            RequerirUsuario(usuarioId);
            return Ejecutar(() => datos.ObtenerListaAsistencia(sesionId, usuarioId));
        }

        public void GuardarAsistencia(Guid sesionId, Guid usuarioId, IList<AsistenciaParaRegistro> asistencias)
        {
            RequerirId(sesionId);
            RequerirUsuario(usuarioId);
            Requerir(asistencias != null && asistencias.Count > 0, "La lista no contiene matrículas vigentes.");
            HashSet<Guid> matriculas = new HashSet<Guid>();
            foreach (AsistenciaParaRegistro asistencia in asistencias)
            {
                Requerir(asistencia != null && asistencia.MatriculaId != Guid.Empty, "Hay una matrícula no válida en la lista.");
                Requerir(EstadosAsistencia.Contains(asistencia.Estado), "Selecciona Presente, Falta o Tardanza. La justificación de una inasistencia debe aprobarse mediante el trámite institucional.");
                Requerir(matriculas.Add(asistencia.MatriculaId), "La lista contiene una matrícula duplicada.");
            }
            Ejecutar(() => datos.GuardarAsistencia(sesionId, usuarioId, asistencias));
        }

        public void CerrarPase(Guid sesionId, Guid usuarioId)
        {
            RequerirId(sesionId);
            RequerirUsuario(usuarioId);
            Ejecutar(() => datos.CerrarPase(sesionId, usuarioId));
        }

        private static void ValidarPonderacion(decimal valor, string mensaje)
        {
            Requerir(valor > 0m && valor <= 100m && valor == decimal.Round(valor, 2), mensaje);
        }

        private static string Texto(string valor, string mensaje, int maximo)
        {
            Requerir(!string.IsNullOrWhiteSpace(valor), mensaje);
            string texto = valor.Trim();
            Requerir(texto.Length <= maximo, "El texto excede el máximo de " + maximo + " caracteres.");
            return texto;
        }

        private static string Limitar(string valor, int maximo, string mensaje)
        {
            string texto = (valor ?? string.Empty).Trim();
            Requerir(texto.Length <= maximo, mensaje);
            return texto;
        }

        private static void Requerir(bool condicion, string mensaje)
        {
            if (!condicion) throw new ArgumentException(mensaje);
        }

        private static void RequerirId(Guid id)
        {
            Requerir(id != Guid.Empty, "Selecciona un registro válido.");
        }

        private static void RequerirUsuario(Guid usuarioId)
        {
            RequerirId(usuarioId);
        }

        private static T Ejecutar<T>(Func<T> accion)
        {
            try { return accion(); }
            catch (SqlException ex) { throw ErrorSql(ex); }
        }

        private static void Ejecutar(Action accion)
        {
            try { accion(); }
            catch (SqlException ex) { throw ErrorSql(ex); }
        }

        private static Exception ErrorSql(SqlException ex)
        {
            foreach (SqlError error in ex.Errors)
            {
                if (error.Number >= 50000 || error.Number == 2601 || error.Number == 2627 || error.Number == 547 || error.Number == 2628 || error.Number == 8152)
                    return new InvalidOperationException(error.Message, ex);
            }
            return ex;
        }
    }
}

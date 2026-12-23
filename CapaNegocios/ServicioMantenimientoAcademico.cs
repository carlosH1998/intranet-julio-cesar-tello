using System;
using System.Collections.Generic;
using System.Data.SqlClient;
using CapaDatos;
using CapaEntidad;

namespace CapaNegocios
{
    public class ServicioMantenimientoAcademico
    {
        private readonly MantenimientoAcademicoDatos datos = new MantenimientoAcademicoDatos();

        public IList<ProgramaAcademico> ObtenerProgramas() { return Ejecutar(() => datos.ObtenerProgramas()); }
        public void GuardarPrograma(ProgramaAcademico item)
        {
            Requerir(item != null, "Completa los datos del programa.");
            item.Codigo = Texto(item.Codigo, "El código del programa es obligatorio.", 20);
            item.Nombre = Texto(item.Nombre, "El nombre del programa es obligatorio.", 150);
            if (item.Id == Guid.Empty) item.Id = Guid.NewGuid();
            Ejecutar(() => datos.GuardarPrograma(item));
        }
        public void DesactivarPrograma(Guid id) { RequerirId(id); Ejecutar(() => datos.DesactivarPrograma(id)); }
        public void ActivarPrograma(Guid id) { RequerirId(id); Ejecutar(() => datos.ActivarPrograma(id)); }

        public IList<ModuloAcademico> ObtenerModulosActivos() { return Ejecutar(() => datos.ObtenerModulosActivos()); }
        public IList<CursoAcademico> ObtenerCursos() { return Ejecutar(() => datos.ObtenerCursos()); }
        public void GuardarCurso(CursoAcademico item)
        {
            Requerir(item != null, "Completa los datos de la unidad didáctica."); RequerirId(item.ModuloFormativoId);
            item.Codigo = Texto(item.Codigo, "El código de la unidad es obligatorio.", 20); item.Nombre = Texto(item.Nombre, "El nombre de la unidad es obligatorio.", 150);
            Requerir(item.Ciclo == null || item.Ciclo.Value > 0, "El ciclo debe ser mayor que cero."); Requerir(item.Creditos > 0, "Los créditos deben ser mayores que cero."); Requerir(item.HorasTotales > 0, "Las horas totales deben ser mayores que cero.");
            if (item.Id == Guid.Empty) item.Id = Guid.NewGuid(); Ejecutar(() => datos.GuardarCurso(item));
        }
        public void DesactivarCurso(Guid id) { RequerirId(id); Ejecutar(() => datos.DesactivarCurso(id)); }
        public void ActivarCurso(Guid id) { RequerirId(id); Ejecutar(() => datos.ActivarCurso(id)); }

        public IList<EstudianteAcademico> ObtenerEstudiantes() { return Ejecutar(() => datos.ObtenerEstudiantes()); }
        public IList<ProgramaAcademico> ObtenerProgramasActivos()
        {
            IList<ProgramaAcademico> todos = ObtenerProgramas(); List<ProgramaAcademico> activos = new List<ProgramaAcademico>(); foreach (ProgramaAcademico p in todos) if (p.EstaActivo) activos.Add(p); return activos;
        }
        public void GuardarEstudiante(EstudianteAcademico item)
        {
            Requerir(item != null && item.Persona != null, "Completa los datos del estudiante."); RequerirId(item.ProgramaId);
            ValidarPersona(item.Persona); item.CodigoEstudiante = Texto(item.CodigoEstudiante, "El código del estudiante es obligatorio.", 20);
            Requerir(item.FechaIngreso != DateTime.MinValue, "Indica la fecha de ingreso.");
            Ejecutar(() => datos.GuardarEstudiante(item));
        }
        public void DesactivarEstudiante(Guid id, Guid personaId) { RequerirId(id); RequerirId(personaId); Ejecutar(() => datos.DesactivarEstudiante(id, personaId)); }
        public void ActivarEstudiante(Guid id, Guid personaId) { RequerirId(id); RequerirId(personaId); Ejecutar(() => datos.ActivarEstudiante(id, personaId)); }

        public IList<DocenteAcademico> ObtenerDocentes() { return Ejecutar(() => datos.ObtenerDocentes()); }
        public void GuardarDocente(DocenteAcademico item)
        {
            Requerir(item != null && item.Persona != null, "Completa los datos del docente."); ValidarPersona(item.Persona);
            item.Especialidad = Limitar(item.Especialidad, 100, "La especialidad admite hasta 100 caracteres.");
            Ejecutar(() => datos.GuardarDocente(item));
        }
        public void DesactivarDocente(Guid id, Guid personaId) { RequerirId(id); RequerirId(personaId); Ejecutar(() => datos.DesactivarDocente(id, personaId)); }
        public void ActivarDocente(Guid id, Guid personaId) { RequerirId(id); RequerirId(personaId); Ejecutar(() => datos.ActivarDocente(id, personaId)); }

        public IList<EstudianteAcademico> ObtenerEstudiantesActivos() { return Ejecutar(() => datos.ObtenerEstudiantesActivos()); }
        public IList<SeccionAcademica> ObtenerSeccionesActivas() { return Ejecutar(() => datos.ObtenerSeccionesActivas()); }
        public IList<MatriculaAcademica> ObtenerMatriculas() { return Ejecutar(() => datos.ObtenerMatriculas()); }
        public void Matricular(Guid estudianteId, Guid seccionId) { Matricular(estudianteId,new List<Guid>{seccionId}); }
        public void Matricular(Guid estudianteId, IList<Guid> seccionIds)
        {
            RequerirId(estudianteId); ValidarSeleccionSecciones(seccionIds); Ejecutar(() => datos.CrearMatriculas(estudianteId,seccionIds));
        }
        public void RetirarMatricula(Guid matriculaId, Guid actorId, DateTime fechaEfectiva, string motivo)
        {
            RequerirId(matriculaId); RequerirActor(actorId); Requerir(fechaEfectiva != DateTime.MinValue, "Indica la fecha efectiva del retiro."); motivo = Texto(motivo, "Indica el motivo del retiro.", 300);
            Ejecutar(() => datos.RetirarMatricula(matriculaId, actorId, fechaEfectiva, motivo));
        }

        public IList<DocenteAcademico> ObtenerDocentesActivos() { return Ejecutar(() => datos.ObtenerDocentesActivos()); }
        public IList<AsignacionDocenteAcademica> ObtenerAsignaciones() { return Ejecutar(() => datos.ObtenerAsignaciones()); }
        public void AsignarDocente(Guid seccionId, Guid docenteId, DateTime fechaInicio, string motivo, Guid actorId) { AsignarDocente(new List<Guid>{seccionId},docenteId,fechaInicio,motivo,actorId); }
        public void AsignarDocente(IList<Guid> seccionIds, Guid docenteId, DateTime fechaInicio, string motivo, Guid actorId)
        {
            ValidarSeleccionSecciones(seccionIds); RequerirId(docenteId); RequerirActor(actorId); Requerir(fechaInicio != DateTime.MinValue, "Indica la fecha de inicio."); motivo = Limitar(motivo, 200, "El motivo admite hasta 200 caracteres.");
            Ejecutar(() => datos.CrearAsignaciones(seccionIds,docenteId,fechaInicio,motivo,actorId));
        }
        public void CerrarAsignacion(Guid id, DateTime fechaFin, string motivo, Guid actorId)
        {
            RequerirId(id); RequerirActor(actorId); Requerir(fechaFin != DateTime.MinValue, "Indica la fecha de cierre."); motivo = Limitar(motivo, 200, "El motivo admite hasta 200 caracteres.");
            Ejecutar(() => datos.CerrarAsignacion(id, fechaFin, motivo));
        }

        private static void ValidarSeleccionSecciones(IList<Guid> seccionIds)
        {
            Requerir(seccionIds != null && seccionIds.Count > 0, "Selecciona al menos una sección.");
            HashSet<Guid> unicas = new HashSet<Guid>();
            foreach(Guid id in seccionIds){RequerirId(id);Requerir(unicas.Add(id),"La selección contiene una sección duplicada.");}
        }

        private static void ValidarPersona(PersonaAcademica p)
        {
            p.TipoDocumento = Texto(p.TipoDocumento, "Selecciona el tipo de documento.", 3).ToUpperInvariant();
            p.NumeroDocumento = Texto(p.NumeroDocumento, "El número de documento es obligatorio.", 20);
            p.Nombres = Texto(p.Nombres, "Los nombres son obligatorios.", 100); p.Apellidos = Texto(p.Apellidos, "Los apellidos son obligatorios.", 100);
            p.Telefono = Limitar(p.Telefono, 20, "El teléfono admite hasta 20 caracteres."); p.CorreoPersonal = Limitar(p.CorreoPersonal, 150, "El correo admite hasta 150 caracteres.");
            if (!string.IsNullOrWhiteSpace(p.CorreoPersonal) && (p.CorreoPersonal.IndexOf('@') <= 0 || p.CorreoPersonal.LastIndexOf('.') < p.CorreoPersonal.IndexOf('@') + 2)) throw new ArgumentException("Ingresa un correo personal válido.");
            if (p.FechaNacimiento.HasValue && p.FechaNacimiento.Value.Date > DateTime.Today) throw new ArgumentException("La fecha de nacimiento no puede ser futura.");
        }
        private static string Texto(string value, string mensaje, int maximo) { Requerir(!string.IsNullOrWhiteSpace(value), mensaje); return Limitar(value.Trim(), maximo, "El texto excede el máximo de " + maximo + " caracteres."); }
        private static string Limitar(string value, int maximo, string mensaje) { string texto = (value ?? string.Empty).Trim(); Requerir(texto.Length <= maximo, mensaje); return texto; }
        private static void Requerir(bool condicion, string mensaje) { if (!condicion) throw new ArgumentException(mensaje); }
        private static void RequerirId(Guid id) { Requerir(id != Guid.Empty, "Selecciona un registro válido."); }
        private static void RequerirActor(Guid actor) { RequerirId(actor); }
        private static T Ejecutar<T>(Func<T> accion) { try { return accion(); } catch (SqlException ex) { throw ErrorAmigable(ex); } }
        private static void Ejecutar(Action accion) { try { accion(); } catch (SqlException ex) { throw ErrorAmigable(ex); } }
        private static InvalidOperationException ErrorAmigable(SqlException ex)
        {
            foreach (SqlError error in ex.Errors)
            {
                if (error.Number == 2601 || error.Number == 2627) return new InvalidOperationException("Ya existe un registro con el mismo código, documento o relación.");
                if (error.Number == 50050) return new InvalidOperationException("El programa del alumno no coincide con el programa de la unidad didáctica seleccionada.");
                if (error.Number == 50051) return new InvalidOperationException("No se puede activar la matrícula porque el alumno o la sección no está activo.");
                if (error.Number == 547) return new InvalidOperationException("No se puede completar la operación porque el registro tiene relaciones académicas. Desactívalo en lugar de eliminarlo.");
                if (error.Number == 2628 || error.Number == 8152) return new InvalidOperationException("Uno de los campos excede la longitud permitida.");
                if (error.Number == 1205) return new InvalidOperationException("La operación coincidió con otra actualización. Vuelve a intentarlo.");
            }
            return new InvalidOperationException("No se pudo guardar la información académica. Verifica la conexión y vuelve a intentarlo.");
        }
    }
}

using System;

namespace CapaEntidad
{
    public enum EstadoEstudiante { Activo, Egresado, Retirado }

    public class PersonaAcademica
    {
        public Guid Id { get; set; }
        public string TipoDocumento { get; set; }
        public string NumeroDocumento { get; set; }
        public string Nombres { get; set; }
        public string Apellidos { get; set; }
        public DateTime? FechaNacimiento { get; set; }
        public string Telefono { get; set; }
        public string CorreoPersonal { get; set; }
        public bool EstaActivo { get; set; }
    }

    public class ProgramaAcademico
    {
        public Guid Id { get; set; }
        public string Codigo { get; set; }
        public string Nombre { get; set; }
        public bool EstaActivo { get; set; }
    }

    public class ModuloAcademico
    {
        public Guid Id { get; set; }
        public Guid ProgramaId { get; set; }
        public string Descripcion { get; set; }
    }

    public class CursoAcademico
    {
        public Guid Id { get; set; }
        public Guid ModuloFormativoId { get; set; }
        public string Codigo { get; set; }
        public string Nombre { get; set; }
        public byte? Ciclo { get; set; }
        public byte Creditos { get; set; }
        public short HorasTotales { get; set; }
        public bool EstaActiva { get; set; }
        public string Modulo { get; set; }
        public string Programa { get; set; }
    }

    public class EstudianteAcademico
    {
        public Guid Id { get; set; }
        public Guid PersonaId { get; set; }
        public Guid ProgramaId { get; set; }
        public string CodigoEstudiante { get; set; }
        public DateTime FechaIngreso { get; set; }
        public EstadoEstudiante Estado { get; set; }
        public PersonaAcademica Persona { get; set; }
        public string Programa { get; set; }
        public string NombreCompleto { get; set; }
    }

    public class DocenteAcademico
    {
        public Guid Id { get; set; }
        public Guid PersonaId { get; set; }
        public string Especialidad { get; set; }
        public bool EstaActivo { get; set; }
        public PersonaAcademica Persona { get; set; }
        public string NombreCompleto { get; set; }
    }

    public class SeccionAcademica
    {
        public Guid Id { get; set; }
        public string Descripcion { get; set; }
        public string Curso { get; set; }
        public string Programa { get; set; }
        public string Periodo { get; set; }
        public int Cupo { get; set; }
        public int Matriculados { get; set; }
        public int Vacantes { get; set; }
        public Guid ProgramaId { get; set; }
        public bool TieneDocenteAsignado { get; set; }
    }

    public class MatriculaAcademica
    {
        public Guid Id { get; set; }
        public Guid EstudianteId { get; set; }
        public Guid SeccionId { get; set; }
        public string CodigoEstudiante { get; set; }
        public string Estudiante { get; set; }
        public string Seccion { get; set; }
        public string Estado { get; set; }
        public DateTime FechaMatriculaUtc { get; set; }
    }

    public class AsignacionDocenteAcademica
    {
        public Guid Id { get; set; }
        public Guid SeccionId { get; set; }
        public Guid DocenteId { get; set; }
        public string Seccion { get; set; }
        public string Docente { get; set; }
        public DateTime FechaInicio { get; set; }
        public DateTime? FechaFin { get; set; }
        public string Motivo { get; set; }
    }
}

using System;
using System.Collections.Generic;

namespace CapaEntidad
{
    public class UsuarioSesion
    {
        public Guid UsuarioId { get; set; }
        public string NumeroDocumento { get; set; }
        public string CodigoInstitucional { get; set; }
        public string Nombres { get; set; }
        public string Apellidos { get; set; }
        public string Rol { get; set; }
        public bool RequiereCambioPassword { get; set; }
        public Guid? SesionId { get; set; }
        public string TokenSesion { get; set; }
        public DateTime? ExpiraUtc { get; set; }
        public ISet<string> Permisos { get; set; } = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
    }
}

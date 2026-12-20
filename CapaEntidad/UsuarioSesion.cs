using System;

namespace CapaEntidad
{
    public class UsuarioSesion
    {
        public Guid UsuarioId { get; set; }
        public string NumeroDocumento { get; set; }
        public string Nombres { get; set; }
        public string Apellidos { get; set; }
        public string Rol { get; set; }
        public bool RequiereCambioPassword { get; set; }
    }
}

using System;

namespace CapaEntidad
{
    public class CuentaRecuperacion
    {
        public Guid UsuarioId { get; set; }
        public string CodigoInstitucional { get; set; }
        public string Correo { get; set; }
        public string Nombres { get; set; }
        public string Apellidos { get; set; }
    }
}

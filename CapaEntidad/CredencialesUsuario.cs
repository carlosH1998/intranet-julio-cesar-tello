using System;

namespace CapaEntidad
{
    public class CredencialesUsuario
    {
        public Guid UsuarioId { get; set; }
        public string NumeroDocumento { get; set; }
        public string Nombres { get; set; }
        public string Apellidos { get; set; }
        public string Rol { get; set; }
        public byte[] PasswordHash { get; set; }
        public byte[] PasswordSalt { get; set; }
        public string PasswordAlgoritmo { get; set; }
        public int PasswordIteraciones { get; set; }
        public DateTime? BloqueadoHastaUtc { get; set; }
        public bool RequiereCambioPassword { get; set; }
    }
}

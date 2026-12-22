using System;

namespace CapaEntidad
{
    public class TokenRecuperacion
    {
        public Guid UsuarioId { get; set; }
        public byte[] Hash { get; set; }
        public byte[] Salt { get; set; }
        public DateTime ExpiraUtc { get; set; }
        public byte Intentos { get; set; }
        public DateTime? VerificadoUtc { get; set; }
        public DateTime? UsadoUtc { get; set; }
    }
}

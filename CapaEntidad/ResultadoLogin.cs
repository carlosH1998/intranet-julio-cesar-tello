namespace CapaEntidad
{
    public class ResultadoLogin
    {
        public UsuarioSesion Usuario { get; set; }
        public string Mensaje { get; set; }
        public bool Bloqueado { get; set; }
        public int MinutosRestantes { get; set; }
    }
}

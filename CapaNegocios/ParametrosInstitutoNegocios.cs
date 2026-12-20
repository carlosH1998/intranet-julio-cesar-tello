using CapaDatos;
using CapaEntidad;

namespace CapaNegocios
{
    public class ParametrosInstitutoNegocios
    {
        private readonly ParametrosInstitutoDatos datos = new ParametrosInstitutoDatos();

        public ParametrosInstituto Obtener()
        {
            return datos.Obtener();
        }

        public void Guardar(ParametrosInstituto parametros)
        {
            datos.Guardar(parametros);
        }
    }
}

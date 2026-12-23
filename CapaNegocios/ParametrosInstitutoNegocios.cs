using System;
using System.Data.SqlClient;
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
            Guardar(parametros, null);
        }

        public void Guardar(ParametrosInstituto parametros, Guid? usuarioId)
        {
            try
            {
                datos.Guardar(parametros, usuarioId);
            }
            catch (SqlException ex) when (ex.Number == 50010)
            {
                throw new InvalidOperationException(
                    "No se encontró una política institucional para actualizar. " +
                    "Verifica que la base de datos esté inicializada correctamente " +
                    "o contacta al administrador técnico.", ex);
            }
        }
    }
}

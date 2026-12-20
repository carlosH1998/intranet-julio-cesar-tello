using System;
using System.Configuration;
using System.Data.SqlClient;

namespace CapaDatos
{
    public static class Conexion
    {
        public static SqlConnection Crear()
        {
            ConnectionStringSettings configuracion = ConfigurationManager.ConnectionStrings["SistemaAcademicoJCT"];

            if (configuracion == null || string.IsNullOrWhiteSpace(configuracion.ConnectionString))
            {
                throw new InvalidOperationException(
                    "No se encontro la cadena de conexion 'SistemaAcademicoJCT' en el archivo de configuracion.");
            }

            return new SqlConnection(configuracion.ConnectionString);
        }
    }
}

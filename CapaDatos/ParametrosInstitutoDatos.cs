using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using CapaEntidad;

namespace CapaDatos
{
    public class ParametrosInstitutoDatos
    {
        private static readonly KeyValuePair<string, string>[] ClavesInstitucionales =
        {
            new KeyValuePair<string, string>("Institucion_Nombre", "NombreInstituto"),
            new KeyValuePair<string, string>("Institucion_CodigoModular", "CodigoModular"),
            new KeyValuePair<string, string>("Institucion_Correo", "CorreoInstitucional"),
            new KeyValuePair<string, string>("Institucion_Telefonos", "Telefonos"),
            new KeyValuePair<string, string>("Institucion_Direccion", "Direccion"),
            new KeyValuePair<string, string>("Institucion_DirectorGeneral", "DirectorGeneral"),
            new KeyValuePair<string, string>("Institucion_HorarioAtencion", "HorarioAtencion"),
            new KeyValuePair<string, string>("Institucion_SitioWeb", "SitioWeb"),
            new KeyValuePair<string, string>("Institucion_Turnos", "TurnosInstitucionales"),
            new KeyValuePair<string, string>("Institucion_NivelDuracion", "NivelDuracion"),
            new KeyValuePair<string, string>("Institucion_NormativaLAG", "Normativa")
        };

        public ParametrosInstituto Obtener()
        {
            const string sql = @"WITH PoliticasVigentes AS
                (
                    SELECT Clave, Valor, ROW_NUMBER() OVER
                        (PARTITION BY Clave ORDER BY VigenteDesde DESC, FechaCreacionUtc DESC) AS Numero
                    FROM sis.Politicas
                    WHERE Clave LIKE 'Institucion[_]%' AND VigenteDesde <= SYSUTCDATETIME()
                )
                SELECT Clave, Valor FROM PoliticasVigentes WHERE Numero = 1;";
            Dictionary<string, string> valores = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase);
            using (SqlConnection conexion = Conexion.Crear())
            using (SqlCommand comando = new SqlCommand(sql, conexion))
            {
                conexion.Open();
                using (SqlDataReader lector = comando.ExecuteReader())
                {
                    while (lector.Read()) valores[lector.GetString(0)] = lector.GetString(1);
                }
            }

            ParametrosInstituto parametros = new ParametrosInstituto
            {
                Subtitulo = "Intranet Académica",
                TituloReporte = "REGISTRO DE EVALUACIÓN Y NOTAS",
                RutaLogo = string.Empty
            };
            foreach (KeyValuePair<string, string> clave in ClavesInstitucionales)
            {
                string valor;
                if (!valores.TryGetValue(clave.Key, out valor)) valor = string.Empty;
                EstablecerValor(parametros, clave.Key, valor);
            }
            return parametros;
        }

        public void Guardar(ParametrosInstituto parametros, Guid? usuarioId)
        {
            if (parametros == null) throw new ArgumentNullException("parametros");
            using (SqlConnection conexion = Conexion.Crear())
            {
                conexion.Open();
                using (SqlTransaction transaccion = conexion.BeginTransaction())
                {
                    try
                    {
                        foreach (KeyValuePair<string, string> clave in ClavesInstitucionales)
                        {
                            string dato = ObtenerValor(parametros, clave.Key);
                            using (SqlCommand comando = new SqlCommand(@"DECLARE @Ahora datetime2(3) = SYSUTCDATETIME();
                                DECLARE @UltimaVigencia datetime2(3);
                                SELECT @UltimaVigencia = MAX(VigenteDesde) FROM sis.Politicas WITH (UPDLOCK, HOLDLOCK) WHERE Clave = @Clave;
                                DECLARE @VigenteDesde datetime2(3) = CASE WHEN @UltimaVigencia IS NULL OR @Ahora > @UltimaVigencia
                                    THEN @Ahora ELSE DATEADD(millisecond, 1, @UltimaVigencia) END;
                                INSERT INTO sis.Politicas
                                    (Id, Clave, Valor, TipoDato, Descripcion, DecisionId, EsProvisional, VigenteDesde, ModificadaPorUsuarioId, FechaCreacionUtc)
                                SELECT NEWID(), @Clave, @Valor, vigente.TipoDato, vigente.Descripcion, vigente.DecisionId,
                                    vigente.EsProvisional, @VigenteDesde, @UsuarioId, @Ahora
                                    FROM (SELECT TOP (1) TipoDato, Descripcion, DecisionId, EsProvisional
                                          FROM sis.Politicas WHERE Clave = @Clave ORDER BY VigenteDesde DESC, FechaCreacionUtc DESC) AS vigente;
                                IF @@ROWCOUNT = 0 THROW 50010, 'No existe la política institucional que se intenta actualizar. Contacte al administrador técnico.', 1;", conexion, transaccion))
                            {
                                comando.Parameters.Add("@Clave", SqlDbType.VarChar, 60).Value = clave.Key;
                                comando.Parameters.Add("@Valor", SqlDbType.NVarChar, 200).Value = dato ?? string.Empty;
                                comando.Parameters.Add("@UsuarioId", SqlDbType.UniqueIdentifier).Value = usuarioId.HasValue ? (object)usuarioId.Value : DBNull.Value;
                                comando.ExecuteNonQuery();
                            }
                        }
                        transaccion.Commit();
                    }
                    catch
                    {
                        transaccion.Rollback();
                        throw;
                    }
                }
            }
        }

        private static string ObtenerValor(ParametrosInstituto parametros, string clave)
        {
            switch (clave)
            {
                case "Institucion_Nombre": return parametros.NombreInstituto;
                case "Institucion_CodigoModular": return parametros.CodigoModular;
                case "Institucion_Correo": return parametros.CorreoInstitucional;
                case "Institucion_Telefonos": return parametros.Telefonos;
                case "Institucion_Direccion": return parametros.Direccion;
                case "Institucion_DirectorGeneral": return parametros.DirectorGeneral;
                case "Institucion_HorarioAtencion": return parametros.HorarioAtencion;
                case "Institucion_SitioWeb": return parametros.SitioWeb;
                case "Institucion_Turnos": return parametros.TurnosInstitucionales;
                case "Institucion_NivelDuracion": return parametros.NivelDuracion;
                case "Institucion_NormativaLAG": return parametros.Normativa;
                default: throw new ArgumentOutOfRangeException("clave");
            }
        }

        private static void EstablecerValor(ParametrosInstituto parametros, string clave, string valor)
        {
            switch (clave)
            {
                case "Institucion_Nombre": parametros.NombreInstituto = valor; break;
                case "Institucion_CodigoModular": parametros.CodigoModular = valor; break;
                case "Institucion_Correo": parametros.CorreoInstitucional = valor; break;
                case "Institucion_Telefonos": parametros.Telefonos = valor; break;
                case "Institucion_Direccion": parametros.Direccion = valor; break;
                case "Institucion_DirectorGeneral": parametros.DirectorGeneral = valor; break;
                case "Institucion_HorarioAtencion": parametros.HorarioAtencion = valor; break;
                case "Institucion_SitioWeb": parametros.SitioWeb = valor; break;
                case "Institucion_Turnos": parametros.TurnosInstitucionales = valor; break;
                case "Institucion_NivelDuracion": parametros.NivelDuracion = valor; break;
                case "Institucion_NormativaLAG": parametros.Normativa = valor; break;
                default: throw new ArgumentOutOfRangeException("clave");
            }
        }
    }
}

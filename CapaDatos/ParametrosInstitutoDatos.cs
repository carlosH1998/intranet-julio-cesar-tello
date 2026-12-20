using System;
using System.IO;
using System.Xml.Serialization;
using CapaEntidad;

namespace CapaDatos
{
    public class ParametrosInstitutoDatos
    {
        private readonly string rutaArchivo;

        public ParametrosInstitutoDatos()
        {
            string carpeta = Path.Combine(
                Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData),
                "IntranetJCT");
            rutaArchivo = Path.Combine(carpeta, "ParametrosInstituto.xml");
        }

        public ParametrosInstituto Obtener()
        {
            if (!File.Exists(rutaArchivo))
            {
                return new ParametrosInstituto
                {
                    NombreInstituto = "INSTITUTO DE EDUCACIÓN SUPERIOR TECNOLÓGICO PÚBLICO",
                    Subtitulo = "JULIO CÉSAR TELLO",
                    TituloReporte = "REGISTRO DE EVALUACIÓN Y NOTAS",
                    RutaLogo = string.Empty,
                    ProgramaEstudio = "DESARROLLO DE SISTEMAS DE INFORMACIÓN",
                    HorasSemanales = string.Empty,
                    Aula = string.Empty,
                    Turno = "NOCTURNO",
                    Periodo = "2026 - II"
                };
            }

            XmlSerializer serializador = new XmlSerializer(typeof(ParametrosInstituto));
            using (FileStream archivo = File.OpenRead(rutaArchivo))
            {
                ParametrosInstituto parametros = serializador.Deserialize(archivo) as ParametrosInstituto;
                if (parametros == null)
                {
                    throw new InvalidDataException("El archivo de parámetros del instituto no contiene una configuración válida.");
                }

                return parametros;
            }
        }

        public void Guardar(ParametrosInstituto parametros)
        {
            if (parametros == null)
            {
                throw new ArgumentNullException("parametros");
            }

            string carpeta = Path.GetDirectoryName(rutaArchivo);
            Directory.CreateDirectory(carpeta);

            XmlSerializer serializador = new XmlSerializer(typeof(ParametrosInstituto));
            using (FileStream archivo = File.Create(rutaArchivo))
            {
                serializador.Serialize(archivo, parametros);
            }
        }
    }
}

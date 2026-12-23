using System;

namespace CapaDatos
{
    public class NotaDatos
    {
        // Este método no tiene un procedimiento almacenado de respaldo.
        // Se lanza NotImplementedException para que cualquier llamada falle
        // de forma visible en lugar de silenciar la operación.
        public void GuardarNotaYFaltas(Guid matriculaId, decimal? nota, int? faltas)
        {
            throw new NotImplementedException(
                "GuardarNotaYFaltas no está implementado. " +
                "Crear el SP correspondiente o usar RegistroNotasAsistenciaDatos.GuardarNotas.");
        }
    }
}

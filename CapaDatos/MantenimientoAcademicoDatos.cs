using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using CapaEntidad;

namespace CapaDatos
{
    public class MantenimientoAcademicoDatos
    {
        public IList<ProgramaAcademico> ObtenerProgramas()
        {
            const string sql = "SELECT Id,Codigo,Nombre,EstaActivo FROM aca.Programas ORDER BY Nombre";
            List<ProgramaAcademico> items = new List<ProgramaAcademico>();
            using (SqlConnection cn = Conexion.Crear())
            using (SqlCommand cmd = new SqlCommand(sql, cn))
            {
                cn.Open();
                using (SqlDataReader r = cmd.ExecuteReader())
                    while (r.Read()) items.Add(new ProgramaAcademico { Id = r.GetGuid(0), Codigo = r.GetString(1), Nombre = r.GetString(2), EstaActivo = r.GetBoolean(3) });
            }
            return items;
        }

        public void GuardarPrograma(ProgramaAcademico item)
        {
            const string sql = "IF EXISTS(SELECT 1 FROM aca.Programas WHERE Id=@Id) UPDATE aca.Programas SET Codigo=@Codigo,Nombre=@Nombre WHERE Id=@Id ELSE INSERT aca.Programas(Id,Codigo,Nombre,EstaActivo) VALUES(@Id,@Codigo,@Nombre,1)";
            Ejecutar(sql, p => { p.Add("@Id", SqlDbType.UniqueIdentifier).Value = item.Id == Guid.Empty ? Guid.NewGuid() : item.Id; p.Add("@Codigo", SqlDbType.VarChar, 20).Value = item.Codigo; p.Add("@Nombre", SqlDbType.NVarChar, 150).Value = item.Nombre; });
        }

        public void DesactivarPrograma(Guid id) { Ejecutar("UPDATE aca.Programas SET EstaActivo=0 WHERE Id=@Id", p => p.Add("@Id", SqlDbType.UniqueIdentifier).Value = id); }
        public void ActivarPrograma(Guid id) { Ejecutar("UPDATE aca.Programas SET EstaActivo=1 WHERE Id=@Id", p => p.Add("@Id", SqlDbType.UniqueIdentifier).Value = id); }

        public IList<ModuloAcademico> ObtenerModulosActivos()
        {
            const string sql = "SELECT m.Id,m.ProgramaId,CONCAT(m.Codigo,N' - ',m.Nombre,N' | ',p.Nombre) FROM aca.ModulosFormativos m INNER JOIN aca.Programas p ON p.Id=m.ProgramaId WHERE m.EstaActivo=1 AND p.EstaActivo=1 ORDER BY p.Nombre,m.Orden";
            List<ModuloAcademico> items = new List<ModuloAcademico>();
            using (SqlConnection cn = Conexion.Crear()) using (SqlCommand cmd = new SqlCommand(sql, cn))
            {
                cn.Open(); using (SqlDataReader r = cmd.ExecuteReader()) while (r.Read()) items.Add(new ModuloAcademico { Id = r.GetGuid(0), ProgramaId = r.GetGuid(1), Descripcion = r.GetString(2) });
            }
            return items;
        }

        public IList<CursoAcademico> ObtenerCursos()
        {
            const string sql = "SELECT ud.Id,ud.ModuloFormativoId,ud.Codigo,ud.Nombre,ud.Ciclo,ud.Creditos,ud.HorasTotales,ud.EstaActiva,m.Nombre,p.Nombre FROM aca.UnidadesDidacticas ud INNER JOIN aca.ModulosFormativos m ON m.Id=ud.ModuloFormativoId INNER JOIN aca.Programas p ON p.Id=m.ProgramaId ORDER BY p.Nombre,m.Orden,ud.Nombre";
            List<CursoAcademico> items = new List<CursoAcademico>();
            using (SqlConnection cn = Conexion.Crear()) using (SqlCommand cmd = new SqlCommand(sql, cn))
            {
                cn.Open(); using (SqlDataReader r = cmd.ExecuteReader()) while (r.Read()) items.Add(new CursoAcademico { Id=r.GetGuid(0),ModuloFormativoId=r.GetGuid(1),Codigo=r.GetString(2),Nombre=r.GetString(3),Ciclo=r.IsDBNull(4)?(byte?)null:r.GetByte(4),Creditos=r.GetByte(5),HorasTotales=r.GetInt16(6),EstaActiva=r.GetBoolean(7),Modulo=r.GetString(8),Programa=r.GetString(9) });
            }
            return items;
        }

        public void GuardarCurso(CursoAcademico item)
        {
            const string sql = "IF EXISTS(SELECT 1 FROM aca.UnidadesDidacticas WHERE Id=@Id) UPDATE aca.UnidadesDidacticas SET ModuloFormativoId=@Modulo,Codigo=@Codigo,Nombre=@Nombre,Ciclo=@Ciclo,Creditos=@Creditos,HorasTotales=@Horas WHERE Id=@Id ELSE INSERT aca.UnidadesDidacticas(Id,ModuloFormativoId,Codigo,Nombre,Ciclo,Creditos,HorasTotales,EstaActiva) VALUES(@Id,@Modulo,@Codigo,@Nombre,@Ciclo,@Creditos,@Horas,1)";
            Ejecutar(sql, p => { p.Add("@Id",SqlDbType.UniqueIdentifier).Value=item.Id==Guid.Empty?Guid.NewGuid():item.Id; p.Add("@Modulo",SqlDbType.UniqueIdentifier).Value=item.ModuloFormativoId; p.Add("@Codigo",SqlDbType.VarChar,20).Value=item.Codigo; p.Add("@Nombre",SqlDbType.NVarChar,150).Value=item.Nombre; p.Add("@Ciclo",SqlDbType.TinyInt).Value=(object)item.Ciclo??DBNull.Value; p.Add("@Creditos",SqlDbType.TinyInt).Value=item.Creditos; p.Add("@Horas",SqlDbType.SmallInt).Value=item.HorasTotales; });
        }
        public void DesactivarCurso(Guid id) { Ejecutar("UPDATE aca.UnidadesDidacticas SET EstaActiva=0 WHERE Id=@Id", p => p.Add("@Id",SqlDbType.UniqueIdentifier).Value=id); }
        public void ActivarCurso(Guid id) { Ejecutar("UPDATE aca.UnidadesDidacticas SET EstaActiva=1 WHERE Id=@Id", p => p.Add("@Id",SqlDbType.UniqueIdentifier).Value=id); }

        public IList<EstudianteAcademico> ObtenerEstudiantes()
        {
            const string sql = "SELECT e.Id,e.PersonaId,e.ProgramaId,e.CodigoEstudiante,e.FechaIngreso,e.Estado,p.TipoDocumento,p.NumeroDocumento,p.Nombres,p.Apellidos,p.FechaNacimiento,p.Telefono,p.CorreoPersonal,p.EstaActivo,pr.Nombre FROM aca.Estudiantes e INNER JOIN seg.Personas p ON p.Id=e.PersonaId INNER JOIN aca.Programas pr ON pr.Id=e.ProgramaId ORDER BY p.Apellidos,p.Nombres";
            List<EstudianteAcademico> items = new List<EstudianteAcademico>();
            using (SqlConnection cn=Conexion.Crear()) using(SqlCommand cmd=new SqlCommand(sql,cn))
            {
                cn.Open(); using(SqlDataReader r=cmd.ExecuteReader()) while(r.Read()) items.Add(new EstudianteAcademico { Id=r.GetGuid(0),PersonaId=r.GetGuid(1),ProgramaId=r.GetGuid(2),CodigoEstudiante=r.GetString(3),FechaIngreso=r.GetDateTime(4),Estado=(EstadoEstudiante)Enum.Parse(typeof(EstadoEstudiante),r.GetString(5)),Persona=LeerPersona(r,6,r.GetGuid(1)),Programa=r.GetString(14),NombreCompleto=r.GetString(9)+", "+r.GetString(8) });
            }
            return items;
        }

        public void GuardarEstudiante(EstudianteAcademico item)
        {
            EjecutarTransaccion((cn,tx)=>{
                bool nuevo=item.Id==Guid.Empty; if(nuevo){item.Id=Guid.NewGuid();item.Persona.Id=Guid.NewGuid();}
                item.Persona.EstaActivo = item.Estado == EstadoEstudiante.Activo;
                GuardarPersona(cn,tx,item.Persona,nuevo);
                using(SqlCommand cmd=new SqlCommand(nuevo?"INSERT aca.Estudiantes(Id,PersonaId,ProgramaId,CodigoEstudiante,FechaIngreso,Estado) VALUES(@Id,@Persona,@Programa,@Codigo,@Fecha,@Estado)":"UPDATE aca.Estudiantes SET ProgramaId=@Programa,CodigoEstudiante=@Codigo,FechaIngreso=@Fecha,Estado=@Estado WHERE Id=@Id",cn,tx))
                { cmd.Parameters.Add("@Id",SqlDbType.UniqueIdentifier).Value=item.Id; if(nuevo)cmd.Parameters.Add("@Persona",SqlDbType.UniqueIdentifier).Value=item.Persona.Id; cmd.Parameters.Add("@Programa",SqlDbType.UniqueIdentifier).Value=item.ProgramaId; cmd.Parameters.Add("@Codigo",SqlDbType.VarChar,20).Value=item.CodigoEstudiante; cmd.Parameters.Add("@Fecha",SqlDbType.Date).Value=item.FechaIngreso.Date; cmd.Parameters.Add("@Estado",SqlDbType.VarChar,10).Value=item.Estado.ToString(); cmd.ExecuteNonQuery(); }
            });
        }
        public void DesactivarEstudiante(Guid id, Guid personaId)
        {
            EjecutarTransaccion((cn,tx)=>{ using(SqlCommand cmd=new SqlCommand("UPDATE aca.Estudiantes SET Estado='Retirado' WHERE Id=@Id; UPDATE seg.Personas SET EstaActivo=0,FechaModificacionUtc=SYSUTCDATETIME() WHERE Id=@Persona",cn,tx)){cmd.Parameters.Add("@Id",SqlDbType.UniqueIdentifier).Value=id;cmd.Parameters.Add("@Persona",SqlDbType.UniqueIdentifier).Value=personaId;cmd.ExecuteNonQuery();} });
        }

        public void ActivarEstudiante(Guid id, Guid personaId)
        {
            EjecutarTransaccion((cn,tx)=>{using(SqlCommand cmd=new SqlCommand("UPDATE aca.Estudiantes SET Estado='Activo' WHERE Id=@Id; UPDATE seg.Personas SET EstaActivo=1,FechaModificacionUtc=SYSUTCDATETIME() WHERE Id=@Persona",cn,tx)){cmd.Parameters.Add("@Id",SqlDbType.UniqueIdentifier).Value=id;cmd.Parameters.Add("@Persona",SqlDbType.UniqueIdentifier).Value=personaId;cmd.ExecuteNonQuery();}});
        }

        public IList<DocenteAcademico> ObtenerDocentes()
        {
            const string sql="SELECT d.Id,d.PersonaId,d.Especialidad,d.EstaActivo,p.TipoDocumento,p.NumeroDocumento,p.Nombres,p.Apellidos,p.FechaNacimiento,p.Telefono,p.CorreoPersonal,p.EstaActivo FROM aca.Docentes d INNER JOIN seg.Personas p ON p.Id=d.PersonaId ORDER BY p.Apellidos,p.Nombres";
            List<DocenteAcademico> items=new List<DocenteAcademico>(); using(SqlConnection cn=Conexion.Crear())using(SqlCommand cmd=new SqlCommand(sql,cn)){cn.Open();using(SqlDataReader r=cmd.ExecuteReader())while(r.Read())items.Add(new DocenteAcademico{Id=r.GetGuid(0),PersonaId=r.GetGuid(1),Especialidad=r.IsDBNull(2)?string.Empty:r.GetString(2),EstaActivo=r.GetBoolean(3),Persona=LeerPersona(r,4,r.GetGuid(1)),NombreCompleto=r.GetString(7)+", "+r.GetString(6)});} return items;
        }
        public void GuardarDocente(DocenteAcademico item)
        {
            EjecutarTransaccion((cn,tx)=>{bool nuevo=item.Id==Guid.Empty;if(nuevo){item.Id=Guid.NewGuid();item.Persona.Id=Guid.NewGuid();}item.Persona.EstaActivo=item.EstaActivo;GuardarPersona(cn,tx,item.Persona,nuevo);using(SqlCommand cmd=new SqlCommand(nuevo?"INSERT aca.Docentes(Id,PersonaId,Especialidad,EstaActivo) VALUES(@Id,@Persona,@Especialidad,1)":"UPDATE aca.Docentes SET Especialidad=@Especialidad WHERE Id=@Id",cn,tx)){cmd.Parameters.Add("@Id",SqlDbType.UniqueIdentifier).Value=item.Id;if(nuevo)cmd.Parameters.Add("@Persona",SqlDbType.UniqueIdentifier).Value=item.Persona.Id;cmd.Parameters.Add("@Especialidad",SqlDbType.NVarChar,100).Value=(object)item.Especialidad??DBNull.Value;cmd.ExecuteNonQuery();}});
        }
        public void DesactivarDocente(Guid id,Guid personaId){EjecutarTransaccion((cn,tx)=>{using(SqlCommand cmd=new SqlCommand("UPDATE aca.Docentes SET EstaActivo=0 WHERE Id=@Id; UPDATE seg.Personas SET EstaActivo=0,FechaModificacionUtc=SYSUTCDATETIME() WHERE Id=@Persona",cn,tx)){cmd.Parameters.Add("@Id",SqlDbType.UniqueIdentifier).Value=id;cmd.Parameters.Add("@Persona",SqlDbType.UniqueIdentifier).Value=personaId;cmd.ExecuteNonQuery();}});}

        public void ActivarDocente(Guid id, Guid personaId){EjecutarTransaccion((cn,tx)=>{using(SqlCommand cmd=new SqlCommand("UPDATE aca.Docentes SET EstaActivo=1 WHERE Id=@Id; UPDATE seg.Personas SET EstaActivo=1,FechaModificacionUtc=SYSUTCDATETIME() WHERE Id=@Persona",cn,tx)){cmd.Parameters.Add("@Id",SqlDbType.UniqueIdentifier).Value=id;cmd.Parameters.Add("@Persona",SqlDbType.UniqueIdentifier).Value=personaId;cmd.ExecuteNonQuery();}});}

        public IList<EstudianteAcademico> ObtenerEstudiantesActivos()
        {
            const string sql="SELECT e.Id,e.PersonaId,e.ProgramaId,e.CodigoEstudiante,e.FechaIngreso,e.Estado,p.TipoDocumento,p.NumeroDocumento,p.Nombres,p.Apellidos,p.FechaNacimiento,p.Telefono,p.CorreoPersonal,p.EstaActivo,pr.Nombre FROM aca.Estudiantes e INNER JOIN seg.Personas p ON p.Id=e.PersonaId INNER JOIN aca.Programas pr ON pr.Id=e.ProgramaId WHERE e.Estado='Activo' AND p.EstaActivo=1 AND pr.EstaActivo=1 ORDER BY p.Apellidos,p.Nombres";
            return LeerEstudiantes(sql);
        }
        private IList<EstudianteAcademico> LeerEstudiantes(string sql){List<EstudianteAcademico> items=new List<EstudianteAcademico>();using(SqlConnection cn=Conexion.Crear())using(SqlCommand cmd=new SqlCommand(sql,cn)){cn.Open();using(SqlDataReader r=cmd.ExecuteReader())while(r.Read())items.Add(new EstudianteAcademico{Id=r.GetGuid(0),PersonaId=r.GetGuid(1),ProgramaId=r.GetGuid(2),CodigoEstudiante=r.GetString(3),FechaIngreso=r.GetDateTime(4),Estado=(EstadoEstudiante)Enum.Parse(typeof(EstadoEstudiante),r.GetString(5)),Persona=LeerPersona(r,6,r.GetGuid(1)),Programa=r.GetString(14),NombreCompleto=r.GetString(9)+", "+r.GetString(8)});}return items;}

        public IList<SeccionAcademica> ObtenerSeccionesActivas()
        {
            const string sql=@"SELECT s.Id,CONCAT(ud.Codigo,N' - ',ud.Nombre,N' | ',pr.Nombre,N' | ',periodo.Nombre,N' | Sección ',s.Codigo),ud.Nombre,pr.Nombre,periodo.Nombre,s.CupoMaximo,COUNT(m.Id),pr.Id,CAST(CASE WHEN EXISTS(SELECT 1 FROM aca.AsignacionesDocentes ad WHERE ad.SeccionId=s.Id AND ad.FechaFin IS NULL) THEN 1 ELSE 0 END AS bit) FROM aca.Secciones s INNER JOIN aca.UnidadesDidacticas ud ON ud.Id=s.UnidadDidacticaId INNER JOIN aca.ModulosFormativos mf ON mf.Id=ud.ModuloFormativoId INNER JOIN aca.Programas pr ON pr.Id=mf.ProgramaId INNER JOIN aca.Periodos periodo ON periodo.Id=s.PeriodoId LEFT JOIN aca.Matriculas m ON m.SeccionId=s.Id AND m.Estado IN ('Activa','Reincorporada') WHERE s.EstaActiva=1 AND ud.EstaActiva=1 AND mf.EstaActivo=1 AND pr.EstaActivo=1 AND periodo.Estado<>'Cerrado' GROUP BY s.Id,ud.Codigo,ud.Nombre,pr.Id,pr.Nombre,periodo.Nombre,s.Codigo,s.CupoMaximo,periodo.FechaInicio ORDER BY periodo.FechaInicio DESC,ud.Nombre,s.Codigo";
            List<SeccionAcademica> items=new List<SeccionAcademica>();using(SqlConnection cn=Conexion.Crear())using(SqlCommand cmd=new SqlCommand(sql,cn)){cn.Open();using(SqlDataReader r=cmd.ExecuteReader())while(r.Read()){int cupo=r.GetInt16(5),mat=r.GetInt32(6);items.Add(new SeccionAcademica{Id=r.GetGuid(0),Descripcion=r.GetString(1),Curso=r.GetString(2),Programa=r.GetString(3),Periodo=r.GetString(4),Cupo=cupo,Matriculados=mat,Vacantes=Math.Max(0,cupo-mat),ProgramaId=r.GetGuid(7),TieneDocenteAsignado=r.GetBoolean(8)});}}return items;
        }

        public IList<MatriculaAcademica> ObtenerMatriculas()
        {
            const string sql="SELECT m.Id,m.EstudianteId,m.SeccionId,e.CodigoEstudiante,p.Apellidos+N', '+p.Nombres,CONCAT(ud.Codigo,N' - ',ud.Nombre,N' | ',pr.Nombre,N' | ',pe.Nombre,N' | ',s.Codigo),m.Estado,m.FechaMatriculaUtc FROM aca.Matriculas m INNER JOIN aca.Estudiantes e ON e.Id=m.EstudianteId INNER JOIN seg.Personas p ON p.Id=e.PersonaId INNER JOIN aca.Secciones s ON s.Id=m.SeccionId INNER JOIN aca.Periodos pe ON pe.Id=s.PeriodoId INNER JOIN aca.UnidadesDidacticas ud ON ud.Id=s.UnidadDidacticaId INNER JOIN aca.ModulosFormativos mf ON mf.Id=ud.ModuloFormativoId INNER JOIN aca.Programas pr ON pr.Id=mf.ProgramaId ORDER BY m.FechaMatriculaUtc DESC";
            List<MatriculaAcademica> items=new List<MatriculaAcademica>();using(SqlConnection cn=Conexion.Crear())using(SqlCommand cmd=new SqlCommand(sql,cn)){cn.Open();using(SqlDataReader r=cmd.ExecuteReader())while(r.Read())items.Add(new MatriculaAcademica{Id=r.GetGuid(0),EstudianteId=r.GetGuid(1),SeccionId=r.GetGuid(2),CodigoEstudiante=r.GetString(3),Estudiante=r.GetString(4),Seccion=r.GetString(5),Estado=r.GetString(6),FechaMatriculaUtc=r.GetDateTime(7)});}return items;
        }
        public void CrearMatricula(Guid estudianteId,Guid seccionId) { CrearMatriculas(estudianteId,new List<Guid>{seccionId}); }
        public void CrearMatriculas(Guid estudianteId,IList<Guid> seccionIds)
        {
            EjecutarTransaccion((cn,tx)=>{
                Guid programaId;
                using(SqlCommand valida=new SqlCommand("SELECT e.ProgramaId FROM aca.Estudiantes e INNER JOIN seg.Personas p ON p.Id=e.PersonaId WHERE e.Id=@Estudiante AND e.Estado='Activo' AND p.EstaActivo=1",cn,tx)){valida.Parameters.Add("@Estudiante",SqlDbType.UniqueIdentifier).Value=estudianteId;object resultado=valida.ExecuteScalar();if(resultado==null||resultado==DBNull.Value)throw new InvalidOperationException("El estudiante no está activo.");programaId=(Guid)resultado;}
                foreach(Guid seccionId in seccionIds){
                    using(SqlCommand existente=new SqlCommand("SELECT COUNT(*) FROM aca.Matriculas WITH (UPDLOCK,HOLDLOCK) WHERE EstudianteId=@Estudiante AND SeccionId=@Seccion",cn,tx)){existente.Parameters.Add("@Estudiante",SqlDbType.UniqueIdentifier).Value=estudianteId;existente.Parameters.Add("@Seccion",SqlDbType.UniqueIdentifier).Value=seccionId;if(Convert.ToInt32(existente.ExecuteScalar())>0)throw new InvalidOperationException("El alumno ya tiene un registro histórico para una de las secciones seleccionadas.");}
                    using(SqlCommand cupo=new SqlCommand("SELECT s.CupoMaximo,COUNT(m.Id) FROM aca.Secciones s WITH (UPDLOCK,HOLDLOCK) INNER JOIN aca.UnidadesDidacticas ud ON ud.Id=s.UnidadDidacticaId INNER JOIN aca.ModulosFormativos mf ON mf.Id=ud.ModuloFormativoId INNER JOIN aca.Programas pr ON pr.Id=mf.ProgramaId INNER JOIN aca.Periodos pe ON pe.Id=s.PeriodoId LEFT JOIN aca.Matriculas m WITH (UPDLOCK,HOLDLOCK) ON m.SeccionId=s.Id AND m.Estado IN ('Activa','Reincorporada') WHERE s.Id=@Seccion AND s.EstaActiva=1 AND ud.EstaActiva=1 AND mf.EstaActivo=1 AND pr.EstaActivo=1 AND pr.Id=@Programa AND pe.Estado<>'Cerrado' GROUP BY s.CupoMaximo",cn,tx)){cupo.Parameters.Add("@Seccion",SqlDbType.UniqueIdentifier).Value=seccionId;cupo.Parameters.Add("@Programa",SqlDbType.UniqueIdentifier).Value=programaId;using(SqlDataReader r=cupo.ExecuteReader()){if(!r.Read())throw new InvalidOperationException("Una sección no está activa, no corresponde al programa del alumno o su periodo está cerrado.");if(r.GetInt32(1)>=r.GetInt16(0))throw new InvalidOperationException("Una de las secciones seleccionadas ya no tiene vacantes. No se registró ningún cambio.");}}
                    using(SqlCommand cmd=new SqlCommand("INSERT aca.Matriculas(Id,EstudianteId,SeccionId,Estado,FechaMatriculaUtc) VALUES(@Id,@Estudiante,@Seccion,'Activa',SYSUTCDATETIME())",cn,tx)){cmd.Parameters.Add("@Id",SqlDbType.UniqueIdentifier).Value=Guid.NewGuid();cmd.Parameters.Add("@Estudiante",SqlDbType.UniqueIdentifier).Value=estudianteId;cmd.Parameters.Add("@Seccion",SqlDbType.UniqueIdentifier).Value=seccionId;cmd.ExecuteNonQuery();}
                }
            });
        }
        public void RetirarMatricula(Guid matriculaId,Guid actorId,DateTime efectiva,string motivo)
        {
            EjecutarTransaccion((cn,tx)=>{using(SqlCommand cmd=new SqlCommand("UPDATE aca.Matriculas WITH (UPDLOCK) SET Estado='Retirada' WHERE Id=@Id AND Estado IN ('Activa','Reincorporada')",cn,tx)){cmd.Parameters.Add("@Id",SqlDbType.UniqueIdentifier).Value=matriculaId;if(cmd.ExecuteNonQuery()!=1)throw new InvalidOperationException("La matrícula ya no está activa.");}using(SqlCommand cmd=new SqlCommand("INSERT aca.MovimientosMatricula(Id,MatriculaId,Tipo,Motivo,FechaEfectiva,RegistradoPorUsuarioId,FechaCreacionUtc) VALUES(@Id,@Matricula,'Retiro',@Motivo,@Fecha,@Actor,SYSUTCDATETIME())",cn,tx)){cmd.Parameters.Add("@Id",SqlDbType.UniqueIdentifier).Value=Guid.NewGuid();cmd.Parameters.Add("@Matricula",SqlDbType.UniqueIdentifier).Value=matriculaId;cmd.Parameters.Add("@Motivo",SqlDbType.NVarChar,300).Value=motivo;cmd.Parameters.Add("@Fecha",SqlDbType.Date).Value=efectiva.Date;cmd.Parameters.Add("@Actor",SqlDbType.UniqueIdentifier).Value=actorId;cmd.ExecuteNonQuery();}});
        }

        public IList<DocenteAcademico> ObtenerDocentesActivos()
        {
            const string sql="SELECT d.Id,d.PersonaId,d.Especialidad,d.EstaActivo,p.TipoDocumento,p.NumeroDocumento,p.Nombres,p.Apellidos,p.FechaNacimiento,p.Telefono,p.CorreoPersonal,p.EstaActivo FROM aca.Docentes d INNER JOIN seg.Personas p ON p.Id=d.PersonaId WHERE d.EstaActivo=1 AND p.EstaActivo=1 ORDER BY p.Apellidos,p.Nombres";
            List<DocenteAcademico> items=new List<DocenteAcademico>();using(SqlConnection cn=Conexion.Crear())using(SqlCommand cmd=new SqlCommand(sql,cn)){cn.Open();using(SqlDataReader r=cmd.ExecuteReader())while(r.Read())items.Add(new DocenteAcademico{Id=r.GetGuid(0),PersonaId=r.GetGuid(1),Especialidad=r.IsDBNull(2)?string.Empty:r.GetString(2),EstaActivo=true,Persona=LeerPersona(r,4,r.GetGuid(1)),NombreCompleto=r.GetString(7)+", "+r.GetString(6)});}return items;
        }
        public IList<AsignacionDocenteAcademica> ObtenerAsignaciones()
        {
            const string sql="SELECT a.Id,a.SeccionId,a.DocenteId,CONCAT(ud.Codigo,N' - ',ud.Nombre,N' | ',pr.Nombre,N' | ',pe.Nombre,N' | ',s.Codigo),p.Apellidos+N', '+p.Nombres,a.FechaInicio,a.FechaFin,a.Motivo FROM aca.AsignacionesDocentes a INNER JOIN aca.Secciones s ON s.Id=a.SeccionId INNER JOIN aca.UnidadesDidacticas ud ON ud.Id=s.UnidadDidacticaId INNER JOIN aca.ModulosFormativos mf ON mf.Id=ud.ModuloFormativoId INNER JOIN aca.Programas pr ON pr.Id=mf.ProgramaId INNER JOIN aca.Periodos pe ON pe.Id=s.PeriodoId INNER JOIN aca.Docentes d ON d.Id=a.DocenteId INNER JOIN seg.Personas p ON p.Id=d.PersonaId ORDER BY a.FechaInicio DESC";
            List<AsignacionDocenteAcademica> items=new List<AsignacionDocenteAcademica>();using(SqlConnection cn=Conexion.Crear())using(SqlCommand cmd=new SqlCommand(sql,cn)){cn.Open();using(SqlDataReader r=cmd.ExecuteReader())while(r.Read())items.Add(new AsignacionDocenteAcademica{Id=r.GetGuid(0),SeccionId=r.GetGuid(1),DocenteId=r.GetGuid(2),Seccion=r.GetString(3),Docente=r.GetString(4),FechaInicio=r.GetDateTime(5),FechaFin=r.IsDBNull(6)?(DateTime?)null:r.GetDateTime(6),Motivo=r.IsDBNull(7)?string.Empty:r.GetString(7)});}return items;
        }
        public void CrearAsignacion(Guid seccionId,Guid docenteId,DateTime inicio,string motivo,Guid actorId) { CrearAsignaciones(new List<Guid>{seccionId},docenteId,inicio,motivo,actorId); }
        public void CrearAsignaciones(IList<Guid> seccionIds,Guid docenteId,DateTime inicio,string motivo,Guid actorId)
        {
            EjecutarTransaccion((cn,tx)=>{
                using(SqlCommand valida=new SqlCommand("SELECT COUNT(*) FROM aca.Docentes d INNER JOIN seg.Personas p ON p.Id=d.PersonaId WHERE d.Id=@Id AND d.EstaActivo=1 AND p.EstaActivo=1",cn,tx)){valida.Parameters.Add("@Id",SqlDbType.UniqueIdentifier).Value=docenteId;if(Convert.ToInt32(valida.ExecuteScalar())==0)throw new InvalidOperationException("El docente no está activo.");}
                foreach(Guid seccionId in seccionIds){
                    using(SqlCommand valida=new SqlCommand("SELECT COUNT(*) FROM aca.Secciones s INNER JOIN aca.Periodos pe ON pe.Id=s.PeriodoId INNER JOIN aca.UnidadesDidacticas ud ON ud.Id=s.UnidadDidacticaId INNER JOIN aca.ModulosFormativos mf ON mf.Id=ud.ModuloFormativoId INNER JOIN aca.Programas pr ON pr.Id=mf.ProgramaId WHERE s.Id=@Id AND s.EstaActiva=1 AND pe.Estado<>'Cerrado' AND ud.EstaActiva=1 AND mf.EstaActivo=1 AND pr.EstaActivo=1",cn,tx)){valida.Parameters.Add("@Id",SqlDbType.UniqueIdentifier).Value=seccionId;if(Convert.ToInt32(valida.ExecuteScalar())==0)throw new InvalidOperationException("Una de las secciones seleccionadas no está activa o su periodo está cerrado.");}
                    using(SqlCommand existente=new SqlCommand("SELECT COUNT(*) FROM aca.AsignacionesDocentes WITH (UPDLOCK,HOLDLOCK) WHERE SeccionId=@Id AND FechaFin IS NULL",cn,tx)){existente.Parameters.Add("@Id",SqlDbType.UniqueIdentifier).Value=seccionId;if(Convert.ToInt32(existente.ExecuteScalar())>0)throw new InvalidOperationException("Una de las secciones ya tiene un docente asignado. Cierra esa asignación antes de reemplazarla.");}
                    using(SqlCommand cmd=new SqlCommand("INSERT aca.AsignacionesDocentes(Id,SeccionId,DocenteId,FechaInicio,FechaFin,Motivo,AsignadaPorUsuarioId,FechaCreacionUtc) VALUES(@Id,@Seccion,@Docente,@Inicio,NULL,@Motivo,@Actor,SYSUTCDATETIME())",cn,tx)){cmd.Parameters.Add("@Id",SqlDbType.UniqueIdentifier).Value=Guid.NewGuid();cmd.Parameters.Add("@Seccion",SqlDbType.UniqueIdentifier).Value=seccionId;cmd.Parameters.Add("@Docente",SqlDbType.UniqueIdentifier).Value=docenteId;cmd.Parameters.Add("@Inicio",SqlDbType.Date).Value=inicio.Date;cmd.Parameters.Add("@Motivo",SqlDbType.NVarChar,200).Value=(object)motivo??DBNull.Value;cmd.Parameters.Add("@Actor",SqlDbType.UniqueIdentifier).Value=actorId;cmd.ExecuteNonQuery();}
                }
            });
        }
        public void CerrarAsignacion(Guid id,DateTime fin,string motivo)
        {
            using(SqlConnection cn=Conexion.Crear()) using(SqlCommand cmd=new SqlCommand("UPDATE aca.AsignacionesDocentes SET FechaFin=@Fin,Motivo=CASE WHEN @Motivo IS NULL OR LTRIM(RTRIM(@Motivo))=N'' THEN Motivo ELSE @Motivo END WHERE Id=@Id AND FechaFin IS NULL AND FechaInicio<=@Fin",cn))
            {
                cmd.Parameters.Add("@Fin",SqlDbType.Date).Value=fin.Date;cmd.Parameters.Add("@Motivo",SqlDbType.NVarChar,200).Value=(object)motivo??DBNull.Value;cmd.Parameters.Add("@Id",SqlDbType.UniqueIdentifier).Value=id;cn.Open();
                if(cmd.ExecuteNonQuery()!=1)throw new InvalidOperationException("No se cerró la asignación: ya estaba cerrada o la fecha precede a su inicio.");
            }
        }

        private static PersonaAcademica LeerPersona(SqlDataReader r,int i,Guid id)
        {
            return new PersonaAcademica{Id=id,TipoDocumento=r.GetString(i),NumeroDocumento=r.GetString(i+1),Nombres=r.GetString(i+2),Apellidos=r.GetString(i+3),FechaNacimiento=r.IsDBNull(i+4)?(DateTime?)null:r.GetDateTime(i+4),Telefono=r.IsDBNull(i+5)?string.Empty:r.GetString(i+5),CorreoPersonal=r.IsDBNull(i+6)?string.Empty:r.GetString(i+6),EstaActivo=r.GetBoolean(i+7)};
        }
        private static void GuardarPersona(SqlConnection cn,SqlTransaction tx,PersonaAcademica p,bool nuevo)
        {
            string sql=nuevo?"INSERT seg.Personas(Id,TipoDocumento,NumeroDocumento,Nombres,Apellidos,FechaNacimiento,Telefono,CorreoPersonal,EstaActivo,FechaCreacionUtc) VALUES(@Id,@Tipo,@Numero,@Nombres,@Apellidos,@Nacimiento,@Telefono,@Correo,1,SYSUTCDATETIME())":"UPDATE seg.Personas SET TipoDocumento=@Tipo,NumeroDocumento=@Numero,Nombres=@Nombres,Apellidos=@Apellidos,FechaNacimiento=@Nacimiento,Telefono=@Telefono,CorreoPersonal=@Correo,EstaActivo=@EstaActivo,FechaModificacionUtc=SYSUTCDATETIME() WHERE Id=@Id";
            using(SqlCommand cmd=new SqlCommand(sql,cn,tx)){cmd.Parameters.Add("@Id",SqlDbType.UniqueIdentifier).Value=p.Id;cmd.Parameters.Add("@Tipo",SqlDbType.VarChar,3).Value=p.TipoDocumento;cmd.Parameters.Add("@Numero",SqlDbType.VarChar,20).Value=p.NumeroDocumento;cmd.Parameters.Add("@Nombres",SqlDbType.NVarChar,100).Value=p.Nombres;cmd.Parameters.Add("@Apellidos",SqlDbType.NVarChar,100).Value=p.Apellidos;cmd.Parameters.Add("@Nacimiento",SqlDbType.Date).Value=(object)p.FechaNacimiento??DBNull.Value;cmd.Parameters.Add("@Telefono",SqlDbType.VarChar,20).Value=(object)p.Telefono??DBNull.Value;cmd.Parameters.Add("@Correo",SqlDbType.NVarChar,150).Value=(object)p.CorreoPersonal??DBNull.Value;if(!nuevo)cmd.Parameters.Add("@EstaActivo",SqlDbType.Bit).Value=p.EstaActivo;cmd.ExecuteNonQuery();}
        }
        private static void Ejecutar(string sql,Action<SqlParameterCollection> parametros){using(SqlConnection cn=Conexion.Crear())using(SqlCommand cmd=new SqlCommand(sql,cn)){parametros(cmd.Parameters);cn.Open();cmd.ExecuteNonQuery();}}
        private static void EjecutarTransaccion(Action<SqlConnection,SqlTransaction> accion)
        {
            using(SqlConnection cn=Conexion.Crear())
            {
                cn.Open();using(SqlTransaction tx=cn.BeginTransaction(IsolationLevel.Serializable))
                {
                    bool confirmado=false;
                    try { accion(cn,tx);tx.Commit();confirmado=true; }
                    finally { if(!confirmado)tx.Rollback(); }
                }
            }
        }
    }
}

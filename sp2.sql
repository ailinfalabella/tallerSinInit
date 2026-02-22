          
          
-- muestra las presentaciones (requer_hist ) segun si esta OK o no LA PRESENTACION (OK_PRES)                          
-- (SIN TENER EN CUENTA SI NO ES NECESARIO EL DOCUMENTO PARA EL INGRESO)             
          
--exec proc_Contratistas_Contratistas_Informes_VerRequerHist_Agenda_OK_PRES 5018229, '%%','%%',-1, '20240201', '20250101', -1, -1, 1          
                          
CREATE PROCEDURE [dbo].[proc_Contratistas_Contratistas_Informes_VerRequerHist_Agenda_OK_PRES_ConLog2]                          
 @ID_EmpleadoLogueado int,                          
 @Razon varchar(100),                          
 @EmpleadoPatente varchar(100),                          
 @tipoReq  int,                          
 @pdesde       datetime,                          
 @phasta       datetime,                          
 @PageNum  INT,                           
 @PageSize  INT,                          
 @Excel INT                          
AS                           
Begin                              
SET NOCOUNT ON                          
--SET ANSI_WARNINGS OFF   -- si se pone en OFF no funcionan los logs        
        
-- Log: Iniciar corrida         
DECLARE @run_id BIGINT;        
EXEC dbo.usp_log_run_start        
    @root_proc_name = N'[proc_Contratistas_Contratistas_Informes_VerRequerHist_Agenda_OK_PRES_ConLog2]',        
    @run_id         = @run_id OUTPUT;        
        
BEGIN TRY        
-- Log: guarda entrada                          
DECLARE @entries_text NVARCHAR(MAX);        
DECLARE @this_proc SYSNAME = OBJECT_NAME(@@PROCID);      
      
SET @entries_text =        
      N'ID_EmpleadoLogueado=' + CONVERT(NVARCHAR(20), @ID_EmpleadoLogueado) + N'; '        
    + N'Razon=''' + REPLACE(ISNULL(@Razon, N''), '''', '''''') + N'''; '        
    + N'EmpleadoPatente=''' + REPLACE(ISNULL(@EmpleadoPatente, N''), '''', '''''') + N'''; '        
    + N'tipoReq=' + CONVERT(NVARCHAR(20), @tipoReq) + N'; '        
    + N'pdesde=''' + CONVERT(NVARCHAR(8), @pdesde, 112) + N'''; '        
    + N'phasta=''' + CONVERT(NVARCHAR(8), @phasta, 112) + N'''; '        
    + N'PageNum=' + CONVERT(NVARCHAR(10), @PageNum) + N'; '        
    + N'PageSize=' + CONVERT(NVARCHAR(10), @PageSize) + N'; '        
    + N'Excel=' + CONVERT(NVARCHAR(10), @Excel);        
        
DECLARE @EntradaVacia dbo.Tipo_Entradas; -- si o si debe crearse aunque esté vacía para enviarla        
EXEC dbo.usp_log_run_update_entries        
    @Entradas       = @EntradaVacia,   -- TVP vacío (obligatorio aunque no se use)        
    @entries_text   = @entries_text,           
    @entries_count  = 1,        
    @run_id         = @run_id;        
        
EXEC usp_log_step @proc_name = @this_proc, @msg = N'01 - Creacion tablas temporales y definicion variables';      
          
declare                            
@Cantreg     int,                          
@CantPaginas int,                          
@PagDesde    int,                          
@PagHasta    int,                          
@desde      varchar(10),                          
@hasta      varchar(10),                      
@ID_Subperfil int ,  
@desde_date date,        
@hasta_date date,        
@desde_primer_dia date,        
@hasta_ultimo_dia date      
                          
set @desde = Convert(varchar, @pdesde, 112)                          
set @hasta = Convert(varchar, @phasta, 112)        
SET @desde_date = CONVERT(date, @pdesde)        
SET @hasta_date = CONVERT(date, @phasta)      
SET @desde_primer_dia = DATEFROMPARTS(YEAR(@desde_date), MONTH(@desde_date), 1)        
SET @hasta_ultimo_dia = EOMONTH(@hasta_date)       
  
 create table #fechas                          
 (periodo datetime, col  varchar(2))                          
                          
 INSERT INTO #fechas values (@desde, '1' )                          
 INSERT INTO #fechas values (dateadd(mm, 1, @desde ), '2')                          
 INSERT INTO #fechas values (dateadd(mm, 2, @desde ), '3')                          
 INSERT INTO #fechas values (dateadd(mm, 3, @desde ), '4')                          
 INSERT INTO #fechas values (dateadd(mm, 4, @desde ), '5')                          
 INSERT INTO #fechas values (dateadd(mm, 5, @desde ), '6')                          
 INSERT INTO #fechas values (dateadd(mm, 6, @desde ), '7')                          
 INSERT INTO #fechas values (dateadd(mm, 7, @desde ), '8')                          
 INSERT INTO #fechas values (dateadd(mm, 8, @desde ), '9')                   
 INSERT INTO #fechas values (dateadd(mm, 9, @desde ), '10')                          
 INSERT INTO #fechas values (dateadd(mm, 10, @desde ), '11')                          
 INSERT INTO #fechas values (dateadd(mm, 11, @desde ), '12')                          
                          
                          
  create table #datos                          
  (ID_Entidad int,                  
  Razon varchar(4000),                           
  TipoReq varchar(4000),                           
  tipoRequerimiento int,                          
  FPresentacion datetime,                          
  FVencimiento datetime,                          
  ID_Requer_Hist int,                           
  ID int ,                           
  Dato varchar(4000),                           
  observacion  varchar(4000),                           
  ID_Requerimiento int,                           
  docum varchar(4000),                           
  ID_dependede int,                          
  Vigencia int,                          
  ConNomina varchar(1),                          
  ok int,                      
  ID_Padre int,                      
  Tipo char(1))                          
                          
                       
SELECT @ID_Subperfil = ID_Contratistas_Subperfil FROM Empleado WHERE ID_Empleado = @ID_EmpleadoLogueado                      
      
EXEC usp_log_step @proc_name = @this_proc, @msg = N'02 - Carga de tabla AUX';                          
                            
SELECT DISTINCT        
    v.tipo,        
    v.Nombre AS TipoReq,        
    v.ID_tipoRequerimiento,        
    v.ID_Requerimiento,        
    v.ID_Requer_Hist,        
    v.FPresentacion,        
    v.FVencimiento,        
    v.ID_Entidad,        
    v.ID_Entidad_Padre,        
    v.ID_Empleado,        
    ID_PerteneceV,        
    v.id_deposito,        
    '' as Dato,        
    v.observacion,        
    '' as docum,        
    ISNULL(v.ID_Requer_hist_dependede, 0) AS ID_dependede,        
    v.Vigencia,        
    ISNULL(v.ConNomina, '0') as ConNomina,        
    ISNULL(v.paraDesvinculacion, 0) as paraDesvinculacion,        
    v.ok_Pres,        
    e.Razon,        
    e.ID_Padre        
INTO #aux        
FROM vi_Contratistas_tiporeq_req_rh v        
INNER JOIN Contratistas_ReqxPlanta rxp        
    ON rxp.ID_Requerimiento = v.ID_Requerimiento        
    AND rxp.Estado <> 'X'        
INNER JOIN Contratistas_TipoReqxPlanta trxp        
    ON trxp.Id_TipoRequerimiento = v.Id_TipoRequerimiento        
    AND rxp.ID_Planta = trxp.ID_Planta        
INNER JOIN EmpleadoxPlanta expl        
    ON trxp.ID_Planta = expl.ID_Planta        
    AND expl.ID_Empleado = @ID_EmpleadoLogueado        
    AND expl.Activo = 1        
INNER JOIN Contratistas_TipoReqxSubPerfil trxs        
    ON trxs.Id_TipoRequerimiento = v.Id_TipoRequerimiento        
    AND trxs.ID_SubPerfil = @ID_Subperfil        
    AND trxs.ver = 1        
INNER JOIN Entidad e        
    ON e.ID_Entidad = v.ID_Entidad        
    AND (        
        @Razon = '%%'        
        OR ISNULL(e.razon, '') LIKE @Razon        
        OR ISNULL(e.nombre, '') LIKE @Razon        
    )        
WHERE (@tipoReq = -1 OR v.ID_tipoRequerimiento = @tipoReq)        
    AND (        
        (v.fpresentacion >= @desde_primer_dia AND v.fpresentacion <= @hasta_ultimo_dia)        
        OR (v.fvencimiento >= @desde_primer_dia AND v.fvencimiento <= @hasta_ultimo_dia)        
        OR (v.fpresentacion < @desde_primer_dia AND v.fvencimiento > @hasta_ultimo_dia)        
    )        
    AND v.tipoPresentacion <> 'F'         
                    
EXEC usp_log_step @rows_override = @@ROWCOUNT, @proc_name = @this_proc, @msg = N'03 - Carga de tabla #Datos de Empresa';        
      
 INSERT INTO #Datos                          
 (ID_Entidad, Razon, TipoReq,tipoRequerimiento, FPresentacion, FVencimiento,                           
 ID_Requer_Hist, ID, Dato, observacion, ID_Requerimiento, docum,                          
 ID_dependede,Vigencia,ConNomina,ok, ID_Padre, Tipo)                          
 SELECT distinct v.ID_Entidad, v.Razon, v.TipoReq,v.ID_tipoRequerimiento, v.FPresentacion, v.FVencimiento,                           
  v.ID_Requer_Hist, id_entidad as ID, Dato, v.observacion, v.ID_Requerimiento, '' as docum,                          
  v.ID_dependede,v.Vigencia,V.ConNomina,v.ok_Pres , ID_Padre, Tipo                         
 FROM  #aux v                
 WHERE  Tipo = 'E'                           
         AND   IsNull(v.ConNomina, '') = '0'                    
                   
EXEC usp_log_step @rows_override = @@ROWCOUNT, @proc_name = @this_proc, @msg = N'04 - Carga de tabla #Datos de Empleado';                            
 INSERT INTO #Datos                          
 (ID_Entidad, Razon, TipoReq, tipoRequerimiento, FPresentacion, FVencimiento,                           
 ID_Requer_Hist, ID, Dato, observacion, ID_Requerimiento, docum,                          
 ID_dependede,Vigencia,ConNomina,ok, ID_Padre, Tipo)                          
 SELECT distinct v.ID_Entidad, v.Razon, v.TipoReq,v.ID_tipoRequerimiento, v.FPresentacion, v.FVencimiento,                           
  v.ID_Requer_Hist, emp.ID_Empleado as ID, emp.nombrecompleto as Dato, v.observacion, v.ID_Requerimiento, emp.DNI as docum,                          
  v.ID_dependede,v.Vigencia,v.ConNomina,v.ok_Pres  , ID_Padre, Tipo                        
 FROM   #aux v                          
 INNER JOIN vi_per_pert_emp emp                       
    ON emp.ID_Empleado = v.ID_Empleado                          
     AND emp.nombrecompleto LIKE @EmpleadoPatente                      
     AND (emp.Activo = 1  OR  (emp.Activo = 0 OR v.paraDesvinculacion = 1))                      
                           
 EXEC usp_log_step @rows_override = @@ROWCOUNT, @proc_name = @this_proc, @msg = N'05 - Carga de tabla #Datos de Vehiculo';                          
 INSERT INTO #Datos                          
 (ID_Entidad, Razon, TipoReq,tipoRequerimiento, FPresentacion, FVencimiento,                           
 ID_Requer_Hist, ID, Dato, observacion, ID_Requerimiento, docum,                          
 ID_dependede,Vigencia,ConNomina,ok, ID_Padre, Tipo)                        
 SELECT distinct v.ID_Entidad, v.Razon, v.TipoReq, v.ID_tipoRequerimiento, v.FPresentacion, v.FVencimiento,                           
  v.ID_Requer_Hist, perv.ID_PerteneceV as ID, ltrim(rtrim(perv.marca)) + ' - ' + ltrim(rtrim(perv.Patente)) as Dato,                           
  v.observacion, v.ID_Requerimiento, '' as docum,                          
  v.ID_dependede,v.Vigencia,v.ConNomina,v.ok_Pres   , ID_Padre, Tipo                       
 FROM   #aux v                           
 INNER JOIN vi_per_pert_veh perv                       
    ON perv.ID_PerteneceV = v.ID_PerteneceV                          
    AND ((isnull(perv.Marca, '') LIKE @EmpleadoPatente) OR (isnull(perv.Patente,'') LIKE @EmpleadoPatente))              
               
 EXEC usp_log_step @rows_override = @@ROWCOUNT, @proc_name = @this_proc, @msg = N'06 - Carga de tabla #Datos de Deposito';               
 INSERT INTO #Datos                    
 (ID_Entidad, Razon, TipoReq, TipoRequerimiento, FPresentacion, FVencimiento,                     
 ID_Requer_Hist, ID, Dato, observacion, ID_Requerimiento, docum,                    
 ID_dependede,Vigencia,ConNomina,ok, ID_Padre, Tipo)                    
 select distinct v.ID_Entidad, v.Razon, v.TipoReq,v.Id_TipoRequerimiento, v.FPresentacion, v.FVencimiento,                     
   v.ID_Requer_Hist, v.ID_Deposito as ID, IsNull(d.Nombre, '') + ' - ' + isnull(d.domicilio, '') + ' ' + isnull(d.localidad, '') as Dato, v.observacion, v.ID_Requerimiento, '' as docum,                    
   v.ID_dependede,v.Vigencia,v.ConNomina,v.ok_Pres , v.ID_Padre, v.Tipo                   
 from   #aux v                    
   inner join contratistas_Deposito d on d.ID_Deposito = v.ID_Deposito       
 where   ((isnull(d.Nombre, '') LIKE @EmpleadoPatente) or (isnull(d.Codigo,'') LIKE @EmpleadoPatente))                      
 --and        ((isnull(e.razon, '') LIKE @Razon) or (isnull(e.nombre,'') LIKE @Razon))                
 and   isnull(d.Activo,0) = 1                     
                          
 EXEC usp_log_step @rows_override = @@ROWCOUNT, @proc_name = @this_proc, @msg = N'07 - Actualizo tabla #Datos';                        
 UPDATE  d                      
 SET     d.ID_Entidad = e.ID_Entidad,                      
   d.Razon = e.Razon ,                      
   d.Dato = isnull(dato, '') +   case when tipo = 'P' or Tipo = 'V' or Tipo = 'E' then  ' (Subcontratista: ' + IsNull(d.Razon, '') + ')' end                       
 FROM    #Datos d, Entidad e                      
 WHERE   d.ID_Padre <> d.ID_Entidad                      
 AND     d.ID_Padre = e.ID_Entidad                      
                      
                           
 EXEC usp_log_step @rows_override = @@ROWCOUNT, @proc_name = @this_proc, @msg = N'08 - Carga de tabla #tmp2';                            
 SELECT  ROW_NUMBER() OVER(ORDER BY RAZON, Dato, TipoReq) AS RowNum,                          
   tmp.ID_Entidad,                          
   tmp.RAzon,                           
   tmp.TipoReq,                           
   tmp.Fpresentacion,                          
   tmp.Fvencimiento,                          
   tmp.ID_Requer_Hist,                          
   tmp.ID,                          
   tmp.Dato,                          
   tmp.observacion,                          
   tmp.ID_Requerimiento,                          
            tmp.Docum,                          
   tmp.ID_dependede,                          
   tmp.Vigencia,                          
   tmp.ConNomina,                          
   tmp.ok                          
 INTO   #tmp2                          
 FROM   #datos  tmp                          
 ORDER BY 3, 10, 4                          
                          
 EXEC usp_log_step @rows_override = @@ROWCOUNT, @proc_name = @this_proc, @msg = N'09 - Carga @cantReg';                           
 SELECT @cantReg = Count(1)                          
 FROM   #datos                          
                           
 if (@PageNum = -1 AND @PageSize = -1)                          
BEGIN      
    EXEC usp_log_step @rows_override = @@ROWCOUNT, @proc_name = @this_proc, @msg = N'10.A - Carga variables';        
    SELECT @PagDesde = 1,                          
            @PagHasta = @cantReg,                          
            @CantPaginas = 0      
END      
ELSE                           
BEGIN        
    EXEC usp_log_step @rows_override = @@ROWCOUNT, @proc_name = @this_proc, @msg = N'10.B - Carga variables';        
    SELECT @CantPaginas = case when (@cantReg % @PageSize) = 0 then @cantReg / @PageSize else (@cantReg / @PageSize) +1 end                          
                           
    if (@PageNum = -1)                     
    BEGIN          
        EXEC usp_log_step @rows_override = @@ROWCOUNT, @proc_name = @this_proc, @msg = N'10.B.2 - Carga variables';      
        SELECT @PageNum =  @CantPaginas                          
        SELECT @PagDesde = (@PageNum - 1) * @PageSize + 1 , @PagHasta = @PageNum * @PageSize                          
    END            
END      
      
EXEC usp_log_step @rows_override = @@ROWCOUNT, @proc_name = @this_proc, @msg = N'11 - Crear temporal #datosTemp';        
                                
create table #datosTemp                          
 ( cantreg int,                          
 CantPaginas int,                          
  orden int,                          
  ID_Entidad int,                       
  Razon varchar(4000),                           
  TipoReq varchar(4000),                           
  FPresentacion datetime,                          
  FVencimiento datetime,                          
  ID_Requer_Hist int,                           
  ID int ,                           
  Dato varchar(4000),                           
  observacion  varchar(4000),                      
  ID_Requerimiento int,                           
  docum varchar(4000),                           
  ID_dependede int,                          
  Vigencia int,                          
  ConNomina varchar(1),                          
  ok int )           
        
EXEC usp_log_step @rows_override = @@ROWCOUNT, @proc_name = @this_proc, @msg = N'12 - PRIMER Insert en #datosTemp';        
INSERT INTO #datosTemp                          
 SELECT   distinct                           
   @Cantreg as cantreg,                           
   @CantPaginas as CantPaginas,                           
   0 as orden,                          
   tmp.ID_Entidad,                          
   tmp.Razon,                           
   '' as TipoReq,                           
   '' as Fpresentacion,                          
   '' as Fvencimiento,                          
   0 as  ID_Requer_Hist,                          
   '' as ID,                          
   '' as Dato,                          
   '' as observacion,                           
      0  as ID_Requerimiento,                          
            '' as Docum ,                          
   0 as ID_dependede,                          
   0 as Vigencia,                          
   '' as ConNomina,                          
   0 as ok                                              
 FROM   #tmp2 tmp                          
 WHERE  RowNum BETWEEN @PagDesde AND @PagHasta                
      
EXEC usp_log_step @rows_override = @@ROWCOUNT, @proc_name = @this_proc, @msg = N'13 - SEGUNDO Insert en #datosTemp';      
-- union                          
INSERT INTO #datosTemp                          
 SELECT  distinct                          
   @Cantreg as cantreg,                           
   @CantPaginas as CantPaginas,                           
   1 as orden,                          
   tmp.ID_Entidad,                          
   tmp.razon,                           
   '' as TipoReq,                           
   '' as Fpresentacion,                          
   '' as Fvencimiento,                          
   0 as  ID_Requer_Hist,                          
   '' as ID,                          
   tmp.dato,                          
   '' as observacion,                           
      0  as ID_Requerimiento,                          
            '' as Docum ,                          
   0 as ID_dependede,                          
   0 as Vigencia,                          
   '' as ConNomina,                          
   0 as ok                          
 FROM   #tmp2 tmp                          
 WHERE  RowNum BETWEEN @PagDesde AND @PagHasta AND Dato != ''            
       
EXEC usp_log_step @rows_override = @@ROWCOUNT, @proc_name = @this_proc, @msg = N'14 - TERCER Insert en #datosTemp';      
-- union                          
INSERT INTO #datosTemp                          
 SELECT  @Cantreg as cantreg,                           
  @CantPaginas as CantPaginas,                           
   2,                          
   tmp.ID_Entidad,                          
   tmp.RAzon,                           
   tmp.TipoReq,                           
   dbo.primer_dia_del_mes(tmp.fpresentacion) as Fpresentacion,                          
   dbo.primer_dia_del_mes(tmp.fvencimiento) as Fvencimiento,                          
   tmp.ID_Requer_Hist,                          
   tmp.ID,                          
   isnull(tmp.Dato, ''),                          
   tmp.observacion,                           
      tmp.ID_Requerimiento,                          
            tmp.Docum ,                          
   tmp.ID_dependede,             
   tmp.Vigencia,                          
   tmp.ConNomina,                          
   tmp.OK                          
 FROM   #tmp2 tmp                          
  WHERE  RowNum BETWEEN @PagDesde AND @PagHasta                          
 ORDER BY 5,12,3,6                          
       
if (@Excel=0)                          
BEGIN      
     EXEC usp_log_step @rows_override = @@ROWCOUNT, @proc_name = @this_proc, @msg = N'15.A - Select con excel=0 ';      
      
    SELECT *                          
    FROM                           
    (                          
    SELECT cantreg,CantPaginas,orden,razon,dato,                          
    case when orden=0 then Razon else case when orden=1 then dato else tiporeq end end as TipoReq,                           
    case when orden=2 then col else null end as mes,                           
    case when periodo >= fpresentacion  AND periodo <= fvencimiento     
        then ok     
        else null    
    end as colOR           
    FROM #datosTemp, #FECHAS                           
                               
    ) src                          
    pivot                          
    (                          
    min(color)                          
    fOR mes in ([1], [2], [3],[4], [5], [6],[7], [8], [9],[10], [11], [12])                          
    ) piv                          
    order by 4,5,3,6;                          
end                          
else                          
begin            
    EXEC usp_log_step @rows_override = @@ROWCOUNT, @proc_name = @this_proc, @msg = N'15.B - Select con excel<>0 INTO #tmpexcel';      
      
    SELECT *                          
    Into #tmpexcel                          
    FROM                           
    (                          
    SELECT cantreg,CantPaginas,orden,razon,dato,                          
    case when orden=0 then Razon else case when orden=1 then dato else tiporeq end end as TipoReq,                           
    case when orden=2 then col else null end as mes,                           
    case when periodo >= fpresentacion  AND periodo <= fvencimiento then ok else null end as colOR                          
    FROM #datosTemp, #FECHAS                           
                               
    ) src                          
    pivot                          
    (                          
    min(color)                          
    fOR mes in ([1], [2], [3],[4], [5], [6],[7], [8], [9],[10], [11], [12])                          
    ) piv                          
    order by 4,5,3,6;                          
                          
    EXEC usp_log_step @rows_override = @@ROWCOUNT, @proc_name = @this_proc, @msg = N'15.B.2 - Select con meses';      
           
    SELECT  razon Nombre,dato , TipoReq Requerimiento, isnull([1],0) as Enero,isnull([2],0) as Febrero, isnull([3],0) as Marzo, isnull([4],0) as Abril, isnull([5],0) as Mayo,                          
    isnull([6],0) as Junio, isnull([7],0) as Julio, isnull([8],0) as Agosto,                          
    isnull([9],0) as Septiembre, isnull([10],0) as Octubre , isnull([11],0) as Noviembre, isnull([12],0) as Diciembre  FROM #tmpexcel                          
    WHERE orden =2             
          
    EXEC usp_log_step @rows_override = @@ROWCOUNT, @proc_name = @this_proc, @msg = N'15.B.3 - Drop  #tmpExcel';      
    drop table #tmpExcel                          
end               
      
EXEC usp_log_step @rows_override = @@ROWCOUNT, @proc_name = @this_proc, @msg = N'16 - Drop  #tmp2';      
drop table #tmp2    
    
EXEC usp_log_step @rows_override = @@ROWCOUNT,@proc_name = @this_proc,@msg = N'FIN', @finalize = 1;    
EXEC dbo.usp_log_run_finish @status = 'O'        
        
END TRY        
BEGIN CATCH        
    -- Registrar error        
    EXEC dbo.usp_log_run_error        
            @msg = N'Error en corrida principal',        
            @run_id     = @run_id;        
        
    -- Finalizar con error        
    EXEC dbo.usp_log_run_finish @status = 'E'  -- E = Error        
        
END CATCH        
        
end                           
                    
/*___                          
execute [proc_Contratistas_Contratistas_Informes_VerRequerHist_Agenda_OK_PRES]                       
 @ID_EmpleadoLogueado  = 5018230, --                          
 @Razon       = '%%',                          
 @EmpleadoPatente  = "%%",                          
 @tipoReq  = -1,                          
 @pdesde = '20221001',                          
 @phasta = '20230901',      
 @PageNum  = 1,                          
 @PageSize    = 300,                          
 @Excel=0                          
--SELECT * FROM planta WHERE id_entidad = 1                          
SELECT * FROM Subconxent                          
SELECT * FROM entidad WHERE id_entidad in (187, 143,752)                          
SELECT * FROM Contratistas_TipoRequerimiento WHERE tiporequerimiento = 38                          
SELECT * FROM Contratistas_Requerimiento WHERE id_requerimiento = 13447                          
___*/ 
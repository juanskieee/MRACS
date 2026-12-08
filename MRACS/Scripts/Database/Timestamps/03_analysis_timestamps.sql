-- MRACS: 10 analysis save timestamps. SQL Server 2017.
-- Run ONLY after the compatible Excel-export application is deployed and tested.
-- Review/test on isolated QC_DB first; DBA-approved window and backups required on live.
-- Set both values explicitly; default refuses all changes. Execute entire script in one window.
-- APPLY: add 10 nullable DATETIME columns and extend existing procedure assignments.
-- ROLLBACK: restore original procedure bodies; retain columns and captured dates.
-- Keep compatible Excel-export code deployed after rollback (columns remain).
SET NOCOUNT ON;
SET XACT_ABORT ON;
SET LOCK_TIMEOUT 3000;
SET DEADLOCK_PRIORITY LOW;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;

DECLARE @ExpectedServer sysname = N'REPLACE_WITH_VERIFIED_SERVER';
DECLARE @Action varchar(8) = 'REVIEW'; -- APPLY or ROLLBACK
IF @ExpectedServer IS NULL OR @ExpectedServer = N'REPLACE_WITH_VERIFIED_SERVER'
   OR ISNULL(CONVERT(sysname, SERVERPROPERTY('ServerName')), N'') <> @ExpectedServer
   OR ISNULL(@@SERVERNAME, N'') <> @ExpectedServer
   OR DB_NAME() <> N'QC_DB'
   OR @Action IS NULL OR @Action NOT IN ('APPLY', 'ROLLBACK')
    THROW 51000, 'Stop: verify server, QC_DB and action before running.', 1;

IF @@TRANCOUNT <> 0
    THROW 51001, 'Run in a fresh query window without an open transaction.', 1;

DECLARE @Columns TABLE (Name sysname PRIMARY KEY, ExpectedColumnId int NOT NULL);
INSERT @Columns VALUES
    (N'png_dateupdated', 217),
    (N'ong_dateupdated', 218),
    (N'ft_a1_dateupdated', 219),
    (N'ft_a2_dateupdated', 220),
    (N'ft_a3_dateupdated', 221),
    (N'ft_a4_dateupdated', 222),
    (N'ft_a5_dateupdated', 223),
    (N'tp_dateupdated', 224),
    (N'tp_dateupdated1', 225),
    (N'tpm_dateupdated', 226);

-- Definitions captured from the December 8 schema export, cross-checked with live preflight.
-- Preserve original procedure signatures, predicates, inspection assignments and settings.
DECLARE @Procedures TABLE
(
    Name sysname PRIMARY KEY,
    OriginalDefinition nvarchar(max) NOT NULL,
    OriginalAssignment nvarchar(300) NOT NULL,
    UpdatedAssignment nvarchar(300) NOT NULL
);
INSERT @Procedures VALUES
(N'sp_UPDATE_FT_A1_MRACS_DEKI_VIS', N'-- =============================================
-- Author:		vincent
-- Create date: 7/6/2024
-- Description:	nakalagay na sa name
-- =============================================
CREATE PROCEDURE [dbo].[sp_UPDATE_FT_A1_MRACS_DEKI_VIS]
	-- Add the parameters for the stored procedure here
	@lotnumber as varchar(10),
	@status as varchar(10),
	@ft_a1_actqty as int,
	@ft_a1_deki_f as datetime,
	@ft_a1_v_pn as int,
	@ft_a1_v_n as int,
	--@png_xray_pn as int,
	--@png_xray_n as int,
	--@png_sat_pn as int,
	--@png_sat_n as int,
	--@png_decap_pn as int,
	--@png_decap_n as int,
	--@png_analysis_by as int,
	@ft_a1_updated_by as int,
	@ft_a1_dateupdated as datetime



AS
BEGIN
 


UPDATE [dbo].[MRACS_data]
   SET [status] = @status
      ,[deki_ks_qty] = @ft_a1_actqty
	  ,[ft_a1_deki_f] = @ft_a1_deki_f
      ,[deki_pn] =   @ft_a1_v_pn
	  ,[deki_n] =    @ft_a1_v_n
	  --,[png_xray_pn] = @png_xray_pn 
	  --,[png_xray_n] = @png_xray_n 
	  --,[png_sat_pn] = @png_sat_pn 
	  --,[png_sat_n] = @png_sat_n 
	  --,[png_decap_pn] = @png_decap_pn
	  --,[png_decap_n] = @png_decap_n 
   --   ,[png_analysis_by] = @png_analysis_by 
      ,[ft_a1_updated_by] = @ft_a1_updated_by 
	  ,[last_update] =      @ft_a1_dateupdated
     
 WHERE lotnumber = @lotnumber

END', N',[last_update] =      @ft_a1_dateupdated', N',[last_update] =      @ft_a1_dateupdated
	  ,[ft_a1_dateupdated] = @ft_a1_dateupdated'),
(N'sp_UPDATE_FT_A1_MRACS_XSD', N'-- =============================================
-- Author:		vincent
-- Create date: 7/6/2024
-- Description:	nakalagay na sa name
-- =============================================
CREATE PROCEDURE [dbo].[sp_UPDATE_FT_A1_MRACS_XSD]
	-- Add the parameters for the stored procedure here
	@lotnumber as varchar(10),
	@status as varchar(10),
	--@png_actqty as int,
	--@png_deki_f as datetime,
	--@png_v_pn as int,
	--@png_v_n as int,
	@ft_a1_v_pn as int, --add by 13486
	@ft_a1_v_n as int, -- add by 13486
	--@ft_a1_xray_pn as int,
	--@ft_a1_xray_n as int,
	@ft_a1_sat_pn as int,
	@ft_a1_sat_n as int,
	@ft_a1_decap_pn as int,
	@ft_a1_decap_n as int,
	@ft_a1_analysis_by as int,
	@ft_a1_updated_by as int,
	@ft_a1_dateupdated as datetime

	,@ft_a1_xray_insp  as int
	,@ft_a1_sat_insp   as int
	,@ft_a1_decap_insp as int
	,@ft_a1_aucut      as varchar(max) 
	,@ft_a1_shori      as varchar(max)
	,@ft_a1_wbnashi    as varchar(max)
	,@ft_a1_pnashi     as varchar(max)
	,@ft_a1_good       as varchar(max)
	,@ft_a1_defect     as varchar(max)


AS
BEGIN
 


UPDATE [dbo].[MRACS_data]
   SET [status] = @status
   --   ,[png_actqty] = @png_actqty
	  --,[png_deki_f] = @png_deki_f
   --   ,[png_v_pn] = @png_v_pn
	  --,[png_v_n] = @png_v_n
	  ,[ft_a1_v_pn] =		 @ft_a1_v_pn --add by 13486
	  ,[ft_a1_v_n] =		 @ft_a1_v_n --add by 13486
	  ,[ft_a1_sat_pn] =      @ft_a1_sat_pn 
	  ,[ft_a1_sat_n] =       @ft_a1_sat_n 
	  ,[ft_a1_decap_pn] =    @ft_a1_decap_pn
	  ,[ft_a1_decap_n] =     @ft_a1_decap_n 
      ,[ft_a1_analysis_by] = @ft_a1_analysis_by 
      ,[ft_a1_updated_by] =  @ft_a1_updated_by 
	  ,[last_update] =       @ft_a1_dateupdated
	  ,[ft_a1_xray_insp]   = @ft_a1_xray_insp 
	  ,[ft_a1_sat_insp]    = @ft_a1_sat_insp  
	  ,[ft_a1_decap_insp]  = @ft_a1_decap_insp
	  ,[ft_a1_aucut]       = @ft_a1_aucut     
	  ,[ft_a1_shori]       = @ft_a1_shori     
	  ,[ft_a1_wbnashi]     = @ft_a1_wbnashi   
	  ,[ft_a1_pnashi]      = @ft_a1_pnashi    
	  ,[ft_a1_good]        = @ft_a1_good      
	  ,[ft_a1_defect]      = @ft_a1_defect    
     
 WHERE lotnumber = @lotnumber

END', N',[last_update] =       @ft_a1_dateupdated', N',[last_update] =       @ft_a1_dateupdated
	  ,[ft_a1_dateupdated] = @ft_a1_dateupdated'),
(N'sp_UPDATE_FT_A2_MRACS_DEKI_VIS', N'-- =============================================
-- Author:		vincent
-- Create date: 7/6/2024
-- Description:	nakalagay na sa name
-- =============================================
CREATE PROCEDURE [dbo].[sp_UPDATE_FT_A2_MRACS_DEKI_VIS]
	-- Add the parameters for the stored procedure here
	@lotnumber as varchar(10),
	@status as varchar(10),
	@ft_a2_actqty as int,
	@ft_a2_deki_f as datetime,
	@ft_a2_v_pn as int,
	@ft_a2_v_n as int,
	--@pn2_xray_pn as int,
	--@pn2_xray_n as int,
	--@pn2_sat_pn as int,
	--@pn2_sat_n as int,
	--@pn2_decap_pn as int,
	--@pn2_decap_n as int,
	--@pn2_analysis_by as int,
	@ft_a2_updated_by as int,
	@ft_a2_dateupdated as datetime



AS
BEGIN
 


UPDATE [dbo].[MRACS_data]
   SET [status] = @status
      ,[deki_ks_qty] = @ft_a2_actqty
	  ,[ft_a2_deki_f] = @ft_a2_deki_f
      ,[deki_pn] =   @ft_a2_v_pn
	  ,[deki_n] =    @ft_a2_v_n
	  --,[pn2_xray_pn] = @png_xray_pn 
	  --,[pn2_xray_n] = @png_xray_n 
	  --,[pn2_sat_pn] = @png_sat_pn 
	  --,[pn2_sat_n] = @png_sat_n 
	  --,[pn2_decap_pn] = @png_decap_pn
	  --,[pn2_decap_n] = @png_decap_n 
   --   ,[pn2_analysis_by] = @png_analysis_by 
      ,[ft_a2_updated_by] = @ft_a2_updated_by 
	  ,[last_update] =      @ft_a2_dateupdated
     
 WHERE lotnumber = @lotnumber

END', N',[last_update] =      @ft_a2_dateupdated', N',[last_update] =      @ft_a2_dateupdated
	  ,[ft_a2_dateupdated] = @ft_a2_dateupdated'),
(N'sp_UPDATE_FT_A2_MRACS_XSD', N'-- =============================================
-- Author:		vincent
-- Create date: 7/6/2024
-- Description:	nakalagay na sa name
-- =============================================
CREATE PROCEDURE [dbo].[sp_UPDATE_FT_A2_MRACS_XSD]
	-- Add the parameters for the stored procedure here
	@lotnumber as varchar(10),
	@status as varchar(10),
	--@png_actqty as int,
	--@png_deki_f as datetime,
	--@png_v_pn as int,
	--@png_v_n as int,
	--@ft_a1_xray_pn as int,
	--@ft_a1_xray_n as int,
	@ft_a2_v_pn as int, --add by -13486
	@ft_a2_v_n as int, --add by -13486
	@ft_a2_sat_pn as int,
	@ft_a2_sat_n as int,
	@ft_a2_decap_pn as int,
	@ft_a2_decap_n as int,
	@ft_a2_analysis_by as int,
	@ft_a2_updated_by as int,
	@ft_a2_dateupdated as datetime
	,@ft_a2_xray_insp as int
	,@ft_a2_sat_insp   as int 
	,@ft_a2_decap_insp as int
	,@ft_a2_aucut     as varchar(max)
	,@ft_a2_shori     as varchar(max)
	,@ft_a2_wbnashi   as varchar(max)
	,@ft_a2_pnashi    as varchar(max)
	,@ft_a2_good      as varchar(max)
	,@ft_a2_defect    as varchar(max)
								 

AS
BEGIN
 


UPDATE [dbo].[MRACS_data]
   SET [status] = @status
   --   ,[png_actqty] = @png_actqty
	  --,[png_deki_f] = @png_deki_f
   --   ,[png_v_pn] = @png_v_pn
	  --,[png_v_n] = @png_v_n
	  ,[ft_a2_v_pn] =        @ft_a2_v_pn  --add by - 13486
	  ,[ft_a2_v_n] =        @ft_a2_v_n  --add by - 13486
	  ,[ft_a2_sat_pn] =      @ft_a2_sat_pn 
	  ,[ft_a2_sat_n] =       @ft_a2_sat_n 
	  ,[ft_a2_decap_pn] =    @ft_a2_decap_pn
	  ,[ft_a2_decap_n] =     @ft_a2_decap_n 
      ,[ft_a2_analysis_by] = @ft_a2_analysis_by 
      ,[ft_a2_updated_by] =  @ft_a2_updated_by 
	  ,[last_update] =       @ft_a2_dateupdated
	  ,[ft_a2_xray_insp]     =@ft_a2_xray_insp 
	  ,[ft_a2_sat_insp] 	=@ft_a2_sat_insp  
	  ,[ft_a2_decap_insp]	=@ft_a2_decap_insp
	  ,[ft_a2_aucut]     	=@ft_a2_aucut     
	  ,[ft_a2_shori]     	=@ft_a2_shori     
	  ,[ft_a2_wbnashi]  	=@ft_a2_wbnashi   
	  ,[ft_a2_pnashi]    	=@ft_a2_pnashi    
	  ,[ft_a2_good]      	=@ft_a2_good      
	  ,[ft_a2_defect]    	=@ft_a2_defect    
     
 WHERE lotnumber = @lotnumber

END', N',[last_update] =       @ft_a2_dateupdated', N',[last_update] =       @ft_a2_dateupdated
	  ,[ft_a2_dateupdated] = @ft_a2_dateupdated'),
(N'sp_UPDATE_FT_A3_MRACS_DEKI_VIS', N'-- =============================================
-- Author:		vincent
-- Create date: 7/6/2024
-- Description:	nakalagay na sa name
-- =============================================
CREATE PROCEDURE [dbo].[sp_UPDATE_FT_A3_MRACS_DEKI_VIS]
	-- Add the parameters for the stored procedure here
	@lotnumber as varchar(10),
	@status as varchar(10),
	@ft_a3_actqty as int,
	@ft_a3_deki_f as datetime,
	@ft_a3_v_pn as int,
	@ft_a3_v_n as int,
	--@pn3_xray_pn as int,
	--@pn3_xray_n as int,
	--@pn3_sat_pn as int,
	--@pn3_sat_n as int,
	--@pn3_decap_pn as int,
	--@pn3_decap_n as int,
	--@pn3_analysis_by as int,
	@ft_a3_updated_by as int,
	@ft_a3_dateupdated as datetime



AS
BEGIN
 


UPDATE [dbo].[MRACS_data]
   SET [status] = @status
      ,[deki_ks_qty] = @ft_a3_actqty
	  ,[ft_a3_deki_f] = @ft_a3_deki_f
      ,[deki_pn] =   @ft_a3_v_pn
	  ,[deki_n] =    @ft_a3_v_n
	  --,[pn3_xray_pn] = @png_xray_pn 
	  --,[pn3_xray_n] = @png_xray_n 
	  --,[pn3_sat_pn] = @png_sat_pn 
	  --,[pn3_sat_n] = @png_sat_n 
	  --,[pn3_decap_pn] = @png_decap_pn
	  --,[pn3_decap_n] = @png_decap_n 
   --   ,[pn3_analysis_by] = @png_analysis_by 
      ,[ft_a3_updated_by] = @ft_a3_updated_by 
	  ,[last_update] =      @ft_a3_dateupdated
     
 WHERE lotnumber = @lotnumber

END', N',[last_update] =      @ft_a3_dateupdated', N',[last_update] =      @ft_a3_dateupdated
	  ,[ft_a3_dateupdated] = @ft_a3_dateupdated'),
(N'sp_UPDATE_FT_A3_MRACS_XSD', N'-- =============================================
-- Author:		vincent
-- Create date: 7/6/2024
-- Description:	nakalagay na sa name
-- =============================================
CREATE PROCEDURE [dbo].[sp_UPDATE_FT_A3_MRACS_XSD]
	-- Add the parameters for the stored procedure here
	@lotnumber as varchar(10),
	@status as varchar(10),
	--@png_actqty as int,
	--@png_deki_f as datetime,
	@ft_a3_v_pn as int, --update by 13486
	@ft_a3_v_n as int, --update by 13486
	--@ft_a1_xray_pn as int,
	--@ft_a1_xray_n as int,
	@ft_a3_sat_pn as int,
	@ft_a3_sat_n as int,
	@ft_a3_decap_pn as int,
	@ft_a3_decap_n as int,
	@ft_a3_analysis_by as int,
	@ft_a3_updated_by as int,
	@ft_a3_dateupdated as datetime
	,@ft_a3_xray_insp as int
	,@ft_a3_sat_insp   as int 
	,@ft_a3_decap_insp as int
	,@ft_a3_aucut   as varchar(max)
	,@ft_a3_shori   as varchar(max)  
	,@ft_a3_wbnashi as varchar(max)  
	,@ft_a3_pnashi  as varchar(max)  
	,@ft_a3_good    as varchar(max)  
	,@ft_a3_defect  as varchar(max)  


AS
BEGIN
 


UPDATE [dbo].[MRACS_data]
   SET [status] = @status
   --   ,[png_actqty] = @png_actqty
	  --,[png_deki_f] = @png_deki_f
      ,[ft_a3_v_pn] = @ft_a3_v_pn --update by 13486
	  ,[ft_a3_v_n] = @ft_a3_v_n --update by 13486

	  ,[ft_a3_sat_pn] =      @ft_a3_sat_pn 
	  ,[ft_a3_sat_n] =       @ft_a3_sat_n 
	  ,[ft_a3_decap_pn] =    @ft_a3_decap_pn
	  ,[ft_a3_decap_n] =     @ft_a3_decap_n 
      ,[ft_a3_analysis_by] = @ft_a3_analysis_by 
      ,[ft_a3_updated_by] =  @ft_a3_updated_by 
	  ,[last_update] =       @ft_a3_dateupdated
	  ,[ft_a3_xray_insp]    =@ft_a3_xray_insp 
	  ,[ft_a3_sat_insp]    =@ft_a3_sat_insp  
	  ,[ft_a3_decap_insp]   =@ft_a3_decap_insp
	  ,[ft_a3_aucut]        =@ft_a3_aucut     
	  ,[ft_a3_shori]        =@ft_a3_shori     
	  ,[ft_a3_wbnashi]      =@ft_a3_wbnashi   
	  ,[ft_a3_pnashi]       =@ft_a3_pnashi    
	  ,[ft_a3_good]         =@ft_a3_good      
	  ,[ft_a3_defect]       =@ft_a3_defect    
     
 WHERE lotnumber = @lotnumber

END', N',[last_update] =       @ft_a3_dateupdated', N',[last_update] =       @ft_a3_dateupdated
	  ,[ft_a3_dateupdated] = @ft_a3_dateupdated'),
(N'sp_UPDATE_FT_A4_MRACS_DEKI_VIS', N'-- =============================================
-- Author:		vincent
-- Create date: 7/6/2024
-- Description:	nakalagay na sa name
-- =============================================
CREATE PROCEDURE [dbo].[sp_UPDATE_FT_A4_MRACS_DEKI_VIS]
	-- Add the parameters for the stored procedure here
	@lotnumber as varchar(10),
	@status as varchar(10),
	@ft_a4_actqty as int,
	@ft_a4_deki_f as datetime,
	@ft_a4_v_pn as int,
	@ft_a4_v_n as int,
	--@pn4_xray_pn as int,
	--@pn4_xray_n as int,
	--@pn4_sat_pn as int,
	--@pn4_sat_n as int,
	--@pn4_decap_pn as int,
	--@pn4_decap_n as int,
	--@pn4_analysis_by as int,
	@ft_a4_updated_by as int,
	@ft_a4_dateupdated as datetime



AS
BEGIN
 


UPDATE [dbo].[MRACS_data]
   SET [status] = @status
      ,[deki_ks_qty] = @ft_a4_actqty
	  ,[ft_a4_deki_f] = @ft_a4_deki_f
      ,[deki_pn] =   @ft_a4_v_pn
	  ,[deki_n] =    @ft_a4_v_n
	  --,[pn4_xray_pn] = @png_xray_pn 
	  --,[pn4_xray_n] = @png_xray_n 
	  --,[pn4_sat_pn] = @png_sat_pn 
	  --,[pn4_sat_n] = @png_sat_n 
	  --,[pn4_decap_pn] = @png_decap_pn
	  --,[pn4_decap_n] = @png_decap_n 
   --   ,[pn4_analysis_by] = @png_analysis_by 
      ,[ft_a4_updated_by] = @ft_a4_updated_by 
	  ,[last_update] =      @ft_a4_dateupdated
     
 WHERE lotnumber = @lotnumber

END', N',[last_update] =      @ft_a4_dateupdated', N',[last_update] =      @ft_a4_dateupdated
	  ,[ft_a4_dateupdated] = @ft_a4_dateupdated'),
(N'sp_UPDATE_FT_A4_MRACS_XSD', N'-- =============================================
-- Author:		vincent
-- Create date: 7/6/2024
-- Description:	nakalagay na sa name
-- =============================================
CREATE PROCEDURE [dbo].[sp_UPDATE_FT_A4_MRACS_XSD]
	-- Add the parameters for the stored procedure here
	@lotnumber as varchar(10),
	@status as varchar(10),
	--@png_actqty as int,
	--@png_deki_f as datetime,
	--@png_v_pn as int,
	--@png_v_n as int,
	--@ft_a1_xray_pn as int,
	--@ft_a1_xray_n as int,
	@ft_a4_v_pn as int, --add by - 13486
	@ft_a4_v_n as int, --add by - 13486
	@ft_a4_sat_pn as int,
	@ft_a4_sat_n as int,
	@ft_a4_decap_pn as int,
	@ft_a4_decap_n as int,
	@ft_a4_analysis_by as int,
	@ft_a4_updated_by as int,
	@ft_a4_dateupdated as datetime
	,@ft_a4_xray_insp   as int
	,@ft_a4_sat_insp    as int
	,@ft_a4_decap_insp  as int
	,@ft_a4_aucut     as varchar(max)
	,@ft_a4_shori     as varchar(max)
	,@ft_a4_wbnashi   as varchar(max)
	,@ft_a4_pnashi    as varchar(max)
	,@ft_a4_good      as varchar(max)
	,@ft_a4_defect    as varchar(max)


AS
BEGIN
 


UPDATE [dbo].[MRACS_data]
   SET [status] = @status
   --   ,[png_actqty] = @png_actqty
	  --,[png_deki_f] = @png_deki_f
   --   ,[png_v_pn] = @png_v_pn
	  --,[png_v_n] = @png_v_n
	  ,[ft_a4_v_pn] =      @ft_a4_v_pn  --add by - 13486
	  ,[ft_a4_v_n] =       @ft_a4_v_n  --add by - 13486
	  ,[ft_a4_sat_pn] =      @ft_a4_sat_pn 
	  ,[ft_a4_sat_n] =       @ft_a4_sat_n 
	  ,[ft_a4_decap_pn] =    @ft_a4_decap_pn
	  ,[ft_a4_decap_n] =     @ft_a4_decap_n 
      ,[ft_a4_analysis_by] = @ft_a4_analysis_by 
      ,[ft_a4_updated_by] =  @ft_a4_updated_by 
	  ,[last_update] =       @ft_a4_dateupdated
	  ,[ft_a4_xray_insp]   =@ft_a4_xray_insp 
	  ,[ft_a4_sat_insp]    =@ft_a4_sat_insp  
	  ,[ft_a4_decap_insp]  =@ft_a4_decap_insp
	  ,[ft_a4_aucut]       =@ft_a4_aucut     
	  ,[ft_a4_shori]       =@ft_a4_shori     
	  ,[ft_a4_wbnashi]     =@ft_a4_wbnashi   
	  ,[ft_a4_pnashi]      =@ft_a4_pnashi    
	  ,[ft_a4_good]        =@ft_a4_good      
	  ,[ft_a4_defect]      =@ft_a4_defect    
     
 WHERE lotnumber = @lotnumber

END', N',[last_update] =       @ft_a4_dateupdated', N',[last_update] =       @ft_a4_dateupdated
	  ,[ft_a4_dateupdated] = @ft_a4_dateupdated'),
(N'sp_UPDATE_FT_A5_MRACS_DEKI_VIS', N'-- =============================================
-- Author:		vincent
-- Create date: 7/6/2024
-- Description:	nakalagay na sa name
-- =============================================
CREATE PROCEDURE [dbo].[sp_UPDATE_FT_A5_MRACS_DEKI_VIS]
	-- Add the parameters for the stored procedure here
	@lotnumber as varchar(10),
	@status as varchar(10),
	@ft_a5_actqty as int,
	@ft_a5_deki_f as datetime,
	@ft_a5_v_pn as int,
	@ft_a5_v_n as int,
	--@pn5_xray_pn as int,
	--@pn5_xray_n as int,
	--@pn5_sat_pn as int,
	--@pn5_sat_n as int,
	--@pn5_decap_pn as int,
	--@pn5_decap_n as int,
	--@pn5_analysis_by as int,
	@ft_a5_updated_by as int,
	@ft_a5_dateupdated as datetime



AS
BEGIN
 


UPDATE [dbo].[MRACS_data]
   SET [status] = @status
      ,[deki_ks_qty] = @ft_a5_actqty
	  ,[ft_a5_deki_f] = @ft_a5_deki_f
      ,[deki_pn] =   @ft_a5_v_pn
	  ,[deki_n] =    @ft_a5_v_n
	  --,[pn5_xray_pn] = @png_xray_pn 
	  --,[pn5_xray_n] = @png_xray_n 
	  --,[pn5_sat_pn] = @png_sat_pn 
	  --,[pn5_sat_n] = @png_sat_n 
	  --,[pn5_decap_pn] = @png_decap_pn
	  --,[pn5_decap_n] = @png_decap_n 
   --   ,[pn5_analysis_by] = @png_analysis_by 
      ,[ft_a5_updated_by] = @ft_a5_updated_by 
	  ,[last_update] =      @ft_a5_dateupdated
     
 WHERE lotnumber = @lotnumber

END', N',[last_update] =      @ft_a5_dateupdated', N',[last_update] =      @ft_a5_dateupdated
	  ,[ft_a5_dateupdated] = @ft_a5_dateupdated'),
(N'sp_UPDATE_FT_A5_MRACS_XSD', N'-- =============================================
-- Author:		vincent
-- Create date: 7/6/2024
-- Description:	nakalagay na sa name
-- =============================================
CREATE PROCEDURE [dbo].[sp_UPDATE_FT_A5_MRACS_XSD]
	-- Add the parameters for the stored procedure here
	@lotnumber as varchar(10),
	@status as varchar(10),
	--@png_actqty as int,
	--@png_deki_f as datetime,
	--@png_v_pn as int,
	--@png_v_n as int,
	--@ft_a1_xray_pn as int,
	--@ft_a1_xray_n as int,
	@ft_a5_v_pn as int, --add by -13486
	@ft_a5_v_n as int, --add by -13486
	@ft_a5_sat_pn as int,
	@ft_a5_sat_n as int,
	@ft_a5_decap_pn as int,
	@ft_a5_decap_n as int,
	@ft_a5_analysis_by as int,
	@ft_a5_updated_by as int,
	@ft_a5_dateupdated as datetime
	,@ft_a5_xray_insp   as int
	,@ft_a5_sat_insp  	as int
	,@ft_a5_decap_insp	as int
	,@ft_a5_aucut     as varchar(max)
	,@ft_a5_shori     as varchar(max)
	,@ft_a5_wbnashi   as varchar(max)
	,@ft_a5_pnashi    as varchar(max)
	,@ft_a5_good      as varchar(max)
	,@ft_a5_defect    as varchar(max)


AS
BEGIN
 


UPDATE [dbo].[MRACS_data]
   SET [status] = @status
   --   ,[png_actqty] = @png_actqty
	  --,[png_deki_f] = @png_deki_f
   --   ,[png_v_pn] = @png_v_pn
	  --,[png_v_n] = @png_v_n
	  ,[ft_a5_v_pn] =		 @ft_a5_v_pn  --add by -13486
	  ,[ft_a5_v_n] =         @ft_a5_v_n  --add by -13486
	  ,[ft_a5_sat_pn] =      @ft_a5_sat_pn 
	  ,[ft_a5_sat_n] =       @ft_a5_sat_n 
	  ,[ft_a5_decap_pn] =    @ft_a5_decap_pn
	  ,[ft_a5_decap_n] =     @ft_a5_decap_n 
      ,[ft_a5_analysis_by] = @ft_a5_analysis_by 
      ,[ft_a5_updated_by] =  @ft_a5_updated_by 
	  ,[last_update] =       @ft_a5_dateupdated
	  ,[ft_a5_xray_insp]     =@ft_a5_xray_insp 
	  ,[ft_a5_sat_insp]  	=@ft_a5_sat_insp  
	  ,[ft_a5_decap_insp]	=@ft_a5_decap_insp
	  ,[ft_a5_aucut]     	=@ft_a5_aucut     
	  ,[ft_a5_shori]     	=@ft_a5_shori     
	  ,[ft_a5_wbnashi]   	=@ft_a5_wbnashi   
	  ,[ft_a5_pnashi]    	=@ft_a5_pnashi    
	  ,[ft_a5_good]      	=@ft_a5_good      
	  ,[ft_a5_defect]    	=@ft_a5_defect    
     
 WHERE lotnumber = @lotnumber

END', N',[last_update] =       @ft_a5_dateupdated', N',[last_update] =       @ft_a5_dateupdated
	  ,[ft_a5_dateupdated] = @ft_a5_dateupdated'),
(N'sp_UPDATE_OSNG_MRACS', N'-- =============================================
-- Author:		vincent
-- Create date: 7/6/2024
-- Description:	nakalagay na sa name
-- =============================================
CREATE PROCEDURE [dbo].[sp_UPDATE_OSNG_MRACS]
	-- Add the parameters for the stored procedure here
	@lotnumber as varchar(10),
	@status as varchar(10),
	@ong_actqty as int,
	@ong_deki_f as datetime,
	@ong_v_pn as int,
	@ong_v_n as int,
	@ong_xray_pn as int,
	@ong_xray_n as int,
	@ong_sat_pn as int,
	@ong_sat_n as int,
	@ong_decap_pn as int,
	@ong_decap_n as int,
	@ong_analysis_by as int,
	@ong_updated_by as int,
	@ong_dateupdated as datetime




AS
BEGIN
 


UPDATE [dbo].[MRACS_data]
   SET [status] = @status
      ,[ong_actqty] = @ong_actqty
	  ,[ong_deki_f] = @ong_deki_f
      ,[ong_v_pn] = @ong_v_pn
	  ,[ong_v_n] = @ong_v_n
	  ,[ong_xray_pn] = @ong_xray_pn 
	  ,[ong_xray_n] = @ong_xray_n 
	  ,[ong_sat_pn] = @ong_sat_pn 
	  ,[ong_sat_n] = @ong_sat_n 
	  ,[ong_decap_pn] = @ong_decap_pn
	  ,[ong_decap_n] = @ong_decap_n 
      ,[ong_analysis_by] = @ong_analysis_by 
      ,[ong_updated_by] = @ong_updated_by 
	  ,[ong_dateupdated] = @ong_dateupdated
 WHERE lotnumber = @lotnumber

END', N',[ong_dateupdated] = @ong_dateupdated', N',[ong_dateupdated] = @ong_dateupdated
	  ,[last_update] = @ong_dateupdated'),
(N'sp_UPDATE_OSNG_MRACS_DECAP', N'-- =============================================
-- Author:		vincent
-- Create date: 7/6/2024
-- Description:	nakalagay na sa name
-- =============================================
CREATE PROCEDURE [dbo].[sp_UPDATE_OSNG_MRACS_DECAP]
	-- Add the parameters for the stored procedure here
	@lotnumber as varchar(10),
	@status as varchar(10),
	--@ong_actqty as int,
	--@ong_deki_f as datetime,
	--@ong_v_pn as int,
	--@ong_v_n as int,
	--@ong_xray_pn as int,
	--@ong_xray_n as int,
	--@ong_sat_pn as int,
	--@ong_sat_n as int,
	@ong_decap_pn as int,
	@ong_decap_n as int,
	@ong_analysis_by as int,
	@ong_updated_by as int,
	@ong_dateupdated as datetime




AS
BEGIN
 


UPDATE [dbo].[MRACS_data]
   SET [status] = @status
   --   ,[ong_actqty] = @ong_actqty
	  --,[ong_deki_f] = @ong_deki_f
   --   ,[ong_v_pn] = @ong_v_pn
	  --,[ong_v_n] = @ong_v_n
	  --,[ong_xray_pn] = @ong_xray_pn 
	  --,[ong_xray_n] = @ong_xray_n 
	  --,[ong_sat_pn] = @ong_sat_pn 
	  --,[ong_sat_n] = @ong_sat_n 
	  ,[ong_decap_pn] = @ong_decap_pn
	  ,[ong_decap_n] = @ong_decap_n 
      ,[ong_analysis_by] = @ong_analysis_by 
      ,[ong_updated_by] = @ong_updated_by 
	  ,[ong_dateupdated] = @ong_dateupdated
 WHERE lotnumber = @lotnumber

END', N',[ong_dateupdated] = @ong_dateupdated', N',[ong_dateupdated] = @ong_dateupdated
	  ,[last_update] = @ong_dateupdated'),
(N'sp_UPDATE_OSNG_MRACS_DEKI_VIS', N'-- =============================================
-- Author:		vincent
-- Create date: 7/6/2024
-- Description:	nakalagay na sa name
-- =============================================
CREATE PROCEDURE [dbo].[sp_UPDATE_OSNG_MRACS_DEKI_VIS]
	-- Add the parameters for the stored procedure here
	@lotnumber as varchar(10),
	@status as varchar(10),
	@ong_actqty as int,
	@ong_deki_f as datetime,
	@ong_v_pn as int,
	@ong_v_n as int,
	--@ong_xray_pn as int,
	--@ong_xray_n as int,
	--@ong_sat_pn as int,
	--@ong_sat_n as int,
	--@ong_decap_pn as int,
	--@ong_decap_n as int,
	--@ong_analysis_by as int,
	@ong_updated_by as int,
	@ong_dateupdated as datetime




AS
BEGIN
 


UPDATE [dbo].[MRACS_data]
   SET [status] = @status
      ,[deki_ks_qty] = @ong_actqty
	  ,[ong_deki_f] = @ong_deki_f
      ,[deki_pn] = @ong_v_pn
	  ,[deki_n] = @ong_v_n
	  --,[ong_xray_pn] = @ong_xray_pn 
	  --,[ong_xray_n] = @ong_xray_n 
	  --,[ong_sat_pn] = @ong_sat_pn 
	  --,[ong_sat_n] = @ong_sat_n 
	  --,[ong_decap_pn] = @ong_decap_pn
	  --,[ong_decap_n] = @ong_decap_n 
   --   ,[ong_analysis_by] = @ong_analysis_by 
      ,[ong_updated_by] = @ong_updated_by 
	  ,[last_update] = @ong_dateupdated
 WHERE lotnumber = @lotnumber

END', N',[last_update] = @ong_dateupdated', N',[last_update] = @ong_dateupdated
	  ,[ong_dateupdated] = @ong_dateupdated'),
(N'sp_UPDATE_OSNG_MRACS_SAT', N'-- =============================================
-- Author:		vincent
-- Create date: 7/6/2024
-- Description:	nakalagay na sa name
-- =============================================
CREATE PROCEDURE [dbo].[sp_UPDATE_OSNG_MRACS_SAT]
	-- Add the parameters for the stored procedure here
	@lotnumber as varchar(10),
	@status as varchar(10),
	--@ong_actqty as int,
	--@ong_deki_f as datetime,
	--@ong_v_pn as int,
	--@ong_v_n as int,
	--@ong_xray_pn as int,
	--@ong_xray_n as int,
	@ong_sat_pn as int,
	@ong_sat_n as int,
	--@ong_decap_pn as int,
	--@ong_decap_n as int,
	--@ong_analysis_by as int,
	@ong_updated_by as int,
	@ong_dateupdated as datetime




AS
BEGIN
 


UPDATE [dbo].[MRACS_data]
   SET [status] = @status
   --   ,[ong_actqty] = @ong_actqty
	  --,[ong_deki_f] = @ong_deki_f
   --   ,[ong_v_pn] = @ong_v_pn
	  --,[ong_v_n] = @ong_v_n
	  --,[ong_xray_pn] = @ong_xray_pn 
	  --,[ong_xray_n] = @ong_xray_n 
	  ,[ong_sat_pn] = @ong_sat_pn 
	  ,[ong_sat_n] = @ong_sat_n 
	  --,[ong_decap_pn] = @ong_decap_pn
	  --,[ong_decap_n] = @ong_decap_n 
   --   ,[ong_analysis_by] = @ong_analysis_by 
      ,[ong_updated_by] = @ong_updated_by 
	  ,[ong_dateupdated] = @ong_dateupdated
 WHERE lotnumber = @lotnumber

END', N',[ong_dateupdated] = @ong_dateupdated', N',[ong_dateupdated] = @ong_dateupdated
	  ,[last_update] = @ong_dateupdated'),
(N'sp_UPDATE_OSNG_MRACS_XRAY', N'-- =============================================
-- Author:		vincent
-- Create date: 7/6/2024
-- Description:	nakalagay na sa name
-- =============================================
CREATE PROCEDURE [dbo].[sp_UPDATE_OSNG_MRACS_XRAY]
	-- Add the parameters for the stored procedure here
	@lotnumber as varchar(10),
	@status as varchar(10),
	--@ong_actqty as int,
	--@ong_deki_f as datetime,
	--@ong_v_pn as int,
	--@ong_v_n as int,
	@ong_xray_pn as int,
	@ong_xray_n as int,
	--@ong_sat_pn as int,
	--@ong_sat_n as int,
	--@ong_decap_pn as int,
	--@ong_decap_n as int,
	--@ong_analysis_by as int,
	@ong_updated_by as int,
	@ong_dateupdated as datetime




AS
BEGIN
 


UPDATE [dbo].[MRACS_data]
   SET [status] = @status
   --   ,[ong_actqty] = @ong_actqty
	  --,[ong_deki_f] = @ong_deki_f
   --   ,[ong_v_pn] = @ong_v_pn
	  --,[ong_v_n] = @ong_v_n
	  ,[ong_xray_pn] = @ong_xray_pn 
	  ,[ong_xray_n] = @ong_xray_n 
	  --,[ong_sat_pn] = @ong_sat_pn 
	  --,[ong_sat_n] = @ong_sat_n 
	  --,[ong_decap_pn] = @ong_decap_pn
	  --,[ong_decap_n] = @ong_decap_n 
   --   ,[ong_analysis_by] = @ong_analysis_by 
      ,[ong_updated_by] = @ong_updated_by 
	  ,[ong_dateupdated] = @ong_dateupdated
 WHERE lotnumber = @lotnumber

END', N',[ong_dateupdated] = @ong_dateupdated', N',[ong_dateupdated] = @ong_dateupdated
	  ,[last_update] = @ong_dateupdated'),
(N'sp_UPDATE_OSNG_MRACS_XSD', N'-- =============================================
-- Author:		vincent
-- Create date: 7/6/2024
-- Description:	nakalagay na sa name
-- =============================================
CREATE PROCEDURE [dbo].[sp_UPDATE_OSNG_MRACS_XSD]
	-- Add the parameters for the stored procedure here
	@lotnumber as varchar(10),
	@status as varchar(10),
	--@ong_actqty as int,
	--@ong_deki_f as datetime,
	@ong_v_pn as int, --update by 13486
	@ong_v_n as int, --update by 13486
	@ong_xray_pn as int,
	@ong_xray_n as int,
	@ong_sat_pn as int,
	@ong_sat_n as int,
	@ong_decap_pn as int,
	@ong_decap_n as int,
	@ong_analysis_by as int,
	@ong_updated_by as int,
	@ong_dateupdated as datetime,

	@ong_xray_insp as int,
	@ong_sat_insp as int,
	@ong_decap_insp as int,
	@ong_aucut as varchar(max),
	@ong_shori as varchar(max),
	@ong_wbnashi as varchar(max),
	@ong_pnashi as varchar(max),
	@ong_good as varchar(max),
	@ong_defect as varchar(max)


AS
BEGIN
 


UPDATE [dbo].[MRACS_data]
   SET [status] = @status
   --   ,[ong_actqty] = @ong_actqty
	  --,[ong_deki_f] = @ong_deki_f
      ,[ong_v_pn] = @ong_v_pn --update by 13486
	  ,[ong_v_n] = @ong_v_n --update by 13486
	  ,[ong_xray_pn] = @ong_xray_pn 
	  ,[ong_xray_n] = @ong_xray_n 
	  ,[ong_sat_pn] = @ong_sat_pn 
	  ,[ong_sat_n] = @ong_sat_n 
	  ,[ong_decap_pn] = @ong_decap_pn
	  ,[ong_decap_n] = @ong_decap_n 
      ,[ong_analysis_by] = @ong_analysis_by 
      ,[ong_updated_by] = @ong_updated_by 
	  ,[last_update] = @ong_dateupdated
	  ,[ong_xray_insp]  =@ong_xray_insp  
	  ,[ong_sat_insp]   =@ong_sat_insp  
	  ,[ong_decap_insp] =@ong_decap_insp
	  ,[ong_aucut] 	  =@ong_aucut 
	  ,[ong_shori]	  =@ong_shori 
	  ,[ong_wbnashi]	  =@ong_wbnashi 
	  ,[ong_pnashi]	  =@ong_pnashi 
	  ,[ong_good]		  =@ong_good 
	  ,[ong_defect]	  =@ong_defect
     
 WHERE lotnumber = @lotnumber

END', N',[last_update] = @ong_dateupdated', N',[last_update] = @ong_dateupdated
	  ,[ong_dateupdated] = @ong_dateupdated'),
(N'sp_UPDATE_PNASHING_MRACS', N'-- =============================================
-- Author:		vincent
-- Create date: 7/6/2024
-- Description:	nakalagay na sa name
-- =============================================
CREATE PROCEDURE [dbo].[sp_UPDATE_PNASHING_MRACS]
	-- Add the parameters for the stored procedure here
	@lotnumber as varchar(10),
	@status as varchar(10),
	@png_actqty as int,
	@png_deki_f as datetime,
	@png_v_pn as int,
	@png_v_n as int,
	@png_xray_pn as int,
	@png_xray_n as int,
	@png_sat_pn as int,
	@png_sat_n as int,
	@png_decap_pn as int,
	@png_decap_n as int,
	@png_analysis_by as int,
	@png_updated_by as int,
	@png_dateupdated as datetime



AS
BEGIN
 


UPDATE [dbo].[MRACS_data]
   SET [status] = @status
      ,[png_actqty] = @png_actqty
	  ,[png_deki_f] = @png_deki_f
      ,[png_v_pn] = @png_v_pn
	  ,[png_v_n] = @png_v_n
	  ,[png_xray_pn] = @png_xray_pn 
	  ,[png_xray_n] = @png_xray_n 
	  ,[png_sat_pn] = @png_sat_pn 
	  ,[png_sat_n] = @png_sat_n 
	  ,[png_decap_pn] = @png_decap_pn
	  ,[png_decap_n] = @png_decap_n 
      ,[png_analysis_by] = @png_analysis_by 
      ,[png_updated_by] = @png_updated_by 
	  ,[png_dateupdated] = @png_dateupdated
     
 WHERE lotnumber = @lotnumber

END', N',[png_dateupdated] = @png_dateupdated', N',[png_dateupdated] = @png_dateupdated
	  ,[last_update] = @png_dateupdated'),
(N'sp_UPDATE_PNASHING_MRACS_DECAP', N'-- =============================================
-- Author:		vincent
-- Create date: 7/6/2024
-- Description:	nakalagay na sa name
-- =============================================
CREATE PROCEDURE [dbo].[sp_UPDATE_PNASHING_MRACS_DECAP]
	-- Add the parameters for the stored procedure here
	@lotnumber as varchar(10),
	@status as varchar(10),
	--@png_actqty as int,
	--@png_deki_f as datetime,
	--@png_v_pn as int,
	--@png_v_n as int,
	--@png_xray_pn as int,
	--@png_xray_n as int,
	--@png_sat_pn as int,
	--@png_sat_n as int,
	@png_decap_pn as int,
	@png_decap_n as int,
	@png_analysis_by as int,
	@png_updated_by as int,
	@png_dateupdated as datetime



AS
BEGIN
 


UPDATE [dbo].[MRACS_data]
   SET [status] = @status
   --   ,[png_actqty] = @png_actqty
	  --,[png_deki_f] = @png_deki_f
   --   ,[png_v_pn] = @png_v_pn
	  --,[png_v_n] = @png_v_n
	  --,[png_xray_pn] = @png_xray_pn 
	  --,[png_xray_n] = @png_xray_n 
	  --,[png_sat_pn] = @png_sat_pn 
	  --,[png_sat_n] = @png_sat_n 
	  ,[png_decap_pn] = @png_decap_pn
	  ,[png_decap_n] = @png_decap_n 
      ,[png_analysis_by] = @png_analysis_by 
      ,[png_updated_by] = @png_updated_by 
	  ,[png_dateupdated] = @png_dateupdated
     
 WHERE lotnumber = @lotnumber

END', N',[png_dateupdated] = @png_dateupdated', N',[png_dateupdated] = @png_dateupdated
	  ,[last_update] = @png_dateupdated'),
(N'sp_UPDATE_PNASHING_MRACS_DEKI_VIS', N'-- =============================================
-- Author:		vincent
-- Create date: 7/6/2024
-- Description:	nakalagay na sa name
-- =============================================
CREATE PROCEDURE [dbo].[sp_UPDATE_PNASHING_MRACS_DEKI_VIS]
	-- Add the parameters for the stored procedure here
	@lotnumber as varchar(10),
	@status as varchar(10),
	@png_actqty as int,
	@png_deki_f as datetime,
	@png_v_pn as int,
	@png_v_n as int,
	--@png_xray_pn as int,
	--@png_xray_n as int,
	--@png_sat_pn as int,
	--@png_sat_n as int,
	--@png_decap_pn as int,
	--@png_decap_n as int,
	--@png_analysis_by as int,
	@png_updated_by as int,
	@png_dateupdated as datetime



AS
BEGIN
 


UPDATE [dbo].[MRACS_data]
   SET [status] = @status
      ,[deki_ks_qty] = @png_actqty
	  ,[png_deki_f] = @png_deki_f
      ,[deki_pn] = @png_v_pn
	  ,[deki_n] = @png_v_n
	  --,[png_xray_pn] = @png_xray_pn 
	  --,[png_xray_n] = @png_xray_n 
	  --,[png_sat_pn] = @png_sat_pn 
	  --,[png_sat_n] = @png_sat_n 
	  --,[png_decap_pn] = @png_decap_pn
	  --,[png_decap_n] = @png_decap_n 
   --   ,[png_analysis_by] = @png_analysis_by 
      ,[png_updated_by] = @png_updated_by 
	  ,[last_update] = @png_dateupdated
     
 WHERE lotnumber = @lotnumber

END', N',[last_update] = @png_dateupdated', N',[last_update] = @png_dateupdated
	  ,[png_dateupdated] = @png_dateupdated'),
(N'sp_UPDATE_PNASHING_MRACS_SAT', N'-- =============================================
-- Author:		vincent
-- Create date: 7/6/2024
-- Description:	nakalagay na sa name
-- =============================================
CREATE PROCEDURE [dbo].[sp_UPDATE_PNASHING_MRACS_SAT]
	-- Add the parameters for the stored procedure here
	@lotnumber as varchar(10),
	@status as varchar(10),
	--@png_actqty as int,
	--@png_deki_f as datetime,
	--@png_v_pn as int,
	--@png_v_n as int,
	--@png_xray_pn as int,
	--@png_xray_n as int,
	@png_sat_pn as int,
	@png_sat_n as int,
	--@png_decap_pn as int,
	--@png_decap_n as int,
	--@png_analysis_by as int,
	@png_updated_by as int,
	@png_dateupdated as datetime



AS
BEGIN
 


UPDATE [dbo].[MRACS_data]
   SET [status] = @status
   --   ,[png_actqty] = @png_actqty
	  --,[png_deki_f] = @png_deki_f
   --   ,[png_v_pn] = @png_v_pn
	  --,[png_v_n] = @png_v_n
	  --,[png_xray_pn] = @png_xray_pn 
	  --,[png_xray_n] = @png_xray_n 
	  ,[png_sat_pn] = @png_sat_pn 
	  ,[png_sat_n] = @png_sat_n 
	  --,[png_decap_pn] = @png_decap_pn
	  --,[png_decap_n] = @png_decap_n 
   --   ,[png_analysis_by] = @png_analysis_by 
      ,[png_updated_by] = @png_updated_by 
	  ,[png_dateupdated] = @png_dateupdated
     
 WHERE lotnumber = @lotnumber

END', N',[png_dateupdated] = @png_dateupdated', N',[png_dateupdated] = @png_dateupdated
	  ,[last_update] = @png_dateupdated'),
(N'sp_UPDATE_PNASHING_MRACS_XRAY', N'-- =============================================
-- Author:		vincent
-- Create date: 7/6/2024
-- Description:	nakalagay na sa name
-- =============================================
CREATE PROCEDURE [dbo].[sp_UPDATE_PNASHING_MRACS_XRAY]
	-- Add the parameters for the stored procedure here
	@lotnumber as varchar(10),
	@status as varchar(10),
	--@png_actqty as int,
	--@png_deki_f as datetime,
	--@png_v_pn as int,
	--@png_v_n as int,
	@png_xray_pn as int,
	@png_xray_n as int,
	--@png_sat_pn as int,
	--@png_sat_n as int,
	--@png_decap_pn as int,
	--@png_decap_n as int,
	--@png_analysis_by as int,
	@png_updated_by as int,
	@png_dateupdated as datetime



AS
BEGIN
 


UPDATE [dbo].[MRACS_data]
   SET [status] = @status
   --   ,[png_actqty] = @png_actqty
	  --,[png_deki_f] = @png_deki_f
   --   ,[png_v_pn] = @png_v_pn
	  --,[png_v_n] = @png_v_n
	  ,[png_xray_pn] = @png_xray_pn 
	  ,[png_xray_n] = @png_xray_n 
	  --,[png_sat_pn] = @png_sat_pn 
	  --,[png_sat_n] = @png_sat_n 
	  --,[png_decap_pn] = @png_decap_pn
	  --,[png_decap_n] = @png_decap_n 
   --   ,[png_analysis_by] = @png_analysis_by 
      ,[png_updated_by] = @png_updated_by 
	  ,[png_dateupdated] = @png_dateupdated
     
 WHERE lotnumber = @lotnumber

END', N',[png_dateupdated] = @png_dateupdated', N',[png_dateupdated] = @png_dateupdated
	  ,[last_update] = @png_dateupdated'),
(N'sp_UPDATE_PNASHING_MRACS_XSD', N'-- =============================================
-- Author:		vincent
-- Create date: 7/6/2024
-- Description:	nakalagay na sa name
-- =============================================
CREATE PROCEDURE [dbo].[sp_UPDATE_PNASHING_MRACS_XSD]
	-- Add the parameters for the stored procedure here
	@lotnumber as varchar(10),
	@status as varchar(10),
	--@png_actqty as int,
	--@png_deki_f as datetime,
	@png_v_pn as int, --update by 13486
	@png_v_n as int, --update by 13486
	@png_xray_pn as int,
	@png_xray_n as int,
	@png_sat_pn as int,
	@png_sat_n as int,
	@png_decap_pn as int,
	@png_decap_n as int,
	@png_analysis_by as int,
	@png_updated_by as int,
	@png_dateupdated as datetime,

	@png_xray_insp  as int,
	@png_sat_insp   as int,
	@png_decap_insp as int,
	@png_aucut      as varchar(max),
	@png_shori	    as varchar(max),
	@png_wbnashi    as varchar(max),
	@png_pnashi     as varchar(max),
	@png_good       as varchar(max),
	@png_defect     as varchar(max)

AS
BEGIN
 


UPDATE [dbo].[MRACS_data]
   SET [status] = @status
   --   ,[png_actqty] = @png_actqty
	  --,[png_deki_f] = @png_deki_f
      ,[png_v_pn] = @png_v_pn --update by 13486
	  ,[png_v_n] = @png_v_n --update by 13486
	  ,[png_xray_pn] = @png_xray_pn 
	  ,[png_xray_n] = @png_xray_n 
	  ,[png_sat_pn] = @png_sat_pn 
	  ,[png_sat_n] = @png_sat_n 
	  ,[png_decap_pn] = @png_decap_pn
	  ,[png_decap_n] = @png_decap_n 
      ,[png_analysis_by] = @png_analysis_by 
      ,[png_updated_by] = @png_updated_by 
	  ,[last_update] = @png_dateupdated
	  ,[png_xray_insp]  = @png_xray_insp  
	  ,[png_sat_insp]  	= @png_sat_insp  
	  ,[png_decap_insp]	= @png_decap_insp
	  ,[png_aucut]    	= @png_aucut     
	  ,[png_shori]	   	= @png_shori	   
	  ,[png_wbnashi]   	= @png_wbnashi   
	  ,[png_pnashi]    	= @png_pnashi    
	  ,[png_good]      	= @png_good      
	  ,[png_defect]    	= @png_defect    
     
 WHERE lotnumber = @lotnumber

END', N',[last_update] = @png_dateupdated', N',[last_update] = @png_dateupdated
	  ,[png_dateupdated] = @png_dateupdated'),
(N'sp_UPDATE_TP_MRACS_DEKI_VIS', N'-- =============================================
-- Author:		vincent
-- Create date: 7/6/2024
-- Description:	nakalagay na sa name
-- =============================================
CREATE PROCEDURE [dbo].[sp_UPDATE_TP_MRACS_DEKI_VIS]
	-- Add the parameters for the stored procedure here
	@lotnumber as varchar(10),
	@status as varchar(10),
	@tp_act_qty as int,
	@tp_deki_f as datetime,
	@tp_v_pn as int,
	@tp_v_n as int,
	--@pn5_xray_pn as int,
	--@pn5_xray_n as int,
	--@pn5_sat_pn as int,
	--@pn5_sat_n as int,
	--@pn5_decap_pn as int,
	--@pn5_decap_n as int,
	--@pn5_analysis_by as int,
	@tp_updated_by as int,
	@tp_dateupdated as datetime



AS
BEGIN
 


UPDATE [dbo].[MRACS_data]
   SET [status] = @status
      ,[deki_ks_qty] = @tp_act_qty
	  ,[tp_deki_f] = @tp_deki_f
      ,[deki_pn] =   @tp_v_pn
	  ,[deki_n] =    @tp_v_n
	  --,[pn5_xray_pn] = @png_xray_pn 
	  --,[pn5_xray_n] = @png_xray_n 
	  --,[pn5_sat_pn] = @png_sat_pn 
	  --,[pn5_sat_n] = @png_sat_n 
	  --,[pn5_decap_pn] = @png_decap_pn
	  --,[pn5_decap_n] = @png_decap_n 
   --   ,[pn5_analysis_by] = @png_analysis_by 
      ,[tp_updated_by] = @tp_updated_by 
	  ,[last_update] =      @tp_dateupdated
     
 WHERE lotnumber = @lotnumber

END', N',[last_update] =      @tp_dateupdated', N',[last_update] =      @tp_dateupdated
	  ,[tp_dateupdated] = @tp_dateupdated'),
(N'sp_UPDATE_TP_MRACS_XSD', N'-- =============================================
-- Author:		vincent
-- Create date: 7/6/2024
-- Description:	nakalagay na sa name
-- =============================================
CREATE PROCEDURE [dbo].[sp_UPDATE_TP_MRACS_XSD]
	-- Add the parameters for the stored procedure here
	@lotnumber as varchar(10),
	@status as varchar(10),
	--@png_actqty as int,
	--@png_deki_f as datetime,
	--@png_v_pn as int,
	--@png_v_n as int,
	--@ft_a1_xray_pn as int,
	--@ft_a1_xray_n as int,
	@tp_sat_pn as int,
	@tp_sat_n as int,
	--@ft_a5_decap_pn as int,
	--@ft_a5_decap_n as int,
	@tp_analysis_by as int,
	@tp_updated_by as int,
	@tp_dateupdated as datetime
	,@tp_xray_insp   as int
	,@tp_sat_insp  	 as int
	,@tp_decap_insp	 as int
	,@tp_aucut     as varchar(max)
	,@tp_shori     as varchar(max)
	,@tp_wbnashi   as varchar(max)
	,@tp_pnashi    as varchar(max)
	,@tp_good      as varchar(max)
	,@tp_defect    as varchar(max)


AS
BEGIN
 


UPDATE [dbo].[MRACS_data]
   SET [status] = @status
   --   ,[png_actqty] = @png_actqty
	  --,[png_deki_f] = @png_deki_f
   --   ,[png_v_pn] = @png_v_pn
	  --,[png_v_n] = @png_v_n

	  ,[tp_sat_pn] =      @tp_sat_pn 
	  ,[tp_sat_n] =       @tp_sat_n 
	  --,[tp_decap_pn] =    @ft_a5_decap_pn
	  --,[ft_a5_decap_n] =     @ft_a5_decap_n 
      ,[ft_a5_analysis_by] = @tp_analysis_by 
      ,[ft_a5_updated_by] =  @tp_updated_by 
	  ,[last_update] =       @tp_dateupdated
	  ,[tp_xray_insp]     =@tp_xray_insp 
	  ,[tp_sat_insp]  	 =@tp_sat_insp  
	  ,[tp_decap_insp]	 =@tp_decap_insp
	  ,[tp_aucut]     	 =@tp_aucut     
	  ,[tp_shori]     	 =@tp_shori     
	  ,[tp_wbnashi]   	 =@tp_wbnashi   
	  ,[tp_pnashi]    	 =@tp_pnashi    
	  ,[tp_good]      	 =@tp_good      
	  ,[tp_defect]    	 =@tp_defect    
     
 WHERE lotnumber = @lotnumber

END', N',[last_update] =       @tp_dateupdated', N',[last_update] =       @tp_dateupdated
	  ,[tp_dateupdated] = @tp_dateupdated'),
(N'sp_UPDATE_TP1_MRACS_DEKI_VIS', N'-- =============================================
-- Author:		vincent
-- Create date: 7/6/2024
-- Description:	nakalagay na sa name
-- =============================================
CREATE PROCEDURE [dbo].[sp_UPDATE_TP1_MRACS_DEKI_VIS]
	-- Add the parameters for the stored procedure here
	@lotnumber as varchar(10),
	@status as varchar(10),
	@tp_act_qty1 as int,
	@tp_deki_f1 as datetime,
	@tp_v_pn1 as int,
	@tp_v_n1 as int,
	--@pn5_xray_pn as int,
	--@pn5_xray_n as int,
	--@pn5_sat_pn as int,
	--@pn5_sat_n as int,
	--@pn5_decap_pn as int,
	--@pn5_decap_n as int,
	--@pn5_analysis_by as int,
	@tp_updated_by1 as int,
	@tp_dateupdated1 as datetime
	,@tp_xray_insp1   as int
	,@tp_sat_insp1    as int
	,@tp_decap_insp1  as int
	,@tp_aucut1     as varchar(max)
	,@tp_shori1     as varchar(max)
	,@tp_wbnashi1   as varchar(max)
	,@tp_pnashi1    as varchar(max)
	,@tp_good1      as varchar(max)
	,@tp_defect1    as varchar(max)


AS
BEGIN
 


UPDATE [dbo].[MRACS_data]
   SET [status] = @status
      ,[deki_ks_qty] = @tp_act_qty1
	  ,[tp_deki_f1] = @tp_deki_f1
      ,[deki_pn] =   @tp_v_pn1
	  ,[deki_n] =    @tp_v_n1
	  --,[pn5_xray_pn] = @png_xray_pn 
	  --,[pn5_xray_n] = @png_xray_n 
	  --,[pn5_sat_pn] = @png_sat_pn 
	  --,[pn5_sat_n] = @png_sat_n 
	  --,[pn5_decap_pn] = @png_decap_pn
	  --,[pn5_decap_n] = @png_decap_n 
   --   ,[pn5_analysis_by] = @png_analysis_by 
      ,[tp_updated_by1] = @tp_updated_by1 
	  ,[last_update] =      @tp_dateupdated1
	  ,[tp_xray_insp1]    =@tp_xray_insp1 
	  ,[tp_sat_insp1]  	 =@tp_sat_insp1  
	  ,[tp_decap_insp1]	 =@tp_decap_insp1
	  ,[tp_aucut1]     	 =@tp_aucut1     
	  ,[tp_shori1]     	 =@tp_shori1     
	  ,[tp_wbnashi1]   	 =@tp_wbnashi1   
	  ,[tp_pnashi1]    	 =@tp_pnashi1    
	  ,[tp_good1]      	 =@tp_good1      
	  ,[tp_defect1]    	 =@tp_defect1    
     
 WHERE lotnumber = @lotnumber

END', N',[last_update] =      @tp_dateupdated1', N',[last_update] =      @tp_dateupdated1
	  ,[tp_dateupdated1] = @tp_dateupdated1'),
(N'sp_UPDATE_TPM_MRACS_DEKI_VIS', N'-- =============================================
-- Author:		vincent
-- Create date: 7/6/2024
-- Description:	nakalagay na sa name
-- =============================================
CREATE PROCEDURE [dbo].[sp_UPDATE_TPM_MRACS_DEKI_VIS]
	-- Add the parameters for the stored procedure here
	@lotnumber as varchar(10),
	@status as varchar(10),
	--@tp_act_qty as int,
	@tpm_deki_f as datetime,
	@tpm_v_pn as int,
	@tpm_v_n as int,
	--@pn5_xray_pn as int,
	--@pn5_xray_n as int,
	--@pn5_sat_pn as int,
	--@pn5_sat_n as int,
	--@pn5_decap_pn as int,
	--@pn5_decap_n as int,
	--@pn5_analysis_by as int,
	@tpm_updated_by as int,
	@tpm_dateupdated as datetime
	,@tp_m_xray_insp  as int
	,@tp_m_sat_insp   as int
	,@tp_m_decap_insp as int
	,@tp_m_aucut    as varchar(max) 
	,@tp_m_shori    as varchar(max) 
	,@tp_m_wbnashi  as varchar(max) 
	,@tp_m_pnashi   as varchar(max) 
	,@tp_m_good     as varchar(max) 
	,@tp_m_defect   as varchar(max) 


AS
BEGIN
 


UPDATE [dbo].[MRACS_data]
   SET [status] = @status
      --,[tp_act_qty] = @tp_act_qty1
	  ,[tp_m_deki_f] = @tpm_deki_f
      ,[deki_pn] =   @tpm_v_pn
	  ,[deki_n] =    @tpm_v_n
	  --,[pn5_xray_pn] = @png_xray_pn 
	  --,[pn5_xray_n] = @png_xray_n 
	  --,[pn5_sat_pn] = @png_sat_pn 
	  --,[pn5_sat_n] = @png_sat_n 
	  --,[pn5_decap_pn] = @png_decap_pn
	  --,[pn5_decap_n] = @png_decap_n 
   --   ,[pn5_analysis_by] = @png_analysis_by 
      ,[tpm_updated_by] = @tpm_updated_by
	  ,[last_update] =      @tpm_dateupdated
	  ,[tp_m_xray_insp]    =@tp_m_xray_insp 
	  ,[tp_m_sat_insp]  	  =@tp_m_sat_insp  
	  ,[tp_m_decap_insp]	  =@tp_m_decap_insp
	  ,[tp_m_aucut]     	  =@tp_m_aucut     
	  ,[tp_m_shori]     	  =@tp_m_shori     
	  ,[tp_m_wbnashi]   	  =@tp_m_wbnashi   
	  ,[tp_m_pnashi]    	  =@tp_m_pnashi    
	  ,[tp_m_good]      	  =@tp_m_good      
	  ,[tp_m_defect]    	  =@tp_m_defect    
     
 WHERE lotnumber = @lotnumber

END', N',[last_update] =      @tpm_dateupdated', N',[last_update] =      @tpm_dateupdated
	  ,[tpm_dateupdated] = @tpm_dateupdated');

DECLARE @Name sysname, @Original nvarchar(max), @OldAssignment nvarchar(300),
        @NewAssignment nvarchar(300), @Updated nvarchar(max), @Current nvarchar(max),
        @Expected nvarchar(max), @Target nvarchar(max), @Header nvarchar(300),
        @AlterHeader nvarchar(300), @Error nvarchar(2048);

BEGIN TRY
    BEGIN TRANSACTION;

    IF OBJECT_ID(N'dbo.MRACS_data', N'U') IS NULL
        THROW 51002, 'MRACS_data table missing.', 1;

    IF @Action = 'APPLY'
    BEGIN
        IF (SELECT COUNT(*) FROM sys.columns WHERE object_id = OBJECT_ID(N'dbo.MRACS_data')) <> 216
           OR EXISTS (SELECT 1 FROM @Columns AS p JOIN sys.columns AS c
                     ON c.object_id = OBJECT_ID(N'dbo.MRACS_data') AND c.name = p.Name)
            THROW 51003, 'Unexpected schema or existing timestamp columns. Review before applying.', 1;
    END
    ELSE IF (SELECT COUNT(*) FROM sys.columns WHERE object_id = OBJECT_ID(N'dbo.MRACS_data')) <> 226
         OR EXISTS (SELECT 1 FROM @Columns AS p LEFT JOIN sys.columns AS c
                    ON c.object_id = OBJECT_ID(N'dbo.MRACS_data') AND c.name = p.Name
                    WHERE c.column_id IS NULL OR c.column_id <> p.ExpectedColumnId
                       OR TYPE_NAME(c.user_type_id) <> 'datetime' OR c.is_nullable <> 1)
        THROW 51004, 'Rollback requires the ten intact timestamp columns.', 1;

    -- Verify every procedure before the first schema write. Allow line-ending and outer whitespace differences only.
    DECLARE procedure_check CURSOR LOCAL FAST_FORWARD FOR
        SELECT Name, OriginalDefinition, OriginalAssignment, UpdatedAssignment FROM @Procedures ORDER BY Name;
    OPEN procedure_check;
    FETCH NEXT FROM procedure_check INTO @Name, @Original, @OldAssignment, @NewAssignment;
    WHILE @@FETCH_STATUS = 0
    BEGIN
        SET @Header = N'CREATE PROCEDURE [dbo].[' + @Name + N']';
        SET @AlterHeader = N'ALTER PROCEDURE [dbo].[' + @Name + N']';
        SET @Updated = REPLACE(@Original, @OldAssignment, @NewAssignment);
        SET @Current = OBJECT_DEFINITION(OBJECT_ID(N'dbo.' + @Name));
        SET @Expected = CASE WHEN @Action = 'APPLY' THEN @Original ELSE @Updated END;

        -- SQL Server can store the ALTER header after a previous deployment.
        SET @Current = REPLACE(REPLACE(@Current, @AlterHeader, @Header), CHAR(13), '');
        SET @Expected = REPLACE(@Expected, CHAR(13), '');

        -- Normalize line endings and outer whitespace only, not SQL string contents.
        WHILE LEFT(@Current, 1) IN (CHAR(9), CHAR(10), ' ')
            SET @Current = SUBSTRING(@Current, 2, LEN(@Current + N'.') - 1);
        WHILE RIGHT(@Current, 1) IN (CHAR(9), CHAR(10), ' ')
            SET @Current = LEFT(@Current, LEN(@Current + N'.') - 2);

        IF @Current IS NULL OR @Updated = @Original
           OR NOT EXISTS (SELECT 1 FROM sys.sql_modules
                          WHERE object_id = OBJECT_ID(N'dbo.' + @Name)
                            AND uses_ansi_nulls = 1 AND uses_quoted_identifier = 1)
           OR @Current COLLATE Latin1_General_100_BIN2 <> @Expected COLLATE Latin1_General_100_BIN2
        BEGIN
            SET @Error = N'Procedure changed or not visible: dbo.' + @Name + N'. Review live definition before deployment.';
            THROW 51005, @Error, 1;
        END;
        FETCH NEXT FROM procedure_check INTO @Name, @Original, @OldAssignment, @NewAssignment;
    END;
    CLOSE procedure_check;
    DEALLOCATE procedure_check;

    IF @Action = 'APPLY'
    BEGIN
        -- Add only nullable columns at the end; no defaults, backfill, index changes or table rebuild.
        ALTER TABLE dbo.MRACS_data ADD
            [png_dateupdated] DATETIME NULL,
            [ong_dateupdated] DATETIME NULL,
            [ft_a1_dateupdated] DATETIME NULL,
            [ft_a2_dateupdated] DATETIME NULL,
            [ft_a3_dateupdated] DATETIME NULL,
            [ft_a4_dateupdated] DATETIME NULL,
            [ft_a5_dateupdated] DATETIME NULL,
            [tp_dateupdated] DATETIME NULL,
            [tp_dateupdated1] DATETIME NULL,
            [tpm_dateupdated] DATETIME NULL;
    END;

    DECLARE procedure_update CURSOR LOCAL FAST_FORWARD FOR
        SELECT Name, OriginalDefinition, OriginalAssignment, UpdatedAssignment FROM @Procedures ORDER BY Name;
    OPEN procedure_update;
    FETCH NEXT FROM procedure_update INTO @Name, @Original, @OldAssignment, @NewAssignment;
    WHILE @@FETCH_STATUS = 0
    BEGIN
        SET @Header = N'CREATE PROCEDURE [dbo].[' + @Name + N']';
        SET @AlterHeader = N'ALTER PROCEDURE [dbo].[' + @Name + N']';
        SET @Target = CASE WHEN @Action = 'APPLY'
                           THEN REPLACE(@Original, @OldAssignment, @NewAssignment)
                           ELSE @Original END;
        SET @Target = REPLACE(@Target, @Header, @AlterHeader);
        EXEC sys.sp_executesql @Target;
        FETCH NEXT FROM procedure_update INTO @Name, @Original, @OldAssignment, @NewAssignment;
    END;
    CLOSE procedure_update;
    DEALLOCATE procedure_update;

    COMMIT TRANSACTION;
    SELECT @Action AS CompletedAction, COUNT(*) AS ProcedureCount FROM @Procedures;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;

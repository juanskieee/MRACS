-- Phase 3 test candidate; run only in an approved test database.
-- Do not replace the live procedure. Original source: issue #2 comment 7454840165.
CREATE PROCEDURE dbo.sp_GetLatestMRACSStatus_Phase3
    @Start INT = 0,
    @Length INT = 50,
    @StartDate DATETIME = NULL,
    @Search NVARCHAR(200) = NULL,
    @Pkg NVARCHAR(50) = NULL,
    @Device NVARCHAR(50) = NULL,
    @Location NVARCHAR(50) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    -- Keep latest selection before eligibility and optional filters.
    -- Materialize the narrow result once per request, not a persistent cache.
    SELECT MRD.id, MRD.dateadded,
        CASE WHEN (@Pkg IS NULL OR MRD.pkg = @Pkg)
        AND (@Device IS NULL OR MRD.device = @Device)
        AND (@Location IS NULL OR MRD.deki_location = @Location) AND ( @Search IS NULL OR MRD.lotnumber LIKE '%' + @Search + '%' OR MRD.deki_keepsampling LIKE '%' + @Search + '%' ) THEN 1 ELSE 0 END AS MatchesFilter
    INTO #EligibleLots
    FROM dbo.MRACS_data MRD
    CROSS APPLY ( SELECT TOP 1 id FROM dbo.MRACS_data x WHERE x.lotnumber = MRD.lotnumber ORDER BY x.dateadded DESC, x.id DESC ) Latest
    WHERE MRD.id = Latest.id
        AND MRD.status <> 'SHIPPING' AND MRD.lot_type = 'MRANK'
        AND (@StartDate IS NULL OR MRD.dateadded >= @StartDate);

    DECLARE @TotalRecords int, @FilteredRecords int;
    SELECT @TotalRecords = COUNT(*),
           @FilteredRecords = COUNT(CASE WHEN MatchesFilter = 1 THEN 1 END)
    FROM #EligibleLots;
    SELECT @TotalRecords AS TotalRecords;
    SELECT @FilteredRecords AS FilteredRecords;

    -- Retrieve wide analysis data only for the selected page.
    ;WITH RequestedPage AS
    (
        SELECT id, dateadded
        FROM #EligibleLots
        WHERE MatchesFilter = 1
        ORDER BY dateadded DESC
        OFFSET @Start ROWS FETCH NEXT @Length ROWS ONLY
    )
    SELECT
        MRD.id, MRD.lotnumber, MRD.dateadded, MRD.status, MRD.last_update, MRD.deki_process, MRD.proceedby, MRD.deki_defect_type, MRD.deki_location, MRD.pkg, MRD.device, MRD.lot_type, MRD.deki_keepsampling,
        CASE
            WHEN MRR.pnashing = 'false' THEN 'N/A'
            WHEN (MRD.png_v_pn <> 0 AND MRD.png_v_n <> 0) OR (MRD.png_xray_pn <> 0 AND MRD.png_xray_n <> 0) OR (MRD.png_sat_pn <> 0 AND MRD.png_sat_n <> 0) OR (MRD.png_decap_pn <> 0 AND MRD.png_decap_n <> 0) THEN 'DONE-RED'
            WHEN (MRD.png_v_pn = 0 OR MRD.png_v_n = 0) THEN 'DONE-GREEN'
            ELSE 'PENDING'
        END AS PNASHING,
        CASE
            WHEN MRR.osng = 'false' THEN 'N/A'
            WHEN (MRD.ong_v_pn <> 0 AND MRD.ong_v_n <> 0) OR (MRD.ong_xray_pn <> 0 AND MRD.ong_xray_n <> 0) OR (MRD.ong_sat_pn <> 0 AND MRD.ong_sat_n <> 0) OR (MRD.ong_decap_pn <> 0 AND MRD.ong_decap_n <> 0) THEN 'DONE-RED'
            WHEN (MRD.ong_v_pn = 0 OR MRD.ong_v_n = 0) THEN 'DONE-GREEN'
            ELSE 'PENDING'
        END AS OSNG,
        CASE
            WHEN MRR.fta1ng = 'false' THEN 'N/A'
            WHEN (MRD.ft_a1_v_pn <> 0 AND MRD.ft_a1_v_n <> 0) THEN 'DONE-RED'
            WHEN (MRD.ft_a1_v_pn = 0 OR MRD.ft_a1_v_n = 0) THEN 'DONE-GREEN'
            ELSE 'PENDING'
        END AS FT_A1_NG,
        CASE
            WHEN MRR.fta2ng = 'false' THEN 'N/A'
            WHEN (MRD.ft_a2_v_pn <> 0 AND MRD.ft_a2_v_n <> 0) THEN 'DONE-RED'
            WHEN (MRD.ft_a2_v_pn = 0 OR MRD.ft_a2_v_n = 0) THEN 'DONE-GREEN'
            ELSE 'PENDING'
        END AS FT_A2_NG,
        CASE
            WHEN MRR.fta3ng = 'false' THEN 'N/A'
            WHEN (MRD.ft_a3_v_pn <> 0 AND MRD.ft_a3_v_n <> 0) THEN 'DONE-RED'
            WHEN (MRD.ft_a3_v_pn = 0 OR MRD.ft_a3_v_n = 0) THEN 'DONE-GREEN'
            ELSE 'PENDING'
        END AS FT_A3_NG,
        CASE
            WHEN MRR.fta4ng = 'false' THEN 'N/A'
            WHEN (MRD.ft_a4_v_pn <> 0 AND MRD.ft_a4_v_n <> 0) THEN 'DONE-RED'
            WHEN (MRD.ft_a4_v_pn = 0 OR MRD.ft_a4_v_n = 0) THEN 'DONE-GREEN'
            ELSE 'PENDING'
        END AS FT_A4_NG,
        CASE
            WHEN MRR.fta5ng = 'false' THEN 'N/A'
            WHEN (MRD.ft_a5_v_pn <> 0 AND MRD.ft_a5_v_n <> 0) THEN 'DONE-RED'
            WHEN (MRD.ft_a5_v_pn = 0 OR MRD.ft_a5_v_n = 0) THEN 'DONE-GREEN'
            ELSE 'PENDING'
        END AS FT_A5_NG,
        CASE
            WHEN MRR.tpng = 'false' THEN 'N/A'
            WHEN (MRD.tp_v_pn1 <> 0 AND MRD.tp_v_n1 <> 0) THEN 'DONE-RED'
            ELSE 'DONE-GREEN'
        END AS TP_NG_DEKI_ONLY,
        CASE
            WHEN MRR.tpng1 = 'false' THEN 'N/A'
            WHEN (MRD.tp_v_pn <> 0 AND MRD.tp_v_n <> 0) AND (MRD.tp_sat_pn <> 0 AND MRD.tp_sat_n <> 0) THEN 'DONE-RED'
            ELSE 'DONE-GREEN'
        END AS TP_NG_WITH_QAT,
        CASE
            WHEN MRR.tpmng = 'false' THEN 'N/A'
            WHEN (MRD.tp_m_v_pn <> 0 AND MRD.tp_m_v_n <> 0) THEN 'DONE-RED'
            ELSE 'DONE-GREEN'
        END AS TP_M_NG,
        CASE
            WHEN MRR.pnashing = 'false' AND MRR.osng = 'false' THEN 'ONGOING'
            ELSE 'DONE'
        END AS LOT_STATUS
    FROM RequestedPage AS Page
    INNER JOIN dbo.MRACS_data MRD ON MRD.id = Page.id
    OUTER APPLY ( SELECT TOP 1 * FROM dbo.MRACS_required_forms MRR WHERE MRR.lotnumber = MRD.lotnumber ) MRR
    ORDER BY Page.dateadded DESC;
END;
GO

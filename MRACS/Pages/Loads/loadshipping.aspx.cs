using Newtonsoft.Json;
using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Web.Services;
using System.Web.Script.Services;

namespace MRACS
{
    public partial class loadshipping : System.Web.UI.Page
    {
        public class databseloadclass
        {
            public string lotnumber         { get; set; }
            public string keepsample        { get; set; }
            public string device            { get; set; }
            public string dateadded         { get; set; }
            public string status            { get; set; }
            public string lot_type          { get; set; }
            public string PNASHING          { get; set; }
            public string OSNG              { get; set; }
            public string FT_A1_NG          { get; set; }
            public string FT_A2_NG          { get; set; }
            public string FT_A3_NG          { get; set; }
            public string FT_A4_NG          { get; set; }
            public string FT_A5_NG          { get; set; }
            public string TP_NG_DEKI_ONLY   { get; set; }
            public string TP_NG_WITH_QAT    { get; set; }
            public string TP_M_NG           { get; set; }
            public string LOT_STATUS        { get; set; }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            // Do not fetch/emit JSON here. The page should only serve HTML.
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public static object GetPrioLots(string floorFilter = "")
        {
            var data = new List<object>();

            using (SqlConnection con = new SqlConnection(Properties.Settings.Default.connectionstring))
            {
                con.Open();

                // Revised By 13999
                // Added Queries To Get The Count Of The Required Forms Of Each Prio Lots
                // It Also Gets How Many Passed Or Failed
                string query = @"
                WITH LotData AS
                    (
                SELECT
                    p.id,
                    p.lotnumber,
                    p.dateadded,
                    d.qty,
                    d.deki_location,
                    v.device,
                    v.pkg,
                    v.status,
                     
                    (
                    CASE WHEN v.PNASHING <> 'N/A' THEN 1 ELSE 0 END +
                    CASE WHEN v.OSNG <> 'N/A' THEN 1 ELSE 0 END +
                    CASE WHEN v.FT_A1_NG <> 'N/A' THEN 1 ELSE 0 END +
                    CASE WHEN v.FT_A2_NG <> 'N/A' THEN 1 ELSE 0 END +
                    CASE WHEN v.FT_A3_NG <> 'N/A' THEN 1 ELSE 0 END +
                    CASE WHEN v.FT_A4_NG <> 'N/A' THEN 1 ELSE 0 END +
                    CASE WHEN v.FT_A5_NG <> 'N/A' THEN 1 ELSE 0 END +
                    CASE WHEN v.TP_NG_DEKI_ONLY <> 'N/A' THEN 1 ELSE 0 END +
                    CASE WHEN v.TP_NG_WITH_QAT <> 'N/A' THEN 1 ELSE 0 END +
                    CASE WHEN v.TP_M_NG <> 'N/A' THEN 1 ELSE 0 END
                    ) AS TotalRequired,
                     
                    (
                    CASE WHEN v.PNASHING = 'DONE-GREEN' THEN 1 ELSE 0 END +
                    CASE WHEN v.OSNG = 'DONE-GREEN' THEN 1 ELSE 0 END +
                    CASE WHEN v.FT_A1_NG = 'DONE-GREEN' THEN 1 ELSE 0 END +
                    CASE WHEN v.FT_A2_NG = 'DONE-GREEN' THEN 1 ELSE 0 END +
                    CASE WHEN v.FT_A3_NG = 'DONE-GREEN' THEN 1 ELSE 0 END +
                    CASE WHEN v.FT_A4_NG = 'DONE-GREEN' THEN 1 ELSE 0 END +
                    CASE WHEN v.FT_A5_NG = 'DONE-GREEN' THEN 1 ELSE 0 END +
                    CASE WHEN v.TP_NG_DEKI_ONLY = 'DONE-GREEN' THEN 1 ELSE 0 END +
                    CASE WHEN v.TP_NG_WITH_QAT = 'DONE-GREEN' THEN 1 ELSE 0 END +
                    CASE WHEN v.TP_M_NG = 'DONE-GREEN' THEN 1 ELSE 0 END
                    ) AS PassCount,
                     
                    (
                    CASE WHEN v.PNASHING = 'DONE-RED' THEN 1 ELSE 0 END +
                    CASE WHEN v.OSNG = 'DONE-RED' THEN 1 ELSE 0 END +
                    CASE WHEN v.FT_A1_NG = 'DONE-RED' THEN 1 ELSE 0 END +
                    CASE WHEN v.FT_A2_NG = 'DONE-RED' THEN 1 ELSE 0 END +
                    CASE WHEN v.FT_A3_NG = 'DONE-RED' THEN 1 ELSE 0 END +
                    CASE WHEN v.FT_A4_NG = 'DONE-RED' THEN 1 ELSE 0 END +
                    CASE WHEN v.FT_A5_NG = 'DONE-RED' THEN 1 ELSE 0 END +
                    CASE WHEN v.TP_NG_DEKI_ONLY = 'DONE-RED' THEN 1 ELSE 0 END +
                    CASE WHEN v.TP_NG_WITH_QAT = 'DONE-RED' THEN 1 ELSE 0 END +
                    CASE WHEN v.TP_M_NG = 'DONE-RED' THEN 1 ELSE 0 END
                    ) AS FailCount,
                     
                    ROW_NUMBER() OVER
                    (
                    PARTITION BY p.lotnumber
                    ORDER BY d.dateadded DESC, d.id DESC
                    ) AS rn
                     
                    FROM Shipping_PrioLot p
                    LEFT JOIN MRACS_data d
                    ON p.lotnumber = d.lotnumber
                    LEFT JOIN MRACS_Done_LOTS v
                    ON p.lotnumber = v.lotnumber
                    WHERE p.isDeleted = 0
                    )
                     
                    SELECT *,
                    CASE WHEN PassCount = TotalRequired AND TotalRequired > 0 THEN 1 ELSE 0
                    END AS CanRemove
                    FROM LotData
                    WHERE rn = 1
                    AND (@floorFilter = '' OR deki_location = @floorFilter)
                    ORDER BY dateadded DESC";
                using (SqlCommand cmd = new SqlCommand(query, con))
                {
                    cmd.Parameters.Add("@floorFilter", SqlDbType.NVarChar, 100).Value = floorFilter ?? "";
                    using (SqlDataReader rdr = cmd.ExecuteReader())
                    {
                        while (rdr.Read())
                        {
                            data.Add(new
                            {
                                id = rdr["id"] == DBNull.Value ? 0 : Convert.ToInt32(rdr["id"]),
                                lotnumber = rdr["lotnumber"] as string ?? "",
                                device = rdr["device"] as string ?? "",
                                pkg = rdr["pkg"] as string ?? "",
                                qty = rdr["qty"] == DBNull.Value ? "" : rdr["qty"].ToString(),
                                status = $"<b>{rdr["FailCount"]}</b> Failed <i class='fa-solid fa-circle' style='color: crimson; font-size:200%;'></i>, " +
                                        $"<b>{rdr["PassCount"]}/{rdr["TotalRequired"]}</b> Passed <i class='fa-solid fa-circle' style='color: darkgreen; font-size:200%;'></i>",
                                dateadded = rdr["dateadded"] == DBNull.Value
                                    ? ""
                                    : ((DateTime)rdr["dateadded"]).ToString("yyyy-MM-dd HH:mm:ss"),
                                canRemove = Convert.ToInt32(rdr["CanRemove"]) == 1 //Added by 13999
                            });
                        }
                    }
                }
            }

            return new { data };
        }

        //Added by 13999
        //Soft Delete PrioLots
        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public static string RemovePrioLot(string lotnumber)
        {
            using (SqlConnection con = new SqlConnection(Properties.Settings.Default.connectionstring))
            {
                con.Open();
                string query = @"
                    UPDATE dbo.Shipping_PrioLot
                    SET isDeleted = 1
                    WHERE lotnumber = @lotnumber";
            
                using (SqlCommand cmd = new SqlCommand(query, con))
                {
                    cmd.Parameters.AddWithValue("@lotnumber", lotnumber);
                    cmd.ExecuteNonQuery();
                }
            }
            return "Success";
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public static object GetShipping(
            int start,
            int length,
            string search = "",
            string deviceFilter = "",
            string pkgFilter = "",
            string locationFilter = "",
            string startDate = "",
            string endDate = "")
        {
            const int MaxPageSize = 500;
            start = Math.Max(start, 0);
            length = Math.Min(Math.Max(length, 1), MaxPageSize);

            var rows = new List<databseloadclass>();
            int total = 0;
            int filtered = 0;

            using (var con = new SqlConnection(Properties.Settings.Default.connectionstring))
            {
                con.Open();

                string sql = @"
                SELECT
                    lotnumber,
                    deki_keepsampling,
                    device,
                    dateadded,
                    status,
                    lot_type,
                    PNASHING,
                    OSNG,
                    FT_A1_NG,
                    FT_A2_NG,
                    FT_A3_NG,
                    FT_A4_NG,
                    FT_A5_NG,
                    TP_NG_DEKI_ONLY,
                    TP_NG_WITH_QAT,
                    TP_M_NG,
                    LOT_STATUS,

                    COUNT(*) OVER() AS recordsFiltered,
                    SUM(CASE
                        WHEN status = 'SHIPPING'
                        AND LOT_STATUS = 'DONE'
                        AND lot_type = 'MRANK'
                        THEN 1 ELSE 0 END) OVER() AS recordsTotal

                FROM [QC_DB].[dbo].[MRACS_Done_LOTS]

                WHERE status = 'SHIPPING'
                AND LOT_STATUS = 'DONE'
                AND lot_type = 'MRANK'

                AND (@search = '' OR (
                        lotnumber LIKE @search OR
                        deki_keepsampling LIKE @search OR
                        device LIKE @search OR
                        status LIKE @search
                ))

                AND (@deviceFilter = '' OR device = @deviceFilter)
                AND (@pkgFilter = '' OR pkg = @pkgFilter)
                AND (@locationFilter = '' OR deki_location = @locationFilter)

                AND (@startDateDt IS NULL OR dateadded >= @startDateDt)
                AND (@endDateDt IS NULL OR dateadded < DATEADD(DAY, 1, @endDateDt))

                ORDER BY dateadded DESC, id DESC
                OFFSET @start ROWS FETCH NEXT @length ROWS ONLY";

                using (var cmd = new SqlCommand(sql, con))
                {
                    cmd.CommandTimeout = 120;

                    cmd.Parameters.Add("@search", SqlDbType.NVarChar, 255).Value =
                        string.IsNullOrWhiteSpace(search) ? "" : "%" + search + "%";

                    cmd.Parameters.Add("@deviceFilter", SqlDbType.NVarChar, 100).Value = deviceFilter ?? "";
                    cmd.Parameters.Add("@pkgFilter", SqlDbType.NVarChar, 100).Value = pkgFilter ?? "";
                    cmd.Parameters.Add("@locationFilter", SqlDbType.NVarChar, 100).Value = locationFilter ?? "";

                    cmd.Parameters.Add("@startDateDt", SqlDbType.DateTime).Value =
                        DateTime.TryParse(startDate, out var sd) ? (object)sd : DBNull.Value;

                    cmd.Parameters.Add("@endDateDt", SqlDbType.DateTime).Value =
                        DateTime.TryParse(endDate, out var ed) ? (object)ed : DBNull.Value;

                    cmd.Parameters.Add("@start", SqlDbType.Int).Value = start;
                    cmd.Parameters.Add("@length", SqlDbType.Int).Value = length;

                    using (var rdr = cmd.ExecuteReader())
                    {
                        bool first = true;

                        while (rdr.Read())
                        {
                            if (first)
                            {
                                total = Convert.ToInt32(rdr["recordsTotal"]);
                                filtered = Convert.ToInt32(rdr["recordsFiltered"]);
                                first = false;
                            }

                            rows.Add(new databseloadclass
                            {
                                lotnumber = rdr["lotnumber"] as string ?? "",
                                keepsample = rdr["deki_keepsampling"] as string ?? "",
                                device = rdr["device"] as string ?? "",
                                dateadded = rdr["dateadded"] == DBNull.Value
                                    ? ""
                                    : ((DateTime)rdr["dateadded"]).ToString("yyyy-MM-dd HH:mm:ss"),
                                status = rdr["status"] as string ?? "",
                                lot_type = rdr["lot_type"] as string ?? "",
                                PNASHING = rdr["PNASHING"] as string ?? "",
                                OSNG = rdr["OSNG"] as string ?? "",
                                FT_A1_NG = rdr["FT_A1_NG"] as string ?? "",
                                FT_A2_NG = rdr["FT_A2_NG"] as string ?? "",
                                FT_A3_NG = rdr["FT_A3_NG"] as string ?? "",
                                FT_A4_NG = rdr["FT_A4_NG"] as string ?? "",
                                FT_A5_NG = rdr["FT_A5_NG"] as string ?? "",
                                TP_NG_DEKI_ONLY = rdr["TP_NG_DEKI_ONLY"] as string ?? "",
                                TP_NG_WITH_QAT = rdr["TP_NG_WITH_QAT"] as string ?? "",
                                TP_M_NG = rdr["TP_M_NG"] as string ?? "",
                                LOT_STATUS = rdr["LOT_STATUS"] as string ?? ""
                            });
                        }
                    }
                }
            }

            return new
            {
                data = rows,
                recordsTotal = total,
                recordsFiltered = filtered
            };
        }
        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public static object AddPrioLot(string lotnumber)
        {
            try
            {
                lotnumber = (lotnumber ?? string.Empty).Trim().ToUpperInvariant();

                if (string.IsNullOrWhiteSpace(lotnumber))
                {
                    return new
                    {
                        success = false,
                        message = "Please enter a lot number."
                    };
                }

                using (SqlConnection con = new SqlConnection(Properties.Settings.Default.connectionstring))
                {
                    con.Open();

                    // Check if lot exists
                    string checkLot = @"
                SELECT COUNT(*)
                FROM MRACS_data
                WHERE lotnumber = @lotnumber";

                    using (SqlCommand cmd = new SqlCommand(checkLot, con))
                    {
                        cmd.Parameters.Add("@lotnumber", SqlDbType.NVarChar, 100).Value = lotnumber ?? string.Empty;

                        int count = Convert.ToInt32(cmd.ExecuteScalar());

                        if (count == 0)
                        {
                            return new
                            {
                                success = false,
                                message = "Lot Number not found."
                            };
                        }
                    }

                    // Check if already added as Priority
                    string checkPrio = @"
                SELECT COUNT(*)
                FROM Shipping_PrioLot
                WHERE lotnumber = @lotnumber";

                    using (SqlCommand cmd = new SqlCommand(checkPrio, con))
                    {
                        cmd.Parameters.Add("@lotnumber", SqlDbType.NVarChar, 100).Value = lotnumber ?? string.Empty;

                        int count = Convert.ToInt32(cmd.ExecuteScalar());

                        if (count > 0)
                        {
                            return new
                            {
                                success = false,
                                message = "Lot Number is already a Priority Lot."
                            };
                        }
                    }

                    // Insert Priority Lot
                    string insert = @"
                INSERT INTO Shipping_PrioLot
                (
                    lotnumber,
                    dateadded
                )
                VALUES
                (
                    @lotnumber,
                    GETDATE()
                )";

                    using (SqlCommand cmd = new SqlCommand(insert, con))
                    {
                        cmd.Parameters.Add("@lotnumber", SqlDbType.NVarChar, 100).Value = lotnumber ?? string.Empty;
                        cmd.ExecuteNonQuery();
                    }

                    return new
                    {
                        success = true,
                        message = "Priority Lot added successfully."
                    };
                }
            }
            catch (Exception ex)
            {
                return new
                {
                    success = false,
                    message = ex.Message
                };
            }
        }



    }
}
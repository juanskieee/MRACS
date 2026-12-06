using Newtonsoft.Json;
using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Web.Script.Services;
using System.Web.Services;
using System.Web.UI;

namespace MRACS
{
    public partial class loadalldata_done : Page
    {
        public class databseloadclass
        {
            public string lotnumber { get; set; }
            public string keepsample { get; set; }
            public string device { get; set; }
            public string dateadded { get; set; }   // formatted string for UI
            public string status { get; set; }
            public string lot_type { get; set; }
            public string PNASHING { get; set; }
            public string OSNG { get; set; }
            public string FT_A1_NG { get; set; }
            public string FT_A2_NG { get; set; }
            public string FT_A3_NG { get; set; }
            public string FT_A4_NG { get; set; }
            public string FT_A5_NG { get; set; }
            public string TP_NG_DEKI_ONLY { get; set; }
            public string TP_NG_WITH_QAT { get; set; }
            public string TP_M_NG { get; set; }
            public string deki_location { get; set; }
            public string LOT_STATUS { get; set; }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            // ⛔ Do not emit JSON here. This page should serve HTML only.
        }

    
        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public static object GetDone(
            int start,
            int length,
            string search = "",
            string deviceFilter = "",
            string pkgFilter = "",
            string locationFilter = "",
            string startDate = "",
            string endDate = "")
        {
            const int MaxPageSize = 100; // Revised by 13999
            start = Math.Max(0, start);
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
            deki_location,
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
                WHEN status NOT IN ('SHIPPING')
                 AND LOT_STATUS = 'DONE'
                 AND lot_type = 'MRANK'
                THEN 1 ELSE 0 END) OVER() AS recordsTotal

        FROM [QC_DB].[dbo].[MRACS_Done_LOTS]

        WHERE status NOT IN ('SHIPPING')
          AND LOT_STATUS = 'DONE'
          AND lot_type = 'MRANK'

          AND (@search = '' OR (
                lotnumber LIKE @search OR
                deki_keepsampling LIKE @search OR
                device LIKE @search OR
                status LIKE @search OR
                deki_location LIKE @search OR
                lot_type LIKE @search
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

                    cmd.Parameters.Add("@search", SqlDbType.NVarChar, 255).Value = string.IsNullOrWhiteSpace(search) ? "" : "%" + search + "%";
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
                                deki_location = rdr["deki_location"] as string ?? "",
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
    }
}
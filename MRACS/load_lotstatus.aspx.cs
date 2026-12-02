//using Newtonsoft.Json;
//using System;
//using System.Collections.Generic;
//using System.Data;
//using System.Data.SqlClient;
//using System.Web.UI;
//using System.Web.Services;
//using System.Web.Script.Services;

//namespace MRACS
//{
//    public partial class load_lotstatus : Page
//    {
//        public class LotStatusDto
//        {
//            public string lotnumber { get; set; }
//            public string keepsample { get; set; }
//            public string device { get; set; }
//            public string dateadded { get; set; }  // ✅ Already formatted as string
//            public string status { get; set; }
//            public string lot_type { get; set; }
//            public string PNASHING { get; set; }
//            public string OSNG { get; set; }
//            public string FT_A1_NG { get; set; }
//            public string FT_A2_NG { get; set; }
//            public string FT_A3_NG { get; set; }
//            public string FT_A4_NG { get; set; }
//            public string FT_A5_NG { get; set; }
//            public string TP_NG_DEKI_ONLY { get; set; }
//            public string TP_NG_WITH_QAT { get; set; }
//            public string TP_M_NG { get; set; }
//            public string deki_location { get; set; }
//        }

//        public class LotStatusEnvelope
//        {
//            public List<LotStatusDto> items { get; set; }
//            public int page { get; set; }
//            public int pageSize { get; set; }
//            public int recordsTotal { get; set; }      // ✅ Add total count
//            public int recordsFiltered { get; set; }   // ✅ Add filtered count
//            public bool hasMore { get; set; }
//        }

//        protected void Page_Load(object sender, EventArgs e)
//        {
//            // Page_Load should only serve HTML, not JSON
//        }

//        // Removed pageSize from signature; server controls page size
//        [WebMethod]
//        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
//        public static object GetLotStatus(
//            int page = 1,
//            string search = "",
//            string deviceFilter = "",
//            string locationFilter = "")
//        {
//            try
//            {
//                if (page < 1) page = 1;

//                var result = GetDataLazy(page, search, deviceFilter, locationFilter);
//                return result;
//            }
//            catch (Exception ex)
//            {
//                return new { error = true, message = ex.Message };
//            }
//        }

//        private static LotStatusEnvelope GetDataLazy(int page, string search, string deviceFilter, string locationFilter)
//        {
//            const int PageSize = 50; // server-controlled fixed page size
//            int offset = (page - 1) * PageSize;
//            int fetch = PageSize + 1; // fetch one extra to detect hasMore

//            var items = new List<LotStatusDto>();
//            int totalRecords = 0;
//            int filteredRecords = 0;

//            using (var con = new SqlConnection(Properties.Settings.Default.connectionstring))
//            {
//                con.Open();

//                // 1) total records (unfiltered) - cheap count
//                const string totalCountSql = @"
//                    SELECT COUNT(*)
//                    FROM [QC_DB].[dbo].[MRACS_Done_LOTS]
//                    WHERE status NOT IN ('SHIPPING')
//                      AND LOT_STATUS = 'ONGOING'
//                      AND lot_type = 'MRANK'";

//                using (var cmd = new SqlCommand(totalCountSql, con))
//                {
//                    cmd.CommandTimeout = 120;
//                    totalRecords = (int)cmd.ExecuteScalar();
//                }

//                // Build optional search predicate only when needed (avoid LIKE '%%')
//                bool hasSearch = !string.IsNullOrWhiteSpace(search);
//                string whereSearch = hasSearch ? @"
//                    AND (
//                        lotnumber LIKE @search OR
//                        deki_keepsampling LIKE @search OR
//                        device LIKE @search OR
//                        status LIKE @search OR
//                        deki_location LIKE @search
//                    )" : string.Empty;

//                // 2) Single paged query with filtered count via window function
//                string dataSql = $@"
//                    SELECT
//                        lotnumber,
//                        deki_keepsampling,
//                        device,
//                        CONVERT(VARCHAR(19), dateadded, 120) AS dateadded,
//                        status,
//                        deki_location,
//                        lot_type,
//                        PNASHING,
//                        OSNG,
//                        FT_A1_NG,
//                        FT_A2_NG,
//                        FT_A3_NG,
//                        FT_A4_NG,
//                        FT_A5_NG,
//                        TP_NG_DEKI_ONLY,
//                        TP_NG_WITH_QAT,
//                        TP_M_NG,
//                        COUNT(*) OVER() AS TotalFiltered
//                    FROM [QC_DB].[dbo].[MRACS_Done_LOTS]
//                    WHERE status NOT IN ('SHIPPING')
//                      AND LOT_STATUS = 'ONGOING'
//                      AND lot_type = 'MRANK'
//                      {whereSearch}
//                      AND (@deviceFilter = '' OR device = @deviceFilter)
//                      AND (@locationFilter = '' OR deki_location = @locationFilter)
//                    ORDER BY dateadded DESC, id DESC
//                    OFFSET @offset ROWS FETCH NEXT @fetch ROWS ONLY";

//                using (var cmd = new SqlCommand(dataSql, con))
//                {
//                    cmd.CommandTimeout = 120;
//                    cmd.Parameters.Add("@offset", SqlDbType.Int).Value = offset;
//                    cmd.Parameters.Add("@fetch", SqlDbType.Int).Value = fetch;

//                    if (hasSearch)
//                    {
//                        cmd.Parameters.Add("@search", SqlDbType.VarChar, 4000).Value = "%" + search + "%";
//                    }

//                    cmd.Parameters.Add("@deviceFilter", SqlDbType.VarChar, 200).Value = (object)(deviceFilter ?? "");
//                    cmd.Parameters.Add("@locationFilter", SqlDbType.VarChar, 200).Value = (object)(locationFilter ?? "");

//                    using (var reader = cmd.ExecuteReader())
//                    {
//                        bool firstRow = true;
//                        while (reader.Read())
//                        {
//                            if (firstRow)
//                            {
//                                filteredRecords = reader["TotalFiltered"] != DBNull.Value ? Convert.ToInt32(reader["TotalFiltered"]) : 0;
//                                firstRow = false;
//                            }

//                            items.Add(new LotStatusDto
//                            {
//                                lotnumber = reader["lotnumber"] as string ?? "",
//                                keepsample = reader["deki_keepsampling"] as string ?? "",
//                                device = reader["device"] as string ?? "",
//                                dateadded = reader["dateadded"] as string ?? "",
//                                status = reader["status"] as string ?? "",
//                                deki_location = reader["deki_location"] as string ?? "",
//                                lot_type = reader["lot_type"] as string ?? "",
//                                PNASHING = reader["PNASHING"] as string ?? "",
//                                OSNG = reader["OSNG"] as string ?? "",
//                                FT_A1_NG = reader["FT_A1_NG"] as string ?? "",
//                                FT_A2_NG = reader["FT_A2_NG"] as string ?? "",
//                                FT_A3_NG = reader["FT_A3_NG"] as string ?? "",
//                                FT_A4_NG = reader["FT_A4_NG"] as string ?? "",
//                                FT_A5_NG = reader["FT_A5_NG"] as string ?? "",
//                                TP_NG_DEKI_ONLY = reader["TP_NG_DEKI_ONLY"] as string ?? "",
//                                TP_NG_WITH_QAT = reader["TP_NG_WITH_QAT"] as string ?? "",
//                                TP_M_NG = reader["TP_M_NG"] as string ?? ""
//                            });
//                        }
//                    }
//                }
//            }

//            // detect hasMore using the extra fetched row
//            bool hasMore = items.Count > PageSize;
//            if (hasMore)
//            {
//                items.RemoveAt(items.Count - 1); // trim the extra row
//            }

//            return new LotStatusEnvelope
//            {
//                items = items,
//                page = page,
//                pageSize = PageSize,
//                recordsTotal = totalRecords,
//                recordsFiltered = filteredRecords,
//                hasMore = hasMore
//            };
//        }
//    }
//}

using Newtonsoft.Json;
using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.Services;
using System.Web.Script.Services;

namespace MRACS
{
    public partial class load_lotstatus : Page
    {
        public class LotStatusDto
        {
            public string lotnumber { get; set; }
            public string keepsample { get; set; }
            public string device { get; set; }
            public string dateadded { get; set; }  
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
        }

        public class LotStatusEnvelope
        {
            public List<LotStatusDto> items { get; set; }
            public int page { get; set; }
            public int pageSize { get; set; }
            public int recordsTotal { get; set; }      
            public int recordsFiltered { get; set; }   
            public bool hasMore { get; set; }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            // Page_Load should only serve HTML, not JSON
        }

        // Removed pageSize from signature; server controls page size
        //[WebMethod]
        //[ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        //public static object GetLotStatus(
        //    int page = 1,
        //    string search = "",
        //    string deviceFilter = "",
        //    string locationFilter = "")
        //{
        //    try
        //    {
        //        if (page < 1) page = 1;

        //        var result = GetDataLazy(page, search, deviceFilter, locationFilter);
        //        return result;
        //    }
        //    catch (Exception ex)
        //    {
        //        return new { error = true, message = ex.Message };
        //    }
        //}
        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public static object GetDataLazy(
            int draw,
            int start,
            int length,
            string search,
            string deviceFilter,
            string locationFilter)
        {
            const int MaxRows = 10000;

            try
            {
                // DataTables paging guards
                if (start < 0) start = 0;
                if (start >= MaxRows) start = MaxRows;

                // enforce allowed page sizes
                if (length != 10 && length != 50 && length != 100)
                    length = 10; // or 100 if you prefer

                // do not go beyond 10k window
                if (start + length > MaxRows)
                    length = Math.Max(0, MaxRows - start);

                // extra row for hasMore (optional, but useful)
                int fetch = Math.Min(length + 1, Math.Max(0, MaxRows - start));

                var items = new List<LotStatusDto>();

                using (var con = new SqlConnection(Properties.Settings.Default.connectionstring))
                {
                    con.Open();

                    bool hasSearch = !string.IsNullOrWhiteSpace(search);
                    string whereSearch = hasSearch ? @"
  AND (
      lotnumber LIKE @search OR
      deki_keepsampling LIKE @search OR
      device LIKE @search OR
      status LIKE @search OR
      deki_location LIKE @search
  )" : string.Empty;

                    string sql = $@"
;WITH Base AS
(
    SELECT TOP ({MaxRows})
        id,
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
        TP_M_NG
    FROM [QC_DB].[dbo].[MRACS_Done_LOTS]
    WHERE status <> 'SHIPPING'
      AND LOT_STATUS = 'ONGOING'
      AND lot_type = 'MRANK'
    ORDER BY dateadded DESC, id DESC
),
Filtered AS
(
    SELECT *
    FROM Base
    WHERE (@deviceFilter = '' OR device = @deviceFilter)
      AND (@locationFilter = '' OR deki_location = @locationFilter)
      {whereSearch}
)
SELECT
    lotnumber,
    deki_keepsampling,
    device,
    CONVERT(VARCHAR(19), dateadded, 120) AS dateadded,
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
    TP_M_NG
FROM Filtered
ORDER BY dateadded DESC, id DESC
OFFSET @start ROWS FETCH NEXT @fetch ROWS ONLY;
";

                    using (var cmd = new SqlCommand(sql, con))
                    {
                        cmd.CommandTimeout = 120;

                        cmd.Parameters.Add("@start", SqlDbType.Int).Value = start;
                        cmd.Parameters.Add("@fetch", SqlDbType.Int).Value = fetch;

                        cmd.Parameters.Add("@deviceFilter", SqlDbType.VarChar, 200).Value = deviceFilter ?? "";
                        cmd.Parameters.Add("@locationFilter", SqlDbType.VarChar, 200).Value = locationFilter ?? "";

                        if (hasSearch)
                            cmd.Parameters.Add("@search", SqlDbType.VarChar, 4000).Value = "%" + search + "%";

                        using (var reader = cmd.ExecuteReader())
                        {
                            while (reader.Read())
                            {
                                items.Add(new LotStatusDto
                                {
                                    lotnumber = reader["lotnumber"] as string ?? "",
                                    keepsample = reader["deki_keepsampling"] as string ?? "",
                                    device = reader["device"] as string ?? "",
                                    dateadded = reader["dateadded"] as string ?? "",
                                    status = reader["status"] as string ?? "",
                                    deki_location = reader["deki_location"] as string ?? "",
                                    lot_type = reader["lot_type"] as string ?? "",
                                    PNASHING = reader["PNASHING"] as string ?? "",
                                    OSNG = reader["OSNG"] as string ?? "",
                                    FT_A1_NG = reader["FT_A1_NG"] as string ?? "",
                                    FT_A2_NG = reader["FT_A2_NG"] as string ?? "",
                                    FT_A3_NG = reader["FT_A3_NG"] as string ?? "",
                                    FT_A4_NG = reader["FT_A4_NG"] as string ?? "",
                                    FT_A5_NG = reader["FT_A5_NG"] as string ?? "",
                                    TP_NG_DEKI_ONLY = reader["TP_NG_DEKI_ONLY"] as string ?? "",
                                    TP_NG_WITH_QAT = reader["TP_NG_WITH_QAT"] as string ?? "",
                                    TP_M_NG = reader["TP_M_NG"] as string ?? ""
                                });
                            }
                        }
                    }
                }

                // optional: hasMore detection inside 10k
                bool hasMore = items.Count > length;
                if (hasMore) items.RemoveAt(items.Count - 1);

                return new
                {
                    draw = draw,
                    data = items,
                    recordsTotal = MaxRows,
                    recordsFiltered = MaxRows
                };
            }
            catch (Exception ex)
            {
                return new { error = true, message = ex.Message };
            }
        }
        //public static LotStatusEnvelope GetDataLazy(int page,int PageSize, string search, string deviceFilter, string locationFilter)
        //{
        //    int offset = (page - 1) * PageSize;
        //    int fetch = PageSize + 1; // fetch one extra to detect hasMore

        //    var items = new List<LotStatusDto>();
        //    int totalRecords = 0;
        //    int filteredRecords = 0;

        //    using (var con = new SqlConnection(Properties.Settings.Default.connectionstring))
        //    {
        //        con.Open();

        //        // 1) total records (unfiltered) - cheap count
        //        const string totalCountSql = @"
        //            SELECT COUNT(*)
        //            FROM [QC_DB].[dbo].[MRACS_Done_LOTS]
        //            WHERE status NOT IN ('SHIPPING')
        //              AND LOT_STATUS = 'ONGOING'
        //              AND lot_type = 'MRANK'";

        //        using (var cmd = new SqlCommand(totalCountSql, con))
        //        {
        //            cmd.CommandTimeout = 120;
        //            totalRecords = (int)cmd.ExecuteScalar();
        //        }

        //        // Build optional search predicate only when needed (avoid LIKE '%%')
        //        bool hasSearch = !string.IsNullOrWhiteSpace(search);
        //        string whereSearch = hasSearch ? @"
        //            AND (
        //                lotnumber LIKE @search OR
        //                deki_keepsampling LIKE @search OR
        //                device LIKE @search OR
        //                status LIKE @search OR
        //                deki_location LIKE @search
        //            )" : string.Empty;
        //        // adjust1 query

        //        string dataSql = $@"
        //            SELECT
        //                lotnumber,
        //                deki_keepsampling,
        //                device,
        //                CONVERT(VARCHAR(19), dateadded, 120) AS dateadded,
        //                status,
        //                deki_location,
        //                lot_type,
        //                PNASHING,
        //                OSNG,
        //                FT_A1_NG,
        //                FT_A2_NG,
        //                FT_A3_NG,
        //                FT_A4_NG,
        //                FT_A5_NG,
        //                TP_NG_DEKI_ONLY,
        //                TP_NG_WITH_QAT,
        //                TP_M_NG,
        //                COUNT(*) OVER() AS TotalFiltered
        //            FROM [QC_DB].[dbo].[MRACS_Done_LOTS]
        //            WHERE status NOT IN ('SHIPPING')
        //              AND LOT_STATUS = 'ONGOING'
        //              AND lot_type = 'MRANK'
        //              {whereSearch}
        //              AND (@deviceFilter = '' OR device = @deviceFilter)
        //              AND (@locationFilter = '' OR deki_location = @locationFilter)
        //            ORDER BY dateadded DESC, id DESC
        //            OFFSET @offset ROWS FETCH NEXT @fetch ROWS ONLY";

        //        using (var cmd = new SqlCommand(dataSql, con))
        //        {
        //            cmd.CommandTimeout = 120;
        //            cmd.Parameters.Add("@offset", SqlDbType.Int).Value = offset;
        //            cmd.Parameters.Add("@fetch", SqlDbType.Int).Value = fetch;

        //            if (hasSearch)
        //            {
        //                cmd.Parameters.Add("@search", SqlDbType.VarChar, 4000).Value = "%" + search + "%";
        //            }

        //            cmd.Parameters.Add("@deviceFilter", SqlDbType.VarChar, 200).Value = (object)(deviceFilter ?? "");
        //            cmd.Parameters.Add("@locationFilter", SqlDbType.VarChar, 200).Value = (object)(locationFilter ?? "");

        //            using (var reader = cmd.ExecuteReader())
        //            {
        //                bool firstRow = true;
        //                while (reader.Read())
        //                {
        //                    if (firstRow)
        //                    {
        //                        filteredRecords = reader["TotalFiltered"] != DBNull.Value ? Convert.ToInt32(reader["TotalFiltered"]) : 0;
        //                        firstRow = false;
        //                    }

        //                    items.Add(new LotStatusDto
        //                    {
        //                        lotnumber = reader["lotnumber"] as string ?? "",
        //                        keepsample = reader["deki_keepsampling"] as string ?? "",
        //                        device = reader["device"] as string ?? "",
        //                        dateadded = reader["dateadded"] as string ?? "",
        //                        status = reader["status"] as string ?? "",
        //                        deki_location = reader["deki_location"] as string ?? "",
        //                        lot_type = reader["lot_type"] as string ?? "",
        //                        PNASHING = reader["PNASHING"] as string ?? "",
        //                        OSNG = reader["OSNG"] as string ?? "",
        //                        FT_A1_NG = reader["FT_A1_NG"] as string ?? "",
        //                        FT_A2_NG = reader["FT_A2_NG"] as string ?? "",
        //                        FT_A3_NG = reader["FT_A3_NG"] as string ?? "",
        //                        FT_A4_NG = reader["FT_A4_NG"] as string ?? "",
        //                        FT_A5_NG = reader["FT_A5_NG"] as string ?? "",
        //                        TP_NG_DEKI_ONLY = reader["TP_NG_DEKI_ONLY"] as string ?? "",
        //                        TP_NG_WITH_QAT = reader["TP_NG_WITH_QAT"] as string ?? "",
        //                        TP_M_NG = reader["TP_M_NG"] as string ?? ""
        //                    });
        //                }
        //            }
        //        }
        //    }

        //    // detect hasMore using the extra fetched row
        //    bool hasMore = items.Count > PageSize;
        //    if (hasMore)
        //    {
        //        items.RemoveAt(items.Count - 1); // trim the extra row
        //    }

        //    return new LotStatusEnvelope
        //    {
        //        items = items,
        //        page = page,
        //        pageSize = PageSize,
        //        recordsTotal = totalRecords,
        //        recordsFiltered = filteredRecords,
        //        hasMore = hasMore
        //    };
        //}
    }
}
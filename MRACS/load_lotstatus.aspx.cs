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

using GemBox.Spreadsheet;
using Newtonsoft.Json;
using System;
using System.Globalization;
using System.IO;
using System.Web;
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
        [WebMethod(EnableSession = true)]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public static string ExportQatToExcel(string locationFilter, string startDate, string endDate)
        {
            var context = HttpContext.Current;
            if (context.Session == null || context.Session["empno"] == null)
                throw new InvalidOperationException("Please log in before exporting.");

            // Require valid calendar dates and include the entire end date.
            DateTime startDt;
            DateTime endDt;
            if (!DateTime.TryParseExact(startDate, "yyyy-MM-dd", CultureInfo.InvariantCulture,
                    DateTimeStyles.None, out startDt) ||
                !DateTime.TryParseExact(endDate, "yyyy-MM-dd", CultureInfo.InvariantCulture,
                    DateTimeStyles.None, out endDt) ||
                startDt < new DateTime(1753, 1, 1) || endDt < startDt ||
                endDt >= DateTime.MaxValue.Date)
            {
                throw new ArgumentException("Please select a valid date range.");
            }

            locationFilter = locationFilter ?? "";
            SpreadsheetInfo.SetLicense("E5M9-UYGW-HF3O-VETZ");

            // Load the prepared workbook instead of rebuilding headers and widths on every export.
            var totalTimer = System.Diagnostics.Stopwatch.StartNew();
            var stageTimer = System.Diagnostics.Stopwatch.StartNew();
            string templatePath = context.Server.MapPath("~/Templates/QAT XSD Data Template.xlsx");
            var workbook = ExcelFile.Load(templatePath);
            var worksheets = new[]
            {
                workbook.Worksheets["QAT WIP"],
                workbook.Worksheets["Done Lots"]
            };
            const int HeaderRow = 7;
            const int DataStartRow = HeaderRow + 1;
            const int TemplateColumnCount = 227;
            var nextRows = new[] { DataStartRow, DataStartRow };

            foreach (var sheet in worksheets)
            {
                sheet.Cells["C2"].Value = DateTime.Now;
                sheet.Cells["C2"].Style.NumberFormat = "yyyy-MM-dd hh:mm:ss tt";
                sheet.Cells["C3"].Value = startDt;
                sheet.Cells["C3"].Style.NumberFormat = "yyyy-MM-dd";
                sheet.Cells["C4"].Value = endDt;
                sheet.Cells["C4"].Style.NumberFormat = "yyyy-MM-dd";
                sheet.Cells["C5"].Value = locationFilter == "" ? "All Floors" : locationFilter;
            }
            long templateMs = stageTimer.ElapsedMilliseconds;

            // Temporary stage timings: measure SQL, writing and saving independently.
            var sqlReadTimer = new System.Diagnostics.Stopwatch();
            var excelWriteTimer = new System.Diagnostics.Stopwatch();
            long sqlStartupMs = 0;
            long formatMs = 0;

            // Use the tested read-only query; do not apply table pagination or TOP limits.
            // last_update is a shared lot timestamp, not a per-flow XSD encoding date.
            const string sql = @"
SELECT D.*,
       V.LOT_STATUS AS QAT_LOT_STATUS,
       V.PNASHING AS QAT_PNASHING,
       V.OSNG AS QAT_OSNG,
       V.FT_A1_NG AS QAT_FT_A1_NG,
       V.FT_A2_NG AS QAT_FT_A2_NG,
       V.FT_A3_NG AS QAT_FT_A3_NG,
       V.FT_A4_NG AS QAT_FT_A4_NG,
       V.FT_A5_NG AS QAT_FT_A5_NG,
       V.TP_NG_DEKI_ONLY AS QAT_TP_NG_DEKI_ONLY,
       V.TP_NG_WITH_QAT AS QAT_TP_NG_WITH_QAT,
       V.TP_M_NG AS QAT_TP_M_NG
FROM [QC_DB].[dbo].[MRACS_Done_LOTS] AS V
INNER JOIN [QC_DB].[dbo].[MRACS_data] AS D ON D.id = V.id
WHERE V.status <> 'SHIPPING'
    AND V.lot_type = 'MRANK'
    AND V.LOT_STATUS IN ('ONGOING', 'DONE')
    AND V.last_update >= @startDate
    AND V.last_update < @endExclusive
    AND (@locationFilter = '' OR V.deki_location = @locationFilter)
    AND EXISTS (
        SELECT 1
        FROM [QC_DB].[dbo].[Accounts] AS A
        WHERE A.department = 'XSD'
          AND A.empno IN (
              D.png_updated_by, D.ong_updated_by,
              D.ft_a1_updated_by, D.ft_a2_updated_by,
              D.ft_a3_updated_by, D.ft_a4_updated_by,
              D.ft_a5_updated_by, D.tp_updated_by
          )
    )
ORDER BY V.last_update DESC, V.id DESC;";

            using (var con = new SqlConnection(Properties.Settings.Default.connectionstring))
            using (var cmd = new SqlCommand(sql, con))
            {
                cmd.CommandTimeout = 120;
                cmd.Parameters.Add("@startDate", SqlDbType.DateTime).Value = startDt;
                cmd.Parameters.Add("@endExclusive", SqlDbType.DateTime).Value = endDt.AddDays(1);
                cmd.Parameters.Add("@locationFilter", SqlDbType.VarChar, 200).Value = locationFilter;
                stageTimer.Restart();
                con.Open();

                using (var reader = cmd.ExecuteReader())
                {
                    sqlStartupMs = stageTimer.ElapsedMilliseconds;
                    int columnCount = reader.FieldCount;
                    if (columnCount != TemplateColumnCount)
                        throw new InvalidOperationException("QAT export column count does not match the template. Update the template before exporting.");

                    var values = new object[columnCount];
                    int statusColumn = reader.GetOrdinal("QAT_LOT_STATUS");
                    var exportColumns = new int[columnCount];
                    stageTimer.Restart();

                    // Keep the original MRACS header labels and widths.
                    // Refresh a label only if its SQL field differs, ignoring spaces and case.
                    for (int col = 0; col < columnCount; col++)
                    {
                        // Move QAT Lot Status beside Status; keep all other fields in order.
                        int exportColumn = col;
                        if (col == statusColumn)
                            exportColumn = 2;
                        else if (col >= 2 && col < statusColumn)
                            exportColumn++;

                        exportColumns[col] = exportColumn;
                        string header = reader.GetName(col);
                        bool isDate = reader.GetFieldType(col) == typeof(DateTime);
                        foreach (var sheet in worksheets)
                        {
                            string templateHeader = Convert.ToString(sheet.Cells[HeaderRow, exportColumn].Value);
                            if (!string.Equals(templateHeader.Replace(" ", "_"),
                                header, StringComparison.OrdinalIgnoreCase))
                            {
                                sheet.Cells[HeaderRow, exportColumn].Value = header;
                            }

                            if (isDate)
                                sheet.Columns[exportColumn].Style.NumberFormat = "yyyy-mm-dd hh:mm:ss";
                        }
                    }
                    formatMs = stageTimer.ElapsedMilliseconds;

                    // Reuse a single row buffer and leave database NULL values blank.
                    while (true)
                    {
                        sqlReadTimer.Start();
                        bool hasRow = reader.Read();
                        if (hasRow)
                            reader.GetValues(values);
                        sqlReadTimer.Stop();

                        if (!hasRow)
                            break;

                        excelWriteTimer.Start();
                        int sheetIndex = (string)values[statusColumn] == "DONE" ? 1 : 0;
                        if (nextRows[sheetIndex] >= 1048576)
                            throw new InvalidOperationException("The report exceeds the Excel row limit. Select a shorter date range.");

                        var row = worksheets[sheetIndex].Rows[nextRows[sheetIndex]];
                        for (int col = 0; col < columnCount; col++)
                        {
                            if (values[col] != DBNull.Value)
                                row.Cells[exportColumns[col]].Value = values[col];
                        }

                        nextRows[sheetIndex]++;
                        excelWriteTimer.Stop();
                    }

                    stageTimer.Restart();
                    for (int i = 0; i < worksheets.Length; i++)
                    {
                        var sheet = worksheets[i];
                        int lastRow = nextRows[i] - 1;
                        if (lastRow > HeaderRow)
                        {
                            sheet.Cells.GetSubrangeAbsolute(HeaderRow, 0, lastRow, columnCount - 1).Filter();
                            var dataRange = sheet.Cells.GetSubrangeAbsolute(DataStartRow, 0, lastRow, columnCount - 1);
                            sheet.ConditionalFormatting.AddFormula(dataRange.Name, "MOD(ROW(),2)=0")
                                .Style.FillPattern.PatternBackgroundColor = SpreadsheetColor.FromArgb(242, 242, 242);
                        }
                    }
                    formatMs += stageTimer.ElapsedMilliseconds;
                }
            }

            // Keep the existing Output download convention with a unique filename.
            string outputFolder = context.Server.MapPath("~/Output/");
            Directory.CreateDirectory(outputFolder);
            string fileName = $"QAT XSD Report_{startDt:yyyy-MM-dd}_TO_{endDt:yyyy-MM-dd}_{Guid.NewGuid():N}.xlsx";
            stageTimer.Restart();
            workbook.Save(Path.Combine(outputFolder, fileName));
            long saveMs = stageTimer.ElapsedMilliseconds;

            // Temporary, count-only diagnostics for comparing the same date range and floor.
            System.Diagnostics.Trace.TraceInformation(
                "QAT Excel export: {0} WIP rows, {1} Done rows; template: {2} ms; SQL startup: {3} ms; SQL read: {4} ms; Excel write: {5} ms; format/filter: {6} ms; save: {7} ms; total: {8} ms",
                nextRows[0] - DataStartRow, nextRows[1] - DataStartRow, templateMs, sqlStartupMs,
                sqlReadTimer.ElapsedMilliseconds, excelWriteTimer.ElapsedMilliseconds,
                formatMs, saveMs, totalTimer.ElapsedMilliseconds);

            return "Output/" + fileName;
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
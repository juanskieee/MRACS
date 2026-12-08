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


        protected void Page_Load(object sender, EventArgs e)
        {
            // Page_Load should only serve HTML, not JSON
        }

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

            DateTime startDt;
            DateTime endDt;

            if (!DateTime.TryParseExact(
                    startDate,
                    "yyyy-MM-dd",
                    CultureInfo.InvariantCulture,
                    DateTimeStyles.None,
                    out startDt)
                || !DateTime.TryParseExact(
                    endDate,
                    "yyyy-MM-dd",
                    CultureInfo.InvariantCulture,
                    DateTimeStyles.None,
                    out endDt)
                || startDt < new DateTime(1753, 1, 1)
                || endDt < startDt
                || endDt >= DateTime.MaxValue.Date)
            {
                throw new ArgumentException("Please select a valid date range.");
            }

            locationFilter = locationFilter ?? "";

            SpreadsheetInfo.SetLicense("E5M9-UYGW-HF3O-VETZ");

            string templatePath = context.Server.MapPath("~/Templates/Excel/QAT XSD Data Template.xlsx");
            var workbook = ExcelFile.Load(templatePath);

            var worksheets = new[]
            {
                workbook.Worksheets["QAT WIP"],
                workbook.Worksheets["Done Lots"]
            };

            const int HeaderRow = 6;
            const int DataStartRow = HeaderRow + 1;
            const int OriginalDataColumnCount = 216;
            const int TemplateColumnCount = 227;

            var nextRows = new[] { DataStartRow, DataStartRow };

            foreach (var sheet in worksheets)
            {
                sheet.Cells["C2"].Value = DateTime.Now;
                sheet.Cells["C2"].Style.NumberFormat = 
                    "yyyy-MM-dd hh:mm:ss tt";

                sheet.Cells["C3"].Value = startDt;
                sheet.Cells["C3"].Style.NumberFormat = 
                    "yyyy-MM-dd";

                sheet.Cells["C4"].Value = endDt;
                sheet.Cells["C4"].Style.NumberFormat = 
                    "yyyy-MM-dd";

                sheet.Cells["C5"].Value =
                    locationFilter == "" ? "All Floors" : locationFilter;
            }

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
            INNER JOIN [QC_DB].[dbo].[MRACS_data] AS D
                ON D.id = V.id
            WHERE V.status <> 'SHIPPING'
              AND V.lot_type = 'MRANK'
              AND V.LOT_STATUS IN ('ONGOING', 'DONE')
              AND V.last_update >= @startDate
              AND V.last_update < @endExclusive
              AND (@locationFilter = '' OR V.deki_location = @locationFilter)
              AND EXISTS
              (
                  SELECT 1
                  FROM [QC_DB].[dbo].[Accounts] AS A
                  WHERE A.department = 'XSD'
                    AND A.empno IN
                    (
                        D.png_updated_by,
                        D.ong_updated_by,
                        D.ft_a1_updated_by,
                        D.ft_a2_updated_by,
                        D.ft_a3_updated_by,
                        D.ft_a4_updated_by,
                        D.ft_a5_updated_by,
                        D.tp_updated_by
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

                con.Open();

                using (var reader = cmd.ExecuteReader())
                {
                    int columnCount = reader.FieldCount;

                    var timestampColumns = new[]
                    {
                        "png_dateupdated", "ong_dateupdated",
                        "ft_a1_dateupdated", "ft_a2_dateupdated", "ft_a3_dateupdated",
                        "ft_a4_dateupdated", "ft_a5_dateupdated",
                        "tp_dateupdated", "tp_dateupdated1", "tpm_dateupdated"
                    };
                    bool hasTimestamps = columnCount == TemplateColumnCount + timestampColumns.Length;

                    if (columnCount != TemplateColumnCount && !hasTimestamps)
                    {
                        throw new InvalidOperationException(
                            "QAT export column count does not match the template. Update the template before exporting.");
                    }

                    var values = new object[columnCount];
                    int statusColumn = reader.GetOrdinal("QAT_LOT_STATUS");
                    int masterColumn = reader.GetOrdinal("last_update") + 1; // QAT status occupies column 2.

                    if (statusColumn != OriginalDataColumnCount + (hasTimestamps ? timestampColumns.Length : 0))
                        throw new InvalidOperationException("Unexpected QAT export column order.");

                    if (hasTimestamps)
                    {
                        for (int i = 0; i < timestampColumns.Length; i++)
                        {
                            int col = OriginalDataColumnCount + i;
                            if (!string.Equals(reader.GetName(col), timestampColumns[i], StringComparison.OrdinalIgnoreCase)
                                || reader.GetFieldType(col) != typeof(DateTime))
                                throw new InvalidOperationException("Unexpected QAT timestamp column: " + reader.GetName(col));
                        }
                    }

                    var exportColumns = new int[columnCount];

                    for (int col = 0; col < columnCount; col++)
                    {
                        int exportColumn = col;

                        if (col == statusColumn)
                            exportColumn = 2;
                        else if (hasTimestamps && col >= OriginalDataColumnCount && col < statusColumn)
                            exportColumn = TemplateColumnCount + col - OriginalDataColumnCount;
                        else if (hasTimestamps && col > statusColumn)
                            exportColumn -= timestampColumns.Length;
                        else if (col >= 2 && col < statusColumn)
                            exportColumn++;

                        exportColumns[col] = exportColumn;

                        string header = reader.GetName(col);
                        bool isDate = reader.GetFieldType(col) == typeof(DateTime);

                        foreach (var sheet in worksheets)
                        {
                            string templateHeader =
                                Convert.ToString(sheet.Cells[HeaderRow, exportColumn].Value);

                            if (!string.Equals(
                                    templateHeader.Replace(" ", "_"),
                                    header,
                                    StringComparison.OrdinalIgnoreCase))
                            {
                                sheet.Cells[HeaderRow, exportColumn].Value = header;
                            }

                            if (hasTimestamps && exportColumn >= TemplateColumnCount)
                            {
                                // Append timestamps after the original QAT columns, preserving their positions.
                                sheet.Columns[exportColumn].Width = sheet.Columns[masterColumn].Width;
                                sheet.Cells[HeaderRow, exportColumn].Style = sheet.Cells[HeaderRow, masterColumn].Style;
                            }

                            if (isDate)
                                sheet.Columns[exportColumn].Style.NumberFormat = "yyyy-mm-dd hh:mm:ss";
                        }
                    }

                    while (reader.Read())
                    {
                        reader.GetValues(values);

                        int sheetIndex =
                            string.Equals(values[statusColumn]?.ToString(), "DONE", StringComparison.OrdinalIgnoreCase)
                                ? 1
                                : 0;

                        if (nextRows[sheetIndex] >= 1048576)
                        {
                            throw new InvalidOperationException(
                                "The report exceeds the Excel row limit. Select a shorter date range.");
                        }

                        var row = worksheets[sheetIndex].Rows[nextRows[sheetIndex]];

                        for (int col = 0; col < columnCount; col++)
                        {
                            if (values[col] != DBNull.Value)
                            {
                                row.Cells[exportColumns[col]].Value = values[col];
                            }
                        }

                        nextRows[sheetIndex]++;
                    }

                    for (int i = 0; i < worksheets.Length; i++)
                    {
                        var sheet = worksheets[i];
                        int lastRow = nextRows[i] - 1;

                        if (lastRow > HeaderRow)
                        {
                            sheet.Cells
                                .GetSubrangeAbsolute(HeaderRow, 0, lastRow, columnCount - 1)
                                .Filter();

                            var dataRange = sheet.Cells.GetSubrangeAbsolute(
                                DataStartRow,
                                0,
                                lastRow,
                                columnCount - 1);

                            sheet.ConditionalFormatting
                                .AddFormula(dataRange.Name, "MOD(ROW(),2)=0")
                                .Style.FillPattern.PatternBackgroundColor =
                                    SpreadsheetColor.FromArgb(242, 242, 242);
                        }
                    }
                }
            }

            string outputFolder = context.Server.MapPath("~/Output/");
            Directory.CreateDirectory(outputFolder);

            string fileName =
                $"QAT Encode Report_{startDt:yyyy-MM-dd}_TO_{endDt:yyyy-MM-dd}.xlsx";

            workbook.Save(Path.Combine(outputFolder, fileName));

            return "Output/" + fileName;
        }
    }
}
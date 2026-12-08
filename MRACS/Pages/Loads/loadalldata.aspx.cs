using GemBox.Spreadsheet;
using Newtonsoft.Json;
using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Diagnostics;
using System.Linq;
using System.Web;
using System.Web.Services;
using System.Web.Services.Description;
using System.Web.UI;
using System.Web.UI.WebControls;
using System.Drawing;

namespace MRACS
{

    public partial class loadalldata : System.Web.UI.Page
    {
        SqlConnection con = new SqlConnection(Properties.Settings.Default.connectionstring);

        // adjust1 table (ok)

        [WebMethod]
        public static object GetData(int start, int length, string search, string pkgFilter, string deviceFilter, string locationFilter)
        {
            try
            {
                int totalRecords = 0;
                int filteredRecords = 0;
                if (start < 0) start = 0;

                if (length != 10 && length != 50 && length != 100)
                    length = 10;

                var datas = new List<databseloadclass>();

                using (SqlConnection con = new SqlConnection(Properties.Settings.Default.connectionstring))
                {
                    con.Open();

                    using (SqlCommand cmd = new SqlCommand("dbo.sp_GetLatestMRACSStatus", con))
                    {
                        cmd.CommandType = CommandType.StoredProcedure;

                        cmd.Parameters.Add("@Start", SqlDbType.Int).Value = start;
                        cmd.Parameters.Add("@Length", SqlDbType.Int).Value = length;

                        cmd.Parameters.Add("@StartDate", SqlDbType.DateTime).Value = DBNull.Value;

                        cmd.Parameters.Add("@Search", SqlDbType.NVarChar, 200)
    .Value = string.IsNullOrEmpty(search) ? (object)DBNull.Value : search;

                        cmd.Parameters.Add("@Pkg", SqlDbType.NVarChar, 50)
                            .Value = string.IsNullOrEmpty(pkgFilter) ? (object)DBNull.Value : pkgFilter;

                        cmd.Parameters.Add("@Device", SqlDbType.NVarChar, 50)
                            .Value = string.IsNullOrEmpty(deviceFilter) ? (object)DBNull.Value : deviceFilter;

                        cmd.Parameters.Add("@Location", SqlDbType.NVarChar, 50)
                            .Value = string.IsNullOrEmpty(locationFilter) ? (object)DBNull.Value : locationFilter;

                        using (SqlDataReader reader = cmd.ExecuteReader())
                        {
                            // ✅ TOTAL
                            if (reader.Read())
                                totalRecords = Convert.ToInt32(reader["TotalRecords"]);

                            // ✅ FILTERED
                            reader.NextResult();
                            if (reader.Read())
                                filteredRecords = Convert.ToInt32(reader["FilteredRecords"]);

                            // ✅ DATA
                            reader.NextResult();
                            while (reader.Read())
                            {
                                datas.Add(new databseloadclass
                                {
                                    id = reader["id"]?.ToString(),
                                    lotnumber = reader["lotnumber"]?.ToString(),
                                    keepsample = reader["deki_keepsampling"]?.ToString(),
                                    lot_type = reader["lot_type"]?.ToString(),
                                    status = reader["status"]?.ToString(),
                                    pkg = reader["pkg"]?.ToString(),
                                    device = reader["device"]?.ToString(),
                                    deki_location = reader["deki_location"]?.ToString(),
                                    proceedby = reader["proceedby"]?.ToString(),
                                    dateadded = reader["dateadded"] != DBNull.Value
                                        ? Convert.ToDateTime(reader["dateadded"]).ToString("yyyy-MM-dd HH:mm")
                                        : "N/A",
                                    dateupdated = reader["last_update"] != DBNull.Value
                                        ? Convert.ToDateTime(reader["last_update"]).ToString("yyyy-MM-dd HH:mm")
                                        : "No updates yet"
                                });
                            }
                        }

                    }
                }

                return new
                {

                    data = datas,
                    recordsTotal = totalRecords,      
                    recordsFiltered = filteredRecords

                };
            }
            catch (Exception ex)
            {
                return new { error = true, message = ex.Message };
            }
        }

        // Keep the old endpoints for compatibility and like-for-like timing comparisons.
        [WebMethod]
        public static string GetPackages()
        {
            return GetSingleFilter("packages",
                "SELECT pkg FROM [QC_DB].[dbo].[MRACS_pkg_tbl] WITH (NOLOCK) WHERE pkg IS NOT NULL GROUP BY pkg ORDER BY pkg");
        }

        [WebMethod]
        public static string GetDevices()
        {
            return GetSingleFilter("devices",
                "SELECT device FROM dbo.MRACS_data WITH (NOLOCK) WHERE device IS NOT NULL GROUP BY device ORDER BY device");
        }

        [WebMethod]
        public static string GetLocations()
        {
            return GetSingleFilter("locations",
                "SELECT DISTINCT floor FROM [QC_DB].[dbo].[MRACS_pkg_tbl] WHERE floor IS NOT NULL ORDER BY floor");
        }

        [WebMethod]
        public static string GetFilters()
        {
            var total = Stopwatch.StartNew();
            var timings = new List<string>();

            List<string> packages, devices, locations;
            using (var connection = new SqlConnection(Properties.Settings.Default.connectionstring))
            {
                var timer = Stopwatch.StartNew();
                connection.Open();
                AddFilterTiming(timings, "connection", timer);

                // Same sources, null filtering, ordering and NOLOCK behavior as the original endpoints.
                packages = ReadFilterValues(connection,
                    "SELECT DISTINCT pkg FROM [QC_DB].[dbo].[MRACS_pkg_tbl] WITH (NOLOCK) WHERE pkg IS NOT NULL ORDER BY pkg",
                    "packages", timings);
                devices = ReadFilterValues(connection,
                    "SELECT DISTINCT device FROM dbo.MRACS_data WITH (NOLOCK) WHERE device IS NOT NULL ORDER BY device",
                    "devices", timings);
                locations = ReadFilterValues(connection,
                    "SELECT DISTINCT floor FROM [QC_DB].[dbo].[MRACS_pkg_tbl] WHERE floor IS NOT NULL ORDER BY floor",
                    "locations", timings);

            }

            return SerializeFilters(new { Packages = packages, Devices = devices, Locations = locations },
                timings, total, "GetFilters");
        }

        private static string GetSingleFilter(string name, string query)
        {
            var total = Stopwatch.StartNew();
            var timings = new List<string>();
            List<string> values;

            using (var connection = new SqlConnection(Properties.Settings.Default.connectionstring))
            {
                var timer = Stopwatch.StartNew();
                connection.Open();
                AddFilterTiming(timings, "connection", timer);
                values = ReadFilterValues(connection, query, name, timings);
            }

            return SerializeFilters(values, timings, total, name);
        }

        private static List<string> ReadFilterValues(SqlConnection connection, string query,
            string name, List<string> timings)
        {
            var values = new List<string>();
            var timer = Stopwatch.StartNew();
            using (var command = new SqlCommand(query, connection))
            using (var reader = command.ExecuteReader())
            {
                while (reader.Read())
                {
                    if (!reader.IsDBNull(0))
                        values.Add(name == "locations" ? reader.GetValue(0).ToString() : reader.GetString(0));
                }
            }

            // Include reading/materializing the result, not just ExecuteReader().
            AddFilterTiming(timings, name, timer);
            return values;
        }

        private static void AddFilterTiming(List<string> timings, string name, Stopwatch timer)
        {
            timings.Add(name + ";dur=" + timer.Elapsed.TotalMilliseconds.ToString("0.###",
                System.Globalization.CultureInfo.InvariantCulture));
        }

        private static string SerializeFilters(object data, List<string> timings, Stopwatch total, string endpoint)
        {
            var timer = Stopwatch.StartNew();
            string json = JsonConvert.SerializeObject(data);
            AddFilterTiming(timings, "json", timer);
            AddFilterTiming(timings, "method", total);

            // ASP.NET serializes the outer d wrapper after this method returns.
            string timing = string.Join(", ", timings);
            HttpContext.Current.Response.AppendHeader("Server-Timing", timing);
            System.Diagnostics.Trace.TraceInformation("MRACS filter {0}: {1}", endpoint, timing);
            return json;
        }

        // Updated By 13999: Export using Excel template
        [WebMethod]
        public static string ExportFilteredToExcel(
            string pkgFilter,
            string deviceFilter,
            string locationFilter,
            string startDate,
            string endDate)
        {
            SpreadsheetInfo.SetLicense("E5M9-UYGW-HF3O-VETZ");

            // Updated By 13999: Parse date filters
            DateTime startDt;
            DateTime endDt;

            startDt = DateTime.TryParse(startDate, out startDt)
                ? startDt
                : DateTime.MinValue;

            endDt = DateTime.TryParse(endDate, out endDt)
                ? endDt
                : DateTime.MaxValue;

            string dateRange =
                $"{startDt:yyyy-MM-dd} TO {endDt:yyyy-MM-dd}";

            string fileName =
                $"MRACS Data_{dateRange}.xlsx";

            string filePath =
                HttpContext.Current.Server.MapPath(
                    "~/Output/" + fileName);

            // Added By 13999: Load Excel template
            string templatePath =
                HttpContext.Current.Server.MapPath(
                    "~/Templates/Excel/MRACS Data Template.xlsx");

            ExcelFile workbook =
                ExcelFile.Load(templatePath);

            ExcelWorksheet worksheet =
                workbook.Worksheets["MRANK Data"];

            // Updated By 13999: Report details
            worksheet.Cells["C2"].Value =
                DateTime.Now;
            worksheet.Cells["C2"].Style.NumberFormat =
                "yyyy-MM-dd hh:mm:ss tt";

            worksheet.Cells["C3"].Value =
                startDt;
            worksheet.Cells["C3"].Style.NumberFormat =
                "yyyy-MM-dd";

            worksheet.Cells["C4"].Value =
                endDt;
            worksheet.Cells["C4"].Style.NumberFormat =
                "yyyy-MM-dd";

            worksheet.Cells["C5"].Value =
                string.IsNullOrWhiteSpace(pkgFilter)
                ? "ALL"
                : pkgFilter;

            worksheet.Cells["C6"].Value =
                string.IsNullOrWhiteSpace(deviceFilter)
                ? "ALL"
                : deviceFilter;

            // Added By 13999: Template data area settings
            const int HeaderRow = 7;
            const int DataStartRow = 8;
            int currentRow = DataStartRow;

            using (SqlConnection con =
                new SqlConnection(
                    Properties.Settings.Default.connectionstring))
            {
                con.Open();

                // Updated By 13999: Export filtered MRANK records
                string query = @"
        SELECT *
        FROM [QC_DB].[dbo].[MRACS_Data]
        WHERE status <> 'SHIPPING'
            AND lot_type = 'MRANK'
            AND (@pkgFilter = '' OR pkg = @pkgFilter)
            AND (@deviceFilter = '' OR device = @deviceFilter)
            AND (@locationFilter = '' OR deki_location = @locationFilter)
            AND dateadded >= @startDate
            AND dateadded < DATEADD(DAY, 1, @endDate)
        ORDER BY dateadded DESC";

                using (SqlCommand cmd =
                    new SqlCommand(query, con))
                {
                    cmd.Parameters.AddWithValue(
                        "@pkgFilter",
                        pkgFilter ?? "");

                    cmd.Parameters.AddWithValue(
                        "@deviceFilter",
                        deviceFilter ?? "");

                    cmd.Parameters.AddWithValue(
                        "@locationFilter",
                        locationFilter ?? "");

                    cmd.Parameters.AddWithValue(
                        "@startDate",
                        startDt);

                    cmd.Parameters.AddWithValue(
                        "@endDate",
                        endDt);

                    using (SqlDataReader reader =
                        cmd.ExecuteReader())
                    {
                        int columnCount = reader.FieldCount;
                        const int OriginalColumnCount = 216;
                        var timestampColumns = new[]
                        {
                            "png_dateupdated", "ong_dateupdated",
                            "ft_a1_dateupdated", "ft_a2_dateupdated", "ft_a3_dateupdated",
                            "ft_a4_dateupdated", "ft_a5_dateupdated",
                            "tp_dateupdated", "tp_dateupdated1", "tpm_dateupdated"
                        };

                        // Keep the original template usable before and after the additive migration.
                        if (columnCount != OriginalColumnCount &&
                            columnCount != OriginalColumnCount + timestampColumns.Length)
                            throw new InvalidOperationException("MRACS export columns do not match the template.");

                        if (columnCount > OriginalColumnCount)
                        {
                            int masterColumn = reader.GetOrdinal("last_update");
                            for (int i = 0; i < timestampColumns.Length; i++)
                            {
                                int col = OriginalColumnCount + i;
                                if (!string.Equals(reader.GetName(col), timestampColumns[i], StringComparison.OrdinalIgnoreCase)
                                    || reader.GetFieldType(col) != typeof(DateTime))
                                    throw new InvalidOperationException("Unexpected MRACS timestamp column: " + reader.GetName(col));

                                // Extend only the new columns; inherit the existing date header style.
                                worksheet.Columns[col].Width = worksheet.Columns[masterColumn].Width;
                                worksheet.Columns[col].Style.NumberFormat = "yyyy-mm-dd hh:mm:ss";
                                worksheet.Cells[HeaderRow, col].Style = worksheet.Cells[HeaderRow, masterColumn].Style;
                                worksheet.Cells[HeaderRow, col].Value = timestampColumns[i];
                            }
                        }

                        var values = new object[columnCount];

                        // Read one row at a time without buffering the entire report.
                        while (reader.Read())
                        {
                            reader.GetValues(values);

                            var row = worksheet.Rows[currentRow];
                            for (int col = 0; col < columnCount; col++)
                            {
                                // Data rows are empty in the template.
                                // Leave SQL NULL values blank instead of creating cells.
                                if (values[col] == DBNull.Value)
                                    continue;

                                row.Cells[col].Value = values[col];
                            }

                            currentRow++;
                        }

                        int lastRow =
                            Math.Max(
                                HeaderRow + 1,
                                currentRow - 1);

                        // Added By 13999: Refresh AutoFilter range
                        var range =
                            worksheet.Cells.GetSubrangeAbsolute(
                                HeaderRow,
                                0,
                                lastRow,
                                columnCount - 1);

                        range.Filter();

                        // One Excel formatting rule replaces thousands of row styles.
                        // Only shade the exported data area, starting with Excel row 10.
                        if (currentRow > DataStartRow)
                        {
                            var dataRange = worksheet.Cells.GetSubrangeAbsolute(
                                DataStartRow, 0, currentRow - 1, columnCount - 1);

                            worksheet.ConditionalFormatting
                                .AddFormula(dataRange.Name, "MOD(ROW(),2)=0")
                                .Style.FillPattern.PatternBackgroundColor =
                                    SpreadsheetColor.FromArgb(242, 242, 242);
                        }
                    }
                }
            }

            // Added By 13999: Save generated file
            workbook.Save(filePath);

            return "Output/" + fileName;
        }

        protected void Page_Load(object sender, EventArgs e)
        {
        }
    }
}

using GemBox.Spreadsheet;
using Newtonsoft.Json;
using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.IO;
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
        public class databseloadclass
        {
            public string id { get; set; }
            public string lotnumber { get; set; }
            public string keepsample { get; set; }
            public string lot_type { get; set; }
            public string status { get; set; }
            public string pkg { get; set; }
            public string device { get; set; }
            public string proceedby { get; set; }
            public string dateadded { get; set; }
            public string deki_location { get; set; }
            public string dateupdated { get; set; }

        }

        // adjust1 table (ok)

        [WebMethod]
        public static object GetData(int start, int length, string search, string pkgFilter, string deviceFilter, string locationFilter)
        {
            try
            {
                //const int MaxRows = 500000;

                //if (start < 0) start = 0;
                //if (start > MaxRows) start = MaxRows;

                //if (length != 10 && length != 50 && length != 100)
                //    length = 10;

                //if (start + length > MaxRows)
                //    length = Math.Max(0, MaxRows - start);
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


                        //using (SqlDataReader reader = cmd.ExecuteReader())
                        //{
                        //    while (reader.Read())
                        //    {
                        //        datas.Add(new databseloadclass
                        //        {
                        //            id = reader["id"]?.ToString() ?? "N/A",
                        //            lotnumber = reader["lotnumber"]?.ToString(),
                        //            keepsample = reader["deki_keepsampling"]?.ToString(),
                        //            lot_type = reader["lot_type"]?.ToString(),
                        //            status = reader["status"]?.ToString(),
                        //            pkg = reader["pkg"]?.ToString(),
                        //            device = reader["device"]?.ToString(),
                        //            deki_location = reader["deki_location"]?.ToString(),
                        //            proceedby = reader["proceedby"]?.ToString(),
                        //            dateadded = reader["dateadded"] != DBNull.Value
                        //                ? Convert.ToDateTime(reader["dateadded"]).ToString("yyyy-MM-dd HH:mm")
                        //                : "N/A",
                        //            dateupdated = reader["last_update"] != DBNull.Value
                        //                ? Convert.ToDateTime(reader["last_update"]).ToString("yyyy-MM-dd HH:mm")
                        //                : "No updates yet"
                        //        });
                        //    }
                        //}

                    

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




                        //using (SqlDataReader reader = cmd.ExecuteReader())
                        //{
                        //    // ✅ FIRST RESULT SET (TOTAL COUNT)
                        //    if (reader.Read())
                        //    {
                        //        totalRecords = Convert.ToInt32(reader["TotalCount"]);
                        //    }

                        //    // ✅ MOVE TO SECOND RESULT SET
                        //    reader.NextResult();

                        //    // ✅ SECOND RESULT SET (DATA)
                        //    while (reader.Read())
                        //    {
                        //        datas.Add(new databseloadclass
                        //        {
                        //            id = reader["id"]?.ToString() ?? "N/A",
                        //            lotnumber = reader["lotnumber"]?.ToString(),
                        //            keepsample = reader["deki_keepsampling"]?.ToString(),
                        //            lot_type = reader["lot_type"]?.ToString(),
                        //            status = reader["status"]?.ToString(),
                        //            pkg = reader["pkg"]?.ToString(),
                        //            device = reader["device"]?.ToString(),
                        //            deki_location = reader["deki_location"]?.ToString(),
                        //            proceedby = reader["proceedby"]?.ToString(),
                        //            dateadded = reader["dateadded"] != DBNull.Value
                        //                ? Convert.ToDateTime(reader["dateadded"]).ToString("yyyy-MM-dd HH:mm")
                        //                : "N/A",
                        //            dateupdated = reader["last_update"] != DBNull.Value
                        //                ? Convert.ToDateTime(reader["last_update"]).ToString("yyyy-MM-dd HH:mm")
                        //                : "No updates yet"
                        //        });
                        //    }
                        //}
                    }
                }

                return new
                {
                    //data = datas,
                    //recordsTotal = MaxRows,
                    //recordsFiltered = MaxRows


                    data = datas,
                    recordsTotal = totalRecords,      
                    recordsFiltered = filteredRecords




                };
            }
            catch (Exception ex)
            {
                return new { error = true, message = ex.Message };
            }
        }        //        public static object GetData(int start, int length, string search, string pkgFilter, string deviceFilter, string locationFilter)
        //        {
        //            try
        //            {
        //                const int MaxRows = 10000;

        //                // keep paging safe + only allow 10/100/1000
        //                if (start < 0) start = 0;
        //                if (start > MaxRows) start = MaxRows;

        //                if (length != 10 && length != 50 && length != 100)
        //                    length = 10;

        //                // don't go past the 10k window
        //                if (start + length > MaxRows)
        //                    length = Math.Max(0, MaxRows - start);

        //                var datas = new List<databseloadclass>();

        //                using (SqlConnection con = new SqlConnection(Properties.Settings.Default.connectionstring))
        //                {
        //                    con.Open();

            //                    string whereClause = @"
            //WHERE t.status <> 'SHIPPING'
            //  AND t.LOT_STATUS = 'ONGOING'
            //  AND t.lot_type = 'MRANK'";

        //                    if (!string.IsNullOrEmpty(pkgFilter))
        //                        whereClause += " AND t.pkg = @pkgFilter";

        //                    if (!string.IsNullOrEmpty(deviceFilter))
        //                        whereClause += " AND t.device = @deviceFilter";

        //                    if (!string.IsNullOrEmpty(locationFilter))
        //                        whereClause += " AND t.deki_location = @locationFilter";

        //                    if (!string.IsNullOrEmpty(search))
        //                        whereClause += " AND (t.lotnumber LIKE @search OR t.deki_keepsampling LIKE @search)";

        //                    // Top 10,000 only, then paginate within it
        //                    string query = $@"
        //;WITH Base AS
        //(
        //    SELECT TOP ({MaxRows})
        //           t.id,
        //           t.lotnumber,
        //           t.deki_keepsampling,
        //           t.lot_type,
        //           t.status,
        //           t.pkg,
        //           t.device,
        //           t.deki_location,
        //           t.proceedby,
        //           t.dateadded,
        //           t.last_update
        //    FROM [QC_DB].[dbo].[MRACS_Done_LOTS] t
        //    {whereClause}
        //    ORDER BY t.dateadded DESC
        //)
        //SELECT *
        //FROM Base
        //ORDER BY dateadded DESC
        //OFFSET @start ROWS FETCH NEXT @length ROWS ONLY;
        //";

        //                    using (SqlCommand cmd = new SqlCommand(query, con))
        //                    {
        //                        // Prefer explicit types over AddWithValue (better plans)
        //                        if (!string.IsNullOrEmpty(pkgFilter))
        //                            cmd.Parameters.Add("@pkgFilter", SqlDbType.NVarChar, 50).Value = pkgFilter;

        //                        if (!string.IsNullOrEmpty(deviceFilter))
        //                            cmd.Parameters.Add("@deviceFilter", SqlDbType.NVarChar, 50).Value = deviceFilter;

        //                        if (!string.IsNullOrEmpty(locationFilter))
        //                            cmd.Parameters.Add("@locationFilter", SqlDbType.NVarChar, 50).Value = locationFilter;

        //                        if (!string.IsNullOrEmpty(search))
        //                            cmd.Parameters.Add("@search", SqlDbType.NVarChar, 200).Value = "%" + search + "%";

        //                        cmd.Parameters.Add("@start", SqlDbType.Int).Value = start;
        //                        cmd.Parameters.Add("@length", SqlDbType.Int).Value = length;

        //                        using (SqlDataReader reader = cmd.ExecuteReader())
        //                        {
        //                            while (reader.Read())
        //                            {
        //                                datas.Add(new databseloadclass
        //                                {
        //                                    id = reader["id"]?.ToString() ?? "N/A",
        //                                    lotnumber = reader["lotnumber"]?.ToString(),
        //                                    keepsample = reader["deki_keepsampling"]?.ToString(),
        //                                    lot_type = reader["lot_type"]?.ToString(),
        //                                    status = reader["status"]?.ToString(),
        //                                    pkg = reader["pkg"]?.ToString(),
        //                                    device = reader["device"]?.ToString(),
        //                                    deki_location = reader["deki_location"]?.ToString(),
        //                                    proceedby = reader["proceedby"]?.ToString(),
        //                                    dateadded = reader["dateadded"] != DBNull.Value
        //                                        ? Convert.ToDateTime(reader["dateadded"]).ToString("yyyy-MM-dd HH:mm")
        //                                        : "N/A",
        //                                    dateupdated = reader["last_update"] != DBNull.Value
        //                                        ? Convert.ToDateTime(reader["last_update"]).ToString("yyyy-MM-dd HH:mm")
        //                                        : "No updates yet"
        //                                });
        //                            }
        //                        }
        //                    }
        //                }

        //                // No counting: we expose a fixed 10,000-row window for paging
        //                return new
        //                {
        //                    data = datas,
        //                    recordsTotal = MaxRows,
        //                    recordsFiltered = MaxRows
        //                };
        //            }
        //            catch (Exception ex)
        //            {
        //                return new { error = true, message = ex.Message };
        //            }
        //        }

        //        public static object GetData(int start, int length, string search, string pkgFilter, string deviceFilter, string locationFilter)
        //        {

        //            try
        //            {
        //                List<databseloadclass> datas = new List<databseloadclass>();
        //                int totalRecords = 0;

        //                using (SqlConnection con = new SqlConnection(Properties.Settings.Default.connectionstring))
        //                {
        //                    con.Open();

        //                    string whereClause = @"
        //WHERE t.status <> 'SHIPPING'
        //  AND t.LOT_STATUS = 'ONGOING'
        //  AND t.lot_type = 'MRANK'";

        //                    string countWhereClause = @"
        //WHERE status <> 'SHIPPING'
        //  AND LOT_STATUS = 'ONGOING'
        //  AND lot_type = 'MRANK'";

        //                    if (!string.IsNullOrEmpty(pkgFilter))
        //                    {
        //                        whereClause += " AND t.pkg = @pkgFilter";
        //                        countWhereClause += " AND pkg = @pkgFilter";
        //                    }

        //                    if (!string.IsNullOrEmpty(deviceFilter))
        //                    {
        //                        whereClause += " AND t.device = @deviceFilter";
        //                        countWhereClause += " AND device = @deviceFilter";
        //                    }

        //                    if (!string.IsNullOrEmpty(locationFilter))
        //                    {
        //                        whereClause += " AND t.deki_location = @locationFilter";
        //                        countWhereClause += " AND deki_location = @locationFilter";
        //                    }

        //                    if (!string.IsNullOrEmpty(search))
        //                    {
        //                        whereClause += " AND (t.lotnumber LIKE @search OR t.deki_keepsampling LIKE @search)";
        //                        countWhereClause += " AND (lotnumber LIKE @search OR deki_keepsampling LIKE @search)";
        //                    }

        //                   // adjust1 query
        //                    string query = $@"
        //SELECT
        //       t.id,
        //       t.lotnumber,
        //       t.deki_keepsampling,
        //       t.lot_type,
        //       t.status,
        //       t.pkg,
        //       t.device,
        //       t.deki_location,
        //       t.proceedby,
        //       t.dateadded,
        //       t.last_update,
        //       c.TotalCount
        //FROM [QC_DB].[dbo].[MRACS_Done_LOTS] t
        //CROSS JOIN (
        //    SELECT COUNT(*) AS TotalCount
        //    FROM [QC_DB].[dbo].[MRACS_Done_LOTS]
        //    {countWhereClause}
        //) c
        //{whereClause}
        //ORDER BY t.dateadded DESC
        //OFFSET @start ROWS FETCH NEXT @length ROWS ONLY;
        //";

        //                    SqlCommand cmd = new SqlCommand(query, con);

        //                    if (!string.IsNullOrEmpty(pkgFilter))
        //                        cmd.Parameters.AddWithValue("@pkgFilter", pkgFilter);

        //                    if (!string.IsNullOrEmpty(deviceFilter))
        //                        cmd.Parameters.AddWithValue("@deviceFilter", deviceFilter);

        //                    if (!string.IsNullOrEmpty(locationFilter))
        //                        cmd.Parameters.AddWithValue("@locationFilter", locationFilter);

        //                    if (!string.IsNullOrEmpty(search))
        //                        cmd.Parameters.AddWithValue("@search", "%" + search + "%");

        //                    cmd.Parameters.AddWithValue("@start", start);
        //                    cmd.Parameters.AddWithValue("@length", length);

        //                    using (SqlDataReader reader = cmd.ExecuteReader())
        //                    {
        //                        while (reader.Read())
        //                        {
        //                            if (totalRecords == 0)
        //                                totalRecords = Convert.ToInt32(reader["TotalCount"]);

        //                            datas.Add(new databseloadclass
        //                            {
        //                                id = reader["id"]?.ToString() ?? "N/A",
        //                                lotnumber = reader["lotnumber"]?.ToString(),
        //                                keepsample = reader["deki_keepsampling"]?.ToString(),
        //                                lot_type = reader["lot_type"]?.ToString(),
        //                                status = reader["status"]?.ToString(),
        //                                pkg = reader["pkg"]?.ToString(),
        //                                device = reader["device"]?.ToString(),
        //                                deki_location = reader["deki_location"]?.ToString(),
        //                                proceedby = reader["proceedby"]?.ToString(),
        //                                dateadded = reader["dateadded"] != DBNull.Value
        //                                    ? Convert.ToDateTime(reader["dateadded"]).ToString("yyyy-MM-dd HH:mm")
        //                                    : "N/A",
        //                                dateupdated = reader["last_update"] != DBNull.Value
        //                                    ? Convert.ToDateTime(reader["last_update"]).ToString("yyyy-MM-dd HH:mm")
        //                                    : "No updates yet"
        //                            });
        //                        }
        //                    }
        //                }

        //                return new
        //                {
        //                    data = datas,
        //                    recordsTotal = totalRecords,
        //                    recordsFiltered = totalRecords
        //                };
        //            }
        //            catch (Exception ex)
        //            {
        //                return new { error = true, message = ex.Message };
        //            }
        //        }



        [WebMethod]
        public static string GetPackages()
        {
            var packages = new List<string>();

            using (SqlConnection con = new SqlConnection(Properties.Settings.Default.connectionstring))
            using (SqlCommand cmd = new SqlCommand(
                "SELECT pkg FROM [QC_DB].[dbo].[MRACS_pkg_tbl] WITH (NOLOCK) WHERE pkg IS NOT NULL GROUP BY pkg ORDER BY pkg", con))
            {
                con.Open();

                using (SqlDataReader reader = cmd.ExecuteReader())
                {
                    while (reader.Read())
                    {
                        if (reader["pkg"] != DBNull.Value)
                            packages.Add((string)reader["pkg"]); // ✅ faster than ToString()
                    }
                }
            }

            return JsonConvert.SerializeObject(packages);
        }
        //public static string GetPackages()
        //{
        //    List<string> packages = new List<string>();

        //    using (SqlConnection con = new SqlConnection(Properties.Settings.Default.connectionstring))
        //    {
        //        con.Open();
        //        string query = "SELECT DISTINCT pkg FROM [QC_DB].[dbo].[MRACS_pkg_tbl] WHERE pkg IS NOT NULL ORDER BY pkg";
        //        SqlCommand cmd = new SqlCommand(query, con);
        //        SqlDataReader reader = cmd.ExecuteReader();

        //        while (reader.Read())
        //        {
        //            packages.Add(reader["pkg"].ToString());
        //        }
        //    }

        //    return JsonConvert.SerializeObject(packages);
        //}

        [WebMethod]
        public static string GetDevices()
        {
            var devices = new List<string>();

            using (SqlConnection con = new SqlConnection(Properties.Settings.Default.connectionstring))
            using (SqlCommand cmd = new SqlCommand(
                @"SELECT device 
          FROM dbo.MRACS_data WITH (NOLOCK) 
          WHERE device IS NOT NULL 
          GROUP BY device 
          ORDER BY device", con))
            {
                con.Open();

                using (SqlDataReader reader = cmd.ExecuteReader())
                {
                    while (reader.Read())
                    {
                        devices.Add(reader.GetString(0)); // ✅ fastest access
                    }
                }
            }

            return JsonConvert.SerializeObject(devices);
        }
        //public static string GetDevices()
        //{
        //    List<string> devices = new List<string>();

        //    using (SqlConnection con = new SqlConnection(Properties.Settings.Default.connectionstring))
        //    {
        //        con.Open();
        //        string query = "SELECT DISTINCT device FROM [QC_DB].[dbo].[MRACS_data] WHERE device IS NOT NULL ORDER BY device";
        //        SqlCommand cmd = new SqlCommand(query, con);
        //        SqlDataReader reader = cmd.ExecuteReader();

        //        while (reader.Read())
        //        {
        //            devices.Add(reader["device"].ToString());
        //        }
        //    }

        //    return JsonConvert.SerializeObject(devices);
        //}

        [WebMethod]
        public static string GetLocations()
        {
            List<string> locations = new List<string>();

            using (SqlConnection con = new SqlConnection(Properties.Settings.Default.connectionstring))
            {
                con.Open();
                string query = "SELECT DISTINCT floor FROM [QC_DB].[dbo].[MRACS_pkg_tbl] WHERE floor IS NOT NULL ORDER BY floor";
                SqlCommand cmd = new SqlCommand(query, con);
                SqlDataReader reader = cmd.ExecuteReader();

                while (reader.Read())
                {
                    locations.Add(reader["floor"].ToString());
                }
            }

            return JsonConvert.SerializeObject(locations);
        }

        // Removed By 13999 - Not Needed Anymore Because We Transfered From csv to xlsx
        //private const string ExportDateFormat = "yyyy-MM-dd HH:mm:ss";

        //private static string FormatCsvValue(object value)
        //{
        //    if (value == null || value == DBNull.Value)
        //    {
        //        return "";
        //    }

        //    string text = value is DateTime dateValue
        //        ? dateValue.ToString(ExportDateFormat)
        //        : value.ToString();

        //    return "\"" + text.Replace("\"", "\"\"") + "\"";
        //}

        // Updated By 13999: Export using Excel template
        [WebMethod]
        public static string ExportFilteredToExcel(
            string pkgFilter,
            string deviceFilter,
            string locationFilter,
            string startDate,
            string endDate)
        {
            var exportTimer = System.Diagnostics.Stopwatch.StartNew();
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
                    "~/Templates/MRACS Data Template.xlsx");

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
            long templateMs = exportTimer.ElapsedMilliseconds;
            long readerReadyMs;
            long dataReadyMs;
            long sqlReadMs;
            int columnCount;
            long writtenCells = 0;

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
                        readerReadyMs = exportTimer.ElapsedMilliseconds;
                        columnCount = reader.FieldCount;
                        var values = new object[columnCount];
                        var readTimer = System.Diagnostics.Stopwatch.StartNew();

                        // Read one row at a time without buffering the entire report.
                        while (reader.Read())
                        {
                            reader.GetValues(values);
                            readTimer.Stop();

                            var row = worksheet.Rows[currentRow];
                            for (int col = 0; col < columnCount; col++)
                            {
                                // Data rows are empty in the template.
                                // Leave SQL NULL values blank instead of creating cells.
                                if (values[col] == DBNull.Value)
                                    continue;

                                row.Cells[col].Value = values[col];
                                writtenCells++;
                            }

                            currentRow++;
                            readTimer.Start();
                        }

                        readTimer.Stop();
                        sqlReadMs = readTimer.ElapsedMilliseconds;
                        dataReadyMs = exportTimer.ElapsedMilliseconds;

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

            // Serialize in memory to separate GemBox processing from disk writes.
            long saveStartMs = exportTimer.ElapsedMilliseconds;
            long serializeEndMs;

            using (var stream = new MemoryStream())
            {
                workbook.Save(stream, SaveOptions.XlsxDefault);
                serializeEndMs = exportTimer.ElapsedMilliseconds;

                // Write the completed XLSX without allocating a second byte array.
                using (var output = new FileStream(filePath, FileMode.Create, FileAccess.Write))
                {
                    stream.WriteTo(output);
                }
            }

            // Compare these timings with the previous export using the same filters.
            long totalMs = exportTimer.ElapsedMilliseconds;
            System.Diagnostics.Trace.TraceInformation(
                "MRACS Excel export: {0} rows, {1} columns, {2} cells written; " +
                "template: {3} ms; SQL startup: {4} ms; SQL read: {5} ms; " +
                "Excel write: {6} ms; filter/format/cleanup: {7} ms; " +
                "serialize: {8} ms; disk write: {9} ms; save: {10} ms; " +
                "total: {11} ms; file: {12} bytes",
                currentRow - DataStartRow,
                columnCount,
                writtenCells,
                templateMs,
                readerReadyMs - templateMs,
                sqlReadMs,
                dataReadyMs - readerReadyMs - sqlReadMs,
                saveStartMs - dataReadyMs,
                serializeEndMs - saveStartMs,
                totalMs - serializeEndMs,
                totalMs - saveStartMs,
                totalMs,
                new FileInfo(filePath).Length);

            return "Output/" + fileName;
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            // GetData();
        }
    }
}

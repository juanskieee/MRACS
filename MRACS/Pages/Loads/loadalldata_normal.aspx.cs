using System;
using System.Collections.Generic;
using System.Data.SqlClient;
using System.Data;
using System.Web;
using System.Web.UI;
using Newtonsoft.Json;
using System.Web.Services;
using System.Linq;
using System.Globalization;
using GemBox.Spreadsheet;

namespace MRACS
{
    public partial class loadalldata_normal : System.Web.UI.Page
    {
        SqlConnection con = new SqlConnection(Properties.Settings.Default.connectionstring);


        private const string ExportDateFormat = "yyyy-MM-dd HH:mm:ss";

        [System.Web.Services.WebMethod]
        // Keep the legacy date arguments for compatibility with previously deployed dashboard scripts.
        public static string GetData(int start, int length, string search, string lotType, string package, string device, string qrSearch, string startDate, string endDate)
        {
            List<databseloadclass> datas = new List<databseloadclass>();
            int totalRecords = 0;
            int filteredRecords = 0;

            using (SqlConnection con = new SqlConnection(Properties.Settings.Default.connectionstring))
            {
                con.Open();

                string countQuery = "SELECT COUNT(*) FROM [QC_DB].[dbo].[MRACS_data]";
                SqlCommand countCmd = new SqlCommand(countQuery, con);
                totalRecords = (int)countCmd.ExecuteScalar();

                string filterCountQuery = @"
                    SELECT COUNT(*) FROM [QC_DB].[dbo].[MRACS_data]
                    WHERE 
                    (lotnumber LIKE @search OR pkg LIKE @search OR device LIKE @search)
                    AND (@lotType = '' OR lot_type = @lotType)
                    AND (@package = '' OR pkg = @package)
                    AND (@device = '' OR device = @device)
                    AND (@qrSearch = '' OR lotnumber LIKE '%' + @qrSearch + '%')";
                SqlCommand filterCountCmd = new SqlCommand(filterCountQuery, con);
                filterCountCmd.Parameters.Add("@search", SqlDbType.NVarChar, 255).Value = "%" + (search ?? string.Empty) + "%";
                filterCountCmd.Parameters.Add("@lotType", SqlDbType.NVarChar, 50).Value = lotType ?? "";
                filterCountCmd.Parameters.Add("@package", SqlDbType.NVarChar, 100).Value = package ?? "";
                filterCountCmd.Parameters.Add("@device", SqlDbType.NVarChar, 100).Value = device ?? "";
                filterCountCmd.Parameters.Add("@qrSearch", SqlDbType.NVarChar, 100).Value = qrSearch ?? "";

                filteredRecords = (int)filterCountCmd.ExecuteScalar();

                string qry = @"
                    SELECT * FROM [QC_DB].[dbo].[MRACS_data]
                    WHERE 
                        (lotnumber LIKE @search OR pkg LIKE @search OR device LIKE @search)
                        AND (@lotType = '' OR lot_type = @lotType)
                        AND (@package = '' OR pkg = @package)
                        AND (@device = '' OR device = @device)
                        AND (@qrSearch = '' OR lotnumber LIKE '%' + @qrSearch + '%')
                    ORDER BY dateadded DESC
                    OFFSET @start ROWS FETCH NEXT @length ROWS ONLY";

                SqlCommand cmd = new SqlCommand(qry, con);
                cmd.Parameters.Add("@start", SqlDbType.Int).Value = start;
                cmd.Parameters.Add("@length", SqlDbType.Int).Value = length;
                cmd.Parameters.Add("@search", SqlDbType.NVarChar, 255).Value = "%" + (search ?? string.Empty) + "%";
                cmd.Parameters.Add("@lotType", SqlDbType.NVarChar, 50).Value = lotType ?? "";
                cmd.Parameters.Add("@package", SqlDbType.NVarChar, 100).Value = package ?? "";
                cmd.Parameters.Add("@device", SqlDbType.NVarChar, 100).Value = device ?? "";
                cmd.Parameters.Add("@qrSearch", SqlDbType.NVarChar, 100).Value = qrSearch ?? "";


                SqlDataAdapter sa = new SqlDataAdapter(cmd);
                DataTable dt = new DataTable();
                sa.Fill(dt);

                datas = dt.AsEnumerable().Select(x => new databseloadclass
                {
                    id = x.Field<int>("id").ToString(),
                    lotnumber = x.Field<string>("lotnumber"),
                    lot_type = x.Field<string>("lot_type"),
                    deki_keepsampling = x.Field<string>("deki_keepsampling"),
                    pkg = x.Field<string>("pkg"),
                    device = x.Field<string>("device"),
                    proceedby = x.Field<int?>("proceedby")?.ToString() ?? "",
                    dateupdated = x.Field<string>("deki_location"),
                    withfeedback = x.Field<string>("deki_feedback_yn"),
                    qty = x.Field<int?>("deki_ks_qty")?.ToString() ?? "",
                    pn = x.Field<int?>("deki_pn")?.ToString() ?? "",
                    n = x.Field<int?>("deki_n")?.ToString() ?? "",
                    remarks = x.Field<string>("deki_remarks"),
                    dateadded = x.Field<DateTime?>("dateadded")?.ToString("yyyy-MM-dd HH:mm:ss") ?? "N/A"
                }).ToList();
            }

            var result = new
            {
                data = datas,
                recordsTotal = totalRecords,
                recordsFiltered = filteredRecords
            };

            return JsonConvert.SerializeObject(result);
        }

       
        [WebMethod(EnableSession = true)]
        public static object GetOverdueSpecialLots()
        {
            var session = HttpContext.Current.Session;
            if (session == null || session["empno"] == null ||
                !string.Equals(Convert.ToString(session["department"]), "DEKI", StringComparison.Ordinal))
                return new { authorized = false };

            string accountLocation = Convert.ToString(session["accountLocation"]).Trim();
            if (string.IsNullOrWhiteSpace(accountLocation))
                return new { authorized = true, locationError = "No account location is available. Log in again or contact your administrator." };

            bool allLocations = string.Equals(accountLocation, "All", StringComparison.OrdinalIgnoreCase);
            var lots = new List<object>();

            // Check every record of the device's lot, not only the current table page.
            // Editing a record must not reset the clock; use the first registration.
            const string query = @"
DECLARE @Now datetime = GETDATE();

WITH SpecialLots AS
(
    SELECT lotnumber,
           MIN(dateadded) AS FirstRegistered,
           MAX(CASE WHEN deki_keepsampling = 'OS NG' THEN 1 ELSE 0 END) AS HasOsNg,
           MAX(CASE WHEN deki_keepsampling = 'FT NG' THEN 1 ELSE 0 END) AS HasFtNg,
           MAX(CASE WHEN status = 'SHIPPING' THEN 1 ELSE 0 END) AS IsShipped
    FROM [QC_DB].[dbo].[MRACS_data]
    WHERE device = @Device
      AND lotnumber IS NOT NULL AND lotnumber <> ''
    GROUP BY lotnumber
)
SELECT S.lotnumber, S.FirstRegistered,
       DATEDIFF_BIG(SECOND, S.FirstRegistered, @Now) / 86400 AS AgeDays,
       S.HasOsNg, S.HasFtNg, L.Location
FROM SpecialLots AS S
OUTER APPLY
(
    -- Latest registered nonblank location for the same device and lot.
    SELECT TOP (1) LTRIM(RTRIM(D.deki_location)) AS Location
    FROM [QC_DB].[dbo].[MRACS_data] AS D
    WHERE D.device = @Device AND D.lotnumber = S.lotnumber
      AND NULLIF(LTRIM(RTRIM(D.deki_location)), '') IS NOT NULL
    ORDER BY D.dateadded DESC, D.id DESC
) AS L
WHERE S.FirstRegistered < DATEADD(DAY, -7, @Now)
  AND S.IsShipped = 0
  AND (S.HasOsNg = 0 OR S.HasFtNg = 0)
  -- Filter the resolved location after evaluating the entire lot inspection history.
  AND (@AllLocations = 1 OR L.Location = @AccountLocation)
ORDER BY S.FirstRegistered, S.lotnumber;";

            using (SqlConnection con = new SqlConnection(Properties.Settings.Default.connectionstring))
            using (SqlCommand cmd = new SqlCommand(query, con))
            {
                cmd.Parameters.Add("@Device", SqlDbType.VarChar, 20).Value = "BD450M2EFJ-H";
                cmd.Parameters.Add("@AccountLocation", SqlDbType.NVarChar, 50).Value = accountLocation;
                cmd.Parameters.Add("@AllLocations", SqlDbType.Bit).Value = allLocations;
                con.Open();

                using (SqlDataReader reader = cmd.ExecuteReader())
                {
                    while (reader.Read())
                    {
                        lots.Add(new
                        {
                            lotNumber = reader.GetString(0).Trim(),
                            firstRegistered = reader.GetDateTime(1).ToString(ExportDateFormat),
                            ageDays = reader.GetInt64(2),
                            missingOsNg = reader.GetInt32(3) == 0,
                            missingFtNg = reader.GetInt32(4) == 0,
                            location = reader.IsDBNull(5) ? "" : reader.GetString(5)
                        });
                    }
                }
            }

            return new { authorized = true, lots };
        }

        [System.Web.Services.WebMethod]
        public static string GetPackages()
        {
            List<string> packages = new List<string>();

            using (SqlConnection con = new SqlConnection(Properties.Settings.Default.connectionstring))
            {
                con.Open();
                string query = "SELECT DISTINCT pkg FROM [QC_DB].[dbo].[MRACS_pkg_tbl] WHERE pkg IS NOT NULL ORDER BY pkg";
                SqlCommand cmd = new SqlCommand(query, con);
                SqlDataReader reader = cmd.ExecuteReader();

                while (reader.Read())
                {
                    packages.Add(reader["pkg"].ToString());
                }
            }

            return JsonConvert.SerializeObject(packages);
        }
        [System.Web.Services.WebMethod]
        public static string GetDevices()
        {
            List<string> packages = new List<string>();

            using (SqlConnection con = new SqlConnection(Properties.Settings.Default.connectionstring))
            {
     
                con.Open();
                string query = "SELECT DISTINCT device FROM [QC_DB].[dbo].[MRACS_data] WHERE device IS NOT NULL ORDER BY device";
                SqlCommand cmd = new SqlCommand(query, con);
                SqlDataReader reader = cmd.ExecuteReader();

                while (reader.Read())
                {
                    packages.Add(reader["device"].ToString());
                }
            }

            return JsonConvert.SerializeObject(packages);
        }
        protected void Page_Load(object sender, EventArgs e)
        {
            // Optional: You can trigger GetData here if needed
        }
        [WebMethod(EnableSession = true)]
        public static string ExportToExcel(string lotType, string package, string device, string qrSearch, string startDate, string endDate)
        {
            var context = HttpContext.Current;
            if (context.Session == null || context.Session["empno"] == null)
                throw new InvalidOperationException("Please log in before exporting.");

            DateTime startDt;
            DateTime endDt;
            if (!DateTime.TryParseExact(startDate, "yyyy-MM-dd", CultureInfo.InvariantCulture, DateTimeStyles.None, out startDt)
                || !DateTime.TryParseExact(endDate, "yyyy-MM-dd", CultureInfo.InvariantCulture, DateTimeStyles.None, out endDt)
                || startDt < new DateTime(1753, 1, 1)
                || endDt < startDt || endDt >= DateTime.MaxValue.Date)
                throw new ArgumentException("Please select a valid date range.");

            SpreadsheetInfo.SetLicense("E5M9-UYGW-HF3O-VETZ");
            var workbook = ExcelFile.Load(context.Server.MapPath("~/Templates/Excel/DEKI Data Template.xlsx"));
            var sheet = workbook.Worksheets["DEKI Data"];

            DateTime generatedOn = DateTime.Now;
            sheet.Cells["C2"].Value = generatedOn;
            sheet.Cells["C2"].Style.NumberFormat = "yyyy-mm-dd hh:mm:ss AM/PM";
            sheet.Cells["C3"].Value = startDt;
            sheet.Cells["C3"].Style.NumberFormat = "yyyy-mm-dd";
            sheet.Cells["C4"].Value = endDt;
            sheet.Cells["C4"].Style.NumberFormat = "yyyy-mm-dd";
            sheet.Cells["C5"].Value = string.IsNullOrEmpty(package) ? "ALL" : package;
            sheet.Cells["C6"].Value = string.IsNullOrEmpty(device) ? "ALL" : device;
            sheet.Cells["C7"].Value = string.IsNullOrEmpty(lotType) ? "ALL" : lotType;
            sheet.Cells["C8"].Value = string.IsNullOrEmpty(qrSearch) ? "ALL" : qrSearch;

            const int HeaderRow = 9;
            const int DataStartRow = HeaderRow + 1;
            string[] headers = {
                "Lot Number", "Lot Type", "Keep Sampling", "Package", "Device", "Created By",
                "Location", "With Feedback?", "Ks Qty", "Pn", "N", "Remarks", "Date Added"
            };
            int columnCount = headers.Length;
            int currentRow = DataStartRow;

            // Restore the original DEKI projection and filters, independent of overdue-lot detection.
            const string query = @"
                SELECT lotnumber, lot_type, deki_keepsampling, pkg, device, proceedby,
                       deki_location, deki_feedback_yn, deki_ks_qty, deki_pn, deki_n, deki_remarks, dateadded
                FROM [QC_DB].[dbo].[MRACS_data]
                WHERE (@lotType = '' OR lot_type = @lotType)
                  AND (@package = '' OR pkg = @package)
                  AND (@device = '' OR device = @device)
                  AND (@qrSearch = '' OR lotnumber LIKE '%' + @qrSearch + '%')
                  AND dateadded >= @startDate AND dateadded < @endExclusive
                ORDER BY dateadded DESC;";

            // Confirm the fixed projection matches the template before exporting any rows.
            for (int col = 0; col < columnCount; col++)
            {
                if (!string.Equals(Convert.ToString(sheet.Cells[HeaderRow, col].Value), headers[col], StringComparison.Ordinal))
                    throw new InvalidOperationException("DEKI export headers do not match the template.");
            }

            using (var con = new SqlConnection(Properties.Settings.Default.connectionstring))
            using (var cmd = new SqlCommand(query, con))
            {
                cmd.CommandTimeout = 120;
                cmd.Parameters.Add("@lotType", SqlDbType.NVarChar, 50).Value = lotType ?? "";
                cmd.Parameters.Add("@package", SqlDbType.NVarChar, 100).Value = package ?? "";
                cmd.Parameters.Add("@device", SqlDbType.NVarChar, 100).Value = device ?? "";
                cmd.Parameters.Add("@qrSearch", SqlDbType.NVarChar, 100).Value = qrSearch ?? "";
                cmd.Parameters.Add("@startDate", SqlDbType.DateTime).Value = startDt;
                cmd.Parameters.Add("@endExclusive", SqlDbType.DateTime).Value = endDt.AddDays(1);

                con.Open();
                using (var reader = cmd.ExecuteReader())
                {
                    if (reader.FieldCount != columnCount)
                        throw new InvalidOperationException("DEKI export column count does not match the template.");

                    // Format columns once; keep SQL dates and numbers as native Excel values.
                    for (int col = 0; col < columnCount; col++)
                    {
                        if (reader.GetFieldType(col) == typeof(DateTime))
                            sheet.Columns[col].Style.NumberFormat = "yyyy-mm-dd hh:mm:ss";
                    }

                    var values = new object[columnCount];
                    while (reader.Read())
                    {
                        if (currentRow >= 1048576)
                            throw new InvalidOperationException("The report exceeds the Excel row limit. Select a shorter date range.");

                        reader.GetValues(values);
                        var row = sheet.Rows[currentRow];
                        for (int col = 0; col < columnCount; col++)
                        {
                            if (values[col] != DBNull.Value)
                                row.Cells[col].Value = values[col];
                        }
                        currentRow++;
                    }
                }
            }

            int lastRow = Math.Max(DataStartRow, currentRow - 1);
            sheet.Cells.GetSubrangeAbsolute(HeaderRow, 0, lastRow, columnCount - 1).Filter();

            if (currentRow > DataStartRow)
            {
                var dataRange = sheet.Cells.GetSubrangeAbsolute(DataStartRow, 0, currentRow - 1, columnCount - 1);
                sheet.ConditionalFormatting.AddFormula(dataRange.Name, "MOD(ROW(),2)=0")
                    .Style.FillPattern.PatternBackgroundColor = SpreadsheetColor.FromArgb(242, 242, 242);
            }

            if (currentRow == DataStartRow)
                return "";

            return ExcelExportFiles.Save(workbook, "DEKI Data", startDt, endDt, generatedOn);
        }
    }
}

using System;
using System.Collections.Generic;
using System.Data.SqlClient;
using System.Data;
using System.Web;
using System.Web.UI;
using Newtonsoft.Json;
using System.Web.Services;
using System.Linq;
using System.IO;

namespace MRACS
{
    public partial class loadalldata_normal : System.Web.UI.Page
    {
        SqlConnection con = new SqlConnection(Properties.Settings.Default.connectionstring);


        private const string ExportDateFormat = "yyyy-MM-dd HH:mm:ss";

        private static string FormatCsvValue(object value)
        {
            if (value == null || value == DBNull.Value)
            {
                return "";
            }

            string text = value is DateTime dateValue
                ? dateValue.ToString(ExportDateFormat)
                : value.ToString();

            return "\"" + text.Replace("\"", "\"\"") + "\"";
        }

        [System.Web.Services.WebMethod]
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
                    AND (@qrSearch = '' OR lotnumber LIKE '%' + @qrSearch + '%')
                    AND (
                        (@startDate IS NULL OR dateadded >= @startDate) AND 
                        (@endDate IS NULL OR dateadded <= @endDate)
                    )";
                SqlCommand filterCountCmd = new SqlCommand(filterCountQuery, con);
                filterCountCmd.Parameters.Add("@search", SqlDbType.NVarChar, 255).Value = "%" + (search ?? string.Empty) + "%";
                filterCountCmd.Parameters.Add("@lotType", SqlDbType.NVarChar, 50).Value = lotType ?? "";
                filterCountCmd.Parameters.Add("@package", SqlDbType.NVarChar, 100).Value = package ?? "";
                filterCountCmd.Parameters.Add("@device", SqlDbType.NVarChar, 100).Value = device ?? "";
                filterCountCmd.Parameters.Add("@qrSearch", SqlDbType.NVarChar, 100).Value = qrSearch ?? "";
                filterCountCmd.Parameters.Add("@startDate", SqlDbType.DateTime).Value = string.IsNullOrEmpty(startDate) ? (object)DBNull.Value : DateTime.Parse(startDate);
                filterCountCmd.Parameters.Add("@endDate", SqlDbType.DateTime).Value = string.IsNullOrEmpty(endDate) ? (object)DBNull.Value : DateTime.Parse(endDate);

                filteredRecords = (int)filterCountCmd.ExecuteScalar();

                string qry = @"
                    SELECT * FROM [QC_DB].[dbo].[MRACS_data]
                    WHERE 
                        (lotnumber LIKE @search OR pkg LIKE @search OR device LIKE @search)
                        AND (@lotType = '' OR lot_type = @lotType)
                        AND (@package = '' OR pkg = @package)
                        AND (@device = '' OR device = @device)
                        AND (@qrSearch = '' OR lotnumber LIKE '%' + @qrSearch + '%')
                        AND (
                            (@startDate IS NULL OR dateadded >= @startDate) AND 
                            (@endDate IS NULL OR dateadded <= @endDate)
                        )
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

                cmd.Parameters.Add("@startDate", SqlDbType.DateTime).Value = string.IsNullOrEmpty(startDate) ? (object)DBNull.Value : DateTime.Parse(startDate);
                cmd.Parameters.Add("@endDate", SqlDbType.DateTime).Value = string.IsNullOrEmpty(endDate) ? (object)DBNull.Value : DateTime.Parse(endDate);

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
SELECT lotnumber, FirstRegistered,
       DATEDIFF_BIG(SECOND, FirstRegistered, @Now) / 86400 AS AgeDays,
       HasOsNg, HasFtNg
FROM SpecialLots
WHERE FirstRegistered < DATEADD(DAY, -7, @Now)
  AND IsShipped = 0
  AND (HasOsNg = 0 OR HasFtNg = 0)
ORDER BY FirstRegistered, lotnumber;";

            using (SqlConnection con = new SqlConnection(Properties.Settings.Default.connectionstring))
            using (SqlCommand cmd = new SqlCommand(query, con))
            {
                cmd.Parameters.Add("@Device", SqlDbType.VarChar, 20).Value = "BD450M2EFJ-H";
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
                            missingFtNg = reader.GetInt32(4) == 0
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
        [System.Web.Services.WebMethod]
        public static string ExportToExcel(string lotType, string package, string device, string qrSearch, string startDate, string endDate)
        {
            string fileName = $"MRACS_Export_{DateTime.Now:yyyyMMddHHmmss}.csv";
            string filePath = HttpContext.Current.Server.MapPath("~/Output/" + fileName);

            using (SqlConnection con = new SqlConnection(Properties.Settings.Default.connectionstring))
            {
                con.Open();

                string query = @"
                DECLARE @Now datetime = GETDATE();

                SELECT
                    lotnumber,
                    MIN(dateadded) AS FirstRegistered,
                    DATEDIFF(DAY, MIN(dateadded), @Now) AS AgeDays,
                    MAX(CASE WHEN deki_keepsampling = 'OS NG' THEN 1 ELSE 0 END) AS HasOsNg,
                    MAX(CASE WHEN deki_keepsampling = 'FT NG' THEN 1 ELSE 0 END) AS HasFtNg
                FROM QC_DB.dbo.MRACS_data
                WHERE device = @Device
                  AND lotnumber IS NOT NULL
                  AND lotnumber <> ''
                GROUP BY lotnumber
                HAVING
                    MIN(dateadded) < DATEADD(DAY, -7, @Now)
                    AND MAX(CASE WHEN status = 'SHIPPING' THEN 1 ELSE 0 END) = 0
                    AND (
                        MAX(CASE WHEN deki_keepsampling = 'OS NG' THEN 1 ELSE 0 END) = 0
                        OR
                        MAX(CASE WHEN deki_keepsampling = 'FT NG' THEN 1 ELSE 0 END) = 0
                    )
                ORDER BY MIN(dateadded), lotnumber;";

                SqlCommand cmd = new SqlCommand(query, con);
                cmd.Parameters.Add("@lotType", SqlDbType.NVarChar, 50).Value = lotType ?? "";
                cmd.Parameters.Add("@package", SqlDbType.NVarChar, 100).Value = package ?? "";
                cmd.Parameters.Add("@device", SqlDbType.NVarChar, 100).Value = device ?? "";
                cmd.Parameters.Add("@qrSearch", SqlDbType.NVarChar, 100).Value = qrSearch ?? "";
                cmd.Parameters.Add("@startDate", SqlDbType.DateTime).Value = string.IsNullOrEmpty(startDate) ? (object)DBNull.Value : DateTime.Parse(startDate);
                cmd.Parameters.Add("@endDate", SqlDbType.DateTime).Value = string.IsNullOrEmpty(endDate) ? (object)DBNull.Value : DateTime.Parse(endDate);

                using (SqlDataReader reader = cmd.ExecuteReader())
                using (StreamWriter writer = new StreamWriter(filePath))
                {
                    // Write header
                    for (int i = 0; i < reader.FieldCount; i++)
                    {
                        writer.Write(reader.GetName(i));
                        if (i < reader.FieldCount - 1) writer.Write(",");
                    }
                    writer.WriteLine();

                    // Write rows
                    while (reader.Read())
                    {
                        for (int i = 0; i < reader.FieldCount; i++)
                        {
                            writer.Write(FormatCsvValue(reader[i]));
                            if (i < reader.FieldCount - 1) writer.Write(",");
                        }
                        writer.WriteLine();
                    }
                }
            }

            return "Output/" + fileName;
        }
    }
}

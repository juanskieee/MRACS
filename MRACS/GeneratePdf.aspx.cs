using GemBox.Spreadsheet;
using System;
using System.IO;
using System.Data;
using System.Data.SqlClient;
using System.Web;
using System.Web.Services;
using System.Web.UI;
using System.Web.UI.WebControls;
using System.Collections.Generic;
using System.Drawing;

namespace MRACS
{
    public partial class GeneratePdf : System.Web.UI.Page
    {
        public static SqlConnection con = new SqlConnection(Properties.Settings.Default.connectionstring);
        [WebMethod]
        public static string GeneratePdfFromTemplate(string lotno, string keepsample, string flow)
        {
            DataTable dt = GetDataFromDatabase(lotno, keepsample);
            return GeneratePdf_func(lotno, keepsample, flow, dt);
        }

        private static DataTable GetDataFromDatabase(string lotno, string keepsample)
        {
            DataTable dataTable = new DataTable();

            // NOTE: adjust JOIN keys if MRACS_Done_LOTS uses a different key for matching.
            string qry = @"
        SELECT m.*, 
               d.PNASHING, d.OSNG, d.FT_A1_NG, d.FT_A2_NG, d.FT_A3_NG, d.FT_A4_NG, d.FT_A5_NG,
               d.TP_NG_DEKI_ONLY, d.TP_NG_WITH_QAT, d.TP_M_NG
        FROM [QC_DB].[dbo].[MRACS_data] m
        LEFT JOIN [QC_DB].[dbo].[MRACS_Done_LOTS] d
            ON m.lotnumber = d.lotnumber
            AND m.deki_keepsampling = d.deki_keepsampling
        WHERE m.lotnumber = @lotno
          AND m.deki_keepsampling = @keepsample;
    ";

            using (SqlCommand cmd = new SqlCommand(qry, con))
            {
                cmd.Parameters.AddWithValue("@lotno", lotno);
                cmd.Parameters.AddWithValue("@keepsample", keepsample);

                using (SqlDataAdapter sa = new SqlDataAdapter(cmd))
                {
                    con.Open();
                    sa.Fill(dataTable);
                    con.Close();
                }
            }

         

            return dataTable;
        }
      
        private static string getDoneStatus(DataRow row, string column)
        {
            if (row == null || row.Table == null) return string.Empty;
            if (!row.Table.Columns.Contains(column)) return string.Empty;

            var raw = row[column];
            if (raw == null || raw == DBNull.Value) return string.Empty;

            var s = raw.ToString().Trim().ToUpperInvariant();

            // Common tokens indicating pass/fail — check broadly by presence of GREEN/RED or known phrases.
            if (s.Contains("GREEN") || s.Contains("DONE-GREEN") || s.Contains("DONE_GREEN") || s.Contains("PASSED") || s.Contains("PASS"))
                return "Passed";

            if (s.Contains("RED") || s.Contains("DONE-RED") || s.Contains("DONE_RED") || s.Contains("FAILED") || s.Contains("FAIL"))
                return "Failed";

            // For other values (PENDING, N/A, etc.) return empty so nothing is written.
            return string.Empty;
        }

        private static string GeneratePdf_func(string lotno, string keepsample, string flow, DataTable dt)
        {
            // Use an authorized GemBox 4.9 license from the process environment.
            string gemBoxLicense = Environment.GetEnvironmentVariable("MRACS_GEMBOX_LICENSE");
            if (string.IsNullOrWhiteSpace(gemBoxLicense))
                throw new InvalidOperationException("MRACS_GEMBOX_LICENSE is not configured.");

            SpreadsheetInfo.SetLicense(gemBoxLicense);

            ExcelFile workbook = null;
            ExcelWorksheet worksheet = null;
            DateTime date = DateTime.Now;

            if (dt.Rows.Count == 0)
                return "No data found for the given lot number and keep sample.";

            // use the first row
            DataRow row = dt.Rows[0];

            switch (flow.ToLower())
            {
                case "pnashi":
                    workbook = ExcelFile.Load(HttpContext.Current.Server.MapPath("~/Templates/pnashi_template.xls"));
                    worksheet = workbook.Worksheets[0];

                    worksheet.Cells["B12"].Value = dt.Rows[0]["pkg"];
                    worksheet.Cells["B14"].Value = dt.Rows[0]["device"];
                    worksheet.Cells["B16"].Value = dt.Rows[0]["lotnumber"];
                    worksheet.Cells["B38"].Value = date.ToString("yyyy/MM/dd");

                    worksheet.Cells["B22"].Value = $"{dt.Rows[0]["png_v_pn"]}/{dt.Rows[0]["png_v_n"]}";
                    worksheet.Cells["C22"].Value = dt.Rows[0]["deki_inspector"];

                    worksheet.Cells["B24"].Value = $"{dt.Rows[0]["png_xray_pn"]}/{dt.Rows[0]["png_xray_n"]}";
                    worksheet.Cells["C24"].Value = dt.Rows[0]["png_xray_insp"];

                    worksheet.Cells["B26"].Value = $"{dt.Rows[0]["png_sat_pn"]}/{dt.Rows[0]["png_sat_n"]}";
                    worksheet.Cells["C26"].Value = dt.Rows[0]["png_sat_insp"];

                    worksheet.Cells["B28"].Value = $"{dt.Rows[0]["png_decap_pn"]}/{dt.Rows[0]["png_decap_n"]}";
                    worksheet.Cells["C28"].Value = dt.Rows[0]["png_decap_insp"];

                    // Check the overall PNASHING process column for DONE-GREEN / DONE-RED
                    // and write Passed -> A32 or Failed -> C32
                    {
                        var status = getDoneStatus(row, "PNASHING");
                        // Clear both first
                        worksheet.Cells["A32"].Value = string.Empty;
                        worksheet.Cells["C32"].Value = string.Empty;

                        if (status == "Passed")
                        {
                            var passCell = worksheet.Cells["A32"];
                            passCell.Value = "Passed";
                            passCell.Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                            passCell.Style.VerticalAlignment = VerticalAlignmentStyle.Center;
                            passCell.Style.Font.Size = 150;
                            passCell.Style.Font.Weight = ExcelFont.BoldWeight;
                            passCell.Style.Font.Color = Color.FromArgb(0, 128, 0);
                        }
                        else if (status == "Failed")
                        {
                            var failCell = worksheet.Cells["C32"];
                            failCell.Value = "Failed";
                            failCell.Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                            failCell.Style.VerticalAlignment = VerticalAlignmentStyle.Center;
                            failCell.Style.Font.Size = 150;
                            failCell.Style.Font.Weight = ExcelFont.BoldWeight;
                            failCell.Style.Font.Color = Color.FromArgb(192, 0, 0);
                        }
                    }
                    break;

                case "osng":
                    workbook = ExcelFile.Load(HttpContext.Current.Server.MapPath("~/Templates/osng_template.xls"));
                    worksheet = workbook.Worksheets[0];

                    worksheet.Cells["B12"].Value = dt.Rows[0]["pkg"];
                    worksheet.Cells["B14"].Value = dt.Rows[0]["device"];
                    worksheet.Cells["B16"].Value = dt.Rows[0]["lotnumber"];
                    worksheet.Cells["B38"].Value = date.ToString("yyyy/MM/dd");

                    worksheet.Cells["B22"].Value = $"{dt.Rows[0]["ong_v_pn"]}/{dt.Rows[0]["ong_v_n"]}";
                    worksheet.Cells["C22"].Value = dt.Rows[0]["deki_inspector"];

                    worksheet.Cells["B24"].Value = $"{dt.Rows[0]["ong_xray_pn"]}/{dt.Rows[0]["ong_xray_n"]}";
                    worksheet.Cells["C24"].Value = dt.Rows[0]["ong_xray_insp"];

                    worksheet.Cells["B26"].Value = $"{dt.Rows[0]["ong_sat_pn"]}/{dt.Rows[0]["ong_sat_n"]}";
                    worksheet.Cells["C26"].Value = dt.Rows[0]["ong_sat_insp"];

                    worksheet.Cells["B28"].Value = $"{dt.Rows[0]["ong_decap_pn"]}/{dt.Rows[0]["ong_decap_n"]}";
                    worksheet.Cells["C28"].Value = dt.Rows[0]["ong_decap_insp"];

                    // Check OSNG column
                    {
                        var status = getDoneStatus(row, "OSNG");
                        worksheet.Cells["A32"].Value = string.Empty;
                        worksheet.Cells["C32"].Value = string.Empty;

                        if (status == "Passed")
                        {
                            var passCell = worksheet.Cells["A32"];
                            passCell.Value = "Passed";
                            passCell.Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                            passCell.Style.VerticalAlignment = VerticalAlignmentStyle.Center;
                            passCell.Style.Font.Size = 150;
                            passCell.Style.Font.Weight = ExcelFont.BoldWeight;
                            passCell.Style.Font.Color = Color.FromArgb(0, 128, 0);
                        }
                        else if (status == "Failed")
                        {
                            var failCell = worksheet.Cells["C32"];
                            failCell.Value = "Failed";
                            failCell.Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                            failCell.Style.VerticalAlignment = VerticalAlignmentStyle.Center;
                            failCell.Style.Font.Size = 150;
                            failCell.Style.Font.Weight = ExcelFont.BoldWeight;
                            failCell.Style.Font.Color = Color.FromArgb(192, 0, 0);
                        }
                    }
                    break;

                case "fta1":
                case "fta2":
                case "fta3":
                case "fta4":
                case "fta5":
                    string flow1 = "ft_a" + flow.Substring(3);
                    workbook = ExcelFile.Load(HttpContext.Current.Server.MapPath("~/Templates/ft_template.xls"));
                    worksheet = workbook.Worksheets[0];

                    worksheet.Cells["A4"].Value = $"({flow.ToUpper()} Defect Analysis)";
                    worksheet.Cells["B12"].Value = dt.Rows[0]["pkg"];
                    worksheet.Cells["B14"].Value = dt.Rows[0]["device"];
                    worksheet.Cells["B16"].Value = dt.Rows[0]["lotnumber"];
                    worksheet.Cells["B38"].Value = date.ToString("yyyy/MM/dd");

                    worksheet.Cells["B22"].Value = $"{dt.Rows[0][$"{flow1}_v_pn"]}/{dt.Rows[0][$"{flow1}_v_n"]}";
                    worksheet.Cells["C22"].Value = dt.Rows[0]["deki_inspector"];

                    worksheet.Cells["B24"].Value = "-N/A-";
                    worksheet.Cells["C24"].Value = "-N/A-";

                    worksheet.Cells["B26"].Value = $"{dt.Rows[0][$"{flow1}_sat_pn"]}/{dt.Rows[0][$"{flow1}_sat_n"]}";
                    worksheet.Cells["C26"].Value = dt.Rows[0][$"{flow1}_sat_insp"];

                    worksheet.Cells["B28"].Value = $"{dt.Rows[0][$"{flow1}_decap_pn"]}/{dt.Rows[0][$"{flow1}_decap_n"]}";
                    worksheet.Cells["C28"].Value = dt.Rows[0][$"{flow1}_decap_insp"];

                    // Check the FT_Ax process column (FT_A1_NG / FT_A2_NG / ...)
                    string ftColumn = flow1.ToUpper() + "_NG"; // flow1 is "ft_a1" -> "FT_A1_NG"
                    {
                        var status = getDoneStatus(row, ftColumn);
                        worksheet.Cells["A32"].Value = string.Empty;
                        worksheet.Cells["C32"].Value = string.Empty;

                        if (status == "Passed")
                        {
                            var passCell = worksheet.Cells["A32"];
                            passCell.Value = "Passed";
                            passCell.Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                            passCell.Style.VerticalAlignment = VerticalAlignmentStyle.Center;
                            passCell.Style.Font.Size = 150;
                            passCell.Style.Font.Weight = ExcelFont.BoldWeight;
                            passCell.Style.Font.Color = Color.FromArgb(0, 128, 0);
                        }
                        else if (status == "Failed")
                        {
                            var failCell = worksheet.Cells["C32"];
                            failCell.Value = "Failed";
                            failCell.Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                            failCell.Style.VerticalAlignment = VerticalAlignmentStyle.Center;
                            failCell.Style.Font.Size = 150;
                            failCell.Style.Font.Weight = ExcelFont.BoldWeight;
                            failCell.Style.Font.Color = Color.FromArgb(192, 0, 0);
                        }
                    }
                    break;

                default:
                    return "Invalid flow type.";
            }

            string imagePrefix;
            switch (flow.ToLowerInvariant())
            {
                case "pnashi": imagePrefix = "png"; break;
                case "osng": imagePrefix = "osng"; break;
                case "fta1": imagePrefix = "ft_a1"; break;
                case "fta2": imagePrefix = "ft_a2"; break;
                case "fta3": imagePrefix = "ft_a3"; break;
                case "fta4": imagePrefix = "ft_a4"; break;
                case "fta5": imagePrefix = "ft_a5"; break;
                default: imagePrefix = flow.ToLowerInvariant(); break;
            }

            // Add images
            for (int i = 1; i <= 4; i++)
            {
                string evidenceBasePath = HttpContext.Current.Server.MapPath(
                    $"~/Uploaded_Evidence/{imagePrefix}_{lotno}_{i}");
                string imgPath = null;

                foreach (string extension in new[] { ".png", ".jpg", ".jpeg" })
                {
                    string candidatePath = evidenceBasePath + extension;
                    if (File.Exists(candidatePath))
                    {
                        imgPath = candidatePath;
                        break;
                    }
                }

                if (imgPath != null)
                {
                    string cellName = "J6";
                    switch (i)
                    {
                        case 1: cellName = "J6"; break;
                        case 2: cellName = "J15"; break;
                        case 3: cellName = "J24"; break;
                        case 4: cellName = "J34"; break;
                    }

                    var picture = worksheet.Pictures.Add(imgPath, worksheet.Cells[cellName].Name);
                    picture.Position.Height = 100;
                    picture.Position.Width = 130;
                }
            }

            worksheet.PrintOptions.FitWorksheetWidthToPages = 1;
            worksheet.PrintOptions.FitWorksheetHeightToPages = 1;

            string outputFilePath = HttpContext.Current.Server.MapPath($"~/Output/Report_{lotno}_{keepsample}_{flow}.pdf");

            if (File.Exists(outputFilePath))
                File.Delete(outputFilePath);

            workbook.Save(outputFilePath);

            return $"Output/Report_{lotno}_{keepsample}_{flow}.pdf";
        }
    }
}
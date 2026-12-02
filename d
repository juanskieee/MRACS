[33mcommit d097351da538b8afec49222f398a349d8a7fca87[m[33m ([m[1;36mHEAD[m[33m -> [m[1;32mmain[m[33m, [m[1;32mbackup-main-before-sync[m[33m)[m
Author: Juanskieee <juancarlosdelacruz5334@gmail.com>
Date:   Wed Dec 2 16:52:16 2026 +0800

    perf: improved the MRACS data template

[1mdiff --git a/MRACS/loadalldata.aspx.cs b/MRACS/loadalldata.aspx.cs[m
[1mindex 009ed02..c150531 100644[m
[1m--- a/MRACS/loadalldata.aspx.cs[m
[1m+++ b/MRACS/loadalldata.aspx.cs[m
[36m@@ -597,10 +597,7 @@[m [mnamespace MRACS[m
         //    return "\"" + text.Replace("\"", "\"\"") + "\"";[m
         //}[m
 [m
[31m-        // Updated By 13999: Export using template file[m
[31m-        // Uses existing worksheet formatting and filter[m
[31m-        // No Excel Table required[m
[31m-[m
[32m+[m[32m        // Updated By 13999: Export using Excel template[m
         [WebMethod][m
         public static string ExportFilteredToExcel([m
             string pkgFilter,[m
[36m@@ -611,10 +608,7 @@[m [mnamespace MRACS[m
         {[m
             SpreadsheetInfo.SetLicense("E5M9-UYGW-HF3O-VETZ");[m
 [m
[31m-            // ============================================================[m
[31m-            // DATE PARSING[m
[31m-            // ============================================================[m
[31m-[m
[32m+[m[32m            // Updated By 13999: Parse date filters[m
             DateTime startDt;[m
             DateTime endDt;[m
 [m
[36m@@ -636,10 +630,7 @@[m [mnamespace MRACS[m
                 HttpContext.Current.Server.MapPath([m
                     "~/Output/" + fileName);[m
 [m
[31m-            // ============================================================[m
[31m-            // LOAD TEMPLATE[m
[31m-            // ============================================================[m
[31m-[m
[32m+[m[32m            // Added By 13999: Load Excel template[m
             string templatePath =[m
                 HttpContext.Current.Server.MapPath([m
                     "~/Templates/MRACS Data Template.xlsx");[m
[36m@@ -650,51 +641,35 @@[m [mnamespace MRACS[m
             ExcelWorksheet worksheet =[m
                 workbook.Worksheets["MRANK Data"];[m
 [m
[31m-            // ============================================================[m
[31m-            // REPORT INFORMATION[m
[31m-            // ============================================================[m
[31m-[m
[32m+[m[32m            // Updated By 13999: Report details[m
             worksheet.Cells["C2"].Value =[m
                 DateTime.Now;[m
[31m-[m
             worksheet.Cells["C2"].Style.NumberFormat =[m
[31m-                "yyyy-MM-dd hh:mm:ss AM/PM";[m
[32m+[m[32m                "yyyy-MM-dd hh:mm:ss tt";[m
 [m
             worksheet.Cells["C3"].Value =[m
                 startDt;[m
[31m-[m
             worksheet.Cells["C3"].Style.NumberFormat =[m
                 "yyyy-MM-dd";[m
 [m
             worksheet.Cells["C4"].Value =[m
                 endDt;[m
[31m-[m
             worksheet.Cells["C4"].Style.NumberFormat =[m
                 "yyyy-MM-dd";[m
 [m
             worksheet.Cells["C5"].Value =[m
                 string.IsNullOrWhiteSpace(pkgFilter)[m
[31m-                    ? "ALL"[m
[31m-                    : pkgFilter;[m
[32m+[m[32m                ? "ALL"[m
[32m+[m[32m                : pkgFilter;[m
 [m
             worksheet.Cells["C6"].Value =[m
                 string.IsNullOrWhiteSpace(deviceFilter)[m
[31m-                    ? "ALL"[m
[31m-                    : deviceFilter;[m
[32m+[m[32m                ? "ALL"[m
[32m+[m[32m                : deviceFilter;[m
 [m
[31m-[m
[31m-            // ============================================================[m
[31m-            // DATA AREA[m
[31m-            // Row 7 = Header[m
[31m-            // Row 8 = First Data Row[m
[31m-            // ============================================================[m
[31m-[m
[31m-            const int HeaderRow = 7;      // Excel row 7[m
[31m-            const int DataStartRow = 8;   // Excel row 8[m
[31m-[m
[31m-            // ============================================================[m
[31m-            // DATABASE[m
[31m-            // ============================================================[m
[32m+[m[32m            // Added By 13999: Template data area settings[m
[32m+[m[32m            const int HeaderRow = 7;[m
[32m+[m[32m            const int DataStartRow = 8;[m
 [m
             using (SqlConnection con =[m
                 new SqlConnection([m
[36m@@ -702,17 +677,18 @@[m [mnamespace MRACS[m
             {[m
                 con.Open();[m
 [m
[32m+[m[32m                // Updated By 13999: Export filtered MRANK records[m
                 string query = @"[m
[31m-            SELECT *[m
[31m-            FROM [QC_DB].[dbo].[MRACS_Data][m
[31m-            WHERE status <> 'SHIPPING'[m
[31m-                AND lot_type = 'MRANK'[m
[31m-                AND (@pkgFilter = '' OR pkg = @pkgFilter)[m
[31m-                AND (@deviceFilter = '' OR device = @deviceFilter)[m
[31m-                AND (@locationFilter = '' OR deki_location = @locationFilter)[m
[31m-                AND dateadded >= @startDate[m
[31m-                AND dateadded < DATEADD(DAY, 1, @endDate)[m
[31m-            ORDER BY dateadded DESC";[m
[32m+[m[32m        SELECT *[m
[32m+[m[32m        FROM [QC_DB].[dbo].[MRACS_Data][m
[32m+[m[32m        WHERE status <> 'SHIPPING'[m
[32m+[m[32m            AND lot_type = 'MRANK'[m
[32m+[m[32m            AND (@pkgFilter = '' OR pkg = @pkgFilter)[m
[32m+[m[32m            AND (@deviceFilter = '' OR device = @deviceFilter)[m
[32m+[m[32m            AND (@locationFilter = '' OR deki_location = @locationFilter)[m
[32m+[m[32m            AND dateadded >= @startDate[m
[32m+[m[32m            AND dateadded < DATEADD(DAY, 1, @endDate)[m
[32m+[m[32m        ORDER BY dateadded DESC";[m
 [m
                 using (SqlCommand cmd =[m
                     new SqlCommand(query, con))[m
[36m@@ -742,6 +718,7 @@[m [mnamespace MRACS[m
                     {[m
                         int currentRow = DataStartRow;[m
 [m
[32m+[m[32m                        // Added By 13999: Write export data[m
                         while (reader.Read())[m
                         {[m
                             bool alternateRow =[m
[36m@@ -770,10 +747,7 @@[m [mnamespace MRACS[m
                                 HeaderRow + 1,[m
                                 currentRow - 1);[m
 [m
[31m-                        // ====================================================[m
[31m-                        // REFRESH FILTER RANGE[m
[31m-                        // ====================================================[m
[31m-[m
[32m+[m[32m                        // Added By 13999: Refresh AutoFilter range[m
                         var range =[m
                             worksheet.Cells.GetSubrangeAbsolute([m
                                 HeaderRow,[m
[36m@@ -786,16 +760,12 @@[m [mnamespace MRACS[m
                 }[m
             }[m
 [m
[31m-            // ============================================================[m
[31m-            // SAVE[m
[31m-            // ============================================================[m
[31m-[m
[32m+[m[32m            // Added By 13999: Save generated file[m
             workbook.Save(filePath);[m
 [m
             return "Output/" + fileName;[m
         }[m
 [m
[31m-[m
         protected void Page_Load(object sender, EventArgs e)[m
         {[m
             // GetData();[m

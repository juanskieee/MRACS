using System;
using System.IO;
using System.Web;
using GemBox.Spreadsheet;

namespace MRACS
{
    internal static class ExcelExportFiles
    {
        internal static string Save(ExcelFile workbook, string reportName, DateTime startDate, DateTime endDate, DateTime generatedOn)
        {
            string outputFolder = HttpContext.Current.Server.MapPath("~/Output/");
            Directory.CreateDirectory(outputFolder);

            string baseName = $"{reportName}_{startDate:yyyy-MM-dd}_TO_{endDate:yyyy-MM-dd}_{generatedOn:HHmmss}";
            int suffix = 0;

            while (true)
            {
                string fileName = baseName + (suffix == 0 ? "" : "_" + suffix) + ".xlsx";
                string filePath = Path.Combine(outputFolder, fileName);
                FileStream stream;

                // CreateNew reserves the filename atomically, even for simultaneous exports.
                try
                {
                    stream = new FileStream(filePath, FileMode.CreateNew, FileAccess.ReadWrite, FileShare.None);
                }
                catch (IOException) when (File.Exists(filePath))
                {
                    suffix++;
                    continue;
                }

                try
                {
                    using (stream)
                        workbook.Save(stream, SaveOptions.XlsxDefault);
                }
                catch
                {
                    // Do not leave a partial workbook after a failed save.
                    try { File.Delete(filePath); }
                    catch (IOException) { }
                    catch (UnauthorizedAccessException) { }
                    throw;
                }

                return "Output/" + fileName;
            }
        }
    }
}

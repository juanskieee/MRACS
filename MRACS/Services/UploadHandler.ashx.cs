using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Web;

namespace MRACS
{
    /// <summary>
    /// Summary description for UploadHandler
    /// </summary>
   public class UploadHandler : IHttpHandler
    {
        private static string SanitizeFileName(string fileName)
        {
            if (string.IsNullOrWhiteSpace(fileName))
                return string.Empty;

            string safeName = Path.GetFileName(fileName);
            foreach (char invalidChar in Path.GetInvalidFileNameChars())
            {
                safeName = safeName.Replace(invalidChar, '_');
            }

            return safeName.Trim();
        }

        public void ProcessRequest(HttpContext context)
        {
            try
            {
                HttpPostedFile file = context.Request.Files["file"];
                string desiredFileName = context.Request.Form["desiredFileName"];
                string current_modal = context.Request.Form["current_modal"];

                if (file != null && file.ContentLength > 0 && !string.IsNullOrEmpty(desiredFileName))
                {
                    string sanitizedName = SanitizeFileName(desiredFileName);
                    if (string.IsNullOrEmpty(sanitizedName))
                    {
                        context.Response.StatusCode = 400;
                        context.Response.Write("Invalid file or filename.");
                        return;
                    }

                    if (string.IsNullOrEmpty(Path.GetExtension(sanitizedName)))
                    {
                        sanitizedName += ".png";
                    }

                    string uploadPath = context.Server.MapPath("~/Uploaded_Evidence/");
                    if (!Directory.Exists(uploadPath))
                    {
                        Directory.CreateDirectory(uploadPath);
                    }

                    string filePath = Path.Combine(uploadPath, sanitizedName);
                    file.SaveAs(filePath);

                    // Store logs under App_Data so they are not served as public files.
                    string logDirectory = context.Server.MapPath("~/App_Data/Logs/");
                    Directory.CreateDirectory(logDirectory);
                    string logPath = Path.Combine(logDirectory, "UploadLogs.txt");
                    File.AppendAllText(logPath, $"[{DateTime.Now}] Uploaded: {filePath}\n");

                    context.Response.ContentType = "text/plain";
                    context.Response.Write("~/Uploaded_Evidence/" + sanitizedName);
                }
                else
                {
                    context.Response.StatusCode = 400;
                    context.Response.Write("Invalid file or filename.");
                }
            }
            catch (Exception ex)
            {
                context.Response.StatusCode = 500;
                context.Response.Write("Error: " + ex.Message);
            }
        }

        public bool IsReusable
        {
            get { return false; }
        }
    }
}
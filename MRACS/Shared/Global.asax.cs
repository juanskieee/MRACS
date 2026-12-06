using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.Security;
using System.Web.SessionState;

namespace MRACS
{
    public class Global : System.Web.HttpApplication
    {
        protected void Application_BeginRequest(object sender, EventArgs e)
        {
            string path = Request.AppRelativeCurrentExecutionFilePath.ToLowerInvariant();
            string dashboard = "~/Pages/Dashboard/index.aspx";
            bool isGetOrHead = Request.HttpMethod == "GET" || Request.HttpMethod == "HEAD";

            // Redirect the home page to its real URL so relative scripts and assets resolve.
            if ((path == "~/" || path == "~" || path == "~/index.aspx") &&
                isGetOrHead && string.IsNullOrEmpty(Request.PathInfo))
            {
                Response.Redirect(VirtualPathUtility.ToAbsolute(dashboard) + Request.Url.Query, false);
                CompleteRequest();
                return;
            }

            // Keep old endpoint URLs working without physical duplicate pages or POST redirects.
            string target;
            switch (path)
            {
                case "~/index.aspx":
                    target = dashboard;
                    break;
                case "~/generatepdf.aspx":
                    target = "~/Pages/Reports/GeneratePdf.aspx";
                    break;
                case "~/load_lotstatus.aspx":
                    target = "~/Pages/Loads/load_lotstatus.aspx";
                    break;
                case "~/load_special_device.aspx":
                    target = "~/Pages/Loads/load_special_device.aspx";
                    break;
                case "~/loadalldata.aspx":
                    target = "~/Pages/Loads/loadalldata.aspx";
                    break;
                case "~/loadalldata_done.aspx":
                    target = "~/Pages/Loads/loadalldata_done.aspx";
                    break;
                case "~/loadalldata_normal.aspx":
                    target = "~/Pages/Loads/loadalldata_normal.aspx";
                    break;
                case "~/loadalldatasummary.aspx":
                    target = "~/Pages/Loads/loadalldatasummary.aspx";
                    break;
                case "~/loadshipping.aspx":
                    target = "~/Pages/Loads/loadshipping.aspx";
                    break;
                case "~/uploadhandler.ashx":
                    target = "~/Services/UploadHandler.ashx";
                    break;
                default:
                    return;
            }

            // Preserve the WebMethod suffix, original query string and request body.
            string query = Request.Url.Query;
            if (query.Length > 0)
                query = query.Substring(1);

            Context.RewritePath(VirtualPathUtility.ToAbsolute(target), Request.PathInfo, query, true);
        }
    }
}
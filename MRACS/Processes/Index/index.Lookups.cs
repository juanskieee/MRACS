using System;
using System.Collections.Generic;
using System.Data.SqlClient;
using System.Data;
using System.Drawing;
using System.Linq;
using System.Web;
using System.Web.Services;
using System.Web.UI;
using System.Web.UI.WebControls;
using System.IO;
using System.Web.Script.Services;
using Newtonsoft.Json;
using System.Security.Cryptography.X509Certificates;
using GemBox.Spreadsheet;
using System.Runtime.Remoting.Contexts;
using System.Net.NetworkInformation;
using static System.Windows.Forms.VisualStyles.VisualStyleElement;
using Org.BouncyCastle.Tls;
using System.Web.Script.Serialization;
using System.Text.RegularExpressions;
using System.Web.Services.Description;
using GemBox.Spreadsheet.Charts;
using System.Web.Management;

namespace MRACS
{
    public partial class index
    {
        public class pkgdropdown
        {
            public string floor { get; set; }
            public string pkg   { get; set; }
        }

        [WebMethod]
        public static List<pkgdropdown> pkgdropdown_func(string floor)
        {
            DataTable dt = new DataTable();
            try
            {
                string qry = "SELECT * FROM [QC_DB].[dbo].[MRACS_pkg_tbl] WHERE floor = @floor";
                using (SqlCommand cmd = new SqlCommand(qry, con))
                {
                    cmd.Parameters.AddWithValue("@floor", floor ?? string.Empty);
                    con.Open();
                    SqlDataAdapter sa = new SqlDataAdapter(cmd);
                    sa.Fill(dt);
                }
            }
            catch 
            { 
            
            }
            finally
            {
                con.Close();
            }
            
            List<pkgdropdown> datas = new List<pkgdropdown>();

            datas = dt.AsEnumerable()
                .Select(x => new pkgdropdown()
                {

                    floor = (x.Field<string>("floor")),   //(x.field<int ? >("columnname") ?? 0)  ---> handle null para maging zero if null value yung na return
                    pkg = (x.Field<string>("pkg")),

                }).ToList();
            return datas;
        }

        public class pkgdropdown_floor
        {
            public string floor { get; set; }


        }

        [WebMethod]
        public static List<pkgdropdown_floor> pkgdropdown_floor_func()
        {
            DataTable dt = new DataTable();
            try
            {
                string qry = $"SELECT DISTINCT floor FROM [QC_DB].[dbo].[MRACS_pkg_tbl]";
                SqlCommand cmd = new SqlCommand(qry, con);
                con.Open();
               
                SqlDataAdapter sa = new SqlDataAdapter(cmd);
                sa.Fill(dt);
            }
            catch 
            {

               
            }
            finally 
            {
                con.Close();
            }

            List<pkgdropdown_floor> datas = new List<pkgdropdown_floor>();

            datas = dt.AsEnumerable()
                .Select(x => new pkgdropdown_floor()
                {

                    floor = (x.Field<string>("floor")),   //(x.field<int ? >("columnname") ?? 0)  ---> handle null para maging zero if null value yung na return

                }).ToList();
            return datas;
        }

        public class DropdownContentsClass
        {
            public string id { get; set; }
            public string defect_description { get; set; }
        }

        [WebMethod]
        public static string GetDropdownContentsClass(string process, string defectType)
        {
            DataTable dt = new DataTable();
            string qry = "SELECT * FROM [QC_DB].[dbo].[MRACS_defect_list] WHERE (process = @process) AND (defect_type = @defectType) ORDER BY defect_description";
            using (SqlCommand cmd = new SqlCommand(qry, con))
            {
                cmd.Parameters.AddWithValue("@process", process ?? string.Empty);
                cmd.Parameters.AddWithValue("@defectType", defectType ?? string.Empty);
                con.Open();
                SqlDataAdapter sa = new SqlDataAdapter(cmd);
                sa.Fill(dt);
                con.Close();
            }
            List<DropdownContentsClass> datas = dt.AsEnumerable()
                .Select(x => new DropdownContentsClass()
                {
                    id = x.Field<int?>("id").ToString(),
                    defect_description = x.Field<string>("defect_description")
                }).ToList();

            JavaScriptSerializer js = new JavaScriptSerializer();
            return js.Serialize(datas);
        }

    }
}
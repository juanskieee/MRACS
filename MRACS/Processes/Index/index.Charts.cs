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
        public class chartdata
        {
            public string name { get; set; }
            public string value { get; set; }

        }

        [WebMethod]
        public static List<chartdata> GetChartData()
        {
            DataTable dt = new DataTable();
            try
            {
                string qry = $"SELECT status AS Category, COUNT(status) AS Value FROM [QC_DB].[dbo].[MRACS_LOADALL_ONGOING] WHERE LOT_STATUS ='ONGOING' AND lot_type='MRANK' GROUP BY status ";
                using (SqlCommand cmd = new SqlCommand(qry, con))
                {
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

            List<chartdata> datas = new List<chartdata>();

            datas = dt.AsEnumerable().Select(x => new chartdata()
                {
                    name = (x.Field<string>("Category")),   //(x.field<int ? >("columnname") ?? 0)  ---> handle null para maging zero if null value yung na return
                    value = (x.Field<int>("Value")).ToString()

                }).ToList();
            return datas;
        }


        public class chartdata1
        {
            public string name { get; set; }
            public string value { get; set; }
        }

        [WebMethod]
        public static List<chartdata1> GetChartData1()
        {
            DataTable dt = new DataTable();
            try
            {
                string qry = $"SELECT   deki_keepsampling AS Category, COUNT(*) AS Value FROM dbo.MRACS_lot_Status WHERE (deki_keepsampling IS NOT NULL) AND (lot_type = 'NORMAL') GROUP BY deki_keepsampling";
                using (SqlCommand cmd = new SqlCommand(qry, con))
                {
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

            List<chartdata1> datas = new List<chartdata1>();

            datas = dt.AsEnumerable().Select(x => new chartdata1()
                {
                    name = (x.Field<string>("Category")),   //(x.field<int ? >("columnname") ?? 0)  ---> handle null para maging zero if null value yung na return
                    value = (x.Field<int>("Value")).ToString()

                }).ToList();

            return datas;
        }

    }
}
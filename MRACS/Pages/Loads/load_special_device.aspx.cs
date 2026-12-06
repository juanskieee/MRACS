using Newtonsoft.Json;
using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace MRACS
{
    public partial class load_special_device : System.Web.UI.Page
    {
        SqlConnection con = new SqlConnection(Properties.Settings.Default.emaintconstring);
        protected void Page_Load(object sender, EventArgs e)
        {
            GetData();
            //SELECT device FROM[eMaintenanceSystemDB].[dbo].[MachineKarte_MCD] WHERE isActive = 1
        }

        public class databseloadclass
        {
            public string device { get; set; }
 
        }


        public string GetData()
        {
            List<databseloadclass> datas = new List<databseloadclass>();
            DataTable dt = new DataTable();
            try
            {
                string qry = "SELECT DeviceName FROM[eMaintenanceSystemDB].[dbo].[MachineKarte_MCD] WHERE isActive = 1";
                SqlCommand cmd = new SqlCommand(qry, con);
                con.Open();

                SqlDataAdapter sa = new SqlDataAdapter(cmd);
                sa.Fill(dt);

                datas = dt.AsEnumerable()
               .Select(x => new databseloadclass()
               {
                   device = x.Field<string>("DeviceName")
              
               }).ToList();
            }
            catch
            {

            }
            finally
            {
                con.Close();
            }
            Response.Write(JsonConvert.SerializeObject(datas));
            return JsonConvert.SerializeObject(datas);

        }
    }
}
using System;
using System.Collections.Generic;
using System.Data.SqlClient;
using System.Data;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using Newtonsoft.Json;

namespace MRACS
{

    public partial class loadalldata_normal : System.Web.UI.Page
    {
        SqlConnection con = new SqlConnection(Properties.Settings.Default.connectionstring);
        public class databseloadclass
        {
            public string id {  get; set; }
            public string lotnumber { get; set; }
            public string lot_type { get; set; }
            public string deki_keepsampling { get; set; }
            public string pkg { get; set; }
            public string device { get; set; }
            public string proceedby { get; set; }
            public string dateadded { get; set; }
            public string dateupdated { get; set; }
            public string withfeedback { get; set; }
            public string qty { get; set; }
            public string pn { get; set; }
            public string n { get; set; }
            public string remarks { get; set; }
  
        }


        public string GetData()
        {
            List<databseloadclass> datas = new List<databseloadclass>();
            DataTable dt = new DataTable();          
                  
            try
            {
                string qry = "SELECT * FROM [QC_DB].[dbo].[MRACS_data] order by dateadded desc";
                SqlCommand cmd = new SqlCommand(qry, con);
                con.Open();
               
                SqlDataAdapter sa = new SqlDataAdapter(cmd);
                sa.Fill(dt);
               
                datas = dt.AsEnumerable()
               .Select(x => new databseloadclass(){
                    id = x.Field<int>("id").ToString(),
                    lotnumber = x.Field<string>("lotnumber"),
                    lot_type = x.Field<string>("lot_type"),
                   deki_keepsampling = x.Field<string>("deki_keepsampling"),
                    pkg = x.Field<string>("pkg"),
                    device = x.Field<string>("device"),
                    proceedby = x.Field<int>("proceedby").ToString(),
                    
                    dateupdated = x.Field<string>("deki_location").ToString() ,
                    withfeedback = x.Field<string>("deki_feedback_yn").ToString() ,
                    qty = x.Field<int>("deki_ks_qty").ToString() ,
                    pn = x.Field<int>("deki_pn").ToString() ,
                    n = x.Field<int>("deki_n").ToString() ,
                   remarks = x.Field<string>("deki_remarks").ToString() ,
                   dateadded = x.Field<DateTime?>("dateadded")?.ToString() ?? "qweasdzxc",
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

        protected void Page_Load(object sender, EventArgs e)
        {
            GetData();
        }
    }
}
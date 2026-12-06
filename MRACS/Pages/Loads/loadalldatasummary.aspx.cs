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
    public partial class loadalldatasummary : System.Web.UI.Page
    {
        SqlConnection con = new SqlConnection(Properties.Settings.Default.connectionstring);
        public class databseloadclass
        {
            public string  lotnumber            { get; set; }
            public string  keepsample           { get; set; }
            public string dateadded             { get; set; }
            public string  status               { get; set; }
            public string lot_type              { get; set; }
            public string  Pnshi_Visual_DEKI    { get; set; }
            public string  Pnshi_Xray           { get; set; }
            public string  Pnshi_SAT            { get; set; }
            public string  Pnshi_DECAP          { get; set; }
            public string  OSNG_Visual_DEKI     { get; set; }
            public string  OSNG_Xray            { get; set; }
            public string  OSNG_Sat             { get; set; }
            public string  OSNG_Decap           { get; set; }
            public string  FT_A1_Visual_Deki    { get; set; }
            public string  FT_A1_SAT            { get; set; }
            public string  FT_A1_DECAP          { get; set; }
            public string  FT_A2_Visual_Deki    { get; set; }
            public string  FT_A2_SAT            { get; set; }
            public string  FT_A2_DECAP          { get; set; }
            public string  FT_A3_Visual_Deki    { get; set; }
            public string  FT_A3_SAT            { get; set; }
            public string  FT_A3_DECAP          { get; set; }
            public string  FT_A4_Visual_Deki    { get; set; }
            public string  FT_A4_SAT            { get; set; }
            public string  FT_A4_DECAP          { get; set; }
            public string  TP_Visual_Deki       { get; set; }
            public string  TP_SAT               { get; set; }
            public string  TP_M_Visual_Deki     { get; set; }
        }
        public string GetData()
        {
            List<databseloadclass> datas = new List<databseloadclass>();
            DataTable dt = new DataTable();


            try
            {
                    string qry = @"SELECT
                                lotnumber,
                                deki_keepsampling,
                                dateadded,
                                status,
                                lot_type,
                                Pnshi_Visual_DEKI,
                                Pnshi_Xray,
                                Pnshi_SAT,
                                Pnshi_DECAP,
                                OSNG_Visual_DEKI,
                                OSNG_Xray,
                                OSNG_Sat,
                                OSNG_Decap,
                                FT_A1_Visual_Deki,
                                FT_A1_SAT,
                                FT_A1_DECAP,
                                FT_A2_Visual_Deki,
                                FT_A2_SAT,
                                FT_A2_DECAP,
                                FT_A3_Visual_Deki,
                                FT_A3_SAT,
                                FT_A3_DECAP,
                                FT_A4_Visual_Deki,
                                FT_A4_SAT,
                                FT_A4_DECAP,
                                TP_Visual_Deki,
                                TP_SAT,
                                TP_M_Visual_Deki
                                FROM [QC_DB].[dbo].[MRACS_Summary]
                                WHERE status NOT IN ('SHIPPING')
                                    AND lot_type = 'MRANK'
                                ORDER BY dateadded DESC";
                                using (SqlCommand cmd = new SqlCommand(qry, con))
                                {
                                        con.Open();

                                        SqlDataAdapter sa = new SqlDataAdapter(cmd);
                                        sa.Fill(dt);
                                }

                datas = dt.AsEnumerable()
               .Select(x => new databseloadclass()
               {


            lotnumber = x.Field<string>("lotnumber"),
            keepsample = x.Field<string>("deki_keepsampling"),

                   dateadded = x.Field<DateTime?>("dateadded")?.ToString() ?? "qweasdzxc",
                   status = x.Field<string>("status"),
                   lot_type = x.Field<string>("lot_type"),
                   Pnshi_Visual_DEKI = x.Field<string>("Pnshi_Visual_DEKI"),
                   Pnshi_Xray= x.Field<string>("Pnshi_Xray"),
                   Pnshi_SAT = x.Field<string>("Pnshi_SAT"),
                   Pnshi_DECAP = x.Field<string>("Pnshi_DECAP"),
                   OSNG_Visual_DEKI= x.Field<string>("OSNG_Visual_DEKI"),
                   OSNG_Xray = x.Field<string>("OSNG_Xray"),
                   OSNG_Sat= x.Field<string>("OSNG_Sat"),
                   OSNG_Decap= x.Field<string>("OSNG_Decap"),
                   FT_A1_Visual_Deki = x.Field<string>("FT_A1_Visual_Deki"),
                   FT_A1_SAT = x.Field<string>("FT_A1_SAT"),
                   FT_A1_DECAP = x.Field<string>("FT_A1_DECAP"),
                   FT_A2_Visual_Deki = x.Field<string>("FT_A2_Visual_Deki"),
                   FT_A2_SAT = x.Field<string>("FT_A2_SAT"),
                   FT_A2_DECAP = x.Field<string>("FT_A2_DECAP"),
                   FT_A3_Visual_Deki = x.Field<string>("FT_A3_Visual_Deki"),
                   FT_A3_SAT = x.Field<string>("FT_A3_SAT"),
                   FT_A3_DECAP = x.Field<string>("FT_A3_DECAP"),
                   FT_A4_Visual_Deki = x.Field<string>("FT_A4_Visual_Deki"),
                   FT_A4_SAT = x.Field<string>("FT_A4_SAT"),
                   FT_A4_DECAP = x.Field<string>("FT_A4_DECAP"),
                   TP_Visual_Deki= x.Field<string>("TP_Visual_Deki"),
                   TP_SAT= x.Field<string>("TP_SAT"),
                   TP_M_Visual_Deki = x.Field<string> ("TP_M_Visual_Deki"),
               }).ToList();
            }
            catch
            {

            }
            finally
            {
                con.Close();
            }
            string json = JsonConvert.SerializeObject(datas);
            Response.Write(json);
            return json;
        }
        protected void Page_Load(object sender, EventArgs e)
        {
            GetData();
        }
    }
}
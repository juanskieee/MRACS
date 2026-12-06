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
        public class DekiData
        {
            public string  status       { get; set; }
            public string  qrdata       { get; set; }
            public string  pkg          { get; set; }
            public string  device       { get; set; }
            public string lotnumber     { get; set; }
            public string LotType       { get; set; }
            public string DekiKeepSampling { get; set; }
            public int DekiKsQty        { get; set; }
            public int DekiInspector    { get; set; }
            public string DekiFbProcess { get; set; }
            public string DekiProcess   { get; set; }
            public string DekiLocation  { get; set; }
            public string DekiDefectType { get; set; }
            public string DekiDefect    { get; set; }
            public string DekiDefectDetails { get; set; }
            public string DekiRemarks   { get; set; }
            public string DekiRankMode  { get; set; }
            public int DekiRecordedBy   { get; set; }
            public DateTime DekiTimeRecorded { get; set; }
            public string DekiFb        { get; set; }
            public string DekiIssued    { get; set; }
            public string DekiTrs       { get; set; }
            public string DekiCavity    { get; set; }
            public string DekiFeedbackYn { get; set; }
            public string DekiFloor     { get; set; }
            public int DekiPn           { get; set; }
            public int DekiN            { get; set; }
        }
        [WebMethod]
        public static List<DekiData> GetDekiData(string lotnumber , string keepsample)
        {
            DataTable dt = new DataTable();
            string qry = "SELECT * FROM [QC_DB].[dbo].[MRACS_data] WHERE lotnumber = @lotnumber AND deki_keepsampling = @keepsample";
            using (SqlCommand cmd = new SqlCommand(qry, con))
            {
                cmd.Parameters.AddWithValue("@lotnumber", lotnumber ?? string.Empty);
                cmd.Parameters.AddWithValue("@keepsample", keepsample ?? string.Empty);
                con.Open();
                SqlDataAdapter sa = new SqlDataAdapter(cmd);
                sa.Fill(dt);
                con.Close();
            }
            // Assuming dt is your DataTable containing the data
            List<DekiData> datas = dt.AsEnumerable().Where(x => x.Field<string>("lotnumber") == lotnumber).Select(x => new DekiData
            {
                status = x.Field<string>("status"),
                qrdata = x.Field<string>("qrdata"),
                pkg = x.Field<string>("pkg"),
                device = x.Field<string>("device"),
                lotnumber = x.Field<string>("lotnumber"),
                LotType = x.Field<string>("lot_type"),
                DekiKeepSampling = x.Field<string>("deki_keepsampling"),
                DekiKsQty = x.Field<int>("deki_ks_qty"),
                DekiInspector = x.Field<int>("deki_inspector"),
                DekiFbProcess = x.Field<string>("deki_fb_process"),
                DekiProcess = x.Field<string>("deki_process"),
                DekiLocation = x.Field<string>("deki_location"),
                DekiDefectType = x.Field<string>("deki_defect_type"),
                DekiDefect = x.Field<string>("deki_defect"),
                DekiDefectDetails = x.Field<string>("deki_defect_details"),
                DekiRemarks = x.Field<string>("deki_remarks"),
                DekiRankMode = x.Field<string>("deki_rankmode"),
                DekiRecordedBy = x.Field<int>("deki_recordedby"),
                DekiTimeRecorded = x.Field<DateTime>("deki_time_recorded"),
                DekiFb = x.Field<string>("deki_fb"),
                DekiIssued = x.Field<string>("deki_issued"),
                DekiTrs = x.Field<string>("deki_trs"),
                DekiCavity = x.Field<string>("deki_cavity"),
                DekiFeedbackYn = x.Field<string>("deki_feedback_yn"),
                DekiFloor = x.Field<string>("deki_floor"),
                DekiPn = x.Field<int>("deki_pn"),
                DekiN = x.Field<int>("deki_n")
            }).ToList();

            return datas;
        }
        public class get_lotstatus_detais
        {
          public string  lotnumber           { get; set; }        
          public string  dateadded           { get; set; }
          public string  status              { get; set; }
          public string  Pnshi_Visual_DEKI   { get; set; }
          public string  Pnshi_Xray          { get; set; }
          public string  Pnshi_SAT           { get; set; }
          public string  Pnshi_DECAP         { get; set; }
          public string  OSNG_Visual_DEKI    { get; set; }
          public string  OSNG_Xray           { get; set; }
          public string  OSNG_Sat            { get; set; }
          public string  OSNG_Decap          { get; set; }
          public string  FT_A1_Visual_Deki   { get; set; }
          public string  FT_A1_SAT           { get; set; }
          public string  FT_A1_DECAP         { get; set; }
          public string  FT_A2_Visual_Deki   { get; set; }
          public string  FT_A2_SAT           { get; set; }
          public string  FT_A2_DECAP         { get; set; }
          public string  FT_A3_Visual_Deki   { get; set; }
          public string  FT_A3_SAT           { get; set; }
          public string  FT_A3_DECAP         { get; set; }
          public string  FT_A4_Visual_Deki   { get; set; }
          public string  FT_A4_SAT           { get; set; }
          public string  FT_A4_DECAP          { get; set; }
          public string  FT_A5_Visual_Deki    { get; set; }
          public string  FT_A5_SAT            { get; set; }
          public string  FT_A5_DECAP          { get; set; }
          public string  TP_Visual_Deki       { get; set; }
          public string  TP_SAT               { get; set; }
          public string  TP_Visual_Deki1      { get; set; }
          public string  TP_M_Visual_Deki     { get; set; }
        }

        [WebMethod]
        public static List<get_lotstatus_detais> get_lotstatus_data(String lotnumber, String keepsample)
        {
            DataTable dt = new DataTable();
            try
            {
                string qry = "SELECT * FROM [QC_DB].[dbo].[MRACS_Summary] WHERE lotnumber = @lotnumber AND deki_keepsampling = @keepsample";
                using (SqlCommand cmd = new SqlCommand(qry, con))
                {
                    cmd.Parameters.AddWithValue("@lotnumber", lotnumber ?? string.Empty);
                    cmd.Parameters.AddWithValue("@keepsample", keepsample ?? string.Empty);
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
            
            List<get_lotstatus_detais> datas = new List<get_lotstatus_detais>();

            datas = dt.AsEnumerable()
                .Select(x => new get_lotstatus_detais()
                {
                    lotnumber           =  x.Field<string>("lotnumber"),
                    dateadded           =  x.Field<DateTime?>("dateadded")?.ToString() ?? "qweasdzxc",
                    status              =  x.Field<string>("status"),
                    Pnshi_Visual_DEKI   =  x.Field<string>("Pnshi_Visual_DEKI"),
                    Pnshi_Xray          =  x.Field<string>("Pnshi_Xray"),
                    Pnshi_SAT           =  x.Field<string>("Pnshi_SAT"),
                    Pnshi_DECAP         =  x.Field<string>("Pnshi_DECAP"),
                    OSNG_Visual_DEKI    =  x.Field<string>("OSNG_Visual_DEKI"),
                    OSNG_Xray           =  x.Field<string>("OSNG_Xray"),
                    OSNG_Sat            =  x.Field<string>("OSNG_Sat"),
                    OSNG_Decap          =  x.Field<string>("OSNG_Decap"),
                    FT_A1_Visual_Deki   =  x.Field<string>("FT_A1_Visual_Deki"),
                    FT_A1_SAT           =  x.Field<string>("FT_A1_SAT"),
                    FT_A1_DECAP         =  x.Field<string>("FT_A1_DECAP"),
                    FT_A2_Visual_Deki   =  x.Field<string>("FT_A2_Visual_Deki"),
                    FT_A2_SAT           =  x.Field<string>("FT_A2_SAT"),
                    FT_A2_DECAP         =  x.Field<string>("FT_A2_DECAP"),
                    FT_A3_Visual_Deki   =  x.Field<string>("FT_A3_Visual_Deki"),
                    FT_A3_SAT           =  x.Field<string>("FT_A3_SAT"),
                    FT_A3_DECAP         =  x.Field<string>("FT_A3_DECAP"),
                    FT_A4_Visual_Deki   =  x.Field<string>("FT_A4_Visual_Deki"),
                    FT_A4_SAT           =  x.Field<string>("FT_A4_SAT"),
                    FT_A4_DECAP         =  x.Field<string>("FT_A4_DECAP"),
                    FT_A5_Visual_Deki   =  x.Field<string>("FT_A5_Visual_Deki"),
                    FT_A5_SAT           =  x.Field<string>("FT_A5_SAT"),
                    FT_A5_DECAP         =  x.Field<string>("FT_A5_DECAP"),
                    TP_Visual_Deki      =  x.Field<string>("TP_Visual_Deki"),
                    TP_SAT              =  x.Field<string>("TP_SAT"),
                    TP_Visual_Deki1     =  x.Field<string>("TP_Visual_Deki1"),
                    TP_M_Visual_Deki    =  x.Field<string>("TP_M_Visual_Deki")
                }).ToList();
            return datas;
        }

        public class get_buttons_visibility
        {
            public string pnashing  { get; set; }  
            public string osng      { get; set; }
            public string fta1ng    { get; set; }
            public string fta2ng    { get; set; }
            public string fta3ng    { get; set; }
            public string fta4ng    { get; set; }
            public string fta5ng    { get; set; }
            public string tpng      { get; set; }
            public string tpng1     { get; set; }
            public string tpmng     { get; set; }
          
        }

        [WebMethod]
        public static List<get_buttons_visibility> get_buttons_vis(String lotnumber)
        {
            DataTable dt = new DataTable();
            try
            {
                string qry = "SELECT * FROM [QC_DB].[dbo].[MRACS_required_forms] WHERE lotnumber = @lotnumber";
                using (SqlCommand cmd = new SqlCommand(qry, con))
                {
                    cmd.Parameters.AddWithValue("@lotnumber", lotnumber ?? string.Empty);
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
            
           
            List<get_buttons_visibility> datas = new List<get_buttons_visibility>();

            datas = dt.AsEnumerable().Select(x => new get_buttons_visibility()
                {
                    pnashing    = x.Field<string>("pnashing"),
                    osng        = x.Field<string>("osng"),
                    fta1ng      = x.Field<string>("fta1ng"),
                    fta2ng      = x.Field<string>("fta2ng"),
                    fta3ng      = x.Field<string>("fta3ng"),
                    fta4ng      = x.Field<string>("fta4ng"),
                    fta5ng      = x.Field<string>("fta5ng"),
                    tpng        = x.Field<string>("tpng"),
                    tpng1       = x.Field<string>("tpng1"),
                    tpmng       = x.Field<string>("tpmng")
                    
                }).ToList();

            return datas;
        }

        public class get_flow
        {
            public string lotnumber  { get; set; }
            public string pnashing   { get; set; }   
            public string osng       { get; set; }   
            public string fta1ng     { get; set; }   
            public string fta2ng     { get; set; }   
            public string fta3ng     { get; set; }   
            public string fta4ng     { get; set; }   
            public string fta5ng     { get; set; }   
            public string tpng       { get; set; }   
            public string tpng1      { get; set; }   
            public string tpmng      { get; set; }
        }

        [WebMethod]
        public static List<get_flow> get_flow_func(String lotnumber)
        {
            DataTable dt = new DataTable();
            try
            {
                string qry = $"SELECT * FROM [QC_DB].[dbo].[MRACS_required_forms] WHERE lotnumber = '{lotnumber}'";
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
        
            if (dt.Rows.Count > 0)
            {
                
                List<get_flow> datas = new List<get_flow>();

                datas = dt.AsEnumerable()
                    .Select(x => new get_flow()
                    {
                        lotnumber   = x.Field<string>("lotnumber"),
                        pnashing    = x.Field<string>("pnashing"),
                        osng        = x.Field<string>("osng"),
                        fta1ng      = x.Field<string>("fta1ng"),
                        fta2ng      = x.Field<string>("fta2ng"),
                        fta3ng      = x.Field<string>("fta3ng"),
                        fta4ng      = x.Field<string>("fta4ng"),
                        fta5ng      = x.Field<string>("fta5ng"),
                        tpng        = x.Field<string>("tpng"),
                        tpng1       = x.Field<string>("tpng1"),
                        tpmng       = x.Field<string>("tpmng"),

                    }).ToList();

                return datas;
            }else
            {
                return  null;
            }
        }

    }
}
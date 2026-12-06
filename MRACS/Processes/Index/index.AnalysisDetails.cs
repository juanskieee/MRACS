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
        public class get_pinashi_detais
        {
            public string lotnumber         { get; set; }
            public string png_actqty        { get; set; }
            public string png_v_pn          { get; set; }
            public string png_v_n           { get; set; }
            public string png_xray_pn       { get; set; }
            public string png_xray_n        { get; set; }
            public string png_sat_pn        { get; set; }
            public string png_sat_n         { get; set; }
            public string png_decap_pn      { get; set; }
            public string png_decap_n       { get; set; }
            public string png_analysis_by   { get; set; }
            public string png_xray_insp     { get; set; }
            public string png_sat_insp      { get; set; }
            public string png_decap_insp    { get; set; }
            public string png_aucut         { get; set; }
            public string png_shori         { get; set; }
            public string png_wbnashi       { get; set; }
            public string png_pnashi        { get; set; }
            public string png_good          { get; set; }
            public string png_defect        { get; set; }
        }
        [WebMethod]
        public static List<get_pinashi_detais> get_pnashi_data(String lotnumber, String keepsample)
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
            List<get_pinashi_detais> datas = new List<get_pinashi_detais>();

            datas = dt.AsEnumerable()
                .Select(x => new get_pinashi_detais()
                {
                    png_actqty = (x.Field<int?>("deki_ks_qty") ?? null).ToString(),   //(x.field<int ? >("columnname") ?? 0)  ---> handle null para maging zero if null value yung na return
                    png_v_pn = (x.Field<int?>("deki_pn") ?? null).ToString(),
                    png_v_n = (x.Field<int?>("deki_n") ?? null).ToString(),
                    png_xray_pn = (x.Field<int?>("png_xray_pn") ?? null).ToString(),
                    png_xray_n = (x.Field<int?>("png_xray_n") ?? null).ToString(),
                    png_sat_pn = (x.Field<int?>("png_sat_pn") ?? null).ToString(),
                    png_sat_n = (x.Field<int?>("png_sat_n") ?? null).ToString(),
                    png_decap_pn = (x.Field<int?>("png_decap_pn") ?? null).ToString(),
                    png_decap_n = (x.Field<int?>("png_decap_n") ?? null).ToString(),
                    png_analysis_by = (x.Field<int?>("png_analysis_by") ?? null).ToString(),
                    lotnumber = x.Field<string>("lotnumber"),
                    png_xray_insp  = (x.Field<int?>("png_xray_insp") ?? null).ToString(),
                    png_sat_insp   = (x.Field<int?>("png_sat_insp") ?? null).ToString(),
                    png_decap_insp = (x.Field<int?>("png_decap_insp") ?? null).ToString(),
                    png_aucut =     x.Field<string>("png_aucut"),
                    png_shori =     x.Field<string>("png_shori"),
                    png_wbnashi =   x.Field<string>("png_wbnashi"),
                    png_pnashi =    x.Field<string>("png_pnashi"),
                    png_good =      x.Field<string>("png_good"),
                    png_defect =    x.Field<string>("png_defect"),

                }).ToList();

            return datas;

        }
        public class get_osng_detais
        {
           public string lotnumber      { get; set; }
           public string ong_actqty     { get; set; }
           public string ong_v_pn       { get; set; }
           public string ong_v_n        { get; set; }
           public string ong_xray_pn    { get; set; }
           public string ong_xray_n     { get; set; }
           public string ong_sat_pn     { get; set; }
           public string ong_sat_n      { get; set; }
           public string ong_decap_pn   { get; set; }
           public string ong_decap_n    { get; set; }
           public string ong_analysis_by{ get; set; }
           public string ong_xray_insp  { get; set; }
           public string ong_sat_insp   { get; set; }
           public string ong_decap_insp { get; set; }
           public string ong_aucut      { get; set; }
           public string ong_shori      { get; set; }
           public string ong_wbnashi    { get; set; }
           public string ong_pnashi     { get; set; }
           public string ong_good       { get; set; }
           public string ong_defect     { get; set; }
        }
        [WebMethod]
        public static List<get_osng_detais> get_ong_data(String lotnumber, String keepsample)
        {

            string qry = $"SELECT * FROM [QC_DB].[dbo].[MRACS_data] WHERE lotnumber = '{lotnumber}' AND deki_keepsampling='{keepsample}'";
            SqlCommand cmd = new SqlCommand(qry, con);
            con.Open();
            DataTable dt = new DataTable();
            SqlDataAdapter sa = new SqlDataAdapter(cmd);
            sa.Fill(dt);
            con.Close();
            List<get_osng_detais> datas = new List<get_osng_detais>();

            datas = dt.AsEnumerable()
                .Select(x => new get_osng_detais()
                {

                    ong_actqty      = (x.Field<int?>("deki_ks_qty") ?? null).ToString(),   //(x.field<int ? >("columnname") ?? 0)  ---> hanlde null para maging zero if null value yung nareturn
                    ong_v_pn        = (x.Field<int?>("deki_pn") ?? null).ToString(),
                    ong_v_n         = (x.Field<int?>("deki_n") ?? null).ToString(),
                    ong_xray_pn     = (x.Field<int?>("ong_xray_pn") ?? null).ToString(),
                    ong_xray_n      = (x.Field<int?>("ong_xray_n") ?? null).ToString(),
                    ong_sat_pn      = (x.Field<int?>("ong_sat_pn") ?? null).ToString(),
                    ong_sat_n       = (x.Field<int?>("ong_sat_n") ?? null).ToString(),
                    ong_decap_pn    = (x.Field<int?>("ong_decap_pn") ?? null).ToString(),
                    ong_decap_n     = (x.Field<int?>("ong_decap_n") ?? null).ToString(),
                    ong_analysis_by = (x.Field<int?>("ong_analysis_by") ?? null).ToString(),
                    lotnumber       = x.Field<string>("lotnumber"),
                    ong_xray_insp   = (x.Field<int?>("ong_xray_insp") ?? null).ToString(),
                    ong_sat_insp    = (x.Field<int?>("ong_sat_insp") ?? null).ToString(),
                    ong_decap_insp  = (x.Field<int?>("ong_decap_insp") ?? null).ToString(),
                    ong_aucut       = x.Field<string>("ong_aucut"),
                    ong_shori       = x.Field<string>("ong_shori"),
                    ong_wbnashi     = x.Field<string>("ong_wbnashi"),
                    ong_pnashi      = x.Field<string>("ong_pnashi"),
                    ong_good        = x.Field<string>("ong_good"),
                    ong_defect      = x.Field<string>("ong_defect"),

                }).ToList();

            return datas;
            // Removed 2292 Random number By 13999

        }
        public class get_fa_a1_detais
        {
           public string lotnumber          { get; set; }
           public string ft_a1_actqty       { get; set; }
           public string ft_a1_v_pn         { get; set; }
           public string ft_a1_v_n          { get; set; }
           public string ft_a1_sat_pn       { get; set; }
           public string ft_a1_sat_n        { get; set; }
           public string ft_a1_decap_pn     { get; set; }
           public string ft_a1_decap_n      { get; set; }
           public string ft_a1_analysis_by  { get; set; }
           public string ft_a1_xray_insp    { get; set; }
           public string ft_a1_sat_insp     { get; set; }
           public string ft_a1_decap_insp   { get; set; }
           public string ft_a1_aucut        { get; set; }
           public string ft_a1_shori        { get; set; }
           public string ft_a1_wbnashi      { get; set; }
           public string ft_a1_pnashi       { get; set; }
           public string ft_a1_good         { get; set; }
           public string ft_a1_defect       { get; set; }
        }
        [WebMethod]
        public static List<get_fa_a1_detais> get_ft_a1_data(String lotnumber, String keepsample)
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
            List<get_fa_a1_detais> datas = new List<get_fa_a1_detais>();

            datas = dt.AsEnumerable()
                .Select(x => new get_fa_a1_detais()
                {
                    //(x.field<int ? >("columnname") ?? 0)  ---> hanlde null para maging zero if null value yung nareturn
                    ft_a1_actqty        = (x.Field<int?>("deki_ks_qty") ?? null).ToString(),
                    ft_a1_v_pn          = (x.Field<int?>("deki_pn") ?? null).ToString(),
                    ft_a1_v_n           = (x.Field<int?>("deki_n") ?? null).ToString(),
                    ft_a1_sat_pn        = (x.Field<int?>("ft_a1_sat_pn") ?? null).ToString(),
                    ft_a1_sat_n         = (x.Field<int?>("ft_a1_sat_n") ?? null).ToString(),
                    ft_a1_decap_pn      = (x.Field<int?>("ft_a1_decap_pn") ?? null).ToString(),
                    ft_a1_decap_n       = (x.Field<int?>("ft_a1_decap_n") ?? null).ToString(),
                    ft_a1_analysis_by   = (x.Field<int?>("ft_a1_analysis_by") ?? null).ToString(),
                    lotnumber           = x.Field<string>("lotnumber"),
                    ft_a1_xray_insp     = (x.Field<int?>("ft_a1_xray_insp") ?? null).ToString(),
                    ft_a1_sat_insp      = (x.Field<int?>("ft_a1_sat_insp") ?? null).ToString(),
                    ft_a1_decap_insp    = (x.Field<int?>("ft_a1_decap_insp") ?? null).ToString(),
                    ft_a1_aucut         = x.Field<string>("ft_a1_aucut"),
                    ft_a1_shori         = x.Field<string>("ft_a1_shori"),
                    ft_a1_wbnashi       = x.Field<string>("ft_a1_wbnashi"),
                    ft_a1_pnashi        = x.Field<string>("ft_a1_pnashi"),
                    ft_a1_good          = x.Field<string>("ft_a1_good"),
                    ft_a1_defect        = x.Field<string>("ft_a1_defect"),

                }).ToList();

            return datas;
            // Removed 2292 Random number by 13999
        }
        public class get_ft_a2_detais
        {
           public string lotnumber          { get; set; }
           public string ft_a2_actqty       { get; set; }
           public string ft_a2_v_pn         { get; set; }
           public string ft_a2_v_n          { get; set; }
           public string ft_a2_sat_pn       { get; set; }
           public string ft_a2_sat_n        { get; set; }
           public string ft_a2_decap_pn     { get; set; }
           public string ft_a2_decap_n      { get; set; }
           public string ft_a2_analysis_by  { get; set; }
           public string ft_a2_xray_insp    { get; set; }
           public string ft_a2_sat_insp     { get; set; }
           public string ft_a2_decap_insp   { get; set; }
           public string ft_a2_aucut        { get; set; }
           public string ft_a2_shori        { get; set; }
           public string ft_a2_wbnashi      { get; set; }
           public string ft_a2_pnashi       { get; set; }
           public string ft_a2_good         { get; set; }
           public string ft_a2_defect       { get; set; }
        }
        [WebMethod]
        public static List<get_ft_a2_detais> get_ft_a2_data(String lotnumber, String keepsample)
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
            List<get_ft_a2_detais> datas = new List<get_ft_a2_detais>();

            datas = dt.AsEnumerable()
                .Select(x => new get_ft_a2_detais()
                {

                    ft_a2_actqty        = (x.Field<int?>("deki_ks_qty") ?? null).ToString(),   //(x.field<int ? >("columnname") ?? 0)  ---> hanlde null para maging zero if null value yung nareturn
                    ft_a2_v_pn          = (x.Field<int?>("deki_pn") ?? null).ToString(),
                    ft_a2_v_n           = (x.Field<int?>("deki_n") ?? null).ToString(),
                    ft_a2_sat_pn        = (x.Field<int?>("ft_a2_sat_pn") ?? null).ToString(),
                    ft_a2_sat_n         = (x.Field<int?>("ft_a2_sat_n") ?? null).ToString(),
                    ft_a2_decap_pn      = (x.Field<int?>("ft_a2_decap_pn") ?? null).ToString(),
                    ft_a2_decap_n       = (x.Field<int?>("ft_a2_decap_n") ?? null).ToString(),
                    ft_a2_analysis_by   = (x.Field<int?>("ft_a2_analysis_by") ?? null).ToString(),
                    lotnumber           = x.Field<string>("lotnumber"),
                    ft_a2_xray_insp     = (x.Field<int?>("ft_a2_xray_insp") ?? null).ToString(),
                    ft_a2_sat_insp      = (x.Field<int?>("ft_a2_sat_insp") ?? null).ToString(),
                    ft_a2_decap_insp    = (x.Field<int?>("ft_a2_decap_insp") ?? null).ToString(),
                    ft_a2_aucut         = x.Field<string>("ft_a2_aucut"),
                    ft_a2_shori         = x.Field<string>("ft_a2_shori"),
                    ft_a2_wbnashi       = x.Field<string>("ft_a2_wbnashi"),
                    ft_a2_pnashi        = x.Field<string>("ft_a2_pnashi"),
                    ft_a2_good          = x.Field<string>("ft_a2_good"),
                    ft_a2_defect        = x.Field<string>("ft_a2_defect"),

                }).ToList();

            return datas;

        }
        public class get_ft_a3_detais
        {
            public string lotnumber         { get; set; }
            public string ft_a3_actqty      { get; set; }
            public string ft_a3_v_pn        { get; set; }
            public string ft_a3_v_n         { get; set; }
            public string ft_a3_sat_pn      { get; set; }
            public string ft_a3_sat_n       { get; set; }
            public string ft_a3_decap_pn    { get; set; }
            public string ft_a3_decap_n     { get; set; }
            public string ft_a3_analysis_by { get; set; }
            public string ft_a3_xray_insp   { get; set; }
            public string ft_a3_sat_insp    { get; set; }
            public string ft_a3_decap_insp  { get; set; }
            public string ft_a3_aucut       { get; set; }
            public string ft_a3_shori       { get; set; }
            public string ft_a3_wbnashi     { get; set; }
            public string ft_a3_pnashi      { get; set; }
            public string ft_a3_good        { get; set; }
            public string ft_a3_defect      { get; set; }
        }
        [WebMethod]
        public static List<get_ft_a3_detais> get_ft_a3_data(String lotnumber, String keepsample)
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
            List<get_ft_a3_detais> datas = new List<get_ft_a3_detais>();

            datas = dt.AsEnumerable()
                .Select(x => new get_ft_a3_detais()
                {

                    ft_a3_actqty        = (x.Field<int?>("deki_ks_qty") ?? null).ToString(),   //(x.field<int ? >("columnname") ?? 0)  ---> hanlde null para maging zero if null value yung nareturn
                    ft_a3_v_pn          = (x.Field<int?>("deki_pn") ?? null).ToString(),
                    ft_a3_v_n           = (x.Field<int?>("deki_n") ?? null).ToString(),
                    ft_a3_sat_pn        = (x.Field<int?>("ft_a3_sat_pn") ?? null).ToString(),
                    ft_a3_sat_n         = (x.Field<int?>("ft_a3_sat_n") ?? null).ToString(),
                    ft_a3_decap_pn      = (x.Field<int?>("ft_a3_decap_pn") ?? null).ToString(),
                    ft_a3_decap_n       = (x.Field<int?>("ft_a3_decap_n") ?? null).ToString(),
                    ft_a3_analysis_by   = (x.Field<int?>("ft_a3_analysis_by") ?? null).ToString(),
                    lotnumber           = x.Field<string>("lotnumber"),
                    ft_a3_xray_insp     = (x.Field<int?>("ft_a3_xray_insp") ?? null).ToString(),
                    ft_a3_sat_insp      = (x.Field<int?>("ft_a3_sat_insp") ?? null).ToString(),
                    ft_a3_decap_insp    = (x.Field<int?>("ft_a3_decap_insp") ?? null).ToString(),
                    ft_a3_aucut         = x.Field<string>("ft_a3_aucut"),
                    ft_a3_shori         = x.Field<string>("ft_a3_shori"),
                    ft_a3_wbnashi       = x.Field<string>("ft_a3_wbnashi"),
                    ft_a3_pnashi        = x.Field<string>("ft_a3_pnashi"),
                    ft_a3_good          = x.Field<string>("ft_a3_good"),
                    ft_a3_defect        = x.Field<string>("ft_a3_defect"),

                }).ToList();

            return datas;

        }
        public class get_ft_a4_detais
        {
            public string lotnumber         { get; set; }
            public string ft_a4_actqty      { get; set; }
            public string ft_a4_v_pn        { get; set; }
            public string ft_a4_v_n         { get; set; }
            public string ft_a4_sat_pn      { get; set; }
            public string ft_a4_sat_n       { get; set; }
            public string ft_a4_decap_pn    { get; set; }
            public string ft_a4_decap_n     { get; set; }
            public string ft_a4_analysis_by { get; set; }
            public string ft_a4_xray_insp   { get; set; }
            public string ft_a4_sat_insp    { get; set; }
            public string ft_a4_decap_insp  { get; set; }
            public string ft_a4_aucut       { get; set; }
            public string ft_a4_shori       { get; set; }
            public string ft_a4_wbnashi     { get; set; }
            public string ft_a4_pnashi      { get; set; }
            public string ft_a4_good        { get; set; }
            public string ft_a4_defect      { get; set; }
        }
        [WebMethod]
        public static List<get_ft_a4_detais> get_ft_a4_data(String lotnumber, String keepsample)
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
            List<get_ft_a4_detais> datas = new List<get_ft_a4_detais>();

            datas = dt.AsEnumerable().Select(x => new get_ft_a4_detais()
                {
                    ft_a4_actqty        = (x.Field<int?>("deki_ks_qty") ?? null).ToString(),   //(x.field<int ? >("columnname") ?? 0)  ---> hanlde null para maging zero if null value yung nareturn
                    ft_a4_v_pn          = (x.Field<int?>("deki_pn") ?? null).ToString(),
                    ft_a4_v_n           = (x.Field<int?>("deki_n") ?? null).ToString(),
                    ft_a4_sat_pn        = (x.Field<int?>("ft_a4_sat_pn") ?? null).ToString(),
                    ft_a4_sat_n         = (x.Field<int?>("ft_a4_sat_n") ?? null).ToString(),
                    ft_a4_decap_pn      = (x.Field<int?>("ft_a4_decap_pn") ?? null).ToString(),
                    ft_a4_decap_n       = (x.Field<int?>("ft_a4_decap_n") ?? null).ToString(),
                    ft_a4_analysis_by   = (x.Field<int?>("ft_a4_analysis_by") ?? null).ToString(),
                    lotnumber           = x.Field<string>("lotnumber"),
                    ft_a4_xray_insp     = (x.Field<int?>("ft_a4_xray_insp") ?? null).ToString(),
                    ft_a4_sat_insp      = (x.Field<int?>("ft_a4_sat_insp") ?? null).ToString(),
                    ft_a4_decap_insp    = (x.Field<int?>("ft_a4_decap_insp") ?? null).ToString(),
                    ft_a4_aucut         = x.Field<string>("ft_a4_aucut"),
                    ft_a4_shori         = x.Field<string>("ft_a4_shori"),
                    ft_a4_wbnashi       = x.Field<string>("ft_a4_wbnashi"),
                    ft_a4_pnashi        = x.Field<string>("ft_a4_pnashi"),
                    ft_a4_good          = x.Field<string>("ft_a4_good"),
                    ft_a4_defect        = x.Field<string>("ft_a4_defect"),
                }).ToList();
            return datas;
        }
        public class get_ft_a5_detais
        {
            public string lotnumber         { get; set; }
            public string ft_a5_actqty      { get; set; }
            public string ft_a5_v_pn        { get; set; }
            public string ft_a5_v_n         { get; set; }
            public string ft_a5_sat_pn      { get; set; }
            public string ft_a5_sat_n       { get; set; }
            public string ft_a5_decap_pn    { get; set; }
            public string ft_a5_decap_n     { get; set; }
            public string ft_a5_analysis_by { get; set; }
            public string ft_a5_xray_insp   { get; set; }
            public string ft_a5_sat_insp    { get; set; }
            public string ft_a5_decap_insp  { get; set; }
            public string ft_a5_aucut       { get; set; }
            public string ft_a5_shori       { get; set; }
            public string ft_a5_wbnashi     { get; set; }
            public string ft_a5_pnashi      { get; set; }
            public string ft_a5_good        { get; set; }
            public string ft_a5_defect      { get; set; }
        }
        [WebMethod]
        public static List<get_ft_a5_detais> get_ft_a5_data(String lotnumber, String keepsample)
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
            List<get_ft_a5_detais> datas = new List<get_ft_a5_detais>();

            datas = dt.AsEnumerable().Select(x => new get_ft_a5_detais()
                {
                    ft_a5_actqty        = (x.Field<int?>("deki_ks_qty") ?? null).ToString(),   //(x.field<int ? >("columnname") ?? 0)  ---> hanlde null para maging zero if null value yung nareturn
                    ft_a5_v_pn          = (x.Field<int?>("deki_pn") ?? null).ToString(),
                    ft_a5_v_n           = (x.Field<int?>("deki_n") ?? null).ToString(),
                    ft_a5_sat_pn        = (x.Field<int?>("ft_a5_sat_pn") ?? null).ToString(),
                    ft_a5_sat_n         = (x.Field<int?>("ft_a5_sat_n") ?? null).ToString(),
                    ft_a5_decap_pn      = (x.Field<int?>("ft_a5_decap_pn") ?? null).ToString(),
                    ft_a5_decap_n       = (x.Field<int?>("ft_a5_decap_n") ?? null).ToString(),
                    ft_a5_analysis_by   = (x.Field<int?>("ft_a5_analysis_by") ?? null).ToString(),
                    lotnumber           = x.Field<string>("lotnumber"),
                    ft_a5_xray_insp     = (x.Field<int?>("ft_a5_xray_insp") ?? null).ToString(),
                    ft_a5_sat_insp      = (x.Field<int?>("ft_a5_sat_insp") ?? null).ToString(),
                    ft_a5_decap_insp    = (x.Field<int?>("ft_a5_decap_insp") ?? null).ToString(),
                    ft_a5_aucut         = x.Field<string>("ft_a5_aucut"),
                    ft_a5_shori         = x.Field<string>("ft_a5_shori"),
                    ft_a5_wbnashi       = x.Field<string>("ft_a5_wbnashi"),
                    ft_a5_pnashi        = x.Field<string>("ft_a5_pnashi"),
                    ft_a5_good          = x.Field<string>("ft_a5_good"),
                    ft_a5_defect        = x.Field<string>("ft_a5_defect"),
                }).ToList();
            return datas;
        }
        public class get_tp_detais
        {
            public string lotnumber     { get; set; }
            public string tp_actqty     { get; set; }
            public string tp_v_pn       { get; set; }
            public string tp_v_n        { get; set; }
            public string tp_sat_pn     { get; set; }
            public string tp_sat_n      { get; set; }
            public string tp_xray_insp  { get; set; }
            public string tp_sat_insp   { get; set; }
            public string tp_decap_insp { get; set; }
            public string tp_aucut      { get; set; }
            public string tp_shori      { get; set; }
            public string tp_wbnashi    { get; set; }
            public string tp_pnashi     { get; set; }
            public string tp_good       { get; set; }
            public string tp_defect     { get; set; }

        }
        [WebMethod]
        public static List<get_tp_detais> get_tp_data(String lotnumber, String keepsample)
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
            List<get_tp_detais> datas = new List<get_tp_detais>();

            datas = dt.AsEnumerable().Select(x => new get_tp_detais()
                {
                    tp_actqty       = (x.Field<int?>("deki_ks_qty") ?? null).ToString(),   //(x.field<int ? >("columnname") ?? 0)  ---> hanlde null para maging zero if null value yung nareturn
                    tp_v_pn         = (x.Field<int?>("deki_pn") ?? null).ToString(),
                    tp_v_n          = (x.Field<int?>("deki_n") ?? null).ToString(),
                    tp_sat_pn       = (x.Field<int?>("tp_sat_pn") ?? null).ToString(),
                    tp_sat_n        = (x.Field<int?>("tp_sat_n") ?? null).ToString(),
                    lotnumber       = x.Field<string>("lotnumber"),
                    tp_xray_insp    = (x.Field<int?>("tp_xray_insp") ?? null).ToString(),
                    tp_sat_insp     = (x.Field<int?>("tp_sat_insp") ?? null).ToString(),
                    tp_decap_insp   = (x.Field<int?>("tp_decap_insp") ?? null).ToString(),
                    tp_aucut        = x.Field<string>("tp_aucut"),
                    tp_shori        = x.Field<string>("tp_shori"),
                    tp_wbnashi      = x.Field<string>("tp_wbnashi"),
                    tp_pnashi       = x.Field<string>("tp_pnashi"),
                    tp_good         = x.Field<string>("tp_good"),
                    tp_defect       = x.Field<string>("tp_defect"),
                }).ToList();
            return datas;
        }
        public class get_tp1_detais
        {
            public string lotnumber     { get; set; }
            public string tp_actqty1    { get; set; }
            public string tp_v_pn1      { get; set; }
            public string tp_v_n1       { get; set; }
            public string tp_xray_insp1 { get; set; }
            public string tp_sat_insp1  { get; set; }
            public string tp_decap_insp1{ get; set; }
            public string tp_aucut1     { get; set; }
            public string tp_shori1     { get; set; }
            public string tp_wbnashi1   { get; set; }
            public string tp_pnashi1    { get; set; }
            public string tp_good1      { get; set; }
            public string tp_defect1    { get; set; }

        }
        [WebMethod]
        public static List<get_tp1_detais> get_tp1_data(String lotnumber, String keepsample)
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
            List<get_tp1_detais> datas = new List<get_tp1_detais>();

            datas = dt.AsEnumerable()
                .Select(x => new get_tp1_detais()
                {
                    tp_actqty1      = (x.Field<int?>("deki_ks_qty") ?? null).ToString(),   //(x.field<int ? >("columnname") ?? 0)  ---> hanlde null para maging zero if null value yung nareturn
                    tp_v_pn1        = (x.Field<int?>("deki_pn") ?? null).ToString(),
                    tp_v_n1         = (x.Field<int?>("deki_n") ?? null).ToString(),
                    lotnumber       = x.Field<string>("lotnumber"),
                    tp_xray_insp1   = (x.Field<int?>("tp_xray_insp1") ?? null).ToString(),
                    tp_sat_insp1    = (x.Field<int?>("tp_sat_insp1") ?? null).ToString(),
                    tp_decap_insp1  = (x.Field<int?>("tp_decap_insp1") ?? null).ToString(),
                    tp_aucut1       = x.Field<string>("tp_aucut1"),
                    tp_shori1       = x.Field<string>("tp_shori1"),
                    tp_wbnashi1     = x.Field<string>("tp_wbnashi1"),
                    tp_pnashi1      = x.Field<string>("tp_pnashi1"),
                    tp_good1        = x.Field<string>("tp_good1"),
                    tp_defect1      = x.Field<string>("tp_defect1"),
                }).ToList();
            return datas;

        }
        public class get_tpm_detais
        {
            public string lotnumber         { get; set; }
            public string tpm_actqty        { get; set; }   
            public string tpm_v_pn          { get; set; }
            public string tpm_v_n           { get; set; }
            public string  tpm_xray_insp    { get; set; }
            public string  tpm_sat_insp     { get; set; }
            public string  tpm_decap_insp   { get; set; }
            public string  tpm_aucut        { get; set; }
            public string  tpm_shori        { get; set; }
            public string  tpm_wbnashi      { get; set; }
            public string  tpm_pnashi       { get; set; }
            public string  tpm_good         { get; set; }
            public string  tpm_defect       { get; set; }

        }
        [WebMethod]
        public static List<get_tpm_detais> get_tpm_data(String lotnumber, String keepsample)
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
            List<get_tpm_detais> datas = new List<get_tpm_detais>();

            datas = dt.AsEnumerable()
                .Select(x => new get_tpm_detais()
                {
                    tpm_actqty      = (x.Field<int?>("deki_ks_qty") ?? null).ToString(),
                    tpm_v_pn        = (x.Field<int?>("tp_m_v_pn") ?? null).ToString(),
                    tpm_v_n         = (x.Field<int?>("tp_m_v_n") ?? null).ToString(),
                    lotnumber       = x.Field<string>("lotnumber"),
                    tpm_xray_insp   = (x.Field<int?>("tp_m_xray_insp") ?? null).ToString(),
                    tpm_sat_insp    = (x.Field<int?>("tp_m_sat_insp") ?? null).ToString(),
                    tpm_decap_insp  = (x.Field<int?>("tp_m_decap_insp") ?? null).ToString(),
                    tpm_aucut       = x.Field<string>("tp_m_aucut"),
                    tpm_shori       = x.Field<string>("tp_m_shori"),
                    tpm_wbnashi     = x.Field<string>("tp_m_wbnashi"),
                    tpm_pnashi      = x.Field<string>("tp_m_pnashi"),
                    tpm_good        = x.Field<string>("tp_m_good"),
                    tpm_defect      = x.Field<string>("tp_m_defect"),
                }).ToList();
            return datas;
        }
    }
}
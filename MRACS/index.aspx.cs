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
    [ScriptService]
    public partial class index : System.Web.UI.Page
    {
        public static SqlConnection con = new SqlConnection(Properties.Settings.Default.connectionstring);
        public string loggeduser;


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

        public class edit_qty_class
        {
            public string qty { get; set; }
        }

        [WebMethod]
        public static List<edit_qty_class> edit_qty_func(string lotnumber, string keepsample, string status)
        {
            DataTable dt = new DataTable();
            try
            {
                string qry = @"SELECT [qty]
                               FROM [QC_DB].[dbo].[MRACS_data]
                               WHERE lotnumber = @lotnumber
                                 AND deki_keepsampling = @keepsample
                                 AND status = @status";
                using (SqlCommand cmd = new SqlCommand(qry, con))
                {
                    cmd.Parameters.AddWithValue("@lotnumber", lotnumber ?? string.Empty);
                    cmd.Parameters.AddWithValue("@keepsample", keepsample ?? string.Empty);
                    cmd.Parameters.AddWithValue("@status", status ?? string.Empty);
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
            
              List<edit_qty_class> datas = new List<edit_qty_class>();

            datas = dt.AsEnumerable().Select(x => new edit_qty_class()
                {
                    qty = (x.Field<int?>("qty")?? null).ToString()
                }).ToList();

            return datas;
        }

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

        [WebMethod]
        public static string addlot(
            string feedback                 ,
            string fta1_checkbox_t          ,
            string fta2_checkbox_t          ,
            string fta3_checkbox_t          ,
            string fta4_checkbox_t          ,
            string fta5_checkbox_t          ,
            string lotType                  ,
            string os_checkbox_t            ,
            string p_checkbox_t             ,
            string tp_checkbox_t            ,
            string tp_checkbox_t1           ,
            string tp_m_checkbox_t          ,
            string txt_deki_cavity          ,
            string txt_deki_defect          ,
            string txt_deki_defect_details  ,
            string txt_deki_feedback        ,
            string txt_deki_feedbackprocess ,
            string txt_deki_floor           ,
            string txt_deki_inspector       ,
            string txt_deki_issued          ,
            string txt_deki_keepsample      ,
            string txt_deki_ks_qty          ,
            string txt_deki_n               ,
            string txt_deki_pn              ,
            string txt_deki_rankmode        ,
            string txt_deki_remarks         ,
            string txt_deki_process         ,
            string txt_deki_location        ,
            string txt_deki_defect_type     ,
            string txt_deki_tr              ,
            string txt_device               ,
            string txt_lotno                ,
            string txt_lotslipqr            ,
            string txt_pkg                  ,
            string txt_proccesedby          ,
            string txt_status)
        {                                                                                                                                                              
            string result = "";                                                                                                                                         
                                                                                                                                                                        
            try                                                                                                                                                         
            {                                                                                                                                                           
                // Check if lotno already exists                                                                                                                        
                string checkQuery = $"SELECT COUNT(*) FROM [QC_DB].[dbo].[MRACS_data] WHERE lotnumber = '{txt_lotno}' AND deki_keepsampling='{txt_deki_keepsample}'";                                                 
                using (SqlCommand checkCmd = new SqlCommand(checkQuery, con))                                                                                           
                {
                    con.Open();
                    int count = (int)checkCmd.ExecuteScalar();
                    if (count > 0)
                    {
                        result = "Exists";
                    }
                    else
                    {

                        string txt_feedback_yn;
                      if (feedback == "1")
                      {
                          txt_feedback_yn = "NO";
                      }
                      else
                      {
                          txt_feedback_yn = "YES";
                      }
                        string txt_lot_type;
                       
                        if (lotType == "1")
                        {
                            txt_lot_type = "NORMAL";
                        }
                        else
                        {
                            txt_lot_type = "MRANK";
                        }

                        DateTime dt = DateTime.Now;
                        // Insert lot if it doesn't exist :>
                        string qry_lotinfo = "[dbo].[sp_INSERT_LOT_MRACS]";

                        using (SqlCommand qry_lotinfo_cmd = new SqlCommand(qry_lotinfo, con))
                        {
                            qry_lotinfo_cmd.CommandType = CommandType.StoredProcedure;
                            qry_lotinfo_cmd.Parameters.AddWithValue("@status", "OS NG");
                            qry_lotinfo_cmd.Parameters.AddWithValue("@qrdata", txt_lotslipqr); 
                            qry_lotinfo_cmd.Parameters.AddWithValue("@pkg", txt_pkg);
                            qry_lotinfo_cmd.Parameters.AddWithValue("@device", txt_device);
                            qry_lotinfo_cmd.Parameters.AddWithValue("@lotnumber", txt_lotno);
                            qry_lotinfo_cmd.Parameters.AddWithValue("@dateadded", dt.ToString("yyyy/MM/dd HH:mm:ss"));
                            qry_lotinfo_cmd.Parameters.AddWithValue("@proceedby", Convert.ToInt32(txt_proccesedby));
                            qry_lotinfo_cmd.Parameters.AddWithValue("@lot_type", txt_lot_type);
                            qry_lotinfo_cmd.Parameters.AddWithValue("@deki_keepsampling", txt_deki_keepsample);
                            qry_lotinfo_cmd.Parameters.AddWithValue("@deki_ks_qty", Convert.ToInt32(txt_deki_ks_qty));
                            qry_lotinfo_cmd.Parameters.AddWithValue("@deki_inspector", Convert.ToInt32(txt_deki_inspector));
                            qry_lotinfo_cmd.Parameters.AddWithValue("@deki_fb_process",txt_deki_feedbackprocess);
                            qry_lotinfo_cmd.Parameters.AddWithValue("@deki_defect",txt_deki_defect);
                            qry_lotinfo_cmd.Parameters.AddWithValue("@deki_defect_details",txt_deki_defect_details);
                            qry_lotinfo_cmd.Parameters.AddWithValue("@deki_remarks",txt_deki_remarks);
                            qry_lotinfo_cmd.Parameters.AddWithValue("@deki_rankmode",txt_deki_rankmode);
                            qry_lotinfo_cmd.Parameters.AddWithValue("@deki_recordedby", Convert.ToInt32(txt_proccesedby));
                            qry_lotinfo_cmd.Parameters.AddWithValue("@deki_time_recorded", dt.ToString("yyyy/MM/dd HH:mm:ss"));
                            qry_lotinfo_cmd.Parameters.AddWithValue("@deki_fb", txt_deki_feedback);
                            qry_lotinfo_cmd.Parameters.AddWithValue("@deki_issued",txt_deki_issued);
                            qry_lotinfo_cmd.Parameters.AddWithValue("@deki_trs", txt_deki_tr);
                            qry_lotinfo_cmd.Parameters.AddWithValue("@deki_cavity", txt_deki_cavity);
                            qry_lotinfo_cmd.Parameters.AddWithValue("@deki_feedback_yn", txt_feedback_yn);
                            qry_lotinfo_cmd.Parameters.AddWithValue("@deki_floor", txt_deki_floor);
                            qry_lotinfo_cmd.Parameters.AddWithValue("@deki_pn",Convert.ToInt32(txt_deki_pn));
                            qry_lotinfo_cmd.Parameters.AddWithValue("@deki_n", Convert.ToInt32(txt_deki_n));
                            qry_lotinfo_cmd.Parameters.AddWithValue("@deki_process", txt_deki_process);
                            qry_lotinfo_cmd.Parameters.AddWithValue("@deki_defect_type", txt_deki_defect_type);
                            qry_lotinfo_cmd.Parameters.AddWithValue("@deki_location", txt_deki_location);

                            //qry_lotinfo_cmd.Parameters.AddWithValue("@qty", 0);

                            qry_lotinfo_cmd.ExecuteNonQuery();

                        }

                        //@lotnumber
                        //@pnashing
                        //@osng 
                        //@fta1ng 
                        //@fta2ng 
                        //@fta3ng 
                        //@fta4ng 
                        //@fta5ng 
                        //@tpng 
                        //@tpmng 
                        string qry_req_forms_str = "[dbo].[sp_INSERT_REQUIRED_FORMS_MRACS]";

                        using (SqlCommand qry_req_forms = new SqlCommand(qry_req_forms_str, con))
                        {
                            qry_req_forms.CommandType = CommandType.StoredProcedure;

                            qry_req_forms.Parameters.AddWithValue("@lotnumber", txt_lotno);
                            qry_req_forms.Parameters.AddWithValue("@pnashing", p_checkbox_t);
                            qry_req_forms.Parameters.AddWithValue("@osng",os_checkbox_t);
                            qry_req_forms.Parameters.AddWithValue("@fta1ng", fta1_checkbox_t);
                            qry_req_forms.Parameters.AddWithValue("@fta2ng", fta2_checkbox_t);
                            qry_req_forms.Parameters.AddWithValue("@fta3ng", fta3_checkbox_t);
                            qry_req_forms.Parameters.AddWithValue("@fta4ng", fta4_checkbox_t);
                            qry_req_forms.Parameters.AddWithValue("@fta5ng", fta5_checkbox_t);
                            qry_req_forms.Parameters.AddWithValue("@tpng",tp_checkbox_t);
                            qry_req_forms.Parameters.AddWithValue("@tpng1", tp_checkbox_t1);
                            qry_req_forms.Parameters.AddWithValue("@tpmng",tp_m_checkbox_t);
                            qry_req_forms.ExecuteNonQuery();
                        }

                        result = "NoExists";

                    }
                }
            }
            catch (Exception ex)
            {
                // Handle exceptions or log errors
                result = "Error: " + ex.Message;
            }
            finally
            {
                con.Close();
            }

            return result;
        }

        [WebMethod]
        public static string update_addlot_func(
            string feedback,
            string fta1_checkbox_t,
            string fta2_checkbox_t,
            string fta3_checkbox_t,
            string fta4_checkbox_t,
            string fta5_checkbox_t,
            string lotType,
            string txt_deki_keepsample_from_db,
            string os_checkbox_t,
            string p_checkbox_t,
            string tp_checkbox_t,
            string tp_checkbox_t1,
            string tp_m_checkbox_t,
            string txt_deki_cavity,
            string txt_deki_defect,
            string txt_deki_defect_details,
            string txt_deki_feedback,
            string txt_deki_feedbackprocess,
            string txt_deki_floor,
            string txt_deki_inspector,
            string txt_deki_issued,
            string txt_deki_keepsample,
            string txt_deki_ks_qty,
            string txt_deki_n,
            string txt_deki_pn,
            string txt_deki_rankmode,
            string txt_deki_remarks,
            string txt_deki_process,
            string txt_deki_location,
            string txt_deki_defect_type,
            string txt_deki_tr,
            string txt_device,
            string txt_lotno,
            string txt_lotslipqr,
            string txt_pkg,
            string txt_proccesedby,
            string txt_status)
        {
            string result = "";

            try
            {
                // Check if lotno already exists                                                                                                                        
                string checkQuery = $"SELECT COUNT(*) FROM [QC_DB].[dbo].[MRACS_data] WHERE lotnumber = '{txt_lotno}' AND deki_keepsampling='{txt_deki_keepsample_from_db}'";
                using (SqlCommand checkCmd = new SqlCommand(checkQuery, con))
                {
                    con.Open();
                    int count = (int)checkCmd.ExecuteScalar();
                    if (count > 0)
                    {
                        string txt_feedback_yn;
                        if (feedback == "1")
                        {
                            txt_feedback_yn = "NO";
                        }
                        else
                        {
                            txt_feedback_yn = "YES";
                        }
                        string txt_lot_type;

                        if (lotType == "1")
                        {
                            txt_lot_type = "NORMAL";
                        }
                        else
                        {
                            txt_lot_type = "MRANK";
                        }

                        DateTime dt = DateTime.Now;
                        // Insert lot if it doesn't exist :>
                        string qry_lotinfo = "[dbo].[sp_UPDATE_LOT_MRACS]";

                        using (SqlCommand qry_lotinfo_cmd = new SqlCommand(qry_lotinfo, con))
                        {
                            qry_lotinfo_cmd.CommandType = CommandType.StoredProcedure;
                            qry_lotinfo_cmd.Parameters.AddWithValue("@status", "OS NG");
                            qry_lotinfo_cmd.Parameters.AddWithValue("@qrdata", txt_lotslipqr);
                            qry_lotinfo_cmd.Parameters.AddWithValue("@pkg", txt_pkg);
                            qry_lotinfo_cmd.Parameters.AddWithValue("@device", txt_device);
                            qry_lotinfo_cmd.Parameters.AddWithValue("@lotnumber", txt_lotno);
                            //qry_lotinfo_cmd.Parameters.AddWithValue("@dateadded", dt.ToString("yyyy/MM/dd HH:mm:ss"));
                            //qry_lotinfo_cmd.Parameters.AddWithValue("@proceedby", Convert.ToInt32(txt_proccesedby));
                            qry_lotinfo_cmd.Parameters.AddWithValue("@lot_type", txt_lot_type);
                            qry_lotinfo_cmd.Parameters.AddWithValue("@deki_keepsampling", txt_deki_keepsample);
                            qry_lotinfo_cmd.Parameters.AddWithValue("@txt_deki_keepsample_from_db", txt_deki_keepsample_from_db);
                            qry_lotinfo_cmd.Parameters.AddWithValue("@deki_ks_qty", Convert.ToInt32(txt_deki_ks_qty));
                            qry_lotinfo_cmd.Parameters.AddWithValue("@deki_inspector", Convert.ToInt32(txt_deki_inspector));
                            qry_lotinfo_cmd.Parameters.AddWithValue("@deki_fb_process", txt_deki_feedbackprocess);
                            qry_lotinfo_cmd.Parameters.AddWithValue("@deki_defect", txt_deki_defect);
                            qry_lotinfo_cmd.Parameters.AddWithValue("@deki_defect_details", txt_deki_defect_details);
                            qry_lotinfo_cmd.Parameters.AddWithValue("@deki_remarks", txt_deki_remarks);
                            qry_lotinfo_cmd.Parameters.AddWithValue("@deki_rankmode", txt_deki_rankmode);
                            qry_lotinfo_cmd.Parameters.AddWithValue("@deki_recordedby", Convert.ToInt32(txt_proccesedby));
                            qry_lotinfo_cmd.Parameters.AddWithValue("@deki_time_recorded", dt.ToString("yyyy/MM/dd HH:mm:ss"));
                            qry_lotinfo_cmd.Parameters.AddWithValue("@deki_fb", txt_deki_feedback);
                            qry_lotinfo_cmd.Parameters.AddWithValue("@deki_issued", txt_deki_issued);
                            qry_lotinfo_cmd.Parameters.AddWithValue("@deki_trs", txt_deki_tr);
                            qry_lotinfo_cmd.Parameters.AddWithValue("@deki_cavity", txt_deki_cavity);
                            qry_lotinfo_cmd.Parameters.AddWithValue("@deki_feedback_yn", txt_feedback_yn);
                            qry_lotinfo_cmd.Parameters.AddWithValue("@deki_floor", txt_deki_floor);
                            qry_lotinfo_cmd.Parameters.AddWithValue("@deki_pn", Convert.ToInt32(txt_deki_pn));
                            qry_lotinfo_cmd.Parameters.AddWithValue("@deki_n", Convert.ToInt32(txt_deki_n));
                            qry_lotinfo_cmd.Parameters.AddWithValue("@deki_process", txt_deki_process);
                            qry_lotinfo_cmd.Parameters.AddWithValue("@deki_defect_type", txt_deki_defect_type);
                            qry_lotinfo_cmd.Parameters.AddWithValue("@deki_location", txt_deki_location);
                            qry_lotinfo_cmd.ExecuteNonQuery();
                        }
                        string qry_req_forms_str = "[dbo].[sp_UPDATE_REQUIRED_FORMS_MRACS]";

                        using (SqlCommand qry_req_forms = new SqlCommand(qry_req_forms_str, con))
                        {
                            qry_req_forms.CommandType = CommandType.StoredProcedure;

                            qry_req_forms.Parameters.AddWithValue("@lotnumber", txt_lotno);
                            qry_req_forms.Parameters.AddWithValue("@pnashing", p_checkbox_t);
                            qry_req_forms.Parameters.AddWithValue("@osng", os_checkbox_t);
                            qry_req_forms.Parameters.AddWithValue("@fta1ng", fta1_checkbox_t);
                            qry_req_forms.Parameters.AddWithValue("@fta2ng", fta2_checkbox_t);
                            qry_req_forms.Parameters.AddWithValue("@fta3ng", fta3_checkbox_t);
                            qry_req_forms.Parameters.AddWithValue("@fta4ng", fta4_checkbox_t);
                            qry_req_forms.Parameters.AddWithValue("@fta5ng", fta5_checkbox_t);
                            qry_req_forms.Parameters.AddWithValue("@tpng", tp_checkbox_t);
                            qry_req_forms.Parameters.AddWithValue("@tpng1", tp_checkbox_t1);
                            qry_req_forms.Parameters.AddWithValue("@tpmng", tp_m_checkbox_t);

                            qry_req_forms.ExecuteNonQuery();
                        }
                        result = "UPDATED";
                    }
                    else
                    {
                        result = "NOEXIST";

                    }
                }
            }
            catch (Exception ex)
            {
                // Handle exceptions or log errors
                result = "Error: " + ex.Message;
            }
            finally
            {
                con.Close();
            }

            return result;
        }

        [WebMethod]
        public static string edit_lot_flow(string fta1_checkbox_t, string fta2_checkbox_t, string fta3_checkbox_t, string fta4_checkbox_t, string fta5_checkbox_t,
                                   string os_checkbox_t, string p_checkbox_t, string tp_checkbox_t, string tp_checkbox_t1, string tp_m_checkbox_t , string txt_lotno)
        {
            string result = "";

            try
            {
                con.Open();

                string qry = $"SELECT COUNT(*) FROM [QC_DB].[dbo].[MRACS_required_forms] WHERE lotnumber = '{txt_lotno}'";
                using (SqlCommand cmd = new SqlCommand(qry, con))
                {
                    int count = (int)cmd.ExecuteScalar();

                    if (count > 0)
                    {
                        string qry_req_forms_str = "[dbo].[sp_UPDATE_MRACS_required_forms1]";

                        using (SqlCommand qry_req_forms = new SqlCommand(qry_req_forms_str, con))
                        {
                            qry_req_forms.CommandType = CommandType.StoredProcedure;

                            qry_req_forms.Parameters.AddWithValue("@lotnumber", txt_lotno);
                            qry_req_forms.Parameters.AddWithValue("@pnashing", p_checkbox_t);
                            qry_req_forms.Parameters.AddWithValue("@osng", os_checkbox_t);
                            qry_req_forms.Parameters.AddWithValue("@fta1ng", fta1_checkbox_t);
                            qry_req_forms.Parameters.AddWithValue("@fta2ng", fta2_checkbox_t);
                            qry_req_forms.Parameters.AddWithValue("@fta3ng", fta3_checkbox_t);
                            qry_req_forms.Parameters.AddWithValue("@fta4ng", fta4_checkbox_t);
                            qry_req_forms.Parameters.AddWithValue("@fta5ng", fta5_checkbox_t);
                            qry_req_forms.Parameters.AddWithValue("@tpng", tp_checkbox_t);
                            qry_req_forms.Parameters.AddWithValue("@tpng1", tp_checkbox_t1);
                            qry_req_forms.Parameters.AddWithValue("@tpmng", tp_m_checkbox_t);

                            qry_req_forms.ExecuteNonQuery();
                        }

                        result = "success";
                    }
                    else
                    {
                        result = "notfound";
                    }
                }

                
            }
            catch (Exception ex)
            {
                // Handle exceptions or log errors
                result = "Error: " + ex.Message;
            }
            finally
            {
                con.Close();
            }

            return result;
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

        [WebMethod]
        public static string update_pnashi_data(string txt_png_actqty,          string txt_png_analysis_by,
                                                string txt_png_decap_n,         string txt_png_decap_pn,
                                                string txt_png_lotnumber,       string txt_png_sat_n,
                                                string txt_png_sat_pn,          string txt_png_type,
                                                string txt_png_updated_by,      string txt_png_v_n,
                                                string txt_png_v_pn,            string txt_png_xray_n,
                                                string txt_png_xray_pn,         string txt_png_save,
                                                string txt_png_xray_inspector,  string txt_png_sat_inspector,
                                                string txt_png_decap_inspector, string txt_png_aucut,
                                                string txt_png_shori,           string txt_png_wbnashi,
                                                string txt_png_good,            string txt_png_defect,
                                                string txt_png_pnashi)
        {
            try
            {
                con.Open();
                DateTime dt = DateTime.Now;
                string msg;

                if (txt_png_save == "png")
                {
                    switch (txt_png_type)
                    {
                        case "DEKI":
                            string qry = "[dbo].[sp_UPDATE_PNASHING_MRACS_DEKI_VIS]";
                            using (SqlCommand cmd = new SqlCommand(qry, con))
                            {
                                cmd.CommandType = CommandType.StoredProcedure;

                                cmd.Parameters.AddWithValue("@lotnumber", txt_png_lotnumber);
                                cmd.Parameters.AddWithValue("@status", "PNASHI NG");
                                cmd.Parameters.AddWithValue("@png_actqty", Convert.ToInt32(txt_png_actqty));
                                cmd.Parameters.AddWithValue("@png_deki_f", dt.ToString("yyyy/MM/dd HH:mm:ss"));
                                cmd.Parameters.AddWithValue("@png_v_pn", Convert.ToInt32(txt_png_v_pn));
                                cmd.Parameters.AddWithValue("@png_v_n", Convert.ToInt32(txt_png_v_n));
                                cmd.Parameters.AddWithValue("@png_updated_by", Convert.ToInt32(txt_png_updated_by));
                                cmd.Parameters.AddWithValue("@png_dateupdated", dt.ToString("yyyy/MM/dd HH:mm:ss"));

                                cmd.ExecuteNonQuery();
                            }
                            msg = "VISUAL";
                        break;

                        case "XSD":
                            string qry1 = "[dbo].[sp_UPDATE_PNASHING_MRACS_XSD]";
                            using (SqlCommand cmd = new SqlCommand(qry1, con))
                            {
                                cmd.CommandType = CommandType.StoredProcedure;

                                cmd.Parameters.AddWithValue("@lotnumber", txt_png_lotnumber);
                                cmd.Parameters.AddWithValue("@status", "PNASHI NG");
                                 cmd.Parameters.AddWithValue("@png_v_pn", Convert.ToInt32(txt_png_v_pn)); //add by -13486
                                cmd.Parameters.AddWithValue("@png_v_n", Convert.ToInt32(txt_png_v_n)); //add by -13486
                                cmd.Parameters.AddWithValue("@png_xray_pn", Convert.ToInt32(txt_png_xray_pn));
                                cmd.Parameters.AddWithValue("@png_xray_n", Convert.ToInt32(txt_png_xray_n));
                                cmd.Parameters.AddWithValue("@png_sat_pn", Convert.ToInt32(txt_png_sat_pn));
                                cmd.Parameters.AddWithValue("@png_sat_n", Convert.ToInt32(txt_png_sat_n));
                                cmd.Parameters.AddWithValue("@png_decap_pn", Convert.ToInt32(txt_png_decap_pn));
                                cmd.Parameters.AddWithValue("@png_decap_n", Convert.ToInt32(txt_png_decap_n));
                                cmd.Parameters.AddWithValue("@png_analysis_by", Convert.ToInt32(txt_png_analysis_by));
                                cmd.Parameters.AddWithValue("@png_updated_by", Convert.ToInt32(txt_png_updated_by));
                                cmd.Parameters.AddWithValue("@png_dateupdated", dt.ToString("yyyy/MM/dd HH:mm:ss"));
                                cmd.Parameters.AddWithValue("@png_xray_insp", Convert.ToInt32(txt_png_xray_inspector));
                                cmd.Parameters.AddWithValue("@png_sat_insp",  Convert.ToInt32(txt_png_sat_inspector));
                                cmd.Parameters.AddWithValue("@png_decap_insp",Convert.ToInt32(txt_png_decap_inspector));
                                cmd.Parameters.AddWithValue("@png_aucut",     txt_png_aucut );
                                cmd.Parameters.AddWithValue("@png_shori",     txt_png_shori );
                                cmd.Parameters.AddWithValue("@png_wbnashi",   txt_png_wbnashi );
                                cmd.Parameters.AddWithValue("@png_pnashi",    txt_png_pnashi);
                                cmd.Parameters.AddWithValue("@png_good",      txt_png_good );
                                cmd.Parameters.AddWithValue("@png_defect",    txt_png_defect);

                                cmd.ExecuteNonQuery();
                            }
                            msg = "SAVED TO DB";
                        break;

                        default:
                            msg = "INVALID";
                        break;
                    }
                    return msg;
                }
                else if (txt_png_save == "osng")
                {
                    switch (txt_png_type)
                    {
                        case "DEKI":
                            string qry = "[dbo].[sp_UPDATE_OSNG_MRACS_DEKI_VIS]";
                            using (SqlCommand cmd = new SqlCommand(qry, con))
                            {
                                cmd.CommandType = CommandType.StoredProcedure;

                                cmd.Parameters.AddWithValue("@lotnumber", txt_png_lotnumber);
                                cmd.Parameters.AddWithValue("@status", "OS NG");
                                cmd.Parameters.AddWithValue("@ong_actqty", Convert.ToInt32(txt_png_actqty));
                                cmd.Parameters.AddWithValue("@ong_deki_f", dt.ToString("yyyy/MM/dd HH:mm:ss"));
                                cmd.Parameters.AddWithValue("@ong_v_pn", Convert.ToInt32(txt_png_v_pn));
                                cmd.Parameters.AddWithValue("@ong_v_n", Convert.ToInt32(txt_png_v_n));
                                cmd.Parameters.AddWithValue("@ong_updated_by", Convert.ToInt32(txt_png_updated_by));
                                cmd.Parameters.AddWithValue("@ong_dateupdated", dt.ToString("yyyy/MM/dd HH:mm:ss"));

                                cmd.ExecuteNonQuery();
                            }
                            msg = "VISUAL";
                            break;

                        case "XSD":
                            string qry1 = "[dbo].[sp_UPDATE_OSNG_MRACS_XSD]";
                            using (SqlCommand cmd = new SqlCommand(qry1, con))
                            {
                                cmd.CommandType = CommandType.StoredProcedure;

                                cmd.Parameters.AddWithValue("@lotnumber", txt_png_lotnumber);
                                cmd.Parameters.AddWithValue("@status", "OS NG");
                                cmd.Parameters.AddWithValue("@ong_v_pn", Convert.ToInt32(txt_png_v_pn)); //add by -13486
                                cmd.Parameters.AddWithValue("@ong_v_n", Convert.ToInt32(txt_png_v_n)); //add by -13486
                                cmd.Parameters.AddWithValue("@ong_xray_pn", Convert.ToInt32(txt_png_xray_pn));
                                cmd.Parameters.AddWithValue("@ong_xray_n", Convert.ToInt32(txt_png_xray_n));
                                cmd.Parameters.AddWithValue("@ong_sat_pn", Convert.ToInt32(txt_png_sat_pn));
                                cmd.Parameters.AddWithValue("@ong_sat_n", Convert.ToInt32(txt_png_sat_n));
                                cmd.Parameters.AddWithValue("@ong_decap_pn", Convert.ToInt32(txt_png_decap_pn));
                                cmd.Parameters.AddWithValue("@ong_decap_n", Convert.ToInt32(txt_png_decap_n));
                                cmd.Parameters.AddWithValue("@ong_analysis_by", Convert.ToInt32(txt_png_analysis_by));
                                cmd.Parameters.AddWithValue("@ong_updated_by", Convert.ToInt32(txt_png_updated_by));
                                cmd.Parameters.AddWithValue("@ong_dateupdated", dt.ToString("yyyy/MM/dd HH:mm:ss"));
                                cmd.Parameters.AddWithValue("@ong_xray_insp", string.IsNullOrEmpty(txt_png_xray_inspector) ? (object)DBNull.Value : Convert.ToInt32(txt_png_xray_inspector));
                                cmd.Parameters.AddWithValue("@ong_sat_insp", string.IsNullOrEmpty(txt_png_sat_inspector) ? (object)DBNull.Value : Convert.ToInt32(txt_png_sat_inspector));
                                cmd.Parameters.AddWithValue("@ong_decap_insp", string.IsNullOrEmpty(txt_png_decap_inspector) ? (object)DBNull.Value : Convert.ToInt32(txt_png_decap_inspector));
                                cmd.Parameters.AddWithValue("@ong_aucut", txt_png_aucut);
                                cmd.Parameters.AddWithValue("@ong_shori", txt_png_shori);
                                cmd.Parameters.AddWithValue("@ong_wbnashi", txt_png_wbnashi);
                                cmd.Parameters.AddWithValue("@ong_pnashi", txt_png_pnashi);
                                cmd.Parameters.AddWithValue("@ong_good", txt_png_good);
                                cmd.Parameters.AddWithValue("@ong_defect", txt_png_defect);

                                cmd.ExecuteNonQuery();
                            }
                            msg = "SAVED TO DB";
                            break;

                        default:
                            msg = "INVALID";
                            break;
                    }
                    return msg;
                }
                else if (txt_png_save == "ft_a1")
                {
                    switch (txt_png_type)
                    {
                        case "DEKI":
                            string qry = "[dbo].[sp_UPDATE_FT_A1_MRACS_DEKI_VIS]";
                            using (SqlCommand cmd = new SqlCommand(qry, con))
                            {
                                cmd.CommandType = CommandType.StoredProcedure;

                                cmd.Parameters.AddWithValue("@lotnumber", txt_png_lotnumber);
                                cmd.Parameters.AddWithValue("@status", "FT A1 NG");
                                cmd.Parameters.AddWithValue("@ft_a1_actqty", Convert.ToInt32(txt_png_actqty));
                                cmd.Parameters.AddWithValue("@ft_a1_deki_f", dt.ToString("yyyy/MM/dd HH:mm:ss"));
                                cmd.Parameters.AddWithValue("@ft_a1_v_pn", Convert.ToInt32(txt_png_v_pn));
                                cmd.Parameters.AddWithValue("@ft_a1_v_n", Convert.ToInt32(txt_png_v_n));
                                cmd.Parameters.AddWithValue("@ft_a1_updated_by", Convert.ToInt32(txt_png_updated_by));
                                cmd.Parameters.AddWithValue("@ft_a1_dateupdated", dt.ToString("yyyy/MM/dd HH:mm:ss"));

                                cmd.ExecuteNonQuery();
                            }
                            msg= "VISUAL";

                            break;

                        case "XSD":
                            string qry1 = "[dbo].[sp_UPDATE_FT_A1_MRACS_XSD]";

                            using (SqlCommand cmd = new SqlCommand(qry1, con))
                            {
                                cmd.CommandType = CommandType.StoredProcedure;

                                cmd.Parameters.AddWithValue("@lotnumber", txt_png_lotnumber);
                                cmd.Parameters.AddWithValue("@status", "FT A1 NG");
                                cmd.Parameters.AddWithValue("@ft_a1_v_pn", Convert.ToInt32(txt_png_v_pn)); //add by -13486
                                cmd.Parameters.AddWithValue("@ft_a1_v_n", Convert.ToInt32(txt_png_v_n)); //add by -13486
                                cmd.Parameters.AddWithValue("@ft_a1_sat_pn", Convert.ToInt32(txt_png_sat_pn));
                                cmd.Parameters.AddWithValue("@ft_a1_sat_n", Convert.ToInt32(txt_png_sat_n));
                                cmd.Parameters.AddWithValue("@ft_a1_decap_pn", Convert.ToInt32(txt_png_decap_pn));
                                cmd.Parameters.AddWithValue("@ft_a1_decap_n", Convert.ToInt32(txt_png_decap_n));
                                cmd.Parameters.AddWithValue("@ft_a1_analysis_by", Convert.ToInt32(txt_png_analysis_by));
                                cmd.Parameters.AddWithValue("@ft_a1_updated_by", Convert.ToInt32(txt_png_updated_by));
                                cmd.Parameters.AddWithValue("@ft_a1_dateupdated", dt.ToString("yyyy/MM/dd HH:mm:ss"));
                                cmd.Parameters.AddWithValue("@ft_a1_xray_insp", string.IsNullOrEmpty(txt_png_xray_inspector) ? (object)DBNull.Value : Convert.ToInt32(txt_png_xray_inspector));
                                cmd.Parameters.AddWithValue("@ft_a1_sat_insp", string.IsNullOrEmpty(txt_png_sat_inspector) ? (object)DBNull.Value : Convert.ToInt32(txt_png_sat_inspector));
                                cmd.Parameters.AddWithValue("@ft_a1_decap_insp", string.IsNullOrEmpty(txt_png_decap_inspector) ? (object)DBNull.Value : Convert.ToInt32(txt_png_decap_inspector));
                                cmd.Parameters.AddWithValue("@ft_a1_aucut", txt_png_aucut);
                                cmd.Parameters.AddWithValue("@ft_a1_shori", txt_png_shori);
                                cmd.Parameters.AddWithValue("@ft_a1_wbnashi", txt_png_wbnashi);
                                cmd.Parameters.AddWithValue("@ft_a1_pnashi", txt_png_pnashi);
                                cmd.Parameters.AddWithValue("@ft_a1_good", txt_png_good);
                                cmd.Parameters.AddWithValue("@ft_a1_defect", txt_png_defect);

                                cmd.ExecuteNonQuery();
                            }
                            msg = "SAVED TO DB";
                            break;

                        default:
                            msg = "INVALID";
                            break;
                    }
                    return msg;
                }
                else if (txt_png_save == "ft_a2")
                { 
                    switch (txt_png_type)
                    {
                        case "DEKI":
                            string qry = "[dbo].[sp_UPDATE_FT_A2_MRACS_DEKI_VIS]";
                            using (SqlCommand cmd = new SqlCommand(qry, con))
                            {
                                cmd.CommandType = CommandType.StoredProcedure;

                                cmd.Parameters.AddWithValue("@lotnumber", txt_png_lotnumber);
                                cmd.Parameters.AddWithValue("@status", "FT A2 NG");
                                cmd.Parameters.AddWithValue("@ft_a2_actqty", Convert.ToInt32(txt_png_actqty));
                                cmd.Parameters.AddWithValue("@ft_a2_deki_f", dt.ToString("yyyy/MM/dd HH:mm:ss"));
                                cmd.Parameters.AddWithValue("@ft_a2_v_pn", Convert.ToInt32(txt_png_v_pn)); 
                                cmd.Parameters.AddWithValue("@ft_a2_v_n", Convert.ToInt32(txt_png_v_n));
                                cmd.Parameters.AddWithValue("@ft_a2_updated_by", Convert.ToInt32(txt_png_updated_by));
                                cmd.Parameters.AddWithValue("@ft_a2_dateupdated", dt.ToString("yyyy/MM/dd HH:mm:ss"));

                                cmd.ExecuteNonQuery();
                            }
                            msg= "VISUAL";

                        break;

                        case "XSD":
                            string qry1 = "[dbo].[sp_UPDATE_FT_A2_MRACS_XSD]";

                            using (SqlCommand cmd = new SqlCommand(qry1, con))
                            {
                                cmd.CommandType = CommandType.StoredProcedure;
                         
                                cmd.Parameters.AddWithValue("@lotnumber", txt_png_lotnumber);
                                cmd.Parameters.AddWithValue("@status", "FT A2 NG");
                                cmd.Parameters.AddWithValue("@ft_a2_v_pn", Convert.ToInt32(txt_png_v_pn));          //Added By -13486
                                cmd.Parameters.AddWithValue("@ft_a2_v_n", Convert.ToInt32(txt_png_v_n));            //added By -13486
                                cmd.Parameters.AddWithValue("@ft_a2_sat_pn", Convert.ToInt32(txt_png_sat_pn));
                                cmd.Parameters.AddWithValue("@ft_a2_sat_n", Convert.ToInt32(txt_png_sat_n));
                                cmd.Parameters.AddWithValue("@ft_a2_decap_pn", Convert.ToInt32(txt_png_decap_pn));
                                cmd.Parameters.AddWithValue("@ft_a2_decap_n", Convert.ToInt32(txt_png_decap_n));
                                cmd.Parameters.AddWithValue("@ft_a2_analysis_by", Convert.ToInt32(txt_png_analysis_by));
                                cmd.Parameters.AddWithValue("@ft_a2_updated_by", Convert.ToInt32(txt_png_updated_by));
                                cmd.Parameters.AddWithValue("@ft_a2_dateupdated", dt.ToString("yyyy/MM/dd HH:mm:ss"));
                                cmd.Parameters.AddWithValue("@ft_a2_xray_insp", string.IsNullOrEmpty(txt_png_xray_inspector) ? (object)DBNull.Value : Convert.ToInt32(txt_png_xray_inspector));
                                cmd.Parameters.AddWithValue("@ft_a2_sat_insp", string.IsNullOrEmpty(txt_png_sat_inspector) ? (object)DBNull.Value : Convert.ToInt32(txt_png_sat_inspector));
                                cmd.Parameters.AddWithValue("@ft_a2_decap_insp", string.IsNullOrEmpty(txt_png_decap_inspector) ? (object)DBNull.Value : Convert.ToInt32(txt_png_decap_inspector));
                                cmd.Parameters.AddWithValue("@ft_a2_aucut", txt_png_aucut);
                                cmd.Parameters.AddWithValue("@ft_a2_shori", txt_png_shori);
                                cmd.Parameters.AddWithValue("@ft_a2_wbnashi", txt_png_wbnashi);
                                cmd.Parameters.AddWithValue("@ft_a2_pnashi", txt_png_pnashi);
                                cmd.Parameters.AddWithValue("@ft_a2_good", txt_png_good);
                                cmd.Parameters.AddWithValue("@ft_a2_defect", txt_png_defect);

                                cmd.ExecuteNonQuery();
                            }
                            msg = "SAVED TO DB";
                        break;

                        default:
                            msg = "INVALID";
                        break;
                    }
                    return msg;
                }
                else if (txt_png_save == "ft_a3")
                { 
                    switch (txt_png_type)
                    {
                        case "DEKI":
                            string qry = "[dbo].[sp_UPDATE_FT_A3_MRACS_DEKI_VIS]";
                            using (SqlCommand cmd = new SqlCommand(qry, con))
                            {
                                cmd.CommandType = CommandType.StoredProcedure;

                                cmd.Parameters.AddWithValue("@lotnumber", txt_png_lotnumber);
                                cmd.Parameters.AddWithValue("@status", "FT A3 NG");
                                cmd.Parameters.AddWithValue("@ft_a3_actqty", Convert.ToInt32(txt_png_actqty));
                                cmd.Parameters.AddWithValue("@ft_a3_deki_f", dt.ToString("yyyy/MM/dd HH:mm:ss"));
                                cmd.Parameters.AddWithValue("@ft_a3_v_pn", Convert.ToInt32(txt_png_v_pn));
                                cmd.Parameters.AddWithValue("@ft_a3_v_n", Convert.ToInt32(txt_png_v_n));
                                cmd.Parameters.AddWithValue("@ft_a3_updated_by", Convert.ToInt32(txt_png_updated_by));
                                cmd.Parameters.AddWithValue("@ft_a3_dateupdated", dt.ToString("yyyy/MM/dd HH:mm:ss"));

                                cmd.ExecuteNonQuery();
                            }
                            msg= "VISUAL";

                        break;

                        case "XSD":
                            string qry1 = "[dbo].[sp_UPDATE_FT_A3_MRACS_XSD]";

                            using (SqlCommand cmd = new SqlCommand(qry1, con))
                            {
                                cmd.CommandType = CommandType.StoredProcedure;

                                cmd.Parameters.AddWithValue("@lotnumber", txt_png_lotnumber);
                                cmd.Parameters.AddWithValue("@status", "FT A3 NG");
                                cmd.Parameters.AddWithValue("@ft_a3_v_pn", Convert.ToInt32(txt_png_v_pn));        //add by -13486
                                cmd.Parameters.AddWithValue("@ft_a3_v_n", Convert.ToInt32(txt_png_v_n));        //add by -13486
                                cmd.Parameters.AddWithValue("@ft_a3_sat_pn", Convert.ToInt32(txt_png_sat_pn));
                                cmd.Parameters.AddWithValue("@ft_a3_sat_n", Convert.ToInt32(txt_png_sat_n));
                                cmd.Parameters.AddWithValue("@ft_a3_decap_pn", Convert.ToInt32(txt_png_decap_pn));
                                cmd.Parameters.AddWithValue("@ft_a3_decap_n", Convert.ToInt32(txt_png_decap_n));
                                cmd.Parameters.AddWithValue("@ft_a3_analysis_by", Convert.ToInt32(txt_png_analysis_by));
                                cmd.Parameters.AddWithValue("@ft_a3_updated_by", Convert.ToInt32(txt_png_updated_by));
                                cmd.Parameters.AddWithValue("@ft_a3_dateupdated", dt.ToString("yyyy/MM/dd HH:mm:ss"));
                                cmd.Parameters.AddWithValue("@ft_a3_xray_insp", string.IsNullOrEmpty(txt_png_xray_inspector) ? (object)DBNull.Value : Convert.ToInt32(txt_png_xray_inspector));
                                cmd.Parameters.AddWithValue("@ft_a3_sat_insp", string.IsNullOrEmpty(txt_png_sat_inspector) ? (object)DBNull.Value : Convert.ToInt32(txt_png_sat_inspector));
                                cmd.Parameters.AddWithValue("@ft_a3_decap_insp", string.IsNullOrEmpty(txt_png_decap_inspector) ? (object)DBNull.Value : Convert.ToInt32(txt_png_decap_inspector));
                                cmd.Parameters.AddWithValue("@ft_a3_aucut", txt_png_aucut);
                                cmd.Parameters.AddWithValue("@ft_a3_shori", txt_png_shori);
                                cmd.Parameters.AddWithValue("@ft_a3_wbnashi", txt_png_wbnashi);
                                cmd.Parameters.AddWithValue("@ft_a3_pnashi", txt_png_pnashi);
                                cmd.Parameters.AddWithValue("@ft_a3_good", txt_png_good);
                                cmd.Parameters.AddWithValue("@ft_a3_defect", txt_png_defect);

                                cmd.ExecuteNonQuery();
                            }
                            msg = "SAVED TO DB";
                        break;

                        default:
                            msg = "INVALID";
                        break;
                    }
                    return msg;
                }
                else if (txt_png_save == "ft_a4")
                {  
                    switch (txt_png_type)
                    {
                        case "DEKI":
                            string qry = "[dbo].[sp_UPDATE_FT_A4_MRACS_DEKI_VIS]";
                            using (SqlCommand cmd = new SqlCommand(qry, con))
                            {
                                cmd.CommandType = CommandType.StoredProcedure;
                                cmd.Parameters.AddWithValue("@lotnumber", txt_png_lotnumber);
                                cmd.Parameters.AddWithValue("@status", "FT A4 NG");
                                cmd.Parameters.AddWithValue("@ft_a4_actqty", Convert.ToInt32(txt_png_actqty));
                                cmd.Parameters.AddWithValue("@ft_a4_deki_f", dt.ToString("yyyy/MM/dd HH:mm:ss"));
                                cmd.Parameters.AddWithValue("@ft_a4_v_pn", Convert.ToInt32(txt_png_v_pn));
                                cmd.Parameters.AddWithValue("@ft_a4_v_n", Convert.ToInt32(txt_png_v_n));
                                cmd.Parameters.AddWithValue("@ft_a4_updated_by", Convert.ToInt32(txt_png_updated_by));
                                cmd.Parameters.AddWithValue("@ft_a4_dateupdated", dt.ToString("yyyy/MM/dd HH:mm:ss"));

                                cmd.ExecuteNonQuery();
                            }
                            msg= "VISUAL";

                        break;

                        case "XSD":
                            string qry1 = "[dbo].[sp_UPDATE_FT_A4_MRACS_XSD]";

                            using (SqlCommand cmd = new SqlCommand(qry1, con))
                            {
                                cmd.CommandType = CommandType.StoredProcedure;

                                cmd.Parameters.AddWithValue("@lotnumber", txt_png_lotnumber);
                                cmd.Parameters.AddWithValue("@status", "FT A4 NG");
                                cmd.Parameters.AddWithValue("@ft_a4_v_pn", Convert.ToInt32(txt_png_v_pn)); //add by - 13486
                                cmd.Parameters.AddWithValue("@ft_a4_v_n", Convert.ToInt32(txt_png_v_n)); //add by - 13486
                                cmd.Parameters.AddWithValue("@ft_a4_sat_pn", Convert.ToInt32(txt_png_sat_pn));
                                cmd.Parameters.AddWithValue("@ft_a4_sat_n", Convert.ToInt32(txt_png_sat_n));
                                cmd.Parameters.AddWithValue("@ft_a4_decap_pn", Convert.ToInt32(txt_png_decap_pn));
                                cmd.Parameters.AddWithValue("@ft_a4_decap_n", Convert.ToInt32(txt_png_decap_n));
                                cmd.Parameters.AddWithValue("@ft_a4_analysis_by", Convert.ToInt32(txt_png_analysis_by));
                                cmd.Parameters.AddWithValue("@ft_a4_updated_by", Convert.ToInt32(txt_png_updated_by));
                                cmd.Parameters.AddWithValue("@ft_a4_dateupdated", dt.ToString("yyyy/MM/dd HH:mm:ss"));
                                cmd.Parameters.AddWithValue("@ft_a4_xray_insp", string.IsNullOrEmpty(txt_png_xray_inspector) ? (object)DBNull.Value : Convert.ToInt32(txt_png_xray_inspector));
                                cmd.Parameters.AddWithValue("@ft_a4_sat_insp", string.IsNullOrEmpty(txt_png_sat_inspector) ? (object)DBNull.Value : Convert.ToInt32(txt_png_sat_inspector));
                                cmd.Parameters.AddWithValue("@ft_a4_decap_insp", string.IsNullOrEmpty(txt_png_decap_inspector) ? (object)DBNull.Value : Convert.ToInt32(txt_png_decap_inspector));
                                cmd.Parameters.AddWithValue("@ft_a4_aucut", txt_png_aucut);
                                cmd.Parameters.AddWithValue("@ft_a4_shori", txt_png_shori);
                                cmd.Parameters.AddWithValue("@ft_a4_wbnashi", txt_png_wbnashi);
                                cmd.Parameters.AddWithValue("@ft_a4_pnashi", txt_png_pnashi);
                                cmd.Parameters.AddWithValue("@ft_a4_good", txt_png_good);
                                cmd.Parameters.AddWithValue("@ft_a4_defect", txt_png_defect);

                                cmd.ExecuteNonQuery();
                            }
                            msg = "SAVED TO DB";
                        break;

                        default:
                            msg = "INVALID";
                        break;
                    }
                    return msg;
                }
                else if (txt_png_save == "ft_a5")
                {   
                    switch (txt_png_type)
                    {
                        case "DEKI":
                            string qry = "[dbo].[sp_UPDATE_FT_A5_MRACS_DEKI_VIS]";
                            using (SqlCommand cmd = new SqlCommand(qry, con))
                            {
                                cmd.CommandType = CommandType.StoredProcedure;
                                cmd.Parameters.AddWithValue("@lotnumber", txt_png_lotnumber);
                                cmd.Parameters.AddWithValue("@status", "FT A5 NG");
                                cmd.Parameters.AddWithValue("@ft_a5_actqty", Convert.ToInt32(txt_png_actqty));
                                cmd.Parameters.AddWithValue("@ft_a5_deki_f", dt.ToString("yyyy/MM/dd HH:mm:ss"));
                                cmd.Parameters.AddWithValue("@ft_a5_v_pn", Convert.ToInt32(txt_png_v_pn));
                                cmd.Parameters.AddWithValue("@ft_a5_v_n", Convert.ToInt32(txt_png_v_n));
                                cmd.Parameters.AddWithValue("@ft_a5_updated_by", Convert.ToInt32(txt_png_updated_by));
                                cmd.Parameters.AddWithValue("@ft_a5_dateupdated", dt.ToString("yyyy/MM/dd HH:mm:ss"));
                                cmd.ExecuteNonQuery();
                            }
                            msg= "VISUAL";

                        break;

                        case "XSD":
                            string qry1 = "[dbo].[sp_UPDATE_FT_A5_MRACS_XSD]";

                            using (SqlCommand cmd = new SqlCommand(qry1, con))
                            {
                                cmd.CommandType = CommandType.StoredProcedure;

                                cmd.Parameters.AddWithValue("@lotnumber", txt_png_lotnumber);
                                cmd.Parameters.AddWithValue("@status", "FT A5 NG");
                                cmd.Parameters.AddWithValue("@ft_a5_v_pn", Convert.ToInt32(txt_png_v_pn)); //add by - 13486
                                cmd.Parameters.AddWithValue("@ft_a5_v_n", Convert.ToInt32(txt_png_v_n)); //add by - 13486
                                cmd.Parameters.AddWithValue("@ft_a5_sat_pn", Convert.ToInt32(txt_png_sat_pn));
                                cmd.Parameters.AddWithValue("@ft_a5_sat_n", Convert.ToInt32(txt_png_sat_n));
                                cmd.Parameters.AddWithValue("@ft_a5_decap_pn", Convert.ToInt32(txt_png_decap_pn));
                                cmd.Parameters.AddWithValue("@ft_a5_decap_n", Convert.ToInt32(txt_png_decap_n));
                                cmd.Parameters.AddWithValue("@ft_a5_analysis_by", Convert.ToInt32(txt_png_analysis_by));
                                cmd.Parameters.AddWithValue("@ft_a5_updated_by", Convert.ToInt32(txt_png_updated_by));
                                cmd.Parameters.AddWithValue("@ft_a5_dateupdated", dt.ToString("yyyy/MM/dd HH:mm:ss"));
                                cmd.Parameters.AddWithValue("@ft_a5_xray_insp", string.IsNullOrEmpty(txt_png_xray_inspector) ? (object)DBNull.Value : Convert.ToInt32(txt_png_xray_inspector));
                                cmd.Parameters.AddWithValue("@ft_a5_sat_insp", string.IsNullOrEmpty(txt_png_sat_inspector) ? (object)DBNull.Value : Convert.ToInt32(txt_png_decap_inspector));
                                cmd.Parameters.AddWithValue("@ft_a5_decap_insp", string.IsNullOrEmpty(txt_png_decap_inspector) ? (object)DBNull.Value : Convert.ToInt32(txt_png_decap_inspector));
                                cmd.Parameters.AddWithValue("@ft_a5_aucut", txt_png_aucut);
                                cmd.Parameters.AddWithValue("@ft_a5_shori", txt_png_shori);
                                cmd.Parameters.AddWithValue("@ft_a5_wbnashi", txt_png_wbnashi);
                                cmd.Parameters.AddWithValue("@ft_a5_pnashi", txt_png_pnashi);
                                cmd.Parameters.AddWithValue("@ft_a5_good", txt_png_good);
                                cmd.Parameters.AddWithValue("@ft_a5_defect", txt_png_defect);

                                cmd.ExecuteNonQuery();
                            }
                            msg = "SAVED TO DB";
                        break;

                        default:
                            msg = "INVALID";
                        break;
                    }
                    return msg;
                }
                else if (txt_png_save == "tp")
                {  
                    switch (txt_png_type)
                    {
                        case "DEKI":
                            string qry = "[dbo].[sp_UPDATE_TP_MRACS_DEKI_VIS]";
                            using (SqlCommand cmd = new SqlCommand(qry, con))
                            {
                                cmd.CommandType = CommandType.StoredProcedure;

                                cmd.Parameters.AddWithValue("@lotnumber", txt_png_lotnumber);
                                cmd.Parameters.AddWithValue("@status", "TP NG QAT");
                                cmd.Parameters.AddWithValue("@tp_act_qty", Convert.ToInt32(txt_png_actqty));
                                cmd.Parameters.AddWithValue("@tp_deki_f", dt.ToString("yyyy/MM/dd HH:mm:ss"));
                                cmd.Parameters.AddWithValue("@tp_v_pn", Convert.ToInt32(txt_png_v_pn));
                                cmd.Parameters.AddWithValue("@tp_v_n", Convert.ToInt32(txt_png_v_n));
                                cmd.Parameters.AddWithValue("@tp_updated_by", Convert.ToInt32(txt_png_updated_by));
                                cmd.Parameters.AddWithValue("@tp_dateupdated", dt.ToString("yyyy/MM/dd HH:mm:ss"));

                                cmd.ExecuteNonQuery();
                            }
                            msg = "VISUAL";

                        break;

                        case "XSD":
                            string qry1 = "[dbo].[sp_UPDATE_TP_MRACS_XSD]";

                            using (SqlCommand cmd = new SqlCommand(qry1, con))
                            {
                                cmd.CommandType = CommandType.StoredProcedure;

                                cmd.Parameters.AddWithValue("@lotnumber", txt_png_lotnumber);
                                cmd.Parameters.AddWithValue("@status", "TP NG QAT");
                                cmd.Parameters.AddWithValue("@tp_v_pn", Convert.ToInt32(txt_png_v_pn)); // add by -13486
                                cmd.Parameters.AddWithValue("@tp_v_n", Convert.ToInt32(txt_png_v_n)); // add by -13486
                                cmd.Parameters.AddWithValue("@tp_sat_pn", Convert.ToInt32(txt_png_sat_pn));
                                cmd.Parameters.AddWithValue("@tp_sat_n", Convert.ToInt32(txt_png_sat_n));
                                cmd.Parameters.AddWithValue("@tp_analysis_by", Convert.ToInt32(txt_png_analysis_by));
                                cmd.Parameters.AddWithValue("@tp_updated_by", Convert.ToInt32(txt_png_updated_by));
                                cmd.Parameters.AddWithValue("@tp_dateupdated", dt.ToString("yyyy/MM/dd HH:mm:ss"));
                                cmd.Parameters.AddWithValue("@tp_xray_insp", string.IsNullOrEmpty(txt_png_xray_inspector) ? (object)DBNull.Value : Convert.ToInt32(txt_png_xray_inspector));
                                cmd.Parameters.AddWithValue("@tp_sat_insp", string.IsNullOrEmpty(txt_png_sat_inspector) ? (object)DBNull.Value : Convert.ToInt32(txt_png_sat_inspector));
                                cmd.Parameters.AddWithValue("@tp_decap_insp", string.IsNullOrEmpty(txt_png_decap_inspector) ? (object)DBNull.Value : Convert.ToInt32(txt_png_decap_inspector));
                                cmd.Parameters.AddWithValue("@tp_aucut", txt_png_aucut);
                                cmd.Parameters.AddWithValue("@tp_shori", txt_png_shori);
                                cmd.Parameters.AddWithValue("@tp_wbnashi", txt_png_wbnashi);
                                cmd.Parameters.AddWithValue("@tp_pnashi", txt_png_pnashi);
                                cmd.Parameters.AddWithValue("@tp_good", txt_png_good);
                                cmd.Parameters.AddWithValue("@tp_defect", txt_png_defect);

                                cmd.ExecuteNonQuery();
                            }
                            msg= "SAVED TO DB";
                        break;

                        default:
                            msg = "INVALID";
                        break;
                    }
                    return msg;
                }
                else if (txt_png_save == "tp1")
                {   
                    switch (txt_png_type)
                    {
                        case "DEKI":
                            string qry = "[dbo].[sp_UPDATE_TP1_MRACS_DEKI_VIS]";
                            using (SqlCommand cmd = new SqlCommand(qry, con))
                            {
                                cmd.CommandType = CommandType.StoredProcedure;

                                cmd.Parameters.AddWithValue("@lotnumber", txt_png_lotnumber);
                                cmd.Parameters.AddWithValue("@status", "TP NG DEKI");
                                cmd.Parameters.AddWithValue("@tp_act_qty1", Convert.ToInt32(txt_png_actqty));
                                cmd.Parameters.AddWithValue("@tp_deki_f1", dt.ToString("yyyy/MM/dd HH:mm:ss"));
                                cmd.Parameters.AddWithValue("@tp_v_pn1", Convert.ToInt32(txt_png_v_pn));
                                cmd.Parameters.AddWithValue("@tp_v_n1", Convert.ToInt32(txt_png_v_n));
                                cmd.Parameters.AddWithValue("@tp_updated_by1", Convert.ToInt32(txt_png_updated_by));
                                cmd.Parameters.AddWithValue("@tp_dateupdated1", dt.ToString("yyyy/MM/dd HH:mm:ss"));
                                cmd.Parameters.AddWithValue("@tp_xray_insp1", string.IsNullOrEmpty(txt_png_xray_inspector) ? (object)DBNull.Value : Convert.ToInt32(txt_png_xray_inspector)); ;
                                cmd.Parameters.AddWithValue("@tp_sat_insp1", string.IsNullOrEmpty(txt_png_sat_inspector) ? (object)DBNull.Value : Convert.ToInt32(txt_png_sat_inspector));
                                cmd.Parameters.AddWithValue("@tp_decap_insp1", string.IsNullOrEmpty(txt_png_decap_inspector) ? (object)DBNull.Value : Convert.ToInt32(txt_png_decap_inspector));
                                cmd.Parameters.AddWithValue("@tp_aucut1", txt_png_aucut);
                                cmd.Parameters.AddWithValue("@tp_shori1", txt_png_shori);
                                cmd.Parameters.AddWithValue("@tp_wbnashi1", txt_png_wbnashi);
                                cmd.Parameters.AddWithValue("@tp_pnashi1", txt_png_pnashi);
                                cmd.Parameters.AddWithValue("@tp_good1", txt_png_good);
                                cmd.Parameters.AddWithValue("@tp_defect1", txt_png_defect);
                                cmd.ExecuteNonQuery();
                            }
                            msg = "VISUAL";

                        break;

                        case "XSD":
                            string qry1 = "[dbo].[sp_UPDATE_TP_MRACS_XSD]";

                            using (SqlCommand cmd = new SqlCommand(qry1, con))
                            {
                                cmd.CommandType = CommandType.StoredProcedure;

                                cmd.Parameters.AddWithValue("@lotnumber", txt_png_lotnumber);
                                cmd.Parameters.AddWithValue("@status", "TP NG QAT");
                                cmd.Parameters.AddWithValue("@tp_v_pn1", Convert.ToInt32(txt_png_v_pn)); //add by - 13486
                                cmd.Parameters.AddWithValue("@tp_v_n1", Convert.ToInt32(txt_png_v_n)); //add by - 13486
                                cmd.Parameters.AddWithValue("@tp_sat_pn", Convert.ToInt32(txt_png_sat_pn));
                                cmd.Parameters.AddWithValue("@tp_sat_n", Convert.ToInt32(txt_png_sat_n));
                                cmd.Parameters.AddWithValue("@tp_analysis_by", Convert.ToInt32(txt_png_analysis_by));
                                cmd.Parameters.AddWithValue("@tp_updated_by", Convert.ToInt32(txt_png_updated_by));
                                cmd.Parameters.AddWithValue("@tp_dateupdated", dt.ToString("yyyy/MM/dd HH:mm:ss"));
                                cmd.Parameters.AddWithValue("@tp_xray_insp", string.IsNullOrEmpty(txt_png_xray_inspector) ? (object)DBNull.Value : Convert.ToInt32(txt_png_xray_inspector));
                                cmd.Parameters.AddWithValue("@tp_sat_insp", string.IsNullOrEmpty(txt_png_sat_inspector) ? (object)DBNull.Value : Convert.ToInt32(txt_png_sat_inspector));
                                cmd.Parameters.AddWithValue("@tp_decap_insp", string.IsNullOrEmpty(txt_png_decap_inspector) ? (object)DBNull.Value : Convert.ToInt32(txt_png_decap_inspector));
                                cmd.Parameters.AddWithValue("@tp_aucut", txt_png_aucut);
                                cmd.Parameters.AddWithValue("@tp_shori", txt_png_shori);
                                cmd.Parameters.AddWithValue("@tp_wbnashi", txt_png_wbnashi);
                                cmd.Parameters.AddWithValue("@tp_pnashi", txt_png_pnashi);
                                cmd.Parameters.AddWithValue("@tp_good", txt_png_good);
                                cmd.Parameters.AddWithValue("@tp_defect", txt_png_defect);

                                cmd.ExecuteNonQuery();
                            }
                            msg= "SAVED TO DB";
                        break;

                        default:
                            msg = "INVALID";
                        break;
                    }
                    return msg;
                }
                else if (txt_png_save == "tpm")
                {    
                    switch (txt_png_type)
                    {
                        case "DEKI":
                            string qry = "[dbo].[sp_UPDATE_TPM_MRACS_DEKI_VIS]";
                            using (SqlCommand cmd = new SqlCommand(qry, con))
                            {

                                cmd.CommandType = CommandType.StoredProcedure;
                                cmd.Parameters.AddWithValue("@lotnumber", txt_png_lotnumber);
                                cmd.Parameters.AddWithValue("@status", "TP MECH NG");
                                cmd.Parameters.AddWithValue("@tpm_deki_f", dt.ToString("yyyy/MM/dd HH:mm:ss"));
                                cmd.Parameters.AddWithValue("@tpm_v_pn", Convert.ToInt32(txt_png_v_pn));
                                cmd.Parameters.AddWithValue("@tpm_v_n", Convert.ToInt32(txt_png_v_n));
                                cmd.Parameters.AddWithValue("@tpm_updated_by", Convert.ToInt32(txt_png_updated_by));
                                cmd.Parameters.AddWithValue("@tpm_dateupdated", dt.ToString("yyyy/MM/dd HH:mm:ss"));
                                cmd.Parameters.AddWithValue("@tp_m_xray_insp",  string.IsNullOrEmpty(txt_png_xray_inspector) ? (object)DBNull.Value : Convert.ToInt32(txt_png_xray_inspector));
                                cmd.Parameters.AddWithValue("@tp_m_sat_insp",   string.IsNullOrEmpty(txt_png_sat_inspector) ? (object)DBNull.Value : Convert.ToInt32(txt_png_sat_inspector));
                                cmd.Parameters.AddWithValue("@tp_m_decap_insp", string.IsNullOrEmpty(txt_png_decap_inspector) ? (object)DBNull.Value : Convert.ToInt32(txt_png_decap_inspector));
                                cmd.Parameters.AddWithValue("@tp_m_aucut", txt_png_aucut);
                                cmd.Parameters.AddWithValue("@tp_m_shori", txt_png_shori);
                                cmd.Parameters.AddWithValue("@tp_m_wbnashi", txt_png_wbnashi);
                                cmd.Parameters.AddWithValue("@tp_m_pnashi", txt_png_pnashi);
                                cmd.Parameters.AddWithValue("@tp_m_good", txt_png_good);
                                cmd.Parameters.AddWithValue("@tp_m_defect", txt_png_defect);
                                cmd.ExecuteNonQuery();
                            }
                            msg= "VISUAL";

                        break;

                        default:
                            msg = "INVALID";
                        break;
                    }
                    return msg;
                }
                else
                {
                    return "INVALID SAVE TYPE";
                }
            }
            catch (Exception ex)
            {
                return "Error: " + ex.Message;
            }
            finally
            {
                con.Close();
            }
        }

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
        [WebMethod]
        public static string update_qty_data(string txt_lotno_qty, string txt_keepsample_qty, string txt_status_qty, string txt_qty)
        {
            try
            {
                con.Open();
                DateTime dt = DateTime.Now;
       
                    string qry = @"UPDATE [QC_DB].[dbo].[MRACS_data]
                                   SET qty = @qty,
                                       status = @status
                                   WHERE lotnumber = @lotnumber
                                     AND deki_keepsampling = @keepsample
                                     AND status = @currentStatus";

                    using (SqlCommand cmd = new SqlCommand(qry, con))
                    {
                        cmd.CommandType = CommandType.Text;
                        cmd.Parameters.AddWithValue("@lotnumber", txt_lotno_qty);
                        cmd.Parameters.AddWithValue("@keepsample", txt_keepsample_qty ?? string.Empty);
                        cmd.Parameters.AddWithValue("@currentStatus", txt_status_qty ?? string.Empty);
                        cmd.Parameters.AddWithValue("@qty", Convert.ToInt32(txt_qty));
                        cmd.Parameters.AddWithValue("@status", "SHIPPING");
     
                        int rowsAffected = cmd.ExecuteNonQuery();

                        if (rowsAffected == 0)
                        {
                            return "No matching lot, keep sampling, and flow found.";
                        }
                    }
                    return "SAVED TO DB";
            }
            catch (Exception ex)
            {
                return "Error: " + ex.Message;
            }
            finally
            {
                con.Close();
            }
        }

        //Added By 13999
        //Added Logout Function
        private void Logout()
        {
            Session["ToggleState"] = null; // Added By 13999 Added Logout Function and Clear Chart Toggle State
            Session.Clear();
            Session.Abandon();

            SendResponse(new { success = true });
        }

        //Revised By 1399
        //Added Logout Handler
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Request.HttpMethod == "POST")
            {
                string target = Request.Form["__EVENTTARGET"];

                if (string.Equals(target, "login", StringComparison.Ordinal))
                {
                    HandleLogin();
                }
                else if (string.Equals(target, "checkSession", StringComparison.Ordinal))
                {
                    CheckSession();
                }
                else if (string.Equals(target, "logout", StringComparison.Ordinal))
                {
                    Logout();
                }
            }

            if (!IsPostBack)
            {
                if (Session["ToggleState"] != null)
                {
                    string toggleState = Session["ToggleState"].ToString();
                    ClientScript.RegisterStartupScript(
                        this.GetType(),
                        "SetToggleState",
                        $"sessionStorage.setItem('toggleState', '{toggleState}');",
                        true
                    );
                }
            }
        }

        [System.Web.Services.WebMethod]
        public static void UpdateToggleState(string state)
        {
            HttpContext.Current.Session["ToggleState"] = state;
        }

        private void HandleLogin()
        {
            string username = Request.Form["username"];
            string password = Request.Form["password"];
            bool isAuthenticated = AuthenticateUser(username, password);
           
            if (isAuthenticated)
            {
                
                SendResponse(new { success = true, fname = Session["fname"].ToString(), lname = Session["lname"].ToString(), empno = Session["empno"].ToString(), department = Session["department"].ToString() });
            }
            else
            {
                SendResponse(new { success = false, message = "Invalid username or password." });
            }
        }

        private void CheckSession()
        {
            if (Session["fname"] != null)
            {
               
                SendResponse(new { success = true, fname = Session["fname"].ToString(), lname = Session["lname"].ToString(), empno = Session["empno"].ToString(), department =  Session["department"].ToString() });
            }                                                                                                                   
            else
            {
                SendResponse(new { success = false });
            }
        }
        int userCount;
        private bool AuthenticateUser(string fname, string password)
        {
            try
            {
                Session.Clear();
                DataTable dt = new DataTable();
                string qry = "SELECT * FROM [QC_DB].[dbo].[Accounts] WHERE username = @username AND password = @password";
                using (SqlCommand cmd = new SqlCommand(qry, con))
                {
                    cmd.Parameters.AddWithValue("@username", fname ?? string.Empty);
                    cmd.Parameters.AddWithValue("@password", password ?? string.Empty);
                    con.Open();
                    SqlDataAdapter sa = new SqlDataAdapter(cmd);
                    sa.Fill(dt);
                }
                userCount = dt.Rows.Count;
                if (dt.Rows.Count > 0)
                {
                    Session["fname"] = dt.Rows[0]["fname"];
                    Session["lname"] = dt.Rows[0]["lname"];
                    Session["empno"] = dt.Rows[0]["empno"];
                    Session["department"] = dt.Rows[0]["department"];
                }   
            }
            catch
            {
                return false;
            }
            finally
            {
                con.Close();
            }
            return userCount > 0;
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

        private void SendResponse(object response)
        {
            Response.ContentType = "application/json";
            Response.Write(Newtonsoft.Json.JsonConvert.SerializeObject(response));
            Response.End();
        }

        [WebMethod]
        public static object check_lotnumber(string lotnumber)
        {
            string query = "SELECT LOT_STATUS FROM [QC_DB].[dbo].[MRACS_Done_LOTS] WHERE lotnumber = @lotnumber";

            using (SqlCommand cmd = new SqlCommand(query, con))
            {
                cmd.Parameters.AddWithValue("@lotnumber", lotnumber);
                con.Open();

                using (SqlDataReader reader = cmd.ExecuteReader())
                {
                    if (reader.HasRows)
                    {
                        reader.Read();
                        string lotStatus = reader["LOT_STATUS"].ToString();
                        con.Close();
                        return new { existsInView = true, lotStatus = lotStatus };
                    }
                    else
                    {
                        con.Close();
                        return new { existsInView = false };
                    }
                }
            }
        }
    }
}
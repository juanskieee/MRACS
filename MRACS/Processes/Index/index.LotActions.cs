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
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

    }
}
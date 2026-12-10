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
                    Session["accountLocation"] = Convert.ToString(dt.Rows[0]["Location"]).Trim();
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

        private void SendResponse(object response)
        {
            Response.ContentType = "application/json";
            Response.Write(Newtonsoft.Json.JsonConvert.SerializeObject(response));
            Response.End();
        }

    }
}
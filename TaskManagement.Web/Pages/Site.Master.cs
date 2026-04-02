using System;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace TaskManagement.Web
{
    public partial class SiteMaster : System.Web.UI.MasterPage
    {
        protected void Page_Load(object sender, EventArgs e) { }

        public bool IsAdmin()
        {
            HttpCookie authCookie = Request.Cookies["AuthCookie"];
            return authCookie != null && authCookie["RoleId"] == "1";
        }
    }
}
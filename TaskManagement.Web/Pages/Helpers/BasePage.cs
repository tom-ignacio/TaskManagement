using System;
using System.Web;

namespace TaskManagement.Web.Helpers
{
    public class BasePage : System.Web.UI.Page
    {
        protected override void OnInit(EventArgs e)
        {
            base.OnInit(e);

            HttpCookie authCookie = Request.Cookies["AuthCookie"];

            if (authCookie == null || string.IsNullOrEmpty(authCookie["UserId"]))
            {
                Response.Redirect("~/Pages/Auth/Login.aspx", true);
                return;
            }
        }
    }
}
using System;
using System.Web;
using System.Web.SessionState;

namespace TaskManagement.Web.Pages.Auth
{

    public class Logout : IHttpHandler, IRequiresSessionState
    {
        public void ProcessRequest(HttpContext context)
        {
            if (context.Request.Cookies["AuthCookie"] != null)
            {
                HttpCookie myCookie = new HttpCookie("AuthCookie");
                myCookie.Expires = DateTime.Now.AddDays(-1);
                context.Response.Cookies.Add(myCookie);
            }

            context.Session.Clear();
            context.Session.Abandon();

            context.Response.Redirect("Login.aspx");
        }

        public bool IsReusable => false;
    }
}
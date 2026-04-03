using System;
using System.Web;
using System.Web.Services;
using TaskManagement.BLL.Services;
using TaskManagement.Entities.Models;

namespace TaskManagement.Web.Pages.Auth
{
    public partial class Login : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e) { }

        [WebMethod]
        public static object LoginUser(string user, string pass)
        {
            try
            {
                if (string.IsNullOrEmpty(user) || string.IsNullOrEmpty(pass))
                    return new { success = false, message = "Please enter your credentials" };

                UserService service = new UserService();
                User userData = service.Authenticate(user, pass);

                if (userData != null)
                {
                    var context = HttpContext.Current;

                    if (context != null)
                    {
                        HttpCookie cookie = new HttpCookie("AuthCookie");
                        cookie["UserId"] = userData.UserId.ToString();
                        cookie["UserName"] = userData.Username;
                        cookie["RoleId"] = userData.RoleId.ToString();

                        cookie.HttpOnly = true;
                        cookie.Expires = DateTime.Now.AddHours(2);

                        context.Response.Cookies.Remove("AuthCookie");
                        context.Response.Cookies.Add(cookie);

                        return new { success = true };
                    }

                    return new { success = false, message = "Error with the server" };
                }

                return new { success = false, message = "Username and password are incorrect" };
            }
            catch (Exception ex)
            {
                return new { success = false, message = "Internal error: " + ex.Message };
            }
        }
    }
}
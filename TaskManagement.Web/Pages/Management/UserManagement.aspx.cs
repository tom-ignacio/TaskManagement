using System;
using System.Web.Services;
using System.Collections.Generic;
using System.Data.SqlClient;
using TaskManagement.Entities.Models;
using TaskManagement.BLL.Services;
using System.Web;
using TaskManagement.Web.Helpers;

namespace TaskManagement.Web.Pages.Management
{
    public partial class UserManagement : BasePage
    {
        private static readonly UserService _svc = new UserService();

        protected void Page_Load(object sender, EventArgs e)
        {
            HttpCookie authCookie = Request.Cookies["AuthCookie"];

            if (authCookie["RoleId"] != "1")
            {
                Response.Redirect("../Management/ProjectManagement.aspx");
            }
        }

        [WebMethod]
        public static List<User> GetUsers() => _svc.GetActiveUsers();

        [WebMethod]
        public static object GetCatalogs() => _svc.GetFormCatalogs();

        [WebMethod]
        public static User GetUserById(int id) => _svc.GetUser(id);

        [WebMethod]
        public static object Save(User user)
        {
            try
            {
                _svc.SaveUser(user);
                return new { success = true, message = "User saved" };
            }
            catch (SqlException ex)
            {
                if (ex.Number == 2627) return new { success = false, message = "Identity or username exists" };
                return new { success = false, message = ex.Message };
            }
        }

        [WebMethod]
        public static object Delete(int id)
        {
            try { _svc.RemoveUser(id); return new { success = true }; }
            catch (Exception ex) { return new { success = false, message = ex.Message }; }
        }
    }
}
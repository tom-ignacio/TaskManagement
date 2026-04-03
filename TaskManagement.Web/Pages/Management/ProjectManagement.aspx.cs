using System;
using System.Collections.Generic;
using System.Web;
using System.Web.Services;
using TaskManagement.BLL.Services;
using TaskManagement.Entities.Models;
using TaskManagement.Web.Helpers;

namespace TaskManagement.Web.Pages.Management
{
    public partial class ProjectManagement : BasePage
    {
        private static readonly ProjectService _service = new ProjectService();

        protected void Page_Load(object sender, EventArgs e)
        {

        }

        [WebMethod]
        public static int GetCurrentRole()
        {
            var cookie = HttpContext.Current.Request.Cookies["AuthCookie"];
            return cookie != null ? int.Parse(cookie["RoleId"]) : 0;
        }

        [WebMethod]
        public static List<Project> GetProjects()
        {
            return _service.GetActiveProjects();
        }

        [WebMethod]
        public static bool SaveProject(Project project)
        {
            try
            {
                _service.SaveProject(project);
                return true;
            }
            catch { return false; }
        }

        [WebMethod]
        public static bool DeleteProject(int id)
        {
            try
            {
                _service.RemoveProject(id);
                return true;
            }
            catch { return false; }
        }
    }
}
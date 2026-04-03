using System;
using System.Collections.Generic;
using System.Web.Services;
using TaskManagement.BLL.Services;
using TaskManagement.Entities.Models;
using TaskManagement.Web.Helpers;

namespace TaskManagement.Web.Pages.Management
{
    public partial class TaskManagement : BasePage
    {
        private static readonly TaskService _taskSvc = new TaskService();
        private static readonly UserService _userSvc = new UserService();

        protected void Page_Load(object sender, EventArgs e)
        {
            if (string.IsNullOrEmpty(Request.QueryString["projectId"]))
            {
                Response.Redirect("ProjectManagement.aspx");
            }
        }

        [WebMethod]
        public static List<TaskItem> GetTasks(int projectId)
        {
            return _taskSvc.GetTasksByProject(projectId);
        }

        [WebMethod]
        public static List<User> GetUsers()
        {
            return _userSvc.GetActiveUsers();
        }

        [WebMethod]
        public static bool SaveTask(TaskItem task)
        {
            try
            {
                _taskSvc.SaveTask(task);
                return true;
            }
            catch
            {
                return false;
            }
        }

        [WebMethod]
        public static bool DeleteTask(int id)
        {
            try
            {
                _taskSvc.RemoveTask(id);
                return true;
            }
            catch
            {
                return false;
            }
        }
    }
}
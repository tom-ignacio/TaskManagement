using System;
using System.Collections.Generic;
using System.Web;
using System.Web.Services;
using TaskManagement.BLL.Services;
using TaskManagement.Entities.Models;
using TaskManagement.Web.Helpers;

namespace TaskManagement.Web.Pages.Management
{
    public partial class TaskComments : BasePage
    {
        private static readonly CommentService _commentSvc = new CommentService();

        protected void Page_Load(object sender, EventArgs e)
        {
            if (string.IsNullOrEmpty(Request.QueryString["taskId"]))
            {
                Response.Redirect("TaskManagement.aspx");
            }
        }

        [WebMethod]
        public static TaskItem GetTaskHeader(int taskId)
        {
            try
            {
                return _commentSvc.GetTaskHeader(taskId);
            }
            catch
            {
                return null;
            }
        }

        [WebMethod]
        public static List<Comment> GetComments(int taskId)
        {
            try
            {
                return _commentSvc.GetCommentsByTask(taskId);
            }
            catch
            {
                return new List<Comment>();
            }
        }

        [WebMethod]
        public static bool SaveComment(Comment comment)
        {
            try
            {
                HttpCookie authCookie = HttpContext.Current.Request.Cookies["AuthCookie"];

                if (authCookie == null || string.IsNullOrEmpty(authCookie["UserId"]))
                {
                    return false;
                }

                comment.UserId = int.Parse(authCookie["UserId"]);
                comment.CreatedAt = DateTime.Now;

                _commentSvc.AddComment(comment);
                return true;
            }
            catch (Exception ex)
            {
                return false;
            }
        }
    }
}
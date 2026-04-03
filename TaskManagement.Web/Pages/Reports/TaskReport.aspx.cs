using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using Microsoft.Reporting.WebForms;
using TaskManagement.BLL.Services;
using TaskManagement.Entities.Models;
using TaskManagement.Web.Helpers;

namespace TaskManagement.Web.Pages.Reports
{
    public partial class TaskReport : BasePage
    {
        private readonly TaskService _svc = new TaskService();
        private readonly ProjectService _projectSvc = new ProjectService();

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                try
                {
                    GenerateReport();
                }
                catch (Exception ex)
                {
                    Response.Write("<script>alert('Error generating report: " + ex.Message + "');</script>");
                }
            }
        }

        private void GenerateReport()
        {
            int projectId = 0;
            int.TryParse(Request.QueryString["projectId"], out projectId);

            string searchTerm = (Request.QueryString["search"] ?? "").ToLower().Trim();
            string statusFilter = (Request.QueryString["status"] ?? "").ToLower().Trim();

            if (projectId == 0) return;

            var project = _projectSvc.GetActiveProjects().FirstOrDefault(pr => pr.ProjectId == projectId);
            string projectName = project != null ? project.Name : "N/A";

            List<TaskItem> tasks = _svc.GetTasksByProject(projectId);

            if (!string.IsNullOrEmpty(searchTerm))
            {
                tasks = tasks.Where(t =>
                    (t.Title ?? "").ToLower().Contains(searchTerm) ||
                    (t.Description ?? "").ToLower().Contains(searchTerm) ||
                    (t.AssignedUserName ?? "").ToLower().Contains(searchTerm)
                ).ToList();
            }

            if (!string.IsNullOrEmpty(statusFilter))
            {
                tasks = tasks.Where(t => (t.Status ?? "").ToLower() == statusFilter).ToList();
            }

            rvTasks.Reset();
            rvTasks.ProcessingMode = ProcessingMode.Local;
            rvTasks.LocalReport.ReportPath = Server.MapPath("~/Reports/TasksList.rdlc");

            rvTasks.LocalReport.DataSources.Clear();
            ReportDataSource rds = new ReportDataSource("DSTasks", tasks);
            rvTasks.LocalReport.DataSources.Add(rds);

            ReportParameter p = new ReportParameter("ProjectName", projectName);
            rvTasks.LocalReport.SetParameters(new[] { p });

            rvTasks.LocalReport.Refresh();
        }
    }
}
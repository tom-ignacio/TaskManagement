using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using TaskManagement.Entities;
using TaskManagement.BLL.Services;
using Microsoft.Reporting.WebForms;
using TaskManagement.Entities.Models;
using TaskManagement.Web.Helpers;

namespace TaskManagement.Web.Pages.Reports
{
    public partial class ProjectReport : BasePage
    {
        private readonly ProjectService _svc = new ProjectService();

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
            string searchTerm = (Request.QueryString["search"] ?? "").ToLower().Trim();

            List<Project> projects = _svc.GetActiveProjects();

            if (!string.IsNullOrEmpty(searchTerm))
            {
                projects = projects.Where(p =>
                    (p.Name ?? "").ToLower().Contains(searchTerm) ||
                    (p.Description ?? "").ToLower().Contains(searchTerm)
                ).ToList();
            }

            rvProjects.LocalReport.DataSources.Clear();

            ReportDataSource rds = new ReportDataSource("DSProjects", projects);
            rvProjects.LocalReport.DataSources.Add(rds);

            rvProjects.LocalReport.ReportPath = Server.MapPath("~/Reports/ProjectsList.rdlc");

            rvProjects.LocalReport.Refresh();
        }
    }
}
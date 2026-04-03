using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using TaskManagement.Entities.Models;
using TaskManagement.BLL.Services;
using Microsoft.Reporting.WebForms;

namespace TaskManagement.Web.Pages
{
    public partial class UserReport : System.Web.UI.Page
    {
        private readonly UserService _svc = new UserService();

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
            string roleNameParam = Request.QueryString["role"];
            string searchTerm = (Request.QueryString["search"] ?? "").ToLower().Trim();

            List<User> users = _svc.GetActiveUsers();

            if (!string.IsNullOrEmpty(roleNameParam) && !roleNameParam.Equals("All Roles", StringComparison.OrdinalIgnoreCase))
            {
                users = users.Where(u =>
                    !string.IsNullOrEmpty(u.RoleName) &&
                    u.RoleName.Equals(roleNameParam, StringComparison.OrdinalIgnoreCase)
                ).ToList();
            }

            if (!string.IsNullOrEmpty(searchTerm))
            {
                users = users.Where(u =>
                    ((u.FirstName ?? "") + " " + (u.LastName ?? "")).ToLower().Contains(searchTerm) ||
                    (u.Username ?? "").ToLower().Contains(searchTerm) ||
                    (u.IdentityCard ?? "").ToLower().Contains(searchTerm)
                ).ToList();
            }

            rvUsers.LocalReport.DataSources.Clear();

            ReportDataSource rds = new ReportDataSource("DSUsers", users);
            rvUsers.LocalReport.DataSources.Add(rds);

            rvUsers.LocalReport.ReportPath = Server.MapPath("~/Reports/UsersList.rdlc");
            rvUsers.LocalReport.Refresh();
        }
    }
}
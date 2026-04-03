using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using TaskManagement.Entities.Models;
using TaskManagement.BLL.Services;
using Microsoft.Reporting.WebForms;
using TaskManagement.Web.Helpers;

namespace TaskManagement.Web.Pages
{
    public partial class UserReport : BasePage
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

            var catalogs = _svc.GetFormCatalogs();

            var genders = (catalogs.GetType().GetProperty("genders")?.GetValue(catalogs, null) as IEnumerable<dynamic>)?.ToList();
            var statuses = (catalogs.GetType().GetProperty("statuses")?.GetValue(catalogs, null) as IEnumerable<dynamic>)?.ToList();

            var filteredUsers = users.AsEnumerable();

            if (!string.IsNullOrEmpty(roleNameParam) && !roleNameParam.Equals("All Roles", StringComparison.OrdinalIgnoreCase))
            {
                filteredUsers = filteredUsers.Where(u => u.RoleName != null && u.RoleName.Equals(roleNameParam, StringComparison.OrdinalIgnoreCase));
            }

            if (!string.IsNullOrEmpty(searchTerm))
            {
                filteredUsers = filteredUsers.Where(u =>
                    (u.FirstName + " " + u.LastName).ToLower().Contains(searchTerm) ||
                    u.Username.ToLower().Contains(searchTerm) ||
                    u.IdentityCard.ToLower().Contains(searchTerm));
            }

            var reportData = filteredUsers.Select(u => new {
                u.UserId,
                u.FirstName,
                u.LastName,
                FullName = u.FirstName + " " + u.LastName,
                u.IdentityCard,
                u.Username,
                u.RoleName,
                u.BirthDate,
                GenderName = genders?.FirstOrDefault(g => g.Id == u.GenderId)?.Name ?? "N/A",
                MaritalStatusName = statuses?.FirstOrDefault(s => s.Id == u.MaritalStatusId)?.Name ?? "N/A"
            }).ToList();

            rvUsers.LocalReport.DataSources.Clear();

            ReportDataSource rds = new ReportDataSource("DSUsers", reportData);
            rvUsers.LocalReport.DataSources.Add(rds);

            rvUsers.LocalReport.ReportPath = Server.MapPath("~/Reports/UsersList.rdlc");
            rvUsers.LocalReport.Refresh();
        }
    }
}
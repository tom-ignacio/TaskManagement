<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="UserReport.aspx.cs" Inherits="TaskManagement.Web.Pages.UserReport" %>

<%@ Register Assembly="Microsoft.ReportViewer.WebForms" Namespace="Microsoft.Reporting.WebForms" TagPrefix="rsweb" %>

<!DOCTYPE html>
<html>
<head runat="server">
    <title>User Report</title>
    <style>
        body { margin: 0; padding: 0; }
    </style>
</head>
<body>
    <form id="form1" runat="server">
        <asp:ScriptManager ID="ScriptManager1" runat="server"></asp:ScriptManager>
        <div>
            <rsweb:ReportViewer ID="rvUsers" runat="server" Width="100%" Height="600px"
                ShowPrintButton="true" ShowParameterPrompts="false">
            </rsweb:ReportViewer>
        </div>
    </form>
</body>
</html>
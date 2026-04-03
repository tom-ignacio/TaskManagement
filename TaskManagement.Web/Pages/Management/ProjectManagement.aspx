<%@ Page Title="Project Management" Language="C#" MasterPageFile="~/Pages/Site.Master" AutoEventWireup="true" CodeBehind="ProjectManagement.aspx.cs" Inherits="TaskManagement.Web.Pages.Management.ProjectManagement" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .container {
            max-width: 1200px;
            margin: auto;
            background: #fff;
            padding: 25px;
            border-radius: 10px;
            box-shadow: 0 5px 15px rgba(0,0,0,0.05);
        }

        .ui-table {
            width: 100%;
            border-collapse: collapse;
            margin-top: 20px;
        }

            .ui-table th {
                background: #f8f9fa;
                padding: 12px;
                border-bottom: 2px solid #eee;
                text-align: left;
                color: #666;
                font-size: 13px;
            }

            .ui-table td {
                padding: 12px;
                border-bottom: 1px solid #f1f1f1;
                color: #333;
                font-size: 14px;
            }

        .project-name {
            font-weight: bold;
            color: #2c3e50;
        }

        .project-desc {
            color: #7f8c8d;
            font-style: italic;
            font-size: 13px;
        }

        .form-grid {
            display: grid;
            grid-template-columns: 1fr;
            gap: 15px;
        }

        .form-row {
            margin-bottom: 12px;
        }

            .form-row label {
                display: block;
                font-size: 12px;
                font-weight: bold;
                color: #666;
                margin-bottom: 5px;
            }

        input, textarea {
            width: 100%;
            padding: 10px;
            border: 1px solid #ddd;
            border-radius: 4px;
            box-sizing: border-box;
            font-size: 13px;
        }

        textarea {
            resize: vertical;
            min-height: 80px;
        }

        .ui-state-error-input {
            border: 1px solid #d9534f !important;
            background: #fff1f0 !important;
        }

        .header-actions {
            display: flex;
            justify-content: space-between;
            align-items: center;
            border-bottom: 1px solid #eee;
            padding-bottom: 15px;
        }

        .filter-bar {
            background: #fdfdfd;
            padding: 15px;
            border: 1px solid #eee;
            border-radius: 8px;
            margin-top: 15px;
            display: flex;
            gap: 10px;
            align-items: flex-end;
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="container">
        <div class="header-actions">
            <h2 style="color: #2c3e50; margin: 0;">Project Management</h2>
            <div>
                <button id="btnNew" type="button" style="display: none;">New Project</button>
                <button id="btnPrint" type="button">View Report</button>
            </div>
        </div>

        <div class="filter-bar">
            <div style="flex: 1;">
                <label style="font-size: 11px; font-weight: bold; color: #888; display: block; margin-bottom: 5px;">Search Projects</label>
                <input type="text" id="txtSearch" placeholder="Filter by name or description..." />
            </div>
            <button id="btnClearFilters" type="button">Clear</button>
        </div>

        <table id="tblProjects" class="ui-table">
            <thead>
                <tr>
                    <th style="width: 30%;">Project Name</th>
                    <th style="width: 45%;">Description</th>
                    <th style="width: 25%;">Actions</th>
                </tr>
            </thead>
            <tbody></tbody>
        </table>

        <div id="projectDialog" title="Project Details" style="display: none;">
            <div class="form-grid">
                <div class="form-row">
                    <label>Project Name</label>
                    <input id="txtProjectName" type="text" placeholder="e.g. Website Redesign" title="Enter a unique and descriptive name for the project" />
                </div>
                <div class="form-row">
                    <label>Description</label>
                    <textarea id="txtDescription" placeholder="Project scope and details..." title="Explain the main objectives and scope of this project"></textarea>
                </div>
            </div>
        </div>
    </div>

    <script>
        let userRole = 0;
        let selectedProjectId = 0;

        $(document).ready(function () {
            $(document).tooltip({ track: true });

            $("#btnNew").button({ icon: "ui-icon-plus" }).click(() => openModal(0, '', ''));
            $("#btnPrint").button({ icon: "ui-icon-print" }).click(printReport);
            $("#btnClearFilters").button({ icon: "ui-icon-refresh" }).click(() => {
                $("#txtSearch").val("");
                filterTable();
            });

            $("#txtSearch").on("keyup", filterTable);

            $.ajax({
                type: "POST",
                url: "ProjectManagement.aspx/GetCurrentRole",
                contentType: "application/json; charset=utf-8",
                success: function (r) {
                    userRole = r.d;
                    if (userRole === 1 || userRole === 2) $("#btnNew").show();
                    loadProjects();
                }
            });

            $("#projectDialog").dialog({
                autoOpen: false, modal: true, width: 450,
                buttons: {
                    "Save": saveProject,
                    "Cancel": function () { $(this).dialog("close"); }
                }
            });
        });

        function loadProjects() {
            $.ajax({
                type: "POST",
                url: "ProjectManagement.aspx/GetProjects",
                contentType: "application/json; charset=utf-8",
                success: function (r) {
                    let rows = "";
                    r.d.forEach(p => {
                        let actions = `<button type="button" class="btn-tasks" onclick="window.location.href='TaskManagement.aspx?projectId=${p.ProjectId}'">Tasks</button>`;

                        if (userRole === 1 || userRole === 2) {
                            actions += `
                                <button type="button" class="btn-edit" onclick="openModal(${p.ProjectId}, '${escape(p.Name)}', '${escape(p.Description)}')">Edit</button>
                                <button type="button" class="btn-delete" onclick="deleteProject(${p.ProjectId})">Delete</button>`;
                        }

                        rows += `<tr>
                            <td class="project-name">${p.Name}</td>
                            <td class="project-desc">${p.Description || 'No description provided'}</td>
                            <td>${actions}</td>
                        </tr>`;
                    });

                    $("#tblProjects tbody").html(rows || '<tr><td colspan="3" style="text-align:center;">No projects found.</td></tr>');

                    $(".btn-tasks").button({ icon: "ui-icon-folder-open" });
                    $(".btn-edit").button({ icon: "ui-icon-pencil" });
                    $(".btn-delete").button({ icon: "ui-icon-trash" });
                }
            });
        }

        function filterTable() {
            const searchText = $("#txtSearch").val().toLowerCase().trim();
            $("#tblProjects tbody tr").each(function () {
                const text = $(this).text().toLowerCase();
                $(this).toggle(text.includes(searchText));
            });
        }

        function openModal(id, name, desc) {
            selectedProjectId = id;

            $("input, textarea").removeClass("ui-state-error-input");
            $("#txtProjectName").val(unescape(name));
            $("#txtDescription").val(unescape(desc));

            $("#projectDialog").dialog("option", "title", id > 0 ? "Edit Project" : "New Project");
            $("#projectDialog").dialog("open");
        }

        function saveProject() {
            const name = $("#txtProjectName").val().trim();

            if (!name) {
                $("#txtProjectName").addClass("ui-state-error-input").focus();
                return;
            }

            const project = {
                ProjectId: selectedProjectId,
                Name: name,
                Description: $("#txtDescription").val().trim()
            };

            $.ajax({
                type: "POST",
                url: "ProjectManagement.aspx/SaveProject",
                data: JSON.stringify({ project: project }),
                contentType: "application/json; charset=utf-8",
                success: function (r) {
                    if (r.d) {
                        $("#projectDialog").dialog("close");
                        loadProjects();
                    } else {
                        alert("Error saving project.");
                    }
                }
            });
        }

        function deleteProject(id) {
            if (confirm("Are you sure you want to delete this project? This will affect all associated tasks.")) {
                $.ajax({
                    type: "POST",
                    url: "ProjectManagement.aspx/DeleteProject",
                    data: JSON.stringify({ id: id }),
                    contentType: "application/json; charset=utf-8",
                    success: () => loadProjects()
                });
            }
        }

        function printReport() {
            const search = $("#txtSearch").val() || "";
            const url = `../Reports/ProjectReport.aspx?search=${encodeURIComponent(search)}`;
            window.open(url, '_blank');
        }
    </script>
</asp:Content>

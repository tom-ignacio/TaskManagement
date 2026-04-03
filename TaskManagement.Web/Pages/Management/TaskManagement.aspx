<%@ Page Title="Task Management" Language="C#" MasterPageFile="~/Pages/Site.Master" AutoEventWireup="true" CodeBehind="TaskManagement.aspx.cs" Inherits="TaskManagement.Web.Pages.Management.TaskManagement" %>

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

        .task-title {
            font-weight: bold;
            color: #2c3e50;
        }

        .status-badge {
            padding: 4px 8px;
            border-radius: 12px;
            font-size: 11px;
            font-weight: bold;
            text-transform: uppercase;
        }

        .status-pending {
            background: #fff3cd;
            color: #856404;
        }

        .status-in-progress {
            background: #d1ecf1;
            color: #0c5460;
        }

        .status-completed {
            background: #d4edda;
            color: #155724;
        }

        .form-grid {
            display: grid;
            grid-template-columns: 1fr;
            gap: 15px;
        }

        .form-row label {
            display: block;
            font-size: 12px;
            font-weight: bold;
            color: #666;
            margin-bottom: 5px;
        }

        input, textarea, select {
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
            <div>
                <h2 style="color: #2c3e50; margin: 0;">Task Management</h2>
                <p id="lblProjectName" style="color: #7f8c8d; margin: 5px 0 0 0; font-size: 14px;"></p>
            </div>
            <div>
                <button id="btnTaskReport" type="button">View Report</button>
                <button id="btnNewTask" type="button" style="display: none;">New Task</button>
                <button id="btnBack" type="button" onclick="window.location.href='ProjectManagement.aspx'">Back to Projects</button>
            </div>
        </div>

        <div class="filter-bar">
            <div style="flex: 1;">
                <label style="font-size: 11px; font-weight: bold; color: #888; display: block; margin-bottom: 5px;">Search Tasks</label>
                <input type="text" id="txtSearchTask" placeholder="Filter by title or user..." />
            </div>
            <div style="width: 200px;">
                <label style="font-size: 11px; font-weight: bold; color: #888; display: block; margin-bottom: 5px;">Status Filter</label>
                <select id="ddlStatusFilter">
                    <option value="">All Statuses</option>
                    <option value="Pending">Pending</option>
                    <option value="In Progress">In Progress</option>
                    <option value="Completed">Completed</option>
                </select>
            </div>
        </div>

        <table id="tblTasks" class="ui-table">
            <thead>
                <tr>
                    <th style="width: 20%;">Task Title</th>
                    <th style="width: 30%;">Description</th>
                    <th style="width: 15%;">Assigned To</th>
                    <th style="width: 10%;">Status</th>
                    <th style="width: 25%;">Actions</th>
                </tr>
            </thead>
            <tbody></tbody>
        </table>

        <div id="taskDialog" title="Task Details" style="display: none;">
            <div class="form-grid">
                <div class="form-row">
                    <label>Title</label>
                    <input id="txtTaskTitle" type="text" placeholder="e.g. Implement API Login" title="A clear, concise title for the task" />
                </div>
                <div class="form-row">
                    <label>Description</label>
                    <textarea id="txtTaskDescription" placeholder="Detailed steps or requirements..." title="Provide context or instructions for the task"></textarea>
                </div>
                <div class="form-row">
                    <label>Assign to User</label>
                    <select id="ddlAssignUser" title="Select the developer responsible for this task"></select>
                </div>
                <div class="form-row">
                    <label>Status</label>
                    <select id="ddlStatus" title="Update the current progress of the task">
                        <option value="Pending">Pending</option>
                        <option value="In Progress">In Progress</option>
                        <option value="Completed">Completed</option>
                    </select>
                </div>
            </div>
        </div>
    </div>

    <script>
        let currentProjectId = <%= Request.QueryString["projectId"] ?? "0" %>;
        let selectedTaskId = 0;
        let userRole = 0;

        $(document).ready(function () {
            $(document).tooltip({ track: true });

            $("#btnTaskReport").button({ icon: "ui-icon-print" }).click(printTaskReport);
            $("#btnNewTask").button({ icon: "ui-icon-plus" }).click(() => openTaskModal(0));
            $("#btnBack").button({ icon: "ui-icon-arrowreturnthick-1-w" });
            
            $("#txtSearchTask").on("keyup", filterTasks);
            $("#ddlStatusFilter").on("change", filterTasks);

            checkRoleAndLoad();

            $("#taskDialog").dialog({
                autoOpen: false, modal: true, width: 450,
                buttons: {
                    "Save": saveTask,
                    "Cancel": function () { $(this).dialog("close"); }
                }
            });
        });

        function checkRoleAndLoad() {
            $.ajax({
                type: "POST",
                url: "ProjectManagement.aspx/GetCurrentRole",
                contentType: "application/json; charset=utf-8",
                success: function (r) {
                    userRole = r.d;
                    if (userRole === 1 || userRole === 2) $("#btnNewTask").show();
                    loadUsers(); 
                    loadTasks();
                }
            });
        }

        function loadUsers() {
            $.ajax({
                type: "POST",
                url: "TaskManagement.aspx/GetUsers",
                contentType: "application/json; charset=utf-8",
                success: function (r) {
                    let options = '<option value="">-- Unassigned --</option>';
                    r.d.forEach(u => { options += `<option value="${u.UserId}">${u.Username}</option>`; });
                    $("#ddlAssignUser").html(options);
                }
            });
        }

        function loadTasks() {
            $.ajax({
                type: "POST",
                url: "TaskManagement.aspx/GetTasks",
                data: JSON.stringify({ projectId: currentProjectId }),
                contentType: "application/json; charset=utf-8",
                success: function (r) {
                    let rows = "";
                    r.d.forEach(t => {
                        let statusClass = 'status-pending';
                        if (t.Status === 'Completed') statusClass = 'status-completed';
                        else if (t.Status === 'In Progress') statusClass = 'status-in-progress';

                        let actions = `<button type="button" class="btn-comments" onclick="window.location.href='TaskComments.aspx?taskId=${t.TaskId}'">Comments</button>`;

                        if (userRole === 1 || userRole === 2) {
                            actions += `
                                <button type="button" class="btn-edit-task" onclick="prepareEdit(${t.TaskId}, '${escape(t.Title)}', '${escape(t.Description)}', ${t.AssignedToUserId || 0}, '${t.Status}')">Edit</button>
                                <button type="button" class="btn-delete-task" onclick="deleteTask(${t.TaskId})">Delete</button>`;
                        }

                        rows += `<tr>
                            <td class="task-title">${t.Title}</td>
                            <td>${t.Description || '<span style="color:#ccc">n/a</span>'}</td>
                            <td>${t.AssignedUserName || '<em>unassigned</em>'}</td>
                            <td><span class="status-badge ${statusClass}">${t.Status}</span></td>
                            <td>${actions}</td>
                        </tr>`;
                    });

                    $("#tblTasks tbody").html(rows || '<tr><td colspan="5" style="text-align:center;">no tasks found for this project.</td></tr>');
                    
                    $(".btn-comments").button({ icon: "ui-icon-comment" });
                    $(".btn-edit-task").button({ icon: "ui-icon-pencil" });
                    $(".btn-delete-task").button({ icon: "ui-icon-trash" });
                }
            });
        }

        function openTaskModal(id) {
            selectedTaskId = id;
            $("input, textarea, select").removeClass("ui-state-error-input");
            
            if(id === 0) {
                $("#txtTaskTitle").val("");
                $("#txtTaskDescription").val("");
                $("#ddlAssignUser").val("");
                $("#ddlStatus").val("Pending");
            }
            
            $("#taskDialog").dialog("option", "title", id > 0 ? "Edit Task" : "New Task");
            $("#taskDialog").dialog("open");
        }

        function prepareEdit(id, title, desc, userId, status) {
            openTaskModal(id);
            $("#txtTaskTitle").val(unescape(title));
            $("#txtTaskDescription").val(unescape(desc));
            $("#ddlAssignUser").val(userId === 0 ? "" : userId);
            $("#ddlStatus").val(status);
        }

        function saveTask() {
            const title = $("#txtTaskTitle").val().trim();
            if (!title) {
                $("#txtTaskTitle").addClass("ui-state-error-input").focus();
                return;
            }

            const task = {
                TaskId: selectedTaskId,
                ProjectId: currentProjectId,
                Title: title,
                Description: $("#txtTaskDescription").val().trim(),
                AssignedToUserId: $("#ddlAssignUser").val() ? parseInt($("#ddlAssignUser").val()) : null,
                Status: $("#ddlStatus").val()
            };

            $.ajax({
                type: "POST",
                url: "TaskManagement.aspx/SaveTask",
                data: JSON.stringify({ task: task }),
                contentType: "application/json; charset=utf-8",
                success: function (r) {
                    if (r.d) {
                        $("#taskDialog").dialog("close");
                        loadTasks();
                    }
                }
            });
        }

        function deleteTask(id) {
            if (confirm("are you sure you want to delete this task?")) {
                $.ajax({
                    type: "POST",
                    url: "TaskManagement.aspx/DeleteTask",
                    data: JSON.stringify({ id: id }),
                    contentType: "application/json; charset=utf-8",
                    success: () => loadTasks()
                });
            }
        }

        function filterTasks() {
            const search = $("#txtSearchTask").val().toLowerCase().trim();
            const status = $("#ddlStatusFilter").val().toLowerCase();
            
            $("#tblTasks tbody tr").each(function () {
                const row = $(this);
                const text = row.text().toLowerCase();
                const rowStatus = row.find(".status-badge").text().toLowerCase();
                
                const matchesSearch = text.includes(search);
                const matchesStatus = status === "" || rowStatus === status;
                
                row.toggle(matchesSearch && matchesStatus);
            });
        }

        function printTaskReport() {
            const search = $("#txtSearchTask").val() || "";
            const status = $("#ddlStatusFilter").val() || "";
            const url = `../Reports/TaskReport.aspx?projectId=${currentProjectId}&search=${encodeURIComponent(search)}&status=${encodeURIComponent(status)}`;
            window.open(url, '_blank');
        }
    </script>
</asp:Content>

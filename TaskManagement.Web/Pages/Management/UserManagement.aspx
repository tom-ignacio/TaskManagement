<%@ Page Title="User Management" Language="C#" MasterPageFile="~/Pages/Site.Master" AutoEventWireup="true" CodeBehind="UserManagement.aspx.cs" Inherits="TaskManagement.Web.Pages.Management.UserManagement" %>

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

        .form-grid {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 15px;
        }

        .form-row {
            margin-bottom: 12px;
        }

            .form-row.full {
                grid-column: span 2;
            }

            .form-row label {
                display: block;
                font-size: 12px;
                font-weight: bold;
                color: #666;
                margin-bottom: 5px;
            }

        input, select {
            width: 100%;
            padding: 10px;
            border: 1px solid #ddd;
            border-radius: 4px;
            box-sizing: border-box;
            font-size: 13px;
        }

            input:focus, select:focus {
                border-color: #007bff;
                outline: none;
            }

        .ui-state-error-input {
            border: 1px solid #d9534f !important;
            background: #fff1f0 !important;
        }

        input:disabled {
            background-color: #f0f0f0;
            cursor: not-allowed;
            color: #888;
        }

        #notification {
            display: none;
            padding: 10px;
            margin-bottom: 15px;
            border-radius: 4px;
            font-weight: bold;
            text-align: center;
        }

        .ui-tag {
            background: #e3f2fd;
            color: #1976d2;
            padding: 4px 10px;
            border-radius: 20px;
            font-size: 11px;
            font-weight: bold;
            text-transform: uppercase;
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
            <h2 style="color: #2c3e50; margin: 0;">User Management</h2>
            <div>
                <button id="btnNew" type="button">New User</button>
                <button id="btnPrint" type="button">View Report</button>
            </div>
        </div>

        <div class="filter-bar">
            <div style="flex: 1;">
                <label style="font-size: 11px; font-weight: bold; color: #888; display: block; margin-bottom: 5px;">Search (Name, ID, Username, Details)</label>
                <input type="text" id="txtSearch" placeholder="Type to filter..." />
            </div>
            <div style="width: 200px;">
                <label style="font-size: 11px; font-weight: bold; color: #888; display: block; margin-bottom: 5px;">Filter by Role</label>
                <select id="ddlFilterRole"></select>
            </div>
            <button id="btnClearFilters" type="button">Clear</button>
        </div>

        <table id="tblUsers" class="ui-table">
            <thead>
                <tr>
                    <th>Full Name</th>
                    <th>ID Card</th>
                    <th>Birth Date</th>
                    <th>Gender</th>
                    <th>Marital Status</th>
                    <th>Username</th>
                    <th>Role</th>
                    <th>Actions</th>
                </tr>
            </thead>
            <tbody></tbody>
        </table>

        <div id="userDialog" title="User Details" style="display: none;">
            <div id="notification"></div>
            <div class="form-grid">
                <div class="form-row">
                    <label>First Name</label>
                    <input id="txtFirstName" type="text" title="Enter the user's first name" />
                </div>
                <div class="form-row">
                    <label>Last Name</label>
                    <input id="txtLastName" type="text" title="Enter the user's last name" />
                </div>
                <div class="form-row">
                    <label>Identity Card</label>
                    <input id="txtIdentity" type="text" title="Unique identification number" />
                </div>
                <div class="form-row">
                    <label>Birth Date</label>
                    <input id="txtBirthDate" type="date" title="Select the user's date of birth from the calendar" />
                </div>
                <div class="form-row">
                    <label>Gender</label>
                    <select id="ddlGender" title="Select the user's gender"></select>
                </div>
                <div class="form-row">
                    <label>Marital Status</label>
                    <select id="ddlMaritalStatus" title="Select current marital status"></select>
                </div>
                <div class="form-row">
                    <label>Role</label>
                    <select id="ddlRole" title="Assign a role to define user permissions"></select>
                </div>
                <div class="form-row">
                    <label>Username</label>
                    <input id="txtUsername" type="text" title="Unique name used for logging into the system" />
                </div>
                <div id="passArea" class="form-row full">
                    <label>Password</label>
                    <input id="txtPassword" type="password" title="Set a secure password for this account" />
                </div>
            </div>
        </div>
    </div>

    <script>
        let currentUserId = 0;
        let gendersMaster = [];
        let statusesMaster = [];

        $(document).ready(function () {
            // 1. Inicializar Tooltips
            $(document).tooltip({ track: true });

            // 2. Inicializar Diálogo (Evita el error de "prior to initialization")
            $("#userDialog").dialog({
                autoOpen: false, 
                modal: true, 
                width: 500,
                buttons: {
                    "Confirm": saveUser,
                    "Cancel": function () { $(this).dialog("close"); }
                }
            });

            // 3. Configurar Botones
            $("#btnNew").button({ icon: "ui-icon-plus" }).click(() => openDialog(0));

            $("#btnPrint").button({ icon: "ui-icon-print" }).click(function () {
                const roleText = $("#ddlFilterRole option:selected").text().trim();
                const isAll = $("#ddlFilterRole").val() === "";
                const roleParam = isAll ? "" : roleText;
                const search = $("#txtSearch").val() || "";
                const url = `../Reports/UserReport.aspx?role=${encodeURIComponent(roleParam)}&search=${encodeURIComponent(search)}`;
                window.open(url, '_blank');
            });

            $("#btnClearFilters").button({ icon: "ui-icon-refresh" }).click(function () {
                $("#txtSearch").val("");
                $("#ddlFilterRole").val("");
                filterTable();
            });

            // 4. Eventos de búsqueda
            $("#txtSearch").on("keyup", filterTable);
            $("#ddlFilterRole").on("change", filterTable);

            // 5. Cargar datos en orden
            loadCatalogs();
        });

        function loadUsers() {
            $.ajax({
                type: "POST", url: "UserManagement.aspx/GetUsers",
                contentType: "application/json; charset=utf-8", dataType: "json",
                success: (r) => {
                    let rows = "";
                    r.d.forEach(u => {
                        const genderName = gendersMaster.find(x => x.Id === u.GenderId)?.Name || "N/A";
                        const statusName = statusesMaster.find(x => x.Id === u.MaritalStatusId)?.Name || "N/A";
                        
                        let dateStr = "";
                        if (u.BirthDate) {
                            let date = new Date(parseInt(u.BirthDate.substr(6)));
                            dateStr = date.toLocaleDateString();
                        }

                        rows += `<tr data-roleid="${u.RoleId}">
                    <td>${u.FirstName} ${u.LastName}</td>
                    <td>${u.IdentityCard}</td>
                    <td>${dateStr}</td>
                    <td>${genderName}</td>
                    <td>${statusName}</td>
                    <td>${u.Username}</td>
                    <td><span class="ui-tag">${u.RoleName}</span></td>
                    <td>
                        <button type="button" class="btn-edit" onclick="prepareEdit(${u.UserId}); return false;">Edit</button>
                        <button type="button" class="btn-delete" onclick="deleteUser(${u.UserId}); return false;">Delete</button>
                    </td>
                </tr>`;
                    });
                    $("#tblUsers tbody").html(rows);
                    $(".btn-edit").button({ icon: "ui-icon-pencil" });
                    $(".btn-delete").button({ icon: "ui-icon-trash" });
                    filterTable();
                }
            });
        }

        function loadCatalogs() {
            $.ajax({
                type: "POST", url: "UserManagement.aspx/GetCatalogs",
                contentType: "application/json; charset=utf-8", dataType: "json",
                success: function (r) {
                    const d = r.d;
                    gendersMaster = d.genders;
                    statusesMaster = d.statuses;

                    const fill = (id, list, placeholder) => {
                        let html = `<option value="">${placeholder}</option>`;
                        list.forEach(i => html += `<option value="${i.Id}">${i.Name}</option>`);
                        $(`#${id}`).html(html);
                    };
                    fill("ddlRole", d.roles, "Select Role...");
                    fill("ddlFilterRole", d.roles, "All Roles");
                    fill("ddlGender", d.genders, "Select Gender...");
                    fill("ddlMaritalStatus", d.statuses, "Select Marital Status...");

                    loadUsers();
                }
            });
        }

        function filterTable() {
            const selectedRoleText = $("#ddlFilterRole option:selected").text().toLowerCase().trim();
            const isAllRoles = $("#ddlFilterRole").val() === "" || $("#ddlFilterRole").val() === null;
            const searchText = ($("#txtSearch").val() || "").toLowerCase().trim();

            $("#tblUsers tbody tr").each(function () {
                const row = $(this);
                const rowContent = row.text().toLowerCase();
                const rowRoleText = row.find("td:eq(6)").text().toLowerCase().trim();

                const matchesSearch = rowContent.includes(searchText);
                const matchesRole = isAllRoles || (rowRoleText === selectedRoleText);
                row.toggle(matchesSearch && matchesRole);
            });
        }

        function prepareEdit(id) {
            $.ajax({
                type: "POST", url: "UserManagement.aspx/GetUserById",
                data: JSON.stringify({ id: id }), contentType: "application/json; charset=utf-8",
                success: (r) => {
                    const u = r.d;
                    openDialog(u.UserId, u.FirstName, u.LastName, u.IdentityCard, u.Username, u.RoleId, u.BirthDate, u.GenderId, u.MaritalStatusId);
                }
            });
        }

        function openDialog(id, firstName, lastName, identity, username, roleId, birthDate, genderId, statusId) {
            currentUserId = id;
            $("#notification").hide();
            $("input, select").removeClass("ui-state-error-input");
            
            if (id > 0) {
                $("#txtFirstName").val(firstName);
                $("#txtLastName").val(lastName);
                $("#txtIdentity").val(identity).prop("disabled", true);
                $("#txtUsername").val(username).prop("disabled", true);
                $("#ddlRole").val(roleId);
                $("#ddlGender").val(genderId);
                $("#ddlMaritalStatus").val(statusId);
                if (birthDate) {
                    let date = new Date(parseInt(birthDate.substr(6)));
                    $("#txtBirthDate").val(date.toISOString().split('T')[0]);
                }
                $("#passArea").hide();
            } else {
                $("input, select").val("").prop("disabled", false);
                $("#passArea").show();
            }
            $("#userDialog").dialog("open");
        }

        function saveUser() {
            let isValid = true;
            const fields = ["#txtFirstName", "#txtLastName", "#txtIdentity", "#txtUsername", "#ddlRole", "#txtBirthDate", "#ddlGender", "#ddlMaritalStatus"];
            if (currentUserId === 0) fields.push("#txtPassword");
            fields.forEach(s => { if (!$(s).val()) { $(s).addClass("ui-state-error-input"); isValid = false; } });
            
            if (!isValid) return;

            let user = {
                UserId: currentUserId, FirstName: $("#txtFirstName").val(), LastName: $("#txtLastName").val(),
                IdentityCard: $("#txtIdentity").val(), BirthDate: $("#txtBirthDate").val(),
                GenderId: parseInt($("#ddlGender").val()), MaritalStatusId: parseInt($("#ddlMaritalStatus").val()),
                RoleId: parseInt($("#ddlRole").val()), Username: $("#txtUsername").val(), Password: $("#txtPassword").val()
            };

            $.ajax({
                type: "POST", url: "UserManagement.aspx/Save",
                data: JSON.stringify({ user: user }), contentType: "application/json; charset=utf-8",
                success: (r) => { if (r.d.success) { $("#userDialog").dialog("close"); loadUsers(); } else { alert(r.d.message); } }
            });
        }

        function deleteUser(id) {
            if (confirm("Are you sure?")) {
                $.ajax({
                    type: "POST", url: "UserManagement.aspx/Delete",
                    data: JSON.stringify({ id: id }), contentType: "application/json; charset=utf-8",
                    success: (r) => { if (r.d.success) loadUsers(); }
                });
            }
        }
    </script>
</asp:Content>
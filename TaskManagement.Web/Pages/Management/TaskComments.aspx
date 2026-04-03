<%@ Page Title="Task Comments" Language="C#" MasterPageFile="~/Pages/Site.Master" AutoEventWireup="true" CodeBehind="TaskComments.aspx.cs" Inherits="TaskManagement.Web.Pages.Management.TaskComments" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .container {
            max-width: 900px;
            margin: auto;
            background: #fff;
            padding: 25px;
            border-radius: 10px;
            box-shadow: 0 5px 15px rgba(0,0,0,0.05);
        }

        .task-header-card {
            background: #f8f9fa;
            border-left: 4px solid #2c3e50;
            padding: 20px;
            margin-bottom: 30px;
            border-radius: 0 8px 8px 0;
        }

            .task-header-card h2 {
                margin: 0;
                color: #2c3e50;
                font-size: 1.5rem;
            }

        .task-metadata {
            display: flex;
            gap: 20px;
            margin-top: 10px;
            font-size: 13px;
            color: #666;
        }

            .task-metadata b {
                color: #333;
            }

        .comments-section {
            max-height: 500px;
            overflow-y: auto;
            padding: 10px;
            border: 1px solid #eee;
            border-radius: 8px;
            margin-bottom: 20px;
            background: #fdfdfd;
        }

        .comment-bubble {
            margin-bottom: 15px;
            padding: 12px 15px;
            border-radius: 15px;
            background: #fff;
            border: 1px solid #e9ecef;
            position: relative;
        }

        .comment-user {
            font-weight: bold;
            font-size: 12px;
            color: #2c3e50;
            display: block;
            margin-bottom: 5px;
        }

        .comment-text {
            font-size: 14px;
            color: #444;
            line-height: 1.4;
        }

        .comment-date {
            font-size: 10px;
            color: #999;
            display: block;
            text-align: right;
            margin-top: 5px;
        }

        .add-comment-box {
            background: #f1f3f5;
            padding: 20px;
            border-radius: 8px;
        }

            .add-comment-box label {
                display: block;
                font-size: 12px;
                font-weight: bold;
                color: #495057;
                margin-bottom: 8px;
            }

        textarea {
            width: 100%;
            padding: 12px;
            border: 1px solid #ced4da;
            border-radius: 6px;
            font-size: 14px;
            resize: vertical;
            min-height: 100px;
            box-sizing: border-box;
        }

        .action-bar {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-top: 10px;
        }

        .empty-state {
            text-align: center;
            color: #adb5bd;
            padding: 40px 0;
            font-style: italic;
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="container">
        <div style="margin-bottom: 15px;">
            <button id="btnBack" type="button" onclick="history.back()">Back to Tasks</button>
        </div>

        <div class="task-header-card">
            <h2 id="lblTaskTitle">Loading task...</h2>
            <div class="task-metadata">
                <span>Project: <b id="lblProjectName">---</b></span>
                <span>Assigned to: <b id="lblAssignedUser">---</b></span>
            </div>
        </div>

        <h3 style="color: #495057; font-size: 16px;">Activity log</h3>

        <div id="commentsContainer" class="comments-section">
            <div class="empty-state">No comments yet. Be the first to write!</div>
        </div>

        <div class="add-comment-box">
            <label for="txtNewComment">Add a comment</label>
            <textarea id="txtNewComment" placeholder="Write your update or question here..."></textarea>
            <div class="action-bar">
                <span style="font-size: 11px; color: #6c757d;">Your comment will be visible to all project members.</span>
                <button id="btnSendComment" type="button">Post Comment</button>
            </div>
        </div>
    </div>

    <script>
        const taskId = <%= Request.QueryString["taskId"] ?? "0" %>;

        $(document).ready(function () {
            $("#btnBack").button({ icon: "ui-icon-caret-1-w" });
            $("#btnSendComment").button({ icon: "ui-icon-comment" }).click(postComment);

            if (taskId > 0) {
                loadTaskHeader();
                loadComments();
            } else {
                alert("Invalid Task ID");
                window.location.href = 'ProjectManagement.aspx';
            }
        });

        function loadTaskHeader() {
            $.ajax({
                type: "POST",
                url: "TaskComments.aspx/GetTaskHeader",
                data: JSON.stringify({ taskId: taskId }),
                contentType: "application/json; charset=utf-8",
                success: function (r) {
                    if (r.d) {
                        $("#lblTaskTitle").text(r.d.Title);
                        $("#lblProjectName").text(r.d.ProjectName);
                        $("#lblAssignedUser").text(r.d.AssignedUserName);
                    }
                }
            });
        }

        function loadComments() {
            $.ajax({
                type: "POST",
                url: "TaskComments.aspx/GetComments",
                data: JSON.stringify({ taskId: taskId }),
                contentType: "application/json; charset=utf-8",
                success: function (r) {
                    let html = "";
                    if (r.d && r.d.length > 0) {
                        r.d.forEach(c => {
                            html += `
                        <div class="comment-bubble">
                            <span class="comment-user">${c.UserFullName} (@${c.Username})</span>
                            <div class="comment-text">${c.CommentText.replace(/\n/g, '<br/>')}</div>
                            <span class="comment-date">${c.FormattedDate}</span>
                        </div>`;
                        });
                    } else {
                        html = '<div class="empty-state">No comments yet.</div>';
                    }
                    $("#commentsContainer").html(html);
                    $("#commentsContainer").scrollTop($("#commentsContainer")[0].scrollHeight);
                }
            });
        }

        function postComment() {
            const text = $("#txtNewComment").val().trim();
            if (!text) {
                $("#txtNewComment").effect("highlight", { color: "#f8d7da" }, 1000);
                return;
            }

            $("#btnSendComment").button("disable");

            const comment = {
                TaskId: taskId,
                CommentText: text
            };

            $.ajax({
                type: "POST",
                url: "TaskComments.aspx/SaveComment",
                data: JSON.stringify({ comment: comment }),
                contentType: "application/json; charset=utf-8",
                success: function (r) {
                    if (r.d) {
                        $("#txtNewComment").val("");
                        loadComments();
                    } else {
                        alert("Error posting comment.");
                    }
                },
                complete: () => $("#btnSendComment").button("enable")
            });
        }
    </script>
</asp:Content>

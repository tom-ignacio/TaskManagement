<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Login.aspx.cs" Inherits="TaskManagement.Web.Pages.Auth.Login" %>

<!DOCTYPE html>
<html>
<head>
    <title>Task Manager - Sign In</title>
    <link href="../../Content/jquery-ui.min.css" rel="stylesheet" />
    <style>
        body {
            font-family: 'Segoe UI', sans-serif;
            background-color: #f0f2f5;
            display: flex;
            justify-content: center;
            align-items: center;
            height: 100vh;
            margin: 0;
        }

        .login-box {
            background: white;
            padding: 40px;
            border-radius: 8px;
            box-shadow: 0 4px 15px rgba(0,0,0,0.1);
            width: 350px;
        }

        h2 {
            text-align: center;
            color: #007bff;
            margin-bottom: 30px;
            font-weight: 500;
        }

        .field-wrapper {
            margin-bottom: 20px;
        }

        label {
            display: block;
            margin-bottom: 8px;
            font-weight: bold;
            font-size: 0.9em;
            color: #555;
        }

        input[type="text"], input[type="password"] {
            width: 100%;
            padding: 12px;
            border: 1px solid #ccc;
            border-radius: 4px;
            box-sizing: border-box;
            font-size: 14px;
        }

            input[type="text"]:focus, input[type="password"]:focus {
                border-color: #007bff;
                outline: none;
            }

        #btnSignIn {
            width: 100%;
            padding: 12px;
            margin-top: 10px;
        }

        #msg {
            color: #d9534f;
            text-align: center;
            margin-top: 15px;
            font-size: 0.9em;
            font-weight: bold;
        }
    </style>
</head>
<body>
    <div class="login-box">
        <h2>Sign In</h2>

        <div class="field-wrapper">
            <label for="txtUser">Username</label>
            <input type="text" id="txtUser" placeholder="Enter your username" title="Please enter your account username" />
        </div>

        <div class="field-wrapper">
            <label for="txtPass">Password</label>
            <input type="password" id="txtPass" placeholder="Enter your password" title="Please enter your secure password" />
        </div>

        <button type="button" id="btnSignIn">Login</button>

        <div id="msg"></div>
    </div>

    <script src="../../Scripts/jquery.min.js"></script>
    <script src="../../Scripts/jquery-ui.min.js"></script>
    <script>
        $(document).ready(function () {
            $(document).tooltip();

            $("#btnSignIn").button({
                icon: "ui-icon-key"
            });

            $("#btnSignIn").click(function () {
                var payload = {
                    user: $("#txtUser").val(),
                    pass: $("#txtPass").val()
                };

                $("#msg").text("");

                $.ajax({
                    type: "POST",
                    url: "Login.aspx/LoginUser",
                    data: JSON.stringify(payload),
                    contentType: "application/json; charset=utf-8",
                    dataType: "json",
                    success: function (response) {
                        if (response.d.success) {
                            window.location.href = "../Management/ProjectManagement.aspx";
                        } else {
                            $("#msg").text(response.d.message).effect("shake", { times: 2, distance: 5 }, 300);
                        }
                    },
                    error: function () {
                        $("#msg").text("An error occurred. Please try again.");
                    }
                });
            });

            $(document).keypress(function (e) {
                if (e.which == 13) {
                    $("#btnSignIn").click();
                }
            });
        });
    </script>
</body>
</html>

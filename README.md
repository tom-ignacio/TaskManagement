# Task Management System

A task management system built with **ASP.NET Web Forms**, utilizing **ADO.NET** and **jQuery UI**.

## Technical Stack

  * **Backend:** C\# / ASP.NET Web Forms (.NET Framework 4.5.2).
  * **Frontend:** jQuery, jQuery UI, CSS.
  * **Database:** SQL Server 2019 using **ADO.NET** (SqlCommand, SqlDataReader).
  * **Reporting:** Microsoft RDLC Report Designer.

-----

## Installation & Setup

Follow these steps to get the project running on your local machine:

### 1\. Database Configuration

Open **SQL Server Management Studio (SSMS)** and execute the following script to initialize the database, tables, and seed data:

```sql
CREATE DATABASE TaskManagementDB;
GO
USE TaskManagementDB;
GO

-- Core Catalogs
CREATE TABLE Genders (
    GenderId INT IDENTITY(1,1) PRIMARY KEY,
    Name VARCHAR(50) NOT NULL
);

CREATE TABLE MaritalStatuses (
    MaritalStatusId INT IDENTITY(1,1) PRIMARY KEY,
    Name VARCHAR(50) NOT NULL
);

CREATE TABLE Roles (
    RoleId INT IDENTITY(1,1) PRIMARY KEY,
    Name VARCHAR(50) NOT NULL
);

-- Users
CREATE TABLE Users (
    UserId INT IDENTITY(1,1) PRIMARY KEY,
    FirstName VARCHAR(100) NOT NULL,
    LastName VARCHAR(100) NOT NULL,
    IdentityCard VARCHAR(20) UNIQUE NOT NULL,
    BirthDate DATE NOT NULL,
    GenderId INT FOREIGN KEY REFERENCES Genders(GenderId),
    MaritalStatusId INT FOREIGN KEY REFERENCES MaritalStatuses(MaritalStatusId),
    RoleId INT FOREIGN KEY REFERENCES Roles(RoleId),
    Username VARCHAR(50) UNIQUE NOT NULL,
    Password VARCHAR(255) NOT NULL,
    IsActive BIT DEFAULT 1
);

-- Projects & Tasks
CREATE TABLE Projects (
    ProjectId INT IDENTITY(1,1) PRIMARY KEY,
    Name VARCHAR(150) NOT NULL,
    Description VARCHAR(MAX),
    IsActive BIT DEFAULT 1
);

CREATE TABLE Tasks (
    TaskId INT IDENTITY(1,1) PRIMARY KEY,
    ProjectId INT FOREIGN KEY REFERENCES Projects(ProjectId),
    AssignedToUserId INT NULL FOREIGN KEY REFERENCES Users(UserId),
    Title VARCHAR(150) NOT NULL,
    Description VARCHAR(MAX),
    Status VARCHAR(50) DEFAULT 'Pending',
    IsActive BIT DEFAULT 1
);

CREATE TABLE TaskComments (
    CommentId INT IDENTITY(1,1) PRIMARY KEY,
    TaskId INT FOREIGN KEY REFERENCES Tasks(TaskId),
    UserId INT FOREIGN KEY REFERENCES Users(UserId),
    CommentText VARCHAR(MAX) NOT NULL,
    CreatedAt DATETIME DEFAULT GETDATE()
);

-- Seed Data
INSERT INTO Genders (Name) VALUES ('Male'), ('Female'), ('Other');
INSERT INTO MaritalStatuses (Name) VALUES ('Single'), ('Married'), ('Divorced'), ('Widowed');
INSERT INTO Roles (Name) VALUES ('Administrator'), ('Project Manager'), ('Developer');

-- Default Admin User (Password: 123456)
INSERT INTO Users (FirstName, LastName, IdentityCard, BirthDate, GenderId, MaritalStatusId, RoleId, Username, Password)
VALUES ('Maria', 'Lopez', '123456789', '1999-01-01', 1, 1, 1, 'admin', '$2a$11$Z1usOfSjtTZkGoYRwh9cvuhoHxdeut0Uo4Yca0qofVAoa2d2nw9Oe');
```

### 2\. Project Configuration

1.  Clone the repository and open the solution in **Visual Studio 2015**.
2.  Locate the `Web.config` file in the web project.
3.  Update the connection string to match your local SQL Server instance:

<!-- end list -->

```xml
<connectionStrings>
  <add name="DbConnectionString" 
       connectionString="Data Source=YOUR_SERVER_NAME;Initial Catalog=TaskManagementDB;Integrated Security=True" 
       providerName="System.Data.SqlClient" />
</connectionStrings>
```

### 3\. Running the Application

1.  Ensure you have the **Microsoft Report Viewer Runtime** installed for report generation.
2.  Set the web project as the **Startup Project**.
3.  Press `F5` to build and run the application.
4.  Log in using the default credentials:
      * **Username:** `admin`
      * **Password:** `123456`

-----

## Project Structure

  * **TaskManagement.Web:** Presentation layer containing ASPX pages, assets, and scripts.
  * **TaskManagement.DAL:** Data Access Layer, responsible for all database interactions.
  * **TaskManagement.BLL:** Business Logic Layer for services and validation rules.
  * **TaskManagement.Entities:** Data models and entity definitions.

-----

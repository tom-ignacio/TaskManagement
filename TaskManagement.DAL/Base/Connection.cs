using System;
using System.Configuration;
using System.Data.SqlClient;

namespace TaskManagement.DAL
{
    public class Connection
    {
        public static SqlConnection GetConnection()
        {
            string connStr = ConfigurationManager.ConnectionStrings["DbConnectionString"].ConnectionString;
            return new SqlConnection(connStr);
        }
    }
}
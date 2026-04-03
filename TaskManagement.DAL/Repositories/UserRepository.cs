using System;
using System.Collections.Generic;
using System.Data.SqlClient;
using TaskManagement.Entities.Models;
using TaskManagement.DAL;

public class UserRepository
{
    public List<User> GetAll()
    {
        var list = new List<User>();
        using (var cn = Connection.GetConnection())
        {
            string sql = @"SELECT u.*, r.Name as RoleName FROM Users u 
                       INNER JOIN Roles r ON u.RoleId = r.RoleId WHERE u.IsActive = 1";
            var cmd = new SqlCommand(sql, cn);
            cn.Open();
            using (var dr = cmd.ExecuteReader())
            {
                while (dr.Read())
                {
                    list.Add(new User
                    {
                        UserId = (int)dr["UserId"],
                        FirstName = dr["FirstName"].ToString(),
                        LastName = dr["LastName"].ToString(),
                        IdentityCard = dr["IdentityCard"].ToString(),
                        Username = dr["Username"].ToString(),
                        RoleName = dr["RoleName"].ToString(),
                        BirthDate = dr["BirthDate"] != DBNull.Value ? (DateTime)dr["BirthDate"] : DateTime.MinValue,
                        GenderId = dr["GenderId"] != DBNull.Value ? (int)dr["GenderId"] : 0,
                        MaritalStatusId = dr["MaritalStatusId"] != DBNull.Value ? (int)dr["MaritalStatusId"] : 0,
                        RoleId = (int)dr["RoleId"]
                    });
                }
            }
        }
        return list;
    }

    public User GetById(int id)
    {
        using (var cn = Connection.GetConnection())
        {
            var cmd = new SqlCommand("SELECT * FROM Users WHERE UserId = @id", cn);
            cmd.Parameters.AddWithValue("@id", id);
            cn.Open();
            using (var dr = cmd.ExecuteReader())
            {
                if (dr.Read()) return new User
                {
                    UserId = (int)dr["UserId"],
                    FirstName = dr["FirstName"].ToString(),
                    LastName = dr["LastName"].ToString(),
                    IdentityCard = dr["IdentityCard"].ToString(),
                    BirthDate = Convert.ToDateTime(dr["BirthDate"]),
                    GenderId = (int)dr["GenderId"],
                    MaritalStatusId = (int)dr["MaritalStatusId"],
                    RoleId = (int)dr["RoleId"],
                    Username = dr["Username"].ToString()
                };
            }
        }
        return null;
    }

    public void Save(User u)
    {
        using (var cn = Connection.GetConnection())
        {
            string sql = u.UserId > 0
                ? "UPDATE Users SET FirstName=@fn, LastName=@ln, IdentityCard=@ic, BirthDate=@bd, GenderId=@gi, MaritalStatusId=@ms, RoleId=@ri, Username=@un WHERE UserId=@id"
                : "INSERT INTO Users (FirstName, LastName, IdentityCard, BirthDate, GenderId, MaritalStatusId, RoleId, Username, Password, IsActive) VALUES (@fn, @ln, @ic, @bd, @gi, @ms, @ri, @un, @pw, 1)";

            var cmd = new SqlCommand(sql, cn);
            cmd.Parameters.AddWithValue("@fn", u.FirstName);
            cmd.Parameters.AddWithValue("@ln", u.LastName);
            cmd.Parameters.AddWithValue("@ic", u.IdentityCard);
            cmd.Parameters.AddWithValue("@bd", u.BirthDate);
            cmd.Parameters.AddWithValue("@gi", u.GenderId);
            cmd.Parameters.AddWithValue("@ms", u.MaritalStatusId);
            cmd.Parameters.AddWithValue("@ri", u.RoleId);
            cmd.Parameters.AddWithValue("@un", u.Username);
            if (u.UserId > 0)
            {
                cmd.Parameters.AddWithValue("@id", u.UserId);
            }
            else
            {
                string hashedPassword = BCrypt.Net.BCrypt.HashPassword(u.Password);
                cmd.Parameters.AddWithValue("@pw", hashedPassword);
            }

            cn.Open();
            cmd.ExecuteNonQuery();
        }
    }

    public void Delete(int id)
    {
        using (var cn = Connection.GetConnection())
        {
            var cmd = new SqlCommand("UPDATE Users SET IsActive = 0 WHERE UserId = @id", cn);
            cmd.Parameters.AddWithValue("@id", id);
            cn.Open();
            cmd.ExecuteNonQuery();
        }
    }

    public User Login(string user, string pass)
    {
        using (var cn = Connection.GetConnection())
        {
            var cmd = new SqlCommand("SELECT UserId, Username, Password, RoleId FROM Users WHERE Username=@u AND IsActive=1", cn);
            cmd.Parameters.AddWithValue("@u", user);

            cn.Open();
            using (var dr = cmd.ExecuteReader())
            {
                if (dr.Read())
                {
                    string hashedPass = dr["Password"].ToString();

                    if (BCrypt.Net.BCrypt.Verify(pass, hashedPass))
                    {
                        return new User
                        {
                            UserId = (int)dr["UserId"],
                            Username = dr["Username"].ToString(),
                            RoleId = (int)dr["RoleId"]
                        };
                    }
                }
            }
        }
        return null;
    }

    public List<CatalogItem> GetCatalog(string table)
    {
        var list = new List<CatalogItem>();
        string idColumn = "Id";

        if (table == "Genders") idColumn = "GenderId";
        else if (table == "Roles") idColumn = "RoleId";
        else if (table == "MaritalStatuses") idColumn = "MaritalStatusId";

        using (var cn = Connection.GetConnection())
        {
            string sql = $"SELECT {idColumn} AS Id, Name FROM {table}";
            var cmd = new SqlCommand(sql, cn);

            cn.Open();
            using (var dr = cmd.ExecuteReader())
            {
                while (dr.Read())
                {
                    list.Add(new CatalogItem
                    {
                        Id = Convert.ToInt32(dr["Id"]),
                        Name = dr["Name"].ToString()
                    });
                }
            }
        }
        return list;
    }
}
using System;
using System.Collections.Generic;
using System.Data.SqlClient;
using TaskManagement.DAL;
using TaskManagement.Entities.Models;

public class ProjectRepository
{
    public List<Project> GetAll()
    {
        var list = new List<Project>();
        using (var cn = Connection.GetConnection())
        {
            var cmd = new SqlCommand("SELECT ProjectId, Name, Description FROM Projects WHERE IsActive = 1", cn);
            cn.Open();
            using (var dr = cmd.ExecuteReader())
            {
                while (dr.Read())
                {
                    list.Add(new Project
                    {
                        ProjectId = (int)dr["ProjectId"],
                        Name = dr["Name"].ToString(),
                        Description = dr["Description"].ToString()
                    });
                }
            }
        }
        return list;
    }

    public Project GetById(int id)
    {
        using (var cn = Connection.GetConnection())
        {
            var cmd = new SqlCommand("SELECT ProjectId, Name, Description FROM Projects WHERE ProjectId = @id AND IsActive = 1", cn);
            cmd.Parameters.AddWithValue("@id", id);
            cn.Open();
            using (var dr = cmd.ExecuteReader())
            {
                if (dr.Read())
                {
                    return new Project
                    {
                        ProjectId = (int)dr["ProjectId"],
                        Name = dr["Name"].ToString(),
                        Description = dr["Description"].ToString()
                    };
                }
            }
        }
        return null;
    }

    public void Save(Project p)
    {
        using (var cn = Connection.GetConnection())
        {
            string sql = p.ProjectId > 0
                ? "UPDATE Projects SET Name=@n, Description=@d WHERE ProjectId=@id"
                : "INSERT INTO Projects (Name, Description, IsActive) VALUES (@n, @d, 1)";

            var cmd = new SqlCommand(sql, cn);
            cmd.Parameters.AddWithValue("@n", p.Name);
            cmd.Parameters.AddWithValue("@d", (object)p.Description ?? DBNull.Value);
            if (p.ProjectId > 0) cmd.Parameters.AddWithValue("@id", p.ProjectId);

            cn.Open();
            cmd.ExecuteNonQuery();
        }
    }

    public void Delete(int id)
    {
        using (var cn = Connection.GetConnection())
        {
            var cmd = new SqlCommand("UPDATE Projects SET IsActive = 0 WHERE ProjectId = @id", cn);
            cmd.Parameters.AddWithValue("@id", id);
            cn.Open();
            cmd.ExecuteNonQuery();
        }
    }
}
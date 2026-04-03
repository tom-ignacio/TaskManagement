using System;
using System.Collections.Generic;
using System.Data.SqlClient;
using TaskManagement.DAL;
using TaskManagement.Entities.Models;

public class TaskRepository
{
    public List<TaskItem> GetAll()
    {
        var list = new List<TaskItem>();
        using (var cn = Connection.GetConnection())
        {
            string sql = @"SELECT t.TaskId, t.ProjectId, t.AssignedToUserId, t.Title, 
                                  t.Description, t.Status, u.Username as AssignedUserName 
                           FROM Tasks t 
                           LEFT JOIN Users u ON t.AssignedToUserId = u.UserId 
                           WHERE t.IsActive = 1";

            var cmd = new SqlCommand(sql, cn);
            cn.Open();
            using (var dr = cmd.ExecuteReader())
            {
                while (dr.Read())
                {
                    list.Add(new TaskItem
                    {
                        TaskId = (int)dr["TaskId"],
                        ProjectId = (int)dr["ProjectId"],
                        AssignedToUserId = dr["AssignedToUserId"] == DBNull.Value ? (int?)null : (int)dr["AssignedToUserId"],
                        Title = dr["Title"].ToString(),
                        Description = dr["Description"].ToString(),
                        Status = dr["Status"].ToString(),
                        AssignedUserName = dr["AssignedUserName"] == DBNull.Value ? "unassigned" : dr["AssignedUserName"].ToString()
                    });
                }
            }
        }
        return list;
    }

    public List<TaskItem> GetByProject(int projectId)
    {
        var list = new List<TaskItem>();
        using (var cn = Connection.GetConnection())
        {
            string sql = @"SELECT t.*, u.Username as AssignedUserName 
                           FROM Tasks t 
                           LEFT JOIN Users u ON t.AssignedToUserId = u.UserId 
                           WHERE t.ProjectId = @pid AND t.IsActive = 1";

            var cmd = new SqlCommand(sql, cn);
            cmd.Parameters.AddWithValue("@pid", projectId);
            cn.Open();
            using (var dr = cmd.ExecuteReader())
            {
                while (dr.Read())
                {
                    list.Add(new TaskItem
                    {
                        TaskId = (int)dr["TaskId"],
                        ProjectId = (int)dr["ProjectId"],
                        AssignedToUserId = dr["AssignedToUserId"] == DBNull.Value ? (int?)null : (int)dr["AssignedToUserId"],
                        Title = dr["Title"].ToString(),
                        Description = dr["Description"].ToString(),
                        Status = dr["Status"].ToString(),
                        AssignedUserName = dr["AssignedUserName"] == DBNull.Value ? "unassigned" : dr["AssignedUserName"].ToString()
                    });
                }
            }
        }
        return list;
    }

    public void Save(TaskItem t)
    {
        using (var cn = Connection.GetConnection())
        {
            string sql = t.TaskId > 0
                ? "UPDATE Tasks SET ProjectId=@pid, AssignedToUserId=@uid, Title=@title, Description=@desc, Status=@status WHERE TaskId=@id"
                : "INSERT INTO Tasks (ProjectId, AssignedToUserId, Title, Description, Status, IsActive) VALUES (@pid, @uid, @title, @desc, @status, 1)";

            var cmd = new SqlCommand(sql, cn);
            cmd.Parameters.AddWithValue("@pid", t.ProjectId);
            cmd.Parameters.AddWithValue("@uid", (object)t.AssignedToUserId ?? DBNull.Value);
            cmd.Parameters.AddWithValue("@title", t.Title);
            cmd.Parameters.AddWithValue("@desc", (object)t.Description ?? DBNull.Value);
            cmd.Parameters.AddWithValue("@status", t.Status ?? "Pending");

            if (t.TaskId > 0) cmd.Parameters.AddWithValue("@id", t.TaskId);

            cn.Open();
            cmd.ExecuteNonQuery();
        }
    }

    public void Delete(int id)
    {
        using (var cn = Connection.GetConnection())
        {
            var cmd = new SqlCommand("UPDATE Tasks SET IsActive = 0 WHERE TaskId = @id", cn);
            cmd.Parameters.AddWithValue("@id", id);
            cn.Open();
            cmd.ExecuteNonQuery();
        }
    }
}
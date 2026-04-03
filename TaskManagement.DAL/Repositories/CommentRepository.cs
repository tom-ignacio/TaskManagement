using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using TaskManagement.DAL;
using TaskManagement.Entities.Models;

public class CommentRepository
{
    public List<Comment> GetByTask(int taskId)
    {
        var list = new List<Comment>();
        using (var cn = Connection.GetConnection())
        {
            string sql = @"SELECT c.CommentId, c.TaskId, c.UserId, c.CommentText, c.CreatedAt, 
                                   u.Username, u.FirstName, u.LastName
                           FROM TaskComments c 
                           INNER JOIN Users u ON c.UserId = u.UserId 
                           WHERE c.TaskId = @tid 
                           ORDER BY c.CreatedAt ASC";

            var cmd = new SqlCommand(sql, cn);
            cmd.Parameters.AddWithValue("@tid", taskId);
            cn.Open();
            using (var dr = cmd.ExecuteReader())
            {
                while (dr.Read())
                {
                    list.Add(new Comment
                    {
                        CommentId = (int)dr["CommentId"],
                        TaskId = (int)dr["TaskId"],
                        UserId = (int)dr["UserId"],
                        CommentText = dr["CommentText"].ToString(),
                        CreatedAt = Convert.ToDateTime(dr["CreatedAt"]),
                        Username = dr["Username"].ToString(),
                        FirstName = dr["FirstName"].ToString(),
                        LastName = dr["LastName"].ToString()
                    });
                }
            }
        }
        return list;
    }

    public void Add(Comment c)
    {
        using (var cn = Connection.GetConnection())
        {
            string sql = @"INSERT INTO TaskComments (TaskId, UserId, CommentText, CreatedAt) 
                           VALUES (@tid, @uid, @text, GETDATE())";

            var cmd = new SqlCommand(sql, cn);
            cmd.Parameters.AddWithValue("@tid", c.TaskId);
            cmd.Parameters.AddWithValue("@uid", c.UserId);
            cmd.Parameters.AddWithValue("@text", c.CommentText);

            cn.Open();
            cmd.ExecuteNonQuery();
        }
    }

    public TaskItem GetTaskHeader(int taskId)
    {
        TaskItem task = null;
        using (var cn = Connection.GetConnection())
        {
            string sql = @"SELECT t.Title, p.Name as ProjectName, u.Username as AssignedUserName
                           FROM Tasks t
                           INNER JOIN Projects p ON t.ProjectId = p.ProjectId
                           LEFT JOIN Users u ON t.AssignedToUserId = u.UserId
                           WHERE t.TaskId = @id";

            var cmd = new SqlCommand(sql, cn);
            cmd.Parameters.AddWithValue("@id", taskId);
            cn.Open();
            using (var dr = cmd.ExecuteReader())
            {
                if (dr.Read())
                {
                    task = new TaskItem
                    {
                        Title = dr["Title"].ToString(),
                        ProjectName = dr["ProjectName"].ToString(),
                        AssignedUserName = dr["AssignedUserName"] == DBNull.Value ? "unassigned" : dr["AssignedUserName"].ToString()
                    };
                }
            }
        }
        return task;
    }
}
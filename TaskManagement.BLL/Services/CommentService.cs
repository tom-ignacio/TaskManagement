using System;
using System.Collections.Generic;
using TaskManagement.DAL;
using TaskManagement.Entities.Models;

namespace TaskManagement.BLL.Services
{
    public class CommentService
    {
        private readonly CommentRepository _repo = new CommentRepository();

        public List<Comment> GetCommentsByTask(int taskId)
        {
            if (taskId <= 0) return new List<Comment>();

            return _repo.GetByTask(taskId);
        }

        public void AddComment(Comment c)
        {
            if (string.IsNullOrWhiteSpace(c.CommentText))
            {
                throw new Exception("Comment cannot be empty.");
            }

            if (c.TaskId <= 0 || c.UserId <= 0)
            {
                throw new Exception("Invalid task or user reference.");
            }

            _repo.Add(c);
        }

        public TaskItem GetTaskHeader(int taskId)
        {
            if (taskId <= 0) return null;

            return _repo.GetTaskHeader(taskId);
        }
    }
}
using System.Collections.Generic;
using TaskManagement.DAL;
using TaskManagement.Entities.Models;

namespace TaskManagement.BLL.Services
{
    public class TaskService
    {
        private readonly TaskRepository _repo = new TaskRepository();

        public List<TaskItem> GetAllTasks()
        {
            return _repo.GetAll();
        }

        public List<TaskItem> GetTasksByProject(int projectId)
        {
            if (projectId <= 0) return new List<TaskItem>();

            return _repo.GetByProject(projectId);
        }

        public void SaveTask(TaskItem t)
        {
            if (string.IsNullOrWhiteSpace(t.Title))
            {
                throw new System.Exception("Please insert a title...");
            }

            _repo.Save(t);
        }

        public void RemoveTask(int id)
        {
            if (id > 0)
            {
                _repo.Delete(id);
            }
        }
    }
}
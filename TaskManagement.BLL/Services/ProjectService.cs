using System.Collections.Generic;
using TaskManagement.Entities;
using TaskManagement.DAL;
using TaskManagement.Entities.Models;

namespace TaskManagement.BLL.Services
{
    public class ProjectService
    {
        private readonly ProjectRepository _repo = new ProjectRepository();

        public List<Project> GetActiveProjects()
        {
            return _repo.GetAll();
        }

        public Project GetProject(int id)
        {
            return _repo.GetById(id);
        }

        public void SaveProject(Project p)
        {
            _repo.Save(p);
        }

        public void RemoveProject(int id)
        {
            _repo.Delete(id);
        }
    }
}
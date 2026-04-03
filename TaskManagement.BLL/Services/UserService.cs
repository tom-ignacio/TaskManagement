using TaskManagement.Entities.Models;
using TaskManagement.DAL;
using System.Data;
using System.Linq;
using System.Collections.Generic;

namespace TaskManagement.BLL.Services
{
    public class UserService
    {
        private readonly UserRepository _repo = new UserRepository();

        public List<User> GetActiveUsers() => _repo.GetAll();
        public User GetUser(int id) => _repo.GetById(id);
        public void SaveUser(User u) => _repo.Save(u);
        public void RemoveUser(int id) => _repo.Delete(id);
        public User Authenticate(string u, string p) => _repo.Login(u, p);

        public object GetFormCatalogs()
        {
            return new
            {
                genders = _repo.GetCatalog("Genders"),
                statuses = _repo.GetCatalog("MaritalStatuses"),
                roles = _repo.GetCatalog("Roles")
            };
        }
    }
}
using System;

namespace TaskManagement.Entities.Models
{
    public class User
    {
        public int UserId { get; set; }
        public string FirstName { get; set; }
        public string LastName { get; set; }
        public string IdentityCard { get; set; }
        public DateTime BirthDate { get; set; }
        public int GenderId { get; set; }
        public int MaritalStatusId { get; set; }
        public int RoleId { get; set; }
        public string Username { get; set; }
        public string Password { get; set; }
        public string RoleName { get; set; }
        public string GenderName { get; set; }
        public string MaritalStatusName { get; set; }
        public bool IsActive { get; set; }
    }

    public class CatalogItem
    {
        public int Id { get; set; }
        public string Name { get; set; }
    }
}
using System;

namespace TaskManagement.Entities.Models
{
    public class Comment
    {
        public int CommentId { get; set; }
        public int TaskId { get; set; }
        public int UserId { get; set; }
        public string CommentText { get; set; }
        public DateTime CreatedAt { get; set; }

        public string FirstName { get; set; }
        public string LastName { get; set; }
        public string Username { get; set; }
        public string UserFullName
        {
            get { return $"{FirstName} {LastName}".Trim(); }
            set { }
        }
        public string FormattedDate
        {
            get { return CreatedAt.ToString("dd/MM/yyyy HH:mm"); }
            set { }
        }
    }
}
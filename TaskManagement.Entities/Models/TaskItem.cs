using System;

namespace TaskManagement.Entities.Models
{
    public class TaskItem
    {
        public int TaskId { get; set; }
        public int ProjectId { get; set; }
        public int? AssignedToUserId { get; set; }
        public string Title { get; set; }
        public string Description { get; set; }
        public string Status { get; set; }
        public bool IsActive { get; set; }

        public string ProjectName { get; set; }
        public string AssignedUserName { get; set; }
    }

}

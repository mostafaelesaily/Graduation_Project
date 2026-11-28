using MedLink.Domain.Entities.Common.Identity;
using System;

namespace MedLink.Application.Specifications.Users
{
    public class UserByIdSpecification : BaseSpecification<AppUser>
    {
        public UserByIdSpecification(string userId)
            : base(u => u.Id == userId)
        {
        }
    }
}
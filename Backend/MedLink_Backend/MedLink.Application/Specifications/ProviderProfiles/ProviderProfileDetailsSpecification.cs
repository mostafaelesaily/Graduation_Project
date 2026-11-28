using MedLink.Domain.Entities.Common;
using MedLink.Domain.Entities.Provider;
using System;

namespace MedLink.Application.Specifications.ProviderProfiles
{
    public class ProviderProfileDetailsSpecification : BaseSpecification<ProviderProfile>
    {
        public ProviderProfileDetailsSpecification(Guid providerProfileId)
            : base(p => p.Id == providerProfileId)
        {
            AddInclude(p => p.user);
            AddInclude(p => p.ProviderServices);
            AddInclude(p => p.ProviderLocations);
            AddInclude(p => p.ProviderAvailabilities);
            AddInclude(p => p.user.ProviderReviews);
            AddInclude(p => p.Bookings);
        }

        public ProviderProfileDetailsSpecification(string userId)
            : base(p => p.userId == userId)
        {
            AddInclude(p => p.user);
            AddInclude(p => p.ProviderServices);
            AddInclude(p => p.ProviderLocations);
            AddInclude(p => p.ProviderAvailabilities);
            AddInclude(p => p.user.ProviderReviews);
            AddInclude(p => p.Bookings);
        }
    }
}
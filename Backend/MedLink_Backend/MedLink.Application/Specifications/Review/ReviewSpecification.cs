using MedLink.Domain.Entities.Common;
using MedLink.Application.Specifications;

namespace MedLink.Application.Specifications.Review
{
    public class ReviewSpecification : BaseSpecification<Domain.Entities.Common.Review>
    {
        public ReviewSpecification() : base()
        {
            AddInclude(r => r.Patient);
            AddInclude(r => r.Provider);
            AddOrderByDescending(r => r.CreatedAt);
        }

        public ReviewSpecification(string patientId) : base(r => r.PatientId == patientId)
        {
            AddInclude(r => r.Patient);
            AddInclude(r => r.Provider);
            AddOrderByDescending(r => r.CreatedAt);
        }

        public ReviewSpecification(string patientId, int pageNumber, int pageSize)
            : base(r => r.PatientId == patientId)
        {
            AddInclude(r => r.Patient);
            AddInclude(r => r.Provider);
            AddOrderByDescending(r => r.CreatedAt);
            ApplyPaging(pageNumber, pageSize);
        }

        public ReviewSpecification(Guid bookingId, string patientId)
            : base(r => r.PatientId == patientId)
        {
            AddInclude(r => r.Patient);
            AddInclude(r => r.Provider);
        }
    }
}

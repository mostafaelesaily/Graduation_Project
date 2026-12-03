using MedLink.Application.Interfaces.Common;
using MedLink.Application.Services.Common;
using Microsoft.Extensions.DependencyInjection;

namespace MedLink.Application.Dependency_Injection
{
    public static class Review_Dependency_Injection
    {
        public static IServiceCollection AddReviewDI(this IServiceCollection services)
        {
            // Register services
            services.AddScoped<IReviewService, ReviewService>();

            return services;
        }
    }
}

using AutoMapper;
using MedLink.Application.DTOs.Common.ProviderDTOs.Locations;
using MedLink.Application.DTOs.Common.ProviderDTOs.Profile;
using MedLink.Application.DTOs.Common.ProviderDTOs.Services;
using MedLink.Application.Exceptions;
using MedLink.Application.Interfaces.Common;
using MedLink.Application.Services.Common;
using MedLink.Domain.Entities.Common.Identity;
using MedLink.Domain.Entities.Provider;
using MedLink.Domain.Enums;
using Microsoft.AspNetCore.Identity;
using Microsoft.Extensions.Logging;
using Moq;
using Xunit;

namespace MedLink.Test.Services
{
    public class ProviderProfileServiceTest
    {
        private readonly Mock<IUnitOfWork> unitOfWorkMock = new();
        private readonly Mock<IMapper> mapperMock = new();
        private readonly Mock<IGenaricRepo<ProviderProfile>> profileRepoMock = new();
        private readonly Mock<IGenaricRepo<ProviderLocations>> locationRepoMock = new();
        private readonly Mock<IGenaricRepo<ProviderService>> serviceRepoMock = new();
        private readonly Mock<UserManager<AppUser>> userManagerMock;

        private readonly ProviderProfileService sut;

        private static readonly Guid ProviderId = Guid.NewGuid();
        private const string ProviderUserId = "provider-user";

        public ProviderProfileServiceTest()
        {
            var storeMock = new Mock<IUserStore<AppUser>>();
            userManagerMock = new Mock<UserManager<AppUser>>(storeMock.Object, null!, null!, null!, null!, null!, null!, null!, null!);

            unitOfWorkMock.Setup(u => u.Repository<ProviderProfile>()).Returns(profileRepoMock.Object);
            unitOfWorkMock.Setup(u => u.Repository<ProviderLocations>()).Returns(locationRepoMock.Object);
            unitOfWorkMock.Setup(u => u.Repository<ProviderService>()).Returns(serviceRepoMock.Object);
            unitOfWorkMock.Setup(u => u.BeginTransactionAsync()).Returns(Task.CompletedTask);
            unitOfWorkMock.Setup(u => u.CommitTransactionAsync()).Returns(Task.CompletedTask);
            unitOfWorkMock.Setup(u => u.RollbackTransactionAsync()).Returns(Task.CompletedTask);
            unitOfWorkMock.Setup(u => u.SaveChangesAsync()).ReturnsAsync(1);

            userManagerMock.Setup(x => x.FindByIdAsync(ProviderUserId))
                .ReturnsAsync(new AppUser { Id = ProviderUserId, UserName = "existing-user", PhoneNumber = "123456" });

            sut = new ProviderProfileService(unitOfWorkMock.Object, mapperMock.Object, userManagerMock.Object);
        }

        private static ProviderProfile CreateProviderProfile()
        {
            return new ProviderProfile
            {
                Id = ProviderId,
                userId = ProviderUserId,
                ProviderType = ProviderType.Clinic,
                verificationStatus = VerificationStatus.Approved,
                user = new AppUser { Id = ProviderUserId, UserName = "existing-user", PhoneNumber = "123456" }
            };
        }

        [Fact]
        public async Task UpdateMyProfileAsync_IdentityFailure_DoesNotSaveChanges()
        {
            var profile = CreateProviderProfile();
            profileRepoMock.Setup(r => r.FindAsync(It.IsAny<ISpecification<ProviderProfile>>()))
                .ReturnsAsync(profile);
            userManagerMock.Setup(x => x.UpdateAsync(It.IsAny<AppUser>()))
                .ReturnsAsync(IdentityResult.Failed(new IdentityError { Description = "Invalid user name." }));

            var dto = new EditProviderProfileDto { Bio = "Updated bio" };

            await Assert.ThrowsAsync<BadRequestException>(() => sut.UpdateMyProfileAsync(ProviderUserId, dto));

            unitOfWorkMock.Verify(u => u.SaveChangesAsync(), Times.Never);
            unitOfWorkMock.Verify(u => u.RollbackTransactionAsync(), Times.Once);
        }

        [Fact]
        public async Task UpdateLocationAsync_AnotherProvidersLocation_ThrowsNotFound()
        {
            var profile = CreateProviderProfile();
            profileRepoMock.Setup(r => r.FindAsync(It.IsAny<ISpecification<ProviderProfile>>()))
                .ReturnsAsync(profile);

            var location = new ProviderLocations
            {
                Id = Guid.NewGuid(),
                ProviderProfileId = Guid.NewGuid(),
                Address = "Other address",
                PostalCode = "12345",
                ServicePhoneNumber = "123"
            };
            locationRepoMock.Setup(r => r.GetByIdAsync(location.Id))
                .ReturnsAsync(location);

            var dto = new EditProviderLocationDto
            {
                Address = "Updated address",
                PostalCode = "54321",
                ServicePhoneNumber = "999",
                IsActive = true
            };

            await Assert.ThrowsAsync<NotFoundException>(() =>
                sut.UpdateLocationAsync(ProviderUserId, location.Id, dto));

            locationRepoMock.Verify(r => r.Update(It.IsAny<ProviderLocations>()), Times.Never);
            unitOfWorkMock.Verify(u => u.SaveChangesAsync(), Times.Never);
        }

        [Fact]
        public async Task UpdateServiceAsync_AnotherProvidersService_ThrowsNotFound()
        {
            var profile = CreateProviderProfile();
            profileRepoMock.Setup(r => r.FindAsync(It.IsAny<ISpecification<ProviderProfile>>()))
                .ReturnsAsync(profile);

            var service = new ProviderService
            {
                Id = Guid.NewGuid(),
                ProviderProfileId = Guid.NewGuid(),
                ServiceName = "Other service"
            };
            serviceRepoMock.Setup(r => r.GetByIdAsync(service.Id))
                .ReturnsAsync(service);

            var dto = new EditProviderServiceDto
            {
                ServiceName = "Updated service",
                IsActive = true
            };

            await Assert.ThrowsAsync<NotFoundException>(() =>
                sut.UpdateServiceAsync(ProviderUserId, service.Id, dto));

            serviceRepoMock.Verify(r => r.Update(It.IsAny<ProviderService>()), Times.Never);
            unitOfWorkMock.Verify(u => u.SaveChangesAsync(), Times.Never);
        }
    }
}
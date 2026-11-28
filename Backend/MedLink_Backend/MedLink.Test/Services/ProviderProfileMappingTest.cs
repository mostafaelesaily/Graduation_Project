using AutoMapper;
using MedLink.Application.DTOs.Common.ProviderDTOs.Locations;
using System;
using MedLink.Application.DTOs.Common.ProviderDTOs.Profile;
using MedLink.Application.Mapping;
using MedLink.Domain.Entities.Common.Identity;
using MedLink.Domain.Entities.Provider;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Logging.Abstractions;
using Xunit;

namespace MedLink.Test.Services
{
    public class ProviderProfileMappingTest
    {
        private readonly IMapper mapper;

        public ProviderProfileMappingTest()
        {
            var configuration = new MapperConfiguration(cfg =>
            {
                cfg.AddProfile<ProviderMappingProfile>();
                cfg.AddProfile<UserMappingProfile>();
            }, NullLoggerFactory.Instance);

            mapper = configuration.CreateMapper();
        }

        [Fact]
        public void EditProviderProfileDto_NullUserNameAndPhoneNumber_PreservesExistingAppUserValues()
        {
            var user = new AppUser
            {
                Id = "user-1",
                UserName = "existing-user",
                PhoneNumber = "123456"
            };

            var dto = new EditProviderProfileDto
            {
                Bio = "Updated bio"
            };

            mapper.Map(dto, user);

            Assert.Equal("existing-user", user.UserName);
            Assert.Equal("123456", user.PhoneNumber);
        }

        [Fact]
        public void EditProviderProfileDto_NonNullUserNameAndPhoneNumber_MapsValues()
        {
            var user = new AppUser
            {
                Id = "user-1",
                UserName = "existing-user",
                PhoneNumber = "123456"
            };

            var dto = new EditProviderProfileDto
            {
                UserName = "new-user",
                PhoneNumber = "999999",
                Bio = "Updated bio"
            };

            mapper.Map(dto, user);

            Assert.Equal("new-user", user.UserName);
            Assert.Equal("999999", user.PhoneNumber);
        }

        [Fact]
        public void AddProviderLocationDto_MapsToProviderLocations_WithIsActiveTrue()
        {
            var dto = new AddProviderLocationDto
            {
                Address = "Test address",
                PostalCode = "12345",
                ServicePhoneNumber = "123"
            };

            var location = mapper.Map<ProviderLocations>(dto);

            Assert.True(location.IsActive);
        }

        [Fact]
        public void EditProviderLocationDto_MapsIsActive_ToExistingLocation()
        {
            var location = new ProviderLocations
            {
                Id = Guid.NewGuid(),
                ProviderProfileId = Guid.NewGuid(),
                Address = "Old address",
                PostalCode = "12345",
                ServicePhoneNumber = "123",
                IsActive = false
            };

            var dto = new EditProviderLocationDto
            {
                Address = "New address",
                PostalCode = "54321",
                ServicePhoneNumber = "999",
                IsActive = true
            };

            mapper.Map(dto, location);

            Assert.True(location.IsActive);
            Assert.Equal("New address", location.Address);
        }
    }
}
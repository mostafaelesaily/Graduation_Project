using MedLink.Application.Dependency_Injection;
using MedLink.Application.Interfaces.Common;
using MedLink.infrastructure.DependencyInjection;
using MedLink.Presentation.BackgroundServices;
using MedLink.Presentation.Extensions;
using MedLink.Presentation.Hubs;
using MedLink.Presentation.Middlewares;

var builder = WebApplication.CreateBuilder(args);

builder.Services.AddControllers();
builder.Services.AddSignalR();
builder.Services.AddScoped<INotificationSender, SignalRNotificationSender>();
builder.Services.AddHostedService<BookingExpirationBackgroundService>();

// CORS
builder.Services.AddCorsPolicy(builder.Configuration);

// Swagger
builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen();

builder.Services.AddPersistence(builder.Configuration);
builder.Services.AddIdentityServices(builder.Configuration);
builder.Services.AddMailService();
builder.Services.AddFileService();
builder.Services.AddCacheService(builder.Configuration);
builder.Services.AddGoogleAuthService();
builder.Services.AddGeminiMedicalSearchService();
builder.Services.AddGeminiChatbotService();
builder.Services.AddAppDI();
builder.Services.AddMedicalSearchDI();
builder.Services.AddChatbotDI();
builder.Services.AddReviewDI();

var app = builder.Build();

await app.SeedDatabaseAsync();

if (app.Environment.IsDevelopment())
{
    app.UseSwagger();
    app.UseSwaggerUI();
}

app.UseHttpsRedirection();
app.UseStaticFiles();

app.UseMiddleware<ExceptionMiddleware>();

app.UseRouting();

app.UseCors("ReactPolicy");

app.UseAuthentication();
app.UseAuthorization();

app.MapControllers();
app.MapHub<NotificationHub>("/hubs/notifications");

app.Run();

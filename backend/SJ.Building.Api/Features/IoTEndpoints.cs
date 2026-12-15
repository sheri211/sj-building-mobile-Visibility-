using Microsoft.AspNetCore.RateLimiting;
using System.Data;
using System.Security.Cryptography;
using System.Text;
using Microsoft.EntityFrameworkCore;
using SJ.Building.Api.Domain;
using SJ.Building.Api.Infrastructure;
namespace SJ.Building.Api.Features;
public static class IoTEndpoints
{
 public sealed record ReadingInput(string Metric,decimal Value,string Unit);
 public sealed record IngestInput(long Sequence,DateTimeOffset ObservedAt,List<ReadingInput> Readings);
 public static IEndpointRouteBuilder MapIoTEndpoints(this IEndpointRouteBuilder app)
 {
  var g=app.MapGroup("/api/v1/iot").WithTags("Smart Building").RequireRateLimiting("public-api");
  g.MapPost("/ingest",async(HttpContext context,IngestInput input,AppDbContext db)=>{
   if(!Guid.TryParse(context.Request.Headers["X-SJ-Device-Id"],out var deviceId))return Results.Unauthorized();
   var secret=context.Request.Headers["X-SJ-Device-Secret"].ToString();
   if(string.IsNullOrWhiteSpace(secret)||secret.Length>256)return Results.Unauthorized();
   var device=await db.RegisteredDevices.AsNoTracking().SingleOrDefaultAsync(x=>x.Id==deviceId&&x.IsEnabled);
   if(device is null||string.IsNullOrEmpty(device.SecretHash))return Results.Unauthorized();
   var supplied=Encoding.ASCII.GetBytes(Convert.ToHexString(SHA256.HashData(Encoding.UTF8.GetBytes(secret))));
   var expected=Encoding.ASCII.GetBytes(device.SecretHash);
   if(supplied.Length!=expected.Length||!CryptographicOperations.FixedTimeEquals(supplied,expected))return Results.Unauthorized();
   if(input.Sequence<=0||input.Readings is null||input.Readings.Count is <1 or >64)return Results.BadRequest(new{error="شماره توالی یا تعداد داده‌ها معتبر نیست."});
   if(input.ObservedAt<DateTimeOffset.UtcNow.AddHours(-24)||input.ObservedAt>DateTimeOffset.UtcNow.AddMinutes(5))return Results.BadRequest(new{error="زمان داده خارج از بازه مجاز است."});
   if(input.Readings.Any(x=>string.IsNullOrWhiteSpace(x.Metric)||x.Metric.Length>64||string.IsNullOrWhiteSpace(x.Unit)||x.Unit.Length>16)||input.Readings.Select(x=>x.Metric).Distinct(StringComparer.Ordinal).Count()!=input.Readings.Count)return Results.BadRequest(new{error="نام شاخص‌ها باید معتبر و در هر بسته یکتا باشند."});
   await using var tenant=await PostgresTenantSession.BeginAsync(db,device.OrganizationId,false,context.RequestAborted);
   await using var tx=await db.Database.BeginTransactionAsync(IsolationLevel.Serializable,context.RequestAborted);
   var current=await db.RegisteredDevices.SingleOrDefaultAsync(x=>x.Id==deviceId&&x.OrganizationId==device.OrganizationId&&x.IsEnabled);
   if(current is null)return Results.Unauthorized();
   if(input.Sequence<=current.LastSequence)return Results.Conflict(new{error="این بسته قبلاً دریافت شده یا شماره توالی قدیمی است."});
   current.LastSequence=input.Sequence;current.LastSeenAt=DateTimeOffset.UtcNow;
   foreach(var reading in input.Readings)db.DeviceTelemetry.Add(new DeviceTelemetry{OrganizationId=current.OrganizationId,BuildingId=current.BuildingId,DeviceId=current.Id,Sequence=input.Sequence,Metric=reading.Metric.Trim(),Value=reading.Value,Unit=reading.Unit.Trim(),ObservedAt=input.ObservedAt});
   await db.SaveChangesAsync(context.RequestAborted);
   await tx.CommitAsync(context.RequestAborted);
   return Results.Accepted(value:new{deviceId=current.Id,sequence=current.LastSequence,received=input.Readings.Count,receivedAt=current.LastSeenAt});
  }).AllowAnonymous();
  g.MapGet("/buildings/{buildingId:guid}/devices/{deviceId:guid}/telemetry",async(Guid buildingId,Guid deviceId,DateTimeOffset? from,ICurrentTenant tenant,AppDbContext db)=>{
   if(tenant.OrganizationId is not Guid org)return Results.Forbid();
   if(!await db.RegisteredDevices.AnyAsync(x=>x.Id==deviceId&&x.BuildingId==buildingId&&x.OrganizationId==org))return Results.NotFound();
   var start=from??DateTimeOffset.UtcNow.AddDays(-7);
   var readings=await db.DeviceTelemetry.AsNoTracking().Where(x=>x.OrganizationId==org&&x.BuildingId==buildingId&&x.DeviceId==deviceId&&x.ObservedAt>=start).OrderByDescending(x=>x.ObservedAt).Take(2000).ToListAsync();
   return Results.Ok(readings);
  }).RequireAuthorization(p=>p.RequireRole(Roles.Manager,Roles.Facilities,Roles.CompanyAdmin,Roles.SuperAdmin));
  return app;
 }
}

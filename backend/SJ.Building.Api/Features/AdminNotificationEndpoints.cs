using Microsoft.AspNetCore.RateLimiting;
using System.Security.Cryptography;
using System.Text;
using Microsoft.EntityFrameworkCore;
using SJ.Building.Api.Domain;
using SJ.Building.Api.Infrastructure;
namespace SJ.Building.Api.Features;
public static class AdminNotificationEndpoints {
 public sealed record OrganizationInput(string Name,string Slug);
 public sealed record DeviceInput(Guid BuildingId,string Name,string DeviceType,string ExternalDeviceId);
 public static IEndpointRouteBuilder MapAdminNotificationEndpoints(this IEndpointRouteBuilder app){
 var g=app.MapGroup("/api/v1").RequireAuthorization().WithTags("Administration and Notifications").RequireRateLimiting("public-api");
 g.MapGet("/sj/organizations",async(AppDbContext db)=>Results.Ok(await db.Organizations.AsNoTracking().OrderBy(x=>x.Name).Take(500).ToListAsync())).RequireAuthorization(p=>p.RequireRole(Roles.SuperAdmin));
 g.MapPost("/sj/organizations",async(OrganizationInput i,ICurrentTenant tenant,AppDbContext db)=>{if(string.IsNullOrWhiteSpace(i.Name)||string.IsNullOrWhiteSpace(i.Slug))return Results.BadRequest();var slug=i.Slug.Trim().ToLowerInvariant();if(await db.Organizations.AnyAsync(x=>x.Slug==slug))return Results.Conflict();if(tenant.UserId is not Guid adminId)return Results.Forbid();var o=new Organization{Name=i.Name.Trim(),Slug=slug};db.Organizations.Add(o);db.OrganizationMemberships.Add(new OrganizationMembership{OrganizationId=o.Id,UserId=adminId,Role=Roles.SuperAdmin});await db.SaveChangesAsync();return Results.Created($"/api/v1/sj/organizations/{o.Id}",o);}).RequireAuthorization(p=>p.RequireRole(Roles.SuperAdmin));
 g.MapGet("/notifications",async(ICurrentTenant t,AppDbContext db)=>t.OrganizationId is not Guid org||t.UserId is not Guid user?Results.Forbid():Results.Ok(await db.Notifications.AsNoTracking().Where(x=>x.OrganizationId==org&&x.UserId==user).OrderByDescending(x=>x.CreatedAt).Take(100).ToListAsync()));
 g.MapPost("/notifications/{id:guid}/read",async(Guid id,ICurrentTenant t,AppDbContext db)=>{if(t.OrganizationId is not Guid org||t.UserId is not Guid user)return Results.Forbid();var n=await db.Notifications.SingleOrDefaultAsync(x=>x.Id==id&&x.OrganizationId==org&&x.UserId==user);if(n is null)return Results.NotFound();n.ReadAt=DateTimeOffset.UtcNow;await db.SaveChangesAsync();return Results.NoContent();});
 g.MapPost("/devices",async(DeviceInput i,ICurrentTenant t,AppDbContext db)=>{if(t.OrganizationId is not Guid org)return Results.Forbid();if(!await db.Buildings.AnyAsync(x=>x.Id==i.BuildingId&&x.OrganizationId==org))return Results.NotFound();if(string.IsNullOrWhiteSpace(i.Name)||string.IsNullOrWhiteSpace(i.DeviceType)||string.IsNullOrWhiteSpace(i.ExternalDeviceId))return Results.BadRequest();var secret=Convert.ToBase64String(RandomNumberGenerator.GetBytes(32)).TrimEnd('=').Replace('+','-').Replace('/','_');var hash=Convert.ToHexString(SHA256.HashData(Encoding.UTF8.GetBytes(secret)));var d=new RegisteredDevice{OrganizationId=org,BuildingId=i.BuildingId,Name=i.Name.Trim(),DeviceType=i.DeviceType.Trim(),ExternalDeviceId=i.ExternalDeviceId.Trim(),SecretHash=hash};db.RegisteredDevices.Add(d);await db.SaveChangesAsync();return Results.Created($"/api/v1/devices/{d.Id}",new{id=d.Id,d.Name,d.DeviceType,d.ExternalDeviceId,deviceSecret=secret,secretNotice="این کلید فقط یک‌بار نمایش داده می‌شود؛ آن را در Firmware امن دستگاه ذخیره کنید."});}).RequireAuthorization(p=>p.RequireRole(Roles.Manager,Roles.Facilities,Roles.CompanyAdmin,Roles.SuperAdmin));
 g.MapGet("/buildings/{buildingId:guid}/devices",async(Guid buildingId,ICurrentTenant t,AppDbContext db)=>t.OrganizationId is not Guid org?Results.Forbid():Results.Ok(await db.RegisteredDevices.AsNoTracking().Where(x=>x.OrganizationId==org&&x.BuildingId==buildingId).ToListAsync()));
 return app;
 }
}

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
 g.MapGet("/company/portfolio",async(ICurrentTenant tenant,AppDbContext db)=>{if(tenant.OrganizationId is not Guid org)return Results.Forbid();var buildings=await db.Buildings.CountAsync(x=>x.OrganizationId==org&&x.IsActive);var units=await db.BuildingUnits.CountAsync(x=>x.OrganizationId==org&&x.IsActive);var openRequests=await db.MaintenanceRequests.CountAsync(x=>x.OrganizationId==org&&x.Status!="Closed"&&x.Status!="Cancelled");var balance=await db.LedgerEntries.Where(x=>x.OrganizationId==org).SumAsync(x=>(decimal?)(x.Debit-x.Credit))??0m;return Results.Ok(new{organizationId=org,buildings,units,openMaintenanceRequests=openRequests,receivableBalance=balance});}).RequireAuthorization(p=>p.RequireRole(Roles.CompanyAdmin,Roles.SuperAdmin));
  g.MapGet("/sj/overview",async(AppDbContext db)=>{var organizations=await db.Organizations.CountAsync(x=>x.IsActive);var buildings=await db.Buildings.CountAsync(x=>x.IsActive);var memberships=await db.OrganizationMemberships.CountAsync(x=>x.IsActive);var openRequests=await db.MaintenanceRequests.CountAsync(x=>x.Status!="Closed"&&x.Status!="Cancelled");return Results.Ok(new{activeOrganizations=organizations,activeBuildings=buildings,activeMemberships=memberships,openMaintenanceRequests=openRequests});}).RequireAuthorization(p=>p.RequireRole(Roles.SuperAdmin));
  g.MapGet("/dashboard/summary",async(ICurrentTenant t,AppDbContext db)=>{
   if(t.OrganizationId is not Guid org||t.UserId is not Guid user)return Results.Forbid();
   var role=t.Role??"";
   var organizationStaff=role is Roles.Manager or Roles.Accountant or Roles.Facilities or Roles.Guard or Roles.CompanyAdmin or Roles.SuperAdmin;
   if(organizationStaff){
    var buildings=await db.Buildings.CountAsync(x=>x.OrganizationId==org&&x.IsActive);
    var units=await db.BuildingUnits.CountAsync(x=>x.OrganizationId==org&&x.IsActive);
    var open=await db.MaintenanceRequests.CountAsync(x=>x.OrganizationId==org&&x.Status!="Closed"&&x.Status!="Cancelled");
    decimal? balance=null;
    if(role is Roles.Manager or Roles.Accountant or Roles.CompanyAdmin or Roles.SuperAdmin)
     balance=await db.LedgerEntries.Where(x=>x.OrganizationId==org).SumAsync(x=>(decimal?)(x.Debit-x.Credit))??0m;
    return Results.Ok(new{scope="organization",buildingCount=buildings,unitCount=units,openMaintenanceRequests=open,receivableBalance=balance});
   }
   var memberships=await db.UnitMemberships.AsNoTracking().Where(x=>x.OrganizationId==org&&x.UserId==user&&x.IsActive).Select(x=>new{x.UnitId,x.BuildingId}).ToListAsync();
   var unitIds=memberships.Select(x=>x.UnitId).Distinct().ToArray();
   var buildingCount=memberships.Select(x=>x.BuildingId).Distinct().Count();
   var openRequests=await db.MaintenanceRequests.CountAsync(x=>x.OrganizationId==org&&x.CreatedByUserId==user&&x.Status!="Closed"&&x.Status!="Cancelled");
   decimal? personalBalance=null;
   if(unitIds.Length>0)personalBalance=await db.LedgerEntries.Where(x=>x.OrganizationId==org&&unitIds.Contains(x.UnitId)).SumAsync(x=>(decimal?)(x.Debit-x.Credit))??0m;
   return Results.Ok(new{scope="personal",buildingCount,unitCount=unitIds.Length,openMaintenanceRequests=openRequests,receivableBalance=personalBalance});
  }).RequireAuthorization();
  g.MapGet("/notifications",async(ICurrentTenant t,AppDbContext db)=>t.OrganizationId is not Guid org||t.UserId is not Guid user?Results.Forbid():Results.Ok(await db.Notifications.AsNoTracking().Where(x=>x.OrganizationId==org&&x.UserId==user).OrderByDescending(x=>x.CreatedAt).Take(100).ToListAsync()));
 g.MapPost("/notifications/{id:guid}/read",async(Guid id,ICurrentTenant t,AppDbContext db)=>{if(t.OrganizationId is not Guid org||t.UserId is not Guid user)return Results.Forbid();var n=await db.Notifications.SingleOrDefaultAsync(x=>x.Id==id&&x.OrganizationId==org&&x.UserId==user);if(n is null)return Results.NotFound();n.ReadAt=DateTimeOffset.UtcNow;await db.SaveChangesAsync();return Results.NoContent();});
 g.MapPost("/devices",async(DeviceInput i,ICurrentTenant t,AppDbContext db)=>{if(t.OrganizationId is not Guid org)return Results.Forbid();if(!await db.Buildings.AnyAsync(x=>x.Id==i.BuildingId&&x.OrganizationId==org))return Results.NotFound();if(string.IsNullOrWhiteSpace(i.Name)||string.IsNullOrWhiteSpace(i.DeviceType)||string.IsNullOrWhiteSpace(i.ExternalDeviceId))return Results.BadRequest();var secret=Convert.ToBase64String(RandomNumberGenerator.GetBytes(32)).TrimEnd('=').Replace('+','-').Replace('/','_');var hash=Convert.ToHexString(SHA256.HashData(Encoding.UTF8.GetBytes(secret)));var d=new RegisteredDevice{OrganizationId=org,BuildingId=i.BuildingId,Name=i.Name.Trim(),DeviceType=i.DeviceType.Trim(),ExternalDeviceId=i.ExternalDeviceId.Trim(),SecretHash=hash};db.RegisteredDevices.Add(d);await db.SaveChangesAsync();return Results.Created($"/api/v1/devices/{d.Id}",new{id=d.Id,d.Name,d.DeviceType,d.ExternalDeviceId,deviceSecret=secret,secretNotice="این کلید فقط یک‌بار نمایش داده می‌شود؛ آن را در Firmware امن دستگاه ذخیره کنید."});}).RequireAuthorization(p=>p.RequireRole(Roles.Manager,Roles.Facilities,Roles.CompanyAdmin,Roles.SuperAdmin));
 g.MapGet("/buildings/{buildingId:guid}/devices",async(Guid buildingId,ICurrentTenant t,AppDbContext db)=>t.OrganizationId is not Guid org?Results.Forbid():Results.Ok(await db.RegisteredDevices.AsNoTracking().Where(x=>x.OrganizationId==org&&x.BuildingId==buildingId).ToListAsync())).RequireAuthorization(p=>p.RequireRole(Roles.Manager,Roles.Facilities,Roles.CompanyAdmin,Roles.SuperAdmin));
 return app;
 }
}

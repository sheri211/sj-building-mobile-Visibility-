using Microsoft.AspNetCore.RateLimiting;
using Microsoft.EntityFrameworkCore;
using System.Data;
using SJ.Building.Api.Domain;
using SJ.Building.Api.Infrastructure;
using SJ.Building.Api.Services;
namespace SJ.Building.Api.Features;
public static class FinanceEndpoints {
 public sealed record ChargeRuleInput(string Title,decimal FixedPerUnit,decimal PerSquareMeter,decimal PerOccupant,decimal EqualBuildingShare,DateOnly EffectiveFrom);
 public sealed record RunInput(DateOnly Period);
 public static IEndpointRouteBuilder MapFinanceEndpoints(this IEndpointRouteBuilder app){
 var g=app.MapGroup("/api/v1").RequireAuthorization().WithTags("Finance").RequireRateLimiting("public-api");
 g.MapPost("/buildings/{buildingId:guid}/charge-rules",async(Guid buildingId,ChargeRuleInput i,ICurrentTenant t,AppDbContext db)=>{if(t.OrganizationId is not Guid org)return Results.Forbid();if(!await db.Buildings.AnyAsync(x=>x.Id==buildingId&&x.OrganizationId==org))return Results.NotFound();if(new[]{i.FixedPerUnit,i.PerSquareMeter,i.PerOccupant,i.EqualBuildingShare}.Any(x=>x<0)||new[]{i.FixedPerUnit,i.PerSquareMeter,i.PerOccupant,i.EqualBuildingShare}.All(x=>x==0)||string.IsNullOrWhiteSpace(i.Title))return Results.BadRequest();var r=new ChargeRule{OrganizationId=org,BuildingId=buildingId,Title=i.Title.Trim(),FixedPerUnit=i.FixedPerUnit,PerSquareMeter=i.PerSquareMeter,PerOccupant=i.PerOccupant,EqualBuildingShare=i.EqualBuildingShare,EffectiveFrom=i.EffectiveFrom};db.ChargeRules.Add(r);await db.SaveChangesAsync();return Results.Created($"/api/v1/charge-rules/{r.Id}",r);}).RequireAuthorization(p=>p.RequireRole(Roles.Manager,Roles.Accountant,Roles.CompanyAdmin,Roles.SuperAdmin));
 g.MapPost("/buildings/{buildingId:guid}/charge-runs",async(Guid buildingId,RunInput input,ICurrentTenant t,AppDbContext db)=>{
  if(t.OrganizationId is not Guid org||t.UserId is not Guid user)return Results.Forbid();
  if(!await db.Buildings.AnyAsync(x=>x.Id==buildingId&&x.OrganizationId==org))return Results.NotFound();
  try {
   await using var tx=await db.Database.BeginTransactionAsync(IsolationLevel.Serializable);
   if(await db.ChargeRuns.AnyAsync(x=>x.OrganizationId==org&&x.BuildingId==buildingId&&x.Period==input.Period))
    return Results.Conflict(new{error="برای این ساختمان و دوره قبلاً شارژ صادر شده است."});
   var rule=await db.ChargeRules.Where(x=>x.OrganizationId==org&&x.BuildingId==buildingId&&x.IsActive&&x.EffectiveFrom<=input.Period).OrderByDescending(x=>x.EffectiveFrom).FirstOrDefaultAsync();
   if(rule is null)return Results.Conflict(new{error="قاعده شارژ فعال برای این دوره وجود ندارد."});
   var units=await db.BuildingUnits.Where(x=>x.OrganizationId==org&&x.BuildingId==buildingId&&x.IsActive).ToListAsync();
   IReadOnlyList<UnitCharge> charges;
   try { charges=ChargeCalculator.Calculate(units,rule); }
   catch(ArgumentException ex) { return Results.BadRequest(new{error=ex.Message}); }
   catch(InvalidOperationException ex) { return Results.BadRequest(new{error=ex.Message}); }
   var run=new ChargeRun{OrganizationId=org,BuildingId=buildingId,Period=input.Period,CreatedByUserId=user};
   db.ChargeRuns.Add(run);
   foreach(var charge in charges.Where(x=>x.Amount>0))
    db.LedgerEntries.Add(new LedgerEntry{OrganizationId=org,BuildingId=buildingId,UnitId=charge.UnitId,ChargeRunId=run.Id,EntryType="Charge",Description=$"شارژ دوره {input.Period:yyyy-MM}",Debit=charge.Amount,AccountingDate=input.Period,CreatedByUserId=user});
   await db.SaveChangesAsync();
   await tx.CommitAsync();
   return Results.Ok(new{id=run.Id,period=run.Period,unitCount=charges.Count,total=charges.Sum(x=>x.Amount),charges});
  }
  catch(DbUpdateException) {
   if(await db.ChargeRuns.AnyAsync(x=>x.OrganizationId==org&&x.BuildingId==buildingId&&x.Period==input.Period))
    return Results.Conflict(new{error="صدور شارژ این دوره هم‌زمان توسط درخواست دیگری انجام شده است؛ از صدور مجدد خودداری کنید."});
   throw;
  }
 }).RequireAuthorization(p=>p.RequireRole(Roles.Manager,Roles.Accountant,Roles.CompanyAdmin,Roles.SuperAdmin));
  g.MapGet("/buildings/{buildingId:guid}/units/{unitId:guid}/statement",async(Guid buildingId,Guid unitId,ICurrentTenant t,AppDbContext db)=>{if(t.OrganizationId is not Guid org)return Results.Forbid();if(!await db.BuildingUnits.AnyAsync(x=>x.Id==unitId&&x.BuildingId==buildingId&&x.OrganizationId==org))return Results.NotFound();var financeRole=t.Role is Roles.Manager or Roles.Accountant or Roles.CompanyAdmin or Roles.SuperAdmin;if(!financeRole&&(t.UserId is not Guid user||!await db.UnitMemberships.AnyAsync(x=>x.OrganizationId==org&&x.UnitId==unitId&&x.UserId==user&&x.IsActive)))return Results.Forbid();var rows=await db.LedgerEntries.AsNoTracking().Where(x=>x.OrganizationId==org&&x.BuildingId==buildingId&&x.UnitId==unitId).OrderBy(x=>x.AccountingDate).ThenBy(x=>x.CreatedAt).ToListAsync();return Results.Ok(new{entries=rows,balance=rows.Sum(x=>x.Debit-x.Credit)});});
 return app;
 }
}

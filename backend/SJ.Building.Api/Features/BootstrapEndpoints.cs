using System.Security.Cryptography;
using System.Text;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.RateLimiting;
using Microsoft.EntityFrameworkCore;
using SJ.Building.Api.Domain;
using SJ.Building.Api.Infrastructure;
using SJ.Building.Api.Services;
namespace SJ.Building.Api.Features;
public static class BootstrapEndpoints
{
 public sealed record BootstrapRequest(string OrganizationName,string OrganizationSlug,string Email,string UserName,string DisplayName,string Password);
 public static IEndpointRouteBuilder MapBootstrapEndpoints(this IEndpointRouteBuilder app)
 {
  app.MapPost("/api/v1/bootstrap",async(HttpContext context,BootstrapRequest input,IConfiguration config,AppDbContext db,UserManager<AppUser> users,JwtTokenService tokens)=>{
   var expected=config["Bootstrap:Token"];
   var supplied=context.Request.Headers["X-SJ-Bootstrap-Token"].ToString();
   if(string.IsNullOrEmpty(expected)||Encoding.UTF8.GetByteCount(expected)<32||string.IsNullOrEmpty(supplied))return Results.NotFound();
   var a=SHA256.HashData(Encoding.UTF8.GetBytes(expected));var b=SHA256.HashData(Encoding.UTF8.GetBytes(supplied));
   if(!CryptographicOperations.FixedTimeEquals(a,b))return Results.NotFound();
   if(await users.Users.AnyAsync())return Results.Conflict(new{error="راه‌اندازی اولیه قبلاً انجام شده است."});
   if(string.IsNullOrWhiteSpace(input.OrganizationName)||string.IsNullOrWhiteSpace(input.OrganizationSlug)||string.IsNullOrWhiteSpace(input.Email)||!input.Email.Contains('@')||string.IsNullOrWhiteSpace(input.UserName)||string.IsNullOrWhiteSpace(input.DisplayName))return Results.BadRequest();
   var slug=input.OrganizationSlug.Trim().ToLowerInvariant();
   if(await db.Organizations.AnyAsync(x=>x.Slug==slug))return Results.Conflict();
   var organization=new Organization{Name=input.OrganizationName.Trim(),Slug=slug};
   await using var tenant=await PostgresTenantSession.BeginAsync(db,organization.Id,true,context.RequestAborted);
   await using var tx=await db.Database.BeginTransactionAsync(context.RequestAborted);
   var user=new AppUser{UserName=input.UserName.Trim(),Email=input.Email.Trim().ToLowerInvariant(),EmailConfirmed=false,DisplayName=input.DisplayName.Trim()};
   var result=await users.CreateAsync(user,input.Password);
   if(!result.Succeeded)return Results.ValidationProblem(result.Errors.ToDictionary(x=>x.Code,x=>new[]{x.Description}));
   db.Organizations.Add(organization);
   db.OrganizationMemberships.Add(new OrganizationMembership{OrganizationId=organization.Id,UserId=user.Id,Role=Roles.SuperAdmin});
   await db.SaveChangesAsync(context.RequestAborted);await tx.CommitAsync(context.RequestAborted);
   return Results.Created("/api/v1/auth/me",new{organizationId=organization.Id,organization=organization.Name,userId=user.Id,role=Roles.SuperAdmin,accessToken=tokens.CreateToken(user,organization.Id,Roles.SuperAdmin),tokenType="Bearer",expiresInSeconds=900,notice="راه‌اندازی اولیه انجام شد. Bootstrap token را از تنظیمات سرور حذف کنید و ایمیل مدیر را پیش از استفاده عملیاتی تأیید کنید."});
  }).AllowAnonymous().RequireRateLimiting("public-api");
  return app;
 }
}

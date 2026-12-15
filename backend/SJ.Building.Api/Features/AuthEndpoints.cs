using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;
using SJ.Building.Api.Domain;
using SJ.Building.Api.Infrastructure;
using SJ.Building.Api.Services;
namespace SJ.Building.Api.Features;
public static class AuthEndpoints {
 public sealed record LoginRequest(string UserName,string Password,Guid OrganizationId);
 public static IEndpointRouteBuilder MapAuthEndpoints(this IEndpointRouteBuilder app){
 var g=app.MapGroup("/api/v1/auth").WithTags("Authentication");
 g.MapPost("/login",async(LoginRequest input,UserManager<AppUser> users,AppDbContext db,JwtTokenService tokens)=>{
 if(string.IsNullOrWhiteSpace(input.UserName)||string.IsNullOrWhiteSpace(input.Password)||input.OrganizationId==Guid.Empty) return Results.BadRequest(new{error="نام کاربری، رمز عبور و شناسه سازمان الزامی است."});
 var user=await users.FindByNameAsync(input.UserName)??await users.FindByEmailAsync(input.UserName);
 if(user is null||user.IsPlatformDisabled||!await users.CheckPasswordAsync(user,input.Password)) return Results.Unauthorized();
 var membership=await db.OrganizationMemberships.AsNoTracking().SingleOrDefaultAsync(x=>x.UserId==user.Id&&x.OrganizationId==input.OrganizationId&&x.IsActive);
 if(membership is null) return Results.Forbid();
 var orgActive=await db.Organizations.AnyAsync(x=>x.Id==input.OrganizationId&&x.IsActive);
 if(!orgActive) return Results.Forbid();
 return Results.Ok(new{accessToken=tokens.CreateToken(user,input.OrganizationId,membership.Role),tokenType="Bearer",expiresInSeconds=900,user=new{id=user.Id,displayName=user.DisplayName,userName=user.UserName,role=membership.Role,organizationId=input.OrganizationId}});
 }).AllowAnonymous();
 g.MapGet("/me",async(HttpContext ctx,AppDbContext db,ICurrentTenant tenant)=>{
 if(tenant.UserId is not Guid userId||tenant.OrganizationId is not Guid orgId) return Results.Unauthorized();
 var user=await db.Users.AsNoTracking().Where(x=>x.Id==userId).Select(x=>new{id=x.Id,displayName=x.DisplayName,userName=x.UserName,email=x.Email}).SingleOrDefaultAsync();
 var membership=await db.OrganizationMemberships.AsNoTracking().Where(x=>x.UserId==userId&&x.OrganizationId==orgId&&x.IsActive).Select(x=>new{x.Role,x.OrganizationId}).SingleOrDefaultAsync();
 return user is null||membership is null?Results.Forbid():Results.Ok(new{user,role=membership.Role,organizationId=membership.OrganizationId});
 }).RequireAuthorization();
 return app;
 }
}

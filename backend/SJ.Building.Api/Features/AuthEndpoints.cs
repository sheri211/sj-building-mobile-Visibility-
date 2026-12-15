using Microsoft.AspNetCore.RateLimiting;
using System.Security.Cryptography;
using System.Text;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.WebUtilities;
using Microsoft.EntityFrameworkCore;
using SJ.Building.Api.Domain;
using SJ.Building.Api.Infrastructure;
using SJ.Building.Api.Services;
namespace SJ.Building.Api.Features;
public static class AuthEndpoints {
 public sealed record LoginRequest(string UserName,string Password,Guid OrganizationId);
 public sealed record InviteRequest(string Email,string Role);
 public sealed record AcceptInviteRequest(string Token,string UserName,string DisplayName,string Password);
 public static IEndpointRouteBuilder MapAuthEndpoints(this IEndpointRouteBuilder app){
 var g=app.MapGroup("/api/v1/auth").WithTags("Authentication").RequireRateLimiting("public-api");
 g.MapPost("/login",async(LoginRequest input,UserManager<AppUser> users,SignInManager<AppUser> signIn,AppDbContext db,JwtTokenService tokens)=>{
 if(string.IsNullOrWhiteSpace(input.UserName)||string.IsNullOrWhiteSpace(input.Password)||input.OrganizationId==Guid.Empty)return Results.BadRequest(new{error="نام کاربری، رمز عبور و شناسه سازمان الزامی است."});
 var user=await users.FindByNameAsync(input.UserName)??await users.FindByEmailAsync(input.UserName);
 if(user is null||user.IsPlatformDisabled)return Results.Unauthorized();
 var passwordResult=await signIn.CheckPasswordSignInAsync(user,input.Password,true);
 if(!passwordResult.Succeeded)return Results.Unauthorized();
 await using var tenantSession=await PostgresTenantSession.BeginAsync(db,input.OrganizationId,false);
 var membership=await db.OrganizationMemberships.AsNoTracking().SingleOrDefaultAsync(x=>x.UserId==user.Id&&x.OrganizationId==input.OrganizationId&&x.IsActive);
 if(membership is null)return Results.Forbid();
 if(!await db.Organizations.AnyAsync(x=>x.Id==input.OrganizationId&&x.IsActive))return Results.Forbid();
 return Results.Ok(new{accessToken=tokens.CreateToken(user,input.OrganizationId,membership.Role),tokenType="Bearer",expiresInSeconds=900,user=new{id=user.Id,displayName=user.DisplayName,userName=user.UserName,role=membership.Role,organizationId=input.OrganizationId}});
 }).AllowAnonymous();
 g.MapPost("/invitations",async(InviteRequest input,ICurrentTenant tenant,AppDbContext db)=>{
 if(tenant.OrganizationId is not Guid org||tenant.UserId is not Guid creator)return Results.Forbid();
 if(string.IsNullOrWhiteSpace(input.Email)||!input.Email.Contains('@')||input.Email.Length>254)return Results.BadRequest();
 if(!Roles.All.Contains(input.Role,StringComparer.Ordinal)||input.Role==Roles.SuperAdmin)return Results.BadRequest(new{error="نقش انتخاب‌شده مجاز نیست."});
 if(input.Role==Roles.CompanyAdmin&&tenant.Role!=Roles.SuperAdmin)return Results.Forbid();
 var token=WebEncoders.Base64UrlEncode(RandomNumberGenerator.GetBytes(32));
 var hash=Convert.ToHexString(SHA256.HashData(Encoding.UTF8.GetBytes(token)));
 var invite=new UserInvitation{OrganizationId=org,Email=input.Email.Trim().ToLowerInvariant(),TokenHash=hash,Role=input.Role,ExpiresAt=DateTimeOffset.UtcNow.AddHours(24),CreatedByUserId=creator};
 db.UserInvitations.Add(invite);await db.SaveChangesAsync();
 return Results.Created($"/api/v1/auth/invitations/{invite.Id}",new{id=invite.Id,email=invite.Email,role=invite.Role,expiresAt=invite.ExpiresAt,invitationToken=token,delivery="ارسال ایمیل/پیامک هنوز متصل نیست؛ توکن را فقط از کانال امن به کاربر تحویل دهید."});
 }).RequireAuthorization(p=>p.RequireRole(Roles.CompanyAdmin,Roles.SuperAdmin));
 g.MapPost("/accept-invitation",async(AcceptInviteRequest input,AppDbContext db,UserManager<AppUser> users,JwtTokenService tokens)=>{
 if(string.IsNullOrWhiteSpace(input.Token)||string.IsNullOrWhiteSpace(input.UserName)||string.IsNullOrWhiteSpace(input.DisplayName)||input.DisplayName.Length>160)return Results.BadRequest();
 var hash=Convert.ToHexString(SHA256.HashData(Encoding.UTF8.GetBytes(input.Token)));
 var invite=await db.UserInvitations.SingleOrDefaultAsync(x=>x.TokenHash==hash&&x.AcceptedAt==null&&x.ExpiresAt>DateTimeOffset.UtcNow);
 if(invite is null)return Results.BadRequest(new{error="دعوت‌نامه نامعتبر یا منقضی شده است."});
 await using var tenantSession=await PostgresTenantSession.BeginAsync(db,invite.OrganizationId,false);
 if(await users.FindByEmailAsync(invite.Email)is not null||await users.FindByNameAsync(input.UserName)is not null)return Results.Conflict(new{error="ایمیل یا نام کاربری قبلاً ثبت شده است."});
 await using var tx=await db.Database.BeginTransactionAsync();
 var user=new AppUser{UserName=input.UserName.Trim(),Email=invite.Email,EmailConfirmed=false,DisplayName=input.DisplayName.Trim()};
 var created=await users.CreateAsync(user,input.Password);
 if(!created.Succeeded)return Results.ValidationProblem(created.Errors.ToDictionary(x=>x.Code,x=>new[]{x.Description}));
 db.OrganizationMemberships.Add(new OrganizationMembership{OrganizationId=invite.OrganizationId,UserId=user.Id,Role=invite.Role});
 invite.AcceptedAt=DateTimeOffset.UtcNow;
 await db.SaveChangesAsync();await tx.CommitAsync();
 return Results.Created($"/api/v1/auth/me",new{accessToken=tokens.CreateToken(user,invite.OrganizationId,invite.Role),tokenType="Bearer",expiresInSeconds=900,userId=user.Id,organizationId=invite.OrganizationId,role=invite.Role,emailVerificationRequired=true});
 }).AllowAnonymous();
 g.MapGet("/me",async(ICurrentTenant tenant,AppDbContext db)=>{
 if(tenant.UserId is not Guid userId||tenant.OrganizationId is not Guid orgId)return Results.Unauthorized();
 var user=await db.Users.AsNoTracking().Where(x=>x.Id==userId).Select(x=>new{id=x.Id,displayName=x.DisplayName,userName=x.UserName,email=x.Email}).SingleOrDefaultAsync();
 var membership=await db.OrganizationMemberships.AsNoTracking().Where(x=>x.UserId==userId&&x.OrganizationId==orgId&&x.IsActive).Select(x=>new{x.Role,x.OrganizationId}).SingleOrDefaultAsync();
 return user is null||membership is null?Results.Forbid():Results.Ok(new{user,role=membership.Role,organizationId=membership.OrganizationId});
 }).RequireAuthorization();
 return app;
 }
}

using System.Security.Claims;
namespace SJ.Building.Api.Infrastructure;
public interface ICurrentTenant { Guid? OrganizationId {get;} Guid? UserId {get;} string? Role {get;} }
public sealed class CurrentTenant(IHttpContextAccessor accessor):ICurrentTenant {
 private ClaimsPrincipal? User=>accessor.HttpContext?.User;
 public Guid? OrganizationId=>Guid.TryParse(User?.FindFirstValue("org_id"),out var id)?id:null;
 public Guid? UserId=>Guid.TryParse(User?.FindFirstValue(ClaimTypes.NameIdentifier),out var id)?id:null;
 public string? Role=>User?.FindFirstValue(ClaimTypes.Role);
}

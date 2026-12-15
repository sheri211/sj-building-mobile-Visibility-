namespace SJ.Building.Api.Infrastructure;
public sealed class PostgresTenantContextMiddleware(RequestDelegate next)
{
 public async Task InvokeAsync(HttpContext context,AppDbContext db)
 {
  if(context.User.Identity?.IsAuthenticated!=true){await next(context);return;}
  if(!Guid.TryParse(context.User.FindFirst("org_id")?.Value,out var orgId)){context.Response.StatusCode=StatusCodes.Status403Forbidden;return;}
  await using var tenant=await PostgresTenantSession.BeginAsync(db,orgId,context.User.IsInRole("SJ.SuperAdmin"),context.RequestAborted);
  await next(context);
 }
}

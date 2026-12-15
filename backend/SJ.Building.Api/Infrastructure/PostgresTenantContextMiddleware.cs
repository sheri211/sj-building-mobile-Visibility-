using System.Data;
using Microsoft.EntityFrameworkCore;
namespace SJ.Building.Api.Infrastructure;
public sealed class PostgresTenantContextMiddleware(RequestDelegate next,ILogger<PostgresTenantContextMiddleware> logger)
{
 public async Task InvokeAsync(HttpContext context,AppDbContext db)
 {
  if(context.User.Identity?.IsAuthenticated!=true){await next(context);return;}
  var organization=context.User.FindFirst("org_id")?.Value;
  if(!Guid.TryParse(organization,out var orgId)){context.Response.StatusCode=StatusCodes.Status403Forbidden;return;}
  await db.Database.OpenConnectionAsync(context.RequestAborted);
  var connection=db.Database.GetDbConnection();
  try
  {
   await using(var command=connection.CreateCommand())
   {
    command.CommandText="SELECT set_config('app.current_organization', @organization, false), set_config('app.is_super_admin', @super_admin, false)";
    var orgParameter=command.CreateParameter();orgParameter.ParameterName="organization";orgParameter.Value=orgId.ToString();command.Parameters.Add(orgParameter);
    var adminParameter=command.CreateParameter();adminParameter.ParameterName="super_admin";adminParameter.Value=context.User.IsInRole("SJ.SuperAdmin")?"true":"false";command.Parameters.Add(adminParameter);
    await command.ExecuteNonQueryAsync(context.RequestAborted);
   }
   await next(context);
  }
  finally
  {
   try
   {
    await using var reset=connection.CreateCommand();
    reset.CommandText="SELECT set_config('app.current_organization', '', false), set_config('app.is_super_admin', 'false', false)";
    await reset.ExecuteNonQueryAsync(CancellationToken.None);
   }
   catch(Exception ex){logger.LogError(ex,"Failed to reset PostgreSQL tenant session context; connection will be closed.");}
   await db.Database.CloseConnectionAsync();
  }
 }
}

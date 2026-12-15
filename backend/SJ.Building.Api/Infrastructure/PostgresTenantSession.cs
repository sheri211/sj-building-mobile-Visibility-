using Microsoft.EntityFrameworkCore;
namespace SJ.Building.Api.Infrastructure;
public sealed class PostgresTenantSession : IAsyncDisposable
{
 private readonly AppDbContext db;
 private bool disposed;
 private PostgresTenantSession(AppDbContext context)=>db=context;
 public static async Task<PostgresTenantSession> BeginAsync(AppDbContext db,Guid organizationId,bool isSuperAdmin,CancellationToken cancellationToken=default)
 {
  await db.Database.OpenConnectionAsync(cancellationToken);
  try
  {
   await using var command=db.Database.GetDbConnection().CreateCommand();
   command.CommandText="SELECT set_config('app.current_organization', @organization, false), set_config('app.is_super_admin', @super_admin, false)";
   var org=command.CreateParameter();org.ParameterName="organization";org.Value=organizationId.ToString();command.Parameters.Add(org);
   var admin=command.CreateParameter();admin.ParameterName="super_admin";admin.Value=isSuperAdmin?"true":"false";command.Parameters.Add(admin);
   await command.ExecuteNonQueryAsync(cancellationToken);
   return new PostgresTenantSession(db);
  }
  catch{await db.Database.CloseConnectionAsync();throw;}
 }
 public async ValueTask DisposeAsync()
 {
  if(disposed)return;disposed=true;
  try
  {
   await using var reset=db.Database.GetDbConnection().CreateCommand();
   reset.CommandText="SELECT set_config('app.current_organization', '', false), set_config('app.is_super_admin', 'false', false)";
   await reset.ExecuteNonQueryAsync(CancellationToken.None);
  }
  finally{await db.Database.CloseConnectionAsync();}
 }
}

using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using System.Text;
using Microsoft.IdentityModel.Tokens;
using SJ.Building.Api.Domain;
namespace SJ.Building.Api.Services;
public sealed class JwtTokenService(IConfiguration config) {
 public string CreateToken(AppUser user,Guid organizationId,string role){
 var secret=config["Authentication:SigningKey"]??throw new InvalidOperationException("Authentication:SigningKey is not configured.");
 if(Encoding.UTF8.GetByteCount(secret)<64) throw new InvalidOperationException("Authentication signing key must contain at least 64 UTF-8 bytes.");
 var claims=new[]{new Claim(JwtRegisteredClaimNames.Sub,user.Id.ToString()),new Claim(ClaimTypes.NameIdentifier,user.Id.ToString()),new Claim(ClaimTypes.Name,user.UserName??user.Email??user.Id.ToString()),new Claim(ClaimTypes.Role,role),new Claim("org_id",organizationId.ToString()),new Claim(JwtRegisteredClaimNames.Jti,Guid.NewGuid().ToString())};
 var key=new SymmetricSecurityKey(Encoding.UTF8.GetBytes(secret)); var creds=new SigningCredentials(key,SecurityAlgorithms.HmacSha256);
 return new JwtSecurityTokenHandler().WriteToken(new JwtSecurityToken(config["Authentication:Issuer"]??"SJBuilding",config["Authentication:Audience"]??"SJBuildingClients",claims,DateTime.UtcNow,DateTime.UtcNow.AddMinutes(15),creds));
 }}

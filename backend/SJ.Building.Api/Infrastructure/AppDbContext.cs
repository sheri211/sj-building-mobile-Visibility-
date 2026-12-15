using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Identity.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore;
using SJ.Building.Api.Domain;
namespace SJ.Building.Api.Infrastructure;
public sealed class AppDbContext(DbContextOptions<AppDbContext> options) : IdentityDbContext<AppUser,IdentityRole<Guid>,Guid>(options)
{
 public DbSet<Organization> Organizations=>Set<Organization>(); public DbSet<SJ.Building.Api.Domain.Building> Buildings=>Set<SJ.Building.Api.Domain.Building>(); public DbSet<BuildingBlock> BuildingBlocks=>Set<BuildingBlock>(); public DbSet<BuildingFloor> BuildingFloors=>Set<BuildingFloor>(); public DbSet<BuildingUnit> BuildingUnits=>Set<BuildingUnit>(); public DbSet<OrganizationMembership> OrganizationMemberships=>Set<OrganizationMembership>(); public DbSet<UnitMembership> UnitMemberships=>Set<UnitMembership>(); public DbSet<UserInvitation> UserInvitations=>Set<UserInvitation>(); public DbSet<ChargeRule> ChargeRules=>Set<ChargeRule>(); public DbSet<ChargeRun> ChargeRuns=>Set<ChargeRun>(); public DbSet<LedgerEntry> LedgerEntries=>Set<LedgerEntry>(); public DbSet<Asset> Assets=>Set<Asset>(); public DbSet<MaintenanceRequest> MaintenanceRequests=>Set<MaintenanceRequest>(); public DbSet<InAppNotification> Notifications=>Set<InAppNotification>(); public DbSet<RegisteredDevice> RegisteredDevices=>Set<RegisteredDevice>(); public DbSet<DeviceTelemetry> DeviceTelemetry=>Set<DeviceTelemetry>();
 protected override void OnModelCreating(ModelBuilder b){base.OnModelCreating(b);
 b.Entity<AppUser>().Property(x=>x.DisplayName).HasMaxLength(160);
 b.Entity<Organization>().HasIndex(x=>x.Slug).IsUnique();
 b.Entity<SJ.Building.Api.Domain.Building>().HasIndex(x=>new{x.OrganizationId,x.Name});
 b.Entity<BuildingBlock>().HasIndex(x=>new{x.OrganizationId,x.BuildingId,x.Name}).IsUnique();
 b.Entity<BuildingFloor>().HasIndex(x=>new{x.OrganizationId,x.BuildingId,x.FloorNumber,x.BlockId}).IsUnique();
 b.Entity<BuildingUnit>().HasIndex(x=>new{x.OrganizationId,x.BuildingId,x.UnitNumber}).IsUnique();
 b.Entity<OrganizationMembership>().HasIndex(x=>new{x.OrganizationId,x.UserId}).IsUnique();
 b.Entity<OrganizationMembership>().Property(x=>x.Role).HasMaxLength(40); b.Entity<UnitMembership>().HasIndex(x=>new{x.OrganizationId,x.UnitId,x.UserId}).IsUnique(); b.Entity<UnitMembership>().HasIndex(x=>new{x.OrganizationId,x.UserId,x.IsActive}); b.Entity<UserInvitation>().HasIndex(x=>x.TokenHash).IsUnique(); b.Entity<UserInvitation>().HasIndex(x=>new{x.OrganizationId,x.Email,x.AcceptedAt});
 b.Entity<BuildingUnit>().Property(x=>x.AreaSquareMeters).HasPrecision(12,2);
 b.Entity<ChargeRule>().Property(x=>x.FixedPerUnit).HasPrecision(18,2); b.Entity<ChargeRule>().Property(x=>x.PerSquareMeter).HasPrecision(18,4); b.Entity<ChargeRule>().Property(x=>x.PerOccupant).HasPrecision(18,2); b.Entity<ChargeRule>().Property(x=>x.EqualBuildingShare).HasPrecision(18,2);
 b.Entity<ChargeRun>().HasIndex(x=>new{x.OrganizationId,x.BuildingId,x.Period}).IsUnique();
 b.Entity<LedgerEntry>().Property(x=>x.Debit).HasPrecision(18,2); b.Entity<LedgerEntry>().Property(x=>x.Credit).HasPrecision(18,2); b.Entity<LedgerEntry>().HasIndex(x=>new{x.OrganizationId,x.UnitId,x.AccountingDate});
 b.Entity<Asset>().HasIndex(x=>new{x.OrganizationId,x.BuildingId,x.Name}); b.Entity<MaintenanceRequest>().HasIndex(x=>new{x.OrganizationId,x.BuildingId,x.Status,x.CreatedAt}); b.Entity<InAppNotification>().HasIndex(x=>new{x.OrganizationId,x.UserId,x.ReadAt,x.CreatedAt}); b.Entity<RegisteredDevice>().HasIndex(x=>new{x.OrganizationId,x.ExternalDeviceId}).IsUnique(); b.Entity<DeviceTelemetry>().Property(x=>x.Value).HasPrecision(18,4); b.Entity<DeviceTelemetry>().HasIndex(x=>new{x.OrganizationId,x.DeviceId,x.ObservedAt}); b.Entity<DeviceTelemetry>().HasIndex(x=>new{x.OrganizationId,x.DeviceId,x.Sequence,x.Metric}).IsUnique();
 }
}

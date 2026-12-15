using Microsoft.AspNetCore.Identity;
namespace SJ.Building.Api.Domain;
public sealed class AppUser : IdentityUser<Guid> { public string DisplayName { get; set; } = ""; public bool IsPlatformDisabled { get; set; } }
public sealed class Organization { public Guid Id { get; set; } = Guid.NewGuid(); public string Name { get; set; } = ""; public string Slug { get; set; } = ""; public bool IsActive { get; set; } = true; public DateTimeOffset CreatedAt { get; set; } = DateTimeOffset.UtcNow; }
public sealed class Building { public Guid Id { get; set; } = Guid.NewGuid(); public Guid OrganizationId { get; set; } public string Name { get; set; } = ""; public string Address { get; set; } = ""; public string? TimeZone { get; set; } public bool IsActive { get; set; } = true; public DateTimeOffset CreatedAt { get; set; } = DateTimeOffset.UtcNow; }
public sealed class BuildingBlock { public Guid Id { get; set; } = Guid.NewGuid(); public Guid OrganizationId { get; set; } public Guid BuildingId { get; set; } public string Name { get; set; } = ""; public int SortOrder { get; set; } }
public sealed class BuildingFloor { public Guid Id { get; set; } = Guid.NewGuid(); public Guid OrganizationId { get; set; } public Guid BuildingId { get; set; } public Guid? BlockId { get; set; } public string Name { get; set; } = ""; public int FloorNumber { get; set; } }
public sealed class BuildingUnit { public Guid Id { get; set; } = Guid.NewGuid(); public Guid OrganizationId { get; set; } public Guid BuildingId { get; set; } public Guid FloorId { get; set; } public string UnitNumber { get; set; } = ""; public decimal AreaSquareMeters { get; set; } public int OccupantCount { get; set; } public bool IsActive { get; set; } = true; }
public sealed class OrganizationMembership { public Guid Id { get; set; } = Guid.NewGuid(); public Guid OrganizationId { get; set; } public Guid UserId { get; set; } public string Role { get; set; } = Roles.Resident; public bool IsActive { get; set; } = true; public DateTimeOffset CreatedAt { get; set; } = DateTimeOffset.UtcNow; }
public static class Roles { public const string Resident="Resident", Tenant="Tenant", Manager="Manager", Accountant="Accountant", Facilities="Facilities", Guard="Guard", BoardMember="BoardMember", CompanyAdmin="CompanyAdmin", SuperAdmin="SJ.SuperAdmin"; public static readonly string[] All=[Resident,Tenant,Manager,Accountant,Facilities,Guard,BoardMember,CompanyAdmin,SuperAdmin]; }
public sealed class ChargeRule { public Guid Id { get; set; } = Guid.NewGuid(); public Guid OrganizationId { get; set; } public Guid BuildingId { get; set; } public string Title { get; set; } = ""; public decimal FixedPerUnit { get; set; } public decimal PerSquareMeter { get; set; } public decimal PerOccupant { get; set; } public decimal EqualBuildingShare { get; set; } public bool IsActive { get; set; } = true; public DateOnly EffectiveFrom { get; set; } }
public sealed class ChargeRun { public Guid Id { get; set; } = Guid.NewGuid(); public Guid OrganizationId { get; set; } public Guid BuildingId { get; set; } public DateOnly Period { get; set; } public DateTimeOffset CreatedAt { get; set; } = DateTimeOffset.UtcNow; public Guid CreatedByUserId { get; set; } }
public sealed class LedgerEntry { public Guid Id { get; set; } = Guid.NewGuid(); public Guid OrganizationId { get; set; } public Guid BuildingId { get; set; } public Guid UnitId { get; set; } public Guid? ChargeRunId { get; set; } public string EntryType { get; set; } = "Charge"; public string Description { get; set; } = ""; public decimal Debit { get; set; } public decimal Credit { get; set; } public DateOnly AccountingDate { get; set; } public DateTimeOffset CreatedAt { get; set; } = DateTimeOffset.UtcNow; public Guid CreatedByUserId { get; set; } }
public sealed class Asset { public Guid Id { get; set; } = Guid.NewGuid(); public Guid OrganizationId { get; set; } public Guid BuildingId { get; set; } public string Name { get; set; } = ""; public string Category { get; set; } = ""; public string? SerialNumber { get; set; } public DateOnly? InstalledOn { get; set; } public DateOnly? WarrantyUntil { get; set; } public DateOnly? NextServiceOn { get; set; } public string Status { get; set; } = "Active"; }
public sealed class MaintenanceRequest { public Guid Id { get; set; } = Guid.NewGuid(); public Guid OrganizationId { get; set; } public Guid BuildingId { get; set; } public Guid? UnitId { get; set; } public Guid CreatedByUserId { get; set; } public Guid? AssignedToUserId { get; set; } public string Title { get; set; } = ""; public string Description { get; set; } = ""; public string Priority { get; set; } = "Normal"; public string Status { get; set; } = "Open"; public DateTimeOffset CreatedAt { get; set; } = DateTimeOffset.UtcNow; public DateTimeOffset? DueAt { get; set; } public DateTimeOffset? ClosedAt { get; set; } }
public sealed class InAppNotification { public Guid Id { get; set; } = Guid.NewGuid(); public Guid OrganizationId { get; set; } public Guid UserId { get; set; } public string Title { get; set; } = ""; public string Body { get; set; } = ""; public string Category { get; set; } = "General"; public DateTimeOffset CreatedAt { get; set; } = DateTimeOffset.UtcNow; public DateTimeOffset? ReadAt { get; set; } }
public sealed class RegisteredDevice { public Guid Id { get; set; } = Guid.NewGuid(); public Guid OrganizationId { get; set; } public Guid BuildingId { get; set; } public string Name { get; set; } = ""; public string DeviceType { get; set; } = ""; public string ExternalDeviceId { get; set; } = ""; public string SecretHash { get; set; } = ""; public long LastSequence { get; set; } public DateTimeOffset? LastSeenAt { get; set; } public bool IsEnabled { get; set; } = true; }
public sealed class DeviceTelemetry { public Guid Id { get; set; } = Guid.NewGuid(); public Guid OrganizationId { get; set; } public Guid BuildingId { get; set; } public Guid DeviceId { get; set; } public long Sequence { get; set; } public string Metric { get; set; } = ""; public decimal Value { get; set; } public string Unit { get; set; } = ""; public DateTimeOffset ObservedAt { get; set; } public DateTimeOffset ReceivedAt { get; set; } = DateTimeOffset.UtcNow; }
 
public sealed class UserInvitation
{
 public Guid Id { get; set; } = Guid.NewGuid();
 public Guid OrganizationId { get; set; }
 public string Email { get; set; } = "";
 public string TokenHash { get; set; } = "";
 public string Role { get; set; } = Roles.Resident;
 public DateTimeOffset ExpiresAt { get; set; }
 public DateTimeOffset? AcceptedAt { get; set; }
 public Guid CreatedByUserId { get; set; }
 public DateTimeOffset CreatedAt { get; set; } = DateTimeOffset.UtcNow;
}

public sealed class UnitMembership
{
 public Guid Id { get; set; } = Guid.NewGuid();
 public Guid OrganizationId { get; set; }
 public Guid BuildingId { get; set; }
 public Guid UnitId { get; set; }
 public Guid UserId { get; set; }
 public string OccupancyRole { get; set; } = "Owner";
 public bool IsPrimary { get; set; }
 public bool IsActive { get; set; } = true;
 public DateOnly StartDate { get; set; }
 public DateOnly? EndDate { get; set; }
}

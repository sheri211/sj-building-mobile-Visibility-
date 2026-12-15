using SJ.Building.Api.Domain;
namespace SJ.Building.Api.Services;
public sealed record UnitCharge(Guid UnitId,decimal Amount);
public static class ChargeCalculator {
 public static IReadOnlyList<UnitCharge> Calculate(IReadOnlyCollection<BuildingUnit> units,ChargeRule rule){
 if(units.Count==0) throw new ArgumentException("At least one active unit is required.",nameof(units));
 if(rule.FixedPerUnit<0||rule.PerSquareMeter<0||rule.PerOccupant<0||rule.EqualBuildingShare<0) throw new ArgumentOutOfRangeException(nameof(rule),"Charge components cannot be negative.");
 var area=units.Sum(x=>x.AreaSquareMeters); var people=units.Sum(x=>x.OccupantCount); var share=rule.EqualBuildingShare/units.Count;
 if(rule.PerSquareMeter>0&&area<=0) throw new InvalidOperationException("Area-based charges require positive total area.");
 if(rule.PerOccupant>0&&people<=0) throw new InvalidOperationException("Occupant-based charges require at least one occupant.");
 return units.OrderBy(x=>x.UnitNumber,StringComparer.Ordinal).Select(u=>new UnitCharge(u.Id,decimal.Round(rule.FixedPerUnit+u.AreaSquareMeters*rule.PerSquareMeter+u.OccupantCount*rule.PerOccupant+share,2,MidpointRounding.AwayFromZero))).ToArray();
 }}

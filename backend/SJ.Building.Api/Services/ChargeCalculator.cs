using SJ.Building.Api.Domain;

namespace SJ.Building.Api.Services;

public sealed record UnitCharge(Guid UnitId, decimal Amount);

public static class ChargeCalculator
{
    public static IReadOnlyList<UnitCharge> Calculate(IReadOnlyCollection<BuildingUnit> units, ChargeRule rule)
    {
        if (units.Count == 0)
            throw new ArgumentException("At least one active unit is required.", nameof(units));

        if (rule.FixedPerUnit < 0 || rule.PerSquareMeter < 0 || rule.PerOccupant < 0 || rule.EqualBuildingShare < 0)
            throw new ArgumentOutOfRangeException(nameof(rule), "Charge components cannot be negative.");

        var totalArea = units.Sum(x => x.AreaSquareMeters);
        var totalOccupants = units.Sum(x => x.OccupantCount);

        if (rule.PerSquareMeter > 0 && totalArea <= 0)
            throw new InvalidOperationException("Area-based charges require positive total area.");

        if (rule.PerOccupant > 0 && totalOccupants <= 0)
            throw new InvalidOperationException("Occupant-based charges require at least one occupant.");

        // Allocate the equal-share pool in integer cents so the sum of all unit shares
        // is exactly the configured pool; the deterministic remainder goes to the
        // first units ordered by unit number.
        var orderedUnits = units.OrderBy(x => x.UnitNumber, StringComparer.Ordinal).ToArray();
        var totalShareCents = decimal.ToInt64(decimal.Round(rule.EqualBuildingShare * 100m, 0, MidpointRounding.AwayFromZero));
        var baseShareCents = totalShareCents / orderedUnits.Length;
        var remainderCents = totalShareCents % orderedUnits.Length;

        var result = new UnitCharge[orderedUnits.Length];
        for (var index = 0; index < orderedUnits.Length; index++)
        {
            var unit = orderedUnits[index];
            var variableCharge = rule.FixedPerUnit
                + unit.AreaSquareMeters * rule.PerSquareMeter
                + unit.OccupantCount * rule.PerOccupant;
            var roundedBase = decimal.Round(variableCharge, 2, MidpointRounding.AwayFromZero);
            var shareCents = baseShareCents + (index < remainderCents ? 1 : 0);
            var equalShare = shareCents / 100m;
            result[index] = new UnitCharge(unit.Id, roundedBase + equalShare);
        }

        return result;
    }
}

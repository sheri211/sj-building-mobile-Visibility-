using SJ.Building.Api.Domain;
using SJ.Building.Api.Services;
using Xunit;
namespace SJ.Building.Api.Tests;
public sealed class ChargeCalculatorTests
{
 [Fact]
 public void CalculatesCombinedFixedAreaOccupantAndEqualShareComponents()
 {
  var units=new[]{new BuildingUnit{Id=Guid.NewGuid(),UnitNumber="1",AreaSquareMeters=100,OccupantCount=2},new BuildingUnit{Id=Guid.NewGuid(),UnitNumber="2",AreaSquareMeters=50,OccupantCount=1}};
  var rule=new ChargeRule{FixedPerUnit=100,PerSquareMeter=10,PerOccupant=50,EqualBuildingShare=1000};
  var result=ChargeCalculator.Calculate(units,rule);
  Assert.Equal(1700m,result.Single(x=>x.UnitId==units[0].Id).Amount);
  Assert.Equal(1150m,result.Single(x=>x.UnitId==units[1].Id).Amount);
 }
 [Fact]
 public void RoundsHalfCentsAwayFromZero()
 {
  var units=new[]{new BuildingUnit{Id=Guid.NewGuid(),UnitNumber="1",AreaSquareMeters=1,OccupantCount=0}};
  var result=ChargeCalculator.Calculate(units,new ChargeRule{PerSquareMeter=0.005m});
  Assert.Equal(0.01m,result.Single().Amount);
 }
 [Fact]
 public void RejectsNegativeChargeComponents()
 {
  var units=new[]{new BuildingUnit{Id=Guid.NewGuid(),UnitNumber="1",AreaSquareMeters=10}};
  Assert.Throws<ArgumentOutOfRangeException>(()=>ChargeCalculator.Calculate(units,new ChargeRule{FixedPerUnit=-1}));
 }
 [Fact]
 public void RejectsAreaBasedRuleWhenTotalAreaIsZero()
 {
  var units=new[]{new BuildingUnit{Id=Guid.NewGuid(),UnitNumber="1",AreaSquareMeters=0}};
  Assert.Throws<InvalidOperationException>(()=>ChargeCalculator.Calculate(units,new ChargeRule{PerSquareMeter=10}));
 }
 [Fact]
 public void RejectsEmptyBuilding()
 {
  Assert.Throws<ArgumentException>(()=>ChargeCalculator.Calculate(Array.Empty<BuildingUnit>(),new ChargeRule{FixedPerUnit=1}));
 }
 [Fact]
 public void DistributesEqualShareRemainderInCentsWithoutLosingMoney()
 {
  var units=new[]{
   new BuildingUnit{Id=Guid.NewGuid(),UnitNumber="3",AreaSquareMeters=1},
   new BuildingUnit{Id=Guid.NewGuid(),UnitNumber="1",AreaSquareMeters=1},
   new BuildingUnit{Id=Guid.NewGuid(),UnitNumber="2",AreaSquareMeters=1}
  };
  var result=ChargeCalculator.Calculate(units,new ChargeRule{EqualBuildingShare=100m});
  Assert.Equal(100m,result.Sum(x=>x.Amount));
  Assert.Equal(33.34m,result.Single(x=>x.UnitId==units.Single(u=>u.UnitNumber=="1").Id).Amount);
  Assert.Equal(33.33m,result.Single(x=>x.UnitId==units.Single(u=>u.UnitNumber=="2").Id).Amount);
  Assert.Equal(33.33m,result.Single(x=>x.UnitId==units.Single(u=>u.UnitNumber=="3").Id).Amount);
 }
}

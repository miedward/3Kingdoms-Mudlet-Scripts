local mip = ThreeKlient.mip
local hadEnemy = mip.hasEnemy()
local defeated = mip.markEnemyDefeated(matches[3])
if ThreeKlient.damage and ThreeKlient.damage.finishCombat then
  ThreeKlient.damage.finishCombat()
end
-- Keep the text-trigger fallback for the stepper when MIP has no target.
if walker_active and (defeated or not hadEnemy) then
  if deadmanStatus then
    tempTimer(3, [[raiseEvent("walkerKillingBlow")]])
  else
    cecho("\n<yellow>Deadman triggered I'm not going to move!")
    cecho("\n<yellow>Check tellhist then enter /stop and /hunt to continue.")
  end
end

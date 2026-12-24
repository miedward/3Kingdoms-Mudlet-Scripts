local mip = ThreeKlient.mip
local hadEnemy = mip.hasEnemy()
local defeated = mip.markEnemyDefeated(matches[3])
if ThreeKlient.damage then
  ThreeKlient.damage.queueFinish(matches[3])
end
-- The killing-blow text also covers fights without a MIP target.
if stepperBot and (defeated or not hadEnemy) then
  stepperBot.onKillingBlow(matches[3], defeated)
end

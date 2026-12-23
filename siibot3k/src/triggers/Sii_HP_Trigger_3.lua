if not Siibot3k or not Siibot3k.automationIsEnabled() then return end
if walker_active then
  deleteLine()
end

 Siibot3k.doBoosts(tonumber(matches[2]))
 Siibot3k.doShields(matches[3])
 Siibot3k.doAmplify(tonumber(matches[4]))
 Siibot3k.doBloodRush(tonumber(matches[5]))
 Siibot3k.doPerceive(tonumber(matches[6]))
 Siibot3k.checkCombatStart(matches[8])
 Siibot3k.doMitigate(tonumber(matches[7]))

 if (matches[8]) then
  -- enemybar.front:echo("Enemy:"..matches[6])
 end
 if (matches[9]) then
   -- enemybar:setValue(tonumber(matches[9]),100)
 --doEntrap(tonumber(matches[9]))
 else
    -- enemybar:setValue(tonumber(100),100)
 end
Siibot3k.hpbar_line3 = matches[1]
if (Siibot3k.hpbar_line1 and Siibot3k.hpbar_line2 and Siibot3k.hpbar_line3) then
  --textStatus:echo("<p>"..Siibot3k.hpbar_line1.."</p><p>"..Siibot3k.hpbar_line2.."</p><p>"..Siibot3k.hpbar_line3.."</p>")
end
-- sets the tooltip text
--textStatus:setToolTip(Siibot3k.hpbar_line1, "10")
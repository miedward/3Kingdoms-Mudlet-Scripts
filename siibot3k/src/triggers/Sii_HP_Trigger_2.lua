if not Siibot3k or not Siibot3k.automationIsEnabled() then return end
if walker_active then
  deleteLine()
end
Siibot3k.echoBroodLevel(tonumber(matches[3]))
Siibot3k.doRoot(tonumber(matches[4]))
if (matches[5] and matches[6]) then
  Siibot3k.checkControlLevel(tonumber(matches[5]), tonumber(matches[6]))
end
Siibot3k.hpbar_line2 = matches[1]

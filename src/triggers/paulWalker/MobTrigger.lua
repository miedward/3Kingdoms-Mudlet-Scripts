if not stepperBot or not walker_active or not stepperBot.awaitingRoom or walker_killing then return end

local function t_has(tab, value)
  for i,v in ipairs(tab) do
    if string.match(value, v) then
      return true
    end
  end
  return false
end

local thisMob = string.lower(matches[1])
if not stepperBot.pauseForRoomAttacker(thisMob) and not t_has(stepperBot.badmobs, thisMob) then
  -- add mob to mob count or add mob to table
  table.insert(walker_mobs, thisMob)
end
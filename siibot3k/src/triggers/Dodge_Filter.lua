if not Siibot3k or not Siibot3k.automationIsEnabled() then return end

local sii = Siibot3k
local message = matches[1]:lower():gsub("[\n\r]", ""):match("^%s*(.-)%s*$")
if sii.partialDodge then
  message = sii.partialDodge .. " " .. message
  sii.partialDodge = nil
end

local dodges = {
  ["psionic prevention: you deftly dodge the attack!"] = true,
  ["psionic prevention: you manage to dodge a little of the attack!"] = true,
  ["psionic prevention: you manage to dodge a large part of the attack!"] = true,
  ["psionic prevention: you manage to dodge some of the attack!"] = true,
  ["psionic prevention: you barely manage to dodge."] = true,
}

sii.fullDodge = sii.fullDodge or 0
sii.failDodge = sii.failDodge or 0
if dodges[message] then
  sii.fullDodge = sii.fullDodge + 1
elseif message == "psionic prevention: you dodge the wrong way and are pulverized!" then
  sii.failDodge = sii.failDodge + 1
else
  sii.partialDodge = message
  return
end

deleteLine()
local total = sii.fullDodge + sii.failDodge
if total >= 1000 then
  send("pt Splat percentage: " .. (100 * sii.failDodge / total))
  sii.fullDodge, sii.failDodge = 0, 0
end

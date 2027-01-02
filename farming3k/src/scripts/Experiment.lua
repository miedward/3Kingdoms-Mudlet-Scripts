FarmExperiment = {enabled = false}

local experiment = FarmExperiment
local treatments = {aerate = true, fertilize = true, spread = true, spray = true, water = true}
local contristometers = {ping = "I", weet = "II", pong = "III", woot = "IV"}
local goblinResponses = {takes = true, touches = true, barely = true, eats = true, cannot = true}
local bubbleReadings = {"no bubbles", "a lone bubble", "few bubbles", "a large number of bubbles",
  "a massive number of bubbles", "bubbles bubbles everywhere", "bubbles too numerous to count",
  "a decent number of bubbles"}
local header = "utc,sequence,crop,round,event,source,value\n"

local function csv(value)
  return '"' .. tostring(value):gsub('"', '""') .. '"'
end

local function logPath()
  local base = getMudletHomeDir() .. "/farming3k-experiment-" .. os.date("!%Y%m%d-%H%M%S")
  local suffix = 1
  while true do
    local filename = ("%s-%03d.csv"):format(base, suffix)
    local existing = io.open(filename, "r")
    if not existing then return filename end
    existing:close()
    suffix = suffix + 1
  end
end

function experiment:closeLog()
  if self.lineTrigger then killTrigger(self.lineTrigger) end
  if self.file then self.file:close() end
  self.lineTrigger, self.file, self.pendingNutriometer = nil, nil, nil
end

function experiment:record(event, source, value)
  if not self.file then return end
  self.sequence = self.sequence + 1
  local row = {os.date("!%Y-%m-%dT%H:%M:%SZ"), self.sequence, self.crop, self.round, event, source, value}
  for index, field in ipairs(row) do row[index] = csv(field) end
  local ok, message = self.file:write(table.concat(row, ",") .. "\n")
  if not ok then
    self:closeLog()
    echo("\nFarming3k could not write the experiment log: " .. message .. "\n")
  end
end

function experiment:start(crop, round, reason)
  if not self.enabled or self.file then return end
  local filename = logPath()
  local file, message = io.open(filename, "a")
  if not file then
    echo("\nFarming3k could not open the experiment log: " .. message .. "\n")
    return
  end
  file:setvbuf("line")
  local ok, writeError = file:write(header)
  if not ok then
    file:close()
    echo("\nFarming3k could not write the experiment log: " .. writeError .. "\n")
    return
  end

  self.file, self.crop, self.round, self.sequence = file, crop, round, 0
  self.filename = filename
  self:record("start", "farm", reason)
  if not self.file then return end
  self.lineTrigger = tempRegexTrigger("^", function()
    self:observeLine(getCurrentLine())
  end)
  echo("\nFarming3k experiment log: " .. filename .. "\n")
end

function experiment:finish(reason)
  self:record("end", "farm", reason)
  self:closeLog()
end

function experiment:nextRound(outcome)
  if not self.file then return end
  self.round = self.round + 1
  self:record("round", "game", outcome)
end

function experiment:observeCommand(command)
  if not self.file or type(command) ~= "string" then return end
  local verb, argument = command:lower():match("^%s*(%a+)%s+(.+)$")
  if treatments[verb] then
    self:record("treatment", verb, command)
  elseif argument and (
      (verb == "jab" and argument:find("nutriometer", 1, true))
      or (verb == "cantilever" and argument:find("contristometer", 1, true))
      or (verb == "depress" and argument:find("oximeter", 1, true))
      or (verb == "push" and argument:find("hygrometer", 1, true))
      or (verb == "feed" and argument:match("^%a+%s+goblin%s*$"))) then
    self:record("probe", verb, command)
  end
end

local function containsReading(text, readings)
  for _, reading in ipairs(readings) do
    if text:find(reading, 1, true) then return true end
  end
  return false
end

function experiment:observeLine(line)
  if not self.file or type(line) ~= "string" then return end
  local text = line:lower():match("^%s*(.-)%s*$")
  local pending = self.pendingNutriometer
  self.pendingNutriometer = nil
  if text:find(" tells you:", 1, true) or text:match("^you tell ") then return end
  if pending then
    local color = text:match("^turns%s+(.+)%.$")
    if not color and pending.line:lower():match("turns%s*$") then
      color = text:match("^([%a %-]+)%.$")
      if color and not color:find("green", 1, true) and not color:find("chartreuse", 1, true)
          and not color:find("white", 1, true) then
        color = nil
      end
    end
    if color then
      self:record("reading", pending.source, pending.line .. " " .. line)
      return
    end
  end

  local nutrient = text:match("^you stick the type ([iv]+) nutriometer into the soil")
  if nutrient then
    local source = "nutriometer " .. nutrient:upper()
    if text:match("turns%s+.+%.$") then
      self:record("reading", source, line)
    else
      self.pendingNutriometer = {source = source, line = line}
    end
    return
  end

  local sound, reply = text:match("^(%a+)%s+(%a+)%.$")
  local meter = sound == reply and contristometers[sound]
  local goblin, response = text:match("the (%a+) goblin (%a+)")
  local source
  if meter then
    source = "contristometer " .. meter
  elseif containsReading(text, bubbleReadings) then
    source = "oximeter"
  elseif text:find("%f[%a]sloshing%f[%A]") or text == "anticlimatic, amirite?" then
    source = "hygrometer"
  elseif goblin and goblinResponses[response] then
    source = goblin .. " goblin"
  elseif text:match("^the .- soil is tinged") or text:find("flecks of", 1, true)
      or text:find("glistens a sickly", 1, true) or text:find("the soil is", 1, true)
      or text:find("this plot of farm has", 1, true) then
    source = "soil"
  end
  if source then self:record("reading", source, line) end
end

registerNamedEventHandler("Farming3k", "Experiment commands", "sysDataSendRequest", function(_, command)
  experiment:observeCommand(command)
end)

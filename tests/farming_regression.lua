local commands, triggers, timers, handlers = {}, {}, {}, {}
local nextHandle = 0
local root = "farming3k/src/"

function send(command)
  commands[#commands + 1] = command
  if handlers.sysDataSendRequest then handlers.sysDataSendRequest("sysDataSendRequest", command) end
end

function echo() end
function registerNamedEventHandler(_, _, event, callback)
  handlers[event] = callback
end

function deleteAllNamedEventHandlers()
  handlers = {}
end

local function registerCallback(callbacks, callback)
  nextHandle = nextHandle + 1
  callbacks[nextHandle] = callback
  return nextHandle
end

function tempRegexTrigger(_, callback, expiry)
  assert(expiry == 1 or expiry == nil)
  return registerCallback(triggers, callback)
end

function tempTimer(_, callback) return registerCallback(timers, callback) end
function killTrigger(id) triggers[id] = nil end
function killTimer(id) timers[id] = nil end

local function trigger(name, captured)
  matches = captured
  dofile(root .. "triggers/" .. name .. ".lua")
end

local function farm(action)
  matches = {"farm " .. action, action}
  dofile(root .. "aliases/farm.lua")
end

dofile(root .. "scripts/Plant.lua")
dofile(root .. "scripts/Experiment.lua")
dofile(root .. "scripts/Farm.lua")

trigger("farming_growth")
trigger("farming_neutral")
trigger("farming_dying")
trigger("farming_mskill", {"", "71"})
trigger("harvest")
trigger("farming_death")
assert(#commands == 0)

for _, crop in ipairs({"green pepper", "new potato", "boysenberry"}) do
  dofile(root .. "scripts/" .. crop:gsub(" ", "_") .. ".lua")
  farm(crop)
  assert(Farm.plant == plants[crop])
  assert(commands[#commands] == "grow plant")
  farm("stop")
  assert(commands[#commands] == "releaseclaim" and not Farm.plant)
end

dofile(root .. "scripts/alfalfa_sprout.lua")
farm("alfalfa sprout")
local before = #commands
farm("pause")
Farm.time = 3
trigger("farming_growth")
assert(#commands == before and Farm.time == 4 and Farm.paused)
trigger("farming_mskill", {"", "71"})
assert(Farm.plant.health == 71)
farm("resume")
trigger("farming_neutral")
assert(#commands == before and Farm.time == 5 and not Farm.paused)
trigger("farming_dying")
assert(#commands > before and Farm.time == 6)
before = #commands
farm("boysenberry")
assert(#commands == before and Farm.plant == plants["alfalfa sprout"])
farm("pause")
trigger("harvest")
assert(table.concat(commands, "|", before + 1) == "harvest plant|get all|stash all|releaseclaim")
assert(not Farm.plant and not Farm.paused and Farm.time == 0)
trigger("harvest")
trigger("farming_growth")
assert(#commands == before + 4)

farm("boysenberry")
before = #commands
trigger("farming_death")
trigger("farming_death")
assert(#commands == before + 1 and commands[#commands] == "releaseclaim")
assert(not Farm.plant)

dofile(root .. "aliases/autofarm.lua")
local triggerId, timerId = Farm.lookupTrigger, Farm.lookupTimer
local lateSprout = assert(triggers[triggerId])
assert(timers[timerId])
farm("stop")
assert(not triggers[triggerId] and not timers[timerId])
before = #commands
matches = {"A sproutling boysenberry plant", "boysenberry"}
lateSprout()
assert(not Farm.plant and #commands == before)

dofile(root .. "aliases/autofarm.lua")
triggerId, timerId = Farm.lookupTrigger, Farm.lookupTimer
local discovered = assert(triggers[triggerId])
triggers[triggerId] = nil -- Simulate Mudlet's one-match expiration.
discovered()
assert(Farm.plant == plants.boysenberry)
assert(not Farm.lookupTrigger and not Farm.lookupTimer and not timers[timerId])
before = #commands
handlers.sysDisconnectionEvent()
assert(not Farm.plant and #commands == before)

local tempPath = os.tmpname()
os.remove(tempPath)
local tempDir = assert(tempPath:match("^(.*)/[^/]+$"))
function getMudletHomeDir() return tempDir end

local observedLine
function getCurrentLine() return observedLine end
local function observe(text)
  observedLine = text
  triggers[FarmExperiment.lineTrigger]()
end

farm("experiment on")
farm("alfalfa sprout")
local filename = assert(FarmExperiment.filename)
local experimentTrigger = FarmExperiment.lineTrigger
assert(FarmExperiment.file and triggers[experimentTrigger])
observe("The dark brown soil is tinged with many flecks of gold, some flecks of white.")
observe("You stick the Type I nutriometer into the soil and the readout window turns")
observe("light chartreuse.")
observe("You stick the Type III nutriometer into the soil and the readout window")
observe("turns dark green.")
observe("pinG PING.")
observe("There are no bubbles in the tube.")
observe("There is no sloshing at all.")
observe("It tastes bitter. The red goblin takes one bite.")
observe("Bob tells you: the soil is damp.")
trigger("farming_mskill", {"", "41"})
trigger("farming_growth")
farm("pause")
handlers.sysDataSendRequest("sysDataSendRequest", 'water little "replacement", mix')
handlers.sysDataSendRequest("sysDataSendRequest", "jab type I nutriometer")
handlers.sysDataSendRequest("sysDataSendRequest", "tell Bob private message")
trigger("farming_mskill", {"", "47"})
trigger("farming_death")
assert(not FarmExperiment.file and not triggers[experimentTrigger])

local file = assert(io.open(filename, "r"))
local csv = file:read("*a")
file:close()
assert(os.remove(filename))
assert(csv:match("^utc,sequence,crop,round,event,source,value\n"))
assert(csv:find('"0","treatment","water","water lots wayhaven water"', 1, true))
assert(csv:find('"0","score","mskill","41"', 1, true))
assert(csv:find('"1","round","game","growth"', 1, true))
assert(csv:find('"1","score","mskill","47"', 1, true))
for _, source in ipairs({"soil", "nutriometer I", "nutriometer III", "contristometer I",
    "oximeter", "hygrometer", "red goblin"}) do
  assert(csv:find('"reading","' .. source .. '"', 1, true), source)
end
assert(csv:find("light chartreuse.", 1, true))
assert(csv:find("dark green.", 1, true))
assert(csv:find("pinG PING.", 1, true))
assert(csv:find('"1","treatment","water","water little ""replacement"", mix"', 1, true))
assert(csv:find('"1","probe","jab","jab type I nutriometer"', 1, true))
assert(csv:find('"1","end","farm","death"', 1, true))
assert(not csv:find("Bob", 1, true))

farm("alfalfa sprout")
local nextFile, oldTrigger = FarmExperiment.filename, FarmExperiment.lineTrigger
farm("experiment off")
assert(not FarmExperiment.enabled and not FarmExperiment.file and not triggers[oldTrigger])
assert(os.remove(nextFile))
farm("stop")
print("Farming3k regression tests passed")

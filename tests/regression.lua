local line, selectedFirst, selectedLast
local events, commands, chat, notices = {}, {}, {}, {}
local handlers, timers = {}, {}
local nextTimer = 0

function registerNamedEventHandler(owner, name, event, callback)
  handlers[owner] = handlers[owner] or {}
  handlers[owner][name] = {event = event, callback = callback}
end

function deleteAllNamedEventHandlers(owner)
  handlers[owner] = nil
end

function deleteAllNamedTimers() end

function raiseEvent(event, ...)
  events[#events + 1] = event
  local callbacks = {}
  for _, owned in pairs(handlers) do
    for _, handler in pairs(owned) do
      if handler.event == event then
        callbacks[#callbacks + 1] = handler.callback
      end
    end
  end
  for _, callback in ipairs(callbacks) do callback(event, ...) end
end

function tempTimer(_, callback)
  nextTimer = nextTimer + 1
  timers[nextTimer] = callback
  return nextTimer
end

function killTimer(id) timers[id] = nil end
function getCurrentLine() return line end
function deleteLine() line = nil end
function deselect() selectedFirst, selectedLast = nil, nil end
function echo(message) notices[#notices + 1] = message end
cecho = echo

function selectString(text, occurrence)
  assert(occurrence == 1)
  selectedFirst, selectedLast = line:find(text, 1, true)
  return selectedFirst and selectedFirst - 1 or -1
end

function replace(text)
  line = line:sub(1, selectedFirst - 1) .. text .. line:sub(selectedLast + 1)
end

function send(command) commands[#commands + 1] = command end
function getCharacterName() return "Tester" end
function saveWindowLayout() end
function loadWindowLayout() end

local startupEnabled = true
function enableTrigger(name)
  assert(name == "startup")
  startupEnabled = true
end
function disableTrigger(name)
  assert(name == "startup")
  startupEnabled = false
end
function expandAlias(name)
  assert(name == "startMIP")
  dofile("src/aliases/start_mip.lua")
end

local function equal(actual, expected)
  assert(actual == expected, ("expected %s, got %s"):format(tostring(expected), tostring(actual)))
end

local function frame(code, payload, session)
  return "#K%" .. (session or ThreeKlient.mip.sessionCode)
    .. ("%03d"):format(#code + #payload) .. code .. payload
end

local function receive(text)
  line = text
  dofile("src/triggers/mip/MIP_Capture.lua")
  return line
end

-- The Sii script can load before the core and its automatic callbacks stay inert.
dofile("siibot3k/src/scripts/Sii_Script.lua")
Siibot3k.printEnv()
Siibot3k.setAutomation(true)
raiseEvent("ThreeKlientRound")
equal(#commands, 0)
assert(not Siibot3k.automationIsEnabled())

dofile("src/scripts/mip/mip.lua")
dofile("src/scripts/three_klient.lua")
dofile("src/scripts/mip/startup.lua")
dofile("src/scripts/mip/startup.lua")
dofile("src/scripts/ui/ui.lua")
dofile("src/scripts/ui/chat_monitor.lua")

local mip, ui = ThreeKlient.mip, ThreeKlient.ui
local hookCalls, teardownCalls, statusUpdates = 0, 0, 0
mip.vitalUpdateHook = function() hookCalls = hookCalls + 1 end

local makeChat = ui.setupChat
ui.setupChat = nil
raiseEvent("sysInstall", "3Klient")
assert(ui.setupTimer)
local retry = ui.setupTimer
local timer = timers[retry]
timers[retry] = nil
ui.setupVitals = function()
  ui.vitalsContainer = {
    show = function() end, hide = function() end,
    delete = function() teardownCalls = teardownCalls + 1 end,
  }
end
assert(makeChat)
ui.setupChat = function()
  ui.chatMonitor = {
    show = function() end, hide = function() end,
    delete = function() teardownCalls = teardownCalls + 1 end,
    echo = function(_, message) chat[#chat + 1] = message end,
  }
end
ui.onVitalsUpdate = function() statusUpdates = statusUpdates + 1 end
timer()
assert(ui.ready)
equal(ui.setupTimer, nil)

raiseEvent("sysConnectionEvent")
assert(startupEnabled)
dofile("src/triggers/mip/startup.lua")
assert(not startupEnabled)
assert(commands[1]:match("^3klient " .. mip.sessionCode .. "~mudlet$"))
equal(commands[2], "3klient LINEFEED on")

-- The compact wire example and the older alternating format converge on the same state.
equal(receive(frame("FFF", "A322~B472")), nil)
equal(mip.vitals.hpcur, 322)
equal(mip.vitals.hpmax, 472)
equal(hookCalls, 1)
equal(receive(frame("FFF", "I~~A~290~M~skeleton")), nil)
equal(mip.vitals.gline1, "")
equal(mip.vitals.attimg, "skeleton")
equal(mip.vitals.hpcur, 290)
equal(mip.vitals.hpmax, 472)
equal(hookCalls, 2)
receive(frame("FFF", "KWraith~L100"))
assert(mip.hasEnemy())
receive(frame("FFF", "K~L0"))
assert(not mip.hasEnemy())
equal(mip.vitals.enemyname, "")
equal(mip.vitals.enemyhp, 0)

local malformed = frame("FFF", "B~500~A~invalid")
equal(receive(malformed), malformed)
equal(mip.vitals.hpcur, 290)
equal(mip.vitals.hpmax, 472)
local truncated = frame("AAC", "12:46"):sub(1, -2)
equal(receive(truncated), truncated)
local foreign = frame("AAC", "12:46", "00001")
equal(receive(foreign), foreign)
local unsupported = frame("CAP", "text")
equal(receive(unsupported), unsupported)

local beforeStatus = statusUpdates
equal(receive("prefix " .. frame("AAC", "12:46") .. " text " .. frame("BAE", "0.5") .. " suffix"),
  "prefix  text  suffix")
equal(mip.vitals.reboot, "12:46")
equal(mip.vitals.mudlag, "0.5")
equal(statusUpdates, beforeStatus + 2)
equal(receive(frame("CAF", "x") .. frame("AAF", "03:20")), frame("CAF", "x"))
equal(mip.vitals.uptime, "03:20")

receive(frame("CAA", "guild~~Ada~Ada: hello~again"))
equal(chat[#chat], "Ada: hello~again\n")
receive(frame("BAB", "~Fred~Hi"))
equal(chat[#chat], "Fred tells you: Hi\n")
receive(frame("BAB", "x~Fred~Hi"))
equal(chat[#chat], "You tell Fred: Hi\n")
local badTell = frame("BAB", "z~Fred~Hi")
equal(receive(badTell), badTell)

map = {}
receive(frame("BAD", "Dark forest"))
equal(mip.room, "Dark forest")
map.prompt = {}
receive(frame("BAD", "Open field") .. frame("DDD", "n e ne u"))
equal(map.prompt.room, "Open field")
equal(map.prompt.exits, "n,e,ne,u")
equal(mip.exits[3], "ne")
equal(events[#events], "onNewRoom")

-- Commands are gated even when triggers fire while both packages are installed.
local beforeCommands = #commands
Siibot3k.onCorpse("Tester")
raiseEvent("ThreeKlientRound")
equal(#commands, beforeCommands)
Siibot3k.setAutomation(true)
Siibot3k.onCorpse("Someone else")
equal(#commands, beforeCommands)
Siibot3k.onCorpse("tester's broodlings")
equal(#commands, beforeCommands + 4)

local function killTarget(target)
  matches = {"Party member dealt the killing blow to " .. target .. ".", "Party member", target}
  dofile("src/triggers/MIP_Corpse_Trigger.lua")
end

local transitions = {}
registerNamedEventHandler("regression", "Combat transitions", "ThreeKlientCombatChanged",
  function(_, target, previous)
    transitions[#transitions + 1] = {target, previous}
  end)

receive(frame("FFF", "KThe Wraith~C99~D100~G90~H100~L100"))
assert(mip.hasEnemy() and inCombat)
local beforeAssault = #commands
raiseEvent("ThreeKlientRound")
equal(#commands, beforeAssault + 1)
equal(commands[#commands], "assault")

killTarget("Unrelated guard")
assert(mip.hasEnemy() and inCombat)
equal(mip.vitals.enemyname, "The Wraith")
equal(#transitions, 1)

receive(frame("FFF", "G10"))
raiseEvent("ThreeKlientRound")
equal(#commands, beforeAssault + 1)
killTarget("wraith")
assert(not mip.hasEnemy() and not inCombat)
equal(mip.vitals.enemyname, "")
equal(transitions[2][1], "")
equal(transitions[2][2], "The Wraith")
receive(frame("FFF", "Kthe Wraith~L90~G90"))
receive(frame("FFF", "L80"))
raiseEvent("ThreeKlientRound")
equal(#commands, beforeAssault + 1)
equal(mip.vitals.enemyhp, nil)
equal(#transitions, 2)

receive(frame("FFF", "KGuard~L100"))
assert(mip.hasEnemy())
receive(frame("FFF", "KWraith~L80"))
equal(mip.vitals.enemyname, "Guard")
receive(frame("FFF", "K~L0"))
assert(not mip.hasEnemy())
receive(frame("FFF", "KGuard"))
assert(mip.hasEnemy())
receive(frame("FFF", "K~L0"))
killTarget("Guard")
receive(frame("FFF", "KGuard~L80"))
assert(not mip.hasEnemy())
receive(frame("FFF", "K~L0"))
receive(frame("FFF", "KGuard~L100"))
assert(mip.hasEnemy())

local oldSession = mip.sessionCode
raiseEvent("sysDisconnectionEvent")
assert(not mip.hasEnemy() and not inCombat)
equal(mip.sessionCode, nil)
equal(next(mip.vitals), nil)
equal(mip.room, nil)
assert(startupEnabled)
assert(not Siibot3k.automationIsEnabled())
local stale = frame("FFF", "A322", oldSession)
equal(receive(stale), stale)
raiseEvent("sysConnectionEvent")
dofile("src/triggers/mip/startup.lua")
equal(receive(frame("FFF", "A300")), nil)
equal(mip.vitals.hpcur, 300)

-- Numbers VAF reports preserve the reported hit count and include zero damage.
dofile("src/scripts/damage_tracker.lua")
local damage = ThreeKlient.damage
local function recordDamage(hits, amount)
  matches = {"", "Training dummy", hits, amount}
  dofile("src/triggers/Damage_Tracker.lua")
end

recordDamage("1", "1,200")
assert(not mip.hasEnemy() and not inCombat)
recordDamage("2", "600")
recordDamage("0", "0")
recordDamage("1", "0")
recordDamage("1", "invalid")
recordDamage("1", "1,2,3")
recordDamage("-1", "0")
equal(damage.session.totalDamage, 1800)
equal(damage.session.hits, 4)
equal(damage.session.attacks, 4)
equal(damage.current.mobs["Training dummy"].samples[3], 0)
equal(damage.session.samples[4], 0)
local stats = damage.formatStats(damage.session.samples)
assert(stats:find("min 0, max 1200, avg 450", 1, true))
assert(stats:find("Zero-damage attacks: 2 | Avg on damaging attacks: 900", 1, true))

damage.finishCombat()
recordDamage("0", "0")
damage.showSummary()
assert(table.concat(notices):find("Current combat<reset>: Training dummy, <white>0", 1, true))
damage.finishCombat()
equal(damage.session.combats, 2)
equal(damage.session.history[2].totalDamage, 0)
equal(damage.session.history[2].attacks, 1)
equal(damage.session.mobs["Training dummy"].combats, 2)
damage.showSummary()
assert(table.concat(notices):find("Last combat<reset>: Training dummy, <white>0", 1, true))

raiseEvent("sysUninstall", "3Klient")
equal(teardownCalls, 2)
equal(handlers.ThreeKlient, nil)
assert(not ui.ready)
assert(not Siibot3k.automationIsEnabled())
raiseEvent("sysUninstall", "siibot3k")
equal(handlers.siibot3k, nil)

print("3Klient and Sii regression tests passed")

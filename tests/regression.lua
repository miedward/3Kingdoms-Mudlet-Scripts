local line, selectedFirst, selectedLast
local console, lineNumber, cursor = {}, 0, 0
local events, commands, chat, notices = {}, {}, {}, {}
local handlers, timers = {}, {}
local nextTimer = 0
local promptTriggers = {}
local nextTrigger = 0

local function registerPrompt(kind, callback)
  nextTrigger = nextTrigger + 1
  promptTriggers[nextTrigger] = {kind = kind, callback = callback}
  return nextTrigger
end

function tempPromptTrigger(callback)
  return registerPrompt("native", callback)
end

function tempRegexTrigger(pattern, callback)
  assert(pattern == [[^>\s*$]])
  return registerPrompt("fallback", callback)
end

function killTrigger(id)
  promptTriggers[id] = nil
end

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
function getLineNumber() return cursor end
function moveCursor(_, y)
  if console[y] == nil then return false end
  cursor, line = y, console[y]
  return true
end
function deleteLine()
  line, console[cursor] = nil, ""
end
function deselect() selectedFirst, selectedLast = nil, nil end
function echo(message) notices[#notices + 1] = message end
cecho = echo

function selectString(text, occurrence)
  local searchFrom = 1
  for _ = 1, occurrence do
    selectedFirst, selectedLast = line:find(text, searchFrom, true)
    if not selectedLast then break end
    searchFrom = selectedLast + 1
  end
  return selectedFirst and selectedFirst - 1 or -1
end

function replace(text)
  line = line:sub(1, selectedFirst - 1) .. text .. line:sub(selectedLast + 1)
  console[cursor] = line
end

function send(command) commands[#commands + 1] = command end
function getCharacterName() return "Tester" end
local connected = false
function getConnectionInfo() return "3k.org", 3000, connected end
function saveWindowLayout() end
function getTime() return "12:00:00.000" end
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
  lineNumber = lineNumber + 1
  line, cursor = text, lineNumber
  console[cursor] = text
  dofile("src/triggers/mip/MIP_Capture.lua")
  return line
end

-- The Sii script can load before the core and its automatic callbacks stay inert.
dofile("siibot3k/src/scripts/Sii_Script.lua")
Siibot3k.printEnv()
Siibot3k.setAutomation(true)
equal(#commands, 0)
assert(not Siibot3k.automationIsEnabled())

dofile("src/scripts/mip/mip_controller.lua")
dofile("src/scripts/mip/capture.lua")
dofile("src/scripts/three_klient.lua")
dofile("src/scripts/mip/startup.lua")
dofile("src/scripts/mip/startup.lua")
dofile("src/scripts/ui/ui_controller.lua")
dofile("src/scripts/ui/chat_monitor.lua")

local mip, ui = ThreeKlient.mip, ThreeKlient.ui
local hookCalls, teardownCalls, statusUpdates = 0, 0, 0
registerNamedEventHandler("regression", "Vitals received", "ThreeKlientCharVitals", function()
  hookCalls = hookCalls + 1
end)

local makeChat = ui.setupChat
ui.setupChat = nil
local beforeInstallNotice = #notices
raiseEvent("sysInstall", "3Klient")
equal(#notices, beforeInstallNotice)
assert(ui.setupTimer)
local retry = ui.setupTimer
local timer = timers[retry]
timers[retry] = nil
local function newWidget(_, _, parent)
  local function noop() end
  local function setStyleSheet(self, css) self.css = css end
  return {
    parent = parent,
    front = {setStyleSheet = setStyleSheet},
    back = {setStyleSheet = setStyleSheet},
    show = noop, hide = noop, echo = noop,
    setStyleSheet = noop, setFontSize = noop, setTitle = noop,
    setValue = function(self, value, maximum, label)
      self.value, self.maximum, self.label = value, maximum, label
    end,
    delete = function() teardownCalls = teardownCalls + 1 end,
  }
end
local widget = {new = newWidget}
Adjustable = {Container = widget}
Geyser = {HBox = widget, VBox = widget, Gauge = widget, Label = widget}
dofile("src/scripts/ui/vitals.lua")
assert(makeChat)
ui.setupChat = function()
  ui.chatMonitor = {
    show = function() end, hide = function() end,
    delete = function() teardownCalls = teardownCalls + 1 end,
    echo = function(_, message) chat[#chat + 1] = message end,
  }
end
local updateVitalsUI = ui.onVitalsUpdate
ui.onVitalsUpdate = function()
  statusUpdates = statusUpdates + 1
  updateVitalsUI()
end
timer()
assert(ui.ready)
equal(ui.setupTimer, nil)
equal(ui.gauges.xp.parent, ui.column1)
equal(ui.gauges.xp.label, "<center>XP —</center>")

connected = true
raiseEvent("sysInstall", "Unrelated package")
equal(#notices, beforeInstallNotice)
raiseEvent("sysInstall", "3Klient")
equal(#notices, beforeInstallNotice + 1)
assert(notices[#notices]:find("enter startMIP", 1, true))
equal(#commands, 0)
equal(mip.sessionCode, nil)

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
equal(receive(malformed), nil)
equal(mip.vitals.hpcur, 290)
equal(mip.vitals.hpmax, 472)
local truncated = frame("AAC", "12:46"):sub(1, -2)
equal(receive(truncated), truncated)
local foreign = frame("AAC", "12:46", "00001")
equal(receive(foreign), foreign)
local unsupported = frame("CAP", "text")
equal(receive(unsupported), nil)
local beforeMediaCommands, beforeMediaEvents = #commands, #events
local sound = frame("AAA", "soul_chuckle")
equal(sound:sub(9), "015AAAsoul_chuckle")
equal(receive(sound), nil)
equal(receive("> " .. sound .. "ordinary text"), "> ordinary text")
for code, payload in pairs({
  AAB = "portrait~Portrait", AAD = "track~1", AAG = "clip~", AAH = "effect.wav~https://example.invalid/effect.wav",
  BAF = "/obj/monster.c", CDF = "server-file.txt", CCF = "file contents", CEF = "", ZZZ = "future opcode"
}) do
  equal(receive(frame(code, payload)), nil)
end
equal(#commands, beforeMediaCommands)
equal(#events, beforeMediaEvents)
local foreignSound = frame("AAA", "soul_chuckle", "00001")
equal(receive(foreignSound), foreignSound)
local invalidSoundHeader = "#K%" .. mip.sessionCode .. "xx5AAAsoul_chuckle"
equal(receive(invalidSoundHeader), invalidSoundHeader)

local splitSound = sound:sub(1, -5)
equal(receive(splitSound), splitSound)
local soundRow = lineNumber
equal(receive(sound:sub(-4)), nil)
equal(console[soundRow], "")
equal(receive(sound:sub(1, -2)), sound:sub(1, -2))
equal(receive(">"), ">")
equal(receive(sound:sub(1, -2)), sound:sub(1, -2))
equal(receive("A room title."), "A room title.")

local npcMetadata = "npc~Knight~An Honorable Knight~exa #N/say hi, #N/consider #N/kill #N"
local nounMetadata = "noun~litter~litter~exa #N/search #N"
local itemMetadata = "item~hole~There is a hole here~exa #N"
local function metadataWithExtraWireBytes(payload, extraBytes)
  return "#K%" .. mip.sessionCode .. ("%03dHAA"):format(3 + #payload + extraBytes) .. payload
end

equal(receive(frame("HAA", npcMetadata)), nil)
equal(receive("Room " .. frame("HAB", nounMetadata) .. " description"), "Room  description")
equal(receive("> " .. frame("HAA", itemMetadata)), "> ")
local shortened = metadataWithExtraWireBytes(itemMetadata, 11)
equal(receive(shortened), nil)
equal(receive("There is a hole here."), "There is a hole here.")
equal(receive(shortened .. frame("HAB", nounMetadata)), nil)
local splitMetadata = metadataWithExtraWireBytes(itemMetadata, 9)
local splitPrefix = splitMetadata:sub(1, -9)
equal(receive(splitPrefix), splitPrefix)
local splitRow = lineNumber
equal(receive(splitMetadata:sub(-8)), nil)
equal(console[splitRow], "")
local foreignMetadata = frame("HAA", itemMetadata, "00001")
equal(receive(foreignMetadata), foreignMetadata)
local malformedMetadata = frame("HAB", "noun~litter")
equal(receive(malformedMetadata), nil)
local unknownMetadata = frame("HAA", "unknown~hole~There is a hole here~exa #N")
equal(receive(unknownMetadata), nil)

local roomIDPayload = "29370~A Lonely Highway (e,w,ne)"
local roomIDFrame = frame("BAH", roomIDPayload)
equal(roomIDFrame:sub(9), "034BAH" .. roomIDPayload)
equal(receive(roomIDFrame), nil)
equal(mip.roomId, "29370")
equal(mip.room, "A Lonely Highway")
equal(table.concat(mip.exits, ","), "e,w,ne")
equal(receive("> " .. roomIDFrame .. "A Lonely Highway (e,w,ne)"), "> A Lonely Highway (e,w,ne)")
local foreignRoomID = frame("BAH", roomIDPayload, "00001")
equal(receive(foreignRoomID), foreignRoomID)
local malformedRoomID = frame("BAH", "29370~")
equal(receive(malformedRoomID), nil)

local experiencePayload = "3121128200192~3105723672576~4658585509888~139"
local experienceFrame = frame("BCA", experiencePayload)
equal(experienceFrame:sub(9), "048BCA" .. experiencePayload)
local beforeExperience = hookCalls
equal(receive(experienceFrame), nil)
equal(hookCalls, beforeExperience + 1)
equal(mip.vitals.xpTotal, 3121128200192)
equal(mip.vitals.xpLevelStart, 3105723672576)
equal(mip.vitals.xpNextLevel, 4658585509888)
equal(mip.vitals.level, 139)
local expectedProgress = 100 * (3121128200192 - 3105723672576) / (4658585509888 - 3105723672576)
assert(math.abs(ui.gauges.xp.value - expectedProgress) < 0.000001)
equal(ui.gauges.xp.maximum, 100)
equal(ui.gauges.xp.label, "<center>XP · L139 · 0.99%</center>")
assert(ui.gauges.xp.front.css:find("transparent", 1, true))
assert(ui.gauges.xp.back.css:find("qlineargradient", 1, true))
assert(ui.gauges.xp.back.css:find("border-radius: 5px", 1, true))
equal(receive("> " .. experienceFrame .. "You hit Clay Golem 3 times for 15680 damage."),
  "> You hit Clay Golem 3 times for 15680 damage.")
local foreignExperience = frame("BCA", experiencePayload, "00001")
equal(receive(foreignExperience), foreignExperience)
local malformedExperience = frame("BCA", "3121128200192~3105723672576~invalid~139")
equal(receive(malformedExperience), nil)
equal(mip.vitals.xpTotal, 3121128200192)
receive(frame("BCA", "4658585509888~4658585509888~6987878268416~140"))
equal(mip.vitals.level, 140)
equal(ui.gauges.xp.value, 0)
equal(ui.gauges.xp.label, "<center>XP · L140 · 0.00%</center>")
receive(frame("BCA", "4658585509888~4658585509888~0~140"))
equal(ui.gauges.xp.label, "<center>XP —</center>")

local beforeStatus = statusUpdates
equal(receive("prefix " .. frame("AAC", "12:46") .. " text " .. frame("BAE", "0.5") .. " suffix"),
  "prefix  text  suffix")
equal(mip.vitals.reboot, "12:46")
equal(mip.vitals.mudlag, "0.5")
equal(statusUpdates, beforeStatus + 2)
equal(receive(frame("CAF", "x") .. frame("AAF", "03:20")), nil)
equal(mip.vitals.uptime, "03:20")

receive(frame("CAA", "guild~~Ada~Ada: hello~again"))
equal(chat[#chat], "Ada: hello~again\n")
receive(frame("BAB", "~Fred~Hi"))
equal(chat[#chat], "Fred tells you: Hi\n")
receive(frame("BAB", "x~Fred~Hi"))
equal(chat[#chat], "You tell Fred: Hi\n")
local beforeCombatSpam = #chat
receive(frame("BAB", "~Mud~Golem looks visibly weaker!"))
receive(frame("BAB", "~Stone~Golem looks more vulnerable!"))
receive(frame("BAB", "~Angry~Horse looks more vulnerable!"))
receive(frame("BAB", "~Leeva~looks more vulnerable!"))
receive(frame("BAB", "~Leeva~looks visibly weaker!"))
equal(#chat, beforeCombatSpam)

receive(frame("BAB", "~Darkness~greets you warmly."))
equal(chat[#chat], "Darkness tells you: greets you warmly.\n")
receive(frame("CAA", "cgame~~Gargoyle~Gargoyle <cgame>: Darkness has joined the game."))
equal(chat[#chat], "Gargoyle <cgame>: Darkness has joined the game.\n")
equal(#chat, beforeCombatSpam + 2)

local slimeMessage = "[Slime Event] Hyuga's slime Squeeble has reached level 2!"
local slimePayload = "slime chat~Slime Chat~Hyuga~" .. slimeMessage
local shortSlime = "#K%" .. mip.sessionCode .. "089CAA" .. slimePayload
equal(#shortSlime:sub(12), 88)
equal(receive(shortSlime), nil)
equal(receive(">"), ">")
equal(chat[#chat], slimeMessage .. "\n")
equal(receive("> " .. shortSlime .. frame("BAE", "0.6")), "> ")
equal(chat[#chat], slimeMessage .. "\n")
equal(mip.vitals.mudlag, "0.6")
local splitSlime = shortSlime:sub(1, -10)
equal(receive(splitSlime), splitSlime)
local slimeRow = lineNumber
equal(receive(shortSlime:sub(-9)), nil)
equal(chat[#chat], slimeMessage .. "\n")
equal(console[slimeRow], "")

local badTell = frame("BAB", "z~Fred~Hi")
equal(receive(badTell), nil)

-- Every possible single split, including inside the marker, session, length and opcode.
local splitVitals = frame("FFF", "A355~B500")
for cut = 1, #splitVitals - 1 do
  local before = hookCalls
  local fragmentLine = lineNumber + 1
  equal(receive("prefix " .. splitVitals:sub(1, cut)), "prefix " .. splitVitals:sub(1, cut))
  equal(hookCalls, before)
  equal(receive(splitVitals:sub(cut + 1) .. " suffix"), " suffix")
  equal(console[fragmentLine], "prefix ")
  equal(hookCalls, before + 1)
  equal(mip.vitals.hpcur, 355)
end

local splitParty = frame("CAA", "ptell~Party~Ada~hello_world")
local breakAt = assert(splitParty:find("hello", 1, true)) + 4
local partyFirstLine = lineNumber + 1
receive(splitParty:sub(1, 2))
receive(splitParty:sub(3, breakAt))
equal(receive(splitParty:sub(breakAt + 1) .. frame("FFF", "A356")), nil)
equal(console[partyFirstLine], "")
equal(console[partyFirstLine + 1], "")
equal(chat[#chat], "hello\n_world\n")
equal(mip.vitals.hpcur, 356)

local abandoned = frame("FFF", "A420~B500"):sub(1, -2)
local abandonedLine = lineNumber + 1
receive(abandoned)
equal(receive(frame("FFF", "A357")), nil)
equal(console[abandonedLine], abandoned)
equal(mip.vitals.hpcur, 357)

local editedLine = lineNumber + 1
receive(splitVitals:sub(1, 14))
console[editedLine] = console[editedLine] .. " [external edit]"
equal(receive(splitVitals:sub(15) .. " suffix"), " suffix")
equal(console[editedLine], splitVitals:sub(1, 14) .. " [external edit]")
equal(mip.vitals.hpcur, 355)
receive(frame("FFF", "A357"))

local incompleteClock = frame("AAC", "12:46"):sub(1, -2)
local clockLine = lineNumber + 1
receive(incompleteClock)
equal(receive("Ordinary text from the game"), "Ordinary text from the game")
equal(console[clockLine], incompleteClock)

local pendingLine = lineNumber + 1
receive(splitVitals:sub(1, 15))
local expiry = timers[nextTimer]
assert(expiry)
timers[nextTimer] = nil
expiry()
equal(receive(splitVitals:sub(16)), splitVitals:sub(16))
equal(console[pendingLine], splitVitals:sub(1, 15))
equal(mip.vitals.hpcur, 357)

local roundCounts = {}
registerNamedEventHandler("regression", "MIP round", "ThreeKlientMIPRound", function(_, round)
  roundCounts[#roundCounts + 1] = round
end)
local noticesBeforeMetadata = #notices
equal(receive("> " .. frame("HAB", nounMetadata)), "> ")
equal(#notices, noticesBeforeMetadata)
receive(frame("FFF", "A~360~N~42"))
equal(mip.vitals.roundcount, 42)
receive(frame("FFF", "N42"))
receive(frame("FFF", "N44"))
equal(#roundCounts, 2)
equal(roundCounts[1], 42)
equal(roundCounts[2], 44)
local badRound = frame("FFF", "N2.5")
equal(receive(badRound), nil)
equal(mip.vitals.roundcount, 44)

dofile("src/aliases/start_mip.lua")
map = {}
receive(frame("BAD", "Dark forest"))
equal(mip.room, "Dark forest")
map.prompt = {}
receive(frame("BAD", "Open field") .. frame("DDD", "n e ne u"))
equal(map.prompt.room, "Open field")
equal(map.prompt.exits, "n,e,ne,u")
equal(mip.exits[3], "ne")
equal(events[#events], "onNewRoom")

local mappedRooms = {}
registerNamedEventHandler("regression", "Mapped room snapshots", "onNewRoom", function(_, exits)
  mappedRooms[#mappedRooms + 1] = {map.prompt.room, exits}
end)
receive(frame("BAH", roomIDPayload))
equal(#mappedRooms, 1)
equal(mappedRooms[1][1], "A Lonely Highway")
equal(mappedRooms[1][2], "e,w,ne")
receive(frame("BAD", "Legacy highway") .. frame("DDD", "w e ne"))
equal(#mappedRooms, 1)
equal(mip.roomId, "29370")
equal(mip.room, "A Lonely Highway")
equal(table.concat(mip.exits, ","), "e,w,ne")

receive(frame("BAH", "29371~A Cave") .. frame("DDD", "n u"))
equal(#mappedRooms, 2)
equal(mappedRooms[2][1], "A Cave")
equal(mappedRooms[2][2], "n,u")
equal(mip.roomId, "29371")
receive(frame("BAH", "29372~A Dead End ()"))
equal(#mappedRooms, 3)
equal(mappedRooms[3][2], "")
equal(#mip.exits, 0)

-- The default works without /sii on. /sii off suppresses automatic commands.
assert(Siibot3k.automationIsEnabled())
local beforeCommands = #commands
Siibot3k.onCorpse("Someone else")
equal(#commands, beforeCommands)
Siibot3k.onCorpse("tester's broodlings")
equal(#commands, beforeCommands + 4)
matches = {"", "off"}
dofile("siibot3k/src/aliases/sii_automation.lua")
Siibot3k.onCorpse("Tester")
equal(#commands, beforeCommands + 4)
matches = {"", "on"}
dofile("siibot3k/src/aliases/sii_automation.lua")
assert(Siibot3k.automationIsEnabled())

local function killTarget(target)
  matches = {"Party member dealt the killing blow to " .. target .. ".", "Party member", target}
  dofile("src/triggers/MIP_Corpse_Trigger.lua")
end

local transitions = {}
registerNamedEventHandler("regression", "Combat transitions", "ThreeKlientCombatChanged",
  function(_, target, previous)
    transitions[#transitions + 1] = {target, previous}
  end)

local combatRounds = {}
registerNamedEventHandler("regression", "Combat rounds", "ThreeKlientCombatRound",
  function(_, round, target, encounter)
    combatRounds[#combatRounds + 1] = {round, target, encounter}
  end)
local function sent(command)
  local count = 0
  for _, value in ipairs(commands) do
    if value == command then count = count + 1 end
  end
  return count
end

local beforeAssault = sent("assault")
receive(frame("FFF", "KThe Wraith~C99~D100~G90~H100~L100~N1"))
assert(mip.hasEnemy())
equal(sent("assault"), beforeAssault + 1)
equal(#combatRounds, 1)
equal(combatRounds[1][1], 1)
equal(combatRounds[1][2], "The Wraith")
receive(frame("FFF", "N1"))
receive(frame("FFF", "C98"))
equal(sent("assault"), beforeAssault + 1)
equal(#combatRounds, 1)

killTarget("Unrelated guard")
assert(mip.hasEnemy())
equal(mip.vitals.enemyname, "The Wraith")
equal(#transitions, 1)

receive(frame("FFF", "G10~N2"))
equal(sent("assault"), beforeAssault + 1)
receive(frame("FFF", "G90~N4"))
equal(sent("assault"), beforeAssault + 2)
equal(#combatRounds, 3)
equal(combatRounds[3][1], 4)
receive(frame("FFF", "N3"))
receive(frame("FFF", "N4"))
equal(sent("assault"), beforeAssault + 2)
killTarget("wraith")
assert(not mip.hasEnemy())
equal(mip.vitals.enemyname, "")
equal(transitions[2][1], "")
equal(transitions[2][2], "The Wraith")
receive(frame("FFF", "Kthe Wraith~L90~G90~N5"))
receive(frame("FFF", "L80"))
equal(sent("assault"), beforeAssault + 2)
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

receive(frame("FFF", "N0"))
receive(frame("FFF", "KGuard~N1"))
equal(sent("assault"), beforeAssault + 3)
assert(combatRounds[#combatRounds][3] ~= combatRounds[1][3])
local previousEncounter = combatRounds[#combatRounds][3]
receive(frame("FFF", "N0"))
assert(not mip.hasEnemy())
receive(frame("FFF", "N0"))
receive(frame("FFF", "N2"))
equal(sent("assault"), beforeAssault + 3)
receive(frame("FFF", "N0"))
receive(frame("FFF", "KGuard~N1"))
equal(sent("assault"), beforeAssault + 4)
assert(combatRounds[#combatRounds][3] ~= previousEncounter)
receive(frame("FFF", "N0"))
receive(frame("FFF", "KNew Guard~N0"))
assert(not mip.hasEnemy())
receive(frame("FFF", "N1"))
equal(mip.vitals.enemyname, "New Guard")
equal(sent("assault"), beforeAssault + 5)

-- A fresh session reads both buff counts from MIP without the legacy HP-bar triggers.
dofile("src/aliases/start_mip.lua")
local beforeBloodRush, beforeRoot = sent("bloodrush"), sent("root brood")
receive(frame("FFF", "IGL: adept Brood:0 R:2 CON:15/18~J<gBst: 2 (.) SH: Off Amp:8 BR: 3 PE:3 M: 3>"))
equal(sent("bloodrush"), beforeBloodRush)
equal(sent("root brood"), beforeRoot)
receive(frame("FFF", "KWight~N1"))
receive(frame("FFF", "N2"))
equal(sent("bloodrush"), beforeBloodRush + 1)
equal(sent("root brood"), beforeRoot + 1)

-- Charges arriving after combat start apply to the next encounter.
dofile("src/aliases/start_mip.lua")
local beforeOpening = sent("subvert")
receive(frame("FFF", "KWight~N1"))
equal(sent("subvert"), beforeOpening + 1)
equal(sent("bloodrush"), beforeBloodRush + 1)
equal(sent("root brood"), beforeRoot + 1)
receive(frame("FFF", "IGL: adept Brood:0 R:0 CON:15/18~JBst: 2 BR: 2~N2"))
line = "GL: adept Brood:0 R:1 CON:15/18"
dofile("siibot3k/src/triggers/Sii_Combat_Buff_Status.lua")
receive(frame("FFF", "KGhoul~N3"))
equal(sent("subvert"), beforeOpening + 1)
equal(sent("bloodrush"), beforeBloodRush + 1)
equal(sent("root brood"), beforeRoot + 1)
receive(frame("FFF", "N0"))
receive(frame("FFF", "KWight~N1"))
equal(sent("subvert"), beforeOpening + 2)
equal(sent("bloodrush"), beforeBloodRush + 2)
equal(sent("root brood"), beforeRoot + 2)

-- Disabled rounds leave the opener available. Once sent, it never repeats in that fight.
receive(frame("FFF", "N0"))
Siibot3k.setAutomation(false)
receive(frame("FFF", "KGhoul~N1"))
equal(sent("subvert"), beforeOpening + 2)
equal(sent("bloodrush"), beforeBloodRush + 2)
equal(sent("root brood"), beforeRoot + 2)

Siibot3k.setAutomation(true)
receive(frame("FFF", "N2"))
equal(sent("subvert"), beforeOpening + 3)
equal(sent("bloodrush"), beforeBloodRush + 3)
equal(sent("root brood"), beforeRoot + 3)
Siibot3k.setAutomation(false)
receive(frame("FFF", "N3"))
Siibot3k.setAutomation(true)
receive(frame("FFF", "N4"))
equal(sent("subvert"), beforeOpening + 3)
equal(sent("bloodrush"), beforeBloodRush + 3)
equal(sent("root brood"), beforeRoot + 3)

Siibot3k.toggleHealbot()
receive(frame("FFF", "A1000~B1000"))
local function verifyRegenBoundary(hp, command)
  local before = #commands
  receive(frame("FFF", "A" .. hp))
  equal(#commands, before + 1)
  equal(commands[#commands], command)
end
verifyRegenBoundary(799, "10")
verifyRegenBoundary(800, "9")
verifyRegenBoundary(850, "8")
verifyRegenBoundary(900, "7")
verifyRegenBoundary(950, "6")
verifyRegenBoundary(990, "4")

local helpBefore = sent("ptell I need help!")
local recoveryBefore = sent("collect dna from corpse")
receive(frame("FFF", "A35~B100~E50~F200"))
receive(frame("FFF", "A34~E49"))
equal(sent("ptell I need help!"), helpBefore + 1)
equal(sent("collect dna from corpse"), recoveryBefore + 1)

-- The absolute fortitude cutoff works before a maximum arrives, with or without an enemy.
dofile("src/aliases/start_mip.lua")
assert(mip.vitals.gp1max == nil)
receive(frame("FFF", "KGuard~N1~E100"))
assert(mip.hasEnemy())
local beforeFortCommands = #commands
receive(frame("FFF", "E99"))
local fortCommands = "unwrap|boost|envelop corpse|collect dna from corpse|icof"
equal(table.concat(commands, "|", beforeFortCommands + 1), fortCommands)
receive(frame("FFF", "N0~E0"))
assert(not mip.hasEnemy())
equal(#commands, beforeFortCommands + 5)
receive(frame("FFF", "E100"))
beforeFortCommands = #commands
receive(frame("FFF", "E99"))
equal(table.concat(commands, "|", beforeFortCommands + 1), fortCommands)
receive(frame("FFF", "E100"))
beforeFortCommands = #commands
receive(frame("FFF", "E0~F0"))
equal(#commands, beforeFortCommands)

local oldSession = mip.sessionCode
receive(frame("FFF", "A400"):sub(1, 14))
local fragmentTimer = nextTimer
assert(timers[fragmentTimer])
raiseEvent("sysDisconnectionEvent")
equal(timers[fragmentTimer], nil)
assert(not mip.hasEnemy())
equal(mip.sessionCode, nil)
equal(next(mip.vitals), nil)
equal(ui.gauges.xp.value, 0)
equal(ui.gauges.xp.label, "<center>XP —</center>")
equal(mip.room, nil)
equal(mip.roomId, nil)
assert(startupEnabled)
assert(Siibot3k.automationIsEnabled())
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
assert(not mip.hasEnemy())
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
equal(#damage.session.history, 1)
equal(damage.session.history[1].totalDamage, 0)
equal(damage.session.history[1].attacks, 1)
equal(damage.session.mobs["Training dummy"].combats, 2)
damage.showSummary()
assert(table.concat(notices):find("Last combat<reset>: Training dummy, <white>0", 1, true))

-- A round reset stops commands before the final Numbers report arrives.
damage.reset()
receive(frame("FFF", "KTraining dummy~N1"))
recordDamage("2", "600")
receive(frame("FFF", "N0"))
assert(not mip.hasEnemy())
local closingTimer = damage.finishTimer
assert(closingTimer)
killTarget("training dummy")
equal(damage.finishTimer, closingTimer)
recordDamage("1", "300")
equal(damage.session.combats, 0)
local finish = timers[closingTimer]
timers[closingTimer] = nil
finish()
equal(damage.session.history[1].totalDamage, 900)
equal(damage.session.history[1].attacks, 2)

-- Loading legacy data retains the latest fight and existing aggregate totals.
damage.session.history = {{totalDamage = 15}, {totalDamage = 900, attacks = 2}}
dofile("src/scripts/damage_tracker.lua")
equal(#damage.session.history, 1)
equal(damage.session.history[1].totalDamage, 900)
equal(damage.session.totalDamage, 900)
local savedHistory = damage.session.history
damage.recordHit("Training dummy", 1, 100)
equal(damage.session.history, savedHistory)
equal(damage.session.totalDamage, 1000)

-- A pending glance completes on either a native prompt or the text fallback.
dofile("src/scripts/paulWalker/walker.lua")
assert(walker_current_path == nil)
local beforeRouteStatus = #notices
dofile("src/aliases/paulWalker/status.lua")
equal(table.concat(notices, "", beforeRouteStatus + 1), "none\n1\nfalse\nfalse\n")

-- Color matches outside a requested room scan must ignore uninitialized counters.
walker_roomPlayers, walker_mobs = nil, nil
matches = {"A wandering guard"}
dofile("src/triggers/paulWalker/MobTrigger.lua")
dofile("src/triggers/paulWalker/PlayerTrigger.lua")
equal(walker_roomPlayers, nil)
equal(walker_mobs, nil)

stepperBot.paths.regression = {"north", "south"}
walker_current_path, walker_position = "regression", 1
dofile("src/aliases/paulWalker/hunt.lua")
equal(commands[#commands], "glance")
equal(next(promptTriggers), nil)
receive(frame("BAH", "29370~A Lonely Highway (e,w,ne)"))
local armedPrompt = stepperBot.handlerID.roomPrompt
receive(frame("DDD", "e w ne"))
dofile("src/triggers/paulWalker/RoomTrigger.lua")
equal(stepperBot.handlerID.roomPrompt, armedPrompt)
local native = promptTriggers[stepperBot.handlerID.roomPrompt].callback
local fallback = promptTriggers[stepperBot.handlerID.roomPromptFallback].callback
matches = {"A wandering guard"}
dofile("src/triggers/paulWalker/MobTrigger.lua")
dofile("src/triggers/paulWalker/PlayerTrigger.lua")
equal(#walker_mobs, 1)
equal(walker_roomPlayers, 1)
local beforeMove = #commands
receive(frame("FFF", "N0"))
equal(#commands, beforeMove)
native()
fallback()
equal(#commands, beforeMove + 1)
equal(commands[#commands], "north")
equal(next(promptTriggers), nil)

dofile("src/triggers/paulWalker/RoomTrigger.lua")
fallback()
equal(#commands, beforeMove + 1)
promptTriggers[stepperBot.handlerID.roomPromptFallback].callback()
equal(commands[#commands], "south")
dofile("src/triggers/paulWalker/RoomTrigger.lua")
local stoppingPrompt = promptTriggers[stepperBot.handlerID.roomPrompt].callback
dofile("src/aliases/paulWalker/stopBot.lua")
local afterStop = #commands
stoppingPrompt()
equal(#commands, afterStop)
equal(next(promptTriggers), nil)

-- MIP traffic leaves prompts intact, and a missing mob can only restart one scan.
local previousOutput = #notices
equal(receive(">" .. frame("FFF", "N0")), ">")
equal(#notices, previousOutput)

walker_position = 1
dofile("src/aliases/paulWalker/hunt.lua")
receive(frame("BAH", "29371~A Guard Post (n,s)"))
walker_mobs = {"white foot soldier"}
dofile("src/triggers/paulWalker/RoomTrigger.lua")
local nativeAttack = promptTriggers[stepperBot.handlerID.roomPrompt].callback
local fallbackAttack = promptTriggers[stepperBot.handlerID.roomPromptFallback].callback
local beforeAttack = #commands
nativeAttack()
fallbackAttack()
equal(#commands, beforeAttack + 1)
equal(commands[#commands], "kill soldier")
matches = {"There is no guard here.", "guard"}
dofile("src/triggers/paulWalker/Missing_Target.lua")
equal(#commands, beforeAttack + 1)
matches = {"There is no soldier here.", "soldier"}
dofile("src/triggers/paulWalker/Missing_Target.lua")
dofile("src/triggers/paulWalker/Missing_Target.lua")
equal(#commands, beforeAttack + 2)
equal(commands[#commands], "glance")

dofile("src/triggers/paulWalker/RoomTrigger.lua")
walker_mobs = {"white foot soldier"}
promptTriggers[stepperBot.handlerID.roomPromptFallback].callback()
equal(#commands, beforeAttack + 3)
equal(commands[#commands], "north")
dofile("src/aliases/paulWalker/stopBot.lua")

-- Only the matching killing-blow text queues a post-fight scan.
-- A MIP clear alone keeps the stepper paused.
local function beginStepperFight()
  walker_position = 1
  dofile("src/aliases/paulWalker/hunt.lua")
  dofile("src/triggers/paulWalker/RoomTrigger.lua")
  walker_mobs = {"white foot soldier"}
  promptTriggers[stepperBot.handlerID.roomPromptFallback].callback()
  equal(commands[#commands], "kill soldier")
end

local function firePostKillTimer(id)
  local run = assert(timers[id])
  timers[id] = nil
  run()
end

deadmanStatus = true
mip.clearCombat()
beginStepperFight()
killTarget("Unrelated guard")
equal(stepperBot.handlerID.afterKill, nil)
receive(frame("FFF", "KThe White Foot Soldier~N1"))
receive(frame("FFF", "N0"))
equal(stepperBot.handlerID.afterKill, nil)
assert(walker_killing)
killTarget("White Foot Soldier")
local postKill = assert(stepperBot.handlerID.afterKill)
killTarget("White Foot Soldier")
equal(stepperBot.handlerID.afterKill, postKill)
local beforeResume = #commands
firePostKillTimer(postKill)
equal(#commands, beforeResume + 1)
equal(commands[#commands], "glance")
equal(next(promptTriggers), nil)
map = nil
receive(frame("DDD", "n s"))
local postKillPrompt = promptTriggers[stepperBot.handlerID.roomPromptFallback].callback
postKillPrompt()
postKillPrompt()
equal(#commands, beforeResume + 2)
equal(commands[#commands], "north")

-- The text fallback works with no active MIP target and respects the deadman timer.
beginStepperFight()
killTarget("White Foot Soldier")
postKill = assert(stepperBot.handlerID.afterKill)
deadmanStatus = false
beforeResume = #commands
firePostKillTimer(postKill)
equal(#commands, beforeResume)
equal(commands[#commands], "kill soldier")
dofile("src/aliases/paulWalker/stopBot.lua")

-- A mob engaging during a room scan cancels both prompt callbacks.
Siibot3k.setAutomation(false)
deadmanStatus = true
dofile("src/aliases/paulWalker/hunt.lua")
dofile("src/triggers/paulWalker/RoomTrigger.lua")
local pendingPrompt = promptTriggers[stepperBot.handlerID.roomPrompt].callback
local beforeAmbush = #commands
matches = {"Clay Golem [scratched] [90%] attacking you!."}
dofile("src/triggers/paulWalker/MobTrigger.lua")
pendingPrompt()
assert(walker_killing)
equal(#commands, beforeAmbush)
killTarget("Clay Golem")
postKill = assert(stepperBot.handlerID.afterKill)

-- An attack during the post-kill delay cancels the queued rescan.
local staleTimer = timers[postKill]
receive(frame("FFF", "KGlass Golem~N1"))
equal(stepperBot.handlerID.afterKill, nil)
equal(timers[postKill], nil)
staleTimer()
equal(#commands, beforeAmbush)
receive(frame("FFF", "N0"))
assert(walker_killing)
equal(next(promptTriggers), nil)
dofile("src/aliases/paulWalker/hunt.lua")
equal(#commands, beforeAmbush + 1)
equal(commands[#commands], "glance")
assert(not walker_killing)

-- MIP can independently cancel a room scan even before occupants are seen.
receive(frame("BAH", "29370~A Lonely Highway (e,w,ne)"))
pendingPrompt = promptTriggers[stepperBot.handlerID.roomPrompt].callback
receive(frame("FFF", "KStone Golem~N1"))
pendingPrompt()
equal(#commands, beforeAmbush + 1)
assert(walker_killing)
dofile("src/aliases/paulWalker/hunt.lua")
equal(#commands, beforeAmbush + 1)
assert(walker_killing)
dofile("src/aliases/paulWalker/stopBot.lua")

-- Travel aliases cancel active hunts before sending either direction of a route.
dofile("src/scripts/speedwalkBot/3kspeedwalk.lua")
local walkSegments = {}
function speedwalk(segment, backwards)
  assert(not walker_active)
  assert(not backwards)
  walkSegments[#walkSegments + 1] = segment
end
mip.clearCombat()
dofile("src/aliases/paulWalker/hunt.lua")
dofile("src/triggers/paulWalker/RoomTrigger.lua")
local oldTravelPrompt = promptTriggers[stepperBot.handlerID.roomPrompt].callback
matches = {"", "vault"}
local beforeTravel = #commands
dofile("src/aliases/speedwalkBot/speedwalk_to.lua")
oldTravelPrompt()
equal(#commands, beforeTravel)
equal(next(promptTriggers), nil)
equal(walkSegments[1], "e s 2e 3s 2e n e 3n e d s w s w 2s w d 2w 3n 4e n e 4d")

matches = {"", "antcave"}
dofile("src/aliases/speedwalkBot/speedwalk_to.lua")
equal(commands[beforeTravel + 1], "portal")
equal(commands[beforeTravel + 2], "leave")
equal(walkSegments[2], "12n")

walker_current_path = "regression"
beginStepperFight()
deadmanStatus = true
killTarget("White Foot Soldier")
local waitingToResume = assert(stepperBot.handlerID.afterKill)
local oldTravelTimer = timers[waitingToResume]
walker_current_path = "hotel"
beforeTravel = #commands
dofile("src/aliases/speedwalkBot/speedwalk_from.lua")
oldTravelTimer()
equal(timers[waitingToResume], nil)
equal(commands[beforeTravel + 1], "out")
equal(commands[beforeTravel + 2], "out")
equal(commands[beforeTravel + 3], "vortex")
equal(#commands, beforeTravel + 3)
dofile("src/aliases/speedwalkBot/speedwalk_list.lua")
assert(notices[#notices]:find("vault", 1, true))
assert(notices[#notices]:find("hotel", 1, true))

Siibot3k.setAutomation(false)
raiseEvent("sysDisconnectionEvent")
raiseEvent("sysConnectionEvent")
assert(not Siibot3k.automationIsEnabled())
Siibot3k.setAutomation(true)

raiseEvent("sysUninstall", "3Klient")
equal(teardownCalls, 2)
equal(handlers.ThreeKlient, nil)
assert(not ui.ready)
assert(not Siibot3k.automationIsEnabled())
raiseEvent("sysUninstall", "siibot3k")
equal(handlers.siibot3k, nil)

print("3Klient and Sii regression tests passed")

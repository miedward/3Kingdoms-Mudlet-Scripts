ThreeKlient = ThreeKlient or {}
ThreeKlient.mip = ThreeKlient.mip or {}

local mip = ThreeKlient.mip
mip.vitals = mip.vitals or {}
mip.combat = mip.combat or {}
local combat = mip.combat
inCombat = combat.target ~= nil
mip.codes = {
  CL_SEND_SOUND = "AAA",
  CL_SEND_IMAGE = "AAB",
  CL_SEND_REBOOT = "AAC",
  CL_SEND_MUSIC = "AAD",
  CL_SEND_UPTIME = "AAF",
  CL_SEND_AVI = "AAG",
  CL_DOWNLOAD_MEDIA = "AAH",
  CL_SEND_SPECIAL = "BAA",
  CL_SEND_TELL = "BAB",
  CL_SEND_SPECIAL2 = "BAC",
  CL_SEND_ROOM = "BAD",
  CL_SEND_MUDLAG = "BAE",
  CL_SEND_EDIT = "BAF",
  CL_GP1_MASK = "BBA",
  CL_GP2_MASK = "BBB",
  CL_HP_MASK = "BBC",
  CL_SP_MASK = "BBD",
  CL_SEND_CAPTION = "CAP",
  CL_SEND_BEGIN_FILE = "CDF",
  CL_SEND_CONT_FILE = "CCF",
  CL_SEND_END_FILE = "CEF",
  CL_SEND_CHAT = "CAA",
  CL_SEND_ROOMCODE = "DDD",
  CL_SEND_HPBAR = "FFF",
}

local vitalFields = {
  A = "hpcur", B = "hpmax", C = "spcur", D = "spmax",
  E = "gp1cur", F = "gp1max", G = "gp2cur", H = "gp2max",
  I = "gline1", J = "gline2", K = "enemyname", L = "enemyhp", M = "attimg",
}

local numericFields = {
  A = true, B = true, C = true, D = true,
  E = true, F = true, G = true, H = true, L = true,
}

local function splitFields(payload, count)
  local fields, start = {}, 1
  for i = 1, count - 1 do
    local separator = payload:find("~", start, true)
    if not separator then return end
    fields[i] = payload:sub(start, separator - 1)
    start = separator + 1
  end
  fields[count] = payload:sub(start)
  return fields
end

local function decodeVitals(payload)
  local fields = {}
  for field in (payload .. "~"):gmatch("(.-)~") do
    fields[#fields + 1] = field
  end

  -- 3Klient has historically accepted alternating keys and values.
  -- Portal v9 puts each key directly before its value.
  local paired = #fields % 2 == 0
  if #fields == 2 and not numericFields[fields[1]] then
    local nextKey = fields[2]:sub(1, 1)
    if numericFields[nextKey] and tonumber(fields[2]:sub(2)) then
      paired = false
    end
  end
  for i = 1, #fields, 2 do
    if not vitalFields[fields[i]] then
      paired = false
      break
    end
  end

  local delta = {}
  for i = 1, #fields, paired and 2 or 1 do
    local field = fields[i]
    -- A trailing delimiter is valid when clearing text, such as K~.
    if field ~= "" or i ~= #fields then
      local key = field:sub(1, 1)
      local name = vitalFields[key]
      if not name then return end
      local value = paired and fields[i + 1] or field:sub(2)
      if numericFields[key] then
        value = tonumber(value)
        if not value or value ~= value or math.abs(value) == math.huge then return end
      end
      delta[name] = value
    end
  end
  if next(delta) then return delta end
end

local function enemyKey(name)
  if type(name) ~= "string" then return end
  local key = name:lower():match("^%s*(.-)%s*$")
  if #key <= 1 or key == "enemy" or key == "none" then return end
  return (key:gsub("^the%s+", ""):gsub("^an?%s+", ""))
end

local function setCombatTarget(target, key)
  combat.target = target
  combat.key = key
  if key then combat.lastKey = key end
  inCombat = target ~= nil
end

local function notifyCombatChange(previous)
  if enemyKey(previous) ~= combat.key then
    raiseEvent("ThreeKlientCombatChanged", combat.target or "", previous or "")
  end
end

local function applyEnemyDelta(delta)
  if delta.enemyname == nil then
    if combat.defeatedKey and not combat.target then
      delta.enemyhp, delta.attimg = nil, nil
    end
    return
  end

  local key = enemyKey(delta.enemyname)
  if key and key == combat.defeatedKey then
    delta.enemyname, delta.enemyhp, delta.attimg = nil, nil, nil
    return
  end

  if key ~= combat.key or not key then
    mip.vitals.enemyhp, mip.vitals.attimg = nil, nil
  end
  if key then
    setCombatTarget(delta.enemyname, key)
  else
    combat.defeatedKey = nil
    setCombatTarget(nil, nil)
  end
end

local function updateVitals(delta)
  local previous = combat.target
  applyEnemyDelta(delta)
  if not next(delta) then return end
  for name, value in pairs(delta) do
    mip.vitals[name] = value
  end
  notifyCombatChange(previous)
  if type(mip.vitalUpdateHook) == "function" then
    local ok, err = pcall(mip.vitalUpdateHook)
    if not ok then
      cecho("<red>3Klient vitalUpdateHook: " .. tostring(err) .. "<reset>\n")
    end
  end
  raiseEvent("ThreeKlientCharVitals")
end

local function mapperPrompt()
  if type(map) == "table" and type(map.prompt) == "table" then
    return map.prompt
  end
end

local function updateRoom(room)
  mip.room = room
  local prompt = mapperPrompt()
  if prompt then prompt.room = room end
end

local function updateExits(payload)
  local exits = {}
  for exit in payload:gmatch("[^~%s]+") do
    exits[#exits + 1] = exit
  end
  mip.exits = exits
  local prompt = mapperPrompt()
  if prompt then
    prompt.exits = table.concat(exits, ",")
    if prompt.room then raiseEvent("onNewRoom", prompt.exits) end
  end
end

local statusFields = {AAC = "reboot", AAF = "uptime", BAE = "mudlag"}

local function prepareFrame(code, payload)
  if code == "FFF" then
    local delta = decodeVitals(payload)
    if delta then return updateVitals, delta end
  elseif code == "CAA" then
    local fields = splitFields(payload, 4)
    if fields and ThreeKlient.ui and ThreeKlient.ui.chatMonitor then
      return mip.parseChat, fields
    end
  elseif code == "BAB" then
    local fields = splitFields(payload, 3)
    if fields and (fields[1] == "" or fields[1] == "x") and fields[2] ~= ""
        and ThreeKlient.ui and ThreeKlient.ui.chatMonitor then
      return mip.parseTell, fields
    end
  elseif code == "BAD" then
    return updateRoom, payload
  elseif code == "DDD" then
    return updateExits, payload
  elseif statusFields[code] then
    local field = statusFields[code]
    return function(value)
      if value ~= mip.vitals[field] then
        mip.vitals[field] = value
        raiseEvent("mip.vitals")
      end
    end, payload
  end
end

function mip.processMIP(code, payload)
  local apply, data = prepareFrame(code, payload)
  if not apply then return false end
  apply(data)
  return true
end

function mip.readMIP()
  if not mip.sessionCode then return end

  local line = getCurrentLine()
  local frames = {}
  local searchFrom = 1
  while true do
    local first, headerEnd, session, count, code =
      line:find("#K%%(%d%d%d%d%d)(%d%d%d)([A-Z][A-Z][A-Z])", searchFrom)
    if not first then break end

    local length = tonumber(count)
    local last = headerEnd + length - 3
    searchFrom = headerEnd + 1
    if session == mip.sessionCode and length >= 3 and last <= #line then
      local apply, data = prepareFrame(code, line:sub(headerEnd + 1, last))
      if apply then
        frames[#frames + 1] = {first = first, last = last, apply = apply, data = data}
      end
      searchFrom = last + 1
    end
  end

  if #frames == 0 then return end

  local covered = 0
  for _, frame in ipairs(frames) do
    covered = covered + frame.last - frame.first + 1
  end
  if covered == #line then
    deleteLine()
  else
    for _, frame in ipairs(frames) do
      if selectString(line:sub(frame.first, frame.last), 1) >= 0 then
        replace("")
      end
    end
    deselect()
  end
  for _, frame in ipairs(frames) do
    frame.apply(frame.data)
  end
end

function mip.clearCombat()
  local previous = combat.target
  if combat.key then combat.defeatedKey = combat.key end
  setCombatTarget(nil, nil)
  mip.vitals.enemyname = ""
  mip.vitals.enemyhp, mip.vitals.attimg = nil, nil
  notifyCombatChange(previous)
end

function mip.markEnemyDefeated(name)
  local key = enemyKey(name)
  if not key or key == combat.defeatedKey or key ~= (combat.key or combat.lastKey) then
    return false
  end
  combat.defeatedKey = key
  mip.clearCombat()
  return true
end

function mip.resetSession()
  local previous = combat.target
  setCombatTarget(nil, nil)
  combat.lastKey, combat.defeatedKey = nil, nil
  mip.sessionCode = nil
  for name in pairs(mip.vitals) do
    mip.vitals[name] = nil
  end
  mip.room, mip.exits = nil, nil
  notifyCombatChange(previous)
  raiseEvent("ThreeKlientSessionReset")
end

function mip.hasEnemy()
  return combat.target ~= nil
end

ThreeKlient = ThreeKlient or {}
ThreeKlient.damage = ThreeKlient.damage or {}

local damage = ThreeKlient.damage

local function newMobStats(name)
  return {
    name = name,
    damage = 0,
    attacks = 0,
    hits = 0,
    combats = 0,
    samples = {},
  }
end

local function newCombat()
  return {
    active = false,
    target = nil,
    totalDamage = 0,
    attacks = 0,
    hits = 0,
    mobs = {},
    samples = {},
  }
end

local function newSession()
  return {
    totalDamage = 0,
    attacks = 0,
    hits = 0,
    combats = 0,
    mobs = {},
    history = {},
    samples = {},
  }
end

local function normalizeMobStats(stats, name)
  stats = stats or newMobStats(name)
  stats.name = stats.name or name
  stats.damage = stats.damage or 0
  stats.attacks = stats.attacks or 0
  stats.hits = stats.hits or 0
  stats.combats = stats.combats or 0
  stats.samples = stats.samples or {}
  return stats
end

local function normalizeCombat(combat)
  combat = combat or newCombat()
  combat.active = combat.active == true
  combat.target = combat.target
  combat.totalDamage = combat.totalDamage or 0
  combat.attacks = combat.attacks or 0
  combat.hits = combat.hits or 0
  combat.mobs = combat.mobs or {}
  combat.samples = combat.samples or {}

  for name, stats in pairs(combat.mobs) do
    combat.mobs[name] = normalizeMobStats(stats, name)
  end

  return combat
end

local function normalizeSession(session)
  session = session or newSession()
  session.totalDamage = session.totalDamage or 0
  session.attacks = session.attacks or 0
  session.hits = session.hits or 0
  session.combats = session.combats or 0
  session.mobs = session.mobs or {}
  session.history = session.history or {}
  session.samples = session.samples or {}

  for name, stats in pairs(session.mobs) do
    session.mobs[name] = normalizeMobStats(stats, name)
  end

  for index, combat in ipairs(session.history) do
    session.history[index] = normalizeCombat(combat)
  end

  return session
end

damage.session = normalizeSession(damage.session)
damage.current = normalizeCombat(damage.current)

local function mobStats(container, name)
  if not container[name] then
    container[name] = newMobStats(name)
  end

  return container[name]
end

local function sortedMobStats(container)
  local mobs = {}

  for _, stats in pairs(container) do
    mobs[#mobs + 1] = stats
  end

  table.sort(mobs, function(left, right)
    if left.damage == right.damage then
      return left.name < right.name
    end

    return left.damage > right.damage
  end)

  return mobs
end

local function fightHasReports(combat)
  return combat and combat.attacks > 0
end

local function parseCount(value)
  if type(value) == "string" then
    if value:find(",", 1, true) then
      local _, groups = value:match("^(%d%d?%d?)(,.*)$")
      if not groups or groups:gsub(",%d%d%d", "") ~= "" then return end
      value = value:gsub(",", "")
    elseif not value:match("^%d+$") then
      return
    end
    value = tonumber(value)
  end

  if type(value) == "number" and value >= 0 and value % 1 == 0 then
    return value
  end
end

local function targetKey(target)
  if not target then return end
  local name = target:lower():match("^%s*(.-)%s*$")
  return (name:gsub("^the%s+", ""):gsub("^an?%s+", ""))
end

local function cancelFinish()
  if damage.finishTimer then
    killTimer(damage.finishTimer)
    damage.finishTimer = nil
  end
  damage.closingKey = nil
end

local function calculateStats(samples)
  local count = #samples
  if count == 0 then
    return nil
  end

  local min = samples[1]
  local max = samples[1]
  local sum = 0
  local zeroCount = 0

  for _, sample in ipairs(samples) do
    if sample < min then
      min = sample
    end

    if sample > max then
      max = sample
    end

    sum = sum + sample
    if sample == 0 then zeroCount = zeroCount + 1 end
  end

  local average = sum / count
  local varianceSum = 0

  for _, sample in ipairs(samples) do
    local delta = sample - average
    varianceSum = varianceSum + (delta * delta)
  end

  return {
    min = min,
    max = max,
    average = average,
    stddev = math.sqrt(varianceSum / count),
    zeroCount = zeroCount,
    damagingAverage = count > zeroCount and sum / (count - zeroCount) or nil,
  }
end

local function formatStatValue(value)
  if math.abs(value - math.floor(value)) < 0.05 then
    return tostring(math.floor(value + 0.5))
  end

  return string.format("%.1f", value)
end

function damage.formatStats(samples)
  local stats = calculateStats(samples or {})
  if not stats then
    return ""
  end

  local summary = string.format(
    "\n  (min %s, max %s, avg %s, stddev %s)",
    formatStatValue(stats.min),
    formatStatValue(stats.max),
    formatStatValue(stats.average),
    formatStatValue(stats.stddev)
  )
  if stats.zeroCount == 0 then return summary end

  summary = summary .. string.format("\n  Zero-damage attacks: %d", stats.zeroCount)
  if stats.damagingAverage then
    summary = summary .. " | Avg on damaging attacks: " .. formatStatValue(stats.damagingAverage)
  end
  return summary
end

function damage.beginCombat(target)
  damage.current.active = true
  damage.current.target = target or damage.current.target
end

function damage.finishCombat()
  cancelFinish()
  if not damage.current.active then
    return
  end

  if fightHasReports(damage.current) then
    local snapshot = {
      target = damage.current.target,
      totalDamage = damage.current.totalDamage,
      attacks = damage.current.attacks,
      hits = damage.current.hits,
      mobs = {},
      samples = {},
    }

    for index, sample in ipairs(damage.current.samples) do
      snapshot.samples[index] = sample
    end

    for name, stats in pairs(damage.current.mobs) do
      snapshot.mobs[name] = {
        name = stats.name,
        damage = stats.damage,
        attacks = stats.attacks,
        hits = stats.hits,
        combats = 1,
        samples = {},
      }

      for index, sample in ipairs(stats.samples) do
        snapshot.mobs[name].samples[index] = sample
      end

      local sessionMob = mobStats(damage.session.mobs, name)
      sessionMob.combats = sessionMob.combats + 1
    end

    damage.session.combats = damage.session.combats + 1
    damage.session.history[#damage.session.history + 1] = snapshot
  end

  damage.current = newCombat()
end

function damage.queueFinish(target)
  local key = targetKey(target)
  if not key or not damage.current.active or key ~= targetKey(damage.current.target)
      or damage.closingKey then return end

  damage.closingKey = key
  damage.finishTimer = tempTimer(1, function()
    damage.finishTimer = nil
    damage.finishCombat()
  end)
end

function damage.recordHit(target, hits, dealt)
  hits = parseCount(hits)
  dealt = parseCount(dealt)

  if type(target) ~= "string" or target == "" or hits == nil or dealt == nil then
    return
  end

  if damage.closingKey and targetKey(target) ~= damage.closingKey then
    damage.finishCombat()
  end
  if not damage.current.active then
    damage.beginCombat(target)
  end

  damage.current = normalizeCombat(damage.current)
  damage.session = normalizeSession(damage.session)

  damage.current.target = damage.current.target or target
  damage.current.totalDamage = damage.current.totalDamage + dealt
  damage.current.attacks = damage.current.attacks + 1
  damage.current.hits = damage.current.hits + hits
  damage.current.samples[#damage.current.samples + 1] = dealt

  local currentMob = mobStats(damage.current.mobs, target)
  currentMob.damage = currentMob.damage + dealt
  currentMob.attacks = currentMob.attacks + 1
  currentMob.hits = currentMob.hits + hits
  currentMob.combats = 1
  currentMob.samples[#currentMob.samples + 1] = dealt

  damage.session.totalDamage = damage.session.totalDamage + dealt
  damage.session.attacks = damage.session.attacks + 1
  damage.session.hits = damage.session.hits + hits
  damage.session.samples[#damage.session.samples + 1] = dealt

  local sessionMob = mobStats(damage.session.mobs, target)
  sessionMob.damage = sessionMob.damage + dealt
  sessionMob.attacks = sessionMob.attacks + 1
  sessionMob.hits = sessionMob.hits + hits
  sessionMob.samples[#sessionMob.samples + 1] = dealt
end

local function onCombatChanged(_, target, previous)
  if target == "" then
    damage.queueFinish(previous)
    return
  end

  if damage.closingKey or (damage.current.active and targetKey(target) ~= targetKey(damage.current.target)) then
    damage.finishCombat()
  end
  damage.beginCombat(target)
end

local function printMobSummary(title, container)
  local stats = sortedMobStats(container)

  cecho(string.format("<cyan>%s<reset>\n", title))
  if #stats == 0 then
    cecho("  none\n")
    return
  end

  for _, mob in ipairs(stats) do
    cecho(string.format(
      "  %s: <white>%d<reset> damage, %d hits, %d attacks, %d combats%s\n",
      mob.name,
      mob.damage,
      mob.hits,
      mob.attacks,
      mob.combats,
      damage.formatStats(mob.samples)
    ))
  end
end

function damage.showSummary()
  local lastCombat = damage.session.history[#damage.session.history]

  cecho("\n<gold>Damage Summary<reset>\n")
  cecho(string.format(
    "<cyan>Session<reset>: <white>%d<reset> damage, %d hits, %d attacks across %d combats%s\n",
    damage.session.totalDamage,
    damage.session.hits,
    damage.session.attacks,
    damage.session.combats,
    damage.formatStats(damage.session.samples)
  ))
  printMobSummary("Session by mob", damage.session.mobs)

  if fightHasReports(damage.current) then
    cecho(string.format(
      "<cyan>Current combat<reset>: %s, <white>%d<reset> damage, %d hits, %d attacks%s\n",
      damage.current.target or "unknown target",
      damage.current.totalDamage,
      damage.current.hits,
      damage.current.attacks,
      damage.formatStats(damage.current.samples)
    ))
  elseif lastCombat then
    cecho(string.format(
      "<cyan>Last combat<reset>: %s, <white>%d<reset> damage, %d hits, %d attacks%s\n",
      lastCombat.target or "unknown target",
      lastCombat.totalDamage,
      lastCombat.hits,
      lastCombat.attacks,
      damage.formatStats(lastCombat.samples)
    ))
    printMobSummary("Last combat by mob", lastCombat.mobs)
  else
    cecho("<cyan>Combat<reset>: no completed combat data yet\n")
  end
end

function damage.reset()
  cancelFinish()
  damage.session = newSession()
  damage.current = newCombat()
  cecho("<gold>Damage statistics reset.<reset>\n")
end

registerNamedEventHandler(ThreeKlient.config.user, "ThreeKlientDamageCombat", "ThreeKlientCombatChanged", onCombatChanged)
registerNamedEventHandler(ThreeKlient.config.user, "ThreeKlientDamageSession", "ThreeKlientSessionReset", damage.finishCombat)
registerNamedEventHandler(ThreeKlient.config.user, "ThreeKlientDamageUninstall", "ThreeKlientUninstalled", damage.finishCombat)

ThreeKlient = ThreeKlient or {}
ThreeKlient.ui = ThreeKlient.ui or {}
local colors = {
  r = "red", y = "yellow", g = "lime", c = "cyan",
  v = "violet", b = "blue", s = "silver",
}
local gaugeColors = {
  hp = "green", sp = "blue", gp1 = "darkgoldenrod", gp2 = "darkcyan",
  xp = "indigo", enemyhp = "maroon",
}
ThreeKlient.ui.fontSize = ThreeKlient.ui.fontSize or 14

local function escapeHtml(value)
  return (value:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"))
end

local function formatGuildLine(line)
  local parts, start = {}, 1
  for first, color, value, after in line:gmatch("()<(.)([^>]+)>()") do
    parts[#parts + 1] = escapeHtml(line:sub(start, first - 1))
    local text = escapeHtml(value)
    if colors[color] then
      text = string.format('<span style="color: %s">%s</span>', colors[color], text)
    end
    parts[#parts + 1] = text
    start = after
  end
  parts[#parts + 1] = escapeHtml(line:sub(start))
  return table.concat(parts)
end

local function getGaugeCss(color, fraction)
  local background = color
  if fraction == 0 then
    background = "black"
  elseif fraction < 1 then
    -- Paint the fill inside the full-size rounded track.
    background = ("qlineargradient(x1:0, y1:0, x2:1, y2:0, stop:0 %s, stop:%.8f %s, stop:%.8f black, stop:1 black)")
      :format(color, fraction, color, math.min(1, fraction + 0.000001))
  end

  return string.format([[
    background-color: %s;
    border-style: solid;
    border-color: white;
    border-width: 1px;
    border-radius: 5px;
    margin: 5px;
  ]], background)
end


local function setFontSize(fontSize)
  ThreeKlient.ui.fontSize = fontSize

  if not ThreeKlient.ui.gaugeContainers then
    cecho("<red>Gauge containers are not initialized!<reset>\n")
    return
  end

  for name, _ in pairs(ThreeKlient.ui.gaugeContainers) do
    local gauge = ThreeKlient.ui.gauges[name]
    if gauge then
      gauge:setFontSize(fontSize)
    end
  end
end


function ThreeKlient.ui.setupVitals()
  local ui = ThreeKlient.ui
  ui.vitalsContainer = ui.vitalsContainer or Adjustable.Container:new({name = "vitals", autoLoad = true})
  ui.vitalsHBox = ui.vitalsHBox or Geyser.HBox:new({
    name = "vitalsHBox",
    x = 0,
    y = 0,
    height = "100%",
    width = "100%",
  }, ui.vitalsContainer)
  
  ui.column1 = ui.column1 or Geyser.VBox:new({
    name = "vitalsColumn1",
    
  }, ui.vitalsHBox)
  
  ui.column2 = ui.column2 or Geyser.VBox:new({
    name = "vitalsColumn2",
  }, ui.vitalsHBox)
  
  ui.gaugeContainers = ui.gaugeContainers or {
    hp = ui.column1,
    sp = ui.column1,
    gp1 = ui.column1,
    gp2 = ui.column1,
    xp = ui.column1,
    enemyhp = ui.column2,
    gline1 = ui.column2,
    gline2 = ui.column2,
  }
  
  ui.gauges = ui.gauges or {
    hp = Geyser.Gauge:new({
      name = "vitalsHp",
      strict = true
    }, ui.gaugeContainers.hp),
    sp = Geyser.Gauge:new({
      name = "vitalsSp",
      strict = true
    }, ui.gaugeContainers.sp),
    gp1 = Geyser.Gauge:new({
      name = "vitalsGp1",
      strict = true
    }, ui.gaugeContainers.gp1),
    gp2 = Geyser.Gauge:new({
      name = "vitalsGp2",
      strict = true
    }, ui.gaugeContainers.gp2),
    xp = Geyser.Gauge:new({
      name = "vitalsXp",
      strict = true
    }, ui.gaugeContainers.xp),
    enemyhp = Geyser.Gauge:new({
      name = "vitalsEnemyHp",
      strict = true
    }, ui.gaugeContainers.enemyhp),
    gline1 = Geyser.Label:new({
      name = "gline1Label",
      color = "black",
    }, ui.gaugeContainers.gline1),
    gline2 = Geyser.Label:new({
      name = "gline2Label",
      color = "black",
    }, ui.gaugeContainers.gline2),
  }
  
  for name in pairs(gaugeColors) do
    local gauge = ui.gauges[name]
    gauge.front:setStyleSheet("background-color: transparent; border: none;")
    gauge.fillFraction = nil
  end

  ui.gauges.gline1:setStyleSheet([[
    background-color: black;
    color: white;
    qproperty-alignment: 'AlignHCenter | AlignVCenter';
  ]])
  ui.gauges.gline1:setFontSize(ui.fontSize)
  ui.gauges.gline2:setStyleSheet([[
    color: white;
    background-color: black;
    qproperty-alignment: 'AlignHCenter | AlignVCenter';
  ]])
  ui.gauges.gline2:setFontSize(ui.fontSize)
  setFontSize(ThreeKlient.ui.fontSize)
end

local function updateGauge(name, current, maximum, label)
  local gauge = ThreeKlient.ui.gauges[name]
  local display = label or (current and tostring(current)) or "—"
  local fill = maximum and maximum > 0 and math.max(0, math.min(current or 0, maximum)) or 0
  local scale = maximum and maximum > 0 and maximum or 1
  local fraction = fill / scale
  if gauge.fillFraction ~= fraction then
    gauge.back:setStyleSheet(getGaugeCss(gaugeColors[name], fraction))
    gauge.fillFraction = fraction
  end
  gauge:setValue(fill, scale,
    "<center>" .. escapeHtml(display) .. "</center>")
end

local function updateExperienceGauge(vitals)
  local total, start, nextLevel = vitals.xpTotal, vitals.xpLevelStart, vitals.xpNextLevel
  if not total or not start or not nextLevel or nextLevel <= start then
    updateGauge("xp", 0, 100, "XP —")
    return
  end

  local progress = (total - start) / (nextLevel - start)
  local percent = 100 * math.max(0, math.min(progress, 1))
  updateGauge("xp", percent, 100, ("XP · L%d · %.2f%%"):format(vitals.level, percent))
end

function ThreeKlient.ui.onVitalsUpdate()
  local ui = ThreeKlient.ui
  if not ui.ready then return end

  local vitals = ThreeKlient.mip.vitals
  local status = {}
  if vitals.uptime then status[#status + 1] = "Uptime " .. vitals.uptime end
  if vitals.reboot then status[#status + 1] = "Reboot in " .. vitals.reboot end
  if vitals.mudlag then status[#status + 1] = "Mudlag " .. vitals.mudlag end
  ui.vitalsContainer:setTitle(#status > 0 and table.concat(status, " · ") or "Vitals")

  local gauges = ui.gauges
  updateGauge("hp", vitals.hpcur, vitals.hpmax)
  updateGauge("sp", vitals.spcur, vitals.spmax)
  updateGauge("gp1", vitals.gp1cur, vitals.gp1max)
  updateGauge("gp2", vitals.gp2cur, vitals.gp2max)
  updateExperienceGauge(vitals)

  local hasEnemy = ThreeKlient.mip.hasEnemy()
  updateGauge("enemyhp", hasEnemy and vitals.enemyhp or nil, 100,
    hasEnemy and vitals.enemyname or "Enemy")

  gauges.gline1:echo(formatGuildLine(vitals.gline1 or ""))
  gauges.gline2:echo(formatGuildLine(vitals.gline2 or ""))
end

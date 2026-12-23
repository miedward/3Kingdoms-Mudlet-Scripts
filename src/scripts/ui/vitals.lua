ThreeKlient = ThreeKlient or {}
ThreeKlient.ui = ThreeKlient.ui or {}
local colors = {
  r = "red", y = "yellow", g = "lime", c = "cyan",
  v = "violet", b = "blue", s = "silver",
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

local function getGaugeCss(backgroundColor)
  return string.format([[
    background-color: %s;
    border-style: solid;
    border-color: white;
    border-width: 1px;
    border-radius: 5px;
    margin: 5px;
  ]], backgroundColor)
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
  
  ui.gauges.hp.front:setStyleSheet(getGaugeCss("green"))
  ui.gauges.hp.back:setStyleSheet(getGaugeCss("black"))
  ui.gauges.hp:setValue(100, 100, "<center>100</center>")
  
  ui.gauges.sp.front:setStyleSheet(getGaugeCss("blue"))
  ui.gauges.sp.back:setStyleSheet(getGaugeCss("black"))
  ui.gauges.sp:setValue(100, 100, "<center>100</center>")
  
  ui.gauges.gp1.front:setStyleSheet(getGaugeCss("darkgoldenrod"))
  ui.gauges.gp1.back:setStyleSheet(getGaugeCss("black"))
  ui.gauges.gp1:setValue(100, 100, "<center>100</center>")
  
  ui.gauges.gp2.front:setStyleSheet(getGaugeCss("darkcyan"))
  ui.gauges.gp2.back:setStyleSheet(getGaugeCss("black"))
  ui.gauges.gp2:setValue(100, 100, "<center>100</center>")
  
  ui.gauges.enemyhp.front:setStyleSheet(getGaugeCss("maroon"))
  ui.gauges.enemyhp.back:setStyleSheet(getGaugeCss("black"))
  ui.gauges.enemyhp:setValue(100, 100, "<center>Enemy</center>")
  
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

local function updateGauge(gauge, current, maximum, label)
  local display = label or (current and tostring(current)) or "—"
  local fill = maximum and maximum > 0 and math.max(0, math.min(current or 0, maximum)) or 0
  gauge:setValue(fill, maximum and maximum > 0 and maximum or 1,
    "<center>" .. escapeHtml(display) .. "</center>")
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
  updateGauge(gauges.hp, vitals.hpcur, vitals.hpmax)
  updateGauge(gauges.sp, vitals.spcur, vitals.spmax)
  updateGauge(gauges.gp1, vitals.gp1cur, vitals.gp1max)
  updateGauge(gauges.gp2, vitals.gp2cur, vitals.gp2max)

  local hasEnemy = ThreeKlient.mip.hasEnemy()
  updateGauge(gauges.enemyhp, hasEnemy and vitals.enemyhp or nil, 100,
    hasEnemy and vitals.enemyname or "Enemy")

  gauges.gline1:echo(formatGuildLine(vitals.gline1 or ""))
  gauges.gline2:echo(formatGuildLine(vitals.gline2 or ""))
end

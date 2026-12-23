ThreeKlient = ThreeKlient or {}
ThreeKlient.ui = ThreeKlient.ui or {}
ThreeKlient.mip = ThreeKlient.mip or {}

local ui = ThreeKlient.ui
local mip = ThreeKlient.mip

mip.chatFilter = mip.chatFilter or {
  Gold_Divvy_1 = "GOLD divvy called",
  Gold_Divvy_2 = "All gold divvied",
}

local function display(message, body)
  for _, text in pairs(mip.chatFilter) do
    if body:find(text, 1, true) then return end
  end
  ui.chatMonitor:echo(message .. "\n")
end

function mip.parseChat(fields)
  display(fields[4], fields[4])
end

function mip.parseTell(fields)
  local direction, player, body = fields[1], fields[2], fields[3]
  if direction == "x" then
    display("You tell " .. player .. ": " .. body, body)
  elseif player ~= "you" then
    display(player .. " tells you: " .. body, body)
  end
end

function ui.setupChat()
  ui.chatMonitor = ui.chatMonitor or Geyser.UserWindow:new({
    name = "ChatMonitor",
    titleText = "My ChatPopup",
    x = "20%", y = "20%",
    height = "20%",
    docked = true,
    dockPosition = "top",
    autoWrap = true,
  })
  ui.chatMonitor:setFont(getFont("main"))
  ui.chatMonitor:setFontSize(getFontSize("main"))
end

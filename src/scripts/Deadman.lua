local MINUTES = 60
Deadman = Deadman or {}
ThreeKlient = ThreeKlient or {}
ThreeKlient.config = ThreeKlient.config or {user = "ThreeKlient"}
local user = ThreeKlient.config.user

local function resetDeadMan()
  deadmanStatus = true
    -- echo("Deadman reset\n")
  deleteNamedTimer(user, "deadman")
  registerNamedTimer(user, "deadman", 20*MINUTES, function()
    deadmanStatus = false
  end)
end

local function deadManEvent(eventName, commandSent)
  if commandSent == command then -- command holds the last command entered on the command line, unaltered by aliases etc
    resetDeadMan()
  -- else
    -- echo("Deadman not reset\n")
  end
end
registerNamedEventHandler(user, "deadman", "sysDataSendRequest", deadManEvent)
deadmanStatus = true

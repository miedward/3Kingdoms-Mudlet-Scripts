ThreeKlient = ThreeKlient or {}
ThreeKlient.ui = ThreeKlient.ui or {}
ThreeKlient.config = ThreeKlient.config or {user = "ThreeKlient"}

local user = ThreeKlient.config.user
local function setupUI()
  ThreeKlient.ui.setup()
end

local function updateUI()
  if ThreeKlient.ui.onVitalsUpdate then ThreeKlient.ui.onVitalsUpdate() end
end

local function onInstall(_, packageName)
  if packageName:lower() ~= "3klient" then return end
  raiseEvent("ThreeKlientInstalled")

  local _, _, connected = getConnectionInfo()
  if connected then
    echo("\n3Klient installed. If you are already logged in, enter startMIP to start vitals and chat.\n")
  end
end

local function onUninstall(_, packageName)
  if packageName:lower() ~= "3klient" then return end

  local ok, err = true, nil
  if ThreeKlient.ui.tearDown then ok, err = pcall(ThreeKlient.ui.tearDown) end
  if ThreeKlient.mip and ThreeKlient.mip.resetCapture then ThreeKlient.mip.resetCapture() end
  raiseEvent("ThreeKlientUninstalled")
  deleteAllNamedEventHandlers(user)
  deleteAllNamedTimers(user)
  if not ok then error(err) end
end

registerNamedEventHandler(user, "ThreeKlientInstall", "sysInstall", onInstall)
registerNamedEventHandler(user, "ThreeKlientLoad", "sysLoadEvent", function()
  raiseEvent("ThreeKlientLoaded")
end)
registerNamedEventHandler(user, "ThreeKlientUninstall", "sysUninstall", onUninstall)
registerNamedEventHandler(user, "ThreeKlientLoadedUI", "ThreeKlientLoaded", setupUI)
registerNamedEventHandler(user, "ThreeKlientInstalledUI", "ThreeKlientInstalled", setupUI)
registerNamedEventHandler(user, "ThreeKlientVitalsUI", "ThreeKlientCharVitals", updateUI)
registerNamedEventHandler(user, "ThreeKlientStatusUI", "mip.vitals", updateUI)
registerNamedEventHandler(user, "ThreeKlientCombatUI", "ThreeKlientCombatChanged", updateUI)
registerNamedEventHandler(user, "ThreeKlientSessionUI", "ThreeKlientSessionReset", updateUI)
registerNamedEventHandler(user, "ThreeKlientExitUI", "sysExitEvent", function()
  if ThreeKlient.ui.ready then saveWindowLayout() end
end)

ThreeKlient = ThreeKlient or {}
ThreeKlient.ui = ThreeKlient.ui or {}
local ui = ThreeKlient.ui

local function cancelRetry()
  if ui.setupTimer then
    killTimer(ui.setupTimer)
    ui.setupTimer = nil
  end
end

function ui.setup(attempt)
  if ui.ready then return end
  cancelRetry()
  if not ui.setupVitals or not ui.setupChat then
    attempt = attempt or 1
    if attempt < 5 then
      ui.setupTimer = tempTimer(1, function()
        ui.setupTimer = nil
        ui.setup(attempt + 1)
      end)
    else
      cecho("<red>3Klient could not initialize its UI.<reset>\n")
    end
    return
  end
  ui.setupVitals()
  ui.setupChat()
  ui.show()
  loadWindowLayout()
  ui.ready = true
  ui.onVitalsUpdate()
end

function ui.tearDown()
  cancelRetry()
  if ui.ready then saveWindowLayout() end
  ui.ready = false
  ui.hide()
  if ui.chatMonitor and ui.chatMonitor.delete then
    ui.chatMonitor:delete()
    ui.chatMonitor = nil
  end
  if ui.vitalsContainer and ui.vitalsContainer.delete then
    ui.vitalsContainer:delete()
    ui.vitalsContainer, ui.vitalsHBox = nil, nil
    ui.column1, ui.column2 = nil, nil
    ui.gaugeContainers, ui.gauges = nil, nil
  end
end

function ui.hide()
  if ui.vitalsContainer then ui.vitalsContainer:hide() end
  if ui.chatMonitor then ui.chatMonitor:hide() end
end

function ui.show()
  if ui.vitalsContainer then ui.vitalsContainer:show() end
  if ui.chatMonitor then ui.chatMonitor:show() end
end

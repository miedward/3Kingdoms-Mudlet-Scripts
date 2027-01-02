local action = matches[2]
local experimentOption = action:match("^experiment%s+(.-)%s*$")
if action == "experiment" or experimentOption then
  Farm:setExperiment(experimentOption)
elseif action == "pause" then
  Farm:setPaused(true)
elseif action == "resume" then
  Farm:setPaused(false)
elseif action == "stop" then
  Farm:stop()
else
  Farm:doFarmThings(action)
end

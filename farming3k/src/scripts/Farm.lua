Farm = {}
Farm.time = 0
Farm.paused = false

function Farm:BuySupplies(win)
	local buy = "n"
    win = tonumber(win)
	if win == 1 then
  		buy = "y"
		send("buy A simple type I contristometer")
		send("buy A simple type II contristometer")
		send("buy A simple type III contristometer")
		send("buy A simple type IV contristometer")
		send("buy A cage holding a tiny blue goblin")
		send("buy A cage holding a tiny green goblin")
		send("buy A cage holding a tiny orange goblin")
		send("buy A cage holding a tiny red goblin")
		send("buy A Mark I Type I nutriometer")
		send("buy A Mark I Type II nutriometer")
		send("buy A Mark I Type III nutriometer")
		send("buy A Mark I Type IV nutriometer")
		send("buy A simple oximeter")
		send("buy A simple hygrometer")
	elseif win == 2 then
  		buy = "y"  
		send("buy A standard type I contristometer")
		send("buy A standard type II contristometer")
		send("buy A standard type III contristometer")
		send("buy A standard type IV contristometer")
		send("buy A cage holding a medium-sized blue goblin")  
		send("buy A cage holding a medium-sized green goblin") 
		send("buy A cage holding a medium-sized orange goblin") 
		send("buy A cage holding a medium-sized red goblin")
		send("buy A Mark II Type I nutriometer")  
		send("buy A Mark II Type II nutriometer")
		send("buy A Mark II Type III nutriometer")
		send("buy A Mark II Type IV nutriometer")  
		send("buy A standard oximeter")
		send("buy A standard hygrometer")  
	elseif win == 3 then
  		buy = "y"  
		send("buy A complex type I contristometer") 
		send("buy A complex type II contristometer")
		send("buy A complex type III contristometer")
		send("buy A complex type IV contristometer")
		send("buy A cage holding a large blue goblin")  
		send("buy A cage holding a large green goblin") 
		send("buy A cage holding a large orange goblin") 
		send("buy A cage holding a large red goblin")
		send("buy A Mark III Type I nutriometer")  
		send("buy A Mark III Type II nutriometer")
		send("buy A Mark III Type III nutriometer")
		send("buy A Mark III Type IV nutriometer")  
		send("buy A complex oximeter")
		send("buy A complex hygrometer")   
	else
		Note("Options are as followed:")
        Note("1 = Simple")
        Note("2 = Standard")
		Note("3 = Complex")
  		buy = "n"
  	end
	if buy == "y" then
	    send("buy A tank of Detroit air")
		send("buy A tank of Genlab air")                            
		send("buy A tank of Ryogi-Pei air")                         
		send("buy A tank of Serinth air") 
		send("buy A bag of Happy Ed's fertilizer") 
		send("buy A bag of alphabet fertilizer")  
		send("buy A bag of hippie fertilizer")   
		send("buy A bag of smurfy fertilizer") 
		send("buy A barrel of Burns brand neutralizer")  
		send("buy A barrel of Cowville neutralizer") 
		send("buy A barrel of Der'thalas neutralizer") 
		send("buy A barrel of Garou neutralizer")
		send("buy A barrel of Ant Cave pesticide")
		send("buy A barrel of Hunch pesticide")  
		send("buy A barrel of Mount Perplexus pesticide") 
		send("buy A barrel of Murus Faralain pesticide")
		send("buy A barrel of Gulf of Mexico water")   
		send("buy A barrel of R'lyeh water")   
		send("buy A barrel of Wayhaven water")   
		send("buy A conch filled with Atlantis water")
		send("get all")
	end
end

local function canStart(farm)
  if not farm.plant then return true end
  echo("\nFarming3k already has an active crop. Use farm stop to release it.\n")
  return false
end

function Farm:cancelPlantLookup()
  if self.lookupTrigger then
    killTrigger(self.lookupTrigger)
    self.lookupTrigger = nil
  end
  if self.lookupTimer then
    killTimer(self.lookupTimer)
    self.lookupTimer = nil
  end
end

function Farm:findPlant()
  if not canStart(self) then return end
  self:cancelPlantLookup()

  local trigger
  trigger = tempRegexTrigger([[^A sproutling (.+) plant]], function()
    if self.lookupTrigger ~= trigger then return end
    self.lookupTrigger = nil -- Mudlet expires the trigger after this match.
    self:doFarmThings(matches[2])
  end, 1)
  self.lookupTrigger = trigger
  self.lookupTimer = tempTimer(5, function()
    if self.lookupTrigger ~= trigger then return end
    self.lookupTimer = nil
    self:cancelPlantLookup()
  end)
  send("exa plant")
end

function Farm:doFarmThings(name)
  if not name or not canStart(self) then return end
  name = name:lower():match("^%s*(.-)%s*$")
  if name == "" then return end
  self:cancelPlantLookup()

  self.plant = plants[name] or Plant:new(name)
  self.plant.health = 0
  self.time = 0
  self.paused = false
  FarmExperiment:start(name, 0, "planting")
  send("stake claim")
  self.plant:start()
  send("grow plant")
end

function Farm:setPaused(paused)
  if not self.plant or self.paused == paused then return end
  self.paused = paused
  FarmExperiment:record(paused and "pause" or "resume", "farm", "")
  echo(paused and "\nFarming3k paused. Use farm resume to continue.\n" or "\nFarming3k resumed.\n")
end

function Farm:onGrowthTick(outcome)
  if not self.plant then return end
  FarmExperiment:nextRound(outcome)
  if not self.paused then self.plant:grow() end
  self.time = self.time + 1
end

function Farm:recordGrowth(percent)
  local score = tonumber(percent)
  if not self.plant or not score then return end
  self.plant.health = score
  FarmExperiment:record("score", "mskill", score)
end

function Farm:setExperiment(option)
  if option == "on" then
    FarmExperiment.enabled = true
    if self.plant then FarmExperiment:start(self.plant.name, self.time, "logging enabled mid-run") end
  elseif option == "off" then
    FarmExperiment.enabled = false
    FarmExperiment:finish("logging disabled")
  elseif option and option ~= "status" then
    echo("\nUse farm experiment on, off, or status.\n")
    return
  end
  local status = FarmExperiment.enabled and "on" or "off"
  local filename = FarmExperiment.file and (" · " .. FarmExperiment.filename) or ""
  echo("\nFarming3k experiment mode is " .. status .. filename .. ".\n")
end

function Farm:reset(reason)
  FarmExperiment:finish(reason or "stopped")
  self:cancelPlantLookup()
  self.plant = nil
  self.time = 0
  self.paused = false
end

function Farm:stop(harvest, reason)
  local plant = self.plant
  self:reset(reason or (harvest and "harvest" or "stopped"))
  if not plant then return end

  if harvest then plant:harvest() end
  send("releaseclaim")
end

registerNamedEventHandler("Farming3k", "Disconnect", "sysDisconnectionEvent", function()
  Farm:reset("disconnected")
end)
registerNamedEventHandler("Farming3k", "Uninstall", "sysUninstall", function(_, name)
  if name:lower() ~= "farming3k" then return end
  Farm:stop()
  deleteAllNamedEventHandlers("Farming3k")
end)

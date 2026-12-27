Siibot3k = Siibot3k or {}
local sii = Siibot3k
sii.config = sii.config or {}
local automationEnabled = true
local coreUninstalled = false
local lastVitals = {}
local lastGuildLines = {}
local hpEmergency, fortEmergency = false, false

local lastEnemyHealth = 100
local lastMitigateLevel = 5
local lastBloodRushLevel = 0
local lastBoostLevel = 0
local lastPerceiveLevel = 0
local lastRootLevel = 0
local lastAmplifyLevel = 0
local maxAmplifyLevel = 0
local maxBloodRushLevel = 0
local maxRootLevel = 0
local maxBoostLevel = 0

local shielding = false
local tanking = false
local brawling = false
local startedEncounter
local totalBrawlerDamage = 0
local highBrawlerHit = 0
local lowBrawlerHit = 10000
local totalBrawlerRounds = 0
local brawlerdpr = 0

local totalDamageDone = 0
local totalRounds = 0

local lastControlLevel = 0
local broodlings = 0
local maxBroodlings = "22"
local corpseHog = 1
local eminating = false
local wrangling = false
local flying = false
local wrangled = false
local overload = false
local regen = 1
local partyspam = false
local infesting = false
local healbot = false
local ktrig = true
local boosting = true
local assaulting = true
local malicious = false
local maliced = false
local dogging = false
local hitting = false
local bubbling = false
local bubbleTarget = "none"
local bubbleThreshold = 220
local tankname = false
local myFortitude =  1000
local conditions =  {}

local function sendCommand(stuff)
    send(stuff, false)
end

function sii.doNewBroodling()
 broodlings=broodlings+1
 sendCommand("brood name " .. broodlings)
end

function sii.printMenu()

sendCommand("ptell ---------------------------------------")
sendCommand("ptell |..........SII MENU...............|")
sendCommand("ptell |.....................................|")
sendCommand("ptell |.........PTELL MENU: This Screen.....|")
sendCommand("ptell |.PTELL BUBBLE NEW #: Create bubble ..|")
sendCommand("ptell |.....................trigger at X....|")
sendCommand("ptell |.PTELL BUBBLE SET #: Set bubble .....|")
sendCommand("ptell |.....................trigger at X....|")
sendCommand("ptell |PTELL BUBBLE STATUS: Print current #.|")
sendCommand("ptell |...........OW <SII>: Mitigate you....|")
sendCommand("ptell |.....................(reduce damage).|")
sendCommand("ptell |..........TAP <SII>: Amplify you.....|")
sendCommand("ptell |.....................(and your party)|")
sendCommand("ptell |..........BEG <SII>: control heal....|")
sendCommand("ptell |.......PTELL FOLLOW: For re-follow...|")
sendCommand("ptell |......PTELL CONTROL: Control Level...|")
sendCommand("ptell |.....................................|")
sendCommand("ptell ---------------------------------------")

end

function sii.checkCombatStart(encounter)
  if not encounter or startedEncounter == encounter then return end
  if not sii.automationIsEnabled() or not ThreeKlient.mip.hasEnemy() then return end

  startedEncounter = encounter
  sendCommand("subvert")
  if tankname then sendCommand("amplify " .. tankname) end
  if lastBloodRushLevel > 0 then sendCommand("bloodrush") end
  if lastRootLevel > 0 then sendCommand("root brood") end
end

function sii.checkControlLevel(currentLevel,maxLevel)
	if (currentLevel and maxLevel and maxLevel > 0) then
	 lastControlLevel=currentLevel
	end
end

function sii.toggleCorpsehog()
 if (corpseHog > 0) then
  corpseHog=0
  sendCommand("pt Leaving Corpses Now, Still Enveloping")
 elseif ( corpseHog == 0 ) then
  corpseHog=-1
  sendCommand("pt Not going anything to corpses.")
 elseif ( corpseHog < 0 ) then
  corpseHog=1
  sendCommand("pt Destroying corpses after Enveloping.")
  end
end

function sii.echoBroodLevel(currentLevel)
if (currentLevel ~= broodlings) then
 broodlings = currentLevel
end
end

function sii.toggleTanking()

  if (tanking) then
   tanking=false
   sendCommand("pt Healing mode now: Normal")
  else
   tanking=true
   sendCommand("focus prevent enormous")
   sendCommand("pt Healing mode now: High SP Efficiency Tanking")
  end
end

function sii.toggleHitting()
 if (corpseHog > 0) then
	echo("\nTurn down corpsehog before turning on hitting mode.")
 else
  if (hitting) then
   hitting=false
   sendCommand("pt Corpse mode now: Tank")
  else
   hitting=true
   sendCommand("pt Corpse mode now: Hitter")
  end
 end
end

function sii.toggleAssaulting()
 if (assaulting) then
  assaulting=false
  sendCommand("pt Autoassaulting Off")
 else
  assaulting=true
  sendCommand("pt Autoassaulting On")
 end
end

function sii.toggleDogging()
 if (dogging) then
  dogging=false
  sendCommand("pt Corpse mode now: No Dog")
 else
  dogging=true
  sendCommand("pt Corpse mode now: Dog Hog")
 end
end

function sii.toggleInfesting()
 if (infesting) then
  infesting=false
  sendCommand("pt Infesting Disabled")
 else
  infesting=true
  sendCommand("pt Infesting Enabled")
 end
end

function sii.toggleWrangling()
 if (wrangling) then
  wrangling=false
  echo("\nWrangling Disabled")
 else
  wrangling=true
  echo("\nWrangling Enabled")
 end
end

function sii.toggleMalice()
 if (malicious) then
  malicious=false
  echo("\nMalice Disabled")
 else
  malicious=true
  echo("\nMalice Enabled")
 end
end

function sii.toggleBoosting()
 if (boosting) then
  boosting=false
  echo("\nBoosting Disabled")
 else
  boosting=true
  echo("\nBoosting Enabled")
 end
end

function sii.toggleFlying()
 if (flying) then
  flying=false
  sendCommand("pt Flying Disabled")
 else
  flying=true
  sendCommand("pt Flying Enabled")
 end
end

function sii.toggleHealbot()
 if (healbot) then
  healbot=false
  lastVitals.hp = nil
  hpEmergency = false
  echo("\nHealbot Disabled")
 else
  healbot=true
  echo("\nHealbot Enabled")
 end
end

function sii.togglePartyspam()
 if (partyspam) then
  partyspam=false
  echo("\nPartyspam Disabled")
 else
  partyspam=true
  echo("\nPartyspam Enabled")
 end
end

function sii.toggleEminating()
 if (corpseHog > 0) then
	echo("\nTurn down corpsehog before turning on eminating.")
 else
  if (eminating) then
   eminating=false
   echo("\nEminating Disabled")
  else
   eminating=true
   echo("\nEminating  Enabled")
  end
 end
end

function sii.setRegen(currentRegenLevel)

 if regen ~= currentRegenLevel then
  regen=currentRegenLevel
  if (regen == 1) then
	sendCommand("4")
  end
  if (regen == 2) then
	sendCommand("6")
  end
  if (regen == 3) then
	sendCommand("7")
  end
  if (regen == 4) then
	sendCommand("8")
  end
  if (regen == 5) then
	sendCommand("9")
  end
  if (regen == 6) then
	sendCommand("10")
  end
  
 else
  return
 end
end

function sii.wakeConfiguredTarget()
  local target = sii.config.wakeTarget
  if type(target) == "string" and target:match("^%a[%w%-]*$") then
    sendCommand("wake " .. target)
  end
end

function sii.toggleOverload()
 if (overload) then
  overload=false
  sendCommand("overload off")
  echo("\nOverload Disabled")
 else
  overload=true
  sendCommand("overload on")
  sii.wakeConfiguredTarget()
  sendCommand("ptell I am about to die!")
  echo("\nOverload Enabled")
 end
end

function sii.checkHP(currentHP, maxHP)
  if not healbot or not currentHP or not maxHP or maxHP <= 0 then return end


  local scaledHP = currentHP * 100
  local dodgeHP =  maxHP * .40
  local dyingHP =  maxHP * .30


  if scaledHP >= maxHP * 99 then
    sii.setRegen(1)
  elseif scaledHP >= maxHP * 95 then
    sii.setRegen(2)
  elseif scaledHP >= maxHP * 90 then
    sii.setRegen(3)
  elseif scaledHP >= maxHP * 85 then
    sii.setRegen(4)
  elseif scaledHP >= maxHP * 80 then
    sii.setRegen(5)
  else
    sii.setRegen(6)
  end
  if (not overload and currentHP < dyingHP) then
    sii.toggleOverload()
  end

  local wasEmergency = hpEmergency
  hpEmergency = currentHP < dodgeHP
  if hpEmergency and not wasEmergency then
    sii.wakeConfiguredTarget()
	sendCommand("boost")
	sendCommand("perceive")
	sendCommand("ptell I need help!")
	echo("\nOverload Enabled")

  end

  if overload and scaledHP > maxHP * 99 then
	sii.toggleOverload()
  end
end

function sii.dogCheck(dogHP, maxDogHP, happiness, hunger)
 
 local hurtDogHp =  maxDogHP * .95
 local feedDogAmt =  20
 if (hunger > feedDogAmt) then
	sendCommand("unwrap")
	sendCommand("dog feed")
 end
end

function sii.checkSP(currentSP, maxSP)
  local okSP =  maxSP * .9
  local dyingSP =  maxSP * .2
  if ( sii.isHurt("SP") and (currentSP > okSP) ) then
	sii.unsetHurt("SP")
  end
  if ( (currentSP < dyingSP) ) then
	sii.setHurt("SP")
  end
end

function sii.checkFort(currentFort, maxFort)
  if not currentFort or (maxFort and maxFort <= 0) then return end

  if maxFort then
    if currentFort > maxFort * 0.9 then
      sii.unsetHurt("Fort")
    elseif currentFort < maxFort * 0.8 then
      sii.setHurt("Fort")
    end
  end

  local wasEmergency = fortEmergency
  fortEmergency = currentFort < 100
  if fortEmergency and not wasEmergency then
    sendCommand("unwrap")
    sendCommand("boost")
    sendCommand("envelop corpse")
    sendCommand("collect dna from corpse")
    sendCommand("icof")
  end
end

function sii.checkOverload(currentOverload, decimalOverload, overloadString)

  local okOverload =  20
  local dyingOverload =  70
  if ( healbot and (currentOverload < okOverload)) then
	sii.unsetHurt("Overload")
  end

  if ( healbot and (currentOverload > dyingOverload) ) then
	sii.setHurt("Overload")
  end
end

function sii.isHurt(newCondition)
	if (conditions[newCondition] == nil) then
		return false
	else
		return conditions[newCondition]
	end
end

function sii.setHurt(newCondition)
	if (conditions[newCondition] ~= nil) then
		if(conditions[newCondition]) then
			return
		else
			echo("\nSetting Hurt Condition: ", newCondition)
			conditions[newCondition] = true
		end
	else
		echo("\nSetting Hurt Condition: ", newCondition)
		conditions[newCondition] = true
	end
end

function sii.unsetHurt(newCondition)
	if (conditions[newCondition] == nil) then
		conditions[newCondition] = false
	elseif(conditions[newCondition]) then
		echo("\nRemove Hurt Condition: ".. newCondition)
		conditions[newCondition] = false
	else
		return
	end
	
end


function sii.doPerceive(perceiveLevel)
	if (lastPerceiveLevel ~= perceiveLevel) then
		sendCommand("pt Perceives Left: "..perceiveLevel)
		lastPerceiveLevel = perceiveLevel
	end
end

function sii.doBoosts(boostLevel)
	if (lastBoostLevel ~= boostLevel) then
		lastBoostLevel = boostLevel
	end
	if (lastBloodRushLevel > maxBoostLevel) then
		maxBoostLevel=lastBoostLevel
	end
end

function sii.doShields(shieldString)
 if (shieldString == "Off") then
	shielding = false
 else
	shielding = true
 end
end

function sii.doAmplify(amplifyLevel)
	if (lastAmplifyLevel ~= amplifyLevel) then
		lastAmplifyLevel = amplifyLevel
	end
	if (lastAmplifyLevel > maxAmplifyLevel) then
		maxAmplifyLevel=lastAmplifyLevel
	end
end
function sii.doBloodRush(bloodRushLevel)
	if (lastBloodRushLevel ~= bloodRushLevel) then
		lastBloodRushLevel = bloodRushLevel
	end
	if (lastBloodRushLevel > maxBloodRushLevel) then
		maxBloodRushLevel=lastBloodRushLevel
	end
end

function sii.doRoot(rootLevel)
	if (lastRootLevel ~= rootLevel) then
		lastRootLevel = rootLevel
	end
	if (lastRootLevel > maxRootLevel) then
		maxRootLevel=lastRootLevel
	end
end

function sii.updateCombatBuffLevels(line)
  -- A MIP guild line can wrap its contents in Portal color markers.
  line = line:gsub("<[rygcvbs]([^>]+)>", "%1")
  local bloodRush = tonumber(line:match("%f[%w]BR:%s*(%d+)%f[%D]"))
  local root = tonumber(line:match("%f[%w]R:%s*(%d+)%f[%D]"))
  if bloodRush then sii.doBloodRush(bloodRush) end
  if root then sii.doRoot(root) end
end

function sii.doMitigate(mitigateLevel)
	if (lastMitigateLevel ~= mitigateLevel) then
		sendCommand("pt Mitigates Left: "..mitigateLevel)
		lastMitigateLevel = mitigateLevel
	end
end

function sii.pickUp(stuff)
	if (stuff == nil or stuff == '') then
		stuff=false
	end
	if (stuff) then
		echo("\nPicking up " .. stuff)
	else
		echo("\nPicking up everything")
	end
	if (flying) then
		if (not(stuff)) then
			sendCommand("gather all")
		else
			sendCommand("gather " .. stuff)
		end
	else
 		if (not(stuff)) then
			sendCommand("get all")
		else
			sendCommand("get " .. stuff)
		end
	end
end

function sii.pickUpGold()
	if (flying) then
		sendCommand("gather gold")
	else
		sendCommand("get gold")
	end	
end

function sii.massInfest( howMany )

	if ( howMany) then
		echo("\nInfesting ".. howMany.." corpses!")
		for i=1,howMany,1 do
			sendCommand("infest corpse ".. i)
		end
	else
		sendCommand("infest")
	end
end

function sii.printEnv()
  for _, setting in ipairs({
    {"Automation", sii.automationIsEnabled()}, {"Healbot", healbot},
    {"Corpsehog", corpseHog}, {"Infesting", infesting},
    {"Eminating", eminating}, {"Wrangling", wrangling}, {"Wrangled", wrangled},
    {"Flying", flying}, {"Regen", regen}, {"Overload", overload},
    {"Partyspam", partyspam}, {"Ktrig", ktrig}, {"Boosting", boosting},
    {"Malicious", malicious}, {"Maliced", maliced}, {"Dogging", dogging},
    {"Hitting", hitting}, {"Tank", tankname}, {"Assaulting", assaulting},
    {"Control", lastControlLevel},
  }) do
    echo("\n" .. setting[1] .. ": " .. tostring(setting[2]))
  end
end

function sii.startBubble(newTarget, newThreshold)
  if not newTarget or not newThreshold or newThreshold <= 0 then
    echo("\nUsage: /startBubble <target> <positive threshold>\n")
    return
  end
	echo("\nbubble "..bubbleTarget.." "..bubbleThreshold)
	echo("\nnewtarget ".. newTarget.. 
		" newThreshold ".. newThreshold)
	
	bubbleTarget = newTarget

	if (bubbling) then
		sendCommand("bubble off")
	end
	bubbleThreshold = newThreshold
	bubbling = true
	echo("\nbubble "..bubbleTarget.." "..bubbleThreshold)
	sendCommand("bubble "..bubbleTarget.." "..bubbleThreshold)
end

function sii.stopBubble()
	if (bubbling) then
		sendCommand("bubble off")
	end
	bubbleTarget = "none"
	bubbleThreshold = 3000
	bubbling = false
end
function sii.bubble_trigger (name, line, wildcards, styles)
  for k, v in ipairs (styles) do
     print ("Style ".. k.. 
            " contents = ".. v.text..
            " colour = ".. RGBColourToName (v.textcolour))
	if ((k==1) and (RGBColourToName (v.textcolour)~="yellow")) then
		return;

	else
		if (k==2) then
			local stuff = string.match(v.text, '^%a*:(%a*)$')
			print(stuff)
		end
	end
  end -- for loop
end

function sii.checkBubble()
	if (bubbling) then
		sendCommand("ptell bubbling "..bubbleTarget.."@"..bubbleThreshold)
	else
		sendCommand("ptell Bubble not active")
	end
end

function sii.setBubble(newTarget, newCommand, newThreshold)
	echo("\nbubble ".. 
		bubbleTarget.." "..bubbleThreshold..
		" newTarget ".. newTarget..
		" newCommand ".. newCommand..
		" newThreshold ".. newThreshold)

  if (newCommand == "new") then
	bubbling = true
	bubbleTarget = newTarget
 	bubbleThreshold = newThreshold
	sendCommand("bubble off")
	sendCommand("bubble "..bubbleTarget.." "..bubbleThreshold)
	sendCommand("ptell Starting to bubble "..bubbleTarget.."@"..bubbleThreshold)
  else
	if (bubbling) then
		bubbleThreshold = newThreshold
		sendCommand("bubble off")
		sendCommand("bubble "..bubbleTarget.." "..bubbleThreshold)
		sendCommand("ptell bubbling "..bubbleTarget.."@"..bubbleThreshold)
	else
		sendCommand("ptell Bubble not active")
	end
  end
end

function sii.setTankName(newTarget)
	tankname = newTarget

	echo("\nTank is now "..tankname..".")
end

function sii.automationIsEnabled()
  return automationEnabled and not coreUninstalled and ThreeKlient ~= nil and ThreeKlient.mip ~= nil
end

function sii.setAutomation(enabled)
  if enabled and (coreUninstalled or not (ThreeKlient and ThreeKlient.mip)) then
    echo("\nInstall 3Klient before enabling Sii automation.\n")
    return
  end
  automationEnabled = enabled == true
  lastVitals = {}
  hpEmergency, fortEmergency = false, false
  echo("\nSii automation " .. (automationEnabled and "enabled" or "disabled") .. ".\n")
end

function sii.onCorpse(killer)
  if not sii.automationIsEnabled() or corpseHog <= 0 then return end
  local character = getCharacterName()
  if not character or character == "" then return end
  character = character:lower()
  killer = (killer or ""):lower()
  if killer ~= character and killer ~= character .. "'s broodlings" then return end

  sendCommand("wrap")
  sendCommand("envelop corpse")
  sendCommand("bake")
  sendCommand("divvy gold")
  sii.fullDodge, sii.failDodge = 0, 0
end

function sii.onBubbleNotice(leak)
  if not sii.automationIsEnabled() or not bubbling then return end
  if leak then sii.wakeConfiguredTarget() end
  sendCommand("bubble " .. bubbleTarget .. " " .. bubbleThreshold)
end

local function checkChangedVital(name, callback, allowMissingMaximum)
  local vitals = ThreeKlient.mip.vitals
  local current, maximum = vitals[name .. "cur"], vitals[name .. "max"]
  if not current or (not maximum and not allowMissingMaximum) or (maximum and maximum <= 0) then
    lastVitals[name] = nil
    return
  end

  local previous = lastVitals[name]
  if previous and previous.current == current and previous.maximum == maximum then return end
  lastVitals[name] = {current = current, maximum = maximum}
  callback(current, maximum)
end

local function onVitals()
  local vitals = ThreeKlient.mip.vitals
  for _, field in ipairs({"gline1", "gline2"}) do
    local line = vitals[field]
    if line and line ~= lastGuildLines[field] then
      lastGuildLines[field] = line
      sii.updateCombatBuffLevels(line)
    end
  end

  if not sii.automationIsEnabled() then return end
  checkChangedVital("gp2", sii.checkControlLevel)
  if healbot then checkChangedVital("hp", sii.checkHP) end
  checkChangedVital("sp", sii.checkSP)
  checkChangedVital("gp1", sii.checkFort, true)
end

local function onRound(_, round, target, encounter)
  local mip = ThreeKlient.mip
  if not mip.isCurrentCombatRound(round, target, encounter) then return end
  sii.checkCombatStart(encounter)
  if not sii.automationIsEnabled() then return end

  local vitals = mip.vitals
  if assaulting and vitals.spcur and vitals.spmax and vitals.spmax > 0
      and vitals.spcur > vitals.spmax * .9 and vitals.gp2cur
      and vitals.gp2max and vitals.gp2max > 0
      and math.floor(100 * vitals.gp2cur / vitals.gp2max + 0.5) > 50
      and sii.automationIsEnabled() and mip.isCurrentCombatRound(round, target, encounter) then
    sendCommand("assault")
  end
end

local function resetCombatBuffLevels()
  lastGuildLines = {}
  lastBloodRushLevel, lastRootLevel = 0, 0
  startedEncounter = nil
end

local function resetSessionState()
  healbot = false
  resetCombatBuffLevels()
  bubbling = false
  lastVitals = {}
  hpEmergency, fortEmergency = false, false
end

registerNamedEventHandler("siibot3k", "Vitals changes", "ThreeKlientCharVitals", onVitals)
registerNamedEventHandler("siibot3k", "Combat round", "ThreeKlientCombatRound", onRound)
registerNamedEventHandler("siibot3k", "Disconnect", "sysDisconnectionEvent", resetSessionState)
registerNamedEventHandler("siibot3k", "MIP session reset", "ThreeKlientSessionReset", resetCombatBuffLevels)
registerNamedEventHandler("siibot3k", "Core installed", "ThreeKlientInstalled", function()
  coreUninstalled = false
end)
registerNamedEventHandler("siibot3k", "Core uninstalled", "ThreeKlientUninstalled", function()
  coreUninstalled = true
  resetSessionState()
end)
registerNamedEventHandler("siibot3k", "Uninstall", "sysUninstall", function(_, packageName)
  if packageName:lower() == "siibot3k" then
    automationEnabled = false
    resetSessionState()
    deleteAllNamedEventHandlers("siibot3k")
  end
end)

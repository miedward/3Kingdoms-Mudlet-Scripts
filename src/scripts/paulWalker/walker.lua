-- Run these commands as your player to enable this script to work
-- aset look_monster bkred
-- aset room_short bkmagenta (fallback when MIP room data is unavailable)
-- aset look_player bkgreen

stepperBot = stepperBot or {}
stepperBot.handlerID = stepperBot.handlerID or {}
stepperBot.paths = stepperBot.paths or {}
stepperBot.badmobs = stepperBot.badmobs or {}
stepperBot.partyMembers = stepperBot.partyMembers or {}
stepperBot.fighting = stepperBot.fighting or false

stepperBot.badmobs = #stepperBot.badmobs > 0 and stepperBot.badmobs or { "ron", "broodling", "storm servant", "valithyn",
    "kinky-looking black mamba", "tholen", "white barn owl", "wandering spider",
    "tiny silver toaster", "avatar of", "aerial servant", "storm servant",
    "small wandering spider", "cargo truck named", "massive %a+ wolf", 
    "game hunter", "park ranger", "packy the packmule", "tank named", 
    "sugger support mech", "permit officer", "vampire", "asp caterpillar",
    "bunyip", "three headed", "droid", "puddle of slime", "squire", 
    "phr", "queen's elite guardswoman", "princess qi", "alphabet serial killer",
    "cleric of lathander", "support mech", "truck named", "jeep named",
    "shadowbound follower" }

stepperBot.paths["none"] = {}
stepperBot.paths["zodiac"] = {"e", "se", "s", "se", "s", 
"se", "s", "sw", "w", "nw", "n", "e", "s", "n", "w", "ne", 
"sw", "e", "nw", "w", "n", "ne", "sw", "e", "nw", "w", "sw", 
"s", "se", "s", "e", "se", "s", "n", "w", "nw", "n", "e", 
"w", "s", "sw", "s", "se", "e", "d", "ne", "e", "se", "s", 
"se", "s", "se", "s", "sw", "w", "nw", "n", "e", "s", "n", 
"w", "ne", "sw", "e", "nw", "w", "n", "ne", "sw", "e", "nw", 
"w", "sw", "s", "se", "s", "e", "se", "s", "n", "w", "nw", 
"n", "e", "w", "s", "sw", "s", "se", "e", "ne", "n", "ne", 
"n", "ne", "n", "nw", "n", "u", "n", "ne", "e", "s", "n", 
"ne", "e", "s", "n", "ne", "e", "se", "s", "sw", "w", "n", 
"e", "w", "sw", "s", "w", "e", "ne", "e", "w", "sw", "n", 
"w", "s", "sw", "w", "e", "n", "s", "se", "e", "ne", "n", 
"s", "e", "n", "ne", "s", "n", "e", "se", "s", "sw", "w", 
"nw", "d", "se", "s", "w", "sw", "s", "e", "n", "nw", "w", 
"n", "ne", "sw", "s", "sw", "s", "se", "e", "w", "s", "e", 
"se", "w", "nw", "sw", "s", "se", "e", "ne", "n", "ne", "n", 
"w", "s", "se", "e", "ne", "n", "nw", "w", "e", "n", "s", 
"se", "s", "d", "ne", "e", "w", "sw", "s", "se", "e", "w", 
"s", "se", "e", "w", "s", "se", "e", "ne", "n", "ne", "n", 
"nw", "sw", "s", "sw", "ne", "w", "se", "nw", "n", "nw", 
"n", "s", "e", "n", "s", "se", "ne", "n", "nw", "w", "n", 
"ne", "e", "se", "s", "n", "u", "e", "ne", "n", "nw", "w", 
"s", "sw", "n", "s", "w", "n", "s", "sw", "w", "nw", "n", 
"s", "w", "nw", "n", "ne", "e", "s", "se", "n", "e", "s", 
"ne", "e", "ne", "n", "nw", "w", "sw", "se", "e", "w", "nw",
"s", "n", "w", "u", "ne", "sw", "w", "nw", "n", "ne", "e", 
"se", "w", "nw", "n", "nw", "n", "ne", "n", "s", "e", "se", 
"w", "ne", "sw", "s", "e", "sw", "ne", "se", "w", "ne", 
"sw", "e", "s", "n", "w", "s", "se", "e", "ne", "n", "nw",
"n", "nw", "n", "nw", "w", "u", "sw", "w", "nw", "n", 
"e", "ne", "n", "w", "s", "se", "e", "ne", "n", "nw", 
"n", "ne", "n", "nw", "get key;unlock door;open door;n", 
"s", "w", "sw", "s", "e", "se", "w", "nw", "sw", "s", 
"sw", "nw", "n", "ne", "e", "se", "s", "w", "n", "s", "e",
"sw", "ne", "w", "se", "s", "se", "nw", "e", "n", "s", 
"sw", "w", "nw", "n", "nw", "n", "ne", "e", "w", "sw", 
"s", "se", "s", "d", "s", "n", "nw", "w", "sw", "w", 
"sw", "w", "sw", "s", "se", "e", "n", "ne", "e", "s", 
"w", "nw", "se", "sw", "se", "e", "ne", "n", "nw", "ne", 
"nw", "s", "se", "e", "w", "n", "e", "se", "sw", "s", 
"ne", "n", "e", "se", "s", "sw", "w", "nw", "ne", "n", 
"nw", "w", "sw", "s", "w", "sw", "w", "nw", "n", "enter"
}
stepperBot.paths["mj"] = {  "n", "portal", "e", "e", "e", "e", "e",
		"w", "w", "w", "w", "w", "w", "w", "w", "w", "n",
		"e", "e", "e", "e", "e", "e", "e", "e", "e", "ne",
		"w", "w", "w", "w", "w", "w", "w", "w", "w", "w", "w", "n",
		"e", "e", "e", "e", "e", "e", "e", "e", "e", "e", "e", "n",
		"w", "w", "ne", "e", "e", "nw", "n", "s", "sw",  "sw",
		"sw", "w", "w", "n", "nw", "n", "e", "nw", "sw", "e",
		"s", "s", "s", "nw", "s", "w", "nw", "w", "w", "nw", "e", 
		"e", "nw", "n", "s", "se", "se", "se", "s", "s", "s", "e",
		"e", "portal", "s" }
stepperBot.paths["pol"] = { "n", "n", "n", "n", "n", "n", "n", "ne",
	"s", "s", "s", "s", "s", "ne", "n", "n", "n", "s", "s", "se",
	"ne", "ne", "ne", "nw", "nw", "nw", "n", "nw", 
	"se", "se", "se", "se", "se", "se", "n", 
	"nw", "nw", "nw", "nw", "nw", "se", "ne", "se", "se", "se", 
	"n", "n", "n", "n", "n", "n", "nw", "s", "s", "s", "sw",
	"n", "n", "n", "n", "nw", "s", "s", "s", "s", "sw",
	"n", "n", "n", "sw", "s", "s", "s", "nw", "n", "sw", "n", "n",
	"ne", "n", "n", "ne", "se", "nw", "nw", "nw",
	"s", "s", "s", "s", "s", "sw", "n", "n", "n", "n", "n", "n", "sw",
	"s", "s", "s", "s", "s", "s", "n", "n", "nw", "n", "n", "n", "sw",
	"sw", "sw", "sw", "se", "se", "se", "s", "se", "se",
	"nw", "nw", "nw", "nw", "nw", "nw", "sw",
	"se", "se", "se", "se", "se", "se", "sw",
	"nw", "nw", "nw", "nw", "nw", "s", "se", "se", "se", "nw", "nw", 
	"nw", "s", "s", "s", "s", "ne", "ne", "ne", "se", "ne",
	"sw", "sw", "sw", "sw", "sw", "s", "ne", "ne", "ne", "ne", "ne",
	"ne", "sw", "sw", "s", "sw", "sw", "se", "se", "se", "se",
	"n", "n", "n", "ne", "n", "s", "s", "s", "s", "s", "se", "s", "s" }
	stepperBot.paths["pol2"]=stepperBot.paths["pol"]
	stepperBot.paths["pol3"]=stepperBot.paths["pol"]
stepperBot.paths["sb"] = {  "n", "w", "n", "n", "n", "n", "nw", "n", "ne", 
		"climb", "u", "d", "d", "sw", "s", "s", "s", "s", "s", 
		"s", "s", "s", "s", "s", "nw", "n", "n", "n", "n", "n", 
		"nw", "s", "s", "s", "s", "s", "s", "s", "s", "s", "nw", 
		"n", "n", "n", "n", "n", "n", "n", "n", "n", "s", "w", 
		"s", "s", "s", "s", "s", "w", "n", "n", "n", "n", "sw", 
		"s", "s", "nw", "e", "e", "e", "e", "e", "e", "se", "se", 
		"n", "n", "e",
		"e", "s", "s", "se", "n", "n", "n", "n", "n", "n", "n", 
		"ne", "s", "s", "s", "s", "s", "s", "s", "s", "s", "se",
		"n", "n", "n", "n", "n", "n", "n", "n", "n", "n", "n", 
		"ne", "s", "s", "s", "s", "s", "s", "s", "s", "s", "ne", 
		"n", "n", "n", "n", "n", "n", "n", "se", "s", "s", "s", "s", 
		"s", "e", "n", "n", "n", "n", "se", "s", "s", "s", "s", "s", 
		"se", "sw", "ne", "nw", "ne", "n", "n", "n", "se", 
		"w", "w", "w", "w", "w", "w", "w", "w", "nw", "nw", "nw", 
		"s", "s", "sw", "s" }
stepperBot.paths["anchorman"] = {"ne", "sw", "n", "n", "w", "e", "n", "e", "w", "n", "enter",
                    "e", "e", "w", "u", "d", "se", "nw", "w", "n", "n", "get all;glance",
                    "s", "w", "e", "s", "s", "s", "s", "s", "s"}
stepperBot.paths["zel"] = {"n", "n", "e", "w", "w", "n", "nw", "e", "e", "s", "n", "w", "n", "e", "e",
					"e", "w", "s", "s", "search ledges;glance", "get gloves;glance", "n", "n", "w", "w", "w", "s",
					"get key;glance", "n", "e", "e", "n", "e", "n", "s", "w", "s", "e", "s", "s", "e", "e", "e", "n",
					"n", "e", "e", "n", "n", "w", "w", "s", "s", "s", "e", "e", "e", "n", "n", "n", "n", "w", "w", "w",
					"w", "s", "s", "s", "s", "unlock door;glance", "open door;glance", "w", "get key;glance", "e", "n",
					"n", "n", "n", "e", "e", "e", "e", "s", "s", "s", "s", "w", "w", "w", "s", "w", "w", "w", "n", "n",
					"w", "w", "n", "unlock door;glance", "open door;glance", "w", "w", "s", "s", "sw", "w", "w", "w", "n",
					"nw", "e", "n", "e", "e", "nw", "w", "ne", "w", "e", "se", "se", "ne", "e", "e", "e", "w", "w", "w", "sw",
					"s", "w", "w", "w", "w", "se", "e", "e", "e", "s", "ne", "n", "n", "e", "e", "s", "w", "s", "se", "s", "e", "s", "s"}
stepperBot.paths["spirit"] = {"doorway", "onward", "doorway", "get all;glance",
                    "onward", "doorway", "get all;glance",
                    "onward", "doorway", "get all;glance",
                    "onward", "doorway", "get all;glance",
                    "onward", "doorway", "get all;glance",
                    "onward", "doorway", "get all;glance",
                    "onward", "doorway", "get all;glance",
                    "onward", "doorway", "get all;glance",
                    "onward", "doorway", "get all;glance",
                    "light", "will"}

stepperBot.paths["chins"] = { "e", "e", "e", "e", "e", "n", "w", "w", "w", "w", "w", "n",
								"e", "e", "e", "e", "e", "n", "w", "w", "w", "w", "w", "n",
								"e", "e", "e", "e", "e", "w", "w", "w", "w", "w", 
								"s", "s", "s", "s"}
stepperBot.paths["dftree"] = { "n", "w", "w", "w", "ne", "ne", "n", "n", "nw",
        "sw", "n", "sw", "n", "nw", "ne", "s", "u", "pick fruit;glance", "get seed;glance", "d",
        "n", "sw", "se", "s", "ne", "s", "sw", "nw", "nw", "nw", "ne", "ne", "ne", "ne",
         "ne", "ne", "e", "e", "se", "se", "se", "se", "se", "se", "sw", "sw", "sw", "nw", "n",
        "se", "n", "ne", "nw", "s", "u", "pick fruit;glance", "get seed;glance", "d", "n",
        "se", "sw", "s", "nw", "s", "nw", "sw", "s", "s", "se", "se", "w", "w", "w", "s" } 
stepperBot.paths["veg"] = { "n", "n", "n", "n", "e", 
        "s", "s", "s", "s", "e", "n", "n", "n", "n", "e",
        "s", "s", "s", "s", "e", "n", "n", "n", "s", "s", "s", "w",
        "n", "n", "n", "n", "w", "s", "s", "s", "s", "w",
        "n", "n", "n", "n", "w", "s", "s", "s", "s"}
stepperBot.paths["rimalkin"] = { "e", "ne", "se", "n", "nw", "se", "s", "se", "nw", "s",
      "sw", "w", "n", "e", "d", "n", "nw", "ne", "sw", "se", "s",
      "u", "n", "w", "w" }
stepperBot.paths["alphabet"] = { "s", "s", "e", "w", "n", "e", "e", "e", "e", "s", "n",
      "w", "w", "s", "s", "w", "w", "s", "n", "e", "e", "e", "n", "s","s", "n", "e", "s", 
	  "s", "e", "w", "w", "w", "w", "w", "e", "n","e", "w", "s", "e", "e", "e", "n", "n", 
	  "w", "w", "n", "n", "w", "w", "n"}
stepperBot.paths["brigands"] = { "w", "w", "w", "w", "n", "e", "e", "e", "e", "e",
      "n", "w", "w", "w", "n", "w", "s", "n", "e", "ne", "s", "s", "e", "n",
	  "n", "e", "s", "s", "s", "e", "e", "se", "nw", "ne", "ne", "sw", "sw", "w", "w", "s", "w"}
stepperBot.paths["hotel"] = {"n", "e", "n", "e", "n", "e", "n", "e", "n", "e", "n", "e",
      "n", "e", "n", "e", "w", "w", "w", "s", "w", "s", "w", "s", "w", "s", "w", "s",
       "w", "s", "n", "n", "n", "e", "n", "e", "n", "e", "n", "e", "w", "w",
       "w", "s", "w", "s", "n", "n", "s", "s", "s", "s", "s", "s", "s", "s" }
stepperBot.paths["dundee"] = {"e", "get all;glance", "n", "get all;glance", "n", "get all;glance",
     "e", "get all;glance", "e", "get all;glance", "e", "get all;glance", "e", "get all;glance",
     "e", "get all;glance", "e", "get all;glance", "e", "get all;glance", "e", "get all;glance",
      "e", "get all;glance", "e", "get all;glance", "s", "get all;glance",
     "w", "get all;glance", "w", "get all;glance", "w", "get all;glance", "w", "get all;glance", 
     "w", "get all;glance", "w", "get all;glance", "w", "get all;glance", "w", "get all;glance",
      "w", "get all;glance", "w", "get all;glance", "s", "get all;glance",
     "e", "get all;glance", "e", "get all;glance", "e", "get all;glance", "e", "get all;glance",
     "e", "get all;glance", "e", "get all;glance", "e", "get all;glance", "e", "get all;glance",
      "e", "get all;glance", "e", "get all;glance", "s", "get all;glance",
     "w", "get all;glance", "w", "get all;glance", "w", "get all;glance", "w", "get all;glance", 
     "w", "get all;glance", "w", "get all;glance", "w", "get all;glance", "w", "get all;glance",
      "w", "get all;glance", "w", "get all;glance", "s", "get all;glance",
     "e", "get all;glance", "e", "get all;glance", "e", "get all;glance", "e", "get all;glance",
     "e", "get all;glance", "e", "get all;glance", "e", "get all;glance", "e", "get all;glance",
      "e", "get all;glance", "e", "get all;glance",
     "w", "get all;glance", "w", "get all;glance", "w", "get all;glance", "w", "get all;glance", 
     "w", "get all;glance", "w", "get all;glance", "w", "get all;glance", "w", "get all;glance",
      "w", "get all;glance", "w", "get all;glance",      
     "n", "get all;glance", "n", "get all;glance", "w" }
stepperBot.paths["dundee2"] = {"e", "get all;glance", "n", "get all;glance", "n", "get all;glance",
     "e", "get all;glance", "e", "get all;glance", "e", "get all;glance", "e", "get all;glance",
     "e", "get all;glance", "e", "get all;glance", "e", "get all;glance", "s", "get all;glance",
     "w", "get all;glance", "w", "get all;glance", "w", "get all;glance", "w", "get all;glance", 
     "w", "get all;glance", "w", "get all;glance", "s", "get all;glance", "e", "get all;glance",
     "e", "get all;glance", "e", "get all;glance", "e", "get all;glance", "e", "get all;glance",
     "e", "get all;glance", "s", "get all;glance", "w", "get all;glance", "w", "get all;glance",
     "w", "get all;glance", "w", "get all;glance", "w", "get all;glance", "w", "get all;glance", 
     "s", "get all;glance", "e", "get all;glance", "e", "get all;glance", "e", "get all;glance",
     "e", "get all;glance", "e", "get all;glance", "e", "get all;glance", "w", "get all;glance",
     "w", "get all;glance", "w", "get all;glance", "w", "get all;glance", "w", "get all;glance",
     "w", "get all;glance", "w", "get all;glance", "n", "get all;glance", "n", "get all;glance",
     "w" }
stepperBot.paths["mammon"] = { "n", "e", "e", "ne", "n", "n", "n", "n", "n", "n", "w", "w", "w", 
  "w", "w", "w", "s", "s", "s", "s", "s", "s", "e", "e", "e", "e", "n", "n", "n", "n", "w", "w", 
  "s", "w", "e", "s", "e", "w", "n", "n", "e", "e", "s", "s", "s", "s", "w", "w", "w", "w", "n", 
  "n", "n", "n", "n", "n", "e", "e", "e", "e", "e", "e", "s", "s", "s", "s", "s", "s", "sw", "w", 
  "w", "s" 
}
stepperBot.paths["battleground"] = { "e", "e", "e", "e", "e", "e", "e", "n", "w", "w", "w", "w", "w", "w", "w", "n",
  "e", "e", "e", "e", "e", "e", "e", "n", "w", "w", "w", "w", "w", "w", "w", "n",
  "e", "e", "e", "e", "e", "e", "e", "n", "w", "w", "w", "w", "w", "w", "w", "n",
  "e", "e", "e", "e", "e", "e", "e", "n", "w", "w", "w", "w", "w", "w", "w",
  "s", "s", "s", "s", "s", "s", "s" 
}
stepperBot.paths["wh"] = { "w", "w", "n", "n", "s", "s", "w", "u",
  "e", "n", "e", "w", "n", "n", "e", "n", "w", "e", "e",
  "w", "s", "e", "e", "n", "s", "w", "s", "w", "e", "s",
  "s", "w", "e", "e", "n", "n", "s", "s", "e", "u", "w",
  "w", "n", "enter", "n", "n", "w", "w", "s", "s", "e",
  "n", "se", "s", "s", "e", "e", "d", "d", "w", "w", 
  "n", "n", "e", "n", "s", "w", "n", "n", "e", "w", "w", "e",
  "s", "w", "w", "e", "e", "s", "s", "w", "n", "s", "e", "s" 
}
stepperBot.paths["chess"] = { "w", "w", "w", "s", "s", "s", "e", "e", "e", "e", "e", "e", "e",
  "n", "w", "w", "w", "w", "w", "w", "n", "e", "e", "e", "e", "e", "e",
  "n", "w", "w", "w", "w", "w", "w", "n", "e", "e", "e", "e", "e", "e",
  "n", "w", "w", "w", "w", "w", "w", "n", "e", "e", "e", "e", "e", "e",
  "n", "w", "w", "w", "w", "w", "w", "w",  "s", "s", "s", "s", "e", "e", "e" 
}
stepperBot.paths["z"] = { "nw", "s", "s", "n", "e", "e", "n", "s", "s", "d", -- 00
  "w", "w", "s", "e", "w", "s", "e", "e", "u",  -- 01
  "s", "s", "e", "e", "d", -- 02
  "n", "n", "se", "e", "nw", "e", "d", 
  "w", "e", "e", "w", "n", "ne", "w", "w", "u", 
  "n", "n", "sw", "nw", "s", "s", "u", 
  "n", "e", "e", "s", "n", "nw", "u", 
  "e", "e", "w", "s", "s", "u", 
  "se", "nw", "ne", "w", "w", "s", "s", "d", 
  "s", "n", "n", "se", "se", "n", "n", "s", "d", 
  "e", "e", "w", "s", "sw", "e", "e", "d", 
  "e", "e", "sw", "s", "d", 
  "n", "n", "sw", "w", "s", "d", 
  "w", "w", "s", "s", "e", "e", "n", "w", "u", 
  "w", "w", "e", "s", "s", "d", 
  "s", "s", "e", "w", "ne", "ne", "w", "e", "s", "s", "u", 
  "w", "w", "n", "e", "n", "w", "e", "e", "u", 
  "n", "n", "e", "sw", "e", "se", "nw", "ne", "d", 
  "w", "w", "s", "s", "e", "e", "d", 
  "se", "s", "n", "w", "w", "s", "d", 
  "s", "n", "n", "s", "e", "e", "s", "n", "n", "se", "e", "e", "se", "se", "proceed", 
  "se", "s", "nw", "w", "s", "u", 
  "e", "e", "sw", "s", "u", "n", "n", "se", "se", "n", "n", "u", 
  "s", "s", "nw", "sw", "n", "n", "u",
  "s", "s", "e", "w", "ne", "ne", "w", "e", "s", "s", "u", 
  "e", "e", "sw", "w", "s", "e", "e", "d", 
  "s", "e", "n", "n", "w", "w", "s", "s", "n", "u", 
  "s", "s", "e", "e", "n", "n", "u", 
  "e", "e", "sw", "s", "u", 
  "w", "w", "s", "e", "e", "s", "w", "w", "d", 
  "sw", "s", "d", "n", "e", "se", "n", "n", "d", 
  "e", "e", "w", "s", "s", "e", "w", "w", "d", 
  "e", "ne", "w", "w", "n", "e", "d", 
  "w", "ne", "e", "w", "w", "s", "s", "e", "e", "d", 
  "n", "ne", "w", "w", "d", 
  "s", "s", "n", "w", "nw", "s", "s", "d", 
  "sw", "s", "u", "se", "s", "d", 
  "e", "w", "w", "ne", "w", "n", "e", "e", "d", 
  "s", "n", "ne", "se", "w", "se", "u", 
  "w", "w", "s", "s", "e", "e", "n", "w", "u", 
  "n", "n", "se", "ne", "s", "s", "d", 
  "e", "w", "w", "s", "e", "sw", "e", "e", "e", "e", "proceed", 
  "n", "w", "e", "e", "sw", "s", "e", "w", "w", "u", 
  "w", "w", "s", "e", "sw", "e", "e", "u", "s", "se", "ne", "w", "e", "n", "u", 
  "w", "w", "s", "e", "w", "s", "e", "e", "d", 
  "e", "e", "w", "w", "n", "e", "w", "n", "e", "e", "d", 
  "s", "n", "n", "se", "se", "n", "n", "u", 
  "e", "sw", "s", "e", "ne", "sw", "u", 
  "w", "w", "s", "e", "w", "s", "e", "e", "d", 
  "n", "n", "s", "w", "nw", "s", "s", "enter portal", 
  "w", "w", "n", "n", "u", "s", "se", "n", "e", "n", "u", 
  "w", "w", "s", "s", "e", "e", "d", 
  "e", "e", "w", "w", "n", "e", "nw", "e", "e", "d", 
  "s", "n", "n", "se", "se", "n", "n", "u", 
  "e", "se", "sw", "nw", "s", "e", "d", 
  "n", "w", "w", "s", "enter portal", 
  "w", "nw", "n", "u", "s", "se", "n", "e", "n", "d", 
  "n", "w", "n", "d", "e", "n", "s", "s", "nw", "w", "s", "n", "n", "d", 
  "w", "n", "n", "se", "se", "n", "n", "w", "d", 
  "w", "w", "s", "e", "e", "s", "w", "w", "u", 
  "w", "w", "e", "s", "s", "u", "w", "s", "s", "w", "d", 
  "n", "nw", "sw", "e", "w", "s", "d", "w", "w", "enter portal", 
  "n", "e", "s", "w", "w", "n", "n", "e", "e", "d", 
  "e", "e", "w", "w", "se", "w", "s", "e", "e", "d", 
  "se", "w", "w", "n", "n", "e", "e", "w", "w", "s", "d", 
  "n", "nw", "se", "ne", "e", "e", "e", "se", "se", "e", "e", "ne", "e" }

stepperBot.paths["aegis"] = { "e", "e", "s", "e", "e", "s", "w", "s", "w", "n",
	"w", "s", "e", "s", "e", "s", "e", "n", "e", "s", "e", "e",
	"n", "w", "s", "w", "n", "n", "e", "e", "n", "w", "n", "w",
	"n", "e", "e", "d",
	"w", "n", "e", "w", "w", "s", "w", "w", "n", "w", "w", "w", "e",
	"s", "s", "e", "e", "e", "e", "e", "e", "e", "s", "w", "w", "w", 
	"w", "w", "w", "w", "w", "e", "s", "e", "e", "e", "e", "e", "e",
	"s", "w", "s", "w", "n", "w", "w", "w", "w", "e", "s", "e", "n",
	"e", "d",
	"w", "s", "e", "w", "n", "w", "n", "n", "w", "s", "s", 
	"n", "w", "e", "n", "w", "e", "n", "w", "e", "e", "n", 
	"w", "e", "n", "w", "e", "e", "w", "s", "e", "w", "s", "e", "s", 
	"n", "e", "s", "n", "e", "s", "n", 
	"e", "s", "n", "e", "e", "w", "s", "e", "w", "s", "e", "w", "s",
	 "e", "w", "s",
	"n", "w", "e", "n", "n", "n", "w", "n", "w", "e", "n", "s", "e", "d",
        }
C_WALKPRE = "\n<yellow>!!! <white>"

walker_position = walker_position or 1
walker_auto = walker_auto or false
walker_active = walker_active or false

stepperBot.promptPattern = stepperBot.promptPattern or [[^>\s*$]]
local failedTargets = {}
local pendingAttack
local attackMob
local advanceFromRoom

local function cancelRoomPrompt()
  for _, name in ipairs({"roomPrompt", "roomPromptFallback"}) do
    local id = stepperBot.handlerID[name]
    if id then
      killTrigger(id)
      stepperBot.handlerID[name] = nil
    end
  end
  stepperBot.roomScan = nil
end

function stepperBot.requestRoom(command)
  cancelRoomPrompt()
  stepperBot.awaitingRoom = true
  walker_roomPlayers = 0
  walker_mobs = {}
  send(command, false)
end

function stepperBot.beginRoomScan()
  if not walker_active or walker_killing or not stepperBot.awaitingRoom or stepperBot.roomScan then return end
  local scan = {}
  stepperBot.roomScan = scan

  local function complete()
    if stepperBot.roomScan ~= scan then return end
    cancelRoomPrompt()
    stepperBot.awaitingRoom = false
    if walker_active and not walker_killing then advanceFromRoom() end
  end

  stepperBot.handlerID.roomPrompt = tempPromptTrigger(complete)
  stepperBot.handlerID.roomPromptFallback = tempRegexTrigger(stepperBot.promptPattern, complete)
end

local function resumeAfterKill()
  if not deadmanStatus then
    cecho("\n<yellow>Deadman triggered I'm not going to move!")
    cecho("\n<yellow>Check tellhist then enter /stop and /hunt to continue.")
    return
  end

  walker_killing = false
  pendingAttack = nil
  failedTargets = {}
  cecho(C_WALKPRE .. "Mob dead, next!\n")
  stepperBot.requestRoom("glance")
end

local function cancelAfterKill()
  local timer = stepperBot.handlerID.afterKill
  if timer then
    killTimer(timer)
    stepperBot.handlerID.afterKill = nil
  end
end

local function pauseForCombat(target)
  cancelRoomPrompt()
  cancelAfterKill()
  stepperBot.awaitingRoom = false
  walker_killing = true
  pendingAttack = {mob = target:lower(), confirmed = true}
end

function stepperBot.pauseForRoomAttacker(line)
  if not walker_active or not stepperBot.awaitingRoom then return false end
  local attacker = line:match("^(.-)%s+attacking you!%.?%s*$")
  if not attacker or attacker == "" then return false end
  attacker = attacker:gsub("%s+%b[]", "")
  pauseForCombat(attacker:match("^%s*(.-)%s*$"))
  return true
end

local function matchesAttack(name)
  if not pendingAttack then return false end
  local key = name:lower():match("^%s*(.-)%s*$"):gsub("^the%s+", ""):gsub("^an?%s+", "")
  local mob = pendingAttack.mob:gsub("^the%s+", ""):gsub("^an?%s+", "")
  return key == mob or key == pendingAttack.target
end

function stepperBot.onKillingBlow(name, confirmed)
  if not walker_active or not walker_killing or not pendingAttack or stepperBot.handlerID.afterKill then return end
  if pendingAttack.finished or (not confirmed and not matchesAttack(name)) then return end
  pendingAttack.finished = true
  if not deadmanStatus then
    resumeAfterKill()
    return
  end

  local attack = pendingAttack
  stepperBot.handlerID.afterKill = tempTimer(3, function()
    if walker_active and walker_killing and pendingAttack == attack then
      stepperBot.handlerID.afterKill = nil
      if not ThreeKlient.mip.hasEnemy() then resumeAfterKill() end
    end
  end)
end

local function onCombatChanged(_, target)
  -- A MIP clear can also mean combat ended without a kill. Wait for the text.
  if walker_active and target ~= "" then pauseForCombat(target) end
end

function walkerEcho(s)
  cecho(C_WALKPRE .. s .. "\n")
end

advanceFromRoom = function()
  if walker_roomPlayers == 0 then
    for _, mob in ipairs(walker_mobs) do
      if not failedTargets[mob] then
        attackMob(mob)
        return
      end
    end
  end
  stepperBot.step()
end

function stepperBot.step()
  if walker_killing then return end
  failedTargets = {}
  if stepperBot and stepperBot.paths[walker_current_path] and walker_position <= #stepperBot.paths[walker_current_path] then
    local command = stepperBot.paths[walker_current_path][walker_position]
    walker_position = walker_position + 1
    if walker_active then
      stepperBot.requestRoom(command)
    else
      send(command, false)
    end
  else
    cecho(C_WALKPRE .. "* * * PATH COMPLETE * * *\n")
    walker_active = false
    walker_position = 1
    raiseEvent("roomConsoleUpdate")
    send("brief on yes", false)
  end -- if
end -- walker_step


local function t_has(tab, value)
  for i,v in ipairs(tab) do
    if string.match(value, v) then
      return true
    end
  end
  return false
end

attackMob = function(mob)
  if not walker_active or walker_killing then return end
  walker_killing = true
  local target = mob
  local aliases = {
    zombie = "zombie",
    vampire = "vampire$",
    branch = "branch$",
    guard = "guard$",
    guardian = "guardian$",
    crocodile = "crocodile$",
    swamphen = "swamphen$",
    amphiuma = "amphiuma$",
    snake = "snake$",
    mole = "mole$",
    frog = "frog$",
    sparrow = "sparrow",
    rimalkin = "rimalkin",
    angel = "angel",
    root = "root",
    spirit = "spirit",
    elemental = "elemental",
    imp = "imp",
    lion = "lion",
    tank = "tank",
    hound = "hound",
    tiger = "tiger",
    pirate = "pirate",
    velociraptor = "velociraptor",
    demon = "demon",
    refugee = "refugee",
    tornado = "tornado",
    flameroller = "flameroller",
    whore = 'whore',
	brigand = 'brigand',
    customer = 'customer',
    netta = 'netta',
    savon = 'savon',
    bertolo = 'bertolo',
	surgeon = 'surgeon',
	golem = 'golem',
	eye = 'eye',
	soldier = 'soldier',
	chinchilla = 'chinchilla',
	letter = 'letter',
	gun = 'gun',
	deva = 'deva',
	druid = 'druid',
	sage = 'sage',
	lama = 'lama',
	shaman = 'shaman',
	warrior = 'warrior',
	knight = 'knight'
  }

  for alias, pattern in pairs(aliases) do
    if target:match(pattern) then
      target = alias
    end
  end
  pendingAttack = {mob = mob, target = target}
  cecho(C_WALKPRE .. "Trying to attack: " .. mob .. "!\n")
  send("kill " .. target)
end

function stepperBot.onMissingTarget(name)
  if not walker_active or not walker_killing or not pendingAttack
      or pendingAttack.confirmed or pendingAttack.finished or name:lower() ~= pendingAttack.target then return end

  failedTargets[pendingAttack.mob] = true
  pendingAttack = nil
  walker_killing = false
  cecho(C_WALKPRE .. "Target unavailable. Checking the room again.\n")
  stepperBot.requestRoom("glance")
end

function stepperBot.onExit()
  cancelRoomPrompt()
  stepperBot.awaitingRoom = false
  pendingAttack = nil
  failedTargets = {}
  cancelAfterKill()
  walker_active = false
  walker_killing = false
  stepperBot.fighting = false
end

function stepperBot.start()
  stepperBot.onExit()
  walker_active = true
  local target = ThreeKlient.mip.combat.target
  if target then
    pauseForCombat(target)
  else
    stepperBot.requestRoom("glance")
  end
end

ThreeKlient = ThreeKlient or {}
ThreeKlient.config = ThreeKlient.config or {user = "ThreeKlient"}
local user = ThreeKlient.config.user

registerNamedEventHandler(user, "stepperBot.onExit", "sysExitEvent", stepperBot.onExit)
registerNamedEventHandler(user, "stepperBot.onDisconnect", "sysDisconnectionEvent", stepperBot.onExit)
registerNamedEventHandler(user, "stepperBot.onUninstall", "ThreeKlientUninstalled", stepperBot.onExit)
registerNamedEventHandler(user, "stepperBot.combatChanged", "ThreeKlientCombatChanged", onCombatChanged)
registerNamedEventHandler(user, "stepperBot.roomShort", "ThreeKlientMIPRoomShort", stepperBot.beginRoomScan)
registerNamedEventHandler(user, "stepperBot.roomExits", "ThreeKlientMIPRoomExits", stepperBot.beginRoomScan)

-- oink.industries
-- lua source: addons/kvn_svmod/lua/autorun/client/kvn_svmod_defs.lua









local DEFS = {
	["models/r4_vehicles/mclaren/675.mdl"] = [==[{
	"Back": {
		"BrakeLights": [],
		"ReversingLights": []
	},
	"Fuel": {
		"GasTank": [
			{
				"GasHole": {
					"Angles": "{180 -90 -143}",
					"Position": "[24.9 -33.8 49.8]"
				},
				"GasolinePistol": {
					"Angles": "{-25 -14.8 -4}",
					"Position": "[38.6 -26.9 49.4]"
				}
			},
			{
				"GasHole": {
					"Angles": "{0 270 35}",
					"Position": "[-25 -33 49.8]"
				},
				"GasolinePistol": {
					"Angles": "{-25 165.2 -4}",
					"Position": "[-38 -26.9 49.4]"
				}
			}
		],
		"Capacity": 60,
		"Consumption": 5,
		"GasolinePistol": []
	},
	"Parts": [
		{
			"Type": "engine",
			"Angles": "{22 0 0}",
			"Health": 50,
			"LastLerp": 99.99999999999986,
			"Position": "[-9 -90 40]",
			"StartLerp": 2270.7652657999997
		},
		{
			"Type": "wheel_fl",
			"Angles": "{90 0 90}",
			"Health": 50,
			"WheelID": 1,
			"LastLerp": 99.99999999999986,
			"Position": "[-46.7 68.3 31]",
			"StartLerp": 2270.7641135999997
		},
		{
			"Type": "wheel_fr",
			"Angles": "{90 0 -90}",
			"Health": 50,
			"WheelID": 2,
			"LastLerp": 99.99999999999986,
			"Position": "[46.5 51.7 32]",
			"StartLerp": 2270.7641802999997
		},
		{
			"Type": "wheel_rr",
			"Angles": "{90 0 270}",
			"Health": 50,
			"WheelID": 4,
			"LastLerp": 99.99999999999986,
			"Position": "[48.1 -79.2 32]",
			"StartLerp": 2270.764196
		},
		{
			"Type": "wheel_rl",
			"Angles": "{90 0 90}",
			"Health": 100,
			"WheelID": 3,
			"LastLerp": 99.99999999999986,
			"Position": "[-48 -62.2 31]",
			"StartLerp": 2270.7751847
		}
	],
	"Seats": [
		{
			"Angles": "{0 0 0}",
			"Position": "[-15 17 11.1]"
		},
		{
			"Angles": "{0 0 0}",
			"Position": "[15 17 11.1]"
		}
	],
	"Author": {
		"Name": "Félix Scott",
		"SteamID64": "76561198172702177"
	},
	"Sounds": {
		"Horn": "heavy",
		"Blinkers": "light"
	},
	"Blinkers": {
		"LeftLights": [],
		"RightLights": []
	},
	"Timestamp": 1728372047,
	"Headlights": [],
	"WorkshopID": "1489986412",
	"FlashingLights": []
}]==],
	["models/rwcars/senna_gtr.mdl"] = [==[{
	"Back": {
		"BrakeLights": [
			{
				"SpriteLine": {
					"Color": {
						"a": 255,
						"b": 0,
						"g": 0,
						"r": 255
					},
					"Count": 26,
					"Width": 10,
					"Height": 5,
					"Handler": [],
					"Position1": "[30.5604 -105.3 19.5]",
					"Position2": "[34.7596 -102.9 19.4]",
					"Position3": "[38.5863 -103 19.5]"
				}
			},
			{
				"SpriteLine": {
					"Color": {
						"a": 255,
						"b": 0,
						"g": 0,
						"r": 255
					},
					"Count": 26,
					"Width": 10,
					"Height": 5,
					"Handler": [],
					"Position1": "[-30.5604 -105.3 19.5]",
					"Position2": "[-34.7596 -102.9 19.4]",
					"Position3": "[-38.5863 -103 19.5]"
				}
			},
			{
				"SpriteLine": {
					"Color": {
						"a": 255,
						"b": 0,
						"g": 0,
						"r": 255
					},
					"Count": 26,
					"Width": 13,
					"Height": 7,
					"Handler": [],
					"Position1": "[-5.1 -71.6 42.2]",
					"Position2": "[0 -71.6 42.2]",
					"Position3": "[5.1 -71.6 42.4]"
				}
			}
		],
		"ReversingLights": [
			{
				"Sprite": {
					"Color": {
						"a": 255,
						"b": 255,
						"g": 255,
						"r": 255
					},
					"Width": 60,
					"Height": 12,
					"Position": "[0 -105.9 12]",
					"ActiveTime": 0,
					"HiddenTime": 0,
					"OffsetTime": 0
				}
			},
			{
				"SpriteLine": {
					"Color": {
						"a": 255,
						"b": 255,
						"g": 255,
						"r": 255
					},
					"Count": 18,
					"Width": 19,
					"Height": 6,
					"Handler": [],
					"Position1": "[-36.658 -101 30.6]",
					"Position2": "[-27.2233 -103.5 30.4]",
					"Position3": "[-16.75 -106.9 30.4]"
				}
			},
			{
				"SpriteLine": {
					"Color": {
						"a": 255,
						"b": 255,
						"g": 255,
						"r": 255
					},
					"Count": 18,
					"Width": 19,
					"Height": 6,
					"Handler": [],
					"Position1": "[36.658 -101 30.6]",
					"Position2": "[27.2233 -103.5 30.4]",
					"Position3": "[16.75 -106.9 30.4]"
				}
			}
		]
	},
	"Fuel": {
		"GasTank": [
			{
				"GasHole": {
					"Angles": "{180 -90 -143}",
					"Position": "[24.9 -33.8 49.8]"
				},
				"GasolinePistol": {
					"Angles": "{-25 -14.8 -4}",
					"Position": "[38.6 -26.9 49.4]"
				}
			},
			{
				"GasHole": {
					"Angles": "{0 270 35}",
					"Position": "[-25 -33 49.8]"
				},
				"GasolinePistol": {
					"Angles": "{-25 165.2 -4}",
					"Position": "[-38 -26.9 49.4]"
				}
			}
		],
		"Capacity": 60,
		"Consumption": 5,
		"GasolinePistol": []
	},
	"Parts": [
		{
			"Type": "engine",
			"Angles": "{22 0 0}",
			"Health": 50,
			"LastLerp": 99.99999999999986,
			"Position": "[-9 -90 40]",
			"StartLerp": 2270.7652657999997
		},
		{
			"Type": "wheel_fl",
			"Angles": "{90 0 90}",
			"Health": 50,
			"WheelID": 1,
			"LastLerp": 99.99999999999986,
			"Position": "[-46.7 68.3 31]",
			"StartLerp": 2270.7641135999997
		},
		{
			"Type": "wheel_fr",
			"Angles": "{90 0 -90}",
			"Health": 50,
			"WheelID": 2,
			"LastLerp": 99.99999999999986,
			"Position": "[46.5 51.7 32]",
			"StartLerp": 2270.7641802999997
		},
		{
			"Type": "wheel_rr",
			"Angles": "{90 0 270}",
			"Health": 50,
			"WheelID": 4,
			"LastLerp": 99.99999999999986,
			"Position": "[48.1 -79.2 32]",
			"StartLerp": 2270.764196
		},
		{
			"Type": "wheel_rl",
			"Angles": "{90 0 90}",
			"Health": 100,
			"WheelID": 3,
			"LastLerp": 99.99999999999986,
			"Position": "[-48 -62.2 31]",
			"StartLerp": 2270.7751847
		}
	],
	"Seats": [
		{
			"Angles": "{0 0 0}",
			"Position": "[-13.2 0.7 35.8]"
		},
		{
			"Angles": "{0 0 0}",
			"Position": "[13.2 0.7 35.8]"
		}
	],
	"Author": {
		"Name": "Félix Scott",
		"SteamID64": "76561198172702177"
	},
	"Sounds": {
		"Horn": "heavy",
		"Blinkers": "light"
	},
	"Blinkers": {
		"LeftLights": [
			{
				"SpriteLine": {
					"Color": {
						"a": 255,
						"b": 0,
						"g": 161,
						"r": 255
					},
					"Count": 66,
					"Width": 6,
					"Height": 5,
					"Handler": [],
					"Position1": "[-29.4 106.2 22.3]",
					"Position2": "[-33 104 22.4]",
					"Position3": "[-41.2 94.2 23.8]"
				}
			},
			{
				"SpriteLine": {
					"Color": {
						"a": 255,
						"b": 0,
						"g": 161,
						"r": 255
					},
					"Count": 10,
					"Width": 10,
					"Height": 3.5,
					"Handler": [],
					"Position1": "[-45.3 81.8 24]",
					"Position2": "[-45.8 80.2267 24.2]",
					"Position3": "[-46.3 78.5751 24.4]"
				}
			},
			{
				"SpriteLine": {
					"Color": {
						"a": 255,
						"b": 0,
						"g": 161,
						"r": 255
					},
					"Count": 35,
					"Width": 20,
					"Height": 10,
					"Handler": [],
					"Position1": "[-36.8121 -99.8 30.5]",
					"Position2": "[-27.9551 -103 30.4]",
					"Position3": "[-16.7 -105.7 30.4]"
				}
			}
		],
		"RightLights": [
			{
				"SpriteLine": {
					"Color": {
						"a": 255,
						"b": 0,
						"g": 161,
						"r": 255
					},
					"Count": 66,
					"Width": 6,
					"Height": 5,
					"Handler": [],
					"Position1": "[29.4 106.2 22.3]",
					"Position2": "[33 104 22.4]",
					"Position3": "[41.2 94.2 23.8]"
				}
			},
			{
				"SpriteLine": {
					"Color": {
						"a": 255,
						"b": 0,
						"g": 161,
						"r": 255
					},
					"Count": 10,
					"Width": 10,
					"Height": 3.5,
					"Handler": [],
					"Position1": "[45.3 81.8 24]",
					"Position2": "[45.8 80.2267 24.2]",
					"Position3": "[46.3 78.5751 24.4]"
				}
			},
			{
				"SpriteLine": {
					"Color": {
						"a": 255,
						"b": 0,
						"g": 161,
						"r": 255
					},
					"Count": 35,
					"Width": 20,
					"Height": 10,
					"Handler": [],
					"Position1": "[36.8121 -99.8 30.5]",
					"Position2": "[27.9551 -103 30.4]",
					"Position3": "[16.7 -105.7 30.4]"
				}
			}
		]
	},
	"Timestamp": 1728372047,
	"Headlights": [
		{
			"Sprite": {
				"Color": {
					"a": 255,
					"b": 255,
					"g": 255,
					"r": 255
				},
				"Width": 16,
				"Height": 16,
				"Position": "[-32.9 91.3 29.1]",
				"ActiveTime": 0,
				"HiddenTime": 0,
				"OffsetTime": 0
			}
		},
		{
			"Sprite": {
				"Color": {
					"a": 255,
					"b": 255,
					"g": 255,
					"r": 255
				},
				"Width": 17,
				"Height": 17,
				"Position": "[-34.4 90.1 29.7]",
				"ActiveTime": 0,
				"HiddenTime": 0,
				"OffsetTime": 0
			}
		},
		{
			"Sprite": {
				"Color": {
					"a": 255,
					"b": 255,
					"g": 255,
					"r": 255
				},
				"Width": 19,
				"Height": 19,
				"Position": "[-36.1 88.4 30.1]",
				"ActiveTime": 0,
				"HiddenTime": 0,
				"OffsetTime": 0
			}
		},
		{
			"Sprite": {
				"Color": {
					"a": 255,
					"b": 255,
					"g": 255,
					"r": 255
				},
				"Width": 16,
				"Height": 16,
				"Position": "[-37.7 87.3 30.6]",
				"ActiveTime": 0,
				"HiddenTime": 0,
				"OffsetTime": 0
			}
		},
		{
			"Sprite": {
				"Color": {
					"a": 255,
					"b": 255,
					"g": 255,
					"r": 255
				},
				"Width": 17,
				"Height": 17,
				"Position": "[-39.1 85.9 31]",
				"ActiveTime": 0,
				"HiddenTime": 0,
				"OffsetTime": 0
			}
		},
		{
			"Sprite": {
				"Color": {
					"a": 255,
					"b": 255,
					"g": 255,
					"r": 255
				},
				"Width": 24,
				"Height": 24,
				"Position": "[-41.3 84.9 31.5]",
				"ActiveTime": 0,
				"HiddenTime": 0,
				"OffsetTime": 0
			}
		},
		{
			"Sprite": {
				"Color": {
					"a": 255,
					"b": 255,
					"g": 255,
					"r": 255
				},
				"Width": 16,
				"Height": 16,
				"Position": "[32.9 91.3 29.1]",
				"ActiveTime": 0,
				"HiddenTime": 0,
				"OffsetTime": 0
			}
		},
		{
			"Sprite": {
				"Color": {
					"a": 255,
					"b": 255,
					"g": 255,
					"r": 255
				},
				"Width": 17,
				"Height": 17,
				"Position": "[34.4 90.1 29.7]",
				"ActiveTime": 0,
				"HiddenTime": 0,
				"OffsetTime": 0
			}
		},
		{
			"Sprite": {
				"Color": {
					"a": 255,
					"b": 255,
					"g": 255,
					"r": 255
				},
				"Width": 19,
				"Height": 19,
				"Position": "[36.1 88.4 30.1]",
				"ActiveTime": 0,
				"HiddenTime": 0,
				"OffsetTime": 0
			}
		},
		{
			"Sprite": {
				"Color": {
					"a": 255,
					"b": 255,
					"g": 255,
					"r": 255
				},
				"Width": 16,
				"Height": 16,
				"Position": "[37.7 87.3 30.6]",
				"ActiveTime": 0,
				"HiddenTime": 0,
				"OffsetTime": 0
			}
		},
		{
			"Sprite": {
				"Color": {
					"a": 255,
					"b": 255,
					"g": 255,
					"r": 255
				},
				"Width": 17,
				"Height": 17,
				"Position": "[39.1 85.9 31]",
				"ActiveTime": 0,
				"HiddenTime": 0,
				"OffsetTime": 0
			}
		},
		{
			"Sprite": {
				"Color": {
					"a": 255,
					"b": 255,
					"g": 255,
					"r": 255
				},
				"Width": 24,
				"Height": 24,
				"Position": "[41.3 84.9 31.5]",
				"ActiveTime": 0,
				"HiddenTime": 0,
				"OffsetTime": 0
			}
		},
		{
			"SpriteLine": {
				"Color": {
					"a": 255,
					"b": 0,
					"g": 0,
					"r": 140
				},
				"Count": 28,
				"Width": 13,
				"Height": 8,
				"Handler": [],
				"Position1": "[39.3 -102.3 19.5]",
				"Position2": "[34.8 -103.3 19]",
				"Position3": "[29.8 -105.3 19.5]"
			}
		},
		{
			"SpriteLine": {
				"Color": {
					"a": 255,
					"b": 0,
					"g": 0,
					"r": 140
				},
				"Count": 28,
				"Width": 13,
				"Height": 8,
				"Handler": [],
				"Position1": "[-39.3 -102.3 19.5]",
				"Position2": "[-34.8 -103.3 19]",
				"Position3": "[-29.8 -105.3 19.5]"
			}
		}
	],
	"WorkshopID": "1489986412",
	"FlashingLights": []
}]==],


	["models/azok30/renault_clio_4.mdl"] = [==[{"Author": "KAVEN (fiche faite a la main, 23/11/2026)", "WorkshopID": "2004873784", "Seats": [{"Angles": "{0 0 0}", "Position": "[-16.5 -8 12]"}, {"Angles": "{0 0 0}", "Position": "[17.5 -8 12]"}, {"Angles": "{0 0 0}", "Position": "[-14 -46 13]"}, {"Angles": "{0 0 0}", "Position": "[14 -46 13]"}], "Parts": [{"Type": "engine", "Angles": "{90 0 180}", "Health": 50, "Position": "[0 75 28]"}, {"Type": "wheel_fl", "WheelID": 1, "Angles": "{90 0 90}", "Health": 50, "Position": "[-34.9 59.1 15.3]"}, {"Type": "wheel_fr", "WheelID": 2, "Angles": "{90 0 -90}", "Health": 50, "Position": "[34.9 59.1 15.3]"}, {"Type": "wheel_rl", "WheelID": 3, "Angles": "{90 0 90}", "Health": 50, "Position": "[-34.9 -64.1 15.3]"}, {"Type": "wheel_rr", "WheelID": 4, "Angles": "{90 0 -90}", "Health": 50, "Position": "[34.9 -64.1 15.3]"}], "Headlights": [{"Sprite": {"Color": {"a": 255, "b": 255, "g": 255, "r": 255}, "Width": 40, "Height": 40, "Position": "[-25.5 94 22]", "ActiveTime": 0, "HiddenTime": 0, "OffsetTime": 0}}, {"Sprite": {"Color": {"a": 255, "b": 255, "g": 255, "r": 255}, "Width": 40, "Height": 40, "Position": "[25.5 94 22]", "ActiveTime": 0, "HiddenTime": 0, "OffsetTime": 0}}], "Back": {"BrakeLights": [{"Sprite": {"Color": {"a": 255, "b": 0, "g": 0, "r": 255}, "Width": 25, "Height": 25, "Position": "[-30 -93 33]", "ActiveTime": 0, "HiddenTime": 0, "OffsetTime": 0}}, {"Sprite": {"Color": {"a": 255, "b": 0, "g": 0, "r": 255}, "Width": 25, "Height": 25, "Position": "[30 -93 33]", "ActiveTime": 0, "HiddenTime": 0, "OffsetTime": 0}}], "ReversingLights": [{"Sprite": {"Color": {"a": 255, "b": 255, "g": 255, "r": 255}, "Width": 15, "Height": 15, "Position": "[-24 -94 30]", "ActiveTime": 0, "HiddenTime": 0, "OffsetTime": 0}}, {"Sprite": {"Color": {"a": 255, "b": 255, "g": 255, "r": 255}, "Width": 15, "Height": 15, "Position": "[24 -94 30]", "ActiveTime": 0, "HiddenTime": 0, "OffsetTime": 0}}]}, "Blinkers": {"LeftLights": [{"Sprite": {"Color": {"a": 255, "b": 0, "g": 150, "r": 255}, "Width": 20, "Height": 20, "Position": "[-32 90 24]", "ActiveTime": 0, "HiddenTime": 0, "OffsetTime": 0}}, {"Sprite": {"Color": {"a": 255, "b": 0, "g": 150, "r": 255}, "Width": 20, "Height": 20, "Position": "[-32 -92 33]", "ActiveTime": 0, "HiddenTime": 0, "OffsetTime": 0}}], "RightLights": [{"Sprite": {"Color": {"a": 255, "b": 0, "g": 150, "r": 255}, "Width": 20, "Height": 20, "Position": "[32 90 24]", "ActiveTime": 0, "HiddenTime": 0, "OffsetTime": 0}}, {"Sprite": {"Color": {"a": 255, "b": 0, "g": 150, "r": 255}, "Width": 20, "Height": 20, "Position": "[32 -92 33]", "ActiveTime": 0, "HiddenTime": 0, "OffsetTime": 0}}]}, "Fuel": {"GasTank": [{"GasHole": {"Angles": "{90 0 -90}", "Position": "[38 -52 32]"}, "GasolinePistol": {"Angles": "{0 0 0}", "Position": "[46 -54 30]"}}], "Capacity": 45, "Consumption": 5, "GasolinePistol": []}, "FlashingLights": [], "Sounds": {"Blinkers": "light", "Horn": "light"}, "Timestamp": 0}]==],
}

local function chemin(modele) return "svmod/" .. string.Replace(modele, "/", "_") .. ".txt" end

local function poser()
	if not file.IsDir("svmod", "DATA") then file.CreateDir("svmod") end
	for modele, json in pairs(DEFS) do
		if file.Read(chemin(modele), "DATA") ~= json then file.Write(chemin(modele), json) end
	end
end


local function injecter()
	if not (SVMOD and SVMOD.Data and isfunction(SVMOD.LoadVehicle)) then return end
	for modele, json in pairs(DEFS) do
		local t = util.JSONToTable(json)
		if t and (not isfunction(SVMOD.Data_Check) or SVMOD:Data_Check(t) == nil) then SVMOD.Data[modele] = t end
	end
	for _, e in ipairs(ents.GetAll()) do
		if IsValid(e) and e:IsVehicle() and DEFS[string.lower(e:GetModel() or "")] and not e.SV_States then SVMOD:LoadVehicle(e) end
	end
end

poser()
hook.Add("InitPostEntity", "kvn_svmod_defs", function() timer.Simple(15, injecter) end)


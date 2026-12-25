-- oink.industries
-- lua source: lua/autorun/tru_yacht.lua
local Category = "TRU Yacht"

local V = { 	
				Name = "Yacht", 
				Class = "prop_vehicle_airboat",
				Category = Category,

				Information = "Lara's yacht from Tomb Raider Underworld",
				Model = "models/TRU/yacht_a.mdl",
				Animation = "drive_jeep",
				HeadLights = {
					Light1 = { Pos = Vector(-105,-355,245), Ang = Angle(00,-10,85) },
					Light2 = { Pos = Vector(105,-355,245), Ang = Angle(00,10,85) },
					Light3 = { Pos = Vector(-50,-75,213), Ang = Angle(0,-0,-48) },
					Light4 = { Pos = Vector(48,-75,213), Ang = Angle(0,0,-48) }
				},
				Horn = {Sound = "Air_Horn.wav", Pitch = 90},
				KeyValues = {
								vehiclescript	=	"scripts/vehicles/yacht.txt"
							}
			}

list.Set( "Vehicles", "Yacht_1", V )

local V = { 	
				Name = "Yacht (flybridge)", 
				Class = "prop_vehicle_airboat",
				Category = Category,

				Information = "Lara's yacht from Tomb Raider Underworld (controlled from flybridge)",
				Model = "models/TRU/yacht_b.mdl",
				Animation = "drive_jeep",
				HeadLights = {
					Light1 = { Pos = Vector(-105,-355,245), Ang = Angle(00,-10,85) },
					Light2 = { Pos = Vector(105,-355,245), Ang = Angle(00,10,85) },
					Light3 = { Pos = Vector(-50,-75,213), Ang = Angle(0,-0,-48) },
					Light4 = { Pos = Vector(48,-75,213), Ang = Angle(0,0,-48) }
				},
				Horn = {Sound = "Air_Horn.wav", Pitch = 90},
				KeyValues = {
								vehiclescript	=	"scripts/vehicles/yacht.txt"
							},
			}

list.Set( "Vehicles", "Yacht_2", V )

resource.AddFile("Sound/Vehicles/BoatEngineStart.wav")


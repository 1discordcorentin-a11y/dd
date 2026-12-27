-- oink.industries
-- lua source: addons/realistic-police_v1.10.0/lua/realistic_police/sh_rpt_config.lua
/*
    Addon id: e7709ac2-cc0b-41b1-845d-7528015000ee
    Version: v1.10.0 (stable)
*/

Realistic_Police = Realistic_Police or {}
Realistic_Police.PlateConfig = Realistic_Police.PlateConfig or {}
Realistic_Police.Application = Realistic_Police.Application or {}
Realistic_Police.PlateVehicle = Realistic_Police.PlateVehicle or {}
Realistic_Police.FiningPolice = Realistic_Police.FiningPolice or {}
Realistic_Police.Trunk = Realistic_Police.Trunk or {}
Realistic_Police.TrunkPosition = Realistic_Police.TrunkPosition or {}
 
-----------------------------------------------------------------------------
---------------------------- Main Configuration------------------------------
-----------------------------------------------------------------------------

Realistic_Police.Lang = "fr" -- You can choose fr , en , tr , cn 

Realistic_Police.DefaultJob = true -- Default Job Activate/Desactivate (Camera Repairer )

Realistic_Police.TrunkSystem = true -- Do you want to use the trunk system ? 

Realistic_Police.KeyOpenTablet = KEY_I -- Key for open the tablet into a vehicle  

Realistic_Police.WantedMessage = "Individu recherché par les forces de l'ordre" -- Message when you wanted someone with the computer 

Realistic_Police.StungunAmmo = 40 -- Stungun ammo

Realistic_Police.DisableWantedButton = false -- Do you want to disable wanted button

Realistic_Police.CanConfiscateWeapon = true -- If the functionality for confiscate is activate or desactivate

Realistic_Police.UseDefaultArrest = false -- use the default DarkRP arrest system 

Realistic_Police.UseDarkRPNotify = false -- if you want to use the darkrp notification

Realistic_Police.CameraUpdateRate = 0.5 -- Update rate to optimise camera

Realistic_Police.SetModelWhenJail = false -- Set the model when the player is in jail

-- Set the model when the player is in jail
Realistic_Police.ModelWhenJail = { 
    "models/smalls_civilians/pack2/male/hoodie_jeans/male_01_hoodiejeans_pm.mdl",
}

Realistic_Police.AdminRank = { -- Rank Admin 
    ["superadmin"] = true,
    ["admin"] = true, 
}

Realistic_Police.OpenComputer = {
    ["Police Nationale"] = true,
    ["Brigade specialisee de terrain (BST)"] = true,
    ["CRS"] = true,
    ["Brigade anticriminalite (BAC)"] = true,
    ["Brigade de recherche et d'intervention (BRI)"] = true,
    ["Responsable general"] = true,
    ["Commissaire"] = true,
    ["Agent pénitentiaire"] = true,
    ["ERIS"] = true,
    ["Mirador"] = true,
    ["Directeur de la prison"] = true,
    ["Juge"] = true,
}

Realistic_Police.PoliceVehicle = {
    -- ASVP
    ["Voiture ASVP"] = true,

    -- Police Municipale
    ["pm\\_-\\_5008_police_municipale__522021254"] = true,
    ["pm\\_-\\_renault_trafic_police_mnicipale__522021254"] = true,
    ["peugeot_berlingo_police_municipale_198741831"] = true,
    ["Citroen C4 Police Municipale"] = true,
    ["tanmo_rav4_pm"] = true,

    -- Police Nationale
    ["pn\\_-\\_ssuperb20_169767209"] = true,
    ["Renault Megane 4 Estate GT Police Nationale"] = true,
    ["Renault Megane RS Police Nationale"] = true,
    ["audi_q7_police_nationale"] = true,
    ["5008_police"] = true,
    ["loui's_208_police_nationnal"] = true,
    ["Renault Master Police Nationale"] = true,
    ["loui's_skoda_police_nationnal"] = true,
    ["POLICE - Skoda Karoq"] = true,
    ["p.p.\\_-\\_volkswagen_touran_175094757"] = true,

    -- CRS
    ["Moto Police Nationale CRS"] = true,
    ["pn_crs\\_-\\_ren_meg4_175094757"] = true,

    -- BAC
    ["BAC Mercedes E63"] = true,
    ["Passat Bac"] = true,
    ["BAC BMW M5"] = true,
    ["BAC Ford Focus"] = true,
    ["BAC Citroen C4"] = true,
    ["BAC Toyota Prius"] = true,
    ["BAC - Audi S5 2017"] = true,
    ["BAC Audi RS4"] = true,

    -- BRI
    ["Mercedes Sprinter BRI"] = true,
}


Realistic_Police.TrunkPosition["Chevrolet Tahoe - RAID"] = {
    ["Pos"] = Vector(0,0,0),
    ["Ang"] = Angle(0,0,0),
}

-----------------------------------------------------------------------------
------------------------- Computer Configuration-----------------------------
-----------------------------------------------------------------------------
Realistic_Police.MaxReport = 30 -- Max report per persson

Realistic_Police.MaxCriminalRecord = 50 -- Max Criminal Record per persson 

Realistic_Police.MaxReport = 30

Realistic_Police.MaxCriminalRecord = 50

Realistic_Police.Application[1] = {
    ["Name"] = "Internet",
    ["Materials"] = Material("rpt_internet.png"),
    ["Function"] = Realistic_Police.FireFox,
    ["Type"] = "police",
}

Realistic_Police.Application[2] = {
    ["Name"] = "Vidéosurveillance",
    ["Materials"] = Material("rpt_cctv.png"),
    ["Function"] = Realistic_Police.Camera,
    ["Type"] = "police",
}

Realistic_Police.Application[3] = {
    ["Name"] = "Casier judiciaire",
    ["Materials"] = Material("rpt_law.png"),
    ["Function"] = Realistic_Police.CriminalRecord,
    ["Type"] = "police",
}

Realistic_Police.Application[4] = {
    ["Name"] = "Rédiger un rapport",
    ["Materials"] = Material("rpt_cloud.png"),
    ["Function"] = Realistic_Police.ReportMenu,
    ["Type"] = "police",
}

Realistic_Police.Application[5] = {
    ["Name"] = "Consulter les rapports",
    ["Materials"] = Material("rpt_documents.png"),
    ["Function"] = Realistic_Police.ListReport,
    ["Type"] = "police",
}

Realistic_Police.Application[6] = {
    ["Name"] = "Immatriculations",
    ["Materials"] = Material("rpt_listreport.png"),
    ["Function"] = Realistic_Police.License,
    ["Type"] = "police",
}

Realistic_Police.Application[7] = {
    ["Name"] = "Terminal de piratage",
    ["Materials"] = Material("rpt_cmd.png"),
    ["Function"] = Realistic_Police.Cmd,
    ["Type"] = "hacker",
}


-----------------------------------------------------------------------------
--------------------------- Plate Configuration------------------------------
-----------------------------------------------------------------------------

Realistic_Police.PlateActivate = true -- If Module plate is activate

Realistic_Police.LangagePlate = "eu" -- You can choose eu or us

Realistic_Police.PlateConfig["us"] = { 
    ["Image"] = Material("rpt_plate_us.png"), -- Background of the plate 
    ["ImageServer"] = nil, -- Image server or Image of the department 
    ["TextColor"] = Color(24, 55, 66), -- Color Text of the plate 
    ["Country"] = "ARIZONA", -- Country Name 
    ["CountryPos"] = {2, 5}, -- The pos of the text 
    ["CountryColor"] = Color(26, 134, 185), -- Color of the country text 
    ["Department"] = "",  
    ["PlatePos"] = {2, 1.5}, -- Plate Pos 
    ["PlateText"] = false, -- AABCDAA
}

Realistic_Police.PlateConfig["eu"] = { 
    ["Image"] = Material("rpt_plate_eu.png"), -- Background of the plate  
    ["ImageServer"] = Material("rpt_department_eu.png"), -- Image server or Image of the department 
    ["TextColor"] = Color(0, 0, 0, 255), -- Color Text of the plate 
    ["Country"] = "F", -- Country Name 
    ["CountryPos"] = {1.065, 1.4}, -- The pos of the text 
    ["CountryColor"] = Color(255, 255, 255), -- Color of the country text 
    ["Department"] = "06", -- Department
    ["PlatePos"] = {2, 2}, -- Plate Pos 
    ["PlateText"] = true, -- AA-BCD-AA
}

Realistic_Police.PlateVehicle["crsk_alfaromeo_8cspider"] = "us" 

--Realistic_Police.PlateVehicle["class"] = "nameplate"

-----------------------------------------------------------------------------
---------------------------- Trunk Configuration-----------------------------
-----------------------------------------------------------------------------

Realistic_Police.KeyForOpenTrunk = KEY_E -- https://wiki.facepunch.com/gmod/Enums/KEY

Realistic_Police.KeyTrunkHUD = true -- Activate/desactivate the hud of the vehicle 

Realistic_Police.CanOpenTrunk = {
    ["Police Municipale"] = true,
    ["Police Nationale"] = true,
    ["Brigade specialisee de terrain (BST)"] = true,
    ["CRS"] = true,
    ["Brigade anticriminalite (BAC)"] = true,
    ["Brigade de recherche et d'intervention (BRI)"] = true,
    ["Responsable general"] = true,
    ["Commissaire"] = true,
    ["Agent pénitentiaire"] = true,
    ["ERIS"] = true,
    ["Mirador"] = true, 
}

Realistic_Police.VehiclePoliceTrunk = {
 ["pm\\_-\\_5008_police_municipale__522021254"] = true,
    ["pm\\_-\\_renault_trafic_police_mnicipale__522021254"] = true,
    ["peugeot_berlingo_police_municipale_198741831"] = true,
    ["Citroen C4 Police Municipale"] = true,
    ["tanmo_rav4_pm"] = true,

    -- Police Nationale
    ["pn\\_-\\_ssuperb20_169767209"] = true,
    ["Renault Megane 4 Estate GT Police Nationale"] = true,
    ["Renault Megane RS Police Nationale"] = true,
    ["audi_q7_police_nationale"] = true,
    ["5008_police"] = true,
    ["loui's_208_police_nationnal"] = true,
    ["Renault Master Police Nationale"] = true,
    ["loui's_skoda_police_nationnal"] = true,
    ["POLICE - Skoda Karoq"] = true,
    ["p.p.\\_-\\_volkswagen_touran_175094757"] = true,

    -- CRS
    ["pn_crs\\_-\\_ren_meg4_175094757"] = true,

    -- BAC
    ["BAC Mercedes E63"] = true,
    ["Passat Bac"] = true,
    ["BAC BMW M5"] = true,
    ["BAC Ford Focus"] = true,
    ["BAC Citroen C4"] = true,
    ["BAC Toyota Prius"] = true,
    ["BAC - Audi S5 2017"] = true,
    ["BAC Audi RS4"] = true,

    -- BRI
    ["Mercedes Sprinter BRI"] = true,
}

Realistic_Police.MaxPropsTrunk = 30 -- Max props trunk 

Realistic_Police.Trunk["models/props_wasteland/barricade002a.mdl"] = {
    ["GhostPos"] = Vector(0,0,35),
    ["GhostAngle"] = Vector(0,0,0),
}

Realistic_Police.Trunk["models/props_wasteland/barricade001a.mdl"] = {
    ["GhostPos"] = Vector(0,0,30),
    ["GhostAngle"] = Vector(0,0,0),
}

Realistic_Police.Trunk["models/props_junk/TrafficCone001a.mdl"] = {
    ["GhostPos"] = Vector(0,0,16),
    ["GhostAngle"] = Vector(0,0,0),
}

Realistic_Police.Trunk["models/props_c17/streetsign004f.mdl"] = {
    ["GhostPos"] = Vector(0,0,12),
    ["GhostAngle"] = Vector(0,0,0),
}

Realistic_Police.Trunk["models/props_c17/streetsign001c.mdl"] = {
    ["GhostPos"] = Vector(0,0,12),
    ["GhostAngle"] = Vector(0,0,0),
}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- bc4204b147d6bb71ba6a9b733bc1da9726b03905583ed036460097f25123eff4
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 3351b62fbaac881757a12a8cadc7385fd818a17f56ab9dc17e5a1fde70022873

-----------------------------------------------------------------------------
-------------------------- HandCuff Configuration----------------------------
-----------------------------------------------------------------------------

Realistic_Police.MaxDay = 30 -- Max Jail Day 

Realistic_Police.DayEqual = 60 -- 1 day = 60 Seconds 

Realistic_Police.PriceDay = 5000 -- Price to pay with the bailer per day 

Realistic_Police.JailerName = "Centre Pénitentiaire" -- Jailer Name 

Realistic_Police.BailerName = "Bailer Npc" -- Bailer Name 

Realistic_Police.SurrenderKey = KEY_T -- The key for surrender 

Realistic_Police.SurrenderInfoKey = "T" -- The Key 

Realistic_Police.SurrenderActivate = true 

Realistic_Police.CanCuff = {
    ["ASVP"] = true,
    ["Police Municipale"] = true,
    ["Police Nationale"] = true,
    ["Brigade specialisee de terrain (BST)"] = true,
    ["CRS"] = true,
    ["Brigade anticriminalite (BAC)"] = true,
    ["Brigade de recherche et d'intervention (BRI)"] = true,
    ["Responsable general"] = true,
    ["Commissaire"] = true,
    ["Agent pénitentiaire"] = true,
    ["ERIS"] = true,
    ["Mirador"] = true,
    ["DZ Mafia"] = true,
    ["Clan Yoda"] = true,
    ["Habitant"] = false,
}
 
Realistic_Police.CantBeCuff = { -- Job which can't be cuff
    ["Civil Protection"] = false,
    ["Citizen"] = false, 
}

Realistic_Police.CantConfiscate = { -- Job which can't be cuff
    ["gmod_tool"] = true,
    ["weapon_physgun"] = true, 
    ["gmod_camera"] = true, 
    ["weapon_physcannon"] = true, 
    ["weapon_rpt_cuffed"] = true, 
}

-----------------------------------------------------------------------------
-------------------------- Stungun Configuration-----------------------------
-----------------------------------------------------------------------------

Realistic_Police.CantBeStun = { -- Job which can't be cuff
    ["Civil Protection"] = true,
    ["Citizen"] = false, 
}

-----------------------------------------------------------------------------
--------------------------- Camera Configuration-----------------------------
-----------------------------------------------------------------------------

Realistic_Police.CameraHealth = 100 -- Health of the Camera 

Realistic_Police.CameraRestart = 120 -- Camera restart when they don't have humans for repair 

Realistic_Police.CameraRepairTimer = 15 -- Time to repair the camera 10s 

Realistic_Police.CameraBrokeHud = true -- If when a camera was broken the Camera Worker have a Popup on his screen 

Realistic_Police.CameraBroke = true -- if camera broke sometime when a camera repairer is present on the server 

Realistic_Police.DisableBrokeCamera = true -- If you want to disable the broke camera system

Realistic_Police.CameraWorker = { -- Job which can repair the camera 
    ["Camera Repairer"] = true,
    ["ASVP"] = true,
    ["Police Municipale"] = true,
    ["Police Nationale"] = true,
    ["Brigade specialisee de terrain (BST)"] = true,
    ["CRS"] = true,
    ["Brigade anticriminalite (BAC)"] = true,
    ["Brigade de recherche et d'intervention (BRI)"] = true,
    ["Responsable general"] = true,
    ["Commissaire"] = true,
    ["Agent pénitentiaire"] = true,
    ["ERIS"] = true,
    ["Mirador"] = true, 
}

Realistic_Police.CameraGiveMoney = 500 -- Money give when a player repair a camera 

-----------------------------------------------------------------------------
--------------------------- Report Configuration-----------------------------
-----------------------------------------------------------------------------
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 3351b62fbaac881757a12a8cadc7385fd818a17f56ab9dc17e5a1fde70022873

Realistic_Police.JobDeleteReport = { -- Which job can delete Report 
    ["Police Municipale"] = true,
    ["Police Nationale"] = true,
    ["Brigade specialisee de terrain (BST)"] = true,
    ["CRS"] = true,
    ["Brigade anticriminalite (BAC)"] = true,
    ["Brigade de recherche et d'intervention (BRI)"] = true,
    ["Responsable general"] = true,
    ["Commissaire"] = true,
    ["Agent pénitentiaire"] = true,
}

Realistic_Police.JobEditReport = { -- Which job can create / edit report 
    ["Police Nationale"] = true,
    ["Brigade specialisee de terrain (BST)"] = true,
    ["CRS"] = true,
    ["Brigade anticriminalite (BAC)"] = true,
    ["Brigade de recherche et d'intervention (BRI)"] = true,
    ["Responsable general"] = true,
    ["Commissaire"] = true,
}

-----------------------------------------------------------------------------
------------------------ Criminal Record Configuration ----------------------
-----------------------------------------------------------------------------

Realistic_Police.JobDeleteRecord = { -- Which job can delete Criminal Record
    ["Responsable general"] = true,
    ["Commissaire"] = true,
}

Realistic_Police.JobEditRecord = {
    ["Police Nationale"] = true,
    ["BST"] = true,
    ["CRS"] = true,
    ["Brigade anticriminalité (BAC)"] = true,
    ["BRI"] = true,
    ["Responsable général"] = true,
    ["Commissaire"] = true,
}

-----------------------------------------------------------------------------
---------------------------- Fining System ----------------------------------
-----------------------------------------------------------------------------

Realistic_Police.PlayerWanted = false -- if the player is wanted when he doesn't pay the fine 

Realistic_Police.PourcentPay = 10 -- The amount pourcent which are give when the player pay the fine 

Realistic_Police.MaxPenalty = 10 -- Maxe Penalty on the same player 

Realistic_Police.JobCanAddFine = {
    ["ASVP"] = true,
    ["Police Municipale"] = true,
    ["Police Nationale"] = true,
    ["Brigade specialisee de terrain (BST)"] = true,
    ["CRS"] = true,
    ["Brigade anticriminalite (BAC)"] = true,
    ["Brigade de recherche et d'intervention (BRI)"] = true,
    ["Responsable general"] = true,
    ["Commissaire"] = true,
    ["Armurier de la police"] = true,
    ["Habitant"] = false,
}

Realistic_Police.JobCantHaveFine = { -- Which job can't receive fine 
    ["Civil Protection"] = true,
    ["Civil Protection Chief"] = true, 
}

Realistic_Police.VehicleCantHaveFine =
{}

Realistic_Police.FiningPolice[1] = {
    ["Name"] = "Stationnement interdit",
    ["Price"] = 1000,
    ["Vehicle"] = true,
    ["Category"] = "Stationnement",
}

Realistic_Police.FiningPolice[2] = {
    ["Name"] = "Stationnement gênant",
    ["Price"] = 1500,
    ["Vehicle"] = true,
    ["Category"] = "Stationnement",
}

Realistic_Police.FiningPolice[3] = {
    ["Name"] = "Non-respect du feu rouge",
    ["Price"] = 2500,
    ["Vehicle"] = false,
    ["Category"] = "Code de la route",
}

Realistic_Police.FiningPolice[4] = {
    ["Name"] = "Excès de vitesse",
    ["Price"] = 3000,
    ["Vehicle"] = false,
    ["Category"] = "Code de la route",
}

Realistic_Police.FiningPolice[5] = {
    ["Name"] = "Non-respect du STOP",
    ["Price"] = 2500,
    ["Vehicle"] = false,
    ["Category"] = "Code de la route",
}

Realistic_Police.FiningPolice[6] = {
    ["Name"] = "Circulation à contresens",
    ["Price"] = 4000,
    ["Vehicle"] = false,
    ["Category"] = "Code de la route",
}

Realistic_Police.FiningPolice[7] = {
    ["Name"] = "Agression verbale",
    ["Price"] = 5000,
    ["Vehicle"] = false,
    ["Category"] = "Ordre public",
}

Realistic_Police.FiningPolice[8] = {
    ["Name"] = "Usage abusif du klaxon",
    ["Price"] = 1000,
    ["Vehicle"] = false,
    ["Category"] = "Code de la route",
}

Realistic_Police.FiningPolice[9] = {
    ["Name"] = "Conduite dangereuse",
    ["Price"] = 5000,
    ["Vehicle"] = false,
    ["Category"] = "Code de la route",
}

Realistic_Police.FiningPolice[10] = {
    ["Name"] = "Nuisances sonores",
    ["Price"] = 1500,
    ["Vehicle"] = false,
    ["Category"] = "Ordre public",
}

Realistic_Police.FiningPolice[11] = {
    ["Name"] = "Obstruction à la justice",
    ["Price"] = 10000,
    ["Vehicle"] = false,
    ["Category"] = "Ordre public",
}

Realistic_Police.FiningPolice[12] = {
    ["Name"] = "Non-respect de la priorité",
    ["Price"] = 2000,
    ["Vehicle"] = false,
    ["Category"] = "Code de la route",
}

Realistic_Police.FiningPolice[13] = {
    ["Name"] = "Circulation sur un trottoir",
    ["Price"] = 3000,
    ["Vehicle"] = false,
    ["Category"] = "Code de la route",
}

Realistic_Police.FiningPolice[14] = {
    ["Name"] = "Non-respect des distances de sécurité",
    ["Price"] = 1500,
    ["Vehicle"] = false,
    ["Category"] = "Code de la route",
}

Realistic_Police.FiningPolice[15] = {
    ["Name"] = "Non-respect de la priorité aux véhicules d'urgence",
    ["Price"] = 3500,
    ["Vehicle"] = false,
    ["Category"] = "Code de la route",
}

                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 3351b62fbaac881757a12a8cadc7385fd818a17f56ab9dc17e5a1fde70022873




-----------------------------------------------------------------------------
--------------------------- Hacking System ----------------------------------
-----------------------------------------------------------------------------
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- bc4204b147d6bb71ba6a9b733bc1da9726b03905583ed036460097f25123eff4

Realistic_Police.NameOs = "Kobralost" -- The name of the os 

Realistic_Police.ResolveHack = 120 -- Time which the computer will be repair 

Realistic_Police.WordCount = 10 -- How many word the people have to write for hack the computer

Realistic_Police.HackerJob = { -- Which are not able to use the computer without hack the computer 
    ["DZ Mafia"] = true,
    ["Clan Yoda"] = true,
}

Realistic_Police.WordHack = { -- Random Word for hack the computer 
    "run.hack.exe",
    "police.access.hack",
    "rootip64",
    "delete.password", 
    "password.breaker", 
    "run.database.sql", 
    "delete.access", 
    "recompil", 
    "connect.police.system", 
    "datacompil", 
    "username", 
    "mysqlbreaker", 
    "camera.exe",
    "criminal.record.exe",
    "deleteusergroup",
    "license.plate.exe",
    "cameracitizen.exe", 
    "loaddatapublic",
    "internet.exe",
    "reportmenu.exe",
    "listreport.exe",
}

-----------------------------------------------------------------------------
-----------------------------------------------------------------------------
-----------------------------------------------------------------------------
 


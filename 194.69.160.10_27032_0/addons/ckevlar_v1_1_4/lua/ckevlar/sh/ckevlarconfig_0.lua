-- oink.industries
-- lua source: addons/ckevlar_v1_1_4/lua/ckevlar/sh/ckevlarconfig.lua
--[[---------------------------------------------------------------------------
	Making the tables for the config.
---------------------------------------------------------------------------]]
Furnace = {}
Loom = {}
Conveyor = {}
Vest = {}
Box = {}
Blowup = {}
AdvancedKevlarSystem = {}
Furnace.Config = {}
Loom.Config = {}
Conveyor.Config = {}
Vest.Config = {}
Box.Config = {}
Blowup.Config = {}
AdvancedKevlarSystem.Config = {}
--[[---------------------------------------------------------------------------
	Base Config.
---------------------------------------------------------------------------]]

--[[-------------------------------------------------------------------------
Furnace Configuration 
---------------------------------------------------------------------------]]
Furnace.Config.TimeOfBaking = 13 -- time of baking clay
Furnace.Config.CountOfClay = 2 -- the count of clay for baking
Furnace.Config.ShowCircle = true -- true/false show the circle under furnace
Furnace.Config.SoundLevel = 75 -- the sound level
Furnace.Config.Red = 255 -- the red channel
Furnace.Config.Green = 216 -- the green channel
Furnace.Config.Blue = 68 -- the blue channel

 --[[-------------------------------------------------------------------------
 Loom Configuration
 ---------------------------------------------------------------------------]]

Loom.Config.TimeOfBaking = 13 -- time of baking cloth
Loom.Config.CountOfClay = 2 -- the count of cloth for baking
Loom.Config.ShowCircle = true -- true/false show the circle under furnace
Loom.Config.SoundLevel = 55 -- the sound level
Loom.Config.Red = 255 -- the red channel
Loom.Config.Green = 216 -- the green channel
Loom.Config.Blue = 68 -- the blue channel

--[[-------------------------------------------------------------------------
Conveyor Config
---------------------------------------------------------------------------]]
Conveyor.Config.TimeOfBaking = 13 -- time of baking bulletproof vest
Conveyor.Config.CountOfCeramic = 2 -- the count of ceramic for baking
Conveyor.Config.CountOfKevlar = 2 -- the count of kevlar for baking
Conveyor.Config.ShowCircle = true -- true/false show the circle under furnace
Conveyor.Config.SoundLevel = 75 -- the sound level
Conveyor.Config.Red = 255 -- the red channel
Conveyor.Config.Green = 216 -- the green channel
Conveyor.Config.Blue = 68 -- the blue channel

--[[-------------------------------------------------------------------------
Vest Config
---------------------------------------------------------------------------]]
Vest.Config.Ar = 50 -- sets the player armor 

--[[-------------------------------------------------------------------------
Box Config
---------------------------------------------------------------------------]]
Box.Config.VMoney = 50 -- money for one vest
Box.Config.MaxCount = 5 --  maximum capacity in box

--[[-------------------------------------------------------------------------
Blow Config
---------------------------------------------------------------------------]]

Blowup.Config.blabel = false -- true/false entity explosion

--[[-------------------------------------------------------------------------
Upgrade bulletproof vest
---------------------------------------------------------------------------]]

AdvancedKevlarSystem.Config.AddUpgradedVests = false -- true/false add upgraded bulletproof vest if you have script Advanced Kevlar System (Features helmets now) (armor system) 

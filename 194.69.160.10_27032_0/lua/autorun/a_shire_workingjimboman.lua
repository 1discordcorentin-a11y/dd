-- oink.industries
-- lua source: lua/autorun/a_shire_workingjimboman.lua

AddCSLuaFile("autorun/A_SHIRE_WorkingJimboMan.lua")

player_manager.AddValidModel("WorkingJoe", "models/sire/workingjoe.mdl")
list.Set( "PlayerOptionsModel", "WorkingJoe", "models/sire/workingjoe.mdl" )

if SERVER then

	resource.AddFile("materials/models/sire/workingjoe/android_arm.vtf")
	resource.AddFile("materials/models/sire/workingjoe/android_arm.vmt")
	resource.AddFile("materials/models/sire/workingjoe/boot.vtf")
	resource.AddFile("materials/models/sire/workingjoe/boot_normal.vtf")
	resource.AddFile("materials/models/sire/workingjoe/boot.vmt")
	resource.AddFile("materials/models/sire/workingjoe/detail.vtf")
	resource.AddFile("materials/models/sire/workingjoe/eye.vtf")
	resource.AddFile("materials/models/sire/workingjoe/eye.vmt")
	resource.AddFile("materials/models/sire/workingjoe/head.vtf")
	resource.AddFile("materials/models/sire/workingjoe/head_normal.vtf")
	resource.AddFile("materials/models/sire/workingjoe/head.vmt")
	resource.AddFile("materials/models/sire/workingjoe/jacket.vtf")
	resource.AddFile("materials/models/sire/workingjoe/jacket_ao.vtf")
	resource.AddFile("materials/models/sire/workingjoe/jacket_normal.vtf")
	resource.AddFile("materials/models/sire/workingjoe/jacket.vmt")
	resource.AddFile("materials/models/sire/workingjoe/laces.vmt")
	resource.AddFile("materials/models/sire/workingjoe/metal.vtf")
	resource.AddFile("materials/models/sire/workingjoe/metal_normal.vtf")
	resource.AddFile("materials/models/sire/workingjoe/metal.vmt")
	resource.AddFile("materials/models/sire/workingjoe/padding_normal.vtf")
	resource.AddFile("materials/models/sire/workingjoe/shoulderpads.vtf")
	resource.AddFile("materials/models/sire/workingjoe/shoulderpads_normal.vtf")
	resource.AddFile("materials/models/sire/workingjoe/shoulderpads.vmt")
	resource.AddFile("materials/models/sire/workingjoe/trousers.vtf")
	resource.AddFile("materials/models/sire/workingjoe/trousers_normal.vtf")
	resource.AddFile("materials/models/sire/workingjoe/trousers.vmt")
	
	resource.AddFile("models/sire/workingjoe.dx80.vtx")
	resource.AddFile("models/sire/workingjoe.dx90.vtx")
	resource.AddFile("models/sire/workingjoe.phy")
	resource.AddFile("models/sire/workingjoe.sw.vtx")
	resource.AddFile("models/sire/workingjoe.vvd")
	resource.AddFile("models/sire/workingjoe.mdl")

end

-- This here is the shite shoot for the all the working jimbo jammy jam's for them to work in the game of games.
-- A Magnets was here with a shire.

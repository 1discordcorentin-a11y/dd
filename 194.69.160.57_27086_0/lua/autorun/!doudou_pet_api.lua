-- oink.industries
-- lua source: lua/autorun/!doudou_pet_api.lua
-- Doudou Pet: the public API for other addons (DoudouPet.AddCoat / DoudouPet.AddHat, lua/doudou_pet/sh_api.lua).
-- The "!" makes this run before (nearly) every other addon's autorun, so theirs can call it in any load order.
AddCSLuaFile()
AddCSLuaFile("doudou_pet/sh_api.lua")
include("doudou_pet/sh_api.lua")


-- oink.industries
-- lua source: lua/autorun/doudou_pet_autorun.lua
-- Doudou Pet (nickeno): loads the shared settings, commands, menus and the HUD.
-- The cat herself is lua/entities/doudou_pet, the toys are doudou_yarn / doudou_bowl / doudou_box,
-- the laser pointer is lua/weapons/weapon_doudou_laser.lua, the cat shelter (adopting) lua/entities/doudou_shelter.lua
AddCSLuaFile()
AddCSLuaFile("doudou_pet/sh_api.lua")
AddCSLuaFile("doudou_pet/sh_config.lua")
AddCSLuaFile("doudou_pet/sh_properties.lua")
AddCSLuaFile("doudou_pet/cl_ui.lua")
AddCSLuaFile("doudou_pet/cl_looks.lua")
AddCSLuaFile("doudou_pet/cl_rig.lua")
AddCSLuaFile("doudou_pet/cl_carry.lua")
AddCSLuaFile("doudou_pet/cl_car.lua")
AddCSLuaFile("doudou_pet/cl_scratcher.lua")
AddCSLuaFile("doudou_pet/cl_shop.lua")

include("doudou_pet/sh_api.lua")     -- other addons' coats + hats (normally loaded already: !doudou_pet_api.lua)
include("doudou_pet/sh_config.lua")
include("doudou_pet/sh_properties.lua")

-- other addons' coats + hats, the easy way: every lua/doudou_pet/coats/*.lua in any addon is loaded here, on both
-- sides, right after the settings (so DoudouPet.AddCoat / AddHat are ready). A broken one doesn't stop the pet
do
    local files = file.Find("doudou_pet/coats/*.lua", "LUA") or {}
    table.sort(files)
    for _, f in ipairs(files) do
        local path = "doudou_pet/coats/" .. f
        if SERVER then AddCSLuaFile(path) end
        local ok, err = pcall(include, path)
        if not ok then ErrorNoHalt("[Doudou Pet] " .. path .. ": " .. tostring(err) .. "\n") end
    end
end

if SERVER then
    include("doudou_pet/sv_commands.lua")
    include("doudou_pet/sv_carry.lua")
    include("doudou_pet/sv_car.lua")
    include("doudou_pet/sv_scratcher.lua") -- the scratching post (scratching, the pom-pom, up on top)
    include("doudou_pet/sv_shop.lua")    -- darkrp shop, her home, permadeath, the cat shelter
else
    include("doudou_pet/cl_looks.lua")   -- coats + hats (her look)
    include("doudou_pet/cl_rig.lua")     -- arm posing
    include("doudou_pet/cl_carry.lua")   -- her in someone's arms
    include("doudou_pet/cl_car.lua")     -- her riding along in the car
    include("doudou_pet/cl_scratcher.lua") -- her jump up onto the scratching post + her claws on its rope
    include("doudou_pet/cl_ui.lua")
    include("doudou_pet/cl_shop.lua")    -- the cat shelter's menu
end


-- oink.industries
-- lua source: addons/lovelyhud_3815969643/lua/lovelyhud/cl_weaponicons.lua
--[[
    lovelyHud – Weapon icons
    Every weapon gets the icon of its kind: all pistols share the pistol icon, and so on.
    The kind is guessed from the class, words in the class name, the hold type and the ammo.
]]

-- Weapons we know by name (HL2, GMod, DarkRP)
local CLASSES = {
    weapon_pistol = "pistol", weapon_357 = "pistol", weapon_alyxgun = "pistol",
    weapon_smg1 = "smg", weapon_ar2 = "rifle", weapon_shotgun = "shotgun",
    weapon_crossbow = "sniper", weapon_rpg = "launcher",
    weapon_frag = "grenade", weapon_slam = "grenade",
    weapon_crowbar = "crowbar", weapon_stunstick = "stunstick",
    weapon_physcannon = "physics", weapon_physgun = "physics",
    gmod_tool = "tool", gmod_camera = "camera", weapon_fists = "hands", weapon_medkit = "medkit",

    -- DarkRP
    keys = "keys", pocket = "pocket", stunstick = "stunstick",
    arrest_stick = "handcuffs", unarrest_stick = "unlock",
    door_ram = "ram", lockpick = "lockpick", weaponchecker = "checker",
    weapon_keypadchecker = "keypad", med_kit = "medkit",
}

-- Words in class names of addons (RP tools, M9K, CW 2.0, TFA, ...). Checked in this order.
local KEYWORDS = {
    { "unarrest", "unlock" }, { "arrest", "handcuffs" }, { "cuff", "handcuffs" },
    { "stun", "stunstick" }, { "taser", "stunstick" }, { "nightstick", "stunstick" }, { "baton", "stunstick" },
    { "riot", "shield" }, { "shield", "shield" },
    { "door_ram", "ram" }, { "battering", "ram" },
    { "lockpick", "lockpick" }, { "keypad", "keypad" }, { "cracker", "keypad" },
    { "checker", "checker" }, { "pocket", "pocket" }, { "crowbar", "crowbar" },
    { "sniper", "sniper" }, { "awp", "sniper" }, { "scout", "sniper" }, { "barrett", "sniper" }, { "crossbow", "sniper" },
    { "shotgun", "shotgun" }, { "spas", "shotgun" }, { "xm1014", "shotgun" },
    { "pistol", "pistol" }, { "deagle", "pistol" }, { "glock", "pistol" }, { "revolver", "pistol" }, { "usp", "pistol" }, { "magnum", "pistol" },
    { "smg", "smg" }, { "mp5", "smg" }, { "mp7", "smg" }, { "uzi", "smg" }, { "p90", "smg" }, { "mac10", "smg" },
    { "rifle", "rifle" }, { "ak47", "rifle" }, { "m4a1", "rifle" }, { "famas", "rifle" }, { "galil", "rifle" },
    { "rpg", "launcher" }, { "launcher", "launcher" }, { "rocket", "launcher" },
    { "grenade", "grenade" }, { "frag", "grenade" }, { "c4", "grenade" }, { "bomb", "grenade" },
    { "knife", "melee" }, { "machete", "melee" }, { "katana", "melee" }, { "sword", "melee" },
    { "fist", "hands" }, { "hands", "hands" },
    { "medkit", "medkit" }, { "med_kit", "medkit" },
    { "wrench", "tool" }, { "repair", "tool" },
    { "camera", "camera" }, { "physgun", "physics" },
}

local HOLDTYPES = {
    pistol = "pistol", revolver = "pistol", duel = "pistol",
    smg = "smg", ar2 = "rifle", shotgun = "shotgun", crossbow = "sniper", rpg = "launcher",
    grenade = "grenade", slam = "grenade", melee = "melee", melee2 = "melee", knife = "melee",
    fist = "hands", normal = "hands", passive = "hands", magic = "hands",
    physgun = "physics", camera = "camera",
}

local AMMO = {
    pistol = "pistol", ["357"] = "pistol", smg1 = "smg", ar2 = "rifle", buckshot = "shotgun",
    sniperround = "sniper", sniperpenetratedround = "sniper", xbowbolt = "sniper",
    rpg_round = "launcher", smg1_grenade = "launcher", grenade = "grenade", slam = "grenade",
}

local function Kind(class, hold, ammoName)
    class = string.lower(class)
    if CLASSES[class] then return CLASSES[class] end

    for _, word in ipairs(KEYWORDS) do
        if string.find(class, word[1], 1, true) then return word[2] end
    end

    hold = string.lower(hold or "")
    if HOLDTYPES[hold] then return HOLDTYPES[hold] end

    if ammoName and AMMO[string.lower(ammoName)] then return AMMO[string.lower(ammoName)] end

    return "generic"
end

local materials = {}
local byClass = {}

local function Icon(kind)
    materials[kind] = materials[kind] or Material("lovelyhud/weapons/" .. kind .. ".png", "smooth mips")
    return materials[kind]
end

-- Icon material for a weapon (twice as wide as tall)
function LovelyHud.WeaponIcon(wep)
    local class = wep:GetClass()
    local kind = byClass[class]
    if not kind then
        local ammo = wep:GetPrimaryAmmoType()
        kind = Kind(class, wep.GetHoldType and wep:GetHoldType(), ammo > 0 and game.GetAmmoName(ammo))
        byClass[class] = kind
    end
    return Icon(kind)
end

-- What killed someone (kill feed): props, cars, fire and the world get their own icons
local KILLERS = {
    suicide = "skull", worldspawn = "skull", trigger_hurt = "skull", func_door = "skull", func_door_rotating = "skull",
    prop_physics = "prop", prop_physics_multiplayer = "prop", prop_physics_respawnable = "prop",
    prop_ragdoll = "prop", func_physbox = "prop", func_physbox_multiplayer = "prop", func_pushable = "prop",
    entityflame = "fire", env_fire = "fire",
    env_explosion = "explosion", npc_satchel = "explosion", npc_tripmine = "explosion",
    npc_grenade_frag = "grenade", grenade_ar2 = "launcher", rpg_missile = "launcher",
    crossbow_bolt = "sniper", prop_combine_ball = "rifle",
}

-- Icon for the class of a weapon or anything else that can kill (it doesn't have to exist)
function LovelyHud.KillIcon(class)
    class = string.lower(class or "")
    local kind = byClass["kill:" .. class]
    if not kind then
        if KILLERS[class] then
            kind = KILLERS[class]
        elseif string.find(class, "vehicle", 1, true) or string.find(class, "^gmod_sent_") or string.find(class, "^sim_fphys") then
            kind = "car"
        elseif class == "" or string.find(class, "^npc_") or string.find(class, "^func_") or string.find(class, "^trigger_") then
            kind = "skull"
        else
            -- a weapon: its stored data says how it's held and what it shoots
            local stored = weapons.GetStored(class)
            kind = Kind(class, stored and stored.HoldType, stored and stored.Primary and stored.Primary.Ammo)
        end
        byClass["kill:" .. class] = kind
    end
    return Icon(kind)
end


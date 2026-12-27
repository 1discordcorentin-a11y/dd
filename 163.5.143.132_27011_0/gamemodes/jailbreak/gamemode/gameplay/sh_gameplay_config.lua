-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/gameplay/sh_gameplay_config.lua
-- Gameplay rules added 2026-12-15 (user requests). Every tunable value of gamemode/gameplay/ and of the squad ping.
JailBreak.GameplayConfig = {
    -- Chance (0..1) that a guard drops a keycard on the floor when he dies
    keycardDropChance = 0.15,

    -- Kevlar every guard spawns with, at round start and at each respawn (user 2026-12-23). 100 = full, 50 = vest only, 0 = none.
    -- From bodygroups.heavyKevlarAt on, the guard also wears the heavy armor of his model.
    guardKevlar = 100,

    -- Weapons on the floor INSIDE the prison zone (escape/sv_prison_zone.lua) disappear after this many seconds
    -- (user rule 2026-12-21). Every drop counts: G, death, handcuffs. Outside the prison: dropDespawn (180 s).
    -- nil or 0 = off. Map edit spawner weapons are never removed by this.
    prisonDespawn = 10,
    prisonDespawnTools = false, -- true = escape tools (lockpick, crowbar, cutter, hammer, bomb) too, not only firearms

    -- Helmet (gameplay/sv_helmet.lua, user rule 2026-12-20): head only. The first head bullet deals 0 damage
    -- and takes the helmet off, except from the weapons listed in pierceWeapons (they go through).
    helmet = {
        pierceWeapons = {
            arccw_ur_deagle = true, -- Desert Eagle
            arccw_ur_aw = true,     -- AW sniper
        },
        pierceKill = true, -- a piercing head shot always kills (false = it only deals its normal damage)
        -- "ting", one picked at random (HL2 ricochets, placeholders for a custom sound)
        sounds = { "weapons/fx/rics/ric1.wav", "weapons/fx/rics/ric2.wav", "weapons/fx/rics/ric3.wav", "weapons/fx/rics/ric4.wav", "weapons/fx/rics/ric5.wav" },
        -- The helmet really falls off (user 2026-12-23, gameplay/cl_helmet_drop.lua): client side only, no server entity,
        -- no collision with players, cannot be picked up. Made from the victim's own model (helmetMaterials of
        -- bodygroups.models below), so a model without helmetMaterials drops nothing.
        drop = {
            life = 8,       -- seconds on the floor before it is gone
            fade = 1,       -- of which the last seconds fade out
            max = 12,       -- falling helmets at once on a client (the oldest goes)
            speed = 160,    -- push along the bullet
            up = 150,       -- push up
            gravity = 600,
            bounce = 0.35,  -- speed kept on each bounce
        },
    },

    -- Playermodel bodygroups (gameplay/sv_bodygroups.lua), per model, looked up by bodygroup NAME.
    -- { a, b } = submodel index when the player HAS it, submodel index when he does NOT.
    -- A model missing from this list (or a bodygroup missing from the model) is left alone.
    bodygroups = {
        heavyKevlarAt = 51, -- from this Kevlar on, "heavy" is added ON TOP of "kevlar" (user 2026-12-20). nil = never
        models = {
            -- Prisoner 106 (Trepang2): submodel 1 = the item shown
            ["models/trepang/playerm/prisoner106.mdl"] = {
                always = { Goggles = 0, Headset = 0, Visor = 0 }, -- red goggles shown, no headset, no visor (user 2026-12-20)
                helmet = { Helmet = { 1, 0 } },              -- 2 = ronin mask
                kevlar = { Vest = { 1, 0 } },                -- Kevlar > 0 (2 = armor_1)
                heavy  = { ["Heavy Armor"] = { 1, 0 } },
                heals  = { Pouches = { 1, 0 } },             -- cigarettes or painkillers on him
                ammo   = { Ammo = { 1, 0 } },                -- spare ammo for a carried weapon
                helmetMaterials = { "mi_soldierhelmetbase" }, -- also on Headset, which the copy hides
            },
            -- IGB 106 (Trepang2 Subject 106 pack) = guards (user 2026-12-23): submodel 1 = the item shown
            ["models/tpang/playerm/igb106.mdl"] = {
                -- radio headset + mic (guard look), no goggles, no glowsticks; holster hidden because our own
                -- holstered pistols are drawn on the thighs (loadout/cl_weapon_holsters.lua); kneepads shown
                always = { Headset = 1, Microphone = 1, Goggles = 0, Glowsticks = 0, Holster = 1, Kneepads = 1 },
                helmet = { Helmet = { 1, 0 } },
                kevlar = { ["Bullet-Proof Vest"] = { 1, 0 } },
                heavy  = { ["Heavy Armor"] = { 1, 0 } },
                heals  = { Pouches = { 1, 0 } },
                ammo   = { Mags = { 1, 0 } },
                helmetMaterials = { "mi_soldierhelmetbase" }, -- also on Headset/Mic/Goggles, hidden in the copy. What the falling helmet keeps (sv_helmet / cl_helmet_drop)
            },
            -- UA Marcus (Urban Assault): the other way round, submodel 0 = shown, 1 = removed (user 2026-12-20)
            ["models/urbanassault/ua_marcus.mdl"] = {
                always = { Goggles = 0 },                    -- goggles kept on the escaped (user 2026-12-20)
                helmet = { Helmet = { 0, 1 } },
                kevlar = { Vest = { 0, 1 }, Gear = { 0, 1 } }, -- vest and gear go away together at 0 Kevlar
                ammo   = { Mags = { 0, 1 } },
                helmetMaterials = { "usmc_lenses_sp_col", "band", "headset_b" }, -- read in the .mdl: names are misleading
            },
        },
    },

    -- Squad pings (squad/sv_ping.lua, squad/cl_ping.lua). Key: client convar jb_ping_key (mouse wheel click by default)
    ping = {
        range = 6000,      -- units
        life = 4,          -- seconds a ping stays (user 2026-12-16: 8 was too long)
        perPlayer = 1,     -- active pings per player, a new one replaces the old one (user rule)
        cooldown = 0.4,    -- seconds between two pings of the same player
        snapRadius = 40,
        -- The ping fades out when the crosshair gets close to it, so it never hides a player behind it
        fadeNear = 30,     -- pixels from the screen center: almost invisible
        fadeFar = 140,     -- pixels from the screen center: fully visible
        fadeMin = 0.12,    -- alpha when the crosshair is on it   -- a ping next to an object (on the floor around it) pings the object
        sound = "buttons/blip1.wav", -- placeholder, to replace with a custom sound
    },
}


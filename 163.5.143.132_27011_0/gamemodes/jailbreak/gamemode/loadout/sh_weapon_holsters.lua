-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/loadout/sh_weapon_holsters.lua
-- Tuning of the holstered weapons drawn on players (loadout/cl_weapon_holsters.lua).
-- Server convars, replicated to every client and saved by the server (FCVAR_ARCHIVE):
-- type them in the console as the host of a listen server (or in the server console / server.cfg
-- on a dedicated server), the values stay after a restart and every player sees the same thing.
-- Values below are only the defaults for a fresh server.
-- One setting per place, valid for every weapon: both hips share the same three values (mirrored).
-- The differences between weapon models are handled once and for all by HolsterAnchors below.

-- Point of each world model that is put on the holster, in model units (x = barrel, y = left, z = top).
-- Needed because the packs' models have their origin at the player's eyes and no usable bounds: without it
-- two pistols ended up to 6 units apart with the same settings. Measured on the models (first animation frame).
--   handguns: the trigger, so every grip hangs at the same height
--   heavy weapons: middle of the length, outer face of the receiver
-- A class that is not listed uses the centre of its model bounds (fine for HL2 weapons).
JailBreak.HolsterAnchors = {
    arccw_ur_m1911  = Vector(14.3, -2.5, -3.5),
    arccw_ur_deagle = Vector(15.0, -2.5, -3.5),
    arccw_ur_329    = Vector(12.9, -2.7, -3.5),

    arccw_ur_mp5    = Vector(11.7, -1.2, -6.0),
    arccw_ur_ak     = Vector(16.0, -1.0, -5.5),
    arccw_ur_g3     = Vector(14.5, -0.4, -5.8),
    arccw_ur_aw     = Vector(20.0, -1.6, -6.5),
    arccw_ur_spas12 = Vector(15.8, -2.0, -6.3),
    arccw_ur_db     = Vector(15.7,  0.4, -6.5),

    weapon_jb_taser = Vector(0, 1, -1.2), -- trigger
}

-- World models whose barrel points along -y instead of x (measured on the idle animation)
JailBreak.HolsterTurned = { weapon_jb_taser = true }

JailBreak.HolsterConVars = {
    -- Heavy weapon on the back
    { "jb_holster_back_depth", "9",    "Back weapon: distance behind the spine" },
    { "jb_holster_back_up",    "3",    "Back weapon: height above the upper spine" },
    { "jb_holster_back_side",  "0",    "Back weapon: sideways shift (positive = right)" },
    { "jb_holster_back_tilt",  "0.55", "Back weapon: lean of the barrel towards the right shoulder (0 = straight)" },
    { "jb_holster_back_kevlar_depth", "2", "Back weapon: extra distance when the player wears a Kevlar vest" },
    { "jb_holster_back_heavy_depth",  "4", "Back weapon: extra distance with the heavy armour (replaces the vest value)" },
    { "jb_holster_back_down",  "1",    "Back weapon: 1 = barrel down, 0 = barrel up" },
    -- Handguns on the hips: same values for both sides, the right one mirrors the left one.
    -- New names on purpose (2026-12-21): the old jb_holster_left_* / right_* values compensated the model origins.
    { "jb_holster_hip_down", "6",   "Handguns: height of the trigger below the hip joint (negative = higher)" },
    { "jb_holster_hip_out",  "3.5", "Handguns: distance outwards from the hip" },
    { "jb_holster_hip_fwd",  "-1",  "Handguns: distance towards the front" },
}

for _, c in ipairs(JailBreak.HolsterConVars) do
    CreateConVar(c[1], c[2], { FCVAR_ARCHIVE, FCVAR_REPLICATED }, c[3])
end

if SERVER then
    -- jb_holster_print: lists the current values (to copy them as defaults above)
    concommand.Add("jb_holster_print", function(ply)
        if IsValid(ply) and not ply:IsSuperAdmin() then return end
        for _, c in ipairs(JailBreak.HolsterConVars) do
            local line = string.format("%s %s", c[1], GetConVar(c[1]):GetString())
            if IsValid(ply) then ply:PrintMessage(HUD_PRINTCONSOLE, line) else print(line) end
        end
    end)
end


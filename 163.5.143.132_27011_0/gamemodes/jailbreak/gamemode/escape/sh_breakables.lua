-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/escape/sh_breakables.lua
-- NOTIFY_* only exist on the client in GMod: define them on the server too (same values),
-- so server code can say which kind of notification to show.
NOTIFY_GENERIC = NOTIFY_GENERIC or 0
NOTIFY_ERROR = NOTIFY_ERROR or 1
NOTIFY_UNDO = NOTIFY_UNDO or 2
NOTIFY_HINT = NOTIFY_HINT or 3
NOTIFY_CLEANUP = NOTIFY_CLEANUP or 4

-- Escape obstacles that tools can break. Placed in Hammer as a prop_dynamic (any model) with
-- globalname "breakable <type>", e.g. "breakable bars". Replaced by jb_breakable at map start.
--   tool  : SWEP class that breaks it (nil = only the bomb)
--   hits  : tool hits needed
--   model : placeholder model for the test command jb_spawnbreakable
JailBreak.Breakables = {
    bars  = { name = "Barreaux",      tool = "weapon_jb_crowbar", hits = 6, model = "models/props_building_details/Storefront_Template001a_Bars.mdl" },
    fence = { name = "Grillage",      tool = "weapon_jb_cutter",  hits = 3, model = "models/props_c17/fence01a.mdl" },
    plate = { name = "Plaque",        tool = "weapon_jb_hammer",  hits = 5, model = "models/props_phx/construct/metal_plate1.mdl" },
    gate  = { name = "Grande porte",  tool = nil,                 hits = 0, model = "models/props_lab/blastdoor001c.mdl" },
}

JailBreak.EscapeConfig = {
    repairDelay = 20,   -- seconds after breaking before guards can repair it (a repair kit skips it)
    repairObstacles = 1, -- obstacles rebuilt before the repair tool breaks (technician class: more, classes/sh_classes.lua)
    repairTime = 4,     -- seconds holding left click with the repair tool (weapon_jb_repair)
    -- Obstacle types the repair tool can rebuild
    repairable = { bars = true, fence = true, plate = true, gate = true },
    lockpickTime = 4,   -- seconds holding left click to pick a lock
    lockpickBreakChance = 0.25, -- chance the lockpick breaks after a success
    bombPlantTime = 4,    -- seconds holding left click to plant the bomb alone
    bombPlantTimeDuo = 2, -- same, while a teammate helps (holds E on the same obstacle)
    bombHelpRange = 110,  -- how close to the obstacle the helper must be (units from his eyes)
    bombTimer = 5,      -- seconds between planting and the explosion
    bombDamage = 90,    -- player damage at the center of the blast
    bombRadius = 200,
    staffRepairReach = 400, -- units: an admin on duty repairs the obstacle he looks at with E (moderation/sv_duty_actions.lua)
}

-- Obstacle a player looks at, broken or not. A broken one is in COLLISION_GROUP_DEBRIS: the engine makes a trace go
-- through it unless its mask has CONTENTS_DEBRIS, which the default mask (MASK_SOLID) does not. MASK_SHOT_HULL has it.
-- Exact line first, then a small box: between two bars or in the mesh of a fence the line touches nothing.
function JailBreak:AimedObstacle(ply, reach)
    local start = ply:GetShootPos()
    local t = { start = start, endpos = start + ply:GetAimVector() * reach, filter = ply, mask = MASK_SHOT_HULL }
    local ent = util.TraceLine(t).Entity
    if IsValid(ent) and ent:GetClass() == "jb_breakable" then return ent end
    t.mins, t.maxs = Vector(-4, -4, -4), Vector(4, 4, 4)
    ent = util.TraceHull(t).Entity
    if IsValid(ent) and ent:GetClass() == "jb_breakable" then return ent end
end


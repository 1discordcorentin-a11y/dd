-- oink.industries
-- lua source: addons/ld_amnesiques/lua/medinjector/sh_substances.lua
--[[---------------------------------------------------------------------------
    medinjector — Substance catalogue

    CATALOGUE RULE: no substance must grant an advantage.
    No speed boost, no improved jump, no privileged vision, no genuine
    healing. A syringe is meant to cripple, to hurt or to kill — never to
    make someone stronger.

    Two exceptions, and only two:
      antidote  purges effects (it's the counter, not a bonus)
      adrenal   PURELY visual stimulant feeling + very slow regeneration

    SHARED metadata only. The behaviour lives in sv_effects.lua (server) and
    cl_effects.lua (rendering), both indexed by `id`.

    Fields:
      id       internal key, used as network reference (index in Order)
      name     label shown in the menu
      desc     one-line explanation
      color    colour of the liquid in the syringe AND of the menu dot
      duration effect duration in seconds (0 = instant)
      hostile  true => subject to Config.RestrictedGroups
      icon     character shown in place of an icon (the menu stays standalone)
-----------------------------------------------------------------------------]]

MedInjector = MedInjector or {}
MedInjector.Substances = {}

-- The order of this table IS the menu order and the index sent over the
-- network. Never reorder without bumping the version: a desynchronised client
-- would inject the wrong substance. Additions go AT THE END.
MedInjector.Order = {
    "antidote", "adrenal",
    "hallucino", "vertigo", "blind", "confusion",
    "photophobia", "tinnitus", "amnesia",
    "sedative", "paralytic", "convulsion",
    "neurotoxin", "caustic", "hemorrhage", "lethal",
}

local function add(id, data)
    data.id = id
    MedInjector.Substances[id] = data
end

--- The only two non-hostile substances ---------------------------------------

add("antidote", {
    name     = "Antidote",
    desc     = "Purges every active effect, whatever it is. Does not heal.",
    color    = Color(230, 230, 230),
    duration = 0,
    hostile  = false,
    icon     = "*",
})

add("adrenal", {
    name     = "Adrenaline",
    desc     = "Jittery feeling, heightened vision. Regenerates very slowly. No physical gain.",
    color    = Color(255, 140, 40),
    duration = 24,
    hostile  = false,
    icon     = "!",
})

--- Perception ----------------------------------------------------------------

add("hallucino", {
    name     = "Hallucinogen",
    desc     = "Saturated colours, rippling, distorted perception.",
    color    = Color(190, 90, 255),
    duration = 30,
    hostile  = true,
    icon     = "~",
})

add("vertigo", {
    name     = "Vertigo",
    desc     = "The horizon tips and spins. Nausea, drifting aim.",
    color    = Color(150, 200, 120),
    duration = 22,
    hostile  = true,
    icon     = "@",
})

add("blind", {
    name     = "Blinding agent",
    desc     = "Total loss of sight for the whole duration.",
    color    = Color(245, 245, 200),
    duration = 10,
    hostile  = true,
    icon     = "0",
})

add("confusion", {
    name     = "Disorienting agent",
    desc     = "Reverses the movement controls.",
    color    = Color(120, 255, 200),
    duration = 15,
    hostile  = true,
    icon     = "?",
})

add("photophobia", {
    name     = "Photophobia",
    desc     = "The eyes can no longer bear light. Outside, you see nothing at all.",
    color    = Color(255, 240, 170),
    duration = 25,
    hostile  = true,
    icon     = "+",
})

add("tinnitus", {
    name     = "Tinnitus",
    desc     = "The world muffles, a ringing sets in. You can't hear orders anymore.",
    color    = Color(180, 170, 255),
    duration = 25,
    hostile  = true,
    icon     = ")",
})

add("amnesia", {
    name     = "Amnesia",
    desc     = "No name, no job, no bearings. You no longer know who is who.",
    color    = Color(150, 150, 165),
    duration = 40,
    hostile  = true,
    icon     = "&",
})

--- Immobilisation ------------------------------------------------------------

add("sedative", {
    name     = "Sedative",
    desc     = "Vision darkens then closes. Heavy, sluggish movement.",
    color    = Color(90, 90, 160),
    duration = 18,
    hostile  = true,
    icon     = "z",
})

add("paralytic", {
    name     = "Paralytic",
    desc     = "Slows you down heavily, then immobilises completely.",
    color    = Color(200, 200, 90),
    duration = 12,
    hostile  = true,
    icon     = "-",
})

add("convulsion", {
    name     = "Convulsant",
    desc     = "Uncontrollable spasms: the view jerks, the hands drop everything.",
    color    = Color(255, 90, 160),
    duration = 16,
    hostile  = true,
    icon     = "%",
})

--- Pain and death ------------------------------------------------------------

add("neurotoxin", {
    name     = "Neurotoxin",
    desc     = "Continuous pain: tremors, pulsing vision, damage.",
    color    = Color(140, 255, 80),
    duration = 20,
    hostile  = true,
    icon     = "x",
})

add("caustic", {
    name     = "Caustic agent",
    desc     = "Internal burn: fast damage, red screen.",
    color    = Color(255, 60, 60),
    duration = 10,
    hostile  = true,
    icon     = "^",
})

add("hemorrhage", {
    name     = "Anticoagulant",
    desc     = "Haemorrhage: damage accelerates, the view drains of colour.",
    color    = Color(120, 20, 30),
    duration = 24,
    hostile  = true,
    icon     = "v",
})

add("lethal", {
    name        = "Lethal injection",
    desc        = "Faintness for the chosen duration, then collapse and death.",
    color       = Color(20, 20, 20),
    duration    = 5,
    hostile     = true,
    icon        = "#",
    -- A "permanent" death makes no sense: the effect necessarily ends in
    -- death. Permanent mode is therefore forbidden on this substance.
    noPermanent = true,
})

--- Applying the configured durations -----------------------------------------

-- The durations above are only fallback values: the Config.Durations table is
-- authoritative. A substance can be set to PERMANENT (-1) there, in which case
-- it never stops on its own.
for id, sub in pairs(MedInjector.Substances) do
    local configured = MedInjector.Config.Durations[id]
    if configured ~= nil then
        sub.duration = configured
    end
end

--- Does this substance last indefinitely?
-- @param sub table substance
-- @return boolean
function MedInjector.IsPermanent(sub)
    return sub ~= nil and sub.duration ~= nil and sub.duration < 0
end

--- Duration label, for the menu.
-- @param sub table substance
-- @return string
function MedInjector.DurationLabel(sub)
    if not sub then return "" end
    if MedInjector.IsPermanent(sub) then return "permanent" end
    if sub.duration <= 0 then return "instant" end
    return math.Round(sub.duration) .. " s"
end

--- Helpers -------------------------------------------------------------------

--- Returns the substance matching a network index.
-- @param index number index in MedInjector.Order (1-based)
-- @return table|nil
function MedInjector.GetByIndex(index)
    local id = MedInjector.Order[index]
    return id and MedInjector.Substances[id] or nil
end

--- Returns the network index of a substance.
-- @param id string
-- @return number|nil
function MedInjector.GetIndex(id)
    for i, key in ipairs(MedInjector.Order) do
        if key == id then return i end
    end
    return nil
end

--- Is a player allowed to use this substance?
-- @param ply Player
-- @param sub table substance
-- @return boolean
function MedInjector.CanUse(ply, sub)
    if not IsValid(ply) or not sub then return false end
    if not sub.hostile then return true end

    local restricted = MedInjector.Config.RestrictedGroups
    if not restricted or table.Count(restricted) == 0 then return true end

    return restricted[ply:GetUserGroup()] == true
end


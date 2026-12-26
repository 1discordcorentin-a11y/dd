-- oink.industries
-- lua source: addons/lbdh_radio_appui/lua/lbdh_radio_appui/sh_config.lua
LBDH_RadioAppui = LBDH_RadioAppui or {}

LBDH_RadioAppui.Config = {
    --[[ Qui ]]-------------------------------------------------------------

    -- Jobs radio, par `command` de jobs.lua (spécialités d'escouade).
    JobCommands = {
        ["specialite_us_radio"]   = true,
        ["specialite_all_funker"] = true,
    },

    -- Les jumelles classiques reçues par un radio (kit, F4, admin) sont
    -- remplacées par les jumelles d'appui. Rien à changer dans les kits.
    AutoUpgrade = true,
    Upgrade = {
        ["weapon_rpw_binoculars"]         = true,
        ["weapon_rpw_binoculars_vintage"] = true,
        ["weapon_rpw_binoculars_scout"]   = true,
    },

    MaxRange = 25000, -- portée de la visée (unités, ~600 m)

    --[[ Cible d'artillerie [R] ]]-----------------------------------------

    CibleDuree    = 300, -- secondes d'affichage d'une cible
    CibleCooldown = 5,   -- secondes entre deux désignations d'un même radio
    CiblesMax     = 6,   -- cibles simultanées par camp (une par radio)

    --[[ Fumigène [E maintenu] ]]-----------------------------------------

    FumiMaintien  = 1,    -- secondes à maintenir E pour confirmer l'appel
    FumiCooldown  = 180,  -- secondes entre deux frappes d'un même radio
    FumiDelai     = 8,    -- secondes entre l'appel et les premiers impacts
    FumiVagues    = 4,    -- vagues de fumée successives...
    FumiIntervalle = 14,  -- ...espacées de tant de secondes (un nuage dure ~15 s)
    FumiNuages    = 4,    -- nuages par vague
    FumiRayon     = 380,  -- dispersion autour du point visé (unités)
    FumiEntite    = "arc9_smoke_cloud", -- le nuage des grenades fumigènes ARC9
    FumiPrevenir  = 3000, -- les alliés à moins de tant du point sont prévenus
}

-- Camp d'un joueur : champ `side` du job ("US" / "ALL"), ou nil.
function LBDH_RadioAppui.Camp(ply)
    if not IsValid(ply) then return nil end
    local job = RPExtraTeams and RPExtraTeams[ply:Team()]
    return job and job.side or nil
end

function LBDH_RadioAppui.EstRadio(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    local job = RPExtraTeams and RPExtraTeams[ply:Team()]
    return job ~= nil and LBDH_RadioAppui.Config.JobCommands[job.command or ""] == true
end

-- Artilleur : spécialité Artillerie / Artillery (les 4 paliers).
function LBDH_RadioAppui.EstArtilleur(ply)
    if not IsValid(ply) then return false end
    local job = RPExtraTeams and RPExtraTeams[ply:Team()]
    local groupe = job and job.specialityGroup
    return isstring(groupe) and string.find(groupe, "artil", 1, true) ~= nil
end


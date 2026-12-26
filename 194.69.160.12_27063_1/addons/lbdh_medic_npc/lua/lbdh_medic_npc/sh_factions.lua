-- oink.industries
-- lua source: addons/lbdh_medic_npc/lua/lbdh_medic_npc/sh_factions.lua
-- ============================================================
-- LBDH - PNJ Poste de secours : camp et médecins
--
-- "Camp" = la faction du joueur, au sens de lbdh_chat_factions
-- ("us" / "german"), qui lit lui-même FriendlyNamesConfig
-- (addon faction_playername). On ne redéfinit pas la liste des
-- régiments ici : une seule source de vérité pour tout le serveur.
-- ============================================================

LBDH_MEDIC = LBDH_MEDIC or {}

local cfg = LBDH_MEDIC.Config

-- Table de job DarkRP, ou nil.
function LBDH_MEDIC.JobDe(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return nil end

    if ply.getJobTable then
        local ok, job = pcall(ply.getJobTable, ply)
        if ok and job then return job end
    end

    if RPExtraTeams then return RPExtraTeams[ply:Team()] end
    return nil
end

-- "us", "german", ou nil pour un job neutre (Staff, Recrue, Au spawn...).
function LBDH_MEDIC.FactionDe(ply)
    -- Source de vérité : lbdh_chat_factions (catégorie du job).
    if LBDH_ChatFactions and LBDH_ChatFactions.GetFaction then
        local faction = LBDH_ChatFactions.GetFaction(ply)
        if faction then return faction end
    end

    -- Filet de sécurité si l'addon de chat est retiré : le champ `side`
    -- des jobs (US / ALL) donne la même information.
    local job = LBDH_MEDIC.JobDe(ply)
    local side = job and string.upper(tostring(job.side or ""))
    if side == "US"  then return "us" end
    if side == "ALL" then return "german" end

    return nil
end

-- Mots-clés de secours, uniquement si `specialityGroup` a disparu des jobs.
local MOTS_MEDICAUX = {
    "medic", "médec", "medec", "sanit", "brancard", "infirm",
    "kranken", "doktor", "doctor", "litter bearer",
}

-- Ce joueur occupe-t-il un job médical ?
function LBDH_MEDIC.EstMedecin(ply)
    local job = LBDH_MEDIC.JobDe(ply)
    if not job then return false end

    local cmd = string.lower(tostring(job.command or ""))

    -- 1) Exceptions déclarées dans la config (l'exclusion l'emporte).
    if cfg.JobsNonMedicaux[cmd] then return false end
    if cfg.JobsMedicaux[cmd]    then return true  end

    -- 2) Cas normal : le groupe de spécialité du job (us_medical / all_medical).
    if string.find(string.lower(tostring(job.specialityGroup or "")), "medical", 1, true) then
        return true
    end

    -- 3) Le soldbuch a déjà sa propre détection : on la respecte si elle est là.
    if WW2_SB and WW2_SB.IsMedic and WW2_SB.IsMedic(ply) then return true end

    -- 4) Dernier recours : le nom du job.
    local nom = string.lower(tostring(job.name or team.GetName(ply:Team()) or ""))
    for _, mot in ipairs(MOTS_MEDICAUX) do
        if string.find(nom, mot, 1, true) then return true end
    end

    return false
end

-- Ce médecin est-il réellement en état de soigner ?
local function EnService(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    if cfg.IgnorerMedecinsMorts and not ply:Alive() then return false end

    -- Un medic à terre (lbdh_blessures) attend lui-même des soins.
    if cfg.IgnorerMedecinsEnAgonie and ply:GetNWBool("LBDH_Agonie", false) then
        return false
    end

    return true
end

-- Nombre de médecins en service dans ce camp.
-- `pos` (facultatif) + Config.RayonCamp limitent la recherche aux médecins
-- physiquement présents autour du PNJ.
function LBDH_MEDIC.MedecinsEnService(faction, pos)
    local rayon = cfg.RayonCamp or 0
    local total = 0

    for _, ply in ipairs(player.GetAll()) do
        if EnService(ply)
            and LBDH_MEDIC.FactionDe(ply) == faction
            and LBDH_MEDIC.EstMedecin(ply)
            and (rayon <= 0 or (pos and ply:GetPos():DistToSqr(pos) <= rayon * rayon))
        then
            total = total + 1
        end
    end

    return total
end


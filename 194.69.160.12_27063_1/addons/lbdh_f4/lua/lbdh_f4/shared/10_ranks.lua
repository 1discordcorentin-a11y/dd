-- oink.industries
-- lua source: addons/lbdh_f4/lua/lbdh_f4/shared/10_ranks.lua
--[[---------------------------------------------------------------------------
    LBDH — Menu F4 · tiers de grade
    ---------------------------------------------------------------------------
    Un job de combat appartient à un tier : homme du rang, sous-officier ou
    officier. Ce classement sert à deux choses : afficher les grades dans le bon
    ordre, et décider qui peut acheter quoi (sh_access.lua, entities.lua).

    L'ancienne version tenait une table de NOMS DE JOBS écrits à la main, pour
    huit régiments. Elle listait "✪ Private", "✪ Corporal", "✪ Colonel"… des
    jobs qui n'existent plus depuis leur refonte en "Enlisted Man", "Junior NCO",
    "Commissioned Officer". Plus aucun joueur n'y correspondait, donc plus
    personne ne pouvait acheter une entité réservée aux gradés — sans le moindre
    message d'erreur, puisque le menu se contentait de masquer les entrées.

    Le classement se fait maintenant dans cet ordre :
      1. le champ `rankTier` du job (source de vérité, dans jobs.lua) ;
      2. à défaut, la reconnaissance du nom (filet de sécurité pour un job
         ajouté sans le champ).
    Renommer un job ne casse donc plus rien tant qu'il porte son `rankTier`.
-----------------------------------------------------------------------------]]

local F4 = LBDH.F4

-- Libellés conservés à l'identique : darkrp_customthings/entities.lua compare
-- le tier renvoyé à "Sous-Officiers" et "Officiers".
F4.Tiers = {
    ENLISTED = "Hommes du rang",
    NCO      = "Sous-Officiers",
    OFFICER  = "Officiers",
}

F4.TierOrder = {
    [F4.Tiers.ENLISTED] = 1,
    [F4.Tiers.NCO]      = 2,
    [F4.Tiers.OFFICER]  = 3,
}

F4.TierList = { F4.Tiers.ENLISTED, F4.Tiers.NCO, F4.Tiers.OFFICER }

-- Formes acceptées dans `rankTier`, en français comme en anglais.
local TIER_ALIASES = {
    ["enlisted"] = F4.Tiers.ENLISTED,
    ["enlisted man"] = F4.Tiers.ENLISTED,
    ["rank"] = F4.Tiers.ENLISTED,
    ["homme du rang"] = F4.Tiers.ENLISTED,
    ["hommes du rang"] = F4.Tiers.ENLISTED,
    ["troupe"] = F4.Tiers.ENLISTED,

    ["nco"] = F4.Tiers.NCO,
    ["sous-officier"] = F4.Tiers.NCO,
    ["sous-officiers"] = F4.Tiers.NCO,
    ["sous officier"] = F4.Tiers.NCO,
    ["sous officiers"] = F4.Tiers.NCO,

    ["officer"] = F4.Tiers.OFFICER,
    ["officier"] = F4.Tiers.OFFICER,
    ["officiers"] = F4.Tiers.OFFICER,
}

-- Reconnaissance par le nom. L'ordre compte : "Unteroffizier" contient
-- "offizier", il doit donc être testé avant les motifs d'officier.
local NAME_PATTERNS = {
    { "unteroffizier", F4.Tiers.NCO },
    { "unterofficier", F4.Tiers.NCO },
    { "unteroffizer", F4.Tiers.NCO },
    { "junior nco", F4.Tiers.NCO },
    { "senior nco", F4.Tiers.NCO },
    { "nco", F4.Tiers.NCO },
    { "feldwebel", F4.Tiers.NCO },
    { "scharfuhrer", F4.Tiers.NCO },
    { "sergeant", F4.Tiers.NCO },
    { "corporal", F4.Tiers.NCO },

    { "commissioned officer", F4.Tiers.OFFICER },
    { "general officer", F4.Tiers.OFFICER },
    { "offizier", F4.Tiers.OFFICER },
    { "officer", F4.Tiers.OFFICER },
    { "officier", F4.Tiers.OFFICER },
    { "general", F4.Tiers.OFFICER },
    { "oberst", F4.Tiers.OFFICER },
    { "colonel", F4.Tiers.OFFICER },
    { "major", F4.Tiers.OFFICER },
    { "hauptmann", F4.Tiers.OFFICER },
    { "leutnant", F4.Tiers.OFFICER },
    { "lieutenant", F4.Tiers.OFFICER },
    { "captain", F4.Tiers.OFFICER },
    { "sturmfuhrer", F4.Tiers.OFFICER },
    { "standartenfuhrer", F4.Tiers.OFFICER },

    { "enlisted man", F4.Tiers.ENLISTED },
    { "mannschaft", F4.Tiers.ENLISTED },
    { "mannshaft", F4.Tiers.ENLISTED },
    { "anwarter", F4.Tiers.ENLISTED },
    { "recruit", F4.Tiers.ENLISTED },
    { "recrue", F4.Tiers.ENLISTED },
    { "private", F4.Tiers.ENLISTED },
    { "grenadier", F4.Tiers.ENLISTED },
    { "panzermann", F4.Tiers.ENLISTED },
    { "gefreiter", F4.Tiers.ENLISTED },
    { "sturmmann", F4.Tiers.ENLISTED },
}

-- Normalise une valeur de `rankTier` vers un libellé de F4.Tiers. Renvoie nil
-- si la valeur n'est pas reconnue (faute de frappe dans jobs.lua, par exemple).
function F4.NormalizeTier(value)
    if not value then return nil end
    if F4.TierOrder[value] then return value end
    return TIER_ALIASES[F4.Fold(value)]
end

-- Tier d'un job, depuis sa table DarkRP.
function F4.GetTierOf(jobData)
    if not istable(jobData) then return nil end

    local declared = F4.NormalizeTier(jobData.rankTier)
    if declared then return declared end

    -- Les spécialités ne suivent pas l'échelle de grade : un "Engineer · Niveau
    -- 45" n'est ni homme du rang ni officier, il ne doit surtout pas être
    -- classé par accident (le mot "Artillery" ne dit rien du grade).
    if jobData.specialityGroup or jobData.squadSpeciality then return nil end

    local folded = F4.Fold(F4.CleanJobName(jobData.name))
    for _, entry in ipairs(NAME_PATTERNS) do
        if string.find(folded, entry[1], 1, true) then return entry[2] end
    end

    return nil
end

-- Signature historique conservée : GetJobTier(nom, régiment) -> tier, régiment.
-- Le nom seul ne suffit plus à retrouver le job (deux régiments partagent des
-- noms comme "✠ Offizier"), on balaie donc les jobs pour retrouver la table.
function F4.GetJobTier(jobName, regiment)
    if istable(jobName) then return F4.GetTierOf(jobName), jobName.regiment end

    local target = F4.Fold(jobName)

    for _, jobData in pairs(F4.GetJobs()) do
        if istable(jobData) and F4.Fold(jobData.name) == target then
            local sameRegiment = (regiment == nil) or (jobData.regiment == regiment)
            if sameRegiment then
                return F4.GetTierOf(jobData), jobData.regiment
            end
        end
    end

    return nil, regiment
end

function F4.GetPlayerTier(ply)
    return F4.GetTierOf(F4.GetJobOf(ply))
end

-- Rang du tier pour le tri (0 = pas un grade : les spécialités passent après).
function F4.TierRank(tier)
    return F4.TierOrder[tier or ""] or 0
end

-- "Sous-officiers et officiers", "Officiers uniquement"… pour l'affichage des
-- conditions d'accès dans le menu des entités.
function F4.DescribeTiers(tiers)
    if not istable(tiers) or #tiers == 0 then return "" end

    local ordered = {}
    for _, tier in ipairs(F4.TierList) do
        if table.HasValue(tiers, tier) then table.insert(ordered, string.lower(tier)) end
    end

    if #ordered == 0 then return "" end
    -- Les trois tiers : « Tous grades » tient sur une ligne de carte, la liste
    -- complète en prenait deux.
    if #ordered == #F4.TierList then return "Tous grades" end
    if #ordered == 1 then return string.upper(string.sub(ordered[1], 1, 1)) .. string.sub(ordered[1], 2) .. " uniquement" end

    local last = table.remove(ordered)
    local text = table.concat(ordered, ", ") .. " et " .. last
    return string.upper(string.sub(text, 1, 1)) .. string.sub(text, 2)
end


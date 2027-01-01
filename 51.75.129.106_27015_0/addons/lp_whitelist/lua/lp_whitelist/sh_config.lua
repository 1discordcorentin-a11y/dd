-- oink.industries
-- lua source: addons/lp_whitelist/lua/lp_whitelist/sh_config.lua
--[[-------------------------------------------------------------------------
    lp_whitelist : configuration (partagée)
    Une « liste » = l'id passé à whitelist("…") dans darkrp_customthings/jobs.lua.
    gerants = noms EXACTS des métiers DarkRP dont le titulaire (en jeu, dans ce métier) peut gérer la liste.
    Le superadmin gère toutes les listes. Une liste sans gérant = superadmin seulement.
---------------------------------------------------------------------------]]
LPWL.Config = {
    Listes = {
        { id = "raid",         nom = "Opérateur du RAID",       metier = "Opérateur du RAID",               gerants = { ["Chef du RAID WL"] = true } },
        { id = "pompier",      nom = "Sapeur-pompier",          metier = "Sapeur Pompier Professionnel WL", gerants = { ["Chef Sapeur Pompier WL"] = true } },
        { id = "chef_raid",    nom = "Chef du RAID",            metier = "Chef du RAID WL",                 gerants = {} },
        { id = "chef_pompier", nom = "Chef sapeur-pompier",     metier = "Chef Sapeur Pompier WL",          gerants = {} },
        { id = "commissaire",  nom = "Commissaire",             metier = "Commissaire Police Nationale WL", gerants = {} },
        -- 1.0.2 (15/11) : préfet de police (2 places) ; liste gérée par le staff seulement (superadmin)
        { id = "prefet",       nom = "Préfet de police",        metier = "Préfet de police WL",             gerants = {} },
        -- 7 listes au plus (index envoyé sur 3 bits)
        -- moniteur d'auto-école : plus sous whitelist depuis le 23/10 (métier libre)
    },
    -- le superadmin peut prendre tous les métiers WL sans être sur la liste
    SuperadminPartout = true,
}

-- 1.0.2 : listes gérées aussi par le Préfet de police
LPWL.Prefecture = { raid = true, pompier = true, chef_raid = true, chef_pompier = true, commissaire = true }

LPWL.ParId = {}
for i, l in ipairs(LPWL.Config.Listes) do l.n = i l.prefecture = LPWL.Prefecture[l.id] == true LPWL.ParId[l.id] = l end
assert(#LPWL.Config.Listes <= 7, "lp_whitelist : 7 listes au plus")

local function metierDe(ply)
    local job = ply.getJobTable and ply:getJobTable()
    return job and job.name or team.GetName(ply:Team())
end

-- ce joueur peut-il gérer cette liste ? (partagé : le client n'affiche que ce qu'il peut faire, le serveur tranche)
function LPWL.PeutGerer(ply, id, metierSeul)
    if not IsValid(ply) then return true end         -- console
    local l = LPWL.ParId[id]
    if not l then return false end
    if not metierSeul and ply:IsSuperAdmin() then return true end
    -- 1.0.2 : le Préfet de police (en poste) gère toutes les listes police / RAID / pompiers, sauf celle des préfets
    if l.prefecture and LPPrefet and LPPrefet.EnPoste and LPPrefet.EnPoste(ply) then return true end
    return l.gerants[metierDe(ply)] == true
end

function LPWL.ListesGerables(ply, metierSeul)
    local t = {}
    for _, l in ipairs(LPWL.Config.Listes) do if LPWL.PeutGerer(ply, l.id, metierSeul) then t[#t + 1] = l end end
    return t
end


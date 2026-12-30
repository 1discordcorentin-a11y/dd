-- oink.industries
-- lua source: addons/ark_flag_capture/lua/ark_flag_capture/sh_rewards.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- Config des recompenses par drapeau (2 canaux) : capture instantanee (aux ninjas
-- capteurs) + generation periodique (au coffre de faction). Toutes les valeurs
-- numeriques sont exposees dans le panel d'equilibrage (ARK_EQ), et le choix de la
-- ressource via une liste deroulante.
-- ───────────────────────────────────────────────────────────────

ARK_FLAG_REWARDS = ARK_FLAG_REWARDS or {}

-- ── LES RESSOURCES : CELLES DU NOUVEL ARTISANAT, ET ELLES SEULES ───────────
--
-- La liste etait ecrite a la main avec les identifiants de l'ANCIENNE Forge.
-- Celle-ci a ete mise de cote le 01/09/2026 : la moitie des drapeaux ont
-- continue un mois a deposer du bois, de la corde, du plastique et des lingots
-- d'or que plus aucune recette ne consomme (~20 000 unites dans les coffres des
-- villages), et le panel ne proposait aucune ressource du nouveau systeme.
--
-- La liste se DERIVE desormais du catalogue de l'artisanat (ARK_CRAFT.RES) :
-- ressources brutes, materiaux et alliages, sous leur identifiant d'artisanat
-- (`fer`, `branche`, `fibre_vegetale`...). Une ressource ajoutee a l'artisanat
-- apparait d'elle-meme ; une ressource retiree disparait. L'objet remis dans le
-- sac ou le coffre est traduit au dernier moment (ARK_FLAG_ResourceItem).
local CATEGORIES = { brute = 1, materiau = 2, alliage = 3 }

-- Anciens identifiants de sac encore presents dans des reglages sauvegardes ->
-- ressource du nouvel artisanat. Sert UNIQUEMENT a convertir ces reglages
-- (sv_flag_balance.lua) ; rien ne distribue plus ces identifiants.
ARK_FLAG_ANCIENNES_RESSOURCES = {
    ark_ressource_bois         = "branche",
    ark_ressource_bois_up      = "bois_traite",
    ark_ressource_fer          = "fer",
    ark_ressource_fer_up       = "fer",
    ark_ressource_or           = "or",
    ark_ressource_or_up        = "or",
    ark_ressource_pierre       = "pierre",
    ark_ressource_pierre_up    = "pierre_taillee",
    ark_ressource_cuivre       = "cuivre",
    ark_ressource_cuivre_up    = "cuivre",
    ark_ressource_corde        = "fibre_vegetale",
    ark_ressource_corde_up     = "corde_renforcee",
    ark_ressource_plastique    = "charbon",
    ark_ressource_plastique_up = "charbon",
}

-- Tables gardees par IDENTITE : la definition du panel pointe sur la liste,
-- elle se remplit sur place quand l'artisanat est charge.
ARK_FLAG_RESOURCE_LIST = ARK_FLAG_RESOURCE_LIST or {}
ARK_FLAG_RESOURCE_SET  = ARK_FLAG_RESOURCE_SET or {}

--- (Re)construit la liste depuis le catalogue de l'artisanat. Rend vrai si
--- elle contient au moins une ressource.
function ARK_FLAG_ConstruireListe()
    local R = ARK_CRAFT and ARK_CRAFT.RES
    if not istable(R) or not isfunction(ARK_CRAFT.ResVersF4) then return false end

    local ids = {}
    for id, r in pairs(R) do
        if istable(r) and CATEGORIES[r.cat] and ARK_CRAFT.ResVersF4(id) then ids[#ids + 1] = id end
    end
    table.sort(ids, function(a, b)
        local ca, cb = CATEGORIES[R[a].cat], CATEGORIES[R[b].cat]
        if ca ~= cb then return ca < cb end
        return a < b
    end)
    if #ids == 0 then return false end

    for i = #ARK_FLAG_RESOURCE_LIST, 1, -1 do ARK_FLAG_RESOURCE_LIST[i] = nil end
    for k in pairs(ARK_FLAG_RESOURCE_SET) do ARK_FLAG_RESOURCE_SET[k] = nil end
    for i, id in ipairs(ids) do
        ARK_FLAG_RESOURCE_LIST[i] = id
        ARK_FLAG_RESOURCE_SET[id] = true
    end
    return true
end

function ARK_FLAG_IsValidResource(id)
    if next(ARK_FLAG_RESOURCE_SET) == nil then ARK_FLAG_ConstruireListe() end
    return isstring(id) and id ~= "" and ARK_FLAG_RESOURCE_SET[id] == true
end

--- L'objet a poser dans le sac ou le coffre pour cette ressource, ou nil.
function ARK_FLAG_ResourceItem(id)
    if not ARK_FLAG_IsValidResource(id) then return nil end
    return ARK_CRAFT.ResVersF4(id)
end

--- Une valeur de reglage -> ressource valide du nouvel artisanat, ou nil.
--- Accepte un ancien identifiant de sac (conversion des reglages d'avant le
--- 01/10/2026) ou l'identifiant de sac d'une ressource d'artisanat.
function ARK_FLAG_NormaliserRessource(v)
    if not isstring(v) or v == "" then return nil end
    if ARK_FLAG_IsValidResource(v) then return v end
    local n = ARK_FLAG_ANCIENNES_RESSOURCES[v]
    if n and ARK_FLAG_IsValidResource(n) then return n end
    local r = ARK_CRAFT and isfunction(ARK_CRAFT.F4VersRes) and ARK_CRAFT.F4VersRes(v)
    if r and ARK_FLAG_IsValidResource(r) then return r end
    return nil
end

ARK_FLAG_ConstruireListe()

-- Valeurs par defaut d'un drapeau.
ARK_FLAG_DEFAULT_REWARD = {
    -- Capture (instantane -> chaque ninja de la faction dans le rayon)
    cap_xp           = 500,
    cap_ryo          = 500,
    cap_resource     = "branche",              -- ressource d'artisanat (dropdown) ; qty 0 = pas de ressource
    cap_resource_qty = 0,

    -- Periodique (-> coffre de faction de l'owner), demarre APRES la capture
    per_interval     = 1800,                   -- secondes entre deux generations (30 min)
    per_ryo          = 250,
    per_resource     = "branche",              -- ressource d'artisanat (dropdown)
    per_resource_qty = 10,
}

-- Numeric = expose auto en slider ARK_EQ ; string = expose via dropdown (choix).
ARK_FLAG_REWARD_FIELDS = {
    { key = "cap_xp",           label = "Capture — XP",                  kind = "number" },
    { key = "cap_ryo",          label = "Capture — Ryos",                kind = "number" },
    { key = "cap_resource",     label = "Capture — Ressource",           kind = "resource" },
    { key = "cap_resource_qty", label = "Capture — Quantite ressource",  kind = "number" },
    { key = "per_interval",     label = "Periodique — Intervalle (sec)", kind = "number" },
    { key = "per_ryo",          label = "Periodique — Ryos",             kind = "number" },
    { key = "per_resource",     label = "Periodique — Ressource",        kind = "resource" },
    { key = "per_resource_qty", label = "Periodique — Quantite ressource", kind = "number" },
}

-- Defauts IMMUABLES par drapeau (jamais ecrases par un override) : servent de valeur
-- par defaut au panel et de cible du "revert".
ARK_FLAG_DEFAULTS = ARK_FLAG_DEFAULTS or {}

-- Construit une entree de recompense par defaut pour chaque drapeau de la map,
-- en reprenant xp/ryo historiques de FlagPoints comme defaut de capture.
--  * ARK_FLAG_REWARDS[id]  = valeurs LIVE (defaut, puis ecrasees par les overrides ARK_EQ)
--  * ARK_FLAG_DEFAULTS[id] = copie figee du defaut
function ARK_FLAG_BuildRewardDefaults()
    local pts = (ARK_COORDS and ARK_COORDS.FlagPoints and ARK_COORDS.FlagPoints[game.GetMap()]) or {}
    for id, pt in pairs(pts) do
        if not ARK_FLAG_REWARDS[id] then
            local def = table.Copy(ARK_FLAG_DEFAULT_REWARD)
            if istable(pt.rewards) then
                def.cap_xp  = tonumber(pt.rewards.xp)  or def.cap_xp
                def.cap_ryo = tonumber(pt.rewards.ryo) or def.cap_ryo
            end
            ARK_FLAG_REWARDS[id]  = def
            ARK_FLAG_DEFAULTS[id] = table.Copy(def)
        end
    end
end

function ARK_FLAG_GetRewards(flagId)
    return ARK_FLAG_REWARDS[flagId] or ARK_FLAG_DEFAULT_REWARD
end

ARK_FLAG_BuildRewardDefaults()


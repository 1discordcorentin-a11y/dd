-- oink.industries
-- lua source: addons/lbdh_entrainements/lua/lbdh_entrainements/shared/10_config.lua
-- shared/10_config.lua : global LBDH_ENTR, permission « placer », déclaration des jeux (DeclarerJeu), camp et
-- spécialité d'un joueur, et traduction des textes (texte tel quel ou clé { clé, vars }).
-- LBDH_ENTR = LBDH_ENTR or {} : l'état (sessions, jeux, historique) survit au rechargement à chaud.

LBDH_ENTR = LBDH_ENTR or {}
local E = LBDH_ENTR
E.A = Limule.GetAddon("lbdh_entr")
E.Jeux = E.Jeux or {}

local A = E.A

-- lbdh_entr.placer : poser, sauvegarder et vider les postes persistants. Donnée ou retirée à un rang dans SAM (CAMI).
A.Perm.Register("placer", { min = "superadmin", desc = "lbdh_entr.perm.placer" })

-- Réglages communs (pas de A.Config : rien à régler en jeu pour l'instant).
E.Config = E.Config or {}
E.Config.FenetreHistorique = 3600   -- s : plafonds « par heure glissante »
E.Config.DureeMaxSession = 3600     -- s : filet, une session oubliée est abandonnée (def.dureeMax la remplace)
E.Config.LignesMax = 80             -- lignes de bilan envoyées au débriefing

-- Récompenses par défaut d'un jeu (les champs absents de def.recompenses prennent ces valeurs).
E.RecompensesDefaut = {
    XPSpecialite = 0, XPGeneral = 0, Points = 0,
    SeuilPoints = 80, SeuilRecompense = 50,
    ParHeure = 6, PointsParHeure = 3,
}

--[[ LBDH_ENTR.DeclarerJeu(def) : à appeler dans shared/<jeu>/ (les deux côtés connaissent le jeu).
     def = { id, nom (clé), icone (Phosphor), specialites = { specialityGroup... }, recompenses = {...},
             dureeMax = s (facultatif), OnAbandon(session, raison) et OnFin(session) (serveur, facultatifs) }.
     Un second appel avec le même id COMPLÈTE la déclaration (ex. OnFin ajouté depuis server/<jeu>/). ]]--
function E.DeclarerJeu(def)
    if not istable(def) or not isstring(def.id) or not string.match(def.id, "^[a-z][a-z0-9_]*$") or #def.id > 32 then
        ErrorNoHalt("[lbdh_entr] DeclarerJeu : id invalide (" .. tostring(istable(def) and def.id) .. ")\n")
        return
    end
    local jeu = E.Jeux[def.id] or { id = def.id }
    for k, v in pairs(def) do
        if k ~= "recompenses" then jeu[k] = v end
    end
    jeu.nom = jeu.nom or def.id
    jeu.icone = jeu.icone or "target"
    jeu.specialites = istable(jeu.specialites) and jeu.specialites or {}

    local R = jeu.recompenses or {}
    for k, v in pairs(E.RecompensesDefaut) do
        if R[k] == nil then R[k] = v end
    end
    if istable(def.recompenses) then
        for k, v in pairs(def.recompenses) do R[k] = v end
    end
    jeu.recompenses = R

    E.Jeux[def.id] = jeu
    return jeu
end

-- Table de job DarkRP d'un joueur, ou nil.
local function jobDe(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return nil end
    if ply.getJobTable then
        local ok, job = pcall(ply.getJobTable, ply)
        if ok and istable(job) then return job end
    end
    return RPExtraTeams and RPExtraTeams[ply:Team()] or nil
end

-- "us" | "german" | nil : même source que le poste de secours (lbdh_chat_factions), sinon le champ side du job.
function E.Faction(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return nil end
    if LBDH_MEDIC and LBDH_MEDIC.FactionDe then return LBDH_MEDIC.FactionDe(ply) end
    local job = jobDe(ply)
    local side = job and string.upper(tostring(job.side or ""))
    if side == "US" then return "us" end
    if side == "ALL" then return "german" end
    return nil
end

-- specialityGroup du job actuel (ex. "us_artillery"), ou nil.
function E.SpecDe(ply)
    if not IsValid(ply) or not ply:IsPlayer() or not LBDH_SPEC then return nil end
    if LBDH_SPEC.GetPlayerSpeciality then return LBDH_SPEC.GetPlayerSpeciality(ply) end
    return LBDH_SPEC.TeamMap and LBDH_SPEC.TeamMap[ply:Team()] or nil
end

-- === Textes =================================================================
-- Un texte est soit une chaîne (déjà traduite, ou clé connue), soit { clé, { var = valeur } }. Le serveur le
-- traduit dans la langue du joueur (E.Texte(x, ply), convar userinfo limule_lang_active) avant de l'envoyer.

-- Coupe une chaîne à max octets sans casser un caractère UTF-8.
function E.CoupeOctets(s, max)
    s = tostring(s or "")
    if #s <= max then return s end
    s = string.sub(s, 1, max)
    -- retire un caractère multioctet resté incomplet à la fin
    local i = #s
    while i > 0 do
        local b = string.byte(s, i)
        if b < 0x80 then break end
        if b >= 0xC0 then
            local need = b >= 0xF0 and 4 or b >= 0xE0 and 3 or 2
            if #s - i + 1 < need then s = string.sub(s, 1, i - 1) end
            break
        end
        i = i - 1
    end
    return s
end

-- Texte -> chaîne dans la langue de `cible` (client : la sienne). Une valeur de variable qui est
-- une clé connue est traduite aussi (ex. { "lbdh_entr.abandon.notif", { jeu = "lbdh_entr.soins.nom" } }).
function E.Texte(p, cible)
    if p == nil then return "" end
    if isstring(p) then return Limule.Text(p, cible) or "" end
    if not istable(p) then return tostring(p) end
    if p[1] == nil then return Limule.Text(p, cible) or "" end   -- { fr = "...", en = "..." }
    local cle, vars = p[1], {}
    for k, v in pairs(istable(p[2]) and p[2] or {}) do vars[k] = v end
    for k, v in pairs(vars) do
        if isstring(v) and Limule.I18n and Limule.I18n.Known and Limule.I18n.Known[v] then
            vars[k] = Limule.L(v, nil, cible)
        end
    end
    return Limule.Text({ tostring(cle or ""), vars }, cible) or ""
end


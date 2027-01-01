-- oink.industries
-- lua source: addons/lp_lances/lua/lp_lances/sh_acces.lua
--[[---------------------------------------------------------------------------
    lp_lances — qui a le droit de se servir des lances, des tuyaux, de la pompe, des bornes et des extincteurs
    (serveur et joueurs)

    Demande du 01/01 : seulement les métiers de pompier, personne d'autre, pour éviter les abus.

    bspp_lance contrôle déjà chaque geste côté serveur avec BsppLance.PeutUtiliser(joueur) : touche E sur un raccord,
    le tableau, une lance posée ou une borne, menu ALT, commandes du tableau de pompe. Sa règle : le nom du métier
    contient un des mots de BsppLance.Config.MotsMetiers (« pompier », « bspp », « sapeur »). Trois réglages de sa
    configuration peuvent laisser passer d'autres joueurs :
      - SuperAdmins (true chez le dev) : tout superadmin, quel que soit son métier ;
      - ExtincteurPourTous (true chez le dev) : n'importe qui ramasse un extincteur posé au sol ;
      - ToutLeMonde (false chez le dev) : tout le monde.
    lp_lances les règle ici, dans la table de configuration de bspp_lance, en mémoire. LES FICHIERS DU DEV NE SONT
    PAS MODIFIÉS, et sa règle des métiers reste la sienne.

    En plus, côté serveur et côté joueur (prédiction) : une lance ou un extincteur posé au sol ne se prend ni ne se
    pousse au pistolet à gravité, ne se prend pas au physgun et ne se porte pas à la main (touche E du jeu), sans
    le droit de s'en servir.
-----------------------------------------------------------------------------]]
local L = LPLances

L.Acces = {
    SuperAdmins = false,            -- true : un superadmin se sert des lances dans n'importe quel métier (réglage d'origine du dev)
    ExtincteurPourTous = false,     -- true : tout joueur peut ramasser un extincteur posé au sol (réglage d'origine du dev)
    ToutLeMonde = false,            -- true : plus aucune restriction de métier
    ObjetsPoses = true,             -- lance ou extincteur posé : ni pistolet à gravité, ni physgun, ni porté à la main sans le droit de s'en servir
}

L.AccesRegle = false

-- Pose nos trois réglages dans la configuration de bspp_lance. Faux tant que bspp_lance n'est pas chargé.
function L.ReglerAcces()
    local B = BsppLance
    if not istable(B) or not istable(B.Config) then return false end
    local C, A = B.Config, L.Acces
    if L.AccesOrigine == nil or L.AccesTable ~= C then
        -- ce que le dev avait réglé (lp_lances_etat le rappelle)
        L.AccesOrigine = { SuperAdmins = C.SuperAdmins, ExtincteurPourTous = C.ExtincteurPourTous, ToutLeMonde = C.ToutLeMonde }
        L.AccesTable = C
    end
    C.SuperAdmins = A.SuperAdmins == true
    C.ExtincteurPourTous = A.ExtincteurPourTous == true
    C.ToutLeMonde = A.ToutLeMonde == true
    L.AccesRegle = true
    return true
end

-- Métiers DarkRP que la règle du dev laisse passer : le même test que lui (un de ses mots dans le nom du métier).
function L.MetiersAdmis()
    local B = BsppLance
    local mots = istable(B) and istable(B.Config) and B.Config.MotsMetiers
    local admis = {}
    if not istable(mots) or not istable(RPExtraTeams) then return admis end
    for _, metier in pairs(RPExtraTeams) do
        local nom = string.lower(tostring(metier.name or ""))
        for _, mot in ipairs(mots) do
            if string.find(nom, mot, 1, true) then
                admis[#admis + 1] = tostring(metier.name)
                break
            end
        end
    end
    table.sort(admis)
    return admis
end

-- bspp_lance se charge normalement avant nous ; sinon nouvel essai au démarrage et par minuteur, et à chaque
-- inscription des engins (sh_engins.lua). Le hook ne rend aucune valeur.
L.ReglerAcces()
hook.Add("Initialize", "LPLances.Acces", function() L.ReglerAcces() end)
for _, delai in ipairs({ 0, 1, 5, 15 }) do
    timer.Simple(delai, function() L.ReglerAcces() end)
end

---------------------------------------------------------------- lance ou extincteur posé au sol
local POSES = { bspp_lance_posee = true, bspp_extincteur_pose = true }

local function interdit(ply, ent)
    if not L.Acces.ObjetsPoses or not IsValid(ent) or not POSES[ent:GetClass()] then return false end
    local B = BsppLance
    if not istable(B) or not isfunction(B.PeutUtiliser) or not IsValid(ply) then return false end
    return B.PeutUtiliser(ply) ~= true
end
L.ObjetInterdit = interdit

-- Ces hooks ne rendent une valeur (false) que pour refuser. Avec ULib, priorité haute (HOOK_HIGH ; sans ULib la
-- valeur est absente et ignorée) : un refus ne doit pas être devancé par un addon qui autoriserait la prise.
-- GravGunPickupAllowed et AllowPlayerPickup n'existent que côté serveur, GravGunPunt et PhysgunPickup des deux côtés.
local PRIORITE = HOOK_HIGH
hook.Add("GravGunPickupAllowed", "LPLances.Acces", function(ply, ent)
    if interdit(ply, ent) then return false end
end, PRIORITE)
hook.Add("GravGunPunt", "LPLances.Acces", function(ply, ent)
    if interdit(ply, ent) then return false end
end, PRIORITE)
hook.Add("PhysgunPickup", "LPLances.Acces", function(ply, ent)
    if interdit(ply, ent) then return false end
end, PRIORITE)
if SERVER then
    hook.Add("AllowPlayerPickup", "LPLances.Acces", function(ply, ent)
        if interdit(ply, ent) then return false end
    end, PRIORITE)
end


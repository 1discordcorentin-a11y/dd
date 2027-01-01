-- oink.industries
-- lua source: addons/lp_reconnaissance/lua/lp_reconnaissance/sh_config.lua
--[[-------------------------------------------------------------------------
    lp_reconnaissance : configuration et fonctions communes
---------------------------------------------------------------------------]]
LPConn.Config = {
    Distance = 150,                -- distance maximale pour se présenter (unités)
    Delai    = 2,                  -- secondes entre deux présentations d'un même joueur
    -- numéro affiché = identifiant du personnage + Decalage (ex. perso 42 → #1042)
    Decalage = 1000,
    Inconnu  = "Inconnu",
    -- étiquette (nom + métier) au-dessus de la tête des joueurs : désactivée (choix du 16/10)
    Etiquette = false,
    -- chat : vrais noms (prénom nom) affichés, même pour les inconnus (choix du 16/10). true = « Inconnu #… » aussi dans le chat
    ChatAnonyme = false,
    -- Droit de recherche par numéro côté serveur. L'affichage suit le service LP.
    GroupesStaff = { superadmin = true, admin = true, moderator = true, operator = true },
}

-- identifiant du personnage joué (0 = pas encore de personnage)
function LPConn.PersoID(ply)
    return IsValid(ply) and ply:GetNW2Int("LP_PersoID", 0) or 0
end

-- numéro public (#1042) ; nil si pas de personnage
function LPConn.Numero(ply)
    local id = LPConn.PersoID(ply)
    if id <= 0 then return nil end
    return id + LPConn.Config.Decalage
end

function LPConn.EstStaff(ply)
    if not IsValid(ply) then return false end
    return ply:IsAdmin() or LPConn.Config.GroupesStaff[ply:GetUserGroup()] == true
end

-- action du menu G (enregistrée des deux côtés quand lp_hud est chargé)
local function enregistrerAction()
    if not (LPHud and LPHud.Actions) then return end
    LPHud.Actions.Ajouter("se_presenter", {
        nom = "Me présenter", icone = "hand", ordre = 5, cible = "joueur",
        disponible = function(ply, ent)
            return ent:Alive() and LPConn.PersoID(ply) > 0 and LPConn.PersoID(ent) > 0
        end,
        executer = function(ply, ent) if LPConn.Presenter then LPConn.Presenter(ply, ent) end end,
    })
end
hook.Add("Initialize", "LPConn.Action", enregistrerAction)
enregistrerAction()


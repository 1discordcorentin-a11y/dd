-- oink.industries
-- lua source: addons/lp_convoyeur/lua/lp_convoyeur/sh_convoyeur.lua
--[[-------------------------------------------------------------------------
    lp_convoyeur : partagé — qui est qui, mallette portée (NW2), vitesse réduite, actions G (définitions)
    Les actions G sont vérifiées par lp_hud côté serveur (distance, cible, disponible()) puis exécutées ici
    (fonctions LPConv.* du serveur, qui revérifient leur propre état).
---------------------------------------------------------------------------]]
local C = LPConv
local cfg = C.Config

C.CLASSE_MALLETTE = "lp_convoyeur_mallette"
C.CLASSE_PNJ = "lp_convoyeur_pnj"
C.CLASSE_COFFRE = "lp_convoyeur_coffre"
C.CLASSE_COLLECTE = "lp_convoyeur_collecte"
C.CLASSE_CHARGE = "lp_convoyeur_charge"

function C.Modele(m, secours)
    if SERVER and not util.IsValidModel(m) then return secours end
    return m
end

function C.EstConvoyeur(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    local job = RPExtraTeams and RPExtraTeams[ply:Team()]
    return job ~= nil and job.category == cfg.Categorie
end
function C.EstPolice(ply)
    return IsValid(ply) and LPPolice ~= nil and LPPolice.EstAgent ~= nil and LPPolice.EstAgent(ply) == true
end
function C.EstBraqueur(ply)
    return IsValid(ply) and ply:IsPlayer() and not C.EstPolice(ply) and cfg.Braquage.Metiers[team.GetName(ply:Team())] == true
end
function C.AC4(ply)
    local w = IsValid(ply) and ply:GetActiveWeapon()
    return IsValid(w) and w:GetClass() == cfg.Braquage.ArmeC4
end

-- mallette portée : NW2Int « LPConv_Porte » = valeur (> 0), NW2Bool « LPConv_Volee »
function C.Porte(ply) return IsValid(ply) and ply:GetNW2Int("LPConv_Porte", 0) > 0 end
function C.EstFourgon(ent) return IsValid(ent) and ent:GetClass() == cfg.Vehicule end

-- vitesse réduite en portant une mallette (prédit : client et serveur)
hook.Add("SetupMove", "LPConv.Mallette", function(ply, mv)
    if not C.Porte(ply) then return end
    local v = cfg.Mallette.VitesseMax
    if mv:GetMaxClientSpeed() > v then mv:SetMaxClientSpeed(v) end
end)

---------------------------------------------------------------- actions G
local function actions()
    local A = LPHud and LPHud.Actions
    if not A or not A.Ajouter then return end
    local function srv(nom) return function(ply, ent) if C[nom] then C[nom](ply, ent) end end end
    local rouge = { 229, 72, 77 }

    -- régulateur (dépôt)
    A.Ajouter("conv_commencer", { nom = "Commencer une tournée", icone = "job", ordre = 5,
        cible = function(e) return IsValid(e) and e:GetClass() == C.CLASSE_PNJ end,
        disponible = function(ply) return C.EstConvoyeur(ply) and not ply:GetNW2Bool("LPConv_EnTournee", false) end,
        executer = srv("Commencer") })
    A.Ajouter("conv_abandonner", { nom = "Abandonner la tournée", icone = "cross", ordre = 6, couleur = rouge,
        cible = function(e) return IsValid(e) and e:GetClass() == C.CLASSE_PNJ end,
        disponible = function(ply) return ply:GetNW2Bool("LPConv_Chef", false) end,
        executer = srv("Abandonner") })

    -- arrêts
    A.Ajouter("conv_collecter", { nom = "Collecter les fonds", icone = "money", ordre = 5,
        cible = function(e) return IsValid(e) and (e:GetClass() == C.CLASSE_COLLECTE or e:GetClass() == "lp_magasin_pnj") end,
        -- chef ou collègue (le serveur retrouve la tournée dont le fourgon est proche)
        disponible = function(ply, e) return C.EstConvoyeur(ply) and not C.Porte(ply) end,
        executer = srv("Collecter") })
    A.Ajouter("conv_approvisionner", { nom = "Approvisionner le distributeur", icone = "money", ordre = 5,
        cible = function(e) return IsValid(e) and e:GetClass() == "atm_wall" end,
        -- 1.0.2 : proposée aussi les mains vides (le serveur explique qu'il faut d'abord la mallette du fourgon)
        disponible = function(ply) return C.EstConvoyeur(ply) and (not C.Porte(ply) or ply:GetNW2Bool("LPConv_Livraison", false)) end,
        executer = srv("Approvisionner") })

    -- fourgon
    A.Ajouter("conv_charger", { nom = "Charger la mallette", icone = "box", ordre = 5,
        cible = C.EstFourgon,
        disponible = function(ply, v) return C.EstConvoyeur(ply) and C.Porte(ply) and not ply:GetNW2Bool("LPConv_Volee", false) and v:GetNW2Bool("LPConv_Tournee", false) end,
        executer = srv("Charger") })
    A.Ajouter("conv_sortir", { nom = "Prendre une mallette", icone = "bag", ordre = 6,
        cible = C.EstFourgon,
        disponible = function(ply, v)
            if C.Porte(ply) or v:GetNW2Int("LPConv_Nb", 0) <= 0 then return false end
            return C.EstConvoyeur(ply) or (v:GetNW2Bool("LPConv_Ouvert", false) and not C.EstPolice(ply))
        end,
        executer = srv("Sortir") })
    A.Ajouter("conv_decharger", { nom = "Décharger en salle forte", icone = "lock", ordre = 7,
        cible = C.EstFourgon,
        disponible = function(ply, v) return ply:GetNW2Bool("LPConv_Chef", false) and v:GetNW2Bool("LPConv_Tournee", false) end,
        executer = srv("Decharger") })
    A.Ajouter("conv_alerte", { nom = "Alerte : appeler la police", icone = "siren", ordre = 8, couleur = rouge,
        cible = C.EstFourgon,
        disponible = function(ply, v) return C.EstConvoyeur(ply) and v:GetNW2Bool("LPConv_Tournee", false) end,
        executer = srv("Alerte") })
    A.Ajouter("conv_c4_fourgon", { nom = "Poser la charge C4", icone = "warning", ordre = 9, couleur = rouge,
        cible = C.EstFourgon,
        -- 1.0.2 : visible sans C4 en main (le serveur dit ce qui manque)
        disponible = function(ply, v) return C.EstBraqueur(ply) and v:GetNW2Bool("LPConv_Tournee", false) and not v:GetNW2Bool("LPConv_Ouvert", false) end,
        executer = srv("PoserChargeFourgon") })

    -- salle forte
    A.Ajouter("conv_c4_coffre", { nom = "Poser la charge C4", icone = "warning", ordre = 9, couleur = rouge,
        cible = function(e) return IsValid(e) and e:GetClass() == C.CLASSE_COFFRE end,
        disponible = function(ply, e) return C.EstBraqueur(ply) and not e:GetNW2Bool("LPConv_Ouvert", false) end,
        executer = srv("PoserChargeCoffre") })
    A.Ajouter("conv_piller", { nom = "Prendre une mallette", icone = "bag", ordre = 6,
        cible = function(e) return IsValid(e) and e:GetClass() == C.CLASSE_COFFRE end,
        disponible = function(ply, e) return e:GetNW2Bool("LPConv_Ouvert", false) and not C.Porte(ply) and not C.EstPolice(ply) end,
        executer = srv("Piller") })

    -- mallette au sol
    A.Ajouter("conv_ramasser", { nom = "Ramasser la mallette", icone = "bag", ordre = 5,
        cible = function(e) return IsValid(e) and e:GetClass() == C.CLASSE_MALLETTE end,
        disponible = function(ply, m) return not C.Porte(ply) and not C.EstPolice(ply) and (m:GetNW2Bool("LPConv_Volee", false) or C.EstConvoyeur(ply)) end,
        executer = srv("Ramasser") })
    -- 1.0.6 : forcer = maintenir E sur la mallette (plus d'action G)
    A.Ajouter("conv_saisir", { nom = "Saisir la mallette", icone = "police", ordre = 5,
        cible = function(e) return IsValid(e) and e:GetClass() == C.CLASSE_MALLETTE end,
        disponible = function(ply, m) return C.EstPolice(ply) and m:GetNW2Bool("LPConv_Volee", false) end,
        executer = srv("Saisir") })
end
actions()
hook.Add("Initialize", "LPConv.Actions", actions)


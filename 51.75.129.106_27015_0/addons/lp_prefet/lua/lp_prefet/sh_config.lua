-- oink.industries
-- lua source: addons/lp_prefet/lua/lp_prefet/sh_config.lua
--[[-------------------------------------------------------------------------
    lp_prefet : réglages (partagé).
---------------------------------------------------------------------------]]
local cfg = {}
LPPrefet.Config = cfg

-- Nom EXACT du ou des métiers DarkRP qui portent la tenue (tel qu'écrit dans jobs.lua).
cfg.Metiers = {
    ["Préfet de Paris WL"] = true,
}

-- 1.3.0 (25/11) : playermodel du préfet fait sur mesure (pack « Liberty Paris - Préfet ») : grande tenue, broderies argent,
-- casquette en groupe de corps (bodygroup), mains à la première personne assorties. Tête et animations de base de GMod.
cfg.Modele = "models/player/lp_prefet/prefet.mdl"
cfg.Mains = "models/weapons/c_arms_lp_prefet.mdl"
cfg.GroupeCasquette = 1          -- n° du groupe de corps « casquette » (0 = corps) ; valeur 0 = portée, 1 = sans
cfg.NomModele = "Liberty Paris - Préfet"
cfg.Workshop = ""                -- n° Workshop du pack « Liberty Paris - Préfet » (envoyé aux joueurs) ; vide = non envoyé

player_manager.AddValidModel(cfg.NomModele, cfg.Modele)
player_manager.AddValidHands(cfg.NomModele, cfg.Mains, 0, "00000000")

-- nouveau modèle installé ? (sinon : ancienne tenue)
function LPPrefet.Nouveau()
    if LPPrefet._nouveau == nil then LPPrefet._nouveau = util.IsValidModel(cfg.Modele) end
    return LPPrefet._nouveau
end
function LPPrefet.ModeleActif()
    return LPPrefet.Nouveau() and cfg.Modele or cfg.Ancien.Modele
end

-- Tant que le nouveau pack n'est pas installé (serveur ET joueurs), l'ancienne tenue reste utilisée :
-- costume du pack Workshop 412672563 + textures + casquette et épaulettes en bonemerge.
cfg.Ancien = {
    Modele = "models/player/suits/male_07_closed_tie.mdl",
    Matieres = {
        ["suit_sheet*"]  = "models/lp_prefet/veste",
        ["arms"]         = "models/lp_prefet/gants",
        ["tiesandties*"] = "models/lp_prefet/cravate",
    },
    Pieces = { "models/lp_prefet/casquette.mdl", "models/lp_prefet/epaulettes.mdl" },
}

-- 1.1.0 : droit ULX pour porter la tenue sans le métier (!prefet, menu C). Superadmin par défaut.
cfg.Droit = "lp_prefet_tenue"
-- 1.1.1 (15/11) : tout le staff peut la porter (groupes ULX ci-dessous), en plus de ceux qui ont le droit ci-dessus.
cfg.GroupesStaff = {
    modo_test = true, moderateur = true, resp_modo = true, admin = true,
    supermodo = true, resp_staff = true, superadmin = true,
}

-- staff (groupe de la liste) ou droit ULX lp_prefet_tenue ; utilisé par le serveur (contrôle) et le client (menu C)
function LPPrefet.PeutPorter(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    if cfg.GroupesStaff[string.lower(ply:GetUserGroup() or "")] then return true end
    if ULib and ULib.ucl and ULib.ucl.query then return ULib.ucl.query(ply, cfg.Droit) == true end
    return ply:IsSuperAdmin()
end

-- Vérification périodique (s) : remet le modèle et la tenue si un autre système les a changés.
cfg.Verification = 3

-- 1.2.0 : préfet EN POSTE = dans le métier (pas la tenue d'essai !prefet). Donne les droits de la tablette de la
-- préfecture (lp_police ≥ 1.14.14, lp_pompiers ≥ 1.1.1, lp_whitelist ≥ 1.0.2). Partagé : le client n'affiche que
-- ce qu'il peut faire, le serveur vérifie à chaque action.
function LPPrefet.EnPoste(ply)
    if not IsValid(ply) or not ply:IsPlayer() or not ply:Alive() then return false end
    return cfg.Metiers[team.GetName(ply:Team())] == true
end

-- tablette de la préfecture
cfg.Tablette = {
    EffectifsMax = 300,     -- fiches envoyées par corps
    Delai = 0.4,            -- secondes entre deux demandes d'un même préfet
}

function LPPrefet.EstPrefet(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    if ply.LPPrefetEssai then return true end      -- essai superadmin (serveur seulement)
    local nom = team.GetName(ply:Team())
    return nom ~= nil and cfg.Metiers[nom] == true
end


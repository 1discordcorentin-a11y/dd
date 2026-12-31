-- oink.industries
-- lua source: addons/lp_drones/lua/lp_drones/sh_drones.lua
--[[-------------------------------------------------------------------------
    lp_drones : partagé
    - Réglages d'AVDrones ajustés sans toucher à ses fichiers (français, autonomie, gravity gun, HUD).
    - Entrée F4 « Drone de reconnaissance » (catégorie « Équipement RAID », métiers RAID seulement).
    - Entités et tablette AVDrones retirées du menu Q pour les joueurs (staff seulement).
---------------------------------------------------------------------------]]
local cfg = LPDrones.Config

if not AVDrones or not AVDrones.Config then
    print("[lp_drones] AVDrones introuvable : addon « avdrones » absent ou chargé après lp_drones. Drone RAID désactivé.")
    LPDrones.Absent = true
    return
end

-- 1. Langue : AVDrones a déjà rempli AVDrones.Lang (en) ; on prend le français avant le chargement des entités
local fr = AVDrones.Language and AVDrones.Language.fr
if fr then
    for k in pairs(AVDrones.Lang) do AVDrones.Lang[k] = fr[k] or AVDrones.Lang[k] end
    AVDrones.Lang.DroneDescription = "Drone de reconnaissance du RAID\n\nZ Q S D : se déplacer · Saut / Accroupi : monter / descendre\nLa caméra suit ta vue · Recharger : reprendre la main\nPose-le sur son chargeur pour le recharger"
    AVDrones.Lang.PadWelcomeMessage = "Clic droit sur ton drone\npour le relier à la tablette"
    AVDrones.Lang.PadTutorial = "Clic gauche : piloter le drone\nClic droit : relier un autre drone\nRecharger : couper la liaison"
    AVDrones.Lang.PressHelpKey = "Sprint : aide · Recharger : quitter le drone"
end

-- 2. Réglages (la config d'AVDrones reste celle de l'archive : module darkrp = false)
AVDrones.Config.Energy.LossPerTick = cfg.Autonomie
AVDrones.Config.Drone.CanPlayersPickupWithGravGun = false
AVDrones.Config.Drone.OnlyAllowOwnerToLink = true
if CLIENT then
    AVDrones.Config.Hud = AVDrones.Config.Hud or {}
    AVDrones.Config.Hud.OffsetX = ScrW() - 265
    AVDrones.Config.Hud.OffsetY = math.floor(ScrH() * 0.30)   -- sous les notifications de lp_hud (haut à droite)
end

-- 3. Métiers autorisés
function LPDrones.EstRaid(ply)
    if not IsValid(ply) then return false end
    local job = RPExtraTeams and RPExtraTeams[ply:Team()]
    return job ~= nil and job.category == cfg.CategorieMetiers
end

-- 4. F4
hook.Add("loadCustomDarkRPItems", "LPDrones.F4", function()
    local equipes = {}
    for i, job in pairs(RPExtraTeams or {}) do
        if job.category == cfg.CategorieMetiers then equipes[#equipes + 1] = i end
    end
    DarkRP.createCategory{
        name = cfg.Categorie, categorises = "entities", startExpanded = true,
        color = Color(30, 30, 40, 255), sortOrder = 90,
        canSee = function(ply) return LPDrones.EstRaid(ply) end,
    }
    DarkRP.createEntity(cfg.Nom, {
        ent = "entity_drone_base",
        model = "models/anthon/drone_body.mdl",
        category = cfg.Categorie,
        price = cfg.Prix,
        max = 1,
        cmd = cfg.Commande,
        allowed = #equipes > 0 and equipes or nil,
        customCheck = function(ply)
            return LPDrones.EstRaid(ply) and (ply.LPDroneProchain or 0) <= CurTime()
        end,
        CustomCheckFailMsg = function(ply)
            if not LPDrones.EstRaid(ply) then return "Réservé au RAID." end
            return "Drone disponible dans " .. math.ceil((ply.LPDroneProchain or 0) - CurTime()) .. " s."
        end,
        spawn = function(ply, tr) return LPDrones.Deployer and LPDrones.Deployer(ply, tr) end,
    })
end)

-- 5. Menu Q : réservé au staff (Spawnable laissé, AdminOnly)
hook.Add("Initialize", "LPDrones.MenuQ", function()
    timer.Simple(0, function()
        for nom, e in pairs(scripted_ents.GetList()) do
            if string.find(nom, "^entity_drone") then e.t.AdminOnly = true end
        end
        local w = weapons.GetStored("swep_drone_controller")
        if w then w.AdminOnly = true w.PrintName = "Tablette du drone" w.Category = "Drone" end
    end)
end)


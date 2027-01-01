-- oink.industries
-- lua source: addons/lp_illegal/lua/weapons/lp_deal_telephone.lua
--[[-------------------------------------------------------------------------
    lp_illegal : téléphone jetable du Dealer (arme du métier) — 1.7.0 (objets construits par le script : 1.7.2)
    - Clic gauche : ouvrir / fermer le four (point de vente) à l'endroit où l'on se tient.
    - Clic droit  : stock de rue (sachets) et « conditionner » (bocaux du sac à dos weed, caisses de meth proches).
    - R           : refuser le client que l'on regarde (il repart).
    Tout est décidé côté serveur (sv_deal.lua) ; l'arme ne fait que transmettre l'intention.

    1.7.0 — échange en première personne, ENTIÈREMENT piloté par le temps côté client (plus d'animation de séquence) :
    modèle de vue c_grenade du jeu de base (main droite fermée sur un petit objet ; la grenade est cachée), mains du joueur ;
    le mouvement (monter, tenir, tendre vers le client, revenir, redescendre) est calculé dans GetViewModelPosition,
    le sachet puis les billets (cl_deal_objets.lua) sont dessinés dans la main (cl_deal.lua, PostDrawViewModel). Hors échange : rien.
---------------------------------------------------------------------------]]
AddCSLuaFile()

SWEP.PrintName = "Téléphone jetable"
SWEP.Author = "Liberty Paris"
SWEP.Category = "Liberty Paris"
SWEP.Instructions = "Clic gauche : ouvrir / fermer le four · Clic droit : pochons à vendre · R : refuser un client"
SWEP.Spawnable = false
SWEP.AdminOnly = true
SWEP.Slot = 1
SWEP.SlotPos = 6
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false
SWEP.ViewModel = "models/weapons/c_grenade.mdl"
SWEP.ViewModelFOV = 54
SWEP.WorldModel = ""
SWEP.UseHands = true
SWEP.HoldType = "normal"
SWEP.Primary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }

function SWEP:Initialize() self:SetHoldType(self.HoldType) end
function SWEP:Deploy()
    self:SendWeaponAnim(ACT_VM_IDLE)                 -- pose fixe : le mouvement est calculé (GetViewModelPosition)
    return true
end

function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime() + 1)
    if SERVER and LPIllegal.Deal.Basculer then LPIllegal.Deal.Basculer(self:GetOwner()) end
end

function SWEP:SecondaryAttack()
    self:SetNextSecondaryFire(CurTime() + 1)
    if SERVER and LPIllegal.Deal.EnvoyerMenu then LPIllegal.Deal.EnvoyerMenu(self:GetOwner()) end
end

function SWEP:Reload()
    if not SERVER then return end
    local ply = self:GetOwner()
    if not IsValid(ply) or not LPCore or not LPCore.Delai(ply, "LPIllegal.DealRefus", 1) then return end
    if LPIllegal.Deal.Refuser then LPIllegal.Deal.Refuser(ply) end
end

-- appelé par le serveur au début de l'échange : la pose fixe (le reste est calculé côté client)
function SWEP:JouerEchange()
    if SERVER then self:SendWeaponAnim(ACT_VM_IDLE) end
end

if CLIENT then
    local function D() return LPIllegal.Deal end

    -- les mains n'existent à l'écran que pendant l'échange (ou l'aperçu)
    function SWEP:ShouldDrawViewModel() return D().Progression and D().Progression() ~= nil end

    -- la grenade (seul maillage du modèle de vue) est cachée ; les mains, dessinées ensuite, restent visibles
    function SWEP:PreDrawViewModel() render.SetBlend(0) end

    -- mouvement du bras : rotations autour de l'œil (lacet / tangage / roulis) + petites translations (1.7.3)
    -- (avancer franchement le bras fait apparaître le bout de la manche : on tourne plutôt qu'on ne pousse)
    function SWEP:GetViewModelPosition(pos, ang)
        local f = D().Progression and D().Progression()
        if not f or not D().Mouvement or not D().TournerVue then return pos, ang end
        local avant, droite, haut, tangage, lacet, roulis = D().Mouvement(f)
        ang = D().TournerVue(Angle(ang.p, ang.y, ang.r), tangage, lacet, roulis)
        pos = pos + ang:Forward() * avant + ang:Right() * droite + ang:Up() * haut
        return pos, ang
    end

    function SWEP:DrawWorldModel() end
    function SWEP:DrawHUD() if D().DessinerTelephone then D().DessinerTelephone(self) end end
end


-- oink.industries
-- lua source: addons/lp_outils/lua/weapons/lp_taser.lua
--[[-------------------------------------------------------------------------
    lp_taser : pistolet à impulsion électrique (police nationale, RAID)
    Clic gauche : tirer (1 cartouche, ≈ 7 m) · Clic droit : arc d'avertissement · R : recharger
    Touché : la personne tombe face contre terre 6 s (lp_reddition, état « neutralisé ») et peut
    être menottée. Toute la décision est prise par le serveur (compensation de latence comprise).
    Modèle de vue : bras du pistolet HL2 (c_pistol) dont l'arme est masquée ; notre modèle est
    dessiné à sa place (lp_outils_reglage pour ajuster).
---------------------------------------------------------------------------]]
AddCSLuaFile()

SWEP.PrintName    = "Taser"
SWEP.Author       = "Liberty Paris"
SWEP.Category     = "Liberty Paris"
SWEP.Purpose      = "Neutraliser une personne sans la blesser."
SWEP.Instructions = "Clic gauche : tirer · Clic droit : arc d'avertissement · R : recharger"
SWEP.Spawnable    = true          -- visible dans le menu Q (onglet Armes > Liberty Paris), admins seulement
SWEP.AdminOnly    = true
SWEP.Slot         = 1
SWEP.SlotPos      = 6

SWEP.ViewModel    = "models/weapons/c_pistol.mdl"
SWEP.ViewModelFOV = 54
SWEP.UseHands     = true
-- modèle « monde » : pistolet HL2, placé dans la main par le moteur exactement comme une arme TFA ;
-- il n'est jamais dessiné : notre modèle est posé sur sa bouche (attache « muzzle »)
SWEP.WorldModel   = "models/weapons/w_pistol.mdl"
SWEP.HoldType     = "pistol"
SWEP.DrawAmmo     = true
SWEP.DrawCrosshair = false
SWEP.LPOutil      = true

SWEP.Primary = { ClipSize = 1, DefaultClip = 1, Automatic = false, Ammo = "lp_taser_cartouche" }
SWEP.Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }

local function cfg() return LPOutils.Config.Taser end

function SWEP:Initialize()
    self:SetHoldType(self.HoldType)
    if CLIENT then self:DrawShadow(false) end         -- le modèle en main est dessiné à part (sans ombre parasite)
end

function SWEP:SetupDataTables()
    self:NetworkVar("Float", 0, "ArcFin")             -- fin de l'arc d'avertissement (vu par tous)
end

function SWEP:Deploy()
    self:LPModeleVue()
    self:SendWeaponAnim(ACT_VM_DRAW)
    self:SetNextPrimaryFire(CurTime() + 0.4)
    self:SetNextSecondaryFire(CurTime() + 0.4)
    return true
end

-- jamais lâché à la mort (équipement de service)
function SWEP:ShouldDropOnDie() return false end

-- modèle des bras : s'assurer que le modèle de vue est bien celui de l'arme (sinon les mains restent
-- ouvertes, figées en bas à droite : modèle de vue vide ou resté sur l'arme précédente)
function SWEP:LPModeleVue()
    local own = self:GetOwner()
    if not IsValid(own) or not own:IsPlayer() then return end
    local vm = own:GetViewModel()
    if IsValid(vm) and vm:GetModel() ~= self.ViewModel then
        vm:SetWeaponModel(self.ViewModel, self)
        self:SendWeaponAnim(ACT_VM_DRAW)
    end
end

-- bras : après l'animation de sortie, revenir à l'animation de repos (main refermée sur l'objet)
function SWEP:Think()
    local own = self:GetOwner()
    if not IsValid(own) or not own:IsPlayer() then return end
    self:LPModeleVue()
    local vm = own:GetViewModel()
    if IsValid(vm) and vm:GetCycle() >= 0.98 and (self.LPRepos or 0) < CurTime() then
        self.LPRepos = CurTime() + 0.5
        self:SendWeaponAnim(ACT_VM_IDLE)
    end
end


-- le pistolet invisible ne fait ni flamme ni douille
function SWEP:FireAnimationEvent() return true end

---------------------------------------------------------------- tir
function SWEP:PrimaryAttack()
    local own = self:GetOwner()
    if not IsValid(own) or not own:IsPlayer() then return end
    local c = cfg()
    local ok, raison = LPOutils.PeutTirer(own)
    if not ok then
        self:SetNextPrimaryFire(CurTime() + 1)
        if SERVER and raison then LPOutils.Notifier(own, 1, raison) end
        return
    end
    if self:Clip1() <= 0 then
        self:EmitSound(c.Sons.Vide, 60)
        self:SetNextPrimaryFire(CurTime() + 0.4)
        return
    end
    self:SetNextPrimaryFire(CurTime() + c.DelaiTir)
    self:SetNextSecondaryFire(CurTime() + c.DelaiTir)
    self:TakePrimaryAmmo(1)
    self:EmitSound(c.Sons.Tir, 75, math.random(97, 103))
    self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
    own:SetAnimation(PLAYER_ATTACK1)
    own:ViewPunch(Angle(-1.2, math.Rand(-0.4, 0.4), 0))
    if CLIENT then return end

    -- serveur : trajectoire des dards (légère imprécision), joueurs remis à leur position côté tireur
    local dir = own:GetAimVector()
    local ang = dir:Angle()
    dir = dir + ang:Right() * math.Rand(-c.Dispersion, c.Dispersion) + ang:Up() * math.Rand(-c.Dispersion, c.Dispersion)
    dir:Normalize()
    own:LagCompensation(true)
    local tr = util.TraceHull({
        start = own:GetShootPos(), endpos = own:GetShootPos() + dir * c.Portee,
        mins = Vector(-2, -2, -2), maxs = Vector(2, 2, 2), filter = own, mask = MASK_SHOT,
    })
    own:LagCompensation(false)
    LPOutils.Decharge(own, tr)
end

-- arc d'avertissement : ne consomme rien
function SWEP:SecondaryAttack()
    local own = self:GetOwner()
    if not IsValid(own) or not LPOutils.PeutTirer(own) then return end
    self:SetNextSecondaryFire(CurTime() + 1.6)
    self:SetNextPrimaryFire(CurTime() + 0.3)
    self:EmitSound(cfg().Sons.ArcCourt, 70, math.random(97, 103))
    self:SetArcFin(CurTime() + 1.2)
end

function SWEP:Reload()
    local own = self:GetOwner()
    if not IsValid(own) or self:Clip1() >= self.Primary.ClipSize or own:GetAmmoCount(self.Primary.Ammo) <= 0 then return end
    if self:DefaultReload(ACT_VM_RELOAD) then
        self:EmitSound(cfg().Sons.Recharge, 65)
    end
end

---------------------------------------------------------------- client : dessin
if SERVER then return end

function SWEP:PreDrawViewModel(vm)
    -- os calculés AVANT de rendre le pistolet invisible : à opacité 0 le moteur ne les calcule plus,
    -- et les mains (collées aux os) restaient alors figées, ouvertes, à leur position par défaut
    if IsValid(vm) then vm:SetupBones() end
    render.SetBlend(0)                                -- pistolet du jeu masqué (les mains restent : cl_outils)
end

function SWEP:PostDrawViewModel(vm)
    render.SetBlend(1)
    local c = cfg()
    local b = LPOutils.DessinerVue(vm, c.Modele, c.Vue, c.Ancre, c.Bouche)
    if b and self:GetArcFin() > CurTime() then self:Etincelles(b) end
end

function SWEP:DrawWorldModel()
    local c = cfg()
    local b = LPOutils.DessinerMonde(self, c.Modele, c.Monde, c.Ancre, c.Bouche)
    if b then
        self.LPBoucheMonde, self.LPBoucheT = b, CurTime()
        if self:GetArcFin() > CurTime() and self:GetOwner() ~= LocalPlayer() then self:Etincelles(b) end
    end
end

-- arc entre les électrodes : étincelles et lumière bleue, quelques fois par seconde
function SWEP:Etincelles(pos)
    local t = CurTime()
    if (self.LPEtincelleT or 0) > t then return end
    self.LPEtincelleT = t + 0.07
    local ed = EffectData()
    ed:SetOrigin(pos)
    ed:SetNormal(EyeAngles():Forward() * -1)
    ed:SetMagnitude(1)
    ed:SetScale(0.4)
    ed:SetRadius(1)
    util.Effect("StunstickImpact", ed, true, true)
    local l = DynamicLight(self:EntIndex())
    if l then
        l.pos, l.r, l.g, l.b = pos, 120, 170, 255
        l.brightness, l.size, l.decay, l.dietime = 2, 90, 900, t + 0.1
    end
end

-- viseur : point discret, jaune quand une personne est à portée
local function viseur(x, y, actif)
    local col = actif and Color(250, 205, 40) or Color(255, 255, 255, 170)
    surface.SetDrawColor(0, 0, 0, 120)
    surface.DrawRect(x - 2, y - 2, 5, 5)
    surface.SetDrawColor(col)
    surface.DrawRect(x - 1, y - 1, 3, 3)
    if actif then
        for _, d in ipairs({ { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }) do
            surface.DrawRect(x + d[1] * 8 - (d[1] == 0 and 1 or 2), y + d[2] * 8 - (d[2] == 0 and 1 or 2),
                d[1] == 0 and 3 or 5, d[2] == 0 and 3 or 5)
        end
    end
end

function SWEP:DrawHUD()
    local own = self:GetOwner()
    if not IsValid(own) then return end
    local tr = own:GetEyeTrace()
    local e = tr.Entity
    local portee = IsValid(e) and e:IsPlayer() and tr.HitPos:DistToSqr(own:GetShootPos()) <= cfg().Portee ^ 2
    viseur(ScrW() / 2, ScrH() / 2, portee)
end


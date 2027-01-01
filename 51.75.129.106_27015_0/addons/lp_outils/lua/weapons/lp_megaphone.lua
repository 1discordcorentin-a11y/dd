-- oink.industries
-- lua source: addons/lp_outils/lua/weapons/lp_megaphone.lua
--[[-------------------------------------------------------------------------
    lp_megaphone : mégaphone tenu en main (police nationale, RAID)
    Tant qu'il est en main, la voix porte Config.Megaphone.Facteur fois plus loin (lp_outils/sv_outils.lua).
    Clic gauche : sirène « yelp » (délai entre deux sirènes).
---------------------------------------------------------------------------]]
AddCSLuaFile()

SWEP.PrintName    = "Mégaphone"
SWEP.Author       = "Liberty Paris"
SWEP.Category     = "Liberty Paris"
SWEP.Purpose      = "Se faire entendre de loin."
SWEP.Instructions = "Parler (touche de la voix) : ta voix porte plus loin · Clic gauche : sirène"
SWEP.Spawnable    = true          -- visible dans le menu Q (onglet Armes > Liberty Paris), admins seulement
SWEP.AdminOnly    = true
SWEP.Slot         = 4
SWEP.SlotPos      = 6

SWEP.ViewModel    = "models/weapons/c_pistol.mdl"
SWEP.ViewModelFOV = 54
SWEP.UseHands     = true
SWEP.WorldModel   = "models/weapons/w_pistol.mdl"   -- jamais dessiné : repère de la main (voir lp_taser.lua)
SWEP.HoldType     = "pistol"
SWEP.DrawAmmo     = false
SWEP.DrawCrosshair = false
SWEP.LPOutil      = true

SWEP.Primary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }

local function cfg() return LPOutils.Config.Megaphone end

function SWEP:Initialize()
    self:SetHoldType(self.HoldType)
    if CLIENT then self:DrawShadow(false) end         -- le modèle en main est dessiné à part (sans ombre parasite)
end

function SWEP:Deploy()
    self:LPModeleVue()
    self:SendWeaponAnim(ACT_VM_DRAW)
    local own = self:GetOwner()
    if SERVER and IsValid(own) then own.LPMegaphone = self end
    self:EmitSound(cfg().Sons.On, 60)
    return true
end

function SWEP:Holster()
    local own = self:GetOwner()
    if SERVER and IsValid(own) and own.LPMegaphone == self then own.LPMegaphone = nil end
    if IsFirstTimePredicted() then self:EmitSound(cfg().Sons.Off, 55) end
    return true
end

function SWEP:OnRemove()
    local own = self:GetOwner()
    if SERVER and IsValid(own) and own.LPMegaphone == self then own.LPMegaphone = nil end
end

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

function SWEP:FireAnimationEvent() return true end
function SWEP:Reload() end
function SWEP:SecondaryAttack() end

function SWEP:PrimaryAttack()
    local own = self:GetOwner()
    if not IsValid(own) or not own:Alive() then return end
    local c = cfg()
    self:SetNextPrimaryFire(CurTime() + c.DelaiSirene)
    self:EmitSound(c.Sons.Sirene, 95, 100)
end

---------------------------------------------------------------- client
if SERVER then return end

function SWEP:PreDrawViewModel(vm)
    if IsValid(vm) then vm:SetupBones() end           -- voir lp_taser.lua : sinon les mains restent figées
    render.SetBlend(0)
end

function SWEP:PostDrawViewModel(vm)
    render.SetBlend(1)
    local c = cfg()
    LPOutils.DessinerVue(vm, c.Modele, c.Vue, c.Ancre)
end

function SWEP:DrawWorldModel()
    local c = cfg()
    LPOutils.DessinerMonde(self, c.Modele, c.Monde, c.Ancre)
end

-- rappel discret en bas de l'écran
function SWEP:DrawHUD()
    local own = self:GetOwner()
    if not IsValid(own) then return end
    local parle = own:IsSpeaking()
    local x, y = ScrW() / 2, ScrH() - 150
    local texte = parle and "Mégaphone : ta voix porte loin" or "Mégaphone en main · parle pour te faire entendre de loin · clic gauche : sirène"
    surface.SetFont("DermaDefaultBold")
    local w, h = surface.GetTextSize(texte)
    draw.RoundedBox(8, x - w / 2 - 12, y - 6, w + 24, h + 12, Color(11, 20, 40, 200))
    draw.SimpleText(texte, "DermaDefaultBold", x, y, parle and Color(240, 200, 60) or Color(243, 239, 227), TEXT_ALIGN_CENTER)
end


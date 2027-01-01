-- oink.industries
-- lua source: addons/lp_enceinte/lua/weapons/lp_enceinte_main.lua
--[[ Liberty Paris : enceinte tenue en main (lp_enceinte 2). La radio 3D Stream Radio est attachée au joueur :
     la musique le suit. Clic gauche : poser l'enceinte devant soi · Clic droit : menu de l'enceinte. ]]
AddCSLuaFile()
SWEP.PrintName = "Enceinte"
SWEP.Author = "Liberty Paris"
SWEP.Instructions = "Clic gauche : poser · Clic droit : menu"
SWEP.Category = "Liberty Paris"
SWEP.Spawnable = false
SWEP.Slot = 1
SWEP.SlotPos = 6
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false
SWEP.ViewModel = ""
SWEP.WorldModel = "models/props_lab/citizenradio.mdl"   -- jamais dessiné : sans modèle, le jeu n'appelle pas DrawWorldModel
SWEP.HoldType = "slam"
SWEP.Primary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }

-- position dans la main droite (à régler en jeu si besoin)
SWEP.LPMain = { pos = Vector(4, -2, -6), ang = Angle(-10, 190, 180) }
-- position en vue à la 1re personne (devant, en bas à droite)
SWEP.LPVue = { pos = Vector(18, -9, -11), ang = Angle(0, 200, 0) }

function SWEP:Initialize() self:SetHoldType(self.HoldType) end
function SWEP:Deploy() self:SetHoldType(self.HoldType) return true end

function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime() + 1)
    if SERVER and IsValid(self:GetOwner()) then LPEnceinte.PoserDevant(self:GetOwner()) end
end
function SWEP:SecondaryAttack()
    self:SetNextSecondaryFire(CurTime() + 0.5)
    if SERVER and IsValid(self:GetOwner()) then LPEnceinte.OuvrirMenu(self:GetOwner()) end
end
function SWEP:Reload() end
function SWEP:ShouldDropOnDie() return false end    -- à la mort, lp_enceinte pose l'enceinte au sol

if CLIENT then
    local function modele(self)
        if not IsValid(self.LPModele) then
            self.LPModele = ClientsideModel(LPEnceinte.Config.Modele, RENDERGROUP_OPAQUE)
            if IsValid(self.LPModele) then self.LPModele:SetNoDraw(true) self.LPModele:SetModelScale(0.8) end
        end
        return self.LPModele
    end

    function SWEP:DrawWorldModel(flags)
        local m = modele(self)
        local p = self:GetOwner()
        if not IsValid(m) then return end
        if not IsValid(p) then m:SetPos(self:GetPos()) m:SetAngles(self:GetAngles()) m:SetupBones() m:DrawModel() return end
        local os = p:LookupBone("ValveBiped.Bip01_R_Hand")
        local mat = os and p:GetBoneMatrix(os)
        if not mat then return end
        local pos, ang = LocalToWorld(self.LPMain.pos, self.LPMain.ang, mat:GetTranslation(), mat:GetAngles())
        m:SetPos(pos) m:SetAngles(ang) m:SetupBones() m:DrawModel()
    end

    -- 1re personne : l'enceinte en bas à droite de l'écran (pas de modèle de vue)
    function SWEP:DrawHUD()
        local m = modele(self)
        if not IsValid(m) then return end
        local o, a = EyePos(), EyeAngles()
        local pos, ang = LocalToWorld(self.LPVue.pos, self.LPVue.ang, o, a)
        cam.Start3D(o, a, LocalPlayer():GetFOV(), 0, 0, ScrW(), ScrH(), 1, 200)
            render.ClearDepth()
            m:SetPos(pos + a:Up() * math.sin(RealTime() * 2) * 0.15)
            m:SetAngles(ang)
            m:SetupBones()
            m:DrawModel()
        cam.End3D()
    end

    function SWEP:OnRemove() if IsValid(self.LPModele) then self.LPModele:Remove() end end
    function SWEP:Holster() return true end
end


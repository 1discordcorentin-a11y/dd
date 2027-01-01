-- oink.industries
-- lua source: addons/lp_gofast/lua/weapons/lp_gofast_porte.lua
--[[-------------------------------------------------------------------------
    lp_gofast_porte : un ballot dans les bras (go-fast)
    Clic gauche au coffre d'un véhicule : charger · Clic droit : poser au sol.
    On avance moins vite ; on ne peut pas entrer dans un véhicule ; mort = le ballot tombe.
---------------------------------------------------------------------------]]
AddCSLuaFile()
SWEP.PrintName    = "Ballot"
SWEP.Author       = "Liberty Paris"
SWEP.Instructions = "Clic gauche au coffre : charger · Clic droit : poser"
SWEP.Spawnable    = false
SWEP.Slot         = 5
SWEP.SlotPos      = 9
SWEP.ViewModel    = ""
SWEP.WorldModel   = "models/props_junk/garbage_bag001a.mdl"   -- jamais dessiné tel quel (DrawWorldModel)
SWEP.UseHands     = false
SWEP.HoldType     = "slam"
SWEP.DrawAmmo     = false
SWEP.DrawCrosshair = false
SWEP.Primary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }

function SWEP:Initialize()
    self:SetHoldType("slam")
    if CLIENT then self:DrawShadow(false) end
end
function SWEP:ShouldDropOnDie() return false end
function SWEP:Reload() end

-- on ne range pas un ballot : il faut le charger ou le poser
-- (sauf contrainte : mains en l'air, taser, menottes → le ballot tombe au sol)
function SWEP:Holster()
    local own = self:GetOwner()
    if not IsValid(own) or not own:Alive() or self.LPLacher == true then return true end
    local contraint = (LPReddition and LPReddition.Entrave and LPReddition.Entrave(own))
        or (LPPolice and LPPolice.EstMenotte and LPPolice.EstMenotte(own))
    if contraint then
        self.LPLacher = true
        if SERVER then timer.Simple(0, function() if IsValid(own) then LPGoFast.Poser(own) end end) end
        return true
    end
    return false
end

function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime() + 0.6)
    if SERVER then LPGoFast.Charger(self:GetOwner()) end
end

function SWEP:SecondaryAttack()
    self:SetNextSecondaryFire(CurTime() + 0.6)
    if SERVER then
        self.LPLacher = true
        LPGoFast.Poser(self:GetOwner())
    end
end

-- lent quand on porte (même calcul client et serveur : pas de saccade)
hook.Add("SetupMove", "LPGoFast.Porter", function(ply, mv)
    local w = ply:GetActiveWeapon()
    if IsValid(w) and w:GetClass() == "lp_gofast_porte" then
        mv:SetMaxClientSpeed(mv:GetMaxClientSpeed() * LPGoFast.Config.PorterVitesse)
        mv:SetButtons(bit.band(mv:GetButtons(), bit.bnot(IN_JUMP)))
    end
end)

if SERVER then return end

local sac
local function modele()
    if IsValid(sac) then return sac end
    sac = ClientsideModel(LPGoFast.Config.ModeleBallot, RENDERGROUP_OPAQUE)
    if IsValid(sac) then sac:SetNoDraw(true) end
    return sac
end

-- vu par les autres : entre les deux mains
function SWEP:DrawWorldModel()
    local p = self:GetOwner()
    local m = modele()
    if not IsValid(m) then return end
    if IsValid(p) then
        local ir, il = p:LookupBone("ValveBiped.Bip01_R_Hand"), p:LookupBone("ValveBiped.Bip01_L_Hand")
        local mr, ml = ir and p:GetBoneMatrix(ir), il and p:GetBoneMatrix(il)
        if mr and ml then
            local pos = (mr:GetTranslation() + ml:GetTranslation()) * 0.5 + p:GetForward() * 4
            m:SetPos(pos)
            m:SetAngles(Angle(0, p:EyeAngles().y, 90))
            m:SetupBones()
            m:DrawModel()
            return
        end
    end
    m:SetPos(self:GetPos())
    m:SetAngles(self:GetAngles())
    m:SetupBones()
    m:DrawModel()
end

-- 1re personne : le ballot devant soi, en bas de l'écran
function SWEP:DrawHUD()
    local m = modele()
    if IsValid(m) then
        local ep, ea = EyePos(), EyeAngles()
        cam.Start3D(ep, ea, 70)
            m:SetPos(ep + ea:Forward() * 20 - ea:Up() * 13)
            m:SetAngles(Angle(0, ea.y + 10, 90))
            m:SetupBones()
            m:DrawModel()
        cam.End3D()
    end
    local t1 = "Clic gauche au coffre : charger"
    local t2 = "Clic droit : poser au sol"
    draw.SimpleTextOutlined(t1, "DermaDefaultBold", ScrW() / 2, ScrH() - 170, Color(243, 239, 227), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color(0, 0, 0, 180))
    draw.SimpleTextOutlined(t2, "DermaDefaultBold", ScrW() / 2, ScrH() - 152, Color(198, 163, 94), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color(0, 0, 0, 180))
end


-- oink.industries
-- lua source: addons/lp_sonorisation/lua/weapons/weapon_lpsono_guide.lua
if SERVER then AddCSLuaFile() end
SWEP.Base="weapon_base"
SWEP.PrintName="Porte-bloc de sonorisation"
SWEP.Category="Liberty Paris • Sonorisation"
SWEP.Instructions="Clic droit pour ouvrir le menu ou les options. Clic gauche pour poser."
SWEP.Spawnable=true
SWEP.AdminOnly=true
SWEP.Slot=5
SWEP.SlotPos=3
SWEP.DrawAmmo=false
SWEP.DrawCrosshair=true
SWEP.ViewModel="models/props_lab/clipboard.mdl"
SWEP.WorldModel=SWEP.ViewModel
SWEP.ViewModelFOV=60
SWEP.Primary={ClipSize=-1,DefaultClip=-1,Automatic=false,Ammo="none"}
SWEP.Secondary={ClipSize=-1,DefaultClip=-1,Automatic=false,Ammo="none"}

function SWEP:Initialize() self:SetHoldType("slam") end
function SWEP:Deploy() self:SetHoldType("slam") return true end
function SWEP:PrimaryAttack() end
function SWEP:Reload() end
function SWEP:SecondaryAttack()
    self:SetNextSecondaryFire(CurTime()+.3)
    if CLIENT then return end
    local p=self:GetOwner()
    if not LP_Sono or not LP_Sono.ToolEquipped(p) or p:GetActiveWeapon()~=self then return end
    net.Start("lp_sono_guide")
    net.WriteUInt(0,16)
    net.Send(p)
end

if SERVER then return end
function SWEP:GetViewModelPosition(pos,ang)
    local a=Angle(ang.p,ang.y,ang.r)
    local origin=pos+a:Forward()*21+a:Right()*10-a:Up()*9
    a:RotateAroundAxis(a:Right(),-42)
    a:RotateAroundAxis(a:Up(),-90)
    return origin,a
end
function SWEP:DrawWorldModel()
    local p=self:GetOwner()
    if not IsValid(p) then self:DrawModel() return end
    local bone=p:LookupBone("ValveBiped.Bip01_R_Hand")
    local m=bone and p:GetBoneMatrix(bone)
    if not m then return end
    local pos,ang=LocalToWorld(Vector(4,1,-2),Angle(0,90,90),m:GetTranslation(),m:GetAngles())
    self:SetRenderOrigin(pos)
    self:SetRenderAngles(ang)
    self:DrawModel()
    self:SetRenderOrigin()
    self:SetRenderAngles()
end


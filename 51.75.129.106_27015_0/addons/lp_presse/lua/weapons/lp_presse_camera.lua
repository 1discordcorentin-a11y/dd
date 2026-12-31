-- oink.industries
-- lua source: addons/lp_presse/lua/weapons/lp_presse_camera.lua
--[[ Liberty Paris : caméra d'épaule de Liberty Info (lp_presse).
     Clic gauche : lancer / couper le direct · Clic droit : zoom (×1, ×2, ×4) · R : fenêtre de rédaction ]]
AddCSLuaFile()
SWEP.PrintName = "Caméra Liberty Info"
SWEP.Author = "Liberty Paris"
SWEP.Instructions = "Clic gauche : direct · Clic droit : zoom · R : rédaction"
SWEP.Category = "Liberty Paris"
SWEP.Spawnable = false
SWEP.Slot = 2
SWEP.SlotPos = 5
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false
SWEP.ViewModel = ""
SWEP.WorldModel = "models/dav0r/camera.mdl"   -- modèle du jeu de base, jamais dessiné : sans modèle, le jeu n'appelle pas DrawWorldModel
SWEP.HoldType = "rpg"
SWEP.Primary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.LPPresse = "camera"

function SWEP:Initialize() self:SetHoldType(self.HoldType) end
function SWEP:Deploy() self:SetHoldType(self.HoldType) return true end
function SWEP:ShouldDropOnDie() return false end

function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime() + 1)
    if CLIENT and IsFirstTimePredicted() then
        local P = LPPresse
        if LocalPlayer():GetNW2Bool("lpp_direct", false) then
            P.Action(P.OP.DIRECT, function() net.WriteBool(false) net.WriteString("") end)
        else
            P.DemanderTitre()
        end
    end
end

function SWEP:SecondaryAttack()
    self:SetNextSecondaryFire(CurTime() + 0.35)
    if SERVER and IsValid(self:GetOwner()) then LPPresse.Zoomer(self:GetOwner()) end
    if CLIENT and IsFirstTimePredicted() then surface.PlaySound("buttons/lightswitch2.wav") end
end

function SWEP:Reload()
    if CLIENT and (self.LPReload or 0) < RealTime() and IsFirstTimePredicted() then
        self.LPReload = RealTime() + 1
        LPPresse.OuvrirRedaction()
    end
end

function SWEP:Holster()
    if SERVER and IsValid(self:GetOwner()) then LPPresse.CouperDirect(self:GetOwner(), "caméra rangée") end
    return true
end
function SWEP:OnRemove()
    if SERVER and IsValid(self:GetOwner()) then LPPresse.CouperDirect(self:GetOwner(), "caméra retirée") end
    if CLIENT and IsValid(self.LPModele) then self.LPModele:Remove() end
end

-- zoom vu par le journaliste (les spectateurs ont le même champ de vision : sh_config Direct.Zooms)
local function facteur(self)
    local o = self:GetOwner()
    if not IsValid(o) then return 1 end
    local Z = LPPresse.Config.Direct.Zooms
    return (Z[o:GetNW2Int("lpp_zoom", 1)] or Z[1]) / Z[1]
end
function SWEP:TranslateFOV(fov) return fov * facteur(self) end
function SWEP:AdjustMouseSensitivity() return facteur(self) end

if CLIENT then
    local cfg = LPPresse.Config
    local LUEUR = Material("sprites/light_glow02_add")
    local function modele(self)
        if not IsValid(self.LPModele) then
            local m = file.Exists(cfg.Modeles.Camera, "GAME") and cfg.Modeles.Camera or cfg.Modeles.CameraSecours   -- fichier présent = pack installé
            self.LPModele = ClientsideModel(m, RENDERGROUP_OPAQUE)
            if IsValid(self.LPModele) then self.LPModele:SetNoDraw(true) end
        end
        return self.LPModele
    end

    function SWEP:DrawWorldModel(flags)
        local m, p = modele(self), self:GetOwner()
        if not IsValid(m) then return end
        if not IsValid(p) then m:SetPos(self:GetPos()) m:SetAngles(self:GetAngles()) m:SetupBones() m:DrawModel() return end
        local pos, ang = LPPresse.PlacerEnMain(p, self:GetClass())
        if not pos then return end
        local r = LPPresse.Reglages[self:GetClass()]
        m:SetModelScale(r.echelle or 1)
        m:SetPos(pos) m:SetAngles(ang) m:SetupBones() m:DrawModel()
        -- voyant rouge de la caméra pendant le direct
        if p:GetNW2Bool("lpp_direct", false) and math.sin(RealTime() * 5) > 0 then
            render.SetMaterial(LUEUR)
            render.DrawSprite(m:LocalToWorld(Vector(7.1, 0, 3.3)), 5, 5, Color(255, 30, 40))
        end
    end
    function SWEP:DrawHUD() end
end


-- oink.industries
-- lua source: addons/lp_presse/lua/weapons/lp_presse_micro.lua
--[[ Liberty Paris : micro Liberty Info (lp_presse).
     Tenu en main près d'une caméra en direct (Direct.PorteeMicro) : la voix de celui qui le tient et des personnes à
     côté (Direct.RayonMicro) passe dans le direct. Clic gauche : tendre le micro (geste). ]]
AddCSLuaFile()
SWEP.PrintName = "Micro Liberty Info"
SWEP.Author = "Liberty Paris"
SWEP.Instructions = "Clic gauche : tendre le micro"
SWEP.Category = "Liberty Paris"
SWEP.Spawnable = false
SWEP.Slot = 2
SWEP.SlotPos = 6
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false
SWEP.ViewModel = ""
SWEP.WorldModel = "models/props_junk/PopCan01a.mdl"   -- jamais dessiné : sans modèle, le jeu n'appelle pas DrawWorldModel
SWEP.HoldType = "pistol"
SWEP.Primary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.LPPresse = "micro"

function SWEP:Initialize() self:SetHoldType(self.HoldType) end
function SWEP:Deploy() self:SetHoldType(self.HoldType) return true end
function SWEP:ShouldDropOnDie() return false end
function SWEP:SecondaryAttack() end
function SWEP:Reload()
    if CLIENT and (self.LPReload or 0) < RealTime() and IsFirstTimePredicted() then
        self.LPReload = RealTime() + 1
        LPPresse.OuvrirRedaction()
    end
end

function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime() + 1.2)
    local o = self:GetOwner()
    if SERVER and IsValid(o) then
        o:DoAnimationEvent(ACT_GMOD_GESTURE_ITEM_GIVE)
    end
end

if CLIENT then
    local P = LPPresse
    local cfg = P.Config
    local function modele(self)
        if not IsValid(self.LPModele) then
            local m = file.Exists(cfg.Modeles.Micro, "GAME") and cfg.Modeles.Micro or cfg.Modeles.MicroSecours   -- fichier présent = pack installé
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
        local r = P.Reglages[self:GetClass()]
        m:SetModelScale(r.echelle or 1)
        m:SetPos(pos) m:SetAngles(ang) m:SetupBones() m:DrawModel()
    end

    -- 1re personne : le micro en bas à droite + état de la liaison avec la caméra
    function SWEP:DrawHUD()
        local m = modele(self)
        if IsValid(m) and not LocalPlayer():ShouldDrawLocalPlayer() then      -- 1re personne seulement
            local o, a = EyePos(), EyeAngles()
            local pos, ang = LocalToWorld(Vector(13, -6.5, -7.5), Angle(-30, 8, 0), o, a)
            cam.Start3D(o, a, LocalPlayer():GetFOV(), 0, 0, ScrW(), ScrH(), 1, 200)
                render.ClearDepth()
                m:SetModelScale(1)
                m:SetPos(pos + a:Up() * math.sin(RealTime() * 2) * 0.1)
                m:SetAngles(ang)
                m:SetupBones()
                m:DrawModel()
            cam.End3D()
        end
        local lie
        local portee = cfg.Direct.PorteeMicro ^ 2
        for _, j in ipairs(P.DirectsEnCours()) do
            if j:GetPos():DistToSqr(LocalPlayer():GetPos()) <= portee then lie = j break end
        end
        local S, C = P.S, P.C
        local txt = lie and ("Micro relié au direct · " .. lie:GetNW2String("lpp_titre", "")) or "Micro : aucune caméra en direct à proximité"
        surface.SetFont("LPPresse.Petit")
        local w = surface.GetTextSize(txt) + S(40)
        local x, y = ScrW() / 2 - w / 2, ScrH() - S(170)
        draw.RoundedBox(S(8), x, y, w, S(30), C.Fond)
        draw.RoundedBox(S(5), x + S(12), y + S(10), S(10), S(10), lie and C.Rouge or C.Doux)
        draw.SimpleText(txt, "LPPresse.Petit", x + S(30), y + S(15), lie and C.Texte or C.Gris, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    function SWEP:OnRemove() if IsValid(self.LPModele) then self.LPModele:Remove() end end
end


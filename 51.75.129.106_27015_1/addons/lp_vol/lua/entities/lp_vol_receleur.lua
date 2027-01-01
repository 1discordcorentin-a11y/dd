-- oink.industries
-- lua source: addons/lp_vol/lua/entities/lp_vol_receleur.lua
--[[-------------------------------------------------------------------------
    lp_vol_receleur : PNJ receleur de véhicules volés (E pour lui parler). Posé par lp_vol_poser (sv_receleur.lua).
    Nom affiché seulement de près (discret).
---------------------------------------------------------------------------]]
AddCSLuaFile()
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Receleur"
ENT.Spawnable = false
ENT.AutomaticFrameAdvance = true
ENT.RenderGroup = RENDERGROUP_OPAQUE

function ENT:Initialize()
    if SERVER then
        self:SetModel(LPVol and LPVol.Config.Receleur.Modele or "models/player/group03/male_06.mdl")
        self:SetSolid(SOLID_BBOX)
        self:SetCollisionBounds(Vector(-14, -14, 0), Vector(14, 14, 72))
        self:SetMoveType(MOVETYPE_NONE)
        self:SetUseType(SIMPLE_USE)
    end
    local seq = self:LookupSequence("idle_all_01")
    if not seq or seq < 0 then seq = self:LookupSequence("idle_subtle") end
    if seq and seq >= 0 then self:ResetSequence(seq) end
end

function ENT:Think()
    self:NextThink(CurTime() + 0.1)
    return true
end

if SERVER then
    function ENT:Use(ply)
        if LPVol and LPVol.Receleur then LPVol.Receleur(ply, self) end
    end
    function ENT:UpdateTransmitState() return TRANSMIT_PVS end
else
    local fond, texte = Color(11, 20, 40, 200), Color(230, 230, 230)
    function ENT:Draw()
        self:DrawModel()
        local ep = EyePos()
        local d2 = ep:DistToSqr(self:GetPos())
        if d2 > 220 ^ 2 then return end
        local a = math.Clamp(1 - (math.sqrt(d2) - 150) / 70, 0, 1)
        local pos = self:GetPos() + Vector(0, 0, 80)
        local ang = Angle(0, (ep - pos):Angle().y + 90, 90)
        local nom = LPVol and LPVol.Config.Receleur.Nom or "Receleur"
        cam.Start3D2D(pos, ang, 0.1)
            surface.SetFont("DermaLarge")
            local w = surface.GetTextSize(nom)
            draw.RoundedBox(8, -w / 2 - 14, -6, w + 28, 44, ColorAlpha(fond, 200 * a))
            draw.SimpleText(nom, "DermaLarge", 0, 16, ColorAlpha(texte, 255 * a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        cam.End3D2D()
    end
end


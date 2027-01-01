-- oink.industries
-- lua source: addons/lp_garage/lua/entities/lp_garage_pnj.lua
--[[-------------------------------------------------------------------------
    lp_garage_pnj : vendeur de concession ou gardien de garage (E pour lui parler)
    Placé par le serveur sur les points « concession » / « garage » (lp_garage_poser).
    NW2 : LPType (concession / garage), LPRef (id de la concession), LPNom (nom affiché)
---------------------------------------------------------------------------]]
AddCSLuaFile()
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Garage (PNJ)"
ENT.Spawnable = false
ENT.AutomaticFrameAdvance = true
ENT.RenderGroup = RENDERGROUP_OPAQUE

function ENT:Initialize()
    if SERVER then
        self:SetModel(self.LPModele or "models/player/group01/male_02.mdl")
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
        if IsValid(ply) and ply:IsPlayer() and LPGarage and LPGarage.Ouvrir then LPGarage.Ouvrir(ply, self) end
    end
    function ENT:UpdateTransmitState() return TRANSMIT_PVS end
else
    local fond, texte, doux = Color(11, 20, 40, 220), Color(243, 239, 227), Color(198, 163, 94)
    surface.CreateFont("LPGarage.PNJ", { font = "LP Manrope ExtraBold", size = 26, weight = 800, extended = true })
    surface.CreateFont("LPGarage.PNJSous", { font = "LP Manrope SemiBold", size = 18, weight = 600, extended = true })
    function ENT:Draw()
        self:DrawModel()
        local ep = EyePos()
        local d2 = ep:DistToSqr(self:GetPos())
        if d2 > 500 ^ 2 then return end
        local a = math.Clamp(1 - (math.sqrt(d2) - 350) / 150, 0, 1)
        local pos = self:GetPos() + Vector(0, 0, 82)
        local ang = Angle(0, (ep - pos):Angle().y + 90, 90)
        local nom = self:GetNW2String("LPNom", "Garage")
        local ty = self:GetNW2String("LPType")
        local sous = (ty == "concession" and "Concession") or (ty == "service" and "Service") or "Garage"
        cam.Start3D2D(pos, ang, 0.1)
            surface.SetFont("LPGarage.PNJ")
            local w = surface.GetTextSize(nom)
            draw.RoundedBox(10, -w / 2 - 18, -8, w + 36, 62, ColorAlpha(fond, 220 * a))
            draw.SimpleText(sous, "LPGarage.PNJSous", 0, 0, ColorAlpha(doux, 255 * a), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
            draw.SimpleText(nom, "LPGarage.PNJ", 0, 20, ColorAlpha(texte, 255 * a), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        cam.End3D2D()
    end
end


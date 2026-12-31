-- oink.industries
-- lua source: addons/lp_police/lua/entities/lp_police_garde.lua
--[[-------------------------------------------------------------------------
    lp_police : PNJ « officier de garde » (posé par le staff : lp_police_garde_poser)
    E par un agent en service : ouvre l'écrou des personnes menottées à proximité.
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Officier de garde"
ENT.Category = "Liberty Paris"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.AutomaticFrameAdvance = true
ENT.RenderGroup = RENDERGROUP_OPAQUE

function ENT:Animer()
    local seq = self:LookupSequence("idle_all_01")
    if not seq or seq < 0 then seq = self:SelectWeightedSequence(ACT_HL2MP_IDLE) end
    if seq and seq >= 0 then
        self:ResetSequence(seq)
        self:SetPlaybackRate(1)
    end
end

if SERVER then
    function ENT:Initialize()
        local mdl = LPPolice and LPPolice.Config.Prison.PNJModele or "models/player/police.mdl"
        if not util.IsValidModel(mdl) then mdl = "models/player/police.mdl" end
        self:SetModel(mdl)
        self:SetMoveType(MOVETYPE_NONE)
        self:SetSolid(SOLID_BBOX)
        self:SetCollisionBounds(Vector(-14, -14, 0), Vector(14, 14, 72))
        self:SetUseType(SIMPLE_USE)
        self:Animer()
    end

    function ENT:Think()
        self:NextThink(CurTime() + 0.1)
        return true
    end

    function ENT:Use(ply)
        if not IsValid(ply) or not ply:IsPlayer() then return end
        if (ply.LPPolGardeUse or 0) > CurTime() then return end
        ply.LPPolGardeUse = CurTime() + 1
        if LPPolice and LPPolice.Prison then LPPolice.Prison.OuvrirEcrou(ply, self) end
    end

    function ENT:CanTool() return false end
    function ENT:OnTakeDamage() end
else
    surface.CreateFont("LPPolGarde.Titre", { font = "LP Manrope Bold", size = 34, weight = 700, extended = true })
    surface.CreateFont("LPPolGarde.Sous", { font = "LP Manrope SemiBold", size = 22, weight = 600, extended = true })

    function ENT:Initialize() self:Animer() end

    function ENT:Draw()
        self:DrawModel()
        local dist = LocalPlayer():GetPos():DistToSqr(self:GetPos())
        if dist > 350 * 350 then return end
        local a = 255 * math.Clamp((350 - math.sqrt(dist)) / 90, 0, 1)
        local haut = self:GetPos() + Vector(0, 0, 84)
        local ang = Angle(0, LocalPlayer():EyeAngles().y - 90, 90)
        local agent = LPPolice and LPPolice.EstAgent(LocalPlayer())
        cam.Start3D2D(haut, ang, 0.08)
            surface.SetFont("LPPolGarde.Titre")
            local w = math.max(380, surface.GetTextSize("Officier de garde") + 70)
            draw.RoundedBox(22, -w / 2, -46, w, 92, Color(11, 20, 40, 235 * a / 255))
            draw.RoundedBox(3, -w / 2 + 22, -12, 6, 24, Color(91, 141, 239, a))
            draw.SimpleText("Officier de garde", "LPPolGarde.Titre", 10, -14, Color(243, 239, 227, a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            draw.SimpleText(agent and "E · mise en cellule" or "Commissariat", "LPPolGarde.Sous", 10, 22, Color(155, 164, 185, a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        cam.End3D2D()
    end
end


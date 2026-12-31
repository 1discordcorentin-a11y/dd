-- oink.industries
-- lua source: addons/lp_tenues/lua/entities/lp_armoire.lua
--[[-------------------------------------------------------------------------
    lp_tenues : armoire / vestiaire (entité posée par le staff, voir sv_armoires.lua)
    Touche E : ouvre le choix de tenue du type de l'armoire.
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Armoire"
ENT.Category = "Liberty Paris"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_OPAQUE

if SERVER then
    function ENT:Initialize()
        self:SetModel(LPTenues and LPTenues.ArmoireModele or "models/props_c17/lockers001a.mdl")
        self:PhysicsInit(SOLID_VPHYSICS)
        self:SetMoveType(MOVETYPE_NONE)
        self:SetSolid(SOLID_VPHYSICS)
        self:SetUseType(SIMPLE_USE)
        local phys = self:GetPhysicsObject()
        if IsValid(phys) then phys:EnableMotion(false) end
    end

    function ENT:SetArmoire(typ, id)
        self:SetNW2String("LPArmoire_Type", typ)
        self.LPId = id
    end

    function ENT:Use(ply)
        if not IsValid(ply) or not ply:IsPlayer() then return end
        if (ply.LPArmoireUse or 0) > CurTime() then return end
        ply.LPArmoireUse = CurTime() + 1
        if ply:GetPos():DistToSqr(self:GetPos()) > (LPTenues.ArmoireDistance + 50) ^ 2 then return end
        self:EmitSound("doors/door_metal_thin_open1.wav", 60)
        LPTenues.OuvrirArmoire(ply, self)
    end

    -- jamais nettoyée par un « cleanup » de joueur ni détruite
    function ENT:CanTool() return false end
    function ENT:OnTakeDamage() end
else
    surface.CreateFont("LPArmoire.Titre", { font = "LP Manrope Bold", size = 34, weight = 700, extended = true })
    surface.CreateFont("LPArmoire.Sous", { font = "LP Manrope SemiBold", size = 22, weight = 600, extended = true })

    function ENT:Draw()
        self:DrawModel()
        local dist = LocalPlayer():GetPos():DistToSqr(self:GetPos())
        if dist > 300 * 300 then return end
        local def = LPTenues and LPTenues.Armoires[self:GetNW2String("LPArmoire_Type", "")]
        if not def then return end
        local a = 255 * math.Clamp((300 - math.sqrt(dist)) / 80, 0, 1)
        local c = self:OBBCenter()
        local haut = self:LocalToWorld(Vector(c.x, c.y, self:OBBMaxs().z + 10))   -- centré au-dessus du meuble
        local ang = Angle(0, LocalPlayer():EyeAngles().y - 90, 90)
        cam.Start3D2D(haut, ang, 0.08)
            surface.SetFont("LPArmoire.Titre")
            local w = math.max(360, surface.GetTextSize(def.nom) + 60)
            draw.RoundedBox(22, -w / 2, -46, w, 92, Color(27, 35, 51, 235 * a / 255))
            draw.SimpleText(def.nom, "LPArmoire.Titre", 0, -14, Color(240, 240, 242, a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            draw.SimpleText("E · changer de tenue", "LPArmoire.Sous", 0, 22, Color(152, 163, 184, a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        cam.End3D2D()
    end
end


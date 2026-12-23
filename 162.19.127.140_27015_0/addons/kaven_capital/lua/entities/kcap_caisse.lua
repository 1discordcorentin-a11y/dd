-- oink.industries
-- lua source: addons/kaven_capital/lua/entities/kcap_caisse.lua




AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Marchandise"
ENT.Author = "Kaven RP"
ENT.Spawnable = false

if SERVER then
    function ENT:Initialize()
        local d = self.Donnees
        self:SetModel(KavenCapital.ModeleCaisse(d and d.type))
        self:PhysicsInit(SOLID_VPHYSICS)
        self:SetMoveType(MOVETYPE_VPHYSICS)
        self:SetSolid(SOLID_VPHYSICS)
        self:SetUseType(SIMPLE_USE)
        self:SetCollisionGroup(COLLISION_GROUP_WEAPON)
        local phys = self:GetPhysicsObject()
        if IsValid(phys) then phys:Wake() end
    end

    function ENT:Use(ply)
        if not IsValid(ply) or not ply:IsPlayer() then return end
        if (self.ProchainUsage or 0) > CurTime() then return end
        self.ProchainUsage = CurTime() + 0.5
        KavenCapital.RamasserCaisse(ply, self)
    end
    return
end

function ENT:Draw()
    self:DrawModel()
end

function ENT:DrawTranslucent()
    local eye = LocalPlayer():EyePos()
    if self:GetPos():DistToSqr(eye) > 450 * 450 then return end
    if not KavenCapital.PolicesPretes() then return end
    local C = KavenCapital.Couleurs
    local pos = self:GetPos() + Vector(0, 0, self:OBBMaxs().z + 16)
    local ang = (eye - pos):Angle()
    cam.Start3D2D(pos, Angle(0, ang.y + 90, 90), 0.08)
        local titre = self:GetNWString("kcap_produit", "Marchandise")
        local sous = "E pour ramasser · " .. string.Comma(self:GetNWInt("kcap_valeur", 0)):gsub(",", " ") .. " $"
        surface.SetFont("KC_3D_Texte")
        local w = math.max(surface.GetTextSize(titre), surface.GetTextSize(sous)) + 60
        draw.RoundedBox(24, -w / 2, -52, w, 112, C.encre)
        draw.RoundedBox(22, -w / 2 + 3, -55, w - 6, 110, C.fond)
        draw.SimpleText(titre, "KC_3D_Texte", 0, -22, C.or_, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(sous, "KC_3D_Texte", 0, 24, C.craie, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    cam.End3D2D()
end

ENT.RenderGroup = RENDERGROUP_BOTH


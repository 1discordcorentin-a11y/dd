-- oink.industries
-- lua source: addons/lp_telephone/lua/entities/lp_telephone_sol/shared.lua
--[[-------------------------------------------------------------------------
    lp_telephone_sol : téléphone posé au sol
    Il garde ses données, reçoit les messages (vibre / sonne, l'écran s'allume)
    et revient à son propriétaire après LPTel.Config.SolRetour secondes ou au
    redémarrage. E pour le ramasser. Créé uniquement par le serveur (LPTel.Poser).
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Téléphone"
ENT.Author = "Liberty Paris"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_BOTH

if SERVER then
    function ENT:Initialize()
        self:SetModel(LPTel.Config.Modele)
        self:PhysicsInit(SOLID_VPHYSICS)
        self:SetMoveType(MOVETYPE_VPHYSICS)
        self:SetSolid(SOLID_VPHYSICS)
        self:SetUseType(SIMPLE_USE)
        self:SetCollisionGroup(COLLISION_GROUP_WEAPON) -- ne bloque pas les joueurs
        local phys = self:GetPhysicsObject()
        if IsValid(phys) then phys:Wake() end
    end

    function ENT:Use(ply)
        if IsValid(ply) and ply:IsPlayer() then LPTel.Ramasser(ply, self) end
    end

    -- Supprimé autrement que ramassé (nettoyage, outil) : rendu à son propriétaire
    function ENT:OnRemove()
        if self.LPTelPris or LPTel.Arret then return end
        self.LPTelPris = true
        local tel = self.LPTelId and LPTel.Tel[self.LPTelId]
        if tel and tel.ent == self then LPTel.Rendre(tel, "entité supprimée") end
    end

    -- Pas de duplication, pas d'outils (sauf superadmin)
    function ENT:CanTool(ply) return IsValid(ply) and ply:IsSuperAdmin() end
    ENT.DisableDuplicator = true
    return
end

---------------------------------------------------------------- client
local cfg = LPTel.Config
local idxEcran
local function indexEcran(ent)
    if idxEcran ~= nil then return idxEcran end
    for i, m in ipairs(ent:GetMaterials() or {}) do
        if string.find(m, "telephone/ecran", 1, true) then idxEcran = i - 1 return idxEcran end
    end
    idxEcran = false
    return idxEcran
end

function ENT:Draw()
    local allume = self:GetNW2Float("LPTel.Allume", 0) > CurTime()
    local i = indexEcran(self)
    if i then
        local voulu = allume and ("models/libertyparis/telephone/ecran_allume_" .. self:GetNW2Int("LPTel.Fond", 0)) or ""
        if self.LPEcran ~= voulu then self:SetSubMaterial(i, voulu) self.LPEcran = voulu end
    end
    self:DrawModel()
end

surface.CreateFont("LPTel.Etiquette", { font = "LP Manrope ExtraBold", size = 44, weight = 800, extended = true, antialias = true })
surface.CreateFont("LPTel.EtiquetteFine", { font = "LP Manrope SemiBold", size = 32, weight = 600, extended = true, antialias = true })

local C = { fond = Color(11, 20, 40, 235), texte = Color(243, 239, 227), gris = Color(155, 164, 185), bleu = Color(198, 163, 94),
    touche = Color(243, 239, 227), toucheTexte = Color(17, 17, 17) }

function ENT:DrawTranslucent()
    local lp = LocalPlayer()
    local d2 = lp:GetPos():DistToSqr(self:GetPos())
    if d2 > cfg.SolDistance * cfg.SolDistance then return end
    local alpha = math.Clamp(1 - (math.sqrt(d2) - cfg.SolDistance * 0.6) / (cfg.SolDistance * 0.4), 0, 1)
    local pos = self:GetPos() + Vector(0, 0, 12 + math.sin(RealTime() * 2) * 0.6)
    local ang = (lp:EyePos() - pos):Angle()
    ang = Angle(0, ang.y + 90, 90)

    local titre = self:GetNW2String("LPTel.Etiquette", "Téléphone")
    local n = self:GetNW2Int("LPTel.NonLus", 0)
    local sous = n > 0 and (n == 1 and "1 nouveau message" or (n .. " nouveaux messages")) or nil

    cam.Start3D2D(pos, ang, 0.05)
        surface.SetFont("LPTel.Etiquette")
        local w1 = surface.GetTextSize(titre)
        surface.SetFont("LPTel.EtiquetteFine")
        local w2 = sous and surface.GetTextSize(sous) or 0
        local w = math.max(w1 + 40, w2, 230) + 70
        local h = sous and 190 or 150
        local a = alpha * 255
        draw.RoundedBox(36, -w / 2, -h, w, h, ColorAlpha(C.fond, 235 * alpha))
        draw.RoundedBox(4, -w / 2 + 34, -h + 30, 8, 44, ColorAlpha(C.bleu, a))
        draw.SimpleText(titre, "LPTel.Etiquette", -w / 2 + 58, -h + 26, ColorAlpha(C.texte, a))
        local y = -h + 82
        if sous then
            draw.SimpleText(sous, "LPTel.EtiquetteFine", 0, y, ColorAlpha(C.gris, a), TEXT_ALIGN_CENTER)
            y = y + 42
        end
        surface.SetFont("LPTel.EtiquetteFine")
        local wr = surface.GetTextSize("Ramasser")
        local tot = 44 + 14 + wr
        draw.RoundedBox(10, -tot / 2, y, 44, 44, ColorAlpha(C.touche, a))
        draw.SimpleText("E", "LPTel.EtiquetteFine", -tot / 2 + 22, y + 22, ColorAlpha(C.toucheTexte, a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("Ramasser", "LPTel.EtiquetteFine", -tot / 2 + 58, y + 22, ColorAlpha(C.texte, a), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    cam.End3D2D()
end


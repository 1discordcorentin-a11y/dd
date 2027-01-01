-- oink.industries
-- lua source: addons/lp_carburant/lua/entities/lp_carburant_pompe.lua
--[[-------------------------------------------------------------------------
    lp_carburant_pompe : pompe à carburant (posée par lp_carburant_poser)
    NW2 : LPType (sp95 | gazole), LPClient (joueur qui tient le pistolet), LPLitres, LPMontant (transaction en cours /
    dernière transaction, comme une vraie pompe).
    Client : écran (montant, litres, prix au litre), prix sur l'enseigne, pistolet sur son support quand il n'est pas
    pris, tuyau jusqu'au pistolet (support ou main du joueur). Sans le pack de modèles : pompe du jeu et texte seul.
---------------------------------------------------------------------------]]
AddCSLuaFile()
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Pompe à carburant"
ENT.Author = "Liberty Paris"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_BOTH

local function cfg() return LPCarburant.Config end
local SECOURS = "models/props_wasteland/gaspump001a.mdl"

function ENT:Initialize()
    local c = cfg()
    local m = util.IsValidModel(c.ModelePompe) and c.ModelePompe or SECOURS
    self:SetModel(m)
    local carb = c.Carburants[self:GetNW2String("LPType")]
    if carb and m == c.ModelePompe then self:SetSkin(carb.skin) end
    if SERVER then
        self:PhysicsInit(SOLID_VPHYSICS)
        self:SetMoveType(MOVETYPE_NONE)
        self:SetSolid(SOLID_VPHYSICS)
        self:SetUseType(SIMPLE_USE)
        local ph = self:GetPhysicsObject()
        if IsValid(ph) then ph:EnableMotion(false) end
    else
        self:SetRenderBounds(Vector(-60, -60, -10), Vector(60, 220, 120))
    end
end

if SERVER then
    function ENT:Use(ply)
        if IsValid(ply) and ply:IsPlayer() then LPCarburant.UtiliserPompe(ply, self) end
    end
    function ENT:UpdateTransmitState() return TRANSMIT_PVS end
    return
end

---------------------------------------------------------------- client
local VERT = Color(120, 235, 150)
local BLANC = Color(243, 239, 227)
local GRIS = Color(155, 164, 185)
local polices = false
local function creerPolices()
    if polices then return end
    polices = true
    surface.CreateFont("LPCarb_Chiffres", { font = "Courier New", size = 64, weight = 800, antialias = true })
    surface.CreateFont("LPCarb_Moyen", { font = "Courier New", size = 40, weight = 800, antialias = true })
    surface.CreateFont("LPCarb_Etiquette", { font = "Arial", size = 22, weight = 700, antialias = true, extended = true })
    surface.CreateFont("LPCarb_Prix", { font = "Courier New", size = 110, weight = 900, antialias = true })
end

-- plan de dessin sur la façade (+X) de la pompe, coin haut gauche d'un rectangle (repère de la pompe)
local function surFacade(ent, centre, demi)
    local a = ent:GetAngles()
    local pos = ent:LocalToWorld(Vector(centre.x + 0.02, centre.y - demi[1], centre.z + demi[2]))
    a:RotateAroundAxis(a:Up(), 90)
    a:RotateAroundAxis(a:Forward(), 90)
    return pos, a
end

local ECHELLE = 0.05      -- 20 pixels par unité
function ENT:DessinerEcrans()
    local c = cfg()
    local carb = c.Carburants[self:GetNW2String("LPType")]
    if not carb then return end
    creerPolices()
    local montant, litres = self:GetNW2Float("LPMontant", 0), self:GetNW2Float("LPLitres", 0)
    local client = self:GetNW2Entity("LPClient")
    -- écran de la pompe
    local pos, a = surFacade(self, c.Ecran.centre, c.Ecran.demi)
    local w, h = c.Ecran.demi[1] * 2 / ECHELLE, c.Ecran.demi[2] * 2 / ECHELLE
    cam.Start3D2D(pos, a, ECHELLE)
        local m = 22
        local ligne = (h - 2 * m) / 3
        local function rangee(i, etiquette, valeur, police)
            local y = m + ligne * i
            draw.SimpleText(etiquette, "LPCarb_Etiquette", m, y + 4, GRIS)
            draw.SimpleText(valeur, police, w - m, y + ligne / 2 + 6, VERT, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end
        rangee(0, "MONTANT", LPCarburant.Euros(montant), "LPCarb_Chiffres")
        rangee(1, "LITRES", LPCarburant.L(litres), "LPCarb_Chiffres")
        rangee(2, "PRIX / L", LPCarburant.Euros(LPCarburant.Prix(self:GetNW2String("LPType")), 3), "LPCarb_Moyen")
        if not IsValid(client) then
            draw.SimpleText("DÉCROCHEZ LE PISTOLET", "LPCarb_Etiquette", w / 2, h - 10, BLANC, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
        end
    cam.End3D2D()
    -- prix sur l'enseigne
    pos, a = surFacade(self, c.Enseigne.centre, c.Enseigne.demi)
    w, h = c.Enseigne.demi[1] * 2 / ECHELLE, c.Enseigne.demi[2] * 2 / ECHELLE
    cam.Start3D2D(pos, a, ECHELLE)
        draw.SimpleText((string.format("%.3f", LPCarburant.Prix(self:GetNW2String("LPType"))):gsub("%.", ",")), "LPCarb_Prix", w / 2, h / 2, Color(carb.couleur[1], carb.couleur[2], carb.couleur[3]), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    cam.End3D2D()
end

-- pistolet au repos / tuyau
local function modele(self)
    if IsValid(self.LPPistolet) then return self.LPPistolet end
    local c = cfg()
    if not util.IsValidModel(c.ModelePistolet) then return nil end
    local m = ClientsideModel(c.ModelePistolet, RENDERGROUP_OPAQUE)
    if not IsValid(m) then return nil end
    m:SetNoDraw(true)
    local carb = c.Carburants[self:GetNW2String("LPType")]
    if carb then m:SetSkin(carb.skin) end
    self.LPPistolet = m
    return m
end

local matTuyau
local function bezier(a, b, cc, t) local u = 1 - t return a * (u * u) + cc * (2 * u * t) + b * (t * t) end
function LPCarburant.DessinerTuyau(depart, arrivee, longueur)
    matTuyau = matTuyau or Material(cfg().MaterielTuyau)
    if matTuyau:IsError() then matTuyau = Material("cable/cable2") end
    local d = depart:Distance(arrivee)
    local creux = math.max(4, (longueur - d) * 0.45)
    local milieu = (depart + arrivee) * 0.5 - Vector(0, 0, creux)
    render.SetMaterial(matTuyau)
    local n = 14
    render.StartBeam(n + 1)
    for i = 0, n do
        local t = i / n
        render.AddBeam(bezier(depart, arrivee, milieu, t), 1.3, t * d / 12, color_white)
    end
    render.EndBeam()
end

function ENT:Draw()
    self:DrawModel()
    if EyePos():DistToSqr(self:GetPos()) > 1500 ^ 2 then return end
    local c = cfg()
    local client = self:GetNW2Entity("LPClient")
    local sortie = self:LocalToWorld(c.SortieTuyau)
    local bout
    if IsValid(client) and client:Alive() then
        -- le pistolet est dans la main du joueur : la position de sa main (calculée par l'arme), sinon sa hanche
        bout = client.LPCarbBout and client.LPCarbBoutT and client.LPCarbBoutT > RealTime() - 0.2 and client.LPCarbBout
            or (client:GetPos() + client:GetForward() * 10 + client:GetRight() * 8 + Vector(0, 0, 36))
    else
        local m = modele(self)
        local p, a = LocalToWorld(c.Support.Pos, c.Support.Ang, self:GetPos(), self:GetAngles())
        if m then
            m:SetPos(p)
            m:SetAngles(a)
            m:SetupBones()
            m:DrawModel()
        end
        bout = LocalToWorld(c.BoutTuyau, angle_zero, p, a)
    end
    LPCarburant.DessinerTuyau(sortie, bout, IsValid(client) and c.Tuyau or 50)
end

function ENT:DrawTranslucent()
    if EyePos():DistToSqr(self:GetPos()) > 900 ^ 2 then return end
    -- devant la pompe seulement (inutile de dessiner les écrans de dos)
    local versOeil = EyePos() - self:GetPos()
    if versOeil:Dot(self:GetForward()) < 0 then return end
    self:DessinerEcrans()
end

function ENT:OnRemove()
    if IsValid(self.LPPistolet) then self.LPPistolet:Remove() end
    self.LPPistolet = nil
end


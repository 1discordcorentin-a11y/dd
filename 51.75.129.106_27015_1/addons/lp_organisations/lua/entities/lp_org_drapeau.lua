-- oink.industries
-- lua source: addons/lp_organisations/lua/entities/lp_org_drapeau.lua
--[[-------------------------------------------------------------------------
    lp_org_drapeau : drapeau d'un point de deal (lp_organisations 1.2.1, 1.3.2 : toile hors des murs, éclairage du lieu)
    Posé par le serveur sur chaque point (sv_points.lua : LPOrg.PlacerDrapeaux), indéplaçable ; on le traverse
    (groupe de collision « arme »). 1.3.0 : E sur le mât = lancer la prise du point (2ᵉ appui pour confirmer).
    Le dessin se fait dans ENT:Draw (toujours appelé par le moteur) : mât + toile qui flotte aux couleurs de
    l'organisation qui tient le point (données publiques LPOrg.PointsC). Le panneau du nom reste dans cl_org.lua.
    Aucun modèle visible ni contenu à télécharger : tout est dessiné (render.DrawBox / DrawQuad / DrawSphere).
---------------------------------------------------------------------------]]
AddCSLuaFile()
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Drapeau de point de deal"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_OPAQUE
ENT.PhysgunDisabled = true
ENT.m_tblToolsAllowed = {}

function ENT:SetupDataTables()
    self:NetworkVar("Int", 0, "Point")
end

function ENT:Initialize()
    if SERVER then
        self:SetModel("models/hunter/blocks/cube025x025x025.mdl")
        self:SetMoveType(MOVETYPE_NONE)
        self:SetSolid(SOLID_BBOX)
        self:SetCollisionBounds(Vector(-8, -8, 0), Vector(8, 8, 90))   -- le bas du mât : visable avec E
        self:SetCollisionGroup(COLLISION_GROUP_WEAPON)                   -- les joueurs passent au travers
        self:SetUseType(SIMPLE_USE)
        self:DrawShadow(false)
    end
end

-- 1.3.1 : le moteur ne dessine une entité que si sa « boîte de rendu » est à l'écran. Celle du petit modèle (au pied du mât)
-- revenait à chaque mise à jour du modèle : de près, en regardant la toile, le drapeau disparaissait. On impose donc une
-- boîte qui englobe le mât et la toile, à chaque Think côté client (le Think client tourne même quand l'entité n'est pas dessinée).
local MIN_RENDU, MAX_RENDU = Vector(-90, -90, -10), Vector(90, 90, 250)
function ENT:Think()
    if CLIENT then self:SetRenderBounds(MIN_RENDU, MAX_RENDU) end
end

if SERVER then
    function ENT:UpdateTransmitState() return TRANSMIT_ALWAYS end
    local function dire(ply, ok, texte)
        if DarkRP and DarkRP.notify then DarkRP.notify(ply, ok and 0 or 1, 6, texte) else ply:ChatPrint(texte) end
    end
    -- E : 1er appui = avertissement, 2ᵉ appui dans les 5 s = prise lancée (tout est vérifié par LPOrg.LancerPrise)
    function ENT:Use(ply)
        if not (IsValid(ply) and ply:IsPlayer() and LPOrg and LPOrg.LancerPrise) then return end
        if not LPCore.Delai(ply, "LPOrg.Drapeau", 1) then return end
        local cfg = LPOrg.Config.Points
        local id = self:GetPoint()
        local p = LPOrg.Points and LPOrg.Points[id]
        if not p then return end
        if LPOrg.Prises and LPOrg.Prises[id] then return dire(ply, false, "Une prise est déjà en cours ici.") end
        if ply.LPOrgConfirme ~= id or CurTime() - (ply.LPOrgConfirmeT or 0) > (cfg.PriseConfirmation or 5) then
            ply.LPOrgConfirme, ply.LPOrgConfirmeT = id, CurTime()
            return dire(ply, true, "Prendre « " .. p.nom .. " » ? Appuie encore sur E. Les occupants seront prévenus.")
        end
        ply.LPOrgConfirme = nil
        local ok, message = LPOrg.LancerPrise(ply, id)
        dire(ply, ok, message or "")
    end
    return
end

local BANDES = 16
-- 1.3.3 : matériau OPAQUE (écrit la profondeur). render.SetColorMaterial() utilise le matériau « color », translucide :
-- il n'écrit pas la profondeur, donc tout ce qui est dessiné APRÈS le drapeau (cadres de fenêtres, props, autres entités),
-- même derrière lui, passait par-dessus la toile → fenêtres visibles à travers le drapeau selon l'angle (vidéo du 03/11).
local MAT = CreateMaterial("lp_org_drapeau_opaque", "UnlitGeneric", {
    ["$basetexture"] = "color/white",
    ["$vertexcolor"] = 1,
})
local LIBRE = { 243, 239, 227 }
surface.CreateFont("LPOrg.3D.Sigle", { font = "LP Manrope ExtraBold", size = 64, weight = 800, extended = true })

local function teinte(c, k) return Color(math.min(255, c[1] * k), math.min(255, c[2] * k), math.min(255, c[3] * k)) end

-- 1.3.2 : sens de la toile choisi pour ne PAS rentrer dans les murs. Avant, le sens du vent était tiré au hasard
-- (id du point) : contre une façade, la toile traversait le mur et les fenêtres → morceaux visibles ou cachés selon l'angle.
-- On teste 16 directions depuis le haut du mât (haut et bas de la toile, avec une marge) et on garde la plus proche du
-- sens d'origine qui est libre ; sinon la plus dégagée, toile raccourcie. Calculé une fois (et si le drapeau bouge).
local function libre(depuis, dir, longueur, ent)
    local tr = util.TraceLine({ start = depuis, endpos = depuis + dir * longueur, mask = MASK_SOLID_BRUSHONLY, filter = ent })
    return tr.Fraction * longueur
end
function ENT:Orientation(D, id)
    local base = self:GetPos()
    if self.LPOrgOri and self.LPOrgOri.base == base then return self.LPOrgOri end
    local H, L, HT = D.Hauteur, D.Largeur, D.HauteurToile
    local haut = base + Vector(0, 0, H)
    local voulu = (id * 73) % 360
    local besoin = L + 12                      -- toile + ondulation + marge
    local meilleur, place = voulu, -1
    for i = 0, 15 do
        -- on part du sens voulu et on s'en écarte alternativement à gauche / à droite
        local pas = math.ceil(i / 2) * 22.5 * (i % 2 == 1 and 1 or -1)
        local yaw = (voulu + pas) % 360
        local dir = Angle(0, yaw, 0):Forward()
        local m = math.min(libre(haut - Vector(0, 0, 2), dir, besoin, self), libre(haut - Vector(0, 0, HT - 2), dir, besoin, self),
            libre(haut - Vector(0, 0, HT / 2), dir, besoin, self),
            -- ondulation (jusqu'à ±8 u au bout) : deux traces légèrement écartées
            libre(haut - Vector(0, 0, HT / 2), Angle(0, yaw + 9, 0):Forward(), besoin, self),
            libre(haut - Vector(0, 0, HT / 2), Angle(0, yaw - 9, 0):Forward(), besoin, self))
        if m >= besoin then meilleur, place = yaw, besoin break end
        if m > place then meilleur, place = yaw, m end
    end
    self.LPOrgOri = { base = base, yaw = meilleur, longueur = math.Clamp(place - 12, L * 0.4, L) }
    return self.LPOrgOri
end

-- 1.3.2 : la toile suit la lumière du lieu (avant : toujours éclairée à fond, fluo dans une ruelle sombre la nuit)
function ENT:Lumiere(pos)
    local t = RealTime()
    if not self.LPOrgLum or t > self.LPOrgLumT then
        local l = render.ComputeLighting(pos, Vector(0, 0, 1)) + render.ComputeDynamicLighting(pos, Vector(0, 0, 1))
        self.LPOrgLum = math.Clamp(math.max(l.x, l.y, l.z) * 1.6 + 0.3, 0.38, 1)
        self.LPOrgLumT = t + 0.5
    end
    return self.LPOrgLum
end

-- données publiques du point (nom, organisation) ; à défaut, drapeau libre sans nom
function ENT:Donnees()
    local id = self:GetPoint()
    for _, p in ipairs(LPOrg and LPOrg.PointsC or {}) do if p.id == id then return p end end
    return { id = id, nom = "", org = 0 }
end

function ENT:Draw()
    local cfg = LPOrg and LPOrg.Config and LPOrg.Config.Points
    local D = cfg and cfg.Drapeau or { Hauteur = 150, Largeur = 64, HauteurToile = 40, Distance = 3500 }
    local base = self:GetPos()
    if EyePos():DistToSqr(base) > (D.Distance or 3500) ^ 2 then return end
    local p = self:Donnees()
    local t = RealTime()
    local H, HT = D.Hauteur, D.HauteurToile
    local ori = self:Orientation(D, p.id)                 -- sens du vent : vers l'espace libre (1.3.2)
    local yaw, L = ori.yaw, ori.longueur
    local ang = Angle(0, yaw, 0)
    local av, cote = ang:Forward(), ang:Right()
    local haut = base + Vector(0, 0, H)
    local c0 = (p.org or 0) > 0 and LPOrg.Couleur(p.couleur) or LIBRE
    local lum = self:Lumiere(haut - Vector(0, 0, HT / 2) + ang:Forward() * (L / 2))
    local c = { c0[1] * lum, c0[2] * lum, c0[3] * lum }
    render.SetMaterial(MAT)
    render.DrawBox(base, ang, Vector(-1.1, -1.1, 0), Vector(1.1, 1.1, H + 3), Color(34, 48, 77))
    render.DrawSphere(haut + Vector(0, 0, 5), 2.4, 10, 10, Color(198, 163, 94))
    -- toile : 16 bandes, ondulation qui grandit vers le bout libre (enveloppe f²), léger affaissement
    local pts = {}
    for i = 0, BANDES do
        local x = i / BANDES * L
        local f = x / L
        local d = (math.sin(t * 3.1 - x * 0.11 + p.id) * 6 + math.sin(t * 5.3 - x * 0.24) * 1.6) * f * f
        pts[i] = { x = x + 1.4, d = d, z = f * f * 3 }
    end
    local bas = Vector(0, 0, HT)
    for i = 0, BANDES - 1 do
        local a, b = pts[i], pts[i + 1]
        local pa = haut + av * a.x + cote * a.d - Vector(0, 0, a.z)
        local pb = haut + av * b.x + cote * b.d - Vector(0, 0, b.z)
        local k = math.Clamp(0.92 + (b.d - a.d) / (b.x - a.x) * 1.1, 0.62, 1.12)   -- ombre selon la pente
        render.DrawQuad(pa, pb, pb - bas, pa - bas, teinte(c, k))
        render.DrawQuad(pa - bas, pb - bas, pb, pa, teinte(c, 1.74 - k))           -- envers
    end
    -- sigle au milieu, lisible des deux côtés (Angle(0, yaw, 90) se lit du côté +cote)
    if (p.org or 0) > 0 and p.sigle then
        local m = pts[8]
        local centre = haut + av * m.x + cote * m.d - Vector(0, 0, m.z + HT / 2)
        local clair = (c[1] * 0.3 + c[2] * 0.59 + c[3] * 0.11) > 170
        local ct = clair and Color(11, 20, 40, 235) or Color(255, 255, 255, 240)
        for s = 0, 1 do
            cam.Start3D2D(centre + cote * (s == 0 and 2.2 or -2.2), Angle(0, yaw + s * 180, 90), 0.16)
                draw.SimpleText(p.sigle, "LPOrg.3D.Sigle", 0, 0, ct, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            cam.End3D2D()
        end
    end
end


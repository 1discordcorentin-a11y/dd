-- oink.industries
-- lua source: addons/ark_catalyseurs/lua/ark_catalyseurs/cl_apercu.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- ───────────────────────────────────────────────────────────────
--
-- APERÇU D'UN EFFET DANS UN MENU (« Ma collection » de la boutique en jeu).
-- Ces objets n'ont pas de modèle : on montre l'effet lui-même, joué en direct
-- par le moteur. Catalyseur : le katana des vidéos de la boutique qui tourne
-- et tranche. Empreintes : des pas qui avancent sur un sol sombre. Aura : le
-- personnage des vidéos dans la pose de recharge de chakra du jeu.
--   local p = vgui.Create("ArkCatalyseurApercu", parent) ; p:SetEffet("cat_brasier")

if SERVER then return end

local C = ARK_CATALYSEURS
local O = ARK_CATALYSEURS_OBJETS

local MODELE_LAME = "models/slayn/arkaia/arkaia_epee_bane_4/arkaia_epee_bane_4.mdl"
local MAT_SOL = Material("vgui/white")
local COL_SOL = Color(18, 16, 20, 255)
local HAUT = Vector(0, 0, 1)
local AXE_X = Vector(1, 0, 0)
-- Aura : le personnage des vidéos de la boutique (corps + tête bonemergée), pose de recharge.
local MODELE_CORPS = "models/slayn/arkaia/arkaia_man_kiri_yokushin_chef/arkaia_man_kiri_yokushin_chef.mdl"
local MODELE_TETE = "models/arkaia/slayn/2/naruto_head/head_01.mdl"
local SEQ_RECHARGE = "arkaia_m_recoverychakra_loop"
local PEAU = Vector(0.93, 0.78, 0.66)
local YEUX = "models/ark_characters/ark_eyecolor/ark_marron1"
local CHEVEUX = "models/ark_characters/hair_color/ark_haircolor_marron1"

local PANEL = {}

function PANEL:Init()
    self.t = 0
    self:SetMouseInputEnabled(false)
end

function PANEL:Liberer()
    if self.etat then C.Fin(self.etat); self.etat = nil end
    if IsValid(self.ent) then self.ent:Remove() end
    self.ent = nil
    if IsValid(self.tete) then self.tete:Remove() end
    self.tete = nil
end

function PANEL:OnRemove()
    self:Liberer()
end

function PANEL:SetEffet(id)
    if id == self.id then return end
    self:Liberer()
    self.id, self.t = id, 0
    if O.EstLame(id) then
        self.mode = "lame"
        -- particules du jeu (givre, sakura...) : dessinées DANS le cadre, pas dans le monde
        self.etat = C.Nouveau(O.Cle(id), true)
        if self.etat then self.etat.dessinerEmetteur = true end
        if file.Exists(MODELE_LAME, "GAME") then
            self.ent = ClientsideModel(MODELE_LAME, RENDERGROUP_OPAQUE)
            if IsValid(self.ent) then self.ent:SetNoDraw(true) end
        end
    elseif O.EstPas(id) then
        self.mode = "pas"
        self.etat = C.Nouveau("pas:" .. O.Cle(id))
        if self.etat then self.etat.modePas = true; self.etat.segments = {} end
        self.pied = 0
    elseif O.EstAura and O.EstAura(id) then
        self.mode = "aura"
        self.etat = C.Nouveau("aura:" .. O.Cle(id))
        self:CreerPersonnage()
    else
        self.mode = nil
    end
end

-- Corps + tête comme en jeu (peau, yeux, cheveux), dans la pose de recharge de chakra.
function PANEL:CreerPersonnage()
    -- file.Exists et non util.IsValidModel (qui répond faux pour ce modèle de joueur, vu au banc)
    local mdl = file.Exists(MODELE_CORPS, "GAME") and MODELE_CORPS or (IsValid(LocalPlayer()) and LocalPlayer():GetModel())
    if not mdl then return end
    local corps = ClientsideModel(mdl, RENDERGROUP_OPAQUE)
    if not IsValid(corps) then return end
    corps:SetNoDraw(true)
    corps.GetPlayerColor = function() return PEAU end
    local seq = corps:LookupSequence(SEQ_RECHARGE)
    if not seq or seq < 0 then seq = corps:LookupSequence("idle_all_01") end
    if seq and seq >= 0 then corps:ResetSequence(seq); self.duree = math.max(corps:SequenceDuration(seq), 0.3) end
    self.ent = corps
    if mdl == MODELE_CORPS and file.Exists(MODELE_TETE, "GAME") then
        local tete = ClientsideModel(MODELE_TETE, RENDERGROUP_OPAQUE)
        if IsValid(tete) then tete:SetFlexScale(ARK_TETE_ECHELLE_FLEX or 1.08) end -- yeux : trait et cils (rendu visuel 21/12)
        if IsValid(tete) then
            tete:SetNoDraw(true)
            tete:SetParent(corps)
            tete:AddEffects(EF_BONEMERGE)
            tete.GetPlayerColor = function() return PEAU end
            -- visage teinté, yeux et cheveux (comme ARK_ApplyHeadSkinColor) : sans ça la tête reste blanche
            local mats = tete:GetMaterials() or {}
            local src = mats[3] and Material(mats[3])
            local base = src and src:GetTexture("$basetexture")
            if base and not base:IsError() then
                local m = CreateMaterial("ark_cat_apercu_visage", "VertexLitGeneric", {["$basetexture"] = base:GetName(), ["$blendtintbybasealpha"] = "1", ["$blendtintcoloroverbase"] = "0", ["$halflambert"] = "1", ["$nocull"] = "1"})
                m:SetTexture("$basetexture", base)
                m:SetVector("$color2", PEAU)
                tete:SetSubMaterial(2, "!ark_cat_apercu_visage")
            end
            tete:SetSubMaterial(0, YEUX); tete:SetSubMaterial(1, YEUX)
            -- par la porte commune : la planche est un rond de couleur, posée telle quelle elle montre ses coins sur les cheveux
            local poser = ARK_PoserPilosite or tete.SetSubMaterial
            poser(tete, 3, CHEVEUX) poser(tete, 5, CHEVEUX)
            self.tete = tete
        end
    end
end

-- Pose du katana : il tourne lentement, et toutes les 3 s il tranche (la traînée
-- et les filets n'apparaissent que quand la lame va vite, comme en jeu).
local function PoseLame(t)
    local cycle = t % 3
    local yaw = t * 40
    local pitch = -20
    if cycle > 2.2 then
        local k = (cycle - 2.2) / 0.8
        local e = k < 0.5 and 4 * k * k * k or 1 - (-2 * k + 2) ^ 3 / 2
        yaw = yaw + e * 360
        pitch = -20 + math.sin(k * math.pi) * 35
    end
    return Angle(pitch, yaw, 0)
end

function PANEL:DessinerLame(dt)
    local ent, e = self.ent, self.etat
    if not IsValid(ent) or not e then return end
    local R = ARK_CATALYSEURS_RENDU
    local g = R and R.Geometrie(MODELE_LAME)
    local s = g and g.sens[g.choix or g.defaut]
    ent:SetPos(Vector(0, 0, 0))
    ent:SetAngles(PoseLame(self.t))
    ent:SetupBones()
    -- Le milieu de la lame au centre du cadre (le modèle pivote autour de la poignée).
    local m0 = s and ent:GetBoneMatrix(g.os)
    if m0 then
        ent:SetPos(-(m0 * ((s.base + s.pointe) * 0.5)))
        ent:SetupBones()
    end
    render.SuppressEngineLighting(true)
    local c = e.def.c1
    render.SetModelLighting(BOX_TOP, 0.85, 0.83, 0.9)
    render.SetModelLighting(BOX_BOTTOM, c.r / 255 * 0.5, c.g / 255 * 0.5, c.b / 255 * 0.5)
    render.SetModelLighting(BOX_FRONT, c.r / 255 * 0.9, c.g / 255 * 0.9, c.b / 255 * 0.9)
    render.SetModelLighting(BOX_BACK, 0.34, 0.34, 0.4)
    render.SetModelLighting(BOX_LEFT, c.r / 255 * 0.35, c.g / 255 * 0.35, c.b / 255 * 0.35)
    render.SetModelLighting(BOX_RIGHT, c.r / 255 * 0.35, c.g / 255 * 0.35, c.b / 255 * 0.35)
    ent:DrawModel()
    render.SuppressEngineLighting(false)
    if not s then return end
    local m = ent:GetBoneMatrix(g.os)
    if not m then return end
    R.PoserLame(e, s, m, dt)
    C.Dessiner(e)
end

-- Un marcheur invisible : un pied posé toutes les 0,36 s, gauche puis droit,
-- de -60 à +60 sur l'axe X, puis on recommence (les anciennes s'effacent).
function PANEL:DessinerPas(dt)
    local e = self.etat
    if not e then return end
    render.SetMaterial(MAT_SOL)
    render.DrawQuadEasy(Vector(0, 0, -0.2), HAUT, 400, 400, COL_SOL, 0)
    local x = ((self.t * 55) % 120) - 60
    local sol = Vector(x, 0, 0)
    e.pieds = e.pieds or {}
    e.pieds[1], e.pieds[2] = sol + Vector(0, 5, 2), sol + Vector(0, -5, 2)
    e.sol = sol
    e.intensite = 1
    C.Maj(e, sol, sol + HAUT * 64, AXE_X, dt)
    local n = math.floor(self.t / 0.36)
    if n ~= self.pied then
        self.pied = n
        local gauche = n % 2 == 0
        C.Pas(e, Vector(x, gauche and 5 or -5, 0.25), 0, gauche)
    end
    C.Dessiner(e)
end

-- Le personnage en recharge, l'aura jouée sur ses os.
local POS_CORPS, ANG_CORPS = Vector(0, 0, 0), Angle(0, 20, 0)
function PANEL:DessinerAura(dt)
    local corps, e = self.ent, self.etat
    if not IsValid(corps) or not e then return end
    corps:SetPos(POS_CORPS)
    corps:SetAngles(ANG_CORPS)
    corps:SetCycle((self.t / (self.duree or 1)) % 1)
    corps:SetupBones()
    if IsValid(self.tete) then self.tete:SetupBones() end
    local c = e.def.c1
    render.SuppressEngineLighting(true)
    render.SetModelLighting(BOX_TOP, 0.55, 0.55, 0.6)
    render.SetModelLighting(BOX_BOTTOM, c.r / 255 * 0.45, c.g / 255 * 0.45, c.b / 255 * 0.45)
    render.SetModelLighting(BOX_FRONT, 0.62, 0.6, 0.62)
    render.SetModelLighting(BOX_BACK, c.r / 255 * 0.8, c.g / 255 * 0.8, c.b / 255 * 0.8)
    render.SetModelLighting(BOX_LEFT, c.r / 255 * 0.5, c.g / 255 * 0.5, c.b / 255 * 0.5)
    render.SetModelLighting(BOX_RIGHT, c.r / 255 * 0.5, c.g / 255 * 0.5, c.b / 255 * 0.5)
    corps:DrawModel()
    if IsValid(self.tete) then self.tete:DrawModel() end
    render.SuppressEngineLighting(false)
    -- segments du corps (même liste que le rendu en jeu)
    local R = ARK_CATALYSEURS_RENDU
    local segs = {}
    local function os(nom)
        local b = corps:LookupBone("ValveBiped.Bip01_" .. nom)
        local m = b and corps:GetBoneMatrix(b)
        return m and m:GetTranslation() or nil
    end
    for _, sg in ipairs(R and R.OS_SEG or {}) do
        local a, b = os(sg[1]), os(sg[2])
        if a and b then segs[#segs + 1] = {a = a, b = b, r = sg[3], tronc = sg[4]} end
    end
    local tete = os("Head1") or Vector(0, 0, 64)
    segs[#segs + 1] = {a = tete, b = tete + Vector(0, 0, 7), r = 4.5, tronc = true}
    e.intensite = math.min(1, self.t / 0.8) * (1 + 0.06 * math.sin(self.t * 2.1))
    C.MajAura(e, segs, POS_CORPS + Vector(0, 0, 0.5), tete + Vector(0, 0, 8), {os("L_Hand") or tete, os("R_Hand") or tete}, dt)
    C.Dessiner(e)
end

local COL_FOND = Color(10, 8, 12, 235)

function PANEL:Paint(w, h)
    if not self.mode or not self.etat then return end
    -- Fond sombre : un effet additif se perd sur un fond clair (comme les vidéos de la vitrine).
    surface.SetDrawColor(COL_FOND)
    surface.DrawRect(0, 0, w, h)
    local dt = math.min(RealFrameTime(), 0.05)
    self.t = self.t + dt
    local x, y = self:LocalToScreen(0, 0)
    local pos, ang
    if self.mode == "lame" then
        pos, ang = Vector(-62, 0, 6), Angle(5, 0, 0)
    elseif self.mode == "aura" then
        pos, ang = Vector(118, -18, 40), Angle(4, 171, 0)
    else
        pos, ang = Vector(-95, 0, 85), Angle(40, 0, 0)
    end
    cam.Start3D(pos, ang, 50, x, y, w, h, 1, 4000)
    -- l'aperçu donne sa caméra au moteur : dans cam.Start3D, EyePos() reste l'œil du joueur
    -- (les sprites orientés « debout » ou par leur vitesse se couchaient)
    C.OeilPos, C.OeilAng = pos, ang
    if self.mode == "lame" then self:DessinerLame(dt)
    elseif self.mode == "aura" then self:DessinerAura(dt)
    else self:DessinerPas(dt) end
    C.OeilPos, C.OeilAng = nil, nil
    cam.End3D()
end

vgui.Register("ArkCatalyseurApercu", PANEL, "DPanel")


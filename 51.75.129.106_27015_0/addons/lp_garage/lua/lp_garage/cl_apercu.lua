-- oink.industries
-- lua source: addons/lp_garage/lua/lp_garage/cl_apercu.lua
--[[-------------------------------------------------------------------------
    lp_garage : aperçu 3D d'un véhicule pour le garage personnel et les garages de service (client) — v1.9.2
    Même rendu que la concession : le véhicule tourne lentement, glisser pour le tourner, molette pour zoomer.
    G.ApercuVehicule(parent) → panneau ; :Charger(classe, couleur, nom, sous)
      couleur : Color ou { r, g, b } (teinte du véhicule personnel) ; nil = couleur d'origine.
    Modèle : envoyé par le serveur (G.Modeles, rempli à l'ouverture), sinon lu dans la classe et ses bases.
---------------------------------------------------------------------------]]
local G = LPGarage
local H = LPHud
local U = G.UI
if not H or not U then return end
local S = H.S
local C, P, L = U.C, U.P, U.L

G.Modeles = G.Modeles or {}

function G.ModeleClient(classe)
    if not classe then return nil end
    if G.Modeles[classe] then return G.Modeles[classe] end
    local t = scripted_ents.Get(classe)
    local m = t and t.ChassisModel
    local nom = classe
    while not m and t and t.Base and t.Base ~= nom do
        nom = t.Base
        t = scripted_ents.Get(nom)
        m = t and t.ChassisModel
    end
    return m
end

---------------------------------------------------------------- 1.9.2 : livrée identique au véhicule sorti
-- Les véhicules lp_glide posent leur livrée à l'apparition (lp_glide sh_base_vehicule : LPAppliquerApparence) :
-- skin (LPSkin), livrée « intelligente » sur le matériau de carrosserie (LPSmartSkin), sous-matériaux (LPSubMaterials),
-- groupes de pièces (LPBodygroups), matériau (LPMaterial), matériaux masqués (LPHiddenMaterials) et accessoires
-- (LPProps : rampes de gyrophares, pare-buffles…). Un modèle d'aperçu brut n'a rien de tout ça : on le refait ici.
G.Apparences = G.Apparences or {}            -- [classe] = livrée envoyée par le serveur (G.Apparence)
local SERVEUR = { LPSkin = "s", LPSmartSkin = "ss", LPMaterial = "m", LPHiddenMaterials = "h" }
local function champ(classe, cle)
    local a = G.Apparences[classe]
    if a then
        if SERVEUR[cle] and a[SERVEUR[cle]] ~= nil then return a[SERVEUR[cle]] end
        if cle == "LPSubMaterials" and a.sm then local t = {} for _, x in ipairs(a.sm) do t[tonumber(x[1])] = x[2] end return t end
        if cle == "LPBodygroups" and a.bg then local t = {} for _, x in ipairs(a.bg) do t[tonumber(x[1])] = tonumber(x[2]) end return t end
        if cle == "LPColor" and a.c then return Color(a.c[1], a.c[2], a.c[3]) end
    end
    local nom, vus = classe, 0
    while nom and vus < 8 do
        local t = scripted_ents.GetStored(nom)
        t = t and t.t
        if not t then return nil end
        if t[cle] ~= nil then return t[cle] end
        if not t.Base or t.Base == nom then return nil end
        nom, vus = t.Base, vus + 1
    end
end
G.ChampVehicule = champ

function G.RetirerAccessoires(pnl)
    for _, p in ipairs(pnl.lpProps or {}) do if IsValid(p.ent) then p.ent:Remove() end end
    pnl.lpProps = nil
end

-- applique la livrée de la classe sur l'entité d'aperçu ; crée les accessoires (dessinés par G.DessinerAccessoires)
function G.AppliquerApparence(pnl, ent, classe)
    G.RetirerAccessoires(pnl)
    if not IsValid(ent) or not classe then return end
    local skin, smart = champ(classe, "LPSkin"), champ(classe, "LPSmartSkin")
    if isnumber(skin) and not smart then ent:SetSkin(skin) end
    local mats = ent:GetMaterials() or {}
    if isstring(smart) then
        for i, mat in ipairs(mats) do
            if string.EndsWith(mat, "/skin") or string.EndsWith(mat, "/skin0") or string.EndsWith(mat, "/carpaint") then
                ent:SetSkin(0)
                ent:SetSubMaterial(i - 1, smart)
                break
            end
        end
    end
    for idx, mat in pairs(champ(classe, "LPSubMaterials") or {}) do
        if isnumber(idx) and isstring(mat) then ent:SetSubMaterial(idx, mat) end
    end
    for id, val in pairs(champ(classe, "LPBodygroups") or {}) do
        if isnumber(id) and isnumber(val) then ent:SetBodygroup(id, val) end
    end
    local m = champ(classe, "LPMaterial")
    if isstring(m) then ent:SetMaterial(m) end
    local caches = champ(classe, "LPHiddenMaterials")
    if istable(caches) and #caches > 0 then
        for i, mat in ipairs(mats) do
            for _, motif in ipairs(caches) do
                if isstring(motif) and string.find(string.lower(mat), string.lower(motif), 1, true) then
                    ent:SetSubMaterial(i - 1, "!lp_glide_invisible")
                    break
                end
            end
        end
    end
    -- Les modèles locaux du garage et de la concession ne sont pas des entités réseau.
    if LPGlide and LPGlide.PeintureChallenger then LPGlide.PeintureChallenger(ent, classe) end
    -- accessoires (sauf véhicules banalisés : gyros visibles seulement sirène allumée)
    if champ(classe, "LPPropsSiActif") then return end
    local props = {}
    for _, p in ipairs(champ(classe, "LPProps") or {}) do
        if isstring(p.model) and file.Exists(p.model, "GAME") then
            local e = ClientsideModel(p.model, RENDERGROUP_OPAQUE)
            if IsValid(e) then
                e:SetNoDraw(true)
                if isvector(p.scale) then
                    local mx = Matrix() mx:Scale(p.scale) e:EnableMatrix("RenderMultiply", mx)
                elseif p.scale and p.scale ~= 1 then
                    e:SetModelScale(p.scale, 0)
                end
                if p.skin then e:SetSkin(p.skin) end
                for _, bg in ipairs(p.bodygroups or {}) do e:SetBodygroup(bg[1], bg[2]) end
                for idx, mat in pairs(p.submaterials or {}) do e:SetSubMaterial(tonumber(idx), mat) end
                props[#props + 1] = { ent = e, pos = p.pos or Vector(), ang = p.ang or Angle(), suitSkin = p.suitSkin }
            end
        end
    end
    pnl.lpProps = props
end

-- à appeler dans DrawModel du panneau, juste après le véhicule
function G.DessinerAccessoires(pnl, ent)
    if not pnl.lpProps or not IsValid(ent) then return end
    for _, p in ipairs(pnl.lpProps) do
        local e = p.ent
        if IsValid(e) then
            if p.suitSkin and e:GetSkin() ~= ent:GetSkin() then e:SetSkin(ent:GetSkin()) end
            e:SetPos(ent:LocalToWorld(p.pos))
            e:SetAngles(ent:LocalToWorldAngles(p.ang))
            e:SetupBones()
            e:DrawModel()
        end
    end
end

function G.ApercuVehicule(parent)
    local mp = vgui.Create("DModelPanel", parent)
    mp:SetFOV(38)
    mp.zoom, mp.lacet, mp.glisse = 1, 30, nil
    mp:SetAmbientLight(Color(70, 75, 90))
    mp:SetDirectionalLight(BOX_TOP, Color(255, 250, 240))
    mp:SetDirectionalLight(BOX_FRONT, Color(170, 175, 190))
    mp:SetDirectionalLight(BOX_RIGHT, Color(110, 115, 130))
    function mp:Charger(classe, couleur, nom, sous)
        self.nom, self.sous = nom, sous
        if couleur then
            self.teinte = IsColor(couleur) and couleur or Color(couleur[1] or couleur.r or 255, couleur[2] or couleur.g or 255, couleur[3] or couleur.b or 255)
        else
            self.teinte = Color(255, 255, 255)
        end
        if self.classe == classe and IsValid(self.Entity) then self:SetColor(self.teinte) return end
        self.classe = classe
        local m = G.ModeleClient(classe)
        self.manque = not m or m == "" or not file.Exists(m, "GAME")
        self.chemin = m
        if self.manque then
            G.RetirerAccessoires(self)
            if IsValid(self.Entity) then self.Entity:Remove() end
            self.Entity, self.centre = nil, nil
            return
        end
        self:SetModel(m)
        if not couleur then
            local c = champ(classe, "LPColor")
            if IsColor(c) or (istable(c) and c.r) then self.teinte = Color(c.r, c.g, c.b) end
        end
        self:SetColor(self.teinte)
        local ent = self.Entity
        if not IsValid(ent) then return end
        G.AppliquerApparence(self, ent, classe)
        local mins, maxs = ent:GetRenderBounds()
        self.centre = (mins + maxs) / 2
        self.rayon = math.max(mins:Distance(maxs) / 2, 40)
    end
    function mp:LayoutEntity(ent)
        if not self.centre then return end
        if self.glisse then
            local x = gui.MouseX()
            self.lacet = self.lacet + (x - self.glisse) * 0.5
            self.glisse = x
        else
            self.lacet = self.lacet + FrameTime() * 14
        end
        ent:SetAngles(Angle(0, self.lacet % 360, 0))
        local dist = self.rayon / math.tan(math.rad(self:GetFOV() / 2)) * self.zoom
        self:SetCamPos(self.centre + Vector(dist * 0.86, 0, dist * 0.32))
        self:SetLookAt(self.centre + Vector(0, 0, -self.rayon * 0.05))
    end
    function mp:OnMousePressed(code) if code == MOUSE_LEFT then self.glisse = gui.MouseX() self:MouseCapture(true) end end
    function mp:OnMouseReleased(code) if code == MOUSE_LEFT then self.glisse = nil self:MouseCapture(false) end end
    function mp:OnMouseWheeled(d) self.zoom = math.Clamp(self.zoom - d * 0.08, 0.6, 1.5) return true end
    local dessinBase = mp.DrawModel
    function mp:DrawModel()
        dessinBase(self)
        G.DessinerAccessoires(self, self.Entity)
    end
    function mp:OnRemove() G.RetirerAccessoires(self) end
    local paintBase = mp.Paint
    function mp:Paint(w, h)
        H.Boite(0, 0, w, h, S(14), C.Carte, 255)
        H.Boite(w * 0.12, h * 0.70, w * 0.76, S(18), S(9), C.Marine, 140)     -- sol
        if self.nom then
            H.Texte(H.Couper(self.nom, P.Gras, w - S(32)), P.Gras, S(16), S(14), C.Ivoire, 255)
            if self.sous then H.Texte(H.Couper(self.sous, P.Petit, w - S(32)), P.Petit, S(16), S(16) + L.Gras, C.Gris, 255) end
        end
        if not self.classe then
            H.Texte("Choisis un véhicule", P.Gras, w / 2, h / 2 - L.Gras / 2, C.Doux, 255, 1)
            return
        end
        if self.manque then
            H.Texte("Aperçu indisponible", P.Gras, w / 2, h / 2 - L.Gras, C.Doux, 255, 1)
            H.Texte(self.chemin and ("Modèle introuvable : " .. self.chemin) or "Modèle inconnu pour cette classe", P.Petit, w / 2, h / 2 + S(4), C.Doux, 255, 1)
            return
        end
        paintBase(self, w, h)
        H.Texte("Glisser pour tourner · molette pour zoomer", P.Petit, w / 2, h - L.Petit - S(10), C.Doux, 200, 1)
    end
    return mp
end


-- oink.industries
-- lua source: addons/lbdh_entrainements/lua/lbdh_entrainements/client/soins/20_corps.lua
-- client/soins/20_corps.lua : silhouette cliquable du blessé (vue de face / de dos), dessinée en formes lissées.
-- Mêmes repères qu'avant (200 x 400 ; à gauche de l'écran = côté droit du blessé vu de face). L'uniforme a la teinte
-- du camp ; une zone coupée montre la peau ; les blessures trouvées sont des pastilles (plaie rouge, brûlure orange,
-- gelure bleue), un garrot est un trait or, une main marque la compression. Clic = zone choisie pour les gestes.
local E = LBDH_ENTR
local B = E.Soins
local K = E.UI
local UI = Limule.UI
local S = UI.S
local P = B.CL

local FORMES_FACE = {
    tete = { 74, 10, 52, 54, true }, cou = { 89, 66, 22, 14 },
    thorax_d = { 62, 82, 37, 68 }, thorax_g = { 101, 82, 37, 68 }, abdomen = { 64, 152, 72, 52 },
    bras_d = { 30, 84, 28, 128 }, bras_g = { 142, 84, 28, 128 },
    jambe_d = { 64, 207, 35, 178 }, jambe_g = { 101, 207, 35, 178 },
}
local FORMES_DOS = {
    tete = { 74, 10, 52, 54, true }, dos = { 62, 82, 76, 82 }, fesses = { 64, 166, 72, 38 },
    bras_d = { 142, 84, 28, 128 }, bras_g = { 30, 84, 28, 128 },
    jambe_d = { 101, 207, 35, 178 }, jambe_g = { 64, 207, 35, 178 },
}
P.FORMES_FACE, P.FORMES_DOS = FORMES_FACE, FORMES_DOS

-- Teinte d'uniforme par camp (drap olive US, feldgrau allemand) et de la peau, mêlées au thème au dessin.
local UNIFORME = { us = Color(104, 100, 62), german = Color(92, 102, 96) }
local PEAU = Color(200, 164, 132)

function P.FormesVisibles()
    local V = P.V
    return (V and V.etat and not V.etat.face) and FORMES_DOS or FORMES_FACE
end

local CORPS = {}

function CORPS:Init()
    self.survol = nil
    self:SetCursor("arrow")
end

-- Repère -> écran : échelle et décalage pour centrer la silhouette dans le panneau.
function CORPS:Repere(w, h)
    local k = math.min(w / 200, h / 400)
    return k, (w - 200 * k) / 2, (h - 400 * k) / 2
end

function CORPS:ZoneSous(mx, my)
    local w, h = self:GetSize()
    local k, ox, oy = self:Repere(w, h)
    local fx, fy = (mx - ox) / k, (my - oy) / k
    for id, f in pairs(P.FormesVisibles()) do
        if fx >= f[1] and fx <= f[1] + f[3] and fy >= f[2] and fy <= f[2] + f[4] then return id end
    end
end

function CORPS:Think()
    local z
    if self:IsHovered() then z = self:ZoneSous(self:CursorPos()) end
    if z ~= self.survol then
        self.survol = z
        self:SetCursor(z and "hand" or "arrow")
    end
end

function CORPS:OnMousePressed(code)
    if code ~= MOUSE_LEFT or not self.survol then return end
    local V = P.V
    if not V then return end
    V.zone = self.survol
    K.Son("clic")
    if P.MajGestes then P.MajGestes() end
end

function CORPS:Paint(w, h)
    local V = P.V
    if not V then return end
    local C = UI.Colors
    local e = V.etat
    local k, ox, oy = self:Repere(w, h)
    local base = UI.Mix(C.Surface2, UNIFORME[V.faction] or UNIFORME.us, 0.42)
    local peau = UI.Mix(C.Surface2, PEAU, 0.62)

    for id, f in pairs(P.FormesVisibles()) do
        local x, y = ox + f[1] * k, oy + f[2] * k
        local fw, fh = f[3] * k, f[4] * k
        local coupe = e and e.coupe[id]
        local choisie = V.zone == id
        local fond = coupe and peau or base
        if self.survol == id then fond = UI.Mix(fond, C.Text, 0.10) end
        local bord = choisie and C.Accent or (self.survol == id and C.Line2 or C.Line)
        local ep = choisie and math.max(2, S(2)) or 1
        local r = f[5] and math.floor(math.min(fw, fh) / 2) or S(8)
        UI.RoundRect(x, y, fw, fh, r, bord)
        UI.RoundRect(x + ep, y + ep, fw - ep * 2, fh - ep * 2, math.max(r - ep, 0), fond)
    end

    if not e then return end
    -- garrots, puis blessures (pastilles centrées, en colonne), puis mains qui compriment
    local parZone = {}
    for _, bl in ipairs(e.trouvees) do
        parZone[bl.zone] = parZone[bl.zone] or {}
        local t = parZone[bl.zone]
        t[#t + 1] = bl
    end
    local formes = P.FormesVisibles()
    for id, liste in pairs(parZone) do
        local f = formes[id]
        if f then
            local x, y = ox + f[1] * k, oy + f[2] * k
            local fw, fh = f[3] * k, f[4] * k
            local garrot, comp = false, false
            for _, bl in ipairs(liste) do
                garrot = garrot or bl.garrot
                comp = comp or bl.comp
            end
            if garrot then UI.Pill(x + S(4), y + S(10), fw - S(8), S(6), C.Accent) end
            local d = S(14)
            local pas = S(18)
            local cx = x + fw / 2
            local cy0 = y + fh / 2 - (#liste - 1) * pas / 2
            for i, bl in ipairs(liste) do
                local cy = cy0 + (i - 1) * pas
                UI.Dot(cx, cy, d + S(4), C.Bg)
                UI.Dot(cx, cy, d, P.CouleurType(bl.T))
            end
            if comp then
                local cy = cy0 + #liste * pas + S(4)
                UI.Dot(cx, cy, S(24), C.Accent)
                UI.DrawIcon("hand-palm", cx, cy, 15, C.OnAccent, "fill")
            end
        end
    end
end

vgui.Register("LBDH_ENTR_SoinsCorps", CORPS, "Panel")

-- Ligne sous la silhouette : zone SURVOLÉE seulement (état de l'uniforme, blessures trouvées). La zone choisie a
-- déjà son contour or et sa pastille au-dessus des gestes : rien ici hors survol, sauf l'aide tant qu'aucune zone
-- n'est choisie.
function P.InfoZone()
    local V = P.V
    if not V then return "" end
    local corps = V.corps
    local id = IsValid(corps) and corps.survol
    local z = id and B.ZoneIndex[id]
    if not z then return V.zone and "" or P.L("ui.corps_aide") end
    local e = V.etat
    local n = 0
    if e then for _, bl in ipairs(e.trouvees) do if bl.zone == id then n = n + 1 end end end
    local morceaux = { K.T(z.nom) }
    if id ~= "tete" then morceaux[#morceaux + 1] = P.L((e and e.coupe[id]) and "ui.zone_coupe" or "ui.zone_intacte") end
    if n > 0 then morceaux[#morceaux + 1] = Limule.Plural(B.Cle("ui.blessures"), n) end
    return table.concat(morceaux, " · ")
end


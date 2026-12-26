-- oink.industries
-- lua source: addons/lbdh_entrainements/lua/lbdh_entrainements/client/artillerie/20_carnet.lua
-- client/artillerie/20_carnet.lua : ce que voit l'élève pendant l'exercice.
--   - le carnet de tir (panneau HUD à droite) : la cible et sa case, puis chaque coup annoncé EN CLAIR dans la langue
--     du joueur (« 40 m trop long, 20 m à gauche »), avec en petit l'annonce d'époque de l'observateur du camp de la
--     batterie (« 40 over, 20 left ») ; en bas, ce qu'il reste à faire. Rien à cliquer. Le bandeau de la base garde le
--     titre, la consigne, le minuteur et le nombre de coups ;
--   - dans la console d'artillerie (hook ArtilleryComputer.PaintMap) : la case de la cible tracée en or, sans point
--     exact (le client ne le connaît pas) ;
--   - LBDH_ENTR.ArtiMasquer() : vrai pendant l'exercice, lu par lbdh_radio_appui pour taire ses aides ; le télémètre
--     des jumelles de lbdh_reco est masqué par son drapeau LBDH_Reco.TelemetreMasque.
local E = LBDH_ENTR
local K = E.UI
local UI = Limule.UI
local A = E.A
local AR = E.Arti
local S = UI.S
local T = AR.T

AR.Cl = AR.Cl or {}
local CL = AR.Cl
CL.coups = CL.coups or {}

local MAX_COUPS = 5

function E.ArtiMasquer()
    return CL.m ~= nil
end

-- Télémètre des jumelles de reconnaissance (lbdh_reco) : même drapeau que le module reco, posé seulement pendant
-- l'exercice et rendu à la fin (une seule session par joueur : pas de conflit avec le repérage).
local function telemetre(masquer)
    if not LBDH_Reco then return end
    if masquer then
        LBDH_Reco.TelemetreMasque = true
        CL.telemetre = true
    elseif CL.telemetre then
        LBDH_Reco.TelemetreMasque = false
        CL.telemetre = nil
    end
end

local function oublier()
    telemetre(false)
    CL.m, CL.etat = nil, nil
    CL.coups = {}
end
AR.Oublier = oublier

-- === Réception ===================================================================

A.Net.Receive("artillerie.mission", function(m)
    CL.m = m
    CL.coups = {}
    CL.etat = nil
    m.message = AR.MessageObservateur(m.camp, m.nature, m.case)
    telemetre(true)
    K.Son("ouvrir")
end)

A.Net.Receive("artillerie.coup", function(c)
    if not CL.m then return end
    c.t = CurTime()
    table.insert(CL.coups, 1, c)
    while #CL.coups > MAX_COUPS do table.remove(CL.coups) end
    K.Son(c.but and "succes" or "indice")
end)

A.Net.Receive("artillerie.etat", function(e) CL.etat = e end)

A.Net.Receive("artillerie.clore", function() oublier() end)

-- Ce que dit le carnet pour un coup : l'explication en clair, puis l'annonce d'époque (une fois par coup).
local function textes(c)
    if not c._expl then
        local camp = CL.m and CL.m.camp or "us"
        c._expl = AR.Explication(camp, c)
        c._cit = "« " .. AR.Citation(camp, c) .. " »"
    end
    return c._expl, c._cit
end
AR.TextesCoup = textes

-- === Carnet de tir (HUD) ===============================================================

local LARG = 400      -- px 1080p
local CARNET = {}

function CARNET:Init()
    self:SetMouseInputEnabled(false)
    self:SetKeyboardInputEnabled(false)
    self:SetAlpha(0)
end

-- Hauteurs (px écran) : en-tête, lignes de coups, pied.
function CARNET:Mise()
    return S(92), S(56), math.max(#CL.coups, 1), S(58)
end

function CARNET:Mesurer()
    local w = S(LARG)
    local enTete, hCoup, n, pied = self:Mise()
    self:SetSize(w, enTete + n * hCoup + pied)
    self:SetPos(ScrW() - w - S(24), math.Round(ScrH() * 0.26))
end

function CARNET:Think()
    local lp = LocalPlayer()
    local hud = GetConVar("cl_drawhud")
    -- une mission sans session (rechargement, message perdu) est oubliée
    if CL.m and not K.Etat.session then oublier() end
    local voulu = (CL.m and IsValid(lp) and lp:Alive() and (not hud or hud:GetBool())) and 1 or 0
    local a = UI.Anim(self, "a", voulu, 10)
    if a ~= self._a then
        self._a = a
        self:SetAlpha(255 * a)
    end
    -- taille : refaite quand le nombre de lignes change
    local cle = #CL.coups
    if cle ~= self._cle or self._echelle ~= S(1000) then
        self._cle, self._echelle = cle, S(1000)
        self:Mesurer()
    end
end

function CARNET:Paint(w, h)
    local m = CL.m
    if not m or (self._a or 0) < 0.01 then return end
    local C = UI.Colors
    local e = CL.etat
    K.Cadre(0, 0, w, h, S(10), C.Bg, C.Line)
    local enTete, hCoup, _, pied = self:Mise()

    -- en-tête : la cible et sa case, puis le message d'ouverture de l'observateur (couleur d'époque)
    UI.Dot(S(34), S(32), S(36), UI.Mix(C.Surface2, C.Accent, 0.16))
    UI.DrawIcon("notebook", S(34), S(32), 18, C.Accent, "bold")
    K.TexteMid(T("carnet.titre"), 15, 700, S(62), S(20), C.Text3)
    UI.DrawFit(self, T("carnet.cible", { nature = Limule.L(AR.CleNature(m.nature)), case = m.case }), K.Font(19, 700),
        S(62), S(42), w - S(78), C.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    UI.DrawFit(self, m.message or "", K.Font(15, 500), S(16), S(72), w - S(32), C.Text3, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    surface.SetDrawColor(C.Line.r, C.Line.g, C.Line.b, C.Line.a or 255)
    surface.DrawRect(S(16), enTete - 1, w - S(32), 1)

    -- coups : le plus récent en haut ; les plus anciens s'estompent
    local y = enTete
    if #CL.coups == 0 then
        K.TexteMid(T("carnet.vide"), 15, 500, S(16), y + hCoup / 2, C.Text3)
    end
    for i, c in ipairs(CL.coups) do
        local cy = y + hCoup / 2
        local frais = math.Clamp(1 - (CurTime() - (c.t or 0)) / 0.6, 0, 1)
        if i == 1 and frais > 0 then
            UI.RoundRect(S(8), y + S(2), w - S(16), hCoup - S(4), S(8), UI.Mix(C.Bg, C.Accent, 0.10 * frais))
        end
        UI.Dot(S(30), cy, S(28), c.but and C.Ok or UI.Mix(C.Surface2, C.Text3, 0.25))
        UI.TextMid(tostring(c.n), K.Font(15, 700), S(30), cy, c.but and C.Bg or C.Text, TEXT_ALIGN_CENTER)
        local expl, cit = textes(c)
        local x, maxW = S(54), w - S(54) - S(16)
        local col = i == 1 and C.Text or C.Text2
        if c.but then col = C.Ok elseif c.perdu then col = C.Warn end
        UI.DrawFit(self, expl, K.Font(19, 700), x, cy - S(10), maxW, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        UI.DrawFit(self, cit, K.Font(15, 500), x, cy + S(13), maxW, C.Text3, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        y = y + hCoup
    end

    -- pied : ce qu'il reste à faire
    surface.SetDrawColor(C.Line.r, C.Line.g, C.Line.b, C.Line.a or 255)
    surface.DrawRect(S(16), h - pied, w - S(32), 1)
    local aide
    if e and not e.surPiece then
        aide = T("carnet.monte", { piece = m.piece })
    elseif #CL.coups == 0 then
        aide = T("carnet.aide_console")
    else
        aide = T("carnet.aide_corrige")
    end
    UI.DrawFit(self, aide, K.Font(15, 600), S(16), h - pied + S(19), w - S(32), C.Text2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    UI.DrawFit(self, T("carnet.objectif", { par = m.par, max = m.max }), K.Font(15, 500), S(16), h - S(19), w - S(32),
        C.Text3, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

vgui.Register("LBDH_ENTR_ArtiCarnet", CARNET, "EditablePanel")

local function carnet()
    if not IsValid(CL._carnet) then CL._carnet = vgui.Create("LBDH_ENTR_ArtiCarnet") end
    return CL._carnet
end
hook.Add("Limule.UI.ScaleChanged", "lbdh_entr_arti_carnet", function()
    if IsValid(CL._carnet) then CL._carnet._echelle = nil end
end)
-- Créé à la première mission (pas de panneau tant que personne ne s'entraîne).
hook.Add("Think", "lbdh_entr_arti_carnet", function()
    if CL.m then
        carnet()
        hook.Remove("Think", "lbdh_entr_arti_carnet")
    end
end)
-- Rechargement à chaud : ancien panneau (ancienne classe) retiré.
if IsValid(CL._carnet) then
    CL._carnet:Remove()
    CL._carnet = nil
end

-- Anciennes commandes (tir d'efficacité, ordre d'exercice) : elles n'existent plus ; les crochets de l'ancienne
-- version sont retirés au rechargement à chaud.
hook.Remove("HUDPaint", "lbdh_entr_arti_obs")

-- === Dans la console d'artillerie ===========================================================
-- Case de la cible : contour et voile légers, libellé ; jamais le point exact (le client ne le connaît pas).
-- Rectangle aligné sur les axes (WorldToScreen remappe X et Y séparément) : pas de crénelage.

hook.Add("ArtilleryComputer.PaintMap", "lbdh_entr_arti_case", function(map, w, h)
    if not CL.m or not map.WorldToScreen then return end
    local m = CL.m
    local C = UI.Colors
    local ax, ay = map:WorldToScreen(Vector(m.x0, m.y1, 0))
    local bx, by = map:WorldToScreen(Vector(m.x1, m.y0, 0))
    if ax and bx then
        local x0, x1 = math.min(ax, bx), math.max(ax, bx)
        local y0, y1 = math.min(ay, by), math.max(ay, by)
        local cw, ch = x1 - x0, y1 - y0
        if cw >= 2 and ch >= 2 then
            surface.SetDrawColor(C.Accent.r, C.Accent.g, C.Accent.b, 40)
            surface.DrawRect(x0, y0, cw, ch)
            surface.SetDrawColor(C.Accent.r, C.Accent.g, C.Accent.b, 230)
            surface.DrawOutlinedRect(x0, y0, cw, ch, math.max(1, math.Round(S(2))))
        end
        local f = K.Font(15, 700)
        local tw = UI.TextW(m.case, f) + S(16)
        local ph = S(24)
        local px, py = (x0 + x1) / 2 - tw / 2, y0 - ph - S(4)
        if py < S(4) then py = y1 + S(4) end
        UI.Pill(px, py, tw, ph, C.Accent)
        UI.TextMid(m.case, f, px + tw / 2, py + ph / 2, C.OnAccent, TEXT_ALIGN_CENTER)
    end
end)


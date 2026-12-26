-- oink.industries
-- lua source: addons/lbdh_entrainements/lua/lbdh_entrainements/client/reco/20_stand.lua
-- client/reco/20_stand.lua : carton du moniteur pendant le stand (à droite de l'écran) : la cible en cours dessinée à
-- l'échelle, les impacts observés de cette exposition (touchés en vert, manqués en orange, le dernier entouré) et
-- l'annonce du moniteur. Tout vient du serveur (reco.expo, reco.tir) ; le bandeau de la base porte déjà le numéro de
-- la cible (compteur), la distance et les coups restants (consigne) : le carton ne les répète pas. Phase (reco.phase) : télémètre des
-- jumelles masqué pendant le repérage (lbdh_reco lit LBDH_Reco.TelemetreMasque).
local E = LBDH_ENTR
local K = E.UI
local R = E.Reco
local UI = Limule.UI
local A = E.A
local S = UI.S
local RES = R.RES

R.Cl = R.Cl or { phase = 0, rapports = {}, ordre = {} }
local Cl = R.Cl
Cl.tirs = Cl.tirs or {}

local LARG, HAUT = 280, 420
local SOUS = 130   -- px 1080p sous la cible pour l'annonce : 2 lignes en 19 px gras + la précédente sur 2 lignes en 15 px

local function estTouche(res) return res ~= RES.MANQUE and res ~= RES.NONOBS end

-- === Panneau =====================================================================

local CARTON = {}

function CARTON:Init()
    self:SetMouseInputEnabled(false)
    self:SetKeyboardInputEnabled(false)
    self:SetAlpha(0)
    self:Placer()
end

function CARTON:Placer()
    local w, h = S(LARG), S(HAUT)
    self:SetSize(w, h)
    self:SetPos(ScrW() - w - S(24), math.Round(ScrH() * 0.5 - h / 2))
end

function CARTON:Think()
    local hud = GetConVar("cl_drawhud")
    local voulu = (Cl.phase == R.PHASE.STAND and Cl.expo ~= nil and (not hud or hud:GetBool())) and 1 or 0
    local a = UI.Anim(self, "a", voulu, 8)
    if a ~= self._a then
        self._a = a
        self:SetAlpha(255 * a)
    end
end

-- Silhouette ou cible ronde, à l'échelle. Renvoie le point visé (x, y) et l'échelle (px par unité).
local function dessinerCible(ex, x0, y0, dw, dh, actif)
    local C = UI.Colors
    local H, W = math.max(ex.h, 1), math.max(ex.w, 1)
    local sc = math.min(dh * 0.80 / H, dw * 0.70 / W)
    local cx = x0 + dw / 2
    local bas = y0 + dh * 0.90
    local ay = bas - H * (ex.visee / 255) * sc
    local carton = UI.Mix(C.Surface2, C.Text3, actif and 0.38 or 0.16)
    if ex.forme == 2 then
        local r = math.min(W, H) / 2 * sc
        UI.Dot(cx, ay, r * 2, carton)
        UI.Dot(cx, ay, r * 2 * R.ZonesDisque.milieu, UI.Mix(C.Surface2, C.Text3, actif and 0.55 or 0.22))
        UI.Dot(cx, ay, r * 2 * R.ZonesDisque.centre, UI.Mix(C.Surface2, C.Text3, actif and 0.75 or 0.30))
    else
        local tete = H * 0.17 * sc
        local corps = H * 0.80 * sc
        local larg = W * sc
        UI.RoundRect(math.Round(cx - larg / 2), math.Round(bas - corps), math.Round(larg), math.Round(corps), math.Round(math.min(larg * 0.35, S(18))), carton)
        UI.Dot(cx, bas - H * 0.905 * sc, tete, carton)
    end
    -- point visé : petite croix fine
    local col = UI.Alpha(C.Accent, actif and 200 or 90)
    surface.SetDrawColor(col.r, col.g, col.b, col.a)
    surface.DrawRect(math.Round(cx - S(6)), math.Round(ay), S(12), 1)
    surface.DrawRect(math.Round(cx), math.Round(ay - S(6)), 1, S(12))
    return cx, ay, sc
end

function CARTON:Paint(w, h)
    local ex = Cl.expo
    if not ex or (self._a or 0) < 0.01 then return end
    local C = UI.Colors
    K.Cadre(0, 0, w, h, S(10), C.Bg, C.Line)
    K.Texte(Limule.L("lbdh_entr.reco.hud.moniteur"), 15, 700, S(16), S(14), C.Text3)

    local x0, y0 = S(16), S(42)
    local dw, dh = w - S(32), h - S(42) - S(SOUS)
    K.Cadre(x0, y0, dw, dh, S(8), C.Surface1, C.Line)
    local cx, ay, sc = dessinerCible(ex, x0, y0, dw, dh, ex.actif)

    -- impacts observés de cette exposition
    local marge = S(8)
    local n = #Cl.tirs
    for i, t in ipairs(Cl.tirs) do
        if t.obs then
            local px = math.Clamp(cx + t.dx * sc, x0 + marge, x0 + dw - marge)
            local py = math.Clamp(ay - t.dy * sc, y0 + marge, y0 + dh - marge)
            local col = estTouche(t.res) and C.Ok or C.Warn
            if i == n then
                local p = math.Clamp((CurTime() - t.t) / 0.4, 0, 1)
                K.Anneau(px, py, S(10) + (1 - p) * S(8), S(2), 1, col, UI.PanelAlpha(self))
            end
            UI.Dot(px, py, S(9), col)
        end
    end

    -- annonce du moniteur (la dernière, puis la précédente en gris)
    -- sans coup : cible levée = « tire ! », sinon cible suivante ou fin du tir
    local yA = y0 + dh + S(14)
    local tw = w - S(32)
    local der = Cl.tirs[n]
    if not der then
        if ex.actif then
            K.Paragraphe(Limule.L("lbdh_entr.reco.hud.feu"), 19, 700, S(16), yA, tw, C.Accent)
        else
            local cle = (ex.i or 0) < (ex.n or 0) and "lbdh_entr.reco.consigne.pause" or "lbdh_entr.reco.hud.fin"
            K.Paragraphe(Limule.L(cle), 19, 600, S(16), yA, tw, C.Text3)
        end
        return
    end
    local col = estTouche(der.res) and C.Ok or (der.res == RES.NONOBS and C.Text2 or C.Warn)
    local hA = K.Paragraphe(der.annonce, 19, 700, S(16), yA, tw, col)
    local prec = Cl.tirs[n - 1]
    if prec then
        -- la précédente seulement si elle tient dans le carton
        local yP = yA + hA + S(4)
        if yP + K.Paragraphe(prec.annonce, 15, 500, S(16), yP, tw, C.Text3, false) <= h - S(8) then
            K.Paragraphe(prec.annonce, 15, 500, S(16), yP, tw, C.Text3)
        end
    end
end

vgui.Register("LBDH_ENTR_RecoCarton", CARTON, "EditablePanel")

local function carton()
    if not IsValid(Cl._carton) then Cl._carton = vgui.Create("LBDH_ENTR_RecoCarton") end
    return Cl._carton
end

hook.Add("Limule.UI.ScaleChanged", "lbdh_entr_reco_carton", function()
    if IsValid(Cl._carton) then Cl._carton:Placer() end
end)

-- === Réseau ======================================================================

local function sifflet()
    local f = "lbdh_capture/sifflet.ogg"
    if file.Exists("sound/" .. f, "GAME") then surface.PlaySound(f) else K.Son("alerte") end
end

A.Net.Receive("reco.phase", function(d)
    local avant = Cl.phase
    Cl.phase, Cl.unite, Cl.niveau = d.phase, d.unite, d.niveau
    -- LBDH entr : lbdh_reco masque le télémètre des jumelles tant que ce drapeau est levé (repérage)
    LBDH_Reco = LBDH_Reco or {}
    LBDH_Reco.TelemetreMasque = d.phase == R.PHASE.REPERAGE
    if d.phase == R.PHASE.STAND then
        Cl.tirs, Cl.expo = {}, nil
        carton()
        if avant ~= R.PHASE.STAND then sifflet() end
    else
        Cl.expo = nil
        Cl.tirs = {}
    end
    if d.phase == R.PHASE.REPERAGE and avant ~= R.PHASE.REPERAGE then sifflet() end
    if d.phase == R.PHASE.AUCUNE then
        Cl.rapports, Cl.ordre = {}, {}
        if R.FermerRapport then R.FermerRapport() end
    end
end)

A.Net.Receive("reco.expo", function(d)
    if d.actif then
        Cl.tirs = {}
        K.Son("indice")
    end
    Cl.expo = d
    carton()
end)

A.Net.Receive("reco.tir", function(d)
    d.t = CurTime()
    Cl.tirs[#Cl.tirs + 1] = d
    if #Cl.tirs > 12 then table.remove(Cl.tirs, 1) end
    if estTouche(d.res) then K.Son("succes") elseif d.obs then K.Son("choix") else K.Son("moins") end
end)

-- Rechargement à chaud : ancien panneau retiré.
if IsValid(Cl._carton) then
    Cl._carton:Remove()
    Cl._carton = nil
    if Cl.phase == R.PHASE.STAND then carton() end
end


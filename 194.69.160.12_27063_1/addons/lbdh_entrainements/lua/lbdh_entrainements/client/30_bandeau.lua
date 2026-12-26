-- oink.industries
-- lua source: addons/lbdh_entrainements/lua/lbdh_entrainements/client/30_bandeau.lua
-- client/30_bandeau.lua : bandeau d'exercice en haut au centre pendant une session (titre, consigne, minuteur en
-- anneau, compteur), discret ; rien quand il n'y a pas de session. Abandon : la croix du bandeau (souris par C),
-- la commande console lbdh_entr_abandon, ou !entr_abandon au chat. Le contenu vient du serveur (lbdh_entr.bandeau).
local E = LBDH_ENTR
local K = E.UI
local UI = Limule.UI
local A = E.A
local S = UI.S

K.Etat = K.Etat or { session = false, actif = false }
K.BandeauY = K.BandeauY or 14   -- px 1080p depuis le haut de l'écran

local H = 64          -- hauteur, px 1080p
local LARG_MIN, LARG_MAX = 380, 680

local function demanderAbandon()
    if not K.Etat.session then return end
    UI.Confirm({
        kind = "warn",
        title = "lbdh_entr.abandon.titre",
        text = "lbdh_entr.abandon.texte",
        confirm = "lbdh_entr.abandon.ok",
        width = 420,
        onConfirm = function() A.Net.SendToServer("abandon") end,
    })
end
K.DemanderAbandon = demanderAbandon

local BANDEAU = {}

function BANDEAU:Init()
    self:SetMouseInputEnabled(false)
    self:SetKeyboardInputEnabled(false)
    self:SetAlpha(0)
    self.croix = vgui.Create("LimuleUIIconButton", self)
    self.croix:SetIcon("x", 16):SetTip(Limule.L("lbdh_entr.abandon.aide"))
    self.croix.DoClick = demanderAbandon
end

-- Largeur selon les textes, puis position (haut, centre).
function BANDEAU:Mesurer()
    local e = K.Etat
    local w = S(LARG_MIN)
    if e.actif then
        local tw = math.max(UI.TextW(e.titre or "", K.Font(19, 700)), UI.TextW(e.consigne or "", K.Font(15, 500)))
        local droite = S(28) + S(14)
        if e.compteur and e.compteur ~= "" then droite = droite + UI.TextW(e.compteur, K.Font(15, 700)) + S(20) + S(10) end
        w = math.Clamp(S(68) + tw + S(16) + droite, S(LARG_MIN), math.min(S(LARG_MAX), ScrW() - S(32)))
    end
    self:SetSize(w, S(H))
    self:SetPos(math.Round((ScrW() - w) / 2), S(K.BandeauY))
    self.croix:SetSize(S(28), S(28))
    self.croix:SetPos(w - S(14) - S(28), math.Round((S(H) - S(28)) / 2))
end

-- Jamais SetVisible(false) : un panneau caché ne « pense » plus et ne reviendrait pas. Opacité 0 et souris coupée.
function BANDEAU:Think()
    local e = K.Etat
    local hud = GetConVar("cl_drawhud")
    local voulu = e.actif and (not hud or hud:GetBool()) and 1 or 0
    local a = UI.Anim(self, "a", voulu, 10)
    if a ~= self._a then
        self._a = a
        self:SetAlpha(255 * a)
        local souris = a > 0.5
        if souris ~= self._souris then
            self._souris = souris
            self:SetMouseInputEnabled(souris)
            self.croix:SetMouseInputEnabled(souris)
        end
    end
end

function BANDEAU:Paint(w, h)
    local e = K.Etat
    if not e.titre or (self._a or 0) < 0.01 then return end
    local C = UI.Colors
    K.Cadre(0, 0, w, h, S(10), C.Bg, C.Line)

    -- gauche : minuteur (anneau + secondes) ou icône du jeu
    local cx, cy, r = S(36), h / 2, S(22)
    if e.finCl and e.total and e.total > 0 then
        local reste = math.max(0, e.finCl - CurTime())
        K.Anneau(cx, cy, r, S(4), reste / e.total)
        local s = math.ceil(reste)
        local t = s >= 60 and string.format("%d:%02d", math.floor(s / 60), s % 60) or tostring(s)
        K.TexteMid(t, 15, 700, cx, cy, reste / e.total > 0.25 and C.Text or C.Bad, TEXT_ALIGN_CENTER)
    else
        UI.Dot(cx, cy, r * 2, UI.Mix(C.Surface2, C.Accent, 0.16))
        local def = E.Jeux[e.jeu]
        UI.DrawIcon(def and def.icone or "target", cx, cy, 20, C.Accent, "bold")
    end

    -- droite : compteur en pilule, puis la croix (panneau enfant)
    local xd = w - S(14) - S(28) - S(14)
    if e.compteur and e.compteur ~= "" then
        local f = K.Font(15, 700)
        local pw = UI.TextW(e.compteur, f) + S(20)
        local ph = S(26)
        UI.Pill(xd - pw, cy - ph / 2, pw, ph, C.Surface3)
        UI.TextMid(e.compteur, f, xd - pw / 2, cy, C.Text, TEXT_ALIGN_CENTER)
        xd = xd - pw - S(10)
    end

    -- milieu : titre et consigne
    local x = S(68)
    local maxW = xd - x - S(6)
    if e.consigne and e.consigne ~= "" then
        UI.DrawFit(self, e.titre, K.Font(19, 700), x, cy - S(10), maxW, C.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        UI.DrawFit(self, e.consigne, K.Font(15, 500), x, cy + S(12), maxW, C.Text2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    else
        UI.DrawFit(self, e.titre, K.Font(19, 700), x, cy, maxW, C.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
end

vgui.Register("LBDH_ENTR_Bandeau", BANDEAU, "EditablePanel")

local function bandeau()
    if not IsValid(K._bandeau) then
        K._bandeau = vgui.Create("LBDH_ENTR_Bandeau")
        K._bandeau:Mesurer()
    end
    return K._bandeau
end

A.Net.Receive("bandeau", function(d)
    local e = K.Etat
    e.session, e.actif = d.session, d.actif and d.session
    if e.actif then
        e.jeu, e.titre, e.consigne, e.compteur = d.jeu, d.titre, d.consigne, d.compteur
        if d.reste and d.total then
            e.finCl, e.total = CurTime() + d.reste, d.total
        else
            e.finCl, e.total = nil, nil
        end
    end
    bandeau():Mesurer()
end)

hook.Add("Limule.UI.ScaleChanged", "lbdh_entr_bandeau", function()
    if IsValid(K._bandeau) then K._bandeau:Mesurer() end
end)

concommand.Add("lbdh_entr_abandon", function()
    if not K.Etat.session then
        Limule.Notify(nil, { "lbdh_entr.refus.pas_session" }, Limule.NOTIFY.INFO)   -- { clé } : traduite
        return
    end
    A.Net.SendToServer("abandon")
end)

-- Rechargement à chaud : ancien panneau (ancienne classe) retiré, recréé avec l'état gardé.
if IsValid(K._bandeau) then
    K._bandeau:Remove()
    K._bandeau = nil
    if K.Etat.actif then bandeau() end
end


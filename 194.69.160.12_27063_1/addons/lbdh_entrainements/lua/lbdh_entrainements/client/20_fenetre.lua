-- oink.industries
-- lua source: addons/lbdh_entrainements/lua/lbdh_entrainements/client/20_fenetre.lua
-- client/20_fenetre.lua : fenêtre de jeu des entraînements (LBDH_ENTR.UI.Fenetre), reprise de l'exemple v3 :
-- voile du thème, boîte centrée aux coins ronds (S(10)) et contour fin, en-tête icône Phosphor + titre + sous-titre +
-- croix, Échap ferme, limuleRoot (listes déroulantes et bulles de la lib s'arrêtent ici), une seule fenêtre de jeu
-- à la fois, fermée si le joueur meurt (sauf fermerSiMort = false). La lib n'a pas de fenêtre générique et
-- UI.Confirm détruit UI.OpenDialog : un jeu a donc la sienne.
local K = LBDH_ENTR.UI
local UI = Limule.UI
local S = UI.S

local ENTETE = 76   -- hauteur de l'en-tête, px 1080p
local MARGE = 24

local FEN = {}

function FEN:Init()
    self.limuleRoot = true
    self.opts = {}
    self:SetSize(ScrW(), ScrH())
    self:MakePopup()
    self:SetKeyboardInputEnabled(true)
    UI.Play(self, "open", 0.18)

    self.boite = vgui.Create("EditablePanel", self)
    self.boite.Paint = function(_, w, h) self:PaintBoite(w, h) end

    self.fermer = vgui.Create("LimuleUIIconButton", self.boite)
    self.fermer:SetIcon("x", 18):SetTip(Limule.L("lbdh_entr.fermer"))
    self.fermer:SetSize(S(34), S(34))
    self.fermer.DoClick = function() self:Fermer() end

    self.corps = vgui.Create("EditablePanel", self.boite)

    -- Échelle ou résolution changée : remise en page ; opts.rebuild(corps) pour un jeu qui veut tout refaire.
    hook.Add("Limule.UI.ScaleChanged", self, function(me)
        me:SetSize(ScrW(), ScrH())
        me:InvalidateLayout()
        if me.opts.rebuild then Limule.Try("lbdh_entr rebuild", me.opts.rebuild, me.corps, me) end
    end)
end

function FEN:Setup(opts)
    self.opts = opts or {}
    if self.opts.fermerSiMort == nil then self.opts.fermerSiMort = true end
    self:InvalidateLayout(true)
    return self
end

-- Panneau de contenu (sous l'en-tête, marges comprises).
function FEN:Corps() return self.corps end

function FEN:SetTitre(titre, sousTitre)
    self.opts.titre = titre
    if sousTitre ~= nil then self.opts.sousTitre = sousTitre end
end

function FEN:PerformLayout(w, h)
    local o = self.opts
    local bw, bh
    if o.pleinEcran then
        bw, bh = w, h
    else
        bw = math.min(S(o.largeur or 960), w - S(48))
        bh = math.min(S(o.hauteur or 620), h - S(48))
    end
    local t = UI.Progress(self, self.closing and "close" or "open", UI.Ease.out)
    if self.closing then t = 1 - t end
    self.boite:SetSize(bw, bh)
    self.boite:SetPos(math.Round((w - bw) / 2), math.Round((h - bh) / 2 + (1 - t) * S(12)))
    self.fermer:SetPos(bw - S(18) - self.fermer:GetWide(), math.Round((S(ENTETE) - self.fermer:GetTall()) / 2))
    self.corps:SetPos(S(MARGE), S(ENTETE))
    self.corps:SetSize(bw - S(MARGE) * 2, bh - S(ENTETE) - S(MARGE))
end

function FEN:Think()
    local cle = self.closing and "close" or "open"
    local t = UI.Progress(self, cle, UI.Ease.out)
    if self.closing then t = 1 - t end
    if t ~= self.lastT then
        self.lastT = t
        self:SetAlpha(255 * t)
        self:InvalidateLayout()
    end
    if self.closing then
        if not UI.Playing(self, "close") then self:Remove() end
        return
    end
    if self.opts.fermerSiMort then
        local lp = LocalPlayer()
        if IsValid(lp) and not lp:Alive() then self:Fermer() end
    end
end

function FEN:Paint(w, h)
    if self.opts.pleinEcran then return end
    local v = UI.Colors.Veil
    surface.SetDrawColor(v.r, v.g, v.b, v.a)
    surface.DrawRect(0, 0, w, h)
end

function FEN:PaintBoite(w, h)
    local C, o = UI.Colors, self.opts
    K.Cadre(0, 0, w, h, o.pleinEcran and 0 or S(10), C.Bg, C.Line)
    local x = S(MARGE)
    local cy = S(ENTETE) / 2
    if o.icone then
        UI.RoundRect(x, cy - S(20), S(40), S(40), S(10), UI.Mix(C.Surface2, C.Accent, 0.14))
        UI.DrawIcon(o.icone, x + S(20), cy, 20, C.Accent, "bold")
        x = x + S(40) + S(14)
    end
    local maxW = w - x - S(70)
    local titre = o.titre or ""
    if o.sousTitre and o.sousTitre ~= "" then
        UI.DrawFit(self.boite, titre, K.Font(25, 700), x, cy - S(13), maxW, C.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        UI.DrawFit(self.boite, o.sousTitre, K.Font(15, 500), x, cy + S(13), maxW, C.Text3, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    else
        UI.DrawFit(self.boite, titre, K.Font(25, 700), x, cy, maxW, C.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    -- trait fin sous l'en-tête
    surface.SetDrawColor(C.Line.r, C.Line.g, C.Line.b, C.Line.a or 255)
    surface.DrawRect(S(MARGE), S(ENTETE) - S(10), w - S(MARGE) * 2, 1)
end

function FEN:OnKeyCodePressed(code)
    if code == KEY_ESCAPE then self:Fermer() end
end

-- Fermer(instant) : onClose appelé une seule fois ; fondu de 0,12 s sauf instant.
function FEN:Fermer(instant)
    if self.closing then
        if instant then self:Remove() end
        return
    end
    self.closing = true
    if self.opts.onClose then Limule.Try("lbdh_entr onClose", self.opts.onClose, self) end
    if instant then return self:Remove() end
    UI.Sound("close")
    UI.Play(self, "close", 0.12)
    self:SetMouseInputEnabled(false)
    self:SetKeyboardInputEnabled(false)
end

function FEN:OnRemove()
    if K.FenetreOuverte == self then K.FenetreOuverte = nil end
end

vgui.Register("LBDH_ENTR_Fenetre", FEN, "EditablePanel")

--[[ LBDH_ENTR.UI.Fenetre({ titre, sousTitre, icone, largeur, hauteur, pleinEcran = false, onClose, fermerSiMort,
     rebuild }) -> fen. Textes DÉJÀ traduits (K.T pour une clé). largeur / hauteur en px 1080p (960 x 620).
     fen:Corps() = panneau de contenu ; fen:Fermer() ; fen.fermer = la croix (DoClick remplaçable). ]]--
function K.Fenetre(opts)
    if IsValid(K.FenetreOuverte) then K.FenetreOuverte:Fermer(true) end
    local f = vgui.Create("LBDH_ENTR_Fenetre")
    f:Setup(opts)
    K.FenetreOuverte = f
    UI.Sound("open")
    return f
end

-- Échap ouvre le menu GMod : on ferme d'abord la fenêtre. Une confirmation de la lib par-dessus (UI.Dialog) est
-- fermée par le hook de la lib : on la laisse faire sans fermer le jeu.
hook.Add("OnPauseMenuShow", "lbdh_entr_fenetre", function()
    if IsValid(UI.Dialog) then return end
    local f = K.FenetreOuverte
    if IsValid(f) and not f.closing then
        f:Fermer()
        return false
    end
end)

-- Rechargement à chaud : l'ancienne fenêtre (ancienne classe) disparaît.
if IsValid(K.FenetreOuverte) then K.FenetreOuverte:Remove() end


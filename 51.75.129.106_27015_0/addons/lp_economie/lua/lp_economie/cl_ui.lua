-- oink.industries
-- lua source: addons/lp_economie/lua/lp_economie/cl_ui.lua
--[[-------------------------------------------------------------------------
    lp_economie : petit kit d'interface (client)
    Même direction artistique que lp_hud / lp_police : bleu nuit, Manrope,
    coins arrondis, apparitions courtes. Les polices sont créées à la première
    ouverture (lp_hud se charge après lp_economie).
---------------------------------------------------------------------------]]
local B = {}
LPBanque.UI = B

B.C = {
    Voile = { 6, 8, 12 },    Fond = { 11, 20, 40 },   Carte = { 19, 30, 54 },  Bord = { 34, 48, 77 },
    Champ = { 19, 30, 54 },  Actif = { 38, 55, 83 },  Texte = { 243, 239, 227 }, Gris = { 155, 164, 185 },
    Doux = { 155, 164, 185 }, Bleu = { 91, 141, 239 }, BleuF = { 43, 76, 155 }, Vert = { 70, 190, 110 },
    VertC = { 143, 214, 168 }, Rouge = { 217, 71, 77 }, RougeC = { 243, 163, 166 }, Ambre = { 235, 196, 138 },
    Blanc = { 243, 239, 227 },
}
local C = B.C
C.Or = { 198, 163, 94 }

function B.S(v) return LPHud and LPHud.S(v) or v end
function B.Sortie(t) t = math.Clamp(t, 0, 1) return 1 - (1 - t) ^ 3 end
function B.Approche(cur, cible, v) return Lerp(math.min(1, FrameTime() * (v or 12)), cur, cible) end

local function polices()
    local H = LPHud
    B.P = {
        Titre = H.Police("BqTitre", 800, 24), Grand = H.Police("BqGrand", 800, 34), Moyen = H.Police("BqMoyen", 800, 18),
        Texte = H.Police("BqTexte", 600, 14), Gras = H.Police("BqGras", 700, 14), Petit = H.Police("BqPetit", 600, 12),
        Label = H.Police("BqLabel", 800, 11), Bouton = H.Police("BqBouton", 700, 14), Mono = H.Police("BqMono", 700, 15),
    }
    B.LH = {}
    for k, v in pairs(B.P) do B.LH[k] = H.Hauteur(v) end
end
hook.Add("LPHud_Echelle", "LPBanque.UI", function() if B.P then polices() end end)

function B.Pret()
    if not LPHud then return false end
    if not B.P then polices() end
    return true
end

-- voile + fenêtre animée ; opts.garder() → false = fermer
function B.Ouvrir(w, h, opts)
    opts = opts or {}
    local S = B.S
    local voile = vgui.Create("EditablePanel")
    voile:SetSize(ScrW(), ScrH())
    voile:MakePopup()
    voile.t0 = RealTime()
    voile.Paint = function(self, pw, ph)
        local p = B.Sortie((RealTime() - self.t0) / 0.25) * (self.sortie and math.max(0, 1 - (RealTime() - self.sortie) / 0.15) or 1)
        surface.SetDrawColor(C.Voile[1], C.Voile[2], C.Voile[3], 170 * p)
        surface.DrawRect(0, 0, pw, ph)
    end
    voile.OnMousePressed = function(self) self:Fermer() end
    function voile:Fermer()
        if self.sortie then return end
        self.sortie = RealTime()
        self:SetMouseInputEnabled(false)
        self:SetKeyboardInputEnabled(false)
        if IsValid(self.fenetre) then self.fenetre:AlphaTo(0, 0.12, 0) end
        timer.Simple(0.16, function() if IsValid(self) then self:Remove() end end)
        if opts.fermer then opts.fermer() end
    end
    voile.Think = function(self)
        if self.sortie then return end
        if input.IsKeyDown(KEY_ESCAPE) then
            if gui.IsGameUIVisible() then gui.HideGameUI() end
            self:Fermer()
            return
        end
        if opts.garder and not opts.garder() then self:Fermer() end
    end
    w, h = math.min(w, ScrW() - S(40)), math.min(h, ScrH() - S(40))
    local f = vgui.Create("EditablePanel", voile)
    f:SetSize(w, h)
    local xf, yf = (ScrW() - w) / 2, (ScrH() - h) / 2
    f:SetPos(xf, yf + S(18))
    f:SetAlpha(0)
    f:AlphaTo(255, 0.2, 0)
    f.Think = function(self) self:SetPos(xf, yf + S(18) * (1 - B.Sortie((RealTime() - voile.t0) / 0.32))) end
    f.OnMousePressed = function() end
    voile.fenetre = f
    return voile, f
end

local STYLES = {
    primaire = { C.Or, C.Fond }, succes = { C.Vert, { 11, 26, 16 } }, danger = { { 160, 37, 52 }, C.Texte },
    neutre = { C.Actif, C.Texte }, fantome = { C.Champ, C.Gris },
}
function B.Bouton(parent, texte, style, fn)
    local H = LPHud
    local b = vgui.Create("DButton", parent)
    b:SetText("")
    b.texte, b.style, b.survol, b.actif = texte, style or "neutre", 0, true
    b.Paint = function(self, w, h)
        self.survol = B.Approche(self.survol, (self:IsHovered() and self.actif) and 1 or 0, 14)
        local st = STYLES[self.style] or STYLES.neutre
        local a = self.actif and 255 or 110
        H.Boite(0, 0, w, h, h / 2, H.Melange(st[1], C.Blanc, self.survol * 0.1), a)
        H.Texte(H.Couper(self.texte, B.P.Bouton, w - B.S(12)), B.P.Bouton, w / 2, (h - B.LH.Bouton) / 2, st[2], a, 1)
    end
    b.DoClick = function(self)
        if not self.actif then return end
        surface.PlaySound("ui/buttonclick.wav")
        if fn then fn(self) end
    end
    b.SetActif = function(self, v) self.actif = v and true or false self:SetCursor(self.actif and "hand" or "no") end
    return b
end

function B.Champ(parent, indication)
    local H = LPHud
    local e = vgui.Create("DTextEntry", parent)
    e:SetFont(B.P.Texte)
    e:SetPlaceholderText(indication or "")
    e:SetDrawLanguageID(false)
    e.focus = 0
    e.Paint = function(self, w, h)
        self.focus = B.Approche(self.focus, self:HasFocus() and 1 or 0, 14)
        H.Boite(0, 0, w, h, B.S(10), H.Melange(C.Champ, C.Actif, self.focus))
        if self.focus > 0.01 then H.Boite(0, h - B.S(2), w, B.S(2), 1, C.Or, 255 * self.focus) end
        self:DrawTextEntryText(Color(C.Texte[1], C.Texte[2], C.Texte[3]), Color(49, 67, 97), Color(C.Or[1], C.Or[2], C.Or[3]))
        if self:GetText() == "" and not self:HasFocus() then
            H.Texte(indication or "", B.P.Texte, B.S(12), (h - B.LH.Texte) / 2, C.Doux)
        end
    end
    e:SetTextInset(B.S(12), 0)
    return e
end

function B.Argent(n)
    if LPHud and LPHud.Argent then return LPHud.Argent(n) end
    return tostring(math.floor(n or 0)) .. " €"
end



-- oink.industries
-- lua source: addons/limule/lua/limule/ui/widgets/cl_lang.lua
--[[ Langue du menu (maquettes/limule_lang1.html, choix R3 + P1 + Q1 + F3) :
       UI.OpenLangPopover(ancre, "right" | "below")   bulle avec la liste des langues (P1)
       LimuleUILangButton                             bouton des Préférences qui ouvre la même bulle (Q1)
       UI.DrawLangBadge / UI.LangHint                 étiquette du code sur l'avatar du rail (R3), bulle d'aide
                                                      de la première ouverture (F3), utilisées par cl_menu
     Repère : le code de la langue en texte mono (FR, EN ; L4 de maquettes/limule_lang2.html), jamais de drapeau. ]]--

local UI = Limule.UI
local S = function(v) return UI.S(v) end

local NATIVE = { fr = "Français", en = "English", de = "Deutsch", es = "Español", it = "Italiano", pt = "Português",
                 pl = "Polski", tr = "Türkçe", ru = "Русский", nl = "Nederlands" }

-- La bulle d'aide n'apparaît qu'une fois par joueur (retenu sur son PC).
local Prefs = Limule.Prefs
Prefs.Migrate("lang_hint", "limule_lang_hint", "bool")

function UI.LangName(code)
    return NATIVE[code] or string.upper(tostring(code))
end

-- Choix du joueur : "" = automatique (langue du jeu).
function UI.LangChoice()
    return tostring(Prefs.Get("lang", ""))
end

-- Code affiché : celui de la langue en cours, même en automatique.
function UI.LangCode()
    return string.upper(Limule.I18n.Current())
end

-- Automatique, puis les langues dans lesquelles la lib elle-même est traduite.
function UI.Languages()
    local game = GetConVar("gmod_language")
    local gameCode = game and string.lower(game:GetString()) or "en"
    local out = { { value = "", code = "AUTO", name = UI.T("lang.auto"),
                    sub = UI.T("lang.auto_sub", { name = UI.LangName(gameCode ~= "" and gameCode or "en") }) } }
    local exp = Limule.I18n.Experimental or {}
    for _, code in ipairs(Limule.I18n.Available()) do
        local strings = Limule.I18n.Strings[code]
        -- Langue en test : seulement avec les fonctions expérimentales, et dite « en test ».
        local shown = not exp[code] or (UI.Experimental and UI.Experimental())
        if strings and strings["limule.ui.title"] and shown then
            out[#out + 1] = { value = code, code = string.upper(code), name = UI.LangName(code),
                              sub = exp[code] and UI.T("lang.experimental") or nil }
        end
    end
    return out
end

-- Fonctions expérimentales coupées alors qu'une langue en test est choisie : retour en automatique.
Prefs.OnChange("experimental", "Limule.UI.LangExperimental", function(new)
    if new == true then return end
    if (Limule.I18n.Experimental or {})[UI.LangChoice()] then Prefs.Set("lang", "") end
end)

function UI.SetLang(value)
    UI.LangHintDone()
    Prefs.Set("lang", value or "")
end

-- Code en majuscules mono centré sur cy. Pas UI.TextMid : son décalage vers le haut (réglé pour Manrope)
-- remontait les majuscules de JetBrains Mono, déjà centrées dans leur hauteur de ligne.
function UI.CodeMid(text, font, x, cy, col, ax)
    return draw.SimpleText(text, font, x, math.Round(cy - UI.LineH(font) / 2), col, ax or TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
end

-- Code en texte mono dans une colonne fixe (L4 de maquettes/limule_lang2.html). Renvoie la largeur de la colonne.
function UI.CodeCol(text, x, cy, col)
    local font = UI.Font(12, 500, { mono = true })
    UI.CodeMid(text, font, math.Round(x), math.Round(cy), col)
    return math.max(S(34), UI.TextW("AUTO", font) + S(8))
end

-- === Bulle (P1) =================================================================

local function overlayRoot(pnl)
    local p = pnl
    while IsValid(p) do
        if p.limuleRoot then return p end
        p = p:GetParent()
    end
end

local function langRow(parent, lang, close)
    local C = UI.Colors
    local b = vgui.Create("DButton", parent)
    b:SetText("")
    b:Dock(TOP)
    b:SetTall(S(40))
    b.Paint = function(s, w, h)
        local on = lang.value == UI.LangChoice()
        local hov = UI.Anim(s, "h", s:IsHovered() and 1 or 0, 20)
        if hov > 0 then UI.Box(0, 0, w, h, UI.Alpha(C.Surface3, 255 * hov)) end
        -- Gris, plus clair au survol, blanc pour la langue choisie.
        local col = on and C.Text or UI.LerpColor(UI.PC(s, "pc"), hov, C.Text3, C.Text2)
        local x = S(10) + UI.CodeCol(lang.code, S(10), h / 2, col) + S(4)
        local maxW = w - x - S(34)
        if lang.sub then
            local nf, sf = UI.Font(13, 600), UI.Font(11, 500)
            local top = math.Round(h / 2 - (UI.LineH(nf) + UI.LineH(sf)) / 2)
            UI.DrawFit(s, lang.name, nf, x, top, maxW, C.Text)
            UI.DrawFit(s, lang.sub, sf, x, top + UI.LineH(nf), maxW, C.Text3)
        else
            UI.DrawFit(s, lang.name, UI.Font(13, 600), x, h / 2, maxW, C.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        if on then UI.DrawIcon("check", w - S(18), h / 2, 15, C.Text, "bold") end
        return true
    end
    b.DoClick = function()
        b.picked = true
        close(true)
        if lang.value ~= UI.LangChoice() then UI.SetLang(lang.value) end
    end
    return b
end

--[[ anchor : le panneau d'où part la bulle. side = "right" : à droite, bas alignés (l'avatar du rail) ;
     "below" : dessous, bords droits alignés (bouton des Préférences). onClose() quand elle se ferme. ]]--
function UI.OpenLangPopover(anchor, side, onClose)
    local C = UI.Colors
    local root = overlayRoot(anchor)
    local langs = UI.Languages()
    local pad, headH, sepH = S(4), S(30), S(9)
    local w = S(270)
    local h = headH + #langs * S(40) + (#langs > 1 and sepH or 0) + pad * 2

    local catcher = vgui.Create("Panel", root)
    if root then catcher:SetSize(root:GetSize()) else catcher:SetSize(ScrW(), ScrH()) catcher:MakePopup() end
    catcher:SetMouseInputEnabled(true)

    local pop = vgui.Create("EditablePanel", catcher)
    local ox, oy = 0, 0
    if root then ox, oy = root:LocalToScreen(0, 0) end
    local x, y
    if side == "below" then
        local sx, sy = anchor:LocalToScreen(anchor:GetWide(), anchor:GetTall() + S(6))
        x, y = sx - ox - w, sy - oy
    else
        local sx, sy = anchor:LocalToScreen(anchor:GetWide() + S(12), anchor:GetTall())
        x, y = sx - ox, sy - oy - h
    end
    local maxW, maxH = root and root:GetWide() or ScrW(), root and root:GetTall() or ScrH()
    if y + h > maxH - S(8) then y = maxH - S(8) - h end
    pop:SetPos(math.Clamp(x, S(8), maxW - w - S(8)), math.max(y, S(8)))
    pop:SetSize(w, h)
    pop:DockPadding(pad, headH, pad, pad)
    pop.side = side
    UI.Play(pop, "open", 0.16)

    function pop:Close(picked)
        if self.closing then return end
        if not picked then UI.Sound("dropdown_close") end
        self.closing = true
        UI.Play(self, "close", 0.12)
        timer.Simple(0.12, function() if IsValid(catcher) then catcher:Remove() end end)
    end
    catcher.OnMousePressed = function() pop:Close() end
    catcher.OnRemove = function() if onClose then onClose() end end

    local baseX, baseY = pop:GetPos()
    function pop:Think()
        local t = self.closing and (1 - UI.Progress(self, "close")) or UI.Progress(self, "open")
        self:SetAlpha(255 * t)
        -- Glisse de quelques pixels depuis l'ancre.
        local off = math.Round((1 - t) * S(8))
        if self.side == "below" then self:SetPos(baseX, baseY - off) else self:SetPos(baseX - off, baseY) end
    end
    function pop:Paint(pw, ph)
        UI.Box(0, 0, pw, ph, C.Surface2, C.Line2)
        draw.SimpleText(Limule.String.Upper(UI.T("lang.title")), UI.Font(11, 700), S(14), S(17), C.Text3,
            TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    local close = function(picked) pop:Close(picked) end
    UI.Sound("dropdown_open")
    for i, lang in ipairs(langs) do
        langRow(pop, lang, close)
        -- Automatique à part, puis les langues.
        if i == 1 and #langs > 1 then
            local sep = vgui.Create("Panel", pop)
            sep:Dock(TOP)
            sep:SetTall(sepH)
            sep.Paint = function(_, sw, sh) UI.Rect(S(4), math.floor(sh / 2), sw - S(8), 1, C.Line) end
        end
    end
    return pop
end

-- === Bouton des Préférences (Q1) =================================================

local LANGBTN = {}

function LANGBTN:Init()
    self:SetText("")
    self:SetSize(S(200), S(34))
end

function LANGBTN:Paint(w, h)
    local C = UI.Colors
    local open = IsValid(self.pop) and not self.pop.closing
    local hov = UI.Anim(self, "h", (self:IsHovered() or open) and 1 or 0, 18)
    UI.Box(0, 0, w, h, C.Surface2, UI.LerpColor(UI.PC(self, "b"), hov, C.Line, open and C.Accent or C.Line2))
    local choice = UI.LangChoice()
    local code = choice == "" and "AUTO" or string.upper(choice)
    local cw = UI.CodeCol(code, S(10), h / 2, C.Text)
    local name = choice == "" and UI.T("lang.auto") or UI.LangName(choice)
    UI.TextMidFit(self, name, UI.Font(13, 600), S(10) + cw, h / 2, w - cw - S(46), C.Text)
    local rot = UI.Anim(self, "rot", open and 1 or 0, 16)
    UI.DrawIcon(rot > 0.5 and "caret-up" or "caret-down", w - S(16), h / 2, 14, C.Text3)
    return true
end

function LANGBTN:DoClick()
    if IsValid(self.pop) then return self.pop:Close() end
    self.pop = UI.OpenLangPopover(self, "below", function() self.pop = nil end)
end

function LANGBTN:OnRemove()
    if IsValid(self.pop) then self.pop:Close(true) end
end

vgui.Register("LimuleUILangButton", LANGBTN, "DButton")

-- === Pastille de l'avatar (R3) ====================================================

--[[ Dessine la pastille du code en bas à droite de l'avatar ; state : "rest", "hover" ou "open".
     Le panneau a une marge pour le contour. ]]--
function UI.DrawLangBadge(pnl, cx, cy, state)
    local C = UI.Colors
    local code = UI.LangCode()
    local font = UI.Font(9, 500, { mono = true })
    surface.SetFont(font)
    local tw, th = surface.GetTextSize(code)
    -- Tailles paires et positions entières : les bouts ronds tombent sur des pixels entiers (sinon flous).
    local function even(v) return math.max(2, math.Round(v / 2) * 2) end
    local bh = even(S(16))
    local bw = even(math.max(S(22), tw + S(8)))
    local ring = even(S(2)) / 2
    local x, y = math.Round(cx - bw / 2), math.Round(cy - bh / 2)
    -- Pastille ronde grise, détachée de l'avatar par un contour couleur du rail. Pas d'anneau clair pendant la
    -- bulle d'aide : il alourdissait la pastille (la flèche suffit).
    local hov = UI.Anim(pnl, "badge", state == "hover" and 1 or 0, 18)
    local fill = state == "open" and C.Line2 or UI.LerpColor(UI.PC(pnl, "bf"), hov, C.Surface3, C.Line2)
    UI.Pill(x - ring * 2, y - ring * 2, bw + ring * 4, bh + ring * 4, C.Surface1)
    UI.Pill(x, y, bw, bh, fill)
    -- Centrage sur la largeur et la hauteur mesurées, arrondi au pixel.
    draw.SimpleText(code, font, x + math.floor((bw - tw) / 2 + 0.5), y + math.floor((bh - th) / 2 + 0.5), C.Text)
end

-- === Bulle d'aide de la première ouverture (F3) ====================================

function UI.LangHintWanted()
    return Prefs.Get("lang_hint", false) ~= true
end

-- Vue, comprise ou langue choisie : plus jamais.
function UI.LangHintDone()
    if Prefs.Get("lang_hint", false) == true then return end
    Prefs.Set("lang_hint", true)
    if IsValid(UI.LangHintPanel) then UI.LangHintPanel:Dismiss() end
end

--[[ parent : la fenêtre du menu ; ax : le bord droit du rail, ay : la hauteur de la pastille, dans parent.
     Bulle posée juste à droite du rail, flèche vers la pastille, ombre comme la fenêtre du menu. ]]--
function UI.LangHint(parent, ax, ay)
    if IsValid(UI.LangHintPanel) then UI.LangHintPanel:Remove() end
    local C = UI.Colors
    local pad, w = S(16), S(290)
    local titleF, descF = UI.Font(14, 700), UI.Font(12, 500)
    local desc = UI.Wrap(UI.T("lang.hint_desc"), descF, w - pad * 2)
    local lineD = UI.LineH(descF) + S(3)
    local chipH = S(30)
    local h = pad + UI.LineH(titleF) + S(6) + #desc * lineD + S(14) + chipH + pad
    local arrow = S(8)
    local border = C.Line2

    local tip = vgui.Create("Panel", parent)
    UI.LangHintPanel = tip
    tip:SetSize(w, h)
    -- La flèche tombe à hauteur de la pastille, sans descendre sous le coin arrondi du bas.
    local tx = ax + S(10) + arrow
    local ty = math.Round(math.min(ay - h + S(28), parent:GetTall() - h - S(4)))
    tip.arrowY = math.Clamp(ay - ty, S(12), h - S(10))
    tip:SetPos(tx, ty)
    UI.Play(tip, "open", 0.3, 0.45)
    timer.Simple(0.45, function() if IsValid(tip) and not tip.closing then UI.Sound("hint") end end)

    function tip:Dismiss()
        if self.closing then return end
        self.closing = true
        UI.Play(self, "close", 0.14)
        timer.Simple(0.14, function() if IsValid(self) then self:Remove() end end)
    end
    function tip:Think()
        local t = self.closing and (1 - UI.Progress(self, "close")) or UI.Progress(self, "open")
        self:SetAlpha(255 * t)
        self:SetPos(tx + math.Round((1 - t) * S(10)), ty)
    end
    function tip:Paint(pw, ph)
        local was = DisableClipping(true)
        -- Ombre douce.
        for i = 1, 5 do
            local g = S(i * 3)
            UI.RoundRect(-g, -g + S(6), pw + g * 2, ph + g * 2, UI.R() + g, UI.Alpha(color_black, 16 - i * 3))
        end
        --[[ Flèche : un carré tourné de 45°, à cheval sur le bord gauche (surface.DrawPoly ne s'affichait pas).
             Le carré du bord passe sous la boîte, celui du fond par-dessus : il efface le trait à la jonction. ]]--
        local ay2, d = self.arrowY, math.Round(arrow * 1.414)
        draw.NoTexture()
        surface.SetDrawColor(border.r, border.g, border.b, 255)
        surface.DrawTexturedRectRotated(0, ay2, d + S(2), d + S(2), 45)
        UI.Box(0, 0, pw, ph, C.Surface2, border)
        draw.NoTexture()
        surface.SetDrawColor(C.Surface2.r, C.Surface2.g, C.Surface2.b, 255)
        surface.DrawTexturedRectRotated(1, ay2, d, d, 45)
        DisableClipping(was)

        local y = pad
        draw.SimpleText(UI.T("lang.hint_title"), titleF, pad, y, C.Text)
        y = y + UI.LineH(titleF) + S(6)
        for _, l in ipairs(desc) do
            draw.SimpleText(l, descF, pad, y, C.Text2)
            y = y + lineD
        end
    end

    -- Pastilles : les autres langues, puis « Compris » à droite.
    local row = vgui.Create("Panel", tip)
    row:SetPos(pad, h - pad - chipH)
    row:SetSize(w - pad * 2, chipH)
    local codeFont, labelFont = UI.Font(10, 500, { mono = true }), UI.Font(12, 700)
    local function chip(label, code, primary, click)
        local b = vgui.Create("DButton", row)
        b:SetText("")
        local codeW = code and (UI.TextW(code, codeFont) + S(7)) or 0
        b:SetSize(UI.TextW(label, labelFont) + codeW + S(24), chipH)
        b.Paint = function(s, bw, bh)
            local hov = UI.Anim(s, "h", s:IsHovered() and 1 or 0, 20)
            local fill = primary and UI.LerpColor(UI.PC(s, "f"), hov, C.Accent, C.AccentHover)
                or UI.LerpColor(UI.PC(s, "f"), hov, C.Surface3, C.Line2)
            UI.Pill(0, 0, bw, bh, fill)
            local x = S(12)
            if code then
                UI.CodeMid(code, codeFont, x, bh / 2, primary and C.OnAccent or C.Text3)
                x = x + codeW
            end
            UI.TextMid(label, labelFont, x, bh / 2, primary and C.OnAccent or C.Text)
            return true
        end
        b.DoClick = click
        return b
    end
    local x = 0
    local current = Limule.I18n.Current()
    for _, lang in ipairs(UI.Languages()) do
        if lang.value ~= "" and lang.value ~= current and x < S(150) then
            local b = chip(lang.name, lang.code, false, function() UI.SetLang(lang.value) end)
            b:SetPos(x, 0)
            x = x + b:GetWide() + S(6)
        end
    end
    local ok = chip(UI.T("lang.hint_ok"), nil, true, function() UI.LangHintDone() end)
    ok:SetPos(row:GetWide() - ok:GetWide(), 0)
    return tip
end


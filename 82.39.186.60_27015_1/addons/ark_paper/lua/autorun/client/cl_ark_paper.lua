-- oink.industries
-- lua source: addons/ark_paper/lua/autorun/client/cl_ark_paper.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2028 Arkaïa
-- Hébergé par arkaia-community.com
-- Tous droits réservés. Toute reproduction, distribution ou
-- modification de ce code est strictement interdite sans une
-- autorisation par Slayn écrite préalable.
-- ───────────────────────────────────────────────────────────────

if not CLIENT then return end

ARK_PAPER = ARK_PAPER or {}
ARK_PAPER.Material = ARK_PAPER.Material or "ark_paper/paper.png"
ARK_PAPER.Sound    = ARK_PAPER.Sound    or "ark_paper.wav"
ARK_PAPER.UseRange = ARK_PAPER.UseRange or 130
ARK_PAPER.MaxLen   = ARK_PAPER.MaxLen   or 4000

local PAPER_MAT = Material(ARK_PAPER.Material, "smooth")

-- Ratio largeur/hauteur de la feuille affichée (image 1190 x 1005)
local PAPER_RATIO = 1190 / 1005
-- Marges internes (fraction de la feuille) où le texte est écrit
local MARGIN_X = 0.15
local MARGIN_Y = 0.30   -- haut de la zone d'écriture (texte descendu)
local MARGIN_BOTTOM = 0.12  -- bas de la zone d'écriture (au-delà -> page suivante)
local TEXT_ANGLE = -7   -- inclinaison du texte (deg) pour suivre la page penchée

-- Police manuscrite "Alex Brush" (à installer côté client)
surface.CreateFont("ArkPaper_Text", {
    font = "Alex Brush", size = 48, weight = 500, antialias = true, extended = true,
})
surface.CreateFont("ArkPaper_Hint", {
    font = "Roboto", size = 20, weight = 600, antialias = true,
})

-- Translittération : accents -> lettres de base (la police Alex Brush
-- gère mal certains accents -> losanges). On enlève donc les accents
-- pour un rendu 100% fiable. (Clés = caractères précomposés UTF-8.)
local TRANSLIT = {
    ["à"]="a",["á"]="a",["â"]="a",["ã"]="a",["ä"]="a",
    ["è"]="e",["é"]="e",["ê"]="e",["ë"]="e",
    ["ì"]="i",["í"]="i",["î"]="i",["ï"]="i",
    ["ò"]="o",["ó"]="o",["ô"]="o",["õ"]="o",["ö"]="o",
    ["ù"]="u",["ú"]="u",["û"]="u",["ü"]="u",
    ["ç"]="c",["ñ"]="n",["ÿ"]="y",["œ"]="oe",["æ"]="ae",
    ["À"]="A",["Â"]="A",["Ä"]="A",["É"]="E",["È"]="E",["Ê"]="E",["Ë"]="E",
    ["Î"]="I",["Ï"]="I",["Ô"]="O",["Ö"]="O",["Û"]="U",["Ü"]="U",["Ç"]="C",["Œ"]="OE",
}

-- Itère les caractères UTF-8 d'une chaîne (évite de couper un caractère
-- accentué en plein milieu, ce qui produirait un glyphe "losange").
local function UTF8Chars(s)
    if utf8 and utf8.codes then
        local out = {}
        local ok = pcall(function()
            for _, cp in utf8.codes(s) do out[#out + 1] = utf8.char(cp) end
        end)
        if ok then return out end
    end
    -- fallback : octet par octet
    local out = {}
    for i = 1, #s do out[#out + 1] = s:sub(i, i) end
    return out
end

-- ── Word-wrap (gère aussi les mots trop longs sans espace) ───────
local function WrapText(text, font, maxW)
    surface.SetFont(font)
    local lines = {}

    text = tostring(text or "")

    -- 1) Accents DÉCOMPOSÉS (NFD) : on retire la marque combinante,
    --    la lettre de base reste (é -> e). U+0300..U+036F = 0xCC/0xCD xx.
    text = text:gsub("\204[\128-\191]", "")
    text = text:gsub("\205[\128-\175]", "")

    -- 2) Accents PRÉCOMPOSÉS (NFC) -> lettre de base (translittération).
    for k, v in pairs(TRANSLIT) do
        text = text:gsub(k, v)
    end

    -- 3) Espaces "exotiques" (insécables, fines, tab) -> espace normal,
    --    sinon string.Explode(" ") ne coupe pas (mot géant).
    text = text:gsub("\194\160", " ")       -- U+00A0 espace insécable
    text = text:gsub("\226\128\175", " ")   -- U+202F espace fine insécable
    text = text:gsub("\226\128\137", " ")   -- U+2009 espace fine
    text = text:gsub("\t", " ")
    text = text:gsub("\r", "")
    -- 4) Retire tout octet de contrôle restant (dont \0) qui casserait l'affichage
    text = text:gsub("[%z\1-\8\11\12\14-\31]", "")

    -- Découpe un mot plus large que la ligne, en respectant l'UTF-8.
    local function breakLongWord(word)
        local cur = ""
        for _, ch in ipairs(UTF8Chars(word)) do
            local test = cur .. ch
            if surface.GetTextSize(test) > maxW and cur ~= "" then
                lines[#lines + 1] = cur
                cur = ch
            else
                cur = test
            end
        end
        return cur
    end

    for _, paragraph in ipairs(string.Explode("\n", text)) do
        if paragraph == "" then
            lines[#lines + 1] = ""
        else
            local cur = ""
            for _, word in ipairs(string.Explode(" ", paragraph)) do
                if surface.GetTextSize(word) > maxW then
                    -- mot seul trop long -> on le coupe
                    if cur ~= "" then lines[#lines + 1] = cur end
                    cur = breakLongWord(word)
                else
                    local test = (cur == "") and word or (cur .. " " .. word)
                    if surface.GetTextSize(test) > maxW and cur ~= "" then
                        lines[#lines + 1] = cur
                        cur = word
                    else
                        cur = test
                    end
                end
            end
            lines[#lines + 1] = cur
        end
    end
    return lines
end

-- ── UI de lecture ───────────────────────────────────────────────
local reading

local function OpenPaperUI(text)
    if ARK_MENU and ARK_MENU.Locked and ARK_MENU:IsAnyOpen() then return end
    if IsValid(reading) then reading:Remove() end

    surface.PlaySound(ARK_PAPER.Sound)

    local f = vgui.Create("DFrame")
    f:SetSize(ScrW(), ScrH())
    f:SetPos(0, 0)
    f:SetTitle("")
    f:ShowCloseButton(false)
    f:SetDraggable(false)
    f:MakePopup()
    f.Start = SysTime()
    f.Closing = false
    f.Text = text or ""
    f.Page = 1
    f.TotalPages = 1

    local function StartClose()
        if f.Closing then return end
        f.Closing = true
        f.CloseStart = SysTime()
    end
    f.DoArkClose = StartClose
    f.Close = StartClose
    if ARK_MENU and not ARK_MENU:Set(f) then f:Remove(); return end

    f.ChangePage = function(self, d)
        self.Page = math.Clamp((self.Page or 1) + d, 1, self.TotalPages or 1)
    end

    f.Paint = function(self, w, h)
        local t = SysTime() - self.Start

        -- Fade noir d'entrée (0.5s)
        local blackIn = math.Clamp(t / 0.5, 0, 1)
        local alphaMul = 1

        if self.Closing then
            -- fondu de sortie (0.35s)
            local ct = SysTime() - self.CloseStart
            alphaMul = 1 - math.Clamp(ct / 0.35, 0, 1)
            if ct >= 0.35 then self:Remove(); return end
        end

        surface.SetDrawColor(0, 0, 0, 235 * blackIn * alphaMul)
        surface.DrawRect(0, 0, w, h)

        -- Apparition de la feuille (après 0.3s)
        local pa = math.Clamp((t - 0.3) / 0.5, 0, 1) * 255 * alphaMul
        if pa <= 1 then return end

        local ph = h * 0.82
        local pw = ph * PAPER_RATIO
        if pw > w * 0.6 then pw = w * 0.6 ; ph = pw / PAPER_RATIO end
        local px = w / 2 - pw / 2
        local py = h / 2 - ph / 2

        -- Feuille
        if PAPER_MAT and not PAPER_MAT:IsError() then
            surface.SetMaterial(PAPER_MAT)
            surface.SetDrawColor(255, 255, 255, pa)
            surface.DrawTexturedRect(px, py, pw, ph)
        else
            draw.RoundedBox(6, px, py, pw, ph, Color(240, 234, 214, pa))
        end

        -- Texte sur la feuille
        local areaX = px + pw * MARGIN_X
        local areaY = py + ph * MARGIN_Y
        local areaW = pw * (1 - MARGIN_X * 2)
        local areaH = ph * (1 - MARGIN_Y - MARGIN_BOTTOM)

        local lines = self.WrappedFor == areaW and self.Wrapped or nil
        if not lines then
            lines = WrapText(self.Text or "", "ArkPaper_Text", areaW)
            self.Wrapped = lines
            self.WrappedFor = areaW
        end

        surface.SetFont("ArkPaper_Text")
        local _, lineH = surface.GetTextSize("Ay")
        lineH = lineH + 14   -- interligne aéré (et pagination plus nette)
        local txtCol     = Color(20, 14, 8, pa)            -- encre sombre
        local outlineCol = Color(245, 238, 220, pa * 0.85) -- contour clair (lisible partout)

        -- Découpage en pages (selon ce qui tient dans la zone d'écriture)
        local linesPerPage = math.max(1, math.floor(areaH / lineH))
        local totalPages   = math.max(1, math.ceil(#lines / linesPerPage))
        self.TotalPages    = totalPages
        local page         = math.Clamp(self.Page or 1, 1, totalPages)
        self.Page          = page
        local startIdx     = (page - 1) * linesPerPage + 1
        local endIdx       = math.min(#lines, startIdx + linesPerPage - 1)

        -- Incline TOUT le bloc de texte autour de son point d'ancrage,
        -- pour suivre la page penchée.
        local m = Matrix()
        m:Translate(Vector(areaX, areaY, 0))
        m:Rotate(Angle(0, TEXT_ANGLE, 0))
        m:Translate(Vector(-areaX, -areaY, 0))
        cam.PushModelMatrix(m, true)

        local ty = areaY
        for i = startIdx, endIdx do
            local line = lines[i]
            if line ~= "" then
                draw.SimpleTextOutlined(line, "ArkPaper_Text", areaX, ty, txtCol,
                    TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, 2, outlineCol)
            end
            ty = ty + lineH
        end

        cam.PopModelMatrix()

        -- Indicateur de page + contrôles
        local hint
        if totalPages > 1 then
            hint = string.format("Page %d/%d   —   molette / ◄ ►   |   clic : suivant   |   [E] fermer", page, totalPages)
        else
            hint = "[E] / [Échap] pour fermer"
        end
        draw.SimpleText(hint, "ArkPaper_Hint", w / 2, h - 38,
            Color(235, 225, 200, 200 * alphaMul), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    -- petit délai avant d'autoriser la fermeture (E est souvent encore
    -- enfoncé au moment où l'UI s'ouvre)
    local function CanClose() return (SysTime() - f.Start) > 0.4 end

    -- Clic gauche : page suivante ; sur la dernière page -> ferme.
    f.OnMousePressed = function(self)
        if not CanClose() then return end
        if (self.Page or 1) < (self.TotalPages or 1) then
            self:ChangePage(1)
        else
            StartClose()
        end
    end

    -- Molette : changer de page.
    f.OnMouseWheeled = function(self, delta)
        if delta > 0 then self:ChangePage(-1) else self:ChangePage(1) end
        return true
    end

    f.OnKeyCodePressed = function(self, key)
        if not CanClose() then return end
        if key == KEY_LEFT or key == KEY_UP then self:ChangePage(-1) return end
        if key == KEY_RIGHT or key == KEY_DOWN or key == KEY_SPACE then self:ChangePage(1) return end
        if key == KEY_E or key == KEY_ESCAPE then StartClose() end
    end

    reading = f
end

net.Receive("ArkPaper_Open", function()
    OpenPaperUI(net.ReadString())
end)

-- ESC ferme la page au lieu d'ouvrir le menu jeu.
hook.Add("OnPauseMenuShow", "ArkPaper_BlockEscMenu", function()
    if not ARK_MENU and IsValid(reading) then
        if reading.DoArkClose then reading.DoArkClose() end
        return false
    end
end)

-- ── Prompt "[E] Lire" au-dessus de CHAQUE note (toujours visible) ─
-- Affiché même sans viser la note, pour la repérer facilement.
local FIND_DIST  = 1600
local FIND_DIST2 = FIND_DIST * FIND_DIST
local notes = setmetatable({}, {__mode = "k"})
local function TrackNote(ent)
    if IsValid(ent) and ent:GetClass() == "ark_paper_note" then notes[ent] = true end
end
for _, ent in ipairs(ents.FindByClass("ark_paper_note")) do TrackNote(ent) end
hook.Add("OnEntityCreated", "ArkPaper_TrackNote", TrackNote)
hook.Add("NetworkEntityCreated", "ArkPaper_TrackNote", TrackNote)
hook.Add("EntityRemoved", "ArkPaper_ForgetNote", function(ent) notes[ent] = nil end)
local hintColor, hintOutline = Color(255, 240, 200), Color(0, 0, 0, 230)
local haloColor = Color(255, 226, 150)

-- (19/12/2026) Rien a faire sans note : on sort avant EyePos (un Vector neuf par image). Et la hauteur du
-- message s'ajoute sur la copie que rend GetPos, par un vecteur reutilise : meme addition en flottant qu'avant,
-- deux Vector de moins par note et par image.
local HAUTEUR = Vector(0, 0, 0)
hook.Add("HUDPaint", "ArkPaper_UsePrompt", function()
    if next(notes) == nil then return end
    if IsValid(reading) then return end
    local eyePos = EyePos()

    for e in pairs(notes) do
        if not IsValid(e) then continue end
        local pos = e:GetPos()
        HAUTEUR.z = (e:OBBMaxs().z) + 8
        pos:Add(HAUTEUR)
        if eyePos:DistToSqr(pos) > FIND_DIST2 then continue end
        local scr = pos:ToScreen()
        if not scr.visible then continue end

        draw.SimpleTextOutlined("[E] Lire", "ArkPaper_Hint", scr.x, scr.y,
            hintColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, hintOutline)
    end
end)

-- ── Halo léger sur les notes (repérage) ──────────────────────────
hook.Add("PreDrawHalos", "ArkPaper_Halo", function()
    if not next(notes) then return end
    local eyePos = EyePos()
    local list = {}
    for e in pairs(notes) do
        if IsValid(e) and eyePos:DistToSqr(e:GetPos()) <= FIND_DIST2 then
            list[#list + 1] = e
        end
    end
    if #list > 0 then
        halo.Add(list, haloColor, 2, 2, 2, true, false)
    end
end)

-- ── UI de création (superadmin) ─────────────────────────────────
local function OpenCreator()
    if not IsValid(LocalPlayer()) or not LocalPlayer():IsSuperAdmin() then return end
    if ARK_MENU and ARK_MENU.Locked and ARK_MENU:IsAnyOpen() then return end

    local f = vgui.Create("DFrame")
    f:SetSize(math.min(560,ScrW()-32), math.min(420,ScrH()-32))
    f:Center()
    f:SetTitle("Créer une note — visez la surface où la poser")
    f:MakePopup()
    if ARK_MENU and not ARK_MENU:Set(f) then f:Remove(); return end

    local info = vgui.Create("DLabel", f)
    info:Dock(TOP)
    info:DockMargin(8, 4, 8, 4)
    info:SetText("Tapez le texte de la note. À la validation, elle est posée là où vous regardez.")
    info:SetWrap(true)
    info:SetAutoStretchVertical(true)
    info:SetTextColor(Color(220, 220, 220))

    local entry = vgui.Create("DTextEntry", f)
    entry:Dock(FILL)
    entry:DockMargin(8, 4, 8, 4)
    entry:SetMultiline(true)
    entry:SetPlaceholderText("Écrivez votre note ici...")

    local btn = vgui.Create("DButton", f)
    btn:Dock(BOTTOM)
    btn:DockMargin(8, 4, 8, 8)
    btn:SetTall(36)
    btn:SetText("Poser la note (vous devez viser une surface)")
    btn.DoClick = function()
        local txt = entry:GetValue() or ""
        if txt == "" then
            chat.AddText(Color(255, 120, 120), "[Paper] Texte vide.")
            return
        end
        net.Start("ArkPaper_Create")
            net.WriteString(string.sub(txt, 1, ARK_PAPER.MaxLen or 4000))
        net.SendToServer()
        f:Close()
    end
end

net.Receive("ArkPaper_OpenCreator", OpenCreator)

-- Concommand client : ouvre directement l'UI (pas d'aller-retour serveur)
concommand.Add("ark_paper_create", function()
    if LocalPlayer():IsSuperAdmin() then OpenCreator() end
end)

print("[ARK Paper] Module client chargé. (Superadmin : ark_paper_create)")


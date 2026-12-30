-- oink.industries
-- lua source: addons/ark_craft/lua/ark_craft/ui/metiers/ark_met_ui.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- ============================================================================
--  LE CHOIX DU MÉTIER
--
--  Il s'ouvre devant un poste de travail, la première fois qu'un personnage s'y
--  présente sans métier. Trois cartes, un choix, et c'est définitif.
--
--  CE QUI A CHANGÉ SOUS L'ÉCRAN. Le prototype écrivait le choix dans un fichier
--  texte du dossier `data` du joueur — éditable au bloc-notes, et que personne
--  ne relisait jamais. Le métier est maintenant une colonne du personnage, en
--  base : le serveur la lit au chargement, l'écrit une fois, et refuse toute
--  fabrication faite hors de son métier.
--
--  L'écran, lui, ne décide rien : il montre les trois voies et envoie celle
--  qu'on a désignée. Le serveur revérifie qu'on est bien devant le poste et
--  qu'on n'a pas déjà choisi.
-- ============================================================================

-- Couleurs fixes des Paint, creees une fois au chargement au lieu d'un Color() neuf a chaque image
-- (09/12/2026, FPS ; outil hisser_couleurs.py du labo fps_menus).
local _CP = { Color(240, 236, 224) }

ArkMetiers = ArkMetiers or {}

local CARDS = {
    { key = "Artisanat", banner = "ark_metiers/ark_met_am_banner_artisan.png", mentor = "Tenten",
      desc = "Assemble les composants et façonne bijoux et équipement.",
      tags = { "Composants", "Anneaux", "Colliers" }, accent = Color(240, 168, 40),
      poste = "atelier", x = 0.2275 },
    { key = "Forgerons", banner = "ark_metiers/ark_met_am_banner_forgeron.png", mentor = "Mifune",
      desc = "Travaille les alliages, forge les katanas et renforce les armures.",
      tags = { "Alliages", "Katanas", "Armures" }, accent = Color(229, 80, 42),
      poste = "forge", x = 0.4275 },
    { key = "Alchimiste", banner = "ark_metiers/ark_met_am_banner_alchimiste.png", mentor = "Sakura",
      desc = "Compose potions, poisons et catalyseurs rares.",
      tags = { "Potions", "Poisons", "Catalyseurs" }, accent = Color(34, 199, 199),
      poste = "alchimie", x = 0.6275 },
}
local CARD_W, CARD_H, CARD_TOP = 0.145, 0.68, 0.15

-- ---------------- Helpers ----------------
-- PAS DE `mips` SUR UNE ICONE D'INTERFACE.
--
-- Il a ete ajoute ici le jour ou les icones sont apparues « pixelisees ». Il a
-- reglé ce symptome-la et en a cree un pire : `mips` fait generer des niveaux
-- reduits, et le rendu en choisit un des que l'image est dessinee plus petite
-- que sa taille native — ce qui est TOUJOURS le cas dans une interface. Une
-- icone de 256 px affichee dans une case de 48 est alors tiree d'un niveau de
-- 64 px, puis reagrandie : c'est exactement le flou constate.
--
-- `smooth` seul filtre la reduction sans passer par un niveau intermediaire :
-- l'icone reste nette. C'est le reglage des interfaces, `mips` est celui des
-- surfaces du monde qu'on voit de loin.
local matCache = {}
local function M(p) if not matCache[p] then matCache[p] = Material(p, "smooth noclamp") end return matCache[p] end
local function drawMat(p, x, y, w, h, col)
    local m = M(p); if m:IsError() then return end
    surface.SetMaterial(m); surface.SetDrawColor(col or color_white); surface.DrawTexturedRect(x, y, w, h)
end
local SX, SY, SW, SH = 0, 0, 1, 1
local function X(f) return SX + f * SW end
local function Y(f) return SY + f * SH end
local function W(f) return f * SW end
local function H(f) return f * SH end
local function PX(v) return v * SW / 1920 end
local FONT_LUT = {}
for _, _s in ipairs({ 15, 16, 17, 20, 22, 24, 32, 38, 40, 52 }) do FONT_LUT[_s] = "ArkMetiers_" .. _s end
local function F(s) return FONT_LUT[s] or ArkMetiers.Font(s) end

--- La police des TITRES : Chinese Rocks, celle de la charte du serveur.
---
--- JANSINA porte le texte courant, pas les titres : ses capitales sont
--- decoratives et se lisent mal en grand. Les titres passent donc en Chinese
--- Rocks, et EN CAPITALES — c'est ainsi que les bandeaux sont ecrits partout
--- ailleurs sur ce serveur.
local function T(s) return ArkMetiers.Titre(s) end

--- En capitales, accents compris.
---
--- `string.upper` ne touche pas aux caracteres accentues en Lua : « Métiers »
--- deviendrait « MéTIERS ». On traite donc les accents francais a la main.
local ACCENTS = {
    ["à"] = "À", ["â"] = "Â", ["ä"] = "Ä", ["é"] = "É", ["è"] = "È",
    ["ê"] = "Ê", ["ë"] = "Ë", ["î"] = "Î", ["ï"] = "Ï", ["ô"] = "Ô",
    ["ö"] = "Ö", ["ù"] = "Ù", ["û"] = "Û", ["ü"] = "Ü", ["ç"] = "Ç",
}

local function CAP(txt)
    txt = string.upper(tostring(txt or ""))
    for bas, haut in pairs(ACCENTS) do txt = string.gsub(txt, bas, haut) end
    return txt
end
local function approach(c, t, r) return c + (t - c) * math.min(1, FrameTime() * r) end

local MAT_GLOW = Material("sprites/light_glow02_add")
local SND = {
    open = "arkaia/metiers/ark_met_ui_open.wav", hover = "arkaia/metiers/ark_met_ui_hover.wav",
    tab = "arkaia/metiers/ark_met_ui_tab.wav", close = "arkaia/metiers/ark_met_ui_close.wav",
    confirm = "arkaia/metiers/ark_met_craft_success.wav",
}
local C_TITLE = Color(242, 239, 230)
local C_SUB = Color(185, 179, 164)
local C_WARN = Color(203, 185, 143)
local C_DESC = Color(220, 214, 200)
local C_DIM = Color(4, 6, 9)
local C_PANEL = Color(9, 10, 12, 245)
local C_TITLESH = Color(0, 0, 0, 180)
local C_OVVEIL = Color(4, 6, 9, 190)
local C_OVBOX = Color(20, 20, 18, 250)
local C_BTNTXT = Color(20, 16, 10)
local C_WARNTX = Color(224, 138, 90)

-- word-wrap : renvoie une liste de lignes qui tiennent dans maxW
local function wrap(text, font, maxW)
    surface.SetFont(font)
    local lines, cur = {}, ""
    for _, word in ipairs(string.Explode(" ", text)) do
        local try = cur == "" and word or (cur .. " " .. word)
        if surface.GetTextSize(try) > maxW and cur ~= "" then lines[#lines + 1] = cur cur = word
        else cur = try end
    end
    if cur ~= "" then lines[#lines + 1] = cur end
    return lines
end

-- ---------------- État ----------------
local UI = {}

local function closeMenu(silent)
    if IsValid(UI.frame) then if not silent then surface.PlaySound(SND.close) end UI.frame:Remove() end
    UI.frame = nil
end

--- Envoie le choix. Le serveur tranche, et ouvre le poste dans la foulée.
---
--- ON NE SUPPOSE PAS QUE ÇA A MARCHÉ. L'écran se ferme, mais rien n'est affiché
--- comme acquis : c'est la réponse du serveur — la fiche de métiers qui revient
--- remplie — qui fait foi. Un refus (déjà un métier, trop loin du poste) arrive
--- par le même chemin que les autres refus et s'affiche pareil.
local function chooseMetier(card)
    surface.PlaySound(SND.confirm)
    closeMenu(true)
    ARK_CRAFT.ChoisirMetier(card.poste)
end

local function buildMenu()
    if IsValid(UI.frame) then UI.frame:Remove() end
    ArkMetiers.RebuildFonts()
    UI = { frame = nil, openTime = CurTime(), amt = { 0, 0, 0 }, confirm = nil, hoverKey = nil, hoverT = 0 }

    local fr = vgui.Create("DFrame")
    UI.frame = fr
    fr:SetSize(ScrW(), ScrH()); fr:SetPos(0, 0); fr:SetTitle(""); fr:ShowCloseButton(false)
    fr:SetDraggable(false); fr:MakePopup()
    fr.startBlur = SysTime()

    -- ÉCHAP referme cet écran, par la pile d'`ark_ui` — le chemin du serveur.
    -- Guetter `gui.IsGameUIVisible()` ne suffit pas : ce serveur n'ouvre jamais
    -- le menu de pause de Source, il intercepte `OnPauseMenuShow` et affiche le
    -- sien. La condition serait toujours fausse.
    if ARK_UI and ARK_UI.PrendreEchap then
        ARK_UI.PrendreEchap(fr, function(p) closeMenu() end)
    end

    -- rects
    local function cardRect(i) return X(CARDS[i].x), Y(CARD_TOP), W(CARD_W), H(CARD_H) end
    local function closeRect() local s = PX(28) return X(0.97) - s, Y(0.05), s, s end
    local function cardAt(mx, my)
        for i = 1, #CARDS do local bx, by, bw, bh = cardRect(i) if mx >= bx and mx <= bx + bw and my >= by and my <= by + bh then return i end end
    end
    fr.Paint = function(s, w, h)
        SX, SY, SW, SH = ArkMetiers.StageRect()
        ArkMetiers.RebuildFonts()
        local now = CurTime()
        local ft = math.Clamp((now - UI.openTime) / 0.3, 0, 1)
        local mx, my = gui.MouseX(), gui.MouseY()
        local hovIdx = (not UI.confirm) and cardAt(mx, my) or nil

        Derma_DrawBackgroundBlur(s, s.startBlur)
        surface.SetAlphaMultiplier(ft)

        -- fond (déjà pré-flou)
        drawMat("ark_metiers/ark_met_am_bg_blur.png", SX, SY, SW, SH)

        -- anim par carte
        local anyAmt = 0
        for i = 1, #CARDS do
            UI.amt[i] = approach(UI.amt[i] or 0, (hovIdx == i) and 1 or 0, 14)
            if UI.amt[i] > anyAmt then anyAmt = UI.amt[i] end
        end

        -- voile sombre (opacité seule)
        if anyAmt > 0.001 then C_DIM.a = 140 * anyAmt draw.RoundedBox(0, SX, SY, SW, SH, C_DIM) end

        -- dessine les cartes non-survolées d'abord, la survolée en dernier
        UI.choisirRect = nil
        local order = {}
        for i = 1, #CARDS do order[i] = i end
        table.sort(order, function(a, b) return UI.amt[a] < UI.amt[b] end)

        for _, i in ipairs(order) do
            local c = CARDS[i]
            local amt = UI.amt[i]
            local dim = anyAmt * (1 - amt)
            local bx, by, bw, bh = cardRect(i)
            local sc = 1 + 0.03 * amt - 0.03 * dim
            local gw, gh = bw * sc, bh * sc
            local dx = bx - (gw - bw) / 2
            local dy = by - (gh - bh) / 2 - PX(14) * amt
            -- halo
            if amt > 0.01 then
                surface.SetMaterial(MAT_GLOW)
                surface.SetDrawColor(c.accent.r, c.accent.g, c.accent.b, 150 * amt)
                local ex = gw * 0.5
                surface.DrawTexturedRect(dx - ex * 0.5, dy - ex * 0.4, gw + ex, gh + ex * 0.5)
            end
            -- bannière
            local bcol = 255 - 120 * dim
            drawMat(c.banner, dx, dy, gw, gh, Color(bcol, bcol, bcol, 255))
            -- panneau info (au survol)
            if amt > 0.14 then
                local pa = math.Clamp((amt - 0.14) / 0.86, 0, 1)
                local pad = gw * 0.06
                local panW = gw * 0.94
                local panX = dx + gw * 0.03
                local panH = gh * 0.34
                local panY = dy + gh - gh * 0.02 - panH
                local oldA = surface.GetAlphaMultiplier()
                surface.SetAlphaMultiplier(oldA * pa)
                C_PANEL.a = 245
                draw.RoundedBox(PX(12), panX, panY, panW, panH, C_PANEL)
                surface.SetDrawColor(c.accent.r, c.accent.g, c.accent.b, 150)
                surface.DrawOutlinedRect(panX, panY, panW, panH, math.max(1, PX(1.5)))
                local cy = panY + pad
                -- mentor
                draw.SimpleText(CAP(c.mentor), T(20), panX + panW / 2, cy, c.accent, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
                cy = cy + PX(20)
                -- desc (wrap)
                local lines = wrap(c.desc, F(17), panW - pad * 2)
                for _, ln in ipairs(lines) do
                    draw.SimpleText(ln, F(17), panX + panW / 2, cy, C_DESC, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
                    cy = cy + PX(19)
                end
                cy = cy + PX(6)
                -- tags
                surface.SetFont(F(15))
                local tgap, tpad = PX(6), PX(11)
                local widths, total = {}, 0
                for ti, tg in ipairs(c.tags) do local tw = surface.GetTextSize(tg) + tpad * 2 widths[ti] = tw total = total + tw end
                total = total + tgap * (#c.tags - 1)
                local tx = panX + (panW - total) / 2
                local th = PX(24)
                for ti, tg in ipairs(c.tags) do
                    draw.RoundedBox(PX(6), tx, cy, widths[ti], th, Color(c.accent.r, c.accent.g, c.accent.b, 40))
                    surface.SetDrawColor(c.accent.r, c.accent.g, c.accent.b, 150)
                    surface.DrawOutlinedRect(tx, cy, widths[ti], th, 1)
                    draw.SimpleText(CAP(tg), T(17), tx + widths[ti] / 2, cy + th / 2, _CP[1], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                    tx = tx + widths[ti] + tgap
                end
                -- bouton Choisir (avec hover)
                local btnH = PX(38)
                local bX, bY, bW2 = panX + pad, panY + panH - pad - btnH, panW - pad * 2
                UI.choisirRect = { bX, bY, bW2, btnH }
                local bHov = mx >= bX and mx <= bX + bW2 and my >= bY and my <= bY + btnH
                local bc = bHov and Color(math.min(255, c.accent.r + 30), math.min(255, c.accent.g + 30), math.min(255, c.accent.b + 30)) or c.accent
                local dbX, dbY, dbW, dbH = bX, bY, bW2, btnH
                if bHov then local g = PX(4) dbX, dbY, dbW, dbH = bX - g, bY - g, bW2 + g * 2, btnH + g * 2 end
                draw.RoundedBox(PX(8), dbX, dbY, dbW, dbH, bc)
                draw.SimpleText(CAP("Choisir"), T(24), dbX + dbW / 2, dbY + dbH / 2, C_BTNTXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                surface.SetAlphaMultiplier(oldA)
            end
        end

        -- titre / sous-titre / avertissement
        C_TITLESH.a = 180 * ft
        draw.SimpleText(CAP("Choix des Métiers"), T(52), X(0.5) + PX(2), Y(0.075) + PX(3), C_TITLESH, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(CAP("Choix des Métiers"), T(52), X(0.5), Y(0.075), C_TITLE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(CAP("Choisis ta voie — trois savoir-faire"), T(22), X(0.5), Y(0.128), C_SUB, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        draw.SimpleText(CAP("Fais ton choix — il sera définitif"), T(20), X(0.5), Y(0.945), C_WARN, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)

        -- croix
        local clx, cly, clw, clh = closeRect()
        local clHov = mx >= clx and mx <= clx + clw and my >= cly and my <= cly + clh
        drawMat("ark_metiers/ark_met_am_fermer.png", clx, cly, clw, clh, clHov and color_white or Color(215, 210, 200))

        -- overlay confirmation
        if UI.confirm then
            local c = UI.confirm
            draw.RoundedBox(0, SX, SY, SW, SH, C_OVVEIL)
            local boxW, boxH = W(0.42), H(0.33)
            local boxX, boxY = X(0.5) - boxW / 2, Y(0.5) - boxH / 2
            draw.RoundedBox(PX(16), boxX, boxY, boxW, boxH, C_OVBOX)
            surface.SetDrawColor(c.accent.r, c.accent.g, c.accent.b, 230)
            surface.DrawOutlinedRect(boxX, boxY, boxW, boxH, math.max(1, PX(2)))
            local ty = boxY + PX(34)
            draw.SimpleText(CAP("Devenir " .. c.key .. " ?"), T(38), X(0.5), ty, c.accent, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
            ty = ty + PX(52)
            for _, ln in ipairs(wrap(c.desc, F(20), boxW - W(0.07))) do
                draw.SimpleText(ln, F(20), X(0.5), ty, C_DESC, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP) ty = ty + PX(26)
            end
            draw.SimpleText(CAP("Ce choix est définitif"), T(20), X(0.5), ty + PX(8), C_WARNTX, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
            -- boutons DANS la boîte
            local pad, gap = W(0.028), W(0.02)
            local btnH = H(0.055)
            local btnW = (boxW - pad * 2 - gap) / 2
            local btnY = boxY + boxH - PX(24) - btnH
            UI.ovA = { boxX + pad, btnY, btnW, btnH }
            UI.ovC = { boxX + pad + btnW + gap, btnY, btnW, btnH }
            local function btn(r, txt, fill)
                local hov = mx >= r[1] and mx <= r[1] + r[3] and my >= r[2] and my <= r[2] + r[4]
                if fill then draw.RoundedBox(PX(9), r[1], r[2], r[3], r[4], hov and Color(math.min(255, c.accent.r + 26), math.min(255, c.accent.g + 26), math.min(255, c.accent.b + 26)) or c.accent)
                else draw.RoundedBox(PX(9), r[1], r[2], r[3], r[4], hov and Color(255, 255, 255, 40) or Color(255, 255, 255, 16)) surface.SetDrawColor(255, 255, 255, hov and 120 or 80) surface.DrawOutlinedRect(r[1], r[2], r[3], r[4], 1) end
                draw.SimpleText(CAP(txt), T(24), r[1] + r[3] / 2, r[2] + r[4] / 2, fill and C_BTNTXT or Color(235, 235, 235), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
            btn(UI.ovA, "Annuler", false)
            btn(UI.ovC, "Confirmer", true)
        else UI.ovA, UI.ovC = nil, nil end

        surface.SetAlphaMultiplier(1)
    end

    fr.OnMousePressed = function(s, code)
        if code ~= MOUSE_LEFT then return end
        local mx, my = gui.MouseX(), gui.MouseY()
        local function inR(r) return r and mx >= r[1] and mx <= r[1] + r[3] and my >= r[2] and my <= r[2] + r[4] end
        if UI.confirm then
            if inR(UI.ovC) then chooseMetier(UI.confirm)
            elseif inR(UI.ovA) then surface.PlaySound(SND.close) UI.confirm = nil end
            return
        end
        local clx, cly, clw, clh = closeRect()
        if mx >= clx and mx <= clx + clw and my >= cly and my <= cly + clh then closeMenu() return end
        local i = cardAt(mx, my)
        if i then surface.PlaySound(SND.tab) UI.confirm = CARDS[i] end
    end

    fr.Think = function(s)
        if gui.IsGameUIVisible() and not gui.IsConsoleVisible() then if gui.HideGameMenu then gui.HideGameMenu() end closeMenu() return end
        SX, SY, SW, SH = ArkMetiers.StageRect()
        local mx, my = gui.MouseX(), gui.MouseY()
        local function inR(r) return r and mx >= r[1] and mx <= r[1] + r[3] and my >= r[2] and my <= r[2] + r[4] end
        local key
        if UI.confirm then
            if inR(UI.ovC) then key = "ovc" elseif inR(UI.ovA) then key = "ova" end
        elseif inR(UI.choisirRect) then key = "choisir"
        else
            for i = 1, #CARDS do local bx, by, bw, bh = X(CARDS[i].x), Y(CARD_TOP), W(CARD_W), H(CARD_H)
                if mx >= bx and mx <= bx + bw and my >= by and my <= by + bh then key = "c" .. i break end end
        end
        if key and key ~= UI.hoverKey and CurTime() - (UI.hoverT or 0) > 0.04 then surface.PlaySound(SND.hover) UI.hoverT = CurTime() end
        UI.hoverKey = key
    end
    fr.OnRemove = function() UI.frame = nil end

    surface.PlaySound(SND.open)
end

-- ── Ouverture ──────────────────────────────────────────────────────────────
--
--  C'est le poste de travail qui l'appelle, quand le personnage s'y présente
--  sans métier. Il n'y a pas de commande : on ne choisit pas un métier depuis
--  une console, on le choisit devant l'établi — et le serveur refuse de toute
--  façon un choix fait ailleurs.
function ArkMetiers.Ouvrir()
    if IsValid(UI.frame) then closeMenu() return end
    buildMenu()
end

--- ÉCHAP referme l'écran, comme partout ailleurs sur ce serveur.
---
--- Le joueur peut donc partir sans choisir : un choix définitif ne se prend pas
--- sous la contrainte d'un écran qu'on ne peut pas quitter.
hook.Add("ARK_Craft_MetierAChoisir", "ArkMetiers_Ouvrir", function()
    ArkMetiers.Ouvrir()
end)


-- oink.industries
-- lua source: addons/limulelibv2/lua/limulelib/client/ui/panels/cl_multipicker.lua
--[[ LimuleLib v2 — sélecteur multiple (grande fenêtre). CLIENT.

     LimuleLib.UI.OpenMultiPicker(opts) ouvre une fenêtre pour cocher plusieurs
     entrées d'une longue liste d'un coup. Le déroulant avec recherche n'en
     prenait qu'une par ouverture et n'affichait que huit lignes : ajouter dix
     tenues à un job, c'était dix allers-retours dans une liste illisible.

     opts :
        title       titre de la fenêtre
        options     { { value =, label =, short =, group = }, ... }
                    short : texte de la ligne (sinon label)
                    group : dossier / catégorie ; colonne de filtres à gauche
                            dès qu'il y en a au moins deux
        taken       { [value] = true } : déjà dans la liste, grisées, non cochables
        preview     "model" -> aperçu 3D de la ligne survolée (chemins .mdl)
        itemLabel   "tenue", "arme"... pour les compteurs (défaut « entrée »)
        searchHint  texte d'invite du champ de recherche
        owner       panel dont la disparition ferme la fenêtre
        onConfirm   function(values) : valeurs cochées, dans l'ordre de la liste

     La liste est dessinée à la main, seulement les lignes visibles, et pas un
     panel par ligne : le catalogue de tenues compte plusieurs centaines
     d'entrées et la recherche le refiltre à chaque frappe. ]]

LimuleLib = LimuleLib or {}
LimuleLib.UI = LimuleLib.UI or {}

local function SW(v) return LimuleLib.UI.ScaleW(v) end
local function SH(v) return LimuleLib.UI.ScaleH(v) end

local function blend(a, b, t)
    return Color(Lerp(t, a.r, b.r), Lerp(t, a.g, b.g), Lerp(t, a.b, b.b))
end

local ICON_CHECK = utf8.char(0xf00c) -- fa-check

-- « 1 tenue », « 3 tenues ».
local function plural(n, word)
    return n .. " " .. word .. (n > 1 and "s" or "")
end

-- Tronque par la GAUCHE : « …/wss/infantry/en ». Dans un chemin de dossier,
-- c'est la fin qui distingue (corps, grade) ; le début est commun à tout un pack.
local tailCache = {}
local function truncLeft(text, font, maxW)
    local key = font .. "|" .. math.floor(maxW) .. "|" .. text
    local cached = tailCache[key]
    if cached then return cached end

    surface.SetFont(font)
    local out = text
    if surface.GetTextSize(text) > maxW then
        local chars = {}
        for _, cp in utf8.codes(text) do chars[#chars + 1] = utf8.char(cp) end

        out = ""
        for i = #chars, 1, -1 do
            local nxt = chars[i] .. out
            if surface.GetTextSize("…/" .. nxt) > maxW then break end
            out = nxt
        end

        -- on coupe sur un « / » : « …/wss/medic/en » plutôt que « …bear/pm0v3/… »
        local tail = string.match(out, "^[^/]*/(.+)$")
        out = tail and ("…/" .. tail) or ("…" .. out)
    end

    tailCache[key] = out
    return out
end

-- Cadre la caméra sur le corps entier, pas sur l'origine (aux pieds).
local function frameModel(mdl)
    local ent = mdl:GetEntity()
    if not IsValid(ent) then return end

    local seq = ent:LookupSequence("idle_all_01")
    if not seq or seq < 0 then seq = ent:LookupSequence("idle_subtle") end
    if seq and seq >= 0 then ent:ResetSequence(seq) end

    local mn, mx = ent:GetRenderBounds()
    local center = (mn + mx) * 0.5
    local size = math.max(mx:Distance(mn), 16)

    -- Focale longue : moins de déformation qu'à 70°, le corps tient en entier.
    mdl:SetFOV(30)
    mdl:SetCamPos(center + Vector(1, 0.3, 0.12):GetNormalized() * size * 1.75)
    mdl:SetLookAt(center)
end

function LimuleLib.UI.OpenMultiPicker(opts)
    opts = opts or {}

    local C = LimuleLib.UI.Colors
    local options = opts.options or {}
    local taken = opts.taken or {}
    local word = opts.itemLabel or "entrée"
    local withPreview = (opts.preview == "model")

    -- Texte de recherche précalculé : libellé + valeur + dossier, en minuscules.
    local hay, groupOf, byValue = {}, {}, {}
    local groupSet, groups = {}, {}
    for i, o in ipairs(options) do
        local g = o.group
        groupOf[i] = g
        byValue[o.value] = o
        hay[i] = string.lower(tostring(o.label or "") .. " " .. tostring(o.value) .. " " .. tostring(g or ""))

        if g and not groupSet[g] then
            groupSet[g] = true
            groups[#groups + 1] = g
        end
    end
    table.sort(groups)
    local withGroups = #groups >= 2

    local chosen, chosenIn, nChosen = {}, {}, 0
    local filtered, groupCount, matchCount = {}, {}, 0
    local search, curGroup = "", nil
    local anchor -- dernière valeur cliquée, point de départ du Maj + clic

    -- Coche / décoche l'option n° i ; les lignes déjà dans la liste restent intouchables.
    local function setChosen(i, on)
        local v = options[i].value
        if taken[v] or (on and chosen[v]) or (not on and not chosen[v]) then return end

        chosen[v] = on or nil
        nChosen = nChosen + (on and 1 or -1)

        local g = groupOf[i]
        if g then chosenIn[g] = math.max(0, (chosenIn[g] or 0) + (on and 1 or -1)) end
    end

    local groupsW = withGroups and SW(470) or 0
    local rightW = SW(withPreview and 600 or 460)
    local fw = math.min(ScrW() - SW(60), groupsW + SW(1150) + rightW + SW(80))
    local fh = math.min(ScrH() - SH(60), math.floor(ScrH() * 0.88))

    local frame = LimuleLib.UI.CreateFrame(fw, fh, opts.title or "Sélection")

    -- Se ferme avec le menu LimuleLib, comme l'éditeur de config.
    local parentMenu = LimuleLib.UI._SettingsFrame
    if IsValid(parentMenu) then
        parentMenu._subFrames = parentMenu._subFrames or {}
        table.insert(parentMenu._subFrames, frame)
    end

    -- ...et avec le panneau qui l'a ouverte : sans ça, changer de job dans
    -- l'éditeur laisserait une sélection qui s'ajouterait à l'ancien.
    local baseThink = frame.Think
    frame.Think = function(s)
        if baseThink then baseThink(s) end
        if opts.owner ~= nil and not IsValid(opts.owner) then s:Remove() end
    end

    local refilter, changed, showPreview

    -- ===== Recherche ========================================================

    local top = vgui.Create("DPanel", frame)
    top:Dock(TOP)
    top:SetTall(SH(66))
    top:DockMargin(SW(20), SH(12), SW(20), SH(10))
    top.Paint = function() end

    local counter = vgui.Create("DPanel", top)
    counter:Dock(RIGHT)
    counter:SetWide(SW(360))
    counter.Paint = function(s, w, h)
        local txt = plural(#options, word)
        if search ~= "" or curGroup then txt = #filtered .. " sur " .. txt end
        draw.SimpleText(txt, "LimuleLib_Font_Subtitle_Small", w - SW(4), h / 2, C.TextDim, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end

    local searchBox = LimuleLib.UI.CreateTextEntry(top)
    searchBox:Dock(FILL)
    searchBox:DockMargin(0, 0, SW(16), 0)
    searchBox:SetPlaceholderText(opts.searchHint or "Rechercher… (plusieurs mots possibles)")

    -- ===== Barre du bas ======================================================

    local bar = vgui.Create("DPanel", frame)
    bar:Dock(BOTTOM)
    bar:SetTall(SH(60))
    bar:DockMargin(SW(20), SH(10), SW(20), SH(14))
    bar.Paint = function() end

    local okBtn = LimuleLib.UI.CreateButton(bar, "AJOUTER", function()
        if nChosen == 0 then surface.PlaySound(LimuleLib.UI.Sounds.Error) return end

        local values = {}
        for _, o in ipairs(options) do
            if chosen[o.value] then values[#values + 1] = o.value end
        end

        if opts.onConfirm then opts.onConfirm(values) end
        frame:Close()
    end)
    okBtn:Dock(RIGHT)
    okBtn:SetWide(SW(420))

    local cancelBtn = LimuleLib.UI.CreateButton(bar, "ANNULER", function() frame:Close() end)
    cancelBtn:Dock(RIGHT)
    cancelBtn:SetWide(SW(200))
    cancelBtn:DockMargin(0, 0, SW(10), 0)
    cancelBtn:SetBackgroundColor(C.Dark)

    -- Seulement sur une liste filtrée (recherche ou dossier) : sans filtre, un
    -- clic cocherait tout le catalogue d'un coup.
    local allBtn = LimuleLib.UI.CreateButton(bar, "TOUT COCHER", function()
        if search == "" and not curGroup then surface.PlaySound(LimuleLib.UI.Sounds.Error) return end
        for _, i in ipairs(filtered) do setChosen(i, true) end
        changed()
    end)
    allBtn:Dock(LEFT)
    allBtn:SetWide(SW(340))

    local noneBtn = LimuleLib.UI.CreateButton(bar, LimuleLib.UI.Upper("tout décocher"), function()
        chosen, chosenIn, nChosen = {}, {}, 0
        changed()
    end)
    noneBtn:Dock(LEFT)
    noneBtn:SetWide(SW(300))
    noneBtn:DockMargin(SW(10), 0, 0, 0)
    noneBtn:SetBackgroundColor(C.Dark)

    local hint = vgui.Create("DPanel", bar)
    hint:Dock(FILL)
    hint.Paint = function(s, w, h)
        draw.SimpleText("Clic : cocher   ·   Maj + clic : cocher une plage", "LimuleLib_Font_Subtitle_16",
            w / 2, h / 2 - SH(10), C.TextDim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("Entrée dans la recherche : cocher la première ligne", "LimuleLib_Font_Subtitle_16",
            w / 2, h / 2 + SH(12), C.TextDim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    local function updateButtons()
        local free = 0
        for _, i in ipairs(filtered) do
            local v = options[i].value
            if not taken[v] and not chosen[v] then free = free + 1 end
        end
        local filteredOn = (search ~= "" or curGroup ~= nil)
        allBtn:SetText("TOUT COCHER" .. ((filteredOn and free > 0) and (" (" .. free .. ")") or ""))
        allBtn:SetTextColor((filteredOn and free > 0) and C.Text or C.TextDim)

        if nChosen > 0 then
            okBtn:SetText(LimuleLib.UI.Upper("ajouter " .. plural(nChosen, word)))
            okBtn:SetBackgroundColor(C.Accent)
            okBtn:SetTextColor(C.Dark)
        else
            okBtn:SetText("AJOUTER")
            okBtn:SetBackgroundColor(C.Button)
            okBtn:SetTextColor(C.TextDim)
        end
    end

    -- ===== Corps : dossiers | liste | aperçu + sélection ======================

    local body = vgui.Create("DPanel", frame)
    body:Dock(FILL)
    body:DockMargin(SW(20), 0, SW(20), 0)
    body.Paint = function() end

    local groupBtns, groupScroll = {}, nil
    if withGroups then
        local gp = vgui.Create("DPanel", body)
        gp:Dock(LEFT)
        gp:SetWide(groupsW)
        gp:DockMargin(0, 0, SW(12), 0)
        gp.Paint = function(s, w, h) draw.RoundedBox(SH(4), 0, 0, w, h, C.Dark) end

        local gh = vgui.Create("DPanel", gp)
        gh:Dock(TOP)
        gh:SetTall(SH(44))
        gh:DockMargin(SW(14), SH(4), SW(14), 0)
        gh.Paint = function(s, w, h)
            draw.SimpleText("DOSSIERS", "LimuleLib_Font_Subtitle_Small", 0, h / 2, C.TextDim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        local function groupButton(parent, g, label)
            local b = vgui.Create("DButton", parent)
            b:SetText("")
            b:Dock(TOP)
            b:SetTall(SH(44))
            b:DockMargin(0, 0, 0, SH(4))
            b.Hover, b.Sel = 0, 0

            b.Paint = function(s, w, h)
                s.Hover = LimuleLib.UI.Lerp(s.Hover, s:IsHovered() and 1 or 0, 12)
                s.Sel = LimuleLib.UI.Lerp(s.Sel, (curGroup == g) and 1 or 0, 12)

                draw.RoundedBox(SH(4), 0, 0, w, h, blend(C.Panel, C.Button, s.Hover * 0.6))
                if s.Sel > 0.01 then
                    surface.SetDrawColor(C.Accent.r, C.Accent.g, C.Accent.b)
                    local barH = h * 0.6 * s.Sel
                    surface.DrawRect(0, (h - barH) / 2, SW(4), barH)
                end

                -- à droite : nombre de résultats, et une pastille dorée si des
                -- lignes de ce dossier sont déjà cochées.
                local n = g and (groupCount[g] or 0) or matchCount
                local picked = g and (chosenIn[g] or 0) or nChosen
                local x = w - SW(12)

                surface.SetFont("LimuleLib_Font_Subtitle_16")
                local nw = surface.GetTextSize(tostring(n))
                draw.SimpleText(n, "LimuleLib_Font_Subtitle_16", x, h / 2, C.TextDim, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                x = x - nw - SW(10)

                if picked > 0 then
                    local pw = surface.GetTextSize(tostring(picked)) + SW(18)
                    local ph = SH(24)
                    draw.RoundedBox(ph / 2, x - pw, (h - ph) / 2, pw, ph, C.Accent)
                    draw.SimpleText(picked, "LimuleLib_Font_Subtitle_16", x - pw / 2, h / 2, C.Dark, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                    x = x - pw - SW(8)
                end

                local tcol = blend(blend(C.TextDim, C.Text, s.Hover), C.Accent, s.Sel)
                draw.SimpleText(truncLeft(label, "LimuleLib_Font_Subtitle_Small", x - SW(14)), "LimuleLib_Font_Subtitle_Small",
                    SW(14), h / 2, tcol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                if s:IsHovered() and g then LimuleLib.UI.DrawTooltip(label, "") end
            end

            b.DoClick = function()
                curGroup = g
                refilter()
            end

            return b
        end

        -- « Tous les dossiers » reste en haut, hors du défilement : après avoir
        -- descendu la colonne, on doit pouvoir y revenir d'un clic.
        local allGroups = groupButton(gp, nil, "Tous les dossiers")
        allGroups:DockMargin(SW(6), SH(2), SW(6), SH(6))

        groupScroll = LimuleLib.UI.CreateScrollPanel(gp)
        groupScroll:Dock(FILL)
        groupScroll:DockMargin(SW(6), 0, SW(4), SH(6))

        for _, g in ipairs(groups) do
            groupBtns[g] = groupButton(groupScroll, g, g ~= "" and g or "(racine)")
        end
    end

    local right = vgui.Create("DPanel", body)
    right:Dock(RIGHT)
    right:SetWide(rightW)
    right:DockMargin(SW(12), 0, 0, 0)
    right.Paint = function() end

    -- Aperçu 3D : un seul DModelPanel, rechargé sur la ligne survolée après une
    -- courte pause (sinon balayer la liste chargerait chaque modèle au passage).
    local mdl, previewValue, previewSince
    if withPreview then
        local pbox = vgui.Create("DPanel", right)
        pbox:Dock(TOP)
        pbox:SetTall(math.floor(fh * 0.5))
        pbox:DockMargin(0, 0, 0, SH(12))
        pbox.Paint = function(s, w, h)
            draw.RoundedBox(SH(4), 0, 0, w, h, C.Dark)
            if not previewValue then
                draw.SimpleText("Survole une ligne pour voir la tenue", "LimuleLib_Font_Subtitle_Small",
                    w / 2, h / 2, C.TextDim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        end

        local cap = vgui.Create("DPanel", pbox)
        cap:Dock(BOTTOM)
        cap:SetTall(SH(70))
        cap.Paint = function(s, w, h)
            local o = previewValue and byValue[previewValue]
            if not o then return end
            LimuleLib.UI.DrawTruncated(s, o.short or o.label or tostring(o.value), "LimuleLib_Font_Subtitle",
                w / 2, h * 0.36, w - SW(24), C.Text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            draw.SimpleText(truncLeft(tostring(o.value), "LimuleLib_Font_Subtitle_16", w - SW(24)), "LimuleLib_Font_Subtitle_16",
                w / 2, h * 0.74, C.TextDim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end

        mdl = vgui.Create("DModelPanel", pbox)
        mdl:Dock(FILL)
        mdl:DockMargin(SW(6), SH(6), SW(6), 0)
        mdl:SetAnimated(true)
        mdl:SetCursor("arrow")

        -- Rotation lente, départ de trois quarts face à la caméra.
        mdl.LayoutEntity = function(s, ent)
            if s.bAnimated then s:RunAnimation() end
            ent:SetAngles(Angle(0, 25 + (RealTime() - (previewSince or 0)) * 20, 0))
        end

        -- Un autre aperçu 3D dessiné plus tôt au même endroit de l'écran
        -- masquerait celui-ci par la profondeur.
        mdl.PreDrawModel = function() render.ClearDepth() end
    end

    showPreview = function(value)
        if not mdl or not isstring(value) or value == previewValue then return end
        previewValue = value
        previewSince = RealTime()
        mdl:SetModel(value)
        frameModel(mdl)
    end

    local selBox = vgui.Create("DPanel", right)
    selBox:Dock(FILL)
    selBox.Paint = function(s, w, h) draw.RoundedBox(SH(4), 0, 0, w, h, C.Dark) end

    local selHead = vgui.Create("DPanel", selBox)
    selHead:Dock(TOP)
    selHead:SetTall(SH(44))
    selHead:DockMargin(SW(14), SH(4), SW(14), 0)
    selHead.Paint = function(s, w, h)
        draw.SimpleText(LimuleLib.UI.Upper("sélection"), "LimuleLib_Font_Subtitle_Small", 0, h / 2, C.TextDim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText(nChosen, "LimuleLib_Font_Subtitle_Small", w, h / 2, nChosen > 0 and C.Accent or C.TextDim, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end

    local selScroll = LimuleLib.UI.CreateScrollPanel(selBox)
    selScroll:Dock(FILL)
    selScroll:DockMargin(SW(6), SH(2), SW(4), SH(6))

    local SEL_MAX = 200 -- au-delà, un résumé : 800 lignes ne se relisent pas

    local function rebuildSelection()
        selScroll:Clear()

        if nChosen == 0 then
            local lbl = vgui.Create("DLabel", selScroll)
            lbl:Dock(TOP)
            lbl:DockMargin(SW(8), SH(6), SW(8), 0)
            lbl:SetFont("LimuleLib_Font_Subtitle_16")
            lbl:SetTextColor(C.TextDim)
            lbl:SetWrap(true)
            lbl:SetAutoStretchVertical(true)
            lbl:SetText("Coche des lignes : elles s'ajoutent ici.")
            return
        end

        local shown = 0
        for i, o in ipairs(options) do
            if chosen[o.value] then
                shown = shown + 1
                if shown > SEL_MAX then
                    local more = vgui.Create("DLabel", selScroll)
                    more:Dock(TOP)
                    more:DockMargin(SW(8), SH(6), 0, 0)
                    more:SetFont("LimuleLib_Font_Subtitle_16")
                    more:SetTextColor(C.TextDim)
                    more:SetText("… et " .. (nChosen - SEL_MAX) .. " autre(s)")
                    more:SizeToContentsY()
                    break
                end

                local v = o.value
                local row = vgui.Create("DButton", selScroll)
                row:SetText("")
                row:Dock(TOP)
                row:SetTall(SH(38))
                row:DockMargin(0, 0, 0, SH(3))
                row.Paint = function(s, w, h)
                    draw.RoundedBox(SH(4), 0, 0, w, h, s:IsHovered() and C.ButtonHover or C.Panel)
                    LimuleLib.UI.DrawTruncated(s, o.short or o.label or tostring(v), "LimuleLib_Font_Subtitle_Small",
                        SW(12), h / 2, w - SW(12) - h - SW(6), C.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, s:IsHovered())
                end
                row.DoClick = function() showPreview(v) end

                local rm = LimuleLib.UI.CreateButton(row, "X", function()
                    setChosen(i, false)
                    changed()
                end)
                rm:Dock(RIGHT)
                rm:SetWide(SH(38) - SH(8))
                rm:DockMargin(0, SH(4), SW(4), SH(4))
                rm:SetFont("LimuleLib_Font_Subtitle_16")
                rm:SetBackgroundColor(C.Dark)
            end
        end
    end

    -- ===== Liste =============================================================

    local rowH = math.max(26, math.Round(SH(50)))
    local pad = math.Round(SH(6))
    local box = math.max(12, math.Round(SH(24)))

    local list = vgui.Create("DPanel", body)
    list:Dock(FILL)
    list:SetMouseInputEnabled(true)
    list:SetCursor("hand")

    local vbar = vgui.Create("DVScrollBar", list)
    vbar:Dock(RIGHT)
    vbar:SetWide(SW(16))
    vbar:DockMargin(0, SH(6), SW(2), SH(6))
    vbar:SetHideButtons(true)
    vbar.Paint = function() end
    vbar.btnGrip.Paint = function(s, w, h)
        local target = s:IsHovered() and C.Accent or C.Panel
        s.curColor = s.curColor or C.Panel
        s.curColor = LimuleLib.UI.LerpColor(s.curColor, target, 10)
        draw.RoundedBox(SH(4), SW(4), 0, w - SW(8), h, s.curColor)
    end

    -- Sans OnVScroll, chaque SetScroll relance le layout de la liste pour rien :
    -- Paint lit la position directement.
    list.OnVScroll = function() end

    list.PerformLayout = function(s, w, h)
        vbar:SetUp(h, #filtered * rowH + pad * 2)
    end

    list.OnMouseWheeled = function(s, delta)
        vbar:SetScroll(vbar:GetScroll() - delta * rowH * 3)
        return true
    end

    list.Think = function(s)
        local idx
        if s:IsHovered() then
            local _, my = s:CursorPos()
            local i = math.floor((my - pad + vbar:GetScroll()) / rowH) + 1
            if i >= 1 and i <= #filtered then idx = i end
        end
        s.HoverIdx = idx

        if withPreview then
            local v = idx and options[filtered[idx]].value
            if v ~= s.PendingValue then
                s.PendingValue = v
                s.PendingAt = RealTime() + 0.12
            elseif v and RealTime() >= s.PendingAt then
                showPreview(v)
            end
        end
    end

    list.Paint = function(s, w, h)
        draw.RoundedBox(SH(4), 0, 0, w, h, C.Dark)

        local n = #filtered
        if n == 0 then
            draw.SimpleText(search ~= "" and "Aucun résultat pour cette recherche." or "Rien à afficher.",
                "LimuleLib_Font_Subtitle_Small", w / 2, h / 2, C.TextDim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            return
        end

        local scroll = vbar:GetScroll()
        local rx = SW(8)
        local rw = w - rx * 2 - (vbar:IsVisible() and vbar:GetWide() or 0)
        local first = math.max(1, math.floor((scroll - pad) / rowH) + 1)
        local last = math.min(n, math.floor((scroll + h - pad) / rowH) + 1)

        for i = first, last do
            local o = options[filtered[i]]
            local v = o.value
            local isTaken, isOn, isHover = taken[v], chosen[v], (s.HoverIdx == i)

            local ry = pad + (i - 1) * rowH - scroll + SH(2)
            local rh = rowH - SH(4)

            local bg = C.Panel
            if isOn then
                bg = blend(C.Panel, C.Accent, 0.18)
            elseif isHover and not isTaken then
                bg = C.ButtonHover
            end
            draw.RoundedBox(SH(4), rx, ry, rw, rh, bg)

            if isOn then
                surface.SetDrawColor(C.Accent.r, C.Accent.g, C.Accent.b)
                surface.DrawRect(rx, ry + rh * 0.2, SW(4), rh * 0.6)
            end

            -- case à cocher
            local bx, by = rx + SW(18), ry + math.floor((rh - box) / 2)
            if isOn then
                draw.RoundedBox(SH(3), bx, by, box, box, C.Accent)
                draw.SimpleText(ICON_CHECK, "LimuleLib_Font_Icons_Small", bx + box / 2, by + box / 2, C.Dark, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            elseif isTaken then
                draw.RoundedBox(SH(3), bx, by, box, box, C.Border)
                draw.SimpleText(ICON_CHECK, "LimuleLib_Font_Icons_Small", bx + box / 2, by + box / 2, C.TextDim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            else
                local bc = isHover and C.Accent or C.TextDim
                surface.SetDrawColor(bc.r, bc.g, bc.b)
                surface.DrawOutlinedRect(bx, by, box, box, math.max(1, math.Round(SH(2))))
            end

            -- à droite : « déjà dans la liste », sinon le dossier quand on les voit tous
            local tx = bx + box + SW(18)
            local rightTxt
            if isTaken then
                rightTxt = LimuleLib.UI.Upper("déjà dans la liste")
            elseif not curGroup and o.group then
                rightTxt = o.group ~= "" and o.group or "(racine)"
            end

            local reserved = 0
            if rightTxt then
                surface.SetFont("LimuleLib_Font_Subtitle_Small")
                local maxR = rw * 0.42
                reserved = math.min(surface.GetTextSize(rightTxt), maxR) + SW(24)
                draw.SimpleText(truncLeft(rightTxt, "LimuleLib_Font_Subtitle_Small", maxR), "LimuleLib_Font_Subtitle_Small",
                    rx + rw - SW(16), ry + rh / 2, C.TextDim, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            end

            local col = isTaken and C.TextDim or (isOn and C.Accent or C.Text)
            LimuleLib.UI.DrawTruncated(s, o.short or o.label or tostring(v), "LimuleLib_Font_Subtitle",
                tx, ry + rh / 2, rx + rw - SW(16) - reserved - tx, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
    end

    local function filteredIndexOf(value)
        for fi, oi in ipairs(filtered) do
            if options[oi].value == value then return fi end
        end
    end

    list.OnMousePressed = function(s, code)
        if code ~= MOUSE_LEFT then return end

        local idx = s.HoverIdx
        if not idx then return end

        local oi = filtered[idx]
        local v = options[oi].value
        showPreview(v)

        if taken[v] then
            surface.PlaySound(LimuleLib.UI.Sounds.Error)
            return
        end

        -- Maj + clic : coche tout l'intervalle depuis le dernier clic.
        local from = input.IsShiftDown() and anchor and filteredIndexOf(anchor)
        if from then
            for fi = math.min(from, idx), math.max(from, idx) do setChosen(filtered[fi], true) end
        else
            setChosen(oi, not chosen[v])
        end

        anchor = v
        changed()
    end

    -- ===== Filtrage ==========================================================

    refilter = function()
        local words = {}
        for w in string.gmatch(string.lower(search), "%S+") do words[#words + 1] = w end

        filtered, groupCount, matchCount = {}, {}, 0
        for i = 1, #options do
            local ok, h = true, hay[i]
            for _, w in ipairs(words) do
                if not string.find(h, w, 1, true) then ok = false break end
            end

            if ok then
                matchCount = matchCount + 1
                local g = groupOf[i]
                if g then groupCount[g] = (groupCount[g] or 0) + 1 end
                if curGroup == nil or g == curGroup then filtered[#filtered + 1] = i end
            end
        end

        -- Le dossier choisi n'a rien pour cette recherche alors que d'autres
        -- oui : on repasse sur tous les dossiers plutôt que d'afficher du vide.
        if curGroup and #filtered == 0 and matchCount > 0 then
            curGroup = nil
            return refilter()
        end

        if groupScroll then
            for g, b in pairs(groupBtns) do
                b:SetVisible(#words == 0 or (groupCount[g] or 0) > 0 or g == curGroup)
            end
            groupScroll:GetCanvas():InvalidateLayout()
            groupScroll:InvalidateLayout()
        end

        vbar:SetScroll(0)
        list:InvalidateLayout()
        updateButtons()
    end

    changed = function()
        surface.PlaySound(LimuleLib.UI.Sounds.Click)
        rebuildSelection()
        updateButtons()
    end

    searchBox.OnValueChange = function(_, val)
        search = val or ""
        refilter()
    end

    -- Entrée : coche (ou décoche) la première ligne, et garde la main dans le champ.
    searchBox.OnEnter = function(s)
        local oi = filtered[1]
        if oi and not taken[options[oi].value] then
            local v = options[oi].value
            setChosen(oi, not chosen[v])
            anchor = v
            showPreview(v)
            changed()
        end
        timer.Simple(0, function() if IsValid(s) then s:RequestFocus() end end)
    end

    refilter()
    rebuildSelection()
    searchBox:RequestFocus()

    return frame
end


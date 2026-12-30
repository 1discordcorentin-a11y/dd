-- oink.industries
-- lua source: addons/ark_core/lua/sam/modules/cl_ark_transferkg_menu.lua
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

if SAM_LOADED then return end

ARK_SAM_TRANSFERKG = ARK_SAM_TRANSFERKG or {}

local C = {
    bg      = Color(22, 22, 26),
    panel   = Color(38, 38, 46),
    header  = Color(30, 30, 38),
    border  = Color(52, 52, 65),
    text    = Color(208, 210, 218),
    sub     = Color(120, 122, 140),
    green   = Color(68, 180, 98),
    red     = Color(195, 58, 58),
    blue    = Color(78, 138, 220),
    gold    = Color(210, 175, 60),
    sel     = Color(38, 72, 118),
    hov     = Color(44, 44, 58),
    row1    = Color(28, 28, 36),
    row2    = Color(34, 34, 44),
}

local function openTransferKGFrame(data)
    if not data then return end
    if IsValid(ARK_SAM_TRANSFERKG._panel) then ARK_SAM_TRANSFERKG._panel:Remove() end

    local frame = vgui.Create("DFrame")
    frame:SetTitle("Transfert KG — " .. (data.targetName or "?"))
    frame:SetSize(740, 460)
    frame:Center()
    frame:MakePopup()
    ARK_SAM_TRANSFERKG._panel = frame

    function frame:Paint(w, h)
        draw.RoundedBox(6, 0, 0, w, h, C.bg)
        draw.RoundedBox(6, 0, 0, w, 24, C.header)
    end

    local root = frame:Add("DPanel")
    root:Dock(FILL) root:DockMargin(0, 24, 0, 0)
    function root:Paint(w, h) draw.RoundedBox(0, 0, 0, w, h, C.bg) end

    local statusBar = root:Add("DPanel")
    statusBar:Dock(BOTTOM) statusBar:SetTall(30) statusBar:DockMargin(0, 0, 0, 0)
    function statusBar:Paint(w, h) draw.RoundedBox(0, 0, 0, w, h, C.header) end

    local statusLbl = statusBar:Add("DLabel")
    statusLbl:Dock(FILL) statusLbl:DockMargin(10, 0, 10, 0)
    statusLbl:SetFont("DermaDefault") statusLbl:SetTextColor(C.sub)
    statusLbl:SetText("Sélectionnez un KG (gauche) et un personnage (droite), puis cliquez Assigner.")
    statusLbl:SetContentAlignment(4)

    local btnRow = root:Add("DPanel")
    btnRow:Dock(BOTTOM) btnRow:SetTall(38) btnRow:DockMargin(8, 2, 8, 2)
    function btnRow:Paint() end

    local assignBtn = btnRow:Add("DButton")
    assignBtn:Dock(FILL) assignBtn:SetText("Assigner le KG sélectionné au personnage sélectionné")
    assignBtn:SetFont("DermaDefaultBold") assignBtn:SetTextColor(Color(240, 240, 240))
    assignBtn:SetEnabled(false)
    function assignBtn:Paint(w, h)
        local col = self:IsEnabled() and (self.Hovered and Color(55, 140, 55) or Color(40, 110, 40)) or Color(38, 38, 46)
        draw.RoundedBox(4, 0, 0, w, h, col)
    end

    local content = root:Add("DPanel")
    content:Dock(FILL) content:DockMargin(8, 8, 8, 4)
    function content:Paint() end

    local leftWrap = content:Add("DPanel")
    leftWrap:Dock(LEFT) leftWrap:SetWide(350) leftWrap:DockMargin(0, 0, 4, 0)
    function leftWrap:Paint(w, h) draw.RoundedBox(4, 0, 0, w, h, C.panel) end

    local ltitle = leftWrap:Add("DLabel")
    ltitle:Dock(TOP) ltitle:SetTall(24) ltitle:DockMargin(8, 0, 8, 0)
    ltitle:SetFont("DermaDefaultBold")
    ltitle:SetText(string.format("KGs du joueur  (%d)", #(data.kgs or {})))
    ltitle:SetTextColor(C.gold) ltitle:SetContentAlignment(4)

    local kgScroll = leftWrap:Add("DScrollPanel")
    kgScroll:Dock(FILL) kgScroll:DockMargin(4, 2, 4, 4)

    local rightWrap = content:Add("DPanel")
    rightWrap:Dock(FILL) rightWrap:DockMargin(4, 0, 0, 0)
    function rightWrap:Paint(w, h) draw.RoundedBox(4, 0, 0, w, h, C.panel) end

    local rtitle = rightWrap:Add("DLabel")
    rtitle:Dock(TOP) rtitle:SetTall(24) rtitle:DockMargin(8, 0, 8, 0)
    rtitle:SetFont("DermaDefaultBold")
    rtitle:SetText(string.format("Personnages  (%d)", #(data.chars or {})))
    rtitle:SetTextColor(C.blue) rtitle:SetContentAlignment(4)

    local charScroll = rightWrap:Add("DScrollPanel")
    charScroll:Dock(FILL) charScroll:DockMargin(4, 2, 4, 4)

    local selKG, selKGBtn, selChar, selCharBtn = nil, nil, nil, nil

    local function updateBtn()
        assignBtn:SetEnabled(selKG ~= nil and selChar ~= nil)
    end

    local kgs = data.kgs or {}
    for i, kg in ipairs(kgs) do
        local assignedId = tonumber(kg.assigned_char_id) or 0
        local charLabel  = (assignedId > 0) and (kg.char_name or ("char #" .. assignedId)) or "(aucun perso)"
        local charDead   = false
        if assignedId > 0 then
            for _, c in ipairs(data.chars or {}) do
                if tonumber(c.ark_char_id) == assignedId then
                    charDead = tonumber(c.ark_is_dead) == 1
                    break
                end
            end
        end

        local btn = kgScroll:Add("DButton")
        btn:Dock(TOP) btn:SetTall(40) btn:DockMargin(2, 2, 2, 0)
        btn:SetText("") btn._kg = kg btn._sel = false

        function btn:Paint(w, h)
            local bg = self._sel and C.sel or (self.Hovered and C.hov or (i % 2 == 0 and C.row2 or C.row1))
            draw.RoundedBox(3, 0, 0, w, h, bg)
            draw.SimpleText(self._kg.kekkei_genkai_name or "?", "DermaDefaultBold",
                8, 7, C.gold, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            local subColor = charDead and C.red or (assignedId > 0 and C.green or C.sub)
            draw.SimpleText("→ " .. charLabel, "DermaDefault",
                8, 23, subColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        end

        function btn:DoClick()
            if IsValid(selKGBtn) then selKGBtn._sel = false selKGBtn:InvalidateLayout() end
            selKGBtn = self; self._sel = true; self:InvalidateLayout()
            selKG = self._kg
            statusLbl:SetText("KG sélectionné : " .. (self._kg.kekkei_genkai_name or "?"))
            updateBtn()
        end
    end

    if #kgs == 0 then
        local lbl = kgScroll:Add("DLabel")
        lbl:Dock(TOP) lbl:SetTall(28) lbl:DockMargin(8, 4, 8, 0)
        lbl:SetText("Aucun KG dans l'inventaire.") lbl:SetTextColor(C.sub)
    end

    local charRows = {}
    table.insert(charRows, { ark_char_id = 0, ark_firstname = "Désassigner (aucun)", ark_is_dead = 0, _special = true })
    for _, c in ipairs(data.chars or {}) do table.insert(charRows, c) end

    for i, char in ipairs(charRows) do
        local isDead   = tonumber(char.ark_is_dead) == 1
        local charName = char._special and char.ark_firstname
                        or ("#" .. tostring(char.ark_char_id) .. "  " .. (char.ark_firstname or "?"))
        local nameColor = char._special and C.sub or (isDead and C.red or C.text)
        local badge     = char._special and "" or (isDead and "  [MORT]" or "  [Vivant]")
        local badgeCol  = isDead and C.red or C.green

        local btn = charScroll:Add("DButton")
        btn:Dock(TOP) btn:SetTall(32) btn:DockMargin(2, 2, 2, 0)
        btn:SetText("") btn._char = char btn._sel = false

        function btn:Paint(w, h)
            local bg = self._sel and C.sel or (self.Hovered and C.hov or (i % 2 == 0 and C.row2 or C.row1))
            draw.RoundedBox(3, 0, 0, w, h, bg)
            local cy = h / 2
            draw.SimpleText(charName, "DermaDefault", 8, cy, nameColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            if badge ~= "" then
                local tw = surface.GetTextSize and (function()
                    surface.SetFont("DermaDefault")
                    local tw2 = surface.GetTextSize(charName)
                    return tw2
                end)() or 120
                draw.SimpleText(badge, "DermaDefault", 8 + tw, cy, badgeCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
        end

        function btn:DoClick()
            if IsValid(selCharBtn) then selCharBtn._sel = false selCharBtn:InvalidateLayout() end
            selCharBtn = self; self._sel = true; self:InvalidateLayout()
            selChar = self._char
            statusLbl:SetText("Cible : " .. charName)
            updateBtn()
        end
    end

    function assignBtn:DoClick()
        if not selKG or not selChar then return end
        net.Start("ARK_SAM_ExecKGTransfer")
            net.WriteString(data.targetSteamId or "")
            -- 32 bits : l'identifiant d'inventaire KG depasse 65535 avec le temps,
            -- et 16 bits le tronquait en silence vers un autre KG du joueur.
            net.WriteUInt(tonumber(selKG.id) or 0, 32)
            net.WriteInt(tonumber(selChar.ark_char_id) or 0, 32)
        net.SendToServer()
        frame:Remove()
    end
end

net.Receive("ARK_SAM_SendKGTransferData", function()
    local ok, data = pcall(net.ReadTable)
    if ok and data then openTransferKGFrame(data) end
end)

function ARK_SAM_TRANSFERKG.Open(data)
    openTransferKGFrame(data)
end


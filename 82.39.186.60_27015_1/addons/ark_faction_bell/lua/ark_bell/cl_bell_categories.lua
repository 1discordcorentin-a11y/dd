-- oink.industries
-- lua source: addons/ark_faction_bell/lua/ark_bell/cl_bell_categories.lua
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

-- CLOCHE — Client : état des catégories + panneau de gestion.
-- ───────────────────────────────────────────────────────────────

if not CLIENT then return end

ARK_BELL_CL = ARK_BELL_CL or {
    canManage     = false,
    categoryNames = {},
    onData        = nil,   -- callback posé par l'UI d'envoi pour se rafraîchir
}

-- ── Données légères (droits + noms de catégories) ──────────────
net.Receive("ARK_Bell_Data", function()
    ARK_BELL_CL.canManage = net.ReadBool()
    local n = net.ReadUInt(8)
    local names = {}
    for i = 1, n do names[i] = net.ReadString() end
    ARK_BELL_CL.categoryNames = names
    if isfunction(ARK_BELL_CL.onData) then ARK_BELL_CL.onData() end
end)

-- ── Couleurs / helpers ─────────────────────────────────────────
local C_BG       = Color(25, 25, 30, 250)
local C_HEADER   = Color(35, 35, 45, 255)
local C_PANEL    = Color(40, 40, 48, 230)
local C_ROW      = Color(50, 50, 58, 235)
local C_ROW_HOV  = Color(64, 64, 74, 245)
local C_ROW_SEL  = Color(39, 174, 96, 235)
local C_GREEN    = Color(39, 174, 96)
local C_GREEN_H  = Color(46, 204, 113)
local C_RED      = Color(192, 57, 43)
local C_RED_H    = Color(231, 76, 60)
local C_TXT      = Color(235, 235, 240)
local C_TXT_DIM  = Color(160, 160, 170)

-- Echelle responsive : MEME ratio que les polices ArkBell_* (min des 2),
-- pour que layout et texte scalent ensemble (sinon chevauchement/troncature).
local BellScale = math.min(ScrW() / 1920, ScrH() / 1080)
hook.Add("OnScreenSizeChanged", "ArkBell_Cat_Rescale", function()
    BellScale = math.min(ScrW() / 1920, ScrH() / 1080)
end)
local function R(v) return math.floor(v * BellScale) end

local function FlatButton(parent, label, baseCol, hovCol)
    local b = vgui.Create("DButton", parent)
    b:SetText("")
    b.Paint = function(self, w, h)
        draw.RoundedBox(R(6), 0, 0, w, h, self:IsHovered() and hovCol or baseCol)
        draw.SimpleText(label, "ArkBell_UILabel", w/2, h/2, C_TXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    return b
end

-- ── Panneau de gestion ─────────────────────────────────────────
local manage = { selected = nil, data = nil, frame = nil }

local function RebuildManage() end  -- forward declare

net.Receive("ARK_Bell_CatManageData", function()
    -- catégories
    local cats = {}
    local nc = net.ReadUInt(8)
    for i = 1, nc do
        local name = net.ReadString()
        local members = {}
        local nm = net.ReadUInt(8)
        for j = 1, nm do
            local sid = net.ReadString()
            local mname = net.ReadString()
            members[#members + 1] = { sid = sid, name = mname }
        end
        cats[#cats + 1] = { name = name, members = members }
    end
    -- joueurs à piocher
    local pick = {}
    local np = net.ReadUInt(8)
    for i = 1, np do
        local sid = net.ReadString()
        local name = net.ReadString()
        local grade = net.ReadString()
        pick[#pick + 1] = { sid = sid, name = name, grade = grade }
    end
    manage.data = { cats = cats, pick = pick }

    -- si la catégorie sélectionnée a disparu, on reset
    if manage.selected then
        local still = false
        for _, c in ipairs(cats) do if c.name == manage.selected then still = true break end end
        if not still then manage.selected = nil end
    end
    if IsValid(manage.frame) then RebuildManage() end
end)

local function FindCat(name)
    if not manage.data then return nil end
    for _, c in ipairs(manage.data.cats) do if c.name == name then return c end end
    return nil
end

function ARK_Bell_OpenManagePanel()
    if IsValid(manage.frame) then manage.frame:Remove() end

    local sw, sh = ScrW(), ScrH()
    BellScale = math.min(sw / 1920, sh / 1080)   -- recalcule a l'ouverture

    local frame = vgui.Create("DFrame")
    frame:SetSize(sw, sh)
    frame:SetPos(0, 0)
    frame:SetTitle("")
    frame:ShowCloseButton(false)
    frame:SetDraggable(false)
    frame:MakePopup()

    -- ECHAP referme cet ecran, par la pile d'`ark_ui`.
    --
    -- Sans cette inscription, ECHAP ouvre le menu du serveur PAR-DESSUS :
    -- le menu echap et la barre de menus interrogent `ARK_EscapeCapture`
    -- avant de s'ouvrir, et personne ne repondait pour cet ecran-ci.
    --
    -- Le garde est necessaire : `ark_ui` se charge apres la plupart des
    -- addons, mais ce code tourne a l'ouverture, donc la globale est la.
    if ARK_UI and ARK_UI.PrendreEchap then
        ARK_UI.PrendreEchap(frame, function(p) p:Remove() end)
    end
    manage.frame = frame

    local blur = Material("pp/blurscreen")
    frame.Paint = function(self, w, h)
        surface.SetDrawColor(255, 255, 255)
        surface.SetMaterial(blur)
        for i = 1, 3 do
            blur:SetFloat("$blur", i * 2); blur:Recompute()
            render.UpdateScreenEffectTexture()
            surface.DrawTexturedRect(0, 0, w, h)
        end
        surface.SetDrawColor(0, 0, 0, 160)
        surface.DrawRect(0, 0, w, h)
    end

    local mw, mh = R(820), R(540)
    local headH = R(64)
    local panel = vgui.Create("EditablePanel", frame)
    panel:SetSize(mw, mh)
    panel:Center()
    panel.Paint = function(self, w, h)
        draw.RoundedBox(R(12), 0, 0, w, h, C_BG)
        draw.RoundedBoxEx(R(12), 0, 0, w, headH, C_HEADER, true, true, false, false)
        draw.SimpleText("GESTION DES CATÉGORIES", "ArkBell_UIButton", R(28), headH / 2, C_TXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    manage.panel = panel

    local close = FlatButton(panel, "✕", C_RED, C_RED_H)
    close:SetSize(R(40), R(40)); close:SetPos(mw - R(52), R(12))
    close.DoClick = function() frame:Remove() end

    -- colonne gauche : catégories
    local leftW = R(330)
    local left = vgui.Create("DPanel", panel)
    left:SetPos(R(20), headH + R(16)); left:SetSize(leftW, mh - headH - R(36))
    left.Paint = function(self, w, h) draw.RoundedBox(R(8), 0, 0, w, h, C_PANEL) end

    local lTitle = vgui.Create("DLabel", left)
    lTitle:SetText("CATÉGORIES"); lTitle:SetFont("ArkBell_UILabel")
    lTitle:SetTextColor(C_TXT_DIM); lTitle:Dock(TOP); lTitle:DockMargin(R(14), R(10), 0, R(4)); lTitle:SetTall(R(24))

    local catScroll = vgui.Create("DScrollPanel", left)
    catScroll:Dock(FILL); catScroll:DockMargin(R(8), 0, R(8), R(8))
    manage.catScroll = catScroll

    -- création
    local createRow = vgui.Create("DPanel", left)
    createRow:Dock(BOTTOM); createRow:DockMargin(R(8), R(4), R(8), R(10)); createRow:SetTall(R(42))
    createRow.Paint = function() end
    local nameEntry = vgui.Create("DTextEntry", createRow)
    nameEntry:Dock(FILL); nameEntry:DockMargin(0, 0, R(6), 0)
    nameEntry:SetFont("ArkBell_UILabel"); nameEntry:SetUpdateOnType(true)
    nameEntry:SetPlaceholderText("Nouvelle catégorie...")
    local createBtn = FlatButton(createRow, "Créer", C_GREEN, C_GREEN_H)
    createBtn:Dock(RIGHT); createBtn:SetWide(R(96))
    createBtn.DoClick = function()
        local n = string.Trim(nameEntry:GetValue() or "")
        if n == "" then return end
        net.Start("ARK_Bell_CatCreate") net.WriteString(n) net.SendToServer()
        nameEntry:SetValue("")
    end

    -- colonne droite : membres / ajout
    local right = vgui.Create("DPanel", panel)
    right:SetPos(R(20) + leftW + R(16), headH + R(16)); right:SetSize(mw - (R(20) + leftW + R(16)) - R(20), mh - headH - R(36))
    right.Paint = function(self, w, h) draw.RoundedBox(R(8), 0, 0, w, h, C_PANEL) end
    manage.right = right

    RebuildManage()

    -- demande les données au serveur
    net.Start("ARK_Bell_CatManageRequest") net.SendToServer()
end

-- (re)construit le contenu des deux colonnes depuis manage.data
RebuildManage = function()
    if not IsValid(manage.catScroll) or not IsValid(manage.right) then return end
    local data = manage.data or { cats = {}, pick = {} }

    -- ── colonne catégories ──
    manage.catScroll:Clear()
    for _, cat in ipairs(data.cats) do
        local row = manage.catScroll:Add("DButton")
        row:Dock(TOP); row:DockMargin(R(2), 0, R(2), R(6)); row:SetTall(R(40)); row:SetText("")
        local selected = (manage.selected == cat.name)
        row.Paint = function(self, w, h)
            local col = selected and C_ROW_SEL or (self:IsHovered() and C_ROW_HOV or C_ROW)
            draw.RoundedBox(R(6), 0, 0, w, h, col)
            draw.SimpleText(cat.name, "ArkBell_UILabel", R(12), h/2, C_TXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText(#cat.members .. " membre" .. (#cat.members > 1 and "s" or ""), "ArkBell_UILabel",
                w - R(54), h/2, C_TXT_DIM, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end
        row.DoClick = function() manage.selected = cat.name; RebuildManage() end

        local del = FlatButton(row, "✕", C_RED, C_RED_H)
        del:SetSize(R(28), R(28))
        del.Think = function(self) self:SetPos(row:GetWide() - R(38), R(6)) end
        del.DoClick = function()
            net.Start("ARK_Bell_CatDelete") net.WriteString(cat.name) net.SendToServer()
            if manage.selected == cat.name then manage.selected = nil end
        end
    end
    if #data.cats == 0 then
        local empty = manage.catScroll:Add("DLabel")
        empty:Dock(TOP); empty:DockMargin(R(12), R(8), 0, 0); empty:SetTall(R(24))
        empty:SetText("Aucune catégorie. Crée-en une ci-dessous."); empty:SetFont("ArkBell_UILabel")
        empty:SetTextColor(C_TXT_DIM)
    end

    -- ── colonne droite ──
    for _, c in ipairs(manage.right:GetChildren()) do c:Remove() end
    local right = manage.right
    local cat = manage.selected and FindCat(manage.selected) or nil

    local rTitle = vgui.Create("DLabel", right)
    rTitle:SetFont("ArkBell_UILabel"); rTitle:SetTextColor(C_TXT_DIM)
    rTitle:Dock(TOP); rTitle:DockMargin(R(14), R(10), 0, R(4)); rTitle:SetTall(R(24))
    rTitle:SetText(cat and ("MEMBRES — " .. string.upper(cat.name)) or "SÉLECTIONNE UNE CATÉGORIE")

    if not cat then return end

    -- membres actuels
    local memScroll = vgui.Create("DScrollPanel", right)
    memScroll:Dock(TOP); memScroll:DockMargin(R(8), 0, R(8), R(6)); memScroll:SetTall(R(160))
    local memberSids = {}
    for _, m in ipairs(cat.members) do
        memberSids[m.sid] = true
        local row = vgui.Create("DPanel", memScroll); row:Dock(TOP); row:DockMargin(R(2), 0, R(2), R(4)); row:SetTall(R(36))
        row.Paint = function(self, w, h)
            draw.RoundedBox(R(6), 0, 0, w, h, C_ROW)
            draw.SimpleText(m.name, "ArkBell_UILabel", R(12), h/2, C_TXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        local rm = FlatButton(row, "Retirer", C_RED, C_RED_H)
        rm:Dock(RIGHT); rm:DockMargin(0, R(4), R(6), R(4)); rm:SetWide(R(86))
        rm.DoClick = function()
            net.Start("ARK_Bell_CatRemoveMember") net.WriteString(cat.name) net.WriteString(m.sid) net.SendToServer()
        end
    end
    if #cat.members == 0 then
        local e = vgui.Create("DLabel", memScroll); e:Dock(TOP); e:DockMargin(R(12), R(6), 0, 0); e:SetTall(R(22))
        e:SetText("Aucun membre."); e:SetFont("ArkBell_UILabel"); e:SetTextColor(C_TXT_DIM)
    end

    -- ajout (joueurs en ligne du village, non déjà membres)
    local addTitle = vgui.Create("DLabel", right)
    addTitle:SetFont("ArkBell_UILabel"); addTitle:SetTextColor(C_TXT_DIM)
    addTitle:Dock(TOP); addTitle:DockMargin(R(14), R(6), 0, R(4)); addTitle:SetTall(R(22))
    addTitle:SetText("AJOUTER (joueurs en ligne du village)")

    local addScroll = vgui.Create("DScrollPanel", right)
    addScroll:Dock(FILL); addScroll:DockMargin(R(8), 0, R(8), R(10))
    for _, p in ipairs(data.pick) do
        if not memberSids[p.sid] then
            local row = vgui.Create("DPanel", addScroll); row:Dock(TOP); row:DockMargin(R(2), 0, R(2), R(4)); row:SetTall(R(36))
            row.Paint = function(self, w, h)
                draw.RoundedBox(R(6), 0, 0, w, h, C_ROW)
                draw.SimpleText(p.name, "ArkBell_UILabel", R(12), h/2, C_TXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                if p.grade ~= "" then
                    draw.SimpleText(p.grade, "ArkBell_UILabel", w - R(98), h/2, C_TXT_DIM, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                end
            end
            local add = FlatButton(row, "Ajouter", C_GREEN, C_GREEN_H)
            add:Dock(RIGHT); add:DockMargin(0, R(4), R(6), R(4)); add:SetWide(R(86))
            add.DoClick = function()
                net.Start("ARK_Bell_CatAddMember") net.WriteString(cat.name) net.WriteString(p.sid) net.SendToServer()
            end
        end
    end
end

print("[Arkaïa Bell] Catégories (client) chargées.")


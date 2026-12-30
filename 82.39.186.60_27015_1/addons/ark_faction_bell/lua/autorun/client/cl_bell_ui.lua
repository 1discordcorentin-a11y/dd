-- oink.industries
-- lua source: addons/ark_faction_bell/lua/autorun/client/cl_bell_ui.lua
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

-- CLOCHE — UI d'envoi : message + ciblage (tout le village / par grade /
-- catégorie). Le filtrage des destinataires est fait SERVEUR (ce ciblage
-- n'est qu'une intention, jamais une liste de joueurs côté client).
-- ───────────────────────────────────────────────────────────────

-- Couleurs fixes des Paint, creees une fois au chargement au lieu d'un Color() neuf a chaque image
-- (09/12/2026, FPS ; outil hisser_couleurs.py du labo fps_menus).
local _CP = { Color(25, 25, 30, 252), Color(35, 35, 45, 255), Color(0, 0, 0, 90), Color(45, 45, 52, 235) }

if not CLIENT then return end

-- Police du titre : Reggae One (licence libre OFL), livree par l'article Workshop 10.
-- Sous Linux une police se demande par son fichier, ailleurs par son nom.
local POLICE = system.IsLinux() and "arkaia_reggae_one.ttf" or "Arkaia Reggae"

-- Polices proportionnelles a l'ecran (min des deux ratios = tient toujours).
local function CreateBellUIFonts()
    local s = math.min(ScrW() / 1920, ScrH() / 1080)
    surface.CreateFont("ArkBell_UITitle",  { font = POLICE, size = math.floor(36 * s), weight = 800, antialias = true })
    surface.CreateFont("ArkBell_UILabel",  { font = POLICE, size = math.floor(20 * s), weight = 500, antialias = true })
    surface.CreateFont("ArkBell_UIButton", { font = POLICE, size = math.floor(24 * s), weight = 800, antialias = true })
    surface.CreateFont("ArkBell_UIChip",   { font = POLICE, size = math.floor(17 * s), weight = 600, antialias = true })
end
CreateBellUIFonts()
hook.Add("OnScreenSizeChanged", "ArkBell_RefreshUIFonts", CreateBellUIFonts)

local utf8_upper_map = {
    ["é"]="É",["è"]="È",["ê"]="Ê",["ë"]="Ë",["à"]="À",["â"]="Â",["ä"]="Ä",
    ["î"]="Î",["ï"]="Ï",["ô"]="Ô",["ö"]="Ö",["û"]="Û",["ù"]="Ù",["ü"]="Ü",["ç"]="Ç",
}
local function SafeUpper(str)
    if not str then return "" end
    local s = string.upper(str)
    for k, v in pairs(utf8_upper_map) do s = string.gsub(s, k, v) end
    return s
end

local C_TXT     = Color(235, 235, 240)
local C_TXT_DIM = Color(160, 160, 170)
local C_CHIP    = Color(52, 52, 60, 235)
local C_CHIP_H  = Color(70, 70, 80, 245)
local C_CHIP_ON = Color(39, 174, 96, 240)

net.Receive("ARK_Bell_OpenUI", function()
    local faction = net.ReadString()
    local sw, sh = ScrW(), ScrH()
    local S = math.min(sw / 1920, sh / 1080)
    local function R(v) return math.floor(v * S) end   -- echelle layout (= echelle polices)

    -- intention de ciblage (validée serveur)
    local selMode    = 0          -- 0 = village | 1 = grades | 2 = catégorie
    local selGrades  = {}         -- set de clés de grade
    local selCat     = nil

    local frame = vgui.Create("DFrame")
    frame:SetSize(sw, sh); frame:SetPos(0, 0)
    frame:SetTitle(""); frame:SetDraggable(false); frame:ShowCloseButton(false)
    frame:MakePopup(); frame:SetAlpha(0); frame:AlphaTo(255, 0.35, 0)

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

    local blur = Material("pp/blurscreen")
    frame.Paint = function(self, w, h)
        surface.SetDrawColor(255, 255, 255); surface.SetMaterial(blur)
        for i = 1, 3 do
            blur:SetFloat("$blur", i * 2); blur:Recompute()
            render.UpdateScreenEffectTexture()
            surface.DrawTexturedRect(0, 0, w, h)
        end
        surface.SetDrawColor(0, 0, 0, 150); surface.DrawRect(0, 0, w, h)
    end
    local function CloseUI() frame:AlphaTo(0, 0.25, 0, function() if IsValid(frame) then frame:Remove() end end) end

    local menuW, menuH = R(700), R(440)
    local headH = R(84)
    local menu = vgui.Create("EditablePanel", frame)
    menu:SetSize(menuW, menuH); menu:Center()
    menu.Paint = function(self, w, h)
        draw.RoundedBox(R(12), 0, 0, w, h, _CP[1])
        draw.RoundedBoxEx(R(12), 0, 0, w, headH, _CP[2], true, true, false, false)
        surface.SetDrawColor(255, 255, 255, 25); surface.DrawRect(R(30), headH, w - R(60), 1)
    end

    local title = vgui.Create("DLabel", menu)
    title:SetText((faction == "Shinobu" and "CLOCHE DU CLAN " or "CLOCHE DE ") .. SafeUpper(faction)); title:SetFont("ArkBell_UITitle")
    title:SetTextColor(C_TXT); title:SetPos(0, R(18)); title:SetSize(menuW, R(40)); title:SetContentAlignment(5)
    local subtitle = vgui.Create("DLabel", menu)
    subtitle:SetText("DIFFUSER UNE ANNONCE"); subtitle:SetFont("ArkBell_UIChip")
    subtitle:SetTextColor(C_TXT_DIM); subtitle:SetPos(0, R(56)); subtitle:SetSize(menuW, R(22)); subtitle:SetContentAlignment(5)

    -- ── Sélecteur de cible (segmenté) ──────────────────────────
    local segY = R(100)
    local estClan = faction == "Shinobu"   -- cloche de clan : tout le clan recoit, pas de ciblage
    local segLabels = { [0] = estClan and "Tout le clan" or "Tout le village", [1] = "Par grade", [2] = "Catégorie" }
    local segBtns = {}
    local areaContainer
    local function RebuildArea() end  -- forward

    local function MakeSeg(i, x, wseg)
        local b = vgui.Create("DButton", menu)
        b:SetText(""); b:SetPos(x, segY); b:SetSize(wseg, R(38))
        b.Paint = function(self, w, h)
            local on = (selMode == i)
            draw.RoundedBox(R(8), 0, 0, w, h, on and C_CHIP_ON or (self:IsHovered() and C_CHIP_H or C_CHIP))
            draw.SimpleText(segLabels[i], "ArkBell_UIChip", w/2, h/2, C_TXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        b.DoClick = function() selMode = i; RebuildArea() end
        segBtns[i] = b
    end
    local segGap = R(8)
    local segW = (menuW - R(60) - segGap * 2) / 3
    if estClan then
        MakeSeg(0, R(30), menuW - R(60))
    else
        MakeSeg(0, R(30), segW)
        MakeSeg(1, R(30) + segW + segGap, segW)
        MakeSeg(2, R(30) + (segW + segGap) * 2, segW)
    end

    -- ── Zone conditionnelle (chips de grade / dropdown catégorie) ─
    areaContainer = vgui.Create("DPanel", menu)
    areaContainer:SetPos(R(30), segY + R(48)); areaContainer:SetSize(menuW - R(60), R(120))
    areaContainer.Paint = function(self, w, h) draw.RoundedBox(R(8), 0, 0, w, h, _CP[3]) end

    RebuildArea = function()
        for _, c in ipairs(areaContainer:GetChildren()) do c:Remove() end

        if selMode == 0 then
            local l = vgui.Create("DLabel", areaContainer)
            l:Dock(FILL); l:SetContentAlignment(5); l:SetFont("ArkBell_UILabel")
            l:SetTextColor(C_TXT_DIM); l:SetText(estClan and "L'annonce sera visible par tout le clan." or "L'annonce sera visible par tout le village.")

        elseif selMode == 1 then
            local layout = vgui.Create("DIconLayout", areaContainer)
            layout:Dock(FILL); layout:DockMargin(R(8), R(8), R(8), R(8)); layout:SetSpaceX(R(6)); layout:SetSpaceY(R(6))
            for _, g in ipairs(ARK_BELL_GRADES or {}) do
                surface.SetFont("ArkBell_UIChip")
                local tw = surface.GetTextSize(g.label)
                local chip = layout:Add("DButton")
                chip:SetSize(tw + R(26), R(32)); chip:SetText("")
                chip.Paint = function(self, w, h)
                    local on = selGrades[g.key]
                    draw.RoundedBox(R(15), 0, 0, w, h, on and C_CHIP_ON or (self:IsHovered() and C_CHIP_H or C_CHIP))
                    draw.SimpleText(g.label, "ArkBell_UIChip", w/2, h/2, C_TXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                end
                chip.DoClick = function() selGrades[g.key] = (not selGrades[g.key]) or nil end
            end

        elseif selMode == 2 then
            local names = ARK_BELL_CL and ARK_BELL_CL.categoryNames or {}
            if #names == 0 then
                local l = vgui.Create("DLabel", areaContainer)
                l:Dock(FILL); l:SetContentAlignment(5); l:SetFont("ArkBell_UILabel")
                l:SetTextColor(C_TXT_DIM); l:SetText("Aucune catégorie. (Bouton « Gérer » si tu y as droit.)")
            else
                local combo = vgui.Create("DComboBox", areaContainer)
                combo:SetPos(R(14), R(40)); combo:SetSize(areaContainer:GetWide() - R(28), R(38))
                combo:SetFont("ArkBell_UILabel"); combo:SetTextColor(C_TXT)
                combo:SetValue(selCat or "Choisir une catégorie...")
                combo.Paint = function(self, w, h) draw.RoundedBox(R(6), 0, 0, w, h, C_CHIP) end
                for _, n in ipairs(names) do combo:AddChoice(n, n) end
                combo.OnSelect = function(_, _, _, data) selCat = data end
            end
        end
    end
    RebuildArea()

    -- ── Message ────────────────────────────────────────────────
    local entryPanel = vgui.Create("DPanel", menu)
    entryPanel:SetPos(R(30), segY + R(178)); entryPanel:SetSize(menuW - R(60), R(56))
    entryPanel.Paint = function(self, w, h) draw.RoundedBox(R(6), 0, 0, w, h, _CP[4]) end

    local textEntry = vgui.Create("DTextEntry", entryPanel)
    textEntry:Dock(FILL); textEntry:DockMargin(R(14), R(5), R(14), R(5)); textEntry:SetFont("ArkBell_UILabel")
    textEntry:SetDrawBackground(false); textEntry:SetTextColor(C_TXT); textEntry:SetCursorColor(C_TXT)
    textEntry:SetPlaceholderText("Écrivez votre message ici..."); textEntry:RequestFocus()

    local counter = vgui.Create("DLabel", menu)
    counter:SetText("0 / 200"); counter:SetFont("ArkBell_UIChip")
    counter:SetPos(R(30), segY + R(238)); counter:SetSize(menuW - R(60), R(20)); counter:SetContentAlignment(6)
    counter:SetTextColor(C_TXT_DIM)
    textEntry.OnTextChanged = function(self)
        local len = string.len(self:GetValue())
        counter:SetText(len .. " / 200")
        counter:SetTextColor(len > 200 and Color(255, 80, 80) or C_TXT_DIM)
    end

    -- ── Boutons ────────────────────────────────────────────────
    local function DoSend()
        local message = textEntry:GetValue()
        if string.Trim(message) == "" then return end

        net.Start("ARK_Bell_SendMessage")
            net.WriteString(message)
            net.WriteUInt(selMode, 2)
            if selMode == 1 then
                local keys = {}
                for k in pairs(selGrades) do keys[#keys + 1] = k end
                net.WriteUInt(#keys, 8)
                for _, k in ipairs(keys) do net.WriteString(k) end
            elseif selMode == 2 then
                net.WriteString(selCat or "")
            end
        net.SendToServer()
        CloseUI()
    end
    textEntry.OnEnter = DoSend

    local btnY = menuH - R(66)
    local btnH = R(46)
    local btnW = R(160)

    -- Gérer les catégories (visible seulement si autorisé)
    local manageBtn = vgui.Create("DButton", menu)
    manageBtn:SetPos(R(30), btnY); manageBtn:SetSize(R(246), btnH); manageBtn:SetText("")
    manageBtn:SetVisible(not estClan and ARK_BELL_CL and ARK_BELL_CL.canManage or false)
    manageBtn.Paint = function(self, w, h)
        draw.RoundedBox(R(8), 0, 0, w, h, self:IsHovered() and Color(120, 90, 200) or Color(98, 72, 168))
        draw.SimpleText("GÉRER LES CATÉGORIES", "ArkBell_UIChip", w/2, h/2, C_TXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    manageBtn.DoClick = function() if ARK_Bell_OpenManagePanel then ARK_Bell_OpenManagePanel() end end

    local btnSend = vgui.Create("DButton", menu)
    btnSend:SetPos(menuW - R(30) - btnW, btnY); btnSend:SetSize(btnW, btnH); btnSend:SetText("")
    btnSend.Paint = function(self, w, h)
        draw.RoundedBox(R(8), 0, 0, w, h, self:IsHovered() and Color(46, 204, 113) or Color(39, 174, 96))
        draw.SimpleText("DIFFUSER", "ArkBell_UIButton", w/2, h/2, C_TXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    btnSend.DoClick = DoSend

    local btnCancel = vgui.Create("DButton", menu)
    btnCancel:SetPos(menuW - R(30) - btnW - R(12) - btnW, btnY); btnCancel:SetSize(btnW, btnH); btnCancel:SetText("")
    btnCancel.Paint = function(self, w, h)
        draw.RoundedBox(R(8), 0, 0, w, h, self:IsHovered() and Color(231, 76, 60) or Color(192, 57, 43))
        draw.SimpleText("ANNULER", "ArkBell_UIButton", w/2, h/2, C_TXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    btnCancel.DoClick = CloseUI

    -- Rafraîchit (droits + catégories) quand la data serveur arrive
    ARK_BELL_CL = ARK_BELL_CL or {}
    ARK_BELL_CL.onData = function()
        if not IsValid(manageBtn) then return end
        manageBtn:SetVisible(not estClan and ARK_BELL_CL.canManage or false)
        if selMode == 2 then RebuildArea() end
    end
    net.Start("ARK_Bell_RequestData") net.SendToServer()

    frame.OnRemove = function() if ARK_BELL_CL then ARK_BELL_CL.onData = nil end end
end)

print("[Arkaïa Bell] Input UI loaded.")


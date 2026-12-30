-- oink.industries
-- lua source: addons/ark_police/lua/ark_police/cl_police_dialogue.lua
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

-- Dépôt de plainte à l'accueil : conversation avec le greffier Hansuke
-- (bulles de dialogue, IA côté serveur) avec bascule formulaire à tout
-- moment (et d'office si l'IA est indisponible).

local UI = ARK_POLICE_UI

local dlgFrame = nil

local function AddBubble(scroll, who, text, isNPC)
    local RSX, RSY = UI.RSX, UI.RSY
    local wrap = vgui.Create("DPanel", scroll)
    wrap:Dock(TOP)
    wrap:DockMargin(isNPC and RSX(6) or RSX(120), RSY(4), isNPC and RSX(120) or RSX(6), RSY(4))
    wrap.Paint = function(self, w, h)
        UI.Draw(12, 0, 0, w, h, isNPC and UI.PANEL_INNER or UI.ACCENT_DIM)
        draw.SimpleText(who, "ArkPolice_Small", RSX(14), RSY(14),
            isNPC and UI.GOLD or UI.ACCENT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    local lbl = vgui.Create("DLabel", wrap)
    lbl:SetFont("ArkPolice_Body")
    lbl:SetTextColor(UI.TEXT_WHITE)
    lbl:SetWrap(true)
    lbl:SetAutoStretchVertical(true)
    lbl:SetText(text)
    lbl:Dock(TOP)
    lbl:DockMargin(RSX(14), RSY(26), RSX(12), RSY(10))
    wrap.PerformLayout = function(self)
        self:SetTall(RSY(30) + lbl:GetTall() + RSY(12))
    end
    timer.Simple(0, function()
        if IsValid(scroll) then scroll:ScrollToChild(wrap) end
    end)
    return wrap
end

-- ── Formulaire (repli / choix) ──────────────────────────────────────────────
local function BuildForm(content, faction)
    content:Clear()
    local RSX, RSY = UI.RSX, UI.RSY

    local scroll = vgui.Create("DScrollPanel", content)
    scroll:Dock(FILL)
    UI.StyleScroll(scroll)

    local function Label(txt)
        local l = scroll:Add("DLabel")
        l:Dock(TOP); l:SetTall(RSY(26)); l:DockMargin(RSX(4), RSY(8), 0, RSY(2))
        l:SetFont("ArkPolice_Section"); l:SetTextColor(UI.ACCENT); l:SetText(txt)
    end

    local intro = scroll:Add("DLabel")
    intro:Dock(TOP); intro:SetTall(RSY(40)); intro:DockMargin(RSX(4), 0, RSX(4), RSY(4))
    intro:SetFont("ArkPolice_Small"); intro:SetTextColor(UI.TEXT_DIM); intro:SetWrap(true)
    intro:SetText("Registre des plaintes. Renseignez les faits avec précision : la police n'enquêtera que sur ce qui est écrit ici.")

    Label("Suspect (nom déclaré, \"Inconnu\" accepté)")
    local suspectPnl, suspectEntry = UI.MakeEntry(scroll, "Ex : Kaito du clan Ren, ou Inconnu", false)
    suspectPnl:Dock(TOP); suspectPnl:SetTall(RSY(40)); suspectPnl:DockMargin(RSX(4), 0, RSX(6), 0)

    Label("Faits reprochés")
    local crimePnl, crimeEntry = UI.MakeEntry(scroll, "Ex : Vol de marchandises au marché", false)
    crimePnl:Dock(TOP); crimePnl:SetTall(RSY(40)); crimePnl:DockMargin(RSX(4), 0, RSX(6), 0)

    Label("Témoignage détaillé (quoi, où, quand, indices)")
    local testiPnl, testiEntry = UI.MakeEntry(scroll, "Racontez ce que vous avez vu...", true)
    testiPnl:Dock(TOP); testiPnl:SetTall(RSY(150)); testiPnl:DockMargin(RSX(4), 0, RSX(6), 0)

    local submit = UI.MakeButton(scroll, "DÉPOSER LA PLAINTE", UI.ACCENT, UI.ACCENT_HOVER)
    submit:Dock(TOP); submit:SetTall(RSY(44)); submit:DockMargin(RSX(4), RSY(16), RSX(6), 0)
    submit.DoClick = function()
        local crime = string.Trim(crimeEntry:GetValue() or "")
        local testi = string.Trim(testiEntry:GetValue() or "")
        if crime == "" or testi == "" then
            Derma_Message("Précisez au minimum les faits et votre témoignage.", "KEISATSU", "OK")
            return
        end
        net.Start("ArkPolice_DlgForm")
            net.WriteString(faction)
            net.WriteString(string.sub(suspectEntry:GetValue() or "", 1, 220))
            net.WriteString(string.sub(crime, 1, 220))
            net.WriteString(string.sub(testi, 1, 700))
        net.SendToServer()
        if IsValid(dlgFrame) then dlgFrame:Close() end
    end
end

-- ── Conversation IA ─────────────────────────────────────────────────────────
local function BuildChat(content, faction)
    content:Clear()
    local RSX, RSY = UI.RSX, UI.RSY

    local scroll = vgui.Create("DScrollPanel", content)
    scroll:Dock(FILL)
    UI.StyleScroll(scroll)

    local bottom = vgui.Create("DPanel", content)
    bottom:Dock(BOTTOM)
    bottom:SetTall(RSY(48))
    bottom:DockMargin(0, RSY(10), 0, 0)
    bottom.Paint = function() end

    local formBtn = UI.MakeButton(bottom, "Formulaire", UI.CARD_BG, UI.CARD_HOVER, "ArkPolice_Small")
    formBtn:Dock(LEFT)
    formBtn:SetWide(RSX(120))
    formBtn:DockMargin(0, RSY(4), RSX(8), RSY(4))
    formBtn.DoClick = function()
        BuildForm(content, faction)
    end

    local sendBtn = UI.MakeButton(bottom, "Parler", UI.ACCENT, UI.ACCENT_HOVER, "ArkPolice_Small")
    sendBtn:Dock(RIGHT)
    sendBtn:SetWide(RSX(110))
    sendBtn:DockMargin(RSX(8), RSY(4), 0, RSY(4))

    local entryPnl, entry = UI.MakeEntry(bottom, "Votre réponse au greffier...", false)
    entryPnl:Dock(FILL)
    entryPnl:DockMargin(0, RSY(4), 0, RSY(4))

    local waiting = false
    local waitBubble = nil
    local myName = LocalPlayer():GetNWString("CharacterName", "Vous")

    local function Send()
        if waiting then return end
        local txt = string.Trim(entry:GetValue() or "")
        if txt == "" then return end
        entry:SetValue("")
        AddBubble(scroll, myName, txt, false)
        net.Start("ArkPolice_DlgSay")
            net.WriteString(string.sub(txt, 1, 220))
        net.SendToServer()
        waiting = true
        waitBubble = AddBubble(scroll, "Hansuke", "· · ·  (il gratte son registre)", true)

        -- Filet de sécurité : au-delà du timeout serveur, on débloque la saisie
        -- plutôt que de laisser le joueur devant une bulle d'attente éternelle.
        timer.Simple(30, function()
            if not IsValid(dlgFrame) or not waiting then return end
            waiting = false
            if IsValid(waitBubble) then waitBubble:Remove() waitBubble = nil end
            if IsValid(scroll) then
                AddBubble(scroll, "Hansuke", "(Il ne répond plus... utilisez le registre.)", true)
            end
        end)
    end
    sendBtn.DoClick = Send
    entry.OnEnter = Send

    dlgFrame.OnNPCLine = function(text, done, toForm)
        if not IsValid(scroll) then return end   -- passé au formulaire entre-temps
        waiting = false
        if IsValid(waitBubble) then waitBubble:Remove() waitBubble = nil end
        AddBubble(scroll, "Hansuke", text, true)
        if toForm then
            timer.Simple(1.2, function()
                if IsValid(content) and IsValid(dlgFrame) then BuildForm(content, faction) end
            end)
        elseif done then
            entry:SetEnabled(false)
            sendBtn:SetEnabled(false)
            surface.PlaySound("ui/buttonclickrelease.wav")
        end
    end

    AddBubble(scroll, "Hansuke",
        "Hm ? Encore une affaire... Assieds-toi. Nom du fautif, les faits, ton témoignage — dans l'ordre, et sans me faire perdre mon encre. Qui viens-tu dénoncer ?", true)
    entry:RequestFocus()
end

local function OpenDialogue(faction, aiOk)
    if IsValid(dlgFrame) then dlgFrame:Remove() end
    local RSX, RSY = UI.RSX, UI.RSY
    local fw, fh = RSX(770), RSY(650)
    local fr, content = UI.Frame("KEISATSU — DÉPÔT DE PLAINTE", "Poste de " .. tostring(faction), fw, fh)
    dlgFrame = fr

    if aiOk then
        BuildChat(content, faction)
    else
        BuildForm(content, faction)
    end
end

net.Receive("ArkPolice_OpenDialogue", function()
    local faction = net.ReadString()
    local aiOk = net.ReadBool()
    OpenDialogue(faction, aiOk)
end)

net.Receive("ArkPolice_DlgLine", function()
    local text = net.ReadString()
    local done = net.ReadBool()
    local toForm = net.ReadBool()
    if not IsValid(dlgFrame) or not dlgFrame.OnNPCLine then return end
    dlgFrame.OnNPCLine(text, done, toForm)
end)


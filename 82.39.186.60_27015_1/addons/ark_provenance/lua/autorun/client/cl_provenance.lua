-- oink.industries
-- lua source: addons/ark_provenance/lua/autorun/client/cl_provenance.lua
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

-- La fenêtre « D'OÙ VIENS-TU ? » (voir sh_provenance.lua).
--
-- ELLE ATTEND SON TOUR. Le serveur la demande au choix du personnage ; elle ne
-- s'ouvre que lorsque l'arrivée est finie et l'écran libre depuis un instant :
-- gazette refermée, avertissement passé, aucun menu, aucune cinématique.
--
-- ELLE NE PREND PAS LE CLAVIER : le joueur peut parler pendant qu'elle est
-- ouverte. Seul le champ de « Autre » le reprend, le temps de la saisie.
--
-- ARK_UI se charge après cet addon : il n'est lu qu'à l'ouverture.

local P = ARK_PROVENANCE

local ECRANS = {
    "ARK_CharacterSelectMenu", "ARK_CharacterCreator", "ARK_PersistentBG",
    "ARK_LoadingScreen", "ARK_CharSelectBlackout", "ARK_AnimatorMenu",
}
local CALME = 1.5          -- secondes d'écran libre avant d'apparaître

local attend = false       -- le serveur a posé la question
local libreDepuis = nil
local carte, voile

local function EcranLibre()
    if _G.ARK_CINEMA_ACTIVE then return false end
    if _G.ARK_JournalOccupe and _G.ARK_JournalOccupe() then return false end
    if _G.ARK_PlanningOccupe and _G.ARK_PlanningOccupe() then return false end
    for i = 1, #ECRANS do
        if IsValid(_G[ECRANS[i]]) then return false end
    end
    if ARK_MENU and ARK_MENU.IsAnyOpen and ARK_MENU:IsAnyOpen() then return false end
    if ARK_QTE and ARK_QTE.IsActive and ARK_QTE.IsActive() then return false end
    if gui.IsGameUIVisible() or vgui.CursorVisible() then return false end
    local lp = LocalPlayer()
    return IsValid(lp) and lp:Alive()
end

local function Fermer()
    if IsValid(carte) then carte:Remove() end
    if IsValid(voile) then voile:Remove() end
    carte, voile = nil, nil
end

local function Envoyer(id, texte)
    net.Start(P.NET_REPONSE)
    net.WriteString(id)
    net.WriteString(P.Nettoyer(texte or ""))
    net.SendToServer()
end

local function Ouvrir()
    local UI = ARK_UI
    if not UI or IsValid(carte) then return false end
    local S = UI.S

    -- Géométrie, en unités 1080p (UI.S met à l'échelle de l'écran).
    local W, PAD, GAP, BH, LIG = 780, 40, 14, 58, 12
    local Y_GRILLE = 186
    local BW = (W - 2 * PAD - GAP) / 2
    local Y_AUTRE = Y_GRILLE + 2 * (BH + LIG)
    local Y_PIED = Y_AUTRE + BH + 40
    local H = Y_PIED + 40 + 24

    voile = vgui.Create("EditablePanel")
    voile:SetSize(ScrW(), ScrH())
    voile:SetPos(0, 0)
    voile:MakePopup()
    voile:SetKeyboardInputEnabled(false)
    voile.Born = SysTime()
    voile.Paint = function(self, w, h)
        local k = math.Clamp((SysTime() - self.Born) / 0.25, 0, 1)
        surface.SetDrawColor(UI.C(UI.BG, 110 * k))
        surface.DrawRect(0, 0, w, h)
    end

    carte = vgui.Create("EditablePanel")
    carte:SetSize(S(W), S(H))
    carte:Center()
    carte:MakePopup()
    carte:SetKeyboardInputEnabled(false)
    carte.Born = SysTime()
    carte.Accent = UI.GOLD
    local ici = carte

    -- OBLIGATOIRE (19/12) : ÉCHAP est pris et ne ferme rien ; seule une réponse ferme.
    UI.PrendreEchap(carte, function() end)

    carte.Paint = function(self, w, h)
        local k = UI.EaseOut(math.Clamp((SysTime() - self.Born) / 0.25, 0, 1))
        local off = (1 - k) * S(10)
        UI.Shadow(S(UI.R.lg), 0, off, w, h, UI.C(UI.SHADOW, 220 * k), S(36), S(48))
        UI.Draw(S(UI.R.lg), 0, off, w, h, UI.GOLD)
        UI.Draw(S(UI.R.lg), 0, off + S(4), w, h - S(4), UI.SURFACE)
        UI.Out(S(UI.R.lg), 0, off, w, h, UI.BORDER, 1)

        if self.Merci then
            local m = 1 - math.Clamp((SysTime() - self.Merci - 1.1) / 0.4, 0, 1)
            draw.SimpleText("MERCI !", UI.F("Display"), w * 0.5, h * 0.44, UI.C(UI.GOLD, 255 * m),
                TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            draw.SimpleText("Bon jeu sur Arkaïa.", UI.F("Body"), w * 0.5, h * 0.44 + S(44),
                UI.C(UI.MUTED, 255 * m), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            return
        end

        draw.SimpleText("NOUVEAU SUR ARKAÏA", UI.F("Tiny"), S(PAD), off + S(34), UI.GOLD)
        draw.SimpleText("D'OÙ VIENS-TU ?", UI.F("Display"), S(PAD), off + S(52), UI.TEXT)
        draw.SimpleText("Un clic pour nous dire comment tu as connu le serveur.", UI.F("Body"),
            S(PAD), off + S(110), UI.MUTED)
        draw.SimpleText("Ça nous aide à savoir ce qui fait venir les nouveaux joueurs.", UI.F("Body"),
            S(PAD), off + S(138), UI.MUTED)

        UI.Sep(S(24), off + S(Y_PIED - 16), w - S(48))
        if self.Erreur and SysTime() - self.Erreur < 4 then
            draw.SimpleText("Écris au moins " .. P.TEXTE_MIN .. " caractères.", UI.F("Small"),
                S(PAD), off + S(Y_AUTRE + BH + 14), UI.DANGER, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        draw.SimpleText("Réponse obligatoire · une seule fois · seule l'équipe la voit", UI.F("Tiny"),
            S(PAD), off + S(Y_PIED + 20), UI.DIM, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    local boutons = {}

    local function Merci()
        ici.Merci = SysTime()
        for _, b in ipairs(ici:GetChildren()) do b:SetVisible(false) end
        surface.PlaySound("buttons/button17.wav")
        timer.Simple(1.5, Fermer)
    end

    local function Choix(c, x, y, w)
        local b = vgui.Create("DButton", carte)
        b:SetText("")
        b:SetPos(S(x), S(y))
        b:SetSize(S(w), S(BH))
        b.Hover = 0
        b.Paint = function(self, bw, bh)
            self.Hover = UI.Approach(self.Hover, self:IsHovered() and 1 or 0, FrameTime(), 14)
            UI.Draw(S(UI.R.md), 0, 0, bw, bh, UI.Mix(UI.SURFACE_2, UI.SURFACE_3, self.Hover))
            UI.Out(S(UI.R.md), 0, 0, bw, bh, UI.Mix(UI.BORDER, UI.GOLD, self.Hover), self.Hover > 0.5 and 2 or 1)
            UI.Draw(S(4), S(14), bh * 0.5 - S(7), S(14), S(14), c.couleur)
            draw.SimpleText(c.nom, UI.F("Body"), S(42), bh * 0.5, UI.TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            if self.Hover > 0.05 then
                draw.SimpleText("›", UI.F("H1"), bw - S(16), bh * 0.5, UI.C(UI.GOLD, 255 * self.Hover),
                    TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            end
        end
        boutons[c.id] = b
        return b
    end

    -- La saisie de « Autre » : un champ et ENVOYER prennent la place du bouton.
    local function OuvrirSaisie()
        local champ, envoyer
        local function Valider()
            if ici.Merci then return end
            local t = P.Nettoyer(IsValid(champ) and champ:GetValue() or "")
            if (utf8.len(t) or 0) < P.TEXTE_MIN then
                ici.Erreur = SysTime()
                surface.PlaySound("buttons/button10.wav")
                if IsValid(champ) then champ:RequestFocus() end
                return
            end
            Envoyer("autre", t)
            Merci()
        end
        champ = UI.Input(carte, "Où nous as-tu trouvés ?", { host = carte, h = BH, onEnter = Valider })
        champ:SetPos(S(PAD), S(Y_AUTRE))
        champ:SetSize(S(W - 2 * PAD - 150 - GAP), S(BH))
        -- borne de saisie : le serveur nettoie et borne de toute façon
        champ.OnChange = function(self)
            local v = self:GetValue()
            if (utf8.len(v) or #v) > P.TEXTE_MAX then
                local coupe = P.Nettoyer(v)
                self:SetText(coupe)
                self:SetCaretPos(utf8.len(coupe) or #coupe)
            end
        end
        envoyer = UI.Button(carte, "ENVOYER", { style = "primary", h = BH, onClick = Valider })
        envoyer:SetPos(S(W - PAD - 150), S(Y_AUTRE))
        envoyer:SetSize(S(150), S(BH))
        champ:RequestFocus()
    end

    local i = 0
    for _, c in ipairs(P.CHOIX) do
        if c.texte then
            local b = Choix(c, PAD, Y_AUTRE, W - 2 * PAD)
            b.DoClick = function(self)
                if ici.Merci then return end
                surface.PlaySound("ui/buttonclickrelease.wav")
                self:Remove()
                OuvrirSaisie()
            end
        else
            local col, lig = i % 2, math.floor(i / 2)
            local b = Choix(c, PAD + col * (BW + GAP), Y_GRILLE + lig * (BH + LIG), BW)
            b.DoClick = function()
                if ici.Merci then return end
                Envoyer(c.id)
                Merci()
            end
            i = i + 1
        end
    end

    carte:MoveToFront()
    surface.PlaySound("ui/buttonclick.wav")
    return true
end

local function Essayer()
    if not attend then timer.Remove("ARK_Provenance_Attente") return end
    if not EcranLibre() then libreDepuis = nil return end
    libreDepuis = libreDepuis or RealTime()
    if RealTime() - libreDepuis < CALME then return end
    if Ouvrir() then
        attend = false
        timer.Remove("ARK_Provenance_Attente")
    end
end

net.Receive(P.NET_DEMANDER, function()
    attend, libreDepuis = true, nil
    timer.Create("ARK_Provenance_Attente", 0.5, 0, Essayer)
end)


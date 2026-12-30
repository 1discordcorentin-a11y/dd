-- oink.industries
-- lua source: addons/ark_avertissements/lua/autorun/client/cl_avertissements.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

--  L'écran « Avertissement » (voir sv_avertissements.lua).
--
--  Une petite carte centrée : le numéro de l'avertissement, le motif, qui l'a
--  donné et quand, la règle du 3e avertissement. Elle ne se ferme QUE par son
--  bouton, actif au bout de 3 s : ni ÉCHAP ni clic à côté. Le clic part au
--  serveur, qui note la lecture pour le hub.
--
--  ELLE ATTEND SON TOUR, comme la question de provenance : l'arrivée finie,
--  gazette refermée, aucun menu ni cinématique, l'écran libre depuis un instant.
--  Plusieurs avertissements en attente passent l'un après l'autre.
--
--  Le clavier reste au jeu (le joueur peut parler). ARK_UI se charge après cet
--  addon : il n'est lu qu'à l'ouverture. Tous les textes et mesures sont
--  calculés à l'ouverture ; le Paint ne fait que dessiner.

local NET_AFFICHER = "ARK_Avert_Afficher"
local NET_RETIRER  = "ARK_Avert_Retirer"
local NET_LU       = "ARK_Avert_Lu"

local CALME   = 1.5   -- secondes d'écran libre avant d'apparaître
local ATTENTE = 3     -- secondes avant que le bouton réponde
local LIGNES_MOTIF = 8     -- assez pour les 400 octets que le serveur laisse passer

local ECRANS = {
    "ARK_CharacterSelectMenu", "ARK_CharacterCreator", "ARK_PersistentBG",
    "ARK_LoadingScreen", "ARK_CharSelectBlackout", "ARK_AnimatorMenu",
}

local attente = {}     -- écrans reçus, dans l'ordre
local connus = {}      -- [id] = true : déjà reçu cette session
local carte, voile, courant
local libreDepuis

-- couleurs scratch : aucune allocation dans un Paint
local sc1 = Color(0, 0, 0)
local function C(col, a)
    sc1.r, sc1.g, sc1.b, sc1.a = col.r, col.g, col.b, a or col.a
    return sc1
end

local function EcranLibre()
    -- En écran vide (F6) il s'affiche quand même : ce mode ne sert pas à éviter un avertissement.
    if _G.ARK_CINEMA_ACTIVE and not _G.ARK_ECRAN_VIDE then return false end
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
    carte, voile, courant, libreDepuis = nil, nil, nil, nil
end

local function Ouvrir(e)
    local UI = ARK_UI
    if not UI or IsValid(carte) then return false end
    local S = UI.S

    -- Tailles en unités 1080p (UI.S suit la hauteur d'écran) : titre et compteur 42,
    -- motif 30 (Lead), « par … » et règle 21, étiquette 17, bouton 64 de haut.
    -- Carte de 920 de large. (Une taille de police GMod est une hauteur de ligne :
    -- les lettres de Poppins n'en font qu'environ 70 %, d'où rien sous 21 à lire.)
    local fTitre, fPetit = UI.F("Display"), UI.F("Small")
    local fMotif = UI.Fonts and UI.Fonts.Lead and UI.F("Lead") or UI.F("BodyB")

    -- Le 2e avertissement, ou un avertissement rapproché : la règle passe au rouge.
    local fort = e.rapproche or e.numero >= 2
    local accent = fort and UI.DANGER or UI.WARN
    local fSous = UI.F("Body")
    local fRegle = fort and UI.F("BodyB") or UI.F("Body")

    local W, PAD = S(920), S(48)
    local larg = W - 2 * PAD

    -- ── Textes, une fois ──
    local motif = UI.Wrap(e.motif, fMotif, larg)
    for i = 1, #motif do motif[i] = UI.Clip(motif[i], fMotif, larg) end   -- un mot plus long que la carte
    if #motif > LIGNES_MOTIF then
        for i = #motif, LIGNES_MOTIF + 1, -1 do motif[i] = nil end
        motif[LIGNES_MOTIF] = UI.Clip(motif[LIGNES_MOTIF] .. " ...", fMotif, larg)
    end
    local regle = UI.Wrap(string.format(
        "Au %de avertissement — ou au 2e en moins de 7 jours — une sanction est obligatoire.", e.seuil),
        fRegle, larg - S(40))
    local sous = "par " .. e.auteur
    if e.le > 0 then
        sous = sous .. " · le " .. os.date("%d/%m/%Y", e.le) .. " à " .. os.date("%H:%M", e.le)
    end
    sous = UI.Clip(sous, fSous, larg)
    local num, sur = tostring(e.numero), " / " .. e.seuil

    surface.SetFont(fTitre)
    local wSur = surface.GetTextSize(sur)
    surface.SetFont(fMotif)
    local _, hMotif = surface.GetTextSize("Àg")
    surface.SetFont(fPetit)
    local _, hPetit = surface.GetTextSize("Àg")
    surface.SetFont(fSous)
    local _, hSous = surface.GetTextSize("Àg")
    surface.SetFont(fRegle)
    local _, hRegle = surface.GetTextSize("Àg")

    -- ── Géométrie, une fois ──
    local yTrait = S(34)
    local yTitre = yTrait + S(20)
    local baseTitre = yTitre + S(46)          -- pied du titre et du compteur
    local ySous = baseTitre + S(10)
    local yEtiq = ySous + hSous + S(24)
    local yMotif = yEtiq + hPetit + S(6)
    local pasMotif = hMotif + S(4)
    local yRegle = yMotif + #motif * pasMotif + S(26)
    local pasRegle = hRegle + S(3)
    local hBande = #regle * pasRegle + S(28)
    local yBouton = yRegle + hBande + S(30)
    local hBouton = S(64)
    local H = yBouton + hBouton + S(40)
    local rCarte = S(UI.R.lg)

    -- ── Voile : assombrit le jeu et avale les clics à côté ──
    voile = vgui.Create("EditablePanel")
    voile:SetSize(ScrW(), ScrH())
    voile:SetPos(0, 0)
    voile:MakePopup()
    voile:SetKeyboardInputEnabled(false)
    voile.Born = SysTime()
    voile.Paint = function(self, w, h)
        local k = math.Clamp((SysTime() - self.Born) / 0.25, 0, 1)
        surface.SetDrawColor(C(UI.BG, 120 * k))
        surface.DrawRect(0, 0, w, h)
    end
    -- Le voile avale les clics : il ne survit JAMAIS à sa carte, quoi qui la retire.
    voile.Think = function(self)
        if not IsValid(self.Carte) then self:Remove() end
    end

    -- ── La carte : verre fumé flouté ──
    carte = vgui.Create("EditablePanel")
    carte:SetSize(W, H)
    carte:Center()
    carte:MakePopup()
    carte:SetKeyboardInputEnabled(false)
    carte.Born = SysTime()
    voile.Carte = carte
    courant = e
    local ici = carte

    carte.Paint = function(self, w, h)
        local k = UI.EaseOut(math.Clamp((SysTime() - self.Born) / 0.25, 0, 1))
        local off = (1 - k) * S(10)
        local a = 255 * k

        UI.Shadow(rCarte, 0, off, w, h, C(UI.SHADOW, 210 * k), S(36), S(48))
        UI.Blur(0, off, w, h, nil, rCarte, rCarte, rCarte, rCarte)
        UI.Draw(rCarte, 0, off, w, h, C(UI.BG, 205 * k))
        UI.Out(rCarte, 0, off, w, h, C(UI.BORDER_2, 150 * k), 1)

        UI.Draw(S(UI.R.pill), PAD, off + yTrait, S(56), S(4), C(accent, a))
        draw.SimpleText("AVERTISSEMENT", fTitre, PAD, off + baseTitre, C(UI.TEXT, a),
            TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
        draw.SimpleText(sur, fTitre, w - PAD, off + baseTitre, C(UI.MUTED, a),
            TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
        draw.SimpleText(num, fTitre, w - PAD - wSur, off + baseTitre, C(accent, a),
            TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
        draw.SimpleText(sous, fSous, PAD, off + ySous, C(UI.MUTED, a))

        draw.SimpleText("MOTIF", fPetit, PAD, off + yEtiq, C(UI.DIM, a))
        for i = 1, #motif do
            draw.SimpleText(motif[i], fMotif, PAD, off + yMotif + (i - 1) * pasMotif, C(UI.TEXT, a))
        end

        if fort then
            UI.Draw(S(UI.R.md), PAD, off + yRegle, larg, hBande, C(accent, 36 * k))
            UI.Draw(S(UI.R.sm), PAD, off + yRegle, S(4), hBande, C(accent, a))
        else
            UI.Draw(S(UI.R.md), PAD, off + yRegle, larg, hBande, C(UI.WHITE, 10 * k))
        end
        for i = 1, #regle do
            draw.SimpleText(regle[i], fRegle, PAD + S(20), off + yRegle + S(14) + (i - 1) * pasRegle,
                C(fort and UI.TEXT or UI.MUTED, a))
        end

        -- le temps de lire : un trait se remplit sous le bouton
        local t = (SysTime() - self.Born) / ATTENTE
        if t < 1 then
            UI.Draw(S(1), PAD, off + yBouton + hBouton + S(10), larg * t, S(3), C(UI.WARN, 150 * k))
        end
    end

    local bouton = UI.Button(carte, "JE PRENDS CONSCIENCE DE MON AVERTISSEMENT", {
        style = "primary", color = UI.WARN, h = 64, enabled = false,
        onClick = function()
            if not IsValid(ici) or ici.Fini then return end
            ici.Fini = true
            net.Start(NET_LU)
            net.WriteUInt(e.id, 32)
            net.SendToServer()
            Fermer()
        end,
    })
    bouton:SetPos(PAD, yBouton)
    bouton:SetSize(larg, hBouton)

    carte.Think = function(self)
        -- ni le menu ÉCHAP ni la console ne passent par-dessus
        if gui.IsGameUIVisible() then gui.HideGameUI() end
        if not bouton.Enabled and SysTime() - self.Born >= ATTENTE then bouton.Enabled = true end
    end

    -- ÉCHAP ne ferme pas : la carte se réinscrit dans la pile à chaque appui.
    local function Garder(p) UI.PrendreEchap(p, Garder) end
    Garder(carte)

    carte:MoveToFront()
    surface.PlaySound("ui/buttonclick.wav")
    return true
end

local function Essayer()
    if IsValid(carte) then return end
    if #attente == 0 then timer.Remove("ARK_Avert_Attente") return end
    if not EcranLibre() then libreDepuis = nil return end
    libreDepuis = libreDepuis or RealTime()
    if RealTime() - libreDepuis < CALME then return end
    local e = table.remove(attente, 1)
    local ok, ouvert = pcall(Ouvrir, e)
    if not ok then
        -- jamais un voile ou une carte à moitié construits à l'écran
        Fermer()
        ErrorNoHalt("[ARK AVERT] ouverture impossible : " .. tostring(ouvert) .. "\n")
    elseif not ouvert then
        table.insert(attente, 1, e)
    end
end

net.Receive(NET_AFFICHER, function()
    local n = net.ReadUInt(8)
    for _ = 1, n do
        local id = net.ReadUInt(32)
        local motif = net.ReadString()
        local auteur = net.ReadString()
        local numero = net.ReadUInt(8)
        local seuil = net.ReadUInt(8)
        local le = net.ReadUInt(32)
        local rapproche = net.ReadBool()
        if not connus[id] then
            connus[id] = true
            attente[#attente + 1] = { id = id, motif = motif, auteur = auteur, numero = numero,
                                      seuil = seuil, le = le, rapproche = rapproche }
        end
    end
    if #attente > 0 then timer.Create("ARK_Avert_Attente", 0.5, 0, Essayer) end
end)

-- Avertissement levé par le hub avant que le joueur l'ait lu.
net.Receive(NET_RETIRER, function()
    local n = net.ReadUInt(8)
    for _ = 1, n do
        local id = net.ReadUInt(32)
        for i = #attente, 1, -1 do
            if attente[i].id == id then table.remove(attente, i) end
        end
        if courant and courant.id == id then Fermer() end
    end
end)


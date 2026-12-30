-- oink.industries
-- lua source: addons/ark_characters/lua/ark_characters/cl_characters_naissance.lua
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

--  NAISSANCE DE CLAN — l'écran posé sur la sélection de personnage.
--
--  Le serveur joint à la liste des personnages la candidature acceptée qui
--  attend son personnage (sv_characters_naissance.lua). Trois cas :
--    - une place libre : un bouton ouvre le créateur prérempli ; le
--      personnage naît dans son clan ;
--    - aucune place : l'écran l'explique et propose de choisir le personnage
--      qui laisse la sienne (mort définitive, nom retapé pour confirmer) ;
--    - clan absent du jeu : l'écran dit qu'un staff donnera le clan.
--  Le panneau se cache tant que le créateur est ouvert, et revient s'il est
--  abandonné : la naissance reste en attente côté serveur.
-- ───────────────────────────────────────────────────────────────

if SERVER then return end

ARK_NAISSANCE_UI = ARK_NAISSANCE_UI or {}
local UI = ARK_NAISSANCE_UI

local OR      = Color(255, 215, 90)
local OR_DOUX = Color(255, 215, 90, 40)
local BLANC   = Color(245, 242, 235)
local GRIS    = Color(190, 186, 176)
local ROUGE   = Color(235, 92, 92)
local FOND    = Color(14, 15, 22, 238)

local k = 1
local function S(v) return math.floor(v * k + 0.5) end

local function Polices()
    k = math.Clamp(ScrH() / 1080, 0.75, 1.6)
    surface.CreateFont("ArkNaiss_Sur",   { font = "Roboto", size = S(15), weight = 800, extended = true })
    surface.CreateFont("ArkNaiss_Titre", { font = "Roboto", size = S(30), weight = 800, extended = true })
    surface.CreateFont("ArkNaiss_Texte", { font = "Roboto", size = S(17), weight = 500, extended = true })
    surface.CreateFont("ArkNaiss_Bouton", { font = "Roboto", size = S(17), weight = 800, extended = true })
    surface.CreateFont("ArkNaiss_Petit", { font = "Roboto", size = S(14), weight = 600, extended = true })
end
Polices()
hook.Add("OnScreenSizeChanged", "ArkNaiss_Polices", Polices)

local function Clic()
    if IsValid(LocalPlayer()) then LocalPlayer():EmitSound("ark_sound/ark_click.wav", 80, 100) end
end

local function NomComplet(n)
    local prenom = string.Trim(tostring(n.prenom or ""))
    local nom    = tostring(n.nom or n.clanNom or "")
    if prenom == "" then return nom end
    return prenom .. " " .. nom
end

-- Un bouton plein (action principale), creux (secondaire) ou rouge (mort).
local function Bouton(parent, texte, style, faire)
    local b = vgui.Create("DButton", parent)
    b:SetText("")
    b:SetTall(S(46))
    b.Texte = texte
    b.Paint = function(self, w, h)
        local survol = self:IsHovered() and self:IsEnabled()
        if style == "plein" then
            draw.RoundedBox(S(6), 0, 0, w, h, survol and Color(255, 226, 130) or OR)
            draw.SimpleText(self.Texte, "ArkNaiss_Bouton", w / 2, h / 2, Color(28, 22, 8), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        elseif style == "rouge" then
            draw.RoundedBox(S(6), 0, 0, w, h, survol and Color(150, 40, 40, 255) or Color(110, 30, 30, 230))
            draw.SimpleText(self.Texte, "ArkNaiss_Bouton", w / 2, h / 2, Color(255, 225, 225), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        else
            draw.RoundedBox(S(6), 0, 0, w, h, survol and Color(255, 255, 255, 22) or Color(255, 255, 255, 10))
            surface.SetDrawColor(255, 255, 255, 40)
            surface.DrawOutlinedRect(0, 0, w, h, 1)
            draw.SimpleText(self.Texte, "ArkNaiss_Bouton", w / 2, h / 2, GRIS, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end
    b.DoClick = function(self)
        if not self:IsEnabled() then return end
        Clic()
        faire(self)
    end
    return b
end

-- Texte replie a la main : la hauteur d'un DLabel en retour a la ligne ne se
-- connait qu'apres sa mise en page, trop tard pour empiler les blocs.
local function Replier(texte, police, largeur)
    surface.SetFont(police)
    local lignes = {}
    for para in string.gmatch(tostring(texte or "") .. "\n", "(.-)\n") do
        if para == "" then
            lignes[#lignes + 1] = ""
        else
            local courante = ""
            for mot in string.gmatch(para, "%S+") do
                local essai = (courante == "") and mot or (courante .. " " .. mot)
                if surface.GetTextSize(essai) > largeur and courante ~= "" then
                    lignes[#lignes + 1] = courante
                    courante = mot
                else
                    courante = essai
                end
            end
            lignes[#lignes + 1] = courante
        end
    end
    return lignes
end

local function Texte(parent, texte, police, couleur)
    local l = vgui.Create("DPanel", parent)
    l.Police  = police or "ArkNaiss_Texte"
    l.Couleur = couleur or GRIS
    l.Lignes  = {}
    -- Appele par Ajouter une fois la largeur connue.
    l.Mesurer = function(self)
        self.Lignes = Replier(texte, self.Police, self:GetWide())
        surface.SetFont(self.Police)
        local _, hl = surface.GetTextSize("Hg")
        self.HL = hl + S(2)
        self:SetTall(math.max(1, #self.Lignes) * self.HL)
    end
    l.Paint = function(self)
        for i, ligne in ipairs(self.Lignes) do
            draw.SimpleText(ligne, self.Police, 0, (i - 1) * (self.HL or 0), self.Couleur)
        end
    end
    return l
end

-- ───────────────────────────────────────────────────────────────
--  CONFIRMATION DE LA MORT DÉFINITIVE
-- ───────────────────────────────────────────────────────────────

local function Confirmer(perso, envoyer)
    if IsValid(UI._confirm) then UI._confirm:Remove() end
    local prenom = tostring(perso.ark_firstname or "?")

    local f = vgui.Create("DFrame")
    UI._confirm = f
    f:SetTitle("")
    f:ShowCloseButton(false)
    f:SetDraggable(false)
    f:SetSize(S(560), S(330))
    f:Center()
    f:MakePopup()
    f:DoModal()
    f.Paint = function(_, w, h)
        draw.RoundedBox(S(10), 0, 0, w, h, Color(16, 12, 14, 250))
        surface.SetDrawColor(235, 92, 92, 200)
        surface.DrawOutlinedRect(0, 0, w, h, 2)
        draw.SimpleText("MORT DÉFINITIVE", "ArkNaiss_Sur", S(28), S(26), ROUGE)
        draw.SimpleText(prenom, "ArkNaiss_Titre", S(28), S(46), BLANC)
    end

    local t = Texte(f, string.format(
        "%s mourra définitivement, comme lors d'une mort RP décidée par le staff. C'est irréversible : il ne pourra plus être joué.\n\nPour confirmer, retape son nom :",
        prenom))
    t:SetPos(S(28), S(96))
    t:SetWide(S(504))
    t:Mesurer()

    local e = vgui.Create("DTextEntry", f)
    e:SetPos(S(28), S(200))
    e:SetSize(S(504), S(38))
    e:SetFont("ArkNaiss_Texte")
    e:SetPlaceholderText(prenom)
    e:RequestFocus()

    local annuler = Bouton(f, "Annuler", "creux", function() f:Remove() end)
    annuler:SetPos(S(28), S(256))
    annuler:SetWide(S(240))

    local valider = Bouton(f, "Confirmer la mort", "rouge", function()
        local saisi = string.Trim(e:GetValue() or "")
        if string.lower(saisi) ~= string.lower(string.Trim(prenom)) then
            surface.PlaySound("buttons/button10.wav")
            e:SetText("")
            e:SetPlaceholderText("Le nom ne correspond pas — " .. prenom)
            return
        end
        f:Remove()
        envoyer(saisi)
    end)
    valider:SetPos(S(292), S(256))
    valider:SetWide(S(240))
end

-- ───────────────────────────────────────────────────────────────
--  LE PANNEAU
-- ───────────────────────────────────────────────────────────────

local function Recharger()
    -- Même chemin que le créateur après une création : la liste rafraîchie
    -- n'est acceptée que si l'ancien écran n'est plus là.
    if _G.ARK_CharSelect_ExitCreation then _G.ARK_CharSelect_ExitCreation() end
    if IsValid(_G.ARK_CharacterSelectMenu) then
        _G.ARK_CharacterSelectMenu:Remove()
        _G.ARK_CharacterSelectMenu = nil
    end
    net.Start("Ark_RequestCharacters")
    net.SendToServer()
end

function UI.Monter(menu, n)
    if not IsValid(menu) or not istable(n) then return end
    if IsValid(UI._panel) then UI._panel:Remove() end
    if IsValid(UI._pastille) then UI._pastille:Remove() end
    Polices()

    local W = S(440)
    local p = vgui.Create("DPanel", menu)
    UI._panel = p
    UI._etat = { message = nil, erreur = false, enCours = false }
    p:SetWide(W)
    p:SetPos(ScrW() - W - S(40), S(120))

    -- Pastille de rappel quand le joueur repousse à plus tard.
    local pastille = vgui.Create("DButton", menu)
    UI._pastille = pastille
    pastille:SetText("")
    pastille:SetSize(S(300), S(44))
    pastille:SetPos(ScrW() - S(300) - S(40), S(120))
    pastille:SetVisible(false)
    pastille.Paint = function(self, w, h)
        draw.RoundedBox(S(22), 0, 0, w, h, self:IsHovered() and Color(40, 34, 18, 245) or Color(24, 22, 16, 235))
        surface.SetDrawColor(255, 215, 90, 160)
        surface.DrawOutlinedRect(0, 0, w, h, 1)
        draw.SimpleText("Candidature acceptée — " .. tostring(n.clanNom or ""), "ArkNaiss_Petit", w / 2, h / 2, OR, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    pastille.DoClick = function()
        Clic()
        pastille:SetVisible(false)
        p.ArkReplie = false
    end

    p.Paint = function(_, w, h)
        draw.RoundedBox(S(10), 0, 0, w, h, FOND)
        surface.SetDrawColor(255, 215, 90, 170)
        surface.DrawOutlinedRect(0, 0, w, h, 2)
        surface.SetDrawColor(OR_DOUX)
        surface.DrawRect(2, 2, w - 4, S(4))
    end

    -- Caché pendant la création : le créateur prend tout l'écran, et revenir
    -- par-dessus lui serait un second écran sur le premier.
    p.Think = function(self)
        local createur = ArkCreator and IsValid(ArkCreator._frame)
        local montrer = not createur and not self.ArkReplie
        if self:IsVisible() ~= montrer then self:SetVisible(montrer) end
        local montrerPastille = not createur and self.ArkReplie == true
        if IsValid(pastille) and pastille:IsVisible() ~= montrerPastille then pastille:SetVisible(montrerPastille) end
    end

    local pad = S(26)
    local y = S(24)
    local function Ajouter(ctrl, ecart)
        ctrl:SetPos(pad, y)
        ctrl:SetWide(W - pad * 2)
        if ctrl.Mesurer then ctrl:Mesurer() end
        y = y + ctrl:GetTall() + (ecart or S(12))
        return ctrl
    end

    Ajouter(Texte(p, "DOUANE · CANDIDATURE ACCEPTÉE", "ArkNaiss_Sur", OR), S(6))
    Ajouter(Texte(p, NomComplet(n), "ArkNaiss_Titre", BLANC), S(4))
    Ajouter(Texte(p, "Clan " .. tostring(n.clanNom or "?"), "ArkNaiss_Petit", OR), S(16))

    local place = _G.ARK_CharSelect_PlaceLibre and _G.ARK_CharSelect_PlaceLibre()
    local monSlotJoue = IsValid(LocalPlayer()) and LocalPlayer():GetNWInt("CharacterId", 0) or 0

    if n.inconnu then
        Ajouter(Texte(p, string.format(
            "Ta candidature pour le clan %s est acceptée. Ce clan n'est pas encore relié au jeu : crée ton personnage comme d'habitude, un membre du staff lui donnera son clan.",
            tostring(n.clanNom or "?"))), S(18))
    elseif place then
        Ajouter(Texte(p, string.format(
            "La Douane a accepté ta candidature. Ton personnage naîtra directement dans le clan %s : plus besoin de demander ta whitelist.\n\nTu choisis son apparence ; son nom de famille et son village sont ceux du clan.",
            tostring(n.clanNom or "?"))), S(20))
        Ajouter(Bouton(p, "CRÉER " .. string.upper(NomComplet(n)), "plein", function()
            ArkCreator = ArkCreator or {}
            ArkCreator.Naissance = {
                id = n.id, prenom = n.prenom or "", nom = n.nom, faction = n.faction, clanNom = n.clanNom,
            }
            if _G.ARK_CharSelect_CreerDans then _G.ARK_CharSelect_CreerDans(place) end
        end), S(10))
    else
        Ajouter(Texte(p,
            "Toutes tes places sont occupées. Pour que ce personnage naisse, l'un des tiens doit laisser la sienne : il mourra définitivement.\n\nChoisis lequel :"), S(14))

        local persos = _G.ARK_CharSelect_Persos and _G.ARK_CharSelect_Persos() or {}
        local nb = 0
        for _, c in ipairs(persos) do
            local cid = tonumber(c.ark_char_id) or 0
            if cid > 0 and tonumber(c.ark_is_dead) ~= 1 and cid ~= monSlotJoue then
                nb = nb + 1
                local ligne = vgui.Create("DPanel", p)
                ligne:SetTall(S(54))
                ligne.Paint = function(_, w, h)
                    draw.RoundedBox(S(6), 0, 0, w, h, Color(255, 255, 255, 8))
                    draw.SimpleText(tostring(c.ark_firstname or "?"), "ArkNaiss_Bouton", S(14), h / 2 - S(8), BLANC, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                    local sous = (c.ark_clan and c.ark_clan ~= "") and ("Clan " .. c.ark_clan) or (c.ark_faction or "")
                    if c.ark_verrouille then sous = sous .. " · verrouillé" end
                    draw.SimpleText(sous, "ArkNaiss_Petit", S(14), h / 2 + S(11), GRIS, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                end
                local tuer = Bouton(ligne, "Mort définitive", "rouge", function()
                    Confirmer(c, function(saisi)
                        UI._etat.enCours = true
                        UI._etat.message = "Un instant…"
                        UI._etat.erreur = false
                        net.Start("Ark_NaissanceAction")
                        net.WriteString("liberer")
                        net.WriteUInt(cid, 32)
                        net.WriteString(saisi)
                        net.SendToServer()
                    end)
                end)
                tuer:SetSize(S(150), S(36))
                ligne.PerformLayout = function(self, w, h) tuer:SetPos(w - S(150) - S(9), (h - S(36)) / 2) end
                Ajouter(ligne, S(8))
            end
        end
        if nb == 0 then
            Ajouter(Texte(p, "Aucun personnage ne peut laisser sa place depuis cet écran. Ouvre un ticket au staff.", "ArkNaiss_Texte", ROUGE), S(12))
        end
        y = y + S(6)
    end

    -- Message du serveur (place libérée, refus) : deux lignes réservées.
    local retour = vgui.Create("DPanel", p)
    retour:SetTall(S(40))
    retour.Paint = function(self, w)
        local e = UI._etat
        local txt = e and e.message
        if not txt or txt == "" then return end
        local lignes = Replier(txt, "ArkNaiss_Petit", w)
        for i = 1, math.min(2, #lignes) do
            draw.SimpleText(lignes[i], "ArkNaiss_Petit", 0, (i - 1) * S(19), e.erreur and ROUGE or OR)
        end
    end
    Ajouter(retour, S(6))

    Ajouter(Bouton(p, "Plus tard", "creux", function()
        p.ArkReplie = true
    end), S(0))

    p:SetTall(y + S(24))
    p:SetPos(ScrW() - W - S(40), math.max(S(90), math.floor((ScrH() - p:GetTall()) / 2)))
    pastille:SetPos(ScrW() - S(300) - S(40), math.max(S(90), math.floor((ScrH() - p:GetTall()) / 2)))
end

net.Receive("Ark_NaissanceRetour", function()
    local ok  = net.ReadBool()
    local msg = net.ReadString()
    UI._etat = UI._etat or {}
    UI._etat.enCours = false
    UI._etat.erreur  = not ok
    UI._etat.message = msg
    if ok then
        -- La place est libre : on reconstruit la sélection, qui reviendra avec
        -- le bouton de création.
        timer.Simple(1.2, Recharger)
    end
end)


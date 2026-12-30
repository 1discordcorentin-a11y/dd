-- oink.industries
-- lua source: addons/ark_accueil/lua/ark_accueil/cl_accueil_formateur.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Tous droits réservés. Reproduction, modification, distribution
-- ou utilisation interdites sans autorisation écrite préalable.
-- ───────────────────────────────────────────────────────────────

-- ============================================================================
--  LE CHOIX DU FORMATEUR : E sur un de ses eleves (Slayn, 26/12 : « le
--  formateur n'a pas à faire de commandes dans le chat […] C'est un joueur
--  comme un autre […] il faudrait simplement qu'il puisse appuyer sur eux »).
--
--  Un petit panneau sous le viseur : son nom, le temps et les lieux vus
--  ensemble, et trois boutons : terminer, confier, arreter. Confier montre a
--  sa place les anciens de son village pres de lui (un clic). Plus de liste a
--  cocher : les lieux se cochent en y allant ; ce qui reste a voir est sur son
--  suivi, en bas a droite.
--
--  Il se ferme par Echap, un clic a cote, E de nouveau sur lui, ou seul quand
--  ce n'est plus son eleve. Le serveur controle chaque bouton. Un seul panneau
--  de verre, le jeu reste visible (charte : comme le Tab). Or = agir, rouge =
--  arreter. Rien n'est alloue dans un Paint : les textes sont faits a la
--  construction.
-- ============================================================================

if not CLIENT then return end

local A = ARK_ACCUEIL
local R = A.Reglages
local S = A.S
local COL = A.COL
local PHASE = A.PHASE
local FORMER = A.FORMER

local NOM_SUIVI = "ARK_Accueil_ChoixSuivi"
local W_CHOIX = 400                   -- px a 1080p : la largeur du panneau
local RELAIS_MAX = 5                  -- anciens montres pour confier

local choix = nil                     -- le panneau, ou nil
local eleve = nil                     -- l'eleve du choix (entite)
local enConfier = false               -- la liste « confier a » remplace les boutons

local ROUGE = Color(226, 84, 84)

-- ── Envoi au serveur ────────────────────────────────────────────────────────

local function Envoyer(action, nouveau, autre)
    if not IsValid(nouveau) then return end
    net.Start(A.NET.FORMER)
    net.WriteUInt(action, A.BITS_FORMER)
    net.WriteEntity(nouveau)
    if action == FORMER.CONFIER then net.WriteEntity(IsValid(autre) and autre or NULL) end
    net.SendToServer()
end

local Fermer

--- TERMINER : sous ses seuils (temps et lieux ensemble), il perd son gain ;
--- on le lui dit avant, une fois.
local function Terminer(g)
    local manque = {}
    local min = math.ceil((R.PresenceMin - A.TempsEleve(g)) / 60)
    if min > 0 then manque[#manque + 1] = min .. " min" end
    local lieux = R.EtapesMin - (g.etapes or 0)
    if lieux > 0 then manque[#manque + 1] = lieux .. (lieux > 1 and " lieux" or " lieu") end
    local UI = ARK_UI
    local nouveau = g.nouveau
    Fermer()
    if #manque == 0 or not (UI and UI.Confirm) then Envoyer(FORMER.TERMINER, nouveau) return end
    UI.Confirm({
        title = "TERMINER SA FORMATION",
        text = "Sans gain : il te manque " .. table.concat(manque, " et ") .. " ensemble.",
        confirm = "TERMINER",
        onConfirm = function() Envoyer(FORMER.TERMINER, nouveau) end,
    })
end

-- ── Qui est autour ──────────────────────────────────────────────────────────

local function EstNouveau(p)
    return IsValid(p) and p:IsPlayer() and p:GetNWFloat("Ark_NewbieUntil", 0) > CurTime()
end

--- Le nom de sa plaque (regle commune : KL_DisplayName, visage porte compris) ;
--- `repli` pour qui je ne connais pas. Sans ark_knowlist (banc) : son nom RP.
local function NomDe(p, repli)
    if KL_DisplayName then
        local n = KL_DisplayName(LocalPlayer(), p, true)
        if n and n ~= "" and n ~= "???" then return n end
        return repli or "???"
    end
    local n = p:GetNWString("CharacterName", "")
    return n ~= "" and n or (repli or "???")
end

local function MonEleve(p)
    local gl = A.MesEleves and A.MesEleves() or {}
    for i = 1, #gl do if gl[i].nouveau == p then return gl[i] end end
    return nil
end

--- Ceux a qui confier l'eleve : anciens de mon village, avec lui.
local function Relais(nouveau)
    local lp = LocalPlayer()
    local out = {}
    if not (IsValid(lp) and IsValid(nouveau)) then return out end
    local fac, la = lp:GetNWString("CharacterFaction", ""), nouveau:GetPos()
    local portee = R.Proche * R.Proche
    for _, p in ipairs(player.GetAll()) do
        if p ~= lp and p ~= nouveau and p:Alive() and not p:IsDormant() and not EstNouveau(p)
           and p:GetNWString("CharacterFaction", "") == fac and la:DistToSqr(p:GetPos()) <= portee then
            out[#out + 1] = p
        end
    end
    table.sort(out, function(a, b) return la:DistToSqr(a:GetPos()) < la:DistToSqr(b:GetPos()) end)
    for i = #out, RELAIS_MAX + 1, -1 do out[i] = nil end
    return out
end

-- ── Les boutons (dessines par leur panneau, sans allocation) ────────────────

--- Primaire (or plein), fantome (filet), rouge (arreter). `Enabled` faux : grise.
local function Bouton(parent, label, style, onClick)
    local UI = ARK_UI
    local b = vgui.Create("DButton", parent)
    b:SetText("")
    b.Label, b.Style, b.Hover, b.Enabled = label, style, 0, true
    b.Paint = function(self, w, h)
        self.Hover = UI.Approach(self.Hover, (self:IsHovered() and self.Enabled) and 1 or 0, FrameTime(), 14)
        local r = S(8)
        if not self.Enabled then
            UI.Out(r, 0, 0, w, h, UI.C(COL.BLANC, 30), 1)
            draw.SimpleText(self.Label, "ARK_Accueil_TexteB", w / 2, h / 2, UI.C(COL.MUET, 150),
                TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            return
        end
        if self.Style == "primaire" then
            UI.Draw(r, 0, 0, w, h, UI.Mix(COL.OR, COL.BLANC, self.Hover * 0.14))
            draw.SimpleText(self.Label, "ARK_Accueil_TexteB", w / 2, h / 2, COL.ENCRE,
                TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        else
            local acc = self.Style == "rouge" and ROUGE or COL.OR
            UI.Draw(r, 0, 0, w, h, UI.C(COL.BLANC, 8 + 10 * self.Hover))
            UI.Out(r, 0, 0, w, h, UI.Mix(UI.BORDER or COL.MUET, acc, self.Hover), 1)
            draw.SimpleText(self.Label, "ARK_Accueil_TexteB", w / 2, h / 2,
                self.Style == "rouge" and ROUGE or COL.TEXTE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end
    b.DoClick = function(self)
        if not self.Enabled then surface.PlaySound("common/wpn_denyselect.wav") return end
        surface.PlaySound("ui/buttonclickrelease.wav")
        onClick(self)
    end
    return b
end

--- Un ancien a qui le confier : toute la ligne se clique.
local function LigneRelais(parent, nouveau, p, x, y, w, h)
    local UI = ARK_UI
    local prenom, nom = A.Couper(NomDe(p))
    local r = vgui.Create("DButton", parent)
    r:SetText("")
    r:SetPos(x, y)
    r:SetSize(w, h)
    r.Hover = 0
    r.Paint = function(self, rw, rh)
        self.Hover = UI.Approach(self.Hover, self:IsHovered() and 1 or 0, FrameTime(), 14)
        UI.Draw(S(8), 0, 0, rw, rh, UI.C(COL.BLANC, 6 + 10 * self.Hover))
        UI.Out(S(8), 0, 0, rw, rh, UI.C(COL.OR, 30 + 160 * self.Hover), 1)
        A.Nom(prenom, nom, "ARK_Accueil_Texte", "ARK_Accueil_TexteB", S(12), rh / 2 - S(10), COL.TEXTE, TEXT_ALIGN_LEFT)
        draw.SimpleText("CONFIER", "ARK_Accueil_TexteB", rw - S(12), rh / 2,
            UI.C(COL.OR, 120 + 135 * self.Hover), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end
    r.DoClick = function()
        surface.PlaySound("ui/buttonclickrelease.wav")
        Envoyer(FORMER.CONFIER, nouveau, p)
        Fermer()
    end
    return r
end

-- ── Le panneau ──────────────────────────────────────────────────────────────

local Construire

Fermer = function()
    timer.Remove(NOM_SUIVI)
    if IsValid(choix) then choix:Remove() end
    choix, eleve, enConfier = nil, nil, false
end
A.FermerChoix = Fermer

--- Refait le contenu : ses textes, puis les trois boutons ou la liste des relais.
Construire = function()
    if not IsValid(choix) then return end
    local g = MonEleve(eleve)
    -- plus son eleve (fini, confie, arrete), ou il a fini : rien a choisir
    if not g or g.phase >= PHASE.FIN then Fermer() return end
    local corps = choix.Corps
    corps:Clear()
    local w = corps:GetWide()

    choix.Prenom, choix.NomF = A.Couper(g.nomVu or g.nom)
    choix.Lieux = math.min(g.etapes or 0, R.EtapesMin) .. " / " .. R.EtapesMin .. " lieux ensemble"
    choix.Pause = g.pauseTxt
    choix.Eleve = g

    local y = 0
    if enConfier then
        choix.Titre = "CONFIER À"
        y = S(22)
        local rel = Relais(eleve)
        choix.Vide = #rel == 0 and "Personne de ton village près de lui" or nil
        if choix.Vide then y = y + S(30) end
        for i = 1, #rel do
            LigneRelais(corps, eleve, rel[i], 0, y, w, S(38))
            y = y + S(44)
        end
        local retour = Bouton(corps, "RETOUR", "fantome", function()
            enConfier = false
            Construire()
        end)
        retour:SetPos(0, y + S(4))
        retour:SetSize(w, S(36))
        y = y + S(40)
    else
        choix.Titre, choix.Vide = nil, nil
        -- TERMINER plus large : son attente s'ecrit dedans
        local reste = math.max(0, R.TerminerMin - A.TempsEleve(g))
        local terminer = Bouton(corps, reste > 0 and ("TERMINER · " .. math.ceil(reste / 60) .. " MIN") or "TERMINER",
            "primaire", function() Terminer(g) end)
        terminer.Enabled = reste <= 0 and g.phase == PHASE.DECOUVERTE
        local confier = Bouton(corps, "CONFIER", "fantome", function()
            enConfier = true
            Construire()
        end)
        local arreter = Bouton(corps, "ARRÊTER", "rouge", function()
            local nouveau = eleve
            Fermer()
            Envoyer(FORMER.ARRETER, nouveau)
        end)
        local gap = S(8)
        local bw = math.floor((w - gap * 2) * 0.27)
        local bwT = w - gap * 2 - bw * 2
        terminer:SetPos(0, 0)                    terminer:SetSize(bwT, S(38))
        confier:SetPos(bwT + gap, 0)             confier:SetSize(bw, S(38))
        arreter:SetPos(bwT + gap + bw + gap, 0)  arreter:SetSize(bw, S(38))
        y = S(38)
    end
    corps:SetTall(y)
    choix.PH = S(112) + y + S(22)
    choix:InvalidateLayout(true)
end

local function Ouvrir(vise)
    local UI = ARK_UI
    if not UI or not IsValid(vise) or not MonEleve(vise) then return end
    -- E de nouveau sur lui : le choix se ferme
    if IsValid(choix) then
        local meme = eleve == vise
        Fermer()
        if meme then return end
    end
    eleve, enConfier = vise, false

    choix = vgui.Create("DPanel")
    choix:SetSize(ScrW(), ScrH())
    choix:SetPos(0, 0)
    choix:MakePopup()
    choix:SetKeyboardInputEnabled(false)
    choix.Born = SysTime()
    choix.PW, choix.PH = S(W_CHOIX), S(172)
    UI.PrendreEchap(choix, Fermer)
    -- un clic a cote du panneau le ferme
    choix.OnMousePressed = function(self)
        local mx, my = self:CursorPos()
        local px, py = self.PX or 0, self.PY or 0
        if mx < px or mx > px + self.PW or my < py or my > py + self.PH then Fermer() end
    end

    local corps = vgui.Create("EditablePanel", choix)
    corps:SetWide(choix.PW - S(48))
    corps.Paint = nil
    choix.Corps = corps

    choix.PerformLayout = function(self, w, h)
        -- sous le viseur, sans le cacher
        local px, py = math.floor((w - self.PW) / 2), math.floor(h / 2 + S(56))
        self.PX, self.PY = px, py
        corps:SetPos(px + S(24), py + S(112))
    end

    choix.Paint = function(self, w, h)
        local k = UI.EaseOut(math.Clamp((SysTime() - self.Born) / 0.18, 0, 1))
        local px, py, pw, ph = self.PX or 0, self.PY or 0, self.PW, self.PH
        local r = S(14)
        UI.Shadow(r, px, py, pw, ph, UI.C(COL.NOIR, 130 * k), S(20), S(28))
        UI.Draw(r, px, py, pw, ph, UI.C(COL.VERRE, 246 * k))
        UI.Out(r, px, py, pw, ph, UI.C(COL.BLANC, 23 * k), 1)
        local a = 255 * k
        local g = self.Eleve
        if not g then return end
        local x = px + S(24)
        A.Texte(self.Titre or "TON ÉLÈVE", "ARK_Accueil_Sur", x, py + S(20), COL.GLACE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, a)
        A.Nom(self.Prenom, self.NomF, "ARK_Accueil_GrandL", "ARK_Accueil_Grand", x, py + S(38), COL.TEXTE,
            TEXT_ALIGN_LEFT, a)
        local sec = A.TempsEleve(g)              -- refait g.temps a la seconde, rien de plus
        A.Texte(g.temps or "", "ARK_Accueil_Chiffre", px + pw - S(24), py + S(55),
            sec >= R.PresenceMin and COL.GLACE or COL.TEXTE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER, a)
        A.Texte(self.Lieux, "ARK_Accueil_Petit", x, py + S(72), g.etapes >= R.EtapesMin and COL.GLACE or COL.MUET,
            TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, a)
        if self.Pause then
            A.Texte(self.Pause, "ARK_Accueil_Petit", px + pw - S(24), py + S(72), COL.OR,
                TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP, a)
        end
        if self.Vide then
            A.Texte(self.Vide, "ARK_Accueil_Texte", x, py + S(112) + S(26), COL.MUET, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, a)
        end
    end

    -- un ancien qui arrive ou s'en va : la liste « confier a » suit
    local cle = ""
    timer.Create(NOM_SUIVI, 1, 0, function()
        if not IsValid(choix) then timer.Remove(NOM_SUIVI) return end
        if not enConfier then return end
        local rel = Relais(eleve)
        local t = {}
        for i = 1, #rel do t[i] = rel[i]:EntIndex() end
        local c = table.concat(t, ",")
        if c ~= cle then cle = c Construire() end
    end)

    surface.PlaySound("ui/buttonclick.wav")
    Construire()
end

--- Une nouvelle du serveur sur mes eleves : le choix ouvert suit (ou se ferme).
A.MajChoix = function()
    if IsValid(choix) then Construire() end
end

net.Receive(A.NET.OUVRIR, function()
    local vise = net.ReadEntity()
    -- pas pendant une cinematique
    if _G.ARK_CINEMA_ACTIVE then return end
    Ouvrir(vise)
end)

hook.Add("ShutDown", "ARK_Accueil_Formateur_Arret", function() Fermer() end)


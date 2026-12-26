-- oink.industries
-- lua source: addons/lbdh_accueil/lua/lbdh_accueil/cl_accueil.lua
--[[ LBDH Accueil — fenêtre d'arrivée. CLIENT.

     Une seule fois, à la toute première arrivée (ou à la demande : « Revoir l'accueil » dans le guide,
     lbdh_accueil_apercu accueil).

     Refaite le 10/11 avec les composants de LimuleLib v3 seulement :
       - les boutons (Français / English, Commencer, L'essentiel du règlement, Passer) sont des LimuleUIButton ;
       - la boîte, le rond de l'en-tête et les pastilles des touches sont en UI.RoundRect, l'icône en UI.DrawIcon,
         les textes en UI.TextMid et en paragraphes A.Riche (cl_style.lua), UI.Font aux tailles sûres (13, 14, 20, 24) ;
       - couleurs lues dans UI.Colors au dessin, tailles en UI.S ; son d'ouverture et de fermeture par UI.Sound ;
       - Échap passe par le hook OnPauseMenuShow (posé à l'ouverture, retiré quand la fenêtre part).
     Avant : colonne dessinée à la main (polices Windows en double, capitales espacées lettre par lettre, voile en
     maillage peint dans HUDPaintBackground, boutons calculés à la souris).

     La disposition validée reste : une colonne à gauche de l'écran, centrée en hauteur, le jeu visible à droite ;
     dans l'ordre le surtitre, le titre, la phrase d'introduction, les trois points numérotés, la langue, les trois
     boutons, le rappel de !guide et la ligne en anglais. Mêmes fonctions : Commencer (ou Échap, ou la touche du
     menu des postes, qui l'ouvre), L'essentiel du règlement (ouvre le guide), Passer (masque la liste).
     Sans la lib v3 : la fenêtre ne s'ouvre pas (elle attend la lib) ; à la demande, une ligne dans le chat. ]]

local A = LBDH_Accueil

local SURTITRE = "La Bataille des Haies · Normandie, été 1944"
local PIED = "Ce guide se rouvre à tout moment : tape !guide dans le chat."

local ST_CHAPO = { taille = 14, graisse = 500, interligne = 22, col = "Text" }
local ST_POINT = { taille = 13, graisse = 500, interligne = 20, col = "Text2", fort = "Text" }
local ST_PIED = { taille = 13, graisse = 500, interligne = 19, col = "Text3", fort = "Accent" }
local ST_ANGLAIS = { taille = 13, graisse = 500, interligne = 19, col = "Text3", fort = "Text2" }

-- Touche réelle du menu F4 (bind gm_showspare2), F4 par défaut.
local function ToucheF4()
    local nom = input.LookupBinding("gm_showspare2", true)
    local code = nom and input.GetKeyCode and input.GetKeyCode(nom)
    if code and code > 0 then return code end
    return KEY_F4
end

local function OuvrirF4()
    local F4 = LBDH and LBDH.F4
    if F4 and F4.Open then
        -- F4.Open ferme un menu déjà ouvert : ne l'appeler que s'il est fermé
        if not (F4.IsOpen and F4.IsOpen()) then F4.Open() end
    else
        RunConsoleCommand("gm_showspare2")
    end
end

local function OuvrirReglement()
    if A.OuvrirGuide then
        A.OuvrirGuide(A.PAGES.REGLEMENT)
        return
    end
    -- guide absent : le règlement complet plutôt que rien
    local url = A.Cfg().ReglementURL
    if isstring(url) and url ~= "" then gui.OpenURL(url) end
end

--[[---------------------------------------------------------------------------
    Fenêtre
-----------------------------------------------------------------------------]]

local function Creer(UI)
    local S = UI.S

    -- plein écran : le voile couvre le jeu, la boîte est à gauche, centrée en hauteur
    local fr = vgui.Create("EditablePanel")
    A.PanneauAccueil = fr
    fr:SetPos(0, 0)
    fr:SetSize(ScrW(), ScrH())
    fr:MakePopup()
    fr:SetAlpha(0)
    fr:AlphaTo(255, 0.2, 0)

    function fr:Fermer()
        if self.fermeture then return end
        self.fermeture = true
        UI.Sound("close")
        -- la souris et le clavier sont rendus tout de suite : la liste et le F4 n'attendent pas la fin du fondu
        self:SetMouseInputEnabled(false)
        self:SetKeyboardInputEnabled(false)
        self:AlphaTo(0, 0.15, 0, function() if IsValid(self) then self:Remove() end end)
    end

    -- id : "fr", "en", "commencer", "regles", "passer", "f4" (touche du menu des postes) ; Échap = commencer.
    function fr:Choisir(id)
        if self.fermeture then return end
        if id == "fr" or id == "en" then
            -- la fenêtre reste ouverte et se refait dans la langue choisie (première étape du guide)
            if LBDH_Langue and LBDH_Langue.Choisir then LBDH_Langue.Choisir(id) end
            timer.Simple(0, function() if IsValid(self) and not self.fermeture then self:Construire() end end)
            return
        end
        self:Fermer()
        local ACT = A.ACTION
        if id == "passer" then
            -- liste masquée d'abord : l'état renvoyé par le serveur ne la montre jamais
            A.Etat.masquee = true
            A.Action(ACT.LISTE, 1)
            A.Action(ACT.ACCUEIL_VU, 2)
        elseif id == "regles" then
            A.Action(ACT.ACCUEIL_VU, 1)
            OuvrirReglement()
        else
            -- « Commencer » relance la liste si le joueur l'avait masquée (accueil revu)
            if A.Guide() and A.Etat.masquee then
                A.Etat.masquee = false
                A.Action(ACT.LISTE, 0)
            end
            A.Action(ACT.ACCUEIL_VU, 0)
            if id == "f4" then
                OuvrirF4()
            elseif not A.Guide() and A.OuvrirGuide then
                -- Accueil revu par quelqu'un qui ne suit pas le guide (ancien, guide fini) : pas de liste
                -- derrière, « Commencer » semblait ne rien faire. On le ramène au guide, d'où il vient en général.
                timer.Simple(0.05, function() A.OuvrirGuide(A.PAGES.PREMIERS_PAS) end)
            end
        end
        A.Etat.vu = true
    end

    local function Bouton(libelle, variante, icone, apres, id)
        local b = vgui.Create("LimuleUIButton", fr)
        b:SetVariant(variante)
        if icone then b:SetIcon(icone, apres) end
        b:SetLabel(A.T(libelle))
        b.DoClick = function() fr:Choisir(id) end
        return b
    end

    -- Mise en page et boutons : à l'ouverture, puis quand la langue, les réglages, l'écran ou l'échelle changent.
    function fr:Construire()
        for _, enfant in ipairs(self:GetChildren()) do
            enfant:SetVisible(false)
            enfant:Remove()
        end
        self:SetSize(ScrW(), ScrH())
        local cfg = A.Cfg()
        local pad = S(28)
        local W = math.min(S(620), ScrW() - S(40))
        local dedans = W - pad * 2
        local m = { cfg = cfg, W = W, pad = pad, points = {} }
        local y = pad

        -- en-tête : icône dans un rond, titre, surtitre
        m.rond = S(20)
        m.yTete = y
        m.titre = A.T(tostring(cfg.TitreAccueil or ""))
        y = y + m.rond * 2 + S(20)

        m.chapo = A.Riche(UI, tostring(cfg.ChapoAccueil or ""), ST_CHAPO, dedans)
        m.yChapo = y
        y = y + m.chapo.h + S(20)

        -- trois points au plus : numéro, petit titre, phrase ({F4} = la touche du joueur)
        local retrait = S(34)
        for _, p in ipairs(istable(cfg.PointsAccueil) and cfg.PointsAccueil or {}) do
            if #m.points >= 3 then break end
            if istable(p) then
                local bloc = A.Riche(UI, tostring(p.texte or ""), ST_POINT, dedans - retrait)
                m.points[#m.points + 1] = { titre = A.T(tostring(p.titre or "")), bloc = bloc, y = y }
                y = y + S(24) + bloc.h + S(14)
            end
        end
        y = y + S(8)

        -- langue (version anglaise) : celle en cours en plein ; choisie sans quitter la fenêtre
        local x = pad
        local boutons = {}
        if LBDH_Langue and LBDH_Langue.Anglais then
            local en = LBDH_Langue.Anglais()
            for _, l in ipairs({ { "fr", "Français", not en }, { "en", "English", en } }) do
                local b = Bouton(l[2], l[3] and "primary" or "secondary", nil, nil, l[1])
                b:SetSize(math.max(b:GetWide(), S(110)), S(34))
                boutons[#boutons + 1] = { b = b, x = x, y = y }
                x = x + b:GetWide() + S(10)
            end
            y = y + S(34) + S(12)
            x = pad
        end

        local actions = {
            { "commencer", "Commencer", "primary", "arrow-right", true, S(150) },
            { "regles", "L'essentiel du règlement", "secondary", "book-open", false, 0 },
            { "passer", "Passer", "ghost", nil, nil, 0 },
        }
        for _, a in ipairs(actions) do
            local b = Bouton(a[2], a[3], a[4], a[5], a[1])
            b:SetSize(math.max(b:GetWide(), a[6]), S(38))
            -- écran étroit ou libellés longs : le bouton passe à la ligne
            if x > pad and x + b:GetWide() > pad + dedans then
                x = pad
                y = y + S(38) + S(10)
            end
            boutons[#boutons + 1] = { b = b, x = x, y = y }
            x = x + b:GetWide() + S(10)
        end
        y = y + S(38) + S(20)

        -- rappel de !guide, puis la ligne en anglais si elle existe
        m.pied = A.Riche(UI, A.GrasCommandes(A.T(PIED)), ST_PIED, dedans, true)
        m.yPied = y
        y = y + m.pied.h
        local en = cfg.LigneAnglaise
        if isstring(en) and en ~= "" then
            m.anglais = A.Riche(UI, A.GrasCommandes(en), ST_ANGLAIS, dedans, true)
            m.yAnglais = y + S(4)
            y = m.yAnglais + m.anglais.h
        end

        m.H = y + pad
        m.bx = math.min(S(120), math.floor((ScrW() - W) / 2))
        m.by = math.max(S(20), math.floor((ScrH() - m.H) / 2))
        for _, p in ipairs(boutons) do p.b:SetPos(m.bx + p.x, m.by + p.y) end
        self.mise = m
    end

    fr.Paint = function(self, w, h)
        local C = UI.Colors
        local m = self.mise
        surface.SetDrawColor(UI.Alpha(C.Veil, 110))
        surface.DrawRect(0, 0, w, h)
        if not m then return end

        local bx, by, pad = m.bx, m.by, m.pad
        UI.RoundRect(bx, by, m.W, m.H, S(12), C.Line)
        UI.RoundRect(bx + 1, by + 1, m.W - 2, m.H - 2, S(12) - 1, C.Surface1)

        -- en-tête
        local r = m.rond
        local ty = by + m.yTete
        UI.RoundRect(bx + pad, ty, r * 2, r * 2, r, UI.Mix(C.Surface1, C.Accent, 0.16))
        UI.DrawIcon("hand-waving", bx + pad + r, ty + r, 18, C.Accent)
        local tx = bx + pad + r * 2 + S(14)
        UI.TextMidFit(self, m.titre, UI.Font(24, 700), tx, ty + S(9), m.W - pad - (tx - bx), C.Text)
        UI.TextMid(SURTITRE, UI.Font(13, 500), tx, ty + S(31), C.Text2)

        A.DessinerRiche(UI, m.chapo, bx + pad, by + m.yChapo)

        for i, p in ipairs(m.points) do
            local cy = by + p.y + S(11)
            UI.TextMid(tostring(i), UI.Font(20, 700), bx + pad, cy, C.Accent)
            UI.TextMid(p.titre, UI.Font(14, 700), bx + pad + S(34), cy, C.Text)
            A.DessinerRiche(UI, p.bloc, bx + pad + S(34), by + p.y + S(24))
        end

        A.DessinerRiche(UI, m.pied, bx + pad, by + m.yPied)
        if m.anglais then A.DessinerRiche(UI, m.anglais, bx + pad, by + m.yAnglais) end
    end
    -- un clic sur le voile ne fait rien : la fenêtre se ferme par ses boutons, par Échap ou par la touche du F4

    fr.Think = function(self)
        if not self.fermeture and self.mise and self.mise.cfg ~= A.Cfg() then self:Construire() end
    end

    fr.OnKeyCodePressed = function(self, code)
        if not self.fermeture and code == ToucheF4() then self:Choisir("f4") end
    end

    -- Échap : comme « Commencer », sans laisser s'ouvrir le menu du jeu. Retenu aussi pendant le fondu de sortie.
    hook.Add("OnPauseMenuShow", "LBDH_Accueil_Arrivee", function()
        if not IsValid(fr) then return end
        fr:Choisir("commencer")
        return false
    end)

    -- Une fenêtre rouverte pendant le fondu de l'ancienne a déjà reposé le crochet : il lui reste.
    fr.OnRemove = function(self)
        if A.PanneauAccueil ~= self then return end
        hook.Remove("OnPauseMenuShow", "LBDH_Accueil_Arrivee")
        A.PanneauAccueil = nil
    end

    fr:Construire()
    UI.Sound("open")
    return fr
end

--[[---------------------------------------------------------------------------
    Ouverture
-----------------------------------------------------------------------------]]

function A.AccueilOuvert()
    return IsValid(A.PanneauAccueil) and not A.PanneauAccueil.fermeture
end

-- Public : le guide (« Revoir l'accueil ») la rouvre à la demande.
function A.OuvrirAccueil()
    local p = A.PanneauAccueil
    if IsValid(p) then
        if not p.fermeture then
            p:MakePopup()
            return p
        end
        p:Remove()
    end
    local UI = A.UIv3()
    if not UI then
        A.SansLib("L'accueil demande LimuleLib v3. Tape !guide pour l'aide.")
        return nil
    end
    A.AccueilMontre = true
    return Creer(UI)
end

-- L'écran, l'échelle de l'interface ou la langue changent : la fenêtre ouverte est refaite à la bonne taille.
local function Refaire()
    local p = A.PanneauAccueil
    if IsValid(p) and not p.fermeture and p.Construire then
        timer.Simple(0, function()
            if IsValid(p) and not p.fermeture then p:Construire() end
        end)
    end
end
hook.Add("OnScreenSizeChanged", "LBDH_Accueil_Arrivee", Refaire)
hook.Add("Limule.UI.ScaleChanged", "LBDH_Accueil_Arrivee", Refaire)
hook.Add("LBDH_LangueChangee", "LBDH_Accueil_Arrivee", Refaire)

-- Une seule fois par session, au moins 4 s après l'entrée en jeu (la lettre du courrier et les astuces de Sandbox
-- passent d'abord), joueur vivant, écran libre, lib prête. Le serveur garde « vu » ; A.AccueilMontre évite un
-- second passage avant sa réponse.
hook.Add("InitPostEntity", "LBDH_Accueil_Entree", function()
    A.EntreeT = RealTime()
end)
if not A.EntreeT and IsValid(LocalPlayer()) then A.EntreeT = RealTime() end

local prochain = 0
hook.Add("Think", "LBDH_Accueil_Arrivee", function()
    local now = RealTime()
    if now < prochain then return end
    prochain = now + 0.5
    if A.AccueilMontre or not A.EntreeT or now - A.EntreeT < 4 then return end
    if not A.Guide() or A.Etat.vu or A.Cfg().Accueil == false then return end
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:Alive() or A.EcranOccupe() or not A.UIv3() then return end
    A.OuvrirAccueil()
end)

-- L'ancienne fenêtre peignait son voile sous le HUD : ce crochet n'existe plus (rechargement à chaud).
hook.Remove("HUDPaintBackground", "LBDH_Accueil_Voile")
hook.Remove("OnScreenSizeChanged", "LBDH_Accueil_Ecrans")

-- Rechargement à chaud : le panneau ouvert garde les anciennes méthodes.
if IsValid(A.PanneauAccueil) then
    local ouvert = not A.PanneauAccueil.fermeture
    A.PanneauAccueil:Remove()
    A.PanneauAccueil = nil
    if ouvert then A.OuvrirAccueil() end
end


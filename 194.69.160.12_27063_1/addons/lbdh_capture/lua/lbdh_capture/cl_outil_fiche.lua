-- oink.industries
-- lua source: addons/lbdh_capture/lua/lbdh_capture/cl_outil_fiche.lua
--[[ LBDH Capture - client : la fiche d'un point et les réglages de la map (outil des points, clic droit).

     Refaites le 10/11 avec les composants de LimuleLib v3 seulement (sa demande : « il faut les refaire avec la
     lib v3, pas simplement les convertir ») :
       - champs en LimuleUIEntry, secteur en LimuleUISelect, temps et effectifs en LimuleUINumber (− valeur +,
         MAJ = cinq pas), interrupteurs en LimuleUIToggle, boutons en LimuleUIButton, croix en
         LimuleUIIconButton, corps en LimuleUIScroll ;
       - le camp qui tient le point et le camp de départ sont des boutons côte à côte, celui du camp choisi à sa
         couleur ;
       - cadre, en-tête (icône dans un rond, titre, sous-titre) et lignes en UI.RoundRect, UI.DrawIcon et
         UI.TextMid, couleurs lues dans UI.Colors au dessin, polices UI.Font 13 et 20, libellés en casse normale ;
       - la suppression d'un point passe par UI.Confirm (avant : deux clics sur le même bouton).
     Avant : DButton, DTextEntry, DComboBox, DLabel et DScrollPanel peints à la main, police Oswald en capitales.

     Même disposition : panneau à droite de l'écran, sans voile (on règle le point en le regardant), souris
     visible. Chaque réglage part tout de suite au serveur et s'enregistre (état en bas de la fiche). Le lien
     « Réglages de la map » / « Retour au point » est maintenant le bouton en bas à droite. Clic droit sur la
     fiche, la croix ou Échap (hook OnPauseMenuShow, posé à l'ouverture, retiré à la fermeture) la ferment.

     Sans la lib v3 : un message, la fiche ne s'ouvre pas (le tracé et les poignées de l'outil marchent sans). ]]

LBDH_Capture = LBDH_Capture or {}
local C = LBDH_Capture
local F = C.Formes
local O = C.Outil

local A = { REGLER = 3, SUPPRIMER = 6, DONNER = 8, CARTE = 9, BASE = 10 }

local GRIS_NEUTRE = Color(120, 120, 125)

local Fiche = O.fiche or {}
O.fiche = Fiche

--[[----------------------------------------------------------------------------
    Petites briques
------------------------------------------------------------------------------]]

local function Bouton(UI, parent, texte, variante, fn, icone)
    local b = vgui.Create("LimuleUIButton", parent)
    b:SetVariant(variante or "secondary")
    if icone then b:SetIcon(icone) end
    b:SetLabel(texte)
    b:SetTall(UI.S(30))
    b.DoClick = function(self) fn(self) end
    return b
end

-- Bouton d'une action qui retire quelque chose : texte et survol à la couleur d'alerte du thème.
local function PeindreAlerte(UI, b)
    b.Paint = function(s, w, h)
        local Cl = UI.Colors
        local hov = UI.Anim(s, "h", s:IsHovered() and 1 or 0, 18)
        UI.RoundRect(0, 0, w, h, UI.R(), UI.Mix(Cl.Surface3, Cl.Bad, 0.12 + 0.14 * hov))
        UI.TextMid(s:GetLabel(), s:LabelFont(), math.Round(w / 2), h / 2 + (s:IsDown() and 1 or 0), Cl.Bad, TEXT_ALIGN_CENTER)
        return true
    end
end

--[[ Choix exclusif entre camps : { { libellé, valeur, couleur }, ... }, des boutons côte à côte. Celui de la valeur
     en cours prend la couleur de son camp ; les autres restent des boutons gris du thème. ]]
local function Choix(UI, parent, options, fn)
    local S = UI.S
    local p = vgui.Create("Panel", parent)
    p.boutons = {}
    local x = 0
    for _, o in ipairs(options) do
        local b = Bouton(UI, p, o[1], "secondary", function() fn(o[2]) end)
        b:SetPos(x, 0)
        b.valeur, b.couleur = o[2], o[3]
        x = x + b:GetWide() + S(6)
        p.boutons[#p.boutons + 1] = b
    end
    p:SetSize(math.max(0, x - S(6)), S(30))
    function p:Choisir(v)
        if v == self.valeur then return end
        self.valeur = v
        for _, b in ipairs(self.boutons) do
            if b.valeur == v then
                b:SetColors(b.couleur, UI.Mix(b.couleur, color_white, 0.14), color_white)
            else
                b.colors = nil   -- retour aux couleurs de la variante, lues dans le thème à chaque dessin
            end
        end
    end
    return p
end

-- − valeur + : pas, bornes, unité. MAJ enfoncée : cinq pas d'un coup. La valeur part au serveur une fois
-- la saisie posée (un tiers de seconde sans changement), bornée ici ; le serveur la revérifie.
local nNombres = 0
local function Nombre(UI, parent, pas, mini, maxi, unite, fn)
    nNombres = nNombres + 1
    local attente = "lbdh_capture_fiche_nombre_" .. nNombres
    local n = vgui.Create("LimuleUINumber", parent)
    n:SetMinMax(mini, maxi)
    n:SetStep(pas)
    if unite then n:SetUnit(unite) end
    n:SetSize(UI.S(150), UI.S(34))
    n.Think = function(s)
        local maj = input.IsKeyDown(KEY_LSHIFT) or input.IsKeyDown(KEY_RSHIFT)
        s:SetStep(pas * (maj and 5 or 1))
    end
    n.OnChange = function(s, v)
        v = math.Clamp(math.Round(tonumber(v) or mini), mini, maxi)
        timer.Create(attente, 0.35, 1, function()
            if IsValid(s) and v ~= s.envoyee then
                s.envoyee = v
                fn(v)
            end
        end)
    end
    n.OnRemove = function() timer.Remove(attente) end
    -- valeur venue du serveur : affichée sans repartir
    function n:Poser(v)
        self.envoyee = v
        self:SetValue(v)
    end
    return n
end

-- Champ de texte : la valeur part à Entrée ou quand on quitte le champ, si elle a changé et n'est pas vide.
local function Saisie(UI, parent, largeur, fn)
    local e = vgui.Create("LimuleUIEntry", parent)
    e:SetSize(UI.S(largeur), UI.S(34))
    e.entry.LBDH_LangueBrut = true   -- nom de lieu : jamais traduit
    local function Valider(self, v)
        v = string.Trim(v or self:GetValue() or "")
        if v ~= "" and v ~= self.initiale then
            self.initiale = v
            fn(v)
        end
    end
    e.OnEnter = Valider
    e.OnBlur = Valider
    function e:Poser(v)
        self.initiale = v
        if not self:HasFocus() then self:SetValue(v) end
    end
    return e
end

--[[----------------------------------------------------------------------------
    Panneau
------------------------------------------------------------------------------]]

local LARGEUR, MARGE = 460, 24

local function Envoyer(action, fn) O.Envoyer(action, fn) end

local function Regler(cle, t)
    Envoyer(A.REGLER, function()
        net.WriteString(cle)
        net.WriteString(util.TableToJSON(t))
    end)
end

local function ReglerCarte(t)
    Envoyer(A.CARTE, function() net.WriteString(util.TableToJSON(t)) end)
end

-- Ligne : libellé à gauche, contrôle à droite, filet dessous.
local function Ligne(UI, corps, libelle, controle, hauteur)
    local l = vgui.Create("Panel", corps)
    l:Dock(TOP)
    l:SetTall(UI.S(hauteur or 46))
    l.libelle = libelle
    l.Paint = function(s, w, h)
        local Cl = UI.Colors
        surface.SetDrawColor(Cl.Line)
        surface.DrawRect(0, h - 1, w, 1)
        if s.libelle ~= "" then UI.TextMid(s.libelle, UI.Font(13, 500), 0, s.yLibelle or h / 2, Cl.Text2) end
    end
    if controle then
        controle:SetParent(l)
        l.PerformLayout = function(_, w, h)
            controle:SetPos(w - controle:GetWide(), math.floor((h - controle:GetTall()) / 2))
        end
    end
    return l
end

function Fiche.Statut(texte, ok)
    Fiche.statut = { texte = texte, ok = ok, t = RealTime() }
end

function O.FermerFiche()
    local ouverte = IsValid(Fiche.pnl)
    if ouverte then Fiche.pnl:Remove() end
    Fiche.pnl, Fiche.cle, Fiche.vue = nil, nil, nil
    hook.Remove("OnPauseMenuShow", "lbdh_capture_fiche")
    if ouverte then
        local UI = C.UIv3()
        if UI then UI.Sound("close") end
    end
end

--[[ Cadre de la fiche : en-tête, corps qui défile, pied (état de l'enregistrement, lien vers l'autre vue).
       icone         icône de l'en-tête
       titre, sous   fonctions qui rendent le titre et le sous-titre (relus à chaque dessin)
       lien, fnLien  libellé et action du bouton du pied (facultatifs), icLien son icône
     Renvoie la fenêtre et le corps, ou nil sans la lib. ]]
local function Cadre(icone, titre, sous, lien, fnLien, icLien)
    local UI = C.UIv3()
    if not UI then
        C.Notifier("La fiche des points demande LimuleLib v3.", "ERROR", nil, "lbdh_capture_outil")
        return nil
    end
    local dejaOuverte = IsValid(Fiche.pnl)
    if dejaOuverte then Fiche.pnl:Remove() end   -- changement de vue : ni son de fermeture ni d'ouverture
    Fiche.pnl, Fiche.cle, Fiche.vue = nil, nil, nil

    local S = UI.S
    local f = vgui.Create("EditablePanel")
    f:SetSize(S(LARGEUR), math.min(ScrH() - S(160), S(740)))
    f:SetPos(ScrW() - S(LARGEUR) - S(44), S(130))
    f:MakePopup()
    f:SetKeyboardInputEnabled(true)
    f:DockPadding(S(MARGE), S(MARGE), S(MARGE), S(14))
    f.Paint = function(_, w, h)
        local Cl = UI.Colors
        UI.RoundRect(0, 0, w, h, S(12), Cl.Line)
        UI.RoundRect(1, 1, w - 2, h - 2, S(12) - 1, Cl.Surface1)
    end
    f.OnMousePressed = function(_, code) if code == MOUSE_RIGHT then O.FermerFiche() end end
    Fiche.pnl = f

    -- En-tête : icône dans un rond, titre, sous-titre ; la croix à droite.
    local tete = vgui.Create("Panel", f)
    tete:Dock(TOP)
    tete:SetTall(S(52))
    tete.Paint = function(s, w)
        local Cl = UI.Colors
        local r = S(18)
        UI.RoundRect(0, 0, r * 2, r * 2, r, UI.Mix(Cl.Surface1, Cl.Accent, 0.16))
        UI.DrawIcon(icone, r, r, 18, Cl.Accent)
        local tx = r * 2 + S(12)
        UI.TextMidFit(s, titre(), UI.Font(20, 700), tx, S(8), w - tx - S(38), Cl.Text)
        UI.TextMidFit(s, sous(), UI.Font(13, 500), tx, S(29), w - tx - S(38), Cl.Text2)
    end
    tete.OnMousePressed = f.OnMousePressed
    local croix = vgui.Create("LimuleUIIconButton", tete)
    croix:SetIcon("x", 16)
    croix.DoClick = function() O.FermerFiche() end
    tete.PerformLayout = function(_, w) croix:SetPos(w - croix:GetWide(), S(4)) end

    -- Pied : état de l'enregistrement à gauche, lien vers l'autre vue à droite (posé avant le corps : Dock BOTTOM).
    local pied = vgui.Create("Panel", f)
    pied:Dock(BOTTOM)
    pied:SetTall(S(44))
    local bLien
    if lien then
        bLien = Bouton(UI, pied, lien, "ghost", fnLien, icLien)
        pied.PerformLayout = function(_, w, h) bLien:SetPos(w - bLien:GetWide(), h - bLien:GetTall()) end
    end
    pied.Paint = function(s, w, h)
        local Cl = UI.Colors
        local cy = h - S(15)
        local dispo = w - (bLien and (bLien:GetWide() + S(10)) or 0)
        local st = Fiche.statut
        if st and RealTime() - st.t < 5 then
            local coul = st.ok and Cl.Ok or Cl.Bad
            UI.DrawIcon(st.ok and "check-circle" or "x-circle", S(7), cy, 14, coul)
            UI.TextMidFit(s, st.texte, UI.Font(13, 500), S(22), cy, dispo - S(22), coul)
        else
            UI.TextMidFit(s, "Clic droit : fermer la fiche", UI.Font(13, 500), 0, cy, dispo, Cl.Text3)
        end
    end
    pied.OnMousePressed = f.OnMousePressed

    local corps = vgui.Create("LimuleUIScroll", f)
    corps:Dock(FILL)
    corps:DockMargin(0, S(8), 0, 0)

    --[[ Échap : le menu du jeu ne s'ouvre pas, la fiche se ferme. Si la question d'UI.Confirm est ouverte
         par-dessus (suppression), c'est elle qui se ferme d'abord : le hook de la lib s'en charge. ]]
    hook.Add("OnPauseMenuShow", "lbdh_capture_fiche", function()
        if not IsValid(Fiche.pnl) then return end
        if IsValid(UI.Dialog) then return end
        O.FermerFiche()
        return false
    end)

    if not dejaOuverte then UI.Sound("open") end
    return f, corps, UI
end

--[[----------------------------------------------------------------------------
    Fiche d'un point
------------------------------------------------------------------------------]]

local function CampActuel(cle)
    for _, z in pairs(C.Zones or {}) do
        if z.cle == cle then return z.owner end
    end
end

function O.OuvrirFiche(cle)
    local p = O.Point(cle)
    if not p then return end

    local function P() return O.Point(cle) or p end
    local function Rang()
        for i, q in ipairs(O.carte.points) do if q.cle == cle then return i end end
        return 0
    end
    local titreMap = (O.carte.titre and O.carte.titre ~= "") and O.carte.titre or game.GetMap()

    local f, corps, UI = Cadre("flag", function() return tostring(P().nom or "") end,
        function() return titreMap .. " · point " .. Rang() .. " sur " .. #O.carte.points end,
        "Réglages de la map", function() O.OuvrirReglagesMap() end, "gear-six")
    if not f then return end
    local S = UI.S
    Fiche.cle, Fiche.vue = cle, "point"
    local maj = {}
    Fiche.maj = maj

    -- Nom
    local nom = Saisie(UI, corps, 230, function(v) Regler(cle, { nom = v }) end)
    Ligne(UI, corps, "Nom", nom)
    maj[#maj + 1] = function(q) nom:Poser(q.nom) end

    -- Secteur
    local sect = vgui.Create("LimuleUISelect", corps)
    sect:SetSize(S(230), S(34))
    sect.OnSelect = function(_, v) Regler(cle, { secteur = v }) end
    Ligne(UI, corps, "Secteur", sect)
    maj[#maj + 1] = function(q)
        local options = { { value = 0, label = C.Tr("Aucun (capture libre)") } }
        for i, s in ipairs(O.carte.secteurs or {}) do
            options[#options + 1] = { value = i, label = C.Lettre(i) .. " · " .. s.nom }
        end
        sect:SetOptions(options)
        sect:SetValue(q.secteur or 0)
    end

    -- Camp actuel
    local camp = Choix(UI, corps, { { "Neutre", "neutre", GRIS_NEUTRE }, { "Alliés", "Alliés", C.CouleurFaction("Alliés") },
        { "Axe", "Axe", C.CouleurFaction("Axe") } },
        function(v)
            Envoyer(A.DONNER, function() net.WriteString(cle) net.WriteUInt(C.CodeFaction(v ~= "neutre" and v or nil), 2) end)
        end)
    Ligne(UI, corps, "Tenu par", camp)
    camp.Think = function(self) self:Choisir(CampActuel(cle) or "neutre") end

    -- Temps et effectifs
    local tp = Nombre(UI, corps, 10, 10, 600, "s", function(v) Regler(cle, { temps_prise = v }) end)
    Ligne(UI, corps, "Temps de prise", tp)
    local tn = Nombre(UI, corps, 10, 10, 600, "s", function(v) Regler(cle, { temps_neutralisation = v }) end)
    Ligne(UI, corps, "Temps de neutralisation", tn)
    local mz = Nombre(UI, corps, 1, 1, 16, nil, function(v) Regler(cle, { min_zone = v }) end)
    Ligne(UI, corps, "Attaquants minimum", mz)
    local ms = Nombre(UI, corps, 1, 0, 64, nil, function(v) Regler(cle, { min_serveur = v }) end)
    Ligne(UI, corps, "Joueurs minimum sur le serveur", ms)
    local ue = vgui.Create("LimuleUIToggle", corps)
    ue.OnChange = function(_, v) Regler(cle, { usage_e = v }) end
    Ligne(UI, corps, "Prise lancée avec E au mât", ue)
    maj[#maj + 1] = function(q)
        tp:Poser(q.temps_prise)
        tn:Poser(q.temps_neutralisation)
        mz:Poser(q.min_zone)
        ms:Poser(q.min_serveur)
        ue:SetValue(q.usage_e == true, true)
    end

    -- Zone : trois actions, le résumé de la forme dessous
    local barre = vgui.Create("Panel", corps)
    local function Tracer(but)
        O.FermerFiche()
        O.Tracer(but, cle, nil)
        O.Message(but == "trou" and "Dessinez le trou (R pour changer de forme)." or "Dessinez la zone (R pour changer de forme).")
    end
    local b1 = Bouton(UI, barre, "Redessiner", "primary", function() Tracer("remplacer") end)
    local b2 = Bouton(UI, barre, "+ Morceau", "secondary", function() Tracer("morceau") end)
    local b3 = Bouton(UI, barre, "+ Trou", "secondary", function() Tracer("trou") end)
    PeindreAlerte(UI, b3)
    b2:SetPos(b1:GetWide() + S(6), 0)
    b3:SetPos(b1:GetWide() + b2:GetWide() + S(12), 0)
    barre:SetSize(b1:GetWide() + b2:GetWide() + b3:GetWide() + S(12), S(30))
    local lz = Ligne(UI, corps, "Zone", nil, 80)
    lz.yLibelle = S(23)
    barre:SetParent(lz)
    local resume = ""
    lz.PerformLayout = function(_, w) barre:SetPos(w - barre:GetWide(), S(8)) end
    lz.PaintOver = function(s, w)
        UI.TextMidFit(s, resume, UI.Font(13, 500), 0, S(58), w, UI.Colors.Text)
    end
    maj[#maj + 1] = function(q) resume = F.Resume(q._zone) end

    -- Drapeau
    local dep = Bouton(UI, corps, "Déplacer le drapeau", "secondary", function()
        O.FermerFiche()
        O.cibleDeplacement = cle
        O.mode = "deplacer"
    end, "arrows-out-cardinal")
    Ligne(UI, corps, "Drapeau", dep)

    -- Suppression : la question de la lib (case à cocher, puis le bouton).
    local sup = Bouton(UI, corps, "Supprimer le point", "secondary", function()
        UI.Confirm({
            kind = "danger",
            title = C.Tr("Supprimer le point ?"),
            text = C.Tr(string.format("« %s », sa zone et son drapeau sont retirés de la map.", tostring(P().nom or ""))),
            confirm = "Supprimer",
            cancel = "Annuler",
            onConfirm = function()
                Envoyer(A.SUPPRIMER, function() net.WriteString(cle) end)
                O.FermerFiche()
                O.selection = nil
            end,
        })
    end)
    PeindreAlerte(UI, sup)
    sup:SetWide(S(230))
    Ligne(UI, corps, "", sup, 52)

    function Fiche.Rafraichir()
        if Fiche.vue ~= "point" then return end
        local q = O.Point(cle)
        if not q then O.FermerFiche() return end
        for _, fn in ipairs(maj) do fn(q) end
    end
    Fiche.Rafraichir()
end

--[[----------------------------------------------------------------------------
    Réglages de la map
------------------------------------------------------------------------------]]

function O.OuvrirReglagesMap()
    -- point d'où l'on vient (gardé si la vue se refait : changement d'échelle de l'interface)
    local retour = Fiche.cle or (Fiche.vue == "map" and Fiche.retour) or nil
    local f, corps, UI = Cadre("gear-six", function() return "Réglages de la map" end, function() return game.GetMap() end,
        retour and "Retour au point" or nil, function() O.OuvrirFiche(retour) end, "arrow-left")
    if not f then return end
    local S = UI.S
    Fiche.vue, Fiche.retour = "map", retour
    local c = O.carte

    local titre = Saisie(UI, corps, 230, function(v) ReglerCarte({ titre = v }) end)
    titre:Poser(c.titre or "")
    Ligne(UI, corps, "Nom affiché", titre)

    local ordre = vgui.Create("LimuleUIToggle", corps)
    ordre.OnChange = function(_, v) ReglerCarte({ ordre = v }) end
    Ligne(UI, corps, "Ordre de capture par secteurs", ordre)

    local depart = Choix(UI, corps, { { "Alliés", "Alliés", C.CouleurFaction("Alliés") }, { "Axe", "Axe", C.CouleurFaction("Axe") } },
        function(v) ReglerCarte({ depart = v }) end)
    Ligne(UI, corps, "Camp qui part du secteur A", depart)

    -- Secteurs : une ligne par secteur, nom modifiable.
    Ligne(UI, corps, "Secteurs", nil, 36)
    local function NomsSecteurs()
        local t = {}
        for i, s in ipairs(O.carte.secteurs or {}) do t[i] = s.nom end
        return t
    end
    local liste = vgui.Create("Panel", corps)
    liste:Dock(TOP)
    -- champs des noms de secteurs, gardés ici pour savoir si l'un d'eux est en cours de saisie
    local champs = {}
    local function ConstruireSecteurs()
        liste:Clear()
        champs = {}
        local n = #(O.carte.secteurs or {})
        for i = 1, n do
            local e = Saisie(UI, liste, 280, function(v)
                local t = NomsSecteurs()
                t[i] = v
                ReglerCarte({ secteurs = t })
            end)
            e:Poser(O.carte.secteurs[i].nom)
            champs[#champs + 1] = e
            Ligne(UI, liste, "Secteur " .. C.Lettre(i), e, 42)
        end
        local barre = vgui.Create("Panel", liste)
        barre:Dock(TOP)
        barre:SetTall(S(46))
        local plus = Bouton(UI, barre, "+ Secteur", "primary", function()
            local t = NomsSecteurs()
            if #t >= 26 then return end
            t[#t + 1] = "Secteur " .. C.Lettre(#t + 1)
            ReglerCarte({ secteurs = t })
        end)
        plus:SetPos(0, S(8))
        if n > 0 then
            local moins = Bouton(UI, barre, "− Retirer le dernier", "secondary", function()
                local t = NomsSecteurs()
                table.remove(t)
                ReglerCarte({ secteurs = t })
            end)
            PeindreAlerte(UI, moins)
            moins:SetPos(plus:GetWide() + S(6), S(8))
        end
        liste:SetTall(S(42) * n + S(46))
        liste:InvalidateLayout(true)
    end

    local function Base(camp)
        return Bouton(UI, corps, "Poser ici (où je suis)", "secondary", function()
            Envoyer(A.BASE, function() net.WriteUInt(C.CodeFaction(camp), 2) net.WriteVector(LocalPlayer():GetPos()) end)
        end, "map-pin")
    end
    Ligne(UI, corps, "Base alliée", Base("Alliés"))
    Ligne(UI, corps, "Base de l'Axe", Base("Axe"))

    local nb = -1
    function Fiche.Rafraichir()
        if Fiche.vue ~= "map" then return end
        ordre:SetValue(O.carte.ordre == true, true)
        depart:Choisir(O.carte.depart)
        titre:Poser(O.carte.titre or "")
        local n = #(O.carte.secteurs or {})
        local focus = false
        for _, e in ipairs(champs) do if IsValid(e) and e:HasFocus() then focus = true end end
        if n ~= nb or not focus then
            nb = n
            ConstruireSecteurs()
        end
    end
    Fiche.Rafraichir()
end

-- L'échelle de l'interface change : la fiche ouverte se refait à la bonne taille, sur la même vue.
hook.Add("Limule.UI.ScaleChanged", "lbdh_capture_fiche", function()
    if not IsValid(Fiche.pnl) then return end
    timer.Simple(0, function()
        if not IsValid(Fiche.pnl) then return end
        if Fiche.vue == "map" then
            O.OuvrirReglagesMap()
        elseif Fiche.cle then
            O.OuvrirFiche(Fiche.cle)
        end
    end)
end)


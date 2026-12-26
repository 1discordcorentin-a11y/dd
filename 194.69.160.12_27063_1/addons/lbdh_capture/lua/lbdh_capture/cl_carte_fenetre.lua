-- oink.industries
-- lua source: addons/lbdh_capture/lua/lbdh_capture/cl_carte_fenetre.lua
--[[ LBDH Capture - client : carte M « Carte du front », la fenêtre.

     Refaite le 10/11 avec les composants de LimuleLib v3 seulement (sa demande : « il faut les refaire avec la
     lib v3, pas simplement les convertir ») :
       - voile du thème et boîte centrée en UI.RoundRect ; en-tête (icône dans un rond, titre, aide) en haut de
         la colonne, croix de fermeture en LimuleUIIconButton ;
       - la liste des secteurs est un LimuleUIScroll (une rangée par secteur, dans l'ordre de mon camp) : survol
         = contour du secteur sur la carte, clic = la vue s'y centre ;
       - les trois fonds et le quadrillage sont des LimuleUIButton (le fond choisi en bouton plein), en casse
         normale ; (12/11) les sons de capture sont passés au menu C (Réglages), la légende est retirée et
         leur place va aux escouades du camp (ww2_squads, crochet LBDH_Carte_Escouades) ;
       - légende, ordre du commandement et pied de carte en UI.RoundRect, UI.DrawIcon et UI.TextMid, polices
         UI.Font 13, 14 et 20, couleurs lues dans UI.Colors au dessin.
     Avant : fond plein écran opaque, boutons et liste dessinés à la main dans un seul Paint (zones de clic
     calculées), police Oswald en capitales espacées, sons du jeu, Échap guetté dans un Think.

     Même disposition : la vue carrée à gauche (cl_carte.lua, inchangée dans son principe), la colonne à droite
     (secteurs, ordre, escouades du camp, affichage), la case et les commandes sous la carte. On peut toujours bouger
     pendant que la carte est ouverte (le clavier reste au jeu) ; M referme, Échap aussi (hook OnPauseMenuShow,
     posé à l'ouverture et retiré à la fermeture). La vue utilise les maillages de cl_aa.lua, qui ignorent le
     fondu des panneaux : la fenêtre s'ouvre et se ferme donc sans fondu.

     Sans la lib v3 : la touche répond par un message, rien ne s'ouvre. ]]

LBDH_Capture = LBDH_Capture or {}
local C = LBDH_Capture
local Carte = C.Carte

local function CfgCarte() return C.Config.Carte or {} end

-- Convars créées par cl_carte.lua et cl_sons.lua, chargés avant ce fichier.
local cvActive = GetConVar("lbdh_capture_carte")
local cvPhoto = GetConVar("lbdh_capture_carte_photo")

local Signaler, Dire = Carte.Signaler, Carte.Dire

local OR = Color(214, 162, 60)   -- secteur à prendre : la couleur de son contour sur la carte

--[[----------------------------------------------------------------------------
    Sécurité : la carte se coupe toute seule si elle a fait tomber le jeu

    Des joueurs tombaient à l'instant où ils ouvraient la carte (04/10). Un crash
    du moteur ne laisse AUCUNE trace Lua, ne se reproduit pas chez nous, et peut
    venir du pilote graphique aussi bien que d'un format de cible refusé : au lieu
    de deviner une fois de plus, la carte se surveille elle-même.

    On pose un témoin dans data/ avant d'ouvrir, et on l'efface deux secondes plus
    tard — ce délai couvre l'ouverture, le premier dessin ET le relevé aérien. Si
    le jeu tombe pendant ce temps, le témoin reste. Au chargement suivant on le
    trouve, et on dégrade d'un cran en le disant au joueur :

      cran 1 — plus de photo aérienne (plus aucune cible de rendu, plus de RenderView) ;
      cran 2 — la touche n'ouvre plus rien (24/10 : la carte d'origine de mg_ctf,
               ancien cran 2, est partie avec mg_ctf).

    Un joueur qui veut tout retrouver tape lbdh_capture_carte_reparer.
------------------------------------------------------------------------------]]

local TEMOIN = "lbdh_capture_carte_temoin.txt"

-- Posee une seule fois, au premier chargement de cette version.
local cvAncienneRendue = CreateClientConVar("lbdh_capture_carte_ancienne_rendue", "0", true, false,
    "1 : la coupure d'avant le 29/10 a deja ete rendue une fois")

-- Dernier cran : la touche ne doit plus rien ouvrir du tout chez ce joueur — et
-- le serveur doit le savoir (journal de la carte).
local cvBloquee = CreateClientConVar("lbdh_capture_carte_bloquee", "0", true, false,
    "1 : la touche de la carte n'ouvre plus rien (posé seul après trois plantages)")

-- `etat` : le cran que l'on perdra si le jeu tombe maintenant — "photo" ou
-- "carte" (la carte sans photo).
local function PoserTemoin(etat)
    file.Write(TEMOIN, etat or (cvPhoto:GetBool() and "photo" or "carte"))

    timer.Create("lbdh_capture_carte_temoin", 2, 1, function()
        if file.Exists(TEMOIN, "DATA") then file.Delete(TEMOIN) end
    end)
end

--[[ Le cran photo se rattrape tout seul (29/10) -------------------------------
    Relevé du journal de la prod : 7 joueurs coupés au cran photo depuis le
    06/10, 2 seulement ont tapé la commande. Les autres jouaient sans vue
    aérienne sans le savoir, et nous l'ont signalé par capture d'écran.

    Or un témoin resté dans data/ ne prouve pas que la carte ait fait tomber le
    jeu : il suffit que GMod se ferme dans les deux secondes qui suivent
    l'ouverture, pour n'importe quelle raison. Un seul incident ne vaut donc pas
    condamnation.

      1er incident  -> photo coupée pour CETTE session seulement, rendue d'office
                       au chargement suivant (marqueur « essai ») ;
      2e  incident  -> coupée pour de bon, comme avant.

    Le compteur est remis à zéro par lbdh_capture_carte_reparer. Les crans carte
    et origine ne changent pas : à ce stade on a déjà deux plantages derrière
    nous.
]]
local cvIncidents = CreateClientConVar("lbdh_capture_carte_incidents", "0", true, false,
    "Nombre de fois ou la carte est tombee au cran photo (0 remis par lbdh_capture_carte_reparer)")
local cvEssai = CreateClientConVar("lbdh_capture_carte_photo_essai", "0", true, false,
    "1 : la photo est coupee pour cette session seulement, elle revient au chargement suivant")

-- Rend la photo quand elle n'a ete coupee que pour un essai, et rattrape les
-- coupures posees AVANT ce correctif (compteur absent = ancienne coupure).
local function RendrePhoto()
    if cvEssai:GetBool() then
        RunConsoleCommand("lbdh_capture_carte_photo_essai", "0")
        RunConsoleCommand("lbdh_capture_carte_photo", "1")
        Signaler("photo rendue apres un seul incident")
        Dire("La photo aérienne de la carte est rendue : un seul incident ne suffit pas à la couper.", "INFO")

        return
    end

    -- Migration unique : coupures d'avant le 29/10, sans compteur.
    if not cvAncienneRendue:GetBool() then
        RunConsoleCommand("lbdh_capture_carte_ancienne_rendue", "1")

        if not cvPhoto:GetBool() and cvIncidents:GetInt() == 0 then
            RunConsoleCommand("lbdh_capture_carte_photo", "1")
            Signaler("ancienne coupure rendue (migration)")
            Dire("La photo aérienne de la carte, coupée lors d'un ancien incident, est rendue.", "INFO")
        end
    end
end

local function Degrader()
    if not file.Exists(TEMOIN, "DATA") then return end

    local etat = file.Read(TEMOIN, "DATA") or ""
    file.Delete(TEMOIN)

    if etat == "photo" then
        local n = cvIncidents:GetInt() + 1

        RunConsoleCommand("lbdh_capture_carte_incidents", tostring(n))
        RunConsoleCommand("lbdh_capture_carte_photo", "0")

        if n < 2 then
            -- Coupee pour cette session seulement : rendue au chargement suivant.
            RunConsoleCommand("lbdh_capture_carte_photo_essai", "1")
            Signaler("crash au cran photo (1er) -> photo coupee pour la session")
            Dire("La dernière ouverture de la carte a fait tomber le jeu : la photo aérienne "
                .. "est coupée pour cette session. Elle reviendra d'elle-même au prochain "
                .. "lancement (lbdh_capture_carte_reparer pour tout de suite).")

            return
        end

        RunConsoleCommand("lbdh_capture_carte_photo_essai", "0")
        Signaler("crash au cran photo (" .. n .. "e) -> photo coupee")
        Dire("La carte a fait tomber le jeu une deuxième fois : la photo aérienne "
            .. "est coupée. La carte garde tout le reste. Pour la remettre : lbdh_capture_carte_reparer.")

        return
    end

    RunConsoleCommand("lbdh_capture_carte_bloquee", "1")
    Signaler("crash au cran " .. (etat ~= "" and etat or "carte") .. " -> touche bloquee")
    Dire("La carte a de nouveau fait tomber le jeu : la touche de la carte n'ouvre plus "
        .. "rien. Pour réessayer : lbdh_capture_carte_reparer.")
end

concommand.Add("lbdh_capture_carte_reparer", function()
    if file.Exists(TEMOIN, "DATA") then file.Delete(TEMOIN) end

    RunConsoleCommand("lbdh_capture_carte", "1")
    RunConsoleCommand("lbdh_capture_carte_photo", "1")
    RunConsoleCommand("lbdh_capture_carte_bloquee", "0")
    RunConsoleCommand("lbdh_capture_carte_incidents", "0")
    RunConsoleCommand("lbdh_capture_carte_photo_essai", "0")
    Signaler("reparer")
    Dire("Carte du front et photo aérienne remises. Si le jeu retombe, elles se recouperont seules.", "SUCCESS")
end)

Carte.Degrader, Carte.PoserTemoin, Carte.RendrePhoto = Degrader, PoserTemoin, RendrePhoto   -- exposés pour le banc

-- Au chargement : jamais sur un hook qui pourrait couper la chaîne par sa valeur.
-- On rend AVANT de dégrader : un témoin tout frais doit pouvoir recouper aussitôt.
timer.Simple(1, function()
    pcall(RendrePhoto)
    pcall(Degrader)
end)

--[[----------------------------------------------------------------------------
    Fenêtre
------------------------------------------------------------------------------]]

local function OrdreSecteurs(moi)
    local n = C.NbSecteurs()
    local out = {}
    local cote = moi and C.CoteDe(moi) or 1
    if cote > 0 then for i = 1, n do out[#out + 1] = i end
    else for i = n, 1, -1 do out[#out + 1] = i end end
    return out
end

-- Ordre du commandement à l'escouade du joueur (ww2_squads, s'il est là), ou nil.
local function OrdreEscouade()
    local W = WW2Squads
    if not (W and isfunction(W.OrdreAffiche)) then return nil end
    local ok, o = pcall(W.OrdreAffiche)
    if not ok or not istable(o) or not o.libelle or o.libelle == "" then return nil end
    return o
end

-- Couleur d'un statut de secteur dans la liste : celle du thème, sauf le camp (sa couleur claire).
local function CouleurTon(Cl, ton, coulCarte)
    if ton == "alerte" then return Cl.Bad end
    if ton == "objectif" then return Cl.Accent end
    if ton == "dispute" then return Cl.Warn end
    if ton == "camp" then return coulCarte end
    return Cl.Text3
end

local function PeindreFenetre(f, w, h)
    local UI, L, col = f.UI, f.L, f.col
    local S, Cl = UI.S, UI.Colors
    local f13, f13g = UI.Font(13, 500), UI.Font(13, 600)
    local cx, cw = L.cx, L.cw

    -- État lu une fois par image, pour les rangées de la liste (peintes après ce cadre).
    local owners = C.ProprietairesZones()
    local moi = C.MaFaction()
    f.owners, f.moi = owners, moi
    f.objectif = moi and C.ObjectifDe(moi, owners) or nil
    f.objectifEnnemi = moi and C.ObjectifDe(C.AutreFaction(moi), owners) or nil
    local survol
    for _, r in ipairs(f.rangees) do
        if IsValid(r) and r:IsHovered() then survol = r.secteur end
    end
    Carte.survolSecteur = survol

    -- voile : la couleur du thème, à l'opacité des autres menus LBDH
    surface.SetDrawColor(UI.Alpha(Cl.Veil, 110))
    surface.DrawRect(0, 0, w, h)
    UI.RoundRect(L.bx, L.by, L.bw, L.bh, S(12), Cl.Line)
    UI.RoundRect(L.bx + 1, L.by + 1, L.bw - 2, L.bh - 2, S(12) - 1, Cl.Surface1)

    -- en-tête de la colonne : icône dans un rond, titre en face (11/11 : ligne « carte · M ou Échap pour fermer » retirée)
    local r = S(18)
    local hy = L.by + L.pad
    UI.RoundRect(cx, hy, r * 2, r * 2, r, UI.Mix(Cl.Surface1, Cl.Accent, 0.16))
    UI.DrawIcon("map-trifold", cx + r, hy + r, 18, Cl.Accent)
    UI.TextMid("Carte du front", UI.Font(20, 700), cx + r * 2 + S(12), hy + r, Cl.Text)

    UI.TextMid(moi and "Secteurs · ordre de l'assaut" or "Secteurs", f13g, cx, col.ySecteurs + S(10), Cl.Text3)
    if #f.rangees == 0 then
        UI.TextMid("Aucun secteur sur cette carte.", f13, cx, col.ySecteurs + S(44), Cl.Text3)
    end

    -- ordre du commandement à mon escouade : la carte est le seul endroit où il s'affiche
    local o = col.ordre
    if o and col.yOrdre then
        UI.TextMid("Ordre du commandement", f13g, cx, col.yOrdre + S(10), Cl.Text3)
        local ry, rh = col.yOrdre + S(24), S(56)
        UI.RoundRect(cx, ry, cw, rh, S(8), UI.Mix(Cl.Surface2, Cl.Accent, 0.1))
        UI.RoundRect(cx + S(9), ry + S(10), S(4), rh - S(20), S(2), Cl.Accent)
        UI.TextMidFit(f, tostring(o.libelle), UI.Font(14, 700), cx + S(24), ry + S(18), cw - S(36), Cl.Text)
        local sous = (o.escouade and o.escouade ~= "" and (o.escouade .. "  ·  ") or "") .. "donné par " .. (o.par or "le commandement")
        UI.TextMidFit(f, sous, f13, cx + S(24), ry + S(38), cw - S(36), Cl.Text2)
    end

    -- escouades du camp (12/11, à la place de la légende et des sons) : fournies par ww2_squads (LBDH_Carte_Escouades)
    UI.TextMid("Escouades du camp", f13g, cx, col.yEscouades + S(10), Cl.Text3)
    if (col.nEscouades or 0) == 0 then
        UI.TextMid(col.escouadesAbsent and "Escouades indisponibles." or "Aucune escouade dans votre camp.", f13, cx, col.yEscouades + S(24) + S(15), Cl.Text3)
    end

    UI.TextMid("Affichage", f13g, cx, col.yAffichage + S(10), Cl.Text3)

    -- pied : case sous la souris et distance à gauche, commandes à droite
    local fy = L.vy + L.vs + math.floor(L.pied / 2) + S(2)
    local v = f.vue
    if IsValid(v) and v.sourisX and v.sourisX >= 0 and v.sourisY >= 0 and v.sourisX <= v:GetWide() and v.sourisY <= v:GetTall() then
        local wx, wy = v:Monde(v.sourisX, v.sourisY)
        local case = Carte.Case(wx, wy)
        local ply = LocalPlayer()
        UI.DrawIcon("crosshair", L.vx + S(7), fy, 14, Cl.Accent)
        local iw = UI.TextMid(case and ("Case " .. case) or "Hors grille", f13g, L.vx + S(22), fy, Cl.Text)
        if IsValid(ply) then
            -- deux textes : chacun a sa traduction (un seul, « Case … », avalerait la distance)
            local dist = math.Round(Vector(wx, wy, ply:GetPos().z):Distance(ply:GetPos()) / (C.Config.HUD.UnitesParMetre or 52.49))
            UI.TextMid("· à " .. dist .. " m de vous", f13, L.vx + S(22) + iw + S(6), fy, Cl.Text2)
        end
    end
    -- Un addon qui prend le clic droit (ww2_squads : ordre du commandant) en donne le libellé, en capitales.
    local clicDroit = hook.Run("LBDH_Carte_AideClicDroit")
    if isstring(clicDroit) and clicDroit ~= "" then
        clicDroit = ((Limule.String and Limule.String.Lower) or string.lower)(clicDroit)
    else
        clicDroit = "me centrer"
    end
    UI.TextMid("Molette : zoom · Glisser : déplacer · Clic droit : " .. clicDroit .. " · M : fermer", f13,
        L.vx + L.vs, fy, Cl.Text3, TEXT_ALIGN_RIGHT)
end

function Carte.Ouvrir()
    if IsValid(Carte.pnl) then return Carte.pnl end

    local UI = C.UIv3()
    if not UI then
        C.Notifier("La carte du front demande LimuleLib v3.", "ERROR")
        return
    end
    Carte.PoserUI(UI)
    PoserTemoin()

    local d = Carte.Donnees()
    local S = UI.S
    local W, H = ScrW(), ScrH()

    -- boîte centrée : [ vue carrée | colonne ], la case et les commandes sous la vue
    -- 12/11 : colonne de 380 (340 avant) pour les escouades du camp ; en 1920x1080 la vue garde sa taille (bornée
    -- par la hauteur).
    local L = { pad = S(20), pied = S(34), cw = S(380) }
    local ecart = S(20)
    L.vs = math.floor(math.max(S(320), math.min(H - S(40) - L.pad * 2 - L.pied, W - S(40) - L.pad * 2 - ecart - L.cw)))
    L.bw, L.bh = L.pad + L.vs + ecart + L.cw + L.pad, L.pad + L.vs + L.pied + L.pad
    L.bx, L.by = math.floor((W - L.bw) / 2), math.floor((H - L.bh) / 2)
    L.vx, L.vy = L.bx + L.pad, L.by + L.pad
    L.cx = L.vx + L.vs + ecart
    local cx, cw = L.cx, L.cw

    local f = vgui.Create("EditablePanel")
    f:SetPos(0, 0)
    f:SetSize(W, H)
    f:MakePopup()
    -- On peut bouger pendant que la carte est ouverte.
    f:SetKeyboardInputEnabled(false)
    f.UI, f.L = UI, L
    f.col = { ordre = OrdreEscouade() }
    f.rangees = {}
    -- lbdh_map et lbdh_reco s'accrochent à la globale `minimap` : rien à faire ici,
    -- la carte dessine elle-même leur quadrillage et leurs repères.
    f.LBDH_MapHooked = true
    f.LBDH_RecoHooked = true
    f.LBDH_CaptureHooked = true

    f.Paint = function(self, w, h)
        local ok, err = pcall(PeindreFenetre, self, w, h)
        if not ok then ErrorNoHalt("[LBDH Capture] cadre de la carte : " .. tostring(err) .. "\n") end
    end
    -- un clic sur le voile ne fait rien : la carte se ferme par sa croix, par M ou par Échap

    local croix = vgui.Create("LimuleUIIconButton", f)
    croix:SetIcon("x", 16)
    croix:SetPos(L.bx + L.bw - L.pad - croix:GetWide(), L.by + L.pad + S(4))
    croix.DoClick = function() Carte.Fermer() end

    ---------------------------------------------------------------------------
    -- Liste des secteurs
    ---------------------------------------------------------------------------

    local liste = vgui.Create("LimuleUIScroll", f)
    local rangeeH, rangeeEcart = S(52), S(6)

    local function Rangee(i)
        local b = vgui.Create("DButton", liste)
        b:SetText("")
        b:Dock(TOP)
        b:DockMargin(0, 0, 0, rangeeEcart)
        b:SetTall(rangeeH)
        b.secteur = i
        b.Paint = function(s, w, h)
            local Cl = UI.Colors
            local owners, moi, objectif = f.owners or {}, f.moi, f.objectif
            local p, mixte = C.ProprietaireSecteur(i, owners)
            local statut, coulCarte, verrou, ton = Carte.StatutSecteur(i, moi, owners, objectif, f.objectifEnnemi)
            local hov = UI.Anim(s, "h", s:IsHovered() and 1 or 0, 20)
            UI.RoundRect(0, 0, w, h, S(8), objectif == i and UI.Mix(Cl.Surface2, Cl.Accent, 0.1) or Cl.Surface2)
            if hov > 0 then UI.RoundRect(0, 0, w, h, S(8), UI.Alpha(Cl.Surface3, 255 * hov)) end
            if objectif == i then UI.RoundRect(S(5), S(10), S(4), h - S(20), S(2), Cl.Accent) end

            -- pastille du secteur : anneau clair, disque du camp qui le tient en entier, lettre
            -- (11/11) disques en maillage anticrénelé, calés sur le centre réel de la lettre (C.PoseLettre) :
            -- UI.RoundRect ne se pose qu'au pixel et laissait le A d'un demi-pixel à droite.
            local dia = math.Round(S(28) / 2) * 2
            local dx, dy = math.Round(S(16) + dia / 2), math.floor((h - dia) / 2) + dia / 2
            local coul = p and C.CouleurFaction(p) or (mixte and UI.Mix(Cl.Surface3, Cl.Warn, 0.45) or C.CouleurFaction(nil))
            local police, lettre = UI.Font(13, 700), C.Lettre(i)
            local tx, ty, lx, ly = C.PoseLettre(police, lettre, dx, dy)
            if tx then dx, dy = lx, ly end
            local fondu = 255 * UI.PanelAlpha(s)
            local sx, sy = s:LocalToScreen(0, 0)
            local vx, vy = liste:LocalToScreen(0, 0)
            C.AA.Decalage(sx, sy)
            render.SetScissorRect(vx, vy, vx + liste:GetWide(), vy + liste:GetTall(), true)   -- la liste défile
            C.AA.Lot(function()
                C.AA.Disque(dx, dy, dia / 2, color_white, fondu)
                C.AA.Disque(dx, dy, dia / 2 - S(2), coul, fondu * (coul.a or 255) / 255)
            end)
            render.SetScissorRect(0, 0, 0, 0, false)
            C.AA.Decalage(0, 0)
            C.LettreCentree(UI, lettre, police, dx, dy, color_white, tx, ty)

            -- carrés des points du secteur, à droite ; un trait dessous pendant une prise
            local points = C.ZonesDuSecteur(i)
            local cote, bord = S(10), w - S(12)
            for k = #points, 1, -1 do
                local z = points[k]
                local cz = C.CouleurFaction(owners[z.nomN] or nil)
                if z.contested and math.floor(RealTime() * 4) % 2 == 0 then cz = Cl.Bad end
                UI.RoundRect(bord - cote, S(30), cote, cote, S(3), cz)
                if z.state == 3 or z.state == 4 then
                    local frac = math.Clamp(C.ProgressionAffichee(z) / 100, 0, 1)
                    UI.RoundRect(bord - cote, S(43), math.max(2, cote * frac), math.max(2, S(2)), 1, Cl.Text)
                end
                bord = bord - cote - S(4)
            end

            local tx = S(54)
            UI.TextMidFit(s, C.NomSecteur(i), UI.Font(14, 700), tx, S(17), w - tx - S(12), Cl.Text)
            local sw = UI.TextMidFit(s, statut, UI.Font(13, 600), tx, S(36), bord - tx - S(24), CouleurTon(Cl, ton, coulCarte))
            if verrou then UI.DrawIcon("lock-simple", tx + sw + S(11), S(36), 14, Cl.Text3) end
            return true
        end
        b.DoClick = function()
            local e = Carte.Donnees().etiquettes[i]
            if e and IsValid(f.vue) then f.vue:Centrer(e[1], e[2], 1.8) end
            UI.Sound("pick")
        end
        return b
    end

    local function Remplir()
        liste:Clear()
        f.rangees = {}
        for _, i in ipairs(OrdreSecteurs(C.MaFaction())) do
            f.rangees[#f.rangees + 1] = Rangee(i)
        end
        f.cleListe = tostring(C.MaFaction()) .. ":" .. C.NbSecteurs()
    end

    ---------------------------------------------------------------------------
    -- Affichage : fond de carte, quadrillage ; sons de capture
    ---------------------------------------------------------------------------

    local bFonds = {}
    for k, nom in ipairs(Carte.OrdreFonds) do
        local b = vgui.Create("LimuleUIButton", f)
        b:SetLabel(Carte.Fonds[nom].nom)
        b.fond = nom
        b.DoClick = function() RunConsoleCommand("lbdh_capture_carte_fond", nom) end
        bFonds[k] = b
    end

    -- Le réglage LBDH_Map.Config.GridColumns et la convar lbdh_map_grid (addon lbdh_map) restent lus tels quels.
    local bGrille = vgui.Create("LimuleUIButton", f)
    bGrille:SetVariant("secondary")
    bGrille:SetIcon("grid-four")
    bGrille.DoClick = function()
        local on, cv = Carte.GrilleActive()
        RunConsoleCommand(cv:GetName(), on and "0" or "1")
    end

    ---------------------------------------------------------------------------
    -- Escouades du camp (ww2_squads répond à LBDH_Carte_Escouades : { id, nom, sous, coul, icone, mienne, pos })
    ---------------------------------------------------------------------------

    local listeEsc = vgui.Create("LimuleUIScroll", f)
    -- 12/11 : une ligne par escouade (camp plein = 7 escouades d'infanterie à artillerie, plus les équipages) ;
    -- jusqu'à 8 sans défiler.
    local escH, escEcart, escMax = S(42), S(4), 7
    f.escouades = {}

    local function LireEscouades()
        local ok, l = pcall(hook.Run, "LBDH_Carte_Escouades")
        if not ok or not istable(l) then return nil end
        return l
    end

    local function RangeeEscouade(e)
        local b = vgui.Create("DButton", listeEsc)
        b:SetText("")
        b:Dock(TOP)
        b:DockMargin(0, 0, 0, escEcart)
        b:SetTall(escH)
        b.Paint = function(s, w, h)
            local Cl = UI.Colors
            local coul = e.coul or Cl.Text2
            local hov = UI.Anim(s, "h", s:IsHovered() and e.pos and 1 or 0, 20)
            UI.RoundRect(0, 0, w, h, S(8), e.mienne and UI.Mix(Cl.Surface2, coul, 0.12) or Cl.Surface2)
            if hov > 0 then UI.RoundRect(0, 0, w, h, S(8), UI.Alpha(Cl.Surface3, 255 * hov)) end
            -- rond du type : le numéro des infanteries (le même que sur la carte), sinon l'insigne
            local r, cy = S(13), math.floor(h / 2)
            local rx = S(12) + r
            if e.numero then
                UI.RoundRect(rx - r, cy - r, r * 2, r * 2, r, coul)
                UI.TextMid(tostring(e.numero), UI.Font(14, 700), rx, cy, Color(18, 20, 22), TEXT_ALIGN_CENTER)
            else
                UI.RoundRect(rx - r, cy - r, r * 2, r * 2, r, UI.Mix(Cl.Surface2, coul, 0.22))
                UI.DrawIcon(e.icone or "users-three", rx, cy, 16, coul, "fill")
            end
            local tx = rx + r + S(12)
            local y1, y2 = S(14), S(29)
            -- ligne 1 : nom, ordre (le mien seulement), effectif ; ligne 2 : type et chef, places en pastilles
            local fc, fe = UI.Font(13, 600), UI.Font(13, 700)
            local cw2 = UI.TextW(e.compte or "", fc)
            local droite = w - S(12) - cw2
            UI.TextMid(e.compte or "", fc, droite, y1, Cl.Text3)
            if e.etat then
                local ew = UI.TextW(e.etat, fe)
                droite = droite - S(10) - ew
                UI.TextMid(e.etat, fe, droite, y1, coul)
            end
            UI.TextMidFit(s, e.nom or "", UI.Font(14, 700), tx, y1, droite - tx - S(10), e.mienne and Cl.Text or Cl.Text2)
            local max, nb = math.min(tonumber(e.max) or 0, 12), tonumber(e.nb) or 0
            local p, ec = math.max(4, S(6)), S(4)
            local px = w - S(12) - max * p - math.max(max - 1, 0) * ec
            for k = 1, max do
                UI.RoundRect(px + (k - 1) * (p + ec), y2 - p / 2, p, p, p / 2, k <= nb and coul or Cl.Surface3)
            end
            UI.TextMidFit(s, e.sous or "", UI.Font(13, 500), tx, y2, (max > 0 and px or w) - tx - S(10), UI.Alpha(coul, 220))
            return true
        end
        -- Pas d'info-bulle (12/11, sa demande) : le type et le chef sont déjà sur la 2e ligne.
        b.DoClick = function()
            -- position relue au clic : celle de la rangée date de sa création
            for _, x in ipairs(LireEscouades() or {}) do
                if x.id == e.id and x.pos and IsValid(f.vue) then f.vue:Centrer(x.pos.x, x.pos.y, 1.8) UI.Sound("pick") return end
            end
        end
        return b
    end

    local function RemplirEscouades(l)
        listeEsc:Clear()
        f.escouades = l or {}
        for _, e in ipairs(f.escouades) do RangeeEscouade(e) end
    end

    local function SignatureEscouades(l)
        if not l then return "absent" end
        local t = {}
        for _, e in ipairs(l) do t[#t + 1] = tostring(e.id) .. ":" .. tostring(e.nom) .. ":" .. tostring(e.sous) .. ":" .. tostring(e.compte) .. ":" .. tostring(e.etat) .. ":" .. tostring(e.numero) .. ":" .. tostring(e.pos ~= nil) end
        return table.concat(t, "|")
    end

    ---------------------------------------------------------------------------
    -- Disposition de la colonne : la liste prend la place qui reste, les blocs suivent
    ---------------------------------------------------------------------------

    local function Disposer()
        local col = f.col
        local titre, ecartBloc = S(24), S(14)
        local y = L.by + L.pad + S(56)
        col.ySecteurs = y
        y = y + S(26)

        local nEsc = #(f.escouades or {})
        col.nEscouades, col.escouadesAbsent = nEsc, f.sigEscouades == "absent"
        local hEscouades = titre + (nEsc == 0 and S(30) or math.min(nEsc, escMax) * (escH + escEcart))
        local hAffichage = titre + S(34) + S(8) + S(34)
        local hOrdre = col.ordre and (titre + S(56) + ecartBloc) or 0
        local bas = L.by + L.bh - L.pad
        local n = #f.rangees
        local besoin = n * (rangeeH + rangeeEcart)   -- chaque rangée garde sa marge du bas : pas de barre pour rien
        local dispo = bas - y - ecartBloc - hOrdre - hEscouades - ecartBloc - hAffichage
        local lh = math.max(rangeeH, math.min(besoin, dispo))
        liste:SetPos(cx, y)
        liste:SetSize(cw, lh)
        y = y + lh + ecartBloc

        col.yOrdre = col.ordre and y or nil
        y = y + hOrdre
        col.yEscouades = y
        listeEsc:SetPos(cx, y + titre)
        listeEsc:SetSize(cw, math.max(1, hEscouades - titre))
        listeEsc:SetVisible(nEsc > 0)
        y = y + hEscouades + ecartBloc

        col.yAffichage = y
        local bw3 = math.floor((cw - 2 * S(6)) / 3)
        for k, b in ipairs(bFonds) do
            b:SetPos(cx + (k - 1) * (bw3 + S(6)), y + titre)
            b:SetSize(k == 3 and (cw - 2 * (bw3 + S(6))) or bw3, S(34))
        end
        bGrille:SetPos(cx, y + titre + S(34) + S(8))
        bGrille:SetSize(cw, S(34))
        y = y + hAffichage + ecartBloc

    end

    -- États qui changent fenêtre ouverte (console, autre addon, changement de camp) : relus ici.
    function f:Think()
        local fond = Carte.FondCourant()
        if fond ~= self.fondVu then
            self.fondVu = fond
            for _, b in ipairs(bFonds) do b:SetVariant(b.fond == fond and "primary" or "secondary") end
        end
        local grille = Carte.GrilleActive()
        if grille ~= self.grilleVue then
            self.grilleVue = grille
            bGrille:SetLabel(grille and "Quadrillage : affiché" or "Quadrillage : masqué")
            bGrille:SetSize(cw, S(34))
        end

        local now = RealTime()
        if now < (self.prochain or 0) then return end
        self.prochain = now + 0.25
        local ordre = OrdreEscouade()
        local refaire = (ordre ~= nil) ~= (self.col.ordre ~= nil)
        self.col.ordre = ordre
        local esc = LireEscouades()
        local sig = SignatureEscouades(esc)
        if sig ~= self.sigEscouades then
            local avant = #(self.escouades or {})
            self.sigEscouades = sig
            RemplirEscouades(esc)
            if math.min(#self.escouades, escMax) ~= math.min(avant, escMax) or (avant == 0) ~= (#self.escouades == 0) or self.col.escouadesAbsent ~= (sig == "absent") then refaire = true end
        end
        if self.cleListe ~= tostring(C.MaFaction()) .. ":" .. C.NbSecteurs() then
            Remplir()
            refaire = true
        end
        if refaire then Disposer() end
    end

    f.vue = Carte.CreerVue(f, L, d)
    Remplir()
    Disposer()
    f:Think()

    Carte.pnl = f
    minimap = f

    --[[ Échap : le menu du jeu ne s'ouvre pas, la carte se ferme. Posé à l'ouverture, retiré à la fermeture
         (Carte.Fermer). Si une fenêtre de la lib est ouverte par-dessus (ordre du commandant : ww2_squads),
         c'est elle qui se ferme d'abord. ]]
    hook.Add("OnPauseMenuShow", "lbdh_capture_carte", function()
        if not IsValid(Carte.pnl) then return end
        if IsValid(UI.Dialog) then return end
        Carte.Fermer()
        return false
    end)

    UI.Sound("open")
    return f
end

function Carte.Fermer()
    local ouverte = IsValid(Carte.pnl)
    if ouverte then Carte.pnl:Remove() end
    if minimap == Carte.pnl then minimap = nil end
    Carte.pnl = nil
    Carte.survolSecteur = nil
    Carte.fermeA = SysTime()
    hook.Remove("OnPauseMenuShow", "lbdh_capture_carte")
    if ouverte then
        local UI = C.UIv3()
        if UI then UI.Sound("close") end
    end
end

function Carte.Active()
    return cvActive:GetBool() and CfgCarte().Remplacer ~= false
end

-- Onde sur la carte à chaque capture.
C.Ecouter("carte", function(evt)
    if evt.type == C.EVT.CAPTURE and evt.zone then evt.zone.vague = RealTime() end
    if evt.type == C.EVT.SNAPSHOT then Carte.Oublier() end
end)

-- L'échelle de l'interface change : la carte se refait à la bonne taille.
hook.Add("Limule.UI.ScaleChanged", "lbdh_capture_carte", function()
    if not IsValid(Carte.pnl) then return end
    timer.Simple(0, function()
        if not IsValid(Carte.pnl) then return end
        Carte.pnl:Remove()
        Carte.pnl = nil
        pcall(Carte.Ouvrir)
    end)
end)

--[[----------------------------------------------------------------------------
    Ouverture : touche M (ou !carte / !minimap dans le chat), comme avant.
    Test de la touche dans Think plutôt que PlayerButtonDown : ce crochet
    prédit ne passe pas côté client en solo.
------------------------------------------------------------------------------]]

function Carte.Basculer()
    if cvBloquee:GetBool() then
        Dire("Carte bloquée après plusieurs plantages (lbdh_capture_carte_reparer pour réessayer).")
        return
    end
    if IsValid(Carte.pnl) then Carte.Fermer() return end
    -- La touche qui vient de fermer ne rouvre pas.
    if SysTime() - (Carte.fermeA or 0) < 0.25 then return end
    local ok, err = pcall(Carte.Ouvrir)
    if not ok then
        ErrorNoHalt("[LBDH Capture] ouverture de la carte : " .. tostring(err) .. "\n")
        Carte.Fermer()
    end
end

local toucheEnfoncee = false
hook.Add("Think", "lbdh_capture_carte_touche", function()
    local touche = CfgCarte().Touche or KEY_M
    local bas = input.IsKeyDown(touche)
    if bas == toucheEnfoncee then return end
    toucheEnfoncee = bas
    if not bas then return end
    local ply = LocalPlayer()
    if not IsValid(ply) or ply:IsTyping() or gui.IsGameUIVisible() or gui.IsConsoleVisible() then return end
    -- Saisie en cours dans un menu (F4, outil) : la lettre M n'ouvre rien.
    local focus = vgui.GetKeyboardFocus()
    if IsValid(focus) and focus ~= Carte.pnl then return end
    Carte.Basculer()
end)

hook.Add("OnPlayerChat", "lbdh_capture_carte", function(ply, texte)
    local t = string.lower(string.Trim(texte or ""))
    if t ~= "!carte" and t ~= "!minimap" then return end
    if ply == LocalPlayer() then Carte.Basculer() end
    return true
end)

concommand.Add("lbdh_capture_carte_ouvrir", function() Carte.Basculer() end)

concommand.Add("lbdh_capture_carte_etat", function()
    local d = Carte.Donnees()
    MsgN("---- LBDH Capture : carte M ----")
    MsgN("Touche bloquée   : ", tostring(cvBloquee:GetBool()))
    MsgN("Limites          : ", d.source, " (", table.Count(d.territoires), " territoires, ", #d.bordures, " bordures)")
    MsgN("Vue aérienne     : ", Carte.EtatVue())
    MsgN("Fond             : ", Carte.FondCourant())
    MsgN("--------------------------------")
end)


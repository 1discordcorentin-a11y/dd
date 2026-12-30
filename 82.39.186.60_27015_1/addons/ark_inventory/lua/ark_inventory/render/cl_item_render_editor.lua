-- oink.industries
-- lua source: addons/ark_inventory/lua/ark_inventory/render/cl_item_render_editor.lua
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

-- Reglage du cadrage d'un objet dans les cases d'inventaire.
--
-- Reserve aux superadmins. Ce qui est regle ici part au serveur et s'applique
-- a tout le monde, dans toutes les cases.
--
-- On y entre depuis la case elle-meme : bouton « Cadrer l'icône » de la fiche
-- d'objet, clic droit sur une case d'equipement, ou l'entree de menu des
-- anciens ecrans (coffres). En console : ark_itemrender_edit <identifiant>.
--
-- L'APERCU EST LA VRAIE VIGNETTE. Le grand carre dessine la texture cuite par
-- le nouvel inventaire (ARK_INV.DessinerVignette), celle que voient les
-- joueurs, pas une reconstitution. Et la fenetre s'accroche a l'inventaire
-- ouvert au lieu de le fermer : la case de la grille bouge sous les yeux
-- pendant le reglage, seule, sans que le reste de la grille se recuise.
--
-- La souris agit directement sur l'image : c'est la camera qu'on deplace.
-- ───────────────────────────────────────────────────────────────

if not CLIENT then return end

-- Repere du centre de l'apercu. Hoiste : aucune couleur creee au dessin.
local COL_REPERE = Color(255, 255, 255, 26)

-- Les huit valeurs du reglage, dans l'ordre de la fenetre. `pas` pour les
-- boutons - et + ; la taille avance en PROPORTION (x1,08 par clic) : un pas
-- fixe serait enorme sur un objet a 0,06 et imperceptible sur un objet a 15.
local LIGNES = {
    { section = "POSITION" },
    { cle = "py",    nom = "Décalage horizontal", pas = 1,    dec = 1 },
    { cle = "pz",    nom = "Décalage vertical",   pas = 1,    dec = 1 },
    { cle = "px",    nom = "Profondeur",          pas = 1,    dec = 1 },
    { section = "ROTATION" },
    { cle = "dy",    nom = "Lacet",               pas = 5,    dec = 0 },
    { cle = "dp",    nom = "Tangage",             pas = 5,    dec = 0 },
    { cle = "dr",    nom = "Roulis",              pas = 5,    dec = 0 },
    { section = "TAILLE" },
    { cle = "scale", nom = "Taille du modèle",    facteur = 1.08, dec = 3 },
    { cle = "zoom",  nom = "Zoom caméra",         pas = 0.05, dec = 2 },
}

local AIDE = {
    "Clic gauche glissé : tourner",
    "Clic droit glissé : déplacer",
    "Molette : taille · Ctrl : zoom · Maj : fin",
}

-- D'ou vient ce que l'objet montre quand on ne le regle pas.
local SOURCES = {
    objet  = "cet objet",
    auto   = "cadrage automatique",
    defaut = "cadrage de base",
    -- La categorie est reglee, mais elle rend ce modele illisible (camera
    -- dans le modele, objet reduit a un point ou hors du cadre) : le cadrage
    -- automatique la remplace pour lui seul, dans son orientation.
    auto_categorie = "auto (catégorie illisible)",
    -- Arme sans reglage : diagonale, face large, 85 % de la case (sh_item_render.lua).
    auto_arme = "cadrage automatique des armes",
}

-- L'editeur ouvert : un seul a la fois.
local panneau = nil

-- Le reglage fini, la vignette rend le modele qu'elle gardait pour suivre
-- les gestes (nouvel inventaire, cl_inv_menu.lua).
local function RendreModeles()
    if ARK_INV and ARK_INV.LibererModelesVignettes then ARK_INV.LibererModelesVignettes() end
end

-- Retire l'apercu provisoire d'UNE session, compare par identite : une session
-- rouverte entre-temps sur le meme objet garde le sien.
local function LibererApercu(itemID, rec)
    if ARK_ITEMRENDER.Live[itemID] ~= rec then return end
    ARK_ITEMRENDER.Live[itemID] = nil
    ARK_ITEMRENDER.ToucherObjet(itemID)
    RendreModeles()
end

local function CloseEditor()
    if IsValid(panneau) then panneau:Remove() end
    panneau = nil
end

ARK_ITEMRENDER.CloseEditor = CloseEditor

local function Copier(dst, src)
    for k, def in pairs(ARK_ITEMRENDER.DEFAULT) do dst[k] = src[k] or def end
end

function ARK_ITEMRENDER.OpenEditor(itemID)
    if not ARK_ITEMRENDER.CanEdit() then return end

    local cfg = ArkItemConfig and ArkItemConfig[itemID]
    if not cfg or not cfg.model or cfg.model == "" then return end

    -- La fenetre vient d'ark_ui, lu ICI et pas au chargement : ark_inventory
    -- passe avant ark_ui (ordre alphabetique, et autorun/ avant autorun/client/).
    local UI = ARK_UI
    if not UI then
        ErrorNoHalt("[ARK ItemRender] L'interface Arkaia n'est pas chargée.\n")
        return
    end
    local S = UI.S
    local R = ARK_ITEMRENDER
    local mdl = cfg.model

    CloseEditor()

    -- Point de depart : ce que l'objet montre AUJOURD'HUI (son reglage, sa
    -- categorie, ou le cadrage automatique). L'ancien editeur ne lisait que le
    -- reglage propre a l'objet : une tenue, reglee par sa categorie, sautait
    -- au cadrage de base des l'ouverture.
    local rec = R.Sanitize((R.Effectif(itemID, mdl)))

    -- Le cadrage automatique se mesure sur le modele charge. Tant qu'il ne
    -- l'est pas, on ne sait pas encore ce que l'objet montre : on attend que la
    -- cuisson de l'apercu le mesure, sans poser d'apercu provisoire. Meme avec
    -- une categorie reglee : elle peut rendre ce modele illisible, et il
    -- montre alors le cadrage automatique (voir ARK_ITEMRENDER.Base).
    local cat = R.CategoryOf(itemID)
    local installe = R.Offsets[itemID] ~= nil or R.CadrageAuto(mdl) ~= nil
    if installe then
        R.Live[itemID] = rec
        R.ToucherObjet(itemID)
    end

    -- Tout geste passe ici : la case de l'objet (et elle seule) se recuit.
    local function Modifie()
        if not installe then
            R.Live[itemID] = rec
            installe = true
        end
        R.ToucherObjet(itemID)
    end

    local function Borne(cle, v)
        local lim = R.LIMITS[cle]
        return lim and math.Clamp(v, lim[1], lim[2]) or v
    end

    local function Ecrire(cle, v)
        v = tonumber(v)
        if not v or v ~= v then return end
        v = Borne(cle, v)
        if math.abs(v - rec[cle]) < 0.00001 then return end
        rec[cle] = v
        Modifie()
    end

    -- Vrai juste apres un envoi : l'apercu doit alors survivre a la fenetre.
    local garder = false

    -- ── La fenetre, accrochee a l'inventaire ──────────────────────────────
    --
    -- S'il est ouvert, bien sur. Une fenetre a part repasserait
    -- DERRIERE lui au premier clic sur la grille : il couvre tout l'ecran, et
    -- l'editeur disparaitrait sans etre ferme. Enfant de l'inventaire, elle est
    -- toujours dessinee par-dessus, et se ferme avec lui. Sans inventaire
    -- (anciens ecrans, console) : fenetre seule.
    local inv = ARK_INV and ARK_INV.Panneau and ARK_INV.Panneau()
    local racine
    if IsValid(inv) then
        panneau = vgui.Create("DPanel", inv)
        racine = inv
    else
        panneau = vgui.Create("DPanel")
        panneau:MakePopup()
        panneau:SetKeyboardInputEnabled(false) -- rendu au jeu : on continue de parler
        racine = panneau
    end
    local p = panneau

    local accent = UI.GOLD
    local fTiny, fSmall, fBody = UI.F("Tiny"), UI.F("Small"), UI.F("Body")
    local pad, gap = S(UI.SP.lg), S(UI.SP.sm)
    local headerH = S(78)
    local cote = S(256)
    local rowH, rowGap, sectionH = S(34), S(4), S(24)
    local ligneAideH = S(18)
    local aideH = #AIDE * ligneAideH + gap * 2
    local rangeeH = S(42)
    local nbRangees = cat and 3 or 2

    local W = S(430)
    local H = headerH + S(UI.SP.md) + cote + gap
        + 3 * sectionH + 8 * (rowH + rowGap)
        + nbRangees * (rangeeH + gap) + gap + aideH + pad
    -- Trop haut pour l'ecran : la liste des valeurs defile, le reste tient.
    H = math.min(H, ScrH() - S(UI.SP.xl) * 2)

    p:SetSize(W, H)
    -- A droite, sur le mannequin : la grille reste visible a gauche.
    p:SetPos(ScrW() - W - S(UI.SP.xl), math.floor((ScrH() - H) * 0.5))
    p:DockPadding(pad, headerH + S(UI.SP.md), pad, pad)
    p.Accent = accent

    -- Titre et sous-titre mesures ici, une fois : le dessin ne mesure rien.
    local closeS = S(34)
    local titreX = pad + S(14)
    local titreW = W - titreX - closeS - S(UI.SP.md) * 2
    local titre = "CADRAGE DE L'ICÔNE"
    local policeTitre = UI.F("H1")
    surface.SetFont(policeTitre)
    if surface.GetTextSize(titre) > titreW then policeTitre = UI.F("H2") end
    titre = UI.Clip(titre, policeTitre, titreW)
    local sousTitre = UI.Clip((cfg.name or itemID) .. " · pour tous les joueurs", fSmall, titreW)

    p.Paint = function(_, w, h)
        UI.Draw(S(UI.R.xl), 0, 0, w, h, UI.SURFACE)
        UI.Out(S(UI.R.xl), 0, 0, w, h, UI.BORDER, 1)
        -- entete : voile d'accent leger, filet, trait vertical (comme UI.Frame)
        UI.Draw(S(UI.R.xl), 0, 0, w, headerH, UI.C(accent, 20), UI.NO_BL + UI.NO_BR)
        UI.Draw(0, S(UI.R.xl), headerH - 1, w - S(UI.R.xl) * 2, 1, UI.BORDER)
        UI.Draw(S(UI.R.sm), pad, S(18), S(3), headerH - S(36), accent)
        draw.SimpleText(titre, policeTitre, titreX, S(14), UI.TEXT,
            TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText(sousTitre, fSmall, titreX, headerH - S(14), UI.MUTED,
            TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
    end

    -- La molette ne doit pas descendre jusqu'a la grille de l'inventaire.
    p.OnMouseWheeled = function() return true end

    local fermer = vgui.Create("DButton", p)
    fermer:SetText("")
    fermer:SetSize(closeS, closeS)
    fermer:SetPos(W - closeS - S(UI.SP.md), math.floor((headerH - closeS) * 0.5))
    fermer.Hover = 0
    fermer.Paint = function(self, w, h)
        self.Hover = UI.Approach(self.Hover, self:IsHovered() and 1 or 0, FrameTime(), 14)
        UI.Draw(S(UI.R.sm), 0, 0, w, h, UI.Mix(UI.SURFACE_2, UI.DANGER, self.Hover))
        draw.SimpleText("✕", fBody, w * 0.5, h * 0.5,
            UI.Mix(UI.MUTED, UI.WHITE, self.Hover), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    fermer.DoClick = function()
        surface.PlaySound("ui/buttonclickrelease.wav")
        CloseEditor()
    end

    -- ECHAP ferme l'editeur, sans enregistrer, avant de toucher a l'inventaire.
    if UI.PrendreEchap then UI.PrendreEchap(p, CloseEditor) end

    -- ── Apercu : la vraie vignette ──────────────────────────────────────────
    local haut = vgui.Create("EditablePanel", p)
    haut:Dock(TOP)
    haut:SetTall(cote)
    haut:DockMargin(0, 0, 0, gap)

    local dessiner = ARK_INV and ARK_INV.DessinerVignette
    local apercu = vgui.Create("DPanel", haut)
    apercu:Dock(LEFT)
    apercu:SetWide(cote)
    apercu:SetCursor("sizeall")

    if not dessiner then
        -- Sans le nouvel inventaire : l'apercu des anciennes cases.
        local mp = vgui.Create("DModelPanel", apercu)
        mp:Dock(FILL)
        mp:SetModel(mdl)
        mp:SetMouseInputEnabled(false)
        R.Apply(mp, itemID, R.ContextDef("main", cfg))
    end

    local glisse, lastX, lastY = nil, 0, 0

    apercu.Paint = function(_, w, h)
        UI.Draw(S(UI.R.md), 0, 0, w, h, UI.INPUT)
        -- Reperes : le centre de la case, pour juger le centrage d'un coup d'oeil.
        surface.SetDrawColor(COL_REPERE)
        surface.DrawLine(w * 0.5, 0, w * 0.5, h)
        surface.DrawLine(0, h * 0.5, w, h * 0.5)
        if dessiner then dessiner(cfg, itemID, 0, 0, w, h) end
        UI.Out(S(UI.R.md), 0, 0, w, h, glisse and accent or UI.BORDER, 1)
    end

    local repere = R.RepereCamera(R.ContextDef("bag", cfg))
    local fovBase = R.ContextDef("bag", cfg).fov or 60

    apercu.OnMousePressed = function(self, code)
        if code ~= MOUSE_LEFT and code ~= MOUSE_RIGHT then return end
        glisse = code
        lastX, lastY = gui.MousePos()
        self:MouseCapture(true)
    end
    apercu.OnMouseReleased = function(self)
        glisse = nil
        self:MouseCapture(false)
    end
    apercu.OnCursorMoved = function(self)
        if not glisse then return end
        local mx, my = gui.MousePos()
        local dx, dy = mx - lastX, my - lastY
        lastX, lastY = mx, my
        if dx == 0 and dy == 0 then return end

        -- MAJ : pas fin, pour aller chercher le dernier degre.
        local f = input.IsKeyDown(KEY_LSHIFT) and 0.15 or 1

        if glisse == MOUSE_LEFT then
            rec.dy = Borne("dy", rec.dy + dx * 0.6 * f)
            rec.dp = Borne("dp", rec.dp + dy * 0.6 * f)
        elseif repere then
            -- L'objet SUIT la souris, dans le plan de l'ecran : un pixel de
            -- l'apercu vaut 2 * d * tan(champ / 2) / cote unites au point vise.
            -- Le champ suit le zoom, sinon un objet zoome glisserait trop vite.
            local fov = math.Clamp(fovBase / (rec.zoom or 1), 1, 170)
            local k = 2 * repere.d * math.tan(math.rad(fov * 0.5)) / math.max(1, self:GetTall()) * f
            rec.px = Borne("px", rec.px + (repere.rx * dx - repere.ux * dy) * k)
            rec.py = Borne("py", rec.py + (repere.ry * dx - repere.uy * dy) * k)
            rec.pz = Borne("pz", rec.pz + (repere.rz * dx - repere.uz * dy) * k)
        end
        Modifie()
    end
    -- Molette = TAILLE du modele (ce qu'on veut regler neuf fois sur dix),
    -- CTRL + molette = zoom de la camera. MAJ garde le pas fin.
    apercu.OnMouseWheeled = function(_, delta)
        local fin = input.IsKeyDown(KEY_LSHIFT)
        if input.IsKeyDown(KEY_LCONTROL) or input.IsKeyDown(KEY_RCONTROL) then
            rec.zoom = Borne("zoom", rec.zoom + delta * (fin and 0.02 or 0.08))
        else
            local pas = fin and 1.02 or 1.08
            rec.scale = Borne("scale", rec.scale * (delta > 0 and pas or 1 / pas))
        end
        Modifie()
        return true
    end

    -- A cote : la vignette a sa taille REELLE dans la grille, et d'ou vient le
    -- reglage enregistre. Textes refaits au changement, jamais au dessin.
    local tailleCase = math.floor(ARK_INV and ARK_INV.TailleIconeCase
        and ARK_INV.TailleIconeCase() or S(94))
    local largeurTexte = W - pad * 2 - cote - gap - S(UI.SP.sm) * 2
    local etatSource, etatModif, etatCouleur = "", "", UI.MUTED
    local texteSource = nil

    local colonne = vgui.Create("DPanel", haut)
    colonne:Dock(FILL)
    colonne:DockMargin(gap, 0, 0, 0)
    colonne.Paint = function(_, w, h)
        UI.Draw(S(UI.R.md), 0, 0, w, h, UI.SURFACE_2)
        draw.SimpleText("TAILLE RÉELLE", fTiny, w * 0.5, S(UI.SP.sm), UI.MUTED,
            TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        local t = math.min(tailleCase, w - S(UI.SP.sm) * 2)
        local x, y = math.floor((w - t) * 0.5), S(30)
        UI.Draw(S(UI.R.sm), x, y, t, t, UI.INPUT)
        if dessiner then dessiner(cfg, itemID, x, y, t, t) end
        local ty = y + t + S(UI.SP.md)
        draw.SimpleText("ENREGISTRÉ", fTiny, w * 0.5, ty, UI.DIM,
            TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        draw.SimpleText(etatSource, fTiny, w * 0.5, ty + S(18), UI.TEXT,
            TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        draw.SimpleText(etatModif, fTiny, w * 0.5, ty + S(44), etatCouleur,
            TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    end

    local function MettreAJourEtat()
        local enregistre, source = R.Offsets[itemID], "objet"
        if not enregistre then enregistre, source = R.Base(itemID, mdl) end
        local texte = source == "categorie" and ("catégorie « " .. tostring(cat) .. " »")
            or SOURCES[source] or source
        if texte ~= texteSource then
            texteSource = texte
            etatSource = UI.Clip(texte, fTiny, largeurTexte)
        end
        if R.Egal(rec, enregistre) then
            etatModif, etatCouleur = "à jour", UI.MUTED
        else
            etatModif, etatCouleur = "modifié, non enregistré", UI.WARN
        end
    end

    -- ── Pied, avant la liste ────────────────────────────────────────────────
    --
    -- Docke AVANT la liste, pour qu'elle prenne ce qui reste.
    local lignesAide = {}
    for i, l in ipairs(AIDE) do
        lignesAide[i] = UI.Clip(l, fTiny, W - pad * 2 - S(UI.SP.md) * 2)
    end
    local aide = vgui.Create("DPanel", p)
    aide:Dock(BOTTOM)
    aide:SetTall(aideH)
    aide:DockMargin(0, gap, 0, 0)
    aide.Paint = function(_, w, h)
        UI.Draw(S(UI.R.md), 0, 0, w, h, UI.SURFACE_2)
        for i = 1, #lignesAide do
            draw.SimpleText(lignesAide[i], fTiny, w * 0.5, gap + (i - 0.5) * ligneAideH,
                UI.MUTED, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end

    -- Une rangee de boutons de meme largeur. Les largeurs sont posees AU
    -- LAYOUT : au remplissage, le docking n'a pas encore donne la sienne a la
    -- rangee (CLAUDE.md §26, premier piege).
    local function Rangee()
        local r = vgui.Create("EditablePanel", p)
        r:Dock(BOTTOM)
        r:SetTall(rangeeH)
        r:DockMargin(0, gap, 0, 0)
        r.Accent = accent
        r.Boutons = {}
        r.PerformLayout = function(self, w, h)
            local n = #self.Boutons
            if n == 0 then return end
            local bw = (w - gap * (n - 1)) / n
            for i, b in ipairs(self.Boutons) do
                b:SetPos(math.floor((i - 1) * (bw + gap)), 0)
                b:SetSize(math.floor(bw), h)
            end
        end
        return r
    end
    local function Bouton(rangee, texte, style, onClick)
        local b = UI.Button(rangee, texte, { style = style, h = 42, onClick = onClick })
        rangee.Boutons[#rangee.Boutons + 1] = b
        return b
    end

    local function Envoyer(toutCat)
        local reset
        if toutCat then
            reset = R.IsDefault(rec)
        else
            -- Identique a ce que l'objet montre sans reglage propre : on retire
            -- sa ligne au lieu d'en ecrire une copie. Il suivra ainsi sa
            -- categorie, ou le cadrage automatique, si l'un d'eux change.
            reset = R.Egal(rec, (R.Base(itemID, mdl)))
        end
        net.Start("ARK_ItemRender_Save")
            net.WriteString(itemID)
            net.WriteBool(reset)   -- reglage par defaut = suppression de la ligne
            net.WriteBool(toutCat and true or false)
            if not reset then
                net.WriteFloat(rec.px)
                net.WriteFloat(rec.py)
                net.WriteFloat(rec.pz)
                net.WriteFloat(rec.dp)
                net.WriteFloat(rec.dy)
                net.WriteFloat(rec.dr)
                net.WriteFloat(rec.zoom)
                net.WriteFloat(rec.scale or 1)
            end
        net.SendToServer()
    end

    -- On garde l'apercu jusqu'a la diffusion du serveur : sans ca l'objet
    -- reviendrait une fraction de seconde a son ancien cadrage. Filet a 5 s :
    -- si le serveur refuse (droit retire entre-temps) il ne diffuse rien, et
    -- l'apercu pretendrait montrer ce que voient les autres.
    local function Enregistrer(toutCat)
        Envoyer(toutCat)
        garder = true
        CloseEditor()
        timer.Simple(5, function() LibererApercu(itemID, rec) end)
    end

    local bas = Rangee()
    Bouton(bas, "ANNULER", "ghost", function() CloseEditor() end)
    Bouton(bas, "ENREGISTRER", "primary", function() Enregistrer(false) end)

    -- Toute la categorie d'un coup. Elle vient de la config de l'objet, elle
    -- n'est pas choisie ici — et le serveur la resout de son cote.
    if cat then
        local milieu = Rangee()
        Bouton(milieu, "TOUS LES « " .. string.upper(cat) .. " »", "ghost", function()
            -- Le serveur EFFACE les reglages poses objet par objet dans la
            -- categorie : on le dit avant, chiffre a l'appui.
            local n = 0
            for id in pairs(R.Offsets) do
                if id ~= itemID and R.CategoryOf(id) == cat then n = n + 1 end
            end
            -- Objet que sa categorie rend illisible : on regarde SON cadrage
            -- automatique, pas celui de la categorie. Sa taille partirait telle
            -- quelle a tous les autres ; on le dit aussi, chiffre a l'appui.
            local _, source = R.Base(itemID, mdl)
            local propre = source == "auto_categorie" and R.Offsets[itemID] == nil
            UI.Confirm{
                title = "TOUTE LA CATÉGORIE",
                text = "Appliquer ce cadrage à tous les objets « " .. cat .. " » ?"
                    .. (propre and (" Cet objet est en cadrage automatique, sa catégorie le rend"
                        .. " illisible : sa taille (" .. string.format("%.3f", rec.scale)
                        .. ") et sa position partiront telles quelles.") or "")
                    .. (n > 0 and (" Les réglages posés un par un sur " .. n
                        .. " d'entre eux seront effacés.") or ""),
                confirm = "APPLIQUER",
                danger = n > 0 or propre,
                onConfirm = function()
                    if IsValid(p) then Enregistrer(true) end
                end,
            }
        end)
    end

    local outils = Rangee()
    local boutonAuto = Bouton(outils, "AJUSTER AUTO", "ghost", function()
        local a = R.CadrageAuto(mdl)
        if not a then return end
        Copier(rec, a.rec)
        Modifie()
    end)
    -- Revenir a ce que l'objet montre sans reglage propre ; enregistre tel
    -- quel, cela retire sa ligne (voir Envoyer).
    Bouton(outils, "RÉINITIALISER", "ghost", function()
        Copier(rec, (R.Base(itemID, mdl)))
        Modifie()
    end)

    -- ── Valeurs ────────────────────────────────────────────────────────────
    --
    -- En dernier : la liste prend la place restante.
    local zone = UI.Scroll(p)
    zone:Dock(FILL)

    local rafraichir = {}
    for _, def in ipairs(LIGNES) do
        if def.section then
            local texte = def.section
            local t = vgui.Create("DPanel", zone)
            t:Dock(TOP)
            t:SetTall(sectionH)
            t.Paint = function(_, w, h)
                draw.SimpleText(texte, fTiny, 0, h * 0.5, UI.MUTED,
                    TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
        else
            local nom = def.nom
            local row = vgui.Create("DPanel", zone)
            row:Dock(TOP)
            row:SetTall(rowH)
            row:DockMargin(0, 0, gap, rowGap)
            row.Accent = accent
            row.Paint = function(_, w, h)
                UI.Draw(S(UI.R.pill), 0, h * 0.5 - S(9), S(4), S(18), accent)
                draw.SimpleText(nom, fSmall, S(UI.SP.md), h * 0.5, UI.TEXT,
                    TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end

            -- De droite a gauche : champ, +, -. Tout est docke : aucune
            -- largeur de panneau n'est lue pendant le remplissage.
            local champ = UI.Input(row, "", { numeric = true, host = racine, h = 30 })
            champ:Dock(RIGHT)
            champ:SetWide(S(84))
            champ:DockMargin(0, S(2), 0, S(2))

            local function Pas(sens)
                if def.facteur then
                    Ecrire(def.cle, rec[def.cle] * (sens > 0 and def.facteur or 1 / def.facteur))
                else
                    Ecrire(def.cle, rec[def.cle] + sens * def.pas)
                end
            end
            local plus = UI.Button(row, "+", { style = "ghost", h = 30,
                onClick = function() Pas(1) end })
            plus:Dock(RIGHT)
            plus:SetWide(S(30))
            plus:DockMargin(0, S(2), rowGap, S(2))
            local moins = UI.Button(row, "-", { style = "ghost", h = 30,
                onClick = function() Pas(-1) end })
            moins:Dock(RIGHT)
            moins:SetWide(S(30))
            moins:DockMargin(0, S(2), rowGap, S(2))

            -- Derniere valeur ecrite dans le champ : on ne le reecrit que si
            -- elle change (le rafraichissement tourne a chaque image).
            local fmt = "%." .. def.dec .. "f"
            local affiche = nil
            local function Afficher()
                affiche = rec[def.cle]
                champ:SetText(string.format(fmt, affiche))
            end
            Afficher()

            champ.OnEnter = function(self)
                Ecrire(def.cle, self:GetText())
                self:KillFocus()
            end
            -- UI.Input rend le clavier au jeu a la perte du focus : on garde ce
            -- geste, puis on retient la saisie et on affiche la valeur BORNEE.
            local rendreClavier = champ.OnLoseFocus
            champ.OnLoseFocus = function(self)
                if rendreClavier then rendreClavier(self) end
                Ecrire(def.cle, self:GetText())
                Afficher()
            end

            rafraichir[#rafraichir + 1] = function()
                if not IsValid(champ) or champ:HasFocus() then return end
                if rec[def.cle] ~= affiche then Afficher() end
            end
        end
    end

    local prochainEtat = 0
    p.Think = function()
        -- Sans inventaire ouvert, personne ne cuit les vignettes : on s'en
        -- charge, une par image comme lui.
        if dessiner and ARK_INV.ChargerVignette and not (ARK_INV.Ouvert and ARK_INV.Ouvert()) then
            ARK_INV.ChargerVignette()
        end
        -- Depart en attente : la cuisson vient de mesurer le modele. On part
        -- de ce qu'il montre desormais : sa categorie, le cadrage automatique
        -- ou celui de base (Base tranche, comme pour « Reinitialiser »).
        if not installe and R.CadrageAuto(mdl) then
            Copier(rec, (R.Base(itemID, mdl)))
            Modifie()
        end
        for i = 1, #rafraichir do rafraichir[i]() end
        boutonAuto:SetEnabled2(R.CadrageAuto(mdl) ~= nil)
        local t = RealTime()
        if t >= prochainEtat then
            prochainEtat = t + 0.2
            MettreAJourEtat()
        end
    end

    p.OnRemove = function(self)
        -- Croix, Echap, inventaire qui se ferme, autre editeur ouvert
        -- par-dessus : jamais d'apercu provisoire laisse derriere, sauf juste
        -- apres un envoi (voir Enregistrer).
        if not garder then LibererApercu(itemID, rec) end
        if panneau == self then panneau = nil end
    end
end

-- Entree de menu contextuel des anciens ecrans (coffres, ancien inventaire).
-- Ne s'affiche qu'aux superadmins et pour un objet qui a reellement un modele.
function ARK_ITEMRENDER.AddMenuOption(menu, itemID)
    -- Un DermaMenu, ou un menu papier qui n'est PAS un panneau : un simple
    -- IsValid(menu) l'ecartait sans bruit, et l'entree avait disparu du
    -- nouvel inventaire.
    if not menu or not isfunction(menu.AddOption) then return end
    if ispanel(menu) and not IsValid(menu) then return end
    if not ARK_ITEMRENDER.CanEdit() then return end
    if not itemID or itemID == "" then return end

    local cfg = ArkItemConfig and ArkItemConfig[itemID]
    if not cfg or not cfg.model or cfg.model == "" then return end

    local option = menu:AddOption("Cadrer l'icône (pour tous)", function()
        ARK_ITEMRENDER.OpenEditor(itemID)
    end)
    if option and option.SetIcon then option:SetIcon("icon16/wrench.png") end
end

-- Pour un objet qu'on n'a pas sur soi : ark_itemrender_edit <identifiant>.
-- Le serveur revalide le rang a l'enregistrement, comme pour le menu.
concommand.Add("ark_itemrender_edit", function(_, _, args)
    local id = args and args[1]
    if not id or id == "" then
        print("Usage : ark_itemrender_edit <identifiant d'objet>")
        return
    end
    if not ARK_ITEMRENDER.CanEdit() then return end
    local cfg = ArkItemConfig and ArkItemConfig[id]
    if not cfg or not cfg.model or cfg.model == "" then
        print("[ARK ItemRender] Objet inconnu ou sans modèle : " .. id)
        return
    end
    ARK_ITEMRENDER.OpenEditor(id)
end)

-- ── Reception ──────────────────────────────────────────────────────────────

-- Seuls les objets dont le reglage a REELLEMENT change se recuisent. Avant,
-- toute diffusion refaisait toutes les vignettes du nouvel inventaire.
local function Differences(avant, apres, toucher)
    for k, r in pairs(apres) do
        if not ARK_ITEMRENDER.Egal(avant[k], r) then toucher(k) end
    end
    for k in pairs(avant) do
        if apres[k] == nil then toucher(k) end
    end
end

local function Appliquer(items, cats)
    local R = ARK_ITEMRENDER
    local avantO, avantC = R.Offsets or {}, R.Categories or {}

    R.Offsets    = items
    R.Categories = cats
    Differences(avantO, items, R.ToucherObjet)
    Differences(avantC, cats, R.ToucherCategorie)

    -- L'enregistrement fait autorite : le reglage provisoire n'a plus lieu
    -- d'etre, et le garder masquerait ce que le serveur vient de confirmer.
    --
    -- Sauf si l'editeur est OUVERT : la diffusion peut venir d'un tout autre
    -- objet, et effacer sans condition jetterait le reglage en cours de saisie.
    if not IsValid(panneau) then
        for id in pairs(R.Live) do R.ToucherObjet(id) end
        R.Live = {}
        RendreModeles()
    end
end

-- Ancien message, d'un bloc : repli du serveur quand ARK_BIGNET manque.
local function ReadTable()
    local out = {}
    local n = net.ReadUInt(16)

    for _ = 1, n do
        local key = net.ReadString()
        -- Lus un par un : Lua ne garantit pas l'ordre d'evaluation des
        -- arguments d'un appel, et le flux avance a chaque lecture.
        local px = net.ReadFloat()
        local py = net.ReadFloat()
        local pz = net.ReadFloat()
        local dp = net.ReadFloat()
        local dy = net.ReadFloat()
        local dr = net.ReadFloat()
        local zoom = net.ReadFloat()
        local scale = net.ReadFloat()

        if key and key ~= "" then
            out[key] = ARK_ITEMRENDER.Sanitize({
                px = px, py = py, pz = pz, dp = dp, dy = dy, dr = dr, zoom = zoom, scale = scale,
            })
        end
    end

    return out
end

net.Receive("ARK_ItemRender_Sync", function()
    -- Deux tables lues DANS L'ORDRE d'ecriture du serveur : objets puis
    -- categories. Les inverser decalerait tout le flux.
    local items = ReadTable()
    local cats  = ReadTable()
    Appliquer(items, cats)
end)

-- Voie normale : ARK_BIGNET, une liste de { identifiant, 8 valeurs }.
local function LireListe(liste)
    local out = {}
    if not istable(liste) then return out end
    for _, e in ipairs(liste) do
        local key = istable(e) and e[1] ~= nil and tostring(e[1]) or ""
        if key ~= "" then
            out[key] = ARK_ITEMRENDER.Sanitize({
                px = e[2], py = e[3], pz = e[4], dp = e[5], dy = e[6], dr = e[7],
                zoom = e[8], scale = e[9],
            })
        end
    end
    return out
end

local function Ecouter()
    if not (ARK_BIGNET and ARK_BIGNET.Receive) then return end
    ARK_BIGNET.Receive("ARK_ItemRender_Sync", function(tbl)
        if not istable(tbl) then return end
        Appliquer(LireListe(tbl.o), LireListe(tbl.c))
    end, "ark_itemrender")
end

-- ARK_BIGNET se charge avant ce fichier ; la reprise a InitPostEntity couvre
-- un ordre de chargement qui changerait. Meme identifiant : elle remplace.
Ecouter()
hook.Add("InitPostEntity", "ARK_ItemRender_Ecoute", Ecouter)


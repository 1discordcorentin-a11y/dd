-- oink.industries
-- lua source: addons/ark_craft/lua/ark_craft/cl_craft_overlay.lua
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

-- ============================================================================
--  LE TUTORIEL ET LE CARNET — LE VOILE COMMUN AUX TROIS ECRANS
--
--  CE N'EST PAS UN PANNEAU PARALLELE. Il n'y a ni `DFrame`, ni `MakePopup`, ni
--  fenetre : ce fichier ne fait que dessiner dans le `Paint` de l'ecran qui
--  l'appelle, et lire les clics que cet ecran lui passe. L'Atelier, la Forge et
--  l'Alchimie gardent leur fenetre, leur fond, leurs polices et leur souris.
--
--  POURQUOI UN SEUL FICHIER POUR TROIS ECRANS. Les trois partagent exactement
--  la meme geometrie — un « stage » 16/9 et les helpers `X/Y/W/H` qui en
--  tirent des fractions. Le voile en profite : il recoit ces fonctions dans son
--  contexte et dessine dans le repere de l'ecran appelant, sans rien savoir de
--  lui. Trois copies du meme rendu auraient diverge des la premiere retouche.
--
--  CE QU'IL MONTRE : le tutoriel du poste, cinq pages, du geste au niveau.
--  Le carnet de recherche qu'il dessinait aussi a disparu le 16 septembre
--  2026 avec les recettes secretes : tout se lit dans la liste du poste.
--
--  LES NOMBRES DU TUTORIEL VIENNENT DE L'EQUILIBRAGE. « niveau 5 »,
--  « tous les 10 niveaux » sont lus dans `ARK_CRAFT.REGLES` au moment du
--  rendu : un reglage change, le texte suit, personne ne retouche ce fichier.
-- ============================================================================

if not CLIENT then return end

ARK_CRAFT = ARK_CRAFT or {}
ARK_CRAFT.Overlay = ARK_CRAFT.Overlay or {}

local O = ARK_CRAFT.Overlay

-- ── L'ETAT, ET RIEN D'AUTRE ─────────────────────────────────────────────────
--
--  Un seul voile a la fois : les trois ecrans ne s'ouvrent jamais ensemble.
local E = {
    mode    = nil,   -- nil | "tuto"
    poste   = nil,
    page    = 1,
    rects   = nil,   -- zones cliquables de la derniere frame
}

-- ════════════════════════════════════════════════════════════════════════════
--  LES PAGES
-- ════════════════════════════════════════════════════════════════════════════
--
--  Un paragraphe est une LISTE DE SEGMENTS. Un segment est soit une chaine
--  ordinaire, soit `{ texte, true }` pour ce qui doit ressortir : un chiffre
--  d'equilibrage, un mot que le joueur doit retenir.
--
--  LES SEGMENTS SONT RESOLUS A CHAQUE OUVERTURE, pas au chargement : les
--  regles peuvent bouger en cours de partie (`ARK_EQ`), et une table figee au
--  chargement afficherait « niveau 5 » longtemps apres que le palier a change.

local function Regle(cle, defaut)
    local R = ARK_CRAFT.REGLES or {}
    if ARK_CRAFT.Regle then return ARK_CRAFT.Regle(cle, R[cle] or defaut) end
    return R[cle] or defaut
end

--- Les paliers de maitrise, en clair : « 5 », « 10 » et « 20 ».
local function Paliers()
    return tostring(Regle("decouverte_palier2", 5)),
           tostring(Regle("decouverte_palier3", 10)),
           tostring(Regle("decouverte_palier4", 20))
end

--- Les cinq pages d'un metier.
---
--- L'ORDRE EST CELUI DU GESTE : consulter une recette, reunir ses ingredients,
--- placer ou regler, fabriquer et gagner de l'experience, monter en niveau
--- pour ouvrir les tiers suivants. Depuis le 16 septembre 2026, aucune recette
--- n'est secrete : le tutoriel ne parle plus de decouverte ni de carnet.
local function Pages(poste)
    local p2, p3, p4 = Paliers()

    if poste == "forge" then
        return {
            { titre = "Consulter une recette", corps = {
                { "L'onglet ", { "Recettes", true }, " liste toutes les recettes de Forge, T1 à T4, dès le premier jour. ",
                  "Cliquez sur l'une d'elles : ses matières, son combustible, son additif et ses réglages se posent sur l'établi." },
                { "Une recette au-dessus de votre niveau se consulte quand même : son niveau requis est indiqué dans le coin de son icône." },
            } },
            { titre = "Réunir les ingrédients", corps = {
                { "L'établi montre ce que vous possédez et ce qui manque : un emplacement ",
                  { "rouge", true }, " signale une ressource insuffisante." },
                { "Les ressources viennent de la récolte et des autres postes ; l'huile de forge, facultative, augmente vos chances d'amélioration." },
            } },
            { titre = "Placer et régler", corps = {
                { "Une recette de Forge dépend des ", { "matières", true }, ", du ",
                  { "combustible", true }, ", de l'", { "additif", true }, ", de la ",
                  { "température", true }, " et du ", { "travail", true }, " choisi." },
                { "Tous les éléments doivent correspondre. Les améliorations demandent l'équipement du rang précédent ; en cas d'échec, ",
                  { "votre équipement reste intact", true }, " mais une partie des ressources peut être perdue." },
            } },
            { titre = "Fabriquer", corps = {
                { "Le bouton ", { "Tester", true }, " lance la fabrication : ", { "une recette complète réussit toujours", true },
                  ". Pour une amélioration, la bande au-dessus donne vos chances : base, maîtrise, huile." },
                { "Chaque fabrication, et chaque amélioration réussie, vous rapporte de l'expérience de Forgeron." },
            } },
            { titre = "Monter en niveau", corps = {
                { "Le niveau de Forgeron ouvre les tiers : T1 dès le niveau 1, T2 au niveau ",
                  { p2, true }, ", T3 au niveau ", { p3, true }, ", T4 au niveau ", { p4, true }, "." },
                { "Tant que le niveau manque, le bouton le dit : « Niveau 5 en Forgeron requis ». Dès qu'il est atteint, la recette se fabrique, sans rien d'autre à faire." },
                { "Votre maîtrise améliore légèrement vos chances d'amélioration tous les ",
                  { tostring(Regle("maitrise_pas", 10)) .. " niveaux", true }, "." },
            } },
        }
    end

    if poste == "alchimie" then
        return {
            { titre = "Consulter une recette", corps = {
                { "L'onglet ", { "Recettes", true }, " liste toutes les préparations, T1 à T4, dès le premier jour. ",
                  "Cliquez sur l'une d'elles : sa base, ses ingrédients, son catalyseur et ses réglages se posent sur l'alambic." },
                { "Une préparation au-dessus de votre niveau se consulte quand même : son niveau requis est indiqué dans le coin de son icône." },
            } },
            { titre = "Réunir les ingrédients", corps = {
                { "L'alambic montre ce que vous possédez et ce qui manque : un emplacement ",
                  { "rouge", true }, " signale une ressource insuffisante." },
                { "Les ingrédients viennent de la récolte, et certains catalyseurs d'autres préparations." },
            } },
            { titre = "Placer et régler", corps = {
                { "Une préparation dépend de sa ", { "base", true }, ", de ses ",
                  { "ingrédients", true }, ", de son ", { "catalyseur", true }, ", de la ",
                  { "chauffe", true }, " et de la ", { "durée", true }, "." },
                { "L'ordre des ingrédients n'a pas d'importance : on mélange, on n'assemble pas." },
            } },
            { titre = "Préparer", corps = {
                { "Le bouton ", { "Préparer", true }, " lance la préparation : ", { "une recette complète réussit toujours", true }, "." },
                { "Chaque préparation vous rapporte de l'expérience d'Alchimiste." },
            } },
            { titre = "Monter en niveau", corps = {
                { "Le niveau d'Alchimiste ouvre les tiers : T1 dès le niveau 1, T2 au niveau ",
                  { p2, true }, ", T3 au niveau ", { p3, true }, ", T4 au niveau ", { p4, true }, "." },
                { "Tant que le niveau manque, le bouton le dit : « Niveau 5 en Alchimiste requis ». Dès qu'il est atteint, la préparation se fait, sans rien d'autre à faire." },
            } },
        }
    end

    return {
        { titre = "Consulter une recette", corps = {
            { "L'onglet ", { "Recettes", true }, " liste toutes les recettes de l'Atelier, T1 à T4, dès le premier jour. ",
              "Cliquez sur l'une d'elles : ses ingrédients se placent dans la grille, à leur position exacte." },
            { "Une recette au-dessus de votre niveau se consulte quand même : son niveau requis est indiqué dans le coin de son icône." },
        } },
        { titre = "Réunir les ingrédients", corps = {
            { "La grille montre ce que vous possédez et ce qui manque : une case ",
              { "rouge", true }, " signale une ressource insuffisante." },
            { "Les ressources viennent de la récolte et des autres postes." },
        } },
        { titre = "Placer", corps = {
            { "Une recette dépend des ingrédients, des quantités et de leur ",
              { "position exacte", true },
              " dans les neuf cases. Le même matériau posé ailleurs donne autre chose, ou rien." },
            { "Une amélioration se pose au centre, avec l'équipement du rang précédent ; en cas d'échec, ",
              { "votre équipement reste intact", true }, "." },
        } },
        { titre = "Fabriquer", corps = {
            { "Le bouton ", { "Fabriquer", true }, " lance la fabrication : ", { "une recette complète réussit toujours", true },
              ". ", { "Améliorer", true }, " peut échouer : la bande au-dessus donne alors vos chances (base et maîtrise)." },
            { "Chaque fabrication, et chaque amélioration réussie, vous rapporte de l'expérience d'Artisan." },
        } },
        { titre = "Monter en niveau", corps = {
            { "Le niveau d'Artisan ouvre les tiers : T1 dès le niveau 1, T2 au niveau ",
              { p2, true }, ", T3 au niveau ", { p3, true }, ", T4 au niveau ", { p4, true }, "." },
            { "Tant que le niveau manque, le bouton le dit : « Niveau 5 en Artisan requis ». Dès qu'il est atteint, la recette se fabrique, sans rien d'autre à faire." },
        } },
    }
end

local NOMS = { atelier = "Atelier", forge = "Forge", alchimie = "Alchimie" }

-- ── LES PALETTES ────────────────────────────────────────────────────────────
--
--  Chaque metier garde SON accent — celui de son ecran. Le voile s'y accorde au
--  lieu d'imposer une couleur neutre qui aurait l'air posee par-dessus.
local PAL = {
    atelier  = { accent = Color(240, 196, 106), trait = Color(224, 138, 42) },
    forge    = { accent = Color(255, 215,  94), trait = Color(224, 138, 42) },
    alchimie = { accent = Color(120, 232, 186), trait = Color( 70, 210, 160) },
}

local C_VOILE   = Color(0, 0, 0, 170)
local C_FOND    = Color(22, 20, 17, 252)
local C_BORD    = Color(14, 13, 11, 255)
local C_TEXTE   = Color(230, 225, 212)
local C_SOURD   = Color(150, 143, 129)
local C_TSOURD  = Color(110, 104,  93)
local C_BTN     = Color(255, 255, 255, 14)
local C_BTNH    = Color(255, 255, 255, 34)
local C_LIGNE   = Color(255, 255, 255, 20)
local C_CARTE   = Color(255, 255, 255, 10)
local C_OUI     = Color(126, 206, 168)
local C_NON     = Color(214, 118, 108)
local C_DANGER  = Color(190,  70,  60)
local C_DANGERH = Color(220,  92,  78)

-- ════════════════════════════════════════════════════════════════════════════
--  LA MISE EN LIGNE, MISE EN CACHE
-- ════════════════════════════════════════════════════════════════════════════
--
--  DECOUPER UN PARAGRAPHE COUTE UN `GetTextSize` PAR MOT. Le refaire soixante
--  fois par seconde pour un texte qui ne bouge pas est exactement l'allocation
--  par frame que l'§2 d'OPTIMISATION.md interdit.
--
--  La cle du cache tient la largeur ET la police : elles changent quand le
--  joueur change de resolution, et rien d'autre ne peut invalider le decoupage.
local cacheLignes = {}

--- Decoupe une liste de segments en lignes, chaque ligne restant une liste de
--- segments. Le resultat est garde tant que la largeur ne bouge pas.
local function Lignes(segments, font, largeur, cle)
    local c = cacheLignes[cle]
    if c and c.font == font and c.largeur == largeur then return c.lignes end

    surface.SetFont(font)
    local lignes, ligne, x = {}, {}, 0

    for _, seg in ipairs(segments) do
        local texte  = istable(seg) and seg[1] or seg
        local accent = istable(seg) and seg[2] or false

        -- L'ESPACE DE TETE D'UN SEGMENT COMPTE.
        --
        --  `gmatch("%S+%s*")` le mangeait : le segment accentue « position
        --  exacte » etait suivi de « dans les neuf cases », dont l'espace
        --  initial disparaissait — et le joueur lisait « position exactedans
        --  les neuf cases ». Le defaut ne se voit ni au chargement ni dans le
        --  texte source, seulement a l'ecran, sur les phrases a segments.
        --
        --  On capture donc l'espace AVEC le mot, et on ne le retire qu'en
        --  debut de ligne, ou il creuserait un creux a gauche.
        for esp, mot in texte:gmatch("(%s*)(%S+%s*)") do
            local avec = esp .. mot
            local l = surface.GetTextSize(avec)
            if x + l > largeur and #ligne > 0 then
                lignes[#lignes + 1] = ligne
                ligne, x = {}, 0
                avec = mot
                l = surface.GetTextSize(avec)
            end
            ligne[#ligne + 1] = { avec, accent, l }
            x = x + l
        end
    end
    if #ligne > 0 then lignes[#lignes + 1] = ligne end

    cacheLignes[cle] = { font = font, largeur = largeur, lignes = lignes }
    return lignes
end

--- Dessine des lignes deja decoupees. Rend la hauteur consommee.
local function DessinerLignes(lignes, font, x, y, pas, accent)
    for _, ligne in ipairs(lignes) do
        local cx = x
        for _, m in ipairs(ligne) do
            draw.SimpleText(m[1], font, cx, y, m[2] and accent or C_TEXTE,
                TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            cx = cx + m[3]
        end
        y = y + pas
    end
    return y
end

-- ── UN BOUTON, PARTOUT LE MEME ──────────────────────────────────────────────
local function Bouton(ctx, cle, label, x, y, w, h, style)
    local hov = ctx.mx >= x and ctx.mx <= x + w and ctx.my >= y and ctx.my <= y + h
    local pal = PAL[E.poste] or PAL.atelier

    local fond = hov and C_BTNH or C_BTN
    if style == "danger" then fond = hov and C_DANGERH or C_DANGER end
    draw.RoundedBox(0, x, y, w, h, fond)

    draw.NoTexture()
    if style == "danger" then
        surface.SetDrawColor(C_DANGERH)
    elseif style == "primaire" then
        surface.SetDrawColor(pal.trait)
    else
        surface.SetDrawColor(C_LIGNE)
    end
    surface.DrawOutlinedRect(x, y, w, h, 1)

    local col = C_TEXTE
    if style == "primaire" then col = pal.accent end
    if style == "muet" then col = C_TSOURD end
    draw.SimpleText(label, ctx.F(16), x + w / 2, y + h / 2, col,
        TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

    if style ~= "muet" then E.rects[cle] = { x, y, w, h } end
end

--- L'entête commune : le métier, ce qu'on regarde, et le compteur.
local function Entete(ctx, x, y, w, sous)
    local pal = PAL[E.poste] or PAL.atelier
    draw.SimpleText((NOMS[E.poste] or "Métier"), ctx.F(20), x, y, pal.accent,
        TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    draw.SimpleText(sous, ctx.F(15), x + w, y + ctx.H(0.006), C_TSOURD,
        TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)

    local ly = y + ctx.H(0.036)
    surface.SetDrawColor(C_LIGNE)
    draw.NoTexture()
    surface.DrawRect(x, ly, w, math.max(1, math.Round(ctx.W(1 / 1920))))
    return ly + ctx.H(0.024)
end

-- ════════════════════════════════════════════════════════════════════════════
--  LE TUTORIEL
-- ════════════════════════════════════════════════════════════════════════════

local function DessinerTuto(ctx)
    local pages = Pages(E.poste)
    local page  = pages[E.page] or pages[1]

    local cw = math.min(ctx.SW * 0.44, ctx.W(0.3125))    -- 600 @1920, borné en 16/9
    local pad = ctx.W(0.0177)

    -- LA CARTE SUIT SON CONTENU.
    --
    --  Elle etait haute de 0,40 du stage, quelle que soit la page. Mesuree avec
    --  les VRAIES metriques de JANSINA — une police etroite, 0,36 em par
    --  caractere — ca laissait jusqu'a 175 px de vide sous le dernier
    --  paragraphe, et un creux different a chaque page.
    --
    --  ON COMPTE LES LIGNES QU'ON VA POSER, puis on ajoute ce qui les encadre.
    --  Le decoupage est deja en cache : le mesurer ici ne coute rien de plus
    --  que de le dessiner.
    local largeur = cw - pad * 2
    local font    = ctx.F(17)
    local pas     = ctx.H(0.026)

    local nLignes = 0
    for i, para in ipairs(page.corps) do
        nLignes = nLignes + #Lignes(para, font, largeur,
            E.poste .. "/" .. E.page .. "/" .. i .. "/" .. math.Round(largeur))
    end

    --  Entête + filet + titre + les paragraphes + un blanc par paragraphe +
    --  la barre de navigation. Un plancher garde les pages courtes lisibles.
    local ch = math.max(ctx.H(0.26),
        pad * 2                      -- marges haute et basse
        + ctx.H(0.036 + 0.024)       -- l'entête et son filet
        + ctx.H(0.048)               -- le titre
        + nLignes * pas
        + #page.corps * ctx.H(0.014) -- le blanc entre paragraphes
        + ctx.H(0.036)               -- la barre de navigation
        + ctx.H(0.020))              -- sa respiration

    local cx = ctx.SX + ctx.SW / 2 - cw / 2
    local cy = ctx.SY + ctx.SH / 2 - ch / 2

    draw.RoundedBox(0, cx, cy, cw, ch, C_FOND)
    draw.NoTexture()
    surface.SetDrawColor(C_BORD)
    surface.DrawOutlinedRect(cx, cy, cw, ch, math.max(1, math.Round(ctx.W(2 / 1920))))

    local y = Entete(ctx, cx + pad, cy + pad, cw - pad * 2,
        E.page .. " / " .. #pages)

    local pal = PAL[E.poste] or PAL.atelier
    draw.SimpleText(page.titre, ctx.F(24), cx + pad, y, C_TEXTE,
        TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    y = y + ctx.H(0.048)

    for i, para in ipairs(page.corps) do
        local lignes = Lignes(para, font, largeur,
            E.poste .. "/" .. E.page .. "/" .. i .. "/" .. math.Round(largeur))
        y = DessinerLignes(lignes, font, cx + pad, y, pas, pal.accent) + ctx.H(0.014)
    end

    -- ── LA NAVIGATION ───────────────────────────────────────────────────────
    local bw, bh = ctx.W(0.062), ctx.H(0.036)
    local by = cy + ch - pad - bh

    -- « Fermer » en page 1 : un joueur qui connait deja son metier ne doit pas
    -- avoir a traverser quatre pages pour retourner a son etabli.
    if E.page > 1 then
        Bouton(ctx, "prec", "Précédent", cx + pad, by, bw, bh)
    else
        Bouton(ctx, "fermer", "Fermer", cx + pad, by, bw, bh)
    end

    if E.page < #pages then
        Bouton(ctx, "suiv", "Suivant", cx + cw - pad - bw, by, bw, bh, "primaire")
    else
        Bouton(ctx, "fermer", "Terminer", cx + cw - pad - bw, by, bw, bh, "primaire")
    end

    draw.SimpleText("Échap ferme le tutoriel, pas le poste", ctx.F(14),
        cx + cw / 2, by + bh / 2, C_TSOURD, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

-- LE CARNET DE RECHERCHE N'EXISTE PLUS ICI. Il montrait les pistes d'un joueur
-- vers des recettes secretes ; depuis le 16 septembre 2026, toutes les recettes
-- se lisent dans la liste du poste, il n'y a plus rien a pister. Le voile ne
-- connait plus qu'un mode : le tutoriel.

-- ════════════════════════════════════════════════════════════════════════════
--  L'API DES TROIS ECRANS
-- ════════════════════════════════════════════════════════════════════════════

--- Le voile est-il ouvert ?
function O.Actif()
    return E.mode ~= nil
end

--- La bande reservee aux chances, entre les derniers reglages et le bouton.
---
--- LE CALCUL VIT ICI, PAS DANS CHAQUE ECRAN. Les trois postes ont le meme
--- besoin — une bande entre ce qui precede et le bouton — et trois copies de
--- cette arithmetique auraient diverge. Surtout : un banc peut appeler CETTE
--- fonction, alors qu'il ne peut pas appeler trois blocs noyes dans trois
--- `Paint`.
---
--- @param bas number l'ordonnee ou finissent les derniers reglages
--- @param haut number l'ordonnee ou commence le bouton principal
--- @param x,w number les bords gauche et la largeur de la bande
--- @return number,number,number,number la bande
function O.BandeEtat(ctx, bas, haut, x, w)
    -- DES MARGES FINES : a la Forge, l'espace entre les boutons du type de
    -- travail et le bouton « Tester » ne fait qu'une vingtaine de pixels a
    -- 1080p. Deux marges genereuses la reduiraient a rien.
    local marge = ctx.H(0.003)
    local y = bas + marge
    local h = math.max(ctx.H(0.012), haut - y - marge)
    return x, y, w, h
end

--- La BANDE d'état : le détail des chances, ou le verrou de niveau.
---
--- ELLE REMPLACE UN POURCENTAGE MUET. « 69 % » ne dit pas au joueur si son
--- niveau y est pour quelque chose ni ce que son huile lui rapporte ; le détail
--- lui dit quoi changer pour faire mieux.
---
--- ELLE RECOIT UNE BANDE, PLUS UN POINT. La première version se posait à une
--- hauteur fixe au-dessus du bouton, sans rien savoir de ce qui la surplombait :
--- en Alchimie elle tombait sur les boutons de durée, à la Forge sur ceux du
--- type de travail. Chaque écran calcule maintenant sa bande ENTRE ses derniers
--- réglages et son bouton, et le texte se centre dedans — il ne peut plus mordre
--- sur quoi que ce soit, parce que la place lui est donnée au lieu d'être prise.
---
--- LE TEXTE NE SE TRONQUE JAMAIS. S'il ne tient pas, on descend d'un cran de
--- police, puis on passe à une écriture abrégée. « Total » coupé en deux serait
--- pire que pas de ligne du tout.
---
--- LE VERROU PASSE DEVANT LES CHANCES. Une recette hors de portée n'a pas de
--- chances à annoncer : elle a un niveau à atteindre.
---
--- @param poste string le métier de l'écran appelant
--- @param x,y,w,h number la bande réservée
--- @param bonusNom string|nil le nom du bonus de ce poste (« Huile »)
--- @return boolean vrai si quelque chose a été écrit
function O.LigneEtat(ctx, poste, x, y, w, h, bonusNom)
    local pal = PAL[poste] or PAL.atelier

    local verrouille, requis = false, 0
    if ARK_CRAFT.ApercuVerrouille then
        verrouille, requis = ARK_CRAFT.ApercuVerrouille(poste)
    end

    -- LES CHANCES SE LISENT MEME SUR UNE RECETTE VERROUILLEE (16 septembre
    -- 2026) : le joueur consulte ce qui l'attend au niveau suivant. Le verrou,
    -- lui, est ecrit sur le bouton. La bande ne dit « verrouillee » que si le
    -- serveur n'a pas donne de chances a afficher.
    local texte = ARK_CRAFT.LigneChances and ARK_CRAFT.LigneChances(bonusNom)
    local couleur = pal.accent
    if verrouille and not texte then
        texte = ("Recette verrouillée — niveau %d requis."):format(requis)
        couleur = C_NON
    elseif verrouille then
        couleur = C_NON
    end
    if not texte then return false end

    -- ── LA PLUS GRANDE POLICE QUI TIENT ─────────────────────────────────────
    --
    --  On essaie la taille normale, puis deux crans en dessous, puis la forme
    --  abrégée aux mêmes tailles. Le premier essai qui tient gagne. Si aucun ne
    --  tient — une bande vraiment trop étroite — on garde le plus petit et on
    --  laisse déborder plutôt que de couper : un débordement se voit et se
    --  corrige, un mot tronqué se lit de travers sans qu'on sache pourquoi.
    local abrege = texte
        :gsub("Maîtrise : ", "Maît. ")
        :gsub("Total : ", "Tot. ")
        :gsub("Base : ", "Base ")

    local essais = {
        { texte,  15 }, { texte,  14 }, { texte,  13 },
        { abrege, 14 }, { abrege, 13 }, { abrege, 12 },
    }

    --  ON REGARDE LES DEUX DIMENSIONS. La premiere version ne mesurait que la
    --  largeur : a la Forge, la bande libre entre les boutons du type de
    --  travail et le bouton « Tester » fait treize pixels de haut a 1080p, et
    --  une police de quinze y debordait d'un pixel en haut comme en bas.
    local choisi, police = essais[#essais][1], ctx.F(essais[#essais][2])
    for _, e in ipairs(essais) do
        local f = ctx.F(e[2])
        surface.SetFont(f)
        local lw, lh = surface.GetTextSize(e[1])
        if lw <= w and lh <= h then
            choisi, police = e[1], f
            break
        end
    end

    -- CENTRE DANS LA BANDE, dans les deux sens.
    draw.SimpleText(choisi, police, x + w / 2, y + h / 2, couleur,
        TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    return true
end

-- ════════════════════════════════════════════════════════════════════════════
--  LA QUANTITE : combien d'exemplaires part un clic sur le bouton principal
-- ════════════════════════════════════════════════════════════════════════════
--
--  « −  ×N  + » a droite du bouton. Maj+clic avance de dix, un clic sur le
--  nombre ouvre la saisie. Le serveur fabrique N fois la meme pose et s'arrete
--  des qu'il manque quelque chose : le client ne fait que demander.

-- Les trois zones du selecteur, mutees sur place (zero allocation). Le dessin
-- et le clic les recalculent chacun depuis le bouton : le clic ne depend pas
-- d'une frame deja dessinee.
local ZL = { moins = {}, valeur = {}, plus = {} }

-- Les libelles « ×N », bornes par LOT_MAX : construits une fois chacun.
local TXT_LOT = {}
local function TexteLot(n)
    local t = TXT_LOT[n]
    if not t then t = "×" .. n; TXT_LOT[n] = t end
    return t
end

local function Dans(r, x, y)
    return x >= r[1] and x <= r[1] + r[3] and y >= r[2] and y <= r[2] + r[4]
end

local function Case(r, x, y, w, h)
    r[1], r[2], r[3], r[4] = x, y, w, h
end

local function DessinerCase(ctx, r, texte, font, col)
    local hov = Dans(r, ctx.mx, ctx.my)
    draw.RoundedBox(0, r[1], r[2], r[3], r[4], hov and C_BTNH or C_BTN)
    draw.NoTexture()
    surface.SetDrawColor(C_LIGNE)
    surface.DrawOutlinedRect(r[1], r[2], r[3], r[4], 1)
    draw.SimpleText(texte, font, r[1] + r[3] / 2, r[2] + r[4] / 2, col,
        TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

--- Place les trois zones entre le bouton et le bord droit du panneau.
--- @return boolean faux s'il n'y a pas la place
local function Placer(ctx, bx, by, bw, bh, droite)
    local x = bx + bw + ctx.W(0.006)
    local w = droite - ctx.W(0.010) - x
    if w <= 0 then return false end
    local cote = math.min(bh, w * 0.28)
    Case(ZL.moins,  x, by, cote, bh)
    Case(ZL.valeur, x + cote, by, w - 2 * cote, bh)
    Case(ZL.plus,   x + w - cote, by, cote, bh)
    return true
end

--- Dessine le selecteur.
---
--- @param bx,by,bw,bh number le bouton principal, SANS l'effet de survol
--- @param droite number l'abscisse du bord droit du panneau
function O.Quantite(ctx, poste, bx, by, bw, bh, droite)
    if not Placer(ctx, bx, by, bw, bh, droite) then return end

    local n = ARK_CRAFT.Lot(poste)
    local pal = PAL[poste] or PAL.atelier
    DessinerCase(ctx, ZL.moins, "−", ctx.F(20), n > 1 and C_TEXTE or C_TSOURD)
    DessinerCase(ctx, ZL.valeur, TexteLot(n), ctx.F(18), pal.accent)
    DessinerCase(ctx, ZL.plus, "+", ctx.F(20),
        n < ARK_CRAFT.LOT_MAX and C_TEXTE or C_TSOURD)
end

local function SaisirLot(poste)
    local UI = ARK_UI
    if not (UI and UI.Prompt) then return end
    UI.Prompt{
        title       = "QUANTITÉ",
        text        = ("Combien d'exemplaires d'un seul clic ? De 1 à %d.")
                          :format(ARK_CRAFT.LOT_MAX),
        default     = tostring(ARK_CRAFT.Lot(poste)),
        numeric     = true,
        accent      = (PAL[poste] or PAL.atelier).accent,
        onConfirm   = function(v)
            if tonumber(v) then ARK_CRAFT.RegleLot(poste, v) end
        end,
    }
end

--- Le clic, avec la meme geometrie que le dessin. Rend vrai quand il tombait
--- sur le selecteur.
function O.ClicQuantite(ctx, poste, bx, by, bw, bh, droite)
    if not Placer(ctx, bx, by, bw, bh, droite) then return false end

    local n = ARK_CRAFT.Lot(poste)
    local dix = input.IsShiftDown()

    if Dans(ZL.moins, ctx.mx, ctx.my) then
        ARK_CRAFT.RegleLot(poste, dix and (math.ceil(n / 10) - 1) * 10 or n - 1)
        return true
    end
    if Dans(ZL.plus, ctx.mx, ctx.my) then
        ARK_CRAFT.RegleLot(poste, dix and (math.floor(n / 10) + 1) * 10 or n + 1)
        return true
    end
    if Dans(ZL.valeur, ctx.mx, ctx.my) then
        SaisirLot(poste)
        return true
    end
    return false
end

--- Ouvre le tutoriel. `mode` est ignore : il n'y a plus que lui (le carnet de
--- recherche a disparu avec les recettes secretes).
function O.Ouvrir(poste, mode)
    E.mode    = "tuto"
    E.poste   = poste
    E.page    = 1
    E.rects   = nil

    -- ON NOTE LE TUTORIEL VU DES QU'IL S'AFFICHE, pas au bouton « Terminer ».
    -- Un joueur qui le ferme a la premiere page l'a vu : le lui remettre a la
    -- prochaine ouverture serait le punir d'avoir voulu travailler.
    --
    -- ON NE LE NOTE QU'UNE FOIS. Le bouton « ? » rouvre le meme tutoriel des
    -- dizaines de fois dans une vie de personnage : sans ce test, chaque
    -- ouverture repartirait vers le serveur pour redire ce qu'il sait deja, et
    -- la cadence finirait par en rejeter — silencieusement.
    if E.mode == "tuto" and ARK_CRAFT.MarquerTutoVu
       and ARK_CRAFT.TutoVu and not ARK_CRAFT.TutoVu(poste) then
        ARK_CRAFT.MarquerTutoVu(poste)
    end
end

--- Ferme le voile. L'écran, lui, reste ouvert.
function O.Fermer()
    E.mode, E.rects = nil, nil
end

--- Le tutoriel doit-il s'ouvrir tout seul ? À appeler à la construction de
--- l'écran.
---
--- IL NE S'OUVRE QU'A LA PREMIERE UTILISATION DU METIER, par personnage. Ensuite
--- il reste sous le bouton « ? », et ce fichier n'a plus rien à décider.
function O.PeutEtreAuto(poste)
    if not ARK_CRAFT.TutoVu then return false end
    return not ARK_CRAFT.TutoVu(poste)
end

--- À appeler dans le `Paint` de l'écran, en dernier — le voile passe au-dessus.
---
--- `ctx` porte la géométrie de l'écran appelant : `SX/SY/SW/SH`, les helpers
--- `W`/`H`, la fonction de police `F`, et la souris `mx`/`my`.
function O.Dessiner(ctx)
    if not E.mode then return end

    E.rects = {}
    surface.SetDrawColor(C_VOILE)
    draw.NoTexture()
    surface.DrawRect(0, 0, ScrW(), ScrH())

    DessinerTuto(ctx)
end

--- Le clic. Rend vrai quand le voile l'a consommé — l'écran ne doit alors rien
--- en faire.
---
--- IL CONSOMME TOUT CE QUI TOMBE PENDANT QU'IL EST OUVERT, y compris à côté de
--- la carte : sans ça, un clic manqué déplacerait un ingrédient sous le voile,
--- et le joueur découvrirait sa grille changée en refermant.
function O.Clic(ctx, code)
    if not E.mode then return false end
    if code ~= MOUSE_LEFT then return true end
    if not E.rects then return true end

    for cle, r in pairs(E.rects) do
        if ctx.mx >= r[1] and ctx.mx <= r[1] + r[3]
           and ctx.my >= r[2] and ctx.my <= r[2] + r[4] then

            if cle == "fermer" then
                O.Fermer()
            elseif cle == "prec" then
                E.page = math.max(1, E.page - 1)
            elseif cle == "suiv" then
                E.page = math.min(#Pages(E.poste), E.page + 1)
            end
            return true
        end
    end

    return true
end

--- La molette. Le voile ne defile plus rien, mais il l'avale tant qu'il est
--- ouvert : la liste en dessous ne doit pas bouger sous le tutoriel.
function O.Molette(delta)
    return E.mode ~= nil
end

--- Échap. Rend vrai quand le voile s'est fermé — l'écran ne doit alors PAS se
--- fermer lui-même.
function O.Echap()
    if not E.mode then return false end


    O.Fermer()
    return true
end

-- Un changement de résolution invalide tout le découpage : les largeurs de la
-- clé ne correspondent plus à rien, et le cache grandirait sans fin.
hook.Add("OnScreenSizeChanged", "ARK_Craft_OverlayCache", function()
    cacheLignes = {}
end)


-- oink.industries
-- lua source: addons/ark_tab/lua/ark_tab/cl_ark_tab.lua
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

-- Scoreboard Arkaïa — refonte complete, un seul panel, tout en Paint.
--
-- Zero reseau : chaque donnee affichee (nom RP, village, grade, frags,
-- morts, ping, rang staff) est deja repliquee par le moteur ou le core.
-- Les actions staff passent par la console SAM, qui valide cote serveur.
--
-- Optimisation (OPTIMISATION.md) :
--   * materiaux et fonts crees UNE fois au chargement, jamais en Paint ;
--   * les lectures NW se font dans un instantane rebati a 1 Hz tant que
--     le tab est ouvert — le Paint ne lit que des tables locales ;
--   * fondu a l'ouverture via l'alpha du panel (0.2 s), aucun recalcul.
-- ───────────────────────────────────────────────────────────────

-- ── Assets (caches au chargement, jamais dans un Paint) ────────────────────
-- 08/12 (chargement du jeu) : ces images etaient decodees par chaque joueur au chargement. Chacune l'est
-- maintenant a son premier dessin (ouverture du TAB).
local CHEMINS_PARESSEUX = {
    MAT_BG = { "arkaia_tab/arkaia_tab_bg.png", "noclamp smooth" },
    MAT_ROW = { "arkaia_tab/arkaia_tab_row.png", "noclamp smooth" },
    MAT_ROW_STAFF = { "arkaia_tab/arkaia_tab_row_staff.png", "noclamp smooth" },
    MAT_SIDEBAR = { "arkaia_tab/arkaia_tab_sidebar.png", "noclamp smooth" },
    MAT_CONN = { "arkaia_tab/arkaia_tab_conn.png", "noclamp smooth" },
    MAT_SCORE = { "arkaia_tab/arkaia_tab_score.png", "noclamp smooth" },
    MAT_SCROLL_T = { "arkaia_tab/arkaia_tab_scroll_thumb.png", "noclamp smooth" },
    MAT_SCROLL_B = { "arkaia_tab/arkaia_tab_scroll_track.png", "noclamp smooth" },
    MAT_PERSO = { "arkaia_tab/arkaia_tab_perso.png", "noclamp smooth" },
    MAT_AURA = { "arkaia_tab/arkaia_tab_aura.png", "noclamp smooth" },
    MAT_KONOHA = { "arkaia_tab/arkaia_tab_konoha.png", "noclamp smooth" },
    MAT_KIRI = { "arkaia_tab/arkaia_tab_kiri.png", "noclamp smooth" },
    MAT_KONOHA_HORS = { "arkaia_tab/arkaia_tab_konoha_hors.png", "noclamp smooth" },
}
local MATS_PARESSEUX = setmetatable({}, { __index = function(t, k)
    local c = CHEMINS_PARESSEUX[k]
    if not c then return nil end
    local m = Material(c[1], c[2])
    rawset(t, k, m)
    return m
end })


-- ── Couleurs (design de reference) ─────────────────────────────────────────
local COL_TXT      = Color(239, 233, 218)        -- #efe9da
local COL_TXT_DIM  = Color(141, 141, 141)        -- #8d8d8d
local COL_INK      = Color(43, 43, 43)           -- #2b2b2b : encre sur parchemin
local COL_INK_SOFT = Color(43, 43, 43, 217)      -- opacite .85
local COL_RED      = Color(226, 59, 46)          -- #e23b2e
local COL_BLUE     = Color(47, 111, 226)         -- #2f6fe2
local COL_GREEN    = Color(62, 194, 74)          -- #3ec24a
local COL_SAND     = Color(216, 150, 60)         -- Suna
local COL_GREY     = Color(141, 141, 141)        -- Autres
local COL_STAT     = Color(207, 202, 187)        -- #cfcabb
local COL_STAT_MID = Color(243, 238, 226)        -- #f3eee2
local COL_STAT_SUB = Color(154, 147, 132)        -- #9a9384

local PING_GOOD = 65   -- en dessous : globe vert ; au-dessus : globe rouge
local COL_PING_OK = Color(82, 143, 88)   -- vert desature : lisible sans vibrer sur le parchemin

-- Reutilises chaque frame pour le flottement du perso (aucune allocation en Paint).
local FLOAT_MTX = Matrix()
local FLOAT_VEC = Vector(0, 0, 0)

-- Sections dans l'ordre d'affichage. Icone nil = pas de logo sur les lignes.
-- iconW/iconH : cotes d'affichage (design 1080p) au ratio NATIF de l'asset —
-- forcer un carre ecrasait les logos et les rendait flous.
local SECTIONS_DEF = {
    { key = "Konoha",  label = "KONOHA",  color = COL_RED,   icon = MATS_PARESSEUX.MAT_KONOHA,      iconW = 22, iconH = 15 },
    { key = "Kiri",    label = "KIRI",    color = COL_BLUE,  icon = MATS_PARESSEUX.MAT_KIRI,        iconW = 22, iconH = 17.5 },
    { key = "Suna",    label = "SUNA",    color = COL_SAND,  icon = nil },
    { key = "Nukenin", label = "NUKENIN", color = COL_GREEN, icon = MATS_PARESSEUX.MAT_KONOHA_HORS, iconW = 22, iconH = 20 },
    { key = "",        label = "AUTRES",  color = COL_GREY,  icon = nil },
}

-- ── Echelle : le design est pose en px pour 1080p, tout est multiplie ──────
local S = 1
local function px(n) return math.Round(n * S) end

-- Toutes les cotes du design (voir la maquette : panel 1145x722).
local D = {
    panelW = 1145, panelH = 722,
    padTop = 44, padSide = 40, padBottom = 42, listPad = 36,
    rowH = 42, gap = 7, rowPad = 24, sidebarX = 6, sidebarW = 8,
    headPadTop = 8, headPadBottom = 4,
    facNameSize = 38, facSubSize = 12, colLabelSize = 13,
    iconSize = 22, nameSize = 23, kdSize = 21, kdIcon = 21,
    connSize = 19, connIcon = 18, innerGap = 9,
    staffH = 38, staffGap = 34, btnSize = 16, infoSize = 20, infoRight = 40,
    scrollTop = 106, scrollRight = 38, scrollW = 12, scrollH = 512,
    statsH = 46, statNum = 30, statWord = 26, statSmall = 12,
    persoW = 280, persoOver = 78, auraW = 330, auraH = 230, auraOver = 150,
}

local function CreateFonts()
    S = ScrH() / 1080

    -- JANSINA = fonte "brush" du design (resource/fonts, item workshop 7).
    surface.CreateFont("ArkTab_FacName",  { font = "JANSINA", size = px(D.facNameSize), extended = true, antialias = true })
    surface.CreateFont("ArkTab_Name",     { font = "JANSINA", size = px(D.nameSize),    extended = true, antialias = true })
    surface.CreateFont("ArkTab_KD",       { font = "JANSINA", size = px(D.kdSize),      extended = true, antialias = true })
    surface.CreateFont("ArkTab_Conn",     { font = "JANSINA", size = px(D.connSize),    extended = true, antialias = true })
    surface.CreateFont("ArkTab_Btn",      { font = "JANSINA", size = px(D.btnSize),     extended = true, antialias = true })
    surface.CreateFont("ArkTab_Info",     { font = "JANSINA", size = px(D.infoSize),    extended = true, antialias = true, italic = true })
    surface.CreateFont("ArkTab_StatNum",  { font = "JANSINA", size = px(D.statNum),     extended = true, antialias = true })
    surface.CreateFont("ArkTab_StatWord", { font = "JANSINA", size = px(D.statWord),    extended = true, antialias = true })

    -- Les petites capitales espacees (sous-titres, entetes de colonnes).
    surface.CreateFont("ArkTab_Sub",   { font = "Tahoma", size = px(D.facSubSize) + 2,  weight = 600, extended = true, antialias = true })
    surface.CreateFont("ArkTab_Label", { font = "Tahoma", size = px(D.colLabelSize) + 2, weight = 600, extended = true, antialias = true })
    surface.CreateFont("ArkTab_Small", { font = "Tahoma", size = px(D.statSmall) + 2,   weight = 500, extended = true, antialias = true })

    -- L'Escarmouche : les noms des deux colonnes (un cran plus petit, sans rogner), et la fiche d'une carte.
    surface.CreateFont("ArkTab_NomJeu",  { font = "JANSINA", size = px(20), extended = true, antialias = true })
    surface.CreateFont("ArkTab_NomJeuP", { font = "JANSINA", size = px(17), extended = true, antialias = true })
    surface.CreateFont("ArkTab_Fiche",   { font = "Tahoma", size = px(16), weight = 500, extended = true, antialias = true })
end
CreateFonts()
hook.Add("OnScreenSizeChanged", "ArkTab_Refonts", CreateFonts)

-- Texte en capitales espacees (letter-spacing du CSS). Quelques dizaines de
-- caracteres par frame au total : negligeable.
local function DrawSpaced(text, font, x, y, col, spacing, alignRight)
    surface.SetFont(font)
    text = string.upper(text)
    if alignRight then
        local total = 0
        for i = 1, #text do
            local w = surface.GetTextSize(string.sub(text, i, i))
            total = total + w + spacing
        end
        x = x - total + spacing
    end
    surface.SetTextColor(col.r, col.g, col.b, col.a or 255)
    for i = 1, #text do
        local c = string.sub(text, i, i)
        surface.SetTextPos(x, y)
        surface.DrawText(c)
        local w = surface.GetTextSize(c)
        x = x + w + spacing
    end
end

local function DrawSimple(text, font, x, y, col, xalign, yalign)
    draw.SimpleText(text, font, x, y, col, xalign or TEXT_ALIGN_LEFT, yalign or TEXT_ALIGN_TOP)
end

-- ── Instantane des donnees (rebati a 1 Hz tant que le tab est ouvert) ──────
local Snapshot = { sections = {}, staff = 0, total = 0, rangS = 0 }

local function IsStaffGroup(group)
    return ARK_STAFF and ARK_STAFF.Ranks and ARK_STAFF.Ranks[group] ~= nil or false
end

local function LocalIsStaff()
    local lp = LocalPlayer()
    return IsValid(lp) and IsStaffGroup(lp:GetUserGroup())
end

-- Ce qu'on lit a la place d'un nom qu'on n'a pas le droit de connaitre.
local NOM_INCONNU = "????"

local function BuildSnapshot()
    local buckets = {}
    local staff, total, rangS = 0, 0, 0
    local lp = LocalPlayer()

    for _, ply in ipairs(player.GetAll()) do
        total = total + 1

        if IsStaffGroup(ply:GetUserGroup()) then staff = staff + 1 end

        -- Joueur encore au menu de selection : aucun personnage, donc rien a
        -- nommer. Il etait deja ecarte de la liste avant la refonte du tableau ;
        -- sans ce test il apparait avec son PSEUDO STEAM, ce qui contourne tout
        -- l'anonymat ci-dessous. Il reste compte dans le total des connectes.
        if ply:GetNWInt("CharacterId", 0) <= 0 then continue end

        local grade = ply:GetNWString("CharacterGrade", "")
        if grade == "kage" or grade == "sannin" then rangS = rangS + 1 end

        local faction = ply:GetNWString("CharacterFaction", "")

        -- UN INCONNU RESTE INCONNU.
        --
        -- Le tableau des scores nommait tout le monde : il suffisait d'appuyer
        -- sur une touche pour lire le nom de gens jamais croises, et se
        -- presenter ne servait plus a rien. La regle existait, elle a ete
        -- emportee avec l'ancien fichier lors de la refonte du tableau.
        --
        -- KL_DisplayName est la regle canonique du projet : vrai nom a qui
        -- connait la personne, vrai nom au staff en mode staff, sinon rien.
        -- Ne PAS passer par ARK_GetDisplayedRPName : il ne consulte pas la
        -- liste de connaissances et rend le nom a tout le monde.
        local name
        if ply == lp then
            -- On se reconnait toujours soi-meme.
            name = ply:GetNWString("CharacterName", ply:Nick())
        elseif KL_DisplayName then
            name = KL_DisplayName(lp, ply)
            if name == "" or name == "???" then name = NOM_INCONNU end
        else
            -- Repli si la liste de connaissances n'est pas chargee : on retombe
            -- sur le nom du personnage, jamais sur le pseudo Steam.
            name = ply:GetNWString("CharacterName", "")
        end
        if name == "" then name = NOM_INCONNU end

        buckets[faction] = buckets[faction] or {}
        table.insert(buckets[faction], {
            ply    = ply,
            name   = name,
            kills  = ply:Frags(),
            deaths = ply:Deaths(),
            ping   = ply:IsBot() and -1 or ply:Ping(),
            sid    = ply:SteamID() or "",
            sid64  = ply:SteamID64() or "",
        })
    end

    local sections = {}
    local claimed = {}
    for _, def in ipairs(SECTIONS_DEF) do claimed[def.key] = true end

    for _, def in ipairs(SECTIONS_DEF) do
        local players = buckets[def.key]

        -- La section "" (Autres) ramasse aussi les factions inconnues.
        if def.key == "" then
            players = players or {}
            for faction, list in pairs(buckets) do
                if not claimed[faction] then
                    for _, p in ipairs(list) do table.insert(players, p) end
                end
            end
        end

        if players and #players > 0 then
            table.sort(players, function(a, b) return a.name:lower() < b.name:lower() end)
            -- Effectif converti ICI et pas dans le Paint : le rendu ne doit
            -- allouer aucune chaine par frame (OPTIMISATION.md).
            table.insert(sections, { def = def, players = players, nb = tostring(#players) })
        end
    end

    Snapshot.sections = sections
    Snapshot.staff    = staff
    Snapshot.total    = total
    Snapshot.rangS    = rangS
end

-- ── L'Escarmouche : le meme TAB, rempli avec la partie ─────────────────────
-- 18/12/2026, Slayn : « garder le menu qu'il y avait de base, sauf que tu le retravailles pour qu'on puisse voir
-- qui a quelle carte ». Pendant le combat, pour un participant, le cadre, les personnages, les lignes et le pied
-- restent ceux du TAB ; seules les colonnes changent : les deux camps cote a cote, et par joueur son niveau,
-- elim / aides / morts et ses cartes. Les donnees viennent d'ark_battle (ARK_TAB_JEU, cl_tab.lua).
--
-- Tout ce que le Paint lit est prepare ici, a 1 Hz : chaines, couleurs, noms rognes. Le Paint ne cree rien.
local DJ = {
    sideL = 52, sideR = 56, colGap = 20,          -- la zone des deux colonnes dans le cadre
    titreY = 46, subY = 82, tempsY = 62, objY = 100, labelY = 118, lignesY = 136,
    rowH = 36, gap = 5,
    -- 18/12 20:5x, Slayn : les noms etaient rognes (« Saydan Uchiha .. ») : colonne plus large, police un cran dessous
    nomX = 55, nomMax = 156, nivX = 226, statsX = 286, cartesX = 336, cartesFin = 498,
    carte = 25, pasCarte = 27,                    -- six cases de cartes ; au-dela, la 6e dit « +N »
    -- le panneau « MES CARTES », a droite du cadre (ou dessous si l'ecran est trop etroit), et la fiche au survol
    mesGap = 16, mesW = 330, mesPad = 30, mesTop = 30, vignette = 58, vignGap = 8,
    ficheW = 300, fichePad = 14, ficheImg = 48, ficheLigne = 19,
}
local COL_INK_PALE = Color(43, 43, 43, 110)       -- un joueur parti : son nom passe au gris
local COL_TXT_OBJ  = Color(239, 233, 218, 170)

local Jeu = { on = false, camps = {}, temps = "", reste = -1, obj = "", mes = nil }
local Survol = nil          -- la carte (ou la bulle) sous la souris, choisie dans le Paint, dessinee en dernier
local SurvolPan = false     -- vrai : la carte survolee est dans « MES CARTES », la fiche reste dans ce panneau
-- les deux cadres du moment (TAB, panneau), poses par PaintBoard : la fiche ne sort jamais du sien
local Cadre = { x = 0, y = 0, w = 0, h = 0 }
local CadrePan = { x = 0, y = 0, w = 0, h = 0 }

-- Coupe une phrase en lignes de `max` px dans `font` (au rafraichissement, jamais dans le Paint).
local function Envelopper(txt, font, max)
    surface.SetFont(font)
    -- « 100 % » ou « Touche : » ne se coupent jamais avant le signe : espace insecable (sinon « %. » seul en bas)
    txt = string.gsub(txt or "", " ([%%:;!%?])", "\194\160%1")
    local l, ligne = {}, ""
    for mot in string.gmatch(txt or "", "[^ ]+") do
        local essai = ligne == "" and mot or (ligne .. " " .. mot)
        if ligne ~= "" and surface.GetTextSize(essai) > max then
            l[#l + 1] = ligne
            ligne = mot
        else
            ligne = essai
        end
    end
    if ligne ~= "" then l[#l + 1] = ligne end
    return l
end

-- Les fiches des cartes, refaites a chaque rafraichissement (les valeurs du panel peuvent bouger) : une par carte.
local Fiches = {}
local function Fiche(num)
    local f = Fiches[num]
    if f then return f end
    f = ARK_TAB_JEU.Fiche and ARK_TAB_JEU.Fiche(num)
    if not f then return nil end
    f.rareteTxt = f.rarete or ""       -- deja en capitales accentuees (BN.Majuscules) : DrawSpaced couperait un « É »
    -- JANSINA n'a pas de « œ » : « Cœur de verre » sortait en « Cœ ur ». Au pinceau, on l'ecrit « oe ».
    f.nomPinceau = string.gsub(string.gsub(f.nom or "", "\197\147", "oe"), "\197\146", "Oe")
    f.lignes = Envelopper(f.phrase, "ArkTab_Fiche", px(DJ.ficheW) - px(22) - px(DJ.fichePad))
    Fiches[num] = f
    return f
end

-- « MES CARTES » : mes cartes (vignettes + fiche) et mon releve, prepares ici, jamais dans le Paint.
local function BuildMes(T)
    if not (T.MesCartes and T.MesStats) then Jeu.mes = nil return end
    local cartes, mesFois = {}, {}
    for i, e in ipairs(T.MesCartes()) do
        cartes[i] = { num = e.num, fiche = Fiche(e.num), fois = e.fois, foisTxt = e.fois > 1 and ("×" .. e.fois) or nil }
        mesFois[e.num] = e.fois
    end
    local st = T.MesStats()
    local pied1, pied2
    if T.Pied then pied1, pied2 = T.Pied() end
    Jeu.mes = {
        pied1 = pied1 or "", pied2 = pied2 or "",
        cartes = cartes, fois = mesFois, nb = tostring(#cartes), stats = st.stats,
        niv = "Niveau " .. st.niv, xp = st.xp .. " / " .. st.cout .. " XP", frac = math.Clamp(st.xp / st.cout, 0, 1),
    }
end

-- Rogne un nom a `max` px dans `font`, a la lettre UTF-8 pres (jamais au milieu d'un accent).
local function Rogner(txt, font, max)
    surface.SetFont(font)
    if surface.GetTextSize(txt) <= max then return txt end
    local s = txt
    while #s > 1 do
        s = string.gsub(s, "[%z\1-\127\194-\244][\128-\191]*$", "")
        if surface.GetTextSize(s .. "..") <= max then return s .. ".." end
    end
    return s
end

-- Le nom d'un joueur en entier : la police des noms d'un cran dessous, puis encore un, et rogne seulement au-dela.
local function NomJeu(nom, max)
    surface.SetFont("ArkTab_NomJeu")
    if surface.GetTextSize(nom) <= max then return nom, "ArkTab_NomJeu" end
    return Rogner(nom, "ArkTab_NomJeuP", max), "ArkTab_NomJeuP"
end

local function BuildJeu()
    local T = ARK_TAB_JEU
    T.Demander()
    local obj = T.Objectif()
    Jeu.obj = obj > 0 and ("objectif " .. obj .. " points") or ""

    Fiches = {}
    BuildMes(T)
    local mesFois = Jeu.mes and Jeu.mes.fois or {}
    local camps = T.Camps()
    local fit = math.floor((DJ.cartesFin - DJ.cartesX + (DJ.pasCarte - DJ.carte)) / DJ.pasCarte)
    for v = 1, 2 do
        local c = camps[v] or { nom = "", score = 0, joueurs = {} }
        local lignes = {}
        for i, j in ipairs(c.joueurs or {}) do
            local nb = #j.cartes
            local montre = nb > fit and fit - 1 or nb
            local cartes = {}
            for k = 1, montre do
                local nom, col = T.Carte(j.cartes[k])
                -- « ×N » : je ne connais le nombre d'exemplaires que pour mes cartes (le tableau n'en dit rien)
                local fois = j.moi and mesFois[j.cartes[k]] or 1
                cartes[k] = { num = j.cartes[k], nom = nom or "?", col = col or COL_GREY, fiche = Fiche(j.cartes[k]),
                    foisTxt = fois > 1 and ("×" .. fois) or nil }
            end
            local plus
            if nb > montre then
                local reste = {}
                for k = montre + 1, nb do reste[#reste + 1] = T.Carte(j.cartes[k]) or "?" end
                plus = { txt = "+" .. (nb - montre), nom = table.concat(reste, ", "), col = COL_GREY }
            end
            local nomTxt, nomPol = NomJeu(j.nom or NOM_INCONNU, px(DJ.nomMax) - (j.moi and px(6) or 0))
            lignes[i] = {
                nom = nomTxt, police = nomPol,
                niv = tostring(j.niv or 1),
                stats = (j.elims or 0) .. " - " .. (j.aides or 0) .. " - " .. (j.morts or 0),
                bulleStats = { nom = (j.elims or 0) .. " élim. · " .. (j.aides or 0) .. " aides · " .. (j.morts or 0) .. " morts" },
                la = j.la ~= false, moi = j.moi == true,
                cartes = cartes, plus = plus,
            }
        end
        Jeu.camps[v] = { titre = c.nom or "", score = tostring(c.score or 0), mien = c.mien, def = SECTIONS_DEF[v], lignes = lignes }
    end
    Jeu.on = true
end

-- Hors combat, rien de tout ca : le TAB reste celui des villages.
local function Rafraichir()
    BuildSnapshot()
    if ARK_TAB_JEU and ARK_TAB_JEU.Actif and ARK_TAB_JEU.Actif() then
        BuildJeu()
    elseif Jeu.on then
        Jeu.on, Jeu.camps = false, {}
    end
end

-- ── Actions staff (console SAM : la validation reste 100% serveur) ─────────
-- Cible = SteamID brut, comme le menu contextuel du projet (cl_context.lua).
local STAFF_ACTIONS = {
    { label = "Goto",     cmd = "goto" },
    { label = "Bring",    cmd = "bring" },
    { label = "Freeze",   cmd = "freeze" },
    { label = "Spectate", cmd = "spectate" },
}

-- ── Etat d'affichage ───────────────────────────────────────────────────────
local Board = nil          -- le panel plein ecran
local ScrollOffset = 0
local Expanded = nil       -- SteamID64 de la ligne depliee
local ExpandFrac = 0       -- animation 0 → 1 (0.22 s, comme le CSS)
local HitRows = {}         -- rects cliquables recalcules a chaque Paint
-- (19/12/2026) Les lignes cliquables sont des tables REUTILISEES d'une image a l'autre : seules les NbHitRows premieres
-- comptent. Avant, une table neuve par ligne visible et par image tant que le TAB etait ouvert.
local NbHitRows = 0
local HitButtons = {}
local ThumbRect = nil
local DragThumb = nil

local function ExpandedHeight()
    return math.Round((px(D.staffH) + px(D.gap)) * ExpandFrac)
end

-- Hauteur totale du contenu de la liste (pour le clamp du scroll).
local function ContentHeight()
    local h = 0
    local headH = px(D.headPadTop) + px(D.facNameSize) + px(D.headPadBottom)
    for _, sec in ipairs(Snapshot.sections) do
        h = h + headH + px(6)
        for _, p in ipairs(sec.players) do
            h = h + px(D.rowH) + px(D.gap)
            if Expanded and p.sid64 == Expanded then
                h = h + ExpandedHeight()
            end
        end
    end
    return h
end

-- ── Paint : une seule passe, aucune allocation par frame ───────────────────
-- La liste des villages (le TAB de toujours) ; le cadre, la barre de defilement, le pied et le perso sont dans
-- PaintBoard, communs avec la partie.
local function PaintVillages(self, x0, y0, pw, ph, listX, listW, listY, listH)
    local contentH = ContentHeight()
    local maxScroll = math.max(0, contentH - listH)
    ScrollOffset = math.Clamp(ScrollOffset, 0, maxScroll)

    render.SetScissorRect(x0, listY, x0 + pw, listY + listH, true)

    local cx, cy = self:CursorPos()
    local y = listY - ScrollOffset
    local headH = px(D.headPadTop) + px(D.facNameSize) + px(D.headPadBottom)

    for _, sec in ipairs(Snapshot.sections) do
        local def = sec.def

        -- ── Entete de section ──────────────────────────────────────────────
        local hy = y + px(D.headPadTop)
        if y + headH > listY and y < listY + listH then
            local yNom = hy - px(6)
            DrawSimple(def.label, "ArkTab_FacName", listX + px(D.rowPad), yNom, COL_TXT)

            -- Effectif du village, colle au nom. Le libellé « Joueurs » juste
            -- en dessous sert de legende : on n'ecrit donc que le nombre, sinon
            -- le mot apparaitrait deux fois a vingt pixels d'ecart.
            surface.SetFont("ArkTab_FacName")
            local wNom, hNom = surface.GetTextSize(def.label)
            surface.SetFont("ArkTab_Sub")
            local _, hNb = surface.GetTextSize("0")
            DrawSimple(sec.nb or "", "ArkTab_Sub",
                listX + px(D.rowPad) + wNom + px(12), yNom + (hNom - hNb) / 2, COL_TXT_DIM)

            DrawSpaced("Joueurs", "ArkTab_Sub", listX + px(D.rowPad) + px(2), hy + px(D.facNameSize) - px(8), COL_TXT_DIM, px(5))

            local labelY = hy + px(D.facNameSize) - px(D.colLabelSize) - px(4)
            surface.SetFont("ArkTab_Label")
            DrawSpaced("Elimination / Mort", "ArkTab_Label", listX + listW / 2 - px(90), labelY, COL_TXT_DIM, px(4))
            DrawSpaced("Connexion", "ArkTab_Label", listX + listW - px(D.rowPad), labelY, COL_TXT_DIM, px(4), true)
        end
        y = y + headH + px(6)

        -- ── Lignes joueurs ─────────────────────────────────────────────────
        for _, p in ipairs(sec.players) do
            local rowH = px(D.rowH)

            if y + rowH > listY and y < listY + listH then
                local hovered = cx >= listX and cx <= listX + listW and cy >= y and cy < y + rowH
                    and cy >= listY and cy <= listY + listH

                surface.SetDrawColor(255, 255, 255, hovered and 255 or 235)
                surface.SetMaterial(MATS_PARESSEUX.MAT_ROW)
                surface.DrawTexturedRect(listX, y, listW, rowH)

                -- barre couleur du village
                local sc = def.color
                surface.SetDrawColor(sc.r, sc.g, sc.b, 255)
                surface.SetMaterial(MATS_PARESSEUX.MAT_SIDEBAR)
                surface.DrawTexturedRect(listX + px(D.sidebarX), y + math.Round(px(3.5)), px(D.sidebarW), rowH - px(7))

                -- gauche : logo village (ratio natif) + nom
                local tx = listX + px(D.rowPad)
                if def.icon then
                    local iw, ih = px(def.iconW), px(def.iconH)
                    surface.SetDrawColor(COL_INK_SOFT.r, COL_INK_SOFT.g, COL_INK_SOFT.b, COL_INK_SOFT.a)
                    surface.SetMaterial(def.icon)
                    surface.DrawTexturedRect(tx, y + (rowH - ih) / 2, iw, ih)
                    tx = tx + iw + px(D.innerGap)
                end
                DrawSimple(p.name, "ArkTab_Name", tx, y + rowH / 2, COL_INK, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

                -- centre : score "K - D"
                local kdText = p.kills .. " - " .. p.deaths
                surface.SetFont("ArkTab_KD")
                local kdw = surface.GetTextSize(kdText)
                local kdIcon = px(D.kdIcon)
                local kdTotal = kdIcon + px(D.innerGap) + kdw
                local kdx = listX + (listW - kdTotal) / 2
                surface.SetDrawColor(COL_INK_SOFT.r, COL_INK_SOFT.g, COL_INK_SOFT.b, COL_INK_SOFT.a)
                surface.SetMaterial(MATS_PARESSEUX.MAT_SCORE)
                surface.DrawTexturedRect(kdx, y + (rowH - kdIcon) / 2, kdIcon, kdIcon)
                DrawSimple(kdText, "ArkTab_KD", kdx + kdIcon + px(D.innerGap), y + rowH / 2, COL_INK, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

                -- droite : ping (texte encre) + globe colore (vert doux < 65 ms, rouge au-dela)
                local connIcon = px(D.connIcon)
                local icx = listX + listW - px(D.rowPad) - connIcon
                local iconCol = COL_INK_SOFT
                if p.ping >= 0 then
                    iconCol = (p.ping < PING_GOOD) and COL_PING_OK or COL_RED
                end
                surface.SetDrawColor(iconCol.r, iconCol.g, iconCol.b, iconCol.a or 255)
                surface.SetMaterial(MATS_PARESSEUX.MAT_CONN)
                surface.DrawTexturedRect(icx, y + (rowH - connIcon) / 2, connIcon, connIcon)
                if p.ping >= 0 then
                    DrawSimple(p.ping .. "ms", "ArkTab_Conn", icx - px(D.innerGap), y + rowH / 2,
                        COL_INK, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                end

                NbHitRows = NbHitRows + 1
                local r = HitRows[NbHitRows]
                if not r then r = {} HitRows[NbHitRows] = r end
                r.x, r.y, r.w, r.h, r.sid64 = listX, y, listW, rowH, p.sid64
            end
            y = y + rowH + px(D.gap)

            -- ── Barre d'actions depliee ────────────────────────────────────
            if Expanded and p.sid64 == Expanded and ExpandFrac > 0.02 then
                local eh = math.Round(px(D.staffH) * ExpandFrac)

                if y - px(D.gap) + eh > listY and y < listY + listH then
                    local by = y - px(D.gap) - px(2)
                    surface.SetDrawColor(255, 255, 255, math.Round(255 * ExpandFrac))
                    surface.SetMaterial(MATS_PARESSEUX.MAT_ROW_STAFF)
                    surface.DrawTexturedRect(listX, by, listW, eh)

                    if ExpandFrac > 0.6 then
                        local a = math.Round(255 * ExpandFrac)

                        -- boutons centres (staff uniquement)
                        if LocalIsStaff() and IsValid(p.ply) then
                            surface.SetFont("ArkTab_Btn")
                            local total = 0
                            for _, act in ipairs(STAFF_ACTIONS) do
                                total = total + surface.GetTextSize(act.label) + px(D.staffGap)
                            end
                            total = total - px(D.staffGap)
                            local bx = listX + (listW - total) / 2
                            for _, act in ipairs(STAFF_ACTIONS) do
                                local tw, th = surface.GetTextSize(act.label)
                                local hov = cx >= bx and cx <= bx + tw and cy >= by and cy <= by + eh
                                DrawSimple(act.label, "ArkTab_Btn", bx, by + eh / 2 - th / 2,
                                    Color(COL_INK.r, COL_INK.g, COL_INK.b, hov and a or math.Round(a * 0.5)))
                                table.insert(HitButtons, { x = bx, y = by, w = tw, h = eh, cmd = act.cmd, sid = p.sid })
                                bx = bx + tw + px(D.staffGap)
                            end
                        end

                        -- "i" a droite : copie du SteamID (tout le monde)
                        surface.SetFont("ArkTab_Info")
                        local iw, ih = surface.GetTextSize("i")
                        local ix = listX + listW - px(D.infoRight) - iw
                        local hovI = cx >= ix - px(6) and cx <= ix + iw + px(6) and cy >= by and cy <= by + eh
                        DrawSimple("i", "ArkTab_Info", ix, by + eh / 2 - ih / 2,
                            Color(COL_INK.r, COL_INK.g, COL_INK.b, hovI and a or math.Round(a * 0.5)))
                        table.insert(HitButtons, { x = ix - px(6), y = by, w = iw + px(12), h = eh, info = true, sid = p.sid, sid64 = p.sid64 })
                    end
                end
                y = y + ExpandedHeight()
            end
        end
    end

    render.SetScissorRect(0, 0, 0, 0, false)
    return contentH, maxScroll
end

-- Texte espace centre sur x (meme dessin que DrawSpaced).
local function DrawSpacedCentre(text, font, x, y, col, spacing)
    surface.SetFont(font)
    text = string.upper(text)
    local total = 0
    for i = 1, #text do
        total = total + surface.GetTextSize(string.sub(text, i, i)) + spacing
    end
    DrawSpaced(text, font, x - (total - spacing) / 2, y, col, spacing)
end

-- Une ligne de joueur de la partie : la meme famille que les lignes des villages (parchemin, lisere, symbole,
-- nom a l'encre), puis niveau, elim - aides - morts, et les cartes. Le survol choisit la bulle a montrer.
local function LigneJeu(l, def, x, y, w, cx, cy)
    local rowH = px(DJ.rowH)
    local hov = cy >= y and cy < y + rowH and cx >= x and cx <= x + w

    -- ma ligne garde le parchemin clair ; les autres sont a peine plus ternes, un absent est pale
    local t = l.moi and 255 or 226
    surface.SetDrawColor(t, t, t, not l.la and 120 or ((hov or l.moi) and 255 or 235))
    surface.SetMaterial(MATS_PARESSEUX.MAT_ROW)
    surface.DrawTexturedRect(x, y, w, rowH)

    local sc = def.color
    surface.SetDrawColor(sc.r, sc.g, sc.b, l.la and 255 or 110)
    surface.SetMaterial(MATS_PARESSEUX.MAT_SIDEBAR)
    if l.moi then   -- ma ligne : le lisere double d'epaisseur
        surface.DrawTexturedRect(x + px(D.sidebarX), y + math.Round(px(3.5)), px(D.sidebarW) * 2, rowH - px(7))
    else
        surface.DrawTexturedRect(x + px(D.sidebarX), y + math.Round(px(3.5)), px(D.sidebarW), rowH - px(7))
    end

    local ink = l.la and COL_INK or COL_INK_PALE
    local my = y + rowH / 2
    if def.icon then
        local iw, ih = px(def.iconW), px(def.iconH)
        surface.SetDrawColor(COL_INK_SOFT.r, COL_INK_SOFT.g, COL_INK_SOFT.b, l.la and COL_INK_SOFT.a or 80)
        surface.SetMaterial(def.icon)
        surface.DrawTexturedRect(x + px(D.rowPad) + (l.moi and px(6) or 0), y + (rowH - ih) / 2, iw, ih)
    end
    DrawSimple(l.nom, l.police, x + px(DJ.nomX) + (l.moi and px(6) or 0), my, ink, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    DrawSimple(l.niv, "ArkTab_Conn", x + px(DJ.nivX), my, l.la and COL_INK_SOFT or COL_INK_PALE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    DrawSimple(l.stats, "ArkTab_KD", x + px(DJ.statsX), my, ink, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    if hov and cx > x + px(DJ.statsX) - px(44) and cx < x + px(DJ.statsX) + px(44) then Survol = l.bulleStats end

    local tc = px(DJ.carte)
    local ky = y + math.floor((rowH - tc) / 2)
    local kx = x + px(DJ.cartesX)
    for k = 1, #l.cartes do
        local c = l.cartes[k]
        ARK_TAB_JEU.DessinerCarte(c.num, kx, ky, tc)
        if hov and cx >= kx and cx < kx + tc then Survol = c end
        kx = kx + px(DJ.pasCarte)
    end
    if l.plus then
        DrawSimple(l.plus.txt, "ArkTab_Conn", kx + tc / 2, my, ink, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        if hov and cx >= kx and cx < kx + tc then Survol = l.plus end
    end
    if not l.la then   -- un absent : ses cartes passent sous un voile de parchemin
        surface.SetDrawColor(205, 199, 186, 150)
        surface.DrawRect(x + px(DJ.cartesX), ky, kx - x - px(DJ.cartesX), tc)
    end
end

-- La partie dans le cadre : en-tete (score de chaque camp, temps, objectif), puis les deux colonnes de joueurs.
local function PaintJeu(self, x0, y0, pw, listY, listH)
    local cx, cy = self:CursorPos()
    Survol, SurvolPan = nil, false
    local zx = x0 + px(DJ.sideL)
    local zw = pw - px(DJ.sideL) - px(DJ.sideR)
    local colW = math.floor((zw - px(DJ.colGap)) / 2)

    -- le temps : la chaine n'est refaite que quand la seconde change
    local r = ARK_TAB_JEU.Reste()
    if r ~= Jeu.reste then
        Jeu.reste = r
        Jeu.temps = string.format("%02d:%02d", math.floor(r / 60), r % 60)
    end
    local mid = x0 + pw / 2
    DrawSimple(Jeu.temps, "ArkTab_FacName", mid, y0 + px(DJ.tempsY), COL_TXT, TEXT_ALIGN_CENTER)
    DrawSimple(Jeu.obj, "ArkTab_Conn", mid, y0 + px(DJ.objY), COL_TXT_OBJ, TEXT_ALIGN_CENTER)

    local ly = y0 + px(DJ.labelY)
    for v = 1, 2 do
        local camp = Jeu.camps[v]
        if camp then
            local colX = zx + (v - 1) * (colW + px(DJ.colGap))
            -- KONOHA 12 a gauche, 9 KIRI a droite : en miroir, comme un tableau de score
            surface.SetFont("ArkTab_FacName")
            local wT = surface.GetTextSize(camp.titre)
            local ty = y0 + px(DJ.titreY)
            if v == 1 then
                local tx = colX + px(D.rowPad)
                DrawSimple(camp.titre, "ArkTab_FacName", tx, ty, COL_TXT)
                DrawSimple(camp.score, "ArkTab_FacName", tx + wT + px(16), ty, COL_TXT)
                DrawSpaced(camp.mien and "Points / ton camp" or "Points", "ArkTab_Sub", tx + px(2), y0 + px(DJ.subY), COL_TXT_DIM, px(5))
            else
                local tx = colX + colW - px(D.rowPad)
                DrawSimple(camp.titre, "ArkTab_FacName", tx, ty, COL_TXT, TEXT_ALIGN_RIGHT)
                DrawSimple(camp.score, "ArkTab_FacName", tx - wT - px(16), ty, COL_TXT, TEXT_ALIGN_RIGHT)
                DrawSpaced(camp.mien and "Ton camp / points" or "Points", "ArkTab_Sub", tx - px(2), y0 + px(DJ.subY), COL_TXT_DIM, px(5), true)
            end
            DrawSpacedCentre("Niv", "ArkTab_Label", colX + px(DJ.nivX), ly, COL_TXT_DIM, px(2))
            DrawSpacedCentre("E / A / M", "ArkTab_Label", colX + px(DJ.statsX), ly, COL_TXT_DIM, px(2))
            DrawSpaced("Cartes", "ArkTab_Label", colX + px(DJ.cartesX), ly, COL_TXT_DIM, px(4))
        end
    end

    -- les lignes : seules elles defilent, l'en-tete reste
    local rowsY = y0 + px(DJ.lignesY)
    local visH = listY + listH - rowsY
    local pas = px(DJ.rowH) + px(DJ.gap)
    local n1 = Jeu.camps[1] and #Jeu.camps[1].lignes or 0
    local n2 = Jeu.camps[2] and #Jeu.camps[2].lignes or 0
    local n = math.max(n1, n2)
    local contentH = n > 0 and n * pas - px(DJ.gap) or 0
    local maxScroll = math.max(0, contentH - visH)
    ScrollOffset = math.Clamp(ScrollOffset, 0, maxScroll)

    if cy < rowsY or cy > rowsY + visH then cy = -1 end   -- souris hors de la liste : aucun survol
    render.SetScissorRect(x0, rowsY, x0 + pw, rowsY + visH, true)
    for v = 1, 2 do
        local camp = Jeu.camps[v]
        if camp then
            local colX = zx + (v - 1) * (colW + px(DJ.colGap))
            local y = rowsY - ScrollOffset
            for i = 1, #camp.lignes do
                if y + pas > rowsY and y < rowsY + visH then
                    LigneJeu(camp.lignes[i], camp.def, colX, y, colW, cx, cy)
                end
                y = y + pas
            end
        end
    end
    render.SetScissorRect(0, 0, 0, 0, false)
    return contentH, maxScroll, visH, rowsY
end

-- Un materiau du TAB pose en neuf morceaux : les bords gardent leur taille (le pinceau ne s'ecrase pas), le milieu
-- s'etire. `ex`, `ey` : la part de l'image prise par un bord ; `bx`, `by` : sa taille a l'ecran.
local function Neuf(mat, x, y, w, h, ex, ey, bx, by)
    bx, by = math.min(bx, math.floor(w / 2)), math.min(by, math.floor(h / 2))
    surface.SetMaterial(mat)
    local xs1, xs2, ys1, ys2 = x + bx, x + w - bx, y + by, y + h - by
    local u1, u2, v1, v2 = ex, 1 - ex, ey, 1 - ey
    surface.DrawTexturedRectUV(x, y, bx, by, 0, 0, u1, v1)
    surface.DrawTexturedRectUV(xs1, y, xs2 - xs1, by, u1, 0, u2, v1)
    surface.DrawTexturedRectUV(xs2, y, bx, by, u2, 0, 1, v1)
    surface.DrawTexturedRectUV(x, ys1, bx, ys2 - ys1, 0, v1, u1, v2)
    surface.DrawTexturedRectUV(xs1, ys1, xs2 - xs1, ys2 - ys1, u1, v1, u2, v2)
    surface.DrawTexturedRectUV(xs2, ys1, bx, ys2 - ys1, u2, v1, 1, v2)
    surface.DrawTexturedRectUV(x, ys2, bx, by, 0, v2, u1, 1)
    surface.DrawTexturedRectUV(xs1, ys2, xs2 - xs1, by, u1, v2, u2, 1)
    surface.DrawTexturedRectUV(xs2, ys2, bx, by, u2, v2, 1, 1)
end

-- « ×N » en bas a droite d'une vignette : un petit cartouche d'encre, le chiffre en clair.
local function Fois(txt, x, y, t)
    surface.SetFont("ArkTab_Label")
    local tw, th = surface.GetTextSize(txt)
    local bw, bh = tw + px(8), th + px(2)
    surface.SetDrawColor(COL_INK.r, COL_INK.g, COL_INK.b, 225)
    surface.DrawRect(x + t - bw, y + t - bh, bw, bh)
    DrawSimple(txt, "ArkTab_Label", x + t - bw / 2, y + t - bh / 2, COL_TXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

-- La fiche d'une carte au survol : un parchemin comme les lignes, le lisere de sa rarete, son image, son nom au
-- pinceau, sa rarete, puis sa phrase avec les vraies valeurs. Elle reste dans son cadre (TAB ou panneau) et a l'ecran.
local function DessinerFiche(e, cx, cy)
    local f = e.fiche
    local pad, img, lh = px(DJ.fichePad), px(DJ.ficheImg), px(DJ.ficheLigne)
    local fw = px(DJ.ficheW)
    local fh = pad + img + px(8) + (#f.lignes + (f.recharge and 1 or 0) + (f.active and 1 or 0)) * lh
        + (f.active and px(4) or 0) + pad - px(2)
    local z = SurvolPan and CadrePan or Cadre
    local m = px(10)                    -- en retrait du bord au pinceau du cadre
    local zx, zy = math.max(z.x + m, 0), math.max(z.y + m, 0)
    local zr, zb = math.min(z.x + z.w - m, ScrW()), math.min(z.y + z.h - m, ScrH())
    local fx = cx + px(16)
    if fx + fw > zr then fx = cx - px(16) - fw end
    fx = math.max(zx, math.min(fx, zr - fw))
    local fy = cy + px(14)
    if fy + fh > zb then fy = cy - px(10) - fh end
    fy = math.max(zy, math.min(fy, zb - fh))

    surface.SetDrawColor(255, 255, 255, 255)
    Neuf(MATS_PARESSEUX.MAT_ROW, fx, fy, fw, fh, 0.03, 0.3, px(26), px(12))
    local c = f.col
    surface.SetDrawColor(c.r, c.g, c.b, 255)
    surface.SetMaterial(MATS_PARESSEUX.MAT_SIDEBAR)
    surface.DrawTexturedRect(fx + px(D.sidebarX), fy + px(5), px(D.sidebarW), fh - px(10))

    local ix = fx + px(22)
    ARK_TAB_JEU.DessinerCarte(f.num, ix, fy + pad, img)
    local tx = ix + img + px(10)
    DrawSimple(f.nomPinceau, "ArkTab_NomJeuP", tx, fy + pad + px(1), COL_INK)
    if e.foisTxt then
        surface.SetFont("ArkTab_NomJeuP")
        local nw = surface.GetTextSize(f.nomPinceau)
        DrawSimple(e.foisTxt, "ArkTab_Label", tx + nw + px(8), fy + pad + px(3), COL_INK_SOFT)
    end
    DrawSimple(f.rareteTxt, "ArkTab_Label", tx, fy + pad + px(26), COL_INK_SOFT)
    local ly = fy + pad + img + px(8)
    for i = 1, #f.lignes do
        DrawSimple(f.lignes[i], "ArkTab_Fiche", ix, ly + (i - 1) * lh, COL_INK)
    end
    local ry = ly + #f.lignes * lh
    -- carte a touche : « ACTIVE · CLIC MOLETTE » dans un cartouche d'encre, sur sa propre ligne (trop long a cote
    -- de « LEGENDAIRE »), puis la recharge
    if f.active then
        surface.SetFont("ArkTab_Label")
        local aw, ah = surface.GetTextSize(f.active)
        local bw, bh = aw + px(12), ah + px(4)
        surface.SetDrawColor(COL_INK.r, COL_INK.g, COL_INK.b, 235)
        surface.DrawRect(ix, ry + px(2), bw, bh)
        DrawSimple(f.active, "ArkTab_Label", ix + bw / 2, ry + px(2) + bh / 2, COL_TXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        ry = ry + lh + px(4)
    end
    if f.recharge then DrawSimple(f.recharge, "ArkTab_Fiche", ix, ry, COL_INK_SOFT) end
end

-- « MES CARTES » : le meme cadre au pinceau que le TAB, mon releve (niveau, XP, bonus) puis mes cartes en vignettes.
local function PaintMes(m, x, y, w, h, cx, cy)
    surface.SetDrawColor(255, 255, 255, 255)
    Neuf(MATS_PARESSEUX.MAT_BG, x, y, w, h, 0.1, 0.1, px(D.panelW * 0.1), px(D.panelH * 0.1))
    render.SetScissorRect(x, y, x + w, y + h, true)

    local pad = px(DJ.mesPad)
    local ix, iw = x + pad, w - pad * 2
    local iy = y + px(DJ.mesTop)
    local bas = y + h - px(30)
    -- large (ecran etroit, panneau sous le TAB) : le releve a gauche, les cartes a droite
    local cote = w > px(600)
    local rw = cote and px(270) or iw

    DrawSimple("MES CARTES", "ArkTab_FacName", ix, iy, COL_TXT)
    surface.SetFont("ArkTab_FacName")
    local wT, hT = surface.GetTextSize("MES CARTES")
    DrawSimple(m.nb, "ArkTab_Sub", ix + wT + px(12), iy + hT / 2, COL_TXT_DIM, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

    local yy = iy + px(46)
    DrawSimple(m.niv, "ArkTab_KD", ix, yy, COL_TXT)
    DrawSimple(m.xp, "ArkTab_Label", ix + rw, yy + px(4), COL_TXT_DIM, TEXT_ALIGN_RIGHT)
    yy = yy + px(28)
    surface.SetDrawColor(COL_TXT.r, COL_TXT.g, COL_TXT.b, 45)
    surface.DrawRect(ix, yy, rw, px(4))
    surface.SetDrawColor(COL_TXT.r, COL_TXT.g, COL_TXT.b, 230)
    surface.DrawRect(ix, yy, math.floor(rw * m.frac), px(4))
    yy = yy + px(16)

    -- le pied : les deux commandes de la partie (avant sur la page F4), en petit ; couche, sous le niveau
    local pl = px(18)
    local py = cote and yy or (bas - pl * 2)
    DrawSimple(m.pied1, "ArkTab_Small", ix, py, COL_TXT_DIM)
    DrawSimple(m.pied2, "ArkTab_Small", ix, py + pl, COL_TXT_DIM)
    local basG = cote and bas or (py - px(10))

    -- les bonus : sous le niveau en 2 colonnes ; panneau couche (sous le TAB), a cote du niveau en 3 colonnes
    local nc = cote and 3 or 2
    local colW = cote and px(122) or math.floor(rw / 2)
    local bx, by = ix, yy
    if cote then bx, by = ix + rw + px(30), iy + px(6) end
    local st = m.stats
    for i = 1, #st do
        local sx = bx + ((i - 1) % nc) * colW
        local sy = by + math.floor((i - 1) / nc) * px(42)
        DrawSimple(st[i][1], "ArkTab_Label", sx, sy, COL_TXT_DIM)
        DrawSimple(st[i][2], "ArkTab_KD", sx, sy + px(16), COL_TXT)
    end
    yy = yy + math.ceil(#st / 2) * px(42) + px(6)

    local gx, gy, gw = ix, yy, iw
    if cote then
        gx, gy = bx + nc * colW + px(16), iy + px(6)
        gw = ix + iw - gx
        surface.SetDrawColor(COL_TXT.r, COL_TXT.g, COL_TXT.b, 30)
        surface.DrawRect(bx - px(15), iy + px(6), 1, bas - iy - px(6))
        surface.DrawRect(gx - px(15), iy + px(6), 1, bas - iy - px(6))
    else
        surface.SetDrawColor(COL_TXT.r, COL_TXT.g, COL_TXT.b, 30)
        surface.DrawRect(ix, yy, iw, 1)
        gy = yy + px(14)
    end

    local cartes = m.cartes
    if #cartes == 0 then
        DrawSimple("Monte d'un niveau pour ta première carte.", "ArkTab_Label", gx, gy, COL_TXT_DIM)
    else
        local t, g = px(DJ.vignette), px(DJ.vignGap)
        local cols = math.max(1, math.floor((gw + g) / (t + g)))
        local rangs = math.max(1, math.floor((basG - gy + g) / (t + g)))
        local place = cols * rangs
        local montre = #cartes > place and place - 1 or #cartes
        for i = 1, montre do
            local e = cartes[i]
            local vx = gx + ((i - 1) % cols) * (t + g)
            local vy = gy + math.floor((i - 1) / cols) * (t + g)
            ARK_TAB_JEU.DessinerCarte(e.num, vx, vy, t)
            if e.foisTxt then Fois(e.foisTxt, vx, vy, t) end
            if e.fiche and cx >= vx and cx < vx + t and cy >= vy and cy < vy + t then Survol, SurvolPan = e, true end
        end
        if montre < #cartes then
            local vx = gx + (montre % cols) * (t + g)
            local vy = gy + math.floor(montre / cols) * (t + g)
            local n = #cartes - montre
            if m.plusN ~= n then m.plusN, m.plusTxt = n, "+" .. n end   -- la chaine n'est refaite que si le compte change
            DrawSimple(m.plusTxt, "ArkTab_KD", vx + t / 2, vy + t / 2, COL_TXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end
    render.SetScissorRect(0, 0, 0, 0, false)
end

-- La bulle du survol (nom d'une carte, ou le detail elim / aides / morts) : un bout de parchemin, comme les lignes.
local function DessinerBulle(self)
    local b = Survol
    if not b then return end
    local cx, cy = self:CursorPos()
    if b.fiche then return DessinerFiche(b, cx, cy) end
    surface.SetFont("ArkTab_Conn")
    local tw, th = surface.GetTextSize(b.nom)
    local pad = px(14)
    local lis = b.col and px(12) or 0
    local bw, bh = tw + pad * 2 + lis, th + px(14)
    local bx = math.min(cx + px(14), ScrW() - bw - px(4))
    local by = math.max(px(4), cy - bh - px(8))
    surface.SetDrawColor(255, 255, 255, 255)
    surface.SetMaterial(MATS_PARESSEUX.MAT_ROW)
    surface.DrawTexturedRect(bx, by, bw, bh)
    if b.col then   -- le lisere prend la couleur de la rarete
        surface.SetDrawColor(b.col.r, b.col.g, b.col.b, 255)
        surface.SetMaterial(MATS_PARESSEUX.MAT_SIDEBAR)
        surface.DrawTexturedRect(bx + px(6), by + px(4), px(D.sidebarW), bh - px(8))
    end
    DrawSimple(b.nom, "ArkTab_Conn", bx + pad + lis, by + bh / 2, COL_INK, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local function PaintBoard(self, w, h)
    local pw, ph = px(D.panelW), px(D.panelH)
    local x0 = math.Round((w - pw) / 2)
    local y0 = math.Round((h - ph) / 2 + px(40))   -- descend un peu : le perso depasse en haut

    -- en partie, « MES CARTES » a droite du cadre : le tout se recentre ; trop etroit, le panneau passe dessous
    local mes = Jeu.on and Jeu.mes
    if mes then
        local gap, mw = px(DJ.mesGap), px(DJ.mesW)
        if w >= pw + gap + mw + px(24) then
            x0 = math.Round((w - pw - gap - mw) / 2)
            CadrePan.x, CadrePan.y, CadrePan.w, CadrePan.h = x0 + pw + gap, y0, mw, ph
        else
            y0 = math.min(y0, px(118))
            CadrePan.x, CadrePan.y, CadrePan.w = x0, y0 + ph + px(10), pw
            CadrePan.h = math.max(px(120), h - CadrePan.y - px(8))
        end
    end
    Cadre.x, Cadre.y, Cadre.w, Cadre.h = x0, y0, pw, ph

    NbHitRows, HitButtons = 0, {}

    -- ── Fond du panneau ────────────────────────────────────────────────────
    surface.SetDrawColor(255, 255, 255, 255)
    surface.SetMaterial(MATS_PARESSEUX.MAT_BG)
    surface.DrawTexturedRect(x0, y0, pw, ph)

    -- ── Zone liste (clip) ──────────────────────────────────────────────────
    local listX = x0 + px(D.padSide) + px(D.listPad)
    local listW = pw - 2 * (px(D.padSide) + px(D.listPad))
    local listY = y0 + px(D.padTop)
    local listH = ph - px(D.padTop) - px(D.padBottom) - px(D.statsH)

    local contentH, maxScroll, visH, rowsY   -- rowsY : la partie fait defiler ses lignes sous un en-tete fixe
    if Jeu.on then
        contentH, maxScroll, visH, rowsY = PaintJeu(self, x0, y0, pw, listY, listH)
    else
        contentH, maxScroll = PaintVillages(self, x0, y0, pw, ph, listX, listW, listY, listH)
        visH = listH
    end

    -- ── Scrollbar ──────────────────────────────────────────────────────────
    ThumbRect = nil
    if maxScroll > 0 then
        local sbX = x0 + pw - px(D.scrollRight) - px(D.scrollW)
        local sbY = rowsY or y0 + px(D.scrollTop)
        local sbH = rowsY and visH or px(D.scrollH)

        surface.SetDrawColor(255, 255, 255, 70)
        surface.SetMaterial(MATS_PARESSEUX.MAT_SCROLL_B)
        surface.DrawTexturedRect(sbX, sbY, px(11), sbH)

        local thumbH = math.max(px(40), math.Round(sbH * visH / contentH))
        local thumbY = sbY + math.Round((sbH - thumbH) * (ScrollOffset / maxScroll))
        surface.SetDrawColor(255, 255, 255, 220)
        surface.SetMaterial(MATS_PARESSEUX.MAT_SCROLL_T)
        surface.DrawTexturedRect(sbX, thumbY, px(10), thumbH)

        ThumbRect = { x = sbX - px(4), y = sbY, w = px(18), h = sbH, thumbH = thumbH, trackY = sbY, trackH = sbH, maxScroll = maxScroll }
    end

    -- ── Barre de stats ─────────────────────────────────────────────────────
    local stY = y0 + ph - px(D.padBottom) - px(D.statsH) + px(10)
    local stX = x0 + px(D.padSide) + px(14)
    local stW = pw - 2 * px(D.padSide) - px(28)

    local function DrawStat(num, word, small, x, align, colNum, alpha)
        surface.SetFont("ArkTab_StatNum")
        local nw = surface.GetTextSize(tostring(num))
        surface.SetFont("ArkTab_StatWord")
        local ww = surface.GetTextSize(word)
        local total = nw + px(7) + ww
        local bx = x
        if align == TEXT_ALIGN_CENTER then bx = x - total / 2 end
        if align == TEXT_ALIGN_RIGHT then bx = x - total end

        local cn = Color(colNum.r, colNum.g, colNum.b, alpha)
        DrawSimple(tostring(num), "ArkTab_StatNum", bx, stY, cn)
        DrawSimple(word, "ArkTab_StatWord", bx + nw + px(7), stY - px(2), cn)
        DrawSimple(small, "ArkTab_Small", bx + nw + px(7) + px(1), stY + px(D.statWord) - px(6),
            Color(COL_STAT_SUB.r, COL_STAT_SUB.g, COL_STAT_SUB.b, alpha))
    end

    DrawStat(Snapshot.staff, "Staff",   "en ligne",  stX, TEXT_ALIGN_LEFT,   COL_STAT,     140)
    DrawStat(Snapshot.total, "Joueurs", "connectés", stX + stW / 2, TEXT_ALIGN_CENTER, COL_STAT_MID, 255)
    DrawStat(Snapshot.rangS, "Rang S",  "en ligne",  stX + stW, TEXT_ALIGN_RIGHT,  COL_STAT,     140)

    if mes then
        local cx, cy = self:CursorPos()
        PaintMes(mes, CadrePan.x, CadrePan.y, CadrePan.w, CadrePan.h, cx, cy)
    end

    -- ── Perso flottant + aura, dessines EN DERNIER : au-dessus du tab ──────
    -- (maquette : z-index 3 pour le perso, 2 pour l'aura, 1 pour le panneau).
    -- Le bas de l'image chevauche le bord haut du panneau de 78 px.
    --
    -- Le decalage de flottement passe par une matrice, PAS par la position :
    -- DrawTexturedRect arrondit au pixel entier, et a ~2 px/s l'image sautait
    -- de marche en marche. La translation sous-pixel + filtrage bilineaire
    -- rend le mouvement continu.
    local float = -4.5 * (1 - math.cos(math.pi * (RealTime() % 4) / 2)) * S

    FLOAT_VEC.y = float
    FLOAT_MTX:SetTranslation(FLOAT_VEC)
    cam.PushModelMatrix(FLOAT_MTX, true)

    local auraW, auraH = px(D.auraW), px(D.auraH)
    surface.SetDrawColor(255, 255, 255, 255)
    surface.SetMaterial(MATS_PARESSEUX.MAT_AURA)
    surface.DrawTexturedRect(x0 + (pw - auraW) / 2, y0 + px(D.auraOver) - auraH, auraW, auraH)

    -- L'asset est l'original rechantillonne en 560x373 (ratio 1536:1024 intact).
    local persoW = px(D.persoW)
    local persoH = math.Round(persoW * 1024 / 1536)
    surface.SetMaterial(MATS_PARESSEUX.MAT_PERSO)
    surface.DrawTexturedRect(x0 + (pw - persoW) / 2, y0 + px(D.persoOver) - persoH, persoW, persoH)

    cam.PopModelMatrix()

    if Jeu.on then DessinerBulle(self) end   -- par-dessus tout, perso compris
end

-- ── Animation du depli (0.22 s, comme le CSS) ──────────────────────────────
hook.Add("Think", "ArkTab_ExpandAnim", function()
    if not IsValid(Board) or not Board:IsVisible() then return end
    local target = Expanded and 1 or 0
    if ExpandFrac ~= target then
        ExpandFrac = math.Approach(ExpandFrac, target, FrameTime() / 0.22)
    end
end)

-- ── Panel plein ecran ──────────────────────────────────────────────────────
local function CreateBoard()
    Board = vgui.Create("DPanel")
    Board:SetSize(ScrW(), ScrH())
    Board:SetPos(0, 0)
    Board:SetPaintBackground(false)
    Board.Paint = PaintBoard

    Board.OnMousePressed = function(self, code)
        if code ~= MOUSE_LEFT then return end
        local cx, cy = self:CursorPos()

        -- scrollbar en premier
        if ThumbRect and cx >= ThumbRect.x and cx <= ThumbRect.x + ThumbRect.w
            and cy >= ThumbRect.y and cy <= ThumbRect.y + ThumbRect.h then
            DragThumb = { grabY = cy, startOffset = ScrollOffset }
            self:MouseCapture(true)
            return
        end

        for _, b in ipairs(HitButtons) do
            if cx >= b.x and cx <= b.x + b.w and cy >= b.y and cy <= b.y + b.h then
                if b.info then
                    SetClipboardText(b.sid .. " | " .. b.sid64)
                    notification.AddLegacy("SteamID copié dans le presse-papier.", NOTIFICATION_GENERIC, 3)
                elseif b.cmd then
                    RunConsoleCommand("sam", b.cmd, b.sid)
                end
                return
            end
        end

        for i = 1, NbHitRows do
            local r = HitRows[i]
            if cx >= r.x and cx <= r.x + r.w and cy >= r.y and cy <= r.y + r.h then
                Expanded = (Expanded ~= r.sid64) and r.sid64 or nil
                return
            end
        end
    end

    Board.OnMouseReleased = function(self)
        DragThumb = nil
        self:MouseCapture(false)
    end

    Board.OnCursorMoved = function(self, cx, cy)
        if DragThumb and ThumbRect then
            local range = ThumbRect.trackH - ThumbRect.thumbH
            if range > 0 then
                ScrollOffset = DragThumb.startOffset + (cy - DragThumb.grabY) * (ThumbRect.maxScroll / range)
            end
        end
    end

    Board.OnMouseWheeled = function(self, delta)
        ScrollOffset = ScrollOffset - delta * px(60)
        return true
    end
end

-- ── Ouverture / fermeture (fondu 0.2 s comme la maquette) ──────────────────
local function OpenBoard()
    if not IsValid(Board) then CreateBoard() end
    Rafraichir()

    -- Stoppe un eventuel fondu de fermeture encore en vol : sans ca, son
    -- callback SetVisible(false) escamoterait le tab juste apres reouverture.
    Board:Stop()
    Board:SetSize(ScrW(), ScrH())
    Board:SetVisible(true)
    Board:MakePopup()
    Board:SetKeyboardInputEnabled(false)
    Board:SetAlpha(0)
    Board:AlphaTo(255, 0.2, 0)

    timer.Create("ArkTab_Refresh", 1, 0, Rafraichir)
end

local function CloseBoard()
    if not IsValid(Board) then return end
    timer.Remove("ArkTab_Refresh")
    DragThumb = nil
    Board:AlphaTo(0, 0.15, 0, function()
        if IsValid(Board) then Board:SetVisible(false) end
    end)
    Board:SetMouseInputEnabled(false)
    Board:SetKeyboardInputEnabled(false)
    gui.EnableScreenClicker(false)
end

-- ── Remplacement du scoreboard du gamemode ─────────────────────────────────
hook.Add("Initialize", "ArkTab_KillDefault", function()
    GAMEMODE.ScoreboardShow = nil
    GAMEMODE.ScoreboardHide = nil
end)

hook.Add("InitPostEntity", "ArkTab_KillFAdmin", function()
    hook.Remove("ScoreboardShow", "FAdmin_scoreboard")
    hook.Remove("ScoreboardHide", "FAdmin_scoreboard")
end)

hook.Add("ScoreboardShow", "ArkTab_Show", function()
    OpenBoard()
    return true
end)

hook.Add("ScoreboardHide", "ArkTab_Hide", function()
    CloseBoard()
    return true
end)


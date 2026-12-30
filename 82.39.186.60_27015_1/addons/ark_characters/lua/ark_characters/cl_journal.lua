-- oink.industries
-- lua source: addons/ark_characters/lua/ark_characters/cl_journal.lua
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

-- ═══════════════════════════════════════════════════════════════
--  LE JOURNAL DU SERVEUR — la lecture
-- ═══════════════════════════════════════════════════════════════
--
-- Le jeu se floute et s'assombrit, puis le journal se pose doucement au
-- centre : il monte de quelques pixels en grandissant, une lueur le traverse,
-- une musique l'accompagne. Une barre se remplit pendant le temps de lecture ;
-- ensuite seulement, le bouton fait entrer dans le jeu (ou ENTREE, ESPACE,
-- ECHAP). La molette zoome la ou se trouve la souris.
--
-- IL PASSE EN PREMIER A L'ARRIVEE. Le serveur l'envoie des que le personnage
-- est choisi ; a l'arrivee en jeu, cl_characters_select demande
-- ARK_JournalPrendLaMain() : s'il attend, il prend la place de l'ecran noir,
-- et l'avertissement d'epilepsie passe quand on le referme
-- (ARK_MontrerAvertissementEpilepsie). Il n'attend que les ecrans de
-- selection, de creation ou une cinematique. S'il ne peut pas s'ouvrir (image
-- pas encore livree par le Workshop), l'arrivee reprend son cours : rien
-- n'est note lu, le serveur le remontrera plus tard.
--
-- LA SORTIE NE LACHE RIEN AU JEU. Pendant le fondu de sortie, souris et
-- clavier restent au journal (un second clic ne part pas dans le jeu), et les
-- boutons de frappe sont retires une demi-seconde apres sa disparition.
--
-- LES EDITIONS PRECEDENTES SE FEUILLETTENT : fleches de part et d'autre de la
-- feuille (ou touches GAUCHE / DROITE), la page tourne avec un bruit de papier.
-- Le temps de lecture ne compte que sur l'edition du jour. `!journal` rouvre
-- le journal a tout moment, sans temps de lecture.
--
-- LES EDITIONS DU HUB se telechargent : la page « Gazette » du hub les publie,
-- chaque joueur recoit leur liste et telecharge le palier de son ecran, garde
-- sur disque (data/ark_journal/). Tant qu'il manque, le journal attend.
--
-- LA FEUILLE S'AFFICHE PIXEL POUR PIXEL : au repos, un palier de l'image a la
-- taille exacte de l'ecran, pose sur un pixel entier (voir sh_journal.lua).
--
-- LA MUSIQUE VIT AVEC LE JOURNAL : fondu a l'ouverture, en boucle tant qu'il
-- est la, fondu quand on le referme, arret net s'il disparait autrement. Si
-- BASS ne joue pas chez le joueur, le son du moteur prend le relais.
--
-- Rien n'est alloue par image : couleurs scratch d'ARK_UI, texte du bouton
-- refait une fois par seconde.

local NET_MONTRER, NET_LU, NET_RELIRE = "ARK_Journal_Montrer", "ARK_Journal_Lu", "ARK_Journal_Relire"
local NET_EDITIONS = "ARK_Journal_Editions"

-- Ce qui occupe encore l'ecran juste apres la selection d'un personnage.
local ECRANS = {
    "ARK_CharacterSelectMenu", "ARK_CharacterCreator", "ARK_PersistentBG",
    "ARK_LoadingScreen", "ARK_CharSelectBlackout", "ARK_AnimatorMenu",
    "ARK_PlanningCadre",   -- le planning du village (ark_planning), s'il est ouvert
}

local VOILE, APPARITION, SORTIE = 0.6, 0.9, 0.6
local LUEUR_DEBUT, LUEUR_DUREE = 1.0, 1.1
local ZOOM_MAX = 1.9
local GARDE_CLIC = 0.5        -- apres la fermeture, la souris ne frappe pas
local SECOURS_ARRIVEE = 6     -- s'il n'a pas pu s'ouvrir, l'arrivee reprend

local MAT_LUEUR = Material("vgui/gradient-l")
local MAT_FLOU = Material("pp/blurscreen")

local enAttente          -- edition recue, pas encore ouverte
local cadre              -- le journal a l'ecran
local arrivee = false    -- il a pris la place de l'ecran noir de l'arrivee

local function EaseOut(t)
    if t <= 0 then return 0 end
    if t >= 1 then return 1 end
    local u = 1 - t
    return 1 - u * u * u
end

-- ── L'arrivee : le journal, puis l'avertissement ────────────────────────────

--- Rend la main a l'arrivee : le planning du village s'il attend
--- (ark_planning), sinon l'avertissement d'epilepsie (une fois par session)
--- ou simplement la fin de l'ecran noir.
local function RendreArrivee()
    timer.Remove("ARK_Journal_SecoursArrivee")
    if not arrivee then return end
    arrivee = false
    if _G.ARK_PlanningPrendLaMain and _G.ARK_PlanningPrendLaMain() then return end
    if _G.ARK_MontrerAvertissementEpilepsie then
        _G.ARK_MontrerAvertissementEpilepsie()
    elseif _G.ARK_FadeOutCharSelectBlackout then
        _G.ARK_FadeOutCharSelectBlackout(false)
    end
end

local function EcranLibre()
    if _G.ARK_CINEMA_ACTIVE then return false end
    for i = 1, #ECRANS do
        local nom = ECRANS[i]
        -- l'ecran noir de l'arrivee, il le remplace
        if not (arrivee and nom == "ARK_CharSelectBlackout") and IsValid(_G[nom]) then return false end
    end
    return true
end

-- ── La musique ──────────────────────────────────────────────────────────────

--
-- Lue par BASS (sound.PlayFile), en flux. Chez certains joueurs BASS ne rend
-- rien : peripherique audio qu'il n'arrive pas a ouvrir, canal muet, ou pas de
-- reponse. Le journal passe alors par le son du moteur, qui ne depend pas de
-- BASS. La raison s'ecrit en console, avec la presence du fichier : un fichier
-- ABSENT veut dire que l'item Workshop des sons n'est pas a jour chez lui.

-- la musique s'eteint avec l'image, pas apres elle
local MUSIQUE_ENTREE, MUSIQUE_SORTIE = 1.2, SORTIE
local BASS_DELAI, BASS_MUET = 3, 1.5   -- sans reponse / canal qui ne joue pas
local musique            -- le canal BASS qui accompagne le journal ouvert
local secours            -- ou le son du moteur, quand BASS ne joue pas
local fondus = {}        -- canaux qui s'eteignent : [canal] = { v0, t0 }

local function FondusTic()
    local now = RealTime()
    for ch, f in pairs(fondus) do
        local k = 1 - (now - f.t0) / MUSIQUE_SORTIE
        if not IsValid(ch) or k <= 0 then
            if IsValid(ch) then ch:Stop() end
            fondus[ch] = nil
        else
            ch:SetVolume(f.v0 * k)
        end
    end
    if not next(fondus) then timer.Remove("ARK_Journal_MusiqueFondu") end
end

--- Coupe la musique du journal : en fondu, ou tout de suite.
local function CouperMusique(immediat)
    local s = secours
    secours = nil
    if s then
        if immediat or not s:IsPlaying() then s:Stop() else s:FadeOut(MUSIQUE_SORTIE) end
    end
    local ch = musique
    musique = nil
    if not IsValid(ch) then return end
    if immediat then ch:Stop() return end
    fondus[ch] = { v0 = ch:GetVolume(), t0 = RealTime() }
    if not timer.Exists("ARK_Journal_MusiqueFondu") then
        timer.Create("ARK_Journal_MusiqueFondu", 0.03, 0, FondusTic)
    end
end

local function Volume()
    return math.Clamp(tonumber(ARK_JOURNAL and ARK_JOURNAL.Volume) or 0.75, 0, 1)
end

local function Chemin()
    local c = ARK_JOURNAL and ARK_JOURNAL.Musique
    return (isstring(c) and c ~= "") and c or nil
end

--- Le son du moteur, pour le panneau `p`. `#` : joue comme une musique, sans
--- l'effet de la piece ; niveau 0 : entendu sans attenuation.
local function MusiqueMoteur(p)
    local chemin = Chemin()
    if not chemin or not IsValid(p) or p.Sortie or cadre ~= p then return end
    local lp = LocalPlayer()
    if not IsValid(lp) or not CreateSound then return end
    local s = CreateSound(lp, "#" .. (string.gsub(chemin, "^sound/", "")))
    if not s then return end
    s:SetSoundLevel(0)
    s:PlayEx(0, 100)
    s:ChangeVolume(Volume(), MUSIQUE_ENTREE)
    secours = s
end

--- BASS n'a rien rendu pour `p` : on le dit en console, et le moteur joue.
local function Secourir(p, raison)
    if p.Moteur then return end
    p.Moteur = true
    p.MusiqueDemandee = nil
    local chemin = Chemin() or "?"
    print(string.format("[ARK] Journal : musique muette par BASS (%s), fichier %s. Son du moteur.",
        raison, file.Exists(chemin, "GAME") and "present" or "ABSENT"))
    CouperMusique(true)
    MusiqueMoteur(p)
end

--- Lance la musique pour le panneau `p` (le chargement est asynchrone : si
--- le journal est deja referme quand le son arrive, il ne joue pas).
local function LancerMusique(p)
    -- une musique d'une ouverture precedente ne se superpose jamais
    for ch in pairs(fondus) do
        if IsValid(ch) then ch:Stop() end
        fondus[ch] = nil
    end
    CouperMusique(true)
    local chemin = Chemin()
    if not chemin then return end
    if not (sound and sound.PlayFile) then
        p.Moteur = true
        MusiqueMoteur(p)
        return
    end
    p.MusiqueDemandee = RealTime()
    sound.PlayFile(chemin, "noplay noblock", function(ch, errId, errName)
        local ici = IsValid(p) and not p.Sortie and cadre == p
        if not ici or p.Moteur then
            -- journal parti, ou le moteur a deja pris le relais
            if IsValid(ch) then ch:Stop() end
            return
        end
        p.MusiqueDemandee = nil
        if not IsValid(ch) then
            Secourir(p, tostring(errName or errId or "erreur"))
            return
        end
        ch:EnableLooping(true)
        ch:SetVolume(0)
        ch:Play()
        musique = ch
        p.MusiqueDebut = RealTime()
    end)
end

--- A chaque image du journal ouvert : fondu d'entree, et les filets.
local function SuivreMusique(p, now)
    if p.Moteur then
        -- le moteur ne boucle pas de lui-meme : on relance la fin du morceau
        if secours and not secours:IsPlaying() then secours:PlayEx(Volume(), 100) end
        return
    end
    if p.MusiqueDemandee and now - p.MusiqueDemandee > BASS_DELAI then
        Secourir(p, "pas de reponse")
        return
    end
    if IsValid(musique) and p.MusiqueDebut then
        local depuis = now - p.MusiqueDebut
        musique:SetVolume(Volume() * EaseOut(depuis / MUSIQUE_ENTREE))
        if not p.MusiqueVue and depuis > BASS_MUET then
            p.MusiqueVue = true
            if musique:GetState() == GMOD_CHANNEL_STOPPED then Secourir(p, "canal muet") end
        end
    end
end

-- ── Apres la fermeture : la souris ne frappe pas ────────────────────────────

local gardeJusqua = 0
local function GarderClics()
    gardeJusqua = RealTime() + GARDE_CLIC
    hook.Add("CreateMove", "ARK_Journal_GardeClic", function(cmd)
        if RealTime() > gardeJusqua then
            hook.Remove("CreateMove", "ARK_Journal_GardeClic")
            return
        end
        cmd:RemoveKey(IN_ATTACK)
        cmd:RemoveKey(IN_ATTACK2)
    end)
end

-- ── Le flou, qui s'efface avec le journal ───────────────────────────────────

local function Flou(p, k)
    if k <= 0 then return end
    local x, y = p:LocalToScreen(0, 0)
    surface.SetMaterial(MAT_FLOU)
    surface.SetDrawColor(255, 255, 255, 255)
    for i = 1, 3 do
        MAT_FLOU:SetFloat("$blur", k * i * 1.6)
        MAT_FLOU:Recompute()
        render.UpdateScreenEffectTexture()
        surface.DrawTexturedRect(-x, -y, ScrW(), ScrH())
    end
end

-- ── La feuille, pixel pour pixel ────────────────────────────────────────────
--
-- Au repos, la feuille est dessinee a la taille exacte d'un palier, sur un
-- pixel entier : rien n'est reechantillonne, le texte reste net. Avant, une
-- seule image reduite par la carte graphique (mipmaps, 1535 pixels affiches
-- sur 907) adoucissait les petits caracteres. Au zoom : le plus petit palier
-- au moins aussi grand que la feuille dessinee, charge a la demande.

local HAUTEUR = 0.84     -- part de la hauteur d'ecran occupee par la feuille
local SERRE = 0.92       -- palier a moins de 8 % sous la cible : pris tel quel

--- Les paliers livres pour `image` (tries), ou nil pour une image unique.
local function ListePaliers(image)
    if not string.find(image, "%d", 1, true) then return nil end
    local t = {}
    for _, h in ipairs(ARK_JOURNAL and ARK_JOURNAL.Paliers or {}) do
        h = math.floor(tonumber(h) or 0)
        if h > 0 then t[#t + 1] = h end
    end
    if #t == 0 then return nil end
    table.sort(t)
    return t
end

--- Le plus petit palier d'au moins `h` pixels (le plus grand sinon).
local function PalierPour(paliers, h)
    for i = 1, #paliers do
        if paliers[i] >= h then return paliers[i] end
    end
    return paliers[#paliers]
end

--- Hauteur de la feuille au repos, et palier qui la dessine (0 : image unique).
local function Repos(paliers)
    local cible = math.floor(ScrH() * HAUTEUR)
    if not paliers then return cible, 0 end
    for i = #paliers, 1, -1 do
        local h = paliers[i]
        if h <= cible then
            if h >= cible * SERRE then return h, h end
            break
        end
    end
    return cible, PalierPour(paliers, cible)
end

-- ── Les images du hub : telechargees une fois, gardees sur disque ───────────
--
-- Une edition publiee depuis le hub n'est pas dans un item Workshop : chaque
-- joueur telecharge le palier de son ecran (et ceux du zoom, a la demande)
-- depuis l'adresse EXACTE ARK_JOURNAL.HubPrefixe .. nom .. "/<h>.png", et le
-- garde dans data/ark_journal/ : les fichiers d'une edition ne changent jamais.
-- Ce qui n'est pas un PNG, trop lourd ou en erreur est refuse ; nouvel essai
-- trente secondes plus tard.

local CACHE = "ark_journal"
local POIDS_MAX = 8 * 1024 * 1024
local REESSAI = 30
local SIGNATURE_PNG = "\137PNG\r\n\26\n"
local telech = {}     -- [fichier] = "cours" | "pret" | "echec"
local reessai = {}    -- [fichier] = RealTime() du prochain essai

local function Distante(image)
    return isstring(image) and string.sub(image, 1, 8) == "https://"
end

--- Le fichier local et l'adresse d'un palier d'une image du hub, ou nil si
--- l'adresse n'est pas, exactement, celle du hub.
local function Fichier(image, h)
    local p = ARK_JOURNAL and ARK_JOURNAL.HubPrefixe
    if not isstring(p) or string.sub(image, 1, #p) ~= p then return nil end
    local nom = string.match(string.sub(image, #p + 1), "^(gazette_[%d_]+)/%%d%.png$")
    if not nom then return nil end
    return CACHE .. "/" .. nom .. "_" .. h .. ".png", p .. nom .. "/" .. h .. ".png"
end

--- Lance (ou relance apres un echec) le telechargement d'un palier.
local function Telecharger(f, url)
    local e = telech[f]
    if e == "cours" or e == "pret" then return end
    if e == "echec" and RealTime() < (reessai[f] or 0) then return end
    telech[f] = "cours"
    local function Rate()
        telech[f] = "echec"
        reessai[f] = RealTime() + REESSAI
    end
    http.Fetch(url, function(corps, _, _, code)
        if code ~= 200 or not isstring(corps) or #corps < 24 or #corps > POIDS_MAX
           or string.sub(corps, 1, 8) ~= SIGNATURE_PNG then
            return Rate()
        end
        if not file.IsDir(CACHE, "DATA") then file.CreateDir(CACHE) end
        file.Write(f, corps)
        if file.Exists(f, "DATA") then telech[f] = "pret" else Rate() end
    end, Rate)
end

--- Le palier `h` d'une image du hub est-il sur le disque ? Sinon, il est
--- demande. Rend (pret, fichier) ; fichier nil si l'adresse est refusee.
local function Pret(image, h)
    local f, url = Fichier(image, h)
    if not f then return false, nil end
    local e = telech[f]
    if e == nil and file.Exists(f, "DATA") then
        e = "pret"
        telech[f] = e
    end
    if e ~= "pret" then
        Telecharger(f, url)
        return false, f
    end
    return true, f
end

--- Le palier `h` de `image` (0 : l'image unique) : { mat, h, tw, th }, ou nil
--- si le fichier manque. Garde en cache, echec compris.
local function Texture(cache, image, h)
    local c = cache[h]
    if c ~= nil then return c or nil end
    local chemin = h > 0 and string.format(image, h) or image
    if Distante(image) then
        -- image du hub : le fichier telecharge, ou rien tant qu'il arrive
        local pret, f = Pret(image, h)
        if not f then
            cache[h] = false
            return nil
        end
        if not pret then return nil end
        chemin = "data/" .. f
    end
    local mat = Material(chemin, "smooth")
    if not mat or mat:IsError() then
        cache[h] = false
        return nil
    end
    local tw, th = mat:Width(), mat:Height()
    c = { mat = mat, h = h > 0 and h or th, tw = tw, th = th }
    cache[h] = c
    return c
end

-- ── Les editions a feuilleter ───────────────────────────────────────────────
--
-- La premiere page est l'edition recue ; derriere elle, les plus anciennes de
-- ARK_JOURNAL.Editions. Chaque page se prepare a la demande (sa texture au
-- repos) ; une page dont l'image manque (item Workshop pas a jour) est sautee.

local TOURNE = 0.5        -- une page qui tourne : deux moities
local SON_PAGE = {
    "slayn/arkaia/arkaia_papier/page_1.wav",
    "slayn/arkaia/arkaia_papier/page_2.wav",
    "slayn/arkaia/arkaia_papier/page_3.wav",
}
local matFleches          -- les deux chevrons, ou false s'ils manquent

local function EaseIn(t)
    if t <= 0 then return 0 end
    if t >= 1 then return 1 end
    return t * t * t
end

local function Page(nom, image, format, date)
    local f = istable(format) and format or {}
    local w, h = tonumber(f[1]) or 2, tonumber(f[2]) or 3
    return { nom = nom, image = image, date = date, ratio = w / h, cache = {} }
end

--- Les pages du journal ouvert sur l'edition `a` : elle d'abord, puis les
--- editions plus anciennes de la config.
local function Pages(a)
    local liste = { Page(a.edition, a.image, a.format or (ARK_JOURNAL and ARK_JOURNAL.Format)) }
    local eds = ARK_JOURNAL and ARK_JOURNAL.Editions or {}
    local vue = false
    for i = 1, #eds do
        local e = eds[i]
        if istable(e) and isstring(e.nom) and isstring(e.image) then
            if e.nom == a.edition then
                vue = true
                liste[1] = Page(e.nom, a.image, e.format, e.date)
            elseif vue then
                liste[#liste + 1] = Page(e.nom, e.image, e.format, e.date)
            end
        end
    end
    return liste
end

--- Prepare la page pour cet ecran : hauteur au repos et texture. Rend vrai si
--- elle est prete, faux si son image manque (la page est sautee), nil si son
--- image se telecharge encore (edition du hub).
local function Preparer(pg)
    if pg.tex then return true end
    if pg.absente then return false end
    if not pg.reposH then
        pg.paliers = ListePaliers(pg.image)
        pg.reposH, pg.reposP = Repos(pg.paliers)
    end
    local palier = pg.reposP
    local tex = Texture(pg.cache, pg.image, palier)
    if not tex and Distante(pg.image) and pg.cache[palier] ~= false then
        return nil
    end
    if not tex and pg.paliers then
        -- un autre palier, s'il est la : mieux qu'aucune page
        for i = #pg.paliers, 1, -1 do
            tex = Texture(pg.cache, pg.image, pg.paliers[i])
            if tex then break end
        end
    end
    if not tex then
        pg.absente = true
        return false
    end
    pg.tex = tex
    return true
end

--- Dessine la page dans le cadre (x, y, w, h) d'une feuille de `fh` pixels au
--- repos, ecrasee a `sx` contre sa charniere (a droite si `droite`). Au repos,
--- le palier exact (k = 1) ; zoomee, un palier assez grand. La toile entiere
--- est dessinee : sa marge est transparente.
local function DessinerPage(pg, x, y, w, h, fh, sx, droite, a, lum)
    local tex = pg.tex
    if not tex then
        -- l'image du hub arrive encore : une feuille sombre et un mot
        local UI = ARK_UI
        local dx = droite and (x + w * (1 - sx)) or x
        surface.SetDrawColor(18 * lum / 255, 22 * lum / 255, 30 * lum / 255, a)
        surface.DrawRect(dx, y, w * sx, h)
        if UI and sx > 0.6 then
            draw.SimpleText("Chargement de l'édition…", UI.F("Small"), dx + w * sx * 0.5, y + h * 0.5,
                UI.C(UI.MUTED, a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        return
    end
    if pg.paliers and h > fh + 0.5 then
        tex = Texture(pg.cache, pg.image, PalierPour(pg.paliers, h)) or tex
    end
    local k = h / tex.h
    surface.SetDrawColor(lum, lum, lum, a)
    surface.SetMaterial(tex.mat)
    surface.DrawTexturedRect(droite and (x + w * (1 - sx)) or x, y, tex.tw * k * sx, tex.th * k)
end

local function SonPage()
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    lp:EmitSound(SON_PAGE[math.random(#SON_PAGE)], 60, 100 + math.random(-4, 4), 0.45, CHAN_STATIC)
end

local function Fleches()
    if matFleches ~= nil then return matFleches or nil end
    local chemins = ARK_JOURNAL and ARK_JOURNAL.Fleches or {}
    local g = isstring(chemins[1]) and Material(chemins[1], "smooth mips")
    local d = isstring(chemins[2]) and Material(chemins[2], "smooth mips")
    if g and d and not g:IsError() and not d:IsError() then
        matFleches = { g, d }
    else
        matFleches = false
    end
    return matFleches or nil
end

-- ── Le journal ──────────────────────────────────────────────────────────────

--- Ouvre le journal sur l'edition `a` = { edition, image, lecture, relecture }.
--- `relecture` : rouvert par le joueur (`!journal`) ; pas de temps de lecture,
--- rien n'est note lu.
local Essayer

local function Ouvrir(a)
    local UI = ARK_UI
    local pages = UI and Pages(a)
    local etat = pages and Preparer(pages[1])
    if pages and etat == nil then
        -- l'image du hub n'est pas encore la : on attendra qu'elle arrive
        enAttente = a
        timer.Create("ARK_Journal_Attente", 0.1, 0, Essayer)
        return
    end
    if not etat then
        -- Pas d'image (Workshop pas a jour) : rien n'est note lu, l'arrivee
        -- reprend son cours.
        RendreArrivee()
        return
    end
    if IsValid(cadre) then cadre:Remove() end
    -- la musique du lobby ne se superpose pas (elle s'arrete deja d'elle-meme
    -- a la fermeture des menus ; ceci couvre l'apercu staff)
    if _G.ARK_StopLobbyMusic then _G.ARK_StopLobbyMusic() end

    local S = UI.S

    local p = vgui.Create("EditablePanel")
    cadre = p
    p:SetPos(0, 0)
    p:SetSize(ScrW(), ScrH())
    p:MakePopup()
    -- Le temps de lecture se passe HORS du jeu : le clavier est au journal.
    p:SetKeyboardInputEnabled(true)
    p.Pages = pages
    p.Page = 1
    p.Debut = RealTime()
    p.TicPrec = p.Debut
    p.Absence = 0           -- temps passe hors de l'edition du jour
    p.Lecture = a.lecture
    p.Relecture = a.relecture and true or false
    p.Edition = a.edition
    p.Libre = false
    p.Sortie = nil
    p.Zoom, p.ZoomCible = 1, 1
    p.Seconde = -1
    p.Arrivee = arrivee
    p.Aide = #pages > 1 and "Molette : zoomer      Fleches : feuilleter" or "Molette : zoomer"

    -- Il remplace l'ecran noir de l'arrivee : on le retire SOUS un noir a
    -- nous, qui se leve ensuite sur le monde floute (aucune image du jeu nue).
    if arrivee then
        timer.Remove("ARK_Journal_SecoursArrivee")
        if IsValid(_G.ARK_CharSelectBlackout) then
            _G.ARK_CharSelectBlackout:Remove()
            _G.ARK_CharSelectBlackout = nil
        end
    end

    local bouton

    local function Fermer()
        if not IsValid(p) or not p.Libre or p.Sortie then return end
        p.Sortie = RealTime()
        -- un seul clic compte : le bouton ne repond plus, et souris et
        -- clavier restent au journal jusqu'a la fin du fondu
        if IsValid(bouton) then
            bouton.Enabled = false
            bouton:SetMouseInputEnabled(false)
        end
        if not p.Relecture then
            net.Start(NET_LU)
            net.WriteString(p.Edition)
            net.SendToServer()
        end
        surface.PlaySound("ui/buttonclickrelease.wav")
        CouperMusique(false)
        -- L'avertissement d'epilepsie de l'arrivee passe maintenant, sous le
        -- journal qui s'efface.
        if p.Arrivee then
            p.Arrivee = false
            RendreArrivee()
        end
    end
    p.Fermer = Fermer

    -- ECHAP ne doit pas ouvrir le menu par-dessus : il referme le journal
    -- une fois la lecture finie, et ne fait rien avant.
    if UI.PrendreEchap then UI.PrendreEchap(p, function() Fermer() end) end

    bouton = UI.Button(p, "", { style = "primary", w = 300, h = 48, enabled = false,
        onClick = function() Fermer() end })
    p.Bouton = bouton

    -- Les fleches : a gauche vers les editions plus anciennes, a droite pour
    -- revenir. `dir` : -1 gauche, 1 droite.
    local function Fleche(dir)
        local b = vgui.Create("DButton", p)
        b:SetText("")
        b:SetSize(S(54), S(54))
        b.Survol = 0
        b.Paint = function(self, w, h)
            self.Survol = UI.Approach(self.Survol, self:IsHovered() and 1 or 0, FrameTime(), 12)
            UI.Draw(w * 0.5, 0, 0, w, h, UI.C(UI.Mix(UI.SURFACE_2, UI.GOLD, self.Survol * 0.3), 235))
            local c = UI.Mix(UI.TEXT, UI.GOLD, self.Survol)
            local m = Fleches()
            if m then
                local s = math.floor(w * 0.46)
                surface.SetDrawColor(c.r, c.g, c.b, 255)
                surface.SetMaterial(m[dir < 0 and 1 or 2])
                surface.DrawTexturedRect(math.floor((w - s) * 0.5), math.floor((h - s) * 0.5), s, s)
            else
                draw.SimpleText(dir < 0 and "‹" or "›", UI.F("BodyB"), w * 0.5, h * 0.5, c,
                    TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        end
        b.DoClick = function() p:Tourner(-dir) end
        return b
    end
    p.FlecheG = Fleche(-1)
    p.FlecheD = Fleche(1)

    -- La feuille d'une page, au repos (sans zoom), centree un peu au-dessus du
    -- milieu, sur un pixel entier.
    function p:Feuille(pg)
        pg = pg or self.Pages[self.Page]
        local h = pg.reposH
        local w = math.floor(h * pg.ratio + 0.5)
        return math.floor((ScrW() - w) * 0.5), math.floor(ScrH() * 0.045), w, h
    end

    function p:PerformLayout(w, h)
        local x, y, fw, fh = self:Feuille()
        bouton:SetPos((w - bouton:GetWide()) * 0.5, y + fh + S(28))
        local fy = y + math.floor((fh - S(54)) * 0.5)
        self.FlecheG:SetPos(x - S(54) - S(34), fy)
        self.FlecheD:SetPos(x + fw + S(34), fy)
    end

    --- La page affichee a change : legende, fleches, mise en page.
    function p:MajPage()
        local pg = self.Pages[self.Page]
        if self.Page == 1 then
            self.Legende = pg.date and ("DERNIÈRE ÉDITION  ·  " .. pg.date) or "DERNIÈRE ÉDITION"
        else
            self.Legende = (pg.date and ("ÉDITION DU " .. pg.date) or "ÉDITION PRÉCÉDENTE")
                .. "  ·  " .. self.Page .. " / " .. #self.Pages
        end
        -- a gauche tant qu'une edition plus ancienne n'est pas connue absente
        local plusAncienne = false
        for i = self.Page + 1, #self.Pages do
            if not self.Pages[i].absente then plusAncienne = true break end
        end
        self.FlecheG:SetVisible(plusAncienne)
        self.FlecheD:SetVisible(self.Page > 1)
        self:InvalidateLayout()
    end

    --- Tourne la page : `sens` 1 vers les plus anciennes, -1 vers les recentes.
    function p:Tourner(sens)
        if self.Sortie or self.Tourne then return end
        local j = self.Page + sens
        -- une page absente est sautee ; une page qui se telecharge s'ouvre sur
        -- sa feuille d'attente
        while self.Pages[j] and Preparer(self.Pages[j]) == false do j = j + sens end
        if not self.Pages[j] then
            self:MajPage()   -- une page absente : sa fleche disparait
            return
        end
        self.Tourne = { de = self.Pages[self.Page], vers = self.Pages[j],
                        debut = RealTime(), sens = sens }
        self.Page = j
        self.Zoom, self.ZoomCible = 1, 1
        SonPage()
        self:MajPage()
    end

    function p:OnMouseWheeled(delta)
        if self.Sortie or self.Tourne then return true end
        self.ZoomCible = math.Clamp(self.ZoomCible + delta * 0.18, 1, ZOOM_MAX)
        return true
    end

    function p:OnKeyCodePressed(k)
        if k == KEY_ENTER or k == KEY_PAD_ENTER or k == KEY_SPACE then Fermer()
        elseif k == KEY_LEFT then self:Tourner(1)
        elseif k == KEY_RIGHT then self:Tourner(-1) end
    end

    -- Le journal parti, par n'importe quel chemin : sa musique part avec lui,
    -- la souris ne frappe pas dans la foulee, et l'arrivee reprend si elle
    -- l'attendait encore.
    function p:OnRemove()
        if cadre == self then
            cadre = nil
            CouperMusique(not self.Sortie)
        end
        GarderClics()
        if self.Arrivee then
            self.Arrivee = false
            RendreArrivee()
        end
    end

    function p:Think()
        local now = RealTime()
        if self.Sortie then
            if now - self.Sortie >= SORTIE then self:Remove() end
            return
        end
        -- le temps de lecture ne compte que sur l'edition du jour
        local dt = now - self.TicPrec
        self.TicPrec = now
        if self.Page ~= 1 or self.Tourne then self.Absence = self.Absence + dt end
        if self.Tourne and now - self.Tourne.debut >= TOURNE then self.Tourne = nil end
        -- l'edition precedente (la premiere disponible) se prepare pendant la
        -- lecture, avant le clic ; une absente se decouvre ici, une par image
        if not self.Tourne and now - self.Debut > 2.5 then
            for i = self.Page + 1, #self.Pages do
                local pg = self.Pages[i]
                if not pg.absente then
                    if not pg.tex then
                        Preparer(pg)
                        if pg.absente then self:MajPage() end
                    end
                    break
                end
            end
        end
        -- la page affichee attend son image (hub) : elle la prend des qu'elle arrive
        local courante = self.Pages[self.Page]
        if courante and not courante.tex and not courante.absente then Preparer(courante) end
        self.Zoom = UI.Approach(self.Zoom, self.ZoomCible, FrameTime(), 10)
        -- le zoom retombe EXACTEMENT a 1 : la feuille repasse pixel pour pixel
        if math.abs(self.Zoom - self.ZoomCible) < 0.002 then self.Zoom = self.ZoomCible end
        SuivreMusique(self, now)
        local reste = math.max(0, self.Lecture - (now - self.Debut - self.Absence))
        local s = math.ceil(reste)
        if s ~= self.Seconde then
            self.Seconde = s
            if s <= 0 then
                self.Libre = true
                bouton.Enabled = true
                bouton.Label = self.Relecture and "FERMER" or "ENTRER DANS LE JEU"
            else
                bouton.Label = "LECTURE  " .. s
            end
        end
    end

    function p:Paint(w, h)
        local now = RealTime()
        local t = now - self.Debut
        local reste = self.Sortie and EaseOut(1 - (now - self.Sortie) / SORTIE) or 1
        local entree = self.DepuisNoir and 1 or EaseOut(t / VOILE)
        local fond = entree * reste

        -- 1. Le jeu se floute et s'assombrit (et s'eclaircit a la sortie).
        Flou(self, fond)
        surface.SetDrawColor(UI.C(UI.BG, 215 * fond))
        surface.DrawRect(0, 0, w, h)
        -- Ouvert a la place de l'ecran noir : ce noir-la se leve doucement.
        if self.DepuisNoir and t < VOILE then
            surface.SetDrawColor(0, 0, 0, 255 * (1 - EaseOut(t / VOILE)))
            surface.DrawRect(0, 0, w, h)
        end

        -- 2. Le journal se pose (et redescend en s'effacant a la sortie).
        local f = EaseOut((t - 0.2) / APPARITION) * reste
        if f <= 0 then return end
        local pg = self.Pages[self.Page]
        local x0, y0, fw, fh = self:Feuille(pg)
        local T = self.Tourne

        if T then
            -- La page tourne autour d'une charniere : a droite vers les plus
            -- anciennes, a gauche pour revenir. Elle s'ecrase en s'assombrissant,
            -- puis la suivante se deplie.
            local u = math.Clamp((now - T.debut) / TOURNE, 0, 1)
            local page, sx
            if u < 0.5 then
                page, sx = T.de, 1 - EaseIn(u * 2)
            else
                page, sx = T.vers, EaseOut(u * 2 - 1)
            end
            if sx > 0.01 then
                local px, py, pw, ph = self:Feuille(page)
                local droite = T.sens > 0
                UI.Shadow(0, droite and (px + pw * (1 - sx)) or px, py, pw * sx, ph,
                    UI.C(UI.SHADOW, 200 * f * sx), S(30), S(40))
                DessinerPage(page, px, py, pw, ph, ph, sx, droite, 255 * f, 140 + 115 * sx)
            end
        else
            local z = self.Zoom * (0.95 + 0.05 * f)
            local zw, zh = fw * z, fh * z
            local mx, my = self:CursorPos()
            local fx = math.Clamp((mx - x0) / fw, 0, 1)
            local fy = math.Clamp((my - y0) / fh, 0, 1)
            local zx, zy
            if self.Zoom > 1.001 then
                -- la souris tient le point de la feuille qu'elle survole
                zx, zy = mx - fx * zw, my - fy * zh
            else
                zx = x0 + (fw - zw) * 0.5
                zy = y0 + (fh - zh) * 0.5 + S(26) * (1 - f)
            end

            UI.Shadow(0, zx, zy, zw, zh, UI.C(UI.SHADOW, 200 * f), S(30), S(40))
            DessinerPage(pg, zx, zy, zw, zh, fh, 1, false, 255 * f, 255)

            -- 3. Une lueur traverse la feuille du jour, une fois.
            local l = (t - LUEUR_DEBUT) / LUEUR_DUREE
            if self.Page == 1 and l > 0 and l < 1 and not self.Sortie then
                render.SetScissorRect(zx, zy, zx + zw, zy + zh, true)
                surface.SetMaterial(MAT_LUEUR)
                surface.SetDrawColor(255, 248, 225, 70 * math.sin(l * math.pi) * f)
                surface.DrawTexturedRectRotated(zx - zw * 0.3 + zw * 1.6 * l, zy + zh * 0.5, zw * 0.22, zh * 1.6, -18)
                render.SetScissorRect(0, 0, 0, 0, false)
            end
        end

        -- 4. Quelle edition : au-dessus de la feuille.
        draw.SimpleText(self.Legende, UI.F("Tiny"), w * 0.5, y0 - S(12),
            UI.C(self.Page == 1 and UI.GOLD or UI.MUTED, 230 * f), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)

        -- 5. Le temps de lecture : une fine barre sous le journal.
        if not self.Libre then
            local bw = fw * 0.55
            local bx, by = (w - bw) * 0.5, y0 + fh + S(12)
            local avance = math.Clamp((t - self.Absence) / self.Lecture, 0, 1)
            UI.Draw(S(2), bx, by, bw, S(4), UI.C(UI.BORDER, 160 * f))
            UI.Draw(S(2), bx, by, bw * avance, S(4), UI.C(UI.GOLD, 255 * f))
        end
        draw.SimpleText(self.Aide, UI.F("Tiny"), w - S(24), h - S(20),
            UI.C(UI.MUTED, 200 * f), TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
    end

    function p:PaintOver()
        local now = RealTime()
        -- les fleches arrivent avec la feuille, et tout suit le fondu de sortie
        local a = EaseOut((now - self.Debut - 0.6) / 0.6)
        if self.Sortie then
            local k = math.Clamp(1 - (now - self.Sortie) / SORTIE, 0, 1)
            a = a * k
            if IsValid(bouton) then bouton:SetAlpha(255 * k) end
        end
        if a ~= self.AlphaFleches then
            self.AlphaFleches = a
            self.FlecheG:SetAlpha(255 * a)
            self.FlecheD:SetAlpha(255 * a)
        end
    end

    p.DepuisNoir = arrivee
    p:MajPage()
    p:InvalidateLayout(true)
    LancerMusique(p)
end

--- L'image du jour peut-elle s'afficher ? Celle d'une edition du hub doit
--- d'abord etre telechargee (la demande part ici).
local function ImagePrete(a)
    if not Distante(a.image) then return true end
    local _, palier = Repos(ListePaliers(a.image))
    if not palier or palier <= 0 then return true end
    local pret, f = Pret(a.image, palier)
    return pret or f == nil
end

Essayer = function()
    if not enAttente then timer.Remove("ARK_Journal_Attente") return end
    if not EcranLibre() then return end
    -- Edition du hub pas encore telechargee : on attend. A l'arrivee, l'ecran
    -- noir reprend son cours au bout de SECOURS_ARRIVEE ; le journal s'ouvre
    -- des que son image est la.
    if not ImagePrete(enAttente) then return end
    local a = enAttente
    enAttente = nil
    timer.Remove("ARK_Journal_Attente")
    Ouvrir(a)
end

net.Receive(NET_MONTRER, function()
    local a = { edition = net.ReadString(), image = net.ReadString(), lecture = net.ReadUInt(8) }
    local L, H = net.ReadUInt(16), net.ReadUInt(16)
    if L and H and L > 0 and H > 0 then a.format = { L, H } end
    enAttente = a
    timer.Create("ARK_Journal_Attente", 0.1, 0, Essayer)
end)

-- La liste des editions du hub (a l'arrivee, puis a chaque publication).
-- L'edition du jour se telecharge tout de suite : prete quand le joueur arrive.
net.Receive(NET_EDITIONS, function()
    local liste = {}
    for i = 1, net.ReadUInt(8) do
        local nom = net.ReadString()
        local date = net.ReadString()
        local image = net.ReadString()
        local L = net.ReadUInt(16)
        local H = net.ReadUInt(16)
        liste[i] = { nom = nom, date = date, image = image, format = { L, H } }
    end
    local poses = ARK_JOURNAL.PoserEditionsHub(liste)
    local e = poses[1]
    if e then
        local _, palier = Repos(ListePaliers(e.image))
        if palier and palier > 0 then Pret(e.image, palier) end
    end
end)

-- `!journal` (vu par le serveur) : le joueur rouvre le journal, sans temps de
-- lecture. Rien si un journal est deja la ou attend, ou si un ecran l'occupe.
net.Receive(NET_RELIRE, function()
    if IsValid(cadre) or enAttente or not EcranLibre() then return end
    local ed = ARK_JOURNAL and ARK_JOURNAL.Edition
    if not isstring(ed) or ed == "" then return end
    -- par la file d'attente : une edition du hub se telecharge d'abord
    enAttente = { edition = ed, image = ARK_JOURNAL.Image, lecture = 0, relecture = true,
                  format = ARK_JOURNAL.Format }
    timer.Create("ARK_Journal_Attente", 0.1, 0, Essayer)
    Essayer()
end)

--- L'ARRIVEE EN JEU DEMANDE : « un journal attend-il ? ». Oui : il prend la
--- place de l'ecran noir (qu'il retirera en s'ouvrant) et l'avertissement
--- d'epilepsie attendra sa fermeture. Filet : s'il ne s'est pas ouvert dans
--- les secondes qui suivent, l'arrivee reprend sans lui.
function _G.ARK_JournalPrendLaMain()
    if not enAttente or IsValid(cadre) then return false end
    arrivee = true
    timer.Create("ARK_Journal_SecoursArrivee", SECOURS_ARRIVEE, 1, function()
        if arrivee and not IsValid(cadre) then RendreArrivee() end
    end)
    -- on n'attend pas le prochain tour de la file : l'image suivante l'ouvre
    timer.Simple(0, Essayer)
    return true
end

--- Le journal occupe-t-il l'arrivee (ouvert, ou l'arrivee l'attend) ? Ce qui
--- doit passer apres lui le demande (questionnaire de provenance).
function _G.ARK_JournalOccupe()
    return IsValid(cadre) or arrivee
end


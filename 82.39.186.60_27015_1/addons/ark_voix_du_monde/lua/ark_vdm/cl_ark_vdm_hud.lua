-- oink.industries
-- lua source: addons/ark_voix_du_monde/lua/ark_vdm/cl_ark_vdm_hud.lua
--[[
    Arkaia — Voix du Monde : l'annonce compacte

    Portage de CompactAnnouncement.java. Constantes reprises telles quelles :

        SLIDE_MS 520   MARGIN 14   CORE 22   VISIBLE_LINES 4
        SCALE 0.8      PADDING 6   FOLD 172  depart a +74.8 px

    Les valeurs du mod sont en pixels d'interface Minecraft, dont l'echelle
    par defaut vaut 3 a 4 fois celle d'un pixel ecran. On applique donc un
    facteur : resolution rapportee a 1080p, multiplie par ark_vdm_scale.

    NE PAS REECRIRE CE FICHIER : voir l'entete de cl_ark_vdm_fx.lua.

    ─────────────────────────────────────────────────────────────────────────
    CE QUI A CHANGE A L'INTEGRATION, ET RIEN D'AUTRE

    La note de portage demandait de passer le son en `sound.PlayURL` et de
    servir les fichiers par le Workshop. Les deux sont CADUQUES : la Voix du
    Monde ne passe plus par internet du tout. Le serveur pousse l'OGG par le
    canal du jeu (`ARK_BIGNET`), le client l'ecrit dans son `data/`, et c'est
    ce fichier-la qu'on joue — `sound.PlayFile`, comme dans le portage
    d'origine. Aucun son a mettre sur le Workshop.

    Les commandes de test sont passees derriere une garde staff, comme la note
    le demandait.
]]

ArkVDM = ArkVDM or {}
local T = ArkVDM

--------------------------------------------------------------------------------
-- Constantes du mod
--------------------------------------------------------------------------------

local SLIDE_MS   = 520

--[[
    Duree du carillon de fermeture, mesuree : 1,046 s.

    La sortie de l'hologramme est calee dessus. Elle demarre pile quand le
    carillon commence et se termine quand le son se tait : l'hologramme s'en
    va AVEC le carillon, au lieu de disparaitre avant la fin.
]]
local CLOSE_MS   = 1046

local MARGIN     = 14
local CORE       = 22
local OFFSET     = 74.8
local BUBBLE_GAP = 25.3
local LINE_H     = 11
local PADDING    = 6
local BOX_SCALE  = 0.8
local MAX_LINES  = 4
local FRESH_MS   = 400

-- Bulle accordee a la palette doree du noyau
local COL_BG   = Color(20, 12,  4)     -- brun tres sombre au lieu du vert
local COL_EDGE = Color(255, 178, 60)   -- lisere or
local COL_NEW  = Color(255, 255, 255)
local COL_OLD  = Color(255, 226, 176)  -- blanc chaud pour le texte refroidi

local CV_SCALE = CreateClientConVar("ark_vdm_scale", "3", true, false,
    "Echelle du rendu. 3 correspond a l'interface Minecraft par defaut.", 1, 8)

-- LE VOLUME DE LA VOIX. BASS accepte au-dela de 1 : c'est une amplification,
-- pas un plafond. Le fichier arrive deja normalise par le service. Mesure sur
-- deux vraies annonces (26/09) : -15,4 LUFS, cretes a -0,5 dB. L'ancien 1,5 par
-- defaut poussait les cretes a +2,9 dB au-dessus du maximum (saturation) et la
-- voix vers -12 LUFS, plus fort que les OST, en 2D chez tout le monde a la fois :
-- « forte dans les oreilles ». A 0,5 : environ -21 LUFS, cretes a -6,5 dB, le
-- niveau d'un dialogue, sans saturation.
--
-- NOUVEAU NOM DE CONVAR, VOULU. L'ancienne (`ark_vdm_volume`) est archivee :
-- chaque joueur a deja 1,5 enregistre dans sa config, et changer seulement la
-- valeur par defaut ne l'aurait atteint nulle part. Le reglage vaut pour les
-- trois lectures : l'annonce, le son seul sans visuel, et la commande d'essai.
local CV_VOLUME = CreateClientConVar("ark_vdm_voix", "0.5", true, false,
    "Volume de la voix. 1 = niveau du fichier ; au-dessus, amplifie et peut saturer.", 0, 2)

-- Mode inspection : l'hologramme se pose au centre de l'ecran au lieu du coin.
-- Sert uniquement a regarder le rendu de pres, pas au fonctionnement normal.
local CV_CENTER = CreateClientConVar("ark_vdm_center", "0", true, false,
    "1 = hologramme au centre de l'ecran, pour inspection.", 0, 1)

-- Le rectangle sombre derriere le texte, avec son lisere. A 0, le texte flotte.
local CV_BG = CreateClientConVar("ark_vdm_bubble_bg", "0", true, false,
    "1 = fond sombre derriere le texte, 0 = texte sans fond.", 0, 1)

-- La bulle entiere, texte compris. A 0, il ne reste que l'hologramme.
local CV_BUBBLE = CreateClientConVar("ark_vdm_bubble", "0", true, false,
    "1 = affiche le texte, 0 = hologramme seul.", 0, 1)

-- Sous-titre facon anime : une ligne centree en bas, blanc a contour noir.
-- La voix parle japonais, le sous-titre en est la traduction.
local CV_SUB = CreateClientConVar("ark_vdm_sub", "1", true, false,
    "1 = sous-titre en bas de l'ecran.", 0, 1)

-- Hauteur du sous-titre, en part de l'ecran depuis le haut.
local SUB_Y = 0.86

-- Graisse et taille du sous-titre, reglables en direct pour comparer.
-- 400 = normal, 500 = medium, 600 = semi-gras, 700 = gras.
local CV_SUB_WEIGHT = CreateClientConVar("ark_vdm_sub_weight", "500", true, false,
    "Graisse du sous-titre : 400 normal, 500 medium, 700 gras.", 300, 900)

local CV_SUB_SIZE = CreateClientConVar("ark_vdm_sub_size", "26", true, false,
    "Taille du sous-titre, en milliemes de la hauteur d'ecran.", 14, 50)

--[[
    Le sous-titre suit la VOIX, pas l'annonce entiere.

    Le montage audio est : carillon (1046 ms) + silence (150) + voix + silence
    (150) + carillon (1046). Le texte apparait donc a 1196 ms et disparait
    1196 ms avant la fin, comme un sous-titre qui colle a la replique.
]]
local VOICE_IN  = 1196
local VOICE_OUT = 1196

--[[
    Le premier mot n'attend PAS la voix.

    VOICE_IN vaut 1196 ms : le temps du carillon d'ouverture. Attendre jusque-la
    pour afficher "Information !" le faisait arriver plus d'une seconde apres le
    debut de l'annonce, ce qui trainait.

    Le texte se pose donc a 250 ms, pendant le carillon, avec un fondu court.
    Seul le PASSAGE au reste de la phrase reste cale sur la voix.
]]
local SUB_START = 250
local SUB_FADE  = 130
local WORD_FADE = 160   -- fondu de chaque mot en arrivant

--[[
    Les mots avancent sur la VOIX, pas sur une horloge.

    Un intervalle regulier ne colle jamais : la voix accelere sur un nom court,
    marque une pause avant le KG. On lit donc l'amplitude en direct et on pose
    le mot suivant quand elle depasse le seuil.

    Les trois bornes empechent les deux derives possibles :
      MIN_GAP  un pic long ne fait pas defiler trois mots d'un coup
      MAX_GAP  un passage doux ne bloque pas le sous-titre
      et le calcul de "forcer" garantit que la phrase est complete avant la fin
]]
local SUB_LEVEL   = 0.30
local SUB_MIN_GAP = 130
local SUB_MAX_GAP = 650

--[[
    Le sous-titre se joue en DEUX TEMPS, comme la voix.

      1. 情報          « Information. » seul, au centre, puis il s'efface
      2. le reste      le nom et le KG, mot par mot

    Le passage de l'un a l'autre est declenche par le SILENCE qui suit le
    premier mot : la voix dit 情報, se tait, puis reprend. On attend donc que
    l'amplitude soit retombee assez longtemps, ce qui cale la transition
    exactement sur la respiration de la voix.

    P1_MAX est le garde-fou : sans lui, une voix qui ne redescend jamais sous
    le seuil bloquerait le sous-titre au premier mot.
]]
local P1_QUIET = 240    -- silence a observer avant de passer au temps 2
local P1_OUT   = 260    -- duree de l'effacement de « Information. »
local P1_GAP   = 180    -- respiration avant que le reste arrive
local P1_MAX   = 2000   -- au-dela, on passe au temps 2 quoi qu'il arrive

local COL_SUB     = Color(255, 255, 255)
local COL_SUB_OUT = Color(0, 0, 0)

--[[
    Le son a jouer.

    LE PORTAGE POINTAIT UN WAV FIGE DU BANC D'ESSAI, a servir par le Workshop.
    Il n'y a plus de fichier a distribuer : le serveur pousse l'annonce par le
    canal du jeu et le client l'ecrit ici. C'est donc toujours le dernier son
    recu que l'on rejoue, y compris pour les commandes de test.
]]
local SON_RECU = "data/ark_vdm_annonce.dat"

--------------------------------------------------------------------------------
-- Polices : reconstruites quand l'echelle ou la resolution change
--------------------------------------------------------------------------------

local fontScale, fontW, fontSz = -1, -1, -1

-- Increment a chaque reconstruction : sert a invalider les largeurs mises en
-- cache. Sans ca, changer la taille de police laisserait le sous-titre calcule
-- sur l'ancienne, donc mal centre.
local fontGen = 0

local function BuildFonts(s, w, sz)
    fontScale, fontW, fontSz = s, w, sz
    fontGen = fontGen + 1

    surface.CreateFont("ArkVDM_Line", {
        font = "Roboto", size = math.max(8, math.floor(9 * s)),
        weight = 500, antialias = true, extended = true,
    })

    -- Le sous-titre ne suit pas l'echelle de l'hologramme : il se lit de loin,
    -- sa taille depend de la resolution seule.
    surface.CreateFont("ArkVDM_Sub", {
        font = "Roboto", size = math.max(14, math.floor(ScrH() * sz / 1000)),
        weight = w, antialias = true, extended = true,
    })
end

-- Les polices ne sont refaites que si un des trois reglages a bouge.
local function Scale()
    local s  = (ScrH() / 1080) * CV_SCALE:GetFloat()
    local w  = CV_SUB_WEIGHT:GetInt()
    local sz = CV_SUB_SIZE:GetInt()
    if math.abs(s - fontScale) > 0.01 or w ~= fontW or sz ~= fontSz then
        BuildFonts(s, w, sz)
    end
    return s
end

--------------------------------------------------------------------------------
-- L'annonce en cours
--------------------------------------------------------------------------------

-- { lines = { {text=, tier=, revealAt=}, ... }, tier =, total =, start = }
T.Current = nil
T.Channel = nil

local FFT = {}   -- table reutilisee : aucune allocation par frame

--[[
    L'amplitude vient du canal audio lui-meme, lu image par image.

    Le mod lisait une enveloppe pre-calculee (envelopes.json, un octet toutes
    les 50 ms). Ici on interroge directement le son en cours : c'est synchrone
    par construction, et il n'y a aucun fichier a generer a cote du WAV.
]]
local function Amplitude()
    local c = T.Channel
    if not IsValid(c) or c:GetState() ~= GMOD_CHANNEL_PLAYING then return 0 end
    c:FFT(FFT, FFT_256)
    local sum = 0
    for i = 1, 24 do sum = sum + (FFT[i] or 0) end
    return math.Clamp(sum * 6, 0, 1)
end

--------------------------------------------------------------------------------
-- La bulle
--------------------------------------------------------------------------------

local shown = {}   -- prealloue

local function DrawBubble(a, cx, cy, time, slide, s)
    if not CV_BUBBLE:GetBool() then return end

    local n = 0
    for i = 1, #a.lines do
        local l = a.lines[i]
        if time >= l.revealAt then
            n = n + 1
            shown[n] = l
        end
    end
    if n == 0 then return end

    -- On ne garde que les quatre dernieres
    local from = math.max(1, n - MAX_LINES + 1)
    local count = n - from + 1

    surface.SetFont("ArkVDM_Line")

    local widest = 0
    for i = from, n do
        local l = shown[i]
        local txt = l.tier and string.upper(l.text) or l.text
        local w = surface.GetTextSize(txt)
        if w > widest then widest = w end
    end

    local lineH   = LINE_H * s
    local pad     = PADDING * s
    local boxW    = widest + 12 * s
    local boxH    = count * lineH + 12 * s - 2 * s
    local right   = cx - BUBBLE_GAP * s
    local top     = cy - boxH * BOX_SCALE / 2
    local left    = right - boxW * BOX_SCALE

    local alpha = math.Clamp(math.Round(slide * 255), 0, 255)

    -- Fond, puis le lisere d'un pixel sur le bord droit
    if CV_BG:GetBool() then
        surface.SetDrawColor(COL_BG.r, COL_BG.g, COL_BG.b, math.Round(alpha * 0.62))
        surface.DrawRect(left, top, boxW * BOX_SCALE, boxH * BOX_SCALE)
        surface.SetDrawColor(COL_EDGE.r, COL_EDGE.g, COL_EDGE.b, math.Round(alpha * 0.45))
        surface.DrawRect(right - 1 * s, top, 1 * s, boxH * BOX_SCALE)
    end

    for i = from, n do
        local l    = shown[i]
        local txt  = l.tier and string.upper(l.text) or l.text
        local since = time - l.revealAt
        local fresh = 1 - math.Clamp(since / FRESH_MS, 0, 1)

        local col
        if l.tier then
            local c = T.TierColor(l.tier)
            col = { c[1], c[2], c[3] }
        elseif fresh > 0.5 then
            col = { COL_NEW.r, COL_NEW.g, COL_NEW.b }
        else
            col = { COL_OLD.r, COL_OLD.g, COL_OLD.b }
        end

        local rowAlpha = math.Round(alpha * (l.tier and 0.75 or 0.95))
        local y = top + (pad + (i - from) * lineH) * BOX_SCALE

        -- ombre portee, comme le drawString(..., true) du mod
        surface.SetTextColor(0, 0, 0, rowAlpha)
        surface.SetTextPos(left + pad * BOX_SCALE + 1, y + 1)
        surface.DrawText(txt)

        surface.SetTextColor(col[1], col[2], col[3], rowAlpha)
        surface.SetTextPos(left + pad * BOX_SCALE, y)
        surface.DrawText(txt)
    end
end

--------------------------------------------------------------------------------
-- Le sous-titre
--------------------------------------------------------------------------------

--[[
    Largeurs mesurees une seule fois, pas a chaque image.

    Elles ne changent que si la resolution bouge, donc on les recalcule
    uniquement dans ce cas. Mesurer six mots par frame dans un HUDPaint serait
    du gaspillage pur.
]]
local function EnsureWidths(a)
    if a._wGen == fontGen then return end
    a._wGen = fontGen

    surface.SetFont("ArkVDM_Sub")
    a.wordW  = a.wordW or {}
    a.spaceW = surface.GetTextSize(" ")

    local sum = 0
    for i = 1, #a.words do
        local w = surface.GetTextSize(a.words[i])
        a.wordW[i] = w
        sum = sum + w
    end
    a.lineW = sum + a.spaceW * math.max(0, #a.words - 1)
end

-- Fait avancer le sous-titre : d'abord le temps 1, puis les mots du temps 2.
local function AdvanceSubtitle(a, time, voice)
    local finVoix = a.total - VOICE_OUT
    if time < VOICE_IN or time > finVoix then return end

    -- Temps 1 : on attend que la voix ait parle PUIS se soit tue.
    if a.phase == 1 then
        if voice >= SUB_LEVEL then
            a.p1Spoke = true
            a.p1Quiet = nil
        elseif a.p1Spoke then
            a.p1Quiet = a.p1Quiet or time
        end

        local fini = (a.p1Quiet and time - a.p1Quiet >= P1_QUIET)
                  or (time - VOICE_IN >= P1_MAX)
        if fini then
            a.phase   = 2
            a.p1Out   = time
            a.p2Start = time + P1_GAP
        end
        return
    end

    if not a.words or a.revealed >= #a.words then return end
    if time < (a.p2Start or VOICE_IN) then return end

    local since = time - (a.lastReveal or a.p2Start or VOICE_IN)

    -- Delai maximal tolerable pour que tout soit affiche avant la fin
    local reste  = #a.words - a.revealed
    local forcer = math.max(0, finVoix - time) / reste

    if (voice >= SUB_LEVEL and since >= SUB_MIN_GAP)
       or since >= SUB_MAX_GAP
       or since >= forcer
    then
        a.revealed   = a.revealed + 1
        a.lastReveal = time
        a.wordAt[a.revealed] = time
    end
end

local function DrawSubtitle(a, time)
    if not CV_SUB:GetBool() then return end

    local finVoix = a.total - VOICE_OUT
    if time < SUB_START or time > finVoix then return end

    -- Fondu court aux deux bouts, comme un sous-titre de serie
    local fade = math.min(
        math.Clamp((time - SUB_START) / SUB_FADE, 0, 1),
        math.Clamp((finVoix - time) / SUB_FADE, 0, 1)
    )
    if fade <= 0.01 then return end

    EnsureWidths(a)

    local outline = math.max(1, math.floor(ScrH() * 0.0022))
    local y       = ScrH() * SUB_Y

    -- Temps 1 : le mot d'ouverture, seul et centre. Il s'efface a la
    -- transition, avant que le reste de la phrase arrive.
    if a.p1Text then
        local aIn  = math.Clamp((time - SUB_START) / SUB_FADE, 0, 1)
        local aOut = a.p1Out and math.Clamp(1 - (time - a.p1Out) / P1_OUT, 0, 1) or 1
        local al   = fade * aIn * aOut
        if al > 0.01 then
            COL_SUB.a     = math.Round(255 * al)
            COL_SUB_OUT.a = math.Round(230 * al)
            draw.SimpleTextOutlined(a.p1Text, "ArkVDM_Sub",
                ScrW() * 0.5, y, COL_SUB,
                TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, outline, COL_SUB_OUT)
        end
    end

    if not a.words or #a.words == 0 then return end

    --[[
        Temps 2. La ligne est tracee depuis un bord gauche FIXE, calcule sur la
        largeur totale : sinon elle se recentrerait a chaque mot et sauterait.
        Chaque mot apparait donc directement a sa place definitive.
    ]]
    local x = ScrW() * 0.5 - a.lineW * 0.5
    for i = 1, #a.words do
        local at = a.wordAt[i]
        if at then
            local wa = math.Clamp((time - at) / WORD_FADE, 0, 1)
            if wa > 0.01 then
                COL_SUB.a     = math.Round(255 * fade * wa)
                COL_SUB_OUT.a = math.Round(230 * fade * wa)
                draw.SimpleTextOutlined(a.words[i], "ArkVDM_Sub", x, y,
                    COL_SUB, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, outline, COL_SUB_OUT)
            end
        end
        x = x + a.wordW[i] + a.spaceW
    end
end

--------------------------------------------------------------------------------
-- Le rendu complet
--------------------------------------------------------------------------------

--[[
    `PostRenderVGUI`, PAS `HUDPaint`.

    `HUDPaint` dessine SOUS les panneaux Derma. Or l'annonce part au moment
    precis ou le joueur vient de tirer son Kekkei Genkai — donc avec le menu de
    reroll grand ouvert devant lui. Il rate exactement l'annonce qui le
    concerne, et c'est la seule qu'il attendait.

    `PostRenderVGUI` passe apres tous les panneaux : l'hologramme se pose
    par-dessus le menu, l'inventaire, la boutique, le tableau des scores.

    LE COUT EST LE MEME. Ce hook tourne aussi une fois par image, et la premiere
    ligne sort en une lecture de table quand rien n'est en cours.
]]
hook.Add("PostRenderVGUI", "ArkVDM_Draw", function()
    if ArkCam and ArkCam.Propre then return end   -- mode propre de l'outil de tournage (ark_tournage)
    local a = T.Current
    if not a then return end          -- sortie en une lecture de table

    local now  = CurTime() * 1000
    local time = now - a.start
    if time > a.total then
        T.Current = nil
        if IsValid(T.Channel) then T.Channel:Stop() end
        T.Channel = nil
        return
    end

    -- Entree rapide (520 ms), sortie calee sur le carillon de fermeture.
    local inT   = math.Clamp(time / SLIDE_MS, 0, 1)
    local outT  = math.Clamp((a.total - time) / (a.slideOut or SLIDE_MS), 0, 1)
    local slide = T.Ease(math.min(inT, outT))
    if slide <= 0.005 then return end

    local s = Scale()

    local restX, restY
    if CV_CENTER:GetBool() then
        restX, restY = ScrW() * 0.5, ScrH() * 0.5
    else
        restX = ScrW() - (MARGIN + CORE) * s
        restY = ScrH() - (MARGIN + CORE) * s
    end

    local cx = Lerp(slide, restX + OFFSET * s, restX)
    local cy = Lerp(slide, restY + OFFSET * s, restY)

    local voice = Amplitude()

    DrawBubble(a, cx, cy, time, slide, s)
    AdvanceSubtitle(a, time, voice)
    DrawSubtitle(a, time)

    --[[
        "build" pilote la taille du noyau. Le mod le laisse a 1 en permanence,
        donc son hologramme ne grandit ni ne retrecit jamais.

        A l'entree il monte vite, a la sortie il suit la courbe de disparition :
        contraction puis ecrasement.
    ]]
    local exitT = 1 - outT
    local build
    if exitT > 0.001 then
        build = T.ExitBuild(exitT)
    else
        build = math.Clamp(inT * 1.4, 0, 1)
    end

    T.BeginAdditive()
    T.RenderCore(cx, cy, CORE * s, time, build, slide, T.TierColor(a.tier), voice, s)
    T.RenderExit(cx, cy, CORE * s, exitT, s)
    T.EndAdditive()
end)

--------------------------------------------------------------------------------
-- Declenchement
--------------------------------------------------------------------------------

function T.Play(nom, kg, tier, sonPath)
    local a = {
        tier     = tier,
        start    = CurTime() * 1000,
        total    = 7000,
        slideOut = CLOSE_MS,
        --[[
            La traduction de ce que dit la voix japonaise, en deux temps :

                情報                       « Information. » seul, puis il s'efface
                <nom>、<KG>を獲得しました    le reste, mot par mot
        ]]
        p1Text   = "Information !",
        subtitle = string.format("%s a éveillé le %s", nom, kg),
        lines = {
            { text = "LA VOIX DU MONDE", revealAt = 0    },
            { text = nom,                revealAt = 900  },
            { text = kg,                 revealAt = 1800, tier = tier },
        },
    }

    -- Decoupe faite une seule fois, pas a chaque image du HUD.
    a.words      = string.Explode(" ", a.subtitle)
    a.revealed   = 0
    a.wordAt     = {}
    a.lastReveal = nil
    a.phase      = 1     -- on commence par « Information. » seul

    if IsValid(T.Channel) then T.Channel:Stop() end
    T.Channel = nil

    if sonPath then
        sound.PlayFile(sonPath, "noblock", function(chan, err, name)
            if not IsValid(chan) then
                MsgC(Color(255, 120, 120), "[ark_vdm] ", color_white,
                    "le son n'a pas pu etre lu : " .. sonPath ..
                    "  (code " .. tostring(err) .. " : " .. tostring(name) .. ")\n")
                return
            end
            T.Channel = chan
            --[[
                La duree reelle du son pilote celle de l'annonce.

                total = duree du son exactement. Comme la sortie dure CLOSE_MS
                et se termine a total, elle commence a (total - CLOSE_MS), donc
                pile au debut du carillon de fermeture.
            ]]
            -- keepTotal : le mode inspection fixe sa propre duree et ne veut pas
            -- que le rappel du son la remplace. Le rappel arrive apres coup.
            local len = chan:GetLength()
            if len and len > 0 and not a.keepTotal then a.total = len * 1000 end
            chan:SetVolume(CV_VOLUME:GetFloat())
            chan:Play()
        end)
    end

    T.Current = a
end

--------------------------------------------------------------------------------
-- Les commandes de test
--
--  LA NOTE DE PORTAGE LES LAISSAIT OUVERTES A TOUS. Sans danger au sens strict
--  — c'est du client pur, aucun `net`, personne d'autre ne voit rien — mais
--  n'importe quel joueur pouvait se faire apparaitre l'hologramme de la plus
--  rare des annonces du serveur. On ferme.
--
--  UNE GARDE CLIENT NE PROUVE RIEN CONTRE UN TRICHEUR : il execute son propre
--  Lua. Elle ne pretend pas resister — elle empeche le joueur ordinaire de
--  tomber dessus, et c'est tout ce qu'on lui demande. Rien de sensible n'est
--  derriere : au pire il se montre une animation a lui-meme.
--------------------------------------------------------------------------------

local function Staff()
    local ply = LocalPlayer()
    if not IsValid(ply) then return false end
    if not ply:IsSuperAdmin() then
        MsgC(Color(255, 196, 106), "[ark_vdm] ", color_white,
            "reserve au staff.\n")
        return false
    end
    return true
end

--[[
    L'annonce normale : coin bas droit, taille du coin.

    On remet explicitement center a 0 et l'echelle a 3 : sinon un passage par
    ark_vdm_center_test laisse l'hologramme au milieu de l'ecran et en taille 5,
    et le test suivant ne ressemble plus a ce que verront les joueurs.
]]
concommand.Add("ark_vdm_test", function(ply, cmd, args)
    if not Staff() then return end
    RunConsoleCommand("ark_vdm_center", "0")
    RunConsoleCommand("ark_vdm_scale", args[2] or "3")
    T.Play("Kazuya Karatachi", "Mokuton", args[1] or "unique", SON_RECU)
end)

-- Diagnostic du son : dit ou ca coince au lieu de rester muet.
concommand.Add("ark_vdm_sound", function()
    if not Staff() then return end
    MsgC(Color(255, 196, 106), "[ark_vdm] ", color_white, "verification du son\n")
    MsgC(color_white, "  chemin        : ", SON_RECU, "\n")
    MsgC(color_white, "  file.Exists   : ", tostring(file.Exists(SON_RECU, "GAME")), "\n")
    MsgC(color_white, "  taille        : ", tostring(file.Size(SON_RECU, "GAME")), " o\n")

    if not file.Exists(SON_RECU, "GAME") then
        MsgC(Color(255, 196, 106),
            "  aucune annonce recue pour l'instant : le fichier n'apparait qu'apres\n" ..
            "  la premiere annonce du serveur.\n")
        return
    end

    sound.PlayFile(SON_RECU, "noblock", function(chan, err, name)
        if IsValid(chan) then
            MsgC(Color(120, 255, 150), "  lecture OK    : ",
                string.format("%.2f s\n", chan:GetLength() or 0))
            chan:SetVolume(CV_VOLUME:GetFloat())
            chan:Play()
            T.Channel = chan
        else
            MsgC(Color(255, 120, 120), "  ECHEC         : code ", tostring(err),
                " (", tostring(name), ")\n")
        end
    end)
end)

concommand.Add("ark_vdm_test_silent", function(ply, cmd, args)
    if not Staff() then return end
    T.Play(args[1] or "Kazuya Karatachi", args[2] or "Mokuton", args[3] or "unique", nil)
end)

--[[
    Inspection : l'hologramme se pose au centre et y reste, sans son.
    L'entree joue normalement, puis rien ne bouge jusqu'a ark_vdm_stop.
]]
concommand.Add("ark_vdm_center_test", function(ply, cmd, args)
    if not Staff() then return end
    RunConsoleCommand("ark_vdm_center", "1")
    RunConsoleCommand("ark_vdm_scale", args[2] or "5")

    -- Avec le son : c'est lui qui fait respirer le noyau, sans lui l'amplitude
    -- reste a zero et l'orbe est fige.
    T.Play(args[3] or "Kazuya Karatachi", args[4] or "Mokuton", args[1] or "unique", SON_RECU)
    if T.Current then
        T.Current.keepTotal = true
        T.Current.total = 3.6e6   -- une heure : il ne repartira pas tout seul
    end

    MsgC(Color(255, 196, 106), "[ark_vdm] ", color_white,
        "hologramme au centre. ark_vdm_scale pour la taille, ark_vdm_stop pour sortir.\n")
end)

concommand.Add("ark_vdm_stop", function()
    if not Staff() then return end
    T.Current = nil
    if IsValid(T.Channel) then T.Channel:Stop() end
    T.Channel = nil
    RunConsoleCommand("ark_vdm_center", "0")
end)


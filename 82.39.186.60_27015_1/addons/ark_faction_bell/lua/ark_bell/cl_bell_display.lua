-- oink.industries
-- lua source: addons/ark_faction_bell/lua/ark_bell/cl_bell_display.lua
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

if not CLIENT then return end

local ActiveBellMessages = {}

-- ─── Feuille d'annonce reutilisable ────────────────────────────────────────
--
-- La cloche n'est plus seule a poser une feuille a l'ecran : l'alerte de
-- barriere passe par le meme rendu, pour que "la barriere sonne" ressemble
-- vraiment a un appel a la cloche et non a une notification de coin d'ecran.
--
-- Le theme est parametrable, mais ses defauts SONT le parchemin d'origine :
-- un appelant qui ne passe pas de theme obtient exactement l'ancien rendu.
ARK_ANNONCE = ARK_ANNONCE or {}

ARK_ANNONCE.THEME_PARCHEMIN = {
    frame  = Color( 94,  70,  40),   -- cadre exterieur
    body1  = Color(210, 195, 158),   -- corps, bord
    body2  = Color(236, 225, 197),   -- corps, centre
    liner  = Color(150, 119,  77),   -- lisere interieur
    corner = Color(120,  92,  52),   -- ornements d'angle
    text   = Color( 48,  34,  18),   -- encre
    title  = Color( 48,  34,  18),   -- encre du titre
}

-- Variante ALERTE : meme papier, encadrement et titre rouge sang. Lisible d'un
-- coup d'oeil comme "ce n'est pas une annonce ordinaire", sans casser l'esthetique.
ARK_ANNONCE.THEME_ALERTE = {
    frame  = Color( 92,  26,  26),
    body1  = Color(206, 184, 158),
    body2  = Color(238, 223, 199),
    liner  = Color(140,  46,  40),
    corner = Color(110,  30,  30),
    text   = Color( 48,  34,  18),
    title  = Color(140,  26,  26),
}

-- Plafond de feuilles affichees en meme temps.
--
-- Une feuille fait pres d'un quart de l'ecran en hauteur : empilees sans
-- limite elles le recouvrent entierement et on ne voit plus le jeu. Constate
-- sur la barriere pendant un raid, ou chaque intrus produisait la sienne.
local MAX_SHEETS = 3

-- Declare AVANT ARK_ANNONCE.Push, qui s'en sert : un `local function` pose plus
-- bas serait lu comme une globale nil au premier coup de cloche (CLAUDE.md §22).
local utf8_upper_map = {
    ["é"] = "É", ["è"] = "È", ["ê"] = "Ê", ["ë"] = "Ë",
    ["à"] = "À", ["â"] = "Â", ["ä"] = "Ä",
    ["î"] = "Î", ["ï"] = "Ï",
    ["ô"] = "Ô", ["ö"] = "Ö",
    ["û"] = "Û", ["ù"] = "Ù", ["ü"] = "Ü",
    ["ç"] = "Ç",
}

local function SafeUpper(str)
    if not str then return "" end
    local s = string.upper(str)
    for k, v in pairs(utf8_upper_map) do
        s = string.gsub(s, k, v)
    end
    return s
end

-- opts : title, subtitle, message, theme, duration, sound, key
--
-- key : identifiant de REMPLACEMENT. Deux annonces de meme cle ne s'empilent
-- pas, la nouvelle prend la place de l'ancienne et relance son minuteur. C'est
-- ce qui empeche une source repetitive (une barriere qui sonne pour chaque
-- intrus) de noyer l'ecran, sans rien enlever a la cloche du village, qui
-- n'utilise pas de cle et continue donc de s'empiler normalement.
function ARK_ANNONCE.Push(opts)
    opts = opts or {}

    local entry = {
        title     = opts.title    or "ANNONCE DU VILLAGE",
        subtitle  = opts.subtitle or "",
        message   = opts.message  or "",
        theme     = opts.theme    or ARK_ANNONCE.THEME_PARCHEMIN,
        key       = opts.key,
        startTime = CurTime(),
        duration  = opts.duration
            or (ARK_BELL_CONFIG and ARK_BELL_CONFIG.DisplayDuration)
            or 10,
    }
    -- Textes en majuscules calcules UNE fois : ils ne changent plus pendant la
    -- vie de la feuille, les refaire a chaque frame (upper + 15 gsub x 3)
    -- etait du travail jete. La mise en page (police, lignes) est memoisee
    -- plus bas, au premier dessin, avec les polices reellement en place.
    entry.upTitle    = SafeUpper(entry.title)
    entry.upSubtitle = SafeUpper(entry.subtitle)
    entry.upMessage  = SafeUpper(entry.message)

    local replaced = false
    if entry.key then
        for i, m in ipairs(ActiveBellMessages) do
            if m.key == entry.key then
                ActiveBellMessages[i] = entry
                replaced = true
                break
            end
        end
    end

    if not replaced then
        table.insert(ActiveBellMessages, entry)
        -- Au-dela du plafond, la plus ancienne cede la place : une annonce
        -- neuve compte toujours plus qu'une qui finit de s'effacer.
        while #ActiveBellMessages > MAX_SHEETS do
            table.remove(ActiveBellMessages, 1)
        end
    end

    if opts.sound ~= false then
        surface.PlaySound(opts.sound or "slayn/arkaia/arkaia_naruto_base/bell_system.wav")
    end
end

net.Receive("ARK_Bell_BroadcastMessage", function()
    local faction     = net.ReadString()
    local senderName  = net.ReadString()
    local senderGrade = net.ReadString()
    local message     = net.ReadString()

    ARK_ANNONCE.Push({
        title    = faction == "Shinobu" and "ANNONCE DU CLAN" or "ANNONCE DU VILLAGE",
        subtitle = senderName .. " (" .. senderGrade .. ")",
        message  = message,
    })
end)

-- Police du titre : Reggae One (licence libre OFL), livree par l'article Workshop 10.
-- Sous Linux une police se demande par son fichier, ailleurs par son nom.
local POLICE = system.IsLinux() and "arkaia_reggae_one.ttf" or "Arkaia Reggae"

local function CreateBellFonts()
    local sw = ScrW()
    surface.CreateFont("ArkBell_Main", {
        font = POLICE,
        size = 32 * (sw / 1920),
        weight = 800,
        antialias = true,
    })
    surface.CreateFont("ArkBell_Sub", {
        font = POLICE,
        size = 22 * (sw / 1920),
        weight = 500,
        antialias = true,
    })
    -- Polices du corps de message, plusieurs tailles : on prend la plus
    -- grande qui rentre, sinon on rapetisse (et la feuille s'agrandit).
    local function mkMsg(name, size)
        surface.CreateFont(name, {
            font = POLICE,
            size = math.floor(size * (sw / 1920)),
            weight = 600,
            antialias = true,
        })
    end
    mkMsg("ArkBell_Msg_L",  28)
    mkMsg("ArkBell_Msg_M",  24)
    mkMsg("ArkBell_Msg_S",  20)
    mkMsg("ArkBell_Msg_XS", 16)
end
CreateBellFonts()
hook.Add("OnScreenSizeChanged", "ArkBell_RefreshMsgFonts", CreateBellFonts)

-- Word-wrap : coupe le texte (par mots) en lignes qui tiennent dans maxW.
local function WrapText(text, font, maxW)
    surface.SetFont(font)
    local lines = {}
    for _, para in ipairs(string.Explode("\n", text)) do
        local line = ""
        for _, word in ipairs(string.Explode(" ", para)) do
            local test = (line == "") and word or (line .. " " .. word)
            if surface.GetTextSize(test) > maxW and line ~= "" then
                lines[#lines + 1] = line
                line = word
            else
                line = test
            end
        end
        lines[#lines + 1] = line
    end
    return lines
end

-- Tailles de police + budget de lignes : on retient la plus grande police
-- dont le rendu wrappe tient dans son budget, sinon la plus petite.
local MSG_FONT_STEPS = {
    { font = "ArkBell_Msg_L",  maxLines = 2 },
    { font = "ArkBell_Msg_M",  maxLines = 3 },
    { font = "ArkBell_Msg_S",  maxLines = 5 },
    { font = "ArkBell_Msg_XS", maxLines = math.huge },
}

local function FitMessage(text, maxW)
    local font, lines = "ArkBell_Msg_XS", nil
    for _, step in ipairs(MSG_FONT_STEPS) do
        lines = WrapText(text, step.font, maxW)
        font  = step.font
        if #lines <= step.maxLines then break end
    end
    return font, lines
end

-- Couleurs scratch du rendu, une par site de dessin (OPTIMISATION.md §2).
-- Les Color du theme sont partagees entre annonces : y ecrire l'alpha ferait
-- clignoter les feuilles voisines au rythme du fondu de la plus recente. On
-- recopie donc r, g, b ET a du theme de CHAQUE feuille dans ces scratch juste
-- avant de la dessiner ; draw.RoundedBox / draw.SimpleText consomment la
-- couleur sur-le-champ, rien n'en garde la reference.
local C_SHADOW = Color(0, 0, 0, 0)
local C_FRAME  = Color(0, 0, 0, 0)
local C_BODY1  = Color(0, 0, 0, 0)
local C_BODY2  = Color(0, 0, 0, 0)
local C_LINER  = Color(0, 0, 0, 0)
local C_CORNER = Color(0, 0, 0, 0)
local C_TEXT   = Color(0, 0, 0, 0)
local C_TITLE  = Color(0, 0, 0, 0)

local function SetScratch(dst, src, alpha)
    dst.r, dst.g, dst.b, dst.a = src.r, src.g, src.b, alpha
end

-- Echelle ecran : facteurs poses une fois par frame, plus de closure par feuille.
-- Meme calcul qu'avant (x * (sw / 1920)) : le facteur est le meme double.
local RXk, RYk = 1, 1
local function RX(x) return x * RXk end
local function RY(y) return y * RYk end

hook.Add("HUDPaint", "ARK_Bell_DrawMessages", function()
    -- 19/12 : sans annonce, rien a dessiner dans aucune des deux branches ; on ne consulte plus le HUD a chaque image.
    if #ActiveBellMessages == 0 then return end
    if ArkHUD and ArkHUD.IsEnabled and ArkHUD.IsEnabled() then
        local y = ArkHUD.AnnouncementStartY()
        for i = #ActiveBellMessages, 1, -1 do
            local entry = ActiveBellMessages[i]
            local elapsed = CurTime()-entry.startTime
            if elapsed >= entry.duration then
                table.remove(ActiveBellMessages, i)
            else
                local alpha = math.Clamp(math.min(elapsed/0.25, (entry.duration-elapsed)/0.6), 0, 1)*255
                y = y + ArkHUD.DrawAnnouncementEntry(entry, y, alpha)
            end
        end
        return
    end
    if not ActiveBellMessages or #ActiveBellMessages == 0 then return end

    local sw, sh = ScrW(), ScrH()
    RXk, RYk = sw / 1920, sh / 1080
    local y = sh * 0.05

    for i = #ActiveBellMessages, 1, -1 do
        local msg = ActiveBellMessages[i]
        local elapsed = CurTime() - msg.startTime

        if elapsed > msg.duration then
            table.remove(ActiveBellMessages, i)
        else

            local fadeTime = 1
            local alpha = 255

            if elapsed < fadeTime then
                alpha = Lerp(elapsed / fadeTime, 0, 255)
            elseif elapsed > (msg.duration - fadeTime) then
                alpha = Lerp((msg.duration - elapsed) / fadeTime, 0, 255)
            end

            local boxW = RX(784)
            local boxX = (sw - boxW) / 2

            local th = msg.theme or ARK_ANNONCE.THEME_PARCHEMIN
            SetScratch(C_FRAME,  th.frame,  alpha)
            SetScratch(C_BODY1,  th.body1,  alpha)
            SetScratch(C_BODY2,  th.body2,  alpha)
            SetScratch(C_LINER,  th.liner,  alpha)
            SetScratch(C_CORNER, th.corner, alpha)
            SetScratch(C_TEXT,   th.text,   alpha)
            SetScratch(C_TITLE,  th.title or th.text, alpha)
            C_SHADOW.a = math.floor(alpha * 0.05)

            -- Message : police choisie (retrecit si long) + wrap a la largeur
            -- interne. Memoise sur la feuille, cle = largeur d'ecran : polices
            -- ArkBell_* et largeur de boite en derivent toutes deux, un changement
            -- de resolution invalide donc tout seul. Calcule au premier dessin
            -- (pas dans Push) pour mesurer avec les polices effectivement en place ;
            -- une feuille remplacee par cle est une entree neuve, jamais perimee.
            if msg._layoutSW ~= sw then
                local font, lines = FitMessage(msg.upMessage or SafeUpper(msg.message), boxW - RX(96))
                surface.SetFont(font)
                local _, lineH = surface.GetTextSize("Ay")
                msg._layoutSW = sw
                msg._font     = font
                msg._lines    = lines
                msg._lineStep = math.floor(lineH * 1.06)
            end
            local msgFont, lines, lineStep = msg._font, msg._lines, msg._lineStep

            -- Hauteur dynamique : la feuille grandit avec le nombre de lignes.
            -- Sans sous-titre, l'en-tete se resserre au lieu de laisser un vide.
            local hasSub = msg.subtitle and msg.subtitle ~= ""
            local topH = hasSub and RY(128) or RY(96)
            local boxH = topH + #lines * lineStep + RY(26)

            -- ── Fond parchemin, dessine en Lua (plus d'image) ──
            local rad = RY(14)
            -- ombre portee douce
            for s = 1, 4 do
                draw.RoundedBox(rad, boxX - RX(s), y + RY(5), boxW + RX(s) * 2, boxH + RY(s), C_SHADOW)
            end
            -- cadre exterieur
            draw.RoundedBox(rad, boxX, y, boxW, boxH, C_FRAME)
            -- corps : bords legerement plus sombres, centre plus clair (profondeur feuille)
            draw.RoundedBox(rad, boxX + RX(4),  y + RY(4),  boxW - RX(8),  boxH - RY(8),  C_BODY1)
            draw.RoundedBox(rad, boxX + RX(14), y + RY(13), boxW - RX(28), boxH - RY(26), C_BODY2)
            -- lisere interieur (double cadre = look notice/parchemin)
            draw.RoundedBox(RY(6), boxX + RX(20), y + RY(19), boxW - RX(40), boxH - RY(38), C_LINER)
            draw.RoundedBox(RY(6), boxX + RX(22), y + RY(21), boxW - RX(44), boxH - RY(42), C_BODY2)
            -- petits ornements aux quatre coins (quatre appels : pas de table par frame)
            local d  = RX(6)
            local cl = boxX + RX(14)
            local cr = boxX + boxW - RX(14)
            local ct = y + RY(14)
            local cb = y + boxH - RY(14)
            draw.RoundedBox(d, cl - d, ct - d, d * 2, d * 2, C_CORNER)
            draw.RoundedBox(d, cl - d, cb - d, d * 2, d * 2, C_CORNER)
            draw.RoundedBox(d, cr - d, ct - d, d * 2, d * 2, C_CORNER)
            draw.RoundedBox(d, cr - d, cb - d, d * 2, d * 2, C_CORNER)

            -- Titre + sous-titre
            draw.SimpleText(msg.upTitle, "ArkBell_Main", sw / 2, y + RY(52),
                C_TITLE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

            if hasSub then
                draw.SimpleText(msg.upSubtitle, "ArkBell_Sub", sw / 2, y + RY(96),
                    C_TEXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end

            -- Corps du message : lignes wrappees, centrees, la feuille s'adapte
            local my = y + topH
            for _, line in ipairs(lines) do
                draw.SimpleText(line, msgFont, sw / 2, my, C_TEXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                my = my + lineStep
            end

            y = y + boxH + RY(15)
        end
    end
end)

print("[Arkaïa Bell] Message display loaded.")


-- oink.industries
-- lua source: addons/lbdh_avions/lua/lbdh_avions/cl_pilote.lua
--[[ LBDH Avions — affichages du pilote. CLIENT.

     Les textes que la base des avions pose à l'écran pendant le vol, dessinés
     avec les primitives de LimuleLib v3 (UI.Text, UI.Font aux tailles sûres 13,
     14, 20 et 24, UI.DrawIcon, tailles en UI.S) :
       - les infos de vol, en haut à gauche : gaz, vitesse, altitude, munitions ;
       - le compteur de vitesse, en bas à droite, et les textes du cadran des gaz.
     Fait le 10/11. Avant : draw.SimpleText et draw.DrawText en Verdana gras
     (polices LFS_FONT et LVS_FONT).

     Ce fichier ne dessine que sur demande : c'est la base des avions
     (lua/entities/lunasflightschool_basescript/cl_hud.lua) qui l'appelle depuis
     les cadres du HUD de LVS, à la place et à la taille que le joueur leur a
     données (touche du menu contextuel, lvs_edit_hud). Sans la lib v3, la base
     garde son dessin d'origine. Le cadran des gaz (cercle et moteur) et le
     viseur gardent leur dessin : seuls les textes changent.

     Les textes sont posés sur le jeu, sans fond : en blanc avec une ombre
     portée (et non dans UI.Colors.Text, pensé pour les surfaces du thème), le
     rouge du surrégime lu dans UI.Colors.Bad au dessin.
     Les sigles THR / IAS / ALT / PRI / SEC sont ceux de la base, inchangés. ]]

local A = LBDH_Avions

-- Texte avec son ombre portée, haut de ligne en y.
local function texte(UI, txt, police, x, y, col, ax)
    local d = math.max(1, UI.S(1))
    UI.Text(txt, police, x + d, y + d, UI.Alpha(color_black, 190 * (col.a or 255) / 255), ax)
    UI.Text(txt, police, x, y, col, ax)
end

--[[ Hauts de ligne d'un grand et d'un petit texte posés sur la même ligne de base, le grand centré à l'œil
     sur cy. Manrope pose sa ligne de base à 78 % de la hauteur de ligne (mesure de la lib, UI.TextCY). ]]
local BASE = 0.78
local function hauts(UI, grande, petite, cy)
    local haut = UI.TextCY(grande, cy)
    local base = haut + UI.LineH(grande) * BASE
    return haut, math.Round(base - UI.LineH(petite) * BASE)
end

-- ---------------------------------------------------------------------------
-- Infos de vol (cadre LVS « LFS Info Text », en haut à gauche par défaut)
-- ---------------------------------------------------------------------------

local PAS, MARGE, PREMIERE = 25, 10, 20  -- entre deux lignes, à gauche, centre de la première ligne

--[[ Place des infos de vol. Leur cadre LVS est par défaut dans le coin haut-gauche, celui du cadre Escadrille :
     les deux se superposaient pendant l'hostilité. Quand le cadre Escadrille est à l'écran et que les infos
     tomberaient dessus, elles se posent juste dessous, calées sur son bord gauche. Ailleurs (cadre déplacé par
     le joueur, hors hostilité, autre métier), elles restent où LVS les met.
     X, Y : place demandée par LVS ; ex, ey : échelle du cadre LVS (1 s'il n'a pas été redimensionné). ]]
function A.PlaceInfosVol(X, Y, ex, ey)
    local bx, by, bw, bh = A.CadreEscadrille()
    if not bx then return X, Y end

    local S = A.UIv3().S
    local x, y = X * ex, Y * ey
    local w, h = S(200) * ex, S(PREMIERE + PAS * 5) * ey
    if x >= bx + bw or x + w <= bx or y >= by + bh or y + h <= by then return X, Y end

    return bx / ex - S(MARGE), (by + bh + S(8)) / ey
end

--[[ Une ligne par mesure : sigle, valeur, unité. pri et sec valent nil sur un avion sans cette arme.
     gaz en %, vitesse en km/h, altitude en m. ]]
function A.DessinerInfosVol(UI, X, Y, gaz, vitesse, altitude, pri, sec)
    local S, C = UI.S, UI.Colors
    local pSigle, pValeur = UI.Font(14, 600), UI.Font(20, 700)
    local blanc, discret = color_white, UI.Alpha(color_white, 200)
    local xs, xv = X + S(MARGE), X + S(58)
    local cy = Y + S(PREMIERE)

    local function ligne(sigle, valeur, unite, col)
        local hv, hs = hauts(UI, pValeur, pSigle, cy)
        valeur = tostring(valeur)
        texte(UI, sigle, pSigle, xs, hs, discret)
        texte(UI, valeur, pValeur, xv, hv, col or blanc)
        if unite then
            texte(UI, unite, pSigle, xv + UI.TextW(valeur, pValeur) + S(4), hs, discret)
        end
        cy = cy + S(PAS)
    end

    ligne("THR", gaz, "%", gaz > 100 and C.Bad or nil)
    ligne("IAS", vitesse, "km/h")
    ligne("ALT", altitude, "m")
    if pri then ligne("PRI", pri) end
    if sec then ligne("SEC", sec) end
end

-- ---------------------------------------------------------------------------
-- Compteur de vitesse et cadran des gaz (cadre LVS « Vehicle Information », en bas à droite)
-- ---------------------------------------------------------------------------

--[[ L'unité à gauche, la vitesse à droite, sur la ligne du cadran (milieu du cadre).
     Le cadre LVS et son cadran ne suivent pas l'échelle de la lib : le point de partage reste à 72 px du bord
     du cadre, comme dans le dessin d'origine, pour que la vitesse ne passe pas sous le cadran à l'échelle 1,5. ]]
local PARTAGE = 72
function A.DessinerVitesse(UI, X, Y, H, kmh)
    local pVitesse, pUnite = UI.Font(24, 700), UI.Font(14, 600)
    local hv, hu = hauts(UI, pVitesse, pUnite, Y + H * 0.5)
    texte(UI, "km/h", pUnite, X + PARTAGE - UI.S(6), hu, UI.Alpha(color_white, 200), TEXT_ALIGN_RIGHT)
    texte(UI, tostring(kmh), pVitesse, X + PARTAGE, hv, color_white)
end

-- Moteur coupé : croix sur le moteur du cadran.
function A.DessinerMoteurCoupe(UI, x, y)
    UI.DrawIcon("x", x, y, 18, color_black, "bold")
end

--[[ Surrégime : le dépassement (« +12% ») sur le moteur du cadran, en noir comme dans le dessin d'origine.
     Le texte déborde un peu du moteur blanc : un liseré blanc le garde lisible sur le jeu. ]]
function A.DessinerSurregime(UI, x, y, pourcent)
    local police = UI.Font(13, 700)
    local txt, haut = "+" .. pourcent .. "%", UI.TextCY(police, y)
    local d = math.max(1, UI.S(1))
    for dx = -d, d, d do
        for dy = -d, d, d do
            if dx ~= 0 or dy ~= 0 then UI.Text(txt, police, x + dx, haut + dy, color_white, TEXT_ALIGN_CENTER) end
        end
    end
    UI.Text(txt, police, x, haut, color_black, TEXT_ALIGN_CENTER)
end


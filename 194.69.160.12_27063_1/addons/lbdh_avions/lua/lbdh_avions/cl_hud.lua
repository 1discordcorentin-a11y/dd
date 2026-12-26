-- oink.industries
-- lua source: addons/lbdh_avions/lua/lbdh_avions/cl_hud.lua
--[[ LBDH Avions — cadre Escadrille (coin haut-gauche). CLIENT.

     Encart réservé aux métiers d'aviation (USAAF et Luftwaffe) : appareils en
     vol, places consommées par les pertes récentes, et temps de réparation
     restant.

     Refait le 10/11 avec les primitives de LimuleLib v3 seulement : boîte, filet
     et barre en UI.RoundRect, pastilles en UI.Dot, textes en UI.Text avec
     UI.Font aux tailles sûres (13, 14, 24), couleurs lues dans UI.Colors au
     dessin, tailles en UI.S (repère 1920x1080). Plus aucun appel à l'ancienne
     lib (v2). Avant : draw.RoundedBox et draw.SimpleText avec les polices et
     les couleurs de la v2, mots en capitales.

     La disposition validée ne change pas : « Escadrille » et la règle (pertes /
     minutes) en haut, le camp dans sa teinte et le nombre d'appareils en vol,
     puis les pastilles des places et l'état à droite, la barre de réparation en
     bas. Les mots sont écrits en casse normale (« Escadrille », « Alliés »).
     Sans la lib v3 : deux lignes de texte du jeu, pour que l'état reste lisible.

     Un pilote ne voit QUE son propre camp — l'état de l'escadrille adverse est
     un renseignement militaire, et le serveur ne le lui envoie même pas.

     Le serveur ne transmet que les horodatages bruts des pertes ; c'est ce
     fichier qui les fait expirer, avec les fonctions partagées de sh_config.
     Le décompte descend donc tout seul, sans un message réseau par seconde, et
     il ne peut pas diverger de la décision du serveur puisque c'est le même
     calcul des deux côtés. ]]

local A = LBDH_Avions

-- Sur LBDH_Avions et non en local : un rechargement à chaud de ce fichier garde l'état déjà reçu.
A.EtatCamp = A.EtatCamp or {
    side = nil, hud = true, active = true,
    max = 2, window = 10, aloft = 0, losses = {},
}
local state = A.EtatCamp

net.Receive("lbdh_avions_camps", function()
    state.side   = net.ReadString()
    state.hud    = net.ReadBool()
    state.active = net.ReadBool()
    state.max    = net.ReadUInt(6)
    state.window = net.ReadUInt(8)
    state.aloft  = net.ReadUInt(6)

    local n, losses = net.ReadUInt(4), {}
    for i = 1, n do losses[i] = net.ReadFloat() end
    state.losses = losses
end)

-- ---------------------------------------------------------------------------
-- LimuleLib v3
-- ---------------------------------------------------------------------------

--[[ La lib v3 (Limule.UI) si elle a démarré et porte ce dont les affichages de
     l'addon se servent, sinon nil : chaque affichage a alors son repli. Lu à
     chaque dessin (quelques accès de table) : la lib peut finir de démarrer
     après ce fichier. Les couleurs sont lues dans UI.Colors au moment de
     dessiner, jamais copiées ici. ]]
local composants
function A.UIv3()
    local L = Limule
    if not L or not L.Booted or L.BootError then return nil end
    local UI = L.UI
    if composants ~= UI then
        if not (UI and UI.Colors and UI.Colors.Accent and UI.RoundRect and UI.Dot and UI.Font and UI.S
            and UI.Text and UI.TextW and UI.LineH and UI.TextCY and UI.Mix and UI.Alpha and UI.DrawIcon) then
            return nil
        end
        composants = UI
    end
    return UI
end

-- ---------------------------------------------------------------------------
-- Thème
-- ---------------------------------------------------------------------------

-- Teintes de camp du F4, pour que le cadre parle la même langue que le menu.
local FALLBACK_TINT = { US = Color(93, 106, 62), ALL = Color(142, 64, 52) }
local GRIS = Color(200, 200, 200)

local function campTint(side)
    local sides = LBDH and LBDH.F4 and LBDH.F4.Config and LBDH.F4.Config.Sides
    local info = istable(sides) and sides[side] or nil
    if istable(info) and IsColor(info.tint) then return info.tint end
    return FALLBACK_TINT[side] or GRIS
end

-- ---------------------------------------------------------------------------
-- Visibilité
-- ---------------------------------------------------------------------------

--[[ Les métiers d'aviation se reconnaissent à leur régiment ("USAAF – IX
     Tactical Air Command", "Luftwaffe – Luftflotte 3"). On cherche le mot et
     non la chaîne entière : renommer le suffixe, ou remplacer le tiron par un
     tiret ordinaire, ne doit pas faire disparaître le cadre en silence. ]]
local function isAviationJob(ply)
    local job = RPExtraTeams and RPExtraTeams[ply:Team()]
    local regiment = job and job.regiment
    if not isstring(regiment) then return false end

    regiment = string.lower(regiment)
    return regiment:find("usaaf", 1, true) ~= nil
        or regiment:find("luftwaffe", 1, true) ~= nil
end

local cvHUD = GetConVar("cl_drawhud")

local function shouldDraw()
    if not (state.side and state.hud and state.active) then return false end
    -- le moteur n'appelle déjà plus HUDPaint à cl_drawhud 0 ; le test couvre aussi un appel venu d'ailleurs
    if cvHUD and not cvHUD:GetBool() then return false end

    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:Alive() then return false end
    if not isAviationJob(ply) then return false end

    -- crochet commun aux affichages du coin de l'écran : un addon (lbdh_reanimation) peut le libérer.
    -- C'est un nom de crochet, pas un appel à l'ancienne lib.
    return hook.Run("LimuleLib.HUD.Masquer", ply) ~= true
end

-- ---------------------------------------------------------------------------
-- Dessin
-- ---------------------------------------------------------------------------

-- Place et taille du cadre (repère 1920x1080). Hauteur fixe, barre de réparation tracée ou non : sinon
-- l'encart sauterait à chaque fois qu'une place se libère.
local function cadre(UI)
    local S = UI.S
    return S(28), S(28), S(290), S(140)
end

--[[ Rectangle du cadre s'il est à l'écran en ce moment (x, y, largeur, hauteur), sinon nil. Les infos de vol du
     pilote (cl_pilote.lua) s'en servent pour se poser dessous : les deux affichages tiennent le même coin. ]]
function A.CadreEscadrille()
    local UI = A.UIv3()
    if not UI or not shouldDraw() then return nil end
    return cadre(UI)
end

-- Au-delà, une rangée de pastilles devient illisible : on bascule sur un simple « 3 / 12 places ».
local MAX_PASTILLES = 6

--[[ Dernière ligne du cadre : les places du camp à gauche, l'état à droite.
     Une pastille par place, pleine si une perte récente l'occupe. Si les pastilles et l'état ne tiennent pas
     côte à côte, l'état se serre d'un cran (13 au lieu de 14) ; s'ils ne tiennent toujours pas, ou au-delà de
     six places, le compte s'écrit en chiffres (« 6 / 6 places »).
     `gabarit` est le texte d'état le plus large de la situation : pendant une réparation, le décompte le plus
     long de la fenêtre. Sans lui, la ligne changerait de forme à chaque minute ronde (« 9 min » est plus court
     que « 9 min 23 s »). ]]
local function dessinerPlaces(UI, gauche, droite, cy, used, slots, tint, label, tone, gabarit)
    local S, C = UI.S, UI.Colors
    local p14, p13 = UI.Font(14, 600), UI.Font(13, 600)
    local libre14 = droite - gauche - S(12) - math.max(UI.TextW(gabarit, p14), UI.TextW(label, p14))
    local libre13 = droite - gauche - S(12) - math.max(UI.TextW(gabarit, p13), UI.TextW(label, p13))

    local taille, pas = S(14), S(22)
    local largeur = (slots - 1) * pas + taille
    local pEtat

    if slots <= MAX_PASTILLES and largeur <= libre13 then
        pEtat = largeur <= libre14 and p14 or p13
        -- place libre : un gris un cran au-dessus de la boîte, pour que les places se comptent d'un coup d'œil
        local vide = UI.Mix(C.Surface3, C.Text2, 0.25)
        for i = 1, slots do
            UI.Dot(gauche + taille / 2 + (i - 1) * pas, cy, taille, i <= used and tint or vide)
        end
    else
        local texte = used .. " / " .. slots .. " places"
        pEtat = UI.TextW(texte, p14) <= libre14 and p14 or p13
        UI.Text(texte, p14, gauche, UI.TextCY(p14, cy), used >= slots and tint or C.Text2)
    end

    UI.Text(label, pEtat, droite, UI.TextCY(pEtat, cy), tone, TEXT_ALIGN_RIGHT)
end

local function dessiner(UI, losses, wait, window)
    local S, C = UI.S, UI.Colors
    local side = state.side
    local x, y, w, h = cadre(UI)
    local rayon = S(10)

    -- la teinte du camp (olive, brique) est sombre : éclaircie vers le texte du thème pour se lire sur la boîte
    local tint = UI.Mix(campTint(side), C.Text, 0.3)

    UI.RoundRect(x, y, w, h, rayon, C.Line)
    UI.RoundRect(x + 1, y + 1, w - 2, h - 2, rayon - 1, C.Surface1)

    local pad = S(18)
    local gauche, droite = x + pad, x + w - pad

    -- « Escadrille » et la règle en vigueur
    local pTitre, pRegle = UI.Font(14, 700), UI.Font(13, 500)
    local cy = y + S(28)
    UI.Text("Escadrille", pTitre, gauche, UI.TextCY(pTitre, cy), C.Accent)
    UI.Text(state.max .. " pertes / " .. state.window .. " min", pRegle, droite, UI.TextCY(pRegle, cy),
        C.Text2, TEXT_ALIGN_RIGHT)

    -- le camp et ses appareils en vol
    local pCamp, pVol = UI.Font(24, 700), UI.Font(14, 600)
    cy = y + S(61)
    UI.Text(A.CampLabel(side), pCamp, gauche, UI.TextCY(pCamp, cy), tint)
    UI.Text(state.aloft .. " en vol", pVol, droite, UI.TextCY(pVol, cy + S(2)), C.Text, TEXT_ALIGN_RIGHT)

    -- places et état
    local label, tone, gabarit
    if wait then
        label, tone = "Réparation · " .. A.HumanTime(wait), C.Warn
        gabarit = "Réparation · " .. A.HumanTime(window - 1)
    else
        label, tone = "Prêt au décollage", C.Ok
        gabarit = label
    end
    local slots = math.max(state.max, 1)
    dessinerPlaces(UI, gauche, droite, y + S(96), math.min(#losses, slots), slots, tint, label, tone, gabarit)

    -- barre de réparation : se remplit à mesure que la place se libère
    if wait then
        local by, bh = y + S(114), S(4)
        local fait = 1 - math.Clamp(wait / window, 0, 1)
        UI.RoundRect(gauche, by, droite - gauche, bh, bh, C.Surface3)
        if fait > 0 then
            UI.RoundRect(gauche, by, math.max(bh, (droite - gauche) * fait), bh, bh, tone)
        end
    end
end

-- Sans LimuleLib v3 : l'état sur deux lignes, police du jeu. À bord, sous les infos de vol de la base
-- (cinq lignes dans ce même coin, elles aussi en repli).
local function dessinerSansLib(losses, wait)
    local x, y = 28, LocalPlayer():InVehicle() and 150 or 28
    draw.SimpleTextOutlined("Escadrille " .. A.CampLabel(state.side) .. " · " .. state.aloft .. " en vol",
        "Trebuchet24", x, y, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, 1, color_black)
    draw.SimpleTextOutlined(wait and ("Réparation · " .. A.HumanTime(wait)) or "Prêt au décollage",
        "Trebuchet18", x, y + 28, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, 1, color_black)
end

hook.Add("HUDPaint", "lbdh_avions_hud_escadrille", function()
    if not shouldDraw() then return end

    local window = math.max(1, state.window * 60)
    local losses = A.PruneLosses(state.losses, window)
    local wait = A.CampWait(losses, state.max, window)

    local UI = A.UIv3()
    if UI then dessiner(UI, losses, wait, window) else dessinerSansLib(losses, wait) end
end)


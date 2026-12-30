-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/autorun/client/cl_yamanaka_sonde.lua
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

-- Sonde Mentale — mise en scene client.
--
-- QUATRE TEMPS, deux points de vue :
--
--   1. PROJECTION (lanceur)  la vue quitte son corps et fonce vers le crane de
--                            la cible. Elle s'ecrase sur lui, le champ s'ouvre,
--                            et tout devient noir.
--   2. ENGLOUTISSEMENT (cible) une sphere d'encre nait devant elle et fond
--                            dessus. Elle grossit jusqu'a l'avaler ; le monde
--                            se referme par les bords.
--   3. ESPACE MENTAL (les deux) une scene 3D entierement synthetique : le
--                            cerveau de la cible, construit en Lua, flotte au
--                            centre. Le lanceur orbite autour et le touche
--                            region par region. La cible le voit AU-DESSUS
--                            d'elle et se debat.
--   4. REMONTEE (les deux)   l'encre s'ecoule, la scene se retire, la camera
--                            revient a sa place en fondu.
--
-- COMMENT C'EST DESSINE :
--   Tout passe par UN hook `DrawOverlay`, comme le plan d'ecran du sceau de
--   barriere. C'est le dernier hook de rendu du jeu : rien ne peut passer
--   par-dessus, et l'ordre non deterministe des HUDPaint ne peut pas nous
--   couper. Le hook est POSE a l'ouverture et RETIRE a la fermeture — il n'y a
--   aucun cout quand la technique dort (OPTIMISATION.md §1).
--
--   La scene 3D est rendue dans un `cam.Start3D` explicite ouvert dans ce hook,
--   precede d'un `render.ClearDepth()` : on repart d'une profondeur vierge, le
--   monde reel n'existe plus, et la camera de l'espace mental n'a aucun rapport
--   avec celle du jeu.
--
-- CE QUI N'EST PAS ICI : aucune decision. Le client dessine ce que le serveur
-- lui dit, et n'envoie que trois intentions (toucher / parler / remonter).
-- ───────────────────────────────────────────────────────────────

if not CLIENT then return end

ARK_SONDE_CL = ARK_SONDE_CL or {}
local CL = ARK_SONDE_CL

-- L'ordre alphabetique de autorun/client/ nous garantit que cl_ark_mindmesh est
-- deja charge — mais on ne PARIE pas dessus : un fichier ajoute demain, un
-- rechargement partiel, et l'upvalue resterait nil pour toujours. On le
-- re-resout a chaque ouverture (regle « ordre de chargement autorun »).
local MM = ARK_MINDMESH

local HOOK_DRAW  = "ZZZ_ArkSonde_Overlay"
local HOOK_PP    = "ZZZ_ArkSonde_PostProcess"
local HOOK_BIND  = "ArkSonde_BlockBinds"
local HOOK_ESC   = "ArkSonde_Echap"
local HOOK_NET   = "ArkSonde_Filet"

-- Le plan de scan repose sur les plans de coupe utilisateur, dont le nombre est
-- limite par le materiel (deux sur DX9). Convar de repli : si un poste rend la
-- tranche de travers, la scene reste jouable sans avoir a patcher.
local cvScan = CreateClientConVar("ark_sonde_scan", "1", true, false,
    "Plan de scan volumetrique dans l'espace mental de la Sonde Yamanaka.")

-- ───────────────────────────────────────────────────────────────
-- Constantes de scene
-- ───────────────────────────────────────────────────────────────
local BRAIN_POS   = Vector(0, 0, 0)     -- origine de l'espace mental
local BRAIN_SCALE = 34                  -- unites monde pour 1.0 de maillage

local SCENE_FOV = 78   -- champ HORIZONTAL ; AimRay en depend, ne pas diverger

local ORBIT_MIN, ORBIT_MAX = 62, 190
local ORBIT_DEF = 108

-- Point de vue de la CIBLE : elle est en dessous, le cerveau la surplombe.
-- C'est litteralement sa propre tete ouverte au-dessus d'elle.
local CIBLE_EYE = Vector(0, -46, -74)

local COL_VIOLET   = Color(168, 106, 226)
local COL_VIOLET_D = Color( 72,  34, 108)
local COL_GOLD     = Color(236, 186,  92)
local COL_CYAN     = Color( 96, 220, 236)
local COL_RED      = Color(232,  78,  72)
local COL_TEXT     = Color(234, 228, 244)
local COL_DIM      = Color(146, 136, 164)
local COL_BLACK    = Color(0, 0, 0, 255)

-- Couleurs scratch : UNE par site de dessin, mutee en place, jamais partagee
-- entre deux effets (OPTIMISATION.md §2).
local sc_plate  = Color(0, 0, 0, 255)
local sc_ink    = Color(0, 0, 0, 255)
local sc_rim    = Color(255, 255, 255, 255)
local sc_node   = Color(255, 255, 255, 255)
local sc_word   = Color(255, 255, 255, 255)
local sc_gauge  = Color(255, 255, 255, 255)
local sc_txt    = Color(255, 255, 255, 255)
local sc_arrow  = Color(255, 255, 255, 255)
local sc_hilite = Color(255, 255, 255, 255)
local sc_pres   = Color(255, 255, 255, 255)
local sc_flash  = Color(255, 255, 255, 255)

-- Repli du reticule, hoiste : une table litterale ici serait une allocation
-- par frame pendant toute la plongee (OPTIMISATION.md §2).
local COL_RETICULE = { 200, 190, 220 }

-- Une valeur trop longue (une liste de natures, un nom RP a rallonge) doit etre
-- COUPEE : draw.SimpleText ne retrecit pas, il deborde de la carte.
local _clipCache = {}

local function UI_Clip(txt, font, maxW)
    local cle = font .. "\1" .. txt .. "\1" .. math.floor(maxW)
    local hit = _clipCache[cle]
    if hit then return hit end

    surface.SetFont(font)
    local out = txt
    if surface.GetTextSize(txt) > maxW then
        while #out > 1 and surface.GetTextSize(out .. "...") > maxW do
            out = string.sub(out, 1, #out - 1)
        end
        out = out .. "..."
    end

    _clipCache[cle] = out
    return out
end

local MAT_GLOW  = Material("sprites/light_glow02_add")
local MAT_BLUR  = Material("pp/blurscreen")

-- Tables de post-process HOISTEES par site : mat_colourmodify garde les cles
-- d'un appel a l'autre, une table partagee ferait heriter les valeurs d'un
-- autre effet (OPTIMISATION.md §2).
local PP_INTRO = {
    [ "$pp_colour_addr" ] = 0, [ "$pp_colour_addg" ] = 0, [ "$pp_colour_addb" ] = 0,
    [ "$pp_colour_brightness" ] = 0, [ "$pp_colour_contrast" ] = 1,
    [ "$pp_colour_colour" ] = 1, [ "$pp_colour_mulr" ] = 0,
    [ "$pp_colour_mulg" ] = 0, [ "$pp_colour_mulb" ] = 0,
}

-- ───────────────────────────────────────────────────────────────
-- Polices
-- ───────────────────────────────────────────────────────────────
-- Noms PREFIXES et uniques. `surface.CreateFont` ecrit dans un espace de noms
-- partage par tout le serveur : le dernier addon charge gagne, en silence.
-- Emprunter "ArkJutsu_Title" nous exposerait a voir un autre addon redefinir
-- notre typo (c'est exactement ce qui est arrive a quatre addons du depot).
local F_TITLE, F_H1, F_BODY, F_SMALL, F_NUM, F_TINY =
    "ArkSonde_Title", "ArkSonde_H1", "ArkSonde_Body", "ArkSonde_Small", "ArkSonde_Num", "ArkSonde_Tiny"
local F_H2 = "ArkSonde_H2"

local function BuildFonts()
    local s = math.max(0.6, ScrH() / 1080)
    surface.CreateFont(F_TITLE, { font = "Chinese Rocks Rg", extended = true, size = math.floor(46 * s), weight = 500, antialias = true })
    surface.CreateFont(F_H1,    { font = "Chinese Rocks Rg", extended = true, size = math.floor(28 * s), weight = 500, antialias = true })
    surface.CreateFont(F_H2,    { font = "Chinese Rocks Rg", extended = true, size = math.floor(21 * s), weight = 500, antialias = true })
    surface.CreateFont(F_BODY,  { font = "Poppins",          extended = true, size = math.floor(19 * s), weight = 500, antialias = true })
    surface.CreateFont(F_SMALL, { font = "Poppins",          extended = true, size = math.floor(16 * s), weight = 500, antialias = true })
    surface.CreateFont(F_TINY,  { font = "Poppins",          extended = true, size = math.floor(13 * s), weight = 600, antialias = true })
    surface.CreateFont(F_NUM,   { font = "Chakra Petch",     extended = true, size = math.floor(34 * s), weight = 700, antialias = true })
end
BuildFonts()
hook.Add("OnScreenSizeChanged", "ArkSonde_Fonts", BuildFonts)

local function S(v) return math.max(1, math.floor(v * (ScrH() / 1080))) end

-- ───────────────────────────────────────────────────────────────
-- Easings et petits helpers
-- ───────────────────────────────────────────────────────────────
local function easeOutCubic(t) t = t - 1 return t * t * t + 1 end
local function easeInCubic(t)  return t * t * t end
local function easeOutBack(t)
    local c1, c3 = 1.70158, 2.70158
    t = t - 1
    return 1 + c3 * t * t * t + c1 * t * t
end
local function smooth(t) t = math.Clamp(t, 0, 1) return t * t * (3 - 2 * t) end

-- Pool de tables de polygones : zero allocation par frame.
local WPOOL = {}
local function GetPoly(n)
    local p = WPOOL[n]
    if not p then
        p = {}
        for i = 1, n do p[i] = { x = 0, y = 0 } end
        WPOOL[n] = p
    end
    return p
end

local function SetCol(sc, base, a)
    sc.r, sc.g, sc.b, sc.a = base.r, base.g, base.b, a or base.a
    return sc
end

local function TextS(txt, font, x, y, col, ax, ay)
    surface.SetFont(font)
    draw.SimpleText(txt, font, x + 2, y + 2, COL_BLACK, ax, ay)
    draw.SimpleText(txt, font, x, y, col, ax, ay)
end

-- ───────────────────────────────────────────────────────────────
-- Etat client
-- ───────────────────────────────────────────────────────────────
-- GLOBAL et non local : un lua_refresh en pleine plongee doit retrouver l'etat
-- courant, sinon le hook reinstalle dessine une scene vide et le joueur reste
-- devant un ecran noir dont plus rien ne peut le sortir.
ARK_SONDE_CL_STATE = ARK_SONDE_CL_STATE or {}
local S_ = ARK_SONDE_CL_STATE

local PHASE_NONE, PHASE_INTRO, PHASE_SCAPE, PHASE_OUTRO = 0, 1, 2, 3

local function ResetState()
    -- Detruire AVANT de perdre la reference : un EditablePanel passe par
    -- MakePopup garde le clavier et le curseur. Le lacher a nil en laisserait
    -- un fantome plein ecran que plus personne ne peut fermer.
    if IsValid(S_.saisie) then S_.saisie:Remove() end

    S_.phase      = PHASE_NONE
    S_.lanceur    = false
    S_.autre      = NULL
    S_.introDur   = 1.5
    S_.outroDur   = 1.4
    S_.duree      = 40
    S_.mental     = 0
    S_.mentalMax  = 100
    S_.resist     = 0
    S_.restant    = 0
    S_.baillon    = 0
    S_.hover      = nil
    S_.hoverT     = 0
    S_.acte       = nil        -- { region, label, t }
    S_.acteEnAttente = nil
    S_.reveal     = nil
    S_.question   = nil
    S_.couts      = S_.couts or {}
    S_.orbitDist  = ORBIT_DEF
    S_.orbYaw     = 35
    S_.orbPitch   = 14
    S_.aimX       = 0
    S_.aimY       = 0
    S_.prevEaY    = nil
    S_.prevEaP    = nil
    S_.hoverNext  = 0
    S_.apercu     = false
    S_.shake      = 0
    S_.flash      = 0
    S_.terreur    = 0
    S_.clock      = 0
    S_.scapeT0    = 0
    S_.phaseT0    = 0
    S_.lastReal   = RealTime()
    S_.scanT      = 0
    S_.voixT      = -99
    S_.prevMouse  = false
    S_.saisie     = nil
    S_.saisieEnAttente = nil

    -- VIDER et non « reutiliser si presente » : une plongee precedente laissait
    -- sinon son journal, ses paroles et ses impulsions vivantes en place, et la
    -- suivante s'ouvrait sur les phrases de la victime d'avant.
    S_.journal    = {}
    S_.mots       = {}
    S_.impulsions = {}
    S_.qte        = { seq = {}, progress = 0, event = 0, eventAt = 0 }
    for i = 1, 8 do S_.couts[i] = 0 end
end
if S_.phase == nil then ResetState() end

-- ───────────────────────────────────────────────────────────────
-- Journal et paroles flottantes
-- ───────────────────────────────────────────────────────────────
local JOURNAL_MAX = 7

local function PushJournal(txt, col, marque)
    local j = S_.journal
    j[#j + 1] = { txt = txt, col = col, t = S_.clock, marque = marque }
    while #j > JOURNAL_MAX do table.remove(j, 1) end
end

-- Parole flottante DANS la scene, a cote de celui qui parle. Pool fixe : une
-- allocation par phrase serait imperceptible, mais le pool garantit qu'un
-- joueur qui spamme ne fait pas grossir la table indefiniment.
local MOTS_MAX = 6
local function PushMot(txt, lanceur)
    local m = S_.mots
    for i = 1, MOTS_MAX do
        if not m[i] or not m[i].actif then
            m[i] = m[i] or {}
            m[i].actif, m[i].txt, m[i].lanceur, m[i].t = true, txt, lanceur, S_.clock
            return
        end
    end
    -- Pool plein : on recycle le plus ancien.
    local oldest, oi = math.huge, 1
    for i = 1, MOTS_MAX do
        if m[i].t < oldest then oldest, oi = m[i].t, i end
    end
    m[oi].actif, m[oi].txt, m[oi].lanceur, m[oi].t = true, txt, lanceur, S_.clock
end

-- ───────────────────────────────────────────────────────────────
-- Impulsions synaptiques
-- ───────────────────────────────────────────────────────────────
-- Une impulsion parcourt une arete du reseau puis saute sur une arete voisine.
-- Pool fixe, reactivation plutot qu'allocation.
local IMP_MAX = 22

local function SpawnImpulsion(edgeIdx, vitesse, col, force)
    local data = MM and MM.Get and MM.Get()
    if not data or #data.edges == 0 then return end

    local p = S_.impulsions
    local slot
    for i = 1, IMP_MAX do
        if not p[i] or not p[i].actif then slot = i break end
    end
    if not slot then
        if not force then return end
        slot = math.random(1, IMP_MAX)
    end

    p[slot] = p[slot] or {}
    local imp = p[slot]
    imp.actif = true
    imp.edge  = edgeIdx or math.random(1, #data.edges)
    imp.t     = 0
    imp.speed = vitesse or (1.4 + math.random() * 1.8)
    imp.saut  = math.random(2, 5)         -- nombre d'aretes avant extinction
    imp.r, imp.g, imp.b = col and col.r or 190, col and col.g or 235, col and col.b or 255
end

-- Explosion d'impulsions depuis une region : c'est la reponse visuelle d'un
-- acte. On part des noeuds de la region touchee, pas d'aretes au hasard.
-- Aretes retenues par region, calculees a la PREMIERE utilisation puis
-- gardees : un acte est un evenement rare, mais le tri de repli ci-dessous
-- n'a aucune raison d'etre refait a chaque fois.
local BURST_CACHE = {}

local function BurstEdges(data, regionId)
    local cached = BURST_CACHE[regionId]
    if cached then return cached end

    local out = {}
    for i, e in ipairs(data.edges) do
        local nd = data.nodes[e[1]]
        if nd and nd.region == regionId then out[#out + 1] = i end
    end

    -- Les noeuds synaptiques sont preleves sur la surface du CORTEX : ils ne
    -- portent donc que ses quatre regions. Broca, l'amygdale, le cervelet et le
    -- tronc n'en avaient aucun — et c'etaient justement les quatre actes les
    -- plus violents qui restaient visuellement muets. Repli : les aretes les
    -- plus proches du centre de la region.
    if #out == 0 then
        local reg = data.regions[regionId]
        if not reg then return out end

        local rang = {}
        for i, e in ipairs(data.edges) do
            local nd = data.nodes[e[1]]
            if nd then rang[#rang + 1] = { i, nd.pos:DistToSqr(reg.center) } end
        end
        table.sort(rang, function(a, b) return a[2] < b[2] end)

        for i = 1, math.min(16, #rang) do out[i] = rang[i][1] end
    end

    BURST_CACHE[regionId] = out
    return out
end

local function BurstRegion(regionId, col)
    local data = MM and MM.Get and MM.Get()
    if not data then return end

    local candidats = BurstEdges(data, regionId)
    if #candidats == 0 then return end

    for _ = 1, math.min(10, #candidats) do
        SpawnImpulsion(candidats[math.random(1, #candidats)], 2.4 + math.random() * 2.0, col, true)
    end
end

local function UpdateImpulsions(dt)
    local data = MM and MM.Get and MM.Get()
    if not data or #data.edges == 0 then return end

    local p = S_.impulsions
    local vivantes = 0

    for i = 1, IMP_MAX do
        local imp = p[i]
        if imp and imp.actif then
            imp.t = imp.t + dt * imp.speed
            while imp.t >= 1 do
                imp.t = imp.t - 1
                imp.saut = imp.saut - 1
                if imp.saut <= 0 then
                    imp.actif = false
                    break
                end
                -- Saut vers une arete qui PARTAGE un sommet : l'impulsion doit
                -- avoir l'air de circuler, pas de teleporter.
                local cur = data.edges[imp.edge]
                local cible = cur and cur[2]
                local trouve = nil
                if cible then
                    for k = 1, 6 do
                        local cand = math.random(1, #data.edges)
                        if data.edges[cand][1] == cible then trouve = cand break end
                    end
                end
                imp.edge = trouve or math.random(1, #data.edges)
            end
            if imp.actif then vivantes = vivantes + 1 end
        end
    end

    -- Entretien : l'esprit ne s'arrete jamais de penser. On maintient un fond
    -- d'activite constant, plus dense quand la cible resiste.
    local vise = 6 + math.floor(S_.resist / 100 * 6)
    if vivantes < vise and math.random() < 0.35 then SpawnImpulsion() end
end

-- ───────────────────────────────────────────────────────────────
-- Camera de l'espace mental
-- ───────────────────────────────────────────────────────────────
-- Le joueur est FIGE cote serveur, mais sa souris continue de tourner ses
-- angles de vue. On s'en sert comme d'un joystick : c'est instantane (local,
-- aucun aller-retour reseau), c'est le geste que le joueur connait deja, et ca
-- evite un curseur souris qui aurait vole le clavier au jeu.
-- SEPARER LA VISEE DE L'ORBITE. C'est le point le plus important de tout le
-- fichier, et la premiere version se trompait :
--
--   Une camera orbitale regarde TOUJOURS le centre de son sujet. Le rayon
--   passant par le reticule passe donc toujours par l'origine du cerveau, et
--   le lanceur ne peut designer QUE ce qui se trouve sur cet axe. Il croyait
--   viser, il ne faisait que changer son angle d'approche.
--
-- Ici : la souris deplace un RETICULE sur l'ecran, camera immobile. Le rayon
-- est reconstruit a la main depuis le repere de la camera et la position ecran
-- du reticule (gui.ScreenToVector ne sert a rien : il projette avec la vue du
-- JEU, pas avec la notre). Clic droit maintenu = tourner autour du cerveau.
local AIM_LIMIT = 0.78    -- fraction de demi-ecran ou le reticule peut aller
local AIM_SENS  = 0.030   -- fraction de demi-ecran par degre de souris

local _camPos = Vector()
local _camAng = Angle()
local _camFwd = Vector()
local _camRgt = Vector()
local _camUp  = Vector()

local function ComputeCamera()
    local ply = LocalPlayer()
    if not IsValid(ply) then return _camPos, _camAng end

    local ea = ply:EyeAngles()

    if S_.lanceur then
        -- Delta de souris, pas angle absolu : sinon la camera serait clouee a
        -- l'orientation du corps, qui n'a aucun sens ici.
        if not S_.prevEaY then S_.prevEaY, S_.prevEaP = ea.y, ea.p end
        local dy = math.AngleDifference(ea.y, S_.prevEaY)
        local dp = ea.p - S_.prevEaP
        S_.prevEaY, S_.prevEaP = ea.y, ea.p

        if input.IsMouseDown(MOUSE_RIGHT) then
            S_.orbYaw   = S_.orbYaw + dy
            S_.orbPitch = math.Clamp(S_.orbPitch + dp, -78, 78)
        else
            -- Le lacet croit vers la GAUCHE en Source : souris a droite = dy
            -- negatif, donc le reticule doit aller a droite.
            S_.aimX = math.Clamp(S_.aimX - dy * AIM_SENS, -AIM_LIMIT, AIM_LIMIT)
            S_.aimY = math.Clamp(S_.aimY + dp * AIM_SENS, -AIM_LIMIT, AIM_LIMIT)
        end

        local d   = S_.orbitDist
        local rad = math.rad(S_.orbPitch)
        local hor = math.cos(rad) * d
        _camPos.x = BRAIN_POS.x - math.cos(math.rad(S_.orbYaw)) * hor
        _camPos.y = BRAIN_POS.y - math.sin(math.rad(S_.orbYaw)) * hor
        _camPos.z = BRAIN_POS.z + math.sin(rad) * d

        _camAng.p, _camAng.y, _camAng.r = S_.orbPitch, S_.orbYaw, 0
    else
        -- La cible ne choisit pas son angle : elle est allongee sous son propre
        -- cerveau. On lui laisse une parallaxe limitee, juste assez pour que la
        -- scene reagisse a elle et ne soit pas une image morte.
        local px = math.Clamp(ea.y, -180, 180) / 180
        local py = math.Clamp(ea.p, -80, 80) / 80

        _camPos.x = CIBLE_EYE.x + px * 16
        _camPos.y = CIBLE_EYE.y + py * 8
        _camPos.z = CIBLE_EYE.z

        local look = Vector(BRAIN_POS.x - _camPos.x, BRAIN_POS.y - _camPos.y, BRAIN_POS.z - _camPos.z)
        local a = look:Angle()
        _camAng.p, _camAng.y, _camAng.r = a.p, a.y, 0
    end

    -- Tremblement : un scalaire qui decroit, applique en offset. Pas de matrice
    -- pour ca (UI_AVANCEE §4).
    if S_.shake > 0.01 then
        local s = S_.shake
        _camPos.x = _camPos.x + (math.random() - 0.5) * s * 6
        _camPos.y = _camPos.y + (math.random() - 0.5) * s * 6
        _camPos.z = _camPos.z + (math.random() - 0.5) * s * 6
        _camAng.r = _camAng.r + (math.random() - 0.5) * s * 4
    end

    -- Repere de la camera calcule A LA MAIN. `Angle:Forward()` et ses jumelles
    -- ALLOUENT un Vector neuf a chaque appel : trois allocations par frame
    -- pendant 70 secondes, dans le chemin de rendu, pour trois cosinus.
    local ry, rp = math.rad(_camAng.y), math.rad(_camAng.p)
    local cy, sy = math.cos(ry), math.sin(ry)
    local cp, sp = math.cos(rp), math.sin(rp)

    _camFwd:SetUnpacked(cy * cp,  sy * cp, -sp)
    _camRgt:SetUnpacked(sy,      -cy,       0)
    _camUp:SetUnpacked( cy * sp,  sy * sp,  cp)

    return _camPos, _camAng
end

-- Direction du rayon passant par le reticule, dans le repere MONDE de la
-- scene. `fov` est le champ HORIZONTAL passe a cam.Start3D.
local _aimDir = Vector()

local function AimRay(fov, w, h)
    local tanX = math.tan(math.rad(fov) * 0.5)
    local tanY = tanX * (h / w)

    local ax = S_.aimX * tanX
    local ay = S_.aimY * tanY

    _aimDir:SetUnpacked(
        _camFwd.x + _camRgt.x * ax - _camUp.x * ay,
        _camFwd.y + _camRgt.y * ax - _camUp.y * ay,
        _camFwd.z + _camRgt.z * ax - _camUp.z * ay
    )
    _aimDir:Normalize()
    return _aimDir
end

-- ───────────────────────────────────────────────────────────────
-- Sol de l'espace mental
-- ───────────────────────────────────────────────────────────────
-- Anneaux concentriques + rayons, construits UNE fois en IMesh de lignes. La
-- version naive (une DrawBeam par segment) coutait 240 appels de rendu par
-- frame pour un decor immobile ; ici c'est UN appel.
local floorMesh = nil

local function BuildFloor()
    if floorMesh then return floorMesh end

    local RINGS, SEGS, SPOKES = 7, 56, 28
    local lines = {}

    for r = 1, RINGS do
        local rad = 55 + r * 46
        local z   = -78 - r * 2.2
        for s = 0, SEGS - 1 do
            local a1 = (s / SEGS) * math.pi * 2
            local a2 = ((s + 1) / SEGS) * math.pi * 2
            -- Un anneau sur deux est pointille : une grille pleine ferait
            -- moire a distance et fatiguerait l'oeil pendant 40 secondes.
            if r % 2 == 1 or s % 2 == 0 then
                lines[#lines + 1] = {
                    Vector(math.cos(a1) * rad, math.sin(a1) * rad, z),
                    Vector(math.cos(a2) * rad, math.sin(a2) * rad, z),
                    1 - r / (RINGS + 1),
                }
            end
        end
    end

    for s = 0, SPOKES - 1 do
        local a = (s / SPOKES) * math.pi * 2
        local c, si = math.cos(a), math.sin(a)
        lines[#lines + 1] = {
            Vector(c * 90, si * 90, -80),
            Vector(c * (55 + RINGS * 46), si * (55 + RINGS * 46), -78 - RINGS * 2.2),
            0.55,
        }
    end

    floorMesh = Mesh()
    mesh.Begin(floorMesh, MATERIAL_LINES, #lines)
    for i = 1, #lines do
        local l = lines[i]
        local a = math.floor(math.Clamp(l[3], 0, 1) * 90)
        for k = 1, 2 do
            mesh.Position(l[k])
            mesh.Color(COL_VIOLET.r, COL_VIOLET.g, COL_VIOLET.b, a)
            mesh.AdvanceVertex()
        end
    end
    mesh.End()

    return floorMesh
end

-- Reseau synaptique statique : les aretes, en un seul maillage de lignes.
local netMesh = nil

local function BuildNet()
    if netMesh then return netMesh end

    local data = MM and MM.Get and MM.Get()
    if not data or #data.edges == 0 then return nil end

    netMesh = Mesh()
    mesh.Begin(netMesh, MATERIAL_LINES, #data.edges)
    for i = 1, #data.edges do
        local e = data.edges[i]
        for k = 1, 2 do
            local n = data.nodes[e[k]]
            -- Legerement decolle de la surface, sinon le reseau disparait dans
            -- le maillage du cortex (z-fighting sur une surface bosselee).
            mesh.Position(Vector(n.pos.x + n.nrm.x * 0.012,
                                 n.pos.y + n.nrm.y * 0.012,
                                 n.pos.z + n.nrm.z * 0.012))
            mesh.Color(120, 200, 235, 48)
            mesh.AdvanceVertex()
        end
    end
    mesh.End()

    return netMesh
end

local function FreeMeshes()
    if floorMesh then floorMesh:Destroy() floorMesh = nil end
    if netMesh   then netMesh:Destroy()   netMesh = nil end
end
hook.Add("ShutDown", "ArkSonde_FreeMeshes", FreeMeshes)

-- ───────────────────────────────────────────────────────────────
-- Rendu 3D de l'espace mental
-- ───────────────────────────────────────────────────────────────
local _mtx      = Matrix()
local _mtxRim   = Matrix()
local _scaleVec = Vector()
local _tmpA     = Vector()
local _tmpB     = Vector()

local function PushBrainMatrix(mtx, scale)
    mtx:Identity()
    mtx:SetTranslation(BRAIN_POS)
    _scaleVec:SetUnpacked(scale, scale, scale)
    mtx:Scale(_scaleVec)
    cam.PushModelMatrix(mtx)
end

local function DrawBrain()
    local data = MM and MM.Get and MM.Get()
    if not data then return end

    -- Respiration : l'esprit n'est pas un objet mort. Amplitude minuscule
    -- (1,2 %), mais c'est elle qui empeche la scene de ressembler a une image
    -- fixe pendant une minute.
    local breathe = 1 + math.sin(S_.clock * 1.35) * 0.012
    local terreur = S_.terreur
    if terreur > 0 then
        breathe = breathe + math.sin(S_.clock * 22) * 0.02 * terreur
    end
    local sc = BRAIN_SCALE * breathe

    render.SetColorMaterial()

    -- ── Passe solide ──────────────────────────────────────────
    -- Profondeur FORCEE : le materiau `color` est translucide, il n'ecrirait
    -- donc pas dans le depth buffer et les circonvolutions de la face arriere
    -- transparaitraient a travers celles de devant.
    render.OverrideDepthEnable(true, true)
    PushBrainMatrix(_mtx, sc)

    -- Teinte de base commune, sauf terreur : la peur fait virer tout l'organe
    -- au rouge. C'est le signal le plus lisible pour la victime, et il est
    -- pose UNE fois pour toutes les regions (une modulation identique par
    -- region ne ferait que multiplier les changements d'etat de rendu).
    if terreur > 0 then
        render.SetColorModulation(1 + terreur * 0.6, 1 - terreur * 0.55, 1 - terreur * 0.5)
    end

    for _, reg in pairs(data.regions) do
        for _, im in ipairs(reg.meshes) do im:Draw() end
    end

    cam.PopModelMatrix()
    render.SetColorModulation(1, 1, 1)
    render.OverrideDepthEnable(false, false)

    -- ── Structures profondes ──────────────────────────────────
    -- Dessinees SANS test de profondeur et en additif : elles apparaissent
    -- comme une lueur vue au travers du tissu. C'est ce qui fait comprendre
    -- que l'hippocampe est DEDANS et pas pose sur le cortex.
    local hip = data.regions[MM.REGION_HIPPOCAMPE]
    if hip and hip.deepMesh then
        local pulse = 0.38 + math.sin(S_.clock * 2.1) * 0.10
        if S_.hover == MM.REGION_HIPPOCAMPE then pulse = pulse + 0.35 end

        cam.IgnoreZ(true)
        render.OverrideBlend(true, BLEND_SRC_ALPHA, BLEND_ONE, BLENDFUNC_ADD)
        render.SetColorModulation(pulse, pulse * 0.72, pulse * 0.30)
        PushBrainMatrix(_mtx, sc)
        hip.deepMesh:Draw()
        cam.PopModelMatrix()
        render.SetColorModulation(1, 1, 1)
        render.OverrideBlend(false)
        cam.IgnoreZ(false)
    end

    -- ── Contour (coque inversee) ──────────────────────────────
    -- Une coque legerement plus grande, rendue en faces ARRIERE : le seul
    -- eclairage de bord qui reste correct sous tous les angles sans shader.
    render.OverrideBlend(true, BLEND_SRC_ALPHA, BLEND_ONE, BLENDFUNC_ADD)
    render.CullMode(MATERIAL_CULLMODE_CW)

    local rim = 0.30 + math.sin(S_.clock * 1.6) * 0.05 + S_.flash * 0.6
    render.SetColorModulation(rim * 0.75, rim * 0.52, rim * 1.0)

    PushBrainMatrix(_mtxRim, sc * 1.035)
    for _, reg in pairs(data.regions) do
        for _, im in ipairs(reg.meshes) do im:Draw() end
    end
    cam.PopModelMatrix()

    render.CullMode(MATERIAL_CULLMODE_CCW)
    render.SetColorModulation(1, 1, 1)
    render.OverrideBlend(false)

    -- ── Region survolee / touchee ─────────────────────────────
    local mise = S_.hover
    local acteFlash = 0
    if S_.acte and (S_.clock - S_.acte.t) < 1.1 then
        mise = S_.acte.region
        acteFlash = 1 - (S_.clock - S_.acte.t) / 1.1
    end

    if mise and data.regions[mise] then
        local meta = MM.Regions[mise]
        local base = meta and meta.couleur or { 255, 255, 255 }

        local k = 0.22 + math.sin(S_.clock * 5.2) * 0.07 + acteFlash * 1.6
        render.OverrideBlend(true, BLEND_SRC_ALPHA, BLEND_ONE, BLENDFUNC_ADD)
        render.SetColorModulation(base[1] / 255 * k, base[2] / 255 * k, base[3] / 255 * k)

        PushBrainMatrix(_mtx, sc * 1.009)
        for _, im in ipairs(data.regions[mise].meshes) do im:Draw() end
        if data.regions[mise].deepMesh then data.regions[mise].deepMesh:Draw() end
        cam.PopModelMatrix()

        render.SetColorModulation(1, 1, 1)
        render.OverrideBlend(false)
    end

    -- ── Plan de scan ──────────────────────────────────────────
    -- Le cerveau redessine en additif, mais DECOUPE dans une tranche
    -- horizontale qui balaie de bas en haut. Deux plans de coupe = une dalle.
    -- C'est la limite materielle (2 plans utilisateur) et c'est exactement ce
    -- qu'il faut.
    if not cvScan:GetBool() then return end

    local sweep = (S_.scanT % 1)
    local zc    = BRAIN_POS.z + (-1.05 + sweep * 2.1) * sc
    local demi  = sc * 0.045

    local prevClip = render.EnableClipping(true)
    render.PushCustomClipPlane(Vector(0, 0,  1),  zc - demi)
    render.PushCustomClipPlane(Vector(0, 0, -1), -(zc + demi))

    render.OverrideBlend(true, BLEND_SRC_ALPHA, BLEND_ONE, BLENDFUNC_ADD)
    render.SetColorModulation(0.55, 0.85, 1.0)
    PushBrainMatrix(_mtx, sc * 1.002)
    for _, reg in pairs(data.regions) do
        for _, im in ipairs(reg.meshes) do im:Draw() end
    end
    cam.PopModelMatrix()
    render.SetColorModulation(1, 1, 1)
    render.OverrideBlend(false)

    render.PopCustomClipPlane()
    render.PopCustomClipPlane()
    render.EnableClipping(prevClip)
end

local function DrawSynapses()
    local data = MM and MM.Get and MM.Get()
    if not data then return end

    -- Aretes statiques.
    local nm = BuildNet()
    if nm then
        render.SetColorMaterial()
        render.OverrideBlend(true, BLEND_SRC_ALPHA, BLEND_ONE, BLENDFUNC_ADD)
        PushBrainMatrix(_mtx, BRAIN_SCALE)
        nm:Draw()
        cam.PopModelMatrix()
        render.OverrideBlend(false)
    end

    -- Impulsions : un point lumineux et sa trainee. Sprites et faisceaux sont
    -- en coordonnees MONDE (pas de matrice), la conversion est faite ici.
    render.SetMaterial(MAT_GLOW)

    for i = 1, IMP_MAX do
        local imp = S_.impulsions[i]
        if imp and imp.actif then
            local e = data.edges[imp.edge]
            if e then
                local a, b = data.nodes[e[1]].pos, data.nodes[e[2]].pos
                local t = imp.t

                _tmpA:SetUnpacked(
                    BRAIN_POS.x + (a.x + (b.x - a.x) * t) * BRAIN_SCALE,
                    BRAIN_POS.y + (a.y + (b.y - a.y) * t) * BRAIN_SCALE,
                    BRAIN_POS.z + (a.z + (b.z - a.z) * t) * BRAIN_SCALE
                )

                local tb = math.max(0, t - 0.35)
                _tmpB:SetUnpacked(
                    BRAIN_POS.x + (a.x + (b.x - a.x) * tb) * BRAIN_SCALE,
                    BRAIN_POS.y + (a.y + (b.y - a.y) * tb) * BRAIN_SCALE,
                    BRAIN_POS.z + (a.z + (b.z - a.z) * tb) * BRAIN_SCALE
                )

                sc_node.r, sc_node.g, sc_node.b, sc_node.a = imp.r, imp.g, imp.b, 210
                render.DrawBeam(_tmpB, _tmpA, 1.6, 0, 1, sc_node)
                sc_node.a = 255
                render.DrawSprite(_tmpA, 7, 7, sc_node)
            end
        end
    end
end

-- Presence de l'autre esprit : une colonne de lumiere derriere le cerveau.
-- On ne dessine PAS un modele de joueur — un corps dans un espace mental
-- casserait immediatement l'illusion. C'est une presence, pas une personne.
local _presPos = Vector()

local function DrawPresence()
    render.SetMaterial(MAT_GLOW)

    -- La couleur est celle de L'AUTRE, pas la mienne : c'est sa presence que je
    -- regarde. Meme code que les paroles flottantes — violet pour le lanceur,
    -- or pour la cible.
    local base = S_.lanceur and COL_GOLD or COL_VIOLET
    local px, py = 0, S_.lanceur and 118 or 96

    -- La colonne REAGIT A SA VOIX. Sans ce retour, on parle dans le vide sans
    -- savoir si l'autre nous entend ni quand il repond : c'est ce qui fait la
    -- difference entre un canal audio et une presence.
    local parle = IsValid(S_.autre) and S_.autre:IsSpeaking()
    if parle then S_.voixT = S_.clock end

    -- Retombee douce : une colonne qui s'eteint net a chaque silence entre deux
    -- mots clignoterait sans arret.
    local voix = math.Clamp(1 - (S_.clock - (S_.voixT or -99)) / 0.35, 0, 1)

    local n = 9
    for i = 0, n - 1 do
        local f = i / (n - 1)
        local vitesse = 2.4 + voix * 9
        local puls = 0.62 + math.sin(S_.clock * vitesse - i * 0.55) * (0.30 + voix * 0.34)
        local w = (46 - f * 30) * puls * (1 + voix * 0.5)

        _presPos:SetUnpacked(px, py, -70 + f * 96)
        SetCol(sc_pres, base, math.floor(math.Clamp((1 - f) * (150 + voix * 105) * puls, 0, 255)))
        render.DrawSprite(_presPos, w, w, sc_pres)
    end
end

-- Poussiere mentale : quelques dizaines de motes qui derivent. Assez pour
-- donner de la profondeur au vide, assez peu pour que le cout reste marginal.
local DUST_N = 44
local dust = nil
local _dustPos = Vector()

local function DrawDust()
    if not dust then
        dust = {}
        for i = 1, DUST_N do
            dust[i] = {
                p = Vector((math.random() - 0.5) * 620, (math.random() - 0.5) * 620, (math.random() - 0.5) * 340),
                s = 4 + math.random() * 12,
                ph = math.random() * 6.28,
                sp = 0.25 + math.random() * 0.8,
            }
        end
    end

    render.SetMaterial(MAT_GLOW)
    for i = 1, DUST_N do
        local d = dust[i]
        _dustPos:SetUnpacked(d.p.x, d.p.y, d.p.z + math.sin(S_.clock * d.sp + d.ph) * 14)
        local a = 26 + math.sin(S_.clock * 1.3 + d.ph) * 18
        SetCol(sc_node, COL_VIOLET, math.floor(math.Clamp(a, 0, 255)))
        render.DrawSprite(_dustPos, d.s, d.s, sc_node)
    end
end

-- ───────────────────────────────────────────────────────────────
-- Ciblage : quelle region est sous le reticule
-- ───────────────────────────────────────────────────────────────
local _pickOrigin = Vector()

-- 25 Hz et non par frame. Le test parcourt 816 triangles ; a 144 FPS ce serait
-- 117 000 intersections par seconde pour deplacer une etiquette. A 25 Hz le
-- survol reste imperceptiblement instantane pour la main humaine et le cout
-- tombe d'un facteur six.
local HOVER_HZ = 1 / 25

local function UpdateHover(w, h)
    if not S_.lanceur then S_.hover = nil return end
    if IsValid(S_.saisie) then return end
    if not MM or not MM.IsBuilt or not MM.IsBuilt() then return end

    if S_.clock < (S_.hoverNext or 0) then return end
    S_.hoverNext = S_.clock + HOVER_HZ

    -- Le rayon est ramene dans le repere LOCAL du cerveau. La matrice n'a pas
    -- de rotation : une division par l'echelle suffit, inutile de l'inverser.
    _pickOrigin:SetUnpacked(
        (_camPos.x - BRAIN_POS.x) / BRAIN_SCALE,
        (_camPos.y - BRAIN_POS.y) / BRAIN_SCALE,
        (_camPos.z - BRAIN_POS.z) / BRAIN_SCALE
    )

    local id = MM.Pick(_pickOrigin, AimRay(SCENE_FOV, w, h))
    if id ~= S_.hover then
        S_.hover  = id
        S_.hoverT = S_.clock
        if id then surface.PlaySound("buttons/lightswitch2.wav") end
    end
end

-- ───────────────────────────────────────────────────────────────
-- Saisie de parole mentale
-- ───────────────────────────────────────────────────────────────
-- Panneau minimal cree A LA DEMANDE et detruit des l'envoi : c'est le seul
-- moment ou l'on reprend le clavier au jeu, et il est borne.
--
-- `onSend` decide de ce que devient le texte. Un seul champ sert donc aux deux
-- usages (parler / arracher un souvenir) : la version precedente rouvrait le
-- panneau puis allait reecrire le OnEnter de son enfant, ce qui cassait des que
-- l'ordre des enfants changeait.
local function OuvrirSaisie(prefill, onSend)
    if IsValid(S_.saisie) or S_.saisieEnAttente then return end

    -- CREATION DIFFEREE D'UNE FRAME.
    --
    -- `OuvrirSaisie` part de HandleInput, qui part de `Overlay`, qui EST le
    -- hook DrawOverlay : on est en pleine passe de rendu. Creer un panneau et
    -- lui arracher le focus clavier a cet instant laisse le systeme d'entree
    -- dans un etat incoherent — le champ existe, le curseur est pris, mais rien
    -- n'arrive au champ. Un tick de report suffit et ne se voit pas.
    S_.saisieEnAttente = true

    timer.Simple(0, function()
        S_.saisieEnAttente = nil
        if S_.phase ~= PHASE_SCAPE then return end
        if IsValid(S_.saisie) then return end

        local w, hChamp = S(720), S(42)
        local hAide = S(24)

        -- PANNEAU A LA TAILLE DU CHAMP, surtout pas plein ecran.
        --
        -- La version precedente couvrait tout l'ecran en invisible. Or
        -- `MakePopup` force l'entree souris : le MOINDRE clic, n'importe ou,
        -- atterrissait sur ce panneau et volait le focus au champ. A partir de
        -- la, taper ne faisait plus rien, ENTREE non plus (elle repartait vers
        -- `messagemode`, que l'on bloque), et la camera restait figee puisque
        -- le curseur tenait la souris. C'etait exactement le blocage vecu.
        --
        -- Reduit a sa vraie taille, un clic a cote retourne au jeu et le champ
        -- garde le focus.
        local p = vgui.Create("EditablePanel")
        p:SetSize(w, hChamp + hAide)
        -- Au-DESSUS du bas d'ecran : a 200 px il tombait pile sur les fleches
        -- de resistance de la cible et sur sa jauge de coherence. Un champ qui
        -- masque la seule chose dont elle a besoin pour s'en sortir n'a pas sa
        -- place la.
        p:SetPos((ScrW() - w) * 0.5, ScrH() - S(310))
        p:SetKeyboardInputEnabled(true)
        -- PEINT A LA MAIN, PAR LA SCENE ELLE-MEME. C'etait la vraie cause du
        -- blocage apres un clic sur l'hippocampe (et sur R) : la scene vit dans
        -- `DrawOverlay`, qui passe APRES tout le VGUI, et commence par un fond
        -- opaque plein ecran. Le champ existait, tenait le clavier et le
        -- curseur, mais il etait peint SOUS l'espace mental : le joueur voyait
        -- un reticule fige, des touches mortes, et rien ou ecrire. Seul ECHAP
        -- l'en sortait. `Overlay` le repeint donc en dernier, par-dessus tout ;
        -- la souris et le clavier, eux, ne dependent pas de la peinture.
        p:SetPaintedManually(true)
        p.Paint = function() end

        local e = vgui.Create("DTextEntry", p)
        e:SetPos(0, 0)
        e:SetSize(w - hChamp, hChamp)
        e:SetFont(F_BODY)
        e:SetPlaceholderText(prefill or "Formulez votre pensee...")
        e:SetDrawBackground(false)
        e:SetTextColor(COL_TEXT)
        e:SetCursorColor(COL_VIOLET)
        e.Paint = function(self, pw, ph)
            sc_gauge.r, sc_gauge.g, sc_gauge.b, sc_gauge.a = 12, 8, 20, 235
            surface.SetDrawColor(sc_gauge)
            surface.DrawRect(0, 0, pw, ph)
            SetCol(sc_gauge, COL_VIOLET, 190)
            surface.SetDrawColor(sc_gauge)
            surface.DrawOutlinedRect(0, 0, pw, ph, 1)
            surface.DrawRect(0, ph - S(2), pw * (0.5 + math.sin(RealTime() * 3) * 0.5), S(2))
            self:DrawTextEntryText(COL_TEXT, COL_VIOLET, COL_TEXT)
        end

        local function Annuler()
            if IsValid(p) then p:Remove() end
            S_.saisie, S_.acteEnAttente = nil, nil
        end

        local function Envoyer()
            if not IsValid(e) then Annuler() return end

            -- Coupe ICI aussi, meme si le serveur recoupe : ce qui part sur le
            -- reseau doit deja etre borne.
            local txt = string.sub(string.Trim(e:GetValue() or ""), 1, 180)

            if txt ~= "" then
                if onSend then
                    onSend(txt)
                else
                    net.Start("ARK_Sonde_Parler")
                        net.WriteString(txt)
                    net.SendToServer()
                end
            end

            Annuler()
        end

        e.OnEnter = Envoyer

        -- SORTIE A LA SOURIS, et c'est le filet qui compte vraiment.
        --
        -- `input.IsKeyDown(KEY_ESCAPE)` ne repond pas dans GMod (le moteur
        -- intercepte ECHAP avant le systeme d'entree) et OnKeyCodePressed
        -- suppose un focus qu'on peut perdre. Le curseur, lui, est DEJA visible
        -- puisqu'un popup est ouvert : un bouton est la seule porte de sortie
        -- qui ne depende de rien.
        local x = vgui.Create("DButton", p)
        x:SetPos(w - hChamp, 0)
        x:SetSize(hChamp, hChamp)
        x:SetText("")
        x.DoClick = Annuler
        x.Paint = function(self, pw, ph)
            sc_gauge.r, sc_gauge.g, sc_gauge.b, sc_gauge.a = 12, 8, 20, 235
            surface.SetDrawColor(sc_gauge)
            surface.DrawRect(0, 0, pw, ph)
            SetCol(sc_gauge, self:IsHovered() and COL_RED or COL_VIOLET, self:IsHovered() and 230 or 150)
            surface.SetDrawColor(sc_gauge)
            surface.DrawOutlinedRect(0, 0, pw, ph, 1)
            draw.SimpleText("X", F_BODY, pw * 0.5, ph * 0.5,
                self:IsHovered() and COL_RED or COL_DIM, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end

        -- Ligne d'aide : elle dit les deux sorties, sous le champ.
        local aide = vgui.Create("DPanel", p)
        aide:SetPos(0, hChamp)
        aide:SetSize(w, hAide)
        aide:SetMouseInputEnabled(false)
        aide.Paint = function(_, pw, ph)
            SetCol(sc_txt, COL_DIM, 190)
            draw.SimpleText("ENTREE envoyer     ECHAP ou X annuler", F_TINY,
                pw * 0.5, ph * 0.5, sc_txt, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end

        p.OnKeyCodePressed = function(_, key)
            if key == KEY_ESCAPE then Annuler() end
        end
        e.OnKeyCodePressed = function(_, key)
            if key == KEY_ESCAPE then Annuler() return true end
        end

        p:MakePopup()
        e:RequestFocus()

        p._entry = e
        S_.saisie = p
    end)
end

local function FermerSaisie()
    if IsValid(S_.saisie) then S_.saisie:Remove() end
    -- Le drapeau d'attente AUSSI : sans lui, une fermeture pendant le tick de
    -- report laisserait `saisieEnAttente` a true pour toujours, et plus aucune
    -- saisie ne pourrait jamais s'ouvrir.
    S_.saisie, S_.saisieEnAttente, S_.acteEnAttente = nil, nil, nil
end

-- ───────────────────────────────────────────────────────────────
-- Entrees brutes
-- ───────────────────────────────────────────────────────────────
-- `input.IsKeyDown` en BRUT, avec detection de front, exactement comme le
-- moteur de QTE : le focus VGUI n'est pas fiable quand plusieurs panneaux
-- coexistent, et surtout la commande utilisateur est deja amputee par
-- ARK_BlockActions cote serveur.
local prevKeys = {}
local function KeyEdge(key)
    local down = input.IsKeyDown(key)
    local was  = prevKeys[key]
    prevKeys[key] = down
    return down and not was
end

-- Definie plus bas, appelee avant : ici (G pendant l'apercu), par la capture d'Echap et par le filet d'`Ouvrir`.
-- Sans cette ligne, Lua la lit comme une globale nil et le joueur reste derriere un ecran noir.
local Fermer

local function HandleInput(dt)
    if S_.phase ~= PHASE_SCAPE then return end

    -- La saisie a la priorite absolue : tant qu'elle est ouverte, rien d'autre
    -- ne lit le clavier.
    if IsValid(S_.saisie) or S_.saisieEnAttente then
        -- Tenir a jour LA variable du detecteur de front, pas un slot de
        -- prevKeys que personne ne relit : sinon le clic qui valide la saisie
        -- declenchait un acte des la fermeture du champ. Le drapeau d'attente
        -- couvre le tick de report de la creation.
        S_.prevMouse = input.IsMouseDown(MOUSE_LEFT)

        -- Reprise de focus. Le champ ne couvre plus tout l'ecran, donc un clic
        -- a cote retourne au jeu au lieu de lui voler le focus — mais il reste
        -- des chemins (un autre popup qui s'ouvre, un panneau tiers) ou il le
        -- perd. On le lui rend : sans ca le joueur tape dans le vide et croit
        -- que le jeu ne repond plus.
        --
        -- On ne tente PAS de lire ECHAP en brut ici : `input.IsKeyDown` ne
        -- rapporte pas ECHAP dans GMod, le moteur l'intercepte avant le systeme
        -- d'entree. Les vraies sorties sont OnPauseMenuShow, les
        -- OnKeyCodePressed du champ, et le bouton X — qui, lui, ne depend de
        -- rien.
        local champ = IsValid(S_.saisie) and S_.saisie._entry
        if IsValid(champ) and not champ:HasFocus() then champ:RequestFocus() end

        return
    end

    if KeyEdge(KEY_R) then
        OuvrirSaisie(S_.lanceur and "Posez votre question..." or "Repondez, ou taisez-vous...")
        return
    end

    if S_.lanceur then
        -- Distance d'orbite. La cible, elle, garde ses touches de direction
        -- pour le combat mental : lui voler W/S casserait sa resistance.
        if input.IsKeyDown(KEY_W) then S_.orbitDist = math.max(ORBIT_MIN, S_.orbitDist - 70 * dt) end
        if input.IsKeyDown(KEY_S) then S_.orbitDist = math.min(ORBIT_MAX, S_.orbitDist + 70 * dt) end

        local down = input.IsMouseDown(MOUSE_LEFT)
        if down and not S_.prevMouse and S_.hover then
            local region = S_.hover

            if region == MM.REGION_HIPPOCAMPE then
                -- Fouiller un souvenir EXIGE une question : sans texte le
                -- serveur rejetterait l'acte en silence et le joueur croirait
                -- son clic mort. On ouvre donc la saisie a la place, et c'est
                -- la validation du texte qui envoie l'acte.
                S_.acteEnAttente = region
                OuvrirSaisie("Question a arracher...", function(txt)
                    net.Start("ARK_Sonde_Toucher")
                        net.WriteUInt(region, 4)
                        net.WriteString(txt)
                    net.SendToServer()
                end)
            else
                net.Start("ARK_Sonde_Toucher")
                    net.WriteUInt(region, 4)
                    net.WriteString("")
                net.SendToServer()
            end
        end
        S_.prevMouse = down

    end

    -- G REMONTE, quel que soit le role. C'etait une exclusivite du lanceur, et
    -- l'apercu hors ligne en heritait : un joueur qui tapait la commande en
    -- role cible n'avait plus AUCUN moyen de sortir de son propre ecran noir.
    if KeyEdge(KEY_G) then
        if S_.apercu then
            Fermer(0.8, "apercu")
        elseif S_.lanceur then
            net.Start("ARK_Sonde_Rompre")
            net.SendToServer()
        end
    end
end

-- ───────────────────────────────────────────────────────────────
-- Interface 2D
-- ───────────────────────────────────────────────────────────────
-- Anneau de jauge : eventail de triangles clippe par un stencil interieur.
local UNIT = {}
for i = 0, 64 do UNIT[i] = { math.cos(i / 64 * math.pi * 2), math.sin(i / 64 * math.pi * 2) } end

local function StencilInner(cx, cy, r)
    render.ClearStencil()
    render.SetStencilEnable(true)
    render.SetStencilWriteMask(0xFF)
    render.SetStencilTestMask(0xFF)
    render.SetStencilReferenceValue(1)
    render.SetStencilCompareFunction(STENCIL_ALWAYS)
    render.SetStencilPassOperation(STENCIL_REPLACE)
    render.SetStencilFailOperation(STENCIL_KEEP)
    render.SetStencilZFailOperation(STENCIL_KEEP)

    render.OverrideColorWriteEnable(true, false)
    local poly = GetPoly(34)
    for i = 1, 34 do
        local u = UNIT[math.floor((i - 1) / 34 * 64)]
        poly[i].x, poly[i].y = cx + u[1] * r, cy + u[2] * r
    end
    draw.NoTexture()
    surface.DrawPoly(poly)
    render.OverrideColorWriteEnable(false, false)

    render.SetStencilCompareFunction(STENCIL_NOTEQUAL)
end

local function DrawArc(cx, cy, r, thick, frac, col)
    frac = math.Clamp(frac, 0, 1)
    if frac <= 0 then return end

    StencilInner(cx, cy, r - thick)

    local segs = math.max(2, math.floor(frac * 64))
    local poly = GetPoly(segs + 2)
    poly[1].x, poly[1].y = cx, cy
    for i = 0, segs do
        -- Depart en haut, sens horaire : c'est la lecture d'un cadran.
        local a = -math.pi * 0.5 + (i / 64) * math.pi * 2
        poly[i + 2].x = cx + math.cos(a) * (r + 2)
        poly[i + 2].y = cy + math.sin(a) * (r + 2)
    end

    draw.NoTexture()
    surface.SetDrawColor(col)
    surface.DrawPoly(poly)

    -- Un stencil qui fuit casse TOUT le rendu de la frame.
    render.SetStencilEnable(false)
end

local function DrawRingOutline(cx, cy, r, thick, col)
    StencilInner(cx, cy, r - thick)
    local poly = GetPoly(48)
    for i = 1, 48 do
        local a = (i - 1) / 48 * math.pi * 2
        poly[i].x, poly[i].y = cx + math.cos(a) * r, cy + math.sin(a) * r
    end
    draw.NoTexture()
    surface.SetDrawColor(col)
    surface.DrawPoly(poly)
    render.SetStencilEnable(false)
end

local ARROW_DIR = { [1] = 0, [2] = 2, [3] = 3, [4] = 1 }   -- avant/arriere/gauche/droite -> haut/bas/gauche/droite

local function DrawArrow(cx, cy, size, dir, col)
    local p = GetPoly(3)
    if dir == 0 then
        p[1].x, p[1].y = cx, cy - size
        p[2].x, p[2].y = cx + size, cy + size * 0.75
        p[3].x, p[3].y = cx - size, cy + size * 0.75
    elseif dir == 2 then
        p[1].x, p[1].y = cx, cy + size
        p[2].x, p[2].y = cx - size, cy - size * 0.75
        p[3].x, p[3].y = cx + size, cy - size * 0.75
    elseif dir == 3 then
        p[1].x, p[1].y = cx - size, cy
        p[2].x, p[2].y = cx + size * 0.75, cy - size
        p[3].x, p[3].y = cx + size * 0.75, cy + size
    else
        p[1].x, p[1].y = cx + size, cy
        p[2].x, p[2].y = cx - size * 0.75, cy + size
        p[3].x, p[3].y = cx - size * 0.75, cy - size
    end
    draw.NoTexture()
    surface.SetDrawColor(col)
    surface.DrawPoly(p)
end

-- Grain et lignes de balayage : le fond vivant a tres faible alpha dont parle
-- UI_AVANCEE §1. Sans lui, un noir pur ressemble a un ecran eteint.
local function DrawGrain(w, h)
    local a = 8 + math.sin(S_.clock * 0.9) * 3
    sc_plate.r, sc_plate.g, sc_plate.b, sc_plate.a = 150, 110, 190, math.floor(a)
    surface.SetDrawColor(sc_plate)
    local step = S(4)
    local off  = math.floor(S_.clock * 26) % step
    for y = -off, h, step * 2 do
        surface.DrawRect(0, y, w, 1)
    end
end

local function DrawVignette(w, h, force)
    -- Vignette dessinee et non pp_vignette : le post-process moteur est un
    -- interrupteur binaire sans fondu, inutilisable pour une intensite qui
    -- varie en continu.
    local n = 26
    local band = h * 0.42 * force
    for i = 1, n do
        local f = i / n
        sc_plate.r, sc_plate.g, sc_plate.b = 0, 0, 0
        sc_plate.a = math.floor(math.Clamp(f * f * 190 * force, 0, 255))
        surface.SetDrawColor(sc_plate)
        local t = band * (1 - f)
        surface.DrawRect(0, 0, w, t)
        surface.DrawRect(0, h - t, w, t)
        surface.DrawRect(0, 0, band * (1 - f) * 1.6, h)
        surface.DrawRect(w - band * (1 - f) * 1.6, 0, band * (1 - f) * 1.6, h)
    end
end

-- ───────────────────────────────────────────────────────────────
-- HUD du lanceur
-- ───────────────────────────────────────────────────────────────
local function DrawHudLanceur(w, h)
    -- Position du RETICULE, pas du centre de l'ecran : c'est lui qui vise.
    local cx = w * 0.5 * (1 + S_.aimX)
    local cy = h * 0.5 * (1 + S_.aimY)

    -- ── Reticule ──────────────────────────────────────────────
    local hv = S_.hover
    local ringR = S(hv and 26 or 15)
    local col = hv and MM.Regions[hv] and MM.Regions[hv].couleur or COL_RETICULE
    sc_hilite.r, sc_hilite.g, sc_hilite.b, sc_hilite.a = col[1], col[2], col[3], hv and 235 or 110

    local pop = hv and easeOutBack(math.Clamp((S_.clock - S_.hoverT) / 0.22, 0, 1)) or 1
    DrawRingOutline(cx, cy, ringR * pop, S(2), sc_hilite)

    sc_hilite.a = 200
    surface.SetDrawColor(sc_hilite)
    surface.DrawRect(cx - S(1), cy - S(4), S(2), S(8))
    surface.DrawRect(cx - S(4), cy - S(1), S(8), S(2))

    -- ── Fiche de la region survolee ───────────────────────────
    if hv then
        local meta = MM.Regions[hv]
        local cfgCout = S_.couts and S_.couts[hv] or 0
        local y = cy + S(46)

        TextS(meta.nom, F_H1, cx, y, sc_hilite, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        y = y + S(30)

        local dispo = S_.mental >= cfgCout
        SetCol(sc_txt, dispo and COL_TEXT or COL_RED, 230)
        TextS(meta.acte, F_BODY, cx, y, sc_txt, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        y = y + S(24)

        -- Memoise par valeur : `string.format` produit une chaine neuve a
        -- chaque frame pour un texte qui ne change qu'au survol.
        if S_._coutTxtVal ~= cfgCout then
            S_._coutTxtVal = cfgCout
            S_._coutTxt = string.format("%d de concentration    ·    clic gauche", cfgCout)
        end
        SetCol(sc_txt, COL_DIM, 210)
        TextS(S_._coutTxt, F_SMALL, cx, y, sc_txt, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    end

    -- ── Reserve mentale (gauche) ──────────────────────────────
    local gx, gy, gr = S(150), h - S(180), S(66)
    SetCol(sc_gauge, COL_VIOLET_D, 200)
    DrawRingOutline(gx, gy, gr, S(9), sc_gauge)
    SetCol(sc_gauge, COL_VIOLET, 245)
    DrawArc(gx, gy, gr, S(9), S_.mental / math.max(1, S_.mentalMax), sc_gauge)

    TextS(tostring(math.floor(S_.mental)), F_NUM, gx, gy - S(4), COL_TEXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    SetCol(sc_txt, COL_DIM, 220)
    TextS("CONCENTRATION", F_TINY, gx, gy + gr + S(14), sc_txt, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)

    -- ── Coherence de la cible (droite) ────────────────────────
    local rx = w - S(150)
    local danger = S_.resist > 70
    SetCol(sc_gauge, COL_VIOLET_D, 200)
    DrawRingOutline(rx, gy, gr, S(9), sc_gauge)

    local pulse = danger and (0.7 + math.abs(math.sin(S_.clock * 6)) * 0.3) or 1
    SetCol(sc_gauge, danger and COL_RED or COL_GOLD, math.floor(245 * pulse))
    DrawArc(rx, gy, gr, S(9), S_.resist / 100, sc_gauge)

    TextS(math.floor(S_.resist) .. "%", F_NUM, rx, gy - S(4), danger and COL_RED or COL_TEXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    SetCol(sc_txt, COL_DIM, 220)
    TextS("COHERENCE", F_TINY, rx, gy + gr + S(14), sc_txt, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)

    -- ── Fiche revelee ─────────────────────────────────────────
    -- Hauteur calculee : chaque region rend un nombre de lignes different, une
    -- boite figee aurait rogne l'arsenal et laisse du vide sur l'identite.
    if S_.reveal and (S_.reveal.n or 0) > 0 then
        local r = S_.reveal
        local bw = S(370)
        local bh = S(52) + r.n * S(21) + S(14)
        local bx, by = w - bw - S(40), S(120)

        sc_plate.r, sc_plate.g, sc_plate.b, sc_plate.a = 10, 6, 18, 215
        surface.SetDrawColor(sc_plate)
        surface.DrawRect(bx, by, bw, bh)
        SetCol(sc_plate, COL_VIOLET, 170)
        surface.SetDrawColor(sc_plate)
        surface.DrawOutlinedRect(bx, by, bw, bh, 1)
        surface.DrawRect(bx, by, S(3), bh)

        local ty = by + S(13)
        TextS(r.titre, F_H2, bx + S(16), ty, COL_VIOLET, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        ty = ty + S(34)

        for i = 1, r.n do
            local l = r.lignes[i]
            if l then
                SetCol(sc_txt, COL_DIM, 220)
                TextS(l[1], F_SMALL, bx + S(16), ty, sc_txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
                TextS(UI_Clip(l[2], F_SMALL, bw - S(150)), F_SMALL,
                    bx + bw - S(16), ty, COL_TEXT, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
                ty = ty + S(21)
            end
        end
    end
end

-- ───────────────────────────────────────────────────────────────
-- HUD de la cible
-- ───────────────────────────────────────────────────────────────
local function DrawHudCible(w, h)
    local cx = w * 0.5

    -- ── Combat mental ─────────────────────────────────────────
    local q  = S_.qte
    local by = h - S(210)

    local baillonne = S_.baillon > 0

    SetCol(sc_txt, baillonne and COL_RED or COL_DIM, 230)
    TextS(baillonne and "VOTRE VOLONTE NE REPOND PLUS" or "RASSEMBLEZ VOTRE VOLONTE",
        F_TINY, cx, by - S(30), sc_txt, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)

    local n = #q.seq
    if n > 0 then
        local sp   = S(64)
        local x0   = cx - (n - 1) * sp * 0.5
        local err  = (q.event == 2) and math.max(0, 1 - (S_.clock - q.eventAt) / 0.35) or 0
        local win  = (q.event == 1) and math.max(0, 1 - (S_.clock - q.eventAt) / 0.5) or 0

        for i = 1, n do
            local x = x0 + (i - 1) * sp
            local fait = i <= q.progress
            local actif = (i == q.progress + 1)

            local a = baillonne and 60 or (fait and 255 or (actif and 235 or 120))
            local base = fait and COL_GOLD or (actif and COL_TEXT or COL_DIM)
            if err > 0 then base = COL_RED end

            local k = 1
            if actif and not baillonne then k = 1 + math.sin(S_.clock * 7) * 0.12 end
            if win > 0 then k = k + win * 0.5 end

            SetCol(sc_arrow, base, math.floor(a))
            DrawArrow(x, by, S(19) * k, ARROW_DIR[q.seq[i]] or 0, sc_arrow)

            if fait then
                SetCol(sc_arrow, COL_GOLD, 90)
                DrawRingOutline(x, by, S(30), S(2), sc_arrow)
            end
        end
    end

    -- ── Coherence ─────────────────────────────────────────────
    local bw, bh = S(520), S(12)
    local bx, byy = cx - bw * 0.5, h - S(148)

    sc_gauge.r, sc_gauge.g, sc_gauge.b, sc_gauge.a = 18, 10, 28, 220
    surface.SetDrawColor(sc_gauge)
    surface.DrawRect(bx, byy, bw, bh)

    local f = math.Clamp(S_.resist / 100, 0, 1)
    local proche = f > 0.7
    SetCol(sc_gauge, proche and COL_GOLD or COL_VIOLET,
        proche and math.floor(200 + math.abs(math.sin(S_.clock * 7)) * 55) or 230)
    surface.SetDrawColor(sc_gauge)
    surface.DrawRect(bx, byy, bw * f, bh)

    SetCol(sc_gauge, COL_VIOLET, 150)
    surface.SetDrawColor(sc_gauge)
    surface.DrawOutlinedRect(bx, byy, bw, bh, 1)

    SetCol(sc_txt, COL_DIM, 220)
    TextS("COHERENCE MENTALE", F_TINY, bx, byy + bh + S(8), sc_txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    TextS(math.floor(S_.resist) .. " / 100", F_TINY, bx + bw, byy + bh + S(8), COL_TEXT, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)

    -- ── Question imposee ──────────────────────────────────────
    if S_.question and S_.question.endAt > S_.clock then
        local q2 = S_.question
        local reste = q2.endAt - S_.clock
        local qw, qh = S(880), S(112)
        local qx, qy = cx - qw * 0.5, S(150)

        local ap = math.Clamp((S_.clock - q2.t) / 0.4, 0, 1)
        local slide = (1 - easeOutCubic(ap)) * S(40)

        sc_plate.r, sc_plate.g, sc_plate.b, sc_plate.a = 12, 6, 20, math.floor(225 * ap)
        surface.SetDrawColor(sc_plate)
        surface.DrawRect(qx, qy - slide, qw, qh)

        SetCol(sc_plate, COL_GOLD, math.floor(200 * ap))
        surface.SetDrawColor(sc_plate)
        surface.DrawRect(qx, qy - slide, qw, S(3))

        SetCol(sc_txt, COL_GOLD, math.floor(255 * ap))
        TextS("ON FOUILLE VOTRE MEMOIRE", F_TINY, cx, qy - slide + S(14), sc_txt, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)

        SetCol(sc_txt, COL_TEXT, math.floor(255 * ap))
        TextS(q2.txt, F_H1, cx, qy - slide + S(42), sc_txt, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)

        SetCol(sc_txt, COL_DIM, math.floor(230 * ap))
        TextS(string.format("R pour repondre  ·  %.0f s", reste), F_SMALL, cx, qy - slide + S(80), sc_txt, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)

        -- Barre de temps.
        local tf = math.Clamp(reste / math.max(0.1, q2.dur), 0, 1)
        SetCol(sc_plate, COL_GOLD, math.floor(180 * ap))
        surface.SetDrawColor(sc_plate)
        surface.DrawRect(qx, qy - slide + qh - S(3), qw * tf, S(3))
    end
end

-- ───────────────────────────────────────────────────────────────
-- Journal partage
-- ───────────────────────────────────────────────────────────────
local function DrawJournal(w, h)
    local x, y = S(44), h - S(340)
    for i = #S_.journal, 1, -1 do
        local l = S_.journal[i]
        local age = S_.clock - l.t
        local a = 255
        if age < 0.3 then a = math.floor(255 * (age / 0.3)) end

        local col = l.col or COL_TEXT
        SetCol(sc_txt, col, a)

        if l.marque == 1 then
            SetCol(sc_plate, COL_GOLD, math.floor(a * 0.8))
            surface.SetDrawColor(sc_plate)
            surface.DrawRect(x - S(10), y + S(4), S(3), S(14))
        elseif l.marque == 2 then
            SetCol(sc_plate, COL_CYAN, math.floor(a * 0.8))
            surface.SetDrawColor(sc_plate)
            surface.DrawRect(x - S(10), y + S(4), S(3), S(14))
        end

        TextS(l.txt, F_SMALL, x, y, sc_txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        y = y - S(23)
    end
end

-- Paroles flottantes, ancrees sur la presence de celui qui parle.
--
-- Dessinees en 2D et non en cam.Start3D2D : un texte 3D2D dans un espace vide
-- n'a aucune surface a laquelle s'accrocher, il partirait de travers des que la
-- camera s'incline.
--
-- L'ANCRE EST CALCULEE DANS LA PASSE 3D, pas ici : `Vector:ToScreen()` projette
-- avec la vue COURANTE, et une fois `cam.End3D()` refermee la vue courante
-- redevient celle du jeu — les mots se seraient colles quelque part dans le
-- monde reel, derriere l'ecran noir.
local ANCRE_LANCEUR = Vector(0, 108, 26)
local ANCRE_CIBLE   = Vector(0,  86, 26)

local _ancre = { lanceur = { x = 0, y = 0, visible = false },
                 cible   = { x = 0, y = 0, visible = false } }

local function CaptureAncres()
    local a = ANCRE_LANCEUR:ToScreen()
    _ancre.lanceur.x, _ancre.lanceur.y, _ancre.lanceur.visible = a.x, a.y, a.visible
    local b = ANCRE_CIBLE:ToScreen()
    _ancre.cible.x, _ancre.cible.y, _ancre.cible.visible = b.x, b.y, b.visible
end

local function DrawMots()
    for i = 1, MOTS_MAX do
        local m = S_.mots[i]
        if m and m.actif then
            local age = S_.clock - m.t
            local vie = 7
            if age > vie then m.actif = false continue end

            local anc = m.lanceur and _ancre.lanceur or _ancre.cible
            if not anc.visible then continue end

            local f  = age / vie
            local up = easeOutCubic(math.Clamp(age / 1.2, 0, 1)) * S(46)

            local scrX = anc.x
            local scrY = anc.y - up - (i % 3) * S(22)

            local a = 255
            if f > 0.72 then a = math.floor(255 * (1 - (f - 0.72) / 0.28)) end
            if age < 0.25 then a = math.floor(255 * (age / 0.25)) end

            local base = m.lanceur and COL_VIOLET or COL_GOLD
            SetCol(sc_word, base, math.Clamp(a, 0, 255))

            -- Double passe chromatique : deux copies decalees en rouge et cyan
            -- a faible alpha. C'est ce qui donne au texte son grain "mental"
            -- plutot qu'un rendu de chat.
            sc_txt.r, sc_txt.g, sc_txt.b, sc_txt.a = 255, 60, 60, math.floor(a * 0.35)
            draw.SimpleText(m.txt, F_BODY, scrX - 2, scrY, sc_txt, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            sc_txt.r, sc_txt.g, sc_txt.b = 60, 220, 255
            draw.SimpleText(m.txt, F_BODY, scrX + 2, scrY, sc_txt, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

            draw.SimpleText(m.txt, F_BODY, scrX, scrY, sc_word, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end
end

-- ───────────────────────────────────────────────────────────────
-- Bandeau commun
-- ───────────────────────────────────────────────────────────────
local function DrawBandeau(w, h)
    local cx = w * 0.5

    local titre = S_.lanceur and "SONDE MENTALE" or "ON EST DANS VOTRE TETE"
    local ap = math.Clamp((S_.clock - S_.scapeT0) / 0.9, 0, 1)

    SetCol(sc_txt, S_.lanceur and COL_VIOLET or COL_RED, math.floor(230 * ap))
    TextS(titre, F_TITLE, cx, S(38), sc_txt, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)

    local reste = math.max(0, S_.restant)
    SetCol(sc_txt, COL_DIM, math.floor(220 * ap))
    TextS(string.format("%d:%02d", math.floor(reste / 60), math.floor(reste % 60)),
        F_H1, cx, S(90), sc_txt, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)

    -- Indicateur de parole. Il vaut mieux qu'une aide : il dit que le canal
    -- fonctionne, et qui parle.
    local voix = math.Clamp(1 - (S_.clock - (S_.voixT or -99)) / 0.35, 0, 1)
    if voix > 0 then
        local base = S_.lanceur and COL_GOLD or COL_VIOLET
        SetCol(sc_txt, base, math.floor(120 + voix * 135))
        TextS(S_.lanceur and "L'ESPRIT REPOND" or "UNE VOIX DANS VOTRE TETE",
            F_H1, cx, S(126), sc_txt, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    end

    -- Aide contextuelle, discrete, en bas.
    local aide = S_.lanceur
        and "PARLEZ AU MICRO, IL N'Y A QUE VOUS DEUX   ·   SOURIS viser   ·   CLIC DROIT tourner autour   ·   W/S distance   ·   CLIC toucher   ·   R ecrire   ·   G remonter"
        or  "PARLEZ AU MICRO, LUI SEUL VOUS ENTEND   ·   DIRECTIONS resister   ·   R ecrire"
    SetCol(sc_txt, COL_DIM, 150)
    TextS(aide, F_TINY, cx, h - S(46), sc_txt, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
end

-- ───────────────────────────────────────────────────────────────
-- Engloutissement de la cible
-- ───────────────────────────────────────────────────────────────
-- Une sphere d'encre NEE DANS LE MONDE, qui fond sur la victime. On la dessine
-- dans le monde reel (pas en 2D) : c'est ce qui la rend menacante — elle a une
-- position, une taille, elle approche.
local _inkPos = Vector()

local function DrawIntroCible(w, h, t)
    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    -- 3D : la sphere qui approche. Rendue de l'INTERIEUR quand elle nous a
    -- avales (rayon negatif = faces inversees).
    local eye = EyePos()
    local ea  = EyeAngles()

    -- Direction calculee a la main : EyeAngles():Forward() alloue un Vector, et
    -- ce chemin tourne a chaque frame de la mise en scene.
    local ry, rp = math.rad(ea.y), math.rad(ea.p)
    local cp = math.cos(rp)
    local fx, fy, fz = math.cos(ry) * cp, math.sin(ry) * cp, -math.sin(rp)

    local approche = easeInCubic(math.Clamp(t / 0.72, 0, 1))
    local d   = 460 * (1 - approche)
    local rad = 26 + approche * 190

    _inkPos:SetUnpacked(eye.x + fx * d, eye.y + fy * d, eye.z + fz * d)
    local pos = _inkPos

    cam.Start3D()
        render.SetColorMaterial()

        -- Coeur opaque.
        sc_ink.r, sc_ink.g, sc_ink.b, sc_ink.a = 4, 2, 8, 255
        render.DrawSphere(pos, rad, 32, 24, sc_ink)
        render.DrawSphere(pos, -rad, 32, 24, sc_ink)

        -- Membrane : veines violettes qui pulsent a la surface de l'encre.
        render.OverrideBlend(true, BLEND_SRC_ALPHA, BLEND_ONE, BLENDFUNC_ADD)
        local puls = 0.5 + math.sin(t * 14) * 0.5
        sc_rim.r, sc_rim.g, sc_rim.b = COL_VIOLET.r, COL_VIOLET.g, COL_VIOLET.b
        sc_rim.a = math.floor(40 + puls * 60)
        render.DrawSphere(pos, rad * 1.06, 24, 18, sc_rim)
        render.DrawSphere(pos, rad * 1.22, 18, 14, sc_rim)
        render.OverrideBlend(false)
    cam.End3D()

    -- 2D : l'ouverture qui se referme. La sphere fait le gros du travail, mais
    -- il faut garantir un noir COMPLET a la fin, quelle que soit la geometrie
    -- autour du joueur.
    local ferme = math.Clamp((t - 0.55) / 0.45, 0, 1)
    DrawVignette(w, h, 0.35 + ferme * 0.8)

    if ferme > 0 then
        sc_plate.r, sc_plate.g, sc_plate.b = 0, 0, 0
        sc_plate.a = math.floor(easeInCubic(ferme) * 255)
        surface.SetDrawColor(sc_plate)
        surface.DrawRect(0, 0, w, h)
    end

    -- Battement de coeur qui ralentit : le compte a rebours de sa conscience.
    local bpm = 1.9 - t * 1.1
    local beat = math.abs(math.sin(t * bpm * math.pi))
    sc_flash.r, sc_flash.g, sc_flash.b = 90, 20, 30
    sc_flash.a = math.floor(beat * beat * 30 * (1 - ferme))
    surface.SetDrawColor(sc_flash)
    surface.DrawRect(0, 0, w, h)
end

-- Projection du lanceur : l'ecran se resserre pendant que la camera fonce.
local function DrawIntroLanceur(w, h, t)
    local cx, cy = w * 0.5, h * 0.5

    -- Lignes de vitesse radiales, de plus en plus longues et denses.
    local force = easeInCubic(math.Clamp(t, 0, 1))
    local n = 46
    surface.SetDrawColor(200, 150, 255, math.floor(60 * force))
    draw.NoTexture()

    for i = 1, n do
        local a = (i / n) * math.pi * 2 + S_.clock * 0.6
        local ca, sa = math.cos(a), math.sin(a)
        local r0 = h * (0.30 - force * 0.24) * (0.7 + ((i * 37) % 13) / 20)
        local r1 = r0 + h * (0.10 + force * 0.75)
        local wth = S(1.2 + force * 2.2)

        local p = GetPoly(4)
        local px, py = -sa * wth, ca * wth
        p[1].x, p[1].y = cx + ca * r0 + px, cy + sa * r0 + py
        p[2].x, p[2].y = cx + ca * r1 + px, cy + sa * r1 + py
        p[3].x, p[3].y = cx + ca * r1 - px, cy + sa * r1 - py
        p[4].x, p[4].y = cx + ca * r0 - px, cy + sa * r0 - py
        surface.DrawPoly(p)
    end

    DrawVignette(w, h, 0.3 + force * 0.65)

    -- Percee : le crane cede sur les 18 derniers pour cent.
    local perce = math.Clamp((t - 0.82) / 0.18, 0, 1)
    if perce > 0 then
        sc_flash.r, sc_flash.g, sc_flash.b = 235, 215, 255
        sc_flash.a = math.floor(easeInCubic(perce) * 255)
        surface.SetDrawColor(sc_flash)
        surface.DrawRect(0, 0, w, h)
    end
end

-- ───────────────────────────────────────────────────────────────
-- Remontee
-- ───────────────────────────────────────────────────────────────
local function DrawOutro(w, h, t)
    -- L'encre s'ecoule : le noir se retire par le bas, pas par un fondu plat.
    local f = math.Clamp(t, 0, 1)
    local e = easeOutCubic(f)

    sc_plate.r, sc_plate.g, sc_plate.b, sc_plate.a = 0, 0, 0, 255
    surface.SetDrawColor(sc_plate)
    surface.DrawRect(0, 0, w, h * (1 - e))

    -- Bord de coulee, irregulier et lumineux.
    local yb = h * (1 - e)
    local n = 22
    local seg = w / n
    for i = 0, n - 1 do
        local d = math.abs(math.sin(i * 1.7 + S_.clock * 3)) * h * 0.045 * (1 - f)
        sc_plate.a = 255
        surface.SetDrawColor(sc_plate)
        surface.DrawRect(i * seg, yb, seg + 1, d)

        SetCol(sc_rim, COL_VIOLET, math.floor(180 * (1 - f)))
        surface.SetDrawColor(sc_rim)
        surface.DrawRect(i * seg, yb + d, seg + 1, S(2))
    end

    DrawVignette(w, h, (1 - f) * 0.7)
end

-- ───────────────────────────────────────────────────────────────
-- Boucle de rendu
-- ───────────────────────────────────────────────────────────────
local function Overlay()
    if S_.phase == PHASE_NONE then return end

    local w, h = ScrW(), ScrH()

    -- Horloge LOCALE bornee : toutes les animations la lisent, jamais
    -- CurTime(). C'est ce qui rend le ralenti d'impact trivial et ce qui
    -- empeche un pic de lag de faire sauter la scene (UI_AVANCEE §4).
    local now = RealTime()
    local dt  = math.min(0.1, now - S_.lastReal)
    S_.lastReal = now
    S_.clock = S_.clock + dt

    S_.shake   = math.max(0, S_.shake   - dt * 2.6)
    S_.flash   = math.max(0, S_.flash   - dt * 2.2)
    S_.terreur = math.max(0, S_.terreur - dt * 0.45)
    S_.scanT   = S_.scanT + dt * 0.19
    -- SANS garde `> 0`. Bornee a zero, la valeur se figeait a ~-0.01 et le
    -- plafond dur `restant < -20` — le SEUL filet contre un ecran noir colle
    -- quand la fermeture serveur se perd — etait du code mort. L'affichage,
    -- lui, clampe deja de son cote.
    S_.restant = S_.restant - dt
    if S_.baillon > 0 then S_.baillon = S_.baillon - dt end

    local t = S_.clock - S_.phaseT0

    -- ── Intro ─────────────────────────────────────────────────
    if S_.phase == PHASE_INTRO then
        local f = math.Clamp(t / math.max(0.1, S_.introDur), 0, 1)
        if S_.lanceur then DrawIntroLanceur(w, h, f) else DrawIntroCible(w, h, f) end

        if f >= 1 then
            S_.phase   = PHASE_SCAPE
            S_.phaseT0 = S_.clock
            S_.scapeT0 = S_.clock
            if MM and MM.Prewarm then MM.Prewarm() end
            surface.PlaySound("ambient/levels/labs/electric_explosion1.wav")
        end
        return
    end

    -- ── Sortie ────────────────────────────────────────────────
    if S_.phase == PHASE_OUTRO then
        local f = math.Clamp(t / math.max(0.1, S_.outroDur), 0, 1)
        DrawOutro(w, h, f)
        if f >= 1 then
            S_.phase = PHASE_NONE
            hook.Remove("DrawOverlay", HOOK_DRAW)
            hook.Remove("PlayerBindPress", HOOK_BIND)
            hook.Remove("OnPauseMenuShow", HOOK_ESC)
            hook.Remove("ARK_EscapeCapture", HOOK_ESC)
            FermerSaisie()
        end
        return
    end

    -- ── Espace mental ─────────────────────────────────────────
    HandleInput(dt)
    UpdateImpulsions(dt)

    -- Fond noir COMPLET : le monde reel n'a plus rien a faire ici.
    sc_plate.r, sc_plate.g, sc_plate.b, sc_plate.a = 2, 1, 4, 255
    surface.SetDrawColor(sc_plate)
    surface.DrawRect(0, 0, w, h)

    local pos, ang = ComputeCamera()

    cam.Start3D(pos, ang, SCENE_FOV, 0, 0, w, h, 1, 8000)
        -- Profondeur vierge : on ne veut RIEN du monde reel, ni couleur ni
        -- geometrie. C'est cette ligne qui rend l'espace mental reellement
        -- detache plutot que superpose.
        render.ClearDepth()
        render.SuppressEngineLighting(true)

        local fm = BuildFloor()
        if fm then
            render.SetColorMaterial()
            render.OverrideBlend(true, BLEND_SRC_ALPHA, BLEND_ONE, BLENDFUNC_ADD)
            fm:Draw()
            render.OverrideBlend(false)
        end

        DrawDust()
        DrawPresence()
        DrawBrain()
        DrawSynapses()

        -- Derniere chose faite DANS la vue de l'espace mental : c'est la seule
        -- fenetre ou une projection ecran est correcte.
        CaptureAncres()

        render.SuppressEngineLighting(false)
    cam.End3D()

    UpdateHover(w, h)

    -- Voile de terreur : rouge qui bat, par-dessus la 3D, sous le HUD.
    if S_.terreur > 0.01 then
        local beat = 0.55 + math.abs(math.sin(S_.clock * 9)) * 0.45
        sc_flash.r, sc_flash.g, sc_flash.b = 140, 12, 18
        sc_flash.a = math.floor(S_.terreur * beat * 90)
        surface.SetDrawColor(sc_flash)
        surface.DrawRect(0, 0, w, h)
    end

    if S_.flash > 0.01 then
        sc_flash.r, sc_flash.g, sc_flash.b = 220, 200, 255
        sc_flash.a = math.floor(S_.flash * 150)
        surface.SetDrawColor(sc_flash)
        surface.DrawRect(0, 0, w, h)
    end

    DrawGrain(w, h)
    DrawVignette(w, h, 0.55)

    DrawBandeau(w, h)
    DrawMots()
    DrawJournal(w, h)

    if S_.lanceur then DrawHudLanceur(w, h) else DrawHudCible(w, h) end

    -- Fondu d'entree de la scene : elle ne doit pas apparaitre d'un coup, la
    -- percee du crane vient a peine de saturer l'ecran en blanc.
    local ap = math.Clamp(t / 0.7, 0, 1)
    if ap < 1 then
        sc_plate.r, sc_plate.g, sc_plate.b = 255, 250, 255
        sc_plate.a = math.floor((1 - ap) * 255)
        surface.SetDrawColor(sc_plate)
        surface.DrawRect(0, 0, w, h)
    end

    -- Le champ de saisie en TOUT DERNIER. Il est `SetPaintedManually` : le VGUI
    -- ne le dessine plus, et tout ce qui precede l'aurait recouvert (voir
    -- OuvrirSaisie). Dernier aussi pour qu'une erreur dans sa peinture ne
    -- puisse jamais couper la scene elle-meme.
    local saisie = S_.saisie
    if IsValid(saisie) then saisie:PaintManual() end
end

-- ───────────────────────────────────────────────────────────────
-- Ouverture / fermeture
-- ───────────────────────────────────────────────────────────────

local function BloquerBinds()
    -- On coupe les binds qui ouvriraient une interface PAR-DESSUS la scene, ou
    -- qui feraient agir un corps que le serveur a deja gele. Retourner true
    -- annule le bind.
    hook.Add("PlayerBindPress", HOOK_BIND, function(_, bind, pressed)
        if S_.phase == PHASE_NONE then return end
        if string.find(bind, "messagemode", 1, true) then return true end
        if string.find(bind, "+attack", 1, true)     then return true end
        if string.find(bind, "+use", 1, true)        then return true end
        if string.find(bind, "+jump", 1, true)       then return true end
        if string.find(bind, "+menu", 1, true)       then return true end
        if string.find(bind, "impulse 100", 1, true) then return true end
    end)

    -- ECHAP : SORTIR DE LA SCENE, jamais ouvrir le menu pause.
    --
    -- Le menu du jeu par-dessus un espace mental n'a aucun sens, et il masque
    -- la seule interface qui compte. `OnPauseMenuShow` renvoyant false est le
    -- point de capture fiable — c'est celui qu'utilisent deja ark_ui et
    -- ark_qte. Il ne passe PAS par PlayerBindPress : le `+menu` filtre
    -- au-dessus est la touche C (menu contextuel), sans aucun rapport.
    local function Echap()
        if S_.phase == PHASE_NONE then return end

        -- Le champ de saisie passe en premier : ECHAP y ferme le champ, pas la
        -- plongee. Sinon ecrire une question ferait remonter le lanceur.
        if IsValid(S_.saisie) then
            S_.saisie:Remove()
            S_.saisie, S_.acteEnAttente = nil, nil
            return false
        end

        if S_.apercu then
            Fermer(0.8, "echap")
        elseif S_.lanceur then
            net.Start("ARK_Sonde_Rompre")
            net.SendToServer()
        else
            -- La cible ne s'echappe PAS sur une touche. Sa seule sortie est sa
            -- resistance — lui donner un bouton de fuite viderait la technique
            -- de tout son enjeu. On avale quand meme la touche : le menu pause
            -- ne doit pas s'ouvrir pour autant.
            PushJournal("Vous ne pouvez pas fuir. Resistez.", COL_RED)
            S_.shake = math.max(S_.shake, 0.45)
            surface.PlaySound("buttons/button10.wav")
        end

        return false
    end

    -- LES DEUX CROCHETS ATTENDENT DES RÉPONSES OPPOSÉES, et brancher la même
    -- fonction sur les deux était un vrai bug, silencieux et à deux étages.
    --
    --  * `OnPauseMenuShow` : rendre `false` veut dire « n'ouvre pas le menu ».
    --  * `ARK_EscapeCapture` : le test des deux consommateurs est `== true`.
    --    Un `false` n'y consomme donc RIEN — le menu du serveur s'ouvrait
    --    par-dessus la sonde.
    --
    -- Et le second étage est pire : `hook.Run` s'arrête au PREMIER retour non
    -- nil. Ce `false` coupait la chaîne pour tous les abonnés suivants —
    -- c'est-à-dire que pendant une sonde mentale, plus aucun autre écran du
    -- serveur ne pouvait se fermer avec ÉCHAP.
    -- UNE SEULE PRESSION, UN SEUL EFFET. Les deux crochets partent de la même
    -- touche : sans garde, rompre la sonde se ferait deux fois — le message au
    -- serveur, le son et la secousse avec. En pratique la chaîne s'arrête avant
    -- (le menu échap rend `false` dès que la capture a pris), mais cet ordre-là
    -- dépend de l'ordre de chargement des addons, et on ne bâtit pas une règle
    -- de jeu sur l'alphabet.
    local dernier = 0

    local function UneFois()
        local t = RealTime()
        if t - dernier < 0.05 then return nil end
        dernier = t
        return Echap()
    end

    hook.Add("OnPauseMenuShow", HOOK_ESC, function()
        -- Ici `false` veut dire « n'ouvre pas le menu ». C'est le filet, pour le
        -- cas où la capture n'aurait été lue par personne.
        if UneFois() ~= nil then return false end
    end)

    hook.Add("ARK_EscapeCapture", HOOK_ESC, function()
        -- Ici le test des deux consommateurs est `== true` : seul `true`
        -- consomme. Rendre `false` ne consommait rien ET coupait la chaîne pour
        -- tous les abonnés suivants — pendant une sonde, plus aucun autre écran
        -- du serveur ne se fermait avec ÉCHAP.
        --
        -- `Echap` rend `nil` hors plongée et `false` quand elle a agi : on ne
        -- consomme que dans le second cas.
        if UneFois() ~= nil then return true end
    end)
end

local function Ouvrir(lanceur, autre, introDur, duree, mentalMax, couts)
    -- Re-resolution de la bibliotheque de maillage : voir le commentaire de sa
    -- declaration. Un upvalue capture au chargement n'est jamais rattrape.
    MM = MM or ARK_MINDMESH
    if not MM then
        ErrorNoHaltWithStack("[ARK Sonde] ARK_MINDMESH absent — la scene ne peut pas s'ouvrir.\n")
        -- Et surtout : PREVENIR LE SERVEUR. Abandonner en silence le laissait
        -- tenir deux joueurs geles, sourds et sans image jusqu'a la fin de la
        -- duree — la pire panne possible, causee par un simple fichier client
        -- manquant.
        net.Start("ARK_Sonde_Rompre")
        net.SendToServer()
        return
    end

    ResetState()

    S_.lanceur   = lanceur
    S_.autre     = autre
    S_.introDur  = introDur
    S_.duree     = duree
    S_.restant   = duree
    S_.mentalMax = mentalMax
    S_.mental    = mentalMax
    S_.phase     = PHASE_INTRO
    S_.lastReal  = RealTime()

    if couts then
        for r = 1, 8 do S_.couts[r] = couts[r] or 0 end
    end

    -- Construction du cerveau AVANT la scene : les ~150 ms sont consommees
    -- pendant la cinematique d'approche, pas au moment ou l'image doit
    -- apparaitre.
    if MM.Prewarm then MM.Prewarm() end

    hook.Add("DrawOverlay", HOOK_DRAW, Overlay)
    BloquerBinds()

    -- Filet de securite POSE ici et retire a la fermeture : un Think permanent
    -- pour une technique qui dort 99,9 % du temps est interdit (OPTIMISATION.md
    -- §1), meme avec une sortie anticipee.
    hook.Add("Think", HOOK_NET, function()
        if S_.phase == PHASE_NONE then
            hook.Remove("Think", HOOK_NET)
            return
        end

        -- Preuve LOCALE, sans reseau : un etat qui recouvre tout l'ecran ne
        -- doit jamais pouvoir rester colle parce qu'un message s'est perdu.
        local lp = LocalPlayer()
        if not IsValid(lp) or not lp:Alive() then
            Fermer(0.6, "local")
            return
        end

        -- Plafond dur. Si le serveur n'a jamais envoye sa fermeture, on remonte
        -- quand meme.
        if S_.phase == PHASE_SCAPE and S_.restant < -20 then
            Fermer(1.0, "expire")
        end
    end)

    -- Cinematique de projection : uniquement pour le lanceur. La regle du
    -- projet est absolue — une cinematique PART de la camera de jeu et y
    -- REVIENT, donc ARK_CINE et pas un CalcView maison.
    if lanceur and ARK_CINE and ARK_CINE.Play and IsValid(autre) then
        local cible = autre
        ARK_CINE.Play({
            duration = introDur,
            blendIn  = math.min(0.35, introDur * 0.25),
            -- Pas de fondu de sortie : le plan doit FINIR dans le crane. Le
            -- retour brutal a la camera de jeu est invisible, l'ecran est deja
            -- entierement recouvert par la percee blanche.
            blendOut = 0,
            shot = function(_, t, base)
                if not IsValid(cible) then return base.origin, base.angles, base.fov end

                local tete = cible:EyePos()
                -- Acceleration : on part lentement, on s'ecrase vite. Un
                -- deplacement lineaire donnerait un travelling de visite
                -- guidee, pas une projection.
                local e = easeInCubic(t)

                local o = LerpVector(e, base.origin, tete)
                local look = tete - o
                local a = (look:LengthSqr() > 1) and look:Angle() or base.angles

                return o, a, Lerp(e, base.fov, 132)
            end,
        })
    end

    -- Post-process de projection : flou de mouvement + desaturation violette.
    -- Le hook est POSE ici et RETIRE des la fin de l'intro : un
    -- RenderScreenspaceEffects permanent coute son preambule a chaque frame.
    hook.Add("RenderScreenspaceEffects", HOOK_PP, function()
        if S_.phase ~= PHASE_INTRO then
            hook.Remove("RenderScreenspaceEffects", HOOK_PP)
            return
        end

        local f = math.Clamp((S_.clock - S_.phaseT0) / math.max(0.1, S_.introDur), 0, 1)
        DrawMotionBlur(0.55 - f * 0.42, 0.55 + f * 0.35, 0.006)

        PP_INTRO["$pp_colour_colour"]     = 1 - f * 0.75
        PP_INTRO["$pp_colour_contrast"]   = 1 + f * 0.35
        PP_INTRO["$pp_colour_brightness"] = -f * 0.05
        PP_INTRO["$pp_colour_addr"]       = f * 0.10
        PP_INTRO["$pp_colour_addb"]       = f * 0.16
        DrawColorModify(PP_INTRO)
    end)
end

function Fermer(outroDur, raison)
    if S_.phase == PHASE_NONE then return end
    -- Garde de REENTRANCE. Le filet de securite appelle Fermer a chaque Think
    -- tant que le joueur est mort : sans ce test, phaseT0 etait remis a
    -- l'heure courante chaque frame, la sortie n'avancait jamais au-dela de
    -- quelques pour cent, et le voile noir restait pose par-dessus l'ecran de
    -- mort, definitivement.
    if S_.phase == PHASE_OUTRO then return end

    S_.phase    = PHASE_OUTRO
    S_.phaseT0  = S_.clock
    -- Clamp et non `or 1.4` : en Lua, 0 est VRAI. Une duree nulle arrivee du
    -- reseau passerait le repli sans etre corrigee, et la remontee serait une
    -- coupe seche au lieu d'un fondu.
    S_.outroDur = math.Clamp(tonumber(outroDur) or 1.4, 0.35, 6)

    FermerSaisie()
    if ARK_CINE and ARK_CINE.Stop then ARK_CINE.Stop() end
    hook.Remove("RenderScreenspaceEffects", HOOK_PP)
end

-- ───────────────────────────────────────────────────────────────
-- Reception
-- ───────────────────────────────────────────────────────────────
net.Receive("ARK_Sonde_State", function()
    local actif = net.ReadBool()

    if not actif then
        local dur = net.ReadFloat()
        net.ReadString()
        Fermer(dur, "serveur")
        return
    end

    local lanceur   = net.ReadBool()
    local autre     = net.ReadEntity()
    local introDur  = net.ReadFloat()
    local duree     = net.ReadFloat()
    local mentalMax = net.ReadUInt(9)

    -- Les couts ne suivent que le lanceur : la charge n'est pas symetrique, la
    -- lecture non plus.
    local couts
    if lanceur then
        couts = {}
        for r = 1, 8 do couts[r] = net.ReadUInt(9) end
    end

    Ouvrir(lanceur, autre, introDur, duree, mentalMax, couts)
end)

net.Receive("ARK_Sonde_Sync", function()
    local resist  = net.ReadUInt(7)
    local mental  = net.ReadUInt(9)
    local restant = net.ReadFloat()
    local baillon = net.ReadFloat()

    S_.resist  = resist
    S_.mental  = mental
    S_.restant = restant
    S_.baillon = baillon
end)

net.Receive("ARK_Sonde_QTE", function()
    local event = net.ReadUInt(2)
    local n     = net.ReadUInt(4)

    local seq = {}
    for i = 1, n do seq[i] = net.ReadUInt(3) end

    local prog     = net.ReadUInt(4)
    local baillonne = net.ReadBool()

    S_.qte.seq      = seq
    S_.qte.progress = prog
    S_.qte.event    = event
    S_.qte.eventAt  = S_.clock

    if baillonne then S_.baillon = math.max(S_.baillon, 0.5) end

    if event == 1 then
        surface.PlaySound("buttons/button17.wav")
        S_.flash = math.max(S_.flash, 0.35)
    elseif event == 2 then
        surface.PlaySound("buttons/button10.wav")
        S_.shake = math.max(S_.shake, 0.25)
    end
end)

net.Receive("ARK_Sonde_Acte", function()
    local region  = net.ReadUInt(4)
    local libelle = net.ReadString()

    S_.acte = { region = region, label = libelle, t = S_.clock }

    local meta = MM and MM.Regions and MM.Regions[region]
    local col  = meta and Color(meta.couleur[1], meta.couleur[2], meta.couleur[3]) or COL_TEXT

    BurstRegion(region, col)

    -- LIRE est un geste doux, PRESSER est une violence. La scene doit faire
    -- sentir la difference : c'est le seul retour que la cible ait sur ce
    -- qu'on est en train de lui faire.
    local presse = meta and meta.presse

    if region == (MM and MM.REGION_AMYGDALE) then
        S_.terreur = 1
        S_.shake   = 1
        S_.flash   = math.max(S_.flash, 0.5)
        surface.PlaySound("ambient/levels/labs/electric_explosion3.wav")
    elseif region == (MM and MM.REGION_TRONC) then
        S_.terreur = math.max(S_.terreur, 0.8)
        S_.shake   = 1.3
        S_.flash   = math.max(S_.flash, 0.6)
        surface.PlaySound("ambient/levels/labs/electric_explosion1.wav")
    elseif presse then
        S_.shake = math.max(S_.shake, 0.45)
        S_.flash = math.max(S_.flash, 0.4)
        surface.PlaySound("ambient/energy/zap1.wav")
    else
        -- Lecture : une pulsation, pas une secousse.
        S_.shake = math.max(S_.shake, 0.12)
        S_.flash = math.max(S_.flash, 0.28)
        surface.PlaySound("physics/flesh/flesh_squishy_impact_hard1.wav")
    end

    if meta then
        PushJournal((S_.lanceur and "> " or "! ") .. (libelle ~= "" and libelle or meta.nom), col)
    end
end)

net.Receive("ARK_Sonde_Mot", function()
    local deLanceur = net.ReadBool()
    local marque    = net.ReadUInt(2)
    local txt       = net.ReadString()

    PushMot(txt, deLanceur)

    local col = deLanceur and COL_VIOLET or COL_GOLD
    if marque == 1 then col = COL_GOLD elseif marque == 2 then col = COL_CYAN end

    PushJournal((deLanceur and "YAMANAKA : " or "ESPRIT : ") .. txt, col, marque)
    surface.PlaySound("buttons/lightswitch2.wav")
end)

net.Receive("ARK_Sonde_Question", function()
    local txt   = net.ReadString()
    local delai = net.ReadFloat()

    S_.question = { txt = txt, t = S_.clock, endAt = S_.clock + delai, dur = delai }
    surface.PlaySound("ambient/energy/whiteflash.wav")
    S_.shake = math.max(S_.shake, 0.5)
end)

net.Receive("ARK_Sonde_Reveler", function()
    local titre = net.ReadString()
    local n     = net.ReadUInt(4)

    -- Table REUTILISEE : une fiche arrive au plus une fois par acte, mais rien
    -- n'oblige a en allouer une neuve, ni a realouer ses lignes.
    local r = S_.reveal or { lignes = {} }
    r.titre, r.n, r.t = titre, n, S_.clock

    for i = 1, n do
        local l = r.lignes[i]
        if not l then l = {} r.lignes[i] = l end
        l[1] = net.ReadString()
        l[2] = net.ReadString()
    end

    S_.reveal = r
    surface.PlaySound("buttons/button17.wav")
end)

-- Ce que le reste du serveur peut demander sans charger tout le fichier.
function CL.IsActive()
    return S_.phase ~= PHASE_NONE
end

function CL.EstLanceur()
    return S_.phase ~= PHASE_NONE and S_.lanceur or false
end

-- Rechargement a chaud : si le fichier est re-inclus en pleine plongee, les
-- anciens hooks ont ete remplaces et plus rien ne tient l'ecran.
--
-- On REFERME plutot que de tenter de reprendre : l'etat conserve est partiel
-- (le filet de securite, la cinematique et la capture de binds vivaient dans
-- des closures qui n'existent plus), et un ecran noir a moitie ressuscite dont
-- rien ne peut sortir le joueur est pire qu'une remontee brutale. Le serveur,
-- lui, tient toujours son lien : il refermera de son cote.
if S_.phase ~= PHASE_NONE then
    hook.Add("DrawOverlay", HOOK_DRAW, Overlay)
    BloquerBinds()
    Fermer(0.5, "rechargement")
end

-- ───────────────────────────────────────────────────────────────
-- Apercu hors ligne
-- ───────────────────────────────────────────────────────────────
-- Regarder le rendu sans avoir a trouver une cible et attendre un cooldown de
-- deux minutes. Purement visuel : aucun message reseau n'est emis, tous les
-- clics sont sans effet cote serveur.
concommand.Add("ark_sonde_apercu", function(_, _, args)
    local role = (args[1] == "cible") and false or true
    Ouvrir(role, LocalPlayer(), 1.5, 60, 120)

    -- Marque APRES Ouvrir (qui appelle ResetState). Sans ce drapeau, la scene
    -- n'avait aucune fermeture possible : pas de lien serveur, donc pas de
    -- message de fin, et G n'etait ecoute que pour le lanceur.
    S_.apercu = true
    for r = 1, 8 do S_.couts[r] = 8 + r * 3 end
    S_.resist = 22
    PushJournal("Apercu local — aucun effet reel.", COL_DIM)
    PushJournal("G pour remonter.", COL_DIM)
end, nil, "Apercu de l'espace mental. Argument : lanceur (defaut) ou cible. G pour sortir.")


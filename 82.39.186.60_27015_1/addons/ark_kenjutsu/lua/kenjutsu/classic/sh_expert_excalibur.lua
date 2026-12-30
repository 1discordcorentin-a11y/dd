-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/kenjutsu/classic/sh_expert_excalibur.lua
-- ═══════════════════════════════════════════════════════════════
--  EXCALIBUR (rang S) — la geometrie partagee client / serveur
-- ═══════════════════════════════════════════════════════════════
--
-- Le lanceur saute, charge en l'air pendant que la souris oriente la frappe,
-- puis une immense epee de chakra s'abat : la zone touchee est la ligne de
-- sol que la lame recouvre. Ce fichier tient tout ce que le serveur et les
-- clients doivent calculer A L'IDENTIQUE :
--  · le calendrier de la technique, tire de `impact_time` et `duration` ;
--  · la visee : point d'atterrissage et validite d'une direction ;
--  · la ligne de sol (memes traces des deux cotes, decor en briques seul) ;
--  · la position du lanceur et l'inclinaison de la lame a chaque instant ;
--  · le point de la ligne le plus proche d'une cible (zone et repulsion).
-- Le serveur s'en sert pour deplacer et frapper, le client pour dessiner :
-- la direction choisie, la lame dessinee et la zone touchee sont une seule
-- et meme geometrie.
--
-- Les gestes du lanceur (saut, lame levee, frappe) sont declares ici au
-- format de sh_clips.lua : ils passent par le lecteur de combos comme toutes
-- les techniques du style, seul chemin que l'animation de deplacement laisse
-- passer (sh_movement_anims.lua s'efface devant arkaia_ken_classic_*).
--
-- Charge APRES sh_expert.lua (registre, assets, clips experts).

local K = ARK_KEN_CLASSIC
if not K or not K.Expert then return end
local X = K.Expert
local G = X.ExcaliburGeo or {}
X.ExcaliburGeo = G

G.JUTSU = "ken_expert_excalibur"
G.NET = "arkaia_kenexpert_excalibur"
-- Genres de message (UInt 2).
G.DEPART, G.VERROU, G.IMPACT, G.ARRET = 0, 1, 2, 3
-- Gerbes de l'impact (cl_expert_excalibur.lua, V.Jet) : 1 = pcf v2 repare s'il
-- est publie, sinon un coup bleu complet ; 0 = toujours ce coup bleu.
-- Secours de session : jamais archive (OPTIMISATION §8 bis).
if CreateConVar then
    CreateConVar("ark_ken_excalibur_effets", "1", FCVAR_REPLICATED,
        "Excalibur : 1 gerbes aux materiaux livres, 0 effets de remplacement", 0, 1)
end

-- ── LA FORME DU GESTE ─────────────────────────────────────────────────────
-- Geometrie de la choregraphie, pas de l'equilibrage : hauteur du saut,
-- recul du point d'atterrissage, traces de sol. Les valeurs de jeu (degats,
-- longueur, largeur, repulsion, instants) ne vivent que dans le niveau.
G.HAUTEUR = 580          -- hauteur visee du saut
G.HAUTEUR_MIN = 160      -- en dessous (plafond bas), la technique est refusee
G.PLAFOND_MARGE = 6      -- garde sous le plafond
G.RECUL = 320            -- l'atterrissage, devant le point de depart
G.TRACE_HAUT = 80        -- recherche du sol d'atterrissage, au-dessus...
G.TRACE_BAS = 220        -- ... et au-dessous du point de depart
G.NORMALE_SOL = 0.65     -- pente la plus forte acceptee pour atterrir
G.TOLERANCE_ROUTE = 16   -- (carre) ecart tolere au bout de la descente
G.SEGMENTS = 48          -- la ligne de sol : 49 points sur blade_length
G.LIGNE_HAUT = 160       -- chaque point cherche le sol de 160 au-dessus...
G.LIGNE_BAS = 2048       -- ... a 2048 au-dessous de la hauteur d'atterrissage
G.ZONE_BAS = 48          -- la zone commence un peu sous le sol de la ligne
G.PRISE_HAUT = 60        -- hauteur de la main au-dessus des pieds a l'impact
G.PRISE_AVANT = 15       -- ... et en avant (repli quand l'os est absent)
G.LAME_LARGEUR = 0.75    -- largeur de la lame = 0,75 x aoe_half_width
G.LAME_DEPART_L, G.LAME_DEPART_W = 45, 2 -- taille de la lame a son apparition
G.ELEVATION_DEPART = 60  -- la lame sort devant, a 60 degres...
G.ELEVATION_TENUE = 140  -- ... puis se leve derriere le lanceur (40 degres au-dessus de l'horizon)

-- ── LE CALENDRIER ─────────────────────────────────────────────────────────
-- Les instants de la sequence validee, ou l'impact tombait a 5,8 s. Chacun
-- devient une fraction de `impact_time` : regler l'instant de l'impact au
-- panneau etire ou resserre toute la choregraphie qui le precede. Le retour
-- du controle suit l'impact dans la meme proportion, borne par `duration`
-- (fin des effets).
local REF = 5.8
local INSTANTS = {
    sautFin = 0.65,         -- fin de l'impulsion ; la charge commence (son)
    monteeFin = 1.3,        -- sommet atteint
    leveDebut = 0.65,       -- la lame se leve derriere le lanceur...
    leveFin = 1.55,         -- ... et y reste
    lameDebut = 0.8,        -- la lame de chakra apparait...
    lamePleine = 1.4,       -- ... et est pleinement visible
    croissanceDebut = 1.15, -- elle grandit...
    croissanceFin = 4.35,   -- ... jusqu'a blade_length
    auraPleine = 0.5,       -- l'aura de charge s'allume
    auraQ0 = 0.5,           -- puis s'elargit...
    auraQ1 = 4.7,           -- ... jusqu'a la frappe
    auraFonduDebut = 5.1,   -- et s'eteint jusqu'a l'impact
    frappe = 4.7,           -- fin de la charge : la direction se fige, la lame s'abat
    retour = 7.0,           -- le lanceur retrouve la main
}
-- Les cinq sons de la technique (X.Son.excalibur_<nom>).
G.SONS = { "jump", "charge", "swing", "impact", "explosion" }
G.DISSOLUTION = 0.38     -- la lame s'efface en 0,38 s apres l'impact

--- Le calendrier d'un lancer, depuis les valeurs du niveau. `T` est rempli
--- en place (une table par lancer).
function G.Temps(c, T)
    T = T or {}
    local I = tonumber(c and c.impact_time) or REF
    if I <= 0 then I = REF end
    local D = tonumber(c and c.duration) or I * (10.5 / REF)
    if D < I then D = I end
    local k = I / REF
    for nom, v in pairs(INSTANTS) do T[nom] = v * k end
    T.impact, T.duree = I, D
    if T.retour > D then T.retour = D end
    return T
end

local function Lisse(q)
    if q <= 0 then return 0 elseif q >= 1 then return 1 end
    return q * q * (3 - 2 * q)
end
G.Lisse = Lisse

-- ── LE PROFIL DE LA LAME ──────────────────────────────────────────────────
-- Le modele de la lame (X.Modele.excalibur_lame) mesure 100 de long et 6 de
-- large. Chaque station : { position le long de la lame (0 = prise, 1 =
-- pointe), demi-largeur, demi-epaisseur }, en unites du modele. Les stations
-- repetees au milieu servent de points d'appui aux rubans qui suivent la lame.
G.MODELE_LONGUEUR, G.MODELE_LARGEUR = 100, 6
local PROFIL = {
    { 0, 0.05, 0.018 }, { 0.03, 0.08, 0.02 }, { 0.04, 0.1, 0.025 }, { 0.063, 0.3, 0.04 },
    { 0.07, 4.8, 0.65 }, { 0.082, 5.2, 0.7 }, { 0.2, 5.2, 0.7 }, { 0.4, 5.2, 0.7 },
    { 0.6, 5.2, 0.7 }, { 0.8, 5.2, 0.7 }, { 0.84, 5.2, 0.7 }, { 0.92, 2.6, 0.35 }, { 1, 0, 0 },
}
G.PROFIL = PROFIL
local NPROFIL = #PROFIL

--- Demi-largeur et demi-epaisseur (unites du modele) a la position u.
function G.Section(u)
    if u <= 0 then return PROFIL[1][2], PROFIL[1][3] end
    for i = 2, NPROFIL do
        local b = PROFIL[i]
        if u <= b[1] then
            local a = PROFIL[i - 1]
            local q = (u - a[1]) / (b[1] - a[1])
            return a[2] + (b[2] - a[2]) * q, a[3] + (b[3] - a[3]) * q
        end
    end
    return 0, 0
end

--- Longueur et largeur de la lame a l'instant t, et sa croissance (0 a 1).
function G.Dimensions(T, t, longueur, largeur)
    local q = Lisse((t - T.croissanceDebut) / math.max(T.croissanceFin - T.croissanceDebut, 0.001))
    return G.LAME_DEPART_L + (longueur - G.LAME_DEPART_L) * q,
        G.LAME_DEPART_W + (largeur - G.LAME_DEPART_W) * q, q
end

--- L'elevation de la lame (degres au-dessus de l'horizon, dans le plan
--- vertical de la frappe) a l'instant t. Au-dela de 90, elle pointe derriere
--- le lanceur. A l'impact, la pointe touche le sol au bout de la ligne.
function G.Elevation(T, t, longueur)
    local tenue = G.ELEVATION_TENUE
    if t < T.leveDebut then return G.ELEVATION_DEPART end
    if t < T.leveFin then
        return G.ELEVATION_DEPART + (tenue - G.ELEVATION_DEPART) * Lisse((t - T.leveDebut) / (T.leveFin - T.leveDebut))
    end
    if t < T.frappe then return tenue end
    local fin = -math.deg(math.asin(math.min(1, G.PRISE_HAUT / math.max(longueur, G.PRISE_HAUT))))
    if t >= T.impact then return fin end
    -- La frappe accelere jusqu'au sol.
    local q = (t - T.frappe) / (T.impact - T.frappe)
    return tenue + (fin - tenue) * q * q
end

--- La ou le lanceur doit etre a l'instant t : montee, tenue au sommet, puis
--- descente vers le point d'atterrissage (`hit`, connu au verrou). Ecrit
--- dans `out` (un Vector reutilise).
function G.Trajectoire(T, t, origin, hauteur, hit, out)
    local x, y, z = origin.x, origin.y, origin.z
    if t < T.monteeFin then
        local q = 1 - math.max(t, 0) / T.monteeFin
        z = z + hauteur * (1 - q * q * q)
    elseif t < T.frappe or not hit then
        z = z + hauteur
    elseif t < T.impact then
        local q = Lisse((t - T.frappe) / (T.impact - T.frappe))
        x = x + (hit.x - x) * q
        y = y + (hit.y - y) * q
        z = z + hauteur + (hit.z - z - hauteur) * q
    else
        x, y, z = hit.x, hit.y, hit.z
    end
    out:SetUnpacked(x, y, z)
    return out
end

-- ── LA VISEE ──────────────────────────────────────────────────────────────
-- Structures de trace reutilisees : aucune table ni aucun vecteur par appel.
local VA, VB = Vector(), Vector()
local TRACE_CORPS = { start = VA, endpos = VB, mask = MASK_PLAYERSOLID, output = {} }
-- LES CORPS NE SONT PAS DU DECOR. Un ennemi au point d'impact ou sur la
-- descente invalidait la direction : la frappe partait de travers, ou
-- s'annulait au bout de la charge. Seul le decor compte (lanceur compris).
function G.DecorSeul(e)
    return not (IsValid(e) and (e:IsPlayer() or e:IsNPC()))
end

--- Une direction (yaw) donne un point d'atterrissage a RECUL devant le
--- depart. Elle est valable si ce point est un sol praticable ET si la
--- descente depuis le sommet l'atteint sans obstacle. Remplit `res`
--- (res.fx, res.fy, res.yaw, res.valid, res.hit : Vector reutilise).
function G.Visee(p, origin, hauteur, yaw, mins, maxs, res)
    yaw = math.NormalizeAngle(yaw)
    local r = math.rad(yaw)
    local fx, fy = math.cos(r), math.sin(r)
    local gx, gy = origin.x + fx * G.RECUL, origin.y + fy * G.RECUL
    VA:SetUnpacked(gx, gy, origin.z + G.TRACE_HAUT)
    VB:SetUnpacked(gx, gy, origin.z - G.TRACE_BAS)
    -- Le point d'impact, lui, compte les corps : on n'atterrit pas sur la
    -- tete de quelqu'un. La descente et le plafond ne les voient pas.
    TRACE_CORPS.mins, TRACE_CORPS.maxs, TRACE_CORPS.filter = mins, maxs, p
    local tr = util.TraceHull(TRACE_CORPS)
    local ok = tr.Hit and not tr.StartSolid and not tr.AllSolid and tr.HitNormal.z >= G.NORMALE_SOL
    local ent = tr.Entity
    if ok and IsValid(ent) and (ent:IsPlayer() or ent:IsNPC()) then ok = false end
    local hit = res.hit
    if not hit then hit = Vector(); res.hit = hit end
    if tr.Hit and tr.HitPos then
        hit:SetUnpacked(tr.HitPos.x, tr.HitPos.y, tr.HitPos.z)
    else
        hit:SetUnpacked(gx, gy, origin.z)
    end
    if ok then
        VA:SetUnpacked(origin.x, origin.y, origin.z + hauteur)
        VB:SetUnpacked(hit.x, hit.y, hit.z)
        TRACE_CORPS.filter = G.DecorSeul
        local route = util.TraceHull(TRACE_CORPS)
        ok = not route.StartSolid and not route.AllSolid
            and (not route.Hit or route.HitPos:DistToSqr(VB) <= G.TOLERANCE_ROUTE)
    end
    res.fx, res.fy, res.yaw, res.valid = fx, fy, yaw, ok and true or false
    return res
end

-- ── LA LIGNE DE SOL ───────────────────────────────────────────────────────
local LA, LB = Vector(), Vector()
local TRACE_SOL = { start = LA, endpos = LB, mask = MASK_SOLID_BRUSHONLY, output = {} }

--- Les points du sol sous la lame abattue, de `hit` vers l'avant, sur
--- `longueur`. Decor en briques seulement : le meme resultat chez le serveur
--- et chez chaque client. S'arrete au premier trou (bord de carte, vide).
--- Remplit `out` (Vectors reutilises), rend le nombre de points.
function G.Ligne(hit, fx, fy, longueur, filtre, out)
    local seg = G.SEGMENTS
    TRACE_SOL.filter = filtre
    local n = 0
    for i = 0, seg do
        local d = i / seg * longueur
        local x, y = hit.x + fx * d, hit.y + fy * d
        LA:SetUnpacked(x, y, hit.z + G.LIGNE_HAUT)
        LB:SetUnpacked(x, y, hit.z - G.LIGNE_BAS)
        local tr = util.TraceLine(TRACE_SOL)
        if not tr.Hit or tr.StartSolid then break end
        n = n + 1
        local v = out[n]
        if not v then v = Vector(); out[n] = v end
        v:SetUnpacked(tr.HitPos.x, tr.HitPos.y, tr.HitPos.z)
    end
    for i = n + 1, #out do out[i] = nil end
    return n
end

--- Le point de la ligne le plus proche de (x, y), dans le plan : rend
--- px, py, pz, la direction du segment (dx, dy) et la distance au carre.
function G.PlusProche(ligne, n, x, y)
    local best, bx, by, bz, sx, sy = math.huge
    for i = 1, n - 1 do
        local a, b = ligne[i], ligne[i + 1]
        local dx, dy = b.x - a.x, b.y - a.y
        local q = ((x - a.x) * dx + (y - a.y) * dy) / math.max(dx * dx + dy * dy, 0.001)
        if q < 0 then q = 0 elseif q > 1 then q = 1 end
        local px, py = a.x + dx * q, a.y + dy * q
        local d2 = (x - px) * (x - px) + (y - py) * (y - py)
        if d2 < best then
            best, bx, by, bz, sx, sy = d2, px, py, a.z + (b.z - a.z) * q, dx, dy
        end
    end
    if not bx then return nil end
    return bx, by, bz, sx, sy, best
end

--- La cible (centre, pieds) est-elle dans la zone : a moins de `demi` de la
--- ligne dans le plan, les pieds entre le sol de la ligne (moins ZONE_BAS) et
--- `hauteur` au-dessus ? Rend le point le plus proche et la direction du
--- segment, ou nil.
function G.DansZone(ligne, n, demi, hauteur, centre, pieds)
    local cx, cy, cz, dx, dy, d2 = G.PlusProche(ligne, n, centre.x, centre.y)
    if not cx or d2 > demi * demi then return nil end
    if pieds.z < cz - G.ZONE_BAS or pieds.z > cz + hauteur then return nil end
    return cx, cy, cz, dx, dy
end

-- ── LES GESTES ────────────────────────────────────────────────────────────
-- arkaia_07_jump et arkaia_m_sd_attack_sword_06_verticalslashing (50 images a
-- 30 i/s) existent deja sur le serveur. Les cycles sont ceux de la sequence
-- validee : saut de 0 a 0,765 ; lame levee de 0,03 a 0,22 puis tenue ;
-- frappe de 0,22 a 0,40 ; retombee de 0,40 a 0,99. Les deux tenues durent
-- plus que n'importe quelle charge : la phase suivante les coupe, et le
-- serveur les relance si une charge reglee tres longue les epuise.
local SAUT, TAILLE = "arkaia_07_jump", "arkaia_m_sd_attack_sword_06_verticalslashing"
local TENUE = 8
local function Clip(nom, sequence, images, debut, fin, duree)
    local n = fin - debut
    K.Data[nom] = { name = nom, sequence = sequence, source_frames = images,
        frame_start = debut, frame_end = fin, frames = n,
        fps = n > 0 and n / duree or 30, duration = duree, blend = 0.06 }
end
function G.DeclarerClips()
    -- 48 images : 36/47 = 0,766, le cycle atteint a la fin de l'impulsion.
    Clip("expert_excalibur_saut", SAUT, 48, 0, 36, 0.65)
    Clip("expert_excalibur_leve", TAILLE, 50, 1.47, 10.78, 0.9)
    Clip("expert_excalibur_charge", TAILLE, 50, 10.78, 10.78, TENUE)
    Clip("expert_excalibur_frappe", TAILLE, 50, 10.78, 19.6, 1.1)
    Clip("expert_excalibur_frappe_tenue", TAILLE, 50, 19.6, 19.6, TENUE)
    Clip("expert_excalibur_retombee", TAILLE, 50, 19.6, 48.51, 1.2)
end
G.CLIPS = { "expert_excalibur_saut", "expert_excalibur_leve", "expert_excalibur_charge",
    "expert_excalibur_frappe", "expert_excalibur_frappe_tenue", "expert_excalibur_retombee" }
G.TENUES = { expert_excalibur_charge = true, expert_excalibur_frappe_tenue = true }

G.DeclarerClips()
if K.RegisterTechniqueClips then K.RegisterTechniqueClips() end

--- La duree reelle d'un geste (cadence du style comprise).
function G.DureeClip(nom)
    local combo = ARK_COMBOS and ARK_COMBOS["arkaia_ken_classic_action_" .. nom]
    if combo and combo.duration then return combo.duration end
    local d = K.Data[nom]
    return d and d.duration or 0
end

--- Les durees des gestes animes, lues une fois par lancer.
function G.DureesClips()
    return { saut = G.DureeClip("expert_excalibur_saut"), leve = G.DureeClip("expert_excalibur_leve"),
        frappe = G.DureeClip("expert_excalibur_frappe"), retombee = G.DureeClip("expert_excalibur_retombee") }
end

--- Le geste qui doit jouer a l'instant t, ou nil (plus rien d'impose : le
--- lanceur retombe dans sa pose de combat). Les gestes animes gardent leur
--- duree `d` (G.DureesClips) ; seules les tenues s'etirent avec le calendrier.
function G.ClipVoulu(T, t, d)
    if t < T.frappe then
        if t < d.saut then return "expert_excalibur_saut" end
        if t < d.saut + d.leve then return "expert_excalibur_leve" end
        return "expert_excalibur_charge"
    elseif t < T.impact then
        if t - T.frappe < d.frappe then return "expert_excalibur_frappe" end
        return "expert_excalibur_frappe_tenue"
    elseif t < T.retour and t - T.impact < d.retombee then
        return "expert_excalibur_retombee"
    end
    return nil
end


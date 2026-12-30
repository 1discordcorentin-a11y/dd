-- oink.industries
-- lua source: addons/ark_meteo/lua/autorun/client/cl_meteo.lua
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

--
--  ARK_METEO — LE RENDU, ENTIÈREMENT LOCAL
--
--  Le serveur ne dit qu'une chose : la clé du temps (variable globale). Tout le
--  reste se décide ici, autour de MA caméra.
--
--  QUAND IL NE FAIT RIEN, CE FICHIER NE COÛTE RIEN. Un minuteur lit la clé une
--  fois par seconde ; les hooks de rendu ne sont accrochés que pendant une
--  météo et retirés à la fin du fondu de sortie.
--
--  LES PARTICULES. Deux émetteurs Lua (simulés et dessinés par le moteur) :
--    · proches : un flocon / une goutte par particule, dans un disque autour de
--      la caméra ;
--    · nappes  : de grandes particules lointaines portant chacune des dizaines
--      de petits flocons (ou de traits de pluie) : la densité au loin pour
--      quelques dizaines de particules seulement.
--  Leur nombre est BORNÉ (config × mode /fps × réglage du joueur × fondu).
--
--  JAMAIS SOUS UN TOIT. La map est découpée en colonnes (192 u). Chaque colonne
--  est sondée UNE fois : on remonte jusqu'au ciel en traversant les toits, ce
--  qui donne le sol où la neige se pose (rue, toit, rive) et la hauteur du
--  ciel. Le résultat est gardé en cache ; seules les colonnes inconnues sont
--  sondées, huit au plus par image. Une particule naît dans une colonne ouverte
--  et meurt quand elle touche son sol.
--
--  AUCUNE ALLOCATION PAR IMAGE dans ce fichier : vecteurs de travail réutilisés,
--  traces avec table de sortie, pas de table, pas de chaîne, pas de couleur.
--  (Le moteur crée l'objet de chaque particule ajoutée ; leur nombre est borné.)
--
--  LE BROUILLARD SE MÊLE À CELUI DU CYCLE JOUR / NUIT : le cycle appelle
--  `ARK_METEO_BRUME` dans son propre hook. Sans cycle (autre map), on pose le
--  brouillard nous-mêmes. Plus aucun voile noir sur l'écran : Slayn ne veut pas
--  de filtre d'écran (14/11).

if not CLIENT then return end

local M   = ARK_METEO
local CFG = M.Reglages

local cvDensite = CreateClientConVar("ark_meteo_densite", "1", true, false,
    "Particules de meteo (neige, pluie) : 0 = aucune, 1 = normal.", 0, 1)
local cvVolume = CreateClientConVar("ark_meteo_volume", "1", true, false,
    "Volume de la pluie et du vent (0 a 1).", 0, 1)

local MAT_FLOCON  = Material("slayn/arkaia/arkaia_meteo/arkaia_flocon")
local MAT_NFLOC   = Material("slayn/arkaia/arkaia_meteo/arkaia_flocons_nappe")
local MAT_GOUTTE  = Material("slayn/arkaia/arkaia_meteo/arkaia_goutte")
local MAT_NGOUT   = Material("slayn/arkaia/arkaia_meteo/arkaia_gouttes_nappe")

local floor, sqrt, cos, sin, min, max, abs, rand = math.floor, math.sqrt, math.cos, math.sin, math.min, math.max, math.abs, math.random
local TAU = math.pi * 2
local function Rand(a, b) return a + (b - a) * rand() end
local function Lerp3(a, b, t) return a + (b - a) * t end

-- ── ÉTAT ────────────────────────────────────────────────────────────────────

local cle      = ""      -- clé annoncée par le serveur
local T        = nil     -- temps affiché (peut être en fondu de sortie)
local I        = 0       -- intensité 0..1
local cibleI   = 0
local bascule  = false   -- un autre temps attend la fin du fondu de sortie
local suivant  = nil
local actif    = false
local charge   = RealTime()

local oeil     = Vector()
local dehors   = true
local mult     = 1       -- mode /fps × réglage du joueur
local estUltra = false   -- mode /fps ULTRA (relu avec mult)
local cvUltraPluie       -- coupe-circuit serveur ark_ultra_pluie_reduite (sh_ark_hud_reglages.lua)
local cycleOk  = false
local ventX, ventY = 0, 0
local cR, cG, cB = 255, 255, 255
local tPrec, tLent, tPerf = 0, 0, 0
local accP, accN = 0, 0

local emP, emN           -- émetteurs (proches, nappes)
local son                -- boucle de son

-- vecteurs de travail (jamais alloués dans les hooks)
local vPos, vVel = Vector(), Vector()

-- ── GRILLE DU CIEL ──────────────────────────────────────────────────────────

local COL     = CFG.colonne
local RESONDE = CFG.resonde_dz
local cSol, cCiel, cZ = {}, {}, {}   -- [clé] = z du sol (false = fermée), z du ciel, z de la sonde
local nCache  = 0
local QMAX    = 512
local qK, qX, qY = {}, {}, {}        -- file des colonnes à sonder (anneau)
local qTete, qN = 1, 0
local enFile  = {}

local trH = { start = Vector(), endpos = Vector(), mask = MASK_SOLID_BRUSHONLY, output = {} }
local trB = { start = Vector(), endpos = Vector(), mask = bit.bor(MASK_SOLID_BRUSHONLY, MASK_WATER), output = {} }
local trL = { start = Vector(), endpos = Vector(), mask = MASK_SOLID_BRUSHONLY, output = {} }
local HAUT = 14000
local DECAL = { 120, 0, -120, 0, 0, 120, 0, -120 }

--- UN MODÈLE N'EST UN TOIT QUE S'IL EST LARGE. Les câbles électriques, les
--- guirlandes de lanternes et les branches sont des modèles solides : pris pour
--- des toits, ils arrêtaient la neige en l'air au-dessus des rues (24/11, banc :
--- 33 colonnes sur 142 bloquées place de Konoha). Quatre traces courtes autour
--- du point touché : si trois retrouvent une surface à la même hauteur, c'est un
--- toit ou un auvent ; sinon on passe au travers.
local function Large(x, y, hz)
    local r = trL.output
    local n = 0
    for i = 1, 7, 2 do
        local ax, ay = x + DECAL[i], y + DECAL[i + 1]
        trL.start:SetUnpacked(ax, ay, hz - 64)
        trL.endpos:SetUnpacked(ax, ay, hz + 64)
        util.TraceLine(trL)
        if r.Hit then n = n + 1 end
    end
    return n >= 3
end

--- Le sol sous (x, y, z0) : surface de l'eau comprise, objets fins traversés.
local function SolSous(x, y, z0)
    local b = trB.output
    local z, fin = z0, z0 - 9000
    for _ = 1, 4 do
        trB.start:SetUnpacked(x, y, z)
        trB.endpos:SetUnpacked(x, y, fin)
        util.TraceLine(trB)
        if not b.Hit then return fin end
        if b.StartSolid then
            if b.AllSolid or not b.FractionLeftSolid then return z end
            z = z + (fin - z) * b.FractionLeftSolid - 2
        elseif b.HitTexture == "**studio**" and not Large(x, y, b.HitPos.z) then
            z = b.HitPos.z - 1
        else
            return b.HitPos.z
        end
    end
    return z
end

--- Remonte la colonne (x, y) depuis z0 jusqu'au ciel, en traversant plafonds,
--- toits et objets fins. Rend le sol sur lequel la neige se pose (rue, toit,
--- auvent) et la hauteur du ciel, ou false si le ciel n'est jamais vu.
local function Sonder(x, y, z0)
    local r = trH.output
    local sol, passer = nil, false
    local z = z0
    for _ = 1, 7 do
        trH.start:SetUnpacked(x, y, z)
        trH.endpos:SetUnpacked(x, y, z + HAUT)
        util.TraceLine(trH)
        if r.StartSolid then
            if r.AllSolid or not r.FractionLeftSolid then return false end
            local sortie = z + HAUT * r.FractionLeftSolid
            if not passer then sol = sortie end      -- dessus d'un toit : la neige s'y pose
            passer = false
            z = sortie + 2
        elseif r.HitSky or not r.Hit then
            local ciel = r.Hit and r.HitPos.z or (z + HAUT)
            if sol then return sol, ciel end
            return SolSous(x, y, z0), ciel            -- parti à l'air libre : le sol est dessous
        else
            -- un plafond ou un modèle : on repart dedans pour le traverser
            passer = r.HitTexture == "**studio**" and not Large(x, y, r.HitPos.z)
            z = r.HitPos.z + 1
        end
    end
    return false
end

local function Vider()
    cSol, cCiel, cZ, enFile = {}, {}, {}, {}
    nCache, qN = 0, 0
end

--- Lecture d'une colonne : sol, ciel ; nil si inconnue (mise en file), false si fermée.
local function Colonne(x, y, ez)
    local cx, cy = floor(x / COL), floor(y / COL)
    local k = (cx + 512) * 1024 + (cy + 512)
    local s = cSol[k]
    if s == nil or abs(cZ[k] - ez) > RESONDE then
        if not enFile[k] and qN < QMAX then
            enFile[k] = true
            local i = (qTete + qN - 1) % QMAX + 1
            qK[i], qX[i], qY[i] = k, (cx + 0.5) * COL, (cy + 0.5) * COL
            qN = qN + 1
        end
        return nil
    end
    if s == false then return false end
    return s, cCiel[k]
end

local function Sondes(ez)
    local n = min(qN, CFG.sondes_par_image)
    for _ = 1, n do
        local i = qTete
        local k = qK[i]
        local s, c = Sonder(qX[i], qY[i], ez)
        if cSol[k] == nil then nCache = nCache + 1 end
        cSol[k] = s or false
        cCiel[k] = c or 0
        cZ[k] = ez
        enFile[k] = nil
        qTete = qTete % QMAX + 1
        qN = qN - 1
    end
    if nCache > 9000 then Vider() end
end

-- ── PARTICULES ──────────────────────────────────────────────────────────────

--- CONTRÔLE EXACT DE CHAQUE PARTICULE. Une colonne fait 192 u : celle dont le
--- centre est dans la rue déborde dans le bâtiment voisin, et des flocons
--- tombaient dans une pièce, contre le mur (banc du 25/11). Chaque candidate est
--- donc vérifiée par UNE trace vers le ciel de sa colonne :
---   · dehors, depuis son point d'apparition (rien au-dessus d'elle : ni toit,
---     ni auvent, ni balcon) ;
---   · caméra sous un toit, depuis la hauteur de la caméra (un flocon apparu
---     au-dessus du toit tomberait au travers, dans la pièce).
--- Une trace par particule créée (≈ 240 / s au pire), jamais par image.
local trI = { start = Vector(), endpos = Vector(), mask = MASK_SOLID_BRUSHONLY, output = {} }
--- `solOk` : le départ peut être dans le sol (point d'arrivée posé sur une pente,
--- un escalier) sans que cela compte comme un toit.
local function Couvert(x, y, depuis, ciel, solOk)
    if depuis >= ciel - 8 then return false end
    trI.start:SetUnpacked(x, y, depuis)
    trI.endpos:SetUnpacked(x, y, ciel - 4)
    util.TraceLine(trI)
    local r = trI.output
    if r.StartSolid and solOk then return false end
    return r.Hit and not r.HitSky
end

local aNappe = 130
local function PenserNappe(p)
    local t, d = p:GetLifeTime(), p:GetDieTime()
    local f = min(1, t / 1.6, (d - t) / 1.6)
    if f < 0 then f = 0 end
    local a = aNappe * f
    p:SetStartAlpha(a)
    p:SetEndAlpha(a)
    p:SetNextThink(CurTime() + 0.1)
end

local function Proche(ex, ey, ez, neige)
    local fall = Rand(T.chute[1], T.chute[2])
    local hz = Rand(CFG.haut_min, CFG.haut_max)
    local vie0 = (hz + 64) / fall
    -- rand()^0,7 (et non la racine, uniforme en surface) : plus de flocons près de
    -- la caméra, là où on les voit ; le lointain garde de quoi donner la profondeur.
    local r = (T.rayon or CFG.rayon_proche) * rand() ^ 0.7
    local a = rand() * TAU
    local x = ex + cos(a) * r - ventX * vie0 * 0.5
    local y = ey + sin(a) * r - ventY * vie0 * 0.5
    local s, c = Colonne(x, y, ez)
    if not s then return end
    if s > ez + 900 or (not dehors and s > ez + 48) then return end
    local z = ez + hz
    if z > c - 8 then z = c - 8 end
    local j = neige and 8 or 4
    local vx, vy = ventX + Rand(-j, j), ventY + Rand(-j, j)
    local vie = (z - s) / fall
    if vie <= 0.05 then return end
    if vie > 14 then vie = 14 end
    -- LE VENT DÉPLACE LA PARTICULE PENDANT SA CHUTE (200 à 300 u pour un flocon) et
    -- elle ne heurte rien : née dans la rue, elle traversait le mur d'un magasin
    -- (banc du 25/11). Le point d'ARRIVÉE est donc contrôlé comme le départ :
    -- colonne connue et ouverte, rien au-dessus. Elle meurt sur le plus haut des
    -- deux sols.
    local lx, ly = x + vx * vie, y + vy * vie
    local s2, c2 = Colonne(lx, ly, ez)
    if not s2 then return end
    if s2 > s then
        vie = (z - s2) / fall
        if vie <= 0.05 then return end
    end
    if Couvert(x, y, dehors and z or ez, c) then return end
    if Couvert(lx, ly, dehors and (s2 + 16) or ez, c2, dehors) then return end

    vPos:SetUnpacked(x, y, z)
    local p = emP:Add(neige and MAT_FLOCON or MAT_GOUTTE, vPos)
    if not p then return end
    vVel:SetUnpacked(vx, vy, -fall)
    p:SetVelocity(vVel)
    p:SetDieTime(vie)
    p:SetColor(cR, cG, cB)
    if neige then
        local t = Rand(T.taille[1], T.taille[2])
        p:SetStartSize(t)
        p:SetEndSize(t)
        p:SetStartAlpha(240)
        p:SetEndAlpha(240)
        p:SetRoll(rand() * TAU)
        p:SetRollDelta(Rand(-1.5, 1.5))
    else
        -- Goutte = sprite simple portant un trait vertical fin (texture 32 x 256) :
        -- la taille est la hauteur du trait. Le mode « étiré par la vitesse »
        -- (SetVelocityScale) ne traçait rien de visible au banc (24/11).
        local t = Rand(T.taille[1], T.taille[2])
        p:SetStartSize(t)
        p:SetEndSize(t)
        p:SetStartAlpha(170)
        p:SetEndAlpha(170)
    end
end

local function Nappe(ex, ey, ez, neige)
    local r = Rand(CFG.nappe_min, CFG.nappe_max)
    local a = rand() * TAU
    local x, y = ex + cos(a) * r, ey + sin(a) * r
    local s, c = Colonne(x, y, ez)
    if not s then return end
    if not dehors and s > ez + 48 then return end
    local taille = neige and Rand(150, 270) or Rand(170, 300)
    local z = ez + Rand(-60, 620)
    if z > c - taille * 0.5 then z = c - taille * 0.5 end
    local bas = s + taille * 0.55
    if z <= bas + 40 then return end
    local fall = Rand(T.chute[1], T.chute[2]) * 0.85
    local vie = (z - bas) / fall
    if vie < 1.5 then return end
    if vie > 16 then vie = 16 end
    if Couvert(x, y, dehors and z or ez, c) then return end

    vPos:SetUnpacked(x, y, z)
    local p = emN:Add(neige and MAT_NFLOC or MAT_NGOUT, vPos)
    if not p then return end
    vVel:SetUnpacked(ventX * 0.9, ventY * 0.9, -fall)
    p:SetVelocity(vVel)
    p:SetDieTime(vie)
    p:SetStartSize(taille)
    p:SetEndSize(taille)
    p:SetColor(cR, cG, cB)
    p:SetRoll(rand() * TAU)
    p:SetStartAlpha(0)
    p:SetEndAlpha(0)
    p:SetThinkFunction(PenserNappe)
    p:SetNextThink(CurTime())
end

-- ── CE QUI CHANGE LENTEMENT (4 fois par seconde) ───────────────────────────

local JOUR_NEIGE, JOUR_PLUIE = { 242, 246, 252 }, { 176, 184, 198 }
local NUIT_NEIGE, NUIT_PLUIE = { 104, 116, 146 }, { 58, 64, 80 }

local function Lent(now)
    -- suis-je dehors ? la sonde des colonnes, mais au point EXACT de l'œil (une
    -- colonne de 192 u peut avoir son centre dehors alors que l'œil est dedans)
    local ex, ey, ez = oeil:Unpack()
    local s = Sonder(ex, ey, ez)
    dehors = s ~= false and s <= ez + 24

    -- teinte : nuit du cycle, brume de Kiri
    local zn, kiri = 0, false
    if ARK_CYCLE_ETAT then
        local zc, n = ARK_CYCLE_ETAT()
        zn = n or 0
        kiri = zc and zc.kiri or false
    end
    if T then
        local neige = T.type == "neige"
        local j, n = neige and JOUR_NEIGE or JOUR_PLUIE, neige and NUIT_NEIGE or NUIT_PLUIE
        local k = kiri and 0.86 or 1
        cR, cG, cB = Lerp3(j[1] * k, n[1], zn), Lerp3(j[2] * k, n[2], zn), Lerp3(j[3] * k, n[3], zn)
        aNappe = neige and Lerp3(150, 110, zn) or Lerp3(80, 55, zn)
    end

    -- vent : direction qui tourne lentement
    local v = T and T.vent or 0
    local ang = 0.6 + 0.5 * sin(now * 0.021)
    ventX, ventY = cos(ang) * v, sin(ang) * v

    -- son
    if son then
        local vol = (T and T.volume or 0) * I * cvVolume:GetFloat() * (dehors and 1 or CFG.volume_interieur)
        if not son:IsPlaying() then son:PlayEx(vol, 100) else son:ChangeVolume(vol, 0.3) end
    end

    -- mode /fps, réglage du joueur, cycle : toutes les 3 s
    if now >= tPerf then
        tPerf = now + 3
        local choix = file.Read("ark_fps_choice.txt", "DATA")
        mult = (CFG.perf[choix or "quality"] or 1) * cvDensite:GetFloat()
        estUltra = choix == "ultra"
        cycleOk = GetGlobalBool("ark_cycle_ok", false)
    end
end

-- ── BROUILLARD ──────────────────────────────────────────────────────────────

--- Appelée par le cycle jour / nuit avec SA brume ; rend la brume mêlée à la
--- météo. Six nombres en entrée, six en sortie : rien n'est alloué.
local function Brume(r, g, b, fs, fe, fm, scale, zn)
    local B = T and T.brouillard
    if not B or I <= 0 then return r, g, b, fs, fe, fm end
    zn = zn or 0
    -- la nuit, la brume prend la couleur de la nuit du cycle (sinon le lointain luirait)
    local n = zn * 0.85
    local wr, wg, wb = Lerp3(B.r, r, n), Lerp3(B.g, g, n), Lerp3(B.b, b, n)
    return Lerp3(r, wr, I), Lerp3(g, wg, I), Lerp3(b, wb, I),
        Lerp3(fs, B.debut * scale, I), Lerp3(fe, B.fin * scale, I), Lerp3(fm, max(fm, B.densite), I)
end

--- Sans cycle (autre map) : la météo pose son brouillard seule.
local function BrumeSeule(scale)
    if cycleOk then return end
    local B = T and T.brouillard
    if not B or I <= 0 then return end
    render.FogMode(MATERIAL_FOG_LINEAR)
    render.FogStart(B.debut * scale)
    render.FogEnd(B.fin * scale)
    render.FogMaxDensity(B.densite * I)
    render.FogColor(B.r, B.g, B.b)
    return true
end

-- ── LE MOTEUR (accroché seulement pendant une météo) ────────────────────────

local function CouperSon()
    if son then son:Stop() son = nil end
end

local function PoserSon()
    CouperSon()
    local lp = LocalPlayer()
    if not (T and T.son and IsValid(lp)) then return end
    son = CreateSound(lp, T.son)
    if son then son:PlayEx(0, 100) end
end

local Desactiver

local function Moteur()
    local now = RealTime()
    local dt = now - tPrec
    tPrec = now
    if dt > 0.2 then dt = 0.2 elseif dt < 0 then dt = 0 end

    if I < cibleI then I = min(cibleI, I + dt / CFG.fondu_entree)
    elseif I > cibleI then I = max(cibleI, I - dt / CFG.fondu_sortie) end
    if I <= 0 and cibleI <= 0 then
        if bascule then
            bascule, T, suivant = false, suivant, nil
            if not T then Desactiver() return end
            cibleI = 1
            PoserSon()
        else
            Desactiver()
            return
        end
    end

    if now >= tLent then tLent = now + 0.25 Lent(now) end

    local ex, ey, ez = oeil:Unpack()
    if qN > 0 then Sondes(ez) end

    if not (T and T.type) or mult <= 0 then return end
    if not IsValid(emP) then emP = ParticleEmitter(oeil, false) emP:SetNearClip(30, 90) end
    if not IsValid(emN) then emN = ParticleEmitter(oeil, false) emN:SetNearClip(280, 480) end
    emP:SetPos(oeil)
    emN:SetPos(oeil)

    local neige = T.type == "neige"
    local chute = (T.chute[1] + T.chute[2]) * 0.5

    -- Mode ULTRA sous une pluie forte : encore moins de gouttes (09/12/2026, chantier FPS).
    local m = mult
    if estUltra and T.type == "pluie" and (T.proches or 0) >= (CFG.pluie_forte_min or 1800) then
        cvUltraPluie = cvUltraPluie or GetConVar("ark_ultra_pluie_reduite")
        if cvUltraPluie == nil or cvUltraPluie:GetBool() then m = m * (CFG.perf_ultra_pluie_forte or 1) end
    end

    -- PROCHES : débit = cible / durée de vie moyenne
    local vieP = ((CFG.haut_min + CFG.haut_max) * 0.5 + 64) / chute
    accP = accP + (T.proches * m * I) / vieP * dt
    local n = floor(accP)
    accP = accP - n
    if n > 160 then n = 160 end
    for _ = 1, n do Proche(ex, ey, ez, neige) end

    -- NAPPES
    local vieN = 380 / (chute * 0.85)
    accN = accN + (T.nappes * m * I) / vieN * dt
    n = floor(accN)
    accN = accN - n
    if n > 8 then n = 8 end
    for _ = 1, n do Nappe(ex, ey, ez, neige) end
end

local function Oeil(origine) oeil:Set(origine) end

local function Activer()
    if actif then return end
    actif = true
    oeil:Set(EyePos())
    tPrec, tLent, tPerf = RealTime(), 0, 0
    hook.Add("RenderScene", "ARK_Meteo_Oeil", Oeil)
    hook.Add("Think", "ARK_Meteo_Moteur", Moteur)
    hook.Add("SetupWorldFog", "ARK_Meteo_Brume", function() return BrumeSeule(1) end)
    hook.Add("SetupSkyboxFog", "ARK_Meteo_Brume", BrumeSeule)
    ARK_METEO_BRUME = Brume
    PoserSon()
end

Desactiver = function()
    actif = false
    hook.Remove("RenderScene", "ARK_Meteo_Oeil")
    hook.Remove("Think", "ARK_Meteo_Moteur")
    hook.Remove("SetupWorldFog", "ARK_Meteo_Brume")
    hook.Remove("SetupSkyboxFog", "ARK_Meteo_Brume")
    ARK_METEO_BRUME = nil
    CouperSon()
    if IsValid(emP) then emP:Finish() end
    if IsValid(emN) then emN:Finish() end
    emP, emN = nil, nil
    T, I, cibleI, bascule, suivant = nil, 0, 0, false, nil
    accP, accN = 0, 0
end

-- ── CE QUE LE SERVEUR ANNONCE ───────────────────────────────────────────────

local premier = true

local function Changer(k)
    cle = k
    local nouveau = (k ~= "" and M.Temps[k]) or nil
    -- arrivée sur le serveur : le temps en cours s'affiche tout de suite
    local direct = premier and (RealTime() - charge) < 25
    premier = false

    if nouveau == T then
        if T then cibleI, bascule = 1, false end
        return
    end
    if not T then
        if not nouveau then return end
        T, cibleI, I = nouveau, 1, direct and 1 or 0
        Activer()
        return
    end
    -- un temps est affiché : il s'efface, puis le suivant (ou rien) prend sa place
    bascule, suivant, cibleI = true, nouveau, 0
end

timer.Create("ARK_Meteo_Etat", 1, 0, function()
    if not IsValid(LocalPlayer()) then return end
    local k = GetGlobal2String(M.GLOBALE, "")
    if k ~= cle or premier then Changer(k) end
end)

--- Pour le banc et le diagnostic (console : lua_run_cl ou ark_meteo_etat).
function M.Etat()
    return {
        cle = cle, temps = T and T.nom or "aucun", intensite = I, dehors = dehors, mult = mult,
        proches = IsValid(emP) and emP:GetNumActiveParticles() or 0,
        nappes = IsValid(emN) and emN:GetNumActiveParticles() or 0,
        colonnes = nCache, en_file = qN, cycle = cycleOk,
    }
end

concommand.Add("ark_meteo_etat", function()
    local e = M.Etat()
    print(string.format("[ark_meteo] %s (%s) intensite %.2f dehors %s mult %.2f proches %d nappes %d colonnes %d file %d cycle %s",
        e.temps, e.cle, e.intensite, tostring(e.dehors), e.mult, e.proches, e.nappes, e.colonnes, e.en_file, tostring(e.cycle)))
end)

hook.Add("ShutDown", "ARK_Meteo_Menage", function()
    CouperSon()
end)


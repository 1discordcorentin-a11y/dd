-- oink.industries
-- lua source: addons/ark_core/lua/ark_core/hud/cl_foot_circle.lua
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

-- Cercle au sol sous chaque joueur en mode combat : disque + anneau
-- tournant (texture blanche teintée). Couleur claire selon le village,
-- blanc par défaut (nukenin). Rendu 3D2D, suit le joueur, orienté pente.
-- ───────────────────────────────────────────────────────────────

if not CLIENT then return end

local MAT_BASE   = "slayn/arkaia/arkaia_foot_circle/arkaia_cercle_"
local CULL_DIST  = 4000
local RECT_SIZE  = 1150         -- unités 2D (scale 0.05 -> ~57u monde) : cercle fin
local DRAW_SCALE = 0.05
local SPIN_SPEED = 25

-- Opacité selon l'état
local ALPHA_COMBAT   = 1.0    -- mode combat : bien visible
local ALPHA_IDLE     = 0.30   -- hors combat : discret / transparent

-- Couleur du cercle : BLANC par defaut, BLEU pour un personnage d'animation,
-- ROUGE pour un Sannin.
--
-- On change de MATERIAU au lieu de teinter un cercle blanc. C'est pour ca que
-- l'ancienne coloration par village ne fonctionnait pas : surface.SetDrawColor
-- ne teinte une texture que si son .vmt declare "$vertexcolor 1", et aucun des
-- vmt arkaia_cercle_* ne le declare (UnlitGeneric + $translucent seulement).
-- La couleur demandee etait donc ignoree et tous les cercles restaient blancs.
--
-- Bleu et vert existaient deja en workshop. Le ROUGE n'existait pas : plutot
-- que d'ajouter une VTF, arkaia_cercle_red.vmt reutilise la texture BLANCHE et
-- la teinte avec $color2 — un multiplicateur applique par le moteur, qui lui
-- n'a pas besoin de $vertexcolor.
local matBase     = Material(MAT_BASE .. "white.vmt", "smooth")
local matLine     = Material(MAT_BASE .. "white_line.vmt", "smooth")
local matBaseAnim = Material(MAT_BASE .. "blue.vmt", "smooth")
local matLineAnim = Material(MAT_BASE .. "blue_line.vmt", "smooth")
local matBaseSan  = Material(MAT_BASE .. "red.vmt", "smooth")
local matLineSan  = Material(MAT_BASE .. "red_line.vmt", "smooth")
local matBaseNew  = Material(MAT_BASE .. "yellow.vmt", "smooth")
local matLineNew  = Material(MAT_BASE .. "yellow_line.vmt", "smooth")

-- Statut cache (poll 1s) : ni le grade ni le type de personnage ne changent en
-- cours de partie hors changement de perso, inutile de relire les netvars a
-- chaque frame et pour chaque joueur affiche.
--
-- PRIORITE : personnage d'animation AVANT Sannin. Le bleu signale qu'on a
-- affaire a un personnage hors RP, information qui prime sur son rang dans la
-- fiction — un PNJ d'animation joue souvent un Sannin, et il doit rester
-- identifiable comme tel. Inverser les deux tests suffit si tu preferes.
local function MaterialsFor(ply, t)
    local now = RealTime()
    if t._ArkCircleMatAt == nil or now > t._ArkCircleMatAt then
        t._ArkCircleIsAnim   = ply:GetNWBool("Ark_IsAnimChar", false)
        t._ArkCircleIsSannin = ply:GetNWString("CharacterGrade", "") == "sannin"
        -- JAUNE nouveau ninja : genin de moins de 24 h. Le serveur publie
        -- l'echeance en CurTime (repliquee), la comparaison locale suffit et
        -- le cercle s'eteint seul a l'expiration (granularite du poll 1 s).
        t._ArkCircleIsNew    = ply:GetNWFloat("Ark_NewbieUntil", 0) > CurTime()
        t._ArkCircleMatAt    = now + 1
    end

    if t._ArkCircleIsAnim   then return matBaseAnim, matLineAnim end
    if t._ArkCircleIsSannin then return matBaseSan,  matLineSan  end
    if t._ArkCircleIsNew    then return matBaseNew,  matLineNew  end
    return matBase, matLine
end

-- 19/12/2026 : les champs _ArkCircle* se lisent dans la table du joueur, sans passer par son
-- __index (meta Player, meta Entity, puis GetTable) a chaque lecture : une vingtaine par joueur et par passe.
local ENT_GetTable = FindMetaTable("Entity").GetTable
local drawCol = Color(255, 255, 255, 255)
local VEC_UP  = Vector(0, 0, 1)

-- 09/12 (FPS) : rejet hors champ. Avant, seul le demi-espace derriere la camera
-- etait saute : un joueur devant mais hors de l'ecran payait trace + passe 3D2D.
-- Pyramide prudente (meme methode que ark_futon_yu/cl_rendu.lua) : fov lu comme
-- horizontal reel OU « 4:3 », +15 %, et une sphere qui couvre tout le cercle,
-- qu'il soit sous les pieds ou jusqu'a 120 u plus bas (sol trace). Le fondu
-- combat/hors combat continue d'avancer hors champ : au retour a l'ecran, le
-- cercle est exactement dans l'etat qu'il aurait eu.
-- Reflet de l'eau : le cercle suit son joueur (voir VueMaj).
-- Coupe-circuit serveur : ark_hud_cercles_rapides 0 (ancien chemin complet).
local cvRapide
local sqrt, tan, rad, max = math.sqrt, math.tan, math.rad, math.max
-- Etat de la vue en upvalues (lus par joueur et par passage : plus rapides qu'une table).
local vOn, vReflet = false, false
local aspEcran = 16 / 9   -- dernier rapport largeur / hauteur vu a l'ecran (sans cible de rendu)
local tx, ty, kx, ky = 1, 1, 1.5, 1.5
local ex, ey, ez, fx, fy, fz, rx, ry, rz, ux, uy, uz = 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
-- Vues de l'eau, par nom de cible : 1 = refraction, 2 = reflet (meme table que cl_ark_refraction_legere.lua).
local RT_EAU = { _rt_waterreflection = 2, _rt_waterrefraction = 1 }
local vuesCibles = setmetatable({}, {__mode = "k"})

local function VueMaj()
    vOn, vReflet = false, false
    local rt = render.GetRenderTarget()
    if rt ~= nil then
        local eau = vuesCibles[rt]
        if not eau then
            eau = RT_EAU[string.lower(rt:GetName() or "")] or 0
            vuesCibles[rt] = eau
        end
        if eau == 0 then return end   -- autre cible (camera, miroir) : rien de saute
        -- Reflet : un joueur que cl_ark_refraction_legere.lua n'y dessine plus (loin de l'oeil
        -- reflechi) n'y a plus de cercle non plus, sinon le cercle flotte seul sur l'eau.
        vReflet = eau == 2
    end
    -- Bornes du champ recalculees a CHAQUE passage : le reflet de l'eau passe avant l'ecran et
    -- sa cible n'a pas forcement les proportions de l'ecran. Rapport largeur / hauteur le plus
    -- prudent entre la vue en cours, ScrW / ScrH et le dernier ecran vu (plus large = plus de
    -- champ horizontal, plus etroit = plus de champ vertical).
    local okv, vs = pcall(render.GetViewSetup)
    if not (okv and type(vs) == "table" and tonumber(vs.fov) and vs.fov > 1 and vs.fov < 179) then return end
    local fov = vs.fov   -- champ inconnu : rien n'est saute dans ce passage
    local W, H = ScrW(), ScrH()
    local aMin, aMax = aspEcran, aspEcran
    if W > 0 and H > 0 then
        local a = W / H
        if rt == nil then aspEcran = a end
        if a < aMin then aMin = a end
        if a > aMax then aMax = a end
    end
    local a = tonumber(vs.aspect)
    if not (a and a > 0.2 and a < 6) and tonumber(vs.width) and tonumber(vs.height) and vs.height > 0 then
        a = vs.width / vs.height
    end
    if a and a > 0.2 and a < 6 then
        if a < aMin then aMin = a end
        if a > aMax then aMax = a end
    end
    local th = tan(rad(fov) * 0.5)
    tx = th * max(1, 0.75 * aMax) * 1.15
    ty = th * max(1 / aMin, 0.75) * 1.15
    kx, ky = sqrt(1 + tx * tx), sqrt(1 + ty * ty)
    local e, an = EyePos(), EyeAngles()
    local f, r, u = an:Forward(), an:Right(), an:Up()
    ex, ey, ez = e.x, e.y, e.z
    fx, fy, fz = f.x, f.y, f.z
    rx, ry, rz = r.x, r.y, r.z
    ux, uy, uz = u.x, u.y, u.z
    vOn = true
end

-- Sphere du cercle (centre 55 u sous l'origine, rayon 44 u x echelle + 70) hors de la pyramide.
local function HorsChamp(pos, scaleMdl)
    local rr = 44 * scaleMdl + 70
    local dx, dy, dz = pos.x - ex, pos.y - ey, pos.z - 55 - ez
    local c = dx * fx + dy * fy + dz * fz
    local h = dx * rx + dy * ry + dz * rz
    if h < 0 then h = -h end
    if h > tx * c + rr * kx then return true end
    local v = dx * ux + dy * uy + dz * uz
    if v < 0 then v = -v end
    return v > ty * c + rr * ky
end

-- 09/12/2026 (FPS, idee de la conversation des cosmetiques) : mode « lot », ecran seulement. Au lieu d'un
-- cam.Start3D2D et de deux dessins par joueur, les cercles s'accumulent dans un lot, dessine en un mesh par
-- materiau (disques puis anneaux). Coins calcules comme cam.Start3D2D (wiki : +x suit Forward, +y suit Right,
-- echelle DRAW_SCALE), ordre des coins de surface (TL, TR, BR, BL) donc meme face visible, meme couleur de
-- sommet (blanc, alpha du fondu), rotation de DrawTexturedRectRotated (+ = sens inverse des aiguilles :
-- dpaneloverlay.lua pose le coin haut-droit a -90 et le bas-gauche a +90).
-- IMAGE IDENTIQUE : un lot ne contient que des cercles qui ne peuvent pas se recouvrir a l'ecran (boites
-- prudentes dans le plan de projection). Un cercle qui pourrait recouvrir un cercle du lot le fait d'abord
-- dessiner : l'ordre de tout pixel couvert par deux cercles reste celui de player.Iterator, comme avant.
-- Reflet de l'eau et vues inconnues : chemin d'origine. Coupe-circuit serveur : ark_hud_cercles_lot 0.
local lotOn, cvLot = false, nil
local lotCos, lotSin = 1, 0
local LOT_BASE, LOT_LIGNE = {}, {}            -- [materiau] = { n = cercles, 11 nombres par cercle }
local ORDRE_BASE, ORDRE_LIGNE = {}, {}
local function Lot(lots, ordre, m)
    local b = lots[m]
    if not b then b = { n = 0 } lots[m] = b ordre[#ordre + 1] = m end
    return b
end
for _, m in ipairs({ matBase, matBaseAnim, matBaseSan, matBaseNew }) do Lot(LOT_BASE, ORDRE_BASE, m) end
for _, m in ipairs({ matLine, matLineAnim, matLineSan, matLineNew }) do Lot(LOT_LIGNE, ORDRE_LIGNE, m) end

local function Ranger(b, hx, hy, hz, ax, ay, az, bx, by, bz, demi, a)
    local k = b.n * 11
    b[k + 1], b[k + 2], b[k + 3] = hx, hy, hz
    b[k + 4], b[k + 5], b[k + 6] = ax, ay, az
    b[k + 7], b[k + 8], b[k + 9] = bx, by, bz
    b[k + 10], b[k + 11] = demi, a
    b.n = b.n + 1
end

local CX, CY = { -1, 1, 1, -1 }, { -1, -1, 1, 1 }   -- TL, TR, BR, BL
local CU, CV = { 0, 1, 1, 0 }, { 0, 0, 1, 1 }
local vSommet = Vector()
local function ViderMat(ordre, lots, c, sn)
    for i = 1, #ordre do
        local m = ordre[i]
        local b = lots[m]
        local n = b.n
        if n > 0 then
            b.n = 0
            render.SetMaterial(m)
            mesh.Begin(MATERIAL_QUADS, n)
            for j = 0, n - 1 do
                local k = j * 11
                local hx, hy, hz = b[k + 1], b[k + 2], b[k + 3]
                local ax, ay, az = b[k + 4], b[k + 5], b[k + 6]
                local bx, by, bz = b[k + 7], b[k + 8], b[k + 9]
                local h, a = b[k + 10], b[k + 11]
                for q = 1, 4 do
                    local dx, dy = CX[q] * h, CY[q] * h
                    local x, y = dx * c + dy * sn, dy * c - dx * sn
                    vSommet.x = hx + ax * x + bx * y
                    vSommet.y = hy + ay * x + by * y
                    vSommet.z = hz + az * x + bz * y
                    mesh.Position(vSommet)
                    mesh.TexCoord(0, CU[q], CV[q])
                    mesh.Color(255, 255, 255, a)
                    mesh.AdvanceVertex()
                end
            end
            mesh.End()
        end
    end
end

-- boites des cercles du lot en cours, dans le plan de projection (h / c, v / c)
local lotN = 0
local BX0, BX1, BY0, BY1 = {}, {}, {}, {}
local function ViderLot()
    if lotN == 0 then return end
    lotN = 0
    ViderMat(ORDRE_BASE, LOT_BASE, 1, 0)
    ViderMat(ORDRE_LIGNE, LOT_LIGNE, lotCos, lotSin)
end

-- Ajoute un cercle au lot. Boite prudente : le carre de demi-cote H = demiLigne * racine(2) (+ 0,5 u), pose
-- dans le plan du cercle, contient l'anneau quelle que soit sa rotation et le disque ; la projection d'un
-- convexe dont tous les coins sont devant l'oeil reste dans l'enveloppe des coins projetes, donc dans leur
-- boite (h / c, v / c). Un coin derriere l'oeil (c <= 1) : le cercle est dessine seul, sans boite.
local function AuLot(mBase, mLine, hx, hy, hz, ax, ay, az, bx, by, bz, demiBase, demiLigne, al)
    local H = demiLigne * 1.4143 + 0.5
    local dx, dy, dz = hx - ex, hy - ey, hz - ez
    local c0 = dx * fx + dy * fy + dz * fz
    local h0 = dx * rx + dy * ry + dz * rz
    local v0 = dx * ux + dy * uy + dz * uz
    local ac, ah, av = (ax * fx + ay * fy + az * fz) * H, (ax * rx + ay * ry + az * rz) * H, (ax * ux + ay * uy + az * uz) * H
    local bc, bh, bv = (bx * fx + by * fy + bz * fz) * H, (bx * rx + by * ry + bz * rz) * H, (bx * ux + by * uy + bz * uz) * H
    local x0, x1, y0, y1 = math.huge, -math.huge, math.huge, -math.huge
    for q = 1, 4 do
        local sa, sb = CX[q], CY[q]
        local c = c0 + sa * ac + sb * bc
        if c <= 1 then x0 = nil break end
        local X = (h0 + sa * ah + sb * bh) / c
        local Y = (v0 + sa * av + sb * bv) / c
        if X < x0 then x0 = X end
        if X > x1 then x1 = X end
        if Y < y0 then y0 = Y end
        if Y > y1 then y1 = Y end
    end
    if x0 then
        local mx, my = (x1 - x0) * 1e-4 + 1e-6, (y1 - y0) * 1e-4 + 1e-6
        x0, x1, y0, y1 = x0 - mx, x1 + mx, y0 - my, y1 + my
        for i = 1, lotN do
            if x0 <= BX1[i] and BX0[i] <= x1 and y0 <= BY1[i] and BY0[i] <= y1 then
                ViderLot()
                break
            end
        end
    else
        ViderLot()
    end
    Ranger(Lot(LOT_BASE, ORDRE_BASE, mBase), hx, hy, hz, ax, ay, az, bx, by, bz, demiBase, al)
    Ranger(Lot(LOT_LIGNE, ORDRE_LIGNE, mLine), hx, hy, hz, ax, ay, az, bx, by, bz, demiLigne, al)
    if x0 then
        lotN = lotN + 1
        BX0[lotN], BX1[lotN], BY0[lotN], BY1[lotN] = x0, x1, y0, y1
    else
        lotN = 1
        ViderLot()
    end
end

local function DrawOne(ply, origin, eye, forward)
    if not IsValid(ply) or not ply:Alive() then return end
    if ply:GetNoDraw() then return end
    -- Un joueur dormant (hors de notre vue reseau) n'est pas dessine par le
    -- moteur : son cercle restait pose a sa derniere position connue, un cercle
    -- sans personne dessus, paye plein tarif (trace + passe 3D2D).
    if ply:IsDormant() then return end

    local t = ENT_GetTable(ply)

    local pos = ply:GetPos()
    if pos:DistToSqr(origin) > (CULL_DIST * CULL_DIST) then return end

    -- Cull demi-sphère arrière : un cercle centré derrière la caméra est invisible.
    -- Marge en unités monde (≈ rayon du cercle) mise à l'échelle du modelscale pour
    -- ne pas couper trop tôt un joueur agrandi (transformations). Skippe trace + 3D2D.
    local scaleMdl = ply:GetModelScale() or 1
    if forward.x * (pos.x - eye.x) + forward.y * (pos.y - eye.y)
        + forward.z * (pos.z - eye.z) < -(40 + 40 * scaleMdl) then return end

    -- PORTE SUR LE DOS : son corps n'est pas dessine (cache par PrePlayerDraw,
    -- un faux corps est pose sur le porteur), mais son entite, elle, flotte
    -- dans le dos du porteur. Son cercle restait donc au sol, dans les jambes
    -- du porteur, par-dessus le cercle de celui-ci.
    if ply.IsCarried and ply:IsCarried() then return end

    -- Toujours visible : opaque en combat, discret hors combat (fondu doux)
    local target = ply:GetNWBool("InCombatMode", false) and ALPHA_COMBAT or ALPHA_IDLE
    t._ArkCircleFade = Lerp(FrameTime() * 6, t._ArkCircleFade or ALPHA_IDLE, target)

    if vOn then
        if HorsChamp(pos, scaleMdl) then t._ArkCircleHors = true return end
        if vReflet and ARK_HorsRefraction and ARK_HorsRefraction(ply) then t._ArkCircleHors = true return end
    end

    -- Trace sol throttlée : re-trace seulement si le joueur a bougé (>20u en X/Y/Z) ou
    -- toutes les 0.1s. Entre deux, on réutilise l'offset Z + la normale ; le X/Y suit
    -- chaque frame (pas de traînée), le delta Z évite le flottement en chute.
    local now  = RealTime()
    local last = t._ArkCircleTraceAt
    if not last or now > (t._ArkCircleNextTrace or 0)
        or math.abs(pos.x - last.x) > 20 or math.abs(pos.y - last.y) > 20 or math.abs(pos.z - last.z) > 20 then
        local trace = t._ArkCircleTraceData
        if not trace then
            -- 21/11 (FPS du convoi) : resultat de trace reutilise (output), plus une table par trace et par joueur
            trace = { start = Vector(), endpos = Vector(), mask = MASK_SOLID_BRUSHONLY, output = {} }
            t._ArkCircleTraceData = trace
        end
        trace.start.x, trace.start.y, trace.start.z = pos.x, pos.y, pos.z + 10
        trace.endpos.x, trace.endpos.y, trace.endpos.z = pos.x, pos.y, pos.z - 120
        trace.filter = ply
        local tr = util.TraceLine(trace)
        trace.filter = nil
        t._ArkCircleGroundOff = (tr.Hit and tr.HitPos.z or pos.z) - pos.z
        local n = t._ArkCircleNormalV or Vector()
        t._ArkCircleNormalV = n
        if tr.Hit then n:Set(tr.HitNormal) else n:Set(VEC_UP) end
        t._ArkCircleNormal = n
        local traced = last or Vector()
        traced.x, traced.y, traced.z = pos.x, pos.y, pos.z
        t._ArkCircleTraceAt = traced
        t._ArkCircleNextTrace = now + 0.1
    end

    local hit = t._ArkCircleDrawPos or Vector()
    t._ArkCircleDrawPos = hit
    hit.x, hit.y, hit.z = pos.x, pos.y, pos.z + (t._ArkCircleGroundOff or 0) + 1

    -- À plat sur la pente, lissé
    -- La cible depend du sol, pas du temps : garder son orientation tant
    -- que la normale ne change pas. Le fondu, lui, reste calcule par rendu.
    local normal = t._ArkCircleNormal or VEC_UP
    local ang = t._ArkCircleSlopeTarget
    if not ang or normal.x ~= t._ArkCircleSlopeX
        or normal.y ~= t._ArkCircleSlopeY or normal.z ~= t._ArkCircleSlopeZ then
        ang = normal:Angle()
        ang:RotateAroundAxis(ang:Right(), -90)
        ang:RotateAroundAxis(ang:Up(), 180)
        t._ArkCircleSlopeTarget = ang
        t._ArkCircleSlopeX, t._ArkCircleSlopeY, t._ArkCircleSlopeZ = normal.x, normal.y, normal.z
    end
    -- Lissage vers la pente ; une fois arrive (sol plat : presque toujours), plus d'angle neuf a chaque image.
    local cur = t._ArkCircleAng
    if not cur then
        t._ArkCircleAng = Angle(ang)
    elseif t._ArkCircleHors then
        -- retour dans le champ : la pente est celle que le lissage aurait atteinte entre-temps
        cur:Set(ang)
    elseif math.abs(cur.p - ang.p) > 0.01 or math.abs(cur.y - ang.y) > 0.01 or math.abs(cur.r - ang.r) > 0.01 then
        t._ArkCircleAng = LerpAngle(FrameTime() * 8, cur, ang)
    end
    t._ArkCircleHors = nil

    -- La couleur vient du MATERIAU (blanc / bleu), pas d'une teinte : on garde
    -- drawCol en blanc pur pour ne pas assombrir la texture, seul l'alpha varie.
    local mBase, mLine = MaterialsFor(ply, t)
    drawCol.a = 255 * t._ArkCircleFade

    local s = RECT_SIZE * scaleMdl

    if lotOn then
        -- axes de l'angle sans objet neuf (memes formules qu'Angle:Forward / Angle:Right)
        local an = t._ArkCircleAng
        local p, yw, r = math.rad(an.p), math.rad(an.y), math.rad(an.r)
        local sp, cp, sy, cy, sr, cr = math.sin(p), math.cos(p), math.sin(yw), math.cos(yw), math.sin(r), math.cos(r)
        AuLot(mBase, mLine, hit.x, hit.y, hit.z,
            cp * cy, cp * sy, -sp,
            -sr * sp * cy + cr * sy, -sr * sp * sy - cr * cy, -sr * cp,
            s * 0.5 * DRAW_SCALE, (s + 100) * 0.5 * DRAW_SCALE, math.floor(drawCol.a))
        return
    end

    cam.Start3D2D(hit, t._ArkCircleAng, DRAW_SCALE)
        surface.SetDrawColor(drawCol)
        surface.SetMaterial(mBase)
        surface.DrawTexturedRect(-s / 2, -s / 2, s, s)

        surface.SetDrawColor(drawCol)
        surface.SetMaterial(mLine)
        local sl = s + 100
        surface.DrawTexturedRectRotated(0, 0, sl, sl, RealTime() * SPIN_SPEED)
    cam.End3D2D()
end

hook.Add("PostDrawTranslucentRenderables", "ARK_FootCircles", function(bDepth, bSky)
    if ArkCam and ArkCam.Propre then return end   -- mode propre de l'outil de tournage (ark_tournage)
    if bDepth or bSky then return end
    -- rendu de la salle du ciel de Kiri (ark_cycle_map.lua) : salle fermée, aucun joueur ; 0,8 ms par image à 70 joueurs
    if ARK_KIRI_RENDU then return end

    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    local origin = lp:GetPos()
    local eye, forward = EyePos(), EyeVector()

    -- Reflet de l'eau : seul ce qui est sous la surface s'y voit, donc
    -- seulement le cercle d'un joueur qui a les pieds dans l'eau.
    local refraction = ARK_VueRefraction and ARK_VueRefraction()
    cvRapide = cvRapide or GetConVar("ark_hud_cercles_rapides")
    if cvRapide == nil or cvRapide:GetBool() then
        VueMaj()
        cvLot = cvLot or GetConVar("ark_hud_cercles_lot")
        lotOn = vOn and not vReflet and (cvLot == nil or cvLot:GetBool())
        if lotOn then
            local rot = math.rad(RealTime() * SPIN_SPEED)
            lotCos, lotSin = math.cos(rot), math.sin(rot)
        end
        for _, ply in player.Iterator() do
            if not refraction or ply:WaterLevel() > 0 then
                DrawOne(ply, origin, eye, forward)
            end
        end
        vOn = false
        if lotOn then
            lotOn = false
            ViderLot()
        end
        return
    end
    for _, ply in ipairs(player.GetAll()) do
        if not refraction or ply:WaterLevel() > 0 then
            DrawOne(ply, origin, eye, forward)
        end
    end
end)


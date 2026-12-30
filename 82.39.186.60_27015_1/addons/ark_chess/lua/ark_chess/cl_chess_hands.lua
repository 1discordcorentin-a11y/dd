-- oink.industries
-- lua source: addons/ark_chess/lua/ark_chess/cl_chess_hands.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- Bras et mains des joueurs assis (M2a) : mains posées sur les genoux au repos ; quand un coup est joué, on voit le bras du joueur qui joue se
-- tendre, la main prendre la pièce, la lever, la déplacer en arc et la poser ; la pièce suit la main (c'est le même modèle client, posé sur
-- la main à chaque image). Une prise : la main emmène d'abord la pièce prise vers le bac du preneur, puis déplace sa propre pièce. Roque : le roi
-- puis la tour. Prise en passant : le pion pris part au bac. Promotion : le pion posé est remplacé par la pièce choisie.
--
-- Rien de ceci ne décide quoi que ce soit : le plateau (chaîne publiée par le serveur) est exact dès la réception ; le geste n'est qu'un
-- affichage. Si le geste ne peut pas se faire (joueur absent, os introuvables, geste coupé par un nouveau coup), les pièces vont
-- directement à leur place d'arrivée (voir Deco:SetBoard et Deco:Update dans cl_chess_board.lua).
--
-- Bras : cinématique inverse à deux os (épaule-coude-poignet) calculée ici, appliquée par ManipulateBoneAngles sur le bras et l'avant-bras
-- du modèle du joueur (même squelette pour tous les personnages du serveur). Pas d'IK du moteur sur les joueurs.
-- Les deux bras sont réglés par ce système tant que le joueur est assis à la table : la pose d'animation ne décide pas de ce que font les mains.

ArkChess = ArkChess or {}
ArkChess.Client = ArkChess.Client or {}
local K = ArkChess.Client
local C = ArkChess.Config

local H = K.Hands or {}
K.Hands = H
H.jobs = H.jobs or {}                       -- un geste à la fois par décor de table
H.rest = H.rest or {}                       -- par joueur : bras tenus au repos { since, bonesR, bonesL }
H.breath = H.breath or {}                   -- par joueur : os du torse qui respire
H.fing = H.fing or {}                       -- par joueur : état des doigts { a (main ouverte), g (pince) }, 0 à 1
H.palm = H.palm or {}                       -- par joueur : torsion du poignet { roll (degrés) }
H.lean = H.lean or {}                       -- par joueur : effort d'atteinte { f (0 à 1), stretch, bones, arm, clav }
local leanRelease                           -- défini plus bas
H.Stats = H.Stats or { gestes = 0, images = 0, ecartMax = 0, ecartSomme = 0, abandons = 0, reposImages = 0 }

local ZERO = Angle(0, 0, 0)

local function clamp(v, lo, hi) if v < lo then return lo elseif v > hi then return hi end return v end
local function smooth(t) t = clamp(t, 0, 1) return t * t * (3 - 2 * t) end

-- ---------------------------------------------------------------------------
-- Os des bras d'un joueur
-- ---------------------------------------------------------------------------
local function armBones(ply, side)
    local mdl = ply:GetModel()
    local cache = ply.ArkChessArm
    if not cache or cache.model ~= mdl then cache = { model = mdl } ply.ArkChessArm = cache end
    local c = cache[side]
    if c then return c end
    local p = side .. "_"
    local B = ArkChess.Pose.Bone
    c = { side = side, ply = ply, upper = B(ply, p .. "UpperArm"), fore = B(ply, p .. "Forearm"), hand = B(ply, p .. "Hand"),
        calf = B(ply, p .. "Calf"), k1 = B(ply, p .. "Finger1"), k2 = B(ply, p .. "Finger2"), k4 = B(ply, p .. "Finger4"),
        t2 = B(ply, p .. "Finger02"), i2 = B(ply, p .. "Finger12") }
    if not (c.upper and c.fore and c.hand) then return c end            -- modèle pas encore chargé : pas de mise en cache, on recommencera
    cache[side] = c
    return c
end

local PB = ArkChess.Pose                         -- os empruntés et rendus (sh_chess_pose.lua)
local function armOK(b)
    if not (b and b.upper and b.fore and b.hand) then return false end
    local ply = b.ply
    if IsValid(ply) then
        for _, idx in ipairs({ b.upper, b.fore, b.hand }) do
            if PB.OrigScale(ply, idx):Length() < 0.05 then return false end      -- bras amputé (ark_medical) : on n'y touche pas
        end
    end
    return true
end

-- lettre du côté de la main qui joue (os « R » ou « L » du squelette)
local function sideLetter() return (C.Hands.Hand == "R") and "R" or "L" end

local rotateVec                                  -- défini plus bas (Rodrigues)

-- Position / orientation au repos (sans manipulation) de l'épaule, du coude et du poignet : remise à zéro puis relecture des os
local function restPose(ply, b)
    PB.ResetAng(ply, b.upper)
    PB.ResetAng(ply, b.fore)
    ply:SetupBones()
    local mu, mf, mh = ply:GetBoneMatrix(b.upper), ply:GetBoneMatrix(b.fore), ply:GetBoneMatrix(b.hand)
    if not (mu and mf and mh) then return nil end
    -- direction des doigts « d » (vers la base du majeur) et sortie de paume « n » (normale du plan index-poignet-auriculaire ; main droite : paume vers
    -- le bas quand elle repose sur le genou), lues sur les articulations des doigts ; la torsion du poignet déjà posée est retirée
    local d, n, meas
    local m1, m2, m4 = b.k1 and ply:GetBoneMatrix(b.k1), b.k2 and ply:GetBoneMatrix(b.k2), b.k4 and ply:GetBoneMatrix(b.k4)
    if m1 and m2 and m4 then
        local h = mh:GetTranslation()
        d = (m2:GetTranslation() - h):GetNormalized()
        local a1, a4 = m1:GetTranslation() - h, m4:GetTranslation() - h
        n = ((b.side == "R") and a1:Cross(a4) or a4:Cross(a1)):GetNormalized()
        local pm = H.palm[ply]
        local roll = (pm and pm.r and math.abs(pm.r) > 0.01) and pm.r or 0
        if roll ~= 0 then n = rotateVec(n, d, -roll) end
        -- point de pince mesuré : milieu des bouts du pouce et de l'index (origine de la dernière phalange + un demi-bout), exprimé dans le repère (d, l, n)
        local mt, mi = b.t2 and ply:GetBoneMatrix(b.t2), b.i2 and ply:GetBoneMatrix(b.i2)
        if mt and mi then
            local pad = C.Hands.Pinch.Pad
            local pt = mt:GetTranslation() + mt:GetAngles():Forward() * pad
            local pi = mi:GetTranslation() + mi:GetAngles():Forward() * pad
            local v = (pt + pi) * 0.5 - h
            if roll ~= 0 then v = rotateVec(v, d, -roll) end
            local l = n:Cross(d)
            meas = Vector(v:Dot(d), v:Dot(l), v:Dot(n))
        end
    end
    return mu:GetTranslation(), mf:GetTranslation(), mh:GetTranslation(), mu:GetAngles(), mf:GetAngles(), d, n, meas
end

-- Rotation par le plus court chemin de la direction « from » vers « to » appliquée à un angle d'os (repère monde)
local function rotateAngle(ang, from, to)
    local out = Angle(ang.p, ang.y, ang.r)
    local axis = from:Cross(to)
    local len = axis:Length()
    if len < 1e-5 then return out end
    local deg = math.deg(math.acos(clamp(from:Dot(to), -1, 1)))
    out:RotateAroundAxis(axis / len, deg)
    return out
end

-- Rotation d'un vecteur autour d'un axe unitaire (Rodrigues)
function rotateVec(v, axis, deg)
    local r = math.rad(deg)
    local c, s = math.cos(r), math.sin(r)
    return v * c + axis:Cross(v) * s + axis * (axis:Dot(v) * (1 - c))
end

-- Cinématique inverse à deux os : renvoie le coude et le poignet atteint (ramené à la portée du bras)
local function placeElbow(S, T, L1, L2, pole)
    local ST = T - S
    local d = ST:Length()
    local maxd, mind = (L1 + L2) * C.Hands.ReachMargin, math.abs(L1 - L2) + 0.5
    if d > maxd then ST = ST * (maxd / d) d = maxd elseif d < mind then
        if d < 1e-3 then ST = Vector(1, 0, 0) d = 1 end
        ST = ST * (mind / d) d = mind
    end
    local T2 = S + ST
    local dir = ST / d
    local cosA = clamp((L1 * L1 + d * d - L2 * L2) / (2 * L1 * d), -1, 1)
    local sinA = math.sqrt(1 - cosA * cosA)
    local pv = pole - dir * pole:Dot(dir)
    if pv:LengthSqr() < 1e-4 then pv = dir:Cross(Vector(0, 0, 1)) end
    pv:Normalize()
    return S + dir * (L1 * cosA) + pv * (L1 * sinA), T2
end

H.PlaceElbow = placeElbow                      -- public pour les essais hors GMod (banc/lua/test_mains.lua)

-- Règle un bras pour que la paume soit au point « Gw » (monde). weight : 1 = entièrement piloté, 0 = animation.
-- Renvoie le point de prise réellement atteint, l'écart au point visé et la position du poignet de l'animation.
local function driveArm(ply, b, sideSign, Gw, weight, yaw, pinch)
    local S, E0, W0, Wu, Wf, dRest, nRest, pinchMeas = restPose(ply, b)
    if not S then return nil end
    local g = C.Hands
    local L1, L2 = S:Distance(E0), E0:Distance(W0)
    local right = Angle(0, yaw, 0):Right()
    local pole = right * (g.Pole.side * sideSign) + Vector(0, 0, -g.Pole.down)
    local rU = (E0 - S):GetNormalized()
    local rF0 = (W0 - E0):GetNormalized()
    -- décalage poignet -> point de pince (monde) : repère de la main (d, l, n) après les rotations du bras et de l'avant-bras, paume tournée vers le bas
    -- (torsion du poignet « roll » calculée ici et posée par palmStep) ; sans pince : simple décalage de la paume le long de l'avant-bras
    local pinchOK = pinch and dRest and nRest and g.Pinch.Enabled
    local function handOffset(Ew, Tw)
        local fDir = (Tw - Ew):GetNormalized()
        if not pinchOK then return fDir * g.Palm, 0 end
        local uDir = (Ew - S):GetNormalized()
        local d1, n1, rF1 = dRest, nRest, rF0
        local ax = rU:Cross(uDir)
        local len = ax:Length()
        if len > 1e-5 then
            local dg = math.deg(math.acos(clamp(rU:Dot(uDir), -1, 1)))
            ax = ax / len
            d1, n1, rF1 = rotateVec(d1, ax, dg), rotateVec(n1, ax, dg), rotateVec(rF1, ax, dg)
        end
        local ax2 = rF1:Cross(fDir)
        local len2 = ax2:Length()
        if len2 > 1e-5 then
            local dg2 = math.deg(math.acos(clamp(rF1:Dot(fDir), -1, 1)))
            ax2 = ax2 / len2
            d1, n1 = rotateVec(d1, ax2, dg2), rotateVec(n1, ax2, dg2)
        end
        -- sortie de paume voulue : vers le bas, un peu vers le joueur (quand les doigts pointent droit vers le bas, la paume regarde le joueur)
        local fwd = Angle(0, yaw, 0):Forward()
        local want = Vector(0, 0, -1) - fwd * g.Pinch.Bias
        local nt = want - d1 * want:Dot(d1)
        if nt:LengthSqr() < 1e-4 then nt = fwd * -1 end
        nt:Normalize()
        local phi = math.atan2(nt:Dot(d1:Cross(n1)), nt:Dot(n1))
        phi = clamp(phi, -math.rad(g.Pinch.RollMax), math.rad(g.Pinch.RollMax))
        local n2 = rotateVec(n1, d1, math.deg(phi))
        local l2 = n2:Cross(d1)
        local P = g.Pinch
        local pd, pl, pn = P.d, P.l, P.n
        if pinchMeas then pd, pl, pn = pinchMeas.x, pinchMeas.y, pinchMeas.z end             -- décalage réel lu sur les doigts (pose ouverte, mi-fermée ou serrée)
        return d1 * pd + l2 * pl + n2 * pn, math.deg(phi)
    end
    local f = (Gw - S):GetNormalized()
    local Tw, Ew
    local off, roll = f * g.Palm, 0
    for _ = 1, 3 do
        Tw = Gw - off
        Ew, Tw = placeElbow(S, Tw, L1, L2, pole)
        off, roll = handOffset(Ew, Tw)
    end
    local f = (Tw - Ew):GetNormalized()
    local grip = Tw + off
    -- orientation des deux os : plus court chemin depuis leur pose au repos (la torsion du modèle est conservée)
    local uDir = (Ew - S):GetNormalized()
    local WuN = rotateAngle(Wu, rU, uDir)
    local rotAxis = rU:Cross(uDir)
    local rotLen = rotAxis:Length()
    local rF = rF0
    local WfPre = Angle(Wf.p, Wf.y, Wf.r)                         -- orientation de l'avant-bras après la rotation du bras
    if rotLen > 1e-5 then
        local deg = math.deg(math.acos(clamp(rU:Dot(uDir), -1, 1)))
        local axis = rotAxis / rotLen
        rF = rotateVec(rF, axis, deg)
        WfPre:RotateAroundAxis(axis, deg)
    end
    local fDir = (Tw - Ew):GetNormalized()
    local WfN = rotateAngle(WfPre, rF, fDir)
    local _, mU = WorldToLocal(vector_origin, WuN, vector_origin, Wu)
    local _, mF = WorldToLocal(vector_origin, WfN, vector_origin, WfPre)
    if weight < 1 then
        mU = LerpAngle(weight, ZERO, mU)
        mF = LerpAngle(weight, ZERO, mF)
    end
    PB.Ang(ply, b.upper, mU)
    PB.Ang(ply, b.fore, mF)
    local dbg = ply.ArkChessArmDbg
    if not dbg then dbg = {} ply.ArkChessArmDbg = dbg end
    local d = dbg[b.side]
    if not d then d = { n = 0 } dbg[b.side] = d end
    d.n, d.G, d.grip, d.T, d.E, d.S, d.L1, d.L2, d.w = d.n + 1, Gw, grip, Tw, Ew, S, L1, L2, weight
    -- dépassement de portée (u) : > 0 si le poignet doit aller plus loin que la portée confortable du bras (le buste se penche alors)
    local need = (Gw - S):Length() - g.Palm - (L1 + L2) * g.Effort.Target
    return grip, Gw:Distance(grip), W0, need, roll
end

-- Ligne de diagnostic du banc : cible, point atteint et poignet réellement lu sur le squelette après la manipulation (vérifie la convention des angles)
function H.DebugLine(ply)
    local dbg = ply.ArkChessArmDbg
    if not dbg then return "aucun bras réglé" end
    ply:SetupBones()
    local out = {}
    for _, side in ipairs({ "R", "L" }) do
        local d, b = dbg[side], armBones(ply, side)
        if d then
            local mh = b.hand and ply:GetBoneMatrix(b.hand)
            local mf = b.fore and ply:GetBoneMatrix(b.fore)
            local w, e = mh and mh:GetTranslation(), mf and mf:GetTranslation()
            out[#out + 1] = string.format("%s n=%d poids=%.2f : épaule(%.1f %.1f %.1f) cible paume(%.1f %.1f %.1f) distance %.1f portée %.1f ; IK poignet(%.1f %.1f %.1f) coude(%.1f %.1f %.1f) ; LU poignet %s coude %s ; écart poignet IK/lu %.2f",
                side, d.n, d.w or -1, d.S.x, d.S.y, d.S.z, d.G.x, d.G.y, d.G.z, (d.G - d.S):Length(), d.L1 + d.L2, d.T.x, d.T.y, d.T.z, d.E.x, d.E.y, d.E.z,
                w and string.format("(%.1f %.1f %.1f)", w.x, w.y, w.z) or "?", e and string.format("(%.1f %.1f %.1f)", e.x, e.y, e.z) or "?", w and w:Distance(d.T) or -1)
        else
            out[#out + 1] = side .. " : jamais réglé"
        end
    end
    return table.concat(out, " || ")
end

-- ---------------------------------------------------------------------------
-- Mains au repos : posées sur les genoux (point visé : au-dessus du genou, un peu en arrière)
-- ---------------------------------------------------------------------------
-- cap du buste d'un joueur assis : celui de son siège (la table connaît son orientation ; GetAngles() d'un joueur en siège n'est pas fiable)
local function seatYaw(ent, seat) return ent:GetAngles().y + C.Seats[seat].yaw end

local function kneeTarget(ply, b, yaw)
    if not b.calf then return nil end
    local m = ply:GetBoneMatrix(b.calf)
    if not m then return nil end
    local g = C.Hands.Rest
    local ang = Angle(0, yaw, 0)
    return m:GetTranslation() + Vector(0, 0, g.Up) - ang:Forward() * g.Back + ang:Right() * (b.side == "R" and g.In or -g.In)
end

-- ---------------------------------------------------------------------------
-- Doigts : main ouverte à l'approche, pince à la prise, serrée pendant le transport, ouverte à la dépose. Angles relatifs à la pose de l'animation.
-- ---------------------------------------------------------------------------
local FINGERS = {
    thumb = { "Finger0", "Finger01", "Finger02" }, index = { "Finger1", "Finger11", "Finger12" }, middle = { "Finger2", "Finger21", "Finger22" },
    ring = { "Finger3", "Finger31", "Finger32" }, pinky = { "Finger4", "Finger41", "Finger42" },
}

local function fingerBones(ply)
    local cache = ply.ArkChessFing
    if cache and cache.model == ply:GetModel() then return cache end
    cache = { model = ply:GetModel(), chains = {} }
    for name, list in pairs(FINGERS) do
        local c = {}
        for j, suffix in ipairs(list) do c[j] = ArkChess.Pose.Bone(ply, sideLetter() .. "_" .. suffix) end
        cache.chains[name] = c
    end
    ply.ArkChessFing = cache
    return cache
end

local function fingerApply(ply, a, gr)
    local g = C.Hands.Fingers
    for name, bones in pairs(fingerBones(ply).chains) do
        local open, pinch = g.Open[name], g.Pinch[name]
        for j, idx in ipairs(bones) do
            if idx then
                local o, p = open[j], pinch[j]
                PB.Ang(ply, idx, Angle(a * o[1] + gr * p[1], a * o[2] + gr * p[2], a * o[3] + gr * p[3]))
            end
        end
    end
end

-- torsion du poignet (os de la main, axe r) : cible calculée par driveArm, rejointe en douceur ; retirée en douceur après le geste
local function palmStep(ply, hand, target, dt)
    local g = C.Hands.Pinch
    local st = H.palm[ply]
    if not st then
        if not target or math.abs(target) < 0.01 then return end
        st = { r = 0 }
        H.palm[ply] = st
    end
    local k = 1 - math.exp(-math.min(dt, 0.1) * g.RollRate)
    st.r = st.r + ((target or 0) - st.r) * k
    if not target and math.abs(st.r) < 0.2 then
        PB.Give(ply, hand)
        H.palm[ply] = nil
        return
    end
    PB.Ang(ply, hand, Angle(0, 0, st.r))
end

local function fingerStep(ply, fa, fg, dt)
    local g = C.Hands.Fingers
    if not g.Enabled then return end
    local st = H.fing[ply]
    if not st then
        if fa == 0 and fg == 0 then return end
        st = { a = 0, g = 0 }
        H.fing[ply] = st
    end
    local k = 1 - math.exp(-math.min(dt, 0.1) * g.Rate)
    st.a = st.a + (fa - st.a) * k
    st.g = st.g + (fg - st.g) * k
    if fa == 0 and fg == 0 and st.a < 0.003 and st.g < 0.003 then
        fingerApply(ply, 0, 0)
        H.fing[ply] = nil
        return
    end
    fingerApply(ply, st.a, st.g)
end

-- respiration légère au repos : le haut du torse (Spine4) avance et recule de moins d'un degré
local function breathe(ply, now)
    local g = C.Hands.Breath
    if not g or not g.Enabled then return end
    local br = H.breath[ply]
    if not br then
        br = { idx = ArkChess.Pose.Bone(ply, "Spine4"), phase = math.random() * 6.28 }
        H.breath[ply] = br
    end
    if br.idx then PB.Ang(ply, br.idx, Angle(0, g.Chest * math.sin(now * g.Rate * 2 * math.pi + br.phase), 0)) end
end

-- ---------------------------------------------------------------------------
-- Attente pensive : poses de réflexion tirées au hasard (jamais deux fois la même de suite, durées variables), fondues en douceur.
-- R / L : cible de chaque main ; lean : buste penché (degrés) ; scratch : petit mouvement de la main droite (se gratter la tempe).
-- ---------------------------------------------------------------------------
local function idlePick(st, now, jobActive)
    local g = C.Hands.Idle
    if jobActive then
        if st.pose ~= "genoux" then st.pose, st.poseUntil = "genoux", now + 2.5 end
        return
    end
    local P0 = st.pose and g.Poses[st.pose]
    if P0 and (P0.R or P0.L) and st.ply == LocalPlayer() and K.View and K.View.headHidden then st.poseUntil = 0 end
    if st.pose and now < (st.poseUntil or 0) then return end
    -- moi en 1re personne (caméra dans ma tête) : pas de main au visage, elle boucherait la vue
    local moi = st.ply == LocalPlayer() and K.View and K.View.headHidden
    local total, list = 0, {}
    for name, w in pairs(g.Weights) do
        local P = g.Poses[name]
        local auVisage = P and (P.R or P.L)
        if name ~= st.pose and not (moi and auVisage) then total = total + w list[#list + 1] = { name, w } end
    end
    table.sort(list, function(a, b) return a[1] < b[1] end)
    local r = math.random() * total
    local pick = list[#list][1]
    for _, e in ipairs(list) do
        r = r - e[2]
        if r <= 0 then pick = e[1] break end
    end
    st.pose = pick
    local d = g.Duration[pick] or g.Duration.genoux
    st.poseUntil = now + d[1] + math.random() * (d[2] - d[1])
end

-- cibles (monde) des deux mains et inclinaison du buste pour la pose courante
local function idleTargets(ply, st, bR, bL, yaw, now)
    local g = C.Hands.Idle
    local kR, kL = armOK(bR) and kneeTarget(ply, bR, yaw), armOK(bL) and kneeTarget(ply, bL, yaw)
    local hi = ArkChess.Pose.Bone(ply, "Head1")
    local head = hi and ply:GetBonePosition(hi)
    local ang = Angle(0, yaw, 0)
    local f, r, u = ang:Forward(), ang:Right(), Vector(0, 0, 1)
    local pose = st.pose or "genoux"
    if not head then return kR, kL, 0 end
    local P = g.Poses[pose]
    if not P then return kR, kL, 0 end
    local function at(o) return head + f * o[1] + r * o[2] + u * o[3] end
    local tR = P.R and at(P.R) or kR
    local tL = P.L and at(P.L) or kL
    if P.scratch and tR then
        local ph = now * 2 * math.pi * g.ScratchRate
        tR = tR + u * (math.sin(ph) * g.ScratchAmp) + f * (math.cos(ph) * g.ScratchAmp * 0.5)
    end
    return tR, tL, P.lean or 0
end

local function restArms(ply, ent, seat, now, skipRight)
    local st = H.rest[ply]
    if not st then st = { since = now, lean = 0, ply = ply } H.rest[ply] = st end
    st.seen = now
    local w = smooth((now - st.since) / C.Hands.RestBlend)
    local bR, bL = armBones(ply, "R"), armBones(ply, "L")
    ply:SetupBones()
    local yaw = seatYaw(ent, seat)
    local g = C.Hands.Idle
    local tR, tL, lean
    if g.Enabled then
        idlePick(st, now, skipRight)
        tR, tL, lean = idleTargets(ply, st, bR, bL, yaw, now)
    else
        tR, tL, lean = armOK(bR) and kneeTarget(ply, bR, yaw), armOK(bL) and kneeTarget(ply, bL, yaw), 0
    end
    -- fondu : les cibles avancent en douceur dans le repère de la table (aucun saut quand la pose change)
    local dt = K.Dt and K.Dt() or 0.016
    local kf = 1 - math.exp(-math.min(dt, 0.1) * g.Blend)
    local function follow(key, target)
        if not target then return nil end
        local lt = ent:WorldToLocal(target)
        local cur = st[key]
        if not cur then cur = lt else cur = cur + (lt - cur) * kf end
        st[key] = cur
        return ent:LocalToWorld(cur)
    end
    local gR = follow("curR", tR)
    local gL = follow("curL", tL)
    st.lean = st.lean + ((skipRight and 0 or lean) - st.lean) * kf
    if g.Enabled and st.leanIdx == nil then st.leanIdx = ArkChess.Pose.Bone(ply, "Spine2") or false end
    if st.leanIdx and not H.lean[ply] then PB.Ang(ply, st.leanIdx, Angle(0, st.lean, 0)) end
    if gR and not skipRight then driveArm(ply, bR, 1, gR, w, yaw) end
    if gL then driveArm(ply, bL, -1, gL, w, yaw) end
    st.bR, st.bL = bR, bL
    H.Stats.reposImages = H.Stats.reposImages + 1
end

-- Diagnostic du banc : os du bras et échelles d'origine (un bras « amputé » n'est pas piloté)
function H.DebugArm(ply)
    local b = armBones(ply, C.Hands.Hand)
    local t = {}
    for _, k in ipairs({ "upper", "fore", "hand" }) do
        local idx = b[k]
        t[#t + 1] = string.format("%s=%s échelle %s", k, tostring(idx), idx and tostring(PB.OrigScale(ply, idx)) or "?")
    end
    return string.format("bras %s ; ok=%s ; %s", C.Hands.Hand, tostring(armOK(b)), table.concat(t, " ; "))
end

-- Pose de réflexion en cours d'un joueur (nom) : banc, planches
function H.IdlePose(ply) local st = H.rest[ply] return st and st.pose end
function H.ForceIdle(ply, pose, duree) local st = H.rest[ply] if st then st.pose, st.poseUntil = pose, CurTime() + (duree or 5) end end

function H.ReleasePlayer(ply)
    local st = H.rest[ply]
    H.rest[ply] = nil
    if st and st.leanIdx and IsValid(ply) then PB.Give(ply, st.leanIdx) end
    local br = H.breath[ply]
    H.breath[ply] = nil
    if IsValid(ply) and br and br.idx then PB.Give(ply, br.idx) end
    if H.fing[ply] then
        H.fing[ply] = nil
        if IsValid(ply) then fingerApply(ply, 0, 0) end
    end
    if H.palm[ply] then
        H.palm[ply] = nil
        local b = IsValid(ply) and armBones(ply, C.Hands.Hand)
        if b and armOK(b) then PB.Give(ply, b.hand) end
    end
    local L = H.lean[ply]
    H.lean[ply] = nil
    if IsValid(ply) and L then
        leanRelease(ply, L)
        ply:InvalidateBoneCache()
    end
    if not IsValid(ply) then return end
    if st then
        for _, b in ipairs({ st.bR, st.bL }) do
            if b and b.upper then
                PB.Give(ply, b.upper)
                PB.Give(ply, b.fore)
            end
        end
    end
    -- tout os encore emprunté (main et poignet d'un geste, clavicule, doigts…) revient à sa valeur d'avant les échecs
    if PB.GiveAll then PB.GiveAll(ply) end
    ply:InvalidateBoneCache()
end

-- ---------------------------------------------------------------------------
-- Effort d'atteinte : les cases du fond du plateau sont à plus d'un bras du joueur assis en tailleur. Un seul réglage « effort » (0 à 1) répartit le
-- travail entre : le buste (peu incliné), la rotation du buste (l'épaule du bras qui joue avance), la clavicule (protraction de l'épaule) et
-- l'allongement du bras (échelle uniforme, main remise à sa taille). Boucle fermée sur le dépassement de portée de l'image précédente ; vitesse limitée.
-- ---------------------------------------------------------------------------

local function effortSet(ply, L)
    local g = C.Hands.Effort
    local f = L.f
    local side = (C.Hands.Hand == "R") and 1 or -1
    for _, b in ipairs(L.bones) do
        local a = Angle(0, 0, 0)
        a[g.Lean.Axis] = f * g.Lean.Max * b.wl * g.Lean.Sign
        a[g.Twist.Axis] = f * g.Twist.Max * b.wt * g.Twist.Sign * side
        PB.Ang(ply, b.idx, a)
    end
    if L.clav then
        local a = Angle(0, 0, 0)
        a[g.Shoulder.Axis] = f * g.Shoulder.Max * g.Shoulder.Sign
        PB.Ang(ply, L.clav, a)
    end
    -- bras qui joue : échelle uniforme du bras (avant-bras compris), main remise à sa taille (l'IK relit les longueurs réelles des os)
    local arm = L.arm
    if arm and arm.upper and arm.fore and arm.hand then
        local s = 1 + f * (g.Stretch.Max - 1)
        L.stretch = s
        if not L.len then                                      -- longueurs des deux os du bras, mesurées une fois (sans allongement)
            ply:SetupBones()
            local mu, mf, mh = ply:GetBoneMatrix(arm.upper), ply:GetBoneMatrix(arm.fore), ply:GetBoneMatrix(arm.hand)
            L.len = (mu and mf and mh) and { mu:GetTranslation():Distance(mf:GetTranslation()), mf:GetTranslation():Distance(mh:GetTranslation()) } or { 10, 10 }
        end
        PB.Pos(ply, arm.fore, Vector((s - 1) * L.len[1], 0, 0))
        PB.Pos(ply, arm.hand, Vector((s - 1) * L.len[2], 0, 0))
    end
end

function leanRelease(ply, L)
    for _, b in ipairs(L.bones) do PB.Give(ply, b.idx) end
    if L.clav then PB.Give(ply, L.clav) end
    local arm = L.arm
    if arm and arm.upper and arm.fore and arm.hand then
        PB.Give(ply, arm.fore)
        PB.Give(ply, arm.hand)
    end
end

local function leanStep(ply, need, dt)
    local g = C.Hands.Effort
    local L = H.lean[ply]
    if not L then
        if not need or need <= 0 then return end                 -- rien à faire tant que la portée n'est pas dépassée
        L = { f = 0, stretch = 1, bones = {}, arm = armBones(ply, C.Hands.Hand), clav = ArkChess.Pose.Bone(ply, sideLetter() .. "_Clavicle") }
        for name, wl in pairs(g.Lean.Weights) do
            local idx = ArkChess.Pose.Bone(ply, name)
            if idx then L.bones[#L.bones + 1] = { idx = idx, wl = wl, wt = g.Twist.Weights[name] or 0 } end
        end
        H.lean[ply] = L
    end
    local want = 0
    if need then want = clamp(L.f + need * g.Gain * math.min(dt * 60, 3), 0, 1) end
    L.f = L.f + clamp(want - L.f, -g.Rate * dt, g.Rate * dt)
    if not need and L.f < 0.002 then
        leanRelease(ply, L)
        H.lean[ply] = nil
        return
    end
    effortSet(ply, L)
    local st = H.Stats
    st.effort = math.max(st.effort or 0, L.f)
    st.penche = math.max(st.penche or 0, L.f * g.Lean.Max)
    st.allonge = math.max(st.allonge or 1, L.stretch)
end

-- inclinaison du buste (degrés) et effort (0 à 1) d'un joueur
function H.LeanOf(ply)
    local L = H.lean[ply]
    return L and L.f * C.Hands.Effort.Lean.Max or 0
end

function H.EffortOf(ply)
    local L = H.lean[ply]
    return L and L.f or 0
end

-- ---------------------------------------------------------------------------
-- Gestes : liste de points de passage (repère de la table) ; { x, y, z, dur, grab, held, drop, onDrop, arc, shrink, rest }
-- ---------------------------------------------------------------------------
local function waypoint(job, x, y, z, dur, extra)
    local w = { x = x, y = y, z = z, dur = dur }
    if extra then for k, v in pairs(extra) do w[k] = v end end
    job.way[#job.way + 1] = w
    return w
end

-- Un transfert (prendre la pièce « e » en (fx, fy, fz) et la poser en (tx, ty, tz)) : au-dessus, descente, prise, levée, transport, descente, lâcher
local function addTransfer(job, e, fx, fy, fz, tx, ty, tz, extra)
    local T, g = C.Hands.Times, C.Hands
    local top = e.h * (g.GripByType[e.type] or g.GripFrac)
    local gfr = clamp(g.GripClose[1] - g.GripClose[2] * e.w, g.GripClose[3], 1)          -- serrage de la pince : moins fermée sur une grande pièce
    -- « stop » : la main arrive à vitesse nulle (la trajectoire est une courbe continue, sans arrêt aux autres points) ; « slow » : survol, la main ralentit
    -- fa : main ouverte (0 à 1), fg : pince serrée (0 à 1) : valeurs visées à la fin du segment (les doigts les rejoignent progressivement)
    waypoint(job, fx, fy, fz + top + g.Clear, T.reach, { slow = 0.3, fa = 1, fg = 0, phase = "reach" })               -- au-dessus de la pièce (elle la survole un instant)
    waypoint(job, fx, fy, fz + top, T.down, { stop = true, fa = 1, fg = 0, phase = "down" })                         -- la main descend sur la pièce
    waypoint(job, fx, fy, fz + top, T.grasp, { grab = e, stop = true, fa = 1, fg = gfr, phase = "grasp" })              -- prise : les doigts se ferment
    waypoint(job, fx, fy, fz + top + g.Clear * 0.8, T.lift, { held = e, fa = 1, fg = gfr, phase = "lift" })            -- levée (la pièce suit la main)
    waypoint(job, tx, ty, tz + top + g.Clear * 0.8, T.carry, { arc = g.CarryArc, held = e, shrink = extra and extra.shrink, mid = extra and extra.mid, fa = 1, fg = gfr, phase = "carry" })
    waypoint(job, tx, ty, tz + top + (extra and extra.dropLift or 0.2), T.place, { held = e, settle = true, stop = true, fa = 1, fg = gfr, phase = "place",
        son = extra and extra.son, sonE = e })   -- la main descend sur la case / le bac ; au bout, la piece touche (son)
    waypoint(job, tx, ty, tz + top + (extra and extra.dropLift or 0.2), T.release, { drop = e, onDrop = extra and extra.onDrop, stop = true, fa = 1, fg = 0, phase = "release" })   -- les doigts s'ouvrent
end

-- ---------------------------------------------------------------------------
-- Prise en charge d'un coup par le décor : appelée par Deco:SetBoard avec les déplacements et les prises du plan.
-- moves : { { e, from, to, fx, fy, tx, ty, promo }, ... } ; caps : { { e, seat, sq, fx, fy, fz }, ... } ; renvoie true si le geste prend le relais.
-- ---------------------------------------------------------------------------
function H.Take(deco, moves, caps, whiteSeat)
    local g = C.Hands
    if not g.Enabled or #moves == 0 then return false end
    H.Finish(deco)                                            -- un geste encore en cours : il s'achève aussitôt
    local ent = deco.ent
    local DF = ArkChess.Diff
    local seat = DF.OwnerSeat(moves[1].e.ch, whiteSeat)       -- le joueur qui joue : propriétaire de la pièce qui bouge
    local ply = (seat == 1) and ent:GetSeat1Ply() or ent:GetSeat2Ply()
    if not IsValid(ply) or ply:IsDormant() or not (ArkChess.Pose and ArkChess.Pose.SeatOf(ply)) then return false end
    local b = armBones(ply, g.Hand)
    if not armOK(b) then return false end
    local job = { deco = deco, ply = ply, seat = seat, bones = b, t0 = CurTime(), way = {}, moves = moves, caps = caps, done = 0 }
    -- d'abord les prises (la pièce prise part au bac), puis les déplacements (roque : le roi puis la tour)
    for _, c in ipairs(caps) do
        local tx, ty, tz = deco:TraySlot(c.seat, #deco.trays[c.seat] + 1)
        addTransfer(job, c.e, c.fx, c.fy, c.fz, tx, ty, tz, { shrink = true, dropLift = 0.3, son = "bac", onDrop = function() deco:AddToTray(c.e, c.seat, false) end })
        c.e.held = true
    end
    for _, m in ipairs(moves) do
        local _, _, fz = deco:SquarePos(m.from)
        local tx, ty, tz = deco:SquarePos(m.to)
        addTransfer(job, m.e, m.fx, m.fy, fz, tx, ty, tz, {
            son = (#moves <= 2) and ((#caps > 0) and "prise" or "coup") or nil,
            mid = (m.promo and deco.PromoteEntry) and function()          -- le pion devient la pièce choisie dans la main, au milieu du transport
                m.promoted = true
                m.e.promoteTo = m.promo
                deco.PromoteEntry(deco, m.e)
            end or nil,
            onDrop = function()
                m.e.x, m.e.y, m.e.z, m.e.arc = tx, ty, tz, 0
                if m.promo and not m.promoted and deco.PromoteEntry then m.e.promoteTo = m.promo deco.PromoteEntry(deco, m.e) end
            end })
        m.e.held = true
    end
    waypoint(job, 0, 0, 0, g.Times.retreat * 0.45, { over = true, phase = "over" })      -- la main se relève au-dessus du rebord du coffret
    waypoint(job, 0, 0, 0, g.Times.retreat * 0.65, { rest = true, stop = true, phase = "rest" })   -- retour au repos : mains sur les genoux
    local vit = 1 - g.SpeedVar + 2 * g.SpeedVar * ((H.Stats.gestes * 0.6180339) % 1)       -- d'un coup à l'autre la vitesse change un peu (suite à écart régulier)
    job.total = 0
    for _, w in ipairs(job.way) do
        w.dur = w.dur * vit
        job.total = job.total + w.dur
    end
    H.jobs[deco] = job
    H.Stats.gestes = H.Stats.gestes + 1
    return true
end

-- Termine un geste tout de suite : pièces posées à leur arrivée, bras remis en place
function H.Finish(deco)
    local job = H.jobs[deco]
    if not job then return end
    H.jobs[deco] = nil
    for _, m in ipairs(job.moves) do
        if m.e.held then
            m.e.held = nil
            m.e.x, m.e.y = m.tx, m.ty
            local _, _, tz = deco:SquarePos(m.to)
            m.e.z, m.e.arc = tz, 0
            if m.promo and not m.promoted and deco.PromoteEntry then m.e.promoteTo = m.promo deco.PromoteEntry(deco, m.e) end
        end
    end
    for _, c in ipairs(job.caps) do
        if c.e.held then
            c.e.held = nil
            deco:AddToTray(c.e, c.seat, false)
        end
    end
    deco.dirty = true
    H.Stats.abandons = H.Stats.abandons + 1
end

-- ---------------------------------------------------------------------------
-- Une image du geste
-- ---------------------------------------------------------------------------
local function segmentAt(job, t)
    local acc = 0
    for i, w in ipairs(job.way) do
        if t < acc + w.dur then return i, (t - acc) / math.max(w.dur, 1e-3) end
        acc = acc + w.dur
    end
    return #job.way, 1
end

local function stepJob(deco, job, now)
    local ply, b, ent = job.ply, job.bones, deco.ent
    if not IsValid(ply) or not IsValid(ent) or ply:IsDormant() then H.Finish(deco) return end
    local g = C.Hands
    local k = deco.k > 0 and deco.k or 1
    -- le repos : au-dessus du genou ; relevé à la première image (repère de la table)
    ply:SetupBones()
    local yaw = seatYaw(ent, job.seat)
    local kt = kneeTarget(ply, b, yaw)
    if not job.rest then
        if not kt then H.Finish(deco) return end
        local rs = H.rest[ply]
        job.rest = (rs and rs.curR) and (rs.curR / k) or (ent:WorldToLocal(kt) / k)      -- départ : là où est la main (pose de réflexion comprise)
        job.restEnd = ent:WorldToLocal(kt) / k                                          -- retour : sur le genou
    end
    local t = now - job.t0
    if H.Hold then t = H.Hold end                               -- arrêt sur image (essais du banc seulement)
    local i, u = segmentAt(job, math.min(t, job.total - 1e-4))
    local w1 = job.way[i]
    local w0 = job.way[i - 1]
    local function wp(w)
        if w.rest then return job.restEnd.x, job.restEnd.y, job.restEnd.z end
        return w.x, w.y, w.z
    end
    -- trajectoire : courbe de Hermite continue à travers les points de passage (vitesse sans à-coups) ; arrêt franc aux points « stop » (prise, dépose, repos)
    local n = #job.way
    local node
    node = function(kk)
        if kk <= 0 then return job.rest.x, job.rest.y, job.rest.z end
        local wk = job.way[kk]
        if wk.over then                                        -- point de passage au-dessus du rebord : entre la dépose et le genou, à OverLift au-dessus du plateau
            local px, py = node(kk - 1)
            local B = C.Board
            return job.restEnd.x + (px - job.restEnd.x) * g.OverFrac, job.restEnd.y + (py - job.restEnd.y) * g.OverFrac, B.Center[3] + B.Thickness + g.OverLift
        end
        return wp(wk)
    end
    local function tangent(kk)                                  -- vitesse (u/s) au point kk
        if kk <= 0 or kk >= n then return 0, 0, 0 end
        local wk = job.way[kk]
        if wk.stop then return 0, 0, 0 end
        local ax, ay, az = node(kk - 1)
        local bx, by, bz = node(kk + 1)
        local sc = (wk.slow or 1) / (wk.dur + job.way[kk + 1].dur)
        return (bx - ax) * sc, (by - ay) * sc, (bz - az) * sc
    end
    local x0, y0, z0 = node(i - 1)
    local x1, y1, z1 = node(i)
    local m0x, m0y, m0z = tangent(i - 1)
    local m1x, m1y, m1z = tangent(i)
    local u2, u3, D = u * u, u * u * u, w1.dur
    local h00, h10, h01, h11 = 2 * u3 - 3 * u2 + 1, u3 - 2 * u2 + u, -2 * u3 + 3 * u2, u3 - u2
    local gx = h00 * x0 + h10 * D * m0x + h01 * x1 + h11 * D * m1x
    local gy = h00 * y0 + h10 * D * m0y + h01 * y1 + h11 * D * m1y
    local gz = h00 * z0 + h10 * D * m0z + h01 * z1 + h11 * D * m1z
    if w1.arc then gz = gz + math.sin(math.pi * u) * w1.arc end
    local Gw = ent:LocalToWorld(Vector(gx, gy, gz) * k)
    local grip, err, _, need, roll = driveArm(ply, b, (g.Hand == "R") and 1 or -1, Gw, 1, yaw, true)
    if not grip then H.Finish(deco) return end
    palmStep(ply, b.hand, roll, K.Dt())
    job.need = need                                          -- le buste s'en sert à l'image suivante
    local st = H.Stats
    st.images = st.images + 1
    st.ecartSomme = st.ecartSomme + err
    if err > st.ecartMax then
        st.ecartMax = err
        st.pire = string.format("segment %d/%d cible locale (%.1f %.1f %.1f) effort %.2f buste %.1f deg bras x%.2f", i, #job.way, gx, gy, gz, H.EffortOf(ply), H.LeanOf(ply), H.lean[ply] and H.lean[ply].stretch or 1)
    end
    job.grip = grip
    fingerStep(ply, w1.fa or 0, w1.fg or 0, K.Dt())
    if w1.mid and not w1.midDone and u >= 0.5 then w1.midDone = true w1.mid() end      -- événement au milieu du transport (promotion)
    -- la pièce tenue suit la main
    local held = w1.held
    if held and held.held then
        local gl = ent:WorldToLocal(grip) / k
        local px, py, pz = gl.x, gl.y, gl.z - held.h * (g.GripByType[held.type] or g.GripFrac)
        if w1.settle then                                      -- fin de portée : la pièce glisse vers sa case pendant que la main descend (pas de saut au lâcher)
            local f = smooth(u)
            px, py, pz = px + (gx - px) * f, py + (gy - py) * f, pz + ((gz - held.h * (g.GripByType[held.type] or g.GripFrac)) - pz) * f
        end
        held.x, held.y, held.z = px, py, pz
        held.arc = 0
        if w1.shrink then held.s = 1 + (C.Trays.PieceScale - 1) * smooth(u) end
        deco:PlaceEntry(held, k)
    end
    -- événements en arrivant au point (lâcher) : tout point dépassé depuis la dernière image
    for idx = job.done + 1, i - 1 do
        local wd = job.way[idx]
        if wd.son and K.Fx and K.Fx.Poser then K.Fx.Poser(deco, wd.sonE, wd.son) end     -- la piece touche le plateau / le bac
        if wd.drop then
            wd.drop.held = nil
            if wd.onDrop then wd.onDrop() end
        end
    end
    job.done = math.max(job.done, i - 1)
    deco.dirty = true
    if t >= job.total then
        for idx = job.done + 1, #job.way do                    -- événements restants (une image lente aurait pu les sauter)
            local wd = job.way[idx]
            if wd.drop and wd.drop.held then wd.drop.held = nil if wd.onDrop then wd.onDrop() end end
        end
        H.jobs[deco] = nil
        deco.dirty = true
        local rs = H.rest[ply]
        if rs then rs.curR = ent:WorldToLocal(ent:LocalToWorld(job.restEnd * k)) end
    end
end

-- Appelée à chaque image par le décor de la table : le buste, puis le geste en cours, puis les bras au repos des joueurs assis.
-- Les os des bras sont relus par « SetupBones » pendant le calcul : le cache d'os est donc invalidé à la fin, sinon l'image affichée garde la pose
-- de l'animation pour le dernier bras réglé.
function H.Update(deco, now, dt)
    local ent = deco.ent
    if not IsValid(ent) then return end
    local g = C.Hands
    if not g.Enabled then return end
    local job = H.jobs[deco]
    local touched = {}
    if g.Effort.Enabled then
        for seat = 1, 2 do
            local ply = (seat == 1) and ent:GetSeat1Ply() or ent:GetSeat2Ply()
            if IsValid(ply) and not ply:IsDormant() and ArkChess.Pose and ArkChess.Pose.SeatOf(ply) then
                leanStep(ply, (job and job.ply == ply) and job.need or nil, dt)
                touched[ply] = true
            end
        end
    end
    if job then
        stepJob(deco, job, now)
        if IsValid(job.ply) then touched[job.ply] = true end
    end
    for ply, _ in pairs(H.fing) do                               -- doigts : retour au repos une fois le geste fini
        if IsValid(ply) and not (H.jobs[deco] and H.jobs[deco].ply == ply) then
            fingerStep(ply, 0, 0, dt)
            touched[ply] = true
        end
    end
    for ply, _ in pairs(H.palm) do                               -- poignet : la torsion se retire en douceur
        if IsValid(ply) and not (H.jobs[deco] and H.jobs[deco].ply == ply) then
            local b = armBones(ply, C.Hands.Hand)
            if armOK(b) then palmStep(ply, b.hand, nil, dt) end
            touched[ply] = true
        end
    end
    if g.RestArms then
        job = H.jobs[deco]
        for seat = 1, 2 do
            local ply = (seat == 1) and ent:GetSeat1Ply() or ent:GetSeat2Ply()
            if IsValid(ply) and not ply:IsDormant() and ArkChess.Pose and ArkChess.Pose.SeatOf(ply) then
                restArms(ply, ent, seat, now, job ~= nil and job.ply == ply)
                breathe(ply, now)
                touched[ply] = true
            end
        end
    end
    for ply in pairs(touched) do
        if IsValid(ply) then ply:InvalidateBoneCache() end
    end
end

-- Les joueurs qui ne sont plus assis (ou dont la table n'est plus dessinée) retrouvent leurs bras
local function sweep()
    local now = CurTime()
    for ply, st in pairs(H.rest) do
        if not IsValid(ply) or now - (st.seen or 0) > 0.5 then H.ReleasePlayer(ply) end
    end
end
-- Joueur qui garde des os empruntés sans être assis ni jouer un geste (geste interrompu en se levant,
-- table jamais revue de près) : rendu à la seconde, même sans pose de repos en cours.
local function libre(ply)
    if not IsValid(ply) or H.rest[ply] then return false end
    if PB.SeatOf and PB.SeatOf(ply) then return false end
    for _, job in pairs(H.jobs) do if job.ply == ply then return false end end
    return true
end
local function sweepTout()
    for ply in pairs(PB.borrowed or {}) do
        if libre(ply) then H.ReleasePlayer(ply) end
    end
end
timer.Create("ArkChess_HandsSweep", 0.5, 0, function() sweep() sweepTout() end)

-- ---------------------------------------------------------------------------
-- Interrogations
-- ---------------------------------------------------------------------------
-- Position (monde) de la main qui joue (et de la pièce qu'elle porte) pendant un geste, ou nil
function H.HeldPosition(ply)
    for _, job in pairs(H.jobs) do
        if job.ply == ply and job.grip then return job.grip end
    end
    return nil
end

-- Instant (s depuis le début du geste) d'une phase : « reach », « down », « grasp », « lift », « carry », « place », « release » ; fraction 0 = début, 1 = fin
function H.PhaseTime(deco, phase, fraction)
    local job = H.jobs[deco]
    if not job then return nil end
    local acc = 0
    for _, w in ipairs(job.way) do
        if w.phase == phase then return acc + w.dur * (fraction or 1) end
        acc = acc + w.dur
    end
    return nil
end

-- Temps restant (s) du geste en cours sur la table du joueur local
function H.RemainingTime()
    local S = K.Session
    local best = 0
    for deco, job in pairs(H.jobs) do
        if S and deco.ent and deco.ent:EntIndex() == S.entIdx then
            best = math.max(best, job.total - (CurTime() - job.t0))
        end
    end
    return math.max(0, best)
end

function H.Active(deco) return H.jobs[deco] ~= nil end

-- Décor détruit / fin de session : plus de geste, bras libérés
function H.Abort(deco)
    H.Finish(deco)
    local ent = deco.ent
    if IsValid(ent) then
        for _, ply in ipairs({ ent:GetSeat1Ply(), ent:GetSeat2Ply() }) do
            if IsValid(ply) then H.ReleasePlayer(ply) end
        end
    end
end


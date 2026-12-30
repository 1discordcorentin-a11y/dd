-- oink.industries
-- lua source: addons/ark_chess/lua/ark_chess/cl_chess_gaze.lua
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

-- Tête et regard des joueurs assis à une table d'échecs (M2a) : on voit la tête de l'adversaire bouger et où il regarde.
-- Les têtes des personnages n'ont pas de globes oculaires orientables (les yeux sont peints sur le visage) : le regard se lit par la
-- rotation du cou et de la tête (ManipulateBoneAngles sur Neck1 et Head1), jamais par SetEyeTarget. Tout est calculé côté client, pour
-- TOUS les joueurs assis (l'adversaire, les spectateurs), à partir de ce que le serveur publie déjà :
--   - l'état de la table (au trait, hors trait, tirage, fin) ;
--   - la case que le joueur au trait survole ou a choisie (variable réseau de la table « ArkChess_Look<siège> », message Ark_Chess_Look).
-- Mouvements doux : rattrapage exponentiel, micro-mouvements lents, regards de réflexion qui parcourent le plateau, regards vers l'adversaire.
-- Pur affichage : aucune décision de jeu n'en dépend.

ArkChess = ArkChess or {}
ArkChess.Client = ArkChess.Client or {}
local K = ArkChess.Client
local C = ArkChess.Config
local ST = ArkChess.STATE
local NET = ArkChess.NET

local G = K.Gaze or {}
K.Gaze = G
G.state = G.state or {}          -- par joueur : angles lissés, cible courante, os
local ID = "ArkChess_Gaze"

local PO = ArkChess.Pose
local ZERO = Angle(0, 0, 0)
local V1 = Vector(0, 0, 0)

local function clamp(v, lo, hi) if v < lo then return lo elseif v > hi then return hi end return v end

-- différence d'angle la plus courte (degrés)
local function angDiff(a, b)
    local d = (a - b) % 360
    if d > 180 then d = d - 360 end
    return d
end

local function setComp(ang, comp, v)
    if comp == "p" then ang.p = v elseif comp == "y" then ang.y = v else ang.r = v end
end

-- ---------------------------------------------------------------------------
-- Cibles
-- ---------------------------------------------------------------------------
local function whiteSeatOf(ent)
    local ws = ent:GetWhiteSeat()
    return ws > 0 and ws or 1
end

-- point au-dessus d'une case (monde)
local function squarePoint(ent, sq, lift)
    local x, y, z = ArkChess.SquareToLocal(sq, whiteSeatOf(ent))
    V1.x, V1.y, V1.z = x, y, z + (lift or 3)
    return ent:LocalToWorld(V1)
end

local function boardCenterPoint(ent)
    local B = C.Board
    V1.x, V1.y, V1.z = B.Center[1], B.Center[2], B.Center[3] + B.Thickness + 2
    return ent:LocalToWorld(V1)
end

-- position de la tête d'un joueur (monde) : os de la tête relevé d'un peu
local function headPoint(ply)
    local i = PO.Bone(ply, "Head1")
    if not i then return ply:EyePos() end
    local p = ply:GetBonePosition(i)
    return p + Vector(0, 0, 2)
end

local function seatPlayers(ent)
    return ent:GetSeat1Ply(), ent:GetSeat2Ply()
end

-- Cible du regard de « ply » assis au siège « seat » : renvoie (point monde, raison)
local function chooseTarget(ply, ent, seat, st, now)
    local g = C.Gaze
    local state = ent:GetState()
    local ws = whiteSeatOf(ent)
    local p1, p2 = seatPlayers(ent)
    local other = (seat == 1) and p2 or p1
    local turnSeat = nil
    if state == ST.PLAYING then
        local t = ent:GetTurn()                                        -- 1 = blancs, 2 = noirs
        if t == 1 or t == 2 then turnSeat = (t == 1) and ws or (3 - ws) end
    end
    if state == ST.PLAYING and turnSeat == seat then
        -- à moi de jouer : la case que je vise ; sinon je réfléchis (cases tirées au hasard, parfois un regard vers l'adversaire)
        local sq = ent:GetNWInt("ArkChess_Look" .. seat, -1)
        if sq >= 0 and sq <= 63 then
            st.scanUntil = 0
            return squarePoint(ent, sq, 3), "vise"
        end
        if now >= (st.scanUntil or 0) then
            if IsValid(other) and math.random() < g.GlanceChance then
                st.scanSq = nil
                st.scanUntil = now + g.GlanceTime
            else
                st.scanSq = math.random(0, 63)
                st.scanUntil = now + g.ScanTime[1] + math.random() * (g.ScanTime[2] - g.ScanTime[1])
            end
        end
        if st.scanSq then return squarePoint(ent, st.scanSq, 3), "reflexion" end
        if IsValid(other) then return headPoint(other), "adversaire" end
        return boardCenterPoint(ent), "plateau"
    end
    -- l'adversaire joue (ou pas de partie) : je suis la pièce qu'il déplace, sinon je le regarde, de temps en temps le plateau
    if K.Hands and K.Hands.HeldPosition and IsValid(other) then
        local hp = K.Hands.HeldPosition(other)
        if hp then return hp, "geste" end
    end
    if state == ST.PLAYING and IsValid(other) then
        local phase = (now * 0.17 + seat * 0.5) % 1                    -- environ une fois toutes les 6 s, un coup d'œil au plateau
        if phase < 0.16 then return boardCenterPoint(ent), "plateau" end
    end
    if IsValid(other) then return headPoint(other), "adversaire" end
    return boardCenterPoint(ent), "plateau"
end

-- ---------------------------------------------------------------------------
-- Application sur les os
-- ---------------------------------------------------------------------------
local function boneIndices(ply, st)
    local mdl = ply:GetModel()
    if st.model ~= mdl or not st.neck then
        st.model = mdl
        st.neck, st.head = PO.Bone(ply, "Neck1"), PO.Bone(ply, "Head1")
    end
    return st.neck, st.head
end

local function resetBones(ply, st)
    if IsValid(ply) and st.neck and st.head then
        PO.Give(ply, st.neck)
        PO.Give(ply, st.head)
    end
end

-- Direction du visage (monde) lue sur l'os de la tête : la direction des yeux dans le repère de cet os est une constante du squelette (C.Gaze.Face)
local function faceDirection(ply, head)
    local m = ply:GetBoneMatrix(head)
    if not m then return nil end
    local a, f = m:GetAngles(), C.Gaze.Face
    return a:Forward() * f[1] - a:Right() * f[2] + a:Up() * f[3]
end

local function update(ply, ent, seat, now, dt)
    local st = G.state[ply]
    if not st then
        st = { cmdYaw = 0, cmdPitch = 0, seed = math.random() * 100, ent = ent }
        G.state[ply] = st
    end
    st.ent, st.seen = ent, now
    local neck, head = boneIndices(ply, st)
    if not neck or not head then return end
    local g = C.Gaze
    local target, why = chooseTarget(ply, ent, seat, st, now)
    st.why = why
    -- direction de la tête vers la cible, dans le repère du buste (cap du joueur assis, à plat)
    local origin = headPoint(ply)
    local dir = target - origin
    local torsoYaw = ent:GetAngles().y + C.Seats[seat].yaw         -- cap du buste = cap du siège (GetAngles() d'un joueur en siège n'est pas fiable)
    local dAng = dir:Angle()
    local wantYaw = clamp(angDiff(dAng.y, torsoYaw), -g.YawLimit, g.YawLimit)
    local wantPitch = clamp(angDiff(dAng.p, 0), -g.PitchUp, g.PitchDown)                  -- Source : pitch positif = vers le bas
    -- regard libre publié par le joueur (il tourne la tête à la souris) : il passe avant tout le reste
    if ent:GetNWBool("ArkChess_HA" .. seat, false) then
        wantYaw = clamp(ent:GetNWInt("ArkChess_HY" .. seat, 0), -g.YawLimit, g.YawLimit)
        wantPitch = clamp(ent:GetNWInt("ArkChess_HP" .. seat, 0), -g.PitchUp, g.PitchDown)
        st.why = "libre"
    end
    -- micro-mouvements lents (jamais une tête figée)
    wantYaw = wantYaw + math.sin(now * 0.9 + st.seed) * g.Noise
    wantPitch = wantPitch + math.sin(now * 0.7 + st.seed * 1.7) * g.Noise * 0.7
    wantPitch = wantPitch + g.RestPitch
    -- boucle fermée : le visage mesuré (os de la tête, avec le buste penché et la pose d'assise) est ramené vers la direction voulue ; la commande
    -- donnée au cou et à la tête est corrigée de l'écart à chaque image (rattrapage exponentiel). Sans lecture d'os : boucle ouverte.
    local k = 1 - math.exp(-dt * g.Smooth)
    local fd = faceDirection(ply, head)
    st.curYaw, st.curPitch = nil, nil
    if fd then
        local fa = fd:Angle()
        local curYaw, curPitch = angDiff(fa.y, torsoYaw), angDiff(fa.p, 0)
        local ey, ep = wantYaw - curYaw, wantPitch - curPitch
        st.curYaw, st.curPitch = curYaw, curPitch
        if math.abs(ey) < 100 and math.abs(ep) < 100 then            -- lecture absurde (os périmés) : on n'insiste pas
            st.cmdYaw = clamp(st.cmdYaw + ey * k, -g.CmdLimit, g.CmdLimit)
            st.cmdPitch = clamp(st.cmdPitch + ep * k, -g.CmdLimit, g.CmdLimit)
        end
    else
        st.cmdYaw = st.cmdYaw + (wantYaw - st.cmdYaw) * k
        st.cmdPitch = st.cmdPitch + (wantPitch - st.cmdPitch) * k
    end
    local axN, axH = g.Axes.neck, g.Axes.head
    local aNeck, aHead = Angle(0, 0, 0), Angle(0, 0, 0)
    local share = g.NeckShare
    setComp(aNeck, axN.yaw, st.cmdYaw * share * axN.yawSign)
    setComp(aNeck, axN.pitch, st.cmdPitch * share * axN.pitchSign)
    setComp(aHead, axH.yaw, st.cmdYaw * (1 - share) * axH.yawSign)
    setComp(aHead, axH.pitch, st.cmdPitch * (1 - share) * axH.pitchSign)
    PO.Ang(ply, neck, aNeck)
    PO.Ang(ply, head, aHead)
    st.dbg = { torso = torsoYaw, dirYaw = dAng.y, dirPitch = angDiff(dAng.p, 0), wantYaw = wantYaw, wantPitch = wantPitch, aNeck = aNeck, aHead = aHead, target = target }
end

-- Ligne de diagnostic du banc
function G.DebugLine(ply)
    local st = G.state[ply]
    if not st or not st.dbg then return "aucun regard réglé" end
    local d = st.dbg
    return string.format("raison=%s ; cap du buste %.1f ; direction cible yaw %.1f pitch %.1f ; voulu yaw %.1f pitch %.1f ; mesuré yaw %s pitch %s ; commande yaw %.1f pitch %.1f ; cou %s tête %s ; cible (%.1f %.1f %.1f)",
        tostring(st.why), d.torso, d.dirYaw, d.dirPitch, d.wantYaw, d.wantPitch, st.curYaw and string.format("%.1f", st.curYaw) or "?", st.curPitch and string.format("%.1f", st.curPitch) or "?",
        st.cmdYaw, st.cmdPitch, tostring(d.aNeck), tostring(d.aHead), d.target.x, d.target.y, d.target.z)
end

-- ---------------------------------------------------------------------------
-- Boucle : tous les joueurs assis aux tables proches
-- ---------------------------------------------------------------------------
local lastTime = 0
local seenNow = {}

local function think()
    if not C.Gaze.Enabled then return end
    -- 08/11/2026 : ce hook tourne a chaque image pour tous ; sans table dessinee, sans tete
    -- a remettre et sans partie, il n'a rien a faire
    local byEnt = K.Board and K.Board.ByEnt
    if not (byEnt and next(byEnt)) and not next(G.state) and not K.Session then return end
    local now = CurTime()
    local dt = math.min(K.Dt(), 0.1)
    lastTime = now
    for p in pairs(seenNow) do seenNow[p] = nil end
    if byEnt then
        for ent, d in pairs(byEnt) do
            if IsValid(ent) and not ent:IsDormant() and not d.lointain then
                local p1, p2 = seatPlayers(ent)
                if IsValid(p1) then update(p1, ent, 1, now, dt) seenNow[p1] = true end
                if IsValid(p2) then update(p2, ent, 2, now, dt) seenNow[p2] = true end
            end
        end
    end
    -- ceux qui ne sont plus assis : on remet la tête à sa place
    for ply, st in pairs(G.state) do
        if not seenNow[ply] then
            resetBones(ply, st)
            G.state[ply] = nil
        end
    end
    G.SendLook(now)
    G.SendHead(now)
end

-- ---------------------------------------------------------------------------
-- Mon regard libre : en vue assise, l'orientation de ma tête (souris) est envoyée au serveur, qui la publie ; « actif » quand je regarde
-- ailleurs que droit devant (plus de 2 degrés). Lacet par rapport au buste, tangage absolu (positif = vers le bas).
-- ---------------------------------------------------------------------------
G.headSent, G.headSentAt = nil, 0
function G.SendHead(now)
    local S = K.Session
    local V = K.View
    if not S or not V then return end
    local ent = K.GetTable()
    if not IsValid(ent) then return end
    local active = V.target == "seat" and V.k < 0.3 and (math.abs(V.lookYaw) > 2 or math.abs(V.lookPitch) > 2)
    local yaw, pitch = 0, 0
    if active then
        local _, a = V.PoseSeat(ent, S.seat)
        yaw = math.Round(angDiff(a.y, ent:GetAngles().y + C.Seats[S.seat].yaw))
        pitch = math.Round(angDiff(a.p, 0))
    end
    local key = (active and 1 or 0) .. ":" .. yaw .. ":" .. pitch
    if key == G.headSent or now - G.headSentAt < C.View.HeadSend then return end
    G.headSent, G.headSentAt = key, now
    net.Start(NET.Head)
    net.WriteUInt(math.Clamp(yaw + 128, 0, 255), 8)
    net.WriteUInt(math.Clamp(pitch + 64, 0, 127), 7)
    net.WriteBool(active)
    net.SendToServer()
end

-- ---------------------------------------------------------------------------
-- Mon propre regard : la case que je survole ou que j'ai choisie est envoyée au serveur (qui la publie), seulement à mon tour
-- ---------------------------------------------------------------------------
G.lastSent, G.lastSentAt = 0, 0

function G.SendLook(now)
    local S = K.Session
    local code = 0
    if S and S.state == ST.PLAYING and S.hasMatch and K.MyTurn() then
        local sq = S.hover or S.selected
        if sq and sq >= 0 and sq <= 63 then code = sq + 1 end
    end
    if code ~= G.lastSent and now - G.lastSentAt >= C.Gaze.SendInterval then
        G.lastSent, G.lastSentAt = code, now
        net.Start(NET.Look)
        net.WriteUInt(code, 7)
        net.SendToServer()
    end
end

function G.Start()
    hook.Add("Think", ID, think)
end

-- Fin de session : la tête de chacun retrouve sa pose (le décor des tables s'éteint de lui-même quand on s'éloigne)
function G.Stop()
    hook.Remove("Think", ID)
    for ply, st in pairs(G.state) do resetBones(ply, st) end
    G.state = {}
    G.lastSent, G.lastSentAt = 0, 0
    G.headSent, G.headSentAt = nil, 0
end

-- Le regard tourne tant qu'il existe une table dessinée près du joueur local (pas seulement pendant ma session : on voit aussi
-- jouer les autres) : démarré une fois pour toutes au chargement.
G.Start()


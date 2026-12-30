-- oink.industries
-- lua source: addons/ark_toshi/lua/ark_toshi/sh_ark_toshi_mouvement.lua
-- ───────────────────────────────────────────────────────────────
-- Auto-attaques : déplacements imposés
--
--  * élan : vitesse imposée pendant une durée (hook Move, partagé : le
--    joueur local le prédit, pas d'à-coups) ;
--  * étourdi : contrôles du serveur (ARK_CC : hitstun + root, source « ark_toshi ») ;
--    plus de déplacement, de saut ni d'auto-attaque ;
--  * attire : glisse l'entité vers un point en une durée (jonglage aérien) ;
--  * projection : lancé (déplacements gelés), puis rappel à l'atterrissage ;
--  * arrêt (vitesse annulée) / fin d'élan ;
--  * gravité : 0 = suspendu en l'air (jonglage), 1 = normale ;
--  * ralenti : vitesse de marche multipliée.
-- Les PNJ n'ont pas de hook Move : on les déplace au SetPos côté serveur.
-- ───────────────────────────────────────────────────────────────

Ark_Toshi = Ark_Toshi or {}
Ark_Toshi.ElanPNJ = Ark_Toshi.ElanPNJ or {}   -- PNJ en élan (serveur) : seuls eux sont déplacés à la main

if SERVER then util.AddNetworkString("ark_toshi_mv") end

local function Maintenant() return CurTime() end

-- Dégâts de chute : aucune chute causée par le combat ne blesse. Un joueur poussé, lancé, suspendu ou arrêté par ce système (élan, dash, double saut, projection, jonglage)
-- est marqué : sa prochaine réception ne coûte rien. La marque tombe s'il reste 0,5 s au sol sans tomber (élan qui
-- ne quitte pas le sol). Une chute ordinaire, sans le combat, garde les dégâts du jeu.
local marquesChute = {}    -- joueur -> false (en l'air) | instant où il a été revu au sol
function Ark_Toshi.MarquerChute(ent)
    if CLIENT or not IsValid(ent) or not ent:IsPlayer() then return end
    marquesChute[ent] = false
end
if SERVER then
    hook.Add("GetFallDamage", "Ark_Toshi_PasDeChute", function(ply)
        if marquesChute[ply] == nil then return end      -- pas notre chute : rien renvoyé, le jeu décide
        marquesChute[ply] = nil
        return 0
    end)
    hook.Add("Think", "Ark_Toshi_MarquesChute", function()
        local t = CurTime()
        for p, sol in pairs(marquesChute) do
            if not IsValid(p) or not p:Alive() then
                marquesChute[p] = nil
            elseif not p:OnGround() or p.Ark_Toshi_Mv or Ark_Toshi.Projete(p) then
                marquesChute[p] = false            -- en l'air, ou poussée encore en cours (recul de parade 0,8 s...)
            elseif not sol then
                marquesChute[p] = t
            elseif t - sol > 0.5 then
                marquesChute[p] = nil
            end
        end
    end)
end

-- Élan ------------------------------------------------------------------------

-- frein : vitesse gardée à la fin (défaut : C.FREIN_FIN_ELAN, au sol seulement) ; donné = appliqué partout (dash)
-- coup : élan du lanceur d'un coup (rotation du corps bornée autour de sa direction, marche gardée : C.ELAN_GARDE_MARCHE)
-- 18/11 : l'élan est une FENÊTRE [t0, t1[ en temps de commande, jamais effacée par le crochet Move chez le client : la
-- prédiction rejoue des commandes passées (correction du serveur) et doit retrouver le même élan aux mêmes ticks. Heures
-- en double : un flottant n'a plus que 0,03 s de précision après quelques jours de serveur (fin d'élan décalée d'un tick
-- entre le client et le serveur = position corrigée).
local function EnvoyerElan(ent, st)
    net.Start("ark_toshi_mv")
    net.WriteVector(st and st.v or vector_origin)
    net.WriteDouble(st and st.t0 or 0)
    net.WriteDouble(st and st.t1 or 0)
    net.WriteFloat(st and st.frein or -1)
    net.WriteBool(st ~= nil and st.coup == true)
    net.Send(ent)
end

function Ark_Toshi.Elan(ent, vel, duree, frein, coup)
    if not IsValid(ent) then return end
    local t0 = Maintenant()
    local st = {v = vel, t0 = t0, t1 = t0 + (duree or 0.2), frein = frein, coup = coup or nil}
    ent.Ark_Toshi_Mv = st
    if SERVER and not ent:IsPlayer() then Ark_Toshi.ElanPNJ[ent] = true end
    Ark_Toshi.MarquerChute(ent)
    if SERVER and ent:IsPlayer() and not ent:IsBot() then EnvoyerElan(ent, st) end
    return st
end

-- Vitesse et durée de l'élan d'une chorégraphie (ev : {t, "elan", dir, force, duree, amorti}), dans le repère de visée
-- de l'entité. Partagée : le serveur (A.elan) et la prédiction du joueur local (cl_ark_toshi_combat.lua) calculent le
-- même élan. lanceur : l'élan du lanceur du coup (amorti au départ, C.AMORTI_ELAN).
function Ark_Toshi.VitesseElan(ent, ev, lanceur)
    local C = Ark_Toshi.Config
    local f = ev.force or 0
    if ev.amorti and ev[1] == 0 and lanceur then f = f * C.AMORTI_ELAN end
    local a = Angle(0, ent:IsPlayer() and ent:EyeAngles().y or ent:GetAngles().y, 0)
    local d = ev.dir or {0, 0, 0}
    return (a:Forward() * (d[1] or 0) + a:Right() * (d[2] or 0) + a:Up() * (d[3] or 0)) * f * C.ECHELLE, ev.duree or 0.2
end

function Ark_Toshi.StopElan(ent, garderVertical)
    if not IsValid(ent) then return end
    ent.Ark_Toshi_Mv = nil
    if SERVER then
        if ent:IsPlayer() then
            local v = ent:GetVelocity()
            ent:SetVelocity(-Vector(v.x, v.y, garderVertical and 0 or v.z))
            if not ent:IsBot() then EnvoyerElan(ent, nil) end
        end
    end
end

-- Fin d'élan : l'élan n'est plus maintenu, la vitesse acquise reste
-- (freinée au sol comme une fin d'élan normale, au tick suivant)
function Ark_Toshi.FinElan(ent)
    if not IsValid(ent) then return end
    local st = ent.Ark_Toshi_Mv
    if not st then return end
    st.t1 = Maintenant()
    if SERVER and ent:IsPlayer() and not ent:IsBot() then EnvoyerElan(ent, st) end
end

-- Arrêt : vitesse annulée, verticale comprise (en l'air, le perso repart de
-- l'arrêt : c'est ce qui le tient en l'air d'un coup à l'autre). Un élan en
-- cours n'est pas coupé : le client le réimpose à chaque tick.
function Ark_Toshi.Arreter(ent)
    if CLIENT or not IsValid(ent) or not ent:IsPlayer() then return end
    ent:SetVelocity(-ent:GetVelocity())
    Ark_Toshi.MarquerChute(ent)
end

if CLIENT then
    net.Receive("ark_toshi_mv", function()
        local v, t0, t1, frein, coup = net.ReadVector(), net.ReadDouble(), net.ReadDouble(), net.ReadFloat(), net.ReadBool()
        local ply = LocalPlayer()
        if not IsValid(ply) then return end
        ply.Ark_Toshi_Mv = t1 > 0 and {v = v, t0 = t0, t1 = t1, frein = frein >= 0 and frein or nil, coup = coup or nil} or nil
    end)
end

-- Lacet du corps (18/11, Toshi : « le perso ne suit pas la caméra quand je frappe ») : pendant un geste (coup, dash,
-- réaction ; pas une posture), le corps tourne vers le lacet de la visée à C.ROTATION_COUP degrés par seconde au plus ;
-- pendant l'élan d'un coup, il reste à C.ROTATION_COUP_ELAN degrés au plus de la direction de l'élan (fixée au départ).
-- Partagé : le corps affiché du proxy (sh_ark_toshi_anim.lua) et les hitbox du serveur (sv_ark_toshi.lua, Boite) suivent
-- le même lacet. Hors geste, ou C.ROTATION_COUP = 0 : la visée (le comportement d'avant). État sur le geste lui-même
-- (ent.Ark_Toshi_Anim) : un nouveau geste repart de la visée.
-- 21/11 : aussi pendant un coup des poings du nouveau combat (geste du serveur sur le vrai modèle, ent.Ark_Toshi_CoupPoings,
-- Ark_Toshi.DebutCoupPoings) : même rotation, même borne pendant son élan.
function Ark_Toshi.LacetCorps(ent, t)
    local vise = ent:IsPlayer() and ent:EyeAngles().y or ent:GetAngles().y
    local st = ent.Ark_Toshi_Anim
    if not st or st.posture then
        st = ent.Ark_Toshi_CoupPoings
        if not st then return vise end
        t = t or Maintenant()
        if t >= st.fin then return vise end
    end
    local C = Ark_Toshi.Config
    local vit = tonumber(C.ROTATION_COUP) or 0
    if vit <= 0 then
        st.lacetCorps = nil
        return vise
    end
    t = t or Maintenant()
    local y = st.lacetCorps
    if y == nil then
        y = vise
    elseif t > (st.lacetT or t) then
        y = math.ApproachAngle(y, vise, vit * (t - st.lacetT))
    end
    local borne = tonumber(C.ROTATION_COUP_ELAN) or 180
    local mv = ent.Ark_Toshi_Mv
    if mv and mv.coup and borne < 180 and t >= (mv.t0 or t) and t < mv.t1 and mv.v.x * mv.v.x + mv.v.y * mv.v.y > 1 then
        local ye = math.deg(math.atan2(mv.v.y, mv.v.x))
        local d = math.AngleDifference(y, ye)
        if d > borne then y = ye + borne elseif d < -borne then y = ye - borne end
    end
    y = math.NormalizeAngle(y)
    st.lacetCorps = y
    if t > (st.lacetT or -math.huge) then st.lacetT = t end
    return y
end

-- 21/11 : lacet du corps pendant un coup des poings du nouveau combat, nil hors coup (la visée, comme avant). Lu par la
-- touche du serveur (ARK_MELEE_AUTO.GetOBB, sh_melee_class_combo.lua) et par le corps affiché (cl_ark_toshi_poings.lua).
function Ark_Toshi.LacetPoings(ent, t)
    local cp = ent.Ark_Toshi_CoupPoings
    if not cp then return end
    local ta = ent.Ark_Toshi_Anim
    if ta and not ta.posture then return end            -- un geste d'ark_toshi (coup paré, garde cassée...) mène
    t = t or Maintenant()
    if t >= cp.fin then return end
    return Ark_Toshi.LacetCorps(ent, t)
end

-- Étourdi au sens du combat : plus d'auto-attaque. Joueur : tout contrôle du serveur qui interdit l'attaque
-- (ARK_CC, serveur) ; côté client, ceux qu'on pose (hitstun) et l'étourdissement du serveur. PNJ : notre échéance.
function Ark_Toshi.Etourdi(ent)
    if not IsValid(ent) then return false end
    if ent:IsPlayer() and ARK_CC then
        if SERVER and ARK_CC.IsBlocked then return ARK_CC.IsBlocked(ent, "attack") == true end
        return ARK_CC.Has(ent, "hitstun") or ARK_CC.Has(ent, "stun")
    end
    return (ent.Ark_Toshi_EtourdiT or 0) > CurTime()
end

-- Immobile : plus de déplacement ni de saut (root et étourdissement du serveur ; PNJ : notre échéance)
function Ark_Toshi.Immobile(ent)
    if not IsValid(ent) then return false end
    if ent:IsPlayer() and ARK_CC then return ARK_CC.Has(ent, "root") or ARK_CC.Has(ent, "stun") end
    return (ent.Ark_Toshi_EtourdiT or 0) > CurTime()
end

-- projeté : déplacements gelés jusqu'à l'atterrissage + 0,1 s
function Ark_Toshi.Projete(ent)
    return IsValid(ent) and ent:GetNWBool("Ark_Toshi_Projete", false)
end

-- 18/11 : élan d'un coup qui garde la marche (C.ELAN_GARDE_MARCHE) : direction unitaire de l'élan au sol, ou nil
local function DirElan(st)
    if not st.coup or (tonumber(Ark_Toshi.Config.ELAN_GARDE_MARCHE) or 0) < 1 then return end
    local l = math.sqrt(st.v.x * st.v.x + st.v.y * st.v.y)
    if l < 0.01 then return end
    return st.v.x / l, st.v.y / l
end

-- vitesse de marche voulue (commande) le long de (ex, ey), plafonnée à la vitesse maximale
local function MarcheLe(mv, ex, ey)
    local a = mv:GetMoveAngles()
    local f, r = a:Forward(), a:Right()
    local av, cote = mv:GetForwardSpeed(), mv:GetSideSpeed()
    local wx, wy = f.x * av + r.x * cote, f.y * av + r.y * cote
    local l = math.sqrt(wx * wx + wy * wy)
    local m = mv:GetMaxSpeed()
    if m and m > 0 and l > m then wx, wy = wx * m / l, wy * m / l end
    return math.max(0, wx * ex + wy * ey)
end

hook.Add("Move", "Ark_Toshi_Mouvement", function(ply, mv)
    local st = ply.Ark_Toshi_Mv
    if st then
        local t = Maintenant()
        if st.t0 and t < st.t0 + engine.TickInterval() * 0.5 then
            -- l'élan part au tick qui SUIT son départ : posé par l'attaque (après le déplacement de la commande, chez le
            -- serveur comme dans la prédiction) ; une commande rejouée d'avant lui ou de son tick n'en a pas
        elseif t >= st.t1 then
            -- fin de poussée au sol : freinage voulu (friction + décélération
            -- fixe), bien plus sec que la friction Source -> glissade courte. 18/11 : une seule fois, au premier tick
            -- passé t1 (rejoué à l'identique par la prédiction) ; effacé ensuite par le serveur, et par le client une
            -- seconde plus tard (plus aucune commande à rejouer d'aussi loin)
            if not st.t0 or t < st.t1 + engine.TickInterval() - 1e-6 then
                if st.frein then
                    local v = mv:GetVelocity()
                    v.x, v.y = v.x * st.frein, v.y * st.frein
                    mv:SetVelocity(v)
                elseif ply:OnGround() then
                    local v, f = mv:GetVelocity(), Ark_Toshi.Config.FREIN_FIN_ELAN
                    local ex, ey = DirElan(st)
                    if ex then
                        -- seulement l'élan est freiné : pas en dessous de la marche voulue dans sa direction, le côté
                        -- est gardé
                        local le = v.x * ex + v.y * ey
                        if le > 0 then
                            local n = math.max(le * f, math.min(le, MarcheLe(mv, ex, ey)))
                            v.x, v.y = v.x + (n - le) * ex, v.y + (n - le) * ey
                        end
                    else
                        v.x, v.y = v.x * f, v.y * f
                    end
                    mv:SetVelocity(v)
                end
            end
            if SERVER or not st.t0 or t >= st.t1 + 1 then ply.Ark_Toshi_Mv = nil end
        else
            local ex, ey = DirElan(st)
            if ex then
                -- 18/11 : l'élan remplace la vitesse dans SA direction ; le pas de côté continue
                local v = mv:GetVelocity()
                local le = v.x * ex + v.y * ey
                v.x, v.y, v.z = v.x - le * ex + st.v.x, v.y - le * ey + st.v.y, st.v.z
                mv:SetVelocity(v)
            else
                mv:SetVelocity(st.v)
            end
        end
    end
    -- 21/11 : coup des poings du nouveau combat : le lacet du corps avance à chaque commande (serveur, et prédiction du
    -- joueur local), comme la boîte d'un coup d'ark_toshi à chaque tick
    if ply.Ark_Toshi_CoupPoings then Ark_Toshi.LacetPoings(ply) end
    -- 16/11 : seulement notre état « projeté ». Root et étourdissement des joueurs sont déjà tenus par ARK_CC
    -- (sh_ark_cc.lua, SetupMove), avec ses exceptions (mudras, charge de chakra, intangibilité) : les rejouer ici
    -- figeait TOUS les joueurs contrôlés, même hors de notre combat.
    if Ark_Toshi.Projete(ply) then
        mv:SetForwardSpeed(0)
        mv:SetSideSpeed(0)
        mv:SetButtons(bit.band(mv:GetButtons(), bit.bnot(IN_JUMP)))
    end
    -- 18/11 : garde parfaite de 2 s (Toshi : « quand la personne pare, elle ne peut plus bouger ») : pendant la fenêtre,
    -- ni pas ni saut, vitesse au sol nulle ; la vue et le corps tournent ; en l'air la gravité continue (vitesse
    -- verticale gardée, plus de contrôle en l'air). Le dash et le double saut sont refusés à leur départ (crochet
    -- Ark_DeplacementRefuse, sh_ark_toshi_combat.lua). Serveur : la fenêtre ouverte par K.DebutGarde ; joueur local :
    -- celle du message de la posture (prédit, pas d'à-coups), relâchée dès qu'il lâche la garde.
    local K = Ark_Toshi.Combat
    if K and K.ParfaiteImmobile and K.ParfaiteImmobile(ply) then
        mv:SetForwardSpeed(0)
        mv:SetSideSpeed(0)
        mv:SetUpSpeed(0)
        mv:SetButtons(bit.band(mv:GetButtons(), bit.bnot(IN_JUMP)))
        if ply:OnGround() then
            local v = mv:GetVelocity()
            if v.x ~= 0 or v.y ~= 0 then
                v.x, v.y = 0, 0
                mv:SetVelocity(v)
            end
        end
    end
end)

if CLIENT then return end

-- Serveur uniquement ------------------------------------------------------------

-- Étourdissement : contrôles du serveur (vetos, ténacité, immunités, nettoyage à la mort). Ni anim ni verrou
-- d'anim : la réaction jouée est celle de la chorégraphie. PNJ (hors ARK_CC) : échéance serveur.
local SOURCE_CC = "ark_toshi"
function Ark_Toshi.Etourdir(ent, d, att)
    if not IsValid(ent) or not d or d <= 0 then return end
    if ent:IsPlayer() then
        if ARK_CC and ARK_CC.Add then
            ARK_CC.Add(ent, "hitstun", SOURCE_CC, d, att)
            ARK_CC.Add(ent, "root", SOURCE_CC, d, att)
        end
        return
    end
    ent.Ark_Toshi_EtourdiT = math.max(ent.Ark_Toshi_EtourdiT or 0, CurTime() + d)
end

-- Silence : plus d'auto-attaque (ARK_CC « suppress » : attaque et techniques) ; PNJ : échéance serveur
function Ark_Toshi.Silencier(ent, d, att)
    if not IsValid(ent) or not d or d <= 0 then return end
    if ent:IsPlayer() then
        if ARK_CC and ARK_CC.Add then ARK_CC.Add(ent, "suppress", SOURCE_CC, d, att) end
        return
    end
    ent.Ark_Toshi_EtourdiT = math.max(ent.Ark_Toshi_EtourdiT or 0, CurTime() + d)
end

function Ark_Toshi.Gravite(ent, g)
    if not IsValid(ent) or not ent:IsPlayer() then return end
    if g == 0 then
        Ark_Toshi.MarquerChute(ent)
        ent:SetGravity(0.0001)             -- 0 voudrait dire « gravité normale »
        local v = ent:GetVelocity()
        ent:SetVelocity(Vector(0, 0, -v.z))
    else
        ent:SetGravity(1)
    end
end

function Ark_Toshi.Ralentir(ent, f)
    if not IsValid(ent) or not ent:IsPlayer() then return end
    if f >= 1 then
        if ent.Ark_Toshi_Vitesses then
            ent:SetWalkSpeed(ent.Ark_Toshi_Vitesses[1])
            ent:SetRunSpeed(ent.Ark_Toshi_Vitesses[2])
            ent.Ark_Toshi_Vitesses = nil
        end
        return
    end
    ent.Ark_Toshi_Vitesses = ent.Ark_Toshi_Vitesses or {ent:GetWalkSpeed(), ent:GetRunSpeed()}
    ent:SetWalkSpeed(ent.Ark_Toshi_Vitesses[1] * f)
    ent:SetRunSpeed(ent.Ark_Toshi_Vitesses[2] * f)
end

function Ark_Toshi.Impulsion(ent, v)
    if not IsValid(ent) then return end
    Ark_Toshi.MarquerChute(ent)
    if ent:IsPlayer() then ent:SetVelocity(v) else ent:SetVelocity(ent:GetVelocity() + v) end
end

local deplaces = {}        -- ent -> {de, a, t0, t1} (attire) | {v, t1} (PNJ en élan)

function Ark_Toshi.Attire(ent, cible, duree)
    if not IsValid(ent) then return end
    Ark_Toshi.MarquerChute(ent)
    deplaces[ent] = {de = ent:GetPos(), a = cible, t0 = CurTime(), t1 = CurTime() + math.max(duree or 0.3, 0.05)}
end

local projetes = {}        -- ent -> {rappel, t0}

function Ark_Toshi.Projeter(ent, v, rappel)
    if not IsValid(ent) then return end
    Ark_Toshi.MarquerChute(ent)
    deplaces[ent] = nil
    Ark_Toshi.Gravite(ent, 1)
    if ent:IsPlayer() then
        ent:SetPos(ent:GetPos() + Vector(0, 0, 2))      -- décolle, sinon le sol freine tout
        ent:SetVelocity(v - ent:GetVelocity())
    end
    ent:SetNWBool("Ark_Toshi_Projete", true)
    projetes[ent] = {rappel = rappel, t0 = CurTime()}
end

local function Glisser(ent, pos)
    -- pas à travers les murs : trace de coque depuis la position actuelle
    local mins, maxs = ent:OBBMins(), ent:OBBMaxs()
    local tr = util.TraceHull({start = ent:GetPos(), endpos = pos, mins = mins, maxs = maxs, filter = ent, mask = MASK_PLAYERSOLID})
    ent:SetPos(tr.HitPos)
end

hook.Add("Think", "Ark_Toshi_Deplacements", function()
    local t = CurTime()
    for ent, d in pairs(deplaces) do
        if not IsValid(ent) then
            deplaces[ent] = nil
        elseif d.a then
            local f = math.Clamp((t - d.t0) / (d.t1 - d.t0), 0, 1)
            f = 1 - (1 - f) * (1 - f)                    -- ease-out
            Glisser(ent, LerpVector(f, d.de, d.a))
            if ent:IsPlayer() then ent:SetVelocity(-ent:GetVelocity()) end
            if f >= 1 then deplaces[ent] = nil end
        end
    end
    -- PNJ en élan (pas de hook Move pour eux) : ceux qu'Ark_Toshi.Elan a inscrits, pas tous les PNJ de la carte
    for ent in pairs(Ark_Toshi.ElanPNJ) do
        local st = IsValid(ent) and ent.Ark_Toshi_Mv
        if not st or t >= st.t1 then
            if IsValid(ent) then ent.Ark_Toshi_Mv = nil end
            Ark_Toshi.ElanPNJ[ent] = nil
        else
            local dt = FrameTime()
            local pos = ent:GetPos()
            pos.x, pos.y = pos.x + st.v.x * dt, pos.y + st.v.y * dt
            Glisser(ent, pos)
        end
    end
    for ent, p in pairs(projetes) do
        if not IsValid(ent) then
            projetes[ent] = nil
        else
            local sol = ent:IsPlayer() and ent:OnGround() or not ent:IsPlayer()
            if (sol and t - p.t0 > 0.15) or t - p.t0 > 3 then
                projetes[ent] = nil
                timer.Simple(0.1, function()
                    if IsValid(ent) and not projetes[ent] then ent:SetNWBool("Ark_Toshi_Projete", false) end
                end)
                if p.rappel then p.rappel() end
            end
        end
    end
end)


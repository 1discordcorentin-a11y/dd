-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/sub_nuee_papillon.lua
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

--[[ TRANSFORMATION NUEE PAPILLON (sub_nuee_papillon, technique personnalisee, ticket #124, 25/12/2026)
Un deplacement hors combat : ni degat, ni soin, ni controle, ni protection.
  1. SIGNES, puis DISSOLUTION (T_DISSOLUTION s) : elle ne bouge plus, son corps se defait en papillons.
  2. VOL (`duration` s) : la nuee file ou l'on regarde, a PLAFOND u du sol au plus. Un obstacle plus bas : elle monte et
     passe dessus. Un mur plus haut l'arrete : le corps garde sa boite de collision, rien n'est jamais traverse et il n'y
     a jamais de place a chercher au retour. Reculer = ralentir.
  3. RETOUR (T_RETOUR s) : Utiliser, clic droit, fin de la duree, eau, coup recu ou controle subi (T_RETOUR_VITE).
Le mouvement est dans SetupMove, joue par le serveur ET par la prediction du client qui vole (comme le Phenix,
sh_komyoton_vol.lua). Le serveur tient N.vols[joueur] ; le client du lanceur en recoit une copie.
Regles et refus : ark_sv_blocs/autorun/sub_nuee_papillon.lua. Rendu : subjutsu/cl_nuee_papillon.lua. ]]
ARK_NUEE = ARK_NUEE or {}
local N = ARK_NUEE
local JID = "sub_nuee_papillon"
N.JID = JID
N.NET = "ArkNueePapillon"
-- etat lu par tous les clients (ARK_NV, sh_ark_netvar.lua) : ArkNuee en cours, ArkNueeT0 debut, ArkNueeR0 et ArkNueeR1 debut
-- et fin du retour (0 : pas encore)
N.T_DISSOLUTION = 3.6
N.T_RETOUR = 2.6
N.T_RETOUR_VITE = 0.5
-- les temps de la dissolution : le corps devient papillons de MUE_A a MUE_B, tout s'envole a ENVOL
N.MUE_A, N.MUE_B, N.ENVOL = 0.95, 2.65, 2.75
N.vols = N.vols or {}           -- [joueur] = { t0, fin, vitesse, r0, r1 }
local vols = N.vols

local PLAFOND = 200             -- hauteur au-dessus du sol (u) : 5 m
local GARDE = 46                -- plus bas, elle remonte : jamais collee au sol
local MONTEE = 480              -- vitesse de montee devant un obstacle (u/s)
local CHUTE = 420               -- vitesse de descente au plus
local ENVOL_T, ENVOL_V = 0.45, 240
local ACCEL = 6                 -- approche de la vitesse voulue, par seconde
local RECUL = 0.45              -- reculer : part de la vitesse gardee
N.PLAFOND = PLAFOND
-- Une gravite de 0 veut dire « normale » pour le moteur (StartGravity) : une valeur infime l'eteint vraiment.
N.SANS_POIDS = 0.0001
-- le moteur garde la gravite en simple precision (0.0001 se relit 0.00009999...) : jamais d'egalite, toujours ce seuil
N.POIDS_MIN = 0.001

local function Num(v, d)
    v = tonumber(v)
    if v == nil or v ~= v then return d end
    return v
end
N.Num = Num

-- enracine ou etourdi : la nuee freine (le serveur la fait rentrer juste apres)
local function Bloque(ply)
    return ply:GetNWBool("IsStunned", false) or ply:GetNWBool("ARK_CC_root", false) or ply:GetNWBool("ARK_CC_stun", false)
end
-- ralenti de controle : meme formule que ARK_CC_EnforceMovement
local function Ralenti(ply)
    if not ply:GetNWBool("ARK_CC_slow", false) or (ARK_IsCCImmune and ARK_IsCCImmune(ply)) then return 1 end
    local r = SERVER and (ply.Ark_EquipSlowResistPct or 0) or ply:GetNWFloat("Ark_EquipSlowResistPct", 0)
    return 1 - 0.4 * (1 - math.Clamp(r, 0, 90) / 100)
end

local A, B, RES = Vector(), Vector(), {}
local LIGNE = { start = A, endpos = B, mask = MASK_PLAYERSOLID_BRUSHONLY, output = RES }
local BOITE = { start = A, endpos = B, mins = Vector(-14, -14, 6), maxs = Vector(14, 14, 70), mask = MASK_PLAYERSOLID_BRUSHONLY, output = RES }

--- Hauteur des pieds au-dessus du sol, ou plus que PLAFOND si le sol est loin (falaise, vide).
local function Hauteur(ply, o)
    LIGNE.filter = ply
    A:SetUnpacked(o.x, o.y, o.z + 4)
    B:SetUnpacked(o.x, o.y, o.z - PLAFOND - 200)
    util.TraceLine(LIGNE)
    return RES.Hit and o.z - RES.HitPos.z or PLAFOND + 200
end

--- Un obstacle dans la direction (dx, dy), a moins de `loin` u ? Rend sa distance, et si l'on peut passer dessus.
local function Obstacle(ply, o, dx, dy, loin, h)
    BOITE.filter = ply
    A:SetUnpacked(o.x, o.y, o.z)
    B:SetUnpacked(o.x + dx * loin, o.y + dy * loin, o.z)
    util.TraceHull(BOITE)
    if not RES.Hit or RES.StartSolid or RES.HitNormal.z >= 0.7 then return end
    local d = RES.Fraction * loin
    local place = PLAFOND - h
    if place <= 4 then return d, false end
    B:SetUnpacked(o.x, o.y, o.z + place)
    util.TraceHull(BOITE)                                   -- le plafond au-dessus d'elle
    local z = o.z + place * (RES.Hit and RES.Fraction or 1)
    A:SetUnpacked(o.x, o.y, z)
    B:SetUnpacked(o.x + dx * loin, o.y + dy * loin, z)
    util.TraceHull(BOITE)
    return d, not RES.StartSolid and (not RES.Hit or RES.Fraction * loin > d + 24)
end

local function Arreter(mv)
    mv:SetForwardSpeed(0) mv:SetSideSpeed(0) mv:SetUpSpeed(0)
end

--- Le vol. `t` : secondes depuis la fin de la dissolution.
local function Voler(ply, mv, v, t)
    local vel, o = mv:GetVelocity(), mv:GetOrigin()
    if ply:IsOnGround() then ply:SetGroundEntity(NULL) end
    if ply:GetGravity() >= N.POIDS_MIN or ply:GetGravity() == 0 then ply:SetGravity(N.SANS_POIDS) end
    local f = mv:GetAngles():Forward()
    local vit = Bloque(ply) and 0 or v.vitesse * Ralenti(ply)
    if mv:KeyDown(IN_BACK) then vit = vit * RECUL end
    local x, y, z = f.x * vit, f.y * vit, f.z * vit
    local h = Hauteur(ply, o)
    -- jamais a plus de PLAFOND du sol, jamais collee a lui
    z = math.Clamp(math.min(z, (PLAFOND - h) * 3), -CHUTE, CHUTE)
    if h < GARDE then z = math.max(z, (GARDE - h) * 6) end
    if t < ENVOL_T and vit > 0 then z = math.max(z, math.min(ENVOL_V, (PLAFOND - h) * 3)) end
    local l = math.sqrt(x * x + y * y)
    if l > 40 then
        local dist, passe = Obstacle(ply, o, x / l, y / l, l * 0.45 + 40, h)
        if dist and passe then
            z = math.max(z, MONTEE)
            local k = math.Clamp(dist / 130, 0.12, 1)       -- tout pres : elle se cabre d'abord, elle avance ensuite
            x, y = x * k, y * k
        end
    end
    local k = math.min(FrameTime() * ACCEL, 1)
    vel.x, vel.y = vel.x + (x - vel.x) * k, vel.y + (y - vel.y) * k
    vel.z = vel.z + (z - vel.z) * math.min(FrameTime() * (z > vel.z and 12 or ACCEL), 1)
    mv:SetVelocity(vel)
    Arreter(mv)
    mv:SetMaxClientSpeed(math.max(v.vitesse, vel:Length()))
end

--- Dissolution et retour : elle ne se deplace plus d'elle-meme, l'elan s'eteint, elle descend sans tomber.
local function Freiner(ply, mv, force)
    if ply:GetGravity() < N.POIDS_MIN then ply:SetGravity(1) end
    local vel = mv:GetVelocity()
    local k = 1 - math.min(FrameTime() * force, 1)
    vel.x, vel.y = vel.x * k, vel.y * k
    if vel.z < -CHUTE then vel.z = -CHUTE end
    mv:SetVelocity(vel)
    Arreter(mv)
end

hook.Add("SetupMove", "ArkNuee_Vol", function(ply, mv)
    local v = vols[ply]
    if not v then return end
    local now = CurTime()
    if CLIENT and now > v.fin + 4 then                      -- fin jamais recue
        if ply:GetGravity() < N.POIDS_MIN then ply:SetGravity(1) end
        vols[ply] = nil
        return
    end
    if v.r0 > 0 then
        if now < v.r1 then Freiner(ply, mv, 4) end
        return
    end
    local t = now - v.t0 - N.T_DISSOLUTION
    if t < 0 then Freiner(ply, mv, 9) else Voler(ply, mv, v, t) end
end)

-- Sauter et s'accroupir ne servent a rien en nuee (sinon : double saut, corps qui change de taille). Utiliser et le clic
-- droit la font revenir : le client les laisse partir, c'est le serveur qui les lit et les retire.
hook.Add("StartCommand", "ArkNuee_Touches", function(ply, cmd)
    local v = vols[ply]
    if not v then return end
    if SERVER then
        local appui = cmd:KeyDown(IN_USE) or cmd:KeyDown(IN_ATTACK2)
        if not appui then
            v.libre = true
        elseif v.libre and v.r0 == 0 and CurTime() >= v.t0 + N.T_DISSOLUTION then
            N.Rentrer(ply)
        end
        cmd:RemoveKey(IN_USE)
        cmd:RemoveKey(IN_ATTACK2)
    end
    cmd:RemoveKey(IN_ATTACK)
    cmd:RemoveKey(IN_RELOAD)
    cmd:RemoveKey(IN_JUMP)
    cmd:RemoveKey(IN_DUCK)
end)

hook.Add("Ark_DeplacementRefuse", "ArkNuee", function(ply, quoi) if quoi ~= "nuee" and vols[ply] then return true end end)

if CLIENT then
    net.Receive(N.NET, function()
        local lp = LocalPlayer()
        if not net.ReadBool() then
            vols[lp] = nil
            if IsValid(lp) and lp:GetGravity() < N.POIDS_MIN then lp:SetGravity(1) end
            return
        end
        vols[lp] = { t0 = net.ReadFloat(), fin = net.ReadFloat(), vitesse = net.ReadFloat(), r0 = net.ReadFloat(), r1 = net.ReadFloat() }
    end)
    include("subjutsu/cl_nuee_papillon.lua")
    include("subjutsu/cl_nuee_scene.lua")
    return
end
AddCSLuaFile()
AddCSLuaFile("subjutsu/cl_nuee_papillon.lua")
AddCSLuaFile("subjutsu/cl_nuee_scene.lua")
-- la logique de jeu reste au serveur : jamais envoyee aux joueurs
include("ark_sv_blocs/autorun/sub_nuee_papillon.lua")(N, JID, Num)


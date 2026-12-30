-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/autorun/sh_komyoton_vol.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- ───────────────────────────────────────────────────────────────

-- KOMYOTON : LE VOL (Envol, Phénix), calculé des deux côtés.
--
-- Le mouvement est écrit dans SetupMove, exécuté par le serveur ET par la
-- prédiction du client qui vole : pas d'à-coup, pas de retour en arrière. Le
-- serveur tient ARK_KOMYO_VOL[ply] (komyoton_kit.lua) ; le client du lanceur en
-- reçoit une copie par l'opération VOL (paramètres du niveau, début, fin).
--
-- PRÉDICTION ET ACTIONS PONCTUELLES. Un battement ou une plongée part sur un
-- appui. La prédiction du client rejoue les commandes pas encore confirmées : le
-- choix fait à la première exécution d'une commande est donc mémorisé par son
-- numéro (v.cmds) et rejoué tel quel, sans redécompter une charge.
--
-- Envol (genre 1) : un grand bond, puis le plané qui SUIT LE REGARD jusqu'à
--   l'atterrissage (on choisit où retomber) : regarder vers le bas = descendre plus
--   vite, reculer = freiner, gauche / droite = se décaler ; saut en l'air = battement
--   (charges), accroupi en l'air = plongée ; au sol après un vol, la retombée.
-- Phénix (genre 2) : conduite du dragon d'encre (Inkuton). Il avance TOUT SEUL vers
--   où l'on regarde, saut / accroupi = monter / descendre, reculer = ralentir. Il
--   décolle franchement au lancement et ne frotte jamais le sol (garde de hauteur).
--   Comme le dragon : MOVETYPE_WALK + gravité 0 posés par le serveur (le FLY accrochait
--   le terrain). Clic = piqué vers le sol devant : l'explosion part au premier
--   contact (sol ou mur). Descente = marche, chute freinée.

AddCSLuaFile()

ARK_KOMYO_VOL = ARK_KOMYO_VOL or {}
local VOL = ARK_KOMYO_VOL

local PLONGEE = 1500        -- vitesse de la plongée des ailes (u/s)
local CHUTE_REGARD = 900    -- ailes : regarder droit vers le bas ajoute cette vitesse de chute
local FREIN_PLANE = 0.35    -- ailes : reculer garde cette part de la vitesse de plané
local DECALE_PLANE = 0.6    -- ailes : gauche / droite décale le plané
local CHUTE_DESCENTE = 420  -- chute max quand le phénix se pose
local ACCEL_PHENIX = 6      -- approche de la vitesse voulue, par seconde (virages souples)
local MONTEE_PHENIX = 0.6   -- saut / accroupi : part de la vitesse donnée à la montée / descente
local RALENTI_PHENIX = 0.45 -- reculer : vitesse gardée
local DECOLLAGE_T = 0.5     -- au lancement, il monte franchement pendant ce temps (s)
local DECOLLAGE_V = 0.75    -- ... à cette part de sa vitesse
local GARDE_SOL = 90        -- en dessous de cette hauteur, il remonte : jamais collé au sol
local REMONTEE_SOL = 320    -- vitesse de remontée près du sol (u/s)
local GARDE_CLIC = 0.4      -- délai minimal avant qu'un relâchement du clic arme le piqué

-- étourdi, enraciné : le vol ne répond plus aux touches (même état lu des deux côtés)
local NW_BLOQUE
local function Bloque(ply)
    if ply:GetNWBool("IsStunned", false) then return true end
    if SERVER then local b = ply._CC_Blocks return b ~= nil and b.move == true end
    if not NW_BLOQUE then
        NW_BLOQUE = {}
        for t, def in pairs(ARK_CC and ARK_CC.Types or {}) do
            for _, x in ipairs(def.blocks or {}) do
                if x == "move" then NW_BLOQUE[#NW_BLOQUE + 1] = "ARK_CC_" .. t break end
            end
        end
    end
    for i = 1, #NW_BLOQUE do if ply:GetNWBool(NW_BLOQUE[i], false) then return true end end
    return false
end
-- ralenti de contrôle : même formule que ARK_CC_EnforceMovement
local function RalentiCC(ply)
    if not ply:GetNWBool("ARK_CC_slow", false) or (ARK_IsCCImmune and ARK_IsCCImmune(ply)) then return 1 end
    local r = SERVER and (ply.Ark_EquipSlowResistPct or 0) or ply:GetNWFloat("Ark_EquipSlowResistPct", 0)
    return 1 - 0.4 * (1 - math.Clamp(r, 0, 90) / 100)
end

local vise = Vector()
local function Horizontal(f, out)
    out.x, out.y, out.z = f.x, f.y, 0
    local l = math.sqrt(out.x * out.x + out.y * out.y)
    if l < 1e-3 then out.x, out.y, l = 1, 0, 1 end
    out.x, out.y = out.x / l, out.y / l
    return out
end

-- cible du piqué : le sol au bout du regard ; un regard à l'horizon pique à 45°
function ARK_KOMYO_VOL_CIBLE(ply, dir)
    local d = dir or ply:GetAimVector()
    if d.z > -0.3 then
        Horizontal(d, vise)
        d = Vector(vise.x, vise.y, -1)
        d:Normalize()
    end
    local oeil = ply:EyePos()
    local tr = util.TraceLine({ start = oeil, endpos = oeil + d * 5000, mask = MASK_PLAYERSOLID_BRUSHONLY, filter = ply })
    return tr.HitPos + tr.HitNormal * 20
end

-- action d'une commande : calculée une fois, rejouée ensuite. La mémoire ne sert qu'à la
-- prédiction du client, qui rejoue ses commandes ; le serveur les joue une seule fois, et le
-- numéro vient du client : il n'a rien à y relire.
local function Action(v, cmd, calcul)
    local n = cmd:CommandNumber()
    if SERVER or n == 0 then return calcul() end
    local a = v.cmds[n]
    if a == nil then
        a = calcul()
        v.cmds[n] = a
        if n % 64 == 0 then
            for k in pairs(v.cmds) do if k < n - 256 then v.cmds[k] = nil end end
        end
    end
    return a
end

local h = Vector()
local function Ailes(ply, mv, cmd, v)
    if ply:IsOnGround() then
        if SERVER then
            v.enAir = nil
            if v.decolle then v.decolle = false ARK_KOMYO_KIT.Retombee(ply) end
        end
        return
    end
    if SERVER and not v.decolle then
        v.enAir = v.enAir or CurTime()
        if CurTime() - v.enAir > 0.15 then v.decolle = true end
    end
    local bloque = Bloque(ply)
    local act = Action(v, cmd, function()
        if bloque then return 0 end
        if mv:KeyPressed(IN_JUMP) and v.charges > 0 and CurTime() - (v.dernier or 0) > 0.2 then
            v.charges = v.charges - 1
            v.dernier = CurTime()
            if SERVER then ARK_KOMYO_KIT.Battement(ply) end
            return 1
        end
        if mv:KeyPressed(IN_DUCK) and not v.plonge then
            v.plonge = true
            return 2
        end
        return 0
    end)
    local vel = mv:GetVelocity()
    local f = mv:GetAngles():Forward()
    Horizontal(f, h)
    if act == 1 then
        -- battement : relance vers le haut et vers où l'on regarde
        vel.x = vel.x * 0.5 + h.x * v.force * 0.7
        vel.y = vel.y * 0.5 + h.y * v.force * 0.7
        vel.z = math.max(vel.z, 0) + v.force
    elseif act == 2 then
        -- plongée : on fond vers le sol visé (au moins à 50° sous l'horizon)
        local dx, dy, dz = f.x, f.y, f.z
        if dz > -0.77 then dx, dy, dz = h.x * 0.64, h.y * 0.64, -0.77 end
        vel.x, vel.y, vel.z = dx * PLONGEE, dy * PLONGEE, dz * PLONGEE
    end
    if not v.plonge then
        -- chute freinée ; regarder vers le bas fait descendre plus vite : on vise son
        -- point de chute du regard
        local chute = v.chute + math.max(0, -f.z) * CHUTE_REGARD
        if vel.z < -chute then vel.z = -chute end
        -- le plané suit le regard, sans tenir avancer ; l'élan du bond s'use doucement
        if v.plane > 0 then
            local frein = mv:KeyDown(IN_BACK)
            local cible = frein and v.plane * FREIN_PLANE or v.plane
            if not frein then
                local hs = math.sqrt(vel.x * vel.x + vel.y * vel.y)
                cible = math.max(cible, hs * 0.995)
            end
            local r = mv:GetAngles():Right()
            local dx, dy = h.x, h.y
            if mv:KeyDown(IN_MOVERIGHT) then dx, dy = dx + r.x * DECALE_PLANE, dy + r.y * DECALE_PLANE end
            if mv:KeyDown(IN_MOVELEFT) then dx, dy = dx - r.x * DECALE_PLANE, dy - r.y * DECALE_PLANE end
            local l = math.sqrt(dx * dx + dy * dy)
            if l > 1e-3 then dx, dy = dx / l, dy / l end
            local k = math.min(FrameTime() * 2.5, 1)
            vel.x = vel.x + (dx * cible - vel.x) * k
            vel.y = vel.y + (dy * cible - vel.y) * k
        end
    end
    mv:SetVelocity(vel)
end

local voulu = Vector()
local UP_VOL = Vector(0, 0, 1)
local PIQUE_MIN, PIQUE_MAX = Vector(-14, -14, 0), Vector(14, 14, 60)
local function Phenix(ply, mv, cmd, v)
    local vel = mv:GetVelocity()
    -- accroupi = descendre ; le moteur accroupit aussi en MOVETYPE_FLY et remonte alors
    -- l'origine de 36 u en l'air : l'oiseau et la caméra sautaient
    local bas = mv:KeyDown(IN_DUCK)
    if bas and not v.descente then mv:SetButtons(bit.band(mv:GetButtons(), bit.bnot(IN_DUCK))) end
    -- en vol il ne touche jamais le sol. PAS pendant le piqué : effacer le sol à chaque
    -- tick empêchait le test « touche le sol → explosion » de jamais le voir.
    if not v.descente and not v.pique and ply:IsOnGround() then ply:SetGroundEntity(NULL) end
    if v.descente then
        -- il se pose : marche normale, chute freinée, l'élan horizontal s'éteint
        if vel.z < -CHUTE_DESCENTE then vel.z = -CHUTE_DESCENTE end
        local k = math.min(FrameTime() * 1.5, 1)
        vel.x, vel.y = vel.x * (1 - k), vel.y * (1 - k)
        mv:SetVelocity(vel)
        return
    end
    if v.pique then
        local o = mv:GetOrigin()
        local dx, dy, dz = v.pique.x - o.x, v.pique.y - o.y, v.pique.z - o.z
        local dist = math.sqrt(dx * dx + dy * dy + dz * dz)
        -- arrivé, au contact du sol ou d'un mur, ou arrêté net par le décor : l'explosion
        if SERVER then
            local devant = vel:GetNormalized() * math.max(60, vel:Length() * FrameTime() * 2)
            local tr = util.TraceHull({ start = o, endpos = o + devant, mins = PIQUE_MIN, maxs = PIQUE_MAX, mask = MASK_PLAYERSOLID_BRUSHONLY, filter = ply })
            if dist < 70 or ply:IsOnGround() or (tr.Hit and CurTime() - v.piqueT > 0.05)
               or (CurTime() - v.piqueT > 0.15 and vel:LengthSqr() < 62500) then
                ARK_KOMYO_KIT.Impact(ply)
                return
            end
        end
        if dist > 1 then
            local s = v.vpique / dist
            vel.x, vel.y, vel.z = dx * s, dy * s, dz * s
        end
        mv:SetVelocity(vel)
        mv:SetForwardSpeed(0) mv:SetSideSpeed(0) mv:SetUpSpeed(0)
        mv:SetMaxClientSpeed(v.vpique)
        return
    end
    -- vol : il file tout seul vers où l'on regarde (conduite du dragon d'encre)
    local ang = mv:GetAngles()
    local fwd = ang:Forward()
    -- étourdi ou enraciné : il freine et reste suspendu ; ralenti de contrôle : il vole moins vite
    local bloque = Bloque(ply)
    local vmax = bloque and 0 or v.vitesse * RalentiCC(ply)
    local vit = vmax
    if mv:KeyDown(IN_BACK) then vit = vit * RALENTI_PHENIX end
    voulu.x, voulu.y, voulu.z = fwd.x * vit, fwd.y * vit, fwd.z * vit
    if not bloque and mv:KeyDown(IN_JUMP) then voulu.z = voulu.z + vmax * MONTEE_PHENIX end
    if not bloque and bas then voulu.z = voulu.z - vmax * MONTEE_PHENIX end
    -- décollage franc au lancement, même posé au sol
    if CurTime() - (v.debut or 0) < DECOLLAGE_T then
        voulu.z = math.max(voulu.z, v.vitesse * DECOLLAGE_V)
    end
    -- garde de hauteur : près du sol il remonte, il ne s'y colle jamais
    local o = mv:GetOrigin()
    local tr = util.TraceLine({ start = o + UP_VOL * 4, endpos = o - UP_VOL * GARDE_SOL, mask = MASK_PLAYERSOLID_BRUSHONLY, filter = ply })
    if tr.Hit then voulu.z = math.max(voulu.z, REMONTEE_SOL) end
    local t = math.min(FrameTime() * ACCEL_PHENIX, 1)
    vel.x = vel.x + (voulu.x - vel.x) * t
    vel.y = vel.y + (voulu.y - vel.y) * t
    vel.z = vel.z + (voulu.z - vel.z) * t
    if tr.Hit and vel.z < REMONTEE_SOL * 0.5 then vel.z = REMONTEE_SOL * 0.5 end
    mv:SetVelocity(vel)
    mv:SetForwardSpeed(0) mv:SetSideSpeed(0) mv:SetUpSpeed(0)
    mv:SetMaxClientSpeed(math.max(v.vitesse, vel:Length()))
end

hook.Add("SetupMove", "ARK_Komyoton_Vol", function(ply, mv, cmd)
    local v = VOL[ply]
    if not v then return end
    if CLIENT and CurTime() > v.fin + (v.genre == 2 and 12 or 1) then VOL[ply] = nil return end   -- TTL : fin jamais reçue
    if v.genre == 1 then Ailes(ply, mv, cmd, v) else Phenix(ply, mv, cmd, v) end
end)

-- En phénix, le clic gauche ne frappe pas : il pique. Côté client, StartCommand modifie la
-- commande AVANT son envoi : retirer IN_ATTACK ici effaçait le clic pour le serveur. Le client
-- le fait donc voyager dans IN_BULLRUSH (inutilisé) ; le serveur décide et renvoie le piqué
-- par l'op VOL. Un clic tenu depuis la naissance ne pique pas : il faut un nouvel appui.
hook.Add("StartCommand", "ARK_Komyoton_Vol_Clic", function(ply, cmd)
    local v = VOL[ply]
    if not v or v.genre ~= 2 then return end
    if CLIENT then
        if cmd:KeyDown(IN_ATTACK) then
            cmd:RemoveKey(IN_ATTACK)
            cmd:AddKey(IN_BULLRUSH)
        end
        return
    end
    if not (cmd:KeyDown(IN_ATTACK) or cmd:KeyDown(IN_BULLRUSH)) then
        if CurTime() - (v.debut or 0) >= GARDE_CLIC then v.clicLibre = true end
        return
    end
    cmd:RemoveKey(IN_ATTACK)
    cmd:RemoveKey(IN_BULLRUSH)
    if not v.clicLibre or v.pique or v.descente then return end
    ARK_KOMYO_KIT.Piquer(ply, ARK_KOMYO_VOL_CIBLE(ply, cmd:GetViewAngles():Forward()))
end)

-- le même clic, vu à l'appui (comme le dragon d'encre) : un autre système qui avale
-- IN_ATTACK dans son StartCommand ne bloque plus le piqué
if SERVER then
    hook.Add("KeyPress", "ARK_Komyoton_Vol_Pique", function(ply, key)
        if key ~= IN_ATTACK then return end
        local v = VOL[ply]
        if not v or v.genre ~= 2 or v.pique or v.descente or CurTime() - (v.debut or 0) < GARDE_CLIC then return end
        ARK_KOMYO_KIT.Piquer(ply, ARK_KOMYO_VOL_CIBLE(ply))
    end)
end

if SERVER then return end

-- ── copie locale (client du lanceur) ────────────────────────────────────────
local FX = ARK_KOMYO_FX
if not (FX and FX.Recepteurs and FX.OP) then return end

FX.Recepteurs[FX.OP.VOL] = function()
    local lp = LocalPlayer()
    local genre = net.ReadUInt(2)
    if genre == 0 then
        if VOL[lp] and VOL[lp].genre == 2 then lp:SetGravity(1) end
        VOL[lp] = nil
        return
    end
    local fin = net.ReadFloat()
    if genre == 1 then
        VOL[lp] = { genre = 1, fin = fin, chute = net.ReadFloat(), force = net.ReadFloat(), charges = net.ReadUInt(4),
            plane = net.ReadFloat(), cmds = {} }
        return
    end
    local vitesse, vpique = net.ReadFloat(), net.ReadFloat()
    local descente = net.ReadBool()
    local pique = net.ReadBool() and net.ReadVector() or nil
    local v = VOL[lp]
    if not v or v.genre ~= 2 then
        v = { genre = 2, debut = CurTime(), cmds = {} }
        VOL[lp] = v
    end
    v.fin, v.vitesse, v.vpique, v.descente = fin, vitesse, vpique, descente
    -- même gravité que le serveur (0 en vol, rendue à la descente) : prédiction identique
    lp:SetGravity(descente and 1 or 0)
    if pique then
        if not v.pique then v.piqueT = CurTime() end
        v.pique = pique
    end
end


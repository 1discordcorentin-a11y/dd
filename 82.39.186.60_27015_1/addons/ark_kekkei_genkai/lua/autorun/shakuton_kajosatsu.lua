-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/autorun/shakuton_kajosatsu.lua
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

-- SHAKUTON : KAJŌSATSU (shakuton_4, rang A) — refonte du 28/11/2026.
--
-- L'ancienne technique (« Orbes incandescentes ») figeait le lanceur 4 s en l'air avant de lâcher une orbe lente :
-- les joueurs la disaient injouable et inutilisable en combo. Celle-ci reprend la technique de Pakura :
--   ÉLAN    0,2 s : trois sphères de chaleur jaillissent des mains et tournent autour du lanceur ;
--   RUÉE    le lanceur fonce vers sa visée, enveloppé des sphères (léger guidage vers une cible devant lui) ;
--   PRISE   au contact, les sphères quittent le lanceur et s'emparent de la cible : étourdie, elle se dessèche
--           (vapeur, dégâts par tic, marques de sécheresse) ; le lanceur, lui, est LIBRE et peut enchaîner ;
--   EXPLOSION les sphères se referment sur elle : grosse explosion de chaleur, dégâts de zone, marques au maximum.
--   RATÉ    personne au bout de la ruée : petite explosion devant le lanceur, la moitié de la recharge est rendue.
-- Mode Shakuton actif au lancement : cinq sphères au lieu de trois et une explosion plus forte.
-- Les chiffres sont au panel (clés kajo_*) ; le rendu est dans autorun/client/cl_shakuton_kajosatsu.lua.
AddCSLuaFile()   -- autorun/client/cl_shakuton_kajosatsu.lua part seul vers les clients (dossier autorun/client)

ARK_SHAKU_KAJO = ARK_SHAKU_KAJO or {}
local K = ARK_SHAKU_KAJO
K.JID = "shakuton_4"
K.NET = "ArkShakuKajo"
-- phases envoyées aux clients
K.ELAN, K.RUEE, K.PRISE, K.EXPLOSION, K.RATE, K.FIN = 1, 2, 3, 4, 5, 6

-- ── la ruée (partagée : le client du lanceur prédit son propre déplacement) ──────────────────────────────────
-- NW2 du lanceur : ArkKajo_Fin (fin de la ruée), ArkKajo_Dir (direction au sol), ArkKajo_V (vitesse ; 0 = arrêt net)
hook.Add("SetupMove", "ArkShakuKajo_Ruee", function(ply, mv)
    local fin = ply:GetNW2Float("ArkKajo_Fin", 0)
    if fin <= 0 or CurTime() > fin then return end
    local v = ply:GetNW2Float("ArkKajo_V", 0)
    local vel = mv:GetVelocity()
    if v > 0 then
        local dir = ply:GetNW2Vector("ArkKajo_Dir", vector_origin)
        vel.x, vel.y = dir.x * v, dir.y * v
    else
        vel.x, vel.y = vel.x * 0.1, vel.y * 0.1
    end
    mv:SetVelocity(vel)
end)

if CLIENT then return end

util.AddNetworkString(K.NET)

local KG = "Shakuton"
local ANIM_RUEE = "kb_mha3_co041_dashloop.015"
local ANIM_PRISE = "arkaia_m_ni_sht_ninjutsu_flamecontrol"   -- la main tendue tient les spheres (comme Pakura)
local SONS_ELAN = {
    "ark_sound/shakuton/katon_bouledefeu_1.wav", "ark_sound/shakuton/katon_bouledefeu_2.wav",
    "ark_sound/shakuton/katon_bouledefeu_3.wav", "ark_sound/shakuton/katon_bouledefeu_4.wav",
}
local SONS_RUEE = {
    "ark_sound/shakuton/shakuton_launch_1.wav", "ark_sound/shakuton/shakuton_launch_2.wav",
    "ark_sound/shakuton/shakuton_launch_3.wav", "ark_sound/shakuton/shakuton_launch_4.wav",
}
local SONS_EXPLOSION = {
    "ark_sound/shakuton/shakuton_explode_1.wav", "ark_sound/shakuton/shakuton_explode_2.wav",
    "ark_sound/shakuton/shakuton_explode_3.wav", "ark_sound/shakuton/shakuton_explode_4.wav",
}
local SON_PRISE = "ark_sound/shakuton/shakuton_taijutsu.wav"
local SON_VAPEUR = "ark_sound/shakuton/shakuton_steam.wav"
local SON_GRONDEMENT = "ambient/explosions/explode_4.wav"

hook.Add("InitPostEntity", "ArkShakuKajo_Precache", function()
    for _, t in ipairs({ SONS_ELAN, SONS_RUEE, SONS_EXPLOSION, { SON_PRISE, SON_VAPEUR, SON_GRONDEMENT } }) do
        for _, s in ipairs(t) do util.PrecacheSound(s) end
    end
end)

local function Num(v, d)
    v = tonumber(v)
    if v == nil then return d end
    return v
end

local function Son(pos, liste, niveau, pitch)
    local s = istable(liste) and liste[math.random(#liste)] or liste
    sound.Play(s, pos, niveau or 110, pitch or 100, 1)
end

function K.Config(ply)
    local lvl = (ARK_GetJutsuLevel and ARK_GetJutsuLevel(ply, K.JID)) or 1
    if ARK_KG_SV and ARK_KG_SV.UpdateConfig then ARK_KG_SV.UpdateConfig() end
    local cfg = ARK_KG_SV and ARK_KG_SV.GetJutsuConfig and ARK_KG_SV.GetJutsuConfig(KG, K.JID, lvl)
    return cfg, lvl
end

--- une cible possible : joueur ou mannequin, vivant, hors mode staff, pas le lanceur
local function EstCible(e, ply)
    if not IsValid(e) or e == ply then return false end
    if not (ARK_EstCibleCombat and ARK_EstCibleCombat(e)) then return false end
    if e.Alive and not e:Alive() then return false end
    if ARK_EstModeStaff and ARK_EstModeStaff(e) then return false end
    -- ni coequipier, ni esprit du meme lien, ni joueur interdit : pas de prise, pas d'etourdissement, pas de recul
    if ARK_AlliesProteges and ARK_AlliesProteges(ply, e) then return false end
    return true
end

local function Degager(a, b)
    return not util.TraceLine({ start = a, endpos = b, mask = MASK_SOLID_BRUSHONLY }).Hit
end

local function Envoyer(phase, ply, ecrire)
    net.Start(K.NET)
        net.WriteUInt(phase, 3)
        net.WriteEntity(ply)
        if ecrire then ecrire() end
    net.Broadcast()
end

K.actifs = K.actifs or {}

-- ── fins ──────────────────────────────────────────────────────────────────────────────────────────────────────
--- fin de la ruee ; `geste` : coupe aussi l'animation de course (jamais pendant l'etreinte, ou le lanceur enchaine)
local function LibererLanceur(ply, geste)
    if not IsValid(ply) then return end
    ply:SetNW2Float("ArkKajo_Fin", 0)
    ply:SetNW2Float("ArkKajo_V", 0)
    ply.Ark_CombatFrozen = false
    if geste and ARK_ANIM and ARK_ANIM.Stop then ARK_ANIM:Stop(ply) end
end

local function CouperSon(A)
    if A.son then A.son:Stop() A.son = nil end
end

--- annule sans explosion (lanceur mort, parti, interrompu ; cible perdue)
function K.Finir(ply, raison)
    local A = K.actifs[ply]
    if not A then return end
    K.actifs[ply] = nil
    CouperSon(A)
    LibererLanceur(ply, A.phase ~= "prise" and IsValid(ply) and ply:Alive())
    if IsValid(A.cible) and ARK_CC and ARK_CC.Remove then ARK_CC.Remove(A.cible, "stun", K.JID) end
    if ARK_StopDuration and IsValid(ply) then ARK_StopDuration(ply, K.JID) end
    Envoyer(K.FIN, ply)
end

--- une explosion de chaleur : la cible (degats pleins) et tous ceux autour (part de zone), un mur protege
local function Fournaise(ply, centre, R, dmg, cible, part, marquesCible, marquesZone, recul)
    local opts = { jutsu_id = K.JID }
    if IsValid(cible) then
        if CombatDamage and CombatDamage.ApplyJutsu then CombatDamage:ApplyJutsu(ply, cible, dmg, nil, opts) end
        if Ark_ShakutonAddSeche then Ark_ShakutonAddSeche(cible, marquesCible, ply) end
    end
    local n = 0
    for _, e in ipairs(ents.FindInSphere(centre, R + 60)) do
        if e ~= cible and EstCible(e, ply) then
            local c = e:WorldSpaceCenter()
            if c:DistToSqr(centre) <= R * R and Degager(centre, c) then
                if CombatDamage and CombatDamage.ApplyJutsu then CombatDamage:ApplyJutsu(ply, e, dmg * part, nil, opts) end
                if Ark_ShakutonAddSeche then Ark_ShakutonAddSeche(e, marquesZone, ply) end
                if recul > 0 and e:IsPlayer() then
                    local d = c - centre
                    d.z = 0
                    if d:LengthSqr() < 1 then d = Vector(1, 0, 0) end
                    d:Normalize()
                    e:SetVelocity(d * recul + Vector(0, 0, recul * 0.45))
                end
                n = n + 1
            end
        end
    end
    return n
end

function K.Exploser(ply, A)
    K.actifs[ply] = nil
    CouperSon(A)
    local cfg, c = A.cfg, A.cible
    local centre = c:WorldSpaceCenter()
    local R = Num(cfg.kajo_explosion_rayon, 340)
    local dmg = Num(cfg.kajo_explosion_degats, 420)
    if A.mode then dmg = dmg * (1 + Num(cfg.kajo_bonus_mode, 0.25)) end
    local n = Fournaise(ply, centre, R, dmg, c, Num(cfg.kajo_zone_part, 0.5), Num(cfg.kajo_marques_cible, 20),
        Num(cfg.kajo_marques_zone, 6), 420)
    util.ScreenShake(centre, 12, 30, 1.1, R * 3.5)
    Son(centre, SONS_EXPLOSION, 140, math.random(92, 102))
    Son(centre, SON_GRONDEMENT, 120, 88)
    Envoyer(K.EXPLOSION, ply, function()
        net.WriteEntity(c)
        net.WriteVector(centre)
        net.WriteFloat(R)
        net.WriteBool(A.mode)
    end)
    if IsValid(ply) then ply.Ark_CombatFrozen = false end
    return n
end

function K.Rater(ply, A, centre)
    K.actifs[ply] = nil
    LibererLanceur(ply, true)
    local cfg = A.cfg
    local pos = centre + A.dir * 70
    local R = Num(cfg.kajo_rate_rayon, 220)
    local dmg = Num(cfg.kajo_explosion_degats, 420) * Num(cfg.kajo_rate_part, 0.3)
    Fournaise(ply, pos, R, dmg, nil, 1, 0, 4, 250)
    -- un rate ne coute qu'une part de la recharge : on raccourcit celle qui court (reductions deja comptees) ; aucune
    -- si elle n'a pas ete posee (chance de reset, technique copiee au Sharingan)
    local cds = ARK_COMBAT_Cooldowns and ARK_COMBAT_Cooldowns[ply]
    local now = CurTime()
    local exp = cds and cds[K.JID]
    if exp and exp > now then
        local reste = (exp - now) * math.Clamp(Num(cfg.kajo_rate_recharge, 0.5), 0, 1)
        cds[K.JID] = now + reste
        net.Start("ArkCombat_UpdateCooldowns")
            net.WriteUInt(1, 8)
            net.WriteString(K.JID)
            net.WriteFloat(reste)
        net.Send(ply)
    end
    Son(pos, SONS_EXPLOSION, 120, math.random(112, 122))
    Envoyer(K.RATE, ply, function()
        net.WriteVector(pos)
        net.WriteFloat(R)
    end)
end

-- ── la prise ──────────────────────────────────────────────────────────────────────────────────────────────────
function K.Prendre(ply, A, cible)
    local cfg = A.cfg
    local dur = Num(cfg.kajo_etreinte_duree, 1.8)
    local now = CurTime()
    A.phase, A.cible, A.tc, A.finPrise = "prise", cible, now, now + dur
    A.tic = math.max(Num(cfg.kajo_etreinte_tic, 0.4), 0.1)
    A.prochainTic = now + A.tic
    -- le lanceur s'arrete net et retrouve ses moyens : il peut enchainer pendant l'etreinte
    ply:SetNW2Float("ArkKajo_V", 0)
    ply:SetNW2Float("ArkKajo_Fin", now + 0.12)
    ply.Ark_CombatFrozen = false
    if ARK_ANIM and ARK_ANIM.Play then ARK_ANIM:Play(ply, ANIM_PRISE) end
    -- la cible : etourdie le temps de l'etreinte (refuse = immunise : les spheres brulent quand meme)
    A.etourdie = ARK_CC and ARK_CC.Add and ARK_CC.Add(cible, "stun", K.JID, dur + 0.15, ply) or false
    if Ark_ShakutonAddSeche then Ark_ShakutonAddSeche(cible, 2, ply) end
    Son(cible:WorldSpaceCenter(), SON_PRISE, 105, 92)
    A.son = CreateSound(cible, SON_VAPEUR)
    if A.son then A.son:PlayEx(0.85, 108) end
    if ARK_StartDuration then ARK_StartDuration(ply, K.JID, "Kajōsatsu", dur, { 255, 140, 45 }) end
    Envoyer(K.PRISE, ply, function()
        net.WriteEntity(cible)
        net.WriteFloat(dur)
    end)
end

--- la cible la plus proche touchee par le corps du lanceur entre sa position precedente et l'actuelle
local function Contact(ply, A, a, b)
    local rayon = Num(A.cfg.kajo_ruee_rayon, 100)
    local ab = b - a
    local L2 = ab:LengthSqr()
    local best, bestD
    for _, e in ipairs(ARK_CiblesCombat and ARK_CiblesCombat() or player.GetAll()) do
        if EstCible(e, ply) then
            local c = e:WorldSpaceCenter()
            local s = L2 > 1 and math.Clamp((c - a):Dot(ab) / L2, 0, 1) or 1
            local p = a + ab * s
            local dx, dy, dz = c.x - p.x, c.y - p.y, c.z - p.z
            local d2 = dx * dx + dy * dy
            if d2 <= rayon * rayon and math.abs(dz) <= 110 and (not bestD or d2 < bestD) and Degager(p, c) then
                best, bestD = e, d2
            end
        end
    end
    return best
end

--- leger guidage : la ruee s'incline vers une cible visible dans un cone devant elle
local CONE = math.cos(math.rad(24))
local function Guider(ply, A, c, dt)
    local reste = math.max(A.fin - CurTime(), 0) * A.v + 160
    local best, bestDot
    for _, e in ipairs(ARK_CiblesCombat and ARK_CiblesCombat() or player.GetAll()) do
        if EstCible(e, ply) then
            local d = e:WorldSpaceCenter() - c
            d.z = 0
            local L = d:Length()
            if L > 1 and L <= reste then
                local dot = (d / L):Dot(A.dir)
                if dot >= CONE and (not bestDot or dot > bestDot) and Degager(c, e:WorldSpaceCenter()) then
                    best, bestDot = d / L, dot
                end
            end
        end
    end
    if not best then return end
    local ang = math.acos(math.Clamp(bestDot, -1, 1))
    if ang < 0.001 then return end
    local pas = math.min(1, math.rad(140) * dt / ang)
    A.dir = A.dir + (best - A.dir) * pas
    A.dir.z = 0
    A.dir:Normalize()
    ply:SetNW2Vector("ArkKajo_Dir", A.dir)
end

local function Partir(ply, A)
    if (ARK_MudrasCoupees and ARK_MudrasCoupees(ply)) or (ARK_CC and ARK_CC.IsBlocked and ARK_CC.IsBlocked(ply, "dash")) then
        K.Finir(ply, "interrompu")
        return
    end
    local cfg = A.cfg
    local dir = ply:GetAimVector()
    dir.z = 0
    if dir:LengthSqr() < 0.01 then dir = ply:GetForward() dir.z = 0 end
    dir:Normalize()
    local v = math.max(Num(cfg.kajo_ruee_vitesse, 2600), 200)
    local dist = math.max(Num(cfg.kajo_ruee_distance, 950), 100)
    local now = CurTime()
    A.phase, A.dir, A.v, A.t1, A.fin = "ruee", dir, v, now, now + dist / v
    A.prec = ply:WorldSpaceCenter()
    ply:SetNW2Vector("ArkKajo_Dir", dir)
    ply:SetNW2Float("ArkKajo_V", v)
    ply:SetNW2Float("ArkKajo_Fin", A.fin)
    if ply:IsOnGround() then ply:SetPos(ply:GetPos() + Vector(0, 0, 2)) end
    if ARK_ANIM and ARK_ANIM.Play then ARK_ANIM:Play(ply, ANIM_RUEE) end
    Son(ply:WorldSpaceCenter(), SONS_RUEE, 110, math.random(96, 106))
    Envoyer(K.RUEE, ply, function()
        net.WriteVector(dir)
        net.WriteFloat(A.fin - now)
    end)
end

-- ── le lancement ──────────────────────────────────────────────────────────────────────────────────────────────
function K.Lancer(ply)
    if not IsValid(ply) or not ply:Alive() then return end
    if K.actifs[ply] then return end
    local cfg, lvl = K.Config(ply)
    if not cfg then return end
    if ARK_IsOnCooldown and ARK_IsOnCooldown(ply, K.JID) then return end
    if ARK_TryConsumeChakra and not ARK_TryConsumeChakra(ply, cfg.chakra_cost) then return end
    local cd = Num(cfg.cooldown, 45)
    if ARK_SetJutsuCooldown then ARK_SetJutsuCooldown(ply, K.JID, cd) end
    local mode = (Ark_ShakutonMode3_IsActive and Ark_ShakutonMode3_IsActive(ply)) and true or false
    local now = CurTime()
    K.actifs[ply] = { phase = "elan", t0 = now, finElan = now + math.max(Num(cfg.kajo_elan, 0.22), 0.05),
        cfg = cfg, lvl = lvl, cd = cd, mode = mode }
    ply.Ark_CombatFrozen = true
    Son(ply:WorldSpaceCenter(), SONS_ELAN, 100, math.random(104, 114))
    Envoyer(K.ELAN, ply, function() net.WriteBool(mode) end)
end

hook.Add("Think", "ArkShakuKajo", function()
    if next(K.actifs) == nil then return end
    local now = CurTime()
    local dt = FrameTime()
    for ply, A in pairs(K.actifs) do
        if not IsValid(ply) then
            K.actifs[ply] = nil
            CouperSon(A)
            if IsValid(A.cible) and ARK_CC and ARK_CC.Remove then ARK_CC.Remove(A.cible, "stun", K.JID) end
        elseif not ply:Alive() then
            K.Finir(ply, "mort")
        elseif A.phase == "elan" then
            if now >= A.finElan then Partir(ply, A) end
        elseif A.phase == "ruee" then
            local c = ply:WorldSpaceCenter()
            local cible = Contact(ply, A, A.prec, c)
            if cible then
                K.Prendre(ply, A, cible)
            elseif now >= A.fin then
                K.Rater(ply, A, c)
            elseif now - A.t1 > 0.12 and (c - A.prec):Length2DSqr() < (A.v * dt * 0.15) ^ 2 then
                -- contre un mur : la ruee s'arrete la
                K.Rater(ply, A, c)
            else
                Guider(ply, A, c, dt)
                A.prec = c
            end
        elseif A.phase == "prise" then
            local c = A.cible
            if not EstCible(c, ply) then
                K.Finir(ply, "cible perdue")
            elseif now >= A.finPrise then
                K.Exploser(ply, A)
            elseif now >= A.prochainTic then
                A.prochainTic = A.prochainTic + A.tic
                if CombatDamage and CombatDamage.ApplyJutsu then
                    CombatDamage:ApplyJutsu(ply, c, Num(A.cfg.kajo_degats_tic, 30), nil, { jutsu_id = K.JID })
                end
                if Ark_ShakutonAddSeche then Ark_ShakutonAddSeche(c, 2, ply) end
            end
        end
    end
end)

--- remise a zero d'un joueur (mort, deconnexion, changement de personnage) : ses spheres et celles qui le tiennent
function K.Nettoyer(ply)
    if K.actifs[ply] then K.Finir(ply, "nettoyage") end
    for l, A in pairs(K.actifs) do
        if A.cible == ply then K.Finir(l, "cible nettoyee") end
    end
end
hook.Add("PlayerDeath", "ArkShakuKajo_Mort", function(v) K.Nettoyer(v) end)
hook.Add("PlayerDisconnected", "ArkShakuKajo_Depart", function(v) K.Nettoyer(v) end)

ARK_JUTSU_HANDLER = ARK_JUTSU_HANDLER or {}
ARK_JUTSU_HANDLER[K.JID] = function(ply) K.Lancer(ply) end


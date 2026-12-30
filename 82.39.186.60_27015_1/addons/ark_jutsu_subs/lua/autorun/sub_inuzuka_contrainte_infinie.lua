-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/sub_inuzuka_contrainte_infinie.lua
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

--[[ INUZUKA : CONTRAINTE INFINIE (sub_inuzuka_contrainte_infinie, technique personnalisée, 02/12/2026)
« Ton sang sera le remède à ma faim. » Le lanceur tombe à genoux, son corps se tord, la bête se lève et rugit.
  1. L'EVEIL (`t_eveil` s) : fige, insensible aux controles. La bete sort d'une explosion d'encre violette, rugit
     (onde, secousse, titre japonais chez le lanceur).
  2. LA FORME (`ci_duree` s) : +`ci_vitesse` de vitesse, les autres techniques sont bloquees.
     - clic gauche : GRIFFES VAMPIRIQUES (combo de 3), vol de vie sur les degats REELLEMENT infliges ; passif
       « Instinct du predateur » : `ci_vol_m1` au-dessus de `seuil_mi` de vie, `ci_vol_m1_mi` en dessous,
       `ci_vol_m1_bas` sous `seuil_bas`.
     - relancer la technique : PREDATION INFINIE (recharge `ci_bond_recharge`) : le loup se ramasse puis bondit
       (`ci_bond_portee`) vers la cible la plus proche du viseur (cone `bond_cone`), qu'il suit pendant le vol
       (`bond_suivi`, 09/12). La premiere cible touchee est plaquee au sol (prise `stuck`, hors budget d'etourdissements :
       ARK_STUN_RES.PrisesExemptes) pendant `ci_prise_duree` : impact `ci_impact_degats`, puis `ci_tics` griffures et
       morsures de `ci_tic_degats`, vol de vie `ci_vol_bond` ; au dernier coup, explosion ecarlate et la cible est
       relachee. Bond rate : aucun degat, `ci_bond_soin_rate` PV rendus.
     - maintenir E (`sortie_maintien` s) : reprendre forme humaine.
  3. `ci_anti_cc` = 1 : insensible aux controles toute la forme (les degats passent) ; 0 : pendant l'eveil et la
     predation seulement.
Logique : ce fichier ; rendu : subjutsu/cl_inuzuka_contrainte_infinie.lua. Nombres : SUB_JUTSU_TREE (panel).
]]
ARK_CONTRAINTE = ARK_CONTRAINTE or {}
local C = ARK_CONTRAINTE
local JID = "sub_inuzuka_contrainte_infinie"
C.JID = JID
C.NET = "ArkContrainteInfinie"
C.NW = "Ark_ContrainteInfinie"
C.SOURCE_PRISE = "sub_inuzuka_contrainte_prise"
C.COUCHE = "contrainte_infinie"
C.CAMERA = "contrainte_infinie"
C.EVEIL, C.GRIFFE, C.TOUCHE, C.BOND, C.PRISE, C.TIC, C.FIN_PRISE, C.RATE, C.FIN = 1, 2, 3, 4, 5, 6, 7, 8, 9
C.BITS = 4

local function Num(v, d)
    v = tonumber(v)
    if v == nil then return d end
    return v
end
C.Num = Num

--- Config du niveau (panel d'equilibrage applique) + les valeurs internes (choregraphie, sons, modele).
function C.Config(level)
    level = math.max(1, math.floor(Num(level, 1)))
    local entry = SUB_JUTSU_TREE and SUB_JUTSU_TREE[JID]
    if not entry or not entry.levels then return end
    local base = entry.levels[level] or entry.levels[#entry.levels]
    if not base then return end
    if SERVER and ARK_SUBJUTSU_SV and ARK_SUBJUTSU_SV.GetJutsuConfig then
        base = ARK_SUBJUTSU_SV.GetJutsuConfig(JID, level) or base
        local copie = ARK_SUBJUTSU_SV.Config and ARK_SUBJUTSU_SV.Config[JID]
        if copie and copie.interne then entry = copie end
    elseif ARK_EQ and ARK_EQ.ApplyToConfig then
        base = ARK_EQ.ApplyToConfig(base, JID, level)
    end
    local cfg = {}
    for k, v in pairs(base) do cfg[k] = v end
    for k, v in pairs(entry.interne or {}) do if cfg[k] == nil then cfg[k] = v end end
    return cfg
end

-- ── MOUVEMENTS (partages : la prediction du client fait le meme calcul) ─────────────────────────────────────────
-- Le loup fige (eveil, preparation du bond, prise, reception) : aucune entree de deplacement, vitesse au sol nulle.
hook.Add("SetupMove", "ArkCI_Fige", function(ply, mv)
    local fin = ply:GetNW2Float("ArkCI_Fige", 0)
    if fin <= 0 or CurTime() >= fin then return end
    mv:SetForwardSpeed(0)
    mv:SetSideSpeed(0)
    mv:SetUpSpeed(0)
    mv:SetButtons(bit.band(mv:GetButtons(), bit.bnot(bit.bor(IN_JUMP, IN_DUCK))))
    if ply:IsOnGround() and ply:GetNW2Float("ArkCI_BondT0", 0) <= 0 then
        local v = mv:GetVelocity()
        mv:SetVelocity(Vector(0, 0, math.min(v.z, 0)))
    end
end)

-- La victime plaquee : clouee la ou le loup l'a plaquee (en plus du controle `stuck`, qui ne tient pas la position).
hook.Add("SetupMove", "ArkCI_Tenu", function(ply, mv)
    local fin = ply:GetNW2Float("ArkCI_Tenu", 0)
    if fin <= 0 or CurTime() >= fin then return end
    mv:SetForwardSpeed(0)
    mv:SetSideSpeed(0)
    mv:SetUpSpeed(0)
    mv:SetButtons(bit.band(mv:GetButtons(), bit.bnot(bit.bor(IN_JUMP, IN_DUCK))))
    local P = ply:GetNW2Vector("ArkCI_TenuPos", mv:GetOrigin())
    local d = P - mv:GetOrigin()
    d.z = 0
    if d:LengthSqr() > 16 then
        mv:SetVelocity(d * 8)
    else
        local v = mv:GetVelocity()
        mv:SetVelocity(Vector(0, 0, math.min(v.z, 0)))
    end
end)

--- Le point du bond a l'instant ct (nil : pas en vol). Arc de parabole entre A et B, horizontale a vitesse constante.
function C.BondPoint(ply, ct)
    local T0 = ply:GetNW2Float("ArkCI_BondT0", 0)
    if T0 <= 0 or ct < T0 then return nil end
    local D = math.max(ply:GetNW2Float("ArkCI_BondD", 0.5), 0.05)
    local u = (ct - T0) / D
    if u > 1 then return nil end
    local A = ply:GetNW2Vector("ArkCI_BondA")
    local B = ply:GetNW2Vector("ArkCI_BondB")
    local H = ply:GetNW2Float("ArkCI_BondH", 60)
    local p = LerpVector(u, A, B)
    p.z = p.z + 4 * H * u * (1 - u)
    return p, u
end

hook.Add("Move", "ArkCI_Bond", function(ply, mv)
    local ct = CurTime()
    local p = C.BondPoint(ply, ct)
    if not p or ply:GetMoveType() ~= MOVETYPE_WALK then return end
    local dt = FrameTime()
    if dt <= 0 then dt = engine.TickInterval() end
    local p2 = C.BondPoint(ply, ct + dt) or ply:GetNW2Vector("ArkCI_BondB")
    local v = (p2 - mv:GetOrigin()) / dt
    if v:LengthSqr() > 3200 * 3200 then v:Normalize() v:Mul(3200) end
    mv:SetVelocity(v)
end)

-- ── LA BETE : locomotion de toute la forme ─────────────────────────────────────────────────────────────────────
-- (04/12, Slayn : « que tout le long de cette transformation ce soit un vrai animal ») attente, marche, course, sprint
-- et saut pris dans les animations de Nezuko (cles `loco_*` de la config interne). Lu par CalcMainActivity
-- (ark_anims/sh_movement_anims.lua, branche « Ark_ContrainteInfinie ») APRES les attaques : les coups de griffes et
-- les gestes de la technique passent devant. nil = rien a imposer (pendant l'eveil, les gestes de la transformation).
local LOCO, locoT, seqCache = {}, 0, {}
local function LocoSeq(ply, nom)
    if not isstring(nom) or nom == "" then return nil end
    local mdl = ply:GetModel() or ""
    local c = seqCache[mdl]
    if not c then c = {} seqCache[mdl] = c end
    local s = c[nom]
    if s == nil then
        s = ply:LookupSequence(nom) or -1
        c[nom] = s
    end
    return s >= 0 and s or nil
end
function C.Locomotion(ply, vel, auSol)
    local now = CurTime()
    if now > locoT then
        locoT = now + 2
        local cfg = C.Config(1) or {}
        for _, k in ipairs({ "attente", "marche", "course", "sprint", "saut", "chute", "bond", "eveil" }) do
            LOCO[k] = cfg["loco_" .. k]
        end
        LOCO.t_eveil = Num(cfg.t_eveil, 3)
        LOCO.v_marche, LOCO.v_sprint = Num(cfg.loco_v_marche, 130), Num(cfg.loco_v_sprint, 300)
    end
    -- l'eveil : accroupi, voute (les convulsions et le rugissement sont des gestes par-dessus)
    local t0 = ply:GetNW2Float("ArkCI_T0", 0)
    if t0 > 0 and now < t0 + LOCO.t_eveil then return LocoSeq(ply, LOCO.eveil) end
    -- le bond : le plongeon a l'horizontale
    local b0 = ply:GetNW2Float("ArkCI_BondT0", 0)
    if b0 > 0 and now >= b0 and not auSol then return LocoSeq(ply, LOCO.bond) or LocoSeq(ply, LOCO.saut) end
    if not auSol then
        local nom = (vel.z < -60 and LOCO.chute) or LOCO.saut
        return LocoSeq(ply, nom)
    end
    local v = vel:Length2D()
    if v < 12 then return LocoSeq(ply, LOCO.attente) end
    if v < LOCO.v_marche then return LocoSeq(ply, LOCO.marche) or LocoSeq(ply, LOCO.course) end
    if v >= LOCO.v_sprint or ply:GetNWBool("IsSprinting", false) then
        return LocoSeq(ply, LOCO.sprint) or LocoSeq(ply, LOCO.course)
    end
    return LocoSeq(ply, LOCO.course)
end

--- vol de vie des griffes selon la vie restante (passif « Instinct du predateur ») ; rend aussi la fraction de vie
function C.TauxGriffes(ply, cfg)
    local maxi = math.max(ply:GetNWInt("Ark_MaxHP", 100), 1)
    local hp = (ARK_GetHP and ARK_GetHP(ply)) or ply:Health()
    local f = math.Clamp(hp / maxi, 0, 1)
    if f < Num(cfg.seuil_bas, 0.25) then return Num(cfg.ci_vol_m1_bas, 0.5), f end
    if f < Num(cfg.seuil_mi, 0.5) then return Num(cfg.ci_vol_m1_mi, 0.35), f end
    return Num(cfg.ci_vol_m1, 0.25), f
end

if CLIENT then
    include("subjutsu/cl_inuzuka_contrainte_infinie.lua")
    return
end
AddCSLuaFile()
AddCSLuaFile("subjutsu/cl_inuzuka_contrainte_infinie.lua")

util.AddNetworkString(C.NET)

hook.Add("InitPostEntity", "ArkCI_Precache", function()
    local entry = SUB_JUTSU_TREE and SUB_JUTSU_TREE[JID]
    for k, v in pairs(entry and entry.interne or {}) do
        if string.sub(k, 1, 4) == "son_" then
            if isstring(v) then util.PrecacheSound(v)
            elseif istable(v) then for _, s in ipairs(v) do util.PrecacheSound(s) end end
        end
    end
    if isstring(entry and entry.interne and entry.interne.modele) then util.PrecacheModel(entry.interne.modele) end
end)

--- Le lanceur possede la technique (donnee par le staff, ou kit de l'equilibreur).
local function Possede(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    local eq = ARK_EQUILIBREUR_NIVEAU and ARK_EQUILIBREUR_NIVEAU(ply, JID)
    if eq then return eq >= 1 end
    local d = ply.Ark_CharacterData
    local subs = d and d.ark_sub_jutsu
    return subs ~= nil and (tonumber(subs[JID]) or 0) >= 1
end
C.Possede = Possede

--- Clan requis (`clan` de la fiche) ; le personnage d'equilibrage passe.
local function ClanAutorise(ply)
    if ARK_EquilibrageLibre and ARK_EquilibrageLibre(ply) then return true end
    local def = (ARK_SUBJUTSU_SV and ARK_SUBJUTSU_SV.GetJutsu and ARK_SUBJUTSU_SV.GetJutsu(JID))
        or (SUB_JUTSU_TREE and SUB_JUTSU_TREE[JID])
    local requis = (def and isstring(def.clan) and def.clan ~= "") and def.clan or "Inuzuka"
    local c = ply.Ark_CharacterData and ply.Ark_CharacterData.ark_clan or ""
    return string.lower(tostring(c)) == string.lower(requis)
end
C.ClanAutorise = ClanAutorise

local function Niveau(ply)
    local eq = ARK_EQUILIBREUR_NIVEAU and ARK_EQUILIBREUR_NIVEAU(ply, JID)
    if eq and eq >= 1 then return eq end
    return math.max(1, (ARK_GetSubJutsuLevel and ARK_GetSubJutsuLevel(ply, JID)) or 1)
end

--- une cible possible : joueur ou mannequin, vivant, hors mode staff, pas le lanceur
local function EstCible(e, ply)
    if not IsValid(e) or e == ply then return false end
    if not (ARK_EstCibleCombat and ARK_EstCibleCombat(e)) then return false end
    if e.Alive and not e:Alive() then return false end
    if ARK_EstModeStaff and ARK_EstModeStaff(e) then return false end
    return true
end

local function Degager(a, b)
    return not util.TraceLine({ start = a, endpos = b, mask = MASK_SOLID_BRUSHONLY }).Hit
end

local function Dire(ply, texte)
    if ARK_SendNotification then ARK_SendNotification(ply, "Contrainte Infinie", texte, "warning", 3) end
end

local function Envoyer(phase, ply, ecrire, pvs)
    net.Start(C.NET)
        net.WriteUInt(phase, C.BITS)
        net.WriteEntity(ply)
        if ecrire then ecrire() end
    if pvs and IsValid(ply) then net.SendPVS(ply:GetPos()) else net.Broadcast() end
end

--- degats de taijutsu ; rend les degats REELLEMENT infliges (ceux que le vol de vie convertit)
local function Degats(ply, v, montant)
    montant = math.max(math.floor(Num(montant, 0) + 0.5), 0)
    if montant <= 0 or not (CombatDamage and CombatDamage.ApplyTaijutsu) then return 0 end
    local ok, r = pcall(CombatDamage.ApplyTaijutsu, CombatDamage, ply, v, montant)
    if not ok then ErrorNoHalt("[Contrainte Infinie] " .. tostring(r) .. "\n") return 0 end
    return math.max(tonumber(r) or 0, 0)
end

local function Soigner(ply, n)
    n = math.floor(Num(n, 0))
    if n <= 0 or not IsValid(ply) or not ply:Alive() or not ARK_AddHP then return 0 end
    ARK_AddHP(ply, n, ply)
    return n
end

--- un geste du personnage (ARK_ANIM, vu de tous) : une cle de la config, ou l'element `i` d'une liste de cles
local function Geste(ply, g, i, boucle)
    if istable(g) then g = g[((i or 1) - 1) % #g + 1] end
    if not isstring(g) or g == "" or not (ARK_ANIM and ARK_ANIM.Play) or not IsValid(ply) or not ply:Alive() then return end
    ARK_ANIM:Play(ply, g, boucle and true or false)
end
C.Geste = Geste

local function Bloque(ply)
    if ply:GetNWBool("Ark_KO", false) or ply:GetNWBool("IsStunned", false) then return true end
    if ARK_CC and ARK_CC.IsBlocked and ARK_CC.IsBlocked(ply, "attack") then return true end
    return false
end

local function Immunite(ply, A, dur)
    if not ARK_GrantTempCCImmune or dur <= 0 then return end
    ARK_GrantTempCCImmune(ply, dur)
    A.immunite = math.max(A.immunite or 0, ply:GetNWFloat("Ark_TempCCImmuneUntil", 0))
end

C.actifs = C.actifs or {}

-- ── fin de la forme ─────────────────────────────────────────────────────────────────────────────────────────────
local FinPrise

function C.Fin(ply, raison)
    local A = C.actifs[ply]
    if not A then return end
    if A.prise then FinPrise(ply, A, "fin") end
    C.actifs[ply] = nil
    if not IsValid(ply) then return end
    ply:SetNWBool(C.NW, false)
    if ply:GetNWString("ArkCameraMode", "") == C.CAMERA then ply:SetNWString("ArkCameraMode", "") end
    ply:SetNW2Float("ArkCI_Fige", 0)
    ply:SetNW2Float("ArkCI_BondT0", 0)
    ply.Ark_CombatFrozen = false
    ply.Ark_AnimLocked = nil
    if ply.Ark_Runtime and ply.Ark_Runtime.SpeedLayers then
        ply.Ark_Runtime.SpeedLayers[C.COUCHE] = nil
        if ARK_RecalculateFinalSpeed then ARK_RecalculateFinalSpeed(ply) end
    end
    -- l'insensibilite posee par la forme s'arrete avec elle (seulement si personne ne l'a prolongee depuis)
    if A.immunite and math.abs(ply:GetNWFloat("Ark_TempCCImmuneUntil", 0) - A.immunite) < 0.01 then
        ply:SetNWFloat("Ark_TempCCImmuneUntil", CurTime())
    end
    if ARK_StopDuration then
        ARK_StopDuration(ply, JID)
        ARK_StopDuration(ply, JID .. "_bond")
    end
    C.DerniereFin = { t = CurTime(), raison = raison }
    Envoyer(C.FIN, ply, function() net.WriteString(tostring(raison or "")) end)
end

-- ── la transformation ───────────────────────────────────────────────────────────────────────────────────────────
function C.Transformer(ply)
    if not IsValid(ply) or not ply:Alive() then return end
    if C.actifs[ply] then return end
    if not Possede(ply) then return end
    if not ClanAutorise(ply) then Dire(ply, "Technique réservée au clan Inuzuka") return end
    local lvl = Niveau(ply)
    local cfg = C.Config(lvl)
    if not cfg then return end
    if ARK_IsOnCooldown and ARK_IsOnCooldown(ply, JID) then return end
    if ARK_TryConsumeChakra and not ARK_TryConsumeChakra(ply, Num(cfg.chakra_cost, 250)) then return end
    if ARK_SetJutsuCooldown then ARK_SetJutsuCooldown(ply, JID, Num(cfg.cooldown, 300)) end
    local now = CurTime()
    local eveil = math.max(Num(cfg.t_eveil, 3), 0.5)
    local duree = math.max(Num(cfg.ci_duree, 90), 1)
    local A = { lvl = lvl, cfg = cfg, t0 = now, phase = "eveil", finEveil = now + eveil, fin = now + eveil + duree,
        combo = 0, prochainCoup = 0, dernierCoup = 0, bondPret = 0 }
    C.actifs[ply] = A
    ply:SetNWBool(C.NW, true)
    ply:SetNWString("ArkCameraMode", C.CAMERA)
    ply:SetNW2Float("ArkCI_T0", now)
    ply:SetNW2Float("ArkCI_Fige", now + eveil)
    ply:SetNW2Float("ArkCI_BondT0", 0)
    ply.Ark_CombatFrozen = true
    ply.Ark_AnimLocked = now + eveil
    ply.Ark_Runtime = ply.Ark_Runtime or {}
    ply.Ark_Runtime.SpeedLayers = ply.Ark_Runtime.SpeedLayers or {}
    ply.Ark_Runtime.SpeedLayers[C.COUCHE] = 1 + math.max(Num(cfg.ci_vitesse, 0.15), 0)
    if ARK_RecalculateFinalSpeed then ARK_RecalculateFinalSpeed(ply) end
    -- la transformation ne s'interrompt pas ; toute la forme si ci_anti_cc = 1 (les degats passent toujours)
    if ARK_CC and ARK_CC.Clear then
        for _, t in ipairs({ "stun", "sleep", "root", "airborne", "hmz", "slow" }) do ARK_CC.Clear(ply, t) end
    end
    if ARK_ClearStun then ARK_ClearStun(ply) end
    Immunite(ply, A, Num(cfg.ci_anti_cc, 0) >= 1 and (eveil + duree + 0.3) or (eveil + 0.2))
    Geste(ply, cfg.geste_eveil)
    if ARK_StartDuration then ARK_StartDuration(ply, JID, "Contrainte Infinie", eveil + duree, { 170, 60, 255 }) end
    Envoyer(C.EVEIL, ply, function()
        net.WriteFloat(now)
        net.WriteFloat(eveil + duree)
        net.WriteUInt(math.Clamp(lvl, 0, 15), 4)
    end)
    C.DernierEveil = { t = now, ply = ply }
end

-- ── les griffes (clic gauche) ───────────────────────────────────────────────────────────────────────────────────
--- les cibles dans la boite devant le loup (portee, demi-largeur), visibles
local function Boite(ply, portee, largeur)
    local out = {}
    local fwd = ply:GetAimVector()
    fwd.z = 0
    if fwd:LengthSqr() < 0.01 then fwd = ply:GetForward() fwd.z = 0 end
    fwd:Normalize()
    local o = ply:WorldSpaceCenter()
    local ang = Angle(0, fwd:Angle().y, 0)
    for _, e in ipairs(ents.FindInSphere(o, portee + largeur + 40)) do
        if EstCible(e, ply) then
            local c = e:WorldSpaceCenter()
            local lp = WorldToLocal(c, angle_zero, o, ang)
            if lp.x >= -24 and lp.x <= portee and math.abs(lp.y) <= largeur and math.abs(lp.z) <= 90 and Degager(o, c) then
                out[#out + 1] = e
            end
        end
    end
    return out
end

function C.Griffe(ply, A)
    if A.phase ~= "forme" or A.bond or A.prise then return end
    if not ply:Alive() or Bloque(ply) then return end
    if not ply:GetNWBool("InCombatMode", false) then return end
    local now = CurTime()
    if now < A.prochainCoup then return end
    local cfg = A.cfg
    if now - A.dernierCoup > Num(cfg.m1_reprise, 1.4) then A.combo = 0 end
    local pas = A.combo % 3 + 1
    A.combo = pas
    A.dernierCoup = now
    local cadence = math.max(Num(cfg.ci_m1_cadence, 0.5), 0.15)
    A.prochainCoup = now + (pas == 3 and cadence * 1.35 or cadence)
    ply.Ark_MeleeNextAttack = A.prochainCoup
    Geste(ply, cfg.geste_griffe, pas)
    Envoyer(C.GRIFFE, ply, function() net.WriteUInt(pas, 2) end, true)
    local contact = istable(cfg.m1_contact) and Num(cfg.m1_contact[pas], 0.2) or 0.2
    timer.Simple(contact, function()
        if not IsValid(ply) or C.actifs[ply] ~= A or A.phase ~= "forme" or A.prise then return end
        local taux = C.TauxGriffes(ply, cfg)
        local touches, soin = {}, 0
        for _, v in ipairs(Boite(ply, Num(cfg.ci_m1_portee, 130), Num(cfg.m1_largeur, 80))) do
            local inflige = Degats(ply, v, Num(cfg.ci_m1_degats, 60))
            soin = soin + inflige * taux
            touches[#touches + 1] = v
            if #touches >= 8 then break end
        end
        soin = Soigner(ply, soin)
        C.DerniereGriffe = { t = CurTime(), pas = pas, n = #touches, soin = soin, taux = taux }
        Envoyer(C.TOUCHE, ply, function()
            net.WriteUInt(pas, 2)
            net.WriteUInt(#touches, 4)
            for _, v in ipairs(touches) do net.WriteEntity(v) end
            net.WriteUInt(math.Clamp(soin, 0, 65535), 16)
        end, true)
    end)
end

hook.Add("KeyPress", "ArkCI_Touches", function(ply, key)
    local A = C.actifs[ply]
    if not A then return end
    if key == IN_ATTACK then
        C.Griffe(ply, A)
    elseif key == IN_USE then
        A.eDepuis = CurTime()
    end
end)

hook.Add("KeyRelease", "ArkCI_Touches", function(ply, key)
    local A = C.actifs[ply]
    if A and key == IN_USE then A.eDepuis = nil end
end)

-- ── la predation (relance de la technique) ──────────────────────────────────────────────────────────────────────
--- (09/12, R00GH : « la technique speciale est hyper compliquee a toucher ») la proie visee : la cible en vue la plus
--- proche du viseur dans le cone `bond_cone` (deg), a portee ; l'angle compte plus que la distance
local function Viser(ply, portee, cone)
    if not cone or cone <= 0 then return nil end
    local oeil = ply:EyePos()
    local aim = ply:GetAimVector()
    local cosMin = math.cos(math.rad(math.min(cone, 89)))
    local best, bs = nil, math.huge
    for _, e in ipairs(ents.FindInSphere(ply:WorldSpaceCenter(), portee + 40)) do
        if EstCible(e, ply) then
            local c = e:WorldSpaceCenter()
            local v = c - oeil
            local d = v:Length()
            if d > 1 and d <= portee + 40 then
                local cs = aim:Dot(v) / d
                if cs >= cosMin and Degager(oeil, c) then
                    local s = (1 - cs) * 4 + d / portee
                    if s < bs then best, bs = e, s end
                end
            end
        end
    end
    return best
end

function C.Bond(ply, A)
    if A.phase ~= "forme" or A.bond or A.prise then return end
    if not ply:Alive() or Bloque(ply) then return end
    local now = CurTime()
    if now < A.bondPret then
        Dire(ply, string.format("Prédation infinie : encore %d s", math.ceil(A.bondPret - now)))
        return
    end
    local cfg = A.cfg
    local portee = math.max(Num(cfg.ci_bond_portee, 650), 50)
    local recharge = math.max(Num(cfg.ci_bond_recharge, 30), 0)
    A.bondPret = now + recharge
    if ARK_StartDuration and recharge > 0 then
        ARK_StartDuration(ply, JID .. "_bond", "Prédation infinie (recharge)", recharge, { 200, 30, 40 })
    end
    local dir = ply:GetAimVector()
    dir.z = 0
    if dir:LengthSqr() < 0.01 then dir = ply:GetForward() dir.z = 0 end
    dir:Normalize()
    local pA = ply:GetPos()
    -- (09/12) verrouille : le bond part vers la proie et s'arrete sur elle (puis Suivre la colle pendant le vol)
    local cible = Viser(ply, portee, Num(cfg.bond_cone, 35))
    local loin = portee
    if cible then
        local h = cible:GetPos() - pA
        h.z = 0
        if h:LengthSqr() > 1 then
            loin = math.min(h:Length(), portee)
            h:Normalize()
            dir = h
        end
    end
    local mins, maxs = ply:OBBMins(), ply:OBBMaxs()
    local tr = util.TraceHull({ start = pA + Vector(0, 0, 24), endpos = pA + Vector(0, 0, 24) + dir * loin,
        mins = mins, maxs = maxs, mask = MASK_PLAYERSOLID_BRUSHONLY, filter = ply })
    local pB = tr.HitPos - dir * 4 - Vector(0, 0, 24)
    local sol = util.TraceHull({ start = pB + Vector(0, 0, 40), endpos = pB - Vector(0, 0, 400),
        mins = mins, maxs = maxs, mask = MASK_PLAYERSOLID_BRUSHONLY, filter = ply })
    if sol.Hit and not sol.StartSolid then pB = sol.HitPos end
    local dist = pA:Distance(pB)
    local D = math.max(Num(cfg.bond_duree, 0.5), 0.1) * math.Clamp(dist / portee, 0.35, 1)
    local H = 40 + 0.07 * dist
    local prep = math.max(Num(cfg.bond_prep, 0.35), 0)
    local T0 = now + prep
    A.bond = { t0 = now, T0 = T0, D = D, A = pA, B = pB, dir = dir, cible = cible }
    ply:SetNW2Vector("ArkCI_BondA", pA)
    ply:SetNW2Vector("ArkCI_BondB", pB)
    ply:SetNW2Float("ArkCI_BondH", H)
    ply:SetNW2Float("ArkCI_BondD", D)
    ply:SetNW2Float("ArkCI_BondT0", T0)
    ply:SetNW2Float("ArkCI_Fige", T0)
    Immunite(ply, A, prep + D + 0.2)
    Geste(ply, cfg.geste_bond_prep)
    Envoyer(C.BOND, ply, function()
        net.WriteFloat(now)
        net.WriteFloat(T0)
        net.WriteFloat(D)
        net.WriteVector(pA)
        net.WriteVector(pB)
        net.WriteFloat(H)
    end)
end

--- (09/12) le loup suit sa proie : l'arrivee du bond (NW2 ArkCI_BondB, lue par le Move des deux cotes) est recalee
--- sur elle pendant la preparation et le vol, tant qu'elle reste a portee x `bond_suivi` ; hors de vue, on garde le
--- dernier point
local function Suivre(ply, A, B)
    local v = B.cible
    local f = Num(A.cfg.bond_suivi, 1.3)
    if f <= 0 or not EstCible(v, ply) then B.cible = nil return end
    local p = v:GetPos()
    local h = p - B.A
    h.z = 0
    if h:Length() > math.max(Num(A.cfg.ci_bond_portee, 650), 50) * f then B.cible = nil return end
    if not Degager(ply:WorldSpaceCenter(), v:WorldSpaceCenter()) then return end
    local tr = util.TraceLine({ start = p + Vector(0, 0, 10), endpos = p - Vector(0, 0, 300), mask = MASK_SOLID_BRUSHONLY })
    if tr.Hit then p = tr.HitPos end
    if p:DistToSqr(B.B) < 16 then return end
    B.B = p
    if h:LengthSqr() > 1 then h:Normalize() B.dir = h end
    ply:SetNW2Vector("ArkCI_BondB", p)
end

--- la cible a portee de crocs du loup en vol (nil : personne). (09/12) un CYLINDRE et non plus une sphere : au milieu
--- de l'arc le loup passe jusqu'a ~85 u au-dessus du sol, et la sphere de 88 u ne touchait plus rien a mi-portee ;
--- le loup peut fondre d'au-dessus ; la proie verrouillee passe devant les autres
local function Proie(ply, A)
    local cfg = A.cfg
    local r = math.max(Num(cfg.bond_rayon, 72), 16) + 16
    local haut = r + 100
    local o = ply:WorldSpaceCenter()
    local verrou = A.bond and A.bond.cible
    local best, bd = nil, math.huge
    for _, e in ipairs(ents.FindInSphere(o, r + haut)) do
        if EstCible(e, ply) then
            local c = e:WorldSpaceCenter()
            local dz = o.z - c.z
            local dh = math.sqrt((c.x - o.x) ^ 2 + (c.y - o.y) ^ 2)
            if dh <= r and dz <= haut and dz >= -r and Degager(o, c) then
                local s = (e == verrou) and -1 or dh
                if s < bd then best, bd = e, s end
            end
        end
    end
    return best
end

local function Rate(ply, A)
    local cfg = A.cfg
    A.bond = nil
    ply:SetNW2Float("ArkCI_BondT0", 0)
    local now = CurTime()
    ply:SetNW2Float("ArkCI_Fige", now + math.max(Num(cfg.rate_reprise, 0.45), 0))
    local soin = Soigner(ply, Num(cfg.ci_bond_soin_rate, 0))
    C.DerniereRate = { t = now, soin = soin }
    Envoyer(C.RATE, ply, function() net.WriteVector(ply:GetPos()) end)
end

--- la victime est couchee au sol (geste en boucle) ; (banc p2) chaque coup recu lancait un geste de recul par-dessus
--- et la relevait a genoux : le geste est rejoue seulement si un autre l'a remplace (numero de geste du systeme)
function C.Plaquer(A)
    local Pr = A.prise
    local v = Pr and Pr.v
    if not (IsValid(v) and v:IsPlayer() and v:Alive()) or not (ARK_ANIM and ARK_ANIM.Play) then return end
    if not isstring(A.cfg.geste_victime) then return end
    if Pr.geste and v.Ark_GesteNo == Pr.geste then return end
    ARK_ANIM:Play(v, A.cfg.geste_victime, true)
    Pr.geste = v.Ark_GesteNo
end

local function Capturer(ply, A, v)
    local cfg = A.cfg
    local B = A.bond
    A.bond = nil
    local now = CurTime()
    ply:SetNW2Float("ArkCI_BondT0", 0)
    ply:SetVelocity(-ply:GetVelocity())
    -- le point de la prise : la victime au sol ; le loup se pose juste devant elle, face a elle
    local vp = v:GetPos()
    local tr = util.TraceLine({ start = vp + Vector(0, 0, 10), endpos = vp - Vector(0, 0, 200), mask = MASK_SOLID_BRUSHONLY })
    local P = tr.Hit and tr.HitPos or vp
    local d = P - ply:GetPos()
    d.z = 0
    if d:LengthSqr() < 1 then d = B and Vector(B.dir) or ply:GetForward() d.z = 0 end
    d:Normalize()
    local W = P - d * 42
    local mins, maxs = ply:OBBMins(), ply:OBBMaxs()
    local th = util.TraceHull({ start = P + Vector(0, 0, 4), endpos = W + Vector(0, 0, 4), mins = mins, maxs = maxs,
        mask = MASK_PLAYERSOLID_BRUSHONLY, filter = { ply, v } })
    if not th.StartSolid then W = th.HitPos - Vector(0, 0, 4) end
    ply:SetPos(W)
    local duree = math.max(Num(cfg.ci_prise_duree, 2.5), 0.2)
    local N = math.Clamp(math.floor(Num(cfg.ci_tics, 10)), 0, 31)
    local recul = math.max(Num(cfg.prise_recul, 0.75), 0)
    local tenu = ARK_CC and ARK_CC.Add and ARK_CC.Add(v, "stuck", C.SOURCE_PRISE, duree + 0.3, ply) or false
    local vol = math.max(Num(cfg.ci_vol_bond, 0.6), 0)
    local inflige = Degats(ply, v, Num(cfg.ci_impact_degats, 100))
    local soin = Soigner(ply, inflige * vol)
    util.ScreenShake(P, 6, 30, 0.5, 600)
    if not tenu then
        -- insaisissable (Susano, golem...) : l'impact seul, le loup retombe devant elle
        ply:SetNW2Float("ArkCI_Fige", now + recul)
        C.DernierePrise = { t = now, v = v, tenu = false, total = inflige, soin = soin, tics = 0 }
        Envoyer(C.PRISE, ply, function()
            net.WriteEntity(v) net.WriteVector(P) net.WriteVector(W)
            net.WriteFloat(now) net.WriteFloat(0) net.WriteUInt(0, 5)
        end)
        Envoyer(C.FIN_PRISE, ply, function()
            net.WriteVector(P) net.WriteUInt(math.Clamp(inflige, 0, 65535), 16)
            net.WriteUInt(math.Clamp(soin, 0, 65535), 16) net.WriteBool(false)
        end)
        return
    end
    if v:IsPlayer() then
        v:SetNW2Float("ArkCI_Tenu", now + duree + 0.15)
        v:SetNW2Vector("ArkCI_TenuPos", P)
        v:SetVelocity(-v:GetVelocity())
        v.Ark_AnimLocked = now + duree + 0.2
        -- (banc p3) un geste ne couche pas : il passe sur une couche, par-dessus une base debout (accroupi). La pose
        -- PRINCIPALE imposee par le canal du lit d'hopital (Ark_ShtingSeq, lu par CalcMainActivity) : seulement s'il
        -- est libre, et rendu seulement s'il porte encore la notre (FinPrise)
        local pose = cfg.pose_victime
        if isstring(pose) and v:GetNWString("Ark_ShtingSeq", "") == "" then v:SetNWString("Ark_ShtingSeq", pose) end
    end
    ply:SetNW2Float("ArkCI_Fige", now + duree + recul)
    ply.Ark_CombatFrozen = true
    Immunite(ply, A, duree + recul + 0.2)
    A.prise = { v = v, P = P, W = W, t0 = now, fin = now + duree, n = 0, N = N,
        pas = N > 0 and duree / N or duree, total = inflige, soin = soin, vol = vol }
    A.prise.prochain = now + A.prise.pas
    C.Plaquer(A)
    Geste(ply, cfg.geste_curee, 1)
    Envoyer(C.PRISE, ply, function()
        net.WriteEntity(v) net.WriteVector(P) net.WriteVector(W)
        net.WriteFloat(now) net.WriteFloat(duree) net.WriteUInt(N, 5)
    end)
end

FinPrise = function(ply, A, raison)
    local Pr = A.prise
    if not Pr then return end
    A.prise = nil
    local v = Pr.v
    local now = CurTime()
    if IsValid(v) then
        if ARK_CC and ARK_CC.Remove then ARK_CC.Remove(v, "stuck", C.SOURCE_PRISE) end
        if v:IsPlayer() then
            v:SetNW2Float("ArkCI_Tenu", 0)
            v.Ark_AnimLocked = nil
            local pose = A.cfg.pose_victime
            if isstring(pose) and v:GetNWString("Ark_ShtingSeq", "") == pose then v:SetNWString("Ark_ShtingSeq", "") end
            if v:Alive() then
                if ARK_ANIM and ARK_ANIM.Stop then ARK_ANIM:Stop(v) end
                -- relachee : repoussee loin du loup (decollee du sol, vitesse absolue)
                local d = v:GetPos() - (IsValid(ply) and ply:GetPos() or Pr.W)
                d.z = 0
                if d:LengthSqr() < 1 then d = VectorRand() d.z = 0 end
                d:Normalize()
                timer.Simple(0, function()
                    if not IsValid(v) or not v:Alive() then return end
                    v:SetPos(v:GetPos() + Vector(0, 0, 2))
                    v:SetGroundEntity(NULL)
                    v:SetVelocity(d * 260 + Vector(0, 0, 220) - v:GetVelocity())
                end)
            end
        end
    end
    if IsValid(ply) then
        local recul = math.max(Num(A.cfg.prise_recul, 0.75), 0)
        ply:SetNW2Float("ArkCI_Fige", now + recul)
        if raison ~= "fin" or A.phase == "forme" then Geste(ply, A.cfg.geste_curee_fin) end
        timer.Simple(recul, function()
            if IsValid(ply) and C.actifs[ply] == A and not A.prise then ply.Ark_CombatFrozen = false end
        end)
        util.ScreenShake(Pr.P, 10, 40, 0.8, 900)
    end
    C.DernierePrise = { t = now, v = v, tenu = true, total = Pr.total, soin = Pr.soin, tics = Pr.n, raison = raison }
    Envoyer(C.FIN_PRISE, ply, function()
        net.WriteVector(Pr.P)
        net.WriteUInt(math.Clamp(Pr.total, 0, 65535), 16)
        net.WriteUInt(math.Clamp(Pr.soin, 0, 65535), 16)
        net.WriteBool(true)
    end)
end

local function Tic(ply, A)
    local Pr = A.prise
    Pr.n = Pr.n + 1
    local inflige = Degats(ply, Pr.v, Num(A.cfg.ci_tic_degats, 50))
    local soin = Soigner(ply, inflige * Pr.vol)
    Pr.total = Pr.total + inflige
    Pr.soin = Pr.soin + soin
    C.Plaquer(A)
    Geste(ply, A.cfg.geste_curee, Pr.n + 1)
    Envoyer(C.TIC, ply, function()
        net.WriteUInt(Pr.n, 5)
        net.WriteBool(inflige > 0)
        net.WriteUInt(math.Clamp(soin, 0, 65535), 16)
    end, true)
end

-- ── la boucle ───────────────────────────────────────────────────────────────────────────────────────────────────
hook.Add("Think", "ArkContrainteInfinie", function()
    if next(C.actifs) == nil then return end
    local now = CurTime()
    for ply, A in pairs(C.actifs) do
        if not IsValid(ply) then
            if A.prise then FinPrise(ply, A, "depart") end
            C.actifs[ply] = nil
        elseif not ply:Alive() then
            C.Fin(ply, "mort")
        elseif A.phase == "eveil" then
            -- les gestes du personnage : a genoux (au lancement), convulsions, il se redresse en bete et rugit
            if not A.convulse and now >= A.t0 + Num(A.cfg.t_convulsion, 0.45) then
                A.convulse = true
                Geste(ply, A.cfg.geste_convulsion, 1, true)
            end
            if not A.redresse and now >= A.t0 + Num(A.cfg.t_geste_rugir, 1.4) then
                A.redresse = true
                Geste(ply, A.cfg.geste_rugir)
            end
            if not A.rugi and now >= A.t0 + Num(A.cfg.t_rugit, 1.7) then
                A.rugi = true
                util.ScreenShake(ply:GetPos(), 9, 18, 1.4, 1400)
            end
            if now >= A.finEveil then
                A.phase = "forme"
                ply.Ark_CombatFrozen = false
                ply.Ark_AnimLocked = nil
                -- (R00GH 04/12 : « faire en sorte qu'on puisse la desactiver ») la sortie existait (E maintenu) mais
                -- rien ne le disait au joueur
                if ARK_SendNotification then
                    ARK_SendNotification(ply, "Contrainte Infinie", "Maintiens E pour reprendre forme humaine", "info", 6)
                end
            end
        elseif A.prise then
            local Pr = A.prise
            local v = Pr.v
            if not IsValid(v) or (v.Alive and not v:Alive()) then
                FinPrise(ply, A, "cible")
            elseif Pr.n < Pr.N and now >= Pr.prochain then
                Pr.prochain = Pr.prochain + Pr.pas
                Tic(ply, A)
                if Pr.n >= Pr.N then FinPrise(ply, A, "fin") end
            elseif Pr.N == 0 and now >= Pr.fin then
                FinPrise(ply, A, "fin")
            elseif now >= Pr.fin + 0.5 then
                FinPrise(ply, A, "filet")
            end
        elseif A.bond then
            local B = A.bond
            if now >= B.T0 and not B.geste then
                B.geste = true
                Geste(ply, A.cfg.geste_bond)
            end
            if B.cible then Suivre(ply, A, B) end
            if now >= B.T0 then
                local v = Proie(ply, A)
                if v then
                    Capturer(ply, A, v)
                elseif now >= B.T0 + B.D then
                    Rate(ply, A)
                end
            end
        elseif now >= A.fin then
            C.Fin(ply, "duree")
        elseif A.eDepuis and ply:KeyDown(IN_USE) and now - A.eDepuis >= Num(A.cfg.sortie_maintien, 0.8) then
            C.Fin(ply, "sortie")
        end
    end
end)

-- en forme de loup, les autres techniques ne partent pas (la relance de celle-ci est le bond)
hook.Add("CanPlayerUseJutsu", "ArkCI_Bloque", function(ply, jutsuID)
    if not IsValid(ply) or not C.actifs[ply] then return end
    if jutsuID == JID then return end   -- jamais « true » : il ferait taire les refus communs (menottes, sceau)
    return false
end)

hook.Add("PlayerDeath", "ArkCI_Mort", function(v)
    C.Fin(v, "mort")
    if IsValid(v) then v:SetNW2Float("ArkCI_Tenu", 0) end
end)
hook.Add("PlayerDisconnected", "ArkCI_Depart", function(v) C.Fin(v, "depart") end)
hook.Add("ARK_OnCharacterSelected", "ArkCI_Personnage", function(v) C.Fin(v, "personnage") end)
-- (filet) rien d'orphelin ne survit a une reapparition
hook.Add("PlayerSpawn", "ArkCI_Apparition", function(v)
    if C.actifs[v] then C.Fin(v, "apparition") end
    v:SetNW2Float("ArkCI_Fige", 0)
    v:SetNW2Float("ArkCI_BondT0", 0)
    v:SetNW2Float("ArkCI_Tenu", 0)
    if v:GetNWBool(C.NW, false) then v:SetNWBool(C.NW, false) end
    local cfg = C.Config(1)
    if cfg and isstring(cfg.pose_victime) and v:GetNWString("Ark_ShtingSeq", "") == cfg.pose_victime then
        v:SetNWString("Ark_ShtingSeq", "")
    end
end)

ARK_JUTSU_HANDLER = ARK_JUTSU_HANDLER or {}
ARK_JUTSU_HANDLER[JID] = function(ply)
    if not IsValid(ply) or not ply:Alive() then return end
    local A = C.actifs[ply]
    if A then C.Bond(ply, A) return end
    C.Transformer(ply)
end


-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/sub_hokai_no_in.lua
-- ═══════════════════════════════════════════════════════════════
--  FUINJUTSU : HOKAI NO IN — Marque de l'Effondrement (sub_hokai_no_in)
-- ═══════════════════════════════════════════════════════════════
--
-- 1er lancer : sceau appose au CONTACT (paume sur la poitrine de la cible).
-- E maintenu, sans bouger : le lanceur charge le sceau a distance (15 s
--   cumulees au plus, le chakra s'ecoule a chaque seconde de charge).
--   · bouger (intention lue dans la commande) coupe la charge, sans rien perdre ;
--   · FRAPPE ou CONTROLE PENDANT la charge (canal actif) : le sceau explose aussitot
--     au niveau atteint sur la jauge (reglage detonation_si_interrompu) ;
--   · controle subi hors charge : la jauge redescend tant qu'il dure ;
--   · la charge reste acquise tant que le sceau vit (30 s).
-- 2e lancer : detonation. Degats selon le palier atteint (5 paliers, panel).
-- Le sceau s'efface seul au bout de 30 s, sans exploser.
-- La recharge n'est posee qu'a la detonation ou a l'expiration : posee au
-- 1er lancer, elle bloquerait le 2e dans la passerelle.
--
-- Etat : table du lanceur (un sceau par lanceur), nettoyee a la mort, a la
-- deconnexion, au changement de personnage et au retrait de la cible.
-- Reseau : un seul message, borne dans le temps (le client recalcule la charge
-- a partir de sa valeur, de sa pente et de l'heure de l'envoi).

ARK_HOKAI = ARK_HOKAI or {}
local JID = "sub_hokai_no_in"
ARK_HOKAI.JID = JID

-- Le panel ne voit que `levels` ; sons, gestes et noms vivent dans `interne`.
function ARK_HOKAI.Config(level)
    local entry = SUB_JUTSU_TREE and SUB_JUTSU_TREE[JID]
    local base = entry and entry.levels and entry.levels[level or 1]
    if not base then return end
    if SERVER and ARK_SUBJUTSU_SV and ARK_SUBJUTSU_SV.GetJutsuConfig then
        base = ARK_SUBJUTSU_SV.GetJutsuConfig(JID, level or 1) or base
        local copie = ARK_SUBJUTSU_SV.Config and ARK_SUBJUTSU_SV.Config[JID]
        if copie and copie.interne then entry = copie end
    elseif ARK_EQ and ARK_EQ.ApplyToConfig then
        base = ARK_EQ.ApplyToConfig(base, JID, level or 1)
    end
    local cfg = {}
    for k, v in pairs(base) do cfg[k] = v end
    for k, v in pairs(entry.interne or {}) do if cfg[k] == nil then cfg[k] = v end end
    return cfg
end

--- Palier atteint pour `secondes` de charge : rend l'indice (1..5) et ses degats.
function ARK_HOKAI.Palier(cfg, secondes)
    for i = 5, 1, -1 do
        local seuil = tonumber(cfg["palier" .. i .. "_temps"])
        if seuil and secondes >= seuil then return i, tonumber(cfg["palier" .. i .. "_degats"]) or 0 end
    end
    return 1, tonumber(cfg.palier1_degats) or 0
end

-- Operations du message reseau
ARK_HOKAI.OP_POSE, ARK_HOKAI.OP_ETAT, ARK_HOKAI.OP_DETONE, ARK_HOKAI.OP_FIN = 1, 2, 3, 4

if SERVER then
    AddCSLuaFile()
    AddCSLuaFile("subjutsu/cl_hokai_fx.lua")
    AddCSLuaFile("subjutsu/cl_hokai_no_in.lua")
else
    include("subjutsu/cl_hokai_fx.lua")
    include("subjutsu/cl_hokai_no_in.lua")
    return
end

util.AddNetworkString("ArkHokai")

-- sons precaches une fois la config chargee (ils vivent dans `interne`)
hook.Add("InitPostEntity", "ArkHokai_Precache", function()
    local entry = SUB_JUTSU_TREE and SUB_JUTSU_TREE[JID]
    local function Pre(v) if isstring(v) and string.find(v, "%.wav$") then util.PrecacheSound(v) end end
    for _, v in pairs(entry and entry.interne or {}) do
        if istable(v) then for _, x in pairs(v) do Pre(x) end else Pre(v) end
    end
end)

local H = ARK_HOKAI
local sceaux = {}            -- [lanceur] = record
local TICK = 0.1
local TIMER = "ArkHokai_Tick"

local function usable(p)
    return IsValid(p) and p:IsPlayer() and p:Alive() and not p:InVehicle()
        and not p:GetNWBool("Ark_KO", false) and not (ARK_IsKO and ARK_IsKO(p))
        and not (ARK_EstModeStaff and ARK_EstModeStaff(p))
end

local function cibleValide(e)
    if not IsValid(e) then return false end
    if e:IsPlayer() then return usable(e) end
    return e:IsNPC() and e:Health() > 0
end

local function notifier(p, texte)
    if IsValid(p) and ARK_SendNotification then ARK_SendNotification(p, "Hōkai no In", texte, "warning", 3) end
end

-- Destinataires : le voisinage du lanceur ET de la cible (ils peuvent etre loin
-- l'un de l'autre pendant la charge), plus les deux interesses.
local function destinataires(rec)
    local rf = RecipientFilter()
    if IsValid(rec.lanceur) then rf:AddPVS(rec.lanceur:GetPos()) rf:AddPlayer(rec.lanceur) end
    if IsValid(rec.cible) then
        rf:AddPVS(rec.cible:GetPos())
        if rec.cible:IsPlayer() then rf:AddPlayer(rec.cible) end
    end
    return rf
end

local function envoyerEtat(rec)
    rec.envoi = CurTime()
    net.Start("ArkHokai")
        net.WriteUInt(H.OP_ETAT, 3)
        net.WriteEntity(rec.lanceur)
        net.WriteFloat(rec.charge)
        net.WriteFloat(rec.pente)
        net.WriteFloat(rec.envoi)
        net.WriteBool(rec.canal)
    net.Send(destinataires(rec))
end

local function sousControle(p)
    if ARK_CC then
        if ARK_CC.Gele and ARK_CC.Gele(p) then return true end
        if ARK_CC.CoupeIncantation and ARK_CC.CoupeIncantation(p) then return true end
    end
    return p.Ark_Stunned or p:GetNWBool("IsStunned", false) or p:GetNWBool("Ark_BlockActions", false)
        or p:GetNWBool("Ark_Jutsu_Silenced", false) or false
end

local function arreterAnimCharge(p, rec)
    if rec.animCharge then
        rec.animCharge = false
        if IsValid(p) and ARK_ANIM and ARK_ANIM.Stop then ARK_ANIM:Stop(p, true) end
    end
end

local function majTimer()
    if next(sceaux) then
        if not timer.Exists(TIMER) then timer.Create(TIMER, TICK, 0, ARK_HOKAI._Tick) end
    else
        timer.Remove(TIMER)
    end
end

-- Fin du sceau. `detone` : l'explosion a eu lieu (sinon fin silencieuse).
local function finir(p, rec, avecRecharge, detone)
    if sceaux[p] ~= rec then return end
    sceaux[p] = nil
    if not detone then
        net.Start("ArkHokai")
            net.WriteUInt(H.OP_FIN, 3)
            net.WriteEntity(rec.lanceur)
        net.Send(destinataires(rec))
    end
    if rec.son then rec.son:Stop() rec.son = nil end
    if IsValid(p) then
        arreterAnimCharge(p, rec)
        ARK_StopDuration(p, JID)
        if avecRecharge then ARK_SetJutsuCooldown(p, JID, rec.cfg.cooldown) end
    end
    majTimer()
end

local detoner   -- definie plus bas (detonation), appelee par la charge

-- ── charge (10 Hz) ─────────────────────────────────────────────────────────
function ARK_HOKAI._Tick()
    local now = CurTime()
    for p, rec in pairs(sceaux) do
        if not IsValid(p) or not usable(p) then
            finir(p, rec, false, false)
        elseif now >= rec.expire or not cibleValide(rec.cible) then
            finir(p, rec, true, false)
        else
            local cfg = ARK_HOKAI.Config(rec.niveau) or rec.cfg
            rec.cfg = cfg
            local dt = math.min(now - rec.dernier, 0.5)
            rec.dernier = now
            local max = tonumber(cfg.charge_max) or 15
            local pente, canal = 0, false
            local controle = sousControle(p)
            if controle and rec.canal and (tonumber(cfg.detonation_si_interrompu) or 0) ~= 0 then
                -- controle pendant la charge : le sceau part au niveau atteint
                detoner(p, rec, true)
                goto suivant
            end
            if controle then
                -- un controle subi coupe la charge et la fait redescendre
                pente = -(tonumber(cfg.perte_sous_controle) or 1)
            elseif rec.eTenu and not rec.bouge then
                local portee = tonumber(cfg.portee_charge) or 1500
                if p:GetPos():DistToSqr(rec.cible:GetPos()) > portee * portee then
                    if not rec.dejaLoin then rec.dejaLoin = true notifier(p, "Sceau trop loin pour le charger") end
                else
                    rec.dejaLoin = false
                    canal = true
                    if rec.charge < max then
                        local cout = (tonumber(cfg.chakra_par_seconde) or 0) * dt
                        if cout > 0 and ARK_GetChakra and ARK_GetChakra(p) < cout then
                            canal = false
                            if not rec.dejaVide then rec.dejaVide = true notifier(p, "Chakra insuffisant") end
                        elseif cout <= 0 or ARK_TryConsumeChakra(p, cout) then
                            rec.dejaVide = false
                            pente = 1
                        else
                            canal = false
                        end
                    end
                end
            end
            rec.charge = math.Clamp(rec.charge + pente * dt, 0, max)
            if (pente > 0 and rec.charge >= max) or (pente < 0 and rec.charge <= 0) then pente = 0 end
            -- geste de charge tant que le canal tient
            if canal and not rec.animCharge then
                rec.animCharge = true
                if ARK_ANIM and ARK_ANIM.Play then ARK_ANIM:Play(p, cfg.anim_charge, true) end
            elseif not canal then
                arreterAnimCharge(p, rec)
            end
            -- son de charge
            if canal and not rec.son then
                rec.son = CreateSound(p, cfg.son_charge)
                if rec.son then rec.son:PlayEx(tonumber(cfg.son_charge_volume) or 0.55, 100) end
                if not rec.dejaCanal then
                    -- premiere mise en charge : les signes
                    rec.dejaCanal = true
                    if cfg.son_charge_debut then sound.Play(cfg.son_charge_debut, p:WorldSpaceCenter(), 80, 100, 0.9) end
                end
            elseif not canal and rec.son then
                rec.son:FadeOut(0.25) rec.son = nil
            end
            -- palier franchi : petite decharge pres de la cible, plus aigue a chaque palier
            local palier = ARK_HOKAI.Palier(cfg, rec.charge)
            if palier > rec.palier and cfg.son_palier and cfg.son_palier ~= "" then
                sound.Play(cfg.son_palier, rec.cible:WorldSpaceCenter(), 85, 95 + palier * 5, 0.8)
            end
            rec.palier = palier
            -- un message seulement quand la pente ou le canal change (le client extrapole)
            if pente ~= rec.pente or canal ~= rec.canal or now - rec.envoi > 3 then
                rec.pente, rec.canal = pente, canal
                envoyerEtat(rec)
            end
        end
        ::suivant::
    end
end

-- ── commande : E tenu et intention de mouvement ────────────────────────────
hook.Add("StartCommand", "ArkHokai_Commande", function(p, cmd)
    local rec = sceaux[p]
    if not rec then return end
    rec.eTenu = cmd:KeyDown(IN_USE)
    rec.bouge = cmd:GetForwardMove() ~= 0 or cmd:GetSideMove() ~= 0 or cmd:KeyDown(IN_JUMP)
end)

-- E maintenu pour charger : ne pas ouvrir les portes ni utiliser les objets
hook.Add("PlayerUse", "ArkHokai_PasDUse", function(p)
    local rec = sceaux[p]
    if rec and rec.eTenu then return false end
end)

-- ── detonation ─────────────────────────────────────────────────────────────
detoner = function(p, rec, interrompu)
    local cfg, cible = rec.cfg, rec.cible
    local portee = tonumber(cfg.portee_detonation) or 3000
    if p:GetPos():DistToSqr(cible:GetPos()) > portee * portee then
        notifier(p, "Sceau hors de portée")
        return
    end
    local palier, degats = ARK_HOKAI.Palier(cfg, rec.charge)
    local puissance = math.Clamp(rec.charge / math.max(1, tonumber(cfg.charge_max) or 15), 0, 1)
    net.Start("ArkHokai")
        net.WriteUInt(H.OP_DETONE, 3)
        net.WriteEntity(p)
        net.WriteFloat(puissance)
        net.WriteUInt(palier, 3)
    net.Send(destinataires(rec))
    -- interrompu (frappe ou controle) : pas de geste, le lanceur est deja secoue
    if not interrompu and ARK_ANIM and ARK_ANIM.Play then
        local d = ARK_ANIM:Play(p, cfg.anim_detonation)
        if d and d > 0 then p.Ark_AnimLocked = CurTime() + d end
    end
    local pos = cible:WorldSpaceCenter()
    sound.Play(cfg.son_detonation, pos, 95, 90, 1)
    sound.Play(cfg.son_detonation_2, pos, 95, 95, 0.85)
    -- La compression du sceau precede l'explosion (rendu) : les degats tombent avec elle.
    local cle = "ArkHokai_Boum_" .. p:EntIndex()
    timer.Create(cle, 0.16, 1, function()
        if not IsValid(p) or not cibleValide(cible) then return end
        if CombatDamage and CombatDamage.Apply then
            CombatDamage:Apply(cible, degats, "jutsu", p, nil, nil, { jutsu_id = JID })
        end
        local force = (tonumber(cfg.projection) or 0) * palier / 5
        local haut = (tonumber(cfg.projection_haut) or 0) * palier / 5
        if force > 0 and ARK_ApplyKnockbackDir and IsValid(cible) then
            local dir = cible:GetPos() - p:GetPos()
            dir.z = 0
            if dir:LengthSqr() < 1 then dir = p:GetForward() end
            dir:Normalize()
            ARK_ApplyKnockbackDir(cible, dir, force, haut, p)
        end
    end)
    finir(p, rec, true, true)
end

-- Frappe pendant la charge : le sceau explose au niveau atteint sur la jauge.
-- ARK_OnPlayerDamaged = un vrai coup (les ticks de degats sur la duree n'y passent pas).
hook.Add("ARK_OnPlayerDamaged", "ArkHokai_Interrompu", function(cible, degats, attaquant)
    local rec = sceaux[cible]
    if not rec or not rec.canal then return end
    if not IsValid(attaquant) or attaquant == cible then return end
    local cfg = rec.cfg
    if (tonumber(cfg.detonation_si_interrompu) or 0) == 0 then return end
    if (degats or 0) < (tonumber(cfg.degats_min_interruption) or 1) then return end
    detoner(cible, rec, true)
end)

-- ── lancer ─────────────────────────────────────────────────────────────────
ARK_JUTSU_HANDLER = ARK_JUTSU_HANDLER or {}
ARK_JUTSU_HANDLER[JID] = function(p)
    if not usable(p) then return end
    local rec = sceaux[p]
    if rec and (CurTime() >= rec.expire or not cibleValide(rec.cible)) then finir(p, rec, true, false) return end
    if p:GetNWBool("IsMudrasActive", false) or p:GetNWBool("Ark_BlockActions", false)
        or (ARK_CC and ARK_CC.IsBlocked and ARK_CC.IsBlocked(p, "jutsu")) then return end
    -- 2e lancer : detonation
    if rec then detoner(p, rec) return end
    if ARK_IsOnCooldown(p, JID) then return end
    local niveau = ARK_GetSubJutsuLevel(p, JID)
    if not niveau or niveau <= 0 then return end
    local cfg = ARK_HOKAI.Config(niveau)
    if not cfg then return end
    -- contact direct : une boite courte devant le lanceur
    local debut = p:EyePos()
    local portee = tonumber(cfg.portee_contact) or 90
    local tr = util.TraceHull({ start = debut, endpos = debut + p:GetAimVector() * portee, filter = p, mask = MASK_SHOT,
        mins = Vector(-14, -14, -14), maxs = Vector(14, 14, 14) })
    local cible = tr.Entity
    if not tr.Hit or not cibleValide(cible) or cible == p then
        notifier(p, "Aucune cible au contact")
        return
    end
    if not ARK_TryConsumeChakra(p, cfg.chakra_cost) then return end
    if ARK_ANIM and ARK_ANIM.Play then
        local d = ARK_ANIM:Play(p, cfg.anim_apposition)
        if d and d > 0 then p.Ark_AnimLocked = CurTime() + d end
    end
    local now = CurTime()
    rec = { lanceur = p, cible = cible, niveau = niveau, cfg = cfg, t0 = now, expire = now + (tonumber(cfg.duree_sceau) or 30),
            charge = 0, pente = 0, canal = false, envoi = now, dernier = now, palier = 1, eTenu = false, bouge = false }
    sceaux[p] = rec
    local pos = cible:WorldSpaceCenter()
    sound.Play(cfg.son_apposition, pos, 85, 100, 1)
    sound.Play(cfg.son_apposition_2, pos, 85, 80, 1)
    net.Start("ArkHokai")
        net.WriteUInt(H.OP_POSE, 3)
        net.WriteEntity(p)
        net.WriteEntity(cible)
        net.WriteFloat(rec.expire)
    net.Send(destinataires(rec))
    ARK_StartDuration(p, JID, "Marque de l'Effondrement", rec.expire - now, Color(235, 236, 245))
    majTimer()
end

-- ── nettoyage ──────────────────────────────────────────────────────────────
-- L'entite joueur survit a la mort : la victime aussi doit liberer le sceau.
local function invalider(ent)
    for p, rec in pairs(sceaux) do
        if p == ent then finir(p, rec, false, false)
        elseif rec.cible == ent then finir(p, rec, true, false) end
    end
end
hook.Add("PlayerDeath", "ArkHokai_Mort", invalider)
hook.Add("PlayerDisconnected", "ArkHokai_Deco", invalider)
hook.Add("ARK_OnCharacterSelected", "ArkHokai_Perso", invalider)
hook.Add("PlayerSpawn", "ArkHokai_Spawn", invalider)
hook.Add("EntityRemoved", "ArkHokai_Retire", function(ent)
    if sceaux[ent] or next(sceaux) then invalider(ent) end
end)
local function toutVider()
    for p, rec in pairs(sceaux) do finir(p, rec, false, false) end
end
hook.Add("PreCleanupMap", "ArkHokai_Map", toutVider)
hook.Add("ShutDown", "ArkHokai_Arret", toutVider)


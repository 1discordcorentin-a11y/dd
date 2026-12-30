-- oink.industries
-- lua source: addons/ark_minato/lua/ark_minato/techniques/_posture.lua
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

local E = ARK_MINATO
if SERVER then return end

local actif = CreateClientConVar("ark_minato_postures", "1", false, false)
local P = "arkaia_hirai_minato_poses_"

local ETATS = {
    neutre  = { seq = P .. "nut3d", boucle = true,  fin = 0.18 },

    attente = { seq = P .. "attd",  boucle = true,  fin = 0.25 },
    course  = { seq = P .. "run1",  boucle = true,  fin = 0.14 },
    arret   = { seq = P .. "rxn0",  boucle = false, fin = 0.08, suite = "neutre" },
    dash0   = { seq = P .. "dsh0s", boucle = false, fin = 0.08, suite = "dash" },
    dash    = { seq = P .. "dsh0l", boucle = true,  fin = 0.10 },

    saut    = { seq = P .. "jmp1",  boucle = false, fin = 0.07, tenir = true },
    chute   = { seq = P .. "jmp1",  boucle = false, fin = 0.14, tenir = true, depart = 0.8 },
    recep   = { seq = P .. "lan0",  boucle = false, fin = 0.05, suite = "neutre" },

    garde   = { seq = P .. "grd0",  boucle = true,  fin = 0.06, yeux = true },

}
local V_ESQUIVE = 650
local GARDE_MIN = 0.35
local DASH_SERVEUR = 0.65
local V_COURSE = 40
local V_REF_COURSE = 260
local V_REF_DASH = 420
local ctl = {}
E._Postures = ctl
E.POSTURE_NEUTRE_SEQ = ETATS.neutre.seq
E.POSTURE_ATTENTE_SEQ = ETATS.attente.seq

local FONDU_IDLE = 0.25

local function Sprint(ply)
    return math.max((ply:GetWalkSpeed() or 200) * 1.25, 290)
end

local function Suspendue(ply)
    if not actif:GetBool() or not ply:Alive() or ply:IsDormant() or ply:InVehicle() then return true end
    local mt = ply:GetMoveType()
    if mt == MOVETYPE_NOCLIP or mt == MOVETYPE_LADDER or mt == MOVETYPE_OBSERVER then return true end
    if ply:Crouching() then return true end
    -- LA POSTURE S'EFFACE (retour du 29/10/2026) : au sprint (Shift), la
    -- course de base du serveur ; au double saut, le flip de base ; pendant
    -- l'animation d'une autre technique, cette animation. Le corps du joueur
    -- est alors dessine tel quel.
    if ply:GetNWBool("IsSprinting", false) or ply:GetNWBool("Ark_DoubleJumping", false) then return true end
    if E.GesteAutreTechnique and E.GesteAutreTechnique(ply) then return true end
    return not (E.KunaiMainActif and E.KunaiMainActif(ply))
end

local DELAI_ATTENTE = 4
local function EnAttente(ply, c, t)
    local w = ply:GetActiveWeapon()
    if not IsValid(w) or string.sub(w:GetClass(), 1, 18) ~= "weapon_ark_minato_" then return false end
    return not (c.tCoup and t - c.tCoup < DELAI_ATTENTE)
end

local function Lire(st, t)
    return (t - st.t0) * st.rate + st.off
end

local function Lancer(ply, c, nom, rate, off, fin)
    local d = ETATS[nom]
    if d.depart and not off then
        local _, _, du = ARK_AA.ModelePourSeq(d.seq)
        off = (du or 0.5) * d.depart
    end
    if (c.etat == "neutre" or c.etat == "attente") and nom == "course" then fin = math.max(fin or d.fin, FONDU_IDLE) end
    local st = ARK_AA.JouerAnimLocale(ply, { seq = d.seq, rate = rate or 1, off = off or 0, boucle = true, fin = fin or d.fin, fout = 0.15,
                                             lacet = c.lacet, posture = nom })
    c.etat, c.st, c.tEtat = nom, st, CurTime()
    return st
end

local function Vitesse(st, rate, t)
    if math.abs(rate - st.rate) < 0.04 then return end
    st.off = Lire(st, t) - (t - st.t0) * rate
    st.rate = rate
end

local function Piloter(ply, t, dt)
    local c = ctl[ply]
    local st = ply.ArkAA_Anim
    if Suspendue(ply) then
        if c and st and st.posture then ARK_AA.SortirAnimLocale(ply, 0.15) end
        ctl[ply] = nil
        return
    end
    if not c then
        c = { lacet = ply:EyeAngles().y, sol = ply:OnGround(), tAir = 0 }
        ctl[ply] = c
    end
    local v = ply:GetVelocity()
    local v2 = v:Length2D()
    local sol = ply:OnGround()

    local dEtat = c.etat and ETATS[c.etat]
    local cible = (v2 > V_COURSE and not (dEtat and dEtat.yeux)) and math.deg(math.atan2(v.y, v.x)) or ply:EyeAngles().y
    c.lacet = math.ApproachAngle(c.lacet, cible, ((dEtat and dEtat.yeux) and 1440 or 720) * dt)

    if E.ProxyEtat and E.ProxyEtat(ply) then
        if IsValid(E.CorpsVisible and E.CorpsVisible(ply)) and st and st.posture then
            ply.ArkAA_Anim = nil
            c.etat, c.st = nil, nil
        end
        return
    end

    if st and not st.posture then
        c.tCoup = t
        if c.etat then
            c.etat, c.st = nil, nil
            st.lacet = c.lacet
            c.coup = st
        end
        if c.coup == st then
            local y = ply:EyeAngles().y
            st.lacet = math.ApproachAngle(st.lacet or y, y, 900 * dt)
            if math.abs(math.AngleDifference(st.lacet, y)) < 0.5 then st.lacet = nil c.coup = nil end
            c.lacet = st.lacet or y
        else
            c.lacet = ply:EyeAngles().y
        end

        if not st.boucle and st.duree and ARK_AA.CycleAnim then
            local cy = ARK_AA.CycleAnim(st, t)
            local reste = (1 - cy) * st.duree / math.max(st.rate or 1, 0.01)
            if reste <= math.max(st.fout or 0.2, 0.06) + dt then
                c.coup = nil
                -- en courant, le coup se termine seul sur la course du katana
                if not (sol and v2 > V_COURSE) then
                    local suite = sol and "neutre" or "chute"
                    Lancer(ply, c, suite, nil, nil, math.max(reste, suite == "neutre" and FONDU_IDLE or 0.12))
                end
                c.sol = sol
            end
        end
        return
    end
    if st and st ~= c.st then c.etat, c.st = nil, nil end
    if c.st and c.st.lacet then c.st.lacet = c.lacet end

    local etat = c.etat
    local d = etat and ETATS[etat]
    local fini = false
    if d and not d.boucle then
        local dur = c.st.duree or 1
        if d.tenir then
            if Lire(c.st, t) >= dur - 0.005 and c.st.rate > 0 then c.st.off, c.st.rate = dur - 0.005, 0 end
        else
            fini = Lire(c.st, t) >= dur - math.max(dt, 0.01) * 0.6
        end
    end

    if c.dashJusque then
        if t < c.dashJusque then c.sol, c.v2 = sol, v2 return end
        c.dashJusque, c.etat, c.st, etat = nil, nil, nil, nil
    end

    if v2 < V_ESQUIVE * 0.7 then c.tLent = t end
    if v2 > V_ESQUIVE and c.tLent and t - c.tLent < 0.25 and (sol or c.tAir < 0.25) then
        if st and st.posture then ARK_AA.SortirAnimLocale(ply, 0.08) end
        c.etat, c.st = nil, nil
        c.dashJusque = t + DASH_SERVEUR
        c.sol, c.v2, c.tAir = sol, v2, 0
        return
    end
    if not sol then
        c.tAir = c.tAir + dt
        if c.sol and v.z > 60 then
            Lancer(ply, c, "saut")
        elseif etat ~= "saut" and etat ~= "chute" and c.tAir > 0.12 then
            Lancer(ply, c, "chute")
        elseif not etat then
            Lancer(ply, c, "chute")
        end
    else
        local air = c.tAir
        c.tAir = 0
        -- 22/11/2026 : la parade de melee (Ark_ParadeActive), seule a lancer « garde », est retiree
        if etat == "garde" and t - c.tEtat < GARDE_MIN then
            if etat ~= "garde" then Lancer(ply, c, "garde") end
            c.sol = sol
            return
        end
        if etat == "garde" then Lancer(ply, c, v2 > V_COURSE and "course" or (EnAttente(ply, c, t) and "attente" or "neutre"), nil, nil, 0.12) etat = c.etat end
        if (etat == "saut" or etat == "chute") and air > 0.12 then
            if v2 > Sprint(ply) then Lancer(ply, c, "dash")
            elseif v2 > 150 then
                if st and st.posture then ARK_AA.SortirAnimLocale(ply, 0.12) end
                c.etat, c.st = nil, nil
            else Lancer(ply, c, "recep") end
        elseif v2 > Sprint(ply) then
            if etat ~= "dash" and etat ~= "dash0" then Lancer(ply, c, "dash0")
            elseif etat == "dash0" and fini then Lancer(ply, c, "dash") end
            if c.etat == "dash" then Vitesse(c.st, math.Clamp(v2 / V_REF_DASH, 0.8, 1.6), t) end
        elseif v2 > V_COURSE then
            -- LA COURSE SIMPLE EST CELLE DU KATANA (retour du 29/10/2026) : la
            -- posture se retire et le corps joue la marche de garde des lames
            -- (sh_movement_anims), comme au sprint.
            if etat == "recep" and not fini and v2 < 150 then

            elseif etat then
                if st and st.posture then ARK_AA.SortirAnimLocale(ply, 0.15) end
                c.etat, c.st = nil, nil
            end
        else
            if etat == "course" or etat == "dash" or etat == "dash0" then Lancer(ply, c, "arret")
            elseif etat == "arret" or etat == "recep" then
                if fini then Lancer(ply, c, EnAttente(ply, c, t) and "attente" or "neutre") end
            else
                local repos = EnAttente(ply, c, t) and "attente" or "neutre"
                if etat ~= repos then Lancer(ply, c, repos, nil, nil, FONDU_IDLE) end
            end
        end
    end
    c.sol, c.v2 = sol, v2
end

local tPrec
local vus = {}
hook.Add("Think", "ArkMin_Postures", function()
    if not ARK_AA or not ARK_AA.JouerAnimLocale then return end
    local t = CurTime()
    local dt = tPrec and math.Clamp(t - tPrec, 0, 0.1) or 0
    tPrec = t
    local mes = E._PosturesMesure
    local t0 = mes and SysTime()
    local n = 0

    for k in pairs(vus) do vus[k] = nil end
    for ply in pairs(E.MinatoActifs and E.MinatoActifs() or {}) do
        if IsValid(ply) and (ctl[ply] or (E.KunaiMainActif and E.KunaiMainActif(ply))) then
            vus[ply] = true
            Piloter(ply, t, dt)
            n = n + 1
        end
    end
    for ply in pairs(ctl) do
        if not vus[ply] and IsValid(ply) then
            Piloter(ply, t, dt)
            n = n + 1
        end
    end
    if mes and n > 0 then mes.n = mes.n + n mes.s = mes.s + SysTime() - t0 end
end)

hook.Add("EntityRemoved", "ArkMin_Postures", function(ent) ctl[ent] = nil end)


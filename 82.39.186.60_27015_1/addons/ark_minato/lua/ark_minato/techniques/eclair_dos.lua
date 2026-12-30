-- oink.industries
-- lua source: addons/ark_minato/lua/ark_minato/techniques/eclair_dos.lua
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
local C = "eclair_dos"
local CLE = "Minato_1_SpellD"

local M = "arkaia_hirai_minato_m1_"
local B = "arkaia_m_beaten_"
local ZONE_TP = {160, 120, 160}
local P1, K0 = "S_PL_SE_hit_punch_01", "S_PL_SE_hit_kick_00"
local THROW = "S_PL_SE_throw_katana_00"

local function Son(t, nom, qui) return {t, "son", choix = {nom}, qui = qui or "a"} end
local function Ajouter(dest, l)
    if type(l[2]) == "string" then dest[#dest + 1] = l else for _, e in ipairs(l) do dest[#dest + 1] = e end end
end

local function TpRepli(t, off)
    return {
        Son(t, "S_PL_SE_shunshin_02"), Son(t, "S_dash"), Son(t, "Minato_Jump_Vanish"),
        {t, "fx", nom = "MINATO_Depart", detache = true, qui = "a"},
        {t, "visible", v = false, qui = "a"},
        {t, "tp", off = off, qui = "a"},
        {t, "face", qui = "a"},
        {t, "stop", qui = "a"},
        {t + 0.02, "fx", nom = "MINATO_Arrivee", detache = true, qui = "a"},
        {t + 0.15, "visible", v = true, qui = "a"},
    }
end
local function ToucheRepli(n, son, reaction)
    return {
        {0, "degats", n = n, qui = "v"},
        {0, "son", choix = {son}, qui = "v"},
        {0, "secousse", n = 1, qui = "a"},
        {0, "anim", choix = {B .. reaction}, qui = "v"},
        {0, "regarde", qui = "v"},
    }
end

local function Definir(cle, cfg, fluide)
    local Tp, Touche = ARK_AA.MinatoTp, ARK_AA.MinatoTouche
    if not (Tp and Touche) then Tp, Touche, fluide = TpRepli, ToucheRepli, false end
    local deb = fluide and cfg.debut_anim or 0
    local function T(t) return math.max(t - deb, 0) end
    local off = {-cfg.distance_cm, 0, 0}
    local tp = fluide and 0 or cfg.t_tp
    local exec = {{0, "anim", choix = {M .. "2fou_cmb04d"}, rate = 1, debut = deb > 0 and deb or nil, fondu_entree = fluide and cfg.fondu_tp or nil, qui = "a"}}
    if fluide then Ajouter(exec, Tp(tp, off, true)) else Ajouter(exec, TpRepli(tp, off)) end
    Ajouter(exec, Son(T(cfg.t_swing), THROW))
    for _, h in ipairs({{T(cfg.t_main), "hitbox1", "RightHand"}, {T(cfg.t_pied), "hitbox2", "RightFoot"}}) do

        if fluide then
            Ajouter(exec, {{h[1] - 0.04, "glisse", off = off, duree = 0.04, qui = "a"}, {h[1] - 0.04, "face", qui = "a"}})
        else
            Ajouter(exec, {{h[1] - 0.04, "tp", off = off, qui = "a"}, {h[1] - 0.04, "face", qui = "a"}, {h[1] - 0.04, "stop", qui = "a"}})
        end
        Ajouter(exec, {h[1], "hitbox", id = h[2], os = h[3], duree = 0.15, zone = ZONE_TP, qui = "a"})
    end
    Ajouter(exec, {cfg.duree, "fin", qui = "a"})
    local TT = fluide and Touche or ToucheRepli
    -- chaque coup pose un micro-etourdissement (retour du 27/10/2026)
    local stun = tonumber(cfg.stun_duration) or 0
    local function AvecStun(actions)
        if stun > 0 then actions[#actions + 1] = {0, "etourdi", d = stun, qui = "v"} end
        return actions
    end
    ARK_AA.Coups[cle] = {
        fin = cfg.duree, exec = exec,
        ctx = {hitbox1 = AvecStun(TT(cfg.degats_main, P1, "stagger_belly")), hitbox2 = AvecStun(TT(cfg.degats_pied, K0, "stagger_belly"))},

        sans = {fin = 0.5, exec = {{0, "anim", choix = {M .. "2fou_cmb04d"}, rate = 1, debut = deb > 0 and deb or nil, qui = "a"}, Son(tp, "S_dash"),
            {tp, "fx", nom = "MINATO_Depart", detache = true, qui = "a"},
            {tp, "elan", dir = {1, 0, 0}, force = 2500, duree = 0.15, qui = "a"}, {0.5, "fin", qui = "a"}}},
    }
end

local function Construire(cfg)
    if not (ARK_AA and ARK_AA.Coups) then return false end
    local cle = CLE .. "_" .. tostring(cfg.degats_main) .. "_" .. tostring(cfg.degats_pied) .. "_" .. tostring(cfg.stun_duration)
    if not ARK_AA.Coups[cle] then Definir(cle, cfg, true) end
    if E.TP_AVANT and not ARK_AA.Coups[CLE .. "_avant"] then Definir(CLE .. "_avant", cfg, false) end
    return cle
end

local function Visible(ply)
    if not IsValid(ply) then return end
    ply:SetNoDraw(false)
    local a = ply:GetActiveWeapon()
    if IsValid(a) then a:SetNoDraw(false) end
end

E.Definir(C, {
    nom = "Éclair dans le dos",
    instructions = "Clic gauche : téléportation Hiraishin derrière la cible visée, puis coup (1 s)",
    gel = true,
    duree_max = 2,
    commun = {

        t_tp = 0.03, t_swing = 0.27, t_main = 0.40, t_pied = 0.75,
        debut_anim = 0.08, fondu_tp = 0.06,
        distance_cm = 100,

        -- portee : 15 m -> 25 m (retour du 29/10/2026)
        duree = 1.0, degats_main = 60, degats_pied = 90, cone = 20, portee = 2500 * 0.453,
        stun_duration = 0.35,
    },

    niveaux = { [1] = { chakra = 60, recharge = 35 } },
    Lancer = function(ctx)
        local ply, cfg = ctx.ply, ctx.cfg
        local cleCoup = Construire(cfg)
        if not cleCoup then ctx:Journal("ARK_AA absent") ctx:Fin("ARK_AA absent") return end
        ply.ArkMin_JidCoup = ctx.jid
        local cible = ctx:CibleVisee(cfg.cone, cfg.portee)

        ply.ArkAA_Cible = IsValid(cible) and {ent = cible, t = CurTime()} or nil
        local ok, inst = ARK_AA.Lancer(ply, (E.TP_AVANT and ARK_AA.Coups[CLE .. "_avant"]) and CLE .. "_avant" or cleCoup)
        ctx.inst = inst

        ctx:Journal("eclair_dos cible=%s ok=%s", IsValid(cible) and cible:Nick() or "aucune", tostring(ok))
        hook.Run(E.PREFIXE .. "_Debug", "ECLAIR_DOS cible=" .. (IsValid(cible) and cible:Nick() or "aucune"))
        ctx:Apres(cfg.duree, function(c) c:Fin("fini", true) end)
    end,
    Nettoyer = function(ctx, motif)
        if IsValid(ctx.ply) then ctx.ply.ArkMin_JidCoup = nil end

        if motif ~= "fini" then
            if ctx.inst then ctx.inst.annule = true end
            Visible(ctx.ply)
        end
    end,
})


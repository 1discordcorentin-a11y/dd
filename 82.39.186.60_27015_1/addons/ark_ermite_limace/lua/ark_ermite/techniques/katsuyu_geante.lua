-- oink.industries
-- lua source: addons/ark_ermite_limace/lua/ark_ermite/techniques/katsuyu_geante.lua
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

local E = ARK_ERMITE
local C = "katsuyu_geante"
local MODELE = "models/slayn/arkaia/arkaia_ermite_01/katsuyu_geante/arkaia_ermite_katsuyu_geante.mdl"

if SERVER then
    AddCSLuaFile("ark_ermite/donnees/katsuyu_geante_seq.lua")
    AddCSLuaFile("ark_ermite/donnees/katsuyu_geante_trajets.lua")
end
include("ark_ermite/donnees/katsuyu_geante_seq.lua")
include("ark_ermite/donnees/katsuyu_geante_trajets.lua")

if E.ANIMS_PROXY and not E.ANIMS_PROXY["arkaia_kuchi_katsuyu_brulure"] then
    E.ANIMS_PROXY["arkaia_kuchi_katsuyu_brulure"] = { duree = 1.0, boucle = true, haut = true,
        modele = "models/slayn/arkaia/arkaia_kuchi/anims/arkaia_kuchi_katsuyu.mdl" }
end

local FX = {

    fumee = "arkaia_invocation_fumee",
    cercle = "arkaia_invocation_cercle",
    impact = "arkaia_kuchi_gamabunta_c_impact_sol",

    globe = "arkaia_kuchi_katsuyu_geante_k_acide_goutte",

    paquet = "arkaia_kuchi_katsuyu_geante_k_acide_paquet",

    explosion_boss = "arkaia_kuchi_katsuyu_geante_explosion",

    poussiere = "arkaia_kuchi_katsuyu_geante_k_poussiere_sol",
    bave = "arkaia_kuchi_katsuyu_geante_k_acide_impact",
    flaque = "arkaia_kuchi_katsuyu_geante_k_acide_flaque",
    corps = "arkaia_kuchi_katsuyu_geante_k_acide_corps",

    explosion = "arkaia_kuchi_katsuyu_geante_k_acide_impact",
    goutte_sol = "arkaia_kuchi_katsuyu_geante_k_acide_flaque",

    doton = "arkaia_ermite_katsuyu_doton",
    doton_petit = "arkaia_ermite_katsuyu_doton_petit",

    onde = "arkaia_ermite_katsuyu_onde",
}

local BOUCHE, TETE, QUEUE, CRANE = 1, 4, 7, 10

local D = {
    code = C, nom = "Invocation : Katsuyu geante (pilotable)", modele = MODELE,
    pcf = { "arkaia_kuchi_gamabunta_commun", "arkaia_kuchi_katsuyu_geante_k", "arkaia_kuchi_katsuyu_geante", "arkaia_invocation_fumee", "arkaia_invocation_cercle",
            "arkaia_ermite_katsuyu_doton", "arkaia_kuchi_tsunade_talon" },
    fx = FX,
    sons = { "invocation.wav", "fumee.wav", "apparition_geant.wav", "brouillard.wav", "glisse.wav", "glisse_pas.wav", "saut.wav",
             "saut_b.wav", "arc.wav", "reception.wav", "roche.wav", "glisse_1.wav", "glisse_3.wav", "attaque.wav", "touche.wav", "touche_boss.wav", "depart.wav",
             "acide_tir_1.wav", "acide_tir_2.wav", "acide_sol.wav", "acide_flaque.wav",
             "traine_corps.wav", "traine_grain.wav", "impact_coup_1.wav", "impact_coup_2.wav", "impact_ecrase.wav",
             "impact_reception.wav" },
    seq = ARK_ERMITE_KATSUYU_GEANTE_SEQ or {},
    trajets = ARK_ERMITE_KATSUYU_GEANTE_TRAJETS,
    -- echelle fixe (dos a ~400 u, ~1 820 u de long) : la convar archivee de la copie de travail restait
    -- ecrite dans la config serveur ; le cadre lit D.echelle a defaut de convar.
    echelle = 1,
    -- forme geante : insaisissable et mode combat coupe pendant le pilotage (cadre pilotable)
    drapeau = "Ark_IsGiantSlug",
    -- boite reduite (26/10) : a 360 x 400 la forme geante ne trouvait de place que pour 17 joueurs
    -- sur 70 en ville ; le corps fait ~1 820 u, la boite n'en couvrait deja qu'une petite part.
    boite = { r = 120, h = 260 }, vue_h = 450, vitesse = 600, tourne = 200,
    camera = { haut = 520, recul = 2700, dessus = 580 },      -- reculee le 29/10/2026 (avant : recul 2100, dessus 480)
    bornes = { Vector(-1100, -1100, -60), Vector(1300, 1100, 1300) },
    crane = CRANE, regard = BOUCHE, selle_z = -4, os_tete = "bone06",
    segment = { TETE, BOUCHE },

    loco = { idle = "idle", course = "glisse", course_fin = "glisse_fin",
             seuils = { 40, 80 }, foulee = 720 },
    fondu = { defaut = 0.25, idle = 0.6, glisse = 0.35, glisse_fin = 0.3, apparition = 0, m1_1 = 0.25, m1_2 = 0.25, m1_3 = 0.25,
              acide = 0.25, saut = 0.15, coup = 0.2, mort = 0.25 },
    lacet_lisse = 0.12,
    ombre = true,
    apparition = { seq = "apparition", t_lanceur = 0.55, anim_lanceur = "arkaia_ermite_sumnj11_summon_start", vitesse_lanceur = 1.4,
                   fumee_cp = 11.7, fumee_haut = 0, son = "invocation.wav" },
    sauts = { sur_place = "saut", avant = "saut", recharge = 1.2 },
    mort = "mort",
    combo = { "m1_1", "m1_2", "m1_3" },
    techniques = { secondaire = "acide" },

    visee = { acide = { cone = 35, portee = 4000 } },
    recharges = { acide = 6 },

    actions = {

        apparition = { impact = 1.567 },
        saut = { impact = 0.967 },
        m1_1 = { touches = { { 0.78, 0.15 } }, action = 1.0, beat = "BellyStagger", gel = true },
        m1_2 = { touches = { { 0.17, 0.27 } }, action = 0.45, beat = "Spin", segment = { QUEUE, BOUCHE }, rayon = 140,
                 elan = { 0.05, 0.35, 450 }, contact = 0.85 },
        m1_3 = { impact = 0.50, gel = true },

        acide = { impact = 1.12, gel = true },
        mort = { gel = true },
    },

    sons_seq = {
        apparition = { { 0.0, "apparition_geant.wav" }, { 0.0, "brouillard.wav" }, { 1.56, "reception.wav" }, { 1.57, "impact_reception.wav" } },
        saut = { { 0.0, "saut.wav" }, { 0.02, "saut_b.wav" }, { 0.35, "arc.wav" }, { 0.96, "impact_reception.wav" } },
        m1_1 = { { 0.70, "attaque.wav" } },
        m1_2 = { { 0.10, "attaque.wav" } },
        m1_3 = { { 0.05, "saut.wav" }, { 0.50, "reception.wav" }, { 0.50, "impact_ecrase.wav" }, { 0.51, "roche.wav" } },
        acide = { { 0.05, "saut.wav" }, { 1.15, "reception.wav" }, { 1.15, "impact_ecrase.wav" }, { 1.16, "acide_tir_1.wav" }, { 1.17, "acide_tir_2.wav" }, { 1.25, "acide_sol.wav" } },
        mort = { { 0.3, "depart.wav" } },
    },
    commun = {
        -- FRAPPES AU SOL ELARGIES (26/10, Slayn : « il faut etre sous la limace pour prendre des
        -- degats ») : le corps fait ~1 820 u de long, l'ancienne reception touchait a 220 u du centre.
        rayon_segment = 300,
        zone_arrivee = 600, zone_m1_3 = 900, zone_reception = 800,

        boule_vitesse = 1250, boule_rayon = 90, boule_zone = 260, gouttes = 8, goutte_rayon = 16,

        cp_impact = 3.6, cp_globe = 13.0, cp_gouttelette = 0.9, cp_bave = 1.2, cp_explosion = 2.0, cp_goutte_sol = 0.5, cp_flaque = 2.5,
        cp_eclabousse = 1.2,

        zone_explosion = 850, cp_explosion_boss = 1.0, cp_explosion_bouts = 0.7,

        cp_poussiere = 2.0, cp_poussiere_arrivee = 1.6, cp_contact = 2.0,
        anneau_acide = 750, cp_flaque_anneau = 3.0, cp_flaque_centre = 4.2,
        acide_duree = 3.5, acide_periode = 0.5,
        pv = 1600,
        secousse = { 10, 25, 1.4, 3200 },

        secousse_coup = 0.5, secousse_m1_3 = 0.75, secousse_saut = 0.65, secousse_acide = 0.9,

        cp_onde_coup = 14.0, cp_onde_lourd = 18.0,
        doton_acide = true,
        doton_saut_bouts = true,
    },

    niveaux = {
        [1] = { chakra = 160, recharge = 120, duree = 25, plafond = 450,
                degats = { arrivee = 150, m1_1 = 60, m1_2 = 75, m1_3 = 90, acide = 75, acide_zone = 37, acide_corps = 6, goutte = 15, reception = 30 } },
        [2] = { chakra = 167, recharge = 115, duree = 25, plafond = 495,
                degats = { arrivee = 165, m1_1 = 66, m1_2 = 82, m1_3 = 99, acide = 82, acide_zone = 41, acide_corps = 7, goutte = 16, reception = 33 } },
        [3] = { chakra = 175, recharge = 110, duree = 25, plafond = 540,
                degats = { arrivee = 180, m1_1 = 72, m1_2 = 90, m1_3 = 108, acide = 90, acide_zone = 45, acide_corps = 7, goutte = 18, reception = 36 } },
        [4] = { chakra = 182, recharge = 105, duree = 25, plafond = 585,
                degats = { arrivee = 195, m1_1 = 78, m1_2 = 97, m1_3 = 117, acide = 97, acide_zone = 48, acide_corps = 8, goutte = 19, reception = 39 } },
        [5] = { chakra = 190, recharge = 100, duree = 25, plafond = 630,
                degats = { arrivee = 210, m1_1 = 84, m1_2 = 105, m1_3 = 126, acide = 105, acide_zone = 52, acide_corps = 8, goutte = 21, reception = 42 } },
    },
}

if SERVER then
    local S = E.Invoc
    local function Secousse(c, pos, k)
        local s = c.cfg.secousse
        util.ScreenShake(pos, s[1] * (k or 1), s[2], s[3], s[4] * c.ech)
    end

    local function Detruire(id)
        if id then net.Start(E.NET_FX) net.WriteUInt(3, 2) net.WriteUInt(id, 16) net.Broadcast() end
    end
    local function FxTemp(c, nom, pos, ang, duree, cp1)
        local id = c:Fx(nom, { pos = pos, ang = ang or angle_zero, duree = 0, libre = true, cp1 = cp1 })
        timer.Simple(duree, function()
            net.Start(E.NET_FX) net.WriteUInt(3, 2) net.WriteUInt(id, 16) net.Broadcast()
        end)
        return id
    end

    local OS_ACIDE = {
        { "ValveBiped.Bip01_Head1", 0.5, 4, 2 }, { "ValveBiped.Bip01_Spine4", 1, 6, 4 }, { "ValveBiped.Bip01_R_UpperArm", 1, 3.5, 2 },
        { "ValveBiped.Bip01_L_UpperArm", 1, 3.5, 2 }, { "ValveBiped.Bip01_R_Forearm", 1, 3, 2 }, { "ValveBiped.Bip01_L_Forearm", 1, 3, 2 },
        { "ValveBiped.Bip01_Spine2", 1, 6, 4 }, { "ValveBiped.Bip01_Pelvis", 1, 6, 4 }, { "ValveBiped.Bip01_R_Thigh", 1, 5.5, 2 },
        { "ValveBiped.Bip01_L_Thigh", 1, 5.5, 2 }, { "ValveBiped.Bip01_R_Calf", 1, 4, 2 }, { "ValveBiped.Bip01_L_Calf", 1, 4, 2 },
    }

    local ACIDE_K = 45.48 / 49.85
    local DECALS = { [2] = { Vector(0, 0, 0) }, [4] = { Vector(0, 0, 0) } }
    local BRULURE = "arkaia_kuchi_katsuyu_brulure"
    local DOULEUR_WOS = "toshi_arkaia_hitreact_poisoned"
    local T_REACTION = 1.0
    local function GesteNatif(ply, seq, boucle)
        net.Start(E.NET_ANIM)
            net.WriteEntity(ply) net.WriteString(seq or "") net.WriteBool(boucle and true or false) net.WriteFloat(1)
        net.SendPVS(ply:GetPos())
    end
    E._KgAcide = E._KgAcide or {}
    -- modes de banc de la copie de travail : toujours 0 sur le serveur (la convar pouvait couper les degats)
    local cvTest = { GetInt = function() return 0 end }
    local function Acide(c, cible)
        if not IsValid(cible) or not (cible:IsPlayer() or cible:IsNPC() or cible:IsNextBot()) then return end
        local cfg = c.cfg
        local a = E._KgAcide[cible]
        local now = CurTime()

        local function Poser(b)
            for _, id in ipairs(b.fx or {}) do Detruire(id) end
            b.fx, b.tfx = {}, CurTime()
            for _, o in ipairs(OS_ACIDE) do

                for _, d in ipairs(DECALS[o[4]]) do
                    b.fx[#b.fx + 1] = c:Fx(FX.corps, { ent = cible, attache = "osp:" .. o[1], pos = d * o[3], duree = 0, libre = true, cp1 = o[2] * ACIDE_K })
                end
            end
        end
        if a and a.fin > now then
            a.fin = now + cfg.acide_duree
            if now - (a.tfx or 0) > 2.4 then Poser(a) end
            return
        end
        a = { fin = now + cfg.acide_duree, c = c }
        E._KgAcide[cible] = a
        Poser(a)
        c:SonPos("acide_flaque.wav", cible:WorldSpaceCenter(), 80)
        if cible:IsPlayer() then
            timer.Simple(T_REACTION, function()
                local b = E._KgAcide[cible]
                if cvTest:GetInt() == 2 then return end
                if not (IsValid(cible) and cible:Alive() and b and b.fin > CurTime() + 0.2) then return end
                local sid = cible:LookupSequence(DOULEUR_WOS)
                if sid and sid >= 0 then
                    b.wos = true
                    local d = math.max(cible:SequenceDuration(sid), 0.3)
                    local function Relance()
                        local b2 = E._KgAcide[cible]
                        if not (IsValid(cible) and cible:Alive() and b2 and b2.fin > CurTime() + 0.1) then return end
                        GesteNatif(cible, DOULEUR_WOS, false)
                        timer.Create("ArkKg_Douleur_" .. cible:EntIndex(), d * 0.98, 1, Relance)
                    end
                    Relance()
                else
                    E.EtatAnim(cible, { seq = BRULURE, t0 = CurTime(), vitesse = 1, boucle = true, fin = 0.15, fout = 0.3, haut = true })
                    b.brule = true
                end
            end)
        end
        local nom = "ArkKg_Acide_" .. cible:EntIndex()
        timer.Create(nom, math.max(cfg.acide_periode, 0.05), 0, function()
            local b = E._KgAcide[cible]
            -- lanceur parti : l'acide s'arrete (sinon le monde devenait l'attaquant)
            if not IsValid(cible) or not b or CurTime() > b.fin + 0.01 or (cible:IsPlayer() and not cible:Alive())
                or not (b.c and IsValid(b.c.ply)) then
                timer.Remove(nom)
                E._KgAcide[cible] = nil
                for _, id in ipairs(b and b.fx or {}) do Detruire(id) end
                if IsValid(cible) and cible:IsPlayer() and b then
                    if b.wos then timer.Remove("ArkKg_Douleur_" .. cible:EntIndex()) GesteNatif(cible, "", false) end
                    if b.brule then
                        local st = cible[E.PREFIXE .. "_Etat"]
                        if st and st.anim and st.anim.seq == BRULURE then E.EtatAnim(cible, nil, 0.3) end
                    end
                end
                return
            end
            local cc = b.c
            if cvTest:GetInt() == 1 then return end
            local dmg = cc.cfg.degats.acide_corps
            local deja = cc.cumul[cible] or 0
            dmg = math.min(dmg, cc.cfg.plafond - deja)
            if dmg <= 0 then return end
            cc.cumul[cible] = deja + dmg
            local att = cc.ply
            local v0 = cible:GetVelocity()
            if cible:IsPlayer() and CombatDamage and CombatDamage.Apply then
                -- par le core : type et attribution du panel (jutsu_id) ; un TakeDamageInfo sur un joueur
                -- devenait un degat « physical » sans technique
                CombatDamage:Apply(cible, dmg, "jutsu", att, nil, nil, { jutsu_id = cc.jid })
            else
                local di = DamageInfo()
                di:SetDamage(dmg) di:SetAttacker(att) di:SetInflictor(att)
                di:SetDamageType(bit.bor(DMG_ACID, DMG_PREVENT_PHYSICS_FORCE))
                di:SetDamageForce(vector_origin)
                di:SetDamagePosition(cible:WorldSpaceCenter())
                cible:TakeDamageInfo(di)
            end
            if IsValid(cible) and (cible:IsPlayer() or cible:IsNPC()) then cible:SetVelocity(v0 - cible:GetVelocity()) end
            hook.Run(E.PREFIXE .. "_Degats", cc.ply, cible, dmg, C, "acide")
        end)
    end
    D.Acide = Acide

    D.SurTouche = function(c, e, seq, k, dir)
        c:Son("touche.wav", e, 85)
    end

    D.SurContact = function(c, seq, k, point, dir)
        local sol = S.Sol(point, { c.ply })
        FxTemp(c, FX.flaque, sol, Angle(0, dir:Angle().y, 0), 2.4, c.cfg.cp_contact * c.ech)

        FxTemp(c, FX.doton_petit, sol, Angle(0, dir:Angle().y, 0), 3.4)
        FxTemp(c, FX.onde, sol, Angle(0, dir:Angle().y, 0), 1.0, c.cfg.cp_onde_coup * c.ech)
        c:SonPos(seq == "m1_2" and "impact_coup_2.wav" or "impact_coup_1.wav", sol, 100)
        Secousse(c, sol, c.cfg.secousse_coup)
    end

    local function Doton(c, pos, lacet, petit)
        FxTemp(c, petit and FX.doton_petit or FX.doton, S.Sol(pos, { c.ply }), Angle(0, lacet or c.lacet, 0), 3.4)
    end
    local Goutte
    D.SurImpact = function(c, seq, def)
        local cfg, a = c.cfg, c.action
        local cle = seq .. "_" .. math.floor(a.t0 * 100)
        if seq == "m1_3" then

            local p = S.ImpactSol(c, S.Trajet(c, "m1_3", def.impact, BOUCHE), cfg.zone_m1_3, cfg.degats.m1_3, cle, "BlastedDown", nil, true)
            FxTemp(c, FX.flaque, p, Angle(0, c.lacet, 0), 2.4, cfg.cp_contact * c.ech)
            Doton(c, p, c.lacet)
            FxTemp(c, FX.onde, S.Sol(p, { c.ply }), Angle(0, c.lacet, 0), 1.0, cfg.cp_onde_lourd * c.ech)
            Secousse(c, p, cfg.secousse_m1_3)
        elseif seq == "apparition" then

            local tete = S.Trajet(c, "apparition", def.impact, BOUCHE) or c.ply:GetPos()

            local pt = S.ImpactSol(c, tete, cfg.zone_arrivee * 0.65, cfg.degats.arrivee, "arrivee", "BlastedDown", cfg.cp_impact * c.ech, true)
            local p = S.ImpactSol(c, c.ply:GetPos(), cfg.zone_arrivee, cfg.degats.arrivee, "arrivee", "BlastedDown", cfg.cp_impact * 1.3 * c.ech, true)

            c:SonPos("fumee.wav", p, 100)
            Secousse(c, pt, 1)
        elseif seq == "acide" then

            local centre = S.Sol(c.ply:GetPos(), { c.ply })
            local lac = c.lacet

            FxTemp(c, FX.flaque, centre, Angle(0, lac, 0), 3.6, cfg.cp_flaque_centre * c.ech)
            for i = 0, 15 do
                local ang = lac + i * 22.5 + 11.25
                local p = S.Sol(centre + Angle(0, ang, 0):Forward() * cfg.anneau_acide * c.ech, { c.ply })
                FxTemp(c, FX.flaque, p, Angle(0, ang, 0), 3.6, cfg.cp_flaque_anneau * c.ech)
            end

            if cfg.doton_acide then
                for _, col in ipairs({ BOUCHE, QUEUE }) do
                    local q = S.Trajet(c, "acide", def.impact, col)
                    if q then Doton(c, q, lac) end
                end
            end
            FxTemp(c, FX.onde, centre, Angle(0, lac, 0), 1.0, cfg.cp_onde_lourd * 1.3 * c.ech)
            Secousse(c, centre, cfg.secousse_acide)
            local cle = "acdz_" .. math.floor(a.t0 * 100)
            local n = 0
            if cvTest:GetInt() ~= 5 then
                for _, e in ipairs(c:Cibles(centre + Vector(0, 0, 40), cfg.zone_explosion * c.ech)) do
                    if S.Frapper(c, e, cfg.degats.acide, cle, cvTest:GetInt() ~= 4 and "BellyStagger" or nil, centre) then Acide(c, e) n = n + 1 end
                end
            end
            if cvTest:GetInt() ~= 3 then local nG = math.Clamp(math.floor(cfg.gouttes), 0, 24) for i = 1, nG do Goutte(c, centre + Angle(0, i * 360 / nG, 0):Forward() * 300 * c.ech, Vector(0, 0, 1), a.t0 + i) end end
        elseif seq == "saut" then

            local p = S.ImpactSol(c, c.ply:GetPos(), cfg.zone_reception, cfg.degats.reception, cle, "BellyStagger", nil, true)

            Doton(c, p, c.lacet)
            FxTemp(c, FX.onde, S.Sol(p, { c.ply }), Angle(0, c.lacet, 0), 1.0, cfg.cp_onde_lourd * c.ech)
            if cfg.doton_saut_bouts then
                for _, col in ipairs({ BOUCHE, QUEUE }) do
                    local q = S.Trajet(c, "saut", def.impact, col)
                    if q then Doton(c, q, c.lacet, true) end
                end
            end
            Secousse(c, p, cfg.secousse_saut)
        end
    end

    local G_GOUTTE = 15 * 900 / 100 * 19.87
    local V_GOUTTE = 300 * 30 / 100 * 19.87
    local function SolNormale(pos, filtre)
        local tr = util.TraceLine({ start = pos + Vector(0, 0, 120), endpos = pos - Vector(0, 0, 2000), filter = filtre, mask = MASK_SOLID_BRUSHONLY })
        return tr.Hit and tr.HitPos or pos, tr.Hit and tr.HitNormal or Vector(0, 0, 1)
    end

    local function AngFlaque(n, lacet)
        if n.z > 0.99 then return Angle(0, lacet or 0, 0) end
        local a = n:Angle()
        a:RotateAroundAxis(a:Right(), -90)
        return a
    end
    Goutte = function(c, depart, normale, t0)
        local cfg = c.cfg
        local ax = (normale or Vector(0, 0, 1)):GetNormalized()
        local a = ax:Angle()
        a:RotateAroundAxis(a:Right(), math.Rand(0, 60))
        a:RotateAroundAxis(ax, math.Rand(0, 360))
        local dir = a:Forward()
        local idGlobe
        local proj = E.Projectile({ lanceur = c.ply, pos = depart + ax * 30 * c.ech, dir = dir,

            vitesse = V_GOUTTE * math.Rand(0.35, 0.6) * c.ech, gravite = G_GOUTTE * c.ech,
            rayon = (cfg.goutte_rayon or 16) * c.ech, portee = 4000, duree = 2.0,
            SurImpact = function(ent, pos, n, cible)

                Detruire(idGlobe)
                local sol, ns = SolNormale(pos, { c.ply })
                FxTemp(c, FX.goutte_sol, sol, AngFlaque(ns, dir:Angle().y), 2.4, cfg.cp_goutte_sol * c.ech)
                if not c:Actif() then return end
                if IsValid(cible) then
                    if S.Frapper(c, cible, cfg.degats.goutte, "gtt_" .. math.floor(t0 * 100) .. "_" .. cible:EntIndex(), "BellyStagger", pos) then Acide(c, cible) end
                end
            end })

        if IsValid(proj) then idGlobe = c:Fx(FX.globe, { ent = proj, duree = 0, libre = true, cp1 = cfg.cp_gouttelette * c.ech }) end
    end
    D.SurTir = function(c, seq, def)
        local cfg, t0 = c.cfg, c.action.t0
        local depart = S.Trajet(c, seq, def.tir, BOUCHE) or (c.ply:GetPos() + Vector(0, 0, 400 * c.ech))

        local vis = c.action.cible
        local cible
        if IsValid(vis) and (not vis:IsPlayer() or vis:Alive()) then
            cible = vis:WorldSpaceCenter()
        else
            local src = c.ply:GetShootPos()
            local tr = util.TraceLine({ start = src, endpos = src + c.ply:GetAimVector() * 9000, filter = c.ply, mask = MASK_SHOT })
            cible = tr.HitPos + Vector(0, 0, cfg.boule_rayon * c.ech * 0.5)
        end

        local v = cfg.boule_vitesse * c.ech

        local dir0 = (cible - depart):GetNormalized()
        depart = depart + dir0 * (18 * cfg.cp_globe * c.ech)
        local T = depart:Distance(cible) / v
        local vise = cible
        local idGlobe
        local lacTir = (cible - depart):Angle().y
        if E.DebugActif and E.DebugActif() then c:Journal("acide : tir depuis %s vers %s (%s), vol %.2f s", tostring(depart), tostring(cible), IsValid(vis) and tostring(vis) or "point vise", T) end
        local proj = E.Projectile({ lanceur = c.ply, pos = depart, dir = (vise - depart):GetNormalized(), vitesse = v,
            rayon = cfg.boule_rayon * c.ech, portee = 9000, duree = 4, gravite = false,
            SurImpact = function(ent, pos, normale, cibleTouchee)
                Detruire(idGlobe)
                local sol, ns = SolNormale(pos, { c.ply })

                FxTemp(c, FX.flaque, sol, AngFlaque(ns, lacTir), 3.6, cfg.cp_flaque * c.ech)
                if IsValid(cibleTouchee) then FxTemp(c, FX.bave, pos, Angle(0, lacTir, 0), 1.4, cfg.cp_eclabousse * c.ech) end
                if not c:Actif() then return end
                c:SonPos("acide_sol.wav", pos, 95)
                local cle = "acd_" .. math.floor(t0 * 100)
                local m = cvTest:GetInt()
                local beat = m ~= 4 and "BellyStagger" or nil

                if m ~= 5 then
                    if IsValid(cibleTouchee) and S.Frapper(c, cibleTouchee, cfg.degats.acide, cle, beat, pos) then Acide(c, cibleTouchee) end
                    for _, e in ipairs(c:Cibles(sol + Vector(0, 0, 40), cfg.boule_zone * c.ech)) do
                        if e ~= cibleTouchee and S.Frapper(c, e, cfg.degats.acide_zone, cle .. "z", beat, pos) then Acide(c, e) end
                    end
                end
                if cvTest:GetInt() ~= 3 then for i = 1, cfg.gouttes do Goutte(c, sol, ns, t0 + i) end end
                if E.DebugActif and E.DebugActif() then c:Journal("acide : impact %s cible %s", tostring(pos), tostring(cibleTouchee)) end
            end,
        })
        if IsValid(proj) then idGlobe = c:Fx(FX.paquet, { ent = proj, duree = 0, libre = true, cp1 = cfg.cp_globe * c.ech }) end
        c.tTir = CurTime()
    end

    D.SurRenvoi = function(c, pos)
        local p = S.Sol(pos, { c.ply })
        sound.Play(E.CheminSon(C, "depart.wav"), p, 95, 100, 1)
        util.ScreenShake(p, 6, 20, 1.0, 2500 * c.ech)
    end
    hook.Add(E.PREFIXE .. "_Lance", "ArkKg_Secousse", function(ply, code)
        if code ~= C then return end
        timer.Simple(D.apparition.t_lanceur, function()
            if IsValid(ply) then util.ScreenShake(ply:GetPos(), 6, 20, 1.0, 2500) end
        end)
    end)
end

if CLIENT then
    local X_TETE = 760
    local SUIVEURS = { { "bone05", 591.1 }, { "bone04", 422.2 }, { "bone03", 253.3 }, { "bone02", 84.4 }, { "bone01", 0 },
                       { "body", 0 }, { "bone07", -84.4 }, { "bone08", -253.3 }, { "bone09", -422.2 }, { "bone10", -591.1 } }

    local PAS_HIST, N_HIST = 16, 140
    local DEMI_CORDE = 70
    local COURBURE_MAX = 30
    local MROT = Matrix()

    local function Point(o, s)
        local h, n = o.hist, o.n
        while o.ck < n do
            local p = h[((o.i - 2 - o.ck) % N_HIST) + 1]
            local d = o.cp:Distance(p)
            if o.cs + d >= s and d > 0.001 then
                return LerpVector((s - o.cs) / d, o.cp, p)
            end
            o.cs = o.cs + d
            o.cp = p
            o.ck = o.ck + 1
        end
        return o.cp - Angle(0, o.lacet_vieux or o.lacet, 0):Forward() * (s - o.cs)
    end

    -- variante de banc de la glisse : jamais active hors banc
    local cvV2 = { GetBool = function() return false end }
    local V3 = { course = D.loco.course, fondu = D.fondu, seuils = D.loco.seuils, foulee = D.loco.foulee, lacet_lisse = D.lacet_lisse }
    local modeV2 = false
    local function Mode()
        local v2 = cvV2:GetBool()
        if v2 == modeV2 then return end
        modeV2 = v2
        D.loco.course = v2 and "glisse_v2" or V3.course
        D.fondu = not v2 and V3.fondu or nil
        D.loco.seuils = not v2 and V3.seuils or nil
        D.loco.foulee = not v2 and V3.foulee or nil
        D.lacet_lisse = not v2 and V3.lacet_lisse or nil
    end
    local function CapV2(o, s)
        local h, n = o.hist, o.n
        while o.ck < n do
            local p = h[((o.i - 2 - o.ck) % N_HIST) + 1]
            local d = o.cp:Distance(p)
            if o.cs + d >= s and d > 0.001 then
                local dir = o.cp - p
                return math.deg(math.atan2(dir.y, dir.x))
            end
            o.cs = o.cs + d
            o.cp = p
            o.ck = o.ck + 1
        end
        return o.lacet_vieux or o.lacet
    end

    local function Construire(cs)
        local o = cs.ArkKgOnd
        if not o or o.w <= 0.001 then return end
        if not o.os then
            o.os = {}
            for _, b in ipairs(SUIVEURS) do
                local id = cs:LookupBone(b[1])
                if id then o.os[#o.os + 1] = { id, b[2] } end
            end
        end
        local ech, lac, w = o.ech, o.lacet, o.w
        local f = Angle(0, lac, 0):Forward()
        local org = cs:GetPos()

        local pP, yP, xP = Vector(o.tete.x, o.tete.y, org.z), lac, X_TETE
        o.ck, o.cp, o.cs = 0, o.tete, 0
        local cache = {}
        for _, b in ipairs(o.os) do
            local mat = cs:GetBoneMatrix(b[1])
            if mat then
                local base = org + f * (b[2] * ech)
                local decal = mat:GetTranslation() - base
                local p, lacP
                if cache[b[2]] then
                    p, lacP = cache[b[2]][1], cache[b[2]][2]
                else
                    local s = (X_TETE - b[2]) * ech
                    local lc
                    if modeV2 then
                        lc = CapV2(o, s)
                    else
                        local av = Point(o, math.max(s - DEMI_CORDE * ech, 0))
                        local ar = Point(o, s + DEMI_CORDE * ech)
                        local dir = av - ar
                        lc = (dir:Length2DSqr() > 1) and math.deg(math.atan2(dir.y, dir.x)) or yP
                    end
                    local lg = xP - b[2]
                    local borne = COURBURE_MAX * lg / 169
                    lacP = yP + math.Clamp(math.AngleDifference(lc, yP), -borne, borne)
                    p = pP - Angle(0, yP + 0.5 * math.AngleDifference(lacP, yP), 0):Forward() * (lg * ech)
                    pP, yP, xP = p, lacP, b[2]
                    cache[b[2]] = { p, lacP }
                end
                local dy = math.AngleDifference(lacP, lac) * w
                MROT:Identity()
                MROT:Rotate(Angle(0, dy, 0))
                decal:Rotate(Angle(0, dy, 0))
                local cible = LerpVector(w, base, Vector(p.x, p.y, org.z)) + decal
                local nm = MROT * mat
                nm:SetTranslation(cible)
                cs:SetBoneMatrix(b[1], nm)
            end
        end
    end
    D.ConstruireOs = Construire

    function E.KgOnduler(cs, seq, ech, dt)
        local o = cs.ArkKgOnd
        local lac = cs:GetAngles().y
        local tete = cs:GetPos() + Angle(0, lac, 0):Forward() * (X_TETE * ech)
        if not o then
            o = { hist = {}, n = 0, i = 1, w = 0, ech = ech, lacet = lac, tete = tete }
            cs.ArkKgOnd = o

            if not cs.ArkInvCadre then cs:AddCallback("BuildBonePositions", Construire) end
        end
        o.ech, o.lacet = ech, lac

        if tete:DistToSqr(o.tete) > (600 * ech) ^ 2 then o.n, o.i, o.lacet_vieux = 0, 1, lac end
        o.tete = tete
        local dernier = o.n > 0 and o.hist[((o.i - 2) % N_HIST) + 1]
        if not dernier or dernier:DistToSqr(tete) >= ((modeV2 and 12 or PAS_HIST) * ech) ^ 2 then
            if o.n == N_HIST then
                local vieux = o.hist[o.i]
                local suivant = o.hist[(o.i % N_HIST) + 1]
                local d = suivant - vieux
                o.lacet_vieux = math.deg(math.atan2(d.y, d.x))
            elseif o.n == 0 then
                o.lacet_vieux = lac
            end
            o.hist[o.i] = Vector(tete)
            o.i = (o.i % N_HIST) + 1
            o.n = math.min(o.n + 1, N_HIST)
        end
        local voulu = (seq == "glisse" or seq == "glisse_fin" or seq == "glisse_v2") and 1 or 0

        local rapide = voulu == 0 and seq ~= "idle"
        o.w = math.Approach(o.w, voulu, dt / (rapide and (modeV2 and 0.1 or 0.2) or (modeV2 and 0.3 or 0.35)))
    end

    local GLU = {
        boucle = "traine_corps.wav", vol_boucle = 0.78, pitch_boucle = { 86, 100 },
        nappe = "traine_grain.wav", vol_nappe = 0.6, pitch_nappe = { 82, 104 },
        squish = {},
        niveau = 75, niveau_squish = 75, vol_squish = { 0, 0 }, pitch_squish = { 100, 100 },
        intervalle = { 1, 1 }, v_pleine = 600, monte = 0.4, descend = 0.45,
    }
    local glus = {}
    E.KG_GLU = glus
    E.KG_GLU_DEF = GLU
    local function Couper(g)
        if g.b then g.b:Stop() g.b = nil end
        if g.n then g.n:Stop() g.n = nil end
    end
    local function Squish(ent, g, force)
        if #GLU.squish == 0 then return end

        if not g.sac or #g.sac == 0 then
            g.sac = {}
            for k = 1, #GLU.squish do g.sac[k] = k end
            for k = #g.sac, 2, -1 do local j = math.random(k) g.sac[k], g.sac[j] = g.sac[j], g.sac[k] end
            if g.sac[#g.sac] == g.dernier and #g.sac > 1 then g.sac[1], g.sac[#g.sac] = g.sac[#g.sac], g.sac[1] end
        end
        local i = table.remove(g.sac)
        g.dernier = i
        local f = E.CheminSon(C, GLU.squish[i])
        local p = math.random(GLU.pitch_squish[1], GLU.pitch_squish[2])
        local v = Lerp(math.Rand(0, 1), GLU.vol_squish[1], GLU.vol_squish[2]) * force
        ent:EmitSound(f, GLU.niveau_squish, p, v, CHAN_AUTO)
        hook.Run("ArkKg_GluSquish", ent, f, p, v)
    end
    local function Glisser(ply, cs, seq, dt)
        local ent = IsValid(ply) and ply or cs
        local t = CurTime()
        local g = glus[ent]
        if not g then
            g = { w = 0, v = 0, virage = 0, prochain = t + math.Rand(0.3, 0.8), graine = math.Rand(0, 100) }
            glus[ent] = g
        end
        g.vu = t
        local v
        if IsValid(ply) then
            v = ply:GetVelocity():Length2D()
        else
            local p = cs:GetPos()
            v = (g.pos and dt > 0) and (p - g.pos):Length2D() / dt or 0
            g.pos = p
        end
        g.v = Lerp(math.min(dt / 0.15, 1), g.v, v)
        local lac = cs:GetAngles().y
        local vl = (g.lac and dt > 0) and math.abs(math.AngleDifference(lac, g.lac)) / dt or 0
        g.lac = lac
        g.virage = Lerp(math.min(dt / 0.3, 1), g.virage, math.Clamp(vl / 90, 0, 1))
        local glisse = seq == "glisse" or seq == "glisse_fin" or seq == "glisse_v2"
        local cible = glisse and math.Clamp(g.v / GLU.v_pleine, 0, 1) or 0
        local avant = g.w
        if dt > 0 then g.w = math.Approach(g.w, cible, dt / (cible > g.w and GLU.monte or GLU.descend)) end

        if g.w < 0.01 then
            Couper(g)
            g.vb, g.vn = 0, 0
            return
        end
        if not g.b then
            g.b = CreateSound(ent, E.CheminSon(C, GLU.boucle))
            g.n = CreateSound(ent, E.CheminSon(C, GLU.nappe))
            g.b:SetSoundLevel(GLU.niveau)
            g.n:SetSoundLevel(GLU.niveau)
            g.b:PlayEx(0.01, GLU.pitch_boucle[1])
            g.n:PlayEx(0.01, GLU.pitch_nappe[1])
        end

        local l1, l2 = math.sin((t + g.graine) * 0.9), math.sin((t + g.graine) * 0.37 + 1.3)

        g.vb = GLU.vol_boucle * g.w ^ 0.7 * (0.9 + 0.1 * l1)
        g.vn = GLU.vol_nappe * g.w ^ 1.4 * (0.85 + 0.3 * g.virage) * (0.9 + 0.1 * l2)
        g.pb = Lerp(g.w, GLU.pitch_boucle[1], GLU.pitch_boucle[2]) + 3 * l2
        g.pn = Lerp(g.w, GLU.pitch_nappe[1], GLU.pitch_nappe[2]) - 2 * l1
        g.b:ChangeVolume(g.vb, 0)
        g.n:ChangeVolume(g.vn, 0)
        g.b:ChangePitch(g.pb, 0)
        g.n:ChangePitch(g.pn, 0)
        if #GLU.squish > 0 and glisse and cible > 0.25 and t >= g.prochain then
            Squish(ent, g, 0.6 + 0.4 * g.w)
            g.prochain = t + math.Rand(GLU.intervalle[1], GLU.intervalle[2]) / (1 + 0.8 * g.virage)
        end
    end

    hook.Add("Think", "ArkKg_GluNettoyage", function()
        if next(glus) == nil then return end
        local t = CurTime()
        for ent, g in pairs(glus) do
            if not IsValid(ent) or t - (g.vu or 0) > 0.3 then
                Couper(g)
                glus[ent] = nil
            end
        end
    end)

    local CAM0 = { haut = D.camera.haut, recul = D.camera.recul, dessus = D.camera.dessus }
    local CAM_COUP = { haut = D.camera.haut, recul = D.camera.recul - 800, dessus = D.camera.dessus + 150 }
    local COUPS = { m1_1 = true, m1_2 = true, m1_3 = true, acide = true }
    local wCam = 0
    local function Camera(seq)
        local coup = COUPS[seq] and true or false
        wCam = math.Approach(wCam, coup and 1 or 0, FrameTime() / (coup and 0.25 or 0.6))
        local k = wCam * wCam * (3 - 2 * wCam)
        for cle, v in pairs(CAM0) do D.camera[cle] = Lerp(k, v, CAM_COUP[cle]) end
    end
    D.SurModeleClient = function(ply, m, cs, seq, cycle)
        if ply == LocalPlayer() then Camera(seq) end
        Mode()
        E.KgOnduler(cs, seq, m.ech or 1, FrameTime())
        Glisser(ply, cs, seq, FrameTime())
    end
end

E.InvocationPilotable(D)

-- PLACE PLUS FACILE (26/10/2026, Slayn : « a chaque fois ca lui dit qu'il n'a pas de place »).
-- Le cadre veut la boite de la forme geante (r 180, h 400) libre a 4 u au-dessus des pieds : en
-- ville ou pres d'un mur, 17 joueurs sur 70 seulement l'avaient (mesure du 26/10). Faute de place
-- sur place, on cherche le coin libre le plus proche, au sol, a vue et a moins de 800 u ; le
-- lanceur y est porte APRES le paiement (sinon un lancer refuse faute de chakra deviendrait une
-- teleportation gratuite), puis le Lancer du cadre refait son propre test, le meme qu'ici.
if SERVER then
    local RAYONS, DIRECTIONS, ECART_Z = { 120, 240, 360, 480, 640, 800 }, 16, 96

    local function BoiteLibre(pos, r, h)
        local tr = util.TraceHull({ start = pos + Vector(0, 0, 4), endpos = pos + Vector(0, 0, 4),
            mins = Vector(-r, -r, 0), maxs = Vector(r, r, h), filter = player.GetAll(), mask = MASK_PLAYERSOLID_BRUSHONLY })
        return not (tr.StartSolid or tr.Hit)
    end

    local function CoinLibre(ply)
        local ech = D.echelle or 1
        local r, h = D.boite.r * ech, D.boite.h * ech
        local o = ply:GetPos()
        local oeil = o + Vector(0, 0, 40)
        for _, d in ipairs(RAYONS) do
            for i = 0, DIRECTIONS - 1 do
                local a = math.rad(i * 360 / DIRECTIONS)
                local x, y = o.x + math.cos(a) * d, o.y + math.sin(a) * d
                local sol = util.TraceLine({ start = Vector(x, y, o.z + ECART_Z), endpos = Vector(x, y, o.z - 240),
                    mask = MASK_PLAYERSOLID_BRUSHONLY })
                local p = sol.HitPos
                if sol.Hit and not sol.StartSolid and sol.HitNormal.z >= 0.7 and math.abs(p.z - o.z) <= ECART_Z then
                    local vue = util.TraceLine({ start = oeil, endpos = p + Vector(0, 0, 40), filter = player.GetAll(),
                        mask = MASK_PLAYERSOLID_BRUSHONLY })
                    if not vue.Hit and BoiteLibre(p, r, h) then return p end
                end
            end
        end
    end

    local def = E.Techniques[D.code]
    if def and not def.ArkPlaceOrig then
        local verifier, lancer = def.Verifier, def.Lancer
        def.ArkPlaceOrig = { verifier, lancer }
        def.Verifier = function(ply, cfg)
            ply.ArkGeanteCoin = nil
            local ok, motif = verifier(ply, cfg)
            if ok or motif ~= "pas de place" then return ok, motif end
            local p = CoinLibre(ply)
            if not p then return ok, motif end
            ply.ArkGeanteCoin = p
            return true
        end
        def.Lancer = function(ctx)
            local ply = ctx.ply
            local p = IsValid(ply) and ply.ArkGeanteCoin
            if p then
                ply.ArkGeanteCoin = nil
                ply:SetPos(p)
                ply:SetLocalVelocity(vector_origin)
            end
            return lancer(ctx)
        end
    end
end
-- FIN PLACE PLUS FACILE


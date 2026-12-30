-- oink.industries
-- lua source: addons/ark_trame/lua/ark_trame/techniques/souris.lua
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

local E = ARK_MATATABI
local C = "souris"
local PCF = "arkaia_matatabi_souris"
local U = 0.4524
local P = E.PREFIXE

local A = { lancer = "arkaia_matatabi_souris_lancer" }
local FX = {
    chakra = PCF .. "_chakra",
    queue = PCF .. "_queue",
    souris = PCF .. "_souris",
    impact = PCF .. "_impact",
    sol = PCF .. "_sol",
    eteinte = PCF .. "_eteinte",
    impact_gerbe = PCF .. "_impact_gerbe",
    eteinte_gerbe = PCF .. "_eteinte_gerbe",
    a_brulure = PCF .. "_a_brulure",
    b_eclat = PCF .. "_b_eclat",

    extinction = "arkaia_matatabi_souris_x_extinction",
    b_eclair = PCF .. "_b_eclair",
}
local S = { touche = "s_firehit.wav", feu = "s_fire.wav",
    eteinte = "s_fire_doux.wav" }

E.SOURIS_IMPACT = E.SOURIS_IMPACT or "A"
local OS_BRULURE = { "ValveBiped.Bip01_Spine2", "ValveBiped.Bip01_Pelvis", "ValveBiped.Bip01_L_UpperArm", "ValveBiped.Bip01_R_Thigh" }

local TIRS = {
    { img = 9, dec = Vector(46.4, 0.0, 143.9) },
    { img = 10, dec = Vector(38.3, 38.6, 143.9) },
    { img = 10, dec = Vector(38.3, -36.5, 143.9) },
}

local function SonEn(pos, f)
    local ch = E.CheminSon(C, f)
    sound.Play(ch, pos, 80, 100, 1)
    hook.Run(P .. "_Son", game.GetWorld(), ch, "jouer")
end

game.AddParticles("particles/arkaia_matatabi_souris_x.pcf")

E.Definir(C, {
    nom = "Yugito : souris de feu bleu",
    pcf = PCF,
    systemes = { FX.chakra, FX.queue, FX.souris, FX.impact, FX.sol, FX.eteinte, FX.impact_gerbe, FX.eteinte_gerbe, FX.a_brulure, FX.b_eclat, FX.b_eclair, FX.extinction },
    sons = { S.touche, S.feu, S.eteinte, "s_pl_se_swing_midium_00.wav", "s_pl_se_throw_fire_00.wav" },
    modeles = { "models/slayn/arkaia/arkaia_matatabi/anims/arkaia_matatabi_souris.mdl" },
    gel = true,
    au_sol = true,
    duree_max = 8,
    commun = {
        chakra = 35, recharge = 25,
        echelle = 45.24 / 49.85,
        degats = 100,
        vitesse = 45 * 30 * U * 1.5,

        gravite = 0,
        rayon_monde = 0,
        guidage = 0.1, cone = 25,
        alea_vitesse = 1, roulis = 30,
        brulure_duree = 1.5,
        coller = 0.2,

        autolock_cone = 35, autolock_portee = 2036, virage = 270, poursuite = 1.3,

        portee_max = 2036, fondu = 0.4,
        rayon = 20 * U,
        vie = 4.5,
        sol_vie = 70 / 30,
        portee_cible = 1500,

        chakra_duree = 0.33,
    },
    niveaux = {
        [1] = { degats = 100 }, [2] = { degats = 110, chakra = 38, recharge = 23 }, [3] = { degats = 120, chakra = 40, recharge = 22 },
        [4] = { degats = 130, chakra = 42, recharge = 20 }, [5] = { degats = 140, chakra = 45, recharge = 18 },
    },

    Lancer = function(c)
        local cfg, ply = c.cfg, c.ply
        c:Geler(true)

        local duree = c:Anim(A.lancer, false, 1, { fin = 0.15 })
        c:Fx(FX.queue, { ent = ply, duree = duree + 0.1 })
        local cible = c:CibleVisee(cfg.autolock_cone, cfg.autolock_portee)
        c.restants = #TIRS
        for k, t in ipairs(TIRS) do
            c:Apres(t.img / 30, function(cc) cc.def.Tir(cc, t, cible, k) end)
        end
        c.t_fin_anim = CurTime() + duree
        c:Apres(duree, function(cc) cc:Geler(false) end)
    end,

    Tir = function(c, t, cible, k)
        local cfg, ply = c.cfg, c.ply
        local yaw = Angle(0, ply:EyeAngles().y, 0)
        local av, ga = yaw:Forward(), -yaw:Right()
        local depart = ply:GetPos() + (av * t.dec.x + ga * t.dec.y + Vector(0, 0, t.dec.z)) * U

        local vit = cfg.vitesse * (1 - math.Rand(0, cfg.alea_vitesse * 0.5))

        local dir = IsValid(cible) and av or ply:GetAimVector()
        local s = E.Souris({
            lanceur = ply, pos = depart, dir = dir, vitesse = vit, verrou = IsValid(cible), virage = cfg.virage, poursuite = cfg.poursuite,
            origine = ply:GetPos(), portee_max = cfg.portee_max, extinction = FX.extinction, fondu = cfg.fondu, roulis = math.Rand(-cfg.roulis, cfg.roulis), gravite = cfg.gravite, guidage = cfg.guidage,
            cone = cfg.cone, cible = cible, rayon = cfg.rayon, rayon_monde = cfg.rayon_monde, duree = cfg.vie,
            coller = (E.SOURIS_IMPACT == "B") and cfg.coller or nil, fx = FX.souris, cp1 = c.echelle,
            SurImpact = function(ent, pos, normale, touche, dir)
                c.def.Impact(c, pos, normale, touche, dir)
            end,
        })
        if not IsValid(s) then c.def.Fini(c) end
    end,

    Impact = function(c, pos, normale, touche, dir)
        local cfg = c.cfg
        c.dernier_contact = pos
        local lacet = Angle(0, dir:Angle().y, 0)
        if IsValid(touche) and (touche:IsPlayer() or touche:IsNPC() or touche:IsNextBot()) then
            c.def.Brulure(c, touche, lacet)
            c.def.Fini(c)
        elseif normale and normale.z >= 0.7 then
            c.def.FeuAuSol(c, pos, lacet)
        elseif normale then
            c:Fx(FX.impact, { pos = pos, ang = lacet, duree = 2.0, libre = true })
            c:Fx(FX.impact_gerbe, { pos = pos, ang = lacet, duree = 1.5, libre = true })
            SonEn(pos, S.touche) SonEn(pos, S.feu)
            c.def.Fini(c)
        else
            SonEn(pos, S.eteinte)
            c.def.Fini(c)
        end
    end,

    Brulure = function(c, cible, lacet, eteinte)
        local cfg = c.cfg
        local v = (not eteinte) and E.SOURIS_IMPACT or nil
        if v == "A" then

            c:Fx(FX.eteinte, { ent = cible, duree = 2.0, libre = true })
            c:Fx(FX.eteinte_gerbe, { pos = cible:GetPos(), ang = lacet or angle_zero, duree = 1.5, libre = true })
            for _, os in ipairs(OS_BRULURE) do
                c:Fx(FX.a_brulure, { ent = cible, attache = "osp:" .. os, pos = vector_origin, duree = cfg.brulure_duree, libre = true })
            end
        elseif v == "B" then

            c:Fx(FX.impact, { ent = cible, duree = 2.0, libre = true })
            local pc = c.dernier_contact or cible:WorldSpaceCenter()
            c:Fx(FX.b_eclat, { pos = pc, ang = lacet or angle_zero, duree = 1.5, libre = true })
            c:Fx(FX.b_eclair, { pos = pc, ang = lacet or angle_zero, duree = 0.6, libre = true })
        else
            c:Fx(eteinte and FX.eteinte or FX.impact, { ent = cible, duree = 2.0, libre = true })
            c:Fx(eteinte and FX.eteinte_gerbe or FX.impact_gerbe, { pos = cible:GetPos(), ang = lacet or angle_zero, duree = 1.5, libre = true })
        end
        SonEn(cible:WorldSpaceCenter(), S.touche) SonEn(cible:WorldSpaceCenter(), S.feu)
        c:Toucher(cible, { degats = cfg.degats, cle = "souris" })
    end,

    FeuAuSol = function(c, pos, lacet)
        local cfg = c.cfg
        local tr = util.TraceLine({ start = pos + Vector(0, 0, 8), endpos = pos - Vector(0, 0, 32), mask = MASK_SOLID_BRUSHONLY })
        local sol = tr.Hit and tr.HitPos or pos
        local id = c:Fx(FX.sol, { pos = sol, ang = lacet, boucle = true, duree = cfg.sol_vie + 0.05 })
        local fin = CurTime() + cfg.sol_vie
        local nom = P .. "_FeuSol_" .. c.ply:EntIndex() .. "_" .. c.cast .. "_" .. math.floor(sol.x) .. "_" .. math.floor(sol.y)
        local function Eteindre(touche)
            timer.Remove(nom)
            c:FxStop(id, true)
            if IsValid(touche) then
                c.def.Brulure(c, touche, lacet, true)
            else
                c:Fx(FX.eteinte, { pos = sol, ang = lacet, duree = 2.0, libre = true })
                c:Fx(FX.eteinte_gerbe, { pos = sol, ang = lacet, duree = 1.5, libre = true })
                SonEn(sol, S.touche) SonEn(sol, S.feu)
            end
            c.def.Fini(c)
        end
        timer.Create(nom, 0.1, 0, function()
            if not IsValid(c.ply) or c.fini then timer.Remove(nom) return end
            if CurTime() >= fin then Eteindre(nil) return end
            for _, e in ipairs(c:Cibles(sol + Vector(0, 0, 20), cfg.rayon + 24)) do
                local d = e:GetPos() - sol
                if math.abs(d.z) < 40 and Vector(d.x, d.y, 0):Length() <= cfg.rayon + 16 then Eteindre(e) return end
            end
        end)
    end,

    Fini = function(c)
        c.restants = (c.restants or 1) - 1
        if c.restants <= 0 then
            c:Apres(math.max(0.15, (c.t_fin_anim or 0) - CurTime()), function(cc) cc:Fin("fin", true) end)
        end
    end,
})

E.PROXY_TENIR_FIN = E.PROXY_TENIR_FIN or {}
E.PROXY_TENIR_FIN[A.lancer] = 0.4


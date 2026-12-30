-- oink.industries
-- lua source: addons/ark_trame/lua/ark_trame/techniques/assaut.lua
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
local C = "assaut"
local PCF = "arkaia_matatabi_assaut"
local U = 0.4524
local P = E.PREFIXE

local A = {
    saisie = "arkaia_matatabi_assaut_saisie",
    assaut = "arkaia_matatabi_assaut_assaut",
    victime = "arkaia_matatabi_assaut_victime",
    dxn0 = "arkaia_matatabi_assaut_dxn0",

    y_tombe = "arkaia_matatabi_assaut_y_tombe", y_reception = "arkaia_matatabi_assaut_y_reception",
    v_tombe = "arkaia_matatabi_assaut_v_tombe", v_impact = "arkaia_matatabi_assaut_v_impact",
    v_releve = "arkaia_matatabi_assaut_v_releve",
}

E.PROXY_TENIR_FIN = E.PROXY_TENIR_FIN or {}
E.PROXY_TENIR_FIN[A.y_reception] = 0.35
E.PROXY_TENIR_FIN[A.dxn0] = 0.2
E.PROXY_TENIR_FIN[A.y_tombe] = 0.3
E.PROXY_TENIR_FIN[A.v_tombe] = 0.3
E.PROXY_TENIR_FIN[A.v_impact] = 0.3

-- la camera suit le corps, lanceur comme victime (cl_proxy_anim.lua)
E.CameraSuitCorps = E.CameraSuitCorps or {}
for _, seq in pairs(A) do E.CameraSuitCorps[seq] = true end

local IMG_CHUTE = 87

local DIST_DERRIERE = 60
local ECART_CONTOURNEMENT = 90
local function PositionDerriere(ply, cible, cv, axe)
    local mins, maxs = ply:GetHull()
    local filtre = { ply, cible }
    local function Essai(dir)
        local p = cv + dir * DIST_DERRIERE
        local tr = util.TraceHull({ start = p + Vector(0, 0, 48), endpos = p - Vector(0, 0, 96), mins = mins, maxs = maxs,
                                    mask = MASK_PLAYERSOLID, filter = filtre })
        if tr.StartSolid or not tr.Hit or tr.HitNormal.z < 0.7 then return nil end
        local q = tr.HitPos + Vector(0, 0, 1)
        if math.abs(q.z - cv.z) > 48 then return nil end
        local libre = util.TraceHull({ start = q, endpos = q + Vector(0, 0, 1), mins = mins, maxs = maxs,
                                       mask = MASK_PLAYERSOLID, filter = filtre })
        if libre.StartSolid or libre.Hit then return nil end
        local vue = util.TraceLine({ start = cv + Vector(0, 0, 36), endpos = q + Vector(0, 0, 36),
                                     mask = MASK_SOLID, filter = filtre })
        if vue.Hit then return nil end
        return q
    end
    local y0 = (-axe):Angle().y
    for _, da in ipairs({ 0, 30, -30, 60, -60, 90, -90, 120, -120, 150, -150, 180 }) do
        local q = Essai(Angle(0, y0 + da, 0):Forward())
        if q then return q, da end
    end
    return nil
end
local function GlisserDerriere(c, ply, a, b, cv, yaw, duree)
    local droite = yaw:Right()
    local milieu = (a + b) * 0.5
    local sgn = ((milieu + droite * 60) - cv):Length2D() >= ((milieu - droite * 60) - cv):Length2D() and 1 or -1
    local ctrl = milieu + droite * (ECART_CONTOURNEMENT * sgn)
    local y0 = yaw.y
    local dy = math.AngleDifference((cv - b):Angle().y, y0)
    local t0, nom = CurTime(), P .. "_Derriere_" .. ply:EntIndex() .. "_" .. tostring(c.cast)
    c.timers[#c.timers + 1] = nom
    timer.Create(nom, 0, 0, function()
        if not IsValid(ply) or c.fini then timer.Remove(nom) return end
        local x = math.Clamp((CurTime() - t0) / duree, 0, 1)
        local u = x * x * (3 - 2 * x)
        if x >= 1 then
            c.vitesse = nil
            ply:SetPos(b)
            ply:SetLocalVelocity(vector_origin)
            ply:SetEyeAngles(Angle(0, y0 + dy, 0))
            timer.Remove(nom)
            return
        end
        local d = ((ctrl - a) * (2 * (1 - u)) + (b - ctrl) * (2 * u)) * (6 * x * (1 - x) / duree)
        c.vitesse = { x = d.x, y = d.y }
        ply:SetEyeAngles(Angle(0, y0 + dy * u, 0))
    end)
end
local VICTIME_XY_CHUTE = { 0.1, 79.3 }
local FX_SOL = "arkaia_matatabi_assaut_sol"
local IMG_VICTIME_LIBRE = 95

local VICTIME_XY_FIN = { -96.2, -0.1 }
local FX = {
    queues_a = PCF .. "_queues_a", queues_b = PCF .. "_queues_b", queues_c = PCF .. "_queues_c", souffle = PCF .. "_souffle",
    air = PCF .. "_air", tourbillon = PCF .. "_tourbillon", colonne = PCF .. "_colonne",
    chakra = PCF .. "_chakra",

    coup = PCF .. "_coup", coup_fort = PCF .. "_coup_fort",
}

local COUPS = { { 41, "coup", 0.15 }, { 48, "coup", 0.15 }, { 57, "coup", 0.15 }, { 86, "coup_fort", 0.55 } }

local IMG_CONTACT_FINAL = 86
local AVANCE_ECLAT_FINAL = 0.055
local DECALAGE_SONS_FINAL = { ["s_pl_se_swing_revs_00.wav"] = 84, ["s_pl_se_hit_fire_00.wav"] = 86 }
local OS_COUP = "osv:ValveBiped.Bip01_Spine2"

local GRIFFES = "models/slayn/arkaia/arkaia_matatabi/assaut/arkaia_matatabi_assaut_griffes.mdl"

local AURAS = {
    { 22, "_aa_a", -46, 2, 41 }, { 27, "_aa_a", -53, 5, 52 }, { 48, "_aa_a", 69, -39, 198 }, { 80, "_aa_a", 27, -29, 357 },
    { 27, "_aa_b", -53, 5, 52 }, { 34, "_aa_b", -37, -7, 60 }, { 66, "_aa_b", 110, -49, 425 }, { 83, "_aa_b", 20, -29, 352 },
    { 25, "_aa_c", -51, 12, 53 }, { 29, "_aa_c", -52, -2, 52 }, { 57, "_aa_c", -61, 29, 204 }, { 66, "_aa_c", 110, -49, 425 },
    { 84, "_aa_c", 17, -29, 351 },
}
local IMG_COUPE = 39
game.AddParticles("particles/" .. FX.chakra .. ".pcf")

game.AddParticles("particles/arkaia_matatabi_assaut_roches.pcf")
local FX_SOL_ROCHES = "arkaia_matatabi_assaut_roches"
local FX_RECEPTION = "arkaia_matatabi_assaut_reception"
local DECALAGE_VICTIME = 67.2

E.Definir(C, {
    nom = "Yugito : assaut du chat",
    pcf = PCF,
    systemes = { FX.queues_a, FX.queues_b, FX.queues_c, FX.souffle, FX.colonne, FX.air, FX.tourbillon, FX.chakra,
                 PCF .. "_aa_a", PCF .. "_aa_b", PCF .. "_aa_c", FX.coup, FX.coup_fort, "arkaia_matatabi_assaut_sol", "arkaia_matatabi_assaut_roches", "arkaia_matatabi_assaut_reception" },
    sons = { "s_pl_se_hit_explosion_01.wav", "s_pl_se_throw_fire_00.wav", "s_pl_se_swing_midium_02.wav", "s_pl_se_swing_revs_00.wav", "s_pl_se_hit_fire_00.wav",
             "s_pl_se_swing_small_00.wav", "s_hit_s.wav", "s_feule_assaut.wav" },
    modeles = { "models/slayn/arkaia/arkaia_matatabi/anims/arkaia_matatabi_assaut.mdl", GRIFFES },
    gel = true,
    au_sol = true,
    duree_max = 6,
    commun = {
        chakra = 125, recharge = 80,
        echelle = 45.24 / 49.85,
        degats = 300,
        img_saisie = 10, portee = 90, cone = 40,

        vitesse = 1.5,

        img = { tourbillon = 18, colonne = 19, souffle = 21, chakra = 21, queues_a = 21, queues_b = 39, queues_c = 69, air = 85,
                touche = 95, chakra_fin = 102 },
        fin_queues = { queues_a = 36, queues_b = 66, queues_c = 104 },

        retires = { colonne = true, souffle = true },
    },
    niveaux = {
        [1] = { degats = 300 }, [2] = { degats = 330, chakra = 131, recharge = 76 }, [3] = { degats = 360, chakra = 137, recharge = 72 },
        [4] = { degats = 390, chakra = 144, recharge = 69 }, [5] = { degats = 420, chakra = 150, recharge = 65 },
    },

    Lancer = function(c)
        local cfg, ply = c.cfg, c.ply
        c:Geler(true)
        local V = cfg.vitesse or 1
        local d0 = c:Anim(A.saisie, false, V, { fin = 0.12 })
        c:Apres(cfg.img_saisie / 30 / V, function(cc)
            local cible = cc:CibleVisee(cfg.cone, cfg.portee + 40)
            -- Un joueur protege (mode staff, immunise, autre monde...) n'est pas saisi : l'Assaut rate (audit S18-04).
            if IsValid(cible) and cible:GetPos():Distance(cc.ply:GetPos()) <= cfg.portee + 30 and cible:IsPlayer()
                and not E.Protege(cible, cc.ply, cc.jid, cfg.duree_max) then
                cc.def.Assaut(cc, cible)
            else
                cc:Apres(math.max(0.05, d0 - cfg.img_saisie / 30 / V), function(c2) c2:Fin("rate", true) end)
            end
        end)
    end,

    Assaut = function(c, cible)
        local cfg, ply = c.cfg, c.ply

        for _, r in ipairs(E.SONS_ANIMS[A.assaut] or {}) do
            local img = DECALAGE_SONS_FINAL[r.son]
            if img then r.t = img / 30 end
        end
        local V = cfg.vitesse or 1
        local yaw = Angle(0, ply:EyeAngles().y, 0)
        local base = ply:GetPos()

        local function D(seq, d) return E.ANIMS_PROXY[seq] and E.ANIMS_PROXY[seq].duree or d end
        local dvt, dvi, dr = D(A.v_tombe, 0.7667), D(A.v_impact, 0.8), D(A.v_releve, 0.5333)
        local dv = IMG_CHUTE / 30 / V + dvt
        local dv_tot = dv + dvi
        local ancre_v = base + yaw:Forward() * DECALAGE_VICTIME
        -- PLACE LIBRE (audit S18-04) : la victime n'est posee devant le lanceur que si la place est libre et vue du
        -- lanceur ; sinon (mur, plafond bas, autre cote d'une cloison) elle reste ou elle est, au lieu d'y rester coincee.
        local bas, haut = cible:OBBMins(), cible:OBBMaxs()
        local libre = util.TraceHull({ start = ancre_v, endpos = ancre_v, mins = bas, maxs = haut, mask = MASK_PLAYERSOLID, filter = { ply, cible } })
        local vue = util.TraceLine({ start = base + Vector(0, 0, 40), endpos = ancre_v + Vector(0, 0, 40), mask = MASK_SOLID_BRUSHONLY })
        if libre.StartSolid or libre.Hit or vue.Hit then
            ancre_v = cible:GetPos()
        else
            cible:SetPos(ancre_v)
        end
        cible:SetVelocity(-cible:GetVelocity())
        E.Immobiliser(cible, dv_tot + dr, ply, c.jid)
        cible[P .. "_ReacFin"] = CurTime() + dv_tot + dr
        local jeton = (cible[P .. "_ReacJeton"] or 0) + 1
        cible[P .. "_ReacJeton"] = jeton
        E.EtatAnim(cible, { seq = A.victime, t0 = CurTime(), vitesse = V, boucle = false, fin = 0.05, fout = 0, haut = false,
                            lacet = yaw.y, ancre = ancre_v })
        local duree = c:Anim(A.assaut, false, V, { fin = 0.08 })
        c:Son("s_feule_assaut.wav", ply, 90)

        local function A_(img, fn) c:Apres(img / 30 / V, fn) end
        local function Libre(nom, d) return function(cc) cc:Fx(nom, { pos = base, ang = yaw, duree = d, libre = true }) end end
        A_(cfg.img.tourbillon, Libre(FX.tourbillon, 1.0))
        if not cfg.retires.colonne then A_(cfg.img.colonne, Libre(FX.colonne, 1.0)) end
        if not cfg.retires.souffle then A_(cfg.img.souffle, Libre(FX.souffle, 1.0)) end

        local id_chakra
        A_(cfg.img.chakra, function(cc)
            id_chakra = cc:Fx(FX.chakra, { attache = "osv:ValveBiped.Bip01_Pelvis", duree = (cfg.img.chakra_fin - cfg.img.chakra) / 30 / V })
        end)

        local id_queues_c
        local fin_y
        local haut_air = {}
        for cle, f in pairs(cfg.fin_queues) do
            if cle == "queues_c" then
                A_(cfg.img[cle], function(cc)
                    id_queues_c = cc:Fx(FX[cle], { pos = base, ang = yaw, duree = (f - cfg.img[cle]) / 30 / V + 0.2 })
                end)
            else
                A_(cfg.img[cle], Libre(FX[cle], (f - cfg.img[cle]) / 30 / V + 0.2))
            end
        end

        local avant_coupe = {}
        local fwd, droite = yaw:Forward(), yaw:Right()
        for _, a in ipairs(AURAS) do
            local img, suf, av, ga, ha = a[1], a[2], a[3], a[4], a[5]
            A_(img, function(cc)
                local pos = base + fwd * av - droite * ga + Vector(0, 0, ha)
                if img < IMG_COUPE then
                    avant_coupe[#avant_coupe + 1] = cc:Fx(PCF .. suf, { pos = pos, ang = yaw, duree = 2.0 / V })
                else

                    haut_air[#haut_air + 1] = cc:Fx(PCF .. suf, { pos = pos, ang = yaw, duree = 2.0 / V })
                end
            end)
        end
        A_(IMG_COUPE, function(cc) for _, id in ipairs(avant_coupe) do cc:FxStop(id, true) end end)
        A_(cfg.img.air, function(cc) haut_air[#haut_air + 1] = cc:Fx(FX.air, { pos = base, ang = yaw, duree = 1.6 / V }) end)

        for k, cp in ipairs(COUPS) do
            local img, fx, part = cp[1], cp[2], cp[3]
            local final = img == IMG_CONTACT_FINAL

            if final then
                c:Apres(math.max(0, img / 30 / V - AVANCE_ECLAT_FINAL), function(cc)
                    if IsValid(cible) then cc:Fx(FX[fx], { ent = cible, attache = OS_COUP, pos = vector_origin, duree = 0.8, libre = true }) end
                end)
            end
            A_(img, function(cc)
                if not IsValid(cible) then return end
                if not final then cc:Fx(FX[fx], { ent = cible, attache = OS_COUP, pos = vector_origin, duree = 0.8, libre = true }) end

                if ARK_POSTFX and ARK_POSTFX.Declencher and (img == 41 or img == IMG_CONTACT_FINAL) then
                    ARK_POSTFX.Declencher("coup_geant", cible:WorldSpaceCenter(), 900, cc.ply, { force = img == IMG_CONTACT_FINAL and 0.4 or 0.2 })
                end

                if final then
                    cc:Son("s_hit_s.wav", cible, 90)
                else
                    local niv = fx == "coup_fort" and 90 or 82
                    cc:Apres(0.07, function(c2) if IsValid(cible) then c2:Son("s_hit_s.wav", cible, niv) end end)
                end
                if part > 0 then cc:Toucher(cible, { degats = math.Round(cfg.degats * part), cle = "assaut" .. k }) end
            end)
        end

        local lacet_v = yaw.y
        local function EtatV(seq, fin, fout, ancre)
            E.EtatAnim(cible, { seq = seq, t0 = CurTime(), vitesse = 1, boucle = false, fin = fin, fout = fout, haut = false,
                                lacet = lacet_v, ancre = ancre })
        end
        local function Vivante() return IsValid(cible) and cible:Alive() and cible[P .. "_ReacJeton"] == jeton end

        local fin_v = ancre_v - yaw:Forward() * (VICTIME_XY_CHUTE[2] + 11.2) - yaw:Right() * (VICTIME_XY_CHUTE[1] + 0.8)
        local ancre_c = ancre_v
        A_(IMG_CHUTE, function(cc)
            if id_queues_c then cc:FxStop(id_queues_c, true) end

            if cible:IsPlayer() then
                local psi = cible:EyeAngles().y
                if math.abs(math.AngleDifference(psi, yaw.y)) > 10 then
                    local ly = Angle(0, psi, 0)
                    local impact = ancre_v - yaw:Forward() * VICTIME_XY_CHUTE[2] - yaw:Right() * VICTIME_XY_CHUTE[1]
                    ancre_c = impact + ly:Forward() * VICTIME_XY_CHUTE[2] + ly:Right() * VICTIME_XY_CHUTE[1]
                    fin_v = ancre_c - ly:Forward() * (VICTIME_XY_CHUTE[2] + 11.2) - ly:Right() * (VICTIME_XY_CHUTE[1] + 0.8)
                    lacet_v = psi
                end
            end
            if Vivante() then EtatV(A.v_tombe, lacet_v == yaw.y and 0.08 or 0, 0, ancre_c) end
            local dt = cc:Anim(A.y_tombe, false, 1, { fin = 0.1, sans_sons = true })

            local trf = util.TraceLine({ start = fin_v + Vector(0, 0, 60), endpos = fin_v - Vector(0, 0, 200),
                                         filter = { cible, ply }, mask = MASK_PLAYERSOLID_BRUSHONLY })
            local cv = trf.Hit and trf.HitPos or Vector(fin_v.x, fin_v.y, base.z)
            local but, da = PositionDerriere(ply, cible, cv, Angle(0, lacet_v, 0):Forward())
            if but then
                fin_y = but
                GlisserDerriere(cc, ply, ply:GetPos(), but, cv, yaw, dt)
                cc:Journal("q8 derriere : ecart %d deg, %.0f u de la victime", da, but:Distance(cv))
            else
                cc:Journal("q8 derriere : aucun point libre, Yugito reste sur place")
            end
            cc:Apres(dt, function(c2)
                local dl = c2:Anim(A.y_reception, false, 1, { fin = 0.04, sans_sons = true })
                c2:Apres(dl, function(c3) c3:Fin("fin", true) end)
            end)
        end)

        local sol_v = ancre_v - yaw:Forward() * VICTIME_XY_CHUTE[2] - yaw:Right() * VICTIME_XY_CHUTE[1]
        do
            local tr = util.TraceLine({ start = sol_v + Vector(0, 0, 60), endpos = sol_v - Vector(0, 0, 200), filter = { cible, ply },
                                        mask = MASK_PLAYERSOLID_BRUSHONLY })
            sol_v = tr.Hit and tr.HitPos or Vector(sol_v.x, sol_v.y, base.z)
        end
        timer.Simple(math.max(0, dv - 0.055), function()
            if c:Actif() or Vivante() then
                c:Fx(FX_SOL, { pos = sol_v + Vector(0, 0, 2), ang = yaw, duree = 2.0, libre = true })

                local pr = fin_y and (sol_v - yaw:Right() * 90) or (sol_v - yaw:Forward() * 90)
                local trr = util.TraceLine({ start = pr + Vector(0, 0, 60), endpos = pr - Vector(0, 0, 200), mask = MASK_SOLID_BRUSHONLY })
                c:Fx(FX_SOL_ROCHES, { pos = trr.Hit and trr.HitPos or pr, ang = yaw, duree = 2.5, libre = true })
                c:Fx(FX_RECEPTION, { pos = (fin_y or base) + Vector(0, 0, 2), ang = yaw, duree = 1.0, libre = true })
            end
        end)
        timer.Simple(dv, function()
            if not Vivante() then return end
            c:SonPos("s_pl_se_hit_explosion_01.wav", sol_v, 95)
            for _, id in ipairs(haut_air) do c:FxStop(id, true) end
            if id_chakra then c:FxStop(id_chakra, true) end
            c:SonPos("s_pl_se_hit_fire_00.wav", sol_v, 90)
            if ARK_POSTFX and ARK_POSTFX.Declencher then ARK_POSTFX.Declencher("atterrissage_geant", sol_v, 1400, ply, { force = 0.5 }) end
            EtatV(A.v_impact, 0.03, 0, ancre_c)
            local tr = util.TraceLine({ start = fin_v + Vector(0, 0, 60), endpos = fin_v - Vector(0, 0, 200),
                                        filter = { cible, ply }, mask = MASK_PLAYERSOLID_BRUSHONLY })
            cible:SetPos(tr.Hit and tr.HitPos or Vector(fin_v.x, fin_v.y, base.z))
            cible:SetVelocity(-cible:GetVelocity())
        end)
        timer.Simple(dv + dvi, function()
            if Vivante() then EtatV(A.v_releve, 0.05, 0, ancre_c) end
        end)
        timer.Simple(dv + dvi + dr, function()
            if not IsValid(cible) or cible[P .. "_ReacJeton"] ~= jeton then return end
            local s = cible[P .. "_Etat"]
            if s and s.anim and s.anim.seq == A.v_releve then E.EtatAnim(cible, nil, 0) end
            cible[P .. "_ReacFin"] = nil
        end)
    end,
})


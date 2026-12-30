-- oink.industries
-- lua source: addons/ark_trame/lua/ark_trame/techniques/queue_chakra.lua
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
local C = "queue_chakra"
local ANCIEN = "griffe"
local PCF = "arkaia_matatabi_griffe"
local U = 0.4524
local P = E.PREFIXE

local A = {
    griffe = "arkaia_matatabi_griffe_griffe",
    col0 = "arkaia_matatabi_griffe_col0",
    dxn0 = "arkaia_matatabi_griffe_dxn0",

    envol = "arkaia_matatabi_griffe_envol",
    chute = "arkaia_matatabi_griffe_chute",
}
local DUREE = { col0 = 0.9667, dxn0 = 0.5333, envol = 1.3, chute = 0.6333 }
local FX = {
    queue = PCF .. "_queue",
    impact = PCF .. "_impact",
    gerbe = PCF .. "_impact_gerbe",
    sol = PCF .. "_sol",
}

local function Sol(pos)
    local tr = util.TraceLine({ start = pos + Vector(0, 0, 40), endpos = pos - Vector(0, 0, 200), mask = MASK_SOLID_BRUSHONLY })
    return tr.Hit and tr.HitPos or pos
end

local function Reaction(c, cible)
    if not IsValid(cible) or not cible:IsPlayer() or not cible:Alive() then return end
    -- LE STUN D'ABORD : il passe meme si la victime lance un jutsu ou reagit deja. Refuse (immunite, resilience,
    -- ARK_CC_Refuser), la victime ne subit rien : pas de chute jouee sur quelqu'un qui reste libre.
    if ARK_CC and ARK_CC.Add and not ARK_CC.Add(cible, "stun", c.jid, c.cfg.etourdi, c.ply) then return end
    local cast = cible[P]
    if cast and not cast.fini then return end
    if (cible[P .. "_ReacFin"] or 0) > CurTime() then return end
    local jeton = (cible[P .. "_ReacJeton"] or 0) + 1
    cible[P .. "_ReacJeton"] = jeton
    local total = DUREE.envol + DUREE.chute + DUREE.dxn0
    cible[P .. "_ReacFin"] = CurTime() + total
    E.Immobiliser(cible, total)
    local function Jouer(seq, fin, fout)
        if IsValid(cible) and cible:Alive() and cible[P .. "_ReacJeton"] == jeton then
            E.EtatAnim(cible, { seq = seq, t0 = CurTime(), vitesse = 1, boucle = false, fin = fin, fout = fout, haut = false })
        end
    end

    Jouer(A.envol, 0.08, 0)
    timer.Simple(DUREE.envol, function() Jouer(A.chute, 0.08, 0) end)
    timer.Simple(DUREE.envol + DUREE.chute, function() Jouer(A.dxn0, 0.1, 0.3) end)
    timer.Simple(total + 0.05, function()
        if not IsValid(cible) or cible[P .. "_ReacJeton"] ~= jeton then return end
        local s = cible[P .. "_Etat"]
        if s and s.anim and s.anim.seq == A.dxn0 then E.EtatAnim(cible, nil, 0.3) end
        cible[P .. "_ReacFin"] = nil
    end)
end

E.Definir(C, {
    nom = "Yugito : queue de chakra",
    dossier_sons = ANCIEN,
    pcf = PCF,
    systemes = { FX.queue, FX.impact, FX.gerbe, FX.sol },
    sons = { "s_pl_se_throw_fire_00_p1200.wav", "s_pl_se_hit_fire_00_p700.wav", "s_pl_se_swing_large_01.wav" },
    modeles = { "models/slayn/arkaia/arkaia_matatabi/anims/arkaia_matatabi_griffe.mdl" },
    gel = true,
    au_sol = true,
    duree_max = 3,
    commun = {
        chakra = 60, recharge = 35,
        echelle = 45.24 / 49.85,
        degats = 150,
        etourdi = 2.47,     -- la duree de la chute jouee (envol + chute + releve)
        avant = 135 * U,
        rayon = 150 * U, hauteur = 180 * U,
        img_impact = 18,

        img_fx = { gerbe = 17, impact = 22, sol = 18 },
    },
    niveaux = {
        [1] = { degats = 150 }, [2] = { degats = 165, chakra = 64, recharge = 33 }, [3] = { degats = 180, chakra = 68, recharge = 31 },
        [4] = { degats = 195, chakra = 71, recharge = 29 }, [5] = { degats = 210, chakra = 75, recharge = 27 },
    },

    Lancer = function(c)
        local cfg, ply = c.cfg, c.ply
        c:Geler(true)
        local duree = c:Anim(A.griffe, false, 1, { fin = 0.15 })
        c:Fx(FX.queue, { ent = ply, duree = duree + 0.1 })
        local function Point(cc)
            local yaw = Angle(0, cc.ply:EyeAngles().y, 0)
            return Sol(cc.ply:GetPos() + yaw:Forward() * cfg.avant), yaw
        end
        local fx = cfg.img_fx or { gerbe = cfg.img_impact, impact = cfg.img_impact, sol = cfg.img_impact }
        c:Apres(fx.gerbe / 30, function(cc)
            local centre, yaw = Point(cc)
            cc:Fx(FX.gerbe, { pos = centre, ang = yaw, duree = 1.5, libre = true })
        end)
        c:Apres(fx.impact / 30, function(cc)
            local centre, yaw = Point(cc)
            cc:Fx(FX.impact, { pos = centre, ang = yaw, duree = 1.5, libre = true })

            if ARK_POSTFX and ARK_POSTFX.Declencher then ARK_POSTFX.Declencher("coup_geant", centre, 900, cc.ply, { force = 0.4 }) end
        end)
        c:Apres(fx.sol / 30, function(cc)
            local centre, yaw = Point(cc)
            cc:Fx(FX.sol, { pos = centre, ang = yaw, duree = 2.5, libre = true })
        end)
        c:Apres(cfg.img_impact / 30, function(cc)
            local centre = Point(cc)
            for _, e in ipairs(cc:Cibles(centre + Vector(0, 0, cfg.hauteur * 0.5), cfg.rayon + cfg.hauteur * 0.5)) do
                local dz = e:GetPos().z - centre.z
                local dh = e:GetPos() - centre
                dh.z = 0
                if dz > -40 and dz < cfg.hauteur and dh:Length() <= cfg.rayon + 16 then
                    if cc:Toucher(e, { degats = cfg.degats, cle = C }) then Reaction(cc, e) end
                end
            end
        end)
        c:Apres(duree, function(cc) cc:Fin("fin", true) end)
    end,
})

E.ALIAS = E.ALIAS or {}
E.ALIAS[ANCIEN] = C
do
    local sw = weapons.GetStored("weapon_ark_matatabi_" .. C)
    if sw then
        local a = table.Copy(sw)
        a.Spawnable = false
        weapons.Register(a, "weapon_ark_matatabi_" .. ANCIEN)
    end
end

E.AjouterSons(ANCIEN, {
    [A.griffe] = {
        { t = 0.0333, son = "s_pl_se_throw_fire_00_p1200.wav", hauteur = 100 },
        { t = 0.0200, son = "s_pl_se_swing_large_01.wav", hauteur = 100 },

        { t = 0.6200, son = "s_pl_se_hit_fire_00_p700.wav", hauteur = 100 },
    },
})

E.PROXY_TENIR_FIN = E.PROXY_TENIR_FIN or {}
E.PROXY_TENIR_FIN[A.griffe] = 0.45
E.PROXY_TENIR_FIN[A.dxn0] = 0.3

-- la camera suit le corps, lanceur comme victime (cl_proxy_anim.lua)
E.CameraSuitCorps = E.CameraSuitCorps or {}
E.CameraSuitCorps[A.griffe], E.CameraSuitCorps[A.envol], E.CameraSuitCorps[A.chute], E.CameraSuitCorps[A.dxn0] = true, true, true, true

-- Bornes de dessin du corps : cl_proxy_anim.lua le fait naitre avec 560 u de haut, plus que les 300 de cette technique
-- (16/12/2026 : un crochet les reposait en examinant tous les joueurs 4 fois par seconde, technique lancee ou non).


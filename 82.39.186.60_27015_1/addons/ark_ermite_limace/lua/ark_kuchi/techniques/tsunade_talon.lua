-- oink.industries
-- lua source: addons/ark_ermite_limace/lua/ark_kuchi/techniques/tsunade_talon.lua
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

local E = ARK_KUCHI
local C = "tsunade_talon"
local PCF = "arkaia_kuchi_" .. C
local U = 0.4548
local P = E.PREFIXE

local A = {
    talon = "arkaia_kuchi_" .. C .. "_talon",
    envol = "arkaia_kuchi_" .. C .. "_envol",
    chute = "arkaia_kuchi_" .. C .. "_chute",
    releve = "arkaia_kuchi_" .. C .. "_releve",
}
local DUREE = { envol = 1.3, chute = 0.6333, releve = 0.5333 }
-- enchainement complet = etourdissement par defaut (panel, cle `etourdissement`)
local DUREE_TOTALE = DUREE.envol + DUREE.chute + DUREE.releve
-- etourdissement plus court : l'enchainement est joue plus vite, jusqu'a cette vitesse ; au-dela il est coupe
local VITESSE_MAX = 2.5
-- etourdissement plus long : la victime garde la fin de la chute (allongee) avant de se relever
local TENUE_DEBUT, TENUE_FIN = 0.95, 0.99
-- la victime projetee : sa camera suit son corps (ark_kuchi/cl_proxy_anim.lua)
E.CameraSuitCorps = E.CameraSuitCorps or {}
E.CameraSuitCorps[A.envol], E.CameraSuitCorps[A.chute], E.CameraSuitCorps[A.releve] = true, true, true
local FX = {
    impact = PCF .. "_impact",
    sol = PCF .. "_sol",
    doton = PCF .. "_doton",
}
local S = { roche = "s_brk_rock.wav", choc = "s_choji_human1.wav" }

local FACTICES = {
    { 31.4, 0.0, 90 }, { 15.7, -27.2, 30 }, { -15.7, -27.2, -30 },
    { -31.4, 0.0, -80 }, { -15.7, 27.2, -150 }, { 15.7, 27.2, 140 },
}

local function Sol(pos)
    local tr = util.TraceLine({ start = pos + Vector(0, 0, 40), endpos = pos - Vector(0, 0, 200), mask = MASK_SOLID_BRUSHONLY })
    return tr.Hit and tr.HitPos or pos
end

local function Reaction(cible, c)
    if not IsValid(cible) or not cible:IsPlayer() or not cible:Alive() then return end
    local cast = cible[P]
    if cast and not cast.fini then return end
    local total = tonumber(c and c.cfg and c.cfg.etourdissement) or DUREE_TOTALE
    -- 0 : ni immobilisation ni projection, le coup ne fait que ses degats
    if total <= 0 then return end
    local jeton = (cible[P .. "_ReacJeton"] or 0) + 1
    cible[P .. "_ReacJeton"] = jeton
    cible[P .. "_ReacFin"] = CurTime() + total
    -- immobilisation par ARK_CC (immunites respectees) ; refusee, la victime n'est pas figee
    if not E.Immobiliser(cible, total, c and c.jid, c and c.ply) then
        cible[P .. "_ReacFin"] = nil
        return
    end
    local v = math.Clamp(DUREE_TOTALE / total, 1, VITESSE_MAX)
    local tChute, tReleve = DUREE.envol / v, math.max((DUREE.envol + DUREE.chute) / v, total - DUREE.releve)
    local function Jouer(seq, fin, fout, vitesse, depart)
        if IsValid(cible) and cible:Alive() and cible[P .. "_ReacJeton"] == jeton then
            vitesse = vitesse or v
            E.EtatAnim(cible, { seq = seq, t0 = CurTime() - (depart or 0) / vitesse, vitesse = vitesse, boucle = false, fin = fin, fout = fout, haut = false })
        end
    end
    Jouer(A.envol, 0.03, 0)
    if tChute < total then timer.Simple(tChute, function() Jouer(A.chute, 0, 0) end) end
    -- temps a terre : la chute, presque finie, avance a peine jusqu'au releve
    if total - DUREE_TOTALE > 0.05 then
        local debut = DUREE.envol + DUREE.chute * TENUE_DEBUT
        local vt = DUREE.chute * (TENUE_FIN - TENUE_DEBUT) / (tReleve - debut)
        timer.Simple(debut, function() Jouer(A.chute, 0, 0, vt, DUREE.chute * TENUE_DEBUT) end)
    end
    if tReleve < total then timer.Simple(tReleve, function() Jouer(A.releve, 0, 0.1) end) end
    timer.Simple(total + 0.05, function()
        local s = IsValid(cible) and cible[P .. "_Etat"]
        if s and s.anim and (s.anim.seq == A.envol or s.anim.seq == A.chute or s.anim.seq == A.releve)
            and cible[P .. "_ReacJeton"] == jeton then E.EtatAnim(cible, nil, 0.1) end
        if IsValid(cible) and cible[P .. "_ReacJeton"] == jeton then cible[P .. "_ReacFin"] = nil end
    end)
end

-- Le soin ne compte que sur un vrai ennemi : le pipeline de degats annule le coup sur son escouade et
-- son lien d'esprits, toucher un allie ne soigne donc pas non plus.
local function Ennemi(ply, e)
    if not e:IsPlayer() then return true end
    if ARK_TelepathieProtege and ARK_TelepathieProtege(ply, e) then return false end
    if ARK_FindPlayerSquad then
        local reel = ARK_AttaquantReel and ARK_AttaquantReel(ply) or ply
        local a, b = ARK_FindPlayerSquad(reel), ARK_FindPlayerSquad(e)
        if a and b and a == b then return false end
    end
    return true
end

-- PV rendus au LANCEUR, une fois par lancer, si le talon a touche. ARK_AddHP : plafond aux PV max, soins
-- reduits ou interdits (ARK_PreHealReceive, ARK_BloquerRemonteePV) et chiffre vert (source = lui-meme).
local function Soigner(c)
    local ply, n = c.ply, tonumber(c.cfg.soin) or 0
    if n <= 0 or not ply:Alive() or not (ARK_AddHP and ARK_GetHP) then return end
    -- deja au maximum (ou au-dessus, forme ou bonus) : ARK_SetHP rabattrait le surplus
    if ARK_GetHP(ply) >= ply:GetNWInt("Ark_MaxHP", ply:GetMaxHealth()) then return end
    ARK_AddHP(ply, n, ply)
end

E.Definir(C, {
    nom = "Tsunade : coup de talon (Tsutenkyaku)",
    pcf = PCF,
    systemes = { FX.impact, FX.sol, FX.doton },
    sons = { S.roche, S.choc },
    modeles = { "models/slayn/arkaia/arkaia_kuchi/anims/arkaia_kuchi_" .. C .. ".mdl" },
    gel = true,
    au_sol = true,
    duree_max = 3,
    commun = {
        chakra = 35, recharge = 25,
        echelle = 45.48 / 49.85,
        degats = 100,
        rayon = 250 * U, hauteur = 180 * U,
        avant = 63.1 * U,
        img_elan = { 3, 16 }, img_impact = 17,
        portee = 160, cone = 35, bond = 40,
        etourdissement = DUREE_TOTALE, soin = 0,
    },
    niveaux = { [1] = {} },

    Lancer = function(c)
        local cfg, ply = c.cfg, c.ply
        c:Geler(true)
        local duree = c:Anim(A.talon, false, 1, { fin = 0.05 })
        local yaw = Angle(0, ply:EyeAngles().y, 0)
        local fwd = yaw:Forward()

        local vx, vy = 0, 0
        local t0, t1 = cfg.img_elan[1] / 30, cfg.img_elan[2] / 30
        local cible = c:CibleVisee(cfg.cone, cfg.portee + cfg.avant + 40)
        if IsValid(cible) then
            local d = cible:GetPos() - ply:GetPos()
            d.z = 0
            local dist = math.Clamp(d:Length() - cfg.avant, 0, cfg.portee)
            if dist > 4 then
                local dir = d:GetNormalized()
                vx, vy = dir.x * dist / (t1 - t0), dir.y * dist / (t1 - t0)
            end
        end
        c:Apres(t0, function(cc)
            cc.ply:SetGroundEntity(NULL)
            cc.t_bond = CurTime()
            cc.vitesse = { x = vx, y = vy, z = 4 * cfg.bond / (t1 - t0) }
            cc:Repeter(0.015, function(c2)
                if not c2.vitesse or not c2.t_bond then return end
                local tau = math.Clamp((CurTime() - c2.t_bond) / (t1 - t0), 0, 1)
                c2.vitesse.z = 4 * cfg.bond * (1 - 2 * tau) / (t1 - t0)
            end)
        end)
        c:Apres(t1, function(cc) cc.vitesse = nil cc.t_bond = nil cc.ply:SetVelocity(-cc.ply:GetVelocity()) end)

        c:Apres(cfg.img_impact / 30, function(cc)

            yaw = Angle(0, cc.ply:EyeAngles().y, 0)
            fwd = yaw:Forward()
            local base = cc.ply:GetPos()
            local centre = Sol(base + fwd * cfg.avant)
            cc:Fx(FX.impact, { pos = centre, ang = yaw, duree = 3.0 })
            cc:Fx(FX.doton, { pos = centre, ang = yaw, duree = 4.0 })
            for _, f in ipairs(FACTICES) do
                local loc = Vector(-f[2] * U, f[1] * U, 0)
                loc:Rotate(yaw)
                cc:Fx(FX.sol, { pos = Sol(centre + loc), ang = Angle(0, yaw.y + f[3], 0), duree = 2.0 })
            end
            cc:SonPos(S.roche, centre, 85)
            cc:SonPos(S.choc, centre, 85)
            local touche = false
            for _, e in ipairs(cc:Cibles(centre + Vector(0, 0, cfg.hauteur * 0.5), cfg.rayon + cfg.hauteur * 0.5)) do
                local dz = e:GetPos().z - centre.z
                local dh = e:GetPos() - centre
                dh.z = 0
                if dz > -40 and dz < cfg.hauteur and dh:Length() <= cfg.rayon + 16 then
                    if cc:Toucher(e, { degats = cfg.degats, cle = "talon" }) then
                        touche = touche or Ennemi(cc.ply, e)
                        Reaction(e, cc)
                    end
                end
            end
            if touche then Soigner(cc) end
        end)
        -- le coup porte, le lanceur reprend la main : la reception s'efface s'il se remet en marche
        c:Apres(cfg.img_impact / 30 + 0.1, function(cc) cc:Geler(false) cc:Souple("coupe") end)
        c:Apres(duree, function(cc) cc:Fin("fin", true) end)
    end,
})

-- Bornes de dessin du corps pendant le bond (300 u de haut) : posees a la naissance du corps, dans cl_proxy_anim.lua
-- (16/12/2026 : un crochet les reposait en examinant tous les joueurs 4 fois par seconde, technique lancee ou non).


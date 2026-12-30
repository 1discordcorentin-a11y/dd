-- oink.industries
-- lua source: addons/ark_ermite_serpent/lua/ark_kuchi/techniques/kabuto_pluie_crocs.lua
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

local E = ARK_KUCHI
local C = "kabuto_pluie_crocs"
local PCF = "arkaia_kuchi_" .. C
local P = E.PREFIXE

if SERVER then AddCSLuaFile("ark_kuchi/kabuto_pluie_crocs/echelles.lua") end
include("ark_kuchi/kabuto_pluie_crocs/echelles.lua")

local MDL = "models/slayn/arkaia/arkaia_kuchi/kabuto_pluie_crocs/grand_serpent_pluie.mdl"
local A = {
    sortie = "arkaia_kuchi_" .. C .. "_sortie",
    pluie = "arkaia_kuchi_" .. C .. "_pluie",
    chute = "arkaia_kuchi_" .. C .. "_victime_chute",
    releve = "arkaia_kuchi_" .. C .. "_victime_releve",
}
local FX = {
    sortie = { PCF .. "_sortie_c_g0", PCF .. "_sortie_c_g1", PCF .. "_sortie2_c_g0", PCF .. "_sortie2_c_g1" },
    gerbe = PCF .. "_gerbe",
    impact = PCF .. "_impact",
    sol = PCF .. "_sol",
    morsure = PCF .. "_morsure",
}
local S = { rocher = "s_pl_se_break_rock_02.wav", waterhit = "s_pt_waterhit.wav", serpent = "s_snake1.wav" }
local DUREE = { chute = 0.9667, couche = 0.6, releve = 0.5333 }

local function Sol(pos)
    local tr = util.TraceLine({ start = pos + Vector(0, 0, 30), endpos = pos - Vector(0, 0, 120), mask = MASK_SOLID_BRUSHONLY })
    return tr.Hit and tr.HitPos or pos
end

local function Reaction(cible, c)
    if not IsValid(cible) or not cible:IsPlayer() or not cible:Alive() then return end
    local cast = cible[P]
    if cast and not cast.fini then return end
    local jeton = (cible[P .. "_ReacJeton"] or 0) + 1
    cible[P .. "_ReacJeton"] = jeton
    local couche = (c and c.cfg and tonumber(c.cfg.couche)) or DUREE.couche
    local total = DUREE.chute + couche + DUREE.releve
    cible[P .. "_ReacFin"] = CurTime() + total
    -- immobilisation par ARK_CC (immunites respectees) ; refusee, la victime n'est pas plaquee
    if not E.Immobiliser(cible, total, c and c.jid, c and c.ply) then
        cible[P .. "_ReacFin"] = nil
        return
    end
    local function Jouer(seq, fin, fout)
        if IsValid(cible) and cible:Alive() and cible[P .. "_ReacJeton"] == jeton then
            E.EtatAnim(cible, { seq = seq, t0 = CurTime(), vitesse = 1, boucle = false, fin = fin, fout = fout, haut = false })
        end
    end
    Jouer(A.chute, 0.03, 0)
    timer.Simple(DUREE.chute + couche, function() Jouer(A.releve, 0, 0.1) end)
    timer.Simple(total + 0.05, function()
        local s = IsValid(cible) and cible[P .. "_Etat"]
        if s and s.anim and s.anim.seq == A.releve and cible[P .. "_ReacJeton"] == jeton then E.EtatAnim(cible, nil, 0.1) end
        if IsValid(cible) and cible[P .. "_ReacJeton"] == jeton then cible[P .. "_ReacFin"] = nil end
    end)
end

local systemes = { FX.impact, FX.sol, FX.morsure, FX.gerbe }
for _, s in ipairs(FX.sortie) do systemes[#systemes + 1] = s end

E.Definir(C, {
    nom = "Kabuto ermite : pluie de crocs (4 grands serpents)",
    pcf = PCF,
    systemes = systemes,
    sons = { S.rocher, S.waterhit, S.serpent },
    modeles = { MDL, "models/slayn/arkaia/arkaia_kuchi/anims/arkaia_kuchi_" .. C .. ".mdl",
        "models/slayn/arkaia/arkaia_kuchi/anims/arkaia_kuchi_" .. C .. "_victime.mdl" },
    gel = false,
    au_sol = true,
    duree_max = 4,
    commun = {
        chakra = 125, recharge = 80,
        echelle = 45.84 / 49.85,
        img_jonction = 25,
        img_impact = 48,
        img_fin = 66,
        impact_fx = Vector(296, 58, 0),
        impact_centre = Vector(292, -11, 0),
        rayon = 150,
        degats = 300,
    },
    niveaux = { [1] = {} },

    Lancer = function(c)
        local cfg, ply = c.cfg, c.ply
        local j = cfg.img_jonction / 30
        -- le lanceur peut marcher pendant les 2,4 s avant l'impact : la zone reste ou il a lance
        c:Anim(A.sortie, false, 1, { fin = 0.12, souple = true })
        c:Son(S.serpent)
        local yaw = ply:EyeAngles().y
        local ya = Angle(0, yaw, 0)
        local sol = Sol(ply:GetPos())
        for _, s in ipairs(FX.sortie) do c:Fx(s, { pos = sol, ang = ya, duree = 2.2 }) end
        for k = 1, 4 do
            local s = E.SerpentPluie(sol, yaw, { ctx = c, seq = "chaine_" .. k })
            c:Posseder(s, true)
        end
        -- LE LANCEUR EST LIBRE A LA JONCTION (13/11/2026, « apres la pluie, le puits ne part
        -- plus ») : la zone et les serpents sont fixes au lancer, rien ne depend plus de lui
        -- apres son geste de sortie (0,8 s). Son second geste, `A.pluie` (2,5 s, plus long que
        -- la technique elle-meme), n'est plus joue : on termine proprement la sortie et la
        -- technique se detache. Les serpents, l'impact et les degats continuent seuls.
        c:Apres(j, function(cc)
            cc:StopAnim(0.2)
            cc:Detacher()
        end)
        c:Apres(j + cfg.img_impact / 30, function(cc)
            local pfx = Sol(LocalToWorld(cfg.impact_fx, angle_zero, sol, ya))
            cc:Fx(FX.impact, { pos = pfx, ang = ya, duree = 1.0, libre = true })
            cc:SonPos(S.rocher, pfx, 85)
            local centre = Sol(LocalToWorld(cfg.impact_centre, angle_zero, sol, ya))
            cc:Fx(FX.sol, { pos = centre, ang = ya, duree = 3.0, libre = true })
            cc:Fx(FX.gerbe, { pos = centre, ang = ya, duree = 1.6, libre = true })

            if ARK_POSTFX and ARK_POSTFX.Declencher then pcall(ARK_POSTFX.Declencher, "coup_geant", centre, 1500, cc.ply, { force = 0.8 }) end
            for _, cible in ipairs(cc:Cibles(centre + Vector(0, 0, 30), cfg.rayon)) do
                local pc = cible:WorldSpaceCenter() + Vector(0, 0, 20)
                E.FxLibre(FX.morsure, pc, ya, 0.8, cc.echelle)
                cc:SonPos(S.waterhit, pc, 80)
                if cc:Toucher(cible, { degats = cfg.degats, cle = "pluie" }) then Reaction(cible, cc) end
            end
        end)
        c:Apres(j + cfg.img_fin / 30, function(cc)
            cc:StopAnim(0.2)
            cc:Fin("fin", true)
        end)
    end,
})


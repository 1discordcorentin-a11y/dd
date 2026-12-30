-- oink.industries
-- lua source: addons/ark_ermite_serpent/lua/ark_kuchi/techniques/kabuto_grand_serpent.lua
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
local C = "kabuto_grand_serpent"
local PCF = "arkaia_kuchi_" .. C
local U = 0.4584

if SERVER then AddCSLuaFile("ark_kuchi/kabuto_grand_serpent/echelles.lua") end
include("ark_kuchi/kabuto_grand_serpent/echelles.lua")

local MDL = "models/slayn/arkaia/arkaia_kuchi/kabuto_grand_serpent/grand_serpent.mdl"
local A = { morsure = "arkaia_kuchi_" .. C .. "_morsure" }
local FX = {
    poussiere = PCF .. "_poussiere",
    morsure = PCF .. "_morsure",
}
local S = { waterhit = "s_pt_waterhit.wav" }

local function Sol(pos)
    local tr = util.TraceLine({ start = pos + Vector(0, 0, 30), endpos = pos - Vector(0, 0, 120), mask = MASK_SOLID_BRUSHONLY })
    return tr.Hit and tr.HitPos or pos
end

E.Definir(C, {
    nom = "Kabuto ermite : grand serpent (crocs)",
    pcf = PCF,
    systemes = { FX.poussiere, FX.morsure },
    sons = { S.waterhit },
    modeles = { MDL, "models/slayn/arkaia/arkaia_kuchi/anims/arkaia_kuchi_" .. C .. ".mdl" },
    -- LE LANCEUR N'EST PLUS FIGE (report du 02/11/2026, « ca me stun moi ») : il marche ralenti
    -- pendant le geste, comme pour Katsuyu. Les serpents restent la ou ils sont sortis.
    gel = false,
    au_sol = true,
    duree_max = 4,
    commun = {
        chakra = 90, recharge = 50,
        echelle = 45.84 / 49.85,
        -- MORSURE SUR TOUT LE SERPENT (meme report) : les tetes balaient un arc a 1,5-2,5 m du
        -- lanceur et ne mordaient que dans une boule de 50 u autour de la tete, une seule cible
        -- par serpent : rien trop pres, rien un peu loin, deux morsures entre les deux. La
        -- morsure vaut desormais sur tout le cou, du sol jusqu'a `allonge` au-dela de la tete.
        rayon = 80, allonge = 70,
        ralenti = 0.6,
        degats = 100, immobilisation = 0.6,
    },
    niveaux = { [1] = {} },

    Lancer = function(c)
        local cfg, ply = c.cfg, c.ply
        local duree = c:Anim(A.morsure, false, 1, { fin = 0.12, souple = true })
        c:Ralentir(cfg.ralenti, duree)
        local yaw = ply:EyeAngles().y
        local sol = Sol(ply:GetPos())
        -- l'escouade du lanceur n'est ni mordue ni immobilisee
        local epargne = function(e)
            local find = ARK_FindPlayerSquad
            if not find or not e:IsPlayer() then return true end
            local x, y = find(e), find(ply)
            return not (x and y and x == y)
        end
        c:Fx(FX.poussiere, { pos = sol, ang = Angle(0, yaw, 0), duree = 1.6 })
        for k, seq in ipairs({ "morsure_g", "morsure_d" }) do
            local s = E.GrandSerpent(sol, yaw, {
                ctx = c, seq = seq, rayon = cfg.rayon, allonge = cfg.allonge, filtre = epargne,
                SurMorsure = function(ent, cible, tete)
                    if not c:Actif() then return end

                    local pc = cible:WorldSpaceCenter() + Vector(0, 0, 20)
                    E.FxLibre(FX.morsure, pc, Angle(0, yaw, 0), 0.8, c.echelle)
                    c:SonPos(S.waterhit, pc, 80)
                    if c:Toucher(cible, { degats = cfg.degats, cle = "morsure" .. k }) then
                        E.Immobiliser(cible, cfg.immobilisation, c.jid, c.ply)
                        E.Reaction(c, cible, "touche")
                    end
                end,
            })
            c:Posseder(s, true)
        end
        -- geste de morsure fini : la technique se detache, les serpents finissent seuls et le
        -- lanceur peut enchainer (13/11/2026)
        c:Apres(duree, function(cc) cc:Detacher() end)
        c:Apres(math.max(duree, 41 / 30) + 0.1, function(cc) cc:Fin("fin", true) end)
    end,
})


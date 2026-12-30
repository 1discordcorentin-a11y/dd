-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_raiton/techniques/eclair.lua
-- Raiton : Eclair de foudre - kit Raiton, rang B, PROTOTYPE LOCAL (rien n'est pousse). Audit : D:\ss_raiton\_travail\AUDIT_COPIE_B.md.
-- Copie de Lightning Style: Lightning Flash (Kakashi 3kks, Eveil N2), foudre seule : le Susanoo est exclu (decision de cadrage).
-- Meme foudre exacte que les rangs C et D valides par l'user (08/11) : colonnes = trait du C mis a la verticale, pied = impact du C (PCF arkaia_raiton_eclair_fx).
-- Signes : Raiton_06 (4 signes). Point d'impact : la cible visee, sinon le sol vise devant le lanceur (Q4 du cadrage, defaut).
-- v3 (user, 08/11) : pluie de 5 s, pics en continu, finale plus forte, rayon 520 u (ECART a la grille B : 300 u), touches repetees limitees.
-- *** PROVISOIRE *** : degats, zone, chakra, recharge, niveaux, portee, prise de cible, duree au sol, cadence des touches. Sans recul.

local E = ARK_RAITON
local function SonNV2(id, c, p, n, h, v) local N = ARK_NV2 if N and N.SonPos then return N.SonPos(id, c, p, n, h, v) end sound.Play(c, p, n, h, v) end      -- 06/12 (Slayn : sons adaptes a la taille) : portee du rang, source ramenee dans le monde (ark_nv2/sh_portee_sons.lua)
local PCF = "arkaia_raiton_eclair_fx"
local T_COL = 0.5                        -- PROVISOIRE ; v2 : le nuage d'orage se forme 0,5 s avant les colonnes (retours de l'user, 08/11)
local T_TOUCHE = T_COL + 0.1             -- clip : compteur de coups des les premieres colonnes
local DUREE_PLUIE = 5.0                  -- v3 : « Faut que la technique dure 5 secondes »
local CADENCE = 0.5                      -- v3 (Core) : au plus 1 touche / 0,5 s par cible, PROVISOIRE
local PART_TICK = 0.15                   -- v3 : chaque touche de la pluie = 15 % des degats ; la finale = 100 %, PROVISOIRE
local T_FIN = T_COL + DUREE_PLUIE + 1.0  -- finale, puis dissipation du nuage
local PORTEE = 1500                      -- PROVISOIRE
local DEVANT = 450                       -- PROVISOIRE : sans cible ni sol vise
local CONE_CIBLE = math.cos(math.rad(20))   -- PROVISOIRE, comme le C
local REL = "slayn/arkaia/arkaia_raiton/eclair/"
local S_TIR, S_HIT, S_HOMING = "s_pl_se_throw_raikiri_00.wav", "s_pl_se_raikirihit.wav", "s_pl_se_homing.wav"
local FX = { colonne = PCF .. "_colonne", colonne_forte = PCF .. "_colonne_forte", impact = PCF .. "_impact", impact_fort = PCF .. "_impact_fort",
             sol = PCF .. "_sol", orage = PCF .. "_orage", flash = PCF .. "_flash" }

ARK_RAITON_RANGS = ARK_RAITON_RANGS or {}
ARK_RAITON_RANGS["eclair"] = {
    name = "Raiton : Éclair de foudre", kit = "raiton", rank = "B", prereq_grade = "kakunin", max_level = 5, skill_point_cost = 1, category = "Raiton",
    provisoire = true,
    puissance = { degats = 200, zone = 520 },      -- v3 : zone 520 (ecart a la grille B 300, demande de l'user)
    levels = {
        [1] = { chakra_cost = 80, cooldown = 45, chakra = 80, recharge = 45, degats = 200 },
        [2] = { chakra_cost = 84, cooldown = 43, chakra = 84, recharge = 43, degats = 215 },
        [3] = { chakra_cost = 88, cooldown = 41, chakra = 88, recharge = 41, degats = 230 },
        [4] = { chakra_cost = 92, cooldown = 39, chakra = 92, recharge = 39, degats = 245 },
        [5] = { chakra_cost = 96, cooldown = 37, chakra = 96, recharge = 37, degats = 260 },
    },
}

local function JouerSon(nom, pos, vol, hauteur)
    local chemin = REL .. nom
    SonNV2("raiton/eclair", chemin, pos, 90, hauteur or 100, vol or 1)
    hook.Run(E.PREFIXE .. "_Son", game.GetWorld(), chemin, "jouer")
end

-- clip : cible renversee ~1,2 s apres les premieres colonnes ; meme chute que le rang C valide (sequences du modele d'anims du C, lues seulement)
local function Reaction(cc, e)
    local P_ = E.PREFIXE
    local seq0, seq1 = "arkaia_raiton_outil_chute", "arkaia_raiton_outil_dxn0"
    local VITE, PHASE, GEL, TENUE = 3.0, 0.75, 0.01, 2.3
    if cc and cc.cfg and tonumber(cc.cfg.chute) then TENUE = cc.cfg.chute - 1.0 end      -- 08/12 : chute reglee au panel (chute_duree)
    E.EtatAnim(e, { seq = seq0, t0 = CurTime() - 0.02, vitesse = VITE, boucle = false, fin = 0.09, fout = 0, haut = false })
    local jeton = (e[P_ .. "_ReacJeton"] or 0) + 1
    e[P_ .. "_ReacJeton"] = jeton
    e[P_ .. "_ReacFin"] = CurTime() + TENUE + 1.0
    E.Immobiliser(e, TENUE + 1.0)
    timer.Simple(PHASE / VITE, function()
        if IsValid(e) and (not e.Alive or e:Alive()) and e[P_ .. "_ReacJeton"] == jeton then
            E.EtatAnim(e, { seq = seq0, t0 = CurTime() - PHASE / GEL, vitesse = GEL, boucle = false, fin = 0, fout = 0, haut = false })
        end
    end)
    timer.Simple(TENUE, function()
        if IsValid(e) and (not e.Alive or e:Alive()) and e[P_ .. "_ReacJeton"] == jeton then
            E.EtatAnim(e, { seq = seq1, t0 = CurTime(), vitesse = 0.5333, boucle = false, fin = 0.35, fout = 0.3, haut = false })
        end
    end)
    timer.Simple(TENUE + 1.0, function()
        if not IsValid(e) then return end
        e[P_ .. "_ReacFin"] = nil
        if e[P_ .. "_ReacJeton"] == jeton then E.EtatAnim(e, nil, 0.3) end
    end)
end

E.Definir("eclair", {
    nom = "Raiton : Éclair de foudre",
    pcf = PCF,
    systemes = { FX.colonne, FX.colonne_forte, FX.impact, FX.impact_fort, FX.sol, FX.orage, FX.flash,
                 PCF .. "_colonne_zz", PCF .. "_colonne_onde", PCF .. "_colonne_fine", PCF .. "_nuage_eclair", PCF .. "_ombre", PCF .. "_colonne_ruban", PCF .. "_decharge" },      -- v7      -- v5 : eclairs varies, nuage-a-nuage
    sons = { S_TIR, S_HIT, S_HOMING },
    modeles = { "models/ark_nt/ark_nt_mudras.mdl", "models/slayn/arkaia/arkaia_raiton/anims/arkaia_raiton_outil.mdl" },
    mudras = { "tigre", "dragon", "singe", "serpent" },      -- SetMudras du Raiton_06 de la reference
    gel = false,
    au_sol = true,
    lanceur_libre = true,      -- 08/12 (Toshi) : d'autres techniques pendant la pluie, comme le Kirin (sv_moteur.lua, E.Lancer)
    duree_max = 9,
    commun = { chakra = 80, recharge = 45, degats = 200, zone = 520, echelle = 1 },    -- PROVISOIRE ; zone v3 520 (grille B : 300)
    niveaux = {
        [1] = { degats = 200 }, [2] = { degats = 215, chakra = 84, recharge = 43 }, [3] = { degats = 230, chakra = 88, recharge = 41 },
        [4] = { degats = 245, chakra = 92, recharge = 39 }, [5] = { degats = 260, chakra = 96, recharge = 37 },
    },

    Lancer = function(c)
        local ply = c.ply
        -- 06/12 soir (Slayn) : geste sur le vrai modele : appel de la foudre (Lightning Strike) au lancement
        if ARK_MUDRAS_NV2 and ARK_MUDRAS_NV2.GesteWos then ARK_MUDRAS_NV2.GesteWos(ply, "arkaia_m_ni_sht_ninjutsu_lightningstrike") end
        c:Geler(true)
        -- point d'impact : cible dans le cone vise, sinon sol vise, sinon devant le lanceur ; toujours pose au sol
        local aim = ply:GetAimVector()
        local oeil = ply:EyePos()
        local meilleure, score = nil, CONE_CIBLE
        for _, e in ipairs(c:Cibles(oeil, PORTEE)) do
            local s = (e:WorldSpaceCenter() - oeil):GetNormalized():Dot(aim)
            if s > score then meilleure, score = e, s end
        end
        local centre
        if meilleure then
            centre = meilleure:GetPos()
        else
            local tr = util.TraceLine({ start = oeil, endpos = oeil + aim * PORTEE, filter = ply, mask = MASK_SOLID_BRUSHONLY })
            centre = tr.Hit and tr.HitPos or (ply:GetPos() + Angle(0, ply:EyeAngles().y, 0):Forward() * PORTEE)      -- 08/12 : regard dans le vide : au bout de la portee (avant : DEVANT fixe)
        end
        local sol = util.TraceLine({ start = centre + Vector(0, 0, 64), endpos = centre - Vector(0, 0, ply:IsOnGround() and 512 or 4096), mask = MASK_SOLID_BRUSHONLY })      -- 08/12 : lance en l'air, sol cherche plus bas
        if sol.Hit then centre = sol.HitPos end
        JouerSon(S_HOMING, ply:GetPos(), 0.5)      -- volumes non lisibles dans les XML : a l'oeil
        local pluie = ents.Create("ark_raiton_pluie")
        if not IsValid(pluie) then return end
        pluie:SetPos(centre)
        pluie:Spawn()
        pluie:Lancer(centre, CurTime() + T_COL, math.random(1, 2147483646))
        c:Posseder(pluie)
        c:Apres(T_COL, function()
            JouerSon(S_TIR, centre, 0.8)
            util.ScreenShake(centre, 3, 30, DUREE_PLUIE, 3000)      -- v2-v3 : secousse legere pendant la pluie (effet du moteur, pas de dessin)
        end)
        local tombes = {}
        local function Zone(cc, cle, degats, chute)
            for _, e in ipairs(cc:Cibles(centre, cc.cfg.zone)) do        -- zone a l'impact ; une touche par cible et par cle
                if cc:Toucher(e, { degats = degats, cle = cle }) and (chute or not tombes[e]) then
                    tombes[e] = true
                    Reaction(cc, e)
                end
            end
        end
        local n_tick = math.floor(DUREE_PLUIE / CADENCE)
        for k = 0, n_tick - 1 do
            c:Apres(T_TOUCHE + k * CADENCE, function(cc)
                JouerSon(S_HIT, centre, 0.55, 96 + (k % 3) * 4)      -- hauteur qui varie : pas de peigne entre deux coups
                if k % 2 == 1 then JouerSon(S_TIR, centre, 0.45, 104) end
                Zone(cc, "eclair_" .. k, math.floor(cc.cfg.degats * PART_TICK + 0.5), false)
            end)
        end
        c:Apres(T_COL + DUREE_PLUIE, function(cc)      -- finale plus forte
            JouerSon(S_TIR, centre, 1.0, 92)
            JouerSon(S_HIT, centre, 1.0, 90)
            util.ScreenShake(centre, 10, 40, 0.8, 3500)
            Zone(cc, "eclair_finale", cc.cfg.degats, true)
        end)
        c:Apres(T_FIN, function(cc) cc:Geler(false) cc:Fin("fin", true) end)
    end,
})


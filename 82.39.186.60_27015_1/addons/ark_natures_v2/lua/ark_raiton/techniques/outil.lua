-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_raiton/techniques/outil.lua
-- Raiton : Outil scientifique, decharge - kit Raiton, rang C, PROTOTYPE LOCAL (rien n'est pousse). Audit : D:\ss_raiton\_travail\AUDIT_COPIE_C.md ; preparation : D:\ss_raiton\extrait_C\MANIFESTE_C.md.
-- Copie de Scientific Ninja Tool: Ever-Changing, phase foudre, le jeu, Boruto 7brn. Decision de Core : copie 1:1 du clip, « trois secondes » = fenetre de gameplay, rien rallonge. Lueur bleue et anneau rouge-orange omis (regle de l'user : pas de charge).
-- Chunks 7brneff1_cmr00_thd_blt00 et 1efelm_rtn1_hit00 en PCF. Trait et arcs alignes en cordes : le PCF n'oriente pas les maillages vers la cible (ecart signale). Signes : Raiton_04. Geste : 7brnskl2_02, images 10-60.
-- XML : begin00 a l'image 18 du geste ; trait visible 6 images plus tard ; blt00 (fleche invisible, seule a toucher) 5 images apres begin00.
-- *** PROVISOIRE *** : degats, zone, chakra, recharge, niveaux, prise de cible, duree au sol. Sans recul.

local E = ARK_RAITON
local function SonNV2(id, c, p, n, h, v) local N = ARK_NV2 if N and N.SonPos then return N.SonPos(id, c, p, n, h, v) end sound.Play(c, p, n, h, v) end      -- 06/12 (Slayn : sons adaptes a la taille) : portee du rang, source ramenee dans le monde (ark_nv2/sh_portee_sons.lua)
local PCF = "arkaia_raiton_outil_fx"
local T_BEGIN = 0.533                    -- anim_outil_bake.py : image 18 du geste
local T_VISIBLE = T_BEGIN + 6 / 30       -- XML, Anm : modele visible a l'image 6 ; clip n98
local T_FLECHE = T_BEGIN + 5 / 30        -- XML : begin00 -> blt00 a l'image 5 ; sons
local T_FIN_ANIM = 2.5
local LONGUEUR = 3355                    -- 6 730 cm rendus x 0,4985
local PORTEE_TOUCHE = 3340               -- Anm : 1efc_hit003, 6 700 cm
local VITESSE = 7000                     -- *** PROVISOIRE *** XML : 300 cm / image = 4 486 u/s, lecture non prouvee (MANIFESTE_C 3.1) ; QA c4 : reaction 0,1 s apres le contact, clip 0,03 s
local RAYON = 20                         -- XML : 40 cm
local CONE_CIBLE = math.cos(math.rad(20))   -- PROVISOIRE
local REL = "slayn/arkaia/arkaia_raiton/outil/"
local S_RAI, S_ELEC, S_HIT = "s_pl_se_throw_raikiri_01.wav", "s_pl_se_throw_electric_00.wav", "s_pt_waterhit.wav"
local SEQ_SIGNES = { singe = "arkaia_raiton_outil_s_singe", cheval = "arkaia_raiton_outil_s_cheval", serpent = "arkaia_raiton_outil_s_serpent" }
local FX = { gerbe = PCF .. "_gerbe", impact = PCF .. "_impact" }

-- Phase des signes propre au rang
if SERVER and not E._MudrasJouerO then
    E._MudrasJouerO = E.Mudras.Jouer
    local CLE = E.PREFIXE .. "_Mudra"
    local function Bloque(ply)
        if not ply:Alive() or ply:GetNWBool("Ark_KO", false) then return true end
        if ARK_CC and ARK_CC.IsBlocked and ARK_CC.IsBlocked(ply, "jutsu") then return true end
        return ply:InVehicle() or ply:GetMoveType() == MOVETYPE_NOCLIP
    end
    E.Mudras.Jouer = function(ply, code, niveau, gratuit, signes)
        if code ~= "outil" then return E._MudrasJouerO(ply, code, niveau, gratuit, signes) end
        -- 06/12 soir : sans corps proxy, ses poses de signes (*_s_<signe>) ne se voient plus : mudras V1 du kit (sv_mudras.lua)
        if ARK_MUDRAS_NV2 and ARK_MUDRAS_NV2.ProxyActifs and not ARK_MUDRAS_NV2.ProxyActifs() then return E._MudrasJouerO(ply, code, niveau, gratuit, signes) end
        local M = E.Mudras
        local st = {}
        ply[CLE] = st
        local function Valide()
            if not IsValid(ply) or ply[CLE] ~= st then return false end
            if Bloque(ply) then M.Annuler(ply) return false end
            return true
        end
        for i, signe in ipairs(signes) do
            -- QA c2 : passage par le debout avant le 1er signe (creux des bras) : 1er signe des le cast, tenu 0,2 s apres son fondu
            timer.Simple((i == 1) and 0 or i * M.PAS, function()
                if not Valide() then return end
                st.seq = SEQ_SIGNES[signe]
                -- 1er signe : fondu plus long, entree de pose vive sinon (PASS du rang D)
                E.EtatAnim(ply, { seq = st.seq, t0 = CurTime(), vitesse = 1, boucle = true, fin = (i == 1) and 0.2 or M.FONDU * 1.6, fout = M.SORTIE, haut = false })
            end)
            timer.Simple(i * M.PAS + M.FONDU, function()
                if not Valide() then return end
                ply:EmitSound(M.SON_SIGNE, 80, 100, M.VOL_SIGNE, CHAN_AUTO)
                hook.Run(E.PREFIXE .. "_Son", ply, M.SON_SIGNE, "jouer")
            end)
        end
        timer.Simple((#signes + 1) * M.PAS, function()
            if not Valide() then return end
            ply[CLE] = nil
            ply:EmitSound(M.SON_REUSSI, 80, 100, 1, CHAN_AUTO)
            hook.Run(E.PREFIXE .. "_Son", ply, M.SON_REUSSI, "jouer")
            local ok = E.Lancer(ply, code, niveau, gratuit, true)
            if not ok then E.EtatAnim(ply, nil, M.SORTIE) end
        end)
        return true
    end
end

ARK_RAITON_RANGS = ARK_RAITON_RANGS or {}
ARK_RAITON_RANGS["outil"] = {
    name = "Raiton : Outil scientifique, décharge", kit = "raiton", rank = "C", prereq_grade = "chunin", max_level = 5, skill_point_cost = 1, category = "Raiton",
    provisoire = true,
    puissance = { degats = 150, zone = 250 },
    levels = {
        [1] = { chakra_cost = 60, cooldown = 35, chakra = 60, recharge = 35, degats = 150 },
        [2] = { chakra_cost = 64, cooldown = 33, chakra = 64, recharge = 33, degats = 160 },
        [3] = { chakra_cost = 68, cooldown = 31, chakra = 68, recharge = 31, degats = 170 },
        [4] = { chakra_cost = 71, cooldown = 29, chakra = 71, recharge = 29, degats = 180 },
        [5] = { chakra_cost = 75, cooldown = 27, chakra = 75, recharge = 27, degats = 190 },
    },
}

local function JouerSon(nom, pos, vol, hauteur)
    local chemin = REL .. nom
    SonNV2("raiton/outil", chemin, pos, 90, hauteur or 100, vol or 1)
    hook.Run(E.PREFIXE .. "_Son", game.GetWorld(), chemin, "jouer")
end

local function Reaction(cc, e)
    local P_ = E.PREFIXE
    local seq0, seq1 = "arkaia_raiton_outil_chute", "arkaia_raiton_outil_dxn0"
    local VITE, PHASE, GEL, TENUE = 3.0, 0.75, 0.01, 2.3    -- PROVISOIRE : duree au sol ; clip : au sol apres 0,15 s, au moins 1,8 s
    if cc and cc.cfg and tonumber(cc.cfg.chute) then TENUE = cc.cfg.chute - 1.0 end      -- 08/12 : chute reglee au panel (chute_duree)
    E.EtatAnim(e, { seq = seq0, t0 = CurTime() - 0.02, vitesse = VITE, boucle = false, fin = 0.09, fout = 0, haut = false })     -- QA c4 : PHASE / VITE + 0,02, x VITE doit rester sous la longueur de la sequence (0,867 s), sinon 1 image de pose reelle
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
            E.EtatAnim(e, { seq = seq1, t0 = CurTime(), vitesse = 0.5333, boucle = false, fin = 0.35, fout = 0.3, haut = false })     -- QA c1 : releve seche
        end
    end)
    timer.Simple(TENUE + 1.0, function()
        if not IsValid(e) then return end
        e[P_ .. "_ReacFin"] = nil
        if e[P_ .. "_ReacJeton"] == jeton then E.EtatAnim(e, nil, 0.3) end
    end)
end

E.Definir("outil", {
    nom = "Raiton : Outil scientifique, décharge",
    pcf = PCF,
    systemes = { FX.gerbe, FX.impact },
    sons = { S_RAI, S_ELEC, S_HIT },
    modeles = { "models/ark_nt/ark_nt_mudras.mdl", "models/slayn/arkaia/arkaia_raiton/anims/arkaia_raiton_outil.mdl" },
    mudras = { "singe", "cheval", "serpent" },      -- SetMudras du Raiton_04 de la reference
    gel = false,
    au_sol = true,
    duree_max = 6,
    commun = { chakra = 60, recharge = 35, degats = 150, zone = 250, echelle = 1 },    -- PROVISOIRE
    niveaux = {
        [1] = { degats = 150 }, [2] = { degats = 160, chakra = 64, recharge = 33 }, [3] = { degats = 170, chakra = 68, recharge = 31 },
        [4] = { degats = 180, chakra = 71, recharge = 29 }, [5] = { degats = 190, chakra = 75, recharge = 27 },
    },

    Lancer = function(c)
        local ply = c.ply
        c:Geler(true)
        c:Anim("arkaia_raiton_outil_jet", false, 1, { fin = 0.02, fout = 0.3, sans_sons = true })
        c:Apres(T_BEGIN, function(cc)
            local y = Angle(0, ply:EyeAngles().y, 0)
            -- attach_fire00 du jeu : 69,9 cm devant, 87,1 cm de haut, fixe, a 56 u/m
            local base = ply:GetPos() + y:Forward() * 39.1 + Vector(0, 0, 48.8)
            local aim = ply:GetAimVector()
            local tr = util.TraceLine({ start = ply:EyePos(), endpos = ply:EyePos() + aim * PORTEE_TOUCHE, filter = ply, mask = MASK_SHOT })
            local meilleure, score = nil, CONE_CIBLE
            for _, e in ipairs(cc:Cibles(base, PORTEE_TOUCHE)) do
                local s = (e:WorldSpaceCenter() - base):GetNormalized():Dot(aim)
                if s > score then meilleure, score = e, s end
            end
            local vers = meilleure and meilleure:WorldSpaceCenter() + Vector(0, 0, 12.8) or tr.HitPos      -- QA c1 : trait qui descendait vers le sol : droit depuis la base
            local dir = (vers - base):GetNormalized()
            local ligne = ents.Create("ark_raiton_ligne")
            if not IsValid(ligne) then return end
            ligne:SetPos(base)
            ligne:Spawn()
            ligne:Lancer(base, base + dir * LONGUEUR, CurTime() + T_VISIBLE - T_BEGIN)
            cc:Posseder(ligne)
            cc:Apres(T_FLECHE - T_BEGIN, function(c2)
                JouerSon(S_RAI, base, 0.2)            -- volumes non lisibles dans les XML ; RMS -4 dB : a l'oeil ; QA c1 : 5 dB au-dessus du clip au debut
                JouerSon(S_ELEC, base, 0.5)           -- QA c3 : ~4 dB de trop au premier son
                -- retours de l'user, 07/11 : la ligne traverse les joueurs : toutes les cibles sur la ligne, jusqu'au mur ; fleche invisible, chacune touchee a son passage
                local mur = util.TraceLine({ start = base, endpos = base + dir * PORTEE_TOUCHE, mask = MASK_SOLID_BRUSHONLY })
                local fin_ligne = mur.Fraction * PORTEE_TOUCHE
                local n_son = 0
                local function Frapper(c3, point, vise)
                    if vise then
                        c3:Fx(FX.impact, { pos = point, ang = angle_zero, cp1 = 1, duree = 1.0, libre = true })
                        JouerSon(S_HIT, point, 0.75, 100 - 7 * n_son)      -- QA c4 : queue 4 dB au-dessus du clip ; QA v9 : hauteur differente : pas de peigne entre deux impacts
                        n_son = n_son + 1
                    end
                    for _, e in ipairs(c3:Cibles(point, c3.cfg.zone)) do        -- regle de l'user : projectile = zone a l'impact, une touche par cible et par cast
                        if c3:Toucher(e, { degats = c3.cfg.degats, cle = "outil" }) then Reaction(c3, e) end
                    end
                end
                local n = 0
                for _, e in ipairs(c2:Cibles(base, PORTEE_TOUCHE)) do
                    local v = e:WorldSpaceCenter() - base
                    local d = v:Dot(dir)
                    if d > 0 and d < fin_ligne and (v - dir * d):Length() < RAYON + 16 then
                        n = n + 1
                        c2:Apres(d / VITESSE, function(c3) Frapper(c3, base + dir * d, true) end)
                    end
                end
                if n == 0 then c2:Apres(fin_ligne / VITESSE, function(c3) Frapper(c3, base + dir * fin_ligne, false) end) end
            end)
        end)
        c:Apres(T_VISIBLE + 1.2, function(cc)
            if T_VISIBLE + 1.2 >= T_FIN_ANIM then cc:Geler(false) cc:Fin("fin", true) end
        end)
        c:Apres(T_FIN_ANIM, function(cc) cc:Geler(false) cc:Fin("fin", true) end)
    end,
})


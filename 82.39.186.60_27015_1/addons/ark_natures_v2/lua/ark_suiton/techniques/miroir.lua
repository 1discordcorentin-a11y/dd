-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_suiton/techniques/miroir.lua
-- Suiton : Miroir d'eau (colonne du ciel) - kit Suiton, rang A, PROTOTYPE LOCAL m1 (23/11/2026).
-- Toshi (22/11) : « au-dessus de la tete de l'utilisateur, en tres tres grand, [...] je veux pas une flaque d'eau, je veux un miroir
-- d'eau. Celui du maitre Mizukage dans Storm Connection. En gros, il fait un miroir d'eau qui bloque les attaques. Je veux exactement le
-- meme miroir [...]. Faut qu'il soit grand. Et en gros, il fait sortir une enorme colonne d'eau du ciel. » ; 23/11 : la colonne tombe
-- « sur le point vise » ; « la colonne d'eau, je veux vraiment que ca soit tout le cercle. C'est comme si le cercle se deversait vers le
-- bas, genre qui eclate ».
-- Source : le jeu, Yagura (4e Mizukage, 3ygr), PL_ANM_ATK_FAR00 -> 3ygreff1_cmr_e_begin00 -> 3ygreff1_cmr_e_blt00
-- « やぐら水鏡出現 » (le miroir d'eau apparait) -> fin 3ygreff1_cmr_e_blt00_e1 (S_waterHit). D:\ss_suiton\MANQUANT_SUITON_A.md.
-- Deroule (temps apres les signes) :
--   0 s      le miroir surgit a plat a 400 u au-dessus du lanceur (courbe d'echelle du jeu : x0,1 -> x0,91 en 0,17 s, x1,104 a 2 s),
--            gerbe d'apparition, S_water ; le lanceur est fige pendant la preparation (ADAPTATION).
--   0-2 s    preparation : rides et couronne de vagues qui tournent (UV du jeu) ; S_water toutes les 8 images (ADAPTATION) ;
--            BLOCAGE : tout projectile adverse qui traverse le disque est detruit (fidele : HIT_SKILL_DEFAULT du miroir).
--   2 s      point vise = trace du REGARD au sol a cet instant (monde seul : AUCUN auto-lock, jamais guide vers une cible) ; le miroir
--            glisse au-dessus (0,28-0,65 s) en MONTANT a 1 000 u (m2), geste du bras, S_sliding_water (ADAPTATION).
-- m2 (Toshi : « faut un truc droit qui s'explose au sol » ; « de l'eau foncee », « on voit trop a travers ») : colonne = cylindre DROIT
--            au diametre du miroir qui tombe d'un bloc (~0,23 s) ; IMPACT = explosion radiale (gerbe projetee, embruns hauts, onde de
--            choc, secousse, sons lourds), victimes projetees vers l'exterieur ; puis la colonne se vide par le haut, la flaque reste.
--            Eau foncee et opaque (rendu : entities/ark_suiton_miroir.lua).
-- m3 (relecteur m2b) : plus aucun PCF (voiles gris) ; miroir a 520 u au-dessus de la cible, qui gonfle et pulse 0,25 s avant de
--            se deverser ; recul 200 / haut 220 (le bot restait hors du toit) ; tout le reste dans le rendu de l'entite.
--   ~2,5 s   ECLATEMENT : tout le disque se deverse ; la colonne a le diametre du miroir et tombe en ~0,28 s.
--   ~2,8 s   IMPACT : degats dans le DISQUE du miroir au sol (rayon 340 u), chute + recul radial ; gerbes, flaque, S_waterHit.
--            Pendant que la colonne coule (~0,7 s), qui y entre est touche (une fois par cible).
-- m9 (Toshi sur m8b) : le miroir NAIT directement au-dessus du point vise (1 000 u), charge 1,2 s, puis se deverse sur place.
-- *** PROVISOIRE *** : degats 120 (grille des autres A), chakra, recharge, niveaux, portee 1 600 u, signes (ceux du rang A Suiton_07).

local E = ARK_SUITON
local function SonNV2(id, c, p, n, h, v) local N = ARK_NV2 if N and N.SonPos then return N.SonPos(id, c, p, n, h, v) end sound.Play(c, p, n, h, v) end      -- 06/12 (Slayn : sons adaptes a la taille) : portee du rang, source ramenee dans le monde (ark_nv2/sh_portee_sons.lua)
local PORTEE = 1600
local S_WATER, S_SLIDE, S_HIT = "s_water.wav", "s_sliding_water.wav", "s_waterhit.wav"
local S_SPLASH, S_SABLE = "s_pl_se_water.wav", "s_pl_se_gar_sand1.wav"     -- m2 : impact lourd (sons Storm du kit, copies de la vague)
local PCF_P = "arkaia_storm_suiton_prison"     -- Arkaia : PCF_R (Requin, non livre) retire ; il ne servait plus qu'en commentaire
local Z = Vector(0, 0, 1)

ARK_SUITON_RANGS = ARK_SUITON_RANGS or {}
ARK_SUITON_RANGS["miroir"] = {
    name = "Suiton : Miroir d'eau", kit = "suiton", rank = "A", prereq_grade = "tokubetsu_jonin", max_level = 5, skill_point_cost = 1,
    category = "Suiton", provisoire = true,
    puissance = { degats = 120, zone = 340, portee = PORTEE },
    levels = {
        [1] = { chakra_cost = 90, cooldown = 45, chakra = 90, recharge = 45, degats = 120 },
        [2] = { chakra_cost = 95, cooldown = 43, chakra = 95, recharge = 43, degats = 129 },
        [3] = { chakra_cost = 100, cooldown = 41, chakra = 100, recharge = 41, degats = 138 },
        [4] = { chakra_cost = 105, cooldown = 39, chakra = 105, recharge = 39, degats = 147 },
        [5] = { chakra_cost = 110, cooldown = 37, chakra = 110, recharge = 37, degats = 156 },
    },
}

if SERVER then
    for _, f in ipairs({ S_WATER, S_SLIDE, S_HIT, S_SPLASH, S_SABLE }) do util.PrecacheSound(E.CheminSon("miroir", f)) end
end

-- m4 : chute (anims communes du kit dwn0 puis dxn0) jouee tout de suite a la touche, SANS immobiliser (E.Reaction "chute" fige la
-- cible et annulait la projection ; l'ancienne version attendait l'atterrissage : ~2 s de retard au banc m3b)
local function ChuteDirecte(e)
    if not (IsValid(e) and e:IsPlayer() and e:Alive()) then return end
    local P_ = E.PREFIXE
    local jeton = (e[P_ .. "_ReacJeton"] or 0) + 1
    e[P_ .. "_ReacJeton"] = jeton
    e[P_ .. "_ReacFin"] = CurTime() + 2.1
    E.EtatAnim(e, { seq = "arkaia_doton_garde_dwn0", t0 = CurTime(), vitesse = 1, boucle = false, fin = 0.05, fout = 0, haut = false })
    timer.Simple(1.5, function()
        if IsValid(e) and e:Alive() and e[P_ .. "_ReacJeton"] == jeton then
            E.EtatAnim(e, { seq = "arkaia_doton_garde_dxn0", t0 = CurTime(), vitesse = 1, boucle = false, fin = 0.05, fout = 0.1, haut = false })
        end
    end)
    timer.Simple(2.1, function()
        if not IsValid(e) then return end
        e[P_ .. "_ReacFin"] = nil
        if e[P_ .. "_ReacJeton"] == jeton then E.EtatAnim(e, nil, 0.15) end
    end)
end

local function JouerSon(f, pos, vol, niveau, hauteur)
    local chemin = E.CheminSon("miroir", f)
    SonNV2("suiton/miroir", chemin, pos, niveau or 90, hauteur or 100, vol or 1)
    hook.Run(E.PREFIXE .. "_Son", game.GetWorld(), chemin, "jouer")
end

-- geste de bras tendu vers le point vise (sequence de base du modele joueur ; geste du kit, copie requin)
local function Geste(ply)
    -- 06/12 soir (Slayn : gestes GMod a remplacer) : geste de reference sur le vrai modele (bras leves puis rabattus : le miroir s'abat), sinon le geste d'avant
    local MN = ARK_MUDRAS_NV2
    local w = MN and MN.GesteWos and MN.GesteWos(ply, "d41nj2")
    if w then return w end
    local nom
    for _, act in ipairs({ ACT_SIGNAL_FORWARD, ACT_GMOD_GESTURE_ITEM_THROW, ACT_HL2MP_GESTURE_RANGE_ATTACK_GRENADE }) do
        local sid = act and ply:SelectWeightedSequence(act)
        if sid and sid >= 0 then nom = ply:GetSequenceName(sid) break end
    end
    if not nom then return nil end
    net.Start(E.NET_ANIM)
        net.WriteEntity(ply)
        net.WriteString(nom)
        net.WriteBool(false)
        net.WriteFloat(1)
    net.SendPVS(ply:GetPos())
    return nom
end

-- hauteur du miroir au-dessus de p (sol) : 400 u, moins sous un plafond (au moins 160 u)
local function Hauteur(p, H)
    H = H or E.MIROIR.haut
    local tr = util.TraceLine({ start = p + Z * 20, endpos = p + Z * (H + 90), mask = MASK_SOLID_BRUSHONLY })
    if tr.Hit then return math.max(160, (tr.HitPos.z - p.z) - 90) end
    return H
end

local function SolSous(p, bas)
    local tr = util.TraceLine({ start = p + Z * 40, endpos = p - Z * (bas or 2000), mask = MASK_SOLID_BRUSHONLY })
    return tr.Hit and tr.HitPos or nil
end

E.Definir("miroir", {
    nom = "Suiton : Miroir d'eau",
    -- Arkaia : precaches requin_sortie / requin_geyser retires (Requin non livre ; leurs FxLibre sont tous en commentaire).
    systemes = { PCF_P .. "_eclat", "arkaia_storm_suiton_bruine_sol" },
    sons = {},
    modeles = { "models/ark_nt/ark_nt_mudras.mdl", "models/slayn/arkaia/arkaia_doton/anims/arkaia_doton_garde.mdl" },
    mudras = { "chien", "dragon", "rat", "cheval", "lievre" },      -- PROVISOIRE : signes du rang A Suiton_07 de la reference (vague)
    gel = true,                                                     -- fige pendant la preparation (ADAPTATION), relache au lacher
    duree_max = 7.5,
    commun = { chakra = 90, recharge = 45, degats = 120, zone = 340 },     -- PROVISOIRE
    niveaux = {
        [1] = { degats = 120 }, [2] = { degats = 129, chakra = 95, recharge = 43 }, [3] = { degats = 138, chakra = 100, recharge = 41 },
        [4] = { degats = 147, chakra = 105, recharge = 39 }, [5] = { degats = 156, chakra = 110, recharge = 37 },
    },

    Lancer = function(c)
        local ply = c.ply
        local MI = E.MIROIR
        local pied = ply:GetPos()
        -- m9 (Toshi sur m8b : « quand la zone apparait, elle apparait directement au-dessus de la tete des adversaires ») : le POINT
        -- VISE est pris des le lancer (trace du regard, MONDE seul : AUCUN auto-lock) ; le miroir NAIT au-dessus de ce point (grandit en
        -- tournant, charge visible), puis s'y deverse. Plus de naissance au-dessus du lanceur ni de vol vers la cible (m1-m8b).
        local oeil, aim = ply:EyePos(), ply:GetAimVector()
        local tr = util.TraceLine({ start = oeil, endpos = oeil + aim * PORTEE, mask = MASK_SOLID_BRUSHONLY })
        local p = tr.Hit and tr.HitPos or (oeil + aim * PORTEE)
        local sol = SolSous(p + Z * 5, 3000) or Vector(p.x, p.y, pied.z)
        local h = Hauteur(sol, MI.haut_cible)               -- m9 : 1 000 u au-dessus du point vise (m7 : 1 400)
        local centre = sol + Z * h
        local mir = E.MiroirEau({ lanceur = ply, centre = centre, sol = sol, journal = function(...) c:Journal(...) end })
        if not IsValid(mir) then c:Fin("erreur") return end
        c.miroir = mir
        c:Posseder(mir, true)
        JouerSon(S_WATER, centre, 1)
        c:Journal("miroir : apparition a %d u au-dessus du point vise (a %d u du lanceur), preparation %.1f s", math.floor(h),
            math.floor(Vector(sol.x - pied.x, sol.y - pied.y, 0):Length()), MI.prep)
        -- preparation : S_water toutes les 8 images (ADAPTATION : cadence des skills de Yagura)
        c.prep_sons = 0
        c:Repeter(8 / 30, function(c2)
            if c2.lache then return false end
            c2.prep_sons = c2.prep_sons + 1
            if c2.prep_sons % 2 == 0 and IsValid(mir) then JouerSon(S_WATER, mir:GetDepart(), 0.35, 80) end
        end)

        c:Apres(MI.prep, function(c2)
            if not IsValid(mir) then c2:Fin("miroir absent") return end
            c2.lache = true
            local cible = centre
            local dg, dimp, hc = mir:Lacher(cible, sol)
            c2:Geler(false)
            local geste = Geste(ply)
            JouerSon(S_SLIDE, mir:GetDepart(), 1)
            c2:Journal("miroir : se deverse sur place (sol %s), eclatement +%.2f s, impact +%.2f s (chute %d u), geste %s",
                tostring(sol), dg, dimp, math.floor(hc), tostring(geste))
            -- ECLATEMENT : le disque se deverse (gerbes tout autour du bord, au ciel)
            c2:Apres(dg, function(c3)
                local R = MI.rayon * MI.s_u * 1.104
                for k = 0, 9 do
                    local a = k * math.pi / 5 + 0.3
                    -- m3 (voiles gris) : E.FxLibre(PCF_P .. "_eclat", cible + Vector(math.cos(a), math.sin(a), 0) * R * 0.92 - Z * 20, angle_zero, 1.2, 2.2)
                end
                -- m3 (voiles gris) : E.FxLibre(PCF_R .. "_sortie", cible - Z * 30, angle_zero, 1.2, 3.0)
                JouerSon(S_WATER, cible, 1, 95)
                c3:Journal("miroir : eclatement a %.2f s, colonne au diametre du miroir (%d u)", CurTime() - c3.debut, math.floor(2 * R))
            end)
            -- IMPACT au sol : degats dans le disque du miroir (rayon 340 u), puis tant que la colonne coule
            c2:Apres(dimp, function(c3)
                local R = MI.rayon * MI.s_u * 1.104
                local degats = c3.cfg.degats or 120
                -- m2 : EXPLOSION au sol (sommet du film) : gerbes tout autour + embruns qui montent haut, secousse, sons lourds
                for k = 0, 11 do
                    local a = k * math.pi / 6
                    -- m3 (voiles gris) : E.FxLibre(PCF_P .. "_eclat", sol + Vector(math.cos(a), math.sin(a), 0) * R * 1.0 + Z * 8, angle_zero, 1.4, 3.2)
                end
                for k = 0, 5 do
                    local a = k * math.pi / 3 + 0.5
                    -- m3 (voiles gris) : E.FxLibre(PCF_R .. "_geyser", sol + Vector(math.cos(a), math.sin(a), 0) * R * 0.85 + Z * 4, angle_zero, 2.0, 2.0)
                end
                -- m3 (voiles gris) : E.FxLibre("arkaia_storm_suiton_bruine_sol", sol + Z * 2, angle_zero, 2.6, 3.5)
                util.ScreenShake(sol, 14, 40, 0.2, 2600)              -- m4 : secousse 0,2 s (relecteur m3b)
                JouerSon(S_HIT, sol, 1, 100, 100)
                JouerSon(S_HIT, sol + Z * 100, 1, 100, 72)              -- meme impact transpose grave : poids
                JouerSon(S_SPLASH, sol, 1, 100, 85)
                JouerSon(S_SABLE, sol, 0.7, 95, 80)
                local noms = {}
                local function Zone(c4)
                    for _, e in ipairs(c4:Cibles(sol + Z * 60, R + 120)) do
                        local ep = e:GetPos()
                        local dxy = math.sqrt((ep.x - sol.x) ^ 2 + (ep.y - sol.y) ^ 2)
                        if dxy <= R and ep.z > sol.z - 60 and ep.z < cible.z then
                            -- m2 : l'explosion PROJETTE vers l'exterieur (m2b : recul 330 u/s (420), haut 280 u/s), chute a l'atterrissage
                            if c4:Toucher(e, { degats = degats, cle = "miroir", recul = 200, haut = 220, depuis = sol, recul_entier = true }) then
                                ChuteDirecte(e)                  -- m4 : chute jouee A L'IMPACT (relecteur m3b : reaction 2 s trop tard)
                                noms[#noms + 1] = e:IsPlayer() and e:Nick() or e:GetClass()
                            end
                        end
                    end
                end
                Zone(c3)
                c3:Journal("miroir : IMPACT a %.2f s, disque %d u, %d victime(s) : %s", CurTime() - c3.debut, math.floor(R), #noms, table.concat(noms, ", "))
                -- la colonne coule encore ~queue s : qui y entre est touche (une fois)
                local fin = CurTime() + MI.queue_imp + E.MiroirTempsQueue(hc)          -- m2 : jusqu'a ce que la colonne soit vide
                c3.n_coulee = 0
                c3:Repeter(0.1, function(c4)
                    Zone(c4)
                    -- m10 (coulee de 2 s) : bruit d'eau entretenu au pied toutes les 0,5 s ; la zone reste dangereuse (une fois par cible)
                    c4.n_coulee = c4.n_coulee + 1
                    if c4.n_coulee % 5 == 0 and CurTime() < fin - 0.3 then JouerSon(S_SPLASH, sol, 0.5, 90, 95) end
                    if CurTime() >= fin then
                        -- fin du jeu (_e1 : fumee + eclats + gerbes, S_waterHit) : petites gerbes DA pc8 sur la flaque
                        for k = 0, 3 do
                            local a = k * math.pi / 2 + 0.6
                            -- m3 (voiles gris) : E.FxLibre(PCF_P .. "_eclat", sol + Vector(math.cos(a), math.sin(a), 0) * R * 0.5 + Z * 6, angle_zero, 1.0, 1.4)
                        end
                        JouerSon(S_HIT, sol, 0.55, 90)
                        c4:Journal("miroir : la colonne est vide a %.2f s, %d victime(s) : %s", CurTime() - c4.debut, #noms, table.concat(noms, ", "))
                        c4:Fin("touche", true)
                        return false
                    end
                end)
            end)
        end)
    end,

    -- annulation avant l'eclatement (mort, arme, banc...) : le miroir eclate sur place, sans degats
    Nettoyer = function(c, motif)
        if motif == "touche" then return end
        local m = c.miroir
        if IsValid(m) and (m:GetTEcl() <= 0 or CurTime() < m:GetTEcl()) then m:Annuler() end
    end,
})


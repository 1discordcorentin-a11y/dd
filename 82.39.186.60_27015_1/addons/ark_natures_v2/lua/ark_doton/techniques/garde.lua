-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_doton/techniques/garde.lua
-- Doton : Garde de pierre (Earth Style: Weighted Boulder Jutsu) - le jeu, Onoki (2tkg), Ninjutsu 1
-- (PL_ANM_SKL01_ACT_1 -> anim 2tkgskl1_s). Kit Doton, rang D, PROTOTYPE LOCAL (rien n'est pousse).
--
-- DECISION DE L'USER (05/11 soir, « enft on s en fiche sa ceras des Mudra a la place de l animation ») : plus d'anim d'Onoki sur le lanceur, MUDRAS avant le lancement
-- (sv_mudras.lua ; signes = ceux du Doton_02, projectiles de roche, 2 signes). L'anim 2tkgskl1_* decrite ci-dessous ne sert plus que de reference de temps (image 8, 0,767 + 0,433 s).
-- Comportement = celui du jeu et du clip (storm-onoki-garde-pierre, aosXPwxltQQ 67,3-71,7 s) : Onoki souleve CINQ rochers autour de
-- lui et les projette en ligne vers la cible. Aucune armure de pierre.
--   * anim d'origine 2tkgskl1_s (23 images = 0,767 s) puis 2tkgskl1_e (13 images = 0,433 s) : s[derniere] == l[0] == e[0] (0,0 deg
--     mesure), la tenue l n'est pas jouee (regle user : pas de charge) ; a l'image 8 de s : NINJUTSU_BULLET (5 rochers
--     2tkgeff1_skl01_e_begin01..05, tous a l'image 0) et NINJUTSU_EFF (2tkgeff1_sklef_e_begin00 : aux images 1, 6, 12 la poussiere de terre
--     1efc_ge_d03 aux reperes ef002, ef004, ef001, avec S_dive_rock) ;
--   * rochers : entities/ark_doton_roche.lua (levee puis vol, donnees d'origine, orientes sur la vitesse) ;
--   * impacts : effet + son du XML par rocher / phase (iwa_e_hit01 = impact_a + S_brk_rock, iwa_e_hit02 = impact_b + S_bodyAtk) ;
--   * victime : chute du jeu (DMG_2TKG_SKL : meme groupe 8 que DOWN0) = dwn0 puis dxn0 des anims communes 1cmn, sans recul.
-- Sources de chaque valeur : XML decodes dans D:\ss_doton\donnees\skill\xml ; fiche D:\ss_doton\inventaire\D_garde_de_pierre.txt.
--
-- *** PROVISOIRE *** (decision Core 05/11, aucune valeur de jeu fixee pour le Doton ; l'user decidera) : degats, zone d'impact, chakra,
-- recharge, touche, niveaux, cone de prise de cible. Grille D des autres kits (D:\ss_ermite\RANGS_GRADES_ERMITE.md) reprise telle quelle.
-- ADAPTATION AOE (decision Core 05/11, a faire confirmer) : l'impact du jeu est ponctuel (rayon de touche 40 cm) ; il devient une zone de
-- rayon PROV.zone autour du point d'impact (une seule touche de degats par cible et par cast). Aucun effet visuel n'est ajoute.
-- DECISION DE L'USER (05/11, « je veux les assets de reference, le meme Doton qu'il y a la-bas ») : pierres et hit d'impact = assets du Doton de la reference (Unreal, pack arkaia-game,
-- VFX/Mkhize ; PAS Storm ni SS). Precision de l'user : les gros cailloux gardent les MAILLAGES Storm (2tkgeff1_skl01..05) avec la TEXTURE de reference du rocher du Doton_05 ; hit : NS_Doton_Rang_A_Hit
-- taille 0,2, anneau retravaille (outils\fx_anneau_noir.py). De Storm restent : anim d'Onoki, 5 rochers et leurs maillages, trajectoires, cadence, sons.
-- ECART AU JEU (decision Core 05/11, a faire trancher par l'user) : le jeu pose debris et fumee d'impact au point de contact ; ici ils sont
-- poses AU SOL sous la victime (aucun effet de terre sur le corps des victimes : reaction de hit + son d'origine seulement).

local E = ARK_DOTON
local C = "garde"
local PCF = "arkaia_doton_garde_fx"
local U = E.U or 0.576                              -- u par cm Storm (Onoki 1,25 m -> joueur 72 u)
local P = E.PREFIXE

-- ---- PROVISOIRE : valeurs de gameplay (sh_doton_rangs.lua) ----
local PROV = {
    degats = 100, chakra = 35, recharge = 25,       -- grille D niveau 1
    zone = 150,                                     -- u : zone d'impact (grille D)
    cone_cible = 45, portee_cible = 2100,           -- prise de cible : demi-angle = ViewingAngle 90 de l'action 0 ; portee = vol maximal des donnees (~2000 u)
}

-- ---- DONNEES D'ORIGINE (XML / Anm de 2tkgeff1, 30 i/s) ----
local IMG_BULLET = 8                                -- NINJUTSU_BULLET / NINJUTSU_EFF : image 8 de 2tkgskl1_s
local H006 = 80 * U                                 -- factice h006 de 2tkgskl1_s : 80 cm devant la racine du lanceur, au sol
-- poussiere de terre (sklef -> wh1 -> whtchi1 = 1efc_ge_d03) : delais = donnees (images 1, 6, 12) ; positions relatives a h006, axes Source (u).
-- 05/11 : positions RELEVEES SUR LE CLIP (images 52, 58, 100, reprojetees au sol avec la camera du banc) : une seule nappe devant et a droite du lanceur.
-- Les reperes ef002 / ef004 / ef001 des donnees, a 190 u les uns des autres, la mettent aussi derriere et a gauche : aucune rotation ne les recale (cause non trouvee).
local POUSSIERE = {
    { t = 1 / 30,  dec = Vector(44, -55, 0) },          -- ef002 (donnees : 77,2 ; 0,3)
    { t = 6 / 30,  dec = Vector(54, -30, 0) },          -- ef004 (donnees : -55,8 ; 37,0)
    { t = 12 / 30, dec = Vector(60, -60, 0) },          -- ef001 (donnees : -112,6 ; -46,5)
}

local DUREE_ANIM = 0.7667 + 0.4333                  -- 2tkgskl1_s + 2tkgskl1_e : temps d'origine du cast (blocage), l'anim n'est plus jouee
local FX = {
    sol_terre = PCF .. "_sol_terre",                -- 1efc_ge_d03
    hit = "arkaia_doton_zk_hit",                    -- NS_Doton_Rang_A_Hit taille 0,2 (reference, impact du Doton_05)
}
local S = { senko = "s_senko.wav", brk = "s_brk_rock.wav", corps = "s_bodyatk.wav", dive = "s_dive_rock.wav" }

local SYSTEMES = { FX.sol_terre, FX.hit, PCF .. "_anneaux_air_trainee" }
for kk = 0, 23 do
    SYSTEMES[#SYSTEMES + 1] = string.format("%s_anneau_depart_c%02d", PCF, kk)
    for _, pp in ipairs({ 0, 20, 40 }) do SYSTEMES[#SYSTEMES + 1] = string.format("%s_anneaux_air_p%02d_c%02d", PCF, pp, kk) end
end

local function SolSous(pos)
    local tr = util.TraceLine({ start = pos + Vector(0, 0, 48), endpos = pos - Vector(0, 0, 200), mask = MASK_SOLID_BRUSHONLY })
    if tr.Hit and not tr.StartSolid then return tr.HitPos end
    return pos
end

local function SonEn(c, f, pos) c:SonPos(f, pos, 85) end

-- 27/11 DA « PIERRE + CHAKRA » (Toshi : Doton « trop simple ») : RENDU seulement. Les memes evenements, aux memes instants et aux memes
-- endroits, declenchent des effets DESSINES en Lua (ark_doton/cl_pierre_chakra.lua) au lieu des PCF : poussiere de terre 1efc_ge_d03 ->
-- volutes ocre dessinees ; hit NS_Doton_Rang_A_Hit (dome sombre) -> eclair, onde, fissures ambre, debris dessines, eclats, volutes ;
-- en plus a la levee : fissures lumineuses sous le lanceur et a la sortie de chaque rocher. Degats, zone, minutages, sons : inchanges.
-- 0 = rendu valide du 06/11 (PCF).
local CV_PC = CreateConVar("ark_doton_pierre_chakra", "0", { FCVAR_REPLICATED }, "Doton : DA Pierre + chakra (1) ou rendu PCF du 06/11 (0)")
local function PCA() return CV_PC:GetBool() end
E.PC_Actif = PCA
-- 27/11 (2e demande, Toshi : « Le Doton, par petites touches ») : RETOUCHES DISCRETES sur la version validee (ark_doton/cl_retouches.lua) :
-- poussiere brune plus dense et plus nette (remplace 1efc_ge_d03), impact plus fort EN PLUS du hit valide (debris et eclats qui
-- retombent et restent au sol, terre fendue sombre), rochers mieux eclaires. 0 = rendu valide exact du 06/11.
local CV_RT = CreateConVar("ark_doton_retouches", "1", { FCVAR_REPLICATED }, "Doton : retouches discretes du rang D (1) ou rendu valide du 06/11 (0)")
local function RTA() return CV_RT:GetBool() and not PCA() end
E.RT_Actif = RTA

E.Definir(C, {
    nom = "Doton : Garde de pierre",
    pcf = PCF,
    systemes = SYSTEMES,
    sons = { S.senko, S.brk, S.corps, S.dive },
    mudras = { "rat", "serpent" },                  -- SetMudras du Doton_02 de la reference
    modeles = { "models/slayn/arkaia/arkaia_doton/anims/arkaia_doton_garde.mdl", "models/ark_nt/ark_nt_mudras.mdl",
                "models/slayn/arkaia/arkaia_doton/roches/arkaia_doton_roche_1.mdl", "models/slayn/arkaia/arkaia_doton/roches/arkaia_doton_roche_2.mdl",
                "models/slayn/arkaia/arkaia_doton/roches/arkaia_doton_roche_3.mdl", "models/slayn/arkaia/arkaia_doton/roches/arkaia_doton_roche_4.mdl",
                "models/slayn/arkaia/arkaia_doton/roches/arkaia_doton_roche_5.mdl",
                "models/arkaia_dz/d2/a_hit_s02_rock_burst000.mdl", "models/arkaia_dz/d2/a_hit_s02_rock_burst001.mdl",
                "models/arkaia_dz/d2/a_hit_s02_rock_burst002.mdl", "models/arkaia_dz/d2/a_hit_s02_rock_burst003.mdl" },
    gel = true,
    au_sol = true,
    duree_max = 8,
    commun = {
        chakra = PROV.chakra, recharge = PROV.recharge,         -- PROVISOIRE
        degats = PROV.degats, zone = PROV.zone,                 -- PROVISOIRE
        cone_cible = PROV.cone_cible, portee_cible = PROV.portee_cible,   -- PROVISOIRE
        echelle = 1,                                            -- CP1 des PCF (construits a K = 0,576 u/cm) : nominal
    },
    niveaux = {                                                 -- PROVISOIRE : grille D des autres kits
        [1] = { degats = 100 }, [2] = { degats = 110, chakra = 38, recharge = 23 }, [3] = { degats = 120, chakra = 40, recharge = 22 },
        [4] = { degats = 130, chakra = 42, recharge = 20 }, [5] = { degats = 140, chakra = 45, recharge = 18 },
    },

    Lancer = function(c)
        local ply = c.ply
        c:Geler(true)
        -- 06/12 soir (Slayn) : geste sur le vrai modele : paume poussee, les rochers partent (l'anim d'Onoki ne se joue plus)
        if ARK_MUDRAS_NV2 and ARK_MUDRAS_NV2.GesteWos then ARK_MUDRAS_NV2.GesteWos(ply, "airpalm") end
        c.restants = 5
        c.t_fin_anim = CurTime() + DUREE_ANIM
        c:Apres(IMG_BULLET / 30, function(cc) cc.def.Depart(cc) end)
        c:Apres(DUREE_ANIM, function(cc) cc:Geler(false) end)
    end,

    -- image 8 : les 5 rochers (levee simultanee) + poussiere de terre
    Depart = function(c)
        local cfg, ply = c.cfg, c.ply
        local yaw = ply:EyeAngles().y
        local av = Angle(0, yaw, 0):Forward()
        local origine = ply:GetPos() + av * H006                  -- h006 : au sol, 80 cm devant la racine du lanceur
        if not ply:IsOnGround() then origine = SolSous(origine) end      -- 08/12 : lance en l'air, les rochers sortent du sol
        c.origine, c.yaw = origine, yaw
        local cible = c:CibleVisee(cfg.cone_cible, cfg.portee_cible)
        if PCA() then                                        -- 27/11 : fissures lumineuses et cailloux a la sortie des rochers
            c:Fx("arkaia_doton_pc_levee", { pos = origine, ang = Angle(0, yaw, 0), cp1 = 1, duree = 3, libre = true })
        end
        for k = 1, 5 do
            local r = E.Roche({
                k = k, origine = origine, yaw = yaw, lanceur = ply, cible = cible,
                SurLancer = function(ent, pos, dir) c.def.Lance(c, k, pos, dir) end,
                SurHassya = function(ent, pos, dir) c.def.Hassya(c, k, pos, dir) end,
                SurImpact = function(ent, pos, normale, touche, phase) c.def.Impact(c, k, pos, normale, touche, phase) end,
                SurTouchePendantLevee = function(ent, pos, touche) c.def.ToucheLevee(c, k, pos, touche) end,
                SurFin = function(ent, pos) c.def.Fini(c) end,
            })
            if IsValid(r) then c:Posseder(r) else c.def.Fini(c) end
        end
        for _, p in ipairs(POUSSIERE) do
            c:Apres(p.t, function(cc)
                local s = SolSous(origine + LocalToWorld(p.dec, angle_zero, vector_origin, Angle(0, yaw, 0)))
                if PCA() then
                    cc:Fx("arkaia_doton_pc_poussiere", { pos = s, ang = Angle(0, yaw, 0), cp1 = 1, duree = 1.5, libre = true })
                elseif RTA() then
                    cc:Fx("arkaia_doton_rt_poussiere", { pos = s, ang = Angle(0, yaw, 0), cp1 = 1, duree = 1.6, libre = true })
                else
                    cc:Fx(FX.sol_terre, { pos = s, ang = angle_zero, cp1 = 1, duree = 1.0, libre = true })
                end
                SonEn(cc, S.dive, s)                             -- S_dive_rock (whtchi1)
            end)
        end
    end,

    -- depart de vol d'un rocher : S_senko (SoundEffect de l'action 0 de blt0N)
    Lance = function(c, k, pos, dir)
        SonEn(c, S.senko, pos)
    end,

    -- 5e rocher, image 8 de son vol : 2tkgeff1_hassya_e_begin (Anm 1efc_ring_ptc04, cerceau perpendiculaire au vol)
    Hassya = function(c, k, pos, dir)
        if k ~= 5 then return end                      -- XML : SEUL blt05 lance 2tkgeff1_hassya_e_begin (verifie dans blt01..04 : absent)
        local cap = math.Round((dir:Angle().y % 360) / 15) % 24
        c:Fx(string.format("%s_anneau_depart_c%02d", PCF, cap), { pos = pos, ang = angle_zero, cp1 = 1, duree = 0.6, libre = true })
    end,

    -- impact : effet + son du XML (par rocher et phase d'action), zone de degats (PROVISOIRE), chute de la victime
    Impact = function(c, k, pos, normale, touche, phase)
        local cfg = c.cfg
        local perso = IsValid(touche) and (touche:IsPlayer() or touche:IsNPC() or touche:IsNextBot())
        local a_ou_b
        if perso then
            if phase == 0 then a_ou_b = (k <= 2) and "a" or "b"        -- blt01/02 : hit01 ; blt03..05 : hit02 (action 0)
            else a_ou_b = (k <= 2) and "b" or "a" end                  -- action 2 : blt01/02 : hit02 ; blt03..05 : hit01
        else
            a_ou_b = "b"                                               -- monde : iwa_e_hit02 (axe haut)
        end
        local sol = SolSous(perso and touche:GetPos() or pos)          -- ECART : au sol (decision Core 05/11), le jeu : au point de contact
        -- 5 rochers arrivent en ~0,24 s au meme point (au Doton_05, ils sont espaces) : 5 hits superposes = dome noir et a-coups de 0,35 a 2,7 s au banc. Un seul hit par zone et par rafale ; les sons restent par rocher.
        if not (c.hit_t and CurTime() - c.hit_t < 0.6 and c.hit_pos:DistToSqr(sol) < 300 * 300) then
            c.hit_t, c.hit_pos = CurTime(), sol
            if PCA() then
                c:Fx("arkaia_doton_pc_impact", { pos = sol, ang = Angle(0, c.yaw or 0, 0), cp1 = 1, duree = 4.0, libre = true })
            else
                c:Fx(FX.hit, { pos = sol, ang = angle_zero, cp1 = 1, duree = 4.0, libre = true })
                if RTA() then c:Fx("arkaia_doton_rt_impact", { pos = sol, ang = Angle(0, c.yaw or 0, 0), cp1 = 1, duree = 4.0, libre = true }) end
            end
        elseif PCA() then                                              -- 27/11 : rocher suivant au meme endroit = petit choc dessine
            c:Fx("arkaia_doton_pc_choc", { pos = pos, ang = Angle(0, c.yaw or 0, 0), cp1 = 1, duree = 3.0, libre = true })
        elseif RTA() then                                              -- 27/11 retouches : quelques eclats de plus
            c:Fx("arkaia_doton_rt_choc", { pos = pos, ang = Angle(0, c.yaw or 0, 0), cp1 = 1, duree = 3.0, libre = true })
        end
        SonEn(c, a_ou_b == "a" and S.brk or S.corps, pos)              -- S_brk_rock (hit01) / S_bodyAtk (hit02)
        for _, e in ipairs(c:Cibles(pos, cfg.zone)) do
            if c:Toucher(e, { degats = cfg.degats, cle = "garde" }) then E.Reaction(c, e, "chute") end
        end
        c.def.Fini(c)
    end,

    -- rocher en levee touchant un perso (HitAttach, action 1 du XML begin0N) : iwa_e_hit00 (impact_c + S_brk_rock) ; le rocher part quand meme
    ToucheLevee = function(c, k, pos, touche)
        local cfg = c.cfg
        local sol = SolSous(touche:GetPos())
        if PCA() then
            c:Fx("arkaia_doton_pc_impact", { pos = sol, ang = Angle(0, c.yaw or 0, 0), cp1 = 0.7, duree = 4.0, libre = true })
        else
            c:Fx(FX.hit, { pos = sol, ang = angle_zero, cp1 = 1, duree = 4.0, libre = true })
            if RTA() then c:Fx("arkaia_doton_rt_impact", { pos = sol, ang = Angle(0, c.yaw or 0, 0), cp1 = 0.7, duree = 4.0, libre = true }) end
        end
        SonEn(c, S.brk, pos)
        if c:Toucher(touche, { degats = cfg.degats, cle = "garde" }) then E.Reaction(c, touche, "chute") end
    end,

    -- un rocher de moins ; le cast vit jusqu'a la fin du dernier rocher ET de l'anim
    Fini = function(c)
        c.restants = (c.restants or 1) - 1
        if c.restants <= 0 then
            c:Apres(math.max(0.15, (c.t_fin_anim or 0) - CurTime() + 0.05), function(cc) cc:Fin("fin", true) end)
        end
    end,
})


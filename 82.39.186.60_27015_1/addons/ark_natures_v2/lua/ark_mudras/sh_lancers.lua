-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_mudras/sh_lancers.lua
-- ark_mudras/sh_lancers.lua (26/11/2026) : ANIMS DE LANCER / Storm jouees JUSTE APRES les signes (demande de Toshi : « Matte les
-- tech de reference ... il y a pas mal d'animations de crachat de Katon etc. »). Meme proxy que les signes (cl_proxy.lua) : le dernier signe
-- se fond en 0,12 s dans l'anim de lancer (pas d'image debout entre les deux), et la technique part (lancer()) au moment ou l'anim
-- « sort » le jutsu (feu qui sort de la bouche, paumes au sol, poussee...).
--
-- Anims : SSAnims cuits de la reference (ArkaiaCore/ArkaiaAnimations/SSAnims, ACL 25 i/s) -> storm2smd (chaine des mudras
-- d'octobre) -> modele d'anims DEDIE models/ark_mudras/lancers_zk.mdl (sequences ark_lancer_<cle>, meme squelette que mudras_zk.mdl).
-- Outils : D:\ss_mudras\outils\convertir_lancers.py, construire_lancers_mdl.py ; inventaire : D:\ss_mudras\_travail\anims_lancer.
--
-- Programme d'une technique (M.TECH[nature][rang]) : avance = s entre lancer() et le moment ou la technique du kit SORT (feu, lame,
-- paume au sol...) ; segs = anims jouees a la suite : { a = cle, tau = instant de sortie de cette anim (s apres lancer(), 1er seg :
-- avance), gel = { t, d } (pose tenue d s a l'instant t de l'anim), de = depart dans l'anim (saute la garde de depart), fin = coupe,
-- v = vitesse, fondu, fout }.
-- Le 1er seg demarre a la fin des signes ; si sa sortie arrive avant celle du kit, le dernier signe est tenu un peu plus.
local M = ARK_MUDRAS_NV2

M.MODELE_LANCERS = "models/ark_mudras/lancers_zk.mdl"
M.FONDU_LANCER = 0.12

-- cle -> sequence, duree (s), sortie (s dans l'anim), anim de reference d'origine
M.LANCERS = {
    fireball      = { seq = "ark_lancer_fireball",      duree = 1.44, sortie = 0.54, zk = "Shoot_CustomMan_Ninjutsu_Fireball_Lv3" },        -- crachat (main a la bouche)
    phoenix       = { seq = "ark_lancer_phoenix",       duree = 1.80, sortie = 0.71, zk = "Shoot_CustomMan_Ninjutsu_PhoenixFlower" },       -- crachat de projectiles
    ash_shoot     = { seq = "ark_lancer_ash_shoot",     duree = 1.40, sortie = 0.46, zk = "Shoot_CustomMan_Ninjutsu_D53NJ1_ShootingAsh" },  -- cendres d'Asuma
    destroyer_end = { seq = "ark_lancer_destroyer_end", duree = 2.56, sortie = 1.18, zk = "Shoot_CustomMan_Ninjutsu_DestroyerFlame_End" },  -- grande inspiration + souffle geant
    uchihaflame   = { seq = "ark_lancer_uchihaflame",   duree = 1.76, sortie = 0.92, zk = "Shoot_CustomMan_Ninjutsu_UchihaFlameForm" },     -- paumes frappees au sol
    kunai_front   = { seq = "ark_lancer_kunai_front",   duree = 2.04, sortie = 0.60, zk = "Throw_CustomMan_Throw_Kunai_Front" },            -- lancer de kunai
    greatbreach   = { seq = "ark_lancer_greatbreach",   duree = 2.32, sortie = 0.44, zk = "Shoot_CustomMan_Ninjutsu_GreatBreach" },         -- grand souffle (Daitoppa)
    severingwave  = { seq = "ark_lancer_severingwave",  duree = 2.60, sortie = 0.52, zk = "Shoot_CustomMan_Ninjutsu_SeveringWave" },        -- souffle, bras ouverts
    d41nj2        = { seq = "ark_lancer_d41nj2",        duree = 1.00, sortie = 0.43, zk = "Heal_CustomMan_Ninjutsu_D41NJ2" },               -- bras leves puis rabattus vers le sol
    almightypush  = { seq = "ark_lancer_almightypush",  duree = 2.20, sortie = 0.52, zk = "Attack_CustomMan_Ninjutsu_AlmightyPush_Start" },  -- repousse tout (bras ouverts)
    d24nj1        = { seq = "ark_lancer_d24nj1",        duree = 4.36, sortie = 0.80, zk = "Heal_CustomMan_Ninjutsu_D24NJ1" },               -- tornade (reference Katon_07 / Futon_10)
    gfb_start     = { seq = "ark_lancer_gfb_start",     duree = 1.24, sortie = 1.20, zk = "Shoot_CustomMan_Ninjutsu_GiantFlameBombs_Start" },
    gfb_loop      = { seq = "ark_lancer_gfb_loop",      duree = 0.36, sortie = 0.00, zk = "Shoot_CustomMan_Ninjutsu_GiantFlameBombs_Loop" },
    gfb_end       = { seq = "ark_lancer_gfb_end",       duree = 0.76, sortie = 0.00, zk = "Shoot_CustomMan_Ninjutsu_GiantFlameBombs_End" },
    airpalm       = { seq = "ark_lancer_airpalm",       duree = 1.48, sortie = 0.58, zk = "Heal_CustomMan_Ninjutsu_AirPalm" },              -- paume poussee
    waterprison   = { seq = "ark_lancer_waterprison",   duree = 5.64, sortie = 1.92, zk = "Defend_CustomMan_Ninjutsu_WaterPrison" },        -- bras tendu tenu
}
for _, l in pairs(M.LANCERS) do M.ANIMS[l.seq] = { mdl = M.MODELE_LANCERS, duree = l.duree } end

-- 06/12/2026 soir (Slayn : « le katon, il n'y a plus d'animation sur la technique de katon. C'est pas normal ») : sans corps proxy
-- (ark_nv2_anims_proxy 0), chaque anim de lancer se joue sur le VRAI modele par ARK_ANIM. Ce sont les memes anims de reference, deja dans
-- les extensions wOS du serveur (anim_extension_cyber / cancer, article 6), a 30 i/s au lieu de 25 (durees x 0,83 environ).
-- sv_mudras.lua (M.JouerPlanNatif) les cale sur le meme instant de sortie que le proxy. cle -> { au sol, en l'air (si elle existe) }.
-- Une cle absente (anim d'un autre addon, ex. Fuinjutsu) : sequence deduite de son nom de reference (M.WosDeZk).
M.LANCERS_WOS = {
    fireball      = { "arkaia_ninjutsu_trow_fireball_lv3", "arkaia_ninjutsu_trow_aerial_fireball_lv3" },
    phoenix       = { "arkaia_ninjutsu_trow_phoenixflower", "arkaia_ninjutsu_trow_aerial_phoenixflower" },
    ash_shoot     = { "arkaia_ninjutsu_trow_d53nj1_shootingash", "arkaia_ninjutsu_attack_aerial_d53nj1_shootingash" },
    destroyer_end = { "arkaia_ninjutsu_trow_destroyerflame_end", "arkaia_ninjutsu_trow_aerial_destroyerflame_end" },
    uchihaflame   = { "arkaia_ninjutsu_trow_uchihaflameform" },
    kunai_front   = { "arkaia_m_throw_kunai_front" },
    greatbreach   = { "arkaia_ninjutsu_trow_greatbreach", "arkaia_ninjutsu_trow_aerial_greatbreach" },
    severingwave  = { "arkaia_ninjutsu_trow_severingwave", "arkaia_ninjutsu_trow_aerial_severingwave" },
    d41nj2        = { "arkaia_ninjutsu_heal_d41nj2", "arkaia_ninjutsu_heal_aerial_d41nj2" },
    almightypush  = { "arkaia_ninjutsu_attack_almightypush_start", "arkaia_ninjutsu_attack_aerial_almightypush_start" },
    d24nj1        = { "arkaia_ninjutsu_heal_d24nj1" },
    gfb_start     = { "arkaia_ninjutsu_trow_giantflamebombs_start", "arkaia_ninjutsu_trow_aerial_giantflamebombs_start" },
    gfb_loop      = { "arkaia_ninjutsu_trow_giantflamebombs_loop", "arkaia_ninjutsu_trow_aerial_giantflamebombs_loop" },
    gfb_end       = { "arkaia_ninjutsu_trow_giantflamebombs_end", "arkaia_ninjutsu_trow_aerial_giantflamebombs_end" },
    airpalm       = { "arkaia_ninjutsu_heal_airpalm", "arkaia_ninjutsu_heal_aerial_airpalm" },
    waterprison   = { "arkaia_m_ni_def_ninjutsu_waterprison" },
}

-- nom de reference « Type_CustomMan_Ninjutsu_Nom » -> noms wOS possibles (extension cyber puis cancer)
local WOS_TYPES = { Shoot = { "trow", "sht" }, Defend = { "defend", "def" }, Heal = { "heal", "heal" }, Attack = { "attack", "atk" } }
function M.WosDeZk(zk)
    local t = {}
    if not isstring(zk) then return t end
    local typ, reste = string.match(zk, "^(%a+)_CustomMan_(.+)$")
    if not typ then return t end
    reste = string.lower(reste)
    if typ == "Throw" then
        t[1] = "arkaia_m_" .. reste                                         -- Throw_CustomMan_Throw_Kunai_Front -> arkaia_m_throw_kunai_front
        return t
    end
    local w = WOS_TYPES[typ]
    local nom = string.match(reste, "^ninjutsu_(.+)$")
    if not (w and nom) then return t end
    t[1] = "arkaia_ninjutsu_" .. w[1] .. "_" .. nom
    t[2] = "arkaia_m_ni_" .. w[2] .. "_ninjutsu_" .. nom
    return t
end

-- 06/12/2026 soir : anims des kits Raiton / Doton / Suiton (E.EtatAnim, sv_moteur.lua) sans corps proxy : la meme anim, ou le geste
-- wOS le plus proche, sur le vrai modele (M.GesteKit, sv_mudras.lua). anim du kit -> { sequence wOS, dp = duree de l'anim du kit (s),
-- k = s natives par s du kit (meme anim a 30 i/s : 0,83) ; sans k, l'anim native est etiree sur la duree de celle du kit }.
-- Les signes propres d'une technique (*_s_<signe>, ark_nt_mudra_*) n'ont pas de repli : ce sont les mudras V1 qui les jouent.
M.REPLIS = {
    -- lanceur
    arkaia_raiton_filet_jet       = { "arkaia_m_ni_sht_ninjutsu_lightningstrike", dp = 2.2333, k = 0.83 },        -- LightningStrike (meme anim)
    arkaia_raiton_outil_jet       = { "arkaia_m_throw_scininjatoolearth", dp = 2.5 },                            -- outil scientifique (7brn)
    arkaia_raiton_tonnerre_lancer = { "arkaia_m_ni_atk_ninjutsu_d53nj3_enla_staff_ground", dp = 2.1667 },        -- baton leve puis abattu
    arkaia_doton_firmament_jet    = { "arkaia_m_ni_atk_ninjutsu_planetarydevastation_attack", dp = 5.9667, k = 0.83 },   -- meme anim
    arkaia_doton_machoires_jet    = { "arkaia_m_ni_def_ninjutsu_mudwall", dp = 2.3333 },                         -- murs sortis du sol
    arkaia_doton_pilon_ecrase     = { "arkaia_m_attack_chakrafist_b_qigonggun_groundpunch", dp = 2.0667 },       -- frappe au sol
    arkaia_doton_tombes_jet       = { "arkaia_ninjutsu_defend_earthdragonbomb_end", dp = 1.5 },                  -- mains au sol, bloc lance
    arkaia_doton_garde_lancer     = { "arkaia_ninjutsu_defend_earthdragonbomb_end", dp = 0.7667 },
    -- victime (chute, releve, choc)
    arkaia_raiton_outil_chute     = { "arkaia_m_beaten_onehitdown_short", dp = 0.9 },        -- frappe, tombe au sol
    arkaia_raiton_outil_dxn0      = { "arkaia_m_getup", dp = 0.5667 },
    arkaia_raiton_filet_choc      = { "arkaia_m_beaten_electricshock_loop", dp = 1.3333 },
    arkaia_raiton_garde_sta0      = { "arkaia_m_beaten_stagger_belly", dp = 1.4 },
    arkaia_raiton_garde_dwn0      = { "arkaia_m_beaten_onehitdown_long", dp = 1.5667 },      -- frappe, cambre, retombe sur le dos
    arkaia_raiton_garde_dxn0      = { "arkaia_m_getup", dp = 0.5333 },
    arkaia_doton_garde_sta0       = { "arkaia_m_beaten_stagger_belly", dp = 1.4 },
    arkaia_doton_garde_dwn0       = { "arkaia_m_beaten_onehitdown_long", dp = 1.5667 },
    arkaia_doton_garde_dxn0       = { "arkaia_m_getup", dp = 0.5333 },
    -- 06/12 soir (Slayn : « celle des victimes prises dans les machoires ») : cible retenue dans la zone jusqu'a la fermeture
    arkaia_doton_machoires_pris   = { "arkaia_m_beaten_bind_loop", dp = 1.0 },
}

-- 06/12 soir : gestes GMod generiques des sorts Katon / Futon (S.Geste) -> sequence wOS sur le vrai modele (M.GesteAct). Nom de
-- l'ACT (lu dans _G a l'appel) -> cle de M.LANCERS ou nom wOS.
M.ACTS_WOS = {
    { "ACT_GMOD_GESTURE_ITEM_THROW",           "kunai_front" },                                   -- lancer
    { "ACT_GMOD_GESTURE_ITEM_PLACE",           "d41nj2" },                                        -- main vers l'avant / le sol
    { "ACT_HL2MP_GESTURE_RANGE_ATTACK_SLAM",   "arkaia_m_attack_chakrafist_b_palm" },             -- paume frappee
    { "ACT_HL2MP_GESTURE_RANGE_ATTACK_FIST",   "arkaia_m_attack_chakrafist_b_straightpunch" },
    { "ACT_HL2MP_GESTURE_RANGE_ATTACK_MELEE",  "arkaia_m_attack_chakrafist_b_palm" },
    { "ACT_HL2MP_GESTURE_RANGE_ATTACK_MELEE2", "kunai_front" },                                   -- bras lance (lame, javelot)
    { "ACT_FLINCH_PHYSICS",                    "arkaia_m_beaten_upfront_head" },                  -- cible qui encaisse
}

-- Choix par technique (kits locaux ; planche des poses : D:\ss_mudras\_travail\anims_lancer\planche_anims.jpg). Pas d'entree = pas d'anim de lancer.
M.TECH = {
    katon = {   -- ark_katon_kt : T0 = lancer() + 0,1 s
        D = { avance = 0.32, segs = { { a = "kunai_front", de = 0.10 } } },             -- « Fil du dragon » : kunai a T0 + 0,22 ; le crachat sur le fil = 2e temps, d.lua -> M.JouerAnim
        C = { avance = 0.60, segs = { { a = "ash_shoot", gel = { 0.80, 0.70 } } } },     -- « Nuage de cendres » : souffle T0 + 0,50 pendant 1,25 s
        B = { avance = 0.45, segs = { { a = "fireball" } } },                            -- 27/11 Katon B = ENDAN (Storm) : crachat, la balle part a T0 + 0,35 (avant : uchihaflame, paume au sol T0 + 0,62)
        A = { avance = 0.80, segs = { { a = "destroyer_end", gel = { 1.70, 0.55 } } } }, -- « Tsunami de flammes » : souffle T0 + 0,70 pendant 1,55 s
    },
    futon = {   -- ark_futon_yu : T0 = lancer() + 0,05 s ; HIDEN (Rasenshuriken) a deja son anim Storm (x.lua) : rien ici
        D = { avance = 0.45, segs = { { a = "greatbreach" } } },                         -- « Balles du vide » : 3 lames a T0 + 0,40 / 0,70 / 1,00
        C = { avance = 0.41, segs = { { a = "d41nj2" } } },                              -- « Zone de levitation » : geste vers le sol T0 + 0,36
        B = { avance = 1.30, segs = { { a = "kunai_front", de = 0.10, gel = { 0.40, 0.75 } } } },   -- « Javelot » : charge 1,25 s puis lancer
        A = { avance = 0.50, segs = { { a = "d24nj1" }, { a = "almightypush", tau = 6.00 } } },      -- « Point de rupture » : cercle T0 + 0,45, explosion T0 + 5,95
        S = { avance = 0.85, segs = { { a = "severingwave" }, { a = "almightypush", tau = 5.60 } } }, -- « Vide total » : souffle T0 + 0,80, explosion T0 + 5,55
    },
    suiton = {  -- ark_saiken_local (Saiken, nature Suiton, forme humaine) : bulles soufflees des lancer()
        D = { avance = 0.10, segs = { { a = "phoenix" } } },                             -- « Bulles explosives » : filet de bulles a + 0,10, 6 bulles de + 0,31 a + 0,96
        C = { avance = 0.05, segs = { { a = "fireball" } } },                            -- « Bulle-prison » : grosse bulle soufflee tout de suite
    },
}

-- duree utile d'un seg : (sortie, longueur) en s depuis son depart
local function Mesure(sg)
    local L = M.LANCERS[sg.a]
    if not L then return nil end
    local v, de = sg.v or 1, sg.de or 0
    local fin = math.min(sg.fin or L.duree, L.duree)
    local gt, gd = sg.gel and sg.gel[1], sg.gel and sg.gel[2] or 0
    local rel = (L.sortie - de) / v + ((gt and gt < L.sortie) and gd or 0)
    local len = (fin - de) / v + ((gt and gt < fin) and gd or 0)
    return rel, len, L
end
M.MesureSeg = Mesure

-- Plan d'une technique : { lancer = s apres la fin des signes, segs = { { sg, L, t (depart, s apres la fin des signes), len } } } ou nil
function M.Plan(nature, rang, cle)
    local def = cle
    if not istable(def) then
        local n = M.TECH[string.lower(tostring(nature or ""))]
        def = n and n[string.upper(tostring(rang or ""))]
    end
    if not def or not def.segs or not def.segs[1] then return nil end
    local plan, depart = { segs = {} }, {}
    for i, sg in ipairs(def.segs) do
        local rel, len, L = Mesure(sg)
        if not rel then return nil end
        local tau = sg.tau or (i == 1 and (def.avance or 0)) or 0
        depart[i] = tau - rel
        plan.segs[i] = { sg = sg, L = L, len = len }
    end
    plan.lancer = math.max(0, -depart[1])
    for i, s in ipairs(plan.segs) do s.t = plan.lancer + depart[i] end
    plan.fin = 0
    for _, s in ipairs(plan.segs) do plan.fin = math.max(plan.fin, s.t + s.len) end
    return plan
end

-- s entre la fin des signes et lancer() (0 sans anim de lancer)
function M.AvanceLancer(nature, rang)
    if M.ProxyActifs and not M.ProxyActifs() then return 0 end             -- 06/12 : sans proxy, pas d'anim de lancer (sv_mudras.lua)
    local p = M.Plan(nature, rang)
    return p and p.lancer or 0
end


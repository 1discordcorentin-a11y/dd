-- oink.industries
-- lua source: addons/ark_bukijutsu/lua/autorun/sh_ark_bukijutsu.lua
-- ark_bukijutsu : BUKIJUTSU (techniques d'armes de TenTen) pour Arkaia : base commune des rangs D, C, B, A, S et du M1 (style d'ark_toshi).
-- Interrupteurs serveur : ark_bukijutsu_d, _c, _b, _a, _s (0 par defaut = refuse). API : ARK_BUKIJUTSU.Lancer(joueur, "d"|"c"|"b"|"a"|"s").
AddCSLuaFile()
ARK_BUKIJUTSU = ARK_BUKIJUTSU or {}
local B = ARK_BUKIJUTSU
B.SORTS = B.SORTS or {}
B.ANIMS = B.ANIMS or {}
B.SONS = "ark_bukijutsu/"
B.LISTE = { "d", "c", "b", "a" }
B.RANGS = { d = "D", c = "C", b = "B", a = "A" }

-- modele d'anims (anims_storm.py via storm_vers_bk.py) : squelette ValveBiped, sequence unique
B.MODELE_ANIMS_D = "models/ark_bukijutsu/anims_bukijutsu_d.mdl"
B.SEQ_D = "arkaia_storm_bukijutsu_d_rouleau"                       -- 2tenitmg03, images 0..44 (1,467 s a 30 i/s)
B.ANIMS[B.SEQ_D] = { mdl = B.MODELE_ANIMS_D, duree = 44 / 30 }
-- V3 (30/11, Toshi : « y a pas d'animation pour la victime ? ») : reactions de degats COMMUNES de Storm (1cmnbod1.xfbin, corps 1cmn
-- partage par tous les persos), reciblees sur ValveBiped (anims_storm.py, manifeste bukijutsu_d_victime) et jouees par le meme proxy
B.MODELE_ANIMS_VICTIME = "models/ark_bukijutsu/anims_bukijutsu_d_victime.mdl"
B.SEQ_VICTIME = {
    face = "arkaia_storm_bukijutsu_d_victime_vdmf",     -- 1cmndmf0 : touche de face, plie en avant, recule d'un demi-pas (0,47 s)
    dos = "arkaia_storm_bukijutsu_d_victime_vdmb",      -- 1cmndmb0 : touche dans le dos (0,47 s)
    gauche = "arkaia_storm_bukijutsu_d_victime_vdml",   -- 1cmndml0 : touche cote gauche (0,47 s)
    droite = "arkaia_storm_bukijutsu_d_victime_vdmr",   -- 1cmndmr0 : touche cote droit (0,47 s)
    recul = "arkaia_storm_bukijutsu_d_victime_vsta",    -- 1cmnsta1 : vacille et recule de quelques pas, reste debout (1,03 s)
}
for k, sq in pairs(B.SEQ_VICTIME) do B.ANIMS[sq] = { mdl = B.MODELE_ANIMS_VICTIME, duree = (k == "recul" and 31 or 14) / 30 } end
-- RANG C (30/11) « Lame aux mille coups » = Soshoryu de TenTen jeune (Storm 1ten PL_ANM_SKL01, anim 1tensklchg_s, effets 1efb_ssz)
B.MODELE_ANIMS_VICTIME_C = "models/ark_bukijutsu/anims_bukijutsu_c_victime.mdl"
B.SEQ_VICTIME_C = "arkaia_storm_bukijutsu_c_victime_vsta0"          -- 1cmnsta0 : grand vacillement, reste debout (1,4 s)
B.ANIMS[B.SEQ_VICTIME_C] = { mdl = B.MODELE_ANIMS_VICTIME_C, duree = 42 / 30 }
-- 02/12 (Toshi : « le perso part en couille pendant les tech ») : le salto 1tensklchg_s couchait le lanceur ; le C joue le geste DEBOUT
-- de TenTen adulte 2tenskl1_s (PL_ANM_SKL02_ACT_1 : tour sur elle-meme, rouleau deroule tendu entre les bras ecartes) et son rouleau
B.MODELE_ANIMS_C2 = "models/ark_bukijutsu/anims_bukijutsu_c2.mdl"
B.SEQ_C2 = "arkaia_storm_bukijutsu_c2_skl"                          -- 2tenskl1_s, images 0..57 (1,9 s)
B.ANIMS[B.SEQ_C2] = { mdl = B.MODELE_ANIMS_C2, duree = 57 / 30 }
B.MODELE_ROULEAU_C2 = "models/ark_bukijutsu/rouleau_c2.mdl"        -- 2tenacc1 / 2teneff1_scr1 + sequence « skl » (2tenskl1_s)
B.ARMES_C = {                                                      -- projectiles du jeu (1efb_ssz_nut01_01..06)
    { mdl = "models/ark_bukijutsu/c_kama.mdl", nom = "kama", tourne = 1500 },        -- 1teneff1_km1 (faucille)
    { mdl = "models/ark_bukijutsu/c_naginata.mdl", nom = "naginata", axe = "z" },    -- 1teneff1_nagi
    { mdl = "models/ark_bukijutsu/c_boule.mdl", nom = "boule", roule = 700 },        -- 1teneff1_tq2 (boule a pointes)
    { mdl = "models/ark_bukijutsu/c_fuma.mdl", nom = "fuma", tourne = 1900 },        -- 1teneff1_skn1 (grand shuriken)
    { mdl = "models/ark_bukijutsu/c_shuriken.mdl", nom = "shuriken", tourne = 2200 },-- wskn_body (shuriken commun)
    { mdl = "models/ark_bukijutsu/kunai.mdl", nom = "kunai", echelle = 0.85 },       -- wkni_body (kunai commun)
}
B.MODELE_ROULEAU = "models/ark_bukijutsu/rouleau.mdl"              -- 2tenacc1 / 2teneff1_scr1 + sequence « ouvrir » (2tenitmg03)
B.MODELE_KUNAI = "models/ark_bukijutsu/kunai.mdl"                  -- cw0 / wkni_body (kunai commun du jeu)
-- RANG B (01/12) « Boule de fer geante » = ougi de TenTen adulte (Storm 2tenspl1 « Weapon Control: Gigantic Iron Ball ») : geste de la
-- cinematique 2tenspl1_atk (images 18-96 : rouleau leve au-dessus de la tete, puis tirer les fils), joue en HAUT DU CORPS (mode 1)
B.MODELE_ANIMS_B = "models/ark_bukijutsu/anims_bukijutsu_b.mdl"
B.SEQ_B = "arkaia_storm_bukijutsu_b_invoc"                          -- 2tenspl1_atk, images 18..140 (4,07 s ; V1 : 18..96)
B.ANIMS[B.SEQ_B] = { mdl = B.MODELE_ANIMS_B, duree = 122 / 30 }
B.MODELE_ANIMS_VICTIME_B = "models/ark_bukijutsu/anims_bukijutsu_b_victime.mdl"
B.SEQ_VICTIME_B = {
    ecrase = "arkaia_storm_bukijutsu_b_victime_vsdg0",   -- 1cmnsdg0 : plaquee au sol (1,63 s, couchee des 0,33 s)
    onde = "arkaia_storm_bukijutsu_b_victime_vdwn0",     -- 1cmndwn0 : renversee en arriere, tombe (1,57 s)
    releve = "arkaia_storm_bukijutsu_b_victime_vdxn0",   -- 1cmndxn0 : se releve depuis le sol (0,53 s)
}
B.ANIMS[B.SEQ_VICTIME_B.ecrase] = { mdl = B.MODELE_ANIMS_VICTIME_B, duree = 49 / 30 }
B.ANIMS[B.SEQ_VICTIME_B.onde] = { mdl = B.MODELE_ANIMS_VICTIME_B, duree = 47 / 30 }
B.ANIMS[B.SEQ_VICTIME_B.releve] = { mdl = B.MODELE_ANIMS_VICTIME_B, duree = 16 / 30 }
B.MODELE_ROULEAU_B = "models/ark_bukijutsu/rouleau_b.mdl"          -- 2tenacc1 / 2teneff1_scr1 + sequence « spl » (2tenspl1_atk)
B.MODELE_BOULE_B = "models/ark_bukijutsu/b_boule.mdl"              -- 2efb_skt / 2efb_skt19 (boule de fer a pointes de l'ougi)
B.MODELE_SPIRALE_B = "models/ark_bukijutsu/b_spirale.mdl"          -- 2tenspl1_bod1 / 2ten_skt01 (rouleau geant deroule en spirale)
-- RANG A (01/12) « Chaos des mille lames » = ougi de TenTen jeune (Storm 1tenspl1 « Ninja Tool: Million Blade Chaos ») ; V2 : bond dans
-- la fumee (1tenspl1_s), elle envoie toutes ses armes, elles montent au ciel avec les victimes puis s'ecrasent sur la zone ; doigt leve
-- (1tenspl1_atk images 140-207, haut du corps) ; armes = maillages d06_10* de 1efb_tenspl1.xfbin ; V3 : SEQ_A_CUT = geste de la vague
B.MODELE_ANIMS_A = "models/ark_bukijutsu/anims_bukijutsu_a.mdl"
B.SEQ_A_CUT = "arkaia_storm_bukijutsu_a_cut"                       -- 1tenspl1_cut (0,6 s) : lance le rouleau vers le ciel
B.ANIMS[B.SEQ_A_CUT] = { mdl = B.MODELE_ANIMS_A, duree = 18 / 30 }
B.MODELE_ANIMS_VICTIME_A = "models/ark_bukijutsu/anims_bukijutsu_a_victime.mdl"
B.SEQ_VICTIME_A = {
    leve = "arkaia_storm_bukijutsu_a_victime_vimp0s",   -- 1cmnimp0s : touchee vers le haut (0,37 s)
    chute = "arkaia_storm_bukijutsu_a_victime_vfal0",   -- 1cmnfal0 : en l'air, a l'horizontale (tenue)
}
B.ANIMS[B.SEQ_VICTIME_A.leve] = { mdl = B.MODELE_ANIMS_VICTIME_A, duree = 11 / 30 }
B.ANIMS[B.SEQ_VICTIME_A.chute] = { mdl = B.MODELE_ANIMS_VICTIME_A, duree = 9 / 30 }
-- A V3 (01/12) : gestes « Weapon Control » de TenTen adulte (2tenspl1_atk) en haut du corps : parchemin leve (18-56), tirer les
-- fils (66-96), tout abattre (100-140) ; MDL anims_bukijutsu_a3 (manifeste bukijutsu_a3.json)
B.MODELE_ANIMS_A3 = "models/ark_bukijutsu/anims_bukijutsu_a3.mdl"
B.SEQ_A3 = { deroule = "arkaia_storm_bukijutsu_a3_deroule", tire = "arkaia_storm_bukijutsu_a3_tire", abat = "arkaia_storm_bukijutsu_a3_abat" }
B.ANIMS[B.SEQ_A3.deroule] = { mdl = B.MODELE_ANIMS_A3, duree = 38 / 30 }
B.ANIMS[B.SEQ_A3.tire] = { mdl = B.MODELE_ANIMS_A3, duree = 30 / 30 }
B.ANIMS[B.SEQ_A3.abat] = { mdl = B.MODELE_ANIMS_A3, duree = 40 / 30 }

-- 12/12/2026 (Slayn, sur le meme kit : « il y a un double personnage qui apparait », « les animations qui sont pas adaptees ») :
-- meme regle que les natures V2 depuis le 06/12 (ark_mudras/sh_ark_mudras.lua). ark_nv2_anims_proxy 0 (defaut) = AUCUN corps
-- proxy : chaque anim du kit (lanceur et victimes) devient un geste wOS joue sur le VRAI modele par ARK_ANIM (B.GesteReel).
-- ark_nv2_anims_proxy 1 rend le proxy du kit. Sans le module des signes : proxy coupe aussi (jamais de 2e corps par defaut).
function B.ProxyCoupe()
    local MN = ARK_MUDRAS_NV2
    if MN and MN.ProxyActifs then return not MN.ProxyActifs() end
    return true
end

-- anim du kit -> geste wOS sur le vrai modele (extensions cancer / cyber, article 6). Lanceur : gestes de rouleau de TenTen
-- (tnt_scroll_cmb, 1,3 a 1,7 s) ; victimes : reactions communes (memes que les replis des natures, ark_mudras/sh_lancers.lua).
-- min / max : bornes de la cadence (le geste natif est cale sur la duree que le kit donne a son anim, pose tenue comprise).
B.GESTES_WOS = {
    [B.SEQ_D] = { "arkaia_m_ni_sht_attack_tnt_scroll_cmb_01" },                   -- D : rouleau ouvert, salves de kunai
    [B.SEQ_C2] = { "arkaia_m_ni_sht_attack_tnt_scroll_cmb_06" },                  -- C : rouleau deroule, armes lancees
    [B.SEQ_B] = { "arkaia_m_ni_sht_attack_tnt_scroll_cmb_04" },                   -- B : rouleau leve, boule invoquee
    [B.SEQ_A_CUT] = { "arkaia_m_attack_kunaidoublethrow", max = 2.2 },            -- A : rouleau lance vers le ciel
    [B.SEQ_A3.deroule] = { "arkaia_m_ni_sht_attack_tnt_scroll_cmb_02" },          -- A et S : parchemin leve
    [B.SEQ_A3.tire] = { "arkaia_m_ni_sht_attack_tnt_scroll_cmb_03" },             -- A : tirer les fils
    [B.SEQ_A3.abat] = { "arkaia_m_ni_sht_attack_tnt_scroll_cmb_05" },             -- A : tout abattre
    [B.SEQ_VICTIME.face] = { "arkaia_m_beaten_upfront_head", max = 2.4 },
    [B.SEQ_VICTIME.dos] = { "arkaia_m_beaten_upfront_head", max = 2.4 },
    [B.SEQ_VICTIME.gauche] = { "arkaia_m_beaten_left", max = 2.4 },
    [B.SEQ_VICTIME.droite] = { "arkaia_m_beaten_right", max = 2.4 },
    [B.SEQ_VICTIME.recul] = { "arkaia_m_beaten_stagger_belly", max = 2.0 },
    [B.SEQ_VICTIME_C] = { "arkaia_m_beaten_stagger_belly" },
    [B.SEQ_VICTIME_B.ecrase] = { "arkaia_m_beaten_onehitdown_short" },
    [B.SEQ_VICTIME_B.onde] = { "arkaia_m_beaten_onehitdown_long" },
    [B.SEQ_VICTIME_B.releve] = { "arkaia_m_getup" },
    [B.SEQ_VICTIME_A.leve] = { "arkaia_m_beaten_blowoff_chaseattack", max = 2.0 },
    [B.SEQ_VICTIME_A.chute] = { "arkaia_m_beaten_onehitdown_long" },
}

-- calcul pur (teste hors jeu) : cadence du geste natif (duree Dn) pour une anim du kit qui dure xf s, pose tenue gd comprise
function B.CadenceGeste(R, Dn, xf, gd)
    Dn = (tonumber(Dn) and Dn > 0) and Dn or 1
    local duree = math.max((tonumber(xf) or 1) + (tonumber(gd) or 0), 0.1)
    return math.Clamp(Dn / duree, R.min or 0.8, R.max or 1.6)
end

B.CVAR_D = CreateConVar("ark_bukijutsu_d", "0", bit.bor(FCVAR_ARCHIVE, FCVAR_REPLICATED, FCVAR_NOTIFY), "Bukijutsu rang D (rouleau + kunai) : 1 = actif, 0 = refuse")
B.CVAR_DEG = CreateConVar("ark_bukijutsu_d_degats", "2", bit.bor(FCVAR_ARCHIVE, FCVAR_REPLICATED), "Bukijutsu rang D : degats par kunai (V2 : 3 salves de 6)")
B.CVAR_REAC = CreateConVar("ark_bukijutsu_d_reaction", "1", bit.bor(FCVAR_ARCHIVE, FCVAR_REPLICATED), "Bukijutsu rang D : anim de la victime touchee (1) ou non (0)")
B.CVAR_C = CreateConVar("ark_bukijutsu_c", "0", bit.bor(FCVAR_ARCHIVE, FCVAR_REPLICATED, FCVAR_NOTIFY), "Bukijutsu rang C (Lame aux mille coups) : 1 = actif, 0 = refuse")
B.CVAR_C_DEG = CreateConVar("ark_bukijutsu_c_degats", "4", bit.bor(FCVAR_ARCHIVE, FCVAR_REPLICATED), "Bukijutsu rang C : degats par arme")
B.CVAR_C_DEGMAX = CreateConVar("ark_bukijutsu_c_degats_max", "36", bit.bor(FCVAR_ARCHIVE, FCVAR_REPLICATED), "Bukijutsu rang C : degats au plus par cible et par lancer")
B.CVAR_C_REAC = CreateConVar("ark_bukijutsu_c_reaction", "1", bit.bor(FCVAR_ARCHIVE, FCVAR_REPLICATED), "Bukijutsu rang C : anim de la victime touchee (1) ou non (0)")
B.CVAR_B = CreateConVar("ark_bukijutsu_b", "0", bit.bor(FCVAR_ARCHIVE, FCVAR_REPLICATED, FCVAR_NOTIFY), "Bukijutsu rang B (Boule de fer geante) : 1 = actif, 0 = refuse")
B.CVAR_B_DEG = CreateConVar("ark_bukijutsu_b_degats", "45", bit.bor(FCVAR_ARCHIVE, FCVAR_REPLICATED), "Bukijutsu rang B : degats d'ecrasement (sous la boule, a l'impact ou quand elle roule)")
B.CVAR_B_ONDE = CreateConVar("ark_bukijutsu_b_degats_onde", "25", bit.bor(FCVAR_ARCHIVE, FCVAR_REPLICATED), "Bukijutsu rang B : degats de l'onde de choc (zone d'impact autour de la boule)")
B.CVAR_B_DEGMAX = CreateConVar("ark_bukijutsu_b_degats_max", "50", bit.bor(FCVAR_ARCHIVE, FCVAR_REPLICATED), "Bukijutsu rang B : degats au plus par cible et par lancer")
B.CVAR_B_REAC = CreateConVar("ark_bukijutsu_b_reaction", "1", bit.bor(FCVAR_ARCHIVE, FCVAR_REPLICATED), "Bukijutsu rang B : anim de la victime touchee (1) ou non (0)")
B.CVAR_A = CreateConVar("ark_bukijutsu_a", "0", bit.bor(FCVAR_ARCHIVE, FCVAR_REPLICATED, FCVAR_NOTIFY), "Bukijutsu rang A (Chaos des mille lames) : 1 = actif, 0 = refuse")
B.CVAR_A_DEG = CreateConVar("ark_bukijutsu_a_degats", "15", bit.bor(FCVAR_ARCHIVE, FCVAR_REPLICATED), "Bukijutsu rang A : degats de la vague d armes (une fois par cible)")
B.CVAR_A_FINAL = CreateConVar("ark_bukijutsu_a_degats_final", "45", bit.bor(FCVAR_ARCHIVE, FCVAR_REPLICATED), "Bukijutsu rang A : degats de l ecrasement final (toute la zone ; autour : onde 10)")
B.CVAR_A_AIR = CreateConVar("ark_bukijutsu_a_degats_air", "10", bit.bor(FCVAR_ARCHIVE, FCVAR_REPLICATED), "Bukijutsu rang A : degats de la montee (victime emportee en l air)")
B.CVAR_A_ONDE = CreateConVar("ark_bukijutsu_a_degats_onde", "10", bit.bor(FCVAR_ARCHIVE, FCVAR_REPLICATED), "Bukijutsu rang A : degats de l onde autour de la zone d ecrasement")
B.CVAR_A_DEGMAX = CreateConVar("ark_bukijutsu_a_degats_max", "90", bit.bor(FCVAR_ARCHIVE, FCVAR_REPLICATED), "Bukijutsu rang A : degats au plus par cible et par lancer")
B.CVAR_A_REAC = CreateConVar("ark_bukijutsu_a_reaction", "1", bit.bor(FCVAR_ARCHIVE, FCVAR_REPLICATED), "Bukijutsu rang A : anim de la victime touchee (1) ou non (0)")
B.CVAR_DEGMAX = CreateConVar("ark_bukijutsu_d_degats_max", "20", bit.bor(FCVAR_ARCHIVE, FCVAR_REPLICATED), "Bukijutsu rang D : degats au plus par cible et par lancer")

AddCSLuaFile("ark_bukijutsu/donnees_d.lua")
include("ark_bukijutsu/donnees_d.lua")
AddCSLuaFile("ark_bukijutsu/donnees_c.lua")
include("ark_bukijutsu/donnees_c.lua")
AddCSLuaFile("ark_bukijutsu/donnees_c2.lua")
include("ark_bukijutsu/donnees_c2.lua")
AddCSLuaFile("ark_bukijutsu/donnees_b.lua")
include("ark_bukijutsu/donnees_b.lua")
AddCSLuaFile("ark_bukijutsu/m1/donnees_m1.lua")
include("ark_bukijutsu/m1/donnees_m1.lua")
AddCSLuaFile("ark_bukijutsu/cl_proxy.lua")
if CLIENT then include("ark_bukijutsu/cl_proxy.lua") end
AddCSLuaFile("ark_bukijutsu/cl_dessin.lua")
if CLIENT then include("ark_bukijutsu/cl_dessin.lua") end                  -- 10/12 : dessin commun optimise
for _, n in ipairs(B.LISTE) do
    AddCSLuaFile("ark_bukijutsu/sorts/" .. n .. ".lua")
    include("ark_bukijutsu/sorts/" .. n .. ".lua")
end

-- petit hachage deterministe (meme resultat client / serveur a graine egale)
function B.H(i, g)
    local x = math.sin(i * 12.9898 + (g or 0) * 78.233) * 43758.5453
    return x - math.floor(x)
end

if CLIENT then return end

util.AddNetworkString("ArkBukijutsu_Anim")
util.AddNetworkString("ArkBukijutsu_Kunai")
util.AddNetworkString("ArkBukijutsu_Salve")
util.AddNetworkString("ArkBukijutsu_C_Tir")
util.AddNetworkString("ArkBukijutsu_C_Fin")
util.AddNetworkString("ArkBukijutsu_C_Eclat")
util.AddNetworkString("ArkBukijutsu_B_Chute")
util.AddNetworkString("ArkBukijutsu_B_Impact")
util.AddNetworkString("ArkBukijutsu_B_Annule")
util.AddNetworkString("ArkBukijutsu_A_Pluie")
util.AddNetworkString("ArkBukijutsu_B_Vise")                               -- 12/12 : points vises suivis pendant le vol (B, A)
util.AddNetworkString("ArkBukijutsu_A_Vise")
util.PrecacheModel(B.MODELE_ANIMS_D)
util.PrecacheModel(B.MODELE_ANIMS_VICTIME)
util.PrecacheModel(B.MODELE_ROULEAU)
util.PrecacheModel(B.MODELE_KUNAI)
util.PrecacheModel(B.MODELE_ANIMS_VICTIME_C)
util.PrecacheModel(B.MODELE_ANIMS_C2)
util.PrecacheModel(B.MODELE_ROULEAU_C2)
for _, a in ipairs(B.ARMES_C) do util.PrecacheModel(a.mdl) end
for _, m in ipairs({ B.MODELE_ANIMS_B, B.MODELE_ANIMS_VICTIME_B, B.MODELE_ROULEAU_B, B.MODELE_BOULE_B, B.MODELE_SPIRALE_B }) do util.PrecacheModel(m) end
util.PrecacheModel(B.MODELE_ANIMS_A)
util.PrecacheModel(B.MODELE_ANIMS_VICTIME_A)
util.PrecacheModel(B.MODELE_ANIMS_A3)

-- envoi aux joueurs qui peuvent VOIR le point (PVS) ou qui sont a moins de 6 000 u du sort ou du joueur `e` ; avant : a tout le serveur.
-- la liste est gardee 0,25 s par sort ou par joueur
function B.Diffuser(e, pos)
    local now = CurTime()
    local f = e.ArkBkFiltre
    if not f or now > e.ArkBkFiltreT then
        f = RecipientFilter()
        local o = e:GetPos()
        f:AddPVS(o + Vector(0, 0, 60))
        for _, p in ipairs(player.GetAll()) do if p:GetPos():DistToSqr(o) < 3.6e7 then f:AddPlayer(p) end end
        e.ArkBkFiltre, e.ArkBkFiltreT = f, now + 0.25
    end
    if pos then f:AddPVS(pos) end
    net.Send(f)
end

-- anim Storm jouee une fois sur le joueur (proxy client, mode AUTO = sans entrave) ; ga, gd : pose tenue gd s a l'instant ga de l'anim
-- mode : 2 = AUTO (defaut, sans entrave : jambes du joueur en mouvement), 0 = corps entier (salto du rang C, victimes au sol du B),
-- 1 = haut du corps seulement (geste du rang B : bassin et jambes restent ceux du joueur)
-- 12/12 : proxy coupe (B.ProxyCoupe) : le geste wOS de B.GESTES_WOS sur le vrai modele, rien vers le proxy. Joueurs seulement
-- (ARK_ANIM) : un mannequin ou un PNJ n'a pas de reaction. Rend la sequence jouee ou nil.
function B.GesteReel(p, seq, xf, gd)
    if not (IsValid(p) and p:IsPlayer() and ARK_ANIM and ARK_ANIM.Play) then return nil end
    local R = B.GESTES_WOS[seq]
    if not R then return nil end
    local id = p:LookupSequence(R[1])
    if not id or id < 0 then return nil end
    ARK_ANIM:Play(p, R[1], false, B.CadenceGeste(R, p:SequenceDuration(id), xf, gd))
    return R[1]
end

function B.Anim(p, seq, xf, fin, fout, ga, gd, mode)
    if B.ProxyCoupe() then
        if seq and seq ~= "" then B.GesteReel(p, seq, xf, gd) end
        return
    end
    net.Start("ArkBukijutsu_Anim")
    net.WriteEntity(p)
    net.WriteString(seq or "")
    net.WriteFloat(CurTime())
    net.WriteFloat(xf or 1)
    net.WriteFloat(fin or 0.08)
    net.WriteFloat(fout or 0.2)
    net.WriteFloat(ga or 0)
    net.WriteFloat(gd or 0)
    net.WriteUInt(mode or 2, 2)
    B.Diffuser(p)
end

function B.Son(e, nom, niv, pitch, vol)
    if not IsValid(e) then return end
    e:EmitSound(B.SONS .. nom, niv or 80, pitch or 100, vol or 1, CHAN_AUTO)
end

function B.SonA(pos, nom, niv, pitch, vol)
    sound.Play(B.SONS .. nom, pos, niv or 75, pitch or 100, vol or 1)
end

-- Valeur d'un lancer : celle du niveau de la technique (arbre du Bukijutsu, panneau d'equilibrage), sinon la convar du kit
-- (lancer d'essai par ark_bukijutsu_lancer).
function B.Val(e, champ, cv)
    local c = e.ArkBkCfg
    local v = c and tonumber(c[champ])
    if v then return v end
    return cv and cv:GetFloat() or 0
end

-- Degats d'un sort. Joueur, mannequin, invocation : par la porte du combat (CombatDamage:Apply : esquive, garde, zones
-- sures, escouade, chiffres, attribution du kill), type « kenjutsu » (armes de jet) et id de la technique (reroute du
-- panneau). Un PNJ ordinaire garde le DamageInfo du kit.
function B.Blesser(e, p, ent, dg)
    if not IsValid(ent) or not dg or dg <= 0 then return 0 end
    local att = IsValid(p) and p or e
    if CombatDamage and CombatDamage.Apply and (ent:IsPlayer() or ent.ArkMannequinCible
        or (ARK_TargetableSummons and ARK_TargetableSummons[ent])) then
        return CombatDamage:Apply(ent, dg, "kenjutsu", att, nil, nil, { jutsu_id = e.ArkBkCle }) or 0
    end
    -- 18/12 (Audit, lot L02 constat 2) : invocation frappable : par ARK_TryDamageSummon (monde separe, regles communes),
    -- jamais un DamageInfo brut. Rend ce qui a ete inflige.
    if ent.ArkDamageableSummon then
        if not ARK_TryDamageSummon then return 0 end
        local pris, inflige = ARK_TryDamageSummon(ent, dg, att, { inflictor = e, jutsu_id = e.ArkBkCle }, "kenjutsu")
        return pris and (inflige or 0) or 0
    end
    local di = DamageInfo()
    di:SetDamage(dg)
    di:SetDamageType(DMG_GENERIC)                                   -- pas de gerbe de sang GMod
    di:SetAttacker(att)
    di:SetInflictor(e)
    ent:TakeDamageInfo(di)
    return dg
end

-- 18/12 : coequipier du lanceur (meme escouade ou lien de telepathie : la regle de CombatDamage:Apply, sv_damage.lua). La porte du
-- combat refusait deja ses degats, mais les sorts le soulevaient, renversaient, ralentissaient et poussaient quand meme (Bukijutsu A
-- a S). Decision du 18/12 : rien sur les allies, il n'est plus pris pour cible du tout. Les joueurs K.O. restent touches comme avant.
function B.Allie(p, ent)
    if not (IsValid(p) and p:IsPlayer() and IsValid(ent) and ent:IsPlayer()) or p == ent then return false end
    local trouver = ARK_FindPlayerSquad
    if trouver then
        local reel = ARK_AttaquantReel and ARK_AttaquantReel(p) or p
        local a, b = trouver(reel), trouver(ent)
        if a and b and a == b then return true end
    end
    return ARK_TelepathieProtege and ARK_TelepathieProtege(p, ent) or false
end

-- 18/12 (Audit, lot L02 constat 2) : invocation frappable vivante (ArkDamageableSummon : Enma, salamandre, scorpion, Gamachu,
-- Katsuyu, Aoda, pantin Yamanaka, corps d'un pilote, boss...). Ce sont des entites "anim" : IsNPC() y est faux et les sorts ne
-- les voyaient pas. Elles ne prennent que les degats (B.Blesser -> ARK_TryDamageSummon) : ni montee, ni poussee, ni ralenti,
-- ni reaction. Un mannequin d'entrainement est un vrai PNJ (ENT.Type "ai") : il reste traite comme avant.
function B.Invocation(ent)
    return IsValid(ent) and ent.ArkDamageableSummon == true and not ent:IsPlayer() and not ent:IsNPC()
        and not (ent.Alive and not ent:Alive())
end

-- invocation du lanceur, de son escouade ou de son lien de telepathie : jamais touchee. Son maitre est lu par ARK_AuteurReel
-- (sv_ark_interdits.lua : GetOwner, Caster, Lanceur..., corps possede compris).
function B.InvocationAmie(p, ent)
    local maitre = ARK_AuteurReel and ARK_AuteurReel(ent)
    if not (IsValid(maitre) and maitre:IsPlayer()) then return false end
    local reel = ARK_AttaquantReel and IsValid(p) and ARK_AttaquantReel(p) or p
    return maitre == p or maitre == reel or B.Allie(p, maitre)
end

-- 18/12 (Audit, lot L02 constat 1) : la porte du choix des cibles des cinq sorts (sorts/a.lua a s.lua). Ecarte, comme
-- ARK_NV2.CibleValide (ark_natures_v2/lua/ark_nv2/sv_lancement.lua) : le lanceur, un staff en mode staff, un autre monde
-- (Reclusion du Vide), une interaction interdite (personnage d'equilibrage, convoi) et les coequipiers (B.Allie : escouade,
-- lien de telepathie). Les joueurs K.O. restent des cibles : ARK_ApplyKnockback et ARK_CC tranchent (decision de l'Audit).
function B.PeutToucher(p, ent)
    if not IsValid(ent) or ent == p then return false end
    local joueur = ent:IsPlayer()
    if not (joueur or ent:IsNPC() or B.Invocation(ent)) then return false end
    if ARK_EstModeStaff and ARK_EstModeStaff(ent) then return false end
    if ARK_MondesSepares and ARK_MondesSepares(p, ent) then return false end
    if ARK_InteractionInterdite and ARK_InteractionInterdite(p, ent) then return false end
    if joueur then return not B.Allie(p, ent) end
    if ent:IsNPC() then return true end
    return not B.InvocationAmie(p, ent)                                  -- constat 2 : invocations, sauf les amies
end

-- 18/12 (Audit) : toute poussee subie passe par ARK_ApplyKnockback (ark_core/cc/sh_ark_knockback.lua) : immunites (Susano,
-- golem, formes colossales, immunite absolue) et refus (ARK_Knockback_Refuser : interdits, autre monde, Battle, Rempart...).
-- Une cible qui n'est pas protegee recoit le MEME SetVelocity qu'avant (meme vecteur, ajoute a sa vitesse). Rend false si la
-- poussee est refusee : l'effet est saute.
function B.Pousser(ent, vel, p)
    if not ARK_ApplyKnockback then return false end
    return ARK_ApplyKnockback(ent, vel, IsValid(p) and p or nil) == true
end

-- opts (lancer par l'arbre, sv_bukijutsu_techniques.lua) : cfg = valeurs du niveau, cle = id de la technique, verrou = duree
-- du geste (aucun autre sort de Bukijutsu pendant ce temps). Sans opts : lancer d'essai, convars du kit.
function B.Lancer(p, quoi, opts)
    quoi = quoi or "d"
    if not IsValid(p) or not p:Alive() then return false, "joueur" end
    local D = B.SORTS[quoi]
    if not D then return false, "sort " .. tostring(quoi) end
    if not opts and D.Actif and not D.Actif() then return false, "sort desactive (ark_bukijutsu_" .. quoi .. " 0)" end
    if (p.ArkBukijutsuPret or 0) > CurTime() then return false, "recharge" end
    p.ArkBukijutsuPret = CurTime() + (opts and opts.verrou or D.recharge or 1)
    local y = Angle(0, p:EyeAngles().y, 0)
    local e = ents.Create("ark_bukijutsu_sort")
    if not IsValid(e) then return false, "entite" end
    e:SetPos(p:GetPos())
    e:SetAngles(y)
    e:SetSort(quoi)
    e:SetLanceur(p)
    e:SetDepart(p:GetPos())
    e:SetCap(y)
    e:SetGraine(math.random(1, 9999))
    e:SetT0(CurTime() + (D.retard or 0))
    if opts then e.ArkBkCfg, e.ArkBkCle = opts.cfg, opts.cle end
    if D.Preparer then D.Preparer(e, p) end
    e:Spawn()
    return true
end

concommand.Add("ark_bukijutsu_lancer", function(ply, _, args)
    if IsValid(ply) and not ply:IsSuperAdmin() and not game.SinglePlayer() then return end
    local h = IsValid(ply) and ply or player.GetHumans()[1]
    local ok, r = B.Lancer(h, args[1] or "d")
    print("[ark_bukijutsu] lancer", args[1] or "d", ok, r)
end)


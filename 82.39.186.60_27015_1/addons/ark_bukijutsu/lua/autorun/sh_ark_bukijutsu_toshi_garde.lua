-- oink.industries
-- lua source: addons/ark_bukijutsu/lua/autorun/sh_ark_bukijutsu_toshi_garde.lua
-- sh_ark_bukijutsu_toshi_garde.lua (08/12/2026, M1 V6p) : VARIANTE du style « Bukijutsu » (ark_toshi) : GARDE de repos, BLOCAGE (F),
-- FINISHER et CHANGEMENT D'ARME, chacun reglable par une convar (serveur, repliquee). Fichier A PART, en ADDITION (aucun fichier
-- d'ark_toshi modifie ; le style V6o reste tel quel quand les convars valent « lee » / « taijutsu » / « estoc » / « vol ») ;
-- charge apres sh_ark_bukijutsu_toshi.lua (ordre alphabetique).
--  * Toshi (V6o) : « il manque une pose de combat à la Tenten. On regarde s'il n'y en a pas une dans le jeu » ; son choix (planche
--    des gardes Storm) : « Pour la pose de combat [...] je vais prendre la 5. Et pour le blocage [...] la 11 ».
--    ark_bukijutsu_m1_garde   : t1_team_wait (n° 5, TenTen jeune, defaut), t2_nut0, ... ou lee (garde de la V6o).
--    ark_bukijutsu_m1_blocage : t1_grd0 (n° 11, TenTen jeune, garde-blocage ; coup pare 1tenght1, defaut) ou taijutsu (systeme).
--  * Toshi : « une mase qui tape en piquée ??? » : ark_bukijutsu_m1_finisher : masse (coup de masse de haut en bas, 2tenhola1,
--    defaut) ou estoc (V6o).
--  * Toshi : « accentuer le switch d'arme [...] des petites fumigènes qui pop à la disparition d'une arme et l'apparition [...] ou
--    une fumi 2 en 1 » : ark_bukijutsu_m1_switch : B (une seule fumee « pof » du jeu dans laquelle l'arme change, defaut), A (un pof
--    a la disparition, un autre a l'apparition) ou vol (V6o : l'arme vole du rouleau a la main).
-- Sequences : models/ark_bukijutsu/m1/anims_bukijutsu_m1g.mdl (outils\construire_m1g.py) = TOUTES les sequences du M1 (memes noms
-- que anims_bukijutsu_m1.mdl) + gardes + blocage + finisher : le proxy d'ark_toshi garde UN SEUL modele de la garde au coup.
-- Marche en garde : inchangee (haut du corps de la garde du Taijutsu, dans le modele des pas d'ark_toshi).
AddCSLuaFile()
AddCSLuaFile("ark_bukijutsu/m1/donnees_m1_masse.lua")
AddCSLuaFile("ark_bukijutsu/toshi/cl_style_bukijutsu_masse.lua")
if not (istable(ARK_BUKIJUTSU) and istable(ARK_BUKIJUTSU.TOSHI) and ARK_BUKIJUTSU.TOSHI.Pret) then return end
if not (istable(Ark_Toshi) and istable(Ark_Toshi.Config) and istable(Ark_Toshi.Coups)) then return end
include("ark_bukijutsu/m1/donnees_m1_masse.lua")
if CLIENT then include("ark_bukijutsu/toshi/cl_style_bukijutsu_masse.lua") end
local B = ARK_BUKIJUTSU
local T = B.TOSHI
local CFG = Ark_Toshi.Config
local C = Ark_Toshi.Coups
local K = Ark_Toshi.Combat
T.MODELE_ANIMS_G = "models/ark_bukijutsu/m1/anims_bukijutsu_m1g.mdl"
local function SeqG(n) return "arkaia_storm_bukijutsu_m1_g_" .. n end

-- ── GARDES ────────────────────────────────────────────────────────────────────────────────────────────────────────────────
-- nom court -> sequence (modele m1g), duree d'un cycle (s), poings fermes en garde (sinon les doigts du jeu)
-- t2 = TenTen adulte (2ten), t1 = jeune (1ten), t8 = ere Boruto (8ten) ; numeros = planche des gardes Storm (planche_gardes_storm.jpg)
T.GARDES = {
    lee          = { seq = "arkaia_storm_bukijutsu_m1_garde", duree = 2.3333 },                  -- V6o : garde du Taijutsu expert (Lee)
    t2_nut0      = { seq = SeqG("t2_nut0"), duree = 1.3333, poings = true },      -- n° 1 neutre de combat (debut / fin de ses combos)
    t1_nut0      = { seq = SeqG("t1_nut0"), duree = 1.3 },                         -- n° 2
    t8_nut0      = { seq = SeqG("t8_nut0"), duree = 1.3333, poings = true },      -- n° 3
    t2_team_wait = { seq = SeqG("t2_team_wait"), duree = 1.3333 },                -- n° 4 attente en soutien (accroupie, prete)
    t1_team_wait = { seq = SeqG("t1_team_wait"), duree = 1.3 },                   -- n° 5 CHOIX DE TOSHI (doigts du jeu : mains ouvertes)
    t8_team_wait = { seq = SeqG("t8_team_wait"), duree = 1.3333 },                -- n° 6
    t2_inn0      = { seq = SeqG("t2_inn0"), duree = 1.0 },                         -- n° 7
    t1_inn0      = { seq = SeqG("t1_inn0"), duree = 0.9667 },                      -- n° 8
    t8_inn0      = { seq = SeqG("t8_inn0"), duree = 1.0 },                         -- n° 9
    t2_grd0      = { seq = SeqG("t2_grd0"), duree = 1.3333, poings = true },      -- n° 10 garde-blocage (bras croises)
    t1_grd0      = { seq = SeqG("t1_grd0"), duree = 1.3, poings = true },         -- n° 11 (CHOIX DE TOSHI pour le blocage)
    t8_grd0      = { seq = SeqG("t8_grd0"), duree = 1.3333, poings = true },      -- n° 12
}
-- pose des bras dans chaque garde (SMD, _travail/M1_V6p_garde/outils_garde/bras_garde.py ; repere de LeverBras du theme :
-- main / epaule en longueurs de bras : av = avant du buste, bas, dedans ; pole du coude {haut, cote, avant}) : au finisher, le
-- bras libre va directement a sa pose de garde (cl_style_bukijutsu.lua, T.BRAS_GARDE)
local BRAS = {
    t2_nut0 = { L = { av = 0.231, bas = 0.585, dedans = -0.689, pole = { -0.52, -0.14, -0.84 } }, R = { av = 0.324, bas = 0.139, dedans = -0.250, pole = { -0.20, 0.73, -0.64 } } },
    t1_nut0 = { L = { av = -0.019, bas = 0.586, dedans = -0.683, pole = { -0.24, -0.22, -0.94 } }, R = { av = 0.308, bas = 0.221, dedans = -0.203, pole = { -0.11, 0.79, -0.59 } } },
    t8_nut0 = { L = { av = 0.234, bas = 0.585, dedans = -0.688, pole = { -0.52, -0.14, -0.84 } }, R = { av = 0.323, bas = 0.139, dedans = -0.250, pole = { -0.20, 0.73, -0.65 } } },
    t2_team_wait = { L = { av = 0.481, bas = 0.391, dedans = -0.224, pole = { -0.71, 0.28, -0.68 } }, R = { av = -0.223, bas = 0.679, dedans = -0.599, pole = { 0.65, 0.36, -0.60 } } },
    t1_team_wait = { L = { av = 0.481, bas = 0.391, dedans = -0.224, pole = { -0.71, 0.28, -0.68 } }, R = { av = -0.223, bas = 0.679, dedans = -0.599, pole = { 0.65, 0.36, -0.60 } } },
    t8_team_wait = { L = { av = 0.484, bas = 0.391, dedans = -0.224, pole = { -0.71, 0.28, -0.68 } }, R = { av = -0.229, bas = 0.679, dedans = -0.599, pole = { 0.65, 0.36, -0.60 } } },
    t2_inn0 = { L = { av = 0.458, bas = 0.214, dedans = -0.175, pole = { -0.36, 0.80, -0.50 } }, R = { av = 0.144, bas = 0.655, dedans = -0.256, pole = { -0.14, 0.17, -0.97 } } },
    t1_inn0 = { L = { av = 0.475, bas = 0.214, dedans = -0.141, pole = { -0.36, 0.84, -0.42 } }, R = { av = 0.074, bas = 0.470, dedans = -0.253, pole = { -0.15, 0.01, -0.99 } } },
    t8_inn0 = { L = { av = 0.458, bas = 0.214, dedans = -0.175, pole = { -0.36, 0.80, -0.50 } }, R = { av = 0.143, bas = 0.655, dedans = -0.256, pole = { -0.14, 0.17, -0.97 } } },
    t2_grd0 = { L = { av = 0.640, bas = -0.000, dedans = 0.266, pole = { -0.84, 0.50, 0.20 } }, R = { av = 0.439, bas = 0.017, dedans = 0.389, pole = { -0.21, 0.74, 0.65 } } },
    t1_grd0 = { L = { av = 0.642, bas = -0.000, dedans = 0.269, pole = { -0.84, 0.49, 0.19 } }, R = { av = 0.435, bas = 0.042, dedans = 0.387, pole = { -0.21, 0.75, 0.65 } } },
    t8_grd0 = { L = { av = 0.639, bas = -0.000, dedans = 0.266, pole = { -0.84, 0.50, 0.20 } }, R = { av = 0.440, bas = 0.017, dedans = 0.389, pole = { -0.21, 0.74, 0.65 } } },
}
T.GARDE_DEFAUT = "t1_team_wait"
local CV_GARDE = CreateConVar("ark_bukijutsu_m1_garde", T.GARDE_DEFAUT, { FCVAR_REPLICATED },
    "Garde de repos du style Bukijutsu : t1_team_wait (n° 5), t2_nut0, ... ou lee (V6o) (sh_ark_bukijutsu_toshi_garde.lua)")

-- modele m1g en tete de la liste du proxy (ModelePour prend le premier qui a la sequence) ; retire si tout est comme la V6o
local function ModeleG(oui)
    local L = istable(CFG.MODELES_ANIM) and CFG.MODELES_ANIM
    if not L then return end
    for i = #L, 1, -1 do if L[i] == T.MODELE_ANIMS_G then table.remove(L, i) end end
    if oui then table.insert(L, 1, T.MODELE_ANIMS_G) end
end
local function Duree(seq, d)
    for _, tab in ipairs({ Ark_Toshi.DureeSeq, Ark_Toshi.DureeSeqCoups }) do
        if istable(tab) then tab[seq] = tab[seq] or d end
    end
end

-- ── BLOCAGE (garde F d'ark_toshi) : famille de garde propre au style (le systeme choisit la famille par MODE : « combat » =
-- taijutsu ; ici, joueur au style Bukijutsu -> famille « bukijutsu ») ; tenue = garde-blocage n° 11, coup pare = 1tenght1 de
-- TenTen (part de la pose de blocage et y revient), garde cassee = celle du systeme ; fondu d'entree 0,2 s (sortie : fondu du
-- moteur vers la garde de repos)
T.BLOCAGES = {
    t1_grd0 = { tenue = { seq = SeqG("t1_grd0"), duree = 1.3, fondu = 0.2 }, pareur = { seq = SeqG("t1_ght1"), vitesse = 1 } },
    t2_grd0 = { tenue = { seq = SeqG("t2_grd0"), duree = 1.3333, fondu = 0.2 }, pareur = { seq = SeqG("t1_ght1"), vitesse = 1 } },
}
local CV_BLOC = CreateConVar("ark_bukijutsu_m1_blocage", "t1_grd0", { FCVAR_REPLICATED },
    "Blocage (F) du style Bukijutsu : t1_grd0 (n° 11), t2_grd0 ou taijutsu (systeme) (sh_ark_bukijutsu_toshi_garde.lua)")
local FAM
function T.AppliquerBlocage(nom)
    local D = T.BLOCAGES[nom]
    T.BlocageNom = D and nom or "taijutsu"
    if not (D and istable(K) and istable(K.CFG) and istable(K.CFG.FAMILLES_GARDE)) then FAM = nil return end
    Duree(D.tenue.seq, D.tenue.duree)
    Duree(D.pareur.seq, 1.0)            -- 1tenght1 (0,33 s) + blocage tenu 0,63 s (construire_m1g.py : TENIR)
    local base = K.CFG.FAMILLES_GARDE.taijutsu
    FAM = {
        tenue = { seq = D.tenue.seq, fondu = D.tenue.fondu },
        pareur = D.pareur,
        brisee = base and base.brisee or { seq = "arkaia_m_guard_guardbreak_start", duree = 2 },
        proxy = true,
        cote = { main = "deux", seq = "deux" },
    }
    FAM.def = { seq = FAM.tenue.seq, proxy = true, fondu = FAM.tenue.fondu }
    FAM.sansVrai = "garde du Bukijutsu : parade " .. FAM.tenue.seq .. " au proxy"
    K.CFG.FAMILLES_GARDE.bukijutsu = FAM
end
if istable(K) and isfunction(K.FamilleGarde) and not K.ArkBkFamilleGarde then
    local base = K.FamilleGarde
    K.ArkBkFamilleGarde = base
    K.FamilleGarde = function(ply)
        if FAM and IsValid(ply) and ply:GetNWString("Ark_Toshi_Style", "") == T.STYLE and K.Mode(ply) == "combat" then return FAM end
        return base(ply)
    end
end

-- V6p-8 (bkm8i : au 2e appui sur F apres un coup pare, le corps passait DEBOUT en une image puis s'accroupissait) : le serveur
-- (K.DebutGarde) arrete l'anim en cours (Ark_Toshi.StopAnim) ; il gardait l'etat du geste du pareur, pourtant FINI, et envoyait
-- donc un message d'arret : le client relachait aussitot le proxy (garde n° 5 effacee, vrai modele debout 1 image). Pour un joueur
-- au style Bukijutsu, un geste non boucle deja termine est seulement oublie cote serveur : aucun message (chez les clients, il
-- est fini depuis longtemps).
if SERVER and isfunction(Ark_Toshi.StopAnim) and not Ark_Toshi.ArkBkStopAnim then
    local base = Ark_Toshi.StopAnim
    Ark_Toshi.ArkBkStopAnim = base
    Ark_Toshi.StopAnim = function(ent, ...)
        local st = IsValid(ent) and ent.Ark_Toshi_Anim
        if st and ent:IsPlayer() and not st.boucle and st.t0 and ent:GetNWString("Ark_Toshi_Style", "") == T.STYLE then
            local d = tonumber(st.jusqua) or 0
            if d <= 0 then d = tonumber(st.duree) or 0 end
            if d > 0 and CurTime() >= st.t0 + d / math.max(tonumber(st.rate) or 1, 0.01) + 0.05 then
                ent.Ark_Toshi_Anim = nil
                return
            end
        end
        return base(ent, ...)
    end
end

-- ── FINISHER « coup de masse » (Toshi : « une mase qui tape en piquée ??? ») : 2tenhola1 de TenTen adulte, images 28 -> 70 :
-- elan au-dessus de la tete (gourdin a deux mains derriere la tete), pas en avant, ecrasement au sol devant elle (image 48 = 20e
-- de la sequence), tenue accroupie jusqu'a la garde (n° 5, accroupie aussi). Gourdin a DEUX MAINS (donnees_m1_masse.lua :
-- main gauche pres du pommeau, droite plus haut sur le manche) ; zone multi-cibles devant elle a l'impact ; victimes projetees
-- (comme le finisher V6o) ; poussiere et onde au sol (theme client, T.ImpactMasse).
local RATE = 1.15
local IMG_IMPACT = 20
T.MASSE = { seq = SeqG("f_masse"), images = 55, impact = IMG_IMPACT, rate = RATE, rangement = 34 }
if istable(CFG.SONS_EXACTS) then
    CFG.SONS_EXACTS.bukijutsu_masse_vent = "ark_bukijutsu/s_pl_se_swing_midium_01.wav"
    CFG.SONS_EXACTS.bukijutsu_masse_sol = "ark_bukijutsu/s_pl_se_groundhit2.wav"
    CFG.SONS_EXACTS.bukijutsu_masse_lourd = "ark_bukijutsu/s_boss_hit_heavy1.wav"
end
local VENT = { "Dans_le_vent_1", "Dans_le_vent_2", "Dans_le_vent_3", "Dans_le_vent_4" }
local tImpact = IMG_IMPACT / 30 / RATE
T.FINISHERS = T.FINISHERS or {}
T.FINISHERS.estoc = T.FINISHERS.estoc or C["Bukijutsu_1_Ground_5"]
T.FINISHERS.masse = {
    fin = 0.6,
    arme = "bok", don = "masse", final = true, lacet = 0, deux_mains = true,
    rangement = T.MASSE.rangement / 30,           -- l'arme part (rouleau ou fumee) quand elle s'est relevee de l'impact (image 34)
    exec = {
        -- 55 images (43 du jeu + 12 de fin tenue, 1,8 s) jouees x 1,15 = 1,57 s ; sortie (fondu 0,3 s) a 1,27 s : apres le geste
        -- du calque 0 du vrai modele (bkm8d : jusqu'a 1,2 s ; avant, la fin de l'anim laissait voir le vrai modele debout)
        { 0, "anim", choix = { T.MASSE.seq }, rate = RATE, jusqua = 1.8, fondu_sortie = 0.3, qui = "a" },
        { 0.05, "son", choix = VENT, vol = 0.6, qui = "a" },
        -- pas en avant pendant l'elan (le bassin avance de ~37 u dans le jeu, derive retiree de la sequence)
        { 0.12, "elan", dir = { 1, 0, 0 }, force = 300, duree = 0.3, amorti = true, qui = "a" },
        { tImpact - 0.12, "son", choix = { "bukijutsu_masse_vent" }, vol = 0.7, pitch = 0.85, qui = "a" },
        { tImpact, "son", choix = { "bukijutsu_masse_sol" }, vol = 0.85, pitch = 0.95, qui = "a" },
        { tImpact, "son", choix = { "bukijutsu_masse_lourd" }, vol = 0.6, pitch = 1.0, qui = "a" },
        { tImpact, "zone", id = "zone1", duree = 0.1, zone = { 200, 230, 160 }, avance = 150, multi = true, qui = "a" },
        { 0.6, "fin", qui = "a" },
    },
    ctx = {
        ["zone1"] = {
            { 0, "degats", n = 20, sans_fx = true, qui = "v" },
            { 0, "fx", nom = "ARK_ImpactHit_V2", duree = 3, impact = true, qui = "v" },
            { 0, "son", choix = { "lame_touche_11" }, vol = 0.7, pitch = 0.9, qui = "v" },
            { 0, "secousse", n = 6, qui = "a" },
            { 0, "elan", dir = { -1, 0, 0 }, force = 1400, duree = 1, qui = "v" },
            { 0, "anim", choix = { "arkaia_m_beaten_spinblowoff_bound_end" }, rate = 1.5, qui = "v" },
            { 0, "etourdi", d = 1.25, qui = "v" },
            { 0, "regarde", qui = "v" },
        },
    },
}
Duree(T.MASSE.seq, 1.8)
-- V6q (Toshi, 09/12 : « Met la massue de face tenue avec les 2 main quand tu frappe le sol stp a la fin ») : meme coup de masse,
-- mais la massue est tenue DE FACE, devant le corps, les deux mains sur le manche du debut de la levee jusqu'a l'impact (theme
-- client : RappelCorps / MatriceArmeBrute, drapeau « face ») ; « masse » (V6p, tenue de travers) reste disponible
T.FINISHERS.masse_face = table.Copy(T.FINISHERS.masse)
T.FINISHERS.masse_face.face = true
local CV_FIN = CreateConVar("ark_bukijutsu_m1_finisher", "masse_face", { FCVAR_REPLICATED },
    "Finisher du M1 Bukijutsu : masse_face (V6q, massue de face a deux mains), masse (V6p) ou estoc (V6o) (sh_ark_bukijutsu_toshi_garde.lua)")
function T.AppliquerFinisher(nom)
    nom = T.FINISHERS[nom] and nom or "estoc"
    C["Bukijutsu_1_Ground_5"] = T.FINISHERS[nom]
    T.FinisherNom = nom
    T._ParSeqSale = true                 -- le theme client relit la table des coups (ParSeq)
end

-- ── CHANGEMENT D'ARME : lu par le theme client (cl_style_bukijutsu.lua, T.ModeSwitch) ─────────────────────────────────────
local CV_SW = CreateConVar("ark_bukijutsu_m1_switch", "B", { FCVAR_REPLICATED },
    "Changement d'arme du M1 Bukijutsu : B (1 fumee), A (2 fumees) ou vol (V6o : l'arme vole du rouleau) (sh_ark_bukijutsu_toshi_garde.lua)")
function T.ModeSwitch()
    local v = string.upper(CV_SW:GetString())
    if v == "A" or v == "B" then return v end
    return "vol"
end

-- ── application ─────────────────────────────────────────────────────────────────────────────────────────────────────────────
function T.AppliquerGarde(nom)
    nom = T.GARDES[nom] and nom or "lee"
    local G = T.GARDES[nom]
    T.SEQ_GARDE_COMBAT = G.seq
    Duree(G.seq, G.duree)
    local P = istable(K) and istable(K.CFG) and istable(K.CFG.POSTURES) and K.CFG.POSTURES[T.STYLE]
    if P then
        P.seq = G.seq
        -- fondu d'entree en garde (sortie d'un coup / arret) ; la sortie vers un coup = fondu d'entree du coup (ark_toshi)
        P.fondu = math.max(P.fondu or 0, 0.18)
    end
    -- poings fermes en garde (gardes aux poings du jeu) ou doigts du jeu ; bras du finisher vers la pose de cette garde
    T.GARDE_POINGS = G.poings or false
    T.BRAS_GARDE = nom ~= "lee" and BRAS[nom] or nil
    T.GardeNom = nom
end
local function ToutAppliquer()
    T.AppliquerGarde(CV_GARDE:GetString())
    T.AppliquerBlocage(CV_BLOC:GetString())
    T.AppliquerFinisher(CV_FIN:GetString())
    ModeleG(T.GardeNom ~= "lee" or FAM ~= nil or T.FinisherNom == "masse" or T.FinisherNom == "masse_face")
end
ToutAppliquer()
for _, n in ipairs({ "ark_bukijutsu_m1_garde", "ark_bukijutsu_m1_blocage", "ark_bukijutsu_m1_finisher" }) do
    cvars.AddChangeCallback(n, function() ToutAppliquer() end, "ArkBkVariante")
end
if CLIENT then
    -- convars repliquees : le client suit les valeurs du serveur (verifiees une fois par seconde, rien d'alloue sauf changement)
    local vu = ""
    timer.Create("ArkBkVarianteSuivre", 1, 0, function()
        local v = CV_GARDE:GetString() .. "|" .. CV_BLOC:GetString() .. "|" .. CV_FIN:GetString()
        if v ~= vu then vu = v ToutAppliquer() end
    end)
end


-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_suiton/techniques/bruine.lua
-- Suiton : Bruine d'eau (Water Style: Showers) - kit Suiton, rang D, PROTOTYPE LOCAL v1 « bd1 » (copie fidele ; rien n'est pousse).
-- 20/11/2026 (choix de l'user : « Bruine d'eau », « la 2 ») : COPIE du jeu, Mei (2mkg), slot N3 :
--   2mkgprm_skl : PL_ANM_SKL03_ACT_1 -> anim 2mkgskl3_s : 5 tirs COMBO5 aux images 13 / 16 / 19 / 21 / 24 -> 2mkgcmr_e_begin00 :
--   2mkgcmr_e_blt00 tout de suite (RANDOM_CREATION 1, 10 ; guide 0,4) puis 2mkgcmr_e_blt01 7 images apres (RANDOM_CREATION 1, 15 ; non
--   guide) = 2 gouttes par tir, 10 en tout ; chaque goutte : ARROW 80 cm/img, gravite 5,8, Anm/Trail/Particle 2mkgeff1_blt2, son
--   S_waterHit au tir ; touche perso 2mkgcmb03_e_hit00 (chunk 2mkgeff1_miz_hit00, son S_waterHit) ; touche sol 2mkg_e_g_hit00 (chunk
--   2mkgeff1_ptc11, CONST_AXIS_UP, son S_waterHit). Conversion : D:\ss_suiton\_travail\bruine\conv\ (gen_manifeste_bruine.py,
--   bruine_60ips.py). Projectile : lua\entities\ark_suiton_goutte.lua.
-- Son : S_waterHit = btlcmn S_dmgEff_WATER.wav (alias prouve par le manifeste des sons, 13/11), copie dans sound\...\bruine\.
-- bd2 (20/11, retours de l'user sur bd1 ; bd1 archive dans D:\ss_suiton\_travail\bruine\_bd1\) :
--   - NUAGE du jeu (user : « les boules sortent d'un nuage qui se construit au-dessus de la tete ») = chunk Particle 2mkgskl3_s de
--     l'ANIM de Mei (spc\2mkgskl3.xfbin) : systeme _nuage pose au repere 1efc_dmy01 de l'anim (89,7 u devant, 136 u de haut) au
--     depart de l'anim ;
--   - depart des gouttes = les VRAIS reperes attach_fire00..04 : instances du factice 1efc_dmy01 DANS l'anim 2mkgskl3_s (dans le
--     nuage, 2,6-2,8 m de haut, 1,1-1,8 m devant), un repere par tir (storm_anm, 20/11) ;
--   - direction : ARROW tire DROIT vers la cible depuis le repere (gravite du jeu : la goutte retombe ; blt00 guide 0,4, blt01 non guide
--     -> tombe court, flaques devant la cible comme au clip) ; ecart aleatoire en cap 10 / 15 deg (HYPOTHESE) ;
--   - effet du sol pose droit (angle nul, CONST_AXIS_UP) : les maillages Y = haut sont tournes dans la conversion (rotation_deg).
-- ADAPTATIONS (nommees) :
--   - geste 2mkgskl3_s REMPLACE par 2 mudras (Suiton_01 : chien, rat) puis UN geste de bras leve (geste de base GMod
--     ACT_SIGNAL_HALT) ; pas d'aura de chakra (clip 0,2-0,4 s, OMISE) ;
--   - ZONE (regle du kit : projectile = touche en zone a l'impact) : 150 u autour de chaque impact, UNE touche par cible et par cast.
-- *** PROVISOIRE *** : degats, zone, chakra, recharge, niveaux, portee.
-- bd5 (20/11, user : « les projectile doivent touchee l adversaire ou plusieur personne » ; bd4 archive dans _bd4\) :
--   - CHAQUE jet finit SUR un adversaire : les 10 jets sont repartis (tour a tour, la cible visee d'abord) entre les adversaires a
--     R_REPARTITION u de la cible visee (ou du point vise) ; un seul adversaire -> tous sur lui. Guidage « assure » pour TOUS les
--     jets (blt00 et blt01) : guidage du jeu 0,4 par image SANS le cone de 95 deg (simulation : 15/15 touches de 150 a 700 u) ;
--     contact au corps puis flaque sous ses pieds ; degats a CHAQUE touche (cle par jet). ADAPTATIONS demandees.
--   - NUAGE : 3 variantes a choisir par l'user (A pluie gris-bleu + bruine, B nuage d'eau marbre, C brume claire bleutee qui
--     tourne) ; E.BRUINE_NUAGE = "A" | "B" | "C" (banc), defaut A en attendant le choix.
-- 01/12/2026 (Toshi : « dans le suiton retire ça et met la flaque de la prison suiton », d'abord fait pour un TikTok, puis voulu dans
--   la technique) : la flaque en spirale sous la victime (PCF _sol) est REMPLACEE par la flaque de la Prison aqueuse pc8 dessinee en
--   Lua (voir FlaquePrison plus bas). Rien d'autre ne change (bulle, jets, touches, degats, timing). Sauvegarde :
--   D:\ss_suiton\_travail\sauvegardes\avant_flaque_prison_bruine_20261201\.

local E = ARK_SUITON
local function SonNV2(id, c, p, n, h, v) local N = ARK_NV2 if N and N.SonPos then return N.SonPos(id, c, p, n, h, v) end sound.Play(c, p, n, h, v) end      -- 06/12 (Slayn : sons adaptes a la taille) : portee du rang, source ramenee dans le monde (ark_nv2/sh_portee_sons.lua)
local PCF = "arkaia_storm_suiton_bruine"
local FX_GOUTTE, FX_TOUCHE, FX_SOL = PCF .. "_goutte", PCF .. "_touche", PCF .. "_sol"
local FX_NUAGES = { A = PCF .. "_nuage_a", B = PCF .. "_nuage_b", C = PCF .. "_nuage_c" }
-- bd8 (user 20/11 ~18:30 : « faire une boule d'eau [...] au-dessus de l'utilisateur et les projectiles sortent de la bulle d'eau ») :
-- BULLE D'EAU par defaut (E.BRUINE_AVEC_NUAGE = true remet le nuage E.BRUINE_NUAGE). ADAPTATION demandee. Bulle = sphere d'eau du jeu
-- 7brteff1_wtr00_00 en sprite (conversion) ; chaque jet sort de la SURFACE de la bulle cote cible (petite gerbe + onde : _sortie).
local FX_BULLE, FX_SORTIE = PCF .. "_bulle", PCF .. "_sortie"
-- bd9 (user : « je veux une bulle en 3d pas un truc flat tu capte ? ») : bulle = SPHERE MAILLEE rendue en Lua (entite ark_suiton_bulle :
-- coques toon + Refract + liseré) ; ses gouttes en PCF (_bulle_fx). Sprite bd8 (_bulle) seulement si E.BRUINE_BULLE_SPRITE = true.
local FX_BULLE_FX = PCF .. "_bulle_fx"
local BULLE_CENTRE = Vector(15, 0, 168)    -- bd8 : centre (avant, gauche, haut) depuis les pieds : au-dessus de la tete (A REGLER au banc)
local R_BULLE = 48                         -- bd8 : rayon de la bulle (conversion : R_BULLE de gen_manifeste_bruine.py)
local DECALAGE_BULLE = 0.2                 -- bd10 : decalage des tirs (s) pour que la formation de la bulle 3D se voie
local R_REPARTITION = 250       -- bd5 : rayon (u) autour de la cible visee dans lequel les jets se repartissent (PROVISOIRE, note)
local IMG = 1 / 30
local S_WATERHIT = "s_waterhit.wav"
local ECH = 1.0                 -- CP1.x : echelle 1:1 du jeu
-- 5 tirs COMBO5 (mots 0x00a5000d.. de 2mkgprm_skl) ; blt01 7 images apres blt00 (begin00 action 1, FRAME_ELAPSED 7)
local TIRS = { 13 * IMG, 16 * IMG, 19 * IMG, 21 * IMG, 24 * IMG }
local DECALE_BLT01 = 7 * IMG
-- bd2 : reperes de tir attach_fire00..04 de l'anim 2mkgskl3_s (instances de 1efc_dmy01, fixes sur toute l'anim), Storm (x ; y ; z) cm
-- -> (avant = -y, gauche = x, haut = z) x 0,4985 u, depuis les pieds du lanceur
local FIRE = {
    Vector(89.73, 0.00, 135.99),     -- attach_fire00 (0 ; -180 ; 272,8)
    Vector(76.27, 23.88, 131.85),    -- attach_fire01 (47,9 ; -153 ; 264,5)
    Vector(76.27, -24.88, 141.37),   -- attach_fire02 (-49,9 ; -153 ; 283,6)
    Vector(56.53, -35.24, 137.59),   -- attach_fire03 (-70,7 ; -113,4 ; 276)
    Vector(56.53, 37.59, 139.78),    -- attach_fire04 (75,4 ; -113,4 ; 280,4)
}
local NUAGE = Vector(89.73, 0.00, 135.99)   -- repere 1efc_dmy01 (instance 1efc_dmy01) a l'image 0 : (0 ; -180 ; 272,8) cm
-- bd3 ADAPTATION demandee par l'user (« un nuage qui pop directement au-dessus de l'utilisateur et qui envoie les boules depuis le
-- nuage ») : nuage et points de tir RECULES de 89,73 u (le jeu les met 1,1-1,8 m devant) : nuage juste au-dessus de la tete, hauteur et
-- disposition des 5 points du jeu gardees
-- bd3b (Core : « le bas du nuage au-dessus du crane, jamais devant le visage ») : nuage et points de tir RELEVES de 30 u (centre
-- ~166 u ; bouffees de ~44 u, nappe de +-26 u -> bas du nuage ~96 u, au-dessus de la tete a 72 u). ADAPTATION demandee.
-- bd3c (Core + 2 passages du jeu : nappe LARGE, PLATE et HAUTE au-dessus de Mei et vers la cible, dont seul le dessous entre par le
-- haut de l'image du clip) : CENTRE DE LA NAPPE 200 u devant, 230 u de haut (au cadrage du clip, le haut de l'image est a ~181 u a
-- cette distance : seul le dessous se voit) ; points de tir = ceux du jeu (56-90 u devant, ecart lateral du jeu) RELEVES de 65 u
-- (~200 u : dans le bas de la nappe, les gouttes sortent du nuage et entrent par le haut de l'image comme au jeu). ADAPTATIONS.
-- bd5 (Core : les 3 variantes « pop » AU-DESSUS DE LA TETE du lanceur et les jets en sortent) : centre ramene a 160 u devant, 235 u
-- de haut (la nappe couvre la tete et va vers la cible) ; les couches du nuage sont maintenant decalees PAR RAPPORT A CE CENTRE
-- (offset vertical seul dans la conversion) : CP0 = centre de la nappe (tourbillon de C autour de CP0)
local CENTRE_NAPPE = Vector(160, 0, 262)       -- bd5 k2 : releve de 27 u (banc k1 : bas du nuage a hauteur d horizon au loin)
local MONTEE_TIRS = 65
for k = 1, #FIRE do FIRE[k] = FIRE[k] + Vector(0, 0, MONTEE_TIRS) end
local PORTEE = 1200             -- PROVISOIRE : visee sans cible
local SOL_ANG = angle_zero      -- bd2 : CONST_AXIS_UP ; maillages Y = haut tournes dans la conversion (bd1c : Angle(90,0,0) sans effet sur les MDL)
-- bd2b : diagnostic d'orientation FAIT (banc 20261120_075846_e1 : mode 0 « H1 » = gouttes dans l'axe du vol) ; bd2c : mode 0 pour toutes
E.BRUINE_DIAG_ORIENT = nil

local function PointLocal(ply, o)
    local a = Angle(0, ply:EyeAngles().y, 0)
    return ply:GetPos() + a:Forward() * o.x - a:Right() * o.y + Vector(0, 0, o.z)
end

ARK_SUITON_RANGS = ARK_SUITON_RANGS or {}
ARK_SUITON_RANGS["bruine"] = {
    name = "Suiton : Bruine d'eau", kit = "suiton", rank = "D", prereq_grade = "genin", max_level = 5, skill_point_cost = 1, category = "Suiton",
    provisoire = true,                                   -- PROVISOIRE : grille D des autres kits ; degats PAR CAST (une touche par cible)
    puissance = { degats = 35, zone = 150, portee = PORTEE },
    levels = {
        [1] = { chakra_cost = 35, cooldown = 25, chakra = 35, recharge = 25, degats = 35 },
        [2] = { chakra_cost = 38, cooldown = 23, chakra = 38, recharge = 23, degats = 38 },
        [3] = { chakra_cost = 40, cooldown = 22, chakra = 40, recharge = 22, degats = 41 },
        [4] = { chakra_cost = 42, cooldown = 20, chakra = 42, recharge = 20, degats = 44 },
        [5] = { chakra_cost = 45, cooldown = 18, chakra = 45, recharge = 18, degats = 47 },
    },
}

-- chute commune (1cmndwn0 puis releve 1cmndxn0, modele d'anims du Doton), copie de techniques\coupe.lua : une seule chute par cast
local HC = "arkaia_doton_garde_"
local DWN, DXN = 1.5667, 0.5333
local function Chute(e)
    if not (IsValid(e) and e:IsPlayer() and e:Alive()) then return end
    local P_ = E.PREFIXE
    if e[P_ .. "_ReacFin"] and e[P_ .. "_ReacFin"] > CurTime() then return end
    local cast = e[P_]
    if cast and not cast.fini then return end
    local jeton = (e[P_ .. "_ReacJeton"] or 0) + 1
    e[P_ .. "_ReacJeton"] = jeton
    e[P_ .. "_ReacFin"] = CurTime() + DWN + DXN
    E.Immobiliser(e, DWN + DXN)
    E.EtatAnim(e, { seq = HC .. "dwn0", t0 = CurTime(), vitesse = 1, boucle = false, fin = 0.2, fout = 0, haut = false })
    timer.Simple(DWN - 0.05, function()
        if IsValid(e) and e:Alive() and e[P_ .. "_ReacJeton"] == jeton then
            E.EtatAnim(e, { seq = HC .. "dxn0", t0 = CurTime(), vitesse = 1, boucle = false, fin = 0.25, fout = 0.3, haut = false })
        end
    end)
    timer.Simple(DWN + DXN + 0.05, function()
        if not IsValid(e) then return end
        e[P_ .. "_ReacFin"] = nil
        if e[P_ .. "_ReacJeton"] == jeton then E.EtatAnim(e, nil, 0.3) end
    end)
end

local function JouerSon(nom, pos, vol)
    local chemin = E.CheminSon("bruine", nom)
    SonNV2("suiton/bruine", chemin, pos, 80, 100, vol or 1)
    hook.Run(E.PREFIXE .. "_Son", game.GetWorld(), chemin, "jouer")
end

-- 01/12/2026 : FLAQUE DE LA PRISON AQUEUSE pc8 (validee le 21/11, DA Suiton unique) a la place de la flaque en spirale (PCF _sol,
-- chunk 2mkgeff1_ptc11). Meme rendu que la flaque de la Prison (ark_suiton_prison.lua, DrawTranslucent, partie 0) : memes materiaux
-- (slayn/arkaia/arkaia_storm/suiton_prison/..._bulle_flaque et _ronds, copies a l'identique de prison\_pc8), meme taille (socle 1,3 x la
-- bulle de 52 u : E.PRISON si la Prison est chargee), apparition en onde 0,45 s, rotation lente, rides qui s'etalent, petit rond sous
-- chaque goutte. Recette du banc TikTok (D:\claude\tiktok_guerre\...\sv_ark_guerre_flaque.lua, cl_ark_d_guerre_flaque.lua).
-- Une flaque par victime, centree sur le sol sous elle : les gouttes qui tombent a moins de 80 u d'une flaque encore pleine la prolongent.
-- Duree = celle de l'ancienne flaque : la PCF _sol vivait 2,33 s apres la goutte (emission 1 s + rides 40 img a 30 i/s) -> pleine
-- jusqu'a 1,43 s apres la derniere goutte, puis s'efface en 0,9 s (fondu de la Prison).
local NET_FLAQUE = "ArkSuiton_BruineFlaque"
local FlaquePrison
if SERVER then
    util.AddNetworkString(NET_FLAQUE)
    -- centre : sol sous la victime (ou sous le point d'impact) ; goutte : point de chute de la goutte (petit rond)
    FlaquePrison = function(centre, goutte)
        local rf = RecipientFilter()
        rf:AddPVS(centre)
        net.Start(NET_FLAQUE)
            net.WriteVector(centre)
            net.WriteVector(goutte or centre)
        net.Send(rf)
    end
else
    local DOS = "slayn/arkaia/arkaia_storm/suiton_prison/arkaia_storm_suiton_prison_bulle_"     -- = DOS de ark_suiton_prison.lua
    local UP = Vector(0, 0, 1)
    local PLEINE, FONDU = 1.43, 0.9          -- s apres la derniere goutte
    local REUNIR = 80 * 80                   -- u^2 : une goutte a moins de 80 u d'une flaque pleine la prolonge
    local MAX_FLAQUES = 32
    local FLAQUES = {}
    local M_FLAQUE, M_RONDS

    net.Receive(NET_FLAQUE, function()
        local c, g = net.ReadVector(), net.ReadVector()
        local now = CurTime()
        for _, f in ipairs(FLAQUES) do
            if now - f.der < PLEINE and f.pos:DistToSqr(c) < REUNIR then
                f.der = now
                f.ronds[#f.ronds + 1] = { pos = g, t = now }
                return
            end
        end
        if #FLAQUES >= MAX_FLAQUES then table.remove(FLAQUES, 1) end
        FLAQUES[#FLAQUES + 1] = { pos = c, t0 = now, der = now, ronds = { { pos = g, t = now } } }
    end)

    -- avant les translucides : la flaque reste sous les gerbes et les touches (le corps, opaque, la cache deja par la profondeur)
    hook.Add("PreDrawTranslucentRenderables", "ArkSuiton_BruineFlaque", function(depth, sky)
        if depth or sky or #FLAQUES == 0 then return end
        local B = E.PRISON or {}
        local D = 2 * (B.rayon or 52) * (B.socle or 1.3) / 0.86             -- bord moyen de la flaque a 0,86 de la texture
        M_FLAQUE = M_FLAQUE or Material(DOS .. "flaque")
        M_RONDS = M_RONDS or Material(DOS .. "ronds")
        local now = CurTime()
        for i = #FLAQUES, 1, -1 do
            local f = FLAQUES[i]
            local t = now - f.t0
            local fin = math.Clamp(1 - (now - f.der - PLEINE) / FONDU, 0, 1)
            if fin <= 0 then
                table.remove(FLAQUES, i)
            else
                local u = math.Clamp(t / 0.45, 0, 1)
                local ap = 1 - (1 - u) ^ 3
                local al = math.min(1, u * 2.5) * fin
                local ps = f.pos + Vector(0, 0, 0.6)
                render.SetMaterial(M_FLAQUE)
                render.DrawQuadEasy(ps, UP, D * ap, D * ap, Color(255, 255, 255, math.floor(255 * al)), -25 * t)
                render.SetMaterial(M_RONDS)
                for k = 0, 2 do                                              -- rides qui partent du centre et s'etalent
                    local ph = (t / 1.6 + k / 3) % 1
                    local s = 0.08 + 0.92 * ph
                    render.DrawQuadEasy(ps + Vector(0, 0, 0.2), UP, D * 0.9 * s, D * 0.9 * s,
                        Color(255, 255, 255, math.floor(255 * al * math.sin(ph * math.pi) * 0.8)), 40 * k)
                end
                for j = #f.ronds, 1, -1 do                                   -- petit rond sous chaque goutte
                    local r = f.ronds[j]
                    local ph = (now - r.t) / 0.5
                    if ph >= 1 then
                        table.remove(f.ronds, j)
                    else
                        local d = 10 + 22 * ph
                        render.DrawQuadEasy(r.pos + Vector(0, 0, 0.85), UP, d, d,
                            Color(255, 255, 255, math.floor(255 * al * (1 - ph) * 0.9)), 0)
                    end
                end
                if u < 1 then                                                -- onde d'apparition
                    local s = 0.3 + 0.8 * u
                    render.DrawQuadEasy(ps + Vector(0, 0, 0.3), UP, D * s, D * s, Color(255, 255, 255, math.floor(255 * (1 - u))), 0)
                end
            end
        end
    end)
end

-- geste de bras leve : sequence de base du modele joueur (ACT_SIGNAL_HALT), jouee chez les clients dans le slot de geste du kit
-- (cl_moteur.lua, NET_ANIM) ; repli : lancer de grenade par-dessus l'epaule
local function GesteBrasLeve(ply)
    -- 06/12 soir (Slayn : gestes GMod a remplacer) : geste de reference sur le vrai modele (salve de projectiles crachee (Phoenix Flower)), sinon le geste d'avant
    local MN = ARK_MUDRAS_NV2
    local w = MN and MN.GesteWos and MN.GesteWos(ply, "phoenix")
    if w then return w end
    local nom
    for _, act in ipairs({ ACT_SIGNAL_HALT, ACT_HL2MP_GESTURE_RANGE_ATTACK_GRENADE }) do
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

-- arc balistique HAUT de depart s vers le but b (vitesse v, gravite g) ; hors de portee : 45 deg
-- bd1b (banc 20261120_064742_e1) : l'arc BAS (18 deg, sommet 27 u au-dessus de la main) restait plat ; au clip les traits d'eau
-- arrivent du HAUT de l'image et retombent raides sur la cible (0,78 -> 0,95 s) = arc haut (~68 deg a 424 u, sommet ~4,7 m)
local function Visee(s, b, v, g)
    local d = b - s
    local dh = Vector(d.x, d.y, 0)
    local x = dh:Length()
    if x < 1 then return Vector(0, 0, v) end
    dh:Normalize()
    local h = d.z
    local disc = v ^ 4 - g * (g * x * x + 2 * h * v * v)
    local th
    if disc < 0 then th = math.rad(45) else th = math.atan((v * v + math.sqrt(disc)) / (g * x)) end
    return dh * (v * math.cos(th)) + Vector(0, 0, v * math.sin(th))
end

-- ecart aleatoire d'au plus a degres en CAP (lacet) autour de la direction de vel : tirage uniforme dans [-a, a]
-- bd1b : sur l'arc haut, un ecart en elevation change la portee de 100 a 500 u (gouttes retombant pres du lanceur) ; au clip les
-- eclaboussures restent autour de la cible -> ecart en cap seulement (HYPOTHESE de lecture de shotParam2)
local function Ecart(vel, a)
    local h = Vector(vel.x, vel.y, 0)
    local lh = h:Length()
    if lh < 1 then return vel end
    local yaw = math.rad(math.Rand(-a, a))
    local c, s = math.cos(yaw), math.sin(yaw)
    return Vector(vel.x * c - vel.y * s, vel.x * s + vel.y * c, vel.z)
end

E.Definir("bruine", {
    nom = "Suiton : Bruine d'eau",
    pcf = PCF,
    systemes = { FX_GOUTTE, FX_GOUTTE .. "_fx", FX_TOUCHE, FX_SOL, FX_BULLE, FX_BULLE_FX, FX_SORTIE, FX_NUAGES.A, FX_NUAGES.B, FX_NUAGES.C },    -- bd4 : _goutte_fx = trainee + gouttelettes
    sons = { S_WATERHIT },
    modeles = { "models/ark_nt/ark_nt_mudras.mdl", "models/slayn/arkaia/arkaia_doton/anims/arkaia_doton_garde.mdl",
                "models/slayn/arkaia/arkaia_storm/suiton_bruine/arkaia_storm_suiton_bruine_bulle3d.mdl",       -- bd9 : bulle 3D
                "models/slayn/arkaia/arkaia_storm/suiton_bruine/arkaia_storm_suiton_bruine_sphere.mdl" },      -- bd23 : sphere fine
    mudras = { "chien", "rat" },                          -- SetMudras du Suiton_01 de la reference (rang D = 2 signes)
    gel = false,
    duree_max = 4,
    commun = { chakra = 35, recharge = 25, degats = 35, zone = 150, echelle = ECH },    -- PROVISOIRE
    niveaux = {
        [1] = { degats = 35 }, [2] = { degats = 38, chakra = 38, recharge = 23 }, [3] = { degats = 41, chakra = 40, recharge = 22 },
        [4] = { degats = 44, chakra = 42, recharge = 20 }, [5] = { degats = 47, chakra = 45, recharge = 18 },
    },

    Lancer = function(c)
        local ply = c.ply
        local geste = GesteBrasLeve(ply)
        c:Journal("geste %s", tostring(geste))
        -- nuage du jeu (chunk Particle 2mkgskl3_s de l'anim, emis a l'image 0). bd3b : la conversion place DEJA les fumees au repere
        -- 1efc_dmy01 (offset 90,2 u devant, 136 u de haut depuis l'origine de l'anim) -> CP0 = PIEDS du lanceur, recules de 90,2 u
        -- (ADAPTATION demandee : nuage juste au-dessus de la tete) ; bd2-bd3 : CP0 deja a 136 u -> nuage a 5,4 m (offset compte 2 fois)
        -- bd3c : CP0 tel que centre de la nappe = CENTRE_NAPPE (la conversion ajoute l'offset du repere 1efc_dmy01 : 90,2 u ; 136 u)
        -- bd5 : CP0 = centre de la nappe (offsets des couches relatifs a ce centre) ; variante choisie (banc) ou A
        -- bd8 : bulle d'eau par defaut ; nuage seulement si E.BRUINE_AVEC_NUAGE = true (variante E.BRUINE_NUAGE, defaut A). Le
        -- harnais bd5 pose encore E.BRUINE_NUAGE = "A" a chaque prise : sans effet sur la bulle.
        local variante = E.BRUINE_AVEC_NUAGE and (FX_NUAGES[E.BRUINE_NUAGE or "A"] and (E.BRUINE_NUAGE or "A") or "A") or nil
        local centreBulle, bulleEnt
        if variante then
            c:Journal("nuage variante %s", variante)
            E.FxLibre(FX_NUAGES[variante], PointLocal(ply, CENTRE_NAPPE), Angle(0, ply:EyeAngles().y, 0), 2.8, ECH)
        else
            centreBulle = PointLocal(ply, BULLE_CENTRE)
            c:Journal("bulle d'eau %s", tostring(centreBulle))
            if E.BRUINE_BULLE_SPRITE or not E.BulleEau then
                E.FxLibre(FX_BULLE, centreBulle, Angle(0, ply:EyeAngles().y, 0), 2.2, ECH)            -- bd8 : sprite plat
            else
                -- bd10 : formation de 0,55 s bien visible -> jets decales de +0,2 s, eclat a 1,48 s (au lieu de 1,28 s)
                -- bd23 : bulle de DEMONSTRATION (prise orbite du banc seulement : E.BRUINE_BULLE_DEMO = 4) qui dure plus longtemps
                local demo = tonumber(E.BRUINE_BULLE_DEMO or 0) or 0
                bulleEnt = E.BulleEau({ pos = centreBulle, ang = Angle(0, ply:EyeAngles().y, 0), vie = demo > 0 and demo + 0.4 or 1.8,
                                        eclat = demo > 0 and demo or 1.48 })
                E.FxLibre(FX_BULLE_FX, centreBulle, Angle(0, ply:EyeAngles().y, 0), 2.2, ECH)         -- gouttes (formation, eclat)
            end
        end

        -- cible (cone de 20 deg) ou point vise, fixes au 1er tir ; bd5 : liste des adversaires entre lesquels les jets se repartissent
        local cible, vise, liste
        local restantes = 2 * #TIRS
        local B = E.GOUTTE
        local nJet = 0

        local function Finir(cc)
            restantes = restantes - 1
            if restantes <= 0 then cc:Apres(0.1, function(c3) c3:Fin("touche", true) end) end
        end

        -- bd3 ADAPTATION demandee par l'user (« la flaque d'eau que la boule laisse doit etre sous les pieds de la personne qui se la
        -- prend ») : la flaque et la gerbe (2mkg_e_g_hit00) se posent au SOL SOUS LA CIBLE (projection verticale, ecart de +-20 u pour
        -- ne pas empiler) a chaque goutte qui la touche OU qui tombe pres d'elle ; sans cible : au point d'impact (le jeu)
        -- 01/12 : SolPoint = sol sous un point (centre de la flaque pc8) ; SolSous inchange (meme trace, +-20 u)
        local function SolPoint(p)
            local tr = util.TraceLine({ start = p + Vector(0, 0, 16), endpos = p - Vector(0, 0, 200), mask = MASK_SOLID_BRUSHONLY })
            return tr.Hit and tr.HitPos or p
        end
        local function SolSous(e)
            local q = SolPoint(e:GetPos())
            return q + Vector(math.Rand(-20, 20), math.Rand(-20, 20), 0)
        end

        local function Impact(cc, pos, dir, victime, sol, j, vers)
            local sous = IsValid(victime) and victime or (IsValid(vers) and vers:GetPos():Distance(pos) <= cc.cfg.zone and vers) or nil
            if IsValid(victime) then
                E.FxLibre(FX_TOUCHE, pos, dir:Angle(), 1.2, ECH)                  -- 2mkgcmb03_e_hit00 (orientation du tir)
            end
            -- 2mkg_e_g_hit00, CONST_AXIS_UP. Maillages du sol faits Y = HAUT (flaque 1efc_wtr08, rides 1efc_rpl01, gerbes
            -- 1efc_wtr06/07) : tournes dans la conversion (rotation_deg) ; systeme pose a angle nul
            -- 01/12 : flaque de la Prison pc8 au lieu de la flaque en spirale (avant : E.FxLibre(FX_SOL, SolSous(sous) | pos, SOL_ANG, 2.0, ECH))
            if IsValid(sous) then
                FlaquePrison(SolPoint(sous:GetPos()), SolSous(sous))
            elseif not IsValid(victime) then
                local q = SolPoint(pos)
                FlaquePrison(q, q)
            end
            JouerSon(S_WATERHIT, pos, 1)
            -- bd5 : degats a CHAQUE touche (cle par jet) ; zone du kit autour de l'impact. PROVISOIRE : degats du niveau / 10 par jet,
            -- arrondis au-dessus (une cible qui prend les 10 jets ~ les degats d'un cast de la grille D)
            local dmg = math.max(1, math.ceil((cc.cfg.degats or 35) / (2 * #TIRS)))
            for _, e in ipairs(cc:Cibles(pos + Vector(0, 0, 8), cc.cfg.zone)) do
                -- 08/12 (Toshi : « la Bruine d'eau ne devrait pas stun ») : degats seuls, plus de chute ni d'immobilisation (Chute)
                cc:Toucher(e, { degats = dmg, cle = "bruine_j" .. tostring(j or 0) })
            end
            Finir(cc)
        end

        local function Vivant(e)
            return IsValid(e) and ((e:IsPlayer() and e:Alive()) or (not e:IsPlayer() and e:Health() > 0))
        end

        -- bd5 : cible visee (cone de 20 deg) ou point vise, puis les adversaires a R_REPARTITION u autour (cible visee en tete, puis
        -- du plus proche au plus loin) ; fixes au 1er tir
        local function Choisir(cc)
            if liste then return end
            local aim, oeil = ply:GetAimVector(), ply:EyePos()
            cible = cc:CibleVisee(20, PORTEE)
            local centre
            if IsValid(cible) then
                vise = true
                centre = cible:GetPos()
            else
                local tr = util.TraceLine({ start = oeil, endpos = oeil + aim * PORTEE, filter = ply, mask = MASK_SOLID_BRUSHONLY })
                vise = tr.Hit and tr.HitPos or (oeil + aim * PORTEE)
                centre = vise
            end
            liste = cc:Cibles(centre + Vector(0, 0, 36), R_REPARTITION)
            table.sort(liste, function(x, y)
                if x == cible then return true end
                if y == cible then return false end
                return x:GetPos():DistToSqr(centre) < y:GetPos():DistToSqr(centre)
            end)
            if IsValid(cible) and liste[1] ~= cible then table.insert(liste, 1, cible) end
            local noms = {}
            for _, e in ipairs(liste) do noms[#noms + 1] = e:IsPlayer() and e:Nick() or e:GetClass() end
            cc:Journal("repartition des jets : %s", table.concat(noms, ", "))
        end

        -- jet j (1..10) -> adversaire (tour a tour) ; un adversaire mort ou retire est saute
        local function CibleDuJet(j)
            local n = #liste
            for d = 0, n - 1 do
                local e = liste[(j - 1 + d) % n + 1]
                if Vivant(e) then return e end
            end
            return nil
        end

        local function Tirer(cc, k, ecart)
            nJet = nJet + 1
            local j = nJet
            local a = Angle(0, ply:EyeAngles().y, 0)
            Choisir(cc)
            local vers = CibleDuJet(j)
            local depart
            if centreBulle then
                -- bd8 : depart sur la SURFACE de la bulle, cote cible (direction centre -> cible, ecart de +-14 deg en cap / +-10 deg
                -- en site pour que les jets ne sortent pas tous du meme point), petite gerbe + onde a la sortie
                local but0 = IsValid(vers) and vers:WorldSpaceCenter() or (isvector(vise) and vise or centreBulle + a:Forward() * 400)
                local d = (but0 - centreBulle):GetNormalized():Angle()
                d = (d + Angle(math.Rand(-10, 10), math.Rand(-14, 14), 0)):Forward()
                depart = centreBulle + d * (R_BULLE * 0.92)
                E.FxLibre(FX_SORTIE, centreBulle + d * R_BULLE, d:Angle(), 0.6, ECH)
                if E.BullePulse then E.BullePulse(bulleEnt) end                              -- bd9 : la bulle pulse a chaque jet
            else
                depart = PointLocal(ply, FIRE[k])                                -- attach_fire0(k-1), dans le nuage
            end
            local but = IsValid(vers) and vers:WorldSpaceCenter() or (isvector(vise) and vise or depart + a:Forward() * 400)
            -- bd2 : ARROW tire droit vers la cible depuis le repere (la gravite courbe la trajectoire vers le bas)
            local vise_dir = but - depart
            vise_dir:Normalize()
            local vel = Ecart(vise_dir * B.vitesse, ecart)
            JouerSon(S_WATERHIT, depart, 1)                                       -- SoundEffect de l'action ARROW (blt00 / blt01)
            local g = E.Goutte({
                depart = depart, vel = vel, lanceur = ply, cible = vers, guide = IsValid(vers), assure = IsValid(vers), ech = ECH,
                orient = E.BRUINE_DIAG_ORIENT and E.BRUINE_DIAG_ORIENT[k] or 0,      -- bd2b : diagnostic d'orientation (banc seulement)
                SurImpact = function(ent, pos, dir, victime, sol) Impact(cc, pos, dir, victime, sol, j, vers) end,
                SurFin = function() Finir(cc) end,                               -- 50 images : KILL sans effet (XML)
            })
            cc:Posseder(g, true)
        end

        -- bd10 ADAPTATION (user : « ya pas d anim quand elle ce forme ? ») : avec la bulle 3D, tous les tirs sont DECALES de +0,2 s pour
        -- que la formation (0,55 s) se voie avant le 1er jet (1er jet a 0,63 s au lieu de 0,43 s)
        local DEC = bulleEnt and DECALAGE_BULLE or 0
        for k = 1, #TIRS do
            c:Apres(TIRS[k] + DEC, function(cc) Tirer(cc, k, 10) end)                       -- 2mkgcmr_e_blt00
            c:Apres(TIRS[k] + DEC + DECALE_BLT01, function(cc) Tirer(cc, k, 15) end)        -- 2mkgcmr_e_blt01 (bd5 : guide aussi)
        end
    end,
})


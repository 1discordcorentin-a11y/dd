-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_doton/techniques/hiden.lua
-- Doton HIDEN : « Prison de terre » (DOME, V2 du 29/11) - kit Doton, rang HIDEN (au-dessus du S). PROTOTYPE LOCAL.
-- V2 (29/11), Toshi sur la main : « la main c etait pas sa mais fait un dome c mieux stp et a la fin du dome une grosse explosion de doton »,
-- « genre les pic de terre qui sorte de partout » -> DOME par defaut (sh_hiden_dome.lua, cl_hiden_dome.lua) : le sol tremble et se fend,
-- 14 cotes de roche jaillissent tout autour (pics droits) puis se courbent et ENFERMENT les cibles (retenues) ; le dome se ferme, gronde
-- (tressaille, poussiere par les fentes, sol qui se fend), puis EXPLOSE : pics de terre de partout (centre + sol tout autour), onde, poussiere,
-- debris, cratere herisse ; les cibles sont relachees (degats surtout a l'explosion, petit soulevement). Temps : H.DOME.T.
-- La MAIN (V1 ci-dessous, 28/11) reste derriere l'interrupteur ark_doton_hiden_main (0 = coupe, defaut), rien n'est supprime.
-- V1 : « Main de la Terre » (prison de terre en forme de main), 28/11/2026.
-- Rien n'est pousse ni publie. Interrupteur ark_doton_hiden (defaut 0 : technique refusee, arme absente du menu).
-- Toshi : « Oui, Prison de terre » (idee 7 du 27/11), puis « SI possible de faire un DOme je veux faire une main qui ce referme et les
-- joueur sont piegee dedans ». la reference n'a pas de S+ Doton : technique creee, dans la DA Doton VALIDEE (vrais rochers 3D bruns du kit,
-- poussiere, debris, terre fendue des retouches du 27/11 ; pas de cartoon, pas de contour, pas de lueur). Forme et sons inspires de la
-- « Prison de roche » de la reference (Doton_04 : bruits de roches qui frottent et d'effondrement, recopies dans sound/.../hiden/).
-- Deroulement (s apres les signes ; temps dans ark_doton/sh_hiden_main.lua, H.T) :
--   0      : le sol tremble et se fend sous la zone visee, cailloux qui sautillent ;
--   0,55   : une main geante de roche jaillit du sol (bouts des doigts d'abord), paume vers le haut : les cibles de la zone sont
--            soulevees sur la paume ; 1,05 -> 1,65 : elle monte encore et ouvre les doigts ;
--   1,65   : les doigts se referment en poing (0,4 s) : les cibles sont PIEGEES dedans ;
--   2,05   : le poing SERRE : un tic de degats toutes les 0,5 s ;
--   4,45   : le poing s'effrite, l'avant-bras s'enfonce dans le sol, les cibles retombent (degats finaux, chute) ; poussiere, debris,
--            sol fendu qui reste.
-- Regle de Toshi (sans entrave) : le lanceur n'est JAMAIS gele ; signes et gestes sur le haut du corps (ark_mudras_local), il marche,
-- saute, tourne ; la main nait la ou il vise. Seules les CIBLES dans la main sont retenues.
-- *** DEGATS, ZONE, CHAKRA, RECHARGE, SIGNES : PROVISOIRES *** (au-dessus du S « Tombeau du firmament » : 450 -> 570).

local E = ARK_DOTON
local function SonNV2(id, c, p, n, h, v) local N = ARK_NV2 if N and N.SonPos then return N.SonPos(id, c, p, n, h, v) end sound.Play(c, p, n, h, v) end      -- 06/12 (Slayn : sons adaptes a la taille) : portee du rang, source ramenee dans le monde (ark_nv2/sh_portee_sons.lua)
if not E or not E.Definir then return end

if SERVER then
    AddCSLuaFile("ark_doton/sh_hiden_main.lua")
    AddCSLuaFile("ark_doton/cl_hiden.lua")
    AddCSLuaFile("ark_doton/sh_hiden_dome.lua")
    AddCSLuaFile("ark_doton/cl_hiden_dome.lua")
end
include("ark_doton/sh_hiden_main.lua")
include("ark_doton/sh_hiden_dome.lua")
if CLIENT then
    include("ark_doton/cl_hiden.lua")
    include("ark_doton/cl_hiden_dome.lua")
end

-- INTERRUPTEUR : COUPE par defaut. 1 = technique permise (serveur ; replique aux clients).
local cvHiden = CreateConVar("ark_doton_hiden", "0", { FCVAR_REPLICATED, FCVAR_NOTIFY },
    "Doton HIDEN (Prison de terre) : 1 = actif, 0 = coupe (defaut)", 0, 1)
-- V1 gardee : 1 = la MAIN (28/11) au lieu du DOME (V2). Coupee par defaut.
local cvMain = CreateConVar("ark_doton_hiden_main", "0", { FCVAR_REPLICATED }, "Doton HIDEN : 1 = ancienne version MAIN (V1), 0 = DOME (V2, defaut)", 0, 1)
-- Arkaia : charge par le socle (modes 1 et 2), le Hiden est permis sans la convar (E.HIDEN_ACTIF, pose par sh_ark_doton.lua) ;
-- la MAIN V1 n'est pas livree : elle tenait ses cibles en MOVETYPE_NONE hors d'ARK_CC. Seul le DOME part.
local function Actif() return E.HIDEN_ACTIF or cvHiden:GetBool() end
local function Main() return cvMain:GetBool() and not E.HIDEN_ACTIF end

local CODE = "hiden"
local H = E.HIDEN
local T = H.T

-- *** PROVISOIRE *** : zone de prise, degats (par niveau), chakra, recharge
H.ZONE = 215                                         -- rayon de prise autour du point vise (u)
H.DEG_TIC = { 50, 54, 58, 62, 66 }                   -- par tic de serrage (5 tics)
H.DEG_FIN = { 400, 430, 460, 490, 520 }              -- a l'effritement
-- total niveau 1 = 5 x 50 + 400 = 650 (S niveau 1 : 450)
-- DOME (V2) *** PROVISOIRE *** : 2 petits tics pendant le grondement, l'essentiel a l'explosion des pics ; hors du dome (jusqu'a 900 u) :
-- 40 % des degats de l'explosion, petit soulevement
local DM = H.DOME
-- DOME (V2, arene) *** PROVISOIRE *** : aucun degat avant l'explosion (les joueurs se battent dedans) ; explosion : degats lourds a tous les
-- joueurs DANS le dome (lanceur jamais touche), petit soulevement ; dehors jusqu'a 1 600 u : 40 %. Duree du dome ferme : ark_doton_hiden_duree.
H.DOME_DEG_EXPLO = { 700, 750, 800, 850, 900 }
H.DOME_SOUFFLE = 1600          -- minimum ; au lancement : max(1 600, 2,2 x rayon) (3 300 a 1 500)

ARK_DOTON_RANGS = ARK_DOTON_RANGS or {}
ARK_DOTON_RANGS[CODE] = {
    name = "Doton Hiden : Prison de terre", kit = "doton", rank = "HIDEN", prereq_grade = "jonin", max_level = 5, skill_point_cost = 1,
    category = "Doton", provisoire = true, hiden = true,
    puissance = { degats = H.DOME_DEG_EXPLO[1], zone = DM.R, souffle = H.DOME_SOUFFLE, duree = DM.T.ferme + 15 },
    -- Arkaia : degats = explosion du DOME (la technique livree), pas l'effritement de la MAIN V1
    levels = {
        [1] = { chakra_cost = 230, cooldown = 150, chakra = 230, recharge = 150, degats = H.DOME_DEG_EXPLO[1] },
        [2] = { chakra_cost = 238, cooldown = 145, chakra = 238, recharge = 145, degats = H.DOME_DEG_EXPLO[2] },
        [3] = { chakra_cost = 246, cooldown = 140, chakra = 246, recharge = 140, degats = H.DOME_DEG_EXPLO[3] },
        [4] = { chakra_cost = 254, cooldown = 135, chakra = 254, recharge = 135, degats = H.DOME_DEG_EXPLO[4] },
        [5] = { chakra_cost = 262, cooldown = 130, chakra = 262, recharge = 130, degats = H.DOME_DEG_EXPLO[5] },
    },
}

-- 7 signes (regle d'ark_mudras : Hiden = 7 signes ; la reference n'a pas de Doton_11) : PROVISOIRE
local SIGNES = { "serpent", "chien", "tigre", "rat", "cochon", "dragon", "lievre" }
-- anims de lancer (ark_mudras/sh_lancers.lua) : bras leves puis rabattus vers le sol (la main sort), puis paumes frappees au sol
-- au moment ou le poing se ferme. Haut du corps, jambes libres.
local PLAN = { avance = 0, segs = { { a = "d41nj2" }, { a = "uchihaflame", tau = T.ferme + 0.30 } } }
-- dome : bras leves puis rabattus vers le sol (les parois sortent), puis repousse tout bras ouverts a l'explosion
local PLAN_DOME = { avance = 0, segs = { { a = "d41nj2" }, { a = "uchihaflame", tau = DM.T.ferme } } }      -- paumes au sol au choc des 2 moities

local REL = "slayn/arkaia/arkaia_doton/"
local SONS = {
    tremble = REL .. "tombes/s_pl_se_crumble_rock_00.wav",
    sortie1 = REL .. "machoires/rockimpt_impact_earth_large_rock_stone_quake_crest_explosion_crunch_03_esm_emwi.wav",
    sortie2 = REL .. "machoires/firebrst_impact_fire_eruption_ground_earth_crumble_rocks_stones_05_esm_emwi.wav",
    sortie3 = REL .. "pilon/s_pl_se_break_rock_00.wav",
    ferme = REL .. "machoires/rockcrsh_magic_earth_large_whoosh__projectile_passby__large_rocks_01_asd.wav",
    claque1 = REL .. "pilon/s_pl_se_hit_ground_00.wav",
    claque2 = REL .. "tombes/s_pl_se_hit_ground_02.wav",
    frottement = REL .. "hiden/prison_frottement.wav",            -- La reference, Prison de roche (ROCKFric ... Rocks Moving), coupe
    tic = { REL .. "machoires/s_pl_se_crumble_rock_01.wav", REL .. "tombes/s_pl_se_crumble_rock_02.wav", REL .. "machoires/s_pl_se_break_rock_02.wav" },
    effondre1 = REL .. "hiden/prison_effondrement.wav",          -- La reference, Prison de roche (ROCKCrsh ... Large Collapse 02)
    effondre2 = REL .. "machoires/s_pl_se_rockfalldebris_00.wav",
    grave = REL .. "firmament/s4_impact_grave.wav",
}

local DEF = {
    nom = "Doton Hiden : Prison de terre",
    sans_arme = not Actif(),                -- arme absente du menu tant que l'interrupteur est coupe au chargement
    mudras = SIGNES,
    gel = false,             -- regle de Toshi : le lanceur garde vitesse, saut et direction
    au_sol = false,          -- sans entrave : lancable en l'air
    duree_max = 30,          -- main : ~5 s ; dome : le cast finit au lancement (l'arene vit dans l'entite ark_doton_dome)
    -- Arkaia : cfg.degats = explosion du dome par niveau (H.DOME_DEG_EXPLO), surchargee par l'arbre (panel) ; la MAIN V1 lit ses propres tables
    commun = { chakra = 230, recharge = 150, degats = H.DOME_DEG_EXPLO[1], zone = H.ZONE, echelle = 1 },      -- PROVISOIRE
    niveaux = {
        [1] = {}, [2] = { chakra = 238, recharge = 145, degats = H.DOME_DEG_EXPLO[2] }, [3] = { chakra = 246, recharge = 140, degats = H.DOME_DEG_EXPLO[3] },
        [4] = { chakra = 254, recharge = 135, degats = H.DOME_DEG_EXPLO[4] }, [5] = { chakra = 262, recharge = 130, degats = H.DOME_DEG_EXPLO[5] },
    },
}

if CLIENT then
    DEF.Lancer = function() end
    E.Definir(CODE, DEF)
    return
end

-- sons : chemins complets (precache ici, pas par E.Definir)
for _, s in pairs(SONS) do
    if istable(s) then for _, x in ipairs(s) do util.PrecacheSound(x) end else util.PrecacheSound(s) end
end
for i = 1, 5 do util.PrecacheModel("models/slayn/arkaia/arkaia_doton/roches/arkaia_doton_roche_" .. i .. ".mdl") end

-- ── interrupteur : technique refusee tant qu'il est coupe ───────────────────────────────────────────────────────────────────────────
if not E._LancerHiden then
    E._LancerHiden = E.Lancer
    E.Lancer = function(ply, code, ...)
        if string.lower(tostring(code or "")) == CODE and not Actif() then return false, "hiden coupe (ark_doton_hiden 0)" end
        return E._LancerHiden(ply, code, ...)
    end
end

-- ── signes : ark_mudras_local (haut du corps, jambes libres) + anims de lancer ; sinon les signes du kit ─────────────────────────────
if E.Mudras and not E._MudrasJouerHiden then
    E._MudrasJouerHiden = E.Mudras.Jouer
    E.Mudras.Jouer = function(ply, code, niveau, gratuit, signes)
        if code ~= CODE or not (ARK_MUDRAS_NV2 and ARK_MUDRAS_NV2.Faire) then return E._MudrasJouerHiden(ply, code, niveau, gratuit, signes) end
        return ARK_MUDRAS_NV2.Faire(ply, "doton", "HIDEN", function() return E.Lancer(ply, CODE, niveau, gratuit, true) end,
            { signes = SIGNES, lancer = Main() and PLAN or PLAN_DOME })
    end
end

-- chute depuis le poing : sans degats de chute
hook.Add("EntityTakeDamage", "ArkDotonHidenChute", function(e, dmg)
    if dmg:IsFallDamage() and (e.ArkDotonHidenChute or 0) > CurTime() then dmg:SetDamage(0) end
end)

local function Son(chemin, pos, vol, haut)
    SonNV2("doton/hiden", chemin, pos, 100, haut or 100, vol or 1)
    hook.Run("ArkErm_Son", game.GetWorld(), chemin, "jouer", 0)       -- journal des bancs (bande son du montage)
end

local PORTEE, PORTEE_MIN, PORTEE_VIDE = 1600, 280, 700
local function SolSous(pos)
    local tr = util.TraceLine({ start = pos + Vector(0, 0, 64), endpos = pos - Vector(0, 0, 900), mask = MASK_SOLID_BRUSHONLY })
    if tr.Hit and not tr.StartSolid then return tr.HitPos end
    return pos
end
-- point vise : la cible visee (ses pieds), sinon le decor, ramene entre 280 et 1 600 u devant le lanceur, au sol
local function PointVise(ply)
    local o, dir = ply:EyePos(), ply:GetAimVector()
    local tr = util.TraceLine({ start = o, endpos = o + dir * PORTEE, filter = ply, mask = MASK_SHOT })
    local plat = Angle(0, ply:EyeAngles().y, 0):Forward()
    local dist = PORTEE      -- 08/12 : regard dans le vide : au bout de la portee (avant : PORTEE_VIDE)
    if tr.Hit then
        local p = (IsValid(tr.Entity) and (tr.Entity:IsPlayer() or tr.Entity:IsNPC())) and tr.Entity:GetPos() or tr.HitPos
        dist = (p - ply:GetPos()):Dot(plat)
    end
    return SolSous(ply:GetPos() + plat * math.Clamp(dist, PORTEE_MIN, PORTEE))
end

local function Liberer(e)
    if not IsValid(e) or not e.ArkDotonHidenTenu then return end
    e.ArkDotonHidenTenu = nil
    if e:Alive() then e:SetMoveType(e.ArkDotonHidenMT or MOVETYPE_WALK) end
    e.ArkDotonHidenMT = nil
end

DEF.Nettoyer = function(c)
    local hd = c.hd
    if not hd then return end
    for e in pairs(hd.tenus) do
        if IsValid(e) then
            Liberer(e)
            if e.ArkDotonHidenCG then e:SetCollisionGroup(e.ArkDotonHidenCG) e.ArkDotonHidenCG = nil end
        end
    end
end

-- V1 : la MAIN (ark_doton_hiden_main 1)
local function LancerMain(c)
    local ply = c.ply
    local cible = PointVise(ply)
    local yaw = ply:EyeAngles().y - 70          -- doigts vers la droite du lanceur, 20 degres vers lui : poing vu de 3/4
    local a = Angle(0, yaw, 0)
    local X, Y = a:Forward(), -a:Right()
    -- origine de la main : la cible visee tombe au milieu de la zone tenue (x = 65 dans le repere de la main)
    local O = SolSous(cible - X * 65)
    local hd = { O = O, yaw = yaw, X = X, Y = Y, t0 = CurTime(), tenus = {} }
    c.hd = hd
    c:Fx("arkaia_doton_hiden_main", { pos = O, ang = Angle(0, yaw, 0), cp1 = 1, duree = 0, libre = true })
    local niv = c.niveau or 1
    local centre = O + X * 65

    -- sons et secousses (en jeu ; les films lisent la secousse client RT.Secousse)
    Son(SONS.tremble, centre, 0.8, 80)
    util.ScreenShake(centre, 3, 25, T.sort + 0.2, 2200)
    c:Apres(T.sort, function()
        Son(SONS.sortie1, centre, 1, 95)
        Son(SONS.sortie2, centre, 1, 85)
        Son(SONS.sortie3, centre, 0.9, 90)
        util.ScreenShake(centre, 9, 35, 0.9, 2800)
    end)
    c:Apres(T.ferme, function() Son(SONS.ferme, centre + Vector(0, 0, 250), 0.9, 90) end)
    c:Apres(T.ferme + 0.30, function()
        Son(SONS.claque1, centre, 1, 85)
        Son(SONS.claque2, centre, 1, 80)
        util.ScreenShake(centre, 12, 40, 0.6, 2600)
    end)
    c:Apres(T.serre, function() Son(SONS.frottement, centre + Vector(0, 0, 220), 0.9, 100) end)
    -- serrage : un tic de degats toutes les 0,5 s
    local i = 0
    for t = T.serre, T.ecrase - 0.1, H.TIC do
        i = i + 1
        local k = i
        c:Apres(t, function(cc)
            Son(SONS.tic[(k - 1) % #SONS.tic + 1], centre + Vector(0, 0, 240), 0.85, 88 + (k % 3) * 6)
            util.ScreenShake(centre, 4, 30, 0.25, 1800)
            for e in pairs(hd.tenus) do
                if IsValid(e) and e:Alive() then
                    cc:Toucher(e, { degats = H.DEG_TIC[niv] or H.DEG_TIC[1], cle = "hiden_tic" .. k })
                    E.Reaction(cc, e, "touche")
                end
            end
        end)
    end
    -- effritement : les cibles retombent (degats finaux, chute) ; fin du cast quand elles sont au sol
    c:Apres(T.ecrase, function(cc)
        Son(SONS.effondre1, centre, 1, 100)
        Son(SONS.effondre2, centre, 1, 90)
        Son(SONS.grave, centre, 0.7, 100)
        util.ScreenShake(centre, 14, 40, 1.4, 3200)
    end)
    c:Apres(T.ecrase + 0.12, function(cc)
        for e in pairs(hd.tenus) do
            if IsValid(e) then
                Liberer(e)
                e.ArkDotonHidenChute = CurTime() + 3
                if e:Alive() then
                    cc:Toucher(e, { degats = H.DEG_FIN[niv] or H.DEG_FIN[1], cle = "hiden_fin" })
                    E.Reaction(cc, e, "chute")
                end
            end
        end
    end)
    c:Apres(T.ecrase + 1.0, function(cc) cc:Fin("fin", true) end)

    -- prise et tenue des cibles (30 Hz) : elles montent avec la paume, glissent sous le toit des doigts, y restent jusqu'a l'effritement
    c:Repeter(1 / 30, function(cc)
        local t = CurTime() - hd.t0
        if t > T.ecrase + 0.1 then return end
        local h = H.Hauteur(t)
        if t >= T.sort + 0.1 and t <= T.leve + 0.25 then
            for _, e in ipairs(cc:Cibles(centre + Vector(0, 0, 40), H.ZONE)) do
                if e:IsPlayer() and e:Alive() and not hd.tenus[e] then
                    local d = e:GetPos() - O
                    local lx, ly = d:Dot(X), d:Dot(Y)
                    local tx, ty = H.Tenir(lx, ly)
                    hd.tenus[e] = { t = t, lx = lx, ly = ly, tx = tx, ty = ty, z0 = e:GetPos().z }
                    e.ArkDotonHidenTenu = true
                    e.ArkDotonHidenMT = (e:IsPlayer() and e:GetMoveType() == MOVETYPE_NONE) and MOVETYPE_WALK or e:GetMoveType()
                    e:SetMoveType(MOVETYPE_NONE)
                    e.ArkDotonHidenCG = e:GetCollisionGroup()
                    e:SetCollisionGroup(COLLISION_GROUP_WEAPON)       -- plusieurs cibles dans la meme main : pas de collision entre elles
                    e.ArkDotonHidenChute = CurTime() + T.ecrase + 3
                    e[E.PREFIXE .. "_Recul"] = nil
                    E.Reaction(cc, e, "touche")
                end
            end
        end
        for e, q in pairs(hd.tenus) do
            if IsValid(e) and e:Alive() and e.ArkDotonHidenTenu then
                local k = H.Lisse(q.t, q.t + 0.55, t)
                local lx, ly = q.lx + (q.tx - q.lx) * k, q.ly + (q.ty - q.ly) * k
                local p = O + X * lx + Y * ly
                p.z = math.max(q.z0, O.z + h + 2)
                e:SetPos(p)
                e:SetVelocity(-e:GetVelocity())
            end
        end
    end)
    c:Journal("main de la terre : origine %s, lacet %.1f", tostring(O), yaw)
end

-- V2 : le DOME en 2 moities (defaut) = ARENE ; le cast finit tout de suite (lanceur libre), l'entite ark_doton_dome porte la suite
local SONS_DOME = {
    whoosh = REL .. "machoires/rockcrsh_magic_earth_large_whoosh__projectile_passby__large_rocks_01_asd.wav",
    explo1 = REL .. "firmament/s4_impact_grave.wav",
    explo2 = REL .. "machoires/firebrst_impact_fire_eruption_ground_earth_crumble_rocks_stones_05_esm_emwi.wav",
    explo3 = REL .. "machoires/rockimpt_impact_earth_large_rock_stone_quake_crest_explosion_crunch_03_esm_emwi.wav",
}
for _, s in pairs(SONS_DOME) do util.PrecacheSound(s) end
local PORTEE_DOME = 2400

local function LancerDome(c)
    local ply = c.ply
    local DT = DM.T
    -- taille (ark_doton_hiden_rayon, PROVISOIRE) : relue a chaque lancement ; portee et souffle suivent le rayon
    local RD = DM.Appliquer()
    local portee = math.max(PORTEE_DOME, 2 * RD + 400)
    local souffle = math.max(H.DOME_SOUFFLE, 2.2 * RD)
    -- point vise (jusqu'a 2 400 u) ; le lanceur peut etre dedans ou dehors, il n'est jamais retenu
    local o, dir = ply:EyePos(), ply:GetAimVector()
    local tr = util.TraceLine({ start = o, endpos = o + dir * portee, filter = ply, mask = MASK_SHOT })
    local plat = Angle(0, ply:EyeAngles().y, 0):Forward()
    local dist = portee      -- 08/12 : rien de vise : au bout de la portee, lanceur toujours dehors (avant : math.max(900, RD + 500), 29/11)
    if tr.Hit then
        local p = (IsValid(tr.Entity) and (tr.Entity:IsPlayer() or tr.Entity:IsNPC())) and tr.Entity:GetPos() or tr.HitPos
        dist = (p - ply:GetPos()):Dot(plat)
    end
    local C = SolSous(ply:GetPos() + plat * math.Clamp(dist, 0, portee))
    local yaw = ply:EyeAngles().y
    local duree = DM.Duree()
    local te = DT.ferme + duree
    local niv = c.niveau or 1
    local haut = C + Vector(0, 0, 400)
    -- rendu (client) : cp1 = duree du dome ferme
    c:Fx("arkaia_doton_hiden_dome", { pos = C, ang = Angle(0, yaw, 0), cp1 = duree, duree = 0, libre = true })
    local dome = ents.Create("ark_doton_dome")
    if not IsValid(dome) then c:Fin("erreur") return end
    dome:SetPos(C)
    dome:SetAngles(Angle(0, yaw, 0))
    dome:Spawn()
    local S = {}
    local function A(t, fn) S[#S + 1] = { t, fn } end
    A(0, function() Son(SONS.tremble, C, 0.8, 80) util.ScreenShake(C, 3, 25, DT.monte + 0.2, 3000) end)
    A(DT.monte, function()
        Son(SONS.sortie1, C, 1, 90)
        Son(SONS.sortie2, C, 0.9, 95)
        Son(SONS.sortie3, C, 0.9, 85)
        util.ScreenShake(C, 8, 35, 0.9, 3500)
    end)
    -- V6 : les 2 moities tournent autour de leur charniere (frottement de pierre), puis se referment vite (souffle)
    A(DT.ouvert, function() Son(SONS.frottement, haut, 0.8, 90) end)
    A(DT.ferme0, function() Son(SONS_DOME.whoosh, haut, 1, 75) end)
    A(DT.ferme, function()
        Son(SONS.claque1, haut, 1, 80)
        Son(SONS.claque2, haut, 1, 75)
        Son(SONS.effondre1, haut, 0.9, 100)
        util.ScreenShake(C, 14, 40, 0.7, 3500)
    end)
    -- grondement de plus en plus fort jusqu'a l'explosion ; 29/11 (15 s) : tout suit la FRACTION de la duree ecoulee (fr 0 -> 1), pour que
    -- ca monte progressivement quelle que soit la duree, et un crescendo dans la derniere seconde et demie annonce l'explosion
    local t = DT.ferme + 0.2
    while t < te - 0.4 do
        local fr = (t - DT.ferme) / duree
        A(t, function()
            Son(SONS.frottement, haut, 0.6 + 0.4 * fr, 100 - 18 * fr)
        end)
        t = t + 2.6 - 1.2 * fr
    end
    t = DT.ferme + 1.0
    local j = 0
    while t < te - 0.2 do
        local jj, fr = j, (t - DT.ferme) / duree
        A(t, function() Son(SONS.tic[jj % #SONS.tic + 1], haut, 0.7 + 0.3 * fr, 95 - (jj % 3) * 6) util.ScreenShake(C, 2 + 5 * fr * fr, 25, 0.3, 2500) end)
        j = j + 1
        t = t + math.max(1.4 - 1.1 * fr, 0.3)
    end
    A(te - 1.5, function()
        Son(SONS.effondre1, haut, 0.7, 92)
        util.ScreenShake(C, 7, 30, 1.5, 3500)
    end)
    -- position du lanceur juste avant l'explosion (les pics ne jaillissent pas sous lui)
    A(te - 0.12, function()
        if IsValid(ply) then E.FxLibre("arkaia_doton_hiden_dome_lanceur", ply:GetPos(), angle_zero, 0, 1) end
    end)
    A(te, function()
        E.FxLibre("arkaia_doton_hiden_dome_explo", C, angle_zero, 0, 1)
        Son(SONS_DOME.explo1, C, 1, 100)
        Son(SONS_DOME.explo2, C, 1, 80)
        Son(SONS_DOME.explo3, C, 1, 90)
        util.ScreenShake(C, 16, 45, 2.4, 6000)
    end)
    A(te + 0.9, function() Son(SONS.effondre2, C, 1, 85) end)
    A(te + 1.5, function() Son(SONS.tic[2], C, 1, 80) end)
    -- Arkaia : degats du niveau lus dans cfg (valeurs de l'arbre et du panel par le raccord), 40 % dehors comme le kit
    local deg = tonumber(c.cfg and c.cfg.degats) or H.DOME_DEG_EXPLO[niv] or H.DOME_DEG_EXPLO[1]
    dome:Demarrer({ c = c, lanceur = ply, duree = duree, degats = deg,
                    degats_dehors = math.floor(deg * 0.4), souffle = souffle, sons = S })
    c:Journal("prison de terre (dome, arene) : centre %s, duree %.1f s", tostring(C), duree)
    -- regle de Toshi : le lanceur n'est jamais retenu ; le cast finit des le lancement (il peut relancer ses autres techniques)
    c:Fin("fin", true)
end
DEF.Lancer = function(c)
    if Main() then return LancerMain(c) end
    return LancerDome(c)
end

E.Definir(CODE, DEF)

-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_doton/techniques/firmament.lua
-- Doton : Tombeau du firmament - kit Doton, rang S, PROTOTYPE LOCAL (rien n'est pousse). Audit de provenance : D:\ss_doton\_travail\AUDIT_COPIE_S.md.
-- Copie de Planetary Devastation, Shinobi Striker (Pain) : arbitrage de Core : « je veux vraiment une copie » prime sur le texte de l'Atlas (piliers et voute), aucune donnee de jeu pour ceux-ci.
-- Particules P_EFF_PlanetaryDevastation_Start, _Muzzle, _Loop, _End portees 1:1 en PCF ; distorsion et texte kanji non repris. Roches : texture du rang D (regle de l'user). Signes : Doton_09.
-- Instants : mesures sur le clip doton-astre.mp4 ; le BP ne donne que DrawDuration 1,675 s et FallingDuartion 3 s, son bytecode n'est pas lisible. Aspiration reelle depuis le 07/11 (demande de l'user : « elle aspire pas ») : DrawDuration 1,675 s, DrawPower 1 700, FallingDrawPower 5 000 du BP, x 0,453 u/cm, PROVISOIRES ; roches et poussiere arrachees du sol : assets de la reference, Doton_07.
-- Ecart Lua signale : secousse par util.ScreenShake, point porteur du noyau par entite invisible.
-- *** PROVISOIRE *** : degats, zone (grille S), chakra, recharge, niveaux, portee, duree au sol de la victime. Sans recul.

local E = ARK_DOTON
local function SonNV2(id, c, p, n, h, v) local N = ARK_NV2 if N and N.SonPos then return N.SonPos(id, c, p, n, h, v) end sound.Play(c, p, n, h, v) end      -- 06/12 (Slayn : sons adaptes a la taille) : portee du rang, source ramenee dans le monde (ark_nv2/sh_portee_sons.lua)
local PCF = "arkaia_doton_firmament_fx"
-- depuis le depart du cast ; clip mesure image par image par le relecteur, bulle a 0,05 s : son de charge 1,15 ; flash et son d'apparition 2,24 ; blocs 2,62 ; noyau entier 3,96 ; contact 5,16 ; son d'impact 5,34 ; jaillissement 5,39
-- QA v16 : la boule s'ecrase : dome pose a 20 u au-dessus du sol a T_FOND, puis s'enfonce sous les blocs ; T_ECRASE : bas de la boule au sol ; T_EJECT : cibles dehors, une fois les blocs sortis
local T_START, T_CHARGE, T_MUZZLE, T_LOOP, T_CHUTE, T_IMPACT, T_FOND, T_RETIRE, HAUTEUR, ENFONCE, ENFONCE2 = 0.05, 1.15, 2.24, 4.1, 4.34, 5.34, 5.39, 5.69, 520, -20, 300
local T_ECRASE, T_EJECT = 5.16, 5.43      -- v28 : ecrasement au contact du clip (5,16 s), bas de la boule au sol
local R_BAS = 157      -- v28 : rayon du noyau sous son centre, 26,2 x echelle 6
-- v30, user 03 h 35 : « comme une meteorite : la vitesse et ca prend feu » : remontee puis plongee acceleree ; ECART assume par l'user (absent du jeu)
local T_MONTE, T_SOMMET, T_PLONGE, SOMMET = 4.1, 4.5, 4.56, 1100
local PORTEE, PORTEE_MIN, PORTEE_VIDE = 2000, 300, 700
local REL = "slayn/arkaia/arkaia_doton/firmament/"
local S_CHARGE, S_APPER, S_EXP = "play_ninjutsu_planetarydevastation_charge.wav", "play_ninjutsu_planetarydevastation_apper.wav", "play_ninjutsu_planetarydevastation_exp.wav"
local SEQ_SIGNES = { serpent = "arkaia_doton_firmament_s_serpent", rat = "arkaia_doton_firmament_s_rat", dragon = "arkaia_doton_firmament_s_dragon", coq = "arkaia_doton_firmament_s_coq", chevre = "arkaia_doton_firmament_s_chevre", singe = "arkaia_doton_firmament_s_singe" }

-- Phase des signes propre au rang S, meme recette que les rangs B et A
if SERVER and not E._MudrasJouerS then
    E._MudrasJouerS = E.Mudras.Jouer
    local CLE = E.PREFIXE .. "_Mudra"
    local function Bloque(ply)
        if not ply:Alive() or ply:GetNWBool("Ark_KO", false) then return true end
        if ARK_CC and ARK_CC.IsBlocked and ARK_CC.IsBlocked(ply, "jutsu") then return true end
        return ply:InVehicle() or ply:GetMoveType() == MOVETYPE_NOCLIP
    end
    E.Mudras.Jouer = function(ply, code, niveau, gratuit, signes)
        if code ~= "firmament" then return E._MudrasJouerS(ply, code, niveau, gratuit, signes) end
        -- 06/12 soir : sans corps proxy, ses poses de signes (*_s_<signe>) ne se voient plus : mudras V1 du kit (sv_mudras.lua)
        if ARK_MUDRAS_NV2 and ARK_MUDRAS_NV2.ProxyActifs and not ARK_MUDRAS_NV2.ProxyActifs() then return E._MudrasJouerS(ply, code, niveau, gratuit, signes) end
        local M = E.Mudras
        local st = {}
        ply[CLE] = st
        local function Valide()
            if not IsValid(ply) or ply[CLE] ~= st then return false end
            if Bloque(ply) then M.Annuler(ply) return false end
            return true
        end
        for i, signe in ipairs(signes) do
            timer.Simple(i * M.PAS, function()
                if not Valide() then return end
                st.seq = SEQ_SIGNES[signe]
                E.EtatAnim(ply, { seq = st.seq, t0 = CurTime(), vitesse = 1, boucle = true, fin = M.FONDU * 1.6, fout = M.SORTIE, haut = false })   -- QA s4 : corps qui saute d'un signe a l'autre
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
            local ok = E.Lancer(ply, code, niveau, gratuit, true)    -- le geste enchaine sur la pose du dernier signe
            if not ok then E.EtatAnim(ply, nil, M.SORTIE) end
        end)
        return true
    end
end

local FX = { meteore = PCF .. "_meteore", meteore_sol = PCF .. "_meteore_sol", explosion = PCF .. "_explo", start = PCF .. "_start", muzzle = PCF .. "_muzzle", loop = PCF .. "_loop", fin = PCF .. "_end", flash = PCF .. "_flash", aspi = PCF .. "_aspi", zk_hit = PCF .. "_zk_hit", pre = PCF .. "_pre", ecrase = PCF .. "_ecrase", entree = PCF .. "_aspi_entree" }
-- 27/11 RETOUCHES DISCRETES (ark_doton/cl_retouches.lua, interrupteur ark_doton_retouches, defini dans garde.lua ; 0 = v31 exacte) :
-- sous-systemes de pre, zk_hit et explo lances seuls SANS les roches eclairees (noires une fois posees dans les bancs actuels),
-- remplacees en Lua par des roches du D eclairees comme le D ; impact au sol plus fort, poussiere basse dense. Feu et trainee inchanges.
local function RTA() return E.RT_Actif and E.RT_Actif() or false end
local function N_(l) local t = {} for _, n in ipairs(l) do t[#t + 1] = PCF .. "_" .. n end return t end
local RT_PRE = N_({ "pre_poussiere" })
local RT_ZK = N_({ "zk_hit__pp_onde0", "zk_hit__pp_onde1", "zk_hit__pp_onde2", "zk_hit__pp_onde_plat0", "zk_hit__pp_onde_plat1", "zk_hit__pp_onde_plat2",
                   "zk_hit__pp_cratere", "zk_hit__pp_fissure", "zk_hit__air_rasant", "zk_hit__air_lames", "end_tas" })
local RT_EXPLO = N_({ "explo__kd_omnidirectionalburst", "explo__decal000", "explo__decal000_1", "explo__ob012", "explo__ob001", "explo__ob002_a0",
                      "explo__ob002_a1", "explo__ob002_a2", "explo__ob002_a3", "explo__ob010", "explo__ob015", "explo__ob018", "explo__ob014",
                      "explo__test000", "explo__test000_loin", "explo__ob003", "explo__ob004", "explo__ob006", "explo__ob005",
                      "explo_colonne_feu", "explo_colonne_fumee" })
local function FxListe(cc, l, o)
    local ids = {}
    for _, n in ipairs(l) do ids[#ids + 1] = cc:Fx(n, { pos = o.pos, ang = o.ang, ent = o.ent, cp1 = o.cp1 or 1, duree = o.duree, libre = not o.ent }) end
    return ids
end
-- 27/11 S V2 (Toshi) : voir l'en-tete de la V2 plus bas ; ark_doton_firmament_v2 0 = v31 (+ retouches)
local CV_V2 = CreateConVar("ark_doton_firmament_v2", "1", { FCVAR_REPLICATED }, "Doton S : V2 geante sans feu (1) ou v31 meteorite (0)")
local V2 = { k = 3.5, haut = 1800, zone = 1200, v_attire = 1500 }      -- film 1 : boule et explosion encore trop petites dans le plan large
E.S2_HAUT = V2.haut
-- 27/11 S V3 (Toshi : formation lente, vrai ecrasement) ; ark_doton_firmament_v3 0 = V2
local CV_V3 = CreateConVar("ark_doton_firmament_v3", "1", { FCVAR_REPLICATED }, "Doton S : V3 formation lente + vrai ecrasement (1) ou V2 (0)")
local V3 = { d = 2.4, attrape = 3.9, v_attire = 800, form = 4.0 }
-- 27/11 S V4 (Toshi : ecrasement sans puissance) : chute rapide, eclatement, onde de choc ; ark_doton_firmament_v4 0 = V3
local CV_V4 = CreateConVar("ark_doton_firmament_v4", "1", { FCVAR_REPLICATED }, "Doton S : V4 impact puissant (1) ou V3 (0)")
local function JouerSonC(chemin, pos, vol, haut)
    SonNV2("doton/firmament", chemin, pos, 100, haut or 100, vol or 1)
    hook.Run(E.PREFIXE .. "_Son", game.GetWorld(), chemin, "jouer")
end
E.S3 = V3
local V2_LOOP = N_({ "loop_stonecore_01", "loop_stonecore_012" })                         -- sans loop_embers (braises)
local V2_ZK = N_({ "zk_hit__air_rasant", "zk_hit__air_lames", "end_tas" })   -- film 2 : sans les ondes Refract ; film 3 : sans pp_cratere / pp_fissure (fissures dans le ciel en contre-plongee) : fissures au sol en Lua
local V2_FIN = N_({ "end_stone_01", "end_stone_012", "end_splash_sand", "end_smoke_far", "end_aroundsmoke" })   -- sans end_glow (lueur orange)
local DANS_NOYAU = 36      -- les pieds a 36 u sous le centre : le corps au centre
local T_ATTRAPE, V_ATTIRE, V_CHUTE, SOUS_NOYAU = 1.675, 770, 2265, 300       -- BP, PROVISOIRE ; QA 07/11 : a 170 u le corps entrait dans le noyau (rayon ~195 u, mesure aux pieds)
local T_FLASH = 2.48       -- clip 2,57 s

ARK_DOTON_RANGS = ARK_DOTON_RANGS or {}
ARK_DOTON_RANGS["firmament"] = {
    name = "Doton : Tombeau du firmament", kit = "doton", rank = "S", prereq_grade = "jonin", max_level = 5, skill_point_cost = 1, category = "Doton",
    provisoire = true,                                   -- PROVISOIRE : grille S des autres kits
    puissance = { degats = 450, zone = 600, duree = 5.0 },
    levels = {
        [1] = { chakra_cost = 160, cooldown = 120, chakra = 160, recharge = 120, degats = 450 },
        [2] = { chakra_cost = 167, cooldown = 115, chakra = 167, recharge = 115, degats = 480 },
        [3] = { chakra_cost = 175, cooldown = 110, chakra = 175, recharge = 110, degats = 510 },
        [4] = { chakra_cost = 182, cooldown = 105, chakra = 182, recharge = 105, degats = 540 },
        [5] = { chakra_cost = 190, cooldown = 100, chakra = 190, recharge = 100, degats = 570 },
    },
}

-- QA v9 : 10 PV de plus a chaque cast, la descente tiree compte comme une chute. Aucun retour : les hooks suivants tournent
if SERVER then
    hook.Add("EntityTakeDamage", "ArkDotonFirmamentChute", function(e, dmg)
        if dmg:IsFallDamage() and e.ArkDotonFirmChute and CurTime() < e.ArkDotonFirmChute then dmg:SetDamage(0) end
    end)
end

local function SolSous(pos)
    local tr = util.TraceLine({ start = pos + Vector(0, 0, 48), endpos = pos - Vector(0, 0, 600), mask = MASK_SOLID_BRUSHONLY })
    if tr.Hit and not tr.StartSolid then return tr.HitPos end
    return pos
end

local function PointVise(ply)
    local o, dir = ply:EyePos(), ply:GetAimVector()
    local tr = util.TraceLine({ start = o, endpos = o + dir * PORTEE, filter = ply, mask = MASK_SHOT })
    local plat = Angle(0, ply:EyeAngles().y, 0):Forward()
    local dist = tr.Hit and (tr.HitPos - ply:GetPos()):Dot(plat) or PORTEE      -- 08/12 : regard dans le vide : au bout de la portee (avant : PORTEE_VIDE)
    return SolSous(ply:GetPos() + plat * math.Clamp(dist, PORTEE_MIN, PORTEE))
end

-- cible tenue dans le noyau : rendue au mouvement ; pos : ou la poser (sinon sous le sol)
local function Liberer(e, pos)
    if not e.ArkDotonFirmTenu then return end
    e.ArkDotonFirmTenu = nil
    e:SetNoDraw(false)      -- v29 : cache dans la boule jusqu'ici
    if e:Alive() then
        e:SetMoveType(e.ArkDotonFirmMT or MOVETYPE_WALK)
        if pos then e:SetPos(pos) end
    end
    e.ArkDotonFirmMT = nil
end

-- Arkaia : une cible tenue (invisible, MOVETYPE_NONE, sans collision entre joueurs) est rendue a sa mort, a sa deconnexion, a sa
-- reapparition et a l'unstuck, et le cast cesse de la tirer : jamais laissee cachee ni figee, jamais ramenee dans la boule.
local function Rendre(e)
    if not IsValid(e) then return end
    local c = e.ArkDotonFirmCtx
    e.ArkDotonFirmCtx, e.ArkDotonFirmFin = nil, nil
    if c and c.aspires then c.aspires[e] = nil end
    if e.ArkDotonFirmTenu then
        e.ArkDotonFirmTenu = nil
        e:SetNoDraw(false)
        if e:Alive() then e:SetMoveType(e.ArkDotonFirmMT or MOVETYPE_WALK) end
        e.ArkDotonFirmMT = nil
    end
    if e.ArkDotonFirmCG then e:SetCollisionGroup(e.ArkDotonFirmCG) e.ArkDotonFirmCG = nil end
end
if SERVER then
    hook.Add("PlayerDeath", "ArkDotonFirmamentRendreMort", Rendre)
    hook.Add("PlayerSilentDeath", "ArkDotonFirmamentRendreMortS", Rendre)
    hook.Add("PlayerSpawn", "ArkDotonFirmamentRendreSpawn", Rendre)
    hook.Add("PlayerDisconnected", "ArkDotonFirmamentRendreDeco", Rendre)
    hook.Add("ARK_PlayerUnstuck", "ArkDotonFirmamentRendreUnstuck", Rendre)
end

local function JouerSon(nom, pos, vol)
    local chemin = REL .. nom
    SonNV2("doton/firmament", chemin, pos, 90, 100, vol or 1)
    hook.Run(E.PREFIXE .. "_Son", game.GetWorld(), chemin, "jouer")
end

E.Definir("firmament", {
    nom = "Doton : Tombeau du firmament",
    pcf = PCF,
    systemes = (function()
        local t = { FX.meteore, FX.meteore_sol, FX.explosion, FX.start, FX.muzzle, FX.loop, FX.fin, FX.flash, FX.aspi, FX.zk_hit, FX.pre, FX.ecrase, FX.entree }
        for _, l in ipairs({ RT_PRE, RT_ZK, RT_EXPLO, V2_ZK, V2_FIN, V2_LOOP }) do for _, n in ipairs(l) do t[#t + 1] = n end end
        return t
    end)(),
    sons = { S_CHARGE, S_APPER, S_EXP, "s4_impact_grave.wav" },
    modeles = { "models/ark_nt/ark_nt_mudras.mdl", "models/slayn/arkaia/arkaia_doton/anims/arkaia_doton_firmament.mdl" },
    mudras = { "serpent", "rat", "dragon", "coq", "chevre", "singe" },   -- SetMudras du Doton_09 de la reference
    gel = false,
    au_sol = true,
    duree_max = 14,      -- 27/11 S V3 : formation de 4 s
    commun = { chakra = 160, recharge = 120, degats = 450, zone = 600, echelle = 1 },    -- PROVISOIRE
    niveaux = {                                          -- PROVISOIRE : grille S des autres kits
        [1] = { degats = 450 }, [2] = { degats = 480, chakra = 167, recharge = 115 }, [3] = { degats = 510, chakra = 175, recharge = 110 },
        [4] = { degats = 540, chakra = 182, recharge = 105 }, [5] = { degats = 570, chakra = 190, recharge = 100 },
    },

    -- cast coupe : les joueurs retrouvent leurs collisions
    Nettoyer = function(c)
        for e in pairs(c.aspires_tous or {}) do
            if IsValid(e) then
                Liberer(e, c.centre and (c.centre + Vector(0, 0, 4)))      -- cast coupe : jamais laisse sous le sol
                if e.ArkDotonFirmCG then e:SetCollisionGroup(e.ArkDotonFirmCG) e.ArkDotonFirmCG = nil end
                if e.ArkDotonFirmCtx == c then e.ArkDotonFirmCtx, e.ArkDotonFirmFin = nil, nil end      -- Arkaia
            end
        end
    end,

    Lancer = function(c)
        local ply = c.ply
        c:Geler(true)
        c:Anim("arkaia_doton_firmament_jet", false, 1, { fin = 0.02, fout = 0.25, sans_sons = true })
        -- QA 07/11 : point vise sur la cible : aucun tirage de cote a l'ecran : le noyau nait 220 u avant le point vise ; PROVISOIRE, decision de la session de construction
        local centre = PointVise(ply)
        local _d = centre - ply:GetPos()
        _d.z = 0
        if _d:Length() > 320 then centre = SolSous and SolSous(centre - _d:GetNormalized() * 220) or (centre - _d:GetNormalized() * 220) end
        local v2 = CV_V2:GetBool()
        c.v2 = v2
        local K2 = v2 and V2.k or 1
        local ZONE = v2 and (c.cfg.zone_v2 or V2.zone) or c.cfg.zone      -- Arkaia : zone_v2 = rayon de l'arbre (raccord), sinon celle du kit
        local haut = centre + Vector(0, 0, v2 and V2.haut or HAUTEUR)
        c.centre = centre
        -- 27/11 S V3 : tout ce qui suit la formation est decale de V3.d (formation lente) ; memes noms, ombrent les constantes du fichier
        local v3 = v2 and CV_V3:GetBool()
        c.v3 = v3
        local v4 = v3 and CV_V4:GetBool()
        c.v4 = v4
        local D3 = v3 and V3.d or 0
        local T_LOOP, T_CHUTE, T_IMPACT, T_FOND, T_RETIRE, T_ECRASE, T_EJECT, T_PLONGE = T_LOOP + D3, T_CHUTE + D3, T_IMPACT + D3, T_FOND + D3, T_RETIRE + D3, T_ECRASE + D3, T_EJECT + D3, T_PLONGE + D3 + (v4 and 0.15 or 0)
        local T_ATTRAPE = v3 and V3.attrape or T_ATTRAPE
        local V2A = v3 and V3.v_attire or V2.v_attire
        c:Apres(T_CHARGE, function(cc)
            JouerSon(S_CHARGE, ply:GetPos(), 1)
            if v2 then      -- V2 : le sol tremble sur toute la zone, roches et mottes arrachees qui montent vers la boule
                FxListe(cc, RT_PRE, { pos = centre, ang = angle_zero, duree = 1.9 })
                cc:Fx("arkaia_doton_rt_pre_s2", { pos = centre, ang = angle_zero, cp1 = 1, duree = 2.0, libre = true })
            elseif RTA() then
                FxListe(cc, RT_PRE, { pos = centre, ang = angle_zero, duree = 1.9 })
                cc:Fx("arkaia_doton_rt_pre_s", { pos = centre, ang = angle_zero, cp1 = 1, duree = 2.0, libre = true })
            else
            cc:Fx(FX.pre, { pos = centre, ang = angle_zero, cp1 = 1, duree = 1.9, libre = true })      -- QA v9 : temps mort : le sol tremble ; ajout, session de construction, PROVISOIRE
            end
        end)
        c:Apres(T_START, function(cc)
            -- 27/11 S V4 (Toshi : « retire le truc blanc quand tu fais une tech ») : plus de bulle blanche (PCF _start) devant les mains au lancement
            if not v4 then
                cc:Fx(FX.start, { pos = ply:GetPos() + Vector(0, 0, 45), ang = angle_zero, cp1 = 1, duree = 0.6, libre = true })
            end
        end)
        c:Apres(T_MUZZLE, function(cc)
            JouerSon(S_APPER, haut, 0.7)      -- QA s5 : crete avant le contact, l'impact ne depassait pas
            util.ScreenShake(ply:GetPos(), 3, 25, 0.5, 1500)
            local noyau = ents.Create("ark_doton_astre")
            if not IsValid(noyau) then return end
            noyau:SetPos(haut)
            -- le noyau continue de s'enfoncer apres le contact, jusqu'a la moitie : le dome du clip, 5,24 a 5,50 s ; QA s5 : parti en une image : il finit de s'enfoncer sous le sol, clip 5,72 s
            noyau.Depart, noyau.Arrivee, noyau.T0, noyau.Duree = centre + Vector(0, 0, SOMMET), centre + Vector(0, 0, R_BAS * K2), CurTime() + T_PLONGE - T_MUZZLE, T_ECRASE - T_PLONGE      -- v30 : plongee depuis le sommet jusqu'au contact du bas de la boule
            noyau.Haut, noyau.TM, noyau.DureeM = haut, CurTime() + T_MONTE - T_MUZZLE, T_SOMMET - T_MONTE      -- v30 : remontee avant la plongee
            noyau.Sol, noyau.RBas = centre, R_BAS * K2
            noyau.Echelle = K2
            noyau.Puiss = v4 and 4 or nil      -- V4 : chute 0,45 s, acceleration x^4 (violente a la fin)
            if v2 then      -- V2 : aucune montee, la chute part du point ou la boule s'est formee
                noyau.Depart = haut
                noyau.TM, noyau.DureeM = nil, nil
                noyau.Puis = centre - Vector(0, 0, (ENFONCE + ENFONCE2) * K2)
                if not v3 then cc:Fx("arkaia_doton_rt_aspire_s2", { pos = centre, ang = angle_zero, cp1 = K2, duree = 4.0, libre = true }) end      -- roches arrachees du sol qui montent
            end
            noyau.Puis, noyau.DureePuis = centre - Vector(0, 0, ENFONCE + ENFONCE2), T_RETIRE - T_FOND
            noyau.SansMaillage = v3 or nil      -- V3 : l'ecrasement est dessine en Lua (masse qui reste dans le cratere)
            noyau:Spawn()
            cc:Posseder(noyau)
            cc.noyau = noyau
            if v3 then      -- V3 : rien dans le ciel : boule et roches qui montent du sol, formation lente (Lua)
                cc:Fx("arkaia_doton_rt_boule_s3", { pos = centre, ent = noyau, cp1 = K2, duree = 8.0, libre = true })
                cc:Fx("arkaia_doton_rt_aspire_s3", { pos = centre, ent = noyau, cp1 = K2, duree = 8.0, libre = true })
            else
            cc.fx_muzzle = cc:Fx(FX.muzzle, { ent = noyau, cp1 = K2 })
            -- film 2 : CP1 ne grossit pas les particules emises a la creation : boule geante dessinee en Lua (meme maillage que l'ecrasement)
            if v2 then cc:Fx("arkaia_doton_rt_boule_s2", { ent = noyau, cp1 = K2, duree = 4.0, libre = true }) end
            end
        end)
        -- aspiration : attrape les cibles de la zone pendant DrawDuration, les tient sous le noyau, descend avec lui
        c:Apres(T_MUZZLE, function(cc) cc.aspires = {} end)
        -- QA v9 : roches attirees vers un point vide quand le noyau descend : CP0 suit le noyau
        c:Apres(T_MUZZLE + 0.02, function(cc)
            if cc.v3 then return end      -- V3 : rien dans le ciel (roches aspirees en Lua depuis le sol)
            if IsValid(cc.noyau) then
                cc.fx_aspi = cc:Fx(FX.aspi, { ent = cc.noyau, cp1 = 1 })
            else
                cc:Fx(FX.aspi, { pos = haut, ang = angle_zero, cp1 = 1, duree = 3.2, libre = true })
            end
        end)
        for t = T_MUZZLE, T_EJECT, 1 / 30 do
            c:Apres(t, function(cc)
                if not cc.aspires then return end
                local P_ = E.PREFIXE
                if t <= T_MUZZLE + T_ATTRAPE then
                    for _, e in ipairs(cc:Cibles(centre + Vector(0, 0, 40), ZONE)) do
                        -- Arkaia : l'aspiration (tiree, puis tenue invisible et figee dans la boule jusqu'a l'ejection) est un controle ARK_CC
                        -- (E.Controle, rempli par le raccord) : refuse (immunite, mode staff...) = ni tiree ni cachee ; accorde = tenue la duree
                        -- accordee (tenacite), puis rendue.
                        local accordee
                        if not cc.aspires[e] and not (cc.refuses and cc.refuses[e]) and e:IsPlayer() and e:Alive() then
                            local voulue = T_EJECT - t + 0.1
                            accordee = voulue
                            if E.Controle then accordee = E.Controle(e, "stuck", voulue, cc.ply) end
                            if not accordee then
                                cc.refuses = cc.refuses or {}
                                cc.refuses[e] = true
                            end
                        end
                        if accordee then
                            e.ArkDotonFirmCtx, e.ArkDotonFirmFin = cc, CurTime() + accordee
                            cc.aspires[e] = true
                            cc.aspires_tous = cc.aspires_tous or {}
                            cc.aspires_tous[e] = true
                            E.Reaction(cc, e, "chute")
                            local ea = e[P_ .. "_Etat"]
                            if ea and ea.anim then
                                local seq = ea.anim.seq
                                e[P_ .. "_ReacJeton"] = (e[P_ .. "_ReacJeton"] or 0) + 1      -- annule la releve prevue par E.Reaction
                                e[P_ .. "_ReacFin"] = CurTime() + T_IMPACT - t + 0.5
                                -- QA v9 : statue raide 1,41 s : la chute avance lentement, le corps part en arriere pendant toute l'aspiration ; PROVISOIRE
                                E.EtatAnim(e, { seq = seq, t0 = CurTime() - 0.05 / 0.12, vitesse = 0.12, boucle = false, fin = 0.15, fout = 0, haut = false })
                            end
                            e[P_ .. "_Immo"] = nil
                            e.ArkDotonFirmChute = CurTime() + T_IMPACT - t + 1.5
                            -- demande de l'user : tout le monde dans la boule, au meme point : plus de collision entre joueurs tant qu'ils y sont
                            e.ArkDotonFirmCG = e:GetCollisionGroup()
                            e:SetCollisionGroup(COLLISION_GROUP_WEAPON)
                        end
                    end
                end
                local noyau = IsValid(cc.noyau) and cc.noyau:GetPos() or haut
                local but = noyau - Vector(0, 0, DANS_NOYAU)      -- demande de l'user : DANS la boule, tasses au centre ; cachees : ecart assume par l'user
                local chute = t >= T_CHUTE
                for e in pairs(cc.aspires) do
                    -- Arkaia : duree accordee par ARK_CC ecoulee (tenacite) : rendue au sol du centre, plus tiree
                    if IsValid(e) and e.ArkDotonFirmFin and CurTime() >= e.ArkDotonFirmFin then
                        cc.aspires[e] = nil
                        e.ArkDotonFirmFin = nil
                        Liberer(e, centre + Vector(0, 0, 4))
                        e[P_ .. "_Recul"] = nil
                    elseif IsValid(e) and e:Alive() then
                        local d = but - e:GetPos()
                        local n = d:Length()
                        -- QA v16 : tete au-dessus du dome : une fois dans le noyau, la cible le suit, y compris sous le sol quand il s'enfonce ; PROVISOIRE
                        if n < 60 or e.ArkDotonFirmTenu then      -- QA v21 : a 140 u, corps caches d'un coup, en plein ciel
                            if not e.ArkDotonFirmTenu then
                                e.ArkDotonFirmTenu = true
                                cc:Fx(FX.entree, { pos = noyau, ang = angle_zero, cp1 = 1, duree = 0.5, libre = true })      -- QA v21 : la boule reagit a chaque entree
                                JouerSon(S_APPER, noyau, 0.35)
                                e.ArkDotonFirmMT = (e:IsPlayer() and e:GetMoveType() == MOVETYPE_NONE) and MOVETYPE_WALK or e:GetMoveType()
                                e:SetMoveType(MOVETYPE_NONE)
                                e:SetNoDraw(true)      -- v29 : decision de l'user, caches dans la boule ; sinon visible au-dessus de la boule aplatie (position interpolee en retard)
                                e[P_ .. "_Recul"] = nil
                            end
                            e:SetPos(but)
                        elseif n > 1 then
                            e[P_ .. "_SansPoussee"] = nil
                            e[P_ .. "_Recul"] = { fin = CurTime() + 0.08, v = d / n * math.min(n * (chute and 12 or (v2 and 8 or 5)), chute and V_CHUTE or (v2 and V2A or V_ATTIRE)) }
                        end
                    end
                end
            end)
        end
        c:Apres(T_LOOP, function(cc)
            if IsValid(cc.noyau) and not cc.v3 then
                if v2 then cc.fx_loop_l = FxListe(cc, V2_LOOP, { ent = cc.noyau, cp1 = K2 })
                else cc.fx_loop = cc:Fx(FX.loop, { ent = cc.noyau, cp1 = 1 }) end
            end
        end)
        -- QA v16, bloquant : la boule s'enfoncait sans s'ecraser : relais par les maillages aplatis, PCF
        c:Apres(T_ECRASE, function(cc)
            if not IsValid(cc.noyau) then return end
            if cc.v3 then cc.noyau:SetNWBool("SansMaillage", true) end
            cc.noyau:Ecraser(CurTime())      -- bancs v22 a v26 : orientation instable en particule : entite modele
            cc:Apres(0.02, function(c2)
                c2:FxStop(c2.fx_loop, true)
                for _, i in ipairs(c2.fx_loop_l or {}) do c2:FxStop(i, true) end
                c2:FxStop(c2.fx_muzzle, true)
            end)
        end)
        -- v30 : la boule prend feu en plongeant ; le sol rougeoie sous elle ; explosion au contact
        if v4 then      -- V4 : air chasse au sol juste avant le contact
            c:Apres(T_ECRASE - 0.12, function(cc) cc:Fx("arkaia_doton_rt_souffle_s4", { pos = centre, ang = angle_zero, cp1 = K2, duree = 2.0, libre = true }) end)
        end
        c:Apres(T_PLONGE, function(cc)
            if not v2 then      -- V2 : sans feu ni trainee
            if IsValid(cc.noyau) then cc.fx_meteore = cc:Fx(FX.meteore, { ent = cc.noyau, cp1 = 1 }) end
            cc:Fx(FX.meteore_sol, { pos = centre, ang = angle_zero, cp1 = 1, duree = 1.0, libre = true })
            end
        end)
        c:Apres(T_ECRASE, function(cc)
            cc:FxStop(cc.fx_meteore, false)      -- la queue de feu deja emise finit sa vie
            if v4 then      -- V4 : eclatement, onde de choc, couronne de pics, champignon, son grave
                cc:Fx("arkaia_doton_rt_impact_s4", { pos = centre, ang = angle_zero, cp1 = K2, duree = 6.0, libre = true })
                util.ScreenShake(centre, 120, 70, 2.5, 16000)
                JouerSonC(REL .. "s4_impact_grave.wav", centre, 1)
                JouerSonC("slayn/arkaia/arkaia_doton/machoires/firebrst_impact_fire_eruption_ground_earth_crumble_rocks_stones_05_esm_emwi.wav", centre, 1, 80)
                cc:Apres(0.9, function() JouerSonC("slayn/arkaia/arkaia_doton/machoires/s_pl_se_rockfalldebris_00.wav", centre, 1, 85) end)
                cc:Apres(1.6, function() JouerSonC("slayn/arkaia/arkaia_doton/tombes/s_pl_se_crumble_rock_02.wav", centre, 1, 80) end)
            elseif v3 then      -- V3 : vrai ecrasement (Lua) : masse aplatie qui s'enfonce, cratere, dalles qui basculent, onde, secousse tres forte
                cc:Fx("arkaia_doton_rt_ecrase_s3", { pos = centre, ang = angle_zero, cp1 = K2, duree = 6.0, libre = true })
                util.ScreenShake(centre, 90, 60, 1.8, 14000)
            elseif v2 then      -- V2 : explosion de terre geante, sans feu (Lua) ; secousse tres forte
                cc:Fx("arkaia_doton_rt_explo_s2", { pos = centre, ang = angle_zero, cp1 = K2, duree = 5.0, libre = true })
                util.ScreenShake(centre, 60, 60, 1.2, 9000)
            elseif RTA() then
                FxListe(cc, RT_EXPLO, { pos = centre, ang = angle_zero, duree = 3.6 })
                cc:Fx("arkaia_doton_rt_impact_s", { pos = centre, ang = angle_zero, cp1 = 1, duree = 4.0, libre = true })
            else
            cc:Fx(FX.explosion, { pos = centre, ang = angle_zero, cp1 = 1, duree = 3.6, libre = true })
            end
            util.ScreenShake(centre, 30, 50, 0.6, 4000)
        end)
        c:Apres(T_FLASH, function(cc)
            if cc.v3 then return end      -- V3 : rien dans le ciel
            cc:Fx(FX.flash, { pos = haut, ang = angle_zero, cp1 = 1, duree = 0.5, libre = true })     -- flash du clip : sprite dessine, assemblage
        end)
        c:Apres(T_IMPACT, function(cc)
            -- noyau retire sous les blocs et la poussiere, jamais avant leur apparition (QA s1 : une image vide)
            cc:Apres(T_RETIRE - T_IMPACT, function(c2)
                c2:FxStop(c2.fx_loop, true)
                c2:FxStop(c2.fx_muzzle, true)
                c2:FxStop(c2.fx_aspi, true)
                c2:FxStop(c2.fx_ecrase, true)
                if IsValid(c2.noyau) then c2.noyau:Remove() end      -- retire aussi le maillage aplati
            end)
            -- BP : EndEffect tourne d'un quart de tour, axe X du systeme vers le haut (banc s3 : nuage parti de cote, a plat)
            if v3 then -- V3 : sans les nuages clairs de fin (masse visible dans le cratere)
            elseif v2 then FxListe(cc, V2_FIN, { pos = centre + Vector(0, 0, 120), ang = Angle(-90, 0, 0), cp1 = 1, duree = 3.4 }) else
            cc:Fx(FX.fin, { pos = centre + Vector(0, 0, 120), ang = Angle(-90, 0, 0), cp1 = 1, duree = 3.4, libre = true })     -- +120 u : les nuages coupent moins le sol (QA s1 a s3)
            end
            if v2 then FxListe(cc, V2_ZK, { pos = centre, ang = angle_zero, cp1 = 1, duree = 4.0 })
            elseif RTA() then FxListe(cc, RT_ZK, { pos = centre, ang = angle_zero, cp1 = 1, duree = 4.0 }) else
            cc:Fx(FX.zk_hit, { pos = centre, ang = angle_zero, cp1 = 1, duree = 4.0, libre = true })      -- hit de la reference : poussiere et gravats, au lieu des nuages cremes
            end
            JouerSon(S_EXP, centre, 1)
            util.ScreenShake(centre, v2 and 40 or 25, 40, v2 and 3.0 or 2.2, v2 and 9000 or 4000)      -- v28 : secousse forte et tenue (« c'est vide »)      -- v28 : secousse forte, demande de l'user (air ecrase)
        end)
        c:Apres(T_EJECT, function(cc)
            cc.aspires = nil
            -- QA v16, bloquant : les cibles, au meme point, se bloquaient l'une l'autre des les collisions rendues (RECUL 0 u) : ecartees d'abord ; collisions rendues a la fin du cast, Nettoyer
            local n_ej = 0
            local dirs = {}
            for e in pairs(cc.aspires_tous or {}) do
                if IsValid(e) then
                    n_ej = n_ej + 1
                    local a_ = math.rad(n_ej * 137.5 + 20)
                    local dir_ = Vector(math.cos(a_), math.sin(a_), 0)
                    dirs[e] = dir_
                    local tr = util.TraceHull({ start = centre + Vector(0, 0, 40), endpos = centre + dir_ * (c.v4 and R_BAS * K2 * 1.5 or (c.v3 and R_BAS * K2 * 1.15 or 70)) + Vector(0, 0, 40), mins = e:OBBMins(), maxs = e:OBBMaxs(), mask = MASK_PLAYERSOLID_BRUSHONLY })
                    Liberer(e, SolSous(tr.HitPos) + Vector(0, 0, 4))
                    e.ArkDotonFirmChute = CurTime() + 3
                end
            end
            for _, e in ipairs(cc:Cibles(centre + Vector(0, 0, 40), ZONE)) do
                -- demande de l'user : la boule s'ecrase : tous ejectes en etoile ; PROVISOIRE
                local dir_ = dirs[e]
                if not dir_ then
                    n_ej = n_ej + 1
                    local a_ = math.rad(n_ej * 137.5 + 20)
                    dir_ = Vector(math.cos(a_), math.sin(a_), 0)
                end
                if cc:Toucher(e, { degats = cc.cfg.degats, cle = "firmament", recul = cc.v4 and 520 or 340, haut = 300, recul_entier = true, depuis = e:GetPos() - dir_ * 50 }) then      -- une seule touche par cible et par cast
                    E.Reaction(cc, e, "chute")
                    local P_ = E.PREFIXE
                    local ea = e[P_ .. "_Etat"]
                    if ea and ea.anim and string.find(tostring(ea.anim.seq), "dwn0", 1, true) then
                        -- recette du rang A : chute entiere et rapide, tenue, releve entiere. t0 different : le client ignore un etat de meme sequence et de meme t0
                        local seq = ea.anim.seq
                        local VITE, PHASE, GEL, TENUE = 1.9, 1.5, 0.01, 2.0     -- PROVISOIRE : duree au sol
                        -- QA v9 : debout et intacte apres le noyau : la chute reprend pres du sol, sous le noyau qui la masque ; phase PROVISOIRE
                        local PHASE0 = 0.85
                        E.EtatAnim(e, { seq = seq, t0 = CurTime() - PHASE0 / VITE, vitesse = VITE, boucle = false, fin = 0.1, fout = 0, haut = false })
                        local jeton = (e[P_ .. "_ReacJeton"] or 0) + 1
                        e[P_ .. "_ReacJeton"] = jeton
                        e[P_ .. "_ReacFin"] = CurTime() + TENUE + 1.0
                        e[P_ .. "_Immo"] = nil      -- E.Reaction l'immobilise : il couperait le vol
                        timer.Simple(1.0, function()      -- vol : 2 x 300 / 600
                            if IsValid(e) and e:Alive() and e[P_ .. "_ReacJeton"] == jeton then E.Immobiliser(e, TENUE) end
                        end)
                        timer.Simple((PHASE - PHASE0) / VITE, function()      -- QA v10 : sans PHASE0, la fin de dwn0 arrivait avant le gel : debout 0,39 s
                            if IsValid(e) and e:Alive() and e[P_ .. "_ReacJeton"] == jeton then
                                E.EtatAnim(e, { seq = seq, t0 = CurTime() - PHASE / GEL, vitesse = GEL, boucle = false, fin = 0, fout = 0, haut = false })
                            end
                        end)
                        timer.Simple(TENUE, function()
                            if IsValid(e) and e:Alive() and e[P_ .. "_ReacJeton"] == jeton then
                                E.EtatAnim(e, { seq = (string.gsub(seq, "dwn0", "dxn0")), t0 = CurTime(), vitesse = 0.5333, boucle = false, fin = 0.35, fout = 0.1, haut = false })   -- QA s2 : redressee en 3 images : fondu plus long
                            end
                        end)
                        timer.Simple(TENUE + 1.0, function()
                            if not IsValid(e) then return end
                            e[P_ .. "_ReacFin"] = nil
                            if e[P_ .. "_ReacJeton"] == jeton then E.EtatAnim(e, nil, 0.3) end
                        end)
                    end
                end
            end
            cc:Apres(T_RETIRE - T_EJECT + 0.05, function(c2) c2:Geler(false) c2:Fin("fin", true) end)
        end)
    end,
})


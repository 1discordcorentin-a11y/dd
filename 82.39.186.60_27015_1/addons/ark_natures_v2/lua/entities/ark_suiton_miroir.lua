-- oink.industries
-- lua source: addons/ark_natures_v2/lua/entities/ark_suiton_miroir.lua
-- Suiton (Arkaia) : MIROIR D'EAU du rang A « Miroir d'eau » (m1, 23/11/2026). Une entite par lancer.
-- Toshi (22-23/11) : « au-dessus de la tete de l'utilisateur, en tres tres grand, [...] un miroir d'eau. Celui du Mizukage dans Storm
-- Connection, qui bloque les attaques. Exactement le meme miroir. [...] Et il fait sortir une enorme colonne d'eau du ciel. » ; la colonne
-- tombe « sur le point vise » ; « je veux vraiment que ca soit tout le cercle. C'est comme si le cercle se deversait vers le bas, genre
-- qui eclate ».
-- SOURCE (Yagura 3ygr, ATK_FAR00, data/spc/3ygreff1.xfbin) : miroir 3ygreff1_cmr_e_blt00 « やぐら水鏡出現 » = Anm
-- 3ygreff1_cmr_blt01_s1 : disque 3ygreff1_water11_02 (+ water11_01) et couronne 3ygreff1_water11_03 a/b (vagues 1efc_wav03 qui tournent),
-- courbe d'echelle x0,10 -> x0,91 en 0,17 s -> x1,104 a 2 s, defilements UV lineaires sur 150 images. Il detruit les techniques
-- adverses qui le touchent (HIT_SKILL_DEFAULT). Colonne : jets de l'ulti de Yagura 3ygrspl1_watbm_a (coeur) / watbm_b (rubans), RETOURNES.
-- FIDELE : maillages, courbe d'echelle image par image, sens et vitesses de defilement des UV, formes (alpha) des textures du jeu,
-- blocage des projectiles pendant la preparation.
-- ADAPTATIONS (nommees, voir MANQUANT_SUITON_A.md « m1 ») : a PLAT au-dessus du lanceur (jeu : debout devant Yagura) ; x7,2 l'echelle
-- du jeu (couronne ~850 u, centre a 400 u) ; dessous bombe (lentille 46 u) ; matiere DA Suiton pc8 (volutes, cyan lumineux, Fresnel,
-- halo, ecume par touches) ; glisse au-dessus du point vise (trace du regard au sol, AUCUN auto-lock) puis TOUT le disque se deverse :
-- colonne au DIAMETRE du miroir (coeur watbm_a dont on garde l'ondulation, rubans watbm_b), qui tombe en ~0,28 s ; impact : flaque
-- (le disque du jeu a plat), couronne de gerbe (la couronne du jeu dressee), gerbes PCF du kit (Prison / Requin, deja DA pc8).
-- SERVEUR : position, temps (reseau), blocage des projectiles ; les degats sont faits par la technique (techniques/miroir.lua).
-- CLIENT : tout le rendu en maillage (mesh.Begin), comme la bulle pc8.

local function SonNV2(id, c, p, n, h, v) local N = ARK_NV2 if N and N.SonPos then return N.SonPos(id, c, p, n, h, v) end sound.Play(c, p, n, h, v) end      -- 06/12 (Slayn : sons adaptes a la taille) : portee du rang, source ramenee dans le monde (ark_nv2/sh_portee_sons.lua)
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Miroir d'eau (Suiton)"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_TRANSLUCENT

ARK_SUITON = ARK_SUITON or {}
local E = ARK_SUITON
local Z = Vector(0, 0, 1)
E.MIROIR = E.MIROIR or {
    s_u = 340 / (85.3 * 1.104),  -- u par cm Storm : disque 85,3 cm x 1,104 (fin de croissance) -> rayon 340 u (couronne 424 u)
    haut = 400,                  -- u : centre du miroir au-dessus du lanceur
    haut_cible = 1000,           -- m9 : le miroir nait DIRECTEMENT au-dessus des cibles (1 000 u) ; m7 : 1 400 ; : la colonne VIENT DU CIEL (~2 x sa largeur) ; m4 : 1 050, m3 : 520, m2 : 1 000
    gonfle = 0.08,               -- m9 : il gonfle 0,08 s sur place puis se deverse ; m4 : 0,05 ; : il se deverse des l'arrivee (m3 : 0,25 s de gonflement)
    prep = 1.2,                  -- m8 : charge visible de 0,6 a 1,2 s ; m6 : 1,1
                     -- m6 : 0,6 s de naissance (il monte en grandissant) + ~0,5 s de charge (m4 : 1,5 ; jeu : 2 s) ; ADAPTATION
    naissance = 220,             -- m6 : u au-dessus du lanceur a la naissance ; il monte a 400 u en 0,6 s
    glisse_min = 0.3,            -- m6 : vol lisible avec trainee : 0,3 s + distance / 4 000 u/s (max 0,45 s) ; m4 : 0,2 + d / 6 000
    glisse_v = 4000,
    chute_v0 = 9000,             -- m11 (Toshi : « mettre plus de pression [...] quand il tombe c lent ») : JET sous pression, ~0,1 s
                                 -- pour 1 000 u (m7-m10b : 3 000 + 12 000 u/s2, ~0,23 s) ; m7 : ~0,29 s pour 1 390 u
                -- m3 : 2 000 u/s + 12 000 u/s2 : ~0,17 s pour 510 u (m2 : 3 000 pour 990 u ; m1 : 900 / 4 200)
    chute_g = 20000,
    queue_imp = 2.0,             -- m10 (Toshi : « la coulee doit durer 2 s ») : la colonne COULE 2 s apres le contact (m3-m9b : 0,3)
                                 -- m3 : la colonne reste 0,3 s visible dans l'explosion (m2 : 0,22)
               -- m2 : s apres l'IMPACT : le haut se detache et la colonne se vide par le haut (1 500 u/s, 6 000 u/s2)
    queue_v0 = 500,              -- m9 (relecteur m8b : « ascenseur ») : la queue part lentement et ACCELERE fort (m2-m8 : 1 500 / 6 000)
    queue_g = 16000,
    epais = 46,                  -- u : dessous bombe au centre
    relief_d = 1.6,              -- relief des rides du disque
    relief_c = 1.25,             -- relief de la couronne
    rayon = 85.3,                -- cm : rayon du disque Storm
    vie_sol = 3.8,               -- s apres l'impact : retrait (m2 : la flaque reste ~3,6 s)
}
local MI = E.MIROIR
-- 09/12 (FPS chez le spectateur) : coupe-circuit du rejet hors champ par morceau (voir ENT:DrawTranslucent, cote client)
local CV_HORS = CreateConVar("ark_nv2_miroir_hors", "1", { FCVAR_REPLICATED },
    "Suiton Miroir : morceaux entierement hors du champ de la vue non construits (1, meme image) ou tout construit comme avant (0)", 0, 1)

-- distance de chute (u) apres tau s
function E.MiroirChute(tau)
    if tau <= 0 then return 0 end
    return MI.chute_v0 * tau + 0.5 * MI.chute_g * tau * tau
end
-- m2 : distance parcourue par le HAUT de la colonne qui se vide, et temps pour h u
function E.MiroirChuteQueue(tau)
    if tau <= 0 then return 0 end
    return MI.queue_v0 * tau + 0.5 * MI.queue_g * tau * tau
end
function E.MiroirTempsQueue(h)
    local a, b = 0.5 * MI.queue_g, MI.queue_v0
    return (-b + math.sqrt(b * b + 4 * a * math.max(h, 0))) / (2 * a)
end
-- temps (s) pour tomber de h u
function E.MiroirTempsChute(h)
    local a, b = 0.5 * MI.chute_g, MI.chute_v0
    return (-b + math.sqrt(b * b + 4 * a * math.max(h, 0))) / (2 * a)
end

function ENT:SetupDataTables()
    self:NetworkVar("Float", 0, "T0")          -- apparition
    self:NetworkVar("Float", 1, "TLache")      -- debut du glissement (0 = pas encore)
    self:NetworkVar("Float", 2, "TEcl")        -- eclatement (le disque se deverse)
    self:NetworkVar("Float", 3, "TImp")        -- la colonne touche le sol
    self:NetworkVar("Vector", 0, "Depart")     -- centre au-dessus du lanceur
    self:NetworkVar("Vector", 1, "Cible")      -- centre au-dessus du point vise
    self:NetworkVar("Vector", 2, "Sol")        -- point du sol sous la cible
end

function ENT:UpdateTransmitState() return TRANSMIT_ALWAYS end

local function Lisse(a, b, x)
    local t = math.Clamp((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)
end

local function Echelle(tab, f)
    if not tab then return 1.104 end
    f = math.Clamp(f, 0, #tab - 1)
    local i = math.floor(f)
    local a = f - i
    local v0, v1 = tab[i + 1], tab[math.min(i + 2, #tab)]
    return v0 + (v1 - v0) * a
end

-- centre courant du miroir (glissement lisse vers la cible)
function ENT:Centre(now)
    local d = self:GetDepart()
    local tl = self:GetTLache()
    -- m6 : il nait a MI.naissance u au-dessus de la tete et monte a sa hauteur en 0,6 s
    -- m9 : il nait SUR PLACE au-dessus du point vise (m6-m8b : naissance au-dessus du lanceur puis vol vers la cible)
    if tl <= 0 or now <= tl then return d end
    local te = self:GetTEcl()
    local k = Lisse(tl, te, now)
    return LerpVector(k, d, self:GetCible())
end

-- echelle Storm du disque (02) et de la couronne (03) a t s de l'apparition
local function EchellesStorm(t)
    local M = E.MIROIR_MAILLAGE
    local f = math.min(t * 30, 150)
    return Echelle(M and M.ECH02, f), Echelle(M and M.ECH03, f)
end
E.MiroirEchelles = EchellesStorm

-- rayon courant du disque (u)
function ENT:Rayon(now)
    local k02 = EchellesStorm(now - self:GetT0())
    return MI.rayon * MI.s_u * k02
end

if SERVER then
    local P = E.PREFIXE or "ArkSuiton"

    function ENT:Initialize()
        self:SetModel("models/hunter/plates/plate.mdl")
        self:DrawShadow(false)
        self:SetMoveType(MOVETYPE_NONE)
        self:SetSolid(SOLID_NONE)
        self:SetNotSolid(true)
        self.Suivis = {}
        self:NextThink(CurTime())
    end

    -- o : { lanceur, centre (Vector), journal (fonction) }
    function E.MiroirEau(o)
        local e = ents.Create("ark_suiton_miroir")
        if not IsValid(e) then return nil end
        e:SetPos(o.centre)
        e.Lanceur = o.lanceur
        e.Journal = o.journal
        e:Spawn()
        e:Activate()
        e:SetT0(CurTime())
        e:SetDepart(o.centre)
        e:SetCible(o.centre)
        e:SetSol(o.sol or (o.centre - Z * MI.haut))
        return e
    end

    -- lache le miroir vers le centre « cible » (au-dessus du point vise) ; rend (t_ecl, t_imp) en s depuis maintenant
    function ENT:Lacher(cible, sol)
        local now = CurTime()
        local d = self:GetDepart():Distance(cible)
        local dg = d < 1 and 0 or math.Clamp(MI.glisse_min + d / MI.glisse_v, MI.glisse_min, 0.45)      -- m9 : sur place = pas de vol
        local h = math.max(cible.z - 10 - sol.z, 20)
        local tc = E.MiroirTempsChute(h)
        self:SetCible(cible)
        self:SetSol(sol)
        self:SetTLache(now)
        dg = dg + MI.gonfle                       -- m3 : gonfle / pulse avant l'eclatement
        self:SetTEcl(now + dg)
        self:SetTImp(now + dg + tc)
        self.TFinMiroir = now + dg + tc + MI.vie_sol
        return dg, dg + tc, h
    end

    -- annulation (mort, arme...) avant l'eclatement : le miroir eclate sur place, sans degats ni colonne
    function ENT:Annuler()
        if self.Annule then return end
        self.Annule = true
        local c = self:Centre(CurTime())
        for k = 0, 5 do
            local a = k * math.pi / 3
            E.FxLibre("arkaia_storm_suiton_prison_eclat", c + Vector(math.cos(a), math.sin(a), 0) * self:Rayon(CurTime()) * 0.8, angle_zero, 1.2, 1.6)
        end
        SafeRemoveEntity(self)
    end

    -- BLOCAGE (fidele au jeu : HIT_SKILL_DEFAULT du miroir de Yagura) : pendant la preparation et le glissement, tout projectile
    -- adverse qui traverse le disque est detruit (lanceur exempt). Projectile = classe connue (HL2) ou entite d'une technique
    -- (« ark_* ») qui se deplace a plus de 150 u/s. Le corps-a-corps n'est pas bloque (non prouve dans le jeu).
    local CLASSES = {
        rpg_missile = true, crossbow_bolt = true, npc_grenade_frag = true, grenade_ar2 = true, prop_combine_ball = true,
        hunter_flechette = true, grenade_spit = true, npc_satchel = true, apc_missile = true, grenade_helicopter = true,
    }
    local function Proprietaire(e)
        local o = e:GetOwner()
        if IsValid(o) then return o end
        if e.GetLanceur then local ok, l = pcall(e.GetLanceur, e) if ok and IsValid(l) then return l end end
        return e.Lanceur or e.Owner or e.lanceur
    end

    function ENT:Bloquer(now)
        if self.Annule or now >= self:GetTEcl() and self:GetTEcl() > 0 then return end
        local c = self:Centre(now)
        local R = self:Rayon(now) * 1.05
        local mn, mx = c - Vector(R, R, 90), c + Vector(R, R, 90)
        local vus = {}
        for _, e in ipairs(ents.FindInBox(mn, mx)) do
            if IsValid(e) and e ~= self and not e:IsPlayer() and not e:IsNPC() and not e:IsWeapon() and not e:IsWorld() then
                local cl = e:GetClass()
                local pos = e:WorldSpaceCenter()
                local dxy = math.sqrt((pos.x - c.x) ^ 2 + (pos.y - c.y) ^ 2)
                local pr = Proprietaire(e)
                if dxy <= R and pr ~= self.Lanceur then
                    vus[e] = pos
                    local avant, ta = self.Suivis[e], self.SuivisT            -- 06/12 : position vue au passage precedent
                    local vit = e:GetVelocity():Length()
                    if avant and ta < now then vit = math.max(vit, pos:Distance(avant) / (now - ta)) end
                    -- 18/12 : un objet ark_ attache a quelqu'un (ailes, armure, aura portee...) bouge avec lui : ce n'est pas un projectile
                    local proj = CLASSES[cl] or (string.sub(cl, 1, 4) == "ark_" and cl ~= "ark_suiton_miroir" and vit > 150
                        and not IsValid(e:GetParent()))
                    -- traverse le plan du disque (ou y est deja, a +-90 u)
                    if proj then
                        E.FxLibre("arkaia_storm_suiton_prison_eclat", pos, angle_zero, 1.0, 1.2)
                        local chemin = E.CheminSon("miroir", "s_waterhit.wav")
                        SonNV2("suiton/miroir", chemin, pos, 85, 100, 0.9)
                        hook.Run(P .. "_Son", game.GetWorld(), chemin, "jouer")
                        if self.Journal then self.Journal("miroir : projectile %s (%s) detruit (%.0f u/s)", cl, tostring(pr), vit) end
                        hook.Run(P .. "_MiroirBloque", self.Lanceur, e)
                        if e.Impacter then pcall(e.Impacter, e, pos, e:GetAngles():Forward(), nil, true) end
                        SafeRemoveEntity(e)
                    end
                end
            end
        end
        -- 06/12 (dechets serveur) : les positions vues gardees telles quelles, et l'heure du passage une seule fois (toutes
        -- les entrees avaient la meme), au lieu d'une table { p, t } par entite et par tick.
        self.Suivis, self.SuivisT = vus, now
    end

    function ENT:Think()
        local now = CurTime()
        self:Bloquer(now)
        if self.TFinMiroir and now >= self.TFinMiroir then self:Remove() return end
        if not self.TFinMiroir and now - self:GetT0() > 12 then self:Remove() return end
        self:NextThink(now)
        return true
    end
    return
end

-- ============================================================= client
-- m2 (23/11, Toshi sur m1 : « J'aime pas, faut un truc droit qui s'explose au sol » ; « la couleur aussi n'est pas bonne. Je trouve qu'on
-- voit trop a travers [...] je veux un truc [...] de l'eau foncee ») : eau FONCEE et OPAQUE, colonne = cylindre DROIT au diametre du
-- miroir, impact = EXPLOSION. m2b : fond marine opaque (volutes DXT5 a alpha partiel), Fresnel au bord seulement.
-- m4 (relecteur m3b 4/10, RELECTURE_M3B.md) : colonne OPAQUE sans coque cyan, pilier haut (miroir a 1 050 u au-dessus de la cible),
--   explosion = couronne qui monte du sol + onde rasante, tenue 0,6 s, gouttes en volume ; preparation 1,5 s en tension (rotation qui
--   accelere, centre qui s'assombrit, bord qui s'allume, contraction 0,15 s) ; centre du miroir sombre, peu d'ecume ; plus de flash
--   plein ecran ni de lambeaux ; flaque qui vit (rides, gouttes).
-- m3 (relecteur m2b 5/10, D:\ss_suiton\_travail\miroir\RELECTURE_M2B.md) :
--   1. colonne = EAU QUI TOMBE (plus de piston / boite de conserve) : haut fondu dans le miroir (rampe d'alpha + bord dechire),
--      volutes etirees en STRIES verticales qui descendent vite, filets d'ecume, front du bas DECHIQUETE et ecumeux, lambeaux d'eau
--      qui s'arrachent des flancs ; toujours DROITE et au diametre du miroir ; 25 % plus sombre (marine de l'impact), liseré cyan ;
--   2. miroir : plus de montee a 1 000 u ; il GONFLE (x1,12) et PULSE au-dessus de la cible avant de se deverser ;
--   4. pic : FLASH SOMBRE au contact, la colonne reste visible ~0,3 s puis s'effondre de haut en bas ;
--   5. plus de voiles gris : PCF de brume retires (serveur), jupe basse supprimee ; couches nettes bleu nuit ;
--   6. nappe, ecume et onde de choc COUPEES au bord du sol (trace vers le bas), onde de choc plus courte et fondue pres de la camera ;
--   7. gouttes : 2 x moins, en forme de GOUTTE (texture miroir_goutte), ecume blanche sur une partie seulement.
local DOSM = "slayn/arkaia/arkaia_storm/suiton_miroir/arkaia_storm_suiton_miroir_"
local DOSR = "slayn/arkaia/arkaia_storm/suiton_requin/arkaia_storm_suiton_requin_"
local MATS = {}
local function Mat(n)
    if not MATS[n] then
        local chemin = ({
            volutes = DOSR .. "volutes", voile = DOSR .. "pc8_voile", halo = DOSR .. "pc8_halo", flaque = DOSR .. "pc8_flaque",
            ronds = DOSR .. "pc8_ronds", ecume = DOSR .. "ecume_filets",
            -- m10 : volutes 4K de la bulle pc8 de la Prison (pinceau_a : volutes bleu fonce a coeur cyan ; pinceau_b : fins traits cyan),
            -- VMT sans $model ni defilement (UV defilees ici) ; reflet3d = reflets de lumiere fixe de pc8
            pinceau_a = DOSM .. "pc8_pinceau_a", pinceau_b = DOSM .. "pc8_pinceau_b",
            reflet3d = "slayn/arkaia/arkaia_storm/suiton_prison/arkaia_storm_suiton_prison_bulle_reflet3d",
        })[n] or (DOSM .. n)
        MATS[n] = Material(chemin)
    end
    return MATS[n]
end

-- palette : cyan clair (bord, reflets) ; corps = volutes pc8 x SOMBRE sur fond MARINE opaque
local CLAIR = { 127, 239, 255 }
local HALO = { 40, 210, 255 }                -- m10 : halo de la bulle pc8 (m1-m9b : 60, 190, 255)
local SOMBRE = { 0.36, 0.46, 0.64 }          -- miroir, flaque
local SOMBRE_COL = { 0.27, 0.34, 0.48 }      -- m3 : colonne 25 % plus sombre (relecteur : « assombrir de 20 a 30 % »)
local ECUME = { 240, 250, 252 }
local MARINE = { 8, 30, 88 }
local NUIT = { 4, 16, 50 }                   -- m3 : fond de la colonne et de la gerbe (bleu nuit)
-- m9 (Toshi sur m8b : « trop fonce » ; m1-m3 : « on voit trop a travers ») : eau OPAQUE mais claire et vivante : bleu ocean profond
-- sature au corps, ombres bleu soutenu (jamais noir), cyan lumineux sur bords, reflets, filets et ecume (sans blanc pur)
local CORPS = { 29, 95, 166 }                -- #1d5fa6
local CORPS2 = { 28, 172, 236 }              -- m10 : corps de la bulle pc8 (m9 : 42, 120, 194)
local OMBRE = { 22, 130, 210 }               -- m10 : faces du fond de la bulle pc8 (m9 : 18, 64, 111)
local ECUME_C = { 225, 245, 255 }            -- m10 : ecume blanche en petite touche (m9 : cyan pale)
-- m10 (Toshi : « je veux la meme couleurs que le suiton bas grade ») : CORPS de l'eau = formule de la bulle pc8 (Fresnel par sommet :
-- cyan / turquoise lumineux au coeur, cyan clair au bord), mais OPAQUE (alpha 1 : on ne voit pas a travers)
local function CorpsPC8(f)
    local m = f ^ 1.6
    return 28 + 74 * m, 172 + 74 * m, 236 + 19 * m
end
local PU, PV = {}, {}                         -- m10 : UV des volutes pc8 (pinceau_a / pinceau_b)

-- tampons par sommet (reutilises)
local PX, PY, PZ, BR = {}, {}, {}, {}
local VR, VG, VB, AL1, AL2 = {}, {}, {}, {}, {}
local HR, HG, HB = {}, {}, {}
local CR, CG, CB = {}, {}, {}                -- m9 : couleur de fond par sommet
local VT = Vector()

-- 05/12 (optimisation) : fonctions moteur et maths en locales ; un Vector RECYCLE par sommet (VP, cale une fois par sommet unique
-- par Caler, au lieu d'un SetUnpacked par sommet emis dans chaque passe) ; alphas constants en tableaux prets (255, 255 x 0,09,
-- 255 x 0,4) au lieu de les reecrire a chaque image
local MPOS, MTEX, MCOL, MADV = mesh.Position, mesh.TexCoord, mesh.Color, mesh.AdvanceVertex
local SETU = VT.SetUnpacked
local sqrt, abs, sin, cos, mmin, mmax, floor = math.sqrt, math.abs, math.sin, math.cos, math.min, math.max, math.floor
local TAU = 2 * math.pi
local VP = {}
local function Caler(n)
    for i = 1, n do
        local v = VP[i]
        if not v then v = Vector() VP[i] = v end
        SETU(v, PX[i], PY[i], PZ[i])
    end
end
local A255, A009, A102 = {}, {}, {}
local NA = 0
local function Alphas(n)
    if n <= NA then return end
    for i = NA + 1, n do A255[i], A009[i], A102[i] = 255, 255 * 0.09, 255 * 0.4 end
    NA = n
end
Alphas(1024)

-- 09/12 (FPS, petits PC : chaque sommet emis coute ~4 appels Lua -> C) : passes emises en MATERIAL_QUADS. Le moteur decoupe un quad
-- (v0 v1 v2 v3) en (v0 v1 v2) puis (v0 v2 v3). Deux triangles consecutifs de la liste qui forment un tel quad (au sens de rotation
-- pres : meme triangle, meme sens) partent en 4 sommets au lieu de 6 ; un triangle seul part en quad degenere (a b c c), dont le 2e
-- triangle n'a aucune surface. Memes triangles, meme ordre, memes valeurs de sommets : meme image (harnais miroir/preuve_quads.py).
-- Listes des maillages Storm (rotation) : converties une fois ; listes refaites a chaque image (colonne, gerbe : motif (a b c) (a c d)) :
-- converties a chaque passe dans un tampon recycle. Sommets : disque -27 %, couronne, colonne, gerbe et tubes -33 %.
local FIXE = setmetatable({}, { __mode = "k" })     -- listes qui ne changent jamais (F des maillages, tubes, bord de la flaque)
local QC = setmetatable({}, { __mode = "k" })       -- liste fixe -> { nF, Q, nQ }
local QB = {}
local function Apres(x, y, z, u)                     -- sommets qui suivent u dans le cycle (x y z)
    if u == x then return y, z elseif u == y then return z, x elseif u == z then return x, y end
end
local function VersQuads(F, nF, Q)
    local nQ, k = 0, 1
    while k <= nF do
        local a, b, c = F[k], F[k + 1], F[k + 2]
        local v0, v1, v2, v3
        if k + 5 <= nF and F[k + 3] == a and F[k + 4] == c then
            v0, v1, v2, v3 = a, b, c, F[k + 5]
        elseif k + 5 <= nF then
            local x, y, z = F[k + 3], F[k + 4], F[k + 5]
            for _ = 1, 3 do                          -- (v0 v1 v2) rotation de (a b c), suivi de (v0 v2 v3) rotation de (x y z)
                local s2, s3 = Apres(x, y, z, a)
                if s2 == c then v0, v1, v2, v3 = a, b, c, s3 break end
                a, b, c = b, c, a
            end
        end
        if v0 then
            Q[nQ + 1], Q[nQ + 2], Q[nQ + 3], Q[nQ + 4] = v0, v1, v2, v3
            k = k + 6
        else
            a, b, c = F[k], F[k + 1], F[k + 2]
            Q[nQ + 1], Q[nQ + 2], Q[nQ + 3], Q[nQ + 4] = a, b, c, c
            k = k + 3
        end
        nQ = nQ + 4
    end
    return nQ
end
local function Quads(F, nF)
    if FIXE[F] then
        local c = QC[F]
        if not c or c.nF ~= nF then
            c = { nF = nF, Q = {} }
            c.nQ = VersQuads(F, nF, c.Q)
            QC[F] = c
        end
        return c.Q, c.nQ
    end
    return QB, VersQuads(F, nF, QB)
end

-- passe : un materiau, UV = (u * su + ou, v * sv + ov), couleur (r, g, b) fixe ou tables par sommet, alpha par sommet AL[i] * ka
-- 05/12 (optimisation) : nF (nombre d'indices) en argument (listes recyclees), positions lues dans VP (Caler AVANT l'appel), clamp
-- de l'alpha en ligne (= math.Clamp), UV = (ou, ov) quand su = sv = 0 (u x 0 + ou = ou) ; memes sommets, meme ordre, memes valeurs
local function Passe(mat, F, nF, U, V, su, sv, ou, ov, r, g, b, AL, ka)
    if ka <= 0.002 or nF == 0 then return end
    render.SetMaterial(mat)
    if ARK_MIROIR_OPTIM == false then
        mesh.Begin(MATERIAL_TRIANGLES, nF / 3)
    else
        F, nF = Quads(F, nF)                         -- 09/12 : liste de quads (voir VersQuads)
        mesh.Begin(MATERIAL_QUADS, nF / 4)
    end
    local uvfixe = su == 0 and sv == 0
    if type(r) == "table" then
        if uvfixe then
            for k = 1, nF do
                local i = F[k]
                MPOS(VP[i])
                MTEX(0, ou, ov)
                local a = AL[i] * ka
                if a < 0 then a = 0 elseif a > 255 then a = 255 end
                MCOL(r[i], g[i], b[i], a)
                MADV()
            end
        else
            for k = 1, nF do
                local i = F[k]
                MPOS(VP[i])
                MTEX(0, U[i] * su + ou, V[i] * sv + ov)
                local a = AL[i] * ka
                if a < 0 then a = 0 elseif a > 255 then a = 255 end
                MCOL(r[i], g[i], b[i], a)
                MADV()
            end
        end
    else
        if uvfixe then
            for k = 1, nF do
                local i = F[k]
                MPOS(VP[i])
                MTEX(0, ou, ov)
                local a = AL[i] * ka
                if a < 0 then a = 0 elseif a > 255 then a = 255 end
                MCOL(r, g, b, a)
                MADV()
            end
        else
            for k = 1, nF do
                local i = F[k]
                MPOS(VP[i])
                MTEX(0, U[i] * su + ou, V[i] * sv + ov)
                local a = AL[i] * ka
                if a < 0 then a = 0 elseif a > 255 then a = 255 end
                MCOL(r, g, b, a)
                MADV()
            end
        end
    end
    mesh.End()
end

-- UV separes du maillage (une fois)
-- 05/12 (optimisation) : + nombre d'indices (nF) ; Halo() retire (calcul fait dans la boucle des sommets du disque / de la couronne)
local function Preparer(m)
    if m.nF then return m end
    m.U, m.V, m.n = {}, {}, #m.UV / 2
    for i = 1, m.n do m.U[i], m.V[i] = m.UV[2 * i - 1], m.UV[2 * i] end
    m.nF = #m.F
    FIXE[m.F] = true                                 -- 09/12 : liste fixe (quads convertis une fois)
    return m
end

local function Hash(i, k)
    local x = math.sin(i * 12.9898 + k * 78.233) * 43758.5453
    return x - math.floor(x)
end

-- m3 : y a-t-il du sol sous (x, y) pres de z ? (cache par case de 24 u, par entite) : nappe / onde coupees au bord du toit
-- 05/12 (optimisation) : requete de trace et resultat RECYCLES (avant : 1 table + 2 Vector + 1 resultat par case nouvelle, jusqu'a
-- plusieurs centaines par image quand les anneaux s'ouvrent) ; meme point trace, meme resultat
-- 05/12 (optimisation) : les tables privees de chaque fonction sont dans un bloc do ... end (limite de 200 locales du fichier)
do
local TRS, TRE, TRO = Vector(), Vector(), {}
local TRQ = { start = TRS, endpos = TRE, mask = MASK_SOLID_BRUSHONLY, output = TRO }
function ENT:SurSol(x, y, z)
    local cache = self.SolCache
    if not cache then cache = {} self.SolCache = cache end
    local cle = math.floor(x / 24) * 100003 + math.floor(y / 24)
    local v = cache[cle]
    if v == nil then
        SETU(TRS, x, y, z + 24)
        SETU(TRE, x, y, z - 40)
        TRO.Hit = nil
        local tr = util.TraceLine(TRQ) or TRO
        v = tr.Hit and 1 or 0
        cache[cle] = v
    end
    return v
end
end
-- 05/12 (optimisation) : cache du sol lu directement dans les boucles (SurSol seulement si la case est nouvelle : meme 1re requete)
local function CacheSol(self)
    local cache = self.SolCache
    if not cache then cache = {} self.SolCache = cache end
    return cache
end

-- anneau a plat (onde de choc, ecume) : 2 bandes, alpha 0 -> a -> 0 ; coupe hors du sol ; fondu pres de la camera ; additif = couleur x a
local NSA = 72
-- 05/12 (optimisation) : cos / sin des NSA + 1 angles precalcules (meme expression) ; les 73 x 3 sommets uniques sont calcules UNE
-- fois, a leur 1re apparition (meme ordre de requetes SurSol), avec un Vector recycle chacun ; plus de tables RAY / ALP / COINS
-- (5 tables par quad) ; memes 4 sommets par quad, meme ordre
local ACO, ASI = {}, {}
for j = 0, NSA do local a_ = j / NSA * 2 * math.pi ACO[j], ASI[j] = math.cos(a_), math.sin(a_) end
local QOI, QOB = { 0, 1, 1, 0 }, { 0, 0, 1, 1 }          -- coins d'un quad : (i, b), (i + 1, b), (i + 1, b + 1), (i, b + 1)
do
local AST, AVX, AVU, AVV, ACR, ACG, ACB, ACA = {}, {}, {}, {}, {}, {}, {}, {}
local ANX = 0
function ENT:Anneau(mat, c, z, r_in, r_out, cr, cg, cb, a, rep, ov, additif, cam)
    if a <= 0.003 or r_out <= r_in then return end
    render.SetMaterial(mat)
    mesh.Begin(MATERIAL_QUADS, NSA * 2)
    local rm = 0.5 * (r_in + r_out)
    ANX = ANX + 1
    local marque = ANX
    local cx, cy, kx, ky = c.x, c.y, cam.x, cam.y
    local cache = CacheSol(self)
    for i = 0, NSA - 1 do
        for b = 1, 2 do
            for m = 1, 4 do
                local j, bb = i + QOI[m], b + QOB[m]
                local cle = j * 3 + bb
                local v = AVX[cle]
                if AST[cle] ~= marque then
                    AST[cle] = marque
                    local r = bb == 1 and r_in or (bb == 2 and rm or r_out)
                    local x, y = cx + ACO[j] * r, cy + ASI[j] * r
                    if not v then v = Vector() AVX[cle] = v end
                    SETU(v, x, y, z)
                    AVU[cle], AVV[cle] = j / NSA * rep, (bb - 1) * 0.5 + ov
                    local dc = sqrt((kx - x) ^ 2 + (ky - y) ^ 2)
                    local s = cache[floor(x / 24) * 100003 + floor(y / 24)]
                    if s == nil then s = self:SurSol(x, y, z) end
                    local al = (bb == 2 and a or 0) * s * Lisse(180, 420, dc)
                    if additif then ACR[cle], ACG[cle], ACB[cle], ACA[cle] = cr * al, cg * al, cb * al, 255
                    else ACR[cle], ACG[cle], ACB[cle], ACA[cle] = cr, cg, cb, 255 * al end
                end
                MPOS(v)
                MTEX(0, AVU[cle], AVV[cle])
                MCOL(ACR[cle], ACG[cle], ACB[cle], ACA[cle])
                MADV()
            end
        end
    end
    mesh.End()
end
end

function ENT:Initialize()
    self.Pret = false
end

function ENT:Draw() end

function ENT:Think()
    local d, c, s = self:GetDepart(), self:GetCible(), self:GetSol()
    local mn = Vector(math.min(d.x, c.x, s.x) - 1000, math.min(d.y, c.y, s.y) - 1000, math.min(d.z, c.z, s.z) - 60)
    local mx = Vector(math.max(d.x, c.x, s.x) + 1000, math.max(d.y, c.y, s.y) + 1000, math.max(d.z, c.z, s.z) + 200)
    self:SetRenderBoundsWS(mn, mx)
    self:SetNextClientThink(CurTime())
    return true
end

-- m4 (relecteur m3b : « preparation longue et plate ») : MONTEE EN TENSION pendant la preparation (1,5 s) : le miroir s'elargit (x1,08),
-- TOURNE de plus en plus vite, son centre s'assombrit, son bord s'allume ; CONTRACTION de 0,15 s (x0,85) juste avant le lacher ;
-- deplacement net vers la cible (0,2-0,4 s) ou il reprend sa taille (x1,1) avant de se deverser.
-- Rend : g (echelle), u (tension 0..1), phi (rotation, rad)
function ENT:Tension(now, t)
    local P = MI.prep
    local u = Lisse(0.6, P, t)                                     -- m8 : charge de 0,6 a 1,2 s
    local g = 1 + 0.08 * u
    if t > P - 0.15 then g = g * (1 - 0.08 * Lisse(P - 0.15, P, t)) end          -- m11 : 0,92 (le ventre fait la charge) ; m4 : 0,85
    local tl, te = self:GetTLache(), self:GetTEcl()
    if tl > 0 and now > tl then
        g = Lerp(Lisse(tl, te, now), 1.08 * 0.92, 1.1)
        u = 1
    end
    -- vitesse de rotation : 0,5 rad/s -> 3,5 rad/s a la fin de la preparation (phi = integrale), puis 3,5 rad/s
    local tp = math.min(t, P)
    -- m11 (« l'animation du miroir tu peux mieux faire ») : rotation LISIBLE des la naissance (2,2 rad/s) qui accelere a 6,8 rad/s
    local phi = 2.2 * tp + 4.6 * tp * tp * tp / (3 * P * P) + 6.8 * math.max(t - P, 0)      -- m8 : 0,8 -> 6,8 rad/s (m6 : 4,3)
    return g, u, phi
end

-- ------------------------------------------------------------------ disque (dessus / dessous bombe)
-- 05/12 (optimisation) : constantes par sommet precalculees une fois par maillage (rn, puissances du dessous, bord, facteurs des
-- ondes) ; ce qui ne depend pas de la face (rotation, UV, ondes, cretes) calcule une fois par image au lieu de 2 ; plus de table
-- « ordre » ; VR / VG / VB (jamais lus par les passes du disque) plus calcules ; alphas constants ; memes expressions, meme ordre
do
local DRN, DQ75, DQ25, DRR, DR2C, DOA, DOB, DRN35, DBORD, DB1, DORN, DORN2, DRN6 = {}, {}, {}, {}, {}, {}, {}, {}, {}, {}, {}, {}, {}
local DW, DCRETE = {}, {}
local DPREP, DPREP_RD
local function PrepDisque(M)
    local Rd = MI.rayon
    if DPREP == M and DPREP_RD == Rd then return end
    DPREP, DPREP_RD = M, Rd
    local P = M.P
    for i = 1, M.n do
        local x, y = P[3 * i - 2], P[3 * i - 1]
        local rn = math.min(math.sqrt(x * x + y * y) / Rd, 1)
        DRN[i] = rn
        local q = math.max(1 - rn * rn, 0.0004)
        DQ75[i], DQ25[i] = q ^ 0.75, q ^ 0.25
        DRR[i] = math.max(math.sqrt(x * x + y * y), 1e-3)
        DR2C[i] = 1 - rn * rn
        DOA[i], DOB[i] = 0.3 + 0.7 * rn, 1 - rn * rn * 0.5
        DRN35[i] = rn * 3.5
        local bord = Lisse(0.42, 0.5, M.V[i])
        DBORD[i], DB1[i] = bord, 1 - bord
        DORN[i], DORN2[i] = 1 - rn, (1 - rn) ^ 2
        DRN6[i] = 0.6 * rn
    end
end
function ENT:DessinerDisque(c, t, k02, ka, te, cam, ten, phi)
    local M = Preparer(E.MIROIR_MAILLAGE.DISQUE)
    PrepDisque(M)
    local s = MI.s_u * k02
    local cp, sp = math.cos(phi), math.sin(phi)
    local n = M.n
    local P = M.P
    Alphas(n)
    -- m11 : VENTRE qui pend pendant la charge puis se creuse encore pendant la coulee (calcule dans DrawTranslucent) ; m3-m10b : 110 u
    -- apres l'eclatement seulement
    local sag = self.Ventre or (te > 0 and 110 * Lisse(0, 0.32, te) or 0)
    local kon = k02 / 1.104
    local epais = MI.epais * (k02 / 1.104)
    local Rd = MI.rayon
    local relief = MI.relief_d
    local cx, cy, cz, kx, ky, kz = c.x, c.y, c.z, cam.x, cam.y, cam.z
    local t16 = 1.6 * t
    local k15 = 0.15 + 0.2 * ten
    local k18 = 0.18 * ten
    local pulse = 0.6 + 0.4 * math.sin(2 * math.pi * (4 + 8 * ten) * t)
    -- partie commune aux 2 faces
    for i = 1, n do
        local x, y = P[3 * i - 2], P[3 * i - 1]
        -- m11 : ONDES CONCENTRIQUES qui partent du centre et filent vers le bord (leger ondule du plan)
        local ond = sin(TAU * (DRN35[i] - t16))
        DW[i] = 7 * kon * ond * DOA[i] * DOB[i]
        local xr, yr = x * cp - y * sp, x * sp + y * cp              -- m4 : le miroir TOURNE (de plus en plus vite)
        PX[i], PY[i] = cx + xr * s, cy + yr * s
        PU[i], PV[i] = 0.5 + xr / Rd * 0.21, 0.5 + yr / Rd * 0.42      -- m10b : V dans [0, 1] (CLAMP_T)
        -- m11 : bord qui s'illumine et PULSE de plus en plus vite avec la charge ; cretes des ondes en anneaux de lumiere qui filent
        DCRETE[i] = mmax(ond, 0) ^ 6 * k15 * DB1[i]
    end
    local dessous_loin = cam.z > c.z
    -- 09/12 (FPS, petits PC) : camera SOUS tout le disque (cas du combat : il plane ~1 000 u au-dessus des cibles) et face proche
    -- opaque (voile = blanc DXT1, alpha 255 x ka, ka = 1) : la face du dessus, dessinee en premier, est entierement repeinte par celle
    -- du dessous (tout rayon qui touche le dessus traverse d'abord le dessous : meme bord, dessus au-dessus du dessous) -> elle n'est
    -- plus dessinee : 4 passes et 40 % des sommets du disque en moins, image identique (harnais miroir/preuve_miroir.py, au pixel).
    -- Borne basse du disque : epaisseur + ventre + ondes (7 x kon) + rides (|z| <= 2,02 cm du maillage).
    local f0 = 1
    if ka >= 1 and not dessous_loin and ARK_MIROIR_OPTIM ~= false
        and kz < cz - (epais + mmax(sag, 0) + 7 * kon + 2.1 * s * relief) - 1 then f0 = 2 end
    for f = f0, 2 do
        local bas = (f == 1) == dessous_loin                 -- dessous loin : dessous puis dessus ; sinon dessus puis dessous
        for i = 1, n do
            local x, y, z = P[3 * i - 2], P[3 * i - 1], P[3 * i]
            local rn = DRN[i]
            local zz = z * s * relief
            local nx, ny, nz = 0, 0, 1
            if bas then
                zz = -epais * DQ75[i] + zz * 0.6
                local pente = 1.5 * epais * rn / (Rd * s * DQ25[i])
                local r_ = DRR[i]
                nx, ny, nz = pente * x / r_, pente * y / r_, -1
                local l = sqrt(nx * nx + ny * ny + nz * nz)
                nx, ny, nz = nx / l, ny / l, nz / l
            end
            zz = zz - sag * DR2C[i]
            zz = zz + DW[i]
            local px, py = PX[i], PY[i]
            local pz = cz + zz
            PZ[i] = pz
            local vx, vy, vz = kx - px, ky - py, kz - pz
            local vl = sqrt(vx * vx + vy * vy + vz * vz) + 1e-3
            local nv = abs((nx * vx + ny * vy + nz * vz) / vl)
            local bord = DBORD[i]
            local br = mmin(0.8 * bord + 0.2 * (1 - nv) ^ 4, 1)
            BR[i] = br
            -- m9 : fond OPAQUE bleu ocean : ombre bleu soutenu au centre -> bleu ocean au bord (m4-m8b : bleu nuit quasi noir) ;
            -- le centre se creuse un peu avec la tension, jamais noir ; volutes plus claires que le fond (reflets bleus)
            -- m10 : corps pc8 (Fresnel : cyan lumineux, cyan clair au bord), un peu plus profond au centre pendant la charge
            local m_ = mmax(1 - nv, DRN6[i]) ^ 1.6                    -- CorpsPC8 en ligne
            local kc = 1 - k18 * DORN[i]
            CR[i], CG[i], CB[i] = (28 + 74 * m_) * kc, (172 + 74 * m_) * kc, (236 + 19 * m_) * kc
            -- bord qui S'ALLUME et PULSE avec la tension (m8)
            AL2[i] = 255 * mmin(0.45 * br ^ 1.6 + ten * bord * pulse + DCRETE[i], 1)
        end
        Caler(n)
        Passe(Mat("voile"), M.F, M.nF, M.U, M.V, 0, 0, 0.5, 0.5, CR, CG, CB, A255, ka)
        -- m10 : volutes pc8 (bleu fonce a coeur cyan, fins traits cyan) au lieu des volutes du requin
        Passe(Mat("pinceau_a"), M.F, M.nF, PU, PV, 1, 1, 0.02 * t, 0, 255, 255, 255, A255, ka)
        Passe(Mat("pinceau_b"), M.F, M.nF, PU, PV, 1.3, 1, -0.03 * t, 0, 255, 255, 255, A255, ka)
        -- m9 : rides du jeu un peu plus visibles (reflets cyan, alpha 255 x 0,09) ; m4 : 0,05
        Passe(Mat("nuage"), M.F, M.nF, M.U, M.V, 1, 10, -t / 5, -t, 255, 255, 255, A009, ka)
        if f == 2 then
            Passe(Mat("voile"), M.F, M.nF, M.U, M.V, 0, 0, 0.5, 0.5, CLAIR[1], CLAIR[2], CLAIR[3], AL2, ka)
            -- halo (0 + 0,2 x BR) x ka, puis m9 (relecteur m8b : « centre teal ») : coeur CYAN lumineux qui monte avec la charge
            -- (additif, centre du disque)
            local k10 = 0.10 + 0.22 * ten
            local k06 = 0.6 + ten
            for i = 1, n do
                local b_ = mmin(BR[i] * k06, 1)
                BR[i] = b_
                local h = (0.0 + 0.2 * b_) * ka
                local h2 = k10 * DORN2[i] * ka
                HR[i], HG[i], HB[i] = HALO[1] * h + HALO[1] * h2, HALO[2] * h + HALO[2] * h2, HALO[3] * h + HALO[3] * h2
            end
            -- 09/12 (FPS) : ka = 0 (rassemblement, avant le claquement) : h et h2 valent 0, halo additif tout noir -> rien a dessiner
            if ka > 0 or ARK_MIROIR_OPTIM == false then
                Passe(Mat("halo"), M.F, M.nF, M.U, M.V, 0, 0, 0.5, 0.5, HR, HG, HB, A255, 1)
            end
        end
    end
end
end

-- ------------------------------------------------------------------ couronne (vagues 1efc_wav03 qui tournent)
local CC = {
    { su1 = 3, v0 = 0, v1 = 0.25 },
    { su1 = 5, v0 = 0.375, v1 = 0.5 },
}
-- 05/12 (optimisation) : plus de table de noms par image ; zn et alpha net (255 x Lisse(M.A)) precalcules par sommet ; constantes
-- d'image sorties de la boucle ; halo (0 + 0,12 x BR x A) x ka calcule dans la boucle des sommets ; alphas constants ; memes valeurs
do
local NOMS_COURONNE = { "COURONNE_A", "COURONNE_B" }
local function PrepCouronne(M)
    if M.pc_zn then return end
    local zn, al = {}, {}
    for i = 1, M.n do
        zn[i] = math.Clamp((M.P[3 * i] + 16.2) / 32.4, 0, 1)
        al[i] = 255 * Lisse(0.12, 0.45, M.A[i])
    end
    M.pc_zn, M.pc_al = zn, al
end
function ENT:DessinerCouronne(c, t, k03, ka, ex, cam, mode, g, phi, cyan)
    cyan = cyan or 0
    if ka <= 0.002 then return end
    local cp, sp = math.cos(phi or 0), math.sin(phi or 0)
    local gerbe = mode == "gerbe"
    local cx, cy, cz, kx, ky, kz = c.x, c.y, c.z, cam.x, cam.y, cam.z
    local rk = self.ReliefK or 1
    local l26 = 26 * (k03 / 1.125)
    local t9 = 9 * t
    local relief = MI.relief_c
    local e160 = (ex - 1) * 160
    for pi = 1, 2 do
        local M = Preparer(E.MIROIR_MAILLAGE[NOMS_COURONNE[pi]])
        PrepCouronne(M)
        local P, n = M.P, M.n
        local A, ZN = M.A, M.pc_zn
        Alphas(n)
        local s = MI.s_u * k03 * ex
        for i = 1, n do
            local x, y, z = P[3 * i - 2], P[3 * i - 1], P[3 * i]
            local px, py, pz
            if gerbe then
                local hh = (z + 16.2) / 32.4
                local sr = MI.s_u * (g.sr0 + g.srk * g.k)
                px, py = cx + x * sr, cy + y * sr
                pz = cz + 2 + hh * g.H + (1 - hh) * g.H * 0.06
            else
                local xr, yr = x * cp - y * sp, x * sp + y * cp          -- m4 : tourne avec le disque
                -- m11 : CRETES qui se soulevent et retombent en roulant le long du bord (sens de rotation) ; couronne qui s'aplatit
                -- quand le miroir se vide (self.ReliefK)
                local ang = math.atan2(yr, xr)
                local leve = l26 * ZN[i] * sin(6 * ang - t9) * rk
                px, py, pz = cx + xr * s, cy + yr * s, cz + z * s * relief * rk + leve - e160
            end
            PX[i], PY[i], PZ[i] = px, py, pz
            local rx, ry = px - cx, py - cy
            local rl = sqrt(rx * rx + ry * ry) + 1e-3
            local vx, vy, vz = kx - px, ky - py, kz - pz
            local vl = sqrt(vx * vx + vy * vy + vz * vz) + 1e-3
            local nv = abs((rx * vx + ry * vy) / (rl * vl))
            local fres = (1 - nv) ^ 1.5
            local kk = 0.85 + 0.15 * fres
            -- m5 (relecteur m4b : « rabats gris, aluminium froisse ») : couronne teintee bleu / cyan
            local vr = 255 * kk                                -- m10 : texture en palette pc8 (m9 : 215, 240, 255)
            if cyan > 0 then                                   -- m6 : fondu CYAN quand il se referme (jamais gris)
                VR[i], VG[i], VB[i] = vr + (CLAIR[1] - vr) * cyan, vr + (CLAIR[2] - vr) * cyan, vr + (CLAIR[3] - vr) * cyan
            else
                VR[i], VG[i], VB[i] = vr, vr, vr
            end
            -- m3b (banc m3_k1 : la gerbe retombait en BANDE qui flotte) : au sol, la gerbe est pleine a sa base
            if gerbe then
                AL1[i] = 255 * Lisse(0.12, 0.45, math.max(A[i], 1 - 1.6 * (z + 16.2) / 32.4))
                AL1[i] = AL1[i] * self:SurSol(px, py, cz)           -- m4 : coupee la ou il n'y a pas de sol
            end
            local b_ = fres * A[i]
            BR[i] = b_
            local h = (0 + 0.12 * b_) * ka
            HR[i], HG[i], HB[i] = HALO[1] * h, HALO[2] * h, HALO[3] * h
        end
        -- m3 : alpha NET (pas de fondu gris) : le jeu fond la couronne a ses bords (alpha de sommet) ; on le durcit (precalcule)
        local AL = gerbe and AL1 or M.pc_al
        local cc = CC[pi]
        -- m11 : vagues qui ROULENT 3 x plus vite (Storm : 2 tours de texture en 5 s, couches en sens contraires)
        local u0 = gerbe and 0.8 * g.tI or 1.2 * t
        local u1 = gerbe and -0.5 * g.tI or -0.5 * t
        -- m6 : bord NET ($alphatest : plus de franges grises) ; translucide seulement pendant le fondu cyan de fermeture
        local mc = cyan > 0 and Mat("couronne") or Mat("couronne_net")
        Caler(n)
        Passe(mc, M.F, M.nF, M.U, M.V, 3, 0.125, u0, cc.v0, VR, VG, VB, AL, ka)
        Passe(mc, M.F, M.nF, M.U, M.V, cc.su1, 0.125, u1, cc.v1, VR, VG, VB, AL, ka * 0.85)
        Passe(Mat("couronne_halo"), M.F, M.nF, M.U, M.V, 3, 0.125, u0, cc.v0, HR, HG, HB, A255, 1)
    end
end
end

-- ------------------------------------------------------------------ colonne : EAU QUI TOMBE, droite, au diametre du miroir (m3)
-- ------------------------------------------------------------------ m5 (relecteur m4b 5/10, RELECTURE_M4B.md)
-- 1. plus jamais de « couvercle » : le miroir reste ouvert (il se vide) jusqu'a ce que la QUEUE de l'eau l'ait quitte ; la queue est
--    EFFILEE, dechiquetee, ecumeuse et tombe jusqu'au sol ; puis le miroir ECLATE (fin _e1 du jeu : eclats d'eau, embruns) ;
-- 2. explosion = sommet : mur de gerbe 1 150 u (au moins la hauteur de la colonne), ~3 R de large, monte en 0,18 s, tenu jusqu'a 0,6 s,
--    s'effondre ; vague circulaire qui court au sol ; ecume blanche par touches sur les cretes ;
-- 3. gouttes 3D a forte gravite, 0,6 s de vie au plus, qui RETRECISSENT (jamais de fondu gris) ; 4. plus d'anneau de halo ;
-- 5. texture de gerbe fine (miroir_gerbe, 1 024 x 2 048) ; 6. flaque foncee plus grande ; 7. front de chute BOMBE + jet d'ecume en
-- avant, stries plus rapides ; 8. bord de colonne = liseré cyan lumineux fin ; 9. montee d'eau du lanceur au miroir a sa naissance.
-- ------------------------------------------------------------------ m6 (relecteur m5b 5,5/10, RELECTURE_M5B.md)
-- fin : le miroir se REFERME (couronne qui se retracte au centre) avec un fondu CYAN, plus d'eclats dans le ciel ; la gerbe retombe en
-- vague qui S'ETALE en flaque puis s'efface ; impact : flash blanc-cyan LOCAL de 2 images, anneau d'ecume a 2 x la largeur, gerbe
-- lancee des l'image du contact, secousse de la camera du banc ; preparation : spirale d'eau fine, miroir qui nait bas et monte en
-- grandissant et en tournant, ~0,5 s de charge ; transfert : TRAINEE d'eau derriere le miroir ; front : langues d'eau arrondies a
-- bord lumineux, gouttes bleu fonce a reflet cyan ; colonne : texture de STRIES verticales (miroir_filets) a vitesse constante, flancs
-- qui ondulent, embruns au pied ; plus de dalles blanches (cretes fines) ; bords nets ($alphatest) sur la couronne et la gerbe.
local NS = 40
local UCOL, VCOL = {}, {}
local LUM = Vector(0.3, 0.2, 1):GetNormalized()

-- m9b : crete en boules retiree (ballons au banc m9_k1). m9 (Toshi sur m8b : « du [...] partout » ; relecteur : « avions en papier ») : gouttes RONDES lisses (ellipsoides en larme a 6 x 5
-- facettes, eclairage LISSE par sommet, plus d'octaedres a facettes) : tete en demi-sphere, queue effilee si la goutte est etiree ;
-- corps bleu ocean, reflet cyan au soleil, BORD cyan lumineux (Fresnel). gen(i) -> p, d, taille, lg, r, g, b, ech
local GSEG, GRING = 6, 5
local GCO, GSI = {}, {}
for j = 0, GSEG do GCO[j], GSI[j] = math.cos(j / GSEG * 2 * math.pi), math.sin(j / GSEG * 2 * math.pi) end
local GR_, GG_, GB_ = {}, {}, {}
-- 05/12 (optimisation) : le generateur gen(i, ...) rend des NOMBRES (px, py, pz, dx, dy, dz, taille, lg, r, g, b, ech) et recoit ses
-- parametres en arguments : plus de fermeture par appel, plus de Vector par goutte (avant : 2 a 5 + 1 table par quad) ; profil des
-- anneaux (queue / tete) precalcule ; produits vectoriels et normalisation en nombres (memes formules) ; un Vector recycle par sommet
-- (42 SetUnpacked par goutte au lieu de 120) ; une goutte d'echelle 0 (ses 42 sommets au MEME point : aire nulle, aucun pixel)
-- n'est plus emise, et mesh.Begin compte les gouttes vivantes (rien si aucune)
local Gouttes3D
do
local GTA, GQA, GQR, GNA, GNR = {}, {}, {}, {}, {}
for k = 0, GRING do
    local f = k / GRING
    if f < 0.5 then                                        -- queue : de -lg a 0, rayon qui gonfle
        local q = f / 0.5
        GTA[k], GQA[k], GQR[k], GNA[k] = true, 1 - q, q ^ 0.7, -0.35 * (1 - q)
    else                                                   -- tete : demi-sphere
        local q = (f - 0.5) / 0.5 * math.pi / 2
        GTA[k], GQA[k], GQR[k], GNA[k] = false, math.sin(q), math.cos(q), math.sin(q)
    end
    GNR[k] = math.sqrt(math.max(1 - GNA[k] * GNA[k], 0))
end
local GV = {}
for idx = 1, (GRING + 1) * (GSEG + 1) do GV[idx] = Vector() end
local GQO = { 0, 1, GSEG + 2, GSEG + 1 }                   -- coins d'un quad : a, a + 1, a + GSEG + 2, a + GSEG + 1
local LX, LY, LZ = LUM.x, LUM.y, LUM.z
local DGX, DGY, DGZ, DDX, DDY, DDZ, DTA, DLG, DCR, DCG, DCB, DEC = {}, {}, {}, {}, {}, {}, {}, {}, {}, {}, {}, {}
function Gouttes3D(n, gen, ...)
    local cam = EyePos()
    local kx, ky, kz = cam.x, cam.y, cam.z
    render.SetMaterial(Mat("voile"))
    local vivantes = 0
    for i = 1, n do
        local px, py, pz, dx, dy, dz, taille, lg, cr, cg, cb, ech = gen(i, ...)
        DGX[i], DGY[i], DGZ[i], DDX[i], DDY[i], DDZ[i], DTA[i], DLG[i], DCR[i], DCG[i], DCB[i], DEC[i] =
            px, py, pz, dx, dy, dz, taille, lg, cr, cg, cb, ech
        if ech ~= 0 then vivantes = vivantes + 1 end
    end
    if vivantes == 0 then return end
    mesh.Begin(MATERIAL_QUADS, vivantes * GSEG * GRING)
    for i = 1, n do
        local ech = DEC[i]
        if ech ~= 0 then
            local px, py, pz, dx, dy, dz = DGX[i], DGY[i], DGZ[i], DDX[i], DDY[i], DDZ[i]
            local cr, cg, cb = DCR[i], DCG[i], DCB[i]
            local taille, lg = DTA[i] * ech, mmax(DLG[i], 1) * ech
            -- s1 = d x (0, 0, 1) normalise (vertical : (1, 0, 0)) ; s2 = s1 x d
            local s1x, s1y, s1z = dy * 1 - dz * 0, dz * 0 - dx * 1, dx * 0 - dy * 0
            if s1x * s1x + s1y * s1y + s1z * s1z < 1e-4 then s1x, s1y, s1z = 1, 0, 0 end
            local l1 = sqrt(s1x * s1x + s1y * s1y + s1z * s1z)
            if l1 > 0 then s1x, s1y, s1z = s1x / l1, s1y / l1, s1z / l1 end
            local s2x, s2y, s2z = s1y * dz - s1z * dy, s1z * dx - s1x * dz, s1x * dy - s1y * dx
            local vx, vy, vz = kx - px, ky - py, kz - pz
            local vl = sqrt(vx * vx + vy * vy + vz * vz) + 1e-3
            vx, vy, vz = vx / vl, vy / vl, vz / vl
            -- anneaux de la queue (k = 0, pointe) a la tete (k = GRING, pole) : profil en larme
            local idx = 0
            for k = 0, GRING do
                local ax, rr
                if GTA[k] then ax, rr = -lg * GQA[k], taille * GQR[k]
                else ax, rr = taille * GQA[k], taille * GQR[k] end
                local nax, nrad = GNA[k], GNR[k]
                for j = 0, GSEG do
                    idx = idx + 1
                    local ux = s1x * GCO[j] + s2x * GSI[j]
                    local uy = s1y * GCO[j] + s2y * GSI[j]
                    local uz = s1z * GCO[j] + s2z * GSI[j]
                    SETU(GV[idx], px + dx * ax + ux * rr, py + dy * ax + uy * rr, pz + dz * ax + uz * rr)
                    local nx, ny, nz = ux * nrad + dx * nax, uy * nrad + dy * nax, uz * nrad + dz * nax
                    local dl = mmax(nx * LX + ny * LY + nz * LZ, 0)
                    local l = 0.62 + 0.38 * dl
                    local spec = mmax(dl - 0.8, 0) / 0.2 * 0.7
                    local rim = (1 - abs(nx * vx + ny * vy + nz * vz)) ^ 2 * 0.65
                    local kc = mmin(spec + rim, 1)
                    GR_[idx] = cr * l * (1 - kc) + CLAIR[1] * kc
                    GG_[idx] = cg * l * (1 - kc) + CLAIR[2] * kc
                    GB_[idx] = cb * l * (1 - kc) + CLAIR[3] * kc
                end
            end
            for k = 0, GRING - 1 do
                for j = 0, GSEG - 1 do
                    local a_ = k * (GSEG + 1) + j + 1
                    for m = 1, 4 do
                        local q = a_ + GQO[m]
                        MPOS(GV[q])
                        MTEX(0, 0.5, 0.5)
                        MCOL(GR_[q], GG_[q], GB_[q], 255)
                        MADV()
                    end
                end
            end
        end
    end
    mesh.End()
end
end

-- gerbe de gouttes RONDES depuis un anneau ; vie 0,4 s, gravite 3 600 u/s2 (au sol vite, jamais suspendues dans le ciel)
-- m9 : gouttes rondes (peu etirees), taille reglable (t0, tk), bleu ocean a reflet cyan, 8 % d'ecume cyan pale (plus de blanc)
-- 05/12 (optimisation) : generateur sans fermeture ni Vector (memes formules)
local function GenGerbe(i, cx, cy, cz, R, tau0, etal, vh0, vh1, vz0, vz1, graine, t0, tk, vie)
    local tau = tau0 - etal * Hash(i, graine + 7)
    local a = 2 * math.pi * Hash(i, graine + 1)
    local co, si = cos(a), sin(a)
    local r0 = R * (0.85 + 0.3 * Hash(i, graine + 2))
    local vh = vh0 + (vh1 - vh0) * Hash(i, graine + 3)
    local vz = vz0 + (vz1 - vz0) * Hash(i, graine + 4)
    local tp = math.Clamp(tau, 0, vie)
    local rr = r0 + vh * tp
    local z = cz + 15 + vz * tp - 1800 * tp * tp
    local ech = (tau > 0 and tau < vie and z > cz) and (1 - Lisse(vie * 0.7, vie, tau)) or 0
    local dx, dy, dz = co * vh, si * vh, vz - 3600 * tp
    local dl = sqrt(dx * dx + dy * dy + dz * dz)
    local dm = mmax(dl, 1e-3)
    dx, dy, dz = dx / dm, dy / dm, dz / dm
    local taille = t0 + tk * Hash(i, graine + 6)
    local cr, cg, cb = CORPS2[1], CORPS2[2], CORPS2[3]
    if Hash(i, graine + 5) < 0.08 then cr, cg, cb = ECUME_C[1], ECUME_C[2], ECUME_C[3] end
    return cx + co * rr, cy + si * rr, z, dx, dy, dz, taille, taille * (1.2 + mmin(dl / 900, 1.6)), cr, cg, cb, ech
end
local function Gerbe3D(n, c, R, tau0, etal, vh0, vh1, vz0, vz1, graine, t0, tk, vie)
    t0, tk, vie = t0 or 4, tk or 5, vie or 0.4
    Gouttes3D(n, GenGerbe, c.x, c.y, c.z, R, tau0, etal, vh0, vh1, vz0, vz1, graine, t0, tk, vie)
end

-- tube le long d'une polyligne (pts : liste de {x, y, z, rayon}), section a NT cotes
-- 05/12 (optimisation) : points dans les tableaux recycles TX, TY, TZ, TR (1..n ; avant : une table par point), cos / sin de la
-- section et liste d'indices en cache par (n, NT) ; couleur blanche des filets passee en nombres ; memes sommets, meme ordre
local TX, TY, TZ, TR = {}, {}, {}, {}
local Tube
do
local TUBE_CS, TUBE_F = {}, {}
function Tube(n, NT, vitesse, t)
    local idx = 0
    if n < 2 then return end
    local cs = TUBE_CS[NT]
    if not cs then
        cs = { {}, {}, {} }
        for i = 0, NT do
            local a = i / NT * 2 * math.pi
            local ca, sa = math.cos(a), math.sin(a)
            cs[1][i], cs[2][i], cs[3][i] = ca, sa, 255 * 0.5 * math.abs(sa) ^ 6
        end
        TUBE_CS[NT] = cs
    end
    local CA, SA, A2 = cs[1], cs[2], cs[3]
    for k = 1, n do
        local q, o = mmin(k + 1, n), mmax(k - 1, 1)
        local tx, ty, tz = TX[q] - TX[o], TY[q] - TY[o], TZ[q] - TZ[o]
        local tl = sqrt(tx * tx + ty * ty + tz * tz) + 1e-3
        tx, ty, tz = tx / tl, ty / tl, tz / tl
        local ax, ay, az = 0, 0, 1
        if abs(tz) > 0.9 then ax, ay, az = 1, 0, 0 end
        local ux, uy, uz = ty * az - tz * ay, tz * ax - tx * az, tx * ay - ty * ax
        local ul = sqrt(ux * ux + uy * uy + uz * uz) + 1e-3
        ux, uy, uz = ux / ul, uy / ul, uz / ul
        local vx, vy, vz = ty * uz - tz * uy, tz * ux - tx * uz, tx * uy - ty * ux
        local px, py, pz, pr = TX[k], TY[k], TZ[k], TR[k]
        local vk = k / n * 2
        for i = 0, NT do
            idx = idx + 1
            local ca, sa = CA[i], SA[i]
            PX[idx] = px + (ux * ca + vx * sa) * pr
            PY[idx] = py + (uy * ca + vy * sa) * pr
            PZ[idx] = pz + (uz * ca + vz * sa) * pr
            UCOL[idx], VCOL[idx] = i / NT, vk
            AL2[idx] = A2[i]
        end
    end
    local cle = n * 100 + NT
    local F = TUBE_F[cle]
    if not F then
        F = {}
        for k = 0, n - 2 do
            for i = 0, NT - 1 do
                local a = k * (NT + 1) + i + 1
                F[#F + 1] = a F[#F + 1] = a + 1 F[#F + 1] = a + NT + 2
                F[#F + 1] = a F[#F + 1] = a + NT + 2 F[#F + 1] = a + NT + 1
            end
        end
        TUBE_F[cle] = F
        FIXE[F] = true                               -- 09/12 : liste fixe (quads convertis une fois)
    end
    Alphas(idx)
    Caler(idx)
    Passe(Mat("voile"), F, #F, UCOL, VCOL, 0, 0, 0.5, 0.5, OMBRE[1], OMBRE[2], OMBRE[3], A255, 1)
    Passe(Mat("filets"), F, #F, UCOL, VCOL, 1, 1, 0, -vitesse * t, 255, 255, 255, A255, 1)
    Passe(Mat("voile"), F, #F, UCOL, VCOL, 0, 0, 0.5, 0.5, CLAIR[1], CLAIR[2], CLAIR[3], AL2, 1)
end
end

-- ------------------------------------------------------------------ colonne : eau qui tombe (stries), droite, au diametre du miroir
-- 05/12 (optimisation) : angles, UV et Hash par tranche precalcules (memes expressions) ; anneaux sans tables ; test de face avant
-- fait une fois par tranche (il ne depend pas de l'anneau) ; liste d'indices et Fresnel en tableaux recycles ; coques du halo calees
-- directement dans les Vector de sommet (plus de copies SX / SY) ; puissances calculees une fois ; generateurs de gouttes sans
-- fermeture ; camera lointaine des anneaux d'ecume dans un Vector recycle ; memes sommets, meme ordre, memes valeurs
do
local CTH, CCO, CSI, CU3, CPV = {}, {}, {}, {}, {}
for i = 0, NS do
    local th = i / NS * 2 * math.pi
    CTH[i], CCO[i], CSI[i] = th, math.cos(th), math.sin(th)
    CU3[i], CPV[i] = i / NS * 3, 0.1 + 0.8 * i / NS
end
local CMCO, CMSI = {}, {}                                  -- milieux des faces (test de face avant)
for i = 0, NS - 1 do local th = (i + 0.5) / NS * 2 * math.pi CMCO[i], CMSI[i] = math.cos(th), math.sin(th) end
local CH9, CH3, CH4, CH14 = {}, {}, {}, {}
for ii = 0, NS - 1 do
    CH9[ii], CH3[ii] = 25 * Hash(ii, 9), 130 * Hash(ii, 3) ^ 1.5
    CH4[ii], CH14[ii] = 0.97 - 0.06 * Hash(ii, 4), 0.97 - 0.06 * Hash(ii, 14)
end
local CF, CVIS, CS61, FRc, FR4 = {}, {}, {}, {}, {}
local CAMLOIN = Vector()
local function GenEmbruns(i, tf, kx, ky, kz)
    local ph = (tf * 3.2 + Hash(i, 101)) % 1
    local a = 2 * math.pi * Hash(i, 102)
    local rr = 30 + 230 * Hash(i, 103)
    local z = kz + 260 - 520 * ph
    return kx + cos(a) * rr, ky + sin(a) * rr, z, 0, 0, -1, 1.5 + 1.5 * Hash(i, 104),
        25 + 25 * Hash(i, 105), CORPS2[1], CORPS2[2], CORPS2[3], 1
end
local function GenRideaux(i, tf, cx, cy, Rc, zh, solz)
    local ph = (tf * 5 + Hash(i, 1)) % 1
    local a = 2 * math.pi * Hash(i, 2)
    local rr = Rc * (0.75 + 0.25 * Hash(i, 3))
    local z = mmax(zh - 60 - 200 * ph, solz + 4)
    return cx + cos(a) * rr, cy + sin(a) * rr, z, 0, 0, -1, 5 + 4 * Hash(i, 4), 30 + 20 * Hash(i, 5),
        CORPS2[1], CORPS2[2], CORPS2[3], (1 - ph) * Lisse(0, 0.04, tf)
end
function ENT:DessinerColonne(c, zt, zh, h0, Rc, tf, cam, tI, flash)
    -- m7 (relecteur m6b : « manchon », « cloche / meduse ») : BORDS PARALLELES (plus de bourrelet ni d'ondulation qui evase), FRONT en
    -- rideaux effiloches (bandes de longueurs differentes) et gouttes ; le haut reste SOUDE sous le miroir jusqu'a la fin du deversement
    local L = zt - zh
    if L < 4 then return end
    local sol = self:GetSol()
    local solz = sol.z
    local detache = zt < h0 - 5
    -- anneaux : k = 1 .. NZ + 1 (z0 = zt - L x (k - 1) / NZ), NZ + 2 = debut des rideaux (zh), NZ + 3 = bout des rideaux (zh, descendu
    -- par tranche)
    local NZ = 10
    local nr = NZ + 3
    local idx = 0
    local cx, cy, kx, ky = c.x, c.y, cam.x, cam.y
    local tf14, tf9, tf47, tf11 = 14 * tf, 9 * tf, 47 * tf, 11 * tf
    for i = 0, NS do CS61[i] = 0.008 * sin(61 * tf - CTH[i] * 5) end
    for k = 1, nr do
        local z0, rid
        if k <= NZ + 1 then z0, rid = zt - L * (k - 1) / NZ, 0
        else z0, rid = zh, k - NZ - 1 end
        local z110, z70, z35 = z0 / 110, z0 / 70, z0 / 35
        -- m8 : base EPAISSIE la ou l'eau s'ecrase ; m11 (PRESSION) : jet qui se RESSERRE sous le miroir (x0,92) puis s'EVASE en bas
        local f1 = 1 + 0.04 * Lisse(120, 0, z0 - solz)
        local f2 = 0.92 + 0.08 * Lisse(0, 260, h0 - z0)
        local f3 = 1 + 0.08 * Lisse(260, 0, z0 - solz)
        local haut = detache and k == 1
        for i = 0, NS do
            idx = idx + 1
            local ii = i % NS
            local th = CTH[i]
            local co, si = CCO[i], CSI[i]
            -- m8 : bords qui ONDULENT (ondes qui descendent)
            -- m9 (relecteur m8b : « flancs en saucisse ») : ondulation 2 x plus faible, base a peine epaissie (+4 % ; m8 : +12 %)
            local z, r = z0, Rc * (1 + 0.012 * sin(4 * th + z110 + tf14) + 0.008 * sin(7 * th - z70 + tf9))
            r = r * f1
            r = r * f2 * f3
            -- m11 : flancs qui VIBRENT (haute frequence)
            r = r * (1 + 0.012 * sin(tf47 + th * 9 + z35) + CS61[i])
            local lum = 0
            if rid == 1 then z = z - CH9[ii] end
            if rid == 2 then
                -- rideaux effiloches : chaque tranche pend de 40 a 170 u, qui bougent
                z = z - 40 - CH3[ii] - 20 * sin(tf11 + ii * 2.1)
                r = r * CH4[ii]
                lum = 0.7
            end
            if haut then
                -- m7c (« goulot ») : plus de queue effilee ; le HAUT qui tombe est une frange effilochee comme le front (bandes de
                -- 40 a 170 u qui trainent vers le haut), rayon plein
                -- m11 (relecteur m10b : « pics de glace ») : haut qui s'effondre en LOBES ARRONDIS qui ondulent (plus de pointes)
                z = z + 35 + 45 * (0.5 + 0.5 * sin(3 * th + tf9)) + 20 * (0.5 + 0.5 * sin(7 * th - 13 * tf))
                r = r * CH14[ii]
                lum = 0                                        -- m8 : haut SOMBRE (plus de cyan pale)
            end
            local px, py = cx + co * r, cy + si * r
            PX[idx], PY[idx], PZ[idx] = px, py, z
            UCOL[idx] = CU3[i]
            VCOL[idx] = (h0 - z) / 600
            local vx, vy = kx - px, ky - py
            local vl = sqrt(vx * vx + vy * vy) + 1e-3
            local w = 1 - abs((co * vx + si * vy) / vl)       -- m10 : Fresnel brut (corps et halo pc8)
            local br = mmax(w ^ 3, lum)
            BR[idx] = br
            FRc[idx], FR4[idx] = w, w ^ 4
            PU[idx], PV[idx] = (h0 - z) / 7000, CPV[i]     -- m11 : volutes ETIREES le long de la chute (traînees) ; m10b : / 2130 ; m10b : textures pc8 en CLAMP_T : defilement sur U (qui boucle), V dans [0, 1]
            -- m8 : plus de flash sur la colonne (opaque et foncee a chaque image) ; m10 : CORPS pc8 (CorpsPC8 du Fresnel, en ligne)
            local m_ = w ^ 1.6
            VR[idx], VG[idx], VB[idx] = 28 + 74 * m_, 172 + 74 * m_, 236 + 19 * m_
            AL2[idx] = 255 * 0.6 * br ^ 2
        end
    end
    -- m11 (Toshi : « et a l interieur sa donne quoi aussi ») : camera DANS la colonne -> toutes les faces (interieur), sinon faces
    -- avant seulement (m8b : pas de couture claire vue du dehors)
    local dcx, dcy = cam.x - c.x, cam.y - c.y
    local dedans = dcx * dcx + dcy * dcy < (Rc * 0.97) ^ 2 and cam.z < zt and cam.z > math.max(zh, sol.z) - 40
    self.Dedans = dedans
    for i = 0, NS - 1 do
        local co, si = CMCO[i], CMSI[i]
        local d = (kx - cx - co * Rc) * co + (ky - cy - si * Rc) * si
        CVIS[i] = d > 0 or dedans                                        -- m8b : plus de faces arriere en haut (couture claire au banc m8_k1)
    end
    local nF = 0
    local F = CF
    for k = 1, nr - 1 do
        for i = 0, NS - 1 do
            if CVIS[i] then
                local a = (k - 1) * (NS + 1) + i + 1
                local b, cc, dd = a + 1, a + NS + 2, a + NS + 1
                F[nF + 1], F[nF + 2], F[nF + 3], F[nF + 4], F[nF + 5], F[nF + 6] = a, b, cc, a, cc, dd
                nF = nF + 6
            end
        end
    end
    if nF == 0 then return end
    Alphas(idx)
    Caler(idx)
    -- m8 (« tartan fige ») : stries lisses (texture refaite) qui descendent 2 x plus vite, volutes plus marquees et 4 x plus rapides,
    -- filets d'ecume qui descendent
    -- m10 (Toshi : couleurs du Suiton bas rang = bulle pc8) : CORPS pc8 OPAQUE (Fresnel par sommet), stries qui tombent par-dessus,
    -- VOLUTES pc8 4K (pinceau_a bleu fonce a coeur cyan, pinceau_b fins traits) qui COULENT vers le bas, bord cyan, HALO en 2 coques
    -- additives un peu plus larges (comme la bulle), 2 petits reflets de lumiere fixe
    Passe(Mat("voile"), F, nF, UCOL, VCOL, 0, 0, 0.5, 0.5, VR, VG, VB, A255, 1)
    -- m11 (PRESSION) : stries et volutes qui defilent ~2,5 x plus vite qu'en m10b (filets 6 -> 15, pinceau_a 0,7 -> 1,9, b 1 -> 2,6)
    Passe(Mat("filets"), F, nF, UCOL, VCOL, 1, 1, 0, -15 * tf, 255, 255, 255, A102, 1)
    -- m11 (relecteur m10b : volutes en SPIRALE a 30-40 deg) : volutes etirees ~3 x le long de la chute (U / 7 000 u) : traits quasi
    -- VERTICAUX ; defilement ~3 400 u/s vers le bas (pression)
    Passe(Mat("pinceau_a"), F, nF, PU, PV, 1, 1, -0.5 * tf, 0, 255, 255, 255, A255, 1)
    Passe(Mat("pinceau_b"), F, nF, PU, PV, 1.4, 1, 0.3 - 0.7 * tf, 0, 255, 255, 255, A255, 1)
    Passe(Mat("voile"), F, nF, UCOL, VCOL, 0, 0, 0.5, 0.5, CLAIR[1], CLAIR[2], CLAIR[3], AL2, 1)
    -- halo pc8 : 2 coques additives (x1,045 / x1,1), lumineuses seulement pres de la silhouette
    for sh = 1, 2 do
        local e_, kh = sh == 1 and 1.045 or 1.1, sh == 1 and 0.9 or 0.45
        for i = 1, idx do
            SETU(VP[i], cx + (PX[i] - cx) * e_, cy + (PY[i] - cy) * e_, PZ[i])
            local k = FR4[i] * kh
            HR[i], HG[i], HB[i] = HALO[1] * k, HALO[2] * k, HALO[3] * k
        end
        Passe(Mat("halo"), F, nF, UCOL, VCOL, 0, 0, 0.5, 0.5, HR, HG, HB, A255, 1)
    end
    if dedans or (flash or 0) > 0.01 then Caler(idx) end          -- sommets de base pour les passes suivantes
    if dedans then
        -- interieur : LUMIERE CYAN qui tombe d'en haut (additif, plus fort pres du miroir)
        for i = 1, idx do
            local k = 0.45 * Lisse(zh, zt, PZ[i]) ^ 1.5
            HR[i], HG[i], HB[i] = HALO[1] * k, HALO[2] * k, HALO[3] * k
        end
        Passe(Mat("halo"), F, nF, UCOL, VCOL, 0, 0, 0.5, 0.5, HR, HG, HB, A255, 1)
        -- embruns et gouttes qui tombent tres vite autour de la camera
        Gouttes3D(40, GenEmbruns, tf, cam.x, cam.y, cam.z)
        -- ecume qui BOUILLONNE au sol (anneaux qui naissent et s'ouvrent)
        SETU(CAMLOIN, c.x + 99999, c.y, c.z)
        for k = 0, 4 do
            local ph = (tf * 1.7 + k / 5) % 1
            local r0 = Rc * (0.1 + 0.85 * ph)
            self:Anneau(Mat("voile"), c, sol.z + 4 + k * 0.3, r0, r0 + 40 + 30 * ph, 150, 235, 255, 0.85 * (1 - ph), 1, 0, false,
                CAMLOIN)
        end
        E.MiroirDedans = CurTime()
    end
    -- reflets de lumiere fixe (pc8) poses a plat sur le flanc, au point de reflet
    local zr = 0.5 * (zt + math.max(zh, sol.z))
    if false then                                      -- m11 (relecteur m10b : « deux taches blanches fixes ») : reflets retires
        for _, L in ipairs({ { 0.3, 0.2, 0.14, 0.85 }, { -0.6, 0.45, 0.08, 0.6 } }) do
            local hx, hy = L[1] + (cam.x - c.x), L[2] + (cam.y - c.y)
            local hl = math.sqrt(hx * hx + hy * hy) + 1e-3
            hx, hy = hx / hl, hy / hl
            local n_ = Vector(hx, hy, 0)
            local taille = Rc * L[3] * 2
            render.SetMaterial(Mat("reflet3d"))
            render.DrawQuadEasy(Vector(c.x + hx * Rc * 1.012, c.y + hy * Rc * 1.012, zr + 120 * L[1]), n_, taille * 0.55, taille * 1.6,
                Color(190, 245, 255, math.floor(255 * L[4])), 0)
        end
    end
    if (flash or 0) > 0.01 then                            -- m7b : flash « cel » additif sur la colonne
        for i = 1, idx do HR[i], HG[i], HB[i] = CLAIR[1] * flash, CLAIR[2] * flash, CLAIR[3] * flash end
        Passe(Mat("halo"), F, nF, UCOL, VCOL, 0, 0, 0.5, 0.5, HR, HG, HB, A255, 1)
    end
    -- gouttes sous les rideaux (bleu fonce, reflet cyan), etirees vers le bas
    if zh > sol.z + 20 then
        Gouttes3D(30, GenRideaux, tf, c.x, c.y, Rc, zh, sol.z)       -- 05/12 (optimisation) : generateur sans fermeture
    elseif tI > 0 and tI < MI.queue_imp + 0.3 then
        Gerbe3D(20, sol, Rc * 1.0, (tI * 3) % 0.4, 0.35, 250, 650, 300, 800, 70, 4, 4)
    end
end
end

-- ------------------------------------------------------------------ naissance : SPIRALE d'eau fine du lanceur au miroir (m6)
function ENT:DessinerMontee(t, cam)
    if t > 0.55 then return end
    local d = self:GetDepart()
    local zb = d.z - MI.haut + 40
    local zc = self:Centre(CurTime()).z - 20
    local h = (zc - zb) * Lisse(0, 0.25, t)
    local ep = 9 * (1 - Lisse(0.25, 0.55, t))
    if h < 10 or ep < 0.5 then return end
    for k = 0, 30 do                                           -- 05/12 (optimisation) : points dans TX, TY, TZ, TR (plus de tables)
        local f = k / 30
        local a = f * 4 * math.pi + 6 * t
        local rr = 30 + 25 * f
        TX[k + 1], TY[k + 1], TZ[k + 1], TR[k + 1] = d.x + math.cos(a) * rr, d.y + math.sin(a) * rr, zb + h * f,
            ep * (0.5 + 0.5 * math.sin(math.pi * f) + 0.3)
    end
    Tube(31, 6, -2, t)
end

-- ------------------------------------------------------------------ transfert : TRAINEE d'eau derriere le miroir (m6)
function ENT:DessinerTrainee(now)
    local tl, te = self:GetTLache(), self:GetTEcl()
    if tl <= 0 or now < tl or now > te + 0.25 then return end
    local fin = 1 - Lisse(te, te + 0.25, now)
    for k = 0, 14 do                                           -- 05/12 (optimisation) : points dans TX, TY, TZ, TR (plus de tables)
        local tk = math.max(now - k * 0.03, tl)                -- m6b : trainee plus longue et plus epaisse (110 u : simple pointe)
        local p = self:Centre(tk)
        local r = 190 * (1 - k / 14) ^ 0.9 * fin + 1
        TX[k + 1], TY[k + 1], TZ[k + 1], TR[k + 1] = p.x, p.y, p.z - 25, r
    end
    if TX[1] == TX[15] and TY[1] == TY[15] then return end
    Tube(15, 10, 3, now)
end

-- ------------------------------------------------------------------ flaque : la gerbe retombee qui S'ETALE, foncee, puis s'efface
-- 05/12 (optimisation) : UV des volutes et alphas de bord (255 x Lisse) precalcules par sommet (par rayon du disque) ; cache du sol lu
-- en ligne (meme ordre de requetes) ; VR / VG / VB (jamais lus ici) plus ecrits ; memes valeurs
do
local FPU, FPV, FA1, FA2 = {}, {}, {}, {}
local FL2, NFL2 = {}, 0
local FPREP, FPREP_RD
local function PrepFlaque(M)
    local Rd = MI.rayon
    if FPREP == M and FPREP_RD == Rd then return end
    FPREP, FPREP_RD = M, Rd
    for i = 1, M.n do
        local x, y = M.P[3 * i - 2], M.P[3 * i - 1]
        local bord = Lisse(0.40, 0.48, M.V[i])
        FPU[i], FPV[i] = 0.5 + x / Rd * 0.21, 0.5 + y / Rd * 0.42
        FA1[i] = 255 * Lisse(0.5, 0.45, M.V[i])
        FA2[i] = 255 * 0.7 * bord * Lisse(0.5, 0.47, M.V[i])
    end
    -- 09/12 (FPS) : passe du bord (alpha FA2 x sol) : 576 triangles sur 704 ont leurs 3 alphas nuls (anneaux interieurs, V < 0,40) et
    -- ne dessinent rien ($vertexalpha) -> liste des seuls triangles du bord, dans le meme ordre
    local F, n2 = M.F, 0
    for k = 1, M.nF, 3 do
        local a, b, c_ = F[k], F[k + 1], F[k + 2]
        if FA2[a] > 0 or FA2[b] > 0 or FA2[c_] > 0 then
            FL2[n2 + 1], FL2[n2 + 2], FL2[n2 + 3] = a, b, c_
            n2 = n2 + 3
        end
    end
    NFL2 = n2
    FIXE[FL2] = true                                 -- 09/12 : liste fixe tant que la flaque n'est pas refaite
    QC[FL2] = nil
end
function ENT:DessinerFlaque(sol, tI, cam)
    local M = Preparer(E.MIROIR_MAILLAGE.DISQUE)
    local D = MI.queue_imp - 0.3                                -- m10 : coulee allongee (2 s)
    local k = Lisse(0.1, 0.95, tI)
    local fin = 1 - Lisse(1.15 + D, 1.6 + D, tI)
    if fin <= 0 then return end
    PrepFlaque(M)
    -- m10 (« bords flous et violets ») : la flaque ne s'efface plus en transparence sur le beton : elle RETRECIT (fin) et reste nette
    local s = MI.s_u * 1.104 * (0.8 + 1.4 * k) * (0.35 + 0.65 * fin)
    fin = math.min(1, fin * 3)
    local P = M.P
    local sx, sy, sz = sol.x, sol.y, sol.z
    local zf = sol.z + 1.5
    local cache = CacheSol(self)
    for i = 1, M.n do
        local x, y = P[3 * i - 2], P[3 * i - 1]
        local px, py = sx + x * s, sy + y * s
        PX[i], PY[i], PZ[i] = px, py, zf
        local ok = cache[floor(px / 24) * 100003 + floor(py / 24)]
        if ok == nil then ok = self:SurSol(px, py, sz) end
        AL1[i] = FA1[i] * ok
        AL2[i] = FA2[i] * ok
    end
    Caler(M.n)
    -- m10 (relecteur m9b : flaque trop foncee et violette ~#1B4892) : eau pc8 (cyan lumineux) + volutes pc8 qui tournent lentement
    Passe(Mat("voile"), M.F, M.nF, M.U, M.V, 0, 0, 0.5, 0.5, CORPS2[1], CORPS2[2], CORPS2[3], AL1, fin)
    Passe(Mat("pinceau_a"), M.F, M.nF, FPU, FPV, 1, 1, 0.02 * tI, 0, 255, 255, 255, AL1, fin)
    Passe(Mat("pinceau_b"), M.F, M.nF, FPU, FPV, 1.3, 1, -0.03 * tI, 0, 255, 255, 255, AL1, fin)
    if ARK_MIROIR_OPTIM == false then
        Passe(Mat("voile"), M.F, M.nF, M.U, M.V, 0, 0, 0.5, 0.5, CLAIR[1], CLAIR[2], CLAIR[3], AL2, fin)
    else
        Passe(Mat("voile"), FL2, NFL2, M.U, M.V, 0, 0, 0.5, 0.5, CLAIR[1], CLAIR[2], CLAIR[3], AL2, fin)
    end
end
end

-- ------------------------------------------------------------------ mur de gerbe evase (texture fine, BORD NET)
local NSW = 56
-- 05/12 (optimisation) : cos / sin des tranches et des milieux precalcules (memes expressions) ; test de face avant fait une fois par
-- tranche (il ne depend pas de l'anneau) ; seules les listes dessinees sont construites, en tableaux recycles ; cache du sol lu en
-- ligne (meme ordre de requetes) ; memes sommets, meme ordre
do
local WCO, WSI, WU4 = {}, {}, {}
for i = 0, NSW do local th = i / NSW * 2 * math.pi WCO[i], WSI[i], WU4[i] = math.cos(th), math.sin(th), i / NSW * 4 end
local WMCO, WMSI = {}, {}
for i = 0, NSW - 1 do local th = (i + 0.5) / NSW * 2 * math.pi WMCO[i], WMSI[i] = math.cos(th), math.sin(th) end
local WFL, WFP, WPRES = {}, {}, {}
function ENT:MurGerbe(sol, tI, cam, H, rb, rt, rang, sombre, defil, flash, quoi)
    -- m10 (relecteur m9b : « petales plats couches au sol ») : la gerbe disparait des qu'elle est basse (plus de nappe a plat)
    if H < 80 then return end
    local NJ = 5
    local idx = 0
    local f_ = flash or 0
    local sx, sy, sz, kx, ky = sol.x, sol.y, sol.z, cam.x, cam.y
    local cache = CacheSol(self)
    for j = 0, NJ do
        local f = j / NJ
        local r = rb + (rt - rb) * f ^ 1.5
        local z = sz + 1 + H * f
        local vc = rang * 0.25 + 0.25 * (1 - f) * 0.985 + 0.002
        for i = 0, NSW do
            idx = idx + 1
            local co, si = WCO[i], WSI[i]
            local px, py = sx + co * r, sy + si * r
            PX[idx], PY[idx], PZ[idx] = px, py, z
            UCOL[idx] = WU4[i] + defil
            VCOL[idx] = vc
            local vx, vy = kx - px, ky - py
            local vl = sqrt(vx * vx + vy * vy) + 1e-3
            local fres = (1 - abs((co * vx + si * vy) / vl)) ^ 2
            local kk = (0.8 + 0.2 * fres) * sombre
            VR[idx] = 255 * kk + (CLAIR[1] - 255 * kk) * f_
            VG[idx] = 255 * kk + (CLAIR[2] - 255 * kk) * f_
            VB[idx] = 255 * kk + (CLAIR[3] - 255 * kk) * f_
            local ok = cache[floor(px / 24) * 100003 + floor(py / 24)]
            if ok == nil then ok = self:SurSol(px, py, sz) end
            AL1[idx] = 255 * ok
        end
    end
    for i = 0, NSW - 1 do
        WPRES[i] = (kx - sx) * WMCO[i] + (ky - sy) * WMSI[i] - rb > 0
    end
    local loin, pres = quoi ~= "pres", quoi ~= "loin"
    local nL, nP = 0, 0
    for j = 0, NJ - 1 do
        for i = 0, NSW - 1 do
            local a = j * (NSW + 1) + i + 1
            local b, c_, d_ = a + 1, a + NSW + 2, a + NSW + 1
            if WPRES[i] then
                if pres then
                    WFP[nP + 1], WFP[nP + 2], WFP[nP + 3], WFP[nP + 4], WFP[nP + 5], WFP[nP + 6] = a, b, c_, a, c_, d_
                    nP = nP + 6
                end
            elseif loin then
                WFL[nL + 1], WFL[nL + 2], WFL[nL + 3], WFL[nL + 4], WFL[nL + 5], WFL[nL + 6] = a, b, c_, a, c_, d_
                nL = nL + 6
            end
        end
    end
    Caler(idx)
    -- m10 : moitie du FOND dessinee avant la colonne, moitie de DEVANT apres (sinon le fond passait par-dessus la base de la colonne)
    if quoi ~= "pres" then Passe(Mat("gerbe_net"), WFL, nL, UCOL, VCOL, 1, 1, 0, 0, VR, VG, VB, AL1, 1) end
    if quoi == "loin" then return end
    Passe(Mat("gerbe_net"), WFP, nP, UCOL, VCOL, 1, 1, 0, 0, VR, VG, VB, AL1, 1)
    -- m7b : flash « cel » ADDITIF (teinter la couleur de sommet ne se voyait pas sur la texture sombre au banc m7_k1)
    if f_ > 0.01 then
        for i = 1, idx do HR[i], HG[i], HB[i] = CLAIR[1] * f_, CLAIR[2] * f_, CLAIR[3] * f_ end
        Passe(Mat("couronne_halo"), WFP, nP, UCOL, VCOL, 1, 1, 0, 0, HR, HG, HB, AL1, 1)
    end
end
end

-- ------------------------------------------------------------------ EXPLOSION au sol (le sommet du film)
function ENT:DessinerExplosion(sol, t, k03, tI, cam, phase)
    -- m8 (relecteur m7c) : pas de flash sur la colonne ni sur la gerbe ; touche de flash sur l'ANNEAU au sol ; anneau de souffle dresse
    -- m9 (Toshi sur m8b : « du [...] partout » ; relecteur m8b : explosion raide « cristal », « avions en papier », barre blanche au
    -- pied) : les 22 PAQUETS projetes sont RETIRES ; gerbe qui S'OUVRE a ~3 R (2 a 3 x le diametre de la colonne), moins haute
    -- (700 u, ~0,7 x la colonne), PIC TENU 0,45 s ; (crete en boules : retiree en m9b) ; gouttes rondes
    -- et embruns fins en quantite moderee ; ecume et flash CYAN (plus de blanc au pied)
    local R = MI.rayon * MI.s_u * 1.104
    local kc = Lisse(0, 0.2, tI)
    local rc = R * (1 + 2.0 * kc)
    local ac = 1 - Lisse(0.18, 0.4, tI)
    local fl = tI < 0.06 and 1 or (1 - Lisse(0.06, 0.12, tI))           -- flash de l'anneau (3-4 images)
    -- m10 : phase 1 (AVANT la colonne) = anneaux au sol, souffle, ecume, moitie du fond de la gerbe ; phase 2 (APRES) = moitie de devant
    -- de la gerbe et gouttes (m9b : les anneaux dessines apres la colonne se voyaient A TRAVERS sa base)
    local Hk = Lisse(0, 0.12, tI)
    local H = 700 * Hk * (1 - Lisse(0.45, 0.95, tI))
    local kg = 0.65 * Lisse(0, 0.12, tI) + 0.35 * Lisse(0.12, 0.9, tI)
    local sombre = 1 - 0.25 * Lisse(0.55, 0.9, tI)
    local rb1, rt1 = R * (1.0 + 0.7 * kg), R * (1.6 + 1.4 * kg)          -- sommet jusqu'a ~3 R (m8 : 2,5 R)
    -- m10 (coulee de 2 s) : apres l'explosion d'ouverture, la gerbe au pied reste VIVANTE tant que la colonne coule : jupe de ~340 u qui
    -- rebondit (pulsations 2,7 Hz), puis retombe quand la queue arrive au sol
    local q = MI.queue_imp
    -- m11 (PRESSION) : gerbe entretenue plus haute (430 u) qui REPOUSSE fort et vite (4,5 Hz + 7 Hz)
    local Hs = 430 * Lisse(0.3, 0.55, tI) * (1 - Lisse(q + 0.25, q + 0.6, tI))
        * (1 + 0.12 * math.sin(2 * math.pi * 4.5 * tI) + 0.06 * math.sin(2 * math.pi * 7 * tI + 2))
    if Hs > H then
        H = Hs
        kg = 0.5 + 0.1 * math.sin(2 * math.pi * 4.5 * tI + 1)
        sombre = 1
        rb1, rt1 = R * (1.0 + 0.7 * kg), R * (1.6 + 1.4 * kg)
    end
    if phase == 2 then
        self:MurGerbe(sol, tI, cam, H * 0.5, R * (1.25 + 0.9 * kg), R * (1.9 + 1.2 * kg), 3, sombre, 0.5 * tI, nil, "pres")
        self:MurGerbe(sol, tI, cam, H, rb1, rt1, 0, sombre, 0.8 * tI, nil, "pres")
        if tI < 1.0 then
            Gerbe3D(30, sol, R * 1.1, tI, 0.3, 500, 1100, 700, 1500, 0, 4, 4, 0.6)
            Gerbe3D(28, sol, R * 1.2, tI, 0.25, 700, 1400, 900, 1800, 40, 2.5, 2, 0.5)
        end
        if tI > 0.5 and tI < q + 0.3 then                      -- m10 : embruns en continu pendant la coulee
            Gerbe3D(26, sol, R * 1.15, (tI * 3) % 0.35, 0.3, 700, 1400, 900, 1800, 90, 2.5, 2.5, 0.35)      -- m11 : embruns rapides
        end
        return
    end
    self:Anneau(Mat("voile"), sol, sol.z + 3.5, rc - 110, rc + 30, 90 + 37 * fl, 200 + 39 * fl, 250 + 5 * fl, ac * 0.8, 1, 0, false, cam)
    self:Anneau(Mat("halo"), sol, sol.z + 4, rc - 160, rc + 60, HALO[1], HALO[2], HALO[3], ac * (0.5 + 0.4 * fl), 1, 0, true, cam)
    self:BandeSouffle(sol, rc, 45 * (1 - Lisse(0.2, 0.35, tI)), ac * (0.6 + 0.3 * fl), cam)
    -- ecume au pied : bande bleu ocean / cyan (m8b : blanc 225, 242, 255 a 0,85 = « barre blanche »)
    local ka = Lisse(0, 0.2, tI)
    -- m10 (relecteur m9b : « disque gris-lavande, socle ») : ecume cyan pc8 presque opaque qui s'AMINCIT au lieu de devenir translucide
    -- sur le beton
    local lg_ = R * (0.25 + 0.95 * ka) * (1 - Lisse(0.3, 0.6, tI))
    -- m10 : pendant la coulee, ecume qui PULSE au pied (4 Hz), puis s'amincit quand la queue arrive
    lg_ = math.max(lg_, R * (0.34 + 0.08 * math.sin(2 * math.pi * 7 * tI) + 0.05 * math.sin(2 * math.pi * 11.3 * tI + 1)) * Lisse(0.3, 0.5, tI)
        * (1 - Lisse(MI.queue_imp + 0.2, MI.queue_imp + 0.5, tI)))
    self:Anneau(Mat("voile"), sol, sol.z + 3, R * 0.95, R * 0.95 + lg_, 60, 200, 248, 0.95, 1, 0, false, cam)
    self:MurGerbe(sol, tI, cam, H * 0.5, R * (1.25 + 0.9 * kg), R * (1.9 + 1.2 * kg), 3, sombre, 0.5 * tI, nil, "loin")
    self:MurGerbe(sol, tI, cam, H, rb1, rt1, 0, sombre, 0.8 * tI, nil, "loin")
end

-- m8 : bande verticale additive (anneau de souffle dresse)
-- 05/12 (optimisation) : plus de tables par quad ; cos / sin precalcules (ACO / ASI, meme expression) ; les 2 sommets de chaque angle
-- (bas, haut) calcules une fois, a leur 1re apparition (meme ordre de requetes SurSol), un Vector recycle chacun ; meme ordre
do
local BST, BVB, BVH, BKB, BKH = {}, {}, {}, {}, {}
local BNX = 0
function ENT:BandeSouffle(c, r, h, a, cam)
    if a <= 0.003 or h < 2 then return end
    render.SetMaterial(Mat("halo"))
    mesh.Begin(MATERIAL_QUADS, NSA)
    BNX = BNX + 1
    local marque = BNX
    local cx, cy, cz = c.x, c.y, c.z
    local zb, zh = cz + 2 + h * 0, cz + 2 + h * 1
    local cache = CacheSol(self)
    for i = 0, NSA - 1 do
        for m = 1, 4 do                                    -- coins : (i, bas), (i + 1, bas), (i + 1, haut), (i, haut)
            local j = i + QOI[m]
            if BST[j] ~= marque then
                BST[j] = marque
                local x, y = cx + ACO[j] * r, cy + ASI[j] * r
                local vb, vh = BVB[j], BVH[j]
                if not vb then vb, vh = Vector(), Vector() BVB[j], BVH[j] = vb, vh end
                SETU(vb, x, y, zb)
                SETU(vh, x, y, zh)
                local s = cache[floor(x / 24) * 100003 + floor(y / 24)]
                if s == nil then s = self:SurSol(x, y, cz) end
                BKB[j], BKH[j] = a * (1 - 0) * s, a * (1 - 1) * s
            end
            local k
            if QOB[m] == 0 then MPOS(BVB[j]) k = BKB[j] else MPOS(BVH[j]) k = BKH[j] end
            MTEX(0, 0.5, 0.5)
            MCOL(CLAIR[1] * k, CLAIR[2] * k, CLAIR[3] * k, 255)
            MADV()
        end
    end
    mesh.End()
end
end

-- m7 : sillage leger pendant le vol (le miroir reste A PLAT) : quelques gouttes qui tombent du bord
-- 05/12 (optimisation) : generateur sans fermeture ; self:Centre(ts) en nombres (meme formule : depart + (cible - depart) x Lisse) au
-- lieu de 3 a 5 Vector par goutte
do
local function GenSillage(i, tl, te, now, R, dx0, dy0, dz0, cx1, cy1, cz1)
    local ts = tl + (te - tl) * (i - 1) / 18
    local tau = now - ts
    local px, py, pz = dx0, dy0, dz0
    if not (tl <= 0 or ts <= tl) then
        local k = Lisse(tl, te, ts)
        px, py, pz = dx0 + (cx1 - dx0) * k, dy0 + (cy1 - dy0) * k, dz0 + (cz1 - dz0) * k
    end
    local a = 2 * math.pi * Hash(i, 31)
    local ech = (tau > 0 and tau < 0.45) and (1 - Lisse(0.3, 0.45, tau)) or 0
    local z = pz - 30 - 600 * tau - 1200 * tau * tau
    return px + cos(a) * R * 0.9, py + sin(a) * R * 0.9, z, 0, 0, -1, 5, 30, CORPS2[1], CORPS2[2], CORPS2[3], ech
end
function ENT:DessinerSillage(now)
    local tl, te = self:GetTLache(), self:GetTEcl()
    if tl <= 0 or now < tl or now > te + 0.45 then return end
    local R = MI.rayon * MI.s_u * 1.1
    local d, cb = self:GetDepart(), self:GetCible()
    Gouttes3D(18, GenSillage, tl, te, now, R, d.x, d.y, d.z, cb.x, cb.y, cb.z)
end
end

-- m7 : le miroir se VIDE EN PLUIE au moment ou la queue se detache (0,12 s) : gouttes etirees qui tombent du disque
-- 05/12 (optimisation) : generateur sans fermeture ni Vector (memes formules)
do
local function GenPluie(i, tau, cx, cy, cz, R)
    local t_ = tau - 0.12 * Hash(i, 41)
    local a = 2 * math.pi * Hash(i, 42)
    local rr = R * Hash(i, 43) ^ 0.5
    local z = cz - 40 - 1900 * t_ - 3500 * t_ * t_          -- m8 : plus vite que le haut de la colonne (jamais suspendue)
    local ech = (t_ > 0 and t_ < 0.45) and (1 - Lisse(0.3, 0.45, t_)) or 0
    return cx + cos(a) * rr, cy + sin(a) * rr, z, 0, 0, -1, 6 + 4 * Hash(i, 44), 35 + 25 * Hash(i, 45),
        CORPS2[1], CORPS2[2], CORPS2[3], ech
end
function ENT:DessinerPluie(c, R, tau)
    if tau < 0 or tau > 0.6 then return end
    Gouttes3D(40, GenPluie, tau, c.x, c.y, c.z, R)
end
end

-- m11 : la camera est DANS la colonne : leger voile cyan a l'ecran et filets de gouttes, discret (la vue reste lisible)
if hook.Add then
    hook.Add("RenderScreenspaceEffects", "ArkSuitonMiroirDedans", function()
        local d = E.MiroirDedans
        if not d or CurTime() - d > 0.06 then return end
        local W, H = ScrW(), ScrH()
        cam.Start2D()
        surface.SetDrawColor(60, 200, 255, 22)
        surface.DrawRect(0, 0, W, H)
        local t = CurTime()
        for i = 1, 14 do
            local x = (Hash(i, 111) * W) % W
            local ph = (t * (0.9 + 0.6 * Hash(i, 112)) + Hash(i, 113)) % 1
            local h_ = H * (0.05 + 0.06 * Hash(i, 114))
            surface.SetDrawColor(150, 235, 255, 40)
            surface.DrawRect(x, ph * (H + h_) - h_, 2 + 2 * Hash(i, 115), h_)
        end
        cam.End2D()
    end)
end

-- m11 : NAISSANCE, l'eau se rassemble : 40 gouttes et filets qui CONVERGENT en spirale vers le centre (depuis ~1,6 R) et un ANNEAU d'eau
-- qui se referme, jusqu'au claquement du disque (TB) ; puis 16 gouttes projetees par le claquement
-- 05/12 (optimisation) : generateurs sans fermeture ni Vector (Normalize en nombres : meme formule) ; anneau du tube dans TX, TY, TZ, TR
do
local function GenRassemblement(i, t, TB, cx, cy, cz, R)
    local d0 = 0.07 * Hash(i, 51)
    local pr = math.Clamp((t - d0) / (TB - d0 + 0.02), 0, 1)
    local a0 = 2 * math.pi * Hash(i, 52)
    local r0 = R * (1.25 + 0.45 * Hash(i, 53))
    local rr = r0 * (1 - pr) ^ 1.25
    local a = a0 + 3.2 * pr ^ 0.8
    local z = cz + (90 * Hash(i, 54) - 45) * (1 - pr)
    local dr, da = -r0 * 1.25, 3.2 * rr                  -- vitesse : vers l'interieur + tangentielle (spirale)
    local ca, sa = cos(a), sin(a)
    local dx, dy, dz = ca * dr - sa * da, sa * dr + ca * da, 0
    local l = sqrt(dx * dx + dy * dy + dz * dz)
    if l > 0 then dx, dy, dz = dx / l, dy / l, dz / l end
    local taille = 7 + 6 * Hash(i, 55)
    return cx + ca * rr, cy + sa * rr, z, dx, dy, dz, taille, taille * (3 + 3 * (1 - pr)),
        CORPS2[1], CORPS2[2], CORPS2[3], (pr < 1 and 1 or 0) * Lisse(0, 0.04, t)
end
local function GenClaquement(i, tc, cx, cy, cz, R)
    local a = 2 * math.pi * (i + 0.4 * Hash(i, 57)) / 16
    local vh, vz = 380 + 260 * Hash(i, 58), 120 + 180 * Hash(i, 59)
    local rr = R * 1.02 + vh * tc
    local z = cz + vz * tc - 1400 * tc * tc
    local ca, sa = cos(a), sin(a)
    local dx, dy, dz = ca * vh, sa * vh, vz - 2800 * tc
    local l = sqrt(dx * dx + dy * dy + dz * dz)
    if l > 0 then dx, dy, dz = dx / l, dy / l, dz / l end
    return cx + ca * rr, cy + sa * rr, z, dx, dy, dz, 6, 14, CORPS2[1], CORPS2[2], CORPS2[3],
        1 - Lisse(0.3, 0.5, tc)
end
function ENT:DessinerRassemblement(c, t, TB, phi)
    local R = MI.rayon * MI.s_u * 1.104
    if t < TB + 0.02 then
        Gouttes3D(40, GenRassemblement, t, TB, c.x, c.y, c.z, R)
        -- anneau d'eau qui se referme
        local rr = R * 1.45 * (1 - Lisse(0, TB, t) ^ 1.3)
        if rr > 20 then
            for k = 0, 40 do
                local a = k / 40 * 2 * math.pi + phi
                TX[k + 1], TY[k + 1], TZ[k + 1], TR[k + 1] = c.x + math.cos(a) * rr, c.y + math.sin(a) * rr,
                    c.z + 6 * math.sin(5 * a + 20 * t), 10 + 6 * Lisse(0, TB, t)
            end
            Tube(41, 6, 3, t)
        end
    end
    local tc = t - TB - 0.17
    if tc > 0 and tc < 0.5 then                                 -- le claquement projette des gouttes du bord
        Gouttes3D(16, GenClaquement, tc, c.x, c.y, c.z, R)
    end
end
end

-- m11 : pendant la charge, des gouttes PERLENT et tombent du bord (elles tournent avec le miroir), de plus en plus nombreuses
-- 05/12 (optimisation) : generateur sans fermeture ni Vector (memes formules)
do
local function GenBord(i, t, phi, cx, cy, cz, R)
    local per = 0.42 + 0.2 * Hash(i, 71)
    local ph = ((t + per * Hash(i, 72)) / per) % 1
    local a = 2 * math.pi * Hash(i, 73) + phi - ph * 0.6
    local z = cz - 30 - 380 * ph * ph
    local tl = 5 + 3 * Hash(i, 74)
    return cx + cos(a) * R * 0.97, cy + sin(a) * R * 0.97, z, 0, 0, -1, tl, tl * (1.3 + 3 * ph),
        CORPS2[1], CORPS2[2], CORPS2[3], (1 - Lisse(0.75, 1, ph)) * Lisse(0, 0.08, ph)
end
function ENT:DessinerGouttesBord(c, t, k02, phi)
    local R = MI.rayon * MI.s_u * k02
    local n = math.floor(6 + 10 * Lisse(0.55, MI.prep, t))
    Gouttes3D(n, GenBord, t, phi, c.x, c.y, c.z, R)
end
end

-- m11 : le VENTRE CREVE au lacher : gerbe de gouttes projetees vers le bas et l'exterieur depuis le fond du ventre
-- 05/12 (optimisation) : generateur sans fermeture ni Vector (Normalize en nombres : meme formule)
do
local function GenCrevaison(i, te, cx, cy, zb, R)
    local a = 2 * math.pi * Hash(i, 91)
    local vh, vz = 500 + 600 * Hash(i, 92), -(1500 + 1500 * Hash(i, 93))
    local rr = R * (0.2 + 0.5 * Hash(i, 94)) + vh * te
    local z = zb + vz * te
    local ca, sa = cos(a), sin(a)
    local dx, dy, dz = ca * vh, sa * vh, vz
    local l = sqrt(dx * dx + dy * dy + dz * dz)
    if l > 0 then dx, dy, dz = dx / l, dy / l, dz / l end
    local tl = 6 + 5 * Hash(i, 95)
    return cx + ca * rr, cy + sa * rr, z, dx, dy, dz, tl, tl * 4, CORPS2[1], CORPS2[2], CORPS2[3], 1 - Lisse(0.2, 0.35, te)
end
function ENT:DessinerCrevaison(c, te, k02, ventre)
    local R = MI.rayon * MI.s_u * k02
    local zb = c.z - MI.epais - ventre
    Gouttes3D(20, GenCrevaison, te, c.x, c.y, zb, R)
end
end

-- 09/12 (FPS chez le SPECTATEUR ; pilote : « le moteur ne coupe hors champ que si les bornes sont justes »). La boite de rendu de
-- l'entite couvre l'axe du miroir a +-1 000 u, du sol a 200 u au-dessus du disque : des qu'elle touchait le champ, TOUS les morceaux
-- etaient construits (24 000 a 34 000 sommets par image), passes de l'eau comprises, alors que le disque plane jusqu'a 1 000 u
-- au-dessus du sol et que l'explosion et la flaque ne vivent qu'au sol. Chaque morceau a maintenant sa sphere, posee sur l'axe
-- vertical du miroir : cylindre de rayon rh entre zb et zh, l'etendue de TOUS ses sommets mesuree au harnais sur toute la vie
-- (h de 160 a 1 000 u, 4 cameras ; spect/miroir_etendue.py), + 10 % + 30 u. Un morceau n'est plus construit si sa sphere est
-- ENTIEREMENT hors du champ prudent de la vue en cours (ARK_NV2_VUE.Hors, regle du Futon ; la sphere est convexe : tous ses sommets,
-- donc toutes ses faces, sont hors champ, rien n'est retire de l'image ; dans la refraction de l'eau : entierement au-dessus de
-- l'eau). Aucun morceau ne garde d'etat d'une image a l'autre ni ne laisse d'etat de rendu (chacun pose sa matiere) : les autres
-- sont dessines a l'identique, dans le meme ordre. Hors du cas du jeu (depart et cible differents : vol ; sol pas sous le centre) :
-- rien n'est rejete. ark_nv2_miroir_hors 0 (ou ARK_MIROIR_HORS = false) : tout est construit comme avant.
-- { ancre du bas (0 = centre du miroir, 1 = sol), zb, ancre du haut, zh, rayon horizontal } ; a l'echelle du disque (340 u)
local BORNES = {
    Rassemblement = { 0, -340, 0, 90, 760 },
    GouttesBord = { 0, -480, 0, 10, 425 },
    Disque = { 0, -320, 0, 50, 445 },
    Couronne = { 0, -130, 0, 160, 545 },
    Sillage = { 0, -630, 0, 30, 375 },
    Crevaison = { 0, -1370, 0, -120, 685 },
    Pluie = { 0, -1800, 0, 55, 450 },
    Colonne = { 1, -255, 0, 260, 680 },
    Explosion = { 1, -40, 1, 800, 1250 },
    Flaque = { 1, -30, 1, 35, 855 },
}
E.MIROIR_BORNES = BORNES                                -- lecture seule (harnais)
local VUE_OK = false
local function Sphere(nom, c, sol)
    local b = BORNES[nom]
    local k = math.max(MI.rayon * MI.s_u * 1.104 / 340, 1)
    local zb = (b[1] == 1 and sol.z or c.z) + b[2] * k
    local zh = (b[3] == 1 and sol.z or c.z) + b[4] * k
    if zh < zb then zb, zh = zh, zb end
    local d = (zh - zb) * 0.5
    local rh = b[5] * k
    return c.x, c.y, zb + d, math.sqrt(rh * rh + d * d)
end
E.MiroirSphere = Sphere                                 -- lecture seule (harnais)
local function Hors(nom, c, sol)
    if not VUE_OK then return false end
    return ARK_NV2_VUE.Hors(Sphere(nom, c, sol))
end

function ENT:DrawTranslucent()
    if not E.MIROIR_MAILLAGE then return end
    local now = CurTime()
    local t = now - self:GetT0()
    if t < 0 then return end
    local cam = EyePos()
    local c = self:Centre(now)
    local sol = self:GetSol()
    local VUE = ARK_NV2_VUE
    VUE_OK = false
    if ARK_MIROIR_HORS ~= false and CV_HORS:GetBool() and VUE and VUE.Maj and VUE.Hors and VUE.Fin
        and (sol.x - c.x) ^ 2 + (sol.y - c.y) ^ 2 <= 1 and self:GetDepart():DistToSqr(self:GetCible()) <= 1 then
        VUE_OK = VUE.Maj() and true or false
    end
    -- m11 (Toshi : « l'animation du miroir tu peux mieux faire ») : NAISSANCE = l'eau SE RASSEMBLE (gouttes et filets en spirale +
    -- anneau qui se referme, 0 -> TB), puis le disque CLAQUE en place avec la courbe Storm de 3ygreff1_cmr_blt01_s1 (x0,1 -> x0,91 en
    -- 0,17 s) et un REBOND amorti ; puis la courbe lente du jeu (x1,104). m8-m10b : simple mise a l'echelle sur 0,5 s.
    local TB = 0.22
    local tb = t - TB
    local k02, k03 = 0, 0
    if tb >= 0 then
        local M = E.MIROIR_MAILLAGE
        local f = tb <= 0.17 and tb * 60 or 10 + (tb - 0.17) * 30
        k02, k03 = Echelle(M and M.ECH02, f), Echelle(M and M.ECH03, f)
        if tb > 0.17 then
            local rb = 1 + 0.12 * math.exp(-(tb - 0.17) * 7) * math.sin((tb - 0.17) * 22)
            k02, k03 = k02 * rb, k03 * rb
        end
    end
    local g, ten, phi = self:Tension(now, t)
    phi = phi + 5 * (1 - Lisse(0, 0.5, t))
    if not Hors("Rassemblement", c, sol) then self:DessinerRassemblement(c, t, TB, phi) end
    local te = self:GetTEcl() > 0 and (now - self:GetTEcl()) or -1
    local tI = self:GetTImp() > 0 and (now - self:GetTImp()) or -1
    local pop = Lisse(0, 0.12, k02)
    if tI >= 0 and not self.SecousseDonnee then
        self.SecousseDonnee = true
        E.MiroirSecousse = { t = now, pos = sol }
    end
    -- m7 : plus de fil en spirale ni de trainee en tube (« ballon », « corne ») : sillage de gouttes seulement
    if not Hors("Sillage", c, sol) then self:DessinerSillage(now) end
    if tI > 0 and not Hors("Flaque", c, sol) then self:DessinerFlaque(sol, tI, cam) end
    if tI > 0 and tI < 1.6 + MI.queue_imp - 0.3 and not Hors("Explosion", c, sol) then self:DessinerExplosion(sol, t, k03, tI, cam, 1) end          -- m10 : sol + fond de la gerbe AVANT
    local fl = (tI >= 0 and tI < 0.05) and (1 - Lisse(0.03, 0.05, tI)) * 0.85 or 0
    if te > 0 then
        local h0 = c.z - 10
        local zh = math.max(h0 - E.MiroirChute(te), sol.z)
        local zt = h0
        if tI > MI.queue_imp then zt = math.max(h0 - E.MiroirChuteQueue(tI - MI.queue_imp), sol.z) end
        local Rc = MI.rayon * MI.s_u * k02 * g * 0.97
        if not Hors("Colonne", c, sol) then self:DessinerColonne(c, zt, zh, h0, Rc, te, cam, tI, 0) end
    end
    -- m7 : le miroir reste soude au haut de la colonne jusqu'a la fin du deversement, puis se DISSOUT en pluie en 0,12 s (fondu cyan)
    -- m7c (« disque pale ») : dissolution en 2 images (0,035 s) et disque qui reste OPAQUE et sombre jusqu'a disparaitre
    -- m9 (relecteur m8b : « disparait d'un coup ») : le miroir SE RESSERRE et se vide en 0,15 s (x1 -> x0,2 en tournant plus vite),
    -- opaque jusqu'au bout, pendant que la pluie tombe et que la queue de la colonne chute en accelerant
    local kb = tI > MI.queue_imp and Lisse(MI.queue_imp, MI.queue_imp + 0.15, tI) or 0
    -- m11 : CHARGE = le disque se creuse en VENTRE qui pend (0,75 -> fin de la preparation, 150 u, qui tremble) ; la colonne sort de ce
    -- ventre qui creve ; pendant la coulee il continue de tourner, d'onduler et se VIDE (ventre qui se creuse encore, couronne qui
    -- s'aplatit)
    local P = MI.prep
    local ventre = 150 * Lisse(0.75, P, t) * (1 + 0.06 * math.sin(31 * t))
    local vide = tI > 0 and Lisse(0, MI.queue_imp, tI) or 0
    if te > 0 then ventre = 150 + 50 * vide + 12 * math.sin(17 * t) end
    self.Ventre = ventre * (k02 / 1.104)
    self.ReliefK = 1 - 0.45 * vide
    if t > 0.55 and te < 0 and not Hors("GouttesBord", c, sol) then self:DessinerGouttesBord(c, t, k02 * g, phi) end
    if te > 0 and te < 0.35 and not Hors("Crevaison", c, sol) then self:DessinerCrevaison(c, te, k02 * g, ventre) end
    if kb < 0.98 then
        local sz = 1 - 0.8 * kb
        if not Hors("Disque", c, sol) then self:DessinerDisque(c, t, k02 * g * sz, pop, te, cam, ten, phi + 4 * kb) end
        if not Hors("Couronne", c, sol) then self:DessinerCouronne(c, t, k03 * g * sz, pop, 1, cam, "ciel", nil, phi + 4 * kb, 0) end
    end
    if tI > MI.queue_imp and not Hors("Pluie", c, sol) then self:DessinerPluie(c, MI.rayon * MI.s_u * k02 * g, tI - MI.queue_imp) end
    if tI > 0 and tI < 1.6 + MI.queue_imp - 0.3 and not Hors("Explosion", c, sol) then self:DessinerExplosion(sol, t, k03, tI, cam, 2) end
    if VUE_OK then VUE_OK = false VUE.Fin() end          -- m10 : devant de la gerbe APRES
end


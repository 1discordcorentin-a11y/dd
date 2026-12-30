-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_suiton/techniques/hiden.lua
-- Suiton HIDEN : Furie du Dragon Aqueux (Suiton_11 de la reference, « S+ ») - kit Suiton, PROTOTYPE LOCAL (rien n'est pousse). 28/11/2026.
-- Toshi : « faut juste changée la DA », « jsp pk tu la recommence de 0 », puis (28/11) « Non, mets notre DA ». Donc : la technique DEJA
-- PORTEE dans GMod (ark_natures, D:\gmod_addons_parking\addons_parking_vfx\ark_natures, LECTURE SEULE, jamais modifie), meme mecanique,
-- meme dragon, meme trajet, meme timing, meme explosion, meme sol ; SEULE LA MATIERE change (DA Suiton validee = Prison aqueuse pc8) :
--   * code d'origine : ark_natures\lua\ark_nt\natures\Suiton.lua, BaseSkill("Suiton_11") (l. 1462-1634), rejoue ici ligne a ligne :
--       0 s     : Start au point vise (+10 cm), sphere de 2 500 cm (centre +500 cm), 8 s ; Tsunami 1 et 2 ; Projectile_05 toutes les 0,2 s ;
--       phase 1 : touche (500 ms par cible) -> projection verticale 2 200 cm/s, gel en l'air 1 s apres ; deja projete -> 10 + gerbe ;
--       1,8 s   : Grande Cataracte (7 s) + ROAR_20 ;
--       3,3 s   : Explosion a +11 000 cm, DRAGON (D28, peau Suiton) qui pique de +11 000 cm au point en 1 s (TranslateTo lineaire),
--                 rotation Rotator(0, 0, 75), traînee (ActiveTrail) ; Incantation C ;
--       3,8 s   : les projetes s'ecrasent (0,4 s) : 20 degats ; NS_Suiton_Rang_S_plus_ (dome, colonne) ; zone = 10 / 500 ms jusqu'a 8 s ;
--       4,2 s   : Explosion_classic_5 ; 4,3 s : sol (Floor), dragon detruit, secousses 3 s ;
--     unites du portage : cm d'Unreal x 0,453 (sh_ark_nt_config.lua) ;
--   * effets : systemes du portage recopies TELS QUELS (emetteurs, tailles, durees, mouvements, maillages) dans
--     particles\arkaia_suiton_hiden_da.pcf (arkaia_shda_*) par D:\ss_suiton\_travail\hiden\outils\convertir_hiden_da.py : sprites recolores
--     sur la palette pc8, maillages (colonne, dome, orbe) teintes cyan + volutes pc8 (VTF pinceau_a de la Prison validee) ;
--   * dragon : MEME modele D28 (sk_wep_eff_d28dragon, copie dont seul le dossier de materiaux change), meme anim attackloop, meme planche UV
--     (oeil, crocs, ecailles) remappee pc8 ; volutes pc8 qui coulent le long du corps, bord Fresnel cyan et halo en coque 3D poses en Lua
--     sur le maillage skinne (lua\entities\ark_suiton_hiden.lua) ;
--   * sons : ceux de la technique portee (sound\slayn\arkaia\arkaia_suiton\hiden\, coupes a la duree jouee, Tsunami deja a x1,6).
-- Regle de Toshi (sans entrave) : le lanceur n'est JAMAIS bloque (l'original n'avait ni anim ni gel : self:End() tout de suite) ; signes
-- ark_mudras_local (sequence Suiton_11 de la reference, 7 signes, haut du corps, jambes libres) ; seules les CIBLES sont retenues (gel en l'air).
-- Ecarts : anims des victimes (UniversalPull, SpinBlowOff) absentes des modeles GMod : non jouees ; vol de chakra du passif Suiton non rejoue ;
-- tir permis en l'air (sans entrave ; l'original refusait en chute) ; fumee d'atterrissage = systeme d'ark_nanos_vfx s'il est monte.
-- *** VALEURS DE JEU = celles de la reference (RegisterStats) ; chakra / recharge PROVISOIRES ***
-- Dependance : les maillages de la colonne / du dome / de l'orbe lisent les VTF d'origine d'ark_natures (materials\arkaia_nt\s3, 1,37 Go,
-- jamais recopies) : ark_natures doit etre monte (la technique S+ « deja sur le GMod »). Sans lui : avertissement, interrupteur conseille a 0.

local E = ARK_SUITON
local function SonNV2(id, c, p, n, h, v) local N = ARK_NV2 if N and N.SonPos then return N.SonPos(id, c, p, n, h, v) end sound.Play(c, p, n, h, v) end      -- 06/12 (Slayn : sons adaptes a la taille) : portee du rang, source ramenee dans le monde (ark_nv2/sh_portee_sons.lua)
if not E or not E.Definir then return end
-- INTERRUPTEUR : COUPE par defaut. 1 = actif, a poser AVANT le chargement de la carte (serveur et clients).
local cvHiden = CreateConVar("ark_suiton_hiden", "0", { FCVAR_REPLICATED, FCVAR_NOTIFY },
    "Suiton HIDEN (Furie du Dragon Aqueux, en DA Suiton pc8) : 1 = actif, 0 = coupe (defaut)", 0, 1)
-- Arkaia : en natures V2 (modes 1 et 2), E.HIDEN_ACTIF suffit ; l'interrupteur reste pour le kit seul.
if not (E.HIDEN_ACTIF or cvHiden:GetBool()) then return end
-- banc seulement : 1 = effets d'ORIGINE (image avant / apres ; addon de banc ark_sh_avant_banc requis)
local cvAvant = CreateConVar("ark_suiton_hiden_avant", "0", { FCVAR_REPLICATED }, "Banc : Hiden Suiton avec les effets d'origine (1) ou en DA (0)", 0, 1)

local CODE = "hiden"
local S = 0.453                                     -- cm d'Unreal -> unites Source
E.HIDEN = E.HIDEN or {}
local H = E.HIDEN
H.S = S
H.PHASE1 = 3.3                                      -- Phase1Duration
H.DUREE = 8                                         -- Duration (sphere)
H.RAYON = 2500 * S                                  -- SphereRadius
H.HAUT_SPHERE = 500 * S                             -- eSphereBox:SetLocation(tPos + (0, 0, 500))
H.HAUT_DRAGON = 11000 * S                           -- depart du dragon et de l'explosion
H.DEG_IMPACT, H.DEG_TICK = 20, 10                   -- ImpactDamage, TickDamage
-- Arkaia (natures V2) : total au plus d'une cible tenue toute la duree (6 tics en phase 1, l'ecrasement, 9 tics en phase 2).
-- Le panel donne un total par cible (cfg.degats_total) : impact et tics sont mis a l'echelle de total / H.DEG_TOTAL.
H.DEG_TOTAL = H.DEG_IMPACT + 15 * H.DEG_TICK
H.CD = 0.5                                          -- HitCooldown 500 ms
H.PROJ_HAUT = 2200 * S                              -- ProjectionUp
H.STUN = 1                                          -- StunDuration
H.NET = "ArkSuiton_Hiden"
H.PCF_DA, H.PCF_AVANT = "arkaia_suiton_hiden_da", "arkaia_suiton_hiden_avant"
function H.Avant() return cvAvant:GetBool() end
function H.Prefixe() return H.Avant() and "arkaia_shav_" or "arkaia_shda_" end
H.SYS = { start = "ns_suiton_rang_s_plus__start", explosion = "ns_suiton_rang_s_plus__explosion", trail = "ns_suiton_rang_s_plus__trail",
          impact = "ns_suiton_rang_s_plus_", sol = "ns_suiton_floor_s_plus_", jet = "ns_water_jet_impact_large" }
H.MDL_DA = "models/ark_sh_da/dragons/sk_wep_eff_d28dragon.mdl"
H.MDL_AVANT = "models/arkaia_nt/dragons/sk_wep_eff_d28dragon.mdl"

game.AddParticles("particles/" .. H.PCF_DA .. ".pcf")
H.AVANT_PRESENT = file.Exists("particles/" .. H.PCF_AVANT .. ".pcf", "GAME")
if H.AVANT_PRESENT then game.AddParticles("particles/" .. H.PCF_AVANT .. ".pcf") end
for _, n in pairs(H.SYS) do
    PrecacheParticleSystem("arkaia_shda_" .. n)
    if H.AVANT_PRESENT then PrecacheParticleSystem("arkaia_shav_" .. n) end
end
-- fumee d'atterrissage des victimes (NS_Landing_Smoke_higher_OP d'ark_nanos_vfx) : seulement si ce PCF est monte (rien n'est recopie)
if file.Exists("particles/arkaia_nanos_landing.pcf", "GAME") then
    game.AddParticles("particles/arkaia_nanos_landing.pcf")
    H.FUMEE = "arkaia_nanos_landing_smoke_higher_op"
    PrecacheParticleSystem(H.FUMEE)
end
if SERVER then
    util.PrecacheModel(H.MDL_DA)
    if file.Exists(H.MDL_AVANT, "GAME") then util.PrecacheModel(H.MDL_AVANT) end
end
-- garde : textures d'origine des maillages (ark_natures)
if not file.Exists("materials/arkaia_nt/s3/sp_impact_empty002_d05_v_vc.vtf", "GAME") then
    MsgC(Color(255, 160, 60), "[ArkSuiton] Hiden : textures d'ark_natures absentes (materials/arkaia_nt/s3) : colonne / dome / orbe sans texture.\n")
end

ARK_SUITON_RANGS = ARK_SUITON_RANGS or {}
ARK_SUITON_RANGS[CODE] = {
    name = "Suiton Hiden : Furie du Dragon Aqueux", kit = "suiton", rank = "HIDEN", prereq_grade = "jonin", max_level = 1, skill_point_cost = 1,
    category = "Suiton", provisoire = true, hiden = true,
    puissance = { degats = H.DEG_IMPACT, tick = H.DEG_TICK, zone = H.RAYON },
    levels = { [1] = { chakra_cost = 220, cooldown = 120, chakra = 220, recharge = 120, degats = H.DEG_IMPACT } },
}

local SIGNES = { "chien", "rat", "dragon", "singe", "cheval", "lievre", "serpent" }      -- SetMudras du Suiton_11
local DEF = {
    nom = "Suiton Hiden : Furie du Dragon Aqueux",
    mudras = SIGNES,
    gel = false,             -- regle de Toshi : le lanceur garde vitesse, saut et direction
    au_sol = false,          -- sans entrave (ecart : l'original refusait en chute)
    duree_max = 2,
    commun = { chakra = 220, recharge = 120, degats = H.DEG_IMPACT, echelle = 1 },      -- chakra / recharge PROVISOIRES
    niveaux = { [1] = {} },
}

if CLIENT then
    DEF.Lancer = function() end
    E.Definir(CODE, DEF)
    return
end

util.AddNetworkString(H.NET)

-- ── Signes : ark_mudras_local (haut du corps, jambes libres), pour le Hiden seulement ──
if E.Mudras and not E._MudrasJouerHiden then
    E._MudrasJouerHiden = E.Mudras.Jouer
    E.Mudras.Jouer = function(ply, code, niveau, gratuit, signes)
        if code ~= CODE or not (ARK_MUDRAS_NV2 and ARK_MUDRAS_NV2.Faire) then return E._MudrasJouerHiden(ply, code, niveau, gratuit, signes) end
        return ARK_MUDRAS_NV2.Faire(ply, "suiton", "HIDEN", function() return E.Lancer(ply, code, niveau, gratuit, true) end)
    end
end

local REL = "slayn/arkaia/arkaia_suiton/hiden/"
H.SONS = { tsunami1 = REL .. "tsunami_1.wav", tsunami2 = REL .. "tsunami_2.wav", eclab = REL .. "eclaboussure.wav",
           cataracte = REL .. "cataracte.wav", rugissement = REL .. "rugissement.wav", incantation = REL .. "incantation.wav",
           explosion = REL .. "explosion.wav" }
for _, s in pairs(H.SONS) do util.PrecacheSound(s) end

-- son a une position (nMaxDistance 25 000 cm : tres loin) ; journal des bancs (bande son du montage)
function H.Son(pos, chemin, vol, hauteur)
    SonNV2("suiton/hiden", chemin, pos, 140, hauteur or 100, math.min(vol or 1, 1))
    hook.Run("ArkErm_Son", game.GetWorld(), chemin, "jouer", 0)
end

-- client Execute d'origine : trace camera -> 50 000 cm (decor seul), puis 100 cm le long de la normale et 2 000 cm vers le bas
local function Decor(e) return not (e:IsPlayer() or e:IsNPC() or e:IsNextBot()) end
function H.PointVise(ply)
    local de, dir = ply:EyePos(), ply:GetAimVector()
    local tr = util.TraceLine({ start = de, endpos = de + dir * 50000 * S, mask = MASK_SOLID, filter = Decor })
    local p = tr.Hit and tr.HitPos or (de + dir * 50000 * S)
    local n = (tr.Hit and tr.HitNormal) or Vector(0, 0, 1)
    local p3 = p + n * 100 * S
    local tr3 = util.TraceLine({ start = p3, endpos = p3 - Vector(0, 0, 2000 * S), mask = MASK_SOLID, filter = Decor })
    if not tr3.Hit then return nil end
    return tr3.HitPos
end

DEF.Lancer = function(c)
    local ply = c.ply
    local pos = H.PointVise(ply)
    if not pos then c:Fin("pas de sol vise") return end
    local ent = ents.Create("ark_suiton_hiden")
    if not IsValid(ent) then c:Fin("erreur") return end
    ent:SetPos(pos)
    ent:Spawn()
    ent:Demarrer(c, pos)
    c:Fin("fin", true)                 -- self:End() : le lanceur est libre tout de suite
end

E.Definir(CODE, DEF)


-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_katon_hiden/sh_ark_katon_hiden.lua
-- Katon HIDEN : dragon de feu (Katon_11 de la reference, « S+ ») - PROTOTYPE LOCAL (rien n'est pousse ni publie). 28/11/2026.
-- V2 (28/11, Toshi sur la V1 en DA Storm : « non j aime pas le Katon remet comme il etait mais améliore la qualité ») : rendu par
-- defaut = « origine HD » (convar ark_katon_hiden_rendu = hd) : couleurs, textures, formes, fumee, portail, colonne, zone de feu
-- d'ORIGINE (ark_natures), qualite seulement (particles/arkaia_katon_hiden_hd.pcf, arkaia_khhd_*, outils\convertir_hiden_katon_hd.py :
-- textures basses x2, flammes du sol relevees sans coupe droite). « Cloche » / lueur jaune en haut du cadre 2-4 s apres l'impact
-- (absentes de la reference) = 2e copie des effets dessinee depuis la camera du CIEL 3D : corrige dans l'entite (rendu a la main hors ciel).
-- Les 4 couches de chaleur Refract (invisibles a 0,010, sprites geants) sont retirees du PCF hd (outils\retirer_chaleur_hd.py). Le mode « da » (V1, DA Storm) reste dans le code, COUPE ; ses fichiers sont archives hors de l'addon
-- (D:\ss_katon\_travail\hiden\_archive_da_v1) : sans eux, le mode da retombe sur hd.
-- DEPENDANCE : ark_natures doit etre monte (textures d'origine des sprites, cartes de normales de la chaleur : jamais recopiees).
-- Toshi : « faut juste changée la DA », « jsp pk tu la recommence de 0 », puis (28/11) « Non, mets notre DA ». Donc : la technique DEJA
-- PORTEE dans GMod (ark_natures, D:\gmod_addons_parking\addons_parking_vfx\ark_natures, LECTURE SEULE, jamais modifie), meme mecanique,
-- meme dragon, meme portail, meme trajet, meme timing, meme impact, meme zone de feu ; SEULE LA MATIERE change (DA Katon validee =
-- feu Storm des rangs D, C, B du 27/11) :
--   * code d'origine : ark_natures\lua\ark_nt\natures\Katon.lua, BaseSkill("Katon_11") (l. 1653-1819), rejoue ici ligne a ligne :
--       0 s   : portail au point « derriere-gauche » du lanceur (tCharPos = pieds - 500 cm droite - 500 cm avant, au sol), 3 s ;
--               dragon D28 (peau Katon) qui sort du sol (-200 -> +30 cm en 0,5 s) ; son « apparition » ;
--       2 s   : son « envol » ; le dragon se tasse (-20 cm, 0,3 s) ; le lanceur est LIBRE (self:End()) ;
--       2,3 s : traînee (ActiveTrail) ; le dragon monte a +16 000 cm en 2 s ; grand portail a +9 000 cm ; Dragonstart au portail ;
--       4,1 s : grand portail au-dessus du point vise (+9 000 cm) ; le dragon reapparait a +16 000 cm au-dessus du point et pique
--               (-2 000 cm en 2 s, Rotator(0, 0, 75)) ; son « apparition » ;
--       5,6 s : IMPACT (le dragon disparait) : NS_Katon_Rang_S_plus_ + Contour a -500 cm ; 100 degats + brulure dans 4 400 cm ;
--               phase 1 (3 s) : 5 degats / 0,2 s + brulure ; secousses ; sons « impact » et « zone de feu » (1 s plus tard, fondu 1,5 s) ;
--       8,6 s : phase 2 (5 s) : 5 degats / 0,2 s + brulure ; Floordamaged (5 s) ; decal de brulure (8 s) ;
--     unites du portage : cm d'Unreal x 0,453 (sh_ark_nt_config.lua) ;
--   * effets : systemes du portage recopies TELS QUELS (emetteurs, tailles, durees, mouvements, maillages) dans
--     particles\arkaia_katon_hiden_da.pcf (arkaia_khda_*) par D:\ss_katon\_travail\hiden\outils\convertir_hiden_katon_da.py : matiere
--     cel du feu Storm valide (paliers francs, coeur clair, lisere rouge), lueurs orange, fumees brun-noir ;
--   * dragon : MEME modele D28 (sk_wep_eff_d28dragon, copie dont seul le dossier de materiaux change), meme anim attackloop, peau Katon
--     (56 images) en matiere Storm ;
--   * sons : ceux de la technique portee (sound\slayn\arkaia\arkaia_katon\hiden\).
-- Regle de Toshi (sans entrave) : le lanceur n'est JAMAIS bloque (l'original n'avait ni anim ni gel) ; signes ark_mudras_local
-- (sequence Katon_11 de la reference, 7 signes, haut du corps, jambes libres) ; aucune cible n'est retenue (l'original n'en retient pas).
-- Ecarts : tir permis en l'air (sans entrave ; l'original refusait en chute) ; effets de brulure sur la victime (NS_Burn, autre PCF) non
-- rejoues (degats de brulure gardes) ; anims d'impact des victimes absentes.
-- *** VALEURS DE JEU = celles de la reference (RegisterStats) ; chakra / recharge PROVISOIRES ***
-- Dependance : les cartes de normales de la chaleur (Refract) sont lues dans ark_natures (materials\arkaia_nt\k3\refract, jamais recopiees) ;
-- en rendu hd, ces couches ne sont plus creees (V2d).
--
-- RACCORDEMENT ARKAIA (natures V2, 04/12/2026). Ce fichier n'est plus dans autorun/ : le socle des natures V2
-- (autorun/!sh_ark_natures_v2.lua) le charge en modes 1 et 2 seulement. Retouches du kit, toutes marquees « Arkaia » :
--   · l'interrupteur ark_katon_hiden (coupe par defaut, lu au chargement) est remplace par le mode du socle ;
--   · le depart passe par la barre de combat (ark_nv2/raccords/sv_katon.lua) avec le niveau du lanceur ; cibles, identifiant
--     de degats, valeurs de l'arbre et paiement delegues a des crochets que remplit le raccord (H.CibleValide, H.IdJutsu,
--     H.Valeurs, H.Payer) : chakra et recharge verifies avant les signes, debites au vrai depart (point vise trouve) ;
--   · degats par le chemin commun, mis a l'echelle de l'arbre (H.Montant) ;
--   · reseau mort ArkKaton_Hiden retire ; commande de banc ark_katon_hiden_lancer coupee (H.COMMANDES_BANC).
-- Le rendu (effets, dragon, sons) n'est pas touche.
local function SonNV2(id, c, p, n, h, v) local N = ARK_NV2 if N and N.SonPos then return N.SonPos(id, c, p, n, h, v) end sound.Play(c, p, n, h, v) end      -- 06/12 (Slayn : sons adaptes a la taille) : portee du rang, source ramenee dans le monde (ark_nv2/sh_portee_sons.lua)
AddCSLuaFile()

ARK_KATON_HIDEN = ARK_KATON_HIDEN or {}
local H = ARK_KATON_HIDEN
-- Arkaia : plus d'interrupteur ark_katon_hiden ici (le kit n'est charge qu'en modes 1 et 2 du socle).
-- banc seulement : 1 = effets d'ORIGINE (image avant / apres ; addon de banc ark_kh_avant_banc requis)
-- Arkaia (natures V2) : plus de convars ark_katon_hiden_avant ni ark_katon_hiden_rendu ; leurs valeurs par defaut sont figees
-- (H.AvantGlobal = false, H.Mode = « hd »).

local S = 0.453                                     -- cm d'Unreal -> unites Source
H.S = S
H.ACTIF = true
H.DEG_DIRECT, H.DEG_TICK = 100, 5                   -- DirectDamage, TickDamage
H.RAYON = 4400 * S                                  -- AoERadius
H.PHASE1, H.PHASE2 = 3, 5                           -- Phase1Duration, Phase2Duration
H.BRULE_T, H.BRULE_DMG = 3, 5                       -- BurnDuration, BurnDamage (KatonBurn : 1 tic / s)
H.T_ENVOL, H.T_MONTEE, H.T_PIQUE, H.T_IMPACT = 2, 2.3, 4.1, 5.6
H.T_ZONE = H.T_IMPACT + 3
-- Arkaia : total du kit pour une cible restee dans la zone : impact 100 + 40 tics de 5 (phases 1 et 2) + 3 tics de brulure de 5
-- apres la derniere touche ; le `damage` de l'arbre le remplace : chaque montant est multiplie par damage / MAX_KIT.
H.MAX_KIT = 315
function H.Montant(ent, n)
    local v = IsValid(ent) and ent.Valeurs
    local total = istable(v) and tonumber(v.damage)
    if not total then return n end
    return math.max(1, math.Round(n * total / H.MAX_KIT))
end
H.NET = "ArkKaton_Hiden"
H.PCF_HD, H.PCF_DA, H.PCF_AVANT = "arkaia_katon_hiden_hd", "arkaia_katon_hiden_da", "arkaia_katon_hiden_avant"
function H.AvantGlobal() return false end                  -- Arkaia : ark_katon_hiden_avant retiree (0 fige)
H.DA_PRESENT = file.Exists("particles/" .. H.PCF_DA .. ".pcf", "GAME") and file.Exists("models/ark_kh_da/dragons/sk_wep_eff_d28dragon.mdl", "GAME")
function H.Mode() return "hd" end                          -- Arkaia : ark_katon_hiden_rendu retiree (« hd » fige)
function H.Prefixe(avant) return avant and "arkaia_khav_" or (H.Mode() == "da" and "arkaia_khda_" or "arkaia_khhd_") end
function H.Modele(avant) return avant and H.MDL_AVANT or (H.Mode() == "da" and H.MDL_DA or H.MDL_HD) end
H.SYS = { portal = "ns_katon_rang_s_plus__portal", bigportal = "ns_katon_rang_s_plus__bigportal",
          dragonstart = "ns_katon_rang_s_plus__dragonstart", impact = "ns_katon_rang_s_plus_", contour = "ns_katon_rang_s_plus__contour",
          sol = "ns_katon_rang_s_plus__floordamaged", trail = "ns_katon_rang_s_plus__trail",
          decal = "vfx__gryfs__vfx__natures__katon__rang_s_plus__materials__m_decal_burn" }
H.MDL_HD = "models/ark_kh_hd/dragons/sk_wep_eff_d28dragon.mdl"
H.MDL_DA = "models/ark_kh_da/dragons/sk_wep_eff_d28dragon.mdl"
H.MDL_AVANT = "models/arkaia_nt/dragons/sk_wep_eff_d28dragon.mdl"
H.PEAU = 1                                          -- Dragon_Katon_Ult : peau 1 (M_Texture_Dragon_02)

game.AddParticles("particles/" .. H.PCF_HD .. ".pcf")
if H.DA_PRESENT then game.AddParticles("particles/" .. H.PCF_DA .. ".pcf") end
H.AVANT_PRESENT = file.Exists("particles/" .. H.PCF_AVANT .. ".pcf", "GAME")
if H.AVANT_PRESENT then game.AddParticles("particles/" .. H.PCF_AVANT .. ".pcf") end
for _, n in pairs(H.SYS) do
    PrecacheParticleSystem("arkaia_khhd_" .. n)
    if H.DA_PRESENT then PrecacheParticleSystem("arkaia_khda_" .. n) end
    if H.AVANT_PRESENT then PrecacheParticleSystem("arkaia_khav_" .. n) end
end
util.PrecacheModel(H.MDL_HD)
if H.DA_PRESENT then util.PrecacheModel(H.MDL_DA) end
if file.Exists(H.MDL_AVANT, "GAME") then util.PrecacheModel(H.MDL_AVANT) end
if not file.Exists("materials/arkaia_nt/k3/refract/chaleur_04x10.vmt", "GAME") then
    MsgC(Color(255, 160, 60), "[ArkKaton] Hiden : ark_natures absent (materials/arkaia_nt/k3/refract) : chaleur de l'impact sans carte de normales.\n")
end

local REL = "slayn/arkaia/arkaia_katon/hiden/"
H.SONS = { apparition = REL .. "apparition.wav", envol = REL .. "envol.wav", impact = REL .. "impact.wav", zone = REL .. "zone_feu.wav" }
for _, s in pairs(H.SONS) do util.PrecacheSound(s) end

if CLIENT then return end

-- Arkaia : util.AddNetworkString(H.NET) retire (ArkKaton_Hiden : jamais envoye ni recu).

-- son a une position (nMaxDistance 15 000 cm : tres loin) ; journal des bancs (bande son du montage)
function H.Son(ent, pos, chemin)
    SonNV2("katon/hiden", chemin, pos, 140, 100, 1)
    hook.Run("ArkErm_Son", IsValid(ent) and ent or game.GetWorld(), chemin, "jouer", 0)
end

-- client Execute d'origine : trace camera -> 50 000 cm (decor seul), puis 100 cm le long de la normale et 2 000 cm vers le bas ;
-- tCharPos = pieds - 500 cm a droite - 500 cm en avant, trace vers le bas (+50 cm -> -10 000 cm)
local function Decor(e) return not (e:IsPlayer() or e:IsNPC() or e:IsNextBot()) end
local MI_C, MA_C = Vector(-12, -12, -12), Vector(12, 12, 12)
local function Valide(ply, c)
    return IsValid(c) and (c:IsPlayer() or c:IsNPC() or c:IsNextBot())
        and (H.CibleValide and H.CibleValide(ply, c) or (not H.CibleValide and c ~= ply)) and true or false
end
-- sol sous une cible (pieds), normale du sol
function H.SolSous(c)
    local b = c:GetPos()
    local trs = util.TraceLine({ start = b + Vector(0, 0, 20), endpos = b - Vector(0, 0, 2000 * S), mask = MASK_SOLID, filter = Decor })
    if trs.Hit then return trs.HitPos, trs.HitNormal end
    return b, Vector(0, 0, 1)
end
H.PORTEE, H.RAYON_VISEE = 3500, 80          -- 10/12 : valeurs par defaut (panel : portee, rayon_visee)
-- Rend pos, normale, cible verrouillee (ou nil). `v` = valeurs de l'arbre au niveau du lanceur (panel), facultatif.
function H.PointVise(ply, v)
    local de, dir = ply:EyePos(), ply:GetAimVector()
    local portee = math.max(tonumber(v and v.portee) or H.PORTEE, 100)
    local rayon = math.max(tonumber(v and v.rayon_visee) or H.RAYON_VISEE, 0)
    -- 09/12 (Toshi : « le dragon ne va pas sur les personnes collees a toi, il part au hasard ») : le rayon ignorait les corps et
    -- filait derriere la cible (mur lointain, horizon). Une cible valide sous le viseur, meme collee : le dragon pique a ses pieds.
    local tc = util.TraceHull({ start = de, endpos = de + dir * portee, mins = MI_C, maxs = MA_C, mask = MASK_SHOT, filter = ply })
    local c = tc.Entity
    if tc.Hit and Valide(ply, c) then
        local p, n = H.SolSous(c)
        return p, n, c
    end
    -- 10/12 (Toshi : « le dragon de feu pose encore probleme ») : sinon la cible valide la plus proche de la ligne du viseur
    -- (segment pieds-tete), a moins de rayon_visee et a portee, vue sans mur ; le dragon la suit jusqu'au pique (entite).
    if rayon > 0 then
        local best, ecart = nil, rayon
        for _, b in player.Iterator() do
            if b ~= ply and Valide(ply, b) then
                local bas, haut = b:GetPos(), b:EyePos()
                for k = 0, 4 do
                    local q = LerpVector(k / 4, bas, haut)
                    local long = (q - de):Dot(dir)
                    if long > 0 and long <= portee then
                        local dd = q:Distance(de + dir * long)
                        if dd <= ecart then
                            local mur = util.TraceLine({ start = de, endpos = b:WorldSpaceCenter(), mask = MASK_SOLID_BRUSHONLY })
                            if not mur.Hit then best, ecart = b, dd end
                        end
                    end
                end
            end
        end
        if best then
            local p, n = H.SolSous(best)
            return p, n, best
        end
    end
    -- 10/12 : sans cible, point vise borne a la portee (avant : jusqu'a 22 650 u, le dragon partait a l'horizon) ; ciel ou vide :
    -- au sol a portee, droit devant (chemin commun ARK_PointVise).
    if ARK_PointVise then return ARK_PointVise(ply, portee), Vector(0, 0, 1), nil end
    local tr = util.TraceLine({ start = de, endpos = de + dir * 50000 * S, mask = MASK_SOLID, filter = Decor })
    local p = tr.Hit and tr.HitPos or (de + dir * 50000 * S)
    local n = (tr.Hit and tr.HitNormal) or Vector(0, 0, 1)
    local p3 = p + n * 100 * S
    local tr3 = util.TraceLine({ start = p3, endpos = p3 - Vector(0, 0, 2000 * S), mask = MASK_SOLID, filter = Decor })
    if not tr3.Hit then return nil end
    return tr3.HitPos, tr3.HitNormal
end
function H.PointPortail(ply)
    local y = Angle(0, ply:EyeAngles().y, 0)
    local c = ply:GetPos() + y:Right() * (-500 * S) + y:Forward() * (-500 * S)
    local tr = util.TraceLine({ start = c + Vector(0, 0, 50 * S), endpos = c - Vector(0, 0, 10000 * S), mask = MASK_SOLID, filter = Decor })
    return tr.Hit and tr.HitPos or c, (tr.Hit and tr.HitNormal) or Vector(0, 0, 1)
end

-- lancement direct (sans signes) : point vise, portail, entite
-- Arkaia : `niveau` = niveau du lanceur dans l'arbre V2 ; chakra et recharge debites ici (H.Payer), une fois le point vise
-- trouve et l'entite creee (pas de sol vise = rien n'est paye).
function H.Demarrer(ply, pos, normale, avant, portail, niveau)
    if not IsValid(ply) then return false, "joueur" end
    local cible
    if not pos then pos, normale, cible = H.PointVise(ply, H.Valeurs and H.Valeurs(niveau) or nil) end
    if not pos then return false, "pas de sol vise" end
    local cpos = portail or H.PointPortail(ply)
    local ent = ents.Create("ark_katon_hiden")
    if not IsValid(ent) then return false, "entite" end
    if H.Payer then
        local ok, motif = H.Payer(ply, niveau, false)
        if not ok then ent:Remove() return false, motif end
    end
    ent.Valeurs = H.Valeurs and H.Valeurs(niveau) or nil
    ent:SetPos(pos)
    ent:Spawn()
    ent:Demarrer(ply, pos, normale or Vector(0, 0, 1), cpos, ply:EyeAngles().y, avant == nil and H.AvantGlobal() or avant)
    ent.ArkCible = cible                                                       -- 10/12 : le point suit la cible jusqu'au pique
    hook.Run("ArkErm_Lance", ply, "katon_hiden", 1)
    hook.Run("ArkErm_Debug", "katon_hiden lance T0 " .. string.format("%.3f", CurTime()))
    return true, ent
end

-- lancement joueur : signes ark_mudras_local (Katon_11 : serpent, lievre, coq, chevre, tigre, rat, dragon ; haut du corps), puis Demarrer
-- Arkaia : `niveau` suit jusqu'au vrai depart ; chakra et recharge verifies AVANT les signes (H.Payer, sans debit).
function H.Lancer(ply, sans_mudras, niveau)
    if not IsValid(ply) or not ply:Alive() then return false, "joueur" end
    if not sans_mudras and ARK_MUDRAS_NV2 and ARK_MUDRAS_NV2.Faire then
        if H.Payer then
            local ok, motif = H.Payer(ply, niveau, true)
            if not ok then return false, motif end
        end
        return ARK_MUDRAS_NV2.Faire(ply, "katon", "HIDEN", function() return H.Demarrer(ply, nil, nil, nil, nil, niveau) end)
    end
    return H.Demarrer(ply, nil, nil, nil, nil, niveau)
end

-- Arkaia : le branchement de banc sur ark_katon_kt (« ark_katon_kt_lancer hiden », qui enveloppait ARK_KATON_KT.Lancer) et la
-- commande ark_katon_hiden_lancer (lancer GRATUIT) ne sont pas sur le serveur : la barre appelle H.Lancer (raccord).
if not H.COMMANDES_BANC then return end

-- branchement sur le kit Katon local (ark_katon_kt) s'il est monte : « ark_katon_kt_lancer hiden »
hook.Add("InitPostEntity", "ArkKatonHiden_Kit", function()
    local KT = ARK_KATON_KT
    if KT and KT.Lancer and not KT._LancerAvantHiden then
        KT._LancerAvantHiden = KT.Lancer
        KT.Lancer = function(p, quoi, sm, niv)
            if quoi == "hiden" then return H.Lancer(p, sm, niv) end
            return KT._LancerAvantHiden(p, quoi, sm, niv)
        end
    end
end)

concommand.Add("ark_katon_hiden_lancer", function(ply)
    if IsValid(ply) and not ply:IsSuperAdmin() and not game.SinglePlayer() then return end
    local h = IsValid(ply) and ply or player.GetHumans()[1]
    print("[ark_katon_hiden] lancer", H.Lancer(h))
end)


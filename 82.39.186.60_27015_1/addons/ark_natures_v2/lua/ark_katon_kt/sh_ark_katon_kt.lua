-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_katon_kt/sh_ark_katon_kt.lua
-- ark_katon_kt (25/11/2026) : Katon refait sur la base du feu des PCF de Toshi (feu8) : moteur de flammes dessinees (cl_feu.lua) + sorts. Banc local seulement.
--
-- RACCORDEMENT ARKAIA (natures V2, 04/12/2026). Ce fichier n'est plus dans autorun/ : le socle des natures V2
-- (autorun/!sh_ark_natures_v2.lua) le charge en modes 1 et 2 seulement. Retouches du kit, toutes marquees « Arkaia » :
--   · le depart passe par la barre de combat (ark_nv2/raccords/sv_katon.lua, N.Brancher) avec le niveau du lanceur ;
--   · cibles, identifiant de degats, valeurs de l'arbre et paiement (chakra, recharge) delegues a des crochets que remplit
--     le raccord (S.CibleValide, S.IdJutsu, S.Valeurs, S.Payer, S.Controle) : paiement verifie avant les signes, debite au
--     vrai depart (des signes coupes ne coutent rien) ;
--   · degats par le chemin commun (S.Degats : CombatDamage:Apply, brulures et feu au sol en DoT). Le D et le C, qui ne
--     faisaient aucun degat, frappent aux valeurs de l'arbre ; les autres gardent leurs proportions, mises a l'echelle de
--     l'arbre (S.Montant) ;
--   · controles par ARK_CC : fil du D (S.Retenir, « root »), projections (S.Lever, « knockback ») ; un controle refuse
--     n'est pas applique ; verrous du kit liberes a la mort, a la reapparition et a l'unstuck ;
--   · sorts d'essai st3 et fb retires de S.LISTE ; fichiers jamais charges ou jamais appeles non copies (cl_fb, cl_kt_da,
--     donnees_dragon, donnees_dragon_zk, sorts st, st2, st4, e1) ; reseaux morts ArkKatonKT_Touche et ArkKatonKT_Evt retires ;
--   · commande de banc ark_katon_kt_lancer coupee (S.COMMANDES_BANC).
-- Le rendu (effets, animations, sons) n'est pas touche.
AddCSLuaFile()
AddCSLuaFile("ark_katon_kt/cl_feu.lua")
AddCSLuaFile("ark_katon_kt/cl_fireball.lua")              -- 26/11 bibliotheque « Fire Ball VFX » (pack Fab) refaite a l'identique
AddCSLuaFile("ark_katon_kt/cl_fbx_c.lua")                -- 26/11 Katon C : filaments / etincelles Fire Ball sans boule
AddCSLuaFile("ark_katon_kt/cl_kt_zk.lua")                -- 26/11 brique commune « formes de reference, couleurs Fire Ball » (D, C, B, A)
AddCSLuaFile("ark_katon_kt/cl_fbx_d.lua")                -- 26/11 Katon D : corps, tete 3D et flammes Fire Ball du dragon
AddCSLuaFile("ark_katon_kt/cl_fbx_a.lua")                -- 26/11 Katon A : cometes pilotees, flammes 8x8 / etincelles semees, volutes (tsunami)
AddCSLuaFile("ark_katon_kt/cl_feu_ref.lua")               -- 27/11 BRIQUE DE FEU commune (matiere de la reference de Toshi, plusieurs formes)
-- Arkaia : cl_fb.lua (S.FB_* sans aucun appelant), donnees_dragon.lua et donnees_dragon_zk.lua (745 Ko envoyes a chaque
-- client, jamais inclus) ne sont plus livres.
ARK_KATON_KT = ARK_KATON_KT or {}
local S = ARK_KATON_KT
S.SORTS = S.SORTS or {}
S.SONS = "slayn/arkaia/arkaia_katon/kt/"
function S.SonBrut(e, chemin, niv, pitch, vol)
    if SERVER and IsValid(e) then
        e:EmitSound(chemin, niv or 85, pitch or 100, vol or 1, CHAN_AUTO)
        hook.Run("ArkErm_Son", e, chemin, "jouer", 0)
    end
end
-- Arkaia : sorts d'essai st3 et fb retires (lancables seulement par la commande de banc ; st3 ne servait qu'a st4, non charge).
S.LISTE = { "d", "b", "c", "a" }

if CLIENT then include("ark_katon_kt/cl_feu.lua") include("ark_katon_kt/cl_fireball.lua") end
if CLIENT then include("ark_katon_kt/cl_fbx_d.lua") end
if CLIENT then include("ark_katon_kt/cl_fbx_c.lua") end
if CLIENT then include("ark_katon_kt/cl_kt_zk.lua") end
if CLIENT then include("ark_katon_kt/cl_fbx_a.lua") end
if CLIENT then include("ark_katon_kt/cl_feu_ref.lua") end
AddCSLuaFile("ark_katon_kt/cl_feu_storm.lua")             -- 27/11 rendu « storm » du D (Boule de feu d'Obito, PCF d'origine)
if CLIENT then include("ark_katon_kt/cl_feu_storm.lua") end
AddCSLuaFile("ark_katon_kt/cl_feu_roblox.lua")            -- 27/11 rendu « roblox » du D (effets Roblox Studio de Toshi rejoues : Version1 + Ray)
if CLIENT then include("ark_katon_kt/cl_feu_roblox.lua") end
for _, n in ipairs(S.LISTE) do
    AddCSLuaFile("ark_katon_kt/sorts/" .. n .. ".lua")
    include("ark_katon_kt/sorts/" .. n .. ".lua")
end
if CLIENT then return end

-- pas de degats de chute pour ceux que le vent vient de porter ou de projeter
hook.Add("GetFallDamage", "ArkKatonKT", function(p)
    if p:GetNWFloat("ArkKatonLeve", 0) > CurTime() - 3 then return 0 end
end)

-- Arkaia : ArkKatonKT_Touche (jamais envoye) et ArkKatonKT_Evt (S.Evt jamais appele) retires.
util.AddNetworkString("ArkKatonKT_Geste")

function S.Geste(p, act, duree)
    local MN = ARK_MUDRAS_NV2                                             -- 06/12 soir : sequence wOS sur le vrai modele (ark_mudras)
    if MN and MN.GesteAct and MN.GesteAct(p, act, duree) then return end
    net.Start("ArkKatonKT_Geste")
    net.WriteEntity(p)
    net.WriteUInt(act, 16)
    net.WriteFloat(duree)
    net.Broadcast()
end

function S.Sol(p)
    local tr = util.TraceLine({ start = p + Vector(0, 0, 60), endpos = p - Vector(0, 0, 900), mask = MASK_SOLID_BRUSHONLY })
    return tr.Hit and tr.HitPos.z or p.z
end

function S.Son(e, nom, niv, pitch, vol)
    if IsValid(e) then
        e:EmitSound(S.SONS .. nom, niv or 85, pitch or 100, vol or 1, CHAN_AUTO)
        hook.Run("ArkErm_Son", e, S.SONS .. nom, "jouer", 0)       -- journal du banc (bande son du montage)
    end
end
-- 08/12 (FPS, a-coup a l'apparition) : sons des rangs D, C, B et A (souffle de reference) precharges au chargement. Sans precache, le 1er
-- EmitSound de chaque wav est lu sur le disque dans l'image (a-coup au 1er lancer de la session) ; Doton et mudras le font deja.
for _, n in ipairs({ "fireball_1.wav", "fireball_2.wav", "brulure_a.wav", "brulure_b.wav", "explosion_0.wav", "explosion_1.wav", "explosion_2.wav",
    "zk_souffle_lancement.wav", "zk_souffle_boucle5.wav", "zk_souffle_fin.wav" }) do
    util.PrecacheSound(S.SONS .. n)
end

-- victimes : tous les joueurs vivants sauf le lanceur
-- Arkaia : avec le raccord, les regles du serveur (allies, K.O., immunite, mode staff, mondes separes) via S.CibleValide.
-- 09/12 (CPU serveur) : `filtre` facultatif = le test de ZONE du sort (positions seulement, sans effet), passe AVANT les regles
-- (S.CibleValide : une vingtaine d'appels au moteur par joueur), qui ne sont plus evaluees que dans la zone. L'appelant refait le
-- meme test dans sa boucle : memes victimes, meme ordre, liste toujours prise avant les effets. Avant : les regles pour chaque
-- joueur du serveur, a chaque tick du C (6,4 s) et du souffle du A (5 s). Coupe-circuit ark_nv2_victimes_zone 0 : comme avant.
local CV_ZONE = SERVER and CreateConVar("ark_nv2_victimes_zone", "1", FCVAR_NONE,
    "Natures V2 : victimes du Katon kt triees par la zone du sort avant les regles de cible (1) ; regles pour tous les joueurs (0)", 0, 1)
function S.Victimes(lanceur, filtre)
    if filtre and not (CV_ZONE and CV_ZONE:GetBool()) then filtre = nil end
    local r = {}
    for _, b in player.Iterator() do                        -- 06/12 : sans la copie de player.GetAll() (dechets serveur)
        if filtre and not filtre(b) then                    -- 09/12 : hors de la zone, regles non evaluees
        elseif S.CibleValide then
            if S.CibleValide(lanceur, b) then r[#r + 1] = b end
        elseif b ~= lanceur and b:Alive() then
            r[#r + 1] = b
        end
    end
    return r
end

-- Arkaia : la poussee passe par le helper commun ARK_ApplyKnockback (refus d'une technique, immunite, renvoi du palier
-- absolu) ; SetVelocity est additif sur un joueur, d'ou v - vitesse actuelle, comme le kit.
function S.Projeter(b, v, lanceur)
    if not IsValid(b) then return end
    if ARK_ApplyKnockback then ARK_ApplyKnockback(b, v - b:GetVelocity(), lanceur) return end
    b:SetVelocity(v - b:GetVelocity())
end

-- Arkaia : valeur nommee de l'arbre V2 pour ce sort, au niveau du lanceur (e.Valeurs, posees au depart), ou `defaut`.
function S.Valeur(e, champ, defaut)
    local v = IsValid(e) and e.Valeurs
    return (istable(v) and tonumber(v[champ])) or defaut
end

-- Arkaia : un montant de degats du kit mis a l'echelle de l'arbre. `damage` de l'arbre = le TOTAL qu'encaisse une cible restee
-- dans la zone tout du long ; D.MAX_KIT = ce meme total dans le kit (inventaire katon.md, § 3). Sans raccord : le montant du kit.
function S.Montant(e, n)
    local D = IsValid(e) and S.SORTS[e:GetSort()]
    local total = S.Valeur(e, "damage", nil)
    if not (total and D and D.MAX_KIT) then return n end
    return math.max(1, math.Round(n * total / D.MAX_KIT))
end

-- Arkaia : degats d'un sort. Raccord branche (S.IdJutsu) : chemin commun CombatDamage:Apply (escouade, gemmes de nature,
-- reductions, boucliers), identifiant nv2_katon_<code> ; `brulure` (brulure, feu au sol) = tick de DoT (type « burn », sans
-- renvoi, ARK_RunDoTTick). Sans raccord : le DamageInfo du kit (DMG_BURN).
function S.Degats(lan, infl, b, n, quoi, pos, brulure)
    n = tonumber(n) or 0
    if not IsValid(b) or n <= 0 then return end
    lan = IsValid(lan) and lan or nil
    if brulure and S.ReactionBrulure then S.ReactionBrulure(b) end          -- 06/12 soir : la victime reagit au feu
    if S.IdJutsu and CombatDamage and CombatDamage.Apply then
        local o = { jutsu_id = S.IdJutsu(quoi) }
        if brulure and ARK_RunDoTTick then
            ARK_RunDoTTick(function() CombatDamage:Apply(b, n, "burn", lan, nil, true, o) end)
        else
            CombatDamage:Apply(b, n, "jutsu", lan, nil, nil, o)
        end
        return
    end
    if not DamageInfo then return end
    local dg = DamageInfo()
    dg:SetDamage(n)
    dg:SetDamageType(DMG_BURN)
    if lan then dg:SetAttacker(lan) end
    if IsValid(infl) then dg:SetInflictor(infl) end
    if pos then dg:SetDamagePosition(pos) end
    b:TakeDamageInfo(dg)
end

-- 06/12 soir (partie 3 du lot : « une reaction de victime a chaque technique ») : reactions sur le vrai modele, sequences wOS de
-- l'article 6 (Atelier, ARK_MUDRAS_NV2.GesteWos / ARK_ANIM). Sequence absente du modele ou geste refuse (K.O.) : rien, comme avant.
local function Wos(b, seq, vit)
    local MN = ARK_MUDRAS_NV2
    return MN and MN.GesteWos and MN.GesteWos(b, seq, vit) or nil
end

-- projetee (v = vitesse donnee) : vraie projection (vz >= 250) = sequence « projetee » de face ou de dos selon son regard, lue a
-- la vitesse de son vol (retombe debout a 1,5 s de la sequence = 2 vz / gravite, jamais sous x0,6) ; poussee rasante = recul.
local PROJ_SOL, PROJ_VZ = 1.5, 250
function S.ReactionProjete(b, v)
    if not (IsValid(b) and b:IsPlayer() and v) then return nil end
    if v.z < PROJ_VZ then return Wos(b, "arkaia_m_beaten_stagger_belly") end
    local f = Angle(0, b:EyeAngles().y, 0):Forward()
    local dos = f.x * v.x + f.y * v.y > 0
    local cv = GetConVar and GetConVar("sv_gravity")
    local g = cv and cv:GetFloat() or 600
    local vit = g > 0 and math.Clamp(PROJ_SOL / (2 * v.z / g), 0.6, 1) or 1
    return Wos(b, dos and "arkaia_atelier_nv2_futon_projete_dos" or "arkaia_atelier_nv2_futon_projete", vit)
        or Wos(b, "arkaia_m_beaten_stagger_belly")
end

-- retenue par le fil (D) : ligotee (boucle) le temps accorde ; arretee a son terme si rien d'autre n'a ete joue depuis
local SEQ_LIE = "arkaia_m_beaten_bind_loop"
function S.ReactionLiee(c, duree)
    if not (IsValid(c) and c:IsPlayer() and ARK_ANIM and ARK_ANIM.Play) or not duree or duree <= 0.1 then return nil end
    local id = c:LookupSequence(SEQ_LIE)
    if not id or id < 0 then return nil end                                 -- ARK_ANIM:Play diffuse meme une sequence absente
    local avant = c.Ark_GesteNo
    ARK_ANIM:Play(c, SEQ_LIE, true, 1)
    local no = c.Ark_GesteNo
    if no == avant then return nil end
    timer.Simple(duree, function() if IsValid(c) and ARK_ANIM.StopSi then ARK_ANIM:StopSi(c, no) end end)
    return no
end

-- brulure (tick de feu : flammes, feu au sol, brulure qui dure) : haut du corps seulement (elle peut courir), au plus toutes les
-- 1,4 s ; pas pendant une projection ni un fil (leur anim tient le corps)
local BRULE_PAS = 1.4
function S.ReactionBrulure(b)
    if not (IsValid(b) and b:IsPlayer() and b:Alive()) then return nil end
    local t = CurTime()
    if (b.ArkKatonBruleReac or 0) > t then return nil end
    if b:GetNWFloat("ArkKatonLeve", 0) > t or (b.ArkKatonLieFin or 0) > t then return nil end
    b.ArkKatonBruleReac = t + BRULE_PAS
    return Wos(b, "arkaia_atelier_nv2_katon_brulure")
end

-- Arkaia : projection d'une victime = controle ARK_CC « knockback » (tenacite, immunites d'equipement, mode staff, formes).
-- Refuse : ni poussee ni blocage des signes. Accorde : la duree accordee pose ArkKatonLeve (signes bloques, pas de degats de
-- chute) ; duree demandee = duree_projection de l'arbre (2 s du kit par defaut). Rend true si la projection est appliquee.
function S.Lever(e, b, v)
    if not IsValid(b) then return false end
    local lan = IsValid(e) and e:GetLanceur() or nil
    local duree = S.Valeur(e, "duree_projection", 2)
    if S.Controle then
        duree = S.Controle(b, "knockback", duree, lan)
        if not duree then return false end
    end
    b:SetNWFloat("ArkKatonLeve", CurTime() + duree)
    S.Projeter(b, v, lan)
    S.ReactionProjete(b, v)
    return true
end

-- Arkaia : le fil du D retient sa cible = controle ARK_CC « root », demande une fois pour le temps qui reste jusqu'a
-- l'explosion, plafonne par duree_immobilisation de l'arbre. Refuse : la cible n'est pas retenue (le feu file quand meme).
function S.Retenir(e, c, reste)
    if not IsValid(c) then return false end
    local duree = math.min(math.max(tonumber(reste) or 0, 0.1), S.Valeur(e, "duree_immobilisation", 99))
    if S.Controle then
        duree = S.Controle(c, "root", duree, IsValid(e) and e:GetLanceur() or nil)
        if not duree then return false end
    end
    c.ArkKatonLieFin = CurTime() + duree
    S.ReactionLiee(c, duree)
    return true
end

-- Arkaia : verrous du kit liberes a la mort, a la reapparition et a l'unstuck (et ceux d'ARK_CC poses par le Katon, que
-- l'unstuck ne retire pas : S.LibererControles, rempli par le raccord).
local function Liberer(p)
    if not IsValid(p) then return end
    p.ArkKatonLie, p.ArkKatonLieFin = nil, nil
    if p:GetNWFloat("ArkKatonLeve", 0) > 0 then p:SetNWFloat("ArkKatonLeve", 0) end
    if S.LibererControles then S.LibererControles(p) end
end
hook.Add("PlayerDeath", "ArkKatonKT_Liberer", Liberer)
hook.Add("PlayerSilentDeath", "ArkKatonKT_LibererS", Liberer)
hook.Add("PlayerSpawn", "ArkKatonKT_LibererSpawn", Liberer)
hook.Add("ARK_PlayerUnstuck", "ArkKatonKT_Liberer", Liberer)

-- 26/11 (Toshi : mudras avant chaque technique) : rang de reference des sorts -> signes Katon de ce rang joues d'abord par
-- ark_mudras_local (D:\ss_mudras). Sans cet addon (ou sort sans rang : essais st*, e1) : lancement direct comme avant.
S.RANGS = { d = "D", c = "C", b = "B", a = "A" }
-- Arkaia : `niveau` = niveau du lanceur dans l'arbre V2 (barre de combat), garde jusqu'au vrai depart. Chakra et recharge
-- (S.Payer) : verifies avant les signes, debites au vrai depart.
function S.Lancer(p, quoi, sans_mudras, niveau)
    if not IsValid(p) then return false, "joueur" end
    local D = S.SORTS[quoi or "d"]
    if not D then return false, "sort " .. tostring(quoi) end
    local rang = S.RANGS[quoi or "d"]
    if rang and not sans_mudras and ARK_MUDRAS_NV2 and ARK_MUDRAS_NV2.Faire then
        if S.Payer then
            local ok, motif = S.Payer(p, quoi, niveau, true)
            if not ok then return false, motif end
        end
        return ARK_MUDRAS_NV2.Faire(p, "katon", rang, function() return S.Lancer(p, quoi, true, niveau) end)
    end
    if not p:Alive() then return false, "joueur" end
    local y = Angle(0, p:EyeAngles().y, 0)
    local e = ents.Create("ark_katon_kt_sort")
    if not IsValid(e) then return false, "entite" end
    if S.Payer then
        local ok, motif = S.Payer(p, quoi, niveau, false)
        if not ok then e:Remove() return false, motif end
    end
    e.Valeurs = S.Valeurs and S.Valeurs(quoi, niveau) or nil
    e:SetPos(p:GetPos())
    e:SetAngles(y)
    e:SetSort(quoi)
    e:SetLanceur(p)
    e:SetDepart(p:GetPos())
    e:SetCap(y)
    e:SetGraine(math.random(1, 9999))
    e:SetT0(CurTime() + (D.retard or 0.1))
    if D.Preparer then D.Preparer(e, p) end
    e:Spawn()
    hook.Run("ArkErm_Debug", "katon_kt lance " .. quoi .. " T0 " .. string.format("%.3f", e:GetT0()))
    return true
end

-- Arkaia : la commande de banc (lancer GRATUIT, depuis le premier humain, toute cle de S.SORTS) n'est pas sur le serveur.
if not S.COMMANDES_BANC then return end

concommand.Add("ark_katon_kt_lancer", function(ply, _, args)
    if IsValid(ply) and not ply:IsSuperAdmin() and not game.SinglePlayer() then return end
    local h = player.GetHumans()[1]
    local ok, r = S.Lancer(h, args[1] or "d")
    print("[ark_katon_kt] lancer", args[1], ok, r)
end)


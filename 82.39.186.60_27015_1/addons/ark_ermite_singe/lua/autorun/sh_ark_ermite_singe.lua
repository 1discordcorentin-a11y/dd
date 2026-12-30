-- oink.industries
-- lua source: addons/ark_ermite_singe/lua/autorun/sh_ark_ermite_singe.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- HERITAGE ERMITE SINGE — rework d'Enma, Roi des Singes (29/11/2026, demande d'un joueur relayee par Slayn).
--
--   Rang E  sub_ermite_singe_mode          Mode Ermite Singe : « Puissance du Roi des Singes »
--           (+ degats physiques / jutsu, esquive, soins recus renforces ; v2 : l'eveil, flammes d'or, images d'esquive)
--   Rang D  sub_invocation_enma            Invocation : Enma, « au sommet de sa puissance »
--           (E : combo de trois coups de baton sur la cible designee ; clic droit : Kongo Roheki, cage de batons)
--   Rang C  sub_ermite_singe_enchainement  Enchainement du Singe : le baton vivant, sept coups, la cible portee en
--           l'air par la colonne, enchainee, puis ecrasee au sol par le baton devenu geant
--   (rangs B et S : la Poigne du Singe et la Transformation, inchangees en attendant la suite de la demande)
--
-- Ce fichier est PARTAGE : constantes, chronologie de l'enchainement (le serveur frappe et le client dessine sur
-- les memes instants) et le JONGLAGE de la cible (crochet Move partage, predit chez la cible elle-meme).

ARK_SINGE = ARK_SINGE or {}
local S = ARK_SINGE

S.MODE   = "sub_ermite_singe_mode"
S.ENCH   = "sub_ermite_singe_enchainement"
S.INVOC  = "sub_invocation_enma"
S.MODELE = "models/slayn/arkaia/arkaia_enma/arkaia_enma.mdl"

-- NW2 du lanceur
S.NW_MODE    = "ArkSinge_Mode"     -- bool : le mode est actif
S.NW_MODE_T0 = "ArkSinge_ModeT0"   -- float : instant de l'eveil (gerbe d'or, avatar qui se dresse)
-- NW2 de la cible jonglee
S.NW_JG_T0  = "ArkSinge_JgT0"      -- instant du coup montant (0 = aucun jonglage)
S.NW_JG_Z0  = "ArkSinge_JgZ0"      -- hauteur du sol sous la cible
S.NW_JG_H   = "ArkSinge_JgH"       -- hauteur atteinte (bornee par le plafond)

-- L'ENCHAINEMENT v4 (30/11, retour de Slayn : « c'est toujours l'invocateur qui utilise le baton ») : le LANCEUR
-- manie le Kongonyoi avec les gestes de Hiruzen tires du jeu (reciblés ValveBiped par la
-- chaine de Toshi, joues par le moteur ark_kuchi). Il fonce sur la cible, trois coups au sol (le 3e : le baton
-- s'allonge), le coup montant qui la projette, deux coups en l'air en la suivant, et il l'ecrase au sol.
-- Plan : geste, debut (s depuis le lancer), instant de frappe dans le geste (pic de vitesse du bout du baton mesure).
S.ANIMS_HIRUZEN_MDL = "models/slayn/arkaia/arkaia_ermite_singe/arkaia_ermite_singe_gestes.mdl"
S.ANIM_HIRUZEN = "arkaia_ermite_singe_"
S.ANIMS_HIRUZEN = { cmb05 = 1.0667, cmb06 = 0.8667, cmb07 = 1.7667, cmb08 = 1.0667, cmb09 = 2.1333, cmb10 = 1.2,
    cmb16 = 1.1, cmb17 = 1.1333, cmb18 = 0.8667, cmb19 = 1.3, cmb20 = 1.0667, cma00 = 0.6333, cma01 = 0.8, cma02 = 0.8333,
    cma03 = 0.7667, cma04 = 1.0, hola0 = 1.1333, cmb11 = 0.9667, cmb21 = 1.0, awa0s = 0.1333, awa0l = 1.0667,
    aws0 = 1.9667 }   -- aws0 : l'eveil de Hiruzen (il se ramasse, mains jointes, le chakra monte)
-- v5 (02/12, retour de Slayn : « c'est de la melee, je vois pas pourquoi ce serait des spells ») : plus de cible
-- verrouillee a 900 u. C'est un coup de MELEE : une ruee courte droit devant (S.ENCH_T.dash, `singe_ench_portee` u au
-- plus, arretee devant le premier ennemi), et le premier coup doit TOUCHER quelqu'un dans l'arc du baton devant soi.
-- Rate : l'enchainement s'arrete apres le premier geste. Touche : la cible est tenue, la suite se deroule sur elle (les
-- coups au sol frappent aussi ceux qui sont dans l'arc).
-- La suite est celle du JEU (combo au baton de Hiruzen, instants de frappe = pics de vitesse du bout du baton mesures
-- par pics_baton.py) : cmb05, cmb06, cmb08 au sol, cmb16 (ATK16, DAMAGE_ID_RISE : le coup montant), puis les coups
-- aeriens cma00, cma01 et cma04 (SMASH_DOWN_BOUND : l'ecrasement). cmb07 (le bâton qui s'allonge et envoie loin,
-- SMASH_SIDE_ROLL dans le jeu) passe a l'Allonge. Plusieurs coups dans un geste : une ligne par coup (`suite`).
S.ENCH_PLAN = {
    { anim = "cmb05", debut = 0.00, contact = 0.267 },              -- la ruee et le premier coup : il faut toucher
    { anim = "cmb06", debut = 0.40, contact = 0.167 },
    { anim = "cmb08", debut = 0.68, contact = 0.333 },              -- le coup lourd
    { anim = "cmb16", debut = 1.16, contact = 0.333 },              -- coup montant : la cible part en l'air
    { anim = "cma00", debut = 1.58, contact = 0.133 },              -- en l'air avec elle
    { anim = "cma01", debut = 1.80, contact = 0.233 },
    { anim = "cma04", debut = 2.05, contact = 0.500 },              -- il l'ecrase au sol
}
local coups = {}
for i, p in ipairs(S.ENCH_PLAN) do coups[i] = p.debut + p.contact end
S.ENCH_T = {
    dash    = 0.22,   -- la ruee (au plus `singe_ench_portee` u)
    coups   = coups,  -- { 0.267, 0.567, 1.013, 1.493, 1.713, 2.033, 2.55 }
    MONTANT = 4,      -- indice du coup qui projette
    ECRASE  = 7,      -- indice de l'ecrasement (= coup montant + S.JG.chute : la cible retouche le sol)
    fin     = 3.05,
    rate    = 0.78,   -- premier coup dans le vide : le geste s'arrete la
}
-- l'arc du baton (coups au sol) : portee depuis le lanceur, demi-angle, ecart de hauteur
S.ARC = { portee = 135, cone = 55, haut = 90 }

-- LES EFFETS DU JEU (v4, 30/11) : convertis par la chaine de Toshi (manifestes hiruzen_eveil et hiruzen_baton).
-- Hiruzen n'a PAS d'aura dans le jeu (AWAKE_AURA vide) : l'eveil commun (implosion, colonne, eclat a 1,6 s) et la
-- fumee d'Enma qui se change ; les coups : l'impact commun du jeu et, a l'ecrasement, le choc au sol.
S.PCF = { "particles/arkaia_ermite_singe_eveil.pcf", "particles/arkaia_ermite_singe_baton.pcf" }
S.FX = {
    jaillissement = "arkaia_ermite_singe_eveil_jaillissement",   -- CP0 pieds, ~2,2 s, eclat a 1,6 s
    fumee         = "arkaia_ermite_singe_eveil_fumee_baton",     -- CP0 main / corps ; CP1.x 1 = Enma, 1,25 = baton
    impact        = "arkaia_ermite_singe_baton_impact",          -- CP0 point d'impact, 0,5 s
    impact_fort   = "arkaia_ermite_singe_baton_impact_fort",
    choc_sol      = "arkaia_ermite_singe_baton_choc_sol",        -- CP0 au sol, 2 s
}
S.FxPret = true
for _, f in ipairs(S.PCF) do
    if file.Exists(f, "GAME") then game.AddParticles(f) else S.FxPret = false end
end
if S.FxPret then for _, n in pairs(S.FX) do PrecacheParticleSystem(n) end end

--- inscrit les gestes de Hiruzen dans le moteur ark_kuchi (charge apres ce fichier : au premier usage et au demarrage)
function S.InscrireGestes()
    if S.GestesInscrits or not (ARK_KUCHI and ARK_KUCHI.AjouterAnims) then return S.GestesInscrits end
    local T = {}
    for nom, d in pairs(S.ANIMS_HIRUZEN) do T[S.ANIM_HIRUZEN .. nom] = { duree = d, boucle = nom == "awa0l" } end
    ARK_KUCHI.AjouterAnims(S.ANIMS_HIRUZEN_MDL, T)
    S.GestesInscrits = true
    return true
end
-- sans valeur de retour : un ecouteur qui renvoie true coupe tous les suivants (SNTE, precaches, passifs nv2...)
hook.Add("InitPostEntity", "ArkSinge_Gestes", function() S.InscrireGestes() end)
S.InscrireGestes()
-- le jonglage, relatif au coup montant : montee, suspension, chute ecrasee
S.JG = { monte = 0.42, tenue = 0.66, chute = 1.06, h = 175 }
-- l'eveil du mode : instant du jaillissement apres le lancer (v4 : pendant le geste d'eveil de Hiruzen, aws0 de
-- 1,97 s ; l'eclat de l'eveil du jeu part a 1,6 s de l'effet)
S.EVEIL_ECLAT = 1.6

-- L'EVEIL EST UN GESTE DU CORPS ENTIER (il s'accroupit) : il passe par la couche du corps d'ARK_COMBO, comme les gestes
-- des armes uniques. Joue par ARK_ANIM (couche de geste), seuls les bras bougeraient (banc m1 du 29/11 : jambes
-- droites, reste en gassho). Combo d'un seul clip, declare des deux cotes.
S.COMBO_EVEIL = "arkaia_singe_eveil"
function S.EnregistrerCombos()
    if not ARK_COMBOS or ARK_COMBOS[S.COMBO_EVEIL] then return end
    ARK_COMBOS[S.COMBO_EVEIL] = { duration = 1.6, events = {},
        clips = { { seq = "arkaia_atelier_singe_eveil", layer = 1, start = 0, dur = 1.6, cycleIn = 0, cycleOut = 1,
            blendIn = 0.12, cancelAt = 1 } } }
end
S.EnregistrerCombos()
hook.Add("InitPostEntity", "ArkSinge_Combos", S.EnregistrerCombos)

-- Hauteur de la cible jonglee a l'instant t (s depuis le coup montant), entre 0 (sol) et h.
function S.HauteurJongle(t, h)
    local J = S.JG
    if t <= 0 then return 0 end
    if t < J.monte then
        local x = t / J.monte
        return h * (1 - (1 - x) * (1 - x))            -- montee qui ralentit
    elseif t < J.tenue then
        local x = (t - J.monte) / (J.tenue - J.monte)
        return h + 10 * math.sin(x * math.pi)          -- flottement au sommet
    elseif t < J.chute then
        local x = (t - J.tenue) / (J.chute - J.tenue)
        return h * (1 - x * x * x)                     -- chute qui accelere
    end
    return 0
end

function S.JongleActif(ply)
    local t0 = ply:GetNW2Float(S.NW_JG_T0, 0)
    return t0 > 0 and CurTime() - t0 < S.JG.chute + 0.05, t0
end

-- LE JONGLAGE : a chaque tic, la cible est posee sur la trajectoire et recoit la vitesse qui la mene au point du tic
-- suivant ; le moteur fait ensuite son mouvement (collisions comprises). Rien n'est rendu : les autres crochets
-- SetupMove/Move (Minato...) tournent toujours. Partage : la cible predit elle-meme son mouvement, sans a-coup.
-- Au serveur, ce crochet passe a chaque commande de chaque joueur : seuls les joueurs jongles y relisent leur NW2.
-- L'ecriture du depart (sv_ermite_singe) les inscrit, un depart remis a 0 les retire.
local JONGLES = S._jongles or setmetatable({}, { __mode = "k" })
S._jongles = JONGLES
if SERVER then
    for _, p in ipairs(player.GetAll()) do
        if p:GetNW2Float(S.NW_JG_T0, 0) > 0 then JONGLES[p] = true end
    end
end
local vJg, oJg = Vector(), Vector()
hook.Add("SetupMove", "ArkSinge_Jongle", function(ply, mv)
    if SERVER and not JONGLES[ply] then return end
    local t0 = ply:GetNW2Float(S.NW_JG_T0, 0)
    if t0 <= 0 then
        if SERVER then JONGLES[ply] = nil end
        return
    end
    local t = CurTime() - t0
    if t < 0 or t > S.JG.chute then return end
    local h = ply:GetNW2Float(S.NW_JG_H, S.JG.h)
    local z0 = ply:GetNW2Float(S.NW_JG_Z0, mv:GetOrigin().z)
    local dt = math.max(engine.TickInterval(), 0.005)
    local z = z0 + S.HauteurJongle(t, h)
    local zs = z0 + S.HauteurJongle(t + dt, h)
    local o = mv:GetOrigin()
    oJg:SetUnpacked(o.x, o.y, math.max(z, z0 + 0.5))
    mv:SetOrigin(oJg)
    vJg:SetUnpacked(0, 0, (zs - z) / dt)
    mv:SetVelocity(vJg)
    mv:SetForwardSpeed(0)
    mv:SetSideSpeed(0)
    mv:SetUpSpeed(0)
    ply:SetGroundEntity(NULL)
end)

-- LE LANCEUR PENDANT L'ENCHAINEMENT (v4) : il fonce jusqu'a la cible (S.ENCH_T.dash), frappe sur place, puis la
-- suit en l'air (un peu sous elle) du coup montant a l'ecrasement. NW2 du lanceur : LcT0 (lancer), LcDe (depart),
-- LcA (devant la cible), LcCible. Partage : le lanceur predit son propre mouvement.
S.NW_LC_T0, S.NW_LC_DE, S.NW_LC_A, S.NW_LC_CIBLE = "ArkSinge_LcT0", "ArkSinge_LcDe", "ArkSinge_LcA", "ArkSinge_LcCible"
S.NW_LC_FIN = "ArkSinge_LcFin"   -- duree pendant laquelle le lanceur est tenu (enchainement, rate, allonge)
function S.PosLanceur(ply, t)
    local T = S.ENCH_T
    local de, a = ply:GetNW2Vector(S.NW_LC_DE), ply:GetNW2Vector(S.NW_LC_A)
    local o
    if t < T.dash then
        local k = math.Clamp(t / T.dash, 0, 1)
        k = k * k * (3 - 2 * k)
        o = LerpVector(k, de, a)
    else
        o = Vector(a)
    end
    local c = ply:GetNW2Entity(S.NW_LC_CIBLE)
    if IsValid(c) and t > T.coups[T.MONTANT] + 0.06 and t < T.coups[T.ECRASE] then
        local jt0 = c:GetNW2Float(S.NW_JG_T0, 0)
        if jt0 > 0 then
            local z0 = c:GetNW2Float(S.NW_JG_Z0, a.z)
            local h = c:GetNW2Float(S.NW_JG_H, S.JG.h)
            local tj = ply:GetNW2Float(S.NW_LC_T0, 0) + t - jt0
            o.z = math.max(a.z, z0 + S.HauteurJongle(tj, h) - 16)
        end
    end
    return o
end

-- meme chose pour les lanceurs tenus
local LANCEURS = S._lanceurs or setmetatable({}, { __mode = "k" })
S._lanceurs = LANCEURS
if SERVER then
    for _, p in ipairs(player.GetAll()) do
        if p:GetNW2Float(S.NW_LC_T0, 0) > 0 then LANCEURS[p] = true end
    end
end
local vLc, oLc = Vector(), Vector()
hook.Add("SetupMove", "ArkSinge_Lanceur", function(ply, mv)
    if SERVER and not LANCEURS[ply] then return end
    local t0 = ply:GetNW2Float(S.NW_LC_T0, 0)
    if t0 <= 0 then
        if SERVER then LANCEURS[ply] = nil end
        return
    end
    local t = CurTime() - t0
    if t < 0 or t > ply:GetNW2Float(S.NW_LC_FIN, S.ENCH_T.coups[S.ENCH_T.ECRASE] + 0.05) then return end
    local dt = math.max(engine.TickInterval(), 0.005)
    local o = S.PosLanceur(ply, t)
    local s = S.PosLanceur(ply, t + dt)
    oLc:Set(o)
    mv:SetOrigin(oLc)
    vLc:Set(s) vLc:Sub(o) vLc:Mul(1 / dt)
    mv:SetVelocity(vLc)
    mv:SetForwardSpeed(0) mv:SetSideSpeed(0) mv:SetUpSpeed(0)
    if mv:KeyDown(IN_JUMP) then mv:SetButtons(bit.band(mv:GetButtons(), bit.bnot(IN_JUMP))) end
    if o.z > ply:GetNW2Vector(S.NW_LC_A).z + 2 then ply:SetGroundEntity(NULL) end
end)


-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/kenjutsu/classic/sh_expert_style.lua
-- ═══════════════════════════════════════════════════════════════
--  LE STYLE A DEUX LAMES — M1, garde et pas du Kenjutsu Expert
-- ═══════════════════════════════════════════════════════════════
--
-- Un joueur pour qui K.Expert.Actif est vrai (voie de l'expert ouverte,
-- katana de forge T1 a T4 en main, degaine) se bat a deux lames :
--  · un M1 de quatre coups et neuf contacts, taille dans la sequence M1_all ;
--  · une garde reglee a part (parade parfaite, blocages, rupture) ;
--  · ses propres pas (sh_locomotion.lua) et ses propres sauts (famille
--    « dual » de sh_air_crouch.lua) ;
--  · une seconde lame visible en main gauche (cl_expert_style.lua).
-- Dans tous les autres cas (arme unique, katana de base, pas de voie), rien
-- ne change : le classique repond, exactement comme avant.
--
-- Ce fichier est partage : il declare les reglages (exposes au site par
-- sh_equilibrage.lua), le montage du M1 et ses reactions, et le pas du joueur
-- pendant son enchainement (predit des deux cotes).
--
-- Charge APRES sh_expert.lua (X.Clip, X.Actif, clips experts) et
-- sh_equilibrage.lua. Cote serveur, sv_expert_style.lua traite les contacts.

local K = ARK_KEN_CLASSIC
if not K or not K.Expert then return end
local X = K.Expert
X.Combo = X.Combo or "arkaia_ken_classic_expert_m1"
X.ComboVoieFer = X.ComboVoieFer or "arkaia_ken_classic_expert_m1_voie_fer"

-- ── LA VITESSE D'ATTAQUE DE LA VOIE DU FER ────────────────────────────────
--
-- « ajoute le fait qu'on puisse modifier l'attaque speed » (Matheoz, 16/10/2026).
-- Le moteur d'enchainement n'a pas de vitesse par joueur : la cadence est dans
-- le montage. On monte donc le M1 a deux lames une seconde fois, joue plus
-- vite, et sv_classic.lua le choisit au depart d'un enchainement tant que la
-- Voie du Fer brule. `attack_speed` (0.2 = coups 20 % plus rapides) se regle
-- sur le site, dans la fiche de la technique ; a 0, rien ne change.
local CLE_VITESSE_VOIE_FER = "ken_expert_voie_fer_attack_speed_lv1"

--- La vitesse d'attaque de la Voie du Fer, en fraction, bornee a [0, 2].
function X.VitesseVoieFer()
    local v = ARK_E and tonumber(ARK_E(CLE_VITESSE_VOIE_FER))
    if v == nil then
        local row = KENJUTSU_EXPERT_TREE and KENJUTSU_EXPERT_TREE["ken_expert_voie_fer"]
        local niveau = row and row.levels and row.levels[1]
        v = niveau and tonumber(niveau.attack_speed)
    end
    return math.Clamp(v or 0, 0, 2)
end

--- Ce combo est-il le M1 a deux lames (cadence normale ou Voie du Fer) ?
function X.EstM1(nom)
    return nom == X.Combo or nom == X.ComboVoieFer
end

-- ── LES REGLAGES ──────────────────────────────────────────────────────────
--
-- 22/11/2026 : la garde experte (clic droit, X.GuardConfig, « Garde experte —
-- ... » au panneau) est retiree avec la garde du classique : le Kenjutsu Expert
-- pare sur F, avec la garde commune d'ark_toshi.
-- Le M1 : un multiplicateur par contact, applique aux degats de la lame
-- (DoSlash, palier T1-T4 compris). Au total, 1 + 1 + 6 x 0,2 + 1,2 : un
-- enchainement complet vaut celui du classique (1 + 1 + 1,1 + 1,2) a un
-- dixieme pres, reparti sur neuf contacts au lieu de quatre.
X.M1Config = X.M1Config or {
    coup1=1, coup2=1,
    coup3_1=.2, coup3_2=.2, coup3_3=.2, coup3_4=.2, coup3_5=.2, coup3_6=.2,
    coup4=1.2,
    etourdissement=.3, etourdissementFinal=.4,
    -- le coup 3 souleve sa cible et l'emmene : hauteur (HU), vitesse de la
    -- cible poussee et vitesse de la ruee du joueur (HU/s)
    elevation=34, poussee=135, ruee=135,
    -- pas pendant l'enchainement (0 = libre), recuperation et recul du
    -- finisseur
    marche=65, recuperation=.25, reculFinal=70,
}
-- Le panneau lit ses tables dans K : memes tables, deux noms.
K.ExpertM1Config = X.M1Config
if K.DeclarerEquilibrageTardif then K.DeclarerEquilibrageTardif() end
if K.AppliquerEquilibrage then K.AppliquerEquilibrage() end

-- ── QUI SE BAT A DEUX LAMES ───────────────────────────────────────────────

--- Voie ouverte et katana de forge en main, degaine ou non (lames dans le
--- dos). X.Actif y ajoute : degaine, sur le katana.
function X.DeuxLamesEquipees(p)
    if not X.KatanaDeForge or not X.KatanaDeForge(p) then return false end
    return ARK_KEN_EXPERT ~= nil and ARK_KEN_EXPERT.Autorise(p) == true
end

--- X.Actif, retenu une fois par image (client) ou par tick (serveur) : les
--- pas et le dessin de la lame gauche le demandent a chaque image, pour chaque
--- joueur lame sortie. Les decisions de jeu (M1, garde) appellent X.Actif.
local memo = setmetatable({}, {__mode = "k"})
function X.ActifCetteImage(p)
    local image = CLIENT and FrameNumber() or engine.TickCount()
    local m = memo[p]
    if m and m.image == image then return m.actif end
    local actif = X.Actif ~= nil and X.Actif(p) == true
    if not m then m = {}; memo[p] = m end
    m.image, m.actif = image, actif
    return actif
end

-- ── LE M1 A DEUX LAMES ────────────────────────────────────────────────────
--
-- La sequence M1_all enchaine les quatre coups ; chacun en est une tranche
-- (cycleIn/cycleOut), jouee a 75 images par seconde. Les contacts sont donnes
-- en images de la sequence : neuf en tout, un par coup sauf le troisieme qui
-- en porte six (la prise de reference : 9 contacts, 47 degats sur 500 PV).
-- Le coup 3 souleve sa cible et avance avec elle (images 64 a 118).
X.M1Cadence = 75
X.M1Etapes = {
    { debut = 0,   fin = 31,  contacts = { 21 }, reaction = "right" },
    { debut = 31,  fin = 60,  contacts = { 48 }, reaction = "left" },
    { debut = 60,  fin = 124, contacts = { 66, 73, 80, 87, 95, 104 }, reaction = "right",
      elevation = true, ruee = { 64, 118 } },
    { debut = 124, fin = 239, contacts = { 133 }, reaction = "heavy", finisseur = true },
}

--- Le nom du multiplicateur d'un contact dans X.M1Config.
local function CleContact(etape, j, n)
    if n > 1 then return "coup" .. etape .. "_" .. j end
    return "coup" .. etape
end

-- Les reactions du joueur a deux lames : memes noms, memes durees et meme
-- lecture que celles du classique (sh_classic.lua), gestes a deux lames.
local REACTIONS = {
    front  = { "hit_hit_combat_f", .6 },
    left   = { "hit_hit_combat_l", .6 },
    right  = { "hit_hit_combat_r", .6 },
    heavy  = { "hit_hit_combat_large_f", .8 },
}

--- Le montage du M1 a deux lames joue a la vitesse `v` : rate multiplie,
--- durees et contacts divises.
local function MonterM1(base, v)
    local fps = X.M1Cadence
    local derniere = base.source_frames - 1
    local combo = { classic = true, expert = true, clips = {}, events = {} }
    local debut = 0
    for i, e in ipairs(X.M1Etapes) do
        local dur = (e.fin - e.debut) / fps / v
        local hits = {}
        for j, f in ipairs(e.contacts) do
            hits[j] = { at = (f - e.debut) / fps / v, cle = CleContact(i, j, #e.contacts),
                finisher = (e.finisseur and j == #e.contacts) or nil }
        end
        -- cancelAt = 1 : un clic pendant le coup est retenu, et le coup
        -- suivant part a la derniere image de celui-ci, jamais avant.
        local clip = { seq = base.sequence, layer = 1, start = debut, dur = dur, rate = v,
            cycleIn = e.debut / derniere, cycleOut = e.fin / derniere, cancelAt = 1,
            blendIn = (i == 1 and (base.blend or .06) or .035) / v,
            hits = hits, hitAt = hits[1].at, swingAt = math.max(0, hits[1].at - 3 / fps / v),
            trailEnd = hits[#hits].at, reaction = e.reaction, finisher = e.finisseur == true,
            damageIndex = i, etape = i, elevation = e.elevation == true }
        if e.ruee then
            clip.ruee = { (e.ruee[1] - e.debut) / fps / v, (e.ruee[2] - e.debut) / fps / v }
        end
        combo.clips[i] = clip
        debut = debut + dur
    end
    combo.duration = debut
    return combo
end

--- Monte le M1 a deux lames et ses reactions dans ARK_COMBOS. Rappele par
--- K.RegisterCombos : la vitesse du style (site) le resserre comme le M1
--- classique — rate multiplie, durees et contacts divises.
-- La vitesse des coups du Kenjutsu Expert reglee au panel du nouveau combat
-- (ark_toshi_vitesse_coups_expert, 18/11/2026) : 1 sans ark_toshi.
local function VitesseCoupsExpert()
    local T = Ark_Toshi
    return (T and T.VitesseCoups and T.VitesseCoups("expert")) or 1
end

function X.EnregistrerCombo()
    if not ARK_COMBOS then return false end
    local base = K.Data and K.Data.expert_m1_all
    if not base or not base.source_frames then return false end
    -- Vitesse du style (site) x vitesse des coups du Kenjutsu Expert (panel
    -- d'ark_toshi) : geste, contacts, enchainement et fin, tout ensemble.
    X.VitesseCoupsMontee = VitesseCoupsExpert()
    local v = ((K.Vitesse and K.Vitesse()) or 1) * X.VitesseCoupsMontee
    ARK_COMBOS[X.Combo] = MonterM1(base, v)
    -- Toujours monte, meme a 0 : le client doit connaitre ce nom des que le
    -- serveur le joue.
    X.VitesseVoieFerMontee = X.VitesseVoieFer()
    ARK_COMBOS[X.ComboVoieFer] = MonterM1(base, v * (1 + X.VitesseVoieFerMontee))
    for nom, r in pairs(REACTIONS) do
        ARK_COMBOS["arkaia_ken_classic_expert_" .. nom] = { classicReaction = true, expert = true,
            duration = r[2], clips = { { seq = X.Prefixe .. r[1], layer = 1, start = 0, dur = r[2],
                cycleIn = 0, cycleOut = .999, blendIn = .055, cancelAt = 1 } }, events = {} }
    end
    return true
end
X.EnregistrerCombo()

-- La vitesse d'attaque de la Voie du Fer change sur le site : on remonte le M1
-- (serveur pour le rythme des contacts, client pour l'animation).
local function RemonterSiVitesseChangee()
    if X.VitesseVoieFer() ~= X.VitesseVoieFerMontee or VitesseCoupsExpert() ~= X.VitesseCoupsMontee then X.EnregistrerCombo() end
end
-- ark_toshi se charge apres ark_kenjutsu : sa vitesse est relue une fois tout charge
hook.Add("InitPostEntity", "ArkaiaKenExpertVitesseCoups", RemonterSiVitesseChangee)
if SERVER then
    hook.Add("ARK_EQ_ServerValueChanged", "ArkaiaKenExpertVoieFerCadence", function(cle)
        if cle == CLE_VITESSE_VOIE_FER then RemonterSiVitesseChangee() end
    end)
    hook.Add("ARK_EQ_Refreshed", "ArkaiaKenExpertVoieFerCadence", RemonterSiVitesseChangee)
    hook.Add("ARK_BalanceReloaded", "ArkaiaKenExpertVoieFerCadence", RemonterSiVitesseChangee)
else
    hook.Add("ARK_EQ_ValuesSynced", "ArkaiaKenExpertVoieFerCadence", RemonterSiVitesseChangee)
end

-- ── LE NOUVEAU SYSTEME DE COMBAT (ark_toshi, 21 novembre 2026) ──────────
--
-- « Le systeme de combat, le nouveau systeme, ne fonctionne pas sur le
-- Kenjutsu Expert » (Toshi). Le M1 a deux lames garde ses quatre coups, leurs
-- gestes, leurs contacts et leurs degats (lame + palier x multiplicateur) ; il
-- prend le mouvement des autres styles d'ark_toshi :
--  · un petit elan au depart de CHAQUE coup (Ark_Toshi.ElanKenExpert, panel) ;
--  · plus de marche bridee a `marche` pendant tout l'enchainement ;
--  · le coup part a la COMMANDE : le premier au clic (K.Primary, dans
--    PrimaryAttack), le coup retenu au tick ou il est du (ci-dessous, dans
--    SetupMove) et non plus au Think du serveur. Le joueur local le predit au
--    meme tick (cl_expert_pvp.lua) : meme geste, meme elan, aucune correction ;
--  · le corps et la touche suivent la camera a vitesse bornee
--    (Ark_Toshi.LacetCorps, ROTATION_COUP), la ruee du coup 3 aussi, sans plus
--    effacer le pas de cote.
-- Cle ark_toshi_ken_expert_nouveau = 0 (ou sans ark_toshi) : tout comme avant.

--- Le nouveau combat d'ark_toshi mene-t-il le M1 a deux lames de p ?
function X.PvPNouveau(p)
    local T = Ark_Toshi
    return T ~= nil and T.KenExpertNouveau ~= nil and T.KenExpertNouveau(p) == true
end

--- OBJETS DE COMBAT (ark_toshi, mode « objet » : gunbai, Fuma Shuriken) :
--- leur M1 est l'enchainement CLASSIQUE (K.Combo), ses gestes, ses contacts et
--- ses degats inchanges. Dans le nouveau combat, il est mene comme le M1 a
--- deux lames : elan au depart de chaque coup (Ark_Toshi.ElanObjet), coup
--- predit (cl_expert_pvp.lua), coup retenu a la commande (SetupMove, plus
--- bas), corps et touche qui suivent la camera. Cle ark_toshi_objets_nouveau
--- = 0 : comme avant.
function X.M1Objet(p, nom)
    local T = Ark_Toshi
    return K.EstM1Classique(nom) and T ~= nil and T.CoupObjet ~= nil and T.CoupObjet(p, "classique") == true
end

--- Ce M1 (combo `nom`) est-il mene par le nouveau combat ? Deux lames du
--- Kenjutsu Expert, ou M1 classique d'un objet de combat.
function X.M1PvP(p, nom)
    if X.EstM1(nom) then return X.PvPNouveau(p) end
    return X.M1Objet(p, nom)
end

--- Depart d'un coup du M1 dans le nouveau combat (etat `st` du lecteur) :
--- fenetre du coup (le corps et la touche suivent la camera) et elan, a
--- l'heure de la commande. Partage : le serveur (K.Primary, coup suivant) et
--- la prediction du joueur local le font au meme tick. Objet de combat : son
--- elan (Ark_Toshi.ElanObjet) a la place de celui des deux lames.
function X.DebutCoupPvP(p, st)
    local T = Ark_Toshi
    if not (T and st and st.clip) then return end
    st.parCommande = true
    if T.DebutCoupPoings then st.pvpFenetre = T.DebutCoupPoings(p, st.clip.dur, CurTime()) end
    if T.Elan then
        local v, duree
        if X.M1Objet(p, st.name) then
            if T.ElanObjet then v, duree = T.ElanObjet(p) end
        elseif T.ElanKenExpert then
            v, duree = T.ElanKenExpert(p, st.clip.etape or st.index)
        end
        if v then st.pvpElan = T.Elan(p, v, duree, nil, true) end
    end
end

--- Le lacet que suivent le corps et la touche pendant le coup (nouveau
--- combat), ou nil (la visee, comme avant).
function X.LacetCoup(p, t)
    local T = Ark_Toshi
    if not (T and T.LacetPoings and (X.PvPNouveau(p) or (T.ObjetsNouveau and T.ObjetsNouveau(p)))) then return end
    return T.LacetPoings(p, t)
end

--- La direction de la frappe du M1 classique d'un objet de combat dans le
--- nouveau combat : le lacet du corps, l'inclinaison du regard (DoSlash lit
--- ArkDirectionCoup). nil : la visee, comme avant.
function X.DirectionM1Objet(p, nom)
    if not X.M1Objet(p, nom) then return end
    local lacet = X.LacetCoup(p)
    if not lacet then return end
    local a = p:EyeAngles()
    a.y = lacet
    return a:Forward()
end

-- ── LE PAS PENDANT L'ENCHAINEMENT ─────────────────────────────────────────
--
-- Partage : le client predit son propre mouvement, il doit appliquer les
-- memes regles que le serveur. Pendant le M1 a deux lames, le joueur marche
-- lentement (`marche`) ; pendant la ruee du coup 3, il avance tout droit a
-- `ruee`, dans la direction qu'il regardait au debut de la ruee. Un joueur
-- empeche de bouger (ARK_CC « move ») reste sur place.
--
-- Nouveau combat (X.PvPNouveau) : le coup retenu part ici, a la commande ; la
-- marche n'est plus bridee ; la ruee suit le corps (qui suit la camera) et
-- garde le pas de cote : elle pousse en avant sans rien effacer.
local RUEE_ANG = Angle(0, 0, 0)
hook.Add("SetupMove", "ArkaiaKenExpertM1Pas", function(p, mv)
    local st = p.ArkCombo
    if not st or st.mode ~= "chain" or not ARK_COMBO then return end
    -- objet de combat (M1 classique) : seul le coup retenu a la commande, ici ;
    -- ni ruee ni marche bridee (le M1 classique n'en a pas)
    local objet = not X.EstM1(st.name) and X.M1Objet(p, st.name)
    if not objet and not X.EstM1(st.name) then return end
    local now = CurTime()
    local nouveau = objet or X.PvPNouveau(p)
    if nouveau and st.parCommande and st.buffer and now <= st.expires + .1
        and ARK_COMBO.Elapsed(st, now) >= ARK_COMBO.CancelTime(st.clip) then
        -- Le coup retenu part a cette commande, chez le serveur comme dans la
        -- prediction du joueur local (cl_expert_pvp.lua).
        if SERVER then
            if ARK_COMBO.Avancer then ARK_COMBO.Avancer(p, st) end
        elseif X.AvancerPredit then
            X.AvancerPredit(p, st)
        end
        st = p.ArkCombo
        if not st or not X.EstM1(st.name) or st.mode ~= "chain" then return end
    end
    if objet or now >= st.expires then return end
    local cfg = X.M1Config
    local ruee = st.clip and st.clip.ruee
    local vitesse = tonumber(cfg.ruee) or 0
    if ruee and vitesse > 0 and not (ARK_CC and ARK_CC.IsBlocked and ARK_CC.IsBlocked(p, "move")) then
        local e = ARK_COMBO.Elapsed(st, now)
        if e >= ruee[1] and e < ruee[2] then
            if nouveau then
                -- la ruee suit le corps ; au moins `ruee` vers l'avant, le
                -- reste de la commande (pas de cote, course) est garde
                local y = X.LacetCoup(p, now) or mv:GetMoveAngles().y
                st.expertLacet = y
                RUEE_ANG.y = y
                mv:SetMoveAngles(RUEE_ANG)
                if mv:GetForwardSpeed() < vitesse then mv:SetForwardSpeed(vitesse) end
                if mv:GetMaxSpeed() < vitesse then mv:SetMaxSpeed(vitesse) end
                if mv:GetMaxClientSpeed() < vitesse then mv:SetMaxClientSpeed(vitesse) end
                return
            end
            if not st.expertLacet then st.expertLacet = mv:GetMoveAngles().y end
            RUEE_ANG.y = st.expertLacet
            mv:SetMoveAngles(RUEE_ANG)
            mv:SetForwardSpeed(vitesse)
            mv:SetSideSpeed(0)
            mv:SetMaxSpeed(vitesse)
            mv:SetMaxClientSpeed(vitesse)
            return
        end
    end
    local marche = tonumber(cfg.marche) or 0
    if marche > 0 and not nouveau then
        if mv:GetMaxSpeed() > marche then mv:SetMaxSpeed(marche) end
        if mv:GetMaxClientSpeed() > marche then mv:SetMaxClientSpeed(marche) end
    end
end)


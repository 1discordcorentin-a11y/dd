-- oink.industries
-- lua source: addons/ark_personnage/lua/ark_personnage/cl_perso_reseau.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- Le fil du menu Personnage : ce qu'on envoie, et a quel rythme.
--
-- AUCUN NOUVEAU POINT D'ENTREE SERVEUR.
-- =====================================
-- Les six achats existent deja, sont deja valides, passent deja par l'anti-spam
-- et repondent deja avec le niveau et les points REELS. Les six montent la meme
-- charge : une seule chaine, la cle de la technique. On envoie donc ces
-- messages-la, et leur reponse devient notre canal de correction — sans ajouter
-- un octet de surface d'attaque.
--
-- LE RYTHME EST LA VRAIE DIFFICULTE.
-- ==================================
-- Le clic s'affiche tout de suite (voir cl_perso_etat), mais on ne peut pas
-- deverser la file d'un coup : deux arbres portent une garde de re-entrance PAR
-- JOUEUR, et un second message dans la fenetre est ABSORBE — il ne fait que
-- renvoyer l'etat, l'achat est perdu.
--
--   nature   garde 3 s   (finalisation SQL asynchrone)
--   classe   garde 3 s   (idem, et sans filet de secours)
--   kekkei genkai        garde 0,1 s
--   clan, taijutsu, kenjutsu   aucune garde
--
-- Plus l'anti-spam commun a tous : 0,12 s entre deux messages, 120 par minute.
-- On tient donc une cadence PAR ARBRE, et la file s'ecoule dessous.
--
-- ET L'ECHEANCE D'UNE INTENTION DEMARRE A L'ENVOI, pas au clic. Sans ca, trois
-- ameliorations de nature en rafale mettraient neuf secondes a partir pendant
-- que les deux dernieres perimeraient a l'ecran : le joueur les verrait
-- disparaitre puis revenir.
--
-- L'ACCUSE DU SERVEUR LIBERE L'ARBRE (13 octobre 2026).
-- La cadence est un PLAFOND, pas un tarif. Les gardes de nature et de classe
-- tombent des le retour SQL, AVANT l'envoi de l'accuse (niveau et points reels) :
-- quand cet accuse arrive pour la cle en vol, l'achat suivant de l'arbre peut
-- partir. Cinq ameliorations de nature mettaient seize secondes a arriver ; il
-- leur en faut maintenant a peine plus que l'aller-retour reseau. Sans accuse
-- (callback perdu), la cadence reste le filet.
if not CLIENT then return end

ARK_PERSO = ARK_PERSO or {}
local ETAT = ARK_PERSO.Etat

local MESSAGE = {
    nature   = "Ark_UpgradeJutsu",
    kg       = "Ark_KG_UpgradeJutsu",
    clan     = "Ark_ClanUpgradeJutsu",
    classe   = "ARK_Class_UpgradeJutsu",
    taijutsu = "Ark_TaiJutsuUpgrade",
    kenjutsu = "Ark_KenJutsuUpgrade",
    bukijutsu = "Ark_KenJutsuUpgrade",   -- le receveur du kenjutsu connait BUKIJUTSU_TREE
    heritage = "Ark_HeritageUpgradeJutsu",
}

-- Marges prises sur les gardes relevees, jamais l'inverse : on prefere un achat
-- qui part un dixieme de seconde plus tard a un achat avale par une garde.
local CADENCE = {
    nature = 3.2, classe = 3.2, kg = 0.25,
    clan = 0.2, taijutsu = 0.2, kenjutsu = 0.2, bukijutsu = 0.2, heritage = 0.2,
}

-- LE PARCHEMIN DE TRANSMISSION D'UN HERITAGE. Le serveur controle tout (porteur,
-- un seul parchemin en circulation, place dans le sac) et repond par notification.
function ARK_PERSO.RedigerHeritage()
    net.Start("Ark_HeritageRediger")
    net.SendToServer()
end

local file = {}
local prochain = {}

-- Entre deux envois d'un meme arbre, meme accuse recu : l'anti-spam serveur
-- jette en silence tout message a moins de 0,12 s du precedent.
local ECART_MIN = 0.2
-- La demande en vol de chaque arbre : { cle, a = heure d'envoi }.
local attente = {}

-- CHAQUE INTENTION PORTE LE PERSONNAGE POUR LEQUEL ELLE A ETE CLIQUEE.
--
-- La file survit a la fermeture du menu — c'est voulu, sinon fermer F5 perdrait
-- les achats en attente. Mais elle survivait AUSSI au changement de personnage :
-- on cliquait des techniques Katon, on basculait sur un personnage Doton, et la
-- file continuait d'envoyer des cles `katon_*`. Le serveur y voit une technique
-- d'une nature non possedee et incremente le score d'exploit du joueur. On
-- faisait sanctionner un innocent.
function ARK_PERSO.Empiler(vue, sous, cle)
    local lp = LocalPlayer()
    file[#file + 1] = { vue = vue, sous = sous, cle = cle,
        cid = IsValid(lp) and lp:GetNWInt("CharacterId", 0) or 0 }
end

local function Ecouler()
    if #file == 0 then return end
    local maintenant = CurTime()
    local lp = LocalPlayer()
    local cid = IsValid(lp) and lp:GetNWInt("CharacterId", 0) or 0
    for i = 1, #file do
        local it = file[i]
        -- Le personnage a change depuis le clic : on jette, et on purge la
        -- couche optimiste, qui porte les niveaux fantomes de l'ancien.
        if it.cid ~= cid then
            table.remove(file, i)
            ETAT.Oublier()
            return
        end
        local msg = MESSAGE[it.vue]
        if not msg then table.remove(file, i) return end
        if maintenant >= (prochain[it.vue] or 0) then
            net.Start(msg)
            net.WriteString(it.cle)
            net.SendToServer()
            prochain[it.vue] = maintenant + (CADENCE[it.vue] or 0.25)
            attente[it.vue] = { cle = it.cle, a = maintenant }
            ETAT.Partie(it.cle)
            table.remove(file, i)
            return -- un seul envoi par tour : la cadence se lit arbre par arbre
        end
    end
end

-- 10 Hz suffit : la cadence la plus courte est de 0,2 s. Le timer ne coute rien
-- quand la file est vide (un test de longueur), et il tourne toujours parce que
-- la file doit s'ecouler MEME menu ferme — sinon fermer l'ecran perdrait les
-- achats encore en attente.
timer.Create("ArkPerso_Ecoulement", 0.1, 0, Ecouler)

-- L'accuse de la cle en vol (receveurs nature et classe). Un accuse pour une
-- autre cle (synchronisation, staff) ne libere rien.
hook.Add("Ark_ArbreAccuse", "ArkPerso_Accuse", function(vue, cle)
    local a = attente[vue]
    if not a or a.cle ~= cle then return end
    attente[vue] = nil
    prochain[vue] = math.max(a.a + ECART_MIN, CurTime())
end)

-- Le modele pousse ici a chaque clic accepte.
ETAT.Envoyer = function(vue, sous, cle) ARK_PERSO.Empiler(vue, sous, cle) end

-- ── Les choix ──────────────────────────────────────────────────────────────
--
-- Les trois n'ont PAS la meme forme, et il ne faut pas faire semblant.

-- NATURE — ET LA PREMIERE NE SE CHOISIT PAS.
--
-- Le serveur n'accepte le choix explicite que pour la DEUXIEME et la TROISIEME
-- nature (il refuse tout index qui ne vaut ni 2 ni 3). La premiere passe par un
-- TIRAGE AU SORT. L'ecran laissait pourtant cliquer les cinq cartes et affichait
-- celle qu'on venait de cliquer : on croyait avoir pris Futon pendant que le
-- serveur donnait Doton.
--
-- Rend « tirage » ou « choix » pour que l'ecran dise la verite AVANT d'agir.
-- Rend nil tant qu'on ne sait pas. Ark_Natures n'existe qu'apres la premiere
-- synchronisation : ouvrir l'ecran avant elle faisait compter ZERO nature a un
-- jonin qui en a une, et son CHOIX de seconde nature partait en TIRAGE au sort.
-- Fenetre etroite, consequence definitive.
function ARK_PERSO.ModeNature()
    local lp = LocalPlayer()
    if not istable(lp.Ark_Natures) then return nil end
    local possedees = lp.Ark_Natures
    -- « CharacterGrade », pas « Ark_Grade » : cette seconde NWString
    -- n'existe nulle part et rendait toujours « genin », donc un plafond de
    -- 1 pour tout le monde.
    --
    -- Et la FONCTION, pas la table : le serveur accorde selon
    -- ARK_GetMaxNaturesForGrade, ou le panel d'equilibrage prime. Lire la table
    -- brute ici laissait les cartes grisees pour un grade que le panel vient
    -- d'ouvrir, alors que le serveur, lui, aurait accepte.
    local grade = lp:GetNWString("CharacterGrade", "genin")
    local plafond = (ARK_GetMaxNaturesForGrade and ARK_GetMaxNaturesForGrade(grade))
        or (ARK_GRADE_MAX_NATURES and ARK_GRADE_MAX_NATURES[grade]) or 1
    local index = math.min(#possedees + 1, plafond)
    return (index <= 1) and "tirage" or "choix", index, #possedees, plafond
end

function ARK_PERSO.ChoisirNature(nature)
    local mode, index = ARK_PERSO.ModeNature()
    if not mode then return end
    if mode == "tirage" then
        net.Start("Ark_RequestRandomNature")
        net.WriteUInt(index, 8)
        net.SendToServer()
        if ARK_PERSO.RoueDemarre then ARK_PERSO.RoueDemarre() end
        return mode
    end
    -- La chaine attendue porte la MAJUSCULE des cles de config.
    local cle = ARK_PERSO.Etat.CleReelle
        and ARK_PERSO.Etat.CleReelle("JUTSU_SKILL_TREES", nature) or nature
    net.Start("Ark_RequestChosenNature")
    net.WriteUInt(index, 8)
    net.WriteString(cle)
    net.SendToServer()
    return mode
end

-- CLASSE. Une seule chaine, en minuscules, et c'est a vie : le serveur refuse
-- en silence si une classe est deja posee.
function ARK_PERSO.ChoisirClasse(id)
    net.Start("ARK_Class_SelectClass")
    net.WriteString(id)
    net.SendToServer()
end

-- ART DE COMBAT. LE CLIC SUR LA CARTE CHOISIT, comme pour les natures.
--
-- Il n'y avait aucun message : le serveur prenait l'art au premier point
-- depense, et l'ecran n'envoyait rien. Un joueur pouvait donc ouvrir un arbre,
-- revenir, en ouvrir un autre, sans jamais rien engager -- l'ecran donnait
-- l'impression d'un choix qui ne se posait nulle part.
--
-- Rend true si le message est parti, pour que l'appelant sache s'il doit
-- attendre une reponse.
function ARK_PERSO.ChoisirArt(id)
    if not id or id == "" then return false end
    -- ON NE REDEMANDE PAS CE QU'ON A DEJA. Le serveur refuserait en silence, et
    -- l'ecran resterait a attendre une reponse qui ne viendrait jamais.
    if ARK_PERSO.ArtCourant() then return false end
    net.Start("ARK_Art_Select")
    net.WriteString(id)
    net.SendToServer()
    return true
end

function ARK_PERSO.ArtCourant()
    local a = LocalPlayer():GetNWString("Ark_CombatArt", "")
    return a ~= "" and a or nil
end

-- ── Reset et changement ────────────────────────────────────────────────────
--
-- Un seul message pour tout : deux chaines, un type de jeton puis un mode.
--
-- LES MODES MONO-ARBRE EXISTENT DEJA COTE SERVEUR ET PERSONNE NE LES ENVOIE.
-- L'ancien menu envoyait « rest » depuis l'onglet Nature, qui efface la nature,
-- le clan, le taijutsu, le kenjutsu ET le kekkei genkai d'un coup. Chaque onglet
-- envoie desormais SON mode, et rien d'autre.
local MODE_RESET = {
    nature = "nature", kg = "kg", clan = "clan", classe = "class",
    taijutsu = "taijutsu", kenjutsu = "kenjutsu", bukijutsu = "bukijutsu",
    -- L'arbre d'un heritage (onglet Clan d'un porteur). Le serveur ne remet a
    -- zero que l'heritage que le personnage porte : le mode ne dit pas lequel.
    heritage = "heritage",
}

-- `devise` : "bleu" ou "jaune", choisie par le joueur (ARK_GEMS.Demander).
-- Sans elle rien ne part : le serveur refuserait de toute facon.
function ARK_PERSO.Reset(ecran, arbre, devise)
    if not (ARK_GEMS and ARK_GEMS.CODES and ARK_GEMS.CODES[devise]) then return end
    -- `arbre` est ce que l'ecran AFFICHE. Le repli garde l'ancien calcul pour
    -- tout appelant qui ne le passerait pas.
    local vue = arbre or ((ecran == "combat") and (ARK_PERSO.ArtCourant() or "taijutsu") or ecran)
    local mode = MODE_RESET[vue]
    if not mode then return end
    -- ON DIT QUEL ARBRE. Sans cible, le serveur vide les trois elements : un
    -- joueur qui reinitialise son Raiton perdait aussi son Katon et son Doton,
    -- et le texte de confirmation ne l'en avertissait pas.
    if vue == "nature" then
        local vise = ETAT.SousArbre("nature")
        if vise then mode = "nature:" .. vise end
    end
    -- L'arbre part : ce qui etait en vol dessus n'a plus de sens.
    file = {}
    ETAT.Oublier()
    net.Start("Ark_ResetSkillsTree")
    net.WriteString("reset")
    net.WriteString(mode)
    ARK_GEMS.EcrireDevise(devise)
    net.SendToServer()
end

-- Le CHANGEMENT (200 gemmes bleues ou 400 jaunes, au choix). « art » libere
-- l'art de combat et vide les deux arbres ; « class » et « nature » sont des
-- rerolls.
--
-- POUR LA NATURE, ON DIT LAQUELLE. Un joueur a trois natures qui veut echanger
-- son Raiton ne doit pas perdre son Katon au passage : le mode porte donc sa
-- cible, « nature:Raiton ». Le serveur ne la croit pas sur parole — il ne retire
-- que ce que le personnage possede reellement.
function ARK_PERSO.Changer(quoi, devise)
    if not (ARK_GEMS and ARK_GEMS.CODES and ARK_GEMS.CODES[devise]) then return end
    local mode = (quoi == "classe" and "class") or (quoi == "combat" and "art") or quoi
    if quoi == "nature" then
        local vise = ETAT.SousArbre("nature")
        if vise then mode = "nature:" .. vise end
    end
    file = {}
    ETAT.Oublier()
    net.Start("Ark_ResetSkillsTree")
    net.WriteString(quoi == "combat" and "reset" or "reroll")
    net.WriteString(mode)
    ARK_GEMS.EcrireDevise(devise)
    net.SendToServer()
end

-- Le reroll de kekkei genkai vit dans un autre addon, avec sa propre boutique.
function ARK_PERSO.RerollKG()
    if ARK_REROLL and ARK_REROLL.OpenUI then
        ARK_PERSO.Fermer()
        ARK_REROLL.OpenUI()
        return true
    end
    return false
end

-- ── Les reponses de nature ─────────────────────────────────────────────────
--
-- L'ecran n'ecoutait RIEN : il attendait la resynchronisation complete, une
-- seconde plus tard, et un refus ne se voyait jamais. Ces deux messages portent
-- le resultat reel — une chaine vide veut dire « refuse ».
-- CET ECRAN EST LE PROPRIETAIRE DES DEUX MESSAGES DE NATURE.
--
-- net.Receive ecrit dans une table indexee par nom : deux fichiers qui
-- reclament le meme message s'ecrasent en silence, et l'un des deux devient
-- sourd selon l'ordre de chargement. Le fil est donc tenu ICI, et rediffuse par
-- le hook Ark_NatureResult — l'ancien onglet du F4 s'y abonne, et pourra
-- disparaitre sans rien casser.
--
-- Le troisieme argument distingue le TIRAGE du CHOIX direct : les deux
-- messages portent la meme charge mais n'appellent pas les memes gestes.
local function Recevoir(tirage)
    return function()
        local nature = net.ReadString()
        local index  = net.ReadUInt(8)
        hook.Run("Ark_NatureResult", nature, index, tirage)
    end
end
net.Receive("Ark_NatureRandomResult", Recevoir(true))
net.Receive("Ark_NatureChosenResult", Recevoir(false))

-- LA VOIE DE L'EXPERT FERME CE CHOIX (sv_voies.lua). Les notifications ne se dessinent pas sur cet ecran : la
-- raison s'affiche dans sa fenetre. Ecran ferme : la notification suffit.
net.Receive("ARK_Voie_Refus", function()
    local texte = net.ReadString()
    if ARK_PERSO.Refus then ARK_PERSO.Refus(texte) end
end)

local function ReponseNature(nature)
    nature = tostring(nature or "")
    -- Une chaine vide est un REFUS : la roue doit s'arreter, sinon elle tourne
    -- pour toujours sur un tirage que le serveur a decline.
    if nature == "" then
        if ARK_PERSO.RoueStop then ARK_PERSO.RoueStop() end
    elseif ARK_PERSO.RoueArrivee then
        ARK_PERSO.RoueArrivee(nature)
    end
    if nature ~= "" then
        -- On l'inscrit tout de suite : la resynchronisation complete suivra,
        -- mais l'ecran peut deja ouvrir le bon arbre.
        local lp = LocalPlayer()
        lp.Ark_Natures = istable(lp.Ark_Natures) and lp.Ark_Natures or {}
        local deja = false
        for _, n in ipairs(lp.Ark_Natures) do
            if string.lower(n) == string.lower(nature) then deja = true break end
        end
        if not deja then lp.Ark_Natures[#lp.Ark_Natures + 1] = nature end
    end
    if ARK_PERSO.Reconstruire then ARK_PERSO.Reconstruire() end
end
-- On passe par le hook comme tout le monde, plutot que d'appeler directement :
-- le proprietaire du fil et l'abonne restent ainsi deux choses distinctes, meme
-- quand ils vivent dans le meme fichier.
hook.Add("Ark_NatureResult", "ArkPerso_ReponseNature", ReponseNature)

-- ── Le rafraichissement ────────────────────────────────────────────────────
--
-- Le menu se redessine a chaque image depuis l'etat, il n'a donc rien a
-- recalculer — SAUF la grille et les zones, qui dependent du nombre de noeuds et
-- du sous-arbre porte. Un changement de nature ou de classe les perime.
local function Perimer()
    if ARK_PERSO.Reconstruire then ARK_PERSO.Reconstruire() end
end
hook.Add("Ark_JutsusUpdated", "ArkPerso_Rafraichir", Perimer)

-- A l'ouverture, on redemande l'etat complet : le menu peut etre ouvert bien
-- apres la derniere synchronisation, et il vaut mieux une requete (cadencee a
-- 5 s cote serveur) qu'un ecran qui raisonne sur des donnees perimees.
function ARK_PERSO.DemanderSync()
    net.Start("Ark_RequestFullChakraSync")
    net.SendToServer()
end
hook.Add("OnKGUpdated", "ArkPerso_Rafraichir", Perimer)
hook.Add("OnClanJutsuUpdated", "ArkPerso_Rafraichir", Perimer)


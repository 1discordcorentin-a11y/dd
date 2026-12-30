-- oink.industries
-- lua source: addons/ark_personnage/lua/ark_personnage/cl_perso_etat.lua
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

-- ARK_PERSO.Etat — ce que le menu AFFICHE, qui n'est pas ce que le serveur SAIT.
--
-- LE PROBLEME QU'IL RESOUT
-- ========================
-- Dans l'ancien menu, cliquer sur « ameliorer » posait un verrou et attendait la
-- reponse du serveur. Il y avait SIX verrous, un par arbre, avec des delais de
-- 5 s, 3 s, 0,5 s, aucun, 3 s et 3 s — six rustines successives contre le meme
-- bug : le serveur qui refuse sans le dire. D'ou la latence au clic, et le
-- clignotement quand on enchaine.
--
-- Ici il n'y a plus de verrou. Le clic s'applique TOUT DE SUITE dans une couche
-- « en vol », et le serveur ne sert qu'a corriger.
--
--   affiche = verite serveur + ce qui est en vol
--
-- TROIS PIEGES MESURES, ET COMMENT ON PASSE A COTE
-- ================================================
--  1. L'anti-spam refuse EN SILENCE (return false, aucun paquet). Une demande
--     peut donc n'avoir JAMAIS de reponse. Chaque intention porte une echeance :
--     passee, elle s'efface et l'affichage retombe sur la verite. Ce filet n'est
--     pas une precaution, c'est structurel.
--  2. ARK_SyncVitalStats reecrit CharacterSkillPoints a chaque soin, degat ou
--     ARK_SetHP. Une reserve optimiste rangee dans cette NWVar se ferait ecraser
--     par un evenement qui n'a rien a voir avec l'arbre. On ne l'ecrit donc
--     JAMAIS : on la CALCULE, pool serveur moins les depenses en vol.
--  3. Ark_SyncChakraFull remplace les sept tables d'un coup. Construit avant une
--     ecriture optimiste et recu apres, il l'annulerait. Comme on n'ecrit dans
--     aucune de ces tables, il ne peut rien annuler : il fait avancer la verite,
--     et les intentions deja servies se retirent d'elles-memes.
--
-- CE QU'IL NE FAIT PAS
-- ====================
-- Il n'envoie rien. La couche reseau s'installe par-dessus (voir Envoyer), et
-- le menu ne connait que ce module.
if not CLIENT then return end

ARK_PERSO = ARK_PERSO or {}
local M = {}
ARK_PERSO.Etat = M

-- Ou vit la verite serveur, par vue. Ces six tables sont posees par
-- Ark_SyncChakraFull et par les messages unitaires de chaque arbre ; on les LIT,
-- on n'y ecrit jamais.
local CACHES = {
    nature   = "Ark_Jutsus",
    kg       = "Ark_KG_Jutsus",
    clan     = "Ark_ClanJutsus",
    classe   = "Ark_ClassJutsus",
    taijutsu = "Ark_TaiJutsus",
    kenjutsu = "Ark_KenJutsus",
    bukijutsu = "Ark_KenJutsus",   -- meme table serveur (ark_kenjutsu), cles buki_*
    -- Les techniques d'un heritage restent des sub-jutsu : leurs niveaux sont la.
    heritage = "Ark_SubJutsus",
}

-- Combien de temps une intention survit sans reponse. Le chemin serveur le plus
-- long (nature) attend un callback SQL avec un filet a 2 s ; six secondes
-- laissent donc passer toute reponse legitime, et retirent assez vite ce qui ne
-- viendra jamais pour que le joueur fasse le lien avec son clic.
local ECHEANCE = 6

-- Les intentions en vol, par cle de technique.
--   { vue, sous, n = niveaux ajoutes, cible = niveau vise, cout, fin }
local enVol = {}

-- ── La verite serveur ──────────────────────────────────────────────────────

function M.NiveauServeur(vue, cle)
    local nom = CACHES[vue]
    if not nom then return 0 end
    local t = LocalPlayer()[nom]
    return istable(t) and tonumber(t[cle] or 0) or 0
end

function M.PointsServeur()
    return LocalPlayer():GetNWInt("CharacterSkillPoints", 0)
end

-- LA CASSE DES CLES EST UN PIEGE, ET IL A DEJA MORDU.
--
-- Les configs ecrivent « Futon », « Uchiha », « Hyoton » avec une majuscule ; la
-- maquette et les cartes de l'ecran parlent en minuscules. Un sous-arbre resolu
-- dans la mauvaise casse rend nil SANS ERREUR : l'onglet s'ouvre sur le bon fond
-- et un arbre VIDE, ce qui ne ressemble a aucun bug connu.
--
-- On resout donc toujours vers la cle REELLE de la table, sans distinguer la
-- casse, et c'est cette cle-la qui circule partout ensuite.
local function CleReelle(globale, nom)
    if not nom or nom == "" then return nil end
    local t = _G[globale]
    if not istable(t) then return nil end
    if t[nom] then return nom end
    local bas = string.lower(nom)
    for cle in pairs(t) do
        if string.lower(cle) == bas then return cle end
    end
    -- Introuvable (« Aucun » pour un personnage sans clan) : rendre nil
    -- EXPLICITEMENT. Sans ce return, la fonction ne rend AUCUNE valeur, et
    -- `tostring(ETAT.SousArbre("clan"))` du menu leve « value expected » a
    -- chaque image tant que le menu est ouvert.
    return nil
end
M.CleReelle = CleReelle

-- Le sous-arbre que le joueur porte, par vue. nil pour les arbres plats.
function M.SousArbre(vue)
    local lp = LocalPlayer()
    if vue == "kg" then
        return CleReelle("ARK_KEKKEI_GENKAI_TREES", lp.Ark_Kekkeigenkai)
    elseif vue == "clan" then
        -- 15/12/2026 : secours par CharacterClan (aussi envoye par message, ARK_SyncVitalStats) si Ark_Clan
        -- n'est pas arrive chez ce joueur : sinon l'arbre « clan » affiche « aucun clan ».
        local clan = lp:GetNWString("Ark_Clan", "")
        if clan == "" then clan = lp:GetNWString("CharacterClan", "") end
        return CleReelle("ARK_CLANS", clan)
    elseif vue == "heritage" then
        return CleReelle("ARK_HERITAGES", lp:GetNWString("Ark_Heritage", ""))
    elseif vue == "classe" then
        return CleReelle("CLASS_SKILL_TREES", lp:GetNWString("Ark_PlayerClass", ""))
    elseif vue == "nature" then
        -- Un personnage peut porter plusieurs natures (une a trois selon le
        -- grade) mais l'onglet n'en montre qu'UNE.
        --
        -- ET ELLE DOIT ETRE UNE NATURE QU'IL POSSEDE. natureAffichee venait du
        -- clic sur une carte : on affichait donc « Futon » a quelqu'un a qui le
        -- serveur venait de tirer Doton, avec l'arbre de Futon vide par-dessus.
        local possedees = istable(lp.Ark_Natures) and lp.Ark_Natures or {}
        local vise = M.natureAffichee
        if vise then
            for _, n in ipairs(possedees) do
                if string.lower(n) == string.lower(vise) then
                    return CleReelle("JUTSU_SKILL_TREES", n)
                end
            end
        end
        return CleReelle("JUTSU_SKILL_TREES", possedees[1])
    end
end

-- ── Les intentions en vol ──────────────────────────────────────────────────

-- Une intention est SERVIE des que la verite l'a rattrapee, et PERIMEE passe son
-- echeance. Les deux cas la retirent ; on balaye a chaque lecture parce que la
-- table ne contient jamais plus que quelques entrees.
local function Nettoyer()
    local maintenant = CurTime()
    for cle, v in pairs(enVol) do
        -- `fin` n'existe qu'une fois la demande PARTIE. Une intention encore en
        -- file ne perime pas : deux arbres imposent trois secondes entre deux
        -- envois, et une rafale de trois achats mettrait dix secondes a
        -- s'ecouler. Compter depuis le clic les ferait disparaitre de l'ecran
        -- puis revenir toutes seules.
        if M.NiveauServeur(v.vue, cle) >= v.cible or (v.fin and maintenant > v.fin) then
            enVol[cle] = nil
        end
    end
end

-- La couche reseau previent quand la demande est vraiment partie : c'est de la
-- que court l'echeance.
function M.Partie(cle)
    local v = enVol[cle]
    if v then v.fin = CurTime() + ECHEANCE end
end

-- ── Ce que le menu lit ─────────────────────────────────────────────────────

function M.Niveau(vue, cle)
    Nettoyer()
    local v = enVol[cle]
    return M.NiveauServeur(vue, cle) + (v and v.n or 0)
end

-- La reserve AFFICHEE. Jamais stockee : recalculee, pour ne pas se faire
-- ecraser par ARK_SyncVitalStats (voir l'entete).
function M.Points()
    Nettoyer()
    local p = M.PointsServeur()
    for _, v in pairs(enVol) do p = p - (v.n * v.cout) end
    return math.max(0, p)
end

function M.EnVol(cle)
    Nettoyer()
    return enVol[cle] ~= nil
end

-- ── Ce que le client sait verifier tout seul ───────────────────────────────
--
-- Ce controle n'est PAS une securite : le serveur revalide tout, sans rien
-- croire. Il sert a ne pas envoyer une demande vouee au refus, et a griser un
-- bouton plutot que de laisser cliquer dans le vide.
function M.PeutAmeliorer(vue, sous, cle)
    if not ARK_ARBRES then return false, "arbres" end
    local es = ARK_ARBRES.Entrees(vue, sous)
    local e = es and es[cle]
    if not e then return false, "inconnue" end

    -- LA VOIE DE L'EXPERT EN TAIJUTSU.
    --
    -- Sept techniques de l'arbre sont reservees. Elles restent AFFICHEES a leur
    -- place — c'est voulu, le joueur doit savoir qu'elles existent — mais le
    -- bouton refuse, avec un motif. Le serveur revalide de son cote : ce test
    -- n'accorde rien, il evite seulement d'afficher un achat qui va retomber.
    if ARK_TAI_EXPERT and ARK_TAI_EXPERT.EstTechniqueExpert(cle)
       and not ARK_TAI_EXPERT.Autorise(LocalPlayer()) then
        return false, "expert"
    end

    -- LA VOIE DE L'EXPERT EN KENJUTSU. Meme verrou que le receveur serveur
    -- (ARK_KEN_EXPERT.PeutApprendre), pose ici pour griser le bouton d'une
    -- technique acquise dont la voie a ete refermee. Module absent = grise.
    if vue == "kenjutsu" and e.expert then
        local ok = ARK_KEN_EXPERT and ARK_KEN_EXPERT.PeutApprendre
            and ARK_KEN_EXPERT.PeutApprendre(LocalPlayer(), cle)
        if not ok then return false, "expert" end
    end

    -- LES HIDEN DES NATURES (10/12/2026) : maitre du passif de leur nature, comme
    -- le receveur serveur (ark_nv2/sh_hiden_maitre.lua). Sans ce test le bouton
    -- s'allumait pour tous : le niveau montait a l'ecran, puis retombait sans un mot.
    -- Tant que les rangs ne sont pas arrives, on laisse le serveur decider.
    if vue == "nature" and ARK_NV2 and ARK_NV2.PassifsRecus
       and ARK_NV2.HidenManque(LocalPlayer(), cle) then
        return false, "maitre"
    end

    local niveau = M.Niveau(vue, cle)
    if niveau >= (tonumber(e.max_level) or 1) then return false, "max" end

    local cout = tonumber(e.skill_point_cost) or 1
    if M.Points() < cout then return false, "points" end

    -- Le prerequis se lit dans le MEME arbre : une technique qui pointe hors de
    -- son arbre (les experts du kenjutsu) est une racine, pas une dependance.
    local p = e.prereq_jutsu
    if p and es[p] and M.Niveau(vue, p) < 1 then return false, "prerequis" end

    -- LE GRADE, QUI MANQUAIT.
    --
    -- Le serveur le verifie, pas le client : on affichait donc le niveau monte,
    -- la pastille allumee et la reserve debitee pendant les six secondes de
    -- l'echeance, avant que tout retombe sans un mot. Le joueur croyait avoir
    -- achete, puis se voyait vole.
    --
    -- FAIL-CLOSED, contrairement au serveur. Un grade requis introuvable dans la
    -- liste laisse passer TOUT LE MONDE cote serveur (c'est ce qui a rendu la
    -- Porte de l'Extase gratuite) : ici on refuse. Le pire cas est un bouton
    -- grise a tort sur une config fautive, jamais un affichage qui ment.
    if e.prereq_grade and istable(ARK_GRADES_ORDERED) then
        local rang, mien
        local moi = LocalPlayer():GetNWString("CharacterGrade", "")
        for i, g in ipairs(ARK_GRADES_ORDERED) do
            if g == e.prereq_grade then rang = i end
            if g == moi then mien = i end
        end
        if not rang or not mien or mien < rang then return false, "grade" end
    end

    return true
end

-- Applique le clic. Rend true si l'affichage a bouge.
function M.Ameliorer(vue, sous, cle)
    local ok, raison = M.PeutAmeliorer(vue, sous, cle)
    if not ok then return false, raison end

    local e = ARK_ARBRES.Entrees(vue, sous)[cle]
    local v = enVol[cle]
    if v then
        v.n = v.n + 1
        v.cible = v.cible + 1
        v.fin = nil
    else
        enVol[cle] = {
            vue = vue, sous = sous, n = 1,
            cible = M.NiveauServeur(vue, cle) + 1,
            cout = tonumber(e.skill_point_cost) or 1,
        }
    end

    M.Envoyer(vue, sous, cle)
    return true
end

-- Le point d'accroche de la couche reseau. Par defaut il ne fait rien : le
-- modele vit et se teste sans serveur, les intentions perimant d'elles-memes.
function M.Envoyer(vue, sous, cle) end

-- TOUT OUBLIER.
--
-- Indispensable apres un reset : sans ca, l'arbre vide continuait d'afficher
-- pendant six secondes la technique qu'on venait d'acheter, et la reserve
-- fraichement remboursee restait amputee de son cout. Egalement appele quand la
-- file detecte un changement de personnage.
function M.Oublier()
    enVol = {}
end

-- ── Controle en jeu ────────────────────────────────────────────────────────
--
-- Sans ecran branche, c'est le seul moyen de verifier que le modele lit les
-- bonnes tables et compte juste.
concommand.Add("ark_perso_etat", function()
    local lp = LocalPlayer()
    print("points serveur : " .. M.PointsServeur() .. "   affiches : " .. M.Points())
    for vue in pairs(CACHES) do
        local sous = M.SousArbre(vue)
        local ordre = ARK_ARBRES and ARK_ARBRES.Ordre(vue, sous)
        if ordre then
            print(("-- %s%s (%d)"):format(vue, sous and (" / " .. sous) or "", #ordre))
            for i, cle in ipairs(ordre) do
                local e = ARK_ARBRES.Entrees(vue, sous)[cle]
                print(("   %2d  %-34s %d/%s%s"):format(i, cle, M.Niveau(vue, cle),
                    e.max_level or 1, M.EnVol(cle) and "  (en vol)" or ""))
            end
        else
            print(("-- %s : aucun arbre (%s)"):format(vue, tostring(sous)))
        end
    end
end)

-- ── LA VOIE DE L'EXPERT CHANGE, L'ARBRE AUSSI ─────────────────────────────
--
-- Les techniques d'expert (taijutsu et kenjutsu) ne sont pas dessinees pour qui
-- n'a pas la voie, et l'ordre des noeuds est mis en cache : quand le staff
-- l'ouvre, il faut oublier ce cache, sinon la branche n'apparait qu'a la
-- reconnexion.
--
-- ON SONDE, ON N'ECOUTE PAS. EntityNetworkedVarChanged ne se declenche pas pour
-- un SetNW pose par le serveur — c'est une lecon deja payee dans ce depot. Deux
-- booleens relus une fois par seconde ne coutent rien.
local voieTaiVue, voieKenVue
timer.Create("ArkPerso_VoieExpert", 1, 0, function()
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    local tai = lp:GetNWBool("Ark_TaiExpert", false)
    local ken = lp:GetNWBool("Ark_KenExpert", false)
    if tai == voieTaiVue and ken == voieKenVue then return end
    voieTaiVue, voieKenVue = tai, ken
    if ARK_ARBRES and ARK_ARBRES.Oublier then ARK_ARBRES.Oublier() end
    if ARK_PERSO and ARK_PERSO.Reconstruire then ARK_PERSO.Reconstruire() end
end)


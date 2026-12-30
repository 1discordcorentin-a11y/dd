-- oink.industries
-- lua source: addons/ark_recolte/lua/ark_recolte/sh_recolte_entites.lua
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

-- ============================================================================
--  ARK_RECOLTE — UN POINT PAR TYPE, DANS LE MENU Q
--
--  On pose un gisement comme n'importe quelle entite : menu Q, onglet Entites,
--  categorie « Arkaia — Recolte », puis PermaProps pour qu'il reste. Plus de
--  commande a taper, plus de fichier JSON a tenir a jour.
--
--  UNE SEULE LOGIQUE DE RECOLTE, CELLE DE `ent_ark_node`. Ces classes-ci n'en
--  sont que des etiquettes : elles heritent tout et n'ajoutent qu'une chose,
--  QUELLE ressource elles portent. C'est aussi ce qui les rend persistables —
--  la classe EST la donnee, donc PermaProps n'a qu'a la recreer pour que le
--  bon gisement revienne.
--
--  LE PREFIXE N'EST PAS `ent_ark_`, ET C'EST DELIBERE.
--
--  `PermaProps.BlacklistPrefixes` refuse tout ce qui commence par `ent_ark_`
--  (sv_lib.lua) : ce sont les invocations de combat, temporaires et liees a
--  leur invocateur, qu'on ne veut surtout pas voir revenir au redemarrage.
--  `ent_ark_node` tombe dans ce filet. En nommant ces classes `ark_node_*`,
--  elles passent sans qu'on ait a toucher a PermaProps ni a lui ajouter une
--  exception de plus.
--
--  ELLES SONT AUSSI INVISIBLES AU SYSTEME JSON, gratuitement : celui-ci
--  compare la classe a `ent_ark_node` au caractere pres (`sv_recolte_nodes`),
--  jamais par prefixe. Un point pose au menu n'est donc jamais ecrit dans le
--  fichier de poses — sans quoi il reviendrait en double au redemarrage, une
--  fois par PermaProps et une fois par le JSON.
-- ============================================================================

ARK_RECOLTE = ARK_RECOLTE or {}

local PREFIXE   = "ark_node_"
local CATEGORIE = "Arkaïa — Récolte"

--- La classe qui porte cette ressource.
function ARK_RECOLTE.ClasseDe(resId)
    return PREFIXE .. tostring(resId)
end

--- Vrai si cette classe est un point de recolte pose au menu.
function ARK_RECOLTE.EstClasseNoeud(classe)
    return isstring(classe) and classe:sub(1, #PREFIXE) == PREFIXE
end

--- La ressource derriere une classe, ou nil.
function ARK_RECOLTE.RessourceDeClasse(classe)
    if not ARK_RECOLTE.EstClasseNoeud(classe) then return nil end
    return classe:sub(#PREFIXE + 1)
end

-- ── LE PREDICAT PARTAGE ─────────────────────────────────────────────────────
--
--  DEUX FAMILLES DE COMPARAISONS, ET IL NE FAUT SURTOUT PAS LES CONFONDRE.
--
--  Le chemin de RECOLTE doit accepter la classe de base ET ses derivees : un
--  point vaut un point, qu'il ait ete pose par une commande console
--  (`ent_ark_node`) ou depuis le menu Q (`ark_node_fer`). Sans ca, les entites
--  du menu s'affichent, se posent, mais ne repondent pas a la touche E — elles
--  n'entrent ni dans la liste du HUD ni dans la validation du serveur.
--
--  Le chemin de SAUVEGARDE, lui, doit rester sur la classe EXACTE. Le fichier
--  JSON ne connait que les points poses par commande ; les entites du menu
--  vivent par PermaProps, a la main de Slayn. Les faire entrer dans les deux
--  registres les ferait revenir EN DOUBLE au redemarrage, une fois par
--  chacun. `sv_recolte_nodes.lua` compare donc `== "ent_ark_node"` au
--  caractere pres, et ces comparaisons-la ne doivent JAMAIS passer par ici.

local CLASSE_BASE = "ent_ark_node"

--- Vrai si cette classe est un point de recolte — base ou derivee.
--- POUR LE CHEMIN DE RECOLTE UNIQUEMENT. Jamais pour la sauvegarde.
function ARK_RECOLTE.EstClasseRecoltable(classe)
    if not isstring(classe) then return false end
    return classe == CLASSE_BASE or ARK_RECOLTE.EstClasseNoeud(classe)
end

--- Vrai si cette entite est un point de recolte.
function ARK_RECOLTE.EstNoeud(e)
    return IsValid(e) and ARK_RECOLTE.EstClasseRecoltable(e:GetClass())
end

--- Tous les points de recolte du monde, base et derivees.
---
--- DEUX APPELS PLUTOT QU'UN BALAYAGE. `ents.GetAll()` rendrait toutes les
--- entites de la carte pour n'en garder que quelques dizaines ; le joker de
--- `FindByClass` fait le tri dans le moteur. Le HUD appelle ceci cinq fois par
--- seconde, pas par image : deux recherches indexees y sont sans effet.
function ARK_RECOLTE.TousLesNoeuds()
    local t = ents.FindByClass(CLASSE_BASE)
    for _, e in ipairs(ents.FindByClass(PREFIXE .. "*")) do
        t[#t + 1] = e
    end
    return t
end

-- CÔTÉ CLIENT, UN REGISTRE PLUTÔT QUE DEUX RECHERCHES. Mesuré au convoi du 21/11 :
-- le joker de `FindByClass` parcourt les ~4 000 entités du client (il n'est pas
-- indexé), cinq fois par seconde, chez tous les joueurs, même sans récolter. Le
-- registre suit les créations et suppressions : zéro parcours. La liste rendue
-- est PARTAGÉE (lecture seule) : le HUD est le seul appelant client.
if CLIENT then
    local noeuds, liste, sale = {}, {}, true
    local function Noter(e)
        if IsValid(e) and ARK_RECOLTE.EstClasseRecoltable(e:GetClass()) then
            noeuds[e] = true
            sale = true
        end
    end
    hook.Add("OnEntityCreated", "ARK_Recolte_Registre", Noter)
    hook.Add("EntityRemoved", "ARK_Recolte_Registre", function(e)
        if noeuds[e] then noeuds[e] = nil sale = true end
    end)
    for _, e in ipairs(ents.GetAll()) do Noter(e) end

    function ARK_RECOLTE.TousLesNoeuds()
        if sale then
            liste = {}
            for e in pairs(noeuds) do
                if IsValid(e) then liste[#liste + 1] = e else noeuds[e] = nil end
            end
            sale = false
        end
        return liste
    end
end

-- ── L'enregistrement ────────────────────────────────────────────────────────
--
--  Vingt-deux fichiers de six lignes chacun diraient la meme chose vingt-deux
--  fois, et le jour ou une ressource s'ajoute quelqu'un oublierait le sien.
--  `scripted_ents.Register` fait exactement ce que ferait un dossier
--  `lua/entities/<classe>/`, et `list.Set` est ce que lit l'onglet Entites.

--- « fer » devient « Fer ». Les libelles composes gardent le leur.
local function Titre(txt)
    txt = tostring(txt or "")
    return txt:sub(1, 1):upper() .. txt:sub(2)
end

function ARK_RECOLTE.EnregistrerEntites()
    local gisements = ARK_RECOLTE.Gisements
    if not istable(gisements) then return 0 end

    local n = 0
    for resId in pairs(gisements) do
        -- ON SUIT `Posable`, PAS LA LISTE BRUTE. `eau_pure` se recolte au bord
        -- de l'eau et n'a pas de gisement a poser ; l'offrir au menu serait
        -- promettre un point que le serveur refuse ensuite.
        if ARK_RECOLTE.Posable(resId) then
            local gis    = ARK_RECOLTE.Gisement(resId)
            local classe = ARK_RECOLTE.ClasseDe(resId)

            local E = {
                Type         = "anim",
                Base         = "ent_ark_node",
                PrintName    = Titre(gis and gis.label or resId),
                Author       = "Arkaïa",
                Category     = CATEGORIE,
                Spawnable    = true,
                AdminOnly    = true,
                ArkRessource = resId,
            }

            -- LA SEULE LIGNE DE LOGIQUE DE TOUT CE FICHIER. Le reste vient de
            -- `ent_ark_node` : charges, epuisement, repousse, physique.
            if SERVER then
                function E:Initialize()
                    self.BaseClass.Initialize(self)
                    self:Preparer(self.ArkRessource)
                end
            end

            -- UNE SEULE INSCRIPTION, ET C'EST CELLE-CI.
            --
            -- `scripted_ents.Register` suffit : le menu Q lit les entites
            -- enregistrees qui portent `Spawnable` et `Category`. C'est la
            -- convention de tout le depot — les vendeurs, les postes, le
            -- mobilier d'hopital et d'academie ne font que ca.
            --
            -- ON AJOUTAIT AUSSI `list.Set("SpawnableEntities", ...)`. Les deux
            -- mecanismes peuplent le meme onglet, chacun de son cote : le menu
            -- affichait donc DEUX categories « Arkaia — Recolte », avec les
            -- entites reparties entre elles. Ce n'etait pas un probleme de
            -- libelle — les deux chaines etaient identiques — mais bien deux
            -- sources d'enregistrement pour une seule intention.
            --
            -- Ce fichier etait le SEUL du depot a appeler `list.Set` pour des
            -- entites spawnables ; c'est aussi le seul qui montrait ce defaut.
            scripted_ents.Register(E, classe)

            n = n + 1
        end
    end
    return n
end

ARK_RECOLTE.EnregistrerEntites()

if not SERVER then return end

-- ── QUI PEUT EN POSER ───────────────────────────────────────────────────────
--
--  DEUX VERROUS, ET AUCUN N'EST DE TROP.
--
--  `ark_core/builder` rend deja `PlayerSpawnSENT` faux pour qui n'est pas
--  staff : un joueur ordinaire ne fait apparaitre aucune entite, la question
--  ne se pose meme pas. Mais le verrou de developpement est une autre
--  question — tant que la recolte n'est pas sortie, un moderateur promu un
--  soir n'a pas a semer du titane sur la carte de production.
--
--  On passe donc par `PeutPoser`, LA MEME PORTE que les commandes de pose :
--  verrou de developpement d'abord, permissions normales ensuite. Une seule
--  regle a changer le jour de la sortie, et elle vaut pour les deux chemins.
--
--  Le garde de `ark_craft/sv_craft_dev.lua` est une liste blanche par classe
--  EXACTE : il ne connait pas ces classes-ci et les laisserait passer. C'est
--  pour ca que ce hook existe ici, dans l'addon qui les declare, plutot que
--  d'aller allonger une liste dans le chantier d'a cote.
hook.Add("PlayerSpawnSENT", "ARK_Recolte_VerrouNoeuds", function(ply, classe)
    if not ARK_RECOLTE.EstClasseNoeud(classe) then return end
    if ARK_RECOLTE.PeutPoser and ARK_RECOLTE.PeutPoser(ply) then return end

    if IsValid(ply) then
        ply:ChatPrint("[Récolte] Tu n'as pas les droits de poser un gisement.")
    end
    return false
end)

-- ── L'ETAT D'UN GISEMENT VIT HORS DE L'ENTITE ───────────────────────────────
--
--  LES JOUEURS VIDAIENT UNE ZONE, S'ELOIGNAIENT, REVENAIENT : TOUT AVAIT REPOUSSE.
--
--  Les gisements poses au menu Q vivent par PermaProps, qui les DIFFUSE : plus
--  personne a 4500 u, l'entite est retiree ; quelqu'un revient a 3500 u, elle
--  est recreee (`PermaProps_Stream`, sv_lib.lua). Charges, epuisement et
--  minuteur de repousse vivaient tous sur l'entite : une demi-seconde sans
--  personne autour, et le point revenait plein.
--
--  On garde donc l'etat ici, indexe par l'identifiant PermaProps — le meme a
--  chaque recreation (`PPEntityFromTable(info.data, id)` le repose sur
--  l'entite). Un point sans identifiant (commande console, ou pose au menu et
--  pas encore sauvegarde) prend classe + position arrondie a l'unite.
--
--    charges   = ce qui reste d'un point entame
--    repousseA = l'heure ABSOLUE (CurTime) de sa repousse s'il est vide
--
--  Memoire seulement : au redemarrage tout repousse, comme avant. Aucun
--  message reseau : `Charges` et `Epuise` suffisent au client.

ARK_RECOLTE.EtatGisements = ARK_RECOLTE.EtatGisements or {}
local Etat = ARK_RECOLTE.EtatGisements

--- La cle d'un gisement, stable d'une recreation a l'autre.
function ARK_RECOLTE.CleGisement(ent)
    if not IsValid(ent) then return nil end
    if ent.PermaProps_ID ~= nil then return ent.PermaProps_ID end
    local p = ent:GetPos()
    return string.format("%s@%d,%d,%d", ent:GetClass(),
        math.floor(p.x + 0.5), math.floor(p.y + 0.5), math.floor(p.z + 0.5))
end

--- L'etat note pour ce gisement, ou nil.
function ARK_RECOLTE.EtatDe(ent)
    local cle = ARK_RECOLTE.CleGisement(ent)
    return cle ~= nil and Etat[cle] or nil
end

--- Un point entame : il lui reste `charges`.
function ARK_RECOLTE.NoterCharges(ent, charges)
    local cle = ARK_RECOLTE.CleGisement(ent)
    if cle == nil then return end
    Etat[cle] = { charges = charges }
end

--- Un point vide : il repousse a `repousseA` (heure absolue).
function ARK_RECOLTE.NoterEpuise(ent, repousseA)
    local cle = ARK_RECOLTE.CleGisement(ent)
    if cle == nil then return end
    Etat[cle] = { charges = 0, repousseA = repousseA }
end

--- Le point est plein de nouveau : rien a retenir.
function ARK_RECOLTE.OublierGisement(ent)
    local cle = ARK_RECOLTE.CleGisement(ent)
    if cle ~= nil then Etat[cle] = nil end
end

--- L'entite disparait. Retiree par la diffusion, son gisement existe toujours
--- dans `PermaProps.StreamData` : on garde son etat pour la recreation.
--- Supprimee (outil PermaProps, commande console, point jamais sauvegarde) : on
--- l'oublie, sinon un point repose plus tard au meme endroit en heriterait.
function ARK_RECOLTE.GisementRetire(ent)
    local id = ent.PermaProps_ID
    if id ~= nil then
        local SD = PermaProps and PermaProps.StreamData
        if SD and SD[id] ~= nil then return end
    end
    ARK_RECOLTE.OublierGisement(ent)
end

--- Efface les repousses passees et les gisements qui n'existent plus dans
--- PermaProps. Appele par le filet (sv_recolte_filet.lua).
function ARK_RECOLTE.PurgerEtatGisements(t)
    t = t or CurTime()
    local SD = PermaProps and PermaProps.StreamData
    for cle, e in pairs(Etat) do
        if (e.repousseA and e.repousseA <= t)
            or (isnumber(cle) and SD and SD[cle] == nil) then
            Etat[cle] = nil
        end
    end
end

-- ── LE RETOUR D'UN POINT : REDEMARRAGE, OU DIFFUSION ────────────────────────
--
--  PermaProps recree la classe, donc la ressource revient toute seule. Mais il
--  restaure AUSSI les variables reseau telles qu'elles etaient a la
--  sauvegarde (`sv_lib.lua`, apres le Spawn) : un point sauvegarde alors qu'il
--  etait epuise reviendrait vide, invisible, et SANS minuteur de repousse —
--  donc mort pour de bon.
--
--  On le recale donc apres coup, SUR L'ETAT NOTE ci-dessus : plein s'il n'a
--  rien vecu (ou au redemarrage, la table est vide), entame s'il l'etait, vide
--  s'il l'etait encore — avec un minuteur sur le temps qui RESTAIT, jamais un
--  delai neuf : les allers-retours ne repoussent ni n'avancent la repousse.
--
--  `timer.Simple(0, ...)` et pas tout de suite : la restauration des variables
--  reseau vient APRES ce hook, elle ecraserait ce qu'on ecrit ici. Et
--  l'identifiant PermaProps, qui fait la cle, n'est pose qu'apres, lui aussi.
hook.Add("PermaProps.OnEntityCreated", "ARK_Recolte_NoeudRestaure", function(ent)
    if not IsValid(ent) or not ARK_RECOLTE.EstClasseNoeud(ent:GetClass()) then return end

    timer.Simple(0, function()
        if not IsValid(ent) then return end
        local gis = ent.Gisement and ent:Gisement()
        if not gis then return end

        timer.Remove("ARK_Recolte_Repousse_" .. ent:EntIndex())

        local e, t = ARK_RECOLTE.EtatDe(ent), CurTime()
        if e and e.repousseA and e.repousseA > t and ent.Eteindre then
            ent:Eteindre()
            ent:ProgrammerRepousse(e.repousseA - t)
            return
        end

        local charges = gis.charges
        if e and not e.repousseA and isnumber(e.charges)
            and e.charges > 0 and e.charges < gis.charges then
            charges = e.charges
        elseif e then
            ARK_RECOLTE.OublierGisement(ent)   -- repousse passee : plein
        end

        ent:SetCharges(charges)
        ent:SetEpuise(false)
        ent:SetNoDraw(false)
        ent:SetNotSolid(false)
        ent:DrawShadow(true)
    end)
end)


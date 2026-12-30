-- oink.industries
-- lua source: addons/ark_inventory/lua/entities/ark_chest/cl_init.lua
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

--
-- ark_chest — RENDU CLIENT, DEUX MOTEURS DANS UN SEUL FICHIER
--
-- Ce fichier ne fait qu'une chose : dessiner le modele et, quand le joueur est
-- assez pres, une etiquette 3D2D. Il ne decide rien, il n'ecrit rien, il
-- n'envoie rien. C'est volontaire : les valeurs qu'il lit sont des MIROIRS
-- pousses par le serveur (§3.5), a fin de presentation seule.
--
-- POURQUOI LA SELECTION DU MOTEUR EST REFAITE ICI
--   Les entites ne passent pas par le chargeur d'ark_inventory : GMod balaie
--   `lua/entities/` de lui-meme. Ce fichier doit donc refaire le meme choix que
--   shared.lua, avec la meme source de verite, sinon on lirait des accesseurs
--   qui n'existent pas dans la forme montee.
--
--   Cote client, le fichier de commutation `data/ark_vault_engine.txt` vit sur
--   le SERVEUR : le client ne le voit jamais, et lire `data/` chez lui serait
--   lire SA machine, donc laisser un joueur choisir sa forme d'entite. Le seul
--   temoin fiable est la presence du vocabulaire vault dans son cache Lua : le
--   chargeur n'envoie `ark_inventory/vault/` (AddCSLuaFile) que lorsque le
--   moteur vault est actif. C'est la meme decision serveur, vue d'en face.
--
-- PIEGE PERFORMANCE — LE BORNAGE PASSE AVANT TOUT CALCUL
--   `Draw` est appele a chaque frame pour chaque coffre visible, et la carte en
--   compte plus de cent. L'ancien rendu calculait `LocalPlayer():EyeAngles()`,
--   deux `RotateAroundAxis` et deux `draw.SimpleText` pour un coffre situe a
--   l'autre bout de la rue, illisible de toute facon. Le test de distance est
--   donc la PREMIERE chose faite apres le modele, et il sort de la fonction :
--   au-dela de la portee, on ne touche ni aux angles, ni aux vecteurs, ni au
--   moindre accesseur reseau.
--
-- REGLE PROJET — L'ETIQUETTE NE DIT RIEN DU CONTENU
--   Ni detenteur, ni membres, ni solde de ryos, ni nombre d'objets. Un coffre
--   se lit de l'interieur, apres controle d'acces serveur, jamais depuis la
--   rue. Toute information supplementaire ajoutee ici serait une fuite
--   consultable par n'importe quel joueur qui passe devant.
-- ───────────────────────────────────────────────────────────────

include("shared.lua")

-- ═══════════════════════════════════════════════════════════════
-- SELECTION DU MOTEUR (identique a shared.lua, realm client)
-- ═══════════════════════════════════════════════════════════════

-- Premier fichier du bloc vault. Sa presence dans le cache client EST la
-- decision du serveur, transmise sans reseau.
local VAULT_CLIENT_MARKER = "ark_inventory/vault/sh_vault_const.lua"

-- POURQUOI une fonction nommee et pas une expression ternaire : en Lua,
-- `(x == false) and nil or e` ne rend jamais nil. Une fonction rend exactement
-- ce qu'elle decide, et le repli est visible.
local function MoteurVaultActif()
    if file.Exists(VAULT_CLIENT_MARKER, "LUA") then return true end
    -- Echec ferme vers le moteur qui tourne : pas de marqueur => forme legacy,
    -- c'est-a-dire le rendu qui correspond au code de production deja charge.
    return false
end

local moteurVault = MoteurVaultActif()

-- Portee d'affichage de l'etiquette, commune aux deux moteurs. Declaree ICI et
-- non dans une branche : l'inscription a ARK_LABEL3D se fait en dehors, parce
-- qu'une etiquette n'a pas a savoir quel moteur de coffres tourne — il lui faut
-- un nom, c'est tout.
--
-- A ne pas confondre avec la portee d'ACTION revalidee par le serveur : celle-ci
-- n'est que du confort visuel.
local DRAW_RANGE = 1400

if moteurVault then

    -- ═══════════════════════════════════════════════════════════
    -- MOTEUR VAULT
    -- ═══════════════════════════════════════════════════════════

    -- Portee d'affichage de l'etiquette. Sans rapport avec LIMITS.OPEN_RANGE
    -- (160), qui est la portee d'ACTION revalidee par le serveur : celle-ci
    -- n'est que du confort visuel, et la confondre avec la portee d'action
    -- laisserait croire qu'on peut ouvrir ce qu'on lit. Le carre est derive de
    -- la valeur, jamais recopie : DistToSqr compare des carres, et deux
    -- litteraux entretenus a la main finissent toujours par diverger.
    local DRAW_RANGE_SQR = DRAW_RANGE * DRAW_RANGE

    -- Etats du miroir DisplayState (§3.5). Recopies en local plutot que lus
    -- dans ArkVault.* : ce fichier est monte par GMod avant tout autorun, donc
    -- la table de constantes n'est pas garantie presente a cet instant.
    local ETAT_NON_LIE     = 0
    local ETAT_VERROUILLE  = 2

    -- Polices, ombres et offset ont disparu avec le dessin : ARK_LABEL3D porte
    -- la typographie, le contour et le placement pour tout le monde. Il ne
    -- reste ici que les deux couleurs qui portent un SENS propre au coffre.
    local COL_REF    = Color(185, 185, 185, 150)
    local COL_VERROU = Color(255, 190, 90, 210)

    function ENT:Draw()
        self:DrawModel()
    end

    -- L'etiquette n'est plus dessinee ici : elle est DECLAREE a ARK_LABEL3D,
    -- qui la rend dans la passe translucide avec toutes les autres.
    --
    -- Pourquoi ce deplacement : ENT:Draw est la passe OPAQUE, ou le texte se
    -- triait mal contre les cercles de pieds et les auras de rarete. Et surtout
    -- une entite qui dessine seule ne peut pas savoir qu'un objet au sol lui
    -- dispute l'invite "E" — l'arbitrage demande de voir tous les candidats.
    --
    -- La regle de l'entete tient toujours : on ne remplit que le nom, la
    -- reference et l'etat. Jamais le contenu.
    function ENT:ArkLabel(tOut)
        if not isfunction(self.GetDisplayState) then return false end
        if not isfunction(self.GetDisplayName) then return false end

        local etat = self:GetDisplayState()
        local nom, ref

        if etat == ETAT_NON_LIE then
            -- Une entite non liee n'est le coffre de personne : elle ne porte ni
            -- nom ni reference, et le serveur refuse son `Use`. On le dit, et
            -- on ne dit QUE ca.
            nom = "Coffre non lie"
        else
            nom = self:GetDisplayName()
            -- Le miroir n'est pas encore arrive (entite creee cette frame,
            -- rattrapage reseau en vol). On n'affiche pas une etiquette vide :
            -- on laisse le modele seul, la frame suivante corrigera.
            if nom == "" then return false end

            if isfunction(self.GetDisplayRef) then
                ref = self:GetDisplayRef()
            end
        end

        tOut.titre = nom
        tOut.touche = "E"
        tOut.verbe = "Utiliser"

        if etat ~= ETAT_NON_LIE then
            -- Un coffre verrouille demande un code : on annonce l'existence du
            -- code, jamais quoi que ce soit d'autre a son sujet. Sinon la
            -- reference, que le staff tape (`C000042`).
            if etat == ETAT_VERROUILLE then
                tOut.sous = "Verrouillé"
                tOut.colSous = COL_VERROU
            elseif ref and ref ~= "" then
                tOut.sous = ref
                tOut.colSous = COL_REF
            end
        end

        return true
    end

else

    -- ═══════════════════════════════════════════════════════════
    -- MOTEUR LEGACY
    -- ═══════════════════════════════════════════════════════════
    --
    -- C'est le moteur qui tourne par defaut (data/ark_vault_engine.txt doit
    -- contenir "vault" pour l'autre), donc celui que voient les joueurs.
    --
    -- Son rendu 3D2D d'origine a ete retire au profit de l'etiquette commune.
    -- Le laisser en place aurait affiche DEUX libelles superposes, l'ancien et
    -- le nouveau, avec des orientations et des tailles differentes.
    --
    -- Ce qui compte pour le retour arriere reste intact : la forme de l'entite,
    -- ses accesseurs, et le fait qu'aucune information de contenu ne sorte
    -- d'ici. Seule la maniere de dessiner le nom a change, et elle est
    -- desormais la meme pour tout ce qui est pose au sol.

    function ENT:Draw()
        self:DrawModel()
    end

    function ENT:ArkLabel(tOut)
        if not isfunction(self.GetChestName) then return false end

        local nom = self:GetChestName()
        if nom == "" then return false end

        tOut.titre = nom
        tOut.touche = "E"
        tOut.verbe = "Utiliser"
        -- Guichet de banque : on dit ce qu'il ouvre, et rien du contenu.
        if isfunction(self.GetChestType) and self:GetChestType() == "banque" then
            tOut.sous = "Votre compte personnel"
            tOut.verbe = "Ouvrir"
        end
        return true
    end

end

-- INSCRIPTION COMMUNE AUX DEUX MOTEURS.
--
-- Elle vivait dans la seule branche vault, si bien que les coffres restaient au
-- rendu d'origine sur un serveur legacy — c'est-a-dire dans la configuration
-- par defaut, donc chez tout le monde.
--
-- Priorite 100, devant les objets au sol (200) : debout sur un objet devant un
-- coffre, c'est le coffre qui repond a la touche, et l'etiquette le dit.
--
-- LE DOUBLE FILET, comme les places d'academie et les lits d'hopital.
-- `InitPostEntity` ne part QU'UNE FOIS, a l'entree en jeu — mais un fichier
-- d'entite arrive chez le client APRES : telecharge avec le reste, ou recharge
-- a chaud. Le hook seul ne se declenche alors jamais et l'etiquette n'existe
-- pas. `RegisterEntityClass` REMPLACE une couche de meme nom : appeler deux
-- fois ne coute rien.
local function Inscrire()
    if not ARK_LABEL3D then return end
    ARK_LABEL3D.RegisterEntityClass("ark_chest", 100, DRAW_RANGE, function(ent, tOut)
        if not isfunction(ent.ArkLabel) then return false end
        return ent:ArkLabel(tOut)
    end)
end

hook.Add("InitPostEntity", "ArkChest_Label3D", Inscrire)
if ARK_LABEL3D then Inscrire() end


-- oink.industries
-- lua source: addons/ark_inventory/lua/entities/ark_chest/shared.lua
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
-- ark_chest — FORME PARTAGEE DE L'ENTITE, DEUX MOTEURS DANS UN SEUL FICHIER
--
-- POURQUOI LA SELECTION DU MOTEUR EST REECRITE ICI
--   Les entites ne passent PAS par le chargeur d'ark_inventory : GMod balaie
--   `lua/entities/` de lui-meme, avant et independamment de tout autorun. Le
--   bloc choisi par le chargeur (`ark_vault_engine.txt`) ne peut donc pas
--   decider de la forme de cette entite ; ce fichier doit refaire le meme
--   choix, avec la meme source de verite, sinon le moteur vault tournerait
--   avec une entite de forme legacy.
--
-- POURQUOI UN FICHIER ET NON UNE CONVAR
--   Une ConVar n'est pas garantie posee a l'heure ou GMod monte les entites :
--   la forme serait tiree au sort un boot sur deux. Le fichier, lui, est lu
--   sur disque au moment exact ou on en a besoin.
--
-- PIEGE — BASCULER IMPOSE UN REDEMARRAGE COMPLET (§10.1)
--   Les deux formes REUTILISENT les memes emplacements reseau : String 0 et
--   String 1 portent ChestType/ChestOwner en legacy, DisplayName/DisplayRef en
--   vault. Un depot a chaud (fichier pose serveur allume) laisserait des
--   entites deja creees avec l'ancienne table de donnees pendant que le reste
--   du code lit la nouvelle : le decodage serait CROISE, et le client
--   afficherait une valeur pour une autre. Un changement de moteur se fait
--   serveur eteint, jamais autrement.
--
-- PIEGE — LES MIROIRS NE DECIDENT DE RIEN
--   DisplayName / DisplayRef / DisplayState sont des miroirs POUSSES par le
--   serveur, a fin de presentation seule. Rien ne doit en etre derive pour
--   autoriser, refuser, adresser ou retrouver quoi que ce soit : ce sont des
--   valeurs reseautees, donc atteignables cote client et recopiables par une
--   duplication. Toute decision se prend cote serveur a partir de
--   `ArkVault.Id(ent)`, qui interroge le registre.
-- ───────────────────────────────────────────────────────────────

ENT.Type      = "anim"
ENT.Base      = "base_gmodentity"
ENT.PrintName = "Coffre"
-- L'accent RESTE : ce n'est pas du code neuf mais une VALEUR affichee, deja en
-- production. La reecrire changerait ce que le menu Q montre en moteur legacy,
-- et une refonte des coffres n'a pas a renommer l'auteur d'une entite.
ENT.Author    = "Arkaïa"

-- Aucun duplicateur, dans les deux moteurs : une copie emporte l'identite du
-- coffre et devient un second exemplaire legitime du meme contenu.
ENT.DisableDuplicator = true
ENT.DoNotDuplicate    = true

-- ═══════════════════════════════════════════════════════════════
-- SELECTION DU MOTEUR
-- ═══════════════════════════════════════════════════════════════
--
-- Serveur : le fichier de commutation fait foi, `legacy` par defaut. Le repli
-- est deliberement le MOTEUR ANCIEN : en cas de fichier absent, illisible ou
-- rempli d'autre chose, on continue de tourner avec la forme qui correspond au
-- code de production deja charge, au lieu d'exposer une entite muette.
--
-- Client : le fichier de commutation vit dans `data/` cote SERVEUR, le client
-- ne le voit jamais. Le seul temoin fiable dont il dispose est la presence du
-- vocabulaire vault dans son cache Lua : le chargeur n'envoie les fichiers
-- `ark_inventory/vault/` (AddCSLuaFile) que lorsque le moteur vault est actif.
-- Presence du fichier == le serveur tourne en vault, donc l'entite doit avoir
-- la forme vault. C'est la meme source, vue de l'autre cote du reseau.

local ENGINE_VAULT  = "vault"
local ENGINE_LEGACY = "legacy"

local function LireMoteur()
    if SERVER then
        local brut = file.Read("ark_vault_engine.txt", "DATA")
        if not brut then return ENGINE_LEGACY end
        local val = string.lower(string.Trim(brut))
        if val == ENGINE_VAULT then return ENGINE_VAULT end
        return ENGINE_LEGACY
    end

    if file.Exists("ark_inventory/vault/sh_vault_const.lua", "LUA") then
        return ENGINE_VAULT
    end
    return ENGINE_LEGACY
end

local moteur = LireMoteur()

if moteur == ENGINE_VAULT then

    -- ═══════════════════════════════════════════════════════════
    -- MOTEUR VAULT — AUCUNE IDENTITE RESEAUTEE
    -- ═══════════════════════════════════════════════════════════
    --
    -- POURQUOI l'identite n'est plus reseautee : AdvDupe2 restaure les
    -- NetworkVars APRES Spawn, donc tout garde-fou pose dans Initialize etait
    -- contourne. Une entite dupliquee recopiait le triplet et devenait un
    -- second exemplaire legitime du meme coffre. Ici il n'y a rien a recopier :
    -- le lien vit dans un registre serveur (sv_vault_entity.lua), et le
    -- registre refuse un second porteur.
    --
    -- Pas de ENT.Category ni de ENT.AdminOnly : `Spawnable = false` retire
    -- deja l'entree du menu Q, et une categorie declaree sur une entite non
    -- spawnable ne ferait qu'entretenir l'idee qu'on peut encore poser un
    -- coffre a la main. On pose un coffre par ArkVault.Place, point.
    --
    -- Les accesseurs d'identite legacy (Get/SetChestType, ChestOwner, VaultID,
    -- ChestName, ChestMinGrade) sont DELIBEREMENT absents : le §7.1 les confie
    -- au shim `sv_vault_compat.lua`, qui les greffe sur la meta-table de
    -- l'entite cote serveur et les fait passer par le registre. Les redeclarer
    -- ici en ferait une seconde implementation — celle qui, tot ou tard,
    -- divergerait de la premiere.

    ENT.Spawnable = false      -- on ne pose plus un coffre depuis le menu Q

    function ENT:SetupDataTables()
        self:NetworkVar("String", 0, "DisplayName")
        self:NetworkVar("String", 1, "DisplayRef")
        self:NetworkVar("Int",    0, "DisplayState")   -- 0 non lie, 1 lie, 2 verrouille PIN
    end

else

    -- ═══════════════════════════════════════════════════════════
    -- MOTEUR LEGACY — FORME HISTORIQUE, INCHANGEE
    -- ═══════════════════════════════════════════════════════════
    --
    -- Reprise a l'identique de l'ancienne entite. Elle reste la forme active
    -- tant que `data/ark_vault_engine.txt` ne dit pas `vault`, et elle reste le
    -- point de retour arriere du §10.4 niveau 2 : le downgrade doit retrouver
    -- exactement les emplacements et les noms d'origine.

    ENT.Spawnable = true
    -- Libelle repris A L'IDENTIQUE de la production, accent compris : c'est la
    -- categorie du menu Q, partagee avec les autres entites du projet
    -- (« Arkaïa - Faction », « Arkaïa - Contrats »...). Ecrite sans accent, elle
    -- creerait une SECONDE categorie voisine et le coffre changerait de place
    -- sous les yeux du staff — une difference de comportement legacy.
    ENT.Category  = "Arkaïa - Inventaire"

    function ENT:SetupDataTables()
        self:NetworkVar("String", 0, "ChestType")
        self:NetworkVar("String", 1, "ChestOwner")
        self:NetworkVar("String", 2, "VaultID")
        self:NetworkVar("String", 3, "ChestName")
    end

    function ENT:SetChestMinGrade(grade)
        self:SetNWString("ArkChest_MinGrade", grade)
    end

    function ENT:GetChestMinGrade()
        return self:GetNWString("ArkChest_MinGrade", "")
    end

end


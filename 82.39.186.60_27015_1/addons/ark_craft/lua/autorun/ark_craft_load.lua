-- oink.industries
-- lua source: addons/ark_craft/lua/autorun/ark_craft_load.lua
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
--  ARK_CRAFT — LE CHARGEUR
--
--  L'ORDRE COMPTE, ET IL EST ÉCRIT ICI PLUTÔT QUE DEVINÉ. Les fichiers du
--  dossier `ark_craft/` ne sont pas dans `autorun/` : ils ne se chargent donc
--  pas tout seuls, et c'est voulu. `sh_craft_index.lua` construit ses tables
--  À SON CHARGEMENT, à partir du registre — le charger avant lui donnerait des
--  index vides, en silence, et les identifiants voyageraient tous comme zéro.
--
--  Les fichiers partagés sont aussi envoyés au client : les deux côtés lisent
--  le même registre, le même index et les mêmes bornes de postes. LE LIVRE
--  DES RECETTES DESCEND AUSSI, depuis le 16 septembre 2026 : les recettes ne
--  sont plus secrètes, le joueur les consulte toutes dans le menu et c'est le
--  niveau de son métier qui ouvre leur fabrication. Le client lit donc la
--  même pose, les mêmes réglages et les mêmes chances que le serveur applique.
-- ============================================================================

local PARTAGE = {
    "ark_craft/sh_craft_ids.lua",
    "ark_craft/sh_craft_catalogue.lua",
    "ark_craft/sh_craft_stations.lua",
    -- Les réglages viennent après les postes : ils présentent au panneau
    -- d'équilibrage les valeurs que `sh_craft_stations` déclare.
    "ark_craft/sh_craft_balance.lua",
    -- La correspondance vers l'inventaire F4. Après `sh_craft_ids` dont elle
    -- traduit les identifiants ; partagée, parce que l'écran doit lire les
    -- quantités du sac et le serveur doit les débiter.
    "ark_craft/sh_craft_f4.lua",
    -- Les valeurs d'alchimie, APRES les fiches qu'elles reecrivent : c'est elle
    -- qui fabrique les descriptions chiffrees a partir de ses propres nombres.
    "ark_craft/sh_craft_alchimie.lua",
    -- LE LIVRE DES RECETTES, partage : le menu affiche la pose exacte, les
    -- reglages et les chances de chaque recette, verrouillee ou non.
    "ark_craft/sh_craft_recipes.lua",
    -- Les paliers de l'alchimie, APRES le livre : ils l'etiquettent sans le
    -- toucher. Partages, parce que le menu affiche le tier et le niveau requis.
    "ark_craft/sh_craft_paliers.lua",
    -- L'equilibrage des recettes (quantites, chances, paliers surcharges depuis
    -- le panneau), partage : le client applique les memes surcharges a sa copie
    -- du livre quand `ARK_EQ` lui envoie les valeurs.
    "ark_craft/sh_craft_recettes_balance.lua",
}

local SERVEUR = {
    -- Le verrou de developpement d'abord : les autres fichiers s'y adossent.
    "ark_craft/sv_craft_dev.lua",
    -- La lame enduite : elle lit le sac et ecoute les degats, rien de plus.
    "ark_craft/sv_craft_enduit.lua",
    -- La primitive atomique avant tout ce qui fabrique : verrou et livraison.
    "ark_craft/sv_craft_atomique.lua",
    -- Le moteur d'indices et le carnet de recherche, plus appeles depuis le
    -- 16/09/2026 (les recettes se lisent dans le menu), sont retires le
    -- 19/12/2026 ; leur code est dans l'historique git. La table
    -- `ark_craft_carnet` reste en base, ni lue ni ecrite.
    -- Les effets d'alchimie, APRES les recettes : il repasse sur leur texte
    -- pour qu'aucune valeur ne soit ecrite deux fois dans le depot.
    "ark_craft/sv_craft_alchimie.lua",
    -- `sv_craft_inv.lua` N'EST PLUS CHARGE, ET C'EST LE POINT.
    --
    -- Il écrivait ses fonctions dans `ARK_CRAFT.Inv` — la table que TOUT le
    -- reste appelle. Le laisser en place faisait reposer une propriété de
    -- correction sur un ordre de chargement : une inversion, un re-include
    -- isolé, un rechargement à chaud dans le désordre, et le plafond de 400
    -- revenait avec son stock séparé, sans un mot dans la console.
    --
    -- Rien ne se perd : la table SQL `ark_craft_inv` est intacte, et
    -- `sv_craft_migration_f4.lua` la lit en SQL direct — il n'a jamais eu
    -- besoin de cette couche. Le fichier reste au dépôt comme archive lisible.
    "ark_craft/sv_craft_inv_f4.lua",
    -- La migration : elle ne DEFINIT que des commandes console et ne part
    -- jamais toute seule. Chargee apres la couche F4 dont elle se sert.
    "ark_craft/sv_craft_migration_f4.lua",
    "ark_craft/sv_craft_choix.lua",
    "ark_craft/sv_craft_equip.lua",
    "ark_craft/sv_craft_jobs.lua",
    -- La source UNIQUE des recettes de depart, par metier. Apres les metiers
    -- et le choix, dont elle se sert a l'appel.
    "ark_craft/sv_craft_depart.lua",
    "ark_craft/sv_craft_resolve.lua",
    -- Les recettes presentees au panneau d'equilibrage. APRES le juge : il lui
    -- demande de reconstruire son index quand une quantite change.
    -- L'alchimie et les poisons, presentes au panneau. Apres la configuration
    -- d'alchimie, dont il ne fait que montrer les champs.
    "ark_craft/sv_craft_alchimie_balance.lua",
    -- Apres les recettes, dont il deduit ce que chaque poste sait utiliser ;
    -- avant le reseau, qui envoie la liste au client.
    "ark_craft/sv_craft_utilisables.lua",
    "ark_craft/sv_craft_net.lua",
    -- Apres le reseau : il enveloppe la synchronisation du sac et se sert de
    -- `AuPoste` comme d'`EnvoyerStock`, tous deux poses par `sv_craft_net`.
    "ark_craft/sv_craft_sync.lua",
    -- En dernier : il pilote les trois chargements et se sert du reseau.
    "ark_craft/sv_craft_chargement.lua",
}

--- Les écrans. L'ordre y compte aussi : les polices et la disposition d'abord,
--- le PONT ensuite — c'est lui qui construit `ArkAtelier.Data` et
--- `ArkAtelier.Logic` que le rendu lit — et le rendu en dernier.
local CLIENT_ = {
    "ark_craft/cl_craft_etat.lua",
    -- Les charges de la lame enduite : un afficheur, sans aucune logique.
    "ark_craft/cl_craft_enduit.lua",

    -- Le tutoriel et le carnet. Ils se dessinent DANS les trois écrans, pas à
    -- côté : ce fichier ne fait que fournir le rendu et l'état, et il vient
    -- donc avant eux.
    "ark_craft/cl_craft_overlay.lua",

    -- L'écran de choix du métier vient en premier : les trois postes le
    -- réveillent quand le personnage se présente sans métier.
    "ark_craft/ui/metiers/ark_met_fonts.lua",
    "ark_craft/ui/metiers/ark_met_ui.lua",

    "ark_craft/ui/atelier/ark_atelier_fonts.lua",
    "ark_craft/ui/atelier/ark_atelier_layout.lua",
    "ark_craft/ui/atelier/cl_atelier_pont.lua",
    "ark_craft/ui/atelier/ark_atelier_ui.lua",

    -- La forge et l'alchimie partagent leur pont : il se charge avant les deux.
    "ark_craft/ui/cl_pont_slots.lua",

    "ark_craft/ui/forge/ark_forge_fonts.lua",
    "ark_craft/ui/forge/cl_forge_pont.lua",
    "ark_craft/ui/forge/ark_forge_ui.lua",

    -- La vision nocturne : elle ne fait que peindre, et lit son echeance dans
    -- une variable reseau posee par le serveur.
    "ark_craft/cl_craft_alchimie.lua",
    "ark_craft/ui/alchimie/ark_alch_fonts.lua",
    "ark_craft/ui/alchimie/cl_alchimie_pont.lua",
    "ark_craft/ui/alchimie/ark_alch_ui.lua",
}

-- L'index se construit à partir du registre : il vient donc après lui, des deux
-- côtés. Côté client, il n'indexe que les ressources et les équipements — la
-- table des recettes y est vide, ce qui suffit pour lire les numéros que le
-- serveur envoie.
local INDEX = "ark_craft/sh_craft_index.lua"

if SERVER then
    for _, f in ipairs(PARTAGE) do AddCSLuaFile(f) end
    AddCSLuaFile(INDEX)
    for _, f in ipairs(CLIENT_) do AddCSLuaFile(f) end

    for _, f in ipairs(PARTAGE) do include(f) end
    for _, f in ipairs(SERVEUR) do include(f) end
    include(INDEX)
else
    for _, f in ipairs(PARTAGE) do include(f) end
    include(INDEX)
    for _, f in ipairs(CLIENT_) do include(f) end
end


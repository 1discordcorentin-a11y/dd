-- oink.industries
-- lua source: addons/ark_items/lua/autorun/client/cl_items_sync.lua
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
--  ARK_ITEMS — réception du catalogue d'objets
--
--  Voir sv_items_sync.lua pour le pourquoi. En deux mots : la copie du
--  catalogue livrée avec le client date du démarrage du serveur, et tout objet
--  ajouté depuis lui manque. Une case tenant un objet inconnu se dessine vide
--  et ne se laisse pas attraper.
--
--  ON FUSIONNE, ON NE REMPLACE PAS. Écraser ArkItemConfig effacerait ce que les
--  autres addons y ont déposé après sh_items.lua — accessoires, masques,
--  rouleaux, armes de kenjutsu, feuilles médicales. On ne comble que les trous,
--  et une fiche déjà présente reste la sienne.
-- ============================================================================

if SERVER then return end

local tampon = {}
local recu   = false

--- On RÉCLAME au lieu d'attendre.
---
--- Le serveur poussait le catalogue vingt secondes après l'arrivée, sans savoir
--- si le client était en état de le recevoir. Pendant le téléchargement des
--- ressources, le message tombait — et rien ne le redemandait jamais. Résultat
--- mesuré le 17/08 : 1735 objets côté serveur, 765 chez tous les joueurs.
---
--- Le client, lui, sait quand il est prêt. Il demande, et il redemande tant
--- qu'il n'a rien reçu : une livraison ratée n'est plus définitive.
local function Reclamer()
    if recu then return end
    net.Start("ARK_Items_Sync_Ask")
    net.SendToServer()
end

local function Programmer()
    timer.Simple(2, Reclamer)
    -- Relances espacées : si la première se perd, les suivantes rattrapent.
    -- Elles s'arrêtent d'elles-mêmes dès que le catalogue est arrivé.
    for _, d in ipairs({ 8, 20, 45, 90 }) do
        timer.Simple(d, Reclamer)
    end
end

hook.Add("InitPostEntity", "ARK_Items_Sync_Ask", Programmer)

-- ET AU CHARGEMENT DU FICHIER, sans attendre InitPostEntity.
--
-- C'est le cas qui manquait. Un joueur qui arrive reçoit d'abord la version de
-- ce fichier figée au démarrage du serveur — l'ancienne, celle qui ne réclame
-- rien. Son InitPostEntity passe alors sans rien demander. Le renvoi à la
-- connexion lui livre ensuite CETTE version-ci, mais le hook est déjà passé :
-- il n'aurait plus jamais réclamé, et resterait au catalogue du démarrage.
--
-- Mesuré le 17/08 : serveur à 1934 fiches, arrivants bloqués à 771.
--
-- On demande donc dès que ce code s'exécute, quel que soit le chemin par lequel
-- il est arrivé. Reclamer s'arrête de lui-même une fois le catalogue reçu.
Programmer()

net.Receive("ARK_Items_Sync", function()
    local i      = net.ReadUInt(8)
    local total  = net.ReadUInt(8)
    local taille = net.ReadUInt(32)
    tampon[i] = net.ReadData(taille)

    -- On n'assemble qu'une fois TOUS les morceaux arrivés : un catalogue
    -- tronqué serait pire que pas de catalogue du tout.
    for n = 1, total do
        if not tampon[n] then return end
    end

    local comp = table.concat(tampon, "", 1, total)
    tampon = {}
    recu = true   -- les relances s'arretent d'elles-memes

    local json = util.Decompress(comp)
    local recu = json and json ~= "" and util.JSONToTable(json) or nil
    if not istable(recu) then
        print("[ARK ITEMS] catalogue illisible, rien fusionne")
        return
    end

    ArkItemConfig = ArkItemConfig or {}

    local ajout = 0
    for id, cfg in pairs(recu) do
        if ArkItemConfig[id] == nil then
            ArkItemConfig[id] = cfg
            ajout = ajout + 1
        end
    end
    hook.Run("ARK_ItemsCatalogueMerged")

    local n = 0
    for _ in pairs(ArkItemConfig) do n = n + 1 end
    print(string.format("[ARK ITEMS] catalogue synchronise : %d fiche(s) ajoutee(s), %d au total",
        ajout, n))

    if ajout > 0 then
        -- Le memo de categorie du cadrage a pu retenir « inconnu » pour ces
        -- objets ; on redessine pour que les cases reprennent leur apparence.
        if ARK_ITEMRENDER then
            ARK_ITEMRENDER.Version = (ARK_ITEMRENDER.Version or 0) + 1
        end
        if ArkInventory and ArkInventory.RefreshUI and IsValid(ArkInventory.frame) then
            ArkInventory.RefreshUI()
        end
    end
end)


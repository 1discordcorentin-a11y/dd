-- oink.industries
-- lua source: addons/ark_inventory/lua/ark_inventory/net/cl_chest_net.lua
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

-- Le round-trip JSON de BIGNET transforme les cles de slot NUMERIQUES en strings
-- ("4"), alors que le serveur (sv_chest_sql.lua) et l'UI (CurrentChestData[sID])
-- indexent en numerique. On re-normalise comme le fait le Load serveur.
local function NormalizeSlotKeys(raw)
    local items = {}
    for k, v in pairs(raw or {}) do
        items[tonumber(k) or k] = v
    end
    return items
end

-- L'identite du coffre reellement ouvert vit dans `ArkChests.CurrentChestId`,
-- POSEE A L'OUVERTURE et pas ici.
--
-- Elle etait initialisee a la racine du fichier, ce qui l'a casse : ce fichier
-- est charge AVANT celui qui cree la table `ArkChests`, donc l'indexer au
-- chargement leve « attempt to index global 'ArkChests' (a nil value) » et
-- interrompt tout l'addon d'inventaire — plus aucun coffre ne s'ouvrait.
-- Les recepteurs ci-dessous, eux, s'executent bien plus tard : la table existe.
local function Identite(cType, cOwner, vID)
    return string.format("%s|%s|%s", tostring(cType or ""), tostring(cOwner or ""), tostring(vID or ""))
end

-- ── CHRONO D'OUVERTURE (console : ark_chrono_menus 1) ──────────────────────
-- Dit ou passe le temps entre l'appui sur UTILISER et l'ecran : serveur et
-- reseau, construction du menu, premiere image. Sans cout quand il est coupe.
local CHRONO = CreateClientConVar("ark_chrono_menus", "0", true, false,
    "Affiche en console le temps d'ouverture des menus (inventaire, coffres).")
local dernierUse = 0
hook.Add("KeyPress", "ArkChest_ChronoUse", function(ply, key)
    if key == IN_USE and IsFirstTimePredicted() and CHRONO:GetBool() then dernierUse = SysTime() end
end)

ARK_BIGNET.Receive("ArkChest_Open", function(tbl)
    local ent = Entity(tonumber(tbl.ent) or 0)
    if not IsValid(ent) then return end
    local chrono = CHRONO:GetBool()
    local tRecu = SysTime()

    ArkChests.CurrentChestId   = Identite(tbl.cType, tbl.cOwner, tbl.vID)
    ArkChests.CurrentChestRyos = tonumber(tbl.ryos) or 0
    -- Compte de banque : un nombre de cases fixe, et rien a renommer.
    ArkChests.CurrentChestBanque = tbl.banque == true
    ArkChests.CurrentChestCases  = tonumber(tbl.cases)
    -- Qui d'autre a ce coffre ouvert (index d'entite) ; le fil repart a vide.
    ArkChests.Presents = istable(tbl.presents) and tbl.presents or {}
    ArkChests.Fil = {}
    ArkChests.OpenUI(ent, tbl.cType, tbl.cOwner, tbl.vID, NormalizeSlotKeys(tbl.items))
    if chrono then
        local tConstruit = SysTime()
        local reseau = ARK_BIGNET.Derniers and ARK_BIGNET.Derniers["ArkChest_Open"]
        local depuisUse = (dernierUse > 0 and tRecu - dernierUse < 20) and (tRecu - dernierUse) or nil
        local frame = ArkChests.Frame
        if IsValid(frame) then
            local peindreBase = frame.Paint
            frame.Paint = function(self, w, h)
                self.Paint = peindreBase
                print(string.format("[Chrono coffre] appui -> contenu recu : %s | reception : %d ms (%d morceau(x)) | construction : %d ms | premiere image : %d ms apres reception",
                    depuisUse and (math.floor(depuisUse * 1000) .. " ms") or "?",
                    reseau and math.floor(reseau.duree * 1000) or -1, reseau and reseau.n or 0,
                    math.floor((tConstruit - tRecu) * 1000), math.floor((SysTime() - tRecu) * 1000)))
                if peindreBase then return peindreBase(self, w, h) end
            end
        end
    end
end)

-- ── PLUSIEURS JOUEURS DANS LE MEME COFFRE ───────────────────────────────────
--
-- Le serveur dit qui regarde le coffre, qui vient d'y changer quoi, et pourquoi
-- un geste a ete refuse. Rien de tout ca ne decide de quoi que ce soit : le
-- contenu affiche reste celui de ArkChest_Sync, l'etat reel du serveur.

ARK_BIGNET.Receive("ArkChest_Presence", function(tbl)
    if tbl.id ~= ArkChests.CurrentChestId then return end
    ArkChests.Presents = istable(tbl.qui) and tbl.qui or {}
    if ArkChests.MajPresence then ArkChests.MajPresence() end
end)

net.Receive("ArkChest_Activite", function()
    local id     = net.ReadString()
    local qui    = net.ReadUInt(16)
    local sys    = net.ReadString()
    local cases  = {}
    for i = 1, net.ReadUInt(8) do cases[i] = net.ReadUInt(16) end
    local objets = {}
    for i = 1, net.ReadUInt(4) do
        objets[i] = { id = net.ReadString(), d = net.ReadInt(32) }
    end
    local ryos   = net.ReadInt(32)

    if id ~= ArkChests.CurrentChestId or not IsValid(ArkChests.Frame) then return end
    if ArkChests.Activite then
        ArkChests.Activite({ qui = qui, sys = sys, cases = cases, objets = objets, ryos = ryos })
    end
end)

net.Receive("ArkChest_Refus", function()
    local code = net.ReadUInt(4)
    local qui  = net.ReadUInt(16)
    local solde = code == 2 and net.ReadDouble() or nil
    if not IsValid(ArkChests.Frame) or not ArkChests.Refus then return end
    ArkChests.Refus(code, qui, solde)
end)

-- Le serveur nous retire le coffre (supprime, deplace, reconfigure). On ferme
-- la fenetre : la garder ouverte laisserait le joueur manipuler un coffre qui
-- n'existe plus, et son prochain depot ressusciterait la ligne SQL effacee.
net.Receive("ArkChest_ForceClose", function()
    if IsValid(ArkChests.Frame) then
        ArkChests.Frame:Remove()   -- OnRemove nettoie l'etat et previent le serveur
    end
    notification.AddLegacy("Ce coffre n'est plus disponible.", NOTIFY_GENERIC, 4)
end)

ARK_BIGNET.Receive("ArkChest_Sync", function(tbl)
    -- CONTROLE D'IDENTITE (13/08/2026).
    --
    -- Ce recepteur ecrivait le contenu recu SANS SE DEMANDER de quel coffre il
    -- venait — et la trame ne portait meme pas cette information. Combine a la
    -- course entre deux lectures en base cote serveur, un joueur pouvait voir
    -- s'afficher le contenu d'un coffre qui n'etait pas le sien.
    --
    -- On compare desormais a l'identite recue a l'OUVERTURE. Une trame qui ne
    -- correspond pas est ignoree : elle est perimee par construction, et le
    -- serveur enverra celle du bon coffre. Mieux vaut une fenetre qui ne se
    -- rafraichit pas qu'une fenetre qui ment.
    if tbl.cType ~= nil then
        local recue = Identite(tbl.cType, tbl.cOwner, tbl.vID)
        if ArkChests.CurrentChestId and recue ~= ArkChests.CurrentChestId then return end
    end

    ArkChests.CurrentChestData = NormalizeSlotKeys(tbl.items)
    ArkChests.CurrentChestRyos = tonumber(tbl.ryos) or 0

    if IsValid(ArkChests.Frame) then
        ArkChests.RefreshUI()
    end
end)


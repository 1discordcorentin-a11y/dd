-- oink.industries
-- lua source: addons/ark_inventory/lua/ark_inventory/v2/cl_chest_v2_pin.lua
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

if not CLIENT then return end

local MIN_LEN = 4

local function Envoyer(pin)
    net.Start("ArkChestV2_SubmitPin")
        net.WriteString(pin)
    net.SendToServer()
end

local function OpenPinDialog(ent)
    if not IsValid(ent) then return end

    -- Socle absent (chargement partiel) : on garde une saisie fonctionnelle
    -- plutôt qu'un coffre impossible à ouvrir.
    if not ARK_UI then
        Derma_StringRequest("Code du coffre", "Entre le code du coffre.", "",
            function(pin) if #pin >= MIN_LEN then Envoyer(pin) end end)
        return
    end

    local UI = ARK_UI
    UI.Prompt{
        title       = "Coffre verrouillé",
        text        = "Entre le code à " .. MIN_LEN .. " chiffres pour l'ouvrir.",
        placeholder = string.rep("•", MIN_LEN),
        numeric     = true,
        confirm     = "OUVRIR",
        onConfirm   = function(pin)
            pin = string.Trim(pin or "")
            if #pin < MIN_LEN then
                -- Avant, un code trop court ne faisait RIEN : le joueur croyait
                -- que le bouton était mort. On le dit, et on rouvre la saisie.
                UI.Alert{
                    title  = "Code trop court",
                    text   = "Il faut au moins " .. MIN_LEN .. " chiffres.",
                    accent = UI.WARN,
                    onClose = function()
                        timer.Simple(0, function() OpenPinDialog(ent) end)
                    end,
                }
                return
            end
            Envoyer(pin)
        end,
    }
end

net.Receive("ArkChestV2_RequestPin", function()
    local ent = net.ReadEntity()
    OpenPinDialog(ent)
end)


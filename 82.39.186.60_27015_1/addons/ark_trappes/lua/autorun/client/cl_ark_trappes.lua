-- oink.industries
-- lua source: addons/ark_trappes/lua/autorun/client/cl_ark_trappes.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- ───────────────────────────────────────────────────────────────

-- Pavé de code des trappes de la map (le serveur vérifie tout ; ici on ne fait
-- que demander les chiffres).

if not CLIENT then return end

local MIN_LEN, MAX_LEN = 4, 4

local function Envoyer(code)
    net.Start("ARK_Trappe_Code")
        net.WriteString(code)
    net.SendToServer()
end

local function Ouvrir()
    if not ARK_UI then
        Derma_StringRequest("Trappe", "Entre le code.", "", function(code)
            code = string.Trim(code or "")
            if #code >= MIN_LEN and #code <= MAX_LEN then Envoyer(code) end
        end)
        return
    end

    local UI = ARK_UI
    UI.Prompt{
        title       = "Trappe verrouillée",
        text        = "Entre le code pour l'ouvrir.",
        placeholder = string.rep("•", MIN_LEN),
        numeric     = true,
        confirm     = "OUVRIR",
        onConfirm   = function(code)
            code = string.Trim(code or "")
            if #code < MIN_LEN or #code > MAX_LEN then
                UI.Alert{
                    title  = "Code invalide",
                    text   = "Il faut " .. MIN_LEN .. " chiffres.",
                    accent = UI.WARN,
                }
                return
            end
            Envoyer(code)
        end,
    }
end

net.Receive("ARK_Trappe_Demande", function()
    net.ReadEntity()
    Ouvrir()
end)


-- oink.industries
-- lua source: addons/!_ark_fxscan/lua/autorun/client/cl_ark_fxscan_test.lua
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

if SERVER then return end

local GATE = "ARK_FxScan_TestGate"
local _active = {}

-- La porte de test ne s'inscrit au balayage qu'au premier `ark_fxscan_test_on` (19/12/2026). Inscrite au chargement,
-- elle etait relue toutes les 0,2 s sur chaque joueur, chez chaque client, alors que le serveur ne l'ecrit jamais :
-- elle valait toujours faux.
local _inscrite = false
local function Inscrire()
    if _inscrite then return true end
    if not ARK_FxScan or not ARK_FxScan.RegisterBool then
        print("[ARK_FxScan TEST] Module non charge, test desactive.")
        return false
    end

    ARK_FxScan.RegisterBool(GATE, _active,
        function(ply)
            print(string.format("[ARK_FxScan TEST] +ON  %s", IsValid(ply) and ply:Nick() or "?"))
        end,
        function(ply)
            print(string.format("[ARK_FxScan TEST] -OFF %s", IsValid(ply) and ply:Nick() or "?"))
        end
    )
    _inscrite = true
    print("[ARK_FxScan TEST] Registered gate '" .. GATE .. "'")
    return true
end

concommand.Add("ark_fxscan_test_on", function()
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    if not Inscrire() then return end
    lp:SetNWBool(GATE, true)
    print("[ARK_FxScan TEST] LocalPlayer NWBool = true")
end)

concommand.Add("ark_fxscan_test_off", function()
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    lp:SetNWBool(GATE, false)
    print("[ARK_FxScan TEST] LocalPlayer NWBool = false")
end)

concommand.Add("ark_fxscan_test_dump", function()
    local n = 0
    for ply in pairs(_active) do
        if IsValid(ply) then
            print(string.format("  active: %s", ply:Nick()))
            n = n + 1
        end
    end
    print(string.format("[ARK_FxScan TEST] %d joueurs actifs", n))
end)


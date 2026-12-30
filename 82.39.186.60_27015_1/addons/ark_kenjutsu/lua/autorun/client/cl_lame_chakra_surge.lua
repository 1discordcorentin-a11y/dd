-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/autorun/client/cl_lame_chakra_surge.lua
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

local col = Color(70, 140, 255, 80)
local colEdge = Color(120, 200, 255, 140)

-- Active Set (scan 5Hz ARK_FxScan) : plus de scan player.GetAll + GetNWBool
-- par frame — early-out total quand aucune lame surge n'est active.
local surgeSet = {}
if ARK_FxScan and ARK_FxScan.RegisterBool then
    ARK_FxScan.RegisterBool("Ark_LameChakraSurge", surgeSet)
end

local toDraw = {}

hook.Add("PreDrawHalos", "Ark_LameChakraSurge_Halo", function()
    if next(surgeSet) == nil then return end
    local n = 0
    for p in pairs(surgeSet) do
        if IsValid(p) and p:Alive() then
            n = n + 1
            toDraw[n] = p
        end
    end
    for i = n + 1, #toDraw do toDraw[i] = nil end
    if n == 0 then return end
    ARK.HaloAdd(toDraw, col, 2, 2, 1, true, true)
    ARK.HaloAdd(toDraw, colEdge, 0.4, 0.4, 2, true, true)
end)

net.Receive("Ark_ChakraBlades_Special", function()
    local ply = net.ReadEntity()
    if not IsValid(ply) then return end

    ParticleEffectAttach("arkaia_chakra_player_add_5", PATTACH_ABSORIGIN_FOLLOW, ply, 0)
end)


-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/autorun/kusamaru_cycle.lua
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

local JUTSU_ID = "kusamaru_cycle"
local CLAN_NAME = "Kusamaru"

if SERVER then include("ark_sv_blocs/autorun/kusamaru_cycle.lua")(JUTSU_ID, CLAN_NAME) end  -- 08/12 (Lua envoye aux joueurs) : partie serveur sortie dans ark_sv_blocs/autorun/kusamaru_cycle.lua, plus envoyee aux joueurs

if CLIENT then
    local hp_color = Color(200, 40, 40, 255)
    local kusa_color = Color(40, 200, 40, 255)

    -- Passif permanent : le hook PreDrawHalos tourne a chaque frame chez TOUS
    -- les clients. Avant, il relisait clan + niveau (2 GetNWString + lower +
    -- concat) par frame, puis chez les Kusamaru parcourait les 60 joueurs avec
    -- leurs lectures reseau et allouait une table a chaque frame (OPTIMISATION.md
    -- §2). Le clan et le niveau ne bougent qu'a l'achat ou au reset de la
    -- technique : on les relit a 1 Hz. La liste des allies KO/morts est
    -- reconstruite a 5 Hz dans une table reutilisee (vidage en place) ; le
    -- ragdoll d'un mort arrive cote client APRES le passage a non-Alive, la
    -- reconstruction periodique le rattrape au tick suivant. Le halo lui-meme
    -- reste dessine a chaque frame : ARK.HaloAdd refiltre IsValid + distance
    -- + cap par appel, donc une entree perimee (ragdoll retire, joueur parti)
    -- est ignoree exactement comme avant.
    local NW_LEVEL = "Ark_ClanJutsu_" .. JUTSU_ID
    local GATE_REFRESH = 1.0
    local SCAN_REFRESH = 0.2
    local SCAN_RADIUS_SQ = 3000 * 3000

    local gateNext, gateOK = 0, false
    local scanNext = 0
    local targets, nTargets = {}, 0

    local function ViderCibles()
        for i = nTargets, 1, -1 do targets[i] = nil end
        nTargets = 0
    end

    local function ScannerAllies(lp)
        ViderCibles()

        local myFaction = string.lower(lp:GetNWString("CharacterFaction", lp:GetNWString("Ark_Faction", "")))
        local myPos = lp:GetPos()

        for _, p in ipairs(player.GetAll()) do
            if p == lp then continue end
            if p:GetPos():DistToSqr(myPos) > SCAN_RADIUS_SQ then continue end

            -- Allie = meme faction, ou l'une des deux inconnue (semantique d'origine).
            local pFaction = string.lower(p:GetNWString("CharacterFaction", p:GetNWString("Ark_Faction", "")))
            if pFaction ~= myFaction and pFaction ~= "" and myFaction ~= "" then continue end

            if not p:Alive() then
                local rag = p:GetRagdollEntity()
                if IsValid(rag) then
                    nTargets = nTargets + 1
                    targets[nTargets] = rag
                end
                nTargets = nTargets + 1
                targets[nTargets] = p
            elseif p:GetNWBool("Ark_KO", false) then
                nTargets = nTargets + 1
                targets[nTargets] = p
            end
        end
    end

    hook.Add("PreDrawHalos", "Kusamaru_Cycle_Halos", function()
        local now = RealTime()

        if now >= gateNext then
            gateNext = now + GATE_REFRESH
            local lp = LocalPlayer()
            gateOK = IsValid(lp)
                and string.lower(lp:GetNWString("CharacterClan", lp:GetNWString("Ark_Clan", ""))) == "kusamaru"
                and lp:GetNWInt(NW_LEVEL, 0) ~= 0
            if not gateOK and nTargets > 0 then ViderCibles() end
        end
        if not gateOK then return end

        if now >= scanNext then
            scanNext = now + SCAN_REFRESH
            ScannerAllies(LocalPlayer())
        end

        if nTargets > 0 then
            ARK.HaloAdd(targets, kusa_color, 2, 2, 2, true, true)
        end
    end)
end


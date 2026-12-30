-- oink.industries
-- lua source: addons/ark_missions/lua/ark_missions/cl_mission_utils.lua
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

if CLIENT then
    ARK_MISSIONS = ARK_MISSIONS or {}
    ARK_MISSIONS.Client = ARK_MISSIONS.Client or {}

    local function LocalPlayerGradeKey()
        local ply = LocalPlayer()
        if not IsValid(ply) then return "genin" end
        local g = ply.Ark_CharacterData and ply.Ark_CharacterData.ark_grade
        if g and g ~= "" then return g end
        return ply:GetNWString("CharacterGrade", "genin")
    end

    function ARK_MISSIONS.Client.IsMissionVisibleForMe(config)
        if not config then return false end
        if not IsValid(LocalPlayer()) then return false end
        local pg = LocalPlayerGradeKey()

        if config.allowed_grades then
            for _, g in ipairs(config.allowed_grades) do
                if g == pg then return true end
            end
            return false
        end

        if config.grade_req and ARK_GRADES_ORDERED then
            local pIdx, rIdx = 0, 0
            for i, grade in ipairs(ARK_GRADES_ORDERED) do
                if grade == pg then pIdx = i end
                if grade == config.grade_req then rIdx = i end
            end
            if rIdx == 0 then return true end
            return pIdx >= rIdx
        end

        return true
    end

    function ARK_MISSIONS.Client.FormatGradeRequirementLabel(config)
        if not config then return "—" end
        if config.allowed_grades then
            local parts = {}
            for _, gk in ipairs(config.allowed_grades) do
                table.insert(parts, (ARK_GetGradeLabel and ARK_GetGradeLabel(gk)) or gk)
            end
            return table.concat(parts, " · ")
        end
        if config.grade_req then
            local lb = (ARK_GetGradeLabel and ARK_GetGradeLabel(config.grade_req)) or config.grade_req
            return "À partir de " .. lb
        end
        return "Tous grades"
    end

    function ARK_MISSIONS.Client.CanShowBoardValidateButton(missionId, config, progress)
        if not config or not missionId or not progress then return false end
        -- Mission de terrain : elle se valide sur place a la derniere etape. Le
        -- bouton n'est qu'un secours, si cette validation a echoue (erreur de
        -- base) : sans lui la mission finie resterait bloquee jusqu'a expirer.
        if config.mission_kind == "terrain" then
            return progress.terrain_fini == true
        end
        if not config.complete_at_board_only then return false end
        if config.mission_kind == "recuperation_forge" then
            return (progress.raw_forge_count or 0) >= (tonumber(config.consume_raw_forge_qty) or 3)
        end
        if config.mission_kind == "pvp_faction_elite" then
            return progress.pvp_kill_valid == true
        end
        if config.mission_kind == "counter" then
            local c = config.counter
            return c ~= nil and (tonumber(progress[c.field]) or 0) >= c.target
        end
        return false
    end
end

function ColorAlpha(col, alpha)
    return Color(col.r, col.g, col.b, alpha)
end


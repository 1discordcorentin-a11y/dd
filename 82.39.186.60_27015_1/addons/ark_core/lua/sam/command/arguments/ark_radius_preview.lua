-- oink.industries
-- lua source: addons/ark_core/lua/sam/command/arguments/ark_radius_preview.lua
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

if SAM_LOADED then return end

local sam, command = sam, sam.command

local function get_number(argument, input, gsub)
    if (input == "" or input == nil) and argument.optional then
        if argument.default ~= nil then
            return argument.default
        end
        return ""
    end

    local number = tonumber(input)
    if gsub ~= false and not isnumber(number) then
        number = tonumber(input:gsub("%D", ""), 10)
    end

    return number
end

if CLIENT then
    ARK_SAM_RADIUS_PREVIEW = ARK_SAM_RADIUS_PREVIEW or {}

    local P = ARK_SAM_RADIUS_PREVIEW
    local HOOK = "ARK_SAM_RadiusPreviewDraw"
    local MENU_HOOK = "ARK_SAM_RadiusPreviewMenuWatch"
    local SPHERE_COL = Color(70, 160, 255, 45)

    local function stopMenuWatch()
        hook.Remove("Think", MENU_HOOK)
    end

    local function isSamMenuOpen()
        if not sam or not sam.menu or not sam.menu.get then return false end
        local menu = sam.menu.get()
        return IsValid(menu) and menu:IsVisible()
    end

    local function startMenuWatch()
        if P.menuWatching then return end
        P.menuWatching = true
        hook.Add("Think", MENU_HOOK, function()
            if not P.fromMenu then
                P.menuWatching = false
                stopMenuWatch()
                return
            end
            if isSamMenuOpen() then return end
            P.Stop()
        end)
    end

    function P.Stop()
        P.radius = nil
        P.menuEntry = nil
        P.fromMenu = false
        P.expire = 0
        P.menuWatching = false
        stopMenuWatch()
        hook.Remove("PostDrawTranslucentRenderables", HOOK)
    end

    function P.SetMenuRadius(radius, entry)
        local r = tonumber(radius)
        if not r or r <= 0 then
            if P.menuEntry == entry then
                P.Stop()
            end
            return
        end

        P.radius = r
        P.menuEntry = entry
        P.fromMenu = true
        P.expire = 0
        hook.Add("PostDrawTranslucentRenderables", HOOK, P.Draw)
        startMenuWatch()
    end

    function P.Flash(radius, duration)
        local r = tonumber(radius)
        if not r or r <= 0 then return end
        P.fromMenu = false
        P.radius = r
        P.menuEntry = nil
        P.expire = CurTime() + (duration or 3)
        stopMenuWatch()
        hook.Add("PostDrawTranslucentRenderables", HOOK, P.Draw)
    end

    function P.Draw()
        local ply = LocalPlayer()
        if not IsValid(ply) then
            P.Stop()
            return
        end

        if P.expire > 0 and CurTime() > P.expire then
            P.Stop()
            return
        end

        local radius = P.radius
        if not radius or radius <= 0 then
            P.Stop()
            return
        end

        local pos = ply:GetPos()
        render.SetColorMaterial()
        render.SuppressEngineLighting(true)
        render.CullMode(MATERIAL_CULLMODE_CW)
        render.DrawSphere(pos, radius, 28, 28, SPHERE_COL)
        render.CullMode(MATERIAL_CULLMODE_CCW)
        render.DrawSphere(pos, radius, 28, 28, SPHERE_COL)
        render.SuppressEngineLighting(false)
    end
end

command.new_argument("ark_radius_preview")
    :OnExecute(function(argument, input, ply, _, result, i)
        local number = get_number(argument, input)
        if number == "" then
            result[i] = nil
        elseif not number then
            ply:sam_send_message("invalid", {
                S = argument.hint or "number", S_2 = input
            })
            return false
        else
            if argument.min then
                number = math.max(number, argument.min)
            end
            if argument.max then
                number = math.min(number, argument.max)
            end
            if argument.round then
                number = math.Round(number)
            end
            result[i] = number
        end
    end)
    :Menu(function(set_result, body, buttons, argument)
        local number_entry = buttons:Add("SAM.TextEntry")
        number_entry:SetUpdateOnType(true)
        number_entry:SetNumeric(true)
        number_entry:SetTall(25)

        number_entry:SetCheck(function(number)
            number = get_number(argument, number, false)
            set_result(number)
            if CLIENT and ARK_SAM_RADIUS_PREVIEW then
                if number then
                    ARK_SAM_RADIUS_PREVIEW.SetMenuRadius(number, number_entry)
                elseif ARK_SAM_RADIUS_PREVIEW.menuEntry == number_entry then
                    ARK_SAM_RADIUS_PREVIEW.Stop()
                end
            end
            return number or false
        end)

        function number_entry:OnRemove()
            if CLIENT and ARK_SAM_RADIUS_PREVIEW and ARK_SAM_RADIUS_PREVIEW.menuEntry == self then
                ARK_SAM_RADIUS_PREVIEW.Stop()
            end
        end

        local hint = argument.hint or "rayon"
        if argument.default then
            hint = hint .. " = " .. tostring(argument.default)
        end
        number_entry:SetPlaceholder(hint)

        if argument.default and CLIENT and ARK_SAM_RADIUS_PREVIEW then
            timer.Simple(0, function()
                if not IsValid(number_entry) then return end
                ARK_SAM_RADIUS_PREVIEW.SetMenuRadius(argument.default, number_entry)
            end)
        end

        return number_entry
    end)
:End()


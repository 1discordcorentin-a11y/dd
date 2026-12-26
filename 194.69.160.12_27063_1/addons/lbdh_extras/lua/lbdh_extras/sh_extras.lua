-- oink.industries
-- lua source: addons/lbdh_extras/lua/lbdh_extras/sh_extras.lua
--[[
    LBDH - Extras : helpers partages (validation, droits, correspondances)
]]

local C = LBDH_Extras.Config

function LBDH_Extras.ExtraInfo(id)
    for _, e in ipairs(C.Extras) do
        if e.id == id then return e end
    end
    return nil
end

function LBDH_Extras.IsAdmin(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    if C.AdminSteamIDs[ply:SteamID64() or ""] then return true end
    if C.AdminGroups[ply:GetUserGroup() or ""] then return true end
    -- Meme cercle que l'attribution des medailles, s'il est defini.
    if LBDH_Medailles and LBDH_Medailles.IsAdmin then return LBDH_Medailles.IsAdmin(ply) end
    return false
end

-- "STEAM_0:1:123" ou "7656119..." -> SteamID64 (chaine), nil si illisible.
function LBDH_Extras.NormalizeSid(str)
    str = string.Trim(tostring(str or ""))
    if str == "" then return nil end
    if string.match(str, "^%d+$") and #str >= 15 then return str end
    if string.match(str, "^STEAM_%d:%d:%d+$") then
        local s64 = util.SteamIDTo64(str)
        if s64 and s64 ~= "0" then return s64 end
    end
    return nil
end

-- Nettoie et valide un titre. Renvoie le titre pret a l'emploi, ou nil + raison.
-- Interdits : balises et separateurs interpretes par echat (< > { } : ;), crochets,
-- barres, caracteres de controle. Les accents sont acceptes (UTF-8).
function LBDH_Extras.ValidateTitre(text)
    text = string.Trim(tostring(text or ""))
    text = string.gsub(text, "%s+", " ")
    if text == "" then return nil, "Titre vide." end

    for i = 1, #text do
        local b = string.byte(text, i)
        if b < 32 then return nil, "Caractere invalide." end
    end
    if string.find(text, "[<>{}:;%[%]|\\`]") then
        return nil, "Caracteres interdits : < > { } : ; [ ] | \\ `"
    end

    local n = utf8.len(text) or #text
    if n > C.TitreMax then
        return nil, "Titre trop long (" .. n .. " caracteres, maximum " .. C.TitreMax .. ")."
    end
    return text
end

-- Camp deduit du chemin du modele : c'est ce qui decide de la tenue de parade.
function LBDH_Extras.FactionOfModel(model)
    model = string.lower(model or "")
    if string.find(model, "/wss/", 1, true) or string.find(model, "^models/ad/") then return "ALL" end
    if string.find(model, "^models/combat/") or string.find(model, "^models/formal/") then return "US" end
    return nil
end

-- Uniforme de parade correspondant a un modele de combat, ou nil s'il n'y en a
-- pas pour ce camp / ce palier. Ne verifie PAS l'existence du fichier.
function LBDH_Extras.TenueModelFor(model)
    model = string.lower(model or "")
    local faction = LBDH_Extras.FactionOfModel(model)
    if not faction then return nil end

    local tier, skin
    if faction == "US" then
        tier, skin = string.match(model, "^models/combat/[%w_]+/(%a+)/[%w_]+_(%d%d)%.mdl$")
        if not tier then
            -- deja en tenue de parade : on garde
            if string.find(model, "^models/formal/") then return model end
        end
    else
        tier, skin = string.match(model, "^models/hts/comradebear/pm0v3/player/wss/[%w_]+/(%a+)/[%w_]+_(%d%d)%.mdl$")
        if string.find(model, "formal", 1, true) then return model end
    end
    if not tier then return nil end

    local tpl = C.Tenues[faction] and C.Tenues[faction][tier]
    if not tpl then return nil end
    return string.format(tpl, skin or C.TenueSkinDefaut), string.format(tpl, C.TenueSkinDefaut)
end


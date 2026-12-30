-- oink.industries
-- lua source: addons/ark_characters/lua/ark_characters/cl_outfit_bandeaux.lua
-- Les plaques incluses dans une tenue suivent celle envoyée pour la tête.
-- Les atlas corrigés ne changent que le symbole, jamais le skin de l'objet.
local registry = include("ark_characters/outfit_bandeaux_data.lua")
local villages = {}
for suffix, village in pairs({konoha = "konoha", kiri = "kiri",
    sunagakure = "suna", konoha_raye = "nukenin"}) do
    villages["models/slayn/arkaia/naruto_head/arkaia_bandeau_" .. suffix] = village
end

local function normalize(path)
    return isstring(path) and path:gsub("\\", "/"):lower():gsub("^materials/", ""):gsub("%.vmt$", "") or ""
end

-- 08/12 soir (FPS en foule) : appele une fois par joueur et par image (ARK_ForceSkinColor) ; normalize fait 3 gsub et un
-- lower a chaque fois. Village retenu par chaine de plaque (ensemble fini) : meme resultat.
local villageDe = {}
function ARK_SetOutfitBandeau(body, plaque)
    if not IsValid(body) then return end
    -- Ne jamais utiliser le village du joueur local pour habiller quelqu'un d'autre.
    if isstring(plaque) then
        local v = villageDe[plaque]
        if v == nil then
            v = villages[normalize(plaque)] or false
            villageDe[plaque] = v
        end
        body._ArkOutfitVillage = v or nil
        return
    end
    body._ArkOutfitVillage = villages[normalize(plaque)]
end

-- file.Exists sur "GAME" parcourt tous les contenus montes (jusqu'a 2 ms par appel, banc du 22/11/2026) et tourne ici
-- pendant le dessin d'un joueur : reponse retenue, un « non » redemande apres 30 s.
local existe = {}
local function VmtExiste(path)
    local r = existe[path]
    if r == true then return true end
    if r and CurTime() < r then return false end
    local ok = file.Exists("materials/" .. path .. ".vmt", "GAME")
    existe[path] = ok or (CurTime() + 30)
    return ok
end

function ARK_GetOutfitBandeauMaterial(body, source)
    if not registry.models[normalize(body:GetModel())] then return source end
    local village = body._ArkOutfitVillage
    local prefix = village and registry.materials[normalize(source)]
    if not prefix then return source end
    local path = prefix .. "_" .. village
    -- Une ancienne version du pack garde la tenue originale, sans damier rose.
    if not VmtExiste(path) then return source end
    return path, registry.fullPlates[normalize(source)] == true
end

function ARK_ApplyOutfitBandeaux(body)
    if not IsValid(body) then return end
    local model, skin = normalize(body:GetModel()), body:GetSkin()
    local key = model .. ":" .. skin .. ":" .. (body._ArkOutfitVillage or "")
    if key ~= body._ArkOutfitBandeauKey then
        -- Effacer uniquement nos propres remplacements secondaires.
        for slot, path in pairs(body._ArkOutfitBandMaterials or {}) do
            if body:GetSubMaterial(slot) == path then body:SetSubMaterial(slot, nil) end
        end
        body._ArkOutfitBandMaterials = {}
        body._ArkOutfitBandeauKey = key
        if body._ArkOutfitVillage and ARK_GetOutfitSkinMaterial then
            for _, slot in ipairs(registry.models[model] or {}) do
                -- Le slot 0 est composé avec la carnation par ARK_ApplyBodySkinColor.
                if slot ~= 0 then
                    local source = ARK_GetOutfitSkinMaterial(model, skin, slot)
                    local path = source and ARK_GetOutfitBandeauMaterial(body, source)
                    if path and path ~= source then body._ArkOutfitBandMaterials[slot] = path end
                end
            end
        end
    end
    -- Réaffirmer après une sortie de dormance, même si le village n'a pas changé.
    for slot, path in pairs(body._ArkOutfitBandMaterials or {}) do
        if body:GetSubMaterial(slot) ~= path then body:SetSubMaterial(slot, path) end
    end
end


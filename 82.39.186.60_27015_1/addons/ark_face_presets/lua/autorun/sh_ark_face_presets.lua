-- oink.industries
-- lua source: addons/ark_face_presets/lua/autorun/sh_ark_face_presets.lua
-- Choix volontaire : absence de marqueur = visage historique, sans migration.
if SERVER then AddCSLuaFile() end
ARK_FACE = ARK_FACE or {}
ARK_FACE.Presets = {
    { id = "aoi", name = "Aoi", group = 1, flexes = { eyes_w_hinata = 1, eyebrows_w_hinata = 1, mouth_w_hinata_next = 1, nose_w_original02 = 1 } },
    { id = "kaede", name = "Kaede", group = 2, flexes = { eyes_w_temari = 1, eyebrows_w_ino = 1, mouth_w_mei = 1, nose_w_mei = 1 } },
    { id = "rin", name = "Rin", group = 3, flexes = { eyes_w_tenten = 1, eyebrows_w_tenten = 1, mouth_w_tenten_next = 1, nose_w_sarada = 1 } },
    { id = "shiori", name = "Shiori", group = 4, flexes = { eyes_w_konan = 1, eyebrows_w_konan = 1, mouth_w_konan = 1, nose_w_konan = 1 } },
    { id = "akane", name = "Akane", group = 5, flexes = { eyes_w_tsunade = 1, eyebrows_w_kushina = 1, mouth_w_tsunade = 1, nose_w_tsunade = 1 } },
    { id = "yuna", name = "Yuna", group = 6, flexes = { eyes_w_sakura = 1, eyebrows_w_sakura = 1, mouth_w_sakura = 1, nose_w_sarada = 1 } },
}
ARK_FACE.ById = {}
for _, preset in ipairs(ARK_FACE.Presets) do ARK_FACE.ById[preset.id] = preset end
local prefix = "arkaia_face_"
function ARK_FACE.IsMetadata(name)
    return isstring(name) and string.sub(name, 1, #prefix) == prefix
end
-- 09/12/2026 (FPS de l'apparence) : clé de chaque préréglage faite une fois (Read tourne à chaque dessin de tête).
-- Même chaîne qu'avant. Coupe-circuit : ark_apparence_legere 0 (sh_ark_dessin_reglages.lua).
local CLES = {}   -- id du préréglage -> clé de métadonnée (même chaîne que prefix .. id)
local cvLegere
local function legere()
    if not cvLegere then cvLegere = GetConVar("ark_apparence_legere") end
    return not cvLegere or cvLegere:GetBool()
end
function ARK_FACE.Read(flexes)
    if not istable(flexes) then return "" end
    if legere() then
        for _, preset in ipairs(ARK_FACE.Presets) do
            local id = preset.id
            local cle = CLES[id]
            if cle == nil then
                cle = prefix .. id
                CLES[id] = cle
            end
            if flexes[cle] == 1 then return preset.id end
        end
        return ""
    end
    for _, preset in ipairs(ARK_FACE.Presets) do
        if flexes[prefix .. preset.id] == 1 then return preset.id end
    end
    return ""
end
function ARK_FACE.ValidMetadata(flexes)
    local count = 0
    for name, value in pairs(flexes) do
        if ARK_FACE.IsMetadata(name) then
            if not ARK_FACE.ById[string.sub(name, #prefix + 1)] or value ~= 1 then return false end
            count = count + 1
            if count > 1 then return false end
        end
    end
    return true
end
function ARK_FACE.Write(flexes, id, sex)
    for name in pairs(flexes) do
        if ARK_FACE.IsMetadata(name) then flexes[name] = nil end
    end
    if (sex == "femme" or sex == "Femme") and ARK_FACE.ById[id] then
        flexes[prefix .. id] = 1
    end
end
if CLIENT then
    -- ht (facultatif) : la table de la tête (GetTable), lue à la place de head.X (même table vivante).
    function ARK_FACE.Apply(head, flexes, ht)
        if not IsValid(head) then return end
        local t = ht or head
        local model = head:GetModel()
        if t._ArkFaceModel ~= model then
            t._ArkFaceModel = model
            t._ArkFaceGroup = head:FindBodygroupByName("Head")
        end
        local group = t._ArkFaceGroup
        -- Un client qui telecharge encore le pack conserve son ancien visage.
        if not group or group < 0 or head:GetBodygroupCount(group) < 7 then return end
        local preset = ARK_FACE.ById[ARK_FACE.Read(flexes)]
        local value = preset and preset.group or 0
        if head:GetBodygroup(group) ~= value then head:SetBodygroup(group, value) end
    end
end


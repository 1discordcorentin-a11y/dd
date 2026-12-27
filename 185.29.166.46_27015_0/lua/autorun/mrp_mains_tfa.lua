-- oink.industries
-- lua source: lua/autorun/mrp_mains_tfa.lua
-- Mains à la première personne des PM Marnal sur les armes TFA (ValveBiped et INS2).
-- Reprise fusionnée de marnal_tom_heads_hands, marnal_fr_tom_hands_compat, marnal_ru_tfa_hands_compat
-- et marnal_gp_hands (addons marnal_tenues_*, version du 12/12/2026, retirés à l'installation de Paradox).
-- Le serveur choisit les mains (gamemode militaryrp, modules/uniforms/sv_hands.lua). Ce fichier, côté
-- client seulement, replace les os d'aide Wrist et Ulna des mains natives, et prend les variantes
-- « TFA » des mains féminines françaises et russes le temps où une arme TFA est en main.
if SERVER then AddCSLuaFile() return end

local KEY = "MRPMainsTFA"
local old = _G[KEY]
if old and old.Shutdown then old.Shutdown() end
local addon = { version = 1, tracked = setmetatable({}, { __mode = "k" }) }
_G[KEY] = addon
local enabled = CreateClientConVar("mrp_mains_tfa_fix", "1", false, false,
    "Poids natifs des mains Marnal avec le squelette des armes TFA.")

local frMale = {L = 0.5000010395, R = 0.5000002431}
local frFemale = {L = 0.5000016224, R = 0.5000004260}
local ru = {L = 0.5000008740, R = 0.5000001574}
local gignModel = "models/slayxi/sunset/gendarmerie/gign/gend_gign_male_sunset_02.mdl"
local gignFit = {L = 0.5000003204, R = 0.4999972497}

-- Mains choisies par le serveur -> fraction de l'os Ulna mesurée sur le modèle natif.
local profiles = {
    ["models/marnal/tenue_trfr/infanterie/fr_camos.mdl"] = frMale,
    ["models/marnal/tenue_trfr/hands/fr_alpin.mdl"] = frMale,
    ["models/marnal/tenue_trfr/infanterie/c_arms_female_1.mdl"] = frFemale,
    ["models/marnal/tenue_trfr/infanterie/c_arms_female_noire.mdl"] = frFemale,
    ["models/marnal/tenue_trfr/fr_alpin/c_arms_female_1.mdl"] = frFemale,
    ["models/marnal/tenue_trfr/fr_alpin/c_arms_female_noire.mdl"] = frFemale,
    ["models/weapons/c_arms_combine.mdl"] = {L = 0.5000010433, R = 0.5000000761},
}
for _, face in ipairs({"white_01", "white_02", "african", "asian", "greek", "persian"}) do
    profiles["models/marnal/gign/hands/gign_" .. face .. ".mdl"] = gignFit
end

-- Variantes TFA, prises seulement quand une arme TFA est en main, puis rendues.
local replacements = {
    ["models/marnal/tenue_trfr/fr_alpin/c_arms_female_1.mdl"] = "models/marnal/tenue_trfr/fr_tom_hands/alpin_female.mdl",
    ["models/marnal/tenue_trfr/fr_alpin/c_arms_female_noire.mdl"] = "models/marnal/tenue_trfr/fr_tom_hands/alpin_noire.mdl",
    ["models/marnal/tenue_trfr/infanterie/c_arms_female_1.mdl"] = "models/marnal/tenue_trfr/fr_tom_hands/female_camos.mdl",
    ["models/marnal/tenue_trfr/infanterie/c_arms_female_noire.mdl"] = "models/marnal/tenue_trfr/fr_tom_hands/female_noire.mdl",
}
for _, camo in ipairs({"foret", "sable", "neige"}) do
    for _, suffix in ipairs({"male", "noire"}) do
        profiles["models/marnal/tenue_ru/hands/ru_" .. camo .. "_" .. suffix .. ".mdl"] = ru
    end
    for _, suffix in ipairs({"female", "male", "noire"}) do
        local native = "models/marnal/tenue_ru/ru/" .. camo .. "_arms_" .. suffix .. ".mdl"
        profiles[native] = ru
        replacements[native] = "models/marnal/tenue_ru/ru_tfa_hands/" .. camo .. "_arms_" .. suffix .. ".mdl"
    end
end
local originals = {}
for native, tfa in pairs(replacements) do originals[tfa] = native end

local proxies = {
    ["models/weapons/tfa_ins2/c_ins2_pmhands.mdl"] = true,
    ["models/marnal/armes/weapons/tfa_ins2/c_ins2_pmhands.mdl"] = true,
}

local function lowerModel(ent)
    return IsValid(ent) and string.lower(ent:GetModel() or "") or ""
end

-- Mains natives attendues : celles que le serveur a posées (avant un éventuel remplacement TFA).
local function nativeHands(hands, ply)
    local model = lowerModel(ply)
    if not string.StartWith(model, "models/marnal/") and model ~= gignModel then return end
    local actual = lowerModel(hands)
    local native = originals[actual] or actual
    if profiles[native] then return native end
end

local function validContext(hands, ply, weapon)
    if not enabled:GetBool() or not IsValid(hands) or not IsValid(ply) or not IsValid(weapon) then return false end
    local vm = ply:GetViewModel()
    if not IsValid(vm) then return false end
    -- TFA, et tout modèle de vue sans os Wrist (radio AN/PRC-163 « aradio », objets du gamemode) :
    -- sans ce correctif, Wrist et Ulna restent en pose de repos et ouvrent un trou dans la manche.
    if not weapon.IsTFAWeapon and not weapon.MarnalRadioWeapon
        and vm:LookupBone("ValveBiped.Bip01_R_Wrist") ~= nil then return false end
    local valve = vm:LookupBone("ValveBiped.Bip01_R_Hand") ~= nil
        and vm:LookupBone("ValveBiped.Bip01_L_Hand") ~= nil
        and vm:LookupBone("ValveBiped.Bip01_R_Forearm") ~= nil
        and vm:LookupBone("ValveBiped.Bip01_L_Forearm") ~= nil
    local ins2 = vm:LookupBone("R ForeTwist") ~= nil
        and vm:LookupBone("L ForeTwist") ~= nil
        and vm:LookupBone("ValveBiped.Bip01_R_Hand") == nil
    if not valve and not ins2 then return false end
    return nativeHands(hands, ply) ~= nil
end

local function finiteVector(v)
    return v.x == v.x and v.y == v.y and v.z == v.z
        and math.abs(v.x) < 1e9 and math.abs(v.y) < 1e9 and math.abs(v.z) < 1e9
end

local function replaceModel(hands, model)
    local skin, body = hands:GetSkin(), {}
    for id = 0, hands:GetNumBodyGroups() - 1 do body[id] = hands:GetBodygroup(id) end
    hands:SetModel(model)
    hands:SetSkin(skin)
    for id, value in pairs(body) do
        if id < hands:GetNumBodyGroups() then hands:SetBodygroup(id, value) end
    end
end

local function detach(hands)
    local state = addon.tracked[hands]
    if not state then return end
    if IsValid(hands) then
        if state.callback then hands:RemoveCallback("BuildBonePositions", state.callback) end
        if state.original ~= state.model and lowerModel(hands) == state.model then
            replaceModel(hands, state.original)
        end
        -- Matrices natives reconstruites à la sortie de ce correctif ciblé.
        hands:InvalidateBoneCache()
    end
    addon.tracked[hands] = nil
end

local function attach(hands, ply, weapon)
    if not validContext(hands, ply, weapon) then detach(hands) return end
    local original = nativeHands(hands, ply)
    local model = replacements[original] or original
    local state = addon.tracked[hands]
    if state and state.model == model and state.ply == ply and lowerModel(hands) == model then
        if state.callback then return end
        -- Les os d'un nouveau modèle ne sont pas toujours prêts au premier rendu : nouvel essai sur le même modèle.
        state.sides = {}
    else
        detach(hands)
        if lowerModel(hands) ~= model then replaceModel(hands, model) end
        state = { model = model, original = original, ply = ply, sides = {} }
        addon.tracked[hands] = state
        hands:InvalidateBoneCache()
    end
    -- Hors de BuildBonePositions : remplir le cache d'os avant la recherche.
    hands:SetupBones()
    for _, side in ipairs({"L", "R"}) do
        local prefix = "ValveBiped.Bip01_" .. side .. "_"
        local ids = {}
        for _, part in ipairs({"Forearm", "Hand", "Wrist", "Ulna"}) do
            local id = hands:LookupBone(prefix .. part)
            if id == nil or hands:GetBoneName(id) == "__INVALIDBONE__" then return end
            ids[part] = id
        end
        ids.fraction = profiles[original][side]
        state.sides[#state.sides + 1] = ids
    end
    state.callback = hands:AddCallback("BuildBonePositions", function(ent)
        -- Matrices déjà calculées (rotation procédurale et bonemerge du proxy). Jamais de SetupBones ici.
        local player = state.ply
        if not IsValid(player) or not validContext(ent, player, player:GetActiveWeapon()) then return end
        if lowerModel(ent) ~= state.model then return end
        local parent = ent:GetParent()
        local vm = player:GetViewModel()
        if not IsValid(vm) then return end
        local direct = parent == vm
            and vm:LookupBone("ValveBiped.Bip01_R_Hand") ~= nil
            and vm:LookupBone("ValveBiped.Bip01_L_Hand") ~= nil
        local adapted = proxies[lowerModel(parent)] and parent:GetParent() == vm
        if not direct and not adapted then return end
        for _, ids in ipairs(state.sides) do
            local forearm = ent:GetBoneMatrix(ids.Forearm)
            local hand = ent:GetBoneMatrix(ids.Hand)
            local wrist = ent:GetBoneMatrix(ids.Wrist)
            local ulna = ent:GetBoneMatrix(ids.Ulna)
            if forearm and hand and wrist and ulna then
                local a, b = forearm:GetTranslation(), hand:GetTranslation()
                if finiteVector(a) and finiteVector(b) and a:DistToSqr(b) > 0.0001 then
                    -- Wrist au poignet, Ulna à sa fraction mesurée ; rotations et échelles inchangées.
                    wrist:SetTranslation(b)
                    ulna:SetTranslation(LerpVector(ids.fraction, a, b))
                    ent:SetBoneMatrix(ids.Wrist, wrist)
                    ent:SetBoneMatrix(ids.Ulna, ulna)
                end
            end
        end
    end)
    if not state.callback then return end
    addon.tracked[hands] = state
    hands:InvalidateBoneCache()
end

-- Gants et manches GIGN suivent la tenue (cinq variantes de gants inversées dans les mains).
local function syncGignAppearance(hands, ply)
    if not IsValid(hands) or not IsValid(ply) then return end
    if not lowerModel(hands):find("/gign/hands/gign_", 1, true) then return end
    local gloves = ply:FindBodygroupByName("Hands")
    local sleeves = ply:FindBodygroupByName("Upperbody 1")
    local hg = hands:FindBodygroupByName("Hands")
    local hs = hands:FindBodygroupByName("Upperbody 1")
    if gloves >= 0 and hg >= 0 then hands:SetBodygroup(hg, 4 - math.Clamp(ply:GetBodygroup(gloves), 0, 4)) end
    if sleeves >= 0 and hs >= 0 then hands:SetBodygroup(hs, math.Clamp(ply:GetBodygroup(sleeves), 0, 1)) end
end

hook.Add("PreDrawPlayerHands", KEY, function(hands, vm, ply, weapon)
    attach(hands, ply, weapon)
    syncGignAppearance(hands, ply)
    -- Ne rien renvoyer : le hook parent de TFA et le rendu normal continuent.
end)

hook.Add("Think", KEY, function()
    local ply = LocalPlayer()
    local current = IsValid(ply) and ply:GetHands() or nil
    local weapon = IsValid(ply) and ply:GetActiveWeapon() or nil
    for hands, state in pairs(addon.tracked) do
        if hands ~= current or lowerModel(hands) ~= state.model
            or not validContext(hands, ply, weapon) then detach(hands) end
    end
end)

function addon.Shutdown()
    for hands in pairs(addon.tracked) do detach(hands) end
    hook.Remove("PreDrawPlayerHands", KEY)
    hook.Remove("Think", KEY)
    hook.Remove("ShutDown", KEY)
end
hook.Add("ShutDown", KEY, addon.Shutdown)


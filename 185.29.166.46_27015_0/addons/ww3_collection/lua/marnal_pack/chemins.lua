-- oink.industries
-- lua source: addons/ww3_collection/lua/marnal_pack/chemins.lua
if MarnalPackChemins then return MarnalPackChemins end
local M = {}
MarnalPackChemins = M
local models, materials, files = {}, {}, {}
-- Callers may resolve the same path every frame; string.Replace/lower allocate on
-- each call. The maps are filled once below and never change: memoise per map.
local caches = {[models] = {}, [materials] = {}, [files] = {}}
local function resolve(t, path)
    if type(path) ~= "string" then return path end
    local cache = caches[t]
    local hit = cache[path]
    if hit == nil then
        hit = t[string.lower(string.Replace(path, "\\", "/"))] or path
        cache[path] = hit
    end
    return hit
end
function M.Model(path) return resolve(models,path) end
function M.Material(path) return resolve(materials,path) end
function M.File(path)
    if type(path) ~= "string" then return path end
    local model = resolve(models,path)
    if model ~= path then return model end
    return resolve(files,path)
end
function M.Profile(value)
    if type(value) == "string" then
        local model = M.Model(value)
        if model ~= value then return model end
        return M.Material(value)
    end
    if type(value) == "table" then
        local moved = {}
        for k,v in pairs(value) do
            local key = type(k) == "string" and M.Profile(k) or k
            local item = M.Profile(v)
            if key ~= k then moved[#moved+1] = {k,key,item} else value[k] = item end
        end
        for _,entry in ipairs(moved) do
            value[entry[1]] = nil
            if value[entry[2]] == nil then value[entry[2]] = entry[3] end
        end
    end
    return value
end
if SERVER then AddCSLuaFile("marnal_pack/models_001.lua") end
include("marnal_pack/models_001.lua")(models)
if SERVER then AddCSLuaFile("marnal_pack/models_002.lua") end
include("marnal_pack/models_002.lua")(models)
if SERVER then AddCSLuaFile("marnal_pack/models_003.lua") end
include("marnal_pack/models_003.lua")(models)
if SERVER then AddCSLuaFile("marnal_pack/models_004.lua") end
include("marnal_pack/models_004.lua")(models)
if SERVER then AddCSLuaFile("marnal_pack/models_005.lua") end
include("marnal_pack/models_005.lua")(models)
if SERVER then AddCSLuaFile("marnal_pack/models_006.lua") end
include("marnal_pack/models_006.lua")(models)
if SERVER then AddCSLuaFile("marnal_pack/models_007.lua") end
include("marnal_pack/models_007.lua")(models)
if SERVER then AddCSLuaFile("marnal_pack/models_008.lua") end
include("marnal_pack/models_008.lua")(models)
if SERVER then AddCSLuaFile("marnal_pack/models_009.lua") end
include("marnal_pack/models_009.lua")(models)
if SERVER then AddCSLuaFile("marnal_pack/materials_001.lua") end
include("marnal_pack/materials_001.lua")(materials)
if SERVER then AddCSLuaFile("marnal_pack/materials_002.lua") end
include("marnal_pack/materials_002.lua")(materials)
if SERVER then AddCSLuaFile("marnal_pack/materials_003.lua") end
include("marnal_pack/materials_003.lua")(materials)
if SERVER then AddCSLuaFile("marnal_pack/materials_004.lua") end
include("marnal_pack/materials_004.lua")(materials)
if SERVER then AddCSLuaFile("marnal_pack/materials_005.lua") end
include("marnal_pack/materials_005.lua")(materials)
if SERVER then AddCSLuaFile("marnal_pack/materials_006.lua") end
include("marnal_pack/materials_006.lua")(materials)
if SERVER then AddCSLuaFile("marnal_pack/materials_007.lua") end
include("marnal_pack/materials_007.lua")(materials)
if SERVER then AddCSLuaFile("marnal_pack/materials_008.lua") end
include("marnal_pack/materials_008.lua")(materials)
if SERVER then AddCSLuaFile("marnal_pack/materials_009.lua") end
include("marnal_pack/materials_009.lua")(materials)
if SERVER then AddCSLuaFile("marnal_pack/materials_010.lua") end
include("marnal_pack/materials_010.lua")(materials)
if SERVER then AddCSLuaFile("marnal_pack/materials_011.lua") end
include("marnal_pack/materials_011.lua")(materials)
if SERVER then AddCSLuaFile("marnal_pack/materials_012.lua") end
include("marnal_pack/materials_012.lua")(materials)
if SERVER then AddCSLuaFile("marnal_pack/materials_013.lua") end
include("marnal_pack/materials_013.lua")(materials)
if SERVER then AddCSLuaFile("marnal_pack/materials_014.lua") end
include("marnal_pack/materials_014.lua")(materials)
if SERVER then AddCSLuaFile("marnal_pack/materials_015.lua") end
include("marnal_pack/materials_015.lua")(materials)
if SERVER then AddCSLuaFile("marnal_pack/materials_016.lua") end
include("marnal_pack/materials_016.lua")(materials)
if SERVER then AddCSLuaFile("marnal_pack/materials_017.lua") end
include("marnal_pack/materials_017.lua")(materials)
if SERVER then AddCSLuaFile("marnal_pack/materials_018.lua") end
include("marnal_pack/materials_018.lua")(materials)
if SERVER then AddCSLuaFile("marnal_pack/materials_019.lua") end
include("marnal_pack/materials_019.lua")(materials)
if SERVER then AddCSLuaFile("marnal_pack/materials_020.lua") end
include("marnal_pack/materials_020.lua")(materials)
if SERVER then AddCSLuaFile("marnal_pack/materials_021.lua") end
include("marnal_pack/materials_021.lua")(materials)
if SERVER then AddCSLuaFile("marnal_pack/materials_022.lua") end
include("marnal_pack/materials_022.lua")(materials)
if SERVER then AddCSLuaFile("marnal_pack/materials_023.lua") end
include("marnal_pack/materials_023.lua")(materials)
if SERVER then AddCSLuaFile("marnal_pack/materials_024.lua") end
include("marnal_pack/materials_024.lua")(materials)
if SERVER then AddCSLuaFile("marnal_pack/materials_025.lua") end
include("marnal_pack/materials_025.lua")(materials)
if SERVER then AddCSLuaFile("marnal_pack/materials_026.lua") end
include("marnal_pack/materials_026.lua")(materials)
if SERVER then AddCSLuaFile("marnal_pack/materials_027.lua") end
include("marnal_pack/materials_027.lua")(materials)
if SERVER then AddCSLuaFile("marnal_pack/materials_028.lua") end
include("marnal_pack/materials_028.lua")(materials)
if SERVER then AddCSLuaFile("marnal_pack/materials_029.lua") end
include("marnal_pack/materials_029.lua")(materials)
if SERVER then AddCSLuaFile("marnal_pack/materials_030.lua") end
include("marnal_pack/materials_030.lua")(materials)
if SERVER then AddCSLuaFile("marnal_pack/materials_031.lua") end
include("marnal_pack/materials_031.lua")(materials)
if SERVER then AddCSLuaFile("marnal_pack/materials_032.lua") end
include("marnal_pack/materials_032.lua")(materials)
if SERVER then AddCSLuaFile("marnal_pack/materials_033.lua") end
include("marnal_pack/materials_033.lua")(materials)
if SERVER then AddCSLuaFile("marnal_pack/materials_034.lua") end
include("marnal_pack/materials_034.lua")(materials)
if SERVER then AddCSLuaFile("marnal_pack/materials_035.lua") end
include("marnal_pack/materials_035.lua")(materials)
if SERVER then AddCSLuaFile("marnal_pack/materials_036.lua") end
include("marnal_pack/materials_036.lua")(materials)
if SERVER then AddCSLuaFile("marnal_pack/materials_037.lua") end
include("marnal_pack/materials_037.lua")(materials)
if SERVER then AddCSLuaFile("marnal_pack/materials_038.lua") end
include("marnal_pack/materials_038.lua")(materials)
if SERVER then AddCSLuaFile("marnal_pack/materials_039.lua") end
include("marnal_pack/materials_039.lua")(materials)
if SERVER then AddCSLuaFile("marnal_pack/materials_040.lua") end
include("marnal_pack/materials_040.lua")(materials)
if SERVER then AddCSLuaFile("marnal_pack/materials_041.lua") end
include("marnal_pack/materials_041.lua")(materials)
if SERVER then AddCSLuaFile("marnal_pack/materials_042.lua") end
include("marnal_pack/materials_042.lua")(materials)
if SERVER then AddCSLuaFile("marnal_pack/materials_043.lua") end
include("marnal_pack/materials_043.lua")(materials)
if SERVER then AddCSLuaFile("marnal_pack/materials_044.lua") end
include("marnal_pack/materials_044.lua")(materials)
if SERVER then AddCSLuaFile("marnal_pack/materials_045.lua") end
include("marnal_pack/materials_045.lua")(materials)
if SERVER then AddCSLuaFile("marnal_pack/materials_046.lua") end
include("marnal_pack/materials_046.lua")(materials)
if SERVER then AddCSLuaFile("marnal_pack/materials_047.lua") end
include("marnal_pack/materials_047.lua")(materials)
if SERVER then AddCSLuaFile("marnal_pack/materials_048.lua") end
include("marnal_pack/materials_048.lua")(materials)
if SERVER then AddCSLuaFile("marnal_pack/materials_049.lua") end
include("marnal_pack/materials_049.lua")(materials)
if SERVER then AddCSLuaFile("marnal_pack/materials_050.lua") end
include("marnal_pack/materials_050.lua")(materials)
if SERVER then AddCSLuaFile("marnal_pack/materials_051.lua") end
include("marnal_pack/materials_051.lua")(materials)
if SERVER then AddCSLuaFile("marnal_pack/materials_052.lua") end
include("marnal_pack/materials_052.lua")(materials)
if SERVER then AddCSLuaFile("marnal_pack/materials_053.lua") end
include("marnal_pack/materials_053.lua")(materials)
if SERVER then AddCSLuaFile("marnal_pack/materials_054.lua") end
include("marnal_pack/materials_054.lua")(materials)
if SERVER then AddCSLuaFile("marnal_pack/files_001.lua") end
include("marnal_pack/files_001.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_002.lua") end
include("marnal_pack/files_002.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_003.lua") end
include("marnal_pack/files_003.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_004.lua") end
include("marnal_pack/files_004.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_005.lua") end
include("marnal_pack/files_005.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_006.lua") end
include("marnal_pack/files_006.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_007.lua") end
include("marnal_pack/files_007.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_008.lua") end
include("marnal_pack/files_008.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_009.lua") end
include("marnal_pack/files_009.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_010.lua") end
include("marnal_pack/files_010.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_011.lua") end
include("marnal_pack/files_011.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_012.lua") end
include("marnal_pack/files_012.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_013.lua") end
include("marnal_pack/files_013.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_014.lua") end
include("marnal_pack/files_014.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_015.lua") end
include("marnal_pack/files_015.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_016.lua") end
include("marnal_pack/files_016.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_017.lua") end
include("marnal_pack/files_017.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_018.lua") end
include("marnal_pack/files_018.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_019.lua") end
include("marnal_pack/files_019.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_020.lua") end
include("marnal_pack/files_020.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_021.lua") end
include("marnal_pack/files_021.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_022.lua") end
include("marnal_pack/files_022.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_023.lua") end
include("marnal_pack/files_023.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_024.lua") end
include("marnal_pack/files_024.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_025.lua") end
include("marnal_pack/files_025.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_026.lua") end
include("marnal_pack/files_026.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_027.lua") end
include("marnal_pack/files_027.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_028.lua") end
include("marnal_pack/files_028.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_029.lua") end
include("marnal_pack/files_029.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_030.lua") end
include("marnal_pack/files_030.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_031.lua") end
include("marnal_pack/files_031.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_032.lua") end
include("marnal_pack/files_032.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_033.lua") end
include("marnal_pack/files_033.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_034.lua") end
include("marnal_pack/files_034.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_035.lua") end
include("marnal_pack/files_035.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_036.lua") end
include("marnal_pack/files_036.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_037.lua") end
include("marnal_pack/files_037.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_038.lua") end
include("marnal_pack/files_038.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_039.lua") end
include("marnal_pack/files_039.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_040.lua") end
include("marnal_pack/files_040.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_041.lua") end
include("marnal_pack/files_041.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_042.lua") end
include("marnal_pack/files_042.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_043.lua") end
include("marnal_pack/files_043.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_044.lua") end
include("marnal_pack/files_044.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_045.lua") end
include("marnal_pack/files_045.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_046.lua") end
include("marnal_pack/files_046.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_047.lua") end
include("marnal_pack/files_047.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_048.lua") end
include("marnal_pack/files_048.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_049.lua") end
include("marnal_pack/files_049.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_050.lua") end
include("marnal_pack/files_050.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_051.lua") end
include("marnal_pack/files_051.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_052.lua") end
include("marnal_pack/files_052.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_053.lua") end
include("marnal_pack/files_053.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_054.lua") end
include("marnal_pack/files_054.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_055.lua") end
include("marnal_pack/files_055.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_056.lua") end
include("marnal_pack/files_056.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_057.lua") end
include("marnal_pack/files_057.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_058.lua") end
include("marnal_pack/files_058.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_059.lua") end
include("marnal_pack/files_059.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_060.lua") end
include("marnal_pack/files_060.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_061.lua") end
include("marnal_pack/files_061.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_062.lua") end
include("marnal_pack/files_062.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_063.lua") end
include("marnal_pack/files_063.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_064.lua") end
include("marnal_pack/files_064.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_065.lua") end
include("marnal_pack/files_065.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_066.lua") end
include("marnal_pack/files_066.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_067.lua") end
include("marnal_pack/files_067.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_068.lua") end
include("marnal_pack/files_068.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_069.lua") end
include("marnal_pack/files_069.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_070.lua") end
include("marnal_pack/files_070.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_071.lua") end
include("marnal_pack/files_071.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_072.lua") end
include("marnal_pack/files_072.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_073.lua") end
include("marnal_pack/files_073.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_074.lua") end
include("marnal_pack/files_074.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_075.lua") end
include("marnal_pack/files_075.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_076.lua") end
include("marnal_pack/files_076.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_077.lua") end
include("marnal_pack/files_077.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_078.lua") end
include("marnal_pack/files_078.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_079.lua") end
include("marnal_pack/files_079.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_080.lua") end
include("marnal_pack/files_080.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_081.lua") end
include("marnal_pack/files_081.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_082.lua") end
include("marnal_pack/files_082.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_083.lua") end
include("marnal_pack/files_083.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_084.lua") end
include("marnal_pack/files_084.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_085.lua") end
include("marnal_pack/files_085.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_086.lua") end
include("marnal_pack/files_086.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_087.lua") end
include("marnal_pack/files_087.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_088.lua") end
include("marnal_pack/files_088.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_089.lua") end
include("marnal_pack/files_089.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_090.lua") end
include("marnal_pack/files_090.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_091.lua") end
include("marnal_pack/files_091.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_092.lua") end
include("marnal_pack/files_092.lua")(files)
if SERVER then AddCSLuaFile("marnal_pack/files_093.lua") end
include("marnal_pack/files_093.lua")(files)
return M


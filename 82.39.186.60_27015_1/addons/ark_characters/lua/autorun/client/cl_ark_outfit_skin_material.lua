-- oink.industries
-- lua source: addons/ark_characters/lua/autorun/client/cl_ark_outfit_skin_material.lua
-- GetMaterials renvoie la table des textures, pas les matériaux du skin équipé.
-- Lire la famille du MDL évite que la coloration de peau rétablisse le skin 0.
local cache = {}

local function readModel(path)
    local handle = file.Open(path, "rb", "GAME")
    if not handle then return nil end
    local ok, result = pcall(function()
        local size = handle:Size()
        local function range(offset, length)
            return offset >= 0 and length >= 0 and offset + length <= size
        end
        local function integer(offset)
            if not range(offset, 4) then error("En-tête MDL incomplet") end
            handle:Seek(offset)
            return handle:ReadLong()
        end
        local function text(offset)
            if not range(offset, 1) then error("Chaîne MDL invalide") end
            handle:Seek(offset)
            local chars = {}
            for _ = 1, math.min(260, size - offset) do
                local char = handle:Read(1)
                if char == "\0" then return table.concat(chars) end
                chars[#chars + 1] = char
            end
            error("Chaîne MDL non terminée")
        end
        if size < 232 or handle:Read(4) ~= "IDST" then return nil end
        local textures, textureOffset = integer(204), integer(208)
        local directories, directoryOffset = integer(212), integer(216)
        local refs, families, skinOffset = integer(220), integer(224), integer(228)
        if textures < 1 or textures > 2048 or directories < 0 or directories > 64
            or refs < 1 or refs > 2048 or families < 1 or families > 4096
            or refs * families > 1048576
            or not range(textureOffset, textures * 64)
            or not range(directoryOffset, directories * 4)
            or not range(skinOffset, refs * families * 2) then return nil end
        local names, paths, rows = {}, {}, {}
        for index = 0, textures - 1 do
            local offset = textureOffset + index * 64
            names[index] = text(offset + integer(offset))
        end
        for index = 0, directories - 1 do
            paths[#paths + 1] = text(integer(directoryOffset + index * 4)):gsub("\\", "/")
        end
        if #paths == 0 then paths[1] = "" end
        handle:Seek(skinOffset)
        for family = 0, families - 1 do
            local row = {}
            for slot = 0, refs - 1 do
                local index = handle:ReadShort()
                if index < 0 or index >= textures then return nil end
                row[slot] = names[index]
            end
            rows[family] = row
        end
        return {paths = paths, rows = rows}
    end)
    handle:Close()
    return ok and result or nil
end

-- file.Exists sur "GAME" parcourt tous les contenus montes : jusqu'a 2 ms par appel (banc du 22/11/2026), et ce
-- chemin tourne pendant le dessin d'un joueur (ARK_ForceSkinColor). Le contenu ne change pas en cours de partie : la
-- reponse est retenue ; un « non » est redemande apres 30 s, au cas ou un contenu finirait de se monter.
local existe = {}
local function VmtExiste(path)
    local r = existe[path]
    if r == true then return true end
    if r and CurTime() < r then return false end
    local ok = file.Exists("materials/" .. path .. ".vmt", "GAME")
    existe[path] = ok or (CurTime() + 30)
    return ok
end

function ARK_GetOutfitSkinMaterial(model, skin, slot)
    if not isstring(model) or not isnumber(skin) or not isnumber(slot)
        or skin < 0 or slot < 0 or skin % 1 ~= 0 or slot % 1 ~= 0 then return nil end
    model = model:gsub("\\", "/"):lower()
    local data = cache[model]
    if not data then
        data = readModel(model)
        if not data then return nil end
        cache[model] = data
    end
    local row = data.rows[skin]
    local name = row and row[slot]
    if not name then return nil end
    for _, directory in ipairs(data.paths) do
        local path = directory .. (directory ~= "" and directory:sub(-1) ~= "/" and "/" or "") .. name
        if VmtExiste(path) then return path end
    end
end


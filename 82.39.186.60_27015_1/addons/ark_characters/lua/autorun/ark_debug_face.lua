-- oink.industries
-- lua source: addons/ark_characters/lua/autorun/ark_debug_face.lua
-- Diagnostic local : les materiaux composes existent sur le client qui les voit.
if SERVER then
    AddCSLuaFile()
    return
end

local function TextureInfo(tex)
    if not tex then return "absente" end
    local name = tex:GetName()
    local fallback = name:lower() == "error" or name:lower() == "__error"
    return string.format("%s | erreurAPI=%s | textureErreur=%s | %dx%d", name,
        tostring(tex:IsError()), tostring(fallback), tex:Width(), tex:Height())
end

local function InspectMaterial(output, label, path, material)
    -- Le ! est le prefixe de SetSubMaterial, pas celui de Material().
    -- gsub renvoie aussi un nombre de remplacements : ne pas le transmettre
    -- comme second argument (parametres PNG) a Material.
    local materialPath = string.gsub(path, "^!", "")
    local mat = material or Material(materialPath)
    output(label .. " : " .. path)
    output("  shader=" .. tostring(mat:GetShader()) .. " | erreur=" .. tostring(mat:IsError()))
    local values = mat:GetKeyValues() or {}
    for _, key in ipairs({"$color", "$color2", "$phong", "$blendtintbybasealpha", "$basetexturetransform"}) do
        if values[key] ~= nil then
            local value = tostring(values[key]):gsub("[\r\n\t]+", " ")
            output("  " .. key .. "=" .. value)
        end
    end
    for _, key in ipairs({"$basetexture", "$bumpmap", "$lightwarptexture", "$phongexponenttexture"}) do
        -- Ne pas demander au moteur une texture pour un parametre absent :
        -- il peut retourner la texture 'error' meme si le shader ne l'utilise pas.
        output("  " .. key .. " : " .. (values[key] ~= nil
            and TextureInfo(mat:GetTexture(key)) or "non defini"))
    end
end

concommand.Add("ark_debug_face", function()
    local admin = LocalPlayer()
    if not IsValid(admin) or not admin:IsSuperAdmin() then
        print("[ARK Visage] Commande reservee aux superadmins.")
        return
    end
    local target = admin:GetEyeTrace().Entity
    -- Une entite cosmetique peut intercepter la visee : remonter au porteur.
    for _ = 1, 8 do
        if not IsValid(target) or target:IsPlayer() then break end
        target = target:GetParent()
    end
    if not IsValid(target) or not target:IsPlayer() then
        print("[ARK Visage] Vise le joueur (son torse si necessaire), puis relance la commande.")
        return
    end
    -- Rapport local, sans modifier les materiaux ni les marques.
    local lines = {}
    local function output(line)
        lines[#lines + 1] = line
        print(line)
    end
    output("========== ARK VISAGE : " .. target:Nick() .. " ==========")
    output("SteamID64=" .. target:SteamID64() .. " | ent=" .. target:EntIndex()
        .. " | date=" .. os.date("%Y-%m-%d %H:%M:%S"))
    local head = target.ARKHead
    if not IsValid(head) then
        output("Aucune ARKHead valide sur ce client.")
        return
    end
    output("Tete=" .. tostring(head:GetModel()) .. " | skin=" .. head:GetSkin())
    output("Corps=" .. tostring(target:GetModel()))
    output("Override global tete=" .. head:GetMaterial())
    for _, key in ipairs({"_ArkSkinMatName", "_ArkSkinModel", "_ArkFaceRetry",
        "_ArkHeadSkinRetry", "_ArkMqSlot", "_ArkMqFen", "_ArkMqSale",
        "_ArkMqAttente", "_ArkMqBase", "_ArkMqSig"}) do
        output(key .. "=" .. tostring(head[key]))
    end
    output("Texture source=" .. TextureInfo(head._ArkMqBaseTex))
    output("Texture composee=" .. TextureInfo(head._ArkMqPose))
    for _, name in ipairs({"ark_marques_finesse", "ark_marques_fenetre"}) do
        local cv = GetConVar(name)
        output(name .. "=" .. (cv and cv:GetString() or "absent"))
    end
    -- Inspecter l'objet conserve par la composition meme si GetSubMaterial est vide.
    if head._ArkSkinMat then
        InspectMaterial(output, "Materiau peau en cache", head._ArkSkinMat:GetName(), head._ArkSkinMat)
        output("Cache marques identique=" .. tostring(head._ArkMqMat == head._ArkSkinMat))
        local applied = head._ArkSkinMat:GetTexture("$basetexture")
        output("Nom texture appliquee identique a composee=" .. tostring(
            applied ~= nil and head._ArkMqPose ~= nil
            and applied:GetName():lower() == head._ArkMqPose:GetName():lower()))
    else
        output("Materiau peau en cache=absent")
    end
    if head:GetMaterial() ~= "" then InspectMaterial(output, "Materiau global", head:GetMaterial()) end
    for index, path in ipairs(head:GetMaterials() or {}) do
        local slot = index - 1
        local override = head:GetSubMaterial(slot)
        output("Slot [" .. slot .. "] original=" .. path .. " | override=" .. tostring(override))
        -- Tous les chemins restent listes ; details reserves au visage.
        if slot == 2 then
            InspectMaterial(output, "Visage original", path)
            if override and override ~= "" then
                InspectMaterial(output, "Visage applique", override)
            else
                output("ATTENTION : aucun remplacement retourne pour le visage (slot 2).")
            end
        end
    end
    for index, mark in ipairs(head._ArkMq or {}) do
        output("Marque " .. index .. "=" .. (util.TableToJSON(mark) or "illisible"))
        if ARK_MARQUES and ARK_MARQUES.Famille then
            local family = ARK_MARQUES.Famille(mark.f or 1)
            if family and family.atlas then
                InspectMaterial(output, "Atlas", family.atlas, Material(family.atlas, "noclamp smooth"))
            end
        end
    end
    output("========== FIN ARK VISAGE ==========")
    file.CreateDir("ark_debug")
    local reportPath = "ark_debug/visage_" .. target:SteamID64() .. "_" .. os.date("%Y%m%d_%H%M%S") .. ".txt"
    file.Write(reportPath, table.concat(lines, "\n") .. "\n")
    print("[ARK Visage] Rapport sauvegarde : garrysmod/data/" .. reportPath)
end, nil, "Superadmin : inspecter les materiaux du visage du joueur vise, sur ce client.")


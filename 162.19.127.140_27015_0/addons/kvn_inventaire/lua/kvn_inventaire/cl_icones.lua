-- oink.industries
-- lua source: addons/kvn_inventaire/lua/kvn_inventaire/cl_icones.lua







KvnInv = KvnInv or {}
local I = KvnInv

local FINALE = ScrH() > 1500 and 256 or 128
local TAILLE = FINALE * 2
local FOV = 24

local cache = {}
local attente = {}
local rtTravail, matTravail

local function travail()
    if not rtTravail then
        rtTravail = GetRenderTargetEx("kvn_inv_icone_travail_" .. TAILLE, TAILLE, TAILLE, RT_SIZE_LITERAL,
            MATERIAL_RT_DEPTH_SEPARATE, 12, 0, IMAGE_FORMAT_RGBA8888)
        matTravail = CreateMaterial("kvn_inv_icone_travail_mat_" .. TAILLE, "UnlitGeneric", {
            ["$basetexture"] = rtTravail:GetName(), ["$translucent"] = 1, ["$vertexalpha"] = 1, ["$vertexcolor"] = 1 })
    end
    return rtTravail, matTravail
end


local function cadrer(ent, ang)
    local mn, mx = ent:GetRenderBounds()
    local droite, haut, avant = ang:Right(), ang:Up(), ang:Forward()
    local xmin, xmax, ymin, ymax, zmin, zmax = math.huge, -math.huge, math.huge, -math.huge, math.huge, -math.huge
    for i = 0, 7 do
        local c = Vector(bit.band(i, 1) > 0 and mx.x or mn.x, bit.band(i, 2) > 0 and mx.y or mn.y, bit.band(i, 4) > 0 and mx.z or mn.z)
        local x, y, z = c:Dot(droite), c:Dot(haut), c:Dot(avant)
        xmin, xmax = math.min(xmin, x), math.max(xmax, x)
        ymin, ymax = math.min(ymin, y), math.max(ymax, y)
        zmin, zmax = math.min(zmin, z), math.max(zmax, z)
    end
    local centre = droite * ((xmin + xmax) / 2) + haut * ((ymin + ymax) / 2) + avant * ((zmin + zmax) / 2)
    local demi = math.max(xmax - xmin, ymax - ymin) / 2 * 1.12
    local dist = demi / math.tan(math.rad(FOV / 2)) + (zmax - zmin) / 2
    return centre - avant * dist, dist
end


local function angleDeVue(genre)
    if genre == "arme" then return Angle(12, 90, 0) end
    return Angle(26, 135, 0)
end

local blanc = Material("models/debug/debugwhite")



local function dessinerOpaque(ent)

    render.SetWriteDepthToDestAlpha(false)
    ent:DrawModel()
    render.OverrideColorWriteEnable(true, false)
    render.MaterialOverride(blanc)
    ent:DrawModel()
    render.MaterialOverride()
    render.OverrideColorWriteEnable(false)
    render.SetWriteDepthToDestAlpha(true)
end



local function eclairer(genre)
    render.SuppressEngineLighting(true)
    if genre == "arme" then
        render.ResetModelLighting(0.40, 0.42, 0.44)
        render.SetModelLighting(BOX_TOP, 1.10, 1.10, 1.08)
        render.SetModelLighting(BOX_RIGHT, 1.00, 1.00, 0.98)
        render.SetModelLighting(BOX_FRONT, 0.75, 0.76, 0.78)
        render.SetModelLighting(BOX_BACK, 0.50, 0.62, 0.64)
        render.SetModelLighting(BOX_LEFT, 0.38, 0.40, 0.42)
        render.SetModelLighting(BOX_BOTTOM, 0.24, 0.26, 0.27)
    else
        render.ResetModelLighting(0.40, 0.42, 0.44)
        render.SetModelLighting(BOX_TOP, 1.05, 1.05, 1.02)
        render.SetModelLighting(BOX_FRONT, 0.92, 0.92, 0.90)
        render.SetModelLighting(BOX_RIGHT, 0.70, 0.72, 0.74)
        render.SetModelLighting(BOX_BACK, 0.34, 0.52, 0.55)
        render.SetModelLighting(BOX_LEFT, 0.36, 0.38, 0.40)
        render.SetModelLighting(BOX_BOTTOM, 0.16, 0.18, 0.19)
    end
end


local function rendre(cle, modele, genre, skin)
    if not util.IsValidModel(modele) then return false end
    local ent = ClientsideModel(modele, RENDERGROUP_OPAQUE)
    if not IsValid(ent) then return false end
    ent:SetNoDraw(true)
    if skin and skin > 0 then ent:SetSkin(skin) end
    ent:SetupBones()
    local ang = angleDeVue(genre)
    local pos, dist = cadrer(ent, ang)
    local rt, mat = travail()

    render.PushRenderTarget(rt)
        render.OverrideAlphaWriteEnable(true, true)

        render.Clear(19, 53, 64, 0, true, true)
        cam.Start3D(pos, ang, FOV, 0, 0, TAILLE, TAILLE, 1, dist * 4)
            eclairer(genre)
            render.SetColorModulation(1, 1, 1)
            render.SetBlend(1)
            dessinerOpaque(ent)
            render.SuppressEngineLighting(false)
        cam.End3D()
        render.OverrideAlphaWriteEnable(false)
    render.PopRenderTarget()
    ent:Remove()



    local fin = GetRenderTargetEx("kvn_inv_ico_" .. FINALE .. "_" .. cle, FINALE, FINALE, RT_SIZE_LITERAL,
        MATERIAL_RT_DEPTH_NONE, 12, 0, IMAGE_FORMAT_RGBA8888)
    render.PushRenderTarget(fin)
        render.OverrideAlphaWriteEnable(true, true)
        render.Clear(19, 53, 64, 0, true, true)
        render.OverrideBlend(true, BLEND_ONE, BLEND_ZERO, BLENDFUNC_ADD, BLEND_ONE, BLEND_ZERO, BLENDFUNC_ADD)
        cam.Start2D()
            surface.SetMaterial(mat)
            surface.SetDrawColor(255, 255, 255)
            surface.DrawTexturedRect(0, 0, FINALE, FINALE)
        cam.End2D()
        render.OverrideBlend(false)
        render.OverrideAlphaWriteEnable(false)
    render.PopRenderTarget()
    return CreateMaterial("kvn_inv_ico_mat_" .. FINALE .. "_" .. cle, "UnlitGeneric", {
        ["$basetexture"] = fin:GetName(), ["$translucent"] = 1, ["$vertexalpha"] = 1, ["$vertexcolor"] = 1 })
end

local function photographier()
    local a = table.remove(attente, 1)
    if not a then
        hook.Remove("PreRender", "KvnInv_Icones")
        return
    end
    local ok, mat = pcall(rendre, a.cle, a.modele, a.genre, a.skin)
    cache[a.cle].mat = ok and mat or false
    if not ok then ErrorNoHalt("[Kaven Inventaire] icône " .. a.modele .. " : " .. tostring(mat) .. "\n") end
end


function I.Icone(modele, genre, skin)
    if not modele or modele == "" then return false end
    local cle = util.CRC(string.lower(modele) .. "|" .. tostring(skin or 0) .. "|" .. (genre == "arme" and "a" or "o"))
    local c = cache[cle]
    if c then return c.mat end
    cache[cle] = { mat = nil }
    attente[#attente + 1] = { cle = cle, modele = modele, genre = genre, skin = skin }
    hook.Add("PreRender", "KvnInv_Icones", photographier)
    return nil
end


function I.ExporterIcone(modele, genre, fichier, taille)
    local ent = ClientsideModel(modele, RENDERGROUP_OPAQUE)
    if not IsValid(ent) then return false end
    ent:SetNoDraw(true)
    ent:SetupBones()
    taille = taille or TAILLE
    local rt = GetRenderTargetEx("kvn_inv_export_" .. taille, taille, taille, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_SEPARATE, 12, 0, IMAGE_FORMAT_RGBA8888)
    local ang = angleDeVue(genre)
    local pos, dist = cadrer(ent, ang)
    local donnees
    render.PushRenderTarget(rt)
        render.OverrideAlphaWriteEnable(true, true)
        render.Clear(0, 0, 0, 0, true, true)
        cam.Start3D(pos, ang, FOV, 0, 0, taille, taille, 1, dist * 4)
            eclairer(genre)
            dessinerOpaque(ent)
            render.SuppressEngineLighting(false)
        cam.End3D()
        donnees = render.Capture({ format = "png", x = 0, y = 0, w = taille, h = taille, alpha = true })
        render.OverrideAlphaWriteEnable(false)
    render.PopRenderTarget()
    ent:Remove()
    if donnees then file.Write(fichier, donnees) end
    return donnees ~= nil
end


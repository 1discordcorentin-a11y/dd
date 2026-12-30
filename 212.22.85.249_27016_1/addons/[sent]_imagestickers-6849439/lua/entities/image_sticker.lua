-- oink.industries
-- lua source: addons/[sent]_imagestickers-6849439/lua/entities/image_sticker.lua
AddCSLuaFile()
local imagecache = {}

local classname = "image_sticker"

ENT.Type = "anim"
ENT.Base = "base_gmodentity"

ENT.Category		= "Fun + Games"
ENT.PrintName		= "Image Sticker"
ENT.Author			= "March"
ENT.Purpose			= "Projects images in 3D space, attached to a physical entity"

ENT.Editable        = false
ENT.Spawnable		= true
ENT.AdminOnly       = false

function ENT:SpawnFunction(ply, tr, classname)
	if not tr.Hit then return end

	local SpawnPos = tr.HitPos + tr.HitNormal * 16

	local ent = ents.Create(classname)
	ent:SetPos(SpawnPos)
    ent:SetAngles(Angle(0, ply:EyeAngles().y + 180, 0))
	ent:Spawn()
	ent:Activate()
	return ent
end

function ENT:InitializeProperties()
    self.__nvorder = 1
    self.__catorder = 1
    self.__nvindexes = {}
    self.__propertiesandtriggers = {}
end

function ENT:RegisterCategory(Category)
    self.__propcategories[ImageStickers.Language.GetPhrase(Category)] = self.__catorder
    self.__catorder = self.__catorder + 1
end

function ENT:AddProperty(Type, Name, Keyname, Title, Category, AdditionalKeys, Default)
    local use_phrases = true
    local order = self.__nvorder

    Keyname = Keyname == nil and string.lower(Name) or Keyname

    local networking_order = self.__nvindexes[Type]
    if networking_order == nil then
        self.__nvindexes[Type] = 0
        networking_order = 0
    end

    local tbl = {}
    tbl.PropertyType = "Property"
    tbl.KeyName = Keyname
    tbl.ValueDefault = Default
    tbl.PropName = Name
    tbl.Edit = {}
    tbl.Edit.type = Type
    tbl.Edit.order = order
    tbl.Edit.title = use_phrases and ImageStickers.Language.GetPhrase(Title) or Title
    tbl.Edit.category = use_phrases and ImageStickers.Language.GetPhrase(Category) or Category

    if AdditionalKeys ~= nil then
        for k, v in pairs(AdditionalKeys) do 
            tbl.Edit[k] = v
        end
    end

    if Type == "String" then
        tbl.Edit.type = "Generic"
        tbl.Edit.waitforenter = true
    end

    self:NetworkVar(Type, networking_order, Name, tbl)
    self.__nvorder = self.__nvorder + 1
    self.__nvindexes[Type] = self.__nvindexes[Type] + 1

    self.__propertiesandtriggers[Keyname] = tbl
end

if SERVER then 
    util.AddNetworkString("march.imagestickers.enttriggers") 
    util.AddNetworkString("march.imagestickers.shrinkwrapmesh") 
    net.Receive("march.imagestickers.enttriggers", function(len, ply)
        local ent = net.ReadEntity()
        if not IsValid(ent) then return end

        local trigger = net.ReadString()
        if ent.__propertiesandtriggers[trigger] == nil or ent.__propertiesandtriggers[trigger].PropertyType ~= "Trigger" then 
            return print("enttrigger failure: no such trigger named '" .. trigger .. "'") 
        end

        local CanEdit = hook.Run("CanEditVariable", ent, ply, trigger, "N/A", ent.__propertiesandtriggers[trigger])
        if not CanEdit then return end

        local shf, svf = ent.__propertiesandtriggers[trigger].DoShared, ent.__propertiesandtriggers[trigger].DoServerside
        if shf then shf(ent) end
        if svf then svf(ent) end
    end)

    duplicator.RegisterEntityModifier("march.imagestickers.shrinkwrap_pointfile", function(ply, ent, data)
        ImageStickers.Shrinkwrap.UpdateShrinkwrap(ent, data[1])
    end)
end

if SERVER then
    -- Clients ask for the shrinkwrap when they first see a sticker; the reply is a regular shrinkwrapmesh message
    net.Receive("march.imagestickers.ask_shrinkwrap", function(len, ply)
        local ent = net.ReadEntity()
        if not IsValid(ent) or ent:GetClass() ~= classname or ent.pointfile == nil then return end

        ImageStickers.Shrinkwrap.UpdateShrinkwrap(ent, ent.pointfile, ply)
    end)
end

net.Receive("march.imagestickers.shrinkwrapmesh", function(len, ply)
    if CLIENT then
        local ent = net.ReadEntity()
        if not IsValid(ent) then return end

        local datalen = net.ReadUInt(16)
        local pointfile = net.ReadData(datalen)
        
        local points = ImageStickers.Shrinkwrap.ReadPoints(pointfile)
        ImageStickers.Shrinkwrap.RecalculateMesh(ent, points)
    end
    
    if SERVER then
        local ent = net.ReadEntity()
        if not IsValid(ent) then return end

        local CanEdit = hook.Run("CanEditVariable", ent, ply, "swrprecalc", "N/A", ent.__propertiesandtriggers["swrprecalc"])
        if not CanEdit then return end

        local datalen = net.ReadUInt(16)
        local pointfile = net.ReadData(datalen)
        if not ImageStickers.Shrinkwrap.IsValidPointfile(pointfile) then
            return ImageStickers.Log("User " .. ply:Nick() .. " [" .. ply:SteamID() .. "] attempted to upload a malformed shrinkwrap point file")
        end

        ImageStickers.Shrinkwrap.UpdateShrinkwrap(ent, pointfile)
        duplicator.StoreEntityModifier(ent, "march.imagestickers.shrinkwrap_pointfile", {pointfile})
    end
end)

function ENT:AddTrigger(Text, Keyname, Category, DoClientside, DoServerside, DoShared)
    Text = ImageStickers.Language.GetPhrase(Text)
    Category = ImageStickers.Language.GetPhrase(Category)
    local order = self.__nvorder

    local tbl = {}
    tbl.PropertyType = "Trigger"
    tbl.KeyName = Keyname

    tbl.Edit = {}
    tbl.Edit.title = Text
    tbl.Edit.category = Category
    tbl.Edit.order = order

    tbl.DoClientside = DoClientside
    tbl.DoServerside = DoServerside
    tbl.DoShared     = DoShared

    self.__propertiesandtriggers[Keyname] = tbl

    self.__nvorder = self.__nvorder + 1
end

function ENT:SetupDataTables()
    self:InitializeProperties()

    self:AddProperty("String",  "ImageURL",        nil, "imagesticker.ui.imageurl",    "imagesticker.ui.category_imagesettings")
    self:AddProperty("Float",   "ImageAngle",      nil, "imagesticker.ui.imageangle",  "imagesticker.ui.category_imagesettings", {min=0,    max=360}, 0)
    self:AddProperty("Float",   "ImageScale",      nil, "imagesticker.ui.imagescale",  "imagesticker.ui.category_imagesettings", {min=0.01, max=32}, 1)
    self:AddProperty("Float",   "ImageScaleX",     nil, "imagesticker.ui.imagescalex", "imagesticker.ui.category_imagesettings", {min=0.01, max=32}, 1)
    self:AddProperty("Float",   "ImageScaleY",     nil, "imagesticker.ui.imagescaley", "imagesticker.ui.category_imagesettings", {min=0.01, max=32}, 1)

    self:AddProperty("Bool",    "ShouldImageGlow",      "imageglow",   "imagesticker.ui.glowinthedark",   "imagesticker.ui.category_lookandfeel")
    self:AddProperty("Bool",    "ShouldImageTestAlpha", "testalpha",   "imagesticker.ui.enablealphatest", "imagesticker.ui.category_lookandfeel")
    self:AddProperty("Bool",    "Translucency",         "translucent", "imagesticker.ui.maketranslucent", "imagesticker.ui.category_lookandfeel")
    self:AddProperty("Bool",    "Additive",             "additive",    "imagesticker.ui.additiverender",  "imagesticker.ui.category_lookandfeel")
    self:AddProperty("Bool",    "Nocull",               "nocull",      "imagesticker.ui.renderbackside",  "imagesticker.ui.category_lookandfeel")

    self:AddProperty("Bool",    "Shrinkwrap",         nil, "imagesticker.ui.enableshrinkwrap",    "imagesticker.ui.category_shrinkwrap")
    self:AddProperty("Bool",    "ShrinkwrapAccuracy", nil, "imagesticker.ui.shrinkwrapaccuracy",  "imagesticker.ui.category_shrinkwrap", nil, true)
    self:AddProperty("Int",     "ShrinkwrapXRes",     nil, "imagesticker.ui.shrinkwrap_xpoints",  "imagesticker.ui.category_shrinkwrap", {min = 2, max = 10}, 5)
    self:AddProperty("Int",     "ShrinkwrapYRes",     nil, "imagesticker.ui.shrinkwrap_ypoints",  "imagesticker.ui.category_shrinkwrap", {min = 2, max = 10}, 5)
    self:AddProperty("Float",   "ShrinkwrapOffset",   nil, "imagesticker.ui.shrinkwrap_offset",   "imagesticker.ui.category_shrinkwrap", {min = 0, max = 200}, 0.5)
    self:AddProperty("Bool",   "ShrinkwrapCullMisses",   nil, "imagesticker.ui.shrinkwrap_throwawaynonhits",   "imagesticker.ui.category_shrinkwrap", nil, true)

    self:AddTrigger("imagesticker.ui.recalculate_shrinkwrap", "swrprecalc", "imagesticker.ui.category_shrinkwrap", function(self)
        --nothing to wrap until the image has loaded
        if self.image == nil or not self.image:readytodraw() then return end

        local points = ImageStickers.Shrinkwrap.RecalculatePoints(self, self:GetShrinkwrapXRes(), self:GetShrinkwrapYRes(), self:GetShrinkwrapOffset(), self:GetShrinkwrapAccuracy() and 2 or 1, self:GetShrinkwrapCullMisses())
        local pointstring = ImageStickers.Shrinkwrap.WritePoints(points)
        ImageStickers.Shrinkwrap.UpdateShrinkwrap(self, pointstring)
    end)
    
    self:AddProperty("Bool",    "DrawShrinkwrapGizmo",       nil, "imagesticker.ui.drawshrinkwrapgizmo",    "imagesticker.ui.category_shrinkwrap", nil, true)
 end

 function ENT:Initialize()
    self:DrawShadow(false)
    self.__propcategories = {}
    self:RegisterCategory("imagesticker.ui.category_imagesettings")
    self:RegisterCategory("imagesticker.ui.category_lookandfeel")
    self:RegisterCategory("imagesticker.ui.category_shrinkwrap")

    if SERVER then
        self:SetModel("models/hunter/plates/plate05x05.mdl")
        self:PhysicsInit(SOLID_VPHYSICS)
        self:SetMoveType(MOVETYPE_VPHYSICS)
        self:SetSolid(SOLID_VPHYSICS)
        local phys = self:GetPhysicsObject()
        if phys:IsValid() then phys:Wake() end
    end
    self:NetworkVarNotify("ImageURL", self.OnImageURLChange)
    if CLIENT then
        self.LastUpdateCheck = CurTime()
        self.ShrinkwrapMesh = Mesh()
        self.Updates = {
            {
                check = function(x) return x:GetColor() end, change = function(self, ent) 
                    local c = self.value
                    
                    ent.image.material:SetVector("$color", Vector(c.r / 255, c.g / 255, c.b / 255))
                    ent.image.material:SetFloat("$alpha", c.a / 255)
                end
            },
            {   check = function(x) return x:GetAdditive() end, change = function(self, ent) 
                    ent.image.material:SetInt("$flags", ImageStickers.GetFlags(ent))
                end 
            },
            {   check = function(x) return x:GetShouldImageTestAlpha() end, change = function(self, ent) 
                    ent.image.material:SetInt("$flags", ImageStickers.GetFlags(ent))
                end 
            },
            {   check = function(x) return x:GetTranslucency() end, change = function(self, ent) 
                    ent.image.material:SetInt("$flags", ImageStickers.GetFlags(ent))
                end 
            },
            {   check = function(x) return x:GetNocull() end, change = function(self, ent) 
                    ent.image.material:SetInt("$flags", ImageStickers.GetFlags(ent))
                end 
            }
        }

        local scale = Vector(1,1,0.1)

        local mat = Matrix()
        mat:Scale(scale)
        self:EnableMatrix("RenderMultiply", mat)
        ImageStickers.Shrinkwrap.AskShrinkwrap(self)
    end

    if self:GetImageURL() ~= "" then
        self:OnImageURLChange("ImageURL", "", self:GetImageURL())
    else -- self:SetImageAngle(0) self:SetImageScale(1) self:SetImageScaleX(1) self:SetImageScaleY(1) self:SetShouldImageGlow(false)
        for k, v in pairs(self.__propertiesandtriggers) do
            if v.ValueDefault ~= nil then
                self["Set" .. v.PropName](self, v.ValueDefault)
            end
        end
    end
    
end

--Trick to make Wiremod think this is a GPU renderscreen.
--Only really made for EGP:egpMaterialFromScreen() 

function ENT:ForceGPU()
    if not self.image or self.image.errored or self.image.loading then return end
    self.GPU = {RT = self.image.material:GetTexture("$basetexture")}
end

if CLIENT then
    function ENT:Invalidate()
        if not self.image then return end

        for _, v in ipairs(self.Updates) do
            v.value = v.check(self)
            if self.image:readytodraw() then
                v:change(self)
            end
        end
    end
end

function ENT:OnImageURLChange(name, old, new)
    if CLIENT then
        self:ProcessImageURL(new)
    end

    if SERVER and old ~= new then
        ImageStickers.Logging.LogImageURLChange(self, new)
    end
end

--Normalizes the link and checks it against the local player's URL whitelist.
--Returns true and the direct URL to fetch, or false and a displayable error.
function ENT:ResolveImageURL(link)
    local ok, urlOrErr = ImageStickers.ImageURL.Normalize(link)
    if not ok then return false, urlOrErr end

    local allowed, reason = ImageStickers.URLWhitelist.Check(urlOrErr)
    if not allowed then
        local message = ImageStickers.Language.GetPhrase("imagesticker.blockedurl", "Blocked link ({HOST} - {REASON})")
        message = string.Replace(message, "{HOST}", ImageStickers.ImageURL.Host(urlOrErr))
        return false, string.Replace(message, "{REASON}", reason)
    end

    return true, urlOrErr
end

if CLIENT then
    --Reload stickers whose allowed/blocked state changed with the whitelist
    hook.Add("march.imagestickers.whitelistchanged", "march.imagestickers.reloadstickers", function()
        for _, ent in ipairs(ents.FindByClass(classname)) do
            local allowed = ent:ResolveImageURL(ent:GetImageURL())
            local showing = ent.image ~= nil and ent.image:readytodraw()
            if allowed ~= showing then
                ent:ProcessImageURL(ent:GetImageURL())
            end
        end
    end)
end

function ENT:NewImageStruct(errored, loading)
    local ret = {
        errored = errored or false,
        loading = loading,

        readytodraw = function(self)
            return self.errored == false and self.loading == false
        end,
        setError = function(self, reason)
            self.errored = true
            self.error = reason
        end
    }
    return ret
end

function ENT:CreateImage(materialData, link, cacheKey)
    self.image = self:NewImageStruct(false, true)
    self.image.link = link
    self.image.width = materialData.width
    self.image.height = materialData.height

    local mat = CreateMaterial("imageloader_" .. cacheKey .. SysTime(), "VertexLitGeneric", {
        ["$alpha"] = 1,
        ["$basetexture"] = materialData.raw:GetString("$basetexture"),
        ["$model"] = 1,
        ["$translucent"] = 1,
        ["$nocull"] = 0,
        ["$vertexalpha"] = 1,
        ["$vertexcolor"] = 1,
        ["$vertexalphatest"] = 1,
      } 
    )
    mat:SetInt("$flags", 0)

    ImageStickers.Debug(mat:GetString("$basetexture"))
    mat:Recompute()
    self.image.material = mat

    self.image.loading = false
    self:Invalidate()
    self:ForceGPU()
end

function ENT:ProcessImageURL(new)
    if SERVER then return end

    --each request gets a token, so a slow download for an old URL can't overwrite a newer image when it finishes
    local request = {}
    self.imageRequest = request
    local function isCurrent()
        return IsValid(self) and self.imageRequest == request
    end

    local function fail(reason)
        self.image = self:NewImageStruct()
        self.image:setError(reason)
    end

    self.image = self:NewImageStruct(false, true)

    local ok, link = self:ResolveImageURL(new)
    if not ok then
        fail(link)
    else
        local cacheKey = ImageStickers.ImageURL.CacheKey(link)

        if imagecache[cacheKey] == nil then
            http.Fetch(link,
                function(body, size, headers, code)
                    if not isCurrent() then return end
                    if code >= 400 then
                        return fail("Bad HTTP response [" .. code .. "]")
                    end

                    local format = ImageStickers.ImageURL.SniffFormat(body)
                    if format == "gif" then
                        return fail(ImageStickers.Language.GetPhrase("imagesticker.gifnotsuppported", "GIF files are currently not supported."))
                    elseif not ImageStickers.ImageURL.IsSupportedFormat(format) then
                        local message = ImageStickers.Language.GetPhrase("imagesticker.notanimage", "Bad image format (must be {FORMATS})")
                        return fail(string.Replace(message, "{FORMATS}", table.concat(ImageStickers.ImageURL.SupportedFormats(), ", ")))
                    end

                    file.CreateDir("temp/imagesticker/")
                    local saved_data = "temp/imagesticker/" .. cacheKey .. "." .. format
                    file.Write(saved_data, body)

                    local rawMaterial = Material("../data/" .. saved_data, "nocull")
                    local materialData = {}

                    materialData.raw = rawMaterial
                    materialData.width = rawMaterial:GetInt("$realwidth")
                    materialData.height = rawMaterial:GetInt("$realheight")
                    imagecache[cacheKey] = materialData
                    self:CreateImage(materialData, new, cacheKey)
                end,
                function(err)
                    if not isCurrent() then return end
                    fail("Bad HTTP: " .. err)
                end,
            {})
        else
            self:CreateImage(imagecache[cacheKey], new, cacheKey)
        end
    end

    self:ForceGPU()
end

function ENT:Draw(flags)
    --halos (like the physgun's grab effect) draw us through DrawModel just to get an outline shape.
    --Running the full image routine there drew the image a second time on top, which is what made held stickers glow
    if halo.RenderedEntity() == self then
        if not ImageStickers.DrawImageGeometry(self) then self:DrawModel(flags) end
        return
    end

    --local stopwatchStart = SysTime()
    --the flattened plate is only shown until there's an image to draw instead
    if not (self.image ~= nil and self.image:readytodraw()) then
        self:DrawModel(flags)
    end

    ImageStickers.RenderImageOntoSticker(self)

    --allows flashlights to work on the images
    if not self:GetShouldImageGlow() then
        render.RenderFlashlights(function() ImageStickers.DrawImageGeometry(self) end)
    end
    --print("Time taken to render entity:", (SysTime() - stopwatchStart) * 1000,"ms")
end

function ENT:GetBorderRect3D()
    return ImageStickers.GetBorderRect3D(self)
end

function ENT:Think()
    if SERVER then return end

    local now = CurTime()
    if now - (self.LastUpdateCheck or 0) < 0.1 then return end

    if self.image ~= nil and self.image:readytodraw() then
        for _, v in ipairs(self.Updates) do
            local last = v.value
            v.value = v.check(self)
            if last ~= v.value then
                v:change(self)
            end
        end
    end

    self.LastUpdateCheck = now
end

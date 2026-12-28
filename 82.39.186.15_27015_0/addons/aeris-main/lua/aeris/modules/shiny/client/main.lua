-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/shiny/client/main.lua
Aeris.Shiny.Data = Aeris.Shiny.Data or {shiny = {}, customs = {}, events = {}, choices = {}}

local SHINY_FOLDER = "shiny"

local tMaterialCache = {}
local tModelCache = {}

function Aeris.Shiny:GetShinyMaterial(sPath, sFolder)
	local sKey = sFolder .. "|" .. sPath
	local sCached = tMaterialCache[sKey]
	if sCached ~= nil then return sCached or nil end

	local sDir, sName = string.match(string.Replace(sPath, "\\", "/"), "^(.+)/([^/]+)$")
	local sShiny = sDir and not string.EndsWith(sDir, "/" .. sFolder) and sDir .. "/" .. sFolder .. "/" .. sName
	local bExists = sShiny and file.Exists("materials/" .. sShiny .. ".vmt", "GAME")

	tMaterialCache[sKey] = bExists and sShiny or false

	return bExists and sShiny or nil
end

function Aeris.Shiny:Apply(eEntity, sToken)
	local sFolder = self:GetFolder(sToken)

	if eEntity:SkinCount() > 1 then
		eEntity:SetSkin(self:GetSkinIndex(sToken))
		if sFolder == SHINY_FOLDER then sFolder = "" end
	end

	for iGroup, iValue in pairs(self:GetBodygroups(sToken)) do
		eEntity:SetBodygroup(iGroup, iValue)
	end

	local iSlot, sMaterial

	for i, sPath in ipairs(eEntity:GetMaterials()) do
		local sShiny = sFolder ~= "" and self:GetShinyMaterial(sPath, sFolder)
		eEntity:SetSubMaterial(i - 1, sShiny or "")

		if sShiny and not iSlot then
			iSlot, sMaterial = i - 1, sShiny
		end
	end

	return iSlot, sMaterial
end

function Aeris.Shiny:IsModelAvailable(sModel, sFolder)
	if not sModel then return false end

	sFolder = sFolder or SHINY_FOLDER

	local sKey = sFolder .. "|" .. sModel
	if tModelCache[sKey] ~= nil then return tModelCache[sKey] end

	local eModel = ClientsideModel(sModel, RENDERGROUP_OTHER)
	if not IsValid(eModel) then return false end

	local bAvailable = sFolder == SHINY_FOLDER and eModel:SkinCount() > 1
	for _, sPath in ipairs(eModel:GetMaterials()) do
		if self:GetShinyMaterial(sPath, sFolder) then
			bAvailable = true
			break
		end
	end
	eModel:Remove()

	tModelCache[sKey] = bAvailable

	return bAvailable
end

function Aeris.Shiny:GetVisibleSkins(sPokemonId)
	local tVisible = {}

	for _, tSkin in ipairs(self:GetSkins(self.Data, sPokemonId)) do
		local bAvailable = tSkin.id ~= "shiny" or self:IsModelAvailable(Aeris.Config.Pokemons[sPokemonId].model)
		if bAvailable then tVisible[#tVisible + 1] = tSkin end
	end

	return tVisible
end

function Aeris.Shiny:CanChoose(sPokemonId)
	if not Aeris.Config.Pokemons[sPokemonId] then return false end

	for _, tSkin in ipairs(self:GetVisibleSkins(sPokemonId)) do
		if tSkin.id ~= "normal" and (tSkin.owned or tSkin.claimable) then return true end
	end

	return false
end

local function readPairs(fnRead)
	local tValues = {}

	for _ = 1, net.ReadUInt(16) do
		local sKey = net.ReadString()
		tValues[sKey] = fnRead()
	end

	return tValues
end

net.Receive("Aeris.Shiny:SyncOwned", function()
	Aeris.Shiny.Data = {
		shiny = readPairs(net.ReadBool),
		customs = readPairs(net.ReadString),
		events = readPairs(net.ReadBool),
		choices = readPairs(net.ReadString)
	}

	if IsValid(Aeris.Shiny.vFrame) then Aeris.Shiny.vFrame.Refresh() end
end)

hook.Add("PrePlayerDraw", "Aeris.Shiny:Apply", function(ply)
	local sFolder = ply:GetNWString("AerisShinyFolder", "")
	local sApplied = ply.AerisShinyApplied or ""
	if sFolder == "" and sApplied == "" then return end

	local sModel = ply:GetModel()
	local bSameModel = sModel == ply.AerisShinyModel
	local iSlot = ply.AerisShinySlot
	local bIntact = iSlot == nil or ply:GetSubMaterial(iSlot) == ply.AerisShinyMaterial
	if ply:SkinCount() > 1 and ply:GetSkin() ~= Aeris.Shiny:GetSkinIndex(sFolder) then bIntact = false end
	if sFolder == sApplied and bSameModel and bIntact then return end

	if bSameModel == false then
		ply:SetSubMaterial()
		ply.AerisShinySlot, ply.AerisShinyMaterial = nil, nil
	end

	if sFolder ~= "" or bSameModel then
		ply.AerisShinySlot, ply.AerisShinyMaterial = Aeris.Shiny:Apply(ply, sFolder)
	end

	ply.AerisShinyApplied = sFolder
	ply.AerisShinyModel = sModel
end)


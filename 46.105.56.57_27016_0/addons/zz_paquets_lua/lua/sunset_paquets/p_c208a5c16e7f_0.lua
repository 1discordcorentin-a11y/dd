-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_c208a5c16e7f.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/gms_bkeypads/lua/","bkeypads/cl_health_display.lua",[=[
local scale_3d2d = 0.02
local barPadding = 10
function bKeypads:DrawHealth(ent, w, h)
	if ent:Health() <= 0 then return end

	surface.SetDrawColor(0, 0, 0, 200)
	surface.DrawRect(-w / 2, -h, w, h)

	ent.m_fHealthFrac = Lerp(FrameTime() * 15, ent.m_fHealthFrac or 1, math.max(math.min(ent:Health() / ent:GetMaxHealth(), 1), 0))
	local healthFrac = math.Round(ent.m_fHealthFrac, 3)

	surface.SetDrawColor((1 - healthFrac) * 255, healthFrac * 255, 0)
	surface.DrawRect((-w / 2) + barPadding, -h + barPadding, (w - (barPadding * 2)) * healthFrac, h - (barPadding * 2))

	if ent.GetMaxShield and ent:GetMaxShield() > 0 then
		ent.ShieldFrac = Lerp(FrameTime() * 15, ent.ShieldFrac or 0, math.max(math.min(ent:GetShield() / math.max(ent.m_iMaxShield, ent:GetMaxHealth()), 1), 0))
		local shieldFrac = math.Round(ent.ShieldFrac, 3)

		surface.SetDrawColor(bKeypads.COLOR.GMODBLUE)
		surface.DrawRect((-w / 2) + barPadding, -h + barPadding, (w - (barPadding * 2)) * shieldFrac, h - (barPadding * 2))
	end

	return (-50 * 2 * scale_3d2d) - 1.5
end]=])
A("addons/gms_bkeypads/lua/","bkeypads/cl_keycard_textures.lua",[=[
if IsValid(bKeypads_Keycards_TextureSkeleton) then
	bKeypads_Keycards_TextureSkeleton:Remove()
end

bKeypads.Keycards.Textures = {}

bKeypads.Keycards.Textures.KeycardImage = {}

bKeypads.Keycards.Textures.TOP    = 1
bKeypads.Keycards.Textures.BOTTOM = 2
bKeypads.Keycards.Textures.BOTH   = bit.bor(bKeypads.Keycards.Textures.TOP, bKeypads.Keycards.Textures.BOTTOM)

function bKeypads.Keycards.Textures:Apply(keycard, orientation, keycardHash)
	if not keycard.m_KeycardTextures then
		keycard.m_KeycardTextures = {}
	end
	if keycard.m_KeycardTextures[orientation] ~= keycardHash then
		keycard.m_KeycardTextures[orientation] = keycardHash

		-- FIXME https://github.com/Facepunch/garrysmod-issues/issues/3362
		if keycard:EntIndex() == -1 then
			keycard:SetSubMaterial(orientation, nil)
			keycard:SetSubMaterial(orientation, "!bKeypads_Keycard_" .. keycardHash .. "_" .. orientation)
		else
			timer.Simple(1, function() bKeypads:nextTick(function()
				if not IsValid(keycard) then return end
				keycard:SetSubMaterial(orientation, nil)
				keycard:SetSubMaterial(orientation, "!bKeypads_Keycard_" .. keycardHash .. "_" .. orientation)
			end) end)
		end
	end
end

local scale = .01
local magstripeHeight = 0.69
local keycardPad = 0.13
local _keycardPad = math.floor(keycardPad / scale)

do
	local keycardMins, keycardMaxs = Vector(-2.573145, -1.541140, -0.028437), Vector(2.573145, 1.541140, 0.028437)

	local keycardW = math.floor((keycardMaxs.x - keycardMins.x) / scale)
	local keycardH = math.floor((keycardMaxs.y - keycardMins.y - magstripeHeight) / scale)

	function bKeypads.Keycards.Textures:GetDimensions(mins, maxs)
		if mins and maxs then
			return math.floor((maxs.x - mins.x) / scale),
			       math.floor((maxs.y - mins.y - magstripeHeight) / scale)
		else
			return keycardW, keycardH
		end
	end

	bKeypads.Keycards.Textures.DimensionsDirty = true
	function bKeypads.Keycards.Textures:UpdateDimensions(mins, maxs)
		keycardW = math.floor((maxs.x - mins.x) / scale)
		keycardH = math.floor((maxs.y - mins.y - magstripeHeight) / scale)
		bKeypads.Keycards.Textures.DimensionsDirty = nil
	end
end

do
	local function BlackBackgroundPaint(self, w, h)
		surface.SetDrawColor(0, 0, 0)
		surface.DrawRect(0, 0, w, h)
	end
	local function ImageContainerPaint(self, w, h)
		surface.SetDrawColor(bKeypads.Config.Keycards.KeycardImage.BackgroundColor)
		surface.DrawRect(0, 0, w, h)
	end
	local function Identification_PerformLayout(self, w, h)
		self.Model:SetSize(w, w)
		self.ImageContainer:SetSize(w, w)
		self.ImageContainer:AlignBottom(0)
	end
	local function LevelsPaint(self, w, h)
		surface.SetTextColor(255, 255, 255)
		local levelBoxSize = (h - _keycardPad) / 2
		for i = 1, math.min(#self.m_Levels, 11) do
			local level = self.m_Levels[i]

			local x
			if self:GetParent():GetParent().Orientation == bKeypads.Keycards.Textures.TOP then
				x = ((i - 1) % 6) * (levelBoxSize + _keycardPad)
			else
				x = w - levelBoxSize - (((i - 1) % 6) * (levelBoxSize + _keycardPad))
			end

			local y = (math.floor(i / 7) * (levelBoxSize + _keycardPad)) + (#self.m_Levels < 6 and (h - levelBoxSize) or 0)

			surface.SetDrawColor(0,0,0,200)
			surface.DrawRect(x, y, levelBoxSize, levelBoxSize)

			surface.SetDrawColor((bKeypads.Keycards.Levels[level] or bKeypads.Keycards.Levels[1]).Color or bKeypads.Keycards.Levels[1].Color)
			surface.DrawOutlinedRect(x, y, levelBoxSize, levelBoxSize, 2)

			surface.SetFont(level <= 9 and "bKeypads.Keycards.3D2D.Levels.1" or "bKeypads.Keycards.3D2D.Levels.2")
			local txtW, txtH = surface.GetTextSize(tostring(level))
			surface.SetTextPos(x + ((levelBoxSize - txtW) / 2), y + ((levelBoxSize - txtH) / 2))
			surface.DrawText(level)
		end
	end
	local function Get3D2DPanel()
		if not IsValid(bKeypads_Keycards_TextureSkeleton) then
			bKeypads_Keycards_TextureSkeleton = vgui.Create("DPanel")

			local skeleton = bKeypads_Keycards_TextureSkeleton
			skeleton.Paint = nil
			skeleton:SetPaintedManually(true)
			skeleton:SetRenderInScreenshots(false)
			skeleton:DockPadding(_keycardPad, _keycardPad, _keycardPad, _keycardPad)

				skeleton.Content = vgui.Create("DPanel", skeleton)
				skeleton.Content.Paint = nil
				skeleton.Content:Dock(FILL)

					skeleton.Level = vgui.Create("DLabel", skeleton.Content)
					skeleton.Level:Dock(TOP)
					skeleton.Level:SetFont("bKeypads.Keycards.3D2D.Level")

					skeleton.Team = vgui.Create("DLabel", skeleton.Content)
					skeleton.Team:Dock(TOP)
					skeleton.Team:SetFont("bKeypads.Keycards.3D2D.Team")

					skeleton.Levels = vgui.Create("DPanel", skeleton.Content)
					skeleton.Levels:Dock(BOTTOM)
					skeleton.Levels:DockMargin(0, _keycardPad, 0, 0)
					skeleton.Levels.Paint = LevelsPaint

				skeleton.Identification = vgui.Create("DPanel", skeleton)
				skeleton.Identification.Paint = nil
				skeleton.Identification.PerformLayout = Identification_PerformLayout

					skeleton.Identification.Model = vgui.Create("SpawnIcon", skeleton.Identification)
					skeleton.Identification.Model.PaintOver = skeleton.Identification.Model.Paint
					skeleton.Identification.Model.Paint = BlackBackgroundPaint

					skeleton.Identification.ImageContainer = vgui.Create("DPanel", skeleton.Identification)
					skeleton.Identification.ImageContainer.Paint = ImageContainerPaint

					skeleton.Identification.Image = vgui.Create("DImage", skeleton.Identification.ImageContainer)
					skeleton.Identification.Image:Dock(FILL)
					skeleton.Identification.Image:SetVisible(false)

					skeleton.Identification.Avatar = vgui.Create("AvatarImage", skeleton.Identification.ImageContainer)
					skeleton.Identification.Avatar:Dock(FILL)
					skeleton.Identification.Avatar:SetVisible(false)
		end

		return bKeypads_Keycards_TextureSkeleton
	end

	-- Track each keycard's materials and enforce their $basetexture to be the correct RT
	local RT_ID_Materials = {}

	-- ID of any new RTs
	local RT_Pool_Count = 0

	-- Reserved RTs - these are being used for the next draw operation
	local RT_Pool_Reservations = {}

	-- Spare RTs
	local RT_Pool_Available = {}

	local keycardBaseTexture = CreateMaterial("bKeypads.Keycards.Textures.BaseTexture", "UnlitGeneric", {
		["$basetexture"] = "models/bkeypads/keycard_identification",
		["$surfaceprop"] = "Plastic",
		["$blendtintbybasealpha"] = 1,
		["$blendtintcoloroverbase"] = 0
	})

	local RT_Queue_FrameBudget = 3
	local RT_RotationMatrix = Matrix()
	local RT_RotationMatrixTranslate = Vector()
	RT_RotationMatrix:SetAngles(Angle(0, -90, 0))

	local RT_Queue = {}

	local RT_QUEUE_TEXTURE_ID  = 1
	local RT_QUEUE_ORIENTATION = 2
	local RT_QUEUE_KEYCARD     = 3
	local RT_QUEUE_FRAME       = 4

	local function RT_Queue_Render()
		if not bKeypads.Keycards.Textures.KeycardImage.Loaded then return end

		local RT_ID, data
		while not RT_ID do
			RT_ID, data = next(RT_Queue)
			if not RT_ID then return end

			if IsValid(data[RT_QUEUE_KEYCARD]) then
				-- Increment frame number
				data[RT_QUEUE_FRAME] = data[RT_QUEUE_FRAME] + 1

				-- If we've rendered the needed frames, remove from the queue
				if data[RT_QUEUE_FRAME] == RT_Queue_FrameBudget then
					RT_Queue[RT_ID] = nil
				end
			else
				-- keycard is gone, remove from the queue
				RT_Queue[RT_ID] = nil
				RT_ID = nil
			end
		end

		local textureID, orientation, keycard = unpack(data)

		local keycardW, keycardH = bKeypads.Keycards.Textures:GetDimensions()
		local RT = GetRenderTargetEx("bKeypads_KeycardRT_" .. RT_ID, keycardH, keycardW, RT_SIZE_NO_CHANGE, MATERIAL_RT_DEPTH_NONE, 32768, CREATERENDERTARGETFLAGS_HDR, IMAGE_FORMAT_DEFAULT)

		RT_RotationMatrixTranslate.y = keycardW
		RT_RotationMatrix:SetTranslation(RT_RotationMatrixTranslate)

		render.PushRenderTarget(RT, 0, 0, keycardH, keycardW)
		cam.Start2D()
			render.PushFilterMag(TEXFILTER.ANISOTROPIC)
			render.PushFilterMin(TEXFILTER.ANISOTROPIC)

			cam.PushModelMatrix(RT_RotationMatrix)

			keycardBaseTexture:SetVector("$color2", keycard:GetKeycardColor():ToVector())
			keycardBaseTexture:Recompute()
			surface.SetDrawColor(255, 255, 255)
			surface.SetMaterial(keycardBaseTexture)
			surface.DrawTexturedRect(0, 0, ScrH(), ScrW())

			local skeleton = Get3D2DPanel()

			skeleton:SetPos(0, 0)
			skeleton:SetSize(ScrH(), ScrW())

			skeleton.Orientation = orientation
			skeleton.TextColor = bKeypads:GetLuminance(keycard:GetKeycardColor()) > 0.65 and bKeypads.COLOR.BLACK or bKeypads.COLOR.WHITE

			if orientation == bKeypads.Keycards.Textures.TOP then
				skeleton.Identification:Dock(LEFT)
				skeleton.Content:DockPadding(_keycardPad, 0, 0, 0)
				skeleton.Level:SetContentAlignment(7)
				skeleton.Team:SetContentAlignment(7)
			else
				skeleton.Identification:Dock(RIGHT)
				skeleton.Content:DockPadding(0, 0, _keycardPad, 0)
				skeleton.Level:SetContentAlignment(9)
				skeleton.Team:SetContentAlignment(9)
			end
			skeleton.Levels:SetTall((keycardH - _keycardPad - _keycardPad - _keycardPad) / 2)
			skeleton.Identification:SetWide((keycardH - _keycardPad - _keycardPad - _keycardPad) / 2)

			local levels = keycard:GetLevels()
			if levels then
				skeleton.Level:SetText(keycard:GetKeycardName())
				skeleton.Level:SetTextColor(skeleton.TextColor)
				skeleton.Level:SizeToContentsY()
				skeleton.Level:SetVisible(true)

				if levels and #levels > 1 then
					skeleton.Levels.m_Levels = levels
					skeleton.Levels:SetVisible(true)
				else
					skeleton.Levels:SetVisible(false)
				end
			else
				skeleton.Level:SetVisible(false)
			end

			local teamIndex = keycard:GetTeam() ~= 0 and keycard:GetTeam() or nil
			if teamIndex then
				skeleton.Team:SetText(IsValid(keycard:GetOwner()) and DarkRP and bKeypads.Config.Keycards.ShowCustomJobName and keycard:GetOwner().getDarkRPVar and keycard:GetOwner():getDarkRPVar("job") or team.GetName(teamIndex))
				skeleton.Team:SizeToContentsY()
				skeleton.Team:SetTextColor(skeleton.TextColor)
				skeleton.Team:SetVisible(true)
			else
				skeleton.Team:SetVisible(false)
			end

			local model = keycard:GetPlayerModel() ~= "" and keycard:GetPlayerModel() or "models/player/kleiner.mdl"
			if skeleton.Identification.Model.Model ~= model then
				skeleton.Identification.Model:SetModel(model)
				skeleton.Identification.Model.Model = model
			end

			local steamid = keycard:GetSteamID()
			local showImg = bKeypads.Keycards.Textures.KeycardImage.PrimaryImage
			if showImg == "AVATAR" and (not steamid or #steamid == 0) then
				showImg = bKeypads.Keycards.Textures.KeycardImage.SecondaryImage
			end

			if showImg == "AVATAR" then
				if skeleton.Identification.Avatar.SteamID ~= steamid then
					skeleton.Identification.Avatar.SteamID = steamid
					skeleton.Identification.Avatar:SetSteamID(util.SteamIDTo64(steamid), 184)
				end
				skeleton.Identification.ImageContainer:DockPadding(0, 0, 0, 0)
				skeleton.Identification.Avatar:SetVisible(true)
				skeleton.Identification.Image:SetVisible(false)
			else
				if skeleton.Identification.Image:GetMaterial() ~= showImg then
					skeleton.Identification.Image:SetMaterial(showImg)
				end
				skeleton.Identification.ImageContainer:DockPadding(10, 10, 10, 10)
				skeleton.Identification.Avatar:SetVisible(false)
				skeleton.Identification.Image:SetVisible(true)
			end

			skeleton:InvalidateChildren(true)
			skeleton:PaintManual()

			cam.PopModelMatrix()

			render.PopFilterMag()
			render.PopFilterMin()
		cam.End2D()
		render.PopRenderTarget()

		if not RT_ID_Materials[RT_ID][textureID] then
			RT_ID_Materials[RT_ID][textureID] = true

			local mat = Material("!bKeypads_Keycard_" .. textureID)
			mat:SetTexture("$basetexture", "bKeypads_KeycardRT_" .. RT_ID)
			mat:Recompute()
		end
	end

	local createdKeycardMaterials = {}
	local keycardMaterialData = { ["$surfaceprop"] = "Plastic" }
	function bKeypads.Keycards.Textures:Queue(orientation, dataKeycard, keycard, keycardHash, RT_ID)
		if bKeypads.Keycards.Textures.DimensionsDirty and keycard:GetModelScale() == 1 then
			bKeypads.Keycards.Textures:UpdateDimensions(keycard:GetModelBounds())
		end

		local textureID = keycardHash .. "_" .. orientation
		if not createdKeycardMaterials[textureID] then
			createdKeycardMaterials[textureID] = CreateMaterial("bKeypads_Keycard_" .. textureID, "VertexLitGeneric", keycardMaterialData)
		end

		if not RT_Queue[RT_ID] then
			RT_Queue[RT_ID] = { textureID, orientation, dataKeycard or keycard, 0 }
		elseif RT_Queue[RT_ID][RT_QUEUE_TEXTURE_ID] ~= textureID then
			RT_Queue[RT_ID][RT_QUEUE_TEXTURE_ID] = textureID
			RT_Queue[RT_ID][RT_QUEUE_ORIENTATION] = orientation
			RT_Queue[RT_ID][RT_QUEUE_KEYCARD] = dataKeycard or keycard
			RT_Queue[RT_ID][RT_QUEUE_FRAME] = 0
		end
	end

	local ReserveAvailableRT = {}
	local function ClearRTReservations()
		RT_Queue_Render()

		for textureID in pairs(ReserveAvailableRT) do
			local key, RT_ID = next(RT_Pool_Available)
			if key then
				-- There's a spare RT, let's reserve it
				RT_Pool_Reservations[textureID] = RT_ID
				RT_Pool_Available[key] = nil
				RT_ID_Materials[RT_ID] = {}
			else
				-- No spare RTs, let's create a new one
				RT_Pool_Count = RT_Pool_Count + 1

				RT_Pool_Reservations[textureID] = RT_Pool_Count
				RT_ID_Materials[RT_Pool_Count] = {}
			end

			ReserveAvailableRT[textureID] = nil
		end

		-- New frame, clear any reservations
		-- SUNSET PERF 22/12/2026 : rien a faire (ni table neuve) quand aucune carte n'est dessinee
		if next(RT_Pool_Reservations) ~= nil then
			table.Merge(RT_Pool_Available, RT_Pool_Reservations)
			RT_Pool_Reservations = {}
		end
	end
	bKeypads:InitPostEntity(function()
		timer.Simple(bKeypads_Keycard_Textures_Delayed and 0 or 10, function()
			bKeypads_Keycard_Textures_Delayed = true
			hook.Add("PreRender", "bKeypads.Keycards.Textures.ClearRTReservations", ClearRTReservations) ClearRTReservations()
		end)
	end)

	local function ReserveRT(orientation, keycard, dataKeycard)
		local keycardHash = (dataKeycard or keycard):GetHash()
		local textureID = keycardHash .. "_" .. orientation

		if ReserveAvailableRT[textureID] then
			if keycard.m_KeycardTextures then
				keycard:SetSubMaterial()
				keycard.m_KeycardTextures = nil
			end
			return
		end

		local RT_ID = RT_Pool_Reservations[textureID]
		if not RT_ID then
			RT_ID = RT_Pool_Available[textureID]
			if RT_ID then
				-- We were using this RT in the last frame, let's reserve it again
				RT_Pool_Available[textureID] = nil
				RT_Pool_Reservations[textureID] = RT_ID
			else
				-- Reserve an available RT after this frame
				ReserveAvailableRT[textureID] = true
				if keycard.m_KeycardTextures then
					keycard:SetSubMaterial()
					keycard.m_KeycardTextures = nil
				end
				return
			end
		end

		if not RT_ID_Materials[RT_ID][textureID] then
			bKeypads.Keycards.Textures:Queue(orientation, dataKeycard, keycard, keycardHash, RT_ID)
		end
		bKeypads.Keycards.Textures:Apply(keycard, orientation, keycardHash)
	end

	function bKeypads.Keycards.Textures:Draw(orientations, keycard, dataKeycard)
		if bKeypads.Settings:Get("optimizations_disable_keycard_textures") then return end
		if bit.band(orientations, bKeypads.Keycards.Textures.TOP) ~= 0 then
			ReserveRT(bKeypads.Keycards.Textures.TOP, keycard, dataKeycard)
		end
		if bit.band(orientations, bKeypads.Keycards.Textures.BOTTOM) ~= 0 then
			ReserveRT(bKeypads.Keycards.Textures.BOTTOM, keycard, dataKeycard)
		end
	end

	function bKeypads.Keycards.Textures:Reset()
		RT_ID_Materials = {}
		RT_Pool_Reservations = {}
		RT_Pool_Available = {}
		RT_Queue = {}

		for _, ent in ipairs(ents.GetAll()) do
			if ent.bKeycard then
				ent:SetSubMaterial(bKeypads.Keycards.Textures.TOP, nil)
				ent:SetSubMaterial(bKeypads.Keycards.Textures.BOTTOM, nil)
			end
		end
	end
end

-- Stupid hack to precache AvatarImage
bKeypads_Keycards_Textures_CacheAvatarImage = bKeypads_Keycards_Textures_CacheAvatarImage or {}
local precache_id = 0
local function PrecacheAvatarImage(ply)
	if not IsValid(ply) or ply:IsBot() or bKeypads_Keycards_Textures_CacheAvatarImage[ply] ~= nil then return end

	local id = precache_id
	precache_id = precache_id + 1

	local function precache()
		if IsValid(ply) then
			if not ply:SteamID64() then return end

			bKeypads_Keycards_Textures_CacheAvatarImage[ply] = os.time()

			local AvatarImage = vgui.Create("AvatarImage")
			AvatarImage:SetSteamID(ply:SteamID64(), 184)
			AvatarImage:SetSize(1, 1)
			AvatarImage:SetPos(-2, -2)
			AvatarImage.PaintOver = function(self) self:Remove() end
			-- SUNSET PERF 22/12/2026 : hors de l'ecran, PaintOver peut ne jamais etre appele : un panneau restait par joueur
			timer.Simple(10, function() if IsValid(AvatarImage) then AvatarImage:Remove() end end)
		end

		timer.Remove("bKeypads.PrecacheAvatarImage:" .. id)
	end

	timer.Create("bKeypads.PrecacheAvatarImage:" .. id, 1, 0, precache)
	precache()
end
hook.Add("PlayerInitialSpawn", "bKeypads.Keycards.3D2D.CacheAvatarImage", PrecacheAvatarImage)
bKeypads:InitPostEntity(function()
	timer.Create("bKeypads.PrecacheAvatarImage", 1, 0, function()
		local test = vgui.Create("AvatarImage")
		if not IsValid(test) then return end
		test:Remove()

		timer.Remove("bKeypads.PrecacheAvatarImage")

		PrecacheAvatarImage(LocalPlayer())
		for _, ply in ipairs(player.GetHumans()) do
			PrecacheAvatarImage(ply)
		end
	end)
end)

local function GetKeycardImage(_imageChoice, callback)
	local imageChoice = _imageChoice:lower():Trim()
	if imageChoice == "avatar" then
		callback("AVATAR")
		return
	end

	local img = Material("bkeypads/keycard.png", "smooth")

	if imageChoice ~= "keycard" then
		if imageChoice == "scp" then
			img = Material("bkeypads/scp.png", "smooth")

		elseif imageChoice:match("^https?://.-$") then

			bKeypads:print("Loading from: " .. _imageChoice, bKeypads.PRINT_TYPE_INFO, "KeycardImage")
			http.Fetch(_imageChoice, function(body, size, headers, code)
				if size > 0 and code >= 200 and code < 300 then
					file.Write("bkeypads/KeycardImage.png", body)
					local customMat = Material("../data/bkeypads/KeycardImage.png", "smooth")
					if customMat and not customMat:IsError() then
						img = customMat
						bKeypads:print("Loaded successfully", bKeypads.PRINT_TYPE_GOOD, "KeycardImage")
					else
						bKeypads:print("Could not load: " .. _imageChoice, bKeypads.PRINT_TYPE_WARN, "KeycardImage")
						bKeypads:print("Gmod was unable to convert the response into a valid texture", bKeypads.PRINT_TYPE_WARN, "KeycardImage")
					end
				else
					bKeypads:print("Could not load: " .. _imageChoice, bKeypads.PRINT_TYPE_WARN, "KeycardImage")
					bKeypads:print("HTTP " .. code, bKeypads.PRINT_TYPE_WARN, "KeycardImage")
				end
				bKeypads:print("Response: " .. string.NiceSize(size), bKeypads.PRINT_TYPE_GOOD, "KeycardImage")

				callback(img)
			end, function(err)
				bKeypads:print("Could not load: " .. _imageChoice, bKeypads.PRINT_TYPE_WARN, "KeycardImage")
				bKeypads:print("\"" .. err .. "\"", bKeypads.PRINT_TYPE_WARN, "KeycardImage")

				callback(img)
			end)
			return

		elseif isstring(imageChoice) and #imageChoice > 0 then

			local customMat = Material(_imageChoice, "smooth")
			if customMat and not customMat:IsError() then
				img = customMat
			else
				bKeypads:print("Could not load material: \"materials/" .. _imageChoice .. "\"", bKeypads.PRINT_TYPE_WARN, "KeycardImage")
			end

		end
	end

	callback(img)
end

local function CacheKeycardImage()
	bKeypads.Keycards.Textures.KeycardImage.Loaded = false

	local primary = bKeypads.Config.Keycards.KeycardImage.Image
	local backup = bKeypads.Config.Keycards.KeycardImage.Backup:lower():Trim() == "avatar" and "keycard" or bKeypads.Config.Keycards.KeycardImage.Backup

	GetKeycardImage(primary, function(img)
		bKeypads.Keycards.Textures.KeycardImage.PrimaryImage = img

		if backup == primary then
			bKeypads.Keycards.Textures.KeycardImage.SecondaryImage = img
			bKeypads.Keycards.Textures.KeycardImage.Loaded = true
		else
			GetKeycardImage(backup, function(img)
				bKeypads.Keycards.Textures.KeycardImage.SecondaryImage = img
				bKeypads.Keycards.Textures.KeycardImage.Loaded = true
			end)
		end
	end)
end
hook.Add("bKeypads.ConfigUpdated", "bKeypads.Keycards.3D2D.KeycardImage", CacheKeycardImage)
CacheKeycardImage()]=])
A("addons/gms_bkeypads/lua/","bkeypads/cl_keypad_esp.lua",[=[
bKeypads.ESP = {}
-- This is not a cheat, it is part of the addon

bKeypads.ESP.IgnoreZ = false

hook.Remove("PreDrawHalos", "bKeypads.ESP.PreDrawHalos")
hook.Remove("PostDrawTranslucentRenderables", "bKeypads.ESP.Draw")

bKeypads.ESP.Active = false
function bKeypads.ESP:Activate()
	if bKeypads.ESP.Active then return end

	bKeypads.ESP.Active = true

	bKeypads.ESP.Halos:Reset()
	bKeypads.ESP.DataLinks = {}
	bKeypads.ESP.KeypadNetworks = {}

	bKeypads.ESP.ActiveTrace = {
		Color = {
			Red = false,
			Green = false
		},
		SnapTo = {
			FadingDoors = false,
			Keypads = false,
			MapLinkables = false
		},
		Keypad = NULL,
	}

	hook.Add("PreDrawHalos", "bKeypads.ESP.PreDrawHalos", bKeypads.ESP.PreDrawHalos)
	hook.Add("PostDrawTranslucentRenderables", "bKeypads.ESP.Draw", bKeypads.ESP.PostDrawTranslucentRenderables)
	hook.Add("PreDrawViewModel", "bKeypads.ESP.PreDrawViewModel", bKeypads.ESP.PreDrawViewModel)
	hook.Add("PostDrawViewModel", "bKeypads.ESP.PostDrawViewModel", bKeypads.ESP.PostDrawViewModel)
	hook.Add("PreDrawPlayerHands", "bKeypads.ESP.PreDrawPlayerHands", bKeypads.ESP.PreDrawViewModel)
	hook.Add("PostDrawPlayerHands", "bKeypads.ESP.PostDrawPlayerHands", bKeypads.ESP.PostDrawViewModel)

	bKeypads.ESP:Refresh()
end
function bKeypads.ESP:Deactivate()
	if not bKeypads.ESP.Active then return end

	bKeypads.ESP.Active = false
	bKeypads.ESP.IgnoreZ = false

	bKeypads.ESP.Halos:Reset()
	bKeypads.ESP.DataLinks = {}
	bKeypads.ESP.KeypadNetworks = {}

	hook.Remove("PreDrawHalos", "bKeypads.ESP.PreDrawHalos")
	hook.Remove("PostDrawTranslucentRenderables", "bKeypads.ESP.Draw")
	hook.Remove("PreDrawViewModel", "bKeypads.ESP.PreDrawViewModel")
	hook.Remove("PostDrawViewModel", "bKeypads.ESP.PostDrawViewModel")
	hook.Remove("PreDrawPlayerHands", "bKeypads.ESP.PreDrawPlayerHands")
	hook.Remove("PostDrawPlayerHands", "bKeypads.ESP.PostDrawPlayerHands")
end
function bKeypads.ESP:Refresh()
	if not bKeypads.ESP.Active then return end
	bKeypads.ESP.Update = true
end

--## Halos ##--

bKeypads.ESP.Halos = {}

function bKeypads.ESP.Halos:Reset()
	bKeypads.ESP.Halos.Dictionary = {
		[bKeypads.COLOR.GREEN] = {},
		[bKeypads.COLOR.RED] = {},
		[bKeypads.COLOR.PINK] = {},
		[bKeypads.COLOR.WHITE] = {}
	}
	bKeypads.ESP.Halos.List = {
		[bKeypads.COLOR.GREEN] = {},
		[bKeypads.COLOR.RED] = {},
		[bKeypads.COLOR.PINK] = {},
		[bKeypads.COLOR.WHITE] = {}
	}
end
bKeypads.ESP.Halos:Reset()

function bKeypads.ESP.Halos:Add(ent, color)
	if bKeypads.ESP.Halos.Dictionary[color][ent] == nil then
		bKeypads.ESP.Halos.Dictionary[color][ent] = table.insert(bKeypads.ESP.Halos.List[color], ent)
	end
end

bKeypads.ESP.PreDrawHalos = function()
	halo.Add(bKeypads.ESP.Halos.List[bKeypads.COLOR.GREEN], bKeypads.COLOR.GREEN, 1, 1, 1, true, bKeypads.ESP.IgnoreZ)
	halo.Add(bKeypads.ESP.Halos.List[bKeypads.COLOR.RED], bKeypads.COLOR.RED, 1, 1, 1, true, bKeypads.ESP.IgnoreZ)
	halo.Add(bKeypads.ESP.Halos.List[bKeypads.COLOR.PINK], bKeypads.COLOR.PINK, 1, 1, 1, true, bKeypads.ESP.IgnoreZ)
	halo.Add(bKeypads.ESP.Halos.List[bKeypads.COLOR.WHITE], bKeypads.COLOR.WHITE, 1, 1, 1, true, bKeypads.ESP.IgnoreZ)
end

bKeypads.ESP.PreDrawViewModel = function()
	render.DepthRange(0, 0)
end

bKeypads.ESP.PostDrawViewModel = function()
	render.DepthRange(0, 1)
end

--## Data Beams ##--

do
	local DataBeamMat = Material("cable/chain")

	local DataBeamPseudoMat = CreateMaterial("bKeypads.DataBeamPseudoMat", "UnlitGeneric", {
		["$basetexture"] = "sprites/physbeam_active_white",
		["$additive"] = 1,
		["$vertexcolor"] = 1,
		["$vertexalpha"] = 1,
	})

	function bKeypads.ESP.DrawDataBeam(ent1, ent2, color, pseudolink, solid)
		if (not isvector(ent1) and not IsValid(ent1)) or (not isvector(ent2) and not IsValid(ent2)) then return end

		local pos1 = isvector(ent1) and ent1 or ent1:LocalToWorld(ent1:OBBCenter())
		local pos2 = isvector(ent2) and ent2 or ent2:LocalToWorld(ent2:OBBCenter())

		local dist = pos1:Distance(pos2)
		local clamp = math.max(math.floor(dist / 10), 4)

		if pseudolink then
			render.SetMaterial(DataBeamPseudoMat)
			render.DrawBeam(pos1, pos2, 4, SysTime() + clamp, SysTime(), bKeypads.COLOR.PINK)
		else
			if solid then
				if bKeypads.ESP.IgnoreZ then
					render.SetColorMaterialIgnoreZ()
				else
					render.SetColorMaterial()
				end
			else
				render.SetMaterial(DataBeamMat)
			end
			render.DrawBeam(pos1, pos2, 2, SysTime() + clamp, SysTime(), color or bKeypads.COLOR.WHITE)
		end
	end

	function bKeypads.ESP.AnimateDataBeam()
		DataBeamMat:SetInt("$frame", ((SysTime() * 2) % 3) + 1)
	end

	bKeypads.ESP.PostDrawTranslucentRenderables = function(bDrawingDepth, bDrawingSkybox)
		if bDrawingSkybox then return end
		if render.GetRenderTarget() ~= nil then return end

		bKeypads.cam.IgnoreZ(bKeypads.ESP.IgnoreZ)

		bKeypads.ESP.AnimateDataBeam()

		for _, data_link in ipairs(bKeypads.ESP.DataLinks) do
			bKeypads.ESP.DrawDataBeam(data_link[1], data_link[2], data_link[3], data_link[4], data_link[5])
		end

		bKeypads.cam.IgnoreZ(false)
	end
end

--## Think Logic ##--

local bKeypadsTools = {
	bkeypads_linker = true,
	bkeypads_admin_tool = true,
	bkeypads_fading_door = true,
	bkeypads_breaker = true,
}

local showLinkTools = {
	bkeypads_admin_tool = true,
	bkeypads_linker = true
}

local access_mode_iter = {
	[true] = bKeypads.COLOR.GREEN,
	[false] = bKeypads.COLOR.RED,
}

function bKeypads.ESP:DrawKeypadNetwork(keypad, keypadNoDraw)
	local parent = keypad:IsParentKeypad() and keypad or keypad:GetParentKeypad()
	if IsValid(parent) then
		if parent ~= keypad and parent ~= keypadNoDraw and not bKeypads.ESP.Halos.Dictionary[bKeypads.COLOR.GREEN][parent] and not bKeypads.ESP.Halos.Dictionary[bKeypads.COLOR.RED][parent] then
			bKeypads.ESP.Halos:Add(parent, bKeypads.COLOR.PINK)
		end

		for keypad in pairs(parent:GetChildKeypads()) do
			if keypad == keypadNoDraw then continue end
			if not bKeypads.ESP.Halos.Dictionary[bKeypads.COLOR.GREEN][keypad] and not bKeypads.ESP.Halos.Dictionary[bKeypads.COLOR.RED][keypad] then
				bKeypads.ESP.Halos:Add(keypad, bKeypads.COLOR.PINK)
			end
			table.insert(bKeypads.ESP.DataLinks, { parent, keypad, bKeypads.COLOR.PINK } )
		end
	end
end

local _origin, _angles, _fov, _znear, _zfar
local bRienAffiche = false
bKeypads.ESP.Watch = function(ply, origin, angles, fov, znear, zfar)
	-- SUNSET PERF 22/12/2026 : ESP coupe (aucun outil keypad en main) = rien n'est dessine. Activate remet Update a vrai.
	if not bKeypads.ESP.Active then return end

	-- SUNSET PERF 21/12/2026 : sans toolgun en main et sans rien d'affiche, il n'y a rien a recalculer. Avant : une
	-- dizaine de tables refaites a chaque mouvement de camera, chez tout le monde.
	local wActive = IsValid(ply) and ply:GetActiveWeapon()
	local bOutil = IsValid(wActive) and wActive:GetClass() == "gmod_tool"
	if not bOutil and bRienAffiche then
		bKeypads.ESP.Update = true -- recalcul des que l'outil est en main
		return
	end

	if bKeypads.ESP.Update or bKeypads.ESP.Tick or (_origin ~= origin or _angles ~= angles or _fov ~= fov or _znear ~= znear or _zfar ~= zfar) then
		bKeypads.ESP.Update = false
		_origin, _angles, _fov, _znear, _zfar = origin, angles, fov, znear, zfar

		-- Force an ESP update to actually occur after a new frame
		if not bKeypads.ESP.Tick then
			bKeypads.ESP.Tick = true
			return
		else
			bKeypads.ESP.Tick = false
		end
	else
		return
	end

	bKeypads.ESP.Halos:Reset()
	bKeypads.ESP.DataLinks = {}
	bKeypads.ESP.KeypadNetworks = {}
	bRienAffiche = not bOutil

	if not IsValid(ply) then return end

	local wep = ply:GetActiveWeapon()
	if not IsValid(wep) then return end

	local tool = ply:GetTool()

	if tool and wep:GetClass() == "gmod_tool" and bKeypadsTools[tool.Mode] then
		local tr = ply:GetEyeTrace()
		if not tr.Hit then return end

		if tool.Mode == "bkeypads_breaker" then
			if bKeypads.Permissions:Cached(LocalPlayer(), "tools/keypad_breaker") then
				bKeypads.ESP.IgnoreZ = true

				-- SUNSET PERF 22/12/2026 : la liste des keypads, pas les 4 000 entites de la carte
				for ent in pairs(bKeypads.KeypadsRegistry) do
					if IsValid(ent) then
						bKeypads.ESP.Halos:Add(ent, ent:GetBroken() and bKeypads.COLOR.RED or bKeypads.COLOR.GREEN)
					end
				end
			end
		else
			bKeypads.ESP.IgnoreZ = tool.Mode ~= "bkeypads_fading_door"

			if tool.Mode == "bkeypads_admin_tool" then
				if bKeypads.Permissions:Cached(LocalPlayer(), "tools/admin_tool") then
					if IsValid(tool.LinkingKeypad) then
						local fadingDoorLinks = bKeypads.FadingDoors:GetLinks(tool.LinkingKeypad)
						if fadingDoorLinks then
							for ent, linkData in pairs(fadingDoorLinks) do
								local access_mode, link = next(linkData)
								if not IsValid(link) then continue end

								local espColor = access_mode_iter[access_mode]

								bKeypads.ESP.Halos:Add(ent, espColor)
								table.insert(bKeypads.ESP.DataLinks, { tool.LinkingKeypad, ent, espColor, nil, true } )

								if tool.TargetEnt == ent or not isLinking then
									bKeypads.ESP.Halos:Add(tool.LinkingKeypad, espColor)
								end
							end
						end

						local mapLinks = bKeypads.MapLinking:GetLinks(tool.LinkingKeypad)
						if mapLinks then
							for ent, linkData in pairs(mapLinks) do
								local access_mode, link = next(linkData)
								if not IsValid(link) then continue end

								local espColor = access_mode_iter[access_mode]

								bKeypads.ESP.Halos:Add(ent, espColor)
								table.insert(bKeypads.ESP.DataLinks, { tool.LinkingKeypad, ent, espColor, link:HasGeneralFlag(bKeypads.MapLinking.F_PSEUDOLINK) or nil, true } )

								if tool.TargetEnt == ent then
									bKeypads.ESP.Halos:Add(tool.LinkingKeypad, espColor)
								end
							end
						end
					end

					if IsValid(tr.Entity) and not tr.Entity:IsWorld() then
						if bKeypads.FadingDoors:IsFadingDoor(tr.Entity) then
							local fadingDoorLinks = bKeypads.FadingDoors:GetLinks(tr.Entity)
							if fadingDoorLinks then
								for keypad, linkData in pairs(fadingDoorLinks) do
									local access_mode, link = next(linkData)
									if not IsValid(link) then continue end

									local espColor = access_mode_iter[access_mode]

									bKeypads.ESP.Halos:Add(keypad, espColor)
									bKeypads.ESP.Halos:Add(tr.Entity, espColor)
									table.insert(bKeypads.ESP.DataLinks, { keypad, tr.Entity, espColor, nil, true } )
								end
							end
						elseif bKeypads.MapLinking:IsLinkEntity(tr.Entity) then
							local mapLinks = bKeypads.MapLinking:GetLinks(tr.Entity)
							if mapLinks then
								for keypad, linkData in pairs(mapLinks) do
									local access_mode, link = next(linkData)
									if not IsValid(link) then continue end

									local espColor = access_mode_iter[access_mode]

									bKeypads.ESP.Halos:Add(keypad, espColor)
									bKeypads.ESP.Halos:Add(tr.Entity, espColor)
									table.insert(bKeypads.ESP.DataLinks, { keypad, tr.Entity, espColor, link:HasGeneralFlag(bKeypads.MapLinking.F_PSEUDOLINK) or nil, true } )
								end
							end
						end
					end

					if IsValid(tool.LinkingKeypad) then
						bKeypads.ESP:DrawKeypadNetwork(tool.LinkingKeypad)
					end
				end
			else
				local showLinks = showLinkTools[tool.Mode] and IsValid(tool.LinkingKeypad)
				local isLinking = showLinks and tool.Mode == "bkeypads_linker"

				if tool.Mode == "bkeypads_fading_door" and IsValid(tr.Entity) and not tr.Entity:IsWorld() then
					if bKeypads.FadingDoors:IsFadingDoor(tr.Entity) then
						bKeypads.ESP.Halos:Add(tr.Entity, bKeypads.COLOR.PINK)

						-- Draw links to this fading door
						local fadingDoorLinks = bKeypads.FadingDoors:GetLinks(tr.Entity)
						if fadingDoorLinks then
							for keypad, linkData in pairs(fadingDoorLinks) do
								local access_mode, link = next(linkData)
								if not IsValid(link) then continue end

								local espColor = access_mode_iter[access_mode]

								bKeypads.ESP.Halos:Add(keypad, espColor)
								table.insert(bKeypads.ESP.DataLinks, { keypad, tr.Entity, espColor, nil, true } )

								-- Draw keypad networks
								bKeypads.ESP:DrawKeypadNetwork(keypad)
							end
						end
					elseif bKeypads.FadingDoors:CanFadingDoor(tr.Entity) then
						bKeypads.ESP.Halos:Add(tr.Entity, bKeypads.COLOR.WHITE)
					end
				end

				if showLinks then
					local fadingDoorLinks = bKeypads.FadingDoors:GetLinks(tool.LinkingKeypad)
					if fadingDoorLinks then
						for ent, linkData in pairs(fadingDoorLinks) do
							local access_mode, link = next(linkData)
							if not IsValid(link) then continue end

							local espColor = access_mode_iter[access_mode]

							bKeypads.ESP.Halos:Add(ent, espColor)
							table.insert(bKeypads.ESP.DataLinks, { tool.LinkingKeypad, ent, espColor, nil, true } )

							if tool.TargetEnt == ent or not isLinking then
								bKeypads.ESP.Halos:Add(tool.LinkingKeypad, espColor)
							end
						end
					end

					local mapLinks = bKeypads.MapLinking:GetLinks(tool.LinkingKeypad)
					if mapLinks then
						for ent, linkData in pairs(mapLinks) do
							local access_mode, link = next(linkData)
							if not IsValid(link) then continue end

							local espColor = access_mode_iter[access_mode]

							bKeypads.ESP.Halos:Add(ent, espColor)
							table.insert(bKeypads.ESP.DataLinks, { tool.LinkingKeypad, ent, espColor, link:HasGeneralFlag(bKeypads.MapLinking.F_PSEUDOLINK) or nil, true } )

							if tool.TargetEnt == ent then
								bKeypads.ESP.Halos:Add(tool.LinkingKeypad, espColor)
							end
						end
					end

					if isLinking and not tool.DisableTargetESP then
						local canLink, keypadLinkSource, keypadLinkTarget
						if IsValid(tool.TargetEnt) and tool.TargetEnt.bKeypad then
							canLink, keypadLinkSource, keypadLinkTarget = bKeypads.KeypadLinking:TranslatePair(tool.LinkingKeypad, tool.TargetEnt)
						end

						if canLink then
							local espColor = keypadLinkSource == keypadLinkTarget:LinkProxy() and bKeypads.COLOR.RED or bKeypads.COLOR.PINK
							bKeypads.ESP.Halos:Add(keypadLinkSource, espColor)
							bKeypads.ESP.Halos:Add(keypadLinkTarget, espColor)

							table.insert(bKeypads.ESP.DataLinks, { keypadLinkSource, keypadLinkTarget, espColor } )

							bKeypads.ESP:DrawKeypadNetwork(keypadLinkSource, keypadLinkTarget)
							return
						else
							local espColor = (tool.TargetAccessMode ~= nil and (tool.TargetAccessMode and bKeypads.COLOR.GREEN or bKeypads.COLOR.RED)) or (tool.AccessMode and bKeypads.COLOR.GREEN or bKeypads.COLOR.RED)

							if canLink == false then
								table.insert(bKeypads.ESP.DataLinks, { tool.LinkingKeypad, tr.HitPos, espColor } )
								bKeypads.ESP.Halos:Add(tool.LinkingKeypad, espColor)
							else
								local espColor = (tool.TargetAccessMode ~= nil and (tool.TargetAccessMode and bKeypads.COLOR.GREEN or bKeypads.COLOR.RED)) or (tool.AccessMode and bKeypads.COLOR.GREEN or bKeypads.COLOR.RED)
								table.insert(bKeypads.ESP.DataLinks, { tool.LinkingKeypad, (tool.SnapToEnt and IsValid(tool.TargetEnt) and tool.TargetEnt) or tr.HitPos, espColor, tool.MapLinking and tobool(tool:GetClientNumber("map_pseudolink")) } )

								bKeypads.ESP.Halos:Add(tool.LinkingKeypad, espColor)

								if IsValid(tool.TargetEnt) then
									bKeypads.ESP.Halos:Add(tool.TargetEnt, espColor)
								end
							end
						end
					end

					if IsValid(tool.LinkingKeypad) then
						bKeypads.ESP:DrawKeypadNetwork(tool.LinkingKeypad)
					end
				end
			end
		end
	end
end
hook.Add("CalcView", "bKeypads.ESP.Watch", bKeypads.ESP.Watch)]=])
A("addons/gms_bkeypads/lua/","bkeypads/cl_performance.lua",[=[
-- Track client FPS to dynamically add performance compensations when required

bKeypads.IsWindows = system.IsWindows()

bKeypads.Performance = {}
bKeypads.Performance.Optimize = false

function bKeypads.Performance:Optimizing()
	return
		bKeypads.Settings:Get("optimizations") ~= "none" and (
			bKeypads.Performance.Optimize or
			bKeypads.Settings:Get("optimizations") == "potato"
		)
end

function bKeypads.Performance:Alpha3D2D(dist)
	return 1 - math.Clamp((dist - 20000) / (bKeypads.Settings:Get("optimizations_3d2d_distance") ^ 2), 0, 1)
end

bKeypads.Performance.FPS = math.huge

bKeypads.Performance.FPSAverage = math.huge
bKeypads.Performance.FPSAverageClock = 0

bKeypads.Performance.FrameCount = 0
bKeypads.Performance.FrameNumber = FrameNumber()

timer.Create("bKeypads.Performance.FPS", 1, 0, function()
	bKeypads.Performance.FPS = FrameNumber() - bKeypads.Performance.FrameNumber
	bKeypads.Performance.FrameNumber = FrameNumber()
	bKeypads.Performance.FrameCount = bKeypads.Performance.FrameCount + bKeypads.Performance.FPS

	bKeypads.Performance.FPSAverageClock = bKeypads.Performance.FPSAverageClock + 1
	bKeypads.Performance.FPSAverage = bKeypads.Performance.FrameCount / bKeypads.Performance.FPSAverageClock

	if bKeypads.Performance.FPSAverageClock == 5 then
		bKeypads.Performance.FPSAverageClock = 1
		bKeypads.Performance.FrameCount = bKeypads.Performance.FPS
	end

	if bKeypads.IsWindows and not system.HasFocus() then
		bKeypads.Performance.Optimize = true
	else
		bKeypads.Performance.FPSThreshold = bKeypads.Performance.FPSThreshold or bKeypads.Settings:Get("optimizations_fps_threshold")
		if not bKeypads.Performance.Optimize and bKeypads.Performance.FPSAverage < bKeypads.Performance.FPSThreshold then
			bKeypads.Performance.FPSThreshold = bKeypads.Performance.FPSThreshold + 5
			bKeypads.Performance.Optimize = true
		elseif bKeypads.Performance.Optimize and bKeypads.Performance.FPSAverage > bKeypads.Performance.FPSThreshold then
			bKeypads.Performance.FPSThreshold = bKeypads.Performance.FPSThreshold - 5
			bKeypads.Performance.Optimize = false
		end
	end
end)]=])
A("addons/gms_bkeypads/lua/","bkeypads/cl_properties_display.lua",[=[
bKeypads.Properties = {}
bKeypads.Properties.Drawing = {}

-- Remove any previous property sheets
for _, keypad in ipairs(bKeypads.Keypads) do
	if not IsValid(keypad) then continue end
	if IsValid(keypad.m_pKeypadProperties) then
		keypad.m_pKeypadProperties:Remove()
	end
	keypad.m_pKeypadProperties = nil
end

local propertiesW = 300

local displayProps = {

	--## Name ##--

	{
		Name = "Name",
		{
			{
				Name = "Name",
				Type = "Generic",
				ConVar = "bkeypads_name",
				SetValue = function(keypad)
					return keypad:GetKeypadName()
				end
			},
		}
	},

	--## Persistence ##--

	{
		Name = "Persistence",
		{
			{
				Name = "Persistent",
				Type = "Boolean",
				SetValue = function(keypad)
					return keypad:GetPersist()
				end
			}
		}
	},

	--## General ##--

	{
		Name = "General",
		{
			{
				Name = "AuthMode",
				Type = "Generic",
				SetValueConVar = function()
					local AuthMode = GetConVar("bkeypads_auth_mode"):GetInt()
					if AuthMode == 1 then
						return bKeypads.L("PIN")
					elseif AuthMode == 2 then
						return bKeypads.L("FaceID")
					elseif AuthMode == 3 then
						return bKeypads.L("Keycard")
					end
					return "ERROR"
				end,
				SetValue = function(keypad)
					local AuthMode = keypad:LinkProxy():GetAuthMode()
					if AuthMode == 1 then
						return bKeypads.L("PIN")
					elseif AuthMode == 2 then
						return bKeypads.L("FaceID")
					elseif AuthMode == 3 then
						return bKeypads.L("Keycard")
					end
					return "ERROR"
				end
			},

			{
				Name = "ScanningStatus",
				Type = "Generic",
				SetValue = function(keypad)
					local ScanningStatus = keypad:GetScanningStatus()
					if ScanningStatus == 0 then
						return bKeypads.L("LoadingEllipsis")
					elseif ScanningStatus == 1 then
						return bKeypads.L("Idle")
					elseif ScanningStatus == 2 then
						return bKeypads.L("Scanning")
					elseif ScanningStatus == 3 then
						return bKeypads.L("AccessGranted")
					elseif ScanningStatus == 4 then
						return bKeypads.L("AccessDenied")
					end
					return "ERROR"
				end
			},

			{
				NameRaw = "Wiremod",
				Type = "Boolean",
				SetValueConVar = function()
					return WireLib ~= nil and bKeypads.Permissions:Cached(LocalPlayer(), "keypads/wiremod") and GetConVar("bkeypads_wiremod"):GetBool()
				end,
				SetValue = function(keypad)
					return keypad:GetWiremodEnabled()
				end
			},

			{
				Name = "Broken",
				Type = "Boolean",
				SetValue = function(keypad)
					return keypad:GetBroken()
				end
			},

			{
				Name = "Hacked",
				Type = "Boolean",
				SetValue = function(keypad)
					return keypad:GetHacked()
				end
			},

			{
				Name = "Uncrackable",
				Type = "Boolean",
				SetValueConVar = function()
					return bKeypads.Permissions:Cached(LocalPlayer(), "keypads/uncrackable_keypads") and not GetConVar("bkeypads_uncrackable"):GetBool()
				end,
				SetValue = function(keypad)
					return keypad:GetUncrackable()
				end
			},

			{
				Name = "Freeze",
				Type = "Boolean",
				ConVar = "bkeypads_freeze",
				SetValue = function(keypad)
					local phys = keypad:GetPhysicsObject()
					return not IsValid(phys) or not phys:IsMotionEnabled()
				end
			},

			{
				Name = "Weld",
				Type = "Boolean",
				ConVar = "bkeypads_weld",
				SetValue = function(keypad)
					return keypad:GetWelded()
				end,
			}
		}
	},

	--## Access Granted ##--

	{
		Name = "AccessGranted",
		{
			{
				Name = "Key",
				Type = "Generic",
				SetValueConVar = function()
					local key = GetConVar("bkeypads_granted_key"):GetInt()
					return key == 0 and "" or language.GetPhrase(input.GetKeyName(key))
				end,
				SetValue = function(keypad)
					return keypad:GetGrantedKey() == 0 and "" or language.GetPhrase(input.GetKeyName(keypad:GetGrantedKey()))
				end
			},

			{
				Name = "Time",
				Type = "Int",
				SetValueConVar = function()
					return math.Clamp(
						GetConVar("bkeypads_granted_hold_time"):GetInt(),
						bKeypads.Config.Scanning.AccessGranted.MinimumTime,
						bKeypads.Config.Scanning.AccessGranted.MaximumTime == 0 and ((2^31)-1) or bKeypads.Config.Scanning.AccessGranted.MaximumTime
					)
				end,
				SetValue = function(keypad)
					return keypad:GetGrantedTime()
				end
			},

			{
				Name = "Delay",
				Type = "Int",
				SetValueConVar = function()
					return math.Clamp(GetConVar("bkeypads_granted_initial_delay"):GetInt(), 0, (2^31)-1)
				end,
				SetValue = function(keypad)
					return keypad:GetGrantedDelay()
				end
			},

			{
				Name = "Repeats",
				Type = "Int",
				SetValueConVar = function()
					return math.Clamp(GetConVar("bkeypads_granted_repeats"):GetInt(), 0, bKeypads.Config.Scanning.AccessGranted.MaximumRepeats)
				end,
				SetValue = function(keypad)
					return keypad:GetGrantedRepeats()
				end
			},

			{
				Name = "RepeatDelay",
				Type = "Int",
				SetValueConVar = function()
					return math.Clamp(GetConVar("bkeypads_granted_repeat_delay"):GetInt(), bKeypads.Config.Scanning.AccessGranted.MinimumRepeatDelay, (2^31)-1)
				end,
				SetValue = function(keypad)
					return keypad:GetGrantedRepeatDelay()
				end
			},
		}
	},

	--## Access Denied ##--

	{
		Name = "AccessDenied",
		{
			{
				Name = "Key",
				Type = "Generic",
				SetValueConVar = function()
					local key = GetConVar("bkeypads_denied_key"):GetInt()
					return key == 0 and "" or language.GetPhrase(input.GetKeyName(key))
				end,
				SetValue = function(keypad)
					return keypad:GetDeniedKey() == 0 and "" or language.GetPhrase(input.GetKeyName(keypad:GetDeniedKey()))
				end
			},

			{
				Name = "Time",
				Type = "Int",
				SetValueConVar = function()
					return math.Clamp(
						GetConVar("bkeypads_denied_hold_time"):GetInt(),
						bKeypads.Config.Scanning.AccessDenied.MinimumTime,
						bKeypads.Config.Scanning.AccessDenied.MaximumTime == 0 and ((2^31)-1) or bKeypads.Config.Scanning.AccessDenied.MaximumTime
					)
				end,
				SetValue = function(keypad)
					return keypad:GetDeniedTime()
				end
			},

			{
				Name = "Delay",
				Type = "Int",
				SetValueConVar = function()
					return math.Clamp(GetConVar("bkeypads_denied_initial_delay"):GetInt(), 0, (2^31)-1)
				end,
				SetValue = function(keypad)
					return keypad:GetDeniedDelay()
				end
			},

			{
				Name = "Repeats",
				Type = "Int",
				SetValueConVar = function()
					return math.Clamp(GetConVar("bkeypads_denied_repeats"):GetInt(), 0, bKeypads.Config.Scanning.AccessDenied.MaximumRepeats)
				end,
				SetValue = function(keypad)
					return keypad:GetDeniedRepeats()
				end
			},

			{
				Name = "RepeatDelay",
				Type = "Int",
				SetValueConVar = function()
					return math.Clamp(GetConVar("bkeypads_denied_repeat_delay"):GetInt(), bKeypads.Config.Scanning.AccessDenied.MinimumRepeatDelay, (2^31)-1)
				end,
				SetValue = function(keypad)
					return keypad:GetDeniedRepeatDelay()
				end
			},
		}
	},

	--## Appearance ##--

	{
		Name = "Appearance",
		{
			{
				Name = "BackgroundColor",
				Type = "VectorColor",
				SetValueConVar = function()
					return bKeypads.Permissions:Cached(LocalPlayer(), "keypads/appearance/bg_color") and bKeypads:IntToColor(GetConVar("bkeypads_background_color"):GetInt()) or bKeypads.COLOR.GMODBLUE
				end,
				SetValue = function(keypad)
					return keypad.CustomBackgroundColor or keypad.TargetBackgroundColor or bKeypads.COLOR.GMODBLUE
				end
			},

			{
				Name = "ImageURL",
				Type = "Generic",
				SetValueConVar = function()
					if not bKeypads.Permissions:Cached(LocalPlayer(), "keypads/appearance/custom_img") then return "" end

					local image_url = GetConVar("bkeypads_image_url"):GetString()
					if #image_url > 0 and bKeypads.KeypadImages:VerifyURL(image_url, true) then
						return image_url
					end

					return ""
				end,
				SetValue = function(keypad)
					return keypad:GetImageURL()
				end
			},

			{
				Name = "Slanted",
				Type = "Boolean",
				SetValue = function(keypad)
					return keypad:GetSlanted()
				end
			},
		}
	},

	--## Notifications ##--

	{
		Name = "Notifications",
		{
			{
				Name = "AccessGranted",
				Type = "Boolean",
				ConVar = "bkeypads_granted_notification",
				SetValue = function(keypad)
					return keypad:GetGrantedNotifications()
				end
			},

			{
				Name = "AccessDenied",
				Type = "Boolean",
				ConVar = "bkeypads_denied_notification",
				SetValue = function(keypad)
					return keypad:GetDeniedNotifications()
				end
			},
		}
	},
}

local function KeypadPropertiesPerformLayout(self, w, h)
	DProperties.PerformLayout(self, w, h)

	if self:GetCanvas():GetVBar():IsVisible() then
		self:GetCanvas():SizeToChildren(false, true)
		self:SizeToChildren(false, true)
	end
end

if IsValid(bKeypads_ConVarProperties) then
	bKeypads_ConVarProperties:Remove()
	bKeypads_ConVarProperties = nil
end
local function ConVarPropertiesThink(self)
	-- SUNSET PERF 22/12/2026 : ce panneau n'est jamais retire : il ne se met a jour que s'il vient d'etre dessine
	-- (bKeypads.Properties:Update), plus a chaque image jusqu'a la deconnexion.
	if FrameNumber() - (self.m_iSunsetImage or 0) > 2 then return end
	for _, category in ipairs(displayProps) do
		for _, prop in ipairs(category[1]) do
			if not prop.SetValueConVar and not prop.ConVar then continue end
			local row = self.Props[category.NameRaw or category.Name][prop.NameRaw or prop.Name]
			if prop.SetValueConVar then
				row:SetValue(prop.SetValueConVar())
			else
				local ConVar = GetConVar(prop.ConVar)
				local ConVarValue
				if prop.Type == "Generic" then
					ConVarValue = ConVar:GetString()
				elseif prop.Type == "Boolean" then
					ConVarValue = ConVar:GetBool()
				elseif prop.Type == "Int" then
					ConVarValue = ConVar:GetInt()
				elseif prop.Type == "Float" then
					ConVarValue = ConVar:GetFloat()
				end
				row:SetValue(ConVarValue)
			end
		end
	end
end

function bKeypads.Properties:Update(keypad, use_convars)
	local KeypadProperties = bKeypads.Properties:CreatePropertiesPanel(keypad, use_convars)

	local isInWorldSpace = KeypadProperties:GetParent() == vgui.GetWorldPanel()

	if use_convars then KeypadProperties.m_iSunsetImage = FrameNumber() end
	if not use_convars then
		for _, category in ipairs(displayProps) do
			for _, prop in ipairs(category[1]) do
				local row = KeypadProperties.Props[category.NameRaw or category.Name][prop.NameRaw or prop.Name]
				row:SetValue(prop.SetValue(keypad))
			end
		end
	end

	if isInWorldSpace and not KeypadProperties.m_b3D2D then
		KeypadProperties.m_b3D2D = true

		KeypadProperties:SetMouseInputEnabled(false)
		KeypadProperties:SetKeyboardInputEnabled(false)
		KeypadProperties:SetPaintedManually(true)

		KeypadProperties:SetWide(propertiesW)
		KeypadProperties.PerformLayout = KeypadPropertiesPerformLayout
	end

	return KeypadProperties
end

function bKeypads.Properties:CreatePropertiesPanel(keypad, use_convars)
	if use_convars then
		if IsValid(bKeypads_ConVarProperties) then return bKeypads_ConVarProperties end
	else
		if IsValid(keypad.m_pKeypadProperties) then return keypad.m_pKeypadProperties end
	end

	local KeypadProperties = vgui.Create("DProperties")

	if use_convars then
		bKeypads_ConVarProperties = KeypadProperties
		KeypadProperties.Think = ConVarPropertiesThink
	else
		keypad.m_pKeypadProperties = KeypadProperties
	end

	KeypadProperties:SetMouseInputEnabled(false)
	KeypadProperties:SetKeyboardInputEnabled(false)
	KeypadProperties:SetPaintedManually(true)

	KeypadProperties:SetWide(propertiesW)
	KeypadProperties.PerformLayout = KeypadPropertiesPerformLayout

	KeypadProperties.Props = {}
	for _, category in ipairs(displayProps) do
		KeypadProperties.Props[category.Name] = {}
		for _, prop in ipairs(category[1]) do
			if use_convars and (not prop.SetValueConVar and not prop.ConVar) then continue end

			local options

			if prop.Type == "Float" or prop.Type == "Int" then
				options = {
					min = -math.huge,
					max = math.huge
				}
			end

			local row = KeypadProperties:CreateRow(category.NameRaw or bKeypads.L(category.Name), prop.NameRaw or (bKeypads.L(prop.Name):gsub(":", "")))
			row:Setup(prop.Type, options)

			if prop.Type == "Generic" then
				local function blockChange(self)
					local actualVal
					if use_convars then
						if prop.SetValueConVar then
							actualVal = prop.SetValueConVar()
						else
							actualVal = GetConVar(prop.ConVar):GetString()
						end
					elseif IsValid(keypad) then
						actualVal = prop.SetValue(keypad)
					else
						return
					end
					if self:GetText() ~= actualVal then
						self:SetText(actualVal)
					end
				end

				local DTextEntry = row:Find("DTextEntry")
				DTextEntry:SetUpdateOnType(true)
				DTextEntry.OnValueChange = blockChange
				DTextEntry.OnChange = blockChange
				DTextEntry.OnTextChanged = blockChange
				DTextEntry.OnEnter = blockChange
				DTextEntry.OnFocusChanged = blockChange
				DTextEntry.OnKeyCode = blockChange
				DTextEntry.AllowInput = function() return true end
			elseif prop.Type == "Boolean" then
				row:Find("DCheckBox"):SetMouseInputEnabled(false)
			elseif prop.Type == "VectorColor" then
				row:Find("DButton"):SetMouseInputEnabled(false)
			elseif prop.Type == "Int" then
				local DNumSlider = row:Find("DNumSlider")
				DNumSlider.Slider:SetVisible(false)
				DNumSlider.Scratch:SetMouseInputEnabled(false)
				DNumSlider:SetMouseInputEnabled(false)
				row.Inner.Paint = nil
			end

			KeypadProperties.Props[category.NameRaw or category.Name][prop.NameRaw or prop.Name] = row
		end
	end

	return KeypadProperties
end

function bKeypads.Properties:TrashPropertiesPanel(keypad)
	if IsValid(keypad) and IsValid(keypad.m_pKeypadProperties) then
		keypad.m_pKeypadProperties:Remove()
		keypad.m_pKeypadProperties = nil
	end
end]=])
A("addons/gms_bkeypads/lua/","bkeypads/cl_settings.lua",[=[
local FPSThink, FPSPaint, OptimizingThink

bKeypads.Settings = {}

hook.Add("AddToolMenuTabs", "bKeypads.Spawnmenu.Options", function()
	spawnmenu.AddToolTab("Options", "Options", "icon16/wrench.png")
end)
hook.Add("AddToolMenuCategories", "bKeypads.Spawnmenu.Options", function()
	spawnmenu.AddToolCategory("Options", "Billy's Keypads", "Billy's Keypads")
end)
hook.Add("PopulateToolMenu", "bKeypads.Spawnmenu.Options.Settings", function()
	spawnmenu.AddToolMenuOption("Options", "Billy's Keypads", "bKeypads.Settings", "#bKeypads_Settings", "", "", function(CPanel)
		bKeypads:InjectSmoothScroll(CPanel)
		bKeypads.Settings:BuildCPanel(CPanel)
	end)
end)

function bKeypads.Settings:Init()
	bKeypads.Settings.Registry = {
		["#bKeypads_Setting_Other"] = {
			{
				key = "tooltip_text_size",
				name = "#bKeypads_Setting_TooltipSize",

				type = "number",
				default = 13,
				min = 8,
				max = 24,

				onChange = function(val)
					bKeypads:CreateTooltipFont()
				end,

				postPanel = function(categoryPanel, settingPanel)
					bKeypads:RecursiveTooltip(bKeypads.L"Preview", settingPanel)
				end,
			},

			{
				key = "draw_properties",
				name = "#bKeypads_Setting_DrawKeypadProperties",
				tip = "#bKeypads_Setting_DrawKeypadPropertiesTip",

				type = "boolean",
				default = false
			}
		},

		["#bKeypads_Setting_CustomImages"] = {
			{
				key = "custom_images",
				name = "#bKeypads_Enable",
				tip = "#bKeypads_Setting_CustomImagesTip",

				type = "boolean",
				default = true
			},

			{
				key = "force_imgur",
				name = "#bKeypads_Setting_CustomImages_Imgur",
				tip = "#bKeypads_Setting_CustomImages_ImgurTip",

				type = "boolean",
				default = false
			},
		},

		["#bKeypads_Notifications"] = {
			{
				key = "notification_sounds",
				name = "#bKeypads_Sounds",

				type = "boolean",
				default = true
			},

			{
				key = "notification_time",
				name = "#bKeypads_Setting_NotificationsTime",
				tip = "#bKeypads_Setting_NotificationsTimeTip",

				type = "number",
				default = 3,
				min = 1,
				max = 10,
			},

			{
				key = "notification_max",
				name = "#bKeypads_Setting_NotificationsMax",
				tip = "#bKeypads_Setting_NotificationsMaxTip",

				type = "number",
				default = 4,
				min = 1,
				max = 10,
			},

			{
				key = "notification_text_size",
				name = "#bKeypads_Setting_NotificationsTextSize",

				type = "number",
				default = 18,
				min = 14,
				max = 24,

				onChange = function()
					bKeypads.Notifications:CreateFont()
				end,
			},
		},

		["#bKeypads_Setting_Optimizations"] = {
			{
				key = "optimizations",
				name = "#bKeypads_Setting_Optimizations",
				tip = "#bKeypads_Setting_OptimizationsTip",

				type = "combo",
				default = "auto",
				choices = {
					["auto"] = {
						name = "#bKeypads_Setting_Optimizations_Auto",
						icon = "icon16/wand.png"
					},
					["none"] = {
						name = "#bKeypads_None",
						icon = "icon16/lightning.png"
					},
					["potato"] = {
						name = "#bKeypads_Setting_Optimizations_Potato",
						icon = "icon16/box.png"
					},
				},

				prePanel = function(categoryPanel)
					local FPSPanel = vgui.Create("DPanel", categoryPanel)
					FPSPanel:DockPadding(5, 5, 5, 5)
					FPSPanel.Paint = FPSPaint

					FPSPanel.FPSLabel = vgui.Create("DLabel", FPSPanel)
					FPSPanel.FPSLabel:SetContentAlignment(5)
					FPSPanel.FPSLabel:Dock(TOP)
					FPSPanel.FPSLabel:SetText("FPS: ?")
					FPSPanel.FPSLabel:SetFont("DebugOverlay")
					FPSPanel.FPSLabel:SetTextColor(color_white)
					FPSPanel.FPSLabel.Think = FPSThink

					FPSPanel.OptimizingLabel = vgui.Create("DLabel", FPSPanel)
					FPSPanel.OptimizingLabel:SetContentAlignment(5)
					FPSPanel.OptimizingLabel:Dock(TOP)
					FPSPanel.OptimizingLabel:SetText("Optimizing: ?")
					FPSPanel.OptimizingLabel:SetFont("DebugOverlay")
					FPSPanel.OptimizingLabel:SetTextColor(color_white)
					FPSPanel.OptimizingLabel.Think = OptimizingThink

					categoryPanel:AddItem(FPSPanel)
				end,
			},

			{
				key = "optimizations_fps_threshold",
				name = "#bKeypads_Setting_AutoThreshold",
				tip = "#bKeypads_Setting_AutoThresholdTip",

				type = "number",
				default = 45,
				min = 5,
				max = 100,

				onChange = function(val)
					bKeypads.Performance.FPSThreshold = val
				end,
			},

			{
				key = "optimizations_3d2d_distance",
				name = "#bKeypads_Setting_3D2DDistance",
				tip = "#bKeypads_Setting_3D2DDistanceTip",

				type = "number",
				default = 1000,
				min = 100,
				max = 5000
			},

			{
				key = "optimizations_disable_keycard_textures",
				name = "#bKeypads_Setting_KeycardTextures",
				tip = "#bKeypads_Setting_KeycardTexturesTip",

				type = "boolean",
				default = false,

				onChange = function(disable)
					if disable then
						bKeypads.Keycards.Textures:Reset()
					end
				end,
			},
		},

		["#bKeypads_Setting_Accessibility"] = {
			--[[
			{
				key = "color_blindness",
				name = "#bKeypads_Setting_ColorBlindness",
				tip = "#bKeypads_Setting_ColorBlindnessTip",

				-- TODO
			},
			]]

			{
				key = "pin_input_mode",
				name = "#bKeypads_Setting_PINInputMode",
				tip = "#bKeypads_Setting_PINInputModeTip",
				type = "combo",
				default = "look",
				choices = {
					["look"] = {
						name = "#bKeypads_Look",
						icon = "icon16/eye.png"
					},
					["mouse"] = {
						name = "#bKeypads_Mouse",
						icon = "icon16/mouse.png"
					}
				},
			},

			{
				key = "dyslexia",
				name = "#bKeypads_Setting_Dyslexia",
				tip = "#bKeypads_Setting_DyslexiaTip",
				type = "boolean",
				default = false,

				onChange = function()
					include("bkeypads/cl_fonts.lua")
					RunConsoleCommand("spawnmenu_reload")
				end,

				postPanel = function(categoryPanel, settingPanel, helpPanel)
					bKeypads.RecursiveDyslexia(settingPanel)
					bKeypads.RecursiveDyslexia(helpPanel)
				end,
			},
		},
	}
end
bKeypads.Settings:Init()
bKeypads.Settings.Metadata = {}

bKeypads.Settings.KeyValues = {}
for category, members in pairs(bKeypads.Settings.Registry) do
	for _, setting in ipairs(members) do
		bKeypads.Settings.KeyValues[setting.key] = setting.default
		bKeypads.Settings.Metadata[setting.key] = setting
	end
end

function bKeypads.Settings:Get(key)
	return bKeypads.Settings.KeyValues[key]
end

function bKeypads.Settings:Set(key, val)
	if bKeypads.Settings.Metadata[key] and bKeypads.Settings.Metadata[key].type == "number" then
		bKeypads.Settings.KeyValues[key] = math.Round(val, bKeypads.Settings.Metadata[key].decimals or 0)
	else
		bKeypads.Settings.KeyValues[key] = val
	end
	bKeypads.Settings:Save()
end

function bKeypads.Settings:Save()
	file.Write("bkeypads/settings.json", util.TableToJSON(bKeypads.Settings.KeyValues))
end

function bKeypads.Settings:Load()
	if not file.Exists("bkeypads/settings.json", "DATA") then
		bKeypads.Settings:Save()
	else
		local saved = file.Read("bkeypads/settings.json", "DATA")
		if saved then
			saved = util.JSONToTable(saved)
			if saved then
				table.Merge(bKeypads.Settings.KeyValues, saved)
			end
		end
	end
end
bKeypads.Settings:Load()

do
	local FPSColor = Color(255,255,255)
	function FPSThink(self)
		self.FPSLerp = Lerp(0.05, self.FPSLerp or bKeypads.Performance.FPS, bKeypads.Performance.FPS)
		self:SetText("FPS: " .. math.Round(self.FPSLerp))

		local FPSFrac = bKeypads.Performance.FPSAverage / 120
		FPSColor.r = Lerp(FPSFrac, 255, 0)
		FPSColor.g = Lerp(FPSFrac, 0, 255)
		FPSColor.b = 0
		self:SetTextColor(FPSColor)
	end
	function OptimizingThink(self)
		self:SetText(bKeypads.L("Optimizing"):format(bKeypads.Performance:Optimizing() and bKeypads.L("Yes") or bKeypads.L("No")))
		self:SetTextColor(bKeypads.Performance:Optimizing() and bKeypads.COLOR.RED or bKeypads.COLOR.GREEN)
	end
	function FPSPaint(self, w, h)
		surface.SetDrawColor(0, 0, 0)
		surface.DrawRect(0, 0, w, h)

		self:SetTall(self.FPSLabel:GetTall() + self.OptimizingLabel:GetTall() + 10)
	end

	local function ResetSettings()
		surface.PlaySound("npc/roller/mine/rmine_predetonate.wav")

		bKeypads.STOOL.BlockSpawnmenuClose = true
		Derma_Query("#bKeypads_ResetSettingsAreYouSure", "#bKeypads_ResetSettings", "#bKeypads_Yes", function()

			bKeypads.STOOL.BlockSpawnmenuClose = false

			surface.PlaySound("npc/roller/remote_yes.wav")
			file.Delete("bkeypads/settings.json")

			bKeypads.Settings:Init()
			bKeypads.Settings:Load()

			RunConsoleCommand("spawnmenu_reload")

		end, "#bKeypads_No", function() bKeypads.STOOL.BlockSpawnmenuClose = false end)
	end

	local function recursive_delete(path)
		local fs, ds = file.Find(path .. "/*", "DATA")
		if fs then
			for _, f in ipairs(fs) do
				file.Delete(path .. "/" .. f)
			end
		end
		if ds then
			for _, d in ipairs(ds) do
				recursive_delete(path .. "/" .. d)
			end
		end
	end
	local function ResetAllData()
		surface.PlaySound("npc/roller/mine/rmine_predetonate.wav")

		bKeypads.STOOL.BlockSpawnmenuClose = true
		Derma_Query("#bKeypads_ResetAllDataAreYouSure", "#bKeypads_ResetAllData", "#bKeypads_Yes", function()

			bKeypads.STOOL.BlockSpawnmenuClose = false

			surface.PlaySound("npc/roller/remote_yes.wav")
			recursive_delete("bkeypads")

			bKeypads.Settings:Init()
			bKeypads.Settings:Load()

			-- Reset cvars
			local vdf = file.Read("cfg/client.vdf", "GAME")
			if vdf then
				for cvar in vdf:gmatch("\"(bkeypads_.-)\"") do
					local ConVar = GetConVar(cvar)
					if ConVar then
						ConVar:Revert()
					end
				end
			end

			include("autorun/_bkeypads_load.lua") -- spooky

			RunConsoleCommand("spawnmenu_reload")

		end, "#bKeypads_No", function() bKeypads.STOOL.BlockSpawnmenuClose = false end)
	end

	local function SettingPanelChanged(self, val)
		bKeypads.Settings:Set(self.key, val)
		if (self.settingOnChange) then self.settingOnChange(val) end
	end

	local function ComboBoxChanged(self, _, __, val)
		bKeypads.Settings:Set(self.key, val)
		if (self.settingOnChange) then self.settingOnChange(val) end
	end

	function bKeypads.Settings:BuildCPanel(CPanel)
		bKeypads.Settings.CPanel = CPanel
		CPanel.SettingPanels = {}

		bKeypads:InjectSmoothScroll(CPanel)
		bKeypads:STOOLMatrix(CPanel, false)

		local ResetButton = vgui.Create("DButton", CPanel)
		ResetButton:SetText("#bKeypads_Reset")
		ResetButton:SetIcon("icon16/arrow_refresh.png")
		ResetButton.DoClick = ResetSettings
		CPanel:AddItem(ResetButton)
		CPanel:InvalidateLayout()

		local ResetAllDataButton = vgui.Create("DButton", CPanel)
		ResetAllDataButton:SetText("#bKeypads_ResetAllData")
		ResetAllDataButton:SetIcon("icon16/error.png")
		ResetAllDataButton.DoClick = ResetAllData
		CPanel:AddItem(ResetAllDataButton)
		CPanel:InvalidateLayout()

		timer.Simple(0, function()
			for category, members in pairs(bKeypads.Settings.Registry) do
				local categoryPanel = vgui.Create("DForm", CPanel)
				categoryPanel:SetLabel(category)
				categoryPanel:SetExpanded(true)

				for _, setting in ipairs(members) do
					if setting.prePanel then setting.prePanel(categoryPanel) end

					local settingLabel, settingPanel

					if setting.type == "boolean" then

						local CheckBox = vgui.Create("DCheckBoxLabel", categoryPanel)
						settingPanel = CheckBox

						CheckBox:SetText(setting.name)
						CheckBox:SetChecked(bKeypads.Settings:Get(setting.key))

						CheckBox.OnChange = SettingPanelChanged

					elseif setting.type == "number" then

						setting.decimals = setting.decimals or (setting.default % 1 > 0 and #tostring(setting.default % 1) - 2) or 0

						local NumSlider = vgui.Create("DNumSlider", categoryPanel)
						settingPanel = NumSlider

						NumSlider:SetText(setting.name)
						NumSlider:SetDefaultValue(setting.default)
						if setting.min then NumSlider:SetMin(setting.min) end
						if setting.max then NumSlider:SetMax(setting.max) end
						NumSlider:SetDecimals(setting.decimals)
						NumSlider:SetValue(bKeypads.Settings:Get(setting.key))

						NumSlider.OnValueChanged = SettingPanelChanged

					elseif setting.type == "combo" then

						settingLabel = vgui.Create("DLabel", categoryPanel)
						settingLabel:SetText(setting.name)

						local ComboBox = vgui.Create("DComboBox", categoryPanel)
						settingPanel = ComboBox

						ComboBox:SetMinimumSize(nil, 25)

						local selected = bKeypads.Settings:Get(setting.key)
						for key, choice in pairs(setting.choices) do
							ComboBox:AddChoice(choice.name, key, selected == key, choice.icon)
						end

						ComboBox.OnSelect = ComboBoxChanged

					end

					if settingPanel.SetDark then settingPanel:SetDark(true) end
					settingPanel.key = setting.key
					settingPanel.settingOnChange = setting.onChange

					if IsValid(settingLabel) then
						settingLabel:SetDark(true)
						settingPanel:Dock(FILL)
						categoryPanel:AddItem(settingLabel, settingPanel)

						settingLabel:SetTall(25)
					else
						categoryPanel:AddItem(settingPanel)
					end
					local helpPanel
					if setting.tip then
						helpPanel = categoryPanel:Help(setting.tip)
						helpPanel:DockMargin(0, 0, 0, 0)
					end
					if setting.postPanel then setting.postPanel(categoryPanel, settingPanel, helpPanel) end

					CPanel.SettingPanels[setting.key] = settingPanel
				end

				CPanel:AddItem(categoryPanel)
			end

			local padding = vgui.Create("DPanel", CPanel)
			padding.Paint = nil
			padding:SetTall(10)
			CPanel:AddItem(padding)

			hook.Run("bKeypads.BuildCPanel", CPanel)
		end)
	end
end]=])
A("addons/gms_bkeypads/lua/","bkeypads/cl_tutorial.lua",[=[
local L = bKeypads.L

local developer = GetConVar("developer")
local gmod_language

if bKeypads.Tutorial and IsValid(bKeypads.Tutorial.Menu) then
	bKeypads.Tutorial.Menu:Close()
end

bKeypads.Tutorial = {}

--## CONSTANTS ##--

local GRADIENT = Material("bkeypads/darken_gradient.png")
local GRADIENT_LIGHT = Material("bkeypads/darken_gradient_light.png")
local GRADIENT_LARGE = Material("bkeypads/darken_gradient_large.png")
local GRADIENT_LIGHT_LARGE = Material("bkeypads/darken_gradient_light_large.png")

local playerModels = {
	"models/player/Group01/Female_01.mdl",
	"models/player/Group01/Female_02.mdl",
	"models/player/Group01/Female_03.mdl",
	"models/player/Group01/Female_04.mdl",
	"models/player/Group01/Female_06.mdl",
	"models/player/group01/male_01.mdl",
	"models/player/Group01/Male_02.mdl",
	"models/player/Group01/male_03.mdl",
	"models/player/Group01/Male_04.mdl",
	"models/player/Group01/Male_05.mdl",
	"models/player/Group01/Male_06.mdl",
	"models/player/Group01/Male_07.mdl",
	"models/player/Group01/Male_08.mdl",
	"models/player/Group01/Male_09.mdl"
}

local matToolgunTrace = Material("effects/tool_tracer")

local DRAW_MODEL_BITMASK_BOTH_1 = bit.bor(STUDIO_TWOPASS, STUDIO_RENDER)
local DRAW_MODEL_BITMASK_BOTH_2 = bit.bor(STUDIO_TWOPASS, STUDIO_RENDER, STUDIO_TRANSPARENCY)

--## SCENE DATA ##--

local activeScene
local activeFrame
local sceneStart
local sceneFrame
local sceneFrameStart
local sceneFrameMasterSequence
local sceneFrameTimeDelta
local sceneFramePrevFrameTimestamp
local sceneFrameObjects
local sceneFrameCaptionOverride
local sceneAdvanceFrame
local sceneCenter
local sceneTransitioning
local circleCamLastFrame
local circleCamLag

bKeypads.Tutorial.Shortcuts = {}
hook.Add("bKeypads.TutorialScenes", "bKeypads.Tutorial.Shortcuts", function()
	for _, category in ipairs(bKeypads.Tutorial.Categories) do
		if not category.Scenes then continue end
		for _, scene in ipairs(category.Scenes) do
			if istable(scene) and scene.Shortcut then
				bKeypads.Tutorial.Shortcuts[scene.Shortcut] = scene
			end
		end
	end
end)

local function InterpolateLanguageStrings(str, second_pass)
	local i = 1
	while true do
		local startPos, endPos = str:find("%%.-%%", i)
		if not startPos then break end
		str = str:sub(1, startPos - 1) .. (second_pass and bKeypads.L(str:sub(startPos + 1, endPos - 1)) or InterpolateLanguageStrings(bKeypads.L(str:sub(startPos + 1, endPos - 1)), true)) .. str:sub(endPos + 1)
		i = endPos + 1
	end
	return str
end

function bKeypads.Tutorial:GetSceneObject(objName)
	return sceneFrameObjects and sceneFrameObjects[objName] or NULL
end

--## SCENE RENDERING ##--

local sceneRT
local sceneRTMat

local sceneRTTransition
local sceneRTTransitionMat

local function createSceneRT()
	sceneRT = GetRenderTargetEx("bKeypads_Tutorial_SceneRT_" .. ScrW() .. "x" .. ScrH(), ScrW(), ScrH(), RT_SIZE_DEFAULT, MATERIAL_RT_DEPTH_SHARED, bit.bor(512, 32768, 16, 4, 8, 8192), CREATERENDERTARGETFLAGS_HDR, IMAGE_FORMAT_BGRA8888)

	sceneRTMat = CreateMaterial("bKeypads_Tutorial_SceneRT", "UnlitGeneric", {
		["$translucent"] = 1,
		["$vertexalpha"] = 1,
	})

	sceneRTMat:SetTexture("$basetexture", sceneRT:GetName())
	sceneRTMat:Recompute()

	sceneRTTransition = GetRenderTargetEx("bKeypads_Tutorial_SceneRT_Transition_" .. ScrW() .. "x" .. ScrH(), ScrW(), ScrH(), RT_SIZE_DEFAULT, MATERIAL_RT_DEPTH_SHARED, bit.bor(512, 32768, 16, 4, 8, 8192), CREATERENDERTARGETFLAGS_HDR, IMAGE_FORMAT_BGRA8888)

	sceneRTTransitionMat = CreateMaterial("bKeypads_Tutorial_SceneRT_Transition", "UnlitGeneric", {
		["$translucent"] = 1,
		["$vertexalpha"] = 1,
	})

	sceneRTTransitionMat:SetTexture("$basetexture", sceneRTTransition:GetName())
	sceneRTTransitionMat:Recompute()

	bKeypads.Tutorial.SCENE_RT = sceneRT
end
local function initSceneRT()
	hook.Add("OnScreenSizeChanged", "bKeypads.Tutorial.SceneRT", createSceneRT) createSceneRT()
end

local function DrawToolgunTracer(Life, StartPos, EndPos)
	local Alpha = 255 * (1 - Life)
	if Alpha < 1 then return end

	render.SetMaterial(matToolgunTrace)
	local texcoord = math.Rand(0, 1)

	local norm = (StartPos - EndPos) * Life
	local Length = norm:Length()

	for i = 1, 3 do
		render.DrawBeam(StartPos - norm, EndPos, 8, texcoord, texcoord + Length / 128, color_white)
	end

	render.DrawBeam(StartPos, EndPos, 8, texcoord, texcoord + ((StartPos - EndPos):Length() / 128), Color(255, 255, 255, 128 * (1 - Life)))

	Life = Life + FrameTime() * 4
	return Life
end

local function DrawModel(ent)
	if ent:GetRenderGroup() == RENDERGROUP_BOTH then
		ent:DrawModel(DRAW_MODEL_BITMASK_BOTH_1)
		ent:DrawModel(DRAW_MODEL_BITMASK_BOTH_2)
	else
		ent:DrawModel()
	end
end

-- Stupid hack to render halos in the correct 3D context
bKeypads_cam_Start3D = bKeypads_cam_Start3D or cam.Start3D
bKeypads_cam_End3D = bKeypads_cam_End3D or cam.End3D
local function noop() end

-- Stupid hack to render 3D2D UI on entities correctly
local sceneX, sceneY
local cam_Start3D2D, cam_End3D2D do
	local scene3D2DMatrix, scene3D2DVec = Matrix(), Vector()
	local scene3D2DPushed = false
	function cam_Start3D2D(pos, ang, scale)
		if not sceneX or not sceneY then
			scene3D2DPushed = false
			cam.Start3D2D(pos, ang, scale)
		else
			local translation = Vector(pos)
			translation:Add(ang:Forward() * (-sceneX * scale))
			translation:Add(ang:Right() * (-sceneY * scale))
			translation:Sub(ang:Up())

			scene3D2DMatrix:SetAngles(ang)
			scene3D2DMatrix:SetTranslation(translation)

			scene3D2DVec:SetUnpacked(scale, -scale, 1)
			scene3D2DMatrix:SetScale(scene3D2DVec)

			cam.PushModelMatrix(scene3D2DMatrix, true)

			scene3D2DPushed = true
		end
	end
	function cam_End3D2D()
		if scene3D2DPushed then
			cam.PopModelMatrix()
		else
			cam.End3D2D()
		end
	end
end

-- Stupid hack to clip 3D2D UI properly
local function clip_Scissor2D(self, w, h)
	bKeypads.clip:Scissor2D(w, h, self.ClipX, self.ClipY, self.ClipZ)
end

-- Hack to render sprites properly
bKeypads_Tutorial_EyePos = bKeypads_Tutorial_EyePos or EyePos
bKeypads_Tutorial_EyeAngles = bKeypads_Tutorial_EyeAngles or EyeAngles

local camPos, camAng
local function EyePos_Hack()
	return camPos or bKeypads_Tutorial_EyePos()
end
local function EyeAngles_Hack()
	return camAng or bKeypads_Tutorial_EyeAngles()
end

-- Dumb easing function for walking
local function walkEase(x)
	return x == 1 and 1 or 1 - (2 ^ (-20 * x))
end

if bKeypads_Tutorial_SceneObjects then for _, ent in pairs(bKeypads_Tutorial_SceneObjects) do if IsValid(ent) then ent:Remove() end end end
bKeypads_Tutorial_SceneObjects = nil
-- lua_run_cl for _, v in ipairs(ents.GetAll()) do if v:EntIndex() == -1 then v:Remove() end end

if bKeypads_Tutorial_ScenePanels then for _, ent in pairs(bKeypads_Tutorial_ScenePanels) do if IsValid(ent) then ent:Remove() end end end
bKeypads_Tutorial_ScenePanels = nil

function bKeypads.Tutorial:ClearScene()
	if sceneFrameObjects then
		for _, ent in ipairs(sceneFrameObjects) do
			if IsValid(ent) then
				ent:Remove()
			end
			if ent.Particles and ent.Particles:IsValid() then
				ent.Particles:StopEmissionAndDestroyImmediately()
			end
		end
	end
	if sceneFramePanels then
		for _, pnl in ipairs(sceneFramePanels) do
			if IsValid(pnl) then
				pnl:Remove()
			end
		end
	end
end

function bKeypads.Tutorial:SetupScene(scene)
	if not scene.Frames or not scene.Frames[1] then return end

	if initSceneRT then
		initSceneRT()
		initSceneRT = nil
	end

	activeScene = scene
	activeFrame = scene.Frames[1]
	sceneStart = CurTime()
	sceneTransitioning = nil
	sceneFrameStart = nil
	sceneFramePrevFrameTimestamp = CurTime()
	sceneFrame = 1
	sceneCenter, sceneMins, sceneMaxs = Vector(), Vector(), Vector()
	sceneFrameMasterSequence = nil
	sceneAdvanceFrame = nil
	sceneFrameCaptionOverride = nil
	circleCamLastFrame = nil
	circleCamLag = 0
	sceneX, sceneY = nil, nil

	bKeypads.Tutorial:SetupFrame(activeFrame)
end

function bKeypads.Tutorial:StopScene()
	bKeypads.Tutorial:ClearScene()

	bKeypads.Tutorial.Menu.Scene.ActiveScene = nil
	bKeypads.Tutorial.Menu.Scene.m_tTVAnimation = nil

	activeScene = nil
	activeFrame = nil
	sceneStart = nil
	sceneTransitioning = nil
	sceneFrameStart = nil
	sceneFrame = nil
	sceneCenter, sceneMins, sceneMaxs = nil, nil, nil
	sceneFrameMasterSequence = nil
	sceneFrameTimeDelta = nil
	sceneFramePrevFrameTimestamp = nil
	sceneAdvanceFrame = nil
	sceneFrameObjects = nil
	sceneFramePanels = nil
	sceneFrameCaptionOverride = nil
	bKeypads_Tutorial_SceneObjects = nil
	bKeypads_Tutorial_ScenePanels = nil
	circleCamLastFrame = nil
	circleCamLag = nil
	sceneX, sceneY = nil, nil

	EyePos = bKeypads_Tutorial_EyePos
	EyeAngles = bKeypads_Tutorial_EyeAngles
end

function bKeypads.Tutorial:SetupFrame(frame)
	bKeypads.Tutorial:ClearScene()

	sceneCenter, sceneMins, sceneMaxs = Vector(), Vector(), Vector()

	sceneFrameMasterSequence = nil

	sceneFrameCaptionOverride = nil

	sceneFrameObjects = {}
	bKeypads_Tutorial_SceneObjects = sceneFrameObjects

	sceneFramePanels = {}
	bKeypads_Tutorial_ScenePanels = sceneFramePanels

	if frame.Panels then
		for _, pnlObj in ipairs(frame.Panels) do
			local pnl
			if isstring(pnlObj[1]) then
				pnl = vgui.Create(pnlObj[1], bKeypads.Tutorial.Menu.Scene)
			elseif isfunction(pnlObj[1]) then
				pnl = pnlObj[1](bKeypads.Tutorial.Menu.Scene)
			end

			if not IsValid(pnl) or not ispanel(pnl) then
				ErrorNoHalt("Failed to create panel \"" .. tostring(pnlObj[1]) .. "\"!\n")
				continue
			end

			table.insert(sceneFramePanels, pnl)

			if not pnlObj.SuppressFade then
				pnl:SetAlpha(0)
				pnl.bKeypads_FadeAlpha = true
			end

			if isfunction(pnlObj[2]) then pnlObj[2](pnl, bKeypads.Tutorial.Menu.Scene:GetWide(), bKeypads.Tutorial.Menu.Scene:GetTall()) end
		end
	end

	if frame.Objects then
		for _, obj in ipairs(frame.Objects) do
			local ent
			local isClientsideSENT
			if obj.Class == "Player" then

				ent = ClientsideModel(playerModels[math.random(1, #playerModels)], RENDERGROUP_OPAQUE)
				ent:UseClientSideAnimation()
				ent:ResetSequenceInfo()

				if developer:GetInt() >= 2 then
					for id, sequence in SortedPairsByValue(ent:GetSequenceList()) do
						print(id, sequence)
					end
					print(ent:GetModel())
				end

				if obj.Weapon then
					ent.m_sWeapon = obj.Weapon

					ent.Weapon = ClientsideModel(obj.Weapon, RENDERGROUP_OPAQUE)
					ent.Weapon:SetMoveType(MOVETYPE_NONE)
					ent.Weapon:SetParent(ent, ent:LookupAttachment("anim_attachment_RH"))
					ent.Weapon:AddEffects(bit.bor(EF_BONEMERGE, EF_BONEMERGE_FASTCULL, EF_PARENT_ANIMATES))
					ent.Weapon:SetNoDraw(true)
					ent.Weapon:SetOwner(ent)
					ent.Weapon:SetSolid(SOLID_NONE)
					ent.Weapon:Spawn()
					ent.Weapon:Activate()

					if obj.HoldType then
						ent.HoldType = obj.HoldType
					end

					table.insert(sceneFrameObjects, ent.Weapon)
				end

			elseif obj.Class == "prop_physics" then
				ent = ents.CreateClientProp(obj.Model, RENDERGROUP_OPAQUE)
			else
				ent = ents.CreateClientside(obj.Class)
				isClientsideSENT = true
			end

			if not IsValid(ent) then
				ErrorNoHalt("Failed to create \"" .. obj.Class .. "\" (" .. tostring(ent) .. ") clientside!\n")
				continue
			end

			ent.bKeypads_Tutorial = true

			ent.FrameObject = obj

			ent:SetPredictable(false)
			ent:SetLOD(0)
			ent:SetNoDraw(true)

			if obj.Sequence then
				ent.Sequence = obj.Sequence
				if obj.MasterSequence then
					ent.MasterSequence = true
					sceneFrameMasterSequence = {
						ent = ent,
						Sequence = ent.MasterSequence
					}
				end
			end

			if ent.MasterSequence then
				table.insert(sceneFrameObjects, 1, ent)
			else
				table.insert(sceneFrameObjects, ent)
			end
			if obj.ID then
				sceneFrameObjects[obj.ID] = ent
			end

			if obj.Class ~= "prop_physics" and obj.Model then
				ent:SetModel(obj.Model)
			end

			if obj.Material then
				ent:SetMaterial(obj.Material)
			end

			if obj.Class ~= "Player" then
				local phys = ent:GetPhysicsObject()
				if IsValid(phys) then
					phys:EnableMotion(false)
				end
				ent:SetMoveType(MOVETYPE_NONE)
			end

			ent.OriginPos = ent:GetPos()

			ent:Spawn()

			local mins, maxs
			for i = 1, 3 do
				if i == 1 then
					mins, maxs = ent:GetModelBounds()
				elseif i == 2 then
					mins, maxs = ent:GetCollisionBounds()
				elseif i == 3 then
					mins, maxs = ent:GetRenderBounds()
				end
				if mins and maxs then break end
			end
			if mins and maxs then
				if obj.Class == "Player" then mins.z = 0 end

				local center = (maxs + mins) / 2
				center.z = mins.z
				ent:SetPos(ent:GetPos() - ent:LocalToWorld(center))
			end

			if obj.Translate then
				ent:SetPos(ent:GetPos() + obj.Translate)
			end
			if obj.Angle then
				ent:SetAngles(obj.Angle)
			end

			if obj.Class == "Player" then
				if ent.HoldType then
					ent:ResetSequence("walk_" .. ent.HoldType)
				else
					local seq = ent:SelectWeightedSequence(ACT_WALK)
					ent:ResetSequence(seq ~= -1 and seq or "walk_all")
				end
			end

			if isClientsideSENT then
				ent.Start3D2D = cam_Start3D2D
				ent.End3D2D = cam_End3D2D
				ent.Scissor2D = clip_Scissor2D
				ent.m_ForceSupressEngineLighting = true
				if ent.TutorialInitialize then
					ent:TutorialInitialize()
				end

				if obj.NetworkVars then
					for key, val in pairs(obj.NetworkVars) do
						assert(isfunction(ent["Set" .. key]), "NetworkVar setter \"" .. tostring(key) .. "\" does not exist!")
						ent["Set" .. key](ent, val)
					end
				end
			end
		end
	end
end

local circleVec = Vector()
function bKeypads.Tutorial:RenderScene(x, y, w, h, paused)
	if not bKeypads or not bKeypads.Tutorial or not IsValid(bKeypads.Tutorial.Menu) or not bKeypads.Tutorial.Menu:IsVisible() then return end

	local activeScene = bKeypads.Tutorial.Menu.Scene.ActiveScene
	if not activeScene or not activeScene.Frames then return end

	sceneX, sceneY = x, y

	local activeFrame = bKeypads.Tutorial.Menu.Scene.ActiveScene.Frames[sceneFrame]
	if not activeFrame then bKeypads.Tutorial:StopScene() return end

	sceneFrameTimeDelta = (CurTime() - sceneFramePrevFrameTimestamp)
	sceneFramePrevFrameTimestamp = CurTime()

	if paused or not sceneFrameStart then
		sceneFrameStart = CurTime()
	end

	local FOV = activeFrame.FOV or 110
	local CameraFocus = sceneCenter
	if activeFrame.CameraFocus and IsValid(sceneFrameObjects[activeFrame.CameraFocus]) then
		CameraFocus = sceneFrameObjects[activeFrame.CameraFocus]:WorldSpaceCenter()
	end

	local frameDelta = CurTime() - (sceneFrameStart or CurTime())
	local sceneDelta = CurTime() - (sceneStart or CurTime())

	local circleCamDelta
	if activeFrame.CircularCam == false or activeScene.CircularCam == false or not activeFrame.Objects or #activeFrame.Objects == 0 then
		circleCamLag = circleCamLag + (CurTime() - (circleCamLastFrame or CurTime()))
		if activeFrame.CameraFocus and IsValid(sceneFrameObjects[activeFrame.CameraFocus]) then
			circleCamDelta = 0
		else
			circleCamDelta = activeFrame.CircularCamFactor or 0
		end
	else
		circleCamDelta = (CurTime() - (sceneStart or CurTime())) - circleCamLag
	end
	circleCamLastFrame = CurTime()

	local timeStep = ((circleCamDelta / 8) % 2) * math.pi
	circleVec.x = math.sin(timeStep)
	circleVec.y = math.cos(timeStep)

	local sceneSizeX, sceneSizeY, sceneSizeZ = sceneMaxs.x - sceneMins.x, sceneMaxs.y - sceneMins.y, sceneMaxs.z - sceneMins.z

	local sceneTranslation = activeFrame.SceneTranslate or activeScene.SceneTranslate
	if sceneTranslation then sceneSizeX, sceneSizeY, sceneSizeZ = sceneSizeX + sceneTranslation.x, sceneSizeY + sceneTranslation.y, sceneSizeZ + sceneTranslation.z end

	local camDist = (math.max(sceneSizeX, sceneSizeY, sceneSizeZ)) * (1 + (1 / math.tan(math.rad(FOV / 2))))

	local camFocalPoint = Vector(CameraFocus)
	camFocalPoint:Sub(camDist * circleVec)
	camFocalPoint.z = sceneCenter.z

	local camTranslate = activeFrame.CameraTranslate or activeScene.CameraTranslate
	if camTranslate then
		camFocalPoint:Add(camTranslate)
	end

	local lookAt = Vector(CameraFocus)
	lookAt.z = sceneCenter.z

	local camPos = Vector(camFocalPoint)
	if not activeScene.CameraCenterZ then
		camPos.z = camPos.z * 1.1
		lookAt.z = lookAt.z * 0.9
	end

	local shootPos
	local shootVec

	local RTWidth, RTHeight = sceneRT:Width(), sceneRT:Height()
	local RTViewportX, RTViewportY = (RTWidth - w) / 2, (RTHeight - h) / 2

	cam.Start3D = bKeypads_cam_Start3D
	cam.End3D = bKeypads_cam_End3D

	render.PushRenderTarget(sceneRT)

	render.SetWriteDepthToDestAlpha(false)
	render.OverrideAlphaWriteEnable(true, true)
	render.OverrideDepthEnable(true, true)

	-- TODO faceid for keypad owner PIN for everyone else

	render.Clear(bKeypads.COLOR.GMODBLUE.r, bKeypads.COLOR.GMODBLUE.g, bKeypads.COLOR.GMODBLUE.b, 255, true, false)

	local _ScrW, _ScrH = ScrW(), ScrH()
	render.SetViewPort(RTViewportX, RTViewportY, w, h)

	cam.Start2D()
		surface.SetDrawColor(255, 255, 255)
		surface.SetMaterial(GRADIENT_LIGHT_LARGE)
		surface.DrawTexturedRect(0, 0, ScrW(), ScrH())

		render.ClearDepth()
	cam.End2D()

	render.OverrideAlphaWriteEnable(false)
	render.OverrideDepthEnable(false)

	if activeScene.CameraPos or activeFrame.CameraPos then
		camPos = activeScene.CameraPos or activeFrame.CameraPos
	end

	if activeScene.CameraAngle or activeFrame.CameraAngle then
		camAng = activeScene.CameraAngle or activeFrame.CameraAngle
	else
		camAng = (lookAt - camFocalPoint):Angle()
	end

	EyePos = EyePos_Hack
	EyeAngles = EyeAngles_Hack

	cam.Start3D(camPos, camAng, FOV, 0, 0, RTWidth, RTHeight, 1, 99999999999)

	--render.SetColorMaterialIgnoreZ()
	--render.DrawBox(vector_origin, angle_zero, sceneMins, sceneMaxs, Color(255,0,0), false)

		render.SuppressEngineLighting(true)
		render.SetLightingOrigin(vector_origin)
		render.ResetModelLighting(1, 1, 1)
		render.SetColorModulation(1, 1, 1)
		render.SetAmbientLight(1, 1, 1)

			local rayEnts
			local rayEntsDict
			if activeFrame.Raycast and IsValid(sceneFrameObjects["PLAYER"]) then
				local ply = sceneFrameObjects["PLAYER"]
				local eyes = ply:LookupAttachment("eyes")
				if eyes ~= -1 then
					local aim_pitch, aim_yaw = ply:LookupPoseParameter("aim_pitch"), ply:LookupPoseParameter("aim_yaw")
					if aim_pitch ~= -1 and aim_yaw ~= -1 then
						local pMins, pMaxs = ply:GetPoseParameterRange(aim_pitch)
						local aim_pitch = math.Remap(ply:GetPoseParameter("aim_pitch"), 0, 1, pMins, pMaxs)

						local yMins, yMaxs = ply:GetPoseParameterRange(aim_yaw)
						local aim_yaw = math.Remap(ply:GetPoseParameter("aim_yaw"), 0, 1, yMins, yMaxs)

						local eyeAngles = Angle(aim_pitch, aim_yaw, 0)

						shootPos = ply:GetAttachment(eyes).Pos
						shootVec = eyeAngles:Forward()

						rayEnts, rayEntsDict = {}, {}
						for _, ent in ipairs(ents.FindAlongRay(shootPos, shootPos + (shootVec * (sceneFrameObjects.RaycastDist or 256)), vector_origin, vector_origin)) do
							if ent.bKeypads_Tutorial and ent ~= ply and ent:GetParent() ~= ply then
								table.insert(rayEnts, ent)
								rayEntsDict[ent] = true
							end
						end
					end
				end
			end

			local shootToolgunAt
			local shootToolgunFrom

			local halos, linkingBeams

			local masterSequenceAdvance
			for _, ent in ipairs(sceneFrameObjects) do
				if ent.bKeypad then ent.ClipX, ent.ClipY, ent.ClipZ = sceneX, sceneY, 1 end

				ent.SingularRef = { ent }

				if ent.Sequence then
					if not ent.m_iCurrentSequence then
						ent.m_iCurrentSequence = 1
					end

					local curSequence = ent.Sequence[ent.m_iCurrentSequence]
					if curSequence then
						if curSequence.Halo then
							halos = halos or {}
							curSequence.Halo.Ents = ent.SingularRef
							table.insert(halos, curSequence.Halo)
						end
						if curSequence.DrawLinkingBeam then
							linkingBeams = linkingBeams or {}
							table.insert(linkingBeams, curSequence.DrawLinkingBeam)
						end
					end

					if paused then goto drawEnt end

					if masterSequenceAdvance or (ent.m_iSequenceEnd and CurTime() >= ent.m_iSequenceEnd) then
						ent.m_iSequenceEnd = nil
						ent.m_iCurrentSequence = ent.m_iCurrentSequence + 1
						ent.m_bSequencePlaying = false
						if ent.MasterSequence then
							masterSequenceAdvance = true
						end

						curSequence = ent.Sequence[ent.m_iCurrentSequence]
					end

					if curSequence then
						if curSequence.Caption then
							sceneFrameCaptionOverride = curSequence.Caption
						elseif curSequence.Caption == false then
							sceneFrameCaptionOverride = nil
						end

						local seq = -1
						--local layeredSeq = -1
						if isstring(curSequence[1]) then
							local startPos, endPos = curSequence[1]:find("%%HOLDTYPE%%")
							if startPos and endPos then
								seq = ent:LookupSequence(curSequence[1]:sub(1, startPos - 1) .. (ent.HoldType or "all") .. curSequence[1]:sub(endPos + 1))
							else
								seq = ent:LookupSequence(curSequence[1])
							end
						end

						if not ent.m_bSequencePlaying then
							ent.OriginPos = ent:GetPos()
							ent.m_bSequencePlaying = true
							ent.m_iSequenceStart = CurTime()
							ent.m_aLookAng = nil
							ent.m_fAimPitch = nil
							ent.m_fAimYaw = nil
							ent.m_fHeadPitch = nil
							ent.m_fHeadYaw = nil

							if seq ~= -1 then
								ent:SetSequence(seq)
								ent:SetCycle(0)
							end

							if curSequence.WalkTo then ent:SetCycle(0) end
							--if layeredSeq ~= -1 then
							--	ent:SetLayerSequence(0, layeredSeq)
							--	ent:SetLayerPlaybackRate(0, 1)
							--	ent:SetLayerCycle(0, 0)
							--	ent:SetLayerWeight(0, 1)
							--end

							if curSequence.Duration then
								ent.m_iSequenceEnd = CurTime() + curSequence.Duration
							end

							if isfunction(curSequence[1]) then
								curSequence[1](ent)
							end

							if curSequence.ShootToolgun and IsValid(ent.Weapon) then
								local shootAt = sceneFrameObjects[curSequence.ShootToolgun]
								if IsValid(shootAt) then
									surface.PlaySound("weapons/airboat/airboat_gun_lastshot1.wav")
								end
							end

							if curSequence.Weapon == false then
								surface.PlaySound("npc/combine_soldier/gear5.wav")
								if IsValid(ent.Weapon) then
									table.RemoveByValue(sceneFrameObjects, ent.Weapon)
									ent.Weapon:Remove()
								end
								ent.HoldType = nil
								if seq == -1 then
									local seq = ent:SelectWeightedSequence(ACT_WALK)
									ent:ResetSequence(seq ~= -1 and seq or "walk_all")
								end
							end
						end

						if curSequence.ShootToolgun then
							--layeredSeq = ent:SelectWeightedSequence(ACT_HL2MP_GESTURE_RANGE_ATTACK_REVOLVER)

							local shootAt = sceneFrameObjects[curSequence.ShootToolgun]
							if IsValid(shootAt) and (not ent.Weapon.m_iToolgunTracerLife or ent.Weapon.m_iToolgunTracerLife < 1) then
								shootToolgunFrom = ent.Weapon
								shootToolgunAt = shootAt
							end
						elseif IsValid(ent.Weapon) then
							ent.Weapon.m_iToolgunTracerLife = nil
						end

						if curSequence.WalkTo then
							local walkDir = (curSequence.WalkTo - ent:GetPos())
							local walkLength = walkDir:Length()

							if not curSequence.WalkLength then curSequence.WalkLength = (curSequence.WalkTo - ent.OriginPos):Length() end
							local progress = walkLength / curSequence.WalkLength

							if progress - 0.01 <= 0 then
								ent.m_iCurrentSequence = ent.m_iCurrentSequence + 1
								ent.m_bSequencePlaying = false

								if ent.MasterSequence then
									masterSequenceAdvance = true
								end
							else
								walkDir:Normalize()

								local walkSpeed = walkDir * walkEase(progress)
								ent:SetPoseParameter("move_x", walkSpeed.x)
								ent:SetPoseParameter("move_y", walkSpeed.y)
								ent:InvalidateBoneCache()

								walkDir:Mul(ent:GetSequenceGroundSpeed(ent:GetSequence()) * sceneFrameTimeDelta)
								walkDir:Add(ent:GetPos())
								ent:SetPos(walkDir)
							end
						else
							local from, to = ent:GetPoseParameterRange(ent:LookupPoseParameter("move_x"))
							if from and to then ent:SetPoseParameter("move_x", math.Remap(ent:GetPoseParameter("move_x"), 0, 1, from, to) * .95) end
							local from, to = ent:GetPoseParameterRange(ent:LookupPoseParameter("move_y"))
							if from and to then ent:SetPoseParameter("move_y", math.Remap(ent:GetPoseParameter("move_y"), 0, 1, from, to) * .95) end
							ent:InvalidateBoneCache()
						end

						if curSequence.LookAt then
							local eyes = ent:LookupAttachment("eyes")
							if eyes ~= -1 then
								local shootPos = ent:GetAttachment(eyes).Pos

								local lookEnt = sceneFrameObjects[curSequence.LookAt]
								if IsValid(lookEnt) then
									local lookFrac = curSequence.Duration and bKeypads.ease.InOutCubic(math.TimeFraction(ent.m_iSequenceStart, ent.m_iSequenceStart + curSequence.Duration, CurTime())) or 1

									if not ent.m_aLookAng then
										ent.m_aLookAng = ent:GetAngles()
									end

									local lookAng = (lookEnt:GetPos() - shootPos):Angle()
									lookAng:Normalize()

									local aim_pitch, aim_yaw = lookAng.p, lookAng.y
									lookAng.r = 0
									lookAng.p = 0

									if not ent.m_fAimPitch then
										local aim_pitch = ent:LookupPoseParameter("aim_pitch")
										if aim_pitch ~= -1 then
											local pMins, pMaxs = ent:GetPoseParameterRange(aim_pitch)
											ent.m_fAimPitch = math.Remap(ent:GetPoseParameter("aim_pitch"), 0, 1, pMins, pMaxs)
										end
									end
									if ent.m_fAimPitch then ent:SetPoseParameter("aim_pitch", Lerp(lookFrac, ent.m_fAimPitch, aim_pitch)) end

									if not ent.m_fAimYaw then
										local aim_yaw = ent:LookupPoseParameter("aim_yaw")
										if aim_yaw ~= -1 then
											local yMins, yMaxs = ent:GetPoseParameterRange(aim_yaw)
											ent.m_fAimYaw = math.Remap(ent:GetPoseParameter("aim_yaw"), 0, 1, yMins, yMaxs)
										end
									end
									if ent.m_fAimYaw then ent:SetPoseParameter("aim_yaw", Lerp(lookFrac, ent.m_fAimYaw, aim_yaw)) end

									local head_pitch = ent:LookupPoseParameter("head_pitch")
									if head_pitch ~= -1 then
										local pMins, pMaxs = ent:GetPoseParameterRange(head_pitch)
										if not ent.m_fHeadPitch then
											ent.m_fHeadPitch = math.Remap(ent:GetPoseParameter("head_pitch"), 0, 1, pMins, pMaxs)
										end
										ent:SetPoseParameter("head_pitch", Lerp(lookFrac, ent.m_fHeadPitch, math.Clamp(aim_pitch, pMins, pMaxs)))
									end

									local head_yaw = ent:LookupPoseParameter("head_yaw")
									if head_yaw ~= -1 then
										local yMins, yMaxs = ent:GetPoseParameterRange(head_yaw)
										if not ent.m_fHeadYaw then
											ent.m_fHeadYaw = math.Remap(ent:GetPoseParameter("head_yaw"), 0, 1, yMins, yMaxs)
										end
										ent:SetPoseParameter("head_yaw", Lerp(lookFrac, ent.m_fHeadYaw, math.Clamp(aim_yaw, yMins, yMaxs)))
									end

									ent:InvalidateBoneCache()
								end
							end
						end

					elseif (sceneFrameMasterSequence == nil or ent.MasterSequence) and ent.m_iCurrentSequence >= #ent.Sequence then
						sceneAdvanceFrame = true
					end
				end

				::drawEnt::
				if not ent.AutomaticFrameAdvance then
					ent:FrameAdvance()
				end

				DrawModel(ent)

				if IsValid(ent.Weapon) then
					DrawModel(ent.Weapon)
				end

				if ent.Particles and ent.Particles:IsValid() then
					ent.Particles:Render()
				end

				if (not ent.m_iCurrentSequence or ent.m_iCurrentSequence == 1) and ent.FrameObject and not ent.FrameObject.OutOfFrame then
					local mins, maxs = ent:GetRotatedAABB(ent:GetModelBounds())
					mins, maxs = ent:LocalToWorld(mins), ent:LocalToWorld(maxs)

					if sceneMins:IsZero() then
						sceneMins = mins
					else
						sceneMins:SetUnpacked(
							math.min(sceneMins.x, mins.x),
							math.min(sceneMins.y, mins.y),
							math.min(sceneMins.z, mins.z)
						)
					end

					if sceneMaxs:IsZero() then
						sceneMaxs = maxs
					else
						sceneMaxs:SetUnpacked(
							math.max(sceneMaxs.x, maxs.x),
							math.max(sceneMaxs.y, maxs.y),
							math.max(sceneMaxs.z, maxs.z)
						)
					end

					local mins, maxs = ent:GetModelBounds()
					mins, maxs = ent:LocalToWorld(mins), ent:LocalToWorld(maxs)

					sceneMins:SetUnpacked(
						math.min(sceneMins.x, mins.x),
						math.min(sceneMins.y, mins.y),
						math.min(sceneMins.z, mins.z)
					)

					sceneMaxs:SetUnpacked(
						math.max(sceneMaxs.x, maxs.x),
						math.max(sceneMaxs.y, maxs.y),
						math.max(sceneMaxs.z, maxs.z)
					)
				end
			end

			if sceneMaxs and sceneMins then
				sceneCenter = (sceneMaxs + sceneMins) / 2
			end

			if shootToolgunFrom and shootToolgunAt then
				local muzzle = shootToolgunFrom:LookupAttachment("muzzle")
				shootToolgunFrom.m_iToolgunTracerLife = DrawToolgunTracer(shootToolgunFrom.m_iToolgunTracerLife or 0, shootToolgunFrom:GetAttachment(muzzle).Pos, shootToolgunAt:WorldSpaceCenter())
			end

		render.SuppressEngineLighting(false)

		if halos then
			cam.Start3D = noop
			cam.End3D = noop
				for _, entry in ipairs(halos) do
					if IsValid(entry.Ents[1]) and (not entry.Raycast or not rayEntsDict or rayEntsDict[entry.Ents[1]]) then
						halo.Render(entry)
					end
				end
			cam.Start3D = bKeypads_cam_Start3D
			cam.End3D = bKeypads_cam_End3D
		end

		if linkingBeams then
			bKeypads.ESP.AnimateDataBeam()
			for _, linkingBeam in ipairs(linkingBeams) do
				local ent1

				if istable(linkingBeam[1]) then
					local ent = sceneFrameObjects[linkingBeam[1][1]]
					if IsValid(ent) then
						if not shootPos or not rayEntsDict or rayEntsDict[ent] then
							ent1 = ent
						else
							ent1 = shootPos + (shootVec * (linkingBeam.MaxDist or 64))
						end
					end
				elseif isstring(linkingBeam[1]) then
					local ent = sceneFrameObjects[linkingBeam[1]]
					if IsValid(ent) then
						ent1 = ent
					end
				else
					ent1 = linkingBeam[1]
				end

				local ent2
				if istable(linkingBeam[2]) then
					local ent = sceneFrameObjects[linkingBeam[2][1]]
					if IsValid(ent) then
						if not shootPos or not rayEntsDict or rayEntsDict[ent] then
							ent2 = ent
						else
							ent2 = shootPos + (shootVec * (linkingBeam.MaxDist or 64))
						end
					end
				elseif isstring(linkingBeam[2]) then
					if IsValid(sceneFrameObjects[linkingBeam[2]]) then
						ent2 = sceneFrameObjects[linkingBeam[2]]
					end
				else
					ent2 = linkingBeam[2]
				end

				if ent1 and ent2 then
					local ignoreZ = bKeypads.ESP.IgnoreZ
					bKeypads.ESP.IgnoreZ = linkingBeam[5] ~= true
					cam.IgnoreZ(bKeypads.ESP.IgnoreZ)
						bKeypads.ESP.DrawDataBeam(ent1, ent2, linkingBeam[3], linkingBeam[4], linkingBeam[5])
					cam.IgnoreZ(false)
					bKeypads.ESP.IgnoreZ = ignoreZ
				end
			end
		end
	cam.End3D()

	EyePos = bKeypads_Tutorial_EyePos
	EyeAngles = bKeypads_Tutorial_EyeAngles

	local caption = sceneFrameCaptionOverride or activeFrame.Caption
	if caption then
		cam.Start2D()
			gmod_language = gmod_language or GetConVar("gmod_language")

			local marginX, marginY = 30, 30
			local txtWidth = ScrW() - (marginX * 2)
			local txtY = ScrH() - marginY

			local captionStr = InterpolateLanguageStrings(caption)
			if not activeFrame.MarkupObj or activeFrame.MarkupObj.str ~= captionStr or activeFrame.MarkupObj.w ~= w or activeFrame.MarkupObj.h ~= h or activeFrame.MarkupObj.lang ~= gmod_language:GetString() then
				activeFrame.MarkupObj = {
					bKeypads.markup.Parse("<font=bKeypads.Tutorial.Caption><color=255,255,255>" .. captionStr .. "</color></font>", txtWidth),
					w = w,
					h = h,
					lang = gmod_language:GetString(),
					str = captionStr
				}
			end

			activeFrame.MarkupObj[1]:Draw((ScrW() - txtWidth) / 2, txtY, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM, 255, TEXT_ALIGN_CENTER)
		cam.End2D()
	end

	render.OverrideAlphaWriteEnable(false)
	render.OverrideDepthEnable(false)
	render.SetViewPort(0, 0, _ScrW, _ScrH)
	render.PopRenderTarget()
end

local function ScenePaint(self, w, h)
	if not IsValid(bKeypads.Tutorial.Menu) then return end
	local x, y = self:LocalToScreen(0, 0)

	bKeypads.Tutorial:RenderScene(x, y, w, h, self.m_bTVAnimation == true or sceneTransitioning)

	local RTWidth, RTHeight = sceneRTTransition:Width(), sceneRTTransition:Height()

	if sceneTransitioning then

		bKeypads:TVAnimation(self, .5, w, h, true, x, y, bKeypads.ease.InOutSine)

			local frac = math.Clamp(math.TimeFraction(self.m_tTVAnimation.Start, self.m_tTVAnimation.Start + .5, CurTime()), 0, 1)
			if frac == 1 then sceneTransitioning = false end

			surface.SetAlphaMultiplier(1 - frac)

			local dc = DisableClipping(false)
				surface.SetDrawColor(255, 255, 255, 255)
				bKeypads:DrawSubpixelClippedMaterial(sceneRTTransitionMat, (w - RTWidth) / 2, (h - RTHeight) / 2, RTWidth, RTHeight)
			DisableClipping(dc)

			surface.SetAlphaMultiplier(1)

		bKeypads:TVAnimation(self)
	end

	bKeypads:TVAnimation(self, .5, w, h, self.ActiveScene == nil, x, y, bKeypads.ease.InOutSine)

		local frac = math.Clamp(math.TimeFraction(self.m_tTVAnimation.Start, self.m_tTVAnimation.Start + .5, CurTime()), 0, 1)
		if self.ActiveScene == nil then
			if frac == 1 then
				bKeypads:TVAnimation(self)
				self:SetVisible(false)
				return
			else
				frac = 1 - frac
			end
		end

		if sceneFramePanels then
			local fadeFrac = bKeypads.ease.OutSine(math.Clamp(math.TimeFraction(self.m_tTVAnimation.Start + .5, self.m_tTVAnimation.Start + .5 + .25, CurTime()), 0, 1))
			for _, pnl in ipairs(sceneFramePanels) do
				if pnl.bKeypads_FadeAlpha then
					pnl:SetAlpha(255 * fadeFrac)
				end
			end
		end

		surface.SetAlphaMultiplier(frac)

		local dc = DisableClipping(false)
			surface.SetDrawColor(255, 255, 255, 255)
			bKeypads:DrawSubpixelClippedMaterial(sceneRTMat, (w - RTWidth) / 2, (h - RTHeight) / 2, RTWidth, RTHeight)
		DisableClipping(dc)

		surface.SetAlphaMultiplier(1)

	bKeypads:TVAnimation(self)
end

local function SceneThink(self)
	if activeFrame and sceneFrame and (sceneAdvanceFrame or (activeFrame.Duration and sceneFrameStart and CurTime() - sceneFrameStart > activeFrame.Duration)) then
		sceneAdvanceFrame = nil
		sceneFrame = sceneFrame + 1
		if sceneFrame > #bKeypads.Tutorial.Menu.Scene.ActiveScene.Frames then
			surface.PlaySound("bkeypads/cracker/success.mp3")
			bKeypads.Tutorial:StopScene()
		else
			bKeypads.Tutorial.Menu.Scene.m_tTVAnimation = nil
			sceneTransitioning = true
			render.CopyTexture(sceneRT, sceneRTTransition)

			surface.PlaySound("npc/turret_floor/click1.wav")
			activeFrame = bKeypads.Tutorial.Menu.Scene.ActiveScene.Frames[sceneFrame]
			bKeypads.Tutorial:SetupFrame(activeFrame)
		end
	end
end

--## MENU ##--

local LOGO = Material("bkeypads/logo_wide_white.png", "smooth")

local function MenuPaint(self, w, h)
	surface.SetDrawColor(bKeypads.COLOR.GMODBLUE)
	surface.DrawRect(0, 0, w, 24)

	surface.SetDrawColor(bKeypads.COLOR.GMODBLUE)
	surface.DrawRect(0, 24 - 2, w, h - 24 + 2)

	surface.SetMaterial(GRADIENT_LIGHT_LARGE)
	surface.SetDrawColor(255, 255, 255)
	surface.DrawTexturedRectRotated(w / 2, ((24 + 2) + h) / 2, w, h - 24 + 2, 180)

	surface.SetDrawColor(bKeypads.COLOR.SLATE)
	surface.DrawRect(2, 24, w - 4, h - 24 - 2)

	local logo_w = (230 / 900) * w
	local logo_h = (128 / 335) * logo_w
	surface.SetMaterial(LOGO)
	surface.SetDrawColor(255, 255, 255, 100)
	surface.DrawTexturedRect(self.Categories:GetWide() + ((w - 4 - self.Categories:GetWide() - logo_w) / 2), 24 + ((h - 24 - 2) - logo_h) / 2, logo_w, logo_h)

	surface.SetDrawColor(255, 255, 255)
	surface.SetMaterial(GRADIENT_LIGHT)
	surface.DrawTexturedRect(0, 0, w, 24)

	surface.SetDrawColor(255, 255, 255, 200)
	surface.SetMaterial(GRADIENT)
	surface.DrawTexturedRectRotated(self.Categories:GetWide() + (7 / 2), (h + (24 + 2)) / 2, h - 24 - 2, 7, -90)
end

local function SceneClicked(self)
	if not IsValid(bKeypads.Tutorial.Menu) then return end

	if self.Scene.Function or self.Scene.Setting then
		surface.PlaySound("bkeypads/cracker/success.mp3")
	end

	if self.Scene.Function then
		self.Scene.Function(self.Scene)
	end

	if self.Scene.Setting then
		if not IsValid(g_SpawnMenu) or not g_SpawnMenu:IsVisible() then
			RunConsoleCommand("+menu")
		end
		bKeypads:OpenSettings()

		local setting = self.Scene.Setting
		if setting ~= "" then
			timer.Simple(0, function() timer.Simple(0, function()
				if not bKeypads or not bKeypads.Settings or not IsValid(bKeypads.Settings.CPanel) or not bKeypads.Settings.CPanel:IsVisible() then return end

				local settingPnl = bKeypads.Settings.CPanel.SettingPanels[setting]
				if not IsValid(settingPnl) then return end

				bKeypads.Settings.CPanel.SmoothScroll:InvalidateLayout(true)

				local y = select(2, bKeypads.Settings.CPanel.SmoothScroll.pnlCanvas:ScreenToLocal(settingPnl:LocalToScreen(settingPnl:GetWide() / 2, settingPnl:GetTall() / 2)))
				y = y - (bKeypads.Settings.CPanel.SmoothScroll:GetTall())
				y = -y

				-- FIXME

				bKeypads.Settings.CPanel.SmoothScroll.pnlCanvas.TargetOffset = y
				bKeypads.Settings.CPanel.SmoothScroll.pnlCanvas.CurrentOffset = y
				print(y)

				local VBar = bKeypads.Settings.CPanel.SmoothScroll:GetVBar()
				VBar.TargetY = y
				VBar.CurrentY = y
				VBar:InvalidateLayout(true)

				timer.Simple(0, function()
					if not IsValid(settingPnl) or not settingPnl:IsVisible() then return end
					input.SetCursorPos(settingPnl:LocalToScreen(settingPnl:GetWide() / 2, settingPnl:GetTall() / 2))
				end)
			end) end)
		end

		timer.Simple(0, function()
			if not IsValid(bKeypads.Tutorial.Menu) or not bKeypads.Tutorial.Menu:IsVisible() then return end
			bKeypads.Tutorial.Menu:MakePopup()
			bKeypads.Tutorial.Menu:MoveToFront()
		end)
	end

	if not self.Scene.Frames then
		bKeypads.Tutorial.Menu.Scene.ActiveScene = nil
		bKeypads.Tutorial.Menu.Scene.m_tTVAnimation = nil
		return
	end

	bKeypads.Tutorial:StopScene()
	bKeypads.Tutorial:SetupScene(self.Scene)

	if not bKeypads.Tutorial.Menu.Scene:IsVisible() then
		bKeypads.Tutorial.Menu.Scene.m_tTVAnimation = nil
		bKeypads.Tutorial.Menu.Scene:SetVisible(true)
		surface.PlaySound("bkeypads/cracker/whirr.mp3")
	elseif bKeypads.Tutorial.Menu.Scene.ActiveScene ~= self.Scene then
		surface.PlaySound("bkeypads/cracker/success.mp3")
	else
		surface.PlaySound("bkeypads/cracker/hello.mp3")
	end

	bKeypads.Tutorial.Menu.Scene.ActiveScene = self.Scene
end

local function MenuOnClose()
	surface.PlaySound("garrysmod/balloon_pop_cute.wav")
	bKeypads.Tutorial:StopScene()
end

local function CategoriesPaint(self, w, h)
	surface.SetDrawColor(20, 20, 20)
	surface.DrawRect(0, 0, w, h)
end

function bKeypads.Tutorial:OpenMenu()
	if IsValid(bKeypads.Tutorial.Menu) then
		bKeypads.Tutorial.Menu:Close()
	else
		surface.PlaySound("garrysmod/content_downloaded.wav")
	end

	local L = bKeypads.L
	local I = InterpolateLanguageStrings

	local h = (600 / 1080) * ScrH()
	local w = (900 / 600) * h

	--## MAIN WINDOW ##--

	local menu = vgui.Create("DFrame") bKeypads.Tutorial.Menu = menu
	menu:SetIcon("icon16/emoticon_grin.png")
	menu:SetTitle("Billy's Keypads - " .. L"Tutorial")
	menu:SetSize(w, h)
	menu:DockPadding(2, 24, 2, 2)
	menu:SetSizable(true)
	menu:MakePopup()
	menu.Paint = MenuPaint
	menu.OnClose = MenuOnClose

	menu.lblTitle:SetTextColor(bKeypads.COLOR.WHITE)
	menu.lblTitle:SetFont("bKeypads.TutorialFont")

	menu:SetPos((ScrW() - menu:GetWide()) / 2, ScrH())
	local y = (ScrH() + menu:GetTall()) / 2
	menu:NewAnimation(1, 0, .25).Think = function(_, pnl, f)
		local f = bKeypads.ease.OutSine(f)

		local x = pnl:GetPos()
		pnl:SetPos(x, ScrH() - (y * f))

		pnl:SetAlpha(f * 255)
	end

	--## CATEGORIES ##--

	menu.Divider = vgui.Create("DHorizontalDivider", menu)
	menu.Divider:Dock(FILL)
	menu.Divider:SetDividerWidth(2)

	menu.Categories = vgui.Create("bKeypads.SmoothScroll.CategoryList", menu)
	menu.Categories.Paint = CategoriesPaint
	menu.Divider:SetLeft(menu.Categories)

	menu.Content = vgui.Create("DPanel", menu)
	menu.Content.Paint = nil
	menu.Divider:SetRight(menu.Content)

	menu.Divider:SetLeftWidth(w * .25)

	for _, category in ipairs(bKeypads.Tutorial.Categories) do
		local categoryPnl = menu.Categories:Add(I(category.Name))
		categoryPnl.Category = category

		if category.Scenes then for _, scene in ipairs(category.Scenes) do
			if isstring(scene) then
				scene = bKeypads.Tutorial.Shortcuts[scene]
				if not scene then continue end
			end
			local scenePnl = categoryPnl:Add(I(scene.Name))
			scenePnl.Category = category
			scenePnl.Scene = scene
			scenePnl.DoClick = SceneClicked
			if scene.Tooltip then
				bKeypads:RecursiveTooltip(I(scene.Tooltip), scenePnl)
			end
		end end
	end

	--## SCENE ##--

	menu.Scene = vgui.Create("DPanel", menu.Content)
	menu.Scene:Dock(FILL)
	menu.Scene:SetVisible(false)
	menu.Scene.Paint = ScenePaint
	menu.Scene.Think = SceneThink

	hook.Run("bKeypads.BuildCPanel", menu)
end

include("bkeypads/cl_tutorial_scenes.lua")

hook.Add("bKeypads.TutorialScenes", "bKeypads.TutorialScenes.RefreshMenu", function()
	if bKeypads and bKeypads.Tutorial and IsValid(bKeypads.Tutorial.Menu) then
		bKeypads.Tutorial:OpenMenu() bKeypads.Tutorial:OpenMenu()
	end
end)]=])
A("addons/gms_bkeypads/lua/","bkeypads/cl_tutorial_scenes.lua",[==[
-- Want to add your own tutorial scenes?
-- https://github.com/WilliamVenner/bkeypads-tutorials

-- This file is also loaded on the server so that models can be precached.
local function Model(mdl)
  util.PrecacheModel(mdl)
  return _G.Model(mdl)
end

if SERVER then bKeypads.Tutorial = {} end
local L = SERVER and function() end or bKeypads.L

bKeypads.Tutorial.Categories = {
  {
    Name = "Billy's Keypads",

    Scenes = {
      --[[{
        Name = "%YouTubeTutorials%",
        Tooltip = "%YouTubeTutorialsTip%",
      },]]

      {
        Name = "%Language%",
        Function = function()
          gui.ActivateGameUI()
          Derma_Message(L"TutorialLanguageMsg", "Billy's Keypads", L"Dismiss")
        end,
      },

      {
        Name = "%Settings%",
        Setting = "",
        Function = function()
          Derma_Message(L"TutorialSettingsMsg", "Billy's Keypads", L"Dismiss")
        end,
      },
    }
  },

  {
    Name = "%TutorialQuickStart%",

    Scenes = {
      "WHAT_IS_KEYPAD",
      "KEYPAD_PLACEMENT",
      "KEYPAD_ACCESS",
      "WHAT_IS_FADING_DOOR",
      "LINK_FADING_DOOR",
    }
  },

  --[=[{
    Name = "%Setting_Accessibility%",

    Scenes = {
      {
        Name = "%Setting_Dyslexia%",
        Setting = "dyslexia",
      },

      --[[{ TODO
        Name = "%Setting_ColorBlindness%",
        Setting = "color_blindness",
      },]]
    }
  },]=]

  {
    Name = "Keypads",

    Scenes = {
      {
        Shortcut = "WHAT_IS_KEYPAD",
        Name = "%TutorialWhatIsKeypad%",

        Frames = {
          {
            CameraFocus = "KEYPAD",
            CameraCenterZ = true,

            Caption = "%TutorialWhatIsKeypadCaption1%",
            Duration = 3,

            Objects = {
              {
                Class = "bkeypad",
                ID = "KEYPAD",
                Angle = Angle(0, -180, 0),

                NetworkVars = {
                  ScanningStatus = bKeypads.SCANNING_STATUS.IDLE,
                  AuthMode = bKeypads.AUTH_MODE.FACEID,
                  BackgroundColor = bKeypads.STOOL.RainbowBackgroundColor,
                }
              }
            }
          },

          {
            CircularCam = false,
            CameraFocus = "KEYPAD",
            CameraCenterZ = true,
            FOV = 90,

            Caption = "%TutorialWhatIsKeypadCaption2%",
            Duration = 4,

            Objects = {
              {
                Class = "bkeypad",
                ID = "KEYPAD",
                Angle = Angle(0, -90, 0),

                NetworkVars = {
                  ScanningStatus = bKeypads.SCANNING_STATUS.IDLE,
                  AuthMode = bKeypads.AUTH_MODE.PIN,
                }
              },
              {
                Class = "bkeypad",
                Translate = Vector(-10, 0, 0),
                Angle = Angle(0, -90, 0),

                NetworkVars = {
                  ScanningStatus = bKeypads.SCANNING_STATUS.IDLE,
                  AuthMode = bKeypads.AUTH_MODE.FACEID,
                  BackgroundColor = bKeypads.STOOL.RainbowBackgroundColor,
                }
              },
              {
                Class = "bkeypad",
                Translate = Vector(10, 0, 0),
                Angle = Angle(0, -90, 0),

                NetworkVars = {
                  ScanningStatus = bKeypads.SCANNING_STATUS.IDLE,
                  AuthMode = bKeypads.AUTH_MODE.KEYCARD,
                  BackgroundColor = bKeypads.STOOL.RainbowBackgroundColor,
                }
              },
            }
          },

          {
            Caption = "%TutorialWhatIsKeypadCaption3%",

            Objects = {
              {
                Class = "Player",
                ID = "PLAYER",
                Translate = Vector(-75, 0, 0),
                OutOfFrame = true,

                MasterSequence = true,
                Sequence = {
                  -- Walk towards fading door
                  {
                    WalkTo = Vector(-30, 0, 0),
                  },

                  -- Stop, scan
                  { Duration = bKeypads.Config.Scanning.ScanTimes.FaceID or 1.5 },

                  -- Open, wait
                  { Duration = .5 },

                  -- Walk through it
                  { WalkTo = Vector(30, 0, 0) },

                  {
                    "taunt_dance",
                    Duration = 2
                  }
                }
              },

              {
                Class = "prop_physics",
                Model = Model("models/props_building_details/Storefront_Template001a_Bars.mdl"),

                Sequence = {
                  nil,

                  nil,

                  { function(self) self:SetMaterial("models/wireframe") end },

                  nil,

                  { function(self) self:SetMaterial("") end },
                }
              },

              {
                Class = "bkeypad",
                Translate = Vector(-1.28, 0, 60),
                Angle = Angle(0, 180, 0),

                NetworkVars = {
                  ScanningStatus = bKeypads.SCANNING_STATUS.IDLE,
                  AuthMode = bKeypads.AUTH_MODE.FACEID,
                  BackgroundColor = 0x0096FF,
                },

                Sequence = {
                  nil,

                  {
                    function(self)
                      self:SetScanningStatus(bKeypads.SCANNING_STATUS.SCANNING)
                      self:SetScanningEntity(bKeypads.Tutorial:GetSceneObject("PLAYER"))
                      surface.PlaySound("npc/turret_floor/deploy.wav")

                      surface.PlaySound("npc/turret_floor/ping.wav")
                      timer.Create("bKeypads.Tutorial.ScanPing", self:GetScanPingInterval(), 0, function()
                        if not IsValid(self) or not bKeypads or not bKeypads.Tutorial or not IsValid(bKeypads.Tutorial.Menu) or not bKeypads.Tutorial.Menu:IsVisible() then timer.Remove("bKeypads.Tutorial.ScanPing") return end
                        surface.PlaySound("npc/turret_floor/ping.wav")
                      end)
                    end
                  },

                  {
                    function(self)
                      timer.Remove("bKeypads.Tutorial.ScanPing")
                      self:SetScanningStatus(bKeypads.SCANNING_STATUS.GRANTED)
                      self:SetScanningEntity(nil)
                      surface.PlaySound("buttons/button9.wav")
                    end
                  },

                  nil,

                  {
                    function(self)
                      self:SetScanningStatus(bKeypads.SCANNING_STATUS.IDLE)
                      surface.PlaySound("npc/turret_floor/retract.wav")
                    end
                  },
                }
              },
            }
          },
        }
      },

      --[[{
        Name = "%TutorialPlacingKeypads%",
        Tooltip = "%TutorialPlacingKeypadsTip%",
      },

      {
        Name = "%TutorialKeypadAppearance%",
        Tooltip = "%TutorialKeypadAppearanceTip%",
      },]]

      {
        Shortcut = "KEYPAD_ACCESS",
        Name = "%TutorialKeypadAccess%",
        Tooltip = "%TutorialKeypadAccessTip%",

        Frames = {
          {
            CameraFocus = "KEYPAD",
            CameraCenterZ = true,

            Caption = "%TutorialKeypadAccessCaption1%",
            Duration = 3,

            Objects = {
              {
                Class = "bkeypad",
                ID = "KEYPAD",
                Angle = Angle(0, -180, 0),

                NetworkVars = {
                  ScanningStatus = bKeypads.SCANNING_STATUS.IDLE,
                  AuthMode = bKeypads.AUTH_MODE.FACEID,
                  BackgroundColor = bKeypads.STOOL.RainbowBackgroundColor,
                }
              }
            }
          },

          {
            CircularCam = false,

            Caption = "%TutorialKeypadAccessCaption2%",
            Duration = 3,

            Objects = {
              {
                Class = "bkeypad",
                Angle = Angle(0, -90, 0),

                NetworkVars = {
                  ScanningStatus = bKeypads.SCANNING_STATUS.DENIED,
                  AuthMode = bKeypads.AUTH_MODE.FACEID,
                }
              },
              {
                Class = "bkeypad",
                Translate = Vector(-10, 0, 0),
                Angle = Angle(0, -90, 0),

                NetworkVars = {
                  ScanningStatus = bKeypads.SCANNING_STATUS.GRANTED,
                  AuthMode = bKeypads.AUTH_MODE.FACEID,
                }
              },
            }
          },

          {
            CircularCam = false,
            FOV = 80,
            Caption = "%TutorialKeypadAccessCaption3%",
            Duration = 4,

            Objects = {
              {
                Class = "Player",
                Angle = Angle(0, -90, 0),
                --Sequence = { { "gesture_wave" } },
              },
              {
                Class = "Player",
                Model = Model("models/player/monk.mdl"),
                Translate = Vector(-40, 0, 0),
                Angle = Angle(0, -90, 0),
                --Sequence = { { "gesture_agree" } },
              },
              {
                Class = "Player",
                Model = Model("models/player/police.mdl"),
                Translate = Vector(-80, 0, 0),
                Angle = Angle(0, -90, 0),
                --Sequence = { { "gesture_voicechat" } },
              },
              {
                Class = "Player",
                Model = Model("models/player/swat.mdl"),
                Translate = Vector(-120, 0, 0),
                Angle = Angle(0, -90, 0),
                --Sequence = { { "gesture_salute" } },
              }
            }
          },

          {
            Caption = "%TutorialKeypadAccessCaption4%",

            Panels = {
              {
                "DForm",

                function(self, w, h)
                  self:SetSize(w, h)
                  self:Center()

                  bKeypads.STOOL.BuildCPanel(self)

                  self.Think = self.bKeypads_Think
                  self.Paint = nil

                  self:GetChildren()[1]:SetVisible(false) -- Hide header

                  -- Hide children
                  for _, c in ipairs(self:GetChildren()[2]:GetChildren()[1]:GetChildren()) do
                    c:SetVisible(false)
                  end

                  -- Show access category
                  self.AccessCategory:GetParent():SetVisible(true)
                  self.AccessCategory:AuthModeChanged(bKeypads.AUTH_MODE.FACEID)

                  self:InvalidateChildren(true)
                end,
              }
            }
          },
        }
      },

      {
        Name = "%TutorialPaymentKeypads%",

        Frames = {
          {
            Caption = "%TutorialPaymentKeypadsCaption1%",
            CameraFocus = "KEYPAD",
            CameraCenterZ = true,
            CameraTranslate = Vector(0, 0, (scripted_ents.Get("bkeypad") or {PaymentPolyHeight = 2.5}).PaymentPolyHeight),
            SceneTranslate = Vector(0, 0, (scripted_ents.Get("bkeypad") or {PaymentPolyHeight = 2.5}).PaymentPolyHeight),

            Duration = 3,

            Objects = {
              {
                Class = "bkeypad",
                ID = "KEYPAD",
                Angle = Angle(0, -180, 0),

                NetworkVars = {
                  ScanningStatus = bKeypads.SCANNING_STATUS.IDLE,
                  AuthMode = bKeypads.AUTH_MODE.FACEID,
                  BackgroundColor = bKeypads.STOOL.RainbowBackgroundColor,
                  PaymentAmount = 500,
                }
              }
            }
          },

          {
            Caption = "%TutorialPaymentKeypadsCaption2%",
            CircularCam = false,
            CameraPos = Vector(-25, -30, 63),
            CameraAngle = Angle(0, 60, 0),

            Duration = 3,

            Objects = {
              {
                ID = "PLAYER",
                Class = "Player",
                Translate = Vector(-20, 0, 0),
              },
              {
                Class = "bkeypad",
                Angle = Angle(0, -180, 0),
                Translate = Vector(0, 0, 63),

                NetworkVars = {
                  ScanningStatus = bKeypads.SCANNING_STATUS.SCANNING,
                  AuthMode = bKeypads.AUTH_MODE.FACEID,
                  PaymentAmount = 500,
                },

                Sequence = {
                  {
                    function(self)
                      self:SetScanningStatus(bKeypads.SCANNING_STATUS.SCANNING)
                      self:SetScanningEntity(bKeypads.Tutorial:GetSceneObject("PLAYER"))
                      surface.PlaySound("npc/turret_floor/deploy.wav")

                      surface.PlaySound("npc/turret_floor/ping.wav")
                      timer.Create("bKeypads.Tutorial.ScanPing", self:GetScanPingInterval(), 0, function()
                        if not IsValid(self) or not bKeypads or not bKeypads.Tutorial or not IsValid(bKeypads.Tutorial.Menu) or not bKeypads.Tutorial.Menu:IsVisible() then timer.Remove("bKeypads.Tutorial.ScanPing") return end
                        surface.PlaySound("npc/turret_floor/ping.wav")
                      end)
                    end,

                    Duration = bKeypads.Config.Scanning.ScanTimes.FaceID or 1.5,
                  },

                  {
                    function(self)
                      timer.Remove("bKeypads.Tutorial.ScanPing")
                      self:SetScanningStatus(bKeypads.SCANNING_STATUS.DENIED)
                      self:SetScanningEntity(nil)
                      surface.PlaySound("buttons/button11.wav")
                    end
                  },
                }
              },
            }
          },

          {
            Caption = "%TutorialPaymentKeypadsCaption3%",
            CircularCam = false,
            CameraPos = Vector(-25, -30, 63),
            CameraAngle = Angle(0, 60, 0),

            Duration = 3,

            Objects = {
              {
                ID = "PLAYER",
                Class = "Player",
                Translate = Vector(-20, 0, 0),
              },
              {
                Class = "bkeypad",
                Angle = Angle(0, -180, 0),
                Translate = Vector(0, 0, 63),

                NetworkVars = {
                  ScanningStatus = bKeypads.SCANNING_STATUS.SCANNING,
                  AuthMode = bKeypads.AUTH_MODE.FACEID,
                  PaymentAmount = 500,
                },

                Sequence = {
                  {
                    function(self)
                      self:SetScanningStatus(bKeypads.SCANNING_STATUS.SCANNING)
                      self:SetScanningEntity(bKeypads.Tutorial:GetSceneObject("PLAYER"))
                      surface.PlaySound("npc/turret_floor/deploy.wav")

                      surface.PlaySound("npc/turret_floor/ping.wav")
                      timer.Create("bKeypads.Tutorial.ScanPing", self:GetScanPingInterval(), 0, function()
                        if not IsValid(self) or not bKeypads or not bKeypads.Tutorial or not IsValid(bKeypads.Tutorial.Menu) or not bKeypads.Tutorial.Menu:IsVisible() then timer.Remove("bKeypads.Tutorial.ScanPing") return end
                        surface.PlaySound("npc/turret_floor/ping.wav")
                      end)
                    end,

                    Duration = bKeypads.Config.Scanning.ScanTimes.FaceID or 1.5,
                  },

                  {
                    function(self)
                      timer.Remove("bKeypads.Tutorial.ScanPing")
                      self:SetScanningStatus(bKeypads.SCANNING_STATUS.GRANTED)
                      self:SetScanningEntity(nil)
                      surface.PlaySound("buttons/button9.wav")

                      self.Particles = CreateParticleSystem(self, "bkeypads_cash", PATTACH_POINT, 0, self:WorldSpaceCenter())
                      self.Particles:SetShouldDraw(false)
                    end
                  },
                }
              },
            }
          },

          {
            Caption = "%TutorialPaymentKeypadsCaption4%",
            CameraFocus = "KEYPAD",
            CameraCenterZ = true,
            CameraTranslate = Vector(0, 0, (scripted_ents.Get("bkeypad") or {PaymentPolyHeight = 2.5}).PaymentPolyHeight),
            SceneTranslate = Vector(0, 0, (scripted_ents.Get("bkeypad") or {PaymentPolyHeight = 2.5}).PaymentPolyHeight),

            Duration = 3,

            Objects = {
              {
                Class = "bkeypad",
                ID = "KEYPAD",
                Angle = Angle(0, -180, 0),

                NetworkVars = {
                  ScanningStatus = bKeypads.SCANNING_STATUS.IDLE,
                  AuthMode = bKeypads.AUTH_MODE.FACEID,
                  BackgroundColor = bKeypads.STOOL.RainbowBackgroundColor,
                  PaymentAmount = 500,
                },

                Sequence = { { function(self) self.m_bRequiresPayment = false end } }
              }
            }
          },
        },
      },

      --"LINK_KEYPADS",
    }
  },

  --[[
  {
    Name = "%TutorialKeypadTypes%",

    Scenes = {
      {
        Name = "%PIN%",
        Tooltip = "%TutorialPINTip%",
      },

      {
        Name = "%FaceID%",
        Tooltip = "%TutorialFaceIDTip%",
      },

      {
        Name = "%KeycardScanner%",
        Tooltip = "%TutorialKeycardScannerTip%",
      },

      "KEYPAD_ACCESS",
    }
  },]]

  {
    Name = "%tool.bkeypads_fading_door.name%",

    Scenes = {
      {
        Shortcut = "WHAT_IS_FADING_DOOR",
        Name = "%TutorialWhatIsFadingDoor%",

        Frames = {
          {
            Caption = "%TutorialWhatIsFadingDoorCaption%",

            Objects = {
              {
                Class = "Player",
                Translate = Vector(-75, 0, 0),
                OutOfFrame = true,

                MasterSequence = true,
                Sequence = {
                  -- Walk towards fading door
                  {
                    WalkTo = Vector(-20, 0, 0),
                  },

                  -- Stop, wait
                  { Duration = .5 },

                  -- Open, wait
                  { Duration = .5 },

                  -- Walk through it
                  {
                    WalkTo = Vector(75, 0, 0),
                  },
                }
              },

              {
                Class = "prop_physics",
                Model = Model("models/props_building_details/Storefront_Template001a_Bars.mdl"),

                Sequence = {
                  nil,

                  nil,

                  { function(self) self:SetMaterial("models/wireframe") end },

                  nil,

                  {
                    function(self) self:SetMaterial("") end,
                    Duration = 2
                  },
                }
              },
            }
          },

          {
            Caption = "%TutorialWhatIsFadingDoorCaption2%",

            Objects = {
              {
                Class = "Player",
                Translate = Vector(-60, 0, 0),
                OutOfFrame = true,

                Weapon = "models/weapons/w_toolgun.mdl",
                HoldType = "revolver",

                MasterSequence = true,
                Sequence = {
                  { Duration = 1 },

                  { ShootToolgun = "FADING_DOOR", Duration = 2 },
                },
              },

              {
                ID = "FADING_DOOR",
                Class = "prop_physics",
                Model = Model("models/props_building_details/Storefront_Template001a_Bars.mdl"),

                Sequence = {
                  { Halo = { Color = color_white, BlurX = 1, BlurY = 1, DrawPasses = 2, Additive = true, IgnoreZ = false } },

                  { Halo = { Color = bKeypads.COLOR.PINK, BlurX = 1, BlurY = 1, DrawPasses = 2, Additive = true, IgnoreZ = false } },
                },
              },
            }
          },

          {
            Caption = "%TutorialWhatIsFadingDoorCaption3%",

            Objects = {
              {
                Class = "Player",
                Translate = Vector(-150, 0, 0),
                OutOfFrame = true,

                MasterSequence = true,
                Sequence = {
                  -- Walk towards fading door
                  { WalkTo = Vector(0, 0, 0) },

                  -- Stop, wait
                  { Caption = "%TutorialWhatIsFadingDoorCaption4%", Duration = 1 },

                  -- Walk out of it
                  { WalkTo = Vector(150, 0, 0) },
                }
              },

              {
                Class = "prop_physics",
                Model = Model("models/props_building_details/Storefront_Template001a_Bars.mdl"),
                Material = "models/wireframe",

                Sequence = {
                  nil,

                  nil,

                  {
                    function(self)
                      timer.Simple(.25, function()
                        if not IsValid(self) then return end
                        self:SetMaterial("")
                      end)
                    end,
                  },
                }
              },
            }
          },
        }
      },

      --[[{
        Name = "%TutorialConfiguringFadingDoors%",
      },]]

      "LINK_FADING_DOOR"
    }
  },

  {
    Name = "%Linking%",

    Scenes = {
      --[[{
        Shortcut = "LINK_KEYPADS",
        Name = "%TutorialLinkingKeypads%",
        Tip = "%TutorialLinkingKeypadsTip%",
      },]]

      {
        Shortcut = "LINK_FADING_DOOR",
        Name = "%TutorialLinkingFadingDoors%",
        Tip = "%TutorialLinkingFadingDoorsTip%",

        Frames = {
          {
            CircularCam = false,
            CircularCamFactor = .5 * math.pi,
            Caption = "%TutorialLinkingFadingDoorsStep1%",
            Raycast = true,

            Objects = {
              {
                ID = "PLAYER",
                Class = "Player",
                Translate = Vector(-150, 0, 0),
                OutOfFrame = true,

                Weapon = "models/weapons/w_toolgun.mdl",
                HoldType = "revolver",

                MasterSequence = true,
                Sequence = {
                  -- Walk towards fading door
                  { WalkTo = Vector(-60, 0, 0) },

                  -- Look at the fading door
                  {
                    LookAt = "FADING_DOOR",
                    Duration = 1,
                  },

                  -- Shoot toolgun
                  { ShootToolgun = "FADING_DOOR", Duration = 1 },

                  -- Look at the keypad
                  {
                    function() surface.PlaySound("npc/combine_soldier/gear5.wav") end,

                    Caption = "%TutorialLinkingFadingDoorsStep2%",
                    LookAt = "KEYPAD",
                    Duration = 2,
                  },

                  -- Shoot toolgun
                  {
                    ShootToolgun = "KEYPAD",
                    Duration = 2,
                    DrawLinkingBeam = { "KEYPAD", {"FADING_DOOR"}, bKeypads.COLOR.GREEN },
                  },

                  -- Look at the fading door
                  {
                    Caption = "%TutorialLinkingFadingDoorsStep3%",
                    LookAt = "FADING_DOOR",
                    Duration = 2,

                    DrawLinkingBeam = { "KEYPAD", {"FADING_DOOR"}, bKeypads.COLOR.GREEN },
                  },

                  -- Shoot toolgun
                  {
                    Caption = "%TutorialEasy%",
                    ShootToolgun = "FADING_DOOR",
                    DrawLinkingBeam = { "KEYPAD", "FADING_DOOR", bKeypads.COLOR.GREEN, false, true },
                    Duration = 2
                  },

                  -- Unequip toolgun
                  {
                    Caption = "%TutorialLinkingFadingDoorsStep4%",
                    Weapon = false,
                    Duration = 1,
                  },

                  -- Look at keypad
                  {
                    LookAt = "KEYPAD",
                    Duration = 1,
                  },

                  -- Scan
                  { Duration = bKeypads.Config.Scanning.ScanTimes.FaceID or 1.5 },

                  -- Open, wait
                  {
                    LookAt = "FADING_DOOR",
                    Caption = "%TutorialLinkingFadingDoorsStep5%",
                    Duration = 1
                  },

                  -- Walk through it
                  { WalkTo = Vector(60, 0, 0) },

                  {
                    "taunt_dance",
                    Duration = 2
                  }
                }
              },

              {
                Class = "prop_physics",
                Model = Model("models/hunter/plates/plate05x05.mdl"),
                Material = "phoenix_storms/metalset_1-2",
                Angle = Angle(90, 45, 0),
                Translate = Vector(-10, 50, 60),
              },

              {
                ID = "FADING_DOOR",
                Class = "prop_physics",
                Model = Model("models/props_building_details/Storefront_Template001a_Bars.mdl"),

                Sequence = {
                  nil,

                  { Halo = { Color = color_white, BlurX = 1, BlurY = 1, DrawPasses = 2, Additive = true, IgnoreZ = false } },

                  { Halo = { Color = bKeypads.COLOR.PINK, BlurX = 1, BlurY = 1, DrawPasses = 2, Additive = true, IgnoreZ = false } },

                  nil,

                  nil,

                  { Halo = { Raycast = true, Color = bKeypads.COLOR.GREEN, BlurX = 1, BlurY = 1, DrawPasses = 2, Additive = true, IgnoreZ = false } },

                  { Halo = { Color = bKeypads.COLOR.GREEN, BlurX = 1, BlurY = 1, DrawPasses = 2, Additive = true, IgnoreZ = false } },

                  nil,

                  nil,

                  nil,

                  { function(self) self:SetMaterial("models/wireframe") end },

                  nil,

                  { function(self) self:SetMaterial("") end },
                },
              },

              {
                ID = "KEYPAD",
                Class = "bkeypad",
                Translate = Vector(-10 + 1.75 - (4.252956 / 2), 50 + (4.252956 / 2), 60 + (5.782784 / 2)),
                Angle = Angle(0, 180 + 45, 0),

                NetworkVars = {
                  ScanningStatus = bKeypads.SCANNING_STATUS.IDLE,
                  AuthMode = bKeypads.AUTH_MODE.FACEID,
                  BackgroundColor = 0x0096FF
                },

                Sequence = {
                  nil,

                  nil,

                  nil,

                  nil,

                  { Halo = { Color = bKeypads.COLOR.GREEN, BlurX = 1, BlurY = 1, DrawPasses = 2, Additive = true, IgnoreZ = false } },

                  { Halo = { Color = bKeypads.COLOR.GREEN, BlurX = 1, BlurY = 1, DrawPasses = 2, Additive = true, IgnoreZ = false } },

                  { Halo = { Color = bKeypads.COLOR.GREEN, BlurX = 1, BlurY = 1, DrawPasses = 2, Additive = true, IgnoreZ = false } },

                  nil,

                  nil,

                  {
                    function(self)
                      self:SetScanningStatus(bKeypads.SCANNING_STATUS.SCANNING)
                      self:SetScanningEntity(bKeypads.Tutorial:GetSceneObject("PLAYER"))
                      surface.PlaySound("npc/turret_floor/deploy.wav")

                      surface.PlaySound("npc/turret_floor/ping.wav")
                      timer.Create("bKeypads.Tutorial.ScanPing", self:GetScanPingInterval(), 0, function()
                        if not IsValid(self) or not bKeypads or not bKeypads.Tutorial or not IsValid(bKeypads.Tutorial.Menu) or not bKeypads.Tutorial.Menu:IsVisible() then timer.Remove("bKeypads.Tutorial.ScanPing") return end
                        surface.PlaySound("npc/turret_floor/ping.wav")
                      end)
                    end
                  },

                  {
                    function(self)
                      timer.Remove("bKeypads.Tutorial.ScanPing")
                      self:SetScanningStatus(bKeypads.SCANNING_STATUS.GRANTED)
                      self:SetScanningEntity(nil)
                      surface.PlaySound("buttons/button9.wav")
                    end
                  },

                  nil,

                  {
                    function(self)
                      self:SetScanningStatus(bKeypads.SCANNING_STATUS.IDLE)
                      surface.PlaySound("npc/turret_floor/retract.wav")
                    end
                  },
                }
              },
            },
          },
        },
      },

      --"MAP_OBJECTS",
    }
  },

  --[[
  {
    Name = "%MapObjects%",

    Scenes = {
      {
        Shortcut = "MAP_OBJECTS",
        Name = "%MapObjects%",
        Tip = "%TutorialLinkingMapObjectsTip%",
      },

      {
        Name = "%TutorialMapDoors%",
      },

      {
        Name = "%TutorialMapButtons%",
      },
    }
  },]]
}

if SERVER then
  AddCSLuaFile()
  bKeypads.Tutorial = nil
else
  hook.Run("bKeypads.TutorialScenes")
end]==])
A("addons/gms_bkeypads/lua/","bkeypads/cl_ui.lua",[=[
local L = bKeypads.L

bKeypads.phi = (1 + math.sqrt(5)) / 2

bKeypads.Emotes = {
	["default"]   = Material("bkeypads/face_id.png"),
	["sad"]       = Material("bkeypads/face_id_sad.png"),
	["success"]   = Material("bkeypads/face_id_success.png"),
	["surprised"] = Material("bkeypads/face_id_surprised.png"),
	["angry"]     = Material("bkeypads/face_id_angry.png"),
	["evil"]      = Material("bkeypads/face_id_evil.png"),
	["neutral"]   = Material("bkeypads/face_id_neutral.png"),
	["happy"]     = Material("bkeypads/face_id_happy.png"),
	["sorry"]     = Material("bkeypads/face_id_sorry.png"),
	["shocked"]   = Material("bkeypads/face_id_shocked.png"),
	["confused"]  = Material("bkeypads/face_id_confused.png"),
}

bKeypads.EmoteList = table.GetKeys(bKeypads.Emotes)
bKeypads.Sunglasses = Material("bkeypads/face_id_sunglasses.png")

-- https://wiki.facepunch.com/gmod/Entity:GetAttachment example 2
function bKeypads:TranslateViewModelPosition(nFOV, pos)
	local vEyePos = EyePos()
	local aEyesRot = EyeAngles()

	local vOffset = pos - vEyePos
	local nViewX = math.tan(nFOV * math.pi / 360)
	local nWorldX = math.tan(LocalPlayer():GetFOV() * math.pi / 360)

	local vForward = aEyesRot:Forward()
	local vRight = aEyesRot:Right()
	local vUp = aEyesRot:Up()

	local nFactor = nViewX / nWorldX

	vRight:Mul(vRight:Dot(vOffset) * nFactor)
	vUp:Mul(vUp:Dot(vOffset) * nFactor)
	vForward:Mul(vForward:Dot(vOffset))

	vEyePos:Add(vRight)
	vEyePos:Add(vUp)
	vEyePos:Add(vForward)

	return vEyePos
end

do
	bKeypads.cam = bKeypads.cam or {}

	local IgnoreZ = false
	function bKeypads.cam.IgnoreZ(m_bIgnoreZ)
		local prev = IgnoreZ
		IgnoreZ = m_bIgnoreZ

		cam.IgnoreZ(m_bIgnoreZ)

		return prev
	end
end

do
	local du = 0.5 / 32
	local dv = 0.5 / 32
	local u0, v0 = (0 - du) / (1 - 2 * du), (0 - dv) / (1 - 2 * dv)
	local u1, v1 = (1 - du) / (1 - 2 * du), (1 - dv) / (1 - 2 * dv)
	function bKeypads:DrawSubpixelClippedMaterial(mat, x, y, w, h)
		surface.SetMaterial(mat)
		if system.IsOSX() then
			surface.DrawTexturedRect(x, y, w, h)
		else
			surface.DrawTexturedRectUV(x, y, w, h, u0, v0, u1, v1)
		end
	end
end

function bKeypads:LerpUnclamped(t, from, to)
	return from + (to - from) * t
end

function bKeypads:Rainbow(i)
	local optimizing = bKeypads.Performance:Optimizing()
	local r = math.sin(i + 0) * 127 + 128
	local g = math.sin(i + (optimizing and 2 or (2 * math.pi / 3))) * 127 + 128
	local b = math.sin(i + (optimizing and 4 or (4 * math.pi / 3))) * 127 + 128
	return r, g, b
end

function bKeypads:IntToColor(int)
	local b = int % 256
	local g = ((int - b) / 256) % 256
	local r = ((int - b) / 65536) - g / 256
	return Color(r,g,b)
end

function bKeypads:GetLuminance(col)
	return (0.699 * col.r + 0.587 * col.g + 0.05 * col.b) / 255
end
function bKeypads:DarkenForeground(col)
	return bKeypads:GetLuminance(col) >= 0.28
end

local shieldIcon = Material("icon16/shield.png")
local function PaintShield(self, w, h)
	surface.SetDrawColor(255, 255, 255)
	surface.SetMaterial(shieldIcon)
	surface.DrawTexturedRect((w - 16) / 2, (h - 16) / 2, 16, 16)
end
function bKeypads:AddShieldIcon(pnl)
	if pnl:GetClassName() == "Panel" and IsValid(pnl.Button) then
		pnl.Button:Dock(LEFT)

		local ShieldIcon = vgui.Create("DImage", pnl)
		ShieldIcon:Dock(LEFT)
		ShieldIcon:DockMargin(5, 0, 5, 0)
		ShieldIcon:SetSize(16, 16)
		ShieldIcon:SetImage("icon16/shield.png")

		pnl.Label:Dock(FILL)
	elseif pnl:GetClassName() == "TextEntry" then
		local ShieldIcon = vgui.Create("DPanel", pnl:GetParent())
		ShieldIcon.Paint = PaintShield
		ShieldIcon:Dock(LEFT)
		ShieldIcon:DockMargin(0, 0, 5, 0)
		ShieldIcon:SetSize(16, 16)
		ShieldIcon:MoveToBack()
	end
end

function bKeypads:AddHelp(form, strHelp)
	local left = vgui.Create("bKeypads.WrapLabel", form)
	left:SetDark(true)
	left:SetTextInset(0, 0)
	left:SetText(strHelp)
	left:DockMargin(8, 0, 8, 8)

	form:AddItem(left, nil)

	left:InvalidateLayout(true)

	return left
end

do
	local function CPanel_AddItem(self, left, right)
		self:bKeypads_AddItem(left, right)
		if IsValid(self.Items[#self.Items]) then
			self.Items[#self.Items]:SetParent(self.SmoothScroll)
			self.SmoothScroll:InvalidateLayout()
		end
	end
	local function CPanel_PerformLayout(self, w, h)
		self:Dock(FILL)
		if IsValid(self:GetParent()) then
			self:GetParent():Dock(FILL)
		end
		if self.bKeypads_PerformLayout then
			return self:bKeypads_PerformLayout(self, w, h)
		end
	end
	function bKeypads:InjectSmoothScroll(CPanel)
		CPanel.bKeypads_AddItem = CPanel.bKeypads_AddItem or CPanel.AddItem
		CPanel.bKeypads_PerformLayout = CPanel.bKeypads_PerformLayout or CPanel.PerformLayout
		CPanel.AddItem = CPanel_AddItem
		CPanel.PerformLayout = CPanel_PerformLayout

		CPanel.SmoothScroll = vgui.Create("bKeypads.SmoothScroll", CPanel)
		CPanel.SmoothScroll:Dock(FILL)
	end
end

--## TV Animation ##--

function bKeypads:TVAnimation(animEnt, duration, w, h, reverse, x, y, easeFunc)
	if animEnt.m_bTVAnimationPushed then
		animEnt.m_bTVAnimationPushed = nil
		cam.PopModelMatrix()
		return
	end
	if not duration then return end

	if not animEnt.m_tTVAnimation then
		animEnt.m_tTVAnimation = {
			Start = CurTime(),
			Matrix = Matrix()
		}
	end

	local verticalFrac = math.Clamp(math.TimeFraction(animEnt.m_tTVAnimation.Start + (duration / 2), animEnt.m_tTVAnimation.Start + duration, CurTime()), 0, 1)
	if reverse then
		verticalFrac = 1 - verticalFrac
		if verticalFrac == 0 then
			animEnt.m_bTVAnimation = nil
			return true
		end
	else
		if verticalFrac == 1 then
			animEnt.m_bTVAnimation = nil
			return true
		end
	end

	local horizontalFrac = math.Clamp(math.TimeFraction(animEnt.m_tTVAnimation.Start, animEnt.m_tTVAnimation.Start + (duration / 2), CurTime()), 0, 1) if reverse then horizontalFrac = 1 - horizontalFrac end

	if easeFunc then
		verticalFrac = easeFunc(verticalFrac)
		horizontalFrac = easeFunc(horizontalFrac)
	end

	local verticalScalar = math.max(verticalFrac, 0.05)
	local horizontalScalar = math.max(horizontalFrac, 0.05)

	local verticalTranslation = (h / 2) * (1 - verticalScalar) + ((y or 0) * (1 - verticalScalar))
	local horizontalTranslation = ((w / 2) * (1 - horizontalScalar)) + ((x or 0) * (1 - horizontalScalar))

	animEnt.m_tTVAnimation.Matrix:SetUnpacked(
		horizontalScalar, 0, 0, horizontalTranslation,
		0, verticalScalar, 0, verticalTranslation,
		0, 0, 0, 0,
		0, 0, 0, 1
	)

	cam.PushModelMatrix(animEnt.m_tTVAnimation.Matrix, true)
	animEnt.m_bTVAnimationPushed = true
	animEnt.m_bTVAnimation = true
end

do
	local LogoWhite = Material("bkeypads/logo_wide_white.png", "smooth")
	local function MatrixPaintOver(self, w, h)
		local logo_w = math.min(w - 40, 264)
		local logo_h = math.min(logo_w * (128 / 335), 100)
		surface.SetDrawColor(255,255,255,255)
		surface.SetMaterial(LogoWhite)
		surface.DrawTexturedRect((w - logo_w) / 2, (h - logo_h) / 2, logo_w, logo_h)
	end

	local function MatrixPerformLayout(self, w, h)
		self.Settings:AlignTop(5)
		self.Settings:AlignRight(5)
	end

	local function MatrixOnMousePressed(self,m)
		self._m = m
	end
	local function MatrixOnMouseReleased(self,m)
		if self._m == m and m == MOUSE_LEFT then
			gui.OpenURL("https://gmodstore.com/market/view/billys-keypads")
			surface.PlaySound("garrysmod/balloon_pop_cute.wav")
			self._m = nil
		end
	end

	function bKeypads:OpenSettings()
		for k, v in pairs(g_SpawnMenu:GetToolMenu().Items) do
			if v.Name ~= "Options" then continue end
			v.Tab:DoClick()
			for k, v in pairs(v.Panel.List.pnlCanvas:GetChildren()) do
				if v.Header:GetValue() ~= "Billy's Keypads" then continue end
				local btn = v:Find("DButton")
				btn:DoClick()
				btn:DoClickInternal()
				return
			end
			return
		end
	end

	function bKeypads:STOOLMatrix(CPanel, showCog)
		CPanel.Matrix = vgui.Create("bKeypads.Matrix", CPanel)
		CPanel.Matrix:SetTall(128)
		CPanel.Matrix:SetMatrixID("STOOL")
		CPanel.Matrix:SetBGColor(Color(0,150,255))
		CPanel.Matrix.PaintOver = MatrixPaintOver
		CPanel.Matrix:SetCursor("hand")
		CPanel.Matrix.OnMousePressed = MatrixOnMousePressed
		CPanel.Matrix.OnMouseReleased = MatrixOnMouseReleased
		CPanel:AddItem(CPanel.Matrix)

		if showCog ~= false then
			CPanel.Matrix.PerformLayout = MatrixPerformLayout

			CPanel.Matrix.Settings = vgui.Create("DImageButton", CPanel.Matrix)
			CPanel.Matrix.Settings:SetSize(16, 16)
			CPanel.Matrix.Settings:SetImage("icon16/cog.png")
			CPanel.Matrix.Settings.DoClick = bKeypads.OpenSettings
		end
	end
end

do
	local RoundedBoxColor = Color(26,26,26,225)

	local RTTexture = GetRenderTarget("GModToolgunScreen", 256, 256)

	local matWarning = CreateMaterial("bKeypads.ToolScreenNoPermissionx", "UnlitGeneric", {
		["$basetexture"] = "icon16/error.png",
		["$ignorez"] = "1",
		["$vertexalpha"] = "1",
		["$translucent"] = "1"
	})

	local TextMarkups = {}
	local _w, _h
	function bKeypads:ToolScreenWarning(text, w, h)
		render.BlurRenderTarget(RTTexture, 7, 4, 7)

		local TextMarkup = TextMarkups[text]
		if not TextMarkup or _w ~= w or _h ~= h then
			_w, _h = w, h
			TextMarkups[text] = bKeypads.markup.Parse("<font=bKeypads.ToolScreenNoPermission>" .. bKeypads.markup.Escape(text) .. "</font>", (w * .85) - 20)
			TextMarkup = TextMarkups[text]
		end

		local x,y = (w - (w * .85)) / 2, (h - (TextMarkup:GetHeight() + 20) + 32 + 10) / 2

		RoundedBoxColor.r = Lerp(math.Remap(math.cos(SysTime() * 2 * math.pi), -1, 1, 0, 1), 26, 255)
		draw.RoundedBox(5, x, y, w * .85, TextMarkup:GetHeight() + 20, RoundedBoxColor)

		TextMarkup:Draw(x + 10, y + 10, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, 255, TEXT_ALIGN_CENTER)

		surface.SetMaterial(matWarning)
		surface.SetDrawColor(255,255,255,255)
		surface.DrawTexturedRect((w - 32) / 2, y - 32 - 15, 32, 32)
	end

	function bKeypads:ToolScreenNoPermission(w,h)
		return bKeypads:ToolScreenWarning(bKeypads.L("ToolScreenNoPermission"), w, h)
	end

	function bKeypads:ToolScreenNoPermissionEnt(w,h)
		return bKeypads:ToolScreenWarning(bKeypads.L("ToolScreenNoPermissionEnt"), w, h)
	end
end

do
	local function DermaMenuOption_ColorPaint(self,w,h)
		surface.SetDrawColor(self.DermaMenuOption_Color)
		surface.DrawRect(0,0,w,h)
	end
	bKeypads.DermaMenuOption_Color = function(option, color)
		option:SetIcon("icon16/box.png")
		option.m_Image.DermaMenuOption_Color = color
		option.m_Image.Paint = DermaMenuOption_ColorPaint
	end
end

do
	local padding = 20
	function bKeypads:CreateTooltipFont()
		local size = bKeypads.Settings:Get("tooltip_text_size")

		local dyslexia = bKeypads.Settings:Get("dyslexia")
		local dyslexia_weight = dyslexia and 700 or nil
		size = dyslexia and math.max(size, 20) or size

		surface.CreateFont("bKeypads.Tooltip", {
			font = dyslexia and "Comic Sans MS" or "Verdana",
			size = size,
			shadow = true,
			weight = dyslexia_weight
		})

		padding = math.min(math.floor(size * (20 / 14)), 20)
	end
	bKeypads:CreateTooltipFont()

	local BGColor = Color(0, 0, 0, 240)

	hook.Add("DrawOverlay", "bKeypads.Tooltip", function()
		local hovered = vgui.GetHoveredPanel()
		if not IsValid(hovered) or not hovered.bKeypads_Tooltip or (hovered.IsEnabled and not hovered:IsEnabled()) then return end

		local mX, mY = gui.MousePos()
		local text = hovered.bKeypads_Tooltip

		surface.SetFont("bKeypads.Tooltip")
		local w, h = surface.GetTextSize(text)
		local bgW, bgH = w + padding, h + (padding / 2)
		local x, y = math.Clamp(mX - (bgW / 2), 0, ScrW() - bgW), math.Clamp(mY + 20 + 5, 0, ScrH() - bgH)

		draw.RoundedBox(4, x, y, bgW, bgH, BGColor)

		draw.DrawText(text, "bKeypads.Tooltip", x + (padding / 2) + (w / 2), y + (padding / 2 / 2), bKeypads.COLOR.WHITE, TEXT_ALIGN_CENTER)
	end)

	function bKeypads:RecursiveTooltip(tooltip, ...)
		for _, pnl in ipairs({...}) do
			pnl.bKeypads_Tooltip = tooltip
			for _, c in ipairs(pnl:GetChildren()) do
				if not IsValid(c) then continue end
				bKeypads:RecursiveTooltip(tooltip, c)
			end
		end
		return ...
	end
end

local function NodeColorPaint(self,w,h)
	surface.SetDrawColor(self.NodeColor)
	surface.DrawRect(0,0,w,h)
end

do
	local function AvatarImageNode(node, steamid64)
		node.Icon.Paint = nil
		node.Icon.AvatarImage = vgui.Create("AvatarImage", node.Icon)
		node.Icon.AvatarImage:Dock(FILL)
		node.Icon.AvatarImage:SetSteamID(steamid64, 32)
	end

	local function AvatarImageLine(line, steamid64)
		line.AvatarImage = vgui.Create("AvatarImage", line)
		line.AvatarImage:SetSize(17,17)
		line.AvatarImage:SetSteamID(steamid64, 32)
	end

	local function OnNodeSelected(self, node)
		if not node.SteamID64 then
			node:SetExpanded(not node.m_bExpanded)
			node:SetSelected(false)
		end
	end

	bKeypads.PlayerSelector = {}

	do
		local function serialize(f)
			for steamid64, data in pairs(bKeypads.PlayerSelector.Recent) do
				f:Write(steamid64)
				f:WriteULong(data[1])
				if isstring(data[2]) then
					f:WriteByte(#data[2])
					f:Write(data[2])
				else
					f:WriteByte(0)
				end
			end

			bKeypads.KeypadData.File:Close("bkeypads/player_selector_recent.dat", "DATA")
		end
		function bKeypads.PlayerSelector:SerializeRecent()
			local succ = pcall(serialize, bKeypads.KeypadData.File:Open("bkeypads/player_selector_recent.dat", true, "DATA"))
			return succ
		end
	end

	do
		local function deserialize(f)
			local deserialized = {}

			while (f:Tell() < f:Size()) do
				local steamid64, last_seen, nick = f:Read(17), f:ReadULong(), f:Read(f:ReadByte())
				deserialized[steamid64] = {last_seen, nick and #nick > 0 and nick or nil}
				if not deserialized[steamid64][2] then
					steamworks.RequestPlayerInfo(steamid64)
				end
			end

			bKeypads.KeypadData.File:Close("bkeypads/player_selector_recent.dat", "DATA")

			return deserialized
		end
		function bKeypads.PlayerSelector:DeserializeRecent()
			local succ, deserialized = pcall(deserialize, bKeypads.KeypadData.File:Open("bkeypads/player_selector_recent.dat", false, "DATA"))
			if succ then
				return deserialized
			end
		end
	end

	bKeypads.PlayerSelector.Recent = {}
	if file.Exists("bkeypads/player_selector_recent.dat", "DATA") then
		bKeypads.PlayerSelector.Recent = bKeypads.PlayerSelector:DeserializeRecent()
		if not bKeypads.PlayerSelector.Recent then
			bKeypads.PlayerSelector.Recent = {}
			file.Delete("bkeypads/player_selector_recent.dat")
		end
	end

	function bKeypads.PlayerSelector:LookupName(steamid64)
		if bKeypads.PlayerSelector.Recent[steamid64] and bKeypads.PlayerSelector.Recent[steamid64][2] then
			return bKeypads.PlayerSelector.Recent[steamid64] and bKeypads.PlayerSelector.Recent[steamid64][2]
		else
			local steamName = steamworks.GetPlayerName(steamid64)
			if steamName == "[unknown]" or #steamName == 0 then
				steamworks.RequestPlayerInfo(steamid64)
				return nil
			else
				return steamName
			end
		end
	end

	function bKeypads.PlayerSelector:Open(callback)
		if IsValid(self.UI) then
			self.UI:Close()
		end

		local SelectedPlayers = {}

		local function PlayerNodeMouseDown(self)
			self:GetParent():SetSelected(true)
			self.m_mDown = true
		end
		local function PlayerNodeMouseUp(nodeBtn)
			local node = nodeBtn:GetParent()
			if nodeBtn.m_mDown then
				SelectedPlayers[node.SteamID64] = node.Nick
				self.UI.List.Players:Refresh()
			end
			node:SetSelected(false)
			nodeBtn.m_mDown = nil
		end
		local function PlayerNodeClickBind(node)
			node.Label.OnMousePressed = PlayerNodeMouseDown
			node.Label.OnMouseReleased = PlayerNodeMouseUp
		end

		self.UI = vgui.Create("DFrame")
		self.UI:SetDrawOnTop(true)
		self.UI:SetSize(700,500)
		self.UI:SetTitle("Billy's Keypads - " .. L"PlayersSelector")
		self.UI:SetIcon("icon16/group.png")
		self.UI:Center()
		self.UI:MakePopup()
		self.UI:DockPadding(10, 24 + 10, 10, 10)
		self.UI:MoveToFront()
		self.UI:DoModal()
		self.UI.OnClose = function()
			callback({})
			bKeypads.PlayerSelector.UI = nil
		end

		self.UI.List = vgui.Create("DPanel", self.UI)
		self.UI.List:Dock(RIGHT)
		self.UI.List:DockMargin(10,0,0,0)
		self.UI.List:SetWide(350)
		self.UI.List.Paint = nil

			self.UI.List.Done = vgui.Create("DButton", self.UI.List)
			self.UI.List.Done:Dock(TOP)
			self.UI.List.Done:DockMargin(0,0,0,10)
			self.UI.List.Done:SetTall(25)
			self.UI.List.Done:SetText(L"Done")
			self.UI.List.Done:SetIcon("icon16/accept.png")
			self.UI.List.Done:SetDisabled(true)
			self.UI.List.Done.DoClick = function()
				for steamid64, nick in pairs(SelectedPlayers) do
					bKeypads.PlayerSelector.Recent[steamid64] = {os.time(), nick}
				end
				bKeypads.PlayerSelector:SerializeRecent()

				callback(SelectedPlayers)
				self.UI:Close()
				bKeypads.PlayerSelector.UI = nil

				surface.PlaySound("garrysmod/save_load2.wav")
			end

			self.UI.List.Players = vgui.Create("DListView", self.UI.List)
			self.UI.List.Players:Dock(FILL)
			self.UI.List.Players:DockMargin(0,0,0,5)
			local col = self.UI.List.Players:AddColumn("") col:SetMaxWidth(17) col:SetMinWidth(17)
			self.UI.List.Players:AddColumn(L"Name")
			self.UI.List.Players:AddColumn("SteamID")
			self.UI.List.Players:SetMultiSelect(false)
			self.UI.List.Players.OnRowSelected = function(_, lineID, line)
				if input.IsMouseDown(MOUSE_RIGHT) then return end

				surface.PlaySound("garrysmod/ui_return.wav")

				local DMenu = DermaMenu(nil, self.UI)

					DMenu:AddOption(L"ViewProfile", function()
						surface.PlaySound("garrysmod/balloon_pop_cute.wav")
						gui.OpenURL("https://steamcommunity.com/profiles/" .. line.SteamID64)
					end):SetIcon("icon16/page_copy.png")

					DMenu:AddOption(L"CopySteamID", function()
						if GAS then
							GAS:SetClipboardText(util.SteamIDFrom64(line.SteamID64))
						else
							surface.PlaySound("garrysmod/content_downloaded.wav")
							SetClipboardText(util.SteamIDFrom64(line.SteamID64))
						end
					end):SetIcon("icon16/page_copy.png")

					DMenu:AddOption(L"CopySteamID64", function()
						if GAS then
							GAS:SetClipboardText(line.SteamID64)
						else
							surface.PlaySound("garrysmod/content_downloaded.wav")
							SetClipboardText(line.SteamID64)
						end
					end):SetIcon("icon16/page_copy.png")

					DMenu:AddOption(L"Remove", function()
						self.UI.List.Players.OnRowRightClick(_, lineID, line)
					end):SetIcon("icon16/delete.png")

				DMenu:Open()
			end
			self.UI.List.Players.OnRowRightClick = function(_, lineID, line)
				SelectedPlayers[line.SteamID64] = nil
				self.UI.List.Players:RemoveLine(lineID)
				self.UI.List.Done:SetDisabled(table.IsEmpty(SelectedPlayers))
				surface.PlaySound("friends/friend_join.wav")
			end
			self.UI.List.Players.Refresh = function()
				local prevLines = #self.UI.List.Players:GetLines()

				self.UI.List.Players:Clear()
				self.UI.List.Done:SetDisabled(true)
				for steamid64, nick in SortedPairsByValue(SelectedPlayers) do
					self.UI.List.Done:SetDisabled(false)
					local line = self.UI.List.Players:AddLine("", nick == 0 and L"Unknown" or nick == 1 and L"LoadingEllipsis" or nick or L"Unknown", util.SteamIDFrom64(steamid64))
					line.SteamID64 = steamid64
					AvatarImageLine(line, steamid64)
				end

				if #self.UI.List.Players:GetLines() > prevLines then
					surface.PlaySound("garrysmod/ui_click.wav")
				end
			end

			self.UI.List.SteamIDFinder = vgui.Create("DButton", self.UI.List)
			self.UI.List.SteamIDFinder:SetText(L"SteamIDFinder")
			self.UI.List.SteamIDFinder:SetIcon("icon16/world.png")
			self.UI.List.SteamIDFinder:Dock(BOTTOM)
			self.UI.List.SteamIDFinder:SetTall(25)
			self.UI.List.SteamIDFinder.DoClick = function()
				surface.PlaySound("garrysmod/balloon_pop_cute.wav")
				gui.OpenURL("https://steamid.uk")
			end

			self.UI.List.ManualSteamID = vgui.Create("DPanel", self.UI.List)
			self.UI.List.ManualSteamID.Paint = nil
			self.UI.List.ManualSteamID:Dock(BOTTOM)
			self.UI.List.ManualSteamID:DockMargin(0,0,0,5)
			self.UI.List.ManualSteamID:SetTall(25)

				self.UI.List.ManualSteamID.TextEntry = vgui.Create("DTextEntry", self.UI.List.ManualSteamID)
				self.UI.List.ManualSteamID.TextEntry:DockMargin(0,0,-1,0)
				self.UI.List.ManualSteamID.TextEntry:Dock(FILL)
				self.UI.List.ManualSteamID.TextEntry:SetPlaceholderText(L"ManualSteamID")

				self.UI.List.ManualSteamID.Add = vgui.Create("DButton", self.UI.List.ManualSteamID)
				self.UI.List.ManualSteamID.Add:Dock(RIGHT)
				self.UI.List.ManualSteamID.Add:SetSize(25,25)
				self.UI.List.ManualSteamID.Add:SetText("+")
				local SteamworksTimeoutTimers = {}
				self.UI.List.ManualSteamID.Add.OnRemove = function()
					for steamid64 in pairs(SteamworksTimeoutTimers) do
						timer.Remove("bKeypads.PlayerSelector.ManualSteamID.SteamworksTimeout:" .. steamid64)
					end
				end

				local textInput
				self.UI.List.ManualSteamID.Add.Parsed = function(_, steamid64, requestTextInput)
					if not IsValid(self.UI) or (requestTextInput ~= nil and requestTextInput ~= textInput) then return end

					local ply = bKeypads.player.GetBySteamID64(steamid64)

					local nick = IsValid(ply) and ply:Nick() or 1

					SelectedPlayers[steamid64] = nick
					self.UI.List.Players:Refresh()

					if nick == 1 then
						SteamworksTimeoutTimers[steamid64] = true
						timer.Create("bKeypads.PlayerSelector.ManualSteamID.SteamworksTimeout:" .. steamid64, 5, 1, function()
							if not IsValid(self.UI) then return end
							SteamworksTimeoutTimers[steamid64] = nil
							if SelectedPlayers[steamid64] then
								local nick = steamworks.GetPlayerName(steamid64)
								if #nick > 0 and nick ~= "[unknown]" then
									SelectedPlayers[steamid64] = nick
								else
									SelectedPlayers[steamid64] = 0
								end
								self.UI.List.Players:Refresh()
							end
						end)
						steamworks.RequestPlayerInfo(steamid64, function(steamName)
							if not IsValid(self.UI) then return end
							timer.Remove("bKeypads.PlayerSelector.ManualSteamID.SteamworksTimeout:" .. steamid64)
							SteamworksTimeoutTimers[steamid64] = nil
							if SelectedPlayers[steamid64] then
								SelectedPlayers[steamid64] = steamName or 0
								self.UI.List.Players:Refresh()
							end
						end)
					end

					self.UI.List.ManualSteamID.TextEntry:SetValue("")
					self.UI.List.ManualSteamID.Add:SetDisabled(false)
					self.UI.List.ManualSteamID.TextEntry:SetDisabled(false)
				end

				self.UI.List.ManualSteamID.Add.Error = function(_, txt)
					surface.PlaySound("buttons/button2.wav")
					Derma_Message(txt, L"PlayersSelector", L"Dismiss")
					self.UI.List.ManualSteamID.Add:SetDisabled(false)
					self.UI.List.ManualSteamID.TextEntry:SetDisabled(false)
				end

				self.UI.List.ManualSteamID.Add.DoClick = function()
					textInput = string.Trim(self.UI.List.ManualSteamID.TextEntry:GetValue())
					if #textInput == 0 then return end

					self.UI.List.ManualSteamID.Add:SetDisabled(true)
					self.UI.List.ManualSteamID.TextEntry:SetDisabled(true)

					if textInput:upper():match("^STEAM_%d:%d+:%d+$") then
						return self.UI.List.ManualSteamID.Add:Parsed(util.SteamIDTo64(textInput:upper()))
					elseif textInput:match("^7656119%d+$") then
						return self.UI.List.ManualSteamID.Add:Parsed(textInput)
					else
						local url = textInput:lower()
						if (
							url:match("^http://steamcommunity.com/") or
							url:match("^https://steamcommunity.com/") or
							url:match("^http://www.steamcommunity.com/") or
							url:match("^https://www.steamcommunity.com/") or
							url:match("^steamcommunity%.com/")
						) then
							local steamid64 = url:match("/profiles/(7656119%d+)$")
							if steamid64 then
								return self.UI.List.ManualSteamID.Add:Parsed(steamid64)
							else
								local customURL = url:match("/id/(.-)$")
								if customURL then
									local requestTextInput = textInput
									return http.Fetch("https://www.steamcommunity.com/id/" .. customURL, function(body, size, headers, httpCode)
										if httpCode == 200 then
											local steamid64 = body:match("\"steamid\":\"(7656119%d+)\"")
											if steamid64 then
												self.UI.List.ManualSteamID.Add:Parsed(steamid64, requestTextInput)
											else
												self.UI.List.ManualSteamID.Add:Error(L"ManualSteamIDProfileError")
											end
										elseif httpCode == 404 then
											self.UI.List.ManualSteamID.Add:Error(L"ManualSteamIDProfileNotFound")
										else
											self.UI.List.ManualSteamID.Add:Error(L"ManualSteamIDNetworkError")
										end
									end, function()
										self.UI.List.ManualSteamID.Add:Error(L"ManualSteamIDNetworkError")
									end)
								end
							end
						end
					end

					self.UI.List.ManualSteamID.Add:Error((L"ManualSteamIDError"):format(LocalPlayer():SteamID(), LocalPlayer():SteamID64(), "https://steamcommunity.com/profiles/" .. LocalPlayer():SteamID64(), "https://steamcommunity.com/id/DESTROYER_OF_THOTS"))
				end

		self.UI.SelectPlayers = vgui.Create("DPanel", self.UI)
		self.UI.SelectPlayers.Paint = nil
		self.UI.SelectPlayers:Dock(FILL)

			self.UI.RefreshBtn = vgui.Create("DButton", self.UI.SelectPlayers)
			self.UI.RefreshBtn:Dock(TOP)
			self.UI.RefreshBtn:DockMargin(0,0,0,10)
			self.UI.RefreshBtn:SetTall(25)
			self.UI.RefreshBtn:SetIcon("icon16/arrow_refresh.png")
			self.UI.RefreshBtn:SetText(L"Refresh")
			self.UI.RefreshBtn.DoClick = function()
				if self.UI.SelectPlayers.Tabs.Nearby.Activated then
					self.UI.SelectPlayers.Tabs.Nearby:Refresh()
				end
				if self.UI.SelectPlayers.Tabs.Online.Activated then
					self.UI.SelectPlayers.Tabs.Online:Refresh()
				end
				if self.UI.SelectPlayers.Tabs.Recent.Activated then
					self.UI.SelectPlayers.Tabs.Recent:Refresh()
				end
				if self.UI.SelectPlayers.Tabs.Search.Activated then
					self.UI.SelectPlayers.Tabs.Search:Refresh()
					self.UI.SelectPlayers.Tabs.Search.TextEntry:SearchTermUpdated()
				end
			end

			self.UI.SelectPlayers.Tabs = vgui.Create("DPropertySheet", self.UI.SelectPlayers)
			self.UI.SelectPlayers.Tabs:Dock(FILL)
			self.UI.SelectPlayers.Tabs.OnActiveTabChanged = function(self, old, new)
				local pnl = new:GetPanel()
				if not pnl.Activated then
					pnl.Activated = true
					pnl:Refresh()
				end
			end

				self.UI.SelectPlayers.Tabs.Nearby = vgui.Create("DTree", self.UI.SelectPlayers.Tabs)
				self.UI.SelectPlayers.Tabs.Nearby.Activated = true
				self.UI.SelectPlayers.Tabs.Nearby.OnNodeSelected = OnNodeSelected
				self.UI.SelectPlayers.Tabs.Nearby.Refresh = function()
					self.UI.SelectPlayers.Tabs.Nearby:Clear()

					local FriendsNode = self.UI.SelectPlayers.Tabs.Nearby:AddNode(L"Friends", "icon16/emoticon_happy.png")
					local PlayersNode = self.UI.SelectPlayers.Tabs.Nearby:AddNode(L"Players", "icon16/group.png")

					FriendsNode:SetExpanded(true)
					PlayersNode:SetExpanded(true)

					local has_friend_nearby = false

					for _, ply in ipairs(player.GetHumans()) do
						if ply:GetPos():Distance(LocalPlayer():GetPos()) <= 500 then
							local ParentNode
							if ply:GetFriendStatus() == "friend" then
								has_friend_nearby = true
								ParentNode = FriendsNode
							else
								ParentNode = PlayersNode
							end

							local node = ParentNode:AddNode(ply:Nick(), "icon16/box.png")
							node.SteamID64 = ply:SteamID64()
							node.Nick = ply:Nick()
							AvatarImageNode(node, ply:SteamID64())
							PlayerNodeClickBind(node)
						end
					end

					if not has_friend_nearby then
						FriendsNode:Remove()
					end
				end

			self.UI.SelectPlayers.Tabs:AddSheet(L"Nearby", self.UI.SelectPlayers.Tabs.Nearby, "icon16/map.png")

				self.UI.SelectPlayers.Tabs.Online = vgui.Create("DTree", self.UI.SelectPlayers.Tabs)
				self.UI.SelectPlayers.Tabs.Online.OnNodeSelected = OnNodeSelected
				self.UI.SelectPlayers.Tabs.Online.Refresh = function()
					self.UI.SelectPlayers.Tabs.Online:Clear()

					local FriendsNode = self.UI.SelectPlayers.Tabs.Online:AddNode(L"Friends", "icon16/emoticon_happy.png")
					local PlayersNode = self.UI.SelectPlayers.Tabs.Online:AddNode(L"Players", "icon16/group.png")

					FriendsNode:SetExpanded(true)
					PlayersNode:SetExpanded(true)

					local has_friend_online = false

					local TeamsNode = self.UI.SelectPlayers.Tabs.Online:AddNode(DarkRP and L"Jobs" or L"Teams", DarkRP and "icon16/user_gray.png" or "icon16/flag_purple.png")
					TeamsNode:SetExpanded(true)
					local TeamsNodes = {}
					if DarkRP then
						for _, category in SortedPairsByMemberValue(DarkRP.getCategories().jobs, "name") do
							if not table.IsEmpty(category.members) then
								local categoryNode
								for _, job in SortedPairsByMemberValue(category.members, "name") do
									if #team.GetPlayers(job.team) > 0 then
										if categoryNode == nil then
											categoryNode = TeamsNode:AddNode(category.name, "icon16/box.png")
											categoryNode.Icon.NodeColor = category.color
											categoryNode.Icon.Paint = NodeColorPaint
										end
										TeamsNodes[job.team] = categoryNode:AddNode(job.name, "icon16/box.png")
										TeamsNodes[job.team].Icon.NodeColor = job.color
										TeamsNodes[job.team].Icon.Paint = NodeColorPaint
									end
								end
							end
						end
					else
					for i, teamTbl in SortedPairsByMemberValue(team.GetAllTeams(), "Name") do
							if #team.GetPlayers(i) > 0 then
								TeamsNodes[i] = TeamsNode:AddNode(teamTbl.Name, "icon16/box.png")
								TeamsNodes[i].Icon.NodeColor = teamTbl.Color
								TeamsNodes[i].Icon.Paint = NodeColorPaint
							end
						end
					end

					local players = {}
					for _, ply in ipairs(player.GetHumans()) do
						players[ply] = ply:Nick()
					end
					for ply in SortedPairsByValue(players) do
						local ParentNode
						if ply:GetFriendStatus() == "friend" then
							has_friend_online = true
							ParentNode = FriendsNode
						else
							ParentNode = PlayersNode
						end

						for _, ParentNode in ipairs({ParentNode, TeamsNodes[ply:Team()]}) do
							local node = ParentNode:AddNode(ply:Nick(), "icon16/box.png")
							node.SteamID64 = ply:SteamID64()
							node.Nick = ply:Nick()
							AvatarImageNode(node, ply:SteamID64())
							PlayerNodeClickBind(node)
						end
					end

					if not has_friend_online then
						FriendsNode:Remove()
					end
				end

			self.UI.SelectPlayers.Tabs:AddSheet(L"Online", self.UI.SelectPlayers.Tabs.Online, "icon16/world.png")

				self.UI.SelectPlayers.Tabs.Recent = vgui.Create("DTree", self.UI.SelectPlayers.Tabs.Recent)
				self.UI.SelectPlayers.Tabs.Recent.OnNodeSelected = OnNodeSelected
				self.UI.SelectPlayers.Tabs.Recent.Refresh = function()
					self.UI.SelectPlayers.Tabs.Recent:Clear()

					local OnlineNode = self.UI.SelectPlayers.Tabs.Recent:AddNode(L"Online", "icon16/status_online.png")
					local OfflineNode = self.UI.SelectPlayers.Tabs.Recent:AddNode(L"Offline", "icon16/status_offline.png")

					OnlineNode:SetExpanded(true)

					for steamid64, data in SortedPairsByMemberValue(bKeypads.PlayerSelector.Recent, 2) do
						local ply = bKeypads.player.GetBySteamID64(steamid64)
						local ParentNode = IsValid(ply) and OnlineNode or OfflineNode

						local nick = IsValid(ply) and ply:Nick() or bKeypads.PlayerSelector:LookupName(steamid64)

						local node = ParentNode:AddNode(nick)
						node.SteamID64 = steamid64
						node.Nick = nick
						AvatarImageNode(node, steamid64)
						PlayerNodeClickBind(node)
					end
				end

			self.UI.SelectPlayers.Tabs:AddSheet(L"Recent", self.UI.SelectPlayers.Tabs.Recent, "icon16/clock.png")

			self.UI.SelectPlayers.Tabs.Search = vgui.Create("DPanel", self.UI.SelectPlayers.Tabs)
			self.UI.SelectPlayers.Tabs.Search.Paint = nil

				self.UI.SelectPlayers.Tabs.Search.TextEntry = vgui.Create("DTextEntry", self.UI.SelectPlayers.Tabs.Search)
				self.UI.SelectPlayers.Tabs.Search.TextEntry:Dock(TOP)
				self.UI.SelectPlayers.Tabs.Search.TextEntry:DockMargin(0, 0, 0, 10)
				self.UI.SelectPlayers.Tabs.Search.TextEntry:SetTall(25)
				self.UI.SelectPlayers.Tabs.Search.TextEntry:SetPlaceholderText(L"SearchEllipsis")
				self.UI.SelectPlayers.Tabs.Search.TextEntry:SetUpdateOnType(true)
				self.UI.SelectPlayers.Tabs.Search.TextEntry.SearchTermUpdated = function()
					local searchTerm = string.Trim(self.UI.SelectPlayers.Tabs.Search.TextEntry:GetValue()):lower()
					for _, line in ipairs(self.UI.SelectPlayers.Tabs.Search.Table:GetLines()) do
						line:SetVisible(#searchTerm == 0 or string.Trim(line.Columns[2]:GetText()):lower():find(searchTerm) ~= nil)
					end
					self.UI.SelectPlayers.Tabs.Search.Table:InvalidateLayout()
				end
				self.UI.SelectPlayers.Tabs.Search.TextEntry.OnValueChange = self.UI.SelectPlayers.Tabs.Search.TextEntry.SearchTermUpdated
				self.UI.SelectPlayers.Tabs.Search.TextEntry.OnFocusChanged = self.UI.SelectPlayers.Tabs.Search.TextEntry.SearchTermUpdated

				self.UI.SelectPlayers.Tabs.Search.Table = vgui.Create("DListView", self.UI.SelectPlayers.Tabs.Search)
				self.UI.SelectPlayers.Tabs.Search.Table:Dock(FILL)
				local col = self.UI.SelectPlayers.Tabs.Search.Table:AddColumn("") col:SetMinWidth(17) col:SetMaxWidth(17)
				self.UI.SelectPlayers.Tabs.Search.Table:AddColumn(L"Name")
				self.UI.SelectPlayers.Tabs.Search.Table:AddColumn("SteamID")
				self.UI.SelectPlayers.Tabs.Search.Table:AddColumn(L"Online")

				self.UI.SelectPlayers.Tabs.Search.Refresh = function()
					self.UI.SelectPlayers.Tabs.Search.Table:Clear()

					local mergedPlayers = {}
					for steamid64, data in pairs(bKeypads.PlayerSelector.Recent) do
						local ply = bKeypads.player.GetBySteamID64(steamid64)
						local nick = IsValid(ply) and ply:Nick() or bKeypads.PlayerSelector:LookupName(steamid64)
						mergedPlayers[steamid64] = nick
					end
					for _, ply in ipairs(player.GetHumans()) do
						mergedPlayers[ply:SteamID64()] = ply:Nick()
					end

					for steamid64, nick in SortedPairsByValue(mergedPlayers) do
						local line = self.UI.SelectPlayers.Tabs.Search.Table:AddLine("", nick, util.SteamIDFrom64(steamid64), IsValid(bKeypads.player.GetBySteamID64(steamid64)) and L"Online" or L"Offline")
						line.SteamID64 = steamid64
						line.Nick = nick
						AvatarImageLine(line, steamid64)
					end
				end

				self.UI.SelectPlayers.Tabs.Search.Table.OnRowSelected = function()
					for _, line in ipairs(self.UI.SelectPlayers.Tabs.Search.Table:GetSelected()) do
						SelectedPlayers[line.SteamID64] = line.Nick
					end
					self.UI.List.Players:Refresh()
				end

			self.UI.SelectPlayers.Tabs:AddSheet(L"Search", self.UI.SelectPlayers.Tabs.Search, "icon16/magnifier.png")

		self.UI.RefreshBtn:DoClick()
		return self.UI
	end
end

do

	bKeypads.JobSelector = {}
	function bKeypads.JobSelector:Open(callback)
		if IsValid(self.UI) then
			self.UI:Close()
		end

		local SelectedJobCommands = {}

		self.UI = vgui.Create("DFrame")
		self.UI:SetDrawOnTop(true)
		self.UI:SetSize(300,350)
		self.UI:SetTitle("bKeypads - " .. L"JobsSelector")
		self.UI:SetIcon("icon16/user_gray.png")
		self.UI:Center()
		self.UI:MakePopup()
		self.UI:MoveToFront()
		self.UI:DoModal()
		self.UI.OnClose = function()
			callback({})
			bKeypads.JobSelector.UI = nil
		end

		self.UI.Done = vgui.Create("DButton", self.UI)
		self.UI.Done:Dock(TOP)
		self.UI.Done:DockMargin(0,0,0,5)
		self.UI.Done:SetDisabled(true)
		self.UI.Done:SetText(L"Done")
		self.UI.Done:SetIcon("icon16/accept.png")
		self.UI.Done.DoClick = function()
			callback(table.GetKeys(SelectedJobCommands))
			self.UI:Close()
			bKeypads.JobSelector.UI = nil
			surface.PlaySound("garrysmod/save_load2.wav")
		end

		self.UI.JobTree = vgui.Create("DTree", self.UI)
		self.UI.JobTree:Dock(FILL)

		self.UI.JobTree.OnNodeSelected = function(self, node)
			if not node.JobCommand then
				node:SetExpanded(not node.m_bExpanded)
				node:SetSelected(false)
			else
				if SelectedJobCommands[node.JobCommand] then
					SelectedJobCommands[node.JobCommand] = nil
					node:SetSelected(false)
					surface.PlaySound("friends/friend_join.wav")
				else
					SelectedJobCommands[node.JobCommand] = node
					surface.PlaySound("garrysmod/ui_click.wav")
				end
				for command, node in pairs(SelectedJobCommands) do
					node:SetSelected(true)
				end
				bKeypads.JobSelector.UI.Done:SetDisabled(table.IsEmpty(SelectedJobCommands))
			end
		end

		for _, category in SortedPairsByMemberValue(DarkRP.getCategories().jobs, "name") do
			if not table.IsEmpty(category.members) then
				local categoryNode = self.UI.JobTree:AddNode(category.name, "icon16/box.png")
				categoryNode.Icon.NodeColor = category.color
				categoryNode.Icon.Paint = NodeColorPaint
				for _, job in SortedPairsByMemberValue(category.members, "name") do
					local jobNode = categoryNode:AddNode(job.name, "icon16/box.png")
					jobNode.Icon.NodeColor = job.color
					jobNode.Icon.Paint = NodeColorPaint
					jobNode.JobCommand = job.command
				end
			end
		end

		return self.UI
	end
end

--## Dyslexia ##--

function bKeypads.RecursiveDyslexia(pnl) -- R E C U R S I V E   D Y S L E X I A
	if pnl.SetFont and pnl.GetFont and pnl:GetFont() == "DermaDefault" or pnl:GetFont() == "DermaDefaultBold" then
		pnl:SetFont("bKeypads.DermaDefaultDyslexia")
		pnl:InvalidateLayout()
		pnl:InvalidateParent()
	end
	if pnl.GetChildren then
		for _, c in ipairs(pnl:GetChildren()) do
			bKeypads.RecursiveDyslexia(c)
		end
	end
end
hook.Add("bKeypads.BuildCPanel", "bKeypads.Dyslexia", function(CPanel)
	if not bKeypads.Settings:Get("dyslexia") then return end
	bKeypads.RecursiveDyslexia(CPanel)
end)]=])
A("addons/gms_bkeypads/lua/","bkeypads/lang/_gmod_langs.lua",[=[
return {
	["en"] = "english",
	["en-PT"] = "english",
	["ru"] = "russian",
	["fr"] = "french",
	["de"] = "german",
}]=])


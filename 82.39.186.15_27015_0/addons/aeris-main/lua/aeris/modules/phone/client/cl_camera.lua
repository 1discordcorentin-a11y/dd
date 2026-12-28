-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/phone/client/cl_camera.lua
local Phone = Aeris.Phone
local CFG = Phone.Config.Photo
local POSE = Phone.POSE

Phone.Camera = Phone.Camera or {}

local Camera = Phone.Camera

local PREVIEW_INTERVAL = 1 / 30
local ZOOM_STEP = 5
local FLASH_TIME = 0.35
local SHOT_DELAY = 0.6
local LENS_FORWARD = 5
local SELFIE_OFFSET = Vector(25, -3, 3)
local SELFIE_LOOK = Vector(0, 0, 0.5)
local WALL_MARGIN = 3
local ASPECT = CFG.Width / CFG.Height

local function CreateTarget(sName, iWidth, iHeight)
	return GetRenderTargetEx(sName, iWidth, iHeight, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_SEPARATE, 0, 0,
		IMAGE_FORMAT_BGRA8888)
end

local rtView = CreateTarget("aeris_phone_camera", CFG.Width, CFG.Height)
local rtThumb = CreateTarget("aeris_phone_thumb", CFG.ThumbWidth, CFG.ThumbHeight)

Camera.mView = CreateMaterial("aeris_phone_camera_view", "UnlitGeneric", {["$basetexture"] = rtView:GetName()})
Camera.flFOV = Camera.flFOV or CFG.MaxFOV

function Camera:IsOpen()
	return self.bOpen == true and Phone:IsHolding()
end

function Camera:Open()
	self.bOpen, self.bSelfie = true, false
	self.flFOV = CFG.MaxFOV
	Phone:SetPose(POSE.PHOTO)
end

function Camera:Close()
	self.bOpen = false
	if Phone.iPose == POSE.PHOTO or Phone.iPose == POSE.SELFIE then Phone:SetPose(POSE.USE) end
end

function Camera:Flip()
	self.bSelfie = not self.bSelfie
	self.flFlipped = RealTime()
	Phone:SetPose(self.bSelfie and POSE.SELFIE or POSE.PHOTO)
	Phone:PlaySound("Key", 0.4)
end

function Camera:Zoom(iDirection)
	if self.bSelfie then return end

	self.flFOV = math.Clamp(self.flFOV - iDirection * ZOOM_STEP, CFG.MinFOV, CFG.MaxFOV)
end

function Camera:GetZoom()
	return math.tan(math.rad(CFG.MaxFOV / 2)) / math.tan(math.rad(self.flFOV / 2))
end

function Camera:GetFlash()
	return math.max(1 - (RealTime() - (self.flShot or 0)) / FLASH_TIME, 0)
end

local function GetView()
	local ply = LocalPlayer()
	local vecEye, angEye = ply:EyePos(), ply:EyeAngles()
	if not Camera.bSelfie then return vecEye + angEye:Forward() * LENS_FORWARD, angEye, Camera.flFOV end

	local vecLens = LocalToWorld(SELFIE_OFFSET, angle_zero, vecEye, angEye)
	local tTrace = util.TraceLine({start = vecEye, endpos = vecLens, filter = ply, mask = MASK_SOLID_BRUSHONLY})
	if tTrace.Hit then vecLens = tTrace.HitPos + (vecEye - vecLens):GetNormalized() * WALL_MARGIN end

	return vecLens, (vecEye + SELFIE_LOOK - vecLens):Angle(), CFG.SelfieFOV
end

local function RenderScene(rtTarget, iWidth, iHeight)
	local vecOrigin, angView, flFOV = GetView()
	local tThirdPerson = Aeris.ThirdPerson
	local iMode = tThirdPerson.Mode
	if Camera.bSelfie then tThirdPerson.Mode = 1 end

	Phone.bRenderingCamera, Phone.bRenderingSelfie = true, Camera.bSelfie
	render.PushRenderTarget(rtTarget)
	render.Clear(0, 0, 0, 255, true, true)
	render.RenderView({
		origin = vecOrigin,
		angles = angView,
		x = 0,
		y = 0,
		w = iWidth,
		h = iHeight,
		aspectratio = ASPECT,
		fov = flFOV,
		drawhud = false,
		drawviewmodel = false,
		drawviewer = Camera.bSelfie,
		dopostprocess = false,
	})
	render.PopRenderTarget()
	Phone.bRenderingCamera, Phone.bRenderingSelfie = false, false
	tThirdPerson.Mode = iMode
end

local function Capture(rtTarget, iWidth, iHeight)
	RenderScene(rtTarget, iWidth, iHeight)
	render.PushRenderTarget(rtTarget)
	local sData = render.Capture({format = "jpeg", quality = CFG.Quality, x = 0, y = 0, w = iWidth, h = iHeight})
	render.PopRenderTarget()

	return sData
end

local function TakePhoto()
	Camera.bShoot = false
	local sThumb = Capture(rtThumb, CFG.ThumbWidth, CFG.ThumbHeight)
	local sPhoto = Capture(rtView, CFG.Width, CFG.Height)
	if not sPhoto or not sThumb then return end

	Camera.sLast = Phone.Photos:Save(sPhoto, sThumb)
	Camera.flShot = RealTime()
	Phone:PlaySound("Shutter", 0.7)
end

function Camera:Shoot()
	if (self.flShot or 0) + SHOT_DELAY > RealTime() then return end

	self.bShoot = true
end

function Camera:EditLast()
	if not self.sLast or not Phone.Photos:GetFull(self.sLast) then return end

	local tPage = Phone.Screen:GetPage()
	Phone:OpenEditor(self.sLast, {sendTo = tPage.sendTo, onPick = tPage.onPick}, true)
	self:Close()
end

hook.Add("PreRender", "aeris/phone/render-camera", function()
	if not Camera:IsOpen() then return end
	if Camera.bShoot then return TakePhoto() end
	if (Camera.flNextPreview or 0) > RealTime() then return end

	Camera.flNextPreview = RealTime() + PREVIEW_INTERVAL
	RenderScene(rtView, CFG.Width, CFG.Height)
end)

hook.Add("Aeris:Phone:PoseChanged", "aeris/phone/close-camera", function(iPose)
	if iPose ~= POSE.PHOTO and iPose ~= POSE.SELFIE then Camera.bOpen = false end
end)

hook.Add("Aeris:Phone:CallChanged", "aeris/phone/leave-camera-to-answer", function(tCall)
	if Camera:IsOpen() and tCall.state == Phone.CALL_STATE.INCOMING then Phone:Raise() end
end)

local BINDS = {
	["+attack"] = function() Camera:Shoot() end,
	["+attack2"] = function() Phone.Screen:Back() end,
	["+reload"] = function() Camera:Flip() end,
	["+use"] = function() Camera:EditLast() end,
	["invprev"] = function() Camera:Zoom(1) end,
	["invnext"] = function() Camera:Zoom(-1) end,
}

hook.Add("PlayerBindPress", "aeris/phone/camera-controls", function(_, sBind, bPressed)
	local fnAction = Camera:IsOpen() and BINDS[sBind]
	if not fnAction then return end
	if bPressed then fnAction() end

	return true
end)


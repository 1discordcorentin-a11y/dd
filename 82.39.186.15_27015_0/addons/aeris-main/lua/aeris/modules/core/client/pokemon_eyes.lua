-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/client/pokemon_eyes.lua
local EYE_PROXY = "AerisSwshEye"
local ARAQUA_EYES = "models/aeris/swsh/araqua/"
local ARAQUA_FRAME = 1
local MIRRORED_FRAMES = {[0] = true, [1] = true, [2] = true, [4] = true}
local NO_TRANSFORM = Matrix()
local MIRROR_TRANSFORM = Matrix()

MIRROR_TRANSFORM:Translate(Vector(1, 0, 0))
MIRROR_TRANSFORM:Scale(Vector(-0.5, 1, 1))

local function findRightEye(mat)
	local rightEye = Material((string.gsub(mat:GetName(), "_leye", "_reye")))
	if rightEye:IsError() then return end

	local texture = rightEye:GetTexture("$basetexture")
	local isMirrorable = texture and texture:Width() == mat:GetTexture("$basetexture"):Width() * 2

	return isMirrorable and texture or nil
end

local function mirrorRightEye(self, mat)
	if not self.LeftTexture then
		self.LeftTexture = mat:GetTexture("$basetexture")
		self.RightTexture = findRightEye(mat)
	end
	if not self.RightTexture then return end

	local isMirrored = MIRRORED_FRAMES[mat:GetInt("$frame")] == true
	if self.IsMirrored == isMirrored then return end

	self.IsMirrored = isMirrored
	mat:SetTexture("$basetexture", isMirrored and self.RightTexture or self.LeftTexture)
	mat:SetMatrix("$basetexturetransform", isMirrored and MIRROR_TRANSFORM or NO_TRANSFORM)
end

hook.Add("InitPostEntity", "aeris/core/pokemon-eyes", function()
	local proxy = matproxy.ProxyList[EYE_PROXY]
	if not proxy then return end

	local originalBind = proxy.bind

	proxy.bind = function(self, mat, ent)
		originalBind(self, mat, ent)

		if self.EyeMat ~= "eye" and string.StartsWith(mat:GetName(), ARAQUA_EYES) then
			mat:SetInt("$frame", ARAQUA_FRAME)
		end
		if self.EyeMat == "leye" then mirrorRightEye(self, mat) end
	end

	matproxy.Add(proxy)
end)


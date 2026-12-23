-- oink.industries
-- lua source: addons/kvn_mairie/lua/kvn_mairie/cl_objets_portrait.lua














local O = KvnMairie.Objets

local file_ = {}
local cache = {}
local n = 0
local rtGrand

local function cle(modele, skin, bg, l, h) return table.concat({ modele, skin or 0, bg or "", l, h }, "|") end

local function appliquerBodygroups(e, bg)
	if type(bg) ~= "string" then return end
	for i = 1, #bg do
		local c = bg:sub(i, i)
		local v = tonumber(c) or (c:match("%l") and (string.byte(c) - 87)) or 0
		e:SetBodygroup(i - 1, v)
	end
end

local function fond(l, h)
	cam.Start2D()
		surface.SetDrawColor(10, 31, 38, 255)
		surface.DrawRect(0, 0, l, h)
		local lueur = O.Materiau("portrait_lueur", "lueur", { ["$additive"] = 1, ["$vertexalpha"] = 1, ["$vertexcolor"] = 1 }, "UnlitGeneric")
		surface.SetMaterial(lueur)
		surface.SetDrawColor(34, 110, 118, 255)
		surface.DrawTexturedRect(-l * 0.3, -h * 0.25, l * 1.6, h * 1.3)
		surface.SetDrawColor(30, 80, 90, 160)
		surface.DrawTexturedRect(l * 0.1, h * 0.05, l * 0.8, h * 0.8)
	cam.End2D()
end

local function photographier(t)
	local l, h = t.l, t.h
	local L2, H2 = l * 2, h * 2
	local e = ClientsideModel(t.modele, RENDERGROUP_OPAQUE)
	if not IsValid(e) then return nil end
	e:SetNoDraw(true)
	e:SetPos(vector_origin)
	e:SetAngles(angle_zero)
	e:SetSkin(t.skin or 0)
	appliquerBodygroups(e, t.bg)
	local seq = e:LookupSequence("idle_all_01")
	if seq and seq >= 0 then e:ResetSequence(seq) e:SetCycle(0.15) end
	e:SetupBones()
	local tete = e:LookupBone("ValveBiped.Bip01_Head1")
	local pt = tete and e:GetBonePosition(tete)
	if not pt or pt == e:GetPos() then pt = Vector(0, 0, 64) end

	local cg, cd = e:LookupBone("ValveBiped.Bip01_L_Clavicle"), e:LookupBone("ValveBiped.Bip01_R_Clavicle")
	local ep = 13
	if cg and cd then
		local a, b = e:GetBonePosition(cg), e:GetBonePosition(cd)
		if a and b then ep = math.Clamp(a:Distance(b), 9, 18) end
	end
	local hauteurCadre = 1.7 * ep + 5
	local vise = pt + Vector(0, 0, -hauteurCadre * 0.17)
	local dir = Angle(0, 18, 0):Forward()
	local dist = 90
	local camPos = vise + dir * dist + Vector(0, 0, 2)
	e:SetEyeTarget(camPos)
	e:SetupBones()
	local fovV = math.deg(2 * math.atan((hauteurCadre / 2) / dist))
	local fov = math.deg(2 * math.atan(math.tan(math.rad(fovV / 2)) / 0.75))

	rtGrand = rtGrand or GetRenderTargetEx("kvn_mairie_portrait_ss", 1024, 1024, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_SEPARATE, 2, 0, IMAGE_FORMAT_RGBA8888)
	render.PushRenderTarget(rtGrand, 0, 0, L2, H2)
		render.Clear(10, 31, 38, 255, true, true)
		fond(L2, H2)
		cam.Start3D(camPos, (vise - camPos):Angle(), fov, 0, 0, L2, H2, 4, 400)
			render.SuppressEngineLighting(true)
			render.SetLightingOrigin(pt)
			render.ResetModelLighting(0.16, 0.18, 0.2)
			render.SetModelLighting(BOX_FRONT, 0.85, 0.8, 0.74)
			render.SetModelLighting(BOX_RIGHT, 0.55, 0.52, 0.48)
			render.SetModelLighting(BOX_LEFT, 0.2, 0.34, 0.36)
			render.SetModelLighting(BOX_TOP, 0.5, 0.5, 0.5)
			render.SetModelLighting(BOX_BACK, 0.25, 0.55, 0.55)
			render.SetLocalModelLights({
				{ type = MATERIAL_LIGHT_POINT, color = Vector(1.7, 1.55, 1.35), pos = pt + Angle(0, 45, 0):Forward() * 60 + Vector(0, 0, 25), range = 300,
					quadraticFalloff = 0, linearFalloff = 0, constantFalloff = 1 },
				{ type = MATERIAL_LIGHT_POINT, color = Vector(0.35, 1.3, 1.25), pos = pt + Angle(0, -140, 0):Forward() * 50 + Vector(0, 0, 18), range = 300,
					quadraticFalloff = 0, linearFalloff = 0, constantFalloff = 1 },
			})
			e:DrawModel()
			render.SetLocalModelLights({})
			render.SuppressEngineLighting(false)
		cam.End3D()
	render.PopRenderTarget()
	e:Remove()


	n = n + 1
	local nom = "kvn_mairie_portrait_" .. n
	local rt = GetRenderTargetEx(nom, l, h, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE, 2, 0, IMAGE_FORMAT_RGBA8888)
	local src = CreateMaterial(nom .. "_src", "UnlitGeneric", { ["$basetexture"] = rtGrand:GetName() })
	src:SetTexture("$basetexture", rtGrand)
	render.PushRenderTarget(rt)
		render.Clear(10, 31, 38, 255, true, true)
		cam.Start2D()
			surface.SetMaterial(src)
			surface.SetDrawColor(255, 255, 255, 255)
			surface.DrawTexturedRectUV(0, 0, l, h, 0, 0, L2 / 1024, H2 / 1024)
		cam.End2D()
		local brut
		if t.jpeg then brut = render.Capture({ format = "jpeg", quality = 92, x = 0, y = 0, w = l, h = h }) end
	render.PopRenderTarget()
	local mat = CreateMaterial(nom .. "_m", "UnlitGeneric", { ["$basetexture"] = nom })
	mat:SetTexture("$basetexture", rt)
	return mat, brut
end

hook.Add("PostRender", "KvnMairie_Portraits", function()
	local t = table.remove(file_, 1)
	if not t then return end
	local ok, mat, brut = pcall(photographier, t)
	if not ok then ErrorNoHalt("[Kaven Mairie] portrait : " .. tostring(mat) .. "\n") mat = nil end
	local k = cle(t.modele, t.skin, t.bg, t.l, t.h)
	if mat then cache[k] = mat end
	if brut then cache[k .. "#url"] = "data:image/jpeg;base64," .. string.gsub(util.Base64Encode(brut), "\n", "") end
	for _, r in ipairs(t.rappels) do
		local ok2, err = pcall(r, t.jpeg and cache[k .. "#url"] or mat)
		if not ok2 then ErrorNoHalt("[Kaven Mairie] portrait (rappel) : " .. tostring(err) .. "\n") end
	end
end)

local function demander(modele, skin, bg, rappel, l, h, jpeg)
	l, h = math.Clamp(math.floor(l or 256), 16, 512), math.Clamp(math.floor(h or 256), 16, 512)
	if not modele or modele == "" or not file.Exists(modele, "GAME") then
		if rappel then rappel(nil) end
		return nil
	end
	local k = cle(modele, skin, bg, l, h) .. (jpeg and "#url" or "")
	if cache[k] then
		if rappel then rappel(cache[k]) end
		return cache[k]
	end
	for _, t in ipairs(file_) do
		if t.modele == modele and t.skin == skin and t.bg == bg and t.l == l and t.h == h and t.jpeg == jpeg then
			t.rappels[#t.rappels + 1] = rappel or function() end
			return nil
		end
	end
	util.PrecacheModel(modele)
	file_[#file_ + 1] = { modele = modele, skin = tonumber(skin) or 0, bg = bg or "", l = l, h = h, jpeg = jpeg, rappels = { rappel or function() end } }
	return nil
end

function KvnMairie.Portrait(modele, skin, bodygroups, rappel, largeur, hauteur)
	return demander(modele, tonumber(skin) or 0, bodygroups or "", rappel, largeur, hauteur, false)
end

function KvnMairie.PortraitDataURL(modele, skin, bodygroups, rappel, largeur, hauteur)
	return demander(modele, tonumber(skin) or 0, bodygroups or "", rappel, largeur, hauteur, true)
end


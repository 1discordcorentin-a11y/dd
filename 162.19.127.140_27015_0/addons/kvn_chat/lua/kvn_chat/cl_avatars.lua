-- oink.industries
-- lua source: addons/kvn_chat/lua/kvn_chat/cl_avatars.lua








local K = KvnChat
local D = K.D
K.Avatars = K.Avatars or {}
local A = K.Avatars

local CASE, PAR_LIGNE = 64, 8
local NB = PAR_LIGNE * PAR_LIGNE
local PRISES = { 1, 4, 30 }

local rt = GetRenderTargetEx("kvn_chat_photos", CASE * PAR_LIGNE, CASE * PAR_LIGNE, RT_SIZE_LITERAL,
	MATERIAL_RT_DEPTH_NONE, 0, 0, IMAGE_FORMAT_RGBA8888)
local mat = CreateMaterial("kvn_chat_photos", "UnlitGeneric", {
	["$basetexture"] = rt:GetName(), ["$translucent"] = "1", ["$vertexcolor"] = "1", ["$vertexalpha"] = "1",
})

local cases = {}
local parSid = {}
local prises = {}
local aPrendre = nil

for i = 1, NB do cases[i] = {} end


local videe = false
local function vider()
	render.PushRenderTarget(rt)
	render.OverrideAlphaWriteEnable(true, true)
	render.Clear(0, 0, 0, 0)
	render.OverrideAlphaWriteEnable(false)
	render.PopRenderTarget()
	videe = true
end

local function coin(i)
	return ((i - 1) % PAR_LIGNE) * CASE, math.floor((i - 1) / PAR_LIGNE) * CASE
end


local function caseDe(sid)
	local i = parSid[sid]
	if i then return i end
	local choix, plusVieux = nil, math.huge
	for j, c in ipairs(cases) do
		if not c.sid then choix = j break end
		if c.vue < plusVieux then choix, plusVieux = j, c.vue end
	end
	local ancien = cases[choix].sid
	if ancien then
		parSid[ancien] = nil
		if prises[ancien] then
			if IsValid(prises[ancien].panneau) then prises[ancien].panneau:Remove() end
			prises[ancien] = nil
		end
	end
	cases[choix] = { sid = sid, vue = RealTime(), pret = false }
	parSid[sid] = choix
	local av = vgui.Create("AvatarImage")
	av:SetPaintedManually(true)
	av:SetMouseInputEnabled(false)
	av:SetKeyboardInputEnabled(false)
	av:SetSize(CASE, CASE)





	av:SetPos(coin(choix))
	av:SetSteamID(sid, CASE)
	prises[sid] = { panneau = av, cree = RealTime(), n = 0, i = choix }
	return choix
end



local function photographier(sid)
	local pr = prises[sid]
	if not pr or not IsValid(pr.panneau) then return end
	if not videe then vider() end
	local x, y = coin(pr.i)
	local disque = D.Image("m_boite")
	render.PushRenderTarget(rt)
	render.OverrideAlphaWriteEnable(true, true)
	cam.Start2D()

	render.OverrideBlend(true, BLEND_ZERO, BLEND_ZERO, BLENDFUNC_ADD, BLEND_ZERO, BLEND_ZERO, BLENDFUNC_ADD)
	surface.SetDrawColor(0, 0, 0, 0)
	surface.DrawRect(x, y, CASE, CASE)
	render.OverrideBlend(false)
	pr.panneau:SetPos(x, y)
	local ok = pcall(pr.panneau.PaintManual, pr.panneau)
	if ok and disque then

		render.OverrideBlend(true, BLEND_ZERO, BLEND_SRC_ALPHA, BLENDFUNC_ADD, BLEND_ZERO, BLEND_SRC_ALPHA, BLENDFUNC_ADD)
		surface.SetMaterial(disque)
		surface.SetDrawColor(255, 255, 255, 255)
		local h = CASE / 2
		surface.DrawTexturedRectUV(x, y, h, h, 0, 0, 0.25, 0.25)
		surface.DrawTexturedRectUV(x + h, y, h, h, 0.75, 0, 1, 0.25)
		surface.DrawTexturedRectUV(x, y + h, h, h, 0, 0.75, 0.25, 1)
		surface.DrawTexturedRectUV(x + h, y + h, h, h, 0.75, 0.75, 1, 1)
		render.OverrideBlend(false)
	end
	cam.End2D()
	render.OverrideAlphaWriteEnable(false)
	render.PopRenderTarget()
	pr.n = pr.n + 1
	if ok then cases[pr.i].pret = true end
	if pr.n >= #PRISES then
		pr.panneau:Remove()
		prises[sid] = nil
	end
end



hook.Add("PostRenderVGUI", "kvn_chat_photos", function()
	if gui.IsGameUIVisible() then return end
	local maintenant = RealTime()
	for sid, pr in pairs(prises) do
		if maintenant - pr.cree >= PRISES[pr.n + 1] then
			photographier(sid)
			return
		end
	end
end)



function A.Dessiner(sid, x, y, s, a)
	if not sid then return false end
	local i = caseDe(sid)
	local c = cases[i]
	c.vue = RealTime()
	if not c.pret then return false end
	local cx, cy = coin(i)
	local n = CASE * PAR_LIGNE
	surface.SetMaterial(mat)

	render.OverrideBlend(true, BLEND_ONE, BLEND_ONE_MINUS_SRC_ALPHA, BLENDFUNC_ADD)
	surface.SetDrawColor(255 * a, 255 * a, 255 * a, 255 * a)
	surface.DrawTexturedRectUV(x, y, s, s, cx / n, cy / n, (cx + CASE) / n, (cy + CASE) / n)
	render.OverrideBlend(false)
	return true
end


function A.Actives() return K.Reglages.photos:GetBool() end


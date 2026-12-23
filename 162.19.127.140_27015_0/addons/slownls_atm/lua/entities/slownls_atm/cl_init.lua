-- oink.industries
-- lua source: addons/slownls_atm/lua/entities/slownls_atm/cl_init.lua
--[[  
    Addon: ATM
    By: SlownLS
]]

include("shared.lua")

SlownLS.ATM.Cache = SlownLS.ATM.Cache or {}

local intW = 650
local intH = 438

local render = render

--[[
    desc: Initialize Entity
    return: nil
]]--

function ENT:Initialize()
	self.identifier = self:EntIndex()
	self.matScreenRender = GetRenderTarget("slownls_atm_screen_" .. self.identifier, 2000, 2000, false)
	self.matScreen = CreateMaterial("slownls_atm_screen_" .. self.identifier, "UnlitGeneric", {
		["$basetexture"] = self.matScreenRender:GetName(),
	})

	self.bModel = ClientsideModel("models/sterling/slown_atm_inner.mdl")
	self.bModel:SetPos(self:GetPos())
	self.bModel:SetAngles(self:LocalToWorldAngles(Angle(0,0,0)))
	self.bModel:SetParent(self)
	self.bModel:SetNoDraw(true)

	SlownLS.ATM.Cache[self.identifier] = self

	self.strScene = "homescreen"
	self.tblBtns = {}

	self.tblScreen = {
		first = Vector(-6, -9.8, 8.8),
		last = Vector(-6, 9.8, -5)
	}

	self:LoadOutsideBtns()
	self:LoadKeypad()
end

--[[
	desc: On remove
	return: nil
]]--

function ENT:OnRemove()
	if ( IsValid(self.bModel) ) then self.bModel:Remove() end
	SlownLS.ATM.Cache[self:EntIndex()] = nil
end


--[[
	desc: Check distance
	return: nil
]]--

function ENT:TooFar()
	return self:GetPos():DistToSqr(LocalPlayer():GetPos()) > 120 * 120
end

--[[
	desc: Return to last page
	return: nil
]]--

function ENT:Back()
    local tblScene = self:GetScene()

    if ( not tblScene ) then return end
	if ( not tblScene.back ) then return end

	self:SetScene(tblScene.back, true)
end

--[[
	desc: Get keypad value
	return: nil
]]--

function ENT:GetKeypad()
    local str = self.strKeypad

	return tonumber(str)
end

--[[
	desc: Add back btn
	return: nil
]]--

function ENT:BackBtn()
	self:AddBtn(4, SlownLS.ATM:GetLanguage("back"), 10, intH - 30, 45, 10, function()
        self:Back()
    end, { noBackground = true })
end

--[[
	desc: Load keypad
	return: nil
]]--

function ENT:LoadKeypad()
	self.tblKeypad = {}

	local intSpaceX = 1
	local intSpaceY = 1.15
	local intSpaceZ = -0.5
	
	local vecFirst = Vector(-4.8, -3.28, -10.0)
	local vecLast = Vector(-4.05, -2.4, -10.4)

	local tblKeypadValues = { "7", "8", "9", "4", "5", "6", "1", "2", "3", "0", "", "00" }
	
	for i = 1, 12 do
		local intLigne = math.ceil(i / 3) - 1
		local intIndex = ( i - 1 ) - ( 3 * ( intLigne ) )

		local intFirstX = vecFirst.x + ( intSpaceX * intLigne )
		local intFirstY = vecFirst.y + ( intSpaceY * intIndex )		
		local intFirstZ = vecFirst.z + ( intSpaceZ * intLigne )

		local intLastX = vecLast.x + ( intSpaceX * intLigne )
		local intLastY = vecLast.y + ( intSpaceY * intIndex )
		local intLastZ = vecLast.z + ( intSpaceZ * intLigne )

		self.tblKeypad[i] = {
			first = Vector(intFirstX, intFirstY, intFirstZ),
			last = Vector(intLastX, intLastY, intLastZ),
			hovered = false,
			value = tblKeypadValues[i]
		}
	end

	self.tblKeypad[13] = {
		first = Vector(-4.8, 1, -10),
		last = Vector(-4.05, 3.4, -10.4),
		hovered = false,
		func = function()
			self.strKeypad = ""
		end,	
	}
	
	self.tblKeypad[14] = {
		first = Vector(-3.8, 1, -10.5),
		last = Vector(-3.05, 3.4, -10.9),
		hovered = false,
		func = function()
			self.strKeypad = string.sub(self.strKeypad, 0, string.len(self.strKeypad) - 1)
		end,	
	}

	self.tblKeypad[15] = {
		first = Vector(-2.8, 1, -11),
		last = Vector(-2.05, 3.4, -11.4),
		hovered = false,
		func = function()
			if ( self.funcValid ) then
				self.funcValid()
			end
		end,	
	}

	self.tblKeypad[16] = {
		first = Vector(-1.8, 1, -11.5),
		last = Vector(-1.05, 3.4, -11.9),
		hovered = false,
		func = function()
			self:Back()
		end,	
	}

	self.strKeypad = ""
end

--[[
	desc: Load outside buttons
	return: nil
]]--

function ENT:LoadOutsideBtns()
	self.btnSide = {}

	local intSpace = 2.1
	local intDiagonal = 1.5

	local vecFirst = Vector(-6, -11.6, 3)
	local vecLast = Vector(-6, -9.85, 1.5)	

	for i = 1, 4 do
		local intZ = vecFirst.z + ( -intSpace * ( i - 1 ) )

		self.btnSide[i] = {
			Vector(vecFirst.x, vecFirst.y, intZ),
			Vector(vecLast.x, vecLast.y, intZ - intDiagonal)
		}
	end

	vecFirst = Vector(-6, 9.85, 3)
	vecLast = Vector(-6, 11.6, 1.5)	

	for i = 5, 8 do
		local intIndex = i - 5

		local intZ = vecFirst.z + ( -intSpace * ( intIndex ) )

		self.btnSide[i] = {
			Vector(vecFirst.x, vecFirst.y, intZ),
			Vector(vecLast.x, vecLast.y, intZ - intDiagonal)
		}
	end
end

--[[
	desc: Clear buttons
	return: nil
]]--

function ENT:ClearButtons()
	self.tblBtns = {}
end

--[[
	desc: Add button
	return: nil
]]--

function ENT:AddBtn(intKey, str, x, y, w, h, onClick, tbl)
	self.tblBtns[intKey] = {
		str = str,
		x = x, 
		y = y, 
		w = w, 
		h = h,
		onClick = onClick,

		hovered = false,
		hidden = false,
		lerp = 0,
	}

	for k,v in pairs(tbl or {}) do
		self.tblBtns[intKey][k] = v
	end
end

--[[
	desc: Draw buttons
	return: nil
]]--

function ENT:DrawBtns()
	for k,v in pairs(self.tblBtns or {}) do
		if ( v.hidden ) then continue end

		local col = v.background or SlownLS.ATM:GetColor("secondary") 
		local boolHovered = v.hovered 

		if ( not v.noBackground ) then
			SlownLS.ATM:DrawRect(v.x, v.y, v.w, v.h, col)
			draw.SimpleText(v.str, v.font or "SlownLS:ATM:20", v.x + v.w / 2, v.y + v.h / 2, color_white, v.textAlign1 or 1, v.textAlign2 or 1)
		else
			draw.SimpleText(v.str, v.font or "SlownLS:ATM:20", v.x, v.y, color_white, v.textAlign1 or 0, v.textAlign2 or 0)
		end
	
		if ( v.disabled or v.noBackground ) then continue end

		local colBlue = SlownLS.ATM:GetColor("blue")
		local colHover = Color(colBlue.r, colBlue.g, colBlue.b, 100)

		v.lerp = Lerp(FrameTime() * 8, v.lerp or 0, boolHovered and v.w or 0)
	
		if ( k < 5 ) then
			SlownLS.ATM:DrawRect(v.x, v.y, v.lerp, v.h, colHover)				
		else
			SlownLS.ATM:DrawRect(v.x + v.w - v.lerp, v.y, v.lerp, v.h, colHover)									
		end
	end
end

--[[
	desc: Check buttons hovered
	return: nil
]]--

function ENT:CheckButtons()
    for _,btn in pairs(self.tblBtns or {}) do btn.hovered=false end
    if self:TooFar() then return end
    local hit=SlownLS.ATM:GetRay(self,-6)
    if not hit then return end
    local screen=self.tblScreen
    local sx=(hit.y-screen.first.y)/(screen.last.y-screen.first.y)*intW
    local sy=(screen.first.z-hit.z)/(screen.first.z-screen.last.z)*intH
    for key,btn in pairs(self.tblBtns or {}) do
        // 2026-12-20 : un bouton cache (fleches de choix du joueur) doit rester cliquable, "hidden" = juste pas dessine
        if btn.disabled then continue end
        local inside=sx>=btn.x and sx<=btn.x+btn.w and sy>=btn.y and sy<=btn.y+btn.h
        local side=self.btnSide and self.btnSide[key]
        local arrow=side and hit.y>=side[1].y and hit.y<=side[2].y and hit.z<=side[1].z and hit.z>=side[2].z
        btn.hovered=inside or arrow or false
    end
end

--[[
	desc: Check if keypad his hovered
	return: nil
]]--

function ENT:CheckKeypad()
	for _,v in pairs(self.tblKeypad or {}) do v.hovered=false end
	if self:TooFar() then return end
	local vecHitPosKeypad = SlownLS.ATM:GetRayKeypad(self)

	if ( not vecHitPosKeypad ) then return end

	for k,v in pairs(self.tblKeypad or {}) do
		local vecPos1 = v.first
		local vecPos2 = v.last

		if( vecHitPosKeypad.y < vecPos1.y or vecHitPosKeypad.y > vecPos2.y ) then
			v.hovered = false
			continue
		end

		if( vecHitPosKeypad.z > vecPos1.z or vecHitPosKeypad.z < vecPos2.z ) then
			v.hovered = false
			continue
		end

		v.hovered = true
	end
end

--[[
	desc: Press button
	return: nil
]]--

function ENT:PressButton()
	if self:TooFar() then return false end
	self:CheckButtons()
	self:CheckKeypad()
	if table.Count(self.tblBtns) > 0 then
		local btn = nil

		for k ,v in pairs(self.tblBtns) do
			if ( v.hovered and not v.disabled ) then
				btn = v
				break
			end
		end

		if ( btn ~= nil ) then
			btn.onClick(self) 

			return true
		end 
	end 

	for k,v in pairs(self.tblKeypad) do
		if ( not v.hovered ) then continue end

		if ( v.func ) then
			v.func()
		end

		if ( v.value ) then
			self.strKeypad = self.strKeypad .. v.value
		end
	end
end

--[[
    desc: Think entity
    return: nil
]]--

function ENT:Think()
	if ( !self.bModel or !IsValid(self.bModel) ) then
		self:Initialize()
		return
	end

	self.bModel:SetPos(self:GetPos())
	self.bModel:SetAngles(self:LocalToWorldAngles(Angle(0,0,0)))

	if ( self:TooFar() ) then return end

	self:CheckButtons()
	self:CheckKeypad()
end

--[[
    desc: Get current scene
    return: nil
]]--

function ENT:GetScene()
    local str = self.strScene
    local tbl = SlownLS.ATM.Scenes

    return tbl[str] or false
end

--[[
	desc: Redirect user to last page
	return: nil
]]--

function ENT:LastPage()
	self:SetScene(SlownLS.ATM.LastScene or "main", true)
end

--[[
    desc: Set current scene
    return: nil
]]--

function ENT:SetScene(str, boolNoLoader)
    local tbl = SlownLS.ATM.Scenes

	SlownLS.ATM.LastScene = self.strScene

    if ( tbl[str] ) then
		self.strScene = ( not boolNoLoader and "loading" or str )

		self:ClearButtons()

		self.funcValid = nil

		if ( boolNoLoader ) then
			local tblScene = tbl[str]
			tblScene:Load(self, intW, intH)
		else
			local tblLoad = tbl["loading"]
			tblLoad:Load(self, intW, intH, str)
		end
	end
end

--[[
	desc: Render 3D on entity
	return: nil
]]--

function ENT:RenderMatarial()
    local tblScene = self:GetScene()

    if ( not tblScene ) then return end

    if ( self:GetPos():Distance(LocalPlayer():GetPos()) > 300 ) then 
		if ( self.strScene != "homescreen" ) then
			self:SetScene("homescreen", true)
		end

		return 
	end

	render.PushRenderTarget(self.matScreenRender, 630 + 210, 575 + 195, intW, intH)
		render.Clear(0, 0, 0, 0, true, true)

		cam.Start2D()
			tblScene:Draw(self, intW, intH)

			self:DrawBtns()
		cam.End2D()
	render.PopRenderTarget()

	if ( !IsValid(self.bModel) ) then return end
    self.bModel:SetSubMaterial(0, "!" .. self.matScreenRender:GetName())
end

--[[
	desc: Entity animation
	return: nil
]]--

function ENT:ClientAnim(strAnim, intSpeed)
	local strSequence, intDuration = self:LookupSequence(strAnim)

	if ( intDuration > 0 ) then
		self:SetCycle(0)
		self:ResetSequence(strSequence)
		self:SetPlaybackRate(intSpeed)
		self:SetCycle(0)
	end
end

--[[
    desc: Draw back ATM
    return: nil
]]--

hook.Add("PreDrawTranslucentRenderables" , "SlownLS:ATM:Draw", function(depth, boolSkyBox)
	if boolSkyBox then return end

	for _, v in pairs(SlownLS.ATM.Cache or {}) do
		if ( not IsValid(v) ) then continue end
	
		local vecPos = v:GetPos()

		local screenpos = vecPos:ToScreen()

		if screenpos.visible == false then
			continue
        end

		v:RenderMatarial()

		local angPos = v:GetAngles()
		angPos:RotateAroundAxis(angPos:Right(), -90)
		angPos:RotateAroundAxis(angPos:Up(), 90)

		vecPos = vecPos + v:GetRight() * 12 + v:GetUp() * 12

		v.bModel:DrawModel()

		render.ClearStencil()
		render.SetStencilEnable(true)
			render.SetStencilReferenceValue(4)
			render.SetStencilTestMask(255)
			render.SetStencilWriteMask(255)
			
	        render.SetStencilCompareFunction(STENCIL_ALWAYS)
			render.SetStencilPassOperation(STENCIL_REPLACE)

			cam.Start3D2D(vecPos, angPos, 0.5)
			    draw.NoTexture()
				draw.RoundedBox(0, 0, 0, 50, 50, Color(255, 0, 255, 1))
			cam.End3D2D()
			
			render.SetStencilCompareFunction(STENCIL_EQUAL)
			render.OverrideDepthEnable(true, false)

    		cam.IgnoreZ(true)
				v.bModel:DrawModel()
			cam.IgnoreZ(false)
			
			render.OverrideDepthEnable(false, false)	
		render.SetStencilEnable(false)
	end
end)

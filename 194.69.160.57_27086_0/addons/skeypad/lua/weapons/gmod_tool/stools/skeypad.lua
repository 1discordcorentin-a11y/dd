-- oink.industries
-- lua source: addons/skeypad/lua/weapons/gmod_tool/stools/skeypad.lua
local gradient = Material("gui/gradient_down")
local logo = Material( "skeypad/keypad.png", "noclamp smooth" )
local fingerprintMat, keycodeMat = Material( "skeypad/fingerprint.png", "noclamp smooth" ), Material( "skeypad/passcode.png", "noclamp smooth" )

hook.Add("Think", "sK:AddFadingDoorMats", function()
	if !sKeypad then return end

	for k,v in ipairs(sKeypad.config.CustomFadingMaterials) do
		list.Add("FadingMats", v)
	end

	hook.Remove("Think", "sK:AddFadingDoorMats")
end)

TOOL.Category		= "Construction"
TOOL.Name			= "#tool.skeypad.name"
TOOL.Command		= nil
TOOL.ConfigName		= nil

TOOL.ClientConVar["inverse"] = 0
TOOL.ClientConVar["authcanedit"] = 0
TOOL.ClientConVar["pw"] = 1234
TOOL.ClientConVar["timer"] = 3
TOOL.ClientConVar["toggle"] = 0
TOOL.ClientConVar["mode"] = 0
TOOL.ClientConVar["fading_mat"] = "models/wireframe"

local hoverHalos, ownedEnts = {}, {}

local green, white = Color(0,200,0), Color(255,255,255)

local countTbl = function(tbl)
	for k,v in pairs(tbl) do
		if IsValid(v) then continue end
		tbl[k] = nil
	end

	return table.Count(tbl)
end

local doorClasses = {
	["prop_door_rotating"] = true,
	["func_door"] = true,
	["func_door_rotating"] = true
}

local function isDoor(ent)
	if !sKeypad.config.AllowDoorLinking then return false end
	return doorClasses[ent:GetClass()]
end

function TOOL:LeftClick( trace, bypass )
	if self.lastPrimary and !bypass and self.lastPrimary > CurTime() then return false end

	if !bypass then self.lastPrimary = CurTime() + .3 end
	
	local owner = self:GetOwner()
	local bypassGrantedDelay = sKeypad.config.GrantedDelayBypass[owner:GetUserGroup()]
	local pw = isnumber(self:GetClientNumber("pw")) and (#tostring(self:GetClientNumber("pw")) > 4 ) and string.sub(self:GetClientNumber("pw"), 1, 4) or self:GetClientNumber("pw")
	local holdtime = bypassGrantedDelay and self:GetClientNumber("timer", sKeypad.config.GrantedDelay.min) or math.Clamp(self:GetClientNumber("timer", sKeypad.config.GrantedDelay.min), sKeypad.config.GrantedDelay.min, sKeypad.config.GrantedDelay.max)
	local canauthedit = tobool(self:GetClientNumber("authcanedit"))
	local inverse = tobool(self:GetClientNumber("inverse"))
	local toggle = tobool(self:GetClientNumber("toggle"))
	local mode = math.Clamp(self:GetClientNumber("mode"), 0, 3)
	local selected_mat = self:GetClientInfo("fading_mat")

	local ent, pos = trace.Entity, trace.HitPos + trace.HitNormal
	
	if pos then
		if !IsValid(self.targetEnt) then
			if not IsValid(ent) or (not sKeypad.config.WhitelistedEnts[ent:GetClass()] and not isDoor(ent) and not ent.IsPrimitive) then return false end
			self.targetEnt = ent
		else
			if sKeypad.config.BlacklistedModels[ent:GetModel()] then return end
			local ang = trace.HitNormal:Angle()

			if (trace.HitNormal.z == 1) then
				ang.y = owner:GetAngles().y - 180
			end

			if SERVER then
				if sKeypad.config.MaxKeypads > 0 and ownedEnts[owner] and countTbl(ownedEnts[owner]) >= sKeypad.config.MaxKeypads then self.targetEnt = nil return false end
				
				local fadeMat = sKeypad.config.AllowCustomFadingMaterial and (selected_mat or sKeypad.config.CustomFadingMaterials[1]) or sKeypad.config.FadeMaterial

				if ent:GetClass() ~= "s_keypad" then
					if sKeypad.config.MaxPerDoor > 0 and self.targetEnt.keypads and table.Count(self.targetEnt.keypads) >= sKeypad.config.MaxPerDoor then self.targetEnt = nil return false end
					
					local kp = ents.Create("s_keypad")
					kp:SetAngles(ang)
					kp:SetPos(pos - kp:GetUp() * 2)
					kp:SetCreator(owner)
					kp:Spawn()

					local phys = kp:GetPhysicsObject()

					if IsValid(phys) then phys:EnableMotion(false) end
					local isdoor = isDoor(self.targetEnt)
					local doorkey = isdoor and self.targetEnt:EntIndex() or self.targetEnt

					kp.data = {
						owner = owner:SteamID(),
						timer = holdtime,
						code = pw,
						inverse = inverse,
						toggle = toggle,
						mode = mode,
						canauthedit = canauthedit,
						doors = {doorkey},
						authed = {},
						upgrades = {}
					}

					kp:SetBodygroup(2, mode)

					if mode ~= 2 then
						kp:SetBodygroup(1, 1)
					end
					
					undo.Create("s_keypad")
					undo.AddEntity(kp)
					undo.SetPlayer(owner)
					undo.Finish()
					
					if !isdoor then
						constraint.Weld(kp, self.targetEnt, 0, 0, 0, true, false)
					end

					ownedEnts[owner] = ownedEnts[owner] or {}
					table.insert(ownedEnts[owner], kp)

					self.targetEnt.keypads = self.targetEnt.keypads or {}
					self.targetEnt.keypads[kp] = true
					self.targetEnt.sKfadeMat = fadeMat

					local stop = false

					for k, v in pairs(self.targetEnt.keypads) do
						if k:GetSkin() == 1 then kp:SetSkin(1) stop = true end
					end

					if !stop then
						kp:CloseDoor()
					end

					hook.Run("sK:KeypadLinked", kp, self.targetEnt)
				else
					local data = ent.data
				
					if data then
						if data.doors then
							local doorkey = isDoor(self.targetEnt) and self.targetEnt:EntIndex() or self.targetEnt
							table.insert(data.doors, doorkey)
						end
					end
		
					self.targetEnt.keypads = self.targetEnt.keypads or {}
					self.targetEnt.keypads[ent] = true
					self.targetEnt.sKfadeMat = fadeMat

					if ent.data.toggle then
						local prev_door = ent.data.doors[#ent.data.doors - 1]
						
						if prev_door.sKData then
							sKeypad.fadeDoor(self.targetEnt)
						else
							sKeypad.unFadeDoor(self.targetEnt, ent)
						end
					end

					hook.Run("sK:KeypadLinked", ent, self.targetEnt)
				end
			end
			
			self.targetEnt = nil
		end
	end

	return true
end

function TOOL:DrawHUD()
	local trace = LocalPlayer():GetEyeTrace()
	local ent = trace.Entity

	if !IsValid(self.targetEnt) then
		if sKeypad.config.EnableHalos and ent ~= NULL and IsValid(ent) and (sKeypad.config.WhitelistedEnts[ent:GetClass()] or isDoor(ent) or ent.IsPrimitive) then
			hoverHalos = {ent}
		else
			hoverHalos = {}
		end
	elseif sKeypad.config.EnableLinkBeam then
		if IsValid(ent) and ent:GetClass() == "s_keypad" then
			cam.Start3D(EyePos(), EyeAngles())
				render.SetMaterial(sKeypad.config.BeamMat)
				render.DrawBeam(ent:GetPos(), self.targetEnt:GetPos(), 2, 0.01, 20, sKeypad.config.BeamColor)
			cam.End3D()
		end
	end
	
end

function TOOL:RightClick( trace )
	if CLIENT then return true end
		
	for i=1,2 do
		self:LeftClick(trace, true)
	end

	return true
end

function TOOL:Think()
	if !sKeypad.config.EnableKeypadPreview or SERVER then return end

	local trace = LocalPlayer():GetEyeTrace()
	local ent = trace.Entity
	local pos = trace.HitPos + trace.HitNormal
	local mode = self:GetClientNumber("mode")

	if IsValid(self.targetEnt) and (IsValid(ent) or ent == game.GetWorld()) then
		if !IsValid(self.keypadDisplay) and ent:GetClass() ~= "s_keypad" then
			self.keypadDisplay = ents.CreateClientProp("models/sterling/stromic_skeypad.mdl")
			self.keypadDisplay:SetColor(Color(255,255,255,150))
			self.keypadDisplay:SetRenderMode(RENDERMODE_TRANSCOLOR)
			self.keypadDisplay:SetBodygroup(2, mode)
			self.keypadDisplay:SetAngles(trace.HitNormal:Angle())
			self.keypadDisplay:SetPos(pos - self.keypadDisplay:GetUp() * 2)

			local phys = self.keypadDisplay:GetPhysicsObject()

			if IsValid(phys) then
				phys:EnableMotion(false)
			end
		end

		if ent:GetClass() == "s_keypad" and IsValid(self.keypadDisplay) then
			self.keypadDisplay:Remove()
		end
	else
		if IsValid(self.keypadDisplay) then
			self.keypadDisplay:Remove()
		end
	end

	if !IsValid(self.keypadDisplay) then return end

	pos = trace.HitPos
	local angles = trace.HitNormal:Angle()

	if (trace.HitNormal.z == 1) then
		angles.y = LocalPlayer():GetAngles().y - 180
	end

	self.keypadDisplay:SetPos(pos - self.keypadDisplay:GetUp() * 2)
	self.keypadDisplay:SetAngles(angles)
	self.keypadDisplay:SetBodygroup(2, mode)
end

function TOOL:Holster()
	if IsValid(self.keypadDisplay) then
		self.keypadDisplay:Remove()
	end

	self.targetEnt = nil

	return true
end

function TOOL.BuildCPanel(panel)
	local banner = vgui.Create("EditablePanel", panel)
	banner:SetTall(200)

	banner.Paint = function(s,w,h)
		local color =  HSVToColor(  ( CurTime() * 10 ) % 360, 1, 1 )
		color.a = 60
		surface.SetDrawColor( sKeypad.config.UI["maincolor"] )
		surface.DrawRect( 0, 0, w, h )
	
		surface.SetMaterial( gradient )
		surface.SetDrawColor(color)
		surface.DrawTexturedRect( 0, 0, w, h )
	
		surface.SetMaterial( logo )
		surface.SetDrawColor( white )
		surface.DrawTexturedRect( w * .5 - 64, h * .5 - 64, 128, 128 )
	end

	panel:AddItem(banner)

	panel:AddControl("Header", { Description = slib.getLang("skeypad", sKeypad.config.Language, "tool_usage") })

	local selectionWidth = math.floor(ScrH() * 0.04)

	local selection = vgui.Create("EditablePanel")
	selection:Dock(TOP)
	selection:DockPadding(0,0,0,3)
	selection:SetTall(selectionWidth)

	local selectedMode

	local keycode, fingerprint

	if !sKeypad.config.DisabledModes["code"] then
		keycode = vgui.Create("DButton", selection)
		keycode:Dock(LEFT)
		keycode:DockMargin(0,0,3,0)
		keycode:SetWide(selectionWidth)
		keycode:SetText("")

		keycode.Paint = function(s,w,h)
			local size = w * .8

			surface.SetDrawColor(selectedMode == s and green or sKeypad.config.UI["maincolor"])
			surface.DrawOutlinedRect(0,0,w,h)

			surface.SetMaterial(keycodeMat)
			surface.SetDrawColor(white)
			surface.DrawTexturedRect( w * .5 - (size * .5), h * .5 - (size * .5), size, size )
		end

		keycode.DoClick = function()
			selectedMode = keycode
			RunConsoleCommand("skeypad_mode", 0)
		end
	end

	if !sKeypad.config.DisabledModes["fingerprint"] then
		fingerprint = vgui.Create("DButton", selection)
		fingerprint:Dock(LEFT)
		fingerprint:DockMargin(0,0,3,0)
		fingerprint:SetWide(selectionWidth)
		fingerprint:SetText("")

		fingerprint.Paint = function(s,w,h)
			local size = w * .8

			surface.SetDrawColor(selectedMode == s and green or sKeypad.config.UI["maincolor"])
			surface.DrawOutlinedRect(0,0,w,h)
			
			surface.SetMaterial(fingerprintMat)
			surface.SetDrawColor(white)
			surface.DrawTexturedRect( w * .5 - (size * .5), h * .5 - (size * .5), size, size )
		end

		fingerprint.DoClick = function()
			selectedMode = fingerprint
			RunConsoleCommand("skeypad_mode", 1)
		end
	end
	
	local mode, toolsettings = 0
	local lp = LocalPlayer()
	
	if IsValid(lp) and lp.GetTool then
		toolsettings = lp:GetTool("skeypad")
		mode = toolsettings:GetClientNumber("mode") or 0
	end

	local modeToName = {
		[0] = "code",
		[1] = "fingerprint"
	}

	local modeToPanel = {
		[0] = keycode,
		[1] = fingerprint
	}

	if mode == 0 then
		selectedMode = keycode
	elseif mode == 1 then
		selectedMode = fingerprint
	end

	if sKeypad.config.DisabledModes[modeToName[mode]] then
		for i=0, 1 do
			if !sKeypad.config.DisabledModes[modeToName[i]] then
				selectedMode = modeToPanel[i]
				RunConsoleCommand("skeypad_mode", i)

				break
			end
		end
	end

	panel:AddItem(selection)

	local holdlength = panel:NumSlider(slib.getLang("skeypad", sKeypad.config.Language, "hold_length"), "skeypad_timer", 5, 30, 2)
	holdlength:SetMin(sKeypad.config.GrantedDelay.min)
	holdlength:SetMax(sKeypad.config.GrantedDelay.max)

	local code = panel:TextEntry(slib.getLang("skeypad", sKeypad.config.Language, "access_code"), "skeypad_pw")
	code:SetNumeric(true)

	code.OnChange = function()
		local text = code:GetValue() or ""
		if text and text:len() > 4 then
			code:SetText(text:sub(1,text:len()-1))
			TextEntryLoseFocus()
			notification.AddLegacy(slib.getLang("skeypad", sKeypad.config.Language, "max_4digit"), NOTIFY_GENERIC, 3)
		end
	end

	panel:ControlHelp(slib.getLang("skeypad", sKeypad.config.Language, "4digit_passcode"))

	panel:AddControl( "CheckBox", { Label = slib.getLang("skeypad", sKeypad.config.Language, "toggle"), Command = "skeypad_toggle" } )
	panel:ControlHelp(slib.getLang("skeypad", sKeypad.config.Language, "toggle_help"))

	panel:AddControl( "CheckBox", { Label = slib.getLang("skeypad", sKeypad.config.Language, "start_faded"), Command = "skeypad_inverse" } )
	panel:ControlHelp(slib.getLang("skeypad", sKeypad.config.Language, "start_faded_help"))

	panel:AddControl( "CheckBox", { Label = slib.getLang("skeypad", sKeypad.config.Language, "auth_cansettings"), Command = "skeypad_authcanedit" } )
	panel:ControlHelp(slib.getLang("skeypad", sKeypad.config.Language, "auth_cansettings_help"))

	panel:AddControl( "CheckBox", { Label = slib.getLang("skeypad", sKeypad.config.Language, "hide_passcode"), Command = "skeypad_hidecode" } )
	panel:ControlHelp(slib.getLang("skeypad", sKeypad.config.Language, "hide_passcode_help"))

	if sKeypad.config.AllowCustomFadingMaterial then
		panel:AddControl("Header", { Description = slib.getLang("skeypad", sKeypad.config.Language, "fading_material_help") })
		panel:MatSelect("skeypad_fading_mat", list.Get("FadingMats"), true, 0.33, 0.33)
	end
end

function TOOL:DrawToolScreen( w, h )
	local color = HSVToColor(  ( CurTime() * 10 ) % 360, 1, 1 )
	color.a = 60
	surface.SetDrawColor( sKeypad.config.UI["maincolor"] )
	surface.DrawRect( 0, 0, w, h )

	surface.SetMaterial( gradient )
	surface.SetDrawColor(color)
	surface.DrawTexturedRect( 0, 0, w, h )

	draw.SimpleText( "sKeypad", slib.createFont("Nasalization Rg", 40), w * .5, h * .5, white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
end

hook.Add("PreDrawHalos", "sK:DrawHaloOnHover", function()
	local ply = LocalPlayer()
	if !sKeypad.config.EnableHalos or !IsValid(ply) then return end
	local wep = ply:GetActiveWeapon()
	if !IsValid(wep) then return end
	if wep:GetClass() ~= "gmod_tool" then hoverHalos = {} end
	halo.Add( hoverHalos, sKeypad.config.HaloColor, 0, 0, 2, true )
end )

if CLIENT then
	timer.Create("sK:CheckToolMode", 1, 0, function()
		local ply = LocalPlayer()
		if !IsValid(ply) then return end
		local weapon = ply:GetActiveWeapon()
		if IsValid(weapon) and weapon:GetClass() == "gmod_tool" and weapon:GetTable().current_mode ~= "skeypad" then
			hoverHalos = {}
		end
	end)
end

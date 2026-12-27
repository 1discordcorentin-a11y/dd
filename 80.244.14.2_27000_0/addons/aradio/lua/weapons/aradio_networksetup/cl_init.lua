-- oink.industries
-- lua source: addons/aradio/lua/weapons/aradio_networksetup/cl_init.lua
include("shared.lua")

// Create font for this
surface.CreateFont("aradio_config", {
	font = "Roboto",
	antialias = true,
	size = 20 * (ScrH() / 1080)
})

hook.Add("OnScreenSizeChanged", "aradio:RefreshSetupFont", function()
	surface.CreateFont("aradio_config", {
		font = "Roboto",
		antialias = true,
		size = 20 * (ScrH() / 1080)
	})
end)

local white = Color(255, 255, 255, 120)
local red = Color(255, 0, 0, 120)
local green = Color(0, 255, 0, 120)

local function hitNetwork()
	local tr = LocalPlayer():GetEyeTrace()

	for k, v in pairs(aradio.NetworkAreas) do
		local hit = util.IntersectRayWithOBB(tr.HitPos, tr.Normal, v.origin, Angle(0, v.ang.y, 90), v.min, -v.min)
		if hit then return k end
	end
end

function SWEP:Deploy()
	if self:GetOwner() != LocalPlayer() then return end

	self.aradio_size = self.aradio_size or 100
	self.aradio_ang = self.aradio_ang or 0
	self.aradio_isNetwork = self.aradio_isNetwork or true
	self.aradio_walls = self.aradio_walls or true

    hook.Add("PostDrawOpaqueRenderables", "aradio:DrawSetup", function()
		if self and self.aradio_size then
			local tr = LocalPlayer():GetEyeTrace()
			local hit, vec = hitNetwork()

			for k, v in pairs(aradio.NetworkAreas) do
				local hit = util.IntersectRayWithOBB(tr.HitPos, tr.Normal, v.origin, Angle(0, v.ang.y, 90), v.min, -v.min)
				if hit then hit_something = true end
		
				render.DrawWireframeBox(v.origin, v.ang, v.min, -v.min, hit and white or (v.isNetwork and green or red), self.aradio_walls)
			end

			if !hit then
				local min = Vector(-self.aradio_size, -self.aradio_size, -self.aradio_size)
				render.DrawWireframeBox(tr.HitPos, Angle(0, self.aradio_ang, 0), min, -min, (self.aradio_isNetwork and green or red), self.aradio_walls)
			end
		else
			hook.Remove("PostDrawOpaqueRenderables", "aradio:DrawSetup")
		end
    end)
end

function SWEP:Equip()
	self:Deploy()
end

function SWEP:Holster()
	if self:GetOwner() != LocalPlayer() then return end
    hook.Remove("PostDrawOpaqueRenderables", "aradio:DrawSetup")
end

function SWEP:Initialize()
	self:Deploy()
	self.aradio_initwep = true
end

function SWEP:OnRemove()
	if self:GetOwner() != LocalPlayer() then return end
    self:Holster()
end

function SWEP:PrimaryAttack()
	if self:GetOwner() != LocalPlayer() then return end
	if !IsFirstTimePredicted() then return end

	local tr = self:GetOwner():GetEyeTrace()
	local hit, vec = hitNetwork()

	if hit then
        aradio.NetworkAreas[hit] = nil
	else
		table.insert(aradio.NetworkAreas, {
			origin = tr.HitPos,
			ang = Angle(0, self.aradio_ang, 90),
			size = self.aradio_size,
			isNetwork = self.aradio_isNetwork,
			min = Vector(-self.aradio_size, -self.aradio_size, -self.aradio_size),
		})
	end
end

local lastswitch = CurTime()
function SWEP:Reload()
	if lastswitch > CurTime() then return end

	lastswitch = CurTime() + 1
	self.aradio_walls = !self.aradio_walls
end


local clr_text = aradio.Colors.Text
local clr_blue = aradio.Colors.Blue

local old_width, old_height
local h_ratio = 0.6
function SWEP:DrawHUD()
	local w, h = ScrW(), ScrH()

	if old_height then
		old_width = old_width + 20
		surface.SetDrawColor(aradio.Colors.Bg)
		surface.DrawRect(w/2 - old_width/2 - 5, h*h_ratio - 5, old_width + 10, old_height + 15)

		surface.SetDrawColor(clr_blue)
		surface.DrawRect(w/2 - old_width/2 - 5, h*h_ratio -7 + old_height + 15, old_width + 10, 2)
	end

	old_width, old_height = draw.SimpleText(aradio.L("Setup_Left"), "aradio_config", w/2, h*h_ratio, color_white, 1)

	local txtw, txth = draw.SimpleText(aradio.L("Setup_Right"), "aradio_config", w/2, h*h_ratio + old_height, color_white, 1)
	old_height = old_height + txth
	old_width = old_width < txtw and txtw or old_width

	txtw, txth = draw.SimpleText(aradio.L("Setup_Reload"), "aradio_config", w/2, h*h_ratio + old_height, color_white, 1)
	old_height = old_height + txth
	old_width = old_width < txtw and txtw or old_width

	txtw, txth = draw.SimpleText(aradio.L("Setup_Remind"), "aradio_config", w/2, h*h_ratio + old_height + 10, color_white, 1)
	old_height = old_height + txth + 10
	old_width = old_width < txtw and txtw or old_width
end

local black = Color(40, 40, 40)
function SWEP:SecondaryAttack()
	if !IsFirstTimePredicted() then return end
	local hit = hitNetwork()
	local altSelf = self

	local main = vgui.Create("DPanel")
	main:SetSize(ScrW()/4, ScrH()/6)
	main:MakePopup()
	main:SetPos(ScrW()/2 - main:GetWide()/2, ScrH() - main:GetTall())

	function main:Paint(w, h)
		surface.SetDrawColor(aradio.Colors.Bg)
		surface.DrawRect(0, 0, w, h)
	end

	local p = vgui.Create("DPanel", main)
	p:SetSize(main:GetWide() - 10, main:GetTall() - 10)
	p:SetPos(5, 5)
	p:SetPaintBackground(false)
	p:Center()

	local containerBottom = vgui.Create("DPanel", p)
	containerBottom:Dock(BOTTOM)

	function containerBottom:Paint(w, h)
		surface.SetDrawColor(black)
		surface.DrawRect(0, 0, w, h)
	end

	local deleteAll = vgui.Create("DButton", containerBottom)
	deleteAll:Dock(LEFT)
	deleteAll:SetWide(p:GetWide()/4)
	deleteAll:SetText("Delete All")
	deleteAll:SetFont("aradio_config")
	deleteAll:SetPaintBackground(false)
	deleteAll:aradio_AlphaHover()

	function deleteAll:DoClick()
		aradio.NetworkAreas = {}
		main:Remove()
	end

	containerBottom:SetTall(select(2, deleteAll:GetTextSize()) * 1.5)

	local reset = vgui.Create("DButton", containerBottom)
	reset:Dock(LEFT)
	reset:SetWide(p:GetWide()/4)
	reset:SetText("Reset")
	reset:SetFont("aradio_config")
	reset:aradio_AlphaHover()
	reset:SetPaintBackground(false)

	function reset:DoClick()
		aradio.NetworkAreas = table.Copy(aradio.NetworkAreasBackup)
		main:Remove()
	end

	local save = vgui.Create("DButton", containerBottom)
	save:Dock(LEFT)
	save:SetText("Save")
	save:SetFont("aradio_config")
	save:SetWide(p:GetWide()/4)
	save:aradio_AlphaHover()
	save:SetPaintBackground(false)

	function save:DoClick()
		net.Start("aradio:NetworkAreaSync")
			net.WriteUInt(table.Count(aradio.NetworkAreas), 10)

			for k, v in pairs(aradio.NetworkAreas) do
				net.WriteVector(v.origin)
				net.WriteAngle(v.ang)
				net.WriteUInt(v.size, 16)
				net.WriteBool(v.isNetwork)
			end
		net.SendToServer()
		main:Remove()
	end

	local close = vgui.Create("DButton", containerBottom)
	close:Dock(LEFT)
	close:SetText("Close")
	close:SetFont("aradio_config")
	close:SetPaintBackground(false)
	close:aradio_AlphaHover()
	close:SetWide(p:GetWide()/4)

	function close:DoClick()
		main:Remove()
	end


	local scroll = vgui.Create("DScrollPanel", p)
	scroll:Dock(FILL)

	local size_title = scroll:Add("DLabel")
	size_title:SetText(aradio.L("Setup_Size"))
	size_title:Dock(TOP)
	size_title:SetFont("aradio_config")
	size_title:SetAutoStretchVertical(true)
	size_title:SetTextColor(clr_text)
	size_title:SetContentAlignment(5)

	local size_slider = vgui.Create("DSlider", scroll)
	size_slider:Dock(TOP)
	size_slider:DockMargin(p:GetWide()/10, 0, p:GetWide()/10, 0)
	size_slider:SetSlideX(((hit and aradio.NetworkAreas[hit].size or self.aradio_size) - 50) / 4000)

	function size_slider:Paint(w, h)
		draw.RoundedBox(8, 0, h / 2-4, w, 8, clr_text)
		draw.RoundedBox(8, 0, h / 2-4, w * self:GetSlideX(), 8, clr_blue)
	end
	function size_slider.Knob:Paint(w, h) end

	function size_slider:Think()
		if self:IsEditing() then
			local val = self:GetSlideX() * 4000 + 50
			
			if hit then
				aradio.NetworkAreas[hit].size = val
				aradio.NetworkAreas[hit].min = Vector(-val, -val, -val)
			else
				altSelf.aradio_size = val
			end
		end
	end

	local ang_title = scroll:Add("DLabel")
	ang_title:SetText(aradio.L("Setup_Angle"))
	ang_title:Dock(TOP)
	ang_title:SetFont("aradio_config")
	ang_title:SetAutoStretchVertical(true)
	ang_title:SetTextColor(clr_text)
	ang_title:SetContentAlignment(5)

	local ang_slider = vgui.Create("DSlider", scroll)
	ang_slider:Dock(TOP)
	ang_slider:DockMargin(p:GetWide()/10, 0, p:GetWide()/10, 0)
	ang_slider:SetSlideX((hit and aradio.NetworkAreas[hit].ang.y or self.aradio_ang) / 360)

	function ang_slider:Paint(w, h)
		draw.RoundedBox(8, 0, h / 2-4, w, 8, clr_text)
		draw.RoundedBox(8, 0, h / 2-4, w * self:GetSlideX(), 8, clr_blue)
	end
	function ang_slider.Knob:Paint(w, h) end

	function ang_slider:Think()
		if self:IsEditing() then
			local val = self:GetSlideX() * 360
			
			if hit then
				aradio.NetworkAreas[hit].ang.y = val
			else
				altSelf.aradio_ang = val
			end
		end
	end

	local isNetwork = scroll:Add("DLabel")
	isNetwork:SetText(aradio.L("Setup_Network"))
	isNetwork:Dock(TOP)
	isNetwork:SetFont("aradio_config")
	isNetwork:SetAutoStretchVertical(true)
	isNetwork:SetMouseInputEnabled(true)
	isNetwork:SetContentAlignment(5)

	if hit then
		isNetwork:SetTextColor(aradio.NetworkAreas[hit].isNetwork and aradio.Colors.Blue or aradio.Colors.Red )
	else
		isNetwork:SetTextColor(self.aradio_isNetwork and aradio.Colors.Blue or aradio.Colors.Red )
	end

	function isNetwork:DoClick()
		if hit then
			aradio.NetworkAreas[hit].isNetwork = !aradio.NetworkAreas[hit].isNetwork
			self:SetTextColor(aradio.NetworkAreas[hit].isNetwork and aradio.Colors.Blue or aradio.Colors.Red )
		else
			altSelf.aradio_isNetwork = !altSelf.aradio_isNetwork
			self:SetTextColor(altSelf.aradio_isNetwork and aradio.Colors.Blue or aradio.Colors.Red )
		end
	end
end

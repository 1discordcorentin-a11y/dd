-- oink.industries
-- lua source: addons/bodygroupr-master/lua/bodyman/bodyman_client.lua
include("bodyman/bodyman_config.lua")
LDUI = LDUI or {}



function BODYMAN:UseEnglish()
	BODYMAN.HelpText = BODYMAN.HelpText_En
	BODYMAN.ClosetHelpText = BODYMAN.ClosetHelpText_En
	BODYMAN.strings = BODYMAN.strings_en
	BODYMAN.ClosetName = BODYMAN.ClosetName_En
	BODYMAN.CurrentLang = "En"
end

function BODYMAN:UseFrench()
	BODYMAN.HelpText = BODYMAN.HelpText_Fr
	BODYMAN.ClosetHelpText = BODYMAN.ClosetHelpText_Fr
	BODYMAN.strings = BODYMAN.strings_fr
	BODYMAN.ClosetName = BODYMAN.ClosetName_Fr
	BODYMAN.CurrentLang = "Fr"
end

function BODYMAN:UseGerman()
	BODYMAN.HelpText = BODYMAN.HelpText_De
	BODYMAN.ClosetHelpText = BODYMAN.ClosetHelpText_De
	BODYMAN.strings = BODYMAN.strings_de
	BODYMAN.ClosetName = BODYMAN.ClosetName_De
	BODYMAN.CurrentLang = "De"
end

BODYMAN.CurrentLang = "En"
BODYMAN:UseEnglish() -- default to english


if BODYMAN.French == true then
	BODYMAN:UseFrench()
end

if BODYMAN.German == true then
	BODYMAN:UseGerman()
end

-- Scale lazily: ld_ui may load after this autorun file.
local function S(value) return LDUI.S(value) end

-- Returns boolean: report the missing shared kit before opening a menu.
local function UIReady()
    if LDUI and LDUI.Frame and LDUI.Button and LDUI.StyleScroll then return true end
    chat.AddText(Color(194, 59, 59), "[bodyGroupr] L'interface nécessite l'addon ld_ui.")
    return false
end

-- Chat notification; msg (string), no return value.
function BODYMAN:Chat(msg)
    chat.AddText(LDUI and LDUI.C and LDUI.C.red or Color(194, 59, 59),
        "[bodyGroupr] ", color_white, msg)
end

net.Receive("bodyman_chatprint", function()
    BODYMAN:Chat(net.ReadString())
end)

BODYMAN.MenuIsOpen = false
BODYMAN.Menu = nil

timer.Create("IsBodyGrouprMenuStillValid", 3, 0, function()
    if BODYMAN.MenuIsOpen and BODYMAN.ClosetsOnly and not BODYMAN:CloseEnoughCloset(LocalPlayer()) then
        if IsValid(BODYMAN.Menu) then BODYMAN.Menu:Close() end
    end
end)

-- Adds a full-width label; parent (Panel), text (string), heading (boolean).
-- Returns DLabel with wrapping for long model/bodygroup names.
local function AddLabel(parent, text, heading)
    local label = vgui.Create("DLabel", parent)
    label:Dock(TOP)
    label:DockMargin(0, S(heading and 12 or 8), 0, S(8))
    label:SetFont(heading and "LD.Subhead" or "LD.Small")
    label:SetTextColor(heading and LDUI.C.text or LDUI.C.muted)
    label:SetText(text)
    label:SetWrap(true)
    label:SetAutoStretchVertical(true)
    label:SetTall(S(24))
    return label
end

-- Builds a wrapping choice grid. parent (Panel), columns (number); returns Panel.
local function AddGrid(parent, columns)
    local grid = vgui.Create("DPanel", parent)
    grid:Dock(TOP)
    grid:DockMargin(0, 0, 0, S(4))
    grid.Paint = function() end
    grid.PerformLayout = function(self, w)
        local gap, height = S(6), S(34)
        local children = self:GetChildren()
        local width = math.max(1, math.floor((w - gap * (columns - 1)) / columns))
        for i, child in ipairs(children) do
            child:SetSize(width, height)
            child:SetPos(((i - 1) % columns) * (width + gap), math.floor((i - 1) / columns) * (height + gap))
        end
        self:SetTall(math.ceil(#children / columns) * (height + gap))
    end
    return grid
end

-- Adds an LDUI choice. selected (function -> boolean), onClick (function).
-- Returns DButton; selected state follows the preview without rebuilding the list.
local function AddChoice(parent, text, selected, onClick)
    local button = LDUI.Button(parent, text, "secondary", onClick)
    button._font = "LD.Small"
    button:SetTooltip(text)
    local think = button.Think
    button.Think = function(self)
        self._variant = selected() and "primary" or "secondary"
        think(self)
    end
    parent:InvalidateLayout(true)
    return button
end

-- Opens the appearance editor and owns its preview model; no return value.
function BODYMAN:OpenMenu()
    if not UIReady() then return end
    if self.ClosetsOnly and not self:CloseEnoughCloset(LocalPlayer()) then return false end
    if IsValid(self.Menu) and not self.Menu._closing then
        self.Menu:MakePopup()
        return
    end

    local frame = LDUI.Frame({
        title = "bodyGroupr · " .. self.strings.Appearance,
        overline = "LOCKDOWN // VESTIAIRE",
        wFrac = 0.62, hFrac = 0.76,
        minW = 860, maxW = 1250, minH = 600, maxH = 860,
        footerH = 0, bevel = true,
        onClose = function(fr)
            if BODYMAN.Menu == fr then BODYMAN.MenuIsOpen = false end
        end,
        onRemove = function(fr)
            if BODYMAN.Menu == fr then
                BODYMAN.MenuIsOpen = false
                BODYMAN.Menu = nil
                BODYMAN.ClientModelPanel = nil
            end
        end,
    })
    self.Menu = frame
    self.MenuIsOpen = true

    local cpan = vgui.Create("DPanel", frame._content)
    cpan:Dock(RIGHT)
    cpan:DockMargin(S(16), 0, 0, 0)
    cpan:SetWide(S(360))
    cpan.Paint = function() end
    local baseLayout = frame._content.PerformLayout
    frame._content.PerformLayout = function(panel, w, h)
        if baseLayout then baseLayout(panel, w, h) end
        cpan:SetWide(math.floor(w * 0.4))
    end

    local langselect = vgui.Create("DComboBox", cpan)
    langselect:Dock(BOTTOM)
    langselect:SetTall(S(32))
    langselect:DockMargin(0, S(12), 0, 0)
    langselect:SetFont("LD.Body")
    langselect:SetTextColor(LDUI.C.text)
    langselect.Paint = function(panel, w, h)
        draw.RoundedBox(S(4), 0, 0, w, h, LDUI.C.inset)
        surface.SetDrawColor(LDUI.C.border)
        surface.DrawOutlinedRect(0, 0, w, h)
    end
    langselect:AddChoice("English", BODYMAN.UseEnglish, BODYMAN.CurrentLang == "En")
    langselect:AddChoice("Français", BODYMAN.UseFrench, BODYMAN.CurrentLang == "Fr")
    langselect:AddChoice("Deutsch", BODYMAN.UseGerman, BODYMAN.CurrentLang == "De")
    langselect.OnSelect = function(_, _, _, data)
        data()
        frame:SetTitle("bodyGroupr · " .. BODYMAN.strings.Appearance)
        BODYMAN:RefreshAppearanceMenu()
    end

    local cpanscroll = vgui.Create("DScrollPanel", cpan)
    cpanscroll:Dock(FILL)
    LDUI.StyleScroll(cpanscroll)
    local cpanlist = vgui.Create("DPanel", cpanscroll)
    cpanlist:Dock(TOP)
    cpanlist:DockMargin(0, 0, S(10), 0)
    cpanlist.Paint = function() end
    cpanlist.PerformLayout = function(panel) panel:SizeToChildren(false, true) end
    self.cpanlist, self.cpanscroll = cpanlist, cpanscroll

    local preview = LDUI.Card(frame._content)
    preview:Dock(FILL)
    local help = vgui.Create("DLabel", preview)
    help:Dock(BOTTOM)
    help:DockMargin(S(12), S(8), S(12), S(12))
    help:SetFont("LD.Small")
    help:SetTextColor(LDUI.C.muted)
    help:SetWrap(true)
    help:SetAutoStretchVertical(true)
    help.Think = function(panel)
        if panel:GetText() ~= BODYMAN.HelpText then panel:SetText(BODYMAN.HelpText) end
    end
    help:SetText(BODYMAN.HelpText)
    help:SetTall(S(84))
    local pmodel = vgui.Create("DModelPanel", preview)
    pmodel:Dock(FILL)
    pmodel:SetModel(LocalPlayer():GetModel())
    if not IsValid(pmodel.Entity) then frame:Close() return end
	pmodel:SetLookAt( Vector(0,0,72/2) )
	pmodel:SetCamPos( Vector(64,0,72/2))
	--pmodel:SetLookAng( Angle(0,0,0) )

	pmodel.Entity:SetEyeTarget( pmodel.Entity:GetPos() + Vector(200,0,64) )

	pmodel:SetAmbientLight( Color(10,15,50) )
	pmodel:SetDirectionalLight( BOX_TOP, Color(220,190,100) )

	pmodel.rot = 110
	pmodel.fov = 20
	pmodel:SetFOV( pmodel.fov )
	pmodel.dragging = false -- left click
	pmodel.dragging2 = false -- right click
	pmodel.ux = 0
	pmodel.uy = 0
	pmodel.spinmul = 0.4
	pmodel.zoommul = 0.09

	pmodel.xmod = 0
	pmodel.ymod = 0
	
	BODYMAN.ClientModelPanel = pmodel

	pmodel.Entity:SetSkin( LocalPlayer():GetSkin() )

	-- set pmodel's bodygroups
	local curgroups = LocalPlayer():GetBodyGroups()
	--PrintTable( curgroups )

	for k,v in pairs( curgroups ) do
		local ent = pmodel.Entity
		local cur_bgid = LocalPlayer():GetBodygroup( v.id )
		ent:SetBodygroup( v.id, cur_bgid )
	end

	function pmodel.Entity:GetPlayerColor()
		return LocalPlayer():GetPlayerColor()
	end

	function pmodel:LayoutEntity( ent )

		local newrot = self.rot
		local newfov = self:GetFOV()

		if self.dragging == true then
			newrot = self.rot + (gui.MouseX() - self.ux)*self.spinmul
			newfov = self.fov + (self.uy - gui.MouseY()) * self.zoommul
			if newfov < 20 then newfov = 20 end
			if newfov > 75 then newfov = 75 end
		end

		local newxmod, newymod = self.xmod, self.ymod

		if self.dragging2 == true then
			newxmod = self.xmod + (self.ux - gui.MouseX())*0.02
			newymod = self.ymod + (self.uy - gui.MouseY())*0.02
		end

		newxmod = math.Clamp( newxmod, -16, 16 )
		newymod = math.Clamp( newymod, -16, 16 )

		ent:SetAngles( Angle(0,0,0) )
		self:SetFOV( newfov )

		-- calculate if we should look at the face
		local height = 72/2
		-- fov between 20 and 75,
		-- height between 72/2 and 72
		local frac = InverseLerp( newfov, 75, 20 )
		height = Lerp( frac, 72/2, 64 )

		-- calculate look ang
		local norm = (self:GetCamPos() - Vector(0,0,64))
		norm:Normalize()
		local lookAng = norm:Angle()

		self:SetLookAt( Vector(0,0,height-(2*frac) ) - Vector( 0, 0, newymod*2*(1-frac) ) - lookAng:Right()*newxmod*2*(1-frac) )
		self:SetCamPos( Vector( 64*math.sin( newrot * (math.pi/180)), 64*math.cos( newrot * (math.pi/180)), height + 4*(1-frac)) - Vector( 0, 0, newymod*2*(1-frac) ) - lookAng:Right()*newxmod*2*(1-frac) )

	end

	function pmodel:OnMousePressed( k )
		self.ux = gui.MouseX()
		self.uy = gui.MouseY()
		self.dragging = (k == MOUSE_LEFT) or false 
		self.dragging2 = (k == MOUSE_RIGHT) or false 
	end

	function pmodel:OnMouseReleased( k )
		if self.dragging == true then
			self.rot = self.rot + (gui.MouseX() - self.ux)*self.spinmul
			self.fov = self.fov + (self.uy - gui.MouseY()) * self.zoommul
			self.fov = math.Clamp( self.fov, 20, 75 )
		end

		if self.dragging2 == true then
			self.xmod = self.xmod + (self.ux - gui.MouseX())*0.02
			self.ymod = self.ymod + (self.uy - gui.MouseY())*0.02

			self.xmod = math.Clamp( self.xmod, -16, 16 )
			self.ymod = math.Clamp( self.ymod, -16, 16 )
		end

		self.dragging = false 
		self.dragging2 = false
	end

	function pmodel:OnCursorExited()
		if self.dragging == true or self.dragging2 == true then
			self:OnMouseReleased()
		end
	end

    self:RefreshAppearanceMenu()
end

-- Rebuilds permitted choices from the current job/player after server sync.
-- No arguments or return value; safely ignores late callbacks after closing.
function BODYMAN:RefreshAppearanceMenu()
    local list, preview = self.cpanlist, self.ClientModelPanel
    if not self.MenuIsOpen or not IsValid(list) or not IsValid(preview) then return end
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    if preview:GetModel() ~= ply:GetModel() then preview:SetModel(ply:GetModel()) end
    local ent = preview.Entity
    if not IsValid(ent) then return end
    ent.GetPlayerColor = function() return ply:GetPlayerColor() end
    ent:SetSkin(ply:GetSkin())
    for _, group in ipairs(ply:GetBodyGroups()) do
        ent:SetBodygroup(group.id, ply:GetBodygroup(group.id))
    end
    ent:SetEyeTarget(ent:GetPos() + Vector(200, 0, 64))
    list:Clear()
    list:SetMouseInputEnabled(true)
    local job = ply:getJobTable() or {}
    AddLabel(list, self.strings.Appearance, true)

    if istable(job.model) and #job.model > 0 then
        AddLabel(list, self.strings.Playermodels, true)
        local grid = AddGrid(list, 2)
        for index, model in ipairs(job.model) do
            local name = string.StripExtension(string.GetFileFromFilename(model))
            AddChoice(grid, name, function() return preview:GetModel() == model end, function()
                if BODYMAN._modelSending then return end
                BODYMAN._modelSending = true
                list:SetMouseInputEnabled(false)
                net.Start("bodyman_model_change")
                net.WriteInt(index, 8)
                net.SendToServer()
                timer.Simple(0.8, function()
                    BODYMAN._modelSending = false
                    BODYMAN:RefreshAppearanceMenu()
                end)
            end):SetTooltip(model)
        end
    end

    local skins = job.skins and table.Copy(job.skins) or {}
    if not job.skins then
        for i = 0, ply:SkinCount() - 1 do skins[#skins + 1] = i end
    end
    if job.vipskins and self:IsVip(ply) then
        for _, skin in ipairs(job.vipskins) do
            if not table.HasValue(skins, skin) then skins[#skins + 1] = skin end
        end
    end
    local validSkins = {}
    for _, skin in ipairs(skins) do
        if self:HasSkin(ply, skin) then validSkins[#validSkins + 1] = skin end
    end
    if #validSkins > 0 then
        AddLabel(list, self.strings.Skins, true)
        local grid = AddGrid(list, 4)
        for _, skin in ipairs(validSkins) do
            AddChoice(grid, tostring(skin), function() return IsValid(ent) and ent:GetSkin() == skin end, function()
                if not IsValid(ent) then return end
                ent:SetSkin(skin)
                net.Start("skins_change")
                net.WriteInt(skin, 8)
                net.SendToServer()
            end)
        end
    end

    local groups = job.bodygroups or {}
    if not job.bodygroups then
        for _, group in ipairs(ply:GetBodyGroups()) do
            if group.id > 0 and group.num > 1 then
                groups[group.name] = {}
                for index in pairs(group.submodels) do
                    groups[group.name][#groups[group.name] + 1] = index
                end
                table.sort(groups[group.name])
            end
        end
    end
    local hasGroups = false
    for name, values in SortedPairs(groups) do
        local valid = {}
        for _, value in ipairs(values) do
            if self:HasBodyGroup(ply, name, value) then valid[#valid + 1] = value end
        end
        if #valid > 0 then
            if not hasGroups then AddLabel(list, self.strings.Bodygroups, true) hasGroups = true end
            AddLabel(list, string.upper(name), false)
            local grid = AddGrid(list, 4)
            local id = ent:FindBodygroupByName(name)
            for _, value in ipairs(valid) do
                AddChoice(grid, tostring(value), function() return IsValid(ent) and ent:GetBodygroup(id) == value end, function()
                    if not IsValid(ent) or id < 0 then return end
                    ent:SetBodygroup(id, value)
                    net.Start("bodygroups_change")
                    net.WriteTable({id, value})
                    net.SendToServer()
                end)
            end
        end
    end
    list:InvalidateLayout(true)
end

concommand.Add("bodyman_openmenu", function(ply, cmd)
    if BODYMAN:CanAccessCommand(ply, cmd) then BODYMAN:OpenMenu() end
end)

-- Opens closet administration; no arguments or return value.
function BODYMAN:AdminMenu()
    if not UIReady() then return end
    if IsValid(self.AdminFrame) then self.AdminFrame:MakePopup() return end
    local frame = LDUI.Frame({
        title = "bodyGroupr · Administration", overline = "LOCKDOWN // GESTION DES ARMOIRES",
        accent = LDUI.C.staffAccent, wFrac = 0.36, hFrac = 0.44,
        minW = 560, maxW = 720, minH = 360, maxH = 500,
        footerH = 0, bevel = true,
    })
    self.AdminFrame = frame
    local scroll = vgui.Create("DScrollPanel", frame._content)
    scroll:Dock(FILL)
    LDUI.StyleScroll(scroll)
    local commands = {
        {"bodyman_saveclosets", "Sauvegarder les armoires"},
        {"bodyman_loadclosets", "Restaurer les armoires sauvegardées"},
        {"bodyman_spawncloset", "Créer une armoire"},
        {"bodyman_removeclosets", "Retirer toutes les armoires sans sauvegarder"},
    }
    for _, action in ipairs(commands) do
        local button = LDUI.Button(scroll, action[2], "staff", function()
            if action[1] == "bodyman_removeclosets" then
                LDUI.Confirm(frame, "Retirer les armoires", "Retirer toutes les armoires de la carte ?\nLa sauvegarde sera conservée.",
                    function() RunConsoleCommand(action[1]) end)
            else
                RunConsoleCommand(action[1])
            end
        end)
        button:Dock(TOP)
        button:DockMargin(0, 0, S(10), S(10))
        button:SetTall(S(46))
        button._font = "LD.Small"
        button:SetTooltip(action[2])
        button:SetEnabled(self:CanAccessCommand(LocalPlayer(), action[1]))
    end
end

concommand.Add("bodyman_adminmenu", function(ply, cmd)
    if BODYMAN:CanAccessCommand(ply, cmd) then BODYMAN:AdminMenu() end
end)

list.Set("DesktopWindows", "BodyManEditor", {
    icon = "ld_content/icons/user.svg", title = "bodyGroupr", width = 100, height = 100, onewindow = true,
    init = function(_, window) window:Close() RunConsoleCommand("bodyman_openmenu") end,
})
list.Set("DesktopWindows", "BodyManAdmin", {
    icon = "ld_content/icons/setting.svg", title = "bodyGroupr · Administration", width = 100, height = 100, onewindow = true,
    init = function(_, window) window:Close() RunConsoleCommand("bodyman_adminmenu") end,
})


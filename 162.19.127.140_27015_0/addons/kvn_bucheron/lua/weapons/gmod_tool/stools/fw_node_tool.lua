-- oink.industries
-- lua source: addons/kvn_bucheron/lua/weapons/gmod_tool/stools/fw_node_tool.lua





local FW = ForestWorks
if not FW or not FW.L then return end

TOOL.Category = FW.L("category")
TOOL.Name = "#tool.fw_node_tool.name"

TOOL.ClientConVar = {
	kind = "tree",
	species = "random",
	radius = tostring(FW.Config.Planting.DefaultZoneRadius),
	rotation = "0",
}

TOOL.Information = {
	{ name = "left" },
	{ name = "right" },
	{ name = "reload" },
}

if CLIENT then
	language.Add("tool.fw_node_tool.name", FW.L("admin_tool_name"))
	language.Add("tool.fw_node_tool.desc", FW.L("admin_tool_desc"))
	language.Add("tool.fw_node_tool.left", FW.L("admin_tool_left"))
	language.Add("tool.fw_node_tool.right", FW.L("admin_tool_right"))
	language.Add("tool.fw_node_tool.reload", FW.L("admin_tool_reload"))
end

local function superadmin(tool)
	local owner = tool:GetOwner()
	if IsValid(owner) and owner:IsSuperAdmin() then return owner end
end

function TOOL:LeftClick(tr)
	local owner = superadmin(self)

	if not owner then
		if SERVER and IsValid(self:GetOwner()) then FW.Fail(self:GetOwner(), "admin_only") end

		return false
	end

	if not tr.Hit or tr.HitSky then return false end
	if IsValid(tr.Entity) and (tr.Entity:IsPlayer() or FW.Classes[tr.Entity:GetClass()]) then return false end
	if tr.HitNormal.z < 0.5 then return false end
	if CLIENT then return true end

	return FW.Admin.PlaceNode(
		owner, tr.HitPos,
		self:GetClientInfo("kind"),
		self:GetClientInfo("species"),
		self:GetClientNumber("radius", FW.Config.Planting.DefaultZoneRadius),
		self:GetClientNumber("rotation", 0)
	) == true
end

function TOOL:RightClick(tr)
	local owner = superadmin(self)
	if not owner or not tr.Hit then return false end
	if CLIENT then return true end

	return FW.Admin.RemoveNode(owner, tr.HitPos, tr.Entity) == true
end


function TOOL:Reload()
	local owner = superadmin(self)
	if not owner or CLIENT then return false end
	if (owner.FWNextShow or 0) > CurTime() then return false end

	owner.FWNextShow = CurTime() + 1.5

	return FW.Admin.ShowNodes(owner) == true
end

if SERVER then return end

function TOOL.BuildCPanel(panel)
	panel:Help(FW.L("admin_tool_desc"))

	local kindCVar = GetConVar("fw_node_tool_kind")
	local kind = panel:ComboBox(FW.L("admin_kind"), "fw_node_tool_kind")
	kind:SetSortItems(false)

	for _, id in ipairs(FW.NodeKinds) do
		kind:AddChoice(FW.L("admin_kind_" .. id), id, kindCVar ~= nil and kindCVar:GetString() == id)
	end

	local speciesCVar = GetConVar("fw_node_tool_species")
	local species = panel:ComboBox(FW.L("admin_species"), "fw_node_tool_species")
	species:SetSortItems(false)
	species:AddChoice(FW.L("admin_species_random"), "random", speciesCVar ~= nil and speciesCVar:GetString() == "random")

	for _, id in ipairs(FW.Config.SpeciesOrder) do
		species:AddChoice(FW.SpeciesName(id), id, speciesCVar ~= nil and speciesCVar:GetString() == id)
	end

	panel:NumSlider(FW.L("admin_radius"), "fw_node_tool_radius", 64, 4000, 0)
	panel:NumSlider(FW.L("admin_rotation"), "fw_node_tool_rotation", -180, 180, 0)

	panel:Button(FW.L("admin_btn_show"), "forestworks_show")
	panel:Button(FW.L("admin_btn_reload"), "forestworks_reload_nodes")
	panel:Button(FW.L("admin_btn_diag"), "forestworks_diagnostic")
end


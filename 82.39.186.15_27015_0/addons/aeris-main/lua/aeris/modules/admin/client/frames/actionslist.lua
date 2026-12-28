-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/admin/client/frames/actionslist.lua
local BUTTON_GAP = 6

local function goToStaffRoom(iRoom)
	net.Start("Aeris.Admin:StaffRoom")
	net.WriteUInt(iRoom, 2)
	net.SendToServer()
end

local ACTIONS = {
	{
		name = "Gestion des reports",
		doClick = function(vParent)
			Aeris.Admin:CreateReportsList(vParent)
		end
	},
	{
		name = "Actions joueurs",
		doClick = function()
			Aeris.StaffMenu:Open("players")
		end
	},
	{
		name = "Notes des tickets",
		doClick = function()
			net.Start("Aeris.Admin:TicketRatings")
			net.SendToServer()
		end
	},
	{
		name = "TP salle staff 1",
		doClick = function()
			goToStaffRoom(1)
		end
	},
	{
		name = "TP salle staff 2",
		doClick = function()
			goToStaffRoom(2)
		end
	}
}

function Aeris.Admin:CreateActionsList(vParent)
	vParent:Clear()

	local iTall = 0
	for _, tAction in ipairs(ACTIONS) do
		local vButton = Aeris.Admin.AddHudButton(vParent, tAction.name, false)
		vButton:Dock(TOP)
		vButton:DockMargin(0, 0, 0, RY(BUTTON_GAP))
		vButton.DoClick = function()
			tAction.doClick(vParent)
		end
		iTall = iTall + vButton:GetTall() + RY(BUTTON_GAP)
	end
	vParent:SetTall(iTall)
end


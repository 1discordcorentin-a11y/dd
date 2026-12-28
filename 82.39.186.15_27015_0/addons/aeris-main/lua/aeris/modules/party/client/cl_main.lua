-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/party/client/cl_main.lua
local ICON = "aeris/police/team.png"

Aeris.Party.Members = Aeris.Party.Members or {}

local vInvite

local function findMember(ply)
	for _, tMember in ipairs(Aeris.Party.Members) do
		if tMember.index == ply:EntIndex() then return tMember end
	end
end

function Aeris.Party:IsLeader()
	local tMember = findMember(LocalPlayer())

	return tMember ~= nil and tMember.leader
end

net.Receive("Aeris.Party:Roster", function()
	local tMembers = {}
	for i = 1, net.ReadUInt(4) do
		tMembers[i] = {
			index = net.ReadUInt(8),
			leader = net.ReadBool(),
			name = net.ReadString(),
			pokemon = net.ReadString(),
			level = net.ReadUInt(10),
			health = 1,
			maxHealth = 1,
			state = Aeris.Party.STATES.Normal,
		}
	end

	Aeris.Party.Members = tMembers
	hook.Run("Aeris:Party:RosterChanged")
end)

net.Receive("Aeris.Party:Vitals", function()
	for _, tMember in ipairs(Aeris.Party.Members) do
		tMember.health = net.ReadUInt(16)
		tMember.maxHealth = net.ReadUInt(16)
		tMember.state = net.ReadUInt(2)
	end
end)

net.Receive("Aeris.Party:Invite", function()
	local pInviter = Entity(net.ReadUInt(8))
	local flEnd = net.ReadFloat()
	local sIntro = (IsValid(pInviter) and pInviter:Nick() or "Un joueur") .. " t'invite dans son groupe."
	local bAnswered = false
	local function answer(bAccepted)
		if bAnswered then return end

		bAnswered = true
		net.Start("Aeris.Party:Answer")
		net.WriteBool(bAccepted)
		net.SendToServer()
	end

	local tData = {
		title = "Groupe",
		content = sIntro,
		confirm = "Rejoindre",
		type = "two-choices",
		second_choice_text = "Refuser",
		callback = function() answer(true) end,
		second_choice_callback = function() answer(false) end,
	}

	vInvite = Aeris.Modals:CreateModal(tData)
	Aeris:PlaySound("notification", 1)

	local fnThink = vInvite.Think
	vInvite.Think = function(self)
		tData.content = sIntro .. " Réponse dans " .. math.max(0, math.ceil(flEnd - CurTime())) .. " s"
		fnThink(self)
	end
	vInvite.OnRemove = function() answer(false) end
end)

net.Receive("Aeris.Party:CloseInvite", function()
	if IsValid(vInvite) == false then return end

	vInvite.OnRemove = nil
	vInvite:Close()
end)

local function canInvite(_, pTarget)
	if pTarget:IsPlayer() == false or not pTarget:GetCharacterType() or findMember(pTarget) then return false end

	return #Aeris.Party.Members == 0 or Aeris.Party:IsLeader()
end

local function addInteraction()
	local tInteractions = Aeris.Interaction.Config.Interactions
	for _, tInteraction in ipairs(tInteractions) do
		if tInteraction.action == "party" then return end
	end

	tInteractions[#tInteractions + 1] = {
		name = "Inviter dans mon groupe",
		icon = Material(ICON, "smooth mips"),
		action = "party",
		sizeIcon = {20, 20},
		condition = canInvite,
		function_callback = function(pTarget)
			net.Start("Aeris.Party:Invite")
			net.WriteUInt(pTarget:EntIndex(), 8)
			net.SendToServer()
			Aeris.Interaction:CloseMenu()
		end,
	}
end

hook.Add("Aeris:Loaded", "aeris/party/add-interaction", addInteraction)


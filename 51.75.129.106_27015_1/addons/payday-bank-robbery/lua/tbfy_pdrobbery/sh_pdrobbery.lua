-- oink.industries
-- lua source: addons/payday-bank-robbery/lua/tbfy_pdrobbery/sh_pdrobbery.lua

local PLAYER = FindMetaTable("Player")
local LangTbl = PDRobberyConfig.Language[PDRobberyConfig.LanguageToUse]

PDEquipment = {
	EXPLOSIVE = 1,
	DRILL = 2
}

function PD_FormatMoney(amount)
	if DarkRP then
		return DarkRP.formatMoney(amount)
	else
		return "$" .. string.Comma(amount)
	end
end

function PLAYER:PDAdminAccess()
	return PDRobberyConfig.AdminAccessCustomCheck(self)
end

function CheckGovernmentAmount()
	if PDRobberyConfig.RequirementScale then
		return (GetCriminalAmount()/PDRobberyConfig.RequirementScaleValue) <= GetGovernmentAmount()
	else
		return PDRobberyConfig.RequiredCPs <= GetGovernmentAmount()
	end
end

function CheckPlayerAmount()
    return PDRobberyConfig.RequiredPlayers <= #player.GetAll()
end

function PD_CheckOtherJobsAmount()
    return PDRobberyConfig.RequiredBankers <= GetBankerAmount()
end

function GetBankerAmount()
    local Amount = 0

	for k,v in pairs(PDRobberyConfig.BankerJobs) do
	    Amount = Amount+#team.GetPlayers(k)
	end

	return Amount
end

function GetCriminalAmount()
    local Amount = 0

	for k,v in pairs(PDRobberyConfig.CriminalJobs) do
	    Amount = Amount+#team.GetPlayers(k)
	end

	return Amount
end

function GetGovernmentAmount()
    local Amount = 0

	for k,v in pairs(PDRobberyConfig.GovernmentJobs) do
	    Amount = Amount+#team.GetPlayers(k)
	end

	return Amount
end

function PLAYER:IsGovernment()
	if !PDRobberyConfig.GovernmentJobs then PDR_InitJobsConfig() end
	return PDRobberyConfig.GovernmentJobs[self:Team()]
end

function PLAYER:IsCriminal()
	if !PDRobberyConfig.CriminalJobs then PDR_InitJobsConfig() end
    return PDRobberyConfig.CriminalJobs[self:Team()]
end

function PLAYER:IsBanker()
	if !PDRobberyConfig.BankerJobs then PDR_InitJobsConfig() end
	return PDRobberyConfig.BankerJobs[self:Team()]
end

function PLAYER:CanTouchBag()
	if !PDRobberyConfig.BagGrabWhiteListed then PDR_InitJobsConfig() end
	return PDRobberyConfig.BagGrabWhiteListed[self:Team()]
end

function PLAYER:getPDEquipment(equipment)
	if !self.PDEquipment then
		self.PDEquipment = {}
	end
	
	return self.PDEquipment[equipment] or 0
end

function PLAYER:DropKeycardOnDeath()
	if !PDRobberyConfig.KeycardHolders then PDR_InitJobsConfig() end
	return PDRobberyConfig.KeycardHolders[self:Team()]
end

function PD_CheckAmountConditions(Player, entity)
	if PDRobberyConfig.CPsRestriction[entity] and !CheckGovernmentAmount() then
		if SERVER then
			TBFY_Notify(Player, 1, 4, string.format(LangTbl.NotEnoughCPs,PDRobberyConfig.RequiredCPs))
		end
		return false
	elseif PDRobberyConfig.PlayersRestriction[entity] and !CheckPlayerAmount() then
		if SERVER then
			TBFY_Notify(Player, 1, 4, string.format(LangTbl.NotEnoughPlayers,PDRobberyConfig.RequiredPlayers))
		end
		return false
	elseif PDRobberyConfig.BankersRestriction[entity] and !PD_CheckOtherJobsAmount() then
		if SERVER then
			TBFY_Notify(Player, 1, 4, string.format(LangTbl.NotEnoughBankers,PDRobberyConfig.RequiredBankers))
		end
		return false
	end
	return true
end

hook.Add("canLockpick", "PDR_CanCacheLockpicking", function(Player, Ent, TraceTbl)
	if Ent:GetNWBool("keycardreq", false) then return false end

	local Class = Ent:GetClass()
	local entityName = ""
	if Class == "tbfy_pdr_depositbox" then
		entityName = "depositbox"
	elseif Class == "tbfy_pdr_lock" then
		entityName = "weaponcache"
	end
	if entityName != "" then
		if Player:IsCriminal() and PD_CheckAmountConditions(Player, entityName) then
			return !Ent:GetNWBool("Lockpicked", false)
		else
			return false
		end
	end
end)

hook.Add("lockpickTime", "PDR_CacheLockpickTime", function(Player, Ent)
    if Ent:GetClass() == "tbfy_pdr_lock" then
	    return PDRobberyConfig.CacheLockpickTime
	elseif Ent:GetClass() == "tbfy_pdr_depositbox" then
	    return PDRobberyConfig.DepositboxLockpickTime
	end
end)

hook.Add("ShouldCollide", "PDR_NoCollisionDetector", function(ent1,ent2)
    if (ent1:GetClass() == "tbfy_pdr_detector" and ent2:isDoor()) or (ent2:GetClass() == "tbfy_pdr_detector" and ent1:isDoor()) then
        return false
    end
end)

hook.Add("CanTool", "PD_RestrictPDTools", function(Player, trace, tool)
	if tool == "securitydoor" and !Player:PDAdminAccess() then
		return false
	end
end)

hook.Add("PhysgunPickup", "pdrobb_dontpickbags", function(Player, Ent) if !Player:PDAdminAccess() and Ent:GetClass() == "tbfy_bagged_item" then return false end end)


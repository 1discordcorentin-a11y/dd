-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/charactercreator/client/trainer_load.lua
local CC = Aeris.CharacterCreator
local Corps = Aeris.ZA.Corps
local Sheet = Aeris.ZA.Sheet
local CONFIG = Aeris.ZA.Config
local UPDATE_TIME = 0.4
local REQUEST_COOLDOWN = 2
local FIRST_SLOT = CONFIG.PreviewSlots + 1
local FIRST_SMALL_SLOT = FIRST_SLOT + CONFIG.SkinSlots
local LAST_SLOT = FIRST_SMALL_SLOT + CONFIG.SmallSkinSlots - 1

CC.PlayerTrainerDrafts = CC.PlayerTrainerDrafts or {}

for name, key in pairs({HairColor = "AerisHairColor", SkinColor = "AerisSkinColor"}) do
	matproxy.Add({
		name = name,
		init = function(self, _, values) self.Result = values.resultvar end,
		bind = function(self, material, ent)
			if not IsValid(ent) then return end

			local parent = ent:GetParent()
			local color = IsValid(parent) and parent[key] or ent[key] or color_white
			material:SetVector(self.Result, Vector(color.r / 255, color.g / 255, color.b / 255))
		end
	})
end

local function requestAppearance(ply)
	local now = CurTime()
	if (ply.AerisNextLookRequest or 0) > now then return end

	ply.AerisNextLookRequest = now + REQUEST_COOLDOWN
	net.Start("Aeris:CharacterCreator:RequestTrainerAppearance")
	net.WriteEntity(ply)
	net.SendToServer()
end

function CC:ClearTrainerCharacter(ply)
	if IsValid(ply) and ply.ZaSheet then Corps.Clear(ply) end
end

function CC:LoadTrainerCharacter(ply, draft)
	draft = draft or self.PlayerTrainerDrafts[ply:SteamID()]
	if ply:IsDormant() then return self:ClearTrainerCharacter(ply) end
	if not draft then
		self:ClearTrainerCharacter(ply)
		if ply:GetCharacterType() == "trainer" then requestAppearance(ply) end

		return
	end

	local sheet = self:GetSheet(draft)
	if ply:GetModel() ~= Sheet.GetHeadModel(sheet) then return self:ClearTrainerCharacter(ply) end

	local outfit = Aeris.VeloSeller and Aeris.VeloSeller:GetOutfit(ply, draft.gender)
	local isRolling = Aeris.Rollers ~= nil and Aeris.Rollers:IsActive(ply)
	if ply.ZaSheet == sheet and ply.ZaOutfit == outfit and ply.ZaIsRolling == isRolling then return end

	ply.ZaOutfit, ply.ZaIsRolling = outfit, isRolling
	Corps.Apply(ply, sheet)
end

local function getSlotRange(rank, distance)
	if rank <= CONFIG.SkinSlots and distance < CONFIG.SkinDistance ^ 2 then return FIRST_SLOT, FIRST_SMALL_SLOT - 1 end
	if distance < CONFIG.SmallSkinDistance ^ 2 then return FIRST_SMALL_SLOT, LAST_SLOT end
end

local function findSlot(first, last, used)
	for slot = first, last do
		if not used[slot] then return slot end
	end
end

local function assignSlots(list)
	local me, eye = LocalPlayer(), EyePos()
	local distances = {}
	for _, ply in ipairs(list) do distances[ply] = ply == me and 0 or ply:GetPos():DistToSqr(eye) end
	table.sort(list, function(a, b) return distances[a] < distances[b] end)

	local used, waiting = {}, {}
	for rank, ply in ipairs(list) do
		local first, last = getSlotRange(rank, distances[ply])
		local slot = ply.ZaSlot
		if not first then
			Corps.SetSlot(ply, nil)
		elseif slot and slot >= first and slot <= last and not used[slot] then
			used[slot] = true
			Corps.SetSlot(ply, slot)
		else
			waiting[#waiting + 1] = {ply = ply, first = first, last = last}
		end
	end
	for _, entry in ipairs(waiting) do
		local slot = findSlot(entry.first, entry.last, used)
		if slot then used[slot] = true end
		Corps.SetSlot(entry.ply, slot)
	end
end

function CC:UpdateTrainers()
	if not IsValid(LocalPlayer()) then return end

	local shown = {}
	for _, ply in player.Iterator() do
		if not ply:IsBot() then self:LoadTrainerCharacter(ply) end
		if ply.ZaSheet then shown[#shown + 1] = ply end
	end
	assignSlots(shown)
end

function CC:ScheduleTrainerBodyPartsReload()
	timer.Create("aeris/charactercreator/reload-looks", 0, 1, function() self:UpdateTrainers() end)
end

timer.Create("aeris/charactercreator/update-looks", UPDATE_TIME, 0, function() CC:UpdateTrainers() end)

hook.Add("NotifyShouldTransmit", "aeris/charactercreator/reload-looks", function(ent)
	if ent:IsPlayer() then CC:ScheduleTrainerBodyPartsReload() end
end)

hook.Add("EntityRemoved", "aeris/charactercreator/clear-look", function(ent, isFullUpdate)
	if isFullUpdate or not ent:IsPlayer() then return end

	CC.PlayerTrainerDrafts[ent:SteamID()] = nil
	CC:ClearTrainerCharacter(ent)
end)


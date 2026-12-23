-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/61-voitures-redwine.lua
















local function coques(v)
	return v.RedwineProps
end

local function raccrocher(v)
	for _, p in ipairs(coques(v) or {}) do
		if IsValid(p) then
			if p:GetParent() ~= v then
				p:SetParent(nil)
				p:SetPos(v:GetPos())
				p:SetAngles(v:GetAngles())
				p:SetParent(v)
			end
			if p:GetNoDraw() then p:SetNoDraw(false) end
		end
	end
end

local function cacher(v)
	for _, p in ipairs(coques(v) or {}) do
		if IsValid(p) then p:SetNoDraw(true) end
	end
end

hook.Add("NotifyShouldTransmit", "KavenRedWine", function(v, present)
	if not (IsValid(v) and coques(v)) then return end
	if present then raccrocher(v) else cacher(v) end
end)




timer.Create("KavenRedWine", 1, 0, function()
	if not (RedWine and RedWine.Props) then return end
	for _, v in ipairs(ents.FindByClass("prop_vehicle_jeep")) do
		if v.RedwineProps then
			if v:IsDormant() then cacher(v) else raccrocher(v) end
		elseif not v:IsDormant() and v.GetVehicleClass and RedWine.Props[v:GetVehicleClass()] then
			local creer = hook.GetTable().OnEntityCreated
			creer = creer and creer["RedWine.CreateClientsideProps"]
			if creer then creer(v) end
		end
	end
end)


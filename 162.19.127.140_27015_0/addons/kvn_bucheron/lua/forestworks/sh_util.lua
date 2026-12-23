-- oink.industries
-- lua source: addons/kvn_bucheron/lua/forestworks/sh_util.lua






local FW = ForestWorks

FW.Util = FW.Util or {}
local U = FW.Util

FW.STAGE_HEALTHY = 1
FW.STAGE_DAMAGED = 2
FW.STAGE_CRITICAL = 3


FW.Classes = {
	fw_tree = true,
	fw_fallen_tree = true,
	fw_log = true,
	fw_plank_bundle = true,
	fw_log_cart = true,
	fw_sawmill = true,
	fw_workbench = true,
	fw_sapling_station = true,
	fw_wood_buyer = true,
	fw_log_buyer = true,
	fw_sapling = true,
	fw_product = true,
	fw_generator = true,
	fw_refiner = true,
	fw_conveyor = true,
	fw_log_deck = true,
	fw_sawline = true,
	fw_planter = true,
	fw_trailer = true,
}

FW.NodeKinds = { "tree", "sawmill", "workbench", "buyer", "log_buyer", "sapling_station", "zone" }

FW.NodeClasses = {
	tree = "fw_tree",
	sawmill = "fw_sawmill",
	workbench = "fw_workbench",
	buyer = "fw_wood_buyer",
	log_buyer = "fw_log_buyer",
	sapling_station = "fw_sapling_station",
}


FW.Action = {
	PayAccess = 1,
	SawNormal = 2,
	SawQuality = 3,
	SawAll = 4,
	Cancel = 5,
	TakeOutput = 6,
	TakeBundles = 7,
	Service = 8,
	Refuel = 9,
	Craft = 10,
	SellItem = 11,
	SellLog = 12,
	SellAllLogs = 13,
	Buy = 15,
	Repair = 16,
	PlantMode = 17,
	CartLoad = 18,
	CartTake = 19,
	CartLock = 20,
	CartPush = 21,
	CartStore = 22,
	PowerToggle = 23,
	PowerRefuel = 24,
	PowerBuyFuel = 25,
	Refine = 26,
	RefineAll = 27,
	ConveyorMode = 28,
	ConveyorTake = 29,
	PlanterPlant = 30,
	PlanterWater = 31,
	PlanterUnmark = 44,
	ContractTake = 32,
	ContractDeliver = 33,
	TrailerHitch = 34,
	ContractDrop = 35,
	PowerLink = 36,
	CartUnload = 39,
	CartUnloadAll = 40,
	DeckUnload = 41,
	TrailerStrap = 42,
	MachineUpgrade = 37,
	Sharpen = 43,
}

FW.Menu = {
	ToggleJob = 1,
	GiveTools = 2,
	Skill = 3,
	Place = 4,
	Use = 5,
	Bundle = 6,
	Plant = 7,
	SummonCart = 8,
	StoreCart = 9,
	TakeStored = 10,
	BuyEquipment = 11,
	Dismantle = 12,
	BuyItem = 13,
	RepairTools = 14,
	SellStack = 15,
	SellCart = 16,
	SellStored = 17,
	UpgradeTool = 18,
	TutorialSkip = 19,
}






local function flat(v) return Vector(v.x, v.y, 0) end


local BELTS = { fw_conveyor = true, fw_log_deck = true }

function FW.IsBelt(class)
	return BELTS[class] == true
end


function FW.IsLogStore(class)
	return class == "fw_log_deck" or class == "fw_sawline"
end


function FW.ChainPair(a, b)
	if not (BELTS[a] or BELTS[b]) then return false end
	if (a == "fw_log_deck" and b == "fw_refiner") or (b == "fw_log_deck" and a == "fw_refiner") then return false end
	if a == "fw_log_deck" and b == "fw_log_deck" then return false end

	return true
end

function FW.ChainSnap(ent, sameOwner)
	local chain = FW.Config.Chain
	local mine = chain and chain.Ports[ent:GetClass()]
	if not mine then return end

	local yaw, here = ent:GetAngles().y, ent:GetPos()
	local best, bestDistance

	for class, theirs in pairs(chain.Ports) do
		for _, other in ipairs(ents.FindByClass(class)) do
			if other ~= ent and other:GetPos():DistToSqr(here) <= chain.Search * chain.Search and sameOwner(other)
				and FW.ChainPair(ent:GetClass(), class) then
				for _, p in ipairs(mine) do
					for _, q in ipairs(theirs) do
						if p.kind ~= q.kind then
							local pw, qw = flat(ent:LocalToWorld(p.pos)), flat(other:LocalToWorld(q.pos))
							local distance = pw:Distance(qw)
							local turn = math.NormalizeAngle(other:GetAngles().y + q.dir - (yaw + p.dir))

							if distance <= chain.SnapDistance and math.abs(turn) <= chain.SnapAngle and (not bestDistance or distance < bestDistance) then
								local newYaw = yaw + turn
								local offset = LocalToWorld(p.pos, angle_zero, vector_origin, Angle(0, newYaw, 0))
								local spot = qw - flat(offset)

								best, bestDistance = { pos = Vector(spot.x, spot.y, here.z), yaw = newYaw, other = other, from = pw, to = qw }, distance
							end
						end
					end
				end
			end
		end
	end

	return best
end


function FW.Rarity(id)
	local cfg = FW.Config.Planter
	local tier = FW.Util.Int((cfg.Rarity or {})[id], 1, 5, 1)
	local rgb = (cfg.RarityColors or {})[tier] or { 200, 200, 200 }

	return tier, Color(rgb[1], rgb[2], rgb[3])
end


function FW.FormatMinutes(minutes)
	minutes = math.max(1, math.ceil(tonumber(minutes) or 0))
	if minutes < 60 then return FW.L("time_minutes", minutes) end

	local hours, rest = math.floor(minutes / 60), minutes % 60
	if rest == 0 then return FW.L("time_hours", hours) end

	return FW.L("time_hours_minutes", hours, string.format("%02d", rest))
end




function U.IsFinite(value)
	return isnumber(value) and value == value and value > -math.huge and value < math.huge
end

function U.Int(value, low, high, default)
	value = tonumber(value)
	if not U.IsFinite(value) then return default end

	return math.Clamp(math.floor(value), low, high)
end

function U.Number(value, low, high, default)
	value = tonumber(value)
	if not U.IsFinite(value) then return default end

	return math.Clamp(value, low, high)
end

function U.Round(value)
	return math.floor(value + 0.5)
end


function U.CutString(text, limit)
	text = string.gsub(tostring(text or ""), "%z", "")
	if #text <= limit then return text end

	while limit > 0 do
		local byte = string.byte(text, limit + 1)
		if not byte or byte < 128 or byte >= 192 then break end
		limit = limit - 1
	end

	return string.sub(text, 1, limit)
end

function U.Color(rgb, alpha)
	return Color(rgb[1], rgb[2], rgb[3], alpha or 255)
end


function FW.Debug(...)
	if FW.Config.Debug then print("[ForestWorks]", ...) end
end




function FW.IsDarkRP()
	return FW.Config.DarkRP.Enabled == true and istable(DarkRP) and isfunction(DarkRP.getPhrase)
end

function FW.JobTeam()
	local id = _G[FW.Config.DarkRP.TeamGlobal]
	if isnumber(id) then return id end


	if isfunction(DarkRP and DarkRP.getJobByCommand) then
		local job, index = DarkRP.getJobByCommand(FW.Config.DarkRP.Job.Command)
		if job and isnumber(index) then return index end
		if job and isnumber(job.team) then return job.team end
	end
end

function FW.IsLumberjack(ply)
	if not IsValid(ply) then return false end



	if FW.IsDarkRP() then
		local id = FW.JobTeam()

		return id ~= nil and ply:Team() == id
	end

	return ply:GetNWBool("FW.Job", false)
end

function FW.CanUseTools(ply)
	if not IsValid(ply) then return false end

	return not FW.Config.Access.RestrictTools or FW.IsLumberjack(ply)
end


function FW.CanHandleWood(ply)
	local access = FW.Config.Access
	if not access.RestrictTools or not access.RestrictStations or access.AllowPaidOthers then return IsValid(ply) end

	return FW.IsLumberjack(ply)
end


function FW.IsVIP(ply)
	if not IsValid(ply) or not ply:IsPlayer() then return false end

	local cfg = FW.Config.VIP
	if not cfg then return false end




	local vip = KAVEN and KAVEN.VIP

	if cfg.KavenModule and istable(vip) and isfunction(vip.A) then
		local ok, has = pcall(vip.A, ply, cfg.KavenModule)

		return ok and has == true
	end

	if cfg.Admins and ply:IsSuperAdmin() then return true end

	local group = string.lower(ply:GetUserGroup() or "")

	for _, name in ipairs(cfg.Groups or {}) do
		if string.lower(name) == group then return true end
	end

	return false
end


function FW.MachineRank(ent, id)
	return IsValid(ent) and ent:GetNWInt("FW.Up." .. id, 0) or 0
end


function FW.MachineLevel(ent)
	return 1 + FW.MachineRank(ent, "level")
end


function FW.UpgradeFactor(ent, id)
	local def = FW.Config.MachineUpgrades and FW.Config.MachineUpgrades.level
	if not def or not IsValid(ent) or not def.Machines[ent:GetClass()] then return 1 end

	local rank = FW.MachineRank(ent, "level")

	if id == "speed" then return math.max(def.MinSpeed or 0.4, 1 - rank * def.PerRank) end
	if id == "yield" then return 1 + rank * (def.YieldPerRank or 0) end

	return 1
end

function FW.GetLevel(ply)
	return ply:GetNWInt("FW.Level", 1)
end

function FW.FormatMoney(amount)
	amount = math.floor(tonumber(amount) or 0)

	if FW.IsDarkRP() and isfunction(DarkRP.formatMoney) then
		return DarkRP.formatMoney(amount)
	end

	local negative = amount < 0
	local digits = string.reverse(tostring(math.abs(amount)))
	digits = string.reverse((string.gsub(digits, "(%d%d%d)", "%1 ")))

	return FW.L("money_format", (negative and "-" or "") .. string.Trim(digits))
end




FW.Equipment = FW.Equipment or {}
local Equip = FW.Equipment

function Equip.Find(id)
	for _, item in ipairs(FW.Config.Equipment.Items) do
		if item.id == id then return item end
	end
end

function Equip.ByClass(class)
	for _, item in ipairs(FW.Config.Equipment.Items) do
		if item.class == class then return item end
	end
end





function Equip.Owned(ply, class, id)
	local list = {}
	local steamid = SERVER and FW.Data.SteamID(ply) or nil

	for _, ent in ipairs(ents.FindByClass(class)) do
		if ent:GetNWBool("FW.Bought", false) and not ent.FWTaken
			and ((steamid and ent.FWOwnerID == steamid) or (not steamid and ent:GetFWOwner() == ply))
			and (not id or ent:GetNWString("FW.Item", "") == id) then
			list[#list + 1] = ent
		end
	end

	return list
end

function Equip.CanShop(ply)
	return IsValid(ply) and (not FW.Config.Access.RestrictTools or FW.IsLumberjack(ply))
end


function Equip.CartCount(ply)
	local profile

	if SERVER then profile = FW.Data.Get(ply) else profile = FW.Local end
	if not profile or profile.cart ~= true then return 0 end

	return math.max(1, tonumber(profile.carts) or 1)
end

function Equip.HasCart(ply)
	if not FW.Config.Cart.RequirePurchase then return true end

	return Equip.CartCount(ply) > 0
end



function Equip.Check(ply, item, placed)
	if not IsValid(ply) or not item then return false, "invalid_request" end
	if item.retired then return false, "equip_retired" end
	if not Equip.CanShop(ply) then return false, "not_lumberjack" end
	if FW.GetLevel(ply) < (item.level or 1) then return false, "equip_level" end
	if item.vip and not FW.IsVIP(ply) then return false, "equip_vip" end

	if item.class == "fw_log_cart" then
		if Equip.CartCount(ply) >= (item.max or 1) then return false, "equip_cart_owned" end

		return true
	end

	if (placed or #Equip.Owned(ply, item.class, not item.group and item.id or nil)) >= item.max then
		return false, item.group and ("equip_one_" .. item.group) or "equip_max"
	end

	return true
end

function Equip.FailText(ply, item, placed)
	local _, key = Equip.Check(ply, item, placed)

	return FW.L(key or "invalid_request", key == "equip_level" and item.level or item.max)
end



local function categoryExists(name)
	local all = isfunction(DarkRP.getCategories) and DarkRP.getCategories() or nil
	if not istable(all) or not istable(all.entities) then return false end

	for _, category in ipairs(all.entities) do
		if category.name == name then return true end
	end

	return false
end

local function registerEquipment(team)
	local cfg = FW.Config.Equipment
	if not cfg.F4 or not isfunction(DarkRP.createEntity) then return end

	if isfunction(DarkRP.createCategory) and not categoryExists(cfg.Category) then
		DarkRP.createCategory({
			name = cfg.Category,
			categorises = "entities",
			startExpanded = true,
			color = U.Color(cfg.CategoryColor),
			canSee = function() return true end,
			sortOrder = cfg.CategoryOrder or 40,
		})
	end

	for index, item in ipairs(cfg.Items) do

		local description = FW.Language and FW.Language["equip_desc_" .. item.id] and FW.L("equip_desc_" .. item.id) or nil

		if not item.retired then DarkRP.createEntity(FW.L("equip_" .. item.id), {
			ent = item.class,
			model = FW.Config.Models[item.model] or FW.Config.EmergencyModel,
			price = item.price,
			max = item.max,
			cmd = "fw_buy_" .. item.id,
			allowed = isnumber(team) and FW.Config.Access.RestrictTools and { team } or nil,
			category = cfg.Category,
			description = description,
			sortOrder = index,
			customCheck = function(ply) return (Equip.Check(ply, item)) end,
			CustomCheckFailMsg = function(ply) return Equip.FailText(ply, item) end,
			spawn = function(ply, tr) return FW.Equipment.Spawn(ply, item, tr) end,
		}) end
	end
end


hook.Add("postLoadCustomDarkRPItems", "ForestWorks.CreateJob", function()
	local cfg = FW.Config.DarkRP
	if not cfg.Enabled or not istable(DarkRP) then return end

	if cfg.AutoCreateJob and not isnumber(_G[cfg.TeamGlobal]) and isfunction(DarkRP.createJob)
		and not (isfunction(DarkRP.getJobByCommand) and DarkRP.getJobByCommand(cfg.Job.Command)) then
		local job = cfg.Job

		_G[cfg.TeamGlobal] = DarkRP.createJob(job.Name, {
			color = U.Color(job.Color),
			model = job.Models,
			description = FW.L("job_description"),
			weapons = {},
			command = job.Command,
			max = job.Max,
			salary = job.Salary,
			admin = 0,
			vote = false,
			hasLicense = false,
			category = job.Category,
		})
	end

	registerEquipment(FW.JobTeam())
end)




function FW.SpeciesData(id)
	return isstring(id) and FW.Config.Species[id] or nil
end

function FW.SpeciesName(id)
	return FW.L("species_" .. tostring(id))
end


local CUT_THROUGH = { fw_log = true, fw_plank_bundle = true, fw_log_cart = true, fw_sapling = true, fw_trailer = true, fw_planter = true }

function FW.CutFilter(user)
	return function(hit)
		return hit ~= user and not CUT_THROUGH[hit:GetClass()]
	end
end






function FW.CutSpot(ent, near)
	if not IsValid(ent) then return end

	local cfg = FW.Config.Harvest
	local class = ent:GetClass()

	if class == "fw_tree" then
		local def = FW.SpeciesData(ent:GetSpecies())
		local radius = def and (def.BarkRadius or def.TrunkRadius * 0.72) or 12
		local lift = FW.FellPhase(ent) == 2 and FW.Config.Felling.BackLift or 0

		return ent:GetPos() + Vector(0, 0, cfg.SpotHeight + lift), Vector(0, 0, 1), cfg.SpotHalf, radius
	end

	if class == "fw_fallen_tree" and ent.NearestZone then
		local zone = ent:NearestZone(near or ent:GetPos())
		if not zone then return end

		return ent:LocalToWorld(Vector(ent:ZoneOffset(zone), 0, 0)), ent:GetForward(), cfg.SpotHalfFallen, ent:TrunkRadius()
	end
end


function FW.TreeVariantMul(variant)
	variant = tonumber(variant) or 50

	local height = 0.86 + (variant % 10) / 9 * 0.26
	local girth = 0.9 + math.floor(variant / 10) / 9 * 0.2

	return Vector(girth, girth, height)
end





function FW.FellPhase(tree)
	return tree.GetNotchCut and tree:GetNotchCut() >= 1 and 2 or 1
end


function FW.FellDirection(tree, from)
	if tree.GetNotchCut and tree:GetNotchCut() > 0 then return Angle(0, tree:GetNotchYaw(), 0):Forward() end

	local d = (from or tree:GetPos()) - tree:GetPos()
	d.z = 0

	if FW.Config.Felling.Simple then d = -d end

	if d:LengthSqr() < 1 then return Angle(0, tree:GetAngles().y, 0):Forward() end

	d:Normalize()

	return d
end


function FW.FellProgress(tree)
	if not IsValid(tree) or not tree.GetNotchCut then return 0 end

	local share = FW.Config.Felling.NotchShare

	return math.Clamp(math.min(tree:GetNotchCut(), 1) * share + math.min(tree:GetBackCut(), 1) * (1 - share), 0, 1)
end


function FW.FellSideOK(tree, pos)
	if FW.Config.Felling.Simple then return true end

	local to = pos - tree:GetPos()
	to.z = 0
	if to:LengthSqr() < 1 then return true end

	to:Normalize()

	local cfg = FW.Config.Felling
	local dot = to:Dot(FW.FellDirection(tree, pos))

	if FW.FellPhase(tree) == 1 then return dot >= math.cos(math.rad(cfg.NotchArc)) end

	return dot <= math.cos(math.rad(cfg.BackArc))
end


function FW.HandLog(ent)
	if FW.Config.Carry.Bundles and IsValid(ent) and ent:GetClass() == "fw_plank_bundle" then return not ent.FWTaken end

	return IsValid(ent) and ent:GetClass() == "fw_log" and not ent.FWTaken
		and (FW.Config.Carry.Everywhere == true or FW.Config.Carry.ByHand == true or (FW.Config.Carry.PlotByHand and ent:GetNWBool("FW.ByHand", false)))
end


FW.HandLogOver = { fw_planter = true, fw_fallen_tree = true, fw_tree = true, fw_sapling = true, fw_log = true, fw_plank_bundle = true }





function FW.AimedHandLog(ply)
	if not IsValid(ply) or FW.IsCarrying(ply) then return end

	local eye, aim = ply:EyePos(), ply:EyeAngles():Forward()
	local range = FW.Config.Carry.UseRange + 20
	local best, bestOff

	for _, ent in ipairs(ents.FindInSphere(eye + aim * range * 0.5, range * 0.5 + 60)) do
		if FW.HandLog(ent) then


			for step = 1, 6 do
				local near = ent:NearestPoint(eye + aim * (range * step / 6))
				local reach = (near - eye):Dot(aim)

				if reach > 0 and reach < range then
					local off = near:Distance(eye + aim * reach)

					if off < 20 and (not bestOff or off < bestOff) then best, bestOff = ent, off end
				end
			end
		end
	end

	return best
end


function FW.OnCutSpot(ent, pos)
	if not pos then return false end
	if FW.Config.Felling.Simple and FW.Config.Felling.FreeAim then return true end

	local center, axis, half = FW.CutSpot(ent, pos)
	if not center then return true end

	return math.abs((pos - center):Dot(axis)) <= half
end


function FW.SpeciesSkin(id)
	for index, species in ipairs(FW.Config.SpeciesOrder) do
		if species == id then return index - 1 end
	end

	return 0
end

function FW.TreeStage(health, maxHealth)
	local fraction = maxHealth > 0 and health / maxHealth or 1
	if fraction <= FW.Config.Harvest.CriticalBelow then return FW.STAGE_CRITICAL end
	if fraction <= FW.Config.Harvest.DamagedBelow then return FW.STAGE_DAMAGED end

	return FW.STAGE_HEALTHY
end




function FW.MarkerPosition(time, cycleStart)
	local phase = ((time - cycleStart) / FW.Config.Minigame.Period) % 1

	return phase < 0.5 and phase * 2 or 2 - phase * 2
end

function FW.IsInZone(position, center)
	local cfg = FW.Config.Minigame

	return math.abs(position - center) <= cfg.ZoneWidth / 2 + cfg.Tolerance
end








function FW.IsModelUsable(path)
	if not isstring(path) or path == "" then return false end
	if util.IsValidModel(path) then return true end

	return CLIENT and file.Exists(path, "GAME") or false
end

local function resolve(key)
	local cfg = FW.Config
	local custom = cfg.Models[key]

	if custom and FW.IsModelUsable(custom) then
		local def = table.Copy(cfg.ModelSetup[key] or {})
		def.model = custom
		def.custom = true

		return def
	end

	for _, def in ipairs(cfg.Fallbacks[key] or {}) do
		if FW.IsModelUsable(def.model) then return def end
	end

	return { model = cfg.EmergencyModel, emergency = true }
end

function FW.ClearModelCache()
	FW.ModelCache = {}
end

FW.ClearModelCache()


function FW.GetModelDef(key)
	local def = FW.ModelCache[key]

	if not def then
		def = resolve(key)
		FW.ModelCache[key] = def
	end

	return def
end

function FW.GetModel(key)
	return FW.GetModelDef(key).model
end

function FW.Bounds(key)
	local size = FW.Config.Bounds[key] or Vector(40, 40, 40)

	return Vector(-size.x / 2, -size.y / 2, 0), Vector(size.x / 2, size.y / 2, size.z)
end




function FW.Sound(name)
	local list = FW.Config.Sounds[name]
	if not istable(list) or #list == 0 then return end

	return list[math.random(#list)]
end


local lastSound = {}

function FW.SoundFresh(name)
	local list = FW.Config.Sounds[name]
	if not istable(list) or #list < 2 then return FW.Sound(name) end

	local pick = math.random(#list)
	if pick == lastSound[name] then pick = pick % #list + 1 end

	lastSound[name] = pick

	return list[pick]
end






function FW.ChopSound(ent, crisp, species, depth, skip)
	local chopping = FW.Config.Chopping
	local path = FW.SoundFresh(crisp and "Critical" or "Chop")
	if not path or not IsValid(ent) then return end

	local spread = chopping.PitchRandom or 3
	local pitch = math.Clamp(100 + (chopping.SpeciesPitch[species] or 0) + (depth or 0) * chopping.PitchByDepth + math.Rand(-spread, spread), 85, 115)

	if skip and RecipientFilter then
		local filter = RecipientFilter()
		filter:AddPAS(ent:GetPos())
		filter:RemovePlayer(skip)
		ent:EmitSound(path, 80, pitch, 1, CHAN_AUTO, 0, 0, filter)
	else
		ent:EmitSound(path, 80, pitch, 1)
	end
end

function FW.SwingSound(owner, skip)
	local path = FW.SoundFresh("Swing")
	if not path then return end

	if skip and RecipientFilter then
		local filter = RecipientFilter()
		filter:AddPAS(owner:GetPos())
		filter:RemovePlayer(owner)
		owner:EmitSound(path, 65, math.random(96, 104), 0.45, CHAN_AUTO, 0, 0, filter)
	else
		owner:EmitSound(path, 65, math.random(96, 104), 0.45)
	end
end


function FW.LocalChop()
	return FW.Config.Chopping.LocalImpact == true and not game.SinglePlayer()
end

function FW.Emit(ent, name, level, pitch, volume)
	local path = FW.Sound(name)
	if path and IsValid(ent) then ent:EmitSound(path, level or 70, pitch or 100, volume or 1) end
end

function FW.Precache()
	for _, sounds in pairs(FW.Config.Sounds) do
		for _, path in ipairs(sounds) do util.PrecacheSound(path) end
	end

	if CLIENT then return end

	local cfg = FW.Config
	local keys = {}
	for key in pairs(cfg.Models) do keys[key] = true end
	for key in pairs(cfg.Fallbacks) do keys[key] = true end

	for key in pairs(keys) do
		local def = FW.GetModelDef(key)
		util.PrecacheModel(def.model)

		for _, part in ipairs(def.parts or {}) do util.PrecacheModel(part.model) end
	end

	util.PrecacheModel(cfg.ViewModels.View)
	util.PrecacheModel(cfg.ViewModels.World)
end

hook.Add("Initialize", "ForestWorks.Precache", function() FW.Precache() end)



local function nameInJournal()
	local journal = KAVEN and KAVEN.Journal
	if istable(journal) and istable(journal.Origines) and journal.Origines.kvn_bucheron == nil then journal.Origines.kvn_bucheron = "Bûcheron" end
end

hook.Add("PostGamemodeLoaded", "ForestWorks.Kaven", function() nameInJournal() end)
hook.Add("InitPostEntity", "ForestWorks.Kaven", function() nameInJournal() end)


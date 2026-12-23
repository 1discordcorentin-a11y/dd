-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_499b6982144b.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/opti_gms_police_rank/lua/","tbfy_jobranks/sh_jobranks.lua",[=[

local PLAYER = FindMetaTable("Player")

function PLAYER:JBR_AdminAccess()
	return JobRanksConfig.AdminAccessCustomCheck(self)
end

function JBR_EnoughPlayers()
	return #player.GetAll() >= JobRanksConfig.PlayersRequired
end

function PLAYER:GetJobRank()
    return self:GetNWInt("jobrank", 1)
end

function PLAYER:GetJobRankPT()
	if SERVER then
		return JBR_Data[self:SteamID()][self:GetJobRankTableID()]
	else
		return JBR_OwnData[self:GetJobRankTableID()] or 0
	end
end

function PLAYER:GetJobRankTableID()
	return JobRanksConfig.JobsRankTables[self:Team()]
end

function PLAYER:GetJobRankName()
	local Job = self:GetJobRankTableID()
	if !JobRanks[Job] then return "No Rank" end
    return JobRanks[Job].NameRanks[self:GetNWInt("jobrank")] or "No Rank"
end

function PLAYER:GetJobRankPrefix()
    return JobRanks[self:GetJobRankTableID()].Prefix[self:GetNWInt("jobrank")] or ""
end

function PLAYER:GetJobRankIcon()
	local Job = self:GetJobRankTableID()
	local Rank = self:GetNWInt("jobrank")
	if !JobRanks[Job] or !JobRanks[Job].Icons or !JobRanks[Job].Icons[Rank] then return false end
    return JobRanks[Job].Icons[Rank]
end

function PLAYER:TimeUntilPromo()
  local Job = self:GetJobRankTableID()
	local Rank = self:GetNWInt("jobrank", 1)

	if Rank >= JobRanks[Job].MaxJobRank then return "Max Rank" end
	if JobRanks[Job].DisableTimeProgression or JobRanks[Job].RankDisableProgression[Rank] then return "Promotion Required" end

	local TimePlayed = self:GetJobRankPT() or 0
  local TimeLeft = JobRanks[Job].ReqRanks[Rank+1] - TimePlayed

	local formattedTime = "0 Seconds";
  local numMonths = math.floor(TimeLeft / (60 * 60 * 24 * 31));
	local numWeeks = math.floor(TimeLeft / (60 * 60 * 24 * 7));
	local numDays = math.floor(TimeLeft / (60 * 60 * 24));
	local numHours = math.floor(TimeLeft / (60 * 60));
	local numMinutes = math.floor(TimeLeft / 60);
	local numSeconds = math.floor(TimeLeft);

	if (numMonths != 0) then formattedTime = numMonths .. " Month"; if (numMonths > 1) then formattedTime = formattedTime .. "s" end
	elseif (numWeeks != 0) then formattedTime = numWeeks .. " Week"; if (numWeeks > 1) then formattedTime = formattedTime .. "s" end
	elseif (numDays != 0) then formattedTime = numDays .. " Day";  if (numDays > 1) then formattedTime = formattedTime .. "s" end
	elseif (numHours != 0) then formattedTime = numHours .. " Hour";  if (numHours > 1) then formattedTime = formattedTime .. "s" end
	elseif (numMinutes != 0) then formattedTime = numMinutes .. " Minute";  if (numMinutes > 1) then formattedTime = formattedTime .. "s" end
	else formattedTime = numSeconds .. " Second"; if (numSeconds > 1) then formattedTime = formattedTime .. "s" end end

    return formattedTime
end

hook.Add("loadCustomDarkRPItems", "jbr_initshared_postdarkrp", function()
	for k,v in pairs(JobRanksConfig.PromotionChatCommands) do
		if SERVER then
			DarkRP.defineChatCommand(v, JBR_Promote)
		end
		DarkRP.declareChatCommand{
			command = v,
			description = "Promote Player",
			delay = 1,
		}
	end
	for k,v in pairs(JobRanksConfig.DemotionChatCommands) do
		if SERVER then
			DarkRP.defineChatCommand(v, JBR_Demote)
		end
		DarkRP.declareChatCommand{
			command = v,
			description = "Demote Player",
			delay = 1,
		}
	end

	if SAM_LOADED then
		local sam, command = sam, sam.command

		command.set_category("Job Ranks")
		command.new("setjobrank")
		:SetPermission("setjobrank", "admin")

		:AddArg("player", {single_target = true})
		:AddArg("number", {hint = "rank", min = 0, round = true})
		:AddArg("text", {hint = "reason", optional = true})

		:OnExecute(function(ply, targets, rank, reason)
			local target = targets[1]

			local Job = target:GetJobRankTableID()
			local JobRankTBL = JobRanks[Job]
			if !JobRankTBL or !JobRankTBL.ReqRanks[rank] then return end

			target:JBR_SetRank(Job, rank, reason, ply)

			sam.player.send_message(nil, "setjobrank", {
				A = ply, T = targets, V = rank, V_2 = reason
			})
		end)
		:End()

		command.new("promotejobrank")
		:SetPermission("promotejobrank", "admin")

		:AddArg("player", {single_target = true})
		:AddArg("text", {hint = "reason", optional = true})

		:OnExecute(function(ply, targets, reason)
			local target = targets[1]

			local Job = target:GetJobRankTableID()
			local JobRankTBL = JobRanks[Job]
			local newRank = target:GetJobRank() + 1
			if !JobRankTBL or !JobRankTBL.ReqRanks[newRank] then return end
			target:JBR_SetRank(Job, newRank, reason, ply)

			sam.player.send_message(nil, "promotejobrank", {
				A = ply, T = targets, V = rank
			})
		end)
		:End()

		command.new("demotejobrank")
		:SetPermission("demotejobrank", "admin")

		:AddArg("player", {single_target = true})
		:AddArg("text", {hint = "reason", optional = true})

		:OnExecute(function(ply, targets, reason)
			local target = targets[1]

			local Job = target:GetJobRankTableID()
			local JobRankTBL = JobRanks[Job]
			local newRank = target:GetJobRank() - 1
			if !JobRankTBL or !JobRankTBL.ReqRanks[newRank] then return end
			target:JBR_SetRank(Job, newRank, reason, ply)

			sam.player.send_message(nil, "demotejobrank", {
				A = ply, T = targets, V = reason
			})
		end)
		:End()
	end

	PLAYER.SteamName = PLAYER.SteamName or PLAYER.Name
	function PLAYER:Name()
		if not self:IsValid() then DarkRP.error("Attempt to call Name/Nick/GetName on a non-existing player!", SERVER and 1 or 2) end

		local team = self:Team()
		local JobRankTbl = JobRanks[JobRanksConfig.JobsRankTables[team]]
		local Rank = self:GetJobRank()
		local Nick = GAMEMODE.Config.allowrpnames and self:getDarkRPVar("rpname") or self:SteamName()
		if !JobRanksConfig.JobNoPrefix[team] and JobRankTbl and JobRankTbl.Prefix and JobRankTbl.Prefix[Rank] then
			Nick = JobRankTbl.Prefix[Rank] .. (JobRankTbl.PrefixSeparator or ".") .. Nick
		end

		return Nick
	end
	PLAYER.GetName = PLAYER.Name
	PLAYER.Nick = PLAYER.Name
end)

--[[
	Tenue de la BAC (25/09/2026, revu 02/10/2026) : le grade de police est cache tant que le
	policier a pris une tenue BAC a la penderie police (MKPoliceS.Config.ClothesConfig,
	sRankName "BAC"). En civil, il ne doit pas etre reconnu.
	On suit la tenue CHOISIE, pas le modele visible : un skin boutique (F1 / AShop) porte
	par-dessus, ou reapplique a la reanimation, ne fait plus revenir le grade.
	Le grade revient quand il prend une autre tenue a la penderie, change de metier ou
	respawn (la reanimation du medicmod, elle, garde la tenue BAC).
	Cache : au-dessus de la tete, dans le chat (eChat), en vocal, proprietaire des vehicules
	et des portes. Nick() garde le grade pour le TAB et les logs.
]]
function PLAYER:JBR_GradeMasque()
	return self:GetNWBool("JBR_TenueBAC", false)
end

-- Nom RP sans le prefixe de grade (meme source que PLAYER:Name ci-dessus)
function PLAYER:JBR_NomSansGrade()
	return GAMEMODE.Config.allowrpnames and self:getDarkRPVar("rpname") or self:SteamName()
end

-- Nom montre aux autres joueurs : sans le grade en tenue BAC
function PLAYER:JBR_NomAffiche()
	return self:JBR_GradeMasque() and self:JBR_NomSansGrade() or self:Nick()
end

if SERVER then
	function PLAYER:JBR_SetTenueBAC(bBAC)
		self:SetNWBool("JBR_TenueBAC", bBAC == true)
	end

	-- Respawn ou changement de metier : la tenue BAC est perdue, le grade revient
	hook.Add("PlayerSpawn", "JBR_TenueBAC_Reset", function(pPlayer)
		pPlayer:JBR_SetTenueBAC(false)
	end)

	hook.Add("PlayerChangedTeam", "JBR_TenueBAC_Reset", function(pPlayer)
		pPlayer:JBR_SetTenueBAC(false)
	end)
end

function JBR_SetupRestrictedJob(Job, RequiredJobs)
	JobRanksConfig.JobJoinRestrictments[Job] = RequiredJobs
end

function JBR_SetupJobPermissionList(Job, AllowedJobs)
	JobRanksConfig.JobPermissionList[Job] = AllowedJobs
end

function JBR_AddJobToRankTable(Job, ID)
	if Job then
		JobRanksConfig.JobsRankTables[Job] = ID
	else
		print("[JOBRANKS] INVALID JOB: Invalid job in config for rank table id: " .. ID)
	end
end

local LastJob = nil
function JBR_SetupRankTable(Job, MaxRank, BonusSalary, PrefixSeparator, Warrant, Wanted, DisableProgression)
	JobRanks[Job] = {}
	JobRanks[Job].MaxJobRank = MaxRank
	JobRanks[Job].BonusSalary = BonusSalary
	JobRanks[Job].PrefixSeparator = PrefixSeparator
	JobRanks[Job].Warrant = Warrant
	JobRanks[Job].Wanted = Wanted
	JobRanks[Job].DisableProgression = DisableProgression
	JobRanks[Job].RankDisableProgression = {}

	JobRanks[Job].ReqRanks = {}
	JobRanks[Job].NameRanks = {}
	JobRanks[Job].Prefix = {}
	JobRanks[Job].BonusStats = {}
	JobRanks[Job].Permissions = {}
	JobRanks[Job].ExtraLoadoutSingleRank = {}
	JobRanks[Job].Icons = {}
	JobRanks[Job].ExtraLoadout = {}
	JobRanks[Job].Entities = {}
	JobRanks[Job].Shipments = {}
	JobRanks[Job].Model = {}
	JobRanks[Job].CustomSpawnFunc = {}
	JobRanks[Job].ALCS = {}

	LastJob = Job
end

function JBR_SetupRank(RankID, TimeRequired, Name, Prefix, Permissions, ExtraStats, Loadout, Icon, DisableProgression)
	if #JobRanks[LastJob].ReqRanks+1 < RankID then
		print("[JOBRANKS] INVALID RANK: Trying to add rank: " .. RankID .. ", however there is no rank: " .. RankID-1)
		return
	end

	//Since no one reads the actual instructions we will force each rank to be at least 1 higher than the last and the first one to be 0
	if RankID == 1 then
		TimeRequired = 0
	else
		local TempTimeReq = JobRanks[LastJob].ReqRanks[RankID-1]
		if TempTimeReq >= TimeRequired then
			TimeRequired = TempTimeReq + 1
		end
	end

	JobRanks[LastJob].ReqRanks[RankID] = TimeRequired
	JobRanks[LastJob].NameRanks[RankID] = Name
	if Prefix then
		JobRanks[LastJob].Prefix[RankID] = Prefix
	end
	if Permissions then
		JobRanks[LastJob].Permissions[RankID] = Permissions
	end
	if ExtraStats then
		JobRanks[LastJob].BonusStats[RankID] = ExtraStats
	end
	if Loadout then
		JobRanks[LastJob].ExtraLoadoutSingleRank[RankID] = Loadout
	end
	if Icon then
		JobRanks[LastJob].Icons[RankID] = Icon
	end
	if DisableProgression then
		JobRanks[LastJob].RankDisableProgression[RankID] = DisableProgression
	end
end

function JBR_SetupRankModel(RankID, ModelTbl)
	JobRanks[LastJob].Model[RankID] = ModelTbl
end

function JBR_RestrictALCSSkill(Tree, RankID, SkillID, tier, OnlyThisRank)
	JobRanks[LastJob].ALCS[Tree] = JobRanks[LastJob].ALCS[Tree] or {}
	local alcsKey = tier .. "-" .. SkillID
	JobRanks[LastJob].ALCS[Tree][alcsKey] = JobRanks[LastJob].ALCS[Tree][alcsKey] or {}

	if OnlyThisRank then
		JobRanks[LastJob].ALCS[Tree][alcsKey].allowedRanks = JobRanks[LastJob].ALCS[Tree][alcsKey].allowedRanks or {}
		JobRanks[LastJob].ALCS[Tree][alcsKey].allowedRanks[RankID] = true
	else
		JobRanks[LastJob].ALCS[Tree][alcsKey].requiredRank = RankID
	end
end

function JBR_SetupRankSpawnFunc(RankID, Func)
	if RankID == false then
		JobRanks[LastJob].CustomSpawnFunc.AllRanks = true
		JobRanks[LastJob].CustomSpawnFunc.AllFunc = Func
	else
		JobRanks[LastJob].CustomSpawnFunc[RankID] = Func
	end
end

function JBR_AddLoadout(RankID, Weapons)
	for k,v in pairs(Weapons) do
		JobRanks[LastJob].ExtraLoadout[v] = RankID
	end
end

function JBR_AddEntity(RankID, Entities)
	for k,v in pairs(Entities) do
		JobRanks[LastJob].Entities[v] = RankID
	end
end

function JBR_AddShipment(RankID, Shipments)
	for k,v in pairs(Shipments) do
		JobRanks[LastJob].Shipments[v] = RankID
	end
end

function JBR_CopyRankTable(JobToCopy, Job)
	JobRanks[Job] = JobRanks[JobToCopy]
end

function JBR_DisablePrefix(Job)
	JobRanksConfig.JobNoPrefix[Job] = true
end
]=])
A("addons/opti_gms_police_rank/lua/","tbfy_jobranks/sh_jobranks_config.lua",[=[

--[[
Added support for restricting skills purchase for WiltOS ACLS (Advanced lightsaber combat system)

Config changes:
Added JBR_RestrictALCSSkill
Added .EnabledALCSRestriction

Keeping this if anyone upgrades from old versions:

TO "TRANSFER" THE OLD DATA USE:
jobranks_jobs in your ingame console,
It will print all jobnames and IDs, simply use the ID as the jobranks ID Identifier and it will use the old data

For example:
Jobname: Citizen, ID: 1
Jobname: Civil Protection, ID: 2
Jobname: Gangster, ID: 3
Jobname: Mob boss, ID: 4
Jobname: Gun Dealer, ID: 5
Jobname: Medic, ID: 6
Jobname: Civil Protection Chief, ID: 7
Jobname: Mayor, ID: 8
Jobname: Hobo, ID: 9

If you want to use old CP data for the new structure simply put:
Old:
JBR_SetupRankTable(TEAM_POLICE, 8, 15, ".", 5, 5, false)

New:
JBR_SetupRankTable(2, 8, 15, ".", 5, 5, false)

And then you also have to add:
JBR_AddJobToRankTable(TEAM_POLICE, 2)

This way you can make multiply jobs use same jobrank table and progression
]]
JobRanksConfig = JobRanksConfig or {}

//Use MySQL or not, edit database in sv_mysql.lua
JobRanksConfig.MYSQLOO = false

//Enable ACLS restriction
JobRanksConfig.EnabledALCSRestriction = false

//Who can access admin commands etc
JobRanksConfig.AdminAccessCustomCheck = function(Player)
	if Player:IsAdmin() then
		return true
	else
		return false
	end
end
//How often should it update and save?
JobRanksConfig.UpdateTimer = 1
//Players Required to be able to earns playtime through timer
JobRanksConfig.PlayersRequired = 0
//Should it give SALARY*Bonus instead of SALARY+Bonus?
//NOTE: This calculates BaseSalary + (BaseSalary/100*Bonus)
//So if you set BonusSalary to 15 it will be 15% of the original salary
JobRanksConfig.BonusSalaryPercent = false
//Disables progression if player is AFK
JobRanksConfig.DisableAFKProgress = true
//NOTE: These uses DarkRPs chatcommand system, which means it will always use / before the command so by default it would be -> /rpromote NICK REASON
//Chatcommand to promote
JobRanksConfig.PromotionChatCommands = {"rpromote"}
//Chatcommand to demote
JobRanksConfig.DemotionChatCommands = {"rdemote"}
//Should ranks reset when you die?
JobRanksConfig.ResetRanksOnDeath = false
//Used to disable progression for ALL jobrank tables
JobRanksConfig.DisableProgression = false

//HUD Jobranks
JobRanksConfig.HUD = true
//Defined 0-100, 0 is as much left as it can and 100 is as much right as it can
JobRanksConfig.UIW = 50
//Defined 0-100, 0 is as much up as it can and 100 is as much down as it can
JobRanksConfig.UIH = 100
--[[
bar = a bar for progress
time = text for time left
number = numbers only
]]
JobRanksConfig.HUDType = "bar"

--[[
1 = Displays: Job
2 = Displays: Jobrank
3 = Displays: Job (JobRank)
]]
JobRanksConfig.ShowJobType = 2

JobRanksConfig.UIBoxColor = Color(100,100,100,200)
JobRanksConfig.UIOutlineColor = Color(200, 200, 200, 200)
JobRanksConfig.UITextColor = Color(255,255,255,200)
JobRanksConfig.BarBackground = Color(0,0,0,255)
JobRanksConfig.Bar = Color(20,112,249255)

JobRanks = JobRanks or {}
JobRanksConfig.JobJoinRestrictments = JobRanksConfig.JobJoinRestrictments or {}
JobRanksConfig.JobPermissionList = JobRanksConfig.JobPermissionList or {}
JobRanksConfig.JobsRankTables = JobRanksConfig.JobsRankTables or {}
JobRanksConfig.JobNoPrefix = JobRanksConfig.JobNoPrefix or {}

local function JBR_InitRanks()
timer.Simple(3, function()

	--[[
	JBR_DisablePrefix(Job) - Allows you to disable prefix for some specific job(s)
	Job - The job to disable prefix for
	]]
	JBR_DisablePrefix(TEAM_CITIZEN)
	--[[
	JBR_SetupRestrictedJob(Job, RequiredJobs) - Allows you to restrict a specific job, so certain ranks in other jobs/rank tables must be reached before
	Job - The job to be restricted
	RequiredJobs - Table of the ranks you must reach in that specific job {[Job] = RequiredRank, [Job2] = RequiredRank} etc
	]]
	-- Chef de Police : PAS de condition de grade (22/12/2026), etre VIP suffit (bWhitelist, metier "*VIP* Chef de Police")
	-- Chef des pompiers : PAS de condition d'heures (reserve aux VIP et au staff modosnr+, customCheck dans jobs.lua)

	--[[
	JBR_SetupJobPermissionList(Job, AllowedJobs) - Allows you to say which jobs a specific job is allowed to promote/demote
	Job - Job that is allowed to promote/demote
	AllowedJobs - The jobs the job is allowed to promote/demote {[Job] = true, [Job2] = true} etc
	]]
	JBR_SetupJobPermissionList(TEAM_POLICE, {[TEAM_POLICE] = false})

	--[[
	JBR_SetupRankTable(RankTableID, MaxRank, BonusSalary, PrefixSeparator, Warrant, Wanted, DisableProgression)
	JobRankTable ID - Unique identifier, this is what you setup in: JBR_AddJobToRankTable(JOB, JOBRANKTABLE_ID), for example JBR_AddJobToRankTable(TEAM_POLICE, 1) would make TEAM_POLICE use jobranktable 1
	MaxRank - Maximum rank achieveable
	BonusSalary - Bonus salary for each rank, so Amount*Rank, if bonus is set to 15 and you are rank 3 you would recieve 45$ extra
	PrefixSeparator - What should be between Prefix and Name, for example . would be Pvt.ToBadForYou or _ would be Pvt_ToBadForYou
	Warrant - Rank required to warrant, set to nil to disable
	Wanted - Rank required to Wanted, set to nil to disable
	DisableProgression - true or false, true will not allow the player to progress through playtime only through manual promotions
	]]
	JBR_SetupRankTable(1, 10, 15, ".", 2, 2, false)-- THIS MUST ALWAYS BE FIRST OR IT WILL SETUP FOR THE JOBRANK THAT WAS DEFINED BEFORE THIS

	--[[
	JBR_SetupRank(RankID, TimeRequired, Name, Prefix, Permissions, ExtraStats, Loadout, Icon, DisableProgression)
	RankID - RankID should start from 1
	TimeRequired - First rank MUST always have 0, other ranks must be a higher value than the previous one. It counts the difference between OLD and NEW rank
	Name - Rank name
	Prefix - Prefix before players name

	Permissions
	----------------------------------------------------
	Promote = true/false -> Can this rank promote?
	MaxPromotion = Number -> Max rank this rank can promote to
	Demote = true/false -> Can this rank demote?
	MaxDemotion = Number -> Max rank this rank can demote to

	Leaving MaxPromotion empty will allow to set to highest rank
	Leaving MaxDemotion empty will allow to set to lowest rank

	NOTE: Only add ranks that you want to grant permissions to, if the rank isn't in this config it can't promote or demote
	----------------------------------------------------

	ExtraStats - Extra stats (speaks for itself), set to nil for no bonusstats
	Loadout - Extraloadout for this SPECIFIC rank - set to {} for no extra loadout
	Icon - Icon path for this ranks icon
	DisableTimeProgression - Disables timeprogression ONLY for this specific rank
	]]
	//THE ICONS ARE JUST TEMPLATES, download icons online and insert their path here (Also upload it on workshop or to your FastDL and add it to force download)
	JBR_SetupRank(1, 0, "Gardien de la Paix Stagiaire", "GDP-STG", {Promote = false, Demote = false}, {Health = 1, Armor = 1}, {}, nil, false)
	JBR_SetupRank(2, 3600, "Gardien de la Paix", "GDP", {Promote = false, Demote = false}, {Health = 1, Armor = 1}, {}, nil, false)
	JBR_SetupRank(3, 14400, "Sous-Brigadier de Police", "S-Brigadier", {Promote = false, Demote = false}, {Health = 1, Armor = 1}, {}, nil, false)
	JBR_SetupRank(4, 32400, "Brigadier", "Brigadier", {Promote = false, Demote = false}, {Health = 1, Armor = 1}, {}, nil, false)
	JBR_SetupRank(5, 64800, "Brigadier Chef", "Brigadier Chef", {Promote = false, Demote = false}, {Health = 1, Armor = 1}, {}, nil, false)
	JBR_SetupRank(6, 115200, "Brigadier Major", "Brigadier Major", {Promote = false, Demote = false}, {Health = 1, Armor = 1}, {}, nil, false)
	JBR_SetupRank(7, 216000, "Lieutenant Stagiaire", "LTN-STG", {Promote = false, Demote = false}, {Health = 1, Armor = 1}, {}, nil, false)
	JBR_SetupRank(8, 360000, "Lieutenant", "LTN", {Promote = false, Demote = false}, {Health = 1, Armor = 1}, {}, nil, false)
	JBR_SetupRank(9, 504000, "Capitaine", "CPT", {Promote = false, Demote = false}, {Health = 1, Armor = 1}, {}, nil, false)
	JBR_SetupRank(10, 648000, "Commandant", "CMD", {Promote = false, Demote = false}, {Health = 1, Armor = 1}, {}, nil, false)
	--[[
	Skill tree - Which skill tree
	RankID - Rank to setup for
	SkillID - The skills to restrict (NOTE THIS IS THE ID, so it should be a number)
	Tier - Tier restriction
	OnlyThisRank - Should it be restricted to this rank only or can any rank which is higher than this rank also get it?
	]]
	--JBR_RestrictALCSSkill("Ravager", 3, 1, 2, true) -- Rank 3 can ONLY buy the skill 1 from tier 2 for skilltree Ravager
	--JBR_RestrictALCSSkill("Ravager", 2, 3, 1, false) -- Rank 2 and above can buy the skill 3 from tier 1 for the skilletree ravager

	--[[
	RankID - Rank to setup for, set to false if for all ranks
	Function - Custom lua function

	NOTE: ONLY SETUP CUSTOM LUA FUNCTION IF YOU KNOW WHAT YOU ARE DOING
	]]
	--JBR_SetupRankSpawnFunc(false, function(Player) print(Player, "all ranks") end) -- This custom lua function will run for ALL ranks upon SPAWN
	--JBR_SetupRankSpawnFunc(1, function(Player) print(Player, "rank 1") end) -- This custom lua function will run for ONLY RANK 1 upon SPAWN

	--[[
	JBR_SetupRankModel(RankID, ModelTbl)
	RankID - Rank to setup for
	ModelTbl - Model information, {{Model = "MODELPATH", Bodygroups = {{BodygroupID, Amount}}, Skin = SKINID}}
	]]
	--JBR_SetupRankModel(1, {{Model = "models/player/police.mdl", Bodygroups = {{0,0},{2,1}}, Skin = 1}})--Sets model, two custom bodygroups and skin to 1
	--Skipped rank 2, it will now set default model on rank 2
	--JBR_SetupRankModel(3, {{Model = "models/player/police.mdl", Bodygroups = {{0,0},{2,1}}, Skin = 1},{Model = "models/player/police_fem.mdl", Bodygroups = nil, Skin = 3}}) -- EXAMPLE OF MULTIPLY MODELS FOR ONE RANK
	--JBR_SetupRankModel(4, {{Model = "models/player/police_fem.mdl", Bodygroups = nil, Skin = 3}})--Sets model, no bodygroups, sets skin to 3
	--JBR_SetupRankModel(5, {{Model = nil, Bodygroups = nil, Skin = 2}})--Sets default model, no bodygroups, sets skin to 2

	JBR_SetupRankTable(2, 6, 15, ".", 1, 1, false) -- THIS MUST ALWAYS BE FIRST OR IT WILL SETUP FOR THE JOBRANK THAT WAS DEFINED BEFORE THIS
	JBR_SetupRank(1, 0, "Commissaire de Police", "Commissaire", {Promote = false, Demote = false}, {Health = 1, Armor = 1}, {}, nil, false)
	JBR_SetupRank(2, 10800, "Commissaire Principal", "Commissaire Prin", {Promote = false, Demote = false}, {Health = 1, Armor = 1}, {}, nil, false)
	JBR_SetupRank(3, 32400, "Commissaire Divisionnaire", "Commissaire Divi", {Promote = false, Demote = false}, {Health = 1, Armor = 1}, {}, nil, false)
	JBR_SetupRank(4, 64800, "Controleur Général", "Controleur Gén", {Promote = false, Demote = false}, {Health = 1, Armor = 1}, {}, nil, false)
	JBR_SetupRank(5, 115200, "Inspecteur Général", "Inspecteur Gén", {Promote = false, Demote = false}, {Health = 1, Armor = 1}, {}, nil, false)
	JBR_SetupRank(6, 216000, "Directeur des Services Actifs", "Directeur", {Promote = false, Demote = false}, {Health = 1, Armor = 1}, {}, nil, false)

	-- Sapeurs-pompiers (addon sunseteasy_pompier) : grades reels des sapeurs-pompiers francais.
	-- Montee au temps de jeu dans le metier (AFK exclu) ; +15$ de salaire par grade, comme la police.
	-- Pas de mandat ni d'avis de recherche (nil).
	JBR_SetupRankTable(3, 10, 15, ".", nil, nil, false) -- THIS MUST ALWAYS BE FIRST OR IT WILL SETUP FOR THE JOBRANK THAT WAS DEFINED BEFORE THIS
	JBR_SetupRank(1, 0, "Sapeur de 2e classe", "SAP2", {Promote = false, Demote = false}, {Health = 1, Armor = 1}, {}, nil, false)
	JBR_SetupRank(2, 3600, "Sapeur de 1re classe", "SAP1", {Promote = false, Demote = false}, {Health = 1, Armor = 1}, {}, nil, false)
	JBR_SetupRank(3, 10800, "Caporal", "CPL", {Promote = false, Demote = false}, {Health = 1, Armor = 1}, {}, nil, false)
	JBR_SetupRank(4, 25200, "Caporal-chef", "CCH", {Promote = false, Demote = false}, {Health = 1, Armor = 1}, {}, nil, false)
	JBR_SetupRank(5, 50400, "Sergent", "SGT", {Promote = false, Demote = false}, {Health = 1, Armor = 1}, {}, nil, false)
	JBR_SetupRank(6, 90000, "Sergent-chef", "SCH", {Promote = false, Demote = false}, {Health = 1, Armor = 1}, {}, nil, false)
	JBR_SetupRank(7, 162000, "Adjudant", "ADJ", {Promote = false, Demote = false}, {Health = 1, Armor = 1}, {}, nil, false)
	JBR_SetupRank(8, 270000, "Adjudant-chef", "ADC", {Promote = false, Demote = false}, {Health = 1, Armor = 1}, {}, nil, false)
	JBR_SetupRank(9, 414000, "Lieutenant des pompiers", "LTN", {Promote = false, Demote = false}, {Health = 1, Armor = 1}, {}, nil, false)
	JBR_SetupRank(10, 576000, "Capitaine des pompiers", "CNE", {Promote = false, Demote = false}, {Health = 1, Armor = 1}, {}, nil, false)

	-- Chef des pompiers : officiers superieurs, meme rythme que le Chef de Police (0 / 3 / 9 / 18 / 32 / 60 h).
	-- « Commandant des pompiers » : la police a deja un « Commandant » (ShowJobType = 2 affiche le grade seul).
	JBR_SetupRankTable(4, 6, 15, ".", nil, nil, false) -- THIS MUST ALWAYS BE FIRST OR IT WILL SETUP FOR THE JOBRANK THAT WAS DEFINED BEFORE THIS
	JBR_SetupRank(1, 0, "Commandant des pompiers", "CDT", {Promote = false, Demote = false}, {Health = 1, Armor = 1}, {}, nil, false)
	JBR_SetupRank(2, 10800, "Lieutenant-colonel", "LCL", {Promote = false, Demote = false}, {Health = 1, Armor = 1}, {}, nil, false)
	JBR_SetupRank(3, 32400, "Colonel", "COL", {Promote = false, Demote = false}, {Health = 1, Armor = 1}, {}, nil, false)
	JBR_SetupRank(4, 64800, "Colonel hors classe", "COL-HC", {Promote = false, Demote = false}, {Health = 1, Armor = 1}, {}, nil, false)
	JBR_SetupRank(5, 115200, "Contrôleur général", "CG", {Promote = false, Demote = false}, {Health = 1, Armor = 1}, {}, nil, false)
	JBR_SetupRank(6, 216000, "Directeur départemental", "DDSIS", {Promote = false, Demote = false}, {Health = 1, Armor = 1}, {}, nil, false)

	--[[
	NOTE: THIS FUNCTION HAS TO BE CALLED AT THE END OF THE CONFIG

	JBR_CopyRankTable(JobToCopy, Job)
	JobToCopy - This is the jobs ranktable it will copy and use
	Job - The job that should use the ranktable

	Example: JBR_CopyRankTable(2, 1)
	This would give 1 the same ranks as 2
	However this only COPY the table, the progression is still unique for each table
	]]
	//PRETTY MUCH USELESS NOW
	//Just an example, copies 1 ranktable and sets 2 ranktable to this.
	//JBR_CopyRankTable(1, 2)

	--JBR_AddJobToRankTable(JOB, RankTableID), for example JBR_AddJobToRankTable(TEAM_POLICE, 1) would make TEAM_POLICE use jobranktable 1
	JBR_AddJobToRankTable(TEAM_POLICE, 1)
	JBR_AddJobToRankTable(TEAM_CHIEF, 2)
	JBR_AddJobToRankTable(TEAM_POMPIER, 3)
	if TEAM_CHEFPOMPIER then JBR_AddJobToRankTable(TEAM_CHEFPOMPIER, 4) end
end)
end

hook.Add("DarkRPFinishedLoading", "JBR_InitRanks", function()
    if DCONFIG then
		hook.Add("DConfigDataLoaded", "JBR_InitRanks", JBR_InitRanks)
	elseif ezJobs then
        hook.Add("ezJobsLoaded", "JBR_InitRanks", JBR_InitRanks)
    else
        hook.Add("loadCustomDarkRPItems", "JBR_InitRanks", JBR_InitRanks)
    end
end)
]=])
A("addons/opti_gms_printers/lua/","elegant_printers/cl_main.lua",[=[
net.Receive("elegant_printers_event_announce", function()
    local mult = net.ReadFloat()
    local duration = net.ReadFloat()

    mult = (mult - 1) * 100
    mult = (mult > 0 and "+" or "") .. mult .. "%"

    chat.AddText(elegant_printers.config.CommunityColor, "[" .. elegant_printers.config.CommunityName .. "] ", color_white, "Money printers will now generate " .. mult .. " money for the next " .. string.NiceTime(duration) .. "!")
end)

elegant_printers.Print("Loaded client")
]=])
A("addons/opti_gms_printers/lua/","elegant_printers/sh_addtof4.lua",[=[
local function loadPrinters()

    for k, v in next, DarkRPEntities do
        if v.ent:match("^sent_elegant_printer") then
            DarkRP.removeEntity(k)
        end
    end
    
    DarkRP.createCategory({
        name = elegant_printers.config.CommunityName,
        categorises = "entities",
        color = elegant_printers.config.CommunityColor,
        startExpanded = true
    })
    
    local config = elegant_printers.config
    
    for tier, data in SortedPairs(config.Tiers) do
        local itemData = {
            ent = "sent_elegant_printer",
            model = "models/freeman/compact_printer.mdl",
            tier = tier, -- Tier name is case insensitive
        }
        local tierConfig = table.Merge(table.Copy(config), data)
        table.Inherit(itemData, tierConfig)
        if not itemData.max then itemData.max = config.MaxPrinters end
        if not itemData.category then itemData.category = config.CommunityName end
        if not itemData.level then itemData.level = tierConfig.VrondrakisLevelSystem_MinLevel end
        DarkRP.createEntity(itemData.PrintName, itemData)
    end
    
    -- Upgrades
    for class, data in next, elegant_printers.Upgrades do
        if not data.Disabled then
            local itemData = {
                ent = class
            }
            table.Inherit(itemData, data)
            if not itemData.max then itemData.max = math.huge end
            if not itemData.category then itemData.category = config.CommunityName end
            DarkRP.createEntity(itemData.PrintName, itemData)
        end
    end    

end

hook.Add("OnGamemodeLoaded", "PRINTER:OnGamemodeLoaded", loadPrinters)
hook.Add("Initialize", "PRINTER:Initialize", loadPrinters)]=])
A("addons/opti_gms_printers/lua/","elegant_printers/sh_config.lua",[=[
elegant_printers.config = {
--[[
    These are the default values that will be used for each printer.
]]

--[[
    DarkRP custom entity values

    You can also use the other values! https://wiki.darkrp.com/index.php/DarkRP:CustomEntityFields
    as well as whatever custom fields your addons make use of.
]]
--  example:
--  customCheck = function(ply) end,
--  This will get run just like if you added the "spawn" field in DarkRP.createEntity!

    PrintName = "Sunset Money Printer",
--  The name of the money printer that will be displayed in messages and the F4 menu

    price = 1000,
--  The price of a default printer.

    max = 1,
--  By default, you can have any number of printers you want at once. (math.huge = BASICALLY INFINITE)
--  If you set this to a number, you will be limited in the amount of printers you can simultaneously own!

    GlobalMax = 1,
--  Maximum amounts of printers you can have at once, regardless of their tier.

    SeizeReward = 250,
--  The amount of money a cop will receive upon seizing a printer. (When attacked with a Stun Stick)

--[[
    The printer entity's values
]]
    PrintAmount = 100,
--  The amount of money printed per "ink usage".

    PrintTime = 5,
--  The amount of time in seconds it takes to print money. ((60 * 3) seconds = 3 minutes)

    HeatupTime = 10,
--  The amount of time in seconds it takes the printer to heat up.
--  Everytime the printer heats up, it will take one damage to durability. Once it reaches 0, it will explode!
--  You can prevent this using High Quality Cooling.

    MaxMoney = 100000,
--  The maximum amount of money the money printer can store until it stops printing.
--  TIP: You can pass math.huge as a value to make it infinite.

    InkSystem = false,
--  If set to false, the printers will work without ink.

    CoolingSystem = false,
--  If set to false, the simple cooling system will be disabled.

    MaxInk = 10,
--  The default amount of times a printer can print money before you have to refill it.

    InkRefill = 5,
--  The amount of ink that will be refilled on usage of an ink cartridge.
--  TIP: This value is also used to determine how many slots will be added on usage of an ink cartridge slot upgrade!

    UpgradedMaxInk = 20,
--  The maximum amount of ink a printer can store, with all slot upgrades.

    LogoURL = "https://i.imgur.com/Jzl8N0V.png",
--  An URL linking to the image that will get displayed on your printer's interface.
--  Must be a direct link to the image, ending with .jpg or .png

    GradientDirection = "right",
--  The direction of the background gradient used on the printer.
--  Possible values: "up", "down", "left", "right", "none"

    Gradient1 = Color(252, 164, 0),
--  Start color of the gradient (Pick RGB values using https://www.w3schools.com/colors/colors_picker.asp)
--  If GradientDirection is set to "none", this will be the background of the printer's interface.

    Gradient2 = Color(217, 154, 37),
--  End color of the gradient
--  Unused if GradientDirection is set to "none".

    PrinterColor = Color(28, 31, 33),
--  The printer's model's color on spawn.

    InvertColors = true,
--  For the printer's interface, do you want to switch white text for black text?
--  Could improve readability depending on the gradient colors you chose.

    MaxRenderDistance = 256 ^ 2,
--  How far you have to be for the printer screen to stop rendering. Hammer units. Lowering this helps with performance.
--  Do not forget the "^ 2" after the number, it is required for this config option to work properly.

    AllowedVIPs = {
       --  "vip",
    },
--  If this table exists and is not empty, players that do not have one of the specified usergroups will not be able to buy a printer.

--[[
    If ItemStore is installed...

    https://www.gmodstore.com/scripts/view/15/itemstore-inventory-for-darkrp
]]
    ItemStore = false,
--  If set to true, this will let you pick up the printers and its upgrades with it.

--[[
    If Vrondrakis's Level System is installed...

    https://github.com/vrondakis/Leveling-System
]]
    VrondakisLevelSystem = false,
--  If set to true, printers will give XP on money retrieval.
    VrondakisLevelSystem_Multiplier = 0.25,
--  The XP being given is the amount of money being retrieved multiplied by the above number.
    VrondakisLevelSystem_MinLevel = 0,
--  The minimum level required to spawn a printer.

--[[
    Using the same variable names as the ones above with different values, you can create customized printer tiers.
    The values you pick for them will override the ones of the default printer, set above this comment.
    You can add any number of tiers you want.
    Tier names will show up in some places, make sure to capitalize them properly!

    Keep in mind, ALL of the values above have an effect! Don't be afraid to try and mix every config option with another!
]]
    Tiers = {
        Printer = {
            PrintName = "Sunset Printer",
            price = 5000,
            cmd = "buyprinter_printer",

            PrintAmount = 100,
            InkSystem = false,
            CoolingSystem = false,
            InvertColors = true,
            Gradient1 = Color(252, 164, 0),
            Gradient2 = Color(217, 154, 37),
            PrintTime = 5,
        },
        PrinterVIP = {
            PrintName = "Sunset Printer Vip",
            price = 5000,
            cmd = "buyprinter_printerv2",
            customCheck = function(ply) 
                -- VIP (addon sunseteasy_vip) ou superadmin ; le staff sans VIP n'y a plus droit (15/12/2026)
                return CLIENT or ply:IsSuperAdmin() or (SunsetVIP and SunsetVIP.Est(ply)) or false
            end,
            CustomCheckFailMsg = "Vous navez pas le bon grade pour acheté cette entité",
            PrintAmount = 100,
            InkSystem = false,
            CoolingSystem = false,
            InvertColors = true,
            Gradient1 = Color(217, 29, 22),
            Gradient2 = Color(196, 7, 0),
            PrintTime = 5,
        },
    },

--[[
    These tables allow you to customize each upgrade's price and model.
    You shouldn't have to modify the latter at any point, but it's up to you if you want to.
]]
    InkCartridge = {
        PrintName = "Money Printer Ink Cartridge",
        price = 500,
        model = "models/freeman/compact_printer_ink.mdl",
        cmd = "buyprinterink",

        Disabled = true, -- If set to true, the item won't show up in the F4 menu.
    },
    InkSlot = {
        PrintName = "Money Printer Ink Cartridge Slot",
        price = 2500,
        model = "models/Items/car_battery01.mdl",
        cmd = "buyprinterslot",

        Disabled = true, -- If set to true, the item won't show up in the F4 menu.
    },
    RepairPart = {
        PrintName = "Reparation du Printer",
        price = 50,
        model = "models/props_lab/reciever01d.mdl",
        cmd = "buyprinterrepair",

        Disabled = true, -- If set to true, the item won't show up in the F4 menu.
    },
    HQCooling = {
        PrintName = "Money Printer High Quality Cooling",
        price = 5000,
        model = "models/props_phx/gears/spur12.mdl",
        cmd = "buyprintercooling",

        Disabled = true, -- If set to true, the item won't show up in the F4 menu.
    },

--[[
    Printing bonus event, triggered with the `elegant_printers_triggerevent` command.
    You can let superadmins run that command whenever they want, or make it part of a package of your favorite donation system!
]]
    EventDuration = 60 * 20,
--  Duration in seconds ((60 * 60 * 3) seconds = 3 hours)

    EventPrintMultiplier = 1.1,
--  1.5 equals to +50% print bonus!

--[[
    Usergroup overrides and bonuses
]]
    PrintMultiplierVIPs = { -- You can make it so certain usergroups benefit from a permanent print percentage bonus, the same way as the event print multiplier.
        vip = 1,
    },
    UpgradedMaxInkVIPs = { -- Same goes with maximum ink cartridge slot upgrade limits!
        superadmin = 1000,
        modotestvip = 30,
        modovip = 30,
        admin = 30,
        admintest = 30,
        modo = 30,
        vip = 30,
    },
    GlobalMaxVIPs = {
        vipor = 2,
        vipdiamond = 2,
        viplegendary = 2,
        superadmin = 2,
    },

--[[
    Miscellaneous values, used for printing in the chat as well as the console, and the F4 menu category.
]]
    CommunityName = "Sunset EasyRP Printers",
    CommunityColor = Color(41, 132, 244),
}

--[[
    Past this point, I strongly advise you not to modify or remove anything else in the addon; unless you know what you are doing.
    I have made it so the addition of the printers and their upgrades to the F4 menu are completely automated, entirely through
    the use of the above config table. If you ended up breaking this file, just start over and try again!

    Make sure to restart everytime you make a change to be sure everything has been applied properly.
    ALSO, DON'T FORGET ANY COMMAS.

    If you have encountered any bug, and are absolutely certain that it is not your fault, please create a support ticket.
]]
]=])
A("addons/opti_gms_printers/lua/","elegant_printers/sh_main.lua",[=[
function elegant_printers.Print(...)
    MsgC(elegant_printers.config.CommunityColor, "[elegant_printers] ")print(...)
end
]=])
A("addons/opti_gms_printers/lua/","elegant_printers/sh_upgrades.lua",[=[
elegant_printers.Upgrades = {
    sent_elegant_printer_ink = {
        Callback = function(self, ent)
            if self:GetInk() < self:GetMaxInk() then
                self:SetInk(self:GetInk() + self.InkRefill)
                return true
            end
        end
    },
    sent_elegant_printer_slot = {
        Callback = function(self, ent)
            local ply = self:Getowning_ent()
            local max = (IsValid(ply) and self.UpgradedMaxInkVIPs[ply:GetUserGroup()] or self.UpgradedMaxInk)
            if self:GetMaxInk() < max then
                self:SetMaxInk(self:GetMaxInk() + self.InkRefill)
                return true
            end
        end
    },
    sent_elegant_printer_repair = {
        Callback = function(self, ent)
            if self:GetDurability() < 100 then
                self:SetDurability(100)
                self:RemoveAllDecals() -- Clean bullet holes kek
                return true
            end
        end
    },
    sent_elegant_printer_cooling = {
        Callback = function(self, ent)
            if not self:GetHQCooling() then
                if self.Sound then
                    self.Sound:Stop()
                    self.Sound = nil
                end
                self:SetHQCooling(true)
                return true
            end
        end
    },
}
table.Inherit(elegant_printers.Upgrades.sent_elegant_printer_ink, elegant_printers.config.InkCartridge)
table.Inherit(elegant_printers.Upgrades.sent_elegant_printer_slot, elegant_printers.config.InkSlot)
table.Inherit(elegant_printers.Upgrades.sent_elegant_printer_repair, elegant_printers.config.RepairPart)
table.Inherit(elegant_printers.Upgrades.sent_elegant_printer_cooling, elegant_printers.config.HQCooling)

for class, data in next, elegant_printers.Upgrades do
    local ENT = {}
    ENT.ClassName = class
    ENT.Type = "anim"
    ENT.Base = "base_gmodentity"
    ENT.PrintName = data.PrintName
    ENT.Author = "Tenrys"
    ENT.Contact = "tenrys.iaido@gmail.com"
    ENT.DisableDuplicator = true
    ENT.RenderGroup = RENDERGROUP_TRANSLUCENT
    ENT.Spawnable = true
    ENT.Category = "Elegant Printers"

    function ENT:Initialize()
        if not elegant_printers then error("Elegant Printers aren't loaded? Aborting.") self:Remove() end

        if SERVER then
            self:SetModel(data.model)
            self:PhysicsInit(SOLID_VPHYSICS)
            self:SetMoveType(MOVETYPE_VPHYSICS)
            self:SetSolid(SOLID_VPHYSICS)
            self:SetUseType(SIMPLE_USE)
        end

        local gpo = self:GetPhysicsObject()
        if IsValid(gpo) then
            if SERVER then
                gpo:Wake()
            end
            gpo:SetMass(50)
            gpo:SetMaterial("computer")
        end
    end

    scripted_ents.Register(ENT, class)

    if data.ItemStore and itemstore then
        itemstore.config.CustomItems[class] = {
            data.PrintName, "", true
        }
    end
end
]=])
A("addons/opti_gms_printers/lua/","itemstore/items/sent_elegant_printer.lua",[=[
ITEM.Name = itemstore.Translate("moneyprinter_name")
ITEM.Description = itemstore.Translate("moneyprinter_desc")
ITEM.Model = "models/freeman/compact_printer.mdl"
ITEM.Base = "base_darkrp"
ITEM.Stackable = false

function ITEM:SaveData(ent)
	self:SetData("Price", ent.price)
	self:SetData("Owner", ent:Getowning_ent())

    self:SetData("Tier", ent:GetTier())
    self:SetData("Money", ent:GetMoney())
    self:SetData("Ink", ent:GetInk())
    self:SetData("MaxInk", ent:GetMaxInk())
    self:SetData("Durability", ent:GetDurability())
end

function ITEM:LoadData(ent)
	ent:Setowning_ent(self:GetData("Owner"))

    ent:SetTier(self:GetData("Tier"))
    timer.Simple(0, function()
        ent:SetMoney(self:GetData("Money"))
        ent:SetInk(self:GetData("Ink"))
        ent:SetMaxInk(self:GetData("MaxInk"))
        ent:SetDurability(self:GetData("Durability"))
    end)
end

function ITEM:GetName()
    local name = self.Name

    return self:GetData("Tier") .. " " .. name
end

function ITEM:CanPickup(ply, ent)
    if ent:GetExploding() then return false end

    return ent.ItemStore
end
]=])
A("addons/opti_gms_radio/lua/","realistic_radio/client/cl_fonts.lua",[=[
/*
    Addon id: 2bab5356-b4ae-4c4d-acb8-e199f204bd54
    Version: v1.3.8 (stable)
*/

surface.CreateFont("rdo_font_1", {
  font = "Callibri", 
  size = 87, 
  weight = 1000,
  antialias = true,
  extended = true, 
})

surface.CreateFont("rdo_font_2", {
  font = "Callibri", 
  size = 60, 
  weight = 1000,
  antialias = true,
  extended = true, 
})

surface.CreateFont("rdo_font_3", {
  font = "Callibri", 
  size = 50, 
  weight = 500,
  antialias = true,
  extended = true, 
})

surface.CreateFont("rdo_font_4", {
  font = "Callibri", 
  size = 40, 
  weight = 1000,
  antialias = true,
  extended = true, 
})
                                                                                                                                                                                                                                                                                                                                                                                                                                                       /* 76561197987428962 */

surface.CreateFont("rdo_font_5", {
  font = "Callibri", 
  size = 45, 
  weight = 1000,
  antialias = true,
  extended = true, 
})

surface.CreateFont("rdo_font_6", {
  font = "Callibri", 
  size = 48, 
  weight = 500,
  antialias = true,
  extended = true, 
})
                                                                                                                                                                                                                                                                                                                                                                                                                                                       /* 76561197987428962 */

surface.CreateFont("rdo_font_7", {
  font = "Callibri", 
  size = 40, 
  weight = 0,
  antialias = true,
  extended = true, 
})

surface.CreateFont("rdo_font_8", {
  font = "Arial Black", 
  size = 20*(ScrH()/1080), 
  weight = 1000,
  antialias = true,
  extended = true,
})

surface.CreateFont("rdo_font_9", {
  font = "Arial Black", 
  size = 17*(ScrH()/1080), 
  weight = 0,
  antialias = true,
  extended = true,
})

surface.CreateFont("rdo_font_10", {
  font = "LEMON MILK", 
  size = 20*(ScrH()/1080), 
  weight = 1000,
  antialias = true,
  extended = true, 
})

surface.CreateFont("rdo_font_11", {
  font = "LEMON MILK", 
  size = 30*(ScrH()/1080), 
  weight = 1000,
  antialias = true,
  extended = true, 
})

surface.CreateFont("rdo_font_12", {
  font = "LEMON MILK", 
  size = 20*(ScrH()/1080), 
  weight = 0,
  antialias = true,
  extended = true, 
})
                                                                                                                                                                                                                                                                                                                                                                                                                                                       /* 76561197987428987 */

surface.CreateFont("rdo_font_13", {
  font = "Callibri", 
  size = 75, 
  weight = 1000,
  antialias = true,
  extended = true, 
})

                                                                                                                                                                                                                                                                                                                                                                                                                                                       /* 2160fe924f4748913cf5317785d7cd5562f6c181b614e41857fcbf9c8c03fdde */
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962
]=])
A("addons/opti_gms_radio/lua/","realistic_radio/client/cl_main.lua",[=[
/*
    Addon id: 2bab5356-b4ae-4c4d-acb8-e199f204bd54
    Version: v1.3.8 (stable)
*/

function Realistic_Radio.GetFrequency(ply)
    return (math.Round(ply:GetNWFloat("rdo_frequency"), 1) or 0.0)
end 

local function CheckBaseFrequency()
    local Result = false 
    for k,v in pairs(Realistic_Radio.BaseFrequencies) do
        if not Realistic_Radio.SecureFrequencyChange then
            if v.Team[team.GetName(LocalPlayer():Team())] then 
                Result = true 
            end
        end
    end 
    return Result
end 

local function SaveSettings()
    if not file.Exists("realistic_radio", "DATA") then 
        file.CreateDir("realistic_radio")
    end 
    local TableToWrite = {
        ["HUDTurnOff"] = Realistic_Radio.MainTable["HUDTurnOff"], 
        ["KeyMuteMicro"] = Realistic_Radio.MainTable["KeyMuteMicro"],
        ["KeyMuteSound"] = Realistic_Radio.MainTable["KeyMuteSound"], 
    }
    file.Write("realistic_radio/settings.txt", util.TableToJSON(TableToWrite, true))
end 

local function LoadSettings()
    local RDOFile = file.Read("realistic_radio/settings.txt", "DATA") or ""
    local RDOTab = util.JSONToTable(RDOFile) or {}

    if isbool(RDOTab["HUDTurnOff"]) then
        Realistic_Radio.MainTable["HUDTurnOff"] = RDOTab["HUDTurnOff"]
    end 
    if isnumber(tonumber(RDOTab["KeyMuteMicro"])) then
        Realistic_Radio.MainTable["KeyMuteMicro"] = tonumber(RDOTab["KeyMuteMicro"])
    end 
    if isnumber(tonumber(RDOTab["KeyMuteSound"])) then
        Realistic_Radio.MainTable["KeyMuteSound"] = tonumber(RDOTab["KeyMuteSound"])
    end 
end

-- Main Table for all information of the Radio
Realistic_Radio.MainTable = Realistic_Radio.MainTable or {
    ["Statut"] = true, 
    ["Mute"] = true,
    ["StopSound"] = false,
    ["CanTalk"] = true, 
    ["Freq"] = 0, 
    ["Selected"] = 0,
    ["RDOSecureFreq"] = 0, 
    ["RDOButtonSelect"] = 1,
    ["KeyMuteSound"] = Realistic_Radio.KeyNoSound, 
    ["KeyMuteMicro"] = Realistic_Radio.KeyMute, 
    ["HUDTurnOff"] = false, 
    ["ScrollRadio"] = 0, 
}

local RDOFrequencies = {
    [0] = (Realistic_Radio.MainTable["Freq"] or 0), [1] = 0, [2] = (Realistic_Radio.MainTable["Dispatch"] or 0), 
}

-- Table for the Password
local TableText = string.ToTable("----")

-- All things that the radio will do with different key
local RDOButtonFunction = {
	[0] = {
		[KEY_RIGHT] = function()
            Realistic_Radio.MainTable["RDOButtonSelect"] = Realistic_Radio.MainTable["RDOButtonSelect"] < 3 and (Realistic_Radio.MainTable["RDOButtonSelect"] + 1) or 1
		end, 
		[KEY_LEFT] = function()
            Realistic_Radio.MainTable["RDOButtonSelect"] = Realistic_Radio.MainTable["RDOButtonSelect"] > 1 and (Realistic_Radio.MainTable["RDOButtonSelect"] - 1) or 3
		end,
		[KEY_ENTER] = function()
            if Realistic_Radio.MainTable["RDOButtonSelect"] == 1 then 
               if CheckBaseFrequency() then Realistic_Radio.Notify(Realistic_Radio.GetSentence("cantcreatesecure1"), 10) return end 
                Realistic_Radio.MainTable["Selected"] = Realistic_Radio.MainTable["RDOButtonSelect"]
                Realistic_Radio.MainTable["RDOButtonSelect"] = 1 
            elseif Realistic_Radio.MainTable["RDOButtonSelect"] == 2 then 
                net.Start("RDO:SecureFrequencies")
                    net.WriteUInt(3, 5)
                net.SendToServer()
                Realistic_Radio.MainTable["Selected"] = Realistic_Radio.MainTable["RDOButtonSelect"]
                Realistic_Radio.MainTable["RDOButtonSelect"] = 1 
            elseif Realistic_Radio.MainTable["RDOButtonSelect"] == 3 then 
                net.Start("RDO:SetFrequencies")
                    net.WriteUInt(2, 5)
                    net.WriteString("Statut")
                net.SendToServer()
            end 
		end,
	},
    [1] = {
        [KEY_DOWN] = function()
            Realistic_Radio.MainTable["RDOButtonSelect"] = Realistic_Radio.MainTable["RDOButtonSelect"] == 1 and 2 or 1
        end,
        [KEY_UP] = function()
            Realistic_Radio.MainTable["RDOButtonSelect"] = Realistic_Radio.MainTable["RDOButtonSelect"] == 1 and 2 or 1
        end,
        [KEY_RIGHT] = function()
            if Realistic_Radio.MainTable["RDOButtonSelect"] == 2 then Realistic_Radio.MainTable["RDOButtonSelect"] = 3 end  
        end,
        [KEY_LEFT] = function()
            if Realistic_Radio.MainTable["RDOButtonSelect"] == 3 then Realistic_Radio.MainTable["RDOButtonSelect"] = 2 end  
        end,
        [KEY_ENTER] = function()
            if Realistic_Radio.MainTable["RDOButtonSelect"] == 3 then 
                if RDOFrequencies[1] != 0 then 
                    if TableText[1] != "-" && TableText[2] != "-" && TableText[3] != "-" && TableText[4] != "-" then 
                        net.Start("RDO:SecureFrequencies")
                            net.WriteUInt(1, 5)
                            net.WriteUInt(RDOFrequencies[1], 32)
                            net.WriteString(TableText[1]..TableText[2]..TableText[3]..TableText[4])
                        net.SendToServer()
                    else 
                        Realistic_Radio.Notify(Realistic_Radio.GetSentence("passwordproblem"), 10)
                    end 
                else 
                    Realistic_Radio.Notify(Realistic_Radio.GetSentence("frequencyno0"), 10)
                end 
            end 
        end,
        [KEY_BACKSPACE] = function()
            if Realistic_Radio.MainTable["RDOButtonSelect"] != 2 then 
                RDOFrequencies[1] = 0 
                TableText = string.ToTable("----")
                Realistic_Radio.MainTable["Selected"] = 0 
            end 
        end,
    },
    [2] = {
        [KEY_BACKSPACE] = function()
            Realistic_Radio.MainTable["Selected"] = 0 
            Realistic_Radio.MainTable["RDOButtonSelect"] = 2
        end,
        [KEY_ENTER] = function()
            if CheckBaseFrequency() then 
                if istable(RDOSecureTable) then 
                    net.Start("RDO:SetFrequencies")
                        net.WriteUInt(1, 5)
                        net.WriteUInt((RDOSecureTable[Realistic_Radio.MainTable["RDOButtonSelect"] + Realistic_Radio.MainTable["ScrollRadio"]]["Frequency"] or 0), 32)
                        net.WriteUInt((RDOSecureTable[Realistic_Radio.MainTable["RDOButtonSelect"] + Realistic_Radio.MainTable["ScrollRadio"]]["Dispatch"] or 0), 32)
                    net.SendToServer()
                    Realistic_Radio.Notify(Realistic_Radio.GetSentence("joinedfrequency").." "..(RDOSecureTable[Realistic_Radio.MainTable["RDOButtonSelect"] + Realistic_Radio.MainTable["ScrollRadio"]]["Frequency"] or 0).."."..(RDOSecureTable[Realistic_Radio.MainTable["RDOButtonSelect"]]["Dispatch"] or 0).." mhz", 10)
                end 
            else 
                if istable(RDOSecureTable) && #RDOSecureTable > 0 && IsValid(RDOSecureTable[Realistic_Radio.MainTable["RDOButtonSelect"]]["Owner"]) then 
                    if LocalPlayer() != RDOSecureTable[Realistic_Radio.MainTable["RDOButtonSelect"]]["Owner"] then 
                        Realistic_Radio.MainTable["Selected"] = 3
                    else 
                        Realistic_Radio.Notify(Realistic_Radio.GetSentence("cantjoinyoursecure"), 10)
                    end 
                end 
            end 
        end, 
        [KEY_DOWN] = function()
            if Realistic_Radio.MainTable["RDOButtonSelect"] == 1 && (Realistic_Radio.MainTable["RDOButtonSelect"] + 1) <= #RDOSecureTable then 
                Realistic_Radio.MainTable["RDOButtonSelect"] = Realistic_Radio.MainTable["RDOButtonSelect"] + 1 
            elseif Realistic_Radio.MainTable["ScrollRadio"] < #RDOSecureTable - 2 then 
                Realistic_Radio.MainTable["ScrollRadio"] =  Realistic_Radio.MainTable["ScrollRadio"] + 1 
            end 
        end,
        [KEY_UP] = function()
            if Realistic_Radio.MainTable["RDOButtonSelect"] == 2 then 
                Realistic_Radio.MainTable["RDOButtonSelect"] = (Realistic_Radio.MainTable["RDOButtonSelect"]) - 1
            elseif Realistic_Radio.MainTable["ScrollRadio"] > 0 then 
                Realistic_Radio.MainTable["ScrollRadio"] =  Realistic_Radio.MainTable["ScrollRadio"] - 1  
            end 
        end  
    },
}

-- Get the Global Table with all Informations ( Frequency, Mute, Sound, Statut )
net.Receive("RDO:SetFrequencies", function()
	local Table = net.ReadTable()
    for k,v in pairs(Table) do
        Realistic_Radio.MainTable[k] = v 
    end 
    RDOFrequencies[0] = Table["Freq"]
    RDOFrequencies[2] = Table["Dispatch"]
end )

function Realistic_Radio.BaseFunction()
    -- BackGround Screen
    surface.SetDrawColor( Realistic_Radio.Colors["whiteg"] )
    surface.SetMaterial( Realistic_Radio.Colors[Realistic_Radio.RadioTheme]["background"] )
    surface.DrawTexturedRect( 0, 0, 500, 250 )

    if Realistic_Radio.MainTable["Statut"] then 
        if isfunction(Realistic_Radio.Application[Realistic_Radio.MainTable["Selected"]]) then 
            Realistic_Radio.Application[tonumber(Realistic_Radio.MainTable["Selected"])]() 
        end
    else 
        draw.DrawText(Realistic_Radio.GetSentence("radiooff"), "rdo_font_13", 249, 25, Realistic_Radio.Colors["whiteg"], TEXT_ALIGN_CENTER)
        draw.DrawText("[ "..Realistic_Radio.GetSentence("rightclick").." ]\n⦿ "..Realistic_Radio.GetSentence("turnon"), "rdo_font_7", 249, 110, Realistic_Radio.Colors["whiteg"], TEXT_ALIGN_CENTER)
    end 
end 

local function MainMenu()
	-- Frequencies BackGround
	surface.SetDrawColor( Realistic_Radio.Colors["whiteg"] )
	surface.SetMaterial( Realistic_Radio.Colors["frequencies"] )
	surface.DrawTexturedRect( 0, -2, 500, 212 )

	-- Create Freq Boutton 
	surface.SetDrawColor( Realistic_Radio.Colors["whiteg"] )
	surface.SetMaterial( Realistic_Radio.MainTable["RDOButtonSelect"] == 1 and Realistic_Radio.Colors[Realistic_Radio.RadioTheme]["plusover"] or Realistic_Radio.Colors[Realistic_Radio.RadioTheme]["plus"] )
	surface.DrawTexturedRect( 20, 149, 110, 60 )

	-- Join Freq Button 
	surface.SetDrawColor( Realistic_Radio.Colors["whiteg"] )
	surface.SetMaterial( Realistic_Radio.MainTable["RDOButtonSelect"] == 2 and Realistic_Radio.Colors[Realistic_Radio.RadioTheme]["searchover"] or Realistic_Radio.Colors[Realistic_Radio.RadioTheme]["search"] )
	surface.DrawTexturedRect( 140, 149, 110, 60 )

	-- Turn On/Off Button 
	surface.SetDrawColor( Realistic_Radio.Colors["whiteg"] )
	surface.SetMaterial( Realistic_Radio.MainTable["RDOButtonSelect"] == 3 and Realistic_Radio.Colors[Realistic_Radio.RadioTheme]["quitover"] or Realistic_Radio.Colors[Realistic_Radio.RadioTheme]["quit"])
	surface.DrawTexturedRect( 368, 149, 110, 60 )
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 9b1dba5d2af878c0a425d5787b438bc6cf0035bd943494d598a613b0578f2ad6

    RDOFrequencies = RDOFrequencies or {}
	draw.DrawText(math.ceil(RDOFrequencies[0] or 0).."."..math.ceil(RDOFrequencies[2] or 0), "rdo_font_1", 249, 16, Realistic_Radio.Colors["whiteg"], TEXT_ALIGN_CENTER)
end 

local function CreateChanel()
    if not isstring(RDOArrow) then RDOArrow = "➜" end 

    -- Play the Arrow Animation 
	RDOSpamArrow = RDOSpamArrow or CurTime()
	if RDOSpamArrow < CurTime() then 
		if RDOArrow == "➜" then RDOArrow = "" else RDOArrow = "➜" end 
		RDOSpamArrow = CurTime() + 0.5
    end 
    
	-- Chanel BackGround
	surface.SetDrawColor( Realistic_Radio.Colors["whiteg"] )
	surface.SetMaterial( Realistic_Radio.Colors["chanelbackground"] )
	surface.DrawTexturedRect( -2, -5, 500, 236 )

	draw.DrawText(Realistic_Radio.GetSentence("createfreq"), "rdo_font_4", 250, 20, Realistic_Radio.Colors["whiteg"], TEXT_ALIGN_CENTER)
	draw.DrawText(math.ceil(RDOFrequencies[Realistic_Radio.MainTable["Selected"]])..".0", "rdo_font_2", 250, 80, Realistic_Radio.Colors["whiteg"], TEXT_ALIGN_CENTER)
    draw.DrawText(TableText[1].." "..TableText[2].." "..TableText[3].." "..TableText[4], "rdo_font_5", 210, 155, Realistic_Radio.Colors["whiteg"], TEXT_ALIGN_CENTER)

    if Realistic_Radio.MainTable["RDOButtonSelect"] == 1 then 
	    draw.DrawText(RDOArrow, "rdo_font_2", 80, 80, Realistic_Radio.Colors["whiteg"], TEXT_ALIGN_CENTER)
    elseif Realistic_Radio.MainTable["RDOButtonSelect"] == 2 then 
	    draw.DrawText(RDOArrow, "rdo_font_3", 110, 155, Realistic_Radio.Colors["whiteg"], TEXT_ALIGN_CENTER)
    end 

	-- Join Freq Button 
	surface.SetDrawColor( Realistic_Radio.Colors["whiteg"] )
	surface.SetMaterial( Realistic_Radio.MainTable["RDOButtonSelect"] == 3 and Realistic_Radio.Colors[Realistic_Radio.RadioTheme]["plusover"] or Realistic_Radio.Colors[Realistic_Radio.RadioTheme]["plus"] )
	surface.DrawTexturedRect( 378, 155, 100, 55 )
end

local function PlaySoundRadio()
    if Realistic_Radio.DisableSound then return end

    RDOSound = CreateSound(LocalPlayer(), "rdo_sound/rdo_sound_radio01.wav" )
    RDOSound:Play()
    RDOSound:ChangeVolume(1, 1)
end 

local function JoinSecureFrequency()
    if not istable(RDOSecureTable[Realistic_Radio.MainTable["RDOButtonSelect"]]) or not IsValid(RDOSecureTable[Realistic_Radio.MainTable["RDOButtonSelect"]]["Owner"]) then 
        Realistic_Radio.MainTable["Selected"] = 0 
        Realistic_Radio.MainTable["RDOButtonSelect"] = 1
    end
    if not isstring(RDOArrow) then RDOArrow = "➜" end 

    -- Play the Arrow Animation 
	RDOSpamArrow = RDOSpamArrow or CurTime()
	if RDOSpamArrow < CurTime() then 
		if RDOArrow == "➜" then RDOArrow = "" else RDOArrow = "➜" end 
		RDOSpamArrow = CurTime() + 0.5
    end 

	-- Chanel BackGround
	surface.SetDrawColor( Realistic_Radio.Colors["whiteg"] )
	surface.SetMaterial( Realistic_Radio.Colors["generaltext"] )
	surface.DrawTexturedRect( -2, -5, 500, 236 )
 
    surface.SetDrawColor( Realistic_Radio.Colors["whiteg"] )
    surface.SetMaterial( Realistic_Radio.Colors["listplayer"] )
    surface.DrawTexturedRect( 20, 90, 460, 55 )

    draw.DrawText(Realistic_Radio.GetSentence("joinfreq"), "rdo_font_4", 250, 20, Realistic_Radio.Colors["whiteg"], TEXT_ALIGN_CENTER)
    draw.DrawText("⦿ "..Realistic_Radio.GetSentence("insertpassword"), "rdo_font_7", 245, 155, Realistic_Radio.Colors["whiteg"], TEXT_ALIGN_CENTER)

    draw.DrawText(RDOArrow, "rdo_font_4", 140, 90, Realistic_Radio.Colors["whiteg"], TEXT_ALIGN_CENTER)
    draw.DrawText(TableText[1].." "..TableText[2].." "..TableText[3].." "..TableText[4], "rdo_font_6", 250, 90, Realistic_Radio.Colors["whiteg"], TEXT_ALIGN_CENTER)
end 

local function GetBaseFrequency()
    local TblResult = {}
    for k,v in pairs(Realistic_Radio.BaseFrequencies) do 
        if Realistic_Radio.BaseFrequencies[k]["Team"][team.GetName(LocalPlayer():Team())] then 
            TblResult[#TblResult + 1] = v 
        end 
    end 
    return TblResult
end 

local function RDOReadSecureFreqList()
    local list = {}
    local count = net.ReadUInt(16)
    for i = 1, count do
        list[i] = {
            ["Owner"] = net.ReadEntity(),
            ["Freq"] = net.ReadUInt(32),
            ["Password"] = net.ReadString(),
        }
    end
    return list
end

net.Receive("RDO:SecureFrequencies", function()
    local RDOUint = net.ReadUInt(5)
    if RDOUint == 1 then 
        -- Get all Secure Frequencies created by all players 
        if CheckBaseFrequency() then 
            RDOSecureTable = GetBaseFrequency()
        else
            RDOSecureTable = RDOReadSecureFreqList()
        end
    elseif RDOUint == 2 then 
        -- Get all Secure Frequencies and reset the password when the player joined a secure frequency
        RDOSecureTable = RDOReadSecureFreqList()
        TableText = string.ToTable("----")
        Realistic_Radio.MainTable["Selected"] = 0 
        Realistic_Radio.MainTable["RDOButtonSelect"] = 1 
        RDOFrequencies[1] = 0 
    elseif RDOUint == 3 then 
        -- Reset the password when it was wrong
        TableText = string.ToTable("----")
    elseif RDOUint == 4 then 
        -- Play the sound if you can't hear players in the frequency 
        PlaySoundRadio()
        Realistic_Radio.MainTable["CanTalk"] = false 
        timer.Create("rdo_sound", SoundDuration( "rdo_sound_radio01.wav" ), 0, function()
            PlaySoundRadio()
        end ) 
    elseif RDOUint == 5 then 
        Realistic_Radio.MainTable["CanTalk"] = true 
        Realistic_Radio.MainTable["Selected"] = 0 
        RDOSecureTable = {}
        timer.Remove("rdo_sound") 
        if RDOSound then RDOSound:Stop() end 
    end 
end )

local function ListSecureFrequency()
	surface.SetDrawColor( Realistic_Radio.Colors["whiteg"] )
	surface.SetMaterial( Realistic_Radio.Colors["generaltext"] )
	surface.DrawTexturedRect( -2, -5, 500, 236 )

    draw.DrawText(Realistic_Radio.GetSentence("joinfreq"), "rdo_font_4", 250, 20, Realistic_Radio.Colors["whiteg"], TEXT_ALIGN_CENTER)

    if istable(RDOSecureTable) && #RDOSecureTable > 0 then 

        for i=1, #RDOSecureTable do 
            i = i - Realistic_Radio.MainTable["ScrollRadio"]
            if i <= 2 && i > 0 then 
                surface.SetDrawColor( Realistic_Radio.Colors["whiteg"] )
                surface.SetMaterial( Realistic_Radio.Colors["listplayer"] )
                surface.DrawTexturedRect( 20, 80 * ( i *0.9 ) + 10, 460, 55 )

                if IsValid(RDOSecureTable[i + Realistic_Radio.MainTable["ScrollRadio"]]["Owner"]) && RDOSecureTable[i + Realistic_Radio.MainTable["ScrollRadio"]]["Owner"] == LocalPlayer() then 
                    draw.DrawText("⦿ "..Realistic_Radio.GetSentence("yourfreq").." ( *"..(RDOSecureTable[i + Realistic_Radio.MainTable["ScrollRadio"]]["Password"] or "xxxx").."  )", "rdo_font_7", 40, 80 * ( i *0.9 ) + 15, Realistic_Radio.Colors["whiteg"], TEXT_ALIGN_LEFT)  
                else 
                    draw.DrawText("⦿ "..Realistic_Radio.GetSentence("freq").." : "..(RDOSecureTable[i + Realistic_Radio.MainTable["ScrollRadio"]]["Freq"] or RDOSecureTable[i + Realistic_Radio.MainTable["ScrollRadio"]]["Frequency"]).."."..(RDOSecureTable[i + Realistic_Radio.MainTable["ScrollRadio"]]["Dispatch"] or 0), "rdo_font_7", 40, 80 * ( i *0.9 ) + 15, Realistic_Radio.Colors["whiteg"], TEXT_ALIGN_LEFT)  
                end 
            end  
        end 
        if #RDOSecureTable >= 1 then  
            surface.SetDrawColor( Realistic_Radio.Colors["whiteg"] )
            surface.SetMaterial( Realistic_Radio.Colors["arrow"] )
            surface.DrawTexturedRect( 422, 80 * ( Realistic_Radio.MainTable["RDOButtonSelect"] *0.9 ) + 13, 48, 48 )
        end 
    else 
        draw.DrawText(Realistic_Radio.GetSentence("nothingfreq"), "rdo_font_7", 250, 110, Realistic_Radio.Colors["whiteg"], TEXT_ALIGN_CENTER)
    end 
end 

-- Play a Sound when you start talking with the radio 
hook.Add("PlayerStartVoice", "RDO:PlayerStartVoice", function(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    
    if not ply:HasWeapon("weapon_rdo_radio") then return end 
    if not Realistic_Radio.MainTable["CanTalk"] or not Realistic_Radio.MainTable["Statut"] then return end 
    if not istable(RDOPlayersSound) then RDOPlayersSound = {} end 
    if not istable(RDOPlayersSound[Realistic_Radio.MainTable["Freq"]]) then RDOPlayersSound[Realistic_Radio.MainTable["Freq"]] = {} end 
    if tonumber(Realistic_Radio.MainTable["Freq"]) == 0 then return end 

    if not Realistic_Radio.MainTable["Mute"] then 
        if not Realistic_Radio.MainTable["StopSound"] or ( ply == LocalPlayer() && Realistic_Radio.GetFrequency(ply) == Realistic_Radio.GetFrequency(LocalPlayer())) then     
            if not Realistic_Radio.DisableSound then
                RDOSoundOn = CreateSound(LocalPlayer(), "rdo_sound/mic_click_self_on.wav" )
                RDOSoundOn:Play()
                RDOSoundOn:ChangeVolume(1, 0.05)
            end
        end 
    end 
    if not table.HasValue(RDOPlayersSound[Realistic_Radio.MainTable["Freq"]], ply) then 
        if ply == LocalPlayer() && not Realistic_Radio.MainTable["Mute"] && Realistic_Radio.GetFrequency(ply) == Realistic_Radio.GetFrequency(LocalPlayer()) then 
            RDOPlayersSound[Realistic_Radio.MainTable["Freq"]][#RDOPlayersSound[Realistic_Radio.MainTable["Freq"]] + 1] = ply
        elseif ply != LocalPlayer() && Realistic_Radio.GetFrequency(ply) == Realistic_Radio.GetFrequency(LocalPlayer()) then
            RDOPlayersSound[Realistic_Radio.MainTable["Freq"]][#RDOPlayersSound[Realistic_Radio.MainTable["Freq"]] + 1] = ply
        end 
    end 
end )

-- Play a Sound when you stop talking with the radio 
hook.Add("PlayerEndVoice", "RDOPlayerEndVoice", function(ply) 
    if not IsValid(ply) or not ply:IsPlayer() then return end
    if not ply:HasWeapon("weapon_rdo_radio") then return end

    if not Realistic_Radio.MainTable["CanTalk"] or not Realistic_Radio.MainTable["Statut"] then return end 
    if not istable(RDOPlayersSound) then RDOPlayersSound = {} end 
    if not istable(RDOPlayersSound[Realistic_Radio.MainTable["Freq"]]) then RDOPlayersSound[Realistic_Radio.MainTable["Freq"]] = {} end 
    if tonumber(Realistic_Radio.MainTable["Freq"]) == 0 then return end 

    if table.HasValue(RDOPlayersSound[Realistic_Radio.MainTable["Freq"]], ply) then 
        table.RemoveByValue(RDOPlayersSound[Realistic_Radio.MainTable["Freq"]], ply)
        ply.LerpTalk = 0
    end 
    if not Realistic_Radio.MainTable["Mute"] then 
        if not Realistic_Radio.MainTable["StopSound"] or ply == LocalPlayer() && Realistic_Radio.GetFrequency(ply) == Realistic_Radio.GetFrequency(LocalPlayer()) then 
            if not Realistic_Radio.DisableSound then
                RDOSoundOff = CreateSound(LocalPlayer(), "rdo_sound/mic_click_self_off.wav" )
                RDOSoundOff:Play()
                RDOSoundOff:ChangeVolume(1, 0.1)
            end
        end 
    end 
end )

-- Remove the scroll when you manipulate the radio
hook.Add("PlayerBindPress", "RDO:PlayerBindPress2", function(pPlayer, sBind, bPressed)
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    if not ply:HasWeapon("weapon_rdo_radio") then return end

    local weapon = ply:GetActiveWeapon()

    if IsValid(weapon) && weapon:IsWeapon() && weapon:GetClass() == "weapon_rdo_radio" && weapon:GetNWBool("rdo_manipulate") then  
        if sBind == "invnext" or sBind == "invprev" then  
            return true 
        end 
    end 
end )

-- Set frequency when you scroll with your mouse
hook.Add("InputMouseApply", "RDO:InputMouseApply", function(cmd)
    -- SUNSET PERF 21/12/2026 : ce hook ne sert qu'a la molette, teste en premier
    local iMolette = cmd:GetMouseWheel()
    if iMolette ~= -1 and iMolette ~= 1 then return end
    if not Realistic_Radio.MainTable["Statut"] then return end
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    if not ply:HasWeapon("weapon_rdo_radio") then return end

    local weapon = ply:GetActiveWeapon()
    if not IsValid(weapon) or not weapon:IsWeapon() then return end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ea998fefbf5183c9ae03abfcc383263c114dc4d5767de10cd52a11c455643a58

    if weapon:GetNWBool("rdo_manipulate") then 
        local mouseWheel = cmd:GetMouseWheel()
        if mouseWheel == -1 or mouseWheel == 1 then

            local wheel = mouseWheel/7

            RDOFrequencies = RDOFrequencies or {}
            Realistic_Radio.MainTable["Selected"] = Realistic_Radio.MainTable["Selected"] or 0
            RDOFrequencies[Realistic_Radio.MainTable["Selected"]] = RDOFrequencies[Realistic_Radio.MainTable["Selected"]] or 0

            if not CheckBaseFrequency() then 
                local RDOFreq = RDOFrequencies[Realistic_Radio.MainTable["Selected"]] + wheel
                if RDOFreq >= 0 && RDOFreq <= Realistic_Radio.MaxFrequencies then
                    RDOFrequencies[Realistic_Radio.MainTable["Selected"]] = RDOFreq
                end 
            else 
                if RDOFrequencies[2] + wheel >= 0 && RDOFrequencies[2] + wheel <= 9 then 
                    RDOFrequencies[2] = RDOFrequencies[2] + wheel
                end 
            end 
            weapon:SendWeaponAnim(ACT_VM_DRAW_DEPLOYED)
            -- Timer for send only one time the information 
            if Realistic_Radio.MainTable["Selected"] == 0 then 
                timer.Create("rdo_radio_freqencies", 0.5, 1, function()
                    if timer.Exists("rdo_sound") then timer.Remove("rdo_sound") end 
                    if RDOSound then RDOSound:Stop() end  
                    Realistic_Radio.MainTable["CanTalk"] = true 
                    net.Start("RDO:SetFrequencies")
                        net.WriteUInt(1, 5)
                        net.WriteUInt(math.ceil(RDOFrequencies[Realistic_Radio.MainTable["Selected"]]), 32)
                        net.WriteUInt(math.ceil(RDOFrequencies[2] or 0), 32)
                    net.SendToServer()
                end )
            end 
        end 
	end 
end)

-- This hook permit to use the menu && enter number with keys
hook.Add( "PlayerButtonDown", "RDO:PlayerButtonDown", function( ply, b )
    if not Realistic_Radio.MainTable["Statut"] then return end
    if not IsValid(LocalPlayer()) then return end
    if not LocalPlayer():HasWeapon("weapon_rdo_radio") then return end
    if not isnumber(RDOId) then RDOId = 0 end

    -- Change Settings Mute / StopSound / Turn On or Off the radio 
    if b == tonumber(Realistic_Radio.MainTable["KeyMuteMicro"]) or b == tonumber(Realistic_Radio.MainTable["KeyMuteSound"]) then

        RDOAntiSpam = RDOAntiSpam or CurTime()
        if RDOAntiSpam > CurTime() then return end 
        RDOAntiSpam = CurTime() + 0.001
        
        surface.PlaySound( "UI/buttonclick.wav" )
        net.Start("RDO:SetFrequencies")
            net.WriteUInt(2, 5)
            net.WriteString(b == tonumber(Realistic_Radio.MainTable["KeyMuteMicro"]) and "Mute" or b == tonumber(Realistic_Radio.MainTable["KeyMuteSound"]) and "StopSound")
        net.SendToServer()
    end 

    local weapon = LocalPlayer():GetActiveWeapon()
    if not IsValid(weapon) or not weapon:IsWeapon() then return end

    if weapon:GetNWBool("rdo_manipulate") then 
        RDOAntiSpam = RDOAntiSpam or CurTime()
        if RDOAntiSpam > CurTime() then return end 
        RDOAntiSpam = CurTime() + 0.001
        
        if istable(RDOButtonFunction[Realistic_Radio.MainTable["Selected"]]) && isfunction(RDOButtonFunction[Realistic_Radio.MainTable["Selected"]][b]) then 
            RDOButtonFunction[Realistic_Radio.MainTable["Selected"]][b]() 
        end 
        -- Write a Number / Remove a number of the password 
        if Realistic_Radio.MainTable["Selected"] == 1 or Realistic_Radio.MainTable["Selected"] == 3 then 
            if Realistic_Radio.MainTable["RDOButtonSelect"] == 2 or Realistic_Radio.MainTable["Selected"] == 3 then 
                if isnumber(Realistic_Radio.NumberKey[b]) then 
                    -- Replace the First Character by the number 
                    for i=1, #TableText do 
                        if TableText[i] == "-" then 
                            TableText[i] = Realistic_Radio.NumberKey[b]
                            break 
                        end 
                    end 
                    -- Join the secure chanel when you have write the 4 numbers
                    if Realistic_Radio.MainTable["Selected"] == 3 && TableText[1] != "-" && TableText[2] != "-" && TableText[3] != "-" && TableText[4] != "-" then 
                        if istable(RDOSecureTable) && IsValid(RDOSecureTable[Realistic_Radio.MainTable["RDOButtonSelect"] + Realistic_Radio.MainTable["ScrollRadio"]]["Owner"]) then
                            net.Start("RDO:SecureFrequencies")
                                net.WriteUInt(2, 5)
                                net.WriteEntity(RDOSecureTable[Realistic_Radio.MainTable["RDOButtonSelect"] + Realistic_Radio.MainTable["ScrollRadio"]]["Owner"])
                                net.WriteString(TableText[1]..TableText[2]..TableText[3]..TableText[4])
                            net.SendToServer()
                        end 
                    end 

                elseif b == KEY_BACKSPACE then 
                    -- Remove one Numbers of the Password
                    RDOId = 0 
                    for i=0, 4 do 
                        if TableText[4-i] != "-" then 
                            TableText[4-i] = "-"
                            RDOId = RDOId + 1 
                            if RDOId == 4 then 
                                timer.Simple(0, function()
                                    RDOId = 0 
                                end) 
                            end 
                            break 
                        end 
                    end 
                    if RDOId == 0 then 
                        if Realistic_Radio.MainTable["Selected"] == 3 then 
                            Realistic_Radio.MainTable["Selected"] = 2
                        else 
                            RDOFrequencies[1] = 0 
                            Realistic_Radio.MainTable["Selected"] = 0
                            Realistic_Radio.MainTable["RDOButtonSelect"] = 1 
                        end 
                    end 
                end
            end 
        end 

        -- Write a number for choose the frequency 
        if Realistic_Radio.MainTable["Selected"] == 1 then 
            if Realistic_Radio.MainTable["RDOButtonSelect"] != 1 then return end 
        end 

        if isnumber(Realistic_Radio.NumberKey[b]) then 
            weapon:SendWeaponAnim(ACT_VM_DRAW_DEPLOYED)
            RDOTimeRemove = RDOTimeRemove or CurTime()
            if not CheckBaseFrequency() then if RDOTimeRemove < CurTime() then RDOFrequencies[Realistic_Radio.MainTable["Selected"]] = "" end end 
            RDOTimeRemove = CurTime() + 1
            if Realistic_Radio.MainTable["Selected"] == 0 then 
                timer.Create("rdo_changefrequency", 0.1, 0, function()
                    if RDOTimeRemove < CurTime() then   
                        if timer.Exists("rdo_sound") then timer.Remove("rdo_sound") end 
                        if timer.Exists("rdo_changefrequency") then timer.Remove("rdo_changefrequency") end 
                        if RDOSound then RDOSound:Stop() end 
                        Realistic_Radio.MainTable["CanTalk"] = true

                        local dispatch = tonumber(RDOFrequencies[2]) or 0
                        if not isnumber(dispatch) then dispatch = 0 end

                        net.Start("RDO:SetFrequencies")
                            net.WriteUInt(1, 5)
                            net.WriteUInt(RDOFrequencies[Realistic_Radio.MainTable["Selected"]], 32)
                            net.WriteUInt(dispatch, 32)
                        net.SendToServer() 
                    end 
                end ) 
            end 
            if RDOFrequencies[Realistic_Radio.MainTable["Selected"]] == 0 or RDOFrequencies[Realistic_Radio.MainTable["Selected"]] == 1 then RDOFrequencies[Realistic_Radio.MainTable["Selected"]] = "" end 
            
            if not CheckBaseFrequency() then 
                if  Realistic_Radio.MainTable["Selected"] != 0 && Realistic_Radio.MainTable["Selected"] != 1 then return end 
                if isnumber(tonumber(RDOFrequencies[Realistic_Radio.MainTable["Selected"]]..Realistic_Radio.NumberKey[b])) && tonumber(RDOFrequencies[Realistic_Radio.MainTable["Selected"]]..Realistic_Radio.NumberKey[b]) <= Realistic_Radio.MaxFrequencies && tostring(RDOFrequencies[Realistic_Radio.MainTable["Selected"]]..Realistic_Radio.NumberKey[b]) != "00" then 
                    RDOFrequencies[Realistic_Radio.MainTable["Selected"]] = RDOFrequencies[Realistic_Radio.MainTable["Selected"]]..Realistic_Radio.NumberKey[b]
                end 
            else 
                RDOFrequencies[2] = Realistic_Radio.NumberKey[b]
            end 
        end 
    end 
end)

-- ---------------------------------------------------------------------------
-- HUD de la radio (refait le 24/09/2026 dans la charte du serveur, comme les HUD
-- des pompiers et du PPA) : une seule ligne en haut a gauche (sans fond depuis
-- le 13/12/2026) : canal + frequence, icone micro + touche, icone son + touche
-- (barrees quand coupes). Les joueurs qui parlent s'affichent a droite, sur la
-- meme ligne (plus de liste qui descend sur les autres HUD).
-- Position : Realistic_Radio.PosXY (fractions de l'ecran, 0 / 0 = en haut a gauche).
-- ---------------------------------------------------------------------------
local RDO_K = {
    Fond = Color(13, 16, 36, 225),
    Trait = Color(255, 255, 255, 22),
    Texte = Color(238, 240, 255),
    Gris = Color(154, 160, 195),
    Ambre = Color(255, 177, 85),
    Rose = Color(255, 77, 109),
    Vert = Color(46, 230, 168),
}

local tRDOPolices = {}
local function RDOPolice(sGraisse, iTaille)
    local sCle = sGraisse .. iTaille
    if tRDOPolices[sCle] then return tRDOPolices[sCle] end
    local sNom
    if Sunset and Sunset.CreateFont then sNom = Sunset:CreateFont(sGraisse, iTaille) end
    if not sNom then
        sNom = "RDO_HUD_" .. sCle
        surface.CreateFont(sNom, { font = "Montserrat " .. sGraisse, size = math.Round(iTaille / 1920 * ScrW()), weight = 600, extended = true })
    end
    tRDOPolices[sCle] = sNom
    return sNom
end
hook.Add("OnScreenSizeChanged", "RDO:Polices", function() tRDOPolices = {} end)

local function RX(v) return math.Round(v / 1920 * ScrW()) end

-- Trait epais (sommets dans le sens horaire pour DrawPoly)
local tRDOTrait = { {}, {}, {}, {} }
local function RDOTrait(x1, y1, x2, y2, e, c)
    local dx, dy = x2 - x1, y2 - y1
    local l = math.sqrt(dx * dx + dy * dy)
    if l <= 0 then return end
    local nx, ny = dy / l * e / 2, -dx / l * e / 2
    tRDOTrait[1].x, tRDOTrait[1].y = x1 + nx, y1 + ny
    tRDOTrait[2].x, tRDOTrait[2].y = x2 + nx, y2 + ny
    tRDOTrait[3].x, tRDOTrait[3].y = x2 - nx, y2 - ny
    tRDOTrait[4].x, tRDOTrait[4].y = x1 - nx, y1 - ny
    draw.NoTexture()
    surface.SetDrawColor(c)
    surface.DrawPoly(tRDOTrait)
end

-- Arc epais de a0 a a1 (degres, 0 = droite, sens horaire a l'ecran)
local tRDOArc = { {}, {}, {}, {} }
-- SUNSET PERF 22/12/2026 : cosinus et sinus gardes par arc (2 arcs differents en tout), recalcules
-- a chaque image avant (46 segments)
local tRDOAngles = {}
local function RDOAngles(a0, a1)
    local n = math.max(3, math.ceil(math.abs(a1 - a0) / 12))
    local t = { a1 = a1, n = n }
    for i = 0, n do
        local b = math.rad(a0 + (a1 - a0) * i / n)
        t[i * 2 + 1], t[i * 2 + 2] = math.cos(b), math.sin(b)
    end
    tRDOAngles[a0] = t
    return t
end
local function RDOArc(x, y, r, e, a0, a1, c)
    local t = tRDOAngles[a0]
    if not t or t.a1 ~= a1 then t = RDOAngles(a0, a1) end
    draw.NoTexture()
    surface.SetDrawColor(c)
    for i = 1, t.n * 2, 2 do
        local c0, s0, c1, s1 = t[i], t[i + 1], t[i + 2], t[i + 3]
        tRDOArc[1].x, tRDOArc[1].y = x + c0 * (r + e / 2), y + s0 * (r + e / 2)
        tRDOArc[2].x, tRDOArc[2].y = x + c1 * (r + e / 2), y + s1 * (r + e / 2)
        tRDOArc[3].x, tRDOArc[3].y = x + c1 * (r - e / 2), y + s1 * (r - e / 2)
        tRDOArc[4].x, tRDOArc[4].y = x + c0 * (r - e / 2), y + s0 * (r - e / 2)
        surface.DrawPoly(tRDOArc)
    end
end

-- Pictogrammes dessines (pas d'image a telecharger), s = taille en pixels
local function RDOIconeMicro(x, y, s, c, bCoupe)
    local e = math.max(2, s * 0.1)
    draw.RoundedBox(s * 0.17, x - s * 0.17, y - s * 0.5, s * 0.34, s * 0.62, c)
    RDOArc(x, y - s * 0.02, s * 0.3, e, 0, 180, c)
    RDOTrait(x, y + s * 0.28, x, y + s * 0.44, e, c)
    RDOTrait(x - s * 0.2, y + s * 0.46, x + s * 0.2, y + s * 0.46, e, c)
    if bCoupe then RDOTrait(x - s * 0.42, y - s * 0.48, x + s * 0.42, y + s * 0.48, e * 1.2, RDO_K.Rose) end
end

local tRDOHp = { {}, {}, {}, {} }
local function RDOIconeSon(x, y, s, c, bCoupe, bOmbre)
    local e = math.max(2, s * 0.09)
    local g = x - s * 0.12
    draw.RoundedBox(0, g - s * 0.34, y - s * 0.14, s * 0.18, s * 0.28, c)
    tRDOHp[1].x, tRDOHp[1].y = g - s * 0.16, y - s * 0.14
    tRDOHp[2].x, tRDOHp[2].y = g + s * 0.1, y - s * 0.4
    tRDOHp[3].x, tRDOHp[3].y = g + s * 0.1, y + s * 0.4
    tRDOHp[4].x, tRDOHp[4].y = g - s * 0.16, y + s * 0.14
    draw.NoTexture()
    surface.SetDrawColor(c)
    surface.DrawPoly(tRDOHp)
    if bOmbre then return end
    if bCoupe then
        RDOTrait(x + s * 0.14, y - s * 0.16, x + s * 0.44, y + s * 0.16, e, RDO_K.Rose)
        RDOTrait(x + s * 0.14, y + s * 0.16, x + s * 0.44, y - s * 0.16, e, RDO_K.Rose)
    else
        RDOArc(g + s * 0.12, y, s * 0.2, e, -45, 45, c)
        RDOArc(g + s * 0.12, y, s * 0.38, e, -45, 45, c)
    end
end

local function RDONomTouche(iTouche)
    local s = input.GetKeyName(tonumber(iTouche) or 0) or "?"
    return string.upper(string.sub(s, 1, 1))
end

-- SUNSET 13/12/2026 : style "Epure" (outils communs Sunset.Epure de la lib Sunset). Plus de
-- capsule : une ligne sans fond, trait vert (rouge quand le micro est coupe), canal,
-- frequence, micro + touche, son + touche. Les joueurs qui parlent suivent sur la meme
-- ligne (point vert + nom). En haut a gauche, la ligne se range sous le rappel des
-- touches et au-dessus des notifications (Sunset.Epure.Pile).
local cRDOOmbre = Color(0, 0, 0, 170)

hook.Add("DrawOverlay", "RDO:DrawOverlayRadio", function()
    if not Realistic_Radio.MainTable["Statut"] then return end
    if Realistic_Radio.MainTable["HUDTurnOff"] then return end

    local E = Sunset and Sunset.Epure
    if not E then return end

    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    if not ply:HasWeapon("weapon_rdo_radio") then return end

    local T = Realistic_Radio.MainTable
    local iFreq = T["Freq"] or 0
    local sCanal = string.upper(string.sub(Realistic_Radio.ChanelName[iFreq] or "Radio", 1, 20))
    local sFreq = iFreq .. "." .. (T["Dispatch"] or 0) .. " MHz"
    local bMute, bSilence = T["Mute"] and true or false, T["StopSound"] and true or false

    local fCanal, fFreq = RDOPolice("Bold", 15), RDOPolice("Bold", 14)
    local h, ico = RX(22), RX(17)
    local fX, fY = Realistic_Radio.PosXY[1] or 0, Realistic_Radio.PosXY[2] or 0
    local x = math.Round(ScrW() * fX) + RX(25)
    local y = (fX == 0 and fY == 0) and E.Pile("hg", "radio", 2, h) or (math.Round(ScrH() * fY) + RX(18))
    local cy = y + h / 2
    local sP, sG = RDONomTouche(T["KeyMuteMicro"]), RDONomTouche(T["KeyMuteSound"])
    local o1, o2 = math.max(1, RX(1)), math.max(1, RX(2))

    local cx = x + E.Trait(x, y, h, bMute and RDO_K.Rose or RDO_K.Vert) + RX(10)
    cx = cx + E.Texte(sCanal, fCanal, cx, cy, RDO_K.Texte) + RX(8)
    cx = cx + E.Texte(sFreq, fFreq, cx, cy, RDO_K.Ambre) + RX(16)

    RDOIconeMicro(cx + ico / 2 + o1, cy + o2, ico, cRDOOmbre, false)
    RDOIconeMicro(cx + ico / 2, cy, ico, bMute and E.cGris or RDO_K.Texte, bMute)
    cx = cx + ico + RX(5)
    cx = cx + E.Touche(cx, cy, sP, 12) + RX(14)
    RDOIconeSon(cx + ico / 2 + o1, cy + o2, ico, cRDOOmbre, true, true)
    RDOIconeSon(cx + ico / 2, cy, ico, bSilence and E.cGris or RDO_K.Texte, bSilence)
    cx = cx + ico + RX(5)
    cx = cx + E.Touche(cx, cy, sG, 12)

    -- joueurs qui parlent : point vert + nom, sur la meme ligne
    local tParlent = istable(RDOPlayersSound) and RDOPlayersSound[iFreq]
    if not istable(tParlent) then return end
    local px = cx + RX(18)
    local fNom = RDOPolice("Bold", 14)
    local nVus, nCaches = 0, 0
    for k, v in pairs(tParlent) do
        if IsValid(v) and (not v:IsSpeaking() or not v:Alive()) then tParlent[k] = nil end
        local bAffiche = IsValid(v) and tParlent[k] and (not bSilence or v == ply)
        local sNom, pw
        if bAffiche then
            sNom = Realistic_Radio.SeePlayerName and string.sub(v:Name(), 1, 16) or (v == ply and string.sub(v:Name(), 1, 16) or "********")
            pw = RX(8) + RX(7) + E.Largeur(sNom, fNom)
            -- 2 noms au plus, et jamais jusqu'a la barre d'infos du haut du HUD du serveur
            if nVus >= 2 or px + pw > RX(620) then nCaches = nCaches + 1 bAffiche = false end
        end
        if bAffiche then
            nVus = nVus + 1
            local fPouls = 0.5 + 0.5 * math.abs(math.sin(RealTime() * 6 + k))
            local r = RX(4)
            draw.RoundedBox(r + 1, px - 1, cy - r - 1, r * 2 + 2, r * 2 + 2, cRDOOmbre)
            surface.SetAlphaMultiplier(0.45 + 0.55 * fPouls)
            draw.RoundedBox(r, px, cy - r, r * 2, r * 2, RDO_K.Vert)
            surface.SetAlphaMultiplier(1)
            E.Texte(sNom, fNom, px + RX(8) + RX(7), cy, RDO_K.Texte)
            px = px + pw + RX(14)
        end
    end
    if nCaches > 0 then
        E.Texte("+" .. nCaches, fNom, px, cy, E.cGris)
    end
end)

local SettingsFrame
local function OpenOption()
    local W,H = ScrW(), ScrH()

    LoadSettings()

    if IsValid(SettingsFrame) then return end
    SettingsFrame = vgui.Create("DFrame")
    SettingsFrame:SetSize(W*0.14, H*0.3)
    SettingsFrame:Center()
    SettingsFrame:MakePopup()
    SettingsFrame:ShowCloseButton(false)
    SettingsFrame:SetTitle("")
    SettingsFrame.Paint = function(self,w,h)
        surface.SetDrawColor( Realistic_Radio.Colors["white"] )
        surface.SetMaterial( Realistic_Radio.Colors[Realistic_Radio.RadioTheme]["keysettingback"] )
        surface.DrawTexturedRect( 0, 0, w, h )

        draw.DrawText("Keys Settings", "rdo_font_12", w*0.05, h*0.015, Realistic_Radio.Colors["white"], TEXT_ALIGN_LEFT)

        draw.DrawText("Mute Micro Key", "rdo_font_12", w/2, h*0.14, Realistic_Radio.Colors["white"], TEXT_ALIGN_CENTER)
        draw.DrawText("Mute Sound Key", "rdo_font_12", w/2, h*0.44, Realistic_Radio.Colors["white"], TEXT_ALIGN_CENTER)

        draw.DrawText("Activate / Desactivate HUD", "rdo_font_12", w*0.14, H*0.24, Realistic_Radio.Colors["white"], TEXT_ALIGN_LEFT) 
    end 

    local Binder1 = vgui.Create("DBinder", SettingsFrame)
    Binder1:SetSize(W*0.13, 50)
    Binder1:SetPos(W*0.005, H*0.065)
    Binder1:SetTextColor(Realistic_Radio.Colors["white"])
    function Binder1:OnChange(num)
        Realistic_Radio.MainTable["KeyMuteMicro"] = num
        SaveSettings()
    end
    Binder1.Paint = function(self,w,h)
        draw.RoundedBox(8, 0, 0, w, h, Color(0,0,0,100))
    end
    if isnumber(Realistic_Radio.MainTable["KeyMuteMicro"]) then
        Binder1:SetValue(Realistic_Radio.MainTable["KeyMuteMicro"])
    end

    local Binder2 = vgui.Create("DBinder", SettingsFrame)
    Binder2:SetSize(W*0.13, 50)
    Binder2:SetPos(W*0.005, H*0.155)
    Binder2:SetTextColor(Realistic_Radio.Colors["white"])
    function Binder2:OnChange(num)
        Realistic_Radio.MainTable["KeyMuteSound"] = num
        SaveSettings()
    end
    Binder2.Paint = function(self,w,h)
        draw.RoundedBox(8, 0, 0, w, h, Color(0,0,0,100))
    end 
    if isnumber(Realistic_Radio.MainTable["KeyMuteSound"]) then
        Binder2:SetValue(Realistic_Radio.MainTable["KeyMuteSound"])
    end

    local checkBox = vgui.Create("DCheckBox", SettingsFrame)
    checkBox:SetPos(W*0.007, H*0.24) 
    checkBox:SetValue(false)
    function checkBox:OnChange(num)
        Realistic_Radio.MainTable["HUDTurnOff"] = num
        SaveSettings()
    end
    checkBox:SetValue(Realistic_Radio.MainTable["HUDTurnOff"])

    local close = vgui.Create("DButton", SettingsFrame)
    close:SetSize(W*0.02, W*0.02)
    close:SetPos(SettingsFrame:GetWide()*0.85, H*-0.005)
    close:SetText("X")
    close:SetTextColor(Realistic_Radio.Colors["white"])
    close:SetFont("rdo_font_8")
    close.Paint = function() end 
    close.DoClick = function() SettingsFrame:Remove() end 
end

net.Receive("RDO:Other", function()
    local UInt = net.ReadUInt(5)
    if UInt == 1 then 
        local String = net.ReadString()
        local Ply = net.ReadEntity()
        chat.AddText(Realistic_Radio.ColorTextFreq, Realistic_Radio.GetSentence("freq").." ["..(Realistic_Radio.MainTable["Freq"] or 0).."."..(Realistic_Radio.MainTable["Dispatch"] or 0).."] - ", Realistic_Radio.ColorTextMessage, Ply:Name().." :"..String)
    elseif UInt == 2 then 
        Realistic_Radio.TutorialMenu()
    elseif UInt == 3 then 
        OpenOption()
    end 
end )

-- Initialize All Applications 
Realistic_Radio.Application = {
    [0] = function()
        MainMenu()
    end,
    [1] = function()
        CreateChanel()
    end,
    [2] = function()
        ListSecureFrequency()
    end, 
    [3] = function()
        JoinSecureFrequency()
    end, 
}

local function UpdateTutorial(RDOTutorialId, DScroll)
    local RespX, RespY = ScrW(), ScrH()
    DScroll:Clear()
    for k,v in ipairs(Realistic_Radio.Tutorial[RDOTutorialId]["KeyTutorial"]) do 
        local DPanel = vgui.Create("DPanel", DScroll)
        DPanel:SetSize(0,RespY*0.078)
        DPanel:Dock(TOP)
        DPanel.Paint = function(self,w,h)
            surface.SetDrawColor( Realistic_Radio.Colors["white"] )
            surface.SetMaterial( Realistic_Radio.Colors["tutoriallign"] )
            surface.DrawTexturedRect(  0, -8, RespX*0.255, RespY*0.092 )

            surface.SetDrawColor( Realistic_Radio.Colors["white"] )
            surface.SetMaterial( v.KeyImage )
            surface.DrawTexturedRect(  RespX*0.005, RespY*0.008, RespX*0.036, RespX*0.036 )
        end 

        local Text = vgui.Create("RichText", DPanel)
		Text:SetSize(RespX*0.1565, RespX*0.035)
		Text:SetPos(RespX*0.049, RespY*0.008)
		Text:InsertColorChange(255, 255, 255, 255)
		Text:AppendText(v.Text)
		Text:SetContentAlignment(7)
        Text:SetVerticalScrollbarEnabled(false)
        function Text:PerformLayout(w, h)
			self:SetFontInternal("rdo_font_12")
		end
    end 
end 
 
function Realistic_Radio.TutorialMenu()
    local RespX, RespY = ScrW(), ScrH()
    local RDOTutorialId = 1
    if IsValid(RDOTutorialMenu) then RDOTutorialMenu:Remove() end 

    RDOTutorialMenu = vgui.Create("DFrame")
    RDOTutorialMenu:SetSize(RespX*0.26,RespY * 0.555)
    RDOTutorialMenu:Center()
    RDOTutorialMenu:SetDraggable(false)
    RDOTutorialMenu:ShowCloseButton(false)
    RDOTutorialMenu:SetTitle("")
    RDOTutorialMenu:MakePopup()
    RDOTutorialMenu.Paint = function(self,w,h)
        surface.SetDrawColor( Realistic_Radio.Colors["white"] )
        surface.SetMaterial( Realistic_Radio.Colors[Realistic_Radio.RadioTheme]["tutobackground"] )
        surface.DrawTexturedRect(  0, 0, w, h )

        surface.SetDrawColor( Realistic_Radio.Colors["white"] )
        surface.SetMaterial( Realistic_Radio.Tutorial[RDOTutorialId]["Image"] )
        surface.DrawTexturedRect(  w*0.0585, h*0.125, w*0.885, h*0.405 )

        draw.RoundedBox(8, RespX*0.021, RespY*0.02, RespX*0.215, RespY*0.035, Realistic_Radio.Colors["white24280"])
        draw.DrawText("⦿ "..Realistic_Radio.GetSentence("tutorialtitle").." ⦿", "rdo_font_11", w/2, h*0.042, Realistic_Radio.Colors["white242"], TEXT_ALIGN_CENTER)
    end 

    local DScroll = vgui.Create("DScrollPanel", RDOTutorialMenu)
    DScroll:SetSize(RespX*0.214, RespY*0.152)
    DScroll:SetPos(RespX*0.023, RespY*0.31)

    local sbar = DScroll:GetVBar()
    sbar:SetSize(RespX*0.0028, 0)
    function sbar:Paint(w, h)
        draw.RoundedBox(20, 0, 0, w, h, Realistic_Radio.Colors["black41100"])
    end
    function sbar.btnUp:Paint(w, h)
        draw.RoundedBox(20, 0, 0, w, h, Realistic_Radio.Colors["black41100"])
    end
    function sbar.btnDown:Paint(w, h)
        draw.RoundedBox(20, 0, 0, w, h, Realistic_Radio.Colors["black41100"])
    end
    function sbar.btnGrip:Paint(w, h)
        draw.RoundedBox(20, 0, 0, w, h, Realistic_Radio.Colors["white242200"])
    end

    UpdateTutorial(RDOTutorialId, DScroll)

    local ButtonBefore = vgui.Create("DButton", RDOTutorialMenu)
    ButtonBefore:SetSize(RespX*0.109, RespY*0.04)
    ButtonBefore:SetPos(RespX*0.02, RespY*0.485)
    ButtonBefore:SetText(Realistic_Radio.GetSentence("beforetutorial"))
    ButtonBefore:SetFont("rdo_font_10")
    ButtonBefore:SetTextColor(Realistic_Radio.Colors["white242"])
    ButtonBefore.Paint = function(self,w,h)
        draw.RoundedBox(8, 0, 0, w, h, Realistic_Radio.Colors["white24280"])
    end 
    ButtonBefore.DoClick = function()
        if RDOTutorialId > 1 then 
            RDOTutorialId = RDOTutorialId - 1 
            UpdateTutorial(RDOTutorialId, DScroll)
        end 
    end 

    local ButtonNext = vgui.Create("DButton", RDOTutorialMenu)
    ButtonNext:SetSize(RespX*0.109, RespY*0.04)
    ButtonNext:SetPos(RespX*0.131, RespY*0.485)
    ButtonNext:SetText(Realistic_Radio.GetSentence("nexttutorial"))
    ButtonNext:SetFont("rdo_font_10")
    ButtonNext:SetTextColor(Realistic_Radio.Colors["white242"])
    ButtonNext.Paint = function(self,w,h)
        draw.RoundedBox(8, 0, 0, w, h, Realistic_Radio.Colors["white24280"])
    end 
    ButtonNext.DoClick = function()
        if RDOTutorialId < #Realistic_Radio.Tutorial then 
            RDOTutorialId = RDOTutorialId + 1 
            UpdateTutorial(RDOTutorialId, DScroll)
        end 
    end 

    local CloseButton = vgui.Create("DButton", RDOTutorialMenu)
    CloseButton:SetSize(RespX*0.01, RespX*0.01)
    CloseButton:SetPos(RDOTutorialMenu:GetWide()*0.95, RespY*0.009)
    CloseButton:SetText("X")
    CloseButton:SetFont("rdo_font_10")
    CloseButton:SetTextColor(Realistic_Radio.Colors["white242"])
    CloseButton.DoClick = function()
        RDOTutorialMenu:Remove()
    end 
    CloseButton.Paint = function() end 
end  

concommand.Add("RDOSettings", function(ply, cmd, args)
    OpenOption()
end)

function RDOPanel(panel, test)
	panel:AddControl("button", {Label = "Realistic Radio Settings", command="RDOSettings"})
end

hook.Add("PopulateToolMenu", "RDO:PopulateToolMenu", function()
	spawnmenu.AddToolMenuOption("Options", "Realistic Radio", "Radio Key Settings", "RDO Key Settings", "", "", RDOPanel)
end)

timer.Simple(1, function()
    LoadSettings()
end )
]=])
A("addons/opti_gms_radio/lua/","realistic_radio/client/cl_notify.lua",[=[
/*
    Addon id: 2bab5356-b4ae-4c4d-acb8-e199f204bd54
    Version: v1.3.8 (stable)
*/

Kobralost = Kobralost or {}
Kobralost.NotifyTable = Kobralost.NotifyTable or {}

local CoolDownnNotify
function Realistic_Radio.Notify(msg, time)
    CoolDownnNotify = CoolDownnNotify or 0 
    if CoolDownnNotify > CurTime() then return end 
    CoolDownnNotify = CurTime() + 1
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 9b1dba5d2af878c0a425d5787b438bc6cf0035bd943494d598a613b0578f2ad6
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- a59a3970488bac3bd43388fec9e24ff10127285ef5869fe412c4af20a8cbe6e9
    
    if Realistic_Radio.UseCustomNotify then
        Kobralost.NotifyTable[#Kobralost.NotifyTable + 1] = {
            ["Message"] = msg,
            ["Time"] = CurTime() + time, 
            ["Color1"] = Realistic_Radio.Colors["black41200"], 
            ["Color2"] = Realistic_Radio.Colors["blue41200"], 
            ["Material"] = "rdo_materials/walkie_talkie_icon.png", 
            ["Font"] = "rdo_font_10",
        }
    else
        notification.AddLegacy(msg, 1, 5)
    end
end 

local tNotifyMats = {} -- SUNSET PERF 24/09/2026 : cache des Material() des notifications
hook.Add("DrawOverlay", "RDO:DrawOverlayNotify", function()
    if Kobralost.NotifyTable && #Kobralost.NotifyTable > 0 then 
        for k,v in pairs(Kobralost.NotifyTable) do 
            if not isnumber(v.RLerp) then v.RLerp = -(ScrW()*0.25 + #v.Message*ScrW()*0.0057) end 
                                                                                                                                                                                                                                                                                                                                                                                                                                                       /* 76561197987428962 */

            if v.Time > CurTime() then 
                v.RLerp = math.Round(Lerp(3*FrameTime(), v.RLerp, ScrW()*0.03))
            else 
                v.RLerp = math.Round(Lerp(3*FrameTime(), v.RLerp, -(ScrW()*0.25 + #v.Message*ScrW()*0.0057+ScrW()*0.032)))
                if v.RLerp < -(ScrW()*0.1 + #v.Message*ScrW()*0.0057+ScrW()*0.032) then Kobralost.NotifyTable[k] = nil Kobralost.NotifyTable = table.ClearKeys( Kobralost.NotifyTable ) end 
            end 
            
            draw.RoundedBox(4, v.RLerp, (ScrH()*0.055*k)-ScrH()*0.038, #v.Message*ScrW()*0.0055+ScrW()*0.032, ScrH()*0.043, v.Color1)
            draw.RoundedBox(4, v.RLerp, (ScrH()*0.055*k)-ScrH()*0.038, ScrH()*0.043, ScrH()*0.043, v.Color2)

            surface.SetDrawColor( Realistic_Radio.Colors["white240"] )
            -- SUNSET PERF 24/09/2026 : Material() mis en cache par chemin au lieu d'un appel par frame
            local mNotify = tNotifyMats[v.Material]
            if not mNotify then
                mNotify = Material(v.Material)
                tNotifyMats[v.Material] = mNotify
            end
            surface.SetMaterial(mNotify)
		    surface.DrawTexturedRect( v.RLerp + ScrW()*0.001, (ScrH()*0.055*k)-ScrH()*0.0365, ScrH()*0.04, ScrH()*0.04 )

            draw.SimpleText(v.Message, v.Font, v.RLerp+ScrW()*0.03, (ScrH()*0.055*k) + ScrH()*0.043/2-ScrH()*0.038, Color(255,255,255), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end 
    end 
end ) 

net.Receive("Kobralost:Notifications", function()
    local TableNotify = net.ReadTable()
    Realistic_Radio.Notify(TableNotify["message"], TableNotify["time"])
end) 
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ea998fefbf5183c9ae03abfcc383263c114dc4d5767de10cd52a11c455643a58

                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 3638529714206fd31e200ece9c1de1801c0b5820211321d71fe94ae938b9f28a
]=])
A("addons/opti_gms_radio/lua/","realistic_radio/languages/sh_language_cn.lua",[=[
/*
    Addon id: 2bab5356-b4ae-4c4d-acb8-e199f204bd54
    Version: v1.3.8 (stable)
*/

Realistic_Radio = Realistic_Radio or {}
Realistic_Radio.Language = Realistic_Radio.Language or {}

Realistic_Radio.Language["cn"] = {
    ["createfreq"] = "建立频率", 
    ["joinfreq"] = "加入频率", 
    ["insertpassword"] = "输入密码", 
    ["nothingfreq"] = "未受保护的频率", 
    ["freq"] = "频率", 
    ["mute"] = "禁用麦克风", 
    ["nosound"] = "静音", 
    ["unmute"] = "开启麦克风",
    ["offnosound"] = "解除静音",
    ["yourfreq"] = "你的频率", 
    ["radiooff"] = "无线电关闭", 
    ["rightclick"] = "右键单击",
    ["turnon"] = "打开无线电",
    ["beforetutorial"] = "上一个教程",
    ["nexttutorial"] = "下一个教程",
    ["tutorialtitle"] = "无线电教程",
    ["tuto1"] = "这是无线电的主菜单，在这里你可以修改频率。",
    ["tuto2"] = "你可以使用键盘上的数字来选择无线电的频率。",
    ["tuto3"] = "你可以使用键盘上的箭头来移动按钮",
    ["tuto4"] = "你可以使用向上/向下的滚轮来修改无线电的频率。",
    ["tuto5"] = "你可以按回车键确认操作。",
    ["tuto6"] = "本菜单允许你创建一个加密的频率，安全通话。",
    ["tuto7"] = "你可以按回车键确认建立频率。",
    ["tuto8"] = "你可以按回车键进入频道",
    ["tuto9"] = "该菜单允许你选择你要加入的加密频率。",
    ["tuto10"] = "本菜单允许你输入加入加密频率的密码。",
    ["tuto11"] = "你可以用键盘上的按键来写频率密码。",
    ["help"] = "你有一个无线电，如果你不知道如何使用它，你可以输入指令/rdo。",
    ["alreadysecure"] = "这个频率已经是加密的了",
    ["cantcreatesecure1"] = "你不能用这个工作创建一个加密频率。",
    ["cantjoinfreq"] = "你无法使用此职业加入加密频率",
    ["offStopSound"] = "你打开了无线电的声音",
    ["unmutenotify"] = "你取消了无线电麦克风的静音",
    ["mutesoundnotify"] = "你关闭了无线电的声音",
    ["mutenotify"] = "你把无线电麦克风静音了",
    ["joinedfrequency"] = "你已经加入这个频率了",
    ["passwordfailed"] = "这并不是加密频率的正确密码。",
    ["passwordproblem"] = "密码需要四位",
    ["frequencyno0"] = "频率不能为零",
    ["cancreatesecurefreq"] = "已经有人在那个频率上了，你不能让它加密它。",
    ["toomuchsecure"] = "加密频率太多了，等着别人删除吧!",
    ["joinedyour"] = "你已经加入加密频率了！",
    ["cantjoinyoursecure"] = "你不能加入你的加密频率"
}
]=])
A("addons/opti_gms_radio/lua/","realistic_radio/languages/sh_language_de.lua",[=[
/*
    Addon id: 2bab5356-b4ae-4c4d-acb8-e199f204bd54
    Version: v1.3.8 (stable)
*/

Realistic_Radio = Realistic_Radio or {}
Realistic_Radio.Language = Realistic_Radio.Language or {}

Realistic_Radio.Language["de"] = {
    ["createfreq"] = "Erstellen eine Frequenz", 
    ["joinfreq"] = "Brete die Frequenz", 
    ["insertpassword"] = "Passwort eingeben", 
    ["nothingfreq"] = "Keine Sichere Frequenz", 
    ["freq"] = "Frequenz", 
    ["mute"] = "Mikrofon auschalten", 
    ["nosound"] = "Ton ausschalten", 
    ["unmute"] = "Mikrofon anschalten",
    ["offnosound"] = "Ton anschalten",
    ["yourfreq"] = "Deine Fre", 
    ["radiooff"] = "FUNKGERÄT OFF", 
    ["rightclick"] = "RECHTSKLICK",
    ["turnon"] = "Funkgerät anschalten",
    ["beforetutorial"] = "TUTORIAL VOR",
    ["nexttutorial"] = "TUTORIAL WEITER",
    ["tutorialtitle"] = "FUNKGERÄT TUTORIAL",
    ["tuto1"] = "Dies ist das Hauptmenü des Funkgerät. Hier kannst du die Frequenz ändern",
    ["tuto2"] = "Du kannst die Zahlen deiner Tastatur verwenden, um die Frequenz deines Funkgerätes zu wählen",
    ["tuto3"] = "Du kannst die Pfeiltasten benutzen, um die Knöpfe zu bewegen",
    ["tuto4"] = "Du kannst die mittlere Maustaste benutzen, um die Frequenz deines Funkgerät zu ändern",
    ["tuto5"] = "Mit der 'EINGABETASTE' kannst du die Esintellungen bestätigen",
    ["tuto6"] = "In diesem Menü kannst du gesicherte Frequenz mit einem Passwort erstellen",
    ["tuto7"] = "Du kannst mit der 'EINGABETASTE' die Einstellung bestätigen, das die Frequenz gesichert sein soll",
    ["tuto8"] = "Drücke 'EINGABETASTE', um die Frequenz beizutreten",
    ["tuto9"] = "In diesem Menü kannst du die gesicherte Frequenz auswählen, welche du beitreten möchtest",
    ["tuto10"] = "In diesem Menü kannst du das Passwort eingeben, um in die gesicherte Frequenz reinzukommen",
    ["tuto11"] = "Du kannst die Zahlen deiner Tastatur benutzt, um das Passwort der Frequenz zu schreiben",
    ["help"] = "Du besitzt ein Funkgerät, für mehr Informationen schreibe: /rdo",
    ["alreadysecure"] = "Diese Frequenz ist bereits gesichert",
    ["cantcreatesecure1"] = "Du kannst keine sichere Frequenz mit diesen Job erstellen",
    ["cantjoinfreq"] = "Du kannst diese Frequenz nicht beitreten mit diesen Job",
    ["offStopSound"] = "Du hast den Ton vom Funkgerät ausgeschalten",
    ["unmutenotify"] = "Du hast dein Mikrofon vom Funkgerät angeschalten",
    ["mutesoundnotify"] = "Du hast den Ton vom Funkgerät ausgeschalten",
    ["mutenotify"] = "Du hast dein Mikrofon vom Funkgerät ausgeschalten",
    ["joinedfrequency"] = "Du betrittst die Frequenz",
    ["passwordfailed"] = "Das ist nicht das richtige Passwort für die sichere Frequenz",
    ["passwordproblem"] = "Das Passwort braucht 4 Zahlen",
    ["frequencyno0"] = "Die Frequenz kann nicht gleich sein wie die Null",
    ["cancreatesecurefreq"] = "Es gibt einen Spieler oder mehrere Spieler auf der Frequenz, Du kannst die Frequenz nicht sichern.",
    ["toomuchsecure"] = "Es gibt zu viele sichere Frequenzen. Warte, bis eine sichere Frequenz gelöscht wurde, bevor du eine andere erstellen",
    ["joinedyour"] = "betritt die gesicherte Frequenz!",
    ["cantjoinyoursecure"] = "Du kannst eine gesicherte Frequenz nicht beitreten",
}
]=])
A("addons/opti_gms_radio/lua/","realistic_radio/languages/sh_language_en.lua",[=[
/*
    Addon id: 2bab5356-b4ae-4c4d-acb8-e199f204bd54
    Version: v1.3.8 (stable)
*/

Realistic_Radio = Realistic_Radio or {}
Realistic_Radio.Language = Realistic_Radio.Language or {}

Realistic_Radio.Language["en"] = {
    ["createfreq"] = "Create Frequency", 
    ["joinfreq"] = "Join Frequency", 
    ["insertpassword"] = "Insert the Password", 
    ["nothingfreq"] = "None Secure frequency", 
    ["freq"] = "Frequency", 
    ["mute"] = "Mute the Micro", 
    ["nosound"] = "Mute the Sound", 
    ["unmute"] = "Unmute the Micro",
    ["offnosound"] = "Unmute the Sound",
    ["yourfreq"] = "Your Freq", 
    ["radiooff"] = "RADIO OFF", 
    ["rightclick"] = "RIGHT-CLICK",
    ["turnon"] = "Turn on the radio",
    ["beforetutorial"] = "BEFORE TUTORIAL",
    ["nexttutorial"] = "NEXT TUTORIAL",
    ["tutorialtitle"] = "RADIO TUTORIAL",
    ["tuto1"] = "This is the main menu of the radio here you can modify the frequency",
    ["tuto2"] = "You can use the numbers of your keyboard for choose the frequency of the radio",
    ["tuto3"] = "You can use your arrows of your keyboard for move into the buttons",
    ["tuto4"] = "You can use the wheel up / down for modify the frequency of the radio",
    ["tuto5"] = "You can use the enter key for confirm the application sélection",
    ["tuto6"] = "This menu permit you to create a secure frequency with a password for talk in security",
    ["tuto7"] = "You can use the key enter for confirm the creation of the secure frequency",
    ["tuto8"] = "You can use the key enter in the frequency for join it",
    ["tuto9"] = "This menu permit you to select the secure frequency that you want to join",
    ["tuto10"] = "This menu permit you to enter the password for join the secure frequency",
    ["tuto11"] = "You can use the numbers of your keyboard to write the password of the frequency",
    ["help"] = "You have a radio if you don't know how use it you can do the command /rdo",
    ["alreadysecure"] = "This frequency is already secure",
    ["cantcreatesecure1"] = "You can't create a secure frequency with this job",
    ["cantjoinfreq"] = "You can't join a secure frequency with this job",
    ["offStopSound"] = "You Unmuted the sound of the radio",
    ["unmutenotify"] = "You Unmuted the Microphone of the radio",
    ["mutesoundnotify"] = "You muted the sound of the radio",
    ["mutenotify"] = "You muted the microphone of the radio",
    ["joinedfrequency"] = "You have joined the frequency",
    ["passwordfailed"] = "This is not the correct password of the secure frequency",
    ["passwordproblem"] = "The password need to have 4 numbers",
    ["frequencyno0"] = "The frequency can't be equal to zero",
    ["cancreatesecurefreq"] = "There is a player or several players on the frequency, you can't secure it",
    ["toomuchsecure"] = "There are too much secure frequency, wait than a secure frequency was delete before create an other one",
    ["joinedyour"] = "joined your secure frequency !",
    ["cantjoinyoursecure"] = "You can't join your secure frequency",
}
]=])
A("addons/opti_gms_radio/lua/","realistic_radio/languages/sh_language_fr.lua",[=[
/*
    Addon id: 2bab5356-b4ae-4c4d-acb8-e199f204bd54
    Version: v1.3.8 (stable)
*/

Realistic_Radio = Realistic_Radio or {}
Realistic_Radio.Language = Realistic_Radio.Language or {}

Realistic_Radio.Language["fr"] = {
    ["createfreq"] = "Créer une fréquence", 
    ["joinfreq"] = "Join une fréquence", 
    ["insertpassword"] = "Insérer le mot de passe", 
    ["nothingfreq"] = "Aucune fréquence trouvée", 
    ["freq"] = "Fréquence", 
    ["mute"] = "Couper le micro", 
    ["nosound"] = "Couper le son", 
    ["unmute"] = "Remettre le micro",
    ["offnosound"] = "Remettre le son",
    ["yourfreq"] = "Votre Freq", 
    ["radiooff"] = "RADIO OFF", 
    ["rightclick"] = "CLICK-DROIT",
    ["turnon"] = "Allumer la radio",
    ["beforetutorial"] = "PRECEDENT TUTORIEL",
    ["nexttutorial"] = "PROCHAIN TUTORIEL",
    ["tutorialtitle"] = "TUTORIEL RADIO",
    ["tuto1"] = "Ceci est le menu principal de la radio vous permettant de changer votre fréquence",
    ["tuto2"] = "Vous pouvez utiliser les nombres de votre clavier pour changer votre fréquence",
    ["tuto3"] = "Vous pouvez utiliser les flèches directionnelles pour changer votre sélection",
    ["tuto4"] = "Vous pouvez utiliser la scroll de votre souris pour changer la fréquence",
    ["tuto5"] = "Vous pouvez appuyer sur entrer pour confirmer la sélection de l'application",
    ["tuto6"] = "Ce menu vous permet de créer une fréquence sécurisée avec un mot de passe",
    ["tuto7"] = "Vous pouvez appuyer sur entrer pour confirmer la création de la fréquence",
    ["tuto8"] = "Vous pouvez utiliser la touche entrée sur une fréquence pour la rejoindre",
    ["tuto9"] = "Ce menu vous permet de sélectionner la fréquence sécurisé que vous voulez rejoindre",
    ["tuto10"] = "Ce menu vous permet d'entrer le mot de passe afin de rejoindre la fréquence sécurisée",
    ["tuto11"] = "Vous pouvez utiliser les nombres de votre clavier pour entrer le mot de passe",
    ["help"] = "Vous avez une radio si vous ne savez pas comment l'utiliser vous pouvez faire /rdo",
    ["alreadysecure"] = "Cette fréquence est déjà sécurisée",
    ["cantcreatesecure1"] = "Vous ne pouvez pas créer de fréquence sécurisée avec ce job",
    ["cantjoinfreq"] = "Vous ne pouvez pas rejoindre de fréquence sécurisée avec ce job",
    ["offStopSound"] = "Vous avez rallumer le son de votre radio",
    ["unmutenotify"] = "Vous avez rallumer le micro de votre radio",
    ["mutesoundnotify"] = "Vous avez mute le son de la radio",
    ["mutenotify"] = "Vous avez mute le micro de la radio",
    ["joinedfrequency"] = "Vous avez rejoint la fréquence",
    ["passwordfailed"] = "Ce n'est pas le bon mot de passe",
    ["passwordproblem"] = "Le mot de passe doit contenir 4 chiffres",
    ["frequencyno0"] = "La fréquence ne peut pas être égale à 0",
    ["cancreatesecurefreq"] = "Il y a un ou plusieurs joueurs dans la fréquence vous ne pouvez pas la sécuriser",
    ["toomuchsecure"] = "Il y a trop de fréquences sécurisées actuellement",
    ["joinedyour"] = "a rejoint votre fréquence securisée !",
    ["cantjoinyoursecure"] = "Vous ne pouvez pas rejoindre votre fréquence sécurisée",
}
]=])
A("addons/opti_gms_radio/lua/","realistic_radio/languages/sh_language_pl.lua",[=[
/*
    Addon id: 2bab5356-b4ae-4c4d-acb8-e199f204bd54
    Version: v1.3.8 (stable)
*/

Realistic_Radio = Realistic_Radio or {}
Realistic_Radio.Language = Realistic_Radio.Language or {}

Realistic_Radio.Language["pl"] = {
    ["createfreq"] = "Stwórz częstotliwości", 
    ["joinfreq"] = "Dołącz na częstotliwość", 
    ["insertpassword"] = "Wprowadź hasło", 
    ["nothingfreq"] = "Brak bezpiecznej częstotliwośći", 
    ["freq"] = "Częstotliwość:", 
    ["mute"] = "Wyćisz mikrofon", 
    ["nosound"] = "Wyćisz dźwięk", 
    ["unmute"] = "Odcisz mirofon",
    ["offnosound"] = "Odcisz muzyke",
    ["yourfreq"] = "Twoja częstotliwość", 
    ["radiooff"] = "WYŁĄCZ RADIO", 
    ["rightclick"] = "PRAWY-PRZYCISK",
    ["turnon"] = "Włącz radio",
    ["beforetutorial"] = "SAMOUCZEK",
    ["nexttutorial"] = "NASTĘPNY TUTORIAL",
    ["tutorialtitle"] = "RADIO POMOC",
    ["tuto1"] = "To jest główne menu radia, tutaj możesz zmienić częstotliwość.",
    ["tuto2"] = "Możesz użyć numerów na swojej klawiaturze, aby wybrać częstotliwość radia",
    ["tuto3"] = "Możesz użyć strzałek na klawiaturze, aby przejść do przycisków",
    ["tuto4"] = "Za pomocą kółka w górę / w dół można modyfikować częstotliwość radia",
    ["tuto5"] = "Za pomocą klawisza Enter można potwierdzić wybór aplikacji.",
    ["tuto6"] = "To menu pozwala na utworzenie bezpiecznej częstotliwości z hasłem zabezpieczającym rozmowę.",
    ["tuto7"] = "Możesz użyć klawisza Enter do potwierdzenia utworzenia bezpiecznej częstotliwości",
    ["tuto8"] = "Możesz użyć klawisza Enter w częstotliwości, aby do niej dołączyć",
    ["tuto9"] = "To menu pozwala wybrać bezpieczną częstotliwość, do której chcesz dołączyć.",
    ["tuto10"] = "To menu pozwala na wprowadzenie hasła dostępu do bezpiecznej częstotliwości.",
    ["tuto11"] = "Możesz użyć numerów swojej klawiatury do napisania hasła częstotliwości.",
    ["help"] = "Pośiadasz radio, jeśli nie wiesz jak go używać możesz wpisać komendę /rdo",
    ["alreadysecure"] = "Ta częstotliwość jest już bezpieczna",
    ["cantcreatesecure1"] = "Nie możesz stworzyć bezpiecznej częstotliwości na tej pracy",
    ["cantjoinfreq"] = "Nie możesz dołączyć do bezpiecznej częstotliwości na tej pracą",
    ["offStopSound"] = "Nie wyciszyłeś dźwięku radia",
    ["unmutenotify"] = "Nie wyciszyłeś mikrofonu radia",
    ["mutesoundnotify"] = "Wyciszyłeś dźwięk radia",
    ["mutenotify"] = "Wyciszyłeś mikrofon radia",
    ["joinedfrequency"] = "Dołączyłeś do częstotliwości",
    ["passwordfailed"] = "To nie jest prawidłowe hasło bezpiecznej częstotliwości.",
    ["passwordproblem"] = "Hasło musi mieć 4 numery",
    ["frequencyno0"] = "Częstotliwość nie może być równa zeru",
    ["cancreatesecurefreq"] = "Na częstotliwości jest gracz lub kilku graczy, nie można jej zabezpieczyć",
    ["toomuchsecure"] = "Jest za dużo bezpiecznych częstotliwości, poczekaj, aż bezpieczna częstotliwość zostanie usunięta przed utworzeniem innej.",
    ["joinedyour"] = "dołączyłeś do swojej bezpiecznej częstotliwości!",
    ["cantjoinyoursecure"] = "Nie możesz dołączyć do swojej bezpiecznej częstotliwości",
}
]=])


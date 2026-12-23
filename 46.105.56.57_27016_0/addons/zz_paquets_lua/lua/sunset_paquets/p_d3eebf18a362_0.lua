-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_d3eebf18a362.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/gms_zero_meth/lua/","zmlab2/sh_custom_hooks.lua",[=[
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.7 (stable)
*/

// Called when the player creates the Final Meth by Pressing E on the frezzing Tray
hook.Add("zmlab2_OnMethMade", "zmlab2_OnMethMade_test", function(ply, frezzingTray, methEnt,mType,mAmount,mQuality)
    if not IsValid(ply) then return end

    /*
        methEnt can either be a meth bag or a meth crate, depending if the Freezer tray is put on a packing table or not
    */
end)

// Called before the player receives his earning
// Can be used to modify the money earned from selling meth
hook.Add("zmlab2_PreMethSell","zmlab2_PreSell_test",function(ply,earning)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

    /*
        if ply:IsSuperAdmin() then
            earning = earning * 2
        end
    */

    return earning
end)

// Gets called after meth got sold
hook.Add("zmlab2_PostMethSell","zmlab2_PostMethSell_test",function(ply,earning,methlist)


end)

// Gets called when a Player destorys Methbag, Methcrate or Palette with Meth
hook.Add("zmlab2_OnMethObjectDestroyed", "zmlab2_OnMethObjectDestroyed_test", function(methObject,damageinfo)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5c1a4e90560494c2e7e9ea9095d3036db8dbcfd6114ec69a571f05ad2b0d4176

    if IsValid(methObject) then
        local ply = damageinfo:GetAttacker()

        local Earning = 0
        if methObject:GetClass() == "zmlab2_item_palette" then
            for k,v in pairs(methObject.MethList) do
                Earning = Earning + zmlab2.Meth.GetValue(v.t,v.a,v.q)
            end
        else
            Earning = zmlab2.Meth.GetValue(methObject:GetMethType(),methObject:GetMethAmount(),methObject:GetMethQuality())
        end
        if Earning <= 0 then return end

        if methObject.GetMethType then
            zclib.NetEvent.Create("meth_explo", { [1] = methObject:GetPos(), [2] = methObject:GetMethType()})
        else
            zclib.NetEvent.Create("meth_explo", { [1] = methObject:GetPos(), [2] = 1})
        end

        // If the attacker is a player with a police job then we reward that player
        if IsValid(ply) and ply:IsPlayer() and ply:Alive() and zmlab2.config.Police.Jobs[zclib.Player.GetJob(ply)] then

            // Add Rank multiplicator
            Earning = Earning * ( zmlab2.config.NPC.SellRanks[zclib.Player.GetRank(ply)] or zmlab2.config.NPC.SellRanks["default"])
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- d9b0fef5ebaa6ce05d47110919f5046d6f42e644304effe0be9b31b2db68ed91

            // Multiply by police cut
            Earning = Earning * zmlab2.config.Police.PoliceCut

            zclib.Money.Give(ply, Earning)
            zclib.Notify(ply, "+" .. zclib.Money.Display(math.Round(Earning)), 0)
        end
    end
end)

// Called when a player gets wanted for either selling meth or lockpicking a tentdoor
// Return true to prevent the player getting wanted
hook.Add("zmlab2_OnWanted", "zmlab2_OnWanted_test", function(ply,reason)

	// Police players will never get wanted
    if IsValid(ply) and zmlab2.config.Police.Jobs[ply:Team()] then
        return true
    end
end)

// Here you can return which sellmode this player should have for selling meth
// Return 1,2, 3, 4 or return nothing if you want to use the default sellmode defind in the config
hook.Add("zmlab2_GetSellMode", "zmlab2_GetSellMode_test", function(ply)

    // 1 = Methcrates can be absorbed by Players and sold by the MethBuyer on use
    // 2 = Methcrates cant be absorbed and the MethBuyer tells you a dropoff point instead (Palette Entity gets used here for easier transport)
    // 3 = Methcrates can be absorbed and the MethBuyer tells you a dropoff point
    // 4 = Methcrates need to be moved to the MethBuyer and sold directly by him

    if IsValid(ply) and ply:IsSuperAdmin() then
        //return 3
    end
end)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

// Gets called when a dropoff point gets assinged to a player
hook.Add("zmlab2_OnDropOffPoint_Assigned", "zmlab2_OnDropOffPoint_Assigned_test", function(dropoffpoint,ply)
    /*
    if IsValid(dropoffpoint) and IsValid(ply) then
        print("Player: " .. ply:Nick() .. " just got assigned DropOffPoint: " .. tostring(dropoffpoint) .. ".")
    end
    */
end)

// Called when a player consums meth
hook.Add("zmlab2_OnMethConsum", "zmlab2_OnMethConsum_test", function(ply, MethType,MethQuality)
    if not IsValid(ply) then return end
end)

// Can be used to overwrite the limit for a specific item which the player trys to buy from the storage entity
hook.Add("zmlab2_Storage_GetItemLimit", "zmlab2_Storage_GetItemLimit_test", function(ply,ItemID)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- d9b0fef5ebaa6ce05d47110919f5046d6f42e644304effe0be9b31b2db68ed91

    /*
    // Superadmins can buy double as much
    if IsValid(ply) and ply:IsSuperAdmin() then
        return zmlab2.config.Storage.Shop[ItemID].limit * 2
    end
    */
end)

// Can be used to overwrite the limit for a specific item which the player trys to buy / build from the Equipmentbox entity
hook.Add("zmlab2_Equipment_GetItemLimit", "zmlab2_Equipment_GetItemLimit_test", function(ply,ItemID)

    /*
    // Superadmins can buy double as much
    if IsValid(ply) and ply:IsSuperAdmin() then
        return zmlab2.config.Equipment.List[ItemID].limit * 2
    end
    */

    if IsValid(ply) and ply:IsSuperAdmin() then
        return zmlab2.config.Equipment.List[ItemID].limit * 5
    end
end)
]=])
A("addons/gms_zero_meth/lua/","zmlab2/sh_equipment_config.lua",[=[
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.7 (stable)
*/

zmlab2 = zmlab2 or {}
zmlab2.config = zmlab2.config or {}
zmlab2.config.Equipment = zmlab2.config.Equipment or {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

// Here are all the entities which can be bought / build
zmlab2.config.Equipment.List = {
	[1] = {
		name = zmlab2.language["ventilation_title"],
		desc = zmlab2.language["ventilation_desc"],
		class = "zmlab2_machine_ventilation",
		model = "models/zerochain/props_methlab/zmlab2_ventilation.mdl",
		price = 1000,
		limit = 4,
	},
	[2] = {
		name = zmlab2.language["storage_title"],
		desc = zmlab2.language["storage_desc"],
		class = "zmlab2_storage",
		model = "models/zerochain/props_methlab/zmlab2_storage.mdl",
		price = 1000,
		limit = 2,
	},
	[3] = {
		name = zmlab2.language["furnace_title"],
		desc = zmlab2.language["furnace_desc"],
		class = "zmlab2_machine_furnace",
		model = "models/zerochain/props_methlab/zmlab2_furnance.mdl",
		price = 1000,
		limit = 3,
	},
	[4] = {
		name = zmlab2.language["mixer_title"],
		desc = zmlab2.language["mixer_desc"],
		class = "zmlab2_machine_mixer",
		model = "models/zerochain/props_methlab/zmlab2_mixer.mdl",
		price = 1000,
		limit = 3,
	},
	[5] = {
		name = zmlab2.language["filter_title"],
		desc = zmlab2.language["filter_desc"],
		class = "zmlab2_machine_filter",
		model = "models/zerochain/props_methlab/zmlab2_filter.mdl",
		price = 1000,
		limit = 3,
	},
	[6] = {
		name = zmlab2.language["filler_title"],
		desc = zmlab2.language["filler_desc"],
		class = "zmlab2_machine_filler",
		model = "models/zerochain/props_methlab/zmlab2_filler.mdl",
		price = 1000,
		limit = 3,
	},
	[7] = {
		name = zmlab2.language["frezzer_title"],
		desc = zmlab2.language["frezzer_desc"],
		class = "zmlab2_machine_frezzer",
		model = "models/zerochain/props_methlab/zmlab2_frezzer.mdl",
		price = 1000,
		limit = 3,
	},
	[8] = {
		name = zmlab2.language["packingtable_title"],
		desc = zmlab2.language["packingtable_desc"],
		class = "zmlab2_table",
		model = "models/zerochain/props_methlab/zmlab2_table.mdl",
		price = 1000,
		limit = 2,
	}
}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962
]=])
A("addons/gms_zero_meth/lua/","zmlab2/sh_main_config.lua",[=[
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.7 (stable)
*/

zmlab2 = zmlab2 or {}
zmlab2.config = zmlab2.config or {}

/////////////////////////////////////////////////////////////////////////////

// Bought by 76561197987428962
// Version v1.4.7

/////////////////////////// Zeros Methlab 2 /////////////////////////////

// Developed by ZeroChain:
// http://steamcommunity.com/id/zerochain/
// https://www.gmodstore.com/users/view/76561198013322242
// https://www.artstation.com/zerochain

/////////////////////////////////////////////////////////////////////////////

// Should we use FastDL instead of the workshop contentpack?
zmlab2.config.FastDl = false

// What language should we display en , fr , de , ru , es , pl , tr , ptbr , cz
zmlab2.config.SelectedLanguage = "fr"

// The Currency
zmlab2.config.Currency = "€"

// Should the Currency symbol be in front or after the money value?
zmlab2.config.CurrencyInvert = true

// Unit of weight
zmlab2.config.UoM = "g"

// Chat command for dropping collected meth crates
zmlab2.config.DropMeth = "!dropmeth"

// Chat command for getting meth out of a crate in to a bag
zmlab2.config.BagMeth = "!bagmeth"


// These Ranks are admins
// If xAdmin, sAdmin or SAM is installed then this table can be ignored
zmlab2.config.AdminRanks = {
	["superadmin"] = true
}

// If set to false then only the owner of the entity can interact with it
zmlab2.config.SharedEquipment = false

// Should the player drop all his meth if he dies (Only applys to meth which he picked up in the because of SellMode 1 or 3)
zmlab2.config.DropMethOnDeath = false


// You can use this to restrict what job is allowed to interact with the Methlab Entities (Leave empty to allow everyone to interact)
zmlab2.config.Jobs = {}
if TEAM_ZMLAB2_COOK then zmlab2.config.Jobs[TEAM_ZMLAB2_COOK] = true end


// You can use this to restrict what job is allowed to sell meth (Leave empty to allow everyone to interact)
zmlab2.config.SellJobs = {}
if TEAM_ZMLAB2_COOK then zmlab2.config.SellJobs[TEAM_ZMLAB2_COOK] = true end



// This automaticly blacklists the entities from the pocket swep
if GAMEMODE and GAMEMODE.Config and GAMEMODE.Config.PocketBlacklist then
	GAMEMODE.Config.PocketBlacklist["zmlab2_equipment"] = true
	GAMEMODE.Config.PocketBlacklist["zmlab2_storage"] = true
	GAMEMODE.Config.PocketBlacklist["zmlab2_table"] = true
	GAMEMODE.Config.PocketBlacklist["zmlab2_tent"] = true
	GAMEMODE.Config.PocketBlacklist["zmlab2_tent_door"] = true

	GAMEMODE.Config.PocketBlacklist["zmlab2_item_acid"] = true
	GAMEMODE.Config.PocketBlacklist["zmlab2_item_aluminium"] = true
	GAMEMODE.Config.PocketBlacklist["zmlab2_item_crate"] = true
	GAMEMODE.Config.PocketBlacklist["zmlab2_item_frezzertray"] = true
	GAMEMODE.Config.PocketBlacklist["zmlab2_item_lox"] = true
	GAMEMODE.Config.PocketBlacklist["zmlab2_item_methylamine"] = true
	GAMEMODE.Config.PocketBlacklist["zmlab2_item_palette"] = true
	GAMEMODE.Config.PocketBlacklist["zmlab2_item_autobreaker"] = true

	GAMEMODE.Config.PocketBlacklist["zmlab2_machine_mixer"] = true
	GAMEMODE.Config.PocketBlacklist["zmlab2_machine_filler"] = true
	GAMEMODE.Config.PocketBlacklist["zmlab2_machine_filter"] = true
	GAMEMODE.Config.PocketBlacklist["zmlab2_machine_frezzer"] = true
	GAMEMODE.Config.PocketBlacklist["zmlab2_machine_furnace"] = true
	GAMEMODE.Config.PocketBlacklist["zmlab2_machine_ventilation"] = true

	GAMEMODE.Config.PocketBlacklist["zmlab2_dropoff"] = true
	GAMEMODE.Config.PocketBlacklist["zmlab2_npc"] = true
end


// Defines how much health each entity has before it gets destroyed (-1 disables the damage)
zmlab2.config.Damageable = {
	["zmlab2_machine_ventilation"] = 200,
	["zmlab2_storage"] = 200,
	["zmlab2_machine_furnace"] = 200,
	["zmlab2_machine_mixer"] = 200,
	["zmlab2_machine_filter"] = 200,
	["zmlab2_machine_filler"] = 200,
	["zmlab2_machine_frezzer"] = 200,
	["zmlab2_table"] = 200,

	["zmlab2_item_acid"] = 15,
	["zmlab2_item_aluminium"] = 15,
	["zmlab2_item_lox"] = 25,
	["zmlab2_item_methylamine"] = 25,

	["zmlab2_item_meth"] = 3,
	["zmlab2_item_crate"] = 15,
	["zmlab2_item_palette"] = 50,

	["zmlab2_tent"] = 400,
	["zmlab2_equipment"] = 200,
}


////////////// CONSTRUCTION
zmlab2.config.Equipment = {

	// Should we check if the bottom of the tent does touch the ground of the map?
	OnGroundCheck = false,

	// Tents need to be placed up right, No crazy rotations
	RotationCheck = false,

	// How much money does the player get back when removing a machine? (This also gets used when a tent gets deconstructed and all machines inside get removed)
	Refund = 0.25, // 1 = 100%, 0.5 = 50%

	// Should the equipment be untouchable by the physgun?
	PhysgunDisabled = true,
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

	// Can the player collide with the Equipment / Machines
	PlayerCollide = true,

	// If set to true then the EquipmentBox will only display a repair button
	RepairOnly = false,

	// If set to false then the player can build / place machines anywhere
	RestrictToTent = true,
}


////////////// POLLUTION
zmlab2.config.PollutionSystem = {
	// Should the machines start to pollute the area once they produce meth?
	Enabled = false,

	// Multiplies the produced pollution amount (The more a area is poluted, the more damage a player gets and the longer it takes to dissipate the pollution)
	Multiplier = 1,

	// How much pollution evaporates / dissapears per second?
	EvaporationAmount = 3,

	// Performs a trace for a more realistic result but costs more performance.
	UseTraces = true,

	// How much damage does pollution inflict per second (Damage ranges between min / max depending on pollution amount)
	Damage = {min = 1,max = 10},

	// If set to true then the inflictor of the poisen gas damage will be the player himself, otherwhise it will be the world entity.
	DamageInflictorSelf = false,

	// You can use this to make certain players immune against the poison gas, So there will be no damage or screen effect
	ImmunityCheck = function(ply)

		// If you enable this check then superadmins are immune against the poison gas
		//if ply:IsSuperAdmin() then return true end

		// You can write something like that to check if the player is wearing a GasMask Accessory, (Requieres SHAccessory)
		if ply.SH_AccessoryInfo and ply.SH_AccessoryInfo.equipped and ply.SH_AccessoryInfo.equipped["zmlab2_gasmask"] == true then return true end

		// Checks if the player wears the gasmask model in BH Accessory https://steamcommunity.com/sharedfiles/filedetails/?id=2502575015
		if BH_ACC and ply.bh_acc_equipped then
			local immune = false
			for k,v in pairs(ply.bh_acc_equipped) do
				local v_data = BH_ACC.GetItemData(v)
				if v_data.model == "models/zerochain/props_methlab/zmlab2_gasmask.mdl" then
					immune = true
					break
				end
			end
			if immune == true then return true end
		end

		if AAS and ply:AASModelEquiped("models/zerochain/props_methlab/zmlab2_gasmask.mdl") then return true end

		// If you gonna check for a player model (hazmat) then make sure you define the original model path the model was compiled for
		// aka the path that gets returned via :GetModel() and not the path the model is currently located
		// You can find a guide for this here > https://www.gmodstore.com/help/addon/7033/common-issues-3/topics/zbl-config-protectioncheck-not-working-correctly-for-models
	end,

	AmountPerMachine = {
		// Every second while acid gets heated
		["Furnace_Cycle"] = 4,

		// Every second while Ingredients getting mixed
		["Mixer_Cycle"] = 4,

		// Every second while the meth getting refined
		["Filter_Cycle"] = 6,

		// Every second while the meth is getting filled on the trays
		["Filler_Cycle"] = 4,

		// Every second while the meth is getting frozen
		["Frezzing_Cycle"] = 4,
	}
}

zmlab2.config.Ventilation = {

	// How long is the output pipe
	Hose_length = 1000,

	// How large is the cleaning area of the Ventilation system
	Radius = 300,

	// Defines how much pollution can be moved per second
	// (Having a low value means the player would need multiple ventilation machines to keep the area clear of pollution)
	AmountPerSecond = 25,

	ParticlesDisabled = false,
}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987


////////////// PRODUCTION
zmlab2.config.MiniGame = {

	// This can be used to increase the amount of minigames 1 = normal, 2 = double
	OccurrenceMultiplier = 1,

	// How long after the error occured does the player have time to respond
	RespondTime = 5,

	// How much will the quality of meth decrease if the player fails the MiniGame
	Quality_Penalty = 10,
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5c1a4e90560494c2e7e9ea9095d3036db8dbcfd6114ec69a571f05ad2b0d4176

	// How much will the quality increase if the player wins the mini game
	Quality_Reward = 15,

	// Defines some chances for chaos events when failing a minigame
	Punishment = {
		// How high is the chance that the machine will create a large burst of pollution
		Pollu_Chance = 50, // 50%
		// At which meth difficulty level does this punishment occure
		Pollu_Difficulty = 1,
		// How much pollution should be instantly greated
		Pollu_Amount = 100,

		// Ignites the machine
		Fire_Chance = 25,
		Fire_Difficulty = 3,
		Fire_Duration = 10,

		// Explodes the machine
		Explo_Chance = 15,
		Explo_Difficulty = 7,
	}
}

zmlab2.config.Storage = {
	// How often can a player buy something from the storage
	BuyInterval = 0.4, // seconds
}

zmlab2.config.Furnace = {
	// How many acid container does the furnace need
	Capacity = 3,
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

	// How long does it take to heat the acid
	HeatingCylce_Duration = 60,
}

zmlab2.config.Filler = {
	// How long does it take to fill a tray
	Fill_Time = 3,
}

zmlab2.config.Frezzer = {
	// How much meth fits on a tray
	Tray_Capacity = 250,

	// Should we draw a indicator on the tray to show its current state?
	Tray_DisplayState = true,

	// How long does it take for one frezze cycle to complete
	Time = 60,

	// How often can the Freezer be used before he needs a new lox tank
	Lox_Usage = 5,
}

zmlab2.config.Packing = {
	// How fast can a player break ice
	Manual_IceBreak_Interval = 0.5,

	// How fast can the auto breaker upgrade for the packing table break ice
	Auto_IceBreak_Interval = 0.4,
}

zmlab2.config.Crate = {
	Capacity = 2500,
}

zmlab2.config.Palette = {
	// How many transport crates fit on the palette
	Limit = 32,
}


////////////// SELLING
zmlab2.config.NPC = {

	Name = "Acheteur de Meth",

	// The Model of the Meth Buyer
	Model = "models/Humans/Group03/male_07.mdl",

	// What Sell mode do we want? (Can be dynamicly changed using the zmlab2_GetSellMode Hook)
	SellMode = 2,
	// 1 = Methcrates can be collected by Players and sold by the MethBuyer on use
	// 2 = Methcrates cant be collected and the MethBuyer tells you a dropoff point instead
	// 3 = Methcrates can be collected and the MethBuyer tells you a dropoff point
	// 4 = Methcrates need to be moved to the MethBuyer and sold directly by him

	// Can be used to multiply the earned money depending on Player rank (If you wanna modify the earned money by any other means use the zmlab2_PreMethSell Hook)
	SellRanks = {
		["default"] = 1, // < DONT REMOVE THIS, This value gets used if the players rank could not be found in the table
		["user"] = 1,
		["superadmin"] = 1,
		["vip"] = 1,
	},
}

zmlab2.config.DropOffPoint = {

	// The Time in seconds before Dropoff Point closes.
	DeliverTime = 120,

	// The Time in seconds till you can request another dropoff point.
	DeliverRequest_CoolDown = 300,

	// Should the meth crate icon be visible?
	Draw_Icon = true,

	// Should the countdown timer be visible?
	Draw_Time = true,
}

zmlab2.config.Police = {
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5c1a4e90560494c2e7e9ea9095d3036db8dbcfd6114ec69a571f05ad2b0d4176

	// Should the player gets wanted once he sells meth?
	WantedOnMethSell = true,

	// These jobs can get extra money if they destroy TransportCrates filled with meth and also get a Wanted notification once a player sells meth
	Jobs = {
		//[TEAM_POLICE] = true,
	},

	// The money the police player receives (for destroying the TransportCrate) is the same amount the meth producer receives times this value
	// 1 = 100% , 0.5 = 50%
	PoliceCut = 0.5,

	// This chat command can be used by the police to strip all the meth from the player they are looking at
	cmd_strip = "!stripmeth",
}
if TEAM_POLICE then zmlab2.config.Police.Jobs[TEAM_POLICE] = true end


////////////// USING
zmlab2.config.Meth = {
	// How Long does one hit of meth last
	Duration = 10,

	// How much meth gets used up per hit
	Amount = 20,

	// The max duration of a meth trip
	MaxDuration = 20, -- SUNSET : 20 s maximum (etait 100)

	// Is the player allowed to use multiple meth types at the same time? (The player can only be affected by one meth type at a time so using another meth type will overwrite the last one)
	// Setting this to false wont allow the player to use any other meth type till his current high effect has ended
	ConsumMixing = true,
}


////////////// SH ACCESSORY
if SH_ACC then
    if CLIENT then
        SH_ACC:DefineOffsetEasy("models/zerochain/props_methlab/zmlab2_gasmask.mdl", "ValveBiped.Bip01_Head1", Vector(2.5, 1.6, 0), Angle(-180, 96, 90))
    end
    SH_ACC:AddAccessory("zmlab2_gasmask", {name = "GasMask", price = 5000, slot = 1, mdl = "models/zerochain/props_methlab/zmlab2_gasmask.mdl"})
end


////////////// BH ACCESSORY https://steamcommunity.com/sharedfiles/filedetails/?id=2502575015
if BH_ACC then
	BH_ACC.New("Accessories", "GasMask", {price = 5000, model = "models/zerochain/props_methlab/zmlab2_gasmask.mdl", bone = "ValveBiped.Bip01_Head1", offsetV = Vector(2.48, 1, 0), offsetA = Angle(180, 100, 90), ui_CamPos = Vector(76.93, 24.17, 35), ui_LookAng = Angle(12.53, -162.64, 0), ui_FOV = 10  } )
end


////////////// AAS ACCESSORY
if AAS and SERVER then
	AAS.AddItem({
		['scale'] = Vector(1, 1, 1),
		['options'] = {
			['skin'] = "0",
			['activate'] = true,
			['iconPos'] = Vector(0, 0, 0),
			['color'] = Color(240, 240, 240, 255),
			['vip'] = false,
			['bone'] = "ValveBiped.Bip01_Head1",
			['iconFov'] = -4.4444444444444,
			['new'] = false
		},
		['uniqueId'] = 26,
		['model'] = "models/zerochain/props_methlab/zmlab2_gasmask.mdl",
		['pos'] = Vector(2.71875, 1.8125, 0),
		['category'] = "Face Mask",
		['job'] = {},
		['ang'] = Angle(-89.59400177002, 0, -89.59400177002),
		['price'] = 1000,
		['name'] = "Meth Mask",
		['description'] = "If you need a good mask for your business"
	}, nil, false, true)
end





////////////// LOCKPICKING
zmlab2.config.Lockpick = {

	// Should players be able to lockpick a locked tent door?
	Enabled = true,

	// How Long does it take to lockick a locked tent door?
	Duration = 10,

	// Should the player get wanted for successfully picking a tent doors lock?
	Wanted_enabled = true,
	Wanted_time = 120,
	Wanted_msg = "Picked locks!",
}


////////////// EXTINGUISHER
zmlab2.config.Extinguisher = {
	// How often are the player allowed to use the fire Extinguisher
	Interval = 3,
}
]=])
A("addons/gms_zero_meth/lua/","zmlab2/sh_meth_config.lua",[=[
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.7 (stable)
*/

zmlab2 = zmlab2 or {}
zmlab2.config = zmlab2.config or {}
zmlab2.config.MethTypes = {}
local function AddMeth(data) return table.insert(zmlab2.config.MethTypes,data) end

AddMeth({
	name = zmlab2.language["meth_title"],
	desc = zmlab2.language["meth_desc"],

	// The money value per gram if the quality is perfect (100%)
	price = 5,

	// Color of the meth
	color = Color(187, 230, 210, 255),
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

	// The crystall model which gets used in the Filter Interface
	crystal_mdl = "models/zerochain/props_methlab/zmlab2_crystall02.mdl",

	// Can be used to overwrite the material
	material = {
		diff = "zerochain/props_methlab/meth/zmlab2_meth_type02_diff",
		nrm = "zerochain/props_methlab/meth/zmlab2_meth_type02_nrm",
	},

	// Defines how hard the minigame for this methtype is (1-10)
	// 1 = Easy , 10 = Expert
	difficulty = 1,

	// Defines how much meth this type produces
	batch_size = 5000,

	// How many Methylamin Barrels and Aluminium are needed
	recipe_barrel = 1,
	recipe_alu = 2,


	// How long is one mix cycle in the mixer machine for this meth type (seconds)
	mix_time = 15,
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- fa9d9bdbac8546acd88620a5e598703ac30ae3905be6ed1f34aa01a664a5d262

	// How long does it take to vent this meth type in the mixer machine (seconds)
	vent_time = 25,

	// How long does the Filter Machine need to compose / produce the meth (seconds)
	filter_time = 60,

                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 9f4fcbf5ac1121836f0c1b8cdae3450d5178089e2bffcc83f3ee16e562e6d058

	// Can be used to call some custom code when the player consums this type of meth (Gets called once per "E - Press" on a meth bag)
	OnConsumption = function(ply,meth_type,meth_quality)

		/*
			//Here are some modificators you can use (All of them are the Max Value and if applied will scale themself depending on Meth Quality)

			// A movement speed multiplier
			ply.zmlab2_Effect_Speed = 3

			// A damage multiplier for any damage inflicted on the player
			ply.zmlab2_Effect_DMG = 0.5

			//Same damage multiplier can be used as a table instead to only modify certain damage types
			ply.zmlab2_Effect_DMG = {
				[DMG_FALL] = 0
			}
		*/

		ply.zmlab2_Effect_Speed = 1.15 -- SUNSET : boost plafonne a +15 %
		-- SUNSET : reduction des degats (zmlab2_Effect_DMG = 0.5) retiree
	end,

	// Called once the effect has ended or before another effect replaced this effect
	OnEffectEnd = function(ply) end,

	// Some values for the screeneffect
	visuals = {
		// The music to play while high (audio file needs loop points in order to loop)
		//music = "path/to/file.wav",

		// The particle effect which gets created when the player is high
		effect = "zmlab2_high_effect01",

		MaterialOverlay = "effects/tp_eyefx/tpeye3",
		MotionBlur = true,
		Bloom = true,

		// Particle effects which get created when the meth gets moved/ made
		effect_breaking = "zmlab2_meth_breaking",
		effect_filling = "zmlab2_meth_filling",
		effect_exploding = "zmlab2_meth_explo",
		effect_mixer_liquid = "zmlab2_mixer_liquid",
		effect_mixer_exhaust = "zmlab2_mixer_exhaust",
	},

	// Which rank is allowed to make this methtype?
	/*
	rank = {
		["vip"] = true,
	},
	*/

	// Which job is allowed to make this methtype?
	/*
	job = {
		[TEAM_ZMLAB2_COOK] = true
	},
	*/

	// You can use this to restrict this methtype for any other reason
	/*
	customcheck = function(ply)
		if ply:Nick() ~= "Walter White" then return false end
	end,
	*/
})

AddMeth({
	name = zmlab2.language["bluemeth_title"],
	desc = zmlab2.language["bluemeth_desc"],
	price = 20,
	color = Color(40, 201, 230, 255),
	crystal_mdl = "models/zerochain/props_methlab/zmlab2_crystall02.mdl",
	material = {
		diff = "zerochain/props_methlab/meth/zmlab2_meth_type02_diff",
		nrm = "zerochain/props_methlab/meth/zmlab2_meth_type02_nrm",
	},
	difficulty = 7,
	batch_size = 2500,
	recipe_barrel = 2,
	recipe_alu = 1,
	mix_time = 60,
	vent_time = 120,
	filter_time = 120,
	OnConsumption = function(ply,meth_type,meth_quality)
		ply.zmlab2_Effect_Speed = 1.15 -- SUNSET : boost plafonne a +15 %
	end,
	visuals = {
		music = "zmlab2/meth_music_blue.wav",
		effect = "zmlab2_high_effect01",
		MaterialOverlay = "effects/tp_eyefx/tpeye3",
		MotionBlur = true,
		Bloom = true,
		effect_breaking = "zmlab2_meth_breaking_blue",
		effect_filling = "zmlab2_meth_filling_blue",
		effect_exploding = "zmlab2_meth_explo_blue",
		effect_mixer_liquid = "zmlab2_mixer_liquid_blue",
		effect_mixer_exhaust = "zmlab2_mixer_exhaust_blue",
	}
})
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5c1a4e90560494c2e7e9ea9095d3036db8dbcfd6114ec69a571f05ad2b0d4176

AddMeth({
	name = zmlab2.language["kalaxi_title"],
	desc = zmlab2.language["kalaxi_desc"],
	price = 30,
	color = Color(230, 12, 104, 255),
	crystal_mdl = "models/zerochain/props_methlab/zmlab2_crystall03.mdl",
	difficulty = 10,
	batch_size = 2500,
	recipe_barrel = 2,
	recipe_alu = 2,
	mix_time = 30,
	vent_time = 10,
	filter_time = 200,
	OnConsumption = function(ply,meth_type,meth_quality)
		ply.zmlab2_Effect_Speed = 1.15 -- SUNSET : boost plafonne a +15 %

		ply:SetJumpPower( 200 + ((30 / 100) * meth_quality) ) -- SUNSET : saut plafonne a +15 % (230 max)
	end,
	OnEffectEnd = function(ply)
		ply:SetJumpPower( 200 )
	end,
	visuals = {
		music = "zmlab2/meth_music_kalaxian.wav",
		effect = "zmlab2_high_effect02",
		MaterialOverlay = "effects/tp_eyefx/tpeye3",
		MotionBlur = true,
		Bloom = true,
		effect_breaking = "zmlab2_meth_breaking_pink",
		effect_filling = "zmlab2_meth_filling_pink",
		effect_exploding = "zmlab2_meth_explo_pink",
		effect_mixer_liquid = "zmlab2_mixer_liquid_pink",
		effect_mixer_exhaust = "zmlab2_mixer_exhaust_pink",
	}
})
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

AddMeth({
	name = zmlab2.language["glitter_title"],
	desc = zmlab2.language["glitter_desc"],
	price = 3,
	color = Color(230, 168, 18, 255),
	crystal_mdl = "models/zerochain/props_methlab/zmlab2_crystall01.mdl",
	material = {
		diff = "zerochain/props_methlab/meth/zmlab2_meth_type03_diff",
		nrm = "zerochain/props_methlab/meth/zmlab2_meth_type03_nrm",
	},
	difficulty = 1,
	batch_size = 5000,
	recipe_barrel = 1,
	recipe_alu = 5,
	mix_time = 25,
	vent_time = 25,
	filter_time = 25,
	OnConsumption = function(ply,meth_type,meth_quality)
		ply.zmlab2_Effect_Speed = 1.15 -- SUNSET : boost plafonne a +15 %
	end,
	visuals = {
		music = "zmlab2/meth_music_glitter.wav",
		effect = "zmlab2_high_effect03",
		MaterialOverlay = "effects/tp_eyefx/tpeye3",
		MotionBlur = true,
		Bloom = true,
		effect_breaking = "zmlab2_meth_breaking_yellow",
		effect_filling = "zmlab2_meth_filling_yellow",
		effect_exploding = "zmlab2_meth_explo_yellow",
		effect_mixer_liquid = "zmlab2_mixer_liquid_yellow",
		effect_mixer_exhaust = "zmlab2_mixer_exhaust_yellow",
	}
})

AddMeth({
	name = zmlab2.language["kronole_title"],
	desc = zmlab2.language["kronole_desc"],
	price = 23,
	color = Color(89, 106, 136, 255),
	crystal_mdl = "models/zerochain/props_methlab/zmlab2_crystall01.mdl",
	material = {
		diff = "zerochain/props_methlab/meth/zmlab2_meth_type01_diff",
		nrm = "zerochain/props_methlab/meth/zmlab2_meth_type01_nrm",
	},
	difficulty = 10,
	batch_size = 2500,
	recipe_barrel = 1,
	recipe_alu = 1,
	mix_time = 10,
	vent_time = 100,
	filter_time = 215,
	OnConsumption = function(ply,meth_type,meth_quality)
		ply.zmlab2_Effect_Speed = 1.1
	end,
	visuals = {
		music = "zmlab2/meth_music_kronole.wav",
		effect = "zmlab2_high_effect04",
		MaterialOverlay = "effects/tp_eyefx/tpeye3",
		MotionBlur = true,
		Bloom = true,
		effect_breaking = "zmlab2_meth_breaking_darkblue",
		effect_filling = "zmlab2_meth_filling_darkblue",
		effect_exploding = "zmlab2_meth_explo_darkblue",
		effect_mixer_liquid = "zmlab2_mixer_liquid_blue",
		effect_mixer_exhaust = "zmlab2_mixer_exhaust_blue",
	},
})

AddMeth({
	name = zmlab2.language["melange_title"],
	desc = zmlab2.language["melange_desc"],
	price = 12,
	color = Color(157, 78, 78, 255),
	crystal_mdl = "models/zerochain/props_methlab/zmlab2_crystall04.mdl",
	difficulty = 5,
	batch_size = 2500,
	recipe_barrel = 2,
	recipe_alu = 2,
	mix_time = 25,
	vent_time = 50,
	filter_time = 100,
	OnConsumption = function(ply,meth_type,meth_quality)
		ply.zmlab2_Effect_Speed = 1.15 -- SUNSET : boost plafonne a +15 %
	end,
	/*
	rank = {
		["vip"] = true,
	},
	*/
	visuals = {
		music = "zmlab2/meth_music_spice.wav",
		effect = "zmlab2_high_effect05",
		MaterialOverlay = "effects/tp_eyefx/tpeye3",
		MotionBlur = true,
		Bloom = true,
		effect_breaking = "zmlab2_meth_breaking_brown",
		effect_filling = "zmlab2_meth_filling_brown",
		effect_exploding = "zmlab2_meth_explo_brown",
		effect_mixer_liquid = "zmlab2_mixer_liquid_brown",
		effect_mixer_exhaust = "zmlab2_mixer_exhaust_brown",
	},
})

AddMeth({
	name = zmlab2.language["mdma_title"],
	desc = zmlab2.language["mdma_desc"],
	price = 30,
	color = Color(239, 57, 106, 255),
	crystal_mdl = "models/zerochain/props_methlab/zmlab2_crystall01.mdl",
	difficulty = 10,
	batch_size = 2500,
	recipe_barrel = 1,
	recipe_alu = 5,
	mix_time = 60,
	vent_time = 100,
	filter_time = 150,
	OnConsumption = function(ply,meth_type,meth_quality)
		ply.zmlab2_Effect_Speed = 1.15 -- SUNSET : boost plafonne a +15 %
	end,
	visuals = {
		music = "zmlab2/meth_music_mdma.wav",
		effect = "zmlab2_high_effect04",
		MaterialOverlay = "effects/tp_eyefx/tpeye3",
		MotionBlur = true,
		Bloom = true,
		effect_breaking = "zmlab2_meth_breaking_pink",
		effect_filling = "zmlab2_meth_filling_pink",
		effect_exploding = "zmlab2_meth_explo_pink",
		effect_mixer_liquid = "zmlab2_mixer_liquid_pink",
		effect_mixer_exhaust = "zmlab2_mixer_exhaust_pink",
	},
})
]=])
A("addons/gms_zero_meth/lua/","zmlab2/sh_storage_config.lua",[=[
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.7 (stable)
*/

zmlab2 = zmlab2 or {}
zmlab2.config = zmlab2.config or {}
zmlab2.config.Storage = zmlab2.config.Storage or {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5c1a4e90560494c2e7e9ea9095d3036db8dbcfd6114ec69a571f05ad2b0d4176

// Here are all the entities which can be bought from the storage
zmlab2.config.Storage.Shop = {
	[1] = {
		name = zmlab2.language["acid_title"],
		desc = zmlab2.language["acid_desc"],
		class = "zmlab2_item_acid",
		model = "models/zerochain/props_methlab/zmlab2_acid.mdl",
		price = 10,
		// Defines how many items of that class the player can spawn
		limit = 5,

		// Which rank is allowed to buy this?
		/*
		rank = {
			["vip"] = true,
		},
		*/
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- fa9d9bdbac8546acd88620a5e598703ac30ae3905be6ed1f34aa01a664a5d262
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 9f4fcbf5ac1121836f0c1b8cdae3450d5178089e2bffcc83f3ee16e562e6d058

		// Which job is allowed to buy this?
		/*
		job = {
			[TEAM_ZMLAB2_COOK] = true
		},
		*/

		// You can use this to restrict this for any other reason
		/*
		customcheck = function(ply)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

		end,
		*/
	},
	[2] = {
		name = zmlab2.language["methylamine_title"],
		desc = zmlab2.language["methylamine_desc"],
		class = "zmlab2_item_methylamine",
		model = "models/zerochain/props_methlab/zmlab2_methylamine.mdl",
		price = 10,
		limit = 3
	},
	[3] = {
		name = zmlab2.language["aluminum_title"],
		desc = zmlab2.language["aluminum_desc"],
		class = "zmlab2_item_aluminium",
		model = "models/zerochain/props_methlab/zmlab2_aluminium.mdl",
		price = 10,
		limit = 10
	},
	[4] = {
		name = zmlab2.language["lox_title"],
		desc = zmlab2.language["lox_desc"],
		class = "zmlab2_item_lox",
		model = "models/zerochain/props_methlab/zmlab2_lox.mdl",
		price = 10,
		limit = 3
	},
	[5] = {
		name = zmlab2.language["crate_title"],
		desc = zmlab2.language["crate_desc"],
		class = "zmlab2_item_crate",
		model = "models/zerochain/props_methlab/zmlab2_crate.mdl",
		price = 10,
		limit = 5
	},
	[6] = {
		name = zmlab2.language["palette_title"],
		desc = zmlab2.language["palette_desc"],
		class = "zmlab2_item_palette",
		model = "models/zerochain/props_methlab/zmlab2_palette.mdl",
		price = 10,
		limit = 1
	},
	[7] = {
		name = zmlab2.language["crusher_title"],
		desc = zmlab2.language["crusher_desc"],
		class = "zmlab2_item_autobreaker",
		model = "models/zerochain/props_methlab/zmlab2_autobreaker.mdl",
		price = 10000,
		limit = 1,
		/*
		rank = {
			["vip"] = true,
		},
		*/
	}
}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 61ba6118a1531dde94fe006e997c800e3bbb3cb30443a443ff0becdc020b875f
]=])
A("addons/gms_zero_meth/lua/","zmlab2/sh_tent_config.lua",[=[
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.7 (stable)
*/

zmlab2 = zmlab2 or {}
zmlab2.config = zmlab2.config or {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- fa9d9bdbac8546acd88620a5e598703ac30ae3905be6ed1f34aa01a664a5d262
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- fa9d9bdbac8546acd88620a5e598703ac30ae3905be6ed1f34aa01a664a5d262

zmlab2.config.Tent = {
	[1] = {
		name = zmlab2.language["tent01_title"],
		desc = zmlab2.language["tent01_desc"],
		price = 1000,
		model = "models/zerochain/props_methlab/zmlab2_tent02.mdl",
		tex_diff = "zerochain/props_methlab/tent02/tent02_diff",
		tex_nrm = "zerochain/props_methlab/tent02/tent02_nrm",
		tex_em = "zerochain/props_methlab/tent02/tent02_em",
		mat_id = 5,
		min = Vector(-90,-80,0),
		max = Vector(90,80,95),
		construction_time = 4,
		light = {
			pos = Vector(0, 0, 100),
			size = 256,
			brightness = 4,
		},
		color = Color(255,191,0),
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- d9b0fef5ebaa6ce05d47110919f5046d6f42e644304effe0be9b31b2db68ed91

		/*
		// Can be used to restrict a tent to a certain rank,job,level etc
		customcheck = function(ply)
			return ply:IsSuperAdmin()
		end,
		*/
	},
	[2] = {
		name = zmlab2.language["tent02_title"],
		desc = zmlab2.language["tent02_desc"],
		price = 2000,
		model = "models/zerochain/props_methlab/zmlab2_tent01.mdl",
		tex_diff = "zerochain/props_methlab/tent01/tent01_diff",
		tex_nrm = "zerochain/props_methlab/tent01/tent01_nrm",
		tex_em = "zerochain/props_methlab/tent01/tent01_em",
		mat_id = 5,
		min = Vector(-90,-147,0),
		max = Vector(90,147,95),
		construction_time = 4,
		light = {
			pos = Vector(0, 0, 100),
			size = 256,
			brightness = 4,
		},
		color = Color(255,191,0),
	},
	[3] = {
		name = zmlab2.language["tent03_title"],
		desc = zmlab2.language["tent03_desc"],
		price = 5000,
		model = "models/zerochain/props_methlab/zmlab2_tent04.mdl",
		tex_diff = "zerochain/props_methlab/tent04/tent04_diff",
		tex_nrm = "zerochain/props_methlab/tent04/tent04_nrm",
		tex_em = "zerochain/props_methlab/tent04/tent04_em",
		mat_id = 5,
		min = Vector(-90,-280,0),
		max = Vector(90,280,95),
		construction_time = 4,
		light = {
			pos = Vector(0, 0, 150),
			size = 512,
			brightness = 4,
		},
		color = Color(255,191,0),
	},
	[4] = {
		name = zmlab2.language["tent04_title"],
		desc = zmlab2.language["tent04_desc"],
		price = 7000,
		model = "models/zerochain/props_methlab/zmlab2_tent03.mdl",
		tex_diff = "zerochain/props_methlab/tent03/tent03_diff",
		tex_nrm = "zerochain/props_methlab/tent03/tent03_nrm",
		tex_em = "zerochain/props_methlab/tent03/tent03_em",
		mat_id = 6,
		min = Vector(-150,-270,0),
		max = Vector(150,270,200),
		construction_time = 4,
		light = {
			pos = Vector(0, 0, 170),
			size = 512,
			brightness = 5,
		},
	},
	[5] = {
		name = zmlab2.language["tent05_title"],
		desc = zmlab2.language["tent05_desc"],
		price = 5000,
		model = "models/zerochain/props_methlab/zmlab2_tent05.mdl",
		tex_diff = "zerochain/props_methlab/tent05/tent05_diff",
		tex_nrm = "zerochain/props_methlab/tent05/tent05_nrm",
		tex_em = "zerochain/props_methlab/tent05/tent05_em",
		mat_id = 3,
		min = Vector(-120,-120,0),
		max = Vector(120,120,95),
		construction_time = 4,
		light = {
			pos = Vector(0, 0, 80),
			size = 512,
			brightness = 3,
		},
		color = Color(255,191,0),
	},
}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 61ba6118a1531dde94fe006e997c800e3bbb3cb30443a443ff0becdc020b875f
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962
]=])
A("addons/gms_zero_meth/lua/","zmlab2/storage/cl_storage.lua",[=[
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.7 (stable)
*/

if not CLIENT then return end
zmlab2 = zmlab2 or {}
zmlab2.Storage = zmlab2.Storage or {}

function zmlab2.Storage.DrawUI(Storage)
    if zclib.util.InDistance(LocalPlayer():GetPos(),Storage:GetPos(), 1000) and zclib.Convar.Get("zmlab2_cl_drawui") == 1 then
        cam.Start3D2D(Storage:LocalToWorld(Vector(0, 13.5, 40)), Storage:LocalToWorldAngles(Angle(0, 180, 90)), 0.1)
            local txtSize = zclib.util.GetTextSize(zmlab2.language["Storage"], zclib.GetFont("zmlab2_font02"))
            local barSize = txtSize * 1.1
            draw.RoundedBox(0, -barSize / 2, -48, barSize, 48, zclib.colors["black_a200"])
            local nextTime = math.Clamp(Storage:GetNextPurchase() - CurTime(), 0, zmlab2.config.Storage.BuyInterval)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- d9b0fef5ebaa6ce05d47110919f5046d6f42e644304effe0be9b31b2db68ed91
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

            if nextTime > 0 then
                draw.RoundedBox(0, -barSize / 2, -48, (barSize / zmlab2.config.Storage.BuyInterval) * nextTime, 48, zmlab2.colors["orange01"])
            end

            zclib.util.DrawOutlinedBox(-barSize / 2, -48, barSize, 48, 2, color_white)
            draw.SimpleText(zmlab2.language["Storage"], zclib.GetFont("zmlab2_font02"), 0, -23, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        cam.End3D2D()
    end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 9f4fcbf5ac1121836f0c1b8cdae3450d5178089e2bffcc83f3ee16e562e6d058

function zmlab2.Storage.Initialize(Storage) end
function zmlab2.Storage.OnRemove(Storage) end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987
]=])
A("addons/gms_zero_meth/lua/","zmlab2/storage/cl_storage_vgui.lua",[=[
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.7 (stable)
*/

if not CLIENT then return end
net.Receive("zmlab2_Storage_OpenInterface", function(len)
    zclib.Debug_Net("zmlab2_Storage_OpenInterface",len)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- d9b0fef5ebaa6ce05d47110919f5046d6f42e644304effe0be9b31b2db68ed91

    LocalPlayer().zmlab2_Storage = net.ReadEntity()
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 61ba6118a1531dde94fe006e997c800e3bbb3cb30443a443ff0becdc020b875f
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- fa9d9bdbac8546acd88620a5e598703ac30ae3905be6ed1f34aa01a664a5d262

    zmlab2.Interface.Create(600,365,zmlab2.language["Storage"],function(pnl)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 61ba6118a1531dde94fe006e997c800e3bbb3cb30443a443ff0becdc020b875f

        zmlab2.Interface.AddModelList(pnl,zmlab2.config.Storage.Shop,function(id)
            // IsLocked
            return zmlab2.Storage.BuyCheck(LocalPlayer(),id) == false
        end,
        function(id)
            // IsSelected
            return false
        end,
        function(id)
            // OnClick
            if LocalPlayer().zmlab2_Storage:GetNextPurchase() > CurTime() then return end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

            net.Start("zmlab2_Storage_Buy")
            net.WriteEntity(LocalPlayer().zmlab2_Storage)
            net.WriteUInt(id,16)
            net.SendToServer()
        end,
        function(raw_data)
            return {model = raw_data.model,render = {FOV = 35},color = raw_data.color,bodygroup = {[0] = 5}} , raw_data.name , zclib.Money.Display(raw_data.price)
        end)
    end)
end)
]=])
A("addons/gms_zero_meth/lua/","zmlab2/storage/sh_storage.lua",[=[
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.7 (stable)
*/

zmlab2 = zmlab2 or {}
zmlab2.Storage = zmlab2.Storage or {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

function zmlab2.Storage.BuyCheck(ply,id)
    local data = zmlab2.config.Storage.Shop[id]
    if data == nil then return false end
    if data.rank and istable(data.rank) and table.Count(data.rank) > 0 and zclib.Player.RankCheck(ply,data.rank) == false then return false end
    if data.job and istable(data.job) and table.Count(data.job) > 0 and data.job[zclib.Player.GetJob(ply)] == nil then return false end
    if data.customcheck and data.customcheck(ply) == false then return false end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 9f4fcbf5ac1121836f0c1b8cdae3450d5178089e2bffcc83f3ee16e562e6d058
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- fa9d9bdbac8546acd88620a5e598703ac30ae3905be6ed1f34aa01a664a5d262
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 9f4fcbf5ac1121836f0c1b8cdae3450d5178089e2bffcc83f3ee16e562e6d058
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5c1a4e90560494c2e7e9ea9095d3036db8dbcfd6114ec69a571f05ad2b0d4176

    return true
end
]=])
A("addons/gms_zero_meth/lua/","zmlab2/tent/cl_door.lua",[=[
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.7 (stable)
*/

if not CLIENT then return end
zmlab2 = zmlab2 or {}
zmlab2.TentDoor = zmlab2.TentDoor or {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5c1a4e90560494c2e7e9ea9095d3036db8dbcfd6114ec69a571f05ad2b0d4176

function zmlab2.TentDoor.Initialize(TentDoor)
    TentDoor.SmoothAnim = 0
end

function zmlab2.TentDoor.Draw(TentDoor)

    if TentDoor:GetIsPublic() == false and zclib.util.InDistance(TentDoor:GetPos(), LocalPlayer():GetPos(), 1000) and TentDoor.SmoothAnim < 1 then
        zmlab2.TentDoor.DrawIndicator(TentDoor, Vector(-2, 0, 30), Angle(0, -90, 90), TentDoor:GetIsLocked())
        zmlab2.TentDoor.DrawIndicator(TentDoor, Vector(2, 0, 30), Angle(0, 90, 90), TentDoor:GetIsLocked())
    end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

function zmlab2.TentDoor.DrawIndicator(TentDoor, pos, ang, state)
    cam.Start3D2D(TentDoor:LocalToWorld(pos), TentDoor:LocalToWorldAngles(ang), 0.1)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

        local NextInteraction = TentDoor:GetNextInteraction()

        if NextInteraction > CurTime() then

            local wipe = math.Clamp((1 / 10) * (NextInteraction - CurTime()), 0, 1)

            surface.SetDrawColor(zclib.colors["black_a100"])
            surface.SetMaterial(zclib.Materials.Get("icon_locked"))
            surface.DrawTexturedRectRotated(0, 0, 200, 200, 0)

            surface.SetDrawColor(color_white)
            surface.SetMaterial(zclib.Materials.Get("icon_locked"))
        	// Draws right half of the texture
        	// Note that we also change the width of the rectangle to avoid stetcing of the texture
        	// This is for demonstration purposes, you can do whatever it is you need
        	surface.DrawTexturedRectUV( -100, -100, 200, 200 * wipe, 0, 0, 1,wipe )
        else

            if TentDoor:OnLockButton(LocalPlayer()) then
                surface.SetDrawColor(zmlab2.colors["orange01"])
                surface.SetMaterial(zclib.Materials.Get("icon_locked_outline"))
                surface.DrawTexturedRectRotated(0, 0, 200, 200, 0)
            end

            if state then
                surface.SetDrawColor(color_white)
                surface.SetMaterial(zclib.Materials.Get("icon_locked"))
                surface.DrawTexturedRectRotated(0, 0, 200, 200, 0)
            else
                surface.SetDrawColor(zclib.colors["black_a100"])
                surface.SetMaterial(zclib.Materials.Get("icon_locked"))
                surface.DrawTexturedRectRotated(0, 0, 200, 200, 0)
            end
        end

    cam.End3D2D()
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5c1a4e90560494c2e7e9ea9095d3036db8dbcfd6114ec69a571f05ad2b0d4176

function zmlab2.TentDoor.Think(TentDoor)
    if TentDoor:GetIsLocked() then
        TentDoor.SmoothAnim = Lerp(15 * FrameTime(), TentDoor.SmoothAnim, 0)
    else
        if zclib.util.InDistance(TentDoor:GetPos(), LocalPlayer():GetPos(), 75) then
            TentDoor.SmoothAnim = Lerp(5 * FrameTime(), TentDoor.SmoothAnim, 1)
        else
            TentDoor.SmoothAnim = Lerp(5 * FrameTime(), TentDoor.SmoothAnim, 0)
        end
    end

    -- SUNSET PERF 22/12/2026 : os recalcules seulement si la porte bouge (et toutes les 0,5 s, ou au retour dans le champ)
    local ct = CurTime()
    if math.abs(TentDoor.SmoothAnim - (TentDoor.SunsetPose or -1)) > 0.001 or ct > (TentDoor.SunsetPoseProchaine or 0) or ct > (TentDoor.SunsetPoseVue or 0) + 0.3 then
        TentDoor.SunsetPose = TentDoor.SmoothAnim
        TentDoor.SunsetPoseProchaine = ct + 0.5
        TentDoor:SetPoseParameter("zmlab2_doormover", TentDoor.SmoothAnim)
        TentDoor:InvalidateBoneCache()
    end
    TentDoor.SunsetPoseVue = ct
end
]=])
A("addons/gms_zero_meth/lua/","zmlab2/tent/cl_tent.lua",[=[
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.7 (stable)
*/

if not CLIENT then return end
zmlab2 = zmlab2 or {}
zmlab2.Tent = zmlab2.Tent or {}


zmlab2.Tent.Materials = zmlab2.Tent.Materials or {}

// Creates / returns a tent material which matches the specified parameters
function zmlab2.Tent.GetMaterial(TentID,ColorID)

    local mat_name = "zmlab2_material_tent_" .. TentID .. "_" .. ColorID

    if zmlab2.Tent.Materials[mat_name] then
        return mat_name
    end

    local TentData = zmlab2.config.Tent[TentID]
    local col_vec = zclib.util.ColorToVector(zmlab2.Tent_LightColors[ColorID])

    local params = {

        ["$blendtintbybasealpha"] = 1,

        ["$basetexture"] = TentData.tex_diff,
        ["$bumpMap"] = TentData.tex_nrm,
        ["$normalmapalphaenvmapmask"] = 1,

        ["$surfaceprop"] = "metal",
        ["$halflambert"] = 1,
        ["$model"] = 1,

        ["$envmap"] = "env_cubemap",
        ["$envmaptint"] = col_vec,
        ["$envmapfresnel"] = 1,

        ["$phong"] = 1,
        ["$phongexponent"] = 5,
        ["$phongfresnelranges"] = Vector(1, 1, 1),
        ["$phongtint"] = col_vec,
        ["$phongboost"] = 1,

        ["$rimlight"] = 1,
        ["$rimlightexponent"] = 25,
        ["$rimlightboost"] = 0.1,

        ["$emissiveBlendEnabled"] = 1,
        ["$emissiveBlendTexture"] = "zerochain/props_methlab/tent/null",
        ["$emissiveBlendBaseTexture"] = TentData.tex_em,
        ["$emissiveBlendFlowTexture"] = "zerochain/props_methlab/tent/null",
        ["$emissiveBlendTint"] = col_vec,
        ["$emissiveBlendStrength"] = 2,
        ["$emissiveBlendScrollVector"] = Vector(0,0),
    }

    local mat = CreateMaterial(mat_name, "VertexLitGeneric", params)

    mat:SetVector("$emissiveBlendTint",col_vec)
    mat:SetFloat("$emissiveBlendStrength",2)

    zmlab2.Tent.Materials[mat_name] = mat

    return mat_name
end


// Informs all near clients that the tent type changed so rebuild the client model
net.Receive("zmlab2_Tent_ChangeType", function(len,ply)
    zclib.Debug_Net("zmlab2_Tent_ChangeType",len)

    local Tent = net.ReadEntity()
    if not IsValid(Tent) then return end

    if IsValid(Tent.PreviewModel) then
        zmlab2.Tent.RemoveClientModel(Tent)
    end
end)

function zmlab2.Tent.Initialize(Tent) end

function zmlab2.Tent.OnThink(Tent)

    local i_state = Tent:GetBuildState()

    zclib.util.LoopedSound(Tent, "zmlab2_tent_construction_loop", i_state == 1)

    // Here we create the build preview model
    if zclib.util.InDistance(LocalPlayer():GetPos(), Tent:GetPos(), 1500) and i_state > -1 and i_state < 2 then
        if not IsValid(Tent.PreviewModel) then
            zmlab2.Tent.CreateClientModel(Tent)
        end
    else
        zmlab2.Tent.RemoveClientModel(Tent)
    end
end

function zmlab2.Tent.UpdateLightMaterial(Tent)
    zclib.Debug("zmlab2.Tent.UpdateLightMaterial")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

    local TentMat = zmlab2.Tent.GetMaterial(Tent:GetTentID(),Tent:GetColorID())
    local TentData = zmlab2.config.Tent[Tent:GetTentID()]

    Tent:SetSubMaterial(TentData.mat_id, "!" .. TentMat)

    //zmlab2.Tent.Materials["!" .. TentMat]:SetFloat("$emissiveBlendStrength",1)
end

function zmlab2.Tent.OnRemove(Tent)
    zmlab2.Tent.RemoveClientModel(Tent)
    Tent:StopSound("zmlab2_tent_construction_loop")
end

function zmlab2.Tent.RemoveClientModel(Tent)
    if IsValid(Tent.PreviewModel) then
        zclib.ClientModel.Remove(Tent.PreviewModel)
        zclib.Debug("zmlab2.Tent.RemoveClientModel")
        Tent.PreviewModel = nil
    end
end

function zmlab2.Tent.CreateClientModel(Tent)

    local TentData = zmlab2.config.Tent[Tent:GetTentID()]
    if TentData == nil then return end

    local ent = zclib.ClientModel.AddProp()
    if not IsValid(ent) then return end
    ent:SetModel(TentData.model)
    ent:SetAngles(Tent:LocalToWorldAngles(angle_zero))
    ent:SetPos(Tent:LocalToWorld(vector_origin))
    ent:Spawn()

    ent:SetParent(Tent)
    ent:SetRenderMode(RENDERMODE_TRANSCOLOR)
    ent:SetMaterial("zerochain/zmlab2/shader/zmlab2_highlight")

    Tent.PreviewModel = ent
    zclib.Debug("zmlab2.Tent.CreateClientModel")
end

function zmlab2.Tent.DrawButton(icon,x,hovered,wipe)
    if wipe >= 1 then
        zclib.util.DrawOutlinedBox(x-45, -45, 90, 90, 2, color_white)

        surface.SetDrawColor(color_white)
        surface.SetMaterial(zclib.Materials.Get(icon))
        surface.DrawTexturedRectRotated(x,0, 80, 80, 0)

        if hovered then
            draw.RoundedBox(0, x-45, -45, 90, 90, zmlab2.colors["white02"])
        end
    else
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 61ba6118a1531dde94fe006e997c800e3bbb3cb30443a443ff0becdc020b875f

        zclib.util.DrawOutlinedBox(x-45, -45, 90, 90, 2, zclib.colors["black_a100"])

        surface.SetDrawColor(zclib.colors["black_a100"])
        surface.SetMaterial(zclib.Materials.Get(icon))
        surface.DrawTexturedRectRotated(x,0, 80, 80, 0)

        surface.SetDrawColor(color_white)
        surface.SetMaterial(zclib.Materials.Get(icon))
    	// Draws right half of the texture
    	// Note that we also change the width of the rectangle to avoid stetcing of the texture
    	// This is for demonstration purposes, you can do whatever it is you need
    	surface.DrawTexturedRectUV( x-40, -40, 80, 80 * wipe, 0, 0, 1, wipe )
    end
end

function zmlab2.Tent.DrawControllPanel(Tent)
    local attach = Tent:GetAttachment(1)
    if attach == nil then return end

    cam.Start3D2D(attach.Pos, attach.Ang, 0.05)
        //draw.RoundedBox(0, -77.5, -60, 155, 120, color_black)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 61ba6118a1531dde94fe006e997c800e3bbb3cb30443a443ff0becdc020b875f
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

        surface.SetDrawColor(zmlab2.colors["blue02"] )
        surface.SetMaterial(zclib.Materials.Get("item_bg"))
        surface.DrawTexturedRectRotated(0, 0, 320, 250, 0)

        zmlab2.Tent.DrawButton("icon_light",-100,Tent:OnLightButton(LocalPlayer()),1)
        zmlab2.Tent.DrawButton("icon_fire_extinguisher",0,Tent:OnExtinquisher(LocalPlayer()),zmlab2.Tent.GetNextExtinguish(Tent))

        if Tent:GetIsPublic() == false then
            zmlab2.Tent.DrawButton("icon_fold",100,Tent:OnFoldButton(LocalPlayer()),1)
        end

        // Draws the cursor if its inside the screen
        local cx,cy = zmlab2.Interface.GetCursorPos(attach.Pos, attach.Ang)
        if cx and cy and math.abs(cx) < 300 and math.abs(cy) < 300  then
            draw.RoundedBox(4, cx - 4, cy - 4, 8, 8, color_white)
        end

        surface.SetDrawColor(zclib.colors["black_a100"])
        surface.SetMaterial(zclib.Materials.Get("scanlines"))
        surface.DrawTexturedRectRotated(0, 0, 320, 250, 0)
    cam.End3D2D()
end

function zmlab2.Tent.DrawDynamicLight(Tent)
    if zclib.Convar.Get("zmlab2_cl_vfx_dynamiclight") == 0 then return end
    local col = zmlab2.Tent_LightColors[Tent.CurColID]

    // Dont even create a DynamicLight if we have black as a color
    if (col.r + col.g + col.b) <= 0 then return end
    local TentData = zmlab2.config.Tent[Tent:GetTentID()]

    local dlight = DynamicLight(Tent:EntIndex())
    if (dlight) then
        dlight.pos = Tent:LocalToWorld( TentData.light.pos)
        dlight.r = col.r
        dlight.g = col.g
        dlight.b = col.b
        dlight.brightness = TentData.light.brightness
        dlight.style = 0
        dlight.Decay = 1000
        dlight.Size = TentData.light.size
        dlight.DieTime = CurTime() + 1
    end
end

function zmlab2.Tent.Draw(Tent)
    if zclib.util.InDistance(Tent:GetPos(), LocalPlayer():GetPos(), 1500) and IsValid(Tent.PreviewModel) then

        Tent.PreviewModel:SetPos(Tent:GetPos())
        Tent.PreviewModel:SetAngles(Tent:GetAngles())

        if Tent:GetBuildState() == 0 then
            Tent.PreviewModel:SetNoDraw(false)
            Tent.PreviewModel:SetMaterial("zerochain/zmlab2/shader/zmlab2_highlight")

            -- SUNSET PERF 22/12/2026 : 6 traces, 5 fois par seconde au lieu de chaque image
            if CurTime() >= (Tent.SunsetPlaceProchaine or 0) then
                Tent.SunsetPlaceProchaine = CurTime() + 0.2
                Tent.SunsetPlace = zmlab2.Tent.Builder_HasSpace(Tent)
            end
            if Tent.SunsetPlace then
                Tent.PreviewModel:SetColor(zmlab2.colors["green01"])
            else
                Tent.PreviewModel:SetColor(zmlab2.colors["red01"])
            end
        else
            zmlab2.Tent.DrawConstruction(Tent)
        end
    end

    if Tent:GetBuildState() ~= Tent.CurBuildState then
        Tent.CurBuildState = Tent:GetBuildState()
        // Clear the color id so it rebuilds the material once the tent got build again
        if Tent.CurBuildState ~= 2 and Tent.CurColID then

            // Reset all materials
            Tent:SetSubMaterial()
            Tent.CurColID = nil
        end
    end

    if zclib.util.InDistance(Tent:GetPos(), LocalPlayer():GetPos(), 300) and Tent:GetBuildState() >= 2 then

        if zclib.Convar.Get("zmlab2_cl_drawui") == 1 then zmlab2.Tent.DrawControllPanel(Tent) end

        if Tent:GetColorID() ~= Tent.CurColID then
            Tent.CurColID = Tent:GetColorID()
            zmlab2.Tent.UpdateLightMaterial(Tent)
        end

        // Update the material once it gets drawn
        if Tent.LastDraw and CurTime() > (Tent.LastDraw + 0.1) then
            zmlab2.Tent.UpdateLightMaterial(Tent)
        end

        Tent.LastDraw = CurTime()
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 9f4fcbf5ac1121836f0c1b8cdae3450d5178089e2bffcc83f3ee16e562e6d058

        zmlab2.Tent.DrawDynamicLight(Tent)
    end
end

function zmlab2.Tent.DrawConstruction(Tent)
    local FinishTime = Tent:GetBuildCompletion()

    if Tent.BuildTime == nil then
        Tent.BuildTime = FinishTime - CurTime()
    end

    Tent.PreviewModel:SetNoDraw(true)
    Tent.PreviewModel:SetMaterial(nil)
    Tent.PreviewModel:SetColor(color_white)

    local fract = math.Clamp(FinishTime - CurTime(),0,Tent.BuildTime)
    fract = Tent.BuildTime - fract

    // Draw the spawning effect
    local delta = (1 / Tent.BuildTime) * fract
    math.Clamp(delta, 0, 1)

    render.EnableClipping(true)

        local min, max = Tent.PreviewModel:OBBMins(), Tent.PreviewModel:OBBMaxs()
        min, max = Tent.PreviewModel:LocalToWorld(min), Tent.PreviewModel:LocalToWorld(max)

        // The clipping plane only draws objects that face the plane
        local normal = -Tent.PreviewModel:GetUp()
        local cutPosition = LerpVector(delta, min, max) // Where it cuts
        local cutDistance = normal:Dot(cutPosition) // Project the vector onto the normal to get the shortest distance between the plane and origin

        // Activate the plane
        render.PushCustomClipPlane(normal, cutDistance)

        // Draw the partial model
        Tent.PreviewModel:DrawModel()

        // Remove the plane
        render.PopCustomClipPlane()
    render.EnableClipping(false)

    render.MaterialOverride(zclib.Materials.Get("highlight"))
    -- SUNSET PERF 22/12/2026 : FindInSphere, 5 fois par seconde au lieu de chaque image
    if CurTime() >= (Tent.SunsetLibreProchaine or 0) then
        Tent.SunsetLibreProchaine = CurTime() + 0.2
        Tent.SunsetLibre = zmlab2.Tent.Builder_IsAreaFree(Tent)
    end
    if Tent.SunsetLibre then
        render.SetColorModulation(0.278, 0.819, 0.207)
    else
        render.SetColorModulation(0.819, 0.207, 0.207)
    end
    Tent.PreviewModel:DrawModel()
    render.MaterialOverride()
    render.SetColorModulation(1, 1, 1)
end
]=])
A("addons/gms_zero_meth/lua/","zmlab2/tent/cl_tent_vgui.lua",[=[
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.7 (stable)
*/

if not CLIENT then return end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 9f4fcbf5ac1121836f0c1b8cdae3450d5178089e2bffcc83f3ee16e562e6d058

net.Receive("zmlab2_Tent_OpenInterface", function(len)
    zclib.Debug_Net("zmlab2_Tent_OpenInterface", len)
    LocalPlayer().zmlab2_Tent = net.ReadEntity()
    LocalPlayer().zmlab2_TentID = net.ReadInt(16)
    LocalPlayer().zmlab2_TentFold = net.ReadBool()

    if LocalPlayer().zmlab2_TentFold == true then
        zmlab2.Interface.Create(600,365,zmlab2.language["Deconstruct"],function(pnl)

            local function AddLabel(txt,font)
                local Textbox01 = vgui.Create("DLabel", pnl)
                Textbox01:SetAutoDelete(true)
                Textbox01:SetSize(200 * zclib.wM, 30 * zclib.hM)
                Textbox01:Dock(TOP)
                Textbox01:SetText(txt)
                Textbox01:SetTextColor(color_white)
                Textbox01:SetFont(zclib.GetFont(font))
                Textbox01:SetContentAlignment(5)
                Textbox01:SizeToContentsX(15 * zclib.wM)
                Textbox01:DockMargin(0,0,0,0)
                return Textbox01
            end

            local Textbox01 = AddLabel(zmlab2.language["TentFoldInfo01"],"zclib_font_medium")
            Textbox01:DockMargin(0,60,0,0)
            AddLabel(zmlab2.language["TentFoldInfo02"],"zmlab2_vgui_font02")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

            local FoldButton = vgui.Create("DButton", pnl)
            FoldButton:SetSize(300 * zclib.wM, 70 * zclib.hM)
            FoldButton:Dock(BOTTOM)
            FoldButton:SetPos((pnl:GetWide() / 2) - 150 * zclib.wM,(pnl:GetTall() / 2) + 50 * zclib.hM)
            FoldButton:SetText("")
            FoldButton.Paint = function(s, w, h)

                zclib.util.DrawOutlinedBox(0 * zclib.wM, 0 * zclib.hM, w, h, 2, color_white)

                draw.SimpleText(zmlab2.language["TentFoldAction"], zclib.GetFont("zclib_font_medium"), w / 2 , h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

                if s:IsHovered() then
                    draw.RoundedBox(0, 0, 0, w, h, zmlab2.colors["white02"])
                end
            end
            FoldButton.DoClick = function(s)
                zclib.vgui.PlaySound("UI/buttonclick.wav")

                net.Start("zmlab2_Tent_Fold")
                net.WriteEntity(LocalPlayer().zmlab2_Tent)
                net.SendToServer()

                pnl:Close()
            end
        end)
        return
    end

    if LocalPlayer().zmlab2_Tent:GetBuildState() < 1 then
        zmlab2.Interface.Create(700,470,zmlab2.language["SelectTentType"],function(pnl)

            zmlab2.Interface.AddModelList(pnl,zmlab2.config.Tent,function(id)
                // IsLocked
                return zmlab2.config.Tent[id].customcheck and zmlab2.config.Tent[id].customcheck(LocalPlayer()) == false or false
            end,
            function(id)
                // IsSelected
                return LocalPlayer().zmlab2_TentID == id
            end,
            function(id)
                net.Start("zmlab2_Tent_ChangeType")
                net.WriteEntity(LocalPlayer().zmlab2_Tent)
                net.WriteInt(id,16)
                net.SendToServer()

                LocalPlayer().zmlab2_TentID = id
            end,
            function(raw_data)
                return {model = raw_data.model,render = {FOV = 40},color = raw_data.color,bodygroup = {[0] = 5}} , raw_data.name , zclib.Money.Display(raw_data.price)
            end,
            function(MainContainer,item_size)
                local NoneButton = MainContainer:Add("DButton")
                NoneButton:SetSize(item_size,item_size)
                NoneButton:SetText("")
                NoneButton.Paint = function(s, w, h)
                    surface.SetDrawColor(zmlab2.colors["blue02"])
                    surface.SetMaterial(zclib.Materials.Get("item_bg"))
                    surface.DrawTexturedRect(0 * zclib.wM, 0 * zclib.hM, w,h)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

                    draw.SimpleText(zmlab2.language["TentType_None"], zclib.GetFont("zmlab2_vgui_font02"), w / 2 , h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

                    if LocalPlayer().zmlab2_TentID == -1 then
                        zclib.util.DrawOutlinedBox(0 * zclib.wM, 0 * zclib.hM, w, h, 2, zmlab2.colors["orange01"])
                    else
                        zclib.util.DrawOutlinedBox(0 * zclib.wM, 0 * zclib.hM, w, h, 2, color_white)
                    end

                    if s:IsHovered() then
                        draw.RoundedBox(0, 0, 0, w, h, zmlab2.colors["white02"])
                    end
                end
                NoneButton.DoClick = function(s)
                    zclib.vgui.PlaySound("UI/buttonclick.wav")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5c1a4e90560494c2e7e9ea9095d3036db8dbcfd6114ec69a571f05ad2b0d4176

                    LocalPlayer().zmlab2_TentID = -1
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5c1a4e90560494c2e7e9ea9095d3036db8dbcfd6114ec69a571f05ad2b0d4176

                    net.Start("zmlab2_Tent_ChangeType")
                    net.WriteEntity(LocalPlayer().zmlab2_Tent)
                    net.WriteInt(-1,16)
                    net.SendToServer()
                end
            end)

            local BuildButton = vgui.Create("DButton", pnl)
            BuildButton:SetSize(pnl:GetWide(),50 * zclib.hM)
            BuildButton:Dock(BOTTOM)
            BuildButton:SetText("")
            BuildButton.Paint = function(s, w, h)
                zclib.util.DrawOutlinedBox(0 * zclib.wM, 0 * zclib.hM, w, h, 2, color_white)

                draw.SimpleText(zmlab2.language["TentAction_Build"], zclib.GetFont("zclib_font_medium"), w / 2 , h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

                if s:IsHovered() then
                    draw.RoundedBox(0, 0, 0, w, h, zmlab2.colors["white02"])
                end
            end
            BuildButton.DoClick = function(s)
                zclib.vgui.PlaySound("UI/buttonclick.wav")

                net.Start("zmlab2_Tent_Build")
                net.WriteEntity(LocalPlayer().zmlab2_Tent)
                net.SendToServer()

                pnl:Close()
            end

            local ox,oy = pnl:GetPos()
            pnl:SetPos(ox,oy + 80 * zclib.hM)
        end)
    else
        zmlab2.Interface.Create(500,460,zmlab2.language["LightColor"],function(pnl)
            zmlab2.Interface.AddColorList(pnl,zmlab2.Tent_LightColors,function(id)
                // IsLocked
                return false
            end,
            function(id)
                // IsSelected
                return IsValid(LocalPlayer().zmlab2_Tent) and LocalPlayer().zmlab2_Tent:GetColorID() == id
            end,
            function(id)
                // OnClick
                net.Start("zmlab2_Tent_UpdateLightColorID")
                net.WriteEntity(LocalPlayer().zmlab2_Tent)
                net.WriteUInt(id,16)
                net.SendToServer()
            end,
            function() end)
        end)
    end
end)
]=])
A("addons/gms_zero_meth/lua/","zmlab2/tent/sh_tent.lua",[=[
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.7 (stable)
*/

zmlab2 = zmlab2 or {}
zmlab2.Tent = zmlab2.Tent or {}

zmlab2.Tent_LightColors = {
    [1] = Color(126, 181, 239),
    [2] = Color(211, 49, 49),
    [3] = Color(211, 49, 87),
    [4] = Color(211, 49, 209),
    [5] = Color(133, 49, 211),
    [6] = Color(49, 57, 211),
    [7] = Color(49, 91, 211),
    [8] = Color(49, 167, 211),
    [9] = Color(49, 211, 178),
    [10] = Color(49, 211, 87),
    [11] = Color(110, 211, 49),
    [12] = Color(197, 211, 49),
    [13] = Color(211, 144, 49),
    [14] = Color(211, 95, 49),
    [15] = color_white,
    [16] = Color(125, 125, 125),
    [17] = Color(0, 0, 0)
}

function zmlab2.Tent.Builder_Trace(start_pos,end_pos)

    debugoverlay.Line( start_pos, end_pos, 0.1, Color( 255, 255,255 ), true )
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

    local c_trace = zclib.util.TraceLine({
        start = start_pos,
        endpos = end_pos,
        filter = {},
        mask = MASK_SOLID_BRUSHONLY,
    }, "zmlab2.Tent.Builder_Trace")
    return c_trace.Hit
end

local function RotCheck(val)
    if val > (0 + 25) or val < (0 - 25) then
        return false
    else
        return true
    end
end

// Tells us if there is enough space for the current tent layout
function zmlab2.Tent.Builder_HasSpace(Tent)

    local TentData = zmlab2.config.Tent[Tent:GetTentID()]
    if TentData == nil then return false end

    //local min,max = Tent.PreviewModel:GetModelBounds()
    local min,max = TentData.min,TentData.max
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

    // Check if we got enough space
    local pos = Tent:GetPos() + Tent:GetUp() * (max.z / 4)
    local left = zmlab2.Tent.Builder_Trace(pos,pos + Tent:GetRight() * max.y)
    local right = zmlab2.Tent.Builder_Trace(pos,pos + Tent:GetRight() * min.y)
    local forward = zmlab2.Tent.Builder_Trace(pos,pos + Tent:GetForward() * max.x)
    local back = zmlab2.Tent.Builder_Trace(pos,pos + Tent:GetForward() * min.x)
    local up = zmlab2.Tent.Builder_Trace(pos,pos + Tent:GetUp() * max.z)

    local down = zmlab2.Tent.Builder_Trace(pos,pos - Tent:GetUp() * 30)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 9f4fcbf5ac1121836f0c1b8cdae3450d5178089e2bffcc83f3ee16e562e6d058

    if left or right or forward or back or up then
        return false
    else
        // Adds a extra check to see if we are on a ground
        if zmlab2.config.Equipment.OnGroundCheck == true and down == false then return false end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 61ba6118a1531dde94fe006e997c800e3bbb3cb30443a443ff0becdc020b875f

        // Check if the tent is rotated correctly
        local t_ang = Tent:GetAngles()
        if zmlab2.config.Equipment.RotationCheck == true and RotCheck(t_ang.p) == false or RotCheck(t_ang.r) == false then return false end

        return true
    end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

function zmlab2.Tent.Builder_IsAreaFree(Tent)

    local TentData = zmlab2.config.Tent[Tent:GetTentID()]
    if TentData == nil then return false end

    local min,max = TentData.min,TentData.max

    local rad = (min + max):Length() * 1.5

    // Check if the area is clear
    local AreaClear = true

    for k,v in pairs(ents.FindInSphere(Tent:GetPos(),rad)) do
        if not IsValid(v) then continue end
        //if v:GetClass() == "zmlab2_tent" then continue end
        if v:IsPlayer() == false then continue end
        AreaClear = false
        break
    end
    return AreaClear
end

// Returns a value from 0 to 1 depending on when the player can use the Extinguir again
function zmlab2.Tent.GetNextExtinguish(Tent)
    return math.Clamp((1 / zmlab2.config.Extinguisher.Interval) * (CurTime() - Tent:GetLastExtinguish()), 0, 1)
end
]=])
A("addons/gms_zero_meth/lua/","zmlab2/util/cl_fonts.lua",[=[
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.7 (stable)
*/

if SERVER then return end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962


////////////////////////////////////////////
///////////////// DEFAULT //////////////////
////////////////////////////////////////////
zclib.FontData["zmlab2_font00"] = {
	font = "Nexa Bold",
	extended = true,
	size = 20,
	weight = 100,
	antialias = true
}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

zclib.FontData["zmlab2_font01"] = {
	font = "Nexa Bold",
	extended = true,
	size = 20,
	weight = 1,
	antialias = true
}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 9f4fcbf5ac1121836f0c1b8cdae3450d5178089e2bffcc83f3ee16e562e6d058

zclib.FontData["zmlab2_font02"] = {
	font = "Nexa Bold",
	extended = true,
	size = 50,
	weight = 1,
	antialias = true
}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- d9b0fef5ebaa6ce05d47110919f5046d6f42e644304effe0be9b31b2db68ed91

zclib.FontData["zmlab2_font03"] = {
	font = "Nexa Bold",
	extended = true,
	size = 80,
	weight = 1,
	antialias = true
}

zclib.FontData["zmlab2_font04"] = {
	font = "Nexa Bold",
	extended = true,
	size = 40,
	weight = 1,
	antialias = true
}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5c1a4e90560494c2e7e9ea9095d3036db8dbcfd6114ec69a571f05ad2b0d4176


zclib.FontData["zmlab2_font05"] = {
	font = "Nexa Bold",
	extended = true,
	size = 30,
	weight = 1,
	antialias = true
}


////////////////////////////////////////////
///////////////// VGUI /////////////////////
////////////////////////////////////////////
zclib.FontData["zmlab2_vgui_font02"] = {
	font = "Nexa Bold",
	extended = true,
	size = ScreenScale(5.9),
	weight = ScreenScale(100),
	antialias = true
}

zclib.FontData["zmlab2_vgui_font05"] = {
	font = "Nexa Bold",
	extended = true,
	size = ScreenScale(4.6),
	weight = ScreenScale(100),
	antialias = true
}

-- SUNSET PERF 22/12/2026 : toutes les polices d'un coup au chargement. Creees une par une au premier dessin, elles
-- vidaient les lettres pretes du jeu a chaque fois (gel en approchant d'un labo ou du vendeur).
local function CreerPolices()
	for id in pairs(zclib.FontData) do
		if string.sub(id, 1, 7) == "zmlab2_" then zclib.GetFont(id) end
	end
end
if IsValid(LocalPlayer()) then
	CreerPolices()
else
	hook.Add("InitPostEntity", "Sunset_zmlab2_Polices", CreerPolices)
end
]=])
A("addons/gms_zero_meth/lua/","zmlab2/util/cl_precache_mdl.lua",[=[
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.7 (stable)
*/

if SERVER then return end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

timer.Simple(2,function()
    for k,v in pairs(zmlab2.config.Equipment.List) do zclib.CacheModel(v.model) end
    for k,v in pairs(zmlab2.config.Tent) do zclib.CacheModel(v.model) end
    zclib.CacheModel("models/zerochain/props_methlab/zmlab2_pipe_vent.mdl")
    zclib.CacheModel("models/zerochain/props_methlab/zmlab2_crate.mdl")
    zclib.CacheModel("models/hunter/misc/sphere025x025.mdl")
end)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- fa9d9bdbac8546acd88620a5e598703ac30ae3905be6ed1f34aa01a664a5d262
]=])
A("addons/gms_zero_meth/lua/","zmlab2/util/cl_settings.lua",[=[
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.7 (stable)
*/

if not CLIENT then return end


local function Methlab2_settings(CPanel)
	CPanel:AddControl("Header", {
		Text = "Client Settings",
	})
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 61ba6118a1531dde94fe006e997c800e3bbb3cb30443a443ff0becdc020b875f

	zclib.Settings.OptionPanel("VFX","",Color(50, 113, 207, 255),zclib.colors["ui02"],CPanel,{
		[1] = {name = "Dynamiclight",class = "DCheckBoxLabel", cmd = "zmlab2_cl_vfx_dynamiclight"},
		[2] = {name = "Effects",class = "DCheckBoxLabel", cmd = "zmlab2_cl_particleeffects"},
	})
end

local function Methlab2_admin_settings(CPanel)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- d9b0fef5ebaa6ce05d47110919f5046d6f42e644304effe0be9b31b2db68ed91

	CPanel:AddControl("Header", {
		Text = "Admin Commands",
	})

	zclib.Settings.OptionPanel("Meth Buyer","This includes the Meth Buyer NPC and the\nDropOff Points.",Color(50, 113, 207, 255),zclib.colors["ui02"],CPanel,{
		[1] = {name = "Save",class = "DButton", cmd = "zmlab2_sellsetup_save"},
		[2] = {name = "Delete",class = "DButton", cmd = "zmlab2_sellsetup_remove"},
	})
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- d9b0fef5ebaa6ce05d47110919f5046d6f42e644304effe0be9b31b2db68ed91

	zclib.Settings.OptionPanel("Public Setup","If the config is setup correctly such that owner\nchecks are disabled then you can build a\nwhole methlab as a public utility.",Color(50, 113, 207, 255),zclib.colors["ui02"],CPanel,{
		[1] = {name = "Save",class = "DButton", cmd = "zmlab2_publicsetup_save"},
		[2] = {name = "Delete",class = "DButton", cmd = "zmlab2_publicsetup_remove"},
	})

	zclib.Settings.OptionPanel("Commands","Some usefull debug commands.",Color(50, 113, 207, 255),zclib.colors["ui02"],CPanel,{
		[1] = {name = "Spawn Methbag",class = "DButton", cmd = "zmlab2_debug_Meth_Test"},
		[2] = {name = "Spawn Methcrate",class = "DButton", cmd = "zmlab2_debug_Crate_Test"},
		[3] = {name = "Add Pollution",class = "DButton", cmd = "zmlab2_debug_PollutionSystem_AddPollution"},
		[4] = {name = "Clear Pollution",class = "DButton", cmd = "zmlab2_debug_PollutionSystem_ClearPollution"},
	})
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

hook.Add("AddToolMenuCategories", "zmlab2_CreateCategories", function()
	spawnmenu.AddToolCategory("Options", "zmlab2_options", "Methlab 2")
end)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

hook.Add("PopulateToolMenu", "zmlab2_PopulateMenus", function()
	spawnmenu.AddToolMenuOption("Options", "zmlab2_options", "zmlab2_Settings", "Client Settings", "", "", Methlab2_settings)
	spawnmenu.AddToolMenuOption("Options", "zmlab2_options", "zmlab2_Admin_Settings", "Admin Settings", "", "", Methlab2_admin_settings)
end)
]=])
A("addons/gms_zero_meth/lua/","zmlab2/util/player/sh_player.lua",[=[
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.7 (stable)
*/

zmlab2 = zmlab2 or {}
zmlab2.Player = zmlab2.Player or {}

function zmlab2.Player.IsMethCook(ply)
    if BaseWars then return true end
	if zmlab2.config.Jobs == nil then return true end
	if table.Count(zmlab2.config.Jobs) <= 0 then return true end

	if zmlab2.config.Jobs[zclib.Player.GetJob(ply)] then
		return true
	else
		return false
	end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- fa9d9bdbac8546acd88620a5e598703ac30ae3905be6ed1f34aa01a664a5d262
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- d9b0fef5ebaa6ce05d47110919f5046d6f42e644304effe0be9b31b2db68ed91

function zmlab2.Player.IsMethSeller(ply)
    if BaseWars then return true end
	if zmlab2.config.SellJobs == nil then return true end
	if table.Count(zmlab2.config.SellJobs) <= 0 then return true end

	if zmlab2.config.SellJobs[zclib.Player.GetJob(ply)] then
		return true
	else
		return false
	end
end

// Returns the dropoff point if the player has one assigned
function zmlab2.Player.GetDropoff(ply)
	return ply.zmlab2_Dropoff
end

// Does the player has meth?
function zmlab2.Player.HasMeth(ply)
	if (ply.zmlab2_MethList and #ply.zmlab2_MethList > 0) then
		return true
	else
		return false
	end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- d9b0fef5ebaa6ce05d47110919f5046d6f42e644304effe0be9b31b2db68ed91

function zmlab2.Player.OnMeth(ply)
	if ply.zmlab2_MethDuration and ply.zmlab2_MethStart and (ply.zmlab2_MethDuration + ply.zmlab2_MethStart) > CurTime() then
		return true
	else
		return false
	end
end

// Checks if the player is allowed to interact with the entity
function zmlab2.Player.CanInteract(ply, ent)
    if zmlab2.Player.IsMethCook(ply) == false then
        zclib.Notify(ply, zmlab2.language["Interaction_Fail_Job"], 1)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 61ba6118a1531dde94fe006e997c800e3bbb3cb30443a443ff0becdc020b875f

        return false
    end

    if zmlab2.config.SharedEquipment == true then
        return true
    else
        // Is the entity a public entity?
        if ent.IsPublic == true then return true end

		if FPP and FPP.plyCanTouchEnt(ply, ent, "Physgun") then
			return true
		end

        if zclib.Player.IsOwner(ply, ent) then
            return true
        else
            zclib.Notify(ply, zmlab2.language["YouDontOwnThis"], 1)

            return false
        end
    end
end
]=])
A("addons/gms_zero_meth/lua/","zmlab2/util/sh_convar.lua",[=[
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.7 (stable)
*/

if CLIENT then
    zclib.Convar.Create("zmlab2_cl_vfx_dynamiclight", "1", {FCVAR_ARCHIVE})
    zclib.Convar.Create("zmlab2_cl_sfx_volume", "1", {FCVAR_ARCHIVE})
    zclib.Convar.Create("zmlab2_cl_drawui", "1", {FCVAR_ARCHIVE})
    zclib.Convar.Create("zmlab2_cl_particleeffects", "1", {FCVAR_ARCHIVE})
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 9f4fcbf5ac1121836f0c1b8cdae3450d5178089e2bffcc83f3ee16e562e6d058
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- d9b0fef5ebaa6ce05d47110919f5046d6f42e644304effe0be9b31b2db68ed91
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- d9b0fef5ebaa6ce05d47110919f5046d6f42e644304effe0be9b31b2db68ed91
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- fa9d9bdbac8546acd88620a5e598703ac30ae3905be6ed1f34aa01a664a5d262
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- fa9d9bdbac8546acd88620a5e598703ac30ae3905be6ed1f34aa01a664a5d262
]=])
A("addons/gms_zero_meth/lua/","zmlab2/util/sh_effects.lua",[=[
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.7 (stable)
*/

                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- d9b0fef5ebaa6ce05d47110919f5046d6f42e644304effe0be9b31b2db68ed91

zclib.NetEvent.AddDefinition("sell", {
	[1] = {
		type = "vector"
	},
}, function(received)
	zclib.Effect.ParticleEffect("zmlab2_purchase", received[1], angle_zero)
	zclib.Sound.EmitFromPosition(received[1], "cash")
end)

zclib.NetEvent.AddDefinition("clean", {
	[1] = {
		type = "vector"
	},
}, function(received)
	zclib.Effect.ParticleEffect("zmlab2_cleaning", received[1], angle_zero)
	zclib.Sound.EmitFromPosition(received[1], "cleaning_shrub")
	zclib.Sound.EmitFromPosition(received[1], "cleaning_splash")
end)

zclib.NetEvent.AddDefinition("extinguish", {
	[1] = {
		type = "vector"
	},
}, function(received)
	zclib.Effect.ParticleEffect("zmlab2_extinguish", received[1], angle_zero)
	zclib.Sound.EmitFromPosition(received[1], "Extinguish")
end)

zclib.NetEvent.AddDefinition("methylamin_fill", {
	[1] = {
		type = "entity"
	},
}, function(received)
	zclib.Effect.ParticleEffect("zmlab2_methylamin_fill", received[1]:LocalToWorld(Vector(11,0,53)), angle_zero, received[1])
end)

zclib.NetEvent.AddDefinition("aluminium_fill", {
	[1] = {
		type = "entity"
	},
}, function(received)
	zclib.Effect.ParticleEffect("zmlab2_aluminium_fill", received[1]:LocalToWorld(Vector(11,0,60)), angle_zero, received[1])
end)

zclib.NetEvent.AddDefinition("acid_fill", {
	[1] = {
		type = "entity"
	},
}, function(received)
	zclib.Sound.EmitFromEntity("liquid_fill", received[1])
	zclib.Effect.ParticleEffect("zmlab2_acid_fill", received[1]:LocalToWorld(Vector(-5,0,62)), received[1]:LocalToWorldAngles(angle_zero), received[1])
end)

zclib.NetEvent.AddDefinition("acid_explo", {
	[1] = {
		type = "vector"
	},
}, function(received)

	zclib.Effect.ParticleEffect("zmlab2_acid_explo", received[1], angle_zero)
	zclib.Sound.EmitFromPosition(received[1], "acid_explo")

	zclib.Effect.RandomDecals(received[1], "BeerSplash",50)
end)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- d9b0fef5ebaa6ce05d47110919f5046d6f42e644304effe0be9b31b2db68ed91

zclib.NetEvent.AddDefinition("alu_explo", {
	[1] = {
		type = "vector"
	},
}, function(received)

	zclib.Effect.ParticleEffect("zmlab2_aluminium_explo", received[1] + Vector(0,0,10), angle_zero)
	zclib.Sound.EmitFromPosition(received[1], "aluminium_explo")
end)

zclib.NetEvent.AddDefinition("methylamin_explo", {
	[1] = {
		type = "vector"
	},
}, function(received)

	zclib.Effect.ParticleEffect("zmlab2_methylamine_explo", received[1], angle_zero)
	zclib.Sound.EmitFromPosition(received[1], "cleaning_splash")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 9f4fcbf5ac1121836f0c1b8cdae3450d5178089e2bffcc83f3ee16e562e6d058

	zclib.Effect.RandomDecals(received[1], "BeerSplash",75)
end)

zclib.NetEvent.AddDefinition("lox_explo", {
	[1] = {
		type = "vector"
	},
}, function(received)

	zclib.Effect.ParticleEffect("zmlab2_lox_explo", received[1] + Vector(0,0,10), angle_zero)
	zclib.Sound.EmitFromPosition(received[1], "lox_explo")
end)

zclib.NetEvent.AddDefinition("meth_break", {
	[1] = {
		type = "vector"
	},
	[2] = {
		type = "uiint"
	},
}, function(received)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

	local m_data = zmlab2.config.MethTypes[received[2]]
	if m_data == nil or m_data.visuals == nil or m_data.visuals.effect_breaking == nil then return end
	zclib.Effect.ParticleEffect(m_data.visuals.effect_breaking, received[1], angle_zero)
end)

zclib.NetEvent.AddDefinition("meth_explo", {
	[1] = {
		type = "vector"
	},
	[2] = {
		type = "uiint"
	},
}, function(received)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

	local m_data = zmlab2.config.MethTypes[received[2]]
	if m_data == nil or m_data.visuals == nil or m_data.visuals.effect_exploding == nil then return end
	zclib.Effect.ParticleEffect(m_data.visuals.effect_exploding, received[1] + Vector(0,0,10), angle_zero)
	zclib.Sound.EmitFromPosition(received[1], "progress_fillingcrate")
end)

zclib.NetEvent.AddDefinition("meth_fill", {
	[1] = {
		type = "vector"
	},
	[2] = {
		type = "uiint"
	},
}, function(received)
	local m_data = zmlab2.config.MethTypes[received[2]]
	if m_data == nil or m_data.visuals == nil or m_data.visuals.effect_filling == nil then return end
	zclib.Effect.ParticleEffect(m_data.visuals.effect_filling, received[1] + Vector(0,0,10), angle_zero)
	zclib.Sound.EmitFromPosition(received[1], "crate_fill")
end)
]=])


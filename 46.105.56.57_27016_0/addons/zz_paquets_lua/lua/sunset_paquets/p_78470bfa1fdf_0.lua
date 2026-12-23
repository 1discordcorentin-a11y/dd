-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_78470bfa1fdf.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/opti_gms_itemstore/lua/","itemstore/items.lua",[=[
itemstore.items = {}
itemstore.items.Registered = {}
itemstore.items.Pickups = {}

local Item = {}
Item.ItemStore = true
Item.Name = "Invalid Item"
--Item.Description = "Invalid Description"
Item.Model = "models/error.mdl"
--Item.Skin = 0
--Item.Color = nil
--Item.Material = nil
Item.HighlightColor = itemstore.config.HighlightColours.Other

Item.Stackable = false
Item.Amount = 1
Item.MaxStack = itemstore.config.MaxStack
Item.DropStack = false

Item.DontNetwork = {}

function Item:GetClass()
	return self.Class
end

function Item:IsValid()
	return true
end

function Item:Run( func_name, ... )
	local func = self[ func_name ]

	if type( func ) ~= "function" then return end

	return func( self, ... )
end

function Item:Load()
end

function Item:Initialize()
end

function Item:GetContainer()
	local con = self.Container
	if not con then return end

	local slot = self.Slot
	if not slot then return end

	if con:GetItem( slot ) == self then
		return self.Container
	end
end

function Item:GetSlot()
	local con = self.Container
	if not con then return end

	local slot = self.Slot
	if not slot then return end

	if con:GetItem( slot ) == self then
		return self.Slot
	end
end

function Item:Copy()
	return itemstore.Item( self:GetClass(), table.Copy( self.Data ) )
end

function Item:RegisterPickup( ent_class )
	itemstore.items.Pickups[ ent_class ] = self:GetClass()
end

function Item:GetData( key, default )
	return self.Data[ key ] == nil and default or self.Data[ key ]
end

function Item:SetData( key, value )
	self.Data[ key ] = value
end

function Item:CreateMutator( key, default )
	self[ "Set" .. key ] = function( self, value )
		self:SetData( key, value )
	end

	self[ "Get" .. key ] = function( self, default )
		return self:GetData( key, default or self[ key ] )
	end
end

Item:CreateMutator( "Name" )
Item:CreateMutator( "Description" )
Item:CreateMutator( "Model" )
Item:CreateMutator( "Material" )
Item:CreateMutator( "Skin" )
Item:CreateMutator( "Color" )
Item:CreateMutator( "MaxStack" )
Item:CreateMutator( "Amount" )

function Item:GetStaticName()
	return self.StaticName or self.Name
end

function Item:Pickup( pl, con, slot, ent )
end

function Item:Drop( pl, con, slot, ent )
end

function Item:Destroy( pl, con, slot )
end

function Item:TakeOne()
	self:SetAmount( self:GetAmount() - 1 )

	if self:GetAmount() <= 0 then
		return true
	end

	return false
end

function Item:CanPickup()
	return true
end

function Item:CanUseWith( item )
	return false
end

function Item:CanMerge( item )
	return self.Stackable and item.Stackable and self:GetClass() == item:GetClass()
		and ( self:GetAmount() + item:GetAmount() ) <= self:GetMaxStack()
end

function Item:Merge( item )
	self:SetAmount( self:GetAmount() + item:GetAmount() )
end

function Item:CanSplit( amount )
	return self.Stackable and self:GetAmount() > amount
end

function Item:Split( amount )
	self:SetAmount( self:GetAmount() - amount )

	local item = self:Copy()
	item:SetAmount( amount )

	return item
end

function Item:FormatAmount()
	return "x" .. self:GetAmount()
end

function Item:CreateEntity( pos )
	local ent = ents.Create( "itemstore_item" )
	ent:SetPos( pos )
	self:LoadData( ent )
	ent:Spawn()

	return ent
end

function Item:SaveData( ent )
end

function Item:LoadData( ent )
	ent:SetItem( self )
end

function Item:WriteNetworkData()
	local data = {}

	for k, v in pairs( self.Data ) do
		if not self.DontNetwork[ k ] then data[ k ] = v end
	end

	net.WriteUInt( table.Count( data ), 8 )

	for k, v in pairs( data ) do
		net.WriteString( k )

		local status, err = pcall( function()
			net.WriteType( v )
		end )

		-- probably better to write nothing than error out here
		if not status then
			net.WriteType( nil )
		end
	end
end

function Item:ReadNetworkData()
	for i = 1, net.ReadUInt( 8 ) do
		self:SetData( net.ReadString(), net.ReadType() )
	end
end

function Item:PreRender( ent )
end

function Item:PostRender( ent )
end

function itemstore.Item( class_name, data )
	local class = itemstore.items.Registered[ class_name ]

	if class then
		local item = {
			Class = class_name,
			Data = data or {}
		}

		setmetatable( item, { __index = class } )

		item:Initialize()

		return item
	end
end

function itemstore.items.Get( class )
	return itemstore.items.Registered[ class ]
end

function itemstore.items.Exists( class )
	return itemstore.items.Registered[ class ] ~= nil
end

function itemstore.items.Definition( name )
	local item = setmetatable( {}, { __index = Item } )
	item.Class = name

	return item
end

function itemstore.items.Register( item )
	if SERVER then util.AddNetworkString( item.Class ) end
	itemstore.items.Registered[ item.Class ] = item
end

function itemstore.items.Load()
	for _, filename in ipairs( file.Find( "itemstore/items/*.lua", "LUA" ) ) do
		local name = string.match( filename, "^(.+).lua$" )

		if name then
			ITEM = itemstore.items.Definition( name )

			if SERVER then AddCSLuaFile( "itemstore/items/" .. filename ) end
			include( "itemstore/items/" .. filename )

			itemstore.items.Register( ITEM )

			ITEM = nil
		end
	end

	for k, v in pairs( itemstore.config.CustomItems ) do
		local ITEM = itemstore.items.Definition( k )

		ITEM.Name = v[ 1 ]
		ITEM.Description = v[ 2 ]
		ITEM.Stackable = v[ 3 ]
		ITEM.Base = "base_auto"

		itemstore.items.Register( ITEM )
	end

	hook.Call( "ItemStoreRegisterItems", GAMEMODE )

	for _, item in pairs( itemstore.items.Registered ) do
		if item.Base then
			local base = itemstore.items.Get( item.Base )

			if base then
				if base == item then
					ErrorNoHalt( "[ItemStore] " .. item.Class .. " tried to derive from itself." )
				else
					setmetatable( item, { __index = base } )
				end
			else
				ErrorNoHalt( "[ItemStore] " .. item.Class .. " tried to derive from non-existent base " .. item.Base )
			end
		end
	end

	for _, item in pairs( itemstore.items.Registered ) do
		item:Load()
	end
end

-- wait a frame to register items to allow scripts to register their own items.
timer.Simple( 0, function()
	itemstore.items.Load()
end )
]=])
A("addons/opti_gms_itemstore/lua/","itemstore/items/base_auto.lua",[=[
ITEM.Name = "Auto Item Base"
ITEM.Model = "models/error.mdl"
ITEM.Base = "base_entity"

ITEM.DontNetwork = {
	EntityData = true
}

function ITEM:SaveData( ent )
	self:SetModel( ent:GetModel() )
	self:SetData( "EntityData", duplicator.CopyEntTable( ent ) )
end

function ITEM:LoadData( ent )
	local data = self:GetData( "EntityData" )
	data.Pos = nil
	data.Angle = nil

	duplicator.DoGeneric( ent, data )

	if data.DT then
		timer.Simple( 0, function()
			for k, v in pairs( data.DT ) do
				ent.dt[ k ] = v
			end
		end )
	end
end
]=])
A("addons/opti_gms_itemstore/lua/","itemstore/items/base_darkrp.lua",[=[
ITEM.Name = "DarkRP Item Base"
ITEM.Model = "models/error.mdl"
ITEM.Base = "base_entity"

function ITEM:CanPickup( pl, ent )
	if not ent.dt or not ent.dt.owning_ent then return true end

	if not itemstore.config.IgnoreOwner and ent:Getowning_ent() ~= pl then
		pl:ChatPrint( "You can't pick that up, it's not your's!" )
		return false
	end

	return true
end
]=])
A("addons/opti_gms_itemstore/lua/","itemstore/items/base_entity.lua",[=[
ITEM.Name = "Entity Item Base"
ITEM.Model = "models/error.mdl"

function ITEM:Load()
	self:RegisterPickup( self.Class )
end

function ITEM:CreateEntity( pos )
	local ent = ents.Create( self.Class )
	ent:SetPos( pos )
	self:LoadData( ent )
	ent:Spawn()

	return ent
end

function ITEM:SaveData()
end

function ITEM:LoadData( )
end]=])
A("addons/opti_gms_itemstore/lua/","itemstore/items/drug.lua",[=[
ITEM.Name = itemstore.Translate( "drug_name" )
ITEM.Description = itemstore.Translate( "drug_desc" )
ITEM.Model = "models/props_lab/jar01a.mdl"
ITEM.HighlightColor = itemstore.config.HighlightColours.Consumables
ITEM.Base = "base_darkrp"
ITEM.Stackable = true

function ITEM:SaveData( ent )
	self:SetData( "Price", ent:Getprice() )
	self:SetData( "Owner", ent:Getowning_ent() )
end

function ITEM:LoadData( ent )
	ent:Setprice( self:GetData( "Price" ) )
	ent:Setowning_ent( self:GetData( "Owner" ) )
end]=])
A("addons/opti_gms_itemstore/lua/","itemstore/items/drug_lab.lua",[=[
ITEM.Name = itemstore.Translate( "druglab_name" )
ITEM.Description = itemstore.Translate( "druglab_desc" )
ITEM.Model = "models/props_lab/crematorcase.mdl"
ITEM.HighlightColor = itemstore.config.HighlightColours.Factories
ITEM.Base = "base_darkrp"

function ITEM:SaveData( ent )
	self:SetData( "Price", ent:Getprice() )
	self:SetData( "Owner", ent:Getowning_ent() )
end

function ITEM:LoadData( ent )
	ent:Setprice( self:GetData( "Price" ) )
	
	local owner = self:GetData( "Owner" )
	if not IsValid( owner ) then
		owner = player.GetAll()[ 1 ]
	end

	ent:Setowning_ent( owner )
end]=])
A("addons/opti_gms_itemstore/lua/","itemstore/items/food.lua",[=[
ITEM.Name = itemstore.Translate( "food_name" )
ITEM.Description = itemstore.Translate( "microwavefood_desc" )
ITEM.Model = "models/props_junk/garbage_takeoutcarton001a.mdl"
ITEM.HighlightColor = itemstore.config.HighlightColours.Consumables
ITEM.Base = "base_darkrp"
ITEM.Stackable = true

function ITEM:Use( pl )
	pl:setSelfDarkRPVar( "Energy", 100 )
	umsg.Start( "AteFoodIcon", pl ) umsg.End()

	return self:TakeOne()
end

function ITEM:SaveData( ent )
	self:SetData( "Owner", ent:Getowning_ent() )
end

function ITEM:LoadData( ent )
	ent:Setowning_ent( self:GetData( "Owner" ) )
end]=])
A("addons/opti_gms_itemstore/lua/","itemstore/items/gunlab.lua",[=[
ITEM.Name = itemstore.Translate( "gunlab_name" )
ITEM.Description = itemstore.Translate( "gunlab_name" )
ITEM.Model = "models/props_c17/TrapPropeller_Engine.mdl"
ITEM.HighlightColor = itemstore.config.HighlightColours.Factories
ITEM.Base = "base_darkrp"

function ITEM:SaveData( ent )
	self:SetData( "Price", ent:Getprice() )
	self:SetData( "Owner", ent:Getowning_ent() )
end

function ITEM:LoadData( ent )
	ent:Setprice( self:GetData( "Price" ) )
	
	local owner = self:GetData( "Owner" )
	if not IsValid( owner ) then
		owner = player.GetAll()[ 1 ]
	end

	ent:Setowning_ent( owner )
end]=])
A("addons/opti_gms_itemstore/lua/","itemstore/items/microwave.lua",[=[
ITEM.Name = itemstore.Translate( "microwave_name" )
ITEM.Description = itemstore.Translate( "microwave_desc" )
ITEM.Model = "models/props/cs_office/microwave.mdl"
ITEM.HighlightColor = itemstore.config.HighlightColours.Factories
ITEM.Base = "base_darkrp"

function ITEM:SaveData( ent )
	self:SetData( "Price", ent:Getprice() )
	self:SetData( "Owner", ent:Getowning_ent() )
end

function ITEM:LoadData( ent )
	ent:Setprice( self:GetData( "Price" ) )

	local owner = self:GetData( "Owner" )
	if not IsValid( owner ) then
		owner = player.GetAll()[ 1 ]
	end

	ent:Setowning_ent( owner )
end]=])
A("addons/opti_gms_itemstore/lua/","itemstore/items/money_printer.lua",[=[
ITEM.Name = itemstore.Translate( "moneyprinter_name" )
ITEM.Description = itemstore.Translate( "moneyprinter_desc" )
ITEM.Model = "models/props_c17/consolebox01a.mdl"
ITEM.HighlightColor = itemstore.config.HighlightColours.Factories
ITEM.Base = "base_darkrp"

function ITEM:SaveData( ent )
	self:SetData( "Price", ent:Getprice() )
	self:SetData( "Owner", ent:Getowning_ent() )
end

function ITEM:LoadData( ent )
	ent:Setprice( self:GetData( "Price" ) )
	ent:Setowning_ent( self:GetData( "Owner" ) )
end]=])
A("addons/opti_gms_itemstore/lua/","itemstore/items/prop_physics.lua",[=[
ITEM.Name = itemstore.Translate( "prop_name" )
ITEM.Description = itemstore.Translate( "prop_desc" )
ITEM.Base = "base_auto"

function ITEM:CanPickup( pl, ent )
	if CPPI then
		if ent:CPPIGetOwner() ~= pl then
			return false
		end
	end

	return true
end]=])
A("addons/opti_gms_itemstore/lua/","itemstore/items/spawned_ammo.lua",[=[
ITEM.Name = itemstore.Translate( "ammo_name" )
ITEM.Description = itemstore.Translate( "ammo_desc" )
ITEM.HighlightColor = itemstore.config.HighlightColours.Ammo
ITEM.Stackable = true
ITEM.DropStack = true
ITEM.Base = "base_darkrp"

function ITEM:GetName()
	if SERVER then
		return self:GetData( "Name", self.Name )
	else
		return self:GetData( "Name", language.GetPhrase( self:GetData( "AmmoType" ) .. "_ammo" )  )
	end
end

function ITEM:Use( pl )
	pl:GiveAmmo( self:GetAmount(), self:GetData( "AmmoType" ) )
	return true
end

function ITEM:CanMerge( item )
	return self.Stackable and self:GetClass() == item:GetClass() and
		self:GetData( "AmmoType" ) == item:GetData( "AmmoType" )
end

function ITEM:SaveData( ent )
	self:SetModel( ent:GetModel() )
	self:SetAmount( ent.amountGiven )	
	self:SetData( "AmmoType", ent.ammoType )
end

function ITEM:LoadData( ent )
	ent:SetModel( self:GetModel() )
	ent.amountGiven = self:GetAmount()	
	ent.ammoType = self:GetData( "AmmoType" )
end
]=])
A("addons/opti_gms_itemstore/lua/","itemstore/items/spawned_food.lua",[=[
ITEM.Name = itemstore.Translate( "food_name" )
ITEM.Description = itemstore.Translate( "food_desc" )
ITEM.Model = "models/props_junk/watermelon01.mdl"
ITEM.HighlightColor = itemstore.config.HighlightColours.Consumables
ITEM.Base = "base_darkrp"

ITEM.Foods = {
	[ "models/props_junk/watermelon01.mdl" ] = itemstore.Translate( "food_melon" ),
	[ "models/props/cs_italy/orange.mdl" ] = itemstore.Translate( "food_orange" ),
	[ "models/props/cs_italy/bananna_bunch.mdl" ] = itemstore.Translate( "food_bananas" ),
	[ "models/props/cs_italy/bananna.mdl" ] = itemstore.Translate( "food_banana" ),
	[ "models/props_junk/glassbottle01a.mdl" ] = itemstore.Translate( "food_glassbottle" ),
	[ "models/props_junk/popcan01a.mdl" ] = itemstore.Translate( "food_soda" ),
	[ "models/props_junk/garbage_milkcarton002a.mdl" ] = itemstore.Translate( "food_milk" ),
	[ "models/props_junk/garbage_glassbottle002a.mdl" ] = itemstore.Translate( "food_beer" ),
	[ "models/props_junk/garbage_plasticbottle003a.mdl" ] = itemstore.Translate( "food_twolitresoda" ),
	[ "models/props_junk/garbage_glassbottle001a.mdl" ] = itemstore.Translate( "food_onelitresoda" ),
	[ "models/props_junk/garbage_glassbottle003a.mdl" ] = itemstore.Translate( "food_glassbottle" )
}

function ITEM:GetName()
	local name = self.Name

	if self.Foods[ self:GetModel() ] then
		name = self.Foods[ self:GetModel() ]
	end

	return self:GetData( "Name", name )
end

function ITEM:GetDescription()
	return self:GetData( "Description", string.format( self.Description, self:GetData( "Nutrition", 1 ) ) )
end

function ITEM:Use( pl )
	local energy = pl:getDarkRPVar( "Energy" ) + self:GetData( "Nutrition", 1 )
	pl:setSelfDarkRPVar( "Energy", math.Clamp( energy, 0, 100 ) )

	umsg.Start( "AteFoodIcon", pl ) umsg.End()

	pl:EmitSound( "npc/barnacle/barnacle_crunch2.wav" )

	return self:TakeOne()
end

function ITEM:SaveData( ent )
	self:SetData( "Owner", ent:Getowning_ent() )
	self:SetData( "Nutrition", ent.FoodEnergy )
	self:SetModel( ent:GetModel() )
end

function ITEM:LoadData( ent )
	ent:Setowning_ent( self:GetData( "Owner" ) )
	ent:SetModel( self:GetModel() )
	ent.FoodEnergy = self:GetData( "Nutrition" )

	-- One day fptje is gonna have some feces mailed to his house or something, christ
	for k, v in ipairs( FoodItems ) do
		if v.model == self:GetModel() then
			ent.foodItem = v
			break
		end
	end
end
]=])
A("addons/opti_gms_itemstore/lua/","itemstore/items/spawned_money.lua",[=[
ITEM.Name = itemstore.Translate( "money_name" )
ITEM.Description = itemstore.Translate( "money_desc" )
ITEM.Model = "models/props/cs_assault/money.mdl"
ITEM.HighlightColor = itemstore.config.HighlightColours.Money
ITEM.Base = "base_darkrp"
ITEM.Stackable = true
ITEM.DropStack = true
ITEM.MaxStack = math.huge

function ITEM:FormatAmount()
	return GAMEMODE.Config.currency .. self:GetAmount()
end

function ITEM:Use( pl )
	itemstore.gamemodes.GiveMoney( pl, self:GetAmount() )
	return true
end

function ITEM:SaveData( ent )
	self:SetAmount( ent:Getamount() )
end

function ITEM:LoadData( ent )
	ent:Setamount( self:GetAmount() )
end
]=])
A("addons/opti_gms_itemstore/lua/","itemstore/items/spawned_shipment.lua",[=[
ITEM.Name = itemstore.Translate( "shipment_name" )
ITEM.Description = itemstore.Translate( "shipment_desc" )
ITEM.Model = "models/Items/item_item_crate.mdl"
ITEM.HighlightColor = itemstore.config.HighlightColours.Shipments
ITEM.Stackable = true
ITEM.DropStack = true
ITEM.Base = "base_darkrp"

-- Because all of you feel the need to fuck with your shipments on a daily basis.

function ITEM:Initialize()
	if not SERVER then return end
	if not self:GetData( "Class" ) then return end

	local shipment = CustomShipments[ self:GetData( "Contents" ) ]
	if shipment and shipment.entity == self:GetData( "class" ) then return end

	for k, v in ipairs( CustomShipments ) do
		if v.entity == self:GetData( "Class" ) then
			self:SetData( "Contents", k )
			return
		end
	end
end

function ITEM:GetShipmentName()
	local shipment = CustomShipments[ self:GetData( "Contents" ) ]

	if shipment then
		return shipment.name
	else
		return itemstore.Translate( "shipment_invalid" )
	end
end

function ITEM:GetName()
	return self:GetData( "Name", self:GetShipmentName() .. " " .. self.Name )
end

function ITEM:GetDescription()
	return self:GetData( "Description", string.format( self.Description, self:GetShipmentName() ) )
end

function ITEM:CanMerge( item )
	return self.Stackable and self:GetClass() == item:GetClass() and
		self:GetData( "Contents" ) == item:GetData( "Contents" ) and
		self:GetMaxStack() >= ( item:GetAmount() + self:GetAmount() )
end

function ITEM:SaveData( ent )
	self:SetData( "Owner", ent:Getowning_ent() )
	self:SetData( "Contents", ent:Getcontents() )
	self:SetData( "Amount", ent:Getcount() )

	self:SetData( "Class", CustomShipments[ ent:Getcontents() ].entity )

	self:SetData( "Ammo", ent.ammoadd )
	self:SetData( "Clip1", ent.clip1 )
	self:SetData( "Clip2", ent.clip2 )
end

function ITEM:CanPickup( pl, ent )
	return self:GetMaxStack() >= ent:Getcount() and not ent.locked
end

function ITEM:Pickup( pl, con, slot, ent )
	timer.Destroy( ent:EntIndex() .. "crate" )
	--ent.locked = false
	ent.sparking = false
end

-- 76561197987428962

function ITEM:LoadData( ent )
	ent:Setcontents( self:GetData( "Contents" ) )
	ent:Setcount( self:GetData( "Amount" ) )
	ent:Setowning_ent( self:GetData( "Owner" ) )

	ent.ammoadd = self:GetData( "Ammo" )
	ent.clip1 = self:GetData( "Clip1" )
	ent.clip2 = self:GetData( "Clip2" )
end

function ITEM:Use( pl )
	if not CustomShipments[ self:GetData( "Contents" ) ] then return end
	if pl:isArrested() then return end

	local class = CustomShipments[ self:GetData( "Contents" ) ].entity

	local wep_table = weapons.Get( class )
	local ammo, ammo_type

	if wep_table then
		ammo_type = wep_table.Primary.Ammo

		if ammo_type then
			ammo = pl:GetAmmoCount( ammo_type )
		end
	end

	local wep = pl:Give( class )

	if ammo and ammo_type then
		pl:SetAmmo( ammo, ammo_type )
	end

	local weapon_exists = false

	if not IsValid( wep ) then
		wep = pl:GetWeapon( class )
		weapon_exists = IsValid( wep )
	end

	if IsValid( wep ) and wep:IsWeapon() then
		if self:GetData( "Clip1" ) then
			if weapon_exists then
				pl:GiveAmmo( self:GetData( "Clip1" ), wep:GetPrimaryAmmoType() )
			else
				wep:SetClip1( self:GetData( "Clip1" ) )
			end
		end

		if self:GetData( "Clip2" ) then
			if weapon_exists then
				pl:GiveAmmo( self:GetData( "Clip2" ), wep:GetSecondaryAmmoType() )
			else
				wep:SetClip2( self:GetData( "Clip2" ) )
			end
		end

		if self:GetData( "Ammo" ) then
			pl:GiveAmmo( self:GetData( "Ammo" ), wep:GetPrimaryAmmoType() )
		elseif wep.Primary and wep.Primary.DefaultClip then
			pl:GiveAmmo( wep.Primary.DefaultClip, wep:GetPrimaryAmmoType() )
		end
	end

	return self:TakeOne()
end
]=])
A("addons/opti_gms_itemstore/lua/","itemstore/items/spawned_weapon.lua",[=[
ITEM.Name = itemstore.Translate( "weapon_name" )
ITEM.Description = itemstore.Translate( "weapon_desc" )
ITEM.Model = "models/weapons/w_pistol.mdl"
ITEM.HighlightColor = itemstore.config.HighlightColours.Weapons
ITEM.Base = "base_darkrp"
ITEM.Stackable = true

ITEM.Weapons = {
	weapon_physgun = itemstore.Translate( "weapon_physgun" ),
	weapon_physcannon = itemstore.Translate( "weapon_physcannon" ),
	weapon_crowbar = itemstore.Translate( "weapon_crowbar" ),
	weapon_stunstick = itemstore.Translate( "weapon_stunstick" ),
	weapon_pistol = itemstore.Translate( "weapon_pistol" ),
	weapon_357 = itemstore.Translate( "weapon_357" ),
	weapon_smg1 = itemstore.Translate( "weapon_smg1" ),
	weapon_ar2 = itemstore.Translate( "weapon_ar2" ),
	weapon_annabelle = itemstore.Translate( "weapon_annabelle" ),
	weapon_shotgun = itemstore.Translate( "weapon_shotgun" ),
	weapon_crossbow = itemstore.Translate( "weapon_crossbow" ),
	weapon_frag = itemstore.Translate( "weapon_frag" ),
	weapon_rpg = itemstore.Translate( "weapon_rpg" ),
	weapon_slam = itemstore.Translate( "weapon_slam" ),
	weapon_bugbait = itemstore.Translate( "weapon_bugbait" )
}

-- SUNSET PERF 22/12/2026 : weapons.Get recopie toute l'arme et ses bases (TFA) a chaque
-- appel ; GetStored suffit pour savoir si elle existe, et PrintName se lit en
-- remontant les bases (meme heritage que weapons.Get).
local function PrintNameOf( class )
	local seen = {}

	while class and not seen[ class ] do
		local wep = weapons.GetStored( class )
		if not wep then return end
		if wep.PrintName ~= nil then return wep.PrintName end

		seen[ class ] = true
		class = wep.Base or "weapon_base"
	end
end

function ITEM:IsValid()
	return self.Weapons[ self:GetData( "Class" ) ] or weapons.GetStored( self:GetData( "Class" ) )
end

function ITEM:GetWeaponClass( wep )
	return wep.GetWeaponClass and wep:GetWeaponClass() or wep.weaponclass
end

function ITEM:GetName()
	local name = self.Name

	if self.Weapons[ self:GetData( "Class" ) ] then
		name = self.Weapons[ self:GetData( "Class"  ) ]
	end

	local print_name = PrintNameOf( self:GetData( "Class" ) )
	if print_name then
		name = print_name
	end

	return self:GetData( "Name", name )
end

function ITEM:GetDescription()
	local desc = self.Description

	local clip = self:GetData( "Clip1", 0 )
	local reserve = self:GetData( "Ammo", 0 )

	return self:GetData( "Description", string.format( desc, clip, reserve ) )
end

function ITEM:CanPickup( pl, ent )
	if self.MaxStack < ent:Getamount() then return false end
	if ent.PlayerUse then return false end
	if not weapons.GetStored( self:GetData( "Class" ) ) and
		not self.Weapons[ self:GetData( "Class" ) ] then return false end
	if itemstore.config.DisabledItems[ self:GetData( "Class" ) ] then return false end

	return true
end

function ITEM:CanMerge( item )
	return self.Stackable and item:GetClass() == self:GetClass() and
		item:GetData( "Class" ) == self:GetData( "Class" ) and
		self.MaxStack >= self:GetAmount() + item:GetAmount()
end

function ITEM:Merge( item )
	self:SetAmount( self:GetAmount() + item:GetAmount() )

	self:SetData( "Clip2", item:GetData( "Clip2", 0 ) + self:GetData( "Clip2", 0 ) )
	self:SetData( "Ammo", item:GetData( "Ammo", 0 ) + self:GetData( "Ammo", 0 )
		+ item:GetData( "Clip1", 0 ) )
end

-- 76561197987428962

function ITEM:Split( amount )
	self:SetAmount( self:GetAmount() - amount )

	local item = self:Copy()
	item:SetAmount( amount )

	self:SetData( "Clip1", 0 )
	self:SetData( "Clip2", 0 )
	self:SetData( "Ammo", 0 )

	return item
end

function ITEM:SaveData( ent )
	self:SetData( "Class", self:GetWeaponClass( ent ) )
	self:SetData( "Amount", ent:Getamount() )
	self:SetData( "Model", ent:GetModel() )

	if ent.clip1 then self:SetData( "Clip1", ent.clip1 ) end
	if ent.clip2 then self:SetData( "Clip2", ent.clip2 ) end

	local reserve = 0
	if ent.clip1 and ent:Getamount() > 1 then
		reserve = reserve + ent.clip1 * ( ent:Getamount() - 1 )
	end

	if ent.ammoadd then
		reserve = reserve + ent.ammoadd * ent:Getamount()
	end

	self:SetData( "Ammo", reserve )
end

function ITEM:LoadData( ent )
	ent:SetModel( self:GetData( "Model" ) )
	ent:Setamount( 1 )

	if ent.GetWeaponClass then
		ent:SetWeaponClass( self:GetData( "Class" ) )
	else
		ent.weaponclass = self:GetData( "Class" )
	end

	ent.clip1 = math.floor( self:GetData( "Clip1", 0 ) / ent:Getamount() )
	ent.clip2 = math.floor( self:GetData( "Clip2", 0 ) / ent:Getamount() )
	ent.ammoadd = math.floor( self:GetData( "Ammo", 0 ) / ent:Getamount() )

	self:SetData( "Clip1", 0 )
	self:SetData( "Clip2", 0 )
	self:SetData( "Ammo", 0 )

	function ent:Initialize()
		self:PhysicsInit( SOLID_VPHYSICS )
		self:SetMoveType( MOVETYPE_VPHYSICS )
		self:SetSolid( SOLID_VPHYSICS )
		self:SetUseType( SIMPLE_USE )
		self:GetPhysicsObject():Wake()

		self:SetCollisionGroup( COLLISION_GROUP_INTERACTIVE_DEBRIS )
	end
end

local hl2_ammo = {
	weapon_pistol = 3,
	weapon_357 = 5,
	weapon_smg1 = 4,
	weapon_ar2 = 1,
	weapon_annabelle = 7,
	weapon_shotgun = 7,
	weapon_crossbow = 6,
	weapon_frag = 10,
	weapon_rpg = 8,
}

function ITEM:Use( pl )
	if pl:isArrested() then return false end

	local class = self:GetData( "Class" )

	if not self.Weapons[ class ] and
		not weapons.Get( class ) then return false end

	-- taken from darkrp. may or may not work.
    if GAMEMODE.Config.license and not pl:getDarkRPVar("HasGunlicense") and not pl.RPLicenseSpawn then
        if not GAMEMODE.NoLicense[string.lower(class)] then
            return false
        end
    end

	local has_weapon = pl:HasWeapon( class )

	local wep_table = weapons.Get( class )
	local ammo, ammo_type

	if wep_table then
		ammo_type = wep_table.Primary.Ammo
	else
		ammo_type = hl2_ammo[ class ]
	end

	if ammo_type then
		ammo = pl:GetAmmoCount( ammo_type )
	end

	pl:Give( class )

	if ammo and ammo_type then
		pl:SetAmmo( ammo, ammo_type )
	end
	
	local wep = pl:GetWeapon( class )

	-- make sure we actually gave the weapon before we start deducting stuff
	if not IsValid( wep ) then return end

	if self:GetData( "Clip1" ) then
		if has_weapon then
			pl:GiveAmmo( self:GetData( "Clip1" ), wep:GetPrimaryAmmoType() )
		else
			wep:SetClip1( self:GetData( "Clip1" ) )
		end
	end

	if self:GetData( "Clip2" ) then
		if has_weapon then
			pl:GiveAmmo( self:GetData( "Clip2" ), wep:GetSecondaryAmmoType() )
		else
			wep:SetClip2( self:GetData( "Clip2" ) )
		end
	end

	self:SetData( "Clip1", 0 )
	self:SetData( "Clip2", 0 )

	if itemstore.config.SplitWeaponAmmo then
		if self:GetData( "Ammo" ) then
			local reserve = self:GetData( "Ammo" )
			local amount = self:GetAmount()

			local ammo = math.min( math.ceil( reserve / amount ), reserve )

			pl:GiveAmmo( ammo, wep:GetPrimaryAmmoType() )
			self:SetData( "Ammo", reserve - ammo )
		end
	else
		pl:GiveAmmo( self:GetData( "Ammo", 0 ), wep:GetPrimaryAmmoType() )
		self:SetData( "Ammo", 0 )
	end

	return self:TakeOne()
end
]=])
A("addons/opti_gms_itemstore/lua/","itemstore/language.lua",[=[
itemstore.Language = {}

LANGUAGE = {}
include( "languages/" .. itemstore.config.Language .. ".lua" )
if SERVER then AddCSLuaFile( "languages/" .. itemstore.config.Language .. ".lua" ) end
itemstore.Language = LANGUAGE
LANGUAGE = nil

assert( itemstore.Language, "[ItemStore] Language not found" )

function itemstore.Translate( trans, ... )
	return string.format( itemstore.Language[ trans ] or trans, ... )
end]=])
A("addons/opti_gms_itemstore/lua/","itemstore/languages/fr.lua",[=[
-- ATTN: Be extremely careful when translating this file.
-- All of the %s, %d, etc variables must be retained when translating.

-- Thank you so much max360! All credits for this french translation go to him.
-- http://steamcommunity.com/profiles/76561197990386123

-- Generic stuff
LANGUAGE.ok = "OK"
LANGUAGE.cancel = "Annuler"
LANGUAGE.not_permitted = "Il ne vous est pas permis de réaliser cette action."
LANGUAGE.file_not_found = "Fichier non trouvé"
LANGUAGE.player_not_found = "Joueur non trouvé"
LANGUAGE.invalid_data = "Données invalides"
LANGUAGE.invalid_args = "Arguments invalides"
LANGUAGE.cant_fit = "Vous ne pouvez pas faire rentrer ça dans votre inventaire!"

-- Various inventory lines
LANGUAGE.page = "Page %d"
LANGUAGE.inventory = "Inventaire"
LANGUAGE.bank = "Banque"
LANGUAGE.players_inventory = "Inventaire de %s"
LANGUAGE.players_bank = "Banque de %s"
LANGUAGE.admin_title = "Admin ItemStore"

-- Slot options
LANGUAGE.move = "Déplacer"
LANGUAGE.use = "Utiliser"
LANGUAGE.usewith = "Utiliser avec..."
LANGUAGE.drop = "Lâcher"
LANGUAGE.destroy = "Détruire"
LANGUAGE.destroy_title = "Détruire Item"
LANGUAGE.destroy_confirmation = "Etes-vous sûr de vouloir supprimer cet item? Il ne vous sera pas possible de le récupérer!"
LANGUAGE.merge = "Fusionner"
LANGUAGE.split = "Diviser"
LANGUAGE.split_half = "Moitié (%d)"
LANGUAGE.picked_up = "Vous avez pris un(e) %s."

-- Slot help
LANGUAGE.dragtomove = "Cliquez et faites glisser pour déplacer"
LANGUAGE.mclicktodrop = "Clic du milieu pour lâcher"
LANGUAGE.rclickforoptions = "Clic-droit pour les options"
LANGUAGE.dclicktouse = "Double-clic pour utiliser"

-- Trading
LANGUAGE.ready = "Prêt"
LANGUAGE.not_ready = "Pas prêt"
LANGUAGE.accept = "Accepter"
LANGUAGE.deny = "Refuser"
LANGUAGE.trading_with = "Echange avec %s"
LANGUAGE.trade_request = "Demande d'échange"
LANGUAGE.wants_to_trade = "%s veut échanger"
LANGUAGE.too_far_away = "Vous êtes trop loin pour initier un échange."
LANGUAGE.trading_cooldown = "Vous devez attendre un peu avant de pouvoir échanger de nouveau."
LANGUAGE.trade_failed = "L'échange a échoué. Soit vous soit votre partenaire a essayé de donner plus d'argent qu'il n'en avait!"

-- Items

LANGUAGE.drug_name = "Drogues"
LANGUAGE.drug_desc = "Meeeeeeeeec."

LANGUAGE.druglab_name = "Labo à drogue"
LANGUAGE.druglab_desc = "Ne laissez pas la PC le voir!"

LANGUAGE.food_name = "Nourriture"
LANGUAGE.food_desc = "Miam.\n\nValeur nutritionnelle: %%d"
LANGUAGE.microwavefood_desc = "Miam."

LANGUAGE.food_melon = "Melon"
LANGUAGE.food_orange = "Orange"
LANGUAGE.food_bananas = "Grappe de bananes"
LANGUAGE.food_banana = "Banane"
LANGUAGE.food_glassbottle = "Bouteille en verre"
LANGUAGE.food_soda = "Cannette de soda"
LANGUAGE.food_milk = "Lait"
LANGUAGE.food_beer = "Bière"
LANGUAGE.food_twolitresoda = "Soda 2 Litre"
LANGUAGE.food_onelitresoda = "Soda 1 Litre"

LANGUAGE.gunlab_name = "Labo à armes"
LANGUAGE.gunlab_desc = "Un labo qui fabrique des armes. TOH."

LANGUAGE.microwave_name = "Micro-ondes"
LANGUAGE.microwave_desc = "Pourquoi ça brûle toujours sur l'extérieur et reste froid au milieu!?"

LANGUAGE.moneyprinter_name = "Imprimante à argent"
LANGUAGE.moneyprinter_desc = "Dealez cet argent comptant"

LANGUAGE.ammo_name = "Munitions"
LANGUAGE.ammo_desc = "Les choses que vous tirez hors du pistolet."

LANGUAGE.money_name = "Argent"
LANGUAGE.money_desc = "Lods of emone."

LANGUAGE.shipment_name = "Colis"
LANGUAGE.shipment_desc = "Un colis d'armes.\n\nContenu: %%s"
LANGUAGE.shipment_invalid = "ERREUR: Colis invalide. Supprimez cet item!"

LANGUAGE.weapon_name = "Arme"
LANGUAGE.weapon_desc = "Une arme équipable.\nMunitions dans le chargeur: %%d\nMunitions en réserve: %%d"
LANGUAGE.weapon_physgun = "Physgun"
LANGUAGE.weapon_physcannon = "Gravity Gun"
LANGUAGE.weapon_crowbar = "Pied de biche"
LANGUAGE.weapon_stunstick = "Matraque"
LANGUAGE.weapon_pistol = "Pistolet"
LANGUAGE.weapon_357 = "357"
LANGUAGE.weapon_smg1 = "SMG1"
LANGUAGE.weapon_ar2 = "AR2"
LANGUAGE.weapon_annabelle = "Annabelle"
LANGUAGE.weapon_shotgun = "Fusil à pompe"
LANGUAGE.weapon_crossbow = "Arbalette"
LANGUAGE.weapon_frag = "Grenade à fragmentation"
LANGUAGE.weapon_rpg = "RPG"
LANGUAGE.weapon_slam = "S.L.A.M."
LANGUAGE.weapon_bugbait = "Appât à insectes"]=])
A("addons/opti_gms_itemstore/lua/","itemstore/shared.lua",[=[
itemstore.Version = "3.0"
itemstore.About = string.format( [[ItemStore v%s

Authored solely by UselessGhost
http://steamcommunity.com/id/uselessghost
]], itemstore.Version )

MsgC( color_white, "ItemStore", Color( 100, 200, 255 ), " ", itemstore.Version, " ", Color( 200, 200, 200 ), "coded by ", Color( 255, 150, 150 ), "UselessGhost", "\n" )

concommand.Add( "itemstore_about", function()
	MsgC( color_white, itemstore.About )
end )

function itemstore.Log( msg, ... )
	local original = msg
	local params = { ... }

	for k, v in ipairs( params ) do
		local value = tostring( v )

		if IsEntity( v ) then
			if IsValid( v ) then
				if v:IsPlayer() then
					value = v:Name() .. " (" .. v:SteamID() ..")"
				else
					value = v:GetClass()
				end
			else
				value = "(NULL entity)"
			end
		elseif isvector( v ) then
			value = string.format( "{%f, %f, %f}", v.x, v.y, v.z )
		elseif istable( v ) and v.ItemStore then
			value = v:GetName() .. " (" .. v:GetClass() .. ")"
		end

		msg = string.Replace( msg, "{" .. k .. "}", value )
	end

	if itemstore.config.PrintLog then print( msg ) end
	hook.Call( "ItemStoreLog", GAMEMODE, msg, original, ... )
end

itemstore.config = {}

function itemstore.config.Verify( setting, correct_type )
	if type( itemstore.config[ setting ] ) ~= correct_type then
		error( string.format( "[ItemStore] Configuration error: %s is %s, should be %s.", setting, var_type, correct_type ) )
		return false
	end

	return true
end

local status, err = pcall( function()
	include( "itemstore/config.lua" )

	itemstore.config.Verify( "Skin", "string" )
	itemstore.config.Verify( "PickupsGotoBank", "boolean" )
	itemstore.config.Verify( "InvholsterTakesAmmo", "boolean" )
	itemstore.config.Verify( "MaxStack", "number" )
	itemstore.config.Verify( "GamemodeProvider", "string" )
	itemstore.config.Verify( "LimitToJobs", "table" )
	itemstore.config.Verify( "HighlightColours", "table" )
	itemstore.config.Verify( "TradeDistance", "number" )
	itemstore.config.Verify( "MigrateOldData", "boolean" )
	itemstore.config.Verify( "DeathLoot", "boolean" )
	itemstore.config.Verify( "SplitWeaponAmmo", "boolean" )
	itemstore.config.Verify( "TradingEnabled", "boolean" )
	itemstore.config.Verify( "PickupDistance", "number" )
	itemstore.config.Verify( "InventorySizes", "table" )
	itemstore.config.Verify( "BankSizes", "table" )
	itemstore.config.Verify( "AntiDupe", "boolean" )
	itemstore.config.Verify( "SaveOnWrite", "boolean" )
	itemstore.config.Verify( "ContextInventoryPosition", "string" )
	itemstore.config.Verify( "EnableInvholster", "boolean" )
	itemstore.config.Verify( "SaveInterval", "number" )
	itemstore.config.Verify( "ContextInventory", "boolean" )
	itemstore.config.Verify( "DropDistance", "number" )
	itemstore.config.Verify( "TradeCooldown", "number" )
	itemstore.config.Verify( "Colours", "table" )
	itemstore.config.Verify( "DeathLootTimeout", "number" )
	itemstore.config.Verify( "DisabledItems", "table" )
	itemstore.config.Verify( "InvholsterDisabled", "table" )
	itemstore.config.Verify( "HighlightStyle", "string" )
	itemstore.config.Verify( "DataProvider", "string" )
	itemstore.config.Verify( "CustomItems", "table" )
	itemstore.config.Verify( "Verify", "function" )
	itemstore.config.Verify( "IgnoreOwner", "boolean" )
	itemstore.config.Verify( "ChatCommandPrefix", "string" )
	itemstore.config.Verify( "PickupKey", "number" )
	itemstore.config.Verify( "BoxBreakable", "boolean" )
	itemstore.config.Verify( "BoxHealth", "number" )
	itemstore.config.Verify( "Language", "string" )
	itemstore.config.Verify( "UseNewUI", "boolean" )
	itemstore.config.Verify( "LoadDelay", "number" )
	itemstore.config.Verify( "PrintLog", "boolean" )
	itemstore.config.Verify( "VerboseLogging", "boolean" )
	itemstore.config.Verify( "bLogs", "boolean" )
end )

-- remove this if it's here since the player probably is fiddling with the config
hook.Remove( "HUDPaint", "ItemStoreError" )

if not status then
	local str = "ITEMSTORE CONFIGURATION ERROR:\n"
	str = str .. err .. "\n"
	str = str .. "ITEMSTORE WILL NOT RUN AND MANY THINGS WILL BE BROKEN.\n"
	str = str .. "THIS IS NOT A PROBLEM WITH ITEMSTORE, YOUR CONFIG FILE HAS AN ERROR IN IT.\n"
	str = str .. "PLEASE INSTALL A FRESH COPY OF ITEMSTORE OR FIX THE ERROR IN YOUR CONFIG.\n"
	str = str .. "SEE YOUR SERVER CONSOLE FOR MORE DETAILS."

	MsgC( Color( 255, 0, 0 ), str, "\n" )

	if CLIENT then
		hook.Add( "HUDPaint", "ItemStoreError", function()
			for k, v in ipairs( string.Explode( "\n", str ) ) do
				draw.SimpleText( v, "Trebuchet24", ScrW() / 2, ScrH() / 2 + ( k * 24 ), Color( 255, 0, 0 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
			end
		end )
	end
end

include( "language.lua" )
include( "gamemodes.lua" )
include( "items.lua" )
include( "containers.lua" )
include( "trading.lua" )
include( "admin.lua" )

local _, dirs = file.Find( "itemstore/modules/*", "LUA" )
for _, mod in ipairs( dirs ) do
	MsgC( color_white, string.format( "Loading ItemStore module: %s\n", mod ) )

	local path = "itemstore/modules/" .. mod

	for _, filename in ipairs( file.Find( path .. "/*.lua", "LUA" ) ) do
		if not string.match( filename, "^sv_.+%.lua$" ) then
			AddCSLuaFile( path .. "/" .. filename )
		end
	end

	local sv_init = path .. "/sv_init.lua"
	local cl_init = path .. "/cl_init.lua"
	local shared = path .. "/shared.lua"

	if file.Exists( shared, "LUA" ) then
		include( shared )
	end

	if SERVER and file.Exists( sv_init, "LUA" ) then
		include( sv_init )
	end

	if CLIENT and file.Exists( cl_init, "LUA" ) then
		include( cl_init )
	end
end

local teams = nil
local meta = FindMetaTable( "Player" )

function meta:CanUseInventory()
	if SERVER and ( not self.Inventory or not self.Bank ) then return end
	
	if self:IsAdmin() then return true end -- always allow admins to access their inventories
	if not self:Alive() then return false end -- using your inventory while dead can be a bit exploitable

	if #itemstore.config.LimitToJobs > 0 then
		-- process this into an associative table for faster lookups
		if not teams then
			teams = {}

			for k, v in ipairs( itemstore.config.LimitToJobs ) do
				teams[ v ] = true
			end
		end

		if teams[ self:Team() ] ~= true then
			return false
		end
	end

	return true
end]=])
A("addons/opti_gms_itemstore/lua/","itemstore/skins/flat.lua",[=[
local SKIN = {}

SKIN.GradientUp = Material( "gui/gradient_up" )
SKIN.GradientDown = Material( "gui/gradient_down" )
SKIN.Blur = Material( "pp/blurscreen" )

function SKIN:PaintFrame( panel, w, h )
	self.Blur:SetFloat( "$blur", 8 )
	self.Blur:Recompute()
	render.UpdateScreenEffectTexture()

	local x, y = panel:LocalToScreen( 0, 0 )

	surface.SetDrawColor( 255, 255, 255 )
	surface.SetMaterial( self.Blur )
	surface.DrawTexturedRect( x * -1, y * -1, ScrW(), ScrH() )

	surface.SetDrawColor( Color( 30, 30, 30, 200 ) )
	surface.DrawRect( 0, 22, w, h - 22 )

	surface.SetDrawColor( Color( 44, 62, 80 ) )
	surface.DrawRect( 0, 0, w, 22 )
end

function SKIN:PaintButton( panel, w, h )
	surface.SetDrawColor( Color( 200, 200, 200 ) )
	surface.DrawRect( 0, 0, w, h )

	if not panel.Disabled then
		surface.SetMaterial( panel.Depressed and self.GradientUp or self.GradientDown )
		surface.SetDrawColor( panel.Hovered and Color( 240, 240, 240 ) or Color( 230, 230, 230 ) )
		surface.DrawTexturedRect( 0, 0, w, h )
	end

	surface.SetDrawColor( Color( 0, 0, 0, 150 ) )
	surface.DrawOutlinedRect( 0, 0, w, h )
end

function SKIN:PaintTab( panel, w, h )
	if panel:IsActive() then
		draw.RoundedBoxEx( 2, 2, 0, w - 5, h - 8, Color( 0, 0, 0, 200 ),
			true, true, false, false )
	else
		draw.RoundedBoxEx( 2, 2, 0, w - 5, h, Color( 0, 0, 0, 150 ),
			true, true, false, false )
	end
end

function SKIN:PaintPropertySheet( panel, w, h )
	surface.SetDrawColor( Color( 0, 0, 0, 200 ) )
	surface.DrawRect( 0, 20, w, h )
end

function SKIN:PaintCategoryList( panel, w, h )
end

function SKIN:PaintCollapsibleCategory( panel, w, h )
	surface.SetDrawColor( Color( 0, 0, 0, 150 ) )
	surface.DrawRect( 0, 0, w, 20 )

	surface.SetDrawColor( Color( 0, 0, 0, 150 ) )
	surface.DrawRect( 0, 0, w, h )
end

function SKIN:PaintWindowCloseButton( panel, w, h )
	local col = Color( 0, 0, 0, 50 )

	if not panel:GetDisabled() and panel.Hovered then
		if panel:IsDown() then
			col = Color( 192, 57, 43 )
		else
			col = Color( 231, 76, 60 )
		end
	end

	draw.RoundedBoxEx( 4, 0, 2, w, 18, col, true, true, true, true )
	draw.SimpleText( "r", "Marlett", w / 2, 11, color_white,
		TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
end

function SKIN:PaintWindowMaximizeButton( panel, w, h )
	if panel:GetDisabled() then return end

	local col = Color( 0, 0, 0, 50 )

	if panel.Hovered then
		if panel:IsDown() then
			col = Color( 41, 128, 185 )
		else
			col = Color( 52, 152, 219 )
		end
	end

	draw.RoundedBoxEx( 4, 0, 2, w, 18, col, false, false, false, false )
	draw.SimpleText( "1", "Marlett", w / 2, 11, color_white,
		TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
end

function SKIN:PaintWindowMinimizeButton( panel, w, h )
	if true then return end

	local col = Color( 0, 0, 0, 50 )

	if panel.Hovered then
		if panel:IsDown() then
			col = Color( 41, 128, 185 )
		else
			col = Color( 52, 152, 219 )
		end
	end

	draw.RoundedBoxEx( 4, 0, 2, w, 18, col, true, false, true, false )
	draw.SimpleText( "0", "Marlett", w / 2, 11, color_white,
		TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
end

derma.DefineSkin( "itemstore", "Flat skin for ItemStore", SKIN )
]=])
A("addons/opti_gms_itemstore/lua/","itemstore/trading.lua",[=[
itemstore.trading = {}

local Trade = {}

function Trade:GetSide( pl )
	if self.Right.Player == pl then
		return self.Right
	elseif self.Left.Player == pl then
		return self.Left
	end
end

function Trade:SetMoneyOffer( pl, offer )
	local side = self:GetSide( pl )

	if side then
		side.Money = math.Clamp( offer, 0, itemstore.gamemodes.GetMoney( pl ) )

		if SERVER then
			self:Sync()
		end
	end
end

function Trade:GetMoneyOffer( pl )
	local side = self:GetSide( pl )

	if side then
		return side.Money
	end
end

function Trade:SetReady( pl, ready )
	local side = self:GetSide( pl )

	if side then
		side.Ready = ready
		
		if SERVER then
			self:Sync()
		end
	end
end

function Trade:GetReady( pl )
	local side = self:GetSide( pl )

	if side then
		return side.Ready
	end
end

function Trade:IsReady()
	return self.Left.Ready and self.Right.Ready
end


if SERVER then
	util.AddNetworkString( "ItemStoreTrade" )
	function Trade:Sync()
		net.Start( "ItemStoreTrade" )
			net.WriteEntity( self.Left.Player )
			net.WriteUInt( self.Left.Money, 32 )
			net.WriteUInt( self.Left.Container:GetID(), 32 )
			net.WriteBit( self.Left.Ready )

			net.WriteEntity( self.Right.Player )
			net.WriteUInt( self.Right.Money, 32 )
			net.WriteUInt( self.Right.Container:GetID(), 32 )
			net.WriteBit( self.Right.Ready )
		net.Send( { self.Left.Player, self.Right.Player } )
	end

	util.AddNetworkString( "ItemStoreCloseTrade" )
	function Trade:Close()
		if IsValid( self.Left.Player ) then
			for k, v in pairs( self.Left.Container:GetItems() ) do
				self.Left.Player.Inventory:AddItem( v )
			end			
		end

		itemstore.containers.Remove( self.Left.Container:GetID() )

		if IsValid( self.Right.Player ) then
			for k, v in pairs( self.Right.Container:GetItems() ) do
				self.Right.Player.Inventory:AddItem( v )
			end
		end

		itemstore.containers.Remove( self.Right.Container:GetID() )

		self.Left.Player.Trade = nil
		self.Right.Player.Trade = nil

		net.Start( "ItemStoreCloseTrade" )
		net.Send( { self.Left.Player, self.Right.Player } )
	end

	function Trade:Accept()
		if not self:IsReady() then return end

		if IsValid( self.Left.Player ) and IsValid( self.Right.Player ) then
			local leftmoney = itemstore.gamemodes.GetMoney( self.Left.Player )
			local rightmoney = itemstore.gamemodes.GetMoney( self.Right.Player )

			if leftmoney >= self.Left.Money and rightmoney >= self.Right.Money then
				for k, v in pairs( self.Left.Container:GetItems() ) do
					self.Left.Container:SetItem( k, nil )
					self.Right.Player.Inventory:AddItem( v )
				end

				for k, v in pairs( self.Right.Container:GetItems() ) do
					self.Right.Container:SetItem( k, nil )
					self.Left.Player.Inventory:AddItem( v )
				end

				itemstore.gamemodes.GiveMoney( self.Left.Player, -self.Left.Money )
				itemstore.gamemodes.GiveMoney( self.Left.Player, self.Right.Money )

				itemstore.gamemodes.GiveMoney( self.Right.Player, self.Left.Money )
				itemstore.gamemodes.GiveMoney( self.Right.Player, -self.Right.Money )
			else
				self.Left.Player:ChatPrint( itemstore.Translate( "trade_failed" ) )
				self.Right.Player:ChatPrint( itemstore.Translate( "trade_failed" ) )
			end
		end

		self:Close()
	end

	util.AddNetworkString( "ItemStoreTradeMessage" )
	function Trade:Message( pl, message )
		net.Start( "ItemStoreTradeMessage" )
			net.WriteEntity( pl )
			net.WriteString( message )
		net.Send( { self.Left.Player, self.Right.Player } )
	end
else
	function Trade:SendMessage( message )
		net.Start( "ItemStoreTradeMessage" )
			net.WriteString( message )
		net.SendToServer()
	end
end

function itemstore.Trade( left, right, con_left, con_right )
	local trade = {
		Left = {
			Player = left,
			Money = 0,
			Container = con_left or itemstore.Container( 4, 3, 1 ),
			Ready = false
		},

		Right = {
			Player = right,
			Money = 0,
			Container = con_right or itemstore.Container( 4, 3, 1 ),
			Ready = false
		}
	}

	setmetatable( trade, { __index = Trade } )

	left.Trade = trade
	right.Trade = trade

	if SERVER then
		trade.Left.Container:SetPermissions( left, true, true )
		trade.Left.Container:SetPermissions( right, true, false )

		trade.Left.Container:AddCallback( "set", function( slot, item )
			trade:SetReady( trade.Left.Player, false )
			trade:SetReady( trade.Right.Player, false )
		end )

		trade.Left.Container:Sync()

		trade.Right.Container:SetPermissions( left, true, false )
		trade.Right.Container:SetPermissions( right, true, true )

		trade.Right.Container:AddCallback( "set", function( slot, item )
			trade:SetReady( trade.Left.Player, false )
			trade:SetReady( trade.Right.Player, false )
		end )

		trade.Right.Container:Sync()		

		trade:Sync()
	end

	return trade
end

if SERVER then
	--[[
	util.AddNetworkString( "ItemStoreStartTrade" )
	net.Receive( "ItemStoreStartTrade", function( len, pl )
		local partner = net.ReadEntity()

		if not  IsValid( partner ) or not partner:IsPlayer() then
			itemstore.Trade( pl, partner )
		end
	end )
	]]

	-- Throttle the high-frequency trade messages so a malicious client can't
	-- flood the other trader (or the server) by spamming them. A human entering
	-- a money amount, toggling ready or chatting never exceeds this rate.
	local TRADE_TIMEOUT = 0.1
	local function trade_throttled( pl )
		if pl.ItemStoreTradeTimeout and pl.ItemStoreTradeTimeout > CurTime() then
			return true
		end

		pl.ItemStoreTradeTimeout = CurTime() + TRADE_TIMEOUT
		return false
	end

	util.AddNetworkString( "ItemStoreReadyTrade" )
	net.Receive( "ItemStoreReadyTrade", function( len, pl )
		if trade_throttled( pl ) then return end

		if pl.Trade then
			pl.Trade:SetReady( pl, net.ReadBit() == 1 )
		end
	end )

	util.AddNetworkString( "ItemStoreAcceptTrade" )
	net.Receive( "ItemStoreAcceptTrade", function( len, pl )
		if pl.Trade then
			pl.Trade:Accept()
		end
	end )

	util.AddNetworkString( "ItemStoreCloseTrade" )
	net.Receive( "ItemStoreCloseTrade", function( len, pl )
		if pl.Trade then
			pl.Trade:Close()
		end
	end )

	util.AddNetworkString( "ItemStoreTradeMoney" )
	net.Receive( "ItemStoreTradeMoney", function( len, pl )
		if trade_throttled( pl ) then return end

		if pl.Trade then
			pl.Trade:SetMoneyOffer( pl, net.ReadUInt( 32 ) )
		end
	end )

	util.AddNetworkString( "ItemStoreTradeMessage" )
	net.Receive( "ItemStoreTradeMessage", function( len, pl )
		if trade_throttled( pl ) then return end

		if pl.Trade then
			-- Cap the length so it can't be used as a network amplification flood.
			pl.Trade:Message( pl, string.sub( net.ReadString(), 1, 255 ) )
		end
	end )
else
	itemstore.trading.Panel = nil

	net.Receive( "ItemStoreTrade", function()
		left_pl = net.ReadEntity()
		left_money = net.ReadUInt( 32 )
		left_con = itemstore.containers.Get( net.ReadUInt( 32 ) )
		left_ready = net.ReadBit() == 1

		right_pl = net.ReadEntity()
		right_money = net.ReadUInt( 32 )
		right_con = itemstore.containers.Get( net.ReadUInt( 32 ) )
		right_ready = net.ReadBit() == 1

		local trade = itemstore.Trade( left_pl, right_pl, left_con, right_con )

		trade.Left.Money = left_money
		trade.Left.Ready = left_ready

		trade.Right.Money = right_money
		trade.Right.Ready = right_ready

		LocalPlayer().Trade = trade

		if not IsValid( itemstore.trading.Panel ) then
			if trade.Left.Player == LocalPlayer() then
				itemstore.trading.Panel = vgui.Create( "ItemStoreTrade" )
				itemstore.trading.Panel:Center()
				itemstore.trading.Panel:MakePopup()
			else
				itemstore.trading.Panel = vgui.Create( "ItemStoreTradeRequest" )
				itemstore.trading.Panel:SetSize( 200, 100 )
				itemstore.trading.Panel:SetPos( ScrW() - itemstore.trading.Panel:GetWide(), 0 )
			end
		end

		itemstore.trading.Panel:Refresh()
	end )

	net.Receive( "ItemStoreCloseTrade", function()
		LocalPlayer().Trade = nil

		if IsValid( itemstore.trading.Panel ) then
			itemstore.trading.Panel:Close()
		end
	end )

	net.Receive( "ItemStoreTradeMessage", function()
		if IsValid( itemstore.trading.Panel ) and itemstore.trading.Panel.ChatMessage then
			itemstore.trading.Panel:ChatMessage( net.ReadEntity(), net.ReadString() )
		end
	end )
end
]=])
A("addons/opti_gms_itemstore/lua/","itemstore/vgui/Admin.lua",[=[
local PANEL = {}

function PANEL:Init()
	self:SetTitle( itemstore.Translate( "admin_title" ) )
	self:SetSkin( "itemstore" )

	self.Scroll = vgui.Create( "DScrollPanel", self )
	self.Scroll:Dock( FILL )

	self.List = vgui.Create( "DListLayout", self.Scroll )
	self.List:Dock( FILL )
	for _, pl in ipairs( player.GetAll() ) do
		local b = self.List:Add( "DButton" )
		b:SetText( pl:Name() )
		b:DockMargin( 0, 0, 0, 2 )

		function b.DoClick()
			local menu = DermaMenu()

			menu:AddOption( itemstore.Translate( "inventory" ), function()
				net.Start( "ItemStoreAdminInventory" )
				 	net.WriteEntity( pl )
				net.SendToServer()
			end )

			menu:AddOption( itemstore.Translate( "bank" ), function()
				net.Start( "ItemStoreAdminBank" )
					net.WriteEntity( pl )
				net.SendToServer()
			end )

			menu:Open()
		end
	end
end

vgui.Register( "ItemStoreAdmin", PANEL, "DFrame" )
]=])
A("addons/opti_gms_itemstore/lua/","itemstore/vgui/Container.lua",[=[
local PANEL = {}

function PANEL:Init()
	self.Pages = {}
	self.Slots = {}

	table.insert( itemstore.containers.Panels, self )
end

function PANEL:SetContainerID( id )
	self.ContainerID = id
	self:Refresh()
end

function PANEL:GetContainerID()
	return self.ContainerID
end

function PANEL:Refresh()
	local id = self:GetContainerID()
	local con = itemstore.containers.Get( id )

	if con then
		for i = 1, con:GetSize() do
			local page_id = con:GetPageFromSlot( i )
			local page = self.Pages[ page_id ]

			if not page then
				page = vgui.Create( "DIconLayout" )
				page:SetSpaceX( 1 )
				page:SetSpaceY( 1 )

				self.Pages[ page_id ] = page

				self:AddSheet( itemstore.Translate( "page", page_id ), page )
			end

			local slot = self.Slots[ i ]

			if not slot then
				slot = page:Add( "ItemStoreNewSlot" )
				slot:SetSize( 40, 40 )
				slot:SetContainerID( self:GetContainerID() )
				slot:SetSlot( i )

				self.Slots[ i ] = slot
			end

			slot:SetItem( con:GetItem( i ) )
			slot:Refresh()
		end
	end

	self:SizeToContents()
end

function PANEL:SizeToContents()
	local id = self:GetContainerID()
	local con = itemstore.containers.Get( id )

	if con then
		local w = con:GetWidth() * 41 + 15
		local h = con:GetHeight() * 41 + 35

		self:SetSize( w, h )
	end
end

vgui.Register( "ItemStoreContainer", PANEL, "DPropertySheet" )
]=])
A("addons/opti_gms_itemstore/lua/","itemstore/vgui/ContainerWindow.lua",[=[
local PANEL = {}

if itemstore.config.UseNewUI then
	function PANEL:Init()
		self:SetSkin( "itemstore" )
	
		self.Container = vgui.Create( "ItemStoreNewContainer", self )
		self.Container:Dock( FILL )
	end
	
	function PANEL:Refresh()
		self.Container:Refresh()
	end
	
	function PANEL:SetContainerID( id )
		self.Container:SetContainerID( id )
	
		local con = itemstore.containers.Get( id )
		if not con then return end
	
		local p = 1
		local sw, sh = 48, 48
		local cw, ch = con:GetWidth(), con:GetHeight()
		local w, h = 10 + ( sw + p ) * cw, 34 + 37 + ( sh + p ) * ch
	
		self:SetSize( w, h )
	end
	
	function PANEL:GetContainerID()
		return self.Container:GetContainerID()
	end
else
	function PANEL:Init()
		self:SetSkin( "itemstore" )

		self.Container = vgui.Create( "ItemStoreContainer", self )
		self.Container:SizeToContents()
	end

	function PANEL:PerformLayout()
		self:SetSize( self.Container:GetWide() + 10, self.Container:GetTall() + 32 )
		self.Container:SetPos( 5, 27 )

		self.BaseClass.PerformLayout( self, self:GetWide(), self:GetTall() )
	end

	function PANEL:Refresh()
		self.Container:Refresh()
	end

	function PANEL:SetContainerID( id )
		self.Container:SetContainerID( id )
	end

	function PANEL:GetContainerID()
		return self.Container:GetContainerID()
	end
end

vgui.Register( "ItemStoreContainerWindow", PANEL, "DFrame" )
]=])
A("addons/opti_gms_itemstore/lua/","itemstore/vgui/ItemTooltip.lua",[=[
DEFINE_BASECLASS( "DListLayout" )

local PANEL = {}

AccessorFunc( PANEL, "ContainerID", "ContainerID", FORCE_NUMBER )
AccessorFunc( PANEL, "Slot", "Slot", FORCE_NUMBER )
AccessorFunc( PANEL, "Item", "Item" )

function PANEL:Init()
	self:SetWide( 200 )
	self:SetDrawOnTop( true )
	self:DockPadding( 5, 5, 5, 5 )
	self:SetSkin( "itemstore" )

	self.Name = self:Add( "DLabel" )
	self.Name:SetFont( "DermaDefaultBold" )
	self.Name:SetWrap( true )

	self.Model = self:Add( "DModelPanel" )
	self.Model:SetSize( 125, 125 )

	self.Description = self:Add( "DLabel" )
	self.Description:SetWrap( true )
end

PANEL.Blur = Material( "pp/blurscreen" )
function PANEL:Paint( w, h )
	self.Blur:SetFloat( "$blur", 2 )
	self.Blur:Recompute()
	render.UpdateScreenEffectTexture()

	local x, y = self:LocalToScreen( 0, 0 )

	surface.SetDrawColor( 255, 255, 255 )
	surface.SetMaterial( self.Blur )
	surface.DrawTexturedRect( x * -1, y * -1, ScrW(), ScrH() )

	surface.SetDrawColor( Color( 30, 30, 30, 200 ) )
	surface.DrawRect( 0, 0, w, h )
end

function PANEL:PerformLayout()
	self.Name:SizeToContents()
	self.Description:SizeToContents()

	BaseClass.PerformLayout( self )
end

function PANEL:Refresh()
	local item = self:GetItem()

	if not item then
		self.Model.Entity:Remove()
		self.Name:SetText( "" )
		self.Description:SetText( "" )

		return
	end

	local name = item:GetName()
	local desc = item:GetDescription() or ""

	if item:GetAmount() > 1 then
		name = name .. " x" .. item:GetAmount()
	end

	if self:GetSlot() then
		desc = desc .. "\n\n" .. itemstore.Translate( "dragtomove" )
		desc = desc .. "\n" .. itemstore.Translate( "mclicktodrop" )
		desc = desc .. "\n" .. itemstore.Translate( "rclickforoptions" )

		if item.Use then
			desc = desc .. "\n" .. itemstore.Translate( "dclicktouse" )
		end
	end

	self.Name:SetText( name )
	self.Name:SizeToContents()

	self.Description:SetText( desc )
	self.Description:SizeToContents()

	self.Model:SetModel( item:GetModel() )

	self.Model.Entity:SetMaterial( item:GetMaterial() )
	self.Model:SetColor( item:GetColor() or color_white )

	min, max = self.Model.Entity:GetRenderBounds()

	self.Model:SetCamPos( Vector( 0.55, 0.55, 0.55 ) * min:Distance( max ) )
	self.Model:SetLookAt( ( min + max ) / 2 )

	self:InvalidateLayout( true )
end

vgui.Register( "ItemStoreTooltip", PANEL, "DListLayout" )
]=])
A("addons/opti_gms_itemstore/lua/","itemstore/vgui/NewContainer.lua",[=[
local PANEL = {}

function PANEL:Init()
    self.Page = 1

	self.Pages = {}
	self.Slots = {}
    self.PageButtons = {}

    self.Toolbar = vgui.Create( "Panel", self )
    self.Toolbar:SetHeight( 32 )
    self.Toolbar:Dock( TOP )
    self.Toolbar:DockMargin( 0, 0, 0, 5 )

    self.SearchClear = vgui.Create( "DButton", self.Toolbar )
    self.SearchClear:Dock( RIGHT )
    self.SearchClear:SetText( "X" )
    self.SearchClear:SetWidth( 32 )

    self.SearchClear.DoClick = function()
        self.Search:SetValue( "" )
        self:DoSearch()
    end

    self.Search = vgui.Create( "DTextEntry", self.Toolbar )
    self.Search:SetWidth( 200 )
    self.Search:Dock( RIGHT )
    self.Search:SetPlaceholderText( "Search..." )

    self.Search.OnChange = function()
        self:DoSearch()
    end

	table.insert( itemstore.containers.Panels, self )
end

function PANEL:GetPage()
    return self.Page
end

function PANEL:SetPage( page )
    self.Page = page

    for k, v in ipairs( self.Pages ) do
        if IsValid( v ) then
            v:SetVisible( k == page )
        end
    end
end

function PANEL:SetContainerID( id )
	self.ContainerID = id
	self:Refresh()
end

function PANEL:GetContainerID()
	return self.ContainerID
end

function PANEL:FadeToPage( page )
    local direction = page > self.Page and 1 or -1

    local current_page = self.Pages[ self.Page ]
    local next_page = self.Pages[ page ]

    if not IsValid( current_page ) or not IsValid( next_page ) then return end
    if current_page == next_page then return end

    --[[
    local x, y = current_page:GetPos()

    current_page:MoveTo( current_page:GetWide() * -direction , y, 0.25, 0, -1, function()
        next_page:SetPos( x + next_page:GetWide() * direction, y )
        self:SetPage( page )
        next_page:MoveTo( x, y, 0.25, 0, -1 )
    end )
    ]]

    current_page:AlphaTo( 0, 0.15, 0, function()
        next_page:SetAlpha( 0 )
        self:SetPage( page )
        next_page:AlphaTo( 255, 0.15, 0 )
    end )
end

function PANEL:Refresh()
	local id = self:GetContainerID()
	local con = itemstore.containers.Get( id )

    if con then
        for i = 1, con:GetPages() do
            if not self.PageButtons[ i ] then
                local button = vgui.Create( "DButton", self.Toolbar )
                button:SetWidth( 32 )
                button:Dock( LEFT )
                button:DockMargin( 0, 0, 5, 0 )
                button:SetText( i )

                button.DoClick = function()
                    self:FadeToPage( i )
                end

                button.DragHoverClick = function()
                    button:DoClick()
                end

                self.PageButtons[ i ] = button
            end
        end

        for i = 1, con:GetSize() do
            local page_id = con:GetPageFromSlot( i )
			local page = self.Pages[ page_id ]

            if not page then
                page = vgui.Create( "Panel", self )
                page:Dock( FILL )
                page:SetVisible( page_id == self:GetPage() )
                --page:SetAlpha( page_id == self:GetPage() and 255 or 0 )

                self.Pages[ page_id ] = page
			end

			local slot = self.Slots[ i ]

            if not slot then
				slot = vgui.Create( "ItemStoreNewSlot", page )
				slot:SetContainerID( self:GetContainerID() )
				slot:SetSlot( i )

                self.Slots[ i ] = slot
            end
            
            slot:SetItem( con:GetItem( i ) )            
			slot:Refresh()
        end
        
        self:DoSearch() 
        self:InvalidateLayout()
	end
end

function PANEL:PerformLayout()
	local id = self:GetContainerID()
    local con = itemstore.containers.Get( id )
    if not con then return end

    local p = 2

    local page = self.Pages[ self:GetPage() ]
    if not IsValid( page ) then return end

    local w, h = page:GetSize()
    local cw, ch = con:GetWidth(), con:GetHeight()

    w = w - ( cw * p ) + p
    h = h - ( ch * p ) + p

    local sw, sh = w / cw, h / ch
    local ox, oy = 0, 0

    if itemstore.config.SquareSlots then
        if sw > sh then
            ox = ( sw - sh ) * cw / 2
            sw = sh
        else
            oy = ( sh - sw ) * ch / 2
            sh = sw
        end
    end

    local slots = page:GetChildren()

    for k, v in ipairs( slots ) do
        local x = ( k - 1 ) % cw 
        local y = math.floor( ( k - 1 ) / cw )

        local calc_x = ox + ( x * sw ) + ( p * x )
        local calc_y = oy + ( y * sh ) + ( p * y )

        v:SetPos( calc_x, calc_y )
        v:SetSize( sw, sh )
    end

    local w, sw = self:GetWide(), self.Search:GetWide()

    if sw * 1.5 > w then
        self.SearchClear:Hide()
        self.Search:Hide()
        self.Search:SetText( "" )
        self:DoSearch()
    else
        self.SearchClear:Show()
        self.Search:Show()
    end
end

function PANEL:DoSearch()
    local search = string.lower( self.Search:GetValue() )

    if search ~= "" then
        for k, v in ipairs( self.Slots ) do
            local item = v:GetItem() 
            
            if item then
                local class = string.lower( item:GetClass() )
                local name = string.lower( item:GetName() )
                local desc = string.lower( item:GetDescription() )

                if string.find( class, search ) or string.find( name, search ) or string.find( desc, search ) then
                    v:SetAlpha( 255 )
                else
                    v:SetAlpha( 50 )
                end
            else
                v:SetAlpha( 50 )
            end
        end
    else
        for k, v in ipairs( self.Slots ) do
            v:SetAlpha( 255 )
        end
    end
end

vgui.Register( "ItemStoreNewContainer", PANEL )

]=])
A("addons/opti_gms_itemstore/lua/","itemstore/vgui/NewContainerWindow.lua",[=[
local PANEL = {}

function PANEL:Init()
	self:SetSkin( "itemstore" )

	self.Container = vgui.Create( "ItemStoreNewContainer", self )
	self.Container:Dock( FILL )
end

function PANEL:Refresh()
	self.Container:Refresh()
end

function PANEL:SetContainerID( id )
	self.Container:SetContainerID( id )

	local con = itemstore.containers.Get( id )
	if not con then return end

	local p = 1
	local sw, sh = 48, 48
	local cw, ch = con:GetWidth(), con:GetHeight()
	local w, h = 10 + ( sw + p ) * cw, 34 + 37 + ( sh + p ) * ch

	self:SetSize( w, h )
end

function PANEL:GetContainerID()
	return self.Container:GetContainerID()
end

vgui.Register( "ItemStoreNewContainerWindow", PANEL, "DFrame" )
]=])
A("addons/opti_gms_itemstore/lua/","itemstore/vgui/NewSlot.lua",[=[
local PANEL = {}

local GradientUp = Material( "gui/gradient_up" )
local GradientDown = Material( "gui/gradient_down" )

AccessorFunc( PANEL, "Item", "Item" )
AccessorFunc( PANEL, "ContainerID", "ContainerID", FORCE_NUMBER )
AccessorFunc( PANEL, "Slot", "Slot", FORCE_NUMBER )

function PANEL:Init()
	self.BaseClass.Init( self )

	self:Droppable( "ItemStore" )
	self:Receiver( "ItemStore", function( receiver, droptable, dropped )
		if not dropped then return end

		local droppable = droptable[ 1 ]
		if droppable == receiver then return end

		local from_con = droppable:GetContainerID()
		local to_con = droppable:GetContainerID()

		if not from_con then return end
		if not to_con then return end

		local from_slot = droppable:GetSlot()
		local to_slot = receiver:GetSlot()

		if not from_slot then return end
		if not to_slot then return end

		local from_item = droppable:GetItem()
		local to_item = receiver:GetItem()

		if from_item and to_item and ( from_item:CanMerge( to_item ) or
			from_item:CanUseWith( to_item ) ) then
			local menu = DermaMenu()

			if from_item:CanUseWith( to_item ) then
				menu:AddOption( itemstore.Translate( "usewith" ), function()
					LocalPlayer():UseItemWith( droppable:GetContainerID(), droppable:GetSlot(),
						receiver:GetContainerID(), receiver:GetSlot() )
				end ):SetIcon( "icon16/wrench_orange.png" )

				menu:AddSpacer()
			end

			menu:AddOption( itemstore.Translate( "move" ), function()
				LocalPlayer():MoveItem( droppable:GetContainerID(), droppable:GetSlot(),
					receiver:GetContainerID(), receiver:GetSlot() )
			end ):SetIcon( "icon16/arrow_switch.png" )

			if from_item:CanMerge( to_item ) then
				menu:AddOption( itemstore.Translate( "merge" ), function()
					LocalPlayer():MergeItem( droppable:GetContainerID(), droppable:GetSlot(),
						receiver:GetContainerID(), receiver:GetSlot() )
				end ):SetIcon( "icon16/arrow_join.png" )
			end

			menu:Open()
		else
			LocalPlayer():MoveItem( droppable:GetContainerID(), droppable:GetSlot(),
				receiver:GetContainerID(), receiver:GetSlot() )
		end
	end )
end

function PANEL:PaintHighlight( w, h )
    if true then return end

	local item = self:GetItem()

	if item and item.HighlightColor then
		local col = Color( item.HighlightColor.r, item.HighlightColor.g, item.HighlightColor.b )
		local bright = Color( col.r * 1.25, col.g * 1.25, col.b * 1.25 )
        local dark = Color( bright.r / 2, bright.g / 2, bright.b / 2 )
        
        local shape = {
            { x = 0, y = 0 },
            { x = w * 0.1, y = 0 },
            { x = 0, y = h * 0.1 }
        }

        draw.NoTexture()
        surface.SetDrawColor( col )
        surface.DrawPoly( shape )
	end
end

PANEL.Vingette = Material( "itemstore/vingette.png" )

-- SUNSET PERF 22/12/2026 : couleurs gardees, plus de Color() par case et par image
local colEmpty = Color( 50, 50, 50, 100 )
local colShade = Color( 0, 0, 0, 125 )
local colDark = Color( 0, 0, 0, 150 )
local colLight = Color( 255, 255, 255, 25 )
local colItem = Color( 0, 0, 0 )

function PANEL:PaintBackground( w, h )
    local item = self:GetItem()

    local col = colEmpty

    if item then
		col = colItem
		col.r, col.g, col.b = item.HighlightColor.r, item.HighlightColor.g, item.HighlightColor.b

		if self:IsDown() then
			col.r = math.min( col.r * 0.75, 255 )
			col.g = math.min( col.g * 0.75, 255 )
			col.b = math.min( col.b * 0.75, 255 )
		elseif self.Hovered then
			col.r = math.min( col.r * 1.25, 255 )
			col.g = math.min( col.g * 1.25, 255 )
			col.b = math.min( col.b * 1.25, 255 )
		end
    end

    surface.SetDrawColor( col )
    surface.DrawRect( 0, 0, w, h ) 

	if item then
		surface.SetMaterial( self.Vingette )
		surface.SetDrawColor( colShade )
		surface.DrawTexturedRect( 0, 0, w, h )
	end
end

PANEL.LabelLerp = 0

surface.CreateFont( "ItemStoreSlotLabel", {
	font = "Montserrat",
	size = 18,
	weight = 500
} )

function PANEL:PaintLabel( w, h )
    if w < 100 or self:IsDragging() then return end

    local item = self:GetItem()
    if not item then return end

    self.LabelLerp = Lerp( FrameTime() * 15, self.LabelLerp, self.Hovered and 1 or -0.1 )

    local lw, lh = w, 32
    local lx, ly = 0, h - ( self.LabelLerp * lh )

    surface.SetDrawColor( colDark )
    surface.DrawRect( lx, ly, lw, lh )
    draw.SimpleTextOutlined(
        item:GetName(),
        "ItemStoreSlotLabel",
        lw / 2, ly + ( lh / 2 ),
        color_white,
        TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER,
        1, color_black
    )
end

surface.CreateFont( "ItemStoreAmount", {
	font = "Montserrat",
	size = 18,
	weight = 500
} )

function PANEL:PaintAmount( w, h )
    local item = self:GetItem()

    if item and item:GetAmount() > 1 then
		draw.SimpleTextOutlined(
            item:FormatAmount(),
            "ItemStoreAmount",
            w - w * 0.05 - 2, h * 0.05 - 2,
            color_white,
            TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP,
            1, color_black
        )
	end
end

function PANEL:PaintBorder( w, h )
    surface.SetDrawColor( colDark )
    surface.DrawOutlinedRect( 0, 0, w, h )

    surface.SetDrawColor( colLight )
    surface.DrawOutlinedRect( 1, 1, w - 2, h - 2 )
end

function PANEL:Paint( w, h )
	self:PaintBackground( w, h )

    self.BaseClass.Paint( self, w, h )
    
    self:PaintHighlight( w, h )
    self:PaintAmount( w, h )

    self:PaintLabel( w, h )
    self:PaintBorder( w, h )
end

function PANEL:Refresh()
	local item = self:GetItem()

	if item then
		-- SUNSET PERF 22/12/2026 : garde le modele 3D s'il n'a pas change (chaque
		-- synchro recreait celui de toutes les cases)
		local model = item:GetModel()

		if not IsValid( self.Entity ) or self.LastModel ~= model then
			self:SetModel( model )
			self.LastModel = model
		end

		self:SetColor( item:GetColor() or color_white )

		if IsValid( self.Entity ) then
			self.Entity:SetMaterial( item:GetMaterial() or "" )

			local min, max = self.Entity:GetRenderBounds()

			self:SetCamPos( Vector( 0.55, 0.55, 0.55 ) * min:Distance( max ) )
			self:SetLookAt( ( min + max ) / 2 )
		end
	else
		-- le modele 3D restait en memoire a chaque case videe
		if IsValid( self.Entity ) then self.Entity:Remove() end
		self.Entity = nil
		self:SetTooltip( nil )
	end
end

function PANEL:DoDoubleClick()
	local con_id = self:GetContainerID()
	local slot = self:GetSlot()
	local item = self:GetItem()

	if not con_id then return end
	if not slot then return end
	if not item then return end
	if not item.Use then return end

	LocalPlayer():UseItem( con_id, slot )
end

function PANEL:DoMiddleClick()
	local con_id = self:GetContainerID()
	local slot = self:GetSlot()
	local item = self:GetItem()

	if not con_id then return end
	if not slot then return end
	if not item then return end

	LocalPlayer():DropItem( con_id, slot )
end

function PANEL:DoRightClick()
	local con_id = self:GetContainerID()
	local slot = self:GetSlot()
	local item = self:GetItem()

	if not con_id then return end
	if not slot then return end
	if not item then return end

	local menu = DermaMenu()

	if item.Use then
		menu:AddOption( itemstore.Translate( "use" ), function()
			LocalPlayer():UseItem( con_id, slot )
		end ):SetIcon( "icon16/wrench.png" )

		menu:AddSpacer()
	end

	menu:AddOption( itemstore.Translate( "drop" ), function()
		LocalPlayer():DropItem( con_id, slot )
	end ):SetIcon( "icon16/arrow_out.png" )

	menu:AddOption( itemstore.Translate( "destroy" ), function()
		Derma_Query( itemstore.Translate( "destroy_confirmation" ), itemstore.Translate( "destroy_title" ), itemstore.Translate( "ok" ), function()
			LocalPlayer():DestroyItem( con_id, slot )
		end, itemstore.Translate( "cancel" ) ):SetSkin( "itemstore" )
	end ):SetIcon( "icon16/delete.png" )

	if item:CanSplit( 1 ) then
		menu:AddSpacer()

		local submenu, entry = menu:AddSubMenu( itemstore.Translate( "split" ) )
		entry:SetIcon( "icon16/arrow_divide.png" )

		local half = math.floor( item:GetAmount() / 2 )

		submenu:AddOption( itemstore.Translate( "split_half", half ), function()
			LocalPlayer():SplitItem( con_id, slot, half )
		end )

		submenu:AddSpacer()

		for _, amount in ipairs( { 1, 2, 5, 10, 25, 50, 100, 250, 1000 } ) do
			if item:CanSplit( amount ) then
				submenu:AddOption( amount, function()
					LocalPlayer():SplitItem( con_id, slot, amount )
				end )
			end
		end

		menu:Open()
	end

	item:Run( "PopulateMenu", menu )

	menu:Open()
end

local Tooltip

function PANEL:CreateTooltip()
	if IsValid( Tooltip ) then
		Tooltip:SetVisible( true )
		return
	end

	Tooltip = vgui.Create( "ItemStoreTooltip" )
	self:UpdateTooltip()
end

function PANEL:UpdateTooltip()
	if not IsValid( Tooltip ) then return end

	Tooltip:SetContainerID( self:GetContainerID() )
	Tooltip:SetSlot( self:GetSlot() )
	Tooltip:SetItem( self:GetItem() )
	Tooltip:Refresh()
end

function PANEL:HideTooltip()
	if IsValid( Tooltip ) then Tooltip:SetVisible( false ) end
end

function PANEL:OnCursorEntered()
	if not self:GetItem() then return end

	self:CreateTooltip()
	self:UpdateTooltip()
end

function PANEL:OnCursorMoved()
	if not IsValid( Tooltip ) then return end

	local x, y = gui.MousePos()
	Tooltip:SetPos( x, y - Tooltip:GetTall() )
end

function PANEL:OnCursorExited()
	self:HideTooltip()
end

vgui.Register( "ItemStoreNewSlot", PANEL, "DModelPanel" )

local blur = Material( "pp/blurscreen" )
local gradient_up = Material( "gui/gradient_up" )
local gradient_down = Material( "gui/gradient_down" )

concommand.Add( "itemstore_test", function()
    local lerp = 0

	-- todo: move this to it's own vgui element
	local frame = vgui.Create( "EditablePanel" )
	frame:DockPadding( 10, ScrH() * 0.1 + 10, 10, ScrH() * 0.1 + 10 )
    frame:SetAlpha( lerp )
    frame:SetSize( ScrW(), ScrH() )
    frame:Center()

    frame.Paint = function( self, w, h )
        lerp = Lerp( FrameTime() * 5, lerp, 1 )
        self:SetAlpha( lerp * 255 )

        blur:SetFloat( "$blur", 4 )
        blur:Recompute()
        render.UpdateScreenEffectTexture()

        surface.SetMaterial( blur )
        surface.SetDrawColor( color_white )
        surface.DrawTexturedRect( 0, 0, w, h )

        surface.SetDrawColor( Color( 255, 255, 255, 25 ) )
        surface.DrawRect( 0, 0, w, h )

        local height = math.floor( ScrH() * 0.35 * lerp )

		surface.SetDrawColor( Color( 0, 0, 0, 225 ) )
		surface.SetMaterial( gradient_down )
		surface.DrawTexturedRect( 0, 0, w, height )
		surface.SetMaterial( gradient_up )
        surface.DrawTexturedRect( 0, h - height, w, height )
    end

    --[[
    local grid = vgui.Create( "DGrid", frame )
    grid:Dock( FILL )
    grid:SetCols( 8 )
    ]]

    --[[
    for i = 1, 80 do
        local slot = vgui.Create( "ItemStoreNewSlot" )
        slot:SetSize( 100, 100 )
        slot:SetItem( item )
        slot:Refresh()

        grid:AddItem( slot )
    end
    ]]

	local model = vgui.Create( "DModelPanel", frame )
	model:Dock( LEFT )
	model:DockMargin( 0, 0, 10, 0 )
	model:SetWidth( ScrW() * 0.25 )
	model:SetModel( "models/player/alyx.mdl" )

    local con = vgui.Create( "ItemStoreNewContainer", frame )
	con:Dock( FILL )
	con:Center()
	con:SetContainerID( LocalPlayer().InventoryID )

    local button = vgui.Create( "DButton", frame )
    button:SetPos( 10, 10 )
    button.DoClick  = function()
        frame:Remove()
    end
    button:SetText( "Close" )

    frame:MakePopup()
end )]=])
A("addons/opti_gms_itemstore/lua/","itemstore/vgui/Slot.lua",[=[
local PANEL = {}

surface.CreateFont( "ItemStoreAmount", {
	font = system.IsLinux() and "DejaVu Sans" or "Tahoma",
	size = 11,
	weight = 500
} )

local GradientUp = Material( "gui/gradient_up" )
local GradientDown = Material( "gui/gradient_down" )

AccessorFunc( PANEL, "Item", "Item" )
AccessorFunc( PANEL, "ContainerID", "ContainerID", FORCE_NUMBER )
AccessorFunc( PANEL, "Slot", "Slot", FORCE_NUMBER )

function PANEL:Init()
	self.BaseClass.Init( self )

	self:Droppable( "ItemStore" )
	self:Receiver( "ItemStore", function( receiver, droptable, dropped )
		local droppable = droptable[ 1 ]

		if not dropped then return end

		local droppable = droptable[ 1 ]

		local from_con = droppable:GetContainerID()
		local to_con = droppable:GetContainerID()

		if not from_con then return end
		if not to_con then return end

		local from_slot = droppable:GetSlot()
		local to_slot = receiver:GetSlot()

		if not from_slot then return end
		if not to_slot then return end

		local from_item = droppable:GetItem()
		local to_item = receiver:GetItem()

		if from_item and to_item and ( from_item:CanMerge( to_item ) or
			from_item:CanUseWith( to_item ) ) then
			local menu = DermaMenu()

			if from_item:CanUseWith( to_item ) then
				menu:AddOption( itemstore.Translate( "usewith" ), function()
					LocalPlayer():UseItemWith( droppable:GetContainerID(), droppable:GetSlot(),
						receiver:GetContainerID(), receiver:GetSlot() )
				end ):SetIcon( "icon16/wrench_orange.png" )

				menu:AddSpacer()
			end

			menu:AddOption( itemstore.Translate( "move" ), function()
				LocalPlayer():MoveItem( droppable:GetContainerID(), droppable:GetSlot(),
					receiver:GetContainerID(), receiver:GetSlot() )
			end ):SetIcon( "icon16/arrow_switch.png" )

			if from_item:CanMerge( to_item ) then
				menu:AddOption( itemstore.Translate( "merge" ), function()
					LocalPlayer():MergeItem( droppable:GetContainerID(), droppable:GetSlot(),
						receiver:GetContainerID(), receiver:GetSlot() )
				end ):SetIcon( "icon16/arrow_join.png" )
			end

			menu:Open()
		else
			LocalPlayer():MoveItem( droppable:GetContainerID(), droppable:GetSlot(),
				receiver:GetContainerID(), receiver:GetSlot() )
		end
	end )
end

function PANEL:Paint( w, h )
	if itemstore.config.HighlightStyle == "old" or itemstore.config.HighlightStyle == "border" then
		surface.SetDrawColor( self.Hovered and itemstore.config.Colours.HoveredSlot or itemstore.config.Colours.Slot )
	else
		surface.SetDrawColor( itemstore.config.Colours.Slot )
	end

	surface.DrawRect( 0, 0, w, h )

	local item = self:GetItem()

	if item and item.HighlightColor then
		local col = Color( item.HighlightColor.r, item.HighlightColor.g, item.HighlightColor.b )
		local bright = Color( col.r * 1.25, col.g * 1.25, col.b * 1.25 )
		local dark = Color( bright.r / 2, bright.g / 2, bright.b / 2 )

		if itemstore.config.HighlightStyle == "full" then
			surface.SetDrawColor( dark )
			surface.DrawRect( 0, 0, w, h )

			surface.SetMaterial( GradientDown )
			surface.SetDrawColor( self.Hovered and bright or col )
			surface.DrawTexturedRect( 0, 0, w, h )
		elseif itemstore.config.HighlightStyle == "subtle" then
			surface.SetMaterial( GradientUp )
			surface.SetDrawColor( self.Hovered and bright or col )
			surface.DrawTexturedRect( 0, 0, w, h )
		elseif itemstore.config.HighlightStyle == "corner" then
			surface.SetMaterial( GradientUp )
			surface.SetDrawColor( self.Hovered and bright or col )
			surface.DrawTexturedRectRotated( w, h, w * 1.25, h * 1.25, 45 )
		elseif itemstore.config.HighlightStyle == "border" then
			surface.SetDrawColor( col )
			surface.DrawOutlinedRect( 0, 0, w, h )
		end
	end

	if not itemstore.config.HighlightStyle ~= "border" or not item then
		surface.SetDrawColor( itemstore.config.Colours.OuterBorder )
		surface.DrawOutlinedRect( 0, 0, w, h )
	end

	surface.SetDrawColor( itemstore.config.Colours.InnerBorder )
	surface.DrawOutlinedRect( 1, 1, w - 2, h - 2 )

	self.BaseClass.Paint( self, w, h )

	local item = self:GetItem()
	if item and item:GetAmount() > 1 then
		draw.SimpleTextOutlined( item:FormatAmount(), "ItemStoreAmount", 4, 
			h - 2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM, 1, color_black )
	end
end

function PANEL:Refresh()
	local item = self:GetItem()

	if item then
		self:SetModel( item:GetModel() )
		self:SetColor( item:GetColor() or color_white )

		if IsValid( self.Entity ) then
			self.Entity:SetMaterial( item:GetMaterial() )

			local min, max = self.Entity:GetRenderBounds()

			self:SetCamPos( Vector( 0.55, 0.55, 0.55 ) * min:Distance( max ) )
			self:SetLookAt( ( min + max ) / 2 )
		end
	else
		self.Entity = nil
		self:SetTooltip( nil )
	end
end

function PANEL:DoDoubleClick()
	local con_id = self:GetContainerID()
	local slot = self:GetSlot()
	local item = self:GetItem()

	if not con_id then return end
	if not slot then return end
	if not item then return end
	if not item.Use then return end

	LocalPlayer():UseItem( con_id, slot )
end

function PANEL:DoMiddleClick()
	local con_id = self:GetContainerID()
	local slot = self:GetSlot()
	local item = self:GetItem()

	if not con_id then return end
	if not slot then return end
	if not item then return end

	LocalPlayer():DropItem( con_id, slot )
end

function PANEL:DoRightClick()
	local con_id = self:GetContainerID()
	local slot = self:GetSlot()
	local item = self:GetItem()

	if not con_id then return end
	if not slot then return end
	if not item then return end

	local menu = DermaMenu()

	if item.Use then
		menu:AddOption( itemstore.Translate( "use" ), function()
			LocalPlayer():UseItem( con_id, slot )
		end ):SetIcon( "icon16/wrench.png" )

		menu:AddSpacer()
	end

	menu:AddOption( itemstore.Translate( "drop" ), function()
		LocalPlayer():DropItem( con_id, slot )
	end ):SetIcon( "icon16/arrow_out.png" )

	menu:AddOption( itemstore.Translate( "destroy" ), function()
		Derma_Query( itemstore.Translate( "destroy_confirmation" ), itemstore.Translate( "destroy_title" ), itemstore.Translate( "ok" ), function()
			LocalPlayer():DestroyItem( con_id, slot )
		end, itemstore.Translate( "cancel" ) ):SetSkin( "itemstore" )
	end ):SetIcon( "icon16/delete.png" )

	if item:CanSplit( 1 ) then
		menu:AddSpacer()

		local submenu, entry = menu:AddSubMenu( itemstore.Translate( "split" ) )
		entry:SetIcon( "icon16/arrow_divide.png" )

		local half = math.floor( item:GetAmount() / 2 )

		submenu:AddOption( itemstore.Translate( "split_half", half ), function()
			LocalPlayer():SplitItem( con_id, slot, half )
		end )

		submenu:AddSpacer()

		for _, amount in ipairs( { 1, 2, 5, 10, 25, 50, 100, 250, 1000 } ) do
			if item:CanSplit( amount ) then
				submenu:AddOption( amount, function()
					LocalPlayer():SplitItem( con_id, slot, amount )
				end )
			end
		end

		menu:Open()
	end

	item:Run( "PopulateMenu", menu )

	menu:Open()
end

local Tooltip

function PANEL:CreateTooltip()
	if IsValid( Tooltip ) then
		Tooltip:SetVisible( true )
		return
	end

	Tooltip = vgui.Create( "ItemStoreTooltip" )
	self:UpdateTooltip()
end

function PANEL:UpdateTooltip()
	if not IsValid( Tooltip ) then return end

	Tooltip:SetContainerID( self:GetContainerID() )
	Tooltip:SetSlot( self:GetSlot() )
	Tooltip:SetItem( self:GetItem() )
	Tooltip:Refresh()
end

function PANEL:HideTooltip()
	if IsValid( Tooltip ) then Tooltip:SetVisible( false ) end
end

function PANEL:OnCursorEntered()
	if not self:GetItem() then return end

	self:CreateTooltip()
	self:UpdateTooltip()
end

function PANEL:OnCursorMoved()
	if not IsValid( Tooltip ) then return end

	local x, y = gui.MousePos()
	Tooltip:SetPos( x, y - Tooltip:GetTall() )
end

function PANEL:OnCursorExited()
	self:HideTooltip()
end

vgui.Register( "ItemStoreSlot", PANEL, "DModelPanel" )
]=])
A("addons/opti_gms_itemstore/lua/","itemstore/vgui/Trade.lua",[=[
local PANEL = {}

function PANEL:Init()
	self:SetSkin( "itemstore" )

	self.LeftContainer = vgui.Create( "ItemStoreContainer", self )
	self.RightContainer = vgui.Create( "ItemStoreContainer", self )

	self.LeftMoneyIcon = vgui.Create( "DImage", self )
	self.LeftMoneyIcon:SetImage( "icon16/money.png" )

	self.RightMoneyIcon = vgui.Create( "DImage", self )
	self.RightMoneyIcon:SetImage( "icon16/money.png" )

	self.LeftMoney = vgui.Create( "DTextEntry", self )
	self.LeftMoney.OnLoseFocus = function( money )
		net.Start( "ItemStoreTradeMoney" )
			net.WriteUInt( tonumber( money:GetText() ) or 0, 32 )
		net.SendToServer()
	end

	self.RightMoney = vgui.Create( "DLabel", self )
	self.RightMoney:SetText( "0" )

	self.LeftReady = vgui.Create( "DCheckBoxLabel", self )
	self.LeftReady:SetText( itemstore.Translate( "ready" ) )
	self.LeftReady.OnChange = function( ready )
		net.Start( "ItemStoreReadyTrade" )
			net.WriteBit( ready:GetChecked() )
		net.SendToServer()
	end

	self.RightReady = vgui.Create( "DLabel", self )
	self.RightReady:SetText( itemstore.Translate( "not_ready" ) )

	self.Accept = vgui.Create( "DButton", self )
	self.Accept:SetText( itemstore.Translate( "accept" ) )
	self.Accept:SetFont( "DermaLarge" )
	self.Accept:SetDisabled( true )
	self.Accept.DoClick = function()
		net.Start( "ItemStoreAcceptTrade" ) net.SendToServer()

		surface.PlaySound( "buttons/button9.wav" )
		self:Remove()
	end

	self.Chat = vgui.Create( "RichText", self )
	function self.Chat:Paint()
		draw.RoundedBox( 4, 0, 0, self:GetWide(), self:GetTall(), Color( 230, 230, 230 ) )
	end

	self.ChatEntry = vgui.Create( "DTextEntry", self )
	function self.ChatEntry:OnEnter()
		LocalPlayer().Trade:SendMessage( self:GetText() )

		self:SetText( "" )
		self:RequestFocus()
	end

	self.Inventory = vgui.Create( "ItemStoreContainerWindow" )
	self.Inventory:SetContainerID( LocalPlayer().InventoryID )
	self.Inventory:SetTitle( itemstore.Translate( "inventory" ) )
	self.Inventory:ShowCloseButton( false )
	self.Inventory:InvalidateLayout( true )
end

function PANEL:Think()
	self.BaseClass.Think( self )

	local x, y = self:GetPos()
	self.Inventory:SetPos( x + self:GetWide() / 2 - self.Inventory:GetWide() / 2, y + self:GetTall() + 5 )
end

function PANEL:ChatMessage( pl, message )
	if pl == LocalPlayer() then
		self.Chat:InsertColorChange( 255, 0, 0, 255 )
	else
		self.Chat:InsertColorChange( 0, 0, 255, 255 )
	end

	self.Chat:AppendText( pl:Name() )
	self.Chat:InsertColorChange( 100, 100, 100, 255 )
	self.Chat:AppendText( ": " .. message .. "\n" )
end

function PANEL:Refresh()
	local trade = LocalPlayer().Trade

	if trade then
		local ourside = LocalPlayer() == trade.Left.Player and trade.Left or trade.Right
		local otherside = LocalPlayer() == trade.Right.Player and trade.Left or trade.Right

		self:SetTitle( itemstore.Translate( "trading_with", otherside.Player:Name() ) )

		self.LeftContainer:SetContainerID( ourside.Container:GetID() )
		self.RightContainer:SetContainerID( otherside.Container:GetID() )

		self.LeftMoney:SetText( ourside.Money )
		self.RightMoney:SetText( otherside.Money )

		self.LeftReady:SetChecked( ourside.Ready )
		self.RightReady:SetText( otherside.Ready and itemstore.Translate( "ready" )
			or itemstore.Translate( "not_ready" ) )

		self.Accept:SetDisabled( not ( ourside.Ready and otherside.Ready ) )
	end
end

-- it's me, i'm coding hitler. this is the grave of so many brave
-- functions that went to war and died on my behalf.
function PANEL:PerformLayout()
	self.BaseClass.PerformLayout( self, self:GetWide(), self:GetTall() )

	self.LeftContainer:SetPos( 5, 33 )
	self.LeftContainer:SizeToContents()
	local left_w, left_h = self.LeftContainer:GetSize()

	self.RightContainer:SetPos( 5 + left_w + 24, 33 )
	self.RightContainer:SizeToContents()
	local right_w, right_h = self.RightContainer:GetSize()

	self.LeftMoneyIcon:SetPos( 5, 33 + left_h + 5 )
	self.LeftMoneyIcon:SetSize( 16, 16 )

	self.LeftMoney:SetPos( 5 + 16 + 5, 33 + left_h + 5 )
	self.LeftMoney:SetSize( left_w - 5 - 16 - 5, 16 )

	self.RightMoneyIcon:SetPos( 5 + right_w + 24, 33 + right_h + 5 )
	self.RightMoneyIcon:SetSize( 16, 16 )

	self.RightMoney:SetPos( 5 + left_w + 24 + 5 + 16 + 5, 33 + right_h + 5 )
	self.RightMoney:SetSize( right_w - 5 - 16 - 5, 16 )

	self.LeftReady:SetPos( 5, 33 + left_h + 5 + 16 + 5 )
	self.LeftReady:SizeToContents()

	self.RightReady:SetPos( 5 + left_w + 24, 33 + right_h + 5 + 16 + 5 )

	self.RightReady:SizeToContents()

	self.Accept:SetPos( 5, 33 + left_h + 5 + ( 16 + 5 ) * 2 )
	self.Accept:SetSize( 390, 37 )

	self.Chat:SetPos( 400, 27 )
	self.Chat:SetSize( 195, 220 )

	self.ChatEntry:SetPos( 400, 250 )
	self.ChatEntry:SetSize( 195, 25 )

	self:SetSize( 600, 280 )
end

function PANEL:OnRemove()
	net.Start( "ItemStoreCloseTrade" ) net.SendToServer()
	self.Inventory:Close()
end

vgui.Register( "ItemStoreTrade", PANEL, "DFrame" )
]=])
A("addons/opti_gms_itemstore/lua/","itemstore/vgui/TradeRequest.lua",[=[
local PANEL = {}

function PANEL:Init()
	self:SetSkin( "itemstore" )
	self:SetTitle( itemstore.Translate( "trade_request" ) )

	self:ShowCloseButton( false )

	self.Label = vgui.Create( "DLabel", self )

	self.Accept = vgui.Create( "DButton", self )
	self.Accept:SetText( itemstore.Translate( "accept" ) )

	function self.Accept.DoClick()
		itemstore.trading.Panel = vgui.Create( "ItemStoreTrade" )
		itemstore.trading.Panel:Refresh()
		itemstore.trading.Panel:Center()
		itemstore.trading.Panel:MakePopup()

		self:Remove()
	end

	self.Deny = vgui.Create( "DButton", self )
	self.Deny:SetText( itemstore.Translate( "deny" ) )
	
	function self.Deny.DoClick()
		net.Start( "ItemStoreCloseTrade" ) net.SendToServer()
		self:Remove()
	end
end

function PANEL:Refresh()
	self.Label:SetText( itemstore.Translate( "wants_to_trade",
		LocalPlayer().Trade.Left.Player:Name() ) )
end

function PANEL:PerformLayout()
	self.BaseClass.PerformLayout( self, self:GetWide(), self:GetTall() )

	self.Label:SizeToContents()
	self.Label:SetPos( self:GetWide() / 2 - self.Label:GetWide() / 2, 30 )

	self.Accept:SetSize( 75, 30 )
	self.Accept:SetPos( self:GetWide() / 2 - self.Accept:GetWide() - 15, self:GetTall() / 2 + 10 )

	self.Deny:SetSize( 75, 30 )
	self.Deny:SetPos( self:GetWide() / 2 + 15, self:GetTall() / 2 + 10 )
end

vgui.Register( "ItemStoreTradeRequest", PANEL, "DFrame" )
]=])
A("addons/opti_gms_itemstore/lua/","itemstore/vgui/Window.lua",[=[
local PANEL = {}

PANEL.TitleBarHeight = 24

function PANEL:Init()
	self:SetSkin( "itemstore" )

    self.TitleBar = vgui.Create( "Panel", self )
    self.TitleBar:Dock( TOP )
    self.TitleBar:SetHeight( 24 )
    self.TitleBar.Paint = function() return self:PaintTitleBar() end

    self.Title = vgui.Create( "DLabel", self.TitleBar )
    self.Title:Dock( LEFT )

    self.CloseButton = vgui.Create( "DButton", self.TitleBar )
    self.CloseButton:SetSize( 16, 16 )
    self.CloseButton:SetFont( "Marlett" )
    self.CloseButton:SetText( "r" )

    self.Body = vgui.Create( "Panel", self )
    self.Body:Dock( FILL )
    self.Body:SetPadding( 5, 5, 5, 5 )
    self.Body.Paint = function() return self:PaintContent() end

    self:SetTitle( "ItemStore" )
end

function PANEL:GetTitle()
    return self.Title:GetText()
end

function PANEL:SetTitle( text )
    self.Title:SetText( text )
end

function PANEL:PaintTitleBar( w, h )
end

function PANEL:PaintContent( w, h )
end

vgui.Register( "ItemStoreWindow", PANEL )
]=])
A("addons/opti_gms_maire/lua/","slawer_mayor/client/3d2dvgui.lua",[=[
--[[
	
3D2D VGUI Wrapper
Copyright (c) 2015-2017 Alexander Overvoorde, Matt Stevens

Permission is hereby granted, free of charge, to any person obtaining a copy of
this software and associated documentation files (the "Software"), to deal in
the Software without restriction, including without limitation the rights to
use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of
the Software, and to permit persons to whom the Software is furnished to do so,
subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS
FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR
COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER
IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN
CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.

]]--

local origin = Vector(0, 0, 0)
local angle = Angle(0, 0, 0)
local normal = Vector(0, 0, 0)
local scale = 0
local maxrange = 0

-- Helper functions

local function getCursorPos()
	-- local p = util.IntersectRayWithPlane(LocalPlayer():EyePos(), LocalPlayer():GetAimVector(), origin, normal)
	local p = util.IntersectRayWithPlane(Slawer.Mayor.ViewOrigin or LocalPlayer():EyePos(), gui.ScreenToVector(input.GetCursorPos()), origin, normal)

	-- if there wasn't an intersection, don't calculate anything.
	if not p then return end
	if WorldToLocal(LocalPlayer():GetShootPos(), Angle(0,0,0), origin, angle).z < 0 then return end

	if maxrange > 0 then
		if p:Distance(LocalPlayer():EyePos()) > maxrange then
			return
		end
	end

	local pos = WorldToLocal(p, Angle(0,0,0), origin, angle)

	return pos.x, -pos.y
end

local function absolutePanelPos(pnl)
	-- SUNSET PERF 22/12/2026 : parents remontes directement, sans table par panneau
	local x, y = pnl:GetPos()
	local parent = pnl:GetParent()
	while parent do
		local px, py = parent:GetPos()
		x = x + px
		y = y + py
		parent = parent:GetParent()
	end

	return x, y
end

local function pointInsidePanel(pnl, x, y)
	if not x or not y or not pnl:IsVisible() then return end

	local px, py = absolutePanelPos(pnl)
	local sx, sy = pnl:GetSize()

	x = x / scale
	y = y / scale

	return x >= px and y >= py and x <= px + sx and y <= py + sy
end

-- Input

local inputWindows = {}
local usedpanel = {}

local function isMouseOver(pnl)
	return pointInsidePanel(pnl, getCursorPos())
end

local function postPanelEvent(pnl, event, ...)
	if not IsValid(pnl) or not pnl:IsVisible() or not pointInsidePanel(pnl, getCursorPos()) then return false end

	local handled = false
	
	for i, child in pairs(table.Reverse(pnl:GetChildren())) do
		if not child:IsMouseInputEnabled() then continue end
		
		if postPanelEvent(child, event, ...) then
			handled = true
			break
		end
	end
	
	if not handled and pnl[event] then
		pnl[event](pnl, ...)
		usedpanel[pnl] = {...}
		return true
	else
		return false
	end
end

-- Always have issue, but less
local function checkHover(pnl, x, y, found)
	if not (x and y) then
		x, y = getCursorPos()
	end

	local validchild = false
	local children = pnl:GetChildren()
	for i = #children, 1, -1 do -- meme ordre que table.Reverse, sans la copie
		local child = children[i]
		if not child:IsMouseInputEnabled() then continue end
		
		local check = checkHover(child, x, y, found or validchild)

		if check then
			validchild = true
		end
	end

	if found then
		if pnl.Hovered then
			pnl.Hovered = false
			if pnl.OnCursorExited then pnl:OnCursorExited() end
		end
	else
		if not validchild and pointInsidePanel(pnl, x, y) then
			pnl.Hovered = true
			if pnl.OnCursorEntered then pnl:OnCursorEntered() end

			return true
		else
			pnl.Hovered = false
			if pnl.OnCursorExited then pnl:OnCursorExited() end
		end
	end

	return false
end

-- Mouse input

hook.Add("InitPostEntity", "Slawer.Mayor:3D2DInitPostEntity", function()
	local panel = vgui.GetWorldPanel()
	local lastMouseWheeled = panel.OnMouseWheeled
	function panel:OnMouseWheeled(i)
		for pnl in pairs(inputWindows) do
			if IsValid(pnl) then
				origin = pnl.Origin
				scale = pnl.Scale
				angle = pnl.Angle
				normal = pnl.Normal

				local key = input.IsKeyDown(KEY_LSHIFT) and MOUSE_RIGHT or MOUSE_LEFT
				
				postPanelEvent(pnl, "OnMouseWheeled", i)
			end
		end
		if lastMouseWheeled then
			lastMouseWheeled(i)
		end
	end
end)

hook.Add("GUIMousePressed", "Slawer.Mayor:VGUI3D2DMousePress", function(key)
	if key == MOUSE_LEFT then
		for pnl in pairs(inputWindows) do
			if IsValid(pnl) then
				origin = pnl.Origin
				scale = pnl.Scale
				angle = pnl.Angle
				normal = pnl.Normal

				local key = input.IsKeyDown(KEY_LSHIFT) and MOUSE_RIGHT or MOUSE_LEFT
				
				postPanelEvent(pnl, "OnMousePressed", key)
			end
		end
	end
end)

hook.Add("GUIMousePressed", "Slawer.Mayor:VGUI3D2DMouseRelease", function(key)
	if key == MOUSE_LEFT then
		for pnl, key in pairs(usedpanel) do
			if IsValid(pnl) then
				origin = pnl.Origin
				scale = pnl.Scale
				angle = pnl.Angle
				normal = pnl.Normal

				if pnl["OnMouseReleased"] then
					pnl["OnMouseReleased"](pnl, key[1])
				end

				usedpanel[pnl] = nil
			end
		end
	end
end)

function Slawer.Mayor.Start3D2D(pos, ang, res)
	origin = pos
	scale = res
	angle = ang
	normal = ang:Up()
	maxrange = 0
	
	cam.Start3D2D(pos, ang, res)
end

function vgui.MaxRange3D2D(range)
	maxrange = isnumber(range) and range or 0
end

function vgui.IsPointingPanel(pnl)
	origin = pnl.Origin
	scale = pnl.Scale
	angle = pnl.Angle
	normal = pnl.Normal

	return pointInsidePanel(pnl, getCursorPos())
end

local Panel = FindMetaTable("Panel")
function Panel:SlawerMayorPaint3D2D()
	if not self:IsValid() then return end
	
	-- Add it to the list of windows to receive input
	inputWindows[self] = true

	-- Override gui.MouseX and gui.MouseY for certain stuff
	local oldMouseX = gui.MouseX
	local oldMouseY = gui.MouseY
	local cx, cy = getCursorPos()

	function gui.MouseX()
		return (cx or 0) / scale
	end
	function gui.MouseY()
		return (cy or 0) / scale
	end
	
	-- Override think of DFrame's to correct the mouse pos by changing the active orientation
	if self.Think then
		if not self.OThink then
			self.OThink = self.Think
			
			self.Think = function()
				origin = self.Origin
				scale = self.Scale
				angle = self.Angle
				normal = self.Normal
				
				self:OThink()
			end
		end
	end
	
	-- Update the hover state of controls
	local _, tab = checkHover(self)
	
	-- Store the orientation of the window to calculate the position outside the render loop
	self.Origin = origin
	self.Scale = scale
	self.Angle = angle
	self.Normal = normal
	
	-- Draw it manually
	self:SetPaintedManually(false)
		self:PaintManual()
	self:SetPaintedManually(true)

	gui.MouseX = oldMouseX
	gui.MouseY = oldMouseY
end

function Slawer.Mayor.End3D2D()
	cam.End3D2D()
end
]=])


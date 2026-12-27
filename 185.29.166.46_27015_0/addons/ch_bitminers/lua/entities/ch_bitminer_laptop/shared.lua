-- oink.industries
-- lua source: addons/ch_bitminers/lua/entities/ch_bitminer_laptop/shared.lua
ENT.Type = "anim"
ENT.Base = "base_gmodentity"

ENT.PrintName = "Bitminer Laptop"
ENT.Author = "Crap-Head"
ENT.Category = "Bitminers 2 by Crap-Head"

ENT.Spawnable = true
ENT.AdminSpawnable = true

ENT.RenderGroup = RENDERGROUP_TRANSLUCENT
ENT.AutomaticFrameAdvance = true

function ENT:SetupDataTables()
	self:NetworkVar( "Int", 0, "CryptoIntegrationIndex" )
	self:NetworkVar( "Int", 1, "Decibel" )
	
	self:NetworkVar( "Float", 0, "Temperature" )
	self:NetworkVar( "Float", 1, "BitcoinsMined" )
	self:NetworkVar( "Float", 2, "BatteryCapacity" )
	self:NetworkVar( "Float", 3, "MiningEfficiencyMultiplier" )
	
	self:NetworkVar( "Bool", 0, "RGBInstalled" )
	self:NetworkVar( "Bool", 1, "RGBEnabled" )
	self:NetworkVar( "Bool", 2, "HasPower" )
	self:NetworkVar( "Bool", 3, "IsMining" )
	self:NetworkVar( "Bool", 4, "IsHacked" )
	self:NetworkVar( "Bool", 5, "HasAlarm" )
	
	self:NetworkVar( "Entity", 0, "owning_ent" ) -- darkrp owner support
end

CH_Bitminers.Config.LaptopScreenPositions = {
	power_btn_one = Vector( -1.554474, -2.789070, 8.946483 ),
	power_btn_two = Vector( -0.865143, 2.985861, 4.47419 ),
	
	withdraw_one = Vector( -0.778179, -7.682401, 3.896686 ), 
	withdraw_two = Vector( -0.648454, -0.965769, 3.054998 ),
	
	rgb_btn_one = Vector( -0.796728, 0.710807, 4.016699 ),
	rgb_btn_two = Vector( -0.614229, 2.033901, 2.833072 ),

	power_btn_small_one = Vector( -0.613492, 4.169100, 2.828326 ),
	power_btn_small_two = Vector( -0.804569, 2.803731, 4.067780 ),
	
	lock_btn_one = Vector( -0.801218, 4.842389, 4.045911 ),
	lock_btn_two = Vector( -0.613677, 6.167589, 2.829361 ),

	change_mined_crypto_btn_one = Vector( -0.804120, 6.860760, 4.064853 ),
	change_mined_crypto_btn_two = Vector( -0.612174, 8.187967, 2.819520 ),
	
	sell_btn_one = Vector( -1.043432, 4.800641, 5.617602 ),
	sell_btn_two = Vector( -0.856025, 6.178030, 4.401727 ),
	
	decibel_btn_one = Vector( -1.040665, 6.849395, 5.599699 ),
	decibel_btn_two = Vector( -0.857759, 8.190491, 4.412737 ),
}


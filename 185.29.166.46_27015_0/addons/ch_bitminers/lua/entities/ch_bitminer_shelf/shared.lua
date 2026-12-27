-- oink.industries
-- lua source: addons/ch_bitminers/lua/entities/ch_bitminer_shelf/shared.lua
ENT.Type = "anim"
ENT.Base = "base_gmodentity"

ENT.PrintName = "Bitminer Shelf"
ENT.Author = "Crap-Head"
ENT.Category = "Bitminers 2 by Crap-Head"

ENT.Spawnable = true
ENT.AdminSpawnable = true

ENT.RenderGroup = RENDERGROUP_TRANSLUCENT
ENT.AutomaticFrameAdvance = true

function ENT:SetupDataTables()
	self:NetworkVar( "Int", 0, "MinersInstalled" )
	self:NetworkVar( "Int", 1, "MinersAllowed" )
	self:NetworkVar( "Int", 2, "UPSInstalled" )
	self:NetworkVar( "Int", 3, "FansInstalled" )
	self:NetworkVar( "Int", 4, "CryptoIntegrationIndex" )
	self:NetworkVar( "Int", 5, "StressDamage" )
	self:NetworkVar( "Int", 6, "Decibel" )
	
	self:NetworkVar( "Float", 0, "Temperature" )
	self:NetworkVar( "Float", 1, "BitcoinsMined" )
	self:NetworkVar( "Float", 2, "WattsRequired" )
	self:NetworkVar( "Float", 3, "WattsGenerated" )
	
	self:NetworkVar( "Bool", 0, "RGBInstalled" )
	self:NetworkVar( "Bool", 1, "RGBEnabled" )
	self:NetworkVar( "Bool", 2, "HasPower" )
	self:NetworkVar( "Bool", 3, "IsMining" )
	self:NetworkVar( "Bool", 4, "IsHacked" )
	self:NetworkVar( "Bool", 5, "HasAlarm" )
	
	self:NetworkVar( "Entity", 0, "owning_ent" ) -- darkrp owner support
end

CH_Bitminers.Config.ScreenPositions = {
	withdraw_one = Vector( 5.276954, 15.661241, 47.422066 ), 
	withdraw_two = Vector( 5.639699, 23.599236, 46.387104 ),
	
	rgb_btn_one = Vector( 5.391121, 26.131687, 47.096317 ),
	rgb_btn_two = Vector( 5.764698, 27.429171, 46.030457 ),
	
	power_btn_one = Vector( 2.770266, 21.995148, 54.574265 ),
	power_btn_two = Vector( 4.824709, 28.136887, 48.712364 ),
	
	power_btn_small_one = Vector( 5.364120, 29.330545, 47.173405 ),
	power_btn_small_two = Vector( 5.737644, 30.590502, 46.107655 ),
	
	lock_btn_one = Vector( 5.402719, 30.981874, 47.063236 ),
	lock_btn_two = Vector( 5.716291, 32.038155, 46.168514 ),
	
	eject_bitminer_btn_one = Vector( 5.404119, 32.508976, 47.059296 ),
	eject_bitminer_btn_two = Vector( 5.732473, 33.778996, 46.122425 ),
	
	change_mined_crypto_btn_one = Vector( 5.391856, 34.091438, 47.094288 ),
	change_mined_crypto_btn_two = Vector( 5.756984, 35.255165, 46.052448 ),
	
	sell_btn_one = Vector( 4.173900, 19.217335, 50.569374 ),
	sell_btn_two = Vector( 4.519646, 20.317471, 49.582752 ),
	
	decibel_btn_one = Vector( 3.702459, 19.187366, 51.914314 ),
	decibel_btn_two = Vector( 4.040327, 20.322870, 50.950493 ),
}

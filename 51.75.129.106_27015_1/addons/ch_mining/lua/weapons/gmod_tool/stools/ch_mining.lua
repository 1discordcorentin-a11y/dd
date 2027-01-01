-- oink.industries
-- lua source: addons/ch_mining/lua/weapons/gmod_tool/stools/ch_mining.lua
TOOL.Category = "Crap-Head Scripts"
TOOL.Name = "Setup Minerals"

TOOL.Information = {
	{ name = "left" },
	{ name = "right" }
}

if CLIENT then
	language.Add( "tool.ch_mining.name", "Setup Minerals" )
	language.Add( "tool.ch_mining.desc", "Configure, spawn & save mining entities" )
	
	language.Add( "tool.ch_mining.selecttype", "Select mineral" )
	language.Add( "tool.ch_mining.minerals", "Amount of minerals" )
	language.Add( "tool.ch_mining.durability", "Rock durability" )
	language.Add( "tool.ch_mining.scale", "Rock scale" )
	language.Add( "tool.ch_mining.small_rocks", "Show small rocks" )
	
	language.Add( "tool.ch_mining.left", "Spawn selected mineral at your aim." )
	language.Add( "tool.ch_mining.right", "Save all entities." )
end

TOOL.ClientConVar[ "mineral_type" ] = "None selected"
TOOL.ClientConVar[ "minerals" ] = CH_Mining.Config.MinimumMinerals
TOOL.ClientConVar[ "durability" ] = CH_Mining.Config.MinimumDurability
TOOL.ClientConVar[ "scale" ] = 1
TOOL.ClientConVar[ "small_rocks" ] = 1

local map = string.lower( game.GetMap() )

function TOOL:LeftClick( tr )
	local cur_time = CurTime()
	
	if ( self.LastUsed or 0 ) > cur_time then
		return
	end
	self.LastUsed = cur_time + 1
	
	local target = tr.Entity
	local hitpos = tr.HitPos + tr.HitNormal
	local ply = self:GetOwner()
	
	if not SERVER then
		return
	end
	
	-- Admin only check
	if not ply:IsSuperAdmin() then
		CH_Mining.NotifyPlayer( ply, "Only administrators can perform this action!" )
		return
	end

	-- Server variables from Q menu
	local selected_type = self:GetClientInfo( "mineral_type" )
	
	-- Must have selected an entity
	if selected_type == "None selected" then
		CH_Mining.NotifyPlayer( ply, "You must select a type of mineral from the list!" )
		return
	end
	
	if selected_type == "Random" then
		local rand_mineral_keys = table.GetKeys( CH_Mining.Rocks )
		local rand_mineral = table.Random( rand_mineral_keys )
		
		selected_type = rand_mineral
	end
	
	local rock_scale = self:GetClientInfo( "scale" )
	local show_small_rocks = tonumber( self:GetClientInfo( "small_rocks" ) )
	local minerals_amount = self:GetClientInfo( "minerals" )
	local rock_durability = self:GetClientInfo( "durability" )
	
	local rock_entity = ents.Create( "ch_mining_rock" )
	rock_entity:SetPos( hitpos )
	rock_entity:SetAngles( Angle( 0, ply:GetAngles().y - 180, 0 ) )
	rock_entity:SetCreator( ply )
	rock_entity:Spawn()
	rock_entity:SetModelScale( rock_entity:GetModelScale() * rock_scale, 0 ) -- scale based on settings
	rock_entity:Activate()
	
	-- Set mineral type
	rock_entity:SetMineralType( selected_type )
	
	-- Adjust bodygroup
	if show_small_rocks == 0 then
		rock_entity:SetBodygroup( 1, 1 )
	elseif show_small_rocks == 1 then
		rock_entity:SetBodygroup( 1, 0 )
	end
	
	-- Set amount of minerals
	rock_entity:SetStartMinerals( minerals_amount )
	rock_entity:SetMineralsLeft( minerals_amount )
	
	-- Set amount of minerals
	rock_entity:SetStartDurability( rock_durability )
	rock_entity:SetDurabilityLeft( rock_durability )
	
	-- Save it immediately
	local ent_table = {
		EntityVector = rock_entity:GetPos(),
		EntityAngles = rock_entity:GetAngles(),
		MineralType = rock_entity:GetMineralType(),
		Scale = rock_entity:GetModelScale(),
		SmallRocks = rock_entity:GetBodygroup( 1 ),
		MineralsAmount = rock_entity:GetStartMinerals(),
		Durability = rock_entity:GetStartDurability(),
	}
	
	local auto_increment_id = 0
	
	for k, v in ipairs( file.Find( "craphead_scripts/ch_mining/".. map .."/rock_*.json", "DATA" ) ) do
		auto_increment_id = auto_increment_id + 1
	end
	file.Write( "craphead_scripts/ch_mining/".. map .."/rock_".. auto_increment_id + 1 ..".json", util.TableToJSON( ent_table ), "DATA" )
	
	rock_entity.FileName = "rock_".. auto_increment_id ..".json"

	-- Notify player
	CH_Mining.NotifyPlayer( ply, "The rock has successfully been spawned." )
	CH_Mining.NotifyPlayer( ply, "Right click to save all rocks to the map." )
end

function TOOL:RightClick( tr )
	local cur_time = CurTime()
	
	if ( self.LastUsed or 0 ) > cur_time then
		return
	end
	self.LastUsed = cur_time + 1

	if not SERVER then
		return
	end
	
	local ply = self:GetOwner()
	ply:ConCommand( "ch_mining_saveents" )
end

function TOOL.BuildCPanel( panel )
	panel:SetName( "#tool.ch_mining.name" )
	
	panel:AddControl( "Header", { Description = "#tool.ch_mining.desc" } )
	
	local combo = panel:AddControl( "ListBox", { Label = "#tool.ch_mining.selecttype" } )
	for k, type in pairs( CH_Mining.Rocks ) do
		combo:AddOption( type.Name, { ch_mining_mineral_type = type.Name } )
	end
	combo:AddOption( "Random", { ch_mining_mineral_type = "Random" } )
	
	panel:AddControl( "Slider", { Label = "#tool.ch_mining.minerals", Command = "ch_mining_minerals", Type = "Int", Min = CH_Mining.Config.MinimumMinerals, Max = CH_Mining.Config.MaximumMinerals } )
	panel:AddControl( "Slider", { Label = "#tool.ch_mining.durability", Command = "ch_mining_durability", Type = "Float", Min = CH_Mining.Config.MinimumDurability, Max = CH_Mining.Config.MaximumDurability } )
	panel:AddControl( "Slider", { Label = "#tool.ch_mining.scale", Command = "ch_mining_scale", Type = "Float", Min = 0.4, Max = 2 } )
	panel:AddControl( "Checkbox", { Label = "#tool.ch_mining.small_rocks", Command = "ch_mining_small_rocks" } )
end

local tool_col_bg = Color( 62, 173, 229, 255 )

function TOOL:DrawToolScreen( w, h )
	-- Draw tool background
	surface.SetDrawColor( tool_col_bg )
	surface.DrawRect( 0, 0, w, h )
	
	local selected_type = self:GetClientInfo( "mineral_type" )
	local minerals_amount = self:GetClientInfo( "minerals" )
	local rock_durability = self:GetClientInfo( "durability" )
	
	-- Draw title
	draw.SimpleText( "#tool.ch_mining.name", "CH_Mining_Font_Toolgun", w / 2, h * 0.15, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	
	-- Draw info
	draw.SimpleText( "Selected: ".. selected_type, "CH_Mining_Font_Toolgun", w * 0.05, h * 0.3, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_LEFT )
	
	draw.SimpleText( "Minerals: ".. minerals_amount, "CH_Mining_Font_Toolgun", w * 0.05, h * 0.45, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_LEFT )
	
	draw.SimpleText( "Durability: ".. rock_durability, "CH_Mining_Font_Toolgun", w * 0.05, h * 0.60, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_LEFT )
end

-- Credits to https://github.com/Facepunch/garrysmod/blob/master/garrysmod/gamemodes/sandbox/entities/weapons/gmod_tool/stools/button.lua
-- Modified code 15-09-2022
function TOOL:UpdateGhostEntity( ent, ply )
	if not IsValid( ent ) then
		return
	end

	local trace = ply:GetEyeTrace()
	local target = trace.Entity
	
	if ( not trace.Hit or IsValid( target ) and ( target:GetClass() == "ch_mining_rock" or target:IsPlayer() ) ) then
		ent:SetNoDraw( true )
		return
	end

	local ang = Angle( 0, ply:GetAngles().y - 180, 0 )

	local min = ent:OBBMins()
	ent:SetPos( trace.HitPos - trace.HitNormal * min.z )
	ent:SetAngles( ang )

	ent:SetNoDraw( false )
end

function TOOL:Think()
	local mdl = "models/craphead_scripts/mining/craphead_miningrock.mdl"

	if not IsValid( self.GhostEntity ) or self.GhostEntity:GetModel() != mdl then
		self:MakeGhostEntity( mdl, Vector( 0, 0, 0 ), Angle( 0, 0, 0 ) )
	end

	self:UpdateGhostEntity( self.GhostEntity, self:GetOwner() )
end

-- oink.industries
-- lua source: addons/zeros_oilrush/lua/weapons/gmod_tool/stools/zrush_oilspot_generator.lua
AddCSLuaFile()

TOOL.Category		= 'Zeros OilRush'
TOOL.Name			= '#OilSpot Spawner'
TOOL.Command		= nil
TOOL.ConfigName		= nil

TOOL.ClientConVar[ 'radius' ] = 1000

local function loadFonts()
	surface.CreateFont( "my_font01", {
		font = "Arial",
		extended = false,
		size = 35,
		weight = 500,
		blursize = 0,
		scanlines = 0,
		antialias = true,
		underline = false,
		italic = false,
		strikeout = false,
		symbol = false,
		rotary = false,
		shadow = false,
		additive = false,
		outline = false,
	} )
end
if(CLIENT) then
	loadFonts()
	hook.Add("InitPostEntity", "zrush_LoadFonts", loadFonts)

	language.Add( 'tool.zrush_oilspot_generator.name', 'Zeros OilRush - OilSpot Generator' )
	language.Add( 'tool.zrush_oilspot_generator.desc', 'Creates a Generator that spawns OilSpots over time. ' )
	language.Add( 'tool.zrush_oilspot_generator.0', "LeftClick: Creates OilSpot Generator. | RightClick: Creates single OilSpot. | Reload: Deletes Oilspot / Oilspot Generator" )

end


function TOOL:Reload( trace )
	if (trace.Entity:IsPlayer() ) then return false end
	if(CLIENT)then return end
	if(!zrush.f.IsAdmin(self:GetOwner()))then return false end // SECU: outil reserve aux admins

	if(trace.Entity:GetClass() == "zrush_oilspot_generator" || trace.Entity:GetClass() == "zrush_oilspot")then

		trace.Entity:Remove()
		zrush.f.Notify( self:GetOwner(), trace.Entity.PrintName.." Removed!", 0 )
		return true
	else
		return false
	end
end

function TOOL:LeftClick( trace )
	if (trace.Entity:IsPlayer() ) then return false end
	if(CLIENT)then return end
	if(!zrush.f.IsAdmin(self:GetOwner()))then return false end // SECU: outil reserve aux admins

	// SECU: rayon <= 0 = boucle infinie dans GetRandomPositionInRadius (freeze serveur)
	local tool_Radius = math.Clamp(self:GetClientNumber( 'radius', 3), 100, 3000)

	if (trace.Entity:GetClass() == "worldspawn") then

		//This prevents the creation of Spawner that are too close to others
		local ahzdistance
		local pos = trace.HitPos
		for a,b in pairs(ents.FindByClass("zrush_oilspot_generator")) do
			if !b:IsValid() then return end
			if pos:Distance(b:GetPos()) <= 100 then
				ahzdistance = true
				zrush.f.Notify( self:GetOwner(), "Too Close to other OilSpot Generator!", 1 )
				break
			end
		end
		if ahzdistance then
			return false
		end

		local ent = ents.Create( "zrush_oilspot_generator" )
		if(!ent:IsValid())then return end
		ent:SetPos(pos+Vector(0,0,1))
		ent:Spawn()
		ent:Activate()

		undo.Create( "OilspotGenerator" )
			undo.AddEntity( ent )
			undo.SetPlayer(self:GetOwner())
		undo.Finish()

		ent:SetSpawnRadius(tool_Radius)
		zrush.f.Notify( self:GetOwner(), "OilSpot Generator Created!", 0 )
		return true

	elseif(trace.Entity:GetClass() == "zrush_oilspot_generator")then

		trace.Entity:SetSpawnRadius(tool_Radius)
		zrush.f.Notify( self:GetOwner(), "OilSpot Generator Updated!", 0 )
		return true
	else
		return false
	end
end

function TOOL:RightClick( trace )
	if (trace.Entity:IsPlayer() ) then return false end
	if(CLIENT)then return end
	if(!zrush.f.IsAdmin(self:GetOwner()))then return false end // SECU: outil reserve aux admins


		if (trace.Entity:GetClass() == "worldspawn") then
			//This prevents the creation of Spawner that are too close to others
			local ahzdistance
			local pos = trace.HitPos
			for a,b in pairs(ents.FindByClass("zrush_oilspot")) do
				if !b:IsValid() then return end
				if pos:Distance(b:GetPos()) <= 100 then
					ahzdistance = true
					zrush.f.Notify( self:GetOwner(), "Too Close to other OilSpot!", 1 )
					break
				end
			end
			if ahzdistance then
				return false
			end

			local ent = ents.Create( "zrush_oilspot" )
			if(!ent:IsValid())then return end
			ent:SetPos(pos+Vector(0,0,1))
			ent:Spawn()
			ent:Activate()

			undo.Create( "Oilspot" )
				undo.AddEntity( ent )
				undo.SetPlayer(self:GetOwner())
			undo.Finish()
			zrush.f.Notify( self:GetOwner(), "OilSpot Created!", 0 )
		return true
	else
		return false
	end
end


function TOOL.BuildCPanel( CPanel )
	CPanel:AddControl( 'Header', { Text = '#tool.zrush_oilspot_generator.name', Description	= '#tool.zrush_oilspot_generator.desc' }  )
	CPanel:AddControl( 'label', { Text = '-------------------------------------------------------------------'}  )
	CPanel:AddControl( 'label', { Text = 'Sets Spawn Radius.'}  )
	CPanel:NumSlider( 'Radius', 'zrush_oilspot_generator_radius', 1, 3000, 0 )
	CPanel:AddControl( 'label', { Text = '-------------------------------------------------------------------'}  )
	CPanel:AddControl( 'label', { Text = 'Saves all zrush Entites that are currently on the Map'}  )
	CPanel:Button("Save Entities","zrush_saveents")
end


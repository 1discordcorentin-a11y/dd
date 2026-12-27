-- oink.industries
-- lua source: addons/advanced-car-dealer/lua/advancedcardealer/tools/jobcardealer.lua
local TOOL = {}
local CFG = AdvCarDealer.GetConfig
local font = KVS.GetFont
local config = KVS.GetConfig

TOOL.Name = "JOB CAR DEALER"

-- CLIENT
function TOOL:OnSelect( tEntities )
	self.NPC = nil

	if SERVER then return end

	local Preview = ents.CreateClientProp()
	Preview:SetModel( "models/barney.mdl" )
	Preview:SetRenderMode( RENDERMODE_TRANSALPHA )
	Preview:SetColor( Color( 0, 255, 0, 150 ) )
	Preview.FollowTool = true
	Preview:Spawn()

	tEntities.Preview = Preview
end

-- CLIENT
function TOOL:OnDeselect( tEntities )
	self.NPC = nil
end

-- SHARED
function TOOL:OnLeftClick( tEntities )
	if SERVER then return end

	if not self.NPC then
		if not IsValid( tEntities.Preview ) then return end
		self.NPC = {
			vPos = tEntities.Preview:GetPos(),
			aAng = tEntities.Preview:GetAngles(),
		}

		tEntities.Preview:SetModel( "models/hunter/blocks/cube4x8x025.mdl" )
	else
		self:NetMessage( "AddJobGarage",
			{
				NPC = self.NPC,
				Garage = {
					vPos = tEntities.Preview:GetPos() or Vector(),
					aAng = tEntities.Preview:GetAngles() or Angle()
				}
			}
		)

		self.NPCInfos = nil
		tEntities.Preview:SetModel( "models/barney.mdl" )
	end
end

-- SHARED
function TOOL:OnRightClick( tEntities )
	if SERVER then return end

	self.NPC = nil
	if IsValid( tEntities.Preview ) then
		tEntities.Preview:SetModel( "models/barney.mdl" )
	end
end

-- SHARED
function TOOL:Think()
	if SERVER then return end

	local LastMouse
	local this = self

	if vgui.CursorVisible() then return end

	if input.IsMouseDown( MOUSE_RIGHT ) then
		if CurTime() < ( LastMouse or CurTime() ) then return end
		LastMouse = CurTime() + 1

		local eEnt = LocalPlayer():GetEyeTrace().Entity

		if not IsValid( eEnt ) then return end

		if eEnt:GetClass() == "cardealer_garage_job" then
			local dPopup = vgui.Create( 'KVS.Popup' )
				:SetTitle( "Confirmation" )
				:SetContent( "Are you sure you want to do this? You will remove this Job car dealer." )
				:SetMainColor( config('vgui.color.dark_red') )
				:SetIcon( font( 'FAS', 50, 'extended' ), 0xf05a )
				:SetSize( 400, 200 )
				:SetBlur( true )
				:SetAcceptText( "Yes" )
				:SetDenyText( "No" )
				:MakePopup()
				:Center()
				:SetAnimation( true )
				:SetAnimationDelay( 0.2 )
			function dPopup:OnAccept()
				this:NetMessage( "RemoveJobGarage", { EntityID = eEnt.GetID and eEnt:GetID() or 0 } )
			end
		end
	elseif input.IsMouseDown( MOUSE_LEFT ) then
		if vgui.CursorVisible() then return end
		if CurTime() < ( LastMouse or CurTime() ) then return end

		LastMouse = CurTime() + 1

		local eEnt = LocalPlayer():GetEyeTrace().Entity

		if not IsValid( eEnt ) then return end

		if eEnt:GetClass() == "cardealer_garage_job" then
			eEnt:OpenEditionMenu( this )
		end					
	end
end

-- CLIENT
function TOOL:DrawHUD()
	local eEnt = LocalPlayer():GetEyeTrace().Entity

	if not IsValid( eEnt ) then return end

	if eEnt:GetClass() == "cardealer_garage_job" then
		draw.SimpleText( "+ Left clic to edit", font( "Montserrat Bold", 18 ), ScrW() / 2, ScrH() / 2 - 12.5, AdvCarDealer.UIColors.light_blue, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		draw.SimpleText( "- Right clic to remove", font( "Montserrat Bold", 18 ), ScrW() / 2, ScrH() / 2 + 12.5, AdvCarDealer.UIColors.light_orange, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end
end

-- SHARED
function TOOL:OnNetReceived( sName, tData )
	if CLIENT then return end

	if sName == "AddJobGarage" then
		local vNPC = tData.NPC.vPos or Vector()
		local aNPC = tData.NPC.aAng or Angle()
		local vGarage = tData.Garage.vPos or Vector()
		local aGarage = tData.Garage.aAng or Angle()

		CFG().JobGarage = CFG().JobGarage or {}
		CFG().JobGarage[ game.GetMap() ] = CFG().JobGarage[ game.GetMap() ] or {}
		table.insert( CFG().JobGarage[ game.GetMap() ], {
			Jobs = {},
			NPC = {
				ang = aNPC,
				model = "models/barney.mdl",
				name = "Job Car Dealer",
				pos = vNPC
			},
			SpawnGarage = {
				ang = aGarage,
				pos = vGarage,
			},
			Vehicles = {}
		} )

		for _, eEnt in pairs( AdvCarDealer.JobGarageNPC or {} ) do
			if IsValid( eEnt ) then 
				eEnt:Remove()
			end
		end
		for iId, tInfos in pairs( CFG().JobGarage[ game.GetMap() ] ) do
			if not tInfos.NPC then continue end
			if not tInfos.SpawnGarage then continue end

			local ent = ents.Create( "cardealer_garage_job" )
			if not IsValid( ent ) then continue end
			ent:SetPos( tInfos.NPC.pos )
			ent:SetAngles( tInfos.NPC.ang )
			ent:Spawn()
			ent:SetModel( tInfos.NPC.model or "models/barney.mdl" )
			ent:SetGName( tInfos.NPC.name or "Job Garage" )
			ent:SetID( iId )
			ent.GarageSpawn = tInfos.SpawnGarage

			AdvCarDealer.JobGarageNPC = AdvCarDealer.JobGarageNPC or {}
			table.insert( AdvCarDealer.JobGarageNPC, ent )
		end
	elseif sName == "RemoveJobGarage" then
		local iID = tData.EntityID or -1

		CFG().JobGarage = CFG().JobGarage or {}
		CFG().JobGarage[ game.GetMap() ] = CFG().JobGarage[ game.GetMap() ] or {}
		CFG().JobGarage[ game.GetMap() ][ iID ] = nil
		
		if  AdvCarDealer.JobGarageNPC and  AdvCarDealer.JobGarageNPC then
			for _, eEnt in pairs( AdvCarDealer.JobGarageNPC or {} ) do
				if IsValid( eEnt ) and isfunction( eEnt.GetID ) and eEnt:GetID() == iID then 
					eEnt:Remove()
				end 
			end 
		end
	elseif sName == "EditJobGarage" then
		local iID = tData.EntityID or -1
		local tInfos = tData.Infos or {}

		if not istable( tInfos or 1 ) or table.IsEmpty( tInfos ) then return end

		CFG().JobGarage = CFG().JobGarage or {}
		CFG().JobGarage[ game.GetMap() ] = CFG().JobGarage[ game.GetMap() ] or {}
		CFG().JobGarage[ game.GetMap() ][ iID ] = tInfos or {}
	end 

	AdvCarDealer:SaveConfiguration()
end

return TOOL

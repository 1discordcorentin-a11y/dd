-- oink.industries
-- lua source: addons/advanced_robbery/lua/weapons/advancedrobbery_robbery_bag/shared.lua
SWEP.ViewModelFlip 			= false
SWEP.Author					= 'Venatuss'
SWEP.Instructions			= 'Click to use'

SWEP.WorldModel				= ''
SWEP.ViewModel 				= 'models/weapons/c_smg1.mdl'

SWEP.UseHands				= false

SWEP.Spawnable				= false
SWEP.AdminSpawnable			= false

SWEP.Primary.Damage         = 0
SWEP.Primary.ClipSize		= -1
SWEP.Primary.DefaultClip	= -1
SWEP.Primary.Automatic		= false
SWEP.Primary.Ammo			= 'none'
SWEP.Primary.Delay 			= 1

SWEP.Secondary.ClipSize		= -1
SWEP.Secondary.DefaultClip	= -1
SWEP.Secondary.Automatic	= false
SWEP.Secondary.Ammo			= 'none'

SWEP.Category				= 'Advanced Robbery'
SWEP.PrintName				= 'Bag'
SWEP.Slot					= 1
SWEP.SlotPos				= 1
SWEP.DrawAmmo				= false
SWEP.DrawCrosshair			= true

SWEP.BackpackModel = 'models/sterling/ajr_backpack.mdl'
SWEP.MaxWeight = 30

function SWEP:PrimaryAttack()
end

function SWEP:SecondaryAttack()
	if CLIENT then return end
	
	if not IsValid( self.Owner ) then self:Remove() end
	
	local bag = ents.Create('advancedrobbery_robbery_bag_base')
	if not IsValid( bag ) then return end
	
	local trace = {}
	trace.start = self.Owner:EyePos()
	trace.endpos = trace.start + self.Owner:GetAimVector() * 80
	trace.filter = self.Owner

	local tr = util.TraceLine(trace)
	
	bag.BagWeight = self:GetBagWeight()
	bag:SetPos( tr.HitPos )
	bag:Spawn()
	bag:SetModel( self:GetBagModel() )
	bag:SetColor( string.ToColor( self:GetBagColor() ) )
	self:Remove()
	bag.ListJewelry = self.Owner.ListJewelry or {}

	self.Owner.ListJewelry = {}
	AdvancedRobbery.Networking:Send( 'AdvancedRobbery:SendJewelryListToPlayer', self.Owner, self.Owner.ListJewelry )
end

function SWEP:SetupDataTables()
	self:NetworkVar( 'String', 0, 'BagModel' )
	self:NetworkVar( 'String', 1, 'BagColor' )
	self:NetworkVar( 'Float', 0, 'BagWeight' )

	if SERVER then
		self:SetBagModel( 'models/sterling/ajr_backpack.mdl' )
		self:SetBagColor( string.FromColor( Color( 255, 255, 255, 255 ) ) )
		self:SetBagWeight( 30 )
	end
end

function SWEP:ShouldDropOnDie()
	return false
end

function SWEP:Reload()
end 

function SWEP:Initialize()

	self:SetHoldType( 'normal' )
	
	AdvancedRobbery.PlayersWithBackpack = AdvancedRobbery.PlayersWithBackpack or {}
	AdvancedRobbery.PlayersWithBackpack[ self.Owner ] = true
	
end

function SWEP:Deploy()
    if CLIENT or not IsValid(self:GetOwner()) then return true end
	
    self:GetOwner():DrawWorldModel(false)
	
	local owner = self:GetOwner()
	
    return true
end

function SWEP:OnRemove()
	if SERVER then
		local pOwner = self:GetOwner()
		if not IsValid( pOwner ) then return end
		AdvancedRobbery.Networking:Send( 'AdvancedRobbery:SendJewelryListToPlayer', pOwner, {} )
	end
		
	AdvancedRobbery.PlayersWithBackpack[ self.Owner ] = nil
end

-- AUDIT : ces deux callbacks etaient aussi enregistres cote serveur ; un client pouvait
-- les declencher et faire planter le code serveur ( LocalPlayer() / ASR inexistants ).
if CLIENT then

AdvancedRobbery.Networking:Receive( 'AdvancedRobbery:SendJewelryListToPlayer', function( tJewelry )
	LocalPlayer().ListJewelry = tJewelry
end )

AdvancedRobbery.Networking:Receive( 'AdvancedRobbery:SendShowcaseInfos', function( iIndex, tInfos )
	if not tInfos then return end
	
	ASR.RobberyInfos[ iIndex ] = tInfos
	if tInfos.Robbed == false then
		ASR.RobberyInfos[ iIndex ].ShouldUpdate = true
	end
end )

end

-- TODO
-- hook.Add('SetupMove', 'AdvancedRobbery:slowPeopleDown', function(ply, mv) 
 
--     if not ply:HasWeapon('advancedrobbery_robbery_bag') or not ply.ListJewelry or #ply.ListJewelry <= 0 then return end 
 
-- 	if not AdvancedRobbery.Config.BagSlowdownType or AdvancedRobbery.Config.BagSlowdownType == 0 then return end 
 
-- 	local speed = mv:GetMaxClientSpeed() / 1.7 
 
-- 	if AdvancedRobbery.Config.BagSlowdownType == 1 then 
 
-- 		local ttweight = AdvancedRobbery_GetBagWeight() or 0 
 
-- 		speed = Lerp(ttweight / AdvancedRobbery.Config.BagWeightMax, mv:GetMaxClientSpeed(), speed) 
 
-- 	end 
 
-- 	mv:SetMaxClientSpeed(speed) 
	 
-- end)

function SWEP:Holster()
    return true
end

function SWEP:PreDrawViewModel()
    return true
end

local blur = Material( 'pp/blurscreen' )
local function DrawBlur( x, y, w, h, amount )
	surface.SetDrawColor( 255, 255, 255, 255 )
	surface.SetMaterial( blur )

	for i = 1, 3 do
		blur:SetFloat( '$blur', ( i / 3 ) * ( amount or 6 ) )
		blur:Recompute()

		render.UpdateScreenEffectTexture()

		render.SetScissorRect( x, y, x + w, y + h, true )
			surface.DrawTexturedRect( 0, 0, ScrW(), ScrH() )
		render.SetScissorRect( 0, 0, 0, 0, false )
	end
end


function SWEP:DrawHUD()

	LocalPlayer().ListJewelry = LocalPlayer().ListJewelry or {}

	if table.Count( LocalPlayer().ListJewelry or {} ) ~= 0 then
		
		local iLine = 1
		local iLineTall = 17
		local iLineLeftMargin = 40
	
		
		local iWeight = AdvancedRobbery_GetBagWeight( self.Owner ) or 0

		local tListTexts = {}

		for k, v in pairs( LocalPlayer().ListJewelry[ 'jewelry' ] or {}  ) do
		
			local name = Jewelry_Robbery.Config.ListJewelry[k].name or 'No name'
			table.insert( tListTexts, name .. " x " .. v.number)
			iLine = iLine + 1
			
		end
		for k, v in pairs( LocalPlayer().ListJewelry[ 'showcase' ] or {}  ) do
			for sModel, tInfos in pairs( v ) do
				local sName = tInfos.name
				local iWeightObject = tInfos.weight

				table.insert( tListTexts, sName .. " x " .. tInfos.number)
				iLine = iLine + 1
			end
		end	

		local iSizeY = 30 + iLineTall * iLine
		
		DrawBlur( 30, 30, 260, iSizeY, 6 )
		draw.RoundedBox( 0, 30, 30, 260, iSizeY, Color( 0, 0, 0, 200 ) )

		local x, y = draw.SimpleText( AdvancedRobbery.Language[AdvancedRobbery.Lang][ 1 ], "AdvancedRobbery.Font22b", 40, 40, Color( 255, 255, 255, 255 ) )
		draw.SimpleText( '( ' .. iWeight .. '/' .. ( self:GetBagWeight() or 30 ) .. 'kg )', "AdvancedRobbery.Font22b", 5 + 40 + x, 40 + y / 2, Color( 255, 255, 255, 255 ), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		
		for k, v in ipairs( tListTexts ) do
			draw.SimpleText( v, "AdvancedRobbery.Font17", iLineLeftMargin, 50 + iLineTall * k, Color( 255, 255, 255, 255 ) )
		end
	end
end

if CLIENT then 
 
	-- draw the backpack 
	AdvancedRobbery.Backpacks = AdvancedRobbery.Backpacks or {} 
 
	hook.Add('PreRender', 'PreRender.ShowcaseRobbery', function() 
		--At first we search if players have no backpacks 
		for pPlayer, bool in pairs( AdvancedRobbery.PlayersWithBackpack or {} ) do 
			if IsValid( pPlayer ) and pPlayer:IsPlayer() and pPlayer:HasWeapon( 'advancedrobbery_robbery_bag' ) and pPlayer:Alive()  
			and ( pPlayer ~= LocalPlayer() or LocalPlayer():ShouldDrawLocalPlayer() ) and not IsValid( pPlayer.BackpackShowcaseModel ) then 
				local eBackpack = ClientsideModel( pPlayer:GetWeapon( 'advancedrobbery_robbery_bag' ):GetBagModel() or pPlayer.BackpackModel or 'models/sterling/ajr_backpack.mdl' ) 
				eBackpack:SetSkin( 1 )
				eBackpack:SetColor( string.ToColor( pPlayer:GetWeapon( 'advancedrobbery_robbery_bag' ):GetBagColor() ) )
				eBackpack:SetModelScale( 0.85 ) 
 
				local iBoneid = pPlayer:LookupBone( 'ValveBiped.Bip01_Neck1' ) or 0 
				local vBonepos = pPlayer:GetBonePosition( iBoneid ) 
 
				eBackpack:SetPos( vBonepos ) 
				eBackpack.owner = pPlayer 
 
				pPlayer.BackpackShowcaseModel = eBackpack 
				table.insert( AdvancedRobbery.Backpacks, eBackpack ) 
			elseif not IsValid( pPlayer ) or not pPlayer:HasWeapon( 'advancedrobbery_robbery_bag' ) then 
				AdvancedRobbery.PlayersWithBackpack[ pPlayer ] = nil 
			end 
		end 
 
		for _, eBag in pairs( AdvancedRobbery.Backpacks ) do 
			if not IsValid( eBag ) or not IsValid( eBag.owner ) or not eBag.owner:IsPlayer() 
			or not eBag.owner:Alive() or not eBag.owner:HasWeapon( 'advancedrobbery_robbery_bag' )  
			or (eBag.owner == LocalPlayer() and not LocalPlayer():ShouldDrawLocalPlayer() ) then 
				SafeRemoveEntity( eBag ) 
				AdvancedRobbery.Backpacks[ _ ] = nil 
			else 
				--Everything's ok here, backpack is created and owner is ok 
				local iBoneid = eBag.owner:LookupBone( 'ValveBiped.Bip01_Neck1' ) or 0 
				local vBonepos, aBoneang = eBag.owner:GetBonePosition( iBoneid ) 
				local sModel = eBag.owner:GetWeapon( 'advancedrobbery_robbery_bag' ):GetBagModel() or eBag.owner.BackpackModel or 'models/sterling/ajr_backpack.mdl'
				local vPos, aAng = LocalToWorld( ( AdvancedRobbery.BagPos[ sModel ] and AdvancedRobbery.BagPos[ sModel ].Position ) or Vector( -10.5, 0,0 ), ( AdvancedRobbery.BagPos[ sModel ] and AdvancedRobbery.BagPos[ sModel ].Angle ) or Angle( 0, 120, 90 ), vBonepos, aBoneang) 
 
				eBag:SetPos( vPos ) 
				eBag:SetAngles( aAng ) 
			end 
		end 
	end) 
 
end


-- oink.industries
-- lua source: addons/kvn_event/lua/effects/atmos_snow/init.lua

local dieTime = CreateClientConVar( "atmos_cl_snowdietime", 6, true, false );
local snowRadius = CreateClientConVar( "atmos_cl_snowradius", 1200, true, false );
local snowCount = CreateClientConVar( "atmos_cl_snowperparticle", 20, true, false );
local snowHeightMax = CreateClientConVar( "atmos_cl_maxsnowheight", 300, true, false );

local SnowMat = Material( "atmos/snow" );

local function snowCollide( part, partPos )

	part:SetDieTime( 0 );

end

-- KAVEN (09/10/2026) : le CEffectData recu par Init n'est valable que pendant Init
-- (« Tried to use a NULL CEffectData! » a chaque image ensuite, chez 124 joueurs le
-- 08/10). Think se sert d'une copie Lua qui offre les memes methodes.
local function kavenCopieEffet( data )
	local copie = { origine = data:GetOrigin(), rayon = data:GetRadius(), force = data:GetMagnitude() };
	function copie:GetOrigin() return self.origine; end
	function copie:SetOrigin( v ) self.origine = v; end
	function copie:GetRadius() return self.rayon; end
	function copie:GetMagnitude() return self.force; end
	return copie;
end

function EFFECT:Init( data )

		if ( !self.em2D ) then

			self.em2D = ParticleEmitter( data:GetOrigin() );

		end

		self.Data = kavenCopieEffet( data );
		self.Live = true;
		
		--atmos_log( string.format( "EFFECT:Init() snow magnitude is %s\n", tostring( data:GetMagnitude() ) ) );

end

function EFFECT:Think()

	if ( !AtmosSnowing ) then

		self:Die();

	end

	local data = self.Data;
	local snowHeightMin = AtmosHeightMin or snowHeightMax:GetInt();

	--[[
	if ( !debugprintz ) then
		
		timer.Simple( 1, function()
			
			atmos_log( string.format( "snow data:GetMagnitude returned %s..\n", tostring( data:GetMagnitude() ) ) );
			
		end );
		
		debugprintz = true;
		
	end
	--]]
	
	data:SetOrigin( LocalPlayer():GetPos() );

	if ( self.em2D:GetPos() != data:GetOrigin() ) then

		self.em2D:SetPos( data:GetOrigin() );

	end

	for i = 1, snowCount:GetInt() do

		local r = math.random( 0, snowRadius:GetInt() );
		local s = math.random( -180, 180 );
		local pos = data:GetOrigin() + Vector( math.cos( s ) * r, math.sin( s ) * r, math.min( snowHeightMax:GetInt(), snowHeightMin ) );

		if ( atmos_Outside( pos ) ) then

			local p = self.em2D:Add( SnowMat, pos );
			p:SetVelocity( Vector( 20 + math.random( -5, 5 ), 20 + math.random( -5, 5 ), -80 ) );
			p:SetRoll( math.random( -360, 360 ) );
			p:SetDieTime( dieTime:GetInt() );
			p:SetStartAlpha( 200 );
			p:SetStartSize( 1 );
			p:SetEndSize( 1 );
			p:SetColor( 255, 255, 255 );
			p:SetCollide( true );
			p:SetCollideCallback( snowCollide );

		end

	end

	if ( !self.Live and self.em2D ) then

		self.em2D:Finish();

	end

	return self.Live;

end

function EFFECT:Die()

	self.Live = false;

end

function EFFECT:Render() end


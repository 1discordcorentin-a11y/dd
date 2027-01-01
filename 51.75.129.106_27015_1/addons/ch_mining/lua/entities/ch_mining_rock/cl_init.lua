-- oink.industries
-- lua source: addons/ch_mining/lua/entities/ch_mining_rock/cl_init.lua
include( "shared.lua" )

function ENT:DrawTranslucent()
	self:DrawModel()
	
	if not CH_Mining.Rocks[ self:GetMineralType() ] then
		return
	end
	
	local ply = LocalPlayer()
	
	if ply:GetPos():DistToSqr( self:GetPos() ) >= CH_Mining.Config.DistanceTo3D2D then
		return
	end
	
	local scale = self:GetModelScale()
	local to_add = 73
	
	if scale < 0.6 then
		to_add = 84
	elseif scale < 0.8 then
		to_add = 78
	elseif scale > 1 then
		to_add = 72
	end
	
	local pos = self:GetPos() + self:GetUp() * ( scale * to_add )
	
	local ang = self:GetAngles()
	local angeyes = ply:EyeAngles()

	ang:RotateAroundAxis( ang:Forward(), 90 )
	ang:RotateAroundAxis( ang:Right(), -90 )
	
	local durability_percent = math.Round( math.Clamp( self:GetDurabilityLeft() / self:GetStartDurability() * 100, 0, 100 ), 2 )
	
	local rock_color_black = Color( 0, 0, 0, self:GetColor().a )
	local rock_color_white = Color( 255, 255, 255, self:GetColor().a )
	local rock_color = Color( self:GetColor().r, self:GetColor().g, self:GetColor().b, self:GetColor().a )
	
	cam.Start3D2D( pos, Angle( 0, angeyes.y - 90, 90 ), 0.025 )
		draw.SimpleTextOutlined( CH_Mining.LangString( self:GetMineralType() ), "CH_Mining_Font_3D2D_300", 0, 0, rock_color, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, rock_color_black )
		
		draw.SimpleTextOutlined( CH_Mining.LangString( "Minerals" ) ..": ".. self:GetMineralsLeft() .. " / ".. self:GetStartMinerals(), "CH_Mining_Font_3D2D_120", 0, 140, rock_color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 3, rock_color_black ) -- 76561198300513464
		
		draw.SimpleTextOutlined( CH_Mining.LangString( "Durability" ) ..": ".. durability_percent .."%", "CH_Mining_Font_3D2D_100", 0, 240, rock_color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 3, rock_color_black )
	cam.End3D2D()
end

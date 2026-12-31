-- oink.industries
-- lua source: lua/autorun/sh_stalker_gas_mask_addon_v92.lua

local function GasMaskDeathCleanup()
	for _,_P in pairs( player.GetAll() ) do
		if ((!_P:Alive()) or (!IsValid(_P))) and _P:GetNWBool( "STALKER_PlyGasMaskOn" ) != false then
			if CLIENT then
				RunConsoleCommand( "pp_mat_overlay", "" )
				_P.MaskMDL = _P.MaskMDL or ClientsideModel( "models/gmod4phun/w_contagion_gasmask_equipped.mdl", RENDERGROUP_BOTH)
				local MaskMDL = _P.MaskMDL	
				MaskMDL:Remove()
			end
			if SERVER then
				_P:SetNWBool( "STALKER_PlyGasMaskOn", false )
			end
		end
	end
end

timer.Create( "STALKERGasMaskDeathRemovalTimer", 2, 0, GasMaskDeathCleanup )


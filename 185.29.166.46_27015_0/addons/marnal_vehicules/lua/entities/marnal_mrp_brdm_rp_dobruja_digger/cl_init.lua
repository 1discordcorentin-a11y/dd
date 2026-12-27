-- oink.industries
-- lua source: addons/marnal_vehicules/lua/entities/marnal_mrp_brdm_rp_dobruja_digger/cl_init.lua
local MarnalPackChemins = MarnalPackChemins or include("marnal_pack/chemins.lua")
include("shared.lua")
include("sh_turret.lua")
include("cl_optics.lua")
include("cl_tankview.lua")
include("cl_attached_playermodels.lua")

LVS:AddHudEditor( "Fuel", ScrW() - 680, ScrH() - 85,  220, 75, 220, 75, "Fuel", 
	function( self, vehicle, X, Y, W, H, ScrX, ScrY, ply )
		if not vehicle.LVSHudPaintFuelText then return end

		vehicle:LVSHudPaintFuelText( X, Y, W, H, ScrX, ScrY, ply )
	end
)
function ENT:LVSHudPaintFuelText( X, Y, W, H, ScrX, ScrY, ply )
	local Fuel = self:GetFuelTank():GetFuel()
	local Col = Fuel <= 1 and color_white or Color(0,0,0,255)
	local hX = X + W - H * 0.5
	local hY = Y + H * 0.25 + H * 0.25

	surface.SetMaterial( MarnalPackChemins.Material(Material( "marnal_mrp/vehicles/icon/fuel.png" )) )
	surface.SetDrawColor( 0, 0, 0, 200 )
	surface.DrawTexturedRectRotated( hX + 1, hY + 1, H * 0.4, H * 0.4, 0 )
	surface.SetDrawColor( color_white )
	surface.DrawTexturedRectRotated( hX - 1, hY - 1, H * 0.4, H * 0.4, 0 )

	self:LVSDrawCircle( hX, hY, H * 0.35, Fuel )
	draw.DrawText( math.Round(self:GetFuelTank():GetFuel() * 100,1).."%", "LVS_FONT_HUD_LARGE", X + 57, Y + 20, color_white, TEXT_ALIGN_LEFT )
end

function ENT:OnEngineActiveChanged( Active )
    if not Active then
        self:EmitSound( "lvs/vehicles/brdm/mzkt_stop.wav", 75, 100,  LVS.EngineVolume )
    end
end

local GearIDtoPose = {
	[-1] = 0,
	[1] = 4,
	[2] = 6,
	[3] = 9,
	[4] = 11,
}

function ENT:UpdatePoseParameters( steer, speed_kmh, engine_rpm, throttle, brake, handbrake, clutch, gear, temperature, fuel, oil, ammeter )
	self:SetPoseParameter( "vehicle_steer", steer )
	self:SetPoseParameter( "tacho_gauge", engine_rpm / 6000 )
	self:SetPoseParameter( "temp_gauge", temperature )
	self:SetPoseParameter( "fuel_gauge", fuel )
	self:SetPoseParameter( "oil_gauge", oil )
	self:SetPoseParameter( "alt_gauge", ammeter )
	self:SetPoseParameter( "vehicle_gauge", speed_kmh / 120 )
	self:SetPoseParameter( "throttle_pedal", throttle )
	self:SetPoseParameter( "brake_pedal", brake )
	self:SetPoseParameter( "handbrake_pedal", handbrake )
	self:SetPoseParameter( "clutch_pedal", clutch )

	self:SetPoseParameter( "gear",  self:QuickLerp( "gear", (GearIDtoPose[ gear ] or 1) ) )
end

function ENT:PreDraw()
	self:DrawGunner()
	return true
end

function ENT:PreDrawTranslucent()
	self:DrawGunner()
	return true
end

local BRDM_FLIR_Active = false
local BRDM_DefMats = {}
local BRDM_DefClrs = {}
local BRDM_next_xray_update = 0

local BRDM_ColorTab = {
	["$pp_colour_addr"] = -.2,
	["$pp_colour_addg"] = 0.15,
	["$pp_colour_addb"] = -.4,
	["$pp_colour_brightness"] = .1,
	["$pp_colour_contrast"] = 2,
	["$pp_colour_colour"] = 0,
	["$pp_colour_mulr"] = 0,
	["$pp_colour_mulg"] = 0.4,
	["$pp_colour_mulb"] = 0,
}

local function BRDM_CleanupXRay()
	hook.Remove("RenderScene", "BRDM_XRay_ApplyMats")
	hook.Remove("RenderScreenspaceEffects", "BRDM_XRay_RenderModify")
	for ent, mat in pairs(BRDM_DefMats) do
		if IsValid(ent) then ent:SetMaterial(MarnalPackChemins.Material(mat)) end
	end
	for ent, clr in pairs(BRDM_DefClrs) do
		if IsValid(ent) then
			ent:SetRenderMode(RENDERMODE_TRANSALPHA)
			ent:SetColor(Color(clr.r, clr.g, clr.b, clr.a))
		end
	end
	BRDM_DefMats = {}
	BRDM_DefClrs = {}
	BRDM_FLIR_Active = false
end

local function BRDM_XRayFX()
	DrawColorModify(BRDM_ColorTab)
	DrawBloom(0, 0, 0, 0, 0, 0, 0, 0, 0)
end

local function BRDM_XRayMat()
	local ct = CurTime()
	if ct < BRDM_next_xray_update then return end
	BRDM_next_xray_update = ct + 0.1
	for k, v in ents.Iterator() do
		if string.sub((v:GetModel() or ""), -3) == "mdl" then
			local col = v:GetColor()
			local r, g, b, a = col.r, col.g, col.b, col.a
			if a > 0 then
				local entmat = v:GetMaterial()
				if v:IsNPC() or v:IsPlayer() then
					if not (r == 255 and g == 255 and b == 255 and a == 255) then
						BRDM_DefClrs[v] = Color(r, g, b, a)
						v:SetColor(Color(255, 255, 255, 255))
					end
					if entmat ~= "marnal/vehicules/mrp/tkn_1s/living" then
						BRDM_DefMats[v] = entmat
						v:SetMaterial("marnal/vehicules/mrp/tkn_1s/living")
					end
				else
					if not (r == 25 and g == 25 and b == 25 and a == 255) then
						BRDM_DefClrs[v] = Color(r, g, b, a)
						v:SetColor(Color(25, 25, 25, 255))
					end
					if entmat ~= "marnal/vehicules/mrp/tkn_1s/prop" then
						BRDM_DefMats[v] = entmat
						v:SetMaterial("marnal/vehicules/mrp/tkn_1s/living")
					end
				end
			end
		end
	end
end

hook.Add("Think", "BRDM_FLIR_Manager", function()
	local ply = LocalPlayer()
	if not IsValid(ply) then
		if BRDM_FLIR_Active then BRDM_CleanupXRay() end
		return
	end
	
	local veh = ply:GetVehicle()
	if not IsValid(veh) then
		if BRDM_FLIR_Active then BRDM_CleanupXRay() end
		return
	end
	
	local base = veh:GetNWEntity("LVS_Entity")
	if not IsValid(base) then base = veh:GetParent() end
	if not IsValid(base) or base:GetClass() ~= "marnal_mrp_brdm_rp_dobruja_digger" then
		if BRDM_FLIR_Active then BRDM_CleanupXRay() end
		return
	end

	local seat = veh
	if IsValid(seat) and seat.GetThirdPersonMode then
		if seat:GetThirdPersonMode() then
			if BRDM_FLIR_Active then
				BRDM_CleanupXRay()
			end
			return
		end
	end

	local isGunnerSeat = false
	if base.GetGunnerSeat and IsValid(base:GetGunnerSeat()) then
		if veh == base:GetGunnerSeat() then
			isGunnerSeat = true
		end
	end

	if not isGunnerSeat then
		if BRDM_FLIR_Active then BRDM_CleanupXRay() end
		return
	end

	local isZooming = ply:lvsKeyDown("ZOOM")

	local flir_on = base:GetNWBool("FLIR", false)
	
	local should_be_active = flir_on and isZooming
	
	if should_be_active and not BRDM_FLIR_Active then
		hook.Add("RenderScene", "BRDM_XRay_ApplyMats", BRDM_XRayMat)
		hook.Add("RenderScreenspaceEffects", "BRDM_XRay_RenderModify", BRDM_XRayFX)
		BRDM_FLIR_Active = true
	elseif not should_be_active and BRDM_FLIR_Active then
		BRDM_CleanupXRay()
	end
end)

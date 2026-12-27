-- oink.industries
-- lua source: addons/marnal_vehicules/lua/entities/lvs_amx10rc/cl_init.lua
local MarnalPackChemins = MarnalPackChemins or include("marnal_pack/chemins.lua")
include("shared.lua")
include("sh_tracks.lua")
include("sh_turret.lua")
include("cl_tankview.lua")
include("cl_optics.lua")
include("cl_attached_playermodels.lua")

if CLIENT then
	local AMX10RC_FLIR_Active = false
	local AMX10RC_DefMats = {}
	local AMX10RC_DefClrs = {}
	local AMX10RC_next_xray_update = 0
	local AMX10RC_PIXELATION_LEVEL = 4
	local AMX10RC_BLUR_LEVEL = 2

	local AMX10RC_PixelRT, AMX10RC_PixelMat
	local AMX10RC_PixelWait = 0
	local AMX10RC_BlurMat = Material("pp/blurscreen")

	local AMX10RC_ColorTab = {
		["$pp_colour_addr"] = -.4,
		["$pp_colour_addg"] = -.1,
		["$pp_colour_addb"] = -.4,
		["$pp_colour_brightness"] = .2,
		["$pp_colour_contrast"] = 1,
		["$pp_colour_colour"] = 0,
		["$pp_colour_mulr"] = 0,
		["$pp_colour_mulg"] = 0,
		["$pp_colour_mulb"] = 0,
	}

	local function AMX10RC_RebuildPixelMaterials()
		if AMX10RC_PixelWait > SysTime() then return end
		local w, h = ScrW(), ScrH()

		AMX10RC_PixelRT = GetRenderTarget("AMX10RC_flir_pixel_rt", w, h, RT_SIZE_NO_CHANGE, MATERIAL_RT_DEPTH_SEPARATE, 1, 0, IMAGE_FORMAT_BGRA8888)
		AMX10RC_PixelMat = CreateMaterial("AMX10RC_flir_pixel_material", "UnlitGeneric", {
			["$basetexture"] = AMX10RC_PixelRT:GetName()
		})
		AMX10RC_PixelMat:SetInt("$flags", bit.bor(AMX10RC_PixelMat:GetInt("$flags"), 32768))
		AMX10RC_PixelWait = SysTime() + 1
	end

	local function AMX10RC_DrawPixelation()
		local pixelLevel = AMX10RC_PIXELATION_LEVEL

		if not pixelLevel or pixelLevel < 2 then return end

		if not AMX10RC_PixelMat or not AMX10RC_PixelRT then
			AMX10RC_RebuildPixelMaterials()
			return
		end

		local w, h = ScrW(), ScrH()

		render.CopyRenderTargetToTexture(render.GetScreenEffectTexture())

		local wDiv, hDiv = math.ceil(w / pixelLevel), math.ceil(h / pixelLevel)
		render.PushRenderTarget(AMX10RC_PixelRT, 0, 0, wDiv, hDiv)
			render.DrawTextureToScreenRect(render.GetScreenEffectTexture(), 0, 0, wDiv, hDiv)
		render.PopRenderTarget()

		surface.SetDrawColor(255, 255, 255)
		surface.SetMaterial(MarnalPackChemins.Material(AMX10RC_PixelMat))

		render.PushFilterMag(1)
			surface.DrawTexturedRect(0, 0, math.ceil(w * pixelLevel), math.ceil(h * pixelLevel))
		render.PopFilterMag()
	end

	local function AMX10RC_DrawBlur()
		local blurLevel = AMX10RC_BLUR_LEVEL

		if not blurLevel or blurLevel <= 0 then return end

		local w, h = ScrW(), ScrH()
		local passes = 3

		for i = 1, passes do
			AMX10RC_BlurMat:SetFloat("$blur", (i / passes) * blurLevel)
			AMX10RC_BlurMat:Recompute()
			render.UpdateScreenEffectTexture()

			surface.SetDrawColor(255, 255, 255, 255)
			surface.SetMaterial(MarnalPackChemins.Material(AMX10RC_BlurMat))
			surface.DrawTexturedRect(0, 0, w, h)
		end
	end

	hook.Add("OnScreenSizeChanged", "AMX10RC_FLIR_Pixelation_Rebuild", AMX10RC_RebuildPixelMaterials)

	local function AMX10RC_CleanupXRay()
		hook.Remove("RenderScene", "AMX10RC_XRay_ApplyMats")
		hook.Remove("RenderScreenspaceEffects", "AMX10RC_XRay_RenderModify")
		for ent, mat in pairs(AMX10RC_DefMats) do
			if IsValid(ent) then ent:SetMaterial(MarnalPackChemins.Material(mat)) end
		end
		for ent, clr in pairs(AMX10RC_DefClrs) do
			if IsValid(ent) then
				ent:SetRenderMode(RENDERMODE_TRANSALPHA)
				ent:SetColor(Color(clr.r, clr.g, clr.b, clr.a))
			end
		end
		AMX10RC_DefMats = {}
		AMX10RC_DefClrs = {}
		AMX10RC_FLIR_Active = false
	end

	local function AMX10RC_XRayFX()
		DrawColorModify(AMX10RC_ColorTab)
		DrawBloom(0, 1, 1, 1, 0, 0, 0, 0, 0)
		AMX10RC_DrawPixelation()
		AMX10RC_DrawBlur()
	end

	local function AMX10RC_XRayMat()
		local ct = CurTime()
		if ct < AMX10RC_next_xray_update then return end
		AMX10RC_next_xray_update = ct + .5
		for k, v in ents.Iterator() do
			if string.sub((v:GetModel() or ""), -3) == "mdl" then
				local col = v:GetColor()
				local r, g, b, a = col.r, col.g, col.b, col.a
				if a > 0 then
					local entmat = v:GetMaterial()
					
					if v:IsVehicle() or v.LVS then

						local engineOn = true

						-- LVS
						if v.GetEngineActive then
							engineOn = v:GetEngineActive()

						elseif v.GetEngineOn then
							engineOn = v:GetEngineOn()

						elseif v.GetActive then
							engineOn = v:GetActive()

						elseif v.IsEngineStarted then
							engineOn = v:IsEngineStarted()
						end
						

						if not engineOn then
							if AMX10RC_DefMats[v] then
								v:SetMaterial(MarnalPackChemins.Material(AMX10RC_DefMats[v]))
								AMX10RC_DefMats[v] = nil
							end

							if AMX10RC_DefClrs[v] then
								local clr = AMX10RC_DefClrs[v]
								v:SetColor(clr)
								AMX10RC_DefClrs[v] = nil
							end

							continue
						end
					end
					
					if v:IsNPC() or v:IsPlayer() then
						if not (r == 255 and g == 255 and b == 255 and a == 255) then
							AMX10RC_DefClrs[v] = Color(r, g, b, a)
							v:SetColor(Color(255, 255, 255, 255))
						end
						if entmat ~= "xray/living" then
							AMX10RC_DefMats[v] = entmat
							v:SetMaterial("xray/living")
						end
					else
						if not (r == 255 and g == 255 and b == 255 and a == 255) then
							AMX10RC_DefClrs[v] = Color(r, g, b, a)
							v:SetColor(Color(255, 255, 255, 255))
						end
						if entmat ~= "xray/prop" then
							AMX10RC_DefMats[v] = entmat
							v:SetMaterial("xray/living")
						end
					end
				end
			end
		end
	end

	hook.Add("Think", "AMX10RC_FLIR_Manager", function()
		local ply = LocalPlayer()

		if not IsValid(ply) then
			if AMX10RC_FLIR_Active then AMX10RC_CleanupXRay() end
			return
		end

		-- Every exit below has the same outcome; test the cheap on-foot case
		-- before ShouldDrawLocalPlayer, which runs the whole hook chain.
		local veh = ply:GetVehicle()

		if not IsValid(veh) then
			if AMX10RC_FLIR_Active then AMX10RC_CleanupXRay() end
			return
		end

		if ply:ShouldDrawLocalPlayer() then
			if AMX10RC_FLIR_Active then
				AMX10RC_CleanupXRay()
			end
			return
		end

		local base = veh:GetNWEntity("LVS_Entity")
		
		if not IsValid(base) then base = veh:GetParent() end
		
		if not IsValid(base) or base:GetClass() ~= "lvs_amx10rc" then
			if AMX10RC_FLIR_Active then AMX10RC_CleanupXRay() end
			return
		end
		
		local driverSeat = base:GetDriverSeat()

		if veh ~= driverSeat then
			if AMX10RC_FLIR_Active then
				AMX10RC_CleanupXRay()
			end
			return
		end

		local flir_on = base:GetNWBool("FLIR", false)
		
		if flir_on and not AMX10RC_FLIR_Active then
			hook.Add("RenderScene", "AMX10RC_XRay_ApplyMats", AMX10RC_XRayMat)
			hook.Add("RenderScreenspaceEffects", "AMX10RC_XRay_RenderModify", AMX10RC_XRayFX)
			AMX10RC_FLIR_Active = true
		elseif not flir_on and AMX10RC_FLIR_Active then
			AMX10RC_CleanupXRay()
		end
	end)
end

function ENT:OnSpawn()
	self:CreateBonePoseParameter( "DriverHatch", self:LookupBone( "driver_hatch" ), nil, Angle(0,-80,0) )
	self:CreateBonePoseParameter( "CommanderHatch", self:LookupBone( "commander_hatch" ), nil, Angle(-110,0,0) )
	self:CreateBonePoseParameter( "GunnerHatch", self:LookupBone( "gunner_hatch" ), nil, Angle(-110,0,0) )
end

local switch = Material("lvs/weapons/change_ammo.png")
local AP = Material("lvs/weapons/bullet_ap.png")
local HE = Material("lvs/weapons/tank_cannon.png")
function ENT:DrawWeaponIcon( PodID, ID, x, y, width, height, IsSelected, IconColor )
	local Icon = self:GetUseHighExplosive() and HE or AP

	surface.SetMaterial( MarnalPackChemins.Material(Icon) )
	surface.DrawTexturedRect( x, y, width, height )

	local ply = LocalPlayer()

	if not IsValid( ply ) or self:GetSelectedWeapon() ~= 3 then return end

	surface.SetMaterial( MarnalPackChemins.Material(switch) )
	surface.DrawTexturedRect( x + width + 5, y + 7, 24, 24 )

	local buttonCode = ply:lvsGetControls()[ "CAR_SWAP_AMMO" ]

	if not buttonCode then return end

	local KeyName = input.GetKeyName( buttonCode )

	if not KeyName then return end

	draw.DrawText( KeyName, "DermaDefault", x + width + 17, y + height * 0.5 + 7, Color(0,0,0,IconColor.a), TEXT_ALIGN_CENTER )
end

function ENT:OnEngineActiveChanged( Active )
	if Active then
		self:EmitSound( "lvs/vehicles/sherman/engine_start.wav", 75, 100,  LVS.EngineVolume )
	else
		self:EmitSound( "vehicles/junker/jnk_stop1.wav", 75, 100,  LVS.EngineVolume )
	end
end

DEFINE_BASECLASS( "lvs_tank_wheeldrive" )

function ENT:CalcViewDirectInput( ply, pos, angles, fov, pod )
	return self:CalcTankView( ply, pos, angles, fov, pod )
end

function ENT:CalcViewDriver( ply, pos, angles, fov, pod )

	angles = ply:EyeAngles()

	return BaseClass.CalcViewDriver( self, ply, pos, angles, fov, pod )
end

function ENT:CalcViewPunch( ply, pos, angles, fov, pod )
	angles = ply:EyeAngles()

	return BaseClass.CalcViewPunch( self, ply, pos, angles, fov, pod )
end

local VIEW_LIFT = Vector(0,0,150)
function ENT:CalcViewOverride( ply, pos, angles, fov, pod )

	pos = pos + VIEW_LIFT * math.abs( math.min( pod:GetUp().z, 0 ) )

	return pos, angles, fov
end

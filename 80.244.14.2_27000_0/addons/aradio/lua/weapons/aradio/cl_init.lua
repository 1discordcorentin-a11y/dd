-- oink.industries
-- lua source: addons/aradio/lua/weapons/aradio/cl_init.lua
include("shared.lua")

local last_open = 0
local vm_pos, vm_ang

local rt = GetRenderTarget("aradio_rt", 640, 256, RT_SIZE_NO_CHANGE, MATERIAL_RT_DEPTH_NONE, bit.bor(2, 256), 0, IMAGE_FORMAT_RGBA8888)
local mat_rt = CreateMaterial( "mat_aradio_rt", "UnlitGeneric", {
	["$basetexture"] = rt:GetName(),
	["$translucent"] = 1,
	["$vertexalpha"] = 1,
	["alpha"] = 1
} )

aradio.cursor_visible = false

local hdr_vec = Vector(0.67, 0.67, 0.67)


// Render Target
local renderClr = Color(255, 255, 255, 25)
local function generateLogo(name, logo)
    local textureName = "ARadioHUDScroll"
    local mat = Material("!" .. textureName)

    // Check if exists
    if !mat:IsError() then
        return mat
    else
        local size = 128 * aradio.screenratio
        local renderTreatment = GetRenderTarget( textureName, size, size )
        local renderTreatmentMat = CreateMaterial( textureName .. "_material", "UnlitGeneric", {
            ['$basetexture'] = renderTreatment:GetName(),
            ["$translucent"] = "1", -- This is necessary to render the RT with alpha channel
        })

        render.PushRenderTarget(renderTreatment)
            render.Clear( 255, 255, 255, 0 )

            cam.Start2D()
                local m = Matrix()
                local center = Vector(size/2, size/2)
                m:Translate(center)
                m:Rotate(Angle(0, 45, 0))
                m:Translate(-center)

                cam.PushModelMatrix(m)
                    draw.SimpleText("A", "Flux_Icon64", size/2, size/2, color_white, 1, 1)
                cam.PopModelMatrix()

            cam.End2D()
        render.PopRenderTarget()

        return renderTreatmentMat
    end
end

function SWEP:PostDrawViewModel(vm)
	self.ViewModelFOV = LocalPlayer():GetFOV()

	local nFOV = self.ViewModelFOV
	nFov = isnumber(nFov) and nFov or 62

	if !aradio.MainDerma or !IsValid(aradio.MainDerma) then
		-- Logique ici
		if !LocalPlayer().aradioChannelID then
			aradio.MainDerma = vgui.Create("aradioFreqCreate")
		else
			aradio.MainDerma = vgui.Create("aradioFreqMenu")
		end

		/* 
		Why not 0, 0 ? Because if we set it to a little value like 0 or 1, if he drag his mouse to the left of the screen and he is playing windowed then
		my code won't detect him going outside, so the mouse will stay and can make your mouse move out of the game
		Don't worry, I will fix this pos later in my rendertarget with matrix
		*/

		aradio.MainDerma:SetPos((ScrW() - 640)*0.1, 100)
	end

	local tAttachment = vm:GetAttachment(1)

	if !tAttachment then return end

	vm_pos = tAttachment.Pos
	vm_ang = tAttachment.Ang

	vm_pos = vm_pos + vm_ang:Right() * -0.1
	vm_ang:RotateAroundAxis( vm_ang:Forward(), -90)
	vm_ang:RotateAroundAxis( vm_ang:Up(), -90)

	local pre_hdr = render.GetToneMappingScaleLinear()
	render.SetToneMappingScaleLinear(hdr_vec)

	cam.Start3D2D(vm_pos, vm_ang, 0.00505) // 0.0075
		surface.SetMaterial(mat_rt)
		surface.SetDrawColor(color_white)
		surface.DrawTexturedRect(-2, 0, 640, 256)
	cam.End3D2D()

	render.SetToneMappingScaleLinear(pre_hdr)
end

// Without DrawHUD ( drawing in viewmodel), we would get big issues where the panel show himself even outside the bounds, like this : https://prnt.sc/121oske
function SWEP:DrawHUD()
	if vm_pos and IsValid(aradio.MainDerma) then
		render.PushRenderTarget( rt )
			// https://www.gitmemory.com/issue/Facepunch/garrysmod-issues/4662/691134213
			// https://wiki.facepunch.com/gmod/render.OverrideAlphaWriteEnable
			render.OverrideAlphaWriteEnable(true, true)
			render.SetWriteDepthToDestAlpha(false)
			render.ClearDepth()
			render.Clear(0, 0, 0, 0)
				cam.Start2D()
					local posx, posy = aradio.MainDerma:GetPos()

					local tr = Matrix()
					tr:Translate(Vector(-posx, -posy, 0))
					cam.PushModelMatrix(tr)

					aradio.MainDerma:MoveToFront()
					aradio.MainDerma:PaintManual()

					if aradio.cursor_visible then
						local hovered_pnl = vgui.GetHoveredPanel()
						if last_open < CurTime() and !aradio.MainDerma:IsHovered() and !aradio.MainDerma:IsChildHovered() and IsValid(hovered_pnl) then
							// Try to get the mouse pos outside the phone
							local tbl_pos = vm_pos:ToScreen()
							tbl_pos.x = tbl_pos.x + gui.MouseX() / 1.5
							tbl_pos.y = tbl_pos.y + gui.MouseY() / 1.5
							input.SetCursorPos(tbl_pos.x, tbl_pos.y)
							aradio.cursor_visible = false

							gui.EnableScreenClicker(false)
							aradio.MainDerma:SetMouseInputEnabled(false)
						end

						local mousex, mousey = input.GetCursorPos()

						draw.SimpleText("d", "aradio_SVG_19", mousex, mousey, color_black, 1, 1)
						draw.SimpleText("d", "aradio_SVG_15", mousex, mousey, color_white, 1, 1)
					end

					cam.PopModelMatrix()
				cam.End2D()
			render.SetWriteDepthToDestAlpha(true)
			render.OverrideAlphaWriteEnable(false)
		render.PopRenderTarget()
	end
end

function SWEP:PrimaryAttack()
	if self:GetOwner() != LocalPlayer() then return end

	gui.EnableScreenClicker(true)

	-- I guess he won't travel +100px with his mouse in 0.03
	-- Using this to prevent the mouse reset instantly, because the setmousepos take some times/frames
	last_open = CurTime() + 0.03

	aradio.cursor_visible = true
	input.SetCursorPos(320, 128)

	if IsValid(aradio.MainDerma) then
		aradio.MainDerma:SetMouseInputEnabled(true)
	end
end

function SWEP:Initialize()
    if aradio.noSignal and !aradio.noSignalSound then
        aradio.noSignalSound = CreateSound(self, "akulla/radio/nosignal.mp3")
        aradio.noSignalSound:PlayEx(0.05, 100)
        aradio.noSignalSound:SetSoundLevel(0)
	end
end

function SWEP:Deploy()
	self:Initialize()
end
-- I don't check if predicted, because I got issue with it on some servers, also because we don't need, even if the function 
-- is called multiples times. I check if the panel is valid
function SWEP:Holster()
	if self:GetOwner() != LocalPlayer() then return end

	if IsValid(aradio.MainDerma) then
		aradio.MainDerma:Remove()

		// timer.simple 0 so weapon selectors, when you select a weapon, doesn't trigger mouse
		timer.Simple(0.5, function()
			if aradio.cursor_visible and (!IsValid(vgui.GetHoveredPanel()) or vgui.GetHoveredPanel():GetName() == "GModBase") then
				gui.EnableScreenClicker(false)
			end
		end)

		if aradio.noSignalSound then
			aradio.noSignalSound:Stop()
			aradio.noSignalSound = nil
		end
	end

	return true
end

function SWEP:OnRemove()
	self:Holster()
end

local lastzoom = 0
function SWEP:SecondaryAttack() 
	if !IsFirstTimePredicted() or lastzoom > UnPredictedCurTime() then return end
	lastzoom = UnPredictedCurTime() + 0.5
	self.aradioZoom = !self.aradioZoom
end

function SWEP:CalcViewModelView(_, _, _, pos, ang)
	if lastzoom > UnPredictedCurTime() then
		local ratio = (lastzoom - UnPredictedCurTime()) * 2
		local newpos = pos + ang:Forward()*-5 + ang:Right()*-1

		if !self.aradioZoom then
			return LerpVector(ratio,  pos, newpos), ang
		else
			return LerpVector(ratio,  newpos, pos), ang
		end
	else
		if self.aradioZoom then
			return pos + ang:Forward()*-5 + ang:Right()*-1, ang
		end
	end
end

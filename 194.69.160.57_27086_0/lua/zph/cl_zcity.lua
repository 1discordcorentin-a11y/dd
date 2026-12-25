-- oink.industries
-- lua source: lua/zph/cl_zcity.lua
-- Камера, що малює тіло гравця замість в'юмоделі (третя особа, drawviewer): рушій не малює руки з телефоном,
-- і гравець бачив порожнє місце. Тут шар рук і телефона малюється вручну, тим самим кодом, що й завжди.

local drawing = false

-- Рушій сам малює в'юмодель (звичайна пісочниця)? Тоді нічого не робимо.
local function EngineDraws()
	return (ZPH.VMEngineFrame or -10) >= FrameNumber() - 1
end

local function DrawLayer(ply, wep, vm)
	local seq = wep.ZPH_VMSeq
	wep:PreDrawViewModel(vm, wep, ply)
	vm:DrawModel()
	-- телефон малюється у ViewModelDrawn; якщо рушій не викликав його сам, викликаємо ми
	if wep.ZPH_VMSeq == seq then wep:ViewModelDrawn(vm) else wep:ZPHRestoreVM() end
	local hands = ply:GetHands()
	if IsValid(hands) and IsValid(hands:GetParent()) then
		if hook.Run("PreDrawPlayerHands", hands, vm, ply, wep) ~= true then
			hands:DrawModel()
		end
		hook.Run("PostDrawPlayerHands", hands, vm, ply, wep)
	end
end

hook.Add("PreDrawEffects", "ZPH_ManualViewModel", function()
	if drawing or EngineDraws() then return end
	local ply = LocalPlayer()
	if not IsValid(ply) or not ply:Alive() then return end
	local wep = ply:GetActiveWeapon()
	if not IsValid(wep) or wep:GetClass() ~= "zph_phone" or not wep.ZPHRestoreVM then return end
	-- знімок камери телефона і чужі камери шару рук не мають
	if ZPH.CameraRendering or ply:GetViewEntity() ~= ply then return end
	if render.GetRenderTarget() ~= nil then return end
	local vm = ply:GetViewModel()
	if not IsValid(vm) then return end

	local eye, ang = EyePos(), EyeAngles()
	local pos, vang = wep:GetViewModelPosition(Vector(eye.x, eye.y, eye.z), Angle(ang.p, ang.y, ang.r))
	vm:SetPos(pos)
	vm:SetAngles(vang)
	vm:InvalidateBoneCache()
	vm:SetupBones()

	drawing = true
	ZPH.ManualVM = true
	ZPH.ManualVMFrame = FrameNumber()
	cam.Start3D(eye, ang, ZPH.TV("projfov"), 0, 0, ScrW(), ScrH(), 1, 500)
	render.DepthRange(0, 0.1) -- як у рушія: руки не втикаються в стіни
	local ok, err = pcall(DrawLayer, ply, wep, vm)
	render.DepthRange(0, 1)
	cam.End3D()
	ZPH.ManualVM = nil
	drawing = false
	if not ok then
		wep:ZPHRestoreVM()
		ErrorNoHalt("[ZPH] manual view model: " .. tostring(err) .. "\n")
	end
end)

-- чи малювався шар вручну щойно (тоді телефон у руці тіла для власника зайвий: він уже перед очима)
function ZPH.ManualVMActive()
	return (ZPH.ManualVMFrame or -10) >= FrameNumber() - 1
end


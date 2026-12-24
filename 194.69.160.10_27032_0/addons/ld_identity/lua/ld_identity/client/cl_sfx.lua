-- oink.industries
-- lua source: addons/ld_identity/lua/ld_identity/client/cl_sfx.lua
-- LD_Identity - fax SFX (printer loop)
LD_Identity = LD_Identity or {}
LD_Identity.SFX = LD_Identity.SFX or {}

local SFX = LD_Identity.SFX

local PRINTER_LOOP = "ambient/levels/labs/equipment_printer_loop1.wav"

local _loop

--[[ StartFax() — demarre le printer loop. ]]
function SFX.StartFax()
	SFX.StopFax(false)

	local ply = LocalPlayer()
	if IsValid(ply) then
		_loop = CreateSound(ply, PRINTER_LOOP)
		if _loop then
			_loop:PlayEx(0.4, 100)
		end
	end
end

--[[ FaxStep(stepIndex) — no-op (API conserve). ]]
function SFX.FaxStep(_stepIndex)
end

--[[ StopFax(success) — coupe le printer. ]]
function SFX.StopFax(_success)
	if _loop then
		_loop:Stop()
		_loop = nil
	end
end

hook.Add("ShutDown", "LD_Identity.SFX", function()
	SFX.StopFax(false)
end)


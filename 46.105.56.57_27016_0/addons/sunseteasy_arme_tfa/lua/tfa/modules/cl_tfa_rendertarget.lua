-- oink.industries
-- lua source: addons/sunseteasy_arme_tfa/lua/tfa/modules/cl_tfa_rendertarget.lua
TFA.DrawingRenderTarget = false

local props = {
	["$translucent"] = 1
}

local TFA_RTMat = CreateMaterial("tfa_rtmaterial", "UnLitGeneric", props) --Material("models/weapons/TFA/shared/optic")
local TFA_RTScreen, TFA_RTScreenO = {}, {}
local tgt
local old_bt
local ply, vm, wep
local w, h
local qualitySizes

local function callFunc()
	if wep.RTCode then
		wep:RTCode(TFA_RTMat, w, h)
	end

	if wep:GetStatL("RTDrawEnabled") then
		wep:CallAttFunc("RTCode", TFA_RTMat, w, h)
	end
end

hook.Add("OnScreenSizeChanged", "TFA_rendertargets", function()
	qualitySizes = nil
	TFA_RTScreen, TFA_RTScreenO = {}, {}
end)

-- SUNSET PERF 22/12/2026 : table de l'arme lue une fois, et la peau (stat recalculee en entier a chaque lecture) gardee tant que ni
-- l'arme ni ses accessoires n'en changent. Pour une arme sans lunette a ecran, le reste de la fonction ne sert a rien.
local ENTITY = FindMetaTable("Entity")
local GetTable, GetSkin, EstValide = ENTITY.GetTable, ENTITY.GetSkin, ENTITY.IsValid
local GetActiveWeapon = FindMetaTable("Player").GetActiveWeapon

local function TFARenderScreen()
	ply = GetViewEntity()

	if not IsValid(ply) or not ply:IsPlayer() then
		ply = LocalPlayer()

		return
	end

	wep = GetActiveWeapon(ply)
	if not EstValide(wep) then return end

	local wep2 = GetTable(wep)
	if not wep2.IsTFAWeapon then return end

	if not IsValid(vm) then
		if not wep2.VMIV(wep) then return end

		vm = wep2.OwnerViewModel
	end

	if not wep2.MaterialCached then
		wep2.MaterialCached = true
		wep2.MaterialCached_V = nil
		wep2.MaterialCached_W = nil
	end

	local vue = wep2.SunsetVuePeau
	local t = RealTime()

	if not vue or vue.gen ~= wep2.SunsetStatsL or vue.peau ~= wep2.Skin or vue.table ~= wep2.MaterialTable_V or t >= vue.fin then
		vue = vue or {}
		wep2.SunsetVuePeau = vue

		vue.valeur = wep2.GetStatL(wep, "Skin")
		vue.matieres = wep2.GetStatL(wep, "MaterialTable_V") and true or false
		vue.gen, vue.peau, vue.table, vue.fin = wep2.SunsetStatsL, wep2.Skin, wep2.MaterialTable_V, t + 0.5
	end

	local skinStat = vue.valeur
	if isnumber(skinStat) then
		if GetSkin(vm) ~= skinStat then
			vm:SetSkin(skinStat)
		end
	end

	if vue.matieres and not wep2.MaterialCached_V then
		wep.MaterialCached_V = {}
		vm:SetSubMaterial()
		local collectedKeys = table.GetKeys(wep:GetStatL("MaterialTable_V"))
		table.Merge(collectedKeys, table.GetKeys(wep:GetStatL("MaterialTable")))

		for _, k in pairs(collectedKeys) do
			if k ~= "BaseClass" then
				local v = wep:GetStatL("MaterialTable_V")[k]

				if not wep.MaterialCached_V[k] then
					vm:SetSubMaterial(k - 1, v)
					wep.MaterialCached_V[k] = true
				end
			end
		end
	end

	if not (wep2.RTCode ~= nil or wep2.GetStatL(wep, "RTDrawEnabled")) then return end
	w, h = ScrW(), ScrH()

	if not qualitySizes then
		qualitySizes = {
			[0] = h,
			[1] = math.Round(h * 0.5),
			[2] = math.Round(h * 0.25),
			[3] = math.Round(h * 0.125),
		}
	end

	local quality = TFA.RTQuality()

	if wep:GetStatL("RTOpaque") then
		tgt = TFA_RTScreenO[quality]

		if not tgt then
			local size = qualitySizes[quality] or qualitySizes[0]
			tgt = GetRenderTargetEx("TFA_RT_ScreenO_" .. size, size, size, RT_SIZE_NO_CHANGE, MATERIAL_RT_DEPTH_SHARED, 0, CREATERENDERTARGETFLAGS_UNFILTERABLE_OK, IMAGE_FORMAT_RGB888)
			TFA_RTScreenO[quality] = tgt
		end
	else
		tgt = TFA_RTScreen[quality]

		if not tgt then
			local size = qualitySizes[quality] or qualitySizes[0]
			tgt = GetRenderTargetEx("TFA_RT_Screen_" .. size, size, size, RT_SIZE_NO_CHANGE, MATERIAL_RT_DEPTH_SHARED, 0, CREATERENDERTARGETFLAGS_UNFILTERABLE_OK, IMAGE_FORMAT_RGBA8888)
			TFA_RTScreen[quality] = tgt
		end
	end

	TFA.LastRTUpdate = CurTime() + 0.01

	render.PushRenderTarget(tgt)
	render.Clear(0, 0, 0, 255, true, true)

	TFA.DrawingRenderTarget = true
	render.CullMode(MATERIAL_CULLMODE_CCW)
	ProtectedCall(callFunc)
	TFA.DrawingRenderTarget = false

	render.SetScissorRect(0, 0, 0, 0, false)
	render.PopRenderTarget()

	if old_bt ~= tgt then
		TFA_RTMat:SetTexture("$basetexture", tgt)
		old_bt = tgt
	end

	if wep:GetStatL("RTMaterialOverride", -1) >= 0 then
		vm:SetSubMaterial(wep:GetStatL("RTMaterialOverride"), "!tfa_rtmaterial")
	end
end

hook.Remove("PostRender", "TFASCREENS")

hook.Add("PreRender", "TFASCREENS", function()
	if not TFA.RT_DRAWING then
		TFA.RT_DRAWING = true
		TFARenderScreen()
		TFA.RT_DRAWING = false
	end
end)

TFA.RT_DRAWING = false


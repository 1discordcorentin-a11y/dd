-- oink.industries
-- lua source: lua/zph/cl_tune.lua
-- Q-меню -> Utilities -> Zhekich Phone -> Phone Settings (доступно всім, зберігається локально)
local GEO = { p_cx = true, p_cy = true, p_h = true, projfov = true, scr_flip = true }

-- параметри, що міняють розмір екрана, потребують перевідкриття телефона
local function Reopen()
	timer.Create("ZPH_TuneReopen", 0.35, 1, function()
		if not IsValid(ZPH.Phone) then return end
		local w = LocalPlayer():GetActiveWeapon()
		ZPH.Close()
		if IsValid(w) and w:GetClass() == "zph_phone" and ZPH_TryOpen then ZPH_TryOpen() end
	end)
end

-- Налаштування позиції телефона й руки ЛОКАЛЬНІ: кожен гравець зберігає свої в data/zph_tune_local.txt.
-- Сервер шле лише базові значення (data/zph_tune.txt на сервері), локальні їх перекривають.
local LOCAL_FILE = "zph_tune_local.txt"
ZPH.ServerTune = ZPH.ServerTune or {}

local function ReadLocal()
	if not file.Exists(LOCAL_FILE, "DATA") then return {} end
	return ZPH.SanTune(util.JSONToTable(file.Read(LOCAL_FILE, "DATA") or "") or {})
end

local localTune = ReadLocal()

local function Rebuild()
	local t = table.Copy(ZPH.ServerTune or {})
	for k, v in pairs(localTune) do t[k] = v end
	ZPH.Tune = t
end
Rebuild()

local function GeoChanged(old, new)
	for k in pairs(GEO) do
		local o = old[k] if o == nil then o = ZPH.TuneDef[k].d end
		local n = new[k] if n == nil then n = ZPH.TuneDef[k].d end
		if o ~= n then return true end
	end
	return false
end

net.Receive("ZPH_Tune", function()
	local old = ZPH.Tune or {}
	ZPH.ServerTune = net.ReadTable() or {}
	Rebuild()
	if GeoChanged(old, ZPH.Tune) then Reopen() end
end)

local function SaveLocal()
	localTune = {}
	for _, d in ipairs(ZPH.TuneDefs) do
		local v = ZPH.Tune[d.k]
		if v ~= nil then localTune[d.k] = v end
	end
	localTune = ZPH.SanTune(localTune)
	file.Write(LOCAL_FILE, util.TableToJSON(localTune, true))
end

local function Build(panel)
	panel:ClearControls()
	panel:Help("Hold the phone and adjust the sliders to preview. Save keeps them only for YOU (data/zph_tune_local.txt).")

	local grp
	for _, d in ipairs(ZPH.TuneDefs) do
		if d.grp ~= grp then
			grp = d.grp
			local l = panel:Help(grp)
			l:SetFont("DermaDefaultBold")
		end
		if d.bool then
			local cb = panel:CheckBox(d.label)
			cb:SetChecked(ZPH.TV(d.k) >= 0.5)
			cb.OnChange = function(_, v)
				ZPH.Tune[d.k] = v and 1 or 0
				if GEO[d.k] then Reopen() end
			end
		else
			local s = panel:NumSlider(d.label, nil, d.min, d.max, 2)
			s:SetValue(ZPH.TV(d.k))
			s.OnValueChanged = function(_, v)
				ZPH.Tune[d.k] = v
				if GEO[d.k] then Reopen() end
			end
		end
	end

	panel:Help("")
	panel:CheckBox("Show debug overlay (screen frame, fingertip, screen preview)", "zph_debug")

	local save = panel:Button("Save my settings")
	save.DoClick = function()
		SaveLocal()
		notification.AddLegacy("Phone settings saved (only for you)", NOTIFY_GENERIC, 4)
	end

	local reset = panel:Button("Reset to defaults")
	reset.DoClick = function()
		localTune = {}
		file.Delete(LOCAL_FILE)
		Rebuild()
		Reopen()
		Build(panel)
	end

	local reopen = panel:Button("Reopen phone")
	reopen.DoClick = function() Reopen() end
end

hook.Add("PopulateToolMenu", "ZPH_TuneMenu", function()
	spawnmenu.AddToolMenuOption("Utilities", "Zhekich Phone", "zph_tune", "Phone Settings", "", "", Build)
end)


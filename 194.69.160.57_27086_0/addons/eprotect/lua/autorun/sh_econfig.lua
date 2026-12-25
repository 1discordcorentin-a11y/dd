-- oink.industries
-- lua source: addons/eprotect/lua/autorun/sh_econfig.lua
eProtect = eProtect or {}

eProtect.config = eProtect.config or {}
eProtect.config["scURL"] = "https://juste-de-la-rigolade.fr/eprotect/img.php"

slib = slib or {}

slib.getStatement = function(val)
    if isbool(val) then return "bool" end
    if isnumber(val) then return "int" end
    if istable(val) and val.r and val.g and val.b then return "color" end
    if istable(val) then return "table" end
    if isfunction(val) then return "function" end
    if isstring(val) then return "string" end

    return "bool"
end

local callNum = 1
local loadedCalls = {}

local function loadFile(folder, file)
	if string.StartWith(file, "sv_") or string.find(folder, "server") then
		if SERVER then
			include(folder .. file)
			loaded = true
		end
	elseif string.StartWith(file, "sh_") or string.find(folder, "shared") then
		AddCSLuaFile(folder .. file)
		include(folder .. file)
		loaded = true
	elseif string.StartWith(file, "cl_") or string.find(folder, "client") then
		AddCSLuaFile(folder .. file)
		if CLIENT then include(folder .. file) loaded = true end
	end

	if loaded then
		return folder..file
	end
end

slib.loadFolder = function(folder, subdirectories, firstload, lastload, call)
    local files, directories = file.Find(folder .. "*", "LUA")
    loadedCalls[callNum] = loadedCalls[callNum] or {}

    if firstload then
        for k,v in pairs(firstload) do
            local result = loadFile(v[1], v[2])
            if !result then continue end
            loadedCalls[callNum][result] = true
        end
    end

    if lastload then
        for k,v in pairs(lastload) do
            loadedCalls[callNum][v[1]..v[2]] = true
        end
    end

    for k, v in pairs(files) do
        if loadedCalls[callNum][folder..v] then continue end
        loadFile(folder, v)
    end

    if subdirectories then
        for k,v in pairs(directories) do
            slib.loadFolder(folder..v.."/", true, nil, nil, call and call or callNum)
        end
    end

    if lastload then
        for k,v in pairs(lastload) do
            loadFile(v[1], v[2])
        end
    end

    if call then return end
    callNum = callNum + 1
end

slib.oldFunctions = {}

slib.wrapFunction = function(element, funcname, pre, post, returnresult)
	if !slib.oldFunctions[funcname.."Old"] then
		slib.oldFunctions[funcname.."Old"] = element[funcname]
	end

	element[funcname] = function(...)
		local result 

		if pre then
			local callback = pre(...)
			result = returnresult and callback or result
		end

		if isfunction(slib.oldFunctions[funcname.."Old"]) then
			result = slib.oldFunctions[funcname.."Old"](...) or result
		end 

		if post then
			local callback = post(...)
			result = returnresult and callback or result
		end

		return result
	end
end

slib.lang = slib.lang or {}

slib.setLang = function(addon, lang, id, str)
	slib.lang[addon] = slib.lang[addon] or {}
	slib.lang[addon][lang] = slib.lang[addon][lang] or {}

	slib.lang[addon][lang][id] = str
end

slib.getLang = function(addon, lang, id, ...)
	local args = {...}
	local unformatted = slib.lang[addon] and slib.lang[addon][lang] and slib.lang[addon][lang][id]

	if !unformatted then unformatted = slib.lang[addon] and slib.lang[addon]["en"] and slib.lang[addon]["en"][id] or id end

	return table.IsEmpty(args) and unformatted or string.format(unformatted, ...)
end

slib.notify = function(str, ply)
    str = tostring(str)
    if SERVER then
        net.Start("slib.msg")
        net.WriteString(str)
        net.Send(ply)
    elseif CLIENT then
        print(str)
        notification.AddLegacy(str, 0, 5)
    end
end

if SERVER then
	util.AddNetworkString("slib.msg")
else
	slib.getScaledSize = function(num, axis, scale)
		scale = scale or {x = 1, y = 1}

		if axis == "x" then
			num = ScrW() * (num/1920)
			num = num * scale.x
		end

		if axis == "y" or axis == nil then
			num = ScrH() * (num/1080)
			num = num * scale.y
		end

		return math.Round(num)
	end

	slib.cachedFonts = slib.cachedFonts or {}

	slib.createFont = function(fontname, size, thickness, ignorescale)
		size = size or 13
		thickness = thickness or 500
		local identifier = string.gsub(fontname, " ", "_")

		if !fontname or !size or !thickness then return end

		local name = "slib."..identifier..size.."."..thickness
	
		if ignorescale then name = "real_"..name end
	
		if slib.cachedFonts[name] then return name end

		surface.CreateFont( name, {
			font = fontname,
			size = ignorescale and size or slib.getScaledSize(size, "y"),
			weight = thickness,
		})

		slib.cachedFonts[name] = true

		return name
	end

	slib.colorCached = {}

	slib.lerpColor = function(identifier, wantedcolor, multiplier, nolerp)
		wantedcolor = table.Copy(wantedcolor)
		slib.colorCached[identifier] = slib.colorCached[identifier] or wantedcolor
		multiplier = multiplier or 1
		local basespeed = (RealFrameTime() * 3)
		local speed = basespeed * multiplier

		if minspeed then speed = minspeed > speed and minspeed or speed end

		for k,v in pairs(slib.colorCached[identifier]) do
			local percentageleft = math.abs(wantedcolor[k] - v)
			slib.colorCached[identifier][k] = math.Approach(v, wantedcolor[k], speed * (nolerp and 100 or percentageleft))
		end

		return slib.colorCached[identifier]
	end

    slib.numCached = {}

	slib.lerpNum = function(identifier, wantednum, multiplier, nolerp)
		slib.numCached[identifier] = slib.numCached[identifier] or wantednum
		multiplier = multiplier or 1
		local basespeed = (RealFrameTime() * 3)
		local speed = basespeed * multiplier

		local percentageleft = math.abs(wantednum - slib.numCached[identifier])

		slib.numCached[identifier] = math.Approach(slib.numCached[identifier], wantednum, speed * (nolerp and 100 or percentageleft))

		return math.Round(slib.numCached[identifier])
	end

	net.Receive("slib.msg", function(_, ply)
		slib.notify(net.ReadString())
	end)
end

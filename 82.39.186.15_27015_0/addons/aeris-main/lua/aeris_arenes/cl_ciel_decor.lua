-- oink.industries
-- lua source: addons/aeris-main/lua/aeris_arenes/cl_ciel_decor.lua
if game.GetMap() ~= AerisArenes.MAP then return end

local ZMIN, K, LIFT = 10100, 16, 656
local DIR = "models/pokemon/spectre/ciel3d/"
local BIOMES = {
	marais = {
		pieces = {"marais_collines", "foret_montagnes", "crocs", "marais_eau"},
		fog = {192, 226, 204, 62.5, 350, 0.55},
		amb = {{0.62, 0.66, 0.6}, {0.98, 0.95, 0.84}, {0.62, 0.66, 0.6}, {0.98, 0.95, 0.84}, {1.05, 1.04, 0.96}, {0.46, 0.52, 0.5}},
		trees = {
			{"marais_arbre_4", -262.8, -1311.4, 4.2, 251.102},
			{"marais_arbre_1", -287.1, -1333.5, 9.3, 64.5975},
			{"marais_arbre_1", -282.2, -1301.5, 4.6, 82.4071},
			{"marais_arbre_3", -195.3, -1289.0, 2.7, 343.977},
			{"marais_arbre_3", -1457.2, 495.6, 18.7, 46.8308},
			{"marais_arbre_3", -1448.3, 559.3, 29.5, 182.154},
			{"marais_arbre_4", -1480.7, 601.6, 53.8, 145.695},
			{"marais_arbre_3", -1433.1, 501.0, 16.8, 170.347},
			{"marais_arbre_1", -1389.7, 562.2, 17.0, 284.968},
			{"marais_arbre_4", -1416.5, 563.1, 22.9, 269.112},
			{"marais_arbre_1", -474.3, -1598.2, 77.8, 337.429},
			{"marais_arbre_3", -544.1, -1526.2, 111.0, 29.9578},
			{"marais_arbre_4", -530.8, -1543.9, 106.8, 127.157},
			{"marais_arbre_3", -1527.9, -589.6, 80.7, 209.794},
			{"marais_arbre_3", -1544.0, -508.3, 48.5, 166.229},
			{"marais_arbre_3", -1467.6, -479.0, 44.6, 105.16},
			{"marais_arbre_4", -1525.6, -546.2, 65.5, 230.835},
			{"marais_arbre_4", -1539.2, -518.1, 53.1, 62.2739},
			{"marais_arbre_4", -1205.6, -1414.4, 34.1, 133.507},
			{"marais_arbre_3", -1256.6, -1345.5, 33.3, 70.1393},
			{"marais_arbre_3", -1216.1, -1385.7, 30.8, 78.3125},
			{"marais_arbre_4", -1235.2, -1331.8, 22.6, 119.158},
			{"marais_arbre_1", -1170.0, -1401.4, 20.4, 275.214},
			{"marais_arbre_4", -1621.7, 463.4, 31.3, 8.04039},
			{"marais_arbre_3", -1590.9, 433.7, 19.8, 256.885},
			{"marais_arbre_4", -1528.0, 444.9, 16.4, 199.15},
			{"marais_arbre_4", -211.0, -1429.2, 13.5, 196.831},
			{"marais_arbre_3", -248.6, -1489.5, 28.5, 52.8435},
			{"marais_arbre_4", -279.7, -1507.9, 37.6, 353.789},
			{"marais_arbre_4", -227.2, -1473.3, 22.1, 160.131},
			{"marais_arbre_1", -893.3, -1452.2, 21.3, 91.6322},
			{"marais_arbre_3", -941.6, -1495.3, 12.7, 14.2591},
			{"marais_arbre_1", -912.8, -1454.4, 16.6, 264.328},
			{"marais_arbre_2", -896.4, -1478.0, 23.1, 46.8685},
			{"marais_arbre_3", -360.2, -1471.6, 59.3, 98.8466},
			{"marais_arbre_3", -379.2, -1549.1, 62.9, 276.134},
			{"marais_arbre_3", -427.7, -1547.7, 78.3, 262.465},
			{"marais_arbre_3", -394.8, -1557.0, 65.7, 286.107},
			{"marais_arbre_3", -355.9, -1475.8, 58.6, 300.805},
			{"marais_arbre_1", -363.5, -1571.9, 52.3, 135.735},
			{"marais_arbre_1", -1555.1, 370.4, 13.4, 207.147},
			{"marais_arbre_3", -1542.3, 351.8, 15.0, 171.472},
			{"marais_arbre_3", -1603.6, 388.5, 14.7, 71.233},
			{"marais_arbre_3", -1038.3, -1480.4, 4.7, 80.1407},
			{"marais_arbre_3", -965.8, -1526.2, 8.8, 133.378},
			{"marais_arbre_4", -973.1, -1501.1, 7.2, 313.703},
			{"marais_arbre_1", -1001.5, -1507.8, 4.6, 87.1444},
			{"marais_arbre_2", -1019.1, -1531.8, 4.3, 243.256},
			{"marais_arbre_3", -1173.3, -1256.1, 4.1, 227.457},
			{"marais_arbre_3", -1166.0, -1370.9, 13.7, 164.227},
			{"marais_arbre_1", -1206.5, -1319.2, 12.7, 88.409},
			{"marais_arbre_3", -1145.1, -1312.1, 4.4, 258.724},
			{"marais_arbre_4", -1172.2, -1250.5, 4.1, 305.506},
			{"marais_arbre_4", -1222.6, -1332.5, 19.4, 136.546},
			{"marais_arbre_4", -242.0, -1272.9, 2.6, 126.203},
			{"marais_arbre_2", -265.8, -1326.0, 5.9, 49.9982},
		},
	},
	foret = {
		pieces = {"foret_montagnes", "marais_collines", "crocs", "foret_lueurs"},
		fog = {52, 44, 96, 31.25, 325, 0.62},
		amb = {{0.1, 0.11, 0.24}, {0.1, 0.11, 0.24}, {0.1, 0.11, 0.24}, {0.1, 0.11, 0.24}, {0.17, 0.19, 0.38}, {0.06, 0.06, 0.14}},
		trees = {
			{"foret_arbre_a", -867.1, 1382.8, 420.4, 202.574},
			{"foret_arbre_b", -696.3, 1190.9, 281.9, 153.049},
			{"foret_arbre_a", -510.1, 1257.2, 377.6, 214.449},
			{"foret_arbre_b", -273.2, 1310.3, 273.5, 237.971},
			{"foret_arbre_a", 13.4, 1174.7, 317.8, 192.417},
			{"foret_arbre_b", 183.4, 1423.5, 613.3, 247.099},
			{"foret_arbre_a", 467.1, 1364.3, 442.7, 196.312},
			{"foret_arbre_b", 650.7, 1305.6, 444.4, 109.949},
			{"foret_arbre_a", 916.5, 1350.6, 390.9, 11.4114},
			{"foret_arbre_b", -1185.0, 640.7, 198.6, 164.319},
			{"foret_arbre_a", -1232.0, 770.0, 260.3, 148.418},
			{"foret_arbre_b", -1170.9, 830.8, 269.5, 89.879},
			{"foret_arbre_a", -1237.1, 920.7, 411.0, 321.551},
			{"foret_arbre_b", -1173.5, 1000.6, 413.8, 301.274},
		},
	},
	spectre = {
		pieces = {"crocs", "collines", "ilots", "eau", "brume"},
		fog = {58, 48, 82, 156.25, 2125, 0.82},
		amb = {{0.34, 0.29, 0.5}, {0.34, 0.29, 0.5}, {0.34, 0.29, 0.5}, {0.34, 0.29, 0.5}, {0.46, 0.38, 0.66}, {0.2, 0.17, 0.3}},
		trees = {
			{"arbre_arbre_mort_0", 1526.6, -1518.9, 4.9, 279.33},
			{"arbre_arbre_mort_1", 1534.8, -1526.4, 4.9, 249.099},
			{"arbre_arbre_mort_1", 198.6, -2717.4, 4.9, 351.662},
			{"arbre_arbre_mort_geant", 1139.2, -1702.2, 4.9, 173.583},
			{"arbre_arbre_mort_geant", 1135.8, -1697.8, 4.9, 43.7067},
			{"arbre_arbre_mort_2", 1134.5, -1711.0, 4.9, 48.0674},
			{"arbre_arbre_mort_1", 947.3, -1892.6, 4.9, 52.0315},
			{"arbre_arbre_mort_geant", 955.6, -1889.3, 4.9, 316.987},
			{"arbre_arbre_mort_geant", 950.9, -1898.7, 4.9, 236.74},
			{"arbre_arbre_mort_geant", -26.6, -2192.9, 4.9, 291.738},
			{"arbre_arbre_mort_0", -17.7, -2191.6, 4.9, 315.202},
			{"arbre_arbre_mort_1", -11.3, -2236.3, 4.9, 352.941},
			{"arbre_arbre_mort_0", 901.2, -2759.7, 4.9, 31.262},
			{"arbre_arbre_mort_geant", 885.2, -2754.5, 4.9, 294.822},
			{"arbre_arbre_mort_2", 1670.0, -2631.3, 4.9, 224.325},
			{"arbre_arbre_mort_0", -83.8, -2470.0, 4.9, 77.2655},
			{"arbre_saule_mort", -102.8, -2499.8, 4.9, 101.135},
			{"arbre_arbre_mort_1", 1743.1, -1740.6, 4.9, 337.839},
			{"arbre_arbre_mort_2", 1755.5, -1701.8, 4.9, 42.3002},
			{"arbre_saule_mort", 1743.7, -1722.4, 4.9, 186.344},
			{"arbre_arbre_mort_geant", 1869.4, -2684.6, 4.9, 121.205},
			{"arbre_arbre_mort_1", 1866.8, -2708.9, 4.9, 327.481},
			{"arbre_saule_mort", 643.8, -1307.5, 4.9, 52.9093},
			{"arbre_arbre_mort_1", 645.1, -1302.7, 4.9, 130.156},
			{"arbre_arbre_mort_geant", 632.0, -1329.7, 4.9, 338.975},
			{"arbre_arbre_mort_geant", -139.2, -2709.7, 4.9, 146.752},
			{"arbre_arbre_mort_geant", -133.4, -2690.2, 4.9, 208.022},
			{"arbre_arbre_mort_geant", 467.4, -1943.8, 4.9, 135.066},
			{"arbre_arbre_mort_0", 397.2, -2382.1, 4.9, 19.2054},
			{"arbre_arbre_mort_geant", 371.8, -2380.5, 4.9, 85.612},
			{"arbre_arbre_mort_2", 341.9, -2361.6, 4.9, 127.275},
			{"arbre_arbre_mort_geant", -3.2, -1971.1, 4.9, 60.6411},
			{"arbre_arbre_mort_2", 2.1, -1978.8, 4.9, 124.007},
			{"arbre_arbre_mort_1", 13.6, -1517.4, 4.9, 54.4484},
			{"arbre_arbre_mort_1", 997.6, -1709.6, 4.9, 247.282},
			{"arbre_saule_mort", 1028.2, -1710.3, 4.9, 171.537},
			{"arbre_arbre_mort_2", 1014.7, -1729.2, 4.9, 39.5309},
			{"arbre_arbre_mort_2", 542.8, -1105.6, 4.9, 16.9907},
			{"arbre_arbre_mort_0", 1244.3, -2667.4, 4.9, 262.588},
			{"arbre_arbre_mort_0", 1253.8, -2647.2, 4.9, 38.5396},
			{"arbre_arbre_mort_2", 1084.4, -2463.9, 4.9, 205.638},
			{"arbre_arbre_mort_2", 1143.6, -2454.4, 4.9, 254.191},
			{"arbre_arbre_mort_1", 1399.4, -2601.6, 4.9, 306.324},
			{"arbre_saule_mort", 1396.9, -2614.7, 4.9, 215.238},
			{"arbre_arbre_mort_0", 1391.5, -2605.1, 4.9, 190.014},
			{"arbre_arbre_mort_2", 773.6, -2176.7, 4.9, 249.684},
			{"arbre_arbre_mort_1", 750.7, -2169.6, 4.9, 276.326},
			{"arbre_arbre_mort_geant", 756.5, -2157.6, 4.9, 311.171},
			{"arbre_arbre_mort_0", 759.5, -1991.9, 4.9, 119.651},
			{"arbre_arbre_mort_1", 757.8, -2037.9, 4.9, 356.158},
			{"arbre_arbre_mort_geant", 779.3, -2006.6, 4.9, 171.761},
			{"arbre_arbre_mort_1", 564.3, -1618.7, 4.9, 187.877},
			{"arbre_arbre_mort_geant", 539.3, -1621.6, 4.9, 6.83839},
			{"arbre_arbre_mort_1", 582.8, -1606.9, 4.9, 48.6281},
			{"arbre_arbre_mort_1", 1353.6, -2456.2, 4.9, 202.136},
			{"arbre_arbre_mort_1", 1289.1, -2403.1, 4.9, 323.38},
			{"arbre_saule_mort", 1090.3, -1523.5, 4.9, 132.46},
			{"arbre_arbre_mort_geant", 1450.9, -2256.3, 4.9, 65.3118},
			{"arbre_arbre_mort_2", 1026.2, -2669.4, 4.9, 217.248},
			{"arbre_arbre_mort_0", -182.5, -1205.6, 4.9, 165.423},
			{"arbre_saule_mort", 227.4, -1271.7, 4.9, 234.267},
			{"arbre_arbre_mort_2", 1768.0, -1938.5, 4.9, 55.5581},
			{"arbre_arbre_mort_1", 1726.4, -1908.7, 4.9, 282.346},
			{"arbre_arbre_mort_0", 547.1, -2524.4, 4.9, 256.655},
			{"arbre_arbre_mort_2", 583.2, -2516.3, 4.9, 270.153},
			{"arbre_arbre_mort_0", 1549.8, -1736.0, 4.9, 161.696},
			{"arbre_arbre_mort_geant", 1568.5, -1716.3, 4.9, 285.014},
			{"arbre_arbre_mort_0", 1535.0, -1717.0, 4.9, 129.302},
			{"arbre_arbre_mort_0", 1875.6, -2355.5, 4.9, 351.187},
			{"arbre_arbre_mort_1", 1889.3, -2343.7, 4.9, 127.299},
			{"arbre_arbre_mort_2", 1869.7, -1066.9, 4.9, 88.0164},
			{"arbre_arbre_mort_1", 1220.5, -1275.0, 4.9, 155.743},
			{"arbre_arbre_mort_2", 504.8, -1119.6, 4.9, 171.38},
			{"arbre_arbre_mort_0", 937.0, -1256.5, 4.9, 21.9208},
			{"arbre_arbre_mort_geant", 988.9, -1307.4, 4.9, 140.761},
			{"arbre_arbre_mort_2", 1681.4, -1160.6, 4.9, 161.563},
			{"arbre_saule_mort", 1101.3, -1200.3, 4.9, 258.844},
			{"arbre_saule_mort", 1638.7, -1122.7, 4.9, 13.7339},
			{"arbre_saule_mort", 1739.7, -1040.4, 4.9, 32.538},
			{"arbre_arbre_mort_2", 1563.1, -1091.3, 4.9, 213.088},
			{"arbre_arbre_mort_1", 1629.4, -1362.2, 4.9, 245.207},
			{"arbre_saule_mort", 534.4, -1121.3, 4.9, 181.81},
			{"arbre_arbre_mort_geant", 350.6, -1187.3, 4.9, 90.5894},
			{"arbre_arbre_mort_geant", 1279.4, -1045.6, 4.9, 18.8331},
			{"arbre_arbre_mort_geant", 1163.3, -1225.7, 4.9, 114.43},
			{"arbre_arbre_mort_2", 666.6, -1155.0, 4.9, 357.227},
			{"arbre_saule_mort", 1290.4, -1175.3, 4.9, 112.941},
			{"arbre_arbre_mort_0", 1522.6, -1309.3, 4.9, 312.021},
			{"arbre_saule_mort", 1839.3, -1033.6, 4.9, 6.52025},
			{"arbre_arbre_mort_2", 1082.8, -1156.2, 4.9, 236.512},
			{"arbre_arbre_mort_geant", 1486.8, -1080.5, 4.9, 190.553},
			{"arbre_arbre_mort_geant", 1702.6, -1297.9, 4.9, 247.307},
			{"arbre_arbre_mort_geant", 134.1, -1311.5, 4.9, 89.0738},
			{"arbre_arbre_mort_2", 102.1, -1224.4, 4.9, 139.552},
			{"arbre_arbre_mort_0", 673.1, -1235.6, 4.9, 258.112},
			{"arbre_arbre_mort_2", 1517.2, -1224.8, 4.9, 18.7841},
			{"arbre_arbre_mort_geant", 1854.8, -1132.4, 4.9, 13.7831},
			{"arbre_arbre_mort_geant", 317.5, -1199.8, 4.9, 126.402},
			{"arbre_arbre_mort_0", 1344.4, -1368.2, 4.9, 269.127},
			{"arbre_arbre_mort_geant", 665.9, -1255.8, 4.9, 186.267},
			{"arbre_arbre_mort_1", 1381.2, -1314.4, 4.9, 253.567},
			{"arbre_arbre_mort_0", 1406.1, -1275.9, 4.9, 108.066},
			{"arbre_arbre_mort_1", 662.0, -1176.5, 4.9, 240.625},
			{"arbre_arbre_mort_2", 502.4, -1041.2, 4.9, 201.795},
			{"arbre_arbre_mort_geant", 1013.4, -1327.0, 4.9, 183.727},
			{"arbre_saule_mort", 988.2, -1306.6, 4.9, 80.3296},
			{"arbre_arbre_mort_0", 797.2, -1231.3, 4.9, 17.4217},
			{"arbre_arbre_mort_1", 865.7, -1243.1, 4.9, 175.095},
			{"arbre_saule_mort", 1812.0, -1320.3, 4.9, 81.9785},
			{"arbre_arbre_mort_0", 1079.9, -1065.1, 4.9, 78.1451},
		},
	},
}
local SOL = {
	{"sol_marais", {{0.62, 0.66, 0.6}, {0.98, 0.95, 0.84}, {0.62, 0.66, 0.6}, {0.98, 0.95, 0.84}, {1.05, 1.04, 0.96}, {0.46, 0.52, 0.5}}},
	{"sol_foret", {{0.1, 0.11, 0.24}, {0.1, 0.11, 0.24}, {0.1, 0.11, 0.24}, {0.1, 0.11, 0.24}, {0.17, 0.19, 0.38}, {0.06, 0.06, 0.14}}},
	{"sol_spectre", {{0.34, 0.29, 0.5}, {0.34, 0.29, 0.5}, {0.34, 0.29, 0.5}, {0.34, 0.29, 0.5}, {0.46, 0.38, 0.66}, {0.2, 0.17, 0.3}}},
}
local VRAI = {
	{192, 226, 204, 62.5, 350, 0.55},
	{52, 44, 96, 31.25, 325, 0.62},
	{58, 48, 82, 43.75, 406.25, 0.82},
}

local LINE, STRIP, STRIP_END, GATE_Y, GATE_X1 = 0.5774, 900, -2300, 2420, 4243
local RAMP_GORGE, RAMP = 1500, 700
local function nuit(p)
	local x, y = p.x, p.y
	local b = LINE * math.abs(x)
	local ramp = RAMP
	if x < STRIP_END then
		b = b + STRIP
	elseif x <= GATE_X1 then
		b = math.max(b, GATE_Y)
		ramp = RAMP_GORGE
	end
	return math.Clamp((y - b) / ramp, 0, 1)
end
local WEST, EDGE, FONDU = 1154.0, 96, 600
local ENTREES = {{1154, -666}, {1154, -9330}}
local XE0, XE1 = 4243, 5043
local function crepuscule(p)
	local x, y = p.x, p.y
	local dw = x - WEST
	if dw <= 0 then return 0 end
	local ef = math.Clamp((0.57735 * x - y) * 0.866 / EDGE, 0, 1)
	ef = ef + (1 - ef) * math.Clamp((x - XE0) / (XE1 - XE0), 0, 1)
	local edge = math.min(math.Clamp(dw / EDGE, 0, 1), ef)
	if edge <= 0 then return 0 end
	local d = 1e9
	for _, e in ipairs(ENTREES) do
		d = math.min(d, math.sqrt((x - e[1]) ^ 2 + (y - e[2]) ^ 2))
	end
	return math.Clamp(d / FONDU, 0, 1) * edge
end

local models = {}
local function model(name)
	local e = models[name]
	if e == nil or not IsValid(e) then
		e = ClientsideModel(DIR .. name .. ".mdl", RENDERGROUP_OPAQUE)
		if IsValid(e) then
			e:SetNoDraw(true)
			e:DrawShadow(false)
		else
			e = false
		end
		models[name] = e
	end
	return e
end

local view = Vector(0, 0, 0)
hook.Add("RenderScene", "pk_ciel3d_vue", function(origin)
	view = origin
end)

local zero = Angle(0, 0, 0)
local ang = Angle(0, 0, 0)
local pos = Vector(0, 0, 0)
local function draw(b, base, alpha)
	local f, a = b.fog, b.amb
	render.FogMode(MATERIAL_FOG_LINEAR)
	render.FogStart(f[4])
	render.FogEnd(f[5])
	render.FogMaxDensity(f[6])
	render.FogColor(f[1], f[2], f[3])
	render.SuppressEngineLighting(true)
	render.ResetModelLighting(a[5][1], a[5][2], a[5][3])
	for i = 1, 6 do
		render.SetModelLighting(i - 1, a[i][1], a[i][2], a[i][3])
	end
	render.SetLocalModelLights()
	render.SetColorModulation(1, 1, 1)
	render.SetBlend(alpha)
	for _, name in ipairs(b.pieces) do
		local e = model(name)
		if e then
			e:SetPos(base)
			e:SetAngles(zero)
			e:SetupBones()
			e:DrawModel()
		end
	end
	for _, t in ipairs(b.trees) do
		local e = model(t[1])
		if e then
			pos.x, pos.y, pos.z = base.x + t[2], base.y + t[3], base.z + t[4]
			ang.y = t[5]
			e:SetPos(pos)
			e:SetAngles(ang)
			e:SetupBones()
			e:DrawModel()
		end
	end
	render.SetBlend(1)
	render.SuppressEngineLighting(false)
end

local function mix(i, wM, wN, wS)
	return VRAI[1][i] * wM + VRAI[2][i] * wN + VRAI[3][i] * wS
end
local function sol(base, aN, aS)
	local wN, wS, wM = aN, aS * (1 - aN), (1 - aS) * (1 - aN)
	render.FogMode(MATERIAL_FOG_LINEAR)
	render.FogStart(mix(4, wM, wN, wS))
	render.FogEnd(mix(5, wM, wN, wS))
	render.FogMaxDensity(mix(6, wM, wN, wS))
	render.FogColor(mix(1, wM, wN, wS), mix(2, wM, wN, wS), mix(3, wM, wN, wS))
	render.SuppressEngineLighting(true)
	render.SetColorModulation(1, 1, 1)
	render.SetBlend(1)
	for _, g in ipairs(SOL) do
		local e = model(g[1])
		if e then
			local a = g[2]
			render.ResetModelLighting(a[5][1], a[5][2], a[5][3])
			for i = 1, 6 do
				render.SetModelLighting(i - 1, a[i][1], a[i][2], a[i][3])
			end
			render.SetLocalModelLights()
			e:SetPos(base)
			e:SetAngles(zero)
			e:SetupBones()
			e:DrawModel()
		end
	end
	render.SuppressEngineLighting(false)
end

local sN, sS = nil, nil
local lx, ly, lz
local base = Vector(0, 0, 0)
hook.Add("PostDrawOpaqueRenderables", "pk_ciel3d", function(depth, sky, sky3d)
	if not sky3d or depth then return end
	local p = view
	if p.z < ZMIN then
		sN, sS = nil, nil
		return
	end
	local tN, tS = nuit(p), crepuscule(p)
	local jump = lx ~= nil and (p.x - lx) ^ 2 + (p.y - ly) ^ 2 + (p.z - lz) ^ 2 > 2250000
	lx, ly, lz = p.x, p.y, p.z
	if sN == nil or jump then sN, sS = tN, tS end
	local k = math.min(1, FrameTime() * 1.6)
	sN = sN + (tN - sN) * k
	sS = sS + (tS - sS) * k
	local aN, aS = sN * sN * (3 - 2 * sN), sS * sS * (3 - 2 * sS)
	local e = EyePos()
	base.x, base.y, base.z = e.x - p.x / K, e.y - p.y / K, e.z - p.z / K + LIFT
	sol(base, aN, aS)
	if aN >= 0.996 then
		draw(BIOMES.foret, base, 1)
	else
		if aS >= 0.996 then
			draw(BIOMES.spectre, base, 1)
		else
			draw(BIOMES.marais, base, 1)
			if aS > 0.004 then draw(BIOMES.spectre, base, aS) end
		end
		if aN > 0.004 then draw(BIOMES.foret, base, aN) end
	end
	render.FogMode(MATERIAL_FOG_NONE)
end)


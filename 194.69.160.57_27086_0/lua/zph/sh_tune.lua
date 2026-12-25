-- oink.industries
-- lua source: lua/zph/sh_tune.lua
-- Settings положення телефона й руки (кожен гравець налаштовує сам у Q-меню -> Utilities -> Zhekich Phone, зберігається локально)
ZPH.Tune = ZPH.Tune or {}

ZPH.TuneDefs = {
	{ k = "p_cx", d = 0.55, min = 0.20, max = 0.95, label = "Screen position X (right)", grp = "Phone screen position" },
	{ k = "p_cy", d = 0.60, min = 0.20, max = 0.95, label = "Screen position Y (down)", grp = "Phone screen position" },
	{ k = "p_h",  d = 0.68, min = 0.30, max = 0.95, label = "Screen size / distance", grp = "Phone screen position" },
	{ k = "projfov", d = 68.46, min = 40, max = 90, label = "Projection FOV (cursor alignment)", grp = "Phone screen position" },

	{ k = "m_x", d = -0.35, min = -4, max = 4, label = "Model offset right (X)", grp = "Phone model (screen excluded)" },
	{ k = "m_y", d = 0, min = -4, max = 4, label = "Model offset up (Y)", grp = "Phone model (screen excluded)" },
	{ k = "m_z", d = 0, min = -4, max = 4, label = "Model depth (Z)", grp = "Phone model (screen excluded)" },
	{ k = "m_yaw", d = 0, min = -180, max = 180, label = "Rotation: yaw", grp = "Phone model (screen excluded)" },
	{ k = "m_pitch", d = 0, min = -180, max = 180, label = "Rotation: pitch", grp = "Phone model (screen excluded)" },
	{ k = "m_roll", d = 0, min = -180, max = 180, label = "Rotation: roll", grp = "Phone model (screen excluded)" },
	{ k = "scr_flip", d = 1, min = 0, max = 1, bool = true, label = "Flip screen image", grp = "Phone model (screen excluded)" },

	{ k = "g_r", d = 0.56, min = -5, max = 5, label = "Hand offset right (X)", grp = "Hand and thumb" },
	{ k = "g_u", d = -1.87, min = -6, max = 6, label = "Hand offset up (Y)", grp = "Hand and thumb" },
	{ k = "g_f", d = 2.4, min = -2, max = 10, label = "Hand depth behind phone (Z)", grp = "Hand and thumb" },
	{ k = "g_palm", d = 3, min = 0, max = 10, label = "Wrist-to-palm distance", grp = "Hand and thumb" },
	{ k = "g_rot", d = 0, min = -180, max = 180, label = "Hand rotation around view axis", grp = "Hand and thumb" },
}

ZPH.TuneDef = {}
for _, d in ipairs(ZPH.TuneDefs) do ZPH.TuneDef[d.k] = d end

function ZPH.TV(k)
	local v = ZPH.Tune[k]
	if v == nil then v = ZPH.TuneDef[k] and ZPH.TuneDef[k].d or 0 end
	return v
end

function ZPH.SanTune(t)
	local out = {}
	if type(t) ~= "table" then return out end
	for _, d in ipairs(ZPH.TuneDefs) do
		local v = tonumber(t[d.k])
		if v then
			v = math.Clamp(v, d.min, d.max)
			if d.bool then v = (v >= 0.5) and 1 or 0 end
			out[d.k] = math.Round(v, 3)
		end
	end
	return out
end


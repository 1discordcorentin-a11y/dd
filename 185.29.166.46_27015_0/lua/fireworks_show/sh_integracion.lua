-- oink.industries
-- lua source: lua/fireworks_show/sh_integracion.lua
local F = FUEGOS

if (SERVER) then
	function F.Poner(ply, id)
		local ojo = ply:EyePos()
		local frente = Angle(0, ply:EyeAngles().y, 0):Forward()
		local tr = util.TraceLine({start = ojo, endpos = ojo + frente * 85, filter = ply})
		local suelo = util.TraceLine({start = tr.HitPos - frente * (tr.Hit and 26 or 0), endpos = tr.HitPos - Vector(0, 0, 140), filter = ply})
		local ent = ents.Create(F.PIEZA[id].clase)
		if (!IsValid(ent)) then return end
		ent:SetPos(suelo.HitPos + Vector(0, 0, .5))
		ent:SetAngles(Angle(0, ply:EyeAngles().y + 180, 0))
		ent:Spawn()
		ent:Activate()
		ent:SetDe(ply)
		return ent
	end
end

hook.Add("loadCustomDarkRPItems", "fireworks_show", function()
	for _, d in ipairs(F.PIEZAS) do
		DarkRP.createEntity(d.nombre, {
			ent = d.clase,
			model = d.ruta,
			price = F.Config.Prices[d.id],
			max = (d.fija or d.unica) and 1 or F.Config.DarkRPMax,
			cmd = "buyfirework" .. d.id,
			spawn = function(ply) return F.Poner(ply, d.id) end
		})
	end
end)

hook.Add("InitializedPlugins", "fireworks_show", function()
	if (!ix or !ix.item) then return end

	for _, d in ipairs(F.PIEZAS) do
		local ITEM = ix.item.Register("firework_" .. d.id, nil, false, nil, true)
		ITEM.name = d.nombre
		ITEM.description = d.fija and "Runs a whole fireworks show, with countdown." or "Put it on the ground, light the fuse and step back."
		ITEM.model = d.ruta
		ITEM.category = "Fireworks"
		ITEM.width, ITEM.height = (d.fija or d.unica) and 3 or d.alto > 45 and 1 or 1, (d.fija or d.unica) and 2 or d.alto > 45 and 2 or 1
		ITEM.price = F.Config.Prices[d.id]
		ITEM.functions.Place = {
			name = "Place",
			tip = "Puts it on the ground in front of you.",
			icon = "icon16/arrow_down.png",
			OnRun = function(item)
				local ent = F.Poner(item.player, d.id)
				if (!IsValid(ent)) then return false end
				ent.item = item.uniqueID
			end,
			OnCanRun = function(item) return !IsValid(item.entity) end
		}
		if (CLIENT) then ITEM.name = F.C.T(d.id) end
	end
end)


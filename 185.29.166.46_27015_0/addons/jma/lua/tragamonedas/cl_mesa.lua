-- oink.industries
-- lua source: addons/jma/lua/tragamonedas/cl_mesa.lua
local C = TRAGA.C
local R = TRAGA.R

C.vistas = C.vistas or {}

local MODELOS, RUTA = {}, "models/tragamonedas_casino/"
local EJE, LARGO, REPOSO, TIRON = Vector(19.6, -6, 39), 15.6, 14, 66
local BOMBITAS = {Vector(-15.4, -12.21, 69), Vector(-12.6, -12.21, 69), Vector(-9.8, -12.21, 69), Vector(-7, -12.21, 69), Vector(-4.2, -12.21, 69), Vector(-1.4, -12.21, 69), Vector(1.4, -12.21, 69), Vector(4.2, -12.21, 69), Vector(7, -12.21, 69), Vector(9.8, -12.21, 69), Vector(12.6, -12.21, 69), Vector(15.4, -12.21, 69), Vector(16.4, -12.4, 66.36), Vector(16.4, -12.59, 63.73), Vector(16.4, -12.77, 61.1), Vector(15.4, -12.95, 58.5), Vector(12.6, -12.95, 58.5), Vector(9.8, -12.95, 58.5), Vector(7, -12.95, 58.5), Vector(4.2, -12.95, 58.5), Vector(1.4, -12.95, 58.5), Vector(-1.4, -12.95, 58.5), Vector(-4.2, -12.95, 58.5), Vector(-7, -12.95, 58.5), Vector(-9.8, -12.95, 58.5), Vector(-12.6, -12.95, 58.5), Vector(-15.4, -12.95, 58.5), Vector(-16.4, -12.77, 61.1), Vector(-16.4, -12.59, 63.73), Vector(-16.4, -12.4, 66.36), Vector(15.75, -10.65, 51.8), Vector(15.75, -10.65, 49.2), Vector(15.75, -10.65, 46.6), Vector(15.75, -10.65, 44), Vector(15.75, -10.65, 41.4), Vector(15.75, -10.65, 38.8), Vector(15.75, -10.65, 36.2), Vector(-15.75, -10.65, 51.8), Vector(-15.75, -10.65, 49.2), Vector(-15.75, -10.65, 46.6), Vector(-15.75, -10.65, 44), Vector(-15.75, -10.65, 41.4), Vector(-15.75, -10.65, 38.8), Vector(-15.75, -10.65, 36.2)}

local COLORES = {
	navidad = {Color(255, 70, 60), Color(90, 235, 110), Color(255, 214, 120), Color(110, 170, 255)},
	clasica = {Color(255, 214, 130), Color(255, 90, 70)},
	egipto = {Color(255, 206, 100), Color(80, 220, 230)},
	piratas = {Color(255, 190, 90), Color(255, 226, 160)},
	zombies = {Color(150, 255, 70), Color(200, 110, 255)}
}
local LUZ = {navidad = Color(255, 150, 120), clasica = Color(255, 170, 120), egipto = Color(255, 214, 140), piratas = Color(150, 220, 220), zombies = Color(150, 230, 110)}
local BRILLO = Material("sprites/light_glow02_add")
local CREMA, ORO, ROJO, TINTA = Color(246, 238, 220), Color(255, 206, 96), Color(255, 96, 64), Color(34, 24, 25)

local base, giro

local function Pone(nombre, pos, ang)
	local ent = MODELOS[nombre]
	if (!IsValid(ent)) then
		ent = ClientsideModel(RUTA .. nombre .. ".mdl", RENDERGROUP_OPAQUE)
		if (!IsValid(ent)) then return end

		ent:SetNoDraw(true)
		MODELOS[nombre] = ent
	end

	local p, a = LocalToWorld(pos, ang, base, giro)
	ent:SetPos(p)
	ent:SetAngles(a)
	ent:SetupBones()
	ent:DrawModel()
end

function C.Suena(mesa, archivo, volumen, tono, donde)
	if (IsValid(mesa)) then sound.Play("tragamonedas_casino/" .. archivo .. ".wav", mesa:LocalToWorld(donde or Vector(0, -10, 44)), 64, tono or 100, volumen or .8) end
end

function C.Cartel(nombre)
	C.carteles = C.carteles or {}
	C.carteles[nombre] = C.carteles[nombre] or Material("tragamonedas_casino/" .. nombre)
	return C.carteles[nombre]
end

function C.CartelIdioma(que)
	local id = C.Idioma()
	if (que == "pozo" and id != "es" and id != "ru") then id = "en" end
	return C.Cartel(que .. "_" .. id)
end

function C.Suave(k)
	k = math.Clamp(k, 0, 1)
	return k * k * (3 - 2 * k)
end

function C.Reloj(v) return v.r and CurTime() - v.r.t or 0 end

function C.Paso(v)
	if (!v.r) then return end

	local u = C.Reloj(v)
	for i = #v.pasos, 2, -1 do if (u >= v.pasos[i].t) then return v.pasos[i], u - v.pasos[i].t, i end end
	return v.pasos[1], u, 1
end

function C.Libre(v) return !v.r or C.Reloj(v) >= v.info.libre end

function C.Gira(v) return v.r and C.Reloj(v) < v.info.paro - .1 end

function C.Terminada(v) return !v.r or C.Reloj(v) >= v.info.fin end

function C.Premio(v)
	local paso, w, i = C.Paso(v)
	if (!paso) then return 0 end

	local suma = 0
	for q = 1, i - 1 do suma = suma + v.pasos[q].x end

	local dura = math.max(math.min(paso.fin - paso.paro - .3, 3.4) * .75, .1)
	return suma + math.floor(paso.x * math.Clamp((w - paso.paro - .2) / dura, 0, 1))
end

local function Tiron(v)
	local paso, w = C.Paso(v)
	if (!paso or w > 1.2) then return 0 end
	if (w < .26) then return C.Suave(w / .26) end
	if (w < .42) then return 1 end

	local k = (w - .42) / .5
	return k < 1 and 1 - C.Suave(k) or -.06 * math.sin((w - .92) / .28 * math.pi)
end

function C.Bocha(v)
	local g = math.rad(REPOSO + TIRON * Tiron(v))
	return EJE + Vector(0, -math.sin(g), math.cos(g)) * LARGO, EJE
end

net.Receive("traga_estado", function()
	local id = net.ReadUInt(16)
	local e = util.JSONToTable(util.Decompress(net.ReadData(net.ReadUInt(16))))
	local v = C.vistas[id]
	local nueva = !v

	v = v or {hecho = {}, monedas = {}}
	C.vistas[id] = v
	v.e = e

	if (e.r and v.r and v.r.id == e.r.id and v.r.t == e.r.t) then
		if (v.r.corta != e.r.corta) then
			v.r = e.r
			v.pasos, v.info = R.Arma(e.r)
		end
	elseif (e.r) then
		v.r, v.hecho = e.r, {}
		v.pasos, v.info = R.Arma(e.r)
		v.poso = GetGlobalInt("traga_pozo")
		if (nueva and C.Terminada(v)) then v.calla = true else v.calla = nil end
	end
end)

net.Receive("traga_pozo", function()
	local quien, x = net.ReadString(), net.ReadDouble()
	chat.AddText(ORO, "[Slot Machine] ", CREMA, C.T("pozo_de", quien, C.Plata(x)))
end)

local function Cuando(v, que, t, Hace)
	local u = C.Reloj(v)
	if (v.hecho[que] or u < t) then return end
	v.hecho[que] = true
	if (u < t + .5) then Hace() end
end

local function Ruidos(v, mesa)
	if (!v.r or v.calla or !IsValid(mesa)) then return end

	local mio = TRAGA.Mesa(LocalPlayer()) == mesa

	for i, paso in ipairs(v.pasos) do
		local t = paso.t

		if (C.Reloj(v) >= t - .1) then
			Cuando(v, "tira" .. i, t, function() C.Suena(mesa, "palanca", i == 1 and .8 or .4, 100, EJE) end)
			Cuando(v, "vuelve" .. i, t + .45, function() C.Suena(mesa, "vuelve", i == 1 and .5 or .25, 100, EJE) end)
			Cuando(v, "gira" .. i, t + .22, function()
				v.suena = CreateSound(mesa, "tragamonedas_casino/gira.wav")
				v.suena:SetSoundLevel(62)
				v.suena:PlayEx(.5, paso.gratis and 112 or 100)
			end)

			local hay = 0
			for k = 1, 5 do
				local cae = !paso.gratis and R.Cuenta(paso.g, R.BONUS, k) > 0
				if (cae) then hay = hay + 1 end
				local n = hay

				if (paso.espera[k]) then Cuando(v, "espera" .. i .. k, paso.para[k - 1] + .1, function() C.Suena(mesa, "espera", .55, 100 + k * 4) end) end
				Cuando(v, "freno" .. i .. k, paso.para[k], function()
					C.Suena(mesa, "freno" .. k, .75, math.random(97, 103))
					if (cae) then C.Suena(mesa, "cae" .. math.min(n, 5), .65) end
					if (paso.nuevos[k] and next(paso.nuevos[k])) then C.Suena(mesa, "comodin", .6) end
				end)
			end

			Cuando(v, "quieta" .. i, paso.t + paso.paro, function() if (v.suena) then v.suena:FadeOut(.12) end end)

			if (paso.x > 0) then
				local nivel = R.Nivel(paso.x, v.r.ap)
				Cuando(v, "gana" .. i, t + paso.paro + .2, function()
					C.Suena(mesa, nivel and (paso.gratis and "premio3" or "gran") or paso.x >= v.r.ap * 5 and "premio3" or paso.x >= v.r.ap and "premio2" or "premio1", .7)
					if (paso.x >= v.r.ap * 5) then
						C.Suena(mesa, "monedas", .6, 100, Vector(0, -11, 8))
						v.chorro = {t = CurTime(), dura = nivel and math.min(paso.fin - paso.paro, 3) or .8, lluvia = nivel == "mega" or nivel == "epico"}
					end
				end)
			end

			if (paso.bonus) then
				Cuando(v, "bonus", paso.bonus, function() C.Suena(mesa, "bonus", .8) if (mio) then C.Musica(mesa.Tema) end end)
			end
		end
	end

	if (v.info.cierre) then
		Cuando(v, "cierre", v.info.cierre, function()
			C.Musica()
			if (v.info.total > 0) then
				C.Suena(mesa, "gran", .8)
				C.Suena(mesa, "monedas", .7, 100, Vector(0, -11, 8))
				v.chorro = {t = CurTime(), dura = 3, lluvia = v.info.total >= v.r.ap * 40}
			end
		end)
	end

	if (v.info.pozo) then
		Cuando(v, "pozo", v.info.pozo, function()
			C.Suena(mesa, "pozo", .9)
			C.Suena(mesa, "monedas", .7, 94, Vector(0, -11, 8))
			v.chorro = {t = CurTime(), dura = 5.5, lluvia = true}
		end)
	end
end

local function Monedas(v)
	local c = v.chorro
	if (c and CurTime() - c.t < c.dura) then
		c.debe = (c.debe or 0) + FrameTime() * (c.lluvia and 34 or 20)
		while (c.debe >= 1 and #v.monedas < 90) do
			c.debe = c.debe - 1
			local arriba = c.lluvia and math.random() < .7
			v.monedas[#v.monedas + 1] = {
				t = CurTime(), g = math.random(360), s = math.Rand(300, 900),
				p = arriba and Vector(math.Rand(-19, 19), math.Rand(-22, -15), 78) or Vector(math.Rand(-6, 6), -12, 8),
				v = arriba and Vector(math.Rand(-8, 8), math.Rand(-8, 0), math.Rand(0, 30)) or Vector(math.Rand(-34, 34), math.Rand(-40, -14), math.Rand(80, 130))
			}
		end
		c.debe = math.min(c.debe, 2)
	end

	for i = #v.monedas, 1, -1 do
		local m = v.monedas[i]
		local t = CurTime() - m.t
		local z = m.p.z + m.v.z * t - 170 * t * t

		if (z < .3 and t > .2) then
			if (m.queda) then
				if (CurTime() - m.queda > .9) then table.remove(v.monedas, i) end
			else
				m.donde, m.queda = Vector(m.p.x + m.v.x * t, m.p.y + m.v.y * t, .25), CurTime()
			end
		end
	end
end

hook.Add("Think", "tragamonedas_casino", function()
	for id, v in pairs(C.vistas) do
		Ruidos(v, Entity(id))
		Monedas(v)
	end
end)

function C.Cuida(mesa)
	local v = C.vistas[mesa:EntIndex()]
	if (!v or mesa:IsDormant() or EyePos():DistToSqr(mesa:GetPos()) > 600 * 600) then return end

	local luz, late = LUZ[mesa.Tema], C.Fiesta(v) and 1.4 + .6 * math.sin(CurTime() * 14) or 1.2
	local l = DynamicLight(mesa:EntIndex())
	if (l) then
		l.pos = mesa:LocalToWorld(Vector(0, -34, 58))
		l.r, l.g, l.b = luz.r, luz.g, luz.b
		l.brightness, l.size, l.decay, l.dietime = late, 150, 1000, CurTime() + .2
	end
end

function C.Fiesta(v)
	if (!v.r or C.Terminada(v)) then return end

	local paso, w = C.Paso(v)
	local u = C.Reloj(v)
	if (v.info.pozo and u >= v.info.pozo) then return "pozo", v.r.pozo, u - v.info.pozo, 6.5 end
	if (v.info.cierre and u >= v.info.cierre) then return R.Nivel(v.info.total, v.r.ap) or "total", v.info.total, u - v.info.cierre, (v.info.pozo or v.info.fin) - v.info.cierre end
	if (paso.bonus and u >= paso.bonus and u < paso.bonus + 3.4) then return "gratis", 0, u - paso.bonus, 3.4 end

	local nivel, dura = R.Nivel(paso.x, v.r.ap)
	if (nivel and w > paso.paro + .3 and w < paso.fin) then return nivel, paso.x, w - paso.paro - .3, paso.fin - paso.paro - .3 end
end

local function Luces(v, tema)
	local colores = COLORES[tema]
	local ahora = CurTime()
	local paso, w = C.Paso(v)
	local fiesta = C.Fiesta(v)
	local gira = paso and w < paso.paro
	local festeja = paso and !gira and paso.x > 0 and !C.Terminada(v)

	render.SetMaterial(BRILLO)
	for i, p in ipairs(BOMBITAS) do
		local n, prende = i <= 30 and i or i - 30, nil

		if (fiesta) then
			prende = (n + math.floor(ahora * 9)) % 2 == 0
		elseif (festeja) then
			prende = math.floor(ahora * 5) % 2 == 0
		elseif (gira) then
			prende = (n - math.floor(ahora * 16)) % 4 < 2
		else
			prende = (n - math.floor(ahora * 3)) % 3 == 0
		end

		if (prende) then
			local c = colores[(fiesta and i + math.floor(ahora * 9) or i) % #colores + 1]
			local donde = LocalToWorld(p, angle_zero, base, giro)
			render.DrawSprite(donde, 4.6, 4.6, c)
			render.DrawSprite(donde, 1.7, 1.7, color_white)
		end
	end
end

local copos = {}
for i = 1, 46 do copos[i] = {math.Rand(-34, 34), math.Rand(-52, 18), math.Rand(.07, .13), math.random(), math.Rand(.7, 1.5)} end

local function Nieva()
	for i, c in ipairs(copos) do
		local k = (CurTime() * c[3] + c[4]) % 1
		local p = Vector(c[1] + math.sin(CurTime() * .8 + i) * 2.4, c[2] + math.cos(CurTime() * .6 + i) * 2, 112 * (1 - k))
		render.DrawSprite(LocalToWorld(p, angle_zero, base, giro), c[5], c[5], Color(255, 255, 255, 255 * math.min(k * 6, (1 - k) * 6, 1)))
	end
end

function C.DibujarMaquina(mesa)
	mesa:DrawModel()

	local v = C.vistas[mesa:EntIndex()]
	base, giro = mesa:GetPos(), mesa:GetAngles()
	if (EyePos():DistToSqr(base) > TRAGA.LEJOS * TRAGA.LEJOS * 4) then return end

	Pone("adorno_" .. mesa.Tema, vector_origin, angle_zero)
	Pone("banqueta", TRAGA.SILLA - Vector(0, 1, 0), angle_zero)
	Pone("palanca_" .. mesa.Tema, EJE, Angle(0, 0, REPOSO + (v and TIRON * Tiron(v) or 0)))

	if (!v) then return end
	C.DibujarRodillos(mesa, v)

	for _, m in ipairs(v.monedas) do
		local t = CurTime() - m.t
		Pone("moneda", m.donde or m.p + m.v * t - Vector(0, 0, 170 * t * t), m.donde and Angle(0, m.g, 0) or Angle(m.g + t * m.s, m.g, t * m.s * .6))
	end
end

function C.Texto(texto, fuente, x, y, color, ax, ay)
	for i = -1, 1, 2 do
		draw.SimpleText(texto, fuente, x + i * 2, y - 2, ColorAlpha(color_black, color.a), ax, ay)
		draw.SimpleText(texto, fuente, x + i * 2, y + 2, ColorAlpha(color_black, color.a), ax, ay)
	end
	draw.SimpleText(texto, fuente, x, y, color, ax, ay)
end

function C.Salta(va, dura)
	if (va < .14) then return Lerp(va / .14, .3, 1.18), va / .14 end
	if (va < .24) then return Lerp((va - .14) / .1, 1.18, 1), 1 end
	return 1 + (va - .24) * .012, math.Clamp((dura - va) / .3, 0, 1)
end

local function Plano(mesa, pos, ladeo, escala, Dibuja)
	cam.Start3D2D(mesa:LocalToWorld(pos), mesa:LocalToWorldAngles(Angle(0, 0, ladeo)), escala)
		Dibuja()
	cam.End3D2D()
end

function C.Pozo(v)
	if (v and v.r and v.r.pozo > 0 and !C.Terminada(v)) then return C.Reloj(v) >= v.info.pozo and v.r.pozo or v.poso end
	return GetGlobalInt("traga_pozo", TRAGA.Config.Jackpot.Start)
end

local function Pantalla(mesa, v)
	local paso, w, i = C.Paso(v)
	local premio = C.Premio(v)
	local ap = v.r and !C.Libre(v) and v.r.ap or v.e.ap

	draw.SimpleText(C.T("apuesta"), "traga_led", -660, 0, Color(255, 150, 60), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	surface.SetFont("traga_led")
	local ancho = surface.GetTextSize(C.T("apuesta") .. " ")
	draw.SimpleText(C.N(ap), "traga_led", -660 + ancho, 0, ORO, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	local suma = C.N(premio)
	draw.SimpleText(suma, "traga_led", 660, 0, premio > 0 and Color(130, 255, 120) or ORO, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	draw.SimpleText(C.T("premio") .. " ", "traga_led", 660 - surface.GetTextSize(suma), 0, Color(255, 150, 60), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

	local medio
	if (v.e.ent == 0 and (!v.r or C.Terminada(v))) then
		medio = RealTime() % 1.8 < 1.3 and C.T("sentate")
	elseif (v.r and i > 1 and !C.Terminada(v) and !(v.info.cierre and C.Reloj(v) >= v.info.cierre)) then
		medio = C.T("gratis", i - 1, R.TIROS)
	elseif (paso and w > paso.paro + 1.3 and paso.lineas[1]) then
		local l = C.LineaActual(paso, w)
		medio = l and C.T("linea", l.l) .. ": " .. C.N(l.x * (paso.gratis and 2 or 1) * v.r.ap / 20 * TRAGA.Config.PayoutScale)
	elseif (paso and w < paso.paro) then
		medio = C.T("suerte")
	elseif (TRAGA.Mesa(LocalPlayer()) == mesa) then
		medio = C.T("credito") .. " " .. C.N(C.Tengo())
	end
	if (medio) then draw.SimpleText(medio, "traga_led", 0, 0, CREMA, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER) end
end

local BOTONES = {{-13.4, "CASH", "OUT"}, {-9.6, "SEE", "PAYS"}, {-5.8, "BET", "-"}, {-2, "BET", "+"}, {1.8, "MAX", "BET"}, {5.6, "BUY", "BONUS"}}

local function Festejo(que, x, va, dura)
	local z, alfa = C.Salta(va, dura)

	surface.SetDrawColor(8, 4, 8, 165 * alfa)
	surface.DrawRect(-378, -250, 756, 470)

	if (que == "total") then
		C.Texto(C.T("total"), "traga_festejo", 0, -40, ColorAlpha(CREMA, 255 * alfa), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	else
		surface.SetMaterial(C.CartelIdioma(que))
		surface.SetDrawColor(255, 255, 255, 255 * alfa)
		surface.DrawTexturedRect(-512 * z, -40 - 128 * z, 1024 * z, 256 * z)
	end

	local texto = que == "gratis" and "x" .. R.TIROS or C.Plata(math.floor(x * C.Suave(va / math.min(dura * .6, 3))))
	C.Texto(texto, "traga_festejo", 0, 120, Color(255, 232, 150, 255 * alfa), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

function C.DibujarEfectos(mesa)
	local v = C.vistas[mesa:EntIndex()]
	local lejos = EyePos():DistToSqr(mesa:GetPos())
	if (!v or lejos > 900 * 900) then return end

	base, giro = mesa:GetPos(), mesa:GetAngles()
	if (mesa:WorldToLocal(EyePos()).y < 0) then
		C.DibujarConexiones(mesa, v)

		if (lejos < 450 * 450) then
			Plano(mesa, Vector(0, -9.52, 34.36), 90, .02, function() Pantalla(mesa, v) end)
			for _, b in ipairs(BOTONES) do
				Plano(mesa, Vector(b[1], -13.7, 32.95), 19.57, .02, function()
					local Escribe, color = b[1] < 0 and draw.SimpleText or C.Texto, b[1] < 0 and TINTA or color_white
					Escribe(b[2], "traga_tecla", 0, -21, color, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
					Escribe(b[3], #b[3] > 1 and "traga_tecla" or "traga_led", 0, 21, color, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				end)
			end
			Plano(mesa, Vector(12, -14.05, 33.2), 19.57, .02, function() C.Texto(C.T(C.Gira(v) and "parar" or "tirar"), "traga_tecla", 0, 0, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER) end)
		end

		if (TRAGA.HayPozo()) then
			Plano(mesa, Vector(0, -12.24, 56.35), 85.97, .02, function()
				local pozo = C.Pozo(v)
				v.verpozo = v.verpozo and Lerp(math.min(FrameTime() * 3, 1), v.verpozo, pozo) or pozo
				if (math.abs(v.verpozo - pozo) < 2) then v.verpozo = pozo end
				draw.SimpleText(C.T("pozo") .. "   " .. C.Plata(math.floor(v.verpozo)), "traga_pozo", 0, 0, ORO, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end)
		end

		local que, x, va, dura = C.Fiesta(v)
		if (que) then Plano(mesa, Vector(0, -16, 45), 90, .034, function() Festejo(que, x, va, dura) end) end

		Luces(v, mesa.Tema)
	end

	if (mesa.Tema == "navidad" and lejos < 500 * 500) then
		render.SetMaterial(BRILLO)
		Nieva()
	end
end


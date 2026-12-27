-- oink.industries
-- lua source: addons/jma/lua/tragamonedas/sh_mesa.lua
TRAGA.LEJOS = 1000
TRAGA.SILLA = Vector(0, -32, 0)

TRAGA.TEMAS = {
	{id = "navidad", nombre = "Merry Jackpot", desc = "Christmas slot machine"},
	{id = "clasica", nombre = "Lucky Sevens", desc = "Classic slot machine"},
	{id = "egipto", nombre = "Pharaoh's Gold", desc = "Egyptian slot machine"},
	{id = "piratas", nombre = "Pirate Bounty", desc = "Pirate slot machine"},
	{id = "zombies", nombre = "Dead Spins", desc = "Zombie slot machine"}
}

for i, tema in ipairs(TRAGA.TEMAS) do
	tema.piel = i - 1
	TRAGA.TEMAS[tema.id] = tema
end

TRAGA.APUESTAS = {}
for _, x in ipairs(TRAGA.Config.Bets) do
	x = math.floor(x / 10) * 10
	if (x > 0 and !table.HasValue(TRAGA.APUESTAS, x)) then table.insert(TRAGA.APUESTAS, x) end
end
if (!TRAGA.APUESTAS[1]) then TRAGA.APUESTAS[1] = 10 end
table.sort(TRAGA.APUESTAS)

TRAGA.TOPE = TRAGA.APUESTAS[1]
for _, x in ipairs(TRAGA.APUESTAS) do if (x <= TRAGA.Config.MaxBet) then TRAGA.TOPE = x end end

function TRAGA.Mesa(ply)
	local mesa = ply:GetNWEntity("traga_mesa")
	if (IsValid(mesa)) then return mesa end
end

function TRAGA.HayPozo() return TRAGA.Config.Jackpot.Enabled end

hook.Add("CalcMainActivity", "tragamonedas_casino", function(ply)
	if (!ply:GetNWBool("traga_sentado")) then return end

	local sec = ply:LookupSequence("sit")
	if (sec > 0) then return -1, sec end
end)

hook.Add("UpdateAnimation", "tragamonedas_casino", function(ply)
	if (!CLIENT or !ply:GetNWBool("traga_sentado")) then return end

	local mesa = TRAGA.Mesa(ply)
	if (mesa) then ply:SetRenderAngles(Angle(0, mesa:GetAngles().y + 90, 0)) end
end)


-- oink.industries
-- lua source: addons/kvn_etoile/lua/kvn_etoile/sh_mouvement.lua










local E = KvnEtoile
local C = E.Config

local function facteur(ply)
	if ply:GetNW2Bool("KvnEtoileFige", false) then return 0 end
	local f = 1
	local n = ply:GetNW2Int("KvnEtoilePieces", 0)
	if n > 0 then f = f * math.max(0.2, 1 - n * C.Ralenti) end
	if ply:GetNW2Bool("KvnEtoileEtoile", false) then f = f * C.VitesseEtoile end
	return f
end
E.Facteur = facteur


hook.Add("SetupMove", "KvnEtoile_Poids", function(ply, mv)
	local f = facteur(ply)
	if f >= 1 then return end
	mv:SetMaxSpeed(mv:GetMaxSpeed() * f)
	mv:SetMaxClientSpeed(mv:GetMaxClientSpeed() * f)
	if f <= 0 then
		mv:SetForwardSpeed(0)
		mv:SetSideSpeed(0)
		mv:SetUpSpeed(0)
	end
end)

local BLOQUE = bit.bor(IN_ATTACK, IN_ATTACK2, IN_RELOAD)
hook.Add("StartCommand", "KvnEtoile_Mains", function(ply, cmd)
	local etoile = ply:GetNW2Bool("KvnEtoileEtoile", false)
	local rendu = ply:GetNW2Bool("KvnEtoileRendu", false) or ply:GetNW2Bool("KvnEtoileFige", false)
	if not (etoile or rendu) then return end
	local b = cmd:GetButtons()
	b = bit.band(b, bit.bnot(BLOQUE))
	if rendu then b = bit.band(b, bit.bnot(bit.bor(IN_JUMP, IN_DUCK, IN_SPEED))) end
	if etoile then b = bit.band(b, bit.bnot(IN_JUMP)) end
	cmd:SetButtons(b)
end)









local function masque(p) return p:GetNW2Int("KvnEtoileMasque", 0) > 0 end
timer.Create("KvnEtoile_Traverse", 0.25, 0, function()
	for _, p in ipairs(player.GetAll()) do
		local m = masque(p)
		if (p.KvnEtoileTraverse == true) ~= m then
			p.KvnEtoileTraverse = m
			p:SetCustomCollisionCheck(m)
			p:CollisionRulesChanged()
		end
	end
end)

hook.Add("ShouldCollide", "KvnEtoile_Equipiers", function(a, b)
	if a.KvnEtoileTraverse and b.KvnEtoileTraverse and a:IsPlayer() and b:IsPlayer() then return false end
end)


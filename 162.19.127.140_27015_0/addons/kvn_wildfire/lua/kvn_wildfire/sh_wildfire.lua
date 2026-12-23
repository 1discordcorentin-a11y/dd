-- oink.industries
-- lua source: addons/kvn_wildfire/lua/kvn_wildfire/sh_wildfire.lua















local W = KvnWildfire
local C = W.Config

W.RIEN, W.APPROCHE, W.PREPARATION, W.FEU, W.QUALIF, W.FINALE, W.RESULTATS = 0, 1, 2, 3, 4, 5, 6

W.Net = {
	annonce = "kvn_wf.annonce",
	kill = "kvn_wf.kill",
	mort = "kvn_wf.mort",
	classement = "kvn_wf.classement",
	largage = "kvn_wf.largage",
	resultats = "kvn_wf.resultats",
	regles = "kvn_wf.regles",
	gain = "kvn_wf.gain",
	musique = "kvn_wf.musique",
	lieux = "kvn_wf.lieux",
	choix = "kvn_wf.choix",
}

function W.Phase() return GetGlobal2Int("kvn_wf_phase", 0) end
function W.Actif() return W.Phase() ~= W.RIEN end

function W.Combat() local p = W.Phase() return p == W.FEU or p == W.FINALE end
function W.Fin() return GetGlobal2Float("kvn_wf_fin", 0) end
function W.Reste() return math.max(0, W.Fin() - CurTime()) end


function W.FeuA() return GetGlobal2Float("kvn_wf_feu_a", 0) end

function W.Approche() return GetGlobal2Float("kvn_wf_approche", 0) end




function W.RayonA(m)
	local k = C.Cercle
	if m <= k[1][1] then return k[1][2] end
	for i = 2, #k do
		if m <= k[i][1] then
			local a, b = k[i - 1], k[i]
			return a[2] + (b[2] - a[2]) * (m - a[1]) / (b[1] - a[1])
		end
	end
	return k[#k][2]
end



function W.RayonDans(s)
	local echelle = C.Feu / math.max(60, GetGlobal2Float("kvn_wf_feu_duree", C.Feu))
	return W.RayonA((CurTime() + s - GetGlobal2Float("kvn_wf_feu0", CurTime())) / 60 * echelle)
end

function W.Cercle()
	local p = W.Phase()
	if p == W.FEU then

		local echelle = C.Feu / math.max(60, GetGlobal2Float("kvn_wf_feu_duree", C.Feu))
		return C.Centre, W.RayonA((CurTime() - GetGlobal2Float("kvn_wf_feu0", CurTime())) / 60 * echelle)
	elseif p == W.QUALIF then
		return C.Arene.centre, C.Arene.rayon
	elseif p == W.FINALE then


		local depuis = CurTime() - GetGlobal2Float("kvn_wf_finale0", CurTime())
		if depuis > C.Finale then
			return C.Arene.centre, math.max(0, C.Arene.rayonFin * (1 - (depuis - C.Finale) / 60))
		end


		local att = C.Arene.attente or 0
		local f = math.Clamp((depuis - att) / math.max(1, C.Finale - att), 0, 1)
		return C.Arene.centre, C.Arene.rayon + (C.Arene.rayonFin - C.Arene.rayon) * f
	end
	return nil
end


function W.Profondeur(pos)
	local c, r = W.Cercle()
	if not c then return nil end
	local dx, dy = pos.x - c.x, pos.y - c.y
	return math.sqrt(dx * dx + dy * dy) - r
end

function W.DansLeFeu(pos)
	local d = W.Profondeur(pos)
	return d ~= nil and d > 0
end



function W.Kills(ply) return IsValid(ply) and ply:GetNW2Int("kvn_wf_kills", 0) or 0 end
function W.Rang(ply) return IsValid(ply) and ply:GetNW2Int("kvn_wf_rang", 0) or 0 end
function W.Hors(ply) return IsValid(ply) and ply:GetNW2Bool("kvn_wf_hors", false) end
function W.Finaliste(ply) return IsValid(ply) and ply:GetNW2Bool("kvn_wf_finaliste", false) end
function W.Elimine(ply) return IsValid(ply) and ply:GetNW2Bool("kvn_wf_elimine", false) end
function W.Protege(ply) return IsValid(ply) and ply:GetNW2Float("kvn_wf_protege", 0) > CurTime() end


function W.Joue(ply)
	if not IsValid(ply) or not ply:IsPlayer() then return false end
	if ply:IsBot() and (not C.Bots or ply.kavenLeurre) then return false end
	if TEAM_AFK and ply:Team() == TEAM_AFK then return false end
	if ply:GetNW2Bool("kvn_wf_absent", false) then return false end
	if TEAM_STAFF and ply:Team() == TEAM_STAFF then return false end
	if W.Phase() == W.FINALE or W.Phase() == W.QUALIF then return W.Finaliste(ply) and not W.Elimine(ply) end
	return true
end



function W.ToutPermis(a, b)
	if not W.Combat() then return false end
	if not W.Joue(a) then return false end
	if b ~= nil and not W.Joue(b) then return false end
	return true
end









function W.ArmeEnMain(ply)
	local w = ply:GetActiveWeapon()
	if not IsValid(w) then return false end
	if w:GetClass() == "dsr_taser" then return true end
	local AM = KAVEN and KAVEN.ArmesMetier
	if AM and AM.Genre then return AM.Genre(w) ~= nil end
	return string.StartWith(w:GetClass(), "arc9_")
end
hook.Add("StartCommand", "kvn_wildfire_protege", function(ply, cmd)
	if cmd:KeyDown(IN_ATTACK) and ply:GetNW2Float("kvn_wf_protege", 0) > CurTime() and W.ArmeEnMain(ply) then
		cmd:RemoveKey(IN_ATTACK)
	end
end)



function W.MMSS(s)
	s = math.max(0, math.floor(s))
	return string.format("%d:%02d", math.floor(s / 60), s % 60)
end

function W.Argent(n)
	return string.gsub(string.Comma(math.floor(n or 0)), ",", " ") .. " $"
end








function W.ArmesPourTous()
	local p = W.Phase()
	return p == W.PREPARATION or p == W.FEU
end
local function ouvrirArmes()
	if not (CustomShipments and TEAM_GUN) then return end
	local n = 0
	for _, s in ipairs(CustomShipments) do
		if not s.kvnWildfire and s.separate and isstring(s.entity) and string.StartWith(s.entity, "arc9_")
			and istable(s.allowed) and #s.allowed == 1 and s.allowed[1] == TEAM_GUN then
			local verifier, voir = s.customCheck, s.canSee
			s.kvnWildfire = true
			s.customCheck = function(ply, ...)
				if W.ArmesPourTous() then return true end
				return verifier == nil or verifier(ply, ...)
			end
			s.canSee = function(ply, ...)
				if W.ArmesPourTous() then return true end
				return voir == nil or voir(ply, ...)
			end
			n = n + 1
		end
	end
	if n > 0 then MsgN("[KAVEN] wildfire : " .. n .. " armes du Vendeur d'armes achetables par tous pendant l'event") end
end
hook.Add("DarkRPFinishedLoading", "kvn_wildfire_armes", function() timer.Simple(0, ouvrirArmes) end)
hook.Add("InitPostEntity", "kvn_wildfire_armes", function() ouvrirArmes() end)


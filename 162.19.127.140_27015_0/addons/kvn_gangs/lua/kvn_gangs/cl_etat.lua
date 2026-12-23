-- oink.industries
-- lua source: addons/kvn_gangs/lua/kvn_gangs/cl_etat.lua






local G = KvnGangs
local OP = G.OP

G.EtatGuerre = G.EtatGuerre or { actif = false }
G.EtatCasse = G.EtatCasse or { actif = false }

local function couleur(t)
	if istable(t) and t[1] then return Color(t[1], t[2], t[3]) end
	return nil
end

G.Recevoir[OP.GUERRE] = function(t)
	t.couleurC = couleur(t.couleur)
	G.EtatGuerre = t
	hook.Run("KvnGangsGuerre", t)
end

G.Recevoir[OP.CASSE] = function(t)
	if t.pos then t.posV = Vector(t.pos[1] or 0, t.pos[2] or 0, t.pos[3] or 0) end
	if t.tenant then t.tenant.couleurC = couleur(t.tenant.couleur) end
	if t.gagnant then t.gagnant.couleurC = couleur(t.gagnant.couleur) end
	G.EtatCasse = t
	hook.Run("KvnGangsCasse", t)
end


G.Recevoir[OP.CHAT] = function(t)
	local args = {}
	for _, v in ipairs(t.s or {}) do
		if istable(v) then args[#args + 1] = Color(v[1] or 255, v[2] or 255, v[3] or 255)
		elseif isstring(v) then args[#args + 1] = v end
	end
	if #args > 0 then chat.AddText(unpack(args)) end
end


function G.ProgressionCasse()
	local e = G.EtatCasse
	if not e.actif or not e.prog then return 0 end
	return math.min(e.tenir or 300, e.prog + math.max(0, CurTime() - (e.maj or CurTime())) * (e.vitesse or 0))
end


function G.MonOrga() return G.OrgaDe(LocalPlayer()) end


local function demander() G.Envoyer(OP.ETAT_DEMANDE, {}) end
hook.Add("InitPostEntity", "KvnGangs_Etat", function() timer.Simple(4, demander) end)
if IsValid(LocalPlayer()) then timer.Simple(1, demander) end


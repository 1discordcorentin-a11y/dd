-- oink.industries
-- lua source: addons/kvn_balance/lua/kvn_balance/cl_reseau.lua







KvnBalance = KvnBalance or {}
local K = KvnBalance
local OP = K.OP

K.Mission = K.Mission or { aucune = true }
K.Invite = K.Invite or nil

function K.Action(nom, valeur)
	K.Envoyer(OP.ACTION, { nom = nom, valeur = valeur })
end





local gpsPose
local function gps(g)
	local T = KvnTel
	if not T then return end
	if g and g.x then
		local cle = (g.nom or "") .. "|" .. math.floor(g.x / 50) .. "|" .. math.floor(g.y / 50)
		if gpsPose == cle then return end
		if isfunction(T.Destination) and T.Destination(g.nom or "La Balance", Vector(g.x, g.y, g.z or 0)) then gpsPose = cle end
	elseif gpsPose then
		gpsPose = nil
		if isfunction(T.ArreterDestination) then T.ArreterDestination() end
	end
end



K.Recevoir[OP.PAGE] = function(t)
	local P = K.Page
	if not (P and P.Ouvrir) then return end
	if t.ouvrir or not P.Ouvert() then
		if t.ouvrir then P.Ouvrir(t.etat) end
	else
		P.Maj(t.etat)
	end
end

K.Recevoir[OP.PAGE_FERMER] = function()
	if K.Page and K.Page.Ouvert and K.Page.Ouvert() then K.Page.Fermer() end
end

K.Recevoir[OP.MISSION] = function(t)
	local avant = K.Mission
	K.Mission = t
	if t.aucune then
		gps(nil)
	else
		t.recu = CurTime()
		gps(t.gps)
	end
	if K.Page and K.Page.Suivi then K.Page.Suivi(t, avant) end
	if K.Hud and K.Hud.MajCrochet then K.Hud.MajCrochet() end
	hook.Run("KvnBalance_Mission", t, avant)
end

K.Recevoir[OP.INVITE] = function(t)
	if (tonumber(t.fin) or 1) == 0 and not t.reste then
		if K.Invite and (not t.chef or K.Invite.chef == t.chef) then K.Invite = nil end
	else
		K.Invite = { chef = t.chef, nom = t.nom or "Quelqu'un", fin = CurTime() + (tonumber(t.reste) or 15), duree = tonumber(t.reste) or 15 }
		if K.Sons then K.Sons("invite") end
	end
	if K.Hud and K.Hud.MajCrochet then K.Hud.MajCrochet() end
end

K.Recevoir[OP.FIN] = function(t)
	if K.Page and K.Page.Fin then K.Page.Fin(t) end
end


K.Recevoir[OP.REPLIQUE] = function(t)
	if K.Page and K.Page.RepliqueSeule then K.Page.RepliqueSeule(t) end
end
K.Recevoir[OP.TRANSFO] = function(t)
	if K.Page and K.Page.Transformation then K.Page.Transformation(t) end
end
K.Recevoir[OP.CONTRAT] = function(t)
	if K.Page and K.Page.Contrat then K.Page.Contrat(t) end
end
K.Recevoir[OP.ALERTE] = function(t)
	if K.Page and K.Page.Alerte then K.Page.Alerte(t) end
end
K.Recevoir[OP.SMS] = function(t)


	if K.Page and K.Page.Sms then K.Page.Sms(t) end
end




K.Recevoir[OP.SON] = function(t) K.Sons(tostring(t.nom or "")) end

K.Recevoir[OP.INDICE] = function(t)
	local H = KvnPolice and KvnPolice.Hud
	if H and H.Indice then
		H.Indice(t.texte, t.duree or 3)
	elseif t.texte then
		chat.AddText(Color(127, 232, 220), "La Balance · ", Color(244, 247, 243), (string.gsub(t.texte, "[%[%]]", "")))
	end
end





hook.Add("PlayerBindPress", "KvnBalance_Rejoindre", function(ply, bind, presse)
	if not presse or not K.Invite then return end
	if not string.find(bind, "+use", 1, true) then return end
	if CurTime() > K.Invite.fin then K.Invite = nil return end
	if K.Page and K.Page.Ouvert and K.Page.Ouvert() then return end
	K.Envoyer(OP.REJOINDRE, { chef = K.Invite.chef })
	K.Invite = nil
end)

hook.Add("InitPostEntity", "KvnBalance_Etat", function()
	timer.Simple(5, function() K.Envoyer(OP.ETAT_DEMANDE, {}) end)
end)


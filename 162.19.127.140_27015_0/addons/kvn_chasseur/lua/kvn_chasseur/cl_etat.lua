-- oink.industries
-- lua source: addons/kvn_chasseur/lua/kvn_chasseur/cl_etat.lua
















if SERVER then return end

KvnChasseur = KvnChasseur or {}
local K = KvnChasseur

K.Recevoir = K.Recevoir or {}
K.Cibles = K.Cibles or {}




local DEFAUT_OP = {
	MENU_DEMANDER = 1, ETAT_DEMANDE = 2, SUIVRE = 3,
	ETAT = 100, MENU = 101, PRISE = 102, PROMOTION = 103, PRIME = 110, INDICE = 111, SUIVI = 112, CHAT = 113,
}

function K.CodeOp(nom)
	return (K.OP and K.OP[nom]) or DEFAUT_OP[nom]
end

function K.Demander(nom, t)
	local op = K.CodeOp(nom)
	if op and K.Envoyer then K.Envoyer(op, t or {}) end
end



function K.EstCible(ent)
	if not IsValid(ent) then return false end
	return K.Cibles[ent:EntIndex()] == true
end

function K.ChasseurLocal()
	local m = K.Moi
	if m then return m.chasseur == true end

	local p = LocalPlayer()
	return TEAM_CHASSEUR ~= nil and IsValid(p) and p:Team() == TEAM_CHASSEUR
end




local function appeler(nom, f, ...)
	if not f then return end
	local ok, err = pcall(f, ...)
	if not ok then ErrorNoHalt("[Kaven Chasseur] " .. nom .. " : " .. tostring(err) .. "\n") end
end


local function evenement(nom, t)
	hook.Run(nom, t)
end

local function recepteur(nom, f)
	local op = K.CodeOp(nom)
	if not op then return end
	K.Recevoir[op] = function(t)
		local ok, err = pcall(f, istable(t) and t or {})
		if not ok then ErrorNoHalt("[Kaven Chasseur] réception " .. nom .. " : " .. tostring(err) .. "\n") end
	end
end

recepteur("ETAT", function(t)
	local ancien = K.Moi
	t.chasseur = t.chasseur == true
	t.recu = RealTime()
	K.Moi = t
	local cibles = {}
	if istable(t.cibles) then
		for _, e in pairs(t.cibles) do
			e = tonumber(e)
			if e then cibles[e] = true end
		end
	end
	K.Cibles = cibles
	appeler("HUD", K.Hud and K.Hud.Etat, t, ancien)
	appeler("suivi", K.Suivi and K.Suivi.Etat, t, ancien)
	appeler("menu", K.MenuEtat, t, ancien)
	evenement("KvnChasseur_Etat", t)
end)

recepteur("MENU", function(t)
	t.recu = RealTime()
	K.Menu = t
	appeler("menu", K.MenuRecu, t)
	evenement("KvnChasseur_Menu", t)
end)

recepteur("PRISE", function(t)
	appeler("prise de service", K.Hud and K.Hud.MomentPrise, t)
	evenement("KvnChasseur_Prise", t)
end)

recepteur("PROMOTION", function(t)
	appeler("promotion", K.Hud and K.Hud.MomentPromotion, t)
	evenement("KvnChasseur_Promotion", t)
end)

recepteur("PRIME", function(t)
	appeler("prime", K.Hud and K.Hud.MomentPrime, t)
	evenement("KvnChasseur_Prime", t)
end)

recepteur("INDICE", function(t)
	if isstring(t.texte) and t.texte ~= "" then appeler("indication", K.Hud and K.Hud.Indice, t.texte, 3) end
	evenement("KvnChasseur_Indice", t)
end)

recepteur("SUIVI", function(t)
	appeler("suivi", K.Suivi and K.Suivi.Maj, t)
	evenement("KvnChasseur_Suivi", t)
end)


local AMBRE, CRAIE = Color(255, 181, 71), Color(244, 247, 243)
recepteur("CHAT", function(t)
	if isstring(t.texte) and t.texte ~= "" then chat.AddText(AMBRE, "Chasseurs · ", CRAIE, t.texte) end
	evenement("KvnChasseur_Chat", t)
end)




local function demanderEtat()
	if IsValid(LocalPlayer()) then K.Demander("ETAT_DEMANDE", {}) end
end
hook.Add("InitPostEntity", "KvnChasseur_Etat", function()
	timer.Simple(3, demanderEtat)
end)
if IsValid(LocalPlayer()) then timer.Simple(0.5, demanderEtat) end



timer.Create("KvnChasseur_EtatFilet", 5, 24, function()
	if K.Moi ~= nil then timer.Remove("KvnChasseur_EtatFilet") return end
	demanderEtat()
end)


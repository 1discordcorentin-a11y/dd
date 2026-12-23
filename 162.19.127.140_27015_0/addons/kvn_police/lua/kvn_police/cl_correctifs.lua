-- oink.industries
-- lua source: addons/kvn_police/lua/kvn_police/cl_correctifs.lua


















if SERVER then return end

local K = KvnPolice
K.Hud = K.Hud or {}
local H = K.Hud

local function cfg() return K.Config or {} end
local function enService() return H.EnService and H.EnService() end

local function chasseur()
	local KC = KvnChasseur
	return KC ~= nil and isfunction(KC.EstChasseur) and KC.EstChasseur(LocalPlayer()) == true
end
local function policierEnService() return enService() and not H.Demo end



local function envelopperAgenda()
	local meta = FindMetaTable("Player")
	if not meta or not isfunction(meta.getAgendaTable) then return false end
	if meta.getAgendaTable == H.AgendaEnveloppe then return true end
	H.AgendaOrigine = meta.getAgendaTable
	H.AgendaEnveloppe = function(self, ...)
		if self == LocalPlayer() then return nil end
		return H.AgendaOrigine(self, ...)
	end
	meta.getAgendaTable = H.AgendaEnveloppe
	return true
end


function K.AgendaBrut(ply)
	ply = ply or LocalPlayer()
	if H.AgendaOrigine and IsValid(ply) then return H.AgendaOrigine(ply) end
	return nil
end


local dernierAgenda
timer.Create("KvnPolice_Agenda", 1, 0, function()
	if not policierEnService() then dernierAgenda = nil return end
	if not H.TexteAgenda or not H.AlerteLocale then return end
	local texte = H.TexteAgenda()
	if dernierAgenda == nil then
		dernierAgenda = texte
		if texte ~= "" then H.AlerteLocale({ cle = "agenda", genre = "agenda", niveau = 2, texte = texte, auteur = "Mairie" }) end
		return
	end
	if texte ~= dernierAgenda then
		dernierAgenda = texte
		if texte ~= "" then
			H.FinAlerteLocale("agenda")
			timer.Simple(0.4, function()
				H.AlerteLocale({ cle = "agenda", genre = "agenda", niveau = 2, texte = texte, auteur = "Mairie" })
			end)
		end
	end
end)





local vraieGet, moiJoueur
local function getSansPrison(self, var, ...)
	if var == "Arrested" and self == moiJoueur then return false end
	return vraieGet(self, var, ...)
end

local function envelopperVille()
	local t = hook.GetTable().HUDPaint
	local f = t and t.kaven_ville
	if not isfunction(f) then return false end
	if f == H.VilleEnveloppe then return true end
	H.VilleOrigine = f
	H.VilleEnveloppe = function(...)
		if not (H.DetenuActif and H.DetenuActif()) then return H.VilleOrigine(...) end
		local meta = FindMetaTable("Player")
		vraieGet, moiJoueur = meta.getDarkRPVar, LocalPlayer()
		if not isfunction(vraieGet) then return H.VilleOrigine(...) end
		meta.getDarkRPVar = getSansPrison
		local ok, err = pcall(H.VilleOrigine, ...)
		meta.getDarkRPVar = vraieGet
		if not ok then ErrorNoHalt("[Kaven Police] 37-ville : " .. tostring(err) .. "\n") end
	end
	hook.Add("HUDPaint", "kaven_ville", H.VilleEnveloppe)
	return true
end



local function poserBricks()
	local belier = weapons.GetStored("dsr_battering_ram")
	if belier then
		belier.Instructions = "Clic gauche : enfoncer une porte (il faut un mandat contre un de ses propriétaires)."
		belier.Purpose = ""
		if belier.DrawHUD ~= H.BelierHUD then
			H.BelierHUDOrigine = belier.DrawHUD
			belier.DrawHUD = H.BelierHUD
		end
	end

	for _, w in ipairs(ents.FindByClass("dsr_battering_ram")) do
		if H.BelierHUD and w.DrawHUD ~= H.BelierHUD then w.DrawHUD = H.BelierHUD end
	end
	return belier ~= nil
end


local STYLE_BELIER = { r = 14, contour = 3, ombre = 4, douceY = 10, douceFlou = 20, douceA = 0.3 }
local VERT_ZONE = Color(155, 225, 93, 90)
local function dessinerBelier(ox, oy, u, d)
	H.FondCarte(ox, oy, 360 * u, 74 * u, u, STYLE_BELIER)
	local x = ox + 17 * u
	H.TexteEspace("BÉLIER", "titre", 13, x, oy + (14 + H.LigneDeBase("titre", 13)) * u, H.C.craie, 0.06, u)
	H.Texte("frappe quand le curseur est au centre", "fort", 12.5, ox + 343 * u, oy + (14 + H.LigneDeBase("fort", 12.5)) * u, H.A(H.C.craie, 150), 2, u)

	H.Boite(x, oy + 38 * u, 326 * u, 12 * u, 6 * u, H.C.piste)
	H.Boite(x + 326 * 0.38 * u, oy + 38 * u, 326 * 0.24 * u, 12 * u, 6 * u, VERT_ZONE)

	H.Texte("porte", "fort", 11.5, x, oy + (55 + H.LigneDeBase("fort", 11.5)) * u, H.A(H.C.craie, 150), 0, u)
	H.Boite(x + 40 * u, oy + 58.5 * u, 286 * u, 6 * u, 3 * u, H.C.piste)
	if d.porte > 0 then H.Boite(x + 40 * u, oy + 58.5 * u, math.max(6, 286 * d.porte) * u, 6 * u, 3 * u, H.C.corail) end
end
local function dessinerCurseur(ox, oy, u)
	H.Boite(ox, oy, 6 * u, 20 * u, 3 * u, H.C.contour)
	H.Boite(ox + 1.5 * u, oy + 1.5 * u, 3 * u, 17 * u, 1.5 * u, H.C.craie)
end
local dBelier = { porte = 1 }
local MG_BELIER, MG_CURSEUR = { 12, 4, 12, 22 }, { 2, 2, 2, 2 }

function H.BelierHUD(self)
	local cfgB = BES and BES.CONFIG and BES.CONFIG.DoorRam
	if not cfgB or cfgB.InstantOpen then return end
	local p = LocalPlayer()
	if cfgB.InstantAdmin and (p:IsAdmin() or p:IsSuperAdmin()) then return end
	local proprio = self:GetOwner()
	if not IsValid(proprio) then return end
	local tr = proprio:GetEyeTrace()
	local porte = tr.Entity
	if not IsValid(porte) or not porte.isDoor or not porte:isDoor() then return end
	if proprio:EyePos():DistToSqr(tr.HitPos) > 4000 or porte:getKeysNonOwnable() or not porte:isKeysOwned() then return end
	local vie = porte:GetNWInt("BES_DoorHP", cfgB.DoorHealth or 100) / math.max(1, cfgB.DoorHealth or 100)
	local k = H.k
	local cle = math.floor(math.Clamp(vie, 0, 1) * 100)
	if dBelier.cle ~= cle then dBelier.cle = cle dBelier.porte = math.Clamp(vie, 0, 1) end
	local x, y = 960 - 180, 690
	if not H.Apercu then
		render.PushFilterMag(TEXFILTER.LINEAR)
		render.PushFilterMin(TEXFILTER.LINEAR)
	end
	local sp = H.Sprite("belier", cle, 0, 360, 74, MG_BELIER, dessinerBelier, dBelier)
	H.Poser(sp, x * k, y * k, 1)
	local pourcent = math.Clamp((self.GetBarPercent and self:GetBarPercent() or 0) / 100, 0, 1)
	local spc = H.Sprite("belier_curseur", 1, 0, 6, 20, MG_CURSEUR, dessinerCurseur, nil)
	H.Poser(spc, (x + 17 + 326 * pourcent - 3) * k, (y + 34) * k, 1)
	if not H.Apercu then
		render.PopFilterMin()
		render.PopFilterMag()
	end
end


local function dessinerMenotte(ox, oy, u)
	H.Boite(ox, oy, 118 * u, 28 * u, 10 * u, Color(7, 17, 27, 224))
	H.Icone("menottes", ox + 10 * u, oy + 7 * u, 20 * u, 14 * u, H.C.bleuClair)
	H.TexteEspace("MENOTTÉ", "titre", 13, ox + 36 * u, oy + H.LigneDeBase("titre", 13, 28) * u, H.C.craie, 0.06, u)
end

local menottes = {}
local escorte
local prochaineListe = 0
local aides = {}
local function relireJoueurs(p)
	for i = #menottes, 1, -1 do menottes[i] = nil end
	escorte = nil
	local pos = p:GetPos()
	for _, v in ipairs(player.GetAll()) do
		if v ~= p and v:Alive() and K.EstMenotte(v) then
			if v:GetPos():DistToSqr(pos) < 300 * 300 then menottes[#menottes + 1] = v end
			if v:GetNW2Entity("kvn_escorte_par") == p then escorte = v end
		end
	end
	local R = H.ToucheDe("+reload", "R")
	local nom = IsValid(escorte) and escorte:Nick() or ""
	if aides.R ~= R or aides.nom ~= nom then
		aides.R, aides.nom = R, nom
		aides.menotte = "[Clic gauche] Libérer · [Clic droit] Escorter · [" .. R .. "] Fouiller"
		aides.menotter = "[Clic gauche] Menotter"
		aides.escorte = "Tu escortes " .. nom .. " · [Clic droit] sur lui : le lâcher · sur une voiture : le faire monter"
	end
end

local MG0 = { 2, 2, 2, 2 }
local function coucheMenottes(maintenant)
	local p = LocalPlayer()
	if not IsValid(p) then return end
	local w = p:GetActiveWeapon()
	if not (IsValid(w) and w:GetClass() == "kvn_menottes") then return end
	if maintenant >= prochaineListe then
		prochaineListe = maintenant + 0.25
		relireJoueurs(p)
	end
	local k = H.k

	local pos = p:GetPos()
	for _, v in ipairs(menottes) do
		if IsValid(v) then
			local d = v:GetPos():Distance(pos)
			local a = math.Clamp(1 - (d - 100) / 200, 0, 1)
			if a > 0.02 then
				local tete = v:GetPos()
				tete.z = tete.z + v:OBBMaxs().z + 14
				local e = tete:ToScreen()
				if e.visible then
					local sp = H.Sprite("menotte_etiquette", 1, 0, 118, 28, MG0, dessinerMenotte, nil)
					H.Poser(sp, e.x - 59 * k, e.y - 28 * k, a)
				end
			end
		end
	end

	if not H.IndiceContexte then return end
	local vise = p:GetEyeTrace().Entity
	if IsValid(vise) and vise:IsPlayer() and p:EyePos():DistToSqr(vise:GetPos()) < 110 * 110 then
		if K.EstMenotte(vise) then
			if escorte ~= vise then H.IndiceContexte(aides.menotte) end
		elseif not (chasseur() and not enService() and isfunction(KvnChasseur.EstCible) and not KvnChasseur.EstCible(vise)) then

			H.IndiceContexte(aides.menotter)
		end
	elseif IsValid(escorte) and aides.escorte then
		H.IndiceContexte(aides.escorte)
	end
end


local function poserCoucheMenottes()
	if isfunction(H.Couche) then H.Couche("menottes", 55, coucheMenottes) end
end
poserCoucheMenottes()



local function positionBijouterie()
	local somme, n = Vector(0, 0, 0), 0
	local liste = (Jewelry_Robbery and istable(Jewelry_Robbery.ListGlass) and Jewelry_Robbery.ListGlass) or {}
	for _, e in pairs(liste) do
		if IsValid(e) then somme:Add(e:GetPos()) n = n + 1 end
	end
	if n == 0 then
		for _, e in ipairs(ents.FindByClass("jewelryrobbery_glass*")) do somme:Add(e:GetPos()) n = n + 1 end
	end
	if n == 0 then
		for _, e in ipairs(ents.FindByClass("jewelryrobbery_alarm*")) do somme:Add(e:GetPos()) n = n + 1 end
	end
	if n > 0 then return somme / n end
	return H.PositionLieu("bijouterie")
end

local function alerteBijouterie(debut)
	if not debut then
		if H.FinAlerteLocale then H.FinAlerteLocale("bijouterie") end
		return
	end
	if not H.AlerteLocale then return end
	local pos = positionBijouterie()
	H.AlerteLocale({ cle = "bijouterie", genre = "braquage", niveau = 3, titre = "Braquage de la bijouterie", lieu = "Bijouterie",
		sous = "Vitrines brisées", texte = "L'alarme sonne.", pos = pos,
		prime = cfg().PrimeBraquage, finLocale = RealTime() + 15 * 60 })
end

local function rien() end

local function poserBijouterie()
	local fait = false

	local R = net.Receivers
	local orig = R and R["networkrobbery.jewelry"]
	if isfunction(orig) and orig ~= H.BijouRecepteur then
		H.BijouRecepteurOrigine = orig
		H.BijouRecepteur = function(len, ply)
			if not policierEnService() then return H.BijouRecepteurOrigine(len, ply) end
			local ps = surface.PlaySound
			surface.PlaySound = rien
			H.BijouSilence = true
			local ok, err = pcall(H.BijouRecepteurOrigine, len, ply)
			H.BijouSilence = false
			surface.PlaySound = ps
			if not ok then ErrorNoHalt("[Kaven Police] bijouterie : " .. tostring(err) .. "\n") return end
			alerteBijouterie(Jewelry_Robbery and Jewelry_Robbery.RobberyHasStarted == true)
		end
		R["networkrobbery.jewelry"] = H.BijouRecepteur
		fait = true
	end

	if isfunction(JEWNOTIF) and JEWNOTIF ~= H.BijouNotif then
		H.BijouNotifOrigine = JEWNOTIF
		H.BijouNotif = function(msg, duree, ...)
			if not policierEnService() then return H.BijouNotifOrigine(msg, duree, ...) end

			return
		end
		JEWNOTIF = H.BijouNotif
		fait = true
	end


	local t = hook.GetTable().HUDPaint
	local icones = t and t["HUDPaint.Jewelry"]
	if isfunction(icones) and icones ~= H.BijouIcones then
		H.BijouIconesOrigine = icones
		H.BijouIcones = function() end
		hook.Add("HUDPaint", "HUDPaint.Jewelry", H.BijouIcones)
	end
	return fait
end


local FOURGON = "models/tdmcars/courier_truck.mdl"
local function trouverFourgon(coffrePos)
	local meilleur, dMax = nil, 0
	for _, e in ipairs(ents.FindByClass("prop_vehicle_jeep*")) do
		if IsValid(e) and string.lower(e:GetModel() or "") == FOURGON then
			local d = coffrePos and e:GetPos():Distance(coffrePos) or 99999
			if d > dMax then meilleur, dMax = e, d end
		end
	end
	return meilleur, dMax
end

local function alerteConvoi()
	if not H.AlerteLocale then return end
	local coffre = UBS_GLOBAL and IsValid(UBS_GLOBAL.SafeboxEntity) and UBS_GLOBAL.SafeboxEntity or ents.FindByClass("ubs_safebox")[1]
	local coffrePos = IsValid(coffre) and coffre:GetPos() or H.PositionLieu("banque")
	local fourgon, d = trouverFourgon(coffrePos)
	local t = { cle = "convoi", genre = "braquage", niveau = 3, titre = "Braquage en cours", prime = cfg().PrimeBraquage,
		finLocale = RealTime() + 120 }


	if IsValid(fourgon) and d > 1500 then
		t.titre = "Braquage du fourgon"
		t.lieu = "Fourgon blindé"
		t.sous = "Convoi de fonds"
		t.texte = "Le fourgon de fonds se fait attaquer."
		t.pos = fourgon:GetPos()
	else
		t.titre = "Braquage du convoi"
		t.lieu = "Banque centrale"
		t.sous = "Coffre des convoyeurs"
		t.texte = "Ils forcent le coffre des convoyeurs."
		t.pos = coffrePos
	end
	H.AlerteLocale(t)
end

local function poserConvoi()
	local U = UBS_GLOBAL
	if not istable(U) or not isfunction(U.Cop_GUI) then return false end
	if U.Cop_GUI == H.ConvoiEnveloppe then return true end
	H.ConvoiOrigine = U.Cop_GUI
	H.ConvoiEnveloppe = function(self, creer, ...)
		if creer and policierEnService() then
			alerteConvoi()
			return
		end
		return H.ConvoiOrigine(self, creer, ...)
	end
	U.Cop_GUI = H.ConvoiEnveloppe
	return true
end



local ORIGINES = {}
local casesPosees = false
local function outils() return cfg().OutilsCase or { "kvn_menottes", "dsr_taser", "weaponchecker", "badge_police_nationale", "dsr_megaphone", "stunstick" } end

local function poserCases(actif)
	local case = cfg().CaseOutils or 4
	local rang = {}
	for i, classe in ipairs(outils()) do
		rang[classe] = i
		local sw = weapons.GetStored(classe)
		if sw then
			if not ORIGINES[classe] then ORIGINES[classe] = { sw.Slot, sw.SlotPos } end
			if actif then sw.Slot, sw.SlotPos = case, i else sw.Slot, sw.SlotPos = ORIGINES[classe][1], ORIGINES[classe][2] end
		end
	end
	local p = LocalPlayer()
	if not IsValid(p) then return end
	for _, w in ipairs(p:GetWeapons()) do
		local classe = IsValid(w) and w:GetClass()
		local i = classe and rang[classe]
		if i then
			if not ORIGINES[classe] then ORIGINES[classe] = { w.Slot, w.SlotPos } end
			if actif then w.Slot, w.SlotPos = case, i else w.Slot, w.SlotPos = ORIGINES[classe][1], ORIGINES[classe][2] end
		end
	end
	casesPosees = actif
end

timer.Create("KvnPolice_Cases", 2, 0, function()
	local actif = policierEnService() == true
	if actif or casesPosees then poserCases(actif) end
end)



local function poserNotifs()
	local N = KvnNotif
	if not istable(N) or not isfunction(N.Ajouter) then return end
	if N.Ajouter == H.NotifEnveloppe then return end
	H.NotifOrigine = N.Ajouter
	H.NotifEnveloppe = function(spec, ...)
		if istable(spec) and spec.genre == "police" and policierEnService() then
			local texte = tostring(spec.texte or "")
			for _, motif in ipairs(cfg().FiltreNotifPolice or {}) do
				if string.find(texte, motif) then return nil end
			end
		end
		return H.NotifOrigine(spec, ...)
	end
	N.Ajouter = H.NotifEnveloppe
end



function H.PoserCorrectifs()
	poserCoucheMenottes()
	envelopperAgenda()
	envelopperVille()
	poserBricks()
	poserBijouterie()
	poserConvoi()
	poserNotifs()
end

local function poser() H.PoserCorrectifs() end
hook.Add("PostGamemodeLoaded", "KvnPolice_Correctifs", poser)
hook.Add("InitPostEntity", "KvnPolice_Correctifs", function()
	poser()
	timer.Simple(1, poser)
	timer.Simple(5, poser)
end)
hook.Add("OnReloaded", "KvnPolice_Correctifs", poser)

timer.Create("KvnPolice_Correctifs", 10, 12, poser)
if IsValid(LocalPlayer()) then timer.Simple(0, poser) end


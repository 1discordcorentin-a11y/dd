-- oink.industries
-- lua source: addons/kvn_optimisation/lua/autorun/client/kvn_prechauffe.lua



































if SERVER then
	AddCSLuaFile()
	return
end









local JEU_32 = jit ~= nil and jit.arch == "x86"

local BUDGET_MS = 4




local listeF4, i, prochain = nil, 0, 0
local dernierCout = 0

local function suivant()
	if not listeF4 or i >= #listeF4 then
		if listeF4 then
			MsgN(string.format("[KAVEN] prechauffe : %d modeles du F4 charges.", #listeF4))
		end
		listeF4 = nil
		hook.Remove("Think", "kaven_prechauffe")
		return
	end
	local now = SysTime()
	if now < prochain then return end
	i = i + 1
	local t0 = SysTime()
	util.PrecacheModel(listeF4[i])
	dernierCout = (SysTime() - t0) * 1000

	prochain = now + (dernierCout > BUDGET_MS and 0.05 or 0)
end

net.Receive("kaven_modeles_f4", function()
	if JEU_32 then return end
	local n = net.ReadUInt(16)
	if n == 0 then return end
	local json = util.Decompress(net.ReadData(n) or "")
	local liste = json and util.JSONToTable(json)
	if not istable(liste) then return end
	listeF4, i, prochain = liste, 0, SysTime() + 2
	hook.Add("Think", "kaven_prechauffe", suivant)
end)



local ACTIF = CreateClientConVar("kaven_prechauffe_monde", "1", true, false, "Charger en arriere-plan les modeles presents dans la partie avant de les voir. 0 pour couper.")
local PAS_S = 0.08
local REPOS_LOURD_S = 0.25

local faits = {}



local MAX_SKINS_AUTRES, skinsAutres = 24, 0
local attente = {}
local courant = nil
local prochainPas = 0
local modele
local rt
local statsMonde = { modeles = 0, materiaux = 0, ms = 0, max = 0, plus16 = 0, plus33 = 0, pires = {} }

local function noter(dt, quoi, m)
	statsMonde.ms = statsMonde.ms + dt
	if dt > statsMonde.max then statsMonde.max = dt end
	if dt > 16 then statsMonde.plus16 = statsMonde.plus16 + 1 end
	if dt > 33 then statsMonde.plus33 = statsMonde.plus33 + 1 end
	local p = statsMonde.pires
	if #p < 5 or dt > p[#p][1] then
		p[#p + 1] = { dt, quoi, m }
		table.sort(p, function(a, b) return a[1] > b[1] end)
		p[6] = nil
	end
end

local function cible()
	rt = rt or GetRenderTargetEx("kaven_prechauffe_rt", 64, 64, RT_SIZE_NO_CHANGE, MATERIAL_RT_DEPTH_SEPARATE, 0, 0, IMAGE_FORMAT_BGRA8888)
	return rt
end


local function chaufferMateriau(chemin)
	local mat = Material(chemin)
	if not mat or mat:IsError() then return end
	render.PushRenderTarget(cible())
	cam.Start2D()
		surface.SetMaterial(mat)
		surface.SetDrawColor(255, 255, 255, 255)
		surface.DrawTexturedRect(0, 0, 64, 64)
	cam.End2D()
	render.PopRenderTarget()
end



local function dessinerModele(e)
	if not IsValid(modele) then return end
	local rayon = math.max(8, modele:BoundingRadius())
	render.PushRenderTarget(cible())
	render.Clear(0, 0, 0, 0, true, true)
	cam.Start3D(Vector(rayon * 2, 0, 0), Angle(0, 180, 0), 60, 0, 0, 64, 64, 1, rayon * 6)
	render.SuppressEngineLighting(true)
	modele:SetPos(vector_origin)
	modele:SetupBones()
	modele:DrawModel()
	render.SuppressEngineLighting(false)
	cam.End3D()
	render.PopRenderTarget()
end

local fileExists = file.Exists








local function lireChaine(f, pos)
	f:Seek(pos)
	local morceaux = {}
	local taille = f:Size()
	for _ = 1, 16 do

		local reste = taille - f:Tell()
		if reste <= 0 then break end
		local s = f:Read(math.min(16, reste))
		if not s or s == "" then break end
		local z = string.find(s, "\0", 1, true)
		if z then
			morceaux[#morceaux + 1] = string.sub(s, 1, z - 1)
			break
		end
		morceaux[#morceaux + 1] = s
	end
	return table.concat(morceaux)
end

local function materiauxDuFichier(chemin)
	local f = file.Open(chemin, "rb", "GAME")
	if not f then return nil end
	local ok, liste = pcall(function()
		if f:Size() < 240 or f:Read(4) ~= "IDST" then return nil end
		f:Seek(204)
		local nTex, iTex, nDos, iDos = f:ReadLong(), f:ReadLong(), f:ReadLong(), f:ReadLong()
		if nTex < 0 or nTex > 256 or nDos < 0 or nDos > 32 then return nil end
		local dossiers = {}
		for k = 0, nDos - 1 do
			f:Seek(iDos + k * 4)
			dossiers[#dossiers + 1] = string.lower(string.gsub(lireChaine(f, f:ReadLong()), "\\", "/"))
		end
		local out = {}
		for k = 0, nTex - 1 do
			local base = iTex + k * 64
			f:Seek(base)
			local nom = string.lower(string.gsub(lireChaine(f, base + f:ReadLong()), "\\", "/"))
			for _, d in ipairs(dossiers) do
				local mat = d .. nom
				if fileExists("materials/" .. mat .. ".vmt", "GAME") then
					out[#out + 1] = mat
					break
				end
			end
		end
		return out
	end)
	f:Close()
	return ok and liste or nil
end


local function chargerModele(e)
	util.PrecacheModel(e.m)
	if not IsValid(modele) then
		modele = ClientsideModel(e.m, RENDERGROUP_OPAQUE)
		if not IsValid(modele) then return false end
		modele:SetNoDraw(true)
	else
		modele:SetModel(e.m)
	end
	modele:SetSkin(e.s or 0)
	if e.b and e.b ~= "" then
		local k = 0
		for v in string.gmatch(e.b, "[^,]+") do
			modele:SetBodygroup(k, tonumber(v) or 0)
			k = k + 1
		end
	end
	return true
end






local ATTENTE_MAX_S = 20
local dernierTir, attenteDepuis = 0, nil
local function calme(now)
	local lp = LocalPlayer()
	if not IsValid(lp) then return true end
	if lp:KeyDown(IN_ATTACK) or lp:KeyDown(IN_ATTACK2) then dernierTir = now end
	if now - dernierTir < 1.5 or IsValid(lp:GetVehicle()) then
		attenteDepuis = attenteDepuis or now
		return now - attenteDepuis >= ATTENTE_MAX_S
	end
	return true
end




local function pas()
	local now = SysTime()
	if now < prochainPas then return end
	if not calme(now) then
		prochainPas = now + 0.25
		return
	end
	attenteDepuis = nil
	local t0 = SysTime()
	local quoi, nom = "materiau", nil
	if not courant then
		local e = table.remove(attente, 1)
		if not e then hook.Remove("PostRender", "kaven_prechauffe_monde") return end
		if string.sub(e.m, 1, 4) == "mat:" then

			quoi, nom = "materiau", string.sub(e.m, 5)
			chaufferMateriau(nom)
			statsMonde.materiaux = statsMonde.materiaux + 1
		else
			quoi, nom = "lecture", e.m
			if fileExists(e.m, "GAME") then
				e.materiaux = materiauxDuFichier(e.m)
				e.i = 0
				e.etape = e.materiaux and "materiaux" or "modele"
				courant = e
			end
		end
	elseif courant.etape == "materiaux" then
		courant.i = courant.i + 1
		local m = courant.materiaux[courant.i]
		if m then
			nom = m
			chaufferMateriau(m)
			statsMonde.materiaux = statsMonde.materiaux + 1
		else
			courant.etape = courant.modeleCharge and "dessin" or "modele"
			prochainPas = now
			return
		end
	elseif courant.etape == "modele" then
		quoi, nom = "modele", courant.m
		if not chargerModele(courant) then
			courant = nil
		else
			courant.modeleCharge = true
			if courant.materiaux then
				courant.etape = "dessin"
			else

				courant.materiaux = modele:GetMaterials() or {}
				courant.i = 0
				courant.etape = "materiaux"
			end
		end
	else
		quoi, nom = "dessin", courant.m
		dessinerModele(courant)
		statsMonde.modeles = statsMonde.modeles + 1
		courant = nil
	end
	local dt = (SysTime() - t0) * 1000
	noter(dt, quoi, nom)
	prochainPas = now + (dt > 6 and REPOS_LOURD_S or PAS_S)
end

net.Receive("kaven_modeles_monde", function()
	if JEU_32 then return end
	local n = net.ReadUInt(16)
	if n == 0 then return end
	local json = util.Decompress(net.ReadData(n) or "")
	local liste = json and util.JSONToTable(json)
	if not istable(liste) then return end
	if not ACTIF:GetBool() then return end
	local ajoutes = 0
	for _, t in ipairs(liste) do
		if istable(t) and isstring(t[1]) then
			local skin = string.sub(t[1], 1, 4) == "mat:"
			if not skin or skinsAutres < MAX_SKINS_AUTRES then
				local cle = t[1] .. "|" .. tostring(t[2] or 0) .. "|" .. tostring(t[3] or "")
				if not faits[cle] then
					faits[cle] = true
					if skin then skinsAutres = skinsAutres + 1 end
					attente[#attente + 1] = { m = t[1], s = tonumber(t[2]) or 0, b = tostring(t[3] or "") }
					ajoutes = ajoutes + 1
				end
			end
		end
	end
	if ajoutes > 0 then


		prochainPas = math.max(prochainPas, SysTime() + 3)


		hook.Add("PostRender", "kaven_prechauffe_monde", pas)
	end
end)

















local function accessoiresDe(noeud, sortie, profondeur)
	if not istable(noeud) or profondeur > 4 then return end
	local nom = noeud.Installed or noeud.i
	local att = nom ~= nil and ARC9 and ARC9.GetAttTable and ARC9.GetAttTable(nom)
	if istable(att) then
		if isstring(att.ModelMaterial) and att.ModelMaterial ~= "" then sortie[#sortie + 1] = "mat:" .. att.ModelMaterial end
		for i = 0, 15 do
			local a, b = att["SubMaterial" .. i], att["ModelSubMaterial" .. i]
			if isstring(a) and a ~= "" then sortie[#sortie + 1] = "mat:" .. a end
			if isstring(b) and b ~= "" then sortie[#sortie + 1] = "mat:" .. b end
		end
		if isstring(att.Model) and att.Model ~= "" then sortie[#sortie + 1] = att.Model end
	end
	local sous = noeud.SubAttachments or noeud.s
	if istable(sous) then
		for _, n in pairs(sous) do accessoiresDe(n, sortie, profondeur + 1) end
	end
end


local function sauvegardeArc9(w)
	local cv = GetConVar("arc9_autosave")
	if not (ARC9 and ARC9.PresetPath and cv and cv:GetBool() and isfunction(w.GetPresetBase)) then return nil end
	local ok, arbre = pcall(function()
		local chemin = ARC9.PresetPath .. w:GetPresetBase() .. "/autosave.txt"
		if not file.Exists(chemin, "DATA") then return nil end
		local str = file.Read(chemin, "DATA")
		if not isstring(str) or str == "" then return nil end
		if string.sub(str, 1, 1) == "{" then return util.JSONToTable(str) end
		if string.sub(str, 1, 5) == "name=" then str = string.Split(str, string.char(10))[2] end
		return isfunction(w.ImportPresetCode) and w:ImportPresetCode(str) or nil
	end)
	return ok and istable(arbre) and arbre or nil
end

local function prechaufferArme(w)
	if JEU_32 or not (IsValid(w) and ACTIF:GetBool()) then return end

	local liste = {}
	for _, m in ipairs({ "ViewModel", "WorldModel", "WorldModelMirror" }) do
		if isstring(w[m]) and w[m] ~= "" then liste[#liste + 1] = w[m] end
	end
	if w.ARC9 and ARC9 then
		local okA = pcall(function()
			for _, slot in pairs(w.Attachments or {}) do accessoiresDe(slot, liste, 0) end
			if w:GetOwner() == LocalPlayer() then
				for _, slot in pairs(sauvegardeArc9(w) or {}) do accessoiresDe(slot, liste, 0) end
			end
		end)
		if not okA then statsMonde.erreursArmes = (statsMonde.erreursArmes or 0) + 1 end
	end
	local nouveaux = {}
	for _, m in ipairs(liste) do
		if isstring(m) and m ~= "" then
			local cle = m .. "|0|"
			if not faits[cle] then
				faits[cle] = true
				nouveaux[#nouveaux + 1] = { m = m, s = 0, b = "" }
			end
		end
	end

	for i = #nouveaux, 1, -1 do table.insert(attente, 1, nouveaux[i]) end
	local ajoutes = #nouveaux
	if ajoutes > 0 then
		prochainPas = math.max(prochainPas, SysTime() + 1)
		hook.Add("PostRender", "kaven_prechauffe_monde", pas)
	end
end

hook.Add("HUDWeaponPickedUp", "kaven_prechauffe_armes", function(w) prechaufferArme(w) end)
hook.Add("InitPostEntity", "kaven_prechauffe_armes", function()
	timer.Simple(8, function()
		local lp = LocalPlayer()
		if not IsValid(lp) then return end

		for i, w in ipairs(lp:GetWeapons()) do
			timer.Simple((i - 1) * 0.1, function() if IsValid(w) then prechaufferArme(w) end end)
		end
	end)
end)

concommand.Add("kaven_prechauffe", function()
	if JEU_32 then MsgN("[KAVEN] prechauffe coupee : jeu en 32 bits (memoire plafonnee a 4 Go).") end
	MsgN(string.format("[KAVEN] prechauffe F4 : %s", listeF4 and (i .. " / " .. #listeF4 .. " modeles") or "terminee ou pas encore recue"))
	MsgN(string.format("[KAVEN] prechauffe monde : %d modeles et %d materiaux chauffes (%.0f ms en tout, pas le plus long %.1f ms), %d en attente%s",
		statsMonde.modeles, statsMonde.materiaux, statsMonde.ms, statsMonde.max, #attente, courant and (", en cours : " .. courant.m) or ""))
	MsgN(string.format("[KAVEN] prechauffe monde : %d pas de plus de 16 ms, %d de plus de 33 ms", statsMonde.plus16, statsMonde.plus33))
	for _, p in ipairs(statsMonde.pires) do MsgN(string.format("    %6.1f ms  %-8s %s", p[1], p[2], tostring(p[3]))) end
end)


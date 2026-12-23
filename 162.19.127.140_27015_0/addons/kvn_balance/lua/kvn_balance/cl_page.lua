-- oink.industries
-- lua source: addons/kvn_balance/lua/kvn_balance/cl_page.lua



















KvnBalance = KvnBalance or {}
local B = KvnBalance
B.Page = B.Page or {}
local PG = B.Page

local DISTANCE = 300
local DUREE_FIN = 10
local DUREE_RELANCE = 12



B.Web = {}
do
	local total, recus = tonumber(B.WebMorceaux) or 0, 0
	for n = 1, total do
		local f = "kvn_balance/cl_web_" .. n .. ".lua"
		if file.Exists(f, "LUA") then include(f) end
		if isstring(B.Web[n]) then recus = recus + 1 end
	end
	if recus ~= total or total == 0 then
		ErrorNoHalt("[Kaven Balance] page incomplète : " .. recus .. " morceau(x) sur " .. total .. "\n")
		B.Web = nil
	end
end

local page
local ouvert, pret = false, false
local file_js = {}
local pnj = nil
local aDistance = false
local sequence = false
local finJusqua, smsJusqua, alerteJusqua, relanceJusqua = 0, 0, 0, 0
local tuyau = nil
local suiviActif = false
local derniereReplique = nil
local transfoJusqua = 0
local zoneSuivi = nil

local function action(nom, valeur)
	if isfunction(B.Action) then
		B.Action(nom, valeur)
	else
		print("[Kaven Balance] action « " .. tostring(nom) .. " » sans destinataire (KvnBalance.Action absent)")
	end
end

local function js(code)
	if IsValid(page) and pret then page:QueueJavascript(code) else file_js[#file_js + 1] = code end
end

local function versPage(genre, t)
	js("if(window.KavenBalance)KavenBalance.recevoir(" .. string.format("%q", genre) .. "," .. (util.TableToJSON(t or {}) or "{}") .. ")")
end
PG.Calque = versPage

local function entrees(prises)
	if not IsValid(page) then return end
	if prises then
		page:MakePopup()
		page:SetMouseInputEnabled(true)
		page:SetKeyboardInputEnabled(true)
	else
		page:SetMouseInputEnabled(false)
		page:SetKeyboardInputEnabled(false)
		page:KillFocus()
	end
end

local function quelqueChose()
	local t = CurTime()
	return ouvert or sequence or suiviActif or t < finJusqua or t < smsJusqua or t < alerteJusqua
end


local function majVisible()
	if not IsValid(page) then return end
	if quelqueChose() then
		page:SetVisible(true)
	else
		timer.Create("KvnBalance_Cacher", 0.5, 1, function()
			if not quelqueChose() and IsValid(page) then page:SetVisible(false) end
		end)
	end
end

local function creer()
	local h = vgui.Create("DHTML")
	h:SetPos(0, 0)
	h:SetSize(ScrW(), ScrH())
	h:SetAllowLua(false)
	local function prete()
		pret = true
		for _, code in ipairs(file_js) do h:QueueJavascript(code) end
		file_js = {}
	end
	h:AddFunction("kaven", "pret", prete)
	h:AddFunction("kaven", "action", function(json)
		local d = util.JSONToTable(json or "") or {}
		local nom = d.a
		if type(nom) ~= "string" then return end
		if nom == "pret" then return prete() end

		if nom == "son" then
			if isfunction(B.Sons) then B.Sons(tostring(d.v or "")) end
			return
		end
		if nom == "passer" then
			if isfunction(B.Taire) then B.Taire() end
			return
		end

		if nom == "zone" then
			local v = d.v
			zoneSuivi = istable(v) and tonumber(v.x) and tonumber(v.y) and tonumber(v.w) and tonumber(v.h)
				and { x = tonumber(v.x), y = tonumber(v.y), w = tonumber(v.w), h = tonumber(v.h) } or nil
			return
		end
		if nom == "contratFini" then
			timer.Remove("KvnBalance_Contrat")
			PG.Fermer(true)
			return
		end
		if nom == "fermer" then
			PG.Fermer()
			action("fermer")
			return
		end
		if not ouvert then return end
		if nom == "aurevoir" or nom == "jyvais" or nom == "gang" then

			if isfunction(B.Taire) then B.Taire() end
		end
		action(nom, d.v)
	end)
	h:SetHTML(table.concat(B.Web or {}))
	h:SetMouseInputEnabled(false)
	h:SetKeyboardInputEnabled(false)
	h:SetVisible(false)
	page = h




	timer.Create("KvnBalance_Pret", 1, 0, function()
		if pret or not IsValid(h) or page ~= h then timer.Remove("KvnBalance_Pret") return end
		if h:IsLoading() then return end
		h:RunJavascript("if(window.KavenBalance&&window.kaven&&typeof window.kaven.action==='function'){window.kaven.action(JSON.stringify({a:'pret'}))}")
	end)
	return h
end

local function pageValide()
	if IsValid(page) and (page:GetWide() ~= ScrW() or page:GetTall() ~= ScrH()) then
		page:Remove()
		page, pret = nil, false
	end
	if not IsValid(page) then creer() end
	return page
end


hook.Add("InitPostEntity", "KvnBalance_PagePrete", function()

	timer.Simple(8, function() (KvnAccueil and KvnAccueil.ApresArrivee or function(_, f) f() end)("balance", function() if B.Web and #B.Web > 0 then pageValide() end end) end)
end)




function PG.Replique(r, apres)
	if not (r and r.texte) then return end
	local canal = r.canal or "voix"
	local function ecrire(ms)
		versPage("replique", { texte = r.texte, duree = ms, canal = canal })
		if apres then timer.Simple(ms / 1000 + 0.45, apres) end
	end
	if isfunction(B.Parle) then B.Parle(r, ecrire) else ecrire(math.max(1200, #r.texte * 70)) end
end

local function rejouerSiNouvelle(etat)
	local d = etat and etat.dire
	if not d or not d.n or d.n == derniereReplique then return end
	derniereReplique = d.n
	PG.Replique({ id = d.id, texte = d.texte, canal = aDistance and "tel" or "voix" })
end



function PG.Ouvert() return ouvert and IsValid(page) end
function PG.SuiviActif() return suiviActif end

local function cadreDe(etat)
	return (etat and etat.ecran == "mission") and "gauche" or "centre"
end


function PG.Fermer(enSilence)
	if B.Camera then B.Camera.Arreter() end
	if not ouvert and not sequence then return end
	ouvert = false
	sequence = false
	pnj = nil
	if IsValid(page) then
		entrees(false)
		if not enSilence then versPage("sortir", {}) end
	end
	majVisible()
end


function PG.Ouvrir(etat)
	if not B.Web or #B.Web == 0 then return end
	etat = etat or {}
	if KAVEN and KAVEN.Menus and KAVEN.Menus.FermerAutres then pcall(KAVEN.Menus.FermerAutres, "balance") end

	PG.CacherFin()
	relanceJusqua = 0
	pageValide()
	pnj = tonumber(etat.pnj) and Entity(etat.pnj) or nil
	aDistance = etat.aDistance == true
	if not ouvert then
		ouvert = true
		majVisible()
		entrees(true)
	end
	if not aDistance and IsValid(pnj) and B.Camera then B.Camera.Demarrer(pnj, cadreDe(etat)) end
	versPage("ouvrir", etat)
	rejouerSiNouvelle(etat)
end


function PG.Maj(etat)
	if not ouvert then return PG.Ouvrir(etat) end
	etat = etat or {}
	if tonumber(etat.pnj) then pnj = Entity(etat.pnj) end
	aDistance = etat.aDistance == true
	if not aDistance and B.Camera and B.Camera.Active() then B.Camera.Cadre(cadreDe(etat)) end
	versPage("maj", etat)
	rejouerSiNouvelle(etat)
end


function PG.RepliqueSeule(r)
	if not ouvert then
		if r and r.fermer then return end
	end
	PG.Replique(r, r.fermer and function() if ouvert then PG.Fermer() end end or nil)
end



function PG.Transformation(t)
	pageValide()
	sequence = true
	ouvert = false
	majVisible()
	entrees(true)
	transfoJusqua = CurTime() + 2.4
	local r = t.dire
	versPage("transformation", { gang = t.gang, nom = t.nom, replique = r and r.texte or "" })
	if r then timer.Simple(0.9, function() PG.Replique(r) end) end
end

function PG.Contrat(t)
	pageValide()
	local loin = not ouvert and not sequence and not (B.Camera and B.Camera.Active())





	if t.police then
		local r = t.dire
		if not loin then PG.Fermer() end
		if r and isfunction(B.Parle) then B.Parle({ id = r.id, texte = r.texte, canal = loin and "tel" or "voix" }) end
		return
	end
	sequence = true
	ouvert = false
	majVisible()

	entrees(not loin)
	local r = t.dire
	local data = table.Copy(t)
	data.dire = nil
	data.replique = r and r.texte or ""
	versPage("contrat", data)
	local attente = math.max(0, transfoJusqua - CurTime()) + 1.3
	if r then timer.Simple(attente, function() PG.Replique({ id = r.id, texte = r.texte, canal = loin and "tel" or "voix" }) end) end

	timer.Create("KvnBalance_Contrat", attente + 6, 1, function()
		if sequence then sequence = false PG.Fermer(true) end
	end)
end




function PG.Suivi(m, avant)
	if not B.Web or #B.Web == 0 then return end
	if m.aucune then
		if suiviActif then
			suiviActif = false
			versPage("suivi", { aucune = true })
			majVisible()
		end
		return
	end
	pageValide()

	if not avant or avant.aucune or avant.id ~= m.id then PG.CacherFin() end

	if avant and not avant.aucune and avant.id == m.id and (m.etape or 1) > (avant.etape or 1) then
		local fait = (avant.etapes or {})[avant.etape or 1]
		if fait then versPage("etapeFaite", { texte = fait }) end
		local mots = m.police and { "Bien, chef. La suite.", "Une de faite. Continuez." }
			or { "Bien. Continue.", "Une de faite.", "Nickel. La suite.", "T'es en avance." }
		PG.Sms({ qui = "La Balance", texte = mots[math.random(#mots)] })
	end
	suiviActif = true
	versPage("suivi", {
		titre = m.titre, taille = m.taille or 1, police = m.police == true, etapes = m.etapes or {}, etape = m.etape or 1,
		part = m.paie or 0, flics = m.flics and "prévenus" or "pas prévenus", equipe = m.equipe,
		depuis = m.debut and B.Duree(CurTime() - m.debut) or "", dist = "",
	})
	majVisible()
end





hook.Add("Think", "KvnBalance_Zone", function()
	local z = zoneSuivi
	if not (z and suiviActif and IsValid(page) and page:IsVisible()) then return end
	local Z = KAVEN and KAVEN.Zones
	if not (Z and Z.Poser) then return end
	Z.Poser("kvn_balance_suivi", z.x, z.y, z.w, z.h, Z.RANG and Z.RANG.fixe or 10)
end)


local derniereDist = nil
timer.Create("KvnBalance_Distance", 1, 0, function()
	if not suiviActif then return end
	local m = B.Mission
	local moi = LocalPlayer()
	if not (m and not m.aucune and IsValid(moi)) then return end
	local c = m.cible or m.gps
	local txt = ""
	if tonumber(m.rebours) then

		txt = math.max(0, math.ceil(tonumber(m.rebours) - CurTime())) .. " s"
	elseif c and c.x then
		local e = tonumber(c.e) and c.e > 0 and Entity(c.e) or nil
		local pos = IsValid(e) and e:GetPos() or Vector(c.x, c.y, c.z or 0)
		local mtr = math.floor(moi:GetPos():Distance(pos) / 40 + 0.5)
		txt = mtr >= 1000 and (string.gsub(string.format("%.1f km", mtr / 1000), "%.", ",")) or (math.max(1, math.floor(mtr / 5 + 0.5) * 5) .. " m")
	end
	if txt ~= derniereDist then
		derniereDist = txt
		versPage("distance", { dist = txt })
	end
end)


function PG.Sms(t)
	if not B.Web or #B.Web == 0 then return end
	pageValide()
	local r = t.dire
	if r then

		if isfunction(B.Sons) and r.canal ~= "radio" then B.Sons("telephone_sonne") end
		timer.Simple(r.canal == "radio" and 0 or 0.6, function()
			local function montrer(ms)
				smsJusqua = math.max(smsJusqua, CurTime() + math.max(6, ms / 1000 + 2.5))
				majVisible()
				versPage("sms", { qui = t.qui or (r.canal == "radio" and "La Balance · radio" or "La Balance · appel"),
					texte = "« " .. r.texte .. " »", appel = true, duree = ms, quand = "à l'instant" })
			end
			if isfunction(B.Parle) then B.Parle(r, montrer) else montrer(2000) end
		end)
	else
		if isfunction(B.Sons) then B.Sons("telephone_vibre") end
		smsJusqua = math.max(smsJusqua, CurTime() + 6)
		majVisible()
		versPage("sms", { qui = t.qui or "La Balance", texte = t.texte, appel = false, duree = 0, quand = "à l'instant" })
	end
	timer.Create("KvnBalance_Sms", 9, 1, majVisible)
end


function PG.Alerte(t)
	if not B.Web or #B.Web == 0 then return end
	pageValide()
	local duree = t.genre == "tuyau" and (tonumber(t.duree) or 12) or 6
	alerteJusqua = CurTime() + duree
	if t.genre == "tuyau" then tuyau = { cle = t.cle, fin = CurTime() + duree } end
	majVisible()
	local data = table.Copy(t)
	data.dire = nil
	versPage("alerte", data)
	if t.genre == "flics" and isfunction(B.Sons) then B.Sons("flics_alerte") end
	if t.dire then
		local cle = t.cle
		timer.Simple(t.genre == "flics" and 1.4 or 0.2, function()

			if t.genre == "tuyau" and not (tuyau and tuyau.cle == cle) then return end
			PG.Sms({ qui = t.genre == "tuyau" and "La Balance · radio" or "La Balance · appel", dire = t.dire })
		end)
	end
	timer.Create("KvnBalance_Alerte", duree + 0.2, 1, function()
		tuyau = nil
		majVisible()
	end)
end







function PG.CacherFin()
	finJusqua = 0
	timer.Remove("KvnBalance_Fin")
	if IsValid(page) then versPage("finCacher", {}) end
	majVisible()
end


function PG.Fin(fin)
	if not B.Web or #B.Web == 0 then return end
	pageValide()
	finJusqua = CurTime() + DUREE_FIN
	majVisible()
	if not ouvert then entrees(false) end
	local data = table.Copy(fin or {})
	data.dire = nil
	versPage("fin", data)
	timer.Create("KvnBalance_Fin", DUREE_FIN, 1, function() PG.CacherFin() end)
	local r = fin and fin.dire
	if fin and not fin.reussie and isfunction(B.Sons) then B.Sons("echec") end
	if r then

		timer.Simple(fin.reussie and 2.1 or 0.9, function() PG.Replique(r) end)
	end
	if fin and not fin.reussie and not fin.police then
		timer.Create("KvnBalance_Relance", 30, 1, function()
			if ouvert or not (B.Mission and B.Mission.aucune) then return end
			relanceJusqua = CurTime() + DUREE_RELANCE
			local id = B.Voix and B.Voix.Tirer("relance")
			PG.Sms({ qui = "La Balance", dire = id and { id = id, texte = B.Voix.Texte(id) .. " Appuie sur E.", canal = "tel" } or nil,
				texte = "Oublie ça. J'ai mieux pour toi. Appuie sur E quand tu veux." })
		end)
	end
end


hook.Add("PlayerBindPress", "KvnBalance_FinEncore", function(ply, bind, pressed)
	if not pressed or ouvert or sequence then return end
	local e = string.find(bind, "+use", 1, true) ~= nil
	local r = string.find(bind, "+reload", 1, true) ~= nil
	if not (e or r) then return end
	if tuyau and CurTime() < tuyau.fin then
		if e then
			action("tuyau", tuyau.cle)
		else


			if isfunction(B.Taire) then B.Taire() end
			smsJusqua = 0
		end
		tuyau = nil
		alerteJusqua = 0
		versPage("alerteCacher", {})
		majVisible()
		return
	end
	if CurTime() < finJusqua or CurTime() < relanceJusqua then
		relanceJusqua = 0
		if e then
			action("encore")
		else
			local id = B.Voix and B.Voix.Tirer("aplus")
			PG.CacherFin()
			if id and isfunction(B.Parle) then B.Parle({ id = id, texte = B.Voix.Texte(id), canal = "tel" }) end
		end
	end
end)




hook.Add("OnPauseMenuShow", "KvnBalance_Page", function()
	if sequence then

		PG.Fermer()
		return false
	end
	if ouvert then
		if isfunction(B.Taire) then B.Taire() end
		PG.Fermer()
		action("fermer")
		return false
	end
end)


timer.Create("KvnBalance_Page", 0.25, 0, function()
	if not ouvert then return end
	local moi = LocalPlayer()
	if not IsValid(moi) or not moi:Alive() then
		PG.Fermer()
		action("fermer")
		return
	end
	if not aDistance and IsValid(pnj) and pnj:GetPos():DistToSqr(moi:GetPos()) > DISTANCE * DISTANCE then
		PG.Fermer()
		action("fermer")
	end
end)

if KAVEN and KAVEN.Menus and KAVEN.Menus.Enregistrer then
	KAVEN.Menus.Enregistrer("balance", function() return PG.Ouvert() end, function() PG.Fermer() end)
end
hook.Add("InitPostEntity", "KvnBalance_PageListe", function()
	if KAVEN and KAVEN.Menus and KAVEN.Menus.Enregistrer then
		KAVEN.Menus.Enregistrer("balance", function() return PG.Ouvert() end, function() PG.Fermer() end)
	end
end)


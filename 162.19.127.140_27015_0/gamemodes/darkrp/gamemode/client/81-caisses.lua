-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/81-caisses.lua













local C = KAVEN.Caisses
local N = KAVEN.Net

C.Moi = C.Moi or { refs = {}, equipes = {} }

local rapideCvar = CreateClientConVar("kaven_caisses_rapide", "0", true, true, "Ouverture rapide des caisses (1 = oui)")
local sonCvar = CreateClientConVar("kaven_caisses_son", "1", true, false, "Sons du menu des caisses (1 = oui)")


local majeurCvar = CreateClientConVar("kaven_caisses_majeur", "0", true, false, "18 ans ou plus, coche dans le menu des caisses")

local imagesCvar = CreateClientConVar("kaven_caisses_images", "", false, false, "Adresse des images des caisses (vide = kavenrp.fr)")
local journalCvar = CreateClientConVar("kaven_caisses_journal", "0", false, false, "Journal de la page des caisses dans data/ (essais)")

local fond, page
local etatJson = "{}"
local catalogueJson


local borneJson



local appuis = 0
local function jetonClic()
	appuis = appuis + 1
	local sid = IsValid(LocalPlayer()) and LocalPlayer():SteamID64() or nil
	sid = string.gsub(tostring(sid or "0"), "[^%w]", "")
	return string.sub(string.format("%s-%d-%d-%06d%03d", sid, os.time(), appuis, math.random(0, 999999), math.floor(SysTime() * 1000) % 1000), 1, 100)
end



local function js(code)
	if IsValid(page) then page:QueueJavascript(code) end
end

local function versPage(genre, json)
	js("KavenCaisses.recevoir(" .. string.format("%q", genre) .. "," .. (json or "{}") .. ")")
end

local function lire(json)
	local d = isstring(json) and util.JSONToTable(json) or nil
	return istable(d) and d or {}
end






local ouvert = false




local matFlou = Material("pp/blurscreen")
local function dessinerFlou(pnl, f)
	if f <= 0 then return end
	local x, y = pnl:LocalToScreen(0, 0)
	surface.SetMaterial(matFlou)
	surface.SetDrawColor(255, 255, 255, 255)
	for i = 0.33, 1, 0.33 do
		matFlou:SetFloat("$blur", f * 5 * i)
		matFlou:Recompute()
		render.UpdateScreenEffectTexture()
		surface.DrawTexturedRect(-x, -y, ScrW(), ScrH())
	end
	surface.SetDrawColor(10, 10, 10, 200 * f)
	surface.DrawRect(-x, -y, ScrW(), ScrH())
end






local texFlou, matFige
local function texturesFlou()
	local nom = "kvn_caisses_flou_" .. ScrW() .. "x" .. ScrH()
	if not texFlou or texFlou:GetName() ~= nom then
		texFlou = GetRenderTarget(nom, ScrW(), ScrH())
		matFige = CreateMaterial(nom .. "_mat", "UnlitGeneric", { ["$basetexture"] = texFlou:GetName(), ["$vertexalpha"] = 1, ["$vertexcolor"] = 1 })
	end
	return texFlou, matFige
end

local function flou()
	local f = vgui.Create("DPanel")
	f:SetPos(0, 0)
	f:SetSize(ScrW(), ScrH())
	f:SetMouseInputEnabled(false)
	f:SetKeyboardInputEnabled(false)
	f.debut = SysTime()
	function f:Paint()
		local p = self.fin and (1 - math.Clamp((SysTime() - self.fin) / 0.16, 0, 1)) or math.Clamp((SysTime() - self.debut) / 0.25, 0, 1)
		if self.fige then

			if p <= 0 then return end
			local x, y = self:LocalToScreen(0, 0)
			surface.SetMaterial(self.fige)
			surface.SetDrawColor(255, 255, 255, 255 * p)
			surface.DrawTexturedRect(-x, -y, ScrW(), ScrH())
			return
		end
		dessinerFlou(self, p)
		if p >= 1 and not self.fin then

			local tex, mat = texturesFlou()
			render.CopyRenderTargetToTexture(tex)
			self.fige = mat
		end
	end
	return f
end


C.FondFlou = flou



local fermeture = 0
function C.Fermer()
	ouvert = false
	fermeture = fermeture + 1


	if borneJson then
		borneJson = nil
		if IsValid(page) then page:RunJavascript("if(window.KavenCaisses&&KavenCaisses.recevoir)KavenCaisses.recevoir('borne',{active:false});") end
	end
	local jeton = fermeture
	local f = fond
	if IsValid(f) then f.fin = SysTime() end
	if IsValid(page) then
		page:SetMouseInputEnabled(false)
		page:SetKeyboardInputEnabled(false)
		page:KillFocus()
		page:RunJavascript("if(window.KavenCaisses&&KavenCaisses.sortir)KavenCaisses.sortir();")
	end
	timer.Simple(0.16, function()
		if IsValid(f) then f:Remove() end
		if fond == f then fond = nil end
		if jeton ~= fermeture or ouvert then return end
		if IsValid(page) then

			page:RunJavascript("if(window.KavenCaisses&&KavenCaisses.dormir)KavenCaisses.dormir();")
			page:SetVisible(false)
		end
	end)
end


function C.Ouvert() return ouvert and IsValid(page) end




function C.Ouvrir(caisseId, vue)
	if ouvert and IsValid(page) then
		if caisseId and C.ParId[caisseId] then versPage("aller", util.TableToJSON({ vue = "caisse", extra = { sel = C.ParId[caisseId].rang - 1 } })) end
		return
	end

	if IsValid(page) and (page:GetWide() ~= ScrW() or page:GetTall() ~= ScrH()) then page:Remove() page = nil end
	if IsValid(page) then

		fermeture = fermeture + 1
		if IsValid(fond) then fond:Remove() end
		fond = flou()
		page.prechauffe = nil
		page:SetAlpha(255)
		page:SetVisible(true)
		page:MakePopup()
		page:SetMouseInputEnabled(true)
		page:SetKeyboardInputEnabled(true)
		ouvert = true
		page:QueueJavascript("KavenCaisses.reveiller(" .. (vue and string.format("%q", vue) or "null") .. "," .. (caisseId and C.ParId[caisseId] and string.format("%q", caisseId) or "null") .. ")")
		N.Envoyer("kvn.caisses.demander", {})
		return
	end
	if not KAVEN.CaissesWeb then return end
	local f = flou()
	C.CreerPage(caisseId, vue, false)
	fond = f
	ouvert = true
	N.Envoyer("kvn.caisses.demander", {})
end



function C.CreerPage(caisseId, vue, prechauffe)



	local h = vgui.Create("DHTML")
	h:SetPos(0, 0)
	h:SetSize(ScrW(), ScrH())
	h:SetAllowLua(false)
	h:AddFunction("kaven", "ouvrir", function(json)
		local d = lire(json)
		N.Envoyer("kvn.caisses.ouvrir", { caisse = tostring(d.caisse or ""), nombre = tonumber(d.nombre) or 1 })
	end)
	h:AddFunction("kaven", "acheter", function(json)
		local d = lire(json)
		N.Envoyer("kvn.caisses.acheter", { caisse = tostring(d.caisse or ""), nombre = tonumber(d.nombre) or 1 })
	end)
	h:AddFunction("kaven", "payer", function(json)
		local d = lire(json)
		local caisse = C.ParId[tostring(d.caisse or "")]
		if not caisse then return end



		local majeur = d.majeur == true or majeurCvar:GetBool()
		if KAVEN.Boutique and KAVEN.Boutique.Ouvrir then
			KAVEN.Boutique.Ouvrir({}, "caisses:" .. caisse.id .. ":" .. (tonumber(d.nombre) or 1) .. (majeur and ":18" or ""))
		else
			gui.OpenURL("https://kavenrp.fr/caisses?c=" .. caisse.id)
		end
		versPage("toast", util.TableToJSON({ texte = "Le paiement s'ouvre : tes clés arrivent ici une minute après.", ton = "or" }))
	end)
	h:AddFunction("kaven", "jour", function() N.Envoyer("kvn.caisses.jour", {}) end)
	h:AddFunction("kaven", "equiper", function(json)
		local d = lire(json)
		local id = tonumber(d.id)
		if not id then return end

		if id < 0 then N.Envoyer("kvn.caisses.equiperNiveau", { rang = math.floor(-id), retirer = d.retirer and true or false }) return end
		N.Envoyer("kvn.caisses.equiper", { objet = math.floor(id), retirer = d.retirer and true or false })
	end)
	h:AddFunction("kaven", "reglage", function(json)
		local d = lire(json)
		if d.rapide ~= nil then RunConsoleCommand("kaven_caisses_rapide", d.rapide and "1" or "0") end
		if d.son ~= nil then RunConsoleCommand("kaven_caisses_son", d.son and "1" or "0") end
		if d.majeur ~= nil then RunConsoleCommand("kaven_caisses_majeur", d.majeur and "1" or "0") end
	end)
	h:AddFunction("kaven", "fermer", function() C.Fermer() end)

	h:AddFunction("kaven", "vu", function(json)
		local q = tostring(lire(json).q or "")
		if q ~= "" then N.Envoyer("kvn.caisses.vu", { quoi = string.sub(q, 1, 32) }) end
	end)

	h:AddFunction("kaven", "vue3d", function(json) if C.Vue3D then C.Vue3D(h, lire(json)) end end)
	h:AddFunction("kaven", "contrat", function(json)
		local d = lire(json)
		local ids = {}
		for _, id in ipairs(istable(d.ids) and d.ids or {}) do if tonumber(id) then ids[#ids + 1] = math.floor(tonumber(id)) end end
		if #ids > 0 then N.Envoyer("kvn.caisses.contrat", { liste = table.concat(ids, ",") }) end
	end)

	h:AddFunction("kaven", "marcheVoir", function(json)
		local d = lire(json)
		N.Envoyer("kvn.caisses.marche.voir", { page = math.Clamp(math.floor(tonumber(d.page) or 0), 0, 200), tri = math.Clamp(math.floor(tonumber(d.tri) or 1), 1, 3),
			palier = tostring(d.palier or ""), texte = tostring(d.texte or ""), miennes = d.miennes and true or false })
	end)
	h:AddFunction("kaven", "marcheMettre", function(json)
		local d = lire(json)
		if tonumber(d.objet) and tonumber(d.demande) then N.Envoyer("kvn.caisses.marche.mettre", { objet = math.floor(tonumber(d.objet)), demande = math.floor(tonumber(d.demande)) }) end
	end)

	h:AddFunction("kaven", "venteRapide", function(json)
		local d = lire(json)
		if tonumber(d.objet) and tonumber(d.attendu) then N.Envoyer("kvn.caisses.venteRapide", { objet = math.floor(tonumber(d.objet)), attendu = math.floor(tonumber(d.attendu)) }) end
	end)
	h:AddFunction("kaven", "marcheRetirer", function(json)
		local d = lire(json)
		if tonumber(d.annonce) then N.Envoyer("kvn.caisses.marche.retirer", { annonce = math.floor(tonumber(d.annonce)) }) end
	end)
	h:AddFunction("kaven", "marcheAcheter", function(json)
		local d = lire(json)
		if tonumber(d.annonce) and tonumber(d.attendu) then N.Envoyer("kvn.caisses.marche.acheter", { annonce = math.floor(tonumber(d.annonce)), attendu = math.floor(tonumber(d.attendu)) }) end
	end)





	h:AddFunction("kaven", "classement", function(json)
		local d = lire(json)
		N.Envoyer("kvn.caisses.classement", { page = math.Clamp(math.floor(tonumber(d.page) or 0), 0, 1000), texte = string.sub(tostring(d.texte or ""), 1, 32) })
	end)
	h:AddFunction("kaven", "collection", function(json)
		local d = lire(json)
		N.Envoyer("kvn.caisses.collection", { joueur = math.Clamp(math.floor(tonumber(d.joueur) or 0), 0, 2147483647) })
	end)
	h:AddFunction("kaven", "ouvrirVille", function(json)
		local d = lire(json)
		N.Envoyer("kvn.caisses.ville", { caisse = string.sub(tostring(d.caisse or ""), 1, 24), nombre = math.Clamp(math.floor(tonumber(d.nombre) or 1), 1, 5) })
	end)
	h:AddFunction("kaven", "unClicEtat", function() N.Envoyer("kvn.caisses.unclicEtat", {}) end)
	h:AddFunction("kaven", "unClic", function(json)
		local d = lire(json)
		local nombre = math.floor(tonumber(d.nombre) or 0)
		if nombre < 1 or nombre > 100 then return end

		N.Envoyer("kvn.caisses.unclic", { caisse = string.sub(tostring(d.caisse or ""), 1, 24), nombre = nombre, clic = jetonClic(),
			majeur = d.majeur == true or majeurCvar:GetBool() })
	end)
	h:AddFunction("kaven", "oublierCarte", function() N.Envoyer("kvn.caisses.oublier", {}) end)



	h:AddFunction("kaven", "ouvrirKristaux", function()
		local K = KAVEN.Credits
		if K and K.Ouvrir then K.Ouvrir(nil) end
	end)
	h:AddFunction("kaven", "recharger", function(json)
		local d = lire(json)
		local caisse = C.ParId[tostring(d.caisse or "")]
		local nombre = math.floor(tonumber(d.nombre) or 0)
		local K = KAVEN.Credits
		if not (caisse and nombre >= 1 and nombre <= 100 and K and K.Ouvrir) then return end
		K.Ouvrir({ genre = "cles", quoi = caisse.id .. ":" .. nombre, source = "caisses_recharge", majeur = true,
			titre = nombre .. (nombre > 1 and " clés " or " clé ") .. caisse.nom })
	end)


	h:AddFunction("kaven", "creditsEtat", function() N.Envoyer("kvn.credits.demander", { genre = "", quoi = "" }) end)
	h:AddFunction("kaven", "payerCredits", function(json)
		local d = lire(json)
		local nombre = math.floor(tonumber(d.nombre) or 0)
		if nombre < 1 or nombre > 100 then return end

		N.Envoyer("kvn.credits.acheter", { genre = "cles", quoi = string.sub(tostring(d.caisse or ""), 1, 24) .. ":" .. nombre, source = "caisses",
			majeur = d.majeur == true or majeurCvar:GetBool() })
	end)

	h:AddFunction("kaven", "journal", function(texte)
		texte = string.sub(tostring(texte or ""), 1, 400)
		print("[caisses page] " .. texte)
		if journalCvar:GetBool() then file.Append("kvn_caisses_journal.txt", os.date("%H:%M:%S ") .. texte .. "\n") end
	end)
	function h:OnDocumentReady()
		catalogueJson = catalogueJson or util.TableToJSON(C.CataloguePage())
		local images = imagesCvar:GetString()
		local config = util.TableToJSON({
			images = images ~= "" and images or C.Images or "https://kavenrp.fr/caisses/",
			son = sonCvar:GetBool(), rapide = rapideCvar:GetBool(), majeur = majeurCvar:GetBool(), sid = LocalPlayer():SteamID64() or "",
		})
		local ouvrir = util.TableToJSON({ caisse = caisseId or false, vue = vue or false })
		self:QueueJavascript("KavenCaisses.recevoir('init',{catalogue:" .. catalogueJson .. ",config:" .. config .. ",etat:" .. etatJson .. ",ouvrir:" .. ouvrir .. "})")
		if borneJson then self:QueueJavascript("KavenCaisses.recevoir('borne'," .. borneJson .. ")") end

		local K = KAVEN.Credits
		if K and istable(K.Etat) then self:QueueJavascript("KavenCaisses.recevoir('credits'," .. (util.TableToJSON(K.Etat) or "{}") .. ")") end
		if self.prechauffe then

			timer.Simple(2, function()
				if not IsValid(self) or not self.prechauffe then return end
				self.prechauffe = nil
				if ouvert then return end
				self:RunJavascript("if(window.KavenCaisses&&KavenCaisses.dormir)KavenCaisses.dormir();")
				self:SetVisible(false)
				self:SetAlpha(255)
			end)
		end
	end
	h:SetHTML(table.concat(KAVEN.CaissesWeb))
	if prechauffe then
		h.prechauffe = true
		h:SetAlpha(0)
		h:SetMouseInputEnabled(false)
		h:SetKeyboardInputEnabled(false)
	else
		h:MakePopup()
	end
	page = h
	if prechauffe then N.Envoyer("kvn.caisses.demander", {}) end
	return h
end



hook.Add("InitPostEntity", "kaven_caisses_prechauffe", function()
	timer.Simple(30, function()

		(KvnAccueil and KvnAccueil.ApresArrivee or function(_, f) f() end)("caisses", function() if not IsValid(page) and KAVEN.CaissesWeb then C.CreerPage(nil, nil, true) end end)
	end)
end)


function C.Panneau() return IsValid(page) and page or nil end

concommand.Add("kaven_caisses", function(_, _, args) C.Ouvrir(args[1], args[2]) end)






local f9Bas = false
hook.Add("Think", "kaven_caisses_f9", function()
	local bas = input.IsKeyDown(KEY_F9)
	if bas and not f9Bas and not gui.IsGameUIVisible() then
		local focus = vgui.GetKeyboardFocus()
		if not (IsValid(focus) and focus:GetClassName() == "TextEntry") then


			local BJ = KAVEN.BoutiqueJeu
			if BJ and BJ.Ouvert and BJ.Ouvert() then
				BJ.Fermer()
				if not C.Ouvert() then C.Ouvrir() end
			elseif C.Ouvert() then C.Fermer() else C.Ouvrir() end
		end
	end
	f9Bas = bas
end)



hook.Add("OnPauseMenuShow", "kaven_caisses", function()

	local BJ = KAVEN.BoutiqueJeu
	if BJ and BJ.Ouvert and BJ.Ouvert() then return end
	if C.Ouvert() then
		page:QueueJavascript("if(!KavenCaisses.echap()){kaven.fermer('{}');}")
		return false
	end
end)



local banniere, bandeaux = nil, {}




local DUREE_BANNIERE = { M = 8, S = 10 }
local bannieresEnAttente = {}
local function lancerBanniere(b)
	b.t = RealTime()
	banniere = b
	surface.PlaySound("buttons/bell1.wav")
	if b.p == "S" then timer.Simple(0.35, function() surface.PlaySound("buttons/bell1.wav") end) end
end
local function montrerBanniere(b)
	local enCours = banniere and RealTime() - banniere.t < (DUREE_BANNIERE[banniere.p] or 8)
	if not enCours or (b.p == "S" and banniere.p ~= "S") then
		if enCours then table.insert(bannieresEnAttente, 1, banniere) end
		lancerBanniere(b)
	else
		bannieresEnAttente[#bannieresEnAttente + 1] = b
	end
	while #bannieresEnAttente > 2 do table.remove(bannieresEnAttente) end
end





local effets = 0
local function effetMonde(ply, palier)
	local Sec = palier == "S"
	local M = palier == "M" or Sec
	if not IsValid(ply) or effets >= 3 or not (M or palier == "L") then return end
	if ply ~= LocalPlayer() and ply:GetPos():DistToSqr(EyePos()) > 2500 * 2500 then return end
	local em = ParticleEmitter(ply:GetPos(), false)
	if not em then return end
	effets = effets + 1
	local fin, prochain = CurTime() + (Sec and 8 or M and 6 or 3), 0
	local id = "kvn_caisses_effet_" .. ply:EntIndex() .. "_" .. math.floor(CurTime() * 100)
	local r, g, b = 255, Sec and 59 or M and 209 or 138, Sec and 59 or M and 102 or 76
	hook.Add("Think", id, function()
		if not IsValid(ply) or CurTime() > fin then
			hook.Remove("Think", id)
			effets = effets - 1
			em:Finish()
			return
		end
		if CurTime() < prochain then return end
		prochain = CurTime() + 0.04
		local pos = ply:GetPos() + Vector(0, 0, ply:Crouching() and 50 or 74)
		em:SetPos(pos)
		for _ = 1, Sec and 4 or M and 3 or 2 do
			local p = em:Add("sprites/light_glow02_add", pos + VectorRand() * 10)
			if p then
				p:SetVelocity(Vector(math.Rand(-40, 40), math.Rand(-40, 40), math.Rand(70, 160)))
				p:SetDieTime(math.Rand(0.8, 1.6))
				p:SetStartAlpha(255)
				p:SetEndAlpha(0)
				p:SetStartSize(math.Rand(5, 10))
				p:SetEndSize(0)
				p:SetColor(r, g, b)
				p:SetGravity(Vector(0, 0, -60))
				p:SetAirResistance(30)
			end
		end
		if M then
			local d = DynamicLight(ply:EntIndex() + 7000)
			if d then
				d.pos = pos
				d.r, d.g, d.b = r, g, b
				d.brightness = Sec and 4 or 3
				d.Decay = 600
				d.Size = Sec and 320 or 220
				d.DieTime = CurTime() + 0.3
			end
		end
	end)
end

N.RecevoirBrut("kvn.caisses.page", function()
	local genre = net.ReadString()
	local n = net.ReadUInt(32)
	local json = util.Decompress(net.ReadData(n) or "") or "{}"
	if genre == "etat" then
		etatJson = json
		local d = lire(json)


		if tonumber(d.maintenant) then C.EcartServeur = math.floor(tonumber(d.maintenant) - os.time()) end
		local refs, equipes = {}, {}
		for _, o in ipairs(istable(d.objets) and d.objets or {}) do
			local m = refs[o.ref]
			if not m or (o.equipe and not m.equipe) or (o.equipe == m.equipe and o.st and not m.st) then refs[o.ref] = o end
			if o.equipe then equipes[o.ref] = true end
		end
		C.Moi = { refs = refs, equipes = equipes }
		hook.Run("KavenCaissesMoi")

		C.EtatJoueur, C.EtatRecu = d, RealTime()
		hook.Run("KavenCaissesEtat", d)
	elseif genre == "fil" then
		local d = lire(json)
		local moi = IsValid(LocalPlayer()) and d.sid == LocalPlayer():SteamID64()
		if isstring(d.sid) and d.sid ~= "" then effetMonde(player.GetBySteamID64(d.sid), d.p) end
		if not moi and C.Skins[d.ref or ""] then
			local s = C.Skins[d.ref]
			if d.p == "M" or d.p == "S" then
				montrerBanniere({ qui = d.qui, ref = d.ref, st = d.st, num = d.num, caisse = d.caisse, p = d.p })

			elseif d.p == "L" then
				table.insert(bandeaux, 1, { qui = d.qui, ref = d.ref, t = RealTime() })
				bandeaux[4] = nil

				if C.ChatGrosLot then C.ChatGrosLot(d) end
			end
			if s then hook.Run("KavenCaissesFil", d) end
		end
	elseif genre == "borne" then


		local d = lire(json)
		borneJson = d.active and json or nil
		if d.active and not C.Ouvert() then C.Ouvrir() end
	elseif genre == "unclicResultat" then


		local d = lire(json)
		if d.etat == "valider" and isstring(d.url) and #d.url < 2000 and string.match(d.url, "^https://[%w%-%.]+[/%?#]?[^%s\"'<>]*$") then
			gui.OpenURL(d.url)
		end
	end


	if genre == "equipe" and not C.Ouvert() and RealTime() < (C.SuiviJusqua or 0) then return end
	if IsValid(page) then versPage(genre, json) end
end)





hook.Add("KavenCreditsEtat", "kaven_caisses_credits", function(e)
	if IsValid(page) and istable(e) then versPage("credits", util.TableToJSON(e)) end
end)
hook.Add("KavenCreditsResultat", "kaven_caisses_credits", function(r)
	if not (istable(r) and (r.source == "caisses" or (r.source == "caisses_recharge" and r.etat == "paye"))) then return end
	if IsValid(page) then versPage("creditsResultat", util.TableToJSON(r)) end
	if C.Ouvert() then return end

	if r.etat == "paye" then
		notification.AddLegacy("Payé en Kristaux : tes clés arrivent. F9 pour ouvrir.", NOTIFY_GENERIC, 6)
		surface.PlaySound("garrysmod/save_load4.wav")
	else
		notification.AddLegacy(isstring(r.raison) and r.raison or "L'achat des clés n'est pas passé : rien n'a été pris.", NOTIFY_ERROR, 6)
	end
end)
















C.Compteur = "arc9_stat_stattrak"
local function categories(t)
	local c = t and t.Category
	return isstring(c) and { c } or (istable(c) and c or {})
end


local function notes(arme)
	local n = arme.KvnCaissesPoses
	if not n then
		n = {}
		arme.KvnCaissesPoses = n
	end
	return n
end
local function poser()
	local ply = LocalPlayer()
	if not (IsValid(ply) and ARC9 and ARC9.Attachments) then return end
	local base = weapons.GetStored("arc9_base")
	local attacher = base and (base.KavenAttach or base.Attach)
	if not attacher then return end

	local voulus, compteurs = {}, {}
	for id in pairs(C.Moi.equipes or {}) do
		local att = C.Accessoire(id)
		local o = C.Moi.refs and C.Moi.refs[id]
		for _, cat in ipairs(categories(ARC9.Attachments[att])) do voulus[cat] = att end
		if o and o.st then compteurs[att] = true end
	end
	if not next(voulus) then return end
	for _, arme in ipairs(ply:GetWeapons()) do
		if arme.ARC9 and istable(arme.Attachments) then
			local poses = notes(arme)
			for addr, slot in pairs(arme.Attachments) do
				if istable(slot) then
					for _, cat in ipairs(categories(slot)) do
						local att = voulus[cat]

						if att and not poses[att] then
							poses[att] = true
							if slot.Installed ~= att then pcall(attacher, arme, addr, att, true) end
						end

						if att and compteurs[att] and not poses[att .. ":st"] and ARC9.Attachments[C.Compteur] then
							for addr2, slot2 in pairs(arme.Attachments) do
								if istable(slot2) and table.HasValue(categories(slot2), "killcounter") and slot2.Installed ~= C.Compteur then
									poses[att .. ":st"] = true
									pcall(attacher, arme, addr2, C.Compteur, true)
									break
								end
							end
						end
					end
				end
			end
		end
	end
end
timer.Create("kaven_caisses_poser", 1, 0, poser)


local equipesAvant = {}
hook.Add("KavenCaissesMoi", "kaven_caisses_poser", function()
	local nouveaux = {}
	for id in pairs(C.Moi.equipes or {}) do
		if not equipesAvant[id] then nouveaux[#nouveaux + 1] = C.Accessoire(id) end
	end
	equipesAvant = table.Copy(C.Moi.equipes or {})
	if #nouveaux == 0 then return end
	local ply = LocalPlayer()
	if IsValid(ply) then
		for _, arme in ipairs(ply:GetWeapons()) do
			local n = arme.KvnCaissesPoses
			if n then
				for _, att in ipairs(nouveaux) do
					n[att] = nil
					n[att .. ":st"] = nil
				end
			end
		end
	end
	timer.Simple(0.2, poser)
end)







C.SuiviJusqua = 0
local function envoyerEquipe(o, retirer)
	C.SuiviJusqua = RealTime() + 5
	if o.id < 0 then
		N.Envoyer("kvn.caisses.equiperNiveau", { rang = math.floor(-o.id), retirer = retirer })
	else
		N.Envoyer("kvn.caisses.equiper", { objet = math.floor(o.id), retirer = retirer })
	end
end


local function suivreChoix(arme, avant)
	local apres = C.SkinPose(arme)
	if apres == avant or not (C.Moi and C.Moi.refs and ARC9 and ARC9.Attachments) then return end
	local SS = KAVEN.SkinsService
	if apres and SS and isfunction(SS.Unite) and SS.Unite(apres) then return end
	local id = apres and C.IdDe(apres)
	local o = id and C.Moi.refs[id]
	if o then
		if not (C.Moi.equipes and C.Moi.equipes[id]) then envoyerEquipe(o, false) end
		return
	end

	local cases = {}
	for _, slot in pairs(arme.Attachments or {}) do
		if istable(slot) then
			for _, cat in ipairs(categories(slot)) do cases[cat] = true end
		end
	end
	for eid in pairs(C.Moi.equipes or {}) do
		local eo = C.Moi.refs[eid]
		if eo then
			for _, cat in ipairs(categories(ARC9.Attachments[C.Accessoire(eid)])) do
				if cases[cat] then
					envoyerEquipe(eo, true)
					break
				end
			end
		end
	end
end



local ouvertes = {}
timer.Create("kaven_caisses_suivi", 0.25, 0, function()
	local ply = LocalPlayer()
	if not IsValid(ply) then return end
	local enMain = ply:GetActiveWeapon()
	local ouvert = IsValid(enMain) and enMain.ARC9 and isfunction(enMain.GetCustomize) and enMain:GetCustomize() or false
	if ouvert and ouvertes[enMain] == nil then ouvertes[enMain] = C.SkinPose(enMain) or false end
	for arme, avant in pairs(ouvertes) do
		if not IsValid(arme) then
			ouvertes[arme] = nil
		elseif not (ouvert and arme == enMain) then
			ouvertes[arme] = nil
			if arme:GetOwner() == ply then suivreChoix(arme, avant or nil) end
		end
	end
end)



surface.CreateFont("KvnCaisse.Ban1", { font = "Kaven Titre", size = math.floor(27 * 1.145 * ScrH() / 1080), weight = 400, antialias = true, extended = true })
surface.CreateFont("KvnCaisse.Ban2", { font = "Kaven Texte Gras", size = math.floor(13 * 1.251 * ScrH() / 1080), weight = 400, antialias = true, extended = true })
surface.CreateFont("KvnCaisse.Ban3", { font = "Kaven Texte Fort", size = math.floor(14 * 1.251 * ScrH() / 1080), weight = 400, antialias = true, extended = true })
local icones, ratios = {}, {}





local function iconeWeb(id)
	icones[id] = false
	local chemin = "kaven_caisses/png/" .. id .. ".png"
	local function charger()
		local mat = Material("../data/" .. chemin, "smooth mips")
		if mat and not mat:IsError() then
			icones[id] = mat
			ratios[id] = mat:Height() > 0 and mat:Width() / mat:Height() or nil
		end
	end
	if file.Exists(chemin, "DATA") then charger() return end
	local base = imagesCvar:GetString() ~= "" and imagesCvar:GetString() or C.Images or "https://kavenrp.fr/caisses/"
	http.Fetch(base .. "png/" .. id .. ".png", function(corps, _, _, code)
		if code ~= 200 or #corps < 500 or string.sub(corps, 2, 4) ~= "PNG" then return end
		file.CreateDir("kaven_caisses/png")
		file.Write(chemin, corps)
		charger()
	end)
end
local function icone(id)
	if icones[id] == nil then

		if C.Portable(id) then iconeWeb(id)
		else
			local m = Material("csgoskins/icons/" .. id .. ".png", "smooth mips")
			icones[id] = (m and not m:IsError()) and m or false
		end
	end
	return icones[id] or nil
end

local function dessinerIcone(id, m, x, y, w, h, alpha)
	local r = ratios[id]
	if r then
		local w2, h2 = w, h
		if w / h > r then w2 = math.floor(h * r) else h2 = math.floor(w / r) end
		x, y, w, h = x + math.floor((w - w2) / 2), y + math.floor((h - h2) / 2), w2, h2
	end
	surface.SetMaterial(m)
	surface.SetDrawColor(255, 255, 255, alpha)
	surface.DrawTexturedRect(x, y, w, h)
end
local OR, CRAIE, ORANGE, ENCRE, LAGON = Color(255, 209, 102), Color(244, 247, 243), Color(255, 138, 76), Color(12, 34, 42), Color(127, 232, 220)

surface.CreateFont("KvnCaisse.Ban1S", { font = "Kaven Titre", size = math.floor(31 * 1.145 * ScrH() / 1080), weight = 400, antialias = true, extended = true })
local ROUGE = (C.Palier.S and C.Palier.S.couleur) or Color(255, 59, 59)

local BANNIERES = {
	M = { w = 780, k = 1, bord = 3, couleur = OR, titre = Color(255, 226, 154), mot = "MYTHIQUE", police = "KvnCaisse.Ban1" },
	S = { w = 900, k = 1.13, bord = 4, couleur = ROUGE, titre = Color(255, 172, 160), mot = "SECRET", police = "KvnCaisse.Ban1S" },
}







surface.CreateFont("KvnCaisse.Pastille", { font = "Kaven Titre", size = math.floor(13 * 1.145 * ScrH() / 1080), weight = 400, antialias = true, extended = true })
local PASTILLE_TEXTE = "F9 · Ta clé du jour t'attend"
local JAUNE, NUIT, ENCRE_PASTILLE = Color(255, 209, 102), Color(5, 21, 27), Color(15, 42, 51)
local pastilleW, pastilleE
local function pastilleCle(e)
	local j = istable(C.EtatJoueur) and C.EtatJoueur.jour
	if ouvert or not (istable(j) and j.etat == "dispo") then return end

	if hook.Run("HUDShouldDraw", "KavenCleDuJour") == false then return end
	if pastilleE ~= e then
		surface.SetFont("KvnCaisse.Pastille")
		pastilleW, pastilleE = surface.GetTextSize(PASTILLE_TEXTE), e
	end
	local h, bord = math.floor(30 * e), math.max(2, math.floor(3 * e))
	local w = pastilleW + math.floor(24 * e) + bord * 2
	local x, y = ScrW() - w - math.floor(40 * e), math.floor(124 * e)
	draw.RoundedBox(math.floor(10 * e), x, y + bord, w, h, NUIT)
	draw.RoundedBox(math.floor(10 * e), x, y, w, h, NUIT)
	draw.RoundedBox(math.floor(8 * e), x + bord, y + bord, w - bord * 2, h - bord * 2, JAUNE)
	draw.SimpleText(PASTILLE_TEXTE, "KvnCaisse.Pastille", x + w / 2, y + h / 2, ENCRE_PASTILLE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end







local function zoneAnnonce(nom, x, y, w, h)
	local Z = KAVEN and KAVEN.Zones
	if not (Z and Z.Sous and Z.Poser) then return y end
	local rang = (Z.RANG and Z.RANG.caisses) or 19
	y = Z.Sous(nom, x, y, w, h, rang, 10)
	Z.Poser(nom, x, y, w, h, rang)
	return y
end
local NOMS_LEGENDAIRES = {}

hook.Add("HUDPaint", "kaven_caisses_annonces", function()
	local e = ScrH() / 1080

	if not (C.PastilleCle and C.PastilleCle(e)) then pastilleCle(e) end
	if banniere and RealTime() - banniere.t > (DUREE_BANNIERE[banniere.p] or 8) then
		banniere = nil
		local suivante = table.remove(bannieresEnAttente, 1)
		if suivante then lancerBanniere(suivante) end
	end
	if banniere then

		local st = BANNIERES[banniere.p] or BANNIERES.M
		local D, k = DUREE_BANNIERE[banniere.p] or 8, st.k
		local age = RealTime() - banniere.t
		local entree = math.min(1, age / 0.35) * math.min(1, (D - age) / 0.4)
		local w, h = math.floor(st.w * e), math.floor(124 * k * e)
		local x = math.floor((ScrW() - w) / 2)
		local bord = st.bord

		local y = zoneAnnonce("kvn_caisses_mythique", x, math.floor(36 * e), w, h) - math.floor((1 - entree) * 170 * k * e)
		draw.RoundedBox(math.floor(22 * e), x - bord, y - bord, w + bord * 2, h + bord * 2, ColorAlpha(st.couleur, 255 * entree))
		draw.RoundedBox(math.floor(20 * e), x, y, w, h, ColorAlpha(ENCRE, 255 * entree))
		local m = icone(banniere.ref)
		if m then dessinerIcone(banniere.ref, m, x + math.floor(14 * e), y + math.floor((h - 112 * k * e) / 2), math.floor(220 * k * e), math.floor(112 * k * e), 255 * entree) end
		local tx = x + math.floor((250 * k) * e)


		local gant = C.Portable(banniere.ref)


		local quoi = C.EstCosm(banniere.ref) and "  ·  COSMÉTIQUE, VU DE TOUTE LA VILLE" or gant and ("  ·  -" .. C.ReculGantDe(banniere.ref) .. " % DE RECUL") or ("  ·  +" .. C.BonusSkin(banniere.ref) .. " % DE DÉGÂTS")
		draw.SimpleText(st.mot .. quoi .. ((banniere.num or 0) > 0 and ("  ·  Nº " .. banniere.num .. " sur " .. (C.Series[banniere.ref] or "?")) or ""), "KvnCaisse.Ban2", tx, y + math.floor(22 * k * e), ColorAlpha(st.couleur, 255 * entree))
		draw.SimpleText(banniere.qui .. " vient d'ouvrir", "KvnCaisse.Ban3", tx, y + math.floor(44 * k * e), ColorAlpha(CRAIE, 230 * entree))
		draw.SimpleText((banniere.st and banniere.p == "S" and not gant and "StatTrak " or "") .. C.NomComplet(banniere.ref), st.police, tx, y + math.floor(60 * k * e), ColorAlpha(st.titre, 255 * entree))
		local caisse = C.ParId[banniere.caisse or ""]

		local droite = (caisse and ("Caisse " .. caisse.nom .. "  ·  ") or "") .. "F9 pour tenter ta chance"
		if caisse and C.MomentDe(caisse) == "apres" then droite = "Exclusivité " .. (caisse.evenement.exclusivite or caisse.nom) end
		draw.SimpleText(droite, "KvnCaisse.Ban2", x + w - math.floor(22 * e), y + math.floor(22 * k * e), ColorAlpha(LAGON, 255 * entree), TEXT_ALIGN_RIGHT)

		surface.SetDrawColor(st.couleur.r, st.couleur.g, st.couleur.b, 220 * entree)
		surface.DrawRect(x + math.floor(20 * e), y + h - math.floor(6 * e), math.floor((w - 40 * e) * math.max(0, 1 - age / D)), math.max(2, math.floor(3 * e)))
	end
	local yb = math.floor(220 * e)
	for i = #bandeaux, 1, -1 do
		local b = bandeaux[i]
		local age = RealTime() - b.t
		if age > 6 then table.remove(bandeaux, i) end
	end
	for i, b in ipairs(bandeaux) do
		local age = RealTime() - b.t
		local a = math.min(1, age / 0.3) * math.min(1, (6 - age) / 0.5)
		local w, h = math.floor(380 * e), math.floor(64 * e)
		local xf = ScrW() - w - math.floor(36 * e)

		NOMS_LEGENDAIRES[i] = NOMS_LEGENDAIRES[i] or ("kvn_caisses_legendaire_" .. i)
		local y = zoneAnnonce(NOMS_LEGENDAIRES[i], xf, yb, w, h)
		yb = y + h + math.floor(10 * e)
		local x = xf + math.floor((1 - a) * 60 * e)
		draw.RoundedBox(math.floor(16 * e), x - 2, y - 2, w + 4, h + 4, ColorAlpha(ORANGE, 220 * a))
		draw.RoundedBox(math.floor(15 * e), x, y, w, h, ColorAlpha(ENCRE, 255 * a))
		local m = icone(b.ref)
		if m then dessinerIcone(b.ref, m, x + math.floor(8 * e), y + math.floor(8 * e), math.floor(96 * e), math.floor(48 * e), 255 * a) end
		local s = C.Skins[b.ref]
		draw.SimpleText(b.qui .. " · " .. ((s and s.nom) or b.ref), "KvnCaisse.Ban3", x + math.floor(116 * e), y + math.floor(14 * e), ColorAlpha(CRAIE, 255 * a))



		draw.SimpleText(s and s.cosm and "LÉGENDAIRE · COSMÉTIQUE" or s and s.gant and ("LÉGENDAIRE · " .. string.upper(s.famille or "Gants") .. " · -" .. C.ReculGantDe(b.ref) .. " % RECUL") or ("LÉGENDAIRE · " .. string.upper((s and s.arme) or "") .. " · +" .. C.BonusSkin(b.ref) .. " % DÉGÂTS"), "KvnCaisse.Ban2", x + math.floor(116 * e), y + math.floor(36 * e), ColorAlpha(ORANGE, 255 * a))
	end
end)


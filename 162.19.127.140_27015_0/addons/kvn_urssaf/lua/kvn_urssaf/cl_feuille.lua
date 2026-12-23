-- oink.industries
-- lua source: addons/kvn_urssaf/lua/kvn_urssaf/cl_feuille.lua










KvnUrssaf = KvnUrssaf or {}
local F = {}
KvnUrssaf.Feuille = F

local ARME = "kvn_urssaf_bloc"
local LARGEUR, HAUTEUR = 600, 848
local DUREE_LEVER = 0.32

local E = {
	html = nil, pret = false, file = {},
	enMain = false, arme = nil,
	t = 0, anim = nil, veut = false,
	force = false,
	panneau = false, clicker = false,
	majTexture = 0,
	controle = nil, verdictA = nil, releveEnCours = false,
	derniereFois = 0,
}

local chaqueImage

local function B() return KvnUrssaf.Bloc end
local function etatBloc()
	local b = B()
	if not b then return nil end
	b.Etat = b.Etat or { leve = 0, outil = "aucun" }
	return b.Etat
end



local function hauteurPage() return math.max(480, math.floor(ScrH() * 0.8)) end



local function salir() E.saleJusqua = RealTime() + 1.5 end

local function js(code)
	salir()
	if E.pret and IsValid(E.html) then E.html:RunJavascript(code) else E.file[#E.file + 1] = code end
end


local function versPage(op, t)
	local json = util.TableToJSON(t or {}) or "{}"
	json = string.gsub(json, "\226\128\168", "\\u2028")
	json = string.gsub(json, "\226\128\169", "\\u2029")
	js("kvn.recevoir('" .. op .. "'," .. json .. ")")
end

local function avecReste(t, champ, sortie)
	local c = table.Copy(t or {})
	if isnumber(c[champ]) then c[sortie or "reste"] = math.max(0, c[champ] - CurTime()) end
	return c
end

local function carriere(t)
	local c = table.Copy(t or {})
	local p = LocalPlayer()
	c.nom = IsValid(p) and p:Nick() or ""
	local sid = IsValid(p) and p:SteamID64() or ""
	c.matricule = sid ~= "" and string.sub(sid, -4) or nil
	if (c.nomProchain or "") == "" then c.nomProchain = nil end
	return c
end

local function pousserTout()
	local Et = KvnUrssaf.Etat or {}
	if Et.carriere then versPage("carriere", carriere(Et.carriere)) end
	if Et.dossiers then versPage("dossiers", Et.dossiers) end
	if Et.suivi then versPage("suivi", Et.suivi) end
	if Et.controle and Et.controle.role == "controleur" then
		versPage("controle", avecReste(Et.controle, "fin"))
		if Et.releve and Et.releve.lignes then versPage("releve", avecReste(Et.releve, "fin")) end
	end
end

local ACTIONS = {
	pret = function() end,
	suivre = function(d) KvnUrssaf.Envoyer(KvnUrssaf.OP.SUIVRE, { dossier = tostring(d.dossier or "") }) end,
	surligner = function(d) KvnUrssaf.Envoyer(KvnUrssaf.OP.SURLIGNER, { ligne = d.ligne, actif = d.actif == true }) end,
	tamponner = function() KvnUrssaf.Envoyer(KvnUrssaf.OP.TAMPONNER, {}) end,
	enveloppe = function(d) KvnUrssaf.Envoyer(KvnUrssaf.OP.ENVELOPPE_DECISION, { accepter = d.accepter == true }) end,
}


if IsValid(KvnUrssaf.FeuilleHTML) then KvnUrssaf.FeuilleHTML:Remove() end

local function page()
	if IsValid(E.html) then return E.html end
	if not KvnUrssaf.PageHTML then return nil end
	E.pret, E.file = false, {}
	local h = vgui.Create("DHTML")
	h:SetPaintedManually(true)
	h:SetMouseInputEnabled(false)
	h:SetKeyboardInputEnabled(false)
	local haut = hauteurPage()
	h:SetSize(math.floor(haut * LARGEUR / HAUTEUR + 0.5), haut)
	h:SetPos(0, 0)
	h:SetAllowLua(false)
	h:AddFunction("gmod", "action", function(nom, json)
		salir()
		local f = ACTIONS[tostring(nom)]
		if not f then return end
		local d = isstring(json) and util.JSONToTable(json) or {}
		local ok, err = pcall(f, d or {})
		if not ok then ErrorNoHalt("[Kaven URSSAF] feuille, action " .. tostring(nom) .. " : " .. tostring(err) .. "\n") end
	end)
	h:AddFunction("gmod", "son", function(nom) if KvnUrssaf.Sons then KvnUrssaf.Sons.Jouer(tostring(nom)) end end)
	h.OnDocumentReady = function(self)
		E.pret = true
		salir()
		self:RunJavascript("document.documentElement.style.zoom=" .. (self:GetTall() / HAUTEUR) .. ";kvn.mode('feuille');")
		local attente = E.file
		E.file = {}
		pousserTout()
		for _, code in ipairs(attente) do self:RunJavascript(code) end
	end
	h:SetHTML(KvnUrssaf.PageHTML())
	E.html = h
	KvnUrssaf.FeuilleHTML = h
	return h
end

local function liberer()
	if IsValid(E.html) then E.html:Remove() end
	E.html, E.pret, E.file = nil, false, {}
	local et = etatBloc()
	if et then et.feuille = nil end
end



local function lisse(x) return x * x * (3 - 2 * x) end

local function viser(v)
	v = v and true or false
	if E.veut == v and E.anim == nil and ((v and E.t >= 1) or (not v and E.t <= 0)) then return end
	E.veut = v
	E.anim = { de = E.t, vers = v and 1 or 0, debut = RealTime() }
	if KvnUrssaf.Sons then KvnUrssaf.Sons.Jouer("papier", v and 0.8 or 0.5) end
end

function F.Lever(v)
	if E.force and not v then return end
	viser(v)
end

function F.Basculer() F.Lever(not E.veut) end

local function forcer(v)
	E.force = v
	if v then viser(true) end
end

local function clicker(v)
	if E.clicker == v then return end
	E.clicker = v
	gui.EnableScreenClicker(v)
end



function F.Deploiement(arme)
	if E.enMain then return end
	E.enMain, E.arme = true, arme
	hook.Add("Think", "KvnUrssaf_Feuille", chaqueImage)
	E.t, E.veut, E.anim = 0, false, nil
	page()
	local et = etatBloc()
	if et then et.leve, et.outil, et.voile, et.panneau = 0, "aucun", 0, false end

	local c = KvnUrssaf.Etat and KvnUrssaf.Etat.controle
	if c and c.role == "controleur" and (c.phase == "releve" or c.phase == "enveloppe") then forcer(true) end
end

function F.Rangement(arme)
	if not E.enMain then return end
	E.enMain, E.arme = false, nil
	hook.Remove("Think", "KvnUrssaf_Feuille")
	E.veut, E.anim, E.t = false, nil, 0
	if IsValid(E.html) then
		E.html:SetPaintedManually(true)
		E.html:SetMouseInputEnabled(false)
	end
	E.panneau = false
	clicker(false)
	E.derniereFois = RealTime()
end

local function armeActive()
	local p = LocalPlayer()
	local a = IsValid(p) and p:GetActiveWeapon()
	if IsValid(a) and a:GetClass() == ARME then return a end
end



local OPS
local function branche()
	local OP = KvnUrssaf.OP
	if not OP then return false end
	OPS = {
		[OP.CARRIERE] = function(t) versPage("carriere", carriere(t)) end,
		[OP.DOSSIERS] = function(t) versPage("dossiers", t) end,
		[OP.SUIVI] = function(t) versPage("suivi", t) end,
		[OP.CONTROLE] = function(t)
			if t.role ~= "controleur" then return end
			E.controle = t
			versPage("controle", avecReste(t, "fin"))
			if t.phase == "releve" or t.phase == "enveloppe" then forcer(true) end
		end,
		[OP.RELEVE] = function(t)
			if not t.lignes then return end
			E.releveEnCours = true
			forcer(true)

			if KvnUrssaf.Bloc and KvnUrssaf.Bloc.PostVue then js("document.body.classList.add('sans-curseur')") end
			local et = etatBloc()
			if et then et.outil = "surligneur" end
			versPage("releve", avecReste(t, "fin"))
		end,
		[OP.ENVELOPPE] = function(t)
			forcer(true)
			versPage("enveloppe", avecReste(t, "fin"))
		end,
		[OP.VERDICT] = function(t)
			local c = KvnUrssaf.Etat and KvnUrssaf.Etat.controle
			if E.controle == nil and not (c and c.role == "controleur") then return end
			E.releveEnCours = false
			E.verdictA = RealTime()
			js("document.body.classList.remove('sans-curseur')")
			local et = etatBloc()
			if et then et.outil, et.tampon = "tampon", RealTime() end
			versPage("verdict", avecReste(t, "finContestation", "resteContestation"))
			if t.gradeMonte and KvnUrssaf.Annonces then KvnUrssaf.Annonces.Promotion(t.gradeMonte, t) end
		end,
		[OP.CONTESTATION] = function(t) if E.verdictA then versPage("contestation", t) end end,
		[OP.FIN] = function(t)
			if E.controle then versPage("fin", t) end
			js("document.body.classList.remove('sans-curseur')")
			E.controle, E.releveEnCours = nil, false
			if not E.verdictA then
				E.force = false
				local et = etatBloc()
				if et then et.outil = "aucun" end
				viser(false)
			end
		end,
	}
	return true
end

hook.Add("KvnUrssaf_Recu", "KvnUrssaf_Feuille", function(op, t)
	if not OPS and not branche() then return end
	local f = OPS[op]
	if not f then return end

	local ok, err = pcall(f, t)
	if not ok then ErrorNoHalt("[Kaven URSSAF] feuille, message " .. tostring(op) .. " : " .. tostring(err) .. "\n") end
end)




chaqueImage = function()
	if not E.enMain then return end

	if E.verdictA and RealTime() - E.verdictA > 3.5 then
		E.verdictA = nil
		E.force = false
		local et = etatBloc()
		if et then et.outil = "aucun" end
		viser(false)
	end
	local an = E.anim
	if an then
		local k = math.Clamp((RealTime() - an.debut) / DUREE_LEVER, 0, 1)
		E.t = Lerp(lisse(k), an.de, an.vers)
		if k >= 1 then E.anim = nil E.t = an.vers end
	end
	local et = etatBloc()
	if et then
		et.leve = E.t
		local c = KvnUrssaf.Etat and KvnUrssaf.Etat.carriere
		et.grade = c and c.grade or 1
		if et.outil ~= "tampon" then et.outil = E.releveEnCours and "surligneur" or "aucun" end
		local h = E.html
		if IsValid(h) and E.pret then
			local m = h:GetHTMLMaterial()
			if m then
				local tex = m:GetTexture("$basetexture")
				local tw, th = tex and tex:Width() or h:GetWide(), tex and tex:Height() or h:GetTall()
				et.feuille, et.u1, et.v1 = m, h:GetWide() / math.max(1, tw), h:GetTall() / math.max(1, th)
			end
		end
	end
end
F.ChaqueImage = chaqueImage



timer.Create("KvnUrssaf_FeuilleVeille", 0.5, 0, function()
	local a = armeActive()
	if (a ~= nil) ~= E.enMain then
		if a then F.Deploiement(a) else F.Rangement(E.arme) end
	end
	if not E.enMain and IsValid(E.html) and RealTime() - E.derniereFois > 90 and not E.controle then liberer() end
end)


local function rectFeuille()
	local b = B()
	local r = b and b.Rect
	if r and r[3] and r[3] > 40 and r[4] and r[4] > 40 then return r[1], r[2], r[3], r[4] end
	local h = hauteurPage()
	local l = h * LARGEUR / HAUTEUR
	return ScrW() / 2 - l / 2, ScrH() / 2 - h / 2, l, h
end

local function ajusterPanneau(x, y, w, h)
	local p = E.html
	w, h = math.floor(w + 0.5), math.floor(h + 0.5)
	if math.abs(p:GetWide() - w) > 1 or math.abs(p:GetTall() - h) > 1 then
		p:SetSize(w, h)
		if E.pret then p:RunJavascript("document.documentElement.style.zoom=" .. (h / HAUTEUR)) end
	end
	p:SetPos(math.floor(x + 0.5), math.floor(y + 0.5))
end


hook.Add("PostDrawHUD", "KvnUrssaf_Feuille", function()
	if not E.enMain then return end
	local p = E.html
	if not IsValid(p) then return end
	local leveFini = E.t >= 0.999 and E.veut
	if leveFini and E.pret then
		local x, y, w, h = rectFeuille()
		ajusterPanneau(x, y, w, h)
		if not E.panneau then
			E.panneau = true
			p:SetPaintedManually(false)
			p:SetMouseInputEnabled(true)
			p:MoveToFront()
			local et = etatBloc()
			if et then et.panneau = true end
		end
		clicker(true)
	else
		if E.panneau then
			E.panneau = false
			p:SetPaintedManually(true)
			p:SetMouseInputEnabled(false)
			local et = etatBloc()
			if et then et.panneau = false end
		end
		clicker(false)
		local pas = (RealTime() < (E.saleJusqua or 0)) and (1 / 15) or 1
		if not F.TexturePause and RealTime() - E.majTexture > pas then
			E.majTexture = RealTime()
			p:UpdateHTMLTexture()
		end
	end
end)



local voileImage = -1
hook.Add("PreDrawViewModel", "KvnUrssaf_Voile", function()
	if not E.enMain or E.t <= 0 then return end
	local n = FrameNumber()
	if n == voileImage then return end
	voileImage = n
	cam.Start2D()
	surface.SetDrawColor(4, 12, 16, (E.releveEnCours and 110 or 70) * E.t)
	surface.DrawRect(0, 0, ScrW(), ScrH())
	cam.End2D()
end)
do local et = etatBloc() if et then et.voile = 0 end end


hook.Add("HUDShouldDraw", "KvnUrssaf_Feuille", function(nom)
	if nom == "CHudCrosshair" and E.enMain and E.t > 0.05 then return false end
end)




hook.Add("PlayerBindPress", "KvnUrssaf_Feuille", function(ply, bind, presse)
	if not presse or not E.enMain then return end
	if string.find(bind, "+reload", 1, true) then
		F.Basculer()
		return true
	end
end)


hook.Add("OnPauseMenuShow", "KvnUrssaf_Feuille", function()
	if E.enMain and E.veut and not E.force then
		F.Lever(false)
		return false
	end
end)




local POLICE_NOM = "KvnUrssaf.Moyen15"
hook.Add("HUDPaint", "KvnUrssaf_Viseur", function()
	if not E.enMain or E.t > 0.05 then return end
	local p = LocalPlayer()
	local cible = p:GetEyeTrace().Entity
	if not (IsValid(cible) and cible:IsPlayer() and cible:Alive()) then return end

	local portee = (KvnUrssaf.Config and KvnUrssaf.Config.DistanceControle) or 150
	local d2 = cible:GetPos():DistToSqr(p:GetPos())
	if d2 > (portee * 2.5) ^ 2 then return end
	local H = KvnUrssaf.Hud
	if not H then return end
	local aPortee = d2 <= portee * portee
	local texte = aPortee and ("Contrôler " .. cible:Nick()) or "Approche-toi pour contrôler"
	local l = H.Largeur(texte, POLICE_NOM) + H.S(24)
	local x, y = ScrW() / 2 - l / 2, ScrH() / 2 + H.S(28)
	H.Boite(x, y, l, H.S(32), H.S(16), H.A(H.Encre, aPortee and 220 or 150))
	H.Texte(texte, POLICE_NOM, ScrW() / 2, y + H.S(6), aPortee and H.Craie or H.A(H.Craie, 160), 1)
end)

function F.Page() return E.html end
function F.Etat() return E end


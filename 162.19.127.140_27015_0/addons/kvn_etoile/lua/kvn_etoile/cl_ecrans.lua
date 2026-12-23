-- oink.industries
-- lua source: addons/kvn_etoile/lua/kvn_etoile/cl_ecrans.lua












local E = KvnEtoile
local C = E.Config
local T = E.T
local L = E.Lieux
local D = E.D



local RT = GetRenderTarget("kvn_etoile_cctv", 512, 288)
local MAT = CreateMaterial("kvn_etoile_cctv_mat", "UnlitGeneric", { ["$basetexture"] = RT:GetName(), ["$model"] = "1" })
local camActuelle, prochainRendu, besoinDirect = 1, 0, false
local camRendue = nil
local enRendu = false

local function cameras()
	return ents.FindByClass("kvn_etoile_camera")
end

local function cameraCourante()
	local liste = cameras()
	if #liste == 0 then return nil end
	camActuelle = (math.floor(CurTime() / 4) % #liste) + 1
	return liste[camActuelle]
end

hook.Add("PreRender", "KvnEtoile_Direct", function()
	if not besoinDirect or enRendu or CurTime() < prochainRendu then return end
	besoinDirect = false
	local cam = cameraCourante()
	if not IsValid(cam) or cam:GetCassee() then return end
	prochainRendu = CurTime() + 0.1
	enRendu = true
	render.PushRenderTarget(RT)
	render.Clear(0, 0, 0, 255, true, true)
	camRendue = cam
	render.RenderView({ origin = cam:GetPos() + cam:GetForward() * 16, angles = cam:GetAngles(), x = 0, y = 0,
		w = 512, h = 288, fov = 80, drawviewmodel = false, drawhud = false, dopostprocess = false, drawmonitors = false })
	render.PopRenderTarget()
	enRendu = false
end)



local function neige(w, h)
	for _ = 1, 140 do
		local g = math.random(30, 200)
		surface.SetDrawColor(g, g, g, 255)
		surface.DrawRect(math.random(0, w), math.random(0, h), math.random(4, 26), math.random(2, 6))
	end
end

local function ecranDirect(w, h)
	local cam = cameraCourante()
	surface.SetDrawColor(0, 0, 0, 255)
	surface.DrawRect(0, 0, w, h)
	if IsValid(cam) and not cam:GetCassee() then
		besoinDirect = true
		surface.SetDrawColor(255, 255, 255, 255)
		surface.SetMaterial(MAT)
		surface.DrawTexturedRect(0, 0, w, h)
	else
		neige(w, h)
		draw.SimpleText("CAMÉRA COUPÉE", D.PoliceFixe("titre", 40), w / 2, h / 2, D.Rouge, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	if math.floor(CurTime() * 1.5) % 2 == 0 then draw.RoundedBox(8, 18, 18, 16, 16, D.Rouge) end
	local nommee = IsValid(camRendue) and camRendue or cam
	draw.SimpleText("EN DIRECT · " .. (IsValid(nommee) and string.upper(nommee:GetNom()) or ""), D.PoliceFixe("titre", 22), 44, 14, D.Blanc)
	draw.SimpleText(os.date("%H:%M:%S"), D.PoliceFixe("fort", 20), w - 18, 16, D.Blanc, TEXT_ALIGN_RIGHT)
end


local function etoilePleine(cx, cy, r1, r2, branches, couleur)
	draw.NoTexture()
	surface.SetDrawColor(couleur)
	local n = branches * 2
	for i = 0, n - 1 do
		local a1, a2 = math.pi * i / branches - math.pi / 2, math.pi * (i + 1) / branches - math.pi / 2
		local ra, rb = (i % 2 == 0) and r1 or r2, (i % 2 == 0) and r2 or r1
		surface.DrawPoly({ { x = cx, y = cy }, { x = cx + math.cos(a1) * ra, y = cy + math.sin(a1) * ra },
			{ x = cx + math.cos(a2) * rb, y = cy + math.sin(a2) * rb } })
	end
end

local function facade(w, h)
	local et = E.Etat

	surface.SetDrawColor(7, 21, 28, 255)
	surface.DrawRect(0, 0, w, h)
	if et.phase == "casse" then
		ecranDirect(w, h - 70)
		surface.SetDrawColor(D.RougeSombre)
		surface.DrawRect(0, h - 70, w, 70)
		local libelle, reste = E.GrandChiffre()
		draw.SimpleText(T.ville_alerte .. (libelle and ("  ·  " .. libelle .. " " .. (libelle ~= T.gc_assaut_go and E.Chrono(reste) or "")) or ""),
			D.PoliceFixe("titre", 34), w / 2, h - 35, D.Blanc, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		return
	end
	if et.phase == "fin" then
		draw.SimpleText("FERMÉ", D.PoliceFixe("titre", 120), w / 2, h * 0.42, D.Rouge, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText(et.fin and et.fin.reussi and "Le coffre a été vidé." or "La gendarmerie a tenu.", D.PoliceFixe("fort", 36),
			w / 2, h * 0.75, D.Blanc, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		return
	end



	local cx, cy = w / 2, h * 0.2
	for i = 6, 1, -1 do
		draw.RoundedBox(math.floor(h * 0.13 * i), cx - w * 0.09 * i, cy - h * 0.13 * i, w * 0.18 * i, h * 0.26 * i, Color(34, 96, 107, 16))
	end
	local t = CurTime() * 0.05
	for i = 0, 31 do
		local a = t + i * math.pi / 16
		surface.SetDrawColor(255, 226, 154, 22)
		surface.DrawLine(cx, cy, cx + math.cos(a) * w, cy + math.sin(a) * w)
	end
	etoilePleine(cx, cy, 82, 14, 4, D.Or)
	etoilePleine(cx, cy, 40, 10, 4, Color(255, 236, 180))
	draw.RoundedBox(23, cx - 23, cy - 23, 46, 46, Color(255, 246, 214))
	draw.SimpleText("JACKPOT DE LA MAISON", D.PoliceFixe("titre", 47), cx, h * 0.41 + 4, Color(4, 32, 42), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	draw.SimpleText("JACKPOT DE LA MAISON", D.PoliceFixe("titre", 47), cx, h * 0.41, D.Lagon, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	local montant = E.Argent(et.coffre or 0)
	local police = D.PoliceFixe("titre", 120)
	draw.SimpleText(montant, police, cx, h * 0.69 + 7, Color(124, 82, 16), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	draw.SimpleText(montant, police, cx, h * 0.69, D.Or, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local ECHELLE = 0.25











local P = E.Page
local PAGES = {
	facade = { w = 1024, h = 512, zoom = 1,
		css = ".et-fa-chrono{visibility:hidden;display:block;height:142px}.et-fa-vue{background:transparent!important}.et-fa-direct .et-fa-fond{background:transparent}.et-facade.et-fa-direct{background:transparent!important}" },
	records = { w = 1024, h = 576, zoom = 0.8, css = "" },
}




local PAGES_ACTIVES = CreateClientConVar("kvn_etoile_ecrans_page", "0", true, false,
	"Écrans du casino dessinés par la page du design (1) ou en Lua (0, par défaut).")
local function actif()
	if not PAGES_ACTIVES:GetBool() then return false end
	local c = GetConVar("kvn_etoile_page")
	return c == nil or c:GetBool()
end
local DRAPEAUX = bit.bor(4, 8, 256, 512)
local LITTERAL = RT_SIZE_LITERAL or 8
local chauffe = nil
local nav = {}






local hudPretDepuis, derniereNaissance = nil, -1e9
local function naissanceAutorisee()
	if not (E.PageActive and E.PageActive()) then hudPretDepuis = nil return false end
	hudPretDepuis = hudPretDepuis or RealTime()
	return RealTime() - hudPretDepuis > 30 and RealTime() - derniereNaissance > 10
end

local function uvRecales(u1, v1, tw, th)
	local du, dv = 0.5 / tw, 0.5 / th
	return (0 - du) / (1 - 2 * du), (0 - dv) / (1 - 2 * dv), (u1 - du) / (1 - 2 * du), (v1 - dv) / (1 - 2 * dv)
end

local function liberer(nom)
	local n = nav[nom]
	if n and IsValid(n.html) then n.html:Remove() end
	if n then n.html, n.pret, n.sig = nil, false, nil end
end

local function navigateur(nom)
	local d, n = PAGES[nom], nav[nom]
	if not n then
		n = { pret = false }
		n.rt = GetRenderTargetEx("kvn_etoile_monde_" .. nom, d.w, d.h, LITTERAL, MATERIAL_RT_DEPTH_NONE, DRAPEAUX, 0, IMAGE_FORMAT_BGRA8888)
		n.mat = CreateMaterial("kvn_etoile_monde_" .. nom .. "_mat", "UnlitGeneric",
			{ ["$basetexture"] = n.rt:GetName(), ["$translucent"] = "1", ["$vertexcolor"] = "1", ["$vertexalpha"] = "1" })
		nav[nom] = n
	end
	if IsValid(n.html) or not E.Web or #E.Web == 0 or not naissanceAutorisee() then return n end
	derniereNaissance = RealTime()
	local h = vgui.Create("DHTML")
	h:SetPos(0, 0)
	h:SetSize(d.w, d.h)
	h:SetMouseInputEnabled(false)
	h:SetKeyboardInputEnabled(false)
	h:SetAllowLua(false)
	h:SetPaintedManually(true)
	h:AddFunction("kaven", "action", function(quoi)
		if quoi ~= "pret" or n.html ~= h or n.pret then return end
		n.pret, n.sig = true, nil
		h:QueueJavascript("document.documentElement.style.zoom='" .. d.zoom .. "';document.body.style.background='transparent';" ..
			"var s=document.createElement('style');s.textContent=" .. string.format("%q", d.css) .. ";document.head.appendChild(s);")
	end)
	h:AddFunction("kaven", "son", function() end)
	h:SetHTML(table.concat(E.Web))
	n.html, n.pret, n.dernier = h, false, RealTime()
	n.travailJusque = RealTime() + 30
	return n
end


local MOIS = { "janv.", "févr.", "mars", "avr.", "mai", "juin", "juil.", "août", "sept.", "oct.", "nov.", "déc." }
local function dateCourte(s)
	local j, m = string.match(s or "", "^(%d+)/(%d+)")
	if not j then return s or "" end
	return tonumber(j) .. " " .. (MOIS[tonumber(m)] or "")
end

local function donnees(nom)
	local et = E.Etat
	if nom == "records" then
		local l = {}
		for i, r in ipairs(et.records or {}) do
			local masques = {}
			for _, mq in ipairs(r.masques or {}) do local id = P.Masque(mq) if id then masques[#masques + 1] = id end end
			l[i] = { chef = r.chef or r.nom or "?", masques = masques, montant = r.montant or 0, date = dateCourte(r.date) }
		end
		return { lignes = l }
	end
	if et.phase == "casse" then
		local cam = cameraCourante()
		local libelle = E.GrandChiffre()
		local braqueurs = 0
		for _, m in ipairs(et.equipe or {}) do if m.vivant and not m.rendu and not m.abord then braqueurs = braqueurs + 1 end end
		local casse = not IsValid(cam) or cam:GetCassee()
		return { etat = "direct", libelle = libelle or T.ville_alerte, braqueurs = braqueurs, otages = et.otages or 0,
			camera = IsValid(cam) and cam:GetNom() or "", image = casse and "neige" or nil }
	end
	if et.phase == "fin" then
		return { etat = "ferme", reste = math.max(0, math.ceil(((et.fin and et.fin.a) or CurTime()) + C.Reouverture - CurTime())) }
	end
	return { etat = "jackpot", montant = et.coffre or 0 }
end


local function pageDe(nom)
	if not actif() then return nil end
	local n = navigateur(nom)
	local d = PAGES[nom]


	if IsValid(n.html) and n.pret and RealTime() >= (n.sigJusque or 0) then
		n.sigJusque = RealTime() + 0.2
		local dd = donnees(nom)

		local sig = util.TableToJSON(dd.etat == "ferme" and { etat = "ferme" } or dd) or ""
		if sig ~= n.sig then
			n.sig = sig
			n.html:QueueJavascript("Etoile.montrer(" .. string.format("%q", nom) .. "," .. (util.TableToJSON(dd) or "{}") .. ")")
			n.travailJusque = RealTime() + 1.6
		end
		if dd.etat == "ferme" then n.travailJusque = RealTime() + 1.2 end
	end
	if IsValid(n.html) and n.travailJusque and RealTime() < n.travailJusque and (n.pret or RealTime() - (n.peint or 0) > 0.25) then


		n.peint = RealTime()
		local h = n.html
		h:Think()
		h:UpdateHTMLTexture()
		chauffe = chauffe or GetRenderTargetEx("kvn_etoile_chauffe", 64, 64, LITTERAL, MATERIAL_RT_DEPTH_NONE, DRAPEAUX, 0, IMAGE_FORMAT_BGRA8888)
		render.PushRenderTarget(chauffe)
		cam.Start2D()
			local ok = pcall(h.PaintManual, h)
		cam.End2D()
		render.PopRenderTarget()
		if not ok then liberer(nom) return n.rendu and n.mat or nil end
		local m = n.pret and h:GetHTMLMaterial()
		local tex = m and m:GetTexture("$basetexture")
		local tw, th = tex and tex:Width() or 0, tex and tex:Height() or 0
		if n.sig and tw >= d.w and th >= d.h then
			render.PushRenderTarget(n.rt)
			render.OverrideAlphaWriteEnable(true, true)
			render.Clear(0, 0, 0, 0)
			cam.Start2D()
				surface.SetMaterial(m)
				surface.SetDrawColor(255, 255, 255, 255)
				render.OverrideBlend(true, BLEND_ONE, BLEND_ZERO, BLENDFUNC_ADD, BLEND_ONE, BLEND_ZERO, BLENDFUNC_ADD)
				local a, b, c, e = uvRecales(d.w / tw, d.h / th, tw, th)
				surface.DrawTexturedRectUV(0, 0, d.w, d.h, a, b, c, e)
				render.OverrideBlend(false)
			cam.End2D()
			render.OverrideAlphaWriteEnable(false, false)
			render.PopRenderTarget()
			n.rendu = true
		end
		n.dernier = RealTime()
	elseif IsValid(n.html) and RealTime() - (n.dernier or 0) > 180 then
		liberer(nom)
	end
	return n.rendu and n.mat or nil
end


function E.PagesMonde()
	local r = {}
	for nom, n in pairs(nav) do r[nom] = { navigateur = IsValid(n.html), pret = n.pret, rendu = n.rendu, sig = n.sig } end
	return r
end


local function facadePage(w, h, mat)
	local et = E.Etat
	if et.phase == "casse" then
		local cam = cameraCourante()
		local vw = w * 640 / 1024
		if IsValid(cam) and not cam:GetCassee() then
			besoinDirect = true
			surface.SetDrawColor(255, 255, 255, 255)
			surface.SetMaterial(MAT)

			local u = (1 - (vw / h) / (512 / 288)) / 2
			surface.DrawTexturedRectUV(0, 0, vw, h, u, 0, 1 - u, 1)
		else
			surface.SetDrawColor(17, 22, 27, 255)
			surface.DrawRect(0, 0, vw, h)
			neige(vw, h)
		end
	end
	surface.SetDrawColor(255, 255, 255, 255)
	surface.SetMaterial(mat)
	surface.DrawTexturedRect(0, 0, w, h)
	if et.phase == "casse" then
		local _, reste = E.GrandChiffre()
		if reste then
			local k = w / 1024
			local x, y = w * 835 / 1024, h * 337 / 512
			local police = D.PoliceFixe("titre", math.floor(142 * k))
			draw.SimpleText(E.Chrono(reste), police, x, y + 8 * k, Color(90, 16, 8, 190), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			draw.SimpleText(E.Chrono(reste), police, x, y, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	end
end

local function dessiner(def, fonction, nomPage)
	if not def then return end
	local moi = LocalPlayer()
	local d2 = moi:GetPos():DistToSqr(def.pos)
	if d2 > 4000 * 4000 then return end

	local normale = def.ang:Up()
	if normale:Dot(moi:EyePos() - def.pos) < 0 then return end
	local mat = nomPage and pageDe(nomPage)
	if mat then

		local w = PAGES[nomPage].w / PAGES[nomPage].zoom
		local ech = def.l / w
		cam.Start3D2D(def.pos - def.ang:Forward() * (def.l / 2) - def.ang:Right() * (def.h / 2), def.ang, ech)
			if nomPage == "facade" then facadePage(w, def.h / ech, mat)
			else
				surface.SetDrawColor(255, 255, 255, 255)
				surface.SetMaterial(mat)
				surface.DrawTexturedRect(0, 0, w, def.h / ech)
			end
		cam.End3D2D()
		return
	end

	local ech = nomPage == "facade" and def.l / 1024 or ECHELLE
	local w, h = def.l / ech, def.h / ech
	cam.Start3D2D(def.pos - def.ang:Forward() * (def.l / 2) - def.ang:Right() * (def.h / 2), def.ang, ech)
		fonction(w, h)
	cam.End3D2D()
end


local function records(w, h)
	surface.SetDrawColor(7, 10, 16, 255)
	surface.DrawRect(0, 0, w, h)
	draw.SimpleText("LES PLUS GROS CASSES", D.PoliceFixe("titre", 40), w / 2, 22, D.Or, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
	local liste = E.Etat.records or {}
	if #liste == 0 then
		draw.SimpleText("Personne n'a encore décroché l'Étoile.", D.PoliceFixe("fort", 30), w / 2, h / 2, D.Blanc, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		return
	end
	local lh = (h - 100) / 5
	for i, r in ipairs(liste) do
		local y = 90 + (i - 1) * lh
		draw.SimpleText(i .. ".", D.PoliceFixe("titre", 34), 30, y, i == 1 and D.Or or D.Blanc)
		draw.SimpleText(r.nom or "?", D.PoliceFixe("fort", 30), 90, y + 2, D.Blanc)
		draw.SimpleText(E.Argent(r.montant), D.PoliceFixe("titre", 32), w - 30, y, D.Or, TEXT_ALIGN_RIGHT)
		draw.SimpleText(r.date or "", D.PoliceFixe("texte", 22), w - 30, y + 38, D.Gris, TEXT_ALIGN_RIGHT)
	end
end


local trajet = nil
hook.Add("KvnEtoile_Moment", "KvnEtoile_Cabine", function(quoi, t)
	if quoi == "cabine" then trajet = { sens = t.sens, a = CurTime(), duree = t.duree or C.Ascenseur } end
end)
local function cabine(w, h)
	surface.SetDrawColor(10, 8, 6, 255)
	surface.DrawRect(0, 0, w, h)
	local etage, fleche = "0", ""
	if trajet and CurTime() < trajet.a + trajet.duree then
		local f = (CurTime() - trajet.a) / trajet.duree
		local liste = trajet.sens == "bas" and { "0", "-1", "-2", "-3" } or { "-3", "-2", "-1", "0" }
		etage = liste[math.min(4, math.floor(f * 4) + 1)]
		fleche = trajet.sens == "bas" and "▼" or "▲"
	elseif trajet then
		etage = trajet.sens == "bas" and "-3" or "0"
	end
	draw.SimpleText(fleche, D.PoliceFixe("titre", math.floor(h * 0.35)), w * 0.22, h / 2, D.Or, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	draw.SimpleText(etage, D.PoliceFixe("titre", math.floor(h * 0.7)), w * 0.6, h / 2, D.Or, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end


local function socle(w, h)
	surface.SetDrawColor(14, 12, 10, 245)
	surface.DrawRect(0, 0, w, h)
	surface.SetDrawColor(D.Or)
	surface.DrawOutlinedRect(4, 4, w - 8, h - 8, 3)
	local etoile = ents.FindByClass("kvn_etoile_etoile")[1]
	draw.SimpleText("L'ÉTOILE", D.PoliceFixe("titre", math.floor(h * 0.36)), w / 2, h * 0.36, D.Or, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	local v = IsValid(etoile) and not etoile:GetAuSol() and etoile:GetValeur() or 0
	draw.SimpleText(v > 0 and E.Argent(v) or "Casino L'Étoile", D.PoliceFixe("fort", math.floor(h * 0.22)), w / 2, h * 0.74,
		D.Blanc, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

hook.Add("PostDrawTranslucentRenderables", "KvnEtoile_Ecrans", function(profondeur, ciel)
	if ciel then return end
	local ecrans = L.ecrans or {}
	dessiner(ecrans.facade, facade, "facade")
	if ecrans.records then dessiner(ecrans.records, records, "records") end
	if ecrans.cabine then dessiner(ecrans.cabine, cabine) end
	if ecrans.socle then dessiner(ecrans.socle, socle) end
	if ecrans.comico and E.Etat.phase == "casse" then dessiner(ecrans.comico, function(w, h) ecranDirect(w, h) end) end
end)


-- oink.industries
-- lua source: addons/kvn_carte/lua/kvn_carte/cl_fabrique.lua

















local K = KvnCarte
local C = K.Config
local DOSSIER = "kvn_carte"
local CL, CH = 620, 391
local ZOOM_MIENNE = 1024 / CL - 0.001
K.UV_MIENNE = { (CL * ZOOM_MIENNE) / 1024, (CH * ZOOM_MIENNE) / 1024 }




local taches = {}

local ACCENTS = {
	["à"] = "À", ["â"] = "Â", ["ä"] = "Ä", ["ç"] = "Ç", ["é"] = "É", ["è"] = "È", ["ê"] = "Ê", ["ë"] = "Ë",
	["î"] = "Î", ["ï"] = "Ï", ["ô"] = "Ô", ["ö"] = "Ö", ["ù"] = "Ù", ["û"] = "Û", ["ü"] = "Ü", ["œ"] = "Œ",
	["æ"] = "Æ", ["ÿ"] = "Ÿ",
}
local function majuscules(s)
	return (string.gsub(string.upper(tostring(s or "")), "[\195\197][\128-\191]", function(c) return ACCENTS[c] or c end))
end

local function auRendu(f)
	taches[#taches + 1] = f
	if #taches == 1 then
		hook.Add("PostRender", "KvnCarte_Fabrique", function()
			local t = table.remove(taches, 1)
			if not t then hook.Remove("PostRender", "KvnCarte_Fabrique") return end
			local ok, err = pcall(t)
			if not ok then ErrorNoHalt("[Kaven Carte] " .. tostring(err) .. "\n") end
			if #taches == 0 then hook.Remove("PostRender", "KvnCarte_Fabrique") end
		end)
	end
end







local rtPortrait, rtAtelier
local function portraitRT()
	rtPortrait = rtPortrait or GetRenderTargetEx("kvn_carte_portrait", 512, 512, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_SEPARATE, 0, 0, IMAGE_FORMAT_RGBA8888)
	return rtPortrait
end
local function atelier()
	rtAtelier = rtAtelier or GetRenderTargetEx("kvn_carte_atelier_2d", 1024, 1024, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE, 0, 0, IMAGE_FORMAT_RGBA8888)
	return rtAtelier
end



local FOND = { 232, 237, 244 }

local function fondDe(d)
	return (type(d) == "table" and d.modele == "gn" and K.GN and K.GN.Fond) or FOND
end






local function proche(r, g, b, c)
	if not (r and g and b) then return false end
	return math.abs(r - c[1]) + math.abs(g - c[2]) + math.abs(b - c[3]) <= 15
end
local function controler(xFond, yFond, xCarte, yCarte, fond, xFond2, yFond2)
	fond = fond or FOND
	render.CapturePixels()
	local r1, g1, b1 = render.ReadPixel(xFond, yFond)
	if not (r1 and g1 and b1) then return false, "lecture des pixels impossible" end
	if xFond2 then
		local r2, g2, b2 = render.ReadPixel(xFond2, yFond2)
		if not (r2 and g2 and b2) then return false, "lecture des pixels impossible" end
		return proche(r1, g1, b1, fond) and proche(r2, g2, b2, fond), string.format("fond %d,%d,%d et %d,%d,%d", r1, g1, b1, r2, g2, b2)
	end
	local r2, g2, b2 = render.ReadPixel(xCarte, yCarte)
	if not (r2 and g2 and b2) then return false, "lecture des pixels impossible" end
	return proche(r1, g1, b1, fond) and r2 + g2 + b2 >= 150, string.format("fond %d,%d,%d · carte %d,%d,%d", r1, g1, b1, r2, g2, b2)
end
K.Controles = {}
local function noter(quoi, ok, detail)
	K.Controles[#K.Controles + 1] = { quoi = quoi, ok = ok, detail = detail, t = RealTime() }
	if #K.Controles > 40 then table.remove(K.Controles, 1) end
	if not ok then MsgC(Color(240, 106, 90), "[Kaven Carte] ", Color(230, 240, 238), quoi .. " ratée (" .. detail .. ")\n") end
end


local portraits = {}

local function fondPhoto(l, h)
	cam.Start2D()
		surface.SetDrawColor(214, 222, 230)
		surface.DrawRect(0, 0, l, h)
		draw.NoTexture()
		for i = 0, 20 do
			surface.SetDrawColor(236, 241, 245, 40 - i * 2)
			local r = l * 0.2 + i * l * 0.03
			surface.DrawRect(l / 2 - r, h * 0.12, r * 2, h * 0.5)
		end
	cam.End2D()
end


local function photographier(photo, l, h)
	local ent = ClientsideModel(photo.modele, RENDERGROUP_OPAQUE)
	if not IsValid(ent) then return nil end
	ent:SetNoDraw(true)
	ent:SetSkin(tonumber(photo.skin) or 0)
	ent:SetPos(Vector(0, 0, 0))
	ent:SetAngles(Angle(0, 0, 0))
	local seq = ent:LookupSequence("idle_all_01")
	if seq and seq >= 0 then ent:ResetSequence(seq) ent:SetCycle(0.1) end
	ent:SetupBones()
	local tete = ent:LookupBone("ValveBiped.Bip01_Head1")
	local pt = tete and ent:GetBonePosition(tete) or Vector(0, 0, 64)
	if pt == ent:GetPos() then pt = Vector(0, 0, 64) end
	local vise = pt + Vector(0, 0, -3.5)
	local camPos = vise + Vector(70, 0, 3)
	local brut, ok, detail
	render.PushRenderTarget(portraitRT(), 0, 0, l, h)
		render.Clear(214, 222, 230, 255, true, true)
		fondPhoto(l, h)
		local fov = math.deg(2 * math.atan((18.5 / 2) / 70))
		cam.Start3D(camPos, (vise - camPos):Angle(), fov, 0, 0, l, h, 5, 400)
			render.SuppressEngineLighting(true)
			render.SetLightingOrigin(pt)
			render.ResetModelLighting(0.32, 0.33, 0.35)
			render.SetModelLighting(BOX_FRONT, 0.95, 0.93, 0.9)
			render.SetModelLighting(BOX_TOP, 0.55, 0.55, 0.56)
			render.SetModelLighting(BOX_LEFT, 0.45, 0.45, 0.48)
			render.SetModelLighting(BOX_RIGHT, 0.7, 0.68, 0.66)
			render.SetLocalModelLights()
			ent:DrawModel()
			render.SuppressEngineLighting(false)
		cam.End3D()

		ok, detail = controler(4, 4, nil, nil, { 214, 222, 230 }, l - 5, 4)
		if ok then brut = render.Capture({ format = "jpeg", quality = 92, x = 0, y = 0, w = l, h = h }) end
	render.PopRenderTarget()
	ent:Remove()
	noter("portrait " .. photo.modele, ok, detail)
	return brut
end


function K.Portrait(photo, rappel)
	if type(photo) ~= "table" or type(photo.modele) ~= "string" or photo.modele == "" then rappel(nil) return end
	local cle = photo.modele .. "#" .. (tonumber(photo.skin) or 0)
	if portraits[cle] then rappel(portraits[cle]) return end
	util.PrecacheModel(photo.modele)
	auRendu(function()
		local brut = photographier(photo, 312, 400)
		local url = brut and ("data:image/jpeg;base64," .. string.gsub(util.Base64Encode(brut), "\n", "")) or nil
		if url then portraits[cle] = url end
		rappel(url)
	end)
end






local tamponURL
local function codeTampon()
	local t = K.Textures and K.Textures.tampon
	if not t then return "" end
	tamponURL = tamponURL or ("data:image/webp;base64," .. t[2])
	return "if(d.tampon&&d.face!=='verso'){var r=document.querySelector('.carte .c-recto');if(r){var im=document.createElement('img');"
		.. "im.src='" .. tamponURL .. "';im.style.cssText='position:absolute;left:92px;top:188px;width:158px;height:158px;"
		.. "transform:rotate(-14deg);opacity:0.92;mix-blend-mode:multiply;pointer-events:none';r.appendChild(im);}}"
end

local function codeFace(d, zoom)
	local w, h = math.floor(CL * zoom + 0.5), math.floor(CH * zoom + 0.5)
	return "(function(){var d=" .. util.TableToJSON(d) .. ";"
		.. "if(!d.signature&&window.Presse&&Presse.signatureAuto){try{d.signature=Presse.signatureAuto(d.prenoms,d.nom,d.graine||1);}catch(e){}}"
		.. "KP.carte(d);" .. codeTampon()

		.. ((d.modele == "gn" and K.GN and K.GN.Code) and K.GN.Code() or "")
		.. "var s=document.getElementById('kvnz')||document.createElement('style');s.id='kvnz';"
		.. "s.textContent='html.mode-carte,html.mode-carte body{width:" .. w .. "px!important;height:" .. h .. "px!important;margin:0!important;overflow:hidden!important}html.mode-carte .carte{zoom:" .. zoom .. "!important}';"
		.. "document.head.appendChild(s);})();"
end





local fileNav, navOccupe = {}, false
local function naviguer(d, zoom, faces, surFace, fini)
	if navOccupe then fileNav[#fileNav + 1] = { d, zoom, faces, surFace, fini } return end
	navOccupe = true
	local w, h = math.floor(CL * zoom + 0.5), math.floor(CH * zoom + 0.5)
	local i, filet = 0, "kvn_carte_nav"
	local nav
	local function terminer(ok)
		timer.Remove(filet)
		if IsValid(nav) then nav:Remove() end
		navOccupe = false
		fini(ok)
		local suivant = table.remove(fileNav, 1)
		if suivant then naviguer(unpack(suivant)) end
	end
	local suivante
	suivante = function()
		if IsValid(nav) then nav:Remove() end
		i = i + 1
		local face = faces[i]
		if not face then terminer(true) return end
		local dd = table.Copy(d)
		dd.face = face
		local enCours = true
		nav = vgui.Create("DHTML")
		nav:SetSize(w, h)
		nav:SetPos(-w - 64, -h - 64)
		nav:SetPaintedManually(true)
		nav:SetMouseInputEnabled(false)
		nav:SetKeyboardInputEnabled(false)
		nav:SetAllowLua(false)
		local ce = nav
		local function copier()
			if not enCours or not IsValid(ce) then return end
			enCours = false
			ce:UpdateHTMLTexture()
			local m = ce:GetHTMLMaterial()
			if not m then terminer(false) return end
			auRendu(function()
				surFace(face, m, w, h)
				suivante()
			end)
		end
		nav:AddFunction("gmod", "action", function(n)
			if n == "carte_prete" then timer.Create(filet, 0.3, 1, copier) end
		end)
		nav:AddFunction("gmod", "son", function() end)
		nav.OnDocumentReady = function(self)
			if self.KvnFait then return end
			self.KvnFait = true
			self:RunJavascript(codeFace(dd, zoom))

			timer.Create(filet, 4, 1, copier)
		end
		nav:SetHTML(KvnFx.PageHTML())
	end
	suivante()
end



local function copierPage(rt, m, w, h, quoi, fond)
	fond = fond or FOND
	local tex = m:GetTexture("$basetexture")
	local tw, th = tex and tex:Width() or w, tex and tex:Height() or h
	local ok, detail
	render.PushRenderTarget(rt)
		render.Clear(fond[1], fond[2], fond[3], 255)
		cam.Start2D()
			surface.SetMaterial(m)
			surface.SetDrawColor(255, 255, 255, 255)
			surface.DrawTexturedRectUV(0, 0, w, h, 0, 0, w / tw, h / th)
		cam.End2D()
		ok, detail = controler(1020, 1020, math.floor(w * 0.02), math.floor(h * 0.5), fond)
	render.PopRenderTarget()
	noter(quoi or "copie", ok, detail)
	return ok
end



local ENCRE, BLEU_GRADE = Color(19, 33, 61), Color(30, 58, 120)
local function dessinerSimple(rt, d, face, w, h)
	local k = w / CL
	local gn = d.modele == "gn"
	local fond = fondDe(d)
	render.PushRenderTarget(rt)
		render.Clear(fond[1], fond[2], fond[3], 255)
		cam.Start2D()
			local g = K.Materiaux and K.Materiaux.generique and K.Materiaux.generique[face == "verso" and "verso" or "recto"]
			surface.SetDrawColor(255, 255, 255, 255)
			if g then surface.SetMaterial(g) surface.DrawTexturedRect(0, 0, w, h) end
			if gn then surface.SetDrawColor(fond[1], fond[2], fond[3], 245) else surface.SetDrawColor(236, 240, 247, 245) end
			if face == "verso" then
				surface.DrawRect(20 * k, 20 * k, 300 * k, 140 * k)
				draw.SimpleText("N° " .. tostring(d.numero or ""), "KvnCarte.Simple", 26 * k, 30 * k, ENCRE)
				draw.SimpleText(tostring((gn and d.delivree or d.taille) or ""), "KvnCarte.Simple", 26 * k, 70 * k, ENCRE)
			else
				surface.DrawRect(190 * k, 70 * k, 300 * k, 205 * k)
				draw.SimpleText(majuscules(d.nom), "KvnCarte.SimpleGras", 196 * k, 82 * k, ENCRE)
				draw.SimpleText(tostring(d.prenoms or ""), "KvnCarte.Simple", 196 * k, 122 * k, ENCRE)
				if gn then
					surface.DrawRect(16 * k, 14 * k, 380 * k, 52 * k)
					draw.SimpleText("GENDARMERIE NATIONALE", "KvnCarte.SimpleGras", 22 * k, 20 * k, Color(20, 40, 79))
					draw.SimpleText(tostring(d.grade or ""), "KvnCarte.SimpleGras", 196 * k, 162 * k, BLEU_GRADE)
					draw.SimpleText(tostring(d.unite or ""), "KvnCarte.Simple", 196 * k, 202 * k, ENCRE)
					draw.SimpleText(tostring(d.matricule or ""), "KvnCarte.Simple", 196 * k, 242 * k, ENCRE)
				else
					draw.SimpleText(tostring(d.naissance or ""), "KvnCarte.Simple", 196 * k, 162 * k, ENCRE)
					draw.SimpleText(majuscules(d.lieu), "KvnCarte.Simple", 196 * k, 202 * k, ENCRE)
					draw.SimpleText(tostring(d.numero or ""), "KvnCarte.Simple", 196 * k, 242 * k, ENCRE)
				end
			end
		cam.End2D()
	render.PopRenderTarget()
end
surface.CreateFont("KvnCarte.Simple", { font = "Kaven Texte Moyen", size = 30, weight = 400, antialias = true, extended = true })
surface.CreateFont("KvnCarte.SimpleGras", { font = "Kaven Texte Gras", size = 38, weight = 400, antialias = true, extended = true })


file.CreateDir(DOSSIER)

local function empreinte(carte, photo)
	local c = table.Copy(carte)
	c.maintenant = nil


	local version = C.RenduVersion
	if c.modele == "gn" and K.GN and K.GN.Code then version = version .. "|gn" .. util.CRC(K.GN.Code()) end
	return util.CRC(version .. "|" .. (util.TableToJSON(c) or "") .. "|" .. tostring(photo and photo.modele) .. "|" .. tostring(photo and photo.skin))
end
K.Empreinte = empreinte

local function chemin(cle, face) return DOSSIER .. "/c" .. cle .. (face == "verso" and "_v" or "_r") .. ".png" end

local matieresPNG = {}
local function matierePNG(p)
	if matieresPNG[p] ~= nil then return matieresPNG[p] or nil end
	matieresPNG[p] = false
	if not file.Exists(p, "DATA") then return nil end
	local m = Material("../data/" .. p, "smooth mips")
	if not m or m:IsError() then return nil end
	local tex = m:GetTexture("$basetexture")
	if not tex or tex:IsError() or tex:Width() < 64 then return nil end
	matieresPNG[p] = tex
	return tex
end


local function menage()
	local fichiers = file.Find(DOSSIER .. "/c*.png", "DATA")
	if #fichiers <= 16 then return end
	local t = {}
	for _, f in ipairs(fichiers) do t[#t + 1] = { f, file.Time(DOSSIER .. "/" .. f, "DATA") or 0 } end
	table.sort(t, function(a, b) return a[2] > b[2] end)
	for i = 17, #t do file.Delete(DOSSIER .. "/" .. t[i][1]) end
end





local enCours = {}
function K.FabriquerMienne(carte, photo, rappel)
	local cle = empreinte(carte, photo)
	local r, v = matierePNG(chemin(cle, "recto")), matierePNG(chemin(cle, "verso"))
	if r and v then rappel({ recto = r, verso = v, u1 = K.UV_MIENNE[1], v1 = K.UV_MIENNE[2], cle = cle }) return end
	if enCours[cle] then table.insert(enCours[cle], rappel) return end
	enCours[cle] = { rappel }
	local function finir(ok)
		local rappels = enCours[cle]
		enCours[cle] = nil
		matieresPNG[chemin(cle, "recto")], matieresPNG[chemin(cle, "verso")] = nil, nil
		local tr, tv = matierePNG(chemin(cle, "recto")), matierePNG(chemin(cle, "verso"))

		if tr then tr:Download() end
		if tv then tv:Download() end
		local res = (ok and not rate and tr and tv) and { recto = tr, verso = tv, u1 = K.UV_MIENNE[1], v1 = K.UV_MIENNE[2], cle = cle } or nil
		for _, f in ipairs(rappels or {}) do f(res) end
		menage()
	end
	local w, h = math.floor(CL * ZOOM_MIENNE + 0.5), math.floor(CH * ZOOM_MIENNE + 0.5)

	local rate = false
	local function enregistrer(face, bon)
		if not bon then rate = true return end
		local brut = render.Capture({ format = "png", x = 0, y = 0, w = 1024, h = 1024 })
		if brut and #brut > 1000 then file.Write(chemin(cle, face), brut) else rate = true end
	end
	K.Portrait(photo, function(url)
		local d = table.Copy(carte)
		d.photo = url
		if KvnFx and KvnFx.PageHTML then
			naviguer(d, ZOOM_MIENNE, { "recto", "verso" }, function(face, m)
				local bon = copierPage(atelier(), m, w, h, "face " .. face .. " " .. cle, fondDe(d))
				render.PushRenderTarget(atelier())
					enregistrer(face, bon)
				render.PopRenderTarget()
			end, finir)
		else
			auRendu(function()
				for _, face in ipairs({ "recto", "verso" }) do
					dessinerSimple(atelier(), d, face, w, h)
					render.PushRenderTarget(atelier())
						enregistrer(face, true)
					render.PopRenderTarget()
				end
				finir(true)
			end)
		end
	end)
end


local emplacements, prochain = {}, 1





function K.FabriquerVue(carte, photo, largeur, rappel)
	local zoom = math.Clamp(largeur, 320, 1020) / CL
	local w, h = math.floor(CL * zoom + 0.5), math.floor(CH * zoom + 0.5)
	local n = prochain
	prochain = 3 - prochain
	emplacements[n] = emplacements[n] or GetRenderTargetEx("kvn_carte_vue_" .. n, 1024, 1024, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE, 0, 0, IMAGE_FORMAT_RGBA8888)
	local rt = emplacements[n]
	local res = { recto = rt, u1 = w / 1024, v1 = h / 1024 }
	K.Portrait(photo, function(url)
		local d = table.Copy(carte)
		d.photo = url
		if KvnFx and KvnFx.PageHTML then
			local bon = false
			naviguer(d, zoom, { "recto" }, function(_, m) bon = copierPage(rt, m, w, h, "vue " .. n, fondDe(d)) end,
				function(ok) rappel((ok and bon) and res or nil) end)
		else
			auRendu(function()
				dessinerSimple(rt, d, "recto", w, h)
				rappel(res)
			end)
		end
	end)
end


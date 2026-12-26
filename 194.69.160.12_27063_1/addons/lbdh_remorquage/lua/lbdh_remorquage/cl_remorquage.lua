-- oink.industries
-- lua source: addons/lbdh_remorquage/lua/lbdh_remorquage/cl_remorquage.lua
--[[ ============================================================================
    LBDH — remorquage                                                   [CLIENT]

    1. Losange de l'attelage LVS : copie de ENT:DrawInfo / DrawInfoCoupled de
       lvs_wheeldrive_trailerhitch (LVS 2912816023), en français, et selon
       l'état de la pièce Gredwitch : dépliée = « E maintenu pour plier »
       (ALT ne fait rien), pliée = ALT pour déplacer + E pour déplier,
       attelée = ALT pour dételer. Vaut aussi pour les attelages LVS.
    2. Barre de pliage (E maintenu), compte à rebours de mise en batterie.
    3. Conducteur d'un tracteur sans pièce attelée : repères des pièces
       pliées proches.
============================================================================ ]]

local CLASSE = "lvs_wheeldrive_trailerhitch"
local DUREE_PLIAGE = 3 -- comme R.Config.DureePliage côté serveur
local U_EN_M = 0.01905

local IgnoreDistance = 200
local GrabDistance = 150
local HookupDistance = 32

local circle = Material("vgui/circle")
local radius = 6
local Col = Color(255, 191, 0, 255)
local BLANC = Color(255, 255, 255, 255)
local GRIS = Color(170, 170, 170, 255)
local VERT = Color(0, 255, 0, 255)
local ROUGE = Color(255, 0, 0, 255)
local OMBRE1 = Color(0, 0, 0, 120)
local OMBRE2 = Color(0, 0, 0, 50)
local DORE = Color(210, 160, 50)
local FOND = Color(20, 20, 25, 225)
local TEXTE = Color(235, 235, 235)

local boxMins = Vector(-5, -5, -5)
local boxMaxs = Vector(5, 5, 5)

local echelle = math.max(ScrH() / 1080, 0.6)
surface.CreateFont("LBDH_Rem_Titre", { font = "Montserrat", size = math.Round(22 * echelle), weight = 700, antialias = true })
surface.CreateFont("LBDH_Rem_Petit", { font = "Montserrat", size = math.Round(16 * echelle), weight = 600, antialias = true })

local function DrawDiamond(X, Y, r)
	local segmentdist = 90
	local r2 = r + 1

	for a = 0, 360, segmentdist do
		surface.DrawLine(X + math.cos(math.rad(a)) * r, Y - math.sin(math.rad(a)) * r, X + math.cos(math.rad(a + segmentdist)) * r, Y - math.sin(math.rad(a + segmentdist)) * r)
		surface.DrawLine(X + math.cos(math.rad(a)) * r2, Y - math.sin(math.rad(a)) * r2, X + math.cos(math.rad(a + segmentdist)) * r2, Y - math.sin(math.rad(a + segmentdist)) * r2)
	end
end

local function DrawText(x, y, text, col)
	local font = "TargetIDSmall"
	draw.SimpleText(text, font, x + 1, y + 1, OMBRE1, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	draw.SimpleText(text, font, x + 2, y + 2, OMBRE2, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	draw.SimpleText(text, font, x, y, col or color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local function Touche(commande, defaut)
	local key = input.LookupBinding(commande)
	return isstring(key) and string.upper(key) or defaut
end

-- Envoie la demande au serveur au moment où ALT s'enfonce (comme LVS).
local function SurAppui(ent, ply, son)
	local appui = ply:KeyDown(IN_WALK)
	if ent.OldKeyUse == appui then return end

	ent.OldKeyUse = appui
	if not appui then return end

	if son then surface.PlaySound("common/wpn_select.wav") end

	net.Start("lvs_trailerhitch")
		net.WriteEntity(ent)
	net.SendToServer()
end

-- Pièce Gredwitch portée par un attelage (nil pour une remorque LVS).
local function PieceDe(attelage)
	local base = attelage:GetBase()
	local gun = IsValid(base) and base.GetGredEMPBaseENT and base:GetGredEMPBaseENT()
	if IsValid(gun) and gun:GetNW2Bool("lbdh_remorquable") then return gun end
end

local function EstPliee(gun)
	return not gun:GetNW2Bool("lbdh_pliable") or gun:GetNW2Int("lbdh_pliage") == 1
end

local function NomPiece(gun)
	local nom = gun.PrintName or gun:GetClass()
	return (string.gsub(nom, "^%[EMP%]%s*", ""))
end

-- Pose des flèches de l'affût : pendant un pliage, elle suit l'heure de départ
-- envoyée par le serveur (lbdh_anim_t0) au lieu des pas de cycle du réseau, qui
-- faisaient avancer les flèches par à-coups.
local function PoserFleches(hull, gun)
	local seq = hull:LookupSequence("legs")
	if seq < 0 then return end

	local cycle
	local t0 = gun:GetNW2Float("lbdh_anim_t0", 0)
	if t0 > 0 then
		local p = math.Clamp((CurTime() - t0) / gun:GetNW2Float("lbdh_anim_duree", DUREE_PLIAGE), 0, 1)
		cycle = gun:GetNW2Bool("lbdh_anim_plier") and p or 1 - p
	else
		cycle = gun:GetNW2Int("lbdh_pliage") == 1 and 1 or 0
	end

	if hull:GetSequence() ~= seq then hull:SetSequence(seq) end
	hull:SetPlaybackRate(0)
	if hull.lbdhCycle ~= cycle or hull:GetCycle() ~= cycle then
		hull:SetCycle(cycle)
		hull:InvalidateBoneCache()
		-- l'ombre n'est refaite que si l'entité bouge : sans ça, elle gardait
		-- les flèches ouvertes pendant le pliage
		hull:MarkShadowAsDirty()
		hull.lbdhCycle = cycle
	end
end

local function DessinerAffut(self)
	local gun = self.GetGredEMPBaseENT and self:GetGredEMPBaseENT()
	if IsValid(gun) and gun:GetNW2Bool("lbdh_pliable") then PoserFleches(self, gun) end

	self:DrawModel()
end

-- Listes relues une fois par seconde : attelages, pièces remorquables.
local attelages, pieces, prochaineLecture = {}, {}, 0
local function Relire()
	local t = CurTime()
	if t < prochaineLecture then return end
	prochaineLecture = t + 1

	attelages = ents.FindByClass(CLASSE)
	pieces = {}
	for _, gun in ipairs(ents.FindByClass("gred_emp_*")) do
		if gun:GetNW2Bool("lbdh_remorquable") then
			pieces[#pieces + 1] = gun

			local hull = gun:GetHull()
			if IsValid(hull) and hull.RenderOverride ~= DessinerAffut then hull.RenderOverride = DessinerAffut end

			-- même refus de tir que le serveur (les MG Gredwitch tirent aussi côté client)
			if not gun.lbdhCanShootOrigine and gun.CanShoot then
				gun.lbdhCanShootOrigine = gun.CanShoot
				gun.CanShoot = function(self, ...)
					local pliee = self:GetNW2Bool("lbdh_pliable") and self:GetNW2Int("lbdh_pliage") == 1
					if pliee or CurTime() < self:GetNW2Float("lbdh_batterie", 0) then return false end
					return self.lbdhCanShootOrigine(self, ...)
				end
			end
		end
	end
end

local function Crochets()
	Relire()
	local male = LVS and LVS.HITCHTYPE_MALE or 0
	local liste = {}
	for _, ent in ipairs(attelages) do
		if IsValid(ent) and ent:GetHitchType() == male then liste[#liste + 1] = ent end
	end
	return liste
end

-- ============================================================================
--  1. Losange
-- ============================================================================

local function DrawInfoCoupled(self, ply)
	local boxOrigin = self:GetPos()
	local scr = boxOrigin:ToScreen()
	if not scr.visible then return end

	local shootPos = ply:GetShootPos()
	if (boxOrigin - shootPos):Length() > 250 then return end

	local HitPos = util.IntersectRayWithOBB(shootPos, ply:GetAimVector() * GrabDistance, boxOrigin, self:GetAngles(), boxMins, boxMaxs)
	local X, Y = scr.x, scr.y

	cam.Start2D()
		if HitPos then
			surface.SetDrawColor(255, 255, 255, 255)
			DrawText(X, Y + 20, Touche("+walk", "MARCHER") .. " pour dételer", BLANC)
			SurAppui(self, ply, false)
		else
			surface.SetDrawColor(Col.r, Col.g, Col.b, Col.a)
		end

		DrawDiamond(X, Y, radius)
		surface.SetDrawColor(0, 0, 0, 80)
		DrawDiamond(X + 1, Y + 1, radius)
	cam.End2D()
end

local function DrawInfo(self, ply)
	-- pièce dépliée : l'anneau flotte entre les flèches ouvertes, on ne le
	-- montre pas ; les losanges des pieds (PiedsAPlier) indiquent où plier
	local gun = PieceDe(self)
	if gun and not EstPliee(gun) then return end

	local boxOrigin = self:GetPos()
	local scr = boxOrigin:ToScreen()
	if not scr.visible then return end

	local shootPos = ply:GetShootPos()
	if (boxOrigin - shootPos):Length() > 250 then return end

	local HitPos = util.IntersectRayWithOBB(shootPos, ply:GetAimVector() * GrabDistance, boxOrigin, self:GetAngles(), boxMins, boxMaxs)
	local X, Y = scr.x, scr.y

	local DragTarget = self:GetDragTarget()

	if IsValid(DragTarget) then
		local HasTarget, Refus = false, nil

		cam.Start2D()
			for _, ent in ipairs(Crochets()) do
				if ent == self then continue end

				local tpos = ent:GetPos()
				local dist = (tpos - boxOrigin):Length()
				if dist > IgnoreDistance then continue end

				local tscr = tpos:ToScreen()
				if not tscr.visible then continue end

				local tX, tY = tscr.x, tscr.y

				-- attelage d'époque : crochet d'un véhicule qui ne tirait pas cette pièce
				local ok, noms = true, nil
				local tracteur = ent:GetBase()
				if gun and IsValid(tracteur) and LBDH_Remorquage.Compatible then
					ok, noms = LBDH_Remorquage.Compatible(gun:GetClass(), tracteur:GetNW2String("lbdh_tracteur_nom"))
				end

				if dist < HookupDistance then
					if ok then HasTarget = true else Refus = noms or "aucun tracteur d'époque" end
				end

				surface.SetMaterial(circle)
				surface.SetDrawColor(0, 0, 0, 80)
				surface.DrawTexturedRect(tX - radius * 0.5 + 1, tY - radius * 0.5 + 1, radius, radius)

				if HasTarget then
					surface.SetDrawColor(0, 255, 0, 255)
				elseif not ok then
					surface.SetDrawColor(255, 0, 0, 255)
				else
					surface.SetDrawColor(Col.r, Col.g, Col.b, Col.a)
				end

				surface.DrawTexturedRect(tX - radius * 0.5, tY - radius * 0.5, radius, radius)

				if HasTarget then
					surface.DrawLine(X, Y, tX, tY)
					break
				end
			end

			local radiusB = 25 + math.cos(CurTime() * 10) * 2

			if HasTarget then
				surface.SetDrawColor(0, 255, 0, 255)
			else
				surface.SetDrawColor(255, 0, 0, 255)
			end

			DrawDiamond(X, Y, radiusB)
			surface.SetDrawColor(0, 0, 0, 80)
			DrawDiamond(X + 1, Y + 1, radiusB)

			if HasTarget then
				DrawText(X, Y + 35, "relâchez pour atteler", VERT)
			elseif Refus then
				DrawText(X, Y + 35, "pas fait pour ce véhicule", ROUGE)
				DrawText(X, Y + 53, "se tire avec : " .. Refus, BLANC)
			else
				DrawText(X, Y + 35, "déplacé par " .. DragTarget:Nick(), ROUGE)
			end
		cam.End2D()

		return
	end

	cam.Start2D()
		if HitPos then
			surface.SetDrawColor(255, 255, 255, 255)
			DrawText(X, Y + 20, "maintenez " .. Touche("+walk", "MARCHER") .. " pour déplacer", BLANC)
			if gun then DrawText(X, Y + 38, "maintenez " .. Touche("+use", "E") .. " pour déplier", GRIS) end
			SurAppui(self, ply, true)
		else
			surface.SetDrawColor(Col.r, Col.g, Col.b, Col.a)
		end

		DrawDiamond(X, Y, radius)
		surface.SetDrawColor(0, 0, 0, 80)
		DrawDiamond(X + 1, Y + 1, radius)
	cam.End2D()
end

local function Appliquer()
	local stocke = scripted_ents.GetStored(CLASSE)
	if not stocke or not stocke.t then return false end

	stocke.t.DrawInfo = DrawInfo
	stocke.t.DrawInfoCoupled = DrawInfoCoupled

	for _, ent in ipairs(ents.FindByClass(CLASSE)) do
		ent.DrawInfo = DrawInfo
		ent.DrawInfoCoupled = DrawInfoCoupled
	end

	return true
end

-- Les entités se déclarent après les autorun : au démarrage on attend
-- InitPostEntity, en rechargement à chaud la classe est déjà là. Le hook ne
-- rend rien : une valeur couperait les autres InitPostEntity.
if not Appliquer() then
	hook.Add("InitPostEntity", "lbdh_remorquage_textes", function() Appliquer() end)
end

-- ============================================================================
--  2 et 3. Indications à l'écran
-- ============================================================================

local function Cadre(x, y, w, h)
	draw.RoundedBox(4, x, y, w, h, FOND)
	surface.SetDrawColor(DORE.r, DORE.g, DORE.b, 255)
	surface.DrawOutlinedRect(x, y, w, h, 1)
end

local function Bandeau(texte, sousTexte, y)
	surface.SetFont("LBDH_Rem_Titre")
	local w1, h1 = surface.GetTextSize(texte)
	local w2, h2 = 0, 0
	if sousTexte then
		surface.SetFont("LBDH_Rem_Petit")
		w2, h2 = surface.GetTextSize(sousTexte)
	end

	local marge = math.Round(12 * echelle)
	local w = math.max(w1, w2) + marge * 2
	local h = h1 + (sousTexte and h2 + 4 or 0) + marge
	local x = ScrW() * 0.5 - w * 0.5

	Cadre(x, y, w, h)
	draw.SimpleText(texte, "LBDH_Rem_Titre", ScrW() * 0.5, y + marge * 0.5, DORE, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
	if sousTexte then
		draw.SimpleText(sousTexte, "LBDH_Rem_Petit", ScrW() * 0.5, y + marge * 0.5 + h1 + 4, TEXTE, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
	end

	return h
end

local function BarrePliage(ply)
	local t0 = ply:GetNW2Float("lbdh_pliage_t0", 0)
	if t0 <= 0 then return end

	local p = math.Clamp((CurTime() - t0) / DUREE_PLIAGE, 0, 1)
	local w, h = math.Round(320 * echelle), math.Round(10 * echelle)
	local x, y = ScrW() * 0.5 - w * 0.5, ScrH() * 0.62

	draw.SimpleText(ply:GetNW2Bool("lbdh_pliage_plier") and "PLIAGE DE LA PIÈCE" or "DÉPLIAGE DE LA PIÈCE",
		"LBDH_Rem_Petit", ScrW() * 0.5, y - 6, DORE, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
	Cadre(x - 2, y - 2, w + 4, h + 4)
	surface.SetDrawColor(DORE.r, DORE.g, DORE.b, 255)
	surface.DrawRect(x, y, w * p, h)
end

local function MiseEnBatterie(ply)
	for _, gun in ipairs(pieces) do
		if IsValid(gun) and gun:GetShooter() == ply then
			local reste = gun:GetNW2Float("lbdh_batterie", 0) - CurTime()
			if reste > 0 then
				Bandeau("MISE EN BATTERIE — " .. math.ceil(reste) .. " s", "La pièce se cale et se pointe avant de pouvoir tirer.", ScrH() * 0.7)
			end
			return
		end
	end
end

-- Pièce dépliée regardée (ou à moins de 180 u) : un losange sur chaque pied,
-- « maintenez E ici pour plier » ; blanc quand le regard est au bon endroit
-- (même règle que le serveur : à moins de 22 u d'un pied, à portée de main).
local RAYON_PIED, PORTEE = 22, 150

local function PieceRegardee(ply)
	local tr = ply:GetEyeTrace()
	local ent = tr.Entity
	if IsValid(ent) and tr.HitPos:Distance(ply:GetShootPos()) < 400 then
		local gun = ent.GetHull and ent or (ent.GetGredEMPBaseENT and ent:GetGredEMPBaseENT())
		if IsValid(gun) and gun:GetNW2Bool("lbdh_remorquable") then return gun end
	end

	local yeux, meilleure, dMin = ply:GetShootPos(), nil, 180
	for _, gun in ipairs(pieces) do
		local hull = IsValid(gun) and gun:GetHull()
		if IsValid(hull) then
			local d = hull:NearestPoint(yeux):Distance(yeux)
			if d < dMin then meilleure, dMin = gun, d end
		end
	end
	return meilleure
end

local function PiedsAPlier(ply)
	if ply:InVehicle() or not ply:Alive() or ply:GetNW2Float("lbdh_pliage_t0", 0) > 0 then return end

	local gun = PieceRegardee(ply)
	if not gun or not gun:GetNW2Bool("lbdh_pliable") or gun:GetNW2Int("lbdh_pliage") == 1 then return end
	if gun:GetNW2Float("lbdh_anim_t0", 0) > 0 or IsValid(gun:GetShooter()) then return end

	local hull = gun:GetHull()
	if not IsValid(hull) then return end

	local yeux, dir = ply:GetShootPos(), ply:GetAimVector()
	local pulsation = 1 + math.sin(CurTime() * 5) * 0.15
	local texteX, texteY, vise

	for i = 1, math.min(gun:GetNW2Int("lbdh_pieds", 0), 2) do
		local pos = hull:LocalToWorld(gun:GetNW2Vector("lbdh_pied" .. i)) + Vector(0, 0, 4)
		local scr = pos:ToScreen()

		if scr.visible then
			local v = pos - yeux
			local t = v:Dot(dir)
			local ici = t > 0 and t < PORTEE + 20 and (v - dir * t):Length() < RAYON_PIED

			if ici then
				vise = true
				surface.SetDrawColor(255, 255, 255, 255)
			else
				surface.SetDrawColor(DORE.r, DORE.g, DORE.b, 255)
			end
			DrawDiamond(scr.x, scr.y, (ici and 11 or 9) * pulsation)
			surface.SetDrawColor(0, 0, 0, 90)
			DrawDiamond(scr.x + 1, scr.y + 1, 9 * pulsation)

			if not texteX or ici then texteX, texteY = scr.x, scr.y end
		end
	end

	if texteX then
		local touche = Touche("+use", "E")
		if vise then
			DrawText(texteX, texteY + 24, "maintenez " .. touche .. " pour plier", BLANC)
		else
			DrawText(texteX, texteY + 24, "pied du canon : maintenez " .. touche .. " ici pour plier", DORE)
		end
	end
end

local function Conducteur(ply)
	local siege = ply:GetVehicle()
	if not IsValid(siege) then return end

	local veh = siege:GetParent()
	if not IsValid(veh) or not veh:GetNW2Bool("lbdh_tracteur") or not veh.GetDriver or veh:GetDriver() ~= ply then return end

	-- pièce déjà attelée à ce véhicule : rien à signaler (bandeau du haut
	-- retiré à sa demande le 09/10, « ça sert à rien »)
	for _, attelage in ipairs(attelages) do
		if IsValid(attelage) and attelage:GetTargetBase() == veh and PieceDe(attelage) then return end
	end

	-- sinon : pièces pliées libres à moins de 40 m
	local origine = veh:GetPos()
	for _, gun in ipairs(pieces) do
		if IsValid(gun) and EstPliee(gun) then
			local hull = gun:GetHull()
			local pos = IsValid(hull) and hull:GetPos() or gun:GetPos()
			local d = pos:Distance(origine)

			if d < 2100 then
				local libre = true
				for _, attelage in ipairs(attelages) do
					if IsValid(attelage) and PieceDe(attelage) == gun and IsValid(attelage:GetTargetBase()) then libre = false end
				end

				local scr = (pos + Vector(0, 0, 40)):ToScreen()
				if libre and scr.visible then
					surface.SetDrawColor(DORE.r, DORE.g, DORE.b, 255)
					DrawDiamond(scr.x, scr.y, 7)
					draw.SimpleText(NomPiece(gun) .. " · " .. math.Round(d * U_EN_M) .. " m", "LBDH_Rem_Petit", scr.x, scr.y + 12, DORE, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
				end
			end
		end
	end
end

-- Avant tout rendu de l'image (ombres comprises, calculées avant le dessin du
-- canon) : flèches posées à leur cycle du moment.
hook.Add("PreRender", "lbdh_remorquage_fleches", function()
	for _, gun in ipairs(pieces) do
		if IsValid(gun) and gun:GetNW2Bool("lbdh_pliable") then
			local hull = gun:GetHull()
			if IsValid(hull) then PoserFleches(hull, gun) end
		end
	end
end)

hook.Add("HUDPaint", "lbdh_remorquage", function()
	local ply = LocalPlayer()
	if not IsValid(ply) then return end

	Relire()
	PiedsAPlier(ply)
	BarrePliage(ply)
	MiseEnBatterie(ply)
	Conducteur(ply)
end)

-- Roues du bogie du Long Tom forge (04/11 soir) : le bogie est soudé à l'affût (sv_remorquage, FixerBogie) ; ses deux
-- essieux (os roue_av / roue_ar du modèle, bogie_os.py de la forge) tournent à l'image selon la vitesse.
local BOGIE_MDL = "models/lbdh/canons/long_tom_155/long_tom_155_roues.mdl"
local RAYON_BOGIE = 23
local bogies = {}

hook.Add("OnEntityCreated", "lbdh_remorquage_bogie", function(ent)
	timer.Simple(0.3, function()
		if IsValid(ent) and string.lower(ent:GetModel() or "") == BOGIE_MDL then bogies[ent] = { a = 0 } end
	end)
end)

-- angle de la roue autour de l'axe latéral, dans le repère de l'os
local function AngleRoue(b, a)
	if b.axe == "p" then return Angle(b.s * a, 0, 0) end
	if b.axe == "y" then return Angle(0, b.s * a, 0) end
	return Angle(0, 0, b.s * a)
end

hook.Add("Think", "lbdh_remorquage_bogie", function()
	if next(bogies) == nil then return end
	local dt = FrameTime()
	for ent, b in pairs(bogies) do
		if not IsValid(ent) then
			bogies[ent] = nil
		elseif not ent:IsDormant() then
			if not b.os then
				b.os = {}
				for _, n in ipairs({ "roue_av", "roue_ar" }) do
					local i = ent:LookupBone(n)
					if i then b.os[#b.os + 1] = i end
				end
				-- axe de l'os aligné sur la gauche du bogie ; rotation positive (main droite) autour de la gauche = rouler
				-- vers l'avant
				local m = b.os[1] and ent:GetBoneMatrix(b.os[1])
				local gauche = -ent:GetRight()
				b.axe, b.s = "p", 1
				if m then
					local dp, dr, dy = -m:GetRight():Dot(gauche), m:GetForward():Dot(gauche), m:GetUp():Dot(gauche)
					if math.abs(dr) > math.abs(dp) and math.abs(dr) > math.abs(dy) then b.axe, b.s = "r", dr > 0 and 1 or -1
					elseif math.abs(dy) > math.abs(dp) then b.axe, b.s = "y", dy > 0 and 1 or -1
					else b.s = dp > 0 and 1 or -1 end
				end
			end
			local v = ent:GetVelocity():Dot(ent:GetForward())
			if math.abs(v) > 1 then
				b.a = (b.a + math.deg(v * dt / RAYON_BOGIE)) % 360
				local ang = AngleRoue(b, b.a)
				for _, i in ipairs(b.os) do ent:ManipulateBoneAngles(i, ang) end
			end
		end
	end
end)


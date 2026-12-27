-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_80b4fa363196.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/opti_sunset_hud/lua/","sunset_hud/client/cl_hooks.lua",[=[
SHUD.bGPS = SHUD.bGPS or false
SHUD.sGPSName = SHUD.sGPSName or ""
SHUD.vecPosGPS = SHUD.vecPosGPS or nil

local angLerp = Angle()

-- SUNSET PERF 29/10/2026 : vie / armure / faim animees etaient 3 locales du fichier : un lua refresh
-- les remettait a 0 (barres qui se re-remplissent pendant ~1 s chez tous les joueurs). Gardees dans
-- SHUD ; au 1er refresh depuis l'ancien fichier, reprises dans les upvalues de son HUDPaint.
local tBarsLerp = SHUD._tBarsLerp
if not tBarsLerp then

	tBarsLerp = { 0, 0, 0 }

	local tPaint = hook.GetTable().HUDPaint
	local fOld = tPaint and tPaint["SHUD:HUDPaint"]
	if isfunction(fOld) and debug and isfunction(debug.getupvalue) then
		local tIndex = { iHealthLerp = 1, iArmorLerp = 2, iHungerLerp = 3 }
		for i = 1, 255 do
			local sName, v = debug.getupvalue(fOld, i)
			if sName == nil then break end
			if tIndex[sName] and isnumber(v) then tBarsLerp[tIndex[sName]] = v end
		end
	end

	SHUD._tBarsLerp = tBarsLerp

end
-- 4e valeur : surplus d'armure au-dessus de 100 (Kevlar 150). Ajoutee apres coup,
-- donc absente d'une table deja creee par l'ancien fichier.
tBarsLerp[4] = tBarsLerp[4] or 0

if IsValid(SHUD.vPanel) then
	SHUD.vPanel:Remove()
end

local sTimerName = "Sunset:HUD:RevalidMap"
timer.Create(sTimerName, 30, 0, function()
	if IsValid(SHUD.vPanel) then SHUD.vPanel:Remove() end 
end)

hook.Add("DrawChatIndicator", "SHUD:DrawChatIndicator", function()
	return true
end)

-- Called when the client is fully connected
local VoiceChatTexture = surface.GetTextureID("voice/icntlk_pl")

-- [OPTIM] Tout ce qui est constant par resolution est precalcule UNE fois
-- (polices, texte statique, geometrie complete du HUD, couleur du fond) au
-- lieu d'etre reconstruit ~30x par frame (RX/RY, CreateFont, format(),
-- ColorAlpha...). Recalcule seulement au changement de resolution.
local FONT_MED22, FONT_BOLD22, FONT_BOLD25, FONT_BOLD14
-- Surplus d'armure (101 a 200) dessine par-dessus la barre bleue, et texte du chiffre
-- reconstruit seulement quand la valeur change.
local colArmorBonus = Color(110, 200, 255, 235)
local iArmorTxt, sArmorTxt = -1, ""
-- SUNSET PERF 29/10/2026 : polices 3D2D (taille fixe) des noms et des portes, demandees ici au lieu
-- de 2 a 4 Sunset:Font3D2D (controles + format) par nom ou par porte a chaque image.
local FONT3D_BOLD100, FONT3D_MED80, FONT3D_BOLD85, FONT3D_MED55
local sMapHint = ""
local colHUDBg
local L = {}

local function SHUD_RebuildLayout()
	FONT_MED22  = Sunset:CreateFont("Medium", 22)
	FONT_BOLD22 = Sunset:CreateFont("Bold", 22)
	FONT_BOLD25 = Sunset:CreateFont("Bold", 25)
	FONT_BOLD14 = Sunset:CreateFont("Bold", 14)
	FONT3D_BOLD100 = Sunset:Font3D2D("Bold", 100)
	FONT3D_MED80   = Sunset:Font3D2D("Medium", 80)
	FONT3D_BOLD85  = Sunset:Font3D2D("Bold", 85)
	FONT3D_MED55   = Sunset:Font3D2D("Medium", 55)
	sMapHint = ("Appuyez sur '%s' pour ouvrir la carte"):format(input.GetKeyName(SHUD.Config.MapOpenKey):upper())
	colHUDBg = ColorAlpha(Sunset:GetColor("black_bg1"), 240)

	L.sizeW = Sunset:RX(SHUD.Config.SizeX)
	L.sizeH = Sunset:RY(SHUD.Config.SizeY)
	L.posX  = Sunset:RX(SHUD.Config.PosX)
	L.posY  = Sunset:RY(SHUD.Config.PosY)
	L.hudY  = L.posY + L.sizeH + Sunset:RY(5.5)
	L.hudH  = Sunset:RY(12)

	L.rx2_5, L.rx5 = Sunset:RX(2.5), Sunset:RX(5)
	L.halfW, L.quartW = L.sizeW / 2, L.sizeW / 4
	L.armorX  = L.posX + L.halfW
	L.armorTxtX = L.armorX + (L.quartW - L.rx2_5) / 2
	L.hudMidY   = L.hudY + L.hudH / 2
	L.hungerX = L.posX + L.halfW + L.quartW + L.rx2_5

	L.bgX, L.bgY = L.posX - L.rx5, L.hudY - Sunset:RY(5)
	L.bgW, L.bgH = L.sizeW + Sunset:RX(10), L.hudH + Sunset:RY(10)

	L.ticketsX, L.ticketsY = L.posX + Sunset:RX(3), L.posY + Sunset:RY(130)
	L.hungerTxtX = L.posX + L.sizeW + Sunset:RX(10)
	L.hungerTxtY = L.hudY + L.hudH - Sunset:RY(10)
	L.mapX = Sunset:RX(18)
	L.mapYMini, L.mapY = L.hudY - Sunset:RY(205), L.hudY - Sunset:RY(25)
	L.voiceX, L.voiceY = Sunset:RX(1800), Sunset:RY(650)
	L.voiceW, L.voiceH = Sunset:RX(80), Sunset:RY(80)
	L.gpsY1, L.gpsY2 = Sunset:RY(10), Sunset:RY(5)
	L.vehY1, L.vehY2 = Sunset:RY(35), Sunset:RY(55)

	-- SUNSET PERF 21/12/2026 : polices du bandeau « recherché » et des annonces demandées ici, avec les
	-- autres. Elles étaient créées au premier affichage, en pleine partie : chaque création vide les
	-- lettres déjà prêtes de toutes les polices (image longue). Mêmes noms et mêmes tailles.
	local fW, fI = SHUD.Config.WantedHUDScale or 1, SHUD.Config.InfosHUDScale or 1
	Sunset:CreateFont("Bold", math.Round(17 * fW))
	Sunset:CreateFont("Medium", math.Round(14 * fW))
	Sunset:CreateFont("Bold", math.Round(22 * fW))
	Sunset:CreateFont("Medium", math.Round(16 * fI))
	Sunset:CreateFont("Bold", math.Round(18 * fI))
	Sunset:CreateFont("Bold", math.Round(14 * fI))
end
SHUD_RebuildLayout()

hook.Add("OnScreenSizeChanged", "SHUD:RebuildLayout", function()
	Sunset.ScrW, Sunset.ScrH = ScrW(), ScrH()
	SHUD_RebuildLayout()
end)

hook.Add("HUDPaint", "SHUD:HUDPaint", function()

	local ply = LocalPlayer()
	if not IsValid(ply) then return end

	if ply:IsSpeaking() then

		surface.SetDrawColor(color_white)
		surface.SetTexture(VoiceChatTexture)
		surface.DrawTexturedRectRotated(L.voiceX, L.voiceY, L.voiceW, L.voiceH, math.sin(CurTime() * 2) * 10)

	end

	local iFoodDarkRP = ply:getDarkRPVar("Energy") or 100

	local iHealth = math.Remap(math.Clamp(ply:Health(), 0, 100), 0, 100, 0, L.halfW)
	local iArmorRaw = ply:Armor()
	local iArmor = math.Remap(math.Clamp(iArmorRaw, 0, 100), 0, 100, 0, L.quartW)
	local iArmorBonus = math.Remap(math.Clamp(iArmorRaw - 100, 0, 100), 0, 100, 0, L.quartW)
	local iHunger = math.Remap(math.Clamp(iFoodDarkRP, 0, 100), 0, 100, 0, L.quartW)

	-- SUNSET PERF 29/10/2026 : FrameTime() lu une fois (meme valeur pendant toute l'image)
	local fLerp = FrameTime() * 5
	local iHealthLerp = Lerp(fLerp, tBarsLerp[1], iHealth)
	local iArmorLerp = Lerp(fLerp, tBarsLerp[2], iArmor)
	local iHungerLerp = Lerp(fLerp, tBarsLerp[3], iHunger)
	local iArmorBonusLerp = Lerp(fLerp, tBarsLerp[4], iArmorBonus)
	tBarsLerp[1], tBarsLerp[2], tBarsLerp[3], tBarsLerp[4] = iHealthLerp, iArmorLerp, iHungerLerp, iArmorBonusLerp

	-- SUNSET 12/12/2026 : le joueur choisit son HUD dans le F6 (convar sunset_hud_style,
	-- voir la fin de cl_design.lua). Les nouveaux styles dessinent tout le bas gauche et le
	-- haut de l'ecran ; « Ancien » (5) garde le dessin d'origine ci-dessous, inchange.
	local St = SHUD.Style
	local iStyle = St and St.Get() or 5
	local bAncien = iStyle == 5

	if not bAncien then
		St.Dessiner(ply, iStyle, SHUD.Config.EnableInfosHUD and SF5Menu and SF5Menu.GlobalVars.bShowLocalHUD and true or false)
	end

	if bAncien then

	if not bShowMinimap then
		draw.RoundedBox(0, L.bgX, L.bgY, L.bgW, L.bgH, colHUDBg)
	end

	if SAdmin.Config.AdminRanks[ply:GetUserGroup()] then
		-- [OPTIM] L'ombre BSHADOWS (2 render targets + passes de flou CHAQUE
		-- frame) est remplacee par un texte decale : visuel quasi identique,
		-- cout ~nul.
		local sTickets = SAdmin:GetTicketsCount()
		draw.SimpleText(sTickets, FONT_BOLD22, L.ticketsX + 1, L.ticketsY + 2, color_black, 1, 1)
		draw.SimpleText(sTickets, FONT_BOLD22, L.ticketsX, L.ticketsY, Sunset:GetColor("red_bg1"), 1, 1)
	end

	surface.SetDrawColor(Sunset:GetColor("health_bg"))
	surface.DrawRect(L.posX, L.hudY, L.halfW - L.rx5, L.hudH)
	surface.SetDrawColor(Sunset:GetColor("health"))
	surface.DrawRect(L.posX, L.hudY, iHealthLerp - L.rx5, L.hudH)

	surface.SetDrawColor(Sunset:GetColor("armor_bg"))
	surface.DrawRect(L.armorX, L.hudY, L.quartW - L.rx2_5, L.hudH)
	surface.SetDrawColor(Sunset:GetColor("armor"))
	surface.DrawRect(L.armorX, L.hudY, iArmorLerp - L.rx2_5, L.hudH)
	if iArmorBonusLerp >= 1 then
		surface.SetDrawColor(colArmorBonus)
		surface.DrawRect(L.armorX, L.hudY, math.min(iArmorBonusLerp, L.quartW - L.rx2_5), L.hudH)
	end
	if iArmorRaw > 0 then
		if iArmorRaw ~= iArmorTxt then iArmorTxt, sArmorTxt = iArmorRaw, tostring(iArmorRaw) end
		draw.SimpleText(sArmorTxt, FONT_BOLD14, L.armorTxtX + 1, L.hudMidY + 1, color_black, 1, 1)
		draw.SimpleText(sArmorTxt, FONT_BOLD14, L.armorTxtX, L.hudMidY, color_white, 1, 1)
	end

	surface.SetDrawColor(Sunset:GetColor("hunger_bg"))
	surface.DrawRect(L.hungerX, L.hudY, L.quartW - L.rx2_5, L.hudH)
	surface.SetDrawColor(Sunset:GetColor("hunger"))
	surface.DrawRect(L.hungerX, L.hudY, iHungerLerp - L.rx2_5, L.hudH)

	if iFoodDarkRP < 25 then
		draw.SimpleText((iFoodDarkRP == 0 and "Vous mourrez de faim" or "Vous avez faim"), FONT_MED22, L.hungerTxtX, L.hungerTxtY, Sunset:GetColor("red_bg1"), 0, 1)
	end
	draw.SimpleText(sMapHint, FONT_MED22, L.mapX, (bShowMinimap and L.mapYMini or L.mapY), color_white, 0, 1)
	
	if SHUD.Config.EnableInfosHUD and (SF5Menu and SF5Menu.GlobalVars.bShowLocalHUD) then
		-- Panneau d'infos refait en Lua (logo serveur + Nom RP + Métier + Argent
		-- + grade), style f4menu. Dessin centralisé dans cl_design.lua.
		SHUD:DrawInfosHUD(ply)
	end

	end -- bAncien

	if SHUD.Config.EnableWantedHUD then
		-- Avis de recherche : etoiles + motif + temps restant (cl_design.lua)
		SHUD:DrawWantedHUD(ply)
	end

	-- SUNSET PERF 29/10/2026 : en vehicule ce texte n'est jamais affiche : la trace de l'image
	-- (GetEyeTrace, ~1,5 Ko de tables et de Vector) n'est plus demandee pour rien.
	if not ply:InVehicle() then

		local eEnt = ply:GetEyeTrace().Entity
		local sOwner = ""

		if IsValid(eEnt) and eEnt:IsVehicle() and ply:GetPos():DistToSqr(eEnt:GetPos()) <= 350 ^ 2 then

			local pOwner = eEnt:getDoorOwner()
			if IsValid(pOwner) then
				-- Tenue BAC : proprietaire sans le grade police (opti_gms_police_rank)
				sOwner = pOwner.JBR_NomAffiche and pOwner:JBR_NomAffiche() or pOwner:Nick()
			else
				sOwner = "Personne"
			end

			draw.SimpleText(("Achetable: %s"):format((sOwner ~= "Personne" and "NON" or "OUI")), FONT_MED22, Sunset.ScrW/2, Sunset.ScrH/2 + L.vehY1, color_white, 1, 1)
			draw.SimpleText(("Propriétaire: %s"):format(sOwner), FONT_MED22, Sunset.ScrW/2, Sunset.ScrH/2 + L.vehY2, color_white, 1, 1)

		end

	end

	if SHUD.bGPS and isvector(SHUD.vecPosGPS) then
		
		local tScr = SHUD.vecPosGPS:ToScreen()
		local x, y = tScr.x, tScr.y
		local iDistance = ply:GetPos():DistToSqr(SHUD.vecPosGPS)

		if iDistance < 500 ^ 2 then
			SHUD.bGPS = false
			return notification.AddLegacy("Vous êtes arrivé à destination !", NOTIFY_GENERIC, 5)
		end

		draw.SimpleText(Sunset:ConvertMeters(iDistance), FONT_MED22, x, y - L.gpsY1, color_white, 0, 0)
		draw.SimpleText(SHUD.sGPSName, FONT_BOLD25, x, y + L.gpsY2, color_white, 0, 0)

	end

end)

-- Nom RP au-dessus de la tete. Avant c'etait dans PostPlayerDraw (passe opaque) :
-- le texte 3D2D n'ecrit pas la profondeur, donc tout prop dessine APRES le joueur
-- repeignait par-dessus, meme s'il etait DERRIERE lui (ex : le gros prop du spawn).
-- On dessine maintenant dans la passe translucide, apres tous les objets : un mur
-- ou un prop DEVANT le joueur cache toujours le nom (pas de wallhack).
-- SUNSET PERF 28/10/2026 : 171 Ko/s de dechets a la capture joueur du 28/10. Pour chaque nom
-- dessine : 4 Vector (position), EyeAngles + Angle (le meme pour tous les joueurs de l'image) et
-- 1 a 2 Color (ColorAlpha). Position calculee dans un Vector reutilise (haut * 20 + tir = tir +
-- haut * 20 au flottant pres), angle calcule une fois par image, couleur reutilisee avec les
-- memes valeurs que ColorAlpha (Color() plafonne a 255). Rendu identique.
local vecOverhead = Vector(0, 0, 0)
local angOverhead = Angle(0, 0, 0)
local bAngOverhead = false        -- angOverhead calcule pour l'image en cours
local colOverhead = Color(255, 255, 255, 255)

-- = ColorAlpha(c, a), sans table neuve : le resultat est lu tout de suite par le dessin
local function SHUD_Alpha(col, c, a)
	col.r, col.g, col.b, col.a = math.min(tonumber(c.r), 255), math.min(tonumber(c.g), 255), math.min(tonumber(c.b), 255), math.min(tonumber(a), 255)
	return col
end

-- SUNSET PERF 29/10/2026 : ~90 joueurs a la capture du 28/10 : 258 Ko/s, 0,126 ms par image. Le fondu
-- de chaque joueur etait lu et ecrit sur le joueur (p.iLerp) : chaque acces passe par le __index Lua
-- des joueurs (2 recherches + GetTable en C) ou par __newindex, 2 a 8 fois par joueur et par image.
-- Il est garde dans une table a cles faibles, rangee dans SHUD pour survivre au lua refresh (au 1er
-- refresh depuis l'ancien fichier, repris de p.iLerp). Le reste des dechets est le GetPos() de chaque
-- joueur visible, indispensable au fondu : un Vector par joueur et par image.
local tNameLerp = SHUD._tNameLerp
if not tNameLerp then
	tNameLerp = setmetatable({}, { __mode = "k" })
	SHUD._tNameLerp = tNameLerp
end

-- Largeur du nom (icones VIP / licence) par joueur : mesuree seulement quand le nom change (police fixe)
local tNameW = setmetatable({}, { __mode = "k" })

-- SUNSET PERF 21/12/2026 : point de vue de l'image (camera), lu une fois : un nom situe derriere elle
-- n'est plus dessine. Marge de 128 unites : un nom fait ~40 unites de large de chaque cote.
local ex, ey, ez, fx, fy, fz = 0, 0, 0, 0, 0, 0

local function SHUD_DrawPlayerOverhead(p, ply, iLerp)

	local vecPos = vecOverhead
	vecPos:Set(p:GetUp())
	vecPos:Mul(20)
	vecPos:Add(p:GetShootPos())
	if (vecPos.x - ex) * fx + (vecPos.y - ey) * fy + (vecPos.z - ez) * fz < -128 then return end
	if not bAngOverhead then
		angOverhead:SetUnpacked(0, ply:EyeAngles().y - 90, 90)
		bAngOverhead = true
	end
	local angPos = angOverhead

	-- Skin BAC porte : nom sans le grade police (opti_gms_police_rank, JBR_GradeMasque)
	local sNom = (p.JBR_GradeMasque and p:JBR_GradeMasque()) and p:JBR_NomSansGrade() or p:Nick()

	cam.Start3D2D(vecPos, angPos, 0.05)

		if SHUD.Config.Enable3DName then
			draw.SimpleText(sNom, FONT3D_BOLD100, 0, 0, SHUD_Alpha(colOverhead, color_white, iLerp), 1, 1)
		end

		if SHUD.Config.Enable3DSpeaking and p:IsSpeaking() then
			draw.SimpleText("est entrain de parler...", FONT3D_MED80, 0, 80, SHUD_Alpha(colOverhead, color_white, iLerp), 1, 1)
		elseif SHUD.Config.Enable3DWritting and p:IsTyping() then
			draw.SimpleText("est entrain de d'écrire...", FONT3D_MED80, 0, 80, SHUD_Alpha(colOverhead, color_white, iLerp), 1, 1)
		end
	
		-- Icones de part et d'autre du nom RP : VIP a gauche, licence d'arme a droite.
		-- (L'icone de staff au-dessus de la tete a ete retiree volontairement.)
		-- VIP à part du grade SAM (addon sunseteasy_vip, 14/12/2026)
		local bIsVIP = SHUD.Config.EnableVIPStar and (SunsetVIP and SunsetVIP.Dans(p, SHUD.Config.RanksVIPs) or SHUD.Config.RanksVIPs[p:GetUserGroup()])
		local bHasLicense = (SHUD.Config.EnableLicenseWeapon and p:getDarkRPVar("HasGunlicense"))

		if bIsVIP or bHasLicense then

			-- Largeur du nom pour poser les icones juste a cote, quelle que soit sa longueur
			surface.SetFont(FONT3D_BOLD100)
			local tW = tNameW[p]
			if not tW then
				tW = {}
				tNameW[p] = tW
			end
			if tW.sNom ~= sNom then
				tW.sNom, tW.iW = sNom, surface.GetTextSize(sNom)
			end
			local iNameW = tW.iW

			local iIcon = 80
			local iSideX = iNameW / 2 + 20 + iIcon / 2

			if bIsVIP then
				local mIcon = SHUD:GetMaterial(SHUD.Config.ImgurLinks["hud_vip"])
				if mIcon then
					surface.SetDrawColor(SHUD_Alpha(colOverhead, Sunset:GetColor("yellow_bg1"), iLerp))
					surface.SetMaterial(mIcon)
					surface.DrawTexturedRectRotated(-iSideX, 0, iIcon, iIcon, 0)
				end
			end

			if bHasLicense then
				local mIcon = SHUD:GetMaterial(SHUD.Config.ImgurLinks["hud_license"])
				if mIcon then
					surface.SetDrawColor(SHUD_Alpha(colOverhead, color_white, iLerp))
					surface.SetMaterial(mIcon)
					surface.DrawTexturedRectRotated(iSideX, 0, iIcon, iIcon, 0)
				end
			end

		end

		-- Niveau de recherche, juste au-dessus du nom. Memes etoiles que le bandeau :
		-- dessin centralise dans cl_design.
		if SHUD.Config.EnableWantedStars3D then
			local fStars = SHUD:GetWantedStars(p)

			if fStars > 0 then
				SHUD:DrawWantedStars(0, -110, 26, 12, fStars, iLerp)
			end
		end

	cam.End3D2D()

end

-- SUNSET PERF 21/12/2026 : capture du 21/12 (114 joueurs) : 0,161 ms par image et 115 Ko/s, presque tout
-- pour lire la position de joueurs a l'autre bout de la carte. La liste des joueurs a moins de 600 unites
-- (les noms s'affichent a 250) est refaite 10 fois par seconde ; le reste ne regarde qu'elle a chaque
-- image. Fondu inchange : un joueur sorti de la liste repart de zero, son nom etait deja eteint.
local tNomsProches, nNomsProches, fNomsProchain = {}, 0, 0
local NOMS_RAYON = 600 * 600

local function SHUD_NomsProches(vecLocal)
	local n = 0
	for _, p in player.Iterator() do
		if IsValid(p) then
			if not p:IsDormant() and vecLocal:DistToSqr(p:GetPos()) <= NOMS_RAYON then
				n = n + 1
				tNomsProches[n] = p
			elseif tNameLerp[p] then
				tNameLerp[p] = 0
			end
		end
	end
	for i = nNomsProches, n + 1, -1 do tNomsProches[i] = nil end
	nNomsProches = n
end

hook.Add("PostDrawTranslucentRenderables", "SHUD:DrawPlayerNames", function(bDrawingDepth, bDrawingSkybox)

	if bDrawingDepth or bDrawingSkybox then return end

	local ply = LocalPlayer()
	if not IsValid(ply) then return end

	if SF5Menu and not SF5Menu.GlobalVars.bShowPlayerHUD then return end
	if SAdmin and ply:IsInAdminMod() then return end

	local vecLocal = ply:GetPos()

	local fNow = RealTime()
	if fNow >= fNomsProchain then
		fNomsProchain = fNow + 0.1
		SHUD_NomsProches(vecLocal)
	end
	if nNomsProches == 0 then return end

	-- Son propre nom seulement en 3e personne (comme PostPlayerDraw avant)
	local bDrawLocal = ply:ShouldDrawLocalPlayer()
	bAngOverhead = false

	-- SUNSET PERF 29/10/2026 : valeurs de l'image lues une fois, et non pour chaque joueur
	local fLerp = FrameTime() * 5
	local iDist3D = SHUD.Config.Distance3D
	local iDistDraw = iDist3D + 100

	local vecEye, vecFwd = EyePos(), EyeVector()
	ex, ey, ez, fx, fy, fz = vecEye.x, vecEye.y, vecEye.z, vecFwd.x, vecFwd.y, vecFwd.z

	for i = 1, nNomsProches do

		local p = tNomsProches[i]

		if not IsValid(p) or not p:Alive() or p:IsDormant() then continue end
		if p == ply and not bDrawLocal then continue end

		-- Distance calculée une seule fois (au lieu de 2x dans l'original)
		local iDist = vecLocal:DistToSqr(p:GetPos())

		-- iLerp conservé pour tous (calcul trivial) -> fondu identique à l'original
		local iLerp = tNameLerp[p]
		if iLerp == nil then iLerp = p.iLerp or 0 end
		iLerp = Lerp(fLerp, iLerp, iDist <= iDist3D and 255 or 0)
		tNameLerp[p] = iLerp

		-- Early-out AVANT la partie coûteuse (cam.Start3D2D, draws...)
		if not (iDist > iDistDraw) and not p:GetNoDraw() then
			SHUD_DrawPlayerOverhead(p, ply, iLerp)
		end

	end

end)

-- Paint the door HUD on the player's screen
local iMaxDist = 350 ^ 2
local iDoorsCalcCooldown = 0
local tDoorsCalcCache = {}

-- SUNSET PERF 29/10/2026 : 218 Ko/s a la capture joueur du 28/10 (~90 joueurs). SHUD:GetDoorPos
-- recreait ~20 Vector/Angle par porte et par image, et draw.DrawText un iterateur gmatch par texte.
-- Meme calcul que GetDoorPos (cl_functions.lua), dans le meme ordre -> memes flottants :
--  - ce qui ne depend que de la porte (OBB, classe) : calcule une fois, refait si le modele ou
--    l'echelle changent ;
--  - le passage au monde (angle, centre, position du texte) : garde tant que la porte n'a ni bouge
--    ni tourne (GetPos / GetAngles identiques), refait des qu'elle s'ouvre ou se ferme ;
--  - le cote ou le texte s'affiche depend du joueur : teste a chaque image comme avant.
-- Reste par porte et par image : GetPos + GetAngles (1 Vector + 1 Angle).
local tDoorGeo = setmetatable({}, { __mode = "k" })
local iDoorsRefresh = 0
local vecDoorUp20 = Vector(0, 0, 20) -- = vecCache de cl_functions.lua
local vecDoorDiff = Vector(0, 0, 0)

local function SHUD_DoorPos(e, vecShoot)

	local g = tDoorGeo[e]
	local sMdl, fScale = e:GetModel(), e:GetModelScale()

	if not g or g.sMdl ~= sMdl or g.fScale ~= fScale then

		g = g or { iSeen = iDoorsRefresh }
		tDoorGeo[e] = g
		g.sMdl, g.fScale = sMdl, fScale

		local vecDim = e:OBBMaxs() - e:OBBMins()
		local vecCenter = e:OBBCenter()
		local iMin, iKey

		for i = 1, 3 do
			if not iMin or vecDim[i] <= iMin then
				iKey = i
				iMin = vecDim[i]
			end
		end

		local vecNorm = Vector()
		vecNorm[iKey] = 1
		local angRot = Angle(0, vecNorm:Angle().y + 90, 90)
		local vecPos

		if e:GetClass() == "prop_door_rotating" then
			vecPos = Vector(vecCenter.x, vecCenter.y, 15) + angRot:Up() * (iMin / 6)
		else
			vecPos = vecCenter + vecDoorUp20 + angRot:Up() * ((iMin * .5) - 0.1)
		end

		g.vecLocal, g.angLocal = vecPos, angRot

		-- Texte vu de l'autre cote (iDot < 0 dans GetDoorPos)
		local angRotF = Angle(angRot)
		angRotF:RotateAroundAxis(angRotF:Right(), 180)
		g.vecLocalF = vecPos - (2 * vecPos * -angRotF:Up())
		g.angLocalF = angRotF

		g.px = nil -- passage au monde a refaire

	end

	local vecEnt, angEnt = e:GetPos(), e:GetAngles()

	if g.px ~= vecEnt.x or g.py ~= vecEnt.y or g.pz ~= vecEnt.z or g.ap ~= angEnt.p or g.ay ~= angEnt.y or g.ar ~= angEnt.r then
		g.px, g.py, g.pz, g.ap, g.ay, g.ar = vecEnt.x, vecEnt.y, vecEnt.z, angEnt.p, angEnt.y, angEnt.r
		g.angWorld = e:LocalToWorldAngles(g.angLocal)
		g.vecUp = g.angWorld:Up()
		g.vecCenter = e:WorldSpaceCenter()
		g.vecStart, g.vecStartF, g.angWorldF = nil, nil, nil
	end

	-- = angRotNew:Up():Dot(LocalPlayer():GetShootPos() - eDoor:WorldSpaceCenter())
	vecDoorDiff:Set(vecShoot)
	vecDoorDiff:Sub(g.vecCenter)

	if g.vecUp:Dot(vecDoorDiff) < 0 then
		if not g.vecStartF then
			g.angWorldF = e:LocalToWorldAngles(g.angLocalF)
			g.vecStartF = e:LocalToWorld(g.vecLocalF) + g.angWorldF:Up()
		end
		return g.vecStartF, g.angWorldF
	end

	if not g.vecStart then
		g.vecStart = e:LocalToWorld(g.vecLocal) + g.vecUp
	end
	return g.vecStart, g.angWorld

end

-- = draw.DrawText(s, sFont, 0, y, color_white, 1) : un texte sans \n ni \t y est dessine par un seul
-- draw.SimpleText avec ces memes arguments (et un texte vide ne fait que choisir la police).
local function SHUD_DoorText(s, bSimple, sFont, y)
	if not bSimple then
		draw.DrawText(s, sFont, 0, y, color_white, 1)
	elseif s ~= "" then
		draw.SimpleText(s, sFont, 0, y, color_white, 1)
	else
		surface.SetFont(sFont)
	end
end

hook.Add("PostDrawTranslucentRenderables", "SHUD:PostDrawTranslucentRenderables", function(bDrawingDepth, bDrawingSkybox)

	-- SUNSET PERF 24/09/2026 : ce hook est aussi appele pour la passe de la skybox 3D ; les
	-- textes des portes y etaient dessines une 2e fois pour rien.
	if bDrawingDepth or bDrawingSkybox then return end

	if iDoorsCalcCooldown < CurTime() then

		-- SUNSET PERF 29/10/2026 : liste et entrees reutilisees (avant : 1 table neuve + 1 par porte)
		local n = 0
		iDoorsRefresh = iDoorsRefresh + 1

		local vecLocal = LocalPlayer():GetPos()
		-- SUNSET PERF 24/09/2026 : FindByClass("*door*") parcourait TOUTES les entites avec un
		-- joker ; recherche spatiale a la place. Les memes filtres (classe de porte + distance
		-- de l'origine <= 350) sont gardes juste en dessous.
		local tDoors = ents.FindInSphere(vecLocal, 350)

		for i, e in ipairs(tDoors) do

			if not IsValid(e) or not Sunset:IsEntDoor(e) then continue end
			-- Porte cachée (les anciennes portes du cinéma sous le casino) : pas de panneau
			if e:GetNoDraw() or hook.Run("SunsetHUD.PorteCachee", e) then continue end
			if vecLocal:DistToSqr(e:GetPos()) > iMaxDist then continue end

			-- On met aussi en cache le titre/desc (accès DarkRP coûteux) : ils ne
			-- changent quasi jamais, inutile de les recalculer à chaque frame.
			n = n + 1
			local t = tDoorsCalcCache[n]
			if not t then
				t = {}
				tDoorsCalcCache[n] = t
			end

			t.ent = e
			t.title = SHUD:GetTitleDoor(e)
			t.desc = SHUD:GetDescDoor(e)
			t.bTitle = isstring(t.title) and not t.title:find("[\n\t]")
			t.bDesc = isstring(t.desc) and not t.desc:find("[\n\t]")

			local g = tDoorGeo[e]
			if g then g.iSeen = iDoorsRefresh end

		end

		for i = #tDoorsCalcCache, n + 1, -1 do
			tDoorsCalcCache[i] = nil
		end

		-- Geometrie gardee seulement pour les portes encore listees
		for e, g in pairs(tDoorGeo) do
			if g.iSeen ~= iDoorsRefresh then tDoorGeo[e] = nil end
		end

		iDoorsCalcCooldown = CurTime() + .5

	end

	if #tDoorsCalcCache == 0 then return end

	local iSin = math.sin(CurTime()) * 50
	local vecShoot
	local vecEye, vecFwd = EyePos(), EyeVector()

    -- Find all the doors and draw the HUD
    for i, t in ipairs(tDoorsCalcCache) do

        local e = t.ent
        if not IsValid(e) then continue end

        vecShoot = vecShoot or LocalPlayer():GetShootPos()
        local vecStart, angPos = SHUD_DoorPos(e, vecShoot)

        -- SUNSET PERF 22/12/2026 : porte nettement derriere la camera, texte jamais visible
        if (vecStart.x - vecEye.x) * vecFwd.x + (vecStart.y - vecEye.y) * vecFwd.y + (vecStart.z - vecEye.z) * vecFwd.z < -128 then continue end

        cam.Start3D2D(vecStart, angPos, 0.05)

            SHUD_DoorText(t.title, t.bTitle, FONT3D_BOLD85, iSin)
            SHUD_DoorText(t.desc, t.bDesc, FONT3D_MED55, 80 + iSin)

        cam.End3D2D()

    end

end)

-- Remove the health and name of a player
hook.Add("HUDDrawTargetID", "SHUD:HUDDrawTargetID", function()
	return false
end)

-- Open a map menu when pressing a key
hook.Add("PlayerButtonDown", "SHUD:PlayerButtonDown", function(pPlayer, iButton)

	if not IsValid(pPlayer) then return end
	if not IsFirstTimePredicted() then return end

	if iButton == SHUD.Config.MapOpenKey then

		if IsValid(SHUD.vMenu) then

			SHUD.vMenu:Remove()
			SHUD.vMenu = nil

		else
			SHUD:OpenMinimapMenu()
		end

	end

end)

-- Hide default HUD
hook.Add("HUDShouldDraw", "SHUD:HUDShouldDraw", function(sName)

	if Sunset.Constants["sHUDElements"][sName] then
		return false
	end

end)

-- ===========================================================================
-- Rappel des touches (12/12/2026) : « F1 Boutique   F4 Métiers   F6 Menu perso »
-- en haut à gauche, sans fond, centré sur la hauteur de la barre d'infos.
--   Réglage du F6 (Options › Affichage), convar sunset_rappel_touches :
--   0 auto, 1 complet, 2 touches seules, 3 caché.
--   Auto : complet pendant 2 minutes après la connexion, puis touches seules.
--   Reste complet pour un joueur qui a moins de 5 h de jeu (temps de jeu SAM).
--   Caché tant qu'un menu ou le chat est ouvert, quand on vise, quand on est
--   mort et quand le HUD est coupé dans le F6.
--   Les touches sont lues dans la config des menus : si l'une change, le texte suit.
-- ===========================================================================
local cvRappel = CreateClientConVar("sunset_rappel_touches", "0", true, false,
	"Rappel des touches F1, F4, F6 en haut à gauche (0 auto, 1 complet, 2 touches seules, 3 caché)", 0, 3)

local RAPPEL_COMPLET_S = 120        -- durée du mode complet après la connexion (auto)
local RAPPEL_NOUVEAU_S = 5 * 3600   -- en dessous, toujours complet (auto)

local function RappelNomTouche(iKey, sDefaut)
	local s = isnumber(iKey) and input.GetKeyName(iKey)
	return (isstring(s) and s ~= "") and s:upper() or sDefaut
end

local tRappel = {
	{ sLabel = "Boutique", bAccent = true, fcKey = function()
		return RappelNomTouche(SBuy and SBuy.Config and SBuy.Config.KeyOpenMenu, "F1")
	end },
	{ sLabel = "Métiers", fcKey = function()
		local s = input.LookupBinding("gm_showspare2")
		return (isstring(s) and s ~= "") and s:upper() or "F4"
	end },
	{ sLabel = "Menu perso", fcKey = function()
		return RappelNomTouche(SF5Menu and SF5Menu.Config and SF5Menu.Config.ButtonMenu, "F6")
	end },
}

-- Gardés dans SHUD : un lua refresh ne relance pas les 2 minutes
SHUD._fRappelDebut = SHUD._fRappelDebut or RealTime()

local R = { fAlpha = 0, fLbl = 1, fNext = 0 }
local colKeyBg     = Color(20, 22, 28, 180)
local colKeyBord   = Color(255, 255, 255, 60)
local colKeyTxt    = Color(255, 255, 255, 255)
local colAccBg     = Color(255, 154, 46, 255)
local colAccBord   = Color(255, 192, 122, 255)
local colAccTxt    = Color(26, 16, 0, 255)
local colOmbre     = Color(0, 0, 0, 110)
local colLbl       = Color(255, 255, 255, 230)
local colLblOmbre  = Color(0, 0, 0, 200)
local bRappelChat  = false

hook.Add("StartChat", "SHUD:RappelTouches", function() bRappelChat = true end)
hook.Add("FinishChat", "SHUD:RappelTouches", function() bRappelChat = false end)

-- Mesures (résolution) et noms des touches, refaits toutes les 5 s au plus
local function RappelLayout()
	local sw, sh = Sunset.ScrW, Sunset.ScrH
	if R.sw == sw and R.sh == sh and RealTime() < R.fNext then return end
	R.sw, R.sh, R.fNext = sw, sh, RealTime() + 5

	local fScale = SHUD.Config.InfosHUDScale or 1
	R.cy      = Sunset:RY(SHUD.Config.InfosHUDPosY or 14) + Sunset:RY(34 * fScale) / 2
	R.x       = Sunset:RX(25)
	R.keyH    = math.Round(Sunset:RY(28))
	R.keyPad  = Sunset:RX(8)
	R.rad     = math.max(3, math.Round(Sunset:RY(5)))
	R.bord    = math.max(1, math.Round(Sunset:RY(1)))
	R.bordBas = math.max(2, math.Round(Sunset:RY(3)))
	R.gapLbl  = Sunset:RX(10)
	R.gapMax  = Sunset:RX(24)
	R.gapMin  = Sunset:RX(8)
	R.fontKey = Sunset:CreateFont("Bold", 13)
	R.fontLbl = Sunset:CreateFont("Bold", 16)

	for _, t in ipairs(tRappel) do
		t.sKey = t.fcKey()
		surface.SetFont(R.fontKey)
		t.wKey = math.max(R.keyH, surface.GetTextSize(t.sKey) + R.keyPad * 2)
		surface.SetFont(R.fontLbl)
		t.wLbl = surface.GetTextSize(t.sLabel)
	end
end

-- Auto : complet au début et pour les nouveaux, sinon touches seules
local function RappelComplet(ply)
	local i = cvRappel:GetInt()
	if i == 1 then return true end
	if i == 2 then return false end
	if RealTime() - SHUD._fRappelDebut < RAPPEL_COMPLET_S then return true end

	if not R.fNouveauNext or RealTime() > R.fNouveauNext then
		R.fNouveauNext = RealTime() + 30
		if ply.sam_get_nwvar and ply.sam_get_play_time then
			-- Temps SAM pas encore reçu : on garde le mode complet
			if (ply:sam_get_nwvar("join_time", 0) or 0) == 0 then
				R.bNouveau = true
			else
				R.bNouveau = ply:sam_get_play_time() < RAPPEL_NOUVEAU_S
			end
		else
			R.bNouveau = false
		end
	end
	return R.bNouveau
end

local function RappelVise(ply)
	local wep = ply:GetActiveWeapon()
	return IsValid(wep) and isfunction(wep.GetIronSights) and wep:GetIronSights() and true or false
end

hook.Add("HUDPaint", "SHUD:RappelTouches", function()

	local ply = LocalPlayer()
	if not IsValid(ply) then return end

	local iMode = cvRappel:GetInt()
	local bCache = iMode == 3 or bRappelChat or not ply:Alive()
		or not (SF5Menu and SF5Menu.GlobalVars and SF5Menu.GlobalVars.bShowLocalHUD ~= false)
		or vgui.CursorVisible() or IsValid(Sunset.vGTAMenu) or RappelVise(ply)

	-- Garde sa place en haut à gauche même caché un instant (chat, visée) : la radio, les cartes
	-- de famille et les notifications se rangent dessous sans sauter (Sunset.Epure.Pile).
	if iMode ~= 3 and Sunset.Epure and (SF5Menu and SF5Menu.GlobalVars and SF5Menu.GlobalVars.bShowLocalHUD ~= false) then
		-- hauteur = du haut de la pile (U(17)) au bas des touches : juste aussi en 4:3, où RY et U diffèrent
		local iBas = R.cy and math.Round(R.cy + R.keyH / 2)
		Sunset.Epure.Pile("hg", "touches", 1, iBas and math.max(0, iBas - Sunset.Epure.U(17)) or math.Round(Sunset:RY(28)))
	end

	local ft = FrameTime()
	R.fAlpha = Lerp(math.min(ft * 8, 1), R.fAlpha, bCache and 0 or 1)
	R.fLbl = Lerp(math.min(ft * 4, 1), R.fLbl, RappelComplet(ply) and 1 or 0)
	if R.fAlpha < 0.01 then return end

	RappelLayout()

	local fLbl = R.fLbl
	local cy, keyH = R.cy, R.keyH
	local y = math.Round(cy - keyH / 2)
	local x = R.x
	local gap = R.gapMin + (R.gapMax - R.gapMin) * fLbl
	colLbl.a = 230 * fLbl
	colLblOmbre.a = 200 * fLbl

	surface.SetAlphaMultiplier(R.fAlpha)

	for _, t in ipairs(tRappel) do
		local w = t.wKey
		local bAcc = t.bAccent

		draw.RoundedBox(R.rad, x, y + R.bord, w, keyH, colOmbre)
		draw.RoundedBox(R.rad, x, y, w, keyH, bAcc and colAccBord or colKeyBord)
		draw.RoundedBox(R.rad, x + R.bord, y + R.bord, w - R.bord * 2, keyH - R.bord - R.bordBas, bAcc and colAccBg or colKeyBg)
		draw.SimpleText(t.sKey, R.fontKey, x + w / 2, y + (keyH - R.bordBas + R.bord) / 2, bAcc and colAccTxt or colKeyTxt, 1, 1)
		x = x + w

		if fLbl > 0.02 then
			local lx = x + R.gapLbl
			draw.SimpleText(t.sLabel, R.fontLbl, lx + 1, cy + 1, colLblOmbre, 0, 1)
			draw.SimpleText(t.sLabel, R.fontLbl, lx, cy, colLbl, 0, 1)
		end
		x = x + (R.gapLbl + t.wLbl) * fLbl + gap
	end

	surface.SetAlphaMultiplier(1)

end)
]=])
A("addons/opti_sunset_hud/lua/","sunset_hud/client/cl_interfaces.lua",[=[
-- Open the minimap menu
function SHUD:OpenMinimapMenu()
    
    if IsValid(self.vMenu) then
        self.vMenu:Remove()
    end

    local vFrame = vgui.Create("DFrame")
    vFrame:SetSize(Sunset:RX(1225), Sunset:RY(850))
    vFrame:Center()
    vFrame:SetTitle("")
    vFrame:SetDraggable(false)
    vFrame:ShowCloseButton(false)
    vFrame:MakePopup()
    vFrame:SetAlpha(0)
    function vFrame:Paint(w, h)

        draw.RoundedBox(8, 0, 0, w, h, Sunset:GetColor("blue_bg1"))
        draw.RoundedBoxEx(8, 0, 0, w, Sunset:RY(45), Sunset:GetColor("blue_bg2"), true, true, false, false)

        draw.SimpleText("Sunset - Map de la ville", Sunset:CreateFont("Medium", 22), Sunset:RX(15), Sunset:RY(22), color_white, 0, 1)

    end

    vFrame:AlphaTo(255, 0.3, 0)
    self.vMenu = vFrame

    local vMap = vgui.Create("MinimapPanel", vFrame)
    vMap:SetSize(Sunset:RX(985), Sunset:RY(785))
    vMap:SetPos(Sunset:RX(10), Sunset:RY(55))
    vMap:SetDrawLocal(true)
    function vMap:PaintOver(w, h)

        surface.SetDrawColor(color_black)
        surface.DrawOutlinedRect(0, 0, w, h)

    end

    local vList = vgui.Create("DScrollPanel", vFrame)
    vList:Dock(FILL)
    vList:DockMargin(Sunset:RX(1000), Sunset:RY(25), Sunset:RX(5), 0)
    vList:GetVBar():SetWide(0)

    for i, t in ipairs(SHUD.Config.BlipsMap) do

        local vBlip = vgui.Create("DButton", vList)
        vBlip:Dock(TOP)
        vBlip:DockMargin(0, 0, 0, Sunset:RY(10))
        vBlip:SetTall(Sunset:RY(45))
        vBlip:SetText("")
        function vBlip:Paint(w, h)

            local mIcon = SHUD:GetMaterial(t.mIcon)
            if mIcon then
                surface.SetDrawColor(t.cColor or color_white)
                surface.SetMaterial(mIcon)
                surface.DrawTexturedRect(Sunset:RX(10), Sunset:RY(12), Sunset:RX(25), Sunset:RY(25))
            end

            draw.SimpleText(t.sName, Sunset:CreateFont("Medium", 22), Sunset:RX(45), Sunset:RY(22), (self:IsHovered() and color_white or Sunset:GetColor("gray_bg1")), 0, 1)

        end
        function vBlip:DoClick()

            if SHUD.bGPS and SHUD.sGPSName == t.sName then
                SHUD.bGPS = false
                return notification.AddLegacy("Vous avez arrêté le GPS", NOTIFY_GENERIC, 5)
            end

            if SHUD.bGPS then
                SHUD.sGPSName = t.sName
                SHUD.vecPosGPS = t.vecPos
                return notification.AddLegacy("Vous avez changé de destination", NOTIFY_GENERIC, 5)
            end

            SHUD.bGPS = true
            SHUD.sGPSName = t.sName
            SHUD.vecPosGPS = t.vecPos

            notification.AddLegacy(("Vous avez lancé le GPS pour le point %s"):format(t.sName), NOTIFY_GENERIC, 5)

        end

    end

    local vClose = vgui.Create("DButton", vFrame)
    vClose:SetSize(Sunset:RX(45), Sunset:RY(45))
    vClose:SetPos(vFrame:GetWide() - Sunset:RX(50), 0)
    vClose:SetText("")
    function vClose:Paint(w, h)
        draw.SimpleText("✕", Sunset:CreateFont("Medium", 28), w / 2, h / 2, color_white, 1, 1)
    end
    function vClose:DoClick()
        vFrame:AlphaTo(0, 0.3, 0, function() vFrame:Remove() end)
    end

end]=])
A("addons/opti_sunset_hud/lua/","sunset_hud/client/cl_munitions.lua",[=[
-- Compteur de munitions de l'arme en main, en bas a droite (facon CS2).
-- SUNSET 29/10/2026 : le compteur du jeu (CHudAmmo / CHudSecondaryAmmo) est masque par
-- Sunset.Constants["sHUDElements"] : les joueurs n'avaient plus aucun affichage des balles.
-- Chargeur en gros, reserve a cote ; rien pour les armes sans munitions (cles, mains,
-- physgun, outils...). 3 chiffres au plus : le pack munitions permanentes donne 99999.
-- Cout : les textes et leur taille ne sont recalcules que quand l'arme, le chargeur ou la
-- reserve change ; la mise en page seulement au changement de resolution.

local MAX_AFFICHE = 999

local FONT_CHARGEUR, FONT_RESERVE
local colFond, colTexte, colBas, colVide, colReserve
local L = {}
local C = {}

local function SHUD_MunitionsLayout()
	L.sw, L.sh = Sunset.ScrW, Sunset.ScrH
	FONT_CHARGEUR = Sunset:CreateFont("Bold", 46)
	FONT_RESERVE = Sunset:CreateFont("Medium", 24)
	colFond = ColorAlpha(Sunset:GetColor("black_bg1"), 240)
	colTexte = Sunset:GetColor("white")
	colBas = Sunset:GetColor("orange_bg1")
	colVide = Sunset:GetColor("red_bg3")
	colReserve = Color(190, 190, 190)

	L.margeX, L.margeY = Sunset:RX(20), Sunset:RY(20)
	L.padX, L.padY = Sunset:RX(16), Sunset:RY(6)
	L.ecart = Sunset:RX(8)

	surface.SetFont(FONT_CHARGEUR)
	local _, hGros = surface.GetTextSize("0")
	surface.SetFont(FONT_RESERVE)
	local _, hPetit = surface.GetTextSize("0")
	L.hGros, L.hPetit = hGros, hPetit
	L.h = hGros + L.padY * 2
	L.y = L.sh - L.margeY - L.h
	-- reserve posee sur la ligne de base du chargeur
	L.yPetit = L.y + L.padY + hGros - hPetit - Sunset:RY(5)

	C.wep = nil -- textes a refaire avec les nouvelles polices
end

local function chiffres(n)
	return tostring(math.min(n, MAX_AFFICHE))
end

hook.Add("HUDPaint", "SHUD:Munitions", function()

	local ply = LocalPlayer()
	if not IsValid(ply) or not ply:Alive() then return end
	if ply:InVehicle() and not ply:GetAllowWeaponsInVehicle() then return end

	local wep = ply:GetActiveWeapon()
	if not IsValid(wep) then return end

	local iClip = wep:Clip1()
	local iType = wep:GetPrimaryAmmoType()
	if iClip < 0 and iType < 0 then return end

	local iReserve = iType >= 0 and ply:GetAmmoCount(iType) or -1

	-- SUNSET 12/12/2026 : styles du HUD choisis dans le F6 (fin de cl_design.lua).
	-- « Ancien » (5) garde la boite d'origine ci-dessous.
	local St = SHUD.Style
	local iStyle = St and St.Get() or 5
	if iStyle ~= 5 then
		St.Munitions(ply, wep, iClip, iReserve, iStyle)
		return
	end

	if L.sw ~= Sunset.ScrW or L.sh ~= Sunset.ScrH then SHUD_MunitionsLayout() end

	if C.wep ~= wep or C.clip ~= iClip or C.reserve ~= iReserve then

		C.wep, C.clip, C.reserve = wep, iClip, iReserve

		-- Avec chargeur : "30" + "/ 90". Sans chargeur (grenades...) : la reserve en gros.
		if iClip >= 0 then
			C.sGros = chiffres(iClip)
			C.sPetit = iReserve >= 0 and ("/ " .. chiffres(iReserve)) or nil
			local iMax = wep:GetMaxClip1()
			C.col = (iClip == 0 and colVide) or ((iMax > 0 and iClip <= iMax * 0.25) and colBas) or colTexte
		else
			C.sGros = chiffres(iReserve)
			C.sPetit = nil
			C.col = iReserve == 0 and colVide or colTexte
		end

		surface.SetFont(FONT_CHARGEUR)
		local wGros = surface.GetTextSize(C.sGros)
		local wPetit = 0
		if C.sPetit then
			surface.SetFont(FONT_RESERVE)
			wPetit = surface.GetTextSize(C.sPetit) + L.ecart
		end

		C.w = L.padX * 2 + wGros + wPetit
		C.x = L.sw - L.margeX - C.w
		C.xGros = C.x + L.padX
		C.xPetit = C.xGros + wGros + L.ecart

	end

	-- SUNSET 10/12/2026 : la barre des rerolls (sunseteasy_ameliorations) prend le bas, la boite monte au-dessus
	local dy = SunsetAmelio and SunsetAmelio.HUDDecalage and SunsetAmelio.HUDDecalage(wep) or 0

	-- SUNSET 11/12/2026 : position de la boite, lue par le badge SAFEZONE (opti_gms_zone) pour se poser au-dessus
	local P = SunsetHUDMunitions
	if not P then P = {} SunsetHUDMunitions = P end
	P.frame, P.haut, P.droite = FrameNumber(), L.y - dy, C.x + C.w

	draw.RoundedBox(6, C.x, L.y - dy, C.w, L.h, colFond)
	draw.SimpleText(C.sGros, FONT_CHARGEUR, C.xGros, L.y + L.padY - dy, C.col, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	if C.sPetit then
		draw.SimpleText(C.sPetit, FONT_RESERVE, C.xPetit, L.yPetit - dy, colReserve, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end

	-- SUNSET 10/12/2026 : compteur d'eliminations de l'arme (s'il est achete), a gauche de la boite
	if SunsetAmelio and SunsetAmelio.HUDCompteur then SunsetAmelio.HUDCompteur(wep, C.x, L.y - dy, L.h) end

end)
]=])
A("addons/opti_sunset_hud/lua/","sunset_hud/client/cl_vgui.lua",[=[
local PANEL = {}

-- Initialize our panel
function PANEL:Init()
    
    self:SetSize(Sunset:RX(1000), Sunset:RY(1000))

    self.iMapRatioX, self.iMapRatioY = SHUD:GetRatio(self:GetSize())
    self.iPosX, self.iPosY = 0, 0
    self.bDrawLocal = false
    self.bDrawBlips = true
    self.cMapColor = color_white
    self.iHeightLevel = 0
    self.mMapImage = Material("icon16/world.png")

    WasiedImgur:GetMaterial(SHUD.Config.ImgurLinks["hud_minimap_top"], function(mIcon)
        self.mMapImage = mIcon
    end)

end

-- Override the map image we should use
function PANEL:SetMapImage(mMaterial)
    self.mMapImage = mMaterial
end

-- Get the height level of the map
function PANEL:GetLevelHeight()
    return self.iHeightLevel or 0
end

-- Set the height level of the map
function PANEL:SetLevelHeight(iHeight)

    if self:GetLevelHeight() ~= iHeight then

        self.iHeightLevel = math.Clamp(iHeight, 0, 1)

        if self.iHeightLevel == 0 then
            WasiedImgur:GetMaterial(SHUD.Config.ImgurLinks["hud_minimap_top"], function(mIcon)
                self:SetMapImage(mIcon)
            end)
        else
            WasiedImgur:GetMaterial(SHUD.Config.ImgurLinks["hud_minimap_bottom"], function(mIcon)
                self:SetMapImage(mIcon)
            end)
        end

    end

end

-- Recalculate ratio when the panel size changes
function PANEL:OnSizeChanged(w, h)
    self.iMapRatioX, self.iMapRatioY = SHUD:GetRatio(self:GetSize())
end

-- Should we draw the local player
function PANEL:SetDrawLocal(b)
    self.bDrawLocal = b
end

-- Should we draw the blips
function PANEL:SetDrawBlips(b)
    self.bDrawBlips = b
end

-- Set the map alpha
function PANEL:SetMapAlpha(iAlpha)
    self.cMapColor = ColorAlpha(color_white, iAlpha)
end

-- Calculate the height level depending on the local player position
function PANEL:CalculateHeightLevel()

    if not IsValid(LocalPlayer()) then return end

    if (self.iHeightCalculateTime or 0) > CurTime() then return end
    self.iHeightCalculateTime = CurTime() + 1

    local vecPos = LocalPlayer():GetPos()

    if vecPos.z <= SHUD.Config.BreakPosZ then
        self:SetLevelHeight(0)
    else
        self:SetLevelHeight(1)
    end

end

-- Paint the panel
function PANEL:Paint(w, h)

    local ply = LocalPlayer()
    local vec2DPos = SHUD:Convert3DTo2D(self.iMapRatioX, self.iMapRatioY, ply:GetPos())
    local x, y = w / 2 + vec2DPos.x, h / 2 - vec2DPos.y
    local angPlayer = Angle(0, ply:EyeAngles().y - 45)

    self:CalculateHeightLevel()

	if ply:InVehicle() then

		local eVeh = ply:GetVehicle()
		if IsValid(eVeh) then
			angPlayer = Angle(0, eVeh:GetAngles().y + 45)
		end

	end

    self.iPosX = vec2DPos.x
    self.iPosY = vec2DPos.y

    surface.SetDrawColor(self.cMapColor)
    surface.SetMaterial(self.mMapImage)
    surface.DrawTexturedRect(0, 0, w, h)


    if self.bDrawBlips then
        
        for i, t in ipairs(SHUD.Config.BlipsMap) do
            
            local vec2DPos = SHUD:Convert3DTo2D(self.iMapRatioX, self.iMapRatioY, t.vecPos)
            local x, y = w / 2 + vec2DPos.x, h / 2 - vec2DPos.y
            
            if t.iLevelMap == self:GetLevelHeight() then

                local mIcon = SHUD:GetMaterial(t.mIcon)
                if mIcon then
                    surface.SetDrawColor(t.cColor or color_white)
                    surface.SetMaterial(mIcon)
                    surface.DrawTexturedRectRotated(x, y, Sunset:RX(t.iSize), Sunset:RY(t.iSize), (IsValid(SHUD.vMenu) and 0 or angPlayer.y - 45))
                end

            end
    
        end

    end 

    if self.bDrawLocal then

        local mIcon = SHUD:GetMaterial(SHUD.Config.ImgurLinks["hud_cursor"])
        if mIcon then
            surface.SetDrawColor(color_white)
            surface.SetMaterial(mIcon)
            surface.DrawTexturedRectRotated(x, y, Sunset:RX(24), Sunset:RY(24), angPlayer.y)
        end

    end

end

derma.DefineControl("MinimapPanel", "Minimap Panel", PANEL, "DPanel")]=])
A("addons/opti_sunset_hud/lua/","sunset_hud/sh_config.lua",[=[
SHUD = SHUD or {}
SHUD.Config = SHUD.Config or {}

-- Cursor image
SHUD.Config.CursorImage = Material("mkprod_minimap/cursor.png")

-- Z position of the break point (where the floor is changing)
SHUD.Config.BreakPosZ = 10000

-- Key to open the map menu
SHUD.Config.MapOpenKey = KEY_M

-- Show the real name of a player on a door
SHUD.Config.ShowDoorOwner = true

-- Distance to see the text on a door
SHUD.Config.DoorTextDistance = 300

-- Minimap position on the screen
SHUD.Config.PosX = 20
SHUD.Config.PosY = 870

-- Minimap size on the screen
SHUD.Config.SizeX = 280
SHUD.Config.SizeY = 176

-- Zoom on the map
SHUD.Config.Zoom = 1

-- Offsets configurations (do not touch if you don't know what you are doing)
SHUD.Config.OffsetX = -50
SHUD.Config.OffsetY = -50

-- Enable the Informations HUD
SHUD.Config.EnableInfosHUD = true

-- Avis de recherche facon GTA (etoiles + motif + compte a rebours), affiche au
-- joueur recherche par la police, sous la barre d'infos.
SHUD.Config.EnableWantedHUD = true

-- Position verticale (sur une base 1080p) et echelle du bandeau
SHUD.Config.WantedHUDPosY = 80
SHUD.Config.WantedHUDScale = 1.5

-- Duree d'une recherche, en secondes. DOIT correspondre a GM.Config.wantedtime
-- (darkrpmodification/lua/darkrp_config/settings.lua) : c'est elle qui sert de
-- reference pour vider les etoiles au fil du temps.
SHUD.Config.WantedHUDDuration = 300

-- Etoiles de recherche au-dessus de la tete des joueurs, avec les autres icones
SHUD.Config.EnableWantedStars3D = true

SHUD.Config.WantedHUDTitle = "RECHERCHÉ PAR LA POLICE"
SHUD.Config.WantedHUDNoReason = "Motif non precise"

-- Barre d'infos : marge depuis le haut de l'écran (la barre est centrée en X)
SHUD.Config.InfosHUDPosY = 14

-- Facteur d'échelle de la barre d'infos (hauteur, texte, icônes, marges).
-- 1 = taille d'origine, 1.5 = +50 %. La barre reste auto-centrée.
SHUD.Config.InfosHUDScale = 1.5

-- Contenu de l'annonce "boutique" (call to action), diffusée automatiquement
-- toutes les demie-heures pile (cf. server/sv_announce.lua).
-- Le texte est codé ici (Lua) -> les accents s'affichent correctement.
SHUD.Config.BoutiqueAnnounce = {
    title  = "DÉCOUVRE NOTRE BOUTIQUE",
    url    = "sunsetgames.fr/boutique-easyrp",
    key    = "F1",
    offers = "Armes Perm / Voitures / VIP / Caisse / etc.",
}

-- Hauteur du logo affiché dans le coin haut-droite
SHUD.Config.LogoHeight = 200

-- Recadrage (crop) vertical du logo en fraction (0 = rien, 0.25 = 25% retirés).
-- Le PNG du logo a du vide en haut/bas : on le coupe pour coller le logo en haut.
SHUD.Config.LogoCropTop    = 0.22
SHUD.Config.LogoCropBottom = 0.22

-- Marge depuis le haut de l'écran pour le logo
SHUD.Config.LogoTopY = 6

-- (InfosHUDPosX / InfosHUDSize ne sont plus utilisés : la barre est auto-centrée)
SHUD.Config.InfosHUDPosX = 1590
SHUD.Config.InfosHUDSize = 300

-- Color of the sidebar
SHUD.Config.SidebarColor = Color(10, 167, 214)

-- Logo du serveur affiché en haut du panneau d'infos (le même que le menu F4).
-- On reprend automatiquement celui du F4 s'il est dispo, sinon URL par défaut.
SHUD.Config.LogoImgur = (SF4 and SF4.Config and SF4.Config.LogoImgur) or "https://i.imgur.com/o0W9WLl.png"

-- Libellés "jolis" des grades affichés dans le chip du panneau d'infos.
-- Les grades absents de cette table affichent GradeDefaultLabel.
SHUD.Config.GradeLabels = {
    -- Staff (usergroups SAM)
    ["superadmin"]       = "Fondateur",
    ["responsablestaff"] = "Responsable Staff",
    ["adminsnr"]         = "Admin Senior",
    ["admin"]            = "Admin",
    ["adminjnr"]         = "Admin Junior",
    ["chefmodo"]         = "Chef Modérateur",
    ["supermodo"]        = "Super Modérateur",
    ["modosnr"]          = "Modérateur Senior",
    ["modo"]             = "Modérateur",
    ["modojnr"]          = "Modérateur Junior",
    ["modostg"]          = "Modérateur Stagiaire",
    -- VIP
    ["vipor"]            = "VIP Or",
    ["vipdiamond"]       = "VIP Diamant",
    ["viplegendary"]     = "VIP Légendaire",
}
SHUD.Config.GradeDefaultLabel = "Joueur"

-- Enable the 3D Name
SHUD.Config.Enable3DName = true

-- Enable the 3D Speaking
SHUD.Config.Enable3DSpeaking = true

-- Enable the 3D Writing 
SHUD.Config.Enable3DWritting = true

-- Enable the VIP Star
-- Icone VIP, a gauche du nom RP
SHUD.Config.EnableVIPStar = true

-- Icone de staff au-dessus de la tete : retiree du plaque-nom, ce reglage n'a plus
-- d'effet (RanksAdmin sert toujours a l'accent du panneau d'infos).
SHUD.Config.EnableAdminIcon = false

-- Enable the Weapon License
-- Icone de licence d'arme, a droite du nom RP. Desactivee le 24/09/2026 : le permis
-- se montre avec la carte "Permis de port d'arme" (addon sunseteasy_ppa).
SHUD.Config.EnableLicenseWeapon = false

-- Ranks VIPs on the server (étoile VIP au-dessus de la tête + accent panneau)
SHUD.Config.RanksVIPs = {
    ["vipor"] = true,
    ["vipdiamond"] = true,
    ["viplegendary"] = true,
}

-- Ranks Admin/Staff on the server (icône admin au-dessus de la tête + accent panneau)
SHUD.Config.RanksAdmin = {
    ["superadmin"]       = true, -- owner, au-dessus du staff
    ["responsablestaff"] = true,
    ["adminsnr"]         = true,
    ["admin"]            = true,
    ["adminjnr"]         = true,
    ["chefmodo"]         = true,
    ["supermodo"]        = true,
    ["modosnr"]          = true,
    ["modo"]             = true,
    ["modojnr"]          = true,
    ["modostg"]          = true,
}

-- Distance between the localPlayer and the Player
SHUD.Config.Distance3D = 250 ^ 2

-- Imgurs Link config
SHUD.Config.ImgurLinks = {

    ["hud_cursor"] = "https://i.imgur.com/IlIz9K4.png",
    ["hud_minimap_bottom"] = "https://i.imgur.com/7lHyl15.png",
    ["hud_minimap_top"] = "https://i.imgur.com/7lHyl15.png",

    ["hud_identity"] = "https://i.imgur.com/IeSVVTD.png",
    ["hud_money"] = "https://i.imgur.com/rJ4clv6.png",
    ["hud_bank"] = "https://i.imgur.com/nM2UHLR.png",
    ["hud_license"] = "https://i.imgur.com/0UUTRkl.png",
    ["hud_vip"] = "https://i.imgur.com/Mfkvdb9.png",
    ["hud_admin"] = "https://i.imgur.com/Nta6OYC.png"
}

-- Blips config on the map
SHUD.Config.BlipsMap = {
    {
        sName = "Mairie",
        iLevelMap = 0, -- 1 = Top map | 0 = Bottom map
        mIcon = "https://i.imgur.com/98LcE76.png",
        cColor = color_white,
        iSize = 30,
        vecPos = Vector(-4638.644531, -5857.780762, 128.031250)
    },
    {
        sName = "Poste de Police",
        iLevelMap = 0, -- 1 = Top map | 0 = Bottom map
        mIcon = "https://i.imgur.com/k2p45vm.png",
        cColor = color_white,
        iSize = 30,
        vecPos = Vector(-8962.947266, -5860.008789, 72.031250)
    },
    {
        sName = "Concessionaire",
        iLevelMap = 0, -- 1 = Top map | 0 = Bottom map
        mIcon = "https://i.imgur.com/ebp5W6B.png",
        cColor = color_white,
        iSize = 30,
        vecPos = Vector(-4100.107422, -1145.566528, 64.031250)
    },
    {
        sName = "Mécanicien",
        iLevelMap = 0, -- 1 = Top map | 0 = Bottom map
        mIcon = "https://i.imgur.com/1LfDCor.png",
        cColor = color_white,
        iSize = 30,
        vecPos = Vector(-7045.132324, 88.420685, 72.031250)
    },
    {
        sName = "Banque",
        iLevelMap = 0, -- 1 = Top map | 0 = Bottom map
        mIcon = "https://i.imgur.com/ccsLv1y.png",
        cColor = color_white,
        iSize = 30,
        vecPos = Vector(-2964.724854, -2966.097412, 96.028336)
    },
    {
        sName = "Hopital",
        iLevelMap = 0, -- 1 = Top map | 0 = Bottom map
        mIcon = "https://i.imgur.com/ofHSvLc.png",
        cColor = color_white,
        iSize = 30,
        vecPos = Vector(-478.639832, -5860.395996, 128.031250)
    },
    {
        sName = "Restaurant",
        iLevelMap = 0, -- 1 = Top map | 0 = Bottom map
        mIcon = "https://i.imgur.com/9yi38zR.png",
        cColor = color_white,
        iSize = 30,
        vecPos = Vector(603.076294, 2215.909424, 608.031250)
    },
}]=])
A("addons/opti_sunset_jailsys/lua/","sunset_jail/client/cl_hooks.lua",[=[
--[[
    SunsetEasyRP - Jail System V2
    Client Hooks & UI - Version Complete avec Cookie Clicker
]]--

local blur = Material("pp/blurscreen")
local matGradientDown = Material("gui/gradient_down")

-- Materials du cookie clicker
local matBigCoin = Material("afk/cookie_cliker.png", "noclamp smooth")
local matSoundOn = Material("afk/son.png", "noclamp smooth")
local matSoundOff = Material("afk/nosound.png", "noclamp smooth")
local matBill = Material("afk/euro.png", "noclamp smooth")

-- Couleurs
local colors = {
    bg_deep = Color(15, 17, 22, 250),
    money_accent = Color(0, 255, 200),
    money_bg_grad = Color(0, 100, 80, 50),
    jail_accent = Color(255, 80, 80),
    jail_bg_grad = Color(100, 30, 30, 50),
    clicker_accent = Color(255, 100, 150),
    btn_upgrade_bg = Color(30, 30, 40),
    btn_upgrade_afford = Color(50, 200, 50),
    btn_upgrade_poor = Color(200, 50, 50),
    btn_levelup_bg = Color(100, 50, 200),
    text_main = Color(255, 255, 255),
    text_dim = Color(150, 160, 170),
    timer_color = Color(200, 220, 255),
    leaderboard_bg = Color(25, 25, 30, 200),
    leaderboard_rank1 = Color(255, 215, 0),
    leaderboard_rank2 = Color(192, 192, 192),
    leaderboard_rank3 = Color(205, 127, 50),
    ufo_body = Color(0, 255, 255),
    ufo_laser = Color(255, 255, 255)
}

-- Fonts
surface.CreateFont("SJail_BigTitle", { font = "Montserrat", size = 32, weight = 900, antialias = true })
surface.CreateFont("SJail_Val", { font = "Montserrat", size = 42, weight = 800, antialias = true })
surface.CreateFont("SJail_Timer", { font = "Roboto", size = 22, weight = 700, antialias = true })
surface.CreateFont("SJail_Label", { font = "Roboto", size = 18, weight = 500, antialias = true })
surface.CreateFont("SJail_Counter", { font = "Montserrat", size = 64, weight = 900, antialias = true })
surface.CreateFont("SJail_Upgrade", { font = "Roboto", size = 14, weight = 700, antialias = true })
surface.CreateFont("SJail_Leaderboard_Title", { font = "Montserrat", size = 24, weight = 800, antialias = true })
surface.CreateFont("SJail_Leaderboard_Entry", { font = "Roboto", size = 18, weight = 600, antialias = true })

-- Couts des niveaux
local levelCosts = {
    [1] = 100000,
    [2] = 500000,
    [3] = 1000000,
    [4] = 5000000
}

-- Variables
local clickData = {
    count = 0,
    currency = 0,
    multiplier = 1,
    autoRate = 0,
    level = 1,
    lastAutoTick = CurTime(),
    costMulti = 50,
    costAuto = 100,
    nextMoneyTime = 0
}

local leaderboardData = {}
local jailScreenOpen = false
local jailScreenPanel = nil

-- SUNSET PERF 24/09/2026 : vrai quand l'ecran jail (plein ecran, fond opaque a 98 %) est
-- affiche en entier : le monde 3D n'a alors pas besoin d'etre rendu dessous.
local function IsJailScreenCovering()
    return IsValid(jailScreenPanel) and jailScreenPanel:IsVisible() and jailScreenPanel:GetAlpha() >= 255
end
local clickParticles = {}
local laserBeams = {}
local fallingItems = {}
local fireworkParticles = {}

-- Fonctions utilitaires
local function DrawBlur(panel, amount)
    local x, y = panel:LocalToScreen(0, 0)
    local scrW, scrH = ScrW(), ScrH()
    surface.SetDrawColor(255, 255, 255)
    surface.SetMaterial(blur)
    -- Optimisation : une seule passe de blur au lieu de 3 (l'ecran jail est
    -- affiche en permanence pour les joueurs jail = gain FPS constant).
    blur:SetFloat("$blur", amount or 6)
    blur:Recompute()
    render.UpdateScreenEffectTexture()
    surface.DrawTexturedRect(x * -1, y * -1, scrW, scrH)
end

-- Deserialisation manuelle du leaderboard (cf. SendLeaderboard serveur).
-- Remplace net.ReadTable (lourd) par une lecture typee.
local function ReadLeaderboard()
    local out = {}
    local count = net.ReadUInt(4)
    for i = 1, count do
        local nick = net.ReadString()
        local score = net.ReadUInt(32)
        local sid64 = net.ReadString()
        out[i] = { nick = nick, score = score, sid64 = (sid64 ~= "" and sid64) or nil }
    end
    return out
end

local function FormatNumber(n)
    n = math.floor(n)
    local formatted = tostring(n)
    local k
    while true do
        formatted, k = string.gsub(formatted, "^(-?%d+)(%d%d%d)", '%1 %2')
        if k == 0 then break end
    end
    return formatted
end

local function SpawnClickParticle(x, y, amount)
    table.insert(clickParticles, {
        x = x, y = y,
        amount = amount,
        alpha = 255,
        speedX = math.random(-50, 50)
    })
end

local function SpawnFallingItem(pnlW, pnlH)
    table.insert(fallingItems, {
        x = math.random(pnlW * 0.2, pnlW * 0.8),
        y = -50,
        w = 50, h = 50,
        speed = math.random(200, 400),
        rot = math.random(0, 360),
        rotSpeed = math.random(-100, 100),
        targetY = pnlH + 50,
        col = colors.money_accent
    })
end

local function SpawnFireworksBurst(x, y, intensity, specialColors)
    local baseColors = {Color(255, 50, 50), Color(50, 255, 50), Color(50, 50, 255), Color(255, 255, 0), Color(0, 255, 255), Color(255, 0, 255)}
    local useColors = specialColors or baseColors
    
    for i = 1, intensity do
        local angle = math.rad(math.random(0, 360))
        local speed = math.random(100, 500)
        local life = math.Rand(1.5, 3.0)
        
        table.insert(fireworkParticles, {
            x = x, y = y,
            vx = math.cos(angle) * speed,
            vy = math.sin(angle) * speed,
            life = life, maxLife = life,
            col = useColors[math.random(#useColors)],
            size = math.random(4, 10),
            gravity = math.random(100, 300)
        })
    end
end

-- Reception des donnees serveur
net.Receive("SJail:SyncData", function()
    local oldScore = clickData.count or 0
    
    clickData.currency = net.ReadUInt(32)
    clickData.multiplier = net.ReadUInt(16)
    clickData.autoRate = net.ReadUInt(16)
    clickData.count = net.ReadUInt(32)
    clickData.level = net.ReadUInt(4) or 1
    clickData.nextMoneyTime = net.ReadFloat()
    
    clickData.costMulti = math.floor(50 * (1.4 ^ (clickData.multiplier - 1)))
    clickData.costAuto = math.floor(100 * (1.4 ^ clickData.autoRate))
    
    SJail:DebugPrint("[SJail Client] Sync recu - Currency: " .. clickData.currency .. " Multi: " .. clickData.multiplier .. " Auto: " .. clickData.autoRate)
    
    -- Milestones avec feux d'artifice
    local newScore = clickData.count
    local scrW, scrH = ScrW(), ScrH()
    
    local milestoneColors = {
        [1000] = {Color(200, 200, 200), Color(100, 100, 255)},
        [10000] = {Color(255, 215, 0), Color(255, 100, 0)},
        [100000] = {Color(255, 100, 255), Color(100, 50, 200)},
        [1000000] = {Color(0, 255, 255), Color(255, 255, 255), Color(255, 215, 0)}
    }
    
    for milestone, mcolors in pairs(milestoneColors) do
        if oldScore < milestone and newScore >= milestone then
            local intensity = math.Clamp(math.log10(milestone) * 30, 50, 200)
            SpawnFireworksBurst(scrW/2, scrH/3, intensity, mcolors)
            surface.PlaySound("garrysmod/save_load1.wav")
        end
    end
end)

net.Receive("SJail:UpdateLeaderboard", function()
    leaderboardData = ReadLeaderboard()
end)

net.Receive("SJail:LevelUpSuccess", function()
    local isMaxLevel = net.ReadBool()
    local scrW, scrH = ScrW(), ScrH()
    
    if isMaxLevel then
        SpawnFireworksBurst(scrW/2, scrH/2, 300, {Color(255, 0, 0), Color(255, 255, 255), Color(0, 0, 255)})
        SpawnFireworksBurst(scrW/2 - 200, scrH/2 + 100, 200, {Color(255, 215, 0)})
        SpawnFireworksBurst(scrW/2 + 200, scrH/2 + 100, 200, {Color(255, 215, 0)})
        surface.PlaySound("garrysmod/content_downloaded.wav")
    else
        SpawnFireworksBurst(scrW/2, scrH/2, 150, {Color(100, 255, 100), Color(255, 255, 0)})
        surface.PlaySound("garrysmod/save_load3.wav")
    end
end)

net.Receive("SJail:MoneyGenerated", function()
    local amount = net.ReadUInt(32)
    surface.PlaySound("garrysmod/save_load1.wav")
end)

-- =====================================================
-- MENU ADMIN (!sjail)
-- =====================================================
net.Receive("SJail:OpenMenu", function()
    net.Start("SJail:GetPlayerList")
    net.SendToServer()
end)

net.Receive("SJail:SendPlayerList", function()
    local players = net.ReadTable()

    local w, h = 700, 560

    -- Mise en page : header (40) + barre d'onglets (36) + zone de contenu
    local headerH = 40
    local tabY = 48
    local tabH = 36
    local contentY = tabY + tabH + 6
    local contentH = h - contentY - 10

    local frame = vgui.Create("DFrame")
    frame:SetSize(w, h)
    frame:Center()
    frame:SetTitle("")
    frame:SetDraggable(true)
    frame:MakePopup()
    frame:ShowCloseButton(false)

    local selectedPlayer = nil
    local currentTab = "online"

    frame.Paint = function(s, pw, ph)
        DrawBlur(s, 6)
        draw.RoundedBox(8, 0, 0, pw, ph, Color(20, 25, 35, 250))
        draw.RoundedBox(0, 0, 0, pw, headerH, Color(40, 50, 70, 255))
        draw.SimpleText("PANNEAU DE JAIL - STAFF", "SJail_BigTitle", pw/2, 20, colors.text_main, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    local closeBtn = vgui.Create("DButton", frame)
    closeBtn:SetSize(30, 30)
    closeBtn:SetPos(w - 35, 5)
    closeBtn:SetText("")
    closeBtn.Paint = function(s, bw, bh)
        local col = s:IsHovered() and Color(200, 50, 50) or Color(100, 50, 50)
        draw.RoundedBox(4, 0, 0, bw, bh, col)
        draw.SimpleText("X", "SJail_Upgrade", bw/2, bh/2, colors.text_main, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    closeBtn.DoClick = function() frame:Close() end

    -- =====================================================
    -- BARRE D'ONGLETS : "JAIL" (online) / "JAIL OFFLINE"
    -- =====================================================
    local onlineContainer, offlineContainer

    local function SelectTab(tab)
        currentTab = tab
        if IsValid(onlineContainer) then onlineContainer:SetVisible(tab == "online") end
        if IsValid(offlineContainer) then offlineContainer:SetVisible(tab == "offline") end
    end

    local tabW = (w - 20 - 10) / 2

    local tabOnlineBtn = vgui.Create("DButton", frame)
    tabOnlineBtn:SetPos(10, tabY)
    tabOnlineBtn:SetSize(tabW, tabH)
    tabOnlineBtn:SetText("")
    tabOnlineBtn.Paint = function(s, bw, bh)
        local active = currentTab == "online"
        local col = active and Color(60, 100, 60) or (s:IsHovered() and Color(50, 55, 70) or Color(35, 40, 50))
        draw.RoundedBox(6, 0, 0, bw, bh, col)
        draw.SimpleText("JAIL", "SJail_Label", bw/2, bh/2, colors.text_main, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    tabOnlineBtn.DoClick = function()
        SelectTab("online")
        surface.PlaySound("buttons/button14.wav")
    end

    local tabOfflineBtn = vgui.Create("DButton", frame)
    tabOfflineBtn:SetPos(10 + tabW + 10, tabY)
    tabOfflineBtn:SetSize(tabW, tabH)
    tabOfflineBtn:SetText("")
    tabOfflineBtn.Paint = function(s, bw, bh)
        local active = currentTab == "offline"
        local col = active and Color(120, 80, 40) or (s:IsHovered() and Color(50, 55, 70) or Color(35, 40, 50))
        draw.RoundedBox(6, 0, 0, bw, bh, col)
        draw.SimpleText("JAIL OFFLINE", "SJail_Label", bw/2, bh/2, colors.text_main, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    tabOfflineBtn.DoClick = function()
        SelectTab("offline")
        surface.PlaySound("buttons/button14.wav")
    end

    -- =====================================================
    -- ONGLET "JAIL" (joueurs connectes) - comportement existant
    -- =====================================================
    onlineContainer = vgui.Create("DPanel", frame)
    onlineContainer:SetPos(0, contentY)
    onlineContainer:SetSize(w, contentH)
    onlineContainer.Paint = function() end

    local leftPanel = vgui.Create("DPanel", onlineContainer)
    leftPanel:SetPos(10, 0)
    leftPanel:SetSize(w * 0.5 - 15, contentH)
    leftPanel.Paint = function(s, pw, ph)
        draw.RoundedBox(6, 0, 0, pw, ph, Color(30, 35, 45, 200))
        draw.SimpleText("Joueurs connectes", "SJail_Label", pw/2, 15, colors.text_main, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    -- Barre de recherche : filtre la liste des joueurs connectes par nom.
    local searchEntry = vgui.Create("DTextEntry", leftPanel)
    searchEntry:SetPos(5, 35)
    searchEntry:SetSize(leftPanel:GetWide() - 10, 28)
    searchEntry:SetFont("SJail_Upgrade")
    searchEntry:SetUpdateOnType(true)
    searchEntry:SetPlaceholderText("Rechercher un joueur...")
    searchEntry.Paint = function(s, tw, th)
        draw.RoundedBox(4, 0, 0, tw, th, Color(20, 25, 35))
        s:DrawTextEntryText(colors.text_main, Color(100, 150, 200), colors.text_main)
    end

    local playerList = vgui.Create("DScrollPanel", leftPanel)
    playerList:SetPos(5, 70)
    playerList:SetSize(leftPanel:GetWide() - 10, leftPanel:GetTall() - 75)

    local sbar = playerList:GetVBar()
    sbar:SetWide(6)
    sbar.Paint = function(s, pw, ph) draw.RoundedBox(4, 0, 0, pw, ph, Color(20, 20, 20)) end
    sbar.btnUp.Paint = function() end
    sbar.btnDown.Paint = function() end
    sbar.btnGrip.Paint = function(s, pw, ph) draw.RoundedBox(4, 0, 0, pw, ph, Color(80, 80, 80)) end

    -- Affiche quand le filtre ne retourne aucun joueur.
    local emptyLabel = vgui.Create("DLabel", leftPanel)
    emptyLabel:SetPos(5, 90)
    emptyLabel:SetSize(leftPanel:GetWide() - 10, 30)
    emptyLabel:SetText("Aucun joueur trouve")
    emptyLabel:SetFont("SJail_Upgrade")
    emptyLabel:SetTextColor(colors.text_dim)
    emptyLabel:SetContentAlignment(5)
    emptyLabel:SetVisible(false)

    -- (Re)construit la liste en ne gardant que les joueurs dont le nom contient
    -- le filtre (insensible a la casse). Appelee a l'ouverture et a chaque frappe.
    local function PopulatePlayerList(filter)
        playerList:Clear()
        filter = string.lower(string.Trim(filter or ""))

        local shown = 0
        for _, pData in ipairs(players) do
            if filter == "" or string.find(string.lower(pData.name or ""), filter, 1, true) then
                shown = shown + 1

                local btn = vgui.Create("DButton", playerList)
                btn:Dock(TOP)
                btn:DockMargin(0, 2, 0, 2)
                btn:SetTall(50)
                btn:SetText("")

                btn.Paint = function(s, bw, bh)
                    local isSelected = selectedPlayer and selectedPlayer.steamid == pData.steamid
                    local bgCol = Color(40, 45, 55)

                    if pData.isJailed then
                        bgCol = Color(80, 40, 40)
                    elseif isSelected then
                        bgCol = Color(60, 100, 60)
                    elseif s:IsHovered() then
                        bgCol = Color(50, 55, 70)
                    end

                    draw.RoundedBox(4, 0, 0, bw, bh, bgCol)
                    draw.SimpleText(pData.name, "SJail_Label", 10, 10, colors.text_main, TEXT_ALIGN_LEFT)
                    draw.SimpleText(pData.job, "SJail_Upgrade", 10, 30, colors.text_dim, TEXT_ALIGN_LEFT)

                    if pData.isJailed then
                        draw.SimpleText("[EN JAIL]", "SJail_Upgrade", bw - 10, bh/2, colors.jail_accent, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                    end
                end

                btn.DoClick = function()
                    if pData.isJailed then
                        surface.PlaySound("buttons/button10.wav")
                        return
                    end
                    selectedPlayer = pData
                    surface.PlaySound("buttons/button14.wav")
                end
            end
        end

        emptyLabel:SetVisible(shown == 0)
    end

    searchEntry.OnValueChange = function(s, val)
        PopulatePlayerList(val)
    end

    PopulatePlayerList("")

    local rightPanel = vgui.Create("DPanel", onlineContainer)
    rightPanel:SetPos(w * 0.5 + 5, 0)
    rightPanel:SetSize(w * 0.5 - 15, contentH)
    rightPanel.Paint = function(s, pw, ph)
        draw.RoundedBox(6, 0, 0, pw, ph, Color(30, 35, 45, 200))
        draw.SimpleText("Configuration Jail", "SJail_Label", pw/2, 15, colors.text_main, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

        local selText = selectedPlayer and selectedPlayer.name or "Aucun joueur"
        draw.SimpleText("Joueur:", "SJail_Upgrade", 15, 45, colors.text_dim)
        draw.SimpleText(selText, "SJail_Label", 15, 62, selectedPlayer and colors.money_accent or colors.text_dim)
    end

    local durationLabel = vgui.Create("DLabel", rightPanel)
    durationLabel:SetPos(15, 95)
    durationLabel:SetText("Duree (minutes):")
    durationLabel:SetFont("SJail_Upgrade")
    durationLabel:SetTextColor(colors.text_dim)
    durationLabel:SizeToContents()

    local durationInput = vgui.Create("DTextEntry", rightPanel)
    durationInput:SetPos(15, 115)
    durationInput:SetSize(rightPanel:GetWide() - 30, 35)
    durationInput:SetFont("SJail_Label")
    durationInput:SetNumeric(true)
    durationInput:SetPlaceholderText("Ex: 10")
    durationInput.Paint = function(s, tw, th)
        draw.RoundedBox(4, 0, 0, tw, th, Color(20, 25, 35))
        s:DrawTextEntryText(colors.text_main, Color(100, 150, 200), colors.text_main)
    end

    local reasonLabel = vgui.Create("DLabel", rightPanel)
    reasonLabel:SetPos(15, 160)
    reasonLabel:SetText("Raison de la jail:")
    reasonLabel:SetFont("SJail_Upgrade")
    reasonLabel:SetTextColor(colors.text_dim)
    reasonLabel:SizeToContents()

    local reasonInput = vgui.Create("DTextEntry", rightPanel)
    reasonInput:SetPos(15, 180)
    reasonInput:SetSize(rightPanel:GetWide() - 30, 80)
    reasonInput:SetFont("SJail_Upgrade")
    reasonInput:SetMultiline(true)
    reasonInput:SetPlaceholderText("Entrez la raison...")
    reasonInput.Paint = function(s, tw, th)
        draw.RoundedBox(4, 0, 0, tw, th, Color(20, 25, 35))
        s:DrawTextEntryText(colors.text_main, Color(100, 150, 200), colors.text_main)
    end

    local confirmBtn = vgui.Create("DButton", rightPanel)
    confirmBtn:SetPos(15, rightPanel:GetTall() - 60)
    confirmBtn:SetSize(rightPanel:GetWide() - 30, 45)
    confirmBtn:SetText("")

    confirmBtn.Paint = function(s, bw, bh)
        local canJail = selectedPlayer and durationInput:GetText() ~= "" and reasonInput:GetText() ~= ""
        local bgCol = canJail and (s:IsHovered() and Color(80, 180, 80) or Color(60, 140, 60)) or Color(60, 60, 60)
        draw.RoundedBox(6, 0, 0, bw, bh, bgCol)
        draw.SimpleText("METTRE EN JAIL", "SJail_Upgrade", bw/2, bh/2, colors.text_main, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    confirmBtn.DoClick = function()
        if not selectedPlayer then
            surface.PlaySound("buttons/button10.wav")
            return
        end

        local duration = tonumber(durationInput:GetText())
        if not duration or duration <= 0 then
            surface.PlaySound("buttons/button10.wav")
            return
        end

        local reason = reasonInput:GetText()
        if reason == "" then
            surface.PlaySound("buttons/button10.wav")
            return
        end

        net.Start("SJail:JailPlayer")
        net.WriteString(selectedPlayer.steamid)
        net.WriteUInt(duration, 16)
        net.WriteString(reason)
        net.SendToServer()

        surface.PlaySound("buttons/button14.wav")
        frame:Close()
    end

    -- =====================================================
    -- ONGLET "JAIL OFFLINE" (par SteamID, joueur deconnecte)
    -- =====================================================
    offlineContainer = vgui.Create("DPanel", frame)
    offlineContainer:SetPos(0, contentY)
    offlineContainer:SetSize(w, contentH)
    offlineContainer:SetVisible(false)
    offlineContainer.Paint = function() end

    local offPanel = vgui.Create("DPanel", offlineContainer)
    offPanel:SetPos(10, 0)
    offPanel:SetSize(w - 20, contentH)
    offPanel.Paint = function(s, pw, ph)
        draw.RoundedBox(6, 0, 0, pw, ph, Color(30, 35, 45, 200))
        draw.SimpleText("Mettre en jail un joueur hors-ligne", "SJail_Label", pw/2, 18, colors.text_main, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("Le joueur sera mis en jail des sa prochaine connexion.", "SJail_Upgrade", pw/2, 42, colors.text_dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    local innerW = offPanel:GetWide() - 50

    local steamLabel = vgui.Create("DLabel", offPanel)
    steamLabel:SetPos(25, 75)
    steamLabel:SetText("SteamID (STEAM_0:X:Y ou ID64) :")
    steamLabel:SetFont("SJail_Upgrade")
    steamLabel:SetTextColor(colors.text_dim)
    steamLabel:SizeToContents()

    local steamInput = vgui.Create("DTextEntry", offPanel)
    steamInput:SetPos(25, 95)
    steamInput:SetSize(innerW, 35)
    steamInput:SetFont("SJail_Label")
    steamInput:SetPlaceholderText("STEAM_0:1:12345678  ou  76561198XXXXXXXXX")
    steamInput.Paint = function(s, tw, th)
        draw.RoundedBox(4, 0, 0, tw, th, Color(20, 25, 35))
        s:DrawTextEntryText(colors.text_main, Color(100, 150, 200), colors.text_main)
    end

    local offDurationLabel = vgui.Create("DLabel", offPanel)
    offDurationLabel:SetPos(25, 145)
    offDurationLabel:SetText("Duree (minutes):")
    offDurationLabel:SetFont("SJail_Upgrade")
    offDurationLabel:SetTextColor(colors.text_dim)
    offDurationLabel:SizeToContents()

    local offDurationInput = vgui.Create("DTextEntry", offPanel)
    offDurationInput:SetPos(25, 165)
    offDurationInput:SetSize(innerW, 35)
    offDurationInput:SetFont("SJail_Label")
    offDurationInput:SetNumeric(true)
    offDurationInput:SetPlaceholderText("Ex: 10")
    offDurationInput.Paint = function(s, tw, th)
        draw.RoundedBox(4, 0, 0, tw, th, Color(20, 25, 35))
        s:DrawTextEntryText(colors.text_main, Color(100, 150, 200), colors.text_main)
    end

    local offReasonLabel = vgui.Create("DLabel", offPanel)
    offReasonLabel:SetPos(25, 215)
    offReasonLabel:SetText("Raison de la jail:")
    offReasonLabel:SetFont("SJail_Upgrade")
    offReasonLabel:SetTextColor(colors.text_dim)
    offReasonLabel:SizeToContents()

    local offReasonInput = vgui.Create("DTextEntry", offPanel)
    offReasonInput:SetPos(25, 235)
    offReasonInput:SetSize(innerW, 80)
    offReasonInput:SetFont("SJail_Upgrade")
    offReasonInput:SetMultiline(true)
    offReasonInput:SetPlaceholderText("Entrez la raison...")
    offReasonInput.Paint = function(s, tw, th)
        draw.RoundedBox(4, 0, 0, tw, th, Color(20, 25, 35))
        s:DrawTextEntryText(colors.text_main, Color(100, 150, 200), colors.text_main)
    end

    local offConfirmBtn = vgui.Create("DButton", offPanel)
    offConfirmBtn:SetPos(25, offPanel:GetTall() - 60)
    offConfirmBtn:SetSize(innerW, 45)
    offConfirmBtn:SetText("")
    offConfirmBtn.Paint = function(s, bw, bh)
        local canJail = steamInput:GetText() ~= "" and offDurationInput:GetText() ~= "" and offReasonInput:GetText() ~= ""
        local bgCol = canJail and (s:IsHovered() and Color(200, 140, 60) or Color(160, 110, 50)) or Color(60, 60, 60)
        draw.RoundedBox(6, 0, 0, bw, bh, bgCol)
        draw.SimpleText("METTRE EN JAIL (OFFLINE)", "SJail_Upgrade", bw/2, bh/2, colors.text_main, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    offConfirmBtn.DoClick = function()
        local sid = string.Trim(steamInput:GetText() or "")
        if sid == "" then
            surface.PlaySound("buttons/button10.wav")
            notification.AddLegacy("Veuillez entrer un SteamID !", NOTIFY_ERROR, 3)
            return
        end

        local duration = tonumber(offDurationInput:GetText())
        if not duration or duration <= 0 then
            surface.PlaySound("buttons/button10.wav")
            notification.AddLegacy("Veuillez entrer une duree valide !", NOTIFY_ERROR, 3)
            return
        end

        local reason = offReasonInput:GetText()
        if reason == "" then
            surface.PlaySound("buttons/button10.wav")
            notification.AddLegacy("Veuillez entrer une raison !", NOTIFY_ERROR, 3)
            return
        end

        net.Start("SJail:JailOfflinePlayer")
        net.WriteString(sid)
        net.WriteUInt(duration, 16)
        net.WriteString(reason)
        net.SendToServer()

        surface.PlaySound("buttons/button14.wav")
        frame:Close()
    end

    SelectTab("online")
end)

-- =====================================================
-- ECRAN JAIL COMPLET
-- =====================================================

local function OpenJailScreen()
    if jailScreenOpen and IsValid(jailScreenPanel) then return end
    
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    
    jailScreenOpen = true
    
    local scrW, scrH = ScrW(), ScrH()
    local sideWidth = scrW * 0.30
    local centerWidth = scrW * 0.40
    
    local soundEnabled = true
    local moneyVis, moneyTarget = 0, 0

    -- Compteur de temps lisse cote client (O3) : le serveur ne reseaute la
    -- NWVar que toutes les ~3s, on decompte donc localement entre deux maj
    -- et on resynchronise des que la valeur serveur change.
    local displayTime = ply:GetJailTime()
    local lastNetTime = displayTime

    local clickerCenterY = scrH * 0.25
    local btnSize = scrH * 0.30
    local orbitSpeed = 5
    local leaderboardStartY = scrH * 0.58
    local coinRotation = 0
    
    clickParticles = {}
    laserBeams = {}
    fallingItems = {}
    clickData.lastAutoTick = CurTime()
    
    local body = vgui.Create("DFrame")
    jailScreenPanel = body
    body:SetSize(scrW, scrH)
    body:Center()
    body:SetTitle("")
    body:MakePopup()
    body:ShowCloseButton(false)
    body:SetDraggable(false)
    body:SetAlpha(0)
    body:AlphaTo(255, 0.5)
    
    -- Gestion de la fermeture
    body.Close = function(self)
        if IsValid(ply) and ply:IsJailed() then
            return
        end
        jailScreenOpen = false
        jailScreenPanel = nil
        self:Remove()
    end
    
    local moneyTimerText = "- 00:00 -"
    
    body.Think = function()
        if not IsValid(ply) then
            jailScreenOpen = false
            jailScreenPanel = nil
            body:Remove()
            return
        end
        
        if not ply:IsJailed() then
            jailScreenOpen = false
            jailScreenPanel = nil
            body:Remove()
            return
        end
        
        moneyTarget = ply:GetJailMoney()

        -- Compteur de temps lisse : resync sur la valeur serveur si elle a
        -- change, sinon decompte local image par image.
        local nwTime = ply:GetJailTime()
        if nwTime ~= lastNetTime then
            lastNetTime = nwTime
            displayTime = nwTime
        end
        displayTime = math.max(0, displayTime - FrameTime())

        -- Timer argent
        local now = CurTime()
        if clickData.nextMoneyTime > now then
            local diff = clickData.nextMoneyTime - now
            local mins = math.floor(diff / 60)
            local secs = math.floor(diff % 60)
            moneyTimerText = string.format("- %02d:%02d -", mins, secs)
        else
            moneyTimerText = "- 00:00 -"
        end
        
        -- Auto clicker avec lasers
        if clickData.autoRate > 0 and now > clickData.lastAutoTick + (1 / clickData.autoRate) then
            local gain = (1 * clickData.multiplier) * clickData.level
            clickData.count = clickData.count + gain
            clickData.currency = clickData.currency + gain
            clickData.lastAutoTick = now
            
            net.Start("SJail:SendClick")
            net.SendToServer()
            
            if soundEnabled and math.random() > 0.7 then
                surface.PlaySound("garrysmod/ui_hover.wav")
            end
            
            local maxUFOs = 20
            local visibleUFOs = math.min(clickData.autoRate, maxUFOs)
            if visibleUFOs > 0 then
                local randomUFOIndex = math.random(1, visibleUFOs)
                local angle = (CurTime() * orbitSpeed + (randomUFOIndex * (360 / visibleUFOs))) % 360
                table.insert(laserBeams, { startTime = CurTime(), angle = angle })
            end
        end
    end
    
    body.Paint = function(s, w, h)
        -- SUNSET PERF 24/09/2026 : quand le monde n'est plus rendu (hook RenderScene plus bas),
        -- il n'y a plus rien a flouter : fond noir (vide par ce hook) + meme voile a 98 %.
        if not IsJailScreenCovering() then DrawBlur(s, 6) end
        surface.SetDrawColor(colors.bg_deep)
        surface.DrawRect(0, 0, w, h)
    end
    
    -- PANEL GAUCHE (Argent gagne)
    local leftPnl = vgui.Create("DPanel", body)
    leftPnl:SetSize(sideWidth, scrH)
    leftPnl:SetPos(0, 0)
    
    leftPnl.Paint = function(s, w, h)
        surface.SetDrawColor(colors.money_bg_grad)
        surface.SetMaterial(matGradientDown)
        surface.DrawTexturedRect(0, 0, w, h)
        
        -- Dessine les billets qui tombent
        for i = #fallingItems, 1, -1 do
            local item = fallingItems[i]
            item.y = item.y + item.speed * FrameTime()
            item.rot = item.rot + item.rotSpeed * FrameTime()
            
            surface.SetDrawColor(255, 255, 255, 255)
            surface.SetMaterial(matBill)
            surface.DrawTexturedRectRotated(item.x, item.y, item.w, item.h, item.rot)
            
            if item.y > item.targetY then
                table.remove(fallingItems, i)
            end
        end
        
        draw.SimpleText("500$ GAGNES PAR MINUTE", "SJail_BigTitle", w/2, h/2 - 80, colors.money_accent, TEXT_ALIGN_CENTER)
        
        moneyVis = math.Approach(moneyVis, moneyTarget, FrameTime() * ((moneyTarget - moneyVis) + 50))
        draw.SimpleText(FormatNumber(math.Round(moneyVis)) .. " $", "SJail_Val", w/2, h/2 - 20, colors.text_main, TEXT_ALIGN_CENTER)
        draw.SimpleText("Gagnes cette session", "SJail_Label", w/2, h/2 + 25, colors.text_dim, TEXT_ALIGN_CENTER)
        draw.SimpleText(moneyTimerText, "SJail_Timer", w/2, h/2 + 55, colors.timer_color, TEXT_ALIGN_CENTER)
        
        draw.RoundedBox(0, w - 2, h * 0.1, 2, h * 0.8, Color(255, 255, 255, 20))
    end
    
    -- Quand l'argent est genere, spawn des billets
    local oldMoneyGenReceiver = net.Receivers["SJail:MoneyGenerated"]
    net.Receive("SJail:MoneyGenerated", function()
        local amount = net.ReadUInt(32)
        surface.PlaySound("garrysmod/save_load1.wav")
        for i = 1, 5 do
            SpawnFallingItem(sideWidth, scrH)
        end
    end)
    
    -- PANEL DROIT (Info jail)
    local rightPnl = vgui.Create("DPanel", body)
    rightPnl:SetSize(sideWidth, scrH)
    rightPnl:SetPos(scrW - sideWidth, 0)
    
    rightPnl.Paint = function(s, w, h)
        surface.SetDrawColor(colors.jail_bg_grad)
        surface.SetMaterial(matGradientDown)
        surface.DrawTexturedRect(0, 0, w, h)
        
        draw.SimpleText("VOUS ETES EN JAIL", "SJail_BigTitle", w/2, h/2 - 120, colors.jail_accent, TEXT_ALIGN_CENTER)
        
        draw.SimpleText("Raison:", "SJail_Label", w/2, h/2 - 80, colors.text_dim, TEXT_ALIGN_CENTER)
        local reason = ply:GetJailReason()
        if #reason > 35 then
            reason = reason:sub(1, 32) .. "..."
        end
        draw.SimpleText(reason, "SJail_Label", w/2, h/2 - 55, colors.text_main, TEXT_ALIGN_CENTER)
        
        draw.SimpleText("Temps restant:", "SJail_Label", w/2, h/2 - 15, colors.text_dim, TEXT_ALIGN_CENTER)
        local timeLeft = math.ceil(displayTime)
        local timeStr = SJail:FormatTime(timeLeft)
        draw.SimpleText(timeStr, "SJail_Val", w/2, h/2 + 25, colors.jail_accent, TEXT_ALIGN_CENTER)
        
        draw.SimpleText("Par: " .. ply:GetJailStaff(), "SJail_Upgrade", w/2, h/2 + 70, colors.text_dim, TEXT_ALIGN_CENTER)
        
        draw.RoundedBox(6, 20, h/2 + 100, w - 40, 80, Color(40, 30, 30, 200))
        draw.SimpleText("ATTENTION", "SJail_Upgrade", w/2, h/2 + 120, colors.jail_accent, TEXT_ALIGN_CENTER)
        draw.SimpleText("Si vous deconnectez, vous devrez", "SJail_Upgrade", w/2, h/2 + 140, colors.text_dim, TEXT_ALIGN_CENTER)
        draw.SimpleText("finir votre temps a la reconnexion", "SJail_Upgrade", w/2, h/2 + 158, colors.text_dim, TEXT_ALIGN_CENTER)
        
        draw.RoundedBox(0, 0, h * 0.1, 2, h * 0.8, Color(255, 255, 255, 20))
    end
    
    -- PANEL CENTRAL (Cookie Clicker)
    local centerPnl = vgui.Create("DPanel", body)
    centerPnl:SetSize(centerWidth, scrH)
    centerPnl:SetPos(sideWidth, 0)
    
    -- Avatars du leaderboard
    local activeLeaderboardElements = {}
    local sLastAvatarsKey
    local function RefreshLeaderboardAvatars()
        if not IsValid(centerPnl) then return end

        -- SUNSET PERF 24/09/2026 : le classement arrive toutes les 3 s ; les 10 AvatarImage
        -- n'etaient recrees que pour rien. On ne les refait que si les joueurs (ou l'ordre)
        -- du top 10 ont change.
        local tKey = {}
        for i, data in ipairs(leaderboardData) do
            if i > 10 then break end
            tKey[i] = data.sid64 or ""
        end
        local sKey = table.concat(tKey, ",")
        if sKey == sLastAvatarsKey then return end
        sLastAvatarsKey = sKey
        
        for _, pnl in pairs(activeLeaderboardElements) do
            if IsValid(pnl) then pnl:Remove() end
        end
        activeLeaderboardElements = {}
        
        local lbW = centerPnl:GetWide() * 0.8
        local lbX = centerPnl:GetWide() / 2 - lbW / 2
        local startY = leaderboardStartY + 60
        local itemHeight = 34
        
        for i, data in ipairs(leaderboardData) do
            if i > 10 then break end
            local yPos = startY + (i - 1) * itemHeight
            
            local avatar = vgui.Create("AvatarImage", centerPnl)
            local avatarSize = 24
            avatar:SetSize(avatarSize, avatarSize)
            avatar:SetPos(lbX + 60, yPos - avatarSize / 2 + 10)
            if data.sid64 then avatar:SetSteamID(data.sid64, 32) end
            table.insert(activeLeaderboardElements, avatar)
        end
    end
    
    -- Refresh quand le leaderboard change
    net.Receive("SJail:UpdateLeaderboard", function()
        leaderboardData = ReadLeaderboard()
        RefreshLeaderboardAvatars()
    end)
    RefreshLeaderboardAvatars()
    
    centerPnl.Paint = function(s, w, h)
        local orbitRadius = (btnSize / 2) + 5
        local centerX = w / 2
        local centerY = clickerCenterY + 50
        
        -- UFOs en orbite
        if clickData.autoRate > 0 then
            local maxVisualUFOs = 20
            local visibleCount = math.min(clickData.autoRate, maxVisualUFOs)
            
            for i = 1, visibleCount do
                local angle = (CurTime() * orbitSpeed + (i * (360 / visibleCount))) % 360
                local rad = math.rad(angle)
                local ufoX = centerX + math.cos(rad) * orbitRadius
                local ufoY = centerY + math.sin(rad) * orbitRadius
                
                draw.RoundedBox(4, ufoX - 6, ufoY - 6, 12, 12, colors.ufo_body)
                draw.RoundedBox(2, ufoX - 2, ufoY - 2, 4, 4, color_white)
            end
        end
        
        -- Lasers
        for i = #laserBeams, 1, -1 do
            local beam = laserBeams[i]
            local laserDuration = 0.2
            local timeAlive = CurTime() - beam.startTime
            local progress = timeAlive / laserDuration
            
            if progress <= 1 then
                local rad = math.rad(beam.angle)
                local startX = centerX + math.cos(rad) * orbitRadius
                local startY = centerY + math.sin(rad) * orbitRadius
                
                local headX = Lerp(progress, startX, centerX)
                local headY = Lerp(progress, startY, centerY)
                
                local tailProgress = math.max(0, progress - 0.2)
                local tailX = Lerp(tailProgress, startX, centerX)
                local tailY = Lerp(tailProgress, startY, centerY)
                
                surface.SetDrawColor(colors.ufo_laser)
                surface.DrawLine(tailX, tailY, headX, headY)
                surface.DrawLine(tailX + 1, tailY, headX + 1, headY)
                
                draw.RoundedBox(1, headX - 1, headY - 1, 3, 3, color_white)
            else
                table.remove(laserBeams, i)
            end
        end
        
        -- Texte
        draw.SimpleText("JAIL - COOKIE CLICKER", "SJail_Label", w/2, 30, colors.text_dim, TEXT_ALIGN_CENTER)
        draw.SimpleText(FormatNumber(clickData.currency), "SJail_Counter", w/2, clickerCenterY - 205, colors.clicker_accent, TEXT_ALIGN_CENTER)
        draw.SimpleText("Points a depenser", "SJail_Label", w/2, clickerCenterY - 150, colors.text_dim, TEXT_ALIGN_CENTER)
        
        -- Stats boxes
        local btnBottomY = clickerCenterY + btnSize / 2 + 70 + 50
        local statY = btnBottomY + 15
        
        local statsList = {
            { title = "NIVEAU", val = clickData.level .. " (x" .. clickData.level .. ")", col = colors.money_accent },
            { title = "MULTI", val = "x" .. clickData.multiplier, col = colors.clicker_accent },
            { title = "AUTO", val = clickData.autoRate .. "/s", col = colors.money_accent }
        }
        
        local boxW, boxH = 90, 45
        local gap = 10
        local totalW = (#statsList * boxW) + ((#statsList - 1) * gap)
        local startX = (w - totalW) / 2
        
        for k, v in ipairs(statsList) do
            local x = startX + (k - 1) * (boxW + gap)
            draw.RoundedBox(8, x, statY, boxW, boxH, Color(30, 30, 40, 200))
            draw.SimpleText(v.title, "SJail_Upgrade", x + boxW / 2, statY + 5, colors.text_dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
            draw.SimpleText(v.val, "SJail_Label", x + boxW / 2, statY + 22, v.col, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        end
        
        -- Leaderboard
        local lbW = w * 0.8
        local lbH = h - leaderboardStartY - 50
        local lbX = w / 2 - lbW / 2
        
        draw.RoundedBox(12, lbX, leaderboardStartY, lbW, lbH, colors.leaderboard_bg)
        draw.SimpleText("TOP COOKIES (Jail)", "SJail_Leaderboard_Title", w/2, leaderboardStartY + 20, colors.text_main, TEXT_ALIGN_CENTER)
        
        local startY = leaderboardStartY + 60
        local itemHeight = 34
        
        if #leaderboardData == 0 then
            draw.SimpleText("En attente de donnees...", "SJail_Leaderboard_Entry", w/2, startY, colors.text_dim, TEXT_ALIGN_CENTER)
        else
            for i, data in ipairs(leaderboardData) do
                if i > 10 then break end
                local yPos = startY + (i - 1) * itemHeight
                local rankColor = colors.text_main
                if i == 1 then rankColor = colors.leaderboard_rank1
                elseif i == 2 then rankColor = colors.leaderboard_rank2
                elseif i == 3 then rankColor = colors.leaderboard_rank3 end
                
                draw.SimpleText("#" .. i, "SJail_Leaderboard_Entry", lbX + 20, yPos, rankColor, TEXT_ALIGN_LEFT)
                draw.SimpleText(data.nick or "???", "SJail_Leaderboard_Entry", lbX + 100, yPos, colors.text_main, TEXT_ALIGN_LEFT)
                draw.SimpleText(FormatNumber(data.score or 0) .. " Clicks", "SJail_Leaderboard_Entry", lbX + lbW - 30, yPos, colors.clicker_accent, TEXT_ALIGN_RIGHT)
                
                if i < #leaderboardData and i < 10 then
                    draw.RoundedBox(0, lbX + 20, yPos + 30, lbW - 40, 1, Color(255, 255, 255, 10))
                end
            end
        end
    end
    
    -- Particules et feux d'artifice
    centerPnl.PaintOver = function(s, w, h)
        -- Click particles
        for i = #clickParticles, 1, -1 do
            local p = clickParticles[i]
            p.y = p.y - FrameTime() * 100
            p.x = p.x + p.speedX * FrameTime()
            p.alpha = p.alpha - FrameTime() * 300
            
            if p.alpha > 0 then
                draw.SimpleText("+" .. p.amount, "SJail_Val", p.x, p.y, Color(colors.clicker_accent.r, colors.clicker_accent.g, colors.clicker_accent.b, p.alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            else
                table.remove(clickParticles, i)
            end
        end
        
        -- Fireworks
        for i = #fireworkParticles, 1, -1 do
            local p = fireworkParticles[i]
            p.life = p.life - FrameTime()
            if p.life <= 0 then
                table.remove(fireworkParticles, i)
            else
                p.vy = p.vy + p.gravity * FrameTime()
                p.x = p.x + p.vx * FrameTime()
                p.y = p.y + p.vy * FrameTime()
                
                local alpha = (p.life / p.maxLife) * 255
                draw.RoundedBox(p.size / 2, p.x - p.size / 2, p.y - p.size / 2, p.size, p.size, Color(p.col.r, p.col.g, p.col.b, alpha))
            end
        end
    end
    
    -- Bouton cookie
    local bigBtn = vgui.Create("DButton", centerPnl)
    bigBtn:SetSize(btnSize, btnSize)
    bigBtn:SetPos(centerWidth / 2 - btnSize / 2, clickerCenterY - btnSize / 2 + 50)
    bigBtn:SetText("")
    
    bigBtn.Paint = function(s, w, h)
        coinRotation = coinRotation + FrameTime() * 10
        local scale = s:IsDown() and 0.85 or (s:IsHovered() and 1.0 or 0.9)
        local drawSize = w * scale
        
        surface.SetDrawColor(255, 255, 255, 255)
        surface.SetMaterial(matBigCoin)
        surface.DrawTexturedRectRotated(w / 2, h / 2, drawSize, drawSize, coinRotation)
    end
    
    bigBtn.DoClick = function()
        local gain = (1 * clickData.multiplier) * clickData.level
        clickData.count = clickData.count + gain
        clickData.currency = clickData.currency + gain
        
        net.Start("SJail:SendClick")
        net.SendToServer()
        
        if soundEnabled then
            surface.PlaySound("garrysmod/ui_click.wav")
        end
        
        local mx, my = centerPnl:ScreenToLocal(gui.MouseX(), gui.MouseY())
        SpawnClickParticle(mx, my, gain)
    end
    
    -- Boutons upgrades
    local upgradeY = clickerCenterY + btnSize / 2 + 70
    local btnGap = 5
    local sideBtnWidth = centerWidth * 0.28
    local midBtnWidth = centerWidth * 0.28
    local btnH = 50
    
    local xLeft = (centerWidth / 2) - (midBtnWidth / 2) - sideBtnWidth - (btnGap * 2)
    local xCenter = (centerWidth / 2) - (midBtnWidth / 2)
    local xRight = (centerWidth / 2) + (midBtnWidth / 2) + (btnGap * 2)
    
    -- Bouton Multiplicateur
    local multiBtn = vgui.Create("DButton", centerPnl)
    multiBtn:SetSize(sideBtnWidth, btnH)
    multiBtn:SetPos(xLeft, upgradeY)
    multiBtn:SetText("")
    
    multiBtn.Paint = function(s, w, h)
        local canAfford = clickData.currency >= clickData.costMulti
        local bgColor = canAfford and (s:IsHovered() and colors.btn_upgrade_afford or colors.btn_upgrade_bg) or colors.btn_upgrade_poor
        
        draw.RoundedBox(8, 0, 0, w, h, bgColor)
        draw.SimpleText("Multiplicateur (+1)", "SJail_Upgrade", w/2, h/2 - 10, colors.text_main, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("Cout: " .. FormatNumber(clickData.costMulti), "SJail_Label", w/2, h/2 + 12, canAfford and colors.money_accent or colors.text_dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    
    multiBtn.DoClick = function()
        if clickData.currency >= clickData.costMulti then
            net.Start("SJail:BuyUpgrade")
            net.WriteString("multi")
            net.WriteUInt(clickData.costMulti, 32)
            net.SendToServer()
            
            -- Pas de prediction client, le serveur va sync
            if soundEnabled then surface.PlaySound("buttons/button14.wav") end
        else
            if soundEnabled then surface.PlaySound("buttons/button10.wav") end
        end
    end
    
    -- Bouton Auto-Clicker
    local autoBtn = vgui.Create("DButton", centerPnl)
    autoBtn:SetSize(midBtnWidth, btnH)
    autoBtn:SetPos(xCenter, upgradeY)
    autoBtn:SetText("")
    
    autoBtn.Paint = function(s, w, h)
        local isMax = clickData.autoRate >= 20
        local canAfford = not isMax and (clickData.currency >= clickData.costAuto)
        
        local bgColor
        if isMax then
            bgColor = Color(100, 100, 100)
        elseif canAfford then
            bgColor = s:IsHovered() and colors.btn_upgrade_afford or colors.btn_upgrade_bg
        else
            bgColor = colors.btn_upgrade_poor
        end
        
        draw.RoundedBox(8, 0, 0, w, h, bgColor)
        
        if isMax then
            draw.SimpleText("AUTO CLICKER MAX", "SJail_Upgrade", w/2, h/2, colors.text_main, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        else
            draw.SimpleText("Auto-Clicker (+1/s)", "SJail_Upgrade", w/2, h/2 - 10, colors.text_main, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            draw.SimpleText("Cout: " .. FormatNumber(clickData.costAuto), "SJail_Label", w/2, h/2 + 12, canAfford and colors.money_accent or colors.text_dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end
    
    autoBtn.DoClick = function()
        if clickData.autoRate >= 20 then return end
        
        if clickData.currency >= clickData.costAuto then
            net.Start("SJail:BuyUpgrade")
            net.WriteString("auto")
            net.WriteUInt(clickData.costAuto, 32)
            net.SendToServer()
            
            -- Pas de prediction client, le serveur va sync
            if soundEnabled then surface.PlaySound("buttons/button14.wav") end
        else
            if soundEnabled then surface.PlaySound("buttons/button10.wav") end
        end
    end
    
    -- Bouton Level Up / Reborn
    local rebornBtn = vgui.Create("DButton", centerPnl)
    rebornBtn:SetSize(sideBtnWidth, btnH)
    rebornBtn:SetPos(xRight, upgradeY)
    rebornBtn:SetText("")
    
    rebornBtn.Paint = function(s, w, h)
        local currentLvl = clickData.level
        local isMax = currentLvl >= 5
        local nextCost = levelCosts[currentLvl] or 0
        local canAfford = not isMax and (clickData.currency >= nextCost)
        
        local bgColor = colors.btn_upgrade_bg
        if isMax then
            bgColor = Color(100, 100, 100)
        elseif canAfford then
            bgColor = s:IsHovered() and colors.btn_levelup_bg or Color(80, 40, 160)
        else
            bgColor = colors.btn_upgrade_poor
        end
        
        draw.RoundedBox(8, 0, 0, w, h, bgColor)
        
        if isMax then
            draw.SimpleText("NIVEAU MAX", "SJail_Upgrade", w/2, h/2, colors.text_main, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        else
            draw.SimpleText("EVOLUER NIVEAU +", "SJail_Upgrade", w/2, h/2 - 10, colors.text_main, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            draw.SimpleText("Cout: " .. FormatNumber(nextCost), "SJail_Label", w/2, h/2 + 12, canAfford and colors.money_accent or colors.text_dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        
        if s:IsHovered() and not isMax then
            draw.SimpleText("Reset upgrades & score !", "SJail_Upgrade", w/2, h + 15, Color(255, 100, 100), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        end
    end
    
    rebornBtn.DoClick = function()
        if clickData.level >= 5 then return end
        
        local cost = levelCosts[clickData.level]
        if clickData.currency >= cost then
            net.Start("SJail:BuyUpgrade")
            net.WriteString("level")
            net.WriteUInt(cost, 32)
            net.SendToServer()
            
            -- Pas de prediction client, le serveur va sync
            if soundEnabled then surface.PlaySound("garrysmod/save_load1.wav") end
        else
            if soundEnabled then surface.PlaySound("buttons/button10.wav") end
        end
    end
    
    -- Bouton mute son
    local muteBtn = vgui.Create("DButton", body)
    muteBtn:SetSize(50, 50)
    muteBtn:SetPos(scrW - 70, 20)
    muteBtn:SetText("")
    
    muteBtn.Paint = function(s, w, h)
        local bgColor = s:IsHovered() and Color(200, 200, 50, 255) or Color(20, 20, 20, 240)
        draw.RoundedBox(25, 0, 0, w, h, bgColor)
        surface.SetDrawColor(255, 255, 255)
        surface.SetMaterial(soundEnabled and matSoundOn or matSoundOff)
        local iconSize = 24
        surface.DrawTexturedRect(w / 2 - iconSize / 2, h / 2 - iconSize / 2, iconSize, iconSize)
    end
    
    muteBtn.DoClick = function()
        soundEnabled = not soundEnabled
    end
end

-- Reception du message serveur
net.Receive("SJail:OpenJailScreen", function()
    OpenJailScreen()
end)

-- Verification automatique
hook.Add("Think", "SJail:AutoOpenScreen", function()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    
    if ply:IsJailed() and not jailScreenOpen then
        OpenJailScreen()
    end
    
    if not ply:IsJailed() and jailScreenOpen and IsValid(jailScreenPanel) then
        jailScreenOpen = false
        jailScreenPanel:Remove()
        jailScreenPanel = nil
    end
end)

-- SUNSET PERF 24/09/2026 : comme opti_sunset_playerload (cl_network.lua:69), on ne rend plus
-- le monde 3D sous l'ecran jail plein ecran quasi opaque. Pendant le fondu d'ouverture, le menu
-- Echap (panel cache) ou apres la sortie de jail, le rendu normal reprend tout seul.
hook.Add("RenderScene", "SJail:SkipWorldRender", function()
    if IsJailScreenCovering() then
        render.Clear(0, 0, 0, 255, true, true)
        return true
    end
end)

-- Gestion de la touche Escape - Cache l'ecran temporairement
hook.Add("OnPauseMenuShow", "SJail:HandleEscape", function()
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:IsJailed() then return end
    
    -- Cache l'ecran jail temporairement
    if IsValid(jailScreenPanel) then
        jailScreenPanel:SetVisible(false)
    end
    
    -- Le remontre quand le menu pause se ferme
    timer.Create("SJail:CheckPauseMenu", 0.1, 0, function()
        if not IsValid(ply) or not ply:IsJailed() then
            timer.Remove("SJail:CheckPauseMenu")
            return
        end
        
        if not gui.IsGameUIVisible() then
            if IsValid(jailScreenPanel) then
                jailScreenPanel:SetVisible(true)
                jailScreenPanel:MakePopup()
            end
            timer.Remove("SJail:CheckPauseMenu")
        end
    end)
end)

-- =====================================================
-- MENU UNJAIL (!sunjail)
-- =====================================================

net.Receive("SJail:OpenUnjailMenu", function()
    net.Start("SJail:GetJailedList")
    net.SendToServer()
end)

net.Receive("SJail:SendJailedList", function()
    local jailedPlayers = net.ReadTable()
    
    local scrW, scrH = ScrW(), ScrH()
    local w, h = 600, 450
    
    local frame = vgui.Create("DFrame")
    frame:SetSize(w, h)
    frame:Center()
    frame:SetTitle("")
    frame:SetDraggable(true)
    frame:MakePopup()
    frame:ShowCloseButton(false)
    
    frame.Paint = function(s, pw, ph)
        DrawBlur(s, 6)
        draw.RoundedBox(8, 0, 0, pw, ph, Color(20, 25, 35, 250))
        draw.RoundedBox(0, 0, 0, pw, 40, Color(80, 40, 40, 255))
        draw.SimpleText("LIBERATION DE JAIL - STAFF", "SJail_BigTitle", pw/2, 20, colors.text_main, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    
    local closeBtn = vgui.Create("DButton", frame)
    closeBtn:SetSize(30, 30)
    closeBtn:SetPos(w - 35, 5)
    closeBtn:SetText("")
    closeBtn.Paint = function(s, bw, bh)
        local col = s:IsHovered() and Color(200, 50, 50) or Color(100, 50, 50)
        draw.RoundedBox(4, 0, 0, bw, bh, col)
        draw.SimpleText("X", "SJail_Upgrade", bw/2, bh/2, colors.text_main, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    closeBtn.DoClick = function() frame:Close() end
    
    -- Panel liste des joueurs en jail
    local listPanel = vgui.Create("DPanel", frame)
    listPanel:SetPos(10, 50)
    listPanel:SetSize(w - 20, h - 60)
    listPanel.Paint = function(s, pw, ph)
        draw.RoundedBox(6, 0, 0, pw, ph, Color(30, 35, 45, 200))
        
        if #jailedPlayers == 0 then
            draw.SimpleText("Aucun joueur en jail actuellement", "SJail_Label", pw/2, ph/2, colors.text_dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end
    
    local scrollPanel = vgui.Create("DScrollPanel", listPanel)
    scrollPanel:SetPos(5, 5)
    scrollPanel:SetSize(listPanel:GetWide() - 10, listPanel:GetTall() - 10)
    
    local sbar = scrollPanel:GetVBar()
    sbar:SetWide(6)
    sbar.Paint = function(s, pw, ph) draw.RoundedBox(4, 0, 0, pw, ph, Color(20, 20, 20)) end
    sbar.btnUp.Paint = function() end
    sbar.btnDown.Paint = function() end
    sbar.btnGrip.Paint = function(s, pw, ph) draw.RoundedBox(4, 0, 0, pw, ph, Color(80, 80, 80)) end
    
    for _, pData in ipairs(jailedPlayers) do
        local card = vgui.Create("DPanel", scrollPanel)
        card:Dock(TOP)
        card:DockMargin(0, 5, 0, 5)
        card:SetTall(90)
        
        card.Paint = function(s, cw, ch)
            draw.RoundedBox(6, 0, 0, cw, ch, Color(50, 35, 35, 200))
            
            -- Avatar
            -- Nom et infos
            draw.SimpleText(pData.name, "SJail_Label", 70, 10, colors.text_main, TEXT_ALIGN_LEFT)
            draw.SimpleText(pData.steamid, "SJail_Upgrade", 70, 28, colors.text_dim, TEXT_ALIGN_LEFT)
            
            -- Temps restant
            local timeStr = SJail:FormatTime(pData.timeLeft)
            draw.SimpleText("Temps restant: " .. timeStr, "SJail_Upgrade", 70, 48, colors.jail_accent, TEXT_ALIGN_LEFT)
            
            -- Raison
            local reason = pData.reason
            if #reason > 40 then reason = reason:sub(1, 37) .. "..." end
            draw.SimpleText("Raison: " .. reason, "SJail_Upgrade", 70, 65, colors.text_dim, TEXT_ALIGN_LEFT)
            
            -- Staff
            draw.SimpleText("Par: " .. pData.staff, "SJail_Upgrade", cw - 10, 10, colors.text_dim, TEXT_ALIGN_RIGHT)
        end
        
        -- Avatar du joueur
        local avatar = vgui.Create("AvatarImage", card)
        avatar:SetSize(50, 50)
        avatar:SetPos(10, 20)
        if pData.steamid64 then
            avatar:SetSteamID(pData.steamid64, 64)
        end
        
        -- Bouton liberer (positionne a droite)
        local releaseBtn = vgui.Create("DButton", card)
        releaseBtn:SetSize(100, 30)
        releaseBtn:SetPos(scrollPanel:GetWide() - 120, 30)
        releaseBtn:SetText("")
        
        releaseBtn.Paint = function(s, bw, bh)
            local col = s:IsHovered() and Color(80, 180, 80) or Color(50, 120, 50)
            draw.RoundedBox(4, 0, 0, bw, bh, col)
            draw.SimpleText("LIBERER", "SJail_Upgrade", bw/2, bh/2, colors.text_main, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        
        releaseBtn.DoClick = function()
            net.Start("SJail:UnjailPlayer")
            net.WriteString(pData.steamid)
            net.SendToServer()
            
            surface.PlaySound("buttons/button14.wav")
            frame:Close()
        end
    end
end)

print("[SJail] cl_hooks.lua charge")
]=])
A("addons/opti_sunset_jailsys/lua/","sunset_jail/client/cl_scoreboard.lua",[=[
--[[
    SunsetEasyRP - Jail System V2
    Scoreboard Integration (gms_escore2)
]]--

-- Attendre que escore2 soit charge
hook.Add("Initialize", "SJail:ScoreboardInit", function()
    timer.Simple(2, function()
        if not escore2 then return end
        
        -- Recupere la categorie admin existante ou en cree une
        local category = escore2:GetActionCategory("category_admin")
        if not category then return end
        
        -- Bouton Jail
        category:AddButton("action_sjail")
        :SetName("Jail")
        :SetIcon(Material("icon16/lock.png"))
        :SetColor(Color(255, 80, 80))
        :SetFunc(function(self, target, button_panel)
            if not IsValid(target) then return end
            SJail:OpenScoreboardJailMenu(target)
        end)
        :SetCheckFunc(function(self, target, ply)
            if ply == LocalPlayer() then return false end
            -- Verifie si le joueur local a le droit de jail
            local localPly = LocalPlayer()
            if not IsValid(localPly) then return false end
            
            local adminRanks = {
                ["modostg"] = true,
                ["modojnr"] = true,
                ["modo"] = true,
                ["modosnr"] = true,
                ["supermodo"] = true,
                ["chefmodo"] = true,
                ["adminjnr"] = true,
                ["admin"] = true,
                ["adminsnr"] = true,
                ["responsablestaff"] = true,
                ["superadmin"] = true
            }
            
            if adminRanks[localPly:GetUserGroup()] then return true end
            return false
        end)
        
        print("[SJail] Bouton scoreboard ajoute")
    end)
end)

-- Menu de jail depuis le scoreboard
function SJail:OpenScoreboardJailMenu(target)
    if not IsValid(target) then return end
    
    local scrW, scrH = ScrW(), ScrH()
    local w, h = 450, 350
    
    local frame = vgui.Create("DFrame")
    frame:SetSize(w, h)
    frame:Center()
    frame:SetTitle("")
    frame:SetDraggable(true)
    frame:MakePopup()
    frame:ShowCloseButton(false)
    
    local targetName = target:Nick()
    local targetSteamID = target:SteamID()
    local targetSteamID64 = target:SteamID64()
    
    local blurMat = Material("pp/blurscreen")
    frame.Paint = function(s, pw, ph)
        -- Blur (material mis en cache, une seule passe)
        local x, y = s:LocalToScreen(0, 0)
        surface.SetDrawColor(255, 255, 255)
        surface.SetMaterial(blurMat)
        blurMat:SetFloat("$blur", 6)
        blurMat:Recompute()
        render.UpdateScreenEffectTexture()
        surface.DrawTexturedRect(x * -1, y * -1, scrW, scrH)
        
        draw.RoundedBox(8, 0, 0, pw, ph, Color(20, 25, 35, 250))
        draw.RoundedBox(0, 0, 0, pw, 50, Color(180, 60, 60, 255))
        
        -- Icon cadenas
        surface.SetDrawColor(255, 255, 255)
        surface.SetMaterial(Material("icon16/lock.png"))
        surface.DrawTexturedRect(15, 17, 16, 16)
        
        draw.SimpleText("METTRE EN JAIL", "DermaLarge", 40, 25, Color(255, 255, 255), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    
    -- Bouton fermer
    local closeBtn = vgui.Create("DButton", frame)
    closeBtn:SetSize(30, 30)
    closeBtn:SetPos(w - 40, 10)
    closeBtn:SetText("")
    closeBtn.Paint = function(s, bw, bh)
        local col = s:IsHovered() and Color(200, 50, 50) or Color(100, 50, 50)
        draw.RoundedBox(4, 0, 0, bw, bh, col)
        draw.SimpleText("X", "DermaDefaultBold", bw/2, bh/2, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    closeBtn.DoClick = function() frame:Close() end
    
    -- Panel infos joueur
    local infoPanel = vgui.Create("DPanel", frame)
    infoPanel:SetPos(15, 60)
    infoPanel:SetSize(w - 30, 60)
    infoPanel.Paint = function(s, pw, ph)
        draw.RoundedBox(6, 0, 0, pw, ph, Color(40, 45, 55, 200))
        
        -- Avatar
        draw.SimpleText(targetName, "DermaDefaultBold", 60, 15, Color(255, 255, 255), TEXT_ALIGN_LEFT)
        draw.SimpleText(targetSteamID, "DermaDefault", 60, 35, Color(150, 150, 150), TEXT_ALIGN_LEFT)
    end
    
    -- Avatar
    local avatar = vgui.Create("AvatarImage", infoPanel)
    avatar:SetSize(45, 45)
    avatar:SetPos(8, 8)
    avatar:SetSteamID(targetSteamID64, 64)
    
    -- Label Duree
    local durationLabel = vgui.Create("DLabel", frame)
    durationLabel:SetPos(15, 135)
    durationLabel:SetSize(w - 30, 20)
    durationLabel:SetText("Duree (en minutes)")
    durationLabel:SetTextColor(Color(200, 200, 200))
    durationLabel:SetFont("DermaDefaultBold")
    
    -- Input Duree
    local durationEntry = vgui.Create("DTextEntry", frame)
    durationEntry:SetPos(15, 155)
    durationEntry:SetSize(w - 30, 35)
    durationEntry:SetPlaceholderText("Ex: 5, 10, 30...")
    durationEntry:SetNumeric(true)
    durationEntry:SetFont("DermaDefault")
    durationEntry.Paint = function(s, pw, ph)
        draw.RoundedBox(4, 0, 0, pw, ph, Color(40, 45, 55, 255))
        s:DrawTextEntryText(Color(255, 255, 255), Color(100, 150, 255), Color(255, 255, 255))
    end
    
    -- Label Raison
    local reasonLabel = vgui.Create("DLabel", frame)
    reasonLabel:SetPos(15, 200)
    reasonLabel:SetSize(w - 30, 20)
    reasonLabel:SetText("Raison")
    reasonLabel:SetTextColor(Color(200, 200, 200))
    reasonLabel:SetFont("DermaDefaultBold")
    
    -- Input Raison
    local reasonEntry = vgui.Create("DTextEntry", frame)
    reasonEntry:SetPos(15, 220)
    reasonEntry:SetSize(w - 30, 35)
    reasonEntry:SetPlaceholderText("Raison de la sanction...")
    reasonEntry:SetFont("DermaDefault")
    reasonEntry.Paint = function(s, pw, ph)
        draw.RoundedBox(4, 0, 0, pw, ph, Color(40, 45, 55, 255))
        s:DrawTextEntryText(Color(255, 255, 255), Color(100, 150, 255), Color(255, 255, 255))
    end
    
    -- Bouton Envoyer en Jail
    local jailBtn = vgui.Create("DButton", frame)
    jailBtn:SetPos(15, h - 60)
    jailBtn:SetSize(w - 30, 45)
    jailBtn:SetText("")
    jailBtn.Paint = function(s, bw, bh)
        local col = s:IsHovered() and Color(200, 80, 80) or Color(150, 60, 60)
        if s:IsDown() then col = Color(120, 40, 40) end
        draw.RoundedBox(6, 0, 0, bw, bh, col)
        
        -- Icon cadenas
        surface.SetDrawColor(255, 255, 255)
        surface.SetMaterial(Material("icon16/lock.png"))
        surface.DrawTexturedRect(bw/2 - 60, bh/2 - 8, 16, 16)
        
        draw.SimpleText("ENVOYER EN JAIL", "DermaDefaultBold", bw/2 - 35, bh/2, Color(255, 255, 255), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    jailBtn.DoClick = function()
        local duration = tonumber(durationEntry:GetValue())
        local reason = reasonEntry:GetValue()
        
        if not duration or duration <= 0 then
            surface.PlaySound("buttons/button10.wav")
            notification.AddLegacy("Veuillez entrer une duree valide !", NOTIFY_ERROR, 3)
            return
        end
        
        if not reason or reason == "" then
            surface.PlaySound("buttons/button10.wav")
            notification.AddLegacy("Veuillez entrer une raison !", NOTIFY_ERROR, 3)
            return
        end
        
        -- Envoie au serveur
        net.Start("SJail:JailPlayer")
        net.WriteString(targetSteamID)
        net.WriteUInt(duration, 16)
        net.WriteString(reason)
        net.SendToServer()
        
        surface.PlaySound("buttons/button14.wav")
        frame:Close()
        
        -- Ferme le scoreboard si ouvert
        if escore2 and escore2.Close then
            escore2:Close()
        end
    end
end

print("[SJail] cl_scoreboard.lua charge")
]=])


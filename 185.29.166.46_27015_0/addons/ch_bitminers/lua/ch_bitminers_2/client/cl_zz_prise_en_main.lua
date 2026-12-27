-- oink.industries
-- lua source: addons/ch_bitminers/lua/ch_bitminers_2/client/cl_zz_prise_en_main.lua
-- Military RP : viseur « main », aperçu de pose et port visible des machines Bitminers.
-- Voir shared/sh_zz_prise_en_main.lua pour le fonctionnement et les réglages.
local M = CH_Bitminers.Mains
local C = M.Config

-- Icônes (Material Design Icons, licence Apache 2.0), 128 px blanc sur transparent.
-- Elles sont écrites une fois dans data/ puis chargées comme matériau : aucun fichier à télécharger.
local ICONES_B64 = {
	viser = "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",
	porter = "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",
	brancher = "iVBORw0KGgoAAAANSUhEUgAAAIAAAACACAYAAADDPmHLAAAABmJLR0QA/wD/AP+gvaeTAAACw0lEQVR4nO3dv46NYRRG8fUqKCRoqIReodKIf5VEp1JQKcQViNsQiQaFWkSh0SMxhZY7cAFCSFRbMQqFMBhnv9/3rF8/mefMXvnmFGcyIEmSJEmSJEmSJEmS1KSqrtTOXVnb9/9f9nQPUC8DCGcA4QwgnAGEM4BwBhDOAMIZQDgDCGcA4QwgnAGEM4BwBhDOAMIZQDgDCGcA4Qwg3Oge8CtVdQC4DJwATgMXdvilW8D7XZ5z9PuGnXjxfcM74NkY49Mub1m3qjpSVQ+q6ssffBJ3Vl+q6n5VHe7+uf7MdE+A2v5I9UPgYPeWXfYBuDHGeNo95EdTvQeoqtvAY9Z3fIBDwJOqutU95EfTPAGq6jrwqHvHhtwcYzzsHgGTBFBVJ4E3wN7uLRvyFTg1xnjbPWSWXwF3yTk+wD62X3O79idAVZ0FXnXvaHJmjPG6c8AMT4Br3QMaXe0eMEMAZ7sHNDrXPWCGAI51D2h0vHvADO8BqntDpzFG6w1meAKokQGEM4BwBhDOAMIZQDgDCGcA4QwgnAGEM4BwBhDOAMIZQDgDCGcA4QwgnAGEM4BwBhDOAMIZQDgDCGcA4QwgnAGEM4BwBhBuhgC2ugc0an/tMwRwEXjZPaLBFnCpe0T7n4cDVNV+4DlwvnvLhmwBl8YYH7uHTBEAREUwzfFhogAgIoKpjg+TBQCrjmC648OEAcAqI5jy+DBpALCqCKY9PkwcAKwigqmPD5MHAIuOYPrjwwICgEVGsIjjw0ICgEVFsJjjw4ICgEVEsKjjw8ICgKkjWNzxF6uq9lfVi83936ffel3b/+FMm1LzRODxu1R/BB6/W2MEHn8WDRGs5vgzfCLon40xPgP3Nvgt76zl3f4qAtDfM4BwBhDOAMIZQDgDCGcA4QwgnAGEM4BwBhDOAMIZQDgDCGcAkiRJkiRJkiRJkiRJK/MNeslJfHZ1ZRYAAAAASUVORK5CYII=",
	poser = "iVBORw0KGgoAAAANSUhEUgAAAIAAAACACAYAAADDPmHLAAAABmJLR0QA/wD/AP+gvaeTAAAElElEQVR4nO3dz4vUdRzH8ee77GBBkdqloFNgRVnQoSQoEhKR6BB4SYg8RF1CqFP/hIF1sJBuEdbBW4RmUXTwFCFUZqcudtjELQq2XPbVYfcQ5M46833Pdz4/Xo+LB+X9+e68n87MfllHMDMzMzMzMzMzMzMzMzMzs9bE2AdKegx4DdgH3AtsG/saCrMK/AJ8AZyIiG/HPHy0ACTdCrwDHBnz3MoIeB84GhF/j3HgKIuQtB04Czw5xnkNOAM8FxHX5n3QTfM+QFIAJ/Hyp7EfeG+Mg+YeAPAW8OII57TmiKTX533IXF8CJD0PnGbz0I4D38zzGgq3EzgGbN/k91eBgxFxdrxLSiLpfknL2tzpjZeHrknaL2llwuP0u6QHF32dU5G0Q9LPE76oHyTdvujrLIWkFyStTni8Lkq6c9HXeUMkbZN0bsIXc0XSfYu+ztJIelnS2oTH7Yyk8u+ZSHp3whexKunAoq+xVJKOTnjsJOnt7DNTX4MlvQqcmPBHPgM+yDyzQW8Cj0/4/Vci4mTWYWkBSHoK+By4JWumXdc/wLMR8XXGsJQAJN0DfAfsyphnW1oCHo2Iy0MHZd0IOo6XP6a7gJT3A4OfASQ9BFzImGVTEfBwRHw/ZEjGM8BLePmLEMDhoUMyAng6YYbN5pmhAzJeApaBO4bOsZlcjYgdQwZkBLCWMcdmshYRNw8ZkPES4OUvzuD9jfHzAFYwB9A5B9A5B9A5B9A5B9A5B9A5B9A5B9A5B9A5B9A5B9A5B9A5B9A5B9A5B9A5B9C58v+x4WyOAeeTZz4BvJE8c+FaDeB8RHySOVBS5rhi+CWgcw6gcw6gcw6gcw6gcw6gcw6gcw6gcw7AhtniY82m8efGB001TdJerX/6Z4qh11PSM8BtwKctRyBpL+sflVfMp6SWFAA0HEGJy4fyAoAGIyh1+VBmANBQBCUvH8oNABqIoPTlQ9kBQMUR1LB8KD8AqDCCWpYPdQQAFUVQ0/KhngCggghqWz7UFQAUHEGNy4f6AoACI6h1+VBnAFBQBDUvH+oNAAqIoPblQ90BwAIjaGH5UH8AsIAIWlk+tBEAjBhBS8uHdgKAESJobfnQVgAwxwhaXD60FwDMIYJWlw9tBgCJEbS8fGg3AEiIoPXlQ9sBwIAIelg+tB8AzBBBL8uHPgKAKSLoafnQTwBwAxH0tnzoKwCYEEGPy4f+AoDrRNDr8iHnfw6t9eOz/gIOAteoePkRMWiHPQcA8MfGr1UuHxxA94YG0ON7APsPB9A5B9A5B9A5B9A5B9C5jAD8beDirA0dkBHAcsIMm83VoQMyAvgxYYbN5uLQARkBnEuYYbMZ/Nhn3ArezfqzwOBZNpU14IGIuDRkyOBngIj4Cfh46Byb2qmhy4ekv7WS7gYuADsz5tmWloBHIuLXoYNS7gNExGXgELCSMc8mWgEOZSwfEm8ERcSXrP+AxZWsmfY/vwEHIuKrrIGpdwI3ItgDnMI3iDKtAR8BezKXD3N8577x3cFhYB+wG9g1r7MatQRcYv1bvQ8z3vCZmZmZmZmZmZmZmZmZmZlZH/4FwTEsfcufw04AAAAASUVORK5CYII=",
	verrou = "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",
	impossible = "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",
}

local icones = {}
file.CreateDir("ch_bitminers/mains")
for nom, b64 in pairs(ICONES_B64) do
	local chemin = "ch_bitminers/mains/" .. nom .. ".png"
	local donnees = util.Base64Decode(b64)
	if donnees and file.Size(chemin, "DATA") ~= #donnees then file.Write(chemin, donnees) end
	icones[nom] = Material("../data/" .. chemin, "smooth mips")
end

-- Charte du HUD Paradox.
local COUL = {
	fond = Color(16, 20, 25, 215),
	bord = Color(82, 99, 113, 160),
	texte = Color(242, 246, 249, 255),
	meta = Color(175, 191, 204, 255),
	touche = Color(32, 42, 52, 240),
	ok = Color(118, 201, 128, 255),
	non = Color(226, 86, 72, 255),
	attention = Color(232, 178, 72, 255),
}

local function polices()
	local h = ScrH() / 1080
	surface.CreateFont("CHB.Mains.Nom", {font = "Barlow Condensed SemiBold", size = math.max(14, math.Round(22 * h)), weight = 600, extended = true, antialias = true})
	surface.CreateFont("CHB.Mains.Action", {font = "Barlow Condensed SemiBold", size = math.max(12, math.Round(19 * h)), weight = 600, extended = true, antialias = true})
	surface.CreateFont("CHB.Mains.Touche", {font = "JetBrains Mono Medium", size = math.max(10, math.Round(14 * h)), weight = 500, extended = true, antialias = true})
end
polices()
hook.Add("OnScreenSizeChanged", "CH_Bitminers.Mains.Polices", polices)

local function cercle(x, y, rayon, couleur, segments)
	segments = segments or 40
	local poly = {}
	for i = 0, segments - 1 do
		local a = math.rad(i / segments * -360)
		poly[#poly + 1] = {x = x + math.sin(a) * rayon, y = y + math.cos(a) * rayon}
	end
	draw.NoTexture()
	surface.SetDrawColor(couleur)
	surface.DrawPoly(poly)
end

local function anneau(x, y, rayon, epaisseur, couleur)
	surface.SetDrawColor(couleur)
	for i = 0, epaisseur - 1 do
		surface.DrawCircle(x, y, rayon - i, couleur.r, couleur.g, couleur.b, couleur.a)
	end
end

-- Ligne « [TOUCHE] action », centrée sur cx. Renvoie la hauteur utilisée.
local function ligneAction(cx, y, touche, texte, couleur)
	surface.SetFont("CHB.Mains.Touche")
	local tw, th = surface.GetTextSize(touche)
	surface.SetFont("CHB.Mains.Action")
	local aw, ah = surface.GetTextSize(texte)
	local padX, ecart = 6, 7
	local largeur = (touche ~= "" and (tw + padX * 2 + ecart) or 0) + aw
	local x = cx - largeur * 0.5
	local hauteur = math.max(th + 6, ah)

	if touche ~= "" then
		draw.RoundedBox(4, x, y + (hauteur - th - 6) * 0.5, tw + padX * 2, th + 6, COUL.touche)
		surface.SetDrawColor(COUL.bord)
		surface.DrawOutlinedRect(x, y + (hauteur - th - 6) * 0.5, tw + padX * 2, th + 6, 1)
		draw.SimpleText(touche, "CHB.Mains.Touche", x + padX, y + hauteur * 0.5, COUL.texte, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		x = x + tw + padX * 2 + ecart
	end
	draw.SimpleTextOutlined(texte, "CHB.Mains.Action", x, y + hauteur * 0.5, couleur or COUL.texte, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 1, Color(0, 0, 0, 160))
	return hauteur
end

-- string.upper ne connaît pas les lettres accentuées (UTF-8) : « Étagère » donnait « ÉTAGèRE ».
local ACCENTS = {["à"] = "À", ["â"] = "Â", ["ä"] = "Ä", ["ç"] = "Ç", ["é"] = "É", ["è"] = "È", ["ê"] = "Ê", ["ë"] = "Ë",
	["î"] = "Î", ["ï"] = "Ï", ["ô"] = "Ô", ["ö"] = "Ö", ["ù"] = "Ù", ["û"] = "Û", ["ü"] = "Ü", ["œ"] = "Œ"}
local function majuscules(texte)
	return (string.upper(texte):gsub("[\195\197][\128-\191]", ACCENTS))
end

-- Viseur : icône dans un disque au centre, nom et actions dessous.
local function viseur(icone, couleur, nom, actions)
	local cx, cy = ScrW() * 0.5, ScrH() * 0.5
	local s = ScrH() / 1080
	local rayon = math.Round(27 * s)

	cercle(cx, cy, rayon, COUL.fond)
	anneau(cx, cy, rayon, math.max(2, math.Round(2 * s)), couleur)

	local taille = math.Round(30 * s)
	surface.SetMaterial(icones[icone])
	surface.SetDrawColor(couleur)
	surface.DrawTexturedRect(cx - taille * 0.5, cy - taille * 0.5, taille, taille)

	local y = cy + rayon + math.Round(10 * s)
	if nom then
		draw.SimpleTextOutlined(majuscules(nom), "CHB.Mains.Nom", cx, y, COUL.texte, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, Color(0, 0, 0, 170))
		surface.SetFont("CHB.Mains.Nom")
		local _, h = surface.GetTextSize("A")
		y = y + h + math.Round(4 * s)
	end
	for _, a in ipairs(actions) do
		y = y + ligneAction(cx, y, a[1], a[2], a[3]) + math.Round(4 * s)
	end
end

local function metres(u)
	return string.format("%.1f m", u * 0.0254):gsub("%.", ",")
end

-- État courant (calculé une fois par image, partagé entre le viseur, l'aperçu et la surbrillance).
local etat = {}

local function calculerEtat()
	etat = {}
	local ply = LocalPlayer()
	if not IsValid(ply) or not ply:Alive() or ply:InVehicle() or not M.ADesMains(ply) then return end

	local porte = M.Porte(ply)
	if not porte then
		local vise = M.Vise(ply, C.PorteePrise)
		if not M.EstGerable(vise) or IsValid(vise:GetNW2Entity("CHB_Porteur")) then return end
		local proprio = vise:CPPIGetOwner()
		etat.vise = vise
		etat.interdit = C.ProprietaireSeul and IsValid(proprio) and proprio ~= ply and not ply:IsSuperAdmin()
		return
	end

	etat.porte = porte
	if M.EstMachine(porte) then
		local ok, pos, ang, raison, rienVise = M.Pose(ply, porte, ply:GetNW2Float("CHB_Rotation", 0))
		etat.pose = {ok = ok, pos = pos, ang = ang, raison = raison, rienVise = rienVise}
	else
		local cible = M.Vise(ply, C.PorteeBranchement, {ply, porte})
		if M.EstMachine(cible) then
			etat.cible = cible
			etat.compatible = M.EstCompatible(porte, cible)
			if etat.compatible then
				etat.prise, etat.ecart = M.PriseOK(porte, cible)
			end
		end
	end
end

hook.Add("HUDPaint", "CH_Bitminers.Mains.Viseur", function()
	calculerEtat()

	if etat.vise then
		if etat.interdit then
			viseur("verrou", COUL.non, M.Nom(etat.vise), {{"", "Ne vous appartient pas", COUL.non}})
		else
			local action = M.EstMachine(etat.vise) and "Prendre" or "Prendre en main"
			if IsValid(etat.vise:GetParent()) then action = "Débrancher et prendre" end
			viseur("viser", COUL.texte, M.Nom(etat.vise), {{"CLIC G", action}})
		end
	elseif etat.pose then
		local p = etat.pose
		if p.ok then
			viseur("poser", COUL.ok, M.Nom(etat.porte), {{"CLIC G", "Poser et fixer au sol"}, {"CLIC D", "Tourner"}})
		else
			viseur("impossible", COUL.non, M.Nom(etat.porte), {{"", p.raison or "Impossible de poser ici", COUL.non}, {"CLIC D", "Tourner"}})
		end
	elseif etat.porte then
		local nom = M.Nom(etat.porte)
		if etat.cible and etat.compatible and etat.prise then
			viseur("brancher", COUL.ok, nom, {{"CLIC G", M.Verbe(etat.porte:GetClass()) .. " : " .. M.Nom(etat.cible)}, {"CLIC D", "Lâcher"}})
		elseif etat.cible and etat.compatible then
			viseur("impossible", COUL.non, nom, {{"", "Câble trop court : " .. metres(etat.ecart) .. " de trop", COUL.non}, {"CLIC D", "Lâcher"}})
		elseif etat.cible then
			viseur("impossible", COUL.attention, nom, {{"", "Ne va pas sur : " .. M.Nom(etat.cible), COUL.attention}, {"CLIC D", "Lâcher"}})
		else
			viseur("porter", COUL.texte, nom, {{"", "Visez une machine pour brancher", COUL.meta}, {"CLIC G", "Lâcher"}})
		end
	end
end)

-- Le menu des armes ne s'ouvre pas pendant le port (il est en priorité basse, donc après ce crochet).
-- Le refus lui-même est dans le fichier partagé (PlayerSwitchWeapon).
local prochainAvis = 0
hook.Add("PlayerBindPress", "CH_Bitminers.Mains.Blocage", function(ply, bind, presse)
	if not presse then return end
	if bind ~= "invnext" and bind ~= "invprev" and bind ~= "lastinv" and not string.match(bind, "^slot%d+$") then return end
	local ent = M.Porte(ply)
	if not ent or not M.ADesMains(ply) or M.ChangementImpose(ply) or ply:InVehicle() then return end

	if prochainAvis <= RealTime() then
		prochainAvis = RealTime() + 2
		if ParadoxMRP and ParadoxMRP.Toast then ParadoxMRP.Toast(M.TexteBlocage(ent), "warning", 3, "Objet porté") end
	end
	return true
end)

-- Surbrillance de la machine visée avec une pièce en main.
hook.Add("PreDrawHalos", "CH_Bitminers.Mains.Surbrillance", function()
	if IsValid(etat.cible) then
		local couleur = (etat.compatible and etat.prise) and COUL.ok or (etat.compatible and COUL.non or COUL.attention)
		halo.Add({etat.cible}, couleur, 2, 2, 1, true, false)
	elseif IsValid(etat.vise) and not etat.interdit then
		halo.Add({etat.vise}, Color(242, 246, 249, 120), 1, 1, 1, true, false)
	end
end)

-- Aperçu de pose : copie fantôme de la machine (mêmes modules visibles) et emprise au sol.
local fantome

local function preparerFantome(ent)
	if IsValid(fantome) and fantome.Source == ent and fantome:GetModel() == ent:GetModel() then return fantome end
	if IsValid(fantome) then fantome:Remove() end
	fantome = ClientsideModel(ent:GetModel(), RENDERGROUP_TRANSLUCENT)
	if not IsValid(fantome) then return end
	fantome.Source = ent
	fantome:SetNoDraw(true)
	fantome:SetSkin(ent:GetSkin())
	fantome:SetModelScale(ent:GetModelScale(), 0)
	for _, groupe in ipairs(ent:GetBodyGroups() or {}) do
		fantome:SetBodygroup(groupe.id, ent:GetBodygroup(groupe.id))
	end
	return fantome
end

hook.Add("PostDrawTranslucentRenderables", "CH_Bitminers.Mains.Apercu", function(profondeur, ciel)
	if profondeur or ciel then return end
	local p = etat.pose
	if not p or p.rienVise or not IsValid(etat.porte) then
		if IsValid(fantome) then fantome:Remove() fantome = nil end
		return
	end

	local f = preparerFantome(etat.porte)
	if not IsValid(f) then return end
	local couleur = p.ok and COUL.ok or COUL.non

	f:SetPos(p.pos)
	f:SetAngles(p.ang)
	f:SetupBones()
	render.SuppressEngineLighting(true)
	render.SetColorModulation(couleur.r / 255, couleur.g / 255, couleur.b / 255)
	render.SetBlend(0.4)
	f:DrawModel()
	render.SetBlend(1)
	render.SetColorModulation(1, 1, 1)
	render.SuppressEngineLighting(false)

	local mins, maxs = etat.porte:OBBMins(), etat.porte:OBBMaxs()
	render.DrawWireframeBox(p.pos, p.ang, Vector(mins.x, mins.y, mins.z), Vector(maxs.x, maxs.y, mins.z + 1), couleur, true)
end)

-- Pour le porteur, l'objet suit ses mouvements prédits à chaque image (pas de retard réseau).
local suivi
hook.Add("Think", "CH_Bitminers.Mains.Lissage", function()
	local ply = LocalPlayer()
	local ent = IsValid(ply) and M.Porte(ply)
	if IsValid(suivi) and suivi ~= ent then
		suivi:SetRenderOrigin(nil)
		suivi:SetRenderAngles(nil)
		suivi = nil
	end
	if not ent then return end
	-- Vu de l'extérieur, ce sont les mains du modèle qui placent l'objet (plus bas).
	if ply:ShouldDrawLocalPlayer() then return end
	local pos, ang = M.PositionPortee(ply, ent)
	ent:SetRenderOrigin(pos)
	ent:SetRenderAngles(ang)
	suivi = ent
end)

-- Vu de l'extérieur, une petite pièce est dans la main droite du porteur ; une machine est portée à
-- deux mains devant lui, en miniature (affichage seulement : sa physique et sa taille côté serveur ne
-- changent pas). Ce qui est fixé dessus (modules, prises branchées) est réduit avec elle et la suit.
local OS_MAIN = "ValveBiped.Bip01_R_Hand"
local OS_GAUCHE = "ValveBiped.Bip01_L_Hand"
local PAUME = Vector(4, -1.5, 0) -- centre du poing fermé dans le repère de l'os de la main
local enMain, reduits = {}, {}
local function paume(ply, os)
	local id = ply:LookupBone(os or OS_MAIN)
	local m = id and ply:GetBoneMatrix(id)
	if not m then return end
	return (LocalToWorld(PAUME, angle_zero, m:GetTranslation(), m:GetAngles()))
end

-- Réduit (échelle) ou rend sa taille (nil) à une entité, à l'affichage. Écrans et textes, dessinés en
-- taille réelle, sont éteints pendant le port : modèle seul.
local function reduire(ent, echelle)
	if echelle then
		local m = Matrix()
		m:Scale(Vector(echelle, echelle, echelle))
		ent:EnableMatrix("RenderMultiply", m)
		if ent.CHB_Dessin == nil then
			ent.CHB_Dessin = {ent.Draw or false, ent.DrawTranslucent or false}
			ent.Draw = function(s) s:DrawModel() end
			ent.DrawTranslucent = ent.CHB_Dessin[2] and function(s) s:DrawModel() end or nil
		end
	else
		ent:DisableMatrix("RenderMultiply")
		ent:SetRenderOrigin(nil)
		ent:SetRenderAngles(nil)
		if ent.CHB_Dessin ~= nil then
			ent.Draw = ent.CHB_Dessin[1] or nil
			ent.DrawTranslucent = ent.CHB_Dessin[2] or nil
			ent.CHB_Dessin = nil
		end
	end
end

-- Les enfants suivent la miniature dessinée (le serveur a déjà rapproché leur position locale).
local function placerEnfants(ent, pos, ang)
	local echelle = reduits[ent]
	if not echelle then return end
	for _, enfant in ipairs(ent:GetChildren()) do
		if IsValid(enfant) then
			local p, a = LocalToWorld(enfant:GetLocalPos(), enfant:GetLocalAngles(), pos, ang)
			enfant:SetRenderOrigin(p)
			enfant:SetRenderAngles(a)
			if not enfant.CHB_Reduit then
				reduire(enfant, echelle)
				enfant.CHB_Reduit = ent
			end
		end
	end
end

-- Ajustement visuel des deux bras. Les matrices sont recalculées à chaque pose du joueur.
local function centrePortage(ply, ent)
    local pos, ang = M.PositionPortee(ply, ent)
    return LocalToWorld(ent:OBBCenter() * M.Echelle(ent), angle_zero, pos, ang)
end

local function pivoter(ply, id, origine, destination, axe, cible, limite)
    local rotation = Matrix()
    if axe then
        local a, b = axe:GetNormalized(), cible:GetNormalized()
        local normal = a:Cross(b)
        if normal:LengthSqr() > 0.000001 then
            local angle = Angle()
            angle:RotateAroundAxis(normal:GetNormalized(), math.deg(math.acos(math.Clamp(a:Dot(b), -1, 1))))
            rotation:SetAngles(angle)
        end
    end
    rotation:SetTranslation(destination - rotation * origine)
    local function appliquer(i)
        if i == limite then return end
        local mat = ply:GetBoneMatrix(i)
        if mat then ply:SetBoneMatrix(i, rotation * mat) end
        for _, enfant in ipairs(ply:GetChildBones(i) or {}) do appliquer(enfant) end
    end
    appliquer(id)
end

local function ajusterBras(ply, cote, prise, exterieur)
    local prefixe = "ValveBiped.Bip01_" .. cote .. "_"
    local bras, avant, main = ply:LookupBone(prefixe.."UpperArm"), ply:LookupBone(prefixe.."Forearm"), ply:LookupBone(prefixe.."Hand")
    if not bras or not avant or not main then return end
    local a, b, c = ply:GetBoneMatrix(bras), ply:GetBoneMatrix(avant), ply:GetBoneMatrix(main)
    if not a or not b or not c then return end
    local epaule, coude, poignet = a:GetTranslation(), b:GetTranslation(), c:GetTranslation()
    local l, r = epaule:Distance(coude), coude:Distance(poignet)
    local delta = prise - paume(ply, prefixe.."Hand") + poignet - epaule
    if math.min(l, r, delta:Length()) < 0.1 then return end
    local direction = delta:GetNormalized()
    local distance = math.Clamp(delta:Length(), math.abs(l-r)+0.01, l+r-0.01)
    local x = (distance*distance + l*l - r*r) / (2*distance)
    local pole = exterieur * 0.65 - Vector(0,0,1)
    local plan = pole - direction * pole:Dot(direction)
    if plan:LengthSqr() < 0.0001 then return end
    local articulation = epaule + direction*x + plan:GetNormalized()*math.sqrt(math.max(0,l*l-x*x))
    local fin = epaule + direction*distance
    pivoter(ply, bras, epaule, epaule, coude-epaule, articulation-epaule, avant)
    pivoter(ply, avant, coude, articulation, poignet-coude, fin-articulation, main)
    pivoter(ply, main, poignet, fin)
end

local function priseDouble(ply)
    local ent = M.Porte(ply)
    if not ent or M.Facon(ent) ~= "deux" then return end
    local centre = centrePortage(ply, ent)
    local axe = Angle(0, ply:EyeAngles().y, 0):Right()
    local largeur, profondeur = M.LargeurPortee(ent)
    local ecart = largeur * 0.5 + 0.6
    -- Prise sur la partie proche des deux flancs, à portée des avant-bras.
    centre = centre - Angle(0, ply:EyeAngles().y, 0):Forward() * math.min(profondeur * 0.32, 9)
    ajusterBras(ply, "R", centre + axe*ecart, axe)
    ajusterBras(ply, "L", centre - axe*ecart, -axe)
end

hook.Add("PrePlayerDraw", "CH_Bitminers.Mains.Ajuster", function(ply)
    local ent = M.Porte(ply)
    local actif = ent and M.Facon(ent) == "deux"
    if ply.CHB_IK and (not actif or ply.CHB_Fonction ~= priseDouble) then
        ply:RemoveCallback("BuildBonePositions", ply.CHB_IK)
        ply.CHB_IK = nil
        ply:InvalidateBoneCache()
    end
    if actif and not ply.CHB_IK then
        ply.CHB_Fonction = priseDouble
        ply.CHB_IK = ply:AddCallback("BuildBonePositions", priseDouble)
        ply:InvalidateBoneCache()
    end
end)

hook.Add("PostPlayerDraw", "CH_Bitminers.Mains.DansLaMain", function(ply)
	local ent = M.Porte(ply)
	if not ent then return end
	local lacet = ply:EyeAngles().y
	local ang, pos
	if M.Facon(ent) == "deux" then
		pos, ang = M.PositionPortee(ply, ent)
	else
		-- Petite pièce centrée dans la paume droite.
		local main = paume(ply)
		if not main then return end
		ang = Angle(0, lacet + 180, 0)
		pos = main - LocalToWorld(ent:OBBCenter() * M.Echelle(ent), angle_zero, vector_origin, ang)
	end
	ent:SetRenderOrigin(pos)
	ent:SetRenderAngles(ang)
	placerEnfants(ent, pos, ang)
	enMain[ent] = true
end)

hook.Add("Think", "CH_Bitminers.Mains.Miniature", function()
	local portes = {}
	for _, ply in ipairs(player.GetAll()) do
		local ent = M.Porte(ply)
		if ent then portes[ent] = true end
	end
	for ent in pairs(portes) do
		local echelle = M.Echelle(ent)
		if echelle < 1 and reduits[ent] ~= echelle then
			reduire(ent, echelle)
			reduits[ent] = echelle
		end
	end
	-- Fin du port : taille et dessin normaux.
	for _, liste in ipairs({reduits, enMain}) do
		for ent in pairs(liste) do
			if not portes[ent] then
				if IsValid(ent) then reduire(ent, nil) end
				liste[ent] = nil
			end
		end
	end
	-- Enfant d'une machine qui n'est plus portée, ou détaché pendant le port (prise débranchée).
	for _, enfant in ipairs(ents.GetAll()) do
		local machine = enfant.CHB_Reduit
		if machine and (not IsValid(machine) or not portes[machine] or enfant:GetParent() ~= machine) then
			reduire(enfant, nil)
			enfant.CHB_Reduit = nil
		end
	end
end)

-- Posture des bras de tous les joueurs qui portent quelque chose (vue à la troisième personne).
local POSTURES = M.Postures
local prochainePosture = 0
hook.Add("Think", "CH_Bitminers.Mains.Postures", function()
	if CurTime() < prochainePosture then return end
	prochainePosture = CurTime() + 0.2
	for _, ply in ipairs(player.GetAll()) do
		local wep = ply:GetActiveWeapon()
		if IsValid(wep) and wep:GetClass() == C.Arme and wep.SetHoldType then
			local ent = M.Porte(ply)
			local posture = ent and POSTURES[M.Facon(ent)] or "normal"
			if wep.CHB_Posture ~= posture then
				wep:SetHoldType(posture)
				wep.CHB_Posture = posture
			end
		end
	end
end)

-- Mains à la première personne : les mains du joueur (C hands de sa tenue) tiennent l'objet porté.
-- mrp_hands n'a pas de modèle de vue : on dessine nous-mêmes, dans l'espace de la caméra, les mains
-- (fusionnées sur la pose figée d'un modèle de vue HL2) et une copie de l'objet.
-- L'objet réel est caché pour le porteur tant qu'il est à la première personne.
-- Repère de vue : x vers l'avant, y vers la gauche, z vers le haut (unités).
-- « prise » = point de l'objet que la main serre, donné dans le repère de l'objet ou calculé sur sa boîte.
local VM_FACON = {
	-- Pièce tenue dans le poing droit (prise, module, bidon...), en bas à droite de l'écran.
	main = {
		poing = Vector(24, -8.5, -3.5), -- où tombe le centre du poing (repère de vue)
		ang = Angle(-8, 12, -6), -- orientation de l'objet tenu (repère de vue)
		-- Orientation propre à certaines pièces (la prise montre ses broches vers l'avant).
		angles = {ch_bitminer_power_cable = Angle(-30, 100, 0)},
		taille = 5.5, -- rayon maximal affiché (u) : une grosse pièce est réduite pour la vue seulement
	},
	-- Machine portée à deux mains devant soi, en bas de l'écran, une main sur chaque côté.
	deux = {
		centre = Vector(31, 0, -7), -- centre de la miniature (repère de vue)
		tangage = 12, -- la miniature penche un peu vers le joueur (on voit son dessus)
		taille = 15, -- rayon affiché (u) de la miniature dans la vue
		hauteurPrise = -0.15, -- hauteur des mains sur les côtés (fraction de la hauteur, depuis le centre)
		decale = {droite = Vector(0, 0.6, 0), gauche = Vector(0, -0.6, 0)}, -- retouche de chaque main
	},
}
CH_Bitminers.Mains.VM_FACON = VM_FACON

-- Poses figées : main fermée sur une grenade pour une petite pièce ; poings du SMG pour une machine.
local VM_BASE = {
	main = {modele = "models/weapons/c_grenade.mdl", seq = "idle01", cycle = 0},
	poing = {modele = "models/weapons/c_smg1.mdl", seq = "idle01", cycle = 0},
	-- Main gauche du SMG (garde-main), doigts refermés en plus (voir VM_DOIGTS).
	poingGauche = {modele = "models/weapons/c_smg1.mdl", seq = "idle01", cycle = 0, doigts = "L"},
}
CH_Bitminers.Mains.VM_BASE = VM_BASE
local VM_OS = {droite = "ValveBiped.Bip01_R_Hand", gauche = "ValveBiped.Bip01_L_Hand"}
-- Centre du poing fermé dans le repère de l'os de la main (vers les doigts, côté paume).
local VM_PAUME = {droite = Vector(3.6, -1.6, 0.4), gauche = Vector(3.6, -1.6, -0.4)}
local VM_FOV = 62
local VM_DOIGTS = {base = Angle(0, -45, 0), bout = Angle(0, -50, 0)}
local VM_ECART = Vector(0, 0, -80)
local VM_BALANCE = {retard = 10, max = 5, marche = 0.55}
local VM_CABLE = {milieu = Vector(18, -14, -14), fin = Vector(8, -16, -34), largeur = 0.9}
local MAT_CABLE = Material("cable/cable2")

local rigs, copie = {}, nil

local function supprimerRigs()
	for _, r in pairs(rigs) do
		if IsValid(r.base) then r.base:Remove() end
		if IsValid(r.mains) then r.mains:Remove() end
	end
	rigs = {}
	if IsValid(copie) then copie:Remove() end
	copie = nil
end

-- Les mains tenues reprennent les gants, les manches et la teinte de peau des mains du joueur.
-- Sans cela, un modèle neuf revient aux groupes et aux matières par défaut : les gants disparaissent.
local function suivreTenue(mains, source)
	if not IsValid(source) or source:GetModel() ~= mains:GetModel() then return end
	for id = 0, source:GetNumBodyGroups() - 1 do
		local valeur = source:GetBodygroup(id)
		if mains:GetBodygroup(id) ~= valeur then mains:SetBodygroup(id, valeur) end
	end
	for i = 0, #source:GetMaterials() - 1 do
		local matiere = source:GetSubMaterial(i) or ""
		if (mains:GetSubMaterial(i) or "") ~= matiere then mains:SetSubMaterial(i, matiere) end
	end
end

-- Un jeu de mains : pose figée de VM_BASE[pose], un seul bras visible (cote = "droite" ou "gauche").
local function rig(pose, cote, modeleMains, peau, source)
	local cle = pose .. cote
	local r = rigs[cle]
	if r and IsValid(r.base) and IsValid(r.mains) and r.modele == modeleMains then
		if r.mains:GetSkin() ~= peau then r.mains:SetSkin(peau) end
		suivreTenue(r.mains, source)
		return r
	end
	if r then
		if IsValid(r.base) then r.base:Remove() end
		if IsValid(r.mains) then r.mains:Remove() end
	end
	local def = VM_BASE[pose]
	local base = ClientsideModel(def.modele, RENDERGROUP_OPAQUE)
	if not IsValid(base) then return end
	base:SetNoDraw(true)
	local seq = base:LookupSequence(def.seq)
	base:ResetSequence(seq >= 0 and seq or 0)
	base:SetCycle(def.cycle)
	local mains = ClientsideModel(modeleMains, RENDERGROUP_OPAQUE)
	if not IsValid(mains) then base:Remove() return end
	mains:SetNoDraw(true)
	mains:SetSkin(peau)
	suivreTenue(mains, source)
	mains:SetParent(base)
	mains:AddEffects(EF_BONEMERGE)
	-- Doigts refermés (main restée entrouverte dans la pose d'origine).
	if def.doigts then
		for id = 0, base:GetBoneCount() - 1 do
			local segment = string.match(base:GetBoneName(id), "^ValveBiped%.Bip01_" .. def.doigts .. "_Finger([1-4]%d?)$")
			if segment then base:ManipulateBoneAngles(id, #segment == 1 and VM_DOIGTS.base or VM_DOIGTS.bout) end
		end
	end
	-- L'autre bras est écarté loin hors de la vue (le plan de coupe enlève le reste).
	base:SetupBones()
	local autre = base:LookupBone(cote == "droite" and "ValveBiped.Bip01_L_UpperArm" or "ValveBiped.Bip01_R_UpperArm")
	if autre then base:ManipulateBonePosition(autre, VM_ECART) end
	r = {base = base, mains = mains, modele = modeleMains, os = VM_OS[cote], cote = cote}
	rigs[cle] = r
	return r
end

local function preparerCopie(ent)
	if IsValid(copie) and copie.Source == ent and copie:GetModel() == ent:GetModel() then return copie end
	if IsValid(copie) then copie:Remove() end
	copie = ClientsideModel(ent:GetModel(), RENDERGROUP_OPAQUE)
	if not IsValid(copie) then return end
	copie.Source = ent
	copie:SetNoDraw(true)
	copie:SetSkin(ent:GetSkin())
	for _, groupe in ipairs(ent:GetBodyGroups() or {}) do
		copie:SetBodygroup(groupe.id, ent:GetBodygroup(groupe.id))
	end
	return copie
end

-- Place le jeu de mains pour que le centre de son poing tombe sur cible (monde), le bras orienté comme angRig.
-- La pose est figée : la position du poing dans le repère du modèle est mesurée une fois puis réutilisée
-- (les os d'un modèle client ne sont recalculés qu'au dessin suivant).
local function placerRig(r, cible, angRig)
	if not r.poingLocal then
		local id = r.base:LookupBone(r.os)
		local m = id and r.pos and r.base:GetBoneMatrix(id)
		if m then
			local poing = LocalToWorld(VM_PAUME[r.cote], angle_zero, m:GetTranslation(), m:GetAngles())
			r.mesures = (r.mesures or 0) + 1
			if r.mesures >= 3 then r.poingLocal = WorldToLocal(poing, angle_zero, r.pos, r.ang) end
		end
	end
	local decale = r.poingLocal and LocalToWorld(r.poingLocal, angle_zero, vector_origin, angRig) or vector_origin
	r.pos, r.ang = cible - decale, Angle(angRig)
	r.base:SetPos(r.pos)
	r.base:SetAngles(r.ang)
	r.base:InvalidateBoneCache()
	r.base:SetupBones()
	return r.poingLocal ~= nil
end

-- Pose l'objet (copie) pour que son point local « prise » tombe sur cible (monde), avec l'angle ang.
local function placerObjet(objet, prise, cible, ang, echelle)
	local decale = LocalToWorld(prise * echelle, angle_zero, vector_origin, ang)
	objet:SetPos(cible - decale)
	objet:SetAngles(ang)
end

local function premierePersonne(ply)
	return not ply:ShouldDrawLocalPlayer() and GetViewEntity() == ply
end

-- L'objet réel est caché pour son porteur à la première personne (la copie tenue le remplace).
local cache
hook.Add("PreRender", "CH_Bitminers.Mains.CacherPorte", function()
	local ply = LocalPlayer()
	local ent = IsValid(ply) and M.Porte(ply)
	local cacher = ent and premierePersonne(ply) and M.ADesMains(ply)
	if IsValid(cache) and (cache ~= ent or not cacher) then
		cache:SetNoDraw(false)
		for _, enfant in ipairs(cache:GetChildren()) do if IsValid(enfant) then enfant:SetNoDraw(false) end end
		cache = nil
	end
	if cacher then
		-- Ce qui est fixé dessus (modules, prises) est caché avec lui.
		ent:SetNoDraw(true)
		for _, enfant in ipairs(ent:GetChildren()) do if IsValid(enfant) then enfant:SetNoDraw(true) end end
		cache = ent
	end
end)

-- Balancement : la prise suit le regard avec un petit retard lissé et bouge un peu à la marche.
local angLisse, phase = nil, 0
local function balancement(ply, oeil, angOeil)
	local dt = math.min(FrameTime(), 0.1)
	angLisse = angLisse and LerpAngle(math.min(1, dt * VM_BALANCE.retard), angLisse, angOeil) or Angle(angOeil)
	local ecart = angLisse - angOeil
	ecart:Normalize()
	local mx = VM_BALANCE.max
	ecart.p, ecart.y, ecart.r = math.Clamp(ecart.p, -mx, mx), math.Clamp(ecart.y, -mx, mx), 0
	angLisse = angOeil + ecart
	local angBase = angOeil + ecart * 0.7

	local vitesse = ply:OnGround() and ply:GetVelocity():Length2D() or 0
	local force = math.min(vitesse / 120, 1.4) * VM_BALANCE.marche
	phase = (phase + dt * (4 + vitesse * 0.035)) % (math.pi * 2)
	local pas = Vector(0, math.sin(phase) * 1.4 * force, -math.abs(math.cos(phase)) * 1.2 * force)
	return LocalToWorld(pas, angle_zero, oeil, angBase), angBase
end

-- Boîte englobante -> points utiles.
local function centreBoite(ent)
	return (ent:OBBMins() + ent:OBBMaxs()) * 0.5
end

hook.Add("PreDrawViewModels", "CH_Bitminers.Mains.Vue", function()
	local ply = LocalPlayer()
	local ent = IsValid(ply) and M.Porte(ply)
	if not ent or not premierePersonne(ply) or not M.ADesMains(ply) then
		if next(rigs) or copie then supprimerRigs() end
		angLisse = nil
		return
	end

	local mainsJoueur = ply:GetHands()
	local modeleMains = IsValid(mainsJoueur) and mainsJoueur:GetModel() or "models/weapons/c_arms_citizen.mdl"
	local peau = IsValid(mainsJoueur) and mainsJoueur:GetSkin() or 0
	local facon = M.Facon(ent)
	local reglage = VM_FACON[facon]
	local objet = preparerCopie(ent)
	if not reglage or not IsValid(objet) then return end

	local oeil, angOeil = EyePos(), EyeAngles()
	local base, angBase = balancement(ply, oeil, angOeil)
	local mins, maxs = ent:OBBMins(), ent:OBBMaxs()
	local aDessiner, cable = {}, nil

	if facon == "main" then
		-- Petite pièce dans le poing fermé (pose de la grenade) ; réduite pour la vue si elle est grosse.
		local echelle = math.min(1, reglage.taille / math.max(ent:BoundingRadius(), 0.1))
		local poing = LocalToWorld(reglage.poing, angle_zero, base, angBase)
		local _, ang = LocalToWorld(vector_origin, reglage.angles[ent:GetClass()] or reglage.ang, base, angBase)
		objet:SetModelScale(echelle, 0)
		placerObjet(objet, centreBoite(ent), poing, ang, echelle)
		local r = rig("main", "droite", modeleMains, peau, mainsJoueur)
		if r and placerRig(r, poing, angBase) then aDessiner[#aDessiner + 1] = r end
		if M.Cables[ent:GetClass()] then
			-- Le câble part de l'arrière de la prise et retombe sous la main (le vrai câble suit l'objet caché).
			local c = centreBoite(ent)
			local arriere = LocalToWorld(Vector(mins.x, c.y, c.z) * echelle, angle_zero, objet:GetPos(), ang)
			cable = {arriere, LocalToWorld(VM_CABLE.milieu, angle_zero, base, angBase), LocalToWorld(VM_CABLE.fin, angle_zero, base, angBase)}
		end
	elseif facon == "deux" then
		-- Machine à deux mains : miniature centrée en bas de l'écran, un poing serré sur chaque côté.
		local echelle = math.min(1, reglage.taille / math.max(ent:BoundingRadius(), 0.1))
		local cadrage = Vector(reglage.centre)
        local demiVue = cadrage.x * math.tan(math.rad(VM_FOV * 0.5)) * ScrH() / ScrW()
        local basPrise = (maxs.z - mins.z) * echelle * math.abs(reglage.hauteurPrise)
        cadrage.z = math.max(cadrage.z, -demiVue * 0.78 + basPrise)
        local centre = LocalToWorld(cadrage, angle_zero, base, angBase)
        local _, ang = LocalToWorld(vector_origin, Angle(reglage.tangage, M.LacetObjet(ent), 0), base, angBase)
		objet:SetModelScale(echelle, 0)
		placerObjet(objet, centreBoite(ent), centre, ang, echelle)
		-- Demi-largeur de la miniature vue de face, le long de l'axe droit de l'écran.
		local taille = (maxs - mins) * echelle
		local demi = (M.LacetObjet(ent) == 90 and taille.x or taille.y) * 0.5
		local _, angTangage = LocalToWorld(vector_origin, Angle(reglage.tangage, 0, 0), base, angBase)
		local hauteur = angTangage:Up() * (taille.z * reglage.hauteurPrise)
		for _, cote in ipairs({"droite", "gauche"}) do
			local sens = cote == "droite" and 1 or -1
			local prise = centre + angBase:Right() * (demi * sens) + hauteur
				+ LocalToWorld(reglage.decale[cote], angle_zero, vector_origin, angBase)
			local r = rig(cote == "gauche" and "poingGauche" or "poing", cote, modeleMains, peau, mainsJoueur)
			if r and placerRig(r, prise, angBase) then aDessiner[#aDessiner + 1] = r end
		end
	end

	cam.Start3D(oeil, angOeil, VM_FOV, 0, 0, ScrW(), ScrH(), 1, 2000)
	render.ClearDepth()
	-- Éclairage du monde pris devant le joueur (pas celui du point où la copie flotte).
	render.SetLightingOrigin(oeil + angOeil:Forward() * 24 - Vector(0, 0, 16))
	objet:SetupBones()
	objet:DrawModel()
	if cable then
		render.SetMaterial(MAT_CABLE)
		render.StartBeam(3)
		for i, point in ipairs(cable) do render.AddBeam(point, VM_CABLE.largeur, i, color_white) end
		render.EndBeam()
	end

	-- Chaque jeu de mains ne montre qu'un bras : l'autre moitié de l'écran est coupée par un plan
	-- (replier les os de l'autre bras étirait la peau en pointes).
	for _, r in ipairs(aDessiner) do
		local normale = angOeil:Right() * (r.cote == "droite" and 1 or -1)
		local plan = normale:Dot(oeil)
		local ancienne = render.EnableClipping(true)
		render.PushCustomClipPlane(normale, plan)
		r.mains:DrawModel()
		render.PopCustomClipPlane()
		render.EnableClipping(ancienne)
	end
	cam.End3D()
end)


-- oink.industries
-- lua source: addons/custom_emplacementtool/lua/autorun/client/gred_emplacement_tool_cl.lua
--[[ Outil d'emplacement (gred_emp_tool) — cadre de chantier, sélection, confirmation. CLIENT.

     Refait le 10/11 avec LimuleLib v3 seulement (sa demande : « il faut les refaire avec la lib v3, pas
     simplement les convertir ») :
       - le cadre de chantier (nom, chrono, barre, pourcentage, constructeurs) est dessiné par UI.RoundRect et
         UI.TextMid, polices UI.Font aux tailles sûres (20 et 14), couleurs lues dans UI.Colors au dessin,
         tailles en UI.S ; le nom n'est plus mis en capitales ;
       - la question « Vous avez déjà posé… » est la fenêtre de confirmation de la lib (UI.Confirm, type
         « attention ») ;
       - plus aucun appel à l'ancienne lib (v2) : ni ses couleurs, ni ses polices, ni CreateQuery.
     Avant : draw.RoundedBox, polices et couleurs de la v2 avec une palette de secours en dur.
     Sans la lib v3 : deux lignes de texte du jeu pour le chantier, la boîte de question du jeu pour la
     confirmation. Les fenêtres (menu de construction, « Modifier ») sont dans gred_emplacement_tool_menu.lua.

     Noms des messages réseau, logique de sélection et de chantier : inchangés. ]]

gred = gred or {}
gred.EmplacementTool = gred.EmplacementTool or {}

local ET = gred.EmplacementTool

--[[ Limule.UI complète, composants compris. Appelée à chaque image par le cadre de chantier : une fois la lib
     trouvée, la réponse est gardée (la lib ne se décharge pas). L'or de lbdh_limule3 arrive après le
     chargement : les couleurs sont lues dans UI.Colors au moment de dessiner, jamais copiées ici. ]]
local COMPOSANTS = { "LimuleUIButton", "LimuleUIIconButton", "LimuleUIScroll", "LimuleUICollapse" }
local uiTrouvee

function ET.UIv3()
	if uiTrouvee then return uiTrouvee end

	local L = Limule
	if not L or not L.Booted or L.BootError then return nil end

	local UI = L.UI
	if not (UI and UI.Colors and UI.Colors.Accent and UI.Colors.Veil and UI.RoundRect and UI.Font and UI.DrawIcon
		and UI.S and UI.TextMid and UI.TextMidFit and UI.TextW and UI.Ellipsis and UI.Mix and UI.Alpha and UI.Anim
		and UI.AnimSet and UI.Sound and UI.Confirm) then
		return nil
	end

	for _, nom in ipairs(COMPOSANTS) do
		if not vgui.GetControlTable(nom) then return nil end
	end

	uiTrouvee = UI
	return UI
end

--[[ La version anglaise (lbdh_langue) traduit les textes au moment où ils sont dessinés. Deux cas lui échappent,
     traduits ici : un texte que la lib coupe avant de le dessiner (fenêtre d'UI.Confirm, texte trop long
     terminé par « … ») et un texte qu'on assemble soi-même. ]]
function ET.Tr(texte)
	local Lg = LBDH_Langue
	if Lg and Lg.T then return Lg.T(texte) end
	return texte
end

-- Repli sans la lib : une ligne dans le chat. chat.AddText lu à l'appel (echat le remplace après le chargement).
local COULEUR_PREFIXE = Color(210, 160, 50)

function ET.DireChat(texte)
	chat.AddText(COULEUR_PREFIXE, "[Emplacements] ", color_white, texte)
end

--------------------------------------------------------------------------------
-- Chantier : la pièce rougit tant qu'elle n'est pas finie, un cadre suit sa progression
--------------------------------------------------------------------------------

local function UpdateEntityColors(ent,newval)
	if not ent.ToolEntities then return end

	local val = math.Clamp(newval,0,100) / 100
	local color = Color(255,255*val,255*val,255*val)

	for k,v in pairs(ent.ToolEntities) do
		if IsValid(v) then
			v:SetColor(color)
		end
	end
end

--[[ Cadre centré sur (cx, cy), le point de l'écran au-dessus de la pièce. Même disposition qu'avant : nom à
     gauche et chrono à droite, barre, puis le pourcentage à gauche et les constructeurs à droite (seulement
     pour un chantier à plusieurs). Le chrono passe au rouge sous 30 s. ]]
local function DessinerChantier(UI, cx, cy, nom, build, restant, constructeurs, minimum)
	local S, C = UI.S, UI.Colors
	local w, h = S(350), S(98)
	local x, y = math.Round(cx - w / 2), math.Round(cy - h / 2)
	local marge = S(15)

	UI.RoundRect(x, y, w, h, S(10), C.Line)
	UI.RoundRect(x + 1, y + 1, w - 2, h - 2, S(10) - 1, C.Surface1)

	-- chrono ; sa largeur est prise sur des « 0 » : le nom n'est pas recoupé à chaque seconde
	local chrono = string.format("%01d:%02d", math.floor(restant / 60), math.floor(restant % 60))
	local policeChrono = UI.Font(20, 600)
	local largeurChrono = UI.TextW((string.gsub(chrono, "%d", "0")), policeChrono)

	UI.TextMid(chrono, policeChrono, x + w - marge, y + S(25), restant < 30 and C.Bad or C.Text2, TEXT_ALIGN_RIGHT)

	-- nom, traduit avant d'être coupé (un texte coupé ne serait plus reconnu par la version anglaise)
	local policeNom = UI.Font(20, 700)

	UI.TextMid(UI.Ellipsis(ET.Tr(nom), policeNom, w - 2 * marge - largeurChrono - S(10)), policeNom,
		x + marge, y + S(25), C.Accent)

	-- barre de progression
	local bx, by, bw, bh = x + marge, y + S(46), w - 2 * marge, S(8)
	local rempli = bw * math.Clamp(build / 100, 0, 1)

	UI.RoundRect(bx, by, bw, bh, bh, C.Surface3)
	if rempli >= 1 then
		UI.RoundRect(bx, by, math.max(rempli, bh), bh, bh, C.Accent)
	end

	local policeBas = UI.Font(14, 600)

	UI.TextMid("Construction : " .. math.Round(build) .. "%", policeBas, bx, y + S(75), C.Text)

	-- Chantier à plusieurs : sans ce rappel, la barre bloquée à 99 % avec un seul constructeur ressemble à
	-- un bug.
	if minimum > 1 then
		UI.TextMid(constructeurs .. "/" .. minimum .. " constructeurs", policeBas, bx + bw, y + S(75),
			constructeurs >= minimum and C.Text2 or C.Bad, TEXT_ALIGN_RIGHT)
	end
end

-- Sans LimuleLib v3 : le nom et le chrono, puis la progression, police du jeu.
local function DessinerChantierSansLib(cx, cy, nom, build, restant, constructeurs, minimum)
	local chrono = string.format("%01d:%02d", math.floor(restant / 60), math.floor(restant % 60))
	local bas = "Construction : " .. math.Round(build) .. "%"

	if minimum > 1 then
		bas = bas .. "  ·  " .. constructeurs .. "/" .. minimum .. " constructeurs"
	end

	draw.SimpleTextOutlined(nom .. "  " .. chrono, "Trebuchet24", cx, cy - 12, color_white,
		TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)
	draw.SimpleTextOutlined(bas, "Trebuchet18", cx, cy + 12, color_white,
		TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)
end

local MAX_DIST_SQR = 500^2
local cvHUD

net.Receive("gred_net_emplacementtool_emplacementspawned",function()
	local ent = net.ReadEntity()

	if !IsValid(ent) then return end

	ent.ToolEntities = {}
	ent.ClientSpawnTime = CurTime() - 0.5

	-- Meme table de config que le serveur : le compte a rebours et le nombre de
	-- constructeurs exiges se relisent depuis la classe, rien a reseauter.
	local settings = gred.EmplacementTool.GetBuildSettings(ent:GetClass())

	local HookName = "gred_HUDPaint_"..tostring(ent)
	local ply = LocalPlayer()

	hook.Add("HUDPaint",HookName,function()
		if not IsValid(ent) then hook.Remove("HUDPaint",HookName) return end

		-- cl_drawhud 0 : rien à l'écran (le jeu ne peint déjà plus le HUD ; ceci est le filet)
		cvHUD = cvHUD or GetConVar("cl_drawhud")
		if cvHUD and not cvHUD:GetBool() then return end

		local obbMax = ent:OBBMaxs()
		local pos3d = ent:GetPos() + Vector(0, 0, obbMax.z + 15)

		if ply:GetPos():DistToSqr(pos3d) > MAX_DIST_SQR then return end

		local build = ent:GetNWFloat("BuildPercentage", 0)
		if build >= 100 then return end

		local spawnTime = ent.ClientSpawnTime or (CurTime() - 0.5)
		local remaining = settings.Timeout - (CurTime() - spawnTime)
		if remaining <= 0 then return end

		local pos = pos3d:ToScreen()
		local name = GetFormatedEmplacementName(ent) or "Emplacement"
		local builders = ent:GetNWInt("BuildersCount", 0)
		local UI = ET.UIv3()

		if UI then
			DessinerChantier(UI, pos.x, pos.y, name, build, remaining, builders, settings.MinBuilders)
		else
			DessinerChantierSansLib(pos.x, pos.y, name, build, remaining, builders, settings.MinBuilders)
		end
	end)

	ent:SetNWVarProxy("BuildPercentage",function(ent,name,oldval,newval)
		UpdateEntityColors(ent,newval)

		if newval >= 100 then
			hook.Remove("HUDPaint",HookName)
		end
	end)


	timer.Simple(0.1,function()
		if !IsValid(ent) then return end

		if ent.GetHull then
			local hull = ent:GetHull()

			if IsValid(hull) then
				BuildToolEntitiesTable(ent,hull)
			end
		else
			ent.ToolEntities = {ent}
		end

		UpdateEntityColors(ent,ent:GetNWFloat("BuildPercentage",0))
	end)
end)

--------------------------------------------------------------------------------
-- Sélection d'une pièce (réponses du serveur)
--------------------------------------------------------------------------------

net.Receive("gred_net_emplacementtool_selectedemplacement",function()
	local Weapon = LocalPlayer():GetActiveWeapon()

	if not IsValid(Weapon) or not Weapon.GetClass or Weapon:GetClass() != "gred_emp_tool" then return end

	if not Weapon.LastSelectedEmplacement then
		Weapon.SelectedEmplacement = nil
		Weapon.LastSelectedEmplacement = nil

		net.Start("gred_net_emplacementtool_clearselectedemplacement")
		net.SendToServer()
	else
		Weapon.SelectedEmplacement = Weapon.LastSelectedEmplacement
	end

	Weapon:SelectedEmplacementChanged()
end)

net.Receive("gred_net_emplacementtool_spawnemplacement",function()
	local Weapon = LocalPlayer():GetActiveWeapon()

	if not IsValid(Weapon) or not Weapon.GetClass or Weapon:GetClass() != "gred_emp_tool" then return end

	Weapon.SelectedEmplacement = nil
	Weapon.LastSelectedEmplacement = nil

	Weapon:SelectedEmplacementChanged()
end)

--------------------------------------------------------------------------------
-- Confirmation : le slot visé est déjà occupé
--------------------------------------------------------------------------------

-- Le slot vise est deja occupe (voir SWEP:PrimaryAttack cote serveur) : on nomme
-- la piece qui sera detruite, puisqu'un joueur peut en avoir plusieurs (MG + radio).
net.Receive("gred_net_emplacementtool_ask_confirm",function()
	local name = net.ReadString()
	local message = "Vous avez déjà posé « " .. name .. " ». En poser un nouveau le détruira. Voulez-vous continuer ?"

	local function Confirm()
		net.Start("gred_net_emplacementtool_spawn_confirm")
		net.SendToServer()
	end

	local UI = ET.UIv3()

	if not UI then
		-- sans la lib v3 : la boîte de question du jeu, pour que le clic ne reste jamais sans réponse
		Derma_Query(message, "Confirmation de construction", "Oui", Confirm, "Non", function() end)
		return
	end

	-- Même rendu qu'avant (bouton or des fenêtres LBDH) quand lbdh_limule3 est là ; sinon la fenêtre de la
	-- lib telle quelle. La fenêtre coupe ses textes en lignes avant de les dessiner : traduits ici.
	local ouvrir = (LBDH_Limule3 and isfunction(LBDH_Limule3.Confirmer)) and LBDH_Limule3.Confirmer or UI.Confirm

	ouvrir({
		kind = "warn",
		title = ET.Tr("Confirmation de construction"),
		text = ET.Tr(message),
		confirm = "Oui",
		cancel = "Non",
		guard = false, -- une seule confirmation, comme avant
		onConfirm = Confirm,
	})
end)


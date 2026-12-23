-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/22c-look.lua

















KAVEN.Look = KAVEN.Look or {}
local LK = KAVEN.Look

local TETE, YEUX, BOUCHE, DOS, COU = 1, 2, 4, 8, 16
local VISAGE, TETE_ENTIERE = YEUX + BOUCHE, TETE + YEUX + BOUCHE





local GTA, SAL = "models/modified/", "models/sal/"
LK.Catalogue = {

	{ "symbolcap1",  "Casquette grise",          25000, GTA .. "hat07.mdl", TETE, 0 },
	{ "symbolcap2",  "Casquette noire",          25000, GTA .. "hat07.mdl", TETE, 1 },
	{ "symbolcap3",  "Casquette gris clair",     25000, GTA .. "hat07.mdl", TETE, 2 },
	{ "symbolcap4",  "Casquette blanche",        25000, GTA .. "hat07.mdl", TETE, 3 },
	{ "symbolcap7",  "Casquette marron",         25000, GTA .. "hat07.mdl", TETE, 6 },
	{ "symbolcap8",  "Casquette bleue",          25000, GTA .. "hat07.mdl", TETE, 7 },
	{ "symbolcap9",  "Casquette olive",          25000, GTA .. "hat07.mdl", TETE, 8 },
	{ "symbolcap10", "Casquette bleu nuit",      25000, GTA .. "hat07.mdl", TETE, 9 },
	{ "symbolcap11", "Casquette vert foncé",     25000, GTA .. "hat07.mdl", TETE, 10 },
	{ "symbolcap12", "Casquette orange",         25000, GTA .. "hat08.mdl", TETE, 0 },
	{ "symbolcap17", "Casquette 24/7",           25000, GTA .. "hat08.mdl", TETE, 5 },
	{ "symbolcap22", "Casquette Vespucci",       25000, GTA .. "hat08.mdl", TETE, 10 },
	{ "beanie1",     "Bonnet rayé rouge",        20000, GTA .. "hat03.mdl", TETE, 0 },
	{ "beanie2",     "Bonnet bleu",              20000, GTA .. "hat03.mdl", TETE, 1 },
	{ "beanie3",     "Bonnet rouge",             20000, GTA .. "hat03.mdl", TETE, 2 },
	{ "beanie4",     "Bonnet blanc",             20000, GTA .. "hat03.mdl", TETE, 3 },
	{ "beanie5",     "Bonnet rayé noir",         20000, GTA .. "hat03.mdl", TETE, 4 },
	{ "woolhat1",    "Bonnet de laine noir",     20000, GTA .. "hat04.mdl", TETE, 0 },
	{ "woolhat2",    "Bonnet de laine gris",     20000, GTA .. "hat04.mdl", TETE, 1 },
	{ "woolhat3",    "Bonnet de laine rayé",     20000, GTA .. "hat04.mdl", TETE, 2 },
	{ "woolhat4",    "Bonnet de laine Jamaïque", 20000, GTA .. "hat04.mdl", TETE, 3 },
	{ "woolhat5",    "Bonnet de laine bleu nuit", 20000, GTA .. "hat04.mdl", TETE, 4 },
	{ "flatcap",     "Casquette plate",          20000, GTA .. "hat06.mdl", TETE, 0 },
	{ "fedora1",     "Fedora gris",              40000, GTA .. "hat01_fix.mdl", TETE, 0 },
	{ "fedora2",     "Fedora noir",              40000, GTA .. "hat01_fix.mdl", TETE, 1 },
	{ "fedora3",     "Fedora blanc",             40000, GTA .. "hat01_fix.mdl", TETE, 2 },
	{ "fedora7",     "Fedora marron et blanc",   40000, GTA .. "hat01_fix.mdl", TETE, 6 },
	{ "fedora8",     "Fedora bleu et noir",      40000, GTA .. "hat01_fix.mdl", TETE, 7 },
	{ "headphones1", "Casque audio rouge",       25000, GTA .. "headphones.mdl", TETE, 0 },
	{ "headphones2", "Casque audio rose",        25000, GTA .. "headphones.mdl", TETE, 1 },
	{ "headphones3", "Casque audio vert",        25000, GTA .. "headphones.mdl", TETE, 2 },
	{ "headphones4", "Casque audio jaune",       25000, GTA .. "headphones.mdl", TETE, 3 },
	{ "chefhat",     "Toque de chef",            15000, SAL .. "acc/fix/cheafhat.mdl", TETE, 0 },
	{ "beerhat1",    "Chapeau à bières",         30000, SAL .. "acc/fix/beerhat.mdl", TETE, 0 },
	{ "beerhat3",    "Chapeau à bières Patriot", 30000, SAL .. "acc/fix/beerhat.mdl", TETE, 2 },
	{ "tophat",      "Haut-de-forme",           250000, "models/player/items/humans/top_hat.mdl", TETE, 0 },

	{ "glasses1",    "Lunettes grises",          15000, GTA .. "glasses01.mdl", YEUX, 0 },
	{ "glasses2",    "Lunettes blanches",        15000, GTA .. "glasses01.mdl", YEUX, 1 },
	{ "glasses3",    "Lunettes vertes",          15000, GTA .. "glasses01.mdl", YEUX, 2 },
	{ "glasses4",    "Lunettes marron",          15000, GTA .. "glasses01.mdl", YEUX, 3 },
	{ "glasses5",    "Lunettes orange",          15000, GTA .. "glasses01.mdl", YEUX, 4 },
	{ "glasses6",    "Lunettes gris clair",      15000, GTA .. "glasses01.mdl", YEUX, 5 },
	{ "balletmask1", "Masque de bal blanc",      35000, SAL .. "acc/fix/mask_1.mdl", YEUX, 0 },
	{ "balletmask3", "Masque de bal noir",       35000, SAL .. "acc/fix/mask_1.mdl", YEUX, 2 },
	{ "balletmask5", "Masque de bal jaune",      35000, SAL .. "acc/fix/mask_1.mdl", YEUX, 4 },
	{ "plaguedoctor", "Masque de médecin de peste", 150000, SAL .. "halloween/doctor.mdl", YEUX, 0 },

	{ "bandana",     "Bandana noir",             20000, GTA .. "bandana.mdl", BOUCHE, 0 },
	{ "scarf1",      "Écharpe blanche",          20000, SAL .. "acc/fix/scarf01.mdl", COU, 0 },
	{ "scarf2",      "Écharpe grise",            20000, SAL .. "acc/fix/scarf01.mdl", COU, 1 },
	{ "scarf3",      "Écharpe noire",            20000, SAL .. "acc/fix/scarf01.mdl", COU, 2 },
	{ "scarf4",      "Écharpe bleu nuit",        20000, SAL .. "acc/fix/scarf01.mdl", COU, 3 },
	{ "scarf5",      "Écharpe rouge",            20000, SAL .. "acc/fix/scarf01.mdl", COU, 4 },

	{ "backpack1",     "Sac à dos rouge",        30000, GTA .. "backpack_1.mdl", DOS, 0 },
	{ "backpack2",     "Sac à dos noir",         30000, GTA .. "backpack_1.mdl", DOS, 1 },
	{ "backpack3",     "Sac à dos orange",       30000, GTA .. "backpack_1.mdl", DOS, 2 },
	{ "backpackcamp1", "Sac de randonnée bleu",  50000, GTA .. "backpack_2.mdl", DOS, 0 },
	{ "backpackcamp2", "Sac de randonnée vert",  50000, GTA .. "backpack_2.mdl", DOS, 1 },
	{ "backpackcamp3", "Sac de randonnée rouge et blanc", 50000, GTA .. "backpack_2.mdl", DOS, 2 },
	{ "backpackmil1",  "Sac militaire noir",     60000, GTA .. "backpack_3.mdl", DOS, 0 },
	{ "backpackmil2",  "Sac militaire gris",     60000, GTA .. "backpack_3.mdl", DOS, 1 },

	{ "ninja1",       "Cagoule noire",           45000, SAL .. "halloween/ninja.mdl", VISAGE, 0 },
	{ "ninja2",       "Cagoule blanche",         45000, SAL .. "halloween/ninja.mdl", VISAGE, 1 },
	{ "ninja3",       "Cagoule beige",           45000, SAL .. "halloween/ninja.mdl", VISAGE, 2 },
	{ "ninja5",       "Cagoule Justice",         45000, SAL .. "halloween/ninja.mdl", VISAGE, 4 },
	{ "ninja6",       "Cagoule camouflage",      45000, SAL .. "halloween/ninja.mdl", VISAGE, 5 },
	{ "ninja7",       "Cagoule rayée rouge",     45000, SAL .. "halloween/ninja.mdl", VISAGE, 6 },
	{ "hockeymask1",  "Masque de hockey",        50000, GTA .. "mask5.mdl", VISAGE, 0, 0.9 },
	{ "hockeymask2",  "Masque de hockey troué",  50000, SAL .. "acc/fix/mask_2.mdl", VISAGE, 0, 0.9 },
	{ "hockeymask3",  "Masque de hockey chien",  50000, SAL .. "acc/fix/mask_2.mdl", VISAGE, 1, 0.9 },
	{ "hockeymask4",  "Masque de hockey chat",   50000, SAL .. "acc/fix/mask_2.mdl", VISAGE, 2, 0.9 },
	{ "hockeymask7",  "Masque de hockey couronne", 50000, SAL .. "acc/fix/mask_2.mdl", VISAGE, 5, 0.9 },
	{ "hockeymask10", "Masque de hockey crâne en feu", 50000, SAL .. "acc/fix/mask_2.mdl", VISAGE, 8, 0.9 },
	{ "hockeymask13", "Masque de hockey crâne",  50000, SAL .. "acc/fix/mask_2.mdl", VISAGE, 11, 0.9 },
	{ "hockeymask14", "Masque de hockey cousu",  50000, SAL .. "acc/fix/mask_2.mdl", VISAGE, 12, 0.9 },
	{ "skullmask1",   "Tête de mort noire",      60000, GTA .. "mask6.mdl", VISAGE, 0, 0.9 },
	{ "skullmask2",   "Tête de mort grise",      60000, GTA .. "mask6.mdl", VISAGE, 1, 0.9 },
	{ "skullmask3",   "Tête de mort blanche",    60000, GTA .. "mask6.mdl", VISAGE, 2, 0.9 },
	{ "skullmask4",   "Tête de mort vert foncé", 60000, GTA .. "mask6.mdl", VISAGE, 3, 0.9 },
	{ "warriormask1", "Masque de guerrier métal",    75000, SAL .. "acc/fix/mask_4.mdl", VISAGE, 0 },
	{ "warriormask5", "Masque de guerrier carbone",  75000, SAL .. "acc/fix/mask_4.mdl", VISAGE, 4 },
	{ "warriormask6", "Masque de guerrier cible",    75000, SAL .. "acc/fix/mask_4.mdl", VISAGE, 5 },
	{ "warriormask8", "Masque de guerrier tonnerre", 75000, SAL .. "acc/fix/mask_4.mdl", VISAGE, 7 },
	{ "pigmask1",     "Masque de cochon",        50000, SAL .. "pig.mdl", VISAGE, 0 },
	{ "pigmask2",     "Masque de cochon ensanglanté", 50000, SAL .. "pig.mdl", VISAGE, 1 },
	{ "headwrap1",    "Bandages gris",           30000, SAL .. "halloween/headwrap2.mdl", VISAGE, 0, 0.9 },
	{ "headwrap2",    "Bandages noirs",          30000, SAL .. "halloween/headwrap2.mdl", VISAGE, 1, 0.9 },
	{ "headwrap5",    "Bandages « Do Not Cross »", 30000, SAL .. "halloween/headwrap1.mdl", VISAGE, 0, 0.9 },
	{ "gingerbread",  "Masque pain d'épice",    100000, SAL .. "gingerbread.mdl", VISAGE, 0 },

	{ "catmask",      "Masque de chat",         100000, SAL .. "cat.mdl", TETE_ENTIERE, 0 },
	{ "bearmask",     "Masque d'ours",          100000, SAL .. "bear.mdl", TETE_ENTIERE, 0 },
	{ "foxmask",      "Masque de renard",       100000, SAL .. "fox.mdl", TETE_ENTIERE, 0 },
	{ "owlmask",      "Masque de hibou",        100000, SAL .. "owl.mdl", TETE_ENTIERE, 0 },
	{ "wolfmask",     "Masque de loup",         100000, SAL .. "wolf.mdl", TETE_ENTIERE, 0 },
	{ "monkeymask1",  "Masque de singe",        100000, SAL .. "halloween/monkey.mdl", TETE_ENTIERE, 0 },
	{ "monkeymask2",  "Masque de gorille",      100000, SAL .. "halloween/monkey.mdl", TETE_ENTIERE, 1 },
	{ "eaglemask1",   "Masque d'aigle blanc",   100000, SAL .. "hawk_1.mdl", TETE_ENTIERE, 0 },
	{ "eaglemask2",   "Masque d'aigle brun",    100000, SAL .. "hawk_2.mdl", TETE_ENTIERE, 0 },

	{ "paperbag1",    "Sac en papier",            5000, SAL .. "halloween/bag.mdl", TETE_ENTIERE, 0 },
	{ "paperbag2",    "Sac en papier rictus",     5000, SAL .. "halloween/bag.mdl", TETE_ENTIERE, 1 },
	{ "paperbag4",    "Sac en papier sourire",    5000, SAL .. "halloween/bag.mdl", TETE_ENTIERE, 3 },
	{ "paperbag5",    "Sac en papier boss",       5000, SAL .. "halloween/bag.mdl", TETE_ENTIERE, 4 },
	{ "paperbag8",    "Sac en papier Burger Shot", 5000, SAL .. "halloween/bag.mdl", TETE_ENTIERE, 7 },
	{ "paperbag22",   "Sac en papier gentleman",  5000, SAL .. "halloween/bag.mdl", TETE_ENTIERE, 21 },
	{ "santapenguin", "Pingouin de Noël",       100000, SAL .. "penguin.mdl", TETE_ENTIERE, 0 },
}

LK.Saison = { santapenguin = "12" }



LK.Ranges = { "TEAM_STAFF", "TEAM_GIPN", "TEAM_COLONEL_GIGN", "TEAM_POLICE", "TEAM_PSIG", "TEAM_COMMISSAIRE", "TEAM_MOCRO", "TEAM_CONSEIL", "TEAM_HORD", "TEAM_LADEPOP", "TEAM_SANTANA", "TEAM_LEDOUX" }

LK.Langue = {
	accessory_vendor = "Boutique Look", accessory_changer = "Mon look",
	toggle = "Afficher / masquer", purchase = "Acheter", sell = "Revendre", equip = "Porter", unequip = "Enlever",
	adjust = "Ajuster",
	adjust_desc = "Décale, tourne ou agrandis un peu l'objet s'il tombe mal. Le réglage vaut pour toutes tes tenues.",
	quick_switch = "Changer vite…", accessory_limit = "Objets portés", search = "Rechercher",
	none = "Rien", free = "Gratuit", equipped = "Porté", possessed = "À toi", restricted = "Réservé",
	job_specific = "Selon le métier", yes = "Oui", no = "Non", info = "Infos",
	translate = "Déplacer", rotate = "Tourner", scale = "Taille", reset_adjustments = "Remettre en place",
	confirm_action = "Confirmer",
	buy_confirm = "Acheter %s pour %s ?",
	sell_confirm = "Revendre %s pour %s ? Tu l'enlèves en même temps.",
	this_accessory_covers_x = "Prend plusieurs places : %s",
	failed_to_perform_action = "Ça n'a pas marché, réessaie.",
	cant_afford_x = "Pas assez d'argent pour %s.",
	reached_acc_limit = "Tu portes déjà le maximum d'objets : enlèves-en un.",
	cannot_purchase_accessory = "Achat impossible", cannot_sell_accessory = "Revente impossible",
	bad_usergroup = "Ton grade ne permet pas de porter d'objets.",
	you_equipped_x = "Tu portes %s.", you_equipped_x_swapped_with_y = "Tu portes %s (à la place de %s).",
	you_unequipped_x = "Tu as enlevé %s.", you_purchased_x = "%s est à toi !", you_sold_x_for_y = "%s revendu pour %s.",
	equipping_to_acc = "Tu mets %s…", unequipping_acc = "Tu enlèves %s…",
	left_click_help = "CLIC GAUCHE : tourner", right_click_help = "CLIC DROIT : zoomer",
	middle_click_help = "MOLETTE : déplacer la vue",
	overview = "Sur toi", head = "Tête", eyes = "Yeux", mouth = "Bouche", back = "Dos", neck = "Cou",
}


function LK.Regler()
	local S = SH_ACC
	if not (S and S.AddAccessory) then return false end
	S.DatabaseMode = 0


	S.FreeAccess, S.FreeAccessCommand = true, { "/look" }
	S.AllowedUsergroups = {}


	S.PurchaseFrac, S.PurchaseFracUsergroups, S.PurchaseFracPlayers = 1, {}, {}
	S.AllowSelling, S.SellFrac, S.SellFracUsergroups, S.SellFracPlayers = true, 0.5, {}, {}

	S.MaximumWearable, S.MaximumWearableUsergroups, S.MaximumWearablePlayers = 3, {}, {}


	S.AllowAdjusting, S.AdjustFactor = true, 5
	S.DelayedEquipTime, S.DelayedUnequipTime = 2, 1
	S.DrawOnBodies, S.DrawOnArrested, S.DisplayWithEmptyBone = true, false, false
	S.RenderDistance = 0
	S.DrawBackgroundBlur, S.EquipMessages = false, true


	S.DisableKeyShortcuts, S.DisableInfoTab = true, true
	S.NPCSpawns = {}
	S.Language = S.Language or {}
	for k, v in pairs(LK.Langue) do S.Language[k] = v end



	S.List, LK.Ids = {}, {}
	for _, a in ipairs(LK.Catalogue) do
		local acc = S:AddAccessory(a[1], { name = a[2], price = a[3], mdl = a[4], slots = a[5], skin = a[6] or 0, scale = a[7] or 1 })
		local mois = LK.Saison[a[1]]
		if mois then
			acc.canPurchase = function()
				if os.date("%m") == mois then return true end
				return false, "seulement en décembre"
			end
		end
		LK.Ids[a[1]] = true
	end
	return true
end


function LK.Nettoyer()
	if not (SH_ACC and SH_ACC.List and LK.Ids) then return end
	for id in pairs(SH_ACC.List) do
		if not LK.Ids[id] then SH_ACC.List[id] = nil end
	end
end

LK.Regler()
hook.Add("InitPostEntity", "kaven_look", function() timer.Simple(1, LK.Nettoyer) end)

if SERVER then



	local S = SH_ACC
	if S and not S.KvnArgent then
		S.KvnArgent = true
		local verser = S.AddMoney

		S.AddMoney = function(ply, montant)
			montant = math.Round(tonumber(montant) or 0)
			if montant == 0 then return end
			local L = KAVEN.Ledger
			if L and L.Motif then L.Motif(montant < 0 and "achat" or "vente") end
			local r = verser(ply, montant)
			if L then L.MotifAttendu = nil end
			return r
		end
	end

	local function dire(ply, texte)
		if (ply.KvnLookDit or 0) > CurTime() then return end
		ply.KvnLookDit = CurTime() + 2
		DarkRP.notify(ply, 1, 4, texte)
	end




	hook.Add("SH_ACC.CanPurchase", "kaven_look", function(ply, acc)
		local prix = math.Round((tonumber(acc.price) or 0) * ply:SH_GetAccessoryPurchaseFrac())
		if prix <= 0 then return end
		local L = KAVEN.Ledger
		local solde = L and L.SoldeMemoire and L.SoldeMemoire(ply:SteamID64())
		if solde == nil then dire(ply, "Ton argent se charge encore, réessaie dans un instant.") return false end
		if solde < prix then dire(ply, "Pas assez d'argent pour " .. tostring(acc.name) .. ".") return false end
	end)

	hook.Add("SH_ACC.CanSell", "kaven_look", function(ply)
		if KAVEN.Garde and KAVEN.Garde.Gele then dire(ply, "Les ventes sont suspendues un instant.") return false end
	end)
	hook.Add("SH_ACC.CanChangeEquipment", "kaven_look", function(ply)
		if not ply:Alive() then return false end
		if ply.isArrested and ply:isArrested() then dire(ply, "Pas en prison.") return false end
		if (KvnPolice and KvnPolice.EstMenotte and KvnPolice.EstMenotte(ply)) or (ply.IsHandcuffed and ply:IsHandcuffed()) then
			dire(ply, "Pas les mains attachées.")
			return false
		end
	end)


	hook.Add("EntityTakeDamage", "kaven_look", function(ent)
		if ent:GetClass() == "npc_accessory_vendor" then return true end
	end)






	LK.PNJDefaut = nil
	local FICHIER_PNJ = "kaven_look_pnj.txt"
	local function placePNJ()
		local t = util.JSONToTable(file.Read(FICHIER_PNJ, "DATA") or "")
		if t and t.carte == game.GetMap() and tonumber(t.x) then return Vector(t.x, t.y, t.z), tonumber(t.lacet) or 0 end
		local d = LK.PNJDefaut
		if d and game.GetMap() == d.carte then return d.pos, d.lacet end
	end
	function LK.PoserPNJ()
		for _, e in ipairs(ents.FindByClass("npc_accessory_vendor")) do
			if e.KvnLook then e:Remove() end
		end
		local pos, lacet = placePNJ()
		if not pos or not scripted_ents.GetStored("npc_accessory_vendor") then return end
		local e = ents.Create("npc_accessory_vendor")
		if not IsValid(e) then return end
		e:SetPos(pos)
		e:SetAngles(Angle(0, lacet, 0))
		e:Spawn()
		e:Activate()
		e.KvnLook = true
	end
	hook.Add("InitPostEntity", "kaven_look_pnj", function() timer.Simple(3, LK.PoserPNJ) end)
	hook.Add("PostCleanupMap", "kaven_look_pnj", function() timer.Simple(1, LK.PoserPNJ) end)

	hook.Add("PlayerSay", "kaven_look_pnj", function(ply, texte)
		local t = string.lower(string.Trim(texte))
		if t ~= "!lookpnj" and t ~= "/lookpnj" then return end
		if not ply:IsSuperAdmin() then return "" end
		local yaw = ply:EyeAngles().y
		local pos = ply:GetPos() + Angle(0, yaw, 0):Forward() * 70
		file.Write(FICHIER_PNJ, util.TableToJSON({ carte = game.GetMap(), x = pos.x, y = pos.y, z = pos.z, lacet = math.Round(yaw + 180) }))
		LK.PoserPNJ()
		DarkRP.notify(ply, 0, 5, "Boutique Look posée devant toi, tournée vers toi. Elle restera là.")
		return ""
	end)


	hook.Add("InitPostEntity", "kaven_look_index", function()
		timer.Simple(2, function()
			if sql.TableExists("sh_accessory") then
				sql.Query("CREATE INDEX IF NOT EXISTS sh_accessory_id ON sh_accessory (id)")
			end
		end)
	end)
	return
end



local S = SH_ACC
if not (S and S.DrawAccessories) then return end



local function invisible(ply)
	if ply:GetNoDraw() then return true end
	if ply:GetRenderMode() ~= RENDERMODE_NORMAL and ply:GetColor().a == 0 then return true end
	return isfunction(ply.sam_get_nwvar) and ply:sam_get_nwvar("cloaked") == true
end

local ranges
local function range(ply)
	if not ranges then
		ranges = {}
		for _, n in ipairs(LK.Ranges) do
			if isnumber(_G[n]) then ranges[_G[n]] = true end
		end
	end
	return ranges[ply:Team()] == true
end



local DIST2 = 2000 * 2000
local trame, origine, facteur2 = -1, Vector(), 1
local fovNormal = GetConVar("fov_desired")
local function vue()
	local f = FrameNumber()
	if f ~= trame then
		trame = f
		local v = render.GetViewSetup()
		origine = v.origin or origine
		local normal = math.Clamp(fovNormal and fovNormal:GetFloat() or 75, 20, 120)
		local zoom = math.Clamp(v.fov_unscaled or normal, 1, 170)
		local k = math.tan(math.rad(normal) / 2) / math.tan(math.rad(zoom) / 2)
		facteur2 = k * k
	end
	return origine, facteur2
end










local function decalerRef(pos, o, ang)
	local v = Vector()
	v:Set(pos + ang:Forward() * o.x + ang:Right() * o.y + ang:Up() * o.z)
	return v
end
local function tournerRef(ang, o)
	local a = Angle()
	a:Set(ang)
	a:RotateAroundAxis(a:Up(), o.y)
	a:RotateAroundAxis(a:Right(), o.p)
	a:RotateAroundAxis(a:Forward(), o.r)
	return a
end
local posSortie, angSortie, angTravail = Vector(), Angle(), Angle()
local os2id, reperes, libres = {}, {}, {}
local controles, sobre = 300, true
local function controler(pos, ang, o, a, x, y, z)
	controles = controles - 1
	local rp, ra = decalerRef(pos, o.pos, ang), tournerRef(ang, o.ang)
	local ecart = math.max(math.abs(rp.x - x), math.abs(rp.y - y), math.abs(rp.z - z))
	local ea = math.max(math.abs(math.AngleDifference(ra.p, a.p)), math.abs(math.AngleDifference(ra.y, a.y)),
		math.abs(math.AngleDifference(ra.r, a.r)))
	if ecart > 0.05 or ea > 0.05 then
		sobre = false
		MsgN(string.format("[KAVEN] look : placement sobre coupe (ecart %.3f u, %.3f deg) : retour au code de l'addon", ecart, ea))
	end
end

KAVEN.LookSobre = function() return sobre, controles end
local function dessinSobre(self, target, ply)
	local moi = LocalPlayer()
	if (not self.DrawOnArrested and ply.isArrested and ply:isArrested()) then return end
	if (not ply.SH_Accessories) then self:PlayerReady(ply) end
	if (ply ~= moi and not ply.SH_RequestedAccessories) then
		ply.SH_RequestedAccessories = true
		net.Start("SH_ACC_REQUEST")
			net.WriteEntity(ply)
		net.SendToServer()
	end
	local n = team.GetName(ply:Team())
	for k in pairs(os2id) do os2id[k] = nil end
	for k, r in pairs(reperes) do libres[#libres + 1] = r reperes[k] = nil end
	local previewmodel
	for id, cs in pairs(ply.SH_Accessories) do
		if (ply == moi and IsValid(_SH_ACC_BUYMENU) and _SH_ACC_BUYMENU.m_Previewing) then
			previewmodel = _SH_ACC_BUYMENU.m_PreviewModel
			local band = bit.band(_SH_ACC_BUYMENU.m_Previewing[2], cs.m_iOccupiedSlots)
			if (band > 0 and previewmodel ~= cs) then continue end
		end
		if (not IsValid(cs)) then
			ply:SH_RemoveAccessory(id)
			continue
		end
		if (previewmodel ~= cs) then
			if (cs.m_JobNames and not cs.m_JobNames[n]) then continue end
			if (cs.m_JobNamesExclude and cs.m_JobNamesExclude[n]) then continue end
		end
		local offset = cs.m_Offset
		if (not offset) then continue end
		local boneid = os2id[offset.bone]
		if boneid == nil then
			boneid = target:LookupBone(offset.bone) or false
			os2id[offset.bone] = boneid
		end
		local pos, ang, F, R, U
		if (boneid) then
			local r = reperes[boneid]
			if not r then
				local mat = target:GetBoneMatrix(boneid)
				if (not mat) then continue end
				pos, ang = mat:GetTranslation(), mat:GetAngles()

				local offset2 = self:GetModelOffset(offset.bone, target)
				if (offset2) then
					if (offset2.pos) then pos = decalerRef(pos, offset2.pos, ang) end
					if (offset2.ang) then ang = tournerRef(ang, offset2.ang) end
				end
				r = table.remove(libres) or {}
				r[1], r[2], r[3], r[4], r[5] = pos, ang, ang:Forward(), ang:Right(), ang:Up()
				reperes[boneid] = r
			end
			pos, ang, F, R, U = r[1], r[2], r[3], r[4], r[5]
		else
			if (not self.DisplayWithEmptyBone) then continue end
			pos = target:GetPos()
			ang = Angle(0, 0, 0)
			F, R, U = ang:Forward(), ang:Right(), ang:Up()
		end
		local o = offset.pos
		local x = pos.x + F.x * o.x + R.x * o.y + U.x * o.z
		local y = pos.y + F.y * o.x + R.y * o.y + U.y * o.z
		local z = pos.z + F.z * o.x + R.z * o.y + U.z * o.z
		local a = angTravail
		a:Set(ang)
		local oa = offset.ang
		a:RotateAroundAxis(a:Up(), oa.y)
		a:RotateAroundAxis(a:Right(), oa.p)
		a:RotateAroundAxis(a:Forward(), oa.r)
		if controles > 0 then
			controler(pos, ang, offset, a, x, y, z)
			if not sobre then return end
		end

		local adjust = ply.SH_AccessoryAdjust and ply.SH_AccessoryAdjust[cs.m_sModel]
		if (adjust) then
			if (not adjust.p) and (adjust.px or adjust.py or adjust.pz) then
				adjust.p = Vector(adjust.px or 0, adjust.py or 0, adjust.pz or 0)
			end
			if (not adjust.a) and (adjust.ax or adjust.ay or adjust.az) then
				adjust.a = Angle(adjust.ax or 0, adjust.ay or 0, adjust.az or 0)
			end
			if (not adjust.s) and (adjust.sx or adjust.sy or adjust.sz) then
				local mat = Matrix()
				mat:Scale(Vector(adjust.sx or 1, adjust.sy or 1, adjust.sz or 1))
				adjust.s = mat
				cs:EnableMatrix("RenderMultiply", mat)
			end
			if (adjust.p) then
				local p = adjust.p
				local F2, R2, U2 = a:Forward(), a:Right(), a:Up()
				x, y, z = x + F2.x * p.x + R2.x * p.y + U2.x * p.z, y + F2.y * p.x + R2.y * p.y + U2.y * p.z,
					z + F2.z * p.x + R2.z * p.y + U2.z * p.z
			end
			if (adjust.a) then
				local aa = adjust.a
				a:RotateAroundAxis(a:Up(), aa.y)
				a:RotateAroundAxis(a:Right(), aa.p)
				a:RotateAroundAxis(a:Forward(), aa.r)
			end
			cs.m_bAppliedAdjustments = true
		else
			if (cs.m_bAppliedAdjustments) then
				cs.m_bAppliedAdjustments = nil
				cs:DisableMatrix("RenderMultiply")
			end
		end
		posSortie:SetUnpacked(x, y, z)
		angSortie:Set(a)
		cs:SetPos(posSortie)
		cs:SetAngles(angSortie)
		cs:SetRenderOrigin(posSortie)
		cs:SetRenderAngles(angSortie)
		cs:SetupBones()
		cs:DrawModel()
	end
end

if not S.KvnDessin then
	S.KvnDessin = true
	local dessiner = S.DrawAccessories
	local origine = dessiner

	dessiner = function(self, cible, ply)
		if sobre then
			local ok, err = pcall(dessinSobre, self, cible, ply)
			if ok then return end
			sobre = false
			MsgN("[KAVEN] look : placement sobre en erreur (" .. tostring(err) .. ") : retour au code de l'addon")
		end
		return origine(self, cible, ply)
	end
	function S:DrawAccessories(cible, ply)
		if IsValid(ply) and (cible == ply or cible == ply:GetRagdollEntity()) then


			local portes = ply.SH_Accessories
			if portes and ply.SH_RequestedAccessories and next(portes) == nil then return end
			if invisible(ply) or range(ply) then return end
			if ply ~= LocalPlayer() then
				local o, k2 = vue()
				if cible:GetPos():DistToSqr(o) > DIST2 * k2 then return end
			end
		end
		return dessiner(self, cible, ply)
	end


	local t = hook.GetTable().PostDrawTranslucentRenderables
	local f = t and t["SH_ACC.PostDrawTranslucentRenderables"]
	if f then
		hook.Add("PostDrawTranslucentRenderables", "SH_ACC.PostDrawTranslucentRenderables", function(profondeur, ciel)
			if profondeur or ciel then return end
			f(profondeur, ciel)
		end)
	end
end


function S:Notify(acc, texte, duree)
	notification.AddLegacy(tostring(texte or ""), NOTIFY_GENERIC, (duree and duree > 0) and duree or 4)
end



local K = KAVEN.Charte
S.Font, S.FontBold = "Kaven Texte Moyen", "Kaven Texte Gras"
if K and K.Turquoise then
	S.Style = {
		header = K.Turquoise, bg = K.Encre, inbg = K.EncreProfond, close_hover = K.Alerte,
		hover = Color(255, 255, 255, 10), hover2 = Color(255, 255, 255, 5),
		text = K.Craie, text_down = K.Encre,
		can_afford = K.TurquoiseClair, cant_afford = K.Alerte,
		equipped = K.Turquoise, possessed = K.Etincelle, restricted = K.Etincelle, menu = K.CraieTresFaible,
	}
end
surface.CreateFont("SH_ACC_VENDOR", { font = "Kaven Titre", size = 200, extended = true })


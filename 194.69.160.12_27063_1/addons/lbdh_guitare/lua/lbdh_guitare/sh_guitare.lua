-- oink.industries
-- lua source: addons/lbdh_guitare/lua/lbdh_guitare/sh_guitare.lua
-- Correctif de la guitare du Workshop « Metro 2033/STALKER Guitar SWEP » (375416144).
-- Fichier separe du Workshop : l'item n'est pas modifie, on corrige ses deux armes
-- (guitar = Fender, guitar_stalker = Martin D-45) au moment ou elles s'enregistrent.
--
-- CE QUI N'ALLAIT PAS
-- -------------------
-- - La guitare etait collee a la main droite (os R_Hand) avec la tenue « slam »
--   (celle de la mine SLAM) : elle suivait le balancement du bras, la main gauche
--   pendait a cote du manche et, a chaque morceau, PLAYER_ATTACK1 jouait le geste
--   de lancer de la mine. Vu par les autres joueurs, c'etait n'importe quoi.
-- - Chaque clic lancait un morceau PAR-DESSUS le precedent (spam = cacophonie), et
--   le serveur et le client tiraient chacun le leur au hasard : le joueur
--   n'entendait pas le meme morceau que les autres.
-- - « R pour arreter » ne faisait que jouer un grincement, en boucle tant que la
--   touche restait enfoncee ; rien n'arretait la musique, meme en rangeant l'arme.
--
-- CE QUI EST FAIT
-- ---------------
-- - Tenue « normal » ; la guitare est posee contre le ventre dans le repere du
--   buste, et les bras sont refaits par cinematique inverse (cl_pose.lua) : main
--   gauche sur le manche qui change de case, main droite qui gratte au rythme tant
--   qu'un morceau joue. Plus de geste d'attaque.
-- - Un seul morceau a la fois, choisi par le serveur, entendu par tous (joueur
--   compris). R arrete. Ranger, lacher ou perdre l'arme arrete aussi.
-- - Le joueur CHOISIT son air : clic droit ouvre le menu (cl_menu.lua), clic
--   gauche joue l'air retenu. Le catalogue est dans sh_morceaux.lua ; le reseau
--   ne transporte qu'un identifiant, jamais un chemin de fichier.
--
-- Version serveur : sans le morceau ajoute a la copie solo (droits d'auteur).

LBDH_Guitare = LBDH_Guitare or {}
local G = LBDH_Guitare

-- -------------------------------------------------------------------------
-- Modeles et placement (unites du modele ; reperes releves en jeu le 12/09)
--   manche : axe local caisse -> tete ; table : normale locale de la table
--   ancre  : point local pose contre le ventre ; rosace : zone de grattage
--   touche : axe du manche au niveau 0, sillet et diapason le long de « manche »
--   pose   : position de l'ancre dans le repere du buste (devant, gauche, haut)
--            et angles du manche (elevation, avance vers l'avant, table inclinee)
--   mains  : cibles (n = le long du manche, d = vers le sol, t = hors de la table),
--            poles des coudes dans le repere du buste, flexion des doigts
--            (plis[0] = pouce, oppo = opposition du pouce vers la paume)
-- -------------------------------------------------------------------------

-- Main droite. Le poignet doit rester FRANCHEMENT hors de la table (composante t
-- du decalage) et le coude passer par-dessus l'eclisse : sinon l'avant-bras entre
-- dans la caisse et la main ressort par la rosace, ce qui se voyait tres bien de
-- trois quarts.
local DROITE = {
	decalage = Vector(-1.5, -3.5, 4.2),
	course = Vector(0.4, 2.2, 0),
	doigts = Vector(0.35, 1, -0.45),
	doigtsCourse = Vector(0, 0, 0.25),
	dos = Vector(0, 0, 1),
	pole = Vector(-0.5, -0.95, 0.15),
	plis = { [0] = { -30, -20, -10 }, [1] = { 25, 35, 25 }, [2] = { 45, 50, 30 }, [3] = { 50, 55, 30 }, [4] = { 55, 55, 30 } },
}

-- Main gauche : reglages trouves par recherche automatique (12/09), en mesurant la
-- pose : poignet sous le manche, dos de la main vers le public, bouts des doigts
-- poses sur la touche (index a l'auriculaire, cases voisines), pouce derriere le
-- manche. Avant, le dos de la main regardait la tete de la guitare : les doigts se
-- refermaient le long du manche (poing) et le pouce le traversait.
local GAUCHE_MARTIN = {
	decalage = Vector(-1.16, 2.73, -2.56),
	doigts = Vector(0.24, -0.45, 0.86),
	dos = Vector(0.13, 0.89, 0.43),
	pole = Vector(-0.2, 0.3, -1),
	plis = { [0] = { 13, -30, -30 }, oppo = 19, [1] = { 0, 95, 63 }, [2] = { 5, 95, 63 }, [3] = { 8, 95, 63 }, [4] = { 11, 95, 63 } },
}
local GAUCHE_FENDER = {   -- manche plus loin : main un peu plus vers le corps de la guitare
	decalage = Vector(-1.64, 2.73, -2.75),
	doigts = Vector(0.33, -0.39, 0.86),
	dos = Vector(0.07, 0.92, 0.39),
	pole = Vector(-0.2, 0.3, -1),
	plis = { [0] = { 13, -30, -30 }, oppo = 20, [1] = { 11, 95, 64 }, [2] = { 16, 95, 64 }, [3] = { 19, 95, 64 }, [4] = { 22, 95, 64 } },
}

G.Config = {
	guitar_stalker = {
		nom = "Guitare",
		modele = "models/custom/guitar/m_d_45.mdl",
		echelle = 1,
		manche = Vector(0, 0, 1),
		table = Vector(0, -1, 0),
		ancre = Vector(0, 3.8, 15),
		rosace = Vector(0, -1.6, 17),
		touche = { axe = Vector(0, -1.2, 0), sillet = 41.25, diapason = 31.6 },
		pose = { position = Vector(8, -3, -6), elevation = 24, avance = 24, inclinaison = 12 },
		mains = { droite = DROITE, gauche = GAUCHE_MARTIN },
	},
	guitar = {
		nom = "Guitare électrique",
		modele = "models/props_phx/misc/fender.mdl",
		echelle = 0.9,
		manche = Vector(-1, 0, 0),
		table = Vector(0, 0, 1),
		ancre = Vector(15, 0, 0),
		rosace = Vector(13, 0, 3.3),
		touche = { axe = Vector(0, 0, 2.8), sillet = 19.4, diapason = 41 },
		pose = { position = Vector(7, -3, -6), elevation = 24, avance = 24, inclinaison = 12 },
		mains = { droite = DROITE, gauche = GAUCHE_FENDER },
	},
}

-- Trompette (lua/weapons/lbdh_trompette.lua, modele repris de « GInstruments », 3701598969). Meme roue, meme
-- reseau, autre catalogue (instrument = "trompette") et autre pose (cl_pose.lua, PoserTrompette).
-- Reperes du modele w_trumpet.mdl, mesures sur ses sommets (11/11) : le pavillon vers -Y, les pistons vers +Z
-- (le haut des boutons a z 7,6), donc la gauche du joueur vers +X.
G.Config.lbdh_trompette = {
	nom = "Trompette",
	instrument = "trompette",
	poseur = "trompette",
	icone = "megaphone-simple",
	modele = "models/w_trumpet.mdl",
	echelle = 1,
	embouchure = Vector(-1.42, 13.1, 5.71),     -- bord de l'embouchure (pose contre les levres)
	pistons = { Vector(-0.35, 1.8, 7.6), Vector(-0.35, 0.5, 7.6), Vector(-0.35, -0.8, 7.6) },   -- 1er piston cote embouchure
	pavillon = Vector(0.85, -15.3, 5.85),
}

-- -------------------------------------------------------------------------
-- Musique (serveur) : un CSoundPatch par arme, filtre = tous les joueurs (le son
-- s'attenue avec la distance ; qui s'approche en cours de morceau l'entend).
-- Play/Stop partent au tick suivant : hors des fonctions predites (clic, R,
-- rangement), le moteur n'ecarte pas le porteur de l'envoi.
-- -------------------------------------------------------------------------

local function Arreter(self, grincement, immediat)
	if CLIENT then return end
	local s = self.LBDH_GuitareSon
	self.LBDH_GuitareSon = nil
	if self:GetNW2Float("lbdh_guitare_fin", 0) ~= 0 then self:SetNW2Float("lbdh_guitare_fin", 0) end
	if self:GetNW2String("lbdh_guitare_air", "") ~= "" then self:SetNW2String("lbdh_guitare_air", "") end
	if not s then return end

	if immediat then s:Stop() return end
	local cfg = G.Config[self:GetClass()]
	if cfg and cfg.instrument == "trompette" then grincement = false end   -- le grincement est celui des cordes
	timer.Simple(0, function()
		local jouait = s:IsPlaying()
		s:Stop()
		if grincement and jouait and IsValid(self) then
			self:EmitSound("ambient/machines/squeak_2.wav", 60, 100, 0.6, CHAN_ITEM)
		end
	end)
end

-- Air retenu par le porteur : celui du menu, sinon un au hasard parmi les
-- fichiers reellement montes (pack pas encore la = liste vide, on ne joue rien).
local function InstrumentDe(arme)
	local cfg = G.Config[arme:GetClass()]
	return cfg and cfg.instrument or "guitare"
end
G.InstrumentDe = InstrumentDe

-- Air jouable sur CETTE arme par son porteur (fichier monte, droit d'usage, bon instrument).
local function Permis(self, m)
	return m and G.Instrument(m) == InstrumentDe(self) and G.Disponible(m) and G.Autorise(m, self:GetOwner())
end

local function AirChoisi(self)
	local m = G.Morceaux[self.LBDH_GuitareChoix or ""]
	if Permis(self, m) then return m end

	local jouables = G.Jouables(self:GetOwner(), InstrumentDe(self))
	if #jouables == 0 then return nil end
	return jouables[math.random(#jouables)]
end

local function Jouer(self, m)
	self:SetNextPrimaryFire(CurTime() + 1)
	self:SetNextSecondaryFire(CurTime() + 1)
	if CLIENT then return end

	Arreter(self)

	m = m or AirChoisi(self)
	if not m then return end
	self.LBDH_GuitareChoix = m.id

	local filtre = RecipientFilter()
	filtre:AddAllPlayers()
	local s = CreateSound(self, m.fichier, filtre)
	s:SetSoundLevel(75)
	self.LBDH_GuitareSon = s
	timer.Simple(0, function()
		if IsValid(self) and self.LBDH_GuitareSon == s then s:Play() end
	end)

	local now = CurTime()
	self:SetNW2String("lbdh_guitare_air", m.id)   -- lu par le client : titre et tempo du grattage
	self:SetNW2Float("lbdh_guitare_debut", now)
	self:SetNW2Float("lbdh_guitare_fin", now + m.duree)
end

-- -------------------------------------------------------------------------
-- Menu (reseau) : le serveur ouvre le menu chez le porteur, le porteur renvoie
-- l'identifiant choisi. Tout est revalide ici — l'arme est-elle bien tenue par
-- l'envoyeur, l'identifiant existe-t-il, le fichier est-il monte.
-- -------------------------------------------------------------------------

local MSG_MENU, MSG_JOUER, MSG_ARRETER = 1, 2, 3

if SERVER then
	util.AddNetworkString("lbdh_guitare")

	local function ArmeDe(ply)
		local arme = IsValid(ply) and ply:GetActiveWeapon()
		if not IsValid(arme) or not arme.LBDH_Guitare then return nil end
		return arme
	end

	net.Receive("lbdh_guitare", function(_, ply)
		local ordre = net.ReadUInt(2)
		local id = ordre == MSG_JOUER and net.ReadString() or nil

		-- un clic de menu par demi-seconde et par joueur
		if (ply.LBDH_GuitareNet or 0) > CurTime() then return end
		ply.LBDH_GuitareNet = CurTime() + 0.5

		local arme = ArmeDe(ply)
		if not arme then return end

		if ordre == MSG_ARRETER then
			Arreter(arme, true)
		elseif ordre == MSG_JOUER then
			local m = G.Morceaux[id or ""]
			if Permis(arme, m) then Jouer(arme, m) end
		end
	end)
end

function G.OuvrirMenu(arme, ply)
	if CLIENT then return end
	net.Start("lbdh_guitare")
	net.WriteUInt(MSG_MENU, 2)
	net.Send(ply)
end

G.MSG_MENU, G.MSG_JOUER, G.MSG_ARRETER = MSG_MENU, MSG_JOUER, MSG_ARRETER

-- -------------------------------------------------------------------------
-- Fonctions posees sur les deux armes
-- -------------------------------------------------------------------------

local SWEP = {}

function SWEP:Initialize()
	self:SetHoldType("normal")
end

function SWEP:Deploy()
	self:SetHoldType("normal")
	return true
end

function SWEP:PrimaryAttack()
	self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
	Jouer(self)
end

-- Clic droit : le menu des airs. On ouvre depuis le serveur (un net vers le seul
-- porteur) : SecondaryAttack est une fonction predite, appelee plusieurs fois par
-- clic cote client et pas du tout en solo pour certains etats.
function SWEP:SecondaryAttack()
	self:SetNextSecondaryFire(CurTime() + 0.5)
	if CLIENT then return end
	local owner = self:GetOwner()
	if IsValid(owner) and owner:IsPlayer() then G.OuvrirMenu(self, owner) end
end

function SWEP:Reload()
	-- appelee a chaque tick tant que R est enfoncee
	if CLIENT or not self.LBDH_GuitareSon then return end
	Arreter(self, true)
end

function SWEP:Think()
	-- morceau fini tout seul : on libere le son
	if SERVER and self.LBDH_GuitareSon and CurTime() > self:GetNW2Float("lbdh_guitare_fin", 0) then
		Arreter(self)
	end
end

function SWEP:Holster()
	Arreter(self)
	return true
end

function SWEP:OnDrop()
	Arreter(self)
end

function SWEP:OnRemove()
	Arreter(self, false, true)
	if CLIENT and G.RetirerModele then G.RetirerModele(self) end
end

function SWEP:OwnerChanged()
	Arreter(self)
end

if CLIENT then
	function SWEP:DrawWorldModel()
		G.DessinerArme(self)
	end

	-- weapon_base dessine aussi le modele de l'arme (colle a la main) dans la passe
	-- translucide : tenue en main, seule la guitare de DrawWorldModel doit exister.
	function SWEP:DrawWorldModelTranslucent(flags)
		if not IsValid(self:GetOwner()) then self:DrawModel(flags) end
	end
end

local CHAMPS = {
	Category = "LBDH",   -- menu Q, avec l'enveloppe et le carnet d'appel (pas d'achat au F4)
	HoldType = "normal",
	WElements = false,   -- modele colle a la main droite par le kit d'origine : retire
	Instructions = "Clic gauche : jouer - Clic droit : choisir l'air - R : arrêter",
}

G.SWEP = SWEP

-- Seulement les armes de CET item : un autre addon peut aussi avoir une classe « guitar ».
local VIEWMODEL = "models/weapons/tayley/v_guitar.mdl"
local function EstLaBonne(t)
	return isstring(t.ViewModel) and string.lower(t.ViewModel) == VIEWMODEL
end

local function Patcher(t, classe)
	for k, v in pairs(SWEP) do t[k] = v end
	for k, v in pairs(CHAMPS) do
		if v == false then t[k] = nil else t[k] = v end
	end
	local cfg = G.Config[classe]
	if cfg and cfg.nom then t.PrintName = cfg.nom end
	t.LBDH_Guitare = true
end

hook.Add("PreRegisterSWEP", "lbdh_guitare", function(t, classe)
	if G.Config[classe] and EstLaBonne(t) then Patcher(t, classe) end
end)

-- Rechargement a chaud : armes deja enregistrees et deja creees.
for classe in pairs(G.Config) do
	local stored = weapons.GetStored(classe)
	if stored and EstLaBonne(stored) then
		Patcher(stored, classe)
		for _, e in ipairs(ents.FindByClass(classe)) do
			Patcher(e:GetTable(), classe)
			e:SetHoldType("normal")
		end
	end
end


-- oink.industries
-- lua source: addons/ark_sit/lua/sitanywhere/ground_sit.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

SitAnywhere = SitAnywhere or {}
SitAnywhere.GroundSit = true
local TAG = "SitAnyG_"

-- SERVEUR : joueurs qui peuvent etre assis par terre (19/12/2026). Le drapeau reseau ne passe a vrai qu'ici, plus bas
-- (HandleSit et la commande), et on entre dans l'ensemble juste avant ; on en sort quand le drapeau est retombe et que
-- l'animation est arretee. Hors de l'ensemble, les trois crochets ne faisaient rien : on ne lit plus le drapeau de
-- chaque joueur a chaque tick. Le client ne change pas.
local ASSIS = SERVER and setmetatable({}, { __mode = "k" }) or nil
if SERVER then
	for _, p in player.Iterator() do
		if p:GetNWBool(TAG) or p._ark_ground_sitting then ASSIS[p] = true end
	end
end

hook.Add("SetupMove", TAG .. "SetupMove", function(ply, mv)
	if ASSIS and not ASSIS[ply] then return end
	local butts = mv:GetButtons()

	if not ply:GetNWBool(TAG) then
		return
	end

	local getUp = bit.band(butts, IN_JUMP) == IN_JUMP or ply:GetMoveType() ~= MOVETYPE_WALK or ply:InVehicle() or not ply:Alive()

	if getUp then
		ply:SetNWBool(TAG, false)
	end

	local move = bit.band(butts, IN_DUCK) == IN_DUCK

	butts = bit.bxor(bit.bor(butts, bit.bor(IN_JUMP, IN_DUCK)), IN_JUMP)

	if move then
		butts =  bit.bxor(bit.bor(bit.bor(butts, IN_WALK), IN_SPEED), IN_SPEED)

		mv:SetButtons(butts)
		return
	end

	mv:SetButtons(butts)
	mv:SetSideSpeed(0)
	mv:SetForwardSpeed(0)
	mv:SetUpSpeed(0)
end)

-- LA RECHERCHE DE SÉQUENCE NE SE FAIT QUE POUR UN JOUEUR ASSIS, ET UNE FOIS
-- PAR MODÈLE.
--
-- `LookupSequence` est un balayage linéaire de toutes les séquences du modèle,
-- avec comparaison de chaînes ; quand il ÉCHOUE, le moteur balaie ensuite toutes
-- les activités — le double. `pose_ducking_02` est une séquence HL2 que la
-- plupart des modèles Arkaia n'ont pas.
--
-- Avant : la recherche était faite pour CHAQUE joueur, à CHAQUE tick, AVANT de
-- regarder s'il était assis. Mesuré le 21/08 en guerre, 54 joueurs : 840
-- recherches par seconde, presque toutes en échec — 55 % du coût total des
-- recherches de séquences du serveur, soit ~2,5 ms par frame sur un fil
-- principal à 51-65 %. Pour un résultat qui n'était lu que par les assis.
--
-- Le résultat ne dépend que du modèle : il est gardé par modèle. Écriture
-- VÉRIFIÉE (`GetSequenceName` doit rendre le nom demandé) : côté client, pendant
-- le chargement d'un modèle, `LookupSequence` peut rendre un id de substitution
-- qu'il ne faut surtout pas retenir. Un échec est retenté toutes les 5 s, pas à
-- chaque tick.
local seqCache = {}   -- [modele] = id verifie, ou { t = echeance } apres un echec
local function GroundSitSeq(ply)
	local mdl = ply:GetModel()
	local c = seqCache[mdl]
	if type(c) == "number" then return c end
	if c and CurTime() < c.t then return -1 end

	local id = ply:LookupSequence("pose_ducking_02") or -1
	if id >= 0 and string.lower(ply:GetSequenceName(id) or "") == "pose_ducking_02" then
		seqCache[mdl] = id
		return id
	end
	seqCache[mdl] = { t = CurTime() + 5 }
	return id >= 0 and id or -1
end

hook.Add("CalcMainActivity", TAG .. "CalcMainActivity", function(ply, vel)
	if ASSIS and not ASSIS[ply] then return end
	if not ply:GetNWBool(TAG) then return end
	if vel:Length2DSqr() >= 1 then return end
	-- Même retour qu'avant, y compris l'id -1 quand le modèle n'a pas la
	-- séquence : le moteur retombe alors sur l'activité.
	return ACT_MP_SWIM, GroundSitSeq(ply)
end)

if SERVER then
	local AllowGroundSit = CreateConVar("sitting_allow_ground_sit", "1", {FCVAR_ARCHIVE}, "Allows people to sit on the ground on your server", 0, 1)

	hook.Add("SetupMove", "SitAny_GroundSit_StopAnim", function(ply, mv)
		if not ASSIS[ply] then return end
		if not ply:GetNWBool(TAG) then
			if ply._ark_ground_sitting then
				ply._ark_ground_sitting = nil
				if ARK_ANIM then ARK_ANIM:Stop(ply) end
			end
			ASSIS[ply] = nil
		end
	end)

	hook.Add("HandleSit", "GroundSit", function(ply, dists, EyeTrace)
		if #dists == 0 and ply:GetInfoNum("sitting_ground_sit", 1) == 1 and AllowGroundSit:GetBool() and ply:EyeAngles().p > 80 then
			local t = hook.Run("OnGroundSit", ply, EyeTrace)
			if t == false then
				return
			end

			if not ply:GetNWBool(TAG) then
				ASSIS[ply] = true
				ply:SetNWBool(TAG, true)
				ply.LastSit = CurTime() + 1
				ply._ark_ground_sitting = true
				if ARK_ANIM then ARK_ANIM:Play(ply, "ark_sit", true) end
				return true
			end
		end
	end)

	concommand.Add("ground_sit", function(ply)
		-- Depuis la console serveur, ply est NULL.
		if not IsValid(ply) then return end
		if AllowGroundSit:GetBool() and (not ply.LastSit or ply.LastSit < CurTime()) then
			local wasSitting = ply:GetNWBool(TAG)
			-- Memes etats interdits que l'assise sur un siege (sitsv.lua) ;
			-- se relever reste toujours permis.
			if not wasSitting and SitAnywhere.EtatSansAssise and SitAnywhere.EtatSansAssise(ply) then return end
			if not wasSitting then ASSIS[ply] = true end
			ply:SetNWBool(TAG, not wasSitting)
			ply.LastSit = CurTime() + 1
			if ARK_ANIM then
				if not wasSitting then
					ply._ark_ground_sitting = true
					ARK_ANIM:Play(ply, "ark_sit", true)
				else
					ply._ark_ground_sitting = nil
					ARK_ANIM:Stop(ply)
				end
			end
		end
	end)
else
	CreateClientConVar("sitting_ground_sit", "1.00", true, true, "Toggles the ability for you to sit on the ground", 0, 1)
end


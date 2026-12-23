-- oink.industries
-- lua source: addons/kvn_etoile/lua/kvn_etoile/cl_sons.lua






local E = KvnEtoile

local S = "kvn_etoile/"
E.Sons = {
	sirene     = { S .. "sirene.mp3", "ambient/alarms/alarm1.wav" },
	rideau     = { S .. "rideau.mp3", "plats/rackmove1.wav" },
	rideau_fin = { S .. "rideau_fin.mp3", "doors/heavy_metal_stop1.wav" },
	caisse     = { S .. "caisse.mp3", "physics/wood/wood_crate_break3.wav" },
	cabine     = { S .. "cabine.mp3", "plats/elevator_move_loop1.wav" },
	ding       = { S .. "ding.mp3", "plats/elevbell1.wav" },
	lance      = { S .. "lance.mp3", "ambient/levels/labs/electric_explosion1.wav" },
	surchauffe = { S .. "surchauffe.mp3", "ambient/alarms/klaxon1.wav" },
	relance    = { S .. "relance.mp3", "buttons/button1.wav" },
	verrou     = { S .. "verrou.mp3", "physics/metal/metal_solid_impact_hard1.wav" },
	porte      = { S .. "porte.mp3", "doors/heavy_metal_stop1.wav" },
	billets    = { S .. "billets.mp3", "physics/cardboard/cardboard_box_impact_soft1.wav" },
	lingot     = { S .. "lingot.mp3", "physics/metal/metal_box_impact_soft1.wav" },
	etoile     = { S .. "etoile.mp3", "ambient/levels/labs/teleport_postblast_thunder1.wav" },
	explosion  = { S .. "explosion.mp3", "ambient/explosions/explode_4.wav" },
	helico     = { S .. "helico.mp3", "npc/attack_helicopter/aheli_rotor_loop1.wav" },
	telephone  = { S .. "telephone.mp3", "buttons/blip1.wav" },
	carte      = { S .. "carte.mp3", "buttons/button14.wav" },
	victoire   = { S .. "victoire.mp3", "ambient/levels/citadel/strange_talk3.wav" },
	echec      = { S .. "echec.mp3", "ambient/alarms/warningbell1.wav" },
	porte_toit = { S .. "porte_toit.mp3", "doors/door_metal_thin_open1.wav" },
	lance_boucle = { S .. "lance_boucle.mp3", "ambient/fire/fire_small_loop2.wav" },
	fige       = { S .. "fige.mp3", "buttons/button9.wav" },
	alerte_ville = { S .. "alerte_ville.mp3", "ambient/alarms/warningbell1.wav" },
	souffle    = { S .. "souffle.mp3" },
}

local choisis = {}
function E.FichierSon(nom)
	local c = choisis[nom]
	if c ~= nil then return c or nil end
	local liste = E.Sons[nom]
	if not liste then choisis[nom] = false return nil end
	for _, f in ipairs(liste) do
		if file.Exists("sound/" .. f, "GAME") then choisis[nom] = f return f end
	end
	choisis[nom] = false
	return nil
end





local VOLUME_SONS = CreateClientConVar("kvn_etoile_volume", "0.35", true, false, "Volume des sons du casse de L'Étoile (0 à 1)")
function E.VolumeSons() return math.Clamp(VOLUME_SONS:GetFloat(), 0, 1) end


function E.Son2D(f, volume)
	if not f or not file.Exists("sound/" .. f, "GAME") then return end
	local v = math.Clamp((volume or 1) * E.VolumeSons(), 0, 1)
	if v <= 0 then return end
	sound.PlayFile("sound/" .. f, "noplay noblock", function(c)
		if not IsValid(c) then return end
		c:SetVolume(v)
		c:Play()
	end)
end


function E.Son(nom, pos, niveau, volume, hauteur)
	local f = E.FichierSon(nom)
	if not f then return end
	if pos then
		sound.Play(f, pos, math.max(55, (niveau or 85) - 15), hauteur or 100, math.Clamp((volume or 1) * E.VolumeSons(), 0, 1))
	else
		E.Son2D(f, volume or 1)
	end
end



local couche, canal, volume = nil, nil, 0
local cible = 0
local VOLUME = CreateClientConVar("kvn_etoile_musique", "0.5", true, false, "Volume de la musique du casse (0 à 1)")









local fondus, generation = 0, 0

local function eteindre(c)
	if not IsValid(c) then return end
	fondus = fondus + 1
	local nomT, pas = "KvnEtoile_Fondu_" .. fondus, 0
	timer.Create(nomT, 0.05, 20, function()
		pas = pas + 1
		if not IsValid(c) then timer.Remove(nomT) return end
		c:SetVolume(math.max(0, c:GetVolume() - 0.05))
		if c:GetVolume() <= 0.01 or pas >= 20 then c:Stop() timer.Remove(nomT) end
	end)
end

function E.Musique(nom)
	if nom == couche then return end
	couche = nom
	generation = generation + 1
	local g = generation
	eteindre(canal)
	canal = nil
	if not nom then return end
	local f = "sound/" .. S .. "musique_" .. nom .. ".mp3"
	if not file.Exists(f, "GAME") then return end
	sound.PlayFile(f, "noplay noblock", function(c)
		if not IsValid(c) then return end
		if g ~= generation or couche ~= nom then c:Stop() return end
		c:EnableLooping(nom ~= "victoire" and nom ~= "echec")
		c:SetVolume(0)
		c:Play()
		canal = c
		volume = 0
	end)
end

hook.Add("Think", "KvnEtoile_Musique", function()
	if not IsValid(canal) then return end
	cible = math.Clamp(VOLUME:GetFloat(), 0, 1) * 0.45
	if volume < cible then
		volume = math.min(cible, volume + FrameTime() * 0.5)
		canal:SetVolume(volume)
	end
end)


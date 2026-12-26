-- oink.industries
-- lua source: addons/lbdh_avions/lua/autorun/lbdh_avions_sounds.lua
AddCSLuaFile()

--[[ LBDH Avions — sons manquants depuis le passage à la base LFS version LVS.

     L'ancienne base LFS déclarait ces noms de sons dans son avion d'exemple
     `lunasflightschool_bf109`. La nouvelle base a supprimé cette entité mais a
     GARDÉ les fichiers .wav (sound/lfs/bf109/...). Résultat : les avions qui
     réutilisent ces noms n'émettaient plus rien — mitrailleuses muettes sur le
     pack BF-109 et le Ju 87 (ils partagent BF109_FIRE*), et sons
     moteur muets sur le pack BF-109.

     On redéclare donc ces noms à l'identique (mêmes canal / volume / niveau
     que la base d'origine). Les fichiers visés sont fournis par la base LFS
     montée (workshop 3111031938). ]]

-- Mitrailleuses de nez (BF-109, Ju 87…)
sound.Add( {
	name = "BF109_FIRE_LOOP",
	channel = CHAN_WEAPON,
	volume = 1.0,
	level = 90,
	sound = "lfs/bf109/weapons/nose_loop.wav"
} )

sound.Add( {
	name = "BF109_FIRE_LASTSHOT",
	channel = CHAN_WEAPON,
	volume = 1.0,
	level = 90,
	sound = "lfs/bf109/weapons/nose_lastshot.wav"
} )

-- Mitrailleuses d'ailes
sound.Add( {
	name = "BF109_FIRE2_LOOP",
	channel = CHAN_ITEM,
	volume = 1.0,
	level = 90,
	sound = "lfs/bf109/weapons/wing_loop.wav"
} )

sound.Add( {
	name = "BF109_FIRE2_LASTSHOT",
	channel = CHAN_ITEM,
	volume = 1.0,
	level = 90,
	sound = "lfs/bf109/weapons/wing_lastshot.wav"
} )

-- Moteur du pack BF-109 (le "^" = son joué aussi en vue intérieure)
sound.Add( {
	name = "LFS_BF109_RPM1",
	channel = CHAN_STATIC,
	volume = 1.0,
	level = 125,
	sound = "^lfs/bf109/rpm_1.wav"
} )

sound.Add( {
	name = "LFS_BF109_RPM2",
	channel = CHAN_STATIC,
	volume = 1.0,
	level = 125,
	sound = "^lfs/bf109/rpm_2.wav"
} )

sound.Add( {
	name = "LFS_BF109_RPM3",
	channel = CHAN_STATIC,
	volume = 1.0,
	level = 125,
	sound = "^lfs/bf109/rpm_3.wav"
} )

sound.Add( {
	name = "LFS_BF109_RPM4",
	channel = CHAN_STATIC,
	volume = 1.0,
	level = 125,
	sound = "^lfs/bf109/rpm_4.wav"
} )

sound.Add( {
	name = "LFS_BF109_DIST",
	channel = CHAN_STATIC,
	volume = 1.0,
	level = 125,
	sound = "^lfs/bf109/dist.wav"
} )

-- Passage à basse altitude : le pack BF-109 émet "BF109_FLYBY", que même
-- l'ancienne base ne déclarait pas (son muet depuis toujours). Le fichier
-- existe dans la base actuelle, on le déclare donc au passage.
sound.Add( {
	name = "BF109_FLYBY",
	channel = CHAN_STATIC,
	volume = 1.0,
	level = 125,
	sound = "lfs/bf109/flyby.wav"
} )

-- P-51 Mustang (4 variantes) : le pack jouait ses .wav en chemin brut, donc au
-- niveau par défaut (75 dB) — on l'entendait bien moins loin que les avions
-- allemands (125 dB). Mêmes fichiers, déclarés au même niveau que le BF-109.
local P51 = {
	RPM1 = "rpm1", RPM2 = "rpm2", RPM3 = "rpm3", RPM4 = "rpm4", DIST = "dist",
}

for nom, fichier in pairs( P51 ) do
	sound.Add( {
		name = "LBDH_P51_" .. nom,
		channel = CHAN_STATIC,
		volume = 1.0,
		level = 125,
		sound = "^reiktek_industries/p51_h5/" .. fichier .. ".wav"
	} )
end

sound.Add( {
	name = "LBDH_P51_FLYBY",
	channel = CHAN_STATIC,
	volume = 1.0,
	level = 125,
	sound = "reiktek_industries/p51_h5/flyby.wav"
} )


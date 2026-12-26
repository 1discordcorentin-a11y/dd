-- oink.industries
-- lua source: addons/lbdh_gred_patch/lua/autorun/gred_emplacement_materials.lua
-- Envoi au client des overlays de visee du pack "Gredwitch's Emplacement Pack".
--
-- Le pack (Workshop 1391460275) est monte en addon LOCAL (SFTP) : il n'est PAS dans
-- cfg/srcds_addons.txt, donc le client ne telecharge jamais son dossier materials/.
-- Les autres overlays gredwitch (tanksights, canonsight allemand 01/03) arrivent quand
-- meme via "Gredwitch's Base" (1131455085) et le canonsight allemand 02 via
-- "Military Stuff 1" (3751994347) -- mais ces trois-la n'existent QUE dans le pack
-- emplacement. Sans eux, surface.GetTextureID() renvoie la texture d'erreur et le
-- joueur se prend un damier rose plein ecran :
--
--   overlay_binoculars              -> clic droit avec gred_emp_binoculars
--   overlay_american_canonsight_01  -> gred_emp_m2a1, gred_emp_m5
--   overlay_british_canonsight_01   -> gred_emp_6pdr
--
-- Les fichiers sont deja presents sur le FastDL de cfg/server.cfg (verifie : les six
-- repondent 200, avec leur .bz2). Les VTF font 4 Mo brut mais sont quasi transparents,
-- donc ~85-130 Ko compresses : ~344 Ko de telechargement reel par client.
-- Voir [[project_lbdh_m3_missing_materials]] pour la meme methode.

if not SERVER then return end

-- Cas a part : overlay_german_canonsight_02 (viseur du leFH 18 -- gred_emp_lefh18,
-- le canon de l'Artillerie allemande -- et des Pak 38/40/43). Son VTF n'existe nulle
-- part : ni dans Gredwitch's Base, ni dans "content lbdh", ni dans le dossier
-- materials/ du pack emplacement, dont l'upload SFTP s'est interrompu en plein
-- "overlay_german_canonsight_01" (d'ou le .vtf.filepart reste sur place ; _02 est le
-- fichier juste apres dans l'ordre alphabetique). On envoie donc un VMT de
-- substitution, pose dans materials/gredwitch/ de cet addon, qui pointe vers le VTF
-- "overlay_german_canonsight_03" -- deja present chez tous les clients. ~250 octets.
local materials = {
	"materials/gredwitch/overlay_binoculars.vmt",
	"materials/gredwitch/overlay_binoculars.vtf",
	"materials/gredwitch/overlay_american_canonsight_01.vmt",
	"materials/gredwitch/overlay_american_canonsight_01.vtf",
	"materials/gredwitch/overlay_british_canonsight_01.vmt",
	"materials/gredwitch/overlay_british_canonsight_01.vtf",
	"materials/gredwitch/overlay_german_canonsight_02.vmt",
}

for _, path in ipairs(materials) do
	if file.Exists(path, "GAME") then
		resource.AddFile(path)
	else
		ErrorNoHalt("[lbdh_gred_patch] materiau introuvable : " .. path .. "\n")
	end
end


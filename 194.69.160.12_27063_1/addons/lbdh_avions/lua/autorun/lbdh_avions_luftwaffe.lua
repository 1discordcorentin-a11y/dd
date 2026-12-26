-- oink.industries
-- lua source: addons/lbdh_avions/lua/autorun/lbdh_avions_luftwaffe.lua
AddCSLuaFile()

--[[ LBDH Avions — pack « [LFS] Luftwaffe WWII » (Workshop 1602356350).

     Ce pack apporte les Ju 87, le Ju 88 et les Fw 190. Les Fw 190 ne servent
     pas sur le serveur : leur Lua a été retiré de cet addon, mais le pack
     Workshop, toujours monté, porte sa propre copie de leurs entités. On
     empêche donc leur enregistrement ici — sans quoi, notre copie supprimée,
     celle du pack reprendrait simplement la main.

     PreRegisterSENT passe avant l'enregistrement des entités (les autorun
     sont chargés avant lua/entities/), dans les deux réalms : les Fw 190
     n'existent plus nulle part, ni au menu de spawn ni au concessionnaire.
     On ne renvoie false QUE pour eux : une valeur renvoyée pour une autre
     classe couperait la chaîne des autres abonnés (catégories LFS, etc.). ]]

local RETIRES = "gred_lfs_fw190"

hook.Add("PreRegisterSENT", "lbdh_avions_retrait_fw190", function(_, class)
    if isstring(class) and string.StartsWith(class, RETIRES) then return false end
end)

--[[ Sons des Ju 87 / Ju 88, recopiés à l'identique depuis l'autorun du pack
     (lfs_ww2_german_warning.lua). Ils n'étaient déclarés que là : les voici
     dans le dépôt, pour que les Stukas gardent leurs sons le jour où le pack
     sera retiré de la collection au profit d'une version sans Fw 190.
     FW190_FIRE_* reste malgré son nom : le Ju 87 D-5 l'emploie pour ses
     mitrailleuses (fichiers gredwitch/common). Les autres FW190_* (moteur,
     MK 103/108), propres aux Fw 190, ne sont pas repris. ]]

sound.Add( 	{
	name = "JU87_MG15_LOOP",
	channel = CHAN_WEAPON,
	volume = 1.0,
	level = 90,
	sound = "gredwitch/common/mg15_shoot.wav"
} )

sound.Add( 	{
	name = "JU87_MG15_LASTSHOT",
	channel = CHAN_WEAPON,
	volume = 1.0,
	level = 90,
	sound = "gredwitch/common/mg15_stop.wav"
} )

sound.Add( 	{
	name = "JU87_MG81Z_LOOP",
	channel = CHAN_WEAPON,
	volume = 1.0,
	level = 90,
	sound = "gredwitch/common/mg81z_shoot.wav"
} )

sound.Add( 	{
	name = "JU87_BK37",
	channel = CHAN_WEAPON,
	volume = 1.0,
	level = 130,
	sound = "gredwitch/common/bk37_shoot.wav"
} )

sound.Add( 	{
	name = "FW190_FIRE_LOOP",
	channel = CHAN_WEAPON,
	volume = 1.0,
	level = 90,
	sound = "gredwitch/common/mg151_shoot.wav"
} )

sound.Add( 	{
	name = "FW190_FIRE_LASTSHOT",
	channel = CHAN_WEAPON,
	volume = 1.0,
	level = 90,
	sound = "gredwitch/common/mg151_stop.wav"
} )

sound.Add( 	{
	name = "JU87_RPM0",
	channel = CHAN_STATIC,
	volume = 1.0,
	level = 125,
	sound = "^gredwitch/ju87_lfs/ju87_rpm0.wav"
} )

sound.Add( 	{
	name = "JU87_RPM1",
	channel = CHAN_STATIC,
	volume = 1.0,
	level = 125,
	sound = "^gredwitch/ju87_lfs/ju87_rpm1.wav"
} )

sound.Add( 	{
	name = "JU87_RPM2",
	channel = CHAN_STATIC,
	volume = 1.0,
	level = 125,
	sound = "^gredwitch/ju87_lfs/ju87_rpm2.wav"
} )

sound.Add( 	{
	name = "JU87_RPM3",
	channel = CHAN_STATIC,
	volume = 1.0,
	level = 125,
	sound = "^gredwitch/ju87_lfs/ju87_rpm3.wav"
} )

sound.Add( 	{
	name = "JU87_DIST",
	channel = CHAN_STATIC,
	volume = 1.0,
	level = 125,
	sound = "^gredwitch/ju87_lfs/ju87_dist.wav"
} )

sound.Add( 	{
	name = "JU87_SIREN_START",
	channel = CHAN_STATIC,
	volume = 1.0,
	level = 150,
	sound = "gredwitch/ju87_lfs/siren_start_loop.wav"
} )

sound.Add( 	{
	name = "JU87_SIREN_STOP",
	channel = CHAN_STATIC,
	volume = 1.0,
	level = 150,
	sound = "gredwitch/ju87_lfs/siren_end.wav"
} )

sound.Add( 	{
	name = "JU87_START",
	channel = CHAN_STATIC,
	volume = 1.0,
	level = 90,
	sound = "gredwitch/ju87_lfs/ju87_start.wav"
} )

sound.Add( 	{
	name = "JU87_STOP",
	channel = CHAN_STATIC,
	volume = 1.0,
	level = 90,
	sound = "gredwitch/ju87_lfs/ju87_stop.wav"
} )

sound.Add( 	{
	name = "JU88_RPM0",
	channel = CHAN_STATIC,
	volume = 1.0,
	level = 125,
	sound = "^gredwitch/JU88_lfs/JU88_rpm1.wav"
} )

sound.Add( 	{
	name = "JU88_RPM1",
	channel = CHAN_STATIC,
	volume = 1.0,
	level = 125,
	sound = "^gredwitch/JU88_lfs/JU88_rpm2.wav"
} )

sound.Add( 	{
	name = "JU88_RPM2",
	channel = CHAN_STATIC,
	volume = 1.0,
	level = 125,
	sound = "^gredwitch/JU88_lfs/JU88_rpm3.wav"
} )

sound.Add( 	{
	name = "JU88_START",
	channel = CHAN_STATIC,
	volume = 1.0,
	level = 90,
	sound = "gredwitch/JU88_lfs/JU88_start.wav"
} )

sound.Add( 	{
	name = "JU88_STOP",
	channel = CHAN_STATIC,
	volume = 1.0,
	level = 90,
	sound = "gredwitch/JU88_lfs/JU88_stop.wav"
} )

sound.Add( 	{
	name = "JU88_DIST",
	channel = CHAN_STATIC,
	volume = 1.0,
	level = 125,
	sound = "^gredwitch/JU88_lfs/JU88_dist.wav"
} )


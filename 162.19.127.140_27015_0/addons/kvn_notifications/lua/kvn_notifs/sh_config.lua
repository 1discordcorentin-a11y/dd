-- oink.industries
-- lua source: addons/kvn_notifications/lua/kvn_notifs/sh_config.lua


KvnNotif = KvnNotif or {}
local C = {}
KvnNotif.Config = C

C.Echelle = 0.8
C.Haut = 184
C.Devise = "$"
C.Marge = 24
C.Largeur = 360
C.Ecart = 12
C.MaxVisibles = 5


C.Genres = {
	info      = { couleur = Color(127, 232, 220), icone = "info",   son = "garrysmod/ui_click.wav",               hauteur = 115, duree = 4 },
	succes    = { couleur = Color(155, 225, 93),  icone = "check",  son = "garrysmod/content_downloaded.wav",     hauteur = 100, duree = 4 },
	erreur    = { couleur = Color(240, 106, 90),  icone = "cross",  son = "buttons/button10.wav",                 hauteur = 100, duree = 4.5, volume = 0.35 },
	attention = { couleur = Color(255, 159, 67),  icone = "bang",   son = "buttons/blip1.wav",                    hauteur = 100, duree = 5 },
	argent    = { couleur = Color(255, 209, 102), icone = "dollar", son = "ambient/levels/labs/coinslot1.wav",    hauteur = 100, duree = 5 },
	depense   = { couleur = Color(240, 106, 90),  icone = "dollar", son = "garrysmod/ui_click.wav",               hauteur = 90,  duree = 4 },
	xp        = { couleur = Color(180, 139, 232), icone = "star",   son = "garrysmod/ui_return.wav",              hauteur = 125, duree = 4 },
	police    = { couleur = Color(91, 155, 232),  icone = "shield", son = "buttons/blip1.wav",                    hauteur = 85,  duree = 6 },
	attente   = { couleur = Color(255, 159, 67),  icone = "clock",  son = "garrysmod/ui_click.wav",               hauteur = 90,  duree = 3.5 },
	cadenas   = { couleur = Color(127, 232, 220), icone = "lock",   son = nil,                                    hauteur = 100, duree = 2.5 },
	progres   = { couleur = Color(127, 232, 220), icone = "spin",   son = nil,                                    hauteur = 100, duree = 4 },
}


C.ParType = { [0] = "info", [1] = "erreur", [2] = "info", [3] = "info", [4] = "info" }


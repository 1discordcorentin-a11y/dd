-- oink.industries
-- lua source: addons/guthscp-662/lua/guthscp/modules/guthscp662/definitions.lua
-- Catalogue et parametres natifs de ce seul SCP.
return {
    id = "662",
    name = "SCP-662 / M. Deeds",
    team = "TEAM_SCP662",
    weapon = "guthscp_662",
    actions = {["primary"] = "vanish", ["secondary"] = "heal", ["reload"] = "signal"},
    controls = {
        {["slot"] = "primary", ["key"] = "CG", ["label"] = "Disparaître / revenir"},
        {["slot"] = "secondary", ["key"] = "CD", ["label"] = "Soigner"},
        {["slot"] = "reload", ["key"] = "R", ["label"] = "Proposer ses services"},
    },
    options = {
        {["key"] = "enabled", ["name"] = "Activer le SCP", ["type"] = "Bool", ["default"] = true, ["section"] = "Général"},
        {["key"] = "restrict_jobs", ["name"] = "Limiter au métier associé", ["type"] = "Bool", ["default"] = true, ["section"] = "Général"},
        {["key"] = "ignore_scps", ["name"] = "Épargner les autres SCP", ["type"] = "Bool", ["default"] = true, ["section"] = "Immunités"},
        {["key"] = "ignore_teams", ["name"] = "Métiers immunisés", ["type"] = "Teams", ["default"] = {}, ["section"] = "Immunités"},
        {["key"] = "primary_cooldown", ["name"] = "Délai CG (s)", ["type"] = "Number", ["default"] = 4.0, ["section"] = "Délais", ["min"] = 0.1, ["max"] = 600, ["decimals"] = 2},
        {["key"] = "secondary_cooldown", ["name"] = "Délai CD (s)", ["type"] = "Number", ["default"] = 8, ["section"] = "Délais", ["min"] = 0.1, ["max"] = 600, ["decimals"] = 2},
        {["key"] = "reload_cooldown", ["name"] = "Délai R (s)", ["type"] = "Number", ["default"] = 5, ["section"] = "Délais", ["min"] = 0.1, ["max"] = 600, ["decimals"] = 2},
        {["key"] = "range", ["name"] = "Portée des interactions (unités)", ["type"] = "Number", ["default"] = 100.0, ["section"] = "Gameplay", ["min"] = 15, ["max"] = 2000, ["decimals"] = 2},
        {["key"] = "keycard_level", ["name"] = "Niveau d'accès aux portes", ["type"] = "Number", ["default"] = 0, ["section"] = "Gameplay", ["min"] = 0, ["max"] = 5, ["decimals"] = 0},
        {["key"] = "announce_calls", ["name"] = "Afficher les interactions RP à proximité", ["type"] = "Bool", ["default"] = true, ["section"] = "Gameplay"},
        {["key"] = "heal", ["name"] = "Soin maximal transféré", ["type"] = "Number", ["default"] = 20, ["section"] = "Gameplay", ["min"] = 0, ["max"] = 20000, ["decimals"] = 2},
        {["key"] = "heal_duration", ["name"] = "Durée du soin (s)", ["type"] = "Number", ["default"] = 1, ["section"] = "Gameplay", ["min"] = 0.1, ["max"] = 20, ["decimals"] = 2},
        {["key"] = "vanish_duration", ["name"] = "Disparition maximale (s)", ["type"] = "Number", ["default"] = 60, ["section"] = "Gameplay", ["min"] = 1, ["max"] = 300, ["decimals"] = 2},
        {["key"] = "channel_move_scale", ["name"] = "Vitesse pendant une action", ["type"] = "Number", ["default"] = 0.35, ["section"] = "Canalisation", ["min"] = 0, ["max"] = 1, ["decimals"] = 2},
        {["key"] = "channel_move_tolerance", ["name"] = "Déplacement annulant l'action (unités)", ["type"] = "Number", ["default"] = 64, ["section"] = "Canalisation", ["min"] = 0, ["max"] = 500, ["decimals"] = 2},
        {["key"] = "call_sounds", ["name"] = "Appels / voix", ["type"] = "String[]", ["default"] = {"buttons/blip1.wav"}, ["section"] = "Sons", ["desc"] = "Chemins relatifs à sound/. Choix aléatoire dans la liste. Liste vide : silencieux."},
        {["key"] = "heal_sounds", ["name"] = "Soin / douleur", ["type"] = "String[]", ["default"] = {"items/smallmedkit1.wav"}, ["section"] = "Sons", ["desc"] = "Chemins relatifs à sound/. Choix aléatoire dans la liste. Liste vide : silencieux."},
        {["key"] = "vanish_sounds", ["name"] = "Disparition", ["type"] = "String[]", ["default"] = {"ambient/machines/teleport3.wav"}, ["section"] = "Sons", ["desc"] = "Chemins relatifs à sound/. Choix aléatoire dans la liste. Liste vide : silencieux."},
        {["key"] = "sounds_enabled", ["name"] = "Activer les sons", ["type"] = "Bool", ["default"] = true, ["section"] = "Sons"},
        {["key"] = "sound_level", ["name"] = "Portée sonore Source", ["type"] = "Number", ["default"] = 75, ["section"] = "Sons", ["min"] = 30, ["max"] = 110, ["decimals"] = 0},
        {["key"] = "sound_volume", ["name"] = "Volume", ["type"] = "Number", ["default"] = 0.7, ["section"] = "Sons", ["min"] = 0, ["max"] = 1, ["decimals"] = 2},
        {["key"] = "sound_pitch", ["name"] = "Hauteur", ["type"] = "Number", ["default"] = 100, ["section"] = "Sons", ["min"] = 60, ["max"] = 140, ["decimals"] = 0},
        {["key"] = "effects_enabled", ["name"] = "Activer les effets visuels", ["type"] = "Bool", ["default"] = true, ["section"] = "Présentation"},
    },
    call_text = "M. Deeds se tient à votre service.",
}


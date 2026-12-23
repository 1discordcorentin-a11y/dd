-- oink.industries
-- lua source: addons/guthscp-523/lua/guthscp/modules/guthscp523/definitions.lua
-- Catalogue et parametres natifs de ce seul SCP.
return {
    id = "523",
    name = "SCP-523",
    team = "TEAM_SCP523",
    weapon = "guthscp_523",
    actions = {["primary"] = "disguise", ["secondary"] = "restore", ["reload"] = "select_model"},
    controls = {
        {["slot"] = "primary", ["key"] = "CG", ["label"] = "Se transformer"},
        {["slot"] = "secondary", ["key"] = "CD", ["label"] = "Restaurer"},
        {["slot"] = "reload", ["key"] = "R", ["label"] = "Mémoriser un objet"},
    },
    options = {
        {["key"] = "enabled", ["name"] = "Activer le SCP", ["type"] = "Bool", ["default"] = true, ["section"] = "Général"},
        {["key"] = "restrict_jobs", ["name"] = "Limiter au métier associé", ["type"] = "Bool", ["default"] = true, ["section"] = "Général"},
        {["key"] = "ignore_scps", ["name"] = "Épargner les autres SCP", ["type"] = "Bool", ["default"] = true, ["section"] = "Immunités"},
        {["key"] = "ignore_teams", ["name"] = "Métiers immunisés", ["type"] = "Teams", ["default"] = {}, ["section"] = "Immunités"},
        {["key"] = "primary_cooldown", ["name"] = "Délai CG (s)", ["type"] = "Number", ["default"] = 2, ["section"] = "Délais", ["min"] = 0.1, ["max"] = 600, ["decimals"] = 2},
        {["key"] = "secondary_cooldown", ["name"] = "Délai CD (s)", ["type"] = "Number", ["default"] = 8, ["section"] = "Délais", ["min"] = 0.1, ["max"] = 600, ["decimals"] = 2},
        {["key"] = "reload_cooldown", ["name"] = "Délai R (s)", ["type"] = "Number", ["default"] = 5, ["section"] = "Délais", ["min"] = 0.1, ["max"] = 600, ["decimals"] = 2},
        {["key"] = "range", ["name"] = "Portée des interactions (unités)", ["type"] = "Number", ["default"] = 150.0, ["section"] = "Gameplay", ["min"] = 15, ["max"] = 2000, ["decimals"] = 2},
        {["key"] = "keycard_level", ["name"] = "Niveau d'accès aux portes", ["type"] = "Number", ["default"] = 0, ["section"] = "Gameplay", ["min"] = 0, ["max"] = 5, ["decimals"] = 0},
        {["key"] = "default_model", ["name"] = "Apparence initiale", ["type"] = "String", ["default"] = "models/props_combine/breenbust.mdl", ["section"] = "Métamorphose"},
        {["key"] = "model_blacklist", ["name"] = "Modèles interdits", ["type"] = "String[]", ["default"] = {}, ["section"] = "Métamorphose", ["is_set"] = true},
        {["key"] = "min_radius", ["name"] = "Rayon minimal du modèle", ["type"] = "Number", ["default"] = 8, ["section"] = "Métamorphose", ["min"] = 1, ["max"] = 128, ["decimals"] = 2},
        {["key"] = "max_radius", ["name"] = "Rayon maximal du modèle", ["type"] = "Number", ["default"] = 100, ["section"] = "Métamorphose", ["min"] = 8, ["max"] = 256, ["decimals"] = 2},
        {["key"] = "disguise_health", ["name"] = "Intégrité de l'apparence", ["type"] = "Number", ["default"] = 300, ["section"] = "Métamorphose", ["min"] = 1, ["max"] = 20000, ["decimals"] = 2},
        {["key"] = "disguise_duration", ["name"] = "Durée maximale (s)", ["type"] = "Number", ["default"] = 86400, ["section"] = "Métamorphose", ["min"] = 1, ["max"] = 86400, ["decimals"] = 2},
        {["key"] = "disguise_lethal", ["name"] = "Destruction de l'apparence mortelle", ["type"] = "Bool", ["default"] = true, ["section"] = "Métamorphose"},
        {["key"] = "channel_move_scale", ["name"] = "Vitesse pendant une action", ["type"] = "Number", ["default"] = 0.35, ["section"] = "Canalisation", ["min"] = 0, ["max"] = 1, ["decimals"] = 2},
        {["key"] = "channel_move_tolerance", ["name"] = "Déplacement annulant l'action (unités)", ["type"] = "Number", ["default"] = 64, ["section"] = "Canalisation", ["min"] = 0, ["max"] = 500, ["decimals"] = 2},
        {["key"] = "transform_sounds", ["name"] = "Métamorphose", ["type"] = "String[]", ["default"] = {"ambient/levels/labs/teleport_mechanism_windup1.wav"}, ["section"] = "Sons", ["desc"] = "Chemins relatifs à sound/. Choix aléatoire dans la liste. Liste vide : silencieux."},
        {["key"] = "sounds_enabled", ["name"] = "Activer les sons", ["type"] = "Bool", ["default"] = true, ["section"] = "Sons"},
        {["key"] = "sound_level", ["name"] = "Portée sonore Source", ["type"] = "Number", ["default"] = 75, ["section"] = "Sons", ["min"] = 30, ["max"] = 110, ["decimals"] = 0},
        {["key"] = "sound_volume", ["name"] = "Volume", ["type"] = "Number", ["default"] = 0.7, ["section"] = "Sons", ["min"] = 0, ["max"] = 1, ["decimals"] = 2},
        {["key"] = "sound_pitch", ["name"] = "Hauteur", ["type"] = "Number", ["default"] = 100, ["section"] = "Sons", ["min"] = 60, ["max"] = 140, ["decimals"] = 0},
        {["key"] = "effects_enabled", ["name"] = "Activer les effets visuels", ["type"] = "Bool", ["default"] = true, ["section"] = "Présentation"},
    },
    call_text = "Le sujet manifeste sa présence.",
}


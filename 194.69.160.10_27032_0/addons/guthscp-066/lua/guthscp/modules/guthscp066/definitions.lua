-- oink.industries
-- lua source: addons/guthscp-066/lua/guthscp/modules/guthscp066/definitions.lua
-- Catalogue et parametres natifs de ce seul SCP.
return {
    id = "066",
    name = "SCP-066",
    team = "TEAM_SCP066",
    weapon = "guthscp_066",
    actions = {["primary"] = "sting", ["secondary"] = "wave", ["reload"] = "signal"},
    controls = {
        {["slot"] = "primary", ["key"] = "CG", ["label"] = "Abeille"},
        {["slot"] = "secondary", ["key"] = "CD", ["label"] = "Onde sonore"},
        {["slot"] = "reload", ["key"] = "R", ["label"] = "Éric ?"},
    },
    options = {
        {["key"] = "enabled", ["name"] = "Activer le SCP", ["type"] = "Bool", ["default"] = true, ["section"] = "Général"},
        {["key"] = "restrict_jobs", ["name"] = "Limiter au métier associé", ["type"] = "Bool", ["default"] = true, ["section"] = "Général"},
        {["key"] = "ignore_scps", ["name"] = "Épargner les autres SCP", ["type"] = "Bool", ["default"] = true, ["section"] = "Immunités"},
        {["key"] = "ignore_teams", ["name"] = "Métiers immunisés", ["type"] = "Teams", ["default"] = {}, ["section"] = "Immunités"},
        {["key"] = "primary_cooldown", ["name"] = "Délai CG (s)", ["type"] = "Number", ["default"] = 1, ["section"] = "Délais", ["min"] = 0.1, ["max"] = 600, ["decimals"] = 2},
        {["key"] = "secondary_cooldown", ["name"] = "Délai CD (s)", ["type"] = "Number", ["default"] = 120, ["section"] = "Délais", ["min"] = 0.1, ["max"] = 600, ["decimals"] = 2},
        {["key"] = "reload_cooldown", ["name"] = "Délai R (s)", ["type"] = "Number", ["default"] = 5, ["section"] = "Délais", ["min"] = 0.1, ["max"] = 600, ["decimals"] = 2},
        {["key"] = "range", ["name"] = "Portée des interactions (unités)", ["type"] = "Number", ["default"] = 250, ["section"] = "Gameplay", ["min"] = 15, ["max"] = 2000, ["decimals"] = 2},
        {["key"] = "keycard_level", ["name"] = "Niveau d'accès aux portes", ["type"] = "Number", ["default"] = 0, ["section"] = "Gameplay", ["min"] = 0, ["max"] = 5, ["decimals"] = 0},
        {["key"] = "damage", ["name"] = "Dégâts directs", ["type"] = "Number", ["default"] = 5, ["section"] = "Gameplay", ["min"] = 0, ["max"] = 100000, ["decimals"] = 2},
        {["key"] = "announce_calls", ["name"] = "Afficher les interactions RP à proximité", ["type"] = "Bool", ["default"] = true, ["section"] = "Gameplay"},
        {["key"] = "wave_radius", ["name"] = "Portée du cri (unités)", ["type"] = "Number", ["default"] = 200, ["section"] = "Cri", ["min"] = 1, ["max"] = 1000, ["decimals"] = 2},
        {["key"] = "wave_damage", ["name"] = "Dégâts du cri", ["type"] = "Number", ["default"] = 40, ["section"] = "Cri", ["min"] = 0, ["max"] = 1000, ["decimals"] = 2},
        {["key"] = "deaf_radius", ["name"] = "Rayon de surdité (unités)", ["type"] = "Number", ["default"] = 100, ["section"] = "Cri", ["min"] = 0, ["max"] = 1000, ["decimals"] = 2},
        {["key"] = "deaf_duration", ["name"] = "Durée de surdité (s)", ["type"] = "Number", ["default"] = 20, ["section"] = "Cri", ["min"] = 0, ["max"] = 180, ["decimals"] = 2},
        {["key"] = "channel_move_scale", ["name"] = "Vitesse pendant une action", ["type"] = "Number", ["default"] = 0.35, ["section"] = "Canalisation", ["min"] = 0, ["max"] = 1, ["decimals"] = 2},
        {["key"] = "channel_move_tolerance", ["name"] = "Déplacement annulant l'action (unités)", ["type"] = "Number", ["default"] = 64, ["section"] = "Canalisation", ["min"] = 0, ["max"] = 500, ["decimals"] = 2},
        {["key"] = "call_sounds", ["name"] = "Appels / voix", ["type"] = "String[]", ["default"] = {"066/notes1.wav"}, ["section"] = "Sons", ["desc"] = "Chemins relatifs à sound/. Choix aléatoire dans la liste. Liste vide : silencieux."},
        {["key"] = "sting_sounds", ["name"] = "Abeille", ["type"] = "String[]", ["default"] = {"066/roll.wav"}, ["section"] = "Sons", ["desc"] = "Chemins relatifs à sound/. Choix aléatoire dans la liste. Liste vide : silencieux."},
        {["key"] = "wave_sounds", ["name"] = "Cri / onde", ["type"] = "String[]", ["default"] = {"066/beethoven.wav"}, ["section"] = "Sons", ["desc"] = "Chemins relatifs à sound/. Choix aléatoire dans la liste. Liste vide : silencieux."},
        {["key"] = "sounds_enabled", ["name"] = "Activer les sons", ["type"] = "Bool", ["default"] = true, ["section"] = "Sons"},
        {["key"] = "sound_level", ["name"] = "Portée sonore Source", ["type"] = "Number", ["default"] = 75, ["section"] = "Sons", ["min"] = 30, ["max"] = 110, ["decimals"] = 0},
        {["key"] = "sound_volume", ["name"] = "Volume", ["type"] = "Number", ["default"] = 1, ["section"] = "Sons", ["min"] = 0, ["max"] = 1, ["decimals"] = 2},
        {["key"] = "sound_pitch", ["name"] = "Hauteur", ["type"] = "Number", ["default"] = 100, ["section"] = "Sons", ["min"] = 60, ["max"] = 140, ["decimals"] = 0},
        {["key"] = "effects_enabled", ["name"] = "Activer les effets visuels", ["type"] = "Bool", ["default"] = true, ["section"] = "Présentation"},
    },
    call_text = "Éric ?",
}


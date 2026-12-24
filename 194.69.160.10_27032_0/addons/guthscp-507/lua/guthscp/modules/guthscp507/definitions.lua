-- oink.industries
-- lua source: addons/guthscp-507/lua/guthscp/modules/guthscp507/definitions.lua
-- Catalogue et parametres natifs de ce seul SCP.
return {
    id = "507",
    name = "SCP-507",
    team = "TEAM_SCP507",
    weapon = "guthscp_507",
    actions = {["primary"] = "shift", ["secondary"] = "return_shift", ["reload"] = "signal"},
    controls = {
        {["slot"] = "primary", ["key"] = "CG", ["label"] = "Traverser une porte"},
        {["slot"] = "secondary", ["key"] = "CD", ["label"] = "Retour"},
        {["slot"] = "reload", ["key"] = "R", ["label"] = "Manifestation"},
    },
    options = {
        {["key"] = "enabled", ["name"] = "Activer le SCP", ["type"] = "Bool", ["default"] = true, ["section"] = "Général"},
        {["key"] = "restrict_jobs", ["name"] = "Limiter au métier associé", ["type"] = "Bool", ["default"] = true, ["section"] = "Général"},
        {["key"] = "ignore_scps", ["name"] = "Épargner les autres SCP", ["type"] = "Bool", ["default"] = true, ["section"] = "Immunités"},
        {["key"] = "ignore_teams", ["name"] = "Métiers immunisés", ["type"] = "Teams", ["default"] = {}, ["section"] = "Immunités"},
        {["key"] = "primary_cooldown", ["name"] = "Délai CG (s)", ["type"] = "Number", ["default"] = 30.0, ["section"] = "Délais", ["min"] = 0.1, ["max"] = 600, ["decimals"] = 2},
        {["key"] = "secondary_cooldown", ["name"] = "Délai CD (s)", ["type"] = "Number", ["default"] = 2.0, ["section"] = "Délais", ["min"] = 0.1, ["max"] = 600, ["decimals"] = 2},
        {["key"] = "reload_cooldown", ["name"] = "Délai R (s)", ["type"] = "Number", ["default"] = 5, ["section"] = "Délais", ["min"] = 0.1, ["max"] = 600, ["decimals"] = 2},
        {["key"] = "range", ["name"] = "Portée des interactions (unités)", ["type"] = "Number", ["default"] = 350.0, ["section"] = "Gameplay", ["min"] = 15, ["max"] = 2000, ["decimals"] = 2},
        {["key"] = "keycard_level", ["name"] = "Niveau d'accès aux portes", ["type"] = "Number", ["default"] = 0, ["section"] = "Gameplay", ["min"] = 0, ["max"] = 5, ["decimals"] = 0},
        {["key"] = "announce_calls", ["name"] = "Afficher les interactions RP à proximité", ["type"] = "Bool", ["default"] = true, ["section"] = "Gameplay"},
        {["key"] = "phase_interval", ["name"] = "Intervalle entre les tirages (s)", ["type"] = "Number", ["default"] = 60, ["section"] = "Phase dimensionnelle", ["min"] = 1, ["max"] = 600, ["decimals"] = 0},
        {["key"] = "phase_chance", ["name"] = "Chance par tirage (%)", ["type"] = "Number", ["default"] = 16.666666666666668, ["section"] = "Phase dimensionnelle", ["min"] = 0, ["max"] = 100, ["decimals"] = 2},
        {["key"] = "phase_min_duration", ["name"] = "Durée minimale (s)", ["type"] = "Number", ["default"] = 30, ["section"] = "Phase dimensionnelle", ["min"] = 1, ["max"] = 300, ["decimals"] = 0},
        {["key"] = "phase_max_duration", ["name"] = "Durée maximale (s)", ["type"] = "Number", ["default"] = 90, ["section"] = "Phase dimensionnelle", ["min"] = 1, ["max"] = 300, ["decimals"] = 0},
        {["key"] = "channel_move_scale", ["name"] = "Vitesse pendant une action", ["type"] = "Number", ["default"] = 0.35, ["section"] = "Canalisation", ["min"] = 0, ["max"] = 1, ["decimals"] = 2},
        {["key"] = "channel_move_tolerance", ["name"] = "Déplacement annulant l'action (unités)", ["type"] = "Number", ["default"] = 64, ["section"] = "Canalisation", ["min"] = 0, ["max"] = 500, ["decimals"] = 2},
        {["key"] = "call_sounds", ["name"] = "Appels / voix", ["type"] = "String[]", ["default"] = {"buttons/blip1.wav"}, ["section"] = "Sons", ["desc"] = "Chemins relatifs à sound/. Choix aléatoire dans la liste. Liste vide : silencieux."},
        {["key"] = "shift_sounds", ["name"] = "Déplacement", ["type"] = "String[]", ["default"] = {"ambient/machines/teleport3.wav"}, ["section"] = "Sons", ["desc"] = "Chemins relatifs à sound/. Choix aléatoire dans la liste. Liste vide : silencieux."},
        {["key"] = "phase_sounds", ["name"] = "Début de la phase", ["type"] = "String[]", ["default"] = {"scp-049_tension.mp3"}, ["section"] = "Sons", ["desc"] = "Chemins relatifs à sound/. Choix aléatoire dans la liste. Liste vide : silencieux."},
        {["key"] = "sounds_enabled", ["name"] = "Activer les sons", ["type"] = "Bool", ["default"] = true, ["section"] = "Sons"},
        {["key"] = "sound_level", ["name"] = "Portée sonore Source", ["type"] = "Number", ["default"] = 75, ["section"] = "Sons", ["min"] = 30, ["max"] = 110, ["decimals"] = 0},
        {["key"] = "sound_volume", ["name"] = "Volume", ["type"] = "Number", ["default"] = 0.7, ["section"] = "Sons", ["min"] = 0, ["max"] = 1, ["decimals"] = 2},
        {["key"] = "sound_pitch", ["name"] = "Hauteur", ["type"] = "Number", ["default"] = 100, ["section"] = "Sons", ["min"] = 60, ["max"] = 140, ["decimals"] = 0},
        {["key"] = "effects_enabled", ["name"] = "Activer les effets visuels", ["type"] = "Bool", ["default"] = true, ["section"] = "Présentation"},
    },
    call_text = "Le sujet manifeste sa présence.",
}


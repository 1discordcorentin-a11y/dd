-- oink.industries
-- lua source: addons/guthscp-1814/lua/guthscp/modules/guthscp1814/definitions.lua
-- Catalogue et parametres natifs de ce seul SCP.
return {
    id = "1814",
    name = "SCP-1814-LD",
    team = "TEAM_SCP1814",
    weapon = "guthscp_1814",
    actions = {["primary"] = "stone1814", ["secondary"] = "scan"},
    controls = {
        {["slot"] = "primary", ["key"] = "CG", ["label"] = "Pétrifier"},
        {["slot"] = "secondary", ["key"] = "CD", ["label"] = "Observer"},
    },
    options = {
        {["key"] = "enabled", ["name"] = "Activer le SCP", ["type"] = "Bool", ["default"] = true, ["section"] = "Général"},
        {["key"] = "restrict_jobs", ["name"] = "Limiter au métier associé", ["type"] = "Bool", ["default"] = true, ["section"] = "Général"},
        {["key"] = "ignore_scps", ["name"] = "Épargner les autres SCP", ["type"] = "Bool", ["default"] = true, ["section"] = "Immunités"},
        {["key"] = "ignore_teams", ["name"] = "Métiers immunisés", ["type"] = "Teams", ["default"] = {}, ["section"] = "Immunités"},
        {["key"] = "primary_cooldown", ["name"] = "Délai CG (s)", ["type"] = "Number", ["default"] = 1, ["section"] = "Délais", ["min"] = 0.1, ["max"] = 600, ["decimals"] = 2},
        {["key"] = "secondary_cooldown", ["name"] = "Délai CD (s)", ["type"] = "Number", ["default"] = 8, ["section"] = "Délais", ["min"] = 0.1, ["max"] = 600, ["decimals"] = 2},
        {["key"] = "range", ["name"] = "Portée des interactions (unités)", ["type"] = "Number", ["default"] = 1000, ["section"] = "Gameplay", ["min"] = 15, ["max"] = 2000, ["decimals"] = 2},
        {["key"] = "keycard_level", ["name"] = "Niveau d'accès aux portes", ["type"] = "Number", ["default"] = 0, ["section"] = "Gameplay", ["min"] = 0, ["max"] = 5, ["decimals"] = 0},
        {["key"] = "stone_duration", ["name"] = "Durée de pétrification (s)", ["type"] = "Number", ["default"] = 60, ["section"] = "Gameplay", ["min"] = 1, ["max"] = 600, ["decimals"] = 2},
        {["key"] = "max_target_health", ["name"] = "Santé maximale affectée", ["type"] = "Number", ["default"] = 10000, ["section"] = "Gameplay", ["min"] = 1, ["max"] = 100000, ["decimals"] = 2},
        {["key"] = "gaze_dot", ["name"] = "Précision du regard mutuel", ["type"] = "Number", ["default"] = 0.5, ["section"] = "Gameplay", ["min"] = 0, ["max"] = 1, ["decimals"] = 2},
        {["key"] = "require_blink", ["name"] = "Exiger un clignement pour pétrifier", ["type"] = "Bool", ["default"] = true, ["section"] = "Gameplay"},
        {["key"] = "channel_move_scale", ["name"] = "Vitesse pendant une action", ["type"] = "Number", ["default"] = 0.35, ["section"] = "Canalisation", ["min"] = 0, ["max"] = 1, ["decimals"] = 2},
        {["key"] = "channel_move_tolerance", ["name"] = "Déplacement annulant l'action (unités)", ["type"] = "Number", ["default"] = 64, ["section"] = "Canalisation", ["min"] = 0, ["max"] = 500, ["decimals"] = 2},
        {["key"] = "sounds_enabled", ["name"] = "Activer les sons", ["type"] = "Bool", ["default"] = true, ["section"] = "Sons"},
        {["key"] = "sound_level", ["name"] = "Portée sonore Source", ["type"] = "Number", ["default"] = 75, ["section"] = "Sons", ["min"] = 30, ["max"] = 110, ["decimals"] = 0},
        {["key"] = "sound_volume", ["name"] = "Volume", ["type"] = "Number", ["default"] = 0.7, ["section"] = "Sons", ["min"] = 0, ["max"] = 1, ["decimals"] = 2},
        {["key"] = "sound_pitch", ["name"] = "Hauteur", ["type"] = "Number", ["default"] = 100, ["section"] = "Sons", ["min"] = 60, ["max"] = 140, ["decimals"] = 0},
        {["key"] = "anomaly_sounds", ["name"] = "Capacité anormale", ["type"] = "String[]", ["default"] = {"ambient/machines/teleport3.wav"}, ["section"] = "Sons", ["desc"] = "Chemins relatifs à sound/. Choix aléatoire dans la liste. Liste vide : silencieux."},
        {["key"] = "effects_enabled", ["name"] = "Activer les effets visuels", ["type"] = "Bool", ["default"] = true, ["section"] = "Présentation"},
    },
    call_text = "Le sujet manifeste sa présence.",
    allow_without_team = true,
}


-- oink.industries
-- lua source: addons/guthscp-1499/lua/guthscp/modules/guthscp1499/definitions.lua
-- Catalogue et parametres natifs de ce seul SCP.
return {
    id = "1499",
    name = "SCP-1499",
    team = "TEAM_SCP1499",
    weapon = "guthscp_1499",
    actions = {["primary"] = "mask1499", ["secondary"] = "return1499", ["reload"] = "set1499"},
    controls = {
        {["slot"] = "primary", ["key"] = "CG", ["label"] = "Enfiler le masque"},
        {["slot"] = "secondary", ["key"] = "CD", ["label"] = "Retirer / revenir"},
        {["slot"] = "reload", ["key"] = "R", ["label"] = "Définir la destination · staff"},
    },
    options = {
        {["key"] = "enabled", ["name"] = "Activer le SCP", ["type"] = "Bool", ["default"] = true, ["section"] = "Général"},
        {["key"] = "restrict_jobs", ["name"] = "Limiter au métier associé", ["type"] = "Bool", ["default"] = true, ["section"] = "Général"},
        {["key"] = "ignore_scps", ["name"] = "Épargner les autres SCP", ["type"] = "Bool", ["default"] = true, ["section"] = "Immunités"},
        {["key"] = "ignore_teams", ["name"] = "Métiers immunisés", ["type"] = "Teams", ["default"] = {}, ["section"] = "Immunités"},
        {["key"] = "primary_cooldown", ["name"] = "Délai CG (s)", ["type"] = "Number", ["default"] = 2, ["section"] = "Délais", ["min"] = 0.1, ["max"] = 600, ["decimals"] = 2},
        {["key"] = "secondary_cooldown", ["name"] = "Délai CD (s)", ["type"] = "Number", ["default"] = 8, ["section"] = "Délais", ["min"] = 0.1, ["max"] = 600, ["decimals"] = 2},
        {["key"] = "reload_cooldown", ["name"] = "Délai R (s)", ["type"] = "Number", ["default"] = 5, ["section"] = "Délais", ["min"] = 0.1, ["max"] = 600, ["decimals"] = 2},
        {["key"] = "range", ["name"] = "Portée des interactions (unités)", ["type"] = "Number", ["default"] = 100, ["section"] = "Gameplay", ["min"] = 15, ["max"] = 2000, ["decimals"] = 2},
        {["key"] = "keycard_level", ["name"] = "Niveau d'accès aux portes", ["type"] = "Number", ["default"] = 0, ["section"] = "Gameplay", ["min"] = 0, ["max"] = 5, ["decimals"] = 0},
        {["key"] = "destination_x", ["name"] = "Destination X", ["type"] = "Number", ["default"] = 0, ["section"] = "Gameplay", ["min"] = -32768, ["max"] = 32768, ["decimals"] = 2},
        {["key"] = "destination_y", ["name"] = "Destination Y", ["type"] = "Number", ["default"] = 0, ["section"] = "Gameplay", ["min"] = -32768, ["max"] = 32768, ["decimals"] = 2},
        {["key"] = "destination_z", ["name"] = "Destination Z", ["type"] = "Number", ["default"] = 0, ["section"] = "Gameplay", ["min"] = -32768, ["max"] = 32768, ["decimals"] = 2},
        {["key"] = "equip_duration", ["name"] = "Durée de mise en place (s)", ["type"] = "Number", ["default"] = 2, ["section"] = "Gameplay", ["min"] = 0.1, ["max"] = 10, ["decimals"] = 2},
        {["key"] = "destination_map", ["name"] = "Carte de la destination", ["type"] = "String", ["default"] = "", ["section"] = "Gameplay"},
        {["key"] = "channel_move_scale", ["name"] = "Vitesse pendant une action", ["type"] = "Number", ["default"] = 0.35, ["section"] = "Canalisation", ["min"] = 0, ["max"] = 1, ["decimals"] = 2},
        {["key"] = "channel_move_tolerance", ["name"] = "Déplacement annulant l'action (unités)", ["type"] = "Number", ["default"] = 64, ["section"] = "Canalisation", ["min"] = 0, ["max"] = 500, ["decimals"] = 2},
        {["key"] = "sounds_enabled", ["name"] = "Activer les sons", ["type"] = "Bool", ["default"] = true, ["section"] = "Sons"},
        {["key"] = "sound_level", ["name"] = "Portée sonore Source", ["type"] = "Number", ["default"] = 75, ["section"] = "Sons", ["min"] = 30, ["max"] = 110, ["decimals"] = 0},
        {["key"] = "sound_volume", ["name"] = "Volume", ["type"] = "Number", ["default"] = 0.7, ["section"] = "Sons", ["min"] = 0, ["max"] = 1, ["decimals"] = 2},
        {["key"] = "sound_pitch", ["name"] = "Hauteur", ["type"] = "Number", ["default"] = 100, ["section"] = "Sons", ["min"] = 60, ["max"] = 140, ["decimals"] = 0},
        {["key"] = "anomaly_sounds", ["name"] = "Capacité anormale", ["type"] = "String[]", ["default"] = {"ambient/machines/teleport3.wav"}, ["section"] = "Sons", ["desc"] = "Chemins relatifs à sound/. Choix aléatoire dans la liste. Liste vide : silencieux."},
        {["key"] = "effects_enabled", ["name"] = "Activer les effets visuels", ["type"] = "Bool", ["default"] = true, ["section"] = "Présentation"},
        {["key"] = "view_model", ["name"] = "Modèle en première personne", ["type"] = "String", ["default"] = "models/gmod4phun/c_contagion_gasmask.mdl", ["section"] = "Présentation"},
        {["key"] = "world_model", ["name"] = "Modèle dans le monde", ["type"] = "String", ["default"] = "models/scp1499/scp1499mask.mdl", ["section"] = "Présentation"},
    },
    call_text = "Le sujet manifeste sa présence.",
    allow_without_team = true,
}


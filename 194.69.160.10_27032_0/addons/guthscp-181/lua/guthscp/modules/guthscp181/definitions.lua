-- oink.industries
-- lua source: addons/guthscp-181/lua/guthscp/modules/guthscp181/definitions.lua
-- Catalogue et parametres natifs de ce seul SCP.
return {
    id = "181",
    name = "SCP-181-FR",
    team = "TEAM_SCP181",
    weapon = "guthscp_181",
    actions = {["primary"] = "ingest", ["secondary"] = "ambush", ["reload"] = "escape"},
    controls = {
        {["slot"] = "primary", ["key"] = "CG", ["label"] = "Ingérer"},
        {["slot"] = "secondary", ["key"] = "CD", ["label"] = "Affût / vue libre"},
        {["slot"] = "reload", ["key"] = "R", ["label"] = "Fuite"},
    },
    options = {
        {["key"] = "enabled", ["name"] = "Activer le SCP", ["type"] = "Bool", ["default"] = true, ["section"] = "Général"},
        {["key"] = "restrict_jobs", ["name"] = "Limiter au métier associé", ["type"] = "Bool", ["default"] = true, ["section"] = "Général"},
        {["key"] = "ignore_scps", ["name"] = "Épargner les autres SCP", ["type"] = "Bool", ["default"] = true, ["section"] = "Immunités"},
        {["key"] = "ignore_teams", ["name"] = "Métiers immunisés", ["type"] = "Teams", ["default"] = {}, ["section"] = "Immunités"},
        {["key"] = "primary_cooldown", ["name"] = "Délai CG (s)", ["type"] = "Number", ["default"] = 60, ["section"] = "Délais", ["min"] = 0.1, ["max"] = 600, ["decimals"] = 2},
        {["key"] = "secondary_cooldown", ["name"] = "Délai CD (s)", ["type"] = "Number", ["default"] = 3, ["section"] = "Délais", ["min"] = 0.1, ["max"] = 600, ["decimals"] = 2},
        {["key"] = "reload_cooldown", ["name"] = "Délai R (s)", ["type"] = "Number", ["default"] = 12, ["section"] = "Délais", ["min"] = 12, ["max"] = 600, ["decimals"] = 2},
        {["key"] = "range", ["name"] = "Portée de capture (unités)", ["type"] = "Number", ["default"] = 160, ["section"] = "Gameplay", ["min"] = 15, ["max"] = 200, ["decimals"] = 2},
        {["key"] = "keycard_level", ["name"] = "Niveau d'accès aux portes", ["type"] = "Number", ["default"] = 0, ["section"] = "Gameplay", ["min"] = 0, ["max"] = 5, ["decimals"] = 0},
        {["key"] = "damage", ["name"] = "Dégâts directs", ["type"] = "Number", ["default"] = 100000, ["section"] = "Gameplay", ["min"] = 0, ["max"] = 100000, ["decimals"] = 2},
        {["key"] = "ingest_duration", ["name"] = "Durée d'ingestion (s)", ["type"] = "Number", ["default"] = 0.8, ["section"] = "Gameplay", ["min"] = 0.1, ["max"] = 10, ["decimals"] = 2},
        {["key"] = "digestion_delay", ["name"] = "Digestion avant rejet (s)", ["type"] = "Number", ["default"] = 60, ["section"] = "Gameplay", ["min"] = 1, ["max"] = 300, ["decimals"] = 2},
        {["key"] = "waste_lifetime", ["name"] = "Durée des déchets (s)", ["type"] = "Number", ["default"] = 300, ["section"] = "Gameplay", ["min"] = 1, ["max"] = 600, ["decimals"] = 2},
        {["key"] = "escape_duration", ["name"] = "Durée de la fuite (s)", ["type"] = "Number", ["default"] = 2, ["section"] = "Mobilité", ["min"] = 0.5, ["max"] = 4, ["decimals"] = 2},
        {["key"] = "channel_move_scale", ["name"] = "Vitesse pendant une action", ["type"] = "Number", ["default"] = 0.35, ["section"] = "Canalisation", ["min"] = 0, ["max"] = 1, ["decimals"] = 2},
        {["key"] = "channel_move_tolerance", ["name"] = "Déplacement annulant l'action (unités)", ["type"] = "Number", ["default"] = 64, ["section"] = "Canalisation", ["min"] = 0, ["max"] = 500, ["decimals"] = 2},
        {["key"] = "ingest_sounds", ["name"] = "Ingestion", ["type"] = "String[]", ["default"] = {"npc/barnacle/barnacle_gulp1.wav", "npc/barnacle/barnacle_gulp2.wav"}, ["section"] = "Sons", ["desc"] = "Chemins relatifs à sound/. Choix aléatoire dans la liste. Liste vide : silencieux."},
        {["key"] = "digest_sounds", ["name"] = "Rejet", ["type"] = "String[]", ["default"] = {"ambient/levels/canals/toxic_slime_gurgle5.wav"}, ["section"] = "Sons", ["desc"] = "Chemins relatifs à sound/. Choix aléatoire dans la liste. Liste vide : silencieux."},
        {["key"] = "sounds_enabled", ["name"] = "Activer les sons", ["type"] = "Bool", ["default"] = true, ["section"] = "Sons"},
        {["key"] = "sound_level", ["name"] = "Portée sonore Source", ["type"] = "Number", ["default"] = 75, ["section"] = "Sons", ["min"] = 30, ["max"] = 110, ["decimals"] = 0},
        {["key"] = "sound_volume", ["name"] = "Volume", ["type"] = "Number", ["default"] = 0.7, ["section"] = "Sons", ["min"] = 0, ["max"] = 1, ["decimals"] = 2},
        {["key"] = "sound_pitch", ["name"] = "Hauteur", ["type"] = "Number", ["default"] = 100, ["section"] = "Sons", ["min"] = 60, ["max"] = 140, ["decimals"] = 0},
        {["key"] = "effects_enabled", ["name"] = "Activer les effets visuels", ["type"] = "Bool", ["default"] = true, ["section"] = "Présentation"},
    },
    call_text = "L'anomalie attend le prochain protocole.",
}


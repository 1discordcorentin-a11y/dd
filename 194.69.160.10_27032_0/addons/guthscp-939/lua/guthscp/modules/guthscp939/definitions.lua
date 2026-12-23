-- oink.industries
-- lua source: addons/guthscp-939/lua/guthscp/modules/guthscp939/definitions.lua
-- Catalogue et parametres natifs de ce seul SCP.
return {
    id = "939",
    name = "SCP-939",
    team = "TEAM_SCP939",
    weapon = "guthscp_939",
    actions = {["primary"] = "melee", ["secondary"] = "signal"},
    controls = {
        {["slot"] = "primary", ["key"] = "CG", ["label"] = "Morsure"},
        {["slot"] = "secondary", ["key"] = "CD", ["label"] = "Appel vocal"},
    },
    options = {
        {["key"] = "enabled", ["name"] = "Activer le SCP", ["type"] = "Bool", ["default"] = true, ["section"] = "Général"},
        {["key"] = "restrict_jobs", ["name"] = "Limiter au métier associé", ["type"] = "Bool", ["default"] = true, ["section"] = "Général"},
        {["key"] = "ignore_scps", ["name"] = "Épargner les autres SCP", ["type"] = "Bool", ["default"] = true, ["section"] = "Immunités"},
        {["key"] = "ignore_teams", ["name"] = "Métiers immunisés", ["type"] = "Teams", ["default"] = {}, ["section"] = "Immunités"},
        {["key"] = "primary_cooldown", ["name"] = "Délai CG (s)", ["type"] = "Number", ["default"] = 0.43, ["section"] = "Délais", ["min"] = 0.1, ["max"] = 600, ["decimals"] = 2},
        {["key"] = "secondary_cooldown", ["name"] = "Délai CD (s)", ["type"] = "Number", ["default"] = 5, ["section"] = "Délais", ["min"] = 0.1, ["max"] = 600, ["decimals"] = 2},
        {["key"] = "range", ["name"] = "Portée des interactions (unités)", ["type"] = "Number", ["default"] = 200, ["section"] = "Gameplay", ["min"] = 15, ["max"] = 2000, ["decimals"] = 2},
        {["key"] = "keycard_level", ["name"] = "Niveau d'accès aux portes", ["type"] = "Number", ["default"] = 0, ["section"] = "Gameplay", ["min"] = 0, ["max"] = 5, ["decimals"] = 0},
        {["key"] = "damage", ["name"] = "Dégâts directs", ["type"] = "Number", ["default"] = 500, ["section"] = "Gameplay", ["min"] = 0, ["max"] = 100000, ["decimals"] = 2},
        {["key"] = "attack_windup", ["name"] = "Préparation de l'attaque (s)", ["type"] = "Number", ["default"] = 0.15, ["section"] = "Gameplay", ["min"] = 0.05, ["max"] = 2, ["decimals"] = 2},
        {["key"] = "announce_calls", ["name"] = "Afficher les interactions RP à proximité", ["type"] = "Bool", ["default"] = true, ["section"] = "Gameplay"},
        {["key"] = "channel_move_scale", ["name"] = "Vitesse pendant une action", ["type"] = "Number", ["default"] = 0.35, ["section"] = "Canalisation", ["min"] = 0, ["max"] = 1, ["decimals"] = 2},
        {["key"] = "channel_move_tolerance", ["name"] = "Déplacement annulant l'action (unités)", ["type"] = "Number", ["default"] = 64, ["section"] = "Canalisation", ["min"] = 0, ["max"] = 500, ["decimals"] = 2},
        {["key"] = "swing_sounds", ["name"] = "Attaque / mouvement", ["type"] = "String[]", ["default"] = {"weapons/iceaxe/iceaxe_swing1.wav"}, ["section"] = "Sons", ["desc"] = "Chemins relatifs à sound/. Choix aléatoire dans la liste. Liste vide : silencieux."},
        {["key"] = "hit_sounds", ["name"] = "Impact", ["type"] = "String[]", ["default"] = {"physics/flesh/flesh_impact_hard1.wav"}, ["section"] = "Sons", ["desc"] = "Chemins relatifs à sound/. Choix aléatoire dans la liste. Liste vide : silencieux."},
        {["key"] = "call_sounds", ["name"] = "Appels / voix", ["type"] = "String[]", ["default"] = {"vo/npc/male01/help01.wav"}, ["section"] = "Sons", ["desc"] = "Chemins relatifs à sound/. Choix aléatoire dans la liste. Liste vide : silencieux."},
        {["key"] = "sounds_enabled", ["name"] = "Activer les sons", ["type"] = "Bool", ["default"] = true, ["section"] = "Sons"},
        {["key"] = "sound_level", ["name"] = "Portée sonore Source", ["type"] = "Number", ["default"] = 75, ["section"] = "Sons", ["min"] = 30, ["max"] = 110, ["decimals"] = 0},
        {["key"] = "sound_volume", ["name"] = "Volume", ["type"] = "Number", ["default"] = 0.7, ["section"] = "Sons", ["min"] = 0, ["max"] = 1, ["decimals"] = 2},
        {["key"] = "sound_pitch", ["name"] = "Hauteur", ["type"] = "Number", ["default"] = 100, ["section"] = "Sons", ["min"] = 60, ["max"] = 140, ["decimals"] = 0},
        {["key"] = "effects_enabled", ["name"] = "Activer les effets visuels", ["type"] = "Bool", ["default"] = true, ["section"] = "Présentation"},
    },
    call_text = "La créature appelle à l'aide.",
}


-- oink.industries
-- lua source: addons/guthscp-at1/lua/guthscp/modules/guthscpat1/definitions.lua
-- Catalogue et parametres natifs de ce seul SCP.
return {
    id = "at1",
    name = "Anomalie T1",
    team = "TEAM_SCPAT1",
    weapon = "guthscp_at1",
    actions = {["primary"] = "concussion", ["secondary"] = "signal"},
    controls = {
        {["slot"] = "primary", ["key"] = "CG", ["label"] = "Projectile de poussée"},
        {["slot"] = "secondary", ["key"] = "CD", ["label"] = "Cri de toucan"},
    },
    options = {
        {["key"] = "enabled", ["name"] = "Activer le SCP", ["type"] = "Bool", ["default"] = true, ["section"] = "Général"},
        {["key"] = "restrict_jobs", ["name"] = "Limiter au métier associé", ["type"] = "Bool", ["default"] = true, ["section"] = "Général"},
        {["key"] = "ignore_scps", ["name"] = "Épargner les autres SCP", ["type"] = "Bool", ["default"] = true, ["section"] = "Immunités"},
        {["key"] = "ignore_teams", ["name"] = "Métiers immunisés", ["type"] = "Teams", ["default"] = {}, ["section"] = "Immunités"},
        {["key"] = "primary_cooldown", ["name"] = "Délai CG (s)", ["type"] = "Number", ["default"] = 2, ["section"] = "Délais", ["min"] = 0.1, ["max"] = 600, ["decimals"] = 2},
        {["key"] = "secondary_cooldown", ["name"] = "Délai CD (s)", ["type"] = "Number", ["default"] = 8, ["section"] = "Délais", ["min"] = 0.1, ["max"] = 600, ["decimals"] = 2},
        {["key"] = "range", ["name"] = "Portée des interactions (unités)", ["type"] = "Number", ["default"] = 100, ["section"] = "Gameplay", ["min"] = 15, ["max"] = 2000, ["decimals"] = 2},
        {["key"] = "keycard_level", ["name"] = "Niveau d'accès aux portes", ["type"] = "Number", ["default"] = 0, ["section"] = "Gameplay", ["min"] = 0, ["max"] = 5, ["decimals"] = 0},
        {["key"] = "announce_calls", ["name"] = "Afficher les interactions RP à proximité", ["type"] = "Bool", ["default"] = true, ["section"] = "Gameplay"},
        {["key"] = "push_radius", ["name"] = "Rayon de la poussée", ["type"] = "Number", ["default"] = 400, ["section"] = "Gameplay", ["min"] = 50, ["max"] = 800, ["decimals"] = 2},
        {["key"] = "push_force", ["name"] = "Force de poussée", ["type"] = "Number", ["default"] = 800, ["section"] = "Gameplay", ["min"] = 0, ["max"] = 1500, ["decimals"] = 2},
        {["key"] = "recoil_force", ["name"] = "Recul / projection du porteur", ["type"] = "Number", ["default"] = 200, ["section"] = "Gameplay", ["min"] = 0, ["max"] = 800, ["decimals"] = 2},
        {["key"] = "fall_protection", ["name"] = "Protection de chute (s)", ["type"] = "Number", ["default"] = 6, ["section"] = "Gameplay", ["min"] = 1, ["max"] = 15, ["decimals"] = 2},
        {["key"] = "projectile_speed", ["name"] = "Vitesse du projectile", ["type"] = "Number", ["default"] = 1500, ["section"] = "Projectiles", ["min"] = 100, ["max"] = 3000, ["decimals"] = 2},
        {["key"] = "projectile_lifetime", ["name"] = "Durée maximale (s)", ["type"] = "Number", ["default"] = 3, ["section"] = "Projectiles", ["min"] = 0.5, ["max"] = 10, ["decimals"] = 2},
        {["key"] = "projectile_guidance", ["name"] = "Guider avec E", ["type"] = "Bool", ["default"] = true, ["section"] = "Projectiles"},
        {["key"] = "channel_move_scale", ["name"] = "Vitesse pendant une action", ["type"] = "Number", ["default"] = 0.35, ["section"] = "Canalisation", ["min"] = 0, ["max"] = 1, ["decimals"] = 2},
        {["key"] = "channel_move_tolerance", ["name"] = "Déplacement annulant l'action (unités)", ["type"] = "Number", ["default"] = 64, ["section"] = "Canalisation", ["min"] = 0, ["max"] = 500, ["decimals"] = 2},
        {["key"] = "call_sounds", ["name"] = "Appels / voix", ["type"] = "String[]", ["default"] = {"ambient/creatures/seagull_idle1.wav"}, ["section"] = "Sons", ["desc"] = "Chemins relatifs à sound/. Choix aléatoire dans la liste. Liste vide : silencieux."},
        {["key"] = "launch_sounds", ["name"] = "Projectile", ["type"] = "String[]", ["default"] = {"weapons/ar2/npc_ar2_altfire.wav"}, ["section"] = "Sons", ["desc"] = "Chemins relatifs à sound/. Choix aléatoire dans la liste. Liste vide : silencieux."},
        {["key"] = "sounds_enabled", ["name"] = "Activer les sons", ["type"] = "Bool", ["default"] = true, ["section"] = "Sons"},
        {["key"] = "sound_level", ["name"] = "Portée sonore Source", ["type"] = "Number", ["default"] = 75, ["section"] = "Sons", ["min"] = 30, ["max"] = 110, ["decimals"] = 0},
        {["key"] = "sound_volume", ["name"] = "Volume", ["type"] = "Number", ["default"] = 0.7, ["section"] = "Sons", ["min"] = 0, ["max"] = 1, ["decimals"] = 2},
        {["key"] = "sound_pitch", ["name"] = "Hauteur", ["type"] = "Number", ["default"] = 100, ["section"] = "Sons", ["min"] = 60, ["max"] = 140, ["decimals"] = 0},
        {["key"] = "effects_enabled", ["name"] = "Activer les effets visuels", ["type"] = "Bool", ["default"] = true, ["section"] = "Présentation"},
    },
    call_text = "L'anomalie manifeste sa présence.",
}


-- oink.industries
-- lua source: addons/parachute/lua/entities/npc_parachute/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "NPC Parachutage"
ENT.Category = "LBDH NPC"
ENT.Spawnable = true

LBDH_PARACHUTE_CONFIG = LBDH_PARACHUTE_CONFIG or {}
LBDH_PARACHUTE_CONFIG.FallHeight = 7000
LBDH_PARACHUTE_CONFIG.PlaneOffset = Vector(0, 0, 250)
LBDH_PARACHUTE_CONFIG.MultiPlayerRadius = 900
LBDH_PARACHUTE_CONFIG.MultiEntityRadius = 900
LBDH_PARACHUTE_CONFIG.MaxUseDistance = 1200
LBDH_PARACHUTE_CONFIG.CandidateRefreshDelay = 0.5

-- worldPos est l'UNIQUE source de vérité : la position de l'icône sur la carte
-- ET le point de largage en sont tous les deux dérivés (voir la calibration plus bas).
-- Ne plus stocker de pinX/pinY à la main : ça décorrélait l'icône du largage réel.
LBDH_PARACHUTE_POINTS = {
    [1] = {
        name = "Point 1",
        worldPos = Vector(2411.927002, 10455.724609, 362.360657)
    },
    [2] = {
        name = "Point 2",
        worldPos = Vector(10922.369141, -6907.712402, 356.792297)
    },
    [3] = {
        name = "Point 3",
        worldPos = Vector(3703.122314, -5690.076660, 387.152435)
    },
    [4] = {
        name = "Point 4",
        worldPos = Vector(-5551.956543, 10652.026367, 382.997314)
    },
    [5] = {
        name = "Point 5",
        worldPos = Vector(6467.258789, 7905.194336, 379.491455)
    }
}

-- Plus de calibration d'image : la carte du menu est un RENDU orthographique du
-- monde vu du dessus (même technique que la minimap CTF, mg_ctf_map.lua). Du coup
-- un pin dessiné à une position = pile cette position monde, sans calibration.
-- On garde juste un clamp générique (limite moteur) pour la persistance.
local MAP_LIMIT = 32768

function LBDH_Parachute_ClampWorldX(x)
    return math.Clamp(tonumber(x) or 0, -MAP_LIMIT, MAP_LIMIT)
end

function LBDH_Parachute_ClampWorldY(y)
    return math.Clamp(tonumber(y) or 0, -MAP_LIMIT, MAP_LIMIT)
end


-- oink.industries
-- lua source: addons/kaven_capital/lua/kaven_capital/cl_polices.lua




local KC = KavenCapital
KC.Polices = KC.Polices or { pretes = false }

local function taille(px)
    return math.max(10, math.floor(px * ScrH() / 1080 + 0.5))
end

function KC.CreerPolices()
    local P = KC.Config.PolicesJeu or {}
    local titre, fort, moyen, gras = P.titre or "Kaven Titre", P.fort or "Kaven Texte Fort", P.moyen or "Kaven Texte Moyen", P.gras or "Kaven Texte Gras"
    local defs = {
        { "KC_Titre28", titre, 28, 400 },
        { "KC_Titre22", titre, 22, 400 },
        { "KC_Titre17", titre, 17, 400 },
        { "KC_Titre14", titre, 14, 400 },
        { "KC_Texte18", fort, 18, 600 },
        { "KC_Texte16", fort, 16, 600 },
        { "KC_Texte14", moyen, 14, 500 },
        { "KC_Gras16", gras, 16, 700 },
        { "KC_3D_Titre", titre, 64, 400 },
        { "KC_3D_Texte", gras, 40, 700 },
    }
    for _, f in ipairs(defs) do
        local px = f[1]:find("^KC_3D") and f[3] or taille(f[3])
        surface.CreateFont(f[1], { font = f[2], size = px, weight = f[4], antialias = true, extended = true })
    end
    KC.Polices.pretes = true
end

hook.Add("InitPostEntity", "KavenCapital_Polices", function() timer.Simple(1, KC.CreerPolices) end)
hook.Add("OnScreenSizeChanged", "KavenCapital_Polices", function() KC.CreerPolices() end)
if IsValid(LocalPlayer()) then KC.CreerPolices() end

function KC.PolicesPretes()
    if not KC.Polices.pretes then KC.CreerPolices() end
    return true
end


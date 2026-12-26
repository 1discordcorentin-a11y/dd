-- oink.industries
-- lua source: addons/lbdh_perf_patch/lua/autorun/client/lbdh_mvp_roue_radiale.lua
-- Menu radial MVP (pack Workshop "Main LBDH", packages/radialmenu) : le dernier triangle de chaque
-- arc est construit avec deux sommets nil (boucle "tri = 1, #inner * 2"), donc DrawPoly recoit
-- une table de moins de 3 sommets. Le moteur le refuse maintenant et la console se remplit de
-- "bad argument #1 to 'DrawPoly' (table must contain at least three vertices)" a chaque image.
-- Ce triangle est degenere (aire nulle) : l'ignorer ne change rien au dessin.
-- drawSubSection est une fonction locale du fichier Workshop : on ne peut pas la remplacer, on
-- filtre donc DrawPoly pendant le seul dessin de la roue.

local function Installer()
    if not (mvp and mvp.package and mvp.package.list) then return false end

    local P = mvp.package.list["radialmenu"]
    if not P or not P.ShowRadialMenu then return false end
    if P.lbdhRoueCorrigee then return true end
    P.lbdhRoueCorrigee = true

    local original = P.ShowRadialMenu

    P.ShowRadialMenu = function(...)
        local resultat = original(...)

        local menu = P.activeRadialMenu
        if IsValid(menu) and menu.DrawRadialMenu and not menu.lbdhRoueCorrigee then
            menu.lbdhRoueCorrigee = true

            local dessin = menu.DrawRadialMenu
            menu.DrawRadialMenu = function(self, w, h)
                local drawPoly = surface.DrawPoly

                surface.DrawPoly = function(sommets)
                    if sommets[1] and sommets[2] and sommets[3] then
                        return drawPoly(sommets)
                    end
                end

                local ok, err = pcall(dessin, self, w, h)
                surface.DrawPoly = drawPoly

                if not ok then error(err, 0) end
            end
        end

        return resultat
    end

    return true
end

-- Le pack peut se charger apres ce fichier : on retente a l'enregistrement du package,
-- a l'entree en jeu, puis une fois par seconde (10 fois) au cas ou.
hook.Add("mvp.package.Registered", "lbdh_roue_radiale", function(package)
    if package and package.GetID and package:GetID() == "radialmenu" then Installer() end
end)

-- Enveloppe obligatoire : Installer retourne true/false, et une valeur retournee arrete
-- InitPostEntity pour les abonnes suivants (echat n'y construisait plus le chat).
hook.Add("InitPostEntity", "lbdh_roue_radiale", function() Installer() end)

timer.Create("lbdh_roue_radiale", 1, 10, function()
    if Installer() then timer.Remove("lbdh_roue_radiale") end
end)

Installer()


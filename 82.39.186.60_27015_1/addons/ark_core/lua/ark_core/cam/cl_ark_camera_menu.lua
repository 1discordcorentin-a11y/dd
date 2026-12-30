-- oink.industries
-- lua source: addons/ark_core/lua/ark_core/cam/cl_ark_camera_menu.lua
-- LE PETIT MENU DE LA CAMERA (menu Echap > Camera, ou ark_camera_menu en console).
--
-- Pose sur le cote, sans voile ni flou : la camera bouge en direct derriere lui, et le clavier reste au jeu, on peut
-- marcher pendant qu'on regle. Les valeurs, leurs bornes et leur sauvegarde sont dans cl_ark_camera.lua
-- (ARK_CAM_REGLAGES). ARK_UI se charge apres ark_core : il n'est lu qu'a l'ouverture.

local fenetre

-- Deux rangees de vues : trois derriere le personnage, puis les deux autres.
local RANGEES = { { 1, 2, 3 }, { 0, 4 } }

local function Pourcent(v) return math.Round(v * 100) .. " %" end
local function Degres(v) return math.Round(v) .. "°" end

function ARK_CAM_REGLAGES.Menu()
    local UI, R = ARK_UI, ARK_CAM_REGLAGES
    if not UI then return end
    if IsValid(fenetre) then fenetre:Close() end

    local S = UI.S
    local f = UI.Frame{ title = "CAMÉRA", w = 400, h = 398, dim = false }
    fenetre = f
    f:SetPos(ScrW() - f:GetWide() - S(48), (ScrH() - f:GetTall()) * 0.5)

    local corps = f.Body
    local large, trou, y = corps:GetWide(), S(UI.SP.sm), 0

    for _, rangee in ipairs(RANGEES) do
        local w = (large - trou * (#rangee - 1)) / #rangee
        for i, vue in ipairs(rangee) do
            local b = UI.Button(corps, R.NOMS[vue], {
                h = 40,
                choisi = function() return R.Vue() == vue end,
                onClick = function() R.SetVue(vue) end,
            })
            b:SetPos((i - 1) * (w + trou), y)
            b:SetWide(w)
        end
        y = y + S(40) + trou
    end
    y = y + S(UI.SP.md)

    local dMin, dMax = R.BornesDistance()
    local fMin, fMax = R.BornesFov()
    local curseurs = {
        UI.Slider(corps, "Distance", { min = dMin, max = dMax, pas = 0.05, format = Pourcent,
            get = R.Distance, set = R.SetDistance, actif = function() return R.Vue() ~= 0 end }),
        UI.Slider(corps, "Champ de vision", { min = fMin, max = fMax, pas = 1, format = Degres,
            get = R.Fov, set = R.SetFov }),
    }
    for _, c in ipairs(curseurs) do
        c:SetPos(0, y)
        c:SetWide(large)
        y = y + c:GetTall() + S(UI.SP.md)
    end

    local b = UI.Button(corps, "Réinitialiser", { h = 40, onClick = R.Reinitialiser })
    b:SetPos(0, corps:GetTall() - b:GetTall())
    b:SetWide(large)
end

concommand.Add("ark_camera_menu", function() ARK_CAM_REGLAGES.Menu() end)


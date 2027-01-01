-- oink.industries
-- lua source: addons/lp_carburant/lua/lp_carburant/cl_carburant.lua
--[[-------------------------------------------------------------------------
    lp_carburant : jauge de carburant (client)
    Décision du 23/10 : la jauge fait partie du compteur de Glide.
    Le compteur des voitures / motos Glide (base_glide_car:DrawVehicleHUD) dessine l'accélérateur en quart de cercle en bas
    à gauche ; la jauge est le quart symétrique en bas à DROITE (même anneau, même épaisseur, mêmes couleurs), qui se
    remplit du bas vers la droite, avec le niveau en litres à l'intérieur du cadran.
    Méthode : on enveloppe la fonction de dessin de Glide à l'exécution (sans toucher à ses fichiers) : on appelle la
    fonction d'origine, puis on dessine la jauge à la position calculée comme Glide (taille = 30 % de la hauteur d'écran,
    décalée de la largeur de la liste des passagers, que l'on récupère sur la fonction de base_glide).
    Si Glide n'est pas là, a changé, ou que son HUD est désactivé : petite jauge au-dessus de la barre du HUD (secours).
---------------------------------------------------------------------------]]
local C = LPCarburant
local H = LPHud
local cfg = C.Config

local function couleurNiveau(k, carb)
    if k < 0.10 then return Color(217, 71, 77) end
    if k < 0.25 then return Color(235, 160, 60) end
    return (Glide and Glide.THEME_COLOR) or Color(56, 113, 179)
end

---------------------------------------------------------------- jauge dans le compteur de Glide
local FOND = Color(30, 30, 30, 220)
local BLANC = Color(255, 255, 255)
local niveauLisse = {}
C.LargeurListe = 0

function C.JaugeGlide(v, sw, sh)
    if not Glide or not Glide.DrawOutlinedCircle then return end
    local litres = C.Litres(v)
    if litres < 0 then return end
    local max = math.max(1, C.Reservoir(v))
    local k = math.Clamp(litres / max, 0, 1)
    niveauLisse[v] = Lerp(math.min(1, FrameTime() * 4), niveauLisse[v] or k, k)
    local kl = niveauLisse[v]
    -- même calcul que Glide (base_glide_car/cl_init.lua, DrawVehicleHUD)
    local size = math.floor(sh * 0.3)
    local x = sw - size - (C.LargeurListe or 0) - math.floor(sh * 0.01)
    local y = sh - size - math.floor(sh * 0.03)
    local r = size * 0.5
    local cx, cy = x + r, y + r
    -- angles de Glide : 0 = bas, 90 = gauche, 180 = haut, 270 = droite ; on masque [début, fin]
    Glide.DrawOutlinedCircle(r, cx, cy, size * 0.04, FOND, 0, 270)                       -- anneau du quart bas droit
    if kl > 0.005 then
        local coul = couleurNiveau(k)
        if k < 0.10 and math.floor(RealTime() * 3) % 2 == 0 then coul = ColorAlpha(coul, 110) end
        Glide.DrawOutlinedCircle(r * 0.985, cx, cy, size * 0.025, coul, -1, 360 - 90 * kl)
    end
    -- niveau en litres, dans le cadran (en bas à droite, sous le régime maximal)
    local carb = cfg.Carburants[C.Type(v)]
    local texte = math.floor(litres + 0.5) .. " L"
    draw.SimpleText(texte, "GlideHUD", x + size * 0.70, y + size * 0.885, k < 0.10 and couleurNiveau(k) or BLANC, 1, 1)
    if carb then
        draw.RoundedBox(2, x + size * 0.70 - size * 0.05, y + size * 0.93, size * 0.10, math.max(2, size * 0.008), Color(carb.couleur[1], carb.couleur[2], carb.couleur[3]))
    end
end

local installe = false
local function installer()
    if installe then return true end
    local car = scripted_ents.GetStored("base_glide_car")
    local base = scripted_ents.GetStored("base_glide")
    if not car or not car.t or not isfunction(car.t.DrawVehicleHUD) then return false end
    -- largeur de la liste des passagers (renvoyée par base_glide:DrawVehicleHUD). 1.1.2 : base_glide_car appelle sa classe de
    -- base par « BaseClass » (DEFINE_BASECLASS → baseclass.Get("base_glide")), une table distincte de scripted_ents.GetStored :
    -- en 1.1.1 seule la seconde était enveloppée → largeur toujours 0 → jauge dessinée sur la liste des passagers.
    local function envelopperBase(t)
        if not t or not isfunction(t.DrawVehicleHUD) or t.LPCarbEnveloppe then return end
        local origB = t.DrawVehicleHUD
        t.DrawVehicleHUD = function(self, w, h)
            local l = origB(self, w, h)
            C.LargeurListe = tonumber(l) or 0
            return l
        end
        t.LPCarbEnveloppe = true
    end
    envelopperBase(baseclass and baseclass.Get("base_glide"))
    envelopperBase(base and base.t)
    if not car.t.LPCarbEnveloppe then
        local orig = car.t.DrawVehicleHUD
        car.t.DrawVehicleHUD = function(self, w, h)
            local r = orig(self, w, h)
            if Glide.Config and Glide.Config.showHUD and C.Gere(self) then
                local ok, err = pcall(C.JaugeGlide, self, w, h)
                if not ok then
                    C.ErreurGlide = true
                    ErrorNoHalt("[lp_carburant] jauge dans le compteur de Glide : " .. tostring(err) .. "\n")
                end
            end
            return r
        end
        car.t.LPCarbEnveloppe = true
    end
    installe = true
    return true
end
-- 1.1.1 : ne JAMAIS renvoyer de valeur depuis un hook (une valeur non nulle arrête les autres hooks du même événement :
-- en 1.1.0, « installer » renvoyait true/false dans InitPostEntity et le menu des personnages ne s'ouvrait plus → joueur figé)
hook.Add("InitPostEntity", "LPCarburant.Glide", function() installer() end)
timer.Simple(1, function() installer() end)
hook.Add("OnReloaded", "LPCarburant.Glide", function() installe = false timer.Simple(1, installer) end)

---------------------------------------------------------------- secours : petite jauge au-dessus de la barre du HUD
if not H then return end
local S = H.S
local police
local function polices() police = H.Police("CarbJauge", 700, 13) end
polices()
hook.Add("LPHud_Echelle", "LPCarburant", function() polices() end)

local fondu, dernier = 0, nil
hook.Add("HUDPaint", "LPCarburant.Jauge", function()
    local moi = LocalPlayer()
    if not IsValid(moi) then return end
    local siege = moi:GetVehicle()
    local v = IsValid(siege) and C.VehiculeDe(siege) or nil
    if v and C.Litres(v) < 0 then v = nil end
    -- le compteur de Glide l'affiche déjà
    if v and installe and not C.ErreurGlide and Glide and Glide.Config and Glide.Config.showHUD and v.DrawVehicleHUD then v = nil end
    if v then dernier = v end
    fondu = H.Lisser(fondu, v and 1 or 0, 10)
    if fondu < 0.02 or not IsValid(dernier) then return end
    local litres, max = math.max(0, C.Litres(dernier)), math.max(1, C.Reservoir(dernier))
    local carb = cfg.Carburants[C.Type(dernier)]
    local k = litres / max
    local w, h = S(210), S(46)
    local x, y = ScrW() / 2 - w / 2, ScrH() - S(122) - h
    local disposition = LPHud and LPHud.Disposition
    if disposition then disposition.Debut("carburant", x, y, w, h, 0.5, 1) end
    local a = 255 * fondu
    H.Boite(x, y, w, h, S(10), { 11, 20, 40 }, 215 * fondu)
    local c = couleurNiveau(k)
    if k < 0.10 and math.floor(RealTime() * 3) % 2 == 0 then a = a * 0.45 end
    H.Texte((carb and carb.court or "Carburant") .. " · " .. C.L(litres) .. " / " .. max .. " L", police, x + S(12), y + S(8), { 243, 239, 227 }, a)
    local bx, by, bw, bh = x + S(12), y + h - S(16), w - S(24), S(7)
    H.Boite(bx, by, bw, bh, S(3), { 19, 30, 54 }, a)
    H.Boite(bx, by, math.max(S(4), bw * k), bh, S(3), { c.r, c.g, c.b }, a)
    if disposition then disposition.Fin() end
end)


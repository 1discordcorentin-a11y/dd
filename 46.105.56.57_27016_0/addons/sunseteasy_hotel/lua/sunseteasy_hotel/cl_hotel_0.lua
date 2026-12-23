-- oink.industries
-- lua source: addons/sunseteasy_hotel/lua/sunseteasy_hotel/cl_hotel.lua
-- Hôtel Sunset, joueur : dessin des étages (seulement ce qui peut se voir), portes, numéros, ascenseur.
local H = SunsetHotel
local DOS = H.Dossier
local LOIN_PORTE = 1000 * 1000 -- au-delà, une porte ouverte ne montre plus sa chambre
local LOIN_NUMERO = 420 * 420

-- ---------------------------------------------------------------- un seul modèle en mémoire par sorte de pièce
local modeles = {}
local function modele(nom)
    local m = modeles[nom]
    if IsValid(m) then return m end
    m = ClientsideModel(DOS .. nom .. ".mdl", RENDERGROUP_OPAQUE)
    if not IsValid(m) then return end
    m:SetNoDraw(true)
    m:DrawShadow(false)
    modeles[nom] = m
    return m
end
local function dessiner(nom, pos, ang, peau)
    local m = modele(nom)
    if not m then return end
    m:SetPos(pos)
    m:SetAngles(ang)
    m:SetSkin(peau or 0)
    m:SetupBones()
    m:DrawModel()
end
function H.Oublier()
    for _, m in pairs(modeles) do
        if IsValid(m) then m:Remove() end
    end
    modeles = {}
end

-- ---------------------------------------------------------------- portes : on voit hotel_porte.mdl à la place du modèle d'origine
H.Battants = H.Battants or {} -- numéro -> entité
local function ouverte(num)
    local e = H.Battants[num]
    if not IsValid(e) or e:IsDormant() then return true end -- dans le doute, on dessine
    return math.abs(math.AngleDifference(e:GetAngles().y, H.Logements[num].yaw)) > .5
end
H.Ouverte = ouverte

local function dessinerPorte(e)
    local l = H.Logements[e.SunsetHotelNumero or 0]
    local ici, n = H.Logement(EyePos())
    if not l or n ~= l.etage then return end -- rien depuis la rue, le casino ou un autre étage
    if ici and ici ~= l and not ouverte(ici.numero) then return end
    dessiner("hotel_porte", e:GetPos(), e:GetAngles())
end
-- SUNSET PERF 22/12/2026 : les portes connues du jeu sont gardées dans une liste, complétée quand une porte arrive et relue
-- en entier toutes les 15 s (avant : toutes les entités parcourues chaque seconde, 1 à 3 ms d'un coup). Tous les battants
-- trouvés = plus rien à chercher.
local portes, relire = {}, 0
hook.Add("OnEntityCreated", "SunsetHotel.Portes", function(e)
    if IsValid(e) and e:GetClass() == "prop_door_rotating" then portes[e] = true end
end)
local function chercher()
    if not GetGlobalBool("SunsetHotel", false) then
        if next(modeles) then H.Oublier() end
        return
    end
    local manque = false
    for num in pairs(H.Logements) do
        if not IsValid(H.Battants[num]) then manque = true break end
    end
    if not manque then return end
    if relire < CurTime() then
        relire = CurTime() + 15
        for _, e in ipairs(ents.FindByClass("prop_door_rotating")) do portes[e] = true end
    end
    for e in pairs(portes) do
        local num = IsValid(e) and e:GetNWInt("SunsetHotel", 0)
        if not num then
            portes[e] = nil
        elseif num > 0 and H.Logements[num] and H.Battants[num] ~= e then
            H.Battants[num] = e
            e.SunsetHotelNumero = num
            e.RenderOverride = dessinerPorte
        end
    end
end
timer.Create("SunsetHotel.Portes", 1, 0, chercher)

-- Le nom des portes ne s'affiche pas à travers les murs du casino (addon opti_sunset_hud)
hook.Add("SunsetHUD.PorteCachee", "SunsetHotel", function(e)
    local l = e.SunsetHotelNumero and H.Logements[e.SunsetHotelNumero]
    if l and H.Etage(LocalPlayer():EyePos()) ~= l.etage then return true end
end)

-- ---------------------------------------------------------------- numéros dorés
surface.CreateFont("SunsetHotel.Numero", { font = "Georgia", size = 92, weight = 700, extended = true })
surface.CreateFont("SunsetHotel.Sens", { font = "Georgia", size = 84, weight = 700, extended = true })
local OR, OMBRE = Color(238, 198, 112), Color(30, 18, 6)
local SUD = Angle(0, 0, 90) -- texte regardant vers -y
local BRONZE, REFLET = Color(84, 50, 16), Color(255, 236, 190) -- sur le linteau clair, l'or ne se lisait pas
local function ecrire(t, police, x, y, ax, c, o)
    draw.SimpleText(t, police, x + 2, y + 3, o or OMBRE, ax, TEXT_ALIGN_CENTER)
    draw.SimpleText(t, police, x, y, c or OR, ax, TEXT_ALIGN_CENTER)
end
local function numeros(n, oeil, aile)
    for _, l in ipairs(H.Liste[n]) do
        if l.aile == aile and oeil:DistToSqr(l.plaque) < LOIN_NUMERO then
            cam.Start3D2D(l.plaque, l.texte, .045)
                ecrire(tostring(l.numero), "SunsetHotel.Numero", 0, 0, TEXT_ALIGN_CENTER)
            cam.End3D2D()
        end
    end
end
-- Numéros de chaque aile, écrits une fois : « 101 – 102 » à l'ouest, « 103 – 104 » à l'est
local ailes = {}
for n, liste in ipairs(H.Liste) do
    ailes[n] = {}
    for _, l in ipairs(liste) do
        local t = ailes[n][l.aile]
        ailes[n][l.aile] = t and (t .. " – " .. l.numero) or tostring(l.numero)
    end
end
local function directions(n, oeil)
    if oeil.y > H.Centre.y - 48 then return end
    cam.Start3D2D(Vector(H.Centre.x, H.Centre.y - 55.25, H.Sols[n] + 112.1), SUD, .05)
        ecrire("‹  " .. ailes[n][-1], "SunsetHotel.Sens", -2000, 0, TEXT_ALIGN_LEFT, BRONZE, REFLET)
        ecrire(ailes[n][1] .. "  ›", "SunsetHotel.Sens", 2000, 0, TEXT_ALIGN_RIGHT, BRONZE, REFLET)
    cam.End3D2D()
end

-- ---------------------------------------------------------------- un étage (appelé par l'entité posée à cet étage)
local DROIT, RETOURNE = Angle(0, 0, 0), Angle(0, 180, 0)
local VUE = Vector(H.Centre.x, H.Centre.y, H.Sols[1])
-- Un logement, et ce que montrent ses fenêtres : la vraie map se voit toute seule, le reste est ajouté ici
local function dessinerLogement(l)
    dessiner(l.modele, l.pos, l.ang, l.peau)
    if l.voile then dessiner("hotel_voile", l.pos, l.ang) end
    if l.vue then dessiner("hotel_vue", VUE, DROIT) end
end
function H.DessinerEtage(ent, flags)
    local oeil = EyePos()
    local ici, n = H.Logement(oeil)
    if not n or H.Sols[n] ~= math.Round(ent:GetPos().z) then return end
    if ici then dessinerLogement(ici) end
    if ici and not ouverte(ici.numero) then return end -- enfermé chez soi : rien d'autre ne se voit

    ent:DrawModel(flags)
    directions(n, oeil)
    local t = H.Types[n]
    local regard = EyeAngles():Forward()
    for aile = -1, 1, 2 do
        local x = H.Centre.x + aile * H.DemiHall
        -- derrière soi (marge de 100 u), une aile ne se voit pas
        local bout = H.Centre.x + aile * 668
        if (math.max((x - oeil.x) * regard.x, (bout - oeil.x) * regard.x) > -100 * math.abs(regard.x)) or math.abs(regard.x) < .75 then
            dessiner("hotel_aile_" .. t, Vector(x, H.Centre.y, H.Sols[n]), aile > 0 and DROIT or RETOURNE)
            numeros(n, oeil, aile)
        end
    end
    for _, l in ipairs(H.Liste[n]) do
        if l ~= ici and oeil:DistToSqr(l.porte) < LOIN_PORTE and (l.porte - oeil):Dot(regard) > -80 and (oeil - l.porte):Dot(l.entree) < 8 and ouverte(l.numero) then dessinerLogement(l) end
    end
end

-- ---------------------------------------------------------------- joueurs et mains éclairés comme la pièce
local force = false
local function rendre()
    if not force then return end
    force = false
    render.SuppressEngineLighting(false)
end
local function eclairer(p)
    if not H.Dedans(p) then return end
    local r, g, b = .56, .44, .31
    force = true
    render.SuppressEngineLighting(true)
    render.ResetModelLighting(r * .74, g * .74, b * .74)
    render.SetModelLighting(BOX_TOP, r * 1.25, g * 1.25, b * 1.25)
    render.SetModelLighting(BOX_FRONT, r * .9, g * .9, b * .9)
    render.SetModelLighting(BOX_BOTTOM, r * .42, g * .42, b * .42)
end
local function moi(ply) return (IsValid(ply) and ply or LocalPlayer()):EyePos() end
-- SUNSET PERF 21/12/2026 : loin de l'hôtel (3 000 u), on ne cherche plus l'étage de chaque joueur dessiné. Demandé une fois par image.
local image, pres = -1, false
local function autour()
    local n = FrameNumber()
    if n ~= image then
        local p, c = EyePos(), H.Centre
        image, pres = n, GetGlobalBool("SunsetHotel", false) and math.abs(p.x - c.x) < 3700 and math.abs(p.y - c.y) < 3300
    end
    return pres
end
-- SUNSET PERF 22/12/2026 : un joueur vu hors de l'hôtel n'y est recherché que 0,1 s plus tard
local dehors = setmetatable({}, { __mode = "k" })
hook.Add("PrePlayerDraw", "SunsetHotel.Lumiere", function(ply)
    if not autour() then return end
    local t = CurTime()
    if (dehors[ply] or 0) > t then return end
    local p = ply:WorldSpaceCenter()
    if H.Dedans(p) then eclairer(p) else dehors[ply] = t + .1 end
end)
hook.Add("PostPlayerDraw", "SunsetHotel.Lumiere", rendre)
hook.Add("PreDrawViewModel", "SunsetHotel.Lumiere", function(_, ply) if autour() then eclairer(moi(ply)) end end)
hook.Add("PostDrawViewModel", "SunsetHotel.Lumiere", rendre)
hook.Add("PreDrawPlayerHands", "SunsetHotel.Lumiere", function(_, _, ply) if autour() then eclairer(moi(ply)) end end)
hook.Add("PostDrawPlayerHands", "SunsetHotel.Lumiere", rendre)
hook.Add("PostDrawTranslucentRenderables", "SunsetHotel.Lumiere", rendre)

-- ---------------------------------------------------------------- ascenseur : rappel de la touche, puis choix de l'étage (style Épuré)
local vise, prochain = nil, 0
hook.Add("HUDPaint", "SunsetHotel.Ascenseur", function()
    local E = Sunset and Sunset.Epure
    local ply = LocalPlayer()
    if not E or not IsValid(ply) or not ply:Alive() or IsValid(H.Menu) then return end
    if prochain < CurTime() then
        prochain = CurTime() + .1
        vise = H.Vise(ply)
    end
    if not vise then return end
    local U, police = E.U, Sunset:CreateFont("Bold", 16)
    local t = "Ascenseur"
    local w = E.LargeurTouche("E", 15)
    local x, y = ScrW() / 2 - (w + U(8) + E.Largeur(t, police)) / 2, ScrH() * .6
    E.Touche(x, y, "E", 15)
    E.Texte(t, police, x + w + U(8), y, E.cTexte, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end)

local function aller(n)
    if IsValid(H.Menu) then H.Menu:Remove() end
    net.Start("SunsetHotel.Aller")
    net.WriteUInt(n, 2)
    net.SendToServer()
end

local function detail(n)
    if n == 0 then return "" end
    local l = H.Liste[n]
    return (H.Types[n] == "suite" and "suites " or "chambres ") .. l[1].numero .. (#l > 2 and " à " or " et ") .. l[#l].numero
end

local function ouvrir(ici)
    if IsValid(H.Menu) then H.Menu:Remove() end
    local E = Sunset and Sunset.Epure
    if not E then return end
    local U = E.U
    local gras, fin = Sunset:CreateFont("Bold", 16), Sunset:CreateFont("Medium", 13)
    local L, ligne = U(250), U(30)
    local p = vgui.Create("EditablePanel")
    H.Menu = p
    p:SetSize(L, ligne * (#H.Sols + 2))
    p:SetPos(ScrW() / 2 - L / 2, ScrH() * .56)
    p:MakePopup()
    p:SetKeyboardInputEnabled(false) -- on garde ses touches : marcher ferme le choix
    local depart = LocalPlayer():GetPos()
    function p:Think()
        local ply = LocalPlayer()
        if not ply:Alive() or ply:GetPos():DistToSqr(depart) > 60 * 60 or gui.IsGameUIVisible() then self:Remove() end
    end
    function p:Paint()
        E.Trait(0, U(5), U(18), E.cAmbre)
        E.Texte("Ascenseur", gras, U(12), U(14), E.cOr, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    local rang = 0
    for n = #H.Sols, 0, -1 do
        rang = rang + 1
        local b = vgui.Create("DButton", p)
        b:SetText("")
        b:SetSize(L, ligne)
        b:SetPos(0, ligne * rang)
        b:SetEnabled(n ~= ici)
        b:SetCursor(n ~= ici and "hand" or "arrow")
        function b:Paint(_, h)
            local la = n == ici
            local f = la and .45 or 1
            local x = U(12) + E.Touche(U(12), h / 2, tostring(n), 13, f) + U(9)
            E.Texte(H.Etages[n], gras, x, h / 2, not la and self:IsHovered() and E.cAmbre or E.cTexte, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, f)
            E.Texte(la and "tu es ici" or detail(n), fin, x + E.Largeur(H.Etages[n], gras) + U(8), h / 2, E.cGris, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, f)
        end
        function b:DoClick() aller(n) end
    end
    H.MenuIci = ici
end
net.Receive("SunsetHotel.Choix", function() ouvrir(net.ReadUInt(2)) end)

-- Les chiffres 0 à 3 choisissent l'étage tant que le choix est ouvert (au lieu de changer d'arme)
hook.Add("PlayerBindPress", "SunsetHotel.Ascenseur", function(_, b, appuye)
    if not IsValid(H.Menu) or not appuye then return end
    local s = string.match(b, "^slot(%d+)$")
    if not s then return end
    local n = tonumber(s) % 10
    if H.Etages[n] and n ~= H.MenuIci then aller(n) end
    return true
end)


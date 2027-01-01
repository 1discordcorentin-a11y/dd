-- oink.industries
-- lua source: addons/lp_hud/lua/lp_hud/cl_selecteur.lua
--[[-------------------------------------------------------------------------
    LP HUD : sélecteur d'armes (remplace celui du jeu, CHudWeaponSelection)

      [1]            [2]            [3]
      Mains          Clés           Glock 17
      Physgun     ▐▌ Tablette  ▐▌   ← arme choisie : tuile bleue, munitions
                     Sac à dos

    - Molette : arme suivante / précédente (toutes les cases, dans l'ordre).
    - Touches 1 à 6 : première arme de la case, puis les suivantes de la même case.
    - Clic gauche : prendre l'arme · clic droit : fermer. Se referme seul après Selecteur.Delai s.
    - hud_fastswitch 1 : les touches 1 à 6 et la molette changent d'arme tout de suite.
    - Physgun en train de tenir un objet (clic gauche maintenu) : la molette reste au physgun.
    Coût : rien quand il est fermé (aucun Think) ; dessin dans HUDPaint seulement quand il est visible.
    Le changement d'arme passe par input.SelectWeapon (même chemin que le sélecteur du jeu : le
    serveur et les addons gardent leur mot à dire, PlayerSwitchWeapon par exemple).
---------------------------------------------------------------------------]]

local H   = LPHud
local cfg = H.Config
local CS  = cfg.Selecteur or {}
if CS.Actif == false then return end
local C   = cfg.Couleurs
local S   = H.S
local floor, max, min = math.floor, math.max, math.min

-- couleurs du logo (comme le F4) : bleu nuit, ivoire, or
local MARINE = C.Marine or { 11, 20, 40 }
local CARTE  = C.MarineCarte or { 19, 30, 54 }
local BORD   = C.MarineBord or { 34, 48, 77 }
local IVOIRE = C.Ivoire or { 243, 239, 227 }
local OR     = C.Or or { 198, 163, 94 }
local GRIS   = C.TexteMarine or { 155, 164, 185 }
local TEXTE_MUN = H.Melange(MARINE, IVOIRE, 0.28)        -- calculées une fois (aucune allocation par image)
local DEGRADE_FOND, DEGRADE_TEXTE = {}, {}
for i = 0, 20 do DEGRADE_FOND[i] = H.Melange(CARTE, IVOIRE, i / 20) DEGRADE_TEXTE[i] = H.Melange(GRIS, MARINE, i / 20) end

H.Selecteur = H.Selecteur or {}
local SEL = H.Selecteur
SEL.ouvert, SEL.choix, SEL.t, SEL.alpha = false, nil, 0, 0
-- Une référence Lua faible peut disparaître entre deux images pour la même arme.
local progression = {}                                  -- par EntIndex, le temps de l'ouverture

---------------------------------------------------------------- polices
local P, L = {}, {}
local function polices()
    P.Num   = H.Police("SelNum", 800, 12)
    P.Arme  = H.Police("SelArme", 600, 12)
    P.Choix = H.Police("SelChoix", 800, 13)
    P.Mun   = H.Police("SelMun", 600, 12)
    for k, v in pairs(P) do L[k] = H.Hauteur(v) end
end
polices()
hook.Add("LPHud_Echelle", "LPHud.Selecteur", polices)

hook.Add("HUDShouldDraw", "LPHud.Selecteur", function(nom)
    if nom == "CHudWeaponSelection" then return false end
end)

---------------------------------------------------------------- liste des armes (case, position, classe)
local function nomArme(w)
    local n = w.GetPrintName and w:GetPrintName() or w:GetClass()
    if isstring(n) and string.sub(n, 1, 1) == "#" then n = language.GetPhrase(n) end
    if not isstring(n) or n == "" then n = w:GetClass() end
    return n
end

local function armes(ply)
    local l = {}
    for _, w in ipairs(ply:GetWeapons()) do
        if IsValid(w) then l[#l + 1] = w end
    end
    table.sort(l, function(a, b)
        local sa, sb = a:GetSlot(), b:GetSlot()
        if sa ~= sb then return sa < sb end
        local pa, pb = a:GetSlotPos(), b:GetSlotPos()
        if pa ~= pb then return pa < pb end
        return a:GetClass() < b:GetClass()
    end)
    return l
end

local function indexDe(liste, w)
    for i, x in ipairs(liste) do if x == w then return i end end
end

---------------------------------------------------------------- ouverture, déplacement, choix
local function peutChoisir(ply)
    if not IsValid(ply) or not ply:Alive() then return false end
    if ply:InVehicle() and not ply:GetAllowWeaponsInVehicle() then return false end
    return true
end

local function son(nom) local ply = LocalPlayer() if IsValid(ply) then ply:EmitSound(nom, 0, 100, 0.4) end end

local function fermer() SEL.ouvert = false end

local function prendre(w)
    if IsValid(w) then
        input.SelectWeapon(w)
        son("Player.WeaponSelected")
    end
    fermer()
end

local function rapide()
    local cv = GetConVar("hud_fastswitch")
    return cv and cv:GetBool()
end

local function montrer(w)
    SEL.choix = w
    SEL.t = RealTime()
    if not SEL.ouvert then SEL.ouvert = true end
    son("Player.WeaponSelectionMoveSlot")
    SEL.apercu = rapide()                               -- affichage seul : le clic gauche reste à l'arme
    if SEL.apercu then
        input.SelectWeapon(w)
        SEL.t = RealTime() - (CS.Delai or 3) + 0.8      -- reste visible un court instant
    end
end

-- molette : sens +1 (suivante) / -1 (précédente)
local function defiler(sens)
    local ply = LocalPlayer()
    local l = armes(ply)
    if #l == 0 then return end
    local depart = (SEL.ouvert and IsValid(SEL.choix)) and SEL.choix or ply:GetActiveWeapon()
    local i = indexDe(l, depart)
    if not i then i = sens > 0 and 0 or 1 end
    montrer(l[(i - 1 + sens) % #l + 1])
end

-- touche de case (1 à 6)
local function caseTouche(n)
    local ply = LocalPlayer()
    local dansCase = {}
    for _, w in ipairs(armes(ply)) do if w:GetSlot() == n - 1 then dansCase[#dansCase + 1] = w end end
    if #dansCase == 0 then return end
    local cur = (SEL.ouvert and IsValid(SEL.choix)) and SEL.choix or nil
    local i = cur and indexDe(dansCase, cur)
    montrer(i and dansCase[i % #dansCase + 1] or dansCase[1])
end

hook.Add("PlayerBindPress", "LPHud.Selecteur", function(ply, bind, presse)
    if not presse or H.Disposition.Edition() then return end
    if H.MenuC and H.MenuC.EstOuvert() then return end
    if LPImmat and LPImmat.PlacementActif and LPImmat.PlacementActif() then
        fermer()
        return
    end
    if bind == "invnext" or bind == "invprev" then
        if not peutChoisir(ply) then return end
        -- physgun qui tient un objet : la molette le rapproche / l'éloigne (comportement du jeu)
        local actif = ply:GetActiveWeapon()
        if IsValid(actif) and actif:GetClass() == "weapon_physgun" and ply:KeyDown(IN_ATTACK) then return end
        defiler(bind == "invnext" and 1 or -1)
        return true
    end
    local n = string.match(bind, "^slot(%d)$")
    if n then
        n = tonumber(n)
        if n < 1 or n > 6 or not peutChoisir(ply) then return end
        caseTouche(n)
        return true
    end
    if SEL.ouvert and not SEL.apercu then
        if bind == "+attack" then prendre(SEL.choix) return true end
        if bind == "+attack2" or bind == "cancelselect" then fermer() son("Player.WeaponSelectionClose") return true end
    end
end)

---------------------------------------------------------------- dessin
local function munitions(w)
    local clip = w:Clip1()
    local ply = LocalPlayer()
    local typ = w:GetPrimaryAmmoType()
    if typ == nil or typ < 0 then return nil end
    local reserve = ply:GetAmmoCount(typ)
    if clip and clip >= 0 then return clip .. " / " .. reserve end
    return tostring(reserve)
end

hook.Add("HUDPaint", "LPHud.Selecteur", function()
    if SEL.ouvert and RealTime() - SEL.t > (CS.Delai or 3) then fermer() end
    local cible = (SEL.ouvert or H.Disposition.Edition("selecteur")) and 1 or 0
    if SEL.alpha == cible and cible == 0 then return end
    -- 3.2.2 : une fois arrivé à 1, on n'y touche plus. Avant, l'opacité redescendait une image sur deux
    -- (1 → 0,9 → 1 → 0,9…) tant que le sélecteur restait ouvert : c'était le scintillement.
    if SEL.alpha < cible then
        SEL.alpha = min(1, SEL.alpha + FrameTime() * 9)
    elseif SEL.alpha > cible then
        SEL.alpha = max(0, SEL.alpha - FrameTime() * 6)
    end
    if SEL.alpha <= 0 then progression = {} return end
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    if not ply:Alive() then fermer() end

    -- colonnes : une par case occupée
    local cases, ordre = {}, {}
    for _, w in ipairs(armes(ply)) do
        local c = w:GetSlot()
        if not cases[c] then cases[c] = {} ordre[#ordre + 1] = c end
        local t = cases[c]
        t[#t + 1] = w
    end
    if #ordre == 0 then return end
    if not IsValid(SEL.choix) then SEL.choix = ply:GetActiveWeapon() end

    local a = SEL.alpha
    local colW, gap = S(178), S(8)
    local rangH, choixH, entH = S(30), S(50), S(26)
    local totalW = #ordre * colW + (#ordre - 1) * gap
    local x0 = floor((ScrW() - totalW) / 2)
    local y0 = S(CS.Haut or 26) - floor((1 - a) * S(10))
    local actif = ply:GetActiveWeapon()

    local rangs = 1
    for _, c in ipairs(ordre) do rangs = max(rangs, #cases[c]) end
    local hauteur = entH + S(6) + choixH + (rangs-1)*(rangH + S(4))
    H.Disposition.Debut("selecteur", x0, y0, totalW, hauteur, 0.5, 0)
    for k, c in ipairs(ordre) do
        local x = x0 + (k - 1) * (colW + gap)
        local y = y0
        local caseChoisie = IsValid(SEL.choix) and SEL.choix:GetSlot() == c
        -- numéro de la case
        H.BoiteBord(x, y, entH, entH, S(8), caseChoisie and OR or MARINE, caseChoisie and OR or BORD, 240 * a)
        H.Texte(tostring(c + 1), P.Num, x + entH / 2, y + (entH - L.Num) / 2, caseChoisie and MARINE or IVOIRE, 255 * a, 1)
        H.Rect(x + entH + S(8), y + entH / 2, colW - entH - S(8), 1, caseChoisie and OR or BORD, (caseChoisie and 200 or 150) * a)
        y = y + entH + S(6)
        for _, w in ipairs(cases[c]) do
            local choisi = w == SEL.choix
            -- la tuile choisie grandit et passe à l'ivoire en douceur (et l'ancienne redescend)
            local id = w:EntIndex()
            local cibleTuile = choisi and 1 or 0
            local kk = Lerp(min(1, FrameTime() * 16), progression[id] or 0, cibleTuile)
            if math.abs(kk - cibleTuile) < 0.001 then kk = cibleTuile end
            progression[id] = kk > 0 and kk or nil
            local i20 = floor(kk * 20 + 0.5)
            local h = floor(Lerp(kk, rangH, choixH) + 0.5)
            H.Boite(x, y, colW, h, S(10) + S(2) * kk, BORD, 225 * a * (1 - kk))
            H.Boite(x + 1, y + 1, colW - 2, h - 2, S(9) + S(2) * kk, DEGRADE_FOND[i20], (225 + 25 * kk) * a)
            if kk > 0.5 then
                local nom = H.Couper(nomArme(w), P.Choix, colW - S(30))
                local mun = munitions(w)
                local ty = mun and (y + (h - L.Choix - S(2) - L.Mun) / 2) or (y + (h - L.Choix) / 2)
                H.Texte(nom, P.Choix, x + S(14), ty, MARINE, 255 * a * (kk - 0.5) * 2)
                if mun then H.Texte(mun, P.Mun, x + S(14), ty + L.Choix + S(2), TEXTE_MUN, 255 * a * (kk - 0.5) * 2) end
            else
                H.Texte(H.Couper(nomArme(w), P.Arme, colW - S(34)), P.Arme, x + S(12), y + (h - L.Arme) / 2, DEGRADE_TEXTE[i20], 255 * a * (1 - kk * 2))
            end
            if w == actif then H.Rond(x + colW - S(14), y + h / 2, S(3.5), OR, 255 * a) end
            y = y + h + S(4)
        end
    end
    H.Disposition.Fin()
end)

-- réapparition : rien ne reste ouvert
gameevent.Listen("player_spawn")
hook.Add("player_spawn", "LPHud.Selecteur", function(d)
    local ply = LocalPlayer()
    if IsValid(ply) and d and d.userid == ply:UserID() then fermer() SEL.alpha = 0 progression = {} end
end)


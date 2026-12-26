-- oink.industries
-- lua source: addons/lbdh_reanimation/lua/lbdh_reanimation/cl_hud.lua
--[[ LBDH Réanimation — affichage en jeu « la lumière qui baisse ». CLIENT.

     Le style validé ne change pas (choisi le 24/09 sur ébauches rendues en jeu, parmi trois propositions) : plus
     de carte, plus de chiffres. À terre, le voile de sang bat comme un cœur et l'image s'éteint à mesure que le
     sang s'en va ; le seul texte qui apparaît est le nom du médecin qui vous relève, au-dessus d'un trait qui se
     remplit. Côté médecin, un mot sous le réticule et le même trait, sans anneau.

     Refait le 10/11 avec les primitives de LimuleLib v3 seulement, pour les textes et le trait : UI.TextMid avec
     UI.Font aux tailles sûres (13 et 14, soit les 17 et 20 px d'avant en hauteur de ligne), trait en UI.RoundRect,
     tailles en UI.S, or lu dans UI.Colors.Accent au moment de dessiner. Avant : polices Segoe UI créées ici, or
     copié une fois au chargement dans les couleurs de l'ancienne lib (v2), rectangles bruts.
     Le voile, la vignette et l'extinction restent des aplats et un maillage du moteur : ce sont des effets d'écran,
     pas de l'interface, et la lib n'a pas de primitive pour un anneau dégradé plein écran.
     Le matériau lbdh/reanimation/sang.png est retiré : aucun client ne l'a jamais eu (voir plus bas).

     Les textes sont posés sur le jeu, pas sur une surface du thème : blanc avec une ombre portée, pas UI.Colors.Text
     (qui devient sombre avec le thème clair).
     Sans la lib v3 : le voile et l'extinction sont dessinés pareil, les textes passent en police du jeu.
     Avec cl_drawhud 0, rien n'est dessiné (ni voile ni texte), comme avant.

     Les fonctions de dessin restent exposées dans LBDH_REA.HUD pour les rendus hors écran, mêmes signatures. ]]

local cfg = LBDH_REA.Config

LBDH_REA.HUD = LBDH_REA.HUD or {}
local HUD = LBDH_REA.HUD

-- Rechargement à chaud : l'ancien fichier recréait ses polices à chaque changement d'écran.
hook.Remove("OnScreenSizeChanged", "LBDH_Rea_Polices")

--[[ Limule.UI avec ce dont l'affichage a besoin. Appelée à chaque image : une fois la lib trouvée, la réponse est
     gardée (la lib ne se décharge pas). L'or de lbdh_limule3 arrive après le chargement : les couleurs sont lues
     dans UI.Colors au moment de dessiner, jamais copiées ici. ]]
local uiTrouvee
function HUD.UIv3()
    if uiTrouvee then return uiTrouvee end
    local L = Limule
    if not L or not L.Booted or L.BootError then return nil end
    local UI = L.UI
    if not (UI and UI.Colors and UI.Colors.Accent and UI.RoundRect and UI.Font and UI.S and UI.TextMid
        and UI.Alpha) then
        return nil
    end
    uiTrouvee = UI
    return UI
end

-- Version anglaise (lbdh_langue) : traduit un libellé qu'on assemble soi-même (« Réanimation en cours » + un nom).
local function T(texte)
    local L = LBDH_Langue
    if L and L.T then return L.T(texte) end
    return texte
end

--[[---------------------------------------------------------------------------
    Textes et trait d'avancement
-----------------------------------------------------------------------------]]

local OPAQUE, ESTOMPE = 255, 200

-- Texte centré sur x, centré à l'œil sur cy, avec son ombre portée. `or_` : dans l'or du thème, sinon en blanc.
local function Texte(UI, txt, police, x, cy, alpha, or_)
    local d = math.max(1, UI.S(1))
    UI.TextMid(txt, police, x + d, cy + d, UI.Alpha(color_black, 170 * alpha / 255), TEXT_ALIGN_CENTER)
    UI.TextMid(txt, police, x, cy, UI.Alpha(or_ and UI.Colors.Accent or color_white, alpha), TEXT_ALIGN_CENTER)
end

-- Trait fin centré sur cx : une piste claire, l'avancement dans l'or du thème.
local function Trait(UI, cx, y, l, fraction)
    local h = math.max(2, UI.S(2))
    local x = math.Round(cx - l / 2)
    UI.RoundRect(x, y, l, h, h, UI.Alpha(color_white, 36))
    local plein = math.Round(l * math.Clamp(fraction, 0, 1))
    if plein > 0 then UI.RoundRect(x, y, plein, h, h, UI.Colors.Accent) end
end

-- Sans LimuleLib v3 : police du jeu, rectangles du moteur.
local COL_OR_REPLI = Color(210, 160, 50)

local function TexteSansLib(txt, x, cy, col)
    draw.SimpleTextOutlined(txt, "Trebuchet18", x, cy, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)
end

local function TraitSansLib(cx, y, l, fraction)
    local x = math.Round(cx - l / 2)
    draw.NoTexture()
    surface.SetDrawColor(255, 255, 255, 36)
    surface.DrawRect(x, y, l, 2)
    surface.SetDrawColor(COL_OR_REPLI)
    surface.DrawRect(x, y, math.Round(l * math.Clamp(fraction, 0, 1)), 2)
end

--[[---------------------------------------------------------------------------
    Voile de sang, vignette, extinction (effets d'écran)
-----------------------------------------------------------------------------]]

--[[ Le voile est dessiné en Lua, sans fichier à livrer. Il y avait aussi une texture, lbdh/reanimation/sang.png :
     elle est sur le serveur mais aucun resource.AddFile ne la déclare, aucun client ne l'a jamais eue et Material()
     rendait l'erreur (constaté en jeu le 25/09 : « je suis à terre et il se passe rien »). Cette branche ne
     dessinait donc jamais rien : retirée le 10/11. Le battement porte sur l'aplat et sur la vignette. ]]
local COL_SANG      = Color(110, 0, 0, 60)
local COL_SANG_BORD = Color(70, 0, 0)

-- Pouls : deux coups rapprochés puis une pause, pas une sinusoïde redressée.
-- math.abs(math.sin(t)) remonte en pointe à chaque passage par zéro : à l'écran
-- cela saute au lieu de battre (« mal animé », 25/09). Deux bosses gaussiennes
-- par cycle donnent le « boum-boum ... boum-boum » attendu.
local function Battement(t)
    local p = t % 1
    return math.min(1, math.exp(-(p * p) / 0.006) + 0.55 * math.exp(-((p - 0.26) ^ 2) / 0.006))
end

function HUD.DessinerSang(intensite)
    local w, h = ScrW(), ScrH()
    intensite = intensite or 1

    -- Sans NoTexture, l'aplat reprendrait la dernière texture posée au lieu du blanc :
    -- rien ne s'affichait (piège coûté le 24/09).
    draw.NoTexture()

    surface.SetDrawColor(COL_SANG.r, COL_SANG.g, COL_SANG.b, math.floor(COL_SANG.a * intensite))
    surface.DrawRect(0, 0, w, h)

    HUD.DessinerVignette(intensite)
end

-- Vignette : un anneau elliptique dont la carte graphique interpole l'alpha
-- entre le bord intérieur (transparent) et le bord extérieur (rouge sombre).
-- Des rectangles concentriques laissaient voir leurs contours et empilaient
-- leur alpha vers le centre : écran entièrement rouge, marches visibles
-- (capture du 25/09). Ici chaque pixel n'est couvert qu'une fois.
--
-- L'anneau va de 0,34 à 0,74 fois la largeur/hauteur : les coins de l'écran
-- tombent à 0,98 du bord extérieur, donc tout ce qui est hors du centre est
-- couvert, et rien n'est dessiné au milieu.
-- Ordre des sommets : intérieur t1, intérieur t2, extérieur t2, extérieur t1.
-- Avec l'axe Y vers le bas c'est le sens horaire, celui que le moteur garde.
local SEGMENTS, COUCHES = 72, 4
local R_INT, R_EXT, ALPHA_MAX = 0.34, 0.74, 150

function HUD.DessinerVignette(intensite)
    local w, h = ScrW(), ScrH()
    local cx, cy = w * 0.5, h * 0.5
    local r, v, b = COL_SANG_BORD.r, COL_SANG_BORD.g, COL_SANG_BORD.b

    draw.NoTexture()
    mesh.Begin(MATERIAL_QUADS, SEGMENTS * COUCHES)

    for c = 0, COUCHES - 1 do
        local ta, tb = c / COUCHES, (c + 1) / COUCHES
        local ra = R_INT + (R_EXT - R_INT) * ta
        local rb = R_INT + (R_EXT - R_INT) * tb
        -- alpha en carré : la vignette reste discrète près du centre
        local aa = math.floor(ALPHA_MAX * ta * ta * intensite)
        local ab = math.floor(ALPHA_MAX * tb * tb * intensite)

        for s = 0, SEGMENTS - 1 do
            local a1 = (s / SEGMENTS) * math.pi * 2
            local a2 = ((s + 1) / SEGMENTS) * math.pi * 2
            local c1, s1 = math.cos(a1), math.sin(a1)
            local c2, s2 = math.cos(a2), math.sin(a2)

            mesh.Color(r, v, b, aa)
            mesh.Position(Vector(cx + c1 * ra * w, cy + s1 * ra * h, 0))
            mesh.AdvanceVertex()

            mesh.Color(r, v, b, aa)
            mesh.Position(Vector(cx + c2 * ra * w, cy + s2 * ra * h, 0))
            mesh.AdvanceVertex()

            mesh.Color(r, v, b, ab)
            mesh.Position(Vector(cx + c2 * rb * w, cy + s2 * rb * h, 0))
            mesh.AdvanceVertex()

            mesh.Color(r, v, b, ab)
            mesh.Position(Vector(cx + c1 * rb * w, cy + s1 * rb * h, 0))
            mesh.AdvanceVertex()
        end
    end

    mesh.End()
end

-- La lumière s'en va : part = 0 (on y voit) à 1 (on part).
-- Deux couches et une courbe : le moteur mélange en linéaire, un noir à 185
-- d'alpha ressort beaucoup plus clair que prévu (mesuré le 24/09 sur capture).
-- Résultat : presque rien au début, nuit noire à la fin.
function HUD.DessinerExtinction(part)
    part = math.Clamp(part, 0, 1)
    if part <= 0 then return end

    local w, h = ScrW(), ScrH()

    draw.NoTexture()
    surface.SetDrawColor(0, 0, 0, math.floor(245 * part ^ 1.7))
    surface.DrawRect(0, 0, w, h)

    if part > 0.6 then
        surface.SetDrawColor(0, 0, 0, math.floor(210 * (part - 0.6) / 0.4))
        surface.DrawRect(0, 0, w, h)
    end
end

--[[---------------------------------------------------------------------------
    À terre : aucun chiffre, l'image parle
-----------------------------------------------------------------------------]]

-- reste : secondes avant de succomber ; progression : 0..1 quand on est
-- réanimé (nil sinon) ; nomSauveteur : médecin en cours.
function HUD.DessinerAuSol(reste, progression, nomSauveteur)
    local w, h = ScrW(), ScrH()
    local duree = math.max(cfg.DureeAuSol, 1)
    local part = 1 - math.Clamp((reste or 0) / duree, 0, 1)

    -- le voile bat au rythme du cœur ; il bat plus vite quand on soigne
    HUD.DessinerSang(0.74 + 0.26 * Battement(CurTime() * (progression and 1.5 or 1.05)))

    -- le noir monte avec le temps, et recule pendant qu'on s'occupe de vous
    HUD.DessinerExtinction((0.30 + part * 0.70) * (progression and (1 - 0.6 * progression) or 1))

    if not progression then return end

    local UI = HUD.UIv3()
    local aNom = nomSauveteur and nomSauveteur ~= ""

    if not UI then
        if aNom then TexteSansLib(nomSauveteur, w / 2, h - 98, color_white) end
        TraitSansLib(w / 2, h - 76, 180, progression)
        return
    end

    local S = UI.S
    if aNom then Texte(UI, nomSauveteur, UI.Font(14, 600), w / 2, h - S(98), OPAQUE) end
    Trait(UI, w / 2, h - S(76), S(180), progression)
end

--[[---------------------------------------------------------------------------
    Côté médecin : un mot sous le réticule, rien de plus
-----------------------------------------------------------------------------]]

-- nom : blessé visé ; progression : 0..1 quand E est maintenu (nil sinon) ;
-- message : texte à la place de l'aide (pas médecin, déjà pris en charge).
function HUD.DessinerSauveteur(nom, progression, message)
    local cx, cy = ScrW() / 2, ScrH() / 2
    local UI = HUD.UIv3()
    local aNom = nom and nom ~= ""

    if not UI then
        if progression then
            if aNom then TexteSansLib(nom, cx, cy + 55, color_white) end
            TraitSansLib(cx, cy + 72, 140, progression)
            return
        end
        TexteSansLib(message or cfg.TexteAide, cx, cy + 55, message and color_white or COL_OR_REPLI)
        if aNom then TexteSansLib(nom, cx, cy + 79, color_white) end
        return
    end

    local S = UI.S
    local ligne1, ligne2 = cy + S(55), cy + S(79)

    if progression then
        if aNom then Texte(UI, nom, UI.Font(13, 500), cx, ligne1, ESTOMPE) end
        Trait(UI, cx, cy + S(72), S(140), progression)
        return
    end

    -- l'aide (ce que le médecin peut faire) dans l'or du thème ; un refus ou « déjà pris en charge », estompé
    if message then
        Texte(UI, message, UI.Font(14, 600), cx, ligne1, ESTOMPE)
    else
        Texte(UI, cfg.TexteAide, UI.Font(14, 600), cx, ligne1, OPAQUE, true)
    end

    if aNom then Texte(UI, nom, UI.Font(13, 500), cx, ligne2, ESTOMPE) end
end

--[[---------------------------------------------------------------------------
    Aiguillage
-----------------------------------------------------------------------------]]

-- Les autres affichages du jeu (cadre de la phase de lbdh_activite, état des blessures, HUD de la lib) n'ont rien
-- à faire là pendant qu'on agonise : tout l'intérêt de cet écran est qu'il ne reste plus de chiffres. Ils
-- consultent ce crochet et s'effacent tant qu'on est à terre. « LimuleLib.HUD.Masquer » est le nom du crochet,
-- gardé tel quel pour ceux qui l'écoutent : ce n'est pas un appel à l'ancienne lib.
hook.Add("LimuleLib.HUD.Masquer", "LBDH_Rea_HUD", function(ply)
    if IsValid(ply) and ply:GetNW2Bool("LBDH_Rea_AuSol", false) then return true end
end)

local cvHUD = GetConVar("cl_drawhud")

hook.Add("HUDPaint", "LBDH_Rea_HUD", function()
    if cvHUD and not cvHUD:GetBool() then return end

    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:Alive() then return end

    if ply:GetNW2Bool("LBDH_Rea_AuSol", false) then
        local sauveteur = ply:GetNW2Entity("LBDH_Rea_Sauveteur", NULL)
        local progression

        if IsValid(sauveteur) then
            progression = math.Clamp((CurTime() - ply:GetNW2Float("LBDH_Rea_Debut", 0)) / cfg.DureeReanimation, 0, 1)
        end

        local reste = math.max(ply:GetNW2Float("LBDH_Rea_Fin", 0) - CurTime(), 0)
        HUD.DessinerAuSol(reste, progression, IsValid(sauveteur) and sauveteur:Nick() or nil)

        return
    end

    local cible = ply:GetNW2Entity("LBDH_Rea_Cible", NULL)

    if IsValid(cible) then
        local progression = math.Clamp((CurTime() - cible:GetNW2Float("LBDH_Rea_Debut", 0)) / cfg.DureeReanimation, 0, 1)
        HUD.DessinerSauveteur(cible:Nick(), progression)

        return
    end

    local visee = LBDH_REA.CibleVisee(ply)
    if not visee then return end

    local autre = visee:GetNW2Entity("LBDH_Rea_Sauveteur", NULL)

    if IsValid(autre) then
        -- traduit ici : assemblé avec un nom, le texte ne serait plus reconnu par la version anglaise
        HUD.DessinerSauveteur(visee:Nick(), nil, T(cfg.TexteEnCours) .. " · " .. autre:Nick())
    elseif not LBDH_REA.PeutReanimer(ply) then
        HUD.DessinerSauveteur(visee:Nick(), nil, cfg.MsgPasMedecin)
    else
        HUD.DessinerSauveteur(visee:Nick(), nil)
    end
end)

-- Sensibilité réduite à terre
hook.Add("AdjustMouseSensitivity", "LBDH_Rea_Sensibilite", function()
    if cfg.SensibiliteAuSol == 1 then return end
    if not LocalPlayer():GetNW2Bool("LBDH_Rea_AuSol", false) then return end

    return cfg.SensibiliteAuSol
end)


-- oink.industries
-- lua source: addons/lbdh_capture/lua/lbdh_capture/cl_carte.lua
--[[ LBDH Capture - client : carte M « Carte du front », la vue (fond, territoires, points, étiquettes).

     Carte plein écran ouverte par la touche M (ou !carte), seule carte du
     serveur depuis le retrait de mg_ctf (24/10). La fenêtre qui porte cette vue
     (cadre, liste des secteurs, légende, boutons, ouverture par la touche) est
     dans cl_carte_fenetre.lua.

     10/11 : les textes de la vue passent sur LimuleLib v3 (UI.Font 13 et 14, casse
     normale, liseré sombre sur la photo), la fiche d'un point survolé et l'échelle
     sont en UI.RoundRect. Le fond, les territoires, les lignes et les marqueurs
     (pastilles, flèches, épées, cadenas) restent les maillages de cl_aa.lua.

       - fond : vue aérienne de la map prise une fois par session (RenderView
         orthogonal dans une texture, recette du calculateur d'artillerie),
         trois fonds au choix : photo, reco (noir et blanc), état-major ;
       - territoires : chaque secteur teinté du camp qui le tient en entier,
         voilé d'or tant qu'il est disputé, laissé nu s'il est neutre ; ligne de front en pointillé entre
         deux camps ; secteur à prendre cerclé d'or ;
       - quadrillage identique à celui de lbdh_map (les cases annoncées à la
         radio restent les mêmes), repères de lbdh_reco, joueurs de mon camp ;
       - colonne des secteurs dans l'ordre de mon camp, légende, réglages.

     Limites de secteurs : données dessinées (cl_cartes.lua) ou, à défaut,
     cellules de Voronoï autour des points, regroupées par secteur.
     Nord en haut (+X), comme la grille de lbdh_map et la boussole LBDH. ]]

LBDH_Capture = LBDH_Capture or {}
local C = LBDH_Capture

local Carte = C.Carte or {}
C.Carte = Carte

local cvActive = CreateClientConVar("lbdh_capture_carte", "1", true, false, "Carte M du front (ancien réglage, gardé pour le journal)")
local cvFond = CreateClientConVar("lbdh_capture_carte_fond", "", true, false, "Fond de la carte M : photo, reco ou etatmajor")
local cvGrilleRepli = CreateClientConVar("lbdh_capture_carte_grille", "1", true, false, "Quadrillage de la carte M (sans lbdh_map)")

local function CfgCarte() return C.Config.Carte or {} end

-- Limule.UI : posée par la fenêtre à l'ouverture (Carte.PoserUI) et relue à chaque dessin de la vue.
local UI
function Carte.PoserUI(ui) UI = ui end
-- Tailles des marqueurs à l'échelle de la lib, sans arrondi (traits de 1,2 ou 2,6 px).
local function S(v) return v * (UI and UI.Scale or ScrH() / 1080) end

local BLANC = Color(255, 255, 255)
local OR = Color(214, 162, 60)
local OR_PALE = Color(233, 198, 127)
local GRIS = Color(160, 165, 173)
local ROUGE_CLAIR = Color(255, 158, 156)

--[[----------------------------------------------------------------------------
    Géométrie
------------------------------------------------------------------------------]]

-- Aire signée (x, y à plat). Côté monde, une aire négative donne un tracé
-- horaire à l'écran (nord en haut, +Y à gauche) : ce que veut surface.DrawPoly.
local function Aire(p)
    local a, n = 0, #p / 2
    for i = 0, n - 1 do
        local j = (i + 1) % n
        a = a + p[i * 2 + 1] * p[j * 2 + 2] - p[j * 2 + 1] * p[i * 2 + 2]
    end
    return a / 2
end

local function Horaire(p)
    if Aire(p) <= 0 then return p end
    local r = {}
    for i = #p / 2, 1, -1 do r[#r + 1] = p[i * 2 - 1] r[#r + 1] = p[i * 2] end
    return r
end

-- Découpe d'un polygone convexe (x, y à plat) par le demi-plan a*x + b*y <= c.
-- `lab` (facultatif) : étiquette de chaque arête (arête i = sommet i -> i+1) ;
-- les arêtes créées par la découpe prennent `nouveau`.
local function Decouper(p, lab, a, b, c, nouveau)
    local out, outLab = {}, {}
    local n = #p / 2
    if n == 0 then return out, outLab end
    for i = 0, n - 1 do
        local j = (i + 1) % n
        local px, py, qx, qy = p[i * 2 + 1], p[i * 2 + 2], p[j * 2 + 1], p[j * 2 + 2]
        local dp, dq = a * px + b * py - c, a * qx + b * qy - c
        local l = lab and lab[i + 1]
        if dp <= 0 and dq <= 0 then
            out[#out + 1] = qx out[#out + 1] = qy outLab[#outLab + 1] = lab and lab[j + 1]
        elseif dp <= 0 and dq > 0 then
            local t = dp / (dp - dq)
            out[#out + 1] = px + (qx - px) * t out[#out + 1] = py + (qy - py) * t outLab[#outLab + 1] = nouveau
        elseif dp > 0 and dq <= 0 then
            local t = dp / (dp - dq)
            out[#out + 1] = px + (qx - px) * t out[#out + 1] = py + (qy - py) * t outLab[#outLab + 1] = l
            out[#out + 1] = qx out[#out + 1] = qy outLab[#outLab + 1] = lab and lab[j + 1]
        end
    end
    return out, outLab
end

-- Hachures à 45° précalculées dans le monde : bandes découpées dans chaque
-- triangle. Deux familles alternées (a, b) pour les secteurs disputés.
local PAS_HACHURE = 420
local function Hachures(tris, pas)
    pas = pas or PAS_HACHURE
    local bandes = { a = {}, b = {} }
    local k = 1 / math.sqrt(2)
    for _, t in ipairs(tris) do
        local umin, umax = math.huge, -math.huge
        for i = 0, 2 do
            local u = (t[i * 2 + 1] + t[i * 2 + 2]) * k
            umin, umax = math.min(umin, u), math.max(umax, u)
        end
        local i0 = math.floor(umin / (pas / 2))
        local i1 = math.ceil(umax / (pas / 2))
        for i = i0, i1 do
            local u0, u1 = i * pas / 2, (i + 1) * pas / 2
            local p = Decouper(t, nil, k, k, u1)
            p = Decouper(p, nil, -k, -k, -u0)
            if #p >= 6 then
                local fam = (i % 2 == 0) and bandes.a or bandes.b
                fam[#fam + 1] = Horaire(p)
            end
        end
    end
    return bandes
end

-- Hachures d'un territoire au pas qui donne ~15 px à l'écran (calculées une fois par pas).
local PAS = { 840, 420, 210, 105, 52 }
local function HachuresA(t, s)
    local pas = PAS[#PAS]
    for _, p in ipairs(PAS) do if p * s <= 22 then pas = p break end end
    t.hach = t.hach or {}
    t.hach[pas] = t.hach[pas] or Hachures(t.tris, pas)
    return t.hach[pas]
end
Carte.HachuresA = HachuresA

local function Centre(pts)
    local x, y = 0, 0
    for _, p in ipairs(pts) do x = x + p[1] y = y + p[2] end
    return x / math.max(1, #pts), y / math.max(1, #pts)
end

local function BornesMonde()
    local mins, maxs = game.GetWorld():GetModelBounds()
    return mins, maxs
end

--[[----------------------------------------------------------------------------
    Données de la map : territoires, bordures, étiquettes
------------------------------------------------------------------------------]]

local donnees

local function DonneesDessinees()
    local nom = string.lower(game.GetMap())
    local cartes = C.Cartes or {}
    if cartes[nom] then return cartes[nom] end
    for k, v in pairs(cartes) do
        if string.sub(nom, 1, #k) == k then return v end
    end
end

local function Carre(x0, y0, x1, y1)
    local cx, cy = (x0 + x1) / 2, (y0 + y1) / 2
    local c = math.max(x1 - x0, y1 - y0) / 2
    return { x0 = cx - c, y0 = cy - c, x1 = cx + c, y1 = cy + c, cx = cx, cy = cy, cote = c * 2 }
end

local function ZonesTriees()
    local list = {}
    for _, z in pairs(C.Zones) do if z.pos then list[#list + 1] = z end end
    table.sort(list, function(a, b) return a.id < b.id end)
    return list
end

local function CleTerritoire(z)
    return z.secteur or ("z" .. z.id)
end

local function Preparer()
    local cfg = C.GetMapConfig() or {}
    local zones = ZonesTriees()
    local d = { territoires = {}, bordures = {}, etiquettes = {}, bases = {}, map = game.GetMap(), nbZones = table.Count(C.Zones) }
    local src = DonneesDessinees()

    if src then
        d.source = "dessin"
        for cle, t in pairs(src.zones or {}) do
            local tris = {}
            for _, tri in ipairs(t.tris or {}) do tris[#tris + 1] = Horaire({ tri[1], tri[2], tri[3], tri[4], tri[5], tri[6] }) end
            d.territoires[cle] = { tris = tris, contour = t.contour }
        end
        for _, b in ipairs(src.bordures or {}) do d.bordures[#d.bordures + 1] = { a = b.a, b = b.b, pts = b.pts } end
        for cle, e in pairs(src.etiquettes or {}) do d.etiquettes[cle] = { e[1], e[2] } end
        for _, b in ipairs(src.bases or {}) do
            local tris = {}
            for _, tri in ipairs(b.tris or {}) do tris[#tris + 1] = Horaire({ tri[1], tri[2], tri[3], tri[4], tri[5], tri[6] }) end
            local e = src.etiquettesBases and src.etiquettesBases[b.faction]
            local cx, cy = 0, 0
            local n = #b.contour / 2
            for i = 1, n do cx = cx + b.contour[i * 2 - 1] cy = cy + b.contour[i * 2] end
            d.bases[#d.bases + 1] = { faction = b.faction, tris = tris, contour = b.contour,
                x = cx / n, y = cy / n, ex = e and e[1], ey = e and e[2] }
        end
        local m = src.monde
        d.region = Carre(m[1], m[2], m[3], m[4])
    else
        -- Voronoï : chaque point prend la moitié du terrain qui lui est la plus proche.
        d.source = "voronoi"
        local mins, maxs = BornesMonde()
        local x0, y0, x1, y1 = math.huge, math.huge, -math.huge, -math.huge
        local function Etendre(x, y)
            x0, y0, x1, y1 = math.min(x0, x), math.min(y0, y), math.max(x1, x), math.max(y1, y)
        end
        for _, z in ipairs(zones) do Etendre(z.pos.x, z.pos.y) end
        for _, p in pairs(cfg.bases or {}) do Etendre(p.x, p.y) end
        if x0 == math.huge then x0, y0, x1, y1 = mins.x, mins.y, maxs.x, maxs.y end
        local marge = math.max(2000, math.max(x1 - x0, y1 - y0) * 0.18)
        x0, y0 = math.max(mins.x, x0 - marge), math.max(mins.y, y0 - marge)
        x1, y1 = math.min(maxs.x, x1 + marge), math.min(maxs.y, y1 + marge)
        d.region = Carre(x0, y0, x1, y1)
        local R = d.region

        for i, zi in ipairs(zones) do
            local p = Horaire({ R.x0, R.y0, R.x0, R.y1, R.x1, R.y1, R.x1, R.y0 })
            local lab = { 0, 0, 0, 0 }
            for j, zj in ipairs(zones) do
                if i ~= j then
                    local ax, ay = zj.pos.x - zi.pos.x, zj.pos.y - zi.pos.y
                    local mx, my = (zi.pos.x + zj.pos.x) / 2, (zi.pos.y + zj.pos.y) / 2
                    p, lab = Decouper(p, lab, ax, ay, ax * mx + ay * my, j)
                end
            end
            if #p >= 6 then
                local cle = CleTerritoire(zi)
                local t = d.territoires[cle] or { tris = {} }
                d.territoires[cle] = t
                for k = 2, #p / 2 - 1 do
                    t.tris[#t.tris + 1] = { p[1], p[2], p[k * 2 - 1], p[k * 2], p[k * 2 + 1], p[k * 2 + 2] }
                end
                -- Arêtes partagées avec un point d'un autre secteur : bordure.
                local n = #p / 2
                for k = 0, n - 1 do
                    local j = lab[k + 1]
                    if j and j > i then
                        local zj = zones[j]
                        local cj = CleTerritoire(zj)
                        if cj ~= cle then
                            local q = (k + 1) % n
                            -- Cellule en sens horaire : son intérieur est à droite de l'arête,
                            -- on l'inverse pour garder « a à gauche ».
                            d.bordures[#d.bordures + 1] = { a = cle, b = cj, pts = { p[q * 2 + 1], p[q * 2 + 2], p[k * 2 + 1], p[k * 2 + 2] } }
                        end
                    end
                end
            end
        end

        local parSecteur = {}
        for _, z in ipairs(zones) do
            local cle = CleTerritoire(z)
            parSecteur[cle] = parSecteur[cle] or {}
            table.insert(parSecteur[cle], { z.pos.x, z.pos.y })
        end
        for cle, pts in pairs(parSecteur) do
            if isnumber(cle) then
                local x, y = Centre(pts)
                d.etiquettes[cle] = { x, y }
            end
        end
        for f, p in pairs(cfg.bases or {}) do
            d.bases[#d.bases + 1] = { faction = f, x = p.x, y = p.y, ex = p.x, ey = p.y }
        end
    end

    -- Cadre d'ouverture : tout ce qui compte (points, bases, étiquettes).
    local x0, y0, x1, y1 = math.huge, math.huge, -math.huge, -math.huge
    local function Etendre(x, y) x0, y0, x1, y1 = math.min(x0, x), math.min(y0, y), math.max(x1, x), math.max(y1, y) end
    for _, z in ipairs(zones) do Etendre(z.pos.x, z.pos.y) end
    for _, b in ipairs(d.bases) do Etendre(b.ex or b.x, b.ey or b.y) end
    for _, e in pairs(d.etiquettes) do Etendre(e[1], e[2]) end
    if x0 == math.huge then x0, y0, x1, y1 = d.region.x0, d.region.y0, d.region.x1, d.region.y1 end
    local mx, my = (x1 - x0) * 0.07 + 600, (y1 - y0) * 0.07 + 600
    d.cadre = { x0 = math.max(d.region.x0, x0 - mx), y0 = math.max(d.region.y0, y0 - my),
                x1 = math.min(d.region.x1, x1 + mx), y1 = math.min(d.region.y1, y1 + my) }

    donnees = d
    return d
end

function Carte.Donnees()
    if not donnees or donnees.map ~= game.GetMap() or donnees.nbZones ~= table.Count(C.Zones) then Preparer() end
    return donnees
end

function Carte.Oublier() donnees = nil end

--[[----------------------------------------------------------------------------
    Vue aérienne
------------------------------------------------------------------------------]]

-- Finesse de la prise de vue. 2048 demandait 16 Mo de cible PLUS autant de
-- profondeur, et faisait dessiner la map entière en une seule image : sur une
-- petite carte graphique, Windows coupe le pilote au bout de deux secondes et
-- le jeu tombe (plaintes du 03/10). 1024 divise les deux par quatre et ne se
-- voit pas : le panneau de la carte n'est jamais plus grand que l'écran, et
-- Source ne dessine de toute façon rien au-delà de la taille de l'écran.
local cvQualite = CreateClientConVar("lbdh_capture_carte_qualite", "1024", true, false,
    "Finesse de la vue aérienne de la carte M : 512, 1024 ou 2048")
-- Porte de sortie pour une machine qui peine : la carte garde ses territoires,
-- ses points, son quadrillage et ses étiquettes, elle perd seulement la photo --
-- et plus rien n'est alloué ni rendu.
local cvPhoto = CreateClientConVar("lbdh_capture_carte_photo", "1", true, false,
    "Vue aérienne sur la carte M (0 : carte sans photo, pour une machine qui peine)")

local TAILLES = { [512] = true, [1024] = true, [2048] = true }
local rt, rtTaille, prise, prevue, echec
local materiaux = {}
local MAT_REV = 2

-- Plafond demandé (convar), borné aux trois crans.
local function Plafond()
    local n = cvQualite:GetInt()
    return TAILLES[n] and n or 1024
end

-- Taille réelle de la cible : jamais plus grande que l'écran (05/10).
--
-- 1024 restait trop grand pour les joueurs en 1366 × 768 ou 1280 × 720 : la
-- prise de vue demande au moteur de dessiner une vue de 1024 px de haut alors
-- que ses tampons intermédiaires (reflets et réfraction de l'eau, copie
-- d'écran) ont la taille de l'écran. Sur certains pilotes le moteur ne dessine
-- simplement rien au-delà ; sur d'autres, l'écriture hors du tampon fait tomber
-- le jeu à l'instant — ce que des joueurs décrivaient encore le 04/10 avec la
-- cible à 1024, alors que ceux en 1080p ne plantaient plus. Une cible qui tient
-- dans l'écran ne perd rien : la carte n'est jamais affichée plus grande que
-- l'écran de toute façon.
local function TailleRT()
    local n = math.min(Plafond(), ScrW(), ScrH())
    -- Jamais en dessous de 256 : écran farfelu ou stub.
    return math.max(256, math.floor(n))
end

local function CibleRT()
    local n = TailleRT()

    if not rt or rtTaille ~= n then
        rt = GetRenderTargetEx("lbdh_capture_carte_" .. n, n, n,
            RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_SEPARATE, 0x4 + 0x8, 0, IMAGE_FORMAT_RGBA8888)
        rtTaille = n
        -- les matériaux pointaient sur l'ancienne cible, et la prise précédente
        -- n'a plus la bonne finesse
        materiaux = {}
        prise = nil
    end

    return rt
end

-- Fonds : réglages de couleur (g_colourmodify) + teinte multipliée au dessin +
-- voile sombre pour la lisibilité + opacité des territoires.
local FONDS = {
    photo     = { nom = "Photo",      cm = { brightness = 0.07, contrast = 1.2, colour = 0.9 },  teinte = Color(255, 255, 255), voile = 25, terr = 24 },
    reco      = { nom = "Reco",       cm = { brightness = 0.05, contrast = 1.35, colour = 0 },   teinte = Color(238, 236, 228), voile = 20, terr = 30 },
    etatmajor = { nom = "État-major", cm = { brightness = 0.03, contrast = 1.1, colour = 0 },    teinte = Color(186, 192, 156), voile = 10, terr = 32 },
}
local ORDRE_FONDS = { "photo", "reco", "etatmajor" }
Carte.Fonds, Carte.OrdreFonds = FONDS, ORDRE_FONDS

local function FondCourant()
    local f = cvFond:GetString()
    if FONDS[f] then return f end
    f = CfgCarte().Fond
    return FONDS[f] and f or "photo"
end
Carte.FondCourant = FondCourant

local function Materiau(fond)
    if materiaux[fond] then return materiaux[fond] end
    local data = {
        ["$fbtexture"] = CibleRT():GetName(), ["$ignorez"] = 1,
        ["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0,
        ["$pp_colour_brightness"] = 0, ["$pp_colour_contrast"] = 1, ["$pp_colour_colour"] = 1,
        ["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0,
    }
    for k, v in pairs(FONDS[fond].cm) do data["$pp_colour_" .. k] = v end
    materiaux[fond] = CreateMaterial(("LBDHCapture_Carte_%s_%d"):format(fond, MAT_REV), "g_colourmodify", data)
    return materiaux[fond]
end

-- Garde-fou (03/10). Des joueurs ont décrit un gel suivi d'une fermeture dès
-- l'appui sur M : au-delà de deux secondes bloquées sur une seule image, Windows
-- considère la carte graphique perdue, réinitialise le pilote et le jeu tombe.
-- Si la prise a frôlé cette limite, on baisse d'un cran ; si on est déjà au plus
-- bas, on coupe la photo. Les deux réglages sont archivés et restent à la main
-- du joueur : on lui dit quoi taper pour revenir en arrière.
local SEUIL_MS = 2000

-- Avertissement au joueur : notification de la lib (sinon le chat), et la console pour qu'il y retrouve la commande.
local function Dire(texte, genre)
    C.Notifier(texte, genre or "WARN", 12)
    MsgN("[LBDH Capture] " .. texte)
end
Carte.Dire = Dire

-- Ce que le serveur doit savoir d'une machine qui peine : taille d'écran,
-- niveau DirectX, file de rendu, cible demandée et réelle, état des crans.
local function Machine()
    local qm = GetConVar("mat_queue_mode")
    local dx = isfunction(render.GetDXLevel) and render.GetDXLevel() or nil
    return string.format("ecran %dx%d dx %s file %s cible %d/%d photo %s carte %s",
        ScrW(), ScrH(), tostring(dx or "?"), qm and qm:GetString() or "?",
        TailleRT(), Plafond(), cvPhoto:GetBool() and "1" or "0", cvActive:GetBool() and "1" or "0")
end

-- Remonte un événement au serveur (journal data/lbdh_capture/carte_journal.txt) :
-- un crash moteur ne laisse rien côté client, c'est le seul moyen de voir qui
-- tombe, sur quelle machine, et à quel cran. Quelques messages par session.
local signales = 0
local function Signaler(evt)
    if signales >= 6 or not net or not net.Start then return end
    signales = signales + 1
    local ok = pcall(function()
        net.Start("lbdh_capture_carte_journal")
        net.WriteString(string.sub(evt .. " | " .. Machine(), 1, 250))
        net.SendToServer()
    end)
    if not ok then signales = 6 end
end
Carte.Signaler = Signaler

local function Proteger(ms)
    if not ms or ms < SEUIL_MS then return end

    local n = TailleRT()

    if n > 512 then
        -- Cran juste en dessous de la taille réelle (qui peut être celle de l'écran).
        local bas = n > 1024 and 1024 or 512
        RunConsoleCommand("lbdh_capture_carte_qualite", tostring(bas))
        Signaler(("proteger %d ms : finesse %d -> %d"):format(math.floor(ms), n, bas))
        Dire(("Le relevé aérien a tenu %d ms : finesse ramenée à %d pour éviter un plantage ")
            :format(math.floor(ms), bas) .. "(lbdh_capture_carte_qualite " .. Plafond() .. " pour revenir).")
        return
    end

    RunConsoleCommand("lbdh_capture_carte_photo", "0")
    Signaler(("proteger %d ms au plus bas : photo coupee"):format(math.floor(ms)))
    Dire(("Le relevé aérien a tenu %d ms même au plus bas : photo de fond coupée. ")
        :format(math.floor(ms)) .. "La carte garde tout le reste (lbdh_capture_carte_photo 1 pour la remettre).")
end
Carte.Proteger = Proteger

local enPrise = false
hook.Add("PreDrawSkyBox", "lbdh_capture_carte", function() if enPrise then return true end end)
hook.Add("SetupWorldFog", "lbdh_capture_carte", function()
    if enPrise then render.FogMode(MATERIAL_FOG_NONE) return true end
end)

local function Prendre(R, cle)
    local mins, maxs = BornesMonde()
    -- Caméra au ras du plafond de ciel au-dessus d'un point, sinon au-dessus du monde.
    local z = maxs.z + 64
    local _, z0 = next(C.Zones)
    local depart = z0 and z0.pos or Vector(R.cx, R.cy, 0)
    local tr = util.TraceLine({ start = depart + Vector(0, 0, 64), endpos = Vector(depart.x, depart.y, maxs.z + 64), mask = MASK_SOLID_BRUSHONLY })
    if tr.HitSky then z = tr.HitPos.z + 2 end

    -- Décor seul : rien de ce qui n'est pas la map (joueurs, véhicules, props).
    local caches = {}
    for _, e in ipairs(ents.GetAll()) do
        if IsValid(e) and not e:IsWorld() and not e:CreatedByMap() and not e:GetNoDraw() then
            e:SetNoDraw(true)
            caches[#caches + 1] = e
        end
    end

    local t0 = SysTime()
    local half = R.cote / 2
    local cible = CibleRT()
    local cote = rtTaille
    render.PushRenderTarget(cible)
    render.Clear(18, 20, 24, 255, true, true)
    enPrise = true
    -- Tangage 90 : vers le bas ; lacet 0 : haut de l'image = +X (nord), droite = -Y.
    local ok, err = pcall(render.RenderView, {
        origin = Vector(R.cx, R.cy, z), angles = Angle(90, 0, 0),
        x = 0, y = 0, w = cote, h = cote, aspect = 1,
        ortho = { left = -half, right = half, top = -half, bottom = half },
        znear = 1, zfar = z - mins.z + 256,
        drawhud = false, drawviewmodel = false, drawmonitors = false, dopostprocess = false, bloomtone = false,
    })
    enPrise = false
    render.PopRenderTarget()
    for _, e in ipairs(caches) do if IsValid(e) then e:SetNoDraw(false) end end

    if ok then
        prise = { cle = cle, ms = (SysTime() - t0) * 1000 }
        echec = nil
        if not Carte.priseSignalee then
            Carte.priseSignalee = true
            Signaler(("prise ok %d ms"):format(math.floor(prise.ms)))
        end
        Proteger(prise.ms)
    else
        echec = tostring(err)
        Signaler("prise erreur : " .. string.sub(echec, 1, 80))
    end
end

local function CleRegion(R)
    return string.format("%s:%d:%d:%d", game.GetMap(), R.x0, R.y0, R.cote)
end

-- Vrai si l'image de la région est prête ; sinon la prise part à l'image suivante.
function Carte.VueAerienne(R)
    if not cvPhoto:GetBool() then return false end

    local cle = CleRegion(R)
    if prise and prise.cle == cle then return true end
    if prevue ~= cle and not echec then
        prevue = cle
        hook.Add("PostRender", "lbdh_capture_carte", function()
            hook.Remove("PostRender", "lbdh_capture_carte")
            prevue = nil
            Prendre(R, cle)
        end)
    end
    return false
end

function Carte.EtatVue()
    if not cvPhoto:GetBool() then return "coupée (lbdh_capture_carte_photo 0)" end
    if echec then return "erreur : " .. echec end
    if prevue then return "prise programmée" end
    if prise then return string.format("prête (%.0f ms)", prise.ms) end
    return "pas encore prise"
end

function Carte.Reprendre() prise, echec = nil, nil end

--[[----------------------------------------------------------------------------
    Quadrillage (le même que lbdh_map)
------------------------------------------------------------------------------]]

local function Colonne(i)
    local out = ""
    i = i + 1
    while i > 0 do
        local rem = (i - 1) % 26
        out = string.char(65 + rem) .. out
        i = math.floor((i - 1) / 26)
    end
    return out
end

local grilleCache
local function Grille()
    if grilleCache and grilleCache.map == game.GetMap() then return grilleCache end
    local mins, maxs = game.GetWorld():GetRenderBounds()
    local cols = (LBDH_Map and LBDH_Map.Config and LBDH_Map.Config.GridColumns) or 26
    grilleCache = { map = game.GetMap(), mins = mins, maxs = maxs, cols = cols,
                    cell = math.max(maxs.y - mins.y, 1) / math.max(cols, 1) }
    grilleCache.rows = math.ceil((maxs.x - mins.x) / grilleCache.cell)
    return grilleCache
end

function Carte.Case(x, y)
    local g = Grille()
    local c = math.floor((g.maxs.y - y) / g.cell)
    local r = math.floor((g.maxs.x - x) / g.cell)
    if c < 0 or r < 0 or c >= g.cols or r >= g.rows then return nil end
    return Colonne(c) .. (r + 1)
end

local function GrilleActive()
    local cv = GetConVar("lbdh_map_grid") or cvGrilleRepli
    return cv:GetBool(), cv
end

--[[----------------------------------------------------------------------------
    Primitives de dessin
------------------------------------------------------------------------------]]

local poly3 = { { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 } }
local polyN = {}

-- Polygone monde (liste à plat) -> liste écran neuve.
local function EcranPoly(v, p)
    local out = {}
    for i = 1, #p / 2 do
        local x, y = v:Ecran(p[i * 2 - 1], p[i * 2])
        out[i * 2 - 1], out[i * 2] = x, y
    end
    return out
end

local function Tri(v, t)
    poly3[1].x, poly3[1].y = v:Ecran(t[1], t[2])
    poly3[2].x, poly3[2].y = v:Ecran(t[3], t[4])
    poly3[3].x, poly3[3].y = v:Ecran(t[5], t[6])
    surface.DrawPoly(poly3)
end

-- Traits et pointillés anticrénelés (cl_aa.lua).
local function Trait(x0, y0, x1, y1, w, col, a)
    C.AA.Trait(x0, y0, x1, y1, w, col, a)
end

local function Polyligne(pts, w, col, a, tiret, blanc)
    C.AA.Polyligne(pts, w, col, a, tiret, blanc)
end

local ptsEcran = {}
local function EcranListe(v, pts, ferme)
    local n = #pts / 2
    local k = 0
    for i = 1, n do
        local x, y = v:Ecran(pts[i * 2 - 1], pts[i * 2])
        ptsEcran[k + 1], ptsEcran[k + 2] = x, y
        k = k + 2
    end
    if ferme and n > 0 then
        ptsEcran[k + 1], ptsEcran[k + 2] = ptsEcran[1], ptsEcran[2]
        k = k + 2
    end
    for i = k + 1, #ptsEcran do ptsEcran[i] = nil end
    return ptsEcran
end

-- Secteur de disque (progression), anneau : anticrénelés.
local function Arc(cx, cy, r, frac, col, a)
    if frac <= 0 then return end
    C.AA.Arc(cx, cy, 0, r, -90, -90 + 360 * math.min(frac, 1), col, a)
end

local function Anneau(cx, cy, r, w, col, a)
    C.AA.Anneau(cx, cy, r - w / 2, r + w / 2, col, a)
end

local function Epees(x, y, s, a)
    local c = Color(255, 255, 255)
    Trait(x - s, y + s, x + s, y - s, math.max(2, s * 0.28), c, a)
    Trait(x + s, y + s, x - s, y - s, math.max(2, s * 0.28), c, a)
    Trait(x - s * 1.05, y + s * 0.45, x - s * 0.45, y + s * 1.05, math.max(2, s * 0.22), c, a)
    Trait(x + s * 1.05, y + s * 0.45, x + s * 0.45, y + s * 1.05, math.max(2, s * 0.22), c, a)
end

local function Fleche(x, y, yaw, taille, col, contour)
    -- Direction monde (cos, sin) -> écran (-sin, -cos).
    local r = math.rad(yaw)
    local fx, fy = -math.sin(r), -math.cos(r)
    local rx, ry = -fy, fx
    local function Pts(k)
        local t = taille * k
        return {
            x + fx * t, y + fy * t,
            x - fx * t * 0.7 + rx * t * 0.62, y - fy * t * 0.7 + ry * t * 0.62,
            x - fx * t * 0.35, y - fy * t * 0.35,
            x - fx * t * 0.7 - rx * t * 0.62, y - fy * t * 0.7 - ry * t * 0.62,
        }
    end
    if contour then C.AA.PolyCentre(x, y, Pts(1.4), contour, contour.a) end
    C.AA.PolyCentre(x, y, Pts(1), col, col.a)
end

-- Disques en maillage anticrénelé (30/09) : la texture de cercle posée entre
-- deux pixels donnait des anneaux plus épais d'un côté. Coordonnées d'écran :
-- chaque Paint pose AA.Decalage avant (comme pour les autres formes).
local NOIR = Color(0, 0, 0)

local function Rond(x, y, d, col, a)
    C.AA.Disque(x, y, d / 2, col, a or col.a or 255)
end

-- Pastille : ombre douce, anneau blanc régulier, disque du camp, lettre (police de la lib, centrée à l'œil).
local function Pastille(x, y, d, col, a, lettre)
    x, y = math.Round(x), math.Round(y)
    d = math.Round(d / 2) * 2
    local anneau = math.max(2, math.Round(d * 0.09))
    -- la lettre ne se pose qu'au pixel : le rond se cale sur son centre réel (cl_ui.lua, C.PoseLettre)
    local police, tx, ty = UI.Font(13, 700)
    if lettre then
        local px, py
        tx, ty, px, py = C.PoseLettre(police, lettre, x, y)
        if tx then x, y = px, py end
    end
    C.AA.Lot(function()
        Rond(x, y, d + 3, NOIR, (a or 255) * 0.35)   -- ombre centrée : un décalage d'un pixel épaississait le bas
        Rond(x, y, d, BLANC, a)
        Rond(x, y, d - anneau * 2, col, a)
    end)
    if lettre then C.LettreCentree(UI, lettre, police, x, y, UI.Alpha(BLANC, a or 255), tx, ty) end
end
Carte.Pastille = Pastille

-- Texte posé sur la photo : police de la lib, liseré sombre, centré à l'œil sur cy (au milieu par défaut).
-- Renvoie sa largeur.
local function Texte(txt, police, x, cy, col, ax, a)
    return C.Texte(UI, txt, police, x, cy, col, ax or TEXT_ALIGN_CENTER, a, true)
end

local function Largeur(txt, police)
    return UI.TextW(txt, police)
end

--[[----------------------------------------------------------------------------
    État des territoires
------------------------------------------------------------------------------]]

-- Camp d'un territoire : celui qui tient tout le secteur (ou la base), sinon
-- nil ; `dispute` = au moins un point tenu, mais pas tous par le même camp.
local function Proprio(cle, owners)
    if cle == "base_al" then return "Alliés", false end
    if cle == "base_ax" then return "Axe", false end
    if isnumber(cle) then
        local p, mixte = C.ProprietaireSecteur(cle, owners)
        return p, mixte
    end
    local id = tonumber(string.sub(tostring(cle), 2))
    local z = id and C.Zones[id]
    return z and z.owner or nil, false
end

local function SecteurConteste(i)
    for _, z in pairs(C.Zones) do
        if z.secteur == i and (z.contested or z.state == 1) then return true end
    end
    return false
end

-- Statut d'un secteur pour mon camp : texte, couleur sur la carte, cadenas, et le ton pour la liste de la
-- fenêtre ("alerte", "objectif", "camp", "gris", "dispute" : elle y met la couleur du thème).
local function StatutSecteur(i, moi, owners, objectif, objectifEnnemi)
    local p, mixte = C.ProprietaireSecteur(i, owners)
    if SecteurConteste(i) then return "Combat en cours", ROUGE_CLAIR, false, "alerte" end
    if moi and objectif == i then return "À prendre", OR, false, "objectif" end
    if moi and objectifEnnemi == i and (p == moi or mixte) then return "À défendre", C.CouleurFaction(moi, true), false, "camp" end
    if p and moi and p == moi then return "Tenu", C.CouleurFaction(moi, true), false, "camp" end
    if p and moi and not C.SecteurAttaquable(i, moi, owners) then return "Verrouillé", GRIS, true, "gris" end
    if p then return "Tenu · " .. C.NomCamp(p), C.CouleurFaction(p, true), false, "camp" end
    if mixte then return "Disputé", OR_PALE, false, "dispute" end
    return "Neutre", GRIS, false, "gris"
end
Carte.StatutSecteur = StatutSecteur

--[[----------------------------------------------------------------------------
    Dessin de la carte (panneau de vue)
------------------------------------------------------------------------------]]

local function Survol(v, mx, my, r)
    return mx and math.abs(mx - v.sourisX) <= r and math.abs(my - v.sourisY) <= r
end

local function PeindreTerritoires(v, d, owners, fond, moi, objectif)
    draw.NoTexture()
    local a = FONDS[fond].terr
    for cle, t in pairs(d.territoires) do
        local p, dispute = Proprio(cle, owners)
        if p then
            local col = C.CouleurFaction(p)
            surface.SetDrawColor(col.r, col.g, col.b, a)
            for _, tri in ipairs(t.tris) do Tri(v, tri) end
        elseif dispute then
            -- Disputé : voile doré léger (plus de hachures, 30/09 : « rayures bizarres »).
            surface.SetDrawColor(OR_PALE.r, OR_PALE.g, OR_PALE.b, a * 0.8)
            for _, tri in ipairs(t.tris) do Tri(v, tri) end
        end
        -- Neutre : rien, le terrain se lit sous les liserés des secteurs.
    end
    -- Bases : aplat léger à la couleur du camp, contour.
    for _, b in ipairs(d.bases) do
        if b.tris then
            local col = C.CouleurFaction(b.faction)
            surface.SetDrawColor(col.r, col.g, col.b, a)
            for _, tri in ipairs(b.tris) do Tri(v, tri) end
            Polyligne(EcranListe(v, b.contour, true), S(2), col, 220)
        end
    end
end

local function PeindreGrille(v, w, h)
    local g = Grille()
    local cellPx = g.cell * v.s
    if cellPx < 6 then return end
    local x0w, y0w = v:Monde(0, 0)
    local x1w, y1w = v:Monde(w, h)
    local cFrom = math.Clamp(math.floor((g.maxs.y - y0w) / g.cell), 0, g.cols - 1)
    local cTo = math.Clamp(math.ceil((g.maxs.y - y1w) / g.cell), 0, g.cols - 1)
    local rFrom = math.Clamp(math.floor((g.maxs.x - x0w) / g.cell), 0, g.rows - 1)
    local rTo = math.Clamp(math.ceil((g.maxs.x - x1w) / g.cell), 0, g.rows - 1)
    surface.SetDrawColor(255, 255, 255, 34)
    for c = cFrom, cTo + 1 do
        local sx = v:Ecran(0, g.maxs.y - c * g.cell)
        surface.DrawRect(math.floor(sx), 0, 1, h)
    end
    for r = rFrom, rTo + 1 do
        local _, sy = v:Ecran(g.maxs.x - r * g.cell, 0)
        surface.DrawRect(0, math.floor(sy), w, 1)
    end
    v.grille = { cFrom = cFrom, cTo = cTo, rFrom = rFrom, rTo = rTo, g = g }
end

-- Lettres en haut, chiffres à gauche, sur une bande sombre.
local function PeindreReperesGrille(v, w, h)
    local q = v.grille
    if not q then return end
    local g = q.g
    local Cl = UI.Colors
    local bande, cote = UI.S(20), UI.S(26)
    surface.SetDrawColor(UI.Alpha(Cl.Bg, 215))
    surface.DrawRect(0, 0, w, bande)
    surface.DrawRect(0, bande, cote, h - bande)
    local police = UI.Font(13, 600)
    for c = q.cFrom, q.cTo do
        local sx = v:Ecran(0, g.maxs.y - (c + 0.5) * g.cell)
        if sx > cote + S(8) and sx < w - S(8) then
            UI.TextMid(Colonne(c), police, math.Round(sx), bande / 2, Cl.Text2, TEXT_ALIGN_CENTER)
        end
    end
    for r = q.rFrom, q.rTo do
        local _, sy = v:Ecran(g.maxs.x - (r + 0.5) * g.cell, 0)
        if sy > bande + S(8) and sy < h - S(8) then
            UI.TextMid(tostring(r + 1), police, math.Round(cote / 2), math.Round(sy), Cl.Text2, TEXT_ALIGN_CENTER)
        end
    end
end

-- Liseré le long d'une bordure, du côté gauche (côté = 1) ou droit (-1) du sens
-- de tracé dans le monde. Le côté gauche monde reste le côté « a ».
local function Lisere(v, pts, cote, decal, w, col, a)
    for i = 1, #pts / 2 - 1 do
        local x0, y0, x1, y1 = pts[i * 2 - 1], pts[i * 2], pts[i * 2 + 1], pts[i * 2 + 2]
        local dx, dy = x1 - x0, y1 - y0
        local L = math.sqrt(dx * dx + dy * dy)
        if L > 1 then
            -- Normale gauche monde (-dy, dx) portée à l'écran.
            local ax, ay = v:Ecran(x0, y0)
            local bx, by = v:Ecran(x1, y1)
            local nx, ny = v:Ecran(x0 - dy / L * 100, y0 + dx / L * 100)
            nx, ny = nx - ax, ny - ay
            local nl = math.sqrt(nx * nx + ny * ny)
            if nl > 0 then
                nx, ny = nx / nl * decal * cote, ny / nl * decal * cote
                Trait(ax + nx, ay + ny, bx + nx, by + ny, w, col, a)
            end
        end
    end
end

local function PeindreBordures(v, d, owners, objectif, survol)
    local decal, epais = S(2.6), S(3)
    for _, b in ipairs(d.bordures) do
        local pa = Proprio(b.a, owners)
        local pb = Proprio(b.b, owners)
        local pts = EcranListe(v, b.pts)
        if pa and pa == pb then
            -- Deux secteurs du même camp : simple trait à sa couleur.
            Polyligne(pts, S(1.4), C.CouleurFaction(pa), 150)
        else
            if pa then Lisere(v, b.pts, 1, decal, epais, C.CouleurFaction(pa), 210) end
            if pb then Lisere(v, b.pts, -1, decal, epais, C.CouleurFaction(pb), 210) end
            pts = EcranListe(v, b.pts)
            if pa or pb then
                Polyligne(pts, S(2.4), BLANC, 250, S(10), S(6))
            else
                Polyligne(pts, S(1.2), BLANC, 90)
            end
        end
    end
    -- Secteur à prendre : contour d'or qui respire ; secteur survolé : blanc.
    local function Contour(cle, col, a, w)
        local t = d.territoires[cle]
        if t and t.contour then
            Polyligne(EcranListe(v, t.contour, true), w, col, a)
        else
            for _, b in ipairs(d.bordures) do
                if b.a == cle or b.b == cle then Polyligne(EcranListe(v, b.pts), w, col, a) end
            end
        end
    end
    if objectif then
        local pulse = 0.6 + 0.4 * math.abs(math.sin(RealTime() * 2.2))
        Contour(objectif, Color(0, 0, 0), 120 * pulse, S(7))
        Contour(objectif, OR, 255 * pulse, S(3))
    end
    if survol and survol ~= objectif then Contour(survol, BLANC, 200, S(2.5)) end
end

-- Première place libre autour de l'ancre (occupes = rectangles déjà pris).
local occupes = {}
local function Libre(x0, y0, x1, y1)
    for _, r in ipairs(occupes) do
        if x0 < r[3] and x1 > r[1] and y0 < r[4] and y1 > r[2] then return false end
    end
    return true
end

local DECALAGES = { { 0, 0 }, { 0, 1 }, { 0, -1 }, { 1, 0 }, { -1, 0 }, { 0, 2 }, { 0, -2 }, { 1, 1 }, { -1, 1 }, { 1, -1 }, { -1, -1 } }
local function Placer(x, y, w, h)
    for _, dd in ipairs(DECALAGES) do
        local cx, cy = x + dd[1] * (w * 0.6 + S(10)), y + dd[2] * (h + S(6))
        local x0, y0, x1, y1 = cx - w / 2, cy - h / 2, cx + w / 2, cy + h / 2
        if Libre(x0, y0, x1, y1) then
            occupes[#occupes + 1] = { x0, y0, x1, y1 }
            return cx, cy
        end
    end
    return x, y
end

--[[ Étiquettes des secteurs et des bases : toujours DANS leur territoire
     (01/10 : « certains noms dépassent »). Mises en page de la plus large à la
     plus compacte (une ligne, nom sur deux lignes, police réduite, sans l'état),
     positions en spirale autour de l'ancre ; on garde la première qui tient
     entièrement dans le territoire (marge comprise) sans couvrir un point ni son
     nom. Le choix est gardé en coordonnées monde : il ne se recalcule que si le
     zoom ou le texte change, pas quand on fait glisser la carte. ]]

local function PointDansPoly(c, x, y)
    local dans, n = false, #c / 2
    local j = n
    for i = 1, n do
        local xi, yi, xj, yj = c[i * 2 - 1], c[i * 2], c[j * 2 - 1], c[j * 2]
        if (yi > y) ~= (yj > y) and x < (xj - xi) * (y - yi) / (yj - yi) + xi then dans = not dans end
        j = i
    end
    return dans
end

local function PointDansTris(tris, x, y)
    for _, tr in ipairs(tris) do
        local d1 = (x - tr[3]) * (tr[2] - tr[4]) - (tr[1] - tr[3]) * (y - tr[4])
        local d2 = (x - tr[5]) * (tr[4] - tr[6]) - (tr[3] - tr[5]) * (y - tr[6])
        local d3 = (x - tr[1]) * (tr[6] - tr[2]) - (tr[5] - tr[1]) * (y - tr[2])
        if not ((d1 < 0 or d2 < 0 or d3 < 0) and (d1 > 0 or d2 > 0 or d3 > 0)) then return true end
    end
    return false
end

local function DansTerritoire(terr, x, y)
    if terr.contour and #terr.contour >= 6 then return PointDansPoly(terr.contour, x, y) end
    return PointDansTris(terr.tris or {}, x, y)
end

-- Le rectangle écran (centre cx, cy ; w x h), marge comprise, tient-il dans le territoire ?
local FRACTIONS = { -0.5, -0.25, 0, 0.25, 0.5 }
local function RectDans(v, terr, cx, cy, w, h, marge)
    local hw, hh = w / 2 + marge, h / 2 + marge
    for _, fy in ipairs(FRACTIONS) do
        for _, fx in ipairs(FRACTIONS) do
            if math.abs(fx) == 0.5 or math.abs(fy) == 0.5 or (fx == 0 and fy == 0) then
                local wx, wy = v:Monde(cx + fx * 2 * hw, cy + fy * 2 * hh)
                if not DansTerritoire(terr, wx, wy) then return false end
            end
        end
    end
    return true
end

-- Coupe un nom en deux lignes au blanc le plus proche du milieu.
local function Couper(nom)
    local best, ecart
    local i = string.find(nom, " ", 1, true)
    while i do
        local e = math.abs(i - #nom / 2)
        if not ecart or e < ecart then best, ecart = i, e end
        i = string.find(nom, " ", i + 1, true)
    end
    if not best then return nil end
    return string.sub(nom, 1, best - 1), string.sub(nom, best + 1)
end

-- Mises en page : listes de lignes { txt, police, avance, état? }.
local function MisesEnPage(titre, l1, l2, etat)
    local GR, PE, ET = UI.Font(14, 700), UI.Font(13, 600), UI.Font(13, 500)
    local aG, aP, aE = S(19), S(17), S(17)
    local m = {}
    local function Ajout(lignes) m[#m + 1] = lignes end
    Ajout({ { titre, GR, aG }, etat and { etat, ET, aE, true } or nil })
    if l1 then Ajout({ { l1, GR, aG }, { l2, GR, aG }, etat and { etat, ET, aE, true } or nil }) end
    Ajout({ { titre, PE, aP }, etat and { etat, ET, aE, true } or nil })
    if l1 then Ajout({ { l1, PE, aP }, { l2, PE, aP }, etat and { etat, ET, aE, true } or nil }) end
    Ajout({ { titre, PE, aP } })
    if l1 then Ajout({ { l1, PE, aP }, { l2, PE, aP } }) end
    return m
end

local function Mesurer(lignes, extra)
    local w, h = 0, 0
    for _, l in ipairs(lignes) do
        w = math.max(w, Largeur(l[1], l[2]) + (l[4] and extra or 0))
        h = h + l[3]
    end
    return w, h
end

-- Boîte monde d'un territoire (contour ou triangles), gardée sur le territoire.
local function BoiteMonde(terr)
    if terr._boite then return terr._boite end
    local x0, y0, x1, y1 = math.huge, math.huge, -math.huge, -math.huge
    local function E(x, y) x0, y0, x1, y1 = math.min(x0, x), math.min(y0, y), math.max(x1, x), math.max(y1, y) end
    local c = terr.contour
    if c then for i = 1, #c / 2 do E(c[i * 2 - 1], c[i * 2]) end end
    for _, tr in ipairs(terr.tris or {}) do E(tr[1], tr[2]) E(tr[3], tr[4]) E(tr[5], tr[6]) end
    terr._boite = { x0, y0, x1, y1 }
    return terr._boite
end

-- Positions candidates (écran) : spirale autour de l'ancre, puis toute la part
-- visible du territoire, de la plus proche de l'ancre à la plus lointaine (l'ancre
-- peut tomber hors du territoire : celle de la base allemande de Cavigny l'est).
-- Le centre est testé à la demande (champ `dedans`), avant le rectangle entier.
local function Candidats(v, terr, ax, ay, pas)
    local c = {}
    local function Ajout(x, y) c[#c + 1] = { x, y } end
    for r = 0, 8 do
        for dy = -r, r do
            for dx = -r, r do
                if math.max(math.abs(dx), math.abs(dy)) == r then Ajout(ax + dx * pas, ay + dy * pas) end
            end
        end
    end
    local b = BoiteMonde(terr)
    local sxA, syA = v:Ecran(b[1], b[2])
    local sxB, syB = v:Ecran(b[3], b[4])
    local X0, X1 = math.max(0, math.min(sxA, sxB)), math.min(v.w2 * 2, math.max(sxA, sxB))
    local Y0, Y1 = math.max(0, math.min(syA, syB)), math.min(v.h2 * 2, math.max(syA, syB))
    local g = {}
    for y = Y0, Y1, pas do
        for x = X0, X1, pas do g[#g + 1] = { x, y, (x - ax) ^ 2 + (y - ay) ^ 2 } end
    end
    table.sort(g, function(p, q) return p[3] < q[3] end)
    for _, p in ipairs(g) do Ajout(p[1], p[2]) end
    return c
end

local cacheEtiquettes = {}
Carte.RectsEtiquettes = {}
Carte.DansTerritoire = function(...) return DansTerritoire(...) end
local function Etiquette(v, terr, cle, ax, ay, mises, extra, texte)
    -- Zoom par paliers de 2 % : la vue s'anime, inutile de tout refaire à chaque image.
    local palier = math.floor(math.log(v.s) / math.log(1.02))
    texte = texte .. "|" .. ScrH() .. "|" .. UI.Scale .. "|" .. game.GetMap()   -- la taille des textes suit la résolution et l'échelle
    local c = cacheEtiquettes[cle]
    if c and c.palier == palier and c.texte == texte then
        local sx, sy = v:Ecran(c.wx, c.wy)
        return mises[c.k], sx, sy
    end
    local pas, marge = math.max(6, S(12)), S(5)
    local cands = Candidats(v, terr, ax, ay, pas)
    local choix
    for passe = 1, 2 do                     -- 1 : sans rien couvrir ; 2 : dans le territoire seulement
        for k, lignes in ipairs(mises) do
            local w, h = Mesurer(lignes, extra)
            for _, cand in ipairs(cands) do
                local cx, cy = cand[1], cand[2]
                if cand.dedans == nil then cand.dedans = DansTerritoire(terr, v:Monde(cx, cy)) end
                if cand.dedans and RectDans(v, terr, cx, cy, w, h, marge)
                    and (passe == 2 or Libre(cx - w / 2, cy - h / 2, cx + w / 2, cy + h / 2)) then
                    choix = { k = k, cx = cx, cy = cy }
                    break
                end
            end
            if choix then break end
        end
        if choix then break end
    end
    -- Rien ne tient (secteur minuscule à ce zoom) : la plus compacte, sur l'ancre.
    choix = choix or { k = #mises, cx = ax, cy = ay }
    local wx, wy = v:Monde(choix.cx, choix.cy)
    cacheEtiquettes[cle] = { palier = palier, texte = texte, k = choix.k, wx = wx, wy = wy }
    return mises[choix.k], choix.cx, choix.cy
end

local function DessinerLignes(lignes, cx, cy, extra, col, verrou, cle)
    local w0, h = Mesurer(lignes, extra)
    local y = cy - h / 2
    occupes[#occupes + 1] = { cx - w0 / 2, cy - h / 2, cx + w0 / 2, cy + h / 2 }
    if cle then Carte.RectsEtiquettes[cle] = { cx, cy, w0, h } end   -- relu par le banc
    for _, l in ipairs(lignes) do
        local ly = y + l[3] / 2
        cx, ly = math.Round(cx), math.Round(ly)
        if l[4] then
            local lw = Texte(l[1], l[2], cx, ly, col.etat, TEXT_ALIGN_CENTER, col.aEtat)
            if verrou then C.UI.CadenasCentre(cx - lw / 2 - S(11), ly, S(10), 240) end
        else
            Texte(l[1], l[2], cx, ly, col.titre, TEXT_ALIGN_CENTER, 245)
        end
        y = y + l[3]
    end
end

local function PeindreEtiquettes(v, d, owners, moi, objectif, objectifEnnemi)
    for cle, e in pairs(d.etiquettes) do
        local terr = isnumber(cle) and d.territoires[cle]
        if terr then
            local ax, ay = v:Ecran(e[1], e[2])
            local statut, col, verrou = StatutSecteur(cle, moi, owners, objectif, objectifEnnemi)
            local titre = C.Lettre(cle) .. " · " .. C.NomSecteur(cle)
            local l1, l2 = Couper(titre)
            local extra = verrou and S(14) or 0
            local mises = MisesEnPage(titre, l1, l2, statut)
            local lignes, cx, cy = Etiquette(v, terr, "s" .. cle, ax, ay, mises, extra, titre .. "|" .. statut .. tostring(verrou))
            DessinerLignes(lignes, cx, cy, extra, { titre = BLANC, etat = col, aEtat = 240 }, verrou, "s" .. cle)
        end
    end
    for i, b in ipairs(d.bases) do
        local ax, ay = v:Ecran(b.ex or b.x, b.ey or b.y)
        local txt = b.faction == "Axe" and "Base allemande" or "Base alliée"
        local b1, b2 = Couper(txt)
        local mises = MisesEnPage(txt, b1, b2, "Zone de déploiement")
        local cols = { titre = C.CouleurFaction(b.faction, true), etat = GRIS, aEtat = 215 }
        if b.contour or b.tris then
            local lignes, cx, cy = Etiquette(v, b, "b" .. i, ax, ay, mises, 0, txt)
            DessinerLignes(lignes, cx, cy, 0, cols, false, "b" .. i)
        else
            DessinerLignes(mises[1], ax, ay, 0, cols, false)
        end
    end
end

-- Étiquettes des points : sous le disque, au-dessus s'il y a déjà quelqu'un,
-- rien si les deux places sont prises (le nom reste au survol).

local function PeindrePoints(v, owners, moi)
    table.Empty(occupes)
    local R = S(12)
    local liste = ZonesTriees()
    -- Les points du secteur à prendre d'abord : leurs noms passent en priorité.
    local objectif = moi and C.ObjectifDe(moi, owners)
    table.sort(liste, function(a, b)
        local pa, pb = a.secteur == objectif and 0 or 1, b.secteur == objectif and 0 or 1
        if pa ~= pb then return pa < pb end
        return a.id < b.id
    end)
    local now = RealTime()
    local survolZone
    for _, z in ipairs(liste) do
        z._sx, z._sy = v:Ecran(z.pos.x, z.pos.y)
        occupes[#occupes + 1] = { z._sx - R - S(2), z._sy - R - S(2), z._sx + R + S(2), z._sy + R + S(2) }
    end
    for _, z in ipairs(liste) do
        local x, y = z._sx, z._sy
        local col = C.CouleurFaction(z.owner)
        -- Emprise de la zone : contour de chacun de ses morceaux.
        for _, forme in ipairs(z.formes or {}) do
            Polyligne(EcranListe(v, C.Formes.Contour(forme, 40), true), 1.2, col, 120)
        end
        -- Onde de capture.
        if z.vague and now - z.vague < 1.4 then
            local k = (now - z.vague) / 1.4
            Anneau(x, y, R + S(40) * k, S(2), BLANC, 255 * (1 - k))
        end
        local verrou = z.secteur and moi and z.owner ~= moi and not C.SecteurAttaquable(z.secteur, moi, owners)
        -- Progression : couronne à la couleur du camp qui gagne du terrain.
        x, y = math.Round(x), math.Round(y)
        if z.state == 3 or z.state == 4 then
            local frac = C.ProgressionAffichee(z) / 100
            local cra = C.CouleurFaction(z.state == 3 and z.raider or z.owner)
            Rond(x, y, (R + S(5)) * 2, NOIR, 150)
            Arc(x, y, R + S(5), frac, cra, 255)
        end
        local fill = col
        if z.contested then
            local t = math.floor(now * 4) % 2 == 0
            fill = t and C.CouleurFaction("Axe") or C.CouleurFaction("Alliés")
        end
        if verrou then fill = Color(fill.r * 0.72 + 30, fill.g * 0.72 + 30, fill.b * 0.72 + 30) end
        Pastille(x, y, R * 2 + S(3), fill, 255, not z.contested and (z.secteur and C.Lettre(z.secteur) or "·") or nil)
        if z.contested then Epees(x, y, S(6), 255) end
        if verrou then C.UI.Cadenas(x + R, y - R + S(1), S(10), 255) end

        -- Nom.
        local nom = tostring(z.nom or "")
        local font = UI.Font(13, 600)
        local lw = Largeur(nom, font)
        local capture = z.state == 3 or z.state == 4
        local lh = capture and S(31) or S(16)
        local placeY
        for _, cy in ipairs({ math.Round(y + R + S(12)), math.Round(y - R - S(12)) }) do
            local y0 = cy > y and cy - S(8) or cy - lh + S(8)
            local x0, x1, y1 = x - lw / 2 - S(3), x + lw / 2 + S(3), y0 + lh
            if Libre(x0, y0, x1, y1) then
                placeY = cy
                occupes[#occupes + 1] = { x0, y0, x1, y1 }
                break
            end
        end
        if placeY then
            Texte(nom, font, x, placeY, BLANC, TEXT_ALIGN_CENTER, 245)
            if capture then
                local acteur = z.raider or z.owner
                local sous = C.NomCamp(acteur) .. " · " .. math.floor(C.ProgressionAffichee(z)) .. " %"
                Texte(sous, UI.Font(13, 500), x, placeY + math.Round(S(15)) * (placeY > y and 1 or -1),
                    C.CouleurFaction(acteur, true), TEXT_ALIGN_CENTER, 245)
            end
        end
        if Survol(v, x, y, R + S(3)) or Carte.survolForce == z then survolZone = z end
    end
    return survolZone
end

local function PeindreReco(v)
    local R = LBDH_Reco
    if not (R and isfunction(R.ActiveMarks)) then return end
    local ok, marks = pcall(R.ActiveMarks)
    if not ok or not istable(marks) then return end
    for _, m in ipairs(marks) do
        if m.pos then
            local x, y = v:Ecran(m.pos.x, m.pos.y)
            local alpha = isfunction(R.MarkAlpha) and R.MarkAlpha(m) or 255
            local kd = isfunction(R.KindData) and R.KindData(m.kind) or {}
            local col = kd.color or BLANC
            if isfunction(R.DrawIcon) then pcall(R.DrawIcon, m.kind, x, y, 6, alpha) end
            if m.label then
                Texte(m.label, UI.Font(13, 600), math.Round(x), math.Round(y - S(16)), col, TEXT_ALIGN_CENTER, alpha)
            end
            if isfunction(R.Countdown) then
                Texte(R.Countdown(m), UI.Font(13, 500), math.Round(x), math.Round(y + S(16)), BLANC, TEXT_ALIGN_CENTER, alpha)
            end
        end
    end
end

local function PeindreJoueurs(v, moi)
    local me = LocalPlayer()
    -- Staff en mode admin : les deux camps, par cl_carte_staff.lua.
    if moi and not (Carte.ToutVoir and Carte.ToutVoir()) then
        local claire = C.CouleurFaction(moi, true)
        for _, p in ipairs(player.GetAll()) do
            if p ~= me and p:Alive() and C.FactionDe(p) == moi then
                local x, y = v:Ecran(p:GetPos().x, p:GetPos().y)
                Rond(x, y, S(9), NOIR, 200)
                Rond(x, y, S(6), claire, 255)
            end
        end
    end
    if IsValid(me) then
        local pos = me:GetPos()
        local x, y = v:Ecran(pos.x, pos.y)
        Fleche(x, y, me:EyeAngles().y, S(9), BLANC, Color(0, 0, 0, 220))
    end
end

local function PeindreEchelle(v, w, h)
    local upm = C.Config.HUD.UnitesParMetre or 52.49
    local pxParM = v.s * upm
    local cible = S(120) / pxParM
    local pas = { 25, 50, 100, 200, 250, 500, 1000, 2000 }
    local m = pas[#pas]
    for _, p in ipairs(pas) do if p >= cible then m = p break end end
    local Cl = UI.Colors
    local lw = math.Round(m * pxParM)
    local x, y = UI.S(40), h - UI.S(18)
    local trait = math.max(2, UI.S(2))
    UI.RoundRect(x - UI.S(8), y - UI.S(24), lw + UI.S(16), UI.S(34), UI.S(6), UI.Alpha(Cl.Bg, 215))
    surface.SetDrawColor(Cl.Text)
    surface.DrawRect(x, y, lw, trait)
    surface.DrawRect(x, y - UI.S(4), trait, UI.S(4) + trait)
    surface.DrawRect(x + lw - trait, y - UI.S(4), trait, UI.S(4) + trait)
    UI.TextMid(m .. " m", UI.Font(13, 600), x + math.Round(lw / 2), y - UI.S(12), Cl.Text, TEXT_ALIGN_CENTER)
    -- Nord
    local nx, ny = math.Round(w - S(30)), math.Round(S(46))
    Fleche(nx, ny + S(6), 0, S(10), BLANC, Color(0, 0, 0, 200))
    Texte("N", UI.Font(14, 700), nx, ny - math.Round(S(14)), BLANC, TEXT_ALIGN_CENTER, 245)
end

-- Fiche du point survolé : carte du thème, nom, secteur, état, case et distance.
local function PeindreInfoZone(v, z, moi, owners, w, h)
    local Cl = UI.Colors
    local f13 = UI.Font(13, 500)
    local lignes = { { tostring(z.nom or ""), UI.Font(14, 700), Cl.Text } }
    if z.secteur then
        lignes[#lignes + 1] = { "Secteur " .. C.Lettre(z.secteur) .. " · " .. C.NomSecteur(z.secteur), f13, Cl.Text2 }
    end
    local etat = "Neutre"
    if z.owner then etat = z.owner == "Axe" and "Tenu par l'Axe" or "Tenu par les Alliés" end
    if z.contested or z.state == 1 then
        etat = "Contesté"
    elseif z.state == 3 or z.state == 4 then
        etat = "Capture · " .. math.floor(C.ProgressionAffichee(z)) .. " %"
    end
    lignes[#lignes + 1] = { etat, UI.Font(13, 600), z.owner and C.CouleurFaction(z.owner, true) or Cl.Text2 }
    local case = Carte.Case(z.pos.x, z.pos.y)
    local ply = LocalPlayer()
    local dist = IsValid(ply) and math.Round(ply:GetPos():Distance(z.pos) / (C.Config.HUD.UnitesParMetre or 52.49)) or nil
    local ou = (case and ("Case " .. case) or "") .. ((case and dist) and "  ·  " or "") .. (dist and (dist .. " m") or "")
    if ou ~= "" then lignes[#lignes + 1] = { ou, f13, Cl.Text3 } end

    local lw = 0
    for _, l in ipairs(lignes) do lw = math.max(lw, UI.TextW(l[1], l[2])) end
    local pas = UI.S(20)
    local bw, bh = lw + UI.S(34), UI.S(16) + #lignes * pas
    local x, y = math.Round(z._sx + S(22)), math.Round(z._sy - bh / 2)
    if x + bw > w - UI.S(8) then x = math.Round(z._sx - S(22) - bw) end
    y = math.Clamp(y, UI.S(28), h - bh - UI.S(8))
    UI.RoundRect(x, y, bw, bh, UI.S(8), Cl.Line2)
    UI.RoundRect(x + 1, y + 1, bw - 2, bh - 2, UI.S(8) - 1, Cl.Surface1)
    UI.RoundRect(x + UI.S(9), y + UI.S(10), UI.S(4), bh - UI.S(20), UI.S(2), C.CouleurFaction(z.owner))
    for i, l in ipairs(lignes) do
        UI.TextMid(l[1], l[2], x + UI.S(22), y + UI.S(8) + math.Round((i - 0.5) * pas), l[3])
    end
end

local function PeindreVue(v, w, h)
    UI = C.UIv3() or UI
    local Cl = UI.Colors
    local d = Carte.Donnees()
    v:Mesurer(w, h)
    -- Les maillages sont en coordonnées d'écran : origine du panneau et
    -- découpe à son cadre (VGUI ne coupe que surface.*).
    local sx, sy = v:LocalToScreen(0, 0)
    C.AA.Decalage(sx, sy)
    render.SetScissorRect(sx, sy, sx + w, sy + h, true)
    local fond = FondCourant()
    local owners = C.ProprietairesZones()
    local moi = C.MaFaction()
    local objectif = moi and C.ObjectifDe(moi, owners)
    local objectifEnnemi = moi and C.ObjectifDe(C.AutreFaction(moi), owners)
    local mx, my = v:CursorPos()
    v.sourisX, v.sourisY = mx, my

    surface.SetDrawColor(Cl.Bg)
    surface.DrawRect(0, 0, w, h)

    local R = d.region
    local sx0, sy0 = v:Ecran(R.x1, R.y1)
    local cote = R.cote * v.s
    if Carte.VueAerienne(R) then
        local f = FONDS[fond]
        surface.SetMaterial(Materiau(fond))
        surface.SetDrawColor(f.teinte)
        surface.DrawTexturedRect(sx0, sy0, cote, cote)
        surface.SetDrawColor(8, 10, 14, f.voile)
        surface.DrawRect(0, 0, w, h)
    else
        local attente = "Relevé aérien en cours…"
        -- 29/10 : un joueur nous a envoyé sa carte en photo sans savoir quoi
        -- faire. Le message de chat qui donne la commande passe une seule fois,
        -- le jour du garde-fou ; la carte, elle, le redit a chaque ouverture.
        local remede

        if not cvPhoto:GetBool() then
            attente = "Vue aérienne coupée"
            remede = "lbdh_capture_carte_reparer dans la console pour la remettre"
        elseif echec then
            attente = "Vue aérienne indisponible"
            remede = "lbdh_capture_carte_reparer dans la console pour réessayer"
        end

        UI.TextMid(attente, UI.Font(14, 600), math.Round(w / 2), math.Round(h / 2), Cl.Text2, TEXT_ALIGN_CENTER)

        if remede then
            UI.TextMid(remede, UI.Font(13, 500), math.Round(w / 2), math.Round(h / 2) + UI.S(22), Cl.Text3, TEXT_ALIGN_CENTER)
        end
    end

    PeindreTerritoires(v, d, owners, fond, moi, objectif)
    if GrilleActive() then PeindreGrille(v, w, h) else v.grille = nil end
    C.AA.Lot(PeindreBordures, v, d, owners, objectif, Carte.survolSecteur)
    local survolZone = PeindrePoints(v, owners, moi)
    PeindreEtiquettes(v, d, owners, moi, objectif, objectifEnnemi)
    PeindreReco(v)
    PeindreJoueurs(v, moi)
    -- Autres addons (escouades, ordres, pings : ww2_squads ; joueurs des deux camps pour le staff : cl_carte_staff.lua).
    hook.Run("LBDH_Carte_PeindreVue", v, w, h)

    if v.grille then PeindreReperesGrille(v, w, h) end
    PeindreEchelle(v, w, h)
    if survolZone and not v.glisse then PeindreInfoZone(v, survolZone, moi, owners, w, h) end

    surface.SetDrawColor(Cl.Line2)
    surface.DrawOutlinedRect(0, 0, w, h, 1)
    render.SetScissorRect(0, 0, 0, 0, false)
    C.AA.Decalage(0, 0)
end
Carte.PeindreVue = PeindreVue

-- Vue : transformation monde -> écran, zoom, déplacement.
local function CreerVue(f, L, d)
    local v = vgui.Create("Panel", f)
    v:SetPos(L.vx, L.vy)
    v:SetSize(L.vs, L.vs)
    v:SetMouseInputEnabled(true)

    local cadre = d.cadre
    local cx, cy = (cadre.x0 + cadre.x1) / 2, (cadre.y0 + cadre.y1) / 2
    local sFit = math.min(L.vs / math.max(1, cadre.y1 - cadre.y0), L.vs / math.max(1, cadre.x1 - cadre.x0))
    v.cx, v.cy, v.s = cx, cy, sFit
    v.ccx, v.ccy, v.cs = cx, cy, sFit
    v.sFit = sFit
    v.w2, v.h2 = L.vs / 2, L.vs / 2

    function v:Mesurer(w, h) self.w2, self.h2 = w / 2, h / 2 end
    function v:Ecran(x, y) return self.w2 + (self.cy - y) * self.s, self.h2 + (self.cx - x) * self.s end
    function v:Monde(sx, sy) return self.cx - (sy - self.h2) / self.s, self.cy - (sx - self.w2) / self.s end

    -- Pas de dézoom au-delà du cadrage d'ouverture (01/10), et la vue reste dans
    -- le relevé aérien : plus de bande vide sur les bords.
    local function Dans(c, a, b, demi)
        if b - a <= demi * 2 then return (a + b) / 2 end
        return math.Clamp(c, a + demi, b - demi)
    end
    local function Borner()
        local R = d.region
        local zmax = (CfgCarte().ZoomMax or 5) * v.sFit
        v.cs = math.Clamp(v.cs, v.sFit, zmax)
        -- Écran x <-> monde y, écran y <-> monde x (voir v:Ecran).
        v.ccx = Dans(v.ccx, R.x0, R.x1, v.h2 / v.cs)
        v.ccy = Dans(v.ccy, R.y0, R.y1, v.w2 / v.cs)
    end

    Borner()
    v.cx, v.cy = v.ccx, v.ccy

    function v:OnMouseWheeled(delta)
        local mx, my = self:CursorPos()
        local wx, wy = self:Monde(mx, my)
        self.cs = self.cs * (1.25 ^ delta)
        Borner()
        -- Le point sous la souris reste sous la souris (sur la cible du zoom).
        self.ccx = wx + (my - self.h2) / self.cs
        self.ccy = wy + (mx - self.w2) / self.cs
        Borner()
        return true
    end

    function v:OnMousePressed(code)
        if code == MOUSE_LEFT then
            self.glisse = { gui.MousePos() }
            self.glisseDebut = { self.ccx, self.ccy }
            self:MouseCapture(true)
        elseif code == MOUSE_RIGHT then
            -- Un addon peut prendre le clic droit (ordre du commandant : ww2_squads) ; sinon on se centre.
            local mx, my = self:CursorPos()
            if hook.Run("LBDH_Carte_ClicDroit", self, self:Monde(mx, my)) then return end
            local ply = LocalPlayer()
            if IsValid(ply) then
                self.ccx, self.ccy = ply:GetPos().x, ply:GetPos().y
                self.cs = math.max(self.cs, self.sFit * 2)
                Borner()
            end
        end
    end

    function v:OnMouseReleased(code)
        if code == MOUSE_LEFT then
            self.glisse = nil
            self:MouseCapture(false)
        end
    end

    function v:Think()
        if self.glisse then
            local mx, my = gui.MousePos()
            self.ccx = self.glisseDebut[1] + (my - self.glisse[2]) / self.s
            self.ccy = self.glisseDebut[2] + (mx - self.glisse[1]) / self.s
            Borner()
            self.cx, self.cy = self.ccx, self.ccy
        end
        local k = math.min(1, FrameTime() * 14)
        self.s = self.s + (self.cs - self.s) * k
        self.cx = self.cx + (self.ccx - self.cx) * k
        self.cy = self.cy + (self.ccy - self.cy) * k
    end

    function v:Centrer(x, y, zoom)
        self.ccx, self.ccy = x, y
        if zoom then self.cs = self.sFit * zoom end
        Borner()
    end

    v.Paint = function(self, w, h)
        local ok, err = pcall(PeindreVue, self, w, h)
        if not ok then
            render.SetScissorRect(0, 0, 0, 0, false)
            C.AA.Decalage(0, 0)
            ErrorNoHalt("[LBDH Capture] carte : " .. tostring(err) .. "\n")
            self.Paint = function(_, w2, h2)
                surface.SetDrawColor(UI.Colors.Bg)
                surface.DrawRect(0, 0, w2, h2)
                UI.TextMid("Carte indisponible (erreur, voir la console)", UI.Font(14, 600), math.Round(w2 / 2),
                    math.Round(h2 / 2), UI.Colors.Text2, TEXT_ALIGN_CENTER)
            end
        end
    end
    return v
end

-- Pour la fenêtre (cl_carte_fenetre.lua).
Carte.CreerVue = CreerVue
Carte.GrilleActive = GrilleActive


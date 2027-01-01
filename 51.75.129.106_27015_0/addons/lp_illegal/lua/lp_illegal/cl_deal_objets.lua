-- oink.industries
-- lua source: addons/lp_illegal/lua/lp_illegal/cl_deal_objets.lua
--[[-------------------------------------------------------------------------
    lp_illegal : objets de l'échange en 1re personne, dessinés par le script (1.7.2, 05/11/2026)
    Aucun modèle 3D externe : le sachet (pochon zippé, weed ou meth) et la liasse de billets sont construits ici
    en petits volumes colorés (IMesh), une seule fois (au premier échange), puis dessinés dans la main pendant l'échange.
    Pourquoi : les modèles des addons (sachet zgo2 / zmlab2) restaient invisibles dans la main (matériau dynamique),
    et les billets DarkRP viennent de Counter-Strike: Source (absent chez certains joueurs).

    Repère local d'un objet : x = profondeur (vers l'avant de la vue), y = largeur (vers la gauche), z = hauteur.
    Unités du jeu (1 u ≈ 1,9 cm). Le sachet fait ≈ 3 × 4 u, la liasse ≈ 4 × 2 u.
    API : LPIllegal.Deal.DessinerObjet(quoi, pos, ang, taille, lumiere)   quoi = "weed" | "meth" | "billets"
    1.7.3-1.7.4 : les billets sont le modèle d'argent de base de DarkRP / GMod (la liasse construite est supprimée).
---------------------------------------------------------------------------]]
local DL = LPIllegal.Deal

---------------------------------------------------------------- matériaux (opaque / plastique translucide)
local MAT_PLEIN = CreateMaterial("lp_deal_objet_plein", "UnlitGeneric", {
    ["$basetexture"] = "color/white", ["$vertexcolor"] = 1, ["$vertexalpha"] = 0, ["$nocull"] = 1,
})
local MAT_PLASTIQUE = CreateMaterial("lp_deal_objet_plastique", "UnlitGeneric", {
    ["$basetexture"] = "color/white", ["$vertexcolor"] = 1, ["$vertexalpha"] = 1, ["$translucent"] = 1, ["$nocull"] = 1,
})

---------------------------------------------------------------- construction
-- ombrage « peint » par face (lumière venant d'en haut à gauche de la vue) : donne du volume sans éclairage
local OMBRE = { avant = 1.0, arriere = 0.7, haut = 1.12, bas = 0.55, gauche = 0.92, droite = 0.78 }

local function teinte(c, f, a)
    return Color(math.min(255, c.r * f), math.min(255, c.g * f), math.min(255, c.b * f), a or c.a or 255)
end

local function quad(t, a, b, c, d, col)
    t[#t + 1] = { pos = a, color = col } t[#t + 1] = { pos = b, color = col } t[#t + 1] = { pos = c, color = col }
    t[#t + 1] = { pos = a, color = col } t[#t + 1] = { pos = c, color = col } t[#t + 1] = { pos = d, color = col }
end

-- boîte centrée en « o » (Vector), demi-tailles « h » (Vector), tournée de « rot » degrés autour de x (pour éventail / désordre)
local function boite(t, o, h, col, rot, alpha)
    local function P(x, y, z)
        local v = Vector(x, y, z)
        if rot and rot ~= 0 then v:Rotate(Angle(0, 0, rot)) end
        return o + v
    end
    local x0, x1, y0, y1, z0, z1 = -h.x, h.x, -h.y, h.y, -h.z, h.z
    -- avant (face à la caméra : x négatif), arrière, haut, bas, gauche (y positif), droite
    quad(t, P(x0, y1, z0), P(x0, y1, z1), P(x0, y0, z1), P(x0, y0, z0), teinte(col, OMBRE.avant, alpha))
    quad(t, P(x1, y0, z0), P(x1, y0, z1), P(x1, y1, z1), P(x1, y1, z0), teinte(col, OMBRE.arriere, alpha))
    quad(t, P(x0, y0, z1), P(x0, y1, z1), P(x1, y1, z1), P(x1, y0, z1), teinte(col, OMBRE.haut, alpha))
    quad(t, P(x0, y1, z0), P(x0, y0, z0), P(x1, y0, z0), P(x1, y1, z0), teinte(col, OMBRE.bas, alpha))
    quad(t, P(x0, y1, z1), P(x0, y1, z0), P(x1, y1, z0), P(x1, y1, z1), teinte(col, OMBRE.gauche, alpha))
    quad(t, P(x0, y0, z0), P(x0, y0, z1), P(x1, y0, z1), P(x1, y0, z0), teinte(col, OMBRE.droite, alpha))
end

local function construire(t)
    local m = Mesh()
    m:BuildFromTriangles(t)
    return m
end

-- graine fixe : le contenu du sachet a toujours la même forme (pas de scintillement d'une image à l'autre)
local function alea(seed)
    local s = seed
    return function(a, b) s = (s * 1103515245 + 12345) % 2147483648 return a + (b - a) * (s / 2147483648) end
end

local objets = {}

local function sachet(contenu)
    local plein, plastique = {}, {}
    -- contenu : petits volumes serrés dans les 2/3 bas du sachet
    local r = alea(contenu == "weed" and 7 or 13)
    local nb = contenu == "weed" and 26 or 34
    for _ = 1, nb do
        local s = contenu == "weed" and r(0.22, 0.42) or r(0.14, 0.3)
        local cx, cy, cz = r(-0.1, 0.1), r(-1, 1) * (1.36 - s), r(-1.95 + s, 0.25)   -- toujours à l'intérieur du sachet
        local col
        if contenu == "weed" then
            local v = r(0, 1)
            col = v < 0.55 and Color(78 + r(-10, 10), 118 + r(-12, 12), 46 + r(-8, 8))     -- vert
                or (v < 0.85 and Color(104, 132, 58) or Color(150, 110, 60))               -- vert clair, pistils orangés
        else
            local v = r(0, 1)
            col = v < 0.6 and Color(218, 232, 245) or (v < 0.9 and Color(186, 214, 238) or Color(250, 252, 255))   -- cristaux
        end
        boite(plein, Vector(cx, cy, cz), Vector(0.22, s, s * r(0.8, 1.2)), col, r(-35, 35))
    end
    -- sachet plastique : corps, bord soudé du bas, fermeture zip (liseré rouge) en haut
    local blanc = Color(235, 240, 245)
    boite(plastique, Vector(0, 0, -0.15), Vector(0.32, 1.45, 1.95), blanc, 0, 70)        -- corps transparent
    boite(plastique, Vector(0, 0, -2.08), Vector(0.12, 1.45, 0.08), blanc, 0, 150)       -- soudure du bas
    boite(plein, Vector(0, 0, 1.55), Vector(0.1, 1.46, 0.06), Color(196, 40, 40))         -- liseré rouge du zip
    boite(plastique, Vector(0, 0, 1.85), Vector(0.08, 1.46, 0.22), blanc, 0, 160)        -- rabat au-dessus du zip
    return { plein = construire(plein), plastique = construire(plastique) }
end

local function obtenir(quoi)
    local o = objets[quoi]
    if o then return o end
    o = sachet(quoi)
    objets[quoi] = o
    return o
end

---------------------------------------------------------------- billets : modèle d'argent de DarkRP (1.7.3, préféré par le joueur)
-- models/props/cs_assault/money.mdl. Ses axes ne sont pas supposés : la plus fine dimension est tournée vers la caméra, la plus longue
-- à l'horizontale, et la taille est ramenée à une longueur fixe (≈ 6 u × taille). 1.7.4 : plus aucune liasse construite.
local LIASSE = "models/props/cs_assault/money.mdl"
local liasse, liasseOk, axes
local function preparerLiasse()
    if liasseOk ~= nil then return liasseOk end
    liasseOk = util.IsValidModel(LIASSE)
    if not liasseOk then return false end
    liasse = ClientsideModel(LIASSE, RENDERGROUP_OPAQUE)
    if not IsValid(liasse) then liasseOk = false return false end
    liasse:SetNoDraw(true)
    local mi, ma = liasse:GetModelBounds()
    local d = ma - mi
    local t = { { "x", d.x }, { "y", d.y }, { "z", d.z } }
    table.sort(t, function(u, v) return u[2] < v[2] end)
    axes = { fin = t[1][1], moyen = t[2][1], long = t[3][1], longueur = math.max(t[3][2], 0.1), centre = (mi + ma) * 0.5 }
    return true
end

local function dessinerLiasse(pos, ang, taille)
    local F, R, U = ang:Forward(), ang:Right(), ang:Up()
    local cible = { [axes.fin] = -F, [axes.long] = R }
    cible[axes.moyen] = U
    -- repère direct : x × y doit donner z, sinon on retourne l'axe moyen
    if cible.x:Cross(cible.y):Dot(cible.z) < 0 then cible[axes.moyen] = -U end
    local a = cible.x:AngleEx(cible.z)
    local echelle = 6 * taille / axes.longueur
    local c = Vector(axes.centre.x, axes.centre.y, axes.centre.z)
    c:Rotate(a)
    liasse:SetModelScale(echelle, 0)
    liasse:SetPos(pos - c * echelle)
    liasse:SetAngles(a)
    liasse:SetupBones()
    liasse:DrawModel()
end

---------------------------------------------------------------- pochon fait à la main : vrai modèle 3D de lp_dealer (1.9.0)
-- Le modèle est posé à plat (longueur sur X, dessus vers +Z). Dans la main : pendu sous la pince, le dessus tourné vers
-- la caméra, ramené à une longueur fixe (Config.Deal.Vue.pochon.longueur × taille) quel que soit le produit.
local pochons = {}
local function dessinerPochon(id, pos, ang, taille)
    local o = pochons[id]
    if o == nil then
        o = false
        local p
        for _, x in ipairs(LPDealer and LPDealer.Config and LPDealer.Config.Produits or {}) do if x.id == id then p = x end end
        -- 1.10.0 : plus de util.IsValidModel ici. Côté client il répond « faux » tant que le modèle n'a pas été chargé, et le
        -- pochon retombait sur l'ancien sachet (vu en jeu le 21/12). On crée le modèle et on juge sur sa taille réelle.
        if p then
            local m = ClientsideModel(p.pochon, RENDERGROUP_OPAQUE)
            if IsValid(m) then
                m:SetNoDraw(true)
                local mi, ma = m:GetModelBounds()
                if mi and ma and (ma - mi):Length() > 0.5 and (ma - mi):Length() < 40 then      -- modèle « ERROR » : beaucoup plus grand
                    o = { m = m, longueur = math.max((ma - mi).x, 0.1), centre = (mi + ma) * 0.5 }
                else
                    m:Remove()
                end
            end
        end
        pochons[id] = o
    end
    if not o or not IsValid(o.m) then return false end
    local V = LPIllegal.Config.Deal.Vue.pochon
    local a = (-ang:Up()):AngleEx(V.dos and ang:Forward() or -ang:Forward())       -- dos = true : montrer l'autre face
    local echelle = (V.longueur or 3.6) * taille / o.longueur
    local c = Vector(o.centre.x, o.centre.y, o.centre.z)
    c:Rotate(a)
    o.m:SetModelScale(echelle, 0)
    o.m:SetPos(pos - c * echelle)
    o.m:SetAngles(a)
    o.m:SetupBones()
    render.SetBlend(1)
    o.m:DrawModel()
    return true
end

---------------------------------------------------------------- dessin
function DL.DessinerObjet(quoi, pos, ang, taille, lumiere)
    if string.sub(quoi, 1, 7) == "pochon:" then
        if dessinerPochon(string.sub(quoi, 8), pos, ang, taille or 1) then return end
        quoi = "weed"                                          -- modèle absent (pack Workshop manquant) : ancien sachet
    end
    if quoi == "billets" then                                  -- billets : uniquement le modèle d'argent de base (rien s'il manque)
        if preparerLiasse() then dessinerLiasse(pos, ang, taille or 1) end
        return
    end
    local o = obtenir(quoi)
    local m = Matrix()
    m:Translate(pos)
    m:Rotate(ang)
    m:Scale(Vector(taille or 1, taille or 1, taille or 1))
    -- lumière du lieu appliquée par le matériau ($color) : fonctionne aussi pour un maillage (SetColorModulation : modèles seulement)
    local l = math.Clamp(lumiere or 1, 0.35, 1.1)
    local c = Vector(l, l, l)
    MAT_PLEIN:SetVector("$color", c)
    MAT_PLASTIQUE:SetVector("$color", c)
    render.SetBlend(1)
    cam.PushModelMatrix(m)
        render.SetMaterial(MAT_PLEIN)
        o.plein:Draw()
        if o.plastique then
            render.SetMaterial(MAT_PLASTIQUE)
            o.plastique:Draw()
        end
    cam.PopModelMatrix()
end

-- rechargement à chaud : on reconstruit (les anciens maillages sont libérés)
hook.Add("OnReloaded", "LPIllegal.DealObjets", function()
    for _, o in pairs(objets) do
        if o.plein then o.plein:Destroy() end
        if o.plastique then o.plastique:Destroy() end
    end
    objets = {}
    if IsValid(liasse) then liasse:Remove() end
    liasse, liasseOk = nil, nil
    for _, o in pairs(pochons) do if o and IsValid(o.m) then o.m:Remove() end end
    pochons = {}
end)


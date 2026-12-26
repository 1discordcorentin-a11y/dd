-- oink.industries
-- lua source: addons/perfect-hands-3.0.5/lua/mvp/packages/perfecthands/animations/cl_accessoires.lua
local P = mvp.package.Get()

-- LBDH : accessoires tenus pendant un geste (dessines cote client, rien sur le reseau).
-- Soldbuch ouvert : maillage construit a la volee avec les materiaux du modele models/7ac/soldbuch.mdl
-- (Military Stuff 1), couverture allemande ou 2nd Armored Division selon le camp.
-- Repere du livre : u vers la droite du lecteur, v vers le haut des pages, w vers le lecteur,
-- origine au milieu de la reliure, au niveau du dessous des pages.

P.accessoires = P.accessoires or {}
local ACC = P.accessoires

ACC.LIVRE = { largeur = 6.25, hauteur = 8.1, pages = 0.42, couverture = 0.08, ouverture = 14 }

local MATERIAUX = {
    ALL = { devant = "models/7ac/sb_cover_front", dos = "models/7ac/sb_cover" },
    US = { devant = "models/7ac/sb_cover_front_us", dos = "models/7ac/sb_cover_us" },
    pageG = "models/7ac/sb_page1", pageD = "models/7ac/sb_page2", tranche = "models/7ac/sb_edge",
}

local function Lisse(x)
    x = math.Clamp(x, 0, 1)
    return x * x * (3 - 2 * x)
end

-- epaisseur des pages a la distance d de la reliure (pincees au pli)
function ACC.HauteurPages(d)
    local L = ACC.LIVRE
    return L.pages * (0.35 + 0.65 * Lisse(d / 1.3))
end

-- point du demi-livre s (-1 gauche, 1 droite) : d = distance a la reliure, v, w locaux -> repere du livre
function ACC.Point(s, d, v, w)
    local a = math.rad(ACC.LIVRE.ouverture)
    local u = s * d
    return Vector(u * math.cos(a) - s * w * math.sin(a), v, w * math.cos(a) + s * u * math.sin(a))
end

function ACC.Normale(s, n)
    local a = math.rad(ACC.LIVRE.ouverture)
    return Vector(n.x * math.cos(a) - s * n.z * math.sin(a), n.y, n.z * math.cos(a) + s * n.x * math.sin(a))
end

local function Quad(liste, p1, p2, p3, p4, n, uv)
    -- p1 p2 p3 p4 dans l'ordre du pourtour ; ordre des sommets choisi d'apres la normale voulue
    local function Tri(a, b, c, ta, tb, tc)
        if (b - a):Cross(c - a):Dot(n) > 0 then b, c, tb, tc = c, b, tc, tb end
        liste[#liste + 1] = { pos = a, normal = n, u = ta[1], v = ta[2] }
        liste[#liste + 1] = { pos = b, normal = n, u = tb[1], v = tb[2] }
        liste[#liste + 1] = { pos = c, normal = n, u = tc[1], v = tc[2] }
    end
    Tri(p1, p2, p3, uv[1], uv[2], uv[3])
    Tri(p1, p3, p4, uv[1], uv[3], uv[4])
end

local function Construire(camp)
    local L = ACC.LIVRE
    local W, H, tc = L.largeur, L.hauteur, L.couverture
    local parties = {}
    local function Partie(mat) parties[mat] = parties[mat] or {} return parties[mat] end
    local n = 10
    for _, s in ipairs({ -1, 1 }) do
        -- pages (dessus)
        local pages = Partie(s < 0 and MATERIAUX.pageG or MATERIAUX.pageD)
        local haut = ACC.Normale(s, Vector(0, 0, 1))
        for i = 0, n - 1 do
            local d1, d2 = W * i / n, W * (i + 1) / n
            local w1, w2 = ACC.HauteurPages(d1), ACC.HauteurPages(d2)
            local t1, t2 = i / n, (i + 1) / n
            if s < 0 then t1, t2 = 1 - t1, 1 - t2 end
            Quad(pages, ACC.Point(s, d1, H / 2, w1), ACC.Point(s, d2, H / 2, w2), ACC.Point(s, d2, -H / 2, w2), ACC.Point(s, d1, -H / 2, w1), haut,
                { { t1, 0 }, { t2, 0 }, { t2, 1 }, { t1, 1 } })
        end
        -- couverture (dessous)
        local cm = Partie(s < 0 and MATERIAUX[camp].devant or MATERIAUX[camp].dos)
        local bas = ACC.Normale(s, Vector(0, 0, -1))
        -- vue de l'exterieur, la reliure est a droite de l'image : u de la texture inverse
        Quad(cm, ACC.Point(s, 0, H / 2, -tc), ACC.Point(s, W, H / 2, -tc), ACC.Point(s, W, -H / 2, -tc), ACC.Point(s, 0, -H / 2, -tc), bas,
            { { 1, 0 }, { 0, 0 }, { 0, 1 }, { 1, 1 } })
        -- tranches : bord exterieur, haut, bas
        local tr = Partie(MATERIAUX.tranche)
        local wW = ACC.HauteurPages(W)
        Quad(tr, ACC.Point(s, W, H / 2, -tc), ACC.Point(s, W, H / 2, wW), ACC.Point(s, W, -H / 2, wW), ACC.Point(s, W, -H / 2, -tc), ACC.Normale(s, Vector(s, 0, 0)),
            { { 0, 0 }, { 1, 0 }, { 1, 1 }, { 0, 1 } })
        for _, sv in ipairs({ -1, 1 }) do
            for i = 0, n - 1 do
                local d1, d2 = W * i / n, W * (i + 1) / n
                Quad(tr, ACC.Point(s, d1, sv * H / 2, -tc), ACC.Point(s, d2, sv * H / 2, -tc), ACC.Point(s, d2, sv * H / 2, ACC.HauteurPages(d2)), ACC.Point(s, d1, sv * H / 2, ACC.HauteurPages(d1)),
                    Vector(0, sv, 0), { { 0, 0 }, { 1, 0 }, { 1, 1 }, { 0, 1 } })
            end
        end
    end
    local out = {}
    for mat, tris in pairs(parties) do
        local m = Mesh()
        m:BuildFromTriangles(tris)
        out[#out + 1] = { mat = Material(mat), mesh = m }
    end
    return out
end

ACC.cache = ACC.cache or {}
function ACC.Livre(camp)
    camp = (camp == "US") and "US" or "ALL"
    if not ACC.cache[camp] then ACC.cache[camp] = Construire(camp) end
    return ACC.cache[camp]
end

-- dessine le livre dans le repere 'matrice' (monde)
function ACC.DessinerLivre(camp, matrice)
    cam.PushModelMatrix(matrice)
        for _, partie in ipairs(ACC.Livre(camp)) do
            render.SetMaterial(partie.mat)
            partie.mesh:Draw()
        end
    cam.PopModelMatrix()
end

-- Accessoire modele (livret ferme) tenu pendant un geste : ["Animation.Prop"] = modele,
-- ["Animation.PropSkin"], pose donnee par rapport a l'os de la main droite.
ACC.modeles = ACC.modeles or {}

function ACC.DessinerProp(mdl, skin, matrice)
    local e = ACC.modeles[mdl]

    if (not IsValid(e)) then
        e = ClientsideModel(mdl, RENDERGROUP_OPAQUE)

        if (not IsValid(e)) then
            return
        end

        e:SetNoDraw(true)
        ACC.modeles[mdl] = e
    end

    e:SetSkin(skin or 0)
    e:SetPos(matrice:GetTranslation())
    e:SetAngles(matrice:GetAngles())
    e:SetupBones()
    e:DrawModel()
end

-- Livre tenu pendant un geste : ["Animation.Livre"] = "ALL" / "US",
-- pose du livre donnee par rapport a l'os de la main droite.
hook.Add("PostPlayerDraw", "mvp.phands.LBDH.Accessoires", function(ply)
    local id = ply.mvp_phands_animationID

    if (not id) then
        return
    end

    local progres = ply.mvp_phands_animation_progress or 0

    -- on ne l'affiche qu'une fois les mains presque en place
    if (progres < 0.6) then
        return
    end

    local data = P.animations and P.animations.Get(id)
    local camp = data and data["Animation.Livre"]
    local prop = data and data["Animation.Prop"]

    if (not camp and not prop) then
        return
    end

    local bone = ply:LookupBone("ValveBiped.Bip01_R_Hand")
    local main = bone and ply:GetBoneMatrix(bone)

    if (not main) then
        return
    end

    local decalage = Matrix()

    if (camp) then
        decalage:SetAngles(data["Animation.LivreAng"])
        decalage:SetTranslation(data["Animation.LivrePos"])
        ACC.DessinerLivre(camp, main * decalage)
    else
        decalage:SetAngles(data["Animation.PropAng"])
        decalage:SetTranslation(data["Animation.PropPos"])
        ACC.DessinerProp(prop, data["Animation.PropSkin"], main * decalage)
    end
end)


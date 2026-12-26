-- oink.industries
-- lua source: addons/lbdh_biere_cigarettes/lua/lbdh_biere_cigarettes/cl_accessoires.lua
--[[---------------------------------------------------------------------------
    LBDH · Bière et tabac — paquet et briquet vus des autres        [CLIENT]
    ---------------------------------------------------------------------------
    Signalé le 12/11 : les autres ne voyaient ni le paquet ni le briquet. Il
    n'existe pas de modèle « monde » pour eux : ils ne sont que dans le modèle
    de vue v_cig.mdl, chacun sur ses propres os, sans bras.

    On dessine donc v_cig.mdl en modèle client, en plaçant les os de l'objet
    voulu dans la main droite du joueur et en écrasant les autres à l'échelle
    zéro. La place de l'objet dans la main est reprise du modèle de vue (où
    c'est la main GAUCHE qui les tient : séquence « load » pour le paquet,
    « light » pour le briquet), reportée sur la main droite par miroir de
    l'axe Z de la main (mesuré : main droite = miroir Z de la gauche).

    Os de v_cig.mdl : 39-40 briquet, 41 paquet, 42 couvercle, 43 cigarette
    (désignés par numéro : les noms d'origine du briquet sont injurieux).
-----------------------------------------------------------------------------]]

if SERVER then return end

LBDH_BC = LBDH_BC or {}
local BC = LBDH_BC

local MODELE = "models/customhq/v_cig.mdl"
local MAIN_G = "ValveBiped.Bip01_L_Hand"
local OBJETS = {
    paquet  = { os = { 41, 42 }, sequence = "load", cycle = 0.0 },
    briquet = { os = { 39, 40 }, sequence = "light", cycle = 0.5 },
}
local MIROIR = Matrix({ { 1, 0, 0, 0 }, { 0, 1, 0, 0 }, { 0, 0, -1, 0 }, { 0, 0, 0, 1 } })
local NUL = Matrix() NUL:Scale(Vector(0, 0, 0))
local ECHELLE_PAQUET = 0.7

-- Place de chaque os d'objet dans le repère de la main droite (une fois).
local REL
local function Relatifs()
    if REL then return REL end
    local e = ClientsideModel(MODELE)
    if not IsValid(e) then return nil end
    e:SetNoDraw(true)
    local mainG = e:LookupBone(MAIN_G)
    local rel = {}
    for nom, o in pairs(OBJETS) do
        e:ResetSequence(e:LookupSequence(o.sequence))
        e:SetCycle(o.cycle)
        e:InvalidateBoneCache()
        e:SetupBones()
        local mg = mainG and e:GetBoneMatrix(mainG)
        if not mg then e:Remove() return nil end
        local inv = mg:GetInverseTR()
        rel[nom] = {}
        for _, b in ipairs(o.os) do
            local m = e:GetBoneMatrix(b)
            if m then rel[nom][b] = inv * m end
        end
    end

    -- « sortie » : paquet ouvert, une cigarette à moitié tirée. La cigarette
    -- est prise au moment où elle quitte le paquet (« load », cycle 0,4), placée
    -- par rapport au paquet, puis le paquet par rapport à la main (cycle 0).
    e:ResetSequence(e:LookupSequence("load"))
    e:SetCycle(0.4)
    e:InvalidateBoneCache()
    e:SetupBones()
    local p4, c4 = e:GetBoneMatrix(41), e:GetBoneMatrix(43)
    if p4 and c4 and rel.paquet[41] then
        rel.sortie = { [41] = rel.paquet[41], [42] = rel.paquet[42], [43] = rel.paquet[41] * (p4:GetInverseTR() * c4) }
    end

    -- Couvercle FERMÉ pour le paquet tenu (séquence « idle ») ; il ne
    -- s'ouvre que pour sortir une cigarette.
    e:ResetSequence(e:LookupSequence("idle"))
    e:SetCycle(0)
    e:InvalidateBoneCache()
    e:SetupBones()
    local pi, li = e:GetBoneMatrix(41), e:GetBoneMatrix(42)
    if pi and li and rel.paquet[41] then
        rel.paquet[42] = rel.paquet[41] * (pi:GetInverseTR() * li)
    end
    e:Remove()

    -- Main gauche du modèle de vue → main droite du joueur (miroir Z de la main).
    for _, t in pairs(rel) do
        for b, m in pairs(t) do t[b] = MIROIR * m * MIROIR end
    end

    -- 12/11 : le paquet repris en miroir était mal tenu. Il est posé à la
    -- main dans la paume droite, tenu comme un gobelet : grand axe du paquet
    -- (son Y, 4,9 u) en travers de la paume, haut côté index (-Z main),
    -- largeur (X, 3,3 u) le long des doigts qui l'entourent, face large
    -- contre la paume. Ainsi le haut du paquet (et la cigarette tirée) vient
    -- aux lèvres sans que le poignet y touche. Repère Source de la main :
    -- X vers les doigts, Z index -> auriculaire, paume en -Y.
    -- Couvercle et cigarette tirée gardent leur place par rapport au paquet.
    local paquet = Matrix({
        { 1, 0, 0, 2.4 },
        { 0, 0, 1, -1.5 },
        { 0, -1, 0, 0.56 },
        { 0, 0, 0, 1 },
    })
    -- 13/11 (son choix « bras le long, à plat ») : au repos, le paquet est à
    -- plat dans la paume comme un téléphone, grand axe le long des doigts
    -- (haut vers le poignet), face à l'étiquette (son +Z) contre la paume,
    -- largeur en travers ; le bas dépasse un peu sous les doigts, qui
    -- l'entourent. (Tenu « en barre », bout vers l'avant, on ne voyait de face
    -- qu'une bande blanche avec les filtres.) Axes du paquet vérifiés en jeu :
    -- Y = grand axe (4,9 u), X = largeur (3,3 u), Z = épaisseur (1,1 u).
    -- 13/11 (sa photo de référence) : bras ballant, paquet tenu par le bout
    -- des doigts, de biais devant la cuisse, étiquette vers l'avant. Face
    -- étiquette (+Z paquet) vers l'avant de la main (-Z main, côté index),
    -- haut du paquet (Y) vers le haut et l'extérieur, pour que l'étiquette se
    -- lise à l'endroit (vu en jeu : dans l'autre sens, JUNO était à l'envers).
    -- 13/11 (2e passe sur la photo) : le dos du paquet est CALÉ dans la paume
    -- (étiquette +Z paquet = côté opposé à la paume, -Y main), de biais : haut
    -- vers le poignet et côté index ; les doigts se referment par-dessus sa
    -- face avant. La main est tournée paume vers l'avant (pose de repos).
    local repos = Matrix({
        { -0.5, -0.87, 0, 3.83 },
        { 0, 0, -1, -1.25 },
        { 0.87, -0.5, 0, -0.27 },
        { 0, 0, 0, 1 },
    })

    local ancien = rel.paquet[41]
    if ancien then
        local inv = ancien:GetInverseTR()
        local base = { paquet = repos, sortie = paquet }
        for nom, M in pairs(base) do
            local versPaquet = M * inv
            for b, m in pairs(rel[nom] or {}) do rel[nom][b] = versPaquet * m end

            -- Le paquet du modèle de vue mesure 4,9 u (≈ 12 cm) : ramené à
            -- ≈ 8,5 cm (×0,7) autour de son centre.
            local centre = M * Vector(0, 0.26, 0)
            local S = Matrix()
            S:Translate(centre)
            S:Scale(Vector(ECHELLE_PAQUET, ECHELLE_PAQUET, ECHELLE_PAQUET))
            S:Translate(-centre)
            for b, m in pairs(rel[nom] or {}) do rel[nom][b] = S * m end
        end
    end
    REL = rel
    return REL
end

BC.RelAccessoires = Relatifs

-- store : table de l'arme (garde le modèle client) ; objet : "paquet" | "briquet" | nil.
function BC.DessinerAccessoire(ply, store, objet, mats)
    if not objet then return end
    local rel = Relatifs()
    if not rel or not rel[objet] then return end

    local h = ply:LookupBone("ValveBiped.Bip01_R_Hand")
    local mh = h and ply:GetBoneMatrix(h)
    if not mh then return end

    local mdl = store.Accessoire
    if not IsValid(mdl) then
        mdl = ClientsideModel(MODELE, RENDERGROUP_OPAQUE)
        if not IsValid(mdl) then return end
        mdl:SetNoDraw(true)
        mdl:AddCallback("BuildBonePositions", function(e)
            local main, r = e.LBDH_Main, e.LBDH_Rel
            if not (main and r) then return end
            for i = 0, e:GetBoneCount() - 1 do
                local m = r[i] and (main * r[i]) or NUL
                e:SetBoneMatrix(i, m)
            end
        end)
        store.Accessoire = mdl
    end

    if mats then
        for i, m in pairs(mats) do mdl:SetSubMaterial(i, m) end
    end

    mdl.LBDH_Main = mh
    mdl.LBDH_Rel = rel[objet]
    mdl:SetPos(mh:GetTranslation())
    mdl:InvalidateBoneCache()
    mdl:SetupBones()
    mdl:DrawModel()
    return mdl
end

function BC.RetirerAccessoire(store)
    if IsValid(store.Accessoire) then store.Accessoire:Remove() end
    store.Accessoire = nil
end


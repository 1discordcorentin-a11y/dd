-- oink.industries
-- lua source: addons/ark_pilosite/lua/ark_pilosite/cl_pilosite.lua
-- LE DESSIN DE LA PILOSITE.
--
-- Un modele a part, fusionne a l'os de la tete, JAMAIS dessine par le moteur :
-- il est dessine a la main juste apres la tete (ARK_DrawCharacterHead dans le
-- monde, ARK_DessinerCheveux dans les apercus). Deux raisons :
--  * la barbe de trois jours est translucide, elle doit passer APRES la peau ;
--  * tout ce qui cache la tete (mort, mode staff, invisibilite, /hidehead,
--    premiere personne) cache la barbe, sans avoir a la connaitre.
--
-- Le modele porte les formes de bouche, de nez et de machoire de la tete, sous
-- les memes noms : la barbe suit le visage choisi, et la bouche qui parle.
if SERVER then return end

local P = ARK_PILOSITE
if not P then return end

local MODELE    = P.MODELE
local TEX_MECHE = "slayn/arkaia/arkaia_pilosite/arkaia_pilosite"
local TEX_OMBRE = "slayn/arkaia/arkaia_pilosite/arkaia_pilosite_ombre"
local RAMPE     = "arkaia/slayn/553/lightwarptexture2"
local LOIN2     = 3000 * 3000     -- au-dela, la barbe ne fait plus un pixel
local PROCHE2   = 600 * 600       -- au-dela, le niveau sans formes (la tete fait ~10 px)
local VERIF     = 0.5

-- Les formes que le jeu anime sur la tete, recopiees a chaque dessin. Une
-- forme nouvelle qui bouge en jeu s'ajoute ici (et doit exister dans le modele).
P.Animees = P.Animees or { "jaw_drop" }

local ENT      = FindMetaTable("Entity")
local GetTable = ENT.GetTable
local cv       = GetConVar("ark_pilosite")

include("ark_pilosite/cl_pilosite_masques.lua")

-- Bouche couverte (tenue a masque, masque, accessoire) : pas de pilosite, elle
-- traverserait le tissu. Relu toutes les VERIF secondes par tete, jamais par image.
local bas = {}
local function Bas(s)
    local r = bas[s]
    if not r then
        r = string.lower(s)
        bas[s] = r
    end
    return r
end

local function Couvert(porteur)
    local C = P.COUVRE
    if not C then return false end
    local mdl = porteur:GetModel()
    if mdl then
        mdl = Bas(mdl)
        if C.tenues[mdl] then return true end
        local o = C.options[mdl]
        if o then
            for bg, choix in pairs(o) do
                if choix[porteur:GetBodygroup(bg)] then return true end
            end
        end
    end
    if not porteur:IsPlayer() then return false end
    local mq = porteur:GetNWString("ArkMaskModel", "")
    if mq ~= "" and C.masques[Bas(mq)] then return true end
    -- les accessoires que le joueur montre (ceux d'un autre s'il usurpe son apparence)
    local pt  = GetTable(porteur)
    local sid = pt and (pt._ArkAccLastSteamId or pt._ArkAccessorySID)
    local acc = sid and ArkAccessories and ArkAccessories.tModels and ArkAccessories.tModels[sid]
    if acc then
        for m in pairs(acc) do
            if isstring(m) and C.accessoires[Bas(m)] then return true end
        end
    end
    return false
end
P.Couvert = Couvert

-- Le contenu peut arriver apres le code : sans le modele, pas de barbe, et on
-- regarde de nouveau toutes les dix secondes.
local present, prochain = false, 0
local function Present(now)
    if present then return true end
    if now < prochain then return false end
    prochain = now + 10
    present = file.Exists(MODELE, "GAME") and file.Exists("materials/" .. TEX_MECHE .. ".vtf", "GAME")
    return present
end

-- L'ecran du createur ne propose la barbe que si elle peut s'afficher.
function P.Disponible()
    return cv:GetBool() and Present(RealTime())
end

-- Le second modele (les coupes du 12/12), arrive par le meme article.
local present2, prochain2 = false, 0
local function Present2(now)
    if present2 then return true end
    if now < prochain2 then return false end
    prochain2 = now + 10
    present2 = file.Exists(P.MODELE2, "GAME")
    return present2
end

-- Les choix d'une zone que le createur peut proposer : sans le second modele,
-- ceux du premier seulement (jamais une coupe qui ne s'afficherait pas).
function P.NbChoix(z)
    if Present2(RealTime()) then return #z.choix end
    return z.n1 or #z.choix
end

-- Sur un joueur, la barbe est un enfant comme un autre : plusieurs techniques
-- cachent puis rallument tous ses enfants. Rallumee, elle serait dessinee une
-- seconde fois par le moteur, meme tete cachee. Ceci l'en empeche.
local function Rien() end

-- DEUX MODELES (12/12/2026, sh_ark_pilosite.lua) : une tete porte au plus deux
-- barbes, une par modele, chacune creee seulement quand un choix y tombe. Une
-- cle d'avant le 12/12 ne touche que le premier : rien ne change pour elle. Les
-- champs du premier gardent leurs noms (l'inventaire lit _ArkPil).
local vivantes = P.Vivantes or setmetatable({}, { __mode = "k" })
P.Vivantes = vivantes
local vivantes2 = P.Vivantes2 or setmetatable({}, { __mode = "k" })
P.Vivantes2 = vivantes2
local SLOTS = {
    { modele = MODELE, vivantes = vivantes, rappel = "ArkPilosite", ids = {},
      e = "_ArkPil", cle = "_ArkPilCle", teinte = "_ArkPilTeinte", parent = "_ArkPilParent", lod = "_ArkPilLod",
      liste = "_ArkPilListe", pose = "_ArkPilPose", vives = "_ArkPilVives" },
    { modele = P.MODELE2, vivantes = vivantes2, rappel = "ArkPilosite2", ids = {}, second = true,
      e = "_ArkPil2", cle = "_ArkPilCle2", teinte = "_ArkPilTeinte2", parent = "_ArkPilParent2", lod = "_ArkPilLod2",
      liste = "_ArkPilListe2", pose = "_ArkPilPose2", vives = "_ArkPilVives2" },
}

-- Registre a cles faibles : une tete detruite par le moteur ne previent pas
-- toujours, la barbe ne doit pas lui survivre.
timer.Create("ArkPilosite_Orphelines", 5, 0, function()
    for _, reg in ipairs({ vivantes, vivantes2 }) do
        for tete, e in pairs(reg) do
            if not IsValid(tete) then
                if IsValid(e) then e:Remove() end
                reg[tete] = nil
            end
        end
    end
end)

local function Retirer1(tete, ht, K)
    if IsValid(ht[K.e]) then ht[K.e]:Remove() end
    ht[K.e], ht[K.cle], ht[K.teinte] = nil, nil, nil
    K.vivantes[tete] = nil
end
local function Retirer(tete, ht)
    Retirer1(tete, ht, SLOTS[1])
    Retirer1(tete, ht, SLOTS[2])
end

-- Le bodygroup d'une zone dans un modele : le choix tel quel dans le premier
-- (jusqu'a n1), choix - n1 dans le second ; 0 = rien dans ce modele.
local function Valeur(z, c, second)
    local n1 = z.n1 or #z.choix
    if second then return c > n1 and c - n1 or 0 end
    return c <= n1 and c or 0
end
local function Besoin(d, second)
    for _, z in ipairs(P.ZONES) do
        if Valeur(z, d.choix[z.cle], second) > 0 then return true end
    end
    return false
end

-- nom de forme -> index dans un modele de barbe. Un rate n'est pas retenu : les
-- formes d'une entite neuve ne sont pas lisibles tout de suite.
local function Index(K, e, nom)
    local id = K.ids[nom]
    if id == nil then
        id = e:GetFlexIDByName(nom)
        if id then K.ids[nom] = id end
    end
    return id
end

local ombres = {}
local function MateriauOmbre(r, g, b, densite)
    -- seize pas par couleur : quelques materiaux en tout, pas un par joueur
    r, g, b = math.floor(r / 16), math.floor(g / 16), math.floor(b / 16)
    local nom = "ArkPilOmbre_" .. r .. "_" .. g .. "_" .. b .. "_" .. densite
    if not ombres[nom] then
        -- un materiau cree ne charge pas sa texture : elle vient du .vmt du modele
        local ref = Material(TEX_OMBRE)
        local tex = ref and not ref:IsError() and ref:GetTexture("$basetexture")
        if not tex or tex:IsError() then return TEX_OMBRE end
        local m = CreateMaterial(nom, "VertexLitGeneric", {
            ["$basetexture"]      = TEX_OMBRE,
            ["$lightwarptexture"] = RAMPE,
            ["$halflambert"]      = "1",
            ["$translucent"]      = "1",
            ["$color2"]           = "[1 1 1]",
            ["$alpha"]            = tostring(0.25 + 0.75 * densite / P.CRANS),
        })
        m:SetTexture("$basetexture", tex)
        -- plus sombre et un peu plus froide que les poils : une ombre de rasage
        local function ton(v, froid) return 0.55 * math.min(1, (v * 16 + 8) / 255) + 0.02 * froid end
        m:SetVector("$color2", Vector(ton(r, 1), ton(g, 1.15), ton(b, 1.6)))
        ombres[nom] = true
    end
    return "!" .. nom
end

local function Teindre(e, ht, d, K)
    local r, g, b
    if d.teinte then
        r, g, b = d.teinte[1], d.teinte[2], d.teinte[3]
    else
        local v = ht._ArkSourcilsTeinte
        if v then
            r, g, b = math.floor(v.x * 255 + 0.5), math.floor(v.y * 255 + 0.5), math.floor(v.z * 255 + 0.5)
        else
            r, g, b = 41, 31, 26
        end
    end
    local marque = r * 65536 + g * 256 + b
    if ht[K.teinte] == marque and ht[K.cle] == d.cle then return end
    ht[K.teinte] = marque
    if ARK_PoserTeinte then
        ARK_PoserTeinte(e, 0, string.format("%.4f,%.4f,%.4f", r / 255, g / 255, b / 255), false, TEX_MECHE)
    end
    -- la barbe de trois jours n'est que dans le premier modele
    if not K.second and d.choix.ombre > 0 then e:SetSubMaterial(1, MateriauOmbre(r, g, b, d.longueur.ombre)) end
end

local function Monter(tete, ht, K, d, flexes)
    local e = ht[K.e]
    if not IsValid(e) then
        e = ClientsideModel(K.modele, RENDERGROUP_OPAQUE)
        if not IsValid(e) then return end
        e:SetNoDraw(true)
        ht[K.e], ht[K.cle], ht[K.teinte], ht[K.parent], ht[K.lod] = e, nil, nil, nil, nil
        K.vivantes[tete] = e
        local reg = K.vivantes
        tete:CallOnRemove(K.rappel, function(t)
            local x = reg[t]
            if IsValid(x) then x:Remove() end
            reg[t] = nil
        end)
    end

    Teindre(e, ht, d, K)
    if ht[K.cle] ~= d.cle then
        for _, z in ipairs(P.ZONES) do
            local bg = e:FindBodygroupByName(z.cle)
            if bg and bg >= 0 then e:SetBodygroup(bg, Valeur(z, d.choix[z.cle], K.second)) end
        end
        ht[K.cle] = d.cle
    end

    -- Les poids a reposer a chaque dessin : index, poids, index, poids...
    local liste, n = ht[K.liste] or {}, 0
    for nom, poids in pairs(flexes) do
        if isnumber(poids) and poids > 0 and not P.EstCle(nom) then
            local id = Index(K, e, nom)
            if id then
                liste[n + 1], liste[n + 2] = id, poids
                n = n + 2
            end
        end
    end
    -- La barbe suit l'echelle des formes de la tete (Placer) : la longueur
    -- choisie est divisee d'autant pour rester celle du createur.
    local echelle = math.max(tete:GetFlexScale() or 1, 0.01)
    for _, z in ipairs(P.ZONES) do
        if z.cle ~= "ombre" and Valeur(z, d.choix[z.cle], K.second) > 0 then
            local id = Index(K, e, "longueur_" .. z.cle)
            if id then
                liste[n + 1], liste[n + 2] = id, d.longueur[z.cle] / P.CRANS / echelle
                n = n + 2
            end
        end
    end
    for i = n + 1, #liste do liste[i] = nil end
    ht[K.liste] = liste

    -- Une forme du visage precedent resterait en place : remise a zero une
    -- fois, quand la table des formes change.
    if ht[K.pose] ~= flexes then
        ht[K.pose] = flexes
        for i = 0, e:GetFlexNum() - 1 do e:SetFlexWeight(i, 0) end
    end

    -- Les formes animees : index sur la tete, index sur la barbe.
    local vives, k = ht[K.vives] or {}, 0
    for _, nom in ipairs(P.Animees) do
        local a, b = tete:GetFlexIDByName(nom), Index(K, e, nom)
        if a and b then
            vives[k + 1], vives[k + 2] = a, b
            k = k + 2
        end
    end
    for i = k + 1, #vives do vives[i] = nil end
    ht[K.vives] = vives
end

local function Relire(tete, ht, flexes, now)
    ht._ArkPilSource = flexes
    ht._ArkPilVerif  = now + VERIF
    local d = P.Trouver(flexes)
    if not d or not Present(now) then
        if ht._ArkPil or ht._ArkPil2 then Retirer(tete, ht) end
        return
    end
    for k = 1, 2 do
        local K = SLOTS[k]
        if Besoin(d, K.second) and (not K.second or Present2(now)) then
            Monter(tete, ht, K, d, flexes)
        elseif ht[K.e] then
            Retirer1(tete, ht, K)
        end
    end
end

-- Une barbe prete : le porteur, la place, le niveau de detail, les formes.
local function Placer(tete, ht, K, e, porteur, lod, apercu)
    if ht[K.parent] ~= porteur or e:GetParent() ~= porteur then
        e:SetParent(porteur)
        e:AddEffects(EF_BONEMERGE)
        e.RenderOverride = porteur:IsPlayer() and Rien or nil
        ht[K.parent] = porteur
    end
    if porteur == tete then
        e:SetPos(tete:GetPos())
        e:SetAngles(tete:GetAngles())
        e:SetModelScale(tete:GetModelScale(), 0)
    end
    -- Meme echelle des formes que la tete (1.08) : sinon la barbe, posee sur
    -- les memes formes du visage, decolle ou rentre dans la peau.
    local fs = tete:GetFlexScale()
    if e._ArkFs ~= fs then
        e:SetFlexScale(fs)
        e._ArkFs = fs
    end

    -- Loin : le niveau du modele sans formes (barbe a mi-longueur, ni visage
    -- ni bouche suivis), que le moteur dessine sans calcul au processeur.
    -- Pres, les formes : 40 barbes proches coutent ~7 ms par image (banc du 10/12).
    if ht[K.lod] ~= lod then
        e:SetLOD(lod)
        ht[K.lod] = lod
    end
    if lod == 0 then
        local liste = ht[K.liste]
        if liste then
            for i = 1, #liste, 2 do e:SetFlexWeight(liste[i], liste[i + 1]) end
        end
        local vives = ht[K.vives]
        if vives then
            for i = 1, #vives, 2 do e:SetFlexWeight(vives[i + 1], tete:GetFlexWeight(vives[i])) end
        end
    end
    if apercu then e:SetupBones() end
end

-- Les barbes de cette tete, pretes a etre dessinees (jusqu'a deux valeurs, la
-- premiere jamais nil quand il y en a une), ou nil. apercu : la tete est
-- dessinee a la main dans un panneau, ou la fusion des os n'est pas mise a jour
-- seule.
function P.Preparer(tete, apercu)
    if not cv:GetBool() then return end
    local ht = GetTable(tete)
    if not ht then return end
    local flexes = ht.ARK_Flexes
    if not flexes then
        if ht._ArkPil or ht._ArkPil2 then Retirer(tete, ht) end
        return
    end
    local now = RealTime()
    if ht._ArkPilSource ~= flexes or now >= (ht._ArkPilVerif or 0) then Relire(tete, ht, flexes, now) end

    local e, e2 = ht._ArkPil, ht._ArkPil2
    if e and not IsValid(e) then ht._ArkPil, e = nil, nil end
    if e2 and not IsValid(e2) then ht._ArkPil2, e2 = nil, nil end
    if not e and not e2 then return end
    local d2 = apercu and 0 or EyePos():DistToSqr(tete:GetPos())
    if d2 > LOIN2 then return end

    -- Le meme porteur que la tete, y compris quand un double du combat la
    -- reprend sur son propre corps.
    local porteur = tete:GetParent()
    if not IsValid(porteur) then porteur = tete end

    if now >= (ht._ArkPilCouvVerif or 0) or ht._ArkPilCouvPorteur ~= porteur then
        ht._ArkPilCouvVerif, ht._ArkPilCouvPorteur = now + VERIF, porteur
        ht._ArkPilCouvert = Couvert(porteur)
    end
    if ht._ArkPilCouvert then return end
    local lod = d2 > PROCHE2 and 1 or 0
    if e then Placer(tete, ht, SLOTS[1], e, porteur, lod, apercu) end
    if e2 then Placer(tete, ht, SLOTS[2], e2, porteur, lod, apercu) end
    if e then return e, e2 end
    return e2
end

local function Dessin(e)
    local garde = e.RenderOverride
    if garde then
        e.RenderOverride = nil
        e:DrawModel()
        e.RenderOverride = garde
    else
        e:DrawModel()
    end
end

-- A appeler juste apres le DrawModel de la tete.
function P.Dessiner(tete, apercu)
    local e, e2 = P.Preparer(tete, apercu)
    if e then Dessin(e) end
    if e2 then Dessin(e2) end
end

-- Les tetes que le MOTEUR dessine (clones) : elles n'ont personne pour dessiner
-- la barbe derriere elles. Appele par ARK_HabillerTete. Une tete sans pilosite,
-- cachee (apercu) ou qui a deja son propre dessin n'est pas touchee.
local function DessinTete(self, flags)
    self:DrawModel(flags)
    P.Dessiner(self, self:GetNoDraw())
end
function P.Suivre(tete, flexes)
    if tete.RenderOverride or tete:GetNoDraw() or not P.Trouver(flexes) then return end
    tete.RenderOverride = DessinTete
    tete.ArkPilositeSeule = true      -- ARK_DessinerCheveux ne la redessine pas
end


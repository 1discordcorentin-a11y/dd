-- oink.industries
-- lua source: addons/ark_characters/lua/ark_characters/sh_visages_graves.lua
-- VISAGES GRAVÉS (17/12/2026, FPS en foule).
--
-- À chaque image, le jeu recalcule les 10 700 points du visage de chaque joueur dessiné pour lui donner sa bouche, ses yeux,
-- son nez et ses sourcils. Mesuré en jeu : environ 6 ms par image pour 50 joueurs à l'écran, multicœur allumé. Les têtes head_01
-- et head_02 portent donc aussi chaque forme déjà faite, dans des groupes à part. Ici on montre les morceaux choisis par le joueur
-- à la place du visage calculé. Même visage : 0,1 unité d'écart au plus pour les trois quarts des personnages.
--
-- Le visage calculé revient à l'image même dès que :
--   * le visage bouge (clignement, voix, yeux tenus fermés par une technique) ;
--   * sa fiche change, ou porte une forme qui n'est pas gravée, deux formes sur une zone, une forme à moitié ;
--   * il porte un visage complet (ark_face_presets), ou une technique a changé le groupe « Head » ;
--   * il est près de la caméra (zoom compris) ;
--   * ses fichiers n'ont pas les morceaux (article Workshop pas encore reçu).
--
-- Les groupes ne sont changés que LE TEMPS DU DESSIN, puis remis : clones, corps, aperçus et menus, qui recopient les groupes d'une
-- tête, voient toujours ceux d'avant.
--
-- Interrupteur : ark_visages_graves (serveur, 0 par défaut, jamais archivé). Pour essayer chez un seul joueur : ARK_GRAVE.Force = true.
-- Générateur et contrôles : Optimisation_Serveur\outils\tetes_gravees.py, mesures\2026-12-17\PLAN_VISAGES_GRAVES.md.

local cv = CreateConVar("ark_visages_graves", "0", FCVAR_REPLICATED, "Visages des joueurs dessinés sans calcul (0 = comme avant)", 0, 1)
if SERVER then return end

ARK_GRAVE = ARK_GRAVE or {}
local G = ARK_GRAVE

local ZONES = { "ArkYeux", "ArkBouche", "ArkNez", "ArkSourcils" }
local REPOS = 1                 -- 0 = rien, 1 = zone sans forme, 2 et plus = une forme
-- Réglages qui existent dans la fiche mais ne déplacent aucun point des têtes.
local SANS_EFFET = { eyebrows_w_original02 = true, nose_m_jiraiya = true, basic_blink = true, jaw_drop = true }
local PRES = 160                -- unités, pour un champ de vision de 75 degrés
local TAN75 = math.tan(math.rad(37.5))

local actif = false
local function Relire()
    if G.Force ~= nil then actif = G.Force == true else actif = cv:GetBool() end
end
Relire()
timer.Create("ARK_VisagesGraves", 1, 0, Relire)

-- Ce qu'un modèle de tête propose, lu une fois. false = pas de morceaux gravés.
local MODELES = {}
local function Lire(head, model)
    local d = false
    local tete, reste = head:FindBodygroupByName("Head"), head:FindBodygroupByName("ArkReste")
    if tete and reste and tete >= 0 and reste > 0 then
        local parId = {}
        for _, b in ipairs(head:GetBodyGroups() or {}) do parId[b.id] = b end
        -- Modèle incomplet : sans sa partie fixe, le visage serait troué.
        local br = parId[reste]
        if not br or br.num < 2 then MODELES[model] = false return false end
        local bt = parId[tete]
        local vide = bt and bt.num - 1
        if bt and string.find(string.lower(bt.submodels[vide] or ""), "arkvide", 1, true) then
            d = { tete = tete, vide = vide, reste = reste, zones = {}, formes = {} }
            for z, nom in ipairs(ZONES) do
                local id = head:FindBodygroupByName(nom)
                local b = id and parId[id]
                if not b or b.num < 2 then d = false break end
                d.zones[z] = id
                for i, sous in pairs(b.submodels) do
                    if i > REPOS then d.formes[string.lower((string.gsub(sous, "%.smd$", "")))] = { z, i } end
                end
            end
        end
    end
    MODELES[model] = d
    return d
end

-- Les quatre morceaux d'une fiche. c.ok = false : ce visage reste calculé.
local function Choisir(c, flexes, d)
    c.ok = false
    c[1], c[2], c[3], c[4] = REPOS, REPOS, REPOS, REPOS
    for nom, poids in pairs(flexes or {}) do
        if not isnumber(poids) then return end
        -- La clé d'un visage complet (arkaia_face_...) n'est pas une forme gravée : elle garde aussi le visage calculé.
        if poids ~= 0 and not SANS_EFFET[nom] and not (ARK_PILOSITE and ARK_PILOSITE.EstCle(nom)) then
            local f = d.formes[nom]
            if not f or poids ~= 1 or c[f[1]] ~= REPOS then return end
            c[f[1]] = f[2]
        end
    end
    c.ok = true
end

-- Distance à la caméra de la vue en cours, agrandie ou réduite par le zoom (lu une fois par image).
local image, zoom = -1, 1
local function Pres(head, f)
    if f ~= image then
        image = f
        -- fov_unscaled : le champ réglé par le joueur. v.fov grandit avec la largeur de l'écran, la taille du visage non.
        local v = render.GetViewSetup()
        local champ = v and (v.fov_unscaled or v.fov)
        zoom = champ and math.tan(math.rad(champ) * 0.5) / TAN75 or 1
    end
    local r = PRES / math.max(zoom, 0.01)
    return EyePos():DistToSqr(head:GetPos()) < r * r
end

local function Remettre(head, d, ht)
    head:SetBodygroup(d.tete, 0)
    head:SetBodygroup(d.reste, 0)
    local z = d.zones
    head:SetBodygroup(z[1], 0)
    head:SetBodygroup(z[2], 0)
    head:SetBodygroup(z[3], 0)
    head:SetBodygroup(z[4], 0)
    ht._ArkGravePose = nil
end

local graves, calcules = 0, 0
-- À la place de head:DrawModel(), une fois les réglages du visage posés. ht = table de la tête.
function G.Dessiner(head, ht)
    if ht and ht._ArkGravePose then                           -- un dessin interrompu par une erreur, même si on a éteint depuis
        local a = MODELES[ht._ArkStaticFlexModel]
        if a then Remettre(head, a, ht) else ht._ArkGravePose = nil end
    end
    local model = actif and ht and ht._ArkStaticFlexModel
    local d = model and MODELES[model]
    if d == nil and model then d = Lire(head, model) end
    if not d then head:DrawModel() return end

    local c, check = ht._ArkGrave, ht._ArkStaticFlexCheck
    if not c then c = {} ht._ArkGrave = c end
    -- La fiche est relue quand cl_characters_ui refait sa liste : tout de suite si elle change, sinon 4 fois par seconde.
    if c.vu ~= check or c.modele ~= model then
        c.vu, c.modele = check, model
        Choisir(c, ht.ARK_Flexes, d)
    end

    local f = FrameNumber()
    -- Tête translucide : on voit l'intérieur, et l'ordre de dessin des morceaux y change les dents. Elle garde le visage calculé.
    if not c.ok or f - (ht._ArkVisageBouge or -9) <= 2 or head:GetBodygroup(d.tete) ~= 0 or Pres(head, f)
        or head:GetRenderMode() ~= 0 or render.GetBlend() < 1 then
        calcules = calcules + 1
        head:DrawModel()
        return
    end
    graves = graves + 1
    ht._ArkGravePose = true
    local z = d.zones
    head:SetBodygroup(d.tete, d.vide)
    head:SetBodygroup(d.reste, 1)
    head:SetBodygroup(z[1], c[1])
    head:SetBodygroup(z[2], c[2])
    head:SetBodygroup(z[3], c[3])
    head:SetBodygroup(z[4], c[4])
    head:DrawModel()
    Remettre(head, d, ht)
end

-- Pour les essais : visages gravés et calculés dessinés depuis le dernier appel.
function G.Compte()
    local a, b = graves, calcules
    graves, calcules = 0, 0
    return a, b
end


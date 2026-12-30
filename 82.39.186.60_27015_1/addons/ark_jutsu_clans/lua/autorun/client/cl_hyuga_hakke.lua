-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/autorun/client/cl_hyuga_hakke.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- ═══════════════════════════════════════════════════════════════
--  LA SALLE DU HAKKE — ce que voient les deux combattants
-- ═══════════════════════════════════════════════════════════════
--
-- Le serveur (hyuga_hakke_salle.lua) previent les deux joueurs a l'ouverture
-- et a la fermeture. Entre les deux, le monde s'eteint en fondu : il ne reste
-- que le noir, un halo de chakra, le cercle du Hakke au sol et les deux corps,
-- eclaires d'une lumiere froide. Chaque palier (2, 4, 8... 64 ou 128 poings)
-- fait partir une onde au sol et s'affiche au centre de l'ecran.
--
-- LA SALLE SE DESSINE DANS LE RENDU DU MONDE, pas dans le HUD : masquer le HUD
-- ne la fait pas tomber, et le HUD (vie, chiffres de degats) reste au-dessus.
--
-- AUCUN COUT HORS PRISE : les crochets de dessin n'existent que pendant la
-- salle. Rien n'est alloue par image (couleurs, vecteurs, matrice reutilises ;
-- les textes des paliers sont prets d'avance).
--
-- ELLE SE FERME SEULE : au-dela de sa duree annoncee (message de fin perdu),
-- ou si le partenaire disparait.
--
-- LES JOUEURS EN ENTIER. La tete et la coiffure sont des modeles a part
-- (ark_characters), dessines par le moteur AVANT le voile noir : redessiner le
-- seul corps donnait des combattants sans tete (vu en jeu le 09/10). Corps,
-- tete, coiffure et arme sont redessines, comme la radiographie du Byakugan.
--
-- DEHORS, ON NE LES VOIT PAS. Le serveur coupe leur transmission, mais le
-- moteur la force si un enfant reste transmis. Chaque client recoit donc l'etat
-- des salles (« ARK_Hakke_Isoles ») et masque lui-meme ceux qui ne sont pas dans
-- la sienne : corps, tete, coiffure, arme et nom. Tout se fait des deux cotes :
-- les combattants ne voient pas non plus le reste du serveur.

local NET = "ARK_Hakke_Salle"
local NET_ISOLES = "ARK_Hakke_Isoles"

local FONDU_ENTREE = 0.35
local FONDU_SORTIE = 0.7
local RAB = 3                 -- secondes de grace apres la duree annoncee
local ONDE = 0.6              -- duree d'une onde au sol
local POP = 0.22              -- le chiffre grossit puis se pose

local PARTICULE_SOL = "arkaia_hyuga_floor_particle_ground"
local MAT_HALO = Material("sprites/light_glow02_add")
local MAT_ONDE = Material("effects/select_ring")

local HAUT = Vector(0, 0, 1)
local POS_HALO = Vector()
local POS_ONDE = Vector()
local COL_HALO = Color(80, 140, 255, 0)
local COL_ONDE = Color(170, 215, 255, 0)
local COL_CHIFFRE = Color(235, 245, 255, 255)
local COL_OMBRE = Color(0, 0, 0, 255)
local COL_TITRE = Color(140, 195, 255, 255)
local MATRICE = Matrix()
local V_DEPLACE = Vector()
local V_ECHELLE = Vector(1, 1, 1)

-- « 2 », « 4 »... « 128 » : un texte par palier, prepare une fois.
local PALIERS = {}
for k = 1, 7 do PALIERS[k] = tostring(bit.lshift(1, k)) end
local TITRES = { [64] = "POINGS DU HAKKE", [128] = "POINGS DU HAKKE" }

-- La salle en cours, ou nil.
local S

local function Ecran(v) return math.max(1, math.floor(v * ScrH() / 1080)) end

local function Alpha(s, now)
    local a = (now - s.ouverte) / FONDU_ENTREE
    if s.sortie then
        local b = 1 - (now - s.sortie) / FONDU_SORTIE
        if b < a then a = b end
    end
    if a < 0 then return 0 end
    if a > 1 then return 1 end
    return a
end

--- Le palier atteint : 0 avant le premier coup, puis 1..6 (64) ou 1..7 (128),
--- au prorata des coups deja portes.
local function Palier(s, now)
    local faits = math.floor((now - s.debut) / s.intervalle)
    if faits <= 0 then return 0 end
    if faits > s.coups then faits = s.coups end
    return math.ceil(faits / s.coups * s.paliers)
end

--- Une lumiere froide venue d'en haut, et le reflet bleu du cercle par en
--- dessous. Reposee avant chaque corps : les accessoires (PostPlayerDraw)
--- peuvent la remettre a zero en se dessinant.
local function Lumiere(a)
    render.SuppressEngineLighting(true)
    render.ResetModelLighting(0.07, 0.09, 0.15)
    render.SetModelLighting(BOX_TOP, 1.0, 1.02, 1.08)
    render.SetModelLighting(BOX_BOTTOM, 0.12, 0.28, 0.62)
    render.SetModelLighting(BOX_FRONT, 0.32, 0.40, 0.62)
    render.SetModelLighting(BOX_BACK, 0.22, 0.30, 0.52)
    render.SetModelLighting(BOX_LEFT, 0.26, 0.34, 0.56)
    render.SetModelLighting(BOX_RIGHT, 0.26, 0.34, 0.56)
    render.SetBlend(a)
end

--- Un joueur en entier : le corps (ses crochets posent tenue, peau,
--- accessoires), puis ce que le moteur dessine a part : la tete, la coiffure
--- et l'arme. La lumiere est reposee avant chaque piece.
local function DessinerCorps(p, a)
    if not IsValid(p) or p:IsDormant() or not p:Alive() then return end
    Lumiere(a)
    p:DrawModel()
    local tete = p.ARKHead
    if IsValid(tete) and not tete:GetNoDraw() then
        Lumiere(a)
        local rendu = tete.RenderOverride
        if rendu then rendu(tete, STUDIO_RENDER) else tete:DrawModel() end
        local poil = tete.ArkCheveux
        if IsValid(poil) and not poil:GetNoDraw() then
            Lumiere(a)
            rendu = poil.RenderOverride
            if rendu then rendu(poil, STUDIO_RENDER) else poil:DrawModel() end
        end
    end
    local w = p:GetActiveWeapon()
    if IsValid(w) and not w:GetNoDraw() then
        Lumiere(a)
        if w.DrawWorldModel then w:DrawWorldModel(STUDIO_RENDER) else w:DrawModel() end
    end
end

local function Dessiner3D(bDepth, bSkybox, b3DSky)
    if bDepth or bSkybox or b3DSky then return end
    local s = S
    if not s then return end
    local now = CurTime()
    local a = Alpha(s, now)
    if a <= 0 then return end

    -- 1. Le monde s'eteint.
    cam.Start2D()
    surface.SetDrawColor(0, 0, 0, 255 * a)
    surface.DrawRect(0, 0, ScrW(), ScrH())
    cam.End2D()
    render.ClearDepth()

    -- 2. Le halo de chakra derriere les deux corps.
    render.SetMaterial(MAT_HALO)
    COL_HALO.a = 70 * a
    render.DrawSprite(POS_HALO, 560, 560, COL_HALO)

    -- 3. L'onde du dernier palier, qui court sur le sol.
    local t = now - s.onde
    if t >= 0 and t < ONDE then
        local f = t / ONDE
        local r = 60 + 360 * f
        COL_ONDE.a = 210 * (1 - f) * a
        render.SetMaterial(MAT_ONDE)
        render.DrawQuadEasy(POS_ONDE, HAUT, r, r, COL_ONDE, 0)
    end

    -- 4. Le cercle du Hakke.
    if s.sol and s.sol:IsValid() then s.sol:Render() end

    -- 5. Les deux corps, dans leur lumiere.
    DessinerCorps(s.partenaire, a)
    local moi = LocalPlayer()
    if IsValid(moi) and moi:ShouldDrawLocalPlayer() then DessinerCorps(moi, a) end
    render.SetBlend(1)
    render.SuppressEngineLighting(false)
end

local function DessinerHUD()
    local s = S
    if not s or s.palier <= 0 then return end
    local now = CurTime()
    local a = Alpha(s, now)
    if a <= 0 then return end

    local cx, cy = ScrW() * 0.5, ScrH() * 0.70
    local t = (now - s.pop) / POP
    local echelle = 1
    if t < 1 then echelle = 1 + 0.7 * (1 - t) * (1 - t) end

    V_DEPLACE:SetUnpacked(cx, cy, 0)
    V_ECHELLE:SetUnpacked(echelle, echelle, 1)
    MATRICE:Identity()
    MATRICE:Translate(V_DEPLACE)
    MATRICE:Scale(V_ECHELLE)

    local txt = PALIERS[s.palier]
    cam.PushModelMatrix(MATRICE, true)
    COL_OMBRE.a = 190 * a
    draw.SimpleText(txt, "ArkUI_NumBig", 3, 3, COL_OMBRE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    COL_CHIFFRE.a = 255 * a
    draw.SimpleText(txt, "ArkUI_NumBig", 0, 0, COL_CHIFFRE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    cam.PopModelMatrix()

    COL_TITRE.a = 220 * a
    draw.SimpleText(s.titre, "ArkUI_Small", cx, cy + Ecran(36), COL_TITRE, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
end

local Fermer

local function Veiller()
    local s = S
    if not s then return end
    local now = CurTime()
    if not s.sortie and (now > s.limite or not IsValid(s.partenaire)) then
        s.sortie = now
    end
    if s.sortie and now - s.sortie >= FONDU_SORTIE then
        Fermer()
        return
    end
    local k = Palier(s, now)
    if k ~= s.palier then
        s.palier = k
        s.pop = now
        s.onde = now
    end
end

Fermer = function()
    local s = S
    S = nil
    if s and s.sol and s.sol:IsValid() then s.sol:StopEmissionAndDestroyImmediately() end
    hook.Remove("PostDrawTranslucentRenderables", "ARK_Hakke_Salle")
    hook.Remove("HUDPaint", "ARK_Hakke_Salle")
    hook.Remove("Think", "ARK_Hakke_Salle")
end

net.Receive(NET, function()
    if not net.ReadBool() then
        -- La fin : le monde revient en fondu.
        if S and not S.sortie then S.sortie = CurTime() end
        return
    end
    local partenaire = net.ReadEntity()
    local centre = net.ReadVector()
    local genre = net.ReadUInt(8)
    local coups = net.ReadUInt(10)
    local intervalle = net.ReadFloat()
    local debut = net.ReadFloat()
    local duree = net.ReadFloat()

    Fermer()
    local now = CurTime()
    S = {
        partenaire = partenaire, genre = genre,
        coups = math.max(1, coups), intervalle = math.max(0.01, intervalle),
        debut = debut, limite = debut + duree + RAB, ouverte = now,
        paliers = (genre == 128) and 7 or 6, palier = 0, pop = -1, onde = -1,
        titre = TITRES[genre] or TITRES[64],
    }
    POS_HALO:Set(centre)
    POS_HALO.z = POS_HALO.z + 42
    POS_ONDE:Set(centre)
    POS_ONDE.z = POS_ONDE.z + 1

    local fx = CreateParticleSystemNoEntity(PARTICULE_SOL, centre)
    if fx and fx:IsValid() then
        fx:SetShouldDraw(false)
        S.sol = fx
    end

    hook.Add("PostDrawTranslucentRenderables", "ARK_Hakke_Salle", Dessiner3D)
    hook.Add("HUDPaint", "ARK_Hakke_Salle", DessinerHUD)
    hook.Add("Think", "ARK_Hakke_Salle", Veiller)
end)

-- ── Dehors : qui est dans quelle salle ──────────────────────────────────────
--
-- Une entree par joueur isole : sa salle et sa date limite (un message de fin
-- perdu ne laisse personne invisible). Crochets poses tant qu'une salle existe
-- ou qu'un joueur reste a rendre ; aucun cout sinon.

local isoles = {}     -- [EntIndex] = { j = salle, fin = CurTime limite }
local caches = {}     -- [joueur] = { tete, poil, armes } : ce que CE client a masque

local function SalleDe(p)
    local e = isoles[p:EntIndex()]
    if e == nil or CurTime() > e.fin then return nil end
    return e.j
end

--- Ce client doit-il cacher `p` ? Seulement si l'un des deux est dans une salle
--- et pas la meme. Le staff en mode spectateur voit tout. Lu aussi par la
--- plaque des noms (ark_knowlist).
function ARK_HakkeCache(p, lp)
    if next(isoles) == nil then return false end
    lp = lp or LocalPlayer()
    if not IsValid(p) or not IsValid(lp) or p == lp then return false end
    if lp:GetObserverMode() ~= OBS_MODE_NONE then return false end
    return SalleDe(p) ~= SalleDe(lp)
end

--- Masque ce que le moteur dessine a part du corps. On ne retient que ce qu'on
--- a soi-meme eteint : une tete deja cachee par un autre etat le reste.
local function Masquer(p)
    local c = caches[p]
    if c == nil then
        c = { armes = {} }
        caches[p] = c
    end
    local tete = p.ARKHead
    if IsValid(tete) then
        if not tete:GetNoDraw() then tete:SetNoDraw(true) c.tete = tete end
        local poil = tete.ArkCheveux
        if IsValid(poil) and not poil:GetNoDraw() then poil:SetNoDraw(true) c.poil = poil end
    end
    local w = p:GetActiveWeapon()
    if IsValid(w) and not w:GetNoDraw() then
        w:SetNoDraw(true)
        c.armes[w] = true
    end
end

--- Rend ce qu'on a eteint. La tete ne revient que si rien d'autre ne la cache
--- (meme garde que le Kamui) ; sinon le crochet du personnage la repose seul.
--- Une arme rangee entre-temps reste eteinte, comme le veut le serveur.
local function Rendre(p)
    local c = caches[p]
    caches[p] = nil
    if c == nil or not IsValid(p) then return end
    local w = p:GetActiveWeapon()
    if IsValid(w) and c.armes[w] then w:SetNoDraw(false) end
    if p:GetNoDraw() or not p:Alive() or p:GetNWBool("Ark_HideHead", false) then return end
    if IsValid(c.tete) then c.tete:SetNoDraw(false) end
    if IsValid(c.poil) then c.poil:SetNoDraw(false) end
end

local function CacherCorps(p)
    if ARK_HakkeCache(p) then return true end
end

local RetirerGarde

local function Garder()
    local now = CurTime()
    for idx, e in pairs(isoles) do
        if now > e.fin then isoles[idx] = nil end
    end
    local lp = LocalPlayer()
    for _, p in player.Iterator() do
        if p ~= lp then
            if ARK_HakkeCache(p, lp) then
                Masquer(p)
            elseif caches[p] ~= nil then
                Rendre(p)
            end
        end
    end
    for p in pairs(caches) do
        if not IsValid(p) then caches[p] = nil end
    end
    if next(isoles) == nil and next(caches) == nil then RetirerGarde() end
end

local function PoserGarde()
    hook.Add("PrePlayerDraw", "ARK_Hakke_CacheDehors", CacherCorps)
    hook.Add("Think", "ARK_Hakke_Isoles", Garder)
end

RetirerGarde = function()
    hook.Remove("PrePlayerDraw", "ARK_Hakke_CacheDehors")
    hook.Remove("Think", "ARK_Hakke_Isoles")
end

net.Receive(NET_ISOLES, function()
    for k in pairs(isoles) do isoles[k] = nil end
    local now = CurTime()
    for _ = 1, net.ReadUInt(8) do
        local j = net.ReadUInt(16)
        local a = net.ReadUInt(16)
        local v = net.ReadUInt(16)
        local fin = now + net.ReadFloat()
        if a > 0 then isoles[a] = { j = j, fin = fin } end
        if v > 0 then isoles[v] = { j = j, fin = fin } end
    end
    -- Plus personne d'isole : la garde passe encore une fois pour tout rendre.
    if next(isoles) ~= nil or next(caches) ~= nil then PoserGarde() end
end)

--- LES POINGS TIENNENT-ILS ENCORE CE JOUEUR ? Ouverture et fermeture de la
--- salle arrivent DIRECTEMENT a chacun des deux (net.Send), au moment exact
--- du serveur. Le drapeau `Hyuga_Hakke64Active`, lui, passe par ARK_NV, plafonne
--- a dix envois par tick pour tout le serveur : son retour a faux pouvait
--- arriver en retard, et la barre du lanceur restait bloquee environ une
--- seconde apres la fin alors que la victime rejouait deja (7 octobre 2026).
function ARK_HakkeTientLocal()
    return S ~= nil and not S.sortie
end

-- Pendant les poings, ni attaque ni garde : les touches sont retirees.
hook.Add("CreateMove", "ARK_Hakke_BloquerAttaque", function(cmd)
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    if not ARK_HakkeTientLocal() then return end
    cmd:RemoveKey(IN_ATTACK)
    cmd:RemoveKey(IN_ATTACK2)
    cmd:RemoveKey(IN_RELOAD)
end)

-- L'ancien ciel noir et l'ancien blocage (64 seulement) sont remplaces par
-- ceux-ci : au rechargement a chaud, on retire leurs crochets.
hook.Remove("PreDrawSkyBox", "Hyuga_Hakke64_BlackRoom")
hook.Remove("CreateMove", "ARK_BlockMouseDuringHakke64")


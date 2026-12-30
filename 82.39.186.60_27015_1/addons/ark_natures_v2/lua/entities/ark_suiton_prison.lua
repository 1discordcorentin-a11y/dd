-- oink.industries
-- lua source: addons/ark_natures_v2/lua/entities/ark_suiton_prison.lua
-- Suiton (Arkaia) : BULLE DE PRISON de la Prison aqueuse (rang C), pc1 (21/11/2026). Une entite par victime (zone 250 u : une bulle
-- par joueur touche, decision de Core).
-- SERVEUR : la victime est levee de E.PRISON.levee u pendant la formation et tenue IMMOBILE (MOVETYPE_NONE, mouvement coupe) dans la
-- bulle, anim de touche du kit (1cmnsta0) jouee au ralenti (flotte, se debat lentement) ; a la fin (formation + E.PRISON.duree s) :
-- eclatement (PCF _eclat : gerbe d'ecume + gouttes ; eau au sol de la Bruine sous la victime), la victime retombe (chute 1cmndwn0 +
-- releve 1cmndxn0 du kit).
-- pc8 (user : « Bulle pas assez eau », « Fait comme la Kama stp », sans ecume blanche) : CORPS cyan / turquoise lumineux opaque a
-- 55-70 % (Fresnel par sommet), VOLUTES bleu fonce a coeur cyan peintes sur le maillage (4K) qui coulent, HALO additif qui deborde
-- (2 coques), forme cabossee aux ondes plus fortes et plus lentes, 2 petits reflets cyan ; Refract retire (pas de deformation).
-- pc7 (user : « passe tout en model 3d », « sa fait pas trop eau ») : bulle TOUT EN 3D (maillage dynamique a ondes, voile et bord
-- Fresnel par sommet, Refract de l'anneau exterieur, rides / caustiques fines, reflets de lumieres du monde) ; plus aucun sprite
-- face camera (eau / bord pc4 retires du rendu).
-- pc6 (user : « retire l eau ») : le remplissage d'eau de la bulle (pc5) est retire ; la flaque pc5 est gardee.
-- pc5 (user : « j aime pas la flaque au sol elle es pas belle » ; « fait en sorte qu il y es de l eau dans la bulle ») : vraie flaque
-- d'eau en tourbillon a bord doux (style des flaques de la Bruine), rides et petits ronds, petites eclaboussures des gouttes ; bulle
-- PLEINE D'EAU : volume bleu derriere et devant la victime (assombrie et bleuie, lisible), Refract leger, bulles d'air qui montent,
-- caustiques cyan qui bougent ; la peau (traits cyan, bord, reflet) est gardee.
-- pc4 (user : « faut que sa touche que 1 seule personne et au sole faut faire une sorte de flaque d eau qui fait socle sans touchez
-- la boule » ; « met en 4k » ; « montre toute les face ») : une seule victime (technique) ; SOCLE D'EAU au sol (flaque ronde nette,
-- 1,2 x le diametre de la bulle, rides, ne touche pas la bulle : levee 32 u, bas de la bulle a 16 u du sol) ; bulle = VRAIE SPHERE
-- MAILLEE qui tourne (voir la partie client). Le rendu face camera pc1-pc3 ci-dessous est remplace.
-- pc2 (retour de l'user sur la bulle D : plus de blanc) : bulle = sphere d'EAU bleue translucide a volutes cyan et bord lumineux, SANS
-- filet d'ecume blanc (textures_prison.py pc2) ; eclatement en eclaboussure d'eau cyan / bleue ; rayon 52 u (2 bulles a 120 u ne se
-- touchent plus), levee 20 u.
-- CLIENT (rendu, meme famille que la bulle D validee bd19, facon Kama RP ; ADAPTATION « une texture par nature ») :
--   1. formation : 2 rubans d'ecume a bandes bleu clair qui arrivent de l'exterieur et s'enroulent AUTOUR de la victime jusqu'a la
--      surface de la bulle (sphere maillee de la Bruine, arkaia_storm_suiton_bruine_bulle3d.mdl, non modifiee) ;
--   2. bulle = 2 sprites de spheres rendues hors jeu (textures_prison.py) : couche ARRIERE (filet du fond vu de l'interieur + voile
--      d'eau) posee DERRIERE la victime (la victime la cache), couche AVANT (filet ouvert ~25 % de blanc, eau translucide, volutes,
--      lisere et bord cyan) posee DEVANT la victime -> la victime reste VISIBLE dans l'eau. Formation : 10 images a 24 i/s (le filet
--      s'ouvre), puis boucle sans raccord de 2 s (24 images a 12 i/s) ; rotation lente dans le plan de l'image (15 deg/s), ondulation
--      de la silhouette +-4 %.
--   3. eclatement : la bulle s'efface en 0,08 s (gerbe en PCF, pas de double image).

local function SonNV2(id, c, p, n, h, v) local N = ARK_NV2 if N and N.SonPos then return N.SonPos(id, c, p, n, h, v) end sound.Play(c, p, n, h, v) end      -- 06/12 (Slayn : sons adaptes a la taille) : portee du rang, source ramenee dans le monde (ark_nv2/sh_portee_sons.lua)
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Prison aqueuse (Suiton)"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_TRANSLUCENT

ARK_SUITON = ARK_SUITON or {}
local E = ARK_SUITON
local MDL = "models/slayn/arkaia/arkaia_storm/suiton_bruine/arkaia_storm_suiton_bruine_bulle3d.mdl"   -- sphere R 48 u de la Bruine
local DOS = "slayn/arkaia/arkaia_storm/suiton_prison/arkaia_storm_suiton_prison_bulle_"
local PCF = "arkaia_storm_suiton_prison"
E.PRISON = E.PRISON or {
    rayon = 52,              -- u (= R_P de gen_manifeste_prison.py) ; pc2 : 58 -> 52 (les 2 bulles a 120 u se touchaient)
    formation = 0.6,         -- s (= F de gen_manifeste_prison.py)
    duree = 3.0,             -- s de prison apres la formation : PROVISOIRE (Core)
    levee = 32,              -- u : la victime flotte (pc4 : pieds a 32 u, centre a 68 u, bas de la bulle a 16 u du sol)
    socle = 1.3,             -- pc4 : diametre de la flaque / diametre de la bulle (pc5 : 1,2 -> 1,3)
    centre = 36,             -- u : centre du corps au-dessus des pieds
}

function ENT:SetupDataTables()
    self:NetworkVar("Float", 0, "T0")
    self:NetworkVar("Float", 1, "Eclat")       -- s apres T0
    self:NetworkVar("Entity", 0, "Victime")
    self:NetworkVar("Vector", 0, "Sol")           -- pc4 : point du sol sous la victime (socle d'eau)
end

function ENT:UpdateTransmitState() return TRANSMIT_PVS end

if SERVER then
    local P = E.PREFIXE or "ArkSuiton"
    local HC = "arkaia_doton_garde_"
    local DWN, DXN = 1.5667, 0.5333

    function ENT:Initialize()
        -- 06/12 : le serveur ne monte pas les articles V2 (« Model missing » en console avec MDL) ; l'entite n'est jamais
        -- dessinee (le client dessine ses ClientsideModel, bornes posees a la main) : simple support, comme les autres
        self:SetModel("models/hunter/plates/plate.mdl")
        self:DrawShadow(false)
        self:SetMoveType(MOVETYPE_NONE)
        self:SetSolid(SOLID_NONE)
        self:SetNotSolid(true)
        self:NextThink(CurTime())
    end

    -- 06/12 soir (partie 3 du lot) : la victime se debat dans la bulle sur le vrai modele (boucle de l'Atelier, celle de la Furie,
    -- article 6). Rend le numero du geste, ou nil (sequence absente du modele, geste refuse) : l'anim d'avant reste.
    local SEQ_NOYADE = "arkaia_atelier_nv2_suiton_furie_noyade"
    local function Noyade(v)
        if not (ARK_ANIM and ARK_ANIM.Play) then return nil end
        local id = v:LookupSequence(SEQ_NOYADE)
        if not id or id < 0 then return nil end                             -- ARK_ANIM:Play diffuse meme une sequence absente
        local avant = v.Ark_GesteNo
        ARK_ANIM:Play(v, SEQ_NOYADE, true, 1)
        if v.Ark_GesteNo == avant then return nil end
        return v.Ark_GesteNo
    end

    -- o : { victime, lanceur, duree (s de prison, defaut E.PRISON.duree) }
    function E.PrisonEau(o)
        local v = o.victime
        if not IsValid(v) then return nil end
        if IsValid(v[P .. "_Prison"]) then return nil end                 -- deja prisonnier : une seule bulle
        if v.Ark_PrisonAqueuse then return nil end                        -- idem dans l'ancienne bulle (jutsu_prison_aqueuse)
        local B = E.PRISON
        -- Arkaia : la prison passe par ARK_CC (« root ») : tenacite et immunites. Refusee = pas de bulle ; accordee plus courte
        -- (tenacite) = la bulle eclate a son terme.
        if v:IsPlayer() and E.Controle then
            -- 22/12 (staff : « Dragon Mokuton et Bulle d'eau : retirer la limite de stun ») : la bulle est une prise
            -- (genre "prise", source nv2_suiton_prison) : ni tenacite ni budget, elle tient sa pleine duree.
            local accordee = E.Controle(v, "root", B.formation + (o.duree or B.duree), o.lanceur, "prise")
            if not accordee then return nil end
            o.duree = math.max(0, accordee - B.formation)
        end
        local e = ents.Create("ark_suiton_prison")
        if not IsValid(e) then return nil end
        e.Base0 = v:GetPos()
        e.Lanceur = o.lanceur
        e:SetPos(e.Base0 + Vector(0, 0, B.centre))
        e:Spawn()
        e:Activate()
        e:SetT0(CurTime())
        e:SetEclat(B.formation + (o.duree or B.duree))
        e:SetVictime(v)
        local trs = util.TraceLine({ start = e.Base0 + Vector(0, 0, 16), endpos = e.Base0 - Vector(0, 0, 300), mask = MASK_SOLID_BRUSHONLY })
        e:SetSol(trs.Hit and trs.HitPos or e.Base0)
        v[P .. "_Prison"] = e
        if v:IsPlayer() then
            -- 25/12/2026 (report-bug : « dans la bulle, apres un stun, on peut M1 ») : le prisonnier porte Ark_PrisonAqueuse,
            -- comme dans l'ancienne prison. La racine seule ne suffisait pas : la fin d'un etourdissement efface ses verrous
            -- (Ark_TaijutsuLocked, Ark_CombatFrozen) alors qu'elle court encore. Ce drapeau, lui, ne tombe qu'avec la bulle
            -- (ARK_CC.IsBlocked « attack »). Le mode combat est coupe, rendu a la fin s'il etait ouvert (Slayn, 19/12).
            v.Ark_PrisonAqueuse = true
            e.EnCombat = v:GetNWBool("InCombatMode", false)
            e.Perso = v.Ark_CharacterData and v.Ark_CharacterData.ark_char_id
            if e.EnCombat and ARK_ApplyCombatModeState then ARK_ApplyCombatModeState(v, false) end
            v:SetMoveType(MOVETYPE_NONE)
            v:SetVelocity(-v:GetVelocity())
            E.Immobiliser(v, B.formation + (o.duree or B.duree) + 0.1, "prise")      -- 22/12 : prise, pleine duree
            -- flotte et se debat lentement : anim de touche du kit (1cmnsta0, 1,4 s) jouee a x0,3 (ADAPTATION : les 9 anims
            -- CustomMan_*D25NJ2* d'Arkaia ne sont pas dans le kit local)
            E.EtatAnim(v, { seq = HC .. "sta0", t0 = CurTime(), vitesse = 0.3, boucle = false, fin = 0.2, fout = 0, haut = false })
            e.NoyadeNo = Noyade(v)                                          -- par-dessus : la noyade de l'Atelier si elle existe
        end
        local centre = e:GetPos() + Vector(0, 0, B.levee)
        E.FxLibre(PCF .. "_forme", centre, angle_zero, 1.2, 1)
        timer.Simple(B.formation, function()
            if IsValid(e) and not e.Eclate then E.FxLibre(PCF .. "_gouttes", e:GetPos(), angle_zero, (o.duree or B.duree) + 0.3, 1) end
        end)
        return e
    end

    function ENT:Liberer(chute)
        if self.Libere then return end
        self.Libere = true
        local v = self:GetVictime()
        if not IsValid(v) then return end
        if v[P .. "_Prison"] == self then v[P .. "_Prison"] = nil end
        if not v:IsPlayer() then return end
        if self.NoyadeNo and ARK_ANIM and ARK_ANIM.StopSi then ARK_ANIM:StopSi(v, self.NoyadeNo) end   -- 06/12 soir : fin de la noyade
        -- 25/12/2026 (report-bug : hamecon puis bulle, « bloque sans rien pouvoir faire ») : on rend la marche, jamais l'etat
        -- releve a l'entree. Deja tenu par une autre prise, le joueur etait releve « fige » et le restait apres les deux.
        -- L'hamecon qui le tient encore (jeton) rendra lui-meme la marche a son terme.
        if v:GetMoveType() == MOVETYPE_NONE and v.Ark_HameconTenu == nil then v:SetMoveType(MOVETYPE_WALK) end
        v.Ark_PrisonAqueuse = false
        -- jamais sur un mort, jamais sur un autre perso du meme joueur (comme jutsu_prison_aqueuse)
        local perso = v.Ark_CharacterData and v.Ark_CharacterData.ark_char_id
        if self.EnCombat and v:Alive() and perso == self.Perso and ARK_ApplyCombatModeState then
            ARK_ApplyCombatModeState(v, true)
        end
        v[P .. "_Immo"] = nil
        if not (chute and v:Alive()) then E.EtatAnim(v, nil, 0.2) return end
        -- retombe : chute puis releve (anims communes du kit, comme la Bruine)
        local jeton = (v[P .. "_ReacJeton"] or 0) + 1
        v[P .. "_ReacJeton"] = jeton
        v[P .. "_ReacFin"] = CurTime() + DWN + DXN
        E.Immobiliser(v, DWN + DXN)
        E.EtatAnim(v, { seq = HC .. "dwn0", t0 = CurTime(), vitesse = 1, boucle = false, fin = 0.15, fout = 0, haut = false })
        timer.Simple(DWN - 0.05, function()
            if IsValid(v) and v:Alive() and v[P .. "_ReacJeton"] == jeton then
                E.EtatAnim(v, { seq = HC .. "dxn0", t0 = CurTime(), vitesse = 1, boucle = false, fin = 0.25, fout = 0.3, haut = false })
            end
        end)
        timer.Simple(DWN + DXN + 0.05, function()
            if not IsValid(v) then return end
            v[P .. "_ReacFin"] = nil
            if v[P .. "_ReacJeton"] == jeton then E.EtatAnim(v, nil, 0.3) end
        end)
    end

    -- Arkaia : l'unstuck rend le mouvement (ARK_CC vide, MOVETYPE_WALK) ; la bulle relache sa victime au lieu de la retenir.
    hook.Add("ARK_PlayerUnstuck", "ArkSuitonPrison_Unstuck", function(ply)
        local e = ply[P .. "_Prison"]
        if IsValid(e) then e:Liberer(false) end
    end)

    function ENT:Eclater()
        if self.Eclate then return end
        self.Eclate = true
        local centre = self:GetPos()
        E.FxLibre(PCF .. "_eclat", centre, angle_zero, 1.2, 1)
        local v = self:GetVictime()
        local sol = IsValid(v) and self.Base0 or (centre - Vector(0, 0, E.PRISON.centre + E.PRISON.levee))
        local tr = util.TraceLine({ start = sol + Vector(0, 0, 16), endpos = sol - Vector(0, 0, 200), mask = MASK_SOLID_BRUSHONLY })
        E.FxLibre("arkaia_storm_suiton_bruine_sol", tr.Hit and tr.HitPos or sol, angle_zero, 2.0, 1.3)   -- eau qui retombe au sol
        local chemin = E.CheminSon("bruine", "s_waterhit.wav")
        SonNV2("suiton/prison", chemin, centre, 80, 92, 1)
        hook.Run(P .. "_Son", game.GetWorld(), chemin, "jouer")
        self:Liberer(true)
        SafeRemoveEntityDelayed(self, 1.3)              -- pc5 : la flaque s'efface 0,3 -> 1,2 s apres l'eclatement
    end

    function ENT:Think()
        local B = E.PRISON
        local t = CurTime() - self:GetT0()
        local v = self:GetVictime()
        if not self.Libere then
            if not (IsValid(v) and (not v:IsPlayer() or v:Alive())) then
                self:Eclater()
                return
            end
            local u = math.Clamp(t / B.formation, 0, 1)
            u = u * u * (3 - 2 * u)
            local p = self.Base0 + Vector(0, 0, B.levee * u)
            if v:IsPlayer() then
                if v:GetMoveType() ~= MOVETYPE_NONE then v:SetMoveType(MOVETYPE_NONE) end
                v:SetPos(p)
                v:SetVelocity(-v:GetVelocity())
            end
            self:SetPos(p + Vector(0, 0, B.centre))
        end
        -- pc5 : des gouttes de la bulle tombent dans la flaque : petite eclaboussure d'eau cyan (eclat de la prison en miniature)
        if not self.Eclate and t > B.formation + 0.2 and CurTime() >= (self.ProchaineGoutte or 0) then
            self.ProchaineGoutte = CurTime() + math.Rand(0.45, 0.75)
            local sol = self:GetSol()
            if sol ~= vector_origin then
                local an, rr = math.Rand(0, 2 * math.pi), math.Rand(0, B.rayon * 0.45)
                E.FxLibre(PCF .. "_eclat", sol + Vector(math.cos(an) * rr, math.sin(an) * rr, 4), angle_zero, 0.8, 0.3)
            end
        end
        if t >= self:GetEclat() and not self.Eclate then self:Eclater() end
        self:NextThink(CurTime())
        return true
    end

    function ENT:OnRemove()
        self:Liberer(false)
    end
    return
end

-- ============================================================= client
-- pc4 (user : « met en 4k » ; « sa a pas l aire d une bulle 3d montre toute les face ») : la bulle n'est plus une sequence face camera.
--   - VRAIE SPHERE MAILLEE (arkaia_storm_suiton_prison_sphere.mdl, UV sphere 96 x 64, rayon 52 u) qui TOURNE DANS LE MONDE, dessinee en
--     2 passes : faces ARRIERE d'abord (render.CullMode inverse, teinte plus foncee : interieur de l'eau, traits du fond vus a travers),
--     puis faces AVANT (traits cyan nets) ; 2 coques : grandes volutes (traits_a) et fins traits (traits_b) qui tournent autrement ;
--     traits PEINTS SUR LA SURFACE (equirectangulaire 4096 x 2048, DXT5 + mips normaux) ;
--   - ce qui ne depend pas de l'angle reste face camera (2048 px, mips) : eau translucide (degrade « coeur », devant la victime) et
--     bord cyan + liseré + halo fin + petit reflet ; taille = silhouette EXACTE de la sphere (rayon apparent R / sqrt(d2 - R2)).
--   - socle d'eau au sol (flaque nette, 1,2 x le diametre de la bulle, rides qui s'etalent), sans toucher la bulle.
local MATS = {}
local function Mat(n)
    if not MATS[n] then MATS[n] = Material(DOS .. n) end
    return MATS[n]
end
local SPHERE = "models/slayn/arkaia/arkaia_storm/suiton_prison/arkaia_storm_suiton_prison_sphere.mdl"
local R_MAILLE = 52                -- rayon du maillage de la sphere (u)
local SPR_R = 0.82                 -- rayon de la sphere dans les textures face camera (textures_prison.R_SPR)

function ENT:Initialize()
    local R = E.PRISON.rayon
    self:SetRenderBounds(Vector(-2.2, -2.2, -2.2) * R, Vector(2.2, 2.2, 2.2) * R)
    self.CSM = ClientsideModel(MDL, RENDERGROUP_TRANSLUCENT)             -- rubans de formation
    if IsValid(self.CSM) then self.CSM:SetNoDraw(true) end
    self.SPH = ClientsideModel(SPHERE, RENDERGROUP_TRANSLUCENT)          -- bulle
    if IsValid(self.SPH) then self.SPH:SetNoDraw(true) end
end

function ENT:OnRemove()
    if IsValid(self.CSM) then self.CSM:Remove() end
    if IsValid(self.SPH) then self.SPH:Remove() end
end

function ENT:Draw() end

-- sortie avec leger depassement : 0 -> ~1,07 -> 1
local function Sortie(x)
    local c1 = 1.1
    local c3 = c1 + 1
    return 1 + c3 * (x - 1) ^ 3 + c1 * (x - 1) ^ 2
end

-- pc7 (user : « passe tout en model 3d », « sa fait pas trop eau [...] c trop cartoon ») : MAILLAGE DYNAMIQUE de la bulle (grille 40 x 28)
-- recalcule a chaque image : sommets DEPLACES par des ondes qui se propagent (la silhouette tremble comme de l'eau tenue en boule),
-- VOILE + BORD par effet de FRESNEL par sommet (couleur et alpha selon normale . vue : bord clair, centre transparent), faces du fond
-- puis faces de devant ; REFRACT leger sur l'anneau exterieur seulement (quads du bord, jamais devant la victime) ; RIDES / CAUSTIQUES
-- FINES sur la sphere fine (2 coques qui coulent) ; 3 REFLETS nets poses a plat sur la surface au point de reflet de lumieres fixes du
-- monde (ils bougent quand la camera tourne). Plus aucun sprite face camera.
local NL, NB = 40, 28
local GRILLE = {}
local ONDES = {
    { d = Vector(0.3, 0.8, 0.5):GetNormalized(), k = 4.0, w = 3.0, a = 0.029 },      -- pc8 : ondes ~1,6 x plus fortes, ~0,6 x plus lentes
    { d = Vector(-0.7, 0.2, 0.6):GetNormalized(), k = 5.5, w = -3.9, a = 0.021 },
    { d = Vector(0.5, -0.6, -0.4):GetNormalized(), k = 7.0, w = 4.8, a = 0.014 },
    { d = Vector(0, 0, 1), k = 3.0, w = 1.9, a = 0.019 },
}
for j = 0, NB do
    GRILLE[j] = {}
    local lat = -math.pi / 2 + math.pi * j / NB
    for i = 0, NL do
        local lon = 2 * math.pi * i / NL
        local d = Vector(math.cos(lat) * math.cos(lon), math.cos(lat) * math.sin(lon), math.sin(lat))
        local pr = {}
        for k, o in ipairs(ONDES) do pr[k] = d:Dot(o.d) end
        GRILLE[j][i] = { d = d, u = i / NL, v = 1 - j / NB, ts = Vector(-math.sin(lon), math.cos(lon), 0), pr = pr }
    end
end
local LUMIERES = {                                     -- lumieres fixes du monde (reflets) : direction, taille (x R), intensite
    { Vector(0.3, 0.2, 1):GetNormalized(), 0.14, 0.85 },        -- pc8 : 2 petits reflets cyan clair seulement
    { Vector(-0.6, 0.45, 0.5):GetNormalized(), 0.08, 0.6 },
}

-- 05/12 (optimisation, Slayn : « plus aucune technique ne doit lag ») : la grille de la bulle en TABLEAUX DE NOMBRES recycles.
-- Avant : ~25 000 tables / Vector crees a chaque image (sommets, couleurs, listes de quads, fermetures) -> ramasse-miettes
-- -> a-coups. Memes calculs, meme ordre des quads et des sommets : meme image.
local NV = (NB + 1) * (NL + 1)
local NO = #ONDES
local GX, GY, GZ, GP = {}, {}, {}, {}           -- direction du sommet ; GP[k][id] : projection sur l'onde k
local QX, QY, QZ = {}, {}, {}                   -- normale moyenne (non normee) de chaque quad (constante)
for k = 1, NO do GP[k] = {} end
for j = 0, NB do
    for i = 0, NL do
        local g = GRILLE[j][i]
        local id = j * (NL + 1) + i + 1
        GX[id], GY[id], GZ[id] = g.d.x, g.d.y, g.d.z
        for k = 1, NO do GP[k][id] = g.pr[k] end
    end
end
for j = 0, NB - 1 do
    for i = 0, NL - 1 do
        local n = (GRILLE[j][i].d + GRILLE[j][i + 1].d + GRILLE[j + 1][i + 1].d + GRILLE[j + 1][i].d) * 0.25
        local q = j * NL + i + 1
        QX[q], QY[q], QZ[q] = n.x, n.y, n.z
    end
end
-- 08/12 soir (relais, FPS de la guerre a 74 joueurs : Bulle +2,9 ms, Prison +2,9 ms par image quand elle est visible) : NIVEAU DE
-- DETAIL selon la taille a l'ecran. La grille 40 x 28 est prise un sommet sur PAS (1, 2 ou 4) : 4 ou 16 fois moins de sommets et
-- d'appels mesh.* quand la boule est petite a l'ecran. Ecart de la silhouette (fleche d'un polygone de n = 40 / PAS cotes,
-- r (1 - cos(pi / n))) : moins d'un pixel (PasGrille). PAS = 1 : grille complete, memes sommets, memes appels qu'avant
-- (D1 = 1, DL = NL + 1). Normales des grands quads (QXP) : moyenne de leurs 4 coins, comme celles des petits.
local PAS, D1, DL = 1, 1, NL + 1
local QXP, QYP, QZP = { [1] = QX }, { [1] = QY }, { [1] = QZ }
for _, p in ipairs({ 2, 4 }) do
    local qx, qy, qz = {}, {}, {}
    for j = 0, NB - p, p do
        for i = 0, NL - p, p do
            local n = (GRILLE[j][i].d + GRILLE[j][i + p].d + GRILLE[j + p][i + p].d + GRILLE[j + p][i].d) * 0.25
            local q = j * NL + i + 1
            qx[q], qy[q], qz[q] = n.x, n.y, n.z
        end
    end
    QXP[p], QYP[p], QZP[p] = qx, qy, qz
end
-- rayon de la boule a l'ecran (px) = Rv / dist x (largeur / 2) / tan(fov / 2), fov horizontal REEL de la vue (GetViewSetup().fov,
-- deja a l'echelle de l'ecran). Fleche : PAS 2 (20 cotes) = 0,0123 r, < 1 px sous 80 px ; PAS 4 (10 cotes) = 0,049 r, < 1 px sous 20 px.
local function PasGrille(Rv, dist)
    local vs = render.GetViewSetup and render.GetViewSetup()
    local fov = vs and vs.fov or 90
    local larg = vs and vs.width or ScrW()
    local rpx = Rv / math.max(dist, 1) * (larg * 0.5) / math.tan(math.rad(math.Clamp(fov, 1, 170)) * 0.5)
    if rpx < 20 then return 4 elseif rpx < 80 then return 2 end
    return 1
end
local OA, OK, OW = {}, {}, {}
for k, o in ipairs(ONDES) do OA[k], OK[k], OW[k] = o.a, o.k, o.w end
local PX, PY, PZ, FRV, MM, AL = {}, {}, {}, {}, {}, {}   -- par image : position, Fresnel, f^1.6, alpha du sommet
local FOND, DEVANT = {}, {}                               -- par image : premier sommet (i, j) des quads de chaque passe
-- 06/12 (passe 3) : mesh.Position(x, y, z) en nombres, sans Vector tampon (meme flottant, un appel C de moins par sommet)
-- mode 1 : corps de devant (Cf) ; 2 : fond (Cb) ; 3 : halo additif (h2 = intensite de la coque)
-- 08/12 (optimisation FPS, comme le Futon 09cf29f47) : les quads CONSECUTIFS d'une meme rangee sont emis en BANDE DE TRIANGLES :
-- (i, j+1), (i, j), (i+1, j+1), (i+1, j)... Memes sommets (memes valeurs), memes triangles, meme sens (diagonale (i, j) - (i+1, j+1)
-- comme MATERIAL_QUADS) ; seul l'ordre des 2 triangles d'un quad NON plie change (sans effet). Des sommets doubles relient les suites
-- (triangles vides : aucun pixel). ~42 % d'appels Lua -> C en moins (harnais). STRIP = false : quads comme avant (meme flux).
local STRIP = true
local SEQ = {}                                            -- ordre des sommets a emettre (tableau recycle)
local EX, EY, EZ = 0, 0, 0                                -- oeil de la vue en cours (pose par DrawTranslucent)
-- quad PLIE a l'ecran : v1 et v3 du meme cote du plan (oeil, v0, v2) -> ses 2 triangles se recouvrent et leur ordre compte
-- (bord de la silhouette, ~3 % des quads). Hors pli, les 2 triangles ne partagent aucun pixel : leur ordre ne change rien.
local function Plie(a_)
    local c = a_ + DL + D1
    local x0, y0, z0 = PX[a_] - EX, PY[a_] - EY, PZ[a_] - EZ
    local x2, y2, z2 = PX[c] - EX, PY[c] - EY, PZ[c] - EZ
    local nx, ny, nz = y0 * z2 - z0 * y2, z0 * x2 - x0 * z2, x0 * y2 - y0 * x2
    local b, d = a_ + D1, a_ + DL
    local s1 = nx * (PX[b] - EX) + ny * (PY[b] - EY) + nz * (PZ[b] - EZ)
    local s2 = nx * (PX[d] - EX) + ny * (PY[d] - EY) + nz * (PZ[d] - EZ)
    return s1 * s2 > 0
end
-- relie la suite precedente par des sommets doubles (triangles vides) ; le 1er vrai triangle de x tombe a la parite voulue
local function Joindre(nv, x, impair)
    if nv > 0 then SEQ[nv + 1] = SEQ[nv] SEQ[nv + 2] = x nv = nv + 2 end
    if (nv % 2 == 1) ~= impair then nv = nv + 1 SEQ[nv] = x end
    return nv
end
local function EmettreGrille(L, n, mode, ech, px0, py0, pz0, h2, aB)
    if n == 0 then return end
    local nv = 0
    if STRIP then
        local coupe = true
        for q = 1, n do
            local a_ = L[q]
            if mode ~= 3 and Plie(a_) then                -- quad plie (hors halo additif) : seul, (i+1, j), (i, j), (i+1, j+1), (i, j+1)
                nv = Joindre(nv, a_ + D1, true)              -- depart impair : (v0 v1 v2) puis (v0 v2 v3), l'ordre exact des quads
                SEQ[nv + 1], SEQ[nv + 2], SEQ[nv + 3], SEQ[nv + 4] = a_ + D1, a_, a_ + DL + D1, a_ + DL
                nv = nv + 4
                coupe = true
            else
                if coupe or L[q - 1] ~= a_ - D1 then       -- debut d'une suite (rangee, trou ou apres un pli) : (i, j+1), (i, j)
                    nv = Joindre(nv, a_ + DL, false)
                    SEQ[nv + 1] = a_ + DL SEQ[nv + 2] = a_ nv = nv + 2
                    coupe = false
                end
                SEQ[nv + 1] = a_ + DL + D1 SEQ[nv + 2] = a_ + D1 nv = nv + 2
            end
        end
        mesh.Begin(MATERIAL_TRIANGLE_STRIP, nv - 2)
    else
        for q = 1, n do
            local a_ = L[q]
            SEQ[nv + 1], SEQ[nv + 2], SEQ[nv + 3], SEQ[nv + 4] = a_, a_ + D1, a_ + DL + D1, a_ + DL
            nv = nv + 4
        end
        mesh.Begin(MATERIAL_QUADS, n)
    end
    do
        for v = 1, nv do
            local id = SEQ[v]
            if ech then mesh.Position(px0 + (PX[id] - px0) * ech, py0 + (PY[id] - py0) * ech, pz0 + (PZ[id] - pz0) * ech)
            else mesh.Position(PX[id], PY[id], PZ[id]) end
            if mode == 1 then
                local m = MM[id]
                mesh.Color(28 + 74 * m, 172 + 74 * m, 236 + 19 * m, 255 * AL[id])
            elseif mode == 2 then
                local m = MM[id]
                mesh.Color(22 + 40 * m, 130 + 60 * m, 210 + 30 * m, 255 * AL[id] * 0.6)
            else
                local k = (FRV[id] ^ 4) * h2 * aB
                mesh.Color(40 * k, 210 * k, 255 * k, 255)
            end
            mesh.TexCoord(0, 0.5, 0.5)
            mesh.AdvanceVertex()
        end
    end
    mesh.End()
end

-- 08/12 (optimisation FPS, image identique) : le halo est ADDITIF ($additive + $vertexcolor, sans ecriture de profondeur, brouillard
-- vers le noir) : un quad dont les 4 sommets ont tous leurs canaux < 0,5 (0 une fois mis en octet, arrondi comme tronque) n'ajoute
-- rien a l'image. Ces quads (face a la camera, loin de la silhouette : ~16 % du halo) ne sont plus emis ; les autres gardent leur ordre.
-- Le test refait le calcul exact de la couleur (255 * k, canal le plus fort) de EmettreGrille.
local HALO = {}
local function FiltrerHalo(L, n, h2, aB)
    local m = 0
    for q = 1, n do
        local a_ = L[q]
        if 255 * ((FRV[a_] ^ 4) * h2 * aB) >= 0.5 or 255 * ((FRV[a_ + D1] ^ 4) * h2 * aB) >= 0.5
            or 255 * ((FRV[a_ + DL + D1] ^ 4) * h2 * aB) >= 0.5 or 255 * ((FRV[a_ + DL] ^ 4) * h2 * aB) >= 0.5 then
            m = m + 1
            HALO[m] = a_
        end
    end
    return m
end

function ENT:DrawTranslucent()
    local B = E.PRISON
    local t = CurTime() - (self:GetT0() or CurTime())
    local te = t - (self:GetEclat() or 99)
    local a = te > 0 and math.Clamp(1 - te / 0.08, 0, 1) or 1
    -- 0. FLAQUE d'eau au sol (pc5, user : « j aime pas la flaque au sol elle es pas belle ») : vraie flaque dans le style des flaques de
    --    la Bruine : eau translucide en TOURBILLON, bord irregulier et doux, lueur cyan au centre ; rides qui partent du centre et
    --    s'etalent ; petits ronds sous les gouttes ; apparait en onde, s'efface 0,3 -> 1,2 s apres l'eclatement (l'eau y retombe)
    local sol = self:GetSol()
    if sol and sol ~= vector_origin then
        local u = math.Clamp((t - 0.1) / 0.45, 0, 1)
        local ap = 1 - (1 - u) ^ 3
        local fin = te > 0 and math.Clamp(1 - (te - 0.3) / 0.9, 0, 1) or 1
        if u > 0 and fin > 0 then
            local D = 2 * B.rayon * B.socle / 0.86                      -- bord moyen de la flaque a 0,86 de la texture
            local ps = sol + Vector(0, 0, 0.6)
            local up = Vector(0, 0, 1)
            local al = math.min(1, u * 2.5) * fin
            render.SetMaterial(Mat("flaque"))
            render.DrawQuadEasy(ps, up, D * ap, D * ap, Color(255, 255, 255, math.floor(255 * al)), -25 * t)
            render.SetMaterial(Mat("ronds"))
            for k = 0, 2 do
                local ph = (t / 1.6 + k / 3) % 1
                local s = 0.08 + 0.92 * ph
                render.DrawQuadEasy(ps + Vector(0, 0, 0.2), up, D * 0.9 * s, D * 0.9 * s,
                    Color(255, 255, 255, math.floor(255 * al * math.sin(ph * math.pi) * 0.8)), 40 * k)
            end
            if te < 0 and t > B.formation then
                for k = 0, 3 do
                    local per = 0.55 + 0.13 * k
                    local x = (t + k * 0.21) / per
                    local n, ph = math.floor(x), x % 1
                    local ang = (n * 2.39996 + k * 1.7) % (2 * math.pi)
                    local rr = B.rayon * 0.45 * ((n * 0.618 + k * 0.37) % 1)
                    local d = 10 + 22 * ph
                    render.DrawQuadEasy(ps + Vector(math.cos(ang) * rr, math.sin(ang) * rr, 0.25), up, d, d,
                        Color(255, 255, 255, math.floor(255 * al * (1 - ph) * 0.9)), 0)
                end
            end
            if u < 1 then
                local s = 0.3 + 0.8 * u
                render.DrawQuadEasy(ps + Vector(0, 0, 0.3), up, D * s, D * s, Color(255, 255, 255, math.floor(255 * (1 - u))), 0)
            end
        end
    end
    if a <= 0.001 then return end
    local pos = self:GetPos()
    local R = B.rayon
    local F = B.formation
    local cam = EyePos()
    local vc = cam - pos
    local dist = vc:Length()
    if dist < 1 then return end
    vc = vc / dist
    -- 1. rubans : arrivent de l'exterieur et s'enroulent autour de la victime jusqu'a la surface (0 -> 0,8 F), disparaissent en 0,06 s
    local aR = a * (t < F * 0.8 and 1 or math.Clamp(1 - (t - F * 0.8) / 0.06, 0, 1))
    local csm = self.CSM
    if aR > 0.001 and IsValid(csm) then
        local sp = math.Clamp(t / (F * 0.8), 0, 1)
        render.MaterialOverride(Mat("ruban"))
        render.SetBlend(aR)
        for i = 0, 1 do
            local th = math.rad((i * 180 + 40) + sp * 300)
            local rr = R * 0.6 * (1 - sp) ^ 1.5
            local o = Vector(math.cos(th), math.sin(th), (i == 0 and -0.3 or 0.25) * (1 - sp)) * rr
            local k = (R / 48) * (1.5 - 0.47 * sp ^ 2)
            local m = Matrix()
            m:Scale(Vector(k, k, k * 0.92))
            csm:EnableMatrix("RenderMultiply", m)
            csm:SetPos(pos + o)
            csm:SetAngles(Angle(18 - 48 * i, (i == 0 and 1 or -1) * t * 520 + i * 180, 25 * i))
            csm:SetupBones()
            csm:DrawModel()
        end
        render.MaterialOverride(nil)
        render.SetBlend(1)
    end
    -- 2. bulle (pc8, facon Kama b_9.0 SANS ecume blanche) : se forme (0,5 F -> F, avec depassement), puis boule d'eau en 3D
    local t_app = F * 0.5
    local u = math.Clamp((t - t_app) / (F * 0.5), 0, 1)
    local aB = a * math.Clamp((t - t_app) / 0.12, 0, 1)
    if aB <= 0.001 then return end
    local w = 2 * math.pi
    local Rv = R * (0.55 + 0.45 * Sortie(u))
    local tour = 300 * (1 - u) ^ 2
    -- sommets deplaces par les ondes (forme cabossee qui ondule) + Fresnel par sommet : CORPS cyan / turquoise lumineux, opaque a
    -- 55-70 %, BORD cyan tres clair
    -- (05/12 : tableaux recycles, voir EmettreGrille) coeur un peu plus profond (ref b_9.0), bord cyan clair
    local px0, py0, pz0 = pos.x, pos.y, pos.z
    local cx, cy, cz = cam.x, cam.y, cam.z
    EX, EY, EZ = cx, cy, cz                               -- 08/12 : oeil pour Plie (bandes)
    PAS = PasGrille(Rv, dist)                -- 08/12 soir : niveau de detail (voir PasGrille)
    D1, DL = PAS, PAS * (NL + 1)
    for jg = 0, NB, PAS do for ig = 0, NL, PAS do
        local id = jg * (NL + 1) + ig + 1
        local dep = 0
        for k = 1, NO do dep = dep + OA[k] * math.sin(OK[k] * GP[k][id] - OW[k] * t) end
        local s = Rv * (1 + dep)
        local dx, dy, dz = GX[id], GY[id], GZ[id]
        local x, y, z = px0 + dx * s, py0 + dy * s, pz0 + dz * s
        PX[id], PY[id], PZ[id] = x, y, z
        local vx, vy, vz = cx - x, cy - y, cz - z
        local vl = math.sqrt(vx * vx + vy * vy + vz * vz)
        local f = vl > 0 and 1 - math.abs((dx * vx + dy * vy + dz * vz) / vl) or 1
        FRV[id] = f
        MM[id] = f ^ 1.6
        AL[id] = math.min(0.55 + 0.4 * f ^ 2, 0.95) * aB
    end end
    local nf, nd = 0, 0
    local QXa, QYa, QZa = QXP[PAS], QYP[PAS], QZP[PAS]
    for j = 0, NB - PAS, PAS do
        for i = 0, NL - PAS, PAS do
            local a_ = j * (NL + 1) + i + 1
            local b_, c_, d_ = a_ + D1, a_ + DL + D1, a_ + DL
            local mx = (PX[a_] + PX[b_] + PX[c_] + PX[d_]) * 0.25
            local my = (PY[a_] + PY[b_] + PY[c_] + PY[d_]) * 0.25
            local mz = (PZ[a_] + PZ[b_] + PZ[c_] + PZ[d_]) * 0.25
            local q = j * NL + i + 1
            if QXa[q] * (cx - mx) + QYa[q] * (cy - my) + QZa[q] * (cz - mz) < 0 then nf = nf + 1 FOND[nf] = a_
            else nd = nd + 1 DEVANT[nd] = a_ end
        end
    end
    local sph = self.SPH
    local function Coque(mat, k, ang, r, g, b, bl, dos)
        if not IsValid(sph) then return end
        local m = Matrix()
        m:Scale(Vector(1, 1, 1) * (Rv * k / R_MAILLE))
        sph:EnableMatrix("RenderMultiply", m)
        sph:SetPos(pos)
        sph:SetAngles(ang)
        sph:SetupBones()
        render.MaterialOverride(mat)
        render.SetColorModulation(r, g, b)
        render.SetBlend(bl)
        if dos then render.CullMode(MATERIAL_CULLMODE_CW) end
        sph:DrawModel()
        if dos then render.CullMode(MATERIAL_CULLMODE_CCW) end
    end
    local function Reinit()
        render.MaterialOverride(nil)
        render.SetColorModulation(1, 1, 1)
        render.SetBlend(1)
    end
    -- volutes qui tournent / coulent lentement (2 coques, axes et sens differents)
    local angA = Angle(8 * math.sin(w * 0.2 * t), 14 * t + tour, 6 * math.sin(w * 0.17 * t + 1))
    local angB = Angle(-9 * math.sin(w * 0.18 * t + 2), -10 * t - 0.6 * tour, 20)
    local MV, PA, PB = Mat("voile"), Mat("pinceau_a"), Mat("pinceau_b")
    -- a. faces du FOND (eau plus sombre) + volutes du fond
    render.SetMaterial(MV)
    EmettreGrille(FOND, nf, 2, nil, px0, py0, pz0)
    Coque(PA, 0.97, angA, 0.7, 0.75, 0.85, 0.7 * aB, true)
    Coque(PB, 0.965, angA, 0.7, 0.8, 0.9, 0.5 * aB, true)
    Reinit()
    -- b. faces de DEVANT : corps cyan lumineux (Fresnel), puis volutes bleu fonce a coeur cyan qui coulent
    render.SetMaterial(MV)
    EmettreGrille(DEVANT, nd, 1, nil, px0, py0, pz0)
    Coque(PA, 0.985, angB, 1, 1, 1, aB, false)
    Coque(PB, 0.98, angB, 1, 1, 1, aB, false)
    Reinit()
    -- c. HALO qui deborde (bloom) : 2 coques additives un peu plus grandes, lumineuses seulement pres de leur silhouette
    render.SetMaterial(Mat("halo"))
    EmettreGrille(HALO, FiltrerHalo(DEVANT, nd, 0.9, aB), 3, 1.045, px0, py0, pz0, 0.9, aB)      -- 08/12 : quads nuls sautes
    EmettreGrille(HALO, FiltrerHalo(DEVANT, nd, 0.45, aB), 3, 1.1, px0, py0, pz0, 0.45, aB)
    -- d. 1-2 petits reflets cyan clair de la lumiere fixe du monde, poses a plat sur la surface
    render.SetMaterial(Mat("reflet3d"))
    for _, L in ipairs(LUMIERES) do
        local h = L[1] + vc
        h:Normalize()
        local taille = Rv * L[2]
        render.DrawQuadEasy(pos + h * (Rv * 1.012), h, taille, taille * 0.55, Color(190, 245, 255, math.floor(255 * aB * L[3])), 0)
    end
end


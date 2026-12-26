-- oink.industries
-- lua source: addons/lbdh_caisses/lua/lbdh_caisses/cl_apercu.lua
--[[
    LBDH - Intendance : apercu des objets dans les cartes du menu.

    Skins : le vrai modele de vue ARC9 de l'arme, avec le skin et la peinture de
    l'objet, dessine en 3D dans le rectangle de la carte (eclairage de studio).
    Un seul ClientsideModel par modele, jamais dessine par le moteur (NoDraw).
    Extras et lots : un cartouche dessine.
]]

local C = LBDH_Caisses.Config

-- Silhouette de chaque modele de vue dans sa pose base_idle, vue de cote (x = long
-- de l'arme, z = hauteur) : { xmin, xmax, zmin, zmax } en unites. Mesure en jeu le
-- 12/09 (rendu blanc orthographique, plus grand bloc de pixels, pieces isolees ecartees).
local SILHOUETTES = {
    c_kar98k = { -6.7, 46.8, -10.9, -1.8 },       c_garand = { -4.6, 44.6, -9.8, -1.1 },
    c_springfield = { -6.3, 41.5, -9.8, -1.8 },   c_g43 = { -4.2, 42.5, -8.8, -1.1 },
    c_m1a1 = { -5.3, 35.5, -9.5, -1.8 },          c_m1a1para = { -4.6, 35.5, -8.8, -1.8 },
    c_fg42 = { -2.1, 40.8, -9.1, -1.1 },          c_stg44 = { -2.5, 40.1, -15.8, -0.7 },
    c_bar = { -5.6, 42.9, -11.3, -1.4 },          c_ithaca = { -7.0, 34.5, -14.1, -2.1 },
    c_thompson_m1a1 = { -1.1, 33.0, -10.5, -1.1 }, c_thompson = { -1.4, 31.6, -10.9, -1.4 },
    c_m3greasegun = { -1.8, 31.6, -14.8, -1.8 },  c_mp40 = { -4.6, 35.2, -13.7, -0.7 },
    c_c96_carbine = { -6.0, 33.4, -9.1, -1.8 },   c_m1911 = { 15.8, 25.7, -7.0, -1.1 },
    c_browninghp = { 13.7, 22.1, -6.7, -1.1 },    c_sw1917 = { 14.1, 26.4, -7.4, -1.1 },
    c_lugerp08 = { 15.8, 24.6, -7.0, -1.4 },      c_p38 = { 11.3, 20.4, -6.3, -0.7 },
    c_c96 = { 12.3, 26.0, -7.7, -1.4 },           c_waltherpp = { 13.0, 20.0, -6.0, -1.8 },
    c_m1919 = { -7.7, 45.0, -14.4, -0.4 },        c_mg34 = { -5.6, 45.7, -16.2, -2.5 },
    c_mg42 = { -3.5, 45.4, -14.8, -1.8 },         c_bazooka = { -27.4, 41.5, -10.5, 1.4 },
    c_panzerfaust = { -13.4, 31.3, -12.3, 1.1 },  c_panzerschreck = { -22.1, 45.7, -18.6, 3.9 },
    -- 16/09 : familles ajoutees avec les skins v3 (meme mesure, pose base_idle)
    c_gewehr41 = { -5.0, 40.6, -9.1, -1.5 },      c_mkb42w = { -4.7, 34.6, -14.4, -0.8 },
    c_mp34 = { -4.7, 28.2, -10.4, -2.3 },         c_waw_30cal = { -5.5, 35.0, -8.3, 0.0 },
    c_waw_bazooka = { -31.7, 36.3, -12.0, -3.8 },
}
local SILHOUETTE_DEFAUT = { -6, 46, -11, -1 }
local TAN_DEMI_FOV = math.tan(math.rad(45 / 2))

-- Centre et recul de la camera pour que la silhouette tienne dans un cadre w x h.
local function Cadrer(chemin, w, h)
    local s = SILHOUETTES[string.match(chemin, "([^/]+)%.mdl$") or ""] or SILHOUETTE_DEFAUT
    -- marges serrees : l'arme remplit sa carte
    local largeur = math.max((s[2] - s[1]) * 1.06, (s[4] - s[3]) * 1.25 * w / h)
    return Vector((s[1] + s[2]) / 2, 0, (s[3] + s[4]) / 2), largeur / (2 * TAN_DEMI_FOV)
end
LBDH_Caisses.Silhouettes = SILHOUETTES

LBDH_Caisses.ModelesApercu = LBDH_Caisses.ModelesApercu or {}

-- Pieces volantes des animations de rechargement (lame-chargeur, cartouches, douilles) : dans la pose
-- de repos elles sont garees a cote de l'arme ; invisibles de profil, elles flottent dans le vide des
-- qu'on tourne autour (visionneuse, 17/09 : la lame-chargeur du Kar98k). On les reduit a rien, par le
-- nom de leur os (releve des 33 modeles : data/lbdh_cap/os_armes.txt). Jamais « mag » : le chargeur fait
-- partie de l'arme. « clip » seulement en NOM ENTIER : la lame-chargeur du Gewehr 41 (et le clip du Garand,
-- invisible dans la culasse fermee), mais pas Clip_Release, le verrou du Garand.
-- PIEGE (audit du 17/09) : avant le premier SetupBones, GetBoneCount est juste mais GetBoneName renvoie
-- « __INVALIDBONE__ » : appeler SetupBones AVANT, sinon rien n'est masque.
local OS_VOLANTS = { "stripper", "bullet", "reload", "shell", "blank", "clip_round", "loose" }
local OS_VOLANTS_EXACTS = { clip = true }
local function MasquerPiecesVolantes(ent)
    ent:SetupBones()
    for i = 0, ent:GetBoneCount() - 1 do
        local nom = string.lower(ent:GetBoneName(i) or "")
        local volant = OS_VOLANTS_EXACTS[nom] == true
        for _, motif in ipairs(OS_VOLANTS) do
            if volant then break end
            volant = string.find(nom, motif, 1, true) ~= nil
        end
        if volant then ent:ManipulateBoneScale(i, Vector(0, 0, 0)) end
    end
end
LBDH_Caisses.MasquerPiecesVolantes = MasquerPiecesVolantes

local function Modele(chemin)
    local ent = LBDH_Caisses.ModelesApercu[chemin]
    if IsValid(ent) then return ent end
    ent = ClientsideModel(chemin, RENDERGROUP_OPAQUE)
    if not IsValid(ent) then return nil end
    ent:SetNoDraw(true)
    ent:SetPos(Vector(0, 0, 0))
    ent:SetAngles(Angle(0, 0, 0))
    -- Pose au repos : la sequence 0 de beaucoup de modeles DoI est « empty_layer »,
    -- ou l'arme n'est pas presentee de profil.
    local seq = ent:LookupSequence("base_idle")
    if not seq or seq < 0 then seq = ent:LookupSequence("idle") end
    if seq and seq >= 0 then ent:ResetSequence(seq) end
    ent:SetCycle(0)
    MasquerPiecesVolantes(ent)
    ent:SetupBones()
    LBDH_Caisses.ModelesApercu[chemin] = ent
    return ent
end

--------------------------------------------------------------------------------
--                          CHARGEMENT ETALE (25/09)                           --
--------------------------------------------------------------------------------
-- Mesure du 25/09 : la premiere fois, un modele de vue ARC9 met 70 a 160 ms a se charger, et chaque
-- materiau de skin (textures 2048) 20 a 40 ms, le tout en bloquant le jeu. Dessines a la demande,
-- les cartes d'un onglet jamais ouvert figeaient le jeu 0,4 a 1,6 s, et chaque rangee revelee en
-- defilant ~200 ms. Desormais un apercu DEMANDE ses ressources : elles se chargent une a une, au plus
-- BUDGET secondes par image (toujours au moins une), en commencant par ce qui a ete demande a l'image
-- la plus recente (ce qui est a l'ecran : VGUI ne peint pas une carte hors champ). L'objet apparait en
-- fondu quand tout est la. Une demande qui n'est pas renouvelee (carte sortie de l'ecran) est oubliee.
-- Un modele reste un bloc de 100 a 200 ms que le moteur ne sait pas decouper : apres un chargement
-- lourd, le chargeur se repose autant de temps qu'il vient d'en prendre (REPOS au plus), pour que le
-- menu reste fluide entre deux armes au lieu d'enchainer les images lentes.
-- Cles : « vm:<chemin> » modele de vue de l'apercu (garde dans ModelesApercu), « mdl:<chemin> » autre
-- modele (cree puis retire : le moteur le garde en cache, une nouvelle creation prend 0,1 ms),
-- « mat:<nom> » materiau, « tex:<nom> » texture (peinture ARC9, lue par le proxy de camo).
local BUDGET = 0.006
local LOURD, REPOS = 0.02, 0.15
local OUBLI = 0.5   -- une carte a l'ecran redemande a chaque image ; au-dela elle est sortie (ecran quitte)
local FONDU = 0.3
local Charge = LBDH_Caisses.Charge or { pret = {}, file = {}, tenus = {}, n = 0, attente = {}, fondu = {} }
LBDH_Caisses.Charge = Charge
Charge.objets = {}   -- ressources par objet : recalculees au rechargement du fichier

local function ChargerRessource(cle)
    local genre, nom = string.match(cle, "^(%a+):(.+)$")
    if genre == "vm" then
        Modele(nom)
    elseif genre == "mdl" then
        local ent = ClientsideModel(nom, RENDERGROUP_OPAQUE)
        if IsValid(ent) then ent:Remove() end
    elseif genre == "mat" then
        Charge.tenus[cle] = Material(nom)
    elseif genre == "tex" then
        Charge.n = Charge.n + 1
        Charge.tenus[cle] = CreateMaterial("lbdh_caisses_tex_" .. Charge.n, "UnlitGeneric", { ["$basetexture"] = nom })
    end
end

-- Vrai si toutes les ressources de `liste` sont pretes ; sinon elles sont demandees. prio : nombre
-- (la roulette : 2 pour le gagnant, 1 pour les autres cartes), jamais oubliee avant d'etre chargee.
local function Demander(liste, prio)
    local tout = true
    local maintenant = RealTime()
    for i = 1, #liste do
        local cle = liste[i]
        if not Charge.pret[cle] then
            tout = false
            local d = Charge.file[cle]
            if not d then
                Charge.n = Charge.n + 1
                d = { cle = cle, n = Charge.n, prio = 0 }
                Charge.file[cle] = d
            end
            d.vu = maintenant
            if prio and prio > d.prio then d.prio = prio end
        end
    end
    return tout
end
LBDH_Caisses.DemanderRessources = Demander

hook.Add("Think", "lbdh_caisses_chargement", function()
    if next(Charge.file) == nil then return end
    local debut = SysTime()
    if Charge.reprise and debut < Charge.reprise then return end
    local maintenant = RealTime()
    repeat
        local choix
        for cle, d in pairs(Charge.file) do
            if d.prio == 0 and maintenant - d.vu > OUBLI then
                Charge.file[cle] = nil
            elseif not choix or d.prio > choix.prio
                or (d.prio == choix.prio and (d.vu > choix.vu or (d.vu == choix.vu and d.n < choix.n))) then
                choix = d
            end
        end
        if not choix then break end
        Charge.file[choix.cle] = nil
        ChargerRessource(choix.cle)
        Charge.pret[choix.cle] = true
    until SysTime() - debut > BUDGET
    local pris = SysTime() - debut
    if pris > LOURD then Charge.reprise = SysTime() + math.min(pris, REPOS) end
end)

-- Ressources de l'apercu d'un objet (liste de cles), nil si on ne sait pas encore les dire (arme ou
-- addon des blindes pas encore charges : on dessinera comme avant).
local function RessourcesObjet(o)
    local r = Charge.objets[o.id]
    if r then return r end
    r = {}
    if o.genre == "char" or o.genre == "char_nom" then
        -- apercu dessine par lbdh_blindes (cl_blindes.lua, B.DessinerApercu) : on en chauffe le char,
        -- ses materiaux de camouflage et son paquetage, qu'il cree ensuite sans attendre
        local B = LBDH_Blindes
        local vid, camo = o.vehicule, o.camo
        if o.genre == "char_nom" then vid, camo = "m4a2", "" end
        local v = B and B.Vehicules and B.Vehicules[vid]
        if not v then return nil end
        r[#r + 1] = "mdl:" .. v.modele
        for _, mat in pairs(B.Materiaux and B.Materiaux[vid .. ":" .. camo] or {}) do r[#r + 1] = "mat:" .. mat end
        for _, it in ipairs(B.KitDe and B.KitDe(vid, camo) or {}) do
            if it.m and not it.chenilles then r[#r + 1] = "mdl:" .. it.m end
        end
    elseif o.type == "skin" then
        local chemin, _, camo, _, sousmats, modele_att = LBDH_Caisses.RenduSkin(o)
        if not chemin then return nil end
        r[#r + 1] = "vm:" .. chemin
        for _, m in pairs(sousmats or {}) do r[#r + 1] = "mat:" .. m end
        if isstring(camo) then r[#r + 1] = "tex:" .. camo end
        if modele_att then r[#r + 1] = "mdl:" .. modele_att.Model end
    elseif o.extra == "tenue" and isstring(C.PNJModele) then
        r[#r + 1] = "mdl:" .. C.PNJModele
    elseif o.arme then
        local mdl = LBDH_Caisses.ModeleArme(o)
        if mdl then r[#r + 1] = "mdl:" .. mdl end
    end
    Charge.objets[o.id] = r
    return r
end

-- 0 tant que l'apercu de l'objet n'est pas pret (ses ressources sont demandees), puis 0..1 (fondu a
-- l'apparition), 1 d'emblee si tout etait deja la.
local function Apparition(o, prio)
    local r = RessourcesObjet(o)
    if not r then return 1 end
    if not Demander(r, prio) then
        Charge.attente[o.id] = true
        return 0
    end
    if Charge.attente[o.id] then
        Charge.attente[o.id] = nil
        Charge.fondu[o.id] = RealTime()
    end
    local t = Charge.fondu[o.id]
    if not t then return 1 end
    local e = (RealTime() - t) / FONDU
    if e >= 1 then Charge.fondu[o.id] = nil return 1 end
    return 1 - (1 - e) ^ 3
end
LBDH_Caisses.Apparition = Apparition

-- Vrai si l'apercu de l'objet peut etre dessine tout de suite (rien a charger), sans rien demander.
function LBDH_Caisses.ApercuPret(o)
    local r = RessourcesObjet(o)
    if not r then return true end
    for i = 1, #r do
        if not Charge.pret[r[i]] then return false end
    end
    return true
end

-- Charger d'avance (roulette : les cartes de la bande, le gagnant d'abord).
function LBDH_Caisses.Precharger(o, prio)
    local r = o and RessourcesObjet(o)
    if r then Demander(r, prio or 1) end
end

-- Un modele seul (caisses de la vitrine, accessoires) : vrai quand il est charge.
function LBDH_Caisses.ModelePret(chemin)
    return Demander({ "mdl:" .. chemin })
end

-- Modele, skin, texture et echelle de peinture d'un objet skin (nil si l'arme
-- n'existe pas). L'echelle est celle de l'accessoire, comme sur l'arme en jeu.
-- Resultat garde par objet (il parcourait 32 cles et les emplacements de l'arme a chaque image et
-- pour chaque carte) ; recalcule si l'accessoire ARC9 a change (rechargement des pieces).
local rendus = {}
local RenduSkinCalcul
function LBDH_Caisses.RenduSkin(o)
    local att = ARC9 and ARC9.Attachments and ARC9.Attachments[o.att]
    local c = rendus[o.id]
    if c and c.att == att and c.o == o then return unpack(c, 1, 6) end
    local res = { RenduSkinCalcul(o) }
    if res[1] then rendus[o.id] = { att = att, o = o, unpack(res, 1, 6) } end
    return unpack(res, 1, 6)
end

function RenduSkinCalcul(o)
    local fam = LBDH_Caisses.Familles[o.famille]
    local swep = fam and weapons.GetStored(fam.classes[1])
    if not swep or not isstring(swep.ViewModel) then return nil end

    local att = ARC9 and ARC9.Attachments and ARC9.Attachments[o.att]
    local skin, camo, echelle, sousmats, modele_att = swep.DefaultSkin or 0, nil, nil, nil, nil
    if o.genre == "finition" then
        skin = att and att.LBDH_Skin or skin
        -- skins realistes : materiaux du modele remplaces par leur index (SubMaterial<i>)
        if att then
            for i = 0, 31 do
                local m = att["SubMaterial" .. i]
                if isstring(m) then
                    sousmats = sousmats or {}
                    sousmats[i] = m
                end
            end
            -- accessoire a modele (feuillage 3D) : dessine a l'os de son emplacement
            -- (modele monde : le feuillage complet ; att.Model est la version allegee de la vue)
            local modele = isstring(att.WorldModel) and att.WorldModel or att.Model
            if isstring(modele) then
                local cats = att.Category
                if not istable(cats) then cats = {cats} end
                for _, slot in ipairs(swep.Attachments or {}) do
                    local sc = slot.Category
                    if not istable(sc) then sc = {sc} end
                    for _, c in ipairs(cats) do
                        if slot.Bone and table.HasValue(sc, c) then modele_att = { Model = modele, Bone = slot.Bone } end
                    end
                end
            end
        end
    else
        if fam.finitions == "fusil" then
            skin = 5 -- fusils DoI : metal use + bois peint (Hook_ModifyBodygroups de l'arme)
        else
            local ele = swep.AttachmentElements and swep.AttachmentElements.camo
            skin = ele and ele.Skin or 1
        end
        camo = att and att.CustomCamoTexture
        echelle = camo and (att.CustomCamoScale or 1)
    end

    return swep.ViewModel, skin, camo, echelle, sousmats, modele_att
end

-- Modele d'accessoire (feuillage 3D) pose a l'os de l'arme de l'apercu, dessine juste apres elle.
LBDH_Caisses.ModelesAccessoires = LBDH_Caisses.ModelesAccessoires or {}
local function DessinerAccessoire(ent, modele_att)
    if not modele_att then return end
    local acc = LBDH_Caisses.ModelesAccessoires[modele_att.Model]
    if not IsValid(acc) then
        acc = ClientsideModel(modele_att.Model, RENDERGROUP_OPAQUE)
        if not IsValid(acc) then return end
        acc:SetNoDraw(true)
        LBDH_Caisses.ModelesAccessoires[modele_att.Model] = acc
    end
    local bid = ent:LookupBone(modele_att.Bone)
    local bm = bid and ent:GetBoneMatrix(bid)
    if not bm then return end
    acc:SetPos(bm:GetTranslation())
    acc:SetAngles(bm:GetAngles())
    acc:SetupBones()
    acc:DrawModel()
end

-- lumiere : 1 = studio ; moins = objet dans l'ombre (caisse « bientot »), sans
-- transparence (un modele fondu par SetBlend laisse voir a travers ses faces).
-- troisLampes (armes, 17/09) : ambiance basse + cle chaude en haut a gauche, debouchage froid,
-- contre-jour. Le bois se rechauffe et les metaux accrochent un reflet ; une arme noire reste
-- sombre (c'est le halo teinte de la carte qui la detache). Valeurs des captures validees.
-- lacetCamera (visionneuse, degres) : les lampes tournent avec la camera, sinon l'arme passe a
-- contre-jour quand on tourne autour d'elle.
local LAMPES
local DIRS -- directions d'origine des trois lampes (calculees au premier dessin)
local function Studio(lumiere, troisLampes, lacetCamera)
    local k = lumiere or 1
    render.SuppressEngineLighting(true)
    render.SetLightingOrigin(Vector(0, 0, 0))
    if troisLampes then
        LAMPES = LAMPES or {
            { type = MATERIAL_LIGHT_DIRECTIONAL, color = Vector(1.0, 0.94, 0.84) * 2.8, dir = Vector(0.55, 0.65, -0.75):GetNormalized() },
            { type = MATERIAL_LIGHT_DIRECTIONAL, color = Vector(0.55, 0.66, 0.85) * 1.0, dir = Vector(-0.8, 0.55, 0.05):GetNormalized() },
            { type = MATERIAL_LIGHT_DIRECTIONAL, color = Vector(1.0, 0.96, 0.88) * 4.0, dir = Vector(-0.55, -0.85, -0.55):GetNormalized() },
        }
        local amb = 0.34 * k
        render.ResetModelLighting(amb, amb, amb * 1.12)
        render.SetModelLighting(BOX_TOP, amb * 2.0, amb * 1.95, amb * 1.85)
        DIRS = DIRS or { LAMPES[1].dir, LAMPES[2].dir, LAMPES[3].dir }
        if lacetCamera then
            local c, sn = math.cos(math.rad(lacetCamera)), math.sin(math.rad(lacetCamera))
            for i, d in ipairs(DIRS) do LAMPES[i].dir = Vector(d.x * c - d.y * sn, d.x * sn + d.y * c, d.z) end
        else
            for i, d in ipairs(DIRS) do LAMPES[i].dir = d end
        end
        render.SetLocalModelLights(LAMPES)
        return
    end
    render.ResetModelLighting(0.5 * k, 0.5 * k, 0.52 * k)
    render.SetModelLighting(BOX_TOP, 1.3 * k, 1.26 * k, 1.18 * k)
    render.SetModelLighting(BOX_LEFT, 0.95 * k, 0.95 * k, 0.98 * k)
    render.SetModelLighting(BOX_RIGHT, 0.95 * k, 0.95 * k, 0.98 * k)
    render.SetModelLighting(BOX_FRONT, 0.7 * k, 0.7 * k, 0.72 * k)
    render.SetModelLighting(BOX_BACK, 0.5 * k, 0.5 * k, 0.52 * k)
end

local function Dessiner3D(ent, pos, ang, fov, x, y, w, h, clip, alpha, lumiere, modele_att, troisLampes, lacetCamera)
    if clip then render.SetScissorRect(clip[1], clip[2], clip[3], clip[4], true) end
    cam.Start3D(pos, ang, fov, x, y, w, h, 1, 4000)
        -- profondeur du rectangle remise a zero : sinon un apercu dessine plus tot au
        -- meme endroit (la grande caisse sous la roulette) masque celui-ci (vu en jeu)
        render.ClearDepth()
        Studio(lumiere, troisLampes, lacetCamera)
        render.SetBlend(alpha or 1)
        ent:DrawModel()
        DessinerAccessoire(ent, modele_att)
        if troisLampes then render.SetLocalModelLights() end   -- sinon elles eclairent le modele suivant
        render.SetBlend(1)
        render.SuppressEngineLighting(false)
    cam.End3D()
    if clip then render.SetScissorRect(0, 0, 0, 0, false) end
end

-- A appeler depuis un Paint : x, y, w, h en coordonnees ECRAN. clip = {x1, y1, x2, y2}
-- (ecran) pour ne pas deborder d'une zone qui defile (la 3D ignore le decoupage VGUI).
-- Les armes longues sont inclinees (roulis de la camera). lacet : rotation autour de
-- l'arme (apercu anime du panneau de detail), en degres.
-- vue (facultatif, visionneuse) : { tangage = degres, zoom = 1 (plus petit = plus pres), roulis = degres }.
function LBDH_Caisses.DessinerSkin(o, x, y, w, h, clip, alpha, lacet, vue)
    -- rien tant que ses modeles et materiaux ne sont pas charges (ils arrivent, voir CHARGEMENT ETALE),
    -- puis l'objet apparait en fondu
    local apparition = Apparition(o)
    if apparition <= 0 then return nil end   -- nil et non false : la visionneuse dirait « apercu indisponible »
    alpha = (alpha or 1) * apparition
    -- camouflage de char : le char lui-meme, avec son paquetage (addon lbdh_blindes)
    if o.genre == "char" or o.genre == "char_nom" then
        if LBDH_Blindes == nil or LBDH_Blindes.DessinerApercu == nil then return false end
        if o.genre == "char_nom" then
            -- Pinceau du peintre : un Sherman d'origine avec un nom d'exemple
            return LBDH_Blindes.DessinerApercu("m4a2", "", x, y, w, h, clip, lacet, "TON NOM") == true
        end
        return LBDH_Blindes.DessinerApercu(o.vehicule, o.camo, x, y, w, h, clip, lacet) == true
    end
    local chemin, skin, camo, echelle, sousmats, modele_att = LBDH_Caisses.RenduSkin(o)
    if not chemin then return false end
    local ent = Modele(chemin)
    if not IsValid(ent) then return false end

    ent:SetSkin(skin)
    ent.CustomCamoTexture = camo
    ent.CustomCamoScale = echelle
    -- le meme modele sert a tous les objets : remise a zero des materiaux remplaces
    ent:SetSubMaterial()
    for i, m in pairs(sousmats or {}) do ent:SetSubMaterial(i, m) end

    local fam = LBDH_Caisses.Familles[o.famille]
    local longue = fam and fam.type ~= "pistolets"
    local centre, recul = Cadrer(chemin, w, h)
    -- un pistolet cadre au plus pres parait enorme a cote d'un fusil : on recule
    if longue then recul = recul * 0.92 else recul = recul * 1.45 end
    if vue then
        -- visionneuse : la camera tourne librement autour du centre de l'arme, les lampes la suivent
        local a, p = math.rad(lacet or 0), math.rad(math.Clamp(vue.tangage or 0, -80, 80))
        local pos = centre + Vector(math.sin(a) * math.cos(p), -math.cos(a) * math.cos(p), math.sin(p)) * (recul * (vue.zoom or 1))
        Dessiner3D(ent, pos, (centre - pos):Angle() + Angle(0, 0, vue.roulis or 0), 45, x, y, w, h, clip, alpha, nil, modele_att, true, lacet or 0)
        return true
    end
    if lacet and lacet ~= 0 then
        -- la camera tourne autour du centre de l'arme
        local a = math.rad(lacet)
        local pos = centre + Vector(math.sin(a) * recul, -math.cos(a) * recul, recul * 0.12)
        Dessiner3D(ent, pos, (centre - pos):Angle() + Angle(0, 0, longue and 12 or 0), 45, x, y, w, h, clip, alpha, nil, modele_att, true)
        return true
    end
    Dessiner3D(ent, centre + Vector(0, -recul, 0), Angle(0, 90, longue and 12 or 0), 45, x, y, w, h, clip, alpha, nil, modele_att, true)
    return true
end

-- Apercu anime (panneau de detail, gain) : l'arme tourne lentement. t = CurTime().
function LBDH_Caisses.DessinerVisuelAnime(o, sx, sy, w, h, clip, alpha, lx, ly, t)
    if o.type == "skin" then
        return LBDH_Caisses.DessinerSkin(o, sx, sy, w, h, clip, alpha, math.sin((t or CurTime()) * 0.7) * 28)
    end
    return LBDH_Caisses.DessinerVisuel(o, sx, sy, w, h, clip, alpha, lx, ly)
end

-- Prop quelconque (caisses) en vue 3/4, qui oscille doucement. cadre = 1 : la boite
-- englobante remplit le rectangle.
LBDH_Caisses.Props = LBDH_Caisses.Props or {}
function LBDH_Caisses.DessinerProp(chemin, x, y, w, h, clip, lacet, cadre, alpha)
    local ent = LBDH_Caisses.Props[chemin]
    if not IsValid(ent) then
        if not LBDH_Caisses.ModelePret(chemin) then return nil end
        ent = ClientsideModel(chemin, RENDERGROUP_OPAQUE)
        if not IsValid(ent) then return false end
        ent:SetNoDraw(true)
        ent:SetPos(Vector(0, 0, 0))
        LBDH_Caisses.Props[chemin] = ent
    end
    ent:SetAngles(Angle(0, lacet or 0, 0))
    ent:SetupBones()
    local mn, mx = ent:GetModelBounds()
    local centre = (mn + mx) / 2
    local rayon = (mx - mn):Length() / 2
    local dir = Vector(1, -1.25, 0.7):GetNormalized()
    local fov = 30
    local dist = rayon / math.sin(math.rad(fov / 2)) * (cadre or 1) * math.max(1, h / w)
    -- une caisse « eteinte » (bientot) est dessinee dans l'ombre, pas en transparence
    local lumiere = (alpha and alpha < 1) and (0.25 + 0.5 * alpha) or 1
    Dessiner3D(ent, centre + dir * dist, (-dir):Angle(), fov, x, y, w, h, clip, 1, lumiere)
    return true
end

-- Uniforme d'apparat (modele du PNJ Intendant), de face, en pied.
function LBDH_Caisses.DessinerTenue(x, y, w, h, clip, alpha)
    local chemin = LBDH_Caisses.Config.PNJModele
    local ent = LBDH_Caisses.Props[chemin]
    if not IsValid(ent) then
        if not LBDH_Caisses.ModelePret(chemin) then return nil end
        ent = ClientsideModel(chemin, RENDERGROUP_OPAQUE)
        if not IsValid(ent) then return false end
        ent:SetNoDraw(true)
        ent:SetPos(Vector(0, 0, 0))
        ent:SetAngles(Angle(0, 25, 0))
        local s = ent:LookupSequence("pose_standing_02")
        if not s or s < 0 then s = ent:LookupSequence("idle_all_01") end
        if s and s >= 0 then ent:ResetSequence(s) end
        ent:SetCycle(0)
        LBDH_Caisses.Props[chemin] = ent
    end
    ent:SetupBones()
    -- 75 unites de haut : on cadre la hauteur, quelle que soit la largeur de la carte
    local tanV = math.tan(math.rad(22.5)) * (h / w)
    local dist = 42 / tanV
    Dessiner3D(ent, Vector(dist, 0, 36), Angle(0, 180, 0), 45, x, y, w, h, clip, alpha)
    return true
end

-- Arme donnee par un extra (guitare, 28/09) : son modele de monde, s'il existe sur ce client.
function LBDH_Caisses.ModeleArme(o)
    local t = o.arme and weapons.GetStored(o.arme)
    local mdl = t and t.WorldModel
    return isstring(mdl) and mdl ~= "" and mdl or nil
end


-- Visuels dessines (coordonnees LOCALES du panel) --------------------------------
local function Plaque(x, y, w, h, alpha)
    local ST = LBDH_Caisses.Style
    local pw, ph = w * 0.78, math.min(ST.S(44), h * 0.5)
    local px, py = x + (w - pw) / 2, y + (h - ph) / 2
    ST.Lueur(x + w / 2, y + h / 2, pw * 1.4, ph * 3, Color(245, 184, 61), 60 * alpha)
    ST.Cadre(px, py, pw, ph, ST.S(6), Color(38, 27, 12, 255 * alpha), Color(245, 184, 61, 160 * alpha))
    local police = ST.Police(11, 800)
    surface.SetFont(police)
    if surface.GetTextSize("« dit le Renard »") <= pw - ST.S(8) then
        draw.SimpleText("« dit le Renard »", police, x + w / 2, py + ph / 2, Color(255, 217, 138, 255 * alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    else
        -- vignette trop petite (fil EN DIRECT) : un trait grave a la place du texte
        surface.SetDrawColor(255, 217, 138, 200 * alpha)
        surface.DrawRect(px + pw * 0.2, py + ph / 2 - 1, pw * 0.6, 2)
    end
end

local function Lot(o, x, y, w, h, alpha)
    local ST = LBDH_Caisses.Style
    if o.lot == "niveaux" then
        -- galons de promotion (un par niveau) et « +N »
        local d = math.min(w, h) * 0.5
        local cx, cy = x + w / 2, y + h / 2 - d * 0.10
        local laiton = Color(214, 184, 120, 255 * alpha)
        ST.Lueur(cx, cy, d * 2.4, d * 2.0, Color(214, 184, 120), 50 * alpha)
        draw.NoTexture()
        surface.SetDrawColor(laiton)
        local n = math.Clamp(o.valeur or 1, 1, 3)
        local ep, pas = d * 0.13, d * 0.24
        for i = 0, n - 1 do
            local oy = cy - (n - 1) * pas / 2 + i * pas
            -- chevron « ^ » : deux bandes epaisses (sommets dans le sens horaire)
            surface.DrawPoly({ { x = cx - d * 0.5, y = oy + d * 0.28 }, { x = cx, y = oy - d * 0.10 }, { x = cx, y = oy - d * 0.10 + ep }, { x = cx - d * 0.5, y = oy + d * 0.28 + ep } })
            surface.DrawPoly({ { x = cx, y = oy - d * 0.10 }, { x = cx + d * 0.5, y = oy + d * 0.28 }, { x = cx + d * 0.5, y = oy + d * 0.28 + ep }, { x = cx, y = oy - d * 0.10 + ep } })
        end
        if ST.V3() then
            -- v3 (07/11, vérif v3) : d est deja en pixels ECRAN, ST.Titre le remettait a l'echelle (deux fois en 1440p) ;
            -- et ST.Texte passe par le rendu en double (le direct tombait sur 18 px, interdit en Manrope)
            local k = (ST.k or 1) * (ST.Design.echelle or 1)
            ST.Texte("+" .. n, ST.Titre(math.max(9, d * 0.34 / k), 700), cx, y + h / 2 + d * 0.62, laiton, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        else
            draw.SimpleText("+" .. n, ST.Titre(math.max(12, math.floor(d * 0.34)), 700), cx, y + h / 2 + d * 0.62, laiton, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    elseif o.lot == "medaille" then
        -- medaille pendue a son ruban
        local d = math.min(w, h) * 0.34
        local cx, cy = x + w / 2, y + h / 2 + d * 0.30
        ST.Lueur(cx, cy, d * 3, d * 3, Color(245, 184, 61), 55 * alpha)
        draw.NoTexture()
        local rw = d * 0.7
        surface.SetDrawColor(150, 30, 34, 255 * alpha)
        surface.DrawRect(cx - rw / 2, cy - d * 1.55, rw, d * 0.95)
        surface.SetDrawColor(235, 225, 200, 255 * alpha)
        surface.DrawRect(cx - rw * 0.12, cy - d * 1.55, rw * 0.24, d * 0.95)
        draw.RoundedBox(d / 2, cx - d / 2, cy - d / 2, d, d, Color(214, 170, 80, 255 * alpha))
        draw.RoundedBox(d * 0.35, cx - d * 0.35, cy - d * 0.35, d * 0.7, d * 0.7, Color(170, 120, 45, 255 * alpha))
        ST.Eclat(cx, cy, d * 0.42, 0.9 * alpha, Color(250, 225, 150))
        draw.NoTexture()
    elseif o.lot == "xp" then
        local d = math.min(w, h) * 0.62
        draw.RoundedBox(d / 2, x + (w - d) / 2, y + (h - d) / 2, d, d, Color(60, 120, 220, 200 * alpha))
        draw.SimpleText("XP", ST.Police(18, 900), x + w / 2, y + h / 2, Color(235, 242, 255, 255 * alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    else
        -- pile de pieces
        local d = math.min(w, h) * 0.42
        for i = 3, 0, -1 do
            ST.Piece(x + w / 2 - d / 2 + (i % 2) * d * 0.25, y + h / 2 - d / 2 + i * d * 0.16 - d * 0.2, d)
        end
    end
end

-- Visuel d'un objet. sx, sy, w, h = rectangle ECRAN (3D) ; lx, ly = meme coin en
-- coordonnees locales (dessins 2D).
function LBDH_Caisses.DessinerVisuel(o, sx, sy, w, h, clip, alpha, lx, ly)
    alpha = alpha or 1
    if o.type == "skin" then
        return LBDH_Caisses.DessinerSkin(o, sx, sy, w, h, clip, alpha)
    elseif o.extra == "tenue" then
        return LBDH_Caisses.DessinerTenue(sx, sy, w, h, clip, alpha)
    elseif o.extra == "titre" then
        Plaque(lx, ly, w, h, alpha)
    elseif o.extra and LBDH_Caisses.DessinerObjetImage and LBDH_Caisses.DessinerObjetImage(o.extra, sx, sy, w, h, clip, alpha) then
        -- objet en image (02/10 soir : la guitare, « l'image est mal faite » — le modele tenu en main, vu d'en haut,
        -- remplace par un rendu du vrai modele ; sans l'image du pack, le modele comme avant)
        return true
    elseif o.arme then
        local mdl = LBDH_Caisses.ModeleArme(o)
        if not mdl then return false end
        return LBDH_Caisses.DessinerProp(mdl, sx, sy, w, h, clip, 90, 0.9, alpha)
    elseif o.type == "lot" then
        Lot(o, lx, ly, w, h, alpha)
    end
    return true
end


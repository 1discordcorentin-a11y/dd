-- oink.industries
-- lua source: addons/lbdh_blindes/lua/lbdh_blindes/cl_blindes.lua
--[[
    LBDH - Blindes : CLIENT

    - Paquetages 3D : modeles client (ClientsideModel) accroches aux os des chars camoufles
      proches (FollowBone). Aucun objet serveur : ils ne bloquent ni obus ni balles.
      Caches pour l'equipage en vue a la premiere personne (ils masqueraient les visees).
    - Habillage 3D (25/09) : kit pose par-dessus n'importe quelle peinture (NW2 « lbdh_habillage »). Ses pieces
      taillees dans l'atlas du char (jupes, maillons) recopient la peinture du char, ses decors peints (caisses,
      jerricans) prennent sa teinte (proxy LbdhTeinte, B.Teintes).
    - Menu !camo (variante A, 25/09) : apercu 3D du choix, onglets camouflages / peintures d'usine / habillage 3D / nom.
      Il est dans cl_menu.lua depuis le 10/11 (refait avec LimuleLib v3) ; ce fichier garde l'apercu 3D qu'il dessine.
    - Apercu d'un camouflage de char pour l'Intendance (LBDH_Blindes.DessinerApercu).
]]

local B = LBDH_Blindes

local DISTANCE = 3500 * 3500
local DISTANCE_NOM = 2500 * 2500
-- jusqu'a 80 objets par char : creation etalee (budget par passage) et interrupteur pour les petites configurations
local BUDGET = 40
local objets_actifs = CreateClientConVar("lbdh_blindes_objets", "1", true, false, "Afficher les objets 3D des camouflages de chars (0 = non)")
B.Actifs = B.Actifs or {} -- [char] = { cle = camo|habillage, vid, kit = liste, objets = { ClientsideModel }, suivant = index }

-- Decors des habillages : zones peintes marquees dans l'alpha de la texture ($blendtintbybasealpha), multipliees
-- par $color2. Chaque objet porte la teinte de son char (lbdh_teinte) ; sans elle, la teinte d'Enlisted du VMT.
matproxy.Add({
    name = "LbdhTeinte",
    init = function(self, mat, values)
        self.ResultTo = values.resultvar
        self.Defaut = mat:GetVector(values.resultvar) or Vector(1, 1, 1)
    end,
    bind = function(self, mat, ent)
        -- toujours ecrire : la valeur d'un materiau partage resterait celle du dernier objet dessine
        mat:SetVector(self.ResultTo, IsValid(ent) and ent.lbdh_teinte or self.Defaut)
    end,
})

-- Teinte de base de la peinture que porte le char (camouflage pose, sinon son skin d'usine)
local function TeinteDe(ent, vid)
    local t = B.Teintes and B.Teintes[vid]
    if not t then return nil end
    return t[ent:GetNW2String("lbdh_camo", "")] or t[ent:GetSkin()] or t[0]
end

-- Materiau que le char montre sur un slot : notre sous-materiau, sinon celui de son skin d'usine
local function PeintureDuSlot(ent, vid, slot)
    local sous = ent:GetSubMaterial(slot)
    if sous ~= "" then return sous end
    local sk = ent:GetSkin()
    local f = sk ~= 0 and B.Familles and B.Familles[vid] and B.Familles[vid][sk]
    return f and f[slot] or ""
end

local function NomMateriau(m)
    return (string.gsub(string.lower(string.gsub(m, "\\", "/")), "/+", "/"))
end

-- Kit « de remplacement » (Fury) : un modele complet au squelette du char, fusionne par bonemerge, et le char
-- Gredwitch rendu invisible par ses sous-materiaux. Toujours affiche (sinon on ne verrait que les chenilles).
local fusions = setmetatable({}, { __mode = "k" })
local EstFusion
-- camouflage de remplacement (modele complet bonemerge) : nom et logo se poseraient sur la caisse Gredwitch invisible
function B.EstRemplace(vid, camo)
    return vid ~= nil and camo ~= nil and camo ~= "" and EstFusion(B.KitDe(vid, camo)) or false
end

function EstFusion(kit)
    if not kit then return false end
    local f = fusions[kit]
    if f == nil then
        f = false
        for _, it in ipairs(kit) do
            if it.f then f = true break end
        end
        fusions[kit] = f
    end
    return f
end
B.EstFusion = EstFusion

local BLANC = Vector(1, 1, 1)
-- chenilles Gredwitch : materiau cree pour chaque char (defilement), teinte seulement sur ce char
local function TeinterChenilles(ent, v)
    for _, cle in ipairs({ "wheel_left_mat", "wheel_right_mat" }) do
        local m = ent[cle]
        if m and not m:IsError() then m:SetVector("$color2", v) end
    end
end

-- chenilles Gredwitch non separees : le materiau de defilement est pose UNE fois cote client a l'apparition du char
-- (gred.TankInitTracks). Un sous-materiau venu du serveur (camouflage pose ou retire) l'ecrase et fige les chenilles
-- (vu le 19/09) : on le remet. Jamais sur une chenille « _dead » (char detruit).
local function RetablirChenilles(ent)
    if ent.SeparateTracks then return end
    for _, c in ipairs({ { "LeftTrackID", "wheel_left_mat" }, { "RightTrackID", "wheel_right_mat" } }) do
        local id, m = ent[c[1]], ent[c[2]]
        if id and m and not m:IsError() then
            local actuel = ent:GetSubMaterial(id)
            if actuel == "" or string.find(actuel, "lbdh_blindes", 1, true) then
                ent:SetSubMaterial(id, "!" .. m:GetName())
            end
        end
    end
end

local function Detruire(ent)
    local etat = B.Actifs[ent]
    if not etat then return end
    for _, o in ipairs(etat.objets) do
        if IsValid(o) then o:Remove() end
    end
    if etat.chenilles and IsValid(ent) then TeinterChenilles(ent, BLANC) end
    B.Actifs[ent] = nil
end

local function Construire(ent, kit, cle, vid)
    B.Actifs[ent] = { cle = cle, vid = vid, kit = kit, objets = {}, suivant = 1 }
end

-- kit du camouflage puis kit de l'habillage (tables nouvelles seulement a un changement de choix)
local function Assembler(kit, kit_hab)
    if not kit_hab then return kit end
    if not kit then return kit_hab end
    local tout = {}
    for _, it in ipairs(kit) do tout[#tout + 1] = it end
    for _, it in ipairs(kit_hab) do tout[#tout + 1] = it end
    return tout
end

-- slots de l'objet dont le materiau est un materiau du char : { { slot de l'objet, slot du char }, ... }
local function Miroirs(ent, etat, o)
    if not etat.mats_char then
        etat.mats_char = {}
        for j, m in ipairs(ent:GetMaterials()) do etat.mats_char[NomMateriau(m)] = j - 1 end
    end
    local liste
    for k, m in ipairs(o:GetMaterials()) do
        local j = etat.mats_char[NomMateriau(m)]
        if j then
            liste = liste or {}
            liste[#liste + 1] = { k - 1, j }
        end
    end
    return liste
end

-- a chaque passage : peinture du char recopiee sur les pieces taillees dans son atlas, teinte sur les decors
local function Suivre(ent, etat)
    local teinte = TeinteDe(ent, etat.vid)
    for _, o in ipairs(etat.objets) do
        if IsValid(o) and not o.lbdh_fusion then
            o.lbdh_teinte = teinte
            for _, p in ipairs(o.lbdh_miroirs or {}) do
                local voulu = PeintureDuSlot(ent, etat.vid, p[2])
                if o.lbdh_sous[p[1]] ~= voulu then
                    o:SetSubMaterial(p[1], voulu)
                    o.lbdh_sous[p[1]] = voulu
                end
            end
        end
    end
end

-- Le moteur eclaire un modele depuis son origine. Celle d'un objet pose sur l'os de caisse (ou sur l'entite) est au
-- ras du sol, voire dessous : sacs et jupes du M18 NOIRS en jeu (origine 0,9 u sous le sol, 28/09), et ni
-- $illumposition ni render.SetLightingOrigin dans un RenderOverride n'y changeaient rien. On deplace donc l'origine
-- de l'objet au centre du char et on redessine la geometrie a sa place (matrice de rendu), boite de rendu comprise.
-- d : centre du char dans le repere de l'objet. Le repere vertical des modeles varie selon l'os : on ne le devine pas.
local function Recentrer(ent, o, d)
    local m = Matrix()
    m:Translate(-d)
    o:EnableMatrix("RenderMultiply", m)
    local mn, mx = o:GetModelRenderBounds()
    if mn then o:SetRenderBounds(mn - d, mx - d) end
    local dp = Vector(d)
    dp:Rotate(o:GetLocalAngles())
    o:SetLocalPos(o:GetLocalPos() + dp)
    o.lbdh_a_centrer = nil
end

-- a la creation : repere du parent calcule (l'os 0 et « @entite » suivent le char lui-meme) ; os pas encore pret :
-- au passage suivant, depuis la position reelle de l'objet
local function RecentrerNeuf(ent, o, it, bid)
    local pp, pa
    if it.os == "@entite" or bid == 0 then
        pp, pa = ent:GetPos(), ent:GetAngles()
    else
        local bm = ent:GetBoneMatrix(bid)
        if not bm then o.lbdh_a_centrer = true return end
        pp, pa = bm:GetTranslation(), bm:GetAngles()
    end
    local op, oa = LocalToWorld(it.p, it.a, pp, pa)
    Recentrer(ent, o, WorldToLocal(ent:WorldSpaceCenter(), angle_zero, op, oa))
end

-- cree au plus « budget » objets du kit ; rend le budget restant
local function Avancer(ent, etat, budget)
    local kit = etat.kit
    while budget > 0 and etat.suivant <= #kit do
        local it = kit[etat.suivant]
        etat.suivant = etat.suivant + 1
        if it.chenilles then
            etat.chenilles = Vector(it.chenilles[1], it.chenilles[2], it.chenilles[3])
        elseif it.f and not file.Exists(it.m, "GAME") then
            -- modele de remplacement absent (contenu pas encore telecharge) : on remontre le char d'origine
            -- chez ce joueur plutot qu'un char invisible
            ent:SetSubMaterial()
        else
            local o = ClientsideModel(it.m, RENDERGROUP_OPAQUE)
            if IsValid(o) then
                if it.e and it.e ~= 1 then o:SetModelScale(it.e, 0) end
                if it.c then o:SetColor(Color(it.c[1], it.c[2], it.c[3])) end
                if it.f then
                    o:SetParent(ent)
                    o:AddEffects(EF_BONEMERGE)
                    o.lbdh_fusion = true
                elseif it.os == "@entite" then
                    -- piece de caisse dans le repere du char (drapeaux) : sans os, meme repere sur tous les chars
                    o:SetParent(ent)
                    o:SetLocalPos(it.p)
                    o:SetLocalAngles(it.a)
                    RecentrerNeuf(ent, o, it, 0)
                    o:SetNoDraw(etat.cache == true)
                    o.lbdh_miroirs = nil
                    o.lbdh_sous = {}
                else
                    local bid = ent:LookupBone(it.os) or 0
                    o:FollowBone(ent, bid)
                    o:SetLocalPos(it.p)
                    o:SetLocalAngles(it.a)
                    RecentrerNeuf(ent, o, it, bid)
                    o:SetNoDraw(etat.cache == true)
                    o.lbdh_miroirs = Miroirs(ent, etat, o)
                    o.lbdh_sous = {}
                end
                etat.objets[#etat.objets + 1] = o
            end
        end
        budget = budget - 1
    end
    return budget
end

local function MettreAJour()
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    local oeil = lp:EyePos()
    local occupe = lp.GetSimfphys and lp:GetSimfphys() or NULL
    local premiere = IsValid(occupe) and not lp:ShouldDrawLocalPlayer()

    local noms = {}
    local budget = BUDGET
    local afficher = objets_actifs:GetBool()
    for _, ent in ipairs(ents.FindByClass("gmod_sent_vehicle_fphysics_base")) do
        if not ent:IsDormant() then RetablirChenilles(ent) end
        local camo = ent:GetNW2String("lbdh_camo", "")
        local hab = ent:GetNW2String("lbdh_habillage", "")
        local vid = (camo ~= "" or hab ~= "") and B.VehiculeDe(ent) or nil
        local kit = vid and camo ~= "" and B.KitDe(vid, camo) or nil
        local fusion = EstFusion(kit)
        -- Les habillages restent visibles par-dessus les modèles de remplacement
        -- (Rhino, Fury, etc.) : ils sont assemblés dans la même passe de rendu.
        local kit_hab = vid and hab ~= "" and B.KitDe(vid, hab) or nil
        local nom = ent:GetNW2String("lbdh_nom", "")
        -- pas de nom peint sur un char remplace : ses plaques sont celles de la caisse Gredwitch, invisible
        if nom ~= "" and not fusion and not ent:IsDormant() and ent:GetPos():DistToSqr(oeil) < DISTANCE_NOM then
            local vidn = B.VehiculeDe(ent)
            if vidn and B.Plaques and B.Plaques[vidn] then noms[#noms + 1] = { ent = ent, nom = nom, vid = vidn } end
        end
        local proche = not ent:IsDormant() and (fusion or (afficher and ent:GetPos():DistToSqr(oeil) < DISTANCE))
        local etat = B.Actifs[ent]
        if (kit or kit_hab) and proche then
            local cle = camo .. "|" .. (kit_hab and hab or "")
            if not etat or etat.cle ~= cle then
                Detruire(ent)
                Construire(ent, Assembler(kit, kit_hab), cle, vid)
                etat = B.Actifs[ent]
            end
            if etat.suivant <= #etat.kit then
                -- le remplacement se construit d'un coup (hors budget) : un char a moitie invisible ne doit pas durer
                if fusion then
                    Avancer(ent, etat, #etat.kit)
                elseif budget > 0 then
                    budget = Avancer(ent, etat, budget)
                end
            end
            if etat.chenilles then TeinterChenilles(ent, etat.chenilles) end
            for _, o in ipairs(etat.objets) do
                if o.lbdh_a_centrer and IsValid(o) then Recentrer(ent, o, o:WorldToLocal(ent:WorldSpaceCenter())) end
            end
            if kit_hab then Suivre(ent, etat) end
            local cacher = premiere and occupe == ent
            if etat.cache ~= cacher then
                for _, o in ipairs(etat.objets) do
                    -- le modele de remplacement reste visible : sans lui il n'y a plus de char
                    if IsValid(o) and not o.lbdh_fusion then o:SetNoDraw(cacher) end
                end
                etat.cache = cacher
            end
        elseif etat then
            Detruire(ent)
        end
    end
    for ent in pairs(B.Actifs) do
        if not IsValid(ent) then Detruire(ent) end
    end
    B.Noms = noms
end

timer.Create("lbdh_blindes_paquetages", 0.5, 0, function()
    local ok, err = pcall(MettreAJour)
    if not ok then ErrorNoHalt("[lbdh_blindes] " .. tostring(err) .. "\n") end
end)

--------------------------------------------------------------------------------
--                        NOM PEINT (Pinceau du peintre)                       --
--------------------------------------------------------------------------------
-- Nom peint : B.DessinerNom est dans cl_peinture.lua (peinture usee « campagne », 25/09).

hook.Add("PostDrawTranslucentRenderables", "lbdh_blindes_noms", function(profondeur, ciel)
    if profondeur or ciel or not B.Noms then return end
    for _, n in ipairs(B.Noms) do
        if IsValid(n.ent) then B.DessinerNom(n.ent, n.vid, n.nom) end
    end
end)

--------------------------------------------------------------------------------
--                                 MENU !camo                                  --
--------------------------------------------------------------------------------
-- Le menu (B.OuvrirMenu, message lbdh_blindes_menu) est dans cl_menu.lua, refait le 10/11 avec LimuleLib v3.

-- Garage (28/10) : choix retenus d'un char, demandes par le parc automobile (realistic_cardealer, cl_parc.lua).
-- B.Garage[vid] = { camo, ids, hab, habs, nom, logo = { l, sommets, maille } | nil } ; hook « LBDH_Blindes_Garage ».
B.Garage = B.Garage or {}
function B.DemanderGarage(vid, atelier)
    net.Start("lbdh_blindes_garage")
    net.WriteString(vid)
    net.WriteBool(atelier == true)
    net.SendToServer()
end
net.Receive("lbdh_blindes_garage", function()
    local vid = net.ReadString()
    local atelier = net.ReadBool()
    local g = { camo = net.ReadString(), ids = {}, habs = {} }
    for i = 1, net.ReadUInt(8) do g.ids[i] = net.ReadString() end
    g.hab = net.ReadString()
    for i = 1, net.ReadUInt(6) do g.habs[i] = net.ReadString() end
    g.nom = net.ReadString()
    local placement = net.ReadString()
    local taille = net.ReadUInt(16)
    local donnees = taille > 0 and net.ReadData(taille) or ""
    if not B.Vehicules[vid] then return end
    local l = placement ~= "" and B.LireLogo(placement) or nil
    local sommets = l and B.DecoderMaille(donnees, l.taille) or nil
    if l and sommets and #sommets >= 3 then g.logo = { l = l, sommets = sommets, maille = B.MailleLogo(l, sommets) } end
    local ancien = B.Garage[vid]
    if ancien and ancien.logo and ancien.logo.maille then ancien.logo.maille:Destroy() end
    B.Garage[vid] = g
    if atelier then
        B.OuvrirMenu(vid, g.camo, g.ids, true, g.nom, g.hab, g.habs, "", { onglet = 4, logo = g.logo })
    end
    hook.Run("LBDH_Blindes_Garage", vid, g)
end)

--------------------------------------------------------------------------------
--                          APERCU (Intendance)                                --
--------------------------------------------------------------------------------
B.Apercus = B.Apercus or {} -- [vid] = { char, objets = { [camo kit] = {...} } }

local function ModeleApercu(vid)
    local a = B.Apercus[vid]
    if a and IsValid(a.char) then return a end
    local v = B.Vehicules[vid]
    local ent = ClientsideModel(v.modele, RENDERGROUP_OPAQUE)
    if not IsValid(ent) then return nil end
    ent:SetNoDraw(true)
    ent:SetPos(Vector(0, 0, 0))
    ent:SetAngles(Angle(0, 0, 0))
    ent:SetSkin(0)
    ent:SetupBones()
    a = { char = ent, kits = {} }
    B.Apercus[vid] = a
    return a
end

local function ObjetsKit(a, kit, cle)
    local liste = a.kits[cle]
    if liste then return liste end
    liste = {}
    a.char:SetupBones()
    for _, it in ipairs(kit) do
        local o = (it.m and not it.chenilles) and ClientsideModel(it.m, RENDERGROUP_OPAQUE) or nil
        if IsValid(o) then
            o:SetNoDraw(true)
            if it.e and it.e ~= 1 then o:SetModelScale(it.e, 0) end
            if it.f then
                o:SetParent(a.char)
                o:AddEffects(EF_BONEMERGE)
            else
                local bid = a.char:LookupBone(it.os) or 0
                local bm = a.char:GetBoneMatrix(bid)
                local bp, ba = Vector(), Angle()
                if bm then bp, ba = bm:GetTranslation(), bm:GetAngles() end
                -- comme en jeu : l'os n0 (FollowBone) et « @entite » suivent le char lui-meme
                if it.os == "@entite" or bid == 0 then bp, ba = a.char:GetPos(), a.char:GetAngles() end
                local p, an = LocalToWorld(it.p, it.a, bp, ba)
                o:SetPos(p)
                o:SetAngles(an)
            end
            o:SetupBones()
            o.lbdh_couleur = it.c
            liste[#liste + 1] = o
        end
    end
    a.kits[cle] = liste
    return liste
end

-- A appeler depuis un Paint : rectangle ECRAN. lacet : rotation autour du char (degres).
-- hab (facultatif, menu !camo) : habillage 3D pose par-dessus ; camo peut etre une peinture d'usine « usine:<n> »
-- logo (facultatif) : { l = placement, maille } dessine sur l'apercu ; visee (facultatif) : { x, y, forme } point
-- clique dans le panneau, resolu PENDANT le rendu (seul moment ou les matrices d'os sont justes) -> visee.resultat.
-- vue (facultatif, menu !camo) : { zoom = distance relative, tangage = degres, dx, dy = decalage lateral / vertical
-- de la cible en unites } ; on y ecrit vue.echelle = pixels par unite a la profondeur de la cible.
-- Decor du parc automobile : vue.camera(mn, mx) -> pos, ang, fov remplace la camera d'orbite ; vue.lumiere(ang)
-- remplace l'eclairage ; vue.sol(mn, mx) dessine sous le char (ombre), avant lui.
function B.DessinerApercu(vid, camo, x, y, w, h, clip, lacet, nom, hab, logo, visee, vue)
    local a = ModeleApercu(vid)
    if not a then return false end
    local ent = a.char
    ent:SetSubMaterial()
    local usine = B.NumeroUsine and B.NumeroUsine(vid, camo) or nil
    ent:SetSkin(usine or 0)
    if not usine then
        for idx, mat in pairs(B.Materiaux[vid .. ":" .. camo] or {}) do ent:SetSubMaterial(idx, mat) end
    end
    local kit = B.KitDe(vid, camo)
    local objets = kit and ObjetsKit(a, kit, B.Camo(vid, camo).kit) or {}
    if hab and hab ~= "" and B.KitDe(vid, hab) then
        -- copie : la liste d'ObjetsKit est gardee en cache par kit
        local tous = {}
        for _, o in ipairs(objets) do tous[#tous + 1] = o end
        for _, o in ipairs(ObjetsKit(a, B.KitDe(vid, hab), B.Camo(vid, hab).kit)) do
            -- pieces taillees dans l'atlas du char (jupes) : la peinture montree par le char
            for k, m in ipairs(o:GetMaterials()) do
                for j, mc in ipairs(ent:GetMaterials()) do
                    if NomMateriau(mc) == NomMateriau(m) then
                        local sous = ent:GetSubMaterial(j - 1)
                        local f = usine and B.Familles and B.Familles[vid] and B.Familles[vid][usine]
                        o:SetSubMaterial(k - 1, sous ~= "" and sous or (f and f[j - 1]) or "")
                    end
                end
            end
            tous[#tous + 1] = o
        end
        objets = tous
    end

    local mn, mx = ent:GetRenderBounds()
    local centre = (mn + mx) * 0.5
    local rayon = (mx - mn):Length() * 0.5
    local ang = Angle(vue and vue.tangage or 18, 215 + (lacet or 0), 0)
    local dist = rayon / math.tan(math.rad(20)) * math.max(1, h / w) * 0.95 * (vue and vue.zoom or 1)
    local cible = centre
    if vue then cible = centre + ang:Right() * (vue.dx or 0) + ang:Up() * (vue.dy or 0) end
    local pos = cible - ang:Forward() * dist
    local fov = 40
    if vue and vue.camera then
        pos, ang, fov = vue.camera(mn, mx)
        dist = math.max(1, (centre - pos):Dot(ang:Forward()))
    end

    if clip then render.SetScissorRect(clip[1], clip[2], clip[3], clip[4], true) end
    cam.Start3D(pos, ang, fov, x, y, w, h, 4, 8000)
        render.ClearDepth()
        render.SuppressEngineLighting(true)
        render.SetLightingOrigin(centre)
        if vue and vue.lumiere then
            vue.lumiere(ang)
        else
            render.ResetModelLighting(0.42, 0.43, 0.46)
            render.SetModelLighting(BOX_TOP, 1.05, 1.02, 0.96)
            render.SetModelLighting(BOX_BOTTOM, 0.2, 0.2, 0.18)
        end
        if vue and vue.sol then vue.sol(mn, mx) end
        ent:DrawModel()
        -- pièces dessinées par l'appelant à la place du char (chenilles séparées des chars Gredwitch, parc)
        if vue and vue.apres then vue.apres(ent) end
        if vue then
            -- pixels par unite a la distance de la cible, avec la convention de la visee (ToScreen rend ici des
            -- coordonnees plein ecran, pas celles du panneau)
            local d0, d1 = util.AimVector(ang, fov, w / 2, h / 2, w, h), util.AimVector(ang, fov, w / 2 + 10, h / 2, w, h)
            local ecart = math.acos(math.Clamp(d0:Dot(d1), -1, 1))
            vue.echelle = ecart > 0 and 10 / (dist * math.tan(ecart)) or 1
        end
        -- matrices des os au repos (justes seulement pendant un rendu) : projection du logo dans le menu
        if not a.matrices then
            a.matrices = {}
            for k = 0, ent:GetBoneCount() - 1 do a.matrices[k] = ent:GetBoneMatrix(k) end
        end
        local teintes = B.Teintes and B.Teintes[vid]
        local teinte = teintes and (teintes[camo] or teintes[usine or 0] or teintes[0]) or nil
        for _, o in ipairs(objets) do
            o.lbdh_teinte = teinte
            local c = o.lbdh_couleur
            if c then render.SetColorModulation(c[1] / 255, c[2] / 255, c[3] / 255) end
            o:DrawModel()
            if c then render.SetColorModulation(1, 1, 1) end
        end
        render.SuppressEngineLighting(false)
        -- lumiere de l'apercu (dessus 1,05, ambiance 0,43) : la peinture suit la tole comme le char
        local function Lumiere(n) return math.Clamp(0.62 + 0.3 * n.z, 0.35, 0.95) end
        if nom then B.DessinerNom(ent, vid, nom, Lumiere) end
        if logo and logo.l and logo.maille and B.DessinerLogo and not EstFusion(kit) then B.DessinerLogo(ent, logo.l, logo.maille, Lumiere) end
        if visee and visee.forme and not visee.resultat then
            local dir = util.AimVector(ang, fov, visee.x, visee.y, w, h)
            local hit, n, b = B.ViserForme(ent, visee.forme, pos, dir)
            visee.resultat = hit and { hit = hit, n = n, b = b, bm = ent:GetBoneMatrix(b), droite = ang:Right(), dir = dir } or false
        end
    cam.End3D()
    if clip then render.SetScissorRect(0, 0, 0, 0, false) end
    return true
end


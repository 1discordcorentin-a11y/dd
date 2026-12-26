-- oink.industries
-- lua source: addons/limule_kits/lua/limkits/client/cl_menu_v3_scene.lua
--[[ limule_kits : armurerie, le soldat en 3D et les images des armes (disposition validée le 08/11, fond uni).
     Le dessin de l'interface ne passe que par les primitives de LimuleLib v3 (UI.Colors, UI.RoundRect, UI.Text,
     UI.DrawIcon) ; le soldat est la scène 3D de la lib (LimuleUIScene, 3.0.3 ; avant : DModelPanel plein
     écran, fond UI.Colors.Bg, décalé au quart gauche, l'arme choisie dans la main droite comme à la troisième
     personne) et les modèles des armes dessinés dans les cartes quand leur image manque (V.DrawArme3D).
     Pas de décor, pas de flou, pas de matériau du jeu. La lueur derrière le soldat est celle des fenêtres de la
     lib (Limule.Paint) ; sans elle, le fond reste uni.
     Les cartes, les blocs et le bouton de validation sont dans cl_menu_v3.lua. ]]

LimKits = LimKits or {}
LimKits.V3 = LimKits.V3 or {}
local V = LimKits.V3

local function S(v) return Limule.UI.S(v) end

-- === Réglages (modifiables en direct sur le test, puis gravés ici) =============================================
V.R = V.R or {
    fx = 0.2,       -- position du soldat, fraction de la largeur
    dist = 1.62,    -- recul de la caméra (hauteur du soldat ≈ 1/dist de l'écran)
    lueur = 0.22,   -- part d'Accent dans la lueur derrière le soldat
    tourne = 25,    -- yaw du soldat quand il prend une arme
    zoomArme = 0.6,  -- distance de la caméra sur l'arme choisie, en part de la distance en pied
}

-- Réglage en direct depuis le serveur de test (sv_v3_reglage.lua) : set chemin valeur · ouvrir · choisir slot|classe ·
-- capturer nom · fermer. Les chemins visent V.R ou V.CORR_PRISE (ex. « R.fx 0.22 », « CORR_PRISE.ar2.x 3 »).
net.Receive("limkits_v3_reglage", function()
    local action, arg = net.ReadString(), net.ReadString()
    if action == "set" then
        local chemin, val = string.match(arg, "^(%S+)%s+(%S+)$")
        if not chemin then return end
        local t = V
        local parts = string.Explode(".", chemin)
        for i = 1, #parts - 1 do
            t = istable(t[parts[i]]) and t[parts[i]] or nil
            if not t then return end
        end
        t[parts[#parts]] = tonumber(val) or val
        local fr = LimKits.Frame
        if IsValid(fr) and IsValid(fr.soldat) then
            if fr.soldat.Recadrer then
                fr.soldat:InvalidateLayout(true)
                fr.soldat:Recadrer()
                fr.soldat:Montrer(fr.soldat.arme)
            else
                fr.soldat.cadreW = nil -- recadrage (ancien soldat)
                if IsValid(fr.soldat.wm) then fr.soldat:Montrer(fr.soldat.arme) end
            end
        end
    elseif action == "ouvrir" then
        if LimKits.OpenLoadoutMenu then LimKits:OpenLoadoutMenu() end
    elseif action == "choisir" then
        local slot, class = string.match(arg, "^(%S+)|(%S+)$")
        local fr = LimKits.Frame
        if slot and IsValid(fr) and fr.st then V.SetSlot(fr.st, slot, class ~= "nil" and class or nil) end
    elseif action == "fermer" then
        local fr = LimKits.Frame
        if IsValid(fr) and fr.Fermer then fr:Fermer() end
    elseif action == "info" then
        -- État utile au réglage, écrit dans data/ebauche_ui/menus/info.txt (lu depuis le PC).
        local fr = LimKits.Frame
        local l = { "Limule.Paint=" .. tostring(Limule.Paint ~= nil), "ScrW=" .. ScrW() .. "x" .. ScrH(), "S(1)=" .. S(1) }
        if IsValid(fr) and fr.soldat and fr.soldat.obj then
            local o, sc = fr.soldat.obj, fr.soldat.scene
            local c = sc:GetCamera()
            local ch = o:GetWeapon()
            l[#l + 1] = "scene LimuleUIScene : modele=" .. tostring(IsValid(o.ent) and o.ent:GetModel()) .. " dist=" .. math.Round(c.dist, 1) .. " yaw=" .. math.Round(c.yaw, 1)
            l[#l + 1] = "arme=" .. tostring(fr.soldat.arme) .. " modele arme=" .. tostring(ch and IsValid(ch.ent) and ch.ent:GetModel()) .. " hold=" .. tostring(o.weapon and o.weapon.hold) .. " base=" .. tostring(ch and ch.base)
        elseif IsValid(fr) and IsValid(fr.soldat) then
            local m = fr.soldat
            l[#l + 1] = "modele=" .. tostring(m:GetModel()) .. " zoom=" .. tostring(m.zoom) .. " yaw=" .. tostring(m.yaw)
            l[#l + 1] = "arme=" .. tostring(m.arme) .. " hold=" .. tostring(m.wmData and m.wmData.hold) .. " mdl=" .. tostring(m.wmData and m.wmData.mdl)
            if IsValid(m.wm) then
                local id = V.OsMainDroite(m.wm)
                l[#l + 1] = "os main vm=" .. tostring(id and m.wm:GetBoneName(id) or "AUCUN") .. " / joueur=" .. tostring(m:GetEntity():LookupBone("ValveBiped.Bip01_R_Hand"))
                l[#l + 1] = "pos vm=" .. tostring(m.wm:GetPos()) .. " ang=" .. tostring(m.wm:GetAngles()) .. " scale=" .. tostring(m.wmData.scale)
            end
            local c = V.CORR_PRISE[m.wmData and m.wmData.hold or ""] or V.CORR_PRISE.defaut
            l[#l + 1] = "corr=" .. c.x .. "," .. c.y .. "," .. c.z .. " R.fx=" .. V.R.fx .. " R.dist=" .. V.R.dist
        end
        file.CreateDir("ebauche_ui/menus")
        file.Write("ebauche_ui/menus/info.txt", table.concat(l, "\n"))
    elseif action == "capturer" then
        local n = 0
        hook.Add("PostRenderVGUI", "limkits_v3_capture", function()
            n = n + 1
            if n < 3 then return end
            hook.Remove("PostRenderVGUI", "limkits_v3_capture")
            file.CreateDir("ebauche_ui/menus")
            file.Write("ebauche_ui/menus/" .. arg .. ".jpg", render.Capture({ format = "jpeg", quality = 92, x = 0, y = 0, w = ScrW(), h = ScrH() }))
        end)
    end
end)

-- === Lueur de la lib ============================================================================================

--[[ Même recette que la lueur des confirmations de la lib (cl_dialog PaintGlow) : un disque de Limule.Paint qui va
     d'une couleur au centre à la couleur du fond au bord, dans un masque arrondi. Sans Limule.Paint (shader absent),
     rien n'est dessiné : le fond reste plat. Couleurs passées par UI.UnGM (les maillages échappent à la correction
     des gris de la lib). ]]
local glowA, glowB, glowPair = Color(0, 0, 0), Color(0, 0, 0), {}
local glowFailed = false
function V.Glow(cx, cy, rx, ry, centre, bord, alpha, mask)
    local P = not glowFailed and Limule.Paint
    if not P then
        if not V.glowAbsentDit then
            V.glowAbsentDit = true
            print("[LimKits] lueur : Limule.Paint absent chez ce client (shader de la lib non chargé), fond plat")
        end
        return
    end
    local UI = Limule.UI
    UI.UnGM(glowA, centre)
    UI.UnGM(glowB, bord)
    local a = math.min(255, math.Round((alpha or 1) * 8) * 32)
    glowA.a, glowB.a = a, a
    glowPair[1], glowPair[2] = glowA, glowB
    if mask then UI.MaskBegin(mask[1], mask[2], mask[3], mask[4], mask[5] or UI.R()) end
    P.startVGUI()
    local ok, err = pcall(P.circles.drawCircle, cx, cy, rx, ry, glowPair, 48)
    P.endVGUI()
    if mask then UI.MaskEnd() end
    if not ok then
        glowFailed = true
        Limule.Log("limule").warn("[LimKits] lueur : %s", tostring(err))
    end
end

-- === L'arme en main =============================================================================

--[[ Prise en main (SWEP.HoldType) -> séquence d'attente du modèle joueur (animations partagées m_anm). ]]
V.SEQ_HOLD = {
    ar2 = "idle_ar2", smg = "idle_smg1", pistol = "idle_pistol", revolver = "idle_revolver", shotgun = "idle_shotgun",
    rpg = "idle_rpg", melee = "idle_melee", melee2 = "idle_melee2", grenade = "idle_grenade", slam = "idle_slam",
    fist = "idle_fist", knife = "idle_knife", crossbow = "idle_crossbow", passive = "idle_passive",
    physgun = "idle_physgun", duel = "idle_dual", camera = "idle_camera", magic = "idle_magic", normal = "idle_all_01",
}

-- Correction de prise par type d'arme (unités, dans le repère de l'arme : x = vers le canon, y = droite, z = haut).
V.CORR_PRISE = {
    ar2 = { x = 3, y = 0, z = -1 }, smg = { x = 2, y = 0, z = -1 }, shotgun = { x = 3, y = 0, z = -1 },
    rpg = { x = 5, y = 0, z = 0 }, crossbow = { x = 8, y = 0, z = -1 },
    pistol = { x = 0, y = 0, z = 0 }, revolver = { x = 0, y = 0, z = 0 },
    defaut = { x = 3, y = 0, z = 0 },
}

--[[ Ce qu'il faut pour dessiner une arme dans la main du soldat, ou nil.
     ARC9 dessine son modèle monde à partir du VIEWMODEL (séquence idle, WorldModelOffset posé sur l'os
     ValveBiped.Bip01_R_Hand, échelle) : on reprend ses réglages (cl_model.lua de la base), donc le rendu est celui
     que les autres joueurs voient. Autre base (TFA, radio, mines) : le modèle monde w_ fusionné aux os (EF_BONEMERGE). ]]
function V.ArmeDonnees(class)
    local t = class and weapons.Get(class)
    if not t then return nil end
    local d = { hold = isstring(t.HoldType) and string.lower(t.HoldType) or "normal" }
    if t.ARC9 then
        d.mdl = t.WorldModelMirror or t.ViewModel
        local o = istable(t.WorldModelOffset) and t.WorldModelOffset or {}
        d.pos = isvector(o.Pos) and o.Pos or Vector(0, 0, 0)
        d.ang = isangle(o.Ang) and o.Ang or Angle(-5, 0, 180)
        d.scale = tonumber(o.Scale) or 1
        d.bg = isstring(t.DefaultBodygroups) and t.DefaultBodygroups or nil
        local a = istable(t.Animations) and t.Animations.idle
        local src = istable(a) and a.Source or "idle"
        if istable(src) then src = src[1] end
        d.seq = src
    else
        d.mdl = t.WorldModel
        d.merge = true
    end
    if not isstring(d.mdl) or d.mdl == "" or not file.Exists(d.mdl, "GAME") then return nil end
    return d
end

-- === Munitions de rechargement =============================================================================

--[[ Les viewmodels ARC9 portent des pièces qui ne servent qu'aux animations de rechargement (clips, lames-chargeurs,
     balles « menu ») : figées au repos, elles flottent à côté de l'arme. On réduit leurs os à zéro, comme le râtelier
     (entities/limkits_armory/cl_armes.lua : liste « cache » par modèle, reprise quand le modèle y figure), sinon
     d'après le nom de l'os. ]]
local cachesRatelier
local function cacheDuRatelier(mdl)
    if cachesRatelier == nil then
        cachesRatelier = {}
        local ok, t = pcall(include, "entities/limkits_armory/cl_armes.lua")
        if ok and istable(t) then
            for _, camp in pairs(t) do
                for _, a in ipairs(camp) do
                    if isstring(a.mdl) and istable(a.cache) then cachesRatelier[string.lower(a.mdl)] = a.cache end
                end
            end
        end
    end
    return cachesRatelier[string.lower(mdl or "")]
end

local MOTS_MUNITIONS = { "bullet", "round", "stripper", "clip", "shell", "cartridge", "menu_" }
function V.CacherMunitions(e, mdl)
    if not IsValid(e) then return end
    local liste = cacheDuRatelier(mdl)
    if liste then
        for _, b in ipairs(liste) do
            local id = e:LookupBone(b)
            if id then e:ManipulateBoneScale(id, vector_origin) end
        end
        return
    end
    for i = 0, (e:GetBoneCount() or 1) - 1 do
        local n = string.lower(e:GetBoneName(i) or "")
        for _, m in ipairs(MOTS_MUNITIONS) do
            if string.find(n, m, 1, true) then
                e:ManipulateBoneScale(i, vector_origin)
                break
            end
        end
    end
end

-- === Image couleur de l'arme (celle de la maquette) ==========================================================

--[[ materials/limkits/armes/<classe>.png : rendu de l'arme détouré (fond transparent), 512 px de large, livré par le
     pack de contenu. V.DrawImageCouleur le pose dans la zone donnée en gardant ses proportions, avec de l'air
     autour ; le plateau dessous est dessiné par l'appelant (UI.RoundRect). Renvoie false si l'image manque
     (repli : modèle 3D). ]]
local imagesCouleur = {}
function V.ImageCouleur(class)
    local m = imagesCouleur[class]
    if m ~= nil then return m or nil end
    m = false
    local path = "limkits/armes/" .. class .. ".png"
    if file.Exists("materials/" .. path, "GAME") then
        -- « smooth » sans « mips » : avec les mips, GMod ramène l'image à une puissance de deux et la déforme.
        local mat = Material(path, "smooth")
        if mat and not mat:IsError() then m = mat end
    end
    imagesCouleur[class] = m
    return m or nil
end

function V.DrawImageCouleur(x, y, w, h, class)
    local mat = V.ImageCouleur(class)
    if not mat then return false end
    -- Image détourée (fond transparent) : elle tient dans 84 % de la largeur et 86 % de la hauteur, proportions gardées.
    local tw, th = mat:Width(), mat:Height()
    if tw <= 0 or th <= 0 then return true end
    local k = math.min(w * 0.84 / tw, h * 0.86 / th)
    local iw, ih = math.floor(tw * k), math.floor(th * k)
    surface.SetMaterial(mat)
    surface.SetDrawColor(255, 255, 255, 255)
    surface.DrawTexturedRect(math.floor(x + (w - iw) / 2), math.floor(y + (h - ih) / 2), iw, ih)
    draw.NoTexture()
    return true
end

-- === Modèles d'armes dans les cartes =====================================================================

--[[ Un ClientsideModel par classe, gardé le temps du menu (V.ViderModeles à la fermeture) : le modèle qu'ARC9
     montre aux autres joueurs (viewmodel + bodygroups par défaut, séquence « menu » ou idle figée), sinon le modèle
     monde. nil si rien n'est dessinable. ]]
local modeles = {}
function V.ModeleArme(class)
    local m = modeles[class]
    if m ~= nil then return m or nil end
    m = false
    local d = V.ArmeDonnees(class)
    if d then
        local e = ClientsideModel(d.mdl, RENDERGROUP_OTHER)
        if IsValid(e) then
            e:SetNoDraw(true)
            if d.bg then e:SetBodyGroups(d.bg) end
            V.CacherMunitions(e, d.mdl)
            local seq = e:LookupSequence("menu")
            if not seq or seq < 0 then
                seq = d.seq
                if not isnumber(seq) then seq = e:LookupSequence(seq or "idle") end
            end
            if seq and seq >= 0 then e:ResetSequence(seq) end
            e:SetCycle(0)
            e:SetPlaybackRate(0)
            e:SetPos(vector_origin)
            e:SetAngles(angle_zero)
            e:SetupBones()
            --[[ Cadrage une fois pour toutes : bornes de tous les os posés (hors pièces réduites à zéro). Les bornes du
                 modèle (GetRenderBounds) sont celles de toute l'animation et rendaient le fusil minuscule. ]]
            local mn, mx, n = nil, nil, 0
            for i = 0, (e:GetBoneCount() or 1) - 1 do
                local m = e:GetBoneMatrix(i)
                if m and m:GetTranslation():LengthSqr() > 0 then
                    local sc = m:GetScale()
                    if not sc or sc:LengthSqr() > 0.01 then
                        local p = e:WorldToLocal(m:GetTranslation())
                        if not mn then mn, mx = Vector(p), Vector(p) else
                            mn.x, mn.y, mn.z = math.min(mn.x, p.x), math.min(mn.y, p.y), math.min(mn.z, p.z)
                            mx.x, mx.y, mx.z = math.max(mx.x, p.x), math.max(mx.y, p.y), math.max(mx.z, p.z)
                        end
                        n = n + 1
                    end
                end
            end
            if not mn or (mx - mn):Length() < 6 then mn, mx = e:GetModelBounds() end
            e.centre = (mn + mx) / 2
            -- Une arme d'épaule fait 30 à 50 unités, un pistolet 10 à 12 : on borne, pour qu'un os lointain (caméra,
            -- racine) ne rende pas l'arme minuscule, ni un os manquant ne la sorte du cadre.
            e.taille = math.Clamp(math.max(mx.x - mn.x, mx.y - mn.y, mx.z - mn.z) * 1.15 + 4,
                (d.hold == "pistol" or d.hold == "revolver") and 18 or 28, 60)
            -- Repère en console (une fois par classe) : à me renvoyer si une arme est mal cadrée.
            print(string.format("[LimKits] carte %s : %s, %d os, taille %.1f, centre %s", class, d.mdl, n, e.taille, tostring(e.centre)))
            m = e
        end
    end
    modeles[class] = m
    return m or nil
end

function V.ViderModeles()
    for _, e in pairs(modeles) do
        if IsValid(e) then e:Remove() end
    end
    modeles = {}
end

--[[ Dessine l'arme de profil dans le rectangle (x, y, w, h) du panneau pnl, tournée de yaw degrés. Éclairage simple
     (ambiance + dessus), sans couleur ajoutée. Renvoie false si la classe n'a pas de modèle. ]]
function V.DrawArme3D(pnl, x, y, w, h, class, yaw)
    local e = V.ModeleArme(class)
    if not e then return false end
    local sx, sy = pnl:LocalToScreen(x, y)
    local fov = 28
    local ratio = w / math.max(1, h)
    -- Distance : la plus grande dimension tient dans la largeur (champ horizontal 4:3 corrigé du ratio), avec 8 % d'air.
    -- 30 % d'air autour de l'arme : rien ne touche les bords de la case.
    local dist = (e.taille * 1.3 / 2) / (math.tan(math.rad(fov / 2)) * math.max(0.75, ratio / (4 / 3) * 0.75))
    e:SetAngles(Angle(0, yaw or 0, 0))
    e:SetPos(vector_origin)
    local centre = e:LocalToWorld(e.centre)
    -- Trois quarts avant, légère plongée : l'arme a du relief au lieu d'un profil plat.
    local cam_pos = centre + Vector(-dist * 0.22, -dist * 0.95, dist * 0.26)
    cam.Start3D(cam_pos, (centre - cam_pos):Angle(), fov, sx, sy, w, h, 1, 4096)
    render.SuppressEngineLighting(true)
    render.SetLightingOrigin(centre)
    render.ResetModelLighting(0.32, 0.32, 0.35)
    render.SetModelLighting(BOX_TOP, 1.25, 1.2, 1.1)
    render.SetModelLighting(BOX_FRONT, 0.55, 0.55, 0.6)
    render.SetModelLighting(BOX_RIGHT, 0.9, 0.88, 0.85)
    render.SetModelLighting(BOX_LEFT, 0.35, 0.36, 0.42)
    render.SetColorModulation(1, 1, 1)
    e:SetupBones()
    e:DrawModel()
    render.SuppressEngineLighting(false)
    cam.End3D()
    return true
end

-- Os de la main droite d'un viewmodel : nom Valve, sinon un os dont le nom évoque la main droite (modèles DOI/Enlisted).
local osMain = {}
function V.OsMainDroite(e)
    local mdl = e:GetModel() or ""
    local id = osMain[mdl]
    if id ~= nil then return id or nil end
    id = e:LookupBone("ValveBiped.Bip01_R_Hand")
    if not id then
        for i = 0, (e:GetBoneCount() or 1) - 1 do
            local n = string.lower(e:GetBoneName(i) or "")
            if string.find(n, "hand", 1, true) and (string.find(n, "r_", 1, true) or string.find(n, "_r", 1, true)
                or string.find(n, "right", 1, true)) and not string.find(n, "finger", 1, true) then
                id = i
                break
            end
        end
    end
    osMain[mdl] = id or false
    return id
end

-- === La scène ====================================================================================

--[[ Depuis la 3.0.3, le soldat est une scène 3D de la lib (LimuleUIScene) : vrai modèle ARC9 en main avec sa
     posture et les mains posées sur l'arme (TPIK), regard qui suit la souris, caméra orbitale avec inertie et
     molette, sol avec ombre douce (sans contour au survol). Le fond uni et la lueur restent ceux du
     08/11 (panneau plein écran derrière) ; la scène n'occupe que la zone du soldat (0 à 40 % de la largeur), donc
     le soldat reste au même endroit (V.R.fx = 0,2). Lib plus ancienne : V.ScenePanelAncien (DModelPanel). ]]
local LARGEUR_SCENE = 0.44 -- part de la largeur de l'écran occupée par la scène du soldat (centré à 22 %)

--[[ Pistolet en main (V.PistoletEnMain, posé le temps de SetWeapon) : on retouche ce que le module ARC9 de la lib
     rend pour l'arme (rien n'est modifié dans les fichiers de la lib, seulement sa réponse) : main droite seule,
     arme 6 unités plus en avant. ]]
local function brancherPistolet()
    local S = Limule.UI and Limule.UI.Scene
    local def = S and S.WeaponBases and S.WeaponBases.arc9
    if not def or def.lbdhPistolet then return end
    local info = def.Info
    def.Info = function(w, safe)
        local i = info(w, safe)
        local r = V.PistoletEnMain and istable(i) and istable(i.place) and i.place.rig
        if r then
            r.noLeft, r.forceLeft = true, nil
            r.pos = (isvector(r.pos) and r.pos or Vector(0, 0, 0)) + Vector(6, 0, 0)
        end
        return i
    end
    def.lbdhPistolet = true
end

--[[ Préchauffage du soldat (13/11, son retour : « 2 secondes avant que le personnage se charge »). En vue à la
     première personne, le modèle du joueur n'est jamais dessiné : ses textures ne sont pas en mémoire vidéo et le
     soldat du menu restait 2 s en noir, le temps que Source les charge. Dès qu'on approche du râtelier, on le
     dessine une fois dans une cible de rendu de 16 px (invisible, ~1 ms) : les textures arrivent avant l'ouverture.
     Une fois par modèle, et le modèle est gardé pour que les textures ne soient pas relâchées. ]]
--[[ Mesuré en jeu le 13/11 : un soldat qui vient d'être créé dans une scène de la lib a le visage NOIR pendant
     environ une seconde (le reste de la tenue est bon), puis il se corrige tout seul. Ce n'est ni le modèle, ni le
     niveau de détail, ni les textures (un DModelPanel montre le visage tout de suite) : c'est propre à chaque
     soldat nouvellement créé. La parade, vérifiée en jeu : garder LE MÊME panneau d'une ouverture à l'autre, en le
     laissant dessiné en tout petit (6 px, presque transparent) dans un coin tant qu'on est près du râtelier. Au
     moment d'ouvrir le menu, il est simplement rattaché et agrandi : le visage est net dès la première image. ]]
local function signature(ply)
    local s = (ply:GetModel() or "") .. "|" .. tostring(ply:GetSkin())
    for i = 0, (ply:GetNumBodyGroups() or 1) - 1 do s = s .. "," .. tostring(ply:GetBodygroup(i)) end
    return s
end

local function garer(fond)
    if not IsValid(fond) then return end
    fond.fr = nil
    fond:SetParent(nil)
    fond:SetVisible(true)
    fond:SetAlpha(3)
    fond:SetSize(6, 6)
    fond:SetPos(0, 0)
    fond:SetMouseInputEnabled(false)
    if IsValid(fond.scene) then fond.scene:SetMouseInputEnabled(false) end
    V.FondGare = fond
end

function V.PrechaufferSoldat()
    local ply = LocalPlayer()
    if not IsValid(ply) or IsValid(LimKits.Frame) then return end
    local f = V.FondGare
    if IsValid(f) and f.sig == signature(ply) then return end
    if IsValid(f) then f:Remove() end
    V.FondGare = nil
    garer(V.ScenePanel(nil, ply))
end

-- Près du râtelier et menu fermé : on garde un soldat prêt ; loin, on le libère.
local PRES = 600 * 600
local prochainTour = 0
hook.Add("Think", "LimKitsPrechaufferSoldat", function()
    local t = RealTime()
    if t < prochainTour then return end
    prochainTour = t + 0.5
    local ply = LocalPlayer()
    if not IsValid(ply) or IsValid(LimKits.Frame) then return end
    local pos = ply:GetPos()
    for _, e in ipairs(ents.FindByClass("limkits_armory")) do
        if IsValid(e) and e:GetPos():DistToSqr(pos) < PRES then
            V.PrechaufferSoldat()
            return
        end
    end
    if IsValid(V.FondGare) then V.FondGare:Remove() V.FondGare = nil end
end)

--[[ Un modèle de vue ARC9 porte aussi les bras du porteur (os ValveBiped) : ils sortent de l'arme et fausseraient
     tout cadrage calculé sur ses os. Vrai pour un os de bras, de main ou de doigt. ]]
local MOTS_BRAS = { "arm", "hand", "finger", "thumb", "wrist", "ulna", "elbow", "clavicle", "shoulder", "spine",
    "pelvis", "neck", "head", "bip01" }
--[[ Arme de poing ? Le type de prise ARC9 ne suffit pas : le Browning Hi-Power est déclaré « ar2 » chez son auteur
     (13/11, son retour), et il se retrouvait tenu comme un fusil. La catégorie du kit fait foi : les 9 armes
     « secondary » sont les pistolets et revolvers. ]]
function V.EstPistolet(class, d)
    local base = LimKits.Config and LimKits.Config.WeaponDatabase and LimKits.Config.WeaponDatabase[class]
    if base and base.category == "secondary" then return true end
    local h = d and d.hold
    return h == "pistol" or h == "revolver" or h == "normal"
end

function V.OsDeBras(nom)
    nom = string.lower(nom or "")
    for _, m in ipairs(MOTS_BRAS) do
        if string.find(nom, m, 1, true) then return true end
    end
    return false
end

function V.ScenePanel(parent, ply, st, fr)
    if not vgui.GetControlTable("LimuleUIScene") then return V.ScenePanelAncien(parent, ply, st, fr) end
    local UI = Limule.UI
    brancherPistolet()

    -- Un soldat tenu prêt près du râtelier (même tenue) : on le reprend tel quel, visage déjà net.
    local pret = V.FondGare
    if IsValid(parent) and IsValid(pret) and pret.sig == signature(ply) then
        V.FondGare = nil
        pret.pret = false
        pret:SetParent(parent)
        pret:SetAlpha(255)
        pret:SetMouseInputEnabled(true)
        if IsValid(pret.scene) then pret.scene:SetMouseInputEnabled(true) end
        pret.fr = fr
        pret:AttacherAuMenu(st, fr)
        return pret
    end

    -- Fond plein écran : uni + lueur derrière le soldat, comme avant.
    local fond = vgui.Create("Panel", parent)
    fond.sig = signature(ply)
    function fond:Paint(w, h)
        local C = UI.Colors
        UI.Rect(0, 0, w, h, C.Bg)
        V.Glow(LARGEUR_SCENE / 2 * w, h * 0.5, w * 0.24, h * 0.62, UI.Mix(C.Bg, C.Accent, V.R.lueur), C.Bg, UI.PanelAlpha and UI.PanelAlpha(self) or 1)
    end

    local scene = vgui.Create("LimuleUIScene", fond)
    scene:UsePreset("portrait")
    scene:SetBackground("none")
    scene:SetRadius(0)
    scene:SetFloor({ shadow = 0.55 })
    scene:SetOutline(false) -- pas de liseré autour du soldat (son retour du 11/11)
    scene:SetLimits({ pitch = { -15, 35 } })
    fond.scene = scene

    local soldat = scene:AddPlayer("soldat", ply, { weapon = false, pose = false })
    soldat:SetStance("normal", "idle")
    soldat:LookAt("mouse", { max = 0.7 })

    --[[ 12/11 (ses captures : yeux exorbités) : la lib vise un point à la distance du soldat sous la souris, donc
         tout près du visage, et les yeux louchent. On rapproche ce point de la caméra (35 % du trajet) : la tête
         tourne pareil, les yeux regardent loin. ]]
    local thinkHover = scene.ThinkHover
    function scene:ThinkHover()
        thinkHover(self)
        if self.mouseTarget and self.camPos and self.mouseTarget ~= self.camPos then
            self.mouseTarget = self.camPos + (self.mouseTarget - self.camPos) * 0.35
        end
    end
    fond.obj = soldat
    fond.yaw = 0

    -- Cadrage : le soldat fait 1 / V.R.dist de la hauteur, au centre de la zone (donc à V.R.fx de l'écran).
    function scene:ApplyFocus(instant)
        local o = self.objs.soldat
        if not o or not IsValid(o.ent) then return end
        local mn, mx = o.ent:GetRenderBounds()
        local hgt = (mn and mx) and (mx.z - mn.z) or 72
        local z0 = mn and mn.z or 0
        if hgt < 40 or hgt > 120 then hgt, z0 = 72, 0 end
        local _, tv = self:TanHalf()
        local dist = (hgt * V.R.dist / 2) / math.max(tv, 0.05)
        local centre = Vector(0, 0, z0 + hgt * 0.5)
        self.home = centre
        self:SetLimits({ dist = { dist / 2.4, dist * 1.1 } })
        self:SetCamera({ target = centre, dist = dist, yaw = 180, pitch = 4 }, instant ~= false)
    end
    scene.focus = { id = "soldat", opts = {} }

    function fond:Recadrer()
        scene.userMoved = false
        scene.lastW = nil
        scene:InvalidateLayout(true)
        scene:ApplyFocus(false)
    end

    function fond:PerformLayout(w, h)
        scene:SetPos(0, 0)
        -- 12/11 (vu en jeu) : la zone va jusqu'aux cartes (860/1920), sinon le canon d'un fusil en sécurité est coupé.
        scene:SetSize(math.floor(w * LARGEUR_SCENE), h)
    end

    --[[ Met l'arme (classe) dans la main du soldat, ou la lui retire (nil). Il se tourne de V.R.tourne degrés côté
         arme, tant qu'on n'a pas tourné la caméra soi-même. ]]
    function fond:Montrer(class)
        self.arme = class
        local avant = self.armeVue
        self.armeVue = class
        local d = V.ArmeDonnees(class)
        if d then
            -- 12/11 (sa demande) : arme en sécurité (posture ARC9 « safe »), mains posées dessus (TPIK).
            -- Pistolet (réglé en jeu le 12/11 sur les 6 pistolets) : tenu de la main droite seule, 6 unités plus en
            -- avant (sinon le Luger rentre dans la poitrine), bras gauche le long du corps (sinon il reste tendu sur
            -- un fusil imaginaire, ou part sur le côté vers la main gauche du modèle de l'arme).
            local poing = V.EstPistolet(class, d)
            V.PistoletEnMain = poing
            -- 13/11 (vu en jeu) : pour un pistolet, la posture « normal » au lieu de « passive » : les deux bras
            -- pendent, main gauche détendue, arme au côté, canon vers le sol. En « passive » la main gauche restait
            -- crispée sur un fusil imaginaire et l'arme barrait le ventre.
            soldat:SetWeapon(class, { safe = true, holdtype = poing and "normal" or nil })
            V.PistoletEnMain = nil
            local child = soldat:GetWeapon()
            if child and IsValid(child.ent) and not d.merge then V.CacherMunitions(child.ent, d.mdl) end
            -- 12/11 (sa capture de référence) : de face, comme un joueur en sécurité vu en jeu ; plus de quart de tour.
            self.yawCible = 0
            -- Arme choisie (pas à l'ouverture du menu) : la caméra s'approche de l'arme, une fois posée en main.
            if self.pret and class ~= avant then self.zoomArme = RealTime() + 0.15 end
        else
            soldat:SetWeapon(false)
            self.yawCible = 0
            self.zoomArme = nil
            if self.pret and avant then self:Recadrer() end
        end
    end

    --[[ Zoom sur l'arme (13/11, réglé en jeu sur le K98 et les 6 pistolets) : la caméra cadre l'arme ET le casque,
         d'après les os réellement posés de l'arme (ses bornes de rendu sont celles de toute son animation, donc
         inutilisables). Un pistolet se voit donc de près, un fusil de plus loin, sans rien couper. La molette ressort.
         Champ de vue : la lib donne une largeur fausse en panneau étroit (TanHalf), on la recalcule ici. ]]
    function fond:ZoomerArme()
        local child = soldat:GetWeapon()
        local arme = child and child.ent
        if not IsValid(arme) then return end
        local mn, mx
        local function ajouter(p)
            if not mn then mn, mx = Vector(p), Vector(p) return end
            mn.x, mn.y, mn.z = math.min(mn.x, p.x), math.min(mn.y, p.y), math.min(mn.z, p.z)
            mx.x, mx.y, mx.z = math.max(mx.x, p.x), math.max(mx.y, p.y), math.max(mx.z, p.z)
        end
        arme:SetupBones()
        for i = 0, (arme:GetBoneCount() or 1) - 1 do
            local m = arme:GetBoneMatrix(i)
            if m then
                local sc = m:GetScale()
                -- os réduits à zéro = pièces cachées (munitions de rechargement) : hors cadrage
                if (not sc or sc:LengthSqr() > 0.01) and m:GetTranslation():LengthSqr() > 0
                    and not V.OsDeBras(arme:GetBoneName(i)) then ajouter(m:GetTranslation()) end
            end
        end
        -- 13/11 : l'arme n'est posée dans la main qu'au premier dessin ; avant, ses os traînent aux pieds du soldat
        -- et le cadrage partait beaucoup trop large. On rend false tant qu'elle n'est pas en place (Think réessaie).
        if not mn or mn.z < 10 then return false end
        local tete = soldat:GetBonePos("ValveBiped.Bip01_Head1")
        if tete then ajouter(tete + Vector(0, 0, 10)) end -- le casque
        local centre = (mn + mx) / 2
        local w, h = scene:GetSize()
        local th = math.tan(math.rad(scene:GetCamera().fov / 2))
        local tv = th * h / math.max(w, 1)
        local demiL = (mx.y - mn.y) / 2 + 10 -- 10 u d'air : les épaules passent même quand l'arme est étroite
        local demiH = (mx.z - mn.z) / 2 + 4
        scene.userMoved = true
        scene:SetCamera({ target = Vector(0, centre.y, centre.z),
            dist = math.max(demiL / th, demiH / tv) * 1.08 })
        return true
    end

    function fond:Think()
        local f = self.fr
        if IsValid(f) and self:GetAlpha() ~= f:GetAlpha() then self:SetAlpha(f:GetAlpha()) end
        if self.yawCible and scene.lastInput == 0 then
            local d = (self.yawCible - self.yaw + 540) % 360 - 180
            self.yaw = (self.yaw + d * math.min(1, RealFrameTime() * 6)) % 360
            soldat:SetAngles(Angle(0, self.yaw, 0))
            if math.abs(d) < 0.5 then self.yawCible = nil end
        end
        -- Le zoom attend que l'arme soit posée dans la main (ZoomerArme rend false sinon) ; on abandonne après 1 s.
        if self.zoomArme and RealTime() >= self.zoomArme then
            if self:ZoomerArme() ~= false or RealTime() > self.zoomArme + 1 then self.zoomArme = nil end
        end
    end

    function fond:OnRemove()
        if V.FondGare == self then V.FondGare = nil end
        V.ViderModeles()
    end

    --[[ Rattache le soldat (neuf, ou repris de celui tenu prêt près du râtelier) au menu : arme du moment et cadrage.
         À la fermeture, ce panneau meurt avec la fenêtre ; le guetteur ci-dessus en remet aussitôt un au chaud. ]]
    function fond:AttacherAuMenu(etat, fenetre)
        self.fr = fenetre
        self:InvalidateLayout(true)
        self:Recadrer()
        self.armeVue = nil
        self:Montrer(V.ArmeAMontrer(etat))
        self.pret = true
    end

    if IsValid(parent) then
        fond:AttacherAuMenu(st, fr)
    else
        fond:Montrer(nil)
    end
    return fond
end

function V.ScenePanelAncien(parent, ply, st, fr)
    local UI = Limule.UI
    local mdl = vgui.Create("DModelPanel", parent)
    mdl:SetModel(ply:GetModel())
    mdl:SetFOV(20)
    mdl:SetCursor("arrow")
    mdl.yaw = 0
    mdl:SetAmbientLight(Color(84, 86, 92))
    mdl:SetDirectionalLight(BOX_TOP, Color(255, 250, 240))
    mdl:SetDirectionalLight(BOX_FRONT, Color(215, 215, 222))

    local ent = mdl:GetEntity()
    if IsValid(ent) then
        ent:SetSkin(ply:GetSkin() or 0)
        for i = 0, (ply:GetNumBodyGroups() or 1) - 1 do
            ent:SetBodygroup(i, ply:GetBodygroup(i) or 0)
        end
        local col = ply:GetPlayerColor()
        if isvector(col) then
            local c = Vector(col.x, col.y, col.z)
            function ent:GetPlayerColor() return c end
        end
        local seq = ent:LookupSequence("idle_all_01")
        if not seq or seq < 0 then seq = ent:LookupSequence("idle_all_02") end
        if not seq or seq < 0 then seq = ent:LookupSequence("idle") end
        if seq and seq >= 0 then ent:ResetSequence(seq) end

        local mn, mx = ent:GetRenderBounds()
        local hgt = (mn and mx) and (mx.z - mn.z) or 72
        local z0 = mn and mn.z or 0
        if hgt < 40 or hgt > 120 then hgt, z0 = 72, 0 end
        mdl.hgt, mdl.z0 = hgt, z0
    end

    --[[ Cadrage : le soldat fait ~62 % de la hauteur de l'écran et se tient au quart gauche. Champ de 20°
         (horizontal, base 4:3) : demi-hauteur visible = tan(10°) x 3/4 x distance ; demi-largeur = tan(10°) x
         (largeur/hauteur) / (4/3) x distance. On vise un point à droite du soldat pour le décaler à gauche. ]]
    function mdl:Cadrer(w, h)
        local hgt, z0 = self.hgt or 72, self.z0 or 0
        -- Zoom à la molette (1 à 2,4) : la caméra se rapproche et vise un peu plus haut (torse, visage).
        local z = self.zoom or 1
        local center = Vector(0, 0, z0 + hgt * (0.5 + 0.13 * (z - 1)))
        local dist = (hgt * V.R.dist / 2) / (math.tan(math.rad(10)) * 0.75) / z
        local halfW = dist * math.tan(math.rad(10)) * (w / math.max(1, h)) / (4 / 3)
        local fx = V.R.fx -- position du soldat : au milieu de la zone de gauche (0 à 800/1920)
        local cible = center + Vector(0, (0.5 - fx) * 2 * halfW, 0)
        self:SetLookAt(cible)
        self:SetCamPos(cible + Vector(dist, 0, 0))
        self.dist = dist
    end

    function mdl:LayoutEntity(e)
        if self.drag then
            if input.IsMouseDown(MOUSE_LEFT) then
                local x = gui.MouseX()
                self.yaw = (self.yaw + (x - self.dragX) * 0.6) % 360
                self.dragX = x
                self.tourne = true
            else
                self.drag = false
                self:MouseCapture(false)
            end
        elseif self.yawCible and not self.tourne then
            -- Arme prise en main : le soldat se tourne de trois quarts, côté arme, tant qu'on ne l'a pas tourné soi-même.
            local d = (self.yawCible - self.yaw + 540) % 360 - 180
            self.yaw = (self.yaw + d * math.min(1, RealFrameTime() * 6)) % 360
            if math.abs(d) < 0.5 then self.yawCible = nil end
        end
        e:SetAngles(Angle(0, self.yaw, 0))
        self:RunAnimation()
        if IsValid(self.wm) and not (self.wmData and self.wmData.merge) then
            self.wm:FrameAdvance(RealFrameTime())
        end
    end

    --[[ Met l'arme (classe) dans la main du soldat, ou la lui retire (nil). Séquence d'attente selon la prise en
         main ; le modèle de l'arme est dessiné dans PostDrawModel, dans le même cam.Start3D que le soldat. ]]
    function mdl:Montrer(class)
        if IsValid(self.wm) then self.wm:Remove() end
        self.wm, self.wmData, self.arme = nil, nil, nil
        local e = self:GetEntity()
        if not IsValid(e) then return end
        local d = V.ArmeDonnees(class)

        local seq = e:LookupSequence(V.SEQ_HOLD[d and d.hold or "normal"] or "idle_all_01")
        if not seq or seq < 0 then seq = e:LookupSequence("idle_all_01") end
        if not seq or seq < 0 then seq = e:LookupSequence("idle") end
        if seq and seq >= 0 and seq ~= self.seq then
            e:ResetSequence(seq)
            self.seq = seq
        end
        if not d then return end

        local wm = ClientsideModel(d.mdl, RENDERGROUP_OTHER)
        if not IsValid(wm) then return end
        wm:SetNoDraw(true)
        if d.bg then wm:SetBodyGroups(d.bg) end
        if not d.merge then V.CacherMunitions(wm, d.mdl) end
        if d.merge then
            wm:SetParent(e)
            wm:AddEffects(EF_BONEMERGE)
        else
            local s = d.seq
            if not isnumber(s) then s = wm:LookupSequence(s or "idle") end
            if not s or s < 0 then s = 0 end
            wm:ResetSequence(s)
        end
        self.wm, self.wmData, self.arme = wm, d, class
        self.apparue = RealTime()
        self.yawCible = V.R.tourne
    end

    -- L'arme dans la main droite, placée comme ARC9 place son modèle monde (GetAttachmentPos, slot WMBase).
    function mdl:PostDrawModel(e)
        local wm, d = self.wm, self.wmData
        if not (IsValid(wm) and d) then return end
        local k = d.merge and 1 or (d.scale * (0.85 + 0.15 * math.Clamp((RealTime() - (self.apparue or 0)) / 0.25, 0, 1)))
        if k ~= self.wmScale then
            local m = Matrix()
            m:Scale(Vector(k, k, k))
            wm:EnableMatrix("RenderMultiply", m)
            self.wmScale = k
        end
        if d.merge then
            wm:SetupBones()
            wm:DrawModel()
            return
        end
        local id = e:LookupBone("ValveBiped.Bip01_R_Hand")
        e:SetupBones()
        e:InvalidateBoneCache()
        local mx = id and e:GetBoneMatrix(id)
        if not mx then return end
        local bpos, bang = mx:GetTranslation(), mx:GetAngles()
        local off = d.pos * d.scale
        local pos = bpos + bang:Forward() * off.x + bang:Right() * off.y + bang:Up() * off.z
        local ang = Angle(bang.p, bang.y, bang.r)
        ang:RotateAroundAxis(bang:Forward(), d.ang.r)
        ang:RotateAroundAxis(bang:Right(), d.ang.p)
        ang:RotateAroundAxis(bang:Up(), d.ang.y)
        wm:SetPos(pos)
        wm:SetAngles(ang)
        wm:SetupBones()
        --[[ À la troisième personne, ARC9 ramène les bras du joueur (IK) sur les mains du viewmodel : l'arme reste là
             où l'animation du viewmodel la met, à quelques unités devant l'os. Ici, pas d'IK : on fait l'inverse, on
             ramène la main droite du viewmodel sur la main droite du soldat. ]]
        local hid = V.OsMainDroite(wm)
        local hm = hid and wm:GetBoneMatrix(hid)
        if hm then
            --[[ Position seulement : la main du viewmodel vient sur celle du soldat (translation), l'orientation reste
                 celle d'ARC9 (os de la main + WorldModelOffset). Caler aussi l'orientation (essai du 08/11) mettait le
                 fusil à la verticale : la main du viewmodel n'est pas tenue comme celle de l'animation du joueur. ]]
            local delta = hm:GetTranslation() - bpos
            local c = V.CORR_PRISE[d.hold] or V.CORR_PRISE.defaut
            local p2 = pos - delta + ang:Forward() * c.x + ang:Right() * c.y + ang:Up() * c.z
            wm:SetPos(p2)
            wm:SetupBones()
        end
        wm:DrawModel()
    end

    -- Le dessin : fond uni de la lib, puis le soldat (Paint d'origine du DModelPanel, qui appelle PostDrawModel).
    local paint = mdl.Paint
    function mdl:Paint(w, h)
        local C = UI.Colors
        if self.cadreW ~= w or self.cadreH ~= h then
            self:Cadrer(w, h)
            self.cadreW, self.cadreH = w, h
        end
        UI.Rect(0, 0, w, h, C.Bg)
        -- Lueur de la lib derrière le soldat (teinte Accent très diluée vers le fond).
        local fx = V.R.fx * w
        V.Glow(fx, h * 0.5, w * 0.24, h * 0.62, UI.Mix(C.Bg, C.Accent, V.R.lueur), C.Bg, UI.PanelAlpha and UI.PanelAlpha(self) or 1)
        return paint(self, w, h)
    end

    local onRemove = mdl.OnRemove
    function mdl:OnRemove()
        if IsValid(self.wm) then self.wm:Remove() end
        V.ViderModeles()
        if onRemove then onRemove(self) end
    end

    -- Clic-glisser dans le tiers gauche (là où est le soldat) pour le tourner ; ailleurs, rien.
    function mdl:OnMousePressed(code)
        if code ~= MOUSE_LEFT then return end
        local x = self:CursorPos()
        if x > self:GetWide() * 0.48 then return end
        self.drag, self.dragX = true, gui.MouseX()
        self:MouseCapture(true)
    end

    function mdl:OnMouseReleased(code)
        if code ~= MOUSE_LEFT then return end
        self.drag = false
        self:MouseCapture(false)
    end

    -- Molette sur la moitié gauche : zoom sur le soldat.
    function mdl:OnMouseWheeled(delta)
        local x = self:CursorPos()
        if x > self:GetWide() * 0.48 then return end
        self.zoom = math.Clamp((self.zoom or 1) + delta * 0.15, 1, 2.4)
        self.cadreW = nil -- recadrage au prochain dessin
        return true
    end

    function mdl:OnCursorMoved(x)
        local cur = x < self:GetWide() * 0.48 and "sizeall" or "arrow"
        if self.curs ~= cur then self.curs = cur self:SetCursor(cur) end
    end

    local think = mdl.Think
    function mdl:Think()
        if IsValid(fr) and self:GetAlpha() ~= fr:GetAlpha() then self:SetAlpha(fr:GetAlpha()) end
        if think then return think(self) end
    end

    mdl:Montrer(V.ArmeAMontrer(st))
    return mdl
end


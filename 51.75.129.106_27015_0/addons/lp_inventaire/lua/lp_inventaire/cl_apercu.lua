-- oink.industries
-- lua source: addons/lp_inventaire/lua/lp_inventaire/cl_apercu.lua
--[[-------------------------------------------------------------------------
    lp_inventaire 1.9.0 (17/12/2026) : aperçu 3D des objets dans les cases
    1.9.1 (17/12/2026) : l'aperçu ne s'affichait pas (icônes à plat partout). Cause : util.IsValidModel renvoie
      false côté client tant que le serveur n'a pas précaché le modèle ; une arme rangée au sac ou au coffre n'a
      jamais été créée dans le monde, donc son modèle n'est pas précaché. Vérification remplacée par la présence
      du fichier (file.Exists, chemin GAME) ; ClientsideModel charge lui-même le modèle. Diagnostic : lp_inv_apercu_diag.
    (sac à dos, coffres de la banque, coffre des véhicules lp_garage).

    LPInv.Apercu3D(it, x, y, w, h, a, panneau) → true si le modèle a été dessiné
      - x, y : coin de la case, dans le repère du panneau qui dessine (ou de l'écran si panneau = nil) ;
      - a : opacité 0-255 ; le modèle est dessiné comme DModelPanel (cam.Start3D sur la case, IgnoreZ,
        éclairage fixe), en restant dans la zone visible des panneaux parents (listes qui défilent).
    Sinon (pas de modèle connu, modèle absent du client) : false, et l'appelant garde l'icône à plat.

    Modèle d'un objet :
      - arme : SWEP.WM (FA:S 2.0) puis SWEP.WorldModel ;
      - objet de l'inventaire : champ « modele » de sa définition (sh_objets / LPInv.Objets) ;
      - entité rangée : entité DarkRP (F4) de cette classe, puis ENT.Model / ENT.WorldModel.
    Une entité client par modèle (SetNoDraw, jamais dans le monde), cadrage calculé une fois. 64 au plus.
    Coût : seulement quand une fenêtre de l'inventaire est ouverte ou que le sac est en main (≤ 24 cases).
---------------------------------------------------------------------------]]
local cfg = LPInv.Config.Apercu3D or {}
local ACTIF = cfg.Actif ~= false
local FOV = cfg.Fov or 28
local VUE = cfg.Angle or Angle(14, 205, 0)   -- de côté, un peu de trois quarts et de haut
local MAX_MODELES = 64

local cache, nbCache = {}, 0          -- [modèle] = { ent, pos, ang } ou false (inutilisable)
local modeleDe = {}                    -- [clé d'objet] = modèle ou false

local function modeleEntite(c)
    for _, e in ipairs(DarkRPEntities or {}) do
        if e.ent == c and isstring(e.model) and e.model ~= "" then return e.model end
    end
    local t = scripted_ents.GetStored(c)
    t = t and t.t
    if t then
        if isstring(t.Model) and t.Model ~= "" then return t.Model end
        if isstring(t.WorldModel) and t.WorldModel ~= "" then return t.WorldModel end
    end
end

local function modeleObjet(it)
    local cle = (it.o or "") .. "|" .. (it.c or "")
    local m = modeleDe[cle]
    if m ~= nil then return m or nil end
    if it.o == "arme" then
        local sw = isstring(it.c) and weapons.Get(it.c)
        if sw then
            if isstring(sw.WM) and sw.WM ~= "" then m = sw.WM
            elseif isstring(sw.WorldModel) and sw.WorldModel ~= "" then m = sw.WorldModel end
        end
    elseif it.o == "entite" then
        m = isstring(it.c) and modeleEntite(it.c)
    else
        local d = LPInv.Def(it)
        m = d and isstring(d.modele) and d.modele ~= "" and d.modele or nil
    end
    -- 1.9.1 : pas util.IsValidModel (faux côté client si le serveur n'a pas précaché le modèle)
    if m and (IsUselessModel(m) or not file.Exists(m, "GAME")) then m = nil end
    modeleDe[cle] = m or false
    return m
end

-- entité client + cadrage (une fois par modèle)
local function prepare(m)
    local p = cache[m]
    if p ~= nil then return p or nil end
    if nbCache >= MAX_MODELES then return nil end
    local e = ClientsideModel(m, RENDERGROUP_OPAQUE)
    if not IsValid(e) then cache[m] = false return nil end
    e:SetNoDraw(true)
    e:SetPos(vector_origin)
    e:SetAngles(angle_zero)
    local mi, ma = e:GetRenderBounds()
    local centre = (mi + ma) * 0.5
    local rayon = (ma - mi):Length() * 0.5
    if rayon < 0.5 then e:Remove() cache[m] = false return nil end
    local dist = rayon / math.tan(math.rad(FOV * 0.5)) * 1.02
    p = { ent = e, ang = VUE, pos = centre - VUE:Forward() * dist, loin = dist + rayon * 2 }
    cache[m] = p
    nbCache = nbCache + 1
    return p
end

-- zone de l'écran réellement visible pour ce panneau (intersection avec ses parents)
local function zoneVisible(panneau)
    local x1, y1 = panneau:LocalToScreen(0, 0)
    local x2, y2 = x1 + panneau:GetWide(), y1 + panneau:GetTall()
    local p = panneau:GetParent()
    while IsValid(p) do
        local px, py = p:LocalToScreen(0, 0)
        x1, y1 = math.max(x1, px), math.max(y1, py)
        x2, y2 = math.min(x2, px + p:GetWide()), math.min(y2, py + p:GetTall())
        p = p:GetParent()
    end
    return x1, y1, x2, y2
end

function LPInv.Apercu3D(it, x, y, w, h, a, panneau)
    if not ACTIF or not it then return false end
    local m = modeleObjet(it)
    if not m then return false end
    local p = prepare(m)
    if not p then return false end
    local sx, sy, cx1, cy1, cx2, cy2 = x, y
    if IsValid(panneau) then
        local ox, oy = panneau:LocalToScreen(0, 0)
        sx, sy = ox + x, oy + y
        cx1, cy1, cx2, cy2 = zoneVisible(panneau)
        if cx2 <= cx1 or cy2 <= cy1 then return true end
    end
    sx, sy, w, h = math.floor(sx), math.floor(sy), math.floor(w), math.floor(h)

    if cx1 then render.SetScissorRect(cx1, cy1, cx2, cy2, true) end
    cam.Start3D(p.pos, p.ang, FOV, sx, sy, w, h, 1, p.loin)
        cam.IgnoreZ(true)
        render.SuppressEngineLighting(true)
        render.SetLightingOrigin(vector_origin)
        render.ResetModelLighting(0.42, 0.44, 0.50)
        render.SetModelLighting(BOX_TOP, 1, 1, 1)
        render.SetModelLighting(BOX_FRONT, 0.85, 0.85, 0.85)
        render.SetModelLighting(BOX_RIGHT, 0.6, 0.6, 0.65)
        render.SetColorModulation(1, 1, 1)
        render.SetBlend((a or 255) / 255)
        p.ent:DrawModel()
        render.SetBlend(1)
        render.SuppressEngineLighting(false)
        cam.IgnoreZ(false)
    cam.End3D()
    if cx1 then render.SetScissorRect(0, 0, 0, 0, false) end
    return true
end

-- lp_inventaire rechargé : on libère les anciennes entités
hook.Add("ShutDown", "LPInv.Apercu3D", function()
    for _, p in pairs(cache) do if p and IsValid(p.ent) then p.ent:Remove() end end
end)
concommand.Add("lp_inv_apercu_vider", function()
    for _, p in pairs(cache) do if p and IsValid(p.ent) then p.ent:Remove() end end
    cache, nbCache, modeleDe = {}, 0, {}
    print("[lp_inventaire] aperçus 3D vidés (recalculés à la prochaine ouverture).")
end)

-- 1.9.1 : diagnostic (joueur, sur son propre sac) : modèle trouvé ou raison de l'icône à plat
concommand.Add("lp_inv_apercu_diag", function()
    print("[lp_inventaire] aperçu 3D : " .. (ACTIF and "actif" or "désactivé (Config.Apercu3D.Actif)"))
    for k, it in pairs((LPInv.C and LPInv.C.cases) or {}) do
        if it then
            local m = modeleObjet(it)
            local p = m and prepare(m)
            print(string.format("  case %s : %s %s → %s", tostring(k), tostring(it.o), tostring(it.c),
                not m and "aucun modèle (ou fichier absent)" or (p and ("3D : " .. m) or ("modèle inutilisable : " .. m))))
        end
    end
end)


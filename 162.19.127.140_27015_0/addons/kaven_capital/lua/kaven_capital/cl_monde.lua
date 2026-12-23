-- oink.industries
-- lua source: addons/kaven_capital/lua/kaven_capital/cl_monde.lua










local KC = KavenCapital
local C = KC.Couleurs

local matFaisceau = Material("sprites/physbeama")
local matLueur = Material("sprites/light_glow02_add")



local SEGMENTS = 32
local COS, SIN = {}, {}
for i = 0, SEGMENTS do
    COS[i] = math.cos(i / SEGMENTS * math.pi * 2)
    SIN[i] = math.sin(i / SEGMENTS * math.pi * 2)
end

local function anneau(pos, rayon, epaisseur, couleur)
    local r1, r2, z = rayon - epaisseur, rayon, pos.z + 2
    local cr, cg, cb, ca = couleur.r, couleur.g, couleur.b, 90
    render.SetColorMaterial()
    mesh.Begin(MATERIAL_QUADS, SEGMENTS)
    for i = 0, SEGMENTS - 1 do
        local c1, s1, c2, s2 = COS[i], SIN[i], COS[i + 1], SIN[i + 1]
        mesh.Position(Vector(pos.x + c1 * r1, pos.y + s1 * r1, z)) mesh.Color(cr, cg, cb, ca) mesh.AdvanceVertex()
        mesh.Position(Vector(pos.x + c1 * r2, pos.y + s1 * r2, z)) mesh.Color(cr, cg, cb, ca) mesh.AdvanceVertex()
        mesh.Position(Vector(pos.x + c2 * r2, pos.y + s2 * r2, z)) mesh.Color(cr, cg, cb, ca) mesh.AdvanceVertex()
        mesh.Position(Vector(pos.x + c2 * r1, pos.y + s2 * r1, z)) mesh.Color(cr, cg, cb, ca) mesh.AdvanceVertex()
    end
    mesh.End()
end


local function etiquette(pos, oeil, d, couleur, titre, sous, taille)
    local ang = (oeil - pos):Angle()
    local echelle = math.Clamp(d * 0.00035 * (taille or 1), 0.1, 2.5)
    cam.IgnoreZ(true)
    cam.Start3D2D(pos, Angle(0, ang.y + 90, 90), echelle)
        surface.SetFont("KC_3D_Titre")
        local w = surface.GetTextSize(titre) + 60
        draw.RoundedBox(26, -w / 2, -6, w, 92, C.encre)
        draw.RoundedBox(22, -w / 2 + 4, -10, w - 8, 88, couleur)
        draw.SimpleText(titre, "KC_3D_Titre", 0, 34, C.encre, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        if sous then draw.SimpleText(sous, "KC_3D_Texte", 0, 118, C.craie, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER) end
    cam.End3D2D()
    cam.IgnoreZ(false)
end

local HAUT = 260
local function faisceau(pos, couleur, lueur)
    render.SetMaterial(matFaisceau)
    render.DrawBeam(pos, pos + Vector(0, 0, HAUT), 26, 0, 1, Color(couleur.r, couleur.g, couleur.b, 150))
    if lueur then
        render.SetMaterial(matLueur)
        render.DrawSprite(pos + Vector(0, 0, 10), 120, 120, Color(couleur.r, couleur.g, couleur.b, 180))
    end
end





KC.TabletteKavenCapital = KC.TabletteKavenCapital or function(ply) return true end

hook.Add("PostDrawTranslucentRenderables", "KavenCapital_Reperes", function(profondeur, ciel)
    if ciel or profondeur then return end

    local m = KC.MissionClient
    local cible = m and m.cible and m.cible ~= vector_origin and m.cible or nil
    local ply = LocalPlayer()
    local arme = ply:GetActiveWeapon()
    local admin = IsValid(arme) and arme:GetClass() == "kaven_tablette" and KC.Config.EstAdmin(ply) and KC.TabletteKavenCapital(ply)
    if not cible and not admin then return end
    if not KC.PolicesPretes() then return end
    local oeil, vue = EyePos(), EyeVector()
    local pos = ply:GetPos()


    if cible then
        local d = pos:Distance(cible)
        local col = (m.etape == "collecte" or m.etape == "service") and C.or_ or C.lagon
        faisceau(cible, col, true)
        if d < 4000 then anneau(cible, KC.Config.Missions.RayonZone, 4, col) end

        etiquette(cible + Vector(0, 0, HAUT + 30), oeil, d, col, m.etape == "service" and "MISSION" or (m.etape == "collecte" and "CHARGEMENT" or "LIVRAISON"),
            m.cibleNom .. " · " .. math.floor(d * 0.01905) .. " m", 1.6)
    end


    if not admin then return end
    local P = KC.PointsClient
    local function point(p, col, titre, sous)
        if cible and p:DistToSqr(cible) < 100 then return end
        local dir = p - oeil
        local d = dir:Length()
        if d > 6000 or (d > 300 and dir:Dot(vue) < 0) then return end
        faisceau(p, col, d < 2500)
        if d < 4500 then etiquette(p + Vector(0, 0, HAUT + 30), oeil, d, col, titre, d < 2000 and sous or nil) end
    end
    for id, p in pairs(P.depots) do point(p, C.azur, KC.Depots[id] or id, "dépôt") end
    for id, p in pairs(P.sites) do point(p, C.violet, KC.ParId[id] and KC.ParId[id].nom or id, "livraison") end
    if P.receleur then point(P.receleur, C.brique, "Receleur", "marchandise volée") end
end)


local modeles = {}
local vehicules = {}
local porteurs = {}

local function nettoyer(ent)
    local l = modeles[ent]
    if l then
        for _, m in ipairs(l) do if IsValid(m) then m:Remove() end end
        modeles[ent] = nil
    end
end

local function modelesPour(ent, n, typeId)
    local l = modeles[ent]
    local mdl = KC.ModeleCaisse(typeId)
    if l and (#l ~= n or l.mdl ~= mdl) then nettoyer(ent) l = nil end
    if not l then
        l = { mdl = mdl }
        for i = 1, n do
            local m = ClientsideModel(mdl, RENDERGROUP_OPAQUE)
            if IsValid(m) then
                m:SetNoDraw(true)
                local rayon = m:BoundingRadius()
                m:SetModelScale(math.Clamp(18 / math.max(rayon, 1), 0.35, 1.2))
                l[#l + 1] = m
            end
        end
        modeles[ent] = l
    end
    return l
end


local function dessinerModele(m, pos, ang)
    m:SetRenderOrigin(pos)
    m:SetRenderAngles(ang)
    m:SetupBones()
    m:DrawModel()
    m:SetRenderOrigin()
    m:SetRenderAngles()
end



net.Receive("kcap_vehicules", function()
    local l, p, tous = {}, {}, {}
    local maxJoueurs = game.MaxPlayers()
    for _ = 1, net.ReadUInt(8) do
        local idx = net.ReadUInt(14)
        if idx <= maxJoueurs then p[idx] = true else l[#l + 1] = idx end
        tous[idx] = true
    end
    vehicules, porteurs = l, p
    for ent in pairs(modeles) do
        if not IsValid(ent) or not tous[ent:EntIndex()] then nettoyer(ent) end
    end
end)


hook.Add("PostPlayerDraw", "KavenCapital_CaisseDansLesBras", function(ply)
    if not porteurs[ply:EntIndex()] then return end
    local n = ply:GetNWInt("kcap_charge", 0)
    if n == 0 or not ply:Alive() or ply:InVehicle() then return end
    local l = modelesPour(ply, 1, ply:GetNWString("kcap_charge_type", ""))
    if not IsValid(l[1]) then return end
    local vue = Angle(0, ply:EyeAngles().y, 0)
    local os = ply:LookupBone("ValveBiped.Bip01_Spine2")
    local base = os and ply:GetBonePosition(os)
    if not base or base:DistToSqr(ply:GetPos()) < 100 then base = ply:GetPos() + Vector(0, 0, ply:Crouching() and 26 or 42) end
    dessinerModele(l[1], base + vue:Forward() * 17 - Vector(0, 0, 4), vue)
end)


hook.Add("PostDrawOpaqueRenderables", "KavenCapital_Caisses", function(profondeur, ciel, ciel3d)
    if ciel3d or profondeur or #vehicules == 0 then return end
    local oeil = EyePos()
    for _, idx in ipairs(vehicules) do
        local ent = Entity(idx)
        if IsValid(ent) and ent:GetPos():DistToSqr(oeil) < 4000 * 4000 then
            local n = ent:GetNWInt("kcap_charge", 0)
            if n > 0 then
                local l = modelesPour(ent, math.min(n, 6), ent:GetNWString("kcap_charge_type", ""))
                local mins, maxs = ent:OBBMins(), ent:OBBMaxs()
                local ang = ent:GetAngles()
                for i, m in ipairs(l) do
                    local col = (i - 1) % 3
                    local rang = math.floor((i - 1) / 3)
                    if IsValid(m) then
                        dessinerModele(m, ent:LocalToWorld(Vector(mins.x * 0.3 + rang * 26 - 13, (col - 1) * 22, maxs.z + 8)), ang)
                    end
                end
            end
        end
    end
end)


hook.Add("PostDrawTranslucentRenderables", "KavenCapital_EtiquetteVehicule", function(profondeur, ciel)
    if ciel or profondeur or #vehicules == 0 or not KC.PolicesPretes() then return end
    local eye = EyePos()
    for _, idx in ipairs(vehicules) do
        local ent = Entity(idx)
        if IsValid(ent) and ent:GetPos():DistToSqr(eye) < 900 * 900 then
            local n = ent:GetNWInt("kcap_charge", 0)
            local d = KC.ParId[ent:GetNWString("kcap_charge_type", "")]
            local pos = ent:LocalToWorld(Vector(0, 0, ent:OBBMaxs().z + 60))
            local ang = (eye - pos):Angle()
            cam.Start3D2D(pos, Angle(0, ang.y + 90, 90), 0.12)
                local txt = n .. " caisse" .. (n > 1 and "s" or "") .. (d and (" · " .. d.appro.produit) or "")
                surface.SetFont("KC_3D_Texte")
                local tw = surface.GetTextSize(txt)
                draw.RoundedBox(20, -tw / 2 - 26, -32, tw + 52, 64, C.encre)
                draw.RoundedBox(18, -tw / 2 - 23, -35, tw + 46, 64, C.or_)
                draw.SimpleText(txt, "KC_3D_Texte", 0, -3, C.encre, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            cam.End3D2D()
        end
    end
end)


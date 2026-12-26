-- oink.industries
-- lua source: addons/lbdh_blindes/lua/lbdh_blindes/cl_peinture.lua
--[[
    LBDH - Blindes : PEINTURE A LA MAIN du Pinceau du peintre (client), 25/09.

    - Nom peint : « blanc trop net » → style « campagne » (son choix sur les ebauches en jeu) : le texte est ecrit dans
      une texture de rendu puis multiplie par un masque d'usure (eclats, rayures, poussiere en bas), pose en plaque sur
      les bandeaux B.Plaques et eclaire selon la tole.
    - Logo : un insigne du catalogue B.Logos, pose ou le joueur a clique. Les chars Gredwitch ne prennent AUCUN
      decalque du moteur (util.DecalEx et meme util.Decal essayes le 25/09) : le client qui pose le logo le projette
      sur les triangles du modele et envoie ces triangles ; les autres clients les recoivent tout faits et les
      dessinent avec la matrice de l'os (le logo suit la tourelle).
    - Menu : forme du modele (util.GetModelMeshes, ~1 s et ~100 Mo le temps du menu), visee d'un point de l'apercu,
      projection du logo dans la boite du logo.
]]

local B = LBDH_Blindes

surface.CreateFont("lbdh_blindes_peint_us", { font = "Bahnschrift", size = 170, weight = 800, antialias = true, extended = true })
surface.CreateFont("lbdh_blindes_peint_ger", { font = "Segoe Script", size = 140, weight = 700, antialias = true, extended = true })

local CREME = Color(222, 216, 196)
local USURE = {
    nom = Material("models/lbdh_blindes/peinture/usure_campagne"),
    logo = Material("models/lbdh_blindes/peinture/usure_pochoir"),
}
local DISTANCE = 2500 ^ 2

--------------------------------------------------------------------------------
--                   Textures peintes (texte ou logo x usure)                  --
--------------------------------------------------------------------------------
-- Pieges verifies en jeu le 25/09 : GetRenderTarget n'a pas d'alpha (format BGRA8888 explicite) ; seul
-- ClearRenderTarget ecrit l'alpha (render.Clear non, un rectangle d'alpha 0 n'est pas dessine).
local PEINTES, A_PEINDRE, COMPTE = {}, {}, {}
local MAX_PAR_TAILLE = 32

function B.TexturePeinte(cle, lw, lh, dessiner, usure)
    local e = PEINTES[cle]
    if e then
        e.vu = RealTime()
        return e.pret and e.mat or nil
    end
    local taille = lw .. "x" .. lh
    local memes = {}
    for k, x in pairs(PEINTES) do
        if x.taille == taille then memes[#memes + 1] = { k, x } end
    end
    local slot
    if #memes >= MAX_PAR_TAILLE then
        -- recycle la texture la moins vue depuis longtemps
        table.sort(memes, function(a, b) return a[2].vu < b[2].vu end)
        slot = memes[1][2].slot
        PEINTES[memes[1][1]] = nil
    else
        COMPTE[taille] = (COMPTE[taille] or 0) + 1
        slot = COMPTE[taille]
    end
    local nom = "lbdh_blindes_peinture_" .. taille .. "_" .. slot
    local rt = GetRenderTargetEx(nom, lw, lh, RT_SIZE_NO_CHANGE, MATERIAL_RT_DEPTH_NONE, bit.bor(4, 8, 256), 0, IMAGE_FORMAT_BGRA8888)
    local mat = CreateMaterial(nom, "UnlitGeneric", {
        ["$basetexture"] = rt:GetName(), ["$translucent"] = "1", ["$vertexcolor"] = "1", ["$vertexalpha"] = "1",
        -- deux faces : un logo projete sur la tole n'a pas de dos visible (son dos est dans la coque)
        ["$nocull"] = "1",
    })
    mat:SetTexture("$basetexture", rt)
    e = { rt = rt, mat = mat, pret = false, vu = RealTime(), slot = slot, taille = taille, lw = lw, lh = lh,
          dessiner = dessiner, usure = usure, graine = tonumber(util.CRC(cle)) or 0 }
    PEINTES[cle] = e
    A_PEINDRE[#A_PEINDRE + 1] = e
    return nil
end

local function Peindre(e)
    local lw, lh = e.lw, e.lh
    render.ClearRenderTarget(e.rt, Color(CREME.r, CREME.g, CREME.b, 0))
    render.PushRenderTarget(e.rt)
    render.OverrideAlphaWriteEnable(true, true)
    cam.Start2D()
        render.OverrideBlend(true, BLEND_SRC_ALPHA, BLEND_ONE_MINUS_SRC_ALPHA, BLENDFUNC_ADD, BLEND_ONE, BLEND_ONE_MINUS_SRC_ALPHA, BLENDFUNC_ADD)
        e.dessiner(lw, lh)
        local u = USURE[e.usure]
        if u and not u:IsError() then
            -- produit : couleur x salissure, alpha x couverture ; un decalage par texture (usure differente par nom)
            render.OverrideBlend(true, BLEND_DST_COLOR, BLEND_ZERO, BLENDFUNC_ADD, BLEND_DST_ALPHA, BLEND_ZERO, BLENDFUNC_ADD)
            local u0, v0 = (e.graine % 997) / 997, (e.graine % 991) / 991
            surface.SetMaterial(u)
            surface.SetDrawColor(255, 255, 255, 255)
            surface.DrawTexturedRectUV(0, 0, lw, lh, u0, v0, u0 + lw / 1024, v0 + lh / 512)
        end
        render.OverrideBlend(false)
    cam.End2D()
    render.OverrideAlphaWriteEnable(false)
    render.PopRenderTarget()
end

hook.Add("PostRender", "lbdh_blindes_peinture", function()
    for _ = 1, 2 do
        local e = table.remove(A_PEINDRE, 1)
        if not e then break end
        local ok, err = pcall(Peindre, e)
        if not ok then ErrorNoHalt("[lbdh_blindes] peinture : " .. tostring(err) .. "\n") end
        e.pret = true
    end
end)

-- Eclairage d'une surface peinte : lumiere du monde sur la tole (normale comprise).
local function Eclairage(pos, n)
    local c = render.ComputeLighting(pos, n)
    local l = (c.x + c.y + c.z) / 3
    return math.Clamp(l * 1.6 + 0.15, 0.22, 1)
end

--------------------------------------------------------------------------------
--                                  Nom peint                                   --
--------------------------------------------------------------------------------
local function DessinTexte(texte, police)
    return function(lw, lh)
        surface.SetFont(police)
        local tw, th = surface.GetTextSize(texte)
        -- le texte remplit la plaque ; hauteur de ligne des polices manuscrites tres superieure aux lettres
        local k = math.min(lw * 0.92 / math.max(tw, 1), lh * 1.05 / math.max(th, 1))
        local m = Matrix()
        m:Translate(Vector(lw / 2, lh / 2, 0))
        m:Scale(Vector(k, k, 1))
        m:Translate(Vector(-lw / 2, -lh / 2, 0))
        cam.PushModelMatrix(m, true)
            draw.SimpleText(texte, police, lw / 2, lh / 2, CREME, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        cam.PopModelMatrix()
    end
end

-- Dessine « nom » sur les bandeaux du vehicule vid porte par ent (entite ou modele client). lumiere : fonction
-- (normale -> facteur) pour l'apercu du menu, dont l'eclairage n'est pas celui du monde.
function B.DessinerNom(ent, vid, nom, lumiere)
    local plaques = B.Plaques and B.Plaques[vid]
    if not plaques or not nom or nom == "" then return end
    local us = B.Vehicules[vid].camp == "us"
    local texte = us and string.upper(nom) or nom
    local mat = B.TexturePeinte("nom|" .. (us and "us|" or "ger|") .. texte, 1024, 256,
        DessinTexte(texte, us and "lbdh_blindes_peint_us" or "lbdh_blindes_peint_ger"), "nom")
    if not mat then return end
    for _, q in ipairs(plaques) do
        local bid = ent:LookupBone(q.os) or 0
        local bm = ent:GetBoneMatrix(bid)
        if bm then
            local pos, ang = LocalToWorld(q.p, q.a, bm:GetTranslation(), bm:GetAngles())
            local haut = us and q.h * 1.1 or q.h * 1.45
            local larg = haut * 4
            if larg > q.l then haut, larg = q.l / 4, q.l end
            local k = lumiere and lumiere(ang:Up()) or Eclairage(pos, ang:Up())
            cam.Start3D2D(pos, ang, 0.05)
                surface.SetMaterial(mat)
                surface.SetDrawColor(255 * k, 255 * k, 255 * k, 255)
                surface.DrawTexturedRect(-larg * 10, -haut * 10, larg * 20, haut * 20)
            cam.End3D2D()
        end
    end
end

--------------------------------------------------------------------------------
--                                    Logo                                     --
--------------------------------------------------------------------------------
local function DessinLogo(id)
    local m = Material("models/lbdh_blindes/logos/" .. id)
    return function(lw, lh)
        surface.SetMaterial(m)
        surface.SetDrawColor(255, 255, 255, 255)
        surface.DrawTexturedRect(0, 0, lw, lh)
    end
end

function B.MateriauLogo(id)
    if not B.LogoParId[id] then return nil end
    return B.TexturePeinte("logo|" .. id, 512, 512, DessinLogo(id), "logo")
end

-- Sommets (repere du logo) -> maillage dans le repere de l'os ; decolle de 0,12 pouce de la tole. Ordre des sommets
-- INVERSE : les triangles de util.GetModelMeshes, redessines tels quels par un IMesh, sont vus de dos (elimines,
-- verifie en jeu le 25/09 : le logo n'apparaissait qu'avec $nocull).
function B.MailleLogo(l, sommets)
    local w = l.n:Cross(l.u)
    local verts = {}
    for i = 1, #sommets - 2, 3 do
        for _, j in ipairs({ i, i + 2, i + 1 }) do
            local s = sommets[j]
            verts[#verts + 1] = { pos = l.p + l.u * s[1] + w * s[2] + l.n * (s[3] + 0.12), u = s[1] / l.taille + 0.5,
                                  v = 0.5 - s[2] / l.taille, normal = l.n, color = color_white }
        end
    end
    local m = Mesh()
    if #verts >= 3 then m:BuildFromTriangles(verts) end
    return m
end

-- Dessine le logo l (maillage m) sur ent. lumiere : comme pour le nom.
function B.DessinerLogo(ent, l, m, lumiere)
    local b = ent:LookupBone(l.os)
    local bm = b and ent:GetBoneMatrix(b)
    local mat = B.MateriauLogo(l.id)
    if not bm or not mat or not m then return end
    local nw = (bm * (l.p + l.n)) - bm * l.p
    nw:Normalize()
    -- un peu en dessous du nom : les insignes en couleur ressortaient plus clairs que la tole (vu en jeu le 25/09)
    local k = (lumiere and lumiere(nw) or Eclairage(bm * l.p, nw)) * 0.85
    mat:SetVector("$color", Vector(k, k, k))
    cam.PushModelMatrix(bm)
        render.SetMaterial(mat)
        m:Draw()
    cam.PopModelMatrix()
end

-- Logos des chars du monde : [ent] = { cle = NW2, l = placement, sommets, maille } ; triangles demandes au serveur.
B.LogosChars = B.LogosChars or {}
local demandes = {}

net.Receive("lbdh_blindes_logo_maille", function()
    local ent = net.ReadEntity()
    local cle = net.ReadString()
    local n = net.ReadUInt(16)
    local donnees = n > 0 and net.ReadData(n) or ""
    if not IsValid(ent) or cle == "" then return end
    local l = B.LireLogo(string.match(cle, "^([^|]+)|") or "")
    local sommets = l and B.DecoderMaille(donnees, l.taille)
    if not l or not sommets then return end
    local ancien = B.LogosChars[ent]
    if ancien and ancien.maille then ancien.maille:Destroy() end
    B.LogosChars[ent] = { cle = cle, l = l, sommets = sommets, maille = B.MailleLogo(l, sommets) }
end)

timer.Create("lbdh_blindes_logos", 0.5, 0, function()
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    local oeil = lp:EyePos()
    for _, ent in ipairs(ents.FindByClass("gmod_sent_vehicle_fphysics_base")) do
        local cle = ent:GetNW2String("lbdh_logo", "")
        local e = B.LogosChars[ent]
        if cle == "" then
            if e then
                if e.maille then e.maille:Destroy() end
                B.LogosChars[ent] = nil
            end
        elseif (not e or e.cle ~= cle) and not ent:IsDormant() and ent:GetPos():DistToSqr(oeil) < DISTANCE
            and (demandes[ent] or 0) < CurTime() then
            demandes[ent] = CurTime() + 5
            net.Start("lbdh_blindes_logo_maille")
            net.WriteEntity(ent)
            net.SendToServer()
        end
    end
    for ent, e in pairs(B.LogosChars) do
        if not IsValid(ent) then
            if e.maille then e.maille:Destroy() end
            B.LogosChars[ent] = nil
            demandes[ent] = nil
        end
    end
end)

hook.Add("PostDrawTranslucentRenderables", "lbdh_blindes_logos", function(profondeur, ciel)
    if profondeur or ciel then return end
    local oeil = EyePos()
    for ent, e in pairs(B.LogosChars) do
        if IsValid(ent) and not ent:IsDormant() and e.maille and ent:GetPos():DistToSqr(oeil) < DISTANCE
            and not (B.EstRemplace and B.EstRemplace(B.VehiculeDe(ent), ent:GetNW2String("lbdh_camo", ""))) then
            B.DessinerLogo(ent, e.l, e.maille)
        end
    end
end)

--------------------------------------------------------------------------------
--                        Menu : forme, visee, projection                      --
--------------------------------------------------------------------------------
-- pieces a ne jamais peindre : chenilles (defilent), maillons de rechange INVISIBLES du Sherman (attch_*track,
-- alpha 0 : le rayon s'y arretait et le logo partait sur eux, vu en jeu le 25/09), vitres, filets
local EXCLUS = { "track", "glass", "vitre", "net_tile", "rifled_barrel" }   -- vitre : pare-brise des vehicules Enlisted (09/10)

-- Triangles du modele par os, dans le repere de l'os (matrice de pose * sommet) : bm * sommet = monde.
function B.FormeModele(mdl)
    B.Formes = B.Formes or {}
    if B.Formes[mdl] then return B.Formes[mdl] end
    local meshes, poses = util.GetModelMeshes(mdl, 0, 0)
    if not meshes then return nil end
    local parOs = {}
    for _, m in ipairs(meshes) do
        local nom = string.lower(m.material or "")
        local exclu = false
        for _, x in ipairs(EXCLUS) do
            if string.find(nom, x, 1, true) then exclu = true break end
        end
        if not exclu then
            local tr = m.triangles
            for i = 1, #tr - 2, 3 do
                local w = tr[i].weights
                local b = w and w[1] and w[1].bone or 0
                local bp = poses[b] and poses[b].matrix
                if bp then
                    local l = parOs[b]
                    if not l then l = {} parOs[b] = l end
                    l[#l + 1] = bp * tr[i].pos
                    l[#l + 1] = bp * tr[i + 1].pos
                    l[#l + 1] = bp * tr[i + 2].pos
                end
            end
        end
    end
    -- boite de chaque os (repere de l'os) : la projection ne regarde que les os proches du logo
    B.Boites = B.Boites or {}
    local boites = {}
    for b, l in pairs(parOs) do
        local mn, mx = Vector(l[1]), Vector(l[1])
        for i = 2, #l do
            local v = l[i]
            mn.x, mn.y, mn.z = math.min(mn.x, v.x), math.min(mn.y, v.y), math.min(mn.z, v.z)
            mx.x, mx.y, mx.z = math.max(mx.x, v.x), math.max(mx.y, v.y), math.max(mx.z, v.z)
        end
        boites[b] = { mn, mx }
    end
    B.Boites[mdl] = boites
    B.Formes[mdl] = parOs
    return parOs
end

-- Repere de l'os b pour les triangles des autres os, au repos (modele de l'apercu, matrices relevees pendant son
-- rendu) : une tole de la caisse peut appartenir a un autre os que celui vise (vu le 25/09 sur le flanc du Sherman :
-- la tole visible etait 1,3 pouce devant celle de l'os vise, le logo passait dessous).
function B.RelOs(matrices, b)
    local mb = matrices and matrices[b]
    if not mb then return nil end
    local inv = mb:GetInverse()
    local rel = {}
    for k, m in pairs(matrices) do rel[k] = inv * m end
    return rel
end

-- os (et leur matrice vers le repere de b) dont la boite touche la sphere (centre p, rayon r) du repere de b
local function OsProches(mdl, rel, p, r)
    local out = {}
    local boites = B.Boites and B.Boites[mdl] or {}
    for k, bo in pairs(boites) do
        local m = rel[k]
        if m then
            local mn, mx = bo[1], bo[2]
            local c = m * ((mn + mx) * 0.5)
            if c:Distance(p) <= r + (mx - mn):Length() * 0.5 then out[#out + 1] = { k, m } end
        end
    end
    return out
end

function B.OublierFormes()
    B.Formes = nil
    collectgarbage()
end

-- Rayon (monde) contre la forme ; A APPELER PENDANT UN RENDU (GetBoneMatrix perime ailleurs). Rend point, normale
-- tournee vers le rayon, indice d'os.
-- 28/09 : le rayon passe dans le repere de chaque os (au lieu de transformer 95 000 triangles), les sommets sont
-- recopies une fois en nombres (lire un Vector coute un appel C) et un os dont la boite n'est pas traversee est saute :
-- 0,14 s -> quelques ms par rayon, ce qui permet de reposer le logo en continu pendant qu'on le glisse.
local plats = setmetatable({}, { __mode = "k" })
local function Plat(l)
    local p = plats[l]
    if p then return p end
    p = {}
    local mnx, mny, mnz, mxx, mxy, mxz = math.huge, math.huge, math.huge, -math.huge, -math.huge, -math.huge
    for i = 1, #l do
        local v = l[i]
        local x, y, z = v.x, v.y, v.z
        p[#p + 1], p[#p + 2], p[#p + 3] = x, y, z
        if x < mnx then mnx = x end
        if x > mxx then mxx = x end
        if y < mny then mny = y end
        if y > mxy then mxy = y end
        if z < mnz then mnz = z end
        if z > mxz then mxz = z end
    end
    p.boite = { mnx - 0.5, mny - 0.5, mnz - 0.5, mxx + 0.5, mxy + 0.5, mxz + 0.5 }
    plats[l] = p
    return p
end

-- rayon (o, d) contre une boite alignee : la traverse-t-il avant tmax ?
local function TraverseBoite(bo, ox, oy, oz, dx, dy, dz, tmax)
    local t0, t1 = 0, tmax
    local o, d = { ox, oy, oz }, { dx, dy, dz }
    for k = 1, 3 do
        local lo, hi = bo[k], bo[k + 3]
        if math.abs(d[k]) < 1e-9 then
            if o[k] < lo or o[k] > hi then return false end
        else
            local a, b = (lo - o[k]) / d[k], (hi - o[k]) / d[k]
            if a > b then a, b = b, a end
            if a > t0 then t0 = a end
            if b < t1 then t1 = b end
            if t0 > t1 then return false end
        end
    end
    return true
end

function B.ViserForme(ent, forme, orig, dir)
    local best, bos, bi = math.huge
    for b, l in pairs(forme) do
        local bm = ent:GetBoneMatrix(b)
        if bm then
            local p = Plat(l)
            local inv = bm:GetInverse()
            local o = inv * orig
            local d = inv * (orig + dir) - o
            local ox, oy, oz, dx, dy, dz = o.x, o.y, o.z, d.x, d.y, d.z
            if TraverseBoite(p.boite, ox, oy, oz, dx, dy, dz, best) then
                for i = 1, #p, 9 do
                    local x0, y0, z0 = p[i], p[i + 1], p[i + 2]
                    local ax, ay, az = p[i + 3] - x0, p[i + 4] - y0, p[i + 5] - z0
                    local bx, by, bz = p[i + 6] - x0, p[i + 7] - y0, p[i + 8] - z0
                    -- pv = d x e2 ; det = e1 . pv
                    local px, py, pz = dy * bz - dz * by, dz * bx - dx * bz, dx * by - dy * bx
                    local det = ax * px + ay * py + az * pz
                    if det > 1e-8 or det < -1e-8 then
                        local id = 1 / det
                        local tx, ty, tz = ox - x0, oy - y0, oz - z0
                        local u = (tx * px + ty * py + tz * pz) * id
                        if u >= 0 and u <= 1 then
                            local qx, qy, qz = ty * az - tz * ay, tz * ax - tx * az, tx * ay - ty * ax
                            local v = (dx * qx + dy * qy + dz * qz) * id
                            if v >= 0 and u + v <= 1 then
                                local t = (bx * qx + by * qy + bz * qz) * id
                                if t > 0.1 and t < best then best, bos, bi = t, b, i end
                            end
                        end
                    end
                end
            end
        end
    end
    if not bos then return nil end
    -- point et normale (monde) du triangle retenu
    local bm, l = ent:GetBoneMatrix(bos), forme[bos]
    local k = (bi - 1) / 3 + 1
    local v0 = bm * l[k]
    local n = (bm * l[k + 1] - v0):Cross(bm * l[k + 2] - v0)
    n:Normalize()
    if n:Dot(dir) > 0 then n = -n end
    return orig + dir * best, n, bos
end

-- Normale lissee autour d'un point vise (repere de l'os) : moyenne des normales de 9 rayons paralleles au rayon vise,
-- ecartes de r. Un clic sur un chanfrein (bande inclinee entre deux toles) ne penche plus tout le logo.
function B.NormaleLissee(forme, b, p, dir, r, mdl, rel)
    local tris = {}
    for _, kr in ipairs(rel and OsProches(mdl, rel, p, r * 3) or { { b, Matrix() } }) do
        local l, m = forme[kr[1]], kr[2]
        if l then
            for i = 1, #l do tris[#tris + 1] = m * l[i] end
        end
    end
    if #tris == 0 then return nil end
    local a1 = dir:Cross(math.abs(dir.z) < 0.9 and Vector(0, 0, 1) or Vector(1, 0, 0))
    a1:Normalize()
    local a2 = dir:Cross(a1)
    -- triangles dont la boite (elargie de r) contient le point : les grandes toles comprises
    local cand = {}
    for i = 1, #tris, 3 do
        local v0, v1, v2 = tris[i], tris[i + 1], tris[i + 2]
        if p.x >= math.min(v0.x, v1.x, v2.x) - r * 1.5 and p.x <= math.max(v0.x, v1.x, v2.x) + r * 1.5
            and p.y >= math.min(v0.y, v1.y, v2.y) - r * 1.5 and p.y <= math.max(v0.y, v1.y, v2.y) + r * 1.5
            and p.z >= math.min(v0.z, v1.z, v2.z) - r * 1.5 and p.z <= math.max(v0.z, v1.z, v2.z) + r * 1.5 then
            cand[#cand + 1] = i
        end
    end
    local somme, n = Vector(0, 0, 0), 0
    for dx = -1, 1 do
        for dy = -1, 1 do
            local orig = p + a1 * (dx * r) + a2 * (dy * r) - dir * 40
            local best, bn = math.huge
            for _, i in ipairs(cand) do
                local v0 = tris[i]
                local e1, e2 = tris[i + 1] - v0, tris[i + 2] - v0
                local pv = dir:Cross(e2)
                local det = e1:Dot(pv)
                if det > 1e-8 or det < -1e-8 then
                    local inv = 1 / det
                    local tv = orig - v0
                    local u = tv:Dot(pv) * inv
                    if u >= 0 and u <= 1 then
                        local qv = tv:Cross(e1)
                        local v = dir:Dot(qv) * inv
                        if v >= 0 and u + v <= 1 then
                            local t = e2:Dot(qv) * inv
                            if t > 0 and t < best then
                                local nn = e1:Cross(e2)
                                nn:Normalize()
                                if nn:Dot(dir) > 0 then nn = -nn end
                                best, bn = t, nn
                            end
                        end
                    end
                end
            end
            if bn then
                somme = somme + bn
                n = n + 1
            end
        end
    end
    if n == 0 or somme:LengthSqr() < 1e-6 then return nil end
    somme:Normalize()
    return somme
end

-- polygone (vecteurs dans le repere du logo) coupe par le demi-espace s * coord <= lim
local function Couper(poly, axe, lim, s)
    local out = {}
    local n = #poly
    for i = 1, n do
        local a, b = poly[i], poly[i % n + 1]
        local da, db = s * a[axe] - lim, s * b[axe] - lim
        if da <= 0 then out[#out + 1] = a end
        if (da <= 0) ~= (db <= 0) then out[#out + 1] = a + (b - a) * (da / (da - db)) end
    end
    return out
end

-- Triangles de l'os b dans la boite du logo l, tournes vers sa normale, coupes aux bords : sommets { x, y, z } dans le
-- repere du logo. nil + raison si le logo couvre trop de triangles.
function B.ProjeterLogo(forme, b, l, mdl, rel)
    local w = l.n:Cross(l.u)
    local demi, prof = l.taille / 2, B.LogoProfondeur(l.taille)
    local tris = {}
    for _, kr in ipairs(rel and OsProches(mdl, rel, l.p, demi * 1.5 + prof) or { { b, Matrix() } }) do
        local lk, m = forme[kr[1]], kr[2]
        if lk then
            for i = 1, #lk do tris[#tris + 1] = m * lk[i] end
        end
    end
    if #tris == 0 then return nil, "Pas de tôle ici." end
    local out = {}
    for i = 1, #tris, 3 do
        local a, c1, c2 = tris[i] - l.p, tris[i + 1] - l.p, tris[i + 2] - l.p
        local ax, bx, cx = a:Dot(l.u), c1:Dot(l.u), c2:Dot(l.u)
        local ay, by, cy = a:Dot(w), c1:Dot(w), c2:Dot(w)
        local az, bz, cz = a:Dot(l.n), c1:Dot(l.n), c2:Dot(l.n)
        -- boite du logo : un grand triangle de tole plate peut la couvrir sans qu'aucun sommet n'y soit
        if math.max(ax, bx, cx) >= -demi and math.min(ax, bx, cx) <= demi and math.max(ay, by, cy) >= -demi
            and math.min(ay, by, cy) <= demi and math.max(az, bz, cz) >= -prof and math.min(az, bz, cz) <= prof then
            -- ordre des sommets des modeles Source inverse : ce produit vectoriel pointe VERS L'INTERIEUR ; sans ce signe
            -- le logo partait sur la face interieure de la tole (1,9 pouce derriere, vu le 25/09)
            local fn = (c1 - a):Cross(c2 - a)
            fn:Normalize()
            if fn:Dot(l.n) < -0.35 then
                local poly = { Vector(ax, ay, az), Vector(bx, by, bz), Vector(cx, cy, cz) }
                poly = Couper(poly, "x", demi, 1)
                if #poly >= 3 then poly = Couper(poly, "x", demi, -1) end
                if #poly >= 3 then poly = Couper(poly, "y", demi, 1) end
                if #poly >= 3 then poly = Couper(poly, "y", demi, -1) end
                if #poly >= 3 then poly = Couper(poly, "z", prof, 1) end
                if #poly >= 3 then poly = Couper(poly, "z", prof, -1) end
                for k = 2, #poly - 1 do
                    for _, v in ipairs({ poly[1], poly[k], poly[k + 1] }) do out[#out + 1] = { v.x, v.y, v.z } end
                end
            end
        end
        if #out > B.LogoTrisMax * 3 then return nil, "Trop de détails ici : réduis le logo ou choisis une tôle plus simple." end
    end
    if #out < 3 then return nil, "Pas de tôle ici." end
    return out
end


-- oink.industries
-- lua source: addons/lp_spray/lua/lp_spray/cl_spray.lua
--[[ lp_spray : client. Reprend le dessin de zspray_ws_core.lua (quads groupés en maillages de 256) en ajoutant
     l'heure d'expiration de chaque point ; remplace le hook de dessin « zspray_ws_draw », le hook « zspray_ws_clear »
     et les réceptions zspray_ws_wipe / erase / clear de l'addon (mêmes noms). Les gouttes qui tombent du plafond
     et les taches sur les corps restent celles de l'addon. ]]
local S = LPSpray
local cfg = S.Config

local function installer()
    local Z = ZSPRAY_WS
    if S.Installe then return end
    if not Z or not Z.SEG then return end
    S.Installe = true
    local SEG, ENDK, POOL = Z.SEG, Z.END, Z.POOL
    local TEX = { "zspray/spot1", "zspray/spot2", "zspray/spot3", "zspray/spot4", "zspray/seg", "zspray/end", "zspray/pool" }
    local mats = {}
    for i, t in ipairs(TEX) do
        mats[i] = CreateMaterial("lp_spray_quad_" .. i, "UnlitGeneric", {
            ["$basetexture"] = t, ["$translucent"] = 1, ["$vertexcolor"] = 1, ["$vertexalpha"] = 1, ["$nocull"] = 1,
        })
    end

    local LOT = 256
    local couches = {}      -- [0 ou entité] = { ent, types = { [type] = { lot, … } } } ; lot = { q = {}, n, mesh, sale, liste }
    local tousLots = {}
    local total, profondeur = 0, 0
    S.StatsClient = function() return total, #tousLots end

    local function detruire(lot)
        if lot.mesh then lot.mesh:Destroy() lot.mesh = nil end
    end
    local function oterLot(lot)
        detruire(lot)
        total = total - lot.n
        table.RemoveByValue(tousLots, lot)
        table.RemoveByValue(lot.liste, lot)
    end

    local function ajouter(ent, kind, pos, normal, col, size, finVie)
        local cle = ent == game.GetWorld() and 0 or ent
        local c = couches[cle]
        if not c then c = { ent = ent, types = {} } couches[cle] = c end
        local liste = c.types[kind]
        if not liste then liste = {} c.types[kind] = liste end
        local lot = liste[#liste]
        if not lot or lot.n >= LOT then
            lot = { q = {}, n = 0, sale = true, liste = liste }
            liste[#liste + 1] = lot
            tousLots[#tousLots + 1] = lot
        end
        -- éclairage calculé une fois (comme l'addon : une peinture non éclairée brillerait dans le noir)
        local wpos, wnorm = pos, normal
        if cle ~= 0 then
            wpos = ent:LocalToWorld(pos)
            wnorm = (ent:LocalToWorld(pos + normal) - wpos):GetNormalized()
        end
        local l = render.ComputeLighting(wpos + wnorm * 2, wnorm)
        local function eclaire(v, x) return v * math.Clamp(math.sqrt(math.max(x, 0)) * 1.15, 0.06, 1) end
        local ang = normal:Angle()
        local r, u = ang:Right(), ang:Up()
        local w, h = size, size
        if kind == SEG then
            w = size * 0.6
        elseif kind ~= ENDK then
            local a = math.Rand(0, math.pi * 2)
            local cs, sn = math.cos(a), math.sin(a)
            r, u = r * cs + u * sn, u * cs - r * sn
        end
        profondeur = (profondeur + 1) % 50
        local centre = pos + normal * (0.12 + profondeur * 0.002)
        local hr, hu = r * (w / 2), u * (h / 2)
        lot.n = lot.n + 1
        lot.q[lot.n] = { centre - hr + hu, centre + hr + hu, centre + hr - hu, centre - hr - hu,
            eclaire(col.r, l.x), eclaire(col.g, l.y), eclaire(col.b, l.z), pos, finVie }
        lot.sale = true
        -- 1.1.0 : boîte englobante du lot (repère de la couche) : le chiffon saute les lots trop loin
        if not lot.mn then lot.mn, lot.mx = Vector(pos.x, pos.y, pos.z), Vector(pos.x, pos.y, pos.z)
        else
            local mn, mx = lot.mn, lot.mx
            if pos.x < mn.x then mn.x = pos.x end if pos.y < mn.y then mn.y = pos.y end if pos.z < mn.z then mn.z = pos.z end
            if pos.x > mx.x then mx.x = pos.x end if pos.y > mx.y then mx.y = pos.y end if pos.z > mx.z then mx.z = pos.z end
        end
        total = total + 1
        while total > cfg.Max and #tousLots > 0 do oterLot(tousLots[1]) end
    end

    local UV = { { 0, 0 }, { 1, 0 }, { 1, 1 }, { 0, 1 } }
    local function construire(lot, mat)
        detruire(lot)
        lot.mesh = Mesh(mat)
        mesh.Begin(lot.mesh, MATERIAL_QUADS, lot.n)
        for i = 1, lot.n do
            local q = lot.q[i]
            for v = 1, 4 do
                mesh.Position(q[v])
                mesh.TexCoord(0, UV[v][1], UV[v][2])
                mesh.Color(q[5], q[6], q[7], 255)
                mesh.AdvanceVertex()
            end
        end
        mesh.End()
        lot.sale = false
    end

    -- retire les quads d'un lot qui vérifient f(q) (échange avec le dernier)
    local function filtrer(lot, f)
        local i, retire = 1, false
        while i <= lot.n do
            if f(lot.q[i]) then
                lot.q[i] = lot.q[lot.n]
                lot.q[lot.n] = nil
                lot.n = lot.n - 1
                total = total - 1
                retire = true
            else
                i = i + 1
            end
        end
        if retire then lot.sale = true end
    end

    hook.Add("PreDrawTranslucentRenderables", "zspray_ws_draw", function(_, ciel, ciel3d)
        if ciel or ciel3d then return end
        for cle, c in pairs(couches) do
            local pousse, valide = false, true
            if cle ~= 0 then
                if not IsValid(c.ent) then
                    -- l'objet peint a disparu : sa peinture aussi
                    for _, liste in pairs(c.types) do
                        for k = #liste, 1, -1 do oterLot(liste[k]) end
                    end
                    couches[cle] = nil
                    valide = false
                else
                    cam.PushModelMatrix(c.ent:GetWorldTransformMatrix())
                    pousse = true
                end
            end
            if valide then for kind = 1, #mats do
                local liste = c.types[kind]
                if liste then
                    render.SetMaterial(mats[kind])
                    for _, lot in ipairs(liste) do
                        if lot.n > 0 then
                            if lot.sale then construire(lot, mats[kind]) end
                            lot.mesh:Draw()
                        end
                    end
                end
            end end
            if pousse then cam.PopModelMatrix() end
        end
    end)

    -- expiration (et ménage des lots vides) toutes les Balayage s
    timer.Create("LPSpray.Expiration", cfg.Balayage, 0, function()
        local maintenant = CurTime()
        local expire = function(q) return q[9] <= maintenant end
        for k = #tousLots, 1, -1 do
            local lot = tousLots[k]
            filtrer(lot, expire)
            if lot.n == 0 then oterLot(lot) end
        end
    end)

    local function toutEffacer()
        for _, lot in ipairs(tousLots) do detruire(lot) end
        couches, tousLots, total = {}, {}, 0
        if Z.ClearStains then Z.ClearStains() end
    end
    hook.Add("PostCleanupMap", "zspray_ws_clear", toutEffacer)
    net.Receive("zspray_ws_clear", toutEffacer)

    net.Receive("zspray_ws_wipe", function()                 -- chiffon de la bombe : coulures du monde
        local pos = net.ReadVector()
        local r2 = net.ReadFloat() ^ 2
        local c = couches[0]
        if not c then return end
        local dedans = function(q) return ((q[1] + q[3]) * 0.5):DistToSqr(pos) <= r2 end
        for kind = SEG, POOL do
            for _, lot in ipairs(c.types[kind] or {}) do filtrer(lot, dedans) end
        end
    end)

    local function proche(lot, p, r)
        local mn, mx = lot.mn, lot.mx
        return mn and p.x >= mn.x - r and p.x <= mx.x + r and p.y >= mn.y - r and p.y <= mx.y + r and p.z >= mn.z - r and p.z <= mx.z + r
    end
    net.Receive("zspray_ws_erase", function()                -- chiffon (bombe ou spécial) : tout dans le rayon
        local pos = net.ReadVector()
        local r = net.ReadFloat()
        local r2 = r * r
        for cle, c in pairs(couches) do
            local ent = c.ent
            if cle == 0 or IsValid(ent) then
                local p = cle == 0 and pos or ent:WorldToLocal(pos)        -- les quads d'un objet sont en coordonnées locales
                local dedans = function(q) return q[8]:DistToSqr(p) <= r2 end
                for _, liste in pairs(c.types) do
                    for _, lot in ipairs(liste) do
                        if lot.n > 0 and proche(lot, p, r) then filtrer(lot, dedans) end
                    end
                end
            end
        end
    end)

    net.Receive("LPSpray.Points", function()
        local maintenant = CurTime()
        for _ = 1, net.ReadUInt(8) do
            local kind = net.ReadUInt(3)
            local pos = net.ReadVector()
            local normal = net.ReadNormal()
            local col = Color(net.ReadUInt(8), net.ReadUInt(8), net.ReadUInt(8))
            local size = net.ReadFloat()
            local ent = net.ReadEntity()
            local age = net.ReadUInt(10)
            local finVie = maintenant - age + cfg.Duree
            if finVie > maintenant and kind >= 1 and kind <= #mats and (ent == game.GetWorld() or IsValid(ent)) then
                ajouter(ent, kind, pos, normal, col, size, finVie)
            end
        end
    end)
end

hook.Add("Initialize", "LPSpray.Installer", function() timer.Simple(0, installer) end)
if GAMEMODE then timer.Simple(0, installer) end


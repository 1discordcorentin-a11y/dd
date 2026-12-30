-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_nv2/cl_vue.lua
-- ark_nv2/cl_vue.lua (08/12/2026, optimisation FPS des natures V2) : rejet hors champ PRUDENT des dessins faits a la main par les
-- entites envoyees a TOUS les joueurs (TRANSMIT_ALWAYS : leurs crochets de dessin tournent chez chaque joueur de la map, meme a
-- l'autre bout et dos a l'effet ; le moteur ne trie rien de ce qui est dessine dans un crochet PostDraw*).
-- Regle COPIEE de celle du Futon, validee en jeu (ark_futon_yu/cl_rendu.lua, S.VueMaj / S.HorsVue, passes 2 et 7) :
--   - une sphere (x, y, z, r) n'est rejetee que si elle est ENTIEREMENT hors du cone prudent (demi-angle atan(2 tan(fov / 2)) au
--     moins) ou entierement au-dela d'un plan de la pyramide prudente (elle contient le vrai champ quelle que soit la lecture du fov,
--     + 15 %) : aucun pixel retire ;
--   - vues de l'eau : oeil et axes de CETTE vue (EyePos / EyeAngles suivent la passe) ; dans la refraction, une sphere entierement
--     au-dessus du plan de l'eau (+ 16) est rejetee (elle n'y a aucun pixel) ;
--   - toute autre cible de rendu (cameras, miroirs...) et tout appel hors d'un Maj / Fin : rien n'est rejete.
-- En plus du Futon : dans la vue de l'ECRAN seulement, une sphere entierement au-dela du plan lointain (zfar de la vue, 24 576 u
-- sur la map, le brouillard de la carte), profondeur comptee le long de l'axe de vue, est rejetee : la projection la couperait.
-- Emploi : V.Maj() au debut du crochet (rend true si la vue est connue), V.Hors(x, y, z, r) par objet, V.Fin() a la fin.
ARK_NV2_VUE = ARK_NV2_VUE or {}
local V = ARK_NV2_VUE

local sqrt, max, min = math.sqrt, math.max, math.min
local RT_EAU = { _rt_waterreflection = 1, _rt_waterrefraction = 2 }
local MARGE_EAU = 16
local EAU_H, EAU_IMG = nil, -1
V.ok = false
V.hm, V.zf = nil, nil

function V.Maj()
    V.ok = false
    V.hm, V.zf = nil, nil
    local rt = render.GetRenderTarget()
    local okv, vs = pcall(render.GetViewSetup)
    local e, an = EyePos(), EyeAngles()
    if rt ~= nil then
        local eau = RT_EAU[string.lower(rt:GetName() or "")]
        if not eau then return false end
        if eau == 1 then
            if okv and type(vs) == "table" and isvector(vs.origin) and vs.origin.z > e.z then
                EAU_H, EAU_IMG = (e.z + vs.origin.z) * 0.5, FrameNumber()
            end
        elseif EAU_IMG == FrameNumber() and EAU_H and e.z > EAU_H then
            V.hm = EAU_H + MARGE_EAU
        end
    elseif okv and type(vs) == "table" and tonumber(vs.zfar) and vs.zfar > 1000 then
        V.zf = vs.zfar
    end
    local fov = 90
    if okv and type(vs) == "table" and tonumber(vs.fov) and vs.fov > 1 and vs.fov < 179 then fov = vs.fov end
    local th = math.tan(math.rad(fov) * 0.5)
    local W, H = ScrW(), ScrH()
    if not (W and H and W > 0 and H > 0) then W, H = 1280, 720 end
    local asp = W / H
    local f, r, u = an:Forward(), an:Right(), an:Up()
    V.ex, V.ey, V.ez = e.x, e.y, e.z
    V.fx, V.fy, V.fz = f.x, f.y, f.z
    V.rx, V.ry, V.rz = r.x, r.y, r.z
    V.ux, V.uy, V.uz = u.x, u.y, u.z
    local tx, ty = th * max(1, 0.75 * asp) * 1.15, th * max(1 / asp, 0.75) * 1.15
    -- 08/12 (relais, correctif du Futon c42a60182) : vs.fov est le fov horizontal REEL (deja mis a l'echelle de l'ecran) ; le fov
    -- « 4:3 » est vs.fov_unscaled. La double lecture ci-dessus elargissait la pyramide de 33 % en 16:9 (en plus des 15 %). Si fov et
    -- fov_unscaled verifient la mise a l'echelle de Source a 1 degre pres (et que l'aspect de la vue, s'il est donne, est celui de
    -- l'ecran), la pyramide = champ reel + 15 % ; sinon (autre convention, vue illisible), la double lecture reste. ARK_NV2_VUE_PYR =
    -- false : pyramide d'avant.
    if ARK_NV2_VUE_PYR ~= false and okv and type(vs) == "table" and fov == vs.fov and tonumber(vs.fov_unscaled)
        and vs.fov_unscaled > 1 and vs.fov_unscaled < 179 and not (tonumber(vs.aspect) and math.abs(vs.aspect - asp) > 0.01) then
        local att = 2 * math.deg(math.atan(math.tan(math.rad(vs.fov_unscaled) * 0.5) * asp * 0.75))
        if math.abs(att - fov) < 1 then tx, ty = th * 1.15, th / asp * 1.15 end
    end
    V.tx, V.ty = tx, ty
    V.kx, V.ky = sqrt(1 + tx * tx), sqrt(1 + ty * ty)
    V.al = math.atan(max(2 * th, sqrt(tx * tx + ty * ty)))
    V.ok = true
    return true
end

function V.Fin() V.ok = false V.hm, V.zf = nil, nil end

-- sphere (x, y, z, r) entierement hors du champ prudent de la vue en cours (false hors d'un Maj / Fin)
function V.Hors(x, y, z, r)
    if not V.ok then return false end
    local hm = V.hm
    if hm and z - r > hm then return true end
    local dx, dy, dz = x - V.ex, y - V.ey, z - V.ez
    local d = sqrt(dx * dx + dy * dy + dz * dz)
    if d <= r + 1 then return false end
    local c = dx * V.fx + dy * V.fy + dz * V.fz
    if c < -r then return true end
    local zf = V.zf                                 -- plan lointain : profondeur le long de l'axe de vue (pas la distance)
    if zf and c - r > zf then return true end
    local h = dx * V.rx + dy * V.ry + dz * V.rz
    local v = dx * V.ux + dy * V.uy + dz * V.uz
    local lx, ly = V.tx * c + r * V.kx, V.ty * c + r * V.ky
    if h > lx or -h > lx or v > ly or -v > ly then return true end
    local cc = c / d
    if cc > 1 then cc = 1 elseif cc < -1 then cc = -1 end
    return math.acos(cc) > V.al + math.asin(min(r / d, 1))
end

-- 09/12 (FPS, petits PC ; pilote : « un client a l'autre bout de la map ne devrait rien faire ») : les PCF des natures (NET_FX des
-- moteurs Suiton, Raiton, Doton) partent au PVS, et chaque client les creait quelle que soit la distance (le filtre d'ark_core ne voit
-- que les info_particle_system). Regle (pilote, 09/12 : « jamais de coupe a la seule distance ») pour un effet pose au MONDE (idx 0,
-- jamais un effet attache : ni a soi, ni a un autre) :
--   - « loin » = a plus de 3 000 u de la vue principale ET du joueur local (un effet sur soi, dont on est la cible, n'est jamais loin),
--     ET sphere de 1 000 u autour du point entierement derriere le cone tres prudent de la vue (demi-angle
--     atan(2 tan(fov / 2) x max(1, 0,75 x aspect)) : il contient le vrai champ quelle que soit la lecture du fov) ;
--   - effet COURT (0 < duree <= 2 s) et loin : pas cree ;
--   - effet LONG (duree > 2 s) et loin : DIFFERE dans une petite file recyclee {nom, position, angle, fin}, revue 4 fois par seconde ;
--     cree des qu'il n'est plus loin (le joueur se retourne ou s'approche), avec sa duree RESTANTE (il s'eteint a la meme heure
--     qu'avant) ; laisse tomber s'il lui reste moins de 0,3 s ; un arret (FxStop) le retire de la file, sauf un effet que l'arret
--     n'eteint pas dans le code d'avant (garde : effets du Doton dessines en Lua, qui vont toujours au bout de leur duree) ;
--   - duree 0 (fin inconnue : boucle ou effet sans arret) : cree comme avant. File pleine (64) : cree comme avant.
-- 16/12 : effets LONGS crees tout de suite (ark_nv2_fx_differe 0, le defaut) ; l'attente en file ci-dessus ne sert plus que si on
-- la rallume (1). Cree en retard, un effet repart de ZERO (un PCF ne se reprend pas en cours de route, les effets du Doton dessines
-- en Lua comptent depuis leur creation) : qui se retournait apres l'impact de l'astre voyait l'explosion recommencer. Les courts
-- restent non crees (23 884 effets evites sur 26 503 au releve du 09/12).
-- Vue principale relevee a chaque image par RenderScene (celle que voit le joueur, camera de cinematique comprise) : les effets
-- arrivent par le reseau HORS rendu, ou EyePos n'est pas fiable. Vue plus vieille que 1 s (menu, chargement) : tout est cree, file
-- comprise.
-- Coupe-circuit ark_nv2_fx_loin (replique, cree par sh_ark_suiton/raiton/doton.lua) : 0 = tout est cree comme avant (la file se vide
-- a sa revue suivante, effets crees avec leur duree restante).
local VP = { ok = false, t = 0 }
V.VP = VP
local rad, cos, sin = math.rad, math.cos, math.sin
hook.Add("RenderScene", "ArkNV2_VuePrincipale", function(o, a, fov)
    if not (o and a) then return end
    local p, y = rad(a.p), rad(a.y)
    VP.x, VP.y, VP.z = o.x, o.y, o.z
    VP.fx, VP.fy, VP.fz = cos(p) * cos(y), cos(p) * sin(y), -sin(p)      -- Angle:Forward() sans Vector neuf
    VP.fov = tonumber(fov) or 90
    VP.t = RealTime()
    VP.ok = true
end)
local FX_DIST2, FX_R, FX_COURT, FX_RESTE, FILE_MAX = 3000 * 3000, 1000, 2, 0.3, 64
local CV_FX, CV_DIFFERE
local function Actif()
    CV_FX = CV_FX or GetConVar("ark_nv2_fx_loin")
    if not (CV_FX and CV_FX:GetBool()) then return false end
    return VP.ok and RealTime() - VP.t <= 1
end
local PX, PY, PZ, PJ = 0, 0, 0, false
local function Joueur()                                               -- position du joueur local, relevee une fois par appel
    local ply = LocalPlayer()
    if not IsValid(ply) then PJ = false return end
    local p = ply:GetPos()
    PX, PY, PZ, PJ = p.x, p.y, p.z, true
end
local function Loin(x, y, z)
    local dx, dy, dz = x - VP.x, y - VP.y, z - VP.z
    local d2 = dx * dx + dy * dy + dz * dz
    if not (d2 > FX_DIST2) then return false end
    if PJ then
        local ex, ey, ez = x - PX, y - PY, z - PZ
        if not (ex * ex + ey * ey + ez * ez > FX_DIST2) then return false end
    end
    local d = sqrt(d2)
    local fov = VP.fov
    if not (fov > 1 and fov < 179) then fov = 90 end
    local W, H = ScrW(), ScrH()
    local asp = (W and H and W > 0 and H > 0) and W / H or 16 / 9
    local al = math.atan(2 * math.tan(rad(fov) * 0.5) * max(1, 0.75 * asp))
    local cc = (dx * VP.fx + dy * VP.fy + dz * VP.fz) / d
    if cc > 1 then cc = 1 elseif cc < -1 then cc = -1 end
    return math.acos(cc) > al + math.asin(min(FX_R / d, 1))
end

--- 09/12 (pilote : une seule regle « loin » pour tous les chantiers) : vrai si la vue principale est fraiche (1 s au plus) et le
--- point loin, selon la regle ci-dessus (plus de 3 000 u de la vue ET du joueur local, sphere de 1 000 u entierement hors du cone
--- prudent). V.EstLoin(pos) ou V.EstLoin(x, y, z). Sans coupe-circuit : celui de l'appelant decide (ark_nv2_fx_loin ne compte
--- que pour la file des natures V2). Lecture seule : aucune table ni Vector neuf.
function V.EstLoin(x, y, z)
    if y == nil then
        if not x then return false end
        x, y, z = x.x, x.y, x.z
    end
    if not (VP.ok and RealTime() - VP.t <= 1) then return false end
    Joueur()
    return Loin(x, y, z)
end

-- File des effets longs differes : emplacements recycles (aucune table neuve par image ni par revue), tasses en 1..NF.
local FILE, NF, PAR, CREA = {}, 0, {}, {}
V.FILE = FILE                                                         -- lecture seule (banc)
function V.NbFile() return NF end
-- Compteurs (lecture seule, pour le releve du serveur ark_nv2/sv_fx_loin.lua et la commande ark_nv2_fx_loin_stats) : effets poses
-- au monde recus, courts non crees, differes (crees ensuite, jamais vus, arretes en file), file pleine.
local ST = { monde = 0, courts = 0, differes = 0, crees = 0, tombes = 0, retires = 0, pleins = 0, t0 = RealTime() }
V.STATS = ST
local function Oter(i)
    local s, der = FILE[i], FILE[NF]
    PAR[s.nat][s.id] = nil
    FILE[i], FILE[NF] = der, s
    der.i, s.i = i, NF
    s.pos, s.ang = nil, nil
    NF = NF - 1
end
-- Chaque moteur donne sa fonction de creation forcee : f(id, nom, pos, ang, cp1, duree_restante).
function V.FxCreateur(nat, f)
    CREA[nat] = f
    PAR[nat] = PAR[nat] or {}
end
-- Effet pose au monde recu : rend true s'il ne faut PAS le creer maintenant (laisse tomber ou mis en file).
-- garde : l'arret ne l'eteint pas (effet dessine en Lua) ; il reste en file jusqu'a sa creation ou sa fin.
function V.FxTrier(nat, id, nom, pos, ang, cp1, duree, garde)
    local par = PAR[nat]
    local s = par and par[id]
    if s then Oter(s.i) end                                           -- meme identifiant deja en attente : le nouveau le remplace
    ST.monde = ST.monde + 1
    if not (duree and duree > 0) then return false end
    if not Actif() then return false end
    Joueur()
    if not Loin(pos.x, pos.y, pos.z) then return false end
    if duree <= FX_COURT then ST.courts = ST.courts + 1 return true end
    CV_DIFFERE = CV_DIFFERE or GetConVar("ark_nv2_fx_differe")
    if not (CV_DIFFERE and CV_DIFFERE:GetBool()) then return false end      -- 16/12 : a son heure, jamais en retard (voir l'en-tete)
    -- 09/12 (garde, pilote) : sans identifiant, un effet LONG ne peut pas attendre en file (l'emplacement est range par id) :
    -- cree tout de suite et compte comme sans file (avant : erreur Lua si la nature a un createur). Les effets courts sans id
    -- (Ruee, araignee Bakuton) restent non crees au-dessus.
    if id == nil or not (par and CREA[nat]) or NF >= FILE_MAX then ST.pleins = ST.pleins + 1 return false end
    ST.differes = ST.differes + 1
    NF = NF + 1
    s = FILE[NF]
    if not s then s = {} FILE[NF] = s end
    s.i, s.nat, s.id, s.nom, s.pos, s.ang, s.cp1, s.fin, s.garde = NF, nat, id, nom, pos, ang, cp1, CurTime() + duree, garde or nil
    par[id] = s
    return true
end
-- Arret recu : rend true si l'effet attendait encore dans la file (il en sort et ne sera jamais cree ; un effet garde y reste).
function V.FxRetirer(nat, id)
    local par = PAR[nat]
    local s = par and par[id]
    if not s then return false end
    if not s.garde then Oter(s.i) ST.retires = ST.retires + 1 end
    return true
end
local function Revoir()
    if NF == 0 then return end
    local t = CurTime()
    local libre = not Actif()
    if not libre then Joueur() end
    local i = 1
    while i <= NF do
        local s = FILE[i]
        local reste = s.fin - t
        if reste < FX_RESTE then
            Oter(i)
            ST.tombes = ST.tombes + 1
        elseif libre or not Loin(s.pos.x, s.pos.y, s.pos.z) then
            local nat, id, nom, pos, ang, cp1 = s.nat, s.id, s.nom, s.pos, s.ang, s.cp1
            Oter(i)
            ST.crees = ST.crees + 1
            local ok, err = pcall(CREA[nat], id, nom, pos, ang, cp1, reste)
            if not ok then ErrorNoHalt("[ArkNV2] effet differe " .. tostring(nom) .. " : " .. tostring(err) .. "\n") end
        else
            i = i + 1
        end
    end
end
V.RevoirFile = Revoir
timer.Create("ArkNV2_FxDifferes", 0.25, 0, Revoir)

-- Releve (lecture seule) : ark_nv2_fx_loin_stats [raz] en console client ; ark_nv2_fx_loin_releve [raz] cote serveur demande a
-- chaque client UNE reponse (ark_nv2/sv_fx_loin.lua). raz : compteurs remis a zero apres l'envoi.
local CHAMPS = { "monde", "courts", "differes", "crees", "tombes", "retires", "pleins" }
local function Raz()
    for _, c in ipairs(CHAMPS) do ST[c] = 0 end
    ST.t0 = RealTime()
end
concommand.Add("ark_nv2_fx_loin_stats", function(_, _, args)
    MsgN(string.format("[ark_nv2_fx_loin] %.0f s : effets poses au monde recus %d ; courts non crees %d ; differes %d (crees ensuite %d, "
        .. "jamais vus %d, arretes en file %d) ; file pleine %d ; en file %d", RealTime() - ST.t0, ST.monde, ST.courts, ST.differes,
        ST.crees, ST.tombes, ST.retires, ST.pleins, NF))
    if args and args[1] == "raz" then Raz() end
end)
net.Receive("ArkNV2_FxLoinReleve", function()
    local raz = net.ReadBool()
    net.Start("ArkNV2_FxLoinReleve")
        net.WriteFloat(RealTime() - ST.t0)
        for _, c in ipairs(CHAMPS) do net.WriteUInt(min(ST[c], 16777215), 24) end
    net.SendToServer()
    if raz then Raz() end
end)


-- oink.industries
-- lua source: addons/lp_mesure/lua/lp_mesure/cl_mesure.lua
--[[-------------------------------------------------------------------------
    lp_mesure : mesure du PC d'un joueur (FPS, d'où vient le temps de chaque image).
    Lancée par le serveur (commande lp_mesure) ou par le joueur pour lui-même (lp_fps dans sa console).
---------------------------------------------------------------------------]]
local M = LPMesure
local SysTime = SysTime

local CONVARS = {
    "gmod_mcore_test", "mat_queue_mode", "cl_threaded_bone_setup", "cl_threaded_client_leaf_system",
    "r_threaded_client_shadow_manager", "r_threaded_particles", "r_threaded_renderables", "r_queued_ropes",
    "studio_queue_mode", "fps_max", "mat_vsync", "mat_antialias", "mat_forceaniso", "mat_picmip", "mat_specular",
    "mat_bumpmap", "mat_hdr_level", "mat_motion_blur_enabled", "r_shadows", "r_shadowrendertotexture",
    "r_waterforceexpensive", "r_waterforcereflectentities", "r_3dsky", "r_lod", "r_rootlod", "r_drawdetailprops",
    "cl_detaildist", "r_decals", "r_dynamic", "r_flashlightdepthres", "g_ragdoll_maxcount", "cl_ragdoll_collide",
    "cl_updaterate", "cl_cmdrate", "cl_interp", "cl_interp_ratio", "rate", "cl_playerspraydisable",
}
local PANNEAUX = { "Paint", "PaintOver", "Think", "PerformLayout" }
local MAX_PANNEAUX = 6000

local C = { enCours = false }
M.Client = C

-- panneaux d'interface : leurs fonctions Lua sont enveloppées (remises à la fin), rangées par fichier d'origine
local function envelopperPanneaux()
    local n = 0
    local function visiter(p, prof)
        if n >= MAX_PANNEAUX or prof > 40 or not IsValid(p) then return end
        local tab = p.GetTable and p:GetTable()
        if istable(tab) and not C.vus[tab] then
            C.vus[tab] = true
            for _, nom in ipairs(PANNEAUX) do
                local fn = p[nom]
                if isfunction(fn) then
                    local bon, src = M.Ordinaire(fn)
                    if bon and src ~= "(moteur)" then
                        local env = M.Envelopper(M.Stat("interface · " .. nom .. " @ " .. string.gsub(src, ":%d+$", ""), fn), fn)
                        C.panneaux[#C.panneaux + 1] = { p, tab, nom, env, rawget(tab, nom) }
                        p[nom] = env
                    end
                end
            end
            n = n + 1
        end
        for _, enfant in ipairs(p:GetChildren()) do visiter(enfant, prof + 1) end
    end
    if vgui.GetWorldPanel then visiter(vgui.GetWorldPanel(), 0) end
    if GetHUDPanel then visiter(GetHUDPanel(), 0) end
    C.nbPanneaux = (C.nbPanneaux or 0) + n
end

local function rendrePanneaux()
    for _, x in ipairs(C.panneaux or {}) do
        local p, tab, nom, env, brut = x[1], x[2], x[3], x[4], x[5]
        if istable(tab) then
            if rawget(tab, nom) == env then rawset(tab, nom, brut) end
        end
    end
    C.panneaux = {}
    C.vus = setmetatable({}, { __mode = "k" })
end

local function centile(t, q) local n = #t return n > 0 and t[math.max(1, math.ceil(n * q))] or 0 end

local function recenser()
    local total, visibles, joueurs, clientes, lua = 0, 0, 0, 0, 0
    local classes, modeles = {}, {}
    for _, e in ipairs(ents.GetAll()) do
        total = total + 1
        local dort = e.IsDormant and e:IsDormant()
        if not dort then
            visibles = visibles + 1
            local c = e:GetClass()
            classes[c] = (classes[c] or 0) + 1
            if e:IsPlayer() then joueurs = joueurs + 1 end
        end
        if e:EntIndex() == -1 then
            clientes = clientes + 1
            local m = tostring(e:GetModel() or "(sans modèle)")
            modeles[m] = (modeles[m] or 0) + 1
        end
        if e.IsScripted and e:IsScripted() then lua = lua + 1 end
    end
    local function tri(t, n)
        local l = {}
        for k, v in pairs(t) do l[#l + 1] = { k, v } end
        table.sort(l, function(a, b) return a[2] > b[2] end)
        for i = #l, n + 1, -1 do l[i] = nil end
        return l
    end
    return { total = total, visibles = visibles, joueurs = joueurs, clientes = clientes, lua = lua,
        classes = tri(classes, 15), modeles = tri(modeles, 10) }
end

local function reglages()
    local r = {}
    for _, n in ipairs(CONVARS) do
        local cv = GetConVar(n)
        r[#r + 1] = { n, cv and cv:GetString() or "(absent)" }
    end
    return r
end

-- fin de mesure : tout est remis en place, le résultat est construit
function C.Finir()
    if not C.enCours then return end
    C.enCours = false
    hook.Remove("Think", "LPMesure.Images")
    timer.Remove("LPMesure.Panneaux")
    timer.Remove("LPMesure.Serveur")
    timer.Remove("LPMesure.Fin")
    M.Arreter()
    rendrePanneaux()

    local duree = SysTime() - C.debut
    local images = C.images
    local n = #images
    local tranches, derniere = {}, 0
    for i in pairs(C.tranches) do if i > derniere then derniere = i end end
    for i = 1, math.min(derniere, 30) do tranches[i] = math.Round((C.tranches[i] or 0) / 5) end
    table.sort(images)
    local lent33, lent50, lent100, lent250 = 0, 0, 0, 0
    for _, v in ipairs(images) do
        if v >= 0.0333 then lent33 = lent33 + 1 end
        if v >= 0.05 then lent50 = lent50 + 1 end
        if v >= 0.1 then lent100 = lent100 + 1 end
        if v >= 0.25 then lent250 = lent250 + 1 end
    end
    local lignes, totalLua = M.Classement(45, function(cle) return string.sub(cle, 1, 6) ~= "appel " end)
    local appels = M.Classement(12, function(cle) return string.sub(cle, 1, 6) == "appel " end)
    local recus = {}
    for nom, r in pairs(M.Recus or {}) do if r[1] > 0 then recus[#recus + 1] = { nom, r[1], math.Round(r[2] / 8) } end end
    table.sort(recus, function(a, b) return a[3] > b[3] end)
    for i = #recus, 16, -1 do recus[i] = nil end

    local ply = LocalPlayer()
    local pos = IsValid(ply) and ply:GetPos() or vector_origin
    local res = {
        v = M.Version, duree = duree, images = n,
        fps = n / math.max(duree, 0.001),
        p50 = centile(images, 0.5) * 1000, p99 = centile(images, 0.99) * 1000, p999 = centile(images, 0.999) * 1000,
        max = (images[n] or 0) * 1000, lent33 = lent33, lent50 = lent50, lent100 = lent100, lent250 = lent250,
        tranches = tranches, focus = C.focus / math.max(n, 1),
        lua = totalLua, hooks = M.NbHooks or 0, entLua = M.NbEntitesLua or 0, panneaux = C.nbPanneaux or 0,
        lignes = lignes, appels = appels, recus = recus,
        ecran = ScrW() .. "x" .. ScrH(), os = tostring(jit and jit.os), arch = tostring(jit and jit.arch),
        branche = tostring(BRANCH), dx = render.GetDXLevel and render.GetDXLevel() or 0,
        memoire = collectgarbage("count") / 1024, memoireDebut = C.memoireDebut,
        ping = IsValid(ply) and ply:Ping() or 0, perte = IsValid(ply) and ply.PacketLoss and ply:PacketLoss() or 0,
        svMoy = C.sv.n > 0 and C.sv.somme / C.sv.n * 1000 or 0, svMax = C.sv.max * 1000, svEcart = C.sv.ecart * 1000, svLectures = C.sv.n,
        vehicule = IsValid(ply) and (ply:InVehicle() or (ply.GlideGetVehicle and IsValid(ply:GlideGetVehicle())) or false) or false,
        pos = math.Round(pos.x) .. " " .. math.Round(pos.y) .. " " .. math.Round(pos.z),
        entites = recenser(), reglages = reglages(),
    }
    res.ecartes, res.nbEcartes = M.ListeEcartes(12)
    local fin = C.aLaFin
    C.aLaFin = nil
    if fin then fin(res) end
    return res
end

-- début de mesure. Renvoie false si une mesure tourne déjà.
function C.Lancer(duree, aLaFin, complet)
    if C.enCours then return false end
    duree = math.Clamp(math.floor(tonumber(duree) or 60), 10, 120)
    C.enCours = true
    C.aLaFin = aLaFin
    C.images, C.tranches, C.focus = {}, {}, 0
    C.panneaux, C.nbPanneaux, C.vus = {}, 0, setmetatable({}, { __mode = "k" })
    C.sv = { n = 0, somme = 0, max = 0, ecart = 0 }
    C.memoireDebut = collectgarbage("count") / 1024
    local ok, err = pcall(function()
        M.Demarrer(complet == true)
        envelopperPanneaux()
    end)
    if not ok then
        C.enCours = false
        M.Arreter()
        rendrePanneaux()
        print("[lp_mesure] mesure annulée : " .. tostring(err))
        return false
    end
    C.debut = SysTime()
    local dernier
    -- une fois par image : durée de l'image (ce hook porte notre préfixe : il n'est pas chronométré)
    hook.Add("Think", "LPMesure.Images", function()
        M.DebutPas()
        local t = SysTime()
        if dernier then
            local n = #C.images + 1
            C.images[n] = t - dernier
            local tr = math.floor((t - C.debut) / 5) + 1
            C.tranches[tr] = (C.tranches[tr] or 0) + 1
            if system.HasFocus() then C.focus = C.focus + 1 end
        end
        dernier = t
    end)
    -- tenue du serveur vue d'ici : engine.ServerFrameTime() rend la durée d'image que le serveur annonce aux joueurs
    -- (« sv » du net_graph, environ 15 ms quand il tient 66 ticks/s) et son écart-type. Une lecture par seconde.
    timer.Create("LPMesure.Serveur", 1, 0, function()
        if not C.enCours or not engine.ServerFrameTime then return end
        local ok, t, ecart = pcall(engine.ServerFrameTime)
        if not ok or not isnumber(t) then return end
        local sv = C.sv
        sv.n = sv.n + 1
        sv.somme = sv.somme + t
        if t > sv.max then sv.max = t end
        if isnumber(ecart) and ecart > sv.ecart then sv.ecart = ecart end
    end)
    -- les menus ouverts pendant la mesure sont pris au passage
    timer.Create("LPMesure.Panneaux", 5, 0, function() if C.enCours then envelopperPanneaux() end end)
    timer.Create("LPMesure.Fin", duree, 1, C.Finir)
    return true
end

-- résumé lisible (console du joueur et fichier local)
function C.Texte(r)
    local L = {}
    local function l(...) L[#L + 1] = string.format(...) end
    l("=== lp_mesure %s — mon PC — %s ===", tostring(r.v), os.date("%d/%m/%Y %H:%M:%S"))
    l("Images par seconde : moyenne %.0f · 1 %% les plus lentes : %.0f · pire image %.0f ms", r.fps, 1000 / math.max(r.p99, 0.01), r.max)
    l("Images de plus de 50 ms : %d · de plus de 100 ms : %d · de plus de 250 ms : %d (sur %d en %.0f s)", r.lent50, r.lent100, r.lent250, r.images, r.duree)
    l("Temps Lua mesuré : %.2f ms par image sur %.2f ms (%.0f %%). Le reste : rendu du moteur et minuteurs.",
        r.lua / math.max(r.images, 1), 1000 / math.max(r.fps, 0.01), r.lua / math.max(r.duree * 1000, 1) * 100)
    l("Écran %s · %s %s · branche %s · DirectX %s · mémoire Lua %.0f Mo", r.ecran, r.os, r.arch, r.branche, tostring(r.dx), r.memoire)
    if (r.svLectures or 0) > 0 then l("Serveur vu d'ici (durée d'image annoncée, « sv » du net_graph) : %.1f ms en moyenne · pire %.1f ms · ping %d · perte %d %%", r.svMoy, r.svMax, r.ping, r.perte or 0) end
    l("")
    l("%-78s %9s %9s %8s", "Ce qui coûte le plus (temps propre)", "ms/image", "appels/s", "max ms")
    for i = 1, math.min(25, #r.lignes) do
        local x = r.lignes[i]
        l("%-78s %9.3f %9.0f %8.1f", string.sub(x[1], 1, 78), x[3] / math.max(r.images, 1), x[2] / math.max(r.duree, 1), x[5])
    end
    if #(r.appels or {}) > 0 then
        l("")
        l("Créations et lectures répétées (option complet) :")
        for _, x in ipairs(r.appels) do l("  %-96s %7d fois · %8.1f ms", string.sub(x[1], 1, 96), x[2], x[3]) end
    end
    if (r.nbEcartes or 0) > 0 then l("") l("Non chronométré (code protégé ou sans fichier) : %d fonction(s)", r.nbEcartes) end
    return table.concat(L, "\n")
end

-- demande du serveur : mesure puis envoi du résultat (une seule réponse par demande)
net.Receive("lpmesure.demande", function()
    local duree, jeton, complet = net.ReadUInt(10), net.ReadUInt(32), net.ReadBool()
    C.Lancer(duree, function(res)
        local json = util.TableToJSON(res)
        local data = json and util.Compress(json)
        if not data or #data > 60000 then return end
        net.Start("lpmesure.resultat")
        net.WriteUInt(jeton, 32)
        net.WriteUInt(#data, 16)
        net.WriteData(data, #data)
        net.SendToServer()
    end, complet)
end)

-- un joueur mesure son propre PC : tout se passe chez lui, rien n'est envoyé au serveur
concommand.Add("lp_fps", function(ply, _, args)
    if not IsValid(LocalPlayer()) then return end
    local lance = C.Lancer(tonumber(args[1]) or 60, function(res)
        local texte = C.Texte(res)
        print(texte)
        file.Write("lp_mesure_fps.txt", texte)
        print("[lp_mesure] écrit aussi dans garrysmod/data/lp_mesure_fps.txt (dossier du jeu, sur ce PC)")
    end, string.lower(tostring(args[2] or "")) == "complet")
    print(lance and "[lp_mesure] mesure de ton PC lancée : joue normalement, résultat à la fin." or "[lp_mesure] une mesure est déjà en cours.")
end)


-- oink.industries
-- lua source: addons/kvn_mairie/lua/kvn_mairie/cl_ordinateur.lua





















KvnMairie = KvnMairie or {}
local K = KvnMairie
local OP = K.OP
local C = K.Config or {}

local API = K.Ordinateur or {}
K.Ordinateur = API

local O = { file = {} }

local DUREE = 0.6
local FOV = 60
local REMPLI_H, REMPLI_L = 0.86, 0.9
local LOIS_MAX = 12
local PAGE_L, PAGE_H = 1440, 900

local SONS = {
    clic = { "garrysmod/ui_click.wav", 0.5 },
    onglet = { "garrysmod/ui_hover.wav", 0.5 },
    bascule = { "buttons/lightswitch2.wav", 0.35 },
    ok = { "garrysmod/ui_return.wav", 0.35 },
    erreur = { "common/wpn_denyselect.wav", 0.4 },
    ouvrir = { "garrysmod/ui_return.wav", 0.3 },
    fermer = { "garrysmod/ui_click.wav", 0.3 },
}

local function son(nom)
    local s = SONS[nom]
    local p = LocalPlayer()
    if s and IsValid(p) then p:EmitSound(s[1], 60, 100, s[2], CHAN_STATIC) end
end


local ARMES = {
    arc9_go_usp = { "d'un", "USP-S" }, arc9_go_m4a1 = { "d'une", "M4A1-S" }, arc9_go_m4a4 = { "d'une", "M4A4" },
    arc9_go_glock = { "d'un", "Glock" }, arc9_go_deagle = { "d'un", "Desert Eagle" }, arc9_go_p250 = { "d'un", "P250" },
    arc9_go_ak47 = { "d'un", "AK-47" }, arc9_go_mp5 = { "d'un", "MP5" }, arc9_go_famas = { "d'un", "FAMAS" },
    arc9_go_aug = { "d'un", "AUG" }, arc9_go_p90 = { "d'un", "P90" }, arc9_go_mp7 = { "d'un", "MP7" },
}

local function nomArme(classe)
    if type(classe) ~= "string" or classe == "" then return nil end
    if ARMES[classe] then return ARMES[classe][2] end
    local w = weapons.GetStored(classe)
    if w and w.PrintName and w.PrintName ~= "" then return language.GetPhrase(w.PrintName) end
    return classe
end

local function armeAvecArticle(classe)
    if ARMES[classe] then return ARMES[classe][1] .. " " .. ARMES[classe][2] end
    return "d'un " .. (nomArme(classe) or "pistolet")
end






local function dalle(ent)
    if K.EcranOrdinateur then
        local ok, o, a, l, h = pcall(K.EcranOrdinateur, ent)
        if ok and isvector(o) and isangle(a) and tonumber(l) and tonumber(h) and l > 0 and h > 0 then
            local X, Y, N = a:Forward(), a:Right(), a:Up()
            return { o = o, X = X, Y = Y, N = N, l = l, h = h, centre = o + X * (l / 2) + Y * (h / 2) }
        end
    end

    local mi, ma = ent:OBBMins(), ent:OBBMaxs()
    local l, h = (ma.y - mi.y) * 0.78, (ma.z - mi.z) * 0.62
    local X, Y, N = -ent:GetRight(), -ent:GetUp(), ent:GetForward()
    local centre = ent:LocalToWorld(Vector(ma.x, (mi.y + ma.y) / 2, mi.z + (ma.z - mi.z) * 0.58))
    return { o = centre - X * (l / 2) - Y * (h / 2), X = X, Y = Y, N = N, l = l, h = h, centre = centre }
end


local function tangentes(fov)
    local tv = math.tan(math.rad(fov / 2)) * 0.75
    return tv * ScrW() / ScrH(), tv
end


local function vueCible(d)
    local th, tv = tangentes(FOV)
    local dist = math.max((d.h / 2) / (REMPLI_H * tv), (d.l / 2) / (REMPLI_L * th))
    local ang = (-d.N):Angle()

    local r0, u0 = ang:Right(), ang:Up()
    local roulis = math.deg(math.atan2(d.X:Dot(u0), d.X:Dot(r0)))
    local a1 = Angle(ang.p, ang.y, ang.r)
    a1:RotateAroundAxis(a1:Forward(), roulis)
    if a1:Right():Dot(d.X) < 0.99 then
        a1 = Angle(ang.p, ang.y, ang.r)
        a1:RotateAroundAxis(a1:Forward(), -roulis)
    end
    return { pos = d.centre + d.N * dist, ang = a1, fov = FOV }
end

local function coins(d)
    return { d.o, d.o + d.X * d.l, d.o + d.Y * d.h, d.o + d.X * d.l + d.Y * d.h }
end


local function rectCalcule(d, vue)
    local th, tv = tangentes(vue.fov)
    local F, R, U = vue.ang:Forward(), vue.ang:Right(), vue.ang:Up()
    local x0, y0, x1, y1 = math.huge, math.huge, -math.huge, -math.huge
    for _, p in ipairs(coins(d)) do
        local v = p - vue.pos
        local z = v:Dot(F)
        if z <= 0.1 then return nil end
        local x = ScrW() / 2 * (1 + v:Dot(R) / (z * th))
        local y = ScrH() / 2 * (1 - v:Dot(U) / (z * tv))
        x0, y0, x1, y1 = math.min(x0, x), math.min(y0, y), math.max(x1, x), math.max(y1, y)
    end
    return { x0, y0, x1 - x0, y1 - y0 }
end


local function rectMesure(d)
    local x0, y0, x1, y1 = math.huge, math.huge, -math.huge, -math.huge
    for _, p in ipairs(coins(d)) do
        local s = p:ToScreen()
        if not s.visible then return nil end
        x0, y0, x1, y1 = math.min(x0, s.x), math.min(y0, s.y), math.max(x1, s.x), math.max(y1, s.y)
    end
    return { x0, y0, x1 - x0, y1 - y0 }
end



local function versPage(type_, data)
    local code = "if(window.KO)KO.recevoir(" .. string.format("%q", type_) .. "," .. (data ~= nil and util.TableToJSON({ data }) or "[null]") .. "[0])"
    if IsValid(O.html) and O.pret then O.html:RunJavascript(code) else O.file[#O.file + 1] = code end
end


local function envoyerTaille()
    if not IsValid(O.html) or not O.pret then return end
    local w, h = O.html:GetWide(), O.html:GetTall()
    local z = math.min(h / PAGE_H, w / PAGE_L)
    if z <= 0 then return end
    O.html:RunJavascript(string.format("if(window.KO)KO.taille(%.2f,%.2f,%.5f)", w / z, h / z, z))
end

local function poserPage(r)
    if not IsValid(O.html) or not r then return end
    local x, y = math.floor(r[1] + 0.5), math.floor(r[2] + 0.5)
    local w, h = math.floor(r[3] + 0.5), math.floor(r[4] + 0.5)
    if w < 64 or h < 40 then return end
    local ox, oy = O.html:GetPos()
    if ox ~= x or oy ~= y then O.html:SetPos(x, y) end
    if math.abs(O.html:GetWide() - w) > 1 or math.abs(O.html:GetTall() - h) > 1 then
        O.html:SetSize(w, h)
        envoyerTaille()
    end
end



local function hex(c)
    if not c or not c.r then return nil end
    return string.format("#%02X%02X%02X", c.r, c.g, c.b)
end

local function exonere(commande)
    if K.EstExonere then return K.EstExonere(commande) end
    for _, c in ipairs(C.Exoneres or {}) do if c == commande then return true end end
    return false
end


local function metiersEnDirect()
    if not RPExtraTeams then return nil end
    local liste, categories, vus = {}, {}, {}
    local function ajouter(i, job)
        if not job or not job.command or vus[job.command] or exonere(job.command) then return end
        vus[job.command] = true
        liste[#liste + 1] = {
            commande = job.command, nom = job.name or job.command, categorie = job.category or "Autres",
            effectif = team.NumPlayers(job.team or i), salaire = tonumber(job.salary) or 0,
        }
    end
    local cats = DarkRP and DarkRP.getCategories and DarkRP.getCategories()
    cats = cats and cats.jobs
    if type(cats) == "table" then
        local ordre = {}
        for i, c in ipairs(cats) do ordre[#ordre + 1] = { c = c, i = i } end
        table.sort(ordre, function(a, b)
            local sa, sb = tonumber(a.c.sortOrder) or 100, tonumber(b.c.sortOrder) or 100
            if sa ~= sb then return sa < sb end
            return a.i < b.i
        end)
        for _, x in ipairs(ordre) do
            local avant = #liste
            for _, job in ipairs(x.c.members or {}) do ajouter(job.team, job) end
            if #liste > avant then categories[#categories + 1] = { nom = x.c.name, couleur = hex(x.c.color) } end
        end
    end
    for i, job in pairs(RPExtraTeams) do ajouter(i, job) end
    return liste, categories
end


local function metiersServeur(s)
    local liste = {}
    for _, m in ipairs(s.metiers or {}) do
        if not m.exonere then
            liste[#liste + 1] = { commande = m.commande, nom = m.nom, categorie = m.categorie, effectif = m.joueurs or 0, salaire = m.salaire or 0 }
        end
    end
    local cats = {}
    for _, c in ipairs(s.categories or {}) do cats[#cats + 1] = { nom = istable(c) and c.nom or c } end
    return liste, cats
end

local function joueursEnDirect()
    local t = {}
    local moi = LocalPlayer()

    for _, p in ipairs(player.GetAll()) do
        if p ~= moi and not p:IsBot() then
            t[#t + 1] = {
                id = p:UserID(), nom = p:Nick(), metier = team.GetName(p:Team()),
                recherche = p.getDarkRPVar and p:getDarkRPVar("wanted") == true or false,
            }
        end
    end
    return t
end



local derniereDistance = {}
local function gardes(s, regime)
    local moi = LocalPlayer()
    local t = {}
    local armeRegime = regime == 2 and C.ArmeDictature or C.ArmeDemocratie
    local source = istable(s.gardesListe) and s.gardesListe or nil
    if not source then
        source = {}
        for _, p in ipairs(K.Gardes and K.Gardes() or {}) do
            source[#source + 1] = { id = p:UserID(), nom = p:Nick(), arme = armeRegime, gilet = p:Armor() > 0 and p:Armor() or nil }
        end
    end
    for _, g in ipairs(source) do
        local p = g.id and Player(tonumber(g.id) or -1)
        local dist = tonumber(g.distance)
        if IsValid(p) and not p:IsDormant() then
            dist = p:GetPos():Distance(moi:GetPos())
            derniereDistance[g.id] = dist
        elseif not dist then
            dist = derniereDistance[g.id]
        end
        t[#t + 1] = { id = g.id, nom = g.nom or (IsValid(p) and p:Nick()) or "?", arme = nomArme(g.arme or armeRegime), gilet = g.gilet, distance = dist and math.floor(dist) or nil }
    end
    table.sort(t, function(a, b) return (a.distance or math.huge) < (b.distance or math.huge) end)
    return t
end

local function lois(s)
    local brutes = s.lois
    if type(brutes) ~= "table" and DarkRP and DarkRP.getLaws then brutes = DarkRP.getLaws() end
    local fixes = GAMEMODE and GAMEMODE.Config and istable(GAMEMODE.Config.DefaultLaws) and #GAMEMODE.Config.DefaultLaws or 0
    local t = {}
    for i, l in ipairs(brutes or {}) do
        local texte = istable(l) and l.texte or tostring(l)
        t[i] = { texte = texte, fixe = i <= fixes }
    end
    return t
end

local function config()
    local G = GAMEMODE and GAMEMODE.Config or {}
    return {
        dotation = C.Dotation, bonus = C.BonusDictature, delaiOuverture = C.DelaiOuverture, delaiRegime = C.DelaiRegime,
        plafondDemo = C.PlafondDemocratie, plafondDicta = C.PlafondDictature,
        gardesDemo = C.GardesDemocratie, gardesDicta = C.GardesDictature,
        armeDemo = armeAvecArticle(C.ArmeDemocratie), armeDicta = armeAvecArticle(C.ArmeDictature),
        giletDemo = C.GiletDemocratie, giletDicta = C.GiletDictature, rayonEscorte = C.RayonEscorte,
        primeMin = C.PrimePoliceMin, primeMax = C.PrimePoliceMax,
        loiMax = C.LoiMax, annonceMax = C.AnnonceMax, motifMax = C.MotifAvisMax,
        paie = G.paydelay,
        dictatureApres = C.DictatureApres,
    }
end


local function donneesPage()
    local s = O.serveur or {}
    local e = istable(s.etat) and s.etat or {}

    local etat = K.Etat
    if istable(etat) and istable(etat.tresor) and (etat.maire or "") ~= "" then e = etat end
    local tresor = table.Copy(istable(e.tresor) and e.tresor or {})
    tresor.coffreMax = tresor.coffreMax or C.CoffreMax
    local regime = tonumber(e.regime) or 1
    local G = GAMEMODE and GAMEMODE.Config or {}

    local metiers, categories = metiersEnDirect()
    if not metiers or #metiers == 0 then metiers, categories = metiersServeur(s) end

    local prime = istable(s.primePolice) and s.primePolice or {}
    local cfg = config()
    cfg.primeMin = prime.min or cfg.primeMin
    cfg.primeMax = prime.max or cfg.primeMax

    return {
        regime = regime == 2 and 2 or 1,
        plafond = tonumber(e.plafond) or (regime == 2 and C.PlafondDictature or C.PlafondDemocratie),
        maire = { nom = LocalPlayer():Nick() },
        mandatDepuis = tonumber(e.mandatDepuis) or tonumber(s.mandatDepuis) or API.MandatDebut,
        changementRegimeA = tonumber(s.regimePossibleA) or tonumber(e.changementRegimeA) or 0,

        dictaturePossibleA = tonumber(s.dictaturePossibleA) or 0,
        impots = istable(e.impots) and e.impots or {},
        metiers = metiers, categories = categories,
        paie = tonumber(G.paydelay) or 160,
        tresor = tresor,
        lois = lois(s), loisMax = LOIS_MAX,
        couvreFeu = GetGlobalBool("DarkRP_LockDown"),
        joueurs = joueursEnDirect(),
        policiers = tonumber(s.policiers) or 0,
        gardes = gardes(s, regime),
        primePossibleA = tonumber(prime.possibleA) or 0,
        gele = s.gele == true,
        recettesEstimees = istable(s.recettesEstimees) and s.recettesEstimees or nil,
        loterie = { min = tonumber(G.minlotterycost) or 30, max = tonumber(G.maxlotterycost) or 250 },
        config = cfg,
    }
end

local derniereEnvoyee
local function rafraichir(force)
    if not O.phase or O.phase == "retour" then return end
    local d = donneesPage()
    local json = util.TableToJSON(d)
    if not force and json == derniereEnvoyee then return end
    derniereEnvoyee = json
    versPage("donnees", d)
end


local function envoyerHeure()
    local m = O.serveur and tonumber(O.serveur.maintenant)
    local maintenant = K.Maintenant and K.Maintenant() or (m and m + (RealTime() - (O.recuA or RealTime()))) or os.time()
    versPage("donnees", { maintenant = maintenant })
end



local function texte(v, max)
    if K.Texte then return K.Texte(v, max) end
    if type(v) ~= "string" then return nil end
    v = string.Trim(string.sub(v, 1, max * 4))
    return v ~= "" and v or nil
end

local function entier(v, min, max)
    v = tonumber(v)
    if not v or v ~= v or v == math.huge or v == -math.huge then return nil end
    return math.Clamp(math.floor(v), min, max)
end


local NETTOYER = {
    impot = function(d)
        local m = texte(d.metier, 64)
        local t = entier(d.taux, 0, 100)
        return m and t and { metier = m, taux = t }
    end,
    impots_categorie = function(d)
        local c = texte(d.categorie, 64)
        local t = entier(d.taux, 0, 100)
        return c and t and { categorie = c, taux = t }
    end,
    regime = function(d)
        local r = entier(d.regime, 1, 2)
        return r and { regime = r }
    end,
    loi_ajouter = function(d)
        local t = texte(d.texte, C.LoiMax or 120)
        return t and { texte = t }
    end,
    loi_retirer = function(d)
        local i = entier(d.index, 1, 100)
        return i and { index = i }
    end,
    couvre_feu = function(d) return { actif = d.actif == true } end,
    annonce = function(d)
        local t = texte(d.texte, C.AnnonceMax or 200)
        return t and { texte = t }
    end,
    avis = function(d)
        local c = entier(d.cible, 1, 1000000)
        local m = texte(d.motif, C.MotifAvisMax or 60)
        return c and m and { cible = c, motif = m }
    end,
    prime_police = function(d)
        local n = entier(d.montant, 0, C.PrimePoliceMax or 100000)
        return n and { montant = n }
    end,
    loterie = function(d)
        local n = entier(d.prix, 1, 10000000)
        return n and { prix = n }
    end,
    demission = function() return {} end,
}

local dernieresActions = {}
local function actionPage(nom, json)
    nom = tostring(nom)
    if nom == "fermer" then API.Fermer() return end
    if nom == "pret" then return end
    local f = NETTOYER[nom]
    if not f or O.phase ~= "ouvert" then return end

    local t = RealTime()
    for i = #dernieresActions, 1, -1 do if t - dernieresActions[i] > 1 then table.remove(dernieresActions, i) end end
    if #dernieresActions >= 5 then return end
    dernieresActions[#dernieresActions + 1] = t
    local d = type(json) == "string" and util.JSONToTable(json) or {}
    local propre = f(d or {})
    if not propre then return end
    propre.action = nom
    K.Envoyer(OP.ORDI_ACTION, propre)
end



local rtPortrait, matPortrait
local function portraitVersPage(mat)
    if not mat or (type(mat) ~= "IMaterial" and not (type(mat) == "string")) then return end
    if type(mat) == "string" then
        if string.sub(mat, 1, 5) == "data:" then versPage("portrait", { dataURL = mat }) return end
        mat = Material(mat)
    end
    matPortrait = mat

    hook.Add("PostRender", "KvnMairie_OrdiPortrait", function()
        hook.Remove("PostRender", "KvnMairie_OrdiPortrait")
        if not matPortrait or not O.phase then return end
        rtPortrait = rtPortrait or GetRenderTargetEx("kvn_mairie_ordi_portrait", 128, 128, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE, 2, 0, IMAGE_FORMAT_RGBA8888)
        render.PushRenderTarget(rtPortrait)
        local ok, brut = pcall(function()
            render.Clear(22, 65, 74, 255, true, true)
            cam.Start2D()
                surface.SetMaterial(matPortrait)
                surface.SetDrawColor(255, 255, 255, 255)
                surface.DrawTexturedRect(0, 0, 128, 128)
            cam.End2D()
            return render.Capture({ format = "jpeg", quality = 92, x = 0, y = 0, w = 128, h = 128 })
        end)
        render.PopRenderTarget()
        if ok and brut then
            versPage("portrait", { dataURL = "data:image/jpeg;base64," .. string.gsub(util.Base64Encode(brut), "\n", "") })
        elseif not ok then
            ErrorNoHalt("[Kaven Mairie] portrait de l'ordinateur : " .. tostring(brut) .. "\n")
        end
    end)
end

local function bodygroups(ply)
    local t = {}
    for i = 0, ply:GetNumBodyGroups() - 1 do
        local v = ply:GetBodygroup(i)
        t[#t + 1] = v < 10 and tostring(v) or string.char(87 + v)
    end
    return table.concat(t)
end

local function demanderPortrait()
    if not K.Portrait then return end
    local p = LocalPlayer()
    local fait = false
    local function recu(mat)
        if fait or not O.phase then return end
        fait = true
        portraitVersPage(mat)
    end
    local ok, r = pcall(K.Portrait, p:GetModel(), p:GetSkin(), bodygroups(p), recu, 128, 128)
    if ok and r then recu(r) end
end



local montrerPage

local function creerPage()
    local fond = vgui.Create("EditablePanel")
    fond:SetPos(0, 0)
    fond:SetSize(ScrW(), ScrH())
    fond.Paint = function() end

    fond.OnMousePressed = function() if O.phase == "ouvert" then API.Fermer() end end
    fond.OnKeyCodePressed = function(_, k) if k == KEY_ESCAPE then API.Fermer() end end

    local html = vgui.Create("DHTML", fond)
    html:SetAllowLua(false)
    html:SetPaintedManually(true)
    html:SetMouseInputEnabled(false)
    html:SetPos(0, 0)
    html:SetSize(math.floor(ScrW() * 0.8), math.floor(ScrH() * 0.8))
    html:AddFunction("gmod", "action", function(nom, json)
        local ok, err = pcall(actionPage, nom, json)
        if not ok then ErrorNoHalt("[Kaven Mairie] ordinateur, action " .. tostring(nom) .. " : " .. tostring(err) .. "\n") end
    end)
    html:AddFunction("gmod", "son", function(nom) son(tostring(nom)) end)
    html.OnDocumentReady = function(self)
        if O.html ~= self then return end
        O.pret = true
        envoyerTaille()
        for _, code in ipairs(O.file) do self:RunJavascript(code) end
        O.file = {}
        montrerPage()
    end
    O.pret = false
    O.file = {}
    html:SetHTML(K.PageOrdinateur and K.PageOrdinateur() or "<body style='background:#0A1F26;color:#F4F7F3;font:20px sans-serif'>Page absente</body>")

    fond:MakePopup()
    fond:SetKeyboardInputEnabled(true)
    O.fond, O.html = fond, html
end


function montrerPage()

    if O.visible or not IsValid(O.html) or not O.pret or O.phase ~= "ouvert" then return end
    O.rect = rectCalcule(O.dalle, O.cible)
    if not O.rect then return end
    poserPage(O.rect)
    O.html:SetPaintedManually(false)
    O.html:SetMouseInputEnabled(true)
    O.visible = true
    versPage("afficher", {})
end



local function sortie(x) x = 1 - math.Clamp(x, 0, 1) return 1 - x * x * x end

local finirRetour

hook.Add("CalcView", "KvnMairie_Ordinateur", function(ply, origine, angles, fov)
    if not O.phase then return end
    local c = O.cible
    local vue
    local k = sortie((RealTime() - O.debut) / DUREE)
    if O.phase == "aller" then
        local d = O.depart or { pos = origine, ang = angles, fov = fov }
        vue = { pos = LerpVector(k, d.pos, c.pos), ang = LerpAngle(k, d.ang, c.ang), fov = Lerp(k, d.fov, c.fov) }
        if k >= 1 then
            O.phase = "ouvert"
            montrerPage()
        end
    elseif O.phase == "ouvert" then
        vue = c
    else
        local d = O.depart or c
        vue = { pos = LerpVector(k, d.pos, origine), ang = LerpAngle(k, d.ang, angles), fov = Lerp(k, d.fov, fov) }
        if k >= 1 then finirRetour() end
    end
    O.derniere = { pos = vue.pos, ang = vue.ang, fov = vue.fov }
    return { origin = vue.pos, angles = vue.ang, fov = vue.fov, drawviewer = false }
end)



local CACHES = {
    CHudHealth = true, CHudBattery = true, CHudAmmo = true, CHudSecondaryAmmo = true, CHudCrosshair = true,
    CHudWeaponSelection = true, CHudDamageIndicator = true, CHudZoom = true,
    DarkRP_HUD = true, DarkRP_EntityDisplay = true, DarkRP_LocalPlayerHUD = true, DarkRP_Agenda = true,
    DarkRP_Hungermod = true, DarkRP_LockdownHUD = true, DarkRP_ChatReceivers = true,
}

local function estToujoursMaire()
    local p = LocalPlayer()
    if K.EstMaire and istable(K.Etat) and (K.Etat.maire or "") ~= "" then return K.EstMaire(p) end
    local job = RPExtraTeams and RPExtraTeams[p:Team()]
    return job ~= nil and job.command == (C.CommandeMaire or "maire")
end

local tic = 0
local function surveiller()
    if O.phase ~= "aller" and O.phase ~= "ouvert" then return end
    local p = LocalPlayer()
    local ent = O.ent
    local raison
    if not IsValid(ent) then raison = "entite"
    elseif not IsValid(p) or not p:Alive() then raison = "mort"
    elseif p:GetPos():DistToSqr(ent:GetPos()) > ((C.DistanceOrdinateur or 150) + 40) ^ 2 then raison = "loin"
    elseif not estToujoursMaire() then raison = "mandat"
    elseif gui.IsGameUIVisible() then raison = "menu"
    elseif ent.GetUtilisateur and RealTime() - O.ouvertA > 2 then
        local u = ent:GetUtilisateur()
        if u ~= p then raison = "verrou" end
    end
    if raison then API.Fermer() return end
    if O.phase == "ouvert" and not O.visible then montrerPage() end
    tic = tic + 1
    if tic % 4 == 0 then rafraichir(false) end
end

local function poserHooks()
    hook.Add("HUDShouldDraw", "KvnMairie_Ordinateur", function(nom)
        if CACHES[nom] then return false end
    end)
    hook.Add("PreDrawViewModel", "KvnMairie_Ordinateur", function() return true end)
    hook.Add("PreDrawPlayerHands", "KvnMairie_Ordinateur", function() return true end)
    hook.Add("PrePlayerDraw", "KvnMairie_Ordinateur", function(p) if p == LocalPlayer() then return true end end)
    hook.Add("OnPauseMenuShow", "KvnMairie_Ordinateur", function()
        if O.phase == "aller" or O.phase == "ouvert" then
            API.Fermer()
            return false
        end
    end)

    hook.Add("PostDrawHUD", "KvnMairie_Ordinateur", function()
        if O.phase ~= "ouvert" or not O.visible then return end
        local r = rectMesure(O.dalle)
        if r then poserPage(r) end
    end)
    hook.Add("OnScreenSizeChanged", "KvnMairie_Ordinateur", function()
        if not O.phase or not O.dalle then return end
        if IsValid(O.fond) then O.fond:SetSize(ScrW(), ScrH()) end
        O.cible = vueCible(O.dalle)
        if O.visible then poserPage(rectCalcule(O.dalle, O.cible)) end
    end)
    hook.Add("KvnMairie_Etat", "KvnMairie_Ordinateur", function() rafraichir(false) end)
    timer.Create("KvnMairie_Ordinateur", 0.25, 0, surveiller)
end

local function retirerHooks()
    for _, h in ipairs({ "HUDShouldDraw", "PreDrawViewModel", "PreDrawPlayerHands", "PrePlayerDraw", "OnPauseMenuShow",
        "PostDrawHUD", "OnScreenSizeChanged", "KvnMairie_Etat" }) do
        hook.Remove(h, "KvnMairie_Ordinateur")
    end
    timer.Remove("KvnMairie_Ordinateur")
    hook.Remove("PostRender", "KvnMairie_OrdiPortrait")
end

function finirRetour()
    O.phase = nil
    O.depart, O.derniere, O.cible, O.dalle, O.ent = nil, nil, nil, nil, nil
    retirerHooks()
end



function API.EstOuvert() return O.phase == "aller" or O.phase == "ouvert" end
function API.Entite() return O.ent end

function API.Ouvrir(ent, donnees)
    if isnumber(ent) then ent = Entity(ent) end
    if not IsValid(ent) then return end
    O.serveur = istable(donnees) and donnees or {}
    O.recuA = RealTime()
    if O.phase == "aller" or O.phase == "ouvert" then
        rafraichir(true)
        return
    end

    O.depart = O.phase == "retour" and O.derniere or nil
    O.ent = ent
    O.dalle = dalle(ent)
    O.cible = vueCible(O.dalle)
    O.phase = "aller"
    O.debut = RealTime()
    O.ouvertA = RealTime()
    O.visible = false
    derniereEnvoyee = nil
    retirerHooks()
    poserHooks()
    creerPage()
    envoyerHeure()
    rafraichir(true)
    demanderPortrait()
    son("ouvrir")
end

function API.Fermer()
    if O.phase ~= "aller" and O.phase ~= "ouvert" then return end
    if IsValid(O.fond) then O.fond:Remove() end
    O.fond, O.html, O.pret, O.visible = nil, nil, false, false
    O.file = {}
    O.depart = O.derniere or O.cible
    O.phase = "retour"
    O.debut = RealTime()
    timer.Remove("KvnMairie_Ordinateur")
    K.Envoyer(OP.ORDI_FERMER, {})
    son("fermer")

    timer.Create("KvnMairie_OrdiRetour", DUREE + 0.5, 1, function() if O.phase == "retour" then finirRetour() end end)
end



K.Recevoir[OP.ORDI_OUVRIR] = function(t)
    API.Ouvrir(tonumber(t.ent) or t.ent, t.donnees)
end

K.Recevoir[OP.ORDI_DONNEES] = function(t)
    if not API.EstOuvert() then return end
    local d = istable(t.donnees) and t.donnees or nil
    if d then
        O.serveur = d
        O.recuA = RealTime()
        envoyerHeure()
        rafraichir(true)
    end
    local r = t.resultat or t.retour
    if istable(r) and r.action then
        versPage("retour", { action = tostring(r.action), ok = r.ok ~= false, message = r.message and tostring(r.message) or nil })
    end
end


hook.Add("KvnMairie_Etat", "KvnMairie_OrdiMandat", function(e)
    local p = LocalPlayer()
    local moi = IsValid(p) and e and e.maire ~= "" and e.maire == p:SteamID64()
    if moi and not API.MandatDebut then
        API.MandatDebut = tonumber(e.mandatDepuis) or (K.Maintenant and K.Maintenant()) or os.time()
    elseif not moi then
        API.MandatDebut = nil
    end
end)


gameevent.Listen("entity_killed")
hook.Add("entity_killed", "KvnMairie_Ordinateur", function(d)
    if API.EstOuvert() and IsValid(LocalPlayer()) and d.entindex_killed == LocalPlayer():EntIndex() then API.Fermer() end
end)


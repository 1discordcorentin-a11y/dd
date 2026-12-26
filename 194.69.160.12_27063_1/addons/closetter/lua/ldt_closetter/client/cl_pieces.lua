-- oink.industries
-- lua source: addons/closetter/lua/ldt_closetter/client/cl_pieces.lua
--[[----------------------------------------------------------------------------
    LBDH : géométrie des pièces de la tenue. Sert à deux choses :
      - accrocher les points de l'armoire sur la pièce portée (casque sur le casque,
        écusson sur l'épaule…) ; ils suivent le soldat quand il tourne ou change de pose ;
      - rendre une pièce seule dans une vignette (tous les autres matériaux invisibles).

    Une pièce = (groupe, valeur). Ses sommets sont ceux présents avec cette valeur et
    absents avec la valeur « vide » du groupe (util.GetModelMeshes avec le masque
    studiomdl). Pièges vérifiés le 25/10 : les sommets sont dans un repère tourné de
    90° en lacet par rapport aux os (os = (-y, x, z)) ; les index de poids sont bien
    ceux du squelette. Le calcul (deux lectures du maillage complet) se fait en différé,
    une pièce par image, et le résultat est gardé par modèle pour toute la session.
------------------------------------------------------------------------------]]
local PZ = LDT_Closetter.Pieces or {}
LDT_Closetter.Pieces = PZ
PZ.cache = PZ.cache or {}
PZ.refs = PZ.refs or {}
PZ.file = PZ.file or {}
PZ.enFile = PZ.enFile or {}

local function Cle(modele, id, v) return string.lower(modele) .. "|" .. id .. ":" .. v end

--------------------------------------------------------------------------------
-- util.GetModelMeshes (16/12 soir, son retour : « ça bug toujours l'armoire, c'est pas fluide »). Son journal des gels
-- (data/lbdh_freeze/cl_2026-12-16.txt, 21 h 13) : 10 gels de 0,3 à 1,1 s d'affilée à la première ouverture d'une tenue
-- jamais vue sur son PC, un par maillage de pièce, plus 3 de 0,3 à 0,5 s pour les positions des pièces. Un groupe sans
-- valeur vide (grades, galons, variantes) faisait 4 appels par pièce (3 autres valeurs + la pièce) et les refaisait
-- pour chaque pièce du groupe : 20 appels pour 5 pièces, et autant pour leurs positions. Désormais :
--   - un seul point d'entrée, PZ.Meshes, qui garde ses 2 derniers résultats 4 s (la position puis le maillage d'une
--     pièce, ou deux pièces voisines, redemandent souvent le même masque à la suite) ;
--   - les signatures et les sommets « vides » d'un masque sont gardés jusqu'à la fermeture : chaque valeur d'un
--     groupe n'est lue qu'une fois ;
--   - un seul calcul lourd par image pour les deux files (pièces et maillages), 0,12 s au moins entre deux, et
--     aucun pendant un clic : le clic, le survol et l'aperçu passent d'abord.
-- Le premier passage sur une tenue jamais vue reste un calcul (une fois par PC et par version du modèle).
--------------------------------------------------------------------------------
PZ.mesure = PZ.mesure or { gmm = 0, gmmT = 0, pieces = 0, maillages = 0 }
PZ.dejaM = PZ.dejaM or {}
PZ.signatures = PZ.signatures or {}
local derniersMeshes = {}   -- { cle, meshes, t }

-- 19/12 (son retour : « tu peux pas régler les gels ? ») : les maillages sont lus directement dans les fichiers du
-- modèle (cl_mdl.lua), par tranches de 3 ms au plus par image ; util.GetModelMeshes ne sert plus qu'en secours (fichier
-- illisible ou format inattendu). `seul` : un seul groupe (la pièce), sans relire le reste du soldat.
if not LDT_Closetter.Mdl then include("ldt_closetter/client/cl_mdl.lua") end
local MDL = LDT_Closetter.Mdl
PZ.mesure.secours = PZ.mesure.secours or 0
-- une pause possible toutes les 128 itérations des boucles de calcul (cède la main si la tranche est épuisée) ;
-- `poids` : une itération lourde compte pour plusieurs
local tics = 0
local function Tic(poids)
    tics = tics + (poids or 1)
    if tics >= 128 then tics = 0 MDL.Pause() end
end
local function Lecteur(modele)
    local ref = PZ.refs[modele]
    return MDL.Modele(modele, function() return IsValid(ref) and ref:GetMaterials() or nil end)
end

local function EnCache(modele, masque)
    local cle = string.lower(modele) .. "#" .. masque
    for _, e in ipairs(derniersMeshes) do if e.cle == cle and RealTime() - e.t <= 4 then return true end end
    return false
end

function PZ.Meshes(modele, masque, seul, tri)
    local lm = Lecteur(modele)
    if lm then
        local ok, r = pcall(MDL.Meshes, lm, masque, seul, tri)
        if ok then return r end
        print("[closetter] lecture directe " .. modele .. " : " .. tostring(r) .. " (repli sur util.GetModelMeshes)")
        MDL.Oublier(modele)
    end
    PZ.mesure.secours = PZ.mesure.secours + 1
    local cle = string.lower(modele) .. "#" .. masque
    local maintenant = RealTime()
    for i = #derniersMeshes, 1, -1 do
        local e = derniersMeshes[i]
        if e.cle == cle and maintenant - e.t <= 4 then
            e.t = maintenant
            return e.meshes
        end
        if maintenant - e.t > 4 then table.remove(derniersMeshes, i) end
    end
    local t0 = SysTime()
    local meshes = MDL.Aplatir(util.GetModelMeshes(modele, 0, masque) or {})
    PZ.mesure.gmm = PZ.mesure.gmm + 1
    PZ.mesure.gmmT = PZ.mesure.gmmT + (SysTime() - t0)
    derniersMeshes[#derniersMeshes + 1] = { cle = cle, meshes = meshes, t = maintenant }
    if #derniersMeshes > 2 then table.remove(derniersMeshes, 1) end
    return meshes
end

local dernierCalcul, dernierClic, imageCalcul = -1, -1, -1
function PZ.PeutCalculer()
    local t = RealTime()
    if input.IsMouseDown(MOUSE_LEFT) or input.IsMouseDown(MOUSE_RIGHT) then dernierClic = t return false end
    if imageCalcul == FrameNumber() then return false end
    -- 18/12 (son retour : « beaucoup de vignettes restent sans image ») : 0,25 s entre deux lectures et 0,25 s de
    -- pause après chaque clic laissaient la file avancer à peine pendant qu'on navigue ; 0,1 s désormais
    return t - dernierCalcul >= 0.1 and t - dernierClic >= 0.1
end
function PZ.Calcule() dernierCalcul, imageCalcul = RealTime(), FrameNumber() end
-- pas de clic en cours ni récent, pas de calcul dans cette image : la préparation de fond peut avancer
function PZ.Calme()
    if input.IsMouseDown(MOUSE_LEFT) or input.IsMouseDown(MOUSE_RIGHT) then dernierClic = RealTime() return false end
    return imageCalcul ~= FrameNumber() and RealTime() - dernierClic >= 0.1
end

--------------------------------------------------------------------------------
-- Files de calcul (18/12, son retour : « les images n'apparaissent pas toutes, beaucoup restent sans image ») : la
-- file était servie dans l'ordre d'arrivée et gardait tout ce qui avait été demandé. Chaque boîte ouverte, chaque
-- modèle essayé y ajoutait ses pièces : la boîte affichée attendait derrière celles qu'on avait déjà quittées, à une
-- lecture du modèle par 0,25 s. Désormais une demande est oubliée si personne ne l'a renouvelée depuis 2 s (une
-- vignette ou une bulle affichée la renouvelle à chaque image), et la plus récemment demandée passe d'abord.
--------------------------------------------------------------------------------
local OUBLI = 2

-- 19/12 : chaque calcul (position ou maillage d'une pièce) tourne dans une coroutine. La lecture des fichiers
-- (cl_mdl.lua) et la relecture du disque cèdent la main dès que le travail de l'image dépasse BUDGET : un calcul
-- s'étale sur plusieurs images au lieu d'en geler une. Pendant un clic, demi-budget.
local BUDGET = 0.003
local imageTravail, tempsImage, debutTranche, budgetCourant, dansTravail = -1, 0, 0, BUDGET, false
MDL.Pause = function()
    if dansTravail and SysTime() - debutTranche > budgetCourant then coroutine.yield() end
end
PZ.Pause = MDL.Pause
-- Fait avancer le travail `t` ({ co }) dans le budget de l'image ; vrai quand il est fini (t.ok, t.a, t.b remplis)
local function Reprendre(t)
    local f = FrameNumber()
    if f ~= imageTravail then imageTravail, tempsImage = f, 0 end
    local budget = (input.IsMouseDown(MOUSE_LEFT) or input.IsMouseDown(MOUSE_RIGHT)) and BUDGET / 2 or BUDGET
    if tempsImage >= budget then return false end
    local t0 = SysTime()
    debutTranche, budgetCourant, dansTravail = t0 - tempsImage, budget, true
    local ok, a, b = coroutine.resume(t.co)
    dansTravail = false
    local dt = SysTime() - t0
    tempsImage = tempsImage + dt
    PZ.mesure.tranches = (PZ.mesure.tranches or 0) + 1
    if dt > (PZ.mesure.trancheMax or 0) then PZ.mesure.trancheMax = dt end
    if coroutine.status(t.co) ~= "dead" then return false end
    t.ok, t.a, t.b = ok, a, b
    return true
end
local function Purger(file, enFile)
    local t = RealTime()
    for i = #file, 1, -1 do
        local e = file[i]
        if t - (e.vu or t) > OUBLI then
            table.remove(file, i)
            enFile[e.cle] = nil
        end
    end
end
-- indice de la demande la plus récente (à égalité, la dernière arrivée : la boîte qu'on vient d'ouvrir)
local function PlusRecente(file)
    local bi, bv
    for i, e in ipairs(file) do
        if not bv or (e.vu or 0) >= bv then bi, bv = i, e.vu or 0 end
    end
    return bi
end
local function Demander(file, enFile, cle, e)
    local x = enFile[cle]
    if istable(x) then x.vu = RealTime() return false end
    e.vu = RealTime()
    enFile[cle] = e
    file[#file + 1] = e
    return true
end

--------------------------------------------------------------------------------
-- Cache sur disque (08/11, son retour : « ça lag quand on ouvre le menu, qu'on change de modèle ») : chaque
-- util.GetModelMeshes coûte 100 à 250 ms (mesuré sur le test : 18 appels, 677 ms, pour la cérémonie), une fois par
-- pièce et par session. Le résultat est écrit dans data/lbdh_armoire/pieces_<crc>_<taille>.json et relu aux
-- sessions suivantes : plus aucun calcul pour une tenue déjà vue sur ce PC. La taille du .mdl fait partie de la clé
-- (nouvelle version du modèle = nouveau cache).
--------------------------------------------------------------------------------
PZ.disque = PZ.disque or {}   -- modèle -> true quand son fichier a été lu
PZ.sale = PZ.sale or {}       -- modèle -> true quand des pièces calculées restent à écrire
local DOSSIER_CACHE = "lbdh_armoire"

local function Emballer(v)
    local t = type(v)
    if t == "Vector" then return { __v = { v.x, v.y, v.z } } end
    if t == "Angle" then return { __a = { v.p, v.y, v.r } } end
    if t == "table" then
        local o = {}
        for k, x in pairs(v) do o[k] = Emballer(x) end
        return o
    end
    return v
end

local function Deballer(v)
    if type(v) ~= "table" then return v end
    if v.__v then return Vector(v.__v[1], v.__v[2], v.__v[3]) end
    if v.__a then return Angle(v.__a[1], v.__a[2], v.__a[3]) end
    local o = {}
    for k, x in pairs(v) do
        -- les clés numériques repassent en nombres (le JSON les a rendues en chaînes)
        local n = tonumber(k)
        o[(n and tostring(n) == k) and n or k] = Deballer(x)
    end
    return o
end

-- Taille du .mdl (fait partie des noms de fichiers : nouvelle version du modèle = nouveau calcul). 19/12 : gardée,
-- file.Size sur un modèle coûte ~2 ms (recherche dans tous les packs montés), mesuré en jeu
local tailles = {}
local function Taille(m)
    local t = tailles[m]
    if not t then t = file.Size(m, "GAME") or 0 tailles[m] = t end
    return t
end

local function FichierCache(modele)
    local m = string.lower(modele)
    return DOSSIER_CACHE .. "/pieces_" .. util.CRC(m) .. "_" .. Taille(m) .. ".json"
end

local function CleServeur(modele)
    local m = string.lower(modele)
    return util.CRC(m) .. "_" .. Taille(m)
end

local function Absorber(txt, modele, origine)
    local ok, t = pcall(util.JSONToTable, txt)
    if not ok or not istable(t) then return false end
    local n = 0
    for cle, r in pairs(t) do
        if PZ.cache[cle] == nil then PZ.cache[cle] = Deballer(r) n = n + 1 end
    end
    if n > 0 then print("[closetter] pièces relues (" .. origine .. ") : " .. n .. " (" .. modele .. ")") end
    return true
end

-- Cache PARTAGÉ par le serveur (08/11, son retour : « si j'ai le lag, les joueurs aussi : il faut régler sur le
-- serveur ») : sans fichier local, le client demande au serveur (sv_pieces.lua) et attend sa réponse 2 s avant de
-- calculer ; s'il doit calculer, il dépose le résultat pour les suivants (PZ.absent).
PZ.attente = PZ.attente or {}   -- modèle -> CurTime() de la demande en cours
PZ.absent = PZ.absent or {}     -- modèle -> true : le serveur n'avait rien, déposer après calcul
PZ.parCle = PZ.parCle or {}     -- clé serveur -> modèle

function PZ.ChargerDisque(modele)
    if PZ.disque[modele] then return end
    PZ.disque[modele] = true
    local txt = file.Read(FichierCache(modele), "DATA")
    if txt and Absorber(txt, modele, "disque") then return end
    local cle = CleServeur(modele)
    PZ.parCle[cle] = modele
    PZ.attente[modele] = CurTime()
    net.Start("LDT_Closetter.Pieces")
        net.WriteUInt(0, 2)
        net.WriteString(cle)
    net.SendToServer()
end

net.Receive("LDT_Closetter.Pieces", function()
    local cle = net.ReadString()
    local modele = PZ.parCle[cle]
    if not modele then return end
    PZ.attente[modele] = nil
    if not net.ReadBool() then PZ.absent[modele] = true return end
    local n = net.ReadUInt(32)
    if n == 0 then PZ.absent[modele] = true return end
    local txt = util.Decompress(net.ReadData(n), 4000000)
    if not txt or not Absorber(txt, modele, "serveur") then PZ.absent[modele] = true return end
    file.CreateDir(DOSSIER_CACHE)
    file.Write(FichierCache(modele), txt)
end)

function PZ.Deposer(modele)
    PZ.absent[modele] = nil
    local txt = file.Read(FichierCache(modele), "DATA")
    local data = txt and util.Compress(txt)
    if not data or #data > 60000 then return end
    net.Start("LDT_Closetter.Pieces")
        net.WriteUInt(1, 2)
        net.WriteString(CleServeur(modele))
        net.WriteUInt(#data, 32)
        net.WriteData(data, #data)
    net.SendToServer()
end

function PZ.SauverDisque(modele)
    PZ.sale[modele] = nil
    local prefixe, t = string.lower(modele) .. "|", {}
    for cle, r in pairs(PZ.cache) do
        if string.sub(cle, 1, #prefixe) == prefixe then t[cle] = Emballer(r) end
    end
    if not next(t) then return end
    local json = util.TableToJSON(t)
    if not json then return end
    file.CreateDir(DOSSIER_CACHE)
    file.Write(FichierCache(modele), json)
end

-- Modèle client en pose de référence (jamais dessiné), un par modèle
function PZ.Reference(modele)
    local r = PZ.refs[modele]
    if IsValid(r) then return r end
    r = ClientsideModel(modele, RENDERGROUP_OPAQUE)
    if not IsValid(r) then return end
    r:SetNoDraw(true)
    for _, nom in ipairs({ "reference", "ragdoll", "idle_all_01" }) do
        local seq = r:LookupSequence(nom)
        if seq and seq > 0 then r:ResetSequence(seq) r:SetCycle(0) break end
    end
    r:SetupBones()
    PZ.refs[modele] = r
    return r
end

-- Masque studiomdl d'un jeu de valeurs { [id] = valeur } (les autres groupes à 0)
local function Masque(ref, valeurs)
    local m, base = 0, 1
    for _, g in ipairs(ref:GetBodyGroups()) do
        m = m + (valeurs[g.id] or 0) * base
        base = base * g.num
    end
    return m
end

-- Les autres groupes à leur valeur vide quand ils en ont une : util.GetModelMeshes rend tout le modèle, et son coût
-- suit le nombre de sommets (mesuré le 10/11 : 70 à 300 ms par pièce avec les autres groupes à 0, casque et brêlage
-- compris). La comparaison « avec / sans » reste juste : les deux appels partagent la même base.
local function BaseVide(ref, id)
    local t = {}
    for _, g in ipairs(ref:GetBodyGroups()) do
        if g.id ~= id and g.num > 1 then
            for k = 0, g.num - 1 do
                local s = string.lower(g.submodels[k] or "")
                if s == "" or s == "empty" or s == "blank" or s == "none" then t[g.id] = k break end
            end
        end
    end
    return t
end

-- 16/12 (2e retour du soir, journal : encore 40 gels de 0,1 à 0,5 s en ouvrant des tenues neuves) : la position et
-- le maillage d'une pièce lisent maintenant le MÊME masque (autres groupes à leur valeur vide). Un seul
-- util.GetModelMeshes sert aux deux, et il est plus léger (moins de sommets). Le résultat ne change pas : les autres
-- groupes sont d'autres parties du modèle, présentes à l'identique dans « avec » et « sans ».
local function MasqueBase(ref, id, valeur)
    local b = BaseVide(ref, id)
    b[id] = valeur
    return Masque(ref, b)
end

local function Sommets(modele, ref, id, v)
    local parMat = {}
    for _, m in ipairs(PZ.Meshes(modele, MasqueBase(ref, id, v), id)) do
        local l = parMat[m.material] or {}
        parMat[m.material] = l
        for _, vt in ipairs(m.verticies or {}) do Tic() l[#l + 1] = vt end
    end
    return parMat
end

-- Clé d'un sommet (position au dixième d'unité). 19/12 : un nombre plutôt qu'une chaîne « x:y:z » (des dizaines de
-- milliers de chaînes par tenue chargeaient le ramasse-miettes, qui gelait le jeu à son tour) ; même arrondi qu'avant
local function CleXYZ(x, y, z)
    x, y, z = math.floor(x * 10 + 0.5), math.floor(y * 10 + 0.5), math.floor(z * 10 + 0.5)
    if x > -8192 and x < 8192 and y > -8192 and y < 8192 and z > -8192 and z < 8192 then
        return ((x + 8192) * 16384 + (y + 8192)) * 16384 + (z + 8192)
    end
    return x .. ":" .. y .. ":" .. z
end
-- Sommets (par matériau) d'un masque : ceux de la valeur « vide », à retirer de la pièce. Gardés par masque
-- (16/12) : toutes les pièces d'un groupe, positions et maillages, partagent la même valeur vide.
local function SommetsVides(modele, masque)
    local cle = string.lower(modele) .. "#" .. masque
    local t = PZ.dejaM[cle]
    if t then return t end
    t = {}
    -- 19/12 : en lecture directe, seules les positions sont lues (aucun sommet créé), gardées par sous-modèle ;
    -- la table d'un matériau interroge les ensembles des sous-modèles du masque, sans les recopier
    local lm = Lecteur(modele)
    if lm then
        local ok, parSous = pcall(MDL.ClesMasque, lm, masque, CleXYZ)
        if ok then
            local listes = {}
            for _, parMat in ipairs(parSous) do
                for mat, ens in pairs(parMat) do
                    local l = listes[mat]
                    if not l then
                        l = {}
                        listes[mat] = l
                        t[mat] = setmetatable({}, { __index = function(_, k)
                            for i = 1, #l do if l[i][k] then return true end end
                        end })
                    end
                    l[#l + 1] = ens
                end
            end
            PZ.dejaM[cle] = t
            return t
        end
        print("[closetter] lecture directe " .. modele .. " : " .. tostring(parSous) .. " (repli sur util.GetModelMeshes)")
        MDL.Oublier(modele)
    end
    for _, m in ipairs(PZ.Meshes(modele, masque)) do
        local s = t[m.material] or {}
        t[m.material] = s
        for _, vt in ipairs(m.verticies or {}) do Tic()
            s[CleXYZ(vt[1], vt[2], vt[3])] = true
        end
    end
    PZ.dejaM[cle] = t
    return t
end
local function Deja(modele, ref, id, vide)
    return SommetsVides(modele, MasqueBase(ref, id, vide))
end

-- Groupe sans valeur vide (`autres` = d'autres valeurs du groupe) : la différence de sommets rognerait la pièce
-- (deux galons partagent le fond). On compare des maillages entiers : ceux présents dans toutes les autres valeurs
-- sont le corps, ceux propres à la valeur `v` sont la pièce.
local function Signature(m)
    local vs = m.verticies or {}
    local a, b = vs[1], vs[#vs]
    local function P(q) return q and (math.Round(q[1], 1) .. "," .. math.Round(q[2], 1) .. "," .. math.Round(q[3], 1)) or "" end
    return m.material .. "#" .. #vs .. "#" .. P(a) .. "#" .. P(b)
end
-- Signatures des maillages d'un masque, gardées (16/12) : chaque autre valeur d'un groupe n'est lue qu'une fois
local function SignaturesMasque(modele, masque, seul)
    local cle = string.lower(modele) .. "#" .. masque .. "#" .. tostring(seul)
    local s = PZ.signatures[cle]
    if s then return s end
    s = {}
    for _, m in ipairs(PZ.Meshes(modele, masque, seul)) do s[Signature(m)] = true end
    PZ.signatures[cle] = s
    return s
end
-- Maillages présents dans toutes les autres valeurs (le corps), `masqueDe(u)` = masque de la valeur u
local function Communs(modele, autres, masqueDe, seul)
    local communs
    for _, u in ipairs(autres) do
        local s = SignaturesMasque(modele, masqueDe(u), seul)
        if communs then
            for k in pairs(communs) do if not s[k] then communs[k] = nil end end
        else
            communs = {}
            for k in pairs(s) do communs[k] = true end
        end
    end
    return communs or {}
end
local function Propres(modele, ref, id, v, autres)
    local communs = Communs(modele, autres, function(u) return MasqueBase(ref, id, u) end, id)
    local parMat = {}
    for _, m in ipairs(PZ.Meshes(modele, MasqueBase(ref, id, v), id)) do
        if not communs[Signature(m)] then
            local l = parMat[m.material] or {}
            parMat[m.material] = l
            for _, vt in ipairs(m.verticies or {}) do Tic() l[#l + 1] = vt end
        end
    end
    return parMat
end

-- Autres valeurs d'un groupe sans valeur vide (au plus 3, réparties), pour Propres
function PZ.Autres(num, v)
    local t = {}
    for i = 1, 3 do
        local u = (v + math.max(1, math.floor(i * num / 4))) % num
        if u ~= v and not table.HasValue(t, u) then t[#t + 1] = u end
    end
    if #t == 0 then t[1] = (v + 1) % num end
    return t
end

-- Vrai si la pièce (position ou maillage) se calcule sans nouvel util.GetModelMeshes : son masque vient d'être lu
-- et sa valeur vide (ou ses autres valeurs) aussi. Elle passe alors tout de suite, sans attendre son tour.
function PZ.SansLecture(modele, id, v, vide)
    local ref = PZ.refs[modele]
    if not IsValid(ref) then return false end
    if not EnCache(modele, MasqueBase(ref, id, v)) then return false end
    local m = string.lower(modele) .. "#"
    if istable(vide) then
        for _, u in ipairs(vide) do if not PZ.signatures[m .. MasqueBase(ref, id, u) .. "#" .. id] then return false end end
        return true
    end
    return PZ.dejaM[m .. MasqueBase(ref, id, vide)] ~= nil
end

-- Lit UNE donnée manquante de la pièce (sommets de sa valeur vide, ou signatures d'une de ses autres valeurs) : vrai
-- si une lecture a eu lieu. Un groupe sans valeur vide lisait ses 3 autres valeurs et la pièce dans la même image
-- (un gel de 4 lectures) ; elles sont maintenant étalées, une par tour.
function PZ.PreparerUn(modele, id, v, vide)
    local ref = PZ.Reference(modele)
    if not IsValid(ref) then return false end
    local m = string.lower(modele) .. "#"
    if istable(vide) then
        for _, u in ipairs(vide) do
            local mk = MasqueBase(ref, id, u)
            if not PZ.signatures[m .. mk .. "#" .. id] then SignaturesMasque(modele, mk, id) return true end
        end
        return false
    end
    local mk = MasqueBase(ref, id, vide)
    if PZ.dejaM[m .. mk] then return false end
    SommetsVides(modele, mk)
    return true
end

local function Calculer(modele, id, v, vide)
    local ref = PZ.Reference(modele)
    if not IsValid(ref) then return { rien = true } end
    local sans, avec
    if istable(vide) then
        sans, avec = {}, Propres(modele, ref, id, v, vide)
    else
        sans, avec = Deja(modele, ref, id, vide), Sommets(modele, ref, id, v)
    end
    local mats, mn, mx, os = {}, nil, nil, {}
    local sx, sy, sz, nbs = 0, 0, 0, 0
    local pts3 = {}   -- sommets de la pièce (repère des os) avec leur normale, pour la vignette
    for mat, pts in pairs(avec) do
        local deja = sans[mat] or {}
        local n = 0
        for _, vt in ipairs(pts) do Tic()
            if not deja[CleXYZ(vt[1], vt[2], vt[3])] then
                n = n + 1
                local x, y, z = -vt[2], vt[1], vt[3]
                sx, sy, sz, nbs = sx + x, sy + y, sz + z, nbs + 1
                pts3[#pts3 + 1] = { x, y, z, -vt[5], vt[4], vt[6], vt[9] }
                if mn then
                    if x < mn.x then mn.x = x end if y < mn.y then mn.y = y end if z < mn.z then mn.z = z end
                    if x > mx.x then mx.x = x end if y > mx.y then mx.y = y end if z > mx.z then mx.z = z end
                else
                    mn, mx = Vector(x, y, z), Vector(x, y, z)
                end
                local b0 = vt[9]
                if b0 then os[b0] = (os[b0] or 0) + 1 end
            end
        end
        if n > 0 then mats[mat] = true end
    end
    if nbs == 0 then return { rien = true } end
    -- centre = centroïde des sommets (le corps d'un sac plutôt que le milieu de sa bretelle)
    local r = { mats = mats, centre = Vector(sx / nbs, sy / nbs, sz / nbs), rayon = (mx - mn):Length() / 2, id = id }
    local meilleur, nb = nil, 0
    for b, n in pairs(os) do if n > nb then meilleur, nb = b, n end end
    -- vignette : l'amas de sommets le plus gros (une seule médaille quand il y en a deux),
    -- son centre, son rayon et sa normale moyenne (la caméra se place en face)
    local cellule = 2.5
    local cellules, ordre = {}, {}
    for i, p in ipairs(pts3) do Tic()
        local cle = math.floor(p[1] / cellule) .. ":" .. math.floor(p[2] / cellule) .. ":" .. math.floor(p[3] / cellule)
        if not cellules[cle] then cellules[cle] = { cx = math.floor(p[1] / cellule), cy = math.floor(p[2] / cellule), cz = math.floor(p[3] / cellule), pts = {} } ordre[#ordre + 1] = cle end
        local c = cellules[cle].pts
        c[#c + 1] = i
    end
    -- une pièce en plusieurs morceaux (grade allemand : aigle de poitrine, pattes de col, épaulettes, galon de
    -- manche) : le grade se lit sur l'épaule ou la manche, on préfère l'amas porté par le bras s'il est conséquent
    local vu, meilleurAmas, meilleurN = {}, nil, 0
    local brasAmas, brasN = nil, 0
    for _, cle in ipairs(ordre) do
        if not vu[cle] then
            local amas, pile, n = {}, { cle }, 0
            vu[cle] = true
            while #pile > 0 do
                local k = table.remove(pile)
                local c = cellules[k]
                for _, i in ipairs(c.pts) do Tic() amas[#amas + 1] = i end
                n = n + #c.pts
                for dx = -1, 1 do for dy = -1, 1 do for dz = -1, 1 do
                    local k2 = (c.cx + dx) .. ":" .. (c.cy + dy) .. ":" .. (c.cz + dz)
                    if cellules[k2] and not vu[k2] then vu[k2] = true pile[#pile + 1] = k2 end
                end end end
            end
            if n > meilleurN then meilleurAmas, meilleurN = amas, n end
            local cpt, ob, ob_n = {}, nil, 0
            for _, i in ipairs(amas) do Tic()
                local b = pts3[i][7]
                if b then cpt[b] = (cpt[b] or 0) + 1 if cpt[b] > ob_n then ob, ob_n = b, cpt[b] end end
            end
            local nom = ob and string.lower(ref:GetBoneName(ob) or "") or ""
            if n > brasN and (string.find(nom, "clavicle", 1, true) or string.find(nom, "upperarm", 1, true) or string.find(nom, "bicep", 1, true) or string.find(nom, "shoulder", 1, true)) then
                brasAmas, brasN = amas, n
            end
        end
    end
    if brasAmas and brasAmas ~= meilleurAmas and brasN >= 0.2 * meilleurN then meilleurAmas, meilleurN = brasAmas, brasN end
    if meilleurAmas then
        local vmn, vmx = Vector(math.huge, math.huge, math.huge), Vector(-math.huge, -math.huge, -math.huge)
        local vs, vn = Vector(0, 0, 0), Vector(0, 0, 0)
        for _, i in ipairs(meilleurAmas) do Tic()
            local p = pts3[i]
            vs.x, vs.y, vs.z = vs.x + p[1], vs.y + p[2], vs.z + p[3]
            vn.x, vn.y, vn.z = vn.x + p[4], vn.y + p[5], vn.z + p[6]
            if p[1] < vmn.x then vmn.x = p[1] end if p[2] < vmn.y then vmn.y = p[2] end if p[3] < vmn.z then vmn.z = p[3] end
            if p[1] > vmx.x then vmx.x = p[1] end if p[2] > vmx.y then vmx.y = p[2] end if p[3] > vmx.z then vmx.z = p[3] end
        end
        local k = #meilleurAmas
        local c = vs / k
        -- plan de la pièce par analyse en composantes principales : l'axe de plus petite variance est
        -- sa face (ruban, insigne, écusson). Pièce « plate » seulement si cet axe est net ; sinon
        -- (casque, sac…) pas de normale, la vignette garde la vue de trois quarts.
        local xx, yy, zz, xy, xz, yz = 0, 0, 0, 0, 0, 0
        for _, i in ipairs(meilleurAmas) do Tic()
            local p = pts3[i]
            local dx, dy, dz = p[1] - c.x, p[2] - c.y, p[3] - c.z
            xx, yy, zz = xx + dx * dx, yy + dy * dy, zz + dz * dz
            xy, xz, yz = xy + dx * dy, xz + dx * dz, yz + dy * dz
        end
        xx, yy, zz, xy, xz, yz = xx / k, yy / k, zz / k, xy / k, xz / k, yz / k
        local function Mul(v, s0)
            -- (s0·I − C)·v
            return Vector(s0 * v.x - (xx * v.x + xy * v.y + xz * v.z),
                          s0 * v.y - (xy * v.x + yy * v.y + yz * v.z),
                          s0 * v.z - (xz * v.x + yz * v.y + zz * v.z))
        end
        local trace = xx + yy + zz
        local normale = Vector(1, 0.37, 0.21)
        normale:Normalize()
        for _ = 1, 48 do
            local v = Mul(normale, trace)
            if v:Length() < 1e-9 then break end
            v:Normalize()
            normale = v
        end
        -- variance le long de la normale, comparée à la plus grande dans le plan
        local function Var(v) return xx * v.x * v.x + yy * v.y * v.y + zz * v.z * v.z + 2 * (xy * v.x * v.y + xz * v.x * v.z + yz * v.y * v.z) end
        local l3 = Var(normale)
        -- plus grande variance (itération sur C), pour avoir la variance intermédiaire l2
        local grand = Vector(0.21, 0.37, 1)
        grand:Normalize()
        for _ = 1, 48 do
            local v = Vector(xx * grand.x + xy * grand.y + xz * grand.z, xy * grand.x + yy * grand.y + yz * grand.z, xz * grand.x + yz * grand.y + zz * grand.z)
            if v:Length() < 1e-9 then break end
            v:Normalize()
            grand = v
        end
        local l1 = Var(grand)
        local milieu = math.max(trace - l1 - l3, 1e-6)
        local rayon = math.max((vmx - vmn):Length() / 2, 0.6)
        -- plate : nettement plus mince que large ; une petite pièce cousue sur une manche courbe
        -- (barrettes, écusson) l'est moins, on l'accepte aussi
        -- « vers l'extérieur » : depuis l'axe de l'os porteur (le bras pour une manche, le dos pour la
        -- poitrine) ; à défaut, depuis l'axe vertical du soldat
        local osAmas, nbA = nil, 0
        do
            local cpt = {}
            for _, i in ipairs(meilleurAmas) do Tic()
                local b = pts3[i][7]
                if b then cpt[b] = (cpt[b] or 0) + 1 end
            end
            for b, n in pairs(cpt) do if n > nbA then osAmas, nbA = b, n end end
        end
        osAmas = osAmas or meilleur
        -- os auxiliaires (biceps, avant-bras tordu) : pas toujours mis à jour sur un modèle client posé, la
        -- vignette décrochait de la pièce ; on se rattache à l'os principal du membre
        if osAmas then
            local nomO = ref:GetBoneName(osAmas) or ""
            local principal = string.gsub(string.gsub(nomO, "_Bicep$", "_UpperArm"), "_Ulna$", "_Forearm")
            if principal ~= nomO then
                local b = ref:LookupBone(principal)
                if b then osAmas = b end
            end
        end
        local dehors
        local mo = osAmas and ref:GetBoneMatrix(osAmas)
        if mo then
            local axe = mo:GetForward()
            local d = c - mo:GetTranslation()
            d = d - axe * d:Dot(axe)
            if d:Length() > 0.05 then dehors = d:GetNormalized() end
        end
        if not dehors then
            dehors = Vector(c.x, c.y, 0)
            if dehors:Length() < 0.01 then dehors = Vector(1, 0, 0) end
            dehors:Normalize()
        end
        -- plate et nette (ruban, insigne) : la normale du plan ; petite pièce courbe cousue sur un
        -- membre (barrettes, écusson de manche) : la direction « vers l'extérieur »
        -- seulement pour les petites pièces (insignes, rubans, barrettes) : un casque ou un sac garde la
        -- vue de trois quarts (sinon on le voit par en dessous)
        local plat = rayon < 4.5 and l3 < 0.2 * milieu
        if not plat and rayon < 4.5 then normale = dehors plat = true end
        local ev, eu
        if plat then
            if normale:Dot(dehors) < 0 then normale = -normale end
            -- demi-largeur et demi-hauteur dans le plan (haut = verticale projetée)
            local u = Vector(0, 0, 1) - normale * normale.z
            if u:Length() < 0.2 then u = Vector(1, 0, 0) - normale * normale.x end
            u:Normalize()
            local v = normale:Cross(u)
            ev, eu = 0, 0
            for _, i in ipairs(meilleurAmas) do Tic()
                local p = pts3[i]
                local d = Vector(p[1] - c.x, p[2] - c.y, p[3] - c.z)
                ev, eu = math.max(ev, math.abs(d:Dot(v))), math.max(eu, math.abs(d:Dot(u)))
            end
        else
            normale = nil
        end
        r.vignette = { centre = c, rayon = rayon, normale = normale, ev = ev, eu = eu }
        -- repère de l'amas : son propre os
        if mo then
            r.vignette.os, r.vignette.osNom = osAmas, ref:GetBoneName(osAmas)
            r.vignette.decalage = WorldToLocal(c, Angle(0, 0, 0), mo:GetTranslation(), mo:GetAngles())
            if normale then r.vignette.normaleLocale = WorldToLocal(normale, Angle(0, 0, 0), Vector(0, 0, 0), mo:GetAngles()) end
        end
    end
    local m = meilleur and ref:GetBoneMatrix(meilleur)
    if m then
        r.os = meilleur
        r.osNom = ref:GetBoneName(meilleur)
        r.decalage = WorldToLocal(r.centre, Angle(0, 0, 0), m:GetTranslation(), m:GetAngles())
        if r.vignette and not r.vignette.os then
            r.vignette.os, r.vignette.osNom = meilleur, r.osNom
            r.vignette.decalage = WorldToLocal(r.vignette.centre, Angle(0, 0, 0), m:GetTranslation(), m:GetAngles())
            if r.vignette.normale then r.vignette.normaleLocale = WorldToLocal(r.vignette.normale, Angle(0, 0, 0), Vector(0, 0, 0), m:GetAngles()) end
        end
    end
    return r
end

-- La pièce si elle est déjà calculée, sinon nil et son calcul est mis en file
function PZ.Obtenir(modele, id, v, vide)
    PZ.ChargerDisque(modele)
    local cle = Cle(modele, id, v)
    local r = PZ.cache[cle]
    if r then return r end
    -- réponse du serveur attendue (2 s au plus) : pas de calcul tant qu'elle peut arriver
    local att = PZ.attente[modele]
    if att then
        if CurTime() - att < 2 then return end
        PZ.attente[modele] = nil
        PZ.absent[modele] = true
    end
    if Demander(PZ.file, PZ.enFile, cle, { modele = modele, id = id, v = v, vide = vide, cle = cle }) then
        hook.Add("Think", "LDT_Closetter_Pieces", PZ.Avancer)
    end
end

function PZ.Avancer()
    if PZ.cours then return PZ.Continuer() end
    Purger(PZ.file, PZ.enFile)
    local i = PlusRecente(PZ.file)
    local d = i and PZ.file[i]
    if not d then
        hook.Remove("Think", "LDT_Closetter_Pieces")
        -- file vide : les pièces calculées partent sur le disque (une fois, pas à chaque pièce), et au serveur s'il
        -- n'avait rien pour ce modèle
        for m in pairs(PZ.sale) do
            PZ.SauverDisque(m)
            if PZ.absent[m] then PZ.Deposer(m) end
        end
        return
    end
    -- 19/12 : la pièce est calculée par tranches (coroutine), sur autant d'images qu'il faut
    table.remove(PZ.file, i)
    PZ.cours = { d = d, co = coroutine.create(function() return Calculer(d.modele, d.id, d.v, d.vide) end) }
    return PZ.Continuer()
end

function PZ.Continuer()
    local c = PZ.cours
    if not Reprendre(c) then return end
    PZ.cours = nil
    local d = c.d
    PZ.mesure.pieces = PZ.mesure.pieces + 1
    if not c.ok then print("[closetter] pièce " .. d.cle .. " : " .. tostring(c.a)) end
    PZ.cache[d.cle] = c.ok and c.a or { rien = true }
    PZ.enFile[d.cle] = nil
    if c.ok then PZ.sale[d.modele] = true end
end

-- Calcul immédiat (générateur d'icônes) : même résultat que PZ.Obtenir, sans file d'attente
function PZ.Immediat(modele, id, v, vide)
    PZ.ChargerDisque(modele)
    local cle = Cle(modele, id, v)
    if not PZ.cache[cle] then
        local ok, r = pcall(Calculer, modele, id, v, vide)
        PZ.cache[cle] = ok and r or { rien = true }
    end
    return PZ.cache[cle]
end

--------------------------------------------------------------------------------
-- Maillage d'une pièce (10/11, son retour : « des trucs sont très moches », vignettes avec une main, un fusil ou le
-- reste du brêlage autour de la pièce). Masquer les AUTRES matériaux ne suffit pas : sur beaucoup de tenues tout
-- l'équipement partage un seul matériau, et au-delà de 32 matériaux le masquage n'agit plus. Ici on reconstruit la
-- pièce triangle par triangle (ceux de la valeur `v` absents de la valeur vide) et on la dessine seule, en pose de
-- référence.
--
-- 10/12 (son retour : « on lag quand on passe de truc en truc, on dirait que ça charge les tenues sur le moment ») :
-- chaque maillage coûtait deux util.GetModelMeshes (70 à 300 ms, un par image tant qu'une boîte en demandait) et
-- tout était jeté à la fermeture de l'armoire, donc recalculé à chaque ouverture et à chaque point rouvert.
-- Maintenant :
--   - (abandonné le 19/12, voir ObtenirMaillage) un maillage calculé était écrit sur le disque ;
--   - ils restent en mémoire d'une ouverture à l'autre, dans la limite de MAX_SOMMETS_GARDES (les moins récemment
--     vus sont libérés à la fermeture) ;
--   - (19/12) la file calcule par tranches de 3 ms au plus par image (coroutines, AvancerMaillages).
--------------------------------------------------------------------------------
PZ.maillages = PZ.maillages or {}
PZ.fileM = PZ.fileM or {}
PZ.enFileM = PZ.enFileM or {}
PZ.dejaM = PZ.dejaM or {}
PZ.vuM = PZ.vuM or {}        -- clé -> RealTime() du dernier usage (libération des plus anciens)

local MAX_SOMMETS_GARDES = 400000   -- sommets gardés en mémoire entre deux ouvertures de l'armoire
local BUDGET_RELECTURE = 0.004      -- secondes de relecture du disque par image



-- sommet de util.GetModelMeshes (repère tourné de 90° en lacet) → sommet de maillage dans le repère du modèle
local function SommetMaillage(vt)
    local s = { pos = Vector(-vt[2], vt[1], vt[3]), normal = Vector(-vt[5], vt[4], vt[6]), u = vt[7], v = vt[8] }
    if vt[10] then s.userdata = { -vt[11], vt[10], vt[12], vt[13] or 1 } end
    return s
end


-- 19/12 : la transparence voulue d'un matériau, lue dans son .vmt (1 sans $alpha) ; celle du matériau en mémoire
-- peut être celle du dernier modèle dessiné avec lui (voir A.RenduMaillage)
local alphaVmt = {}
local function AlphaVmt(nom)
    local a = alphaVmt[nom]
    if a then return a end
    a = 1
    local txt = file.Read("materials/" .. nom .. ".vmt", "GAME")
    MDL.Pause()
    local kv = txt and util.KeyValuesToTable(txt, false, false)
    if istable(kv) then a = math.Clamp(tonumber(kv["$alpha"]) or 1, 0, 1) end
    alphaVmt[nom] = a
    return a
end

-- Le résultat (table de maillage, ou false) à partir des sommets par matériau, dans l'ordre où ils ont été vus
-- (liste de { mat, sommets }), du nombre de sommets et des points d'échantillon `pts`
local function Finaliser(listes, nb, pts)
    if nb == 0 then return false end
    local mn, mx
    for _, e in ipairs(listes) do
        for _, s in ipairs(e[2]) do Tic()
            local p = s.pos
            if mn then
                if p.x < mn.x then mn.x = p.x end if p.y < mn.y then mn.y = p.y end if p.z < mn.z then mn.z = p.z end
                if p.x > mx.x then mx.x = p.x end if p.y > mx.y then mx.y = p.y end if p.z > mx.z then mx.z = p.z end
            else
                mn, mx = Vector(p.x, p.y, p.z), Vector(p.x, p.y, p.z)
            end
        end
    end
    -- la différence n'a rien isolé (c'est le soldat entier, bras en croix) : pas de maillage, l'ancien rendu reste
    if (mx - mn):Length() / 2 > 36 then return false end
    local r = { meshes = {}, mn = mn, mx = mx, centre = (mn + mx) / 2, rayon = (mx - mn):Length() / 2, pts = pts, sommets = nb }
    for _, e in ipairs(listes) do
        local mat, l = e[1], e[2]
        -- 65 535 sommets au plus par maillage ; 19/12 : morceaux de 4 000 (12 000 = 7 ms mesurées en jeu), une pause
        -- entre deux
        for debut = 1, #l, 4000 do
            local morceau = l
            if #l > 4000 then
                morceau = {}
                for i = debut, math.min(debut + 3999, #l) do Tic() morceau[#morceau + 1] = l[i] end
            end
            local im = Mesh()
            im:BuildFromTriangles(morceau)
            r.meshes[#r.meshes + 1] = { mesh = im, mat = Material(mat), nom = mat, alpha = AlphaVmt(mat) }
            MDL.Pause()
        end
    end
    return r
end


-- Calcule les sommets de la pièce : rend listes, nb, pts (nb = 0 : rien d'isolé) ou false (pas de modèle)
local function CalculerSommetsMaillage(modele, id, v, vide)
    local ref = PZ.Reference(modele)
    if not IsValid(ref) then return false end
    local base = BaseVide(ref, id)
    local function Masque1(valeur)
        base[id] = valeur
        return Masque(ref, base)
    end
    local garder   -- fonction(maillage) → nil (tout le maillage est du corps) ou fonction(sommet) → vrai si à la pièce
    if istable(vide) then
        local communs = Communs(modele, vide, Masque1, id)
        garder = function(m) if communs[Signature(m)] then return nil end return function() return true end end
    else
        local deja = SommetsVides(modele, Masque1(vide))
        garder = function(m)
            local d = deja[m.material]
            if not d then return function() return true end end
            return function(vt) return not d[CleXYZ(vt[1], vt[2], vt[3])] end
        end
    end
    local parMat, listes, nb = {}, {}, 0
    local pts = {}
    local faits = {}   -- 19/12 : un sommet partagé par plusieurs triangles n'est construit qu'une fois
    for _, m in ipairs(PZ.Meshes(modele, Masque1(v), id, true)) do
        local test = garder(m)
        local tri = m.triangles
        if test and tri then
            local l = parMat[m.material]
            for i = 1, #tri - 2, 3 do Tic(6)
                local a, b, c = tri[i], tri[i + 1], tri[i + 2]
                -- un triangle est à la pièce dès qu'un de ses sommets n'existe pas dans la valeur vide
                if test(a) or test(b) or test(c) then
                    if not l then
                        l = {}
                        parMat[m.material] = l
                        listes[#listes + 1] = { m.material, l }
                    end
                    for j = 0, 2 do
                        local vt = tri[i + j]
                        local s = faits[vt]
                        if not s then s = SommetMaillage(vt) faits[vt] = s end
                        l[#l + 1] = s
                        nb = nb + 1
                        if nb % 7 == 1 then pts[#pts + 1] = s.pos end
                    end
                end
            end
        end
    end
    return listes, nb, pts
end

-- Le maillage d'une pièce : depuis le disque s'il y est, sinon calculé puis écrit. Rend le résultat et vrai s'il a
-- fallu le calculer (opération lourde : une seule par image).
-- 19/12 : plus de cache sur le disque (data/lbdh_armoire/maillages/*.dat, du 10/12). Mesuré en jeu sur une tenue de
-- 42 pièces : l'écrire coûtait 640 ms et le relire autant, le recalculer par lecture directe ~160 ms ; et sa relecture
-- par la préparation de fond (PZ.MaillagePret) se faisait d'un bloc, hors des tranches. La vignette finie, elle,
-- reste gardée en PNG (cl_style.lua).
local function ObtenirMaillage(modele, id, v, vide)
    local listes, nb, pts = CalculerSommetsMaillage(modele, id, v, vide)
    if listes == false then return false, true end
    return Finaliser(listes, nb, pts), true
end

-- 19/12 : relecture du disque et calcul, tous deux par tranches (coroutine) ; plusieurs maillages par image tant
-- qu'il reste du budget
local function AvancerMaillages()
    for _ = 1, 32 do
        local c = PZ.coursM
        if not c then
            Purger(PZ.fileM, PZ.enFileM)
            if not PZ.fileM[1] then hook.Remove("Think", "LDT_Closetter_Maillages") return end
            local d = table.remove(PZ.fileM, PlusRecente(PZ.fileM))
            c = { d = d, co = coroutine.create(function() return ObtenirMaillage(d.modele, d.id, d.v, d.vide) end) }
            PZ.coursM = c
        end
        if not Reprendre(c) then return end
        PZ.coursM = nil
        local d = c.d
        if not c.ok then print("[closetter] maillage " .. d.cle .. " : " .. tostring(c.a)) end
        if c.ok and c.b then PZ.mesure.maillages = PZ.mesure.maillages + 1 end
        PZ.maillages[d.cle] = c.ok and c.a or false
        PZ.vuM[d.cle] = RealTime()
        PZ.enFileM[d.cle] = nil
    end
end

-- Le maillage de la pièce : table { meshes, centre, rayon, mn, mx, pts }, false si la pièce n'a pas de triangles à
-- elle (la vignette garde alors l'ancien rendu), nil tant qu'il se construit
function PZ.Maillage(modele, id, v, vide)
    local cle = Cle(modele, id, v)
    local r = PZ.maillages[cle]
    if r ~= nil then
        PZ.vuM[cle] = RealTime()
        return r
    end
    if Demander(PZ.fileM, PZ.enFileM, cle, { modele = modele, id = id, v = v, vide = vide, cle = cle }) then
        hook.Add("Think", "LDT_Closetter_Maillages", AvancerMaillages)
    end
end

-- 16/12 (préparation des vignettes en tâche de fond, cl_style.lua) : le maillage s'il est déjà en mémoire, sans
-- jamais le calculer ; nil sinon (19/12 : plus de relecture du disque, voir ObtenirMaillage)
function PZ.MaillagePret(modele, id, v, vide)
    local cle = Cle(modele, id, v)
    local r = PZ.maillages[cle]
    if r ~= nil then PZ.vuM[cle] = RealTime() end
    return r
end

-- La pièce si elle est en mémoire ou dans le cache du disque, sans la mettre en file de calcul
function PZ.ObtenirPret(modele, id, v)
    PZ.ChargerDisque(modele)
    return PZ.cache[Cle(modele, id, v)]
end

-- Nom de base d'une pièce pour les fichiers (le .mdl lu une fois par modèle)
function PZ.NomFichier(modele, id, v, vide)
    local m = string.lower(modele)
    local t = Taille(m)
    local videTxt = istable(vide) and table.concat(vide, ",") or tostring(vide)
    return util.CRC(m) .. "_" .. t .. "_" .. id .. "_" .. v .. "_" .. util.CRC(videTxt)
end

-- Construction immédiate (essais)
function PZ.MaillageImmediat(modele, id, v, vide)
    local cle = Cle(modele, id, v)
    if PZ.maillages[cle] == nil then
        local ok, res = pcall(ObtenirMaillage, modele, id, v, vide)
        if not ok then print("[closetter] maillage " .. cle .. " : " .. tostring(res)) end
        PZ.maillages[cle] = ok and res or false
        PZ.vuM[cle] = RealTime()
    end
    return PZ.maillages[cle]
end

-- Fermeture de l'armoire : la file et les sommets « vides » partent ; les maillages restent pour la prochaine
-- ouverture, sauf les moins récemment vus au-delà de MAX_SOMMETS_GARDES
function PZ.ViderMaillages()
    MDL.Vider()
    PZ.coursM = nil
    PZ.fileM, PZ.enFileM, PZ.dejaM, PZ.signatures = {}, {}, {}, {}
    derniersMeshes = {}
    hook.Remove("Think", "LDT_Closetter_Maillages")
    local cles, total = {}, 0
    for cle, r in pairs(PZ.maillages) do
        if istable(r) then
            cles[#cles + 1] = cle
            total = total + (r.sommets or 0)
        end
    end
    if total <= MAX_SOMMETS_GARDES then return end
    table.sort(cles, function(a, b) return (PZ.vuM[a] or 0) < (PZ.vuM[b] or 0) end)
    for _, cle in ipairs(cles) do
        if total <= MAX_SOMMETS_GARDES then break end
        local r = PZ.maillages[cle]
        for _, m in ipairs(r.meshes) do if m.mesh then m.mesh:Destroy() end end
        total = total - (r.sommets or 0)
        PZ.maillages[cle], PZ.vuM[cle] = nil, nil
    end
end

-- Caméra de la vignette d'un maillage : rend pos, ang, cible, fov. Pièce plate (insigne, ruban) : de face, comme
-- PZ.CadrageVignette. Sinon : de trois quarts, du côté où la pièce est portée (un sac à dos se regarde de dos), et
-- cadrée au plus juste sur ses sommets.
function PZ.CadrageMaillage(ma, piece, w, h, lacet)
    local fov = 20
    local th = math.tan(math.rad(fov / 2))
    local ratio = h / math.max(w, 1)
    local vg = piece and piece.vignette
    -- de face seulement si la pièce EST cet amas plat (un insigne) : une baïonnette et son porte-outil ne se cadrent
    -- pas sur leur plus petite boucle
    if vg and vg.normale and vg.ev and vg.eu and vg.centre and ma.rayon <= (vg.rayon or 0) * 1.6 then
        local n = vg.normale
        local dist = math.max(vg.ev / th, vg.eu / (th * ratio), 0.4) * 1.22 + 0.3
        local f = -n
        local haut = Vector(0, 0, 1) - f * f.z
        if haut:Length() < 0.2 then haut = Vector(1, 0, 0) - f * f.x end
        haut:Normalize()
        return vg.centre + n * dist, f:AngleEx(haut), vg.centre, fov
    end
    local c, limite = ma.centre, nil
    -- pièce en morceaux très écartés (les deux mains, bras ouverts en pose de référence) : on cadre le morceau
    -- principal, sinon elle tient en deux points dans la case
    if vg and vg.centre and vg.rayon and vg.rayon < 0.3 * ma.rayon then c, limite = vg.centre, vg.rayon * 1.5 end
    -- côté de la pièce : depuis l'axe vertical du soldat ; au centre (ceinturon) : de face
    local cote = Vector(c.x, c.y, 0)
    local yaw = 0
    if cote:Length() > 3 then yaw = cote:Angle().y end
    local dir = Angle(-10, yaw + (lacet or 28), 0):Forward()   -- du centre vers la caméra, légèrement au-dessus
    local f = -dir
    local droite = f:Cross(Vector(0, 0, 1))
    droite:Normalize()
    local haut = droite:Cross(f)
    local eu, ev, ep = 0.5, 0.5, 0
    for _, p in ipairs(ma.pts) do
        local d = p - c
        if not limite or d:Length() <= limite then
            eu = math.max(eu, math.abs(d:Dot(haut)))
            ev = math.max(ev, math.abs(d:Dot(droite)))
            ep = math.max(ep, d:Dot(dir))
        end
    end
    local dist = math.max(ev / th, eu / (th * ratio)) * 1.16 + ep
    local pos = c + dir * dist
    return pos, f:Angle(), c, fov
end

-- Position de la pièce sur `ent`, dans sa pose du moment. La pièce peut venir d'un autre modèle
-- au même squelette (ajouts de tenue collés par bonemerge) : l'os est alors retrouvé par son nom.
-- Centre et normale (monde) de la vignette d'une pièce : l'amas principal, de face
function PZ.Vignette(ent, piece)
    local v = piece.vignette
    if not v then return PZ.Position(ent, piece), nil, piece.rayon end
    local centre, normale = v.centre, v.normale
    if (v.os or piece.os) and v.decalage then
        local b, nomB = v.os or piece.os, v.osNom or piece.osNom
        if nomB and ent:GetBoneName(b) ~= nomB then b = ent:LookupBone(nomB) end
        local m = b and ent:GetBoneMatrix(b)
        if m then
            centre = LocalToWorld(v.decalage, Angle(0, 0, 0), m:GetTranslation(), m:GetAngles())
            if v.normaleLocale then normale = LocalToWorld(v.normaleLocale, Angle(0, 0, 0), Vector(0, 0, 0), m:GetAngles()) end
        end
    end
    return centre, normale, v.rayon
end

-- Caméra de la vignette d'une pièce : de face pour une pièce plate (ruban, insigne), image redressée
-- (le haut du soldat en haut), sinon de trois quarts. Rend pos, ang, cible, fov.
function PZ.CadrageVignette(ent, piece, w, h, lacet)
    local cible, normale, rayon = PZ.Vignette(ent, piece)
    cible = cible or Vector(0, 0, 40)
    rayon = math.max(rayon or piece.rayon or 4, 0.6)
    local fov = 20
    local th = math.tan(math.rad(fov / 2))
    local dist = math.max(rayon * 0.95 / (th * math.min(1, h / math.max(w, 1))), 1.5)
    local vg = piece.vignette
    if normale and vg and vg.ev and vg.eu then
        -- la pièce remplit la case : sa demi-largeur dans la largeur, sa demi-hauteur dans la hauteur
        dist = math.max(vg.ev / th, vg.eu / (th * h / math.max(w, 1)), 0.4) * 1.22 + 0.3
    end
    if normale then
        local f = -normale
        local haut = ent:GetUp() - f * ent:GetUp():Dot(f)
        if haut:Length() < 0.2 then haut = ent:GetForward() - f * ent:GetForward():Dot(f) end
        haut:Normalize()
        local pos = cible + normale * dist
        return pos, f:AngleEx(haut), cible, fov
    end
    local pos = cible + Angle(8, lacet or 30, 0):Forward() * dist
    return pos, (cible - pos):Angle(), cible, fov
end

-- Ce que changent les skins du modèle : "visage" (le visage seul), "tete" (visage et coiffure) ou false
-- (« Visage 1, 2… » plutôt que « Variante ») : lu dans la table des skins du .mdl (studiohdr_t : numtextures @204, textureindex @208,
-- numskinref @220, numskinfamilies @224, skinindex @228 ; mstudiotexture_t = 64 octets).
PZ.visages = PZ.visages or {}
function PZ.SkinsVisage(modele)
    modele = string.lower(modele or "")
    if PZ.visages[modele] ~= nil then return PZ.visages[modele] end
    local res = false
    local f = file.Open(modele, "rb", "GAME")
    if f then
        local ok = pcall(function()
            f:Seek(204)
            local ntex, itex = f:ReadLong(), f:ReadLong()
            f:Seek(220)
            local nref, nfam, iskin = f:ReadLong(), f:ReadLong(), f:ReadLong()
            if nfam <= 1 or nref <= 0 or ntex <= 0 or ntex > 512 or nfam > 128 then return end
            local noms = {}
            for i = 0, ntex - 1 do
                local b = itex + i * 64
                f:Seek(b)
                local inom = f:ReadLong()
                f:Seek(b + inom)
                local brut = f:Read(128) or ""
                noms[i] = string.lower(string.match(brut, "^[^%z]*") or "")
            end
            local fam = {}
            for s0 = 0, nfam - 1 do
                fam[s0] = {}
                f:Seek(iskin + s0 * nref * 2)
                for r0 = 0, nref - 1 do fam[s0][r0] = f:ReadShort() end
            end
            -- « visage » : seul le visage change ; « tete » : le visage et la coiffure (calot de MP…) ;
            -- false : autre chose change (la tenue elle-même)
            local visage, coiffe, autre = false, false, false
            for r0 = 0, nref - 1 do
                local change = false
                for s0 = 1, nfam - 1 do if fam[s0][r0] ~= fam[0][r0] then change = true end end
                if change then
                    local n = noms[fam[0][r0]] or ""
                    if string.find(n, "face") or string.find(n, "head") or string.find(n, "visage") or string.find(n, "eye") then visage = true
                    elseif string.find(n, "hat") or string.find(n, "cap") or string.find(n, "helmet") or string.find(n, "casque") or string.find(n, "calot") then coiffe = true
                    else autre = true end
                end
            end
            -- 08/11 (son retour : « sur les autres tenues on ne voit pas juste la tête ») : dès que le visage change,
            -- les vignettes cadrent la tête ; « tete » (tête et épaules, tenue visible) quand la coiffure ou la tenue
            -- changent aussi (manteau US : 4 visages x 3 couleurs de drap), « visage » (visage seul) sinon
            if visage then res = (autre or coiffe) and "tete" or "visage" end
        end)
        f:Close()
        if not ok then res = false end
    end
    PZ.visages[modele] = res
    return res
end

-- Skins dont un matériau tombe au-delà du 32e de la liste du modèle (indice >= 32) : render.MaterialOverrideByIndex
-- ne les atteint plus, la vignette d'une pièce seule les montrait (30/10 : visage des autres teints du manteau US,
-- « de la peau » autour de l'insigne de branche). { [skin] = true }
PZ.skinsHauts = PZ.skinsHauts or {}
function PZ.SkinsHauts(modele)
    modele = string.lower(modele or "")
    if PZ.skinsHauts[modele] then return PZ.skinsHauts[modele] end
    local res = {}
    local f = file.Open(modele, "rb", "GAME")
    if f then
        pcall(function()
            f:Seek(220)
            local nref, nfam, iskin = f:ReadLong(), f:ReadLong(), f:ReadLong()
            if nref <= 0 or nfam <= 0 or nfam > 128 or nref > 512 then return end
            for s0 = 0, nfam - 1 do
                f:Seek(iskin + s0 * nref * 2)
                for _ = 0, nref - 1 do
                    if f:ReadShort() >= 32 then res[s0] = true break end
                end
            end
        end)
        f:Close()
    end
    PZ.skinsHauts[modele] = res
    return res
end

function PZ.Position(ent, piece)
    if piece.os and piece.decalage then
        local b = piece.os
        if piece.osNom and ent:GetBoneName(b) ~= piece.osNom then b = ent:LookupBone(piece.osNom) end
        local m = b and ent:GetBoneMatrix(b)
        if m then return LocalToWorld(piece.decalage, Angle(0, 0, 0), m:GetTranslation(), m:GetAngles()) end
    end
    return piece.centre
end

--------------------------------------------------------------------------------
-- Point de repli quand la pièce n'est pas portée (ou pas encore calculée) : un os
-- et un décalage (le soldat regarde vers +x). Clé = libellé du groupe (cl_noms.lua).
--------------------------------------------------------------------------------
local HEAD, NECK, SP2, SP1, PELV = "ValveBiped.Bip01_Head1", "ValveBiped.Bip01_Neck1", "ValveBiped.Bip01_Spine2", "ValveBiped.Bip01_Spine1", "ValveBiped.Bip01_Pelvis"
local RT, LT, LUA, RUA, LH, RH, LFA = "ValveBiped.Bip01_R_Thigh", "ValveBiped.Bip01_L_Thigh", "ValveBiped.Bip01_L_UpperArm", "ValveBiped.Bip01_R_UpperArm", "ValveBiped.Bip01_L_Hand", "ValveBiped.Bip01_R_Hand", "ValveBiped.Bip01_L_Forearm"
local REPLI = {
    ["Casque"] = { HEAD, Vector(0, 0, 5) }, ["Coiffure"] = { HEAD, Vector(-1, 3, 2) }, ["Sur le casque"] = { HEAD, Vector(0, 0, 7) },
    ["Couvre-casque"] = { HEAD, Vector(0, 0, 7) }, ["Peinture du casque"] = { HEAD, Vector(0, 0, 7) }, ["Insignes du casque"] = { HEAD, Vector(2, 0, 6) },
    ["Lunettes"] = { HEAD, Vector(3, 0, 1) }, ["Pilosité"] = { HEAD, Vector(3, 0, -2) }, ["Voile de visage"] = { HEAD, Vector(3, 0, -1) },
    ["Vareuse"] = { SP2, Vector(3, 0, 2) }, ["Manteau"] = { SP2, Vector(3, 0, 0) }, ["Manches"] = { LUA, Vector(0, 0, -3) },
    ["Pantalon"] = { RT, Vector(0, 0, -6) }, ["Mains"] = { RH, Vector(0, 0, 0) }, ["Montre"] = { LH, Vector(0, 0, 2) },
    ["Grade"] = { RUA, Vector(0, -1, -1) }, ["Grade sur le calot"] = { HEAD, Vector(0, 0, 5) }, ["Grade sur le casque"] = { HEAD, Vector(0, 0, 6) },
    ["Cartouchières"] = { SP1, Vector(5, 0, 0) }, ["Équipement en plus"] = { PELV, Vector(0, 0, 2) }, ["Sac"] = { SP2, Vector(-6, 0, 0) },
    ["Brêlage"] = { SP2, Vector(2, 0, 4) }, ["Ceinturon"] = { PELV, Vector(3, 0, 4) }, ["Cartouchière"] = { SP1, Vector(4, 0, 0) },
    ["Pelle"] = { PELV, Vector(-5, 0, 2) }, ["Pelle et baïonnette"] = { PELV, Vector(-5, 0, 2) }, ["Baïonnette"] = { LT, Vector(0, 0, 2) },
    ["Gourde"] = { RT, Vector(-3, 0, 4) }, ["Trousse de secours"] = { PELV, Vector(3, -4, 3) }, ["Musette"] = { LT, Vector(-2, 0, 4) },
    ["Masque à gaz"] = { SP1, Vector(4, -3, 0) }, ["Étui de pistolet"] = { RT, Vector(0, 0, 4) }, ["Porte-cartes"] = { LT, Vector(0, 0, 3) },
    ["Lampe torche"] = { SP2, Vector(5, -3, -2) }, ["Laryngophone"] = { NECK, Vector(2, 0, 0) }, ["Hausse-col ou laryngophone"] = { NECK, Vector(2, 0, -2) }, ["Équipement"] = { SP1, Vector(5, 0, 0) },
    ["Écusson"] = { LUA, Vector(0, 0, -1) }, ["Insigne de manche"] = { LUA, Vector(0, 0, -4) }, ["Liseré d'arme"] = { SP2, Vector(2, 0, 8) },
    ["Bande de bras"] = { LFA, Vector(0, 0, 2) }, ["Modèle"] = { HEAD, Vector(3, 0, 0) }, ["Variante"] = { SP2, Vector(3, 0, 0) },
    ["Décorations"] = { SP2, Vector(5, -4, 5) }, ["Visage"] = { HEAD, Vector(4, 0, -1) },
}
local function OsParOrdre(ordre)
    if ordre < 10 then return HEAD end
    if ordre < 20 then return SP2 end
    if ordre < 30 then return RUA end
    if ordre < 50 then return PELV end
    return LUA
end
function PZ.Repli(ent, libelle, ordre)
    local r = REPLI[libelle]
    local nom, dec = r and r[1] or OsParOrdre(ordre or 60), r and r[2] or Vector(0, 0, 0)
    local b = ent:LookupBone(nom)
    local m = b and ent:GetBoneMatrix(b)
    return (m and m:GetTranslation() or Vector(0, 0, 40)) + dec
end

-- Glyphe Font Awesome du point, par libellé puis par ordre
local G = {
    casque = utf8.char(0xf807), personne = utf8.char(0xf007), oeil = utf8.char(0xf06e), chemise = utf8.char(0xf553),
    marche = utf8.char(0xf554), main = utf8.char(0xf256), horloge = utf8.char(0xf017), medaille = utf8.char(0xf5a2),
    etoile = utf8.char(0xf005), sac = utf8.char(0xf290), caisse = utf8.char(0xf552), tasse = utf8.char(0xf0f4),
    outil = utf8.char(0xf0ad), bombe = utf8.char(0xf1e2), pinceau = utf8.char(0xf1fb), bouclier = utf8.char(0xf3ed),
}
PZ.Glyphes = G
local GLYPHE = {
    ["Casque"] = G.casque, ["Coiffure"] = G.personne, ["Sur le casque"] = G.casque, ["Couvre-casque"] = G.casque,
    ["Peinture du casque"] = G.pinceau, ["Insignes du casque"] = G.etoile, ["Lunettes"] = G.oeil, ["Pilosité"] = G.personne,
    ["Voile de visage"] = G.personne, ["Vareuse"] = G.chemise, ["Manteau"] = G.chemise, ["Manches"] = G.chemise,
    ["Pantalon"] = G.marche, ["Mains"] = G.main, ["Montre"] = G.horloge, ["Grade"] = G.medaille, ["Grade sur le calot"] = G.medaille,
    ["Grade sur le casque"] = G.medaille, ["Cartouchières"] = G.bombe, ["Cartouchière"] = G.bombe, ["Sac"] = G.sac, ["Musette"] = G.sac,
    ["Ceinturon"] = G.caisse, ["Brêlage"] = G.caisse, ["Gourde"] = G.tasse, ["Pelle"] = G.outil, ["Pelle et baïonnette"] = G.outil,
    ["Baïonnette"] = G.outil, ["Trousse de secours"] = G.caisse, ["Masque à gaz"] = G.bouclier, ["Écusson"] = G.etoile,
    ["Insigne de manche"] = G.etoile, ["Liseré d'arme"] = G.etoile, ["Bande de bras"] = G.etoile, ["Modèle"] = G.personne,
    ["Variante"] = G.chemise, ["Décorations"] = G.medaille, ["Visage"] = G.personne,
}
function PZ.Glyphe(libelle, ordre)
    local g = GLYPHE[libelle]
    if g then return g end
    ordre = ordre or 60
    if ordre < 10 then return G.casque end
    if ordre < 20 then return G.chemise end
    if ordre < 30 then return G.medaille end
    if ordre < 50 then return G.caisse end
    return G.etoile
end

--------------------------------------------------------------------------------
-- Projection à la main d'un point 3D dans une fenêtre cam.Start3D(pos, ang, fov, x, y, w, h) :
-- Vector:ToScreen n'y est pas fiable. Le fov donné est l'horizontal de la fenêtre.
--------------------------------------------------------------------------------
function PZ.Camera(pos, ang, fov, x, y, w, h)
    local th = math.tan(math.rad(fov / 2))
    return { pos = pos, f = ang:Forward(), r = ang:Right(), u = ang:Up(), th = th, tv = th * h / w, x = x, y = y, w = w, h = h }
end
function PZ.Projeter(cam, p)
    local d = p - cam.pos
    local zc = d:Dot(cam.f)
    if zc <= 1 then return nil end
    return cam.x + cam.w / 2 * (1 + (d:Dot(cam.r) / zc) / cam.th), cam.y + cam.h / 2 * (1 - (d:Dot(cam.u) / zc) / cam.tv)
end


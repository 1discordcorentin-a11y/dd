-- oink.industries
-- lua source: addons/ark_fpsboost/lua/autorun/client/cl_ultra_vue.lua
-- Mode ULTRA de /fps : vue rapprochee (16/12/2026, Slayn : « avoir un fog beaucoup plus rétréci pour les gens […]
-- qui sont en ultra »). Au-dela de la distance, rien n'est dessine : map, objets, joueurs.
-- Mesure sur la vraie map, 1 joueur : coupee a 3000, l'image va 12 % plus vite a Konoha et 47 % a Kiri ; a 5000,
-- 5 % et 31 %.
--
-- Un danger ne disparait jamais : en combat la vue passe a 5000, et elle s'ouvre jusqu'a toute grosse technique
-- (Susanoo, biju, Kirin, meteore…) a moins de 10000 unites : les tirs les plus longs vont a 9000.
--
-- Ce fichier pose seulement ARK_VUE_LOIN (nil = vue normale). Deux lecteurs, tous deux sans effet a nil :
--  - la camera (cl_ark_screenfx_camera.lua) en fait le plan lointain de la vue ;
--  - la brume (ark_cycle_map.lua) devient pleine juste avant, pour que la coupure ne se voie pas, et prend la couleur
--    du ciel (ARK_VUE_TEINTE) : d'un autre ton, les objets lointains s'y decoupaient en silhouettes blanches.
-- Les cameras speciales (cinematiques, techniques, menus) gardent toute leur portee.
-- Coupure a chaud pour tous, dans la console du serveur : ark_ultra_vue_ok 0.

if SERVER then return end

local cv = CreateClientConVar("ark_ultra_vue", "0", true, false,
    "Distance de vue en mode ULTRA, en unites (0 = normale)", 0, 30000)

local COMBAT, GROS, PORTEE = 5000, 200, 10000

ARK_VUE_LOIN = nil

-- Seuls les objets des techniques ouvrent la vue, reconnus a leur nom. Un drapeau a capturer, gros et permanent, la
-- laissait ouverte en continu (vu en jeu le 16/12). Technique nouvelle dont le nom ne suit aucun de ces modeles : l'ajouter.
local TECHNIQUE = { jutsu = true, subjutsu = true, sub = true, prison = true, shika = true }
local HORS_TECHNIQUE = { ent_ramen = true }
local FAMILLES = { susano = true, doton = true, katon = true, raiton = true, suiton = true, suitonb = true, futon = true,
    nt = true, fuinjutsu = true, jiton = true, karatachi = true, kaguya = true, nara = true, salamandre = true, ermite = true,
    kuchi = true, saiken = true, invocation = true, summon = true, itononome = true, vignes = true, kakuzu = true,
    poigne = true, hana = true, rita = true, epee = true, bukijutsu = true, boss = true, suiko = true, aburame = true,
    kurotsuki = true, palourde = true, scorpion = true, sceau = true, taiyogan = true, multiclonage = true, trame = true,
    dome = true }
-- Dangereuses quelle que soit leur taille annoncee.
local CONNUES = { "susano", "kirin", "biju", "kurama", "meteor", "astre", "comete", "dragon" }
-- Techniques faites d'un prop ordinaire, sans proprietaire : reconnues a leur modele.
local MODELES = {
    ["models/slayn/arkaia/arkaia_katon_meteor/arkaia_katon_meteor.mdl"] = true,
    ["models/slayn/arkaia/arkaia_kirin/arkaia_kirin.mdl"] = true,
    ["models/slayn/arkaia/arkaia_sanbi_attaque/arkaia_sanbi_attaque.mdl"] = true,
}
local suivies = {}

local function Technique(c)
    local un, deux, trois = string.match(c, "^(%a+)_?(%a*)_?(%a*)")
    if not un or HORS_TECHNIQUE[c] then return false end
    if un == "ent" and deux ~= "ark" or TECHNIQUE[un] then return true end
    return un == "ark" and FAMILLES[deux] or un == "ent" and FAMILLES[trois] or false
end

hook.Add("OnEntityCreated", "ARK_UltraVue", function(e)
    if not IsValid(e) or e:IsPlayer() or e:IsWeapon() then return end
    local c = string.lower(e:GetClass())
    if string.sub(c, 1, 5) == "prop_" then
        timer.Simple(0.1, function()   -- son modele et son proprietaire arrivent juste apres lui
            if not IsValid(e) then return end
            local connu, o = MODELES[string.lower(e:GetModel() or "")], e:GetOwner()
            if connu or IsValid(o) and o:IsPlayer() then suivies[e] = connu or false end
        end)
        return
    end
    if not Technique(c) then return end
    local connue = false
    for _, m in ipairs(CONNUES) do connue = connue or string.find(c, m, 1, true) ~= nil end
    suivies[e] = connue
end)
hook.Add("EntityRemoved", "ARK_UltraVue", function(e) suivies[e] = nil end)

local function Rayon(e)
    local a, b = e:GetRenderBounds()
    return a and b and a:Distance(b) / 2 or 0
end

-- Une chose placee aux deux tiers de la vue reste lisible dans la brume.
local function Ouvrir(loin, oeil, e, connue)
    if e:IsDormant() then return loin end
    local r = Rayon(e)
    if not connue and r < GROS then return loin end
    local dist = e:GetPos():Distance(oeil)
    return dist < PORTEE and math.max(loin, dist * 1.5 + math.min(r, 3000)) or loin
end

local function Cible()
    local d = cv:GetInt()
    local ok = GetConVar("ark_ultra_vue_ok")
    -- hors des zones du cycle, aucune brume ne cacherait la coupure
    if d < 1500 or ok and ok:GetString() == "0" or not ARK_CYCLE_ETAT or not ARK_CYCLE_ETAT() then return end
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    if lp:GetNWBool("Ark_InCombat", false) then d = math.max(d, COMBAT) end
    local oeil = lp:GetPos()
    for e, connue in pairs(suivies) do
        if IsValid(e) then d = Ouvrir(d, oeil, e, connue) else suivies[e] = nil end
    end
    for _, p in ipairs(player.GetAll()) do
        if p ~= lp then d = Ouvrir(d, oeil, p, false) end   -- transforme en biju, geant…
    end
    return d
end

-- Couleur du ciel de Konoha et du pays neutre, selon la nuit (zn) et l'heure doree (zd) : ciel bleu releve sur des
-- captures du 16/12, recouvert du voile qu'ark_cycle_map.lua pose dessus (couleur_voile, alpha_voile(246, 40)).
function ARK_VUE_TEINTE(zn, zd, base)   -- base : {r, g, b} du jour de la zone (Konoha par défaut)
    local r, g, b = 255, 172, 96
    if zn > 0.3 then r, g, b = 60 - 46 * zn, 50 - 30 * zn, 50 - 10 * zn end
    local a = math.max(zn * 246, zd * 40) / 255
    local jr, jg, jb = 163, 206, 234
    if base then jr, jg, jb = base[1], base[2], base[3] end
    return jr + (r - jr) * a, jg + (g - jg) * a, jb + (b - jb) * a
end

-- S'ouvre en une demi-seconde, se referme doucement.
local cible
timer.Create("ARK_UltraVue", 0.25, 0, function()
    cible = Cible()
    if not cible or not ARK_VUE_LOIN then ARK_VUE_LOIN = cible end
end)
hook.Add("Think", "ARK_UltraVue", function()
    local loin = ARK_VUE_LOIN
    if not loin or loin == cible then return end
    ARK_VUE_LOIN = math.Approach(loin, cible, (cible > loin and 14000 or 1500) * RealFrameTime())
end)


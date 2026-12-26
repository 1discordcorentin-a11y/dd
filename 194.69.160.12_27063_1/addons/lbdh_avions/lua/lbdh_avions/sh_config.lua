-- oink.industries
-- lua source: addons/lbdh_avions/lua/lbdh_avions/sh_config.lua
--[[ LBDH Avions — détection des avions LFS + réglages in-game. PARTAGÉ.

     Les fichiers des avions ne sont pas touchés : les réglages sont appliqués
     sur la TABLE DE CLASSE (scripted_ents), dans les deux réalms, ce qui rend
     conforme tout avion qui apparaît ensuite sans dépendre d'un timer au spawn
     (et garde le HUD client d'accord avec le serveur). Les avions déjà en vol
     sont rafraîchis à part, côté serveur (sv_core.lua).

     Un avion absent d'une liste garde sa valeur d'origine ; retirer une entrée
     restaure cette valeur (snapshot dans LBDH_Avions.Stock). ]]

LBDH_Avions = LBDH_Avions or {}

LBDH_Avions.Defaults = {
    MaxAvionsServeur  = 8,
    MaxAvionsParJoueur = 1,
    LimitesStaff       = true,
    CampLimiteActive   = true,
    CampLimiteMax      = 2,
    CampLimiteFenetre  = 10,
    HudCamps           = true,
    DegatsSubisPct    = 100,
    DegatsInfligesPct = 100,
    CollisionAvions     = true,
    CollisionVitesseMin = 300,
    SortieEnVolBloquee      = true,
    MortEquipageDestruction = true,
    HostiliteContreRequis = true,
}

-- DCA fixes qui comptent comme « moyen d'abattre un avion » : classe -> camp.
-- Les deux pièces constructibles (lbdh_dca) et leurs variantes Workshop, qui ne
-- sortent que d'un spawn staff mais tirent tout aussi bien.
LBDH_Avions.DCAFixes = {
    lvs_trailer_bofors_l60             = "US",
    lvs_trailer_bofors_l60_baseless    = "US",
    gred_emp_panpito_m45_quad50        = "US",
    gred_emp_panpito_m1a1_90           = "US",
    lvs_trailer_flak_18_88mm           = "ALL",
    lvs_trailer_flak_18_88mm_basic     = "ALL",
    gred_emp_panpito_flakvierling38_20 = "ALL",
    gred_emp_panpito_flak37_37         = "ALL",
}

-- Clé de config -> champ de classe lu par la base LFS.
--   MaxHealth       : lu par lvs_base (SetHP au spawn)
--   Max*Ammo        : lus par ENT:GetMaxAmmoPrimary / GetMaxAmmoSecondary
--   AmmoCannon      : lu par ENT:GetMaxAmmoCannon (P-51H)
LBDH_Avions.StatFields = {
    Vie           = "MaxHealth",
    MunPrimaire   = "MaxPrimaryAmmo",
    MunSecondaire = "MaxSecondaryAmmo",
    MunCanon      = "AmmoCannon",
}

--[[ Réglages en POURCENTAGE de la valeur d'origine (100 = d'origine).
     La vitesse ne se règle pas en valeur absolue : « 2850 » ne parle à
     personne, et surtout les trois champs doivent bouger ensemble —
       MaxVelocity     : vitesse maximale visée
       MaxPerfVelocity : vitesse à laquelle l'avion vire le mieux
       MaxThrust       : puissance de l'hélice (accélération)
     ne monter que MaxVelocity donnerait un avion plus rapide mais qui vire
     comme s'il était en surrégime.
     La maniabilité suit le même principe : tangage, lacet et roulis
     (MaxTurn*, lus à chaque image par CalcFlight) bougent ensemble. ]]
LBDH_Avions.ScaleFields = {
    VitessePct     = { "MaxVelocity", "MaxPerfVelocity", "MaxThrust" },
    ManiabilitePct = { "MaxTurnPitch", "MaxTurnYaw", "MaxTurnRoll" },
}

-- Tous les champs que cet addon pilote (pour resynchroniser les avions en vol).
LBDH_Avions.ManagedFields = {
    "MaxHealth", "MaxPrimaryAmmo", "MaxSecondaryAmmo", "AmmoCannon",
    "MaxVelocity", "MaxPerfVelocity", "MaxThrust",
    "MaxTurnPitch", "MaxTurnYaw", "MaxTurnRoll",
}

-- Valeurs d'origine, capturées avant la première surcharge : class -> { champ = valeur }
LBDH_Avions.Stock = LBDH_Avions.Stock or {}

-- ---------------------------------------------------------------------------
-- Limite par camp : règles partagées.
--
-- Le serveur décide qui peut décoller, le HUD client affiche la même chose :
-- les deux passent par ces fonctions pour qu'un décompte ne puisse pas diverger
-- de l'autre. Le client reçoit les horodatages bruts des pertes et les fait
-- expirer lui-même, ce qui évite de réémettre l'état à chaque seconde.
-- ---------------------------------------------------------------------------

LBDH_Avions.Camps = { "US", "ALL" }
LBDH_Avions.CampLabels = { US = "Alliés", ALL = "Axe" }

function LBDH_Avions.CampLabel(side)
    return LBDH_Avions.CampLabels[side] or side
end

-- Pertes encore dans la fenêtre, de la plus ancienne à la plus récente.
function LBDH_Avions.PruneLosses(list, window)
    local kept, cutoff = {}, CurTime() - window
    for _, t in ipairs(list or {}) do
        if t >= cutoff then kept[#kept + 1] = t end
    end
    return kept
end

--[[ Secondes avant qu'un camp puisse redécoller, ou nil s'il le peut déjà.

     Il faut redescendre SOUS le plafond, pas seulement laisser expirer la perte
     la plus ancienne : un camp qui avait plusieurs avions en l'air peut en
     perdre plus que son quota d'un coup. La dernière perte à devoir sortir de
     la fenêtre est donc la (n - max + 1)-ème. ]]
function LBDH_Avions.CampWait(losses, max, window)
    local n = #losses
    if max <= 0 or n < max then return nil end
    return math.max(0, (losses[n - max + 1] + window) - CurTime())
end

-- Durée lisible, en s / min.
function LBDH_Avions.HumanTime(sec)
    sec = math.max(0, math.ceil(sec))
    if sec < 60 then return sec .. " s" end
    local m, s = math.floor(sec / 60), sec % 60
    if s == 0 then return m .. " min" end
    return ("%d min %02d s"):format(m, s)
end

-- Racines de la chaîne d'héritage LFS (base vendorée dans cet addon).
local ROOTS = {
    lunasflightschool_basescript         = true,
    lunasflightschool_basescript_gunship = true,
    lunasflightschool_basescript_heli    = true,
}

local function classTable(class)
    local stored = scripted_ents.GetStored(class)
    return stored and stored.t or nil
end

-- Un class name est-il un avion LFS ? (remonte scripted_ents .Base ; DEFINE_BASECLASS
-- pose ENT.Base automatiquement via baseclass.Get, d'où l'absence du champ en clair)
local cache = {}
function LBDH_Avions.IsPlaneClass(class)
    local hit = cache[class]
    if hit ~= nil then return hit end

    local seen, cur, res = {}, class, false
    while isstring(cur) and not seen[cur] do
        if ROOTS[cur] then res = true break end
        seen[cur] = true
        local stored = scripted_ents.GetStored(cur)
        cur = stored and stored.Base or nil
    end

    cache[class] = res
    return res
end

--[[ Valeurs finales à poser pour une classe : { champ = valeur }, ou nil si
     l'avion n'est pas réglé. Les pourcentages sont résolus sur la valeur
     d'ORIGINE (pas sur une valeur déjà surchargée) et les plafonds appliqués.
     Utilisé pour les tables de classe ET pour les instances (sv_core). ]]
function LBDH_Avions.WantedFields(cfg, class)
    cfg = cfg or LBDH_Avions.Config
    if not istable(cfg) then return nil end
    local out

    for key, field in pairs(LBDH_Avions.StatFields) do
        local map = cfg[key]
        local value = istable(map) and map[class] or nil
        if isnumber(value) then
            out = out or {}
            out[field] = LBDH_Avions.ClampStat(class, field, value)
        end
    end

    for key, fields in pairs(LBDH_Avions.ScaleFields) do
        local map = cfg[key]
        local pct = istable(map) and map[class] or nil
        if isnumber(pct) then
            for _, field in ipairs(fields) do
                local stock = LBDH_Avions.StockValue(class, field)
                if isnumber(stock) then
                    out = out or {}
                    out[field] = math.max(1, math.Round(stock * pct / 100))
                end
            end
        end
    end

    return out
end

--[[ Applique les surcharges sur les tables de classe et restaure celles qui ne
     sont plus configurées. Idempotent : appelable à chaque apply/sync. ]]
function LBDH_Avions.ApplyClassOverrides(cfg)
    cfg = cfg or LBDH_Avions.Config
    if not istable(cfg) then return end

    -- 1) Ce qui doit être surchargé : class -> { champ = valeur }
    local classes = {}
    local function collect(map)
        if istable(map) then
            for class in pairs(map) do
                if isstring(class) then classes[class] = true end
            end
        end
    end
    for key in pairs(LBDH_Avions.StatFields) do collect(cfg[key]) end
    for key in pairs(LBDH_Avions.ScaleFields) do collect(cfg[key]) end

    local wanted = {}
    for class in pairs(classes) do
        wanted[class] = LBDH_Avions.WantedFields(cfg, class)
    end

    -- 2) Restaure ce qui n'est plus configuré (entrée retirée dans le menu).
    for class, stock in pairs(LBDH_Avions.Stock) do
        local t = classTable(class)
        for field, original in pairs(stock) do
            if not (wanted[class] and wanted[class][field]) then
                if t then t[field] = original end
                stock[field] = nil
            end
        end
        if not next(stock) then LBDH_Avions.Stock[class] = nil end
    end

    -- 3) Applique. On ne surcharge qu'un champ que la classe possède déjà :
    --    inutile (et trompeur) de donner un AmmoCannon à un avion sans canon.
    for class, fields in pairs(wanted) do
        local t = classTable(class)
        if t and fields then
            for field, value in pairs(fields) do
                if isnumber(t[field]) then
                    local stock = LBDH_Avions.Stock[class]
                    if not stock then stock = {} LBDH_Avions.Stock[class] = stock end
                    if stock[field] == nil then stock[field] = t[field] end
                    -- plafonds et pourcentages déjà résolus par WantedFields
                    t[field] = value
                end
            end
        end
    end
end

-- Valeur d'origine d'un champ (avant surcharge), pour l'affichage et le prorata.
function LBDH_Avions.StockValue(class, field)
    local stock = LBDH_Avions.Stock[class]
    if stock and stock[field] ~= nil then return stock[field] end
    local t = classTable(class)
    return t and t[field] or nil
end

--[[ Plafond physique de bombes.

     Chez les bombardiers Gredwitch (Ju 87, Ju 88) et le B-25, les
     bombes ne sont pas un simple compteur : ce sont de VRAIES entités créées au
     spawn sur les points d'accroche du modèle (ENT.BOMBS), et le largage fait
     `self.Bombs[ammo + 1]`. Au-delà du nombre de bombes accrochées, l'index est
     vide : le compteur descend mais rien ne tombe. On ne peut donc que RÉDUIRE
     leur emport, jamais l'augmenter — d'où ce plafond.

     Renvoie nil si l'avion n'est pas concerné (bombes/roquettes créées à la
     volée : P-51H), auquel cas la valeur est libre. ]]
function LBDH_Avions.BombCeiling(class)
    local t = classTable(class)
    if not (t and istable(t.BOMBS)) then return nil end
    local stock = LBDH_Avions.StockValue(class, "MaxSecondaryAmmo")
    if isnumber(stock) and stock >= 0 then return stock end
    return nil
end

-- Applique les limites propres à un champ (aujourd'hui : plafond des bombes).
function LBDH_Avions.ClampStat(class, field, value)
    if field ~= "MaxSecondaryAmmo" then return value end
    local ceiling = LBDH_Avions.BombCeiling(class)
    if ceiling then return math.min(value, ceiling) end
    return value
end

-- Options du sélecteur pickmap : tous les avions LFS montés, valeurs d'origine
-- entre parenthèses pour s'y retrouver. Évalué à l'ouverture du menu.
local function planeOptions()
    local out = {}
    for class, stored in pairs(scripted_ents.GetList()) do
        local t = istable(stored) and stored.t or nil
        if t and t.Spawnable and not ROOTS[class] and LBDH_Avions.IsPlaneClass(class) then
            local hp   = LBDH_Avions.StockValue(class, "MaxHealth")
            local prim = LBDH_Avions.StockValue(class, "MaxPrimaryAmmo")
            local sec  = LBDH_Avions.StockValue(class, "MaxSecondaryAmmo")
            local vit  = LBDH_Avions.StockValue(class, "MaxVelocity")
            local bits = {}
            if isnumber(hp) then bits[#bits + 1] = hp .. " PV" end
            if isnumber(vit) and vit > 0 then bits[#bits + 1] = vit .. " vit." end
            if isnumber(prim) and prim > 0 then bits[#bits + 1] = prim .. " mun." end
            if isnumber(sec) and sec > 0 then
                -- plafond physique : le signaler, sinon augmenter ne fait rien
                local ceiling = LBDH_Avions.BombCeiling(class)
                bits[#bits + 1] = ceiling and (sec .. " bombes MAX (soutes)") or (sec .. " bombes/roq.")
            end
            local label = tostring(t.PrintName or class)
            if #bits > 0 then label = label .. "  (" .. table.concat(bits, ", ") .. ")" end
            out[#out + 1] = { value = class, label = label }
        end
    end
    table.sort(out, function(a, b) return a.label < b.label end)
    return out
end

local function hasLFS() return scripted_ents.GetStored("lunasflightschool_basescript") ~= nil end

local D = LBDH_Avions.Defaults

local function register()
    if not (LimuleLib and LimuleLib.ServerConfig and LimuleLib.ServerConfig.Register) then return false end

    LimuleLib.ServerConfig.Register({
        id = "avions",
        name = "Avions (LFS)",
        group = "reglages_lbdh",
        groupName = "Réglages LBDH",
        order = 3,
        fields = {
            { key = "MaxAvionsServeur", name = "Avions max sur le serveur", type = "int", header = "Limites (performance)",
              default = D.MaxAvionsServeur, min = 0, max = 50, requires = hasLFS,
              help = "Nombre total d'avions simultanés (0 = illimité). Chaque avion coûte cher en physique et en réseau : "
                  .. "rester bas avec 40-50 joueurs (6-10 recommandé)." },
            { key = "MaxAvionsParJoueur", name = "Avions max par joueur", type = "int",
              default = D.MaxAvionsParJoueur, min = 0, max = 10, requires = hasLFS,
              help = "Avions qu'un même joueur peut avoir en jeu (0 = illimité)." },
            { key = "LimitesStaff", name = "Appliquer les limites au staff", type = "bool",
              default = D.LimitesStaff, requires = hasLFS,
              help = "Compte les superadmins comme tout le monde : leurs appareils occupent les places et leurs "
                  .. "pertes grèvent le quota de leur camp. Décocher pour les events — le staff redevient alors "
                  .. "hors limites et ses avions ne comptent nulle part, ce qui donne l'impression que la limite "
                  .. "ne fonctionne pas quand un admin la teste sur lui-même." },

            { key = "CampLimiteActive", name = "Limiter les avions perdus par camp", type = "bool",
              header = "Pertes par camp (Alliés / Axe)", default = D.CampLimiteActive, requires = hasLFS,
              help = "Plafonne le nombre d'avions qu'un même camp (Alliés ou Axe) peut PERDRE sur une fenêtre de "
                  .. "temps glissante : au-delà, plus aucun décollage pour ce camp jusqu'à ce que le quota se "
                  .. "libère. Seuls les appareils détruits comptent — un avion ramené entier au cardealer ne "
                  .. "coûte rien et peut ressortir aussitôt. Le camp d'un joueur vient de sa profession (F4) ; "
                  .. "les métiers sans camp (civils, staff) et les superadmins ne sont pas comptés." },
            { key = "CampLimiteMax", name = "Avions perdus max par camp", type = "int",
              default = D.CampLimiteMax, min = 1, max = 20, requires = hasLFS,
              help = "Nombre d'avions qu'un camp peut perdre par fenêtre avant d'être cloué au sol (voir ci-dessous)." },
            { key = "CampLimiteFenetre", name = "Fenêtre par camp (minutes)", type = "int",
              default = D.CampLimiteFenetre, min = 1, max = 120, requires = hasLFS,
              help = "Durée de la fenêtre glissante. Ex. 2 avions / 10 minutes : un camp qui perd 2 appareils ne "
                  .. "redécolle que lorsque la plus ancienne des deux pertes a 10 minutes. Tant qu'il ne perd "
                  .. "rien, il n'est pas limité par ce réglage (les limites serveur et par joueur s'appliquent)." },
            { key = "HudCamps", name = "Afficher le HUD des escadrilles", type = "bool",
              default = D.HudCamps, requires = hasLFS,
              help = "Encart en haut à gauche, réservé aux métiers USAAF et Luftwaffe : appareils en vol, "
                  .. "places consommées par les pertes récentes et temps de réparation restant. Chaque pilote "
                  .. "ne voit que SON camp — l'état de l'escadrille adverse ne lui est pas envoyé. Invisible "
                  .. "pour tous les autres métiers." },

            { key = "HostiliteContreRequis", name = "Exiger un contre chez l'ennemi en hostilité", type = "bool", header = "Hostilité",
              default = D.HostiliteContreRequis, requires = hasLFS,
              help = "Pendant l'hostilité, un avion ne décolle que si le camp adverse a de quoi l'abattre : un avion en "
                  .. "vol, une DCA mobile sortie (M16 / Sd.Kfz. 6/2) ou une DCA fixe TERMINÉE (Bofors / Flak 18 ; "
                  .. "un chantier en cours ne compte pas). Peu importe qu'il y ait un servant dedans. Les avions "
                  .. "déjà en vol ne sont pas rappelés si ce contre disparaît." },
            { key = "DegatsSubisPct", name = "Dégâts subis par les avions (%)", type = "int", header = "Dégâts",
              default = D.DegatsSubisPct, min = 1, max = 1000, requires = hasLFS,
              help = "Résistance globale : 100 = normal, 50 = avions deux fois plus résistants, 200 = deux fois plus fragiles. "
                  .. "Le réglage par avion ci-dessous remplace cette valeur pour l'avion concerné." },
            { key = "DegatsInfligesPct", name = "Dégâts infligés par les avions (%)", type = "int",
              default = D.DegatsInfligesPct, min = 1, max = 1000, requires = hasLFS,
              help = "Multiplie les dégâts des mitrailleuses/canons des avions et des bombes larguées par un pilote à bord." },

            { key = "CollisionAvions", name = "Collision entre avions fatale", type = "bool", header = "Collisions",
              default = D.CollisionAvions, requires = hasLFS,
              help = "Deux avions qui se percutent en vol s'écrasent tous les deux au lieu de rebondir. "
                  .. "Sans cela, la physique LVS renvoie les appareils l'un contre l'autre et le contact reste sans conséquence." },
            { key = "CollisionVitesseMin", name = "Vitesse minimale du choc", type = "int",
              default = D.CollisionVitesseMin, min = 50, max = 3000, requires = hasLFS,
              help = "Vitesse d'impact (unités/s) à partir de laquelle le choc est fatal. En dessous, simple contact : "
                  .. "un avion qui roule au sol ou qui frôle un appareil garé n'est pas détruit." },

            { key = "SortieEnVolBloquee", name = "Interdire de quitter l'avion en vol", type = "bool", header = "Équipage",
              default = D.SortieEnVolBloquee, requires = hasLFS,
              help = "Personne ne sort d'un avion en vol : pilote, mitrailleurs et passagers du Ju 52 / C-47 "
                  .. "(plus de saut en parachute). La sortie redevient possible avion posé et presque arrêté, "
                  .. "ou dans l'eau. Le changement de métier est aussi refusé en vol (il renvoyait à la base sans mort)." },
            { key = "MortEquipageDestruction", name = "Équipage tué quand l'avion est abattu", type = "bool",
              default = D.MortEquipageDestruction, requires = hasLFS,
              help = "Tout le monde à bord meurt dès la destruction de l'appareil, et le kill revient à celui qui l'a abattu. "
                  .. "Décoché : LVS ne tue l'équipage qu'à l'explosion, 1,5 à 16 s plus tard, pendant la chute." },

            { key = "Vie", name = "Vie par avion (PV)", type = "pickmap", header = "Réglages par avion",
              default = {}, min = 1, max = 50000, addDefault = 800, numLabel = "PV", itemLabel = "avion",
              options = planeOptions, pickTitle = "CHOISIR UN AVION", requires = hasLFS,
              help = "Un avion absent de la liste garde sa vie d'origine (valeurs d'origine entre parenthèses dans le sélecteur). "
                  .. "Appliqué aussi aux avions déjà en vol (vie conservée au prorata). "
                  .. "Retirer une entrée = retour à la valeur d'origine." },
            { key = "DegatsSubis", name = "Dégâts subis par avion (%)", type = "pickmap",
              default = {}, min = 1, max = 1000, addDefault = 100, numLabel = "%", itemLabel = "avion",
              options = planeOptions, pickTitle = "CHOISIR UN AVION", requires = hasLFS,
              help = "Remplace le pourcentage global « Dégâts subis » pour l'avion choisi (50 = deux fois plus résistant)." },
            { key = "MunPrimaire", name = "Munitions mitrailleuses par avion", type = "pickmap",
              default = {}, min = 0, max = 100000, addDefault = 1000, numLabel = "mun.", itemLabel = "avion",
              options = planeOptions, pickTitle = "CHOISIR UN AVION", requires = hasLFS,
              help = "Arme principale (mitrailleuses/canons de nez). 0 = aucune munition. "
                  .. "Les avions déjà en vol sont réapprovisionnés au nouveau maximum." },
            { key = "MunSecondaire", name = "Bombes / roquettes par avion", type = "pickmap",
              default = {}, min = 0, max = 10000, addDefault = 5, numLabel = "bombes", itemLabel = "avion",
              options = planeOptions, pickTitle = "CHOISIR UN AVION", requires = hasLFS,
              help = "Arme secondaire : bombes, roquettes ou canon lourd selon l'avion. 0 = aucune. "
                  .. "ATTENTION : sur les bombardiers marqués « MAX (soutes) » dans le sélecteur "
                  .. "(Ju 87, Ju 88, B-25), les bombes sont accrochées au modèle : "
                  .. "on peut seulement en RETIRER, pas en ajouter — toute valeur au-dessus du "
                  .. "maximum est ramenée au maximum. Les P-51H, eux, sont libres. "
                  .. "Les avions déjà en vol sont réapprovisionnés au nouveau maximum." },
            { key = "VitessePct", name = "Vitesse par avion (%)", type = "pickmap",
              default = {}, min = 25, max = 300, addDefault = 100, numLabel = "%", itemLabel = "avion",
              options = planeOptions, pickTitle = "CHOISIR UN AVION", requires = hasLFS,
              help = "Vitesse en % de celle d'origine (100 = d'origine, 130 = 30 % plus rapide). "
                  .. "La vitesse de pointe, la vitesse de meilleur virage et la puissance de l'hélice "
                  .. "bougent ensemble : l'avion reste maniable au lieu de voler en surrégime. "
                  .. "La vitesse d'origine de chaque appareil est indiquée dans le sélecteur. "
                  .. "Appliqué aux avions déjà en vol." },
            { key = "ManiabilitePct", name = "Maniabilité par avion (%)", type = "pickmap",
              default = {}, min = 25, max = 200, addDefault = 100, numLabel = "%", itemLabel = "avion",
              options = planeOptions, pickTitle = "CHOISIR UN AVION", requires = hasLFS,
              help = "Vitesse de virage en % de celle d'origine (100 = d'origine, 80 = vire et roule "
                  .. "20 % moins vite). Tangage, lacet et roulis bougent ensemble. "
                  .. "Le P-51 (Bombs) a déjà été alourdi d'origine le 28/10 : 100 = ce nouveau réglage. "
                  .. "Appliqué aux avions déjà en vol." },
            { key = "MunCanon", name = "Obus canon par avion", type = "pickmap",
              default = {}, min = 0, max = 100000, addDefault = 100, numLabel = "obus", itemLabel = "avion",
              options = planeOptions, pickTitle = "CHOISIR UN AVION", requires = hasLFS,
              help = "Seuls les P-51H ont un canon, et il est DÉSACTIVÉ d'origine (aucun obus). "
                  .. "Leur donner des obus ici l'active : deux canons tirent alors avec les "
                  .. "mitrailleuses, ce qui casse l'équilibrage Mustang / BF-109 K-4. "
                  .. "Sans effet sur les autres avions." },
        },
        onApply = function(cfg)
            LBDH_Avions.Config = cfg
            LBDH_Avions.ApplyClassOverrides(cfg)
            if SERVER and LBDH_Avions.RefreshLivePlanes then LBDH_Avions.RefreshLivePlanes() end
            -- le plafond, la fenêtre et l'affichage du HUD viennent de changer :
            -- les clients doivent redessiner sur les nouvelles valeurs
            if SERVER and LBDH_Avions.SyncCamps then LBDH_Avions.SyncCamps() end
        end,
    })
    return true
end

if not register() then
    -- Ne jamais brancher `register` directement : il renvoie true, or hook.Call
    -- s'arrête au premier hook qui renvoie non-nil et priverait tous les suivants.
    hook.Add("Initialize", "lbdh_avions_config_register", function()
        register()
    end)
end

-- Les classes d'entités peuvent être enregistrées après nous : on rejoue les
-- surcharges une fois tout chargé (idempotent).
hook.Add("InitPostEntity", "lbdh_avions_apply_class_overrides", function()
    LBDH_Avions.ApplyClassOverrides()
end)


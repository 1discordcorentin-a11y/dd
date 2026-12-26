-- oink.industries
-- lua source: addons/lbdh_caisses/lua/lbdh_caisses/sh_gestion.lua
--[[
    LBDH - Caisses : reglages de l'onglet « Gestion » (22/09), appliques par-dessus sh_config.lua.
    Meme code sur le serveur (qui les enregistre dans data/lbdh_caisses_gestion.json) et sur le client (qui
    les recoit : sv_gestion.lua / cl_ecran_gestion.lua).

    Reglages (table g, tout est facultatif) :
      raretes = { { id, nom, couleur = { r, g, b }, valeur = points de reprise, repli = $ du lot de repli }, ... }
                liste COMPLETE et ordonnee (de la plus commune a la plus rare) ; absente = celles de la config
      objets  = { [id d'objet] = { rarete = id, retire = true, nom = "nom affiche" } }
      caisses = { [id de caisse] = { nom, prix, bientot, chances = { [rarete] = poids }, exclus = { [id d'objet] = true } } }
      ambiance = { jour, brume, nuit = minutes depuis minuit, force = "jour" | "brume" | "nuit" | nil } (decor, 02/10)
      (les noms d'objets et de caisses se reglent depuis le 28/09 ; les points des joueurs ne passent pas par
      ces reglages : sv_gestion.lua, LBDH_Caisses.DonnerPoints)

    La configuration d'origine est gardee a part (G.base, c.__base) : chaque application repart d'elle, un
    reglage retire rend la valeur de la config. Un rechargement de sh_config.lua (tables neuves, sans les
    marques __gestion / __base) fait reprendre la base.
]]

local C = LBDH_Caisses.Config
local G = LBDH_Caisses.Gestion or {}
LBDH_Caisses.Gestion = G

-- Gestionnaires : ceux de la config (C.Gestionnaires), plus ceux que le proprietaire ajoute depuis l'onglet
-- Acces (02/10, sa demande) : enregistres avec les reglages, envoyes a chaque joueur comme eux.
-- g.gestionnaires est une LISTE { { sid = "7656...", nom, t, par } } : le SteamID est une valeur texte. En cle
-- (premiere version), util.JSONToTable le changeait en nombre arrondi (7.6561198367187e+16) : le client ne
-- reconnaissait plus personne, le serveur non plus apres un redemarrage. L'ancienne forme est encore lue
-- (cle « 7656... » ou « s7656... », prefixe pose par sv_gestion avant decodage) ; une cle nombre est perdue.
function LBDH_Caisses.ListeGestionnaires(g)
    local out, vus = {}, {}
    local l = istable(g) and g.gestionnaires
    if not istable(l) then return out end
    for k, e in pairs(l) do
        if istable(e) then
            local sid = isstring(e.sid) and e.sid or (isstring(k) and (string.match(k, "^s(%d+)$") or k)) or nil
            sid = sid and LBDH_Caisses.NormaliserSid(sid)
            if sid and not vus[sid] then
                vus[sid] = true
                out[#out + 1] = { sid = sid, nom = isstring(e.nom) and e.nom or "", t = tonumber(e.t) or 0, par = e.par }
            end
        end
    end
    table.sort(out, function(a, b) return a.t < b.t end)
    return out
end

function LBDH_Caisses.EstGestionnaire(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    local sid = ply:SteamID64() or ""
    if (C.Gestionnaires or {})[sid] == true then return true end
    for _, e in ipairs(LBDH_Caisses.ListeGestionnaires(G.donnees)) do
        if e.sid == sid then return true end
    end
    return false
end

-- Capitales francaises : string.upper ne touche pas aux lettres accentuees UTF-8.
local ACCENTS = {
    ["à"] = "À", ["â"] = "Â", ["ä"] = "Ä", ["ç"] = "Ç", ["é"] = "É", ["è"] = "È", ["ê"] = "Ê", ["ë"] = "Ë",
    ["î"] = "Î", ["ï"] = "Ï", ["ô"] = "Ô", ["ö"] = "Ö", ["ù"] = "Ù", ["û"] = "Û", ["ü"] = "Ü", ["ÿ"] = "Ÿ", ["œ"] = "Œ",
}
function LBDH_Caisses.Majuscules(s)
    s = string.upper(tostring(s or ""))
    for a, b in pairs(ACCENTS) do s = string.gsub(s, a, b) end
    return s
end

local function Couleur(c) return Color(c.r, c.g, c.b, c.a or 255) end

-- Base = configuration d'origine, prise une fois (et reprise apres un rechargement de sh_config.lua).
local function Base()
    if not G.base or not C.Raretes.__gestion then
        local b = { raretes = {}, valeurs = table.Copy(C.Valeurs or {}), repli = table.Copy(C.Repli or {}), ambiance = table.Copy(C.Ambiance or {}) }
        for _, r in ipairs(C.Raretes) do
            b.raretes[#b.raretes + 1] = { id = r.id, nom = r.nom, couleur = Couleur(r.couleur) }
        end
        G.base = b
    end
    for _, c in ipairs(C.Caisses) do
        if not c.__base then c.__base = { prix = c.prix, chances = table.Copy(c.chances or {}), bientot = c.bientot } end
        c.__base.nom = c.__base.nom or c.nom   -- (28/09 : le nom se regle aussi)
    end
    return G.base
end

function LBDH_Caisses.BaseRarete(id)
    for _, r in ipairs(Base().raretes) do if r.id == id then return r end end
end

-- Raretes effectives sous la forme des reglages (pour les modifier) : { id, nom, couleur = {r,g,b}, valeur, repli }.
function LBDH_Caisses.RaretesCourantes()
    local out = {}
    for _, r in ipairs(C.Raretes) do
        local repli = C.Repli[r.id]
        out[#out + 1] = { id = r.id, nom = r.nom, couleur = { r.couleur.r, r.couleur.g, r.couleur.b },
            valeur = C.Valeurs[r.id] or 0, repli = istable(repli) and repli.valeur or 0 }
    end
    return out
end

local function Nombre(v, mini, maxi)
    v = tonumber(v)
    if not v or v ~= v then return nil end
    return math.Clamp(math.floor(v), mini, maxi)
end

function LBDH_Caisses.AppliquerGestion(g)
    g = istable(g) and g or {}
    G.donnees = g
    local base = Base()

    -- 1. raretes (liste complete si reglee), valeurs de reprise et lots de repli
    local liste, vus = {}, {}
    if istable(g.raretes) and #g.raretes > 0 then
        for _, r in ipairs(g.raretes) do
            if isstring(r.id) and r.id ~= "" and not vus[r.id] and isstring(r.nom) then
                vus[r.id] = true
                local b = LBDH_Caisses.BaseRarete(r.id)
                local col = istable(r.couleur) and Color(Nombre(r.couleur[1], 0, 255) or 128, Nombre(r.couleur[2], 0, 255) or 128,
                    Nombre(r.couleur[3], 0, 255) or 128) or (b and Couleur(b.couleur)) or Color(150, 150, 150)
                liste[#liste + 1] = { id = r.id, nom = r.nom, couleur = col }
            end
        end
    end
    if #liste == 0 then
        for _, r in ipairs(base.raretes) do liste[#liste + 1] = { id = r.id, nom = r.nom, couleur = Couleur(r.couleur) } end
    end
    liste.__gestion = true
    C.Raretes = liste
    C.Valeurs = table.Copy(base.valeurs)
    C.Repli = table.Copy(base.repli)
    for _, r in ipairs(istable(g.raretes) and g.raretes or {}) do
        if isstring(r.id) then
            local v, rp = Nombre(r.valeur, 0, 1000000), Nombre(r.repli, 0, 10000000)
            if v then C.Valeurs[r.id] = v end
            if rp then C.Repli[r.id] = { type = "argent", valeur = rp } end
        end
    end
    for _, r in ipairs(C.Raretes) do
        C.Valeurs[r.id] = C.Valeurs[r.id] or 0
        C.Repli[r.id] = C.Repli[r.id] or { type = "argent", valeur = 250 }
    end

    -- 2. catalogue (insere aussi la caisse du parc blinde si besoin), puis caisses
    LBDH_Caisses.ConstruireCatalogue(true)
    Base()
    local rang = LBDH_Caisses.RangRarete
    for _, c in ipairs(C.Caisses) do
        local b = c.__base
        local o = istable(g.caisses) and istable(g.caisses[c.id]) and g.caisses[c.id] or {}
        c.prix = Nombre(o.prix, 0, 1000000) or b.prix
        c.nom = (isstring(o.nom) and o.nom ~= "") and o.nom or b.nom
        if o.bientot ~= nil then c.bientot = o.bientot == true or nil else c.bientot = b.bientot end
        local chances = {}
        for rid, v in pairs(istable(o.chances) and o.chances or b.chances) do
            local n = Nombre(v, 0, 100000)
            if rang[rid] and n and n > 0 then chances[rid] = n end
        end
        c.chances = chances
        c.exclus = nil
        if istable(o.exclus) then
            for id, v in pairs(o.exclus) do
                if v == true then c.exclus = c.exclus or {} c.exclus[id] = true end
            end
        end
    end

    -- 3. objets : rarete reglee, retrait, nom (28/09) ; une rarete disparue retombe sur la premiere.
    -- nomBase : le nom de la config (le catalogue vient d'etre reconstruit, o.nom l'est encore)
    for _, o in ipairs(LBDH_Caisses.Objets) do o.nomBase = o.nom end
    for id, ov in pairs(istable(g.objets) and g.objets or {}) do
        local o = LBDH_Caisses.ObjetParId[id]
        if o and istable(ov) then
            if isstring(ov.rarete) and rang[ov.rarete] then o.rarete = ov.rarete end
            if ov.retire == true then o.retire = true end
            if isstring(ov.nom) and ov.nom ~= "" then o.nom = ov.nom end
        end
    end
    local parRarete = {}
    for _, r in ipairs(C.Raretes) do parRarete[r.id] = {} end
    for _, o in ipairs(LBDH_Caisses.Objets) do
        if not rang[o.rarete] then o.rarete = C.Raretes[1].id end
        table.insert(parRarete[o.rarete], o)
    end
    LBDH_Caisses.ParRarete = parRarete

    -- 4. copie des raretes de lbdh_blindes (menu !camo) : noms, capitales, couleurs
    if LBDH_Blindes then
        local br = {}
        for _, r in ipairs(C.Raretes) do br[r.id] = { nom = r.nom, maj = LBDH_Caisses.Majuscules(r.nom), couleur = r.couleur } end
        LBDH_Blindes.Raretes = br
    end

    -- 5. decor anime (02/10) : heure de chaque ambiance (minutes depuis minuit) et ambiance forcee
    -- (une base prise avant le 02/10, rechargement a chaud, n'a pas d'ambiance : celle de la config, encore intacte)
    base.ambiance = base.ambiance or table.Copy(C.Ambiance or {})
    local amb = table.Copy(base.ambiance)
    if istable(g.ambiance) then
        for _, k in ipairs({ "jour", "brume", "nuit" }) do
            local v = Nombre(g.ambiance[k], 0, 1439)
            if v then amb[k] = v end
        end
        local f = g.ambiance.force
        amb.force = (f == "jour" or f == "brume" or f == "nuit") and f or nil
    end
    C.Ambiance = amb
    hook.Run("LBDH_Caisses_Gestion", g)
end

-- Rarete effective d'un objet si l'on appliquait `rarete` : nil = revenir a la config.
function LBDH_Caisses.EstRareteDOrigine(o, rarete) return o and o.rareteBase == rarete end


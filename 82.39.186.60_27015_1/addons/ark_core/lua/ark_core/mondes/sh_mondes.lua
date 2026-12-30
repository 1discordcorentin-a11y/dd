-- oink.industries
-- lua source: addons/ark_core/lua/ark_core/mondes/sh_mondes.lua
-- MONDES SEPARES (25/11/2026, demande de Toshi pour la Reclusion du Vide).
--
-- Deux joueurs enfermes dans la Reclusion du Vide ont LEUR monde : rien du dehors ne les atteint, rien ne les trahit,
-- et eux n'atteignent personne dehors. Deux duels en meme temps sont deux mondes differents.
--
-- LA REGLE, ET UNE SEULE : ARK_MondesSepares(a, b). `a` et `b` : joueurs ou entites (projectile, clone, piege, arme :
-- c'est le monde de leur proprietaire qui compte). Un joueur et lui-meme, un duelliste et son adversaire : jamais
-- separes. Hors duel, la reponse est une seule comparaison (ARK_MONDES.N == 0).
--
-- Serveur : sv_mondes.lua (gardes, transmission, sons). Client : cl_mondes.lua (ce qu'on ne montre pas).

ARK_MONDES = ARK_MONDES or {}
local M = ARK_MONDES
M.N      = M.N or 0                                         -- mondes ouverts
M.De     = M.De or {}                                       -- serveur : [joueur] = jeton
M.Nees   = M.Nees or setmetatable({}, {__mode = "k"})       -- [entite] = jeton du monde ou elle appartient
M.Client = M.Client or {}                                   -- client : [EntIndex] = { j = jeton, fin = CurTime limite }

local IsValid, CurTime = IsValid, CurTime
local SERVER = SERVER

--- Le monde de ce joueur (jeton), ou nil dehors.
local function Joueur(p)
    if SERVER then return M.De[p] end
    local e = M.Client[p:EntIndex()]
    if e == nil or CurTime() > e.fin then return nil end
    return e.j
end
M.Joueur = Joueur

-- Les champs ou une entite garde son lanceur, quand ce n'est pas GetOwner.
local CHAMPS = {"Caster", "Lanceur", "Attacker", "OwnerPly", "OwnerPlayer", "ArkOwner", "ArkCaster", "Proprietaire"}

--- Le joueur derriere cette entite (elle-meme, son proprietaire, son lanceur, ce a quoi elle est accrochee), ou nil.
local function Proprietaire(e)
    if not IsValid(e) then return nil end
    if e:IsPlayer() then return e end
    local o = e.GetOwner and e:GetOwner()
    if IsValid(o) then
        if o:IsPlayer() then return o end
        local oo = o.GetOwner and o:GetOwner()
        if IsValid(oo) and oo:IsPlayer() then return oo end
    end
    for i = 1, #CHAMPS do
        local c = e[CHAMPS[i]]
        if c ~= nil and isentity(c) and IsValid(c) and c:IsPlayer() then return c end
    end
    local p = e.GetParent and e:GetParent()
    if IsValid(p) then
        if p:IsPlayer() then return p end
        local po = p.GetOwner and p:GetOwner()
        if IsValid(po) and po:IsPlayer() then return po end
    end
    return nil
end
M.Proprietaire = Proprietaire

--- Le monde d'un joueur ou d'une entite, et son proprietaire.
local function Monde(e)
    local p = Proprietaire(e)
    if p then return Joueur(p), p end
    if e ~= nil and SERVER then return M.Nees[e], nil end
    return nil, nil
end
M.Monde = Monde

function ARK_MondesSepares(a, b)
    if M.N == 0 or a == b then return false end
    local ma, pa = Monde(a)
    local mb, pb = Monde(b)
    if pa ~= nil and pa == pb then return false end
    return ma ~= mb
end

-- ── QUI AGIT ? ──────────────────────────────────────────────────────────────────────────────────────────────────────
--
-- Beaucoup d'effets partent sans nom d'auteur (ent:Ark_Stun(2), ARK_ApplySlow, SetVelocity, FindInSphere...). On lit
-- alors la pile d'appel : la fonction qui agit tient son lanceur dans une variable (ply, attacker, caster, owner, self...),
-- locale ou capturee par la minuterie. UNIQUEMENT pendant un duel, et pour ce qui touche un duelliste ou cherche une
-- cible : hors duel cette fonction n'est jamais appelee.
--
-- Rend le joueur (ou l'entite sans proprietaire) qui agit ; `victime` elle-meme si elle est seule en jeu ; nil : inconnu,
-- ou un outil du staff (commande, menu) qui ne doit jamais etre gene.
local FORTS = {attacker = true, caster = true, owner = true, lanceur = true, auteur = true, att = true, atk = true,
    attaquant = true, hyuga = true, shooter = true, thrower = true, tireur = true, porteur = true, maitre = true,
    invocateur = true, possesseur = true, user = true, src = true, own = true, capOwner = true, realAttacker = true,
    tueur = true, voleur = true, soigneur = true, pOwner = true, eOwner = true, pCaster = true, pAttacker = true}
local MOYENS = {ply = true, pl = true, player = true, joueur = true, p = true, pPlayer = true}
local NEUTRES = {"ark_sam", "ark_staff", "ark_menu_staff", "ark_characters", "ark_equilibreur"}
-- Les voies communes : leur « ply » ou leur « self » est toujours la cible, il ne prouve pas qu'elle agit sur elle-meme.
local COMMUNS = {"ark_core/cc/", "ark_core/stun/", "ark_core/speed/", "ark_core/chakra/", "ark_core/hp/",
    "ark_core/combat/", "ark_core/mondes/", "ark_core/netvar/", "sv_ark_interdits"}
local PROFONDEUR = 14

local getinfo    = debug and debug.getinfo
local getlocal   = debug and debug.getlocal
local getupvalue = debug and debug.getupvalue
local genre = setmetatable({}, {__mode = "k"})      -- [fonction] = "neutre", "commun" ou false

local function Genre(f, niveau)
    local g = genre[f]
    if g ~= nil then return g end
    local s = getinfo(niveau + 1, "S")
    s = s and s.short_src or ""
    g = false
    for i = 1, #NEUTRES do
        if s:find(NEUTRES[i], 1, true) then g = "neutre" break end
    end
    if not g then
        for i = 1, #COMMUNS do
            if s:find(COMMUNS[i], 1, true) then g = "commun" break end
        end
    end
    genre[f] = g
    return g
end

-- `v` (variable nommee `nom`) designe-t-elle l'auteur ? Rend l'auteur et sa force (3 : self ou nom d'auteur, 1 : ply).
local function Candidat(nom, v)
    local force = (nom == "self" or FORTS[nom]) and 3 or (MOYENS[nom] and 1) or nil
    if not force or v == nil or not isentity(v) or not IsValid(v) then return nil end
    local p = Proprietaire(v)
    if p then return p, force end
    if nom == "self" then return v, force end       -- entite sans proprietaire (piege, creature, objet de la carte)
    return nil
end

function M.AuteurPile(victime, depart)
    if not getlocal then return nil end
    local soi
    local n = (depart or 2) + 1
    for k = n, n + PROFONDEUR do
        local info = getinfo(k, "f")
        if not info then break end
        local f = info.func
        if f ~= nil then
            local g = Genre(f, k)
            if g == "neutre" then return nil end
            local mieux, force
            local i = 1
            while true do
                local nom, v = getlocal(k, i)
                if not nom then break end
                local a, fo = Candidat(nom, v)
                if a then
                    if a == victime then
                        if not g then soi = a end
                    elseif not force or fo > force then mieux, force = a, fo end
                end
                i = i + 1
            end
            if getupvalue then
                i = 1
                while true do
                    local nom, v = getupvalue(f, i)
                    if not nom then break end
                    local a, fo = Candidat(nom, v)
                    if a then
                        if a == victime then
                            if not g then soi = a end
                        elseif not force or fo > force then mieux, force = a, fo end
                    end
                    i = i + 1
                end
            end
            if mieux then return mieux end
        end
    end
    return soi
end

--- Le lanceur capture par une fonction (filtre de trace : function(e) return e ~= ply end), ou nil.
function M.AuteurCapture(f)
    if not getupvalue then return nil end
    local i, mieux, force = 1, nil, nil
    while true do
        local nom, v = getupvalue(f, i)
        if not nom then break end
        local a, fo = Candidat(nom, v)
        if a and (not force or fo > force) then mieux, force = a, fo end
        i = i + 1
    end
    return mieux
end

--- Un effet SANS auteur annonce arrive sur `victime` : vient-il d'un autre monde ? true / false, ou nil (inconnu).
function M.PileEtrangere(victime, depart)
    local a = M.AuteurPile(victime, (depart or 2) + 1)
    if a == nil then return nil end
    if a == victime then return false end
    if ARK_EstModeStaff and ARK_EstModeStaff(a) then return nil end
    return Monde(a) ~= Monde(victime)
end

--- `e` est-il d'un autre monde pour un auteur du monde `m` ? (les objets de la carte n'appartiennent a personne)
function M.Etranger(m, e)
    local me, pe = Monde(e)
    if m == nil then return me ~= nil end
    return me ~= m and (pe ~= nil or e.ArkDamageableSummon == true or (e.IsNPC ~= nil and e:IsNPC()))
end

--- Pour une recherche de cibles : celui qui cherche ignore-t-il `p` (joueur ou entite) ? `p` ne compte pas comme auteur.
function M.SepareAppelant(p, depart)
    if M.N == 0 then return false end
    return M.PileEtrangere(p, (depart or 2) + 1) == true
end


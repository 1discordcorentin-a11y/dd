-- oink.industries
-- lua source: addons/ark_core/lua/autorun/client/cl_ark_auras_invisibles.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Développé par Slayn • Tous droits réservés.
-- ───────────────────────────────────────────────────────────────

-- report-bug #38 (Kanban #1196), 22/12 : AUCUNE AURA SUR UN JOUEUR INVISIBLE (regle commune, ARK_AuraCachee de
-- sh_ark_core.lua). Pendant l'Invisibilite Ninja, l'aura de la Voie du fer, de l'Armure de cristal (Shoton) ou des
-- Paumes agiles (Hyuga) restait dessinee et le trahissait. Chaque technique pose ses particules a sa facon ; le seul
-- endroit commun cote client est la fonction du moteur qui les cree. Ce fichier la suit :
--   * CreateParticleSystem, Entity:CreateParticleEffect : l'effet est note avec l'entite qui le porte ;
--   * ParticleEffectAttach sur un joueur ou sur ce qui lui est accroche : meme appel du moteur
--     (ParticleProp()->Create, memes arguments), mais par CreateParticleSystem, qui rend l'effet, pour pouvoir le suivre.
-- Dix fois par seconde, un effet dont le porteur remonte (parents, arme) a un joueur dont l'aura est cachee ne se
-- dessine plus (SetShouldDraw false, Render ignore) ; il revient tel quel a la reapparition. Rien n'est detruit : une
-- aura qui dure plus longtemps que l'invisibilite reprend a sa place. Un effet cree pendant l'invisibilite est cache
-- des sa creation.
-- Ce que la technique demande elle-meme (SetShouldDraw) est garde et rendu a la fin, jamais force a vrai.
-- Pas couverts ici (a tester par la technique avec ARK_AuraCachee) : CreateParticleSystemNoEntity, ParticleEffect a une
-- position, et ce qui se dessine a la main (render.*, DynamicLight). Les info_particle_system accroches par le serveur :
-- autorun/server/sv_ark_auras_invisibles.lua.

if SERVER then return end

-- Etat global : un rechargement a chaud reprend les fonctions d'origine, jamais une enveloppe sur une enveloppe.
local A = ARK_AURAS_INVISIBLES
if not A then
    A = {
        orig = {},                                       -- [id] = fonction enveloppee
        suivis = {},                                     -- [effet] = entite porteuse (tenu fort : purge sur IsValid)
        caches = setmetatable({}, { __mode = "k" }),     -- [effet] = true : eteint par ce fichier
        voulu = setmetatable({}, { __mode = "k" }),      -- [effet] = ce que la technique a demande a SetShouldDraw
    }
    ARK_AURAS_INVISIBLES = A
end
local suivis, caches, voulu = A.suivis, A.caches, A.voulu

local IsValid = IsValid
local PAS = 0.1

--- Le joueur qui porte `e` : lui-meme, ou en remontant les parents (une arme : son porteur). nil sinon.
local function Racine(e)
    for _ = 1, 6 do
        if not IsValid(e) then return nil end
        if e:IsPlayer() then return e end
        local p = e:GetParent()
        if not IsValid(p) and e:IsWeapon() then p = e:GetOwner() end
        e = p
    end
    return nil
end
A.Racine = Racine

local function Cachee(p)
    return ARK_AuraCachee ~= nil and ARK_AuraCachee(p) == true
end

local function Envelopper(tab, cle, id, fabrique)
    if not tab then return end
    local orig = A.orig[id]
    if not orig then
        orig = rawget(tab, cle)
        if type(orig) ~= "function" then return end
        A.orig[id] = orig
    end
    tab[cle] = fabrique(orig)
end

-- ── Eteindre / rendre un effet ────────────────────────────────────────────────────────────────────────────────────
local META = FindMetaTable("CNewParticleEffect")
local ssd   -- SetShouldDraw d'origine

local function Eteindre(fx)
    if caches[fx] or not ssd then return end
    caches[fx] = true
    ssd(fx, false)
end

local function Rendre(fx)
    if not caches[fx] then return end
    caches[fx] = nil
    if ssd and fx:IsValid() then ssd(fx, voulu[fx] ~= false) end
end

if META then
    Envelopper(META, "SetShouldDraw", "CNewParticleEffect:SetShouldDraw", function(orig)
        ssd = orig
        return function(fx, oui, ...)
            voulu[fx] = oui and true or false
            if caches[fx] then return end           -- cache par la regle : son voeu sera applique au retour
            return orig(fx, oui, ...)
        end
    end)
    Envelopper(META, "Render", "CNewParticleEffect:Render", function(orig)
        return function(fx, ...)
            if caches[fx] then return end           -- dessine a la main par sa technique : pas non plus
            return orig(fx, ...)
        end
    end)
end

-- Seuls les effets poses sur un joueur ou sur ce qui lui est accroche sont suivis : projectiles, zones et decors ne
-- coutent rien (en grosse bataille, des centaines d'effets vivent en meme temps).
local function Suivre(fx, ent)
    if not fx or not IsValid(ent) then return end
    local p = Racine(ent)
    if not p then return end
    suivis[fx] = ent
    if Cachee(p) then Eteindre(fx) end
end
A.Suivre = Suivre

-- ── Les fonctions qui creent les effets ───────────────────────────────────────────────────────────────────────────
Envelopper(_G, "CreateParticleSystem", "CreateParticleSystem", function(orig)
    return function(ent, ...)
        local fx = orig(ent, ...)
        if fx then Suivre(fx, ent) end
        return fx
    end
end)

local ENT = FindMetaTable("Entity")
Envelopper(ENT, "CreateParticleEffect", "Entity:CreateParticleEffect", function(orig)
    return function(ent, ...)
        local fx = orig(ent, ...)
        if fx then Suivre(fx, ent) end
        return fx
    end
end)

Envelopper(_G, "ParticleEffectAttach", "ParticleEffectAttach", function(orig)
    return function(nom, genre, ent, attache, ...)
        -- seulement sur un joueur ou ce qui lui est accroche ; tout le reste part comme avant
        if type(nom) == "string" and IsValid(ent) and Racine(ent) ~= nil and isfunction(CreateParticleSystem) then
            CreateParticleSystem(ent, nom, genre, attache or 0)
            return
        end
        return orig(nom, genre, ent, attache, ...)
    end
end)

-- ── La garde ──────────────────────────────────────────────────────────────────────────────────────────────────────
local etat = {}            -- [joueur] = cachee ? (relu a chaque passage)
local prochain = 0

local function Garder()
    local now = RealTime()
    if now < prochain then return end
    prochain = now + PAS
    if next(suivis) == nil then return end
    for k in pairs(etat) do etat[k] = nil end
    for fx, ent in pairs(suivis) do
        if not fx:IsValid() then
            suivis[fx], caches[fx], voulu[fx] = nil, nil, nil
        else
            local p = Racine(ent)
            local cacher = false
            if p then
                cacher = etat[p]
                if cacher == nil then cacher = Cachee(p) etat[p] = cacher end
            end
            if cacher then Eteindre(fx) elseif caches[fx] then Rendre(fx) end
        end
    end
end
A.Garder = Garder
hook.Add("Think", "ARK_AurasInvisibles", Garder)

-- (banc, console) ark_auras_invisibles_etat
concommand.Add("ark_auras_invisibles_etat", function()
    local n, c = 0, 0
    for fx in pairs(suivis) do n = n + 1 if caches[fx] then c = c + 1 end end
    print(string.format("[Ark Auras] %d effets suivis, %d caches (porteur invisible)", n, c))
end)


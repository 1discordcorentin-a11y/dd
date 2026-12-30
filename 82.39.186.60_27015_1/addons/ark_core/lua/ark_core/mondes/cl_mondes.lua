-- oink.industries
-- lua source: addons/ark_core/lua/ark_core/mondes/cl_mondes.lua
-- MONDES SEPARES, CLIENT (25/11/2026). La regle : sh_mondes.lua. Le serveur ne transmet plus les joueurs d'un autre monde
-- (sv_mondes.lua) ; ici, ce que CE client n'affiche ni ne fait entendre de son cote : corps, tete, chevelure, arme,
-- effets et sons qu'un message du serveur lui demande de jouer pour eux.
--
-- AUCUN COUT HORS DUEL : crochets et enveloppes poses a la reception d'un monde, retires a la fin. Chaque entree porte sa
-- date limite (un message de fin perdu ne laisse personne invisible).

if not CLIENT then return end

local M = ARK_MONDES
local IsValid, CurTime, LocalPlayer = IsValid, CurTime, LocalPlayer

--- Ce client doit-il cacher `p` (joueur ou entite) ? Le staff en mode staff et les spectateurs voient tout.
function ARK_MondeCache(p, lp)
    if M.N == 0 then return false end
    lp = lp or LocalPlayer()
    if not IsValid(p) or not IsValid(lp) or p == lp then return false end
    if lp:GetObserverMode() ~= OBS_MODE_NONE or (ARK_EstModeStaff and ARK_EstModeStaff(lp)) then return false end
    local me, pe = M.Monde(p)
    if pe == nil or pe == lp then return false end
    return me ~= M.Joueur(lp)
end
local Cache = ARK_MondeCache

-- ── Corps, tete, chevelure, arme ────────────────────────────────────────────────────────────────────────────────────

local caches = {}            -- [joueur] = { tete, poil, armes } : ce que CE fichier a eteint

local function Masquer(p)
    local c = caches[p]
    if not c then c = {armes = {}} caches[p] = c end
    local tete = p.ARKHead
    if IsValid(tete) then
        if not tete:GetNoDraw() then tete:SetNoDraw(true) c.tete = tete end
        local poil = tete.ArkCheveux
        if IsValid(poil) and not poil:GetNoDraw() then poil:SetNoDraw(true) c.poil = poil end
    end
    local w = p:GetActiveWeapon()
    if IsValid(w) and not w:GetNoDraw() then w:SetNoDraw(true) c.armes[w] = true end
end

local function Rendre(p)
    local c = caches[p]
    caches[p] = nil
    if not c or not IsValid(p) then return end
    local w = p:GetActiveWeapon()
    if IsValid(w) and c.armes[w] then w:SetNoDraw(false) end
    if p:GetNoDraw() or not p:Alive() or p:GetNWBool("Ark_HideHead", false) then return end
    if IsValid(c.tete) then c.tete:SetNoDraw(false) end
    if IsValid(c.poil) then c.poil:SetNoDraw(false) end
end

local function CacherCorps(p)
    if Cache(p) then return true end
end

-- ── Effets et sons joues par ce client ──────────────────────────────────────────────────────────────────────────────

local posees = {}
local function Poser(t, cle, fabrique)
    local avant = t and t[cle]
    if not isfunction(avant) then return end
    local f = fabrique(avant)
    t[cle] = f
    posees[#posees + 1] = {t = t, cle = cle, avant = avant, f = f}
end

--- La fonction qui joue l'effet agit-elle pour quelqu'un d'un autre monde ?
local function PourEtranger()
    local a = M.AuteurPile(LocalPlayer())
    return a ~= nil and Cache(a)
end

local caches3d = setmetatable({}, {__mode = "k"})       -- effets qu'on a caches : rendus a la fin
local function GardeAttache(base)
    return function(nom, genre, ent, ...)
        if IsValid(ent) and Cache(ent) then return end
        return base(nom, genre, ent, ...)
    end
end
local function GardePose(base)
    return function(...)
        if PourEtranger() then return end
        return base(...)
    end
end
local function GardeSysteme(base)
    return function(ent, ...)
        local fx = base(ent, ...)
        if fx and IsValid(ent) and Cache(ent) and fx.SetShouldDraw then
            fx:SetShouldDraw(false)
            caches3d[fx] = true
        end
        return fx
    end
end

local function PoserTout()
    if #posees > 0 then return end
    Poser(_G, "ParticleEffectAttach", GardeAttache)
    Poser(_G, "ParticleEffect", GardePose)
    Poser(_G, "CreateParticleSystem", GardeSysteme)
    Poser(FindMetaTable("Entity"), "CreateParticleEffect", GardeSysteme)
    Poser(util, "Effect", GardePose)
    Poser(util, "ScreenShake", GardePose)
    Poser(sound, "Play", GardePose)
    Poser(_G, "EmitSound", GardePose)
end

local function RetirerTout()
    for i = #posees, 1, -1 do
        local p = posees[i]
        if p.t[p.cle] == p.f then p.t[p.cle] = p.avant end
        posees[i] = nil
    end
    for fx in pairs(caches3d) do
        if fx.IsValid == nil or fx:IsValid() then fx:SetShouldDraw(true) end
        caches3d[fx] = nil
    end
end

-- Les sons qu'un client joue lui-meme pour quelqu'un d'un autre monde.
local function Muet(data)
    if Cache(data.Entity) then return false end
end

-- ── L'etat des mondes ───────────────────────────────────────────────────────────────────────────────────────────────

local Retirer

local prochain = 0
local function Garder()
    local now = CurTime()
    if now < prochain then return end
    prochain = now + 0.05
    local reste = 0
    for idx, e in pairs(M.Client) do
        if now > e.fin then M.Client[idx] = nil else reste = reste + 1 end
    end
    if reste == 0 then M.N = 0 end
    local lp = LocalPlayer()
    for _, p in player.Iterator() do
        if p ~= lp then
            if Cache(p, lp) then Masquer(p) elseif caches[p] then Rendre(p) end
        end
    end
    for p in pairs(caches) do
        if not IsValid(p) then caches[p] = nil end
    end
    if M.N == 0 and next(caches) == nil then Retirer() end
end

Retirer = function()
    hook.Remove("Think", "ARK_Mondes")
    hook.Remove("PrePlayerDraw", "ARK_Mondes")
    hook.Remove("EntityEmitSound", "ARK_Mondes")
    RetirerTout()
end

local function Installer()
    hook.Add("Think", "ARK_Mondes", Garder)
    hook.Add("PrePlayerDraw", "ARK_Mondes", CacherCorps)
    hook.Add("EntityEmitSound", "ARK_Mondes", Muet)
    PoserTout()
end

net.Receive("ARK_Mondes", function()
    for k in pairs(M.Client) do M.Client[k] = nil end
    local now, n = CurTime(), net.ReadUInt(6)
    for _ = 1, n do
        -- 18/12/2026 : un nombre de membres (2 pour un duel, tout un groupe pour le Makai Jujutsu), puis leurs index
        local j, nm = net.ReadUInt(16), net.ReadUInt(6)
        local idx = {}
        for i = 1, nm do idx[i] = net.ReadUInt(16) end
        local fin = now + net.ReadFloat()
        for i = 1, nm do
            if idx[i] > 0 then M.Client[idx[i]] = {j = j, fin = fin} end
        end
    end
    M.N = n
    -- plus aucun monde : la garde passe encore une fois pour tout rendre
    if n > 0 or next(caches) ~= nil or #posees > 0 then
        prochain = 0
        Installer()
    end
end)

-- Les boucles deja lancees par l'autre monde se taisent chez nous.
net.Receive("ARK_Mondes_Muet", function()
    for _ = 1, net.ReadUInt(6) do
        local e, son = net.ReadEntity(), net.ReadString()
        if IsValid(e) then e:StopSound(son) end
    end
end)

-- Les particules posees dans notre monde (les autres ne les recoivent pas).
net.Receive("ARK_Mondes_FX", function()
    for _ = 1, net.ReadUInt(6) do
        local nom, pos, ang, parent = net.ReadString(), net.ReadVector(), net.ReadAngle(), net.ReadEntity()
        ParticleEffect(nom, pos, ang, IsValid(parent) and parent or nil)
    end
end)


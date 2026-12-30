-- oink.industries
-- lua source: addons/ark_natures_v2/lua/entities/ark_nt_collision.lua
-- Volume solide invisible d'un mur de jutsu (HitBox:SetCollision(Normal) du
-- code d'origine) : boîte orientée qui arrête les joueurs, rien d'autre.

AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Mur de jutsu"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_OTHER

function ENT:SetupDataTables()
    self:NetworkVar("Vector", 0, "Mini")
    self:NetworkVar("Vector", 1, "Maxi")
end

local function Solide(self, mini, maxi)
    self:PhysicsInitBox(mini, maxi)
    self:SetSolid(SOLID_VPHYSICS)
    self:SetMoveType(MOVETYPE_NONE)
    self:EnableCustomCollisions(true)
    self:SetCollisionBounds(mini, maxi)
    local p = self:GetPhysicsObject()
    if IsValid(p) then p:EnableMotion(false) end
    self.ArkNT_Bornes = {mini, maxi}
end

function ENT:Initialize()
    self:DrawShadow(false)
    self:SetNoDraw(true)
    self:SetCustomCollisionCheck(true)
end

-- F1 passe qualité (13/10) : un perso DÉJÀ dans le volume (mur né sur lui) n'est pas bloqué : Unreal le dépénètre et
-- l'Impulse du jutsu le sort (vérité Futon_02 : cible soulevée et renvoyée vers le lanceur) ; dans GMod il restait COINCÉ
-- dans le solide (ni levé ni repoussé, VU). Un perso dehors reste arrêté par le mur (marge de 1 u).
local function Dedans(mur, ent)
    local mi, ma = mur:GetMini(), mur:GetMaxi()
    if mi == vector_origin and ma == vector_origin then return false end
    local c, mx, mn = mur:WorldToLocal(ent:WorldSpaceCenter()), ent:OBBMaxs(), ent:OBBMins()
    if not (c and mx and mn and mi and ma) then return false end
    local h = (mx - mn) * 0.5
    return c.x > mi.x - h.x + 1 and c.x < ma.x + h.x - 1 and c.y > mi.y - h.y + 1 and c.y < ma.y + h.y - 1
        and c.z > mi.z - h.z + 1 and c.z < ma.z + h.z - 1
end

-- état « dedans » tenu par le Think du mur (le résultat de ShouldCollide doit rester constant entre deux
-- CollisionRulesChanged, wiki GMod)
local function MajDedans(mur)
    local t = mur.ArkNT_Dedans or {}
    mur.ArkNT_Dedans = t
    local change = false
    for _, e in ipairs(player.GetAll()) do
        local d = Dedans(mur, e) or nil
        if t[e] ~= d then t[e] = d; change = true end
    end
    for e in pairs(t) do if not IsValid(e) then t[e] = nil end end
    if change then mur:CollisionRulesChanged() end
end

hook.Add("ShouldCollide", "ArkNT_MurDepenetre", function(a, b)
    local mur, autre
    if a:GetClass() == "ark_nt_collision" then mur, autre = a, b elseif b:GetClass() == "ark_nt_collision" then mur, autre = b, a end
    if not mur or not IsValid(autre) then return end
    if mur.ArkNT_Dedans and mur.ArkNT_Dedans[autre] then return false end
end)

-- serveur : taille du mur (demi-tailles en unités Source)
function ENT:Regler(mini, maxi)
    local b = self.ArkNT_Bornes
    if b and b[1] == mini and b[2] == maxi then return end
    self:SetMini(mini)
    self:SetMaxi(maxi)
    Solide(self, mini, maxi)
    MajDedans(self)
end

-- client : même volume pour la prédiction des déplacements ; les deux : persos « dedans » (F1, 13/10)
function ENT:Think()
    if CLIENT then
        local mini, maxi = self:GetMini(), self:GetMaxi()
        if mini == vector_origin and maxi == vector_origin then return end
        local b = self.ArkNT_Bornes
        if not b or b[1] ~= mini or b[2] ~= maxi then Solide(self, mini, maxi) end
    end
    MajDedans(self)
    self:NextThink(CurTime())
    return true
end

function ENT:Draw() end


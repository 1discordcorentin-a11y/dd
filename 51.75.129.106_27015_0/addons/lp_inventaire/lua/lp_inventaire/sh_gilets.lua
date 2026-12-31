-- oink.industries
-- lua source: addons/lp_inventaire/lua/lp_inventaire/sh_gilets.lua
--[[-------------------------------------------------------------------------
    lp_inventaire : gilets pare-balles (partagé)
    Un gilet dans le sac : { o = "gilet_moyen", n = 1, d = { k = 30 } }   (k = kevlar restant)
    Gilet porté : NW2 « LPInv_Gilet » = index du type (0 = aucun) ; le kevlar restant = ply:Armor().
    Enfiler (clic sur le gilet dans le sac, ou E sur un gilet au sol) / ranger (« Sur toi » → Ranger) :
    serveur, sv_gilets.lua. Visuel : cl_gilets.lua.
    Entités au sol : lp_gilet_leger / lp_gilet_moyen / lp_gilet_lourd (enregistrées ici, menu Q « Liberty Paris »).
---------------------------------------------------------------------------]]
local gc = LPInv.Config.Gilets
LPInv.Gilets = {}            -- index → type
LPInv.GiletParObjet = {}     -- id d'objet → index
LPInv.GiletParEntite = {}    -- classe d'entité (addon kevlar) → index

for i, t in ipairs(gc.Types) do
    t.n = i
    LPInv.Gilets[i] = t
    LPInv.GiletParObjet[t.id] = i
    for _, c in ipairs(t.entites or {}) do LPInv.GiletParEntite[c] = i end
    LPInv.Objet(t.id, {
        nom = t.nom, icone = "armor", pile = 1, illegal = false,
        modele = gc.Modele, couleur = t.couleur,
        description = "Protection " .. t.kevlar .. " de kevlar.",
        gilet = i,
        libelleUtiliser = "Enfiler",
        utiliser = function(ply, objet, case) return LPInv.EnfilerGilet and LPInv.EnfilerGilet(ply, case) end,
    })
end

-- kevlar restant d'un gilet du sac
function LPInv.KevlarObjet(objet)
    local i = objet and LPInv.GiletParObjet[objet.o]
    if not i then return nil end
    local max = LPInv.Gilets[i].kevlar
    local k = objet.d and tonumber(objet.d.k) or max
    return math.Clamp(math.floor(k), 0, max), max
end

-- type de gilet porté (table) ou nil
function LPInv.GiletPorte(ply)
    if not IsValid(ply) then return nil end
    local i = ply:GetNW2Int("LPInv_Gilet", 0)
    return i > 0 and LPInv.Gilets[i] or nil
end

-- le gilet porté est-il visible ? (pas sur les uniformes : police, RAID, pompiers)
function LPInv.GiletVisible(ply)
    local job = RPExtraTeams and RPExtraTeams[ply:Team()]
    return not (job and job.category and gc.SansVisuel[job.category])
end

---------------------------------------------------------------- entités au sol (une par type)
for i, t in ipairs(LPInv.Gilets) do
    local classe = t.entites and t.entites[1]
    if classe and string.sub(classe, 1, 9) == "lp_gilet_" then
        local ENT = {
            Type = "anim", Base = "base_anim", PrintName = t.nom, Category = "Liberty Paris",
            Spawnable = true, AdminOnly = true, RenderGroup = RENDERGROUP_OPAQUE, LPGilet = i,
        }
        if SERVER then
            function ENT:Initialize()
                self:SetModel(gc.Modele)
                self:PhysicsInit(SOLID_VPHYSICS)
                self:SetMoveType(MOVETYPE_VPHYSICS)
                self:SetSolid(SOLID_VPHYSICS)
                self:SetUseType(SIMPLE_USE)
                local ph = self:GetPhysicsObject()
                if IsValid(ph) then ph:Wake() end
            end
            function ENT:Use(activator) if LPInv.UtiliserGiletSol then LPInv.UtiliserGiletSol(self, activator) end end
        else
            function ENT:Draw() if LPInv.DessinerGiletSol then LPInv.DessinerGiletSol(self, i) else self:DrawModel() end end
        end
        scripted_ents.Register(ENT, classe)
    end
end

---------------------------------------------------------------- menu Q : seulement nos 3 gilets
-- L'entité de l'addon (« kevlar vest ») reste utilisable (= gilet lourd) mais n'apparaît plus dans le menu Q,
-- pour ne pas la confondre avec les nôtres (catégorie « Liberty Paris »).
local function masquerAddon()
    local l = list.GetForEdit and list.GetForEdit("SpawnableEntities")
    if not l then return end
    for classe in pairs(LPInv.GiletParEntite) do
        if string.sub(classe, 1, 9) ~= "lp_gilet_" then l[classe] = nil end
    end
end
hook.Add("Initialize", "LPInv.GiletsMenu", masquerAddon)
hook.Add("OnGamemodeLoaded", "LPInv.GiletsMenu", masquerAddon)
hook.Add("InitPostEntity", "LPInv.GiletsMenu", masquerAddon)


-- oink.industries
-- lua source: addons/pack-chantier-lbdh/lua/autorun/client/cl_lbdh_pack_alpha.lua
--[[
    LBDH - Objets noirs du PROPS PACK (02/10, captures de joueurs sur Cavigny : tables, evier, caisses, tonneaux,
    groupes electrogenes, sacs de sable, materiel medical... tout noir)

    L'allegement du 01/10 (PROPS PACK 3775318930, publie le 01/10 a 17h42) a converti en DXT1 les textures de base
    des materiaux CoD WW2 (models/codww2/auto/..., 605 textures, 943 materiaux). Ces materiaux teintent en noir
    ($color2 [0 0 0]) la ou l'alpha de la base vaut 1 ($blendtintbybasealpha) : sans alpha, partout.
    Meme cause que les armes noires (arc9_lbdh/lua/arc9/client/cl_lbdh_alpha_perdu.lua), a l'echelle du pack.

    Tant que la base montee est en DXT1, on retire la teinte : l'objet retrouve sa couleur (sans l'assombrissement
    que l'alpha apportait par endroits). Un PROPS PACK republie avec l'alpha (DXT5) rend la main au materiau
    d'origine : rien a retirer ici le jour ou il l'est.
    Les entites seulement (props dynamiques, portes, objets poses, fortifications) : aucune carte de la collection
    n'a d'objet fixe touche, hormis Cavigny qui embarque ses textures d'origine.
]]

if SERVER then return end

-- Format de la texture montee (en-tete VTF : format sur 4 octets a l'octet 52). 13 = DXT1, 20 = DXT1 alpha 1 bit.
local function FormatVTF(tex)
    local f = file.Open("materials/" .. tex .. ".vtf", "rb", "GAME")
    if not f then return nil end
    f:Seek(52)
    local fmt = f:ReadLong()
    f:Close()
    return fmt
end

local materiauxVus, modelesVus, repares = {}, {}, {}

local function Examiner(nom)
    if materiauxVus[nom] then return end
    materiauxVus[nom] = true
    -- 16/12 : seuls les materiaux CoD WW2 du pack (models/codww2/...) sont concernes. Material() chargeait jusque-la
    -- TOUS les materiaux et leurs textures de chaque nouveau modele, ceux des bodygroups jamais portes compris :
    -- 0,5 s figee a l'ouverture de l'armoire (tenue et decorations), jusqu'a 1,2 s a l'arrivee sur la carte (journal des gels)
    if not string.find(string.lower(nom), "codww2", 1, true) then return end
    local m = Material(nom)
    if m:IsError() or (m:GetInt("$blendtintbybasealpha") or 0) == 0 then return end
    -- seulement la teinte noire des portages CoD : une teinte de couleur (joueur, peinture) n'est pas touchee
    local teinte = m:GetVector("$color2")
    if not teinte or teinte:LengthSqr() > 0.0001 then return end
    local base = m:GetTexture("$basetexture")
    if not base or base:IsError() then return end
    local fmt = FormatVTF(string.gsub(base:GetName(), "\\", "/"))
    if fmt ~= 13 and fmt ~= 20 then return end
    m:SetVector("$color2", Vector(1, 1, 1))
    m:SetInt("$blendtintbybasealpha", 0)
    m:Recompute()
    repares[#repares + 1] = nom
end

local function ExaminerEntite(ent)
    if not IsValid(ent) then return end
    -- 16/12 soir (journal des gels : ce timer a 1,2 et 1,4 s, sur un manteau de joueur et un ajout de tenue de
    -- l'armoire) : GetMaterials() d'un modele neuf charge tous ses materiaux. Les objets du pack sont des entites du
    -- serveur, jamais un joueur ni un modele cree cote client (armoire, apercus, icones) : ceux-la ne sont plus examines.
    if ent:IsPlayer() or ent:EntIndex() <= 0 or ent:IsRagdoll() then return end
    local mdl = ent:GetModel()
    if not mdl or mdl == "" or mdl[1] == "*" or modelesVus[mdl] then return end
    modelesVus[mdl] = true
    for _, nom in ipairs(ent:GetMaterials() or {}) do
        Examiner(nom)
    end
end

local function ExaminerTout()
    for _, ent in ipairs(ents.GetAll()) do
        ExaminerEntite(ent)
    end
end

LBDH_PackAlpha = { Examiner = Examiner, Repares = repares, ExaminerTout = ExaminerTout }

hook.Add("OnEntityCreated", "LBDH_PackAlpha", function(ent)
    -- le modele d'une entite reseau arrive avec elle, mais on attend l'image suivante par prudence
    timer.Simple(0, function() ExaminerEntite(ent) end)
end)
hook.Add("InitPostEntity", "LBDH_PackAlpha", ExaminerTout)
ExaminerTout()


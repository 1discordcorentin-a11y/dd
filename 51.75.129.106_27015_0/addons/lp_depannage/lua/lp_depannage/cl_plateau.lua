-- oink.industries
-- lua source: addons/lp_depannage/lua/lp_depannage/cl_plateau.lua
--[[-------------------------------------------------------------------------
    lp_depannage : plateau basculant (client), 2.0.0
    - Anime l'accessoire « plateau » de la dépanneuse (lp_glide, ENT.LPProps) : son repère est recalculé à chaque image
      depuis l'état réseau (NW2 « LPBasc », « LPBascT ») avec la formule partagée (sh_plateau.lua). Aucune modification
      de lp_glide : on remplace seulement p.pos / p.ang de l'accessoire, que lp_glide dessine juste après.
    - Câble du treuil (NW2 « LPTreuil ») du treuil — qui suit le plateau — au crochet accroché sous l'avant du véhicule.
    - Sangles sur les quatre roues du véhicule chargé, plateau rangé (≤ Config.Plateau.Sangles).
    Liste des dépanneuses relue une fois par seconde ; rien n'est calculé pour un plateau rangé déjà remis à zéro.
---------------------------------------------------------------------------]]
local D = LPDep
local P = D.Config.Plateau
local B = D.Bascule
local MODELE_VERS_GLIDE = Angle(0, -90, 0)   -- identique à lp_glide (sh_base_vehicule.lua)
local CABLE = Material("cable/cable2")
local SANGLE = Material("cable/cable2")
local COUL_CABLE = Color(190, 190, 190)
local COUL_SANGLE = Color(235, 150, 20)
local CROCHET = "models/props_junk/meathook001a.mdl"

local liste, relu = {}, 0
local function depanneuses()
    if RealTime() > relu then
        relu = RealTime() + 1
        liste = {}
        for classe in pairs(P.Depanneuses) do
            for _, c in ipairs(ents.FindByClass(classe)) do liste[#liste + 1] = c end
        end
    end
    return liste
end

---------------------------------------------------------------- plateau (accessoire lp_glide)
local function accessoire(cam, c)
    local props = cam.lpProps
    if not props then return end
    if cam.lpDepProps ~= props then
        cam.lpDepProps, cam.lpDepPlateau = props, nil
        for _, p in ipairs(props) do
            if IsValid(p.ent) and p.ent:GetModel() == c.modele then
                p.lpBasePos, p.lpBaseAng = p.pos, p.ang
                cam.lpDepPlateau = p
                break
            end
        end
    end
    return cam.lpDepPlateau
end

hook.Add("Think", "LPDep.Plateau", function()
    for _, cam in ipairs(depanneuses()) do
        if IsValid(cam) then
            local c = P.Depanneuses[cam:GetClass()]
            local p = c and accessoire(cam, c)
            if p then
                local u = B.U(cam)
                if u > 0 or p.lpDepU ~= 0 then
                    p.lpDepU = u
                    if u <= 0 then
                        p.pos, p.ang = p.lpBasePos, p.lpBaseAng
                    else
                        local gp, ga = LocalToWorld(p.lpBasePos, p.lpBaseAng, vector_origin, MODELE_VERS_GLIDE)
                        gp, ga = B.Transformer(c, u, gp, ga)
                        p.pos, p.ang = WorldToLocal(gp, ga, vector_origin, MODELE_VERS_GLIDE)
                    end
                end
            end
        end
    end
end)

---------------------------------------------------------------- câble, crochet, sangles
local crochet
local function dessinerCrochet(pos, versTreuil)
    if not IsValid(crochet) then
        crochet = ClientsideModel(CROCHET, RENDERGROUP_OPAQUE)
        if not IsValid(crochet) then return end
        crochet:SetNoDraw(true)
        crochet:SetModelScale(0.35, 0)
    end
    local ang = versTreuil:Angle()
    ang:RotateAroundAxis(ang:Right(), 90)
    crochet:SetPos(pos)
    crochet:SetAngles(ang)
    crochet:DrawModel()
end

-- point d'accroche : sous l'avant du véhicule
local function accroche(v)
    local mn, mx = v:OBBMins(), v:OBBMaxs()
    return v:LocalToWorld(Vector(mx.x - 6, 0, mn.z + 10))
end

local function sangles(v)
    local f, r, zb = B.Contacts(v)
    local y = v:OBBMaxs().y * 0.8
    render.SetMaterial(SANGLE)
    for _, x in ipairs({ f, r }) do
        for _, cote in ipairs({ y, -y }) do
            local a = v:LocalToWorld(Vector(x + 24, cote, zb + 1))
            local b = v:LocalToWorld(Vector(x + 9, cote, zb + 29))
            local c = v:LocalToWorld(Vector(x - 9, cote, zb + 29))
            local d = v:LocalToWorld(Vector(x - 24, cote, zb + 1))
            render.StartBeam(4)
            render.AddBeam(a, 2.4, 0, COUL_SANGLE)
            render.AddBeam(b, 2.4, 0.5, COUL_SANGLE)
            render.AddBeam(c, 2.4, 1, COUL_SANGLE)
            render.AddBeam(d, 2.4, 1.5, COUL_SANGLE)
            render.EndBeam()
        end
    end
end

hook.Add("PostDrawTranslucentRenderables", "LPDep.Treuil", function(_, ciel)
    if ciel then return end
    local oeil = EyePos()
    local max = P.Sangles ^ 2
    for _, cam in ipairs(depanneuses()) do
        if IsValid(cam) and cam:GetPos():DistToSqr(oeil) < max then
            local c = P.Depanneuses[cam:GetClass()]
            if cam:GetNW2Bool("LPTreuil") then
                local v = cam:GetNW2Entity("LPTreuilV")
                if IsValid(v) and c then
                    local a = cam:LocalToWorld((B.Transformer(c, B.U(cam), c.treuil, angle_zero)))
                    local b = accroche(v)
                    render.SetMaterial(CABLE)
                    render.DrawBeam(a, b, 1.4, 0, a:Distance(b) / 32, COUL_CABLE)
                    dessinerCrochet(b, a - b)
                end
            elseif cam:GetNW2Int("LPBasc", 0) == B.RANGE then
                local v = cam:GetNW2Entity("LPCharge")
                if IsValid(v) and v:GetParent() == cam then sangles(v) end
            end
        end
    end
end)

---------------------------------------------------------------- réglage en jeu (lp_depannage_bascule, serveur)
net.Receive("LPDep.Bascule", function()
    local classe = net.ReadString()
    local c = P.Depanneuses[classe]
    local vals = {}
    for _, k in ipairs({ "centre", "haut", "arriere", "avant", "glisse", "sol" }) do vals[k] = net.ReadFloat() end
    local pivot = net.ReadVector()
    if not c then return end
    for k, val in pairs(vals) do c[k] = val end
    c.pivot = pivot
    B.Oublier(c)
end)


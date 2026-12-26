-- oink.industries
-- lua source: addons/limule_kits/lua/entities/limkits_armory/cl_init.lua
include("shared.lua")

-- Armes du ratelier, par camp (DE, US) : voir cl_armes.lua.
local ARMES = include("cl_armes.lua") or {}

-- Au-dela, les armes ne sont plus dessinees (le ratelier, si). Les viewmodels n'ont qu'un LOD et ~135 os chacun :
-- ~156 000 sommets et ~1 080 os par ratelier, d'ou une distance courte.
local DIST_ARMES = 800 * 800
local DIST_TEXTE = 400 * 400
local DIST_FONDU = 200
--[[ Unites du monde par pixel 1080p de l'etiquette. Le titre (24 px) fait 4,2 u de haut et la boite 9,5 u, comme
     avant (police de 84 px a l'echelle 0,05). L'etiquette est dessinee par limkits/client/cl_etiquette.lua. ]]
local ECHELLE_TEXTE = 0.175

local cvHud = GetConVar("cl_drawhud")
local BLANC = Color(255, 255, 255) -- repli sans LimuleLib v3 : les deux lignes en police du jeu

function ENT:Initialize()
    self:SetRenderBounds(self.RenduMin, self.RenduMax)
end

-- Cree les armes une seule fois par entite (ClientsideModel jamais dessines seuls : SetNoDraw, dessin dans ENT:Draw).
function ENT:LimKitsCreerArmes()
    self.LimKitsArmes = {}
    self:SetRenderBounds(self.RenduMin, self.RenduMax)

    for _, e in ipairs(ARMES[self.Camp or "DE"] or {}) do
        -- Pas util.IsValidModel : cote client il repond faux tant que le serveur n'a pas precache le modele
        -- (le serveur le fait desormais dans init.lua, mais le fichier monte suffit pour un ClientsideModel).
        if not file.Exists(e.mdl, "GAME") then continue end

        local m = ClientsideModel(e.mdl, RENDERGROUP_OPAQUE)
        if not IsValid(m) then continue end
        if string.lower(m:GetModel() or "") ~= string.lower(e.mdl) then m:Remove() continue end

        m:SetNoDraw(true)
        m:DrawShadow(false)
        m:SetSkin(e.skin or 0)
        local bg = e.bg or ""
        for i = 1, #bg do
            m:SetBodygroup(i - 1, tonumber(string.sub(bg, i, i)) or 0)
        end

        local seq = m:LookupSequence("menu")
        if seq and seq >= 0 then m:ResetSequence(seq) end
        m:SetCycle(0)
        m:SetPlaybackRate(0)

        for _, b in ipairs(e.cache or {}) do
            local id = m:LookupBone(b)
            if id then m:ManipulateBoneScale(id, vector_origin) end
        end

        local mx = Matrix()
        mx:Scale(Vector(e.s, e.s, e.s))
        m:EnableMatrix("RenderMultiply", mx)

        self.LimKitsArmes[#self.LimKitsArmes + 1] = { m = m, pos = e.pos, ang = e.ang }
    end
end

function ENT:LimKitsSupprimerArmes()
    for _, a in ipairs(self.LimKitsArmes or {}) do
        if IsValid(a.m) then a.m:Remove() end
    end
    self.LimKitsArmes = nil
end

function ENT:OnRemove()
    self:LimKitsSupprimerArmes()
end

function ENT:LimKitsDessinerArmes()
    -- Aucune arme creee (pack pas encore monte au premier dessin) : on reessaie toutes les 10 s.
    if not self.LimKitsArmes or (#self.LimKitsArmes == 0 and (self.LimKitsEssai or 0) < RealTime()) then
        self:LimKitsCreerArmes()
        self.LimKitsEssai = RealTime() + 10
    end

    for _, a in ipairs(self.LimKitsArmes) do
        local m = a.m
        if IsValid(m) then
            m:SetPos(self:LocalToWorld(a.pos))
            m:SetAngles(self:LocalToWorldAngles(a.ang))
            m:SetupBones() -- mis en cache pour l'image : DrawModel ne le refait pas
            m:DrawModel()
        end
    end
end

function ENT:LimKitsDessinerTexte(distSqr)
    -- Affichage coupe par le joueur (cl_drawhud 0) : pas d'etiquette.
    cvHud = cvHud or GetConVar("cl_drawhud")
    if cvHud and not cvHud:GetBool() then return end

    local alpha = 255
    if distSqr > DIST_FONDU * DIST_FONDU then
        alpha = 255 * math.Clamp(math.Remap(math.sqrt(distSqr), DIST_FONDU, math.sqrt(DIST_TEXTE), 1, 0), 0, 1)
    end
    if alpha < 1 then return end

    -- Le ratelier fait 44,7 u : le panneau flotte juste au-dessus des armes.
    local bob = math.sin(CurTime() * 2) * 3
    local pos = self:GetPos() + Vector(0, 0, 70 + bob)
    local ang = Angle(0, EyeAngles().y - 90, 90)

    -- LimuleLib v3 prete : l'etiquette de limkits/client/cl_etiquette.lua, polices doublees a une echelle de pose
    -- deux fois plus petite (nette de pres). UI.S suit l'echelle de l'interface : la pose la compense, l'etiquette
    -- garde la meme taille dans le monde sur tous les ecrans.
    local UI = LimKits and LimKits.UIv3 and LimKits.UIv3()
    if UI and LimKits.DessinerEtiquette then
        local k = LimKits.ETIQUETTE_DOUBLE or 1
        cam.Start3D2D(pos, ang, ECHELLE_TEXTE / k / (UI.Scale or 1))
            LimKits.DessinerEtiquette(0, 0, alpha, k)
        cam.End3D2D()
        return
    end

    -- Sans la lib : le titre et l'action en police du jeu, sans boite.
    local touche = LimKits and LimKits.ToucheUtiliser and LimKits.ToucheUtiliser() or "E"
    BLANC.a = alpha
    cam.Start3D2D(pos, ang, 0.1)
        draw.SimpleText("Armurerie", "DermaLarge", 0, -18, BLANC, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("[" .. touche .. "] Accéder", "DermaLarge", 0, 18, BLANC, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    cam.End3D2D()
end

-- Passes de profondeur (lampe torche, SSAO) : les armes oui, le panneau non.
local PASSE_PROFONDEUR = bit.bor(STUDIO_SHADOWDEPTHTEXTURE or 0, STUDIO_SSAODEPTHTEXTURE or 0)

function ENT:Draw(flags)
    self:DrawModel(flags)

    local distSqr = EyePos():DistToSqr(self:GetPos())
    if distSqr > DIST_ARMES then return end

    self:LimKitsDessinerArmes()
end

--[[ L'etiquette en passe translucide : le texte 3D2D n'ecrit pas la profondeur, donc dessine en passe opaque il etait
     recouvert par tout ce qui venait apres (armoire, arbres), meme derriere lui. Ici, seul ce qui est devant le cache. ]]
function ENT:DrawTranslucent(flags)
    if bit.band(flags or 0, PASSE_PROFONDEUR) ~= 0 then return end

    local distSqr = EyePos():DistToSqr(self:GetPos())
    if distSqr <= DIST_TEXTE then
        self:LimKitsDessinerTexte(distSqr)
    end
end


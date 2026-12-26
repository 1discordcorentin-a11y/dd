-- oink.industries
-- lua source: addons/lbdh_capture/lua/entities/lbdh_capture_drapeau/cl_init.lua
include("shared.lua")

--[[ Motifs de l'étoffe : les textures déjà validées du pack « Content PR LBDH »
     (lbdh_capture/drapeau_us : 48 étoiles ; drapeau_axe : pavillon à croix de
     fer). Elles étaient découpées pour l'étoffe du drapeau de mg_ctf : la
     moitié gauche de l'image porte le drapeau couché. Une transformation de
     texture la redresse pour l'étoffe du drapeau animé, qui attend un drapeau
     2:1 retourné haut-bas. Sans le pack : étoffe unie à la couleur du camp. ]]

local C = LBDH_Capture

-- Ondulation : la séquence du modèle fait 301 images à 10 i/s, soit un tour
-- en 30 s ; c'est le rythme voulu par son auteur (0,45 tour/s secouait
-- l'étoffe comme en pleine tempête).
local VITESSE = 1 / 30.1    -- tours d'ondulation par seconde
local DESCENTE = 150        -- unités : l'étoffe d'un point neutre est à mi-mât

-- Sens de la transformation (convar de secours si l'étoffe sort à l'envers).
local cvSens = CreateClientConVar("lbdh_capture_drapeau_sens", "0", true, false, "Orientation du motif de l'étoffe (0 ou 1)")
local TRANSFORMS = {
    [0] = "center 0 0 scale 1 0.5 rotate 90 translate 0.5 0",
    [1] = "center 0 0 scale 1 0.5 rotate -90 translate 0 1",
}

local SOURCES = { [1] = "lbdh_capture/drapeau_us", [2] = "lbdh_capture/drapeau_axe" }
local UNIS = { [0] = "[0.86 0.84 0.78]", [1] = "[0.33 0.53 0.78]", [2] = "[0.77 0.27 0.27]" }

local motifs, unis, sensConstruit = {}, {}, nil

local function Sens() return cvSens:GetInt() == 1 and 1 or 0 end

local function Construire()
    sensConstruit = Sens()
    for camp = 0, 2 do
        unis[camp] = unis[camp] or CreateMaterial("lbdh_capture_etoffe_uni_" .. camp, "VertexLitGeneric", {
            ["$basetexture"] = "color/white",
            ["$color2"] = UNIS[camp],
            ["$model"] = "1",
        })
        local src = SOURCES[camp]
        if src and not Material(src):IsError() then
            motifs[camp] = CreateMaterial("lbdh_capture_etoffe_" .. camp .. "_" .. sensConstruit, "VertexLitGeneric", {
                ["$basetexture"] = src,
                ["$basetexturetransform"] = TRANSFORMS[sensConstruit],
                ["$model"] = "1",
            })
        else
            motifs[camp] = unis[camp]
        end
    end
end

-- Étoffe d'un camp, et une clé qui change quand il faut la reposer.
local function Etoffe(camp)
    if sensConstruit ~= Sens() then Construire() end
    local avecMotif = not (C and C.Reglage) or C.Reglage("Drapeaux")
    return avecMotif and motifs[camp] or unis[camp], camp * 4 + sensConstruit * 2 + (avecMotif and 1 or 0)
end

-- Appelé aussi quand le mât revient dans le champ du joueur : le moteur recrée
-- alors l'entité mais garde cette table, et le sous-matériau comme la position
-- d'os posés avant sont perdus. On oublie ce qui a été posé pour le reposer.
function ENT:Initialize()
    self.decalage = (self:EntIndex() * 0.137) % 1
    self.descente = nil
    self.etoffeAppliquee = nil
    self.descenteAppliquee = nil
end

-- L'étoffe du modèle porte par défaut la texture « error » de son pack : tant
-- que le motif n'est pas posé, le drapeau est en erreur. Il est donc posé dès
-- que possible (Think, même hors champ) et reposé si le modèle a changé.
function ENT:Etoffe()
    if self:GetModel() ~= self.Modele then return end
    local mat, cle = Etoffe(math.Clamp(self:GetCamp(), 0, 2))
    if not mat then return end
    if self.etoffeAppliquee == cle and self:GetSubMaterial(0) ~= "" then return end
    self:SetSubMaterial(0, "!" .. mat:GetName())
    self.etoffeAppliquee = cle
end

function ENT:Think()
    self:Etoffe()
    self:NextThink(CurTime() + 0.5)
    return true
end

-- L'étoffe glisse le long du mât : en haut quand le point est tenu, à mi-mât
-- quand il est neutre ; elle suit la barre pendant une prise.
function ENT:Descendre()
    local os = self.osEtoffe
    if os == nil then
        os = self:LookupBone("MAIN") or false
        self.osEtoffe = os
        self.osParent = os and self:GetBoneParent(os) or -1
    end
    if not os then return end
    local cible = (1 - math.Clamp(self:GetProgress(), 0, 100) / 100) * DESCENTE
    self.descente = Lerp(math.min(1, FrameTime() * 4), self.descente or cible, cible)
    if self.descenteAppliquee and math.abs(self.descenteAppliquee - self.descente) < 0.5 then return end
    local m = self.osParent >= 0 and self:GetBoneMatrix(self.osParent)
    if not m then return end
    local dir = WorldToLocal(self:GetUp() * -self.descente, angle_zero, vector_origin, m:GetAngles())
    self:ManipulateBonePosition(os, dir)
    self.descenteAppliquee = self.descente
end

-- Tout ce qui est sous le haut du socle est coupé : seul le mât sort du sol
-- (ou du toit), l'origine étant enfoncée (voir shared.lua).
function ENT:Draw(flags)
    self:SetCycle((CurTime() * VITESSE + self.decalage) % 1)
    self:Etoffe()
    self:Descendre()
    local up = self:GetUp()
    local clip = render.EnableClipping(true)
    render.PushCustomClipPlane(up, up:Dot(self:GetPos() + up * self.HautSocle))
    self:DrawModel(flags)
    render.PopCustomClipPlane()
    render.EnableClipping(clip)
end


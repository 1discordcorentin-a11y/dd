-- oink.industries
-- lua source: addons/lbdh_entrainements/lua/entities/lbdh_entr_reco_cachee/cl_init.lua
include("shared.lua")

-- Dessin : l'élève qui fait le repérage la voit normalement ; les autres ne la voient pas. Le staff (perm
-- lbdh_entr.placer) la voit en transparence avec le pistolet physique ou l'outil, ou en plein quand « Montrer »
-- a été demandé au poste, avec une étiquette (modèle). Le droit du staff est relu une fois par seconde.
-- Les jumelles Scout de Military Stuff écrivent « Target: <Localize(classe)> » sur l'entité visée : la classe se
-- traduit ici par le même « None » que le vide, pour qu'elles ne désignent pas la cible (elles restent refusées au
-- repérage). Le serveur ne transmet de toute façon la cible qu'au staff et à l'élève (Reco.MajTransmission).
language.Add("lbdh_entr_reco_cachee", "None")

local voirStaff, prochainTest = false, 0
local OUTILS = { weapon_physgun = true, gmod_tool = true }

local function staffVoit()
    local t = CurTime()
    if t < prochainTest then return voirStaff end
    prochainTest = t + 1
    voirStaff = false
    local E = LBDH_ENTR
    local lp = LocalPlayer()
    if not (E and E.A and IsValid(lp)) then return false end
    if not E.A.Perm.Has(lp, "placer") then return false end
    local wep = lp:GetActiveWeapon()
    voirStaff = IsValid(wep) and OUTILS[wep:GetClass()] == true
    return voirStaff
end

function ENT:Initialize()
    self:DrawShadow(false)   -- une ombre trahirait la cible chez les autres joueurs
end

local function montre(self) return self:GetNW2Float("Montrer", 0) > CurTime() end

local function staffMontre(self)
    if not montre(self) then return false end
    local E = LBDH_ENTR
    local lp = LocalPlayer()
    return E and E.A and IsValid(lp) and E.A.Perm.Has(lp, "placer")
end

function ENT:Draw()
    local eleve = self:GetNW2Entity("Eleve")
    if IsValid(eleve) and eleve == LocalPlayer() then
        self:DrawModel()
        return
    end
    if staffMontre(self) then
        self:DrawModel()
    elseif staffVoit() then
        render.SetBlend(0.45)
        self:DrawModel()
        render.SetBlend(1)
    end
end

function ENT:DrawTranslucent()
    if not (staffVoit() or staffMontre(self)) then return end
    local E = LBDH_ENTR
    local K, R = E and E.UI, E and E.Reco
    local UI = Limule and Limule.UI
    if not (K and K.Font and R and UI and UI.RoundRect) then return end
    local lp = LocalPlayer()
    local pos = self:GetPos() + Vector(0, 0, self:OBBMaxs().z + 10)
    local d = lp:EyePos():Distance(pos)
    if d > 6000 then return end
    local C = UI.Colors
    local texte = K.T(R.ModeleCachee(self:GetNW2Int("Modele", 1)).nom)
    local f = K.Font(24, 600)
    surface.SetFont(f)
    local tw, th = surface.GetTextSize(texte)
    local w, h = tw + 36, th + 18
    local echelle = math.Clamp(d / 6000, 0.08, 0.6)
    cam.Start3D2D(pos, Angle(0, (lp:EyePos() - pos):Angle().y + 90, 90), echelle)
        cam.IgnoreZ(true)
        UI.Pill(-w / 2, -h, w, h, UI.Alpha(C.Bg, 230))
        draw.SimpleText(texte, f, 0, -h / 2, C.Accent, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        cam.IgnoreZ(false)
    cam.End3D2D()
end


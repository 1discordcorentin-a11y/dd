-- oink.industries
-- lua source: addons/arc9_lbdh/lua/arc9/common/attachments_bulk/doi_optics_gb.lua
local ATT = {}

ATT.PrintName = [[7x Scope]]
ATT.CompactName = "7x"
ATT.Description = [[Magnified optic for the Enfield rifle.]]
ATT.Icon = Material("entities/arc9_att_doi_optic_k98_7x.png", "mips smooth")

ATT.SortOrder = 0

ATT.Category = "doi_optic_enfield"

ATT.Model = "models/weapons/arc9_doi/atts/a_optic_enfield_7x.mdl"
ATT.ModelOffset = Vector(0, 0, 0)

ATT.Sights = {
    {
        Pos = Vector(0, 6, -0.394175 * 1.3),
        Ang = Angle(0, 0, 0),
        Magnification = 1.1,
        ViewModelFOV = 40
    }
}

ATT.RTScope = true
ATT.RTScopeSubmatIndex = 1
ATT.RTScopeFOV = 4
ATT.RTScopeReticle = Material("models/weapons/arc9_doi/optics/enfield_crosshair")
ATT.RTScopeColorable = false
ATT.RTScopeShadowIntensity = 10

ATT.ScopeScreenRatio = 0.34

ATT.AimDownSightsTimeMult = 1.2

ARC9.LoadAttachment(ATT, "doi_optic_enfield_7x")

ATT = {}

ATT.PrintName = [[4x Scope]]
ATT.CompactName = "4x"
ATT.Description = [[Magnified optic for the Enfield rifle.]]
ATT.Icon = Material("entities/arc9_att_doi_optic_zf4.png", "mips smooth")

ATT.SortOrder = 0

ATT.Category = "doi_optic_enfield"

ATT.Model = "models/weapons/arc9_doi/atts/a_optic_enfield.mdl"
ATT.ModelOffset = Vector(0, 0, 0)

ATT.Sights = {
    {
        Pos = Vector(0, 7, -0.7299) * 1.3,
        Ang = Angle(0, 0, 0),
        Magnification = 1.1,
        ViewModelFOV = 40,
    }
}

ATT.RTScope = true
ATT.RTScopeSubmatIndex = 1
ATT.RTScopeFOV = 8
ATT.RTScopeReticle = Material("models/weapons/arc9_doi/optics/enfield_crosshair")
ATT.RTScopeColorable = false
ATT.RTScopeShadowIntensity = 7.5

ATT.ScopeScreenRatio = 0.5

ATT.AimDownSightsTimeMult = 1.1

ARC9.LoadAttachment(ATT, "doi_optic_enfield_4x")

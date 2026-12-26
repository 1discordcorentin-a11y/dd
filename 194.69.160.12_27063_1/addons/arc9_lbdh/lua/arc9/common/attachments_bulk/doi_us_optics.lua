-- oink.industries
-- lua source: addons/arc9_lbdh/lua/arc9/common/attachments_bulk/doi_us_optics.lua
local ATT = {}

ATT.PrintName = [[4x Scope]]
ATT.CompactName = "4x"
ATT.Description = [[Magnified optic for the M1 Garand.]]
ATT.Icon = Material("entities/arc9_att_doi_optic_zf4.png", "mips smooth")

ATT.SortOrder = 0

ATT.Category = {"doi_optic_garand"}

ATT.Model = "models/weapons/arc9_doi/atts/a_optic_garand.mdl"
ATT.ModelOffset = Vector(0, 0, 0)

ATT.Sights = {
    {
        Pos = Vector(1.39, 5, -0.75),
        Ang = Angle(0, 0, 0),
        Magnification = 1.1,
        ViewModelFOV = 40,
    }
}

ATT.RTScope = true
ATT.RTScopeSubmatIndex = 2
ATT.RTScopeFOV = 8
ATT.RTScopeReticle = Material("models/weapons/arc9_doi/optics/weaver_crosshair")
ATT.RTScopeColorable = false
ATT.RTScopeShadowIntensity = 7.5

ATT.ScopeScreenRatio = 0.5

ATT.AimDownSightsTimeMult = 1.1

ARC9.LoadAttachment(ATT, "doi_optic_garand")

ATT = {}

ATT.PrintName = [[4x Scope]]
ATT.CompactName = "4x"
ATT.Description = [[Magnified optic for the Springfield.]]
ATT.Icon = Material("entities/arc9_att_doi_optic_zf4.png", "mips smooth")

ATT.SortOrder = 0

ATT.Category = {"doi_optic_springfield_4x"}

ATT.Model = "models/weapons/arc9_doi/atts/a_optic_springfield.mdl"
ATT.ModelOffset = Vector(0, 0, 0)

ATT.Sights = {
    {
        Pos = Vector(-0.05 * 1.3, 7.5, -0.36 * 1.3),
        Ang = Angle(0, 0, 0),
        Magnification = 1.1,
        ViewModelFOV = 40,
    }
}

ATT.RTScope = true
ATT.RTScopeSubmatIndex = 3
ATT.RTScopeFOV = 8
ATT.RTScopeReticle = Material("models/weapons/arc9_doi/optics/weaver_crosshair")
ATT.RTScopeColorable = false
ATT.RTScopeShadowIntensity = 7.5

ATT.ScopeScreenRatio = 0.5

ATT.AimDownSightsTimeMult = 1.1

ARC9.LoadAttachment(ATT, "doi_optic_springfield_4x")

ATT = {}

ATT.PrintName = [[7x Scope]]
ATT.CompactName = "7x"
ATT.Description = [[Magnified optic for the Springfield.]]
ATT.Icon = Material("entities/arc9_att_doi_optic_k98_7x.png", "mips smooth")

ATT.SortOrder = 0

ATT.Category = {"doi_optic_springfield"}

ATT.Model = "models/weapons/arc9_doi/atts/a_optic_springfield_7x.mdl"
ATT.ModelOffset = Vector(0, 0, 0)

ATT.Sights = {
    {
        Pos = Vector(-0.066554 * 1.3, 6, -0.418889 * 1.3),
        Ang = Angle(0, 0, 0),
        Magnification = 1.1,
        ViewModelFOV = 40,
    }
}

ATT.RTScope = true
ATT.RTScopeSubmatIndex = 3
ATT.RTScopeFOV = 4
ATT.RTScopeReticle = Material("models/weapons/arc9_doi/optics/weaver_crosshair")
ATT.RTScopeColorable = false
ATT.RTScopeShadowIntensity = 10

ATT.ScopeScreenRatio = 0.5

ATT.AimDownSightsTimeMult = 1.2

ARC9.LoadAttachment(ATT, "doi_optic_springfield")

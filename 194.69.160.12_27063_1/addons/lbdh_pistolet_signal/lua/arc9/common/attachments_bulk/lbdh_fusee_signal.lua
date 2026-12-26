-- oink.industries
-- lua source: addons/lbdh_pistolet_signal/lua/arc9/common/attachments_bulk/lbdh_fusee_signal.lua
--[[ LBDH - Couleur des fusées des pistolets de signalisation (19/12).

     Emplacement « FUSÉE » du menu de customisation d'ARC9 (lbdh_signal_base.lua,
     SWEP.Attachments) : une cartouche par couleur. L'accessoire ne fait que
     poser LBDHFusee (index dans LBDH_Signal.Couleurs, lu au tir par
     SWEP:CouleurFusee). Chargé par le chargeur d'ARC9 (arc9/shared/sh_atts.lua),
     qui lit arc9/common/attachments_bulk de tous les addons. Icônes :
     materials/entities/lbdh_fusee_*.png de cet addon (FastDL). ]]

local FUSEES = {
    { "lbdh_fusee_rouge",   "Fusée rouge",   "ROUGE",   1 },
    { "lbdh_fusee_verte",   "Fusée verte",   "VERTE",   2 },
    { "lbdh_fusee_blanche", "Fusée blanche", "BLANCHE", 3 },
}

for i, f in ipairs(FUSEES) do
    local ATT = {}
    ATT.PrintName = f[2]
    ATT.CompactName = f[3]
    ATT.Description = [[Cartouche chargée dans le pistolet de signalisation. Le sens de chaque couleur se décide en RP.]]
    ATT.Icon = Material("entities/" .. f[1] .. ".png", "mips smooth")
    ATT.SortOrder = i
    ATT.Category = "lbdh_fusee_signal"
    ATT.Free = true
    ATT.LBDHFusee = f[4]
    ARC9.LoadAttachment(ATT, f[1])
end


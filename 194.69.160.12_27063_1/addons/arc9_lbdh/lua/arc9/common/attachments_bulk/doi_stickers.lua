-- oink.industries
-- lua source: addons/arc9_lbdh/lua/arc9/common/attachments_bulk/doi_stickers.lua
local ATT = {}

ATT.PrintName = [[Eisernes Kreuz]]
ATT.CompactName = "E.K."
ATT.Description = [[Deutschland uber Alles.
Design by New World Interactive.

Sticker included in Day of Infamy - Axis Weapons.]]
ATT.Icon = Material("stickers/doi_axis")

ATT.SortOrder = 0
ATT.Free = true

ATT.Category = "stickers"
ATT.Folder = "Day of Infamy"

ATT.StickerMaterial = "stickers/doi_axis"

ARC9.LoadAttachment(ATT, "sticker_doi_axis")


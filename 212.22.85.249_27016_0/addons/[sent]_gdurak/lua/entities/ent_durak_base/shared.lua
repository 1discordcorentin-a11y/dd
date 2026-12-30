-- oink.industries
-- lua source: addons/[sent]_gdurak/lua/entities/ent_durak_base/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.WantsTranslucency = true

ENT.PrintName = "Durak Table (base)"
ENT.Author = "Durak"
ENT.Category = "Durak"
ENT.Spawnable = false
ENT.AdminSpawnable = false

ENT.Model = "models/props/de_tides/restaurant_table.mdl"
ENT.PhysgunDisabled = true

ENT.CardW = 5
ENT.CardH = 7
ENT.Step = 0.05
ENT.Lift = 2
ENT.DeckYawOffset = 45
ENT.DeckDist = 24
ENT.TrumpDist = 16
ENT.TrumpLift = 0.5
ENT.HandDist = 22
ENT.DealInterval = 0.12
ENT.FlightDur = 0.35
ENT.FlightArc = 14
ENT.ThrowDur = 0.28
ENT.ThrowArc = 10
ENT.TakeDur = 0.35
ENT.TakeArc = 14
ENT.DiscardYawOffset = -135
ENT.DiscardDist = 22
ENT.BitoDur = 0.5
ENT.BitoStackFrac = 0.4
ENT.BitoJitter = 2.5

ENT.RowStep = ENT.CardH + 3
ENT.RowShift = 4
ENT.RowShiftDur = 0.25

durak.TurnTime = 20
durak.ThrowWindowTime = 12
durak.RoundEndDelay = 6
durak.PostTakeWindowTime = 6

-- I spent 20 days making this addon

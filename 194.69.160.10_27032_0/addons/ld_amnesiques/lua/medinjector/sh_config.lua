-- oink.industries
-- lua source: addons/ld_amnesiques/lua/medinjector/sh_config.lua
--[[---------------------------------------------------------------------------
    medinjector — Configuration

    Everything that can be tuned without touching the rest of the code.
-----------------------------------------------------------------------------]]

MedInjector = MedInjector or {}
MedInjector.Config = MedInjector.Config or {}

local C = MedInjector.Config

---------------------------------------------------------------------------
-- Model
---------------------------------------------------------------------------

C.ModelFull   = "models/e7/gmod/renderhub/items/syringe/syringe_blood.mdl"
C.ModelEmpty  = "models/e7/gmod/renderhub/items/syringe/syringe_open.mdl"
C.ModelCapped = "models/e7/gmod/renderhub/items/syringe/syringe_close.mdl"

-- Bones animated during the injection.
C.BonePlunger = "syringe_plunger"
C.BoneLiquid  = "syringe_liquid"

---------------------------------------------------------------------------
-- Injection
---------------------------------------------------------------------------

-- Duration of the injection animation (plunger being pushed down).
C.InjectTime = 1.2

-- Range, in source units, to inject another player.
C.InjectRange = 64

-- Minimum delay between two injections.
C.Cooldown = 1.5

-- Can a player inject themselves? (right click)
C.AllowSelfInject = true

-- Groups allowed to use the hostile substances.
-- Empty table = no restriction.
C.RestrictedGroups = {}

---------------------------------------------------------------------------
-- Durations
--
-- PERMANENT: the effect never stops on its own. Only the antidote, death
-- or a respawn will end it.
---------------------------------------------------------------------------

PERMANENT = -1

C.Durations = {
    antidote    = 0,
    adrenal     = 24,
    hallucino   = 30,
    vertigo     = 22,
    blind       = 10,
    confusion   = 15,
    photophobia = 25,
    tinnitus    = 25,
    amnesia     = 40,
    sedative    = 18,
    paralytic   = 12,
    convulsion  = 16,
    neurotoxin  = 20,
    caustic     = 10,
    hemorrhage  = 24,
    lethal      = 5,
}

-- Bounds of the scroll-wheel setting, in the menu.
C.DurationMin  = 5
C.DurationMax  = 120
C.DurationStep = 5

-- Ramp-up time before a PERMANENT effect reaches its full intensity.
C.PermanentRamp = 3

---------------------------------------------------------------------------
-- Per-substance settings
---------------------------------------------------------------------------

-- Adrenaline: health points restored per second, and shake (0 = none).
C.AdrenalHeal  = 4
C.AdrenalShake = 0

-- Sedative: delay before falling fully asleep. Past this point, the eyes are
-- closed for good and the player no longer fights it.
C.SedativeSleepAfter = 8

-- Paralytic: delay before total immobilisation.
C.ParalyticFreezeAfter = 5

-- Convulsions: average interval between two spasms, chance to drop the
-- weapon, and damage dealt by a violent spasm.
C.ConvulsionInterval    = 1.4
C.ConvulsionDropChance  = 0.35
C.ConvulsionHurtChance  = 0.40
C.ConvulsionDamage      = 3

-- Damage per second of the offensive substances.
C.NeurotoxinDamage = 2
C.CausticDamage    = 10

-- Anticoagulant: starting damage, worsening step (seconds), cap, and
-- multiplier applied to ALL damage taken during the effect.
C.HemorrhageDamage     = 1
C.HemorrhageRamp       = 4
C.HemorrhageMax        = 8
C.HemorrhageDamageMult = 2.0

-- Vertigo: amplitude of the staggering. 0 = disabled.
C.VertigoDrift = 1.0

-- Tinnitus: sound processing applied to the player, and continuous ringing.
C.TinnitusDSP    = 31
C.TinnitusSound  = "ambient/energy/force_field_loop1.wav"
C.TinnitusPitch  = 240
C.TinnitusVolume = 0.28

---------------------------------------------------------------------------
-- Sounds and interface
---------------------------------------------------------------------------

C.SoundInject = "items/medshot4.wav"
C.SoundSelect = "buttons/button15.wav"
C.SoundDeny   = "buttons/button10.wav"

C.UI = {
    bg        = Color(9, 9, 11, 245),
    panel     = Color(24, 24, 27, 255),
    panelHov  = Color(39, 39, 42, 255),
    border    = Color(39, 39, 42, 255),
    text      = Color(250, 250, 250),
    textMuted = Color(161, 161, 170),
}


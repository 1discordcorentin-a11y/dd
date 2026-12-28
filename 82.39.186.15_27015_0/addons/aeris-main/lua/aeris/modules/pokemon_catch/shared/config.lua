-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/pokemon_catch/shared/config.lua
Aeris.PokemonCatch.Config = {
    ThrowRange = 1000,
    ThrowSpeed = 400,
    ThrowDurationMin = 0.55,
    ThrowDurationMax = 1.2,
    ArcHeightMin = 55,
    ArcHeightMax = 190,
    ArcHeightScale = 0.34,
    BounceHeight = 16,
    BounceDuration = 0.2,
    SpinSpeed = 540,
    Cooldown = 1.0,
    Lifetime = 5,
    ThrowDelay = 0.4,
    ThrowAnimation = "za_ball_aimthrow",
    ThrowAnimationRate = 0.75,
    CaptureHitRadius = 24,
    CaptureWobbleCount = 3,
    CaptureWobbleDuration = 0.45,
    CaptureWobblePause = 0.65,
    CaptureWobbleEndDelay = 0.6,
    CaptureResultDuration = 1.4,
    CaptureResponseTime = 10,
    CaptureRefusalCooldown = 120,
    CaptureEscapeCooldown = 15,
    CaptureLowHealthBonus = 0.25,
    CaptureWobbleAngle = 18,
    CaptureShrinkScale = 0.01,
    CaptureShrinkDuration = 0.7,
    CaptureDropDuration = 0.45,
    CaptureDropMinHeight = 8,
    DefaultCaptureRate = 0.5,
    TeamMaxSlots = 5,

    HeldItemBoost = 1.2,
    HeldItemTypeAliases = {
        combat = "fight",
        electric = "electrik",
        flying = "air",
        grass = "plant",
        normal = "neutral",
    },
    VipTeamSlot = 5,

    TrainerRanks = {
        { id = "classic",     name = "Dresseur",               minLevel = 1,  slots = 1 },
        { id = "experienced", name = "Dresseur expérimenté",   minLevel = 15, slots = 2 },
    },

    DiplomaTeamSlots = {
        [3] = true,
        [4] = true,
    },

    FaintFadeDuration = 1.5,
    DamageFlashDuration = 0.35,

    PokemonCenters = {
        Vector(-8300, -2190, -8013),
        Vector(0, 8910, -7663),
        Vector(8300, -3490, -7713),
        Vector(8000, -3190, -2669),
        Vector(-2600, 6510, -2519),
        Vector(-8300, -2590, -2889),
    },
}

local config = Aeris.PokemonCatch.Config
config.PokemonCenters = AerisArenes.ForMap(config.PokemonCenters, "Centers")

Aeris.PokemonCatch.CaptureResult = {
    Failed = 1,
    Caught = 2,
}

Aeris.PokemonCatch.Deploy = {
    HandModel = "models/aeris/props/pokeball/pokeball.mdl",
    HandAttachment = "anim_attachment_RH",

    ReleaseAnimations = {
        standing = "za_ball_throw",
        crouched = "za_ball_cthrow",
        combat = "za_btl_throw",
    },
    ReleaseDelay = 0.22,

    RecallAnimations = {
        standing = "za_ball_return",
        combat = "za_btl_return",
    },
    RecallAnimationRate = 1.6,
    RecallShrinkDuration = 0.5,
    RecallShrinkScale = 0.05,

    ReleaseGrowDuration = 0.55,
    ReleaseThrowDistance = 140,

    BusyTime = 1.6,

    ChaseDistance = 130,
    ChaseHeight = 25,

    LaserParticle = "[10]_light_laser",
    BurstParticle = "[10]_garp_bakuhatsu",

    RecallDistance = 2500,
}

Aeris.PokemonCatch.Sounds = {
    throw = "aeris/ui/pokeball/throw.wav",
    animation = "aeris/ui/pokeball/animation.mp3",
    caught = "aeris/ui/pokeball/caught.mp3",
    clac = "aeris/ui/pokeball/clac.mp3",
    out = "aeris/ui/pokeball/out.mp3",
}


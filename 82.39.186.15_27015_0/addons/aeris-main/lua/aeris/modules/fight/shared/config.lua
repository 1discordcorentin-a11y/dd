-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/config.lua
Aeris.Fight.Config = Aeris.Fight.Config or {}

Aeris.Fight.Config.ProjectileTick = 0.015
Aeris.Fight.Config.MaxSlots = 4

Aeris.Fight.Config.BindSlots = {
    "aeris_attack_first",
    "aeris_attack_second",
    "aeris_attack_third",
    "aeris_attack_fourth",
    "aeris_attack_basic",
}

Aeris.Fight.Config.FallDamage = {
    MinSpeed = 1000,
    FatalSpeed = 1800,
}

Aeris.Fight.Config.Fly = {
    Type = "air",
    CruiseSpeed = 450,
    BoostSpeed = 680,
    BackRatio = 0.6,
    DiveBonus = 0.25,
    VerticalSpeed = 300,
    Accel = 1400,
    Brake = 1500,
    TakeoffSpeed = 450,
    LevelPitch = 12,
    GroundSearch = 300,
    Clearance = 30,
    LandSpeed = 110,
    LandStiffness = 3,
    HoverStiffness = 8,
    FovBonus = 10,
    MaxStamina = 100,
    StaminaDrain = 10,
    StaminaRegen = 15,
    StaminaRecover = 30,
    StaminaWarning = 3,
    Effects = {
        Distance = 3000,
        Color = Color(235, 245, 255),
        TrailStart = 300,
        TrailFull = 680,
        TrailTime = 0.75,
        TrailAlpha = 255,
        SkimSpeed = 300,
        SkimHeight = 120,
        CameraPull = 0.15,
        CameraBank = 0.25,
        DiveStart = 320,
        DiveFull = 750,
        DiveFov = 8,
        DiveShake = 1.6,
    },
    ExtraPokemons = {
        pyrax = true, archeduc = true, motisma = true, metang = true, metalosse = true,
        bombydou = true, beldeneige = true, fantyrm = true, lanssorien = true, pomdrapi = true,
        carchacrok = true, trioxhydre = true, magneti = true, magneton = true, magnezone = true,
        fluvetin = true, rubombelle = true, aeromite = true, papinox = true, muciole = true,
        lumivole = true, dardargnan = true, munja = true, vibraninf = true, libegon = true,
        lucanon = true, astronelle = true, berasca = true, lancargot = true, smogo = true,
        smogogo = true, fantominus = true, spectrum = true, feuforeve = true, magireve = true,
        polichombr = true, skelenox = true, noctunoir = true, momartik = true, oniglali = true,
        tutafeh = true, melancolux = true, lugulabre = true, brocelome = true, monorpale = true,
        dimocles = true, exagide = true, theffroi = true, polthegeist = true, pitrouille = true,
        poltchageist = true, dispareptil = true, sinistrail = true, porygon = true, porygon2 = true,
        porygonz = true, terhal = true, archeomire = true, archeodong = true, tic = true,
        clic = true, cliticlic = true, trousselin = true, seleroc = true, solaroc = true,
        balbuto = true, kaorine = true, eoko = true, korillon = true, munna = true, mushana = true,
        nucleos = true, meios = true, symbios = true, lewsor = true, neitram = true, sorbebe = true,
        sorboul = true, sorbouboul = true, hexagel = true, anchwatt = true, lamperoie = true,
        ohmassacre = true, tetampoule = true, regieleki = true, vortente = true, strassie = true,
        germeclat = true, floreclat = true, flabebe = true, floette = true, florges = true,
        doudouvet = true, farfaduvet = true, guerilande = true, draieul = true, mew = true,
        celebi = true, latias = true, latios = true, jirachi = true, deoxys = true, crehelf = true,
        crefollet = true, crefadet = true, palkia = true, darkrai = true, cresselia = true,
        reshiram = true, zekrom = true, diancie = true, hoopa = true, lunala = true, zeroid = true,
        katagami = true, vemini = true, mandrillon = true, ethernatos = true, sylveroy = true,
        yuyu = true, rugitlune = true, cosmog = true, cosmovum = true,
    },
    JumpAnims = {
        aeropteryx = true, archeduc = true, arkeapti = true, bazoucan = true,
        braisillon = true, brindibou = true, brutalibre = true, cadoizo = true,
        canarticho = true, couaneton = true, dodrio = true, doduo = true,
        effleche = true, natu = true, picassaut = true, piclairon = true,
        tapatoes = true, vostourno = true,
    },
    SwimAnims = {
        emolga = true, furaiglon = true, hoothoot = true, lakmecygne = true,
        minisange = true, nigosier = true, poichigeon = true, reshiram = true, zekrom = true, deoxys = true, mew = true,
    },
    HoverAnims = {
        dracaufeu = true, crehelf = true, crefollet = true, crefadet = true,
    },
}

Aeris.Fight.Config.WaterTypeSpeedMultiplier = 1.2

Aeris.Fight.Config.StunImmunity = 1.5

Aeris.Fight.Config.SpellDamageMultiplier = 0.9

Aeris.Fight.Config.Lock = {
    Range = 1200,
    KeepRange = 1500,
    HiddenTime = 1.5,
    CheckInterval = 0.2,
    RequestDelay = 0.15,
    MaxCandidates = 4,
    Cone = 14,
    CameraDeadZone = 4,
    CameraSpeed = 6,
    CameraMaxTurn = 260,
    CameraMouseRatio = 0.2,
    CameraMouseDelay = 0.4,
    CameraMinDistance = 70,
}

Aeris.Fight.Config.Dodge = {
    ID = "dodge",
    BindID = "aeris_dodge",
    Name = "Esquive",
    Icon = "aeris/attacks/air/air2.png",
    Window = 0.25,
    DashTime = 0.25,
    Speed = 900,
    EndSpeed = 250,
    Recovery = 0.6,
    Cooldown = 5,
    PerfectCooldown = 2.5,
    PerfectVulnerable = 2,
    LatencyGrace = 0.15,
}

Aeris.Fight.Config.BasicAttack = {
    Slot = 5,
    ID = "basic_attack",
    Name = "Attaque de base",
    Icon = "aeris/weaponselector/fight.png",
    Sequence = "attack_FIST",
    Damage = {min = 6, max = 12},
    Cooldown = 0.8,
    HitDelay = 0.25,
    SwingTime = 0.9,
    Range = 110,
    Angle = 60,
    NoAnimation = {
        barloche = true, blindalys = true, ceribou = true, chenipan = true,
        coquiperl = true, exagide = true, fantominus = true, funecire = true,
        grainipiot = true, lewsor = true, melo = true, metamorph = true,
        mushana = true, rozbouton = true, sorbebe = true, stalgamin = true,
        tritonde = true, tutafeh = true, ymphect = true, zygarde = true,
    },
}


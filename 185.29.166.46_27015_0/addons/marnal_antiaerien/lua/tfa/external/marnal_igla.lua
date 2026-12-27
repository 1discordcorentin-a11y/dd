-- oink.industries
-- lua source: addons/marnal_antiaerien/lua/tfa/external/marnal_igla.lua
-- Munitions, sons et apparence du missile de l'Igla. Chargé par TFA des deux côtés, avant les armes.
-- Modèles et sons : page Workshop 2825913636 (Krazy), utilisés tels quels et jamais recopiés dans nos pages.
MarnalIgla = MarnalIgla or {}

game.AddAmmoType({name = "marnal_igla", dmgtype = DMG_BLAST, maxcarry = 1})
if CLIENT then language.Add("marnal_igla_ammo", "Missiles antiaériens") end

-- Le code de cette page appelle sound.Add(soundData) sans définir soundData : cinq erreurs Lua au démarrage, et une chez
-- chaque joueur. Un son muet les évite. Ce fichier passe avant les armes et les entités.
soundData = soundData or {name = "MarnalIgla.Muet", channel = CHAN_AUTO, volume = 0, level = 0, pitch = 100, sound = "common/null.wav"}

MarnalIgla.Sounds = file.Exists("sound/igla/motor_fire.wav", "GAME")
if MarnalIgla.Sounds then
    TFA.AddFireSound("MarnalIgla.Tir", "igla/motor_fire.wav", true)
    -- Noms appelés par les animations du modèle : ne pas les changer.
    for name, path in pairs({
        ["Igla.Draw"] = "draw", ["Igla.Holster"] = "holster", ["Igla.ready"] = "retract", ["Igla.clank"] = "clank",
        ["Igla.click"] = "click", ["Igla.insert"] = "insert", ["Igla.insert_2"] = "second_insert",
        ["Igla.slide"] = "slide", ["Igla.return"] = "return",
    }) do
        TFA.AddWeaponSound(name, "igla/" .. path .. ".wav")
    end
end

if SERVER then
    -- L'entité garde son modèle, donc ses collisions : seul le dessin change chez les joueurs.
    -- Emplacement 3 : lvs_missile ne se sert que du 0.
    function MarnalIgla.Dress(missile)
        missile:SetDTBool(3, true)
    end
    return
end

local MODEL = "models/krazy/missiles/igla_missile.mdl"
-- Le modèle pointe vers -Y et son axe passe 5,1 unités au-dessus de l'origine.
-- Avancé pour que les flammes de LVS sortent derrière les ailettes.
local OFFSET, TURN = Vector(24, 0, -5.1), Angle(0, 90, 0)
local shape

local function draw(missile, flags)
    if not missile:GetDTBool(3) then return missile:Draw(flags) end
    if not missile:GetActive() then return end
    -- Un seul modèle partagé, déplacé pour chaque missile visible.
    if not IsValid(shape) then
        shape = ClientsideModel(MODEL, RENDERGROUP_OPAQUE)
        if not IsValid(shape) then return missile:Draw(flags) end
        shape:SetNoDraw(true)
    end
    local pos, ang = LocalToWorld(OFFSET, TURN, missile:GetPos(), missile:GetAngles())
    shape:SetPos(pos)
    shape:SetAngles(ang)
    shape:SetupBones()
    shape:DrawModel()
end

local available = file.Exists(MODEL, "GAME")
hook.Add("OnEntityCreated", "MarnalIgla.Missile", function(ent)
    if available and ent:GetClass() == "lvs_missile" then ent.RenderOverride = draw end
end)


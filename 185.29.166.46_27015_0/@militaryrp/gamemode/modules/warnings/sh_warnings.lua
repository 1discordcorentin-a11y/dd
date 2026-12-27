-- oink.industries
-- lua source: @militaryrp/gamemode/modules/warnings/sh_warnings.lua
ParadoxMRP.Warnings = ParadoxMRP.Warnings or {}

local Warnings = ParadoxMRP.Warnings

Warnings.Config = {
decayHours = 168,
presets = {
"Freekill / RDM",
"NoRP / FailRP",
"HRP Vocal",
"Insultes / Comportement toxique",
"FreeArrest / Abus détention",
"NLR non respecté",
"Non-respect des ordres hiérarchiques",
},
thresholds = {
[3] = { action = "kick", reason = "Seuil atteint : 3 avertissements actifs" },
[5] = { action = "kick", reason = "Seuil atteint : 5 avertissements actifs" },
[7] = { action = "ban", minutes = 0, reason = "Seuil atteint : 7 avertissements actifs" },
},
}


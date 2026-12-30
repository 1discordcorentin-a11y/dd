-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/entities/jutsu_uchiha_susano_complet/shared.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Susanoo Complet"
ENT.Model = "models/slayn/arkaia/arkaia_susanoononparfait/arkaia_susanoononparfait.mdl"

util.PrecacheModel(ENT.Model)

-- Modèles du Susano Complet unifié, un par pupille Mangekyou.
local SUSANO_MS_MODELS = {
    "models/slayn/arkaia/arkaia_uchiha_susanoo_itachi_evolved/arkaia_uchiha_susanoo_itachi_evolved.mdl",
    "models/slayn/arkaia/arkaia_uchiha_susanoo_sasuke/arkaia_uchiha_susanoo_sasuke.mdl",
    "models/slayn/arkaia/arkaia_uchiha_susanoo_shisui/arkaia_uchiha_susanoo_shisui.mdl",
    "models/slayn/arkaia/arkaia_uchiha_susanoo_madara/arkaia_uchiha_susanoo_madara.mdl",
    "models/slayn/arkaia/arkaia_uchiha_susanoo_obito/arkaia_uchiha_susanoo_obito.mdl",
    "models/slayn/arkaia/arkaia_uchiha_susanoo_sarada/arkaia_uchiha_susanoo_sarada.mdl",
}
for i = 1, #SUSANO_MS_MODELS do
    util.PrecacheModel(SUSANO_MS_MODELS[i])
end

-- Jeu de particules (couleur) selon la pupille Mangekyou active. Réalm partagé
-- (client attache les effets, serveur peut aussi lire). Ordre = priorité.
-- Décalage vertical du modèle (les susano flottaient un peu au-dessus du sol).
-- Partagé : utilisé par le SetPos serveur ET le SetRenderOrigin client, sinon
-- le porteur le verrait à une hauteur différente des autres joueurs.
ENT.ModelZOffset = -12

ENT.MS_FX = {
    { flag = "Ark_ShisuiMSJ_Active", ground = "arkaia_1_susanoo_green",      body = "arkaia_susanoo_aura_green_model",  hand = "arkaia_susanoo_aura_green_add",  hit = "arkaia_susanoo_hit_green"  },
    { flag = "Ark_ObitoMSJ_Active",  ground = "arkaia_1_susanoo_green_blue", body = "arkaia_susanoo_aura_cyan_model",   hand = "arkaia_susanoo_aura_cyan_add",   hit = "arkaia_susanoo_hit_cyan"   },
    { flag = "Ark_SasukeMSJ_Active", ground = "arkaia_1_susanoo_purple",     body = "arkaia_susanoo_aura_purple_model", hand = "arkaia_susanoo_aura_purple_add", hit = "arkaia_susanoo_hit_purple" },
    { flag = "Ark_ItachiMSJ_Active", ground = "arkaia_1_susanoo_red",        body = "arkaia_susanoo_aura_red_model",    hand = "arkaia_susanoo_aura_red_add",    hit = "arkaia_susanoo_hit_red"    },
    { flag = "Ark_SaradaMSJ_Active", ground = "arkaia_1_susanoo_red",        body = "arkaia_susanoo_aura_red_model",    hand = "arkaia_susanoo_aura_red_add",    hit = "arkaia_susanoo_hit_red"    },
    { flag = "Ark_IndraMSJ_Active",  ground = "arkaia_1_susanoo_redc",       body = "arkaia_susanoo_aura_blue_model",   hand = "arkaia_susanoo_aura_blue_add",   hit = "arkaia_susanoo_hit_blue"   },
}

function ENT:GetMSFX()
    local o = self:GetOwner()
    if not IsValid(o) then return nil end
    for i = 1, #self.MS_FX do
        local e = self.MS_FX[i]
        if o:GetNWBool(e.flag, false) then return e end
    end
    return self.MS_FX[3] -- fallback (purple) si aucun flag lu
end


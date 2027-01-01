-- oink.industries
-- lua source: addons/lp_vip/lua/lp_vip/sh_config.lua
--[[-------------------------------------------------------------------------
    lp_vip : configuration (partagée)
---------------------------------------------------------------------------]]
LPBoutique = LPBoutique or {}
LPBoutique.Config = {
    -- noms et couleurs des niveaux (lp_vip : 1 = VIP, 2 = VIP+)
    Niveaux = {
        [1] = { nom = "VIP",  couleur = { 224, 190, 65 } },     -- #e0be41
        [2] = { nom = "VIP+", couleur = { 69, 155, 255 } },
    },
    -- rappel des avantages affiché à l'acheteur (court)
    Avantages = {
        [1] = { "Tag VIP dans le chat", "4 personnages", "6 cases de sac, coffre 15 cases", "Métier Citoyen VIP", "Imprimante VIP" },
        [2] = { "Tag VIP+ dans le chat", "4 personnages", "6 cases de sac, coffre 20 cases", "Métier Citoyen VIP", "Imprimante VIP+, 70 props" },
    },
    -- canal Discord : clé du webhook dans lp_moderation/lua/lp_moderation/sv_config.lua (LPMod.Discord.Webhooks.boutique)
    CanalDiscord = "boutique",
    -- 1.1.0 : packs d'argent en jeu (montants autorisés pour lp_boutique_argent ; tout autre montant est refusé)
    PacksArgent = { [100000] = true, [300000] = true, [500000] = true },
    -- commande de chat qui ouvre la boutique (adresse : lp_hud Config.F4.BoutiqueURL)
    CommandeChat = { "!boutique", "/boutique" },
}


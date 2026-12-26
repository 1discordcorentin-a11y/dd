-- oink.industries
-- lua source: addons/limule/lua/limule/dash/sh_libconfig.lua
--[[ Config de LimuleLib elle-même (commandes du chat, mises à jour, nouveautés, couleur d'accent, scène 3D, admin mods), éditable dans le menu
     comme celle d'un addon, avec la perm limule.admin. Libellés donnés en clés de traduction, traduits à l'affichage chez chaque joueur. ]]--

Limule.LibConfig = Limule.LibConfig or {}

Limule.Config.Register({
    id = "limule",
    name = "LimuleLib",
    perm = "limule.admin",
    bind = Limule.LibConfig,
    fields = {
        { key = "ChatPrefixes", type = "strlist", default = { "!" }, maxItems = 4, itemMax = 3,
          name = "limule.cfg.chat_prefixes", desc = "limule.cfg.chat_prefixes_desc", category = "limule.cfg.cat_cmd" },
        { key = "CheckUpdates", type = "bool", default = true,
          name = "limule.cfg.check_updates", desc = "limule.cfg.check_updates_desc", category = "limule.cfg.cat_online" },
        { key = "NotifyOnJoin", type = "bool", default = true,
          name = "limule.cfg.notify_join", desc = "limule.cfg.notify_join_desc", category = "limule.cfg.cat_online" },
        { key = "ShowNews", type = "bool", default = true,
          name = "limule.cfg.show_news", desc = "limule.cfg.show_news_desc", category = "limule.cfg.cat_online" },
        -- Couleur d'accent du menu chez tous les joueurs (#RRGGBB) ; vide = le vert menthe de la lib.
        { key = "AccentColor", type = "string", default = "", max = 7, client = true, pattern = "^#?%x%x%x%x%x%x$",
          placeholder = "#3DDC97",
          name = "limule.cfg.accent", desc = "limule.cfg.accent_desc", category = "limule.cfg.cat_look" },
        -- Scène 3D (LimuleUIScene) chez tous les joueurs : armes ARC9 reconnues, TPIK (mains et bras sur l'arme).
        { key = "SceneARC9", type = "bool", default = true, client = true,
          name = "limule.cfg.scene_arc9", desc = "limule.cfg.scene_arc9_desc", category = "limule.cfg.cat_scene" },
        { key = "SceneTPIK", type = "bool", default = true, client = true,
          name = "limule.cfg.scene_tpik", desc = "limule.cfg.scene_tpik_desc", category = "limule.cfg.cat_scene" },
        -- Admin mods et outils d'admin (adapters/sv_logs, sv_sits ; cmd/sh_menus).
        { key = "AdminModCommands", type = "bool", default = true,
          name = "limule.cfg.adminmod_cmds", desc = "limule.cfg.adminmod_cmds_desc", category = "limule.cfg.cat_admin" },
        { key = "LogsForward", type = "bool", default = true,
          name = "limule.cfg.logs_forward", desc = "limule.cfg.logs_forward_desc", category = "limule.cfg.cat_admin" },
        { key = "SitHoldNotify", type = "bool", default = true,
          name = "limule.cfg.sit_hold", desc = "limule.cfg.sit_hold_desc", category = "limule.cfg.cat_admin" },
        -- Serveur dédié vide : GMod le met en pause (sv_hibernate_think 0). Expérimental : la lib change un réglage
        -- du moteur, que d'autres addons ou l'hébergeur peuvent aussi toucher.
        { key = "StayAwake", type = "bool", default = false, experimental = true,
          name = "limule.cfg.stay_awake", desc = "limule.cfg.stay_awake_desc", category = "limule.cfg.cat_server" },
    },
    onApply = function(values)
        if CLIENT and Limule.UI and Limule.UI.SetAccent then Limule.UI.SetAccent(values.AccentColor) end
        if SERVER and Limule._StayAwake then Limule._StayAwake(values.StayAwake == true) end
    end,
})

--[[ StayAwake : met sv_hibernate_think à 1 et remet la valeur d'avant quand on le coupe (si personne d'autre
     ne l'a changée entre-temps). Seulement sur un serveur dédié : un serveur lancé depuis le jeu ne se met pas en pause. ]]--
if SERVER then
    local before -- valeur trouvée avant que la lib ne la change ; nil = la lib n'y a pas touché
    function Limule._StayAwake(on)
        if not (game and game.IsDedicated and game.IsDedicated()) then return end
        local cv = GetConVar("sv_hibernate_think")
        if not cv then return end
        if on and before == nil and not cv:GetBool() then
            before = cv:GetString()
            RunConsoleCommand("sv_hibernate_think", "1")
            Limule.Log("limule").warn(Limule.L("limule.cfg.stay_awake_on"))
        elseif not on and before ~= nil then
            if cv:GetBool() then RunConsoleCommand("sv_hibernate_think", before) end
            before = nil
        end
    end
end


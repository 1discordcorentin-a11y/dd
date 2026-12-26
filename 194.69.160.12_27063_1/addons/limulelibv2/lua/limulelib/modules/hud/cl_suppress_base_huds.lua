-- oink.industries
-- lua source: addons/limulelibv2/lua/limulelib/modules/hud/cl_suppress_base_huds.lua
--[[ Extinction des overlays centres d'ARC9 que le HUD LimuleLib reaffiche.

     SWEP:DrawHUD (arc9_base/cl_hud.lua) ne teste QUE cl_drawhud, pas
     arc9_hud_force_disable : ces indicateurs continuent donc de se dessiner
     meme "HUD ARC9 desactive", d'ou les doublons a l'ecran.

     Ce sont des convars CLIENT (CreateClientConVar dans arc9/common/sh_0_convar.lua),
     le serveur ne peut pas les changer — d'ou ce fichier a cote du sv_.

     On ne coupe QUE ce qu'on redessine nous-memes. arc9_center_reload
     (avertissement de munitions basses) est laisse tel quel : on n'a pas
     d'equivalent, autant garder le sien.

     ATTENTION : ces convars sont sauvegardees dans le cfg du joueur. Desactiver
     le module ne restaure pas les valeurs d'origine, il faut les remettre a 1 a
     la main. ]]

if not CLIENT then return end

-- Defauts d'ARC9 : center_bipod, center_jam et hud_hints sont a 1, le reste a 0.
local SUPPRESS = {
    "arc9_center_jam",      -- on affiche "ARME ENRAYEE" au centre bas
    "arc9_center_bipod",    -- on affiche BIPIED / BIPIED DISPONIBLE
    "arc9_center_overheat", -- on affiche la jauge de surchauffe
    "arc9_center_firemode", -- on affiche le mode de tir a cote du nom d'arme

    -- Le panneau d'aide aux touches, a gauche. Attention, celui-la n'apparait
    -- QUE quand le HUD ARC9 est coupe : ARC9.DrawHUD fait
    --     if !ARC9.ShouldDrawHUD() then DrawSimpleHints() return end
    -- c'est un repli volontaire de leur part. Le desactiver est donc la suite
    -- logique de arc9_hud_force_disable, pas un doublon a supprimer.
    "arc9_hud_hints",
}

local function suppress()
    if not _G.ARC9 then return end

    for _, name in ipairs(SUPPRESS) do
        local cv = GetConVar(name)
        if cv and cv:GetBool() then
            RunConsoleCommand(name, "0")
        end
    end
end

hook.Add("InitPostEntity", "LimuleLib.HUD.SuppressBaseOverlays", suppress)

-- Rechargement a chaud du module : la partie tourne deja.
if _G.ARC9 then suppress() end


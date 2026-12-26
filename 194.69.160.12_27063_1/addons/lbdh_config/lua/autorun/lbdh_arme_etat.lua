-- oink.industries
-- lua source: addons/lbdh_config/lua/autorun/lbdh_arme_etat.lua
-- ============================================================
-- « lbdh_arme » en console : l'état de l'arme en main, côté client ET côté
-- serveur, l'un sous l'autre.
--
-- Signalé le 28/09 : la Kar98 part parfois en rechargement sans fin, au début
-- de la partie en prenant son équipement, et « rien ne bouge » — ni le
-- chargeur, ni la réserve. Les trois chemins de rechargement ont été rejoués
-- en solo (chargeur vide, chargeur non initialisé à -1, chargeur entamé) : tous
-- se terminent normalement. La différence est donc ailleurs, et la première
-- chose à écarter est un désaccord entre les deux côtés : si le client croit
-- avoir des munitions que le serveur ne lui connaît pas, il joue l'animation en
-- boucle pendant que le serveur, lui, ne recharge rien.
--
-- À taper pendant que ça boucle. Les deux blocs doivent dire la même chose.
-- ============================================================

local CHAMPS = {
    "Clip1", "Ammo1", "GetReloading", "GetEmptyReload", "GetShouldShotgunReload",
    "GetNeedsCycle", "GetJammed", "GetCapacity", "GetNthReload",
}

local function Etat(arme)
    if not IsValid(arme) then return { "(aucune arme en main)" } end

    local L = { "classe = " .. arme:GetClass() }

    for _, nom in ipairs(CHAMPS) do
        local f = arme[nom]

        if isfunction(f) then
            local ok, v = pcall(f, arme, nom == "GetCapacity" and false or nil)
            L[#L + 1] = string.format("%-24s %s", nom, ok and tostring(v) or "erreur")
        end
    end

    if isfunction(arme.GetReloadFinishTime) then
        local ok, v = pcall(arme.GetReloadFinishTime, arme)
        if ok then L[#L + 1] = string.format("%-24s %.2f s", "reste avant la fin", (v or 0) - CurTime()) end
    end

    return L
end

if SERVER then
    AddCSLuaFile()
    util.AddNetworkString("LBDH_ArmeEtat")

    net.Receive("LBDH_ArmeEtat", function(_, ply)
        if not IsValid(ply) then return end

        -- Anti-bavardage : la commande est un outil de diagnostic, pas un jouet.
        if ply.LBDH_ArmeEtat_Dernier and CurTime() - ply.LBDH_ArmeEtat_Dernier < 2 then return end
        ply.LBDH_ArmeEtat_Dernier = CurTime()

        ply:PrintMessage(HUD_PRINTCONSOLE, "---- côté SERVEUR ----")

        for _, l in ipairs(Etat(ply:GetActiveWeapon())) do
            ply:PrintMessage(HUD_PRINTCONSOLE, "  " .. l)
        end

        ply:PrintMessage(HUD_PRINTCONSOLE, string.format("  %-24s %d", "réserve ar2",
            ply:GetAmmoCount("ar2")))
        ply:PrintMessage(HUD_PRINTCONSOLE, "----------------------")
    end)

    return
end

concommand.Add("lbdh_arme", function()
    local moi = LocalPlayer()
    if not IsValid(moi) then return end

    MsgN("---- côté CLIENT ----")

    for _, l in ipairs(Etat(moi:GetActiveWeapon())) do
        MsgN("  " .. l)
    end

    MsgN(string.format("  %-24s %d", "réserve ar2", moi:GetAmmoCount("ar2")))
    MsgN("---------------------")

    net.Start("LBDH_ArmeEtat")
    net.SendToServer()
end)


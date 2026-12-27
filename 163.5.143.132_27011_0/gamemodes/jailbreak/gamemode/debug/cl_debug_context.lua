-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/debug/cl_debug_context.lua
-- Debug helper for the ArcCW customization menu (C key). Console: jb_debug_context
-- Prints the C binding, the active weapon, ArcCW's settings, and every PlayerBindPress hook
-- that would swallow "+menu_context" before ArcCW sees it (a hook that returns true blocks the others).
concommand.Add("jb_debug_context", function()
    local ply = LocalPlayer()
    local wep = ply:GetActiveWeapon()
    print("[JB] +menu_context est sur la touche : " .. tostring(input.LookupBinding("+menu_context") or "AUCUNE"))
    print("[JB] arme en main : " .. (IsValid(wep) and wep:GetClass() or "aucune") .. " | ArcCW : " .. tostring(IsValid(wep) and wep.ArcCW == true))
    if IsValid(wep) and wep.ArcCW and wep.GetState and ArcCW then
        print("[JB] état ArcCW : " .. tostring(wep:GetState()) .. " (personnalisation = " .. tostring(ArcCW.STATE_CUSTOMIZE) .. ", sprint = " .. tostring(ArcCW.STATE_SPRINT) .. ")")
    end
    for _, name in ipairs({ "arccw_enable_customization", "arccw_altbindsonly" }) do
        local cv = GetConVar(name)
        print("[JB] " .. name .. " = " .. (cv and cv:GetString() or "n'existe pas (ArcCW pas chargé côté client ?)"))
    end
    print("[JB] touche E (IN_USE) enfoncée : " .. tostring(ply:KeyDown(IN_USE)))
    print("[JB] hooks PlayerBindPress (ceux qui répondent true bloquent ArcCW) :")
    for name, fn in pairs(hook.GetTable().PlayerBindPress or {}) do
        local label = tostring(name)
        if string.find(string.lower(label), "arccw", 1, true) then
            print("    " .. label .. " -> (ArcCW lui-même, pas appelé)")
        else
            local ok, r = pcall(fn, ply, "+menu_context", true, KEY_C)
            print("    " .. label .. " -> " .. (ok and tostring(r) or ("erreur : " .. tostring(r))))
        end
    end
end)


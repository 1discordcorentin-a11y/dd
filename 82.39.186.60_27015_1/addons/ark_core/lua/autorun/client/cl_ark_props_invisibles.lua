-- oink.industries
-- lua source: addons/ark_core/lua/autorun/client/cl_ark_props_invisibles.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Développé par Slayn • Tous droits réservés.
-- ───────────────────────────────────────────────────────────────

-- MENU C : UN JOUEUR INVISIBLE N'EST PAS « SURVOLABLE » (24/11/2026, Slayn). Menu C ouvert, la souris sur un
-- joueur l'entoure d'un halo (hook PreDrawHalos « PropertiesHover » du module properties) : on reperait ainsi une
-- force speciale dans l'ombre ou un eclaireur invisible. properties.GetHovered ne rend plus un joueur invisible
-- (ARK_IsPlayerInvisible : toutes les invisibilites) : ni halo, ni clic droit sur lui. Pas d'exception staff.
local function Envelopper()
    if not properties or not isfunction(properties.GetHovered) or properties._ArkInvisiblesCaches then return end
    local orig = properties.GetHovered
    properties._ArkInvisiblesCaches = orig
    function properties.GetHovered(eyepos, eyevec)
        local ent, tr = orig(eyepos, eyevec)
        if IsValid(ent) and ent:IsPlayer() and ent ~= LocalPlayer()
            and ARK_IsPlayerInvisible and ARK_IsPlayerInvisible(ent) then
            return nil
        end
        return ent, tr
    end
end
Envelopper()
hook.Add("InitPostEntity", "ArkProps_InvisiblesCaches", Envelopper)


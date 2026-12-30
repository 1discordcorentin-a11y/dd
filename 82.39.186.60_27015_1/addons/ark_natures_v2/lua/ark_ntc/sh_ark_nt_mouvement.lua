-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_ntc/sh_ark_nt_mouvement.lua
-- ───────────────────────────────────────────────────────────────
-- Déplacements imposés par les effets d'origine (hook Move partagé : le
-- joueur local le prédit) :
--  * FreezeMovement (étourdi, canalisation, projection, charge) : plus de
--    déplacement ni de saut, l'élan acquis reste ;
--  * SetAirControl (Impulse bNoAirControl, SkyFreeze) : contrôle en l'air réduit ;
--  * FreezeRotation : la souris ne tourne plus la vue ;
--  * lacet figé (SetForcedRotationMode(false)) : le corps garde le lacet du jutsu.
-- ───────────────────────────────────────────────────────────────

hook.Add("Move", "ArkNT_Mouvement", function(ply, mv)
    if ply:GetNW2Int("ArkNT_Gel", 0) > 0 then
        mv:SetForwardSpeed(0)
        mv:SetSideSpeed(0)
        mv:SetButtons(bit.band(mv:GetButtons(), bit.bnot(IN_JUMP)))
    end
    local ac = ply:GetNW2Float("ArkNT_ControleAir", 1)
    if ac < 1 and not ply:IsOnGround() then
        mv:SetForwardSpeed(mv:GetForwardSpeed() * ac)
        mv:SetSideSpeed(mv:GetSideSpeed() * ac)
    end
end)

if CLIENT then
    hook.Add("InputMouseApply", "ArkNT_GelRotation", function(cmd, x, y, ang)
        local ply = LocalPlayer()
        if IsValid(ply) and ply:GetNW2Int("ArkNT_GelRot", 0) > 0 then return true end
    end)

    -- corps tourné selon le lacet du jutsu (visée libre)
    hook.Add("PrePlayerDraw", "ArkNT_Lacet", function(ply)
        if ply:GetNW2Bool("ArkNT_LacetFixe", false) and ARK_NTC.Lacet then
            ply:SetRenderAngles(Angle(0, ARK_NTC.Lacet(ply), 0))
        end
    end)
end


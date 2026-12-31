-- oink.industries
-- lua source: addons/lp_core/lua/autorun/client/lp_visibilite_client.lua
-- Diagnostic local sans communiquer de position ni modifier le rendu.
concommand.Add("lp_visibilite", function(_, _, args)
    local id = tonumber(args[1])
    for _, j in ipairs(player.GetHumans()) do
        if j ~= LocalPlayer() and (not id or j:UserID() == id) then
            print("[Visibilité]", j:UserID(), j:Nick(), "dormant", j:IsDormant(),
                "masqué", j:GetNoDraw(), "alpha", j:GetColor().a, "modèle", j:GetModel())
        end
    end
end)


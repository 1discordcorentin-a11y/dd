-- oink.industries
-- lua source: lua/autorun/client/pn_menu_props.lua
-- Liste « Police Nationale » dans les props du menu Q : une icône par tête, le reste se change avec C.
-- body : tête nue
function PNTenues.AjouterTetes( contenu, visages, body )
    contenu[#contenu + 1] = { type = "header", text = "Clique sur une tête, puis C > clic droit dessus > Bodygroups pour tout changer (Apparence : barbe, cheveux)" }
    for _, modele in ipairs( visages ) do
        contenu[#contenu + 1] = { type = "model", model = modele, body = body }
    end
end

hook.Add( "PopulatePropMenu", "PnTenues", function()
    local contenu = {}
    PNTenues.AjouterTetes( contenu, PNTenues.Visages, "B000001000" )
    spawnmenu.AddPropCategory( "pn_tenues", "Police Nationale", contenu, "icon16/user_suit.png" )
end )


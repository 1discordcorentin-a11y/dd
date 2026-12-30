-- oink.industries
-- lua source: addons/ark_combo/lua/ark_combo/cl_ark_combo.lua
--[[
    Arkaia — Enchaineur d'animations : client

    Le client ne décide rien : il recopie l'état annoncé par le serveur et laisse
    le hook partagé jouer l'animation. Le clip démarre sur l'horloge locale, donc
    chaque joueur voit le coup en entier même avec du ping — c'est la phase qui
    décale de quelques dizaines de millisecondes, pas la durée.
]]

net.Receive("ArkCombo_State", function()
    local ply   = net.ReadEntity()
    -- Le nom arrive en identifiant de chaine reseau, ou en texte s'il vient
    -- d'etre inscrit (voir sv_ark_combo.lua).
    local name
    if net.ReadBool() then name = util.NetworkIDToString(net.ReadUInt(12))
    else name = net.ReadString() end
    local chain = net.ReadBool()
    local index = net.ReadUInt(8)

    if not IsValid(ply) or not name then return end
    -- Le coup que le joueur local a deja lance a sa commande (Kenjutsu Expert du nouveau combat, cl_expert_pvp.lua) :
    -- confirme, pas rejoue. Les autres : le depart du coup est annonce apres coup (corps qui suit la camera).
    if ARK_COMBO.ConfirmerLocal and ARK_COMBO.ConfirmerLocal(ply, name, chain, index) then return end
    ARK_COMBO.SetState(ply, name, chain and "chain" or "timeline", index)
    if ARK_COMBO.EtatRecu then ARK_COMBO.EtatRecu(ply, name, chain, index) end
end)

net.Receive("ArkCombo_Stop", function()
    local ply = net.ReadEntity()
    if not IsValid(ply) then return end
    -- un arret arrive apres le depart d'un enchainement que le joueur local vient de predire : il visait l'ancien
    if ARK_COMBO.ArretLocalIgnore and ARK_COMBO.ArretLocalIgnore(ply) then return end
    ARK_COMBO.Stop(ply)
end)

net.Receive("ArkCombo_Contact", function()
    local ply, index, duration = net.ReadEntity(), net.ReadUInt(8), net.ReadUInt(8) / 1000
    local st = IsValid(ply) and ply.ArkCombo
    if not st or st.mode ~= "chain" or st.index ~= index then return end
    ARK_COMBO.ContactPause(ply, duration)
end)



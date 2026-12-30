-- oink.industries
-- lua source: addons/ark_webshop/lua/autorun/client/cl_ark_webshop_recus.lua
-- Fenêtre « Achat reçu » des achats web, avec le bouton « J'ai bien reçu ».
-- Voir sv_ark_webshop_recus.lua : le clic est la confirmation du client.

local file_attente = {}
local ouverte = false

local function suivante()
    if ouverte then return end
    local r = table.remove(file_attente, 1)
    if not r then return end
    if not (ARK_UI and ARK_UI.Dialog) then
        chat.AddText(Color(230, 190, 56), '[Boutique] ', color_white, 'Achat livré : ' .. r.libelle)
        return
    end
    ouverte = true
    local function fermer() ouverte = false timer.Simple(0.4, suivante) end
    ARK_UI.Dialog{
        title = 'ACHAT REÇU',
        text = 'Votre achat sur la boutique Arkaia a été livré sur votre compte :\n\n' .. r.libelle ..
            '\n\nLivré le ' .. os.date('%d/%m/%Y à %H:%M', r.livre_le) .. '. Merci pour votre soutien !',
        onCancel = fermer,
        buttons = {
            { label = 'PLUS TARD', style = 'ghost', onClick = fermer },
            { label = "J'AI BIEN REÇU", style = 'primary', onClick = function()
                net.Start('ARK_WebshopRecuOK')
                net.WriteString(r.id)
                net.SendToServer()
                fermer()
            end },
        },
    }
end

net.Receive('ARK_WebshopRecu', function()
    local n = net.ReadUInt(4)
    for _ = 1, n do
        local id, libelle, livre = net.ReadString(), net.ReadString(), net.ReadUInt(32)
        local deja = false
        for _, r in ipairs(file_attente) do if r.id == id then deja = true break end end
        if not deja then file_attente[#file_attente + 1] = { id = id, libelle = libelle, livre_le = livre } end
    end
    suivante()
end)


-- oink.industries
-- lua source: addons/lp_police/lua/lp_police/cl_diag.lua
--[[-------------------------------------------------------------------------
    lp_police : diagnostic du contenu téléchargé (client)
    Commande lp_diag_contenu (tout joueur) : polices, icônes, images de la police,
    modèles des menottes, objets Workshop « Liberty Paris » montés.
    À la connexion : si les polices du serveur manquent, message dans le chat.
---------------------------------------------------------------------------]]
local VERIFS = {
    { "Polices (Manrope)",        "resource/fonts/lp_manrope_bold.ttf",            "Workshop « Liberty Paris - Polices »" },
    { "Icônes (LP Icones)",       "resource/fonts/lp_icones.ttf",                  "Workshop « Liberty Paris - Polices »" },
    { "Insignes de grade",        "materials/lp_police/grades/hud/maj.png",        "Workshop « Liberty Paris - Police »" },
    { "Fond des annonces",        "materials/lp_police/ui/voile.png",              "Workshop « Liberty Paris - Police »" },
    { "Menottes (modèle)",        "models/tobadforyou/handcuffs.mdl",              "Workshop 761228248 « Realistic Handcuffs Content »" },
    { "Menottes (vue 1re pers.)", "models/tobadforyou/c_hand_cuffs.mdl",           "Workshop 761228248 « Realistic Handcuffs Content »" },
}

-- nombre de fichiers sous un dossier d'un addon (chemin = titre de l'addon), plafonné
local function compter(dossier, chemin, n)
    if n > 5000 then return n end
    local f, d = file.Find(dossier .. "/*", chemin)
    n = n + #(f or {})
    for _, sous in ipairs(d or {}) do n = compter(dossier .. "/" .. sous, chemin, n) end
    return n
end

local function verifier()
    local manquants = {}
    for _, v in ipairs(VERIFS) do
        if not file.Exists(v[2], "GAME") then manquants[#manquants + 1] = v end
    end
    return manquants
end

concommand.Add("lp_diag_contenu", function()
    print("==== Liberty Paris : contenu ====")
    for _, v in ipairs(VERIFS) do
        print(string.format("  %-26s %s   (%s)", v[1], file.Exists(v[2], "GAME") and "OK" or "MANQUANT", v[3]))
    end
    print("  Objets Workshop du serveur (contenu réel, dossier par dossier) :")
    for _, a in ipairs(engine.GetAddons()) do
        local t = string.lower(a.title or "")
        if string.find(t, "liberty", 1, true) or string.find(t, "handcuff", 1, true) or string.find(t, "vito", 1, true) then
            print(string.format("    %s  (id %s, monté : %s)", a.title, tostring(a.wsid), tostring(a.mounted)))
            if a.mounted then
                local _, dossiers = file.Find("*", a.title)
                for _, d in ipairs(dossiers or {}) do
                    print(string.format("        %-12s %5d fichier(s)", d .. "/", compter(d, a.title, 0)))
                end
                if not dossiers or #dossiers == 0 then print("        (vide)") end
                local polices = file.Find("resource/fonts/*.ttf", a.title)
                if polices and #polices > 0 then print("        polices : " .. table.concat(polices, ", ")) end
            end
        end
    end
    local m = verifier()
    chat.AddText(Color(120, 170, 255), "[Liberty Paris] ", color_white,
        #m == 0 and "Tout le contenu est présent." or (#m .. " élément(s) manquant(s) : détail dans la console (touche ²)."))
end)

-- avertissement automatique (une fois, peu après la connexion)
hook.Add("InitPostEntity", "LPPolice.DiagContenu", function()
    timer.Simple(15, function()
        if file.Exists("resource/fonts/lp_manrope_bold.ttf", "GAME") then return end
        chat.AddText(Color(229, 72, 77), "[Liberty Paris] ", color_white,
            "Les polices du serveur ne sont pas installées chez toi : l'interface s'affichera mal. ",
            "Redémarre Garry's Mod ; si ça persiste, tape lp_diag_contenu dans la console.")
    end)
end)


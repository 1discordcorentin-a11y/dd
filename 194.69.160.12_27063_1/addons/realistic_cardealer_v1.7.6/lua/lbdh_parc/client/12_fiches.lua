-- oink.industries
-- lua source: addons/realistic_cardealer_v1.7.6/lua/lbdh_parc/client/12_fiches.lua
--[[----------------------------------------------------------------------------
    LBDH : fiches techniques du parc automobile (28/10). Chiffres historiques,
    arrondis : équipage, vitesse sur route, moteur, armement, blindage.
    Les étiquettes posées sur le véhicule en sont tirées (canon, mitrailleuse,
    blindage, moteur, équipage, vitesse) et accrochées à des points du modèle
    calculés d'après ses bornes, l'axe avant donné par ses roues et ses os.

    Recherche : chars du !camo par identifiant (modèle -> LBDH_Blindes.ParModele),
    puis par classe du catalogue. Sans fiche : places comptées sur la fiche simfphys.
------------------------------------------------------------------------------]]

local P = RCD.Parc

local function F(equipage, vitesse, moteur, armement, blindage, sous)
    return { ["Équipage"] = equipage, ["Vitesse"] = vitesse, ["Moteur"] = moteur, ["Armement"] = armement, ["Blindage"] = blindage, sous = sous }
end

-- Chars et blindés du !camo (lbdh_blindes, B.Vehicules)
P.FichesVid = {
    panzer38 = F("4 hommes", "42 km/h", "Praga EPA · 125 ch", "3,7 cm KwK 38(t) + 2 × MG 37(t)", "jusqu'à 50 mm", "Char léger"),
    pantherg = F("5 hommes", "46 km/h", "Maybach HL 230 · 700 ch", "7,5 cm KwK 42 + 2 × MG 34", "jusqu'à 110 mm", "Char moyen"),
    tigere = F("5 hommes", "45 km/h", "Maybach HL 230 · 700 ch", "8,8 cm KwK 36 + 2 × MG 34", "jusqu'à 120 mm", "Char lourd"),
    tigerh1 = F("5 hommes", "45 km/h", "Maybach HL 230 · 700 ch", "8,8 cm KwK 36 + 2 × MG 34", "jusqu'à 120 mm", "Char lourd"),
    stug3g = F("4 hommes", "40 km/h", "Maybach HL 120 · 300 ch", "7,5 cm StuK 40 + MG 34", "jusqu'à 80 mm", "Canon d'assaut"),
    pziv_f1 = F("5 hommes", "42 km/h", "Maybach HL 120 · 300 ch", "7,5 cm KwK 37 + 2 × MG 34", "jusqu'à 50 mm", "Char moyen"),
    pziv_f2 = F("5 hommes", "40 km/h", "Maybach HL 120 · 300 ch", "7,5 cm KwK 40 + 2 × MG 34", "jusqu'à 50 mm", "Char moyen"),
    pziv_h = F("5 hommes", "38 km/h", "Maybach HL 120 · 300 ch", "7,5 cm KwK 40 + 2 × MG 34", "jusqu'à 80 mm", "Char moyen"),
    panzer3j1 = F("5 hommes", "40 km/h", "Maybach HL 120 · 300 ch", "5 cm KwK 39 + 2 × MG 34", "jusqu'à 50 mm", "Char moyen"),
    sdkfz251 = F("4 hommes", "52 km/h", "Maybach HL 42 · 100 ch", "7,5 cm PaK 40", "6 – 14,5 mm", "Semi-chenillé"),
    sdkfz250 = F("4 hommes", "60 km/h", "Maybach HL 42 · 100 ch", "MG 34", "6 – 14,5 mm", "Semi-chenillé"),
    sdkfz62 = F("7 hommes", "50 km/h", "Maybach HL 54 · 115 ch", "3,7 cm Flak 36", "Aucun", "DCA"),
    puma = F("4 hommes", "85 km/h", "Tatra 103 diesel · 210 ch", "5 cm KwK 39/1 + MG 42", "jusqu'à 30 mm", "Automitrailleuse"),
    m3stuart = F("4 hommes", "58 km/h", "Continental W-670 · 250 ch", "37 mm M6 + 3 × M1919", "jusqu'à 51 mm", "Char léger"),
    m5a1 = F("4 hommes", "58 km/h", "2 × Cadillac V8 · 220 ch", "37 mm M6 + 3 × M1919", "jusqu'à 64 mm", "Char léger"),
    m4a2 = F("5 hommes", "40 km/h", "GM 6046 diesel · 375 ch", "75 mm M3 + M2 .50", "jusqu'à 76 mm", "Char moyen"),
    m4a2_76 = F("5 hommes", "40 km/h", "GM 6046 diesel · 375 ch", "76 mm M1 + M2 .50", "jusqu'à 89 mm", "Char moyen"),
    m4a3e2 = F("5 hommes", "35 km/h", "Ford GAA V8 · 500 ch", "75 mm M3 + M2 .50", "jusqu'à 178 mm", "Char d'assaut"),
    m18 = F("5 hommes", "80 km/h", "Continental R-975 · 400 ch", "76 mm M1A1 + M2 .50", "jusqu'à 25 mm", "Chasseur de chars"),
    m18_blackcat = F("5 hommes", "80 km/h", "Continental R-975 · 400 ch", "76 mm M1A1 + M2 .50", "jusqu'à 25 mm", "Chasseur de chars"),
    m18_super = F("5 hommes", "80 km/h", "Continental R-975 · 400 ch", "76 mm M1A1 + M2 .50", "jusqu'à 25 mm", "Chasseur de chars"),
    m26 = F("5 hommes", "40 km/h", "Ford GAF V8 · 500 ch", "90 mm M3 + M2 .50", "jusqu'à 114 mm", "Char lourd"),
    m24 = F("5 hommes", "56 km/h", "2 × Cadillac V8 · 220 ch", "75 mm M6 + M2 .50", "jusqu'à 38 mm", "Char léger"),
    m8 = F("4 hommes", "89 km/h", "Hercules JXD · 110 ch", "37 mm M6 + M2 .50", "jusqu'à 19 mm", "Automitrailleuse"),
    m10 = F("5 hommes", "51 km/h", "GM 6046 diesel · 375 ch", "3 in M7 + M2 .50", "jusqu'à 57 mm", "Chasseur de chars"),
}

local WILLYS = function(arm) return F("4 places", "105 km/h", "Go Devil · 60 ch", arm, "Aucun", "Jeep ¼ t") end
local M3HT = F("13 places", "72 km/h", "White 160AX · 147 ch", "M2 .50 + M1919 .30", "6 – 12 mm", "Semi-chenillé")
local CCKW = F("2 + plateau", "72 km/h", "GMC 270 · 91 ch", "Aucun", "Aucun", "Camion 2½ t")
local KUBEL = F("4 places", "80 km/h", "VW · 25 ch", "Aucun", "Aucun", "Liaison")
local BLITZ = F("2 + plateau", "85 km/h", "Opel 6 cyl. · 75 ch", "Aucun", "Aucun", "Camion 3,6 t")
local S251 = function(arm, sous) return F("12 places", "52 km/h", "Maybach HL 42 · 100 ch", arm, "6 – 14,5 mm", sous or "Semi-chenillé") end
local S250 = function(arm) return F("6 places", "60 km/h", "Maybach HL 42 · 100 ch", arm, "6 – 14,5 mm", "Semi-chenillé") end
local S10 = function(arm, sous) return F("8 places", "65 km/h", "Maybach HL 42 · 100 ch", arm, "Aucun", sous or "Tracteur") end

-- Par classe du catalogue (véhicules hors !camo)
P.FichesClasse = {
    panpito_willys_mb = WILLYS("Aucun"), panpito_willys_mb_30cal = WILLYS("M1919A4 .30"), panpito_willys_mb_50cal = WILLYS("M2 .50"),
    sim_fphys_jeep_uscod = WILLYS("Aucun"),
    panpito_willys_mb_sanitaire = F("4 places", "105 km/h", "Go Devil · 60 ch", "Aucun", "Aucun", "Jeep sanitaire"),
    panpito_ford_gpa = F("5 places", "80 km/h", "Go Devil · 60 ch", "Aucun", "Aucun", "Jeep amphibie"),
    panpito_wc51 = F("2 + plateau", "87 km/h", "Dodge T214 · 92 ch", "Aucun", "Aucun", "Dodge ¾ t"),
    panpito_wc52_50cal = F("2 + plateau", "87 km/h", "Dodge T214 · 92 ch", "M2 .50", "Aucun", "Dodge ¾ t"),
    panpito_cckw = CCKW, panpito_cckw_art_ammo = CCKW, panpito_cckw_engineer = CCKW, panpito_cckw_engineer_late = CCKW,
    panpito_cckw_fuel = CCKW, panpito_cckw_redball = CCKW, simfphys_cbww2_cckw6x6 = CCKW,
    panpito_m3_halftrack = M3HT, panpito_m3a1_halftrack = M3HT, panpito_m3a1_transport = M3HT, panpito_m3a1_scout = M3HT,
    panpito_m3a1_commander = M3HT,
    panpito_m3_ambulance = F("5 places", "72 km/h", "White 160AX · 147 ch", "Aucun", "6 – 12 mm", "Ambulance"),
    panpito_m2_halftrack = F("10 places", "72 km/h", "White 160AX · 147 ch", "M2 .50 + M1919 .30", "6 – 12 mm", "Semi-chenillé"),
    panpito_m16_mgmc = F("5 hommes", "72 km/h", "White 160AX · 147 ch", "4 × M2 .50 (M45)", "6 – 12 mm", "DCA"),
    gred_simfphys_m16_mgmc = F("5 hommes", "72 km/h", "White 160AX · 147 ch", "4 × M2 .50 (M45)", "6 – 12 mm", "DCA"),
    panpito_m13_mgmc = F("5 hommes", "72 km/h", "White 160AX · 147 ch", "2 × M2 .50 (M33)", "6 – 12 mm", "DCA"),
    panpito_m15a1_cgmc = F("7 hommes", "72 km/h", "White 160AX · 147 ch", "37 mm M1A2 + 2 × M2 .50", "6 – 12 mm", "DCA"),
    panpito_m3_gmc = F("5 hommes", "72 km/h", "White 160AX · 147 ch", "75 mm M1897A4", "6 – 16 mm", "Chasseur de chars"),
    panpito_m3a1_gmc = F("5 hommes", "72 km/h", "White 160AX · 147 ch", "75 mm M1897A4", "6 – 16 mm", "Chasseur de chars"),
    simfphys_lmrx_m3_gmc = F("5 hommes", "72 km/h", "White 160AX · 147 ch", "75 mm M1897A4", "6 – 16 mm", "Chasseur de chars"),
    panpito_t19_hmc = F("6 hommes", "72 km/h", "White 160AX · 147 ch", "105 mm M2A1", "6 – 12 mm", "Obusier automoteur"),
    panpito_m21_mortar_carrier = F("6 hommes", "72 km/h", "White 160AX · 147 ch", "Mortier 81 mm M1 + M2 .50", "6 – 12 mm", "Porte-mortier"),
    panpito_m4a1_mortar_carrier = F("6 hommes", "72 km/h", "White 160AX · 147 ch", "Mortier 81 mm M1 + M2 .50", "6 – 12 mm", "Porte-mortier"),
    panpito_m5_hst = F("9 places", "56 km/h", "Continental R-6572 · 207 ch", "M2 .50", "Aucun", "Tracteur d'artillerie"),
    panpito_m6_gmc = F("4 hommes", "87 km/h", "Dodge T214 · 92 ch", "37 mm M3", "Aucun", "Chasseur de chars"),
    panpito_m8_greyhound = P.FichesVid.m8, m8_greyhound = P.FichesVid.m8,
    panpito_m20 = F("2 à 6", "89 km/h", "Hercules JXD · 110 ch", "M2 .50 sur tourelle", "jusqu'à 19 mm", "Commandement"),

    panpito_kubelwagen = KUBEL, panpito_kubelwagen_dak = KUBEL, codww2kubel = KUBEL, codww2kubel2 = KUBEL,
    panpito_kubelwagen_mg = F("4 places", "80 km/h", "VW · 25 ch", "MG 34", "Aucun", "Liaison"),
    panpito_schwimmwagen = F("4 places", "80 km/h", "VW · 25 ch", "Aucun", "Aucun", "Amphibie"),
    panpito_kettenkrad = F("3 places", "70 km/h", "Opel Olympia · 36 ch", "Aucun", "Aucun", "Tracteur léger"),
    codww2kettenkrad = F("3 places", "70 km/h", "Opel Olympia · 36 ch", "Aucun", "Aucun", "Tracteur léger"),
    panpito_kfz15 = F("4 places", "90 km/h", "Horch V8 · 80 ch", "Aucun", "Aucun", "Liaison"),
    panpito_kfz70 = F("10 places", "75 km/h", "Horch V8 · 81 ch", "Aucun", "Aucun", "Camion léger"),
    panpito_blitz3_6 = BLITZ, panpito_blitz3_6_art_ammo = BLITZ, panpito_blitz3_6_fuel = BLITZ, panpito_blitz3_6_radio = BLITZ,
    sim_fphy_codww2opel = BLITZ,
    panpito_blitz3_6_sanitaire = F("8 places", "85 km/h", "Opel 6 cyl. · 75 ch", "Aucun", "Aucun", "Ambulance"),
    panpito_blitz3_6_flak30 = F("2 + servants", "85 km/h", "Opel 6 cyl. · 75 ch", "2 cm Flak 30", "Aucun", "DCA"),
    panpito_opel_maultier = F("2 + plateau", "38 km/h", "Opel 6 cyl. · 68 ch", "Aucun", "Aucun", "Camion semi-chenillé"),
    panpito_panzerwerfer42 = F("4 hommes", "40 km/h", "Opel 6 cyl. · 68 ch", "Nebelwerfer 15 cm, 10 tubes", "8 mm", "Lance-roquettes"),
    panpito_sdkfz10 = S10("Aucun"), panpito_sdkfz10_4 = S10("2 cm Flak 30", "DCA"), panpito_sdkfz10_pak38 = S10("5 cm PaK 38", "Chasseur de chars"),
    panpito_sdkfz222a = F("3 hommes", "85 km/h", "Horch V8 · 90 ch", "2 cm KwK 30 + MG 34", "jusqu'à 30 mm", "Automitrailleuse"),
    panpito_sdkfz231 = F("4 hommes", "85 km/h", "Büssing-NAG · 155 ch", "2 cm KwK 30 + MG 34", "jusqu'à 14,5 mm", "Automitrailleuse"),
    panpito_sdkfz250a_1 = S250("MG 34"), panpito_sdkfz250a_3 = S250("MG 34"), panpito_sdkfz250a_9 = S250("2 cm KwK 38 + MG 34"),
    panpito_sdkfz251b = S251("Aucun", "Ambulance"),panpito_sdkfz251c = S251("2 × MG 34"), panpito_sdkfz251d_1 = S251("2 × MG 42"),
    panpito_sdkfz251c_2 = S251("Mortier 8 cm GrW 34 + MG 34", "Porte-mortier"),
    panpito_sdkfz251d_16 = S251("2 lance-flammes + MG 42", "Lance-flammes"),
    panpito_sdkfz251d_17 = S251("2 cm Flak 38", "DCA"),
    panpito_sdkfz251d_1_stuka = S251("6 roquettes 28/32 cm + MG 42", "Lance-roquettes"),
    panpito_sdkfz251d_21 = S251("3 × MG 151 « Drilling »", "DCA"),
    panpito_sdkfz251d_22 = S251("7,5 cm PaK 40", "Chasseur de chars"),
    ps_sdkfz_251_armed = S251("MG 42"), sdkfz2 = S251("Aucun"),
    gred_simfphys_sdkfz_251_22_custom = P.FichesVid.sdkfz251,
    panpito_sdkfz6_2 = P.FichesVid.sdkfz62,
    panpito_sdkfz6_cargo = F("15 places", "50 km/h", "Maybach HL 54 · 115 ch", "Aucun", "Aucun", "Tracteur semi-chenillé"),
    panpito_sdkfz7 = F("12 places", "50 km/h", "Maybach HL 62 · 140 ch", "Aucun", "Aucun", "Tracteur semi-chenillé"),
    panpito_sdkfz8_flak18 = F("10 hommes", "51 km/h", "Maybach HL 85 · 185 ch", "8,8 cm Flak 18", "Aucun", "DCA"),
    sim_fphys_r75ww2 = F("2 places", "92 km/h", "BMW · 26 ch", "Aucun", "Aucun", "Moto"),
    sim_fphys_ww2r75sc = F("3 places", "92 km/h", "BMW · 26 ch", "MG 34", "Aucun", "Moto à side-car"),
}

-- Identifiant !camo d'un modèle, ou nil
function P.VidDe(modele)
    local B = LBDH_Blindes
    return B and B.ParModele and isstring(modele) and B.ParModele[string.lower(modele)] or nil
end

-- Fiche d'un véhicule du catalogue ; sans fiche écrite, les places comptées sur la fiche simfphys
function P.FicheDe(classe, modele, infos)
    local vid = P.VidDe(modele)
    local f = (vid and P.FichesVid[vid]) or P.FichesClasse[classe or ""]
    if f then return f, true end
    local m = istable(infos) and istable(infos.Members) and infos.Members or nil
    if m and istable(m.PassengerSeats) then
        local n = #m.PassengerSeats + 1
        return { ["Équipage"] = n .. (n > 1 and " places" or " place") }, false
    end
    return nil, false
end

-- Étiquettes posées sur le véhicule, tirées de la fiche. ou = point d'attache (P.Ancre)
function P.Etiquettes(f)
    local out = {}
    if not f then return out end
    local arm = f["Armement"]
    if arm and arm ~= "Aucun" then
        local a, b = string.match(arm, "^(.-)%s*%+%s*(.+)$")
        a = a or arm
        local canon = string.find(a, "mm", 1, true) or string.find(a, " cm", 1, true) or string.find(a, " in ", 1, true)
        out[#out + 1] = { v = a, l = canon and "Canon" or "Armement", ou = canon and "canon" or "mg", ico = "viseur" }
        if b then out[#out + 1] = { v = b, l = "Mitrailleuse", ou = "mg", ico = "viseur" } end
    end
    if f["Équipage"] then out[#out + 1] = { v = f["Équipage"], l = "Équipage", ou = "dessus", ico = "equipage" } end
    local bl = f["Blindage"]
    if bl and bl ~= "Aucun" then out[#out + 1] = { v = (string.gsub(bl, "^jusqu'à ", "")), l = "Blindage", ou = "avant", ico = "blindage" } end
    if f["Moteur"] then
        local nom, ch = string.match(f["Moteur"], "^(.-)%s*·%s*(.+)$")
        out[#out + 1] = { v = ch or f["Moteur"], l = nom or "Moteur", ou = "moteur", ico = "moteur" }
    end
    if f["Vitesse"] then out[#out + 1] = { v = f["Vitesse"], l = "Vitesse sur route", ou = "roues", ico = "vitesse" } end
    return out
end

-- Axe avant (repère du modèle) d'après les roues de la fiche simfphys, sinon +x (chars Gredwitch)
function P.AxeAvant(infos, ent)
    local m = istable(infos) and istable(infos.Members) and infos.Members or nil
    local av, ar
    if m and m.CustomWheels and isvector(m.CustomWheelPosFL) and isvector(m.CustomWheelPosRL) then
        av = m.CustomWheelPosFL + (isvector(m.CustomWheelPosFR) and m.CustomWheelPosFR or m.CustomWheelPosFL)
        ar = m.CustomWheelPosRL + (isvector(m.CustomWheelPosRR) and m.CustomWheelPosRR or m.CustomWheelPosRL)
    elseif IsValid(ent) then
        local a, b = ent:LookupAttachment("wheel_fl"), ent:LookupAttachment("wheel_rl")
        local pa, pb = a and a > 0 and ent:GetAttachment(a), b and b > 0 and ent:GetAttachment(b)
        if pa and pb then av, ar = pa.Pos, pb.Pos end
    end
    if av and ar then
        local d = av - ar
        d.z = 0
        if math.abs(d.x) >= math.abs(d.y) then return Vector(d.x >= 0 and 1 or -1, 0, 0) end
        return Vector(0, d.y >= 0 and 1 or -1, 0)
    end
    return Vector(1, 0, 0)
end

-- Os du canon et de la mitrailleuse (positions au repos, repère du modèle) : le plus en avant / le plus haut
local CANON = { "gun", "cannon", "canon", "barrel", "kanone", "muzzle" }
local MG = { "mg", "machine", "browning", "m2hb" }
local function Contient(n, mots)
    for _, m in ipairs(mots) do if string.find(n, m, 1, true) then return true end end
    return false
end
function P.OsArmes(ent, matrices, avant)
    local canon, mg, bc, bm = nil, nil, -1e9, -1e9
    for k = 0, (IsValid(ent) and ent:GetBoneCount() or 0) - 1 do
        local n = string.lower(ent:GetBoneName(k) or "")
        local mat = matrices and matrices[k]
        local p = mat and mat:GetTranslation()
        if p then
            if Contient(n, CANON) and not Contient(n, MG) then
                local d = p:Dot(avant)
                if d > bc then bc, canon = d, p end
            elseif Contient(n, MG) and p.z > bm then
                bm, mg = p.z, p
            end
        end
    end
    return canon, mg
end

-- Point d'attache (repère du modèle). g = { mn, mx, avant, canon, mg } ; cote = +1 / -1 (flanc vers la caméra)
function P.Ancre(g, ou, cote)
    local mn, mx, f = g.mn, g.mx, g.avant
    local c = (mn + mx) * 0.5
    local s = Vector(-f.y, f.x, 0) * (cote or 1)
    local d = mx - mn
    local Lf = math.abs(d:Dot(f)) * 0.5
    local Ls = math.abs(d:Dot(Vector(-f.y, f.x, 0))) * 0.5
    local H = d.z
    local function Z(t) return mn.z + H * t end
    local p
    if ou == "canon" then
        p = g.canon or (c + f * Lf * 0.78)
        if not g.canon then p.z = Z(0.6) end
    elseif ou == "mg" then
        p = g.mg or Vector(c.x, c.y, Z(0.86))
    elseif ou == "dessus" then
        p = c + f * Lf * 0.08
        p.z = Z(0.72)
    elseif ou == "avant" then
        p = c + f * Lf * 0.9
        p.z = Z(0.42)
    elseif ou == "moteur" then
        p = c - f * Lf * 0.62
        p.z = Z(0.62)
    elseif ou == "roues" then
        p = c + f * Lf * 0.42 + s * Ls * 0.92
        p.z = Z(0.16)
    elseif ou == "flanc" then
        p = c + s * Ls * 0.96
        p.z = Z(0.46)
    elseif ou == "flanc_arr" then
        p = c - f * Lf * 0.4 + s * Ls * 0.96
        p.z = Z(0.4)
    elseif ou == "arr_dessus" then
        p = c - f * Lf * 0.7
        p.z = Z(0.66)
    else
        p = Vector(c.x, c.y, c.z)
    end
    return p
end


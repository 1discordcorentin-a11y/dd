-- oink.industries
-- lua source: @militaryrp/gamemode/modules/armory/cl_armory.lua

local UI, T, A = Paradox.UI, ParadoxMRP.UI, ParadoxMRP.Armory
local R, C = UI.Renderer, UI.Theme.colors

local glass, raised = T.ThemeSwatch("input", 219), T.ThemeSwatch("surface", 214)
local cardStart, cardEnd = T.ThemeSwatch("raised", 235), T.ThemeSwatch("surface", 199)
local sheetTop, sheetBottom = T.ThemeSwatch("surface"), T.ThemeSwatch("input")
local tileLight, tileShade = T.ThemeSwatch("line", 194), T.ThemeSwatch("border", 117)
local navStart, navEnd = T.ThemeSwatch("canvas", 128), T.ThemeSwatch("surface", 26)
local trackBg = T.ThemeSwatch("border", 195)
local previewBtnBg = T.ThemeSwatch("canvas", 214)
local previewBtnHover = T.ThemeSwatch("raised", 234)
local previewBtnText = Color(242, 246, 249)

local accents = {
blue = {
T.Swatch(36, 79, 113, 240), T.Swatch(18, 45, 68, 212),
T.Swatch(52, 104, 144, 82), T.Swatch(52, 104, 144),
},
green = {
T.Swatch(68, 89, 54, 240), T.Swatch(36, 55, 36, 212),
T.Swatch(118, 148, 82, 82), T.Swatch(118, 148, 82),
},
}

local squarePalettes = {
blue = {
emptyBg = T.Swatch(20, 28, 35, 240),
emptyBorder = T.Swatch(48, 61, 72, 255),
mountedBg = T.Swatch(27, 49, 69, 245),
mountedBorder = T.Swatch(85, 173, 255, 166),
hoverBg = T.Swatch(32, 54, 74, 248),
activeBg = T.Swatch(85, 173, 255, 56),
arsenalMark = Color(195, 212, 226, 175),
},
green = {
emptyBg = T.Swatch(21, 27, 19, 240),
emptyBorder = T.Swatch(54, 65, 50, 255),
mountedBg = T.Swatch(37, 50, 29, 245),
mountedBorder = T.Swatch(196, 223, 153, 166),
hoverBg = T.Swatch(43, 59, 34, 248),
activeBg = T.Swatch(196, 223, 153, 56),
arsenalMark = Color(206, 218, 198, 175),
},
}

local DELTA_POS = Color(130, 223, 163)
local DELTA_NEG = Color(255, 133, 133)
local POT_MARKER_COL = Color(255, 255, 255, 238)
local WHITE_INK = Color(255, 255, 255)

local MAX_ATTS = 12
local CATALOG_CARD_W = 448
local CATALOG_CARD_H = 100
local CATALOG_GAP_Y = 16
local OPTION_CARD_W = 448
local OPTION_CARD_H = 78
local OPTION_GAP_Y = 8
local SQ_SIZE = 32
local SQ_GAP = 6
local SQ_PAGE_STEP = 11
local MINUS_SIGN = "−"
local BULLET_SIGN = "•"
local SEP_DOT = " · "
local CFG = {
DETAILS_INTERVAL = 0.14,
DETAILS_TIMEOUT = 5,
PREVIEW_HINT_PARTIAL = "Aperçu partiel",
PREVIEW_HINT_UNAVAILABLE = "Modèle indisponible",
ESCAPE_HOOK = "ParadoxMRP:ArmoryEscape",
ESCAPE_SUPPRESS_SECONDS = 0.12,
SCROLL_RETRY_DELAY = 0.05,
PREVIEW_RESET_TIP = "Réinitialiser la vue\n"
.. "Glisser gauche : tourner · Glisser droit : déplacer\n"
.. "Molette : zoom · Double-clic : recentrer",
}

local V2_STATS = {
{key = "damage", label = "Dégâts", invert = false, fmt = "int", x = 32, y = 568},
{key = "precision", label = "Précision", invert = false, fmt = "pct", x = 452, y = 568},
{key = "recoil", label = "Recul", invert = true, fmt = "dec1", x = 32, y = 626},
{key = "rpm", label = "Cadence", invert = false, fmt = "rpm", x = 452, y = 626},
}

local ALL_DELTA_STATS = {
{key = "damage", label = "Dégâts", invert = false},
{key = "precision", label = "Précision", invert = false},
{key = "recoil", label = "Recul", invert = true},
{key = "rpm", label = "Cadence", invert = false},
{key = "mobility", label = "Mobilité", invert = false},
{key = "adsTime", label = "Visée", invert = true},
}

local OPTION_TITLE_ROLES = {"f4Post", "f4Long"}
local OPTION_STATUS_ROLES = {"body", "f4Long"}
local CATALOG_TITLE_ROLES = {
{role = "heading", maxLines = 1},
{role = "action", maxLines = 2},
{role = "f4Long", maxLines = 2},
}
local DETAIL_TITLE_ROLES = {
{role = "display", maxLines = 1},
{role = "f4Title40", maxLines = 1},
{role = "action", maxLines = 2},
{role = "f4Long", maxLines = 2},
}
local ORPHAN_WORDS = {["&"] = true, ["+"] = true, de = true, du = true, et = true}


do



local backFits = {
{base="#8EHFFDBBB@>##;EFFEC?==:",[9]={"############<>##########","########################"},[11]={"#############6##########","########################","########################"},[12]={"#############9##########","#############9##########","########################"},[14]={"#############7##########","########################","########################"},[15]={"#BIQVWV########SWXXU####","##OSUVT########QW[ZT####","########################"},[18]={"###M###########LM#######","########################","########################"},[19]={"#;GLNMK#######>JLOMKA?##","########################"},[20]={"########C############@##","########################"},[21]={"#######HLLIC#########OPL","########################"},[22]={"######################>>","########################"}},
{base="#;BEEEEBB@=<##<DFGGD?=9;",[8]={"########################","##FJJJJG######@HKLKIF###"},[9]={"########################","########LLJ#########DKKF"}},
{base="#7BDCBADDA>?##=CDBCAA?;<",[3]={"########################","########################","########################","#############2##########","#############2##########","########################","########################"},[4]={"########################","############75##########","#############4##########"},[7]={"########################","#8DFFDC#######>DFEFE####"},[9]={"########################","#:LOOOO#######=NPOON####","#:KOOON########NPVYW####"},[10]={"########################","########################","####WX###########WV#####"},[12]={"########################","#######FGE?A##########?C"},[14]={"########EB?@########A@##","########EB?@########A@##","######################;="}},
{base="#<BDDDEB?A>9#?CDDFEC9661",[6]={"########################","#BEFFGGE####2CFFGHHF####","#CFGGGGD#####CFGGHHD####","#CFGGGGGKKHC#CFGGHHDGE93","#CFGGGGDEF###CFGGHHD<<##","#BEFFGGE####2CFFGHHF####","#BEFFGGGNLHC2CFFGHHFKE93","#BEFFGGEFF##2CFFGHHF@<##"},[12]={"########################","#######EGE##########B###"}},
{base="#<BDDDEB?A>9#?CDDFEC9661",[6]={"########################","#AEFFGED####/BEFFGFD####","#DHKKJHD####7EJKKJHE####","#DHKKJHINKHC7EJKKJHEIE93","#DHKKJHDEF##7EJKKJHE?<##","#AEFFGED####/BEFFGFD####","#AEFFGEINKHC/BEFFGFDIE93","#AEFFGEDEF##/BEFFGFD?<##"},[12]={"########################","#######EGE##########B###"}},
{base="#<BDDDFDAB?9#?CDDFFE<961",[6]={"########################","#BEFFGHG####2CFFGIJH####","#CFGGGHE#####CGGHHIG####","#CFGGGHHMLIE#CGGHHIGIF:5","#CFGGGHEFG###CGGHHIG><##","#BEFFGHG####2CFFGIJH####","#BEFFGHHNMIE2CFFGIJHNG:5","#BEFFGHGGG##2CFFGIJHC=##"},[12]={"########################","#######FHG##########E###"}},
{base="#DFGGGGD?A>99DGGGHHD9661"},
{base="6DHIJKJF?A>9;EHJKLJF9661"},
{base="#DFGGGHFAB?99DGGHHIG<961"},
{base="#9ACDCBAB@<;##;CEFEA=;9:",[3]={"########################","########################","########################","########################","########################","########################","########################","########################","########################","########################","########################","########################","########################","#############:##########","########################","########################","#############/##########","########################","########################","#############7##########","#############-##########","########################","########################","########################","########################","########################","########################","########################"},[7]={"########################","##CIIIHF######?FJJIGD###","##INNMKH######BMQQOLF###"},[8]={"########################","########JJG#########BIG#","########################"},[9]={"########################","########################","########################","########################","########################","########################","########################","########################","########################","########################","########################","##################LNM###"}},
{base="#9ACDCBAB@<;##;CEFEA=;9:",[3]={"########################","########################","########################","########################","########################","########################","########################","########################","########################","########################","########################","########################","########################","#############7##########","########################","########################","#############1##########","########################","########################","########################","########################","########################","########################","########################","########################","########################"},[7]={"########################","##CIIIHF######?FJJIGD###"},[8]={"########################","########JJG#########BIG#"}},
{base="#;BEEEEBB@=<##<DFGGD?=9;",[3]={"########################","########################","########################","########################","########################","########################","########################","########################","########################","########################","########################","########################","########################","#############7##########","########################","########################","########################","########################","########################","########################","########################","########################","########################","#############/##########","########################","########################","#############7##########","#############/##########"},[7]={"########################","##FJJJJG######@HKLKIF###","##JPPOMJ######CNSRPNH###"},[8]={"########################","########LLJ#########DKKF","########################"},[9]={"########################","########################","########################","########################","########################","########################","########################","########################","########################","########################","########################","##################NQO###"}},
{base="#9FJKLMJC?::##EHKLLKG=87",[5]={"#############8##########","#############8##########","#############2##########","########################","#############7##########","#############/##########"},[6]={"#<#####K############I###","##KPNON#######GNRQQO####"},[7]={"###RWYXT#######TWYYVP###","###RWYXT#######TWYYVP###","########################","########################","########################","########################","##################PQN###"}},
{base="#9FJKLLHB>::##@HKLLKG=56",[3]={"########D############A##","########################"},[5]={"#######PRA##########I###","########################"},[7]={"#############;##########","########################","#############7##########","#############/##########"},[10]={"#<####MK############I###","##KPNN########GNRQQN####"},[11]={"####WWV##########UWW####","########################","#DKRWYXT#######TWYYVP###","########################","########################","########################","########################","##################PQM###"}},
{base="#<DFHGGEA?>>##@DFGGFB;9:",[7]={"#?GJKJ#HIHI###AHKKKHDCCF","########################","#?GJKJ#HIHI###AHKKKHDCCF","########################","#?GJKJ#HIHI###AHKKKHDCCF","########################"}},
{base="#>CB##B?>@>82@C###A>:93/",[9]={"#@IKKKKH#####BJKLKKH@###","########################"},[11]={"#######AEE#=########A=60","########################"},[14]={"######################5#","########################"},[16]={"########Q##########UT###","########################"}},
{base="#9DFGGFDEDA?##<DHIIFC?=>",[1]={"########################","#############4##########","#############4##########","#############4##########","#############>##########","#############>##########","#############>##########","#############>##########"},[5]={"########################","#:JKLLKG######BMNMLLH###"},[6]={"########################","##FLL##########MNMM#####"},[8]={"########################","######IPNMMJ########EMML"},[9]={"########################","########################","########################","########################","###########A###########D"},[10]={"########################","###########A###########B"}},
}
local fitsByModel = {
["models/slayxi/sunset/gendarmerie/gign/gend_gign_male_sunset_02.mdl"]=backFits[17],
["models/marnal/tenue_ru/gromsko/ru_strzyga_african.mdl"]=backFits[16],
["models/marnal/tenue_ru/gromsko/ru_strzyga_asian.mdl"]=backFits[16],
["models/marnal/tenue_ru/gromsko/ru_strzyga_greek.mdl"]=backFits[16],
["models/marnal/tenue_ru/gromsko/ru_strzyga_persian.mdl"]=backFits[16],
["models/marnal/tenue_ru/gromsko/ru_strzyga_white_01.mdl"]=backFits[16],
["models/marnal/tenue_ru/gromsko/ru_strzyga_white_02.mdl"]=backFits[16],
["models/marnal/forces_speciales_fr/african.mdl"]=backFits[1],
["models/marnal/forces_speciales_fr/asian.mdl"]=backFits[1],
["models/marnal/forces_speciales_fr/greek.mdl"]=backFits[1],
["models/marnal/forces_speciales_fr/persian.mdl"]=backFits[1],
["models/marnal/forces_speciales_fr/white_01.mdl"]=backFits[1],
["models/marnal/forces_speciales_fr/white_02.mdl"]=backFits[1],
["models/marnal/gendarmerie/gp/gp_african.mdl"]=backFits[2],
["models/marnal/gendarmerie/gp/gp_asian.mdl"]=backFits[2],
["models/marnal/gendarmerie/gp/gp_greek.mdl"]=backFits[2],
["models/marnal/gendarmerie/gp/gp_persian.mdl"]=backFits[2],
["models/marnal/gendarmerie/gp/gp_white_01.mdl"]=backFits[2],
["models/marnal/gendarmerie/gp/gp_white_02.mdl"]=backFits[2],
["models/marnal/gign/gign_body_african.mdl"]=backFits[3],
["models/marnal/gign/gign_body_asian.mdl"]=backFits[3],
["models/marnal/gign/gign_body_greek.mdl"]=backFits[3],
["models/marnal/gign/gign_body_persian.mdl"]=backFits[3],
["models/marnal/gign/gign_body_white_01.mdl"]=backFits[3],
["models/marnal/gign/gign_body_white_02.mdl"]=backFits[3],
["models/marnal/tenue_ru/ru/foret_female_1_blonde.mdl"]=backFits[4],
["models/marnal/tenue_ru/ru/foret_female_1_brune.mdl"]=backFits[4],
["models/marnal/tenue_ru/ru/foret_female_1_noire.mdl"]=backFits[4],
["models/marnal/tenue_ru/ru/foret_female_3_original.mdl"]=backFits[5],
["models/marnal/tenue_ru/ru/neige_female_1_blonde.mdl"]=backFits[4],
["models/marnal/tenue_ru/ru/neige_female_1_brune.mdl"]=backFits[4],
["models/marnal/tenue_ru/ru/neige_female_1_noire.mdl"]=backFits[4],
["models/marnal/tenue_ru/ru/neige_female_3_original.mdl"]=backFits[5],
["models/marnal/tenue_ru/ru/sable_female_1_blonde.mdl"]=backFits[4],
["models/marnal/tenue_ru/ru/sable_female_1_brune.mdl"]=backFits[4],
["models/marnal/tenue_ru/ru/sable_female_1_noire.mdl"]=backFits[4],
["models/marnal/tenue_ru/ru/sable_female_3_original.mdl"]=backFits[5],
["models/marnal/tenue_ru/ru_body_african.mdl"]=backFits[6],
["models/marnal/tenue_ru/ru_body_asian.mdl"]=backFits[6],
["models/marnal/tenue_ru/ru_body_greek.mdl"]=backFits[6],
["models/marnal/tenue_ru/ru_body_persian.mdl"]=backFits[6],
["models/marnal/tenue_ru/ru_body_white_01.mdl"]=backFits[6],
["models/marnal/tenue_ru/ru_body_white_02.mdl"]=backFits[6],
["models/marnal/tenue_ru/ru_neige_african.mdl"]=backFits[6],
["models/marnal/tenue_ru/ru_neige_asian.mdl"]=backFits[6],
["models/marnal/tenue_ru/ru_neige_greek.mdl"]=backFits[6],
["models/marnal/tenue_ru/ru_neige_persian.mdl"]=backFits[6],
["models/marnal/tenue_ru/ru_neige_white_01.mdl"]=backFits[6],
["models/marnal/tenue_ru/ru_neige_white_02.mdl"]=backFits[6],
["models/marnal/tenue_ru/ru_press/foret_female_1_blonde.mdl"]=backFits[7],
["models/marnal/tenue_ru/ru_press/foret_female_1_brune.mdl"]=backFits[7],
["models/marnal/tenue_ru/ru_press/foret_female_1_noire.mdl"]=backFits[7],
["models/marnal/tenue_ru/ru_press/foret_female_3_original.mdl"]=backFits[8],
["models/marnal/tenue_ru/ru_press/ru_body_african.mdl"]=backFits[9],
["models/marnal/tenue_ru/ru_press/ru_body_asian.mdl"]=backFits[9],
["models/marnal/tenue_ru/ru_press/ru_body_greek.mdl"]=backFits[9],
["models/marnal/tenue_ru/ru_press/ru_body_persian.mdl"]=backFits[9],
["models/marnal/tenue_ru/ru_press/ru_body_white_01.mdl"]=backFits[9],
["models/marnal/tenue_ru/ru_press/ru_body_white_02.mdl"]=backFits[9],
["models/marnal/tenue_ru/ru_sable_african.mdl"]=backFits[6],
["models/marnal/tenue_ru/ru_sable_asian.mdl"]=backFits[6],
["models/marnal/tenue_ru/ru_sable_greek.mdl"]=backFits[6],
["models/marnal/tenue_ru/ru_sable_persian.mdl"]=backFits[6],
["models/marnal/tenue_ru/ru_sable_white_01.mdl"]=backFits[6],
["models/marnal/tenue_ru/ru_sable_white_02.mdl"]=backFits[6],
["models/marnal/tenue_trfr/fr_alpin/female_1.mdl"]=backFits[10],
["models/marnal/tenue_trfr/fr_alpin/female_1_blonde.mdl"]=backFits[10],
["models/marnal/tenue_trfr/fr_alpin/female_1_noire.mdl"]=backFits[10],
["models/marnal/tenue_trfr/fr_alpin/female_3.mdl"]=backFits[11],
["models/marnal/tenue_trfr/fr_alpin_african.mdl"]=backFits[12],
["models/marnal/tenue_trfr/fr_alpin_asian.mdl"]=backFits[12],
["models/marnal/tenue_trfr/fr_alpin_greek.mdl"]=backFits[12],
["models/marnal/tenue_trfr/fr_alpin_persian.mdl"]=backFits[12],
["models/marnal/tenue_trfr/fr_alpin_white_01.mdl"]=backFits[12],
["models/marnal/tenue_trfr/fr_alpin_white_02.mdl"]=backFits[12],
["models/marnal/tenue_trfr/fr_pilot_african.mdl"]=backFits[13],
["models/marnal/tenue_trfr/fr_pilot_asian.mdl"]=backFits[13],
["models/marnal/tenue_trfr/fr_pilot_greek.mdl"]=backFits[13],
["models/marnal/tenue_trfr/fr_pilot_persian.mdl"]=backFits[13],
["models/marnal/tenue_trfr/fr_pilot_white_01.mdl"]=backFits[13],
["models/marnal/tenue_trfr/fr_pilot_white_02.mdl"]=backFits[13],
["models/marnal/tenue_trfr/fr_tank_african.mdl"]=backFits[14],
["models/marnal/tenue_trfr/fr_tank_asian.mdl"]=backFits[14],
["models/marnal/tenue_trfr/fr_tank_greek.mdl"]=backFits[14],
["models/marnal/tenue_trfr/fr_tank_persian.mdl"]=backFits[14],
["models/marnal/tenue_trfr/fr_tank_white_01.mdl"]=backFits[14],
["models/marnal/tenue_trfr/fr_tank_white_02.mdl"]=backFits[14],
["models/marnal/tenue_trfr/infanterie/female_ce_1.mdl"]=backFits[10],
["models/marnal/tenue_trfr/infanterie/female_ce_1_blonde.mdl"]=backFits[10],
["models/marnal/tenue_trfr/infanterie/female_ce_1_noire.mdl"]=backFits[10],
["models/marnal/tenue_trfr/infanterie/female_ce_3.mdl"]=backFits[11],
["models/marnal/tenue_trfr/infanterie/female_da_1.mdl"]=backFits[10],
["models/marnal/tenue_trfr/infanterie/female_da_1_blonde.mdl"]=backFits[10],
["models/marnal/tenue_trfr/infanterie/female_da_1_noire.mdl"]=backFits[10],
["models/marnal/tenue_trfr/infanterie/female_da_3.mdl"]=backFits[11],
["models/marnal/tenue_trfr/infanterie/fr_ce_african.mdl"]=backFits[12],
["models/marnal/tenue_trfr/infanterie/fr_ce_asian.mdl"]=backFits[12],
["models/marnal/tenue_trfr/infanterie/fr_ce_greek.mdl"]=backFits[12],
["models/marnal/tenue_trfr/infanterie/fr_ce_persian.mdl"]=backFits[12],
["models/marnal/tenue_trfr/infanterie/fr_ce_white_01.mdl"]=backFits[12],
["models/marnal/tenue_trfr/infanterie/fr_ce_white_02.mdl"]=backFits[12],
["models/marnal/tenue_trfr/infanterie/fr_da_african.mdl"]=backFits[12],
["models/marnal/tenue_trfr/infanterie/fr_da_asian.mdl"]=backFits[12],
["models/marnal/tenue_trfr/infanterie/fr_da_greek.mdl"]=backFits[12],
["models/marnal/tenue_trfr/infanterie/fr_da_persian.mdl"]=backFits[12],
["models/marnal/tenue_trfr/infanterie/fr_da_white_01.mdl"]=backFits[12],
["models/marnal/tenue_trfr/infanterie/fr_da_white_02.mdl"]=backFits[12],
["models/marnal/tenue_trfr/officier/african.mdl"]=backFits[15],
["models/marnal/tenue_trfr/officier/asian.mdl"]=backFits[15],
["models/marnal/tenue_trfr/officier/greek.mdl"]=backFits[15],
["models/marnal/tenue_trfr/officier/persian.mdl"]=backFits[15],
["models/marnal/tenue_trfr/officier/white_01.mdl"]=backFits[15],
["models/marnal/tenue_trfr/officier/white_02.mdl"]=backFits[15],
}

local gearFits = {press_vest="#CHIIHE######2FJKJIF>###"}

local bagFits = {
felin={male={-3,5.7,-8.48,0.06,0},female={-3,5.7,-7.66,0,0}}, crusader={male={-3,3.6,-12.36,0,-0.06},female={-3,3.6,-11.14,0,-0.06}}, gign={male={1,4.3,-7.6,0,0}},
kit2={male={1,5.7,-9.2,0,0}}, kit3={male={1,5.7,-9,0,0}}, kit4={male={1,5.7,-9.4,0,0}}, kit5={male={1,5.7,-8.7,0,0}},
beta={male={3,3.6,-7.57,0,0.06},female={3,3.6,-7.4,0,0}}, attaka={male={3,4.3,-10.8,0,0},female={3,3.6,-10.25,0,0}},
strzyga={male={3,4.3,-7.04,0,0.06}}
}
local bodyBags = {

{"/slayxi/",6,false,"kit2","kit3","kit4","kit5"},
{"/infanterie/",10,"felin","crusader"}, {"/fr_alpin",10,"felin","crusader"},
{"/gendarmerie/",11,"felin","crusader"}, {"/gign/",11,"gign","gign"},

{"/ru_strzyga_",15,zero="strzyga"}
}
local function flank(ply,model,separate)
local name = separate
for _,row in ipairs(bodyBags) do
if string.find(model,row[1],1,true) then
local value = ply:GetBodygroup(row[2])
name = name or value == 0 and row.zero or value > 0 and row[2+value]
break
end
end
local fit = bagFits[name]
return fit and (string.find(model,"female",1,true) and fit.female or fit.male), name
end



local tubeShape = {
marnal_at4 = {half=21.2, raise=5, roll=math.rad(-12), modes={{-25,-2,-0.75},{-25,2,0.75}}},
marnal_rpg26 = {half=18, roll=math.rad(90), modes={{-25,0,0},{-33,0,1.5}}},
}
local STATIONS, NONE, REACH = 12, -9, 2.5
local PRESS, PRESS_MAX = 0.6, 1
local function addFit(profile,encoded,mode)
if not encoded then return end
for i = 1,STATIONS do
local code = string.byte(encoded,(mode-1)*STATIONS+i)
if code > 35 then profile[i] = math.max(profile[i],(code-35)/4-4) end
end
end

local function support(profile,half)
local step, best, depth, slope = 2*half/STATIONS
for n = -20,20 do
local b, top = n*0.02, NONE*10
for i = 1,STATIONS do
if profile[i] > NONE then top = math.max(top,profile[i]-b*((i-0.5)*step-half)) end
end
for k = 0,5 do
local a, cost = top-PRESS-(PRESS_MAX-PRESS)*k/5, 6*math.abs(b)
for i = 1,STATIONS do
local gap = REACH
if profile[i] > NONE then gap = a+b*((i-0.5)*step-half)-profile[i] end
cost = cost+math.Clamp(gap,0,REACH)+3*math.max(-gap-PRESS,0)
end
if not best or cost < best-0.000001 then best, depth, slope = cost, a, b end
end
end
return best, depth, slope
end
local poseCache = {}
local function orient(shape,long,out)
long:Normalize()
out = out-long*out:Dot(long)
out:Normalize()
local side = out:Cross(long)
local c, s = math.cos(shape.roll), math.sin(shape.roll)
local matrix = Matrix()
matrix:SetForward(-long)
matrix:SetRight(side*s-out*c)
matrix:SetUp(out*s+side*c)
return matrix:GetAngles()
end
local function backPose(ply,class)
local model = string.lower(ply:GetModel() or "")
local shape, fit = tubeShape[class], fitsByModel[model]
local uniforms = ParadoxMRP.Uniforms
local gear = uniforms and uniforms.Gear
local worn = gear and uniforms.Accessories and uniforms.Accessories.ReadEntity(ply)
worn = gear and gear.Effective(model,istable(worn) and worn.equipment) or {}
local separate = gear and gear.Items[worn.bag]
local vest = worn.vest == "press_vest"
local info = gear and gear.Profile(model)
local bag, name = flank(ply,model,separate and separate.base)
local parts, key = {}, class..model
if bag then
key = key.."|"..name
local known = poseCache[key]
if not known then
known = {pos=Vector(bag[1],-bag[2],bag[3]), ang=orient(shape,Vector(-1,bag[4],0),Vector(0,-1,-0.5))}
poseCache[key] = known
end
return known.pos, known.ang
end
if fit then
parts[1] = fit.base
for group,values in pairs(fit) do
if group ~= "base" then
local value = ply:GetBodygroup(group)

if vest and info then
if info.pilot then value = group == 6 and 0 or group == 7 and 2 or value
else value = group == 10 and 0 or group == 11 and 3 or value end
end
parts[#parts+1] = values[value+1]
key = key.."|"..group.."="..value
end
end
end
if vest then
parts[#parts+1] = gearFits.press_vest
key = key.."|vest"
end
local known = poseCache[key]
if known then return known.pos, known.ang end
local best, depth, slope, mode
for i,candidate in ipairs(shape.modes) do
local profile = {}
for s = 1,STATIONS do profile[s] = fit and NONE or 6 end
for _,encoded in ipairs(parts) do addFit(profile,encoded,i) end
local cost, a, b = support(profile,shape.half)
if not best or cost < best then best, depth, slope, mode = cost, a, b, candidate end
end

local lean = math.rad(mode[1])
known = {pos=Vector(mode[2],-depth,mode[3]), ang=orient(shape,Vector(-math.cos(lean),-slope,-math.sin(lean)),Vector(0,-1,0))}
known.pos = known.pos+known.ang:Forward()*(shape.raise or 0)
poseCache[key] = known
return known.pos, known.ang
end

local function fitted(ply,class)
local cache = ply.mrpBackPose
if not cache or cache.class ~= class or cache.model ~= ply:GetModel() or cache.untilTime < CurTime() then
cache = {class=class, model=ply:GetModel(), untilTime=CurTime()+0.5}
cache.pos, cache.ang = backPose(ply,class)
ply.mrpBackPose = cache
end
return cache.pos, cache.ang
end
local Swap = MARNAL_TUBE
Swap.BackPose = fitted
local backModels = {}
hook.Add("PostPlayerDraw","MRP.ArmoryBackTube",function(ply)
local pos, ang, class = Swap.Carried(ply)
class = class or ply:GetNW2String("MRP.BackTube","")
if not A.Tubes[class] or not ply:Alive() or ply:GetNoDraw() then return end
if EyePos():DistToSqr(ply:GetPos()) > 3600*3600 or ply:InVehicle() then return end
local bone = ply:LookupBone("ValveBiped.Bip01_Spine2")
local spine = bone and ply:GetBoneMatrix(bone)
if not spine then return end
local mdl = backModels[class]
if not IsValid(mdl) then
mdl = ClientsideModel(A.Tubes[class].model,RENDERGROUP_OPAQUE)
if not IsValid(mdl) then return end
mdl:SetNoDraw(true)
if Swap.Scale[class] then mdl:SetModelScale(Swap.Scale[class],0) end
backModels[class] = mdl
end
if not pos then
local fit, fitAng = fitted(ply,class)
pos, ang = LocalToWorld(fit,fitAng,spine:GetTranslation(),spine:GetAngles())
end
local origin = LocalToWorld(-Swap.Pivot[class],angle_zero,pos,ang)
mdl:SetPos(origin)
mdl:SetAngles(ang)
mdl:SetupBones()
mdl:DrawModel()
end)
hook.Add("OnReloaded","MRP.RemoveBackModels",function()
for _,mdl in pairs(backModels) do if IsValid(mdl) then mdl:Remove() end end
end)
end
hook.Add("HUDPaint","MRP.DrawTube",function()
local ply = LocalPlayer()
if not IsValid(ply) then return end
local start = ply:GetNW2Float("MRP.DrawTube",0)
if start <= 0 then return end
local left = (MARNAL_TUBE.Times[ply:GetNW2String("MRP.BackTube","")] or MARNAL_TUBE.Times.marnal_rpg26).swap - (CurTime()-start)
if left > 0 then
draw.SimpleText(string.format("Second tube · %.1f s", left),"Trebuchet24",ScrW()/2,ScrH()*0.7,color_white,TEXT_ALIGN_CENTER)
end
end)


local SLOTS = {
{id = "primary", name = "Principale", y = 64, h = 144, isWeapon = true},
{id = "secondary", name = "Secondaire", y = 220, h = 144, isWeapon = true},
{id = "special", name = "Gadget 01", y = 376, h = 94, isWeapon = false},
{id = "utility", name = "Gadget 02", y = 482, h = 94, isWeapon = false},
{id = "utility2", name = "Gadget 03", y = 588, h = 94, isWeapon = false},
}

local window, renderPage, back, handleEscape
local scale = 1
local escWasDown = false
local wasGameUIOpen = false
local escSuppressUntil = 0

local function u(value)
return math.floor(value * scale + 0.5)
end

local function upper(text)
return ParadoxMRP.F4._cl.upper(text)
end

local function fit(text, font, width)
return T.FitText(text, T.Font(font), u(width))
end

local function money(value)
return ParadoxMRP.FormatMoney(value, LocalPlayer())
end

local function activePaletteID()
return ParadoxMRP.Palettes.GetActiveID()
end

local function accent()
return accents[activePaletteID()] or accents.blue
end

local function sqPalette()
return squarePalettes[activePaletteID()] or squarePalettes.blue
end

local function validIcon(name)
if isstring(name) and UI.Icons and UI.Icons[name] then return name end

return "settings"
end

local function isOrphanWord(word)
if word == "à" or word == "À" then return true end

return ORPHAN_WORDS[string.lower(word)] == true
end

local function utf8Chars(str)
local chars, i, n = {}, 1, #str

while i <= n do
local b = string.byte(str, i)
local len = b < 128 and 1 or (b < 224 and 2 or (b < 240 and 3 or 4))
local ch = string.sub(str, i, math.min(n, i + len - 1))

if #chars > 0 and len == 2 and (b == 0xCC or b == 0xCD) then
chars[#chars] = chars[#chars] .. ch
else
chars[#chars + 1] = ch
end

i = i + len
end

return chars
end

local function splitWords(text)
local words = {}

for word in string.gmatch(text, "%S+") do
words[#words + 1] = word
end

return words
end

local function bestTwoLineSplit(words, role, limit)
local bestLeft, bestRight, bestOrphan, bestDiff, bestFirstLonger

for k = 1, #words - 1 do
local left = table.concat(words, " ", 1, k)
local right = table.concat(words, " ", k + 1, #words)
local wL, wR = T.TextWidth(left, role), T.TextWidth(right, role)

if wL <= limit and wR <= limit then
local nextWord = words[k + 1]
local orphan = isOrphanWord(words[k])
or nextWord == "&" or nextWord == "+"
or (k == 1 and isOrphanWord(words[1]))
or (k + 1 == #words and isOrphanWord(words[#words]))
local diff = math.abs(wL - wR)
local firstLonger = wL >= wR
local better = not bestLeft
or (not orphan and bestOrphan)
or (orphan == bestOrphan and diff < bestDiff)
or (orphan == bestOrphan and diff == bestDiff and firstLonger and not bestFirstLonger)

if better then
bestLeft, bestRight = left, right
bestOrphan, bestDiff, bestFirstLonger = orphan, diff, firstLonger
end
end
end

if bestLeft then return {bestLeft, bestRight} end

return nil
end

local function splitLongWord(word, role, limit, outLines)
local chars = utf8Chars(word)
local current = ""

for i = 1, #chars do
local trial = current .. chars[i]

if current ~= "" and T.TextWidth(trial, role) > limit then
outLines[#outLines + 1] = current
current = chars[i]
else
current = trial
end
end

if current ~= "" then outLines[#outLines + 1] = current end
end

local function greedyWrap(words, role, limit)
local outLines, current = {}, ""

for i = 1, #words do
local word = words[i]
local candidate = current == "" and word or (current .. " " .. word)

if T.TextWidth(candidate, role) <= limit then
current = candidate
else
if current ~= "" then
outLines[#outLines + 1] = current
current = ""
end

if T.TextWidth(word, role) <= limit then
current = word
else
splitLongWord(word, role, limit, outLines)
end
end
end

if current ~= "" then outLines[#outLines + 1] = current end

return outLines
end

local function composeLines(text, roles, maxWidthPx)
local firstEntry = roles[1]
local fallbackRole = istable(firstEntry) and firstEntry.role or firstEntry
local clean = string.Trim(tostring(text or ""))

if clean == "" then return {role = fallbackRole, lines = {""}} end

local limit = math.max(1, math.floor(maxWidthPx) - 2)
local words = splitWords(clean)
local lastRole = fallbackRole

for i = 1, #roles do
local entry = roles[i]
local role = istable(entry) and entry.role or entry
local maxL = istable(entry) and entry.maxLines or 2
lastRole = role

if T.TextWidth(clean, role) <= limit then
return {role = role, lines = {clean}}
end

if maxL >= 2 and #words >= 2 then
local pair = bestTwoLineSplit(words, role, limit)

if pair then return {role = role, lines = pair} end
end
end

return {role = lastRole, lines = greedyWrap(words, lastRole, limit)}
end

local function paintLines(composed, xPx, singleY, firstY, stepY, color, align)
local lines = composed.lines
local role = composed.role
local ax = align or 0

if #lines == 1 then
T.DrawText(lines[1], role, xPx, u(singleY), color, ax, 1)

return
end

for i = 1, #lines do
T.DrawText(lines[i], role, xPx, u(firstY + (i - 1) * stepY), color, ax, 1)
end
end

local function place(p, x, y, w, h)
UI.Place(p, u(x), u(y), u(w), u(h))

return p
end

local function panel(parent, x, y, w, h)
return place(vgui.Create("EditablePanel", parent), x, y, w, h)
end

local function label(parent, text, font, x, y, w, h, color, align)
local l = ParadoxMRP.F4._cl.label(parent, fit(text, font, w), font, u(x), u(y), u(w), u(h), color, align)
l:SetMouseInputEnabled(false)

return l
end

local function button(parent, text, x, y, w, h, variant, click)
local b = place(T.LayoutButton(parent), x, y, w, h)
b:SetText(text)
b.paradoxVariant = variant

if variant == "primary" then
b:SetContentAlignment(4)
b:SetTextInset(u(16), 0)
end

b:SetEnabled(click ~= nil)
b.DoClick = click or function() end

return b
end

local function scroll(parent, x, y, w, h)
return ParadoxMRP.F4._cl.scroll(parent, u(x), u(y), u(w), u(h))
end

local function paintCard(self, w, h, active, slot, free)
local hot = self:IsHovered() or self:HasFocus()
local colors = accent()

if free and not active then
R.Rect(0, 0, w, h, 0, sheetBottom)
else
R.Gradient(0, 0, w, h, 0, active and colors[1] or cardStart, active and colors[2] or cardEnd, false)
end

if hot then R.Rect(0, 0, w, h, 0, C.goldLight) end

if hot or active or slot then
local borderCol = hot and C.gold or (active and (slot and colors[4] or C.gold) or C.border)
local borderSize = (active and not slot) and math.max(2, u(2)) or 1
R.Outline(0, 0, w, h, 0, borderCol, borderSize)
end

return true
end

local function row(parent, height, active, click)
local b = T.LayoutButton(parent)
b:SetText("")
b:Dock(TOP)
b:DockMargin(0, 0, 0, u(12))
b:SetTall(u(height))
b.Paint = function(self, w, h) return paintCard(self, w, h, active) end
b.DoClick = click

return b
end

local function image(parent, item, x, y, w, h)
local mat = A.Thumbnail(item)
local p = panel(parent, x, y, w, h)
p:SetMouseInputEnabled(false)
p.Paint = function(_, pw, ph)
if item.category == "medical" or (item.class == A.FieldKit and not mat) then
local size = u(24)
UI.Icon("medic", (pw - size) / 2, (ph - size) / 2, size, C.text)
else
R.Gradient(0, 0, pw, ph, 0, tileLight, tileShade, true)
A.DrawThumbnail(mat, 0, 0, pw, ph)
end
end
end

local function searchField(parent, placeholder, initial, changed, onBlur, onEscape)
local e = UI.SearchEntry(parent, placeholder, true)
local frame = e:GetParent()
frame:Dock(NODOCK)
place(frame, 0, 64, 460, 44)
T.StyleSearch(frame, u)
e:SetText(initial)
e:SetDrawLanguageID(false)
e.OnValueChange = function(_, text) changed(text) end

local escaping = false

if onBlur then
local prevLose = e.OnLoseFocus
e.OnLoseFocus = function(self)
if prevLose then prevLose(self) end

if not escaping then onBlur() end
end
end

if onEscape then
local prevKey = e.OnKeyCodeTyped
e.OnKeyCodeTyped = function(self, code)
if code == KEY_ESCAPE then
escaping = true
self:KillFocus()
escaping = false
onEscape()

return true
end

if prevKey then return prevKey(self, code) end
end
end

return e
end

local function cost(item)
local price = money(item.price)

if item.paymentSource == "regiment" then return price .. " · Régiment" end

return price
end

local function slotType(key)
return (key == "utility2" or key == "special") and "utility" or key
end

local function isAvailableState(state)
return state == "owned" or state == "buy" or state == "funds_locked"
end

local function isSearchFocused()
local focus = vgui and vgui.GetKeyboardFocus and vgui.GetKeyboardFocus()

return IsValid(focus) and focus.GetClassName and focus:GetClassName() == "TextEntry"
end

local scrollCtrl = {}

do
local function cancelPending(targetPanel)
if IsValid(targetPanel) then targetPanel.mrpPendingScroll = nil end
end

local function forceLayout(targetPanel)
local host = targetPanel:GetParent()

if IsValid(host) then host:InvalidateLayout(true) end

targetPanel:InvalidateLayout(true)

local canvas = targetPanel:GetCanvas()

if IsValid(canvas) then
canvas:InvalidateLayout(true)

for _, child in ipairs(canvas:GetChildren()) do
if IsValid(child) then child:InvalidateLayout(true) end
end

canvas:SizeToChildren(false, true)
canvas:InvalidateLayout(true)
end

targetPanel:InvalidateLayout(true)
end

local function apply(targetPanel)
if not IsValid(targetPanel) or not isnumber(targetPanel.mrpPendingScroll) then return false end
if targetPanel.mrpApplyingScroll then return false end

local vbar = targetPanel:GetVBar()

if not IsValid(vbar) then return false end

if vbar.Dragging then
targetPanel.mrpPendingScroll = nil

return true
end

local canvasSize = vbar.CanvasSize or 0

if not vbar.Enabled or canvasSize <= 0 then return false end

local target = math.Clamp(targetPanel.mrpPendingScroll, 0, canvasSize)
targetPanel.mrpApplyingScroll = true
vbar:SetScroll(target)

local canvas = targetPanel:GetCanvas()

if IsValid(canvas) then canvas:SetY(vbar:GetOffset()) end

targetPanel.mrpApplyingScroll = false
targetPanel.mrpScrollApplied = true

return true
end

local function wrapCancel(target, listPanel, method)
if not IsValid(target) then return end

local prev = target[method]
target[method] = function(self, ...)
cancelPending(listPanel)

if prev then return prev(self, ...) end
end
end

local function bindPanel(targetPanel)
if targetPanel.mrpScrollBound then return end

targetPanel.mrpScrollBound = true
wrapCancel(targetPanel, targetPanel, "OnMouseWheeled")

local vbar = targetPanel:GetVBar()

if IsValid(vbar) then
wrapCancel(vbar, targetPanel, "OnMouseWheeled")
wrapCancel(vbar, targetPanel, "OnMousePressed")
wrapCancel(vbar.btnGrip, targetPanel, "OnMousePressed")
end

local prevLayout = targetPanel.PerformLayout
targetPanel.PerformLayout = function(self, w, h)
if prevLayout then prevLayout(self, w, h) end

if isnumber(self.mrpPendingScroll) then apply(self) end
end
end

function scrollCtrl.read(list)
if not IsValid(list) then return nil end
if isnumber(list.mrpPendingScroll) then return list.mrpPendingScroll end

local vbar = list:GetVBar()

if not IsValid(vbar) then return nil end

return vbar:GetScroll()
end

function scrollCtrl.reset(list)
if not IsValid(list) then return end

list.mrpPendingScroll = nil
list.mrpScrollApplied = false

local vbar = list:GetVBar()

if IsValid(vbar) then vbar:SetScroll(0) end

local canvas = list:GetCanvas()

if IsValid(canvas) then canvas:SetY(0) end
end

function scrollCtrl.restore(list, position)
if not IsValid(list) or not isnumber(position) or position <= 0 then return end

list.mrpPendingScroll = position
list.mrpScrollApplied = false
bindPanel(list)
forceLayout(list)
apply(list)

timer.Simple(0, function()
if not IsValid(list) or not isnumber(list.mrpPendingScroll) then return end

forceLayout(list)
apply(list)
end)

timer.Simple(CFG.SCROLL_RETRY_DELAY, function()
if not IsValid(list) or not isnumber(list.mrpPendingScroll) then return end

if not list.mrpScrollApplied then forceLayout(list) end

apply(list)
list.mrpPendingScroll = nil
end)
end
end

local function captureActiveScroll(root)
if root.configs then return end

if root.custom then
local pos = scrollCtrl.read(root.attList)

if pos ~= nil then root.attScroll = pos end
else
local pos = scrollCtrl.read(root.catList)

if pos ~= nil then root.scroll = pos end
end
end

local function buildRequirementsTooltip(info)
if not istable(info) then return nil end

local lines = {}

if info.rank then
local ranks = ParadoxMRP.Ranks
local group = ranks and ranks.GetGroup and ranks.GetGroup(info.group)
local grade = group and group.ranks and group.ranks[info.rank]
local mark = info.met and "✓ " or "✗ "
lines[#lines + 1] = mark .. "Grade · " .. (grade and grade.name or ("Grade " .. info.rank))
end

for _, entry in ipairs(info.lines or {}) do
local mark = entry[2] and "✓ " or "✗ "
lines[#lines + 1] = mark .. tostring(entry[1] or "")
end

if #lines == 0 then return nil end

return table.concat(lines, "\n")
end

local function compactLockReason(item)
if item.state == "rank_locked" then
return item.reason ~= "" and item.reason or "Grade requis"
end

if item.state == "training_locked" then return "Brevet requis" end

if item.state == "level_locked" then
return item.reason ~= "" and item.reason or "Niveau requis"
end

if item.state == "echelon_locked" then
return item.reason ~= "" and item.reason or "Échelon requis"
end

if item.state == "funds_locked" then
return item.paymentSource == "regiment" and "Trésorerie insuffisante" or "Solde insuffisant"
end

if item.state == "shop_locked" then return "Boutique" end

if item.state == "job_locked" then return "Spécialité requise" end

return item.reason ~= "" and item.reason or "Verrouillé"
end

local function fundsMissingText(root, product)
local data = root.data
local isReg = product.paymentSource == "regiment"
local balance = data and (isReg and data.regimentMoney or data.money) or 0
local missing = math.max(0, (tonumber(product.price) or 0) - balance)

if missing > 0 then
local prefix = isReg and "Trésorerie insuffisante · Manque " or "Fonds insuffisants · Manque "

return prefix .. money(missing)
end

return isReg and "Trésorerie insuffisante" or "Fonds insuffisants"
end

local function status(item)
local free = A.Tubes[item.class] or item.class == "weapon_marnal_laser" or item.class == A.Igla or item.class == A.FieldKit
or item.class == ParadoxMRP.Parachute.Class
if free and item.state ~= "owned" then return compactLockReason(item), C.muted end
if free then return "Gratuit", C.goldHover end
if item.category == "medical" then return "Déjà porté", C.goldHover end

if item.state == "owned" then return "Acquis", C.goldHover end

if item.state == "buy" then return cost(item), C.text end

return compactLockReason(item), C.muted
end

local function localizedOptionName(id, attExtra)
if attExtra and isstring(attExtra.name) and attExtra.name ~= "" then return attExtra.name end

local weaponsMod = ParadoxMRP.Weapons
local info = weaponsMod and weaponsMod.GetAttachmentInfo and weaponsMod.GetAttachmentInfo(id)

if info and isstring(info.name) and info.name ~= "" then return info.name end

return id
end

local function collectLocalOptions(group, extras, filterByExtras)
local opts = {}

for _, opt in ipairs(group.options or {}) do
local extra = filterByExtras and extras[opt.id] or nil

if not filterByExtras or extra then
opts[#opts + 1] = {
id = opt.id,
name = localizedOptionName(opt.id, extra),
state = "loading",
price = extra and extra.price or 0,
minLevel = extra and extra.minLevel or 1,
paymentSource = extra and extra.paymentSource or "personal",
}
end
end

return opts
end

local function buildLocalGroups(root, class)
if not class or class == "" then return {} end

local extras = root.data and root.data.attachmentsByID
local filterByExtras = istable(extras) and next(extras) ~= nil
local rawGroups = isfunction(A.Groups) and A.Groups(class) or {}
local out = {}

for _, group in ipairs(rawGroups) do
local opts = collectLocalOptions(group, extras, filterByExtras)

if #opts > 0 then
out[#out + 1] = {
index = group.index,
name = group.name,
slotKey = group.slotKey,
icon = group.icon,
options = opts,
}
end
end

return out
end

local function resolveWeaponGroups(root, class)
if not class or class == "" then return {}, true end

local entry = root.detailsByClass and root.detailsByClass[class]

if entry then return entry.groups, entry.rev == root.stateRev, true end

local cache = root.localGroupsByClass

if not cache then
cache = {}
root.localGroupsByClass = cache
end

local localGroups = cache[class]

if not localGroups then
localGroups = buildLocalGroups(root, class)
cache[class] = localGroups
end

return localGroups, false, false
end

local function slotOptionName(group, choice)
if not choice then return "Aucun" end

for _, option in ipairs(group.options or {}) do
if option.id == choice then return option.name end
end

return localizedOptionName(choice, nil)
end

local function isGroupUnavailable(group, choice, isAuth)
if choice or not isAuth then return false end

local opts = group.options or {}

if #opts == 0 then return true end

for _, option in ipairs(opts) do
if option.state == "owned" or option.state == "buy" then return false end
end

return true
end

local function groupUnavailableReason(group)
for _, option in ipairs(group.options or {}) do
if isstring(option.reason) and option.reason ~= "" then return option.reason end
end

return "Indisponible"
end

local function needsDetailsFetch(root, class)
if not class or class == "" then return false end

local item = root.data and root.data.byClass and root.data.byClass[class]

if not item or item.category == "medical" then return false end

local entry = root.detailsByClass and root.detailsByClass[class]

if entry and entry.rev == root.stateRev then return false end

local req = root.detailsRequested and root.detailsRequested[class]

if req and req.rev == root.stateRev and RealTime() - req.at < CFG.DETAILS_TIMEOUT then return false end

return true
end

local function nextDetailsClass(root)
if needsDetailsFetch(root, root.choice) then return root.choice end

for _, slot in ipairs(SLOTS) do
local saved = root.items and root.items[slot.id]

if saved and needsDetailsFetch(root, saved.class) then return saved.class end
end

return nil
end

local function stripDisabledSkinsFromItems(items)
if not istable(items) then return end

local skinsEnabled = A.AreWeaponSkinsEnabled()

for key, entry in pairs(items) do
if istable(entry) and A.RetiredWeapons[entry.class] then
items[key] = nil
elseif istable(entry) and istable(entry.attachments) then
for groupKey, attID in pairs(entry.attachments) do
if A.IsRetiredCamo(attID) or A.IsSetAside(attID) or (not skinsEnabled and A.IsSkinAttachment(attID)) then
entry.attachments[groupKey] = nil
end
end
end
end
end

local function syncLoadoutAttachments(root, item)
local saved = root.items[root.slot]

if saved and saved.class == item.class then
saved.attachments = table.Copy(root.selected)
end
end

local function purchase(root, item, offer, autoMountSlot, autoMountGroupKey)
local product = offer or item

local function confirm()
if not IsValid(root) or LocalPlayer():GetChar() ~= root.character then return end

if offer and autoMountSlot and autoMountGroupKey then
root.pendingAutoMount = {
slot = autoMountSlot,
class = item.class,
groupKey = autoMountGroupKey,
id = offer.id,
}
end

net.Start("ParadoxMRP:ArmoryAction")
net.WriteString(offer and "buy_attachment" or "buy_weapon")
net.WriteString(item.class)
net.WriteString(offer and offer.id or "")
net.SendToServer()
end

if product.price == 0 then return confirm() end

root.confirmModal = T.Confirm("Confirmer l’achat", product.name .. " · " .. cost(product), confirm)
end

local function sendLoadout(root, action, index, name)
if not IsValid(root) or LocalPlayer():GetChar() ~= root.character then return end

local raw = util.TableToJSON({name = name, items = root.items}, false)

if not raw or #raw > 4096 then
captureActiveScroll(root)
root.notice = "Configuration trop volumineuse."
renderPage(root)

return
end

net.Start("ParadoxMRP:ArmoryLoadout")
net.WriteString(action)
net.WriteUInt(index, 2)
net.WriteString(raw)
net.SendToServer()
end

local function selectItem(root, item)
local saved = root.items[root.slot]
local nextClass = item and item.class

if root.choice ~= nextClass then
root.camera = nil
root.weaponPotentialCache = nil
end

root.choice = nextClass
root.selected = saved and saved.class == root.choice and table.Copy(saved.attachments or {}) or {}
root.group, root.groupIndex, root.pendingOffer, root.notice = nil, nil, nil, nil
root.pendingAutoMount = nil
root.attQuery, root.attScroll = "", nil
end

local function pickDefaultSlotItem(weapons, slotKey)
local fallback

for _, v in ipairs(weapons) do
if v.slot == slotKey then
fallback = fallback or v

if v.state == "owned" then return v end
end
end

return fallback
end

local function chooseSlot(root, id)
root.slot, root.query, root.custom = id, "", false
root.category, root.scroll = nil, nil
root.pendingOffer, root.pendingAutoMount = nil, nil
root.attQuery, root.attScroll = "", nil

local saved = root.items[id]
local item = saved and root.data.byClass[saved.class] or pickDefaultSlotItem(root.data.weapons, slotType(id))

selectItem(root, item)
end

local function openAttachmentGroup(root, slotID, item, groupPos, groupIdx)
local sameClass = root.choice == item.class
local saved = root.items[slotID]

if root.slot == slotID then
if not root.custom then captureActiveScroll(root) end
else
root.scroll = nil
end

root.slot = slotID
root.custom = true
root.configs = false
root.notice = nil
root.pendingOffer = nil
root.attQuery = ""
root.attScroll = nil

if not sameClass then
root.camera = nil
root.weaponPotentialCache = nil
end

root.choice = item.class
root.selected = saved and saved.class == item.class and table.Copy(saved.attachments or {}) or {}
root.group = groupPos
root.groupIndex = groupIdx
renderPage(root)
end

local function storeItem(root, item)
captureActiveScroll(root)

for id, current in pairs(root.items) do
if current.class == item.class or (A.Tubes[item.class] and A.Tubes[current.class]) then root.items[id] = nil end
end

root.items[root.slot] = {class = item.class, attachments = table.Copy(root.selected)}
root.custom, root.pendingOffer, root.notice = false, nil, nil
renderPage(root)
end

local function activeRightSelection(root)
if root.pendingOffer and root.pendingOffer.trial then
return root.pendingOffer.trial, root.pendingOffer.option.id, true, nil
end

if root.custom and root.groupIndex then
local key = tostring(root.groupIndex)
local mountedID = root.selected and root.selected[key]

if mountedID then
local withoutSlot = table.Copy(root.selected)
withoutSlot[key] = nil

return root.selected, mountedID, true, withoutSlot
end
end

return root.selected, nil, false, nil
end

local function resolvePreviewWarning(hint)
if hint == CFG.PREVIEW_HINT_PARTIAL or hint == CFG.PREVIEW_HINT_UNAVAILABLE then return hint end

return nil
end

local function previewSelection(root, selection, group)
if not IsValid(root) or not IsValid(root.viewport) then return end

root.previewWarning = resolvePreviewWarning(A.UpdatePreview(root.viewport, selection, group))
end

local function bindPreviewHover(card, root, previewTable, previewAttID, activeGroup, effectRefSel)
local function enter(self)
root.previewHovered = self
previewSelection(root, previewTable, activeGroup)

if root.updateStatsPanel then
root.updateStatsPanel(previewTable, previewAttID, true, effectRefSel)
end
end

local function leave(self)
if root.previewHovered ~= self then return end

root.previewHovered = nil

local restSel, restAtt, restShow, restRef = activeRightSelection(root)
previewSelection(root, restSel, activeGroup)

if root.updateStatsPanel then
root.updateStatsPanel(restShow and restSel or nil, restAtt, restShow, restRef)
end
end

card.OnCursorEntered = enter
card.OnCursorExited = leave
card.OnGetFocus = enter
card.OnLoseFocus = leave
end





local function paintAttachmentSquare(self, w, h, spec)
local sq = sqPalette()
local focused = self:HasFocus()
local hot = self:IsHovered() or focused
local bg = sq.emptyBg

if spec.selected then
bg = sq.activeBg
elseif hot then
bg = sq.hoverBg
elseif spec.mounted then
bg = sq.mountedBg
end

R.Rect(0, 0, w, h, 0, bg)

local borderCol, borderSize = sq.emptyBorder, 1

if spec.selected then
borderCol, borderSize = C.gold, math.max(2, u(2))
elseif hot then
borderCol, borderSize = C.gold, 1
elseif spec.mounted then
borderCol, borderSize = sq.mountedBorder, 1
end

R.Outline(0, 0, w, h, 0, borderCol, borderSize)

if focused then
local focusInset = math.max(1, borderSize)
R.Outline(focusInset, focusInset, w - focusInset * 2, h - focusInset * 2, 0, C.text, math.max(1, u(2)))
end

local iconCol = spec.selected and C.gold
or ((hot or spec.mounted) and C.text or (spec.unavailable and C.disabled or C.muted))
local iconSide = math.max(12, u(20))
UI.Icon(spec.iconName, math.floor((w - iconSide) * 0.5), math.floor((h - iconSide) * 0.5), iconSide, iconCol)

if spec.mounted then
local dot = math.max(3, u(4))
local inset = math.max(2, u(3))
R.Rect(w - dot - inset, h - dot - inset, dot, dot, 0, C.gold)
elseif spec.unavailable then
local lockSide = math.max(8, u(10))
UI.Icon("lock", w - lockSide - 2, h - lockSide - 2, lockSide, C.disabled)
end

return true
end

local function buildAttachmentSquare(card, root, slotID, item, group, groupPos, mountedID, isAuth, x, y, sqSide)
local isSelected = root.custom and root.slot == slotID and root.choice == item.class
and root.groupIndex == group.index
local isMounted = mountedID ~= nil
local unavailable = isGroupUnavailable(group, mountedID, isAuth)
local spec = {
selected = isSelected,
mounted = isMounted,
unavailable = unavailable,
iconName = validIcon(group.icon),
}

local sq = button(card, "", x, y, sqSide, sqSide, "ghost", function()
openAttachmentGroup(root, slotID, item, groupPos, group.index)
end)

sq.armorySquareGroup = group.index
sq.armorySquareSlot = slotID
sq.Paint = function(self, w, h)
return paintAttachmentSquare(self, w, h, spec)
end

local tip

if isMounted then
tip = group.name .. SEP_DOT .. slotOptionName(group, mountedID)
elseif unavailable then
tip = group.name .. SEP_DOT .. groupUnavailableReason(group)
else
tip = group.name .. SEP_DOT .. "Aucun"
end

sq:SetTooltip(tip)
sq.armoryTooltip = tip

return sq
end

local function squareRowSplit(count)
if count <= 6 then return count end

if count == 7 or count == 8 then return 4 end

return 6
end

local function addSquarePager(card, root, slotID, page, pages, x, y, sqSide)
local pager = button(card, "", x, y, sqSide, sqSide, "ghost", function()
captureActiveScroll(root)
root.sqPages = root.sqPages or {}
root.sqPages[slotID] = (page % pages) + 1
renderPage(root)
end)

pager.Paint = function(self, w, h)
local sq = sqPalette()
local hot = self:IsHovered() or self:HasFocus()
R.Rect(0, 0, w, h, 0, hot and sq.hoverBg or sq.emptyBg)
R.Outline(0, 0, w, h, 0, hot and C.gold or sq.emptyBorder, 1)

local iconSide = math.max(12, u(18))
UI.Icon("chevron_right", math.floor((w - iconSide) * 0.5), math.floor((h - iconSide) * 0.5),
iconSide, hot and C.text or C.muted)

return true
end

pager:SetTooltip("Autres emplacements (" .. page .. " / " .. pages .. ")")
end

local function populateWeaponSquares(card, root, slot, item, saved, groups, isAuth)
local count = #groups
local sqSide = slot.isWeapon and SQ_SIZE or 28
local sqGap = slot.isWeapon and SQ_GAP or 5
local startX = 156

if not slot.isWeapon then
local shown = math.min(count, 6)

for i = 1, shown do
local grp = groups[i]
local key = tostring(grp.index)
local x = startX + (i - 1) * (sqSide + sqGap)
buildAttachmentSquare(
card, root, slot.id, item, grp, i,
saved.attachments and saved.attachments[key], isAuth, x, 56, sqSide
)
end

return
end

if count <= 6 then
for i = 1, count do
local grp = groups[i]
local key = tostring(grp.index)
local x = startX + (i - 1) * (sqSide + sqGap)
buildAttachmentSquare(
card, root, slot.id, item, grp, i,
saved.attachments and saved.attachments[key], isAuth, x, 84, sqSide
)
end

return
end

local paged = count > 12
local pages = paged and math.ceil(count / SQ_PAGE_STEP) or 1
local page = paged and math.Clamp((root.sqPages and root.sqPages[slot.id]) or 1, 1, pages) or 1
local firstIdx = paged and ((page - 1) * SQ_PAGE_STEP + 1) or 1
local lastIdx = paged and math.min(count, firstIdx + SQ_PAGE_STEP - 1) or count
local visibleCount = lastIdx - firstIdx + 1
local row1Count = paged and 6 or squareRowSplit(visibleCount)

for offset = 0, visibleCount - 1 do
local idx = firstIdx + offset
local grp = groups[idx]
local key = tostring(grp.index)
local inRow1 = offset < row1Count
local col = inRow1 and offset or (offset - row1Count)
local x = startX + col * (sqSide + sqGap)
local y = inRow1 and 66 or 104
buildAttachmentSquare(
card, root, slot.id, item, grp, idx,
saved.attachments and saved.attachments[key], isAuth, x, y, sqSide
)
end

if paged then
addSquarePager(card, root, slot.id, page, pages, startX + 5 * (sqSide + sqGap), 104, sqSide)
end
end

local function attachClearButton(card, root, slot)
local clear = button(card, "", 352, 8, 36, 36, "icon", function()
root.items[slot.id] = nil

if root.slot == slot.id then
chooseSlot(root, slot.id)
else
captureActiveScroll(root)
end

renderPage(root)
end)

clear.paradoxIcon = "close"
clear:SetTooltip("Vider cet emplacement")
clear:SetVisible(false)
clear.Paint = function(self, w, h)
local hot = self:IsHovered() or self:HasFocus()

if hot then
R.Rect(0, 0, w, h, 0, C.goldLight)
R.Outline(0, 0, w, h, 0, C.gold, 1)
end

local iconSide = math.max(12, u(18))
UI.Icon("close", math.floor((w - iconSide) * 0.5), math.floor((h - iconSide) * 0.5),
iconSide, hot and C.text or C.muted)

return true
end

card.Think = function(self)
local childHover = self.IsChildHovered and self:IsChildHovered() or false
local focus = vgui and vgui.GetKeyboardFocus and vgui.GetKeyboardFocus()
local childFocus = IsValid(focus) and focus.GetParent and focus:GetParent() == self or false
local show = self:IsHovered() or self:HasFocus() or childHover or childFocus
or clear:IsHovered() or clear:HasFocus()

if clear:IsVisible() ~= show then clear:SetVisible(show) end
end
end

local function slotCard(parent, root, slot)
local saved = root.items[slot.id]
local item = saved and root.data.byClass[saved.class]
local active = slot.id == root.slot
local locked = saved and (not item or item.state ~= "owned")
local caption = saved and (item and item.name or "Indisponible") or "Libre"
local groups, _, isAuth = {}, false, false

if item and not locked and item.category ~= "medical" then
groups, _, isAuth = resolveWeaponGroups(root, item.class)
end

local card = button(parent, "", 0, slot.y, 396, slot.h, "ghost", function()
local keepChoice = root.slot == slot.id and root.choice == (saved and saved.class)

if keepChoice and root.custom then
root.custom, root.pendingOffer, root.attQuery, root.attScroll, root.notice = false, nil, "", nil, nil
renderPage(root)

return
end

chooseSlot(root, slot.id)
renderPage(root)
end)

card.armorySlot = slot.id
card.armoryTitle = caption
card.Paint = function(self, w, h)
paintCard(self, w, h, active, true, not saved)

if active then
R.Rect(0, 0, math.max(2, u(3)), h, 0, C.gold)
end

if not item then
local iconSide = math.max(14, u(24))
local iconX = u(12) + math.floor((u(132) - iconSide) * 0.5)
local iconY = math.floor((h - iconSide) * 0.5)
UI.Icon(locked and "lock" or "plus", iconX, iconY, iconSide, locked and C.danger or C.muted)
end

return true
end

if item then
if slot.isWeapon then
image(card, item, 12, 16, 132, 112)
else
image(card, item, 12, 11, 132, 72)
end
end

local catY, nameY, nameW = 47, 69, 190

if not slot.isWeapon then
catY = #groups > 0 and 8 or 22
nameY = #groups > 0 and 28 or 46
elseif #groups >= 7 then
catY, nameY = 10, 32
elseif #groups >= 1 then
catY, nameY = 28, 50
end

label(card, upper(slot.name), "meta", 156, catY, nameW, 20, active and C.goldHover or C.muted)
label(card, caption, "action", 156, nameY, nameW, 28,
locked and C.danger or (item and C.text or C.muted))
card:SetTooltip(caption)

if not saved then return end

if item and not locked and #groups > 0 then
populateWeaponSquares(card, root, slot, item, saved, groups, isAuth)
end

attachClearButton(card, root, slot)
end

local function rail(root, parent)
label(parent, "DOTATION", "heading", 0, 0, 284, 52)

local count = table.Count(root.items)
label(parent, count .. " / 5", "data", 300, 0, 96, 52, C.muted, 6)

for _, slot in ipairs(SLOTS) do
slotCard(parent, root, slot)
end

local function save()
captureActiveScroll(root)
root.configs = true
renderPage(root)
end

button(parent, "ENREGISTRER", 0, 744, 396, 60, "secondary", count > 0 and save or nil)
end





local function buildCatalogTooltip(item, statusText)
local lines = {item.name, statusText}
local reqTip = buildRequirementsTooltip(item.requirements)

if reqTip then lines[#lines + 1] = reqTip end

return table.concat(lines, "\n")
end

local function buildCatalogCard(list, root, item, active, equipped, locked, isLast)
local text, statusColor = status(item)
local textColor = statusColor
local tipStatus, showStatus, icon, iconColor
local titleText = upper(item.name)
local titleColor = locked and C.muted or C.text
local state = {layoutW = u(CATALOG_CARD_W)}

local function setStatus(isActive, isEquipped)
active, equipped = isActive, isEquipped
tipStatus = equipped and "Équipé" or text
statusColor = active and textColor == C.muted and C.text or textColor
showStatus = not equipped
icon = equipped and "check" or (locked and "lock" or nil)
iconColor = equipped and C.gold or C.muted
end

setStatus(active, equipped)

local function computeLayout(availW)
state.layoutW = availW
state.titleLayout = composeLines(titleText, CATALOG_TITLE_ROLES, availW - u(222))
state.statusLayout = showStatus and composeLines(text, OPTION_STATUS_ROLES, availW - u(222)) or nil
state.extraTitleH = math.max(0, #state.titleLayout.lines - 2) * 24
state.extraStatusH = state.statusLayout and math.max(0, #state.statusLayout.lines - 1) * 20 or 0
state.titleStep = state.titleLayout.role == "f4Long" and 22 or 24
state.statusY = (#state.titleLayout.lines == 1 and 66 or 76) + state.extraTitleH
state.totalH = CATALOG_CARD_H + state.extraTitleH + state.extraStatusH
end

computeLayout(u(CATALOG_CARD_W))

local b = row(list:GetCanvas(), state.totalH, active, function()
root.scroll = scrollCtrl.read(list)
selectItem(root, item)
renderPage(root)
end)

b:DockMargin(0, 0, 0, isLast and 0 or u(CATALOG_GAP_Y))
b.armoryTitle = item.name
b.armoryStatus = tipStatus
b:SetTooltip(buildCatalogTooltip(item, tipStatus))


b.refresh = function(isActive, isEquipped)
if active == isActive and equipped == isEquipped then return end

setStatus(isActive, isEquipped)
computeLayout(state.layoutW)
b.armoryStatus = tipStatus
b:SetTooltip(buildCatalogTooltip(item, tipStatus))
b:SetTall(u(state.totalH))
end

b.Paint = function(self, w, h)
local effW = math.min(u(CATALOG_CARD_W), w > 0 and w or u(CATALOG_CARD_W))

return paintCard(self, effW, h, active)
end

image(b, item, 8, 8, 148, 84)

b.PerformLayout = function(self, w)
local effW = math.min(u(CATALOG_CARD_W), w)

if effW > u(220) and effW ~= state.layoutW then
computeLayout(effW)
self:SetTall(u(state.totalH))
end
end

b.PaintOver = function(_, w, h)
local effW = math.min(u(CATALOG_CARD_W), w > 0 and w or u(CATALOG_CARD_W))

if showStatus then
paintLines(state.titleLayout, u(170), 34, 22, state.titleStep, titleColor, 0)
paintLines(state.statusLayout, u(170), state.statusY, state.statusY, 20, statusColor, 0)
else
paintLines(state.titleLayout, u(170), 50, 38, state.titleStep, titleColor, 0)
end

if icon then
local iconSide = math.max(14, u(24))
UI.Icon(icon, effW - u(36), math.floor((h - iconSide) * 0.5), iconSide, iconColor)
end
end

return b
end

local function getCardStatus(root, item)
local saved = root.items[root.slot]

return root.choice == item.class, (saved and saved.class == item.class and item.state == "owned") == true
end

local function catalog(root, parent)
label(parent, "CATALOGUE", "heading", 0, 0, 304, 52)

local list = scroll(parent, 0, 124, 460, 680)
local data, slot, screenW, screenH = root.data, root.slot, ScrW(), ScrH()
local cards, shownCategory, shownQuery
root.catList = list

local function fill()
list:Clear()
cards, shownCategory, shownQuery = {}, root.category, root.query

local query = upper(string.Trim(root.query or ""))
local matches = {}

for _, item in ipairs(root.data.weapons) do
local category = A.CategoryLabel(item.category)

if item.slot == slotType(root.slot) and (not root.category or category == root.category)
and (query == "" or upper(item.name .. " " .. category):find(query, 1, true)) then
matches[#matches + 1] = item
end
end

for i = 1, #matches do
local item = matches[i]
local active, equipped = getCardStatus(root, item)
local locked = item.state ~= "owned" and item.state ~= "buy"
cards[item] = buildCatalogCard(list, root, item, active, equipped, locked, i == #matches)
end

if #matches == 0 then
label(list:GetCanvas(), query == "" and "Aucun équipement disponible" or "Aucun résultat",
"text18", 0, 0, 448, 70, C.muted, 5)
end
end

local filters = place(UI.Create("DComboBox", parent), 316, 0, 144, 52)
filters:SetSortItems(false)
filters:AddChoice("Toutes les catégories")

local seen = {}

for _, item in ipairs(root.data.weapons) do
local category = A.CategoryLabel(item.category)

if item.slot == slotType(root.slot) and not seen[category] then
seen[category] = true
filters:AddChoice(category)
end
end

filters.DropButton:SetVisible(false)

local filterDisplay = fit(root.category or "Filtres", "body", 112)
local filterTextW = T.TextWidth(filterDisplay, "body")

filters.Paint = function(self, w, h)
local ink = (root.category or self:IsHovered()) and C.goldHover or C.muted
UI.Icon("filter", w - filterTextW - u(28), math.floor((h - u(20)) * 0.5), u(20), ink)
T.DrawText(filterDisplay, "body", w, h * 0.5, ink, 2, 1)

return true
end
filters.OnSelect = function(self, index, value)
root.category = index > 1 and value or nil
root.scroll = nil
filterDisplay = fit(root.category or "Filtres", "body", 112)
filterTextW = T.TextWidth(filterDisplay, "body")
self:SetText("")
scrollCtrl.reset(list)
fill()
end

searchField(parent, slotType(root.slot) == "utility" and "Rechercher un équipement" or "Rechercher une arme",
root.query or "", function(text)
root.query = text
root.scroll = nil
scrollCtrl.reset(list)
fill()
end, function()
if root.needsDeferredRefresh then
root.needsDeferredRefresh = false
captureActiveScroll(root)
renderPage(root)
end
end, function()
handleEscape(root)
end)

fill()

if root.scroll then
local position = root.scroll
root.scroll = nil
scrollCtrl.restore(list, position)
end

parent.isCurrent = function()
return root.data == data and root.slot == slot and root.category == shownCategory and root.query == shownQuery
and ScrW() == screenW and ScrH() == screenH
end

parent.refresh = function()
local position = root.scroll
root.catList, root.scroll = list, nil

for item, card in pairs(cards) do
card.refresh(getCardStatus(root, item))
end

if not position then
scrollCtrl.reset(list)
elseif position ~= scrollCtrl.read(list) then
scrollCtrl.restore(list, position)
end
end
end





local function isOptionAvailableForPotential(opt, item)
if isAvailableState(opt.state) then return true end

if opt.state ~= "weapon_locked" or not isAvailableState(item.state) then return false end

local req = opt.requirements

if not istable(req) then return true end

if req.rank and req.met == false then return false end

for _, line in ipairs(req.lines or {}) do
if line[2] == false and not string.StartWith(line[1] or "", "Équipement de base") then
return false
end
end

return true
end

local function resolveWeaponBounds(root, item)
local entry = root.detailsByClass and root.detailsByClass[item.class]

if not entry then return nil, true end

local groups = entry.groups
local cache = root.weaponPotentialCache

if cache and cache.class == item.class and cache.groups == groups then
return cache.bounds, false
end

local availGroups = {}

for _, group in ipairs(groups) do
local opts = {}

for _, opt in ipairs(group.options or {}) do
if isOptionAvailableForPotential(opt, item) then
opts[#opts + 1] = {id = opt.id, state = "owned"}
end
end

if #opts > 0 then
availGroups[#availGroups + 1] = {index = group.index, options = opts}
end
end

local bounds = A.WeaponPotential(item.class, availGroups)
root.weaponPotentialCache = {class = item.class, groups = groups, bounds = bounds}

return bounds, false
end

local function formatTrimmedDecimal(val, decimals)
local raw = string.format("%." .. decimals .. "f", val)
raw = string.gsub(raw, "(%..-)0+$", "%1")
raw = string.gsub(raw, "%.$", "")

return (string.gsub(raw, "%.", ","))
end

local function formatBaseValue(val, fmt)
if fmt == "pct" then return math.floor(val + 0.5) .. " %" end

if fmt == "dec1" then return (string.gsub(string.format("%.1f", val), "%.", ",")) end

if fmt == "rpm" then return math.floor(val + 0.5) .. "/min" end

return tostring(math.floor(val + 0.5))
end

local function formatSuffix(fmt)
if fmt == "pct" then return " %" end

if fmt == "rpm" then return "/min" end

return ""
end

local function formatStatValue(val, fmt, otherVal)
if not isnumber(val) then return "—" end

local standard = formatBaseValue(val, fmt)

if not isnumber(otherVal) or math.abs(val - otherVal) <= 1e-6 then return standard end

if standard ~= formatBaseValue(otherVal, fmt) then return standard end

local suffix = formatSuffix(fmt)

for decimals = 1, 3 do
local a = formatTrimmedDecimal(val, decimals) .. suffix
local b = formatTrimmedDecimal(otherVal, decimals) .. suffix

if a ~= b then return a end
end

return formatTrimmedDecimal(val, 3) .. suffix
end

local function computeStatDelta(targetVal, refVal, invert)
if not isnumber(targetVal) or not isnumber(refVal) then
return nil, C.muted, false
end

local diff = targetVal - refVal

if math.abs(diff) <= 1e-9 then return nil, C.muted, false end

local good = (diff > 0 and not invert) or (diff < 0 and invert)
local col = good and DELTA_POS or DELTA_NEG

if math.abs(refVal) <= 1e-9 then return nil, col, true end

local raw = (diff / refVal) * 100
local pct = raw >= 0 and math.floor(raw + 0.5) or math.ceil(raw - 0.5)

if pct == 0 then
local tiny = diff > 0 and "+<1 %" or (MINUS_SIGN .. "<1 %")

return tiny, col, true
end

if pct > 0 then return "+" .. pct .. " %", col, true end

return MINUS_SIGN .. math.abs(pct) .. " %", col, true
end

local function computeTrackFraction(val, bound, invert)
if not isnumber(val) or not istable(bound) or not isnumber(bound.best) then return nil end

local best, worst = bound.best, bound.worst

if not invert then
if best > 0 then return math.Clamp(val / best, 0, 1) end

if math.abs(best) <= 1e-9 then return math.abs(val) <= 1e-9 and 1 or nil end

return nil
end

if best > 0 then
if val > 0 then return math.Clamp(best / val, 0, 1) end

if math.abs(val) <= 1e-9 then return 1 end

return nil
end

if math.abs(best) <= 1e-9 then
if isnumber(worst) and worst > 0 then return math.Clamp(1 - val / worst, 0, 1) end

return math.abs(val) <= 1e-9 and 1 or nil
end

return nil
end

local function parseEffectEntry(entry)
local kind = entry.kind or "="
local col = kind == "+" and DELTA_POS or (kind == "-" and DELTA_NEG or C.muted)
local sym = kind == "+" and "+" or (kind == "-" and MINUS_SIGN or BULLET_SIGN)
local body = string.Trim(entry.text or "")

if string.sub(body, 1, 1) == "+" then
sym = "+"
body = string.Trim(string.sub(body, 2))
elseif string.sub(body, 1, 1) == "-" then
sym = MINUS_SIGN
body = string.Trim(string.sub(body, 2))
elseif string.sub(body, 1, #MINUS_SIGN) == MINUS_SIGN then
sym = MINUS_SIGN
body = string.Trim(string.sub(body, #MINUS_SIGN + 1))
elseif string.sub(body, 1, #BULLET_SIGN) == BULLET_SIGN then
sym = BULLET_SIGN
body = string.Trim(string.sub(body, #BULLET_SIGN + 1))
end

return kind, sym, body, col
end

local function collectAttachmentEffects(attID)
if not isstring(attID) or attID == "" then
return nil, {"Configuration d’origine · Retire l’accessoire"}
end

local weaponsMod = ParadoxMRP.Weapons
local info = weaponsMod and weaponsMod.GetAttachmentInfo and weaponsMod.GetAttachmentInfo(attID)
local desc = info and istable(info.desc) and info.desc or {}

if #desc == 0 then return {}, {} end

local parsed, fullLines = {}, {}

for i = 1, #desc do
local kind, sym, body, col = parseEffectEntry(desc[i])
parsed[i] = {kind = kind, sym = sym, body = body, color = col}
fullLines[i] = (kind == "=" and "" or (sym .. " ")) .. body
end

return parsed, fullLines
end

local function collectStatDeltaChips(curStats, targetStats)
local chips = {}

for i = 1, #ALL_DELTA_STATS do
local spec = ALL_DELTA_STATS[i]
local deltaText, col = computeStatDelta(targetStats[spec.key], curStats[spec.key], spec.invert)

if deltaText then
chips[#chips + 1] = {
text = deltaText .. " " .. spec.label,
color = col,
}
end
end

return chips
end

local function appendAttachmentChips(attID, curStats, targetStats, chips, fullLines)
local parsed, descLines = collectAttachmentEffects(attID)
local statChips = collectStatDeltaChips(curStats, targetStats)

for i = 1, #statChips do
if #chips < 3 then chips[#chips + 1] = statChips[i] end

fullLines[#fullLines + 1] = statChips[i].text
end

if istable(parsed) then
for i = 1, #parsed do
local p = parsed[i]

if #chips < 3 and p.kind ~= "=" then
chips[#chips + 1] = {text = p.sym .. " " .. p.body, color = p.color}
end

fullLines[#fullLines + 1] = descLines[i]
end

for i = 1, #parsed do
if #chips < 3 and parsed[i].kind == "=" then
chips[#chips + 1] = {text = parsed[i].body, color = C.muted}
end
end
end

if #chips == 0 then
chips[1] = {text = "Aucun modificateur balistique", color = C.muted}
fullLines[1] = "Aucun modificateur balistique"
end
end

local function buildModifierChips(attID, curStats, targetStats, maxWidthPx)
local chips, fullLines = {}, {}

if not isstring(attID) or attID == "" then
chips = collectStatDeltaChips(curStats, targetStats)

if #chips == 0 then
chips[1] = {text = "Configuration d’origine", color = C.muted}
fullLines[1] = "Configuration d’origine · Aucun accessoire sur cet emplacement"
else
for i = 1, #chips do fullLines[i] = chips[i].text end
end
else
appendAttachmentChips(attID, curStats, targetStats, chips, fullLines)
end

local sepW = T.TextWidth(SEP_DOT, "body")
local count = math.min(3, #chips)
local laid, x = {}, 0

for i = 1, count do
local prefixW = i > 1 and sepW or 0
local remain = maxWidthPx - x - prefixW

if remain < u(48) then break end

local labelText = T.FitText(chips[i].text, T.Font("body"), remain)
local tw = T.TextWidth(labelText, "body")

laid[#laid + 1] = {
sep = i > 1,
sepX = x,
textX = x + prefixW,
text = labelText,
color = chips[i].color,
}
x = x + prefixW + tw
end

return laid, table.concat(fullLines, "\n")
end





local function buildOptionTooltip(opt, statusText)
local lines = {opt.name, statusText}
local reqTip = buildRequirementsTooltip(opt.requirements)

if reqTip then lines[#lines + 1] = reqTip end

local _, effectLines = collectAttachmentEffects(opt.id)

for i = 1, #(effectLines or {}) do
if effectLines[i] ~= opt.name then
lines[#lines + 1] = effectLines[i]
end
end

return table.concat(lines, "\n")
end

local function buildOriginOptionCard(canvas, root, item, group, key, isLast)
local mounted = not root.selected[key]
local trial = table.Copy(root.selected)
trial[key] = nil

local compatible, reason = true, nil

if not mounted then
compatible, reason = A.ValidateSelection(item.class, trial)
end

local selected = mounted and not root.pendingOffer
local subText = mounted and "Monté par défaut"
or (compatible and "Retirer l’accessoire" or (reason or "Autre accessoire requis."))
local subCol = mounted and C.goldHover or (compatible and C.muted or C.danger)
local titleCol = compatible and C.text or C.muted
local state = {layoutW = u(OPTION_CARD_W)}

local function computeLayout(availW)
state.layoutW = availW
state.titleLayout = composeLines("Aucun (origine)", OPTION_TITLE_ROLES, availW - u(82))
state.statusLayout = composeLines(subText, OPTION_STATUS_ROLES, availW - u(82))
state.totalH = OPTION_CARD_H
end

computeLayout(u(OPTION_CARD_W))

local card = row(canvas, state.totalH, selected, function()
if not compatible then return end

captureActiveScroll(root)
root.selected[key] = nil
syncLoadoutAttachments(root, item)
root.pendingOffer, root.notice = nil, nil
renderPage(root)
end)

card:SetEnabled(compatible)
card:DockMargin(0, 0, 0, isLast and 0 or u(OPTION_GAP_Y))
card.armoryTitle = "Aucun (origine)"
card.armoryStatus = subText
card:SetTooltip("Aucun (origine)\n" .. subText)
card.Paint = function(self, w, h)
local effW = math.min(u(OPTION_CARD_W), w > 0 and w or u(OPTION_CARD_W))

return paintCard(self, effW, h, selected)
end

if compatible then
bindPreviewHover(card, root, trial, nil, group)
end

card.PerformLayout = function(self, w)
local effW = math.min(u(OPTION_CARD_W), w)

if effW > u(180) and effW ~= state.layoutW then
computeLayout(effW)
end
end

card.PaintOver = function(_, w, h)
local effW = math.min(u(OPTION_CARD_W), w > 0 and w or u(OPTION_CARD_W))
local iconSide = math.max(14, u(24))
local leftInk = mounted and C.gold or (compatible and C.muted or C.disabled)
UI.Icon("minus", u(12), math.floor((h - iconSide) * 0.5), iconSide, leftInk)
paintLines(state.titleLayout, u(46), 26, 18, 21, titleCol, 0)
paintLines(state.statusLayout, u(46), 54, 54, 20, subCol, 0)

if mounted or not compatible then
local markSide = math.max(14, u(20))
local rightIcon = mounted and "check" or "lock"
local rightCol = mounted and C.gold or C.danger
UI.Icon(rightIcon, effW - u(32), math.floor((h - markSide) * 0.5), markSide, rightCol)
end
end
end

local function buildAttachmentOptionCard(canvas, root, item, group, key, opt, isLast)
local trial = table.Copy(root.selected)
trial[key] = opt.id

local compatible, reason = A.ValidateSelection(item.class, trial)
local valid = compatible

if table.Count(trial) > MAX_ATTS then
valid, reason = false, MAX_ATTS .. " accessoires maximum."
end

local isMounted = root.selected[key] == opt.id
local isPending = root.pendingOffer and root.pendingOffer.option.id == opt.id
local active = isPending or (isMounted and not root.pendingOffer)
local text, statusCol

if isMounted then
text, statusCol = "Équipé", C.goldHover
elseif not valid and (opt.state == "owned" or opt.state == "buy") then
text, statusCol = reason, C.danger
elseif opt.state == "loading" then
text, statusCol = "Chargement…", C.muted
elseif opt.state == "owned" then
text, statusCol = "Acquis", C.goldHover
elseif opt.state == "buy" then
text, statusCol = cost(opt), C.text
else
text, statusCol = compactLockReason(opt), C.muted
end

local isLocked = not isMounted and (not valid or (opt.state ~= "owned" and opt.state ~= "buy"))
local iconName = validIcon(group.icon)
local rightIcon = isMounted and "check" or (isLocked and opt.state ~= "loading" and "lock" or nil)
local rightCol = isMounted and C.gold or (not valid and C.danger or C.muted)
local state = {layoutW = u(OPTION_CARD_W)}

local function computeLayout(availW)
state.layoutW = availW
state.titleLayout = composeLines(opt.name, OPTION_TITLE_ROLES, availW - u(82))
state.statusLayout = composeLines(text, OPTION_STATUS_ROLES, availW - u(82))
state.extraTitleH = math.max(0, #state.titleLayout.lines - 2) * 21
state.extraStatusH = math.max(0, #state.statusLayout.lines - 1) * 20
state.statusY = (#state.titleLayout.lines == 1 and 54 or 62) + state.extraTitleH
state.totalH = OPTION_CARD_H + state.extraTitleH + state.extraStatusH
end

computeLayout(u(OPTION_CARD_W))

local function onClick()
captureActiveScroll(root)

if isMounted then
if root.pendingOffer then
root.pendingOffer = nil
renderPage(root)
end

return
end

if valid and opt.state == "owned" then
root.selected = trial
syncLoadoutAttachments(root, item)
root.pendingOffer, root.notice = nil, nil
renderPage(root)

return
end

if opt.state == "loading" then return end

root.pendingOffer = {
option = opt,
groupKey = key,
trial = compatible and trial or nil,
valid = valid,
invalidReason = not valid and reason or nil,
}
root.notice = nil
renderPage(root)
end

local card = row(canvas, state.totalH, active, onClick)
card:DockMargin(0, 0, 0, isLast and 0 or u(OPTION_GAP_Y))
card.armoryTitle = opt.name
card.armoryStatus = text
card.armoryTitleLayout = state.titleLayout
card:SetTooltip(buildOptionTooltip(opt, text))
card.Paint = function(self, w, h)
local effW = math.min(u(OPTION_CARD_W), w > 0 and w or u(OPTION_CARD_W))

return paintCard(self, effW, h, active)
end

if compatible then
local effectRefSel

if isMounted then
effectRefSel = table.Copy(root.selected)
effectRefSel[key] = nil
end

bindPreviewHover(card, root, trial, opt.id, group, effectRefSel)
end

card.PerformLayout = function(self, w)
local effW = math.min(u(OPTION_CARD_W), w)

if effW > u(180) and effW ~= state.layoutW then
computeLayout(effW)
card.armoryTitleLayout = state.titleLayout
self:SetTall(u(state.totalH))
end
end

card.PaintOver = function(_, w, h)
local effW = math.min(u(OPTION_CARD_W), w > 0 and w or u(OPTION_CARD_W))
local iconSide = math.max(14, u(24))
local slotInk = (isMounted or active) and C.gold or (isLocked and C.disabled or C.muted)
UI.Icon(iconName, u(12), math.floor((h - iconSide) * 0.5), iconSide, slotInk)

local titleCol = isLocked and C.muted or C.text
paintLines(state.titleLayout, u(46), 26, 18, 21, titleCol, 0)
paintLines(state.statusLayout, u(46), state.statusY, state.statusY, 20, statusCol, 0)

if rightIcon then
local markSide = math.max(14, u(20))
UI.Icon(rightIcon, effW - u(32), math.floor((h - markSide) * 0.5), markSide, rightCol)
end
end
end

local function buildBackToWeaponsButton(parent, root)
local btn = button(parent, "", 332, 0, 128, 52, "secondary", function()
root.custom, root.pendingOffer, root.attQuery, root.attScroll, root.notice = false, nil, "", nil, nil
renderPage(root)
end)

local backTextW = T.TextWidth("Armes", "action")

btn.armoryTitle = "Armes"
btn.Paint = function(self, w, h)
local hot = self:IsHovered() or self:HasFocus()
R.Gradient(0, 0, w, h, 0, hot and cardStart or raised, hot and cardEnd or glass, false)
R.Outline(0, 0, w, h, 0, hot and C.gold or C.border, 1)

local iconSide = math.max(14, u(18))
local totalW = iconSide + u(6) + backTextW
local startX = math.floor((w - totalW) * 0.5)
local ink = hot and C.text or C.muted
UI.Icon("chevron_left", startX, math.floor((h - iconSide) * 0.5), iconSide, ink)
T.DrawText("Armes", "action", startX + iconSide + u(6), h * 0.5, ink, 0, 1)

return true
end

btn:SetTooltip("Retourner au catalogue d’armes (Échap)")
end

local function attachmentsColumn(root, parent, item)
local groups, _, isAuth = resolveWeaponGroups(root, item.class)
local group

if root.groupIndex then
for i, g in ipairs(groups) do
if g.index == root.groupIndex then
root.group = i
group = g
break
end
end
end

if not group and groups[root.group] then
group = groups[root.group]
root.groupIndex = group.index
elseif not group and groups[1] then
root.group = 1
group = groups[1]
root.groupIndex = group.index
end

local headerTitle = group and (upper(group.name) .. SEP_DOT .. upper(item.name)) or upper(item.name)
local titleRole = T.TextWidth(headerTitle, "heading") <= u(320) and "heading" or "action"
local hdr = label(parent, headerTitle, titleRole, 0, 0, 320, 52, C.text)
hdr:SetMouseInputEnabled(true)
hdr:SetTooltip(headerTitle)

buildBackToWeaponsButton(parent, root)

if not group then
label(parent, isAuth and "Aucun accessoire compatible" or "Chargement…",
"text18", 0, 124, 460, 680, C.muted, 5)

return
end

local key = tostring(group.index)
local list = scroll(parent, 0, 124, 460, 680)
root.attList = list

local function fill(rawQuery)
if root.previewHovered then
root.previewHovered = nil

local restSel, restAtt, restShow, restRef = activeRightSelection(root)
previewSelection(root, restSel, group)

if root.updateStatsPanel then
root.updateStatsPanel(restShow and restSel or nil, restAtt, restShow, restRef)
end
end

list:Clear()

local query = upper(string.Trim(rawQuery or ""))
local visible = {}

for _, opt in ipairs(group.options or {}) do
if query == "" or upper(opt.name):find(query, 1, true) then
visible[#visible + 1] = opt
end
end

local canvas = list:GetCanvas()

if query == "" then
buildOriginOptionCard(canvas, root, item, group, key, #visible == 0)
end

for i = 1, #visible do
buildAttachmentOptionCard(canvas, root, item, group, key, visible[i], i == #visible)
end

if #visible == 0 and query ~= "" then
label(canvas, "Aucun résultat", "text18", 0, 0, 448, 70, C.muted, 5)
end
end

searchField(parent, "Rechercher un accessoire", root.attQuery or "", function(text)
root.attQuery = text
root.attScroll = nil
scrollCtrl.reset(list)
fill(text)
end, function()
if root.needsDeferredRefresh then
root.needsDeferredRefresh = false
captureActiveScroll(root)
renderPage(root)
end
end, function()
handleEscape(root)
end)

fill(root.attQuery or "")

if root.attScroll then
local position = root.attScroll
root.attScroll = nil
scrollCtrl.restore(list, position)
end
end





local whiteMat = Material("vgui/white")
local blueTop, blueBottom = Color(51, 70, 88), Color(130, 149, 161)
local greenTop, greenBottom = Color(57, 68, 69), Color(131, 144, 138)
local stageMesh, stageW, stageH, stageX, stageY, stageGreen

local function paintStage(self, w, h)
local left, top = self:LocalToScreen(0, 0)
local green = activePaletteID() == "green"

if not stageMesh or w ~= stageW or h ~= stageH or left ~= stageX or top ~= stageY or green ~= stageGreen then
if stageMesh then stageMesh:Destroy() end

stageMesh, stageW, stageH, stageX, stageY, stageGreen = Mesh(), w, h, left, top, green

local startCol = green and greenTop or blueTop
local finishCol = green and greenBottom or blueBottom
local pos = Vector()

local function vertex(i, j)
local vx, vy = i / 32, j / 16
local rad = math.min(1, math.sqrt(((vx - 0.5) * 1.74) ^ 2 + ((vy - 0.5) * 1.32) ^ 2))
local mix = Lerp(rad, 0.4, 0.56)
pos:SetUnpacked(left + vx * w, top + vy * h, 0)
mesh.Position(pos)
mesh.Color(
Lerp(mix, Lerp(vy, startCol.r, finishCol.r), Lerp(rad, 207, 12)),
Lerp(mix, Lerp(vy, startCol.g, finishCol.g), Lerp(rad, 219, 21)),
Lerp(mix, Lerp(vy, startCol.b, finishCol.b), Lerp(rad, 223, 30)),
255
)
mesh.AdvanceVertex()
end

mesh.Begin(stageMesh, MATERIAL_TRIANGLES, 32 * 16 * 2)

for j = 0, 15 do
for i = 0, 31 do
vertex(i, j)
vertex(i + 1, j)
vertex(i + 1, j + 1)
vertex(i, j)
vertex(i + 1, j + 1)
vertex(i, j + 1)
end
end

mesh.End()
end

local blend = render.GetBlend()
render.SetMaterial(whiteMat)
render.SetBlend(blend * surface.GetAlphaMultiplier())
stageMesh:Draw()
render.SetBlend(blend)
end

local function paintSingleStatCell(cell, w)
local labelY = u(14)
local trackY = u(32)
local trackH = math.max(4, u(6))
local markW = math.max(2, u(2))
local markH = math.max(8, u(12))
local markY = trackY - math.floor((markH - trackH) * 0.5)

T.DrawText(cell.label, "text18", 0, labelY, C.text, 0, 1)

if cell.deltaText then
T.DrawText(cell.deltaText, "body", w, labelY, cell.deltaColor, 2, 1)
T.DrawText(cell.valueText, "data", w - cell.deltaW - u(10), labelY, C.text, 2, 1)
else
T.DrawText(cell.valueText, "data", w, labelY, C.text, 2, 1)
end

R.Rect(0, trackY, w, trackH, 0, trackBg)

if cell.hasValue then
if cell.curW > 0 then
R.Rect(0, trackY, cell.curW, trackH, 0, C.gold)
end

if cell.hasDelta and cell.deltaBarW > 0 then
R.Rect(cell.deltaBarX, trackY, cell.deltaBarW, cell.deltaBarH, 0, cell.deltaBarCol)
end

if cell.hasPot then
R.Rect(cell.potX, markY, markW, markH, 0, POT_MARKER_COL)
end

if cell.hasArsenal then
R.Rect(w - markW, markY, markW, markH, 0, sqPalette().arsenalMark)
end

if cell.hasCursor then
R.Rect(cell.cursorX, markY, markW, markH, 0, WHITE_INK)
end
end
end

local function updatePreviewDeltaTrack(cell, prevVal, scaleBound, invert, trackW, trackH, markW, hairlineH)
local prevFrac = computeTrackFraction(prevVal, scaleBound, invert)

if not prevFrac then return end

local prevEnd = math.floor(prevFrac * trackW + 0.5)

if prevEnd > cell.curW then
cell.hasDelta = true
cell.deltaBarX = cell.curW
cell.deltaBarW = prevEnd - cell.curW
cell.deltaBarH = trackH
cell.deltaBarCol = DELTA_POS
elseif prevEnd < cell.curW then
cell.hasDelta = true
cell.deltaBarX = prevEnd
cell.deltaBarW = cell.curW - prevEnd
cell.deltaBarH = math.max(1, trackH - hairlineH)
cell.deltaBarCol = DELTA_NEG
end

if prevEnd ~= cell.curW then
cell.hasCursor = true
cell.cursorX = math.Clamp(prevEnd - math.floor(markW * 0.5), 0, trackW - markW)
end
end

local function updateSingleStatCell(cell, spec, baseVal, curVal, prevVal, weaponBound, arsenalBound,
potLoading, showPreview)
local trackW = u(384)
local trackH = math.max(4, u(6))
local markW = math.max(2, u(2))
local hairlineH = math.min(math.max(1, trackH - 1), 2)
local scaleBound = arsenalBound or weaponBound
local displayVal = showPreview and prevVal or curVal
local refVal = showPreview and curVal or baseVal

cell.valueText = formatStatValue(displayVal, spec.fmt, refVal)
cell.deltaText = nil
cell.deltaW = 0
cell.deltaColor = C.muted
cell.hasValue = false
cell.hasDelta = false
cell.hasPot = false
cell.hasArsenal = arsenalBound ~= nil
cell.hasCursor = false

if showPreview then
local dText, dCol = computeStatDelta(prevVal, curVal, spec.invert)

if dText then
cell.deltaText = dText
cell.deltaColor = dCol
cell.deltaW = T.TextWidth(dText, "body")
end
end

local curFrac = computeTrackFraction(curVal, scaleBound, spec.invert)

if curFrac then
cell.hasValue = true
cell.curW = math.floor(curFrac * trackW + 0.5)

if not potLoading and weaponBound then
local potFrac = computeTrackFraction(weaponBound.best, scaleBound, spec.invert)

if potFrac then
cell.hasPot = true
cell.potX = math.Clamp(
math.floor(potFrac * trackW + 0.5) - math.floor(markW * 0.5),
0, trackW - markW
)
end
end

if showPreview then
updatePreviewDeltaTrack(cell, prevVal, scaleBound, spec.invert, trackW, trackH, markW, hairlineH)
end
end

local potTxt = potLoading and "…" or (weaponBound and formatStatValue(weaponBound.best, spec.fmt) or "—")
local arsTxt = arsenalBound and formatStatValue(arsenalBound.best, spec.fmt) or "—"
local tip = spec.label .. "\nOrigine : " .. formatStatValue(baseVal, spec.fmt, curVal)
.. " · Actuel : " .. formatStatValue(curVal, spec.fmt, baseVal)

if showPreview and cell.deltaText then
tip = tip .. "\nAperçu : " .. formatStatValue(prevVal, spec.fmt, curVal) .. " (" .. cell.deltaText .. ")"
end

tip = tip .. "\nMax arme : " .. potTxt .. " · Max arsenal : " .. arsTxt
.. "\nTrait blanc : potentiel de cette arme · Fin de piste : meilleur de l’arsenal"
cell.panel:SetTooltip(tip)
end

local function buildRightStatsAndModifiers(root, parent, item)
local baseStats = A.Stats(item.class)
local curStats = A.Stats(item.class, root.selected)
local weaponBounds, potLoading = resolveWeaponBounds(root, item)
local arsenalBounds = root.data and root.data.arsenalBounds or nil
local cells = {}

for i = 1, #V2_STATS do
local spec = V2_STATS[i]
local p = panel(parent, spec.x, spec.y, 384, 52)
local cell = {
panel = p,
label = spec.label,
valueText = "—",
deltaText = nil,
deltaW = 0,
deltaColor = C.muted,
hasValue = false,
curW = 0,
hasDelta = false,
deltaBarX = 0,
deltaBarW = 0,
deltaBarH = 0,
deltaBarCol = DELTA_POS,
hasPot = false,
potX = 0,
hasArsenal = false,
hasCursor = false,
cursorX = 0,
}
p.Paint = function(_, w)
paintSingleStatCell(cell, w)
end
cells[i] = cell
end

local modLine = panel(parent, 32, 686, 804, 28)
local modState = {chips = {}, visible = false}
modLine.Paint = function(_, _, h)
if not modState.visible then return end

local cy = h * 0.5
local chips = modState.chips

for i = 1, #chips do
local ch = chips[i]

if ch.sep then
T.DrawText(SEP_DOT, "body", ch.sepX, cy, C.muted, 0, 1)
end

T.DrawText(ch.text, "body", ch.textX, cy, ch.color, 0, 1)
end
end

local function updateStats(previewSel, previewAttID, isPreviewing, effectRefSel)
weaponBounds, potLoading = resolveWeaponBounds(root, item)
curStats = A.Stats(item.class, root.selected)

local showMods = isPreviewing == true
local showDelta = showMods and effectRefSel == nil
local targetStats = showMods and A.Stats(item.class, previewSel) or curStats
local modRefStats = effectRefSel and A.Stats(item.class, effectRefSel) or curStats

for i = 1, #V2_STATS do
local spec = V2_STATS[i]
updateSingleStatCell(
cells[i], spec,
baseStats[spec.key], curStats[spec.key], targetStats[spec.key],
weaponBounds and weaponBounds[spec.key] or nil,
arsenalBounds and arsenalBounds[spec.key] or nil,
potLoading, showDelta
)
end

if showMods then
local laid, fullTip = buildModifierChips(previewAttID, modRefStats, targetStats, u(804))
modState.chips = laid
modState.visible = #laid > 0
modLine:SetTooltip(fullTip)
else
modState.chips = {}
modState.visible = false
modLine:SetTooltip(nil)
end
end

root.statsState = {cells = cells, modState = modState}
root.updateStatsPanel = updateStats

local initSel, initAtt, initShow, initRef = activeRightSelection(root)
updateStats(initShow and initSel or nil, initAtt, initShow, initRef)
end

local function buildPreviewControls(stage, root, item, previewHint)
if previewHint ~= CFG.PREVIEW_HINT_UNAVAILABLE then
local resetBtn = button(stage, "", 812, 16, 40, 40, "icon", function()
A.ResetPreview(root.viewport)
end)

stage.Think = function()
local shown = IsValid(root.viewport) and IsValid(root.viewport.armoryView)

if resetBtn:IsVisible() ~= shown then resetBtn:SetVisible(shown) end
end

resetBtn.paradoxIcon = "refresh"
resetBtn:SetTooltip(CFG.PREVIEW_RESET_TIP)
resetBtn.Paint = function(self, w, h)
local hot = self:IsHovered() or self:HasFocus()
R.Rect(0, 0, w, h, 0, hot and previewBtnHover or previewBtnBg)
R.Outline(0, 0, w, h, 0, hot and C.gold or C.border, 1)

local iconSide = math.max(14, u(20))
UI.Icon("refresh", math.floor((w - iconSide) * 0.5), math.floor((h - iconSide) * 0.5),
iconSide, hot and C.gold or previewBtnText)

return true
end
end

local warningBadge = panel(stage, 16, 408, 280, 28)
warningBadge:SetMouseInputEnabled(false)
warningBadge.Paint = function(_, _, h)
local msg = root.previewWarning

if not msg then return end

local iconSide = math.max(12, u(16))
local tw = T.TextWidth(msg, "body")
local boxW = iconSide + u(24) + tw
R.Rect(0, 0, boxW, h, 0, previewBtnBg)
R.Outline(0, 0, boxW, h, 0, C.border, 1)
UI.Icon("warning", u(8), math.floor((h - iconSide) * 0.5), iconSide, C.gold)
T.DrawText(msg, "body", iconSide + u(16), h * 0.5, C.muted, 0, 1)
end

if not root.custom or not next(root.selected) then return end

local clearAll = button(stage, "", 16, 16, 150, 40, "secondary", function()
captureActiveScroll(root)
root.selected = {}
syncLoadoutAttachments(root, item)
root.pendingOffer, root.notice = nil, nil
renderPage(root)
end)

local clearAllW = T.TextWidth("Tout retirer", "body")

clearAll.armoryTitle = "Tout retirer"
clearAll:SetTooltip("Retirer tous les accessoires de cette arme")
clearAll.Paint = function(self, w, h)
local hot = self:IsHovered() or self:HasFocus()
R.Rect(0, 0, w, h, 0, hot and previewBtnHover or previewBtnBg)
R.Outline(0, 0, w, h, 0, hot and C.gold or C.border, 1)

local iconSide = math.max(12, u(16))
local totalW = iconSide + u(8) + clearAllW
local startX = math.floor((w - totalW) * 0.5)
local ink = hot and C.text or C.muted
UI.Icon("undo", startX, math.floor((h - iconSide) * 0.5), iconSide, ink)
T.DrawText("Tout retirer", "body", startX + iconSide + u(8), h * 0.5, ink, 0, 1)

return true
end
end

local function buildLockNotice(parent, text, color, tooltip)
local display = fit(text, "action", 760)
local tw = T.TextWidth(display, "action")
local box = panel(parent, 32, 728, 804, 56)
box:SetMouseInputEnabled(true)
box:SetTooltip(tooltip or text)
box.Paint = function(_, w, h)
local iconSide = math.max(14, u(20))
UI.Icon("lock", w - tw - iconSide - u(10), math.floor((h - iconSide) * 0.5), iconSide, color)
T.DrawText(display, "action", w, h * 0.5, color, 2, 1)
end
end

local function buildRightBottomAction(root, parent, item, equipped)
if root.custom then
local offer = root.pendingOffer

if not offer then return end

local opt = offer.option

if offer.valid and opt.state == "buy" then
local caption = fit("ACQUÉRIR · " .. cost(opt), "action", 356)
local btn = button(parent, caption, 444, 728, 392, 56, "primary", function()
purchase(root, item, opt, root.slot, offer.groupKey)
end)
btn:SetTooltip(opt.name .. " · " .. cost(opt))

return
end

local reasonText = offer.invalidReason
or (opt.state == "funds_locked" and fundsMissingText(root, opt) or compactLockReason(opt))
local reasonCol = offer.invalidReason and C.danger or C.muted
buildLockNotice(parent, reasonText, reasonCol, buildOptionTooltip(opt, reasonText))

return
end

if item.category == "medical" then
for _, cur in pairs(root.items) do
if cur.class == item.class then return end
end

button(parent, "ÉQUIPER", 444, 728, 392, 56, "primary", function()
storeItem(root, item)
end)

return
end

if equipped then return end

if item.state == "owned" then
button(parent, "ÉQUIPER", 444, 728, 392, 56, "primary", function()
storeItem(root, item)
end)

return
end

if item.state == "buy" then
local caption = fit("ACQUÉRIR · " .. cost(item), "action", 356)
local btn = button(parent, caption, 444, 728, 392, 56, "primary", function()
purchase(root, item)
end)
btn:SetTooltip(item.name .. " · " .. cost(item))

return
end

local reasonText = item.state == "funds_locked" and fundsMissingText(root, item) or compactLockReason(item)
buildLockNotice(parent, reasonText, C.muted, buildCatalogTooltip(item, reasonText))
end

local function detail(root, parent, item)
if not item then
label(parent, "Sélectionnez un équipement", "text18", 0, 320, 868, 90, C.muted, 5)

return
end

parent.Paint = function(_, w, h)
R.Gradient(0, 0, w, h, 0, sheetTop, sheetBottom, true)
end

local acquired, available = item.state == "owned", item.state == "buy"
local saved = root.items[root.slot]
local equipped = acquired and saved and saved.class == item.class
local category = upper(A.CategoryLabel(item.category))

if item.category == "assault" then category = "ASSAUT" end

label(parent, category, "meta", 32, 14, 576, 20, C.muted)

local titleLayout = composeLines(upper(item.name), DETAIL_TITLE_ROLES, u(576))
local titleBox = panel(parent, 32, 34, 576, 62)
titleBox.armoryTitle = item.name
titleBox:SetTooltip(item.name)
titleBox.Paint = function()
paintLines(titleLayout, 0, 31, 16, 30, C.text, 0)
end

local stateText = equipped and "ÉQUIPÉ" or acquired and "ACQUIS" or available and "DISPONIBLE" or "VERROUILLÉ"
local stateColor = (equipped or acquired) and C.goldHover or (available and C.text or C.muted)
local stateTw = T.TextWidth(stateText, "action")
local stateBadge = panel(parent, 624, 38, 212, 40)
stateBadge.armoryStatus = stateText
stateBadge:SetMouseInputEnabled(not acquired and not available)

if not acquired and not available then
stateBadge:SetTooltip(buildCatalogTooltip(item, compactLockReason(item)))
end

stateBadge.Paint = function(_, w, h)
T.DrawText(stateText, "action", w, h * 0.5, stateColor, 2, 1)

if equipped or not (acquired or available) then
local iconSide = math.max(14, u(20))
local iconCol = equipped and C.gold or C.muted
UI.Icon(equipped and "check" or "lock", w - stateTw - iconSide - u(8),
math.floor((h - iconSide) * 0.5), iconSide, iconCol)
end
end

local stage = panel(parent, 0, 104, 868, 452)
stage.Paint = paintStage

local groups = root.custom and resolveWeaponGroups(root, item.class) or nil
local activeGroup = groups and groups[root.group] or nil
local previewSel = activeRightSelection(root)
local viewport, previewHint = root.viewport, nil


if IsValid(viewport) and viewport.armoryItem.class == item.class and viewport:GetWide() == u(868) then
viewport:SetParent(stage)

if IsValid(viewport.armoryView) or next(previewSel) and root.custom then
previewHint = A.UpdatePreview(viewport, previewSel, activeGroup)
end
else
if IsValid(viewport) then viewport:Remove() end

root.camera = root.camera or {}
viewport = panel(stage, 0, 0, 868, 452)
root.viewport = viewport
previewHint = A.Preview(viewport, item, previewSel, root.camera, activeGroup, root.custom and next(previewSel) ~= nil)
end

root.previewWarning = resolvePreviewWarning(previewHint)

buildPreviewControls(stage, root, item, previewHint)

if item.category == "medical" then
label(parent, "DOTATION MÉDICALE", "meta", 32, 580, 804, 24, C.muted)
label(parent, "Déjà porté · La configuration ne modifie pas votre stock médical.",
"text18", 32, 610, 804, 36, C.goldHover)
elseif item.class == A.FieldKit then
label(parent, "FORCES SPÉCIALES", "meta", 32, 580, 804, 24, C.muted)
label(parent, "Trousse de secours et défibrillateur · Un seul par unité.", "text18", 32, 610, 804, 36, C.text)
elseif item.class == A.Igla then
label(parent, "ANTIAÉRIEN", "meta", 32, 580, 804, 24, C.muted)
label(parent, "Un missile chargé, un en réserve · Les caisses de munitions n'en redonnent pas.",
"text18", 32, 610, 804, 36, C.text)
else
buildRightStatsAndModifiers(root, parent, item)
end

buildRightBottomAction(root, parent, item, equipped)
end





local function buildPresetSlotRows(card, root, preset)
for j, slot in ipairs(SLOTS) do
local stored = preset.items[slot.id]
local item = stored and root.data.byClass[stored.class]
local line = panel(card, 25, 141 + (j - 1) * 108, 524, 108)
line.Paint = function(_, w, h) R.Rect(0, h - 1, w, 1, 0, C.border) end

if item then image(line, item, 0, 9, 169, 90) end

label(line, upper(slot.name), "meta", 193, 27, 331, 20, C.muted)

local text = stored and (item and item.name or "Indisponible") or "Vide"
local locked = stored and (not item or item.state ~= "owned")
label(line, text, "action", 193, 53, 331, 28,
locked and C.danger or (item and C.text or C.muted))
end
end

local function configs(root, page)
for i = 1, 3 do
local preset = root.data.presets[i]
local card = panel(page, 72 + (i - 1) * 600, 146, 574, 804)
local title = "Configuration " .. i
local name = preset and preset.name or title

card.Paint = function(_, w, h)
R.Gradient(0, 0, w, h, 0, raised, glass, true)
R.Outline(0, 0, w, h, 0, root.index == i and C.gold or C.border)

if preset and root.index == i then UI.Icon("check", u(527), u(22), u(22), C.goldHover) end
end

label(card, string.format("CONFIGURATION %02d", i), "meta", 25, 1, 524, 64, C.muted)

local entry = UI.SearchEntry(card, title, false)
local field = entry:GetParent()
field:Dock(NODOCK)
place(field, 25, 65, 526, 54)
entry:SetText(root.names[i] or name)
entry:SetDrawLanguageID(false)
entry.OnValueChange = function(_, value) root.names[i] = value end

local prevKey = entry.OnKeyCodeTyped
entry.OnKeyCodeTyped = function(self, code)
if code == KEY_ESCAPE then
self:KillFocus()
handleEscape(root)

return true
end

if prevKey then return prevKey(self, code) end
end

if preset then
buildPresetSlotRows(card, root, preset)
else
label(card, "Aucune dotation enregistrée", "text18", 22, 349, 532, 80, C.muted, 5)
end

local function load()
local loaded = table.Copy(preset.items)
stripDisabledSkinsFromItems(loaded)
root.items, root.index, root.configs = loaded, i, false
chooseSlot(root, "primary")
renderPage(root)
end

local function save()
local value = string.Trim(entry:GetValue())

if value == "" then value = title end

if #value > 40 or value:find("%c") then
root.notice = "Nom trop long ou invalide."
renderPage(root)

return
end

local function confirm()
if not IsValid(root) then return end

root.index = i
sendLoadout(root, "save", i, value)
end

if preset then
root.confirmModal = T.Confirm("Remplacer la configuration", name, confirm)
else
confirm()
end
end

button(card, "CHARGER", 25, 713, 206, 60, "secondary", preset and load or nil)
button(card, preset and "REMPLACER" or "ENREGISTRER", 247, 713, 304, 60,
"primary", next(root.items) and save or nil)
end
end





local function stepAttachmentGroup(root, delta)
if not root.custom or isSearchFocused() then return end

local item = root.data and root.data.byClass and root.data.byClass[root.choice]

if not item then return end

local groups = resolveWeaponGroups(root, item.class)

if #groups <= 1 then return end

local nextIndex = math.Clamp((root.group or 1) + delta, 1, #groups)

if nextIndex == root.group then return end

root.group = nextIndex
root.groupIndex = groups[nextIndex].index

if #groups > 12 then
root.sqPages = root.sqPages or {}
root.sqPages[root.slot] = math.floor((nextIndex - 1) / SQ_PAGE_STEP) + 1
end

root.pendingOffer, root.attQuery, root.attScroll, root.notice = nil, "", nil, nil
renderPage(root)
end

local function currentSysTime()
return isfunction(SysTime) and SysTime() or RealTime()
end

local function detachEscapeHook()
if hook and hook.Remove then hook.Remove("PreRender", CFG.ESCAPE_HOOK) end

escWasDown = false
wasGameUIOpen = false
escSuppressUntil = 0
end

local function closeConfirmModal(root)
local modal = root and root.confirmModal

if not IsValid(modal) then return false end

root.confirmModal = nil

if modal.Close then
modal:Close()
else
modal:Remove()
end

return true
end

handleEscape = function(root)
if not IsValid(root) or root.mrpClosing then return end

local frame = isfunction(FrameNumber) and FrameNumber() or nil

if frame ~= nil and root.lastEscFrame == frame then
if gui and gui.HideGameUI then gui.HideGameUI() end

return
end

if frame ~= nil then root.lastEscFrame = frame end

escWasDown = true
wasGameUIOpen = false
escSuppressUntil = currentSysTime() + CFG.ESCAPE_SUPPRESS_SECONDS

if gui and gui.HideGameUI then gui.HideGameUI() end

if closeConfirmModal(root) then return end

back(root)
end

local function attachEscapeHook()
if not hook or not hook.Add then return end

escWasDown = input and input.IsKeyDown and input.IsKeyDown(KEY_ESCAPE) or false
wasGameUIOpen = gui and gui.IsGameUIVisible and gui.IsGameUIVisible() or false
escSuppressUntil = 0

hook.Add("PreRender", CFG.ESCAPE_HOOK, function()
local now = currentSysTime()
local escDown = input and input.IsKeyDown and input.IsKeyDown(KEY_ESCAPE) or false
local gameUIOpen = gui and gui.IsGameUIVisible and gui.IsGameUIVisible() or false
local escRising = escDown and not escWasDown
local uiRising = gameUIOpen and not wasGameUIOpen
escWasDown = escDown
wasGameUIOpen = gameUIOpen

if not IsValid(window) or window.mrpClosing then
if escRising or now >= escSuppressUntil then
detachEscapeHook()

return
end

if gameUIOpen and gui and gui.HideGameUI then
gui.HideGameUI()
wasGameUIOpen = false
end

return
end

if now < escSuppressUntil then
if gameUIOpen and gui and gui.HideGameUI then
gui.HideGameUI()
wasGameUIOpen = false
end

return
end

if escRising or uiRising then
handleEscape(window)
end
end)
end

back = function(root)
if root.configs then
root.configs = false
elseif root.custom then
root.custom = false
root.pendingOffer = nil
root.attQuery = ""
root.attScroll = nil
root.notice = nil
else
T.CloseOverlay(root)

return
end

renderPage(root)
end

local function header(root, page)
local data = root.data
local name = upper(root.character:GetName())
local balance = money(data.money)
local rank = ParadoxMRP.Ranks.GetPlayerRank(LocalPlayer())
local regiment = ParadoxMRP.JobRegiments[root.character:GetRegimentID()]
local unit = (rank and (rank.short or rank.name) or "") .. "   /   " .. (regiment and regiment.short or "")
local reg = "Régiment · " .. money(data.regimentMoney)
local escLabel = root.configs and "Retour à l’équipement" or (root.custom and "Armes" or "Fermer")
local f4 = ParadoxMRP.F4._cl

page.Paint = function(_, w)
R.Gradient(0, 0, w, u(110), 0, navStart, navEnd, true)
T.DrawBrand(u(112), u(55), u(52))
T.DrawText("ARMURERIE", "headline", u(168), u(55), C.text, 0, 1)
R.Rect(u(72), u(110), w - u(144), 1, 0, C.line)
R.Rect(u(72), u(984), w - u(144), 1, 0, C.line)
R.Rect(u(397), u(36), 1, u(38), 0, C.border)
R.Rect(u(1623), u(36), 1, u(38), 0, C.border)
f4.drawKey(u(72), u(1032), "ÉCHAP", escLabel, u(68), u)
end

local account = math.min(380, math.max(196, math.ceil(math.max(T.TextWidth(name, "action"),
T.TextWidth(unit, "meta")) / scale) + 32))
label(page, name, "action", 1623 - account, 28, account - 16, 28)
label(page, unit, "meta", 1623 - account, 60, account - 16, 20, C.muted)

local balanceRole = T.TextWidth(balance, "heading") <= u(152) and "heading" or "action"
local wallet = label(page, balance, balanceRole, 1632, 37, 152, 36, C.text, 5)
wallet:SetMouseInputEnabled(true)
wallet:SetTooltip(balance .. " · " .. reg .. " · Niveau " .. data.level)

local x = 422

for i, text in ipairs({"ÉQUIPEMENT", "CONFIGURATIONS"}) do
local active = root.configs == (i == 2)
local tab = button(page, text, x, 0, 208, 110, "ghost", function()
if active then return end

if i == 2 then captureActiveScroll(root) end

root.configs, root.custom, root.pendingOffer, root.notice = i == 2, false, nil, nil
renderPage(root)
end)
tab.Paint = function(self, w, h)
local hot = active or self:IsHovered() or self:HasFocus()

if hot then R.Gradient(0, 0, w, h, 0, C.transparent, active and accent()[3] or C.goldLight, true) end

if active then R.Rect(0, h - u(4), w, u(4), 0, C.gold) end

T.DrawText(text, "action", w / 2, h / 2, hot and C.text or C.muted, 1, 1)

return true
end
x = x + 208
end

button(page, "", 1800, 31, 48, 48, "icon", function() T.CloseOverlay(root) end).paradoxIcon = "close"

if root.notice then label(page, root.notice, "text18", 472, 1002, 920, 60, C.muted) end

if not root.configs then
local function apply()
sendLoadout(root, "apply", root.index, "")
end

button(page, "VALIDER L’ÉQUIPEMENT", 1480, 1004, 368, 58, "primary", next(root.items) and apply or nil)
end
end

renderPage = function(root)

if IsValid(root.viewport) then root.viewport:SetParent(vgui.GetWorldPanel()) end

local item = root.data.byClass[root.choice]
local showsAttachments = root.custom and item
local catalogColumn = root.catalogColumn


if IsValid(catalogColumn) and not root.configs and not showsAttachments and catalogColumn.isCurrent() then
catalogColumn:SetParent(vgui.GetWorldPanel())
else
catalogColumn = nil
end

root:Clear()
root.previewHovered = nil
root.statsState, root.updateStatsPanel = nil, nil
root.catList, root.attList = nil, nil

local w, h = ScrW(), ScrH()
scale = math.min(w / 1920, h / 1080)
root:SetSize(w, h)

local page = panel(root, 0, 0, 1920, 1080)
page:Center()
header(root, page)

if root.configs then
configs(root, page)
else
local left = panel(page, 72, 146, 396, 804)
local middle = catalogColumn or panel(page, 494, 146, 460, 804)
local right = panel(page, 980, 146, 868, 804)

root.rail = left
rail(root, left)

if showsAttachments then
attachmentsColumn(root, middle, item)
elseif catalogColumn then
middle:SetParent(page)
middle.refresh()
else
catalog(root, middle)
catalogColumn = middle
end

detail(root, right, item)
end

root.catalogColumn = catalogColumn

if IsValid(root.viewport) and (root.configs or not root.data.byClass[root.choice]) then root.viewport:Remove() end

root:RequestFocus()
end



local function refreshDetails(root)
if root.configs then return end

root.rail:Clear()
rail(root, root.rail)

if root.updateStatsPanel then
local selected, attID, shown, reference = activeRightSelection(root)
root.updateStatsPanel(shown and selected or nil, attID, shown, reference)
end
end

local function readEntityAttachments(entity)
local selected = {}
local skinsEnabled = A.AreWeaponSkinsEnabled()

for index, group in pairs(entity.Attachments or {}) do
local id = group.atts and group.atts[group.sel]

if isstring(id) and (skinsEnabled or not A.IsSkinAttachment(id)) then
selected[tostring(index)] = id
end
end

return selected
end

local function carried(ply, data)
local items = {}


local fieldKit = data.byClass[A.FieldKit] and ParadoxMRP.Medical.CarriesFieldKit(ply)
if fieldKit then items.utility = {class = A.FieldKit, attachments = {}} end

local seenTubes = false
for _, entity in ipairs(ply:GetWeapons()) do
local item = data.byClass[entity:GetClass()=="marnal_at4_2" and "marnal_at4" or entity:GetClass()]

if item and not (seenTubes and item.class=="marnal_at4") and (item.category ~= "medical" or (item.class == "marnal_medical_bandage" and not fieldKit)) and item.state == "owned" then
local key = item.slot
if item.class=="marnal_at4" then seenTubes=true end

if key == "utility" and items.utility then key = items.utility2 and "special" or "utility2" end

if not items[key] then
items[key] = {class = item.class, attachments = readEntityAttachments(entity)}
end
end
end

return items
end

local function findOptionInList(options, optID)
for _, opt in ipairs(options or {}) do
if opt.id == optID then return opt end
end

return nil
end

local function findGroupOption(groups, groupKey, optID)
for _, group in ipairs(groups) do
if tostring(group.index) == groupKey then
return findOptionInList(group.options, optID)
end
end

return nil
end

local function findOwnedOption(groups, groupKey, optID)
local opt = findGroupOption(groups, groupKey, optID)

if opt and opt.state == "owned" then return opt end

return nil
end

local function tryAutoMount(root, class, groups)
local pending = root.pendingAutoMount

if not pending or pending.class ~= class then return false end

root.pendingAutoMount = nil

local found = findOwnedOption(groups, pending.groupKey, pending.id)

if not found then return false end

local saved = root.items[pending.slot]

if not saved or saved.class ~= class then return false end

local trial = table.Copy(saved.attachments or {})
trial[pending.groupKey] = found.id

if table.Count(trial) > MAX_ATTS or not A.ValidateSelection(class, trial) then return false end

saved.attachments = trial

if root.choice == class and root.slot == pending.slot then
root.selected = table.Copy(trial)
root.pendingOffer = nil
end

return true
end

local function syncPendingOffer(root, groups)
local offer = root.pendingOffer

if not offer or not offer.option then return end

local opt = findGroupOption(groups, offer.groupKey, offer.option.id)

if not opt or opt.state == "owned" then
root.pendingOffer = nil

return
end

offer.option = opt
end

local function classUsedInLoadout(root, class)
for _, saved in pairs(root.items or {}) do
if saved.class == class then return true end
end

return false
end

local function open(data)
local ply = LocalPlayer()

if not IsValid(ply) or not ply:GetChar() or not ply:Alive() then return end

local char = ply:GetChar()

if IsValid(window) and window.character ~= char then window:Remove() end

if IsValid(window) then
window.stateRev = (window.stateRev or 1) + 1
window.data = data
window.notice = nil
window.weaponPotentialCache = nil
window.localGroupsByClass = {}

captureActiveScroll(window)

if not data.byClass[window.choice] then
chooseSlot(window, window.slot)
elseif window.custom and data.byClass[window.choice].state ~= "owned" then
window.custom, window.pendingOffer = false, nil
end

return renderPage(window)
end

local root = T.CreateOverlay("ParadoxMRPArmory")
window = root
root.character = char
root.data = data
root.items = carried(ply, data)
root.configs = false
root.index = 1
root.names = {}
root.stateRev = 1
root.detailsByClass = {}
root.detailsRequested = {}
root.localGroupsByClass = {}
root.sqPages = {}
chooseSlot(root, "primary")

root.Think = function(self)
if not IsValid(ply) or ply:GetChar() ~= char or not ply:Alive() then
self:Remove()

return
end

local now = RealTime()

if now >= (self.nextDetailsAt or 0) then
local target = nextDetailsClass(self)

if target then
self.nextDetailsAt = now + CFG.DETAILS_INTERVAL
self.detailsRequested[target] = {rev = self.stateRev, at = now}
net.Start("ParadoxMRP:ArmoryDetails")
net.WriteString(target)
net.SendToServer()
end
end

if self.custom and self.choice then
local entry = self.detailsByClass[self.choice]
local req = self.detailsRequested[self.choice]

if (not entry or entry.rev ~= self.stateRev) and req and now - req.at > CFG.DETAILS_TIMEOUT then
captureActiveScroll(self)
self.detailsByClass[self.choice] = {
groups = entry and entry.groups or {},
rev = self.stateRev,
}
self.notice = "Fiche indisponible. Rapprochez-vous de l’armurier."
renderPage(self)
end
end
end

root.OnKeyCodePressed = function(self, key)
if not key then return end

if key == KEY_ESCAPE then
handleEscape(self)
elseif key == KEY_LEFT then
stepAttachmentGroup(self, -1)
elseif key == KEY_RIGHT then
stepAttachmentGroup(self, 1)
end
end

root.OnRemove = function(self)
closeConfirmModal(self)

if window == self then window = nil end

if not IsValid(window) and currentSysTime() >= escSuppressUntil then
detachEscapeHook()
end
end

attachEscapeHook()
renderPage(root)

local options = {}

for _, saved in pairs(root.items) do
for _, group in ipairs(A.Groups(saved.class)) do
table.Add(options, group.options)
end
end

A.PreloadThumbnails(options)
end

net.Receive("ParadoxMRP:ArmoryDetails", function()
local class, raw = net.ReadString(), net.ReadString()

if not IsValid(window) then return end

local groups = util.JSONToTable(raw) or {}
local hadAuth = window.detailsByClass[class] ~= nil
window.detailsByClass[class] = {groups = groups, rev = window.stateRev}
window.detailsRequested[class] = nil

if window.choice == class then
window.weaponPotentialCache = nil
end

tryAutoMount(window, class, groups)

if window.choice == class then
syncPendingOffer(window, groups)
end

local affectsChoice = window.choice == class
local affectsLoadout = classUsedInLoadout(window, class)

if not affectsChoice and not affectsLoadout then return end

if isSearchFocused() and (not (window.custom and affectsChoice) or hadAuth) then
window.needsDeferredRefresh = true

if affectsChoice and window.updateStatsPanel then
local restSel, restAtt, restShow, restRef = activeRightSelection(window)
window.updateStatsPanel(restShow and restSel or nil, restAtt, restShow, restRef)
end

return
end

if window.custom and affectsChoice and window.groupIndex then
for i, grp in ipairs(groups) do
if grp.index == window.groupIndex then
window.group = i
break
end
end

if not groups[window.group] then
window.group = 1
window.groupIndex = groups[1] and groups[1].index or nil
end
end

if not window.custom or not affectsChoice then return refreshDetails(window) end

captureActiveScroll(window)
renderPage(window)
end)

net.Receive("ParadoxMRP:ArmoryState", function()
local data = {
money = net.ReadUInt(32),
regimentMoney = net.ReadUInt(32),
rankID = net.ReadUInt(7),
level = net.ReadUInt(7),
weapons = {},
byClass = {},
attachmentsByID = {},
presets = {},
}

local count = net.ReadUInt(7)

for i = 1, count do
local item = {
class = net.ReadString(),
name = net.ReadString(),
slot = net.ReadString(),
price = net.ReadUInt(24),
minRank = net.ReadUInt(7),
paymentSource = net.ReadString(),
model = net.ReadString(),
state = net.ReadString(),
reason = net.ReadString(),
category = net.ReadString(),
description = net.ReadString(),
image = net.ReadString(),
}
local raw = net.ReadString()

if raw ~= "" then item.requirements = util.JSONToTable(raw) end

data.weapons[i], data.byClass[item.class] = item, item
end

table.sort(data.weapons, function(a, b)
if a.category == b.category then return a.name < b.name end

return a.category < b.category
end)

local extras = net.ReadUInt(8)

for _ = 1, extras do
local id = net.ReadString()
data.attachmentsByID[id] = {
id = id,
name = net.ReadString(),
slot = net.ReadString(),
price = net.ReadUInt(24),
minLevel = net.ReadUInt(7),
paymentSource = net.ReadString(),
}
end

if net.ReadBool() then
local bounds = {}

for i = 1, #A.StatSpecs do
if net.ReadBool() then
bounds[A.StatSpecs[i].key] = {
best = net.ReadFloat(),
worst = net.ReadFloat(),
}
end
end

data.arsenalBounds = bounds
end

for i = 1, 3 do
local preset = util.JSONToTable(net.ReadString(), false, true)

if preset and istable(preset.items) then
stripDisabledSkinsFromItems(preset.items)
data.presets[i] = preset
end
end

open(data)
end)


net.Receive("ParadoxMRP:ArmoryApplied", function()
if IsValid(window) then T.CloseOverlay(window) end
end)

concommand.Add("paradoxmrp_armory", function()
net.Start("ParadoxMRP:ArmoryOpen")
net.SendToServer()
end)

local function resize()
if IsValid(window) then
captureActiveScroll(window)
renderPage(window)
end
end

hook.Add("OnScreenSizeChanged", "ParadoxMRP:ArmorySize", resize)
hook.Add("Paradox.UIScaleChanged", "ParadoxMRP:ArmoryScale", resize)


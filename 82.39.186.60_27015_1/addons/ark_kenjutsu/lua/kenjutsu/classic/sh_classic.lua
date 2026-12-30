-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/kenjutsu/classic/sh_classic.lua
-- Le katana classique utilise les services de combat et le lecteur de combos du serveur.
ARK_KEN_CLASSIC = ARK_KEN_CLASSIC or {}
local K = ARK_KEN_CLASSIC
K.Combo = "arkaia_ken_classic_m1"
K.Weapon = "ark_swep_katana"
K.GuardConfig = {maximum=100, meleeCost=20, techCost=35, regen=12.5,
    delay=2.5, breakTime=2, perfectWindow=.3, perfectCooldown=.7, perfectStun=.6}

-- LE STYLE A DEUX LAMES A SON PROPRE M1. Un joueur du Kenjutsu Expert (voie
-- ouverte, katana de forge en main) enchaine un autre montage que le M1
-- classique ; tout ce qui reconnaissait « le M1 » en comparant au seul nom
-- K.Combo (routage des contacts, trainee, coupure par une technique) passe
-- desormais par K.EstComboM1. Le montage lui-meme est declare par
-- sh_expert_style.lua.
K.Expert = K.Expert or {}
K.Expert.Combo = "arkaia_ken_classic_expert_m1"
-- Le meme M1 a deux lames, joue a la vitesse d'attaque de la Voie du Fer
-- (`attack_speed` de ken_expert_voie_fer, reglee sur le site). Monte par
-- sh_expert_style.lua, choisi au depart de l'enchainement (sv_classic.lua).
K.Expert.ComboVoieFer = "arkaia_ken_classic_expert_m1_voie_fer"
-- LA CANALISATION DE LA LAME DE CHAKRA (05/11/2026). Le coup special promet
-- +60 % de vitesse d'attaque, mais toutes les lames frappent par ce M1, dont
-- la cadence est dans le montage : le bonus ne se lisait que dans l'ancien
-- enchainement, que plus personne n'emprunte. Comme pour la Voie du Fer, le
-- M1 classique est monte une seconde fois, joue plus vite, et choisi au depart
-- d'un enchainement tant que la Canalisation brule (sv_classic.lua).
K.ComboCanalisation = "arkaia_ken_classic_m1_canalisation"
K.ArmeCanalisation = "ark_swep_lame_chakra"
-- Le registre des modules experts (sh_expert.lua), lu par le moteur classique.
K.Expert.Modules = K.Expert.Modules or {}
--- Ce combo est-il un M1 du style (classique ou a deux lames) ?
function K.EstComboM1(nom)
    return nom == K.Combo or nom == K.ComboCanalisation or nom == K.Expert.Combo or nom == K.Expert.ComboVoieFer
end
--- Ce combo est-il le M1 classique (cadence normale ou Canalisation) ?
function K.EstM1Classique(nom)
    return nom == K.Combo or nom == K.ComboCanalisation
end
--- Le bonus de vitesse de la Canalisation, en fraction (0.6 = 60 %), borne a [0, 2].
--- Lu dans la config de la lame, que le panel d'equilibrage reecrit.
function K.BonusCanalisation()
    local ab = ARK_SWORD_CONFIG and ARK_SWORD_CONFIG.GetAbility and ARK_SWORD_CONFIG:GetAbility(K.ArmeCanalisation)
    return math.Clamp(tonumber(ab and ab.attack_speed_bonus_pct) or 0, 0, 2)
end

-- LE SILENCE TOLERE. Une technique en cours s'arrete si le serveur reste trop
-- longtemps sans commande de deplacement du joueur (deconnexion, gel). La
-- premiere version coupait a 150 ms : sur ce serveur, un a-coup de trame de
-- 100 a 200 ms arrive plusieurs fois par heure (journal ark_lag_postmortem),
-- et chacun tuait la Percee en plein vol — « interrompu : stale », 16
-- septembre 2026. Trois quarts de seconde laissent passer l'a-coup et coupent
-- toujours un joueur qui a vraiment disparu. Le pas de mouvement, lui, reste
-- borne (voir sv_faucon.lua) pour ne pas traverser un mur apres l'attente.
K.SilenceMax=0.75

-- LA CONSOLE SE TAIT PAR DEFAUT. Les lignes de diagnostic (refus, lancement,
-- arret d'une Percee avec l'etat du joueur) coutent une mise en forme et une
-- ecriture par action ; sur le serveur ouvert, ca se voit (16 septembre).
-- `ark_ken_classic_debug 1` les rallume le temps d'une enquete.
-- PAS ARCHIVEE (22 octobre 2026) : allumee pour une enquete, elle etait restee
-- a 1 dans server.vdf et la console de prod se remplissait a chaque coup (M1,
-- refus, lancers). Elle repart a 0 a chaque redemarrage.
if SERVER and CreateConVar then
    CreateConVar("ark_ken_classic_debug","0",0,
        "Ecrit en console les refus, lancements et arrets du kenjutsu classique",0,1)
end
function K.Debug()
    local cv=SERVER and GetConVar and GetConVar("ark_ken_classic_debug")
    return cv~=nil and cv~=false and cv:GetBool()
end
-- LE CHAT SE TAIT AUSSI. Les refus (« Aucune cible disponible devant toi »,
-- « Indisponible »), les arrets de la Percee et les rappels de garde
-- remplissaient le chat a chaque touche pressee (17 septembre 2026). Ils ne
-- s'affichent plus qu'en mode enquete (ark_ken_classic_debug 1).
function K.Dire(p,txt)
    if not K.Debug() or not IsValid(p) or not p.ChatPrint then return end
    p:ChatPrint(txt)
end
-- TOUTES LES LAMES ONT LE KENJUTSU CLASSIQUE, PAS SEULEMENT LE KATANA.
-- Le chantier de septembre avait borne le style au katana de forge (T1 a T4,
-- un seul SWEP) ; les armes uniques gardaient l'ancien enchainement et
-- l'ancienne garde. Desormais toute arme sur `ark_swep_base_kenjutsu` en
-- herite (M1 en chaine, garde au clic droit, sorts), sauf celle qui pose
-- `ArkClassicKenjutsu=false` parce que ses clics font autre chose (flute,
-- eventail, bulle). Le coup special (R) reste propre a chaque arme.
function K.ClassicWeapon(w)
    if not IsValid(w) then return false end
    if w:GetClass()==K.Weapon then return true end
    return w.IsArkKenjutsu==true and w.ArkClassicKenjutsu~=false
end
--- LE COMBAT A UNE LAME D'ARK_TOSHI PREND LA MAIN. Quand il est actif pour ce
--- joueur (lame dégainée, hors Kenjutsu Expert à deux lames), l'enchainement,
--- le rangement et la posture du classique s'effacent devant lui (la garde du
--- classique est retiree du code le 22/11/2026).
--- Les cinq techniques et le coup special (R) restent ceux du classique.
--- Lu des deux cotes ; sans l'addon ark_toshi, rien ne change.
function K.Remplace(p)
    local T=Ark_Toshi
    return T~=nil and T.RemplaceClassique~=nil and T.RemplaceClassique(p)==true
end
--- LA GARDE COMMUNE D'ARK_TOSHI. Une lame ET Kenjutsu Expert a deux lames : garde
--- sur F, parade, brise-garde au clic droit, endurance. Les gestes du Kenjutsu
--- Expert (enchainement, pas, techniques) restent les siens ; seule la garde du
--- classique s'efface. Accord de Slayn du 16/11/2026.
function K.GardeCommune(p)
    local T=Ark_Toshi
    return T~=nil and T.GardeCommune~=nil and T.GardeCommune(p)==true
end
--- Ark_Toshi anime-t-il ce joueur en ce moment ? (une lame, ou sa garde pendant
--- le Kenjutsu Expert) : la locomotion du classique se retire.
function K.PiloteToshi(p)
    local T=Ark_Toshi
    return T~=nil and T.PiloteAnim~=nil and T.PiloteAnim(p)==true
end
--- La meme reponse pour une CLASSE d'arme, sans entite (client, dos du
--- porteur). `weapons.Get` rend la table du SWEP telle que declaree.
--- Memorise par classe : `weapons.Get` copie la table du SWEP a chaque appel,
--- et le dos du porteur pose la question a chaque image.
local classeClassique={}
function K.ClassicClass(class)
    if class==K.Weapon then return true end
    if not class then return false end
    local memo=classeClassique[class]
    if memo==nil then
        local stored=weapons and weapons.Get and weapons.Get(class)
        memo=stored~=nil and stored.IsArkKenjutsu==true and stored.ArkClassicKenjutsu~=false
        classeClassique[class]=memo
    end
    return memo
end
-- QUEL FICHIER REPOND, ET DANS QUEL ORDRE. Un clip peut nommer deux
-- sequences : la sienne (`sequence`, bibliotheque V2) et celle d'avant
-- (`legacy`). On demande la premiere, on retombe sur la seconde, et on retient
-- la reponse par modele — `LookupSequence` est un balayage du modele, et la
-- locomotion pose la question a chaque image.
local memoSeq=setmetatable({},{__mode="k"})
function K.SequenceId(ply,clip)
    if not IsValid(ply) or not clip then return -1 end
    local m=memoSeq[ply]
    local model=ply:GetModel()
    if not m or m.model~=model then m={model=model};memoSeq[ply]=m end
    local hit=m[clip]
    if hit==nil then
        local id=clip.sequence and ply:LookupSequence(clip.sequence) or -1
        local nom=clip.sequence
        if (not id or id<0) and clip.legacy then
            id=ply:LookupSequence(clip.legacy);nom=clip.legacy
        end
        hit={id=(id and id>=0) and id or -1,nom=nom}
        m[clip]=hit
    end
    return hit.id,hit.nom
end

-- `InKenjutsu` EN PREMIER. Ces deux tests sont appeles par les hooks
-- d'animation pour chaque joueur du PVS, a chaque image et a chaque tick :
-- 90 % des joueurs n'ont pas la lame sortie, et ils payaient huit appels
-- moteur avant ce test-la. Meme resultat, seul l'ordre change.
-- 09/12/2026 (FPS) : pour un JOUEUR du moteur (meta Player, type() de GMod = "Player"), IsValid et InKenjutsu lus
-- par les metas, sans le __index de player.lua (cascade CalcMainActivity : chaque joueur, chaque image) : même réponse.
-- Toute autre chose (PNJ, NULL, objet Lua) garde le chemin d'avant. Coupe-circuit ark_ken_lecture_joueur 0.
local PLY_MT, ENT_MT = FindMetaTable("Player"), FindMetaTable("Entity")
local cvLectureJoueur = CreateConVar("ark_ken_lecture_joueur", "1", FCVAR_REPLICATED,
    "1 = K.Selected lit IsValid et InKenjutsu sans le __index de player.lua pour les joueurs (0 = chemin d'avant)")
local lectureJoueur = cvLectureJoueur:GetBool()
timer.Create("Ark_Ken_LectureJoueur", 1, 0, function() lectureJoueur = cvLectureJoueur:GetBool() end)
function K.Selected(ply)
    if lectureJoueur and getmetatable(ply) == PLY_MT and type(ply) == "Player" then
        if not (PLY_MT.IsValid or ENT_MT.IsValid)(ply)
            or not (PLY_MT.GetNWBool or ENT_MT.GetNWBool)(ply, "InKenjutsu", false) then return false end
    elseif not IsValid(ply) or not ply:GetNWBool("InKenjutsu", false) then return false end
    if not ply:IsPlayer() or not ply:Alive() or ply:InVehicle() then return false end
    return K.ClassicWeapon(ply:GetActiveWeapon()) and true or false
end

-- Les sorts appris appartiennent au style, pas a la seule arme de base.
-- Les M1, gardes et coups speciaux propres aux armes restent inchanges.
function K.TechniqueSelected(ply)
    if not IsValid(ply) or not ply:GetNWBool("InKenjutsu",false) then return false end
    if not ply:IsPlayer() or not ply:Alive() or ply:InVehicle() then return false end
    local w=ply:GetActiveWeapon()
    return IsValid(w) and (w:GetClass()==K.Weapon or w.IsArkKenjutsu==true)
end

-- UN COUP RECU N'EST PAS UN CONTROLE. Chaque frappe pose un « hitstun » de
-- 0,22 s (0,40 s en lourd) qui bloque l'attaque : il sert a enchainer les M1,
-- mais il annulait aussi toute technique en cours et refusait celle qu'on
-- lancait sous les coups — « si tu te fais frapper ca les annule, retire ca »,
-- 25 septembre 2026. Pour les techniques, seuls les vrais controles comptent
-- (stun, sommeil, capture, peur...). Le M1, lui, garde le hitstun.
local COUPS_RECUS={hitstun=true}
-- Le micro-etourdissement du 4e coup M1 (0,35 s) est un coup recu, pas un
-- controle : il coupait la Rafale, Excalibur ou l'Enchainement en plein vol.
local MICRO={ken_classic_m1_finisher=true}
local function QueDesCoups(ply,ccType)
    local sources=ply._CC and ply._CC[ccType]
    if not sources then return false end
    local now=CurTime()
    for source,fin in pairs(sources) do
        if not MICRO[source] and (not isnumber(fin) or fin>now) then return false end
    end
    return true
end
--- `quoi` : l'action bloquee a tester ("attack" par defaut, ou "jutsu").
function K.ControleDur(ply,quoi)
    quoi=quoi or "attack"
    if not ARK_CC or not ARK_CC.IsBlocked then return false end
    -- Chemin court : rien ne bloque cette action, rien a trier.
    if not ARK_CC.IsBlocked(ply,quoi) then return false end
    if not (ARK_CC.Types and ARK_CC.Has) then return true end
    for ccType,def in pairs(ARK_CC.Types) do
        if not COUPS_RECUS[ccType] and ARK_CC.Has(ply,ccType) and not QueDesCoups(ply,ccType) then
            for _,action in ipairs(def.blocks or {}) do
                if action==quoi then return true end
            end
        end
    end
    return false
end

function K.Blocked(ply, technique)
    local selected=technique and K.TechniqueSelected or K.Selected
    local controle=technique and K.ControleDur(ply)
        or (not technique and ARK_CC and ARK_CC.IsBlocked and ARK_CC.IsBlocked(ply, "attack"))
    return not selected(ply) or ply:GetNWBool("IsStunned", false)
        or ply:GetNWBool("Ark_Stunned", false) or ply:GetNWBool("Ark_BlockActions", false)
        -- Capture Nuibari : gel + drapeau propre, invisible pour ARK_CC. Sans
        -- lui, la frappe deja engagee au moment de la capture touchait encore.
        or ply:GetNWBool("Nuibari_Stunned", false)
        or ply.Ark_CombatFrozen == true
        -- On charge son chakra lame en main, mais pas en frappant : comme aux
        -- poings, la charge bloque la frappe, la garde et les techniques.
        or ply:GetNWBool("IsChargingChakra", false)
        or controle
end

-- LES TECHNIQUES PARTENT AUSSI EN L'AIR (18 novembre 2026). Chaque technique
-- du style, classique comme experte, exigeait d'etre au sol : en sautant, en
-- tombant d'un toit ou juste apres un dash, la touche ne faisait rien — « ca
-- bloque trop les joueurs ». Le sol n'est plus exige. Restent refuses : tout
-- ce qui n'est pas la marche normale (echelle, noclip, vehicule, observateur)
-- et la nage. La cle `ken_techniques_au_sol` du panneau (categorie Kenjutsu
-- Tech, sh_equilibrage.lua) remet l'ancienne exigence a 1, pour toutes les
-- techniques d'un coup.
K.CLE_AU_SOL="ken_techniques_au_sol"
function K.AuSolExige()
    local v=ARK_E and tonumber(ARK_E(K.CLE_AU_SOL))
    return v~=nil and v>=1
end
--- Le corps peut-il lancer une technique d'ici ? (le reste des conditions
--- appartient a chaque technique : deja en cours, deplacement impose...)
function K.PeutPartir(p)
    if not IsValid(p) or p:GetMoveType()~=MOVETYPE_WALK then return false end
    -- En nageant, le sol manquait aussi : la nage reste refusee.
    if p.WaterLevel and p:WaterLevel()>=2 then return false end
    return not K.AuSolExige() or p:OnGround()
end
-- Le sol sous les pieds : le decor seulement (jamais un corps), en volume
-- (le joueur repose sur le point le plus haut de son empreinte, pas sous son
-- centre). MASK_PLAYERSOLID compterait un joueur debout dessous comme un sol.
--- Ou poser au sol ce qui part de p : sa position s'il est au sol, sinon le
--- sol sous lui a moins de `profondeur` unites (nil s'il n'y en a pas).
function K.SolSous(p,profondeur)
    local pos=p:GetPos()
    if p:OnGround() then return Vector(pos.x,pos.y,pos.z) end
    local tr=util.TraceHull({start=pos,endpos=pos-Vector(0,0,profondeur or 1024),
        mins=p:OBBMins(),maxs=p:OBBMaxs(),filter=p,mask=bit.bor(MASK_SOLID_BRUSHONLY or 0,CONTENTS_PLAYERCLIP or 0)})
    if tr.StartSolid or tr.AllSolid or not tr.Hit or not tr.HitNormal or tr.HitNormal.z<.7 then return nil end
    return Vector(tr.HitPos.x,tr.HitPos.y,tr.HitPos.z)
end

-- LA JAUGE D'UNE PARADE. 22/11/2026 : la garde du classique (clic droit) est
-- retiree ; ces trois fonctions et K.GuardConfig ne servent plus qu'a la parade
-- d'Enketsu (lames ailees, sv_lames_ailees.lua : arme hors du nouveau combat,
-- ses lames ne sont pas tenues en main). La configuration a appliquer est
-- recue, K.GuardConfig par defaut.
function K.NewGuard(now, cfg)
    cfg = cfg or K.GuardConfig
    return {value=cfg.maximum, last=now, regenAt=now, brokenUntil=0,
        perfectUntil=0, perfectReady=0, held=false, recovering=false, cfg=cfg}
end

function K.AdvanceGuard(s, now, cfg)
    cfg = cfg or K.GuardConfig
    local dt = math.max(0, now - math.max(s.last, s.regenAt, s.brokenUntil))
    if not s.held then s.value=math.min(cfg.maximum, s.value+dt*cfg.regen) end
    if s.value >= cfg.maximum then s.recovering=false end
    s.last=now
end

function K.ConsumeGuard(s, now, technique, cfg)
    cfg = cfg or K.GuardConfig
    s.value=math.max(0,s.value-(technique and cfg.techCost or cfg.meleeCost))
    s.last=now;s.regenAt=now+cfg.delay
    if s.value>0 then return false end
    s.held=false;s.perfectUntil=0;s.recovering=true
    s.brokenUntil=now+cfg.breakTime
    return true
end

function K.RegisterCombos()
    if not ARK_COMBOS then return false end
    local rows={
        {"arkaia_m_attack_chakrakatana_a_rightslash",49,28,9,17,"right"},
        {"arkaia_m_attack_chakrakatana_a_reversediagonalslash",43,25,9,17,"left"},
        {"arkaia_rengoku_a_p0012_v00_c00_atkcmbw02",47,24,4,14,"front"},
        {"arkaia_rengoku_a_p0012_v00_c00_atkcmbw04",58,45,11,40,"heavy"},
    }
    -- LA CADENCE SUIT LA VITESSE DU STYLE. Les images ne changent pas : on
    -- les joue plus vite (`rate`) et on rapproche d'autant le contact, la
    -- fenetre d'enchainement et le depart du coup suivant. A vitesse 1, les
    -- nombres sont exactement ceux d'avant.
    local function Monter(v)
        local combo={classic=true,clips={},events={}}
        local cursor=0
        for i,r in ipairs(rows) do
            combo.clips[i]={seq=r[1],layer=1,start=cursor,dur=r[3]/30/v,rate=v,
                cycleIn=0,cycleOut=r[3]/(r[2]-1),cancelAt=r[5]/r[3],blendIn=.10/v,
                hitAt=r[4]/30/v,swingAt=math.max(0,(r[4]-3)/30/v),reaction=r[6],
                finisher=i==#rows,damageIndex=i}
            cursor=cursor+r[5]/30/v
        end
        combo.duration=cursor
        return combo
    end
    local v=(K.Vitesse and K.Vitesse()) or 1
    ARK_COMBOS[K.Combo]=Monter(v)
    -- Toujours monte, meme a 0 : le client doit connaitre ce nom des que le
    -- serveur le joue.
    K.CanalisationMontee=K.BonusCanalisation()
    ARK_COMBOS[K.ComboCanalisation]=Monter(v*(1+K.CanalisationMontee))
    local reactions={front={"arkaia_enmu_a_p1011_v00_c00_dmg01_f",.6},
        left={"arkaia_enmu_a_p1011_v00_c00_dmg01_l",.6},
        right={"arkaia_enmu_a_p1011_v00_c00_dmg01_r",.6},
        heavy={"arkaia_enmu_a_p1011_v00_c00_dmg02_g",.8}}
    -- 22/11/2026 : les reactions « guard » et « broken » (coup bloque, garde
    -- brisee) ne servaient qu'a la garde du classique, retiree.
    for name,r in pairs(reactions) do
        ARK_COMBOS["arkaia_ken_classic_"..name]={classicReaction=true,duration=r[2],
            clips={{seq=r[1],layer=1,start=0,dur=r[2],cycleIn=0,cycleOut=.999,
                blendIn=.055,cancelAt=1}},events={}}
    end
    -- Le M1 a deux lames et ses reactions suivent la meme cadence : remontes
    -- ici, ils le sont aussi quand la vitesse du style change sur le site.
    if K.Expert and K.Expert.EnregistrerCombo then K.Expert.EnregistrerCombo() end
    return true
end
K.RegisterCombos()
-- sans valeur de retour : un ecouteur qui renvoie true/false coupe tous les suivants (21/11/2026)
hook.Add("Initialize","ArkaiaKenClassicCombos",function() K.RegisterCombos() end)
-- Le bonus de la Canalisation change au panel : on remonte (serveur pour le
-- rythme des contacts, client pour l'animation). Rien a faire s'il n'a pas bouge.
local function RemonterSiCanalisationChangee()
    if K.BonusCanalisation()~=K.CanalisationMontee then K.RegisterCombos() end
end
hook.Add("InitPostEntity","ArkaiaKenClassicCanalisation",RemonterSiCanalisationChangee)
if SERVER then
    hook.Add("ARK_EQ_ServerValueChanged","ArkaiaKenClassicCanalisation",RemonterSiCanalisationChangee)
    hook.Add("ARK_EQ_Refreshed","ArkaiaKenClassicCanalisation",RemonterSiCanalisationChangee)
    hook.Add("ARK_BalanceReloaded","ArkaiaKenClassicCanalisation",RemonterSiCanalisationChangee)
else
    hook.Add("ARK_EQ_ValuesSynced","ArkaiaKenClassicCanalisation",RemonterSiCanalisationChangee)
end


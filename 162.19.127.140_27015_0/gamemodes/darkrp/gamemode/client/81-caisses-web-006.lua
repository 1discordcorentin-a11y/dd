-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/81-caisses-web-006.lua

KAVEN = KAVEN or {}
KAVEN.CaissesWeb = KAVEN.CaissesWeb or {}
KAVEN.CaissesWeb[6] = [==[
x; width: 60px; height: 60px; transform: translateZ(0); pointer-events: none; }
.hero-evt .verrou { position: absolute; left: 0; top: 0; width: 60px; height: 60px; border-radius: 50%; display: grid; place-items: center; color: #FFD23F; background: rgba(12,9,9,.86); border: 2px solid rgba(255,210,63,.65); box-shadow: 0 10px 26px rgba(0,0,0,.5); animation: kv-surgit .4s cubic-bezier(.2,1.6,.4,1) .3s both; }
.vue.net .hero-evt .verrou { animation: none; }

.hero-evt.avant .fond { background: radial-gradient(34% 100% at 85% 84%, rgba(255,96,31,.34), transparent 70%), linear-gradient(90deg, #151113 0%, #191011 55%, #24100C 100%); border-color: rgba(255,170,90,.36); }
.hero-evt.avant .feu { height: 170px; opacity: .6; }
.hero-evt.avant .boite { opacity: .86; }
.hero-evt.apres .fond { background: linear-gradient(90deg, #14181A 0%, #191716 60%, #201A17 100%); border-color: rgba(244,247,243,.14); }
.hero-evt.apres .feu { display: none; }
.hero-evt.apres .boite { opacity: .8; }
.hero-evt.apres .milieu .k { color: rgba(244,247,243,.6); }


.carte .degats-c, .carte .badge-moins { transform: translateZ(0); }


.grille-cles.quatre { grid-template-columns: repeat(4, minmax(0, 1fr)); gap: 16px 12px; }
.grille-cles.quatre .tuile-cle { padding: 0 12px 14px; }
.grille-cles.quatre:not(.avec-evt) .tuile-cle img { width: 150px; height: 116px; }
.grille-cles.quatre .tuile-cle .nom { font-size: 15px; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
.grille-cles.quatre .tuile-cle .moins-t { left: 8px; top: 8px; }

.armes.avec-gants .liste button { height: 36px; }
.armes .liste button.gants { margin-top: 4px; }
.armes .liste button em { font-style: normal; display: flex; align-items: center; gap: 7px; }


.puce.S { background: rgba(255,59,59,.12); border-color: rgba(255,59,59,.5); }
#toast.feu { color: #2B0500; background: linear-gradient(180deg, #FFD23F, #FF8A1F); }
@keyframes kv-flamme { 0%, 100% { transform: none; } 22% { transform: scaleY(1.1) skewX(-2deg); } 48% { transform: scaleY(.96) skewX(1.6deg); } 74% { transform: scaleY(1.06) skewX(-1deg); } }


.scene-caisse.evt .feu { left: 44px; top: 44px; width: 440px; height: 232px; opacity: .94; -webkit-mask-image: linear-gradient(180deg, #000 68%, transparent 98%); }
.scene-caisse.evt.avant .feu { top: 126px; height: 140px; opacity: .6; }
.scene-caisse.evt.apres .feu { display: none; }
.scene-caisse.reveil .feu { animation: kv-flamme 1.7s ease-in-out 1; }
.scene-caisse.evt .boite { left: 138px; top: 12px; height: 260px; will-change: auto; transform: translateZ(0); animation-fill-mode: backwards; }
.scene-caisse .legende kv-feu { font-size: 38px; align-self: flex-start; }
.badges-scene .tag-evt { box-shadow: 0 8px 20px rgba(0,0,0,.35); animation: kv-surgit .4s cubic-bezier(.2,1.6,.4,1) .25s both; }
.vue.net .badges-scene .tag-evt { animation: none; }
.scene-caisse .legende .temps-evt { margin-top: 6px; display: flex; align-items: center; gap: 7px; font-size: 14px; font-weight: 700; color: #FFC78A; white-space: nowrap; }
.scene-caisse .legende .temps-evt .rebours-t { font-size: 14px; font-weight: 700; color: #FFE9C4; }
.scene-caisse .legende .temps-evt b { font-family: var(--texte); font-size: 14px; font-weight: 700; line-height: inherit; text-shadow: none; color: #FFD23F; }
.scene-caisse .legende .temps-evt.fini b { color: rgba(244,247,243,.82); }
.scene-caisse .legende .temps-evt.fini { color: rgba(244,247,243,.6); }

.b3d.ferme { gap: 10px; font-size: 21px; color: #FFD9A8; background: linear-gradient(180deg, #2A1A16, #1A0F0D); border: 1px solid rgba(255,170,90,.45); box-shadow: 0 6px 0 #0A0606; cursor: default; }
.b3d.ferme:hover, .b3d.ferme:active { transform: none; }


.duo-cles { display: flex; gap: 10px; }
.panneau .duo-cles { margin-top: 16px; }
.duo-cles .b3d { flex: 1; min-width: 0; height: 72px; flex-direction: column; gap: 3px; border-radius: 18px; }
.duo-cles .b3d b { font-family: var(--titre); font-weight: 400; font-size: 20px; line-height: 1; white-space: nowrap; }
.duo-cles .b3d small { display: flex; align-items: center; gap: 8px; font-family: var(--texte); font-size: 14px; font-weight: 700; letter-spacing: 0; }
.duo-cles .b3d small .kristal { margin-right: 0; }
.duo-cles .b3d s { font-size: 12px; font-weight: 600; opacity: .55; }
.duo-cles .b3d em { height: 19px; padding: 0 6px; border-radius: 6px; display: flex; align-items: center; font-style: normal; font-size: 11px; font-weight: 700; color: var(--or); background: #3A2600; }
.rangee .duo-cles .b3d { flex: none; width: 240px; height: 68px; border-radius: 20px; }


.tete-rares { margin-top: 16px; display: flex; }
.tete-rares .etiquette:first-child { flex: none; width: 412px; }
.tete-rares .etiquette .rubis { margin-right: -2px; }
.rares { margin-top: 8px; display: flex; gap: 16px; }
.secret-tuile { position: relative; flex: none; width: 396px; height: 132px; border-radius: 16px; overflow: hidden; background: radial-gradient(64% 120% at 26% 66%, rgba(255,90,40,.34), transparent 72%), radial-gradient(60% 90% at 26% 130%, rgba(255,210,63,.2), transparent 70%), #200C0D; border: 1px solid rgba(255,59,59,.75); }
.secret-tuile .brille { position: absolute; top: 0; bottom: 0; left: 0; width: 18%; background: linear-gradient(90deg, transparent, rgba(255,200,180,.16), transparent); will-change: transform; transform: translateX(-120%); animation: kv-reflet 2.2s ease-in-out .5s 1; }
.reveil .secret-tuile .brille { animation: kv-reflet 2.2s ease-in-out 1; }
.secret-tuile img { position: absolute; left: 8px; top: 24px; width: 212px; height: 84px; object-fit: contain; filter: drop-shadow(0 8px 10px rgba(0,0,0,.6)); }
.secret-tuile .t { position: absolute; left: 228px; right: 14px; top: 16px; bottom: 14px; display: flex; flex-direction: column; align-items: flex-start; }
.secret-tuile .a { font-size: 11px; font-weight: 700; letter-spacing: .12em; color: rgba(244,247,243,.55); white-space: nowrap; }
.secret-tuile .a em { font-style: normal; letter-spacing: .04em; color: #FF7A6B; }
.secret-tuile kv-feu { margin-top: 5px; font-size: 27px; }
.secret-tuile .pierres { margin-top: auto; gap: 1px; }
.secret-tuile .pierres i { width: 15px; height: 16px; }
.secret-tuile .pierres i.pris::before { width: 6px; height: 6px; }
.secret-tuile .serie { margin-top: 5px; font-size: 12px; font-weight: 700; color: #FF9486; white-space: nowrap; }
.rares .myth-tuile { flex: 1; min-width: 0; height: 132px; }
.myth-tuile.etroit img { left: 50%; top: 6px; width: 156px; height: 60px; margin-left: -78px; }
.myth-tuile.etroit .t { left: 12px; right: 12px; top: 68px; bottom: 11px; gap: 1px; }
.myth-tuile.etroit .a { display: none; }
.myth-tuile.etroit .s { font-size: 16px; }
.myth-tuile.etroit .bonus-m { display: none; }
.myth-tuile.etroit .serie { margin-top: 2px; font-size: 11px; white-space: nowrap; }
.myth-tuile.etroit .barre { margin-top: 4px; }


.tuile-evt { position: relative; width: 100%; height: 88px; margin-top: 16px; padding: 0 20px 0 156px; border-radius: 18px; display: flex; align-items: center; gap: 22px; text-align: left; transition: transform .18s ease; }
.tuile-evt:hover { transform: translateY(-3px); }
.tuile-evt .fond { position: absolute; left: 0; top: 0; right: 0; bottom: 0; border-radius: 18px; overflow: hidden; border: 1px solid rgba(255,122,31,.5); background: radial-gradient(26% 150% at 10% 90%, rgba(255,106,31,.5), transparent 72%), linear-gradient(90deg, #2C110A 0%, #181112 42%, #171112 100%); }
.tuile-evt.on .fond { border: 1.5px solid #FF8A1F; box-shadow: 0 0 0 5px rgba(255,122,31,.1); }
.tuile-evt .feu { left: -24px; bottom: -6px; width: 230px; height: 104px; opacity: .85; }
.tuile-evt.avant .feu { height: 60px; opacity: .55; }
.tuile-evt > img { position: absolute; left: 22px; bottom: 0; width: 116px; height: 96px; object-fit: contain; object-position: 50% 100%; transition: transform .3s cubic-bezier(.2,1.4,.4,1); }
.tuile-evt:hover > img { transform: translateY(-4px) scale(1.04); }
.tuile-evt .c { position: relative; display: flex; flex-direction: column; align-items: flex-start; gap: 6px; }
.tuile-evt .tag-evt { height: 20px; padding: 0 8px; border-radius: 6px; font-size: 10px; }
.tuile-evt kv-feu { font-size: 30px; }
.tuile-evt .temps { position: relative; display: flex; align-items: center; gap: 6px; font-size: 13px; font-weight: 700; white-space: nowrap; color: #FFC78A; }
.tuile-evt .temps .rebours-t { color: #FFE9C4; }
.tuile-evt .l { position: relative; margin-left: auto; padding-right: 30px; display: flex; flex-direction: column; align-items: flex-end; gap: 5px; font-size: 13px; font-weight: 700; white-space: nowrap; }
.tuile-evt .coche { right: 10px; top: 10px; }
.grille-cles.avec-evt { margin-top: 12px; gap: 12px 16px; }
.grille-cles.avec-evt .tuile-cle { height: 152px; padding-bottom: 12px; }
.grille-cles.avec-evt .tuile-cle img { width: 128px; height: 88px; }
.grille-cles.avec-evt .tuile-cle::before { top: 74px; }
.grille-cles.avec-evt .tuile-cle .l { margin-top: 4px; }
.achat .tete kv-feu { font-size: 28px; }
.mode-evt { flex: none; margin-top: 14px; height: 46px; padding: 0 14px; border-radius: 14px; display: flex; align-items: center; gap: 8px; font-size: 14px; white-space: nowrap; background: rgba(9,7,7,.6); border: 1px solid rgba(255,140,60,.4); }
.mode-evt b { font-weight: 700; color: #7FE8DC; }
.mode-evt span { margin-left: auto; font-weight: 700; color: #FFC78A; }
.mode-evt .rebours-t { margin: 0; color: #FFE9C4; }
.achat .b3d.ferme.payer { font-size: 19px; }
.vers-k { flex: none; margin-top: 10px; height: 46px; padding: 0 14px; border-radius: 14px; display: flex; align-items: center; gap: 10px; text-align: left; font-size: 13px; font-weight: 600; color: #7FE8DC; background: rgba(34,201,190,.08); border: 1px solid rgba(127,232,220,.32); transition: background .15s; }
.vers-k:hover { background: rgba(34,201,190,.16); }
.vers-k > span { flex: 1; color: rgba(244,247,243,.82); }


.vitrine kv-feu { margin-top: 8px; font-size: 44px; align-self: flex-start; }
.skin.secret { border-color: rgba(255,59,59,.6); }
.skin.manque.exclu { cursor: default; }
.skin.manque.exclu:hover { transform: none; }
.skin.manque.exclu .ou-trouver { color: #FFD23F; }


.case.secret { background: linear-gradient(180deg, rgba(255,59,59,0) 22%, rgba(255,70,40,.42) 100%), radial-gradient(closest-side, rgba(255,150,60,.3), transparent), #260A0C; border-color: rgba(255,59,59,.78); }
.case.secret.centre { border-color: rgba(255,170,120,.8); }
.case.battre.fort { animation: kv-coeur-fort .45s ease-in-out 6; }
.voie .case.battre.fort { animation: kv-coeur-voie .45s ease-in-out 6; }
@keyframes kv-coeur-fort { 0%, 100% { transform: scale(1.06); } 18% { transform: scale(1.2); } 40% { transform: scale(1.07); } 60% { transform: scale(1.14); } }
#fen.secret::after { opacity: 1; border-color: rgba(255,80,60,.85); }
#lueurFen.secret { box-shadow: 0 0 0 8px rgba(255,59,59,.1), 0 0 170px rgba(255,84,30,.42); }
#fondFen.secret { background: radial-gradient(62% 58% at 50% 42%, #5C1608 0%, #2C0E0B 52%, #0D1519 100%); }
.ouverture.secret .annonce-or span { display: flex; align-items: center; gap: 10px; color: #FF6A5E; }
.ouverture.secret .annonce-or b { color: #FFE4D8; text-shadow: 0 3px 0 #6B0A12, 0 0 30px rgba(255,84,40,.55); }
.ouverture.secret .aiguille { background: linear-gradient(180deg, #FFB3A6, #FF3B3B); box-shadow: 0 0 16px rgba(255,59,59,.85), 0 0 40px rgba(255,84,40,.4); }
.ouverture .dix, .ouverture .bilan-tete { transition: opacity .32s ease-out; }
.ouverture.fin .dix, .ouverture.fin .bandes, .ouverture.fin .bilan-tete { opacity: 0; pointer-events: none; }



.rv .phenix { position: absolute; background: center top / 100% 100% no-repeat; pointer-events: none; opacity: 0; transform: translateY(46px) scale(.42, .7); transform-origin: 50% 52%; will-change: transform; transition: opacity .3s ease-out, transform .85s cubic-bezier(.18,1.28,.4,1); }
.rv.go .phenix { opacity: 1; transform: none; }
.rv.pose .phenix { animation: kv-phenix 2.2s ease-in-out .5s 2; }
@keyframes kv-phenix { 0%, 100% { transform: none; } 45% { transform: translateY(-6px) scale(1.035, 1.05); } }

.feu-alerte { position: absolute; left: 0; right: 0; bottom: 0; height: 170px; z-index: 6; pointer-events: none; animation: kv-feu-fin 1s linear both; }
.feu-alerte i { position: absolute; left: -150px; right: -150px; bottom: -4px; background-position: 0 100%; background-repeat: repeat-x; transform-origin: 50% 100%; will-change: transform; animation-timing-function: ease-in-out; animation-fill-mode: both; }
.feu-alerte .b { height: 156px; background-size: 430px 156px; background-position: 215px 100%; opacity: .7; animation-name: kv-feu-b; }
.feu-alerte .a { height: 118px; background-size: 330px 118px; animation-name: kv-feu-a; }
@keyframes kv-feu-a { 0% { transform: translateY(105%) scaleY(.5); } 13% { transform: translateY(0) scaleY(1.1); } 24% { transform: scaleY(.95) skewX(1deg); } 38% { transform: scaleY(1.07) skewX(-1.5deg); } 52% { transform: scaleY(.97) skewX(1.2deg); } 66% { transform: scaleY(1.08) skewX(-1deg); } 80% { transform: scaleY(1) skewX(.8deg); } 90% { transform: translateY(0) scaleY(1.04); } 100% { transform: translateY(70%) scaleY(.6); } }
@keyframes kv-feu-b { 0% { transform: translateY(105%) scaleY(.4); } 16% { transform: translateY(0) scaleY(1.06); } 30% { transform: scaleY(1.1) skewX(-1.2deg); } 44% { transform: scaleY(.95) skewX(1deg); } 58% { transform: scaleY(1.09) skewX(-.8deg); } 72% { transform: scaleY(.98) skewX(1.4deg); } 88% { transform: translateY(0) scaleY(1.05); } 100% { transform: translateY(70%) scaleY(.6); } }
@keyframes kv-feu-fin { 0%, 88% { opacity: 1; } 100% { opacity: 0; } }
.rv.secret .rayons { left: 200px; top: -274px; width: 1000px; height: 1000px; }
.rv.secret .halo { left: 250px; top: -30px; width: 900px; height: 520px; }
.rv-txt .nom.S { font-size: 76px; }
.rv.secret .ombre-a { display: none; }
.rv.secret .degats-gain { background: #1A0708 !important; border-color: #FF3B3B !important; color: #FF8A7A !important; }
.plaque-num { height: 40px; padding: 0 14px; border-radius: 11px; display: flex; align-items: center; gap: 7px; background: #150607; border: 1.5px solid #FF3B3B; box-shadow: 0 0 0 3px rgba(255,59,59,.14); }
.plaque-num i { font-style: normal; font-size: 12px; font-weight: 700; letter-spacing: .1em; text-transform: uppercase; color: #FF9486; }
.plaque-num b { font-family: var(--titre); font-weight: 400; font-size: 26px; line-height: 1; color: #FFE4D8; }
.rv .plaque-num { opacity: 0; }
.rv.pose .plaque-num { animation: kv-tampon .42s cubic-bezier(.2,1.5,.4,1) .56s both; }
.rv-txt .chips { align-items: center; }
@keyframes kv-tampon { 0% { transform: scale(2.6) rotate(-7deg); opacity: 0; } 60% { transform: scale(.94) rotate(1deg); opacity: 1; } 100% { transform: none; opacity: 1; } }


.lot.secret .face .ruban-l { gap: 5px; }
.lot .face .ruban-l { gap: 5px; }
.lot .face .num-l { color: #FFB0A4; background: rgba(255,59,59,.2); }


body.spect #fondFen.secret { background: radial-gradient(45% 120% at 42% 50%, #5C1608 0%, #2C0E0B 55%, #0D1519 100%); }
body.spect .rv.secret .rayons { left: 510px; top: -360px; }
body.spect .rv.secret .halo { left: 560px; top: -120px; }
body.spect .rv-txt .nom.S { font-size: 74px; }


.rappel-s { flex: none; margin-top: auto; height: 42px; padding: 0 14px; border-radius: 13px; display: flex; align-items: center; gap: 10px; background: radial-gradient(60% 160% at 10% 70%, rgba(255,90,40,.24), transparent 72%), #200C0D; border: 1px solid rgba(255,59,59,.55); }
.rappel-s b { display: flex; align-items: center; gap: 6px; font-size: 14px; font-weight: 700; white-space: nowrap; color: var(--craie); }
.rappel-s .pierres { margin-left: auto; gap: 1px; }
.rappel-s .pierres i { width: 15px; height: 15px; }
.rappel-s .pierres i.pris::before { width: 6px; height: 6px; }
.rappel-s small { font-size: 12px; font-weight: 700; white-space: nowrap; color: #FF9486; }


.large .o-tete kv-feu { font-size: 32px; align-self: flex-start; }
.o-evt { height: 52px; padding: 0 18px; border-radius: 16px; display: flex; align-items: center; gap: 10px; font-size: 15px; font-weight: 700; white-space: nowrap; color: #FFC78A; background: rgba(9,7,7,.5); border: 2px solid rgba(255,140,60,.3); }
.o-evt .rebours-t { color: #FFE9C4; }
.o-evt .pierres { margin-left: auto; gap: 1px; }
.o-evt .pierres i { width: 16px; height: 16px; }
.o-evt .pierres i.pris::before { width: 6px; height: 6px; }
.puce .quoi .rubis { margin-right: 5px; vertical-align: -2px; }


.chip.niv { gap: 5px; letter-spacing: .04em; color: #06302E; background: var(--lagon); }
.skin .coin-g { position: absolute; left: 10px; top: 10px; display: flex; gap: 6px; }
.skin .coin-g .nb { position: static; }
.skin .niv { height: 22px; padding: 0 8px 0 6px; border-radius: 7px; display: flex; align-items: center; gap: 4px; font-size: 11px; font-weight: 700; letter-spacing: .06em; color: var(--lagon); background: rgba(10,31,38,.86); border: 1px solid rgba(127,232,220,.5); }
.skin .ou-trouver.niv { height: auto; padding: 0; border: 0; background: none; font-size: 12px; letter-spacing: 0; color: var(--lagon); }
.vitrine .actions .lie { flex: 2; height: 52px; padding: 0 14px; border-radius: 14px; display: flex; flex-direction: column; align-items: flex-start; justify-content: center; gap: 1px; font-size: 14px; font-weight: 700; color: var(--lagon); background: rgba(34,201,190,.07); border: 1px dashed rgba(127,232,220,.34); }
.vitrine .actions .lie small { font-size: 12px; font-weight: 600; opacity: 1; color: rgba(244,247,243,.6); white-space: nowrap; }


.vitrine.multi .im { top: 6px; height: 176px; }
.vitrine.multi::before { top: 164px; }
.exemplaires { position: absolute; left: 24px; bottom: 14px; width: 520px; height: 36px; display: flex; align-items: center; gap: 10px; }
.exemplaires .k { flex: none; font-size: 11px; font-weight: 700; letter-spacing: .12em; color: rgba(244,247,243,.55); }
.exemplaires .liste { flex: 1; min-width: 0; display: flex; gap: 6px; overflow-x: auto; }
.exemplaires .liste::-webkit-scrollbar { display: none; }
.copie { flex: none; height: 34px; padding: 0 11px; border-radius: 10px; display: flex; align-items: center; gap: 6px; font-size: 13px; font-weight: 700; white-space: nowrap; color: rgba(244,247,243,.78); background: rgba(5,15,20,.6); border: 1.5px solid rgba(244,247,243,.14); transition: border-color .15s, background .15s; }
.copie:hover { border-color: rgba(244,247,243,.42); }
.copie.on { color: var(--craie); background: rgba(255,209,102,.13); border-color: var(--or); }
.copie em, .copie-m em { font-style: normal; }
.copie .st, .copie-m .st { color: #FFB48A; }
.copie .num, .copie-m .num { color: #FFE29A; }
.copie .niv { color: var(--lagon); }
.copie .eq { flex: none; width: 16px; height: 16px; border-radius: 50%; display: grid; place-items: center; color: #06302E; background: var(--lagon); }
.copie .v { display: flex; align-items: center; gap: 3px; font-size: 11px; color: rgba(244,247,243,.55); }
.carte-modale .apercu .copie-m { font-size: 13px; font-weight: 700; color: rgba(244,247,243,.82); }
.aide-m.autres { margin-top: -6px; min-height: 0; font-size: 13px; color: rgba(244,247,243,.55); }
.tuile-c .coin-c { position: absolute; left: 6px; top: 6px; display: flex; gap: 4px; }
.tuile-c .coin-c .eq { position: static; }
.tuile-c .st-c { height: 18px; padding: 0 6px; border-radius: 6px; display: flex; align-items: center; font-size: 10px; font-weight: 700; color: #2E1200; background: #FFB48A; }


.grille-cles.cinq { grid-template-columns: repeat(5, minmax(0, 1fr)); gap: 16px 10px; }
.grille-cles.cinq .tuile-cle { padding: 0 10px 12px; }
.grille-cles.cinq:not(.avec-evt) .tuile-cle img { width: 132px; height: 112px; }
.grille-cles.cinq .tuile-cle .nom { font-size: 13.5px; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
.grille-cles.cinq .tuile-cle .l { font-size: 12px; }
.grille-cles.cinq .tuile-cle .moins-t { left: 6px; top: 6px; font-size: 9px; }
.armes.avec-cosm .liste button { height: 32px; font-size: 14px; }
.armes .liste button.cosm { margin-top: 0; }


.ouvrable { cursor: pointer; transition: transform .18s ease, border-color .18s; }
.ouvrable:hover { transform: translateY(-2px); border-color: rgba(127,232,220,.55); }
.myths.trois { grid-template-columns: repeat(3, minmax(0, 1fr)); }
.myths.trois .myth-tuile { height: 132px; }
.carte-modale.apercu { width: 1060px; padding: 0; gap: 0; background: none; border: 0; box-shadow: none; }
.ap { position: relative; width: 1060px; height: 580px; border-radius: 28px; overflow: hidden; border: 1px solid rgba(127,232,220,.24); box-shadow: 0 30px 80px rgba(0,0,0,.6); }
.ap .rayons { position: absolute; left: -110px; top: -230px; width: 1040px; height: 1040px; pointer-events: none; }
.ap-scene { position: absolute; left: 24px; top: 24px; width: 620px; height: 532px; }
.ap-3d, .ap-video, .ap-image { position: absolute; left: 0; top: 0; width: 100%; height: 100%; }
.ap-3d .ap-img, .ap-image img { position: absolute; left: 10px; top: 116px; width: 600px; height: 300px; object-fit: contain; filter: drop-shadow(0 22px 26px rgba(0,0,0,.55)); }
.ap-3d.en3d .ap-img { display: none; }
.ap-tourne { position: absolute; left: 0; right: 0; bottom: 6px; display: flex; align-items: center; justify-content: center; gap: 6px; font-size: 13px; font-weight: 700; color: rgba(244,247,243,.5); }
.ap-video .clip { position: absolute; left: 44px; top: 0; width: 532px; height: 532px; border-radius: 22px; object-fit: cover; background: #0A1F26; border: 1px solid rgba(244,247,243,.14); box-shadow: 0 24px 50px rgba(0,0,0,.5); }
.ap-video .son-c { position: absolute; left: 520px; top: 476px; z-index: 2; width: 44px; height: 44px; border-radius: 14px; display: grid; place-items: center; color: rgba(244,247,243,.85); background: rgba(5,15,20,.6); border: 1px solid rgba(244,247,243,.2); }
.ap-video .son-c.on { color: #06302E; background: var(--lagon); border-color: transparent; }

.clip-cadre { position: absolute; border-radius: 22px; overflow: hidden; background: #0A1F26; border: 2px solid rgba(244,247,243,.16); }
.clip-cadre .clip { position: absolute; left: 0; top: 0; width: 100%; height: 100%; object-fit: cover; }
.clip-cadre .son-c { position: absolute; right: 12px; bottom: 12px; z-index: 2; width: 40px; height: 40px; border-radius: 13px; display: grid; place-items: center; color: rgba(244,247,243,.9); background: rgba(5,15,20,.62); border: 1px solid rgba(244,247,243,.22); }
.clip-cadre .son-c.on { color: #06302E; background: var(--lagon); border-color: transparent; }
.rv-video .clip-cadre { left: 0; top: 0; width: 100%; height: 100%; }
.vitrine .clip-cadre.vit { left: 174px; top: 18px; width: 204px; height: 204px; border-radius: 18px; animation: kv-pose .6s cubic-bezier(.2,1.4,.4,1) both; }
.vitrine .clip-cadre.vit .son-c { right: 8px; bottom: 8px; width: 34px; height: 34px; border-radius: 11px; }
.ouvrable .survol { position: absolute; z-index: 0; object-fit: cover; opacity: 0; transition: opacity .22s ease; pointer-events: none; background: #0A1F26; }
.ouvrable .survol.joue { opacity: 1; }
.ouvrable.en-video.joue > img { visibility: hidden; }
.tuile .survol { left: 0; top: 0; width: 100%; height: 100%; }
.tuile .voile-survol { position: absolute; left: 0; right: 0; bottom: 0; height: 58%; z-index: 0; pointer-events: none; background: linear-gradient(180deg, transparent, rgba(5,15,20,.88)); }
.tuile.en-video .a, .tuile.en-video .s { position: relative; z-index: 1; }
.tuile.en-video .trait, .tuile.en-video .possede { z-index: 1; }
.tuile.en-video .a { color: rgba(244,247,243,.72); }
.myth-tuile .survol { left: 0; top: 0; width: 190px; height: 100%; }
.myth-tuile .voile-survol { display: none; }
.myth-tuile.en-video .t { z-index: 1; }

.myth-tuile.etroit .survol { width: 100%; }
.myth-tuile.etroit .voile-survol { display: block; position: absolute; left: 0; right: 0; bottom: 0; height: 62%; z-index: 0; pointer-events: none; background: linear-gradient(180deg, transparent, rgba(20,16,6,.92)); }
.ap-info { position: absolute; left: 676px; right: 44px; top: 0; bottom: 0; display: flex; flex-direction: column; justify-content: center; align-items: flex-start; gap: 10px; }
.ap-info .palier-chip { height: 32px; }
.ap-quoi { margin-top: 10px; font-size: 12px; font-weight: 700; letter-spacing: .16em; color: rgba(244,247,243,.55); }
.ap-nom { font-family: var(--titre); font-weight: 400; font-size: 40px; line-height: 1.08; }
.ap-ligne { font-size: 15px; font-weight: 600; line-height: 1.45; color: rgba(244,247,243,.8); }
.ap-serie { font-size: 14px; font-weight: 700; }
.ap-a { margin-top: 12px; display: flex; align-items: center; gap: 7px; font-size: 14px; font-weight: 700; color: rgba(244,247,243,.5); }
.ap-a.oui { color: var(--lagon); }
.ap-fermer { position: absolute; right: 18px; top: 18px; z-index: 3; width: 42px; height: 42px; border-radius: 14px; display: grid; place-items: center; background: rgba(240,106,90,.08); border: 1px solid rgba(240,106,90,.4); color: var(--alerte); }
.ap-fermer:hover { background: rgba(240,106,90,.18); }


#fen { background: linear-gradient(180deg, #143A46 0%, #0F2C36 60%, #0C252E 100%); }
.k2-liste .liste-defil { position: absolute; left: 0; right: 0; top: 0; bottom: 92px; padding: 0 32px; overflow: hidden; }
.k2-liste.avec-evt .liste-defil { overflow-y: auto; }
.k2-liste .direct { position: relative; left: auto; right: auto; top: auto; height: 34px; margin-top: 18px; display: flex; align-items: center; gap: 10px; overflow: hidden; -webkit-mask-image: linear-gradient(90deg, #000 94%, transparent); }
.k2-vieille { flex: none; height: 34px; padding: 0 12px; border-radius: 10px; display: flex; align-items: center; gap: 7px; font-size: 13px; font-weight: 700; color: #06302E; background: #7FE8DC; }
.k2-vieille b { font-weight: 700; }
.k2-grille { margin-top: 14px; display: grid; grid-template-columns: repeat(3, minmax(0, 1fr)); grid-auto-rows: 270px; gap: 16px; padding-bottom: 8px; }
.carte.k2-carte { position: relative; height: 270px; min-height: 0; padding: 0; border-radius: 22px; overflow: hidden; display: block; text-align: left; border: 1px solid rgba(var(--amb), .42);
	background: linear-gradient(200deg, rgba(var(--amb), .34) 0%, rgba(var(--amb), .1) 52%, rgba(6,20,26,.5) 100%), #123640; transition: transform .16s ease-out, border-color .16s; }
.carte.k2-carte:hover { transform: translateY(-4px); border-color: rgba(var(--amb), .95); }
.k2-lum { position: absolute; left: 12%; right: 12%; top: -6%; height: 88%; border-radius: 50%; background: radial-gradient(closest-side, rgba(255,255,255,.34), rgba(var(--amb), .5) 45%, transparent); pointer-events: none; }
.carte.k2-carte .boite { position: absolute; left: 50%; top: 10px; width: 326px; height: 196px; margin-left: -163px; object-fit: contain; object-position: 50% 100%; transition: transform .22s cubic-bezier(.2,1.3,.4,1); animation: none; }
.carte.k2-carte:hover .boite { transform: scale(1.06) translateY(-2px); }
.carte.k2-carte.reveil .boite { animation: kv-flotte 1.8s ease-in-out 1; }
.k2-pied { position: absolute; left: 0; right: 0; bottom: 0; height: 72px; padding: 0 14px 0 18px; display: flex; align-items: center; gap: 10px; background: linear-gradient(180deg, rgba(6,20,26,.0), rgba(6,20,26,.72) 34%); }
.k2-pied .c { flex: 1; min-width: 0; display: flex; flex-direction: column; gap: 4px; }
.k2-pied b { font-family: var(--titre); font-weight: 400; font-size: 25px; line-height: 1; color: #fff; text-shadow: 0 2px 0 rgba(0,0,0,.4); white-space: nowrap; }
.k2-pied em { display: inline-block; margin-left: 10px; padding: 4px 8px; border-radius: 7px; vertical-align: 4px; font-family: var(--texte); font-style: normal; font-size: 11px; font-weight: 700; letter-spacing: .04em; line-height: 1; text-shadow: none; color: #F4F7F3; background: rgba(244,247,243,.18); }
.k2-pied em.or { color: #3A2600; background: #FFD166; }
.k2-pied em.turq { color: #06302E; background: #7FE8DC; }
.k2-pied .c span { font-size: 13px; font-weight: 600; color: var(--acc); white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
.k2-prix { flex: none; height: 40px; padding: 0 13px; border-radius: 12px; display: flex; align-items: center; gap: 6px; font-family: var(--titre); font-size: 20px; color: #3A2600; background: linear-gradient(180deg, #FFE7A6, #FFD166 60%, #EBAF35); box-shadow: 0 3px 0 #A87416; }
.k2-prix.a { color: #06302E; background: linear-gradient(180deg, #A2F5EB, #22C9BE); box-shadow: 0 3px 0 #12807A; }
.k2-bas { position: absolute; left: 32px; right: 32px; bottom: 20px; height: 66px; display: flex; gap: 16px; }
.k2-jour { flex: 1; min-width: 0; padding: 0 12px 0 14px; border-radius: 18px; display: flex; align-items: center; gap: 14px; background: rgba(6,20,26,.42); border: 1px solid rgba(127,232,220,.14); }
.k2-jour.dispo { background: linear-gradient(90deg, rgba(34,201,190,.3), rgba(34,201,190,.1)); border-color: rgba(127,232,220,.5); }
.k2-jour img { width: 62px; height: 48px; object-fit: contain; }
.k2-jour .c { flex: 1; min-width: 0; display: flex; flex-direction: column; gap: 3px; }
.k2-jour .c b { font-size: 16px; font-weight: 700; white-space: nowrap; }
.k2-jour .c small { font-size: 13px; font-weight: 500; color: rgba(244,247,243,.66); white-space: nowrap; }
.k2-jour sup { font-size: 8px; }
.jours-k2 { display: flex; gap: 5px; }
.jours-k2 i { width: 28px; height: 28px; border-radius: 9px; display: grid; place-items: center; font-style: normal; font-size: 12px; font-weight: 700; color: rgba(244,247,243,.5); background: rgba(244,247,243,.07); }
.jours-k2 i.fait { color: #7FE8DC; background: rgba(34,201,190,.22); }
.jours-k2 i.auj { color: #06302E; background: #7FE8DC; }
.jours-k2 i.fin { color: #FFD166; background: rgba(255,209,102,.16); }
.k2-jour .b3d { height: 42px; padding: 0 22px; border-radius: 13px; font-size: 16px; box-shadow: 0 4px 0 #12807A; }
.k2-coll, .k2-double { flex: none; width: 400px; padding: 0 20px; border-radius: 18px; display: flex; flex-direction: column; justify-content: center; gap: 9px; background: rgba(6,20,26,.42); border: 1px solid rgba(127,232,220,.14); text-align: left; }
.k2-coll:hover { border-color: rgba(127,232,220,.5); }
.k2-coll .l { display: flex; justify-content: space-between; font-size: 14px; font-weight: 600; color: rgba(244,247,243,.7); }
.k2-coll .l b { font-size: 16px; font-weight: 700; color: #F4F7F3; }
.k2-coll .barre { height: 8px; border-radius: 4px; overflow: hidden; background: rgba(127,232,220,.14); }
.k2-coll .barre i { display: block; height: 100%; border-radius: 4px; background: linear-gradient(90deg, #22C9BE, #7FE8DC); }
.k2-double { flex-direction: row; align-items: center; justify-content: flex-start; gap: 13px; color: #3A2600; background: linear-gradient(180deg, #FFE7A6, #FFD166); border: 0; }
.k2-double b { display: block; font-family: var(--titre); font-weight: 400; font-size: 17px; line-height: 1.15; }
.k2-double small { font-size: 13px; font-weight: 600; color: rgba(58,38,0,.75); }


.scene-caisse.k2-scene { left: 32px; top: 22px; width: 904px; height: 416px; border-radius: 24px; border: 1px solid rgba(var(--amb), .5); background: linear-gradient(200deg, rgba(var(--amb), .46), rgba(var(--amb), .12) 60%, rgba(6,20,26,.35)), #123640; }
.scene-caisse.k2-scene .rayons { left: 52px; top: -190px; width: 800px; height: 800px; }
.scene-caisse.k2-scene .k2-lum { left: 18%; right: 18%; top: -8%; height: 100%; }
.scene-caisse.k2-scene .boite { left: 168px; top: 10px; width: 568px; height: 346px; object-position: 50% 100%; animation: kv-pose .5s cubic-bezier(.2,1.3,.4,1) both; }
.scene-caisse.k2-scene .onde { left: 352px; top: 100px; }
.scene-caisse .retour { z-index: 3; }
.k2-nav { position: absolute; z-index: 3; right: 16px; top: 16px; display: flex; gap: 8px; }
.k2-nav button { width: 38px; height: 38px; border-radius: 12px; display: grid; place-items: center; color: #F4F7F3; background: rgba(6,20,26,.45); transition: background .15s; }
.k2-nav button:hover { background: rgba(6,20,26,.8); }
.k2-titre { position: absolute; z-index: 2; left: 0; right: 0; bottom: 0; height: 104px; padding: 0 26px 18px; display: flex; flex-direction: column; justify-content: flex-end; gap: 6px; background: linear-gradient(180deg, transparent, rgba(6,20,26,.78)); pointer-events: none; }
.k2-titre b, .k2-titre kv-feu { font-family: var(--titre); font-weight: 400; font-size: 42px; line-height: 1; color: #fff; text-shadow: 0 3px 0 rgba(0,0,0,.4); }
.k2-titre span { font-size: 16px; font-weight: 600; color: var(--acc); }
.k2-objet::after { display: none; }
.k2-objet .k2-nomme::before { content: ''; position: absolute; z-index: -1; left: -26px; bottom: -22px; width: 904px; height: 150px; background: linear-gradient(180deg, transparent, rgba(6,20,26,.78)); }
.k2-sol { position: absolute; left: 22%; right: 22%; bottom: 70px; height: 34px; border-radius: 50%; background: radial-gradient(closest-side, rgba(4,14,18,.5), transparent); }
.k2-arme { position: absolute; cursor: grab; }
.k2-arme > img { width: 100%; height: 100%; object-fit: contain; pointer-events: none; }
.k2-arme canvas, .rv-objet canvas { position: absolute; left: 50%; top: 50%; pointer-events: none; transform: translate(-50%, -50%); }
.tournable.prise { cursor: grabbing; }
.tournable.tourne > img, .tournable.tourne > .balai { visibility: hidden; }
.scene-caisse .k2-arme { left: 82px; top: 16px; width: 740px; height: 306px; animation: kv-arrive .34s cubic-bezier(.2,1.2,.4,1) both; }
@keyframes kv-arrive { from { opacity: 0; transform: translateX(34px) scale(.94); } to { opacity: 1; transform: none; } }
.vue.net .scene-caisse .k2-arme { animation: kv-arrive .34s cubic-bezier(.2,1.2,.4,1) both; }
.k2-nomme { position: absolute; z-index: 2; left: 26px; bottom: 22px; display: grid; grid-template-columns: auto auto; justify-content: start; align-items: center; gap: 7px 12px; pointer-events: none; }
.k2-nomme .a { font-size: 13px; font-weight: 700; letter-spacing: .12em; color: rgba(255,255,255,.82); }
.k2-nomme b { grid-column: span 2; font-family: var(--titre); font-weight: 400; font-size: 40px; line-height: 1; color: #fff; text-shadow: 0 3px 0 rgba(0,0,0,.42); white-space: nowrap; }
.k2-faits { position: absolute; z-index: 2; right: 22px; bottom: 22px; display: flex; gap: 8px; pointer-events: none; }
.k2-nomme .palier-chip { justify-self: start; }
.k2-astuce { position: absolute; z-index: 2; right: 16px; top: 16px; height: 34px; padding: 0 13px; border-radius: 11px; display: flex; align-items: center; gap: 7px; font-size: 13px; font-weight: 700; color: #fff; background: rgba(6,20,26,.45); pointer-events: none; }
.k2-objet:active .k2-astuce { opacity: 0; }
.k2-faits span { height: 32px; padding: 0 12px; border-radius: 10px; display: flex; align-items: center; gap: 7px; font-size: 15px; font-weight: 700; color: #fff; background: rgba(6,20,26,.55); }
.k2-faits span.or { color: #FFE29A; }
.k2-faits span.turq { color: #7FE8DC; }
.k2-video { position: absolute; left: 292px; top: 14px; width: 320px; height: 320px; border-radius: 20px; overflow: hidden; border: 3px solid rgba(255,255,255,.5); }
.k2-video .clip { width: 100%; height: 100%; object-fit: cover; }

.k2-panneau { position: absolute; right: 32px; top: 22px; width: 416px; height: 416px; padding: 18px; border-radius: 24px; display: flex]==]


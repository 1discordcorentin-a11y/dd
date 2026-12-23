-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/81-caisses-web-004.lua

KAVEN = KAVEN or {}
KAVEN.CaissesWeb = KAVEN.CaissesWeb or {}
KAVEN.CaissesWeb[4] = [==[
er: drop-shadow(0 8px 10px rgba(0,0,0,.5)); }
.annonce .a { margin-top: 6px; font-size: 10px; font-weight: 700; letter-spacing: .1em; color: rgba(244,247,243,.44); }
.annonce .a em { font-style: normal; color: #FFB48A; }
.annonce .s { font-size: 15px; font-weight: 700; line-height: 1.2; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
.annonce .chips { position: absolute; right: 10px; top: 10px; margin: 0; }
.annonce .chips .chip { height: 22px; font-size: 11px; padding: 0 8px; border-radius: 7px; }
.annonce .bas { margin-top: auto; display: flex; align-items: center; justify-content: space-between; gap: 8px; }
.annonce .bas b { font-family: var(--titre); font-weight: 400; font-size: 16px; color: var(--or); white-space: nowrap; }
.annonce .qui { margin-top: 4px; font-size: 11px; font-weight: 600; color: rgba(244,247,243,.4); white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
.annonce .trait { position: absolute; left: 0; right: 0; bottom: 0; height: 4px; }
.b3d.petit, .bplat.petit { height: 32px; padding: 0 12px; border-radius: 10px; font-family: var(--texte); font-size: 13px; font-weight: 700; letter-spacing: 0; box-shadow: 0 3px 0 var(--turq-f); }
.bplat.petit { box-shadow: none; }
.bplat.plus { grid-column: 1 / -1; height: 44px; }
.marche-vide { position: absolute; left: 32px; right: 32px; top: 92px; bottom: 52px; display: flex; flex-direction: column; align-items: center; justify-content: center; gap: 10px; font-size: 15px; font-weight: 600; color: rgba(244,247,243,.6); text-align: center; }
.marche-vide b { font-family: var(--titre); font-weight: 400; font-size: 24px; color: var(--craie); margin-top: 6px; }
.marche-note { position: absolute; left: 32px; right: 32px; bottom: 18px; text-align: center; font-size: 12px; font-weight: 600; color: rgba(244,247,243,.38); }


#modale { position: absolute; z-index: 8; left: 0; top: 0; width: 1400px; height: 800px; display: none; align-items: center; justify-content: center; background: rgba(5,15,20,.66); }
#modale.on { display: flex; animation: kv-fondu .18s ease-out; }
.carte-modale { width: 520px; padding: 28px; border-radius: 24px; display: flex; flex-direction: column; gap: 16px; background: linear-gradient(180deg, #16404C, #0F2A33); border: 1px solid rgba(127,232,220,.2); box-shadow: 0 30px 80px rgba(0,0,0,.6); animation: kv-surgit .25s cubic-bezier(.2,1.4,.4,1); }


.offre { display: flex; flex-direction: column; gap: 14px; }
.o-tete { display: flex; align-items: center; gap: 16px; }
.o-tete img { width: 120px; height: 96px; object-fit: contain; }
.o-tete > span { display: flex; flex-direction: column; gap: 4px; }
.o-tete b { font-family: var(--titre); font-weight: 400; font-size: 28px; line-height: 1; }
.o-sous { font-size: 14px; font-weight: 600; color: rgba(244,247,243,.72); }
.o-packs { display: grid; grid-template-columns: repeat(4, minmax(0, 1fr)); gap: 10px; }
.o-pack { position: relative; height: 112px; padding: 12px 6px 10px; border-radius: 16px; display: flex; flex-direction: column; align-items: center; gap: 2px; background: rgba(5,15,20,.45); border: 1.5px solid rgba(255,255,255,.08); }
.o-pack b { font-family: var(--titre); font-weight: 400; font-size: 28px; line-height: 1; }
.o-pack > span { font-size: 12px; font-weight: 700; color: rgba(244,247,243,.6); }
.o-pack u { margin-top: auto; text-decoration: none; font-family: var(--titre); font-size: 15px; color: var(--craie); }
.o-pack .r { position: absolute; right: 6px; top: 6px; font-style: normal; font-size: 10px; font-weight: 700; padding: 2px 5px; border-radius: 6px; color: #3A2600; background: var(--or); }
.o-pack .double { position: absolute; left: 6px; top: 6px; font-style: normal; font-size: 10px; font-weight: 700; padding: 2px 5px; border-radius: 6px; color: #06302E; background: var(--lagon); }
.o-pack s { position: absolute; left: 0; right: 0; bottom: -9px; margin: 0 auto; width: max-content; padding: 1px 7px; border-radius: 6px; text-decoration: none; font-size: 10px; font-weight: 700; color: #06302E; background: var(--turq); }
.o-pack.on { border-color: var(--turq); background: rgba(34,201,190,.1); }
.o-payer { margin-top: 6px; height: 64px; font-size: 24px; border-radius: 18px; }
.o-dollars { height: 44px; padding: 0 16px; border-radius: 14px; display: flex; align-items: center; justify-content: space-between; font-size: 13px; font-weight: 700; color: var(--or); background: rgba(255,209,102,.07); border: 1px solid rgba(255,209,102,.25); }
.o-dollars b { font-family: var(--titre); font-weight: 400; font-size: 16px; }
.o-dollars.court { opacity: .55; }
.o-bas { display: flex; justify-content: space-between; }
.o-bas button { font-size: 13px; font-weight: 700; color: rgba(244,247,243,.6); }
.o-bas button:hover { color: var(--craie); }
.carte-modale .k { font-size: 12px; font-weight: 700; letter-spacing: .14em; color: rgba(244,247,243,.5); }
.carte-modale .apercu { height: 120px; padding: 0 18px 0 8px; border-radius: 16px; display: flex; align-items: center; gap: 16px; border: 1px solid rgba(255,255,255,.08); }
.carte-modale .apercu img { width: 200px; height: 100px; object-fit: contain; filter: drop-shadow(0 8px 10px rgba(0,0,0,.5)); }
.carte-modale .apercu > span { display: flex; flex-direction: column; gap: 4px; }
.carte-modale .apercu .a { font-size: 11px; font-weight: 700; letter-spacing: .1em; color: rgba(244,247,243,.5); }
.carte-modale .apercu b { font-family: var(--titre); font-weight: 400; font-size: 24px; line-height: 1.05; }
.champ { height: 60px; padding: 0 18px; border-radius: 16px; display: flex; align-items: center; gap: 12px; background: rgba(5,15,20,.5); border: 1.5px solid rgba(127,232,220,.4); }
.champ span { font-size: 14px; font-weight: 700; color: rgba(244,247,243,.6); }
.champ input { flex: 1; min-width: 0; height: 56px; border: 0; outline: 0; background: transparent; text-align: right; font-family: var(--titre); font-size: 26px; color: var(--or); }
.champ i { font-style: normal; font-family: var(--titre); font-size: 22px; color: var(--or); }
.rapides { display: flex; gap: 8px; }
.rapides .bplat { flex: 1; height: 38px; font-size: 13px; }
.aide-m { min-height: 18px; text-align: center; font-size: 14px; font-weight: 600; color: rgba(244,247,243,.64); }
.aide-m b { color: var(--or); }
.aide-m.faux { color: var(--alerte); }
.prix-m { text-align: center; font-family: var(--titre); font-size: 40px; line-height: 1; color: var(--or); }
.rangee-m { display: flex; gap: 12px; }
.rangee-m .bplat { flex: 1; height: 56px; font-size: 15px; border-radius: 16px; }
.rangee-m .b3d { flex: 1.4; height: 56px; border-radius: 16px; }
.rangee-m .b3d b { font-family: var(--titre); font-weight: 400; font-size: 20px; }


.ouverture { position: absolute; left: 0; top: 0; width: 1400px; height: 720px; }
.ouverture .tete { position: absolute; left: 32px; right: 32px; top: 24px; height: 80px; display: flex; align-items: center; gap: 16px; }
.ouverture .vign { flex: none; width: 96px; height: 80px; border-radius: 16px; display: grid; place-items: center; background: rgba(5,15,20,.35); }
.ouverture .vign img { width: 92px; height: 76px; object-fit: contain; }
.ouverture .tete b { font-family: var(--titre); font-weight: 400; font-size: 26px; line-height: 1; }
.ouverture .tete .sous { font-size: 14px; font-weight: 600; color: rgba(244,247,243,.64); }
.ouverture .passer { margin-left: auto; height: 44px; padding: 0 12px 0 18px; border-radius: 14px; display: flex; align-items: center; gap: 12px; font-size: 15px; font-weight: 700; color: rgba(244,247,243,.82); background: rgba(5,15,20,.45); border: 1px solid rgba(244,247,243,.1); }
.ouverture .passer .kbd { font-size: 11px; letter-spacing: .08em; padding: 4px 8px; border-radius: 7px; background: rgba(244,247,243,.08); color: rgba(244,247,243,.64); }

.bande { position: absolute; left: 0; right: 0; top: 144px; height: 280px; background: rgba(5,15,20,.5); border-top: 1px solid rgba(127,232,220,.1); border-bottom: 1px solid rgba(127,232,220,.1); }
.bande .fenetre { position: absolute; left: 0; top: 0; right: 0; bottom: 0; overflow: hidden; }

.bord { position: absolute; z-index: 1; top: 0; bottom: 0; width: 210px; pointer-events: none; }
.bord.g { left: 0; background: linear-gradient(90deg, #0A1C23, rgba(10,28,35,0)); }
.bord.d { right: 0; background: linear-gradient(270deg, #0A1C23, rgba(10,28,35,0)); }
.spot { position: absolute; left: 0; top: 0; right: 0; bottom: 0; opacity: 0; transition: opacity .35s ease-out; pointer-events: none; }
.arret .spot { opacity: 1; }
.bande .rail { position: absolute; left: 0; top: 20px; height: 240px; will-change: transform; }
.case { position: absolute; top: 0; width: 208px; height: 240px; border-radius: 18px; overflow: hidden; display: grid; place-items: center; background: #12313B; border: 1px solid rgba(255,255,255,.08); }
.case img { position: relative; width: 182px; height: 126px; object-fit: contain; }
.ombre-c { position: absolute; left: 18%; right: 18%; top: 62%; height: 18%; border-radius: 50%; background: radial-gradient(closest-side, rgba(0,0,0,.42), transparent); pointer-events: none; }
.case .trait { position: absolute; left: 0; right: 0; bottom: 0; height: 6px; }
.case.myst { background: linear-gradient(180deg, rgba(255,209,102,0) 25%, rgba(255,209,102,.34) 100%), radial-gradient(closest-side, rgba(255,226,154,.3), transparent), #2A2008; border-color: rgba(255,209,102,.62); }
.case .coin { position: absolute; right: 10px; top: 8px; line-height: 0; }
.voie .case .coin { right: 5px; top: 4px; }
.case.centre { transform: scale(1.045); border-color: rgba(255,226,154,.55); }
.bande::after { content: ''; position: absolute; left: 0; right: 0; top: 0; height: 90px; background: linear-gradient(180deg, rgba(255,255,255,.05), transparent); pointer-events: none; }
.case.gagne { z-index: 2; transition: transform .3s cubic-bezier(.2,1.4,.4,1); transform: scale(1.06); }

.case.battre { animation: kv-coeur-case .8s ease-in-out 2; }
.annonce-or { position: absolute; left: 420px; right: 420px; top: 22px; height: 84px; display: flex; flex-direction: column; align-items: center; justify-content: center; gap: 8px; opacity: 0; transform: translateY(10px); transition: opacity .3s ease-out, transform .45s cubic-bezier(.2,1.4,.4,1); pointer-events: none; }
.annonce-or span { font-size: 13px; font-weight: 700; letter-spacing: .3em; color: var(--or); }
.annonce-or b { font-family: var(--titre); font-weight: 400; font-size: 34px; line-height: 1; color: var(--or-c); text-shadow: 0 3px 0 #5C4100, 0 0 30px rgba(255,201,74,.45); white-space: nowrap; }
.ouverture.or .annonce-or { opacity: 1; transform: none; }
.ouverture.or .tete .sous { opacity: 0; }
.aiguille { position: absolute; left: 698px; top: -12px; width: 4px; height: 304px; border-radius: 4px; background: linear-gradient(180deg, #FFE29A, #FFD166); box-shadow: 0 0 16px rgba(255,209,102,.8), 0 0 40px rgba(255,209,102,.35); }
.pointe { position: absolute; left: 686px; }
.pointe.h { top: -14px; } .pointe.b { bottom: -14px; }
.lueur-centre { position: absolute; left: 560px; top: 0; width: 280px; height: 280px; background: radial-gradient(closest-side, rgba(255,209,102,.14), transparent); pointer-events: none; }
.gros { position: absolute; left: 32px; right: 32px; top: 472px; display: flex; flex-direction: column; }
.gros .rang { margin-top: 12px; display: grid; grid-template-columns: repeat(6, minmax(0, 1fr)); gap: 12px; }
.gros .tuile { height: 128px; padding: 10px 12px 14px; }
.gros .tuile img { height: 66px; }


.bandes { position: absolute; left: 0; right: 0; top: 120px; }
.voie { position: relative; height: 104px; margin-bottom: 14px; background: rgba(5,15,20,.5); border-top: 1px solid rgba(127,232,220,.08); border-bottom: 1px solid rgba(127,232,220,.08); }
.voie .fenetre { position: absolute; left: 0; top: 0; right: 0; bottom: 0; overflow: hidden; }
.voie .rail { position: absolute; left: 0; top: 8px; height: 88px; will-change: transform; }
.voie .case { width: 120px; height: 88px; border-radius: 12px; }
.voie .case img { width: 108px; height: 64px; }
.voie .case .ombre-c { top: 58%; }
.voie .case.battre { animation-name: kv-coeur-voie; }
.voie .case .trait { height: 4px; }
.voie .aiguille { left: 699px; top: -6px; width: 2px; height: 116px; }


.dix { position: absolute; left: 32px; right: 32px; top: 104px; display: grid; grid-template-columns: repeat(5, minmax(0, 1fr)); gap: 16px; perspective: 1400px; }
.lot { position: relative; height: 212px; }
.lot .face, .lot .dos { position: absolute; left: 0; top: 0; width: 100%; height: 100%; border-radius: 18px; -webkit-backface-visibility: hidden; backface-visibility: hidden; transition: transform .5s cubic-bezier(.3,1.3,.4,1); }
.lot .dos { display: grid; place-items: center; background: radial-gradient(70% 70% at 50% 40%, rgba(var(--amb),.35), transparent 75%), #12313B; border: 1px solid rgba(var(--amb),.4); }
.lot .dos img { position: relative; width: 150px; height: 120px; object-fit: contain; opacity: .9; }
.lot .dos .ombre-c { left: 25%; right: 25%; top: 66%; height: 14%; }
.lot .face { transform: rotateY(180deg); padding: 16px 16px 18px; overflow: hidden; display: flex; flex-direction: column; background: #12313B; border: 1px solid rgba(255,255,255,.05); }
.lot.retourne .dos { transform: rotateY(-180deg); }
.lot.retourne .face { transform: rotateY(0deg); }
.lot.tremble .dos { animation: kv-tremble .14s linear infinite; }
.lot .face img { width: 100%; height: 112px; object-fit: contain; }
.lot.monte { animation: kv-pose .5s cubic-bezier(.2,1.3,.4,1) both; }
.lot .face .a { margin-top: auto; font-size: 11px; font-weight: 700; letter-spacing: .1em; color: rgba(244,247,243,.44); }
.lot .face .s { margin-top: 2px; font-size: 16px; font-weight: 700; line-height: 1.2; }
.lot .face .trait { position: absolute; left: 0; right: 0; bottom: 0; height: 5px; }
.lot .face .ruban-l { z-index: 2; position: absolute; right: 12px; top: 12px; height: 24px; padding: 0 9px; border-radius: 8px; display: flex; align-items: center; font-size: 11px; font-weight: 700; letter-spacing: .1em; }


.jauge { display: flex; align-items: center; gap: 8px; }
.jauge em { font-style: normal; font-size: 11px; font-weight: 700; letter-spacing: .12em; text-transform: uppercase; color: rgba(244,247,243,.6); }
.jauge .barres { display: flex; align-items: flex-end; gap: 3px; }
.jauge .barres i { width: 7px; border-radius: 2px; background: rgba(244,247,243,.16); }
.jauge .barres i:nth-child(1) { height: 7px; } .jauge .barres i:nth-child(2) { height: 9px; } .jauge .barres i:nth-child(3) { height: 11px; }
.jauge .barres i:nth-child(4) { height: 13px; } .jauge .barres i:nth-child(5) { height: 15px; } .jauge .barres i:nth-child(6) { height: 17px; }
.jauge .barres i.on { background: linear-gradient(180deg, #FFE29A, #FF8A4C); }
.scene-caisse .legende .jauge { margin-top: 6px; }
.jauge-carte { z-index: 2; position: absolute; left: 22px; bottom: 18px; padding: 5px 7px; border-radius: 8px; background: rgba(5,15,20,.55); pointer-events: none; }

.degats-pub { flex: none; height: 36px; padding: 0 14px 0 10px; margin-right: 10px; border-radius: 10px; display: flex; align-items: center; gap: 8px; font-size: 13px; font-weight: 700; color: var(--or-c); background: linear-gradient(90deg, rgba(255,209,102,.2), rgba(255,209,102,.08)); border: 1px solid rgba(255,209,102,.45); }
.degats-pub svg { color: var(--or); }
.degats-pub b { font-family: var(--titre); font-weight: 400; font-size: 17px; color: var(--or); letter-spacing: 0; }

.carte .degats-c { position: absolute; left: 14px; top: 106px; z-index: 1; height: 26px; padding: 0 10px 0 8px; border-radius: 9px; display: flex; align-items: center; gap: 5px; white-space: nowrap; font-size: 12px; font-weight: 700; color: var(--or-c); background: rgba(10,26,32,.82); border: 1px solid rgba(255,209,102,.55); box-shadow: 0 6px 16px rgba(0,0,0,.35); }
.carte .degats-c svg { color: var(--or); }
.carte .degats-c b { font-family: var(--titre); font-weight: 400; font-size: 14px; color: var(--or); }
.badges-scene { position: absolute; right: 16px; top: 16px; z-index: 2; display: flex; flex-direction: column; align-items: flex-end; gap: 8px; pointer-events: none; }
.badges-scene .badge-moins.scene { position: static; }
.badges-scene .badge-moins.scene { display: flex; }
.degats-g { height: 46px; padding: 0 14px 0 10px; border-radius: 13px; display: flex; align-items: center; gap: 9px; color: #3A2600; background: linear-gradient(180deg, #FFE7A6, #FFD166 60%, #EBAF35); box-shadow: 0 8px 20px rgba(255,209,102,.32); animation: kv-surgit .4s cubic-bezier(.2,1.6,.4,1) .15s both; }
.degats-g > span { display: flex; flex-direction: column; line-height: 1; }
.degats-g b { font-family: var(--titre); font-weight: 400; font-size: 21px; letter-spacing: 0; }
.degats-g small { margin-top: 2px; font-size: 10px; font-weight: 700; letter-spacing: .1em; }

.degats-g.f-gants { color: #4A0D33; background: linear-gradient(180deg, #FFD6EE, #FF8FCF 60%, #E2649F); box-shadow: 0 8px 20px rgba(255,143,207,.32); }
.degats-g.f-cosm { color: #253A00; background: linear-gradient(180deg, #F1FFCC, #D4FF7A 60%, #A6D63C); box-shadow: 0 8px 20px rgba(212,255,122,.3); }
.lot .face .st { z-index: 2; position: absolute; left: 12px; top: 12px; height: 22px; padding: 0 7px; border-radius: 7px; display: flex; align-items: center; font-size: 10px; font-weight: 700; letter-spacing: .08em; color: #FFB48A; background: rgba(255,138,76,.16); }
.lot.vendu .face { opacity: .45; }
.lot .face .st-l { font-style: normal; color: #FFB48A; }
.ouverture .bilan-tete .passer { height: 44px; padding: 0 12px 0 18px; border-radius: 14px; display: flex; align-items: center; gap: 12px; font-size: 15px; font-weight: 700; color: rgba(244,247,243,.82); background: rgba(5,15,20,.45); border: 1px solid rgba(244,247,243,.1); }
.ouverture .bilan-tete .passer .kbd { font-size: 11px; letter-spacing: .08em; padding: 4px 8px; border-radius: 7px; background: rgba(244,247,243,.08); color: rgba(244,247,243,.64); }
.dix.grand .lot { height: 300px; }
.dix.grand .lot .face img { height: 170px; }
.dix.grand .lot .face .s { font-size: 19px; }
.dix.grand .lot .dos img { width: 190px; height: 160px; }
.bilan-tete { position: absolute; left: 32px; right: 32px; top: 24px; height: 48px; display: flex; align-items: center; gap: 16px; }
.bilan-tete .mult { height: 48px; padding: 0 14px; border-radius: 14px; display: flex; align-items: center; font-family: var(--titre); font-size: 22px; color: #06302E; background: var(--lagon); }
.bilan-tete .c { display: flex; flex-direction: column; gap: 4px; }
.bilan-tete b { font-family: var(--titre); font-weight: 400; font-size: 22px; line-height: 1; }
.bilan-tete .sous { font-size: 13px; font-weight: 600; color: rgba(244,247,243,.64); }
.comptes { margin-left: auto; display: flex; gap: 8px; font-size: 13px; font-weight: 700; }
.comptes span { height: 32px; padding: 0 12px; border-radius: 10px; display: flex; align-items: center; gap: 8px; animation: kv-surgit .3s cubic-bezier(.2,1.6,.4,1) both; }
.comptes i { width: 8px; height: 8px; border-radius: 50%; }


.ouverture .tete, .ouverture .bande, .ouverture .bandes, .ouverture .gros, .ouverture .annonce-or { transition: opacity .32s ease-out; }
.ouverture.fin .tete, .ouverture.fin .bande, .ouverture.fin .gros, .ouverture.fin .annonce-or { opacity: 0; pointer-events: none; }
.rv { position: absolute; left: 0; top: 0; width: 1400px; height: 720px; pointer-events: none; }
.rv .rayons { position: absolute; left: 250px; top: -224px; width: 900px; height: 900px; opacity: 0; transition: opacity .4s ease-out; }
.rv.go .rayons { opacity: 1; }
.rv .halo { position: absolute; left: 300px; top: 0; width: 800px; height: 480px; opacity: 0; transition: opacity .5s ease-out; }
.rv.go .halo { opacity: 1; }
.rv-chip { position: absolute; left: 0; right: 0; top: 30px; display: flex; justify-content: center; }
.palier-chip { position: relative; overflow: hidden; height: 32px; padding: 0 16px; border-radius: 10px; display: flex; align-items: center; gap: 8px; font-size: 13px; font-weight: 700; letter-spacing: .2em; }
.rv .palier-chip { opacity: 0; }
.rv-chip { gap: 10px; }
.rv.pose .palier-chip { animation: kv-surgit .4s cubic-bezier(.2,1.6,.4,1) both; }
.rv .ombre-a { position: absolute; left: 470px; top: 340px; width: 460px; height: 46px; border-radius: 50%; background: radial-gradient(closest-side, rgba(0,0,0,.5), transparent); opacity: 0; transform: scaleX(.4); transition: opacity .4s ease-out, transform .5s cubic-bezier(.2,1.4,.4,1); }
.rv.pose .ombre-a { opacity: 1; transform: none; }
.rv-objet { position: absolute; will-change: transform; }

.rv.attend .rv-objet { opacity: .002; }
.rv-objet .im { display: block; width: 100%; height: 100%; object-fit: contain; }
.rv.fixe .rv-objet { will-change: auto; }
.rv .balai { position: absolute; left: 0; top: 0; width: 100%; height: 100%; overflow: hidden; -webkit-mask-size: 100% 100%; -webkit-mask-repeat: no-repeat; pointer-events: none; }
.rv .balai i { position: absolute; top: -40px; bottom: -40px; left: 0; width: 120px; background: linear-gradient(90deg, transparent, rgba(255,255,255,.55), transparent); will-change: transform; transform: translateX(-160px); }
.rv.flotte .balai i { animation: kv-balai 2.6s ease-in-out .15s 1; }
.rv-txt { position: absolute; left: 0; right: 0; top: 386px; display: flex; flex-direction: column; align-items: center; }
.rv-txt .arme { font-size: 14px; font-weight: 700; letter-spacing: .2em; color: rgba(244,247,243,.5); }
.rv-txt .nom { margin-top: 6px; font-family: var(--titre); font-size: 52px; line-height: 1; white-space: nowrap; }
.rv-txt .nom.M { font-size: 60px; }
.rv-txt .chips { margin-top: 20px; justify-content: center; }
.rv-txt .chips .chip { height: 32px; padding: 0 12px; border-radius: 10px; font-size: 13px; }
.rv-txt > *, .rv .actions { opacity: 0; }
.rv.pose .rv-txt > * { animation: kv-entre .42s cubic-bezier(.2,1.2,.4,1) both; }
.rv.pose .rv-txt > :nth-child(1) { animation-delay: .04s; }
.rv.pose .rv-txt > :nth-child(2) { animation-delay: .1s; }
.rv.pose .rv-txt > :nth-child(3) { animation-delay: .2s; }
.rv .actions, .bilan-actions { position: absolute; left: 0; right: 0; bottom: 32px; display: flex; flex-direction: column; align-items: center; pointer-events: auto; }
.rv.pose .actions { animation: kv-entre .4s ease-out .28s both; }
.bilan-actions { animation: kv-entre .4s ease-out .45s both; }
.rangee { display: flex; align-items: center; gap: 16px; }
.rangee .bplat { width: 220px; height: 56px; flex-direction: column; gap: 2px; border-radius: 16px; font-size: 15px; }
.rangee .bplat.large { width: 240px; }
.rangee .principal { width: 300px; height: 68px; flex-direction: column; gap: 2px; border-radius: 20px; }
.rangee .principal b { font-family: var(--titre); font-weight: 400; font-size: 24px; line-height: 1; }
.rangee .principal small { font-family: var(--texte); font-size: 12px; font-weight: 700; opacity: .72; letter-spacing: 0; }
.rangee .equiper { width: 220px; height: 56px; border-radius: 16px; font-family: var(--texte); font-size: 15px; font-weight: 700; letter-spacing: 0; gap: 8px; }
.rangee .equiper.deux { flex-direction: column; gap: 2px; }
.rangee .equiper.deux b { display: flex; align-items: center; gap: 6px; font-size: 15px; font-weight: 700; }
.rangee .equiper.deux small { font-size: 12px; font-weight: 700; opacity: .72; white-space: nowrap; }
.aide { margin-top: 16px; display: flex; align-items: center; gap: 22px; font-size: 12px; font-weight: 600; color: rgba(244,247,243,.38); }

.eclats { display: flex; align-items: center; gap: 10px; font-size: 13px; font-weight: 700; color: var(--lagon); }
.panneau .eclats { margin-top: 16px; height: 22px; }
.eclats .t { display: flex; align-items: center; gap: 6px; white-space: nowrap; }
.eclats .barre-e { position: relative; flex: 1; min-width: 120px; height: 10px; border-radius: 5px; overflow: hidden; background: rgba(127,232,220,.12); }
.eclats .barre-e i { position: absolute; left: 0; top: 0; bottom: 0; width: 100%; border-radius: 5px; background: linear-gradient(90deg, #22C9BE, #7FE8DC); transform-origin: 0 50%; will-change: transform; }
.eclats.monte .barre-e i { transition: transform .7s cubic-bezier(.2,.9,.3,1); }
.eclats.repart .barre-e i { transition: transform .5s ease-out; }
.eclats .v { color: var(--craie); white-space: nowrap; }
.eclats .v b { font-weight: 700; }
.eclats .plus { font-size: 11px; color: rgba(244,247,243,.44); white-space: nowrap; }
.aide .eclats { width: 360px; }
.eclats.plein .t { color: #3A2600; padding: 2px 8px; border-radius: 7px; background: linear-gradient(180deg, #FFE7A6, #FFD166); animation: kv-surgit .35s cubic-bezier(.2,1.6,.4,1); }
.eclats.plein .barre-e i { background: linear-gradient(90deg, #FFD166, #FFE29A); }


#eclair { position: absolute; left: 260px; top: 140px; width: 1400px; height: 800px; border-radius: 28px; background: #FFF6DA; opacity: 0; pointer-events: none; }


#toast { position: absolute; z-index: 9; left: 50%; top: 96px; height: 44px; padding: 0 18px; border-radius: 14px; display: flex; align-items: center; gap: 10px; white-space: nowrap; font-size: 15px; font-weight: 700; color: #06302E; background: var(--lagon); box-shadow: 0 14px 34px rgba(0,0,0,.4); transform: translate(-50%, -12px); opacity: 0; pointer-events: none; transition: transform .25s cubic-bezier(.2,1.4,.4,1), opacity .2s; }
#toast.on { transform: translate(-50%, 0); opacity: 1; }
#toast.or { color: #3A2600; background: var(--or); }
#toast.rouge { color: #fff; background: var(--alerte); }

#fx { position: absolute; left: 0; top: 0; width: 0; height: 0; pointer-events: none; }


@keyframes kv-fenetre { from { transform: translateY(18px) scale(.97); opacity: 0; } to { transform: none; opacity: 1; } }
@keyframes kv-entre { from { transform: translateY(10px); opacity: 0; } to { transform: none; opacity: 1; } }
@keyframes kv-monte { from { transform: translateY(18px); opacity: 0; } to { transform: none; opacity: 1; } }
@keyframes kv-fondu { from { opacity: 0; } to { opacity: 1; } }
@keyframes kv-glisse { from { transform: translateX(-24px); opacity: 0; } to { transform: none; opacity: 1; } }
@keyframes kv-flotte { 0%, 100% { transform: translateY(0); } 50% { transform: translateY(-8px); } }
@keyframes kv-tourne { to { transform: rotate(360deg); } }
@keyframes kv-quart { from { transform: rotate(-30deg); } to { transform: rotate(0deg); } }
@keyframes kv-pose { from { transform: translateY(14px) scale(.96); opacity: 0; } to { transform: none; opacity: 1; } }
@keyframes kv-pouls { 0% { box-shadow: 0 0 0 0 rgba(240,106,90,.6); } 70% { box-shadow: 0 0 0 7px rgba(240,106,90,0); } 100% { box-shadow: 0 0 0 0 rgba(240,106,90,0); } }
@keyframes kv-anneau { 0% { box-shadow: 0 0 0 0 rgba(34,201,190,.55); } 70% { box-shadow: 0 0 0 8px rgba(34,201,190,0); } 100% { box-shadow: 0 0 0 0 rgba(34,201,190,0); } }
@keyframes kv-reflet { 0% { transform: translateX(-120%) skewX(-20deg); } 55%, 100% { transform: translateX(420%) skewX(-20deg); } }
@keyframes kv-surgit { from { transform: scale(.5); opacity: 0; } to { transform: none; opacity: 1; } }
@keyframes kv-pop { 0% { transform: scale(.4) rotate(-6deg); opacity: 0; } 60% { transform: scale(1.08) rotate(1deg); opacity: 1; } 100% { transform: none; } }
@keyframes kv-bump { 0% { transform: scale(1); } 40% { transform: scale(1.14); } 100% { transform: scale(1); } }
@keyframes kv-tic { 0% { transform: scaleX(1.9); filter: brightness(1.5); } 100% { transform: none; filter: none; } }
@keyframes kv-ruban { 0%, 100% { transform: translateY(0); } 50% { transform: translateY(-3px); } }
@keyframes kv-onde { 0% { transform: scale(.3); opacity: .95; } 100% { transform: scale(2.3); opacity: 0; } }
@keyframes kv-part { to { opacity: 0; transform: scale(1.015); } }
@keyframes kv-coeur-case { 0%, 50%, 100% { transform: scale(1.06); } 8% { transform: scale(1.16); } 22% { transform: scale(1.06); } 33% { transform: scale(1.12); } }
@keyframes kv-coeur-voie { 0%, 50%, 100% { transform: scale(1.06); } 8% { transform: scale(1.12); } 22% { transform: scale(1.06); } 33% { transform: scale(1.09); } }
@keyframes kv-coeur { 0%, 100% { transform: scale(1); } 14% { transform: scale(1.09); } 28% { transform: scale(1); } 42% { transform: scale(1.06); } }
@keyframes kv-tremble { 0% { transform: translate(0, 0) rotate(0); } 25% { transform: translate(-2px, 1px) rotate(-1deg); } 50% { transform: translate(2px, -1px) rotate(1deg); } 75% { transform: translate(-1px, -1px) rotate(0); } 100% { transform: translate(0, 0); } }
@keyframes kv-secousse { 0%, 100% { transform: none; } 15% { transform: translate(-7px, 2px); } 30% { transform: translate(6px, -3px); } 45% { transform: translate(-4px, 2px); } 60% { transform: translate(3px, -1px); } 80% { transform: translate(-1px, 1px); } }
@keyframes kv-balai { 0% { transform: translateX(-160px) skewX(-18deg); } 55%, 100% { transform: translateX(860px) skewX(-18deg); } }
@keyframes kv-vol { 0% { opacity: 0; transform: translate(0,0) scale(.6); } 15% { opacity: 1; transform: translate(0,-30px) scale(1.25); } 100% { opacity: 0; transform: translate(var(--dx), var(--dy)) scale(.5); } }
@keyframes kv-respire { 0%, 100% { opacity: .0; } 50% { opacity: .55; } }
@keyframes kv-flotte-lent { 0%, 100% { transform: translateY(0) rotate(0); } 50% { transform: translateY(-5px) rotate(-.6deg); } }
@keyframes kv-eclate { 0% { transform: none; } 12% { transform: rotate(-4deg) scale(1.02); } 24% { transform: rotate(4deg) scale(1.03); } 36% { transform: rotate(-3deg) scale(1.04); } 48% { transform: rotate(2deg) scale(1.06); } 100% { transform: translateY(-14px) scale(1.32); opacity: 0; } }
@keyframes kv-blanc { 0% { opacity: 0; } 30% { opacity: .9; } 100% { opacity: 0; } }
@keyframes kv-aspire { to { transform: translateX(300px) scale(.2); opacity: 0; } }
@keyframes kv-eclair { 0% { opacity: 0; } 12% { opacity: .9; } 100% { opacity: 0; } }



.badge-moins { position: absolute; left: 0; right: 0; top: -12px; display: flex; justify-content: center; pointer-events: none; }
.badge-moins .ruban { position: static; }
.carte .badge-moins { left: 16px; right: auto; }
.ruban.moins { color: var(--profond); background: var(--craie); box-shadow: 0 6px 16px rgba(244,247,243,.22); }

.ruban.nouv { color: #FFF4F5; background: #FF2E3D; box-shadow: 0 6px 16px rgba(255,46,61,.38); }
.tuile-cle .moins-t.nouv { color: #FFF4F5; background: #FF2E3D; }

.ruban.fini { color: var(--craie); background: #3A5560; box-shadow: 0 6px 16px rgba(0,0,0,.3); }
.badge-moins.scene { left: auto; right: 16px; top: 62px; z-index: 2; }
.vue.net .badge-moins .ruban { animation: none; }
.tuile-cle .moins-t { position: absolute; left: 12px; top: 12px; z-index: 1; height: 22px; padding: 0 8px; border-radius: 7px; display: flex; align-items: center; font-size: 10px; font-weight: 700; letter-spacing: .1em; color: var(--profond); background: var(--craie); }

.myth-tuile .bonus-m { font-size: 12px; line-height: 14px; font-weight: 700; color: var(--or); }
.titre-bloc .bonus-t { font-weight: 700; color: var(--or-c); }
.tuile .a em, .lot .face .a .bn { font-style: normal; letter-spacing: .04em; }
.degats-gain { height: 32px; padding: 4px 12px 0; border-radius: 10px; display: flex; align-items: baseline; gap: 6px; border: 1.5px solid; opacity: 0; }
.degats-gain b { font-family: var(--titre); font-weight: 400; font-size: 20px; line-height: 1; }
.degats-gain small { font-size: 11px; font-weight: 700; letter-spacing: .1em; }
.rv.pose .degats-gain { animation: kv-surgit .4s cubic-bezier(.2,1.6,.4,1) .2s both; }

.achat .tete { height: 76px; }
.achat .vign { height: 76px; }
.achat .vign img { height: 72px; }
.mode-cles { flex: none; margin-top: 14px; height: 46px; padding: 4px; border-radius: 14px; display: grid; grid-template-columns: minmax(0, 1fr) minmax(0, 1.5fr); gap: 4px; background: rgba(5,15,20,.5); border: 1px solid rgba(244,247,243,.08); }
.mode-cles button { border-radius: 10px; display: flex; align-items: center; justify-content: center; gap: 7px; font-size: 14px; font-weight: 700; color: rgba(244,247,243,.66); transition: background .15s, color .15s; }
.mode-cles button:hover { background: rgba(244,247,243,.06); }
.mode-cles button.or { color: var(--or); }
.mode-cles button.on { color: #06302E; background: linear-gradient(180deg, #A2F5EB, var(--turq)); }
.mode-cles button.or.on { color: #3A2600; background: linear-gradient(180deg, #FFE7A6, var(--or) 60%, #EBAF35); }
.achat .premier { flex: none; margin-top: 12px; }
.achat .packs { flex: none; margin-top: 14px; gap: 6px; }
.achat .pack { height: 52px; }
.achat .majeur { margin-top: 12px; }
.pack.d .nb { color: var(--craie); }
.pack.d .px b { color: var(--or); }
.pack.d.on { background: rgba(255,209,102,.1); border-color: var(--or); }
.pack.d.on .rond { border-color: var(--or); }
.pack.d.on .rond i { background: var(--or); }
.pack.d.court { opacity: .5; }
.achat .payer.court { opacity: .55; }
.intro-d { flex: none; margin: 14px 0 0; font-size: 14px; font-weight: 600; line-height: 1.35; color: rgba(244,247,243,.72); }
.achat .intro-d + .packs + .payer { margin-top: auto; }
.vers-d { flex: none; margin-top: auto; height: 46px; padding: 0 14px; border-radius: 14px; display: flex; align-items: center; gap: 10px; text-align: left; font-size: 14px; font-weight: 600; color: var(--or); background: rgba(255,209,102,.07); border: 1px solid rgba(255,209,102,.32); transition: background .15s; }
.vers-d:hover { background: rgba(255,209,102,.14); }
.vers-d > span { flex: 1; color: rgba(244,247,243,.82); }
.vers-d b { font-weight: 700; color: var(--or); }

.vers-d.pied-d { margin-top: 0; height: 52px; padding: 0 18px; border-radius: 16px; }
.vers-d.pied-d > span { display: flex; flex-direction: column; gap: 1px; }
.vers-d.pied-d > span b { font-family: var(--titre); font-weight: 400; font-size: 15px; color: var(--or); }
.vers-d.pied-d small { font-size: 12px; font-weight: 600; color: rgba(244,247,243,.6); }
.panneau .prix b.d { color: var(--or); }
.o-dollars { gap: 10px; }
.o-dollars > span { flex: 1; text-align: left; }




.cl-chip { flex: none; height: 28px; padding: 0 12px; border-radius: 9px; display: flex; align-items: center; font-size: 13px; font-weight: 700; letter-spacing: .1em; color: var(--lagon); background: rgba(34,201,190,.16); }

body.mode-cl #fen, body.mode-cl #lueurFen { left: 120px; top: 70px; width: 1680px; height: 940px; }

body.mode-cl #fen { will-change: auto; }
body.mode-cl #fondFen, body.mode-cl #modale { width: 1680px; height: 940px; }
body.mode-cl nav, body.mode-cl .pil { display: none; }
body.mode-cl .vue { width: 1680px; height: 860px; }
.marque .sous-cl { margin-left: -4px; font-size: 16px; font-weight: 600; color: rgba(244,247,243,.5); }

.kc-gauche { position: absolute; left: 28px; top: 20px; width: 700px; bottom: 96px; }
.kc-podium { position: absolute; left: 0; right: 10px; top: 0; height: 300px; display: flex; align-items: flex-end; gap: 12px; }
.kc-pod { position: relative; flex: 1; min-width: 0; height: 256px; padding: 0 12px 16px; border-radius: 22px; overflow: hidden; display: flex; flex-direction: column; align-items: center; text-align: center;
  background: radial-gradient(95% 62% at 50% 0%, rgba(var(--m),.26), transparent 72%), linear-gradient(180deg, #17404C, #0E2B35); border: 2px solid rgba(var(--m),.5);
  animation: kv-monte .45s cubic-bezier(.2,1.2,.4,1) both; transition: transform .15s ease; }
.kc-pod.m1 { height: 300px; }
.kc-pod.m2 { height: 274px; }
.kc-pod:hover { transform: translateY(-3px); }
.kc-pod.on { border-color: var(--lagon); box-shadow: 0 0 0 3px rgba(34,201,190,.22); }
.kc-pod.vide { animation: none; background: rgba(18,49,59,.5); border-color: rgba(127,232,220,.06); }
.kc-pod .rayons { position: absolute; left: 50%; top: -184px; width: 560px; height: 560px; margin-left: -280px; pointer-events: none; }
.kc-pod-lueur { position: absolute; left: 6%; right: 6%; top: 44px; height: 112px; pointer-events: none; }
.kc-pod .kc-med { position: absolute; z-index: 2; left: 12px; top: 12px; }
.kc-pod.m1 .kc-med { width: 54px; height: 54px; font-size: 27px; }
.kc-pod-img { position: relative; flex: none; width: 190px; height: 90px; margin-top: 48px; object-fit: contain; filter: drop-shadow(0 10px 12px rgba(0,0,0,.5)); }
.kc-pod.m1 .kc-pod-img { width: 206px; height: 108px; ]==]


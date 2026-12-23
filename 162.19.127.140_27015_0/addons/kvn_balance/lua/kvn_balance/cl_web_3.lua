-- oink.industries
-- lua source: addons/kvn_balance/lua/kvn_balance/cl_web_3.lua

KvnBalance = KvnBalance or {}
KvnBalance.Web = KvnBalance.Web or {}
KvnBalance.Web[3] = [==[
translateY(3px);box-shadow:0 4px 0 var(--encre)}
.btn:active{transform:translateY(6px);box-shadow:0 1px 0 var(--encre)}
.btn.eteint{filter:saturate(.2) brightness(.75);cursor:default}
.btn.eteint:hover{transform:none;box-shadow:0 7px 0 var(--encre)}
.btn.compact{height:54px;font-size:21px;padding:0 22px 0 10px;border-radius:16px;gap:10px}
.btn.compact .touche{min-width:34px;height:34px;font-size:16px}


.ardoise{background:linear-gradient(180deg,var(--ardoise) 0%,var(--ardoise-2) 100%);border:3px solid var(--encre);border-radius:26px;box-shadow:var(--ombre-dure),var(--ombre-douce)}
.etiquette{font-size:15px;font-weight:700;letter-spacing:.14em;text-transform:uppercase;color:var(--lagon)}
.argent{font-family:var(--titre);color:var(--or);text-shadow:3px 3px 0 var(--encre),-2px -2px 0 var(--encre),2px -2px 0 var(--encre),-2px 2px 0 var(--encre),0 6px 0 rgba(0,0,0,.5);letter-spacing:.01em;font-variant-numeric:tabular-nums;white-space:nowrap}
.pers{display:inline-flex;gap:3px}
.pers i{display:block;width:12px;height:16px;border-radius:6px 6px 3px 3px;background:var(--encre)}
.coche{width:20px;height:20px;border-radius:50%;background:var(--encre);display:inline-flex;align-items:center;justify-content:center;flex:none}
.coche svg{display:block}


#centre{position:absolute;left:0;top:0;width:1920px;height:1080px;pointer-events:none;z-index:2}
.dossier{position:absolute;left:1070px;top:74px;width:780px;border-radius:22px;border:3px solid var(--kraft-encre);padding:34px 36px 36px;color:var(--kraft-encre);pointer-events:none;
  background:
    repeating-linear-gradient(115deg,rgba(255,255,255,0) 0 7px,rgba(255,255,255,.035) 7px 9px),
    repeating-linear-gradient(25deg,rgba(0,0,0,0) 0 11px,rgba(0,0,0,.025) 11px 13px),
    linear-gradient(160deg,#E2BE86 0%,var(--kraft) 35%,var(--kraft-2) 75%,#B98B52 100%);
  box-shadow:0 10px 0 var(--kraft-encre),0 36px 70px rgba(0,0,0,.55),inset 0 0 0 10px rgba(255,255,255,.08),inset 0 0 90px rgba(90,60,20,.18)}

.dossier.serre{top:60px;padding-top:30px;padding-bottom:30px}
.dossier.serre .accroche{-webkit-line-clamp:1;margin-bottom:14px}
.dossier.serre .bloc-equipe{margin-bottom:34px}
.dossier.serre .fiche{margin-bottom:16px}
.dossier.serre .paie{margin-bottom:18px;min-height:104px}
.dossier.tres-serre .photo img,.dossier.tres-serre .photo .vide{height:220px}
.dossier.tres-serre .photo{padding-bottom:38px;margin-bottom:16px}
.dossier.tres-serre .accroche{display:none}
.dossier.tres-serre h1{margin-bottom:12px}
.dossier-onglet{position:absolute;left:30px;top:-40px;display:flex;align-items:center;gap:12px;height:44px;padding:0 20px;border-radius:14px 14px 0 0;background:var(--acc);color:var(--encre);border:3px solid var(--kraft-encre);border-bottom:none;font-family:var(--titre);font-size:19px;letter-spacing:.08em;text-transform:uppercase;white-space:nowrap}
.dossier-onglet svg{display:block}
.trombone{position:absolute;right:48px;top:-22px;width:28px;height:84px}
.photo{position:relative;background:var(--papier);padding:14px 14px 42px;border-radius:6px;box-shadow:0 10px 24px rgba(0,0,0,.35),0 2px 0 rgba(0,0,0,.2);transform:rotate(-1.4deg);margin:6px 0 20px}
.photo img{width:100%;height:318px;object-fit:cover;border-radius:3px;background:var(--ardoise-3)}
.dossier.serre .photo img{height:270px}
.photo .vide{width:100%;height:318px;border-radius:3px;background:linear-gradient(160deg,var(--ardoise) 0%,var(--ardoise-3) 100%)}
.photo .legende{position:absolute;left:18px;right:18px;bottom:10px;font-size:18px;font-weight:600;color:var(--kraft-encre-2);letter-spacing:.02em;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.scotch{position:absolute;width:132px;height:36px;background:rgba(240,228,168,.78);box-shadow:0 1px 3px rgba(0,0,0,.25);border-left:2px dashed rgba(255,255,255,.4);border-right:2px dashed rgba(255,255,255,.4)}
.scotch-g{left:-34px;top:-14px;transform:rotate(-7deg)}.scotch-d{right:-34px;top:-12px;transform:rotate(6deg)}
.dossier h1{margin:0 0 4px;font-family:var(--titre);font-size:48px;line-height:1.02;color:var(--kraft-encre);letter-spacing:.005em;overflow:hidden;text-overflow:ellipsis;white-space:nowrap}
.dossier h1.long{font-size:38px}
.dossier .accroche{margin:0 0 18px;font-size:23px;line-height:1.3;font-weight:500;color:var(--kraft-encre-2);display:-webkit-box;-webkit-line-clamp:2;-webkit-box-orient:vertical;overflow:hidden}
.fiche{display:grid;grid-template-columns:150px 1fr;row-gap:12px;column-gap:16px;align-items:start;margin-bottom:20px}
.fiche .lab{font-size:15px;font-weight:700;letter-spacing:.14em;text-transform:uppercase;color:var(--kraft-encre-2);padding-top:6px}
.fiche .val{font-size:23px;font-weight:600;color:var(--kraft-encre);line-height:1.25;min-width:0;overflow:hidden;text-overflow:ellipsis;white-space:nowrap}
.fiche .val.besoins{white-space:normal}
.besoins{display:flex;flex-wrap:wrap;gap:10px}
.besoin{display:inline-flex;align-items:center;gap:8px;height:40px;padding:0 14px 0 10px;border-radius:12px;border:2.5px solid var(--kraft-encre);font-size:19px;font-weight:600;background:rgba(255,255,255,.22);white-space:nowrap;max-width:100%;overflow:hidden;text-overflow:ellipsis}
.besoin.ok{background:var(--lagon);color:var(--encre)}
.besoin.manque{background:var(--craie);color:var(--kraft-encre);border-style:dashed}
.besoin.manque .coche{background:var(--alerte)}
.paie{display:flex;align-items:center;justify-content:space-between;gap:20px;background:var(--encre);border-radius:18px;padding:14px 24px 16px;margin-bottom:22px;position:relative;min-height:112px}
.paie .etiquette{color:var(--lagon);white-space:nowrap;overflow:hidden;text-overflow:ellipsis;max-width:460px}
.acc-tuyau .paie .etiquette{color:#8DBBF5}
.paie .montant{font-size:58px;line-height:1;margin-top:4px}
.paie .montant.long{font-size:46px}
.tampon{display:inline-flex;flex-direction:column;align-items:center;justify-content:center;text-align:center;padding:10px 18px;border:4px solid var(--tampon);border-radius:14px;color:var(--tampon);font-family:var(--titre);text-transform:uppercase;line-height:1;transform:rotate(-7deg);flex:none;
  -webkit-mask-image:radial-gradient(ellipse 120% 140% at 50% 50%,#000 60%,rgba(0,0,0,.75) 100%)}
.tampon .gros{font-size:36px;letter-spacing:.02em;white-space:nowrap}
.tampon .petit{font-size:13px;letter-spacing:.14em;margin-top:5px;font-family:var(--texte);font-weight:700;white-space:nowrap}
.tampon.sur-encre{border-color:#FF7A66;color:#FF7A66}
.j-tampon{animation:tampon .5s cubic-bezier(.2,1.6,.3,1) both}
@keyframes tampon{0%{opacity:0;transform:rotate(-7deg) scale(2.2)}60%{opacity:1;transform:rotate(-9deg) scale(.96)}100%{transform:rotate(-7deg) scale(1)}}
.actions{display:flex;align-items:center;gap:16px;flex-wrap:wrap}
.actions .espace{flex:1}
.j-dossier{animation:dossier-arrive .6s cubic-bezier(.2,1.1,.3,1) both}
@keyframes dossier-arrive{from{opacity:0;transform:translateX(220px) rotate(6deg)}to{opacity:1;transform:none}}

.dossier.part{left:1160px;top:-40px;opacity:.42;filter:blur(1.5px) saturate(.6);z-index:1;animation:dossier-part .55s cubic-bezier(.5,0,.8,.4) both}
@keyframes dossier-part{from{opacity:1;transform:translate(-90px,114px);filter:none}to{opacity:.42;transform:rotate(14deg) translateX(120px);filter:blur(1.5px) saturate(.6)}}
.dossier.vient{z-index:2;animation:dossier-vient .6s .25s cubic-bezier(.2,1.1,.3,1) both}
@keyframes dossier-vient{from{opacity:0;transform:translateX(320px) rotate(8deg)}to{opacity:1;transform:none}}

.dossier .confidentiel{position:absolute;right:60px;top:380px;transform:rotate(8deg);padding:8px 16px;border-width:3px;border-color:#2F5E9E;color:#2F5E9E;z-index:2}
.dossier .confidentiel .gros{font-size:22px;letter-spacing:.08em}
.dossier .confidentiel .petit{font-size:11px}

.achat{display:flex;align-items:center;gap:16px;background:var(--papier);border-radius:8px;padding:10px 12px 10px 18px;margin:-4px 0 20px;transform:rotate(-.6deg);box-shadow:0 6px 16px rgba(0,0,0,.25),0 1px 0 rgba(0,0,0,.2);color:var(--kraft-encre)}
.achat .texte{flex:1;min-width:0;font-size:20px;line-height:1.25;font-weight:600;overflow:hidden;text-overflow:ellipsis;white-space:nowrap}
.achat .texte b{font-family:var(--titre);font-weight:400;color:var(--kraft-encre);letter-spacing:.01em}
.achat .texte small{display:block;font-size:15px;font-weight:600;color:var(--kraft-encre-2)}


.bloc-equipe{display:flex;align-items:center;gap:26px;margin:4px 0 40px}
.bloc-equipe .lab{font-size:15px;font-weight:700;letter-spacing:.14em;text-transform:uppercase;color:var(--kraft-encre-2);width:150px;flex:none;padding-top:4px;align-self:flex-start}
.bloc-equipe .texte-equipe{margin-left:auto;align-self:flex-start;max-width:230px;font-size:18px;line-height:1.3;font-weight:600;color:var(--kraft-encre)}
.bloc-equipe .texte-equipe b{font-family:var(--titre);font-weight:400;font-size:22px;color:var(--acc)}
.equipe{display:flex;align-items:center;gap:18px}
.place{position:relative;width:92px;height:92px;border-radius:50%;flex:none}
.place img{width:92px;height:92px;border-radius:50%;object-fit:cover;object-position:50% 12%;border:3px solid var(--kraft-encre);background:var(--ardoise-2)}
.place .qui{position:absolute;left:50%;top:100%;margin-top:8px;transform:translateX(-50%);white-space:nowrap;font-size:16px;font-weight:700;color:var(--kraft-encre);max-width:108px;overflow:hidden;text-overflow:ellipsis}
.place .pret{position:absolute;right:-2px;bottom:-2px;width:28px;height:28px;border-radius:50%;background:var(--lagon);border:3px solid var(--kraft-encre);display:flex;align-items:center;justify-content:center}
.place.vide{border:3px dashed var(--kraft-encre);display:flex;align-items:center;justify-content:center;background:rgba(255,255,255,.18)}
.place.vide .touche{box-shadow:0 3px 0 var(--encre)}
.place .anneau{position:absolute;left:-8px;top:-8px;width:108px;height:108px;transform:rotate(-90deg)}
.place .anneau circle{fill:none;stroke-width:6}
.place .anneau .fond-anneau{stroke:rgba(42,33,24,.18)}
.place .anneau .reste{stroke:var(--acc);stroke-linecap:round;stroke-dasharray:314;transition:stroke-dashoffset 1s linear}
.chef{position:absolute;left:50%;top:-14px;transform:translateX(-50%);height:24px;padding:0 9px;border-radius:8px;background:var(--or);border:2px solid var(--kraft-encre);font-family:var(--titre);font-size:12px;letter-spacing:.08em;color:var(--kraft-encre);display:inline-flex;align-items:center;z-index:1}

.place.j-pop img,.place.j-pop .pret,.place.j-pop .chef{animation:pop .5s cubic-bezier(.2,1.6,.3,1) both}
@keyframes pop{0%{transform:scale(.3)}60%{transform:scale(1.25)}100%{transform:scale(1)}}


.entete-gangs{position:absolute;left:0;top:118px;width:1920px;display:flex;flex-direction:column;align-items:center;gap:6px}
.entete-gangs h2{margin:0;font-family:var(--titre);font-size:44px;color:var(--craie);text-shadow:3px 3px 0 var(--encre),0 8px 0 rgba(0,0,0,.4);letter-spacing:.01em}
.entete-gangs p{margin:0;font-size:22px;font-weight:600;color:var(--craie-2);text-shadow:0 2px 0 rgba(0,0,0,.6)}
.gangs{position:absolute;left:285px;top:222px;display:flex;gap:26px}
.gang{position:relative;width:318px;height:560px;border-radius:26px;border:3px solid var(--encre);background:linear-gradient(180deg,var(--ardoise) 0%,var(--ardoise-2) 100%);box-shadow:var(--ombre-dure),var(--ombre-douce);overflow:hidden;display:flex;flex-direction:column;align-items:center;justify-content:flex-end;padding:0 0 26px;cursor:pointer;--g:#C9A96E}
.gang.mafieux{--g:#C9A96E}.gang.yakuza{--g:#F0F0F0}.gang.bloodz{--g:#E8453C}.gang.cripz{--g:#4F7BE8}
.gang .lueur{position:absolute;left:50%;top:60px;width:420px;height:420px;margin-left:-210px;border-radius:50%;background:radial-gradient(circle,var(--g) 0%,rgba(0,0,0,0) 62%);opacity:.55}
.gang .rendu{position:absolute;left:50%;top:26px;width:300px;height:430px;margin-left:-150px;object-fit:contain;filter:drop-shadow(0 18px 18px rgba(0,0,0,.55))}
.gang .bande-nom{position:relative;width:100%;padding:0 22px;display:flex;flex-direction:column;align-items:center;gap:8px}
.gang h3{margin:0;font-family:var(--titre);font-size:34px;color:var(--craie);letter-spacing:.02em;text-shadow:0 3px 0 var(--encre);white-space:nowrap;max-width:100%;overflow:hidden;text-overflow:ellipsis}
.gang .places{display:inline-flex;align-items:center;gap:8px;height:34px;padding:0 14px;border-radius:10px;background:var(--encre);font-size:17px;font-weight:700;color:var(--craie-2);white-space:nowrap;max-width:100%;overflow:hidden}
.gang .places b{color:var(--g);font-size:19px}
.gang .numero{position:absolute;left:18px;top:18px}
.gang.vise{border-color:var(--lagon);box-shadow:0 0 0 5px rgba(127,232,220,.55),var(--ombre-dure),var(--ombre-douce);transform:translateY(-14px)}
.gang:hover{transform:translateY(-14px)}
.gang.complet:hover{transform:none}
.gang .choisir{display:none;align-items:center;gap:10px;height:46px;padding:0 18px 0 8px;border-radius:14px;background:linear-gradient(180deg,var(--lagon),var(--turquoise));color:var(--encre);border:3px solid var(--encre);font-family:var(--titre);font-size:19px;box-shadow:0 5px 0 var(--encre);white-space:nowrap}
.gang.vise .choisir{display:inline-flex}
.gang.complet{filter:saturate(.15) brightness(.7);cursor:default}
.gang .ruban{display:none;position:absolute;left:-60px;top:46px;width:330px;transform:rotate(-30deg);background:var(--craie);color:var(--encre);border-top:3px solid var(--encre);border-bottom:3px solid var(--encre);text-align:center;font-family:var(--titre);font-size:22px;letter-spacing:.14em;padding:8px 0;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.gang.complet .ruban{display:block}
.gang .ruban.long{font-size:17px;letter-spacing:.08em}
.j-gangs .gang{animation:gang-arrive .5s cubic-bezier(.2,1.2,.3,1) both}
.j-gangs .gang:nth-child(2){animation-delay:.07s}.j-gangs .gang:nth-child(3){animation-delay:.14s}.j-gangs .gang:nth-child(4){animation-delay:.21s}
@keyframes gang-arrive{from{opacity:0;transform:translateY(40px)}to{opacity:1;transform:none}}
.j-gangs .gang.vise{animation-name:gang-arrive-vise}
@keyframes gang-arrive-vise{from{opacity:0;transform:translateY(40px)}to{opacity:1;transform:translateY(-14px)}}
.nav-gangs{position:absolute;left:0;top:800px;width:1920px;display:flex;justify-content:center;gap:14px;font-size:18px;font-weight:600;color:var(--craie-2)}
.nav-gangs span{display:inline-flex;align-items:center;gap:10px}


.rappel{position:absolute;left:1180px;top:230px;width:660px;padding:26px 30px 30px;color:var(--craie)}
.rappel .haut{display:flex;align-items:center;gap:20px;margin-bottom:18px}
.rappel .photo-rappel{width:200px;height:118px;border-radius:12px;object-fit:cover;border:3px solid var(--encre);flex:none;background:var(--ardoise-3)}
.rappel .etiquette{display:block;margin-bottom:6px}
.rappel h2{margin:0;font-family:var(--titre);font-size:36px;line-height:1.05;letter-spacing:.01em;overflow:hidden;text-overflow:ellipsis;white-space:nowrap}
.rappel .etape-rappel{display:flex;align-items:center;gap:14px;min-height:52px;padding:0 14px 0 10px;border-radius:14px;background:rgba(7,17,27,.55);border:2px solid var(--acc);font-size:20px;font-weight:600;color:var(--craie);margin-bottom:22px}
.rappel .etape-rappel .rond{flex:none;width:32px;height:32px;border-radius:50%;background:var(--acc);display:flex;align-items:center;justify-content:center}
.rappel .etape-rappel .rond svg{display:block}
.rappel .etape-rappel span{flex:1;min-width:0;overflow:hidden;text-overflow:ellipsis;white-space:nowrap}
.rappel .actions{justify-content:space-between}
.rappel .mot-rappel{font-size:17px;font-weight:600;color:var(--craie-2)}


.transfo{position:absolute;left:0;top:0;width:1920px;height:1080px;pointer-events:none}
.transfo .flash{position:absolute;left:-2000px;top:0;width:5920px;height:1080px;background:radial-gradient(circle at 3382px 626px,var(--g-flash,rgba(201,169,110,.75)) 0%,var(--g-flash-2,rgba(201,169,110,.25)) 420px,rgba(201,169,110,0) 820px);pointer-events:none;animation:flash-reste 1.2s ease-out both}
@keyframes flash-reste{0%{opacity:0}12%{opacity:1}100%{opacity:.55}}
.transfo .rayons{position:absolute;left:1380px;top:560px;width:1400px;height:1400px;margin:-700px 0 0 -700px;background:repeating-conic-gradient(from 0deg,rgba(255,255,255,.07) 0deg 6deg,rgba(255,255,255,0) 6deg 18deg);border-radius:50%;opacity:.8;-webkit-mask-image:radial-gradient(circle,#000 0%,rgba(0,0,0,.6) 40%,rgba(0,0,0,0) 70%);animation:rayons .9s ease-out both}
@keyframes rayons{from{opacity:0;transform:rotate(-20deg) scale(.7)}to{opacity:.8;transform:none}}
.transfo .grand-rendu{position:absolute;left:1080px;bottom:70px;width:600px;height:860px;object-fit:contain;filter:drop-shadow(0 30px 40px rgba(0,0,0,.6));animation:rendu-vient .7s cubic-bezier(.2,1.3,.3,1) both}
@keyframes rendu-vient{from{opacity:0;transform:translateY(80px) scale(.8)}to{opacity:1;transform:none}}
.transfo .titre-bloc{position:absolute;left:200px;top:300px;width:860px;display:flex;flex-direction:column;align-items:flex-start;gap:16px}
.transfo .eyebrow{display:inline-flex;align-items:center;gap:10px;height:40px;padding:0 18px;border-radius:12px;background:rgba(7,17,27,.85);border:2px solid var(--g-bord,#C9A96E);font-size:17px;font-weight:700;letter-spacing:.14em;text-transform:uppercase;color:var(--g-texte,#E8D3A8)}
.titre-choc{font-family:var(--titre);font-size:110px;line-height:1;color:var(--craie);text-shadow:4px 4px 0 var(--encre),-3px -3px 0 var(--encre),3px -3px 0 var(--encre),-3px 3px 0 var(--encre),0 12px 0 rgba(0,0,0,.45);letter-spacing:.01em;white-space:nowrap;animation:titre-claque .55s .15s cubic-bezier(.2,1.5,.3,1) both}
.titre-choc.long{font-size:84px}
@keyframes titre-claque{0%{opacity:0;transform:scale(1.8)}100%{opacity:1;transform:none}}
.transfo .gains{position:absolute;left:200px;top:560px;width:860px;display:flex;flex-wrap:wrap;gap:14px}
.transfo .gain{display:inline-flex;align-items:center;gap:10px;height:46px;padding:0 18px 0 10px;border-radius:14px;background:rgba(7,17,27,.85);border:2px solid rgba(244,247,243,.25);font-size:19px;font-weight:600;color:var(--craie);animation:rep-arrive .4s .5s cubic-bezier(.2,1.2,.3,1) both;white-space:nowrap}
.transfo .gain:nth-child(2){animation-delay:.6s}.transfo .gain:nth-child(3){animation-delay:.7s}
.transfo .gain .coche{width:24px;height:24px;background:var(--turquoise)}


.contrat{position:absolute;left:0;top:0;width:1920px;height:1080px;pointer-events:none}
.couverture{position:absolute;left:150px;top:112px;width:560px;height:620px;border-radius:22px;border:3px solid var(--kraft-encre);color:var(--kraft-encre);padding:44px 40px;
  background:repeating-linear-gradient(115deg,rgba(255,255,255,0) 0 7px,rgba(255,255,255,.035) 7px 9px),linear-gradient(160deg,#E2BE86 0%,var(--kraft) 35%,var(--kraft-2) 75%,#B98B52 100%);
  box-shadow:0 10px 0 var(--kraft-encre),0 36px 70px rgba(0,0,0,.55),inset 0 0 0 10px rgba(255,255,255,.08);transform:rotate(-3deg);animation:couv-ferme .5s cubic-bezier(.2,1,.3,1) both}
@keyframes couv-ferme{from{transform:rotate(-3deg) perspective(1200px) rotateY(-70deg);opacity:.5}to{transform:rotate(-3deg);opacity:1}}
.couverture .dossier-onglet{top:-40px}
.couverture .elastique{position:absolute;left:-14px;top:-14px;width:588px;height:648px;pointer-events:none;overflow:hidden;border-radius:30px}
.couverture .elastique i{position:absolute;display:block;width:16px;height:900px;background:linear-gradient(90deg,#B3372A,#E0503F 50%,#B3372A);left:470px;top:-100px;transform:rotate(24deg);box-shadow:0 2px 6px rgba(0,0,0,.35);opacity:.95}
.couverture .elastique i:nth-child(2){left:500px}
.couverture .cachet-titre{font-size:15px;font-weight:700;letter-spacing:.14em;text-transform:uppercase;color:var(--kraft-encre-2)}
.couverture h1{margin:6px 0 10px;font-family:var(--titre);font-size:54px;line-height:1.02;white-space:nowrap;overflow:hidden;text-overflow:ellipsis;max-width:470px}
.couverture h1.long{font-size:40px}
.couverture .ligne{font-size:22px;font-weight:600;color:var(--kraft-encre-2);white-space:nowrap;overflow:hidden;text-overflow:ellipsis;max-width:470px}
.couverture .accepte{position:absolute;left:70px;top:290px;transform:rotate(-14deg);padding:16px 30px;border-width:6px;border-radius:18px;opacity:0}
.couverture .accepte.j-tampon-fort{animation:tampon-fort .5s cubic-bezier(.2,1.6,.3,1) both}
@keyframes tampon-fort{0%{opacity:0;transform:rotate(-14deg) scale(2.2)}60%{opacity:1;transform:rotate(-16deg) scale(.96)}100%{opacity:1;transform:rotate(-14deg) scale(1)}}
.couverture .accepte .gros{font-size:74px}
.couverture .accepte .petit{font-size:17px;margin-top:8px}
.couverture .part{position:absolute;left:40px;bottom:40px;background:var(--encre);border-radius:16px;padding:12px 20px 14px;color:var(--craie);max-width:290px}
.couverture .part .montant{font-size:44px;line-height:1}
.couverture .part .montant.long{font-size:34px}
.couverture .photo-mini{position:absolute;right:38px;bottom:36px;width:200px;background:var(--papier);padding:8px 8px 22px;transform:rotate(5deg);box-shadow:0 8px 18px rgba(0,0,0,.35)}
.couverture .photo-mini img{width:100%;height:118px;object-fit:cover;background:var(--ardoise-3)}
.gps-pose{position:absolute;left:150px;top:758px;display:inline-flex;align-items:center;gap:14px;height:56px;padding:0 22px 0 14px;border-radius:16px;background:var(--encre);border:2px solid var(--lagon);font-size:21px;font-weight:700;color:var(--craie);white-space:nowrap;opacity:0}
.gps-pose.j-gps{animation:gps-vient .45s cubic-bezier(.2,1.4,.3,1) both}
@keyframes gps-vient{from{opacity:0;transform:translateY(16px)}to{opacity:1;transform:none}}
.gps-pose b{font-family:var(--titre);font-weight:400;color:var(--lagon);letter-spacing:.03em}
.gps-pose .point-gps{width:14px;height:14px;border-radius:50%;background:var(--lagon);box-shadow:0 0 0 5px rgba(127,232,220,.35)}
.carte{position:absolute;left:780px;top:112px;width:640px;height:620px;overflow:hidden;border-radius:26px;border:3px solid var(--encre);box-shadow:var(--ombre-dure),var(--ombre-douce);background:var(--ardoise-3);animation:carte-zoom .9s .3s cubic-bezier(.2,1,.3,1) both}
@keyframes carte-zoom{from{opacity:0;transform:scale(.6)}to{opacity:1;transform:none}}
.carte img{width:100%;height:100%;object-fit:cover}
.carte .trajet{position:absolute;left:0;top:0;width:100%;height:100%}
.carte .trajet path{fill:none;stroke:var(--lagon);stroke-width:7;stroke-linecap:round;stroke-dasharray:18 16;filter:drop-shadow(0 0 8px rgba(127,232,220,.9));animation:trajet 1s .6s ease-out both}
@keyframes trajet{from{stroke-dashoffset:600}to{stroke-dashoffset:0}}
.carte .toi{position:absolute;width:28px;height:28px;margin:-14px 0 0 -14px;border-radius:50%;background:var(--craie);border:4px solid var(--encre);box-shadow:0 0 0 6px rgba(244,247,243,.35)}
.carte .cible{position:absolute;display:flex;flex-direction:column;align-items:center;transform:translate(-50%,-100%);animation:goutte-tombe .6s 1.1s cubic-bezier(.2,1.5,.3,1) both}
@keyframes goutte-tombe{from{opacity:0;transform:translate(-50%,-220%)}to{opacity:1;transform:translate(-50%,-100%)}}
.carte .cible .goutte{width:46px;height:46px;border-radius:50% 50% 50% 0;transform:rotate(-45deg);background:var(--acc);border:3px solid var(--encre);box-shadow:0 8px 20px rgba(0,0,0,.5)}
.carte .cible .goutte i{display:block;width:16px;height:16px;border-radius:50%;background:var(--encre);margin:12px 0 0 12px}
.carte .etiquette-cible{position:absolute;transform:translate(-50%,-100%);margin-top:-72px;display:inline-flex;align-items:center;gap:10px;height:44px;padding:0 16px;border-radius:13px;background:var(--encre);border:2px solid var(--acc);font-size:19px;font-weight:700;color:var(--craie);white-space:nowrap;max-width:560px;overflow:hidden;text-overflow:ellipsis;animation:fondu .4s 1.5s both}
.carte .etiquette-cible b{font-family:var(--titre);font-weight:400;color:var(--acc)}
.carte .titre-carte{position:absolute;left:20px;top:20px;display:inline-flex;align-items:center;gap:10px;height:40px;padding:0 16px;border-radius:12px;background:rgba(7,17,27,.85);font-size:16px;font-weight:700;letter-spacing:.12em;text-transform:uppercase;color:var(--craie-2);white-space:nowrap}
.carte .gps{position:absolute;left:20px;bottom:20px;display:inline-flex;align-items:center;gap:12px;height:48px;padding:0 18px 0 12px;border-radius:14px;background:var(--encre);border:2px solid var(--lagon);font-size:20px;font-weight:700;color:var(--craie);white-space:nowrap}
.carte .gps b{font-family:var(--titre);font-weight:400;color:var(--lagon);letter-spacing:.03em}


#calques{position:absolute;left:0;top:0;width:1920px;height:1080px;pointer-events:none}


.suivi{position:absolute;right:40px;top:118px;width:430px;color:var(--craie)}
.suivi.j-pose{animation:suivi-pose .5s cubic-bezier(.2,1.2,.3,1) both}
@keyframes suivi-pose{from{opacity:0;transform:translateY(-30px)}to{opacity:1;transform:none}}
.suivi .onglet{display:inline-flex;align-items:center;gap:10px;height:38px;max-width:386px;padding:0 16px;border-radius:12px 12px 0 0;border:3px solid var(--encre);border-bottom:none;background:var(--acc);color:var(--encre);font-family:var(--titre);font-size:16px;letter-spacing:.08em;text-transform:uppercase;margin-left:22px;white-space:nowrap;overflow:hidden}
.suivi .onglet span{overflow:hidden;text-overflow:ellipsis;min-width:0}
.suivi .corps{padding:20px 22px 22px}
.suivi h2{margin:0;font-family:var(--titre);font-size:30px;line-height:1.05;letter-spacing:.01em;word-wrap:break-word}
.suivi .sous{margin:6px 0 16px;font-size:17px;font-weight:600;color:var(--craie-2)}
.etapes{display:flex;flex-direction:column;gap:10px}
.etape{display:flex;align-items:center;gap:14px;min-height:46px;padding:0 12px 0 8px;border-radius:14px;font-size:20px;font-weight:600;color:var(--craie-2);line-height:1.15}
.etape .rond{flex:none;width:32px;height:32px;border-radius:50%;border:3px solid rgba(201,214,210,.45);display:flex;align-items:center;justify-content:center;font-family:var(--titre);font-size:15px;color:var(--craie-2)}
.etape .rond svg{display:none}
.etape.faite{color:rgba(201,214,210,.7)}
.etape.faite .rond{background:var(--turquoise);border-color:var(--turquoise);color:var(--encre)}
.etape.faite .rond svg{display:block}.etape.faite .rond em{display:none}
.etape .rond em{font-style:normal}
.etape.faite .texte{text-decoration:line-through;text-decoration-color:rgba(127,232,220,.6)}
.etape.en-cours{background:rgba(7,17,27,.55);color:var(--craie);border:2px solid var(--acc)}
.etape.en-cours .rond{background:var(--acc);border-color:var(--acc);color:var(--encre)}
.etape .dist{margin-left:auto;font-family:var(--titre);font-size:18px;color:var(--lagon);letter-spacing:.02em;white-space:nowrap;padding-left:8px}
.etape .texte{flex:1;min-width:0}
.etape.j-coche .rond{animation:coche-pop .5s cubic-bezier(.2,1.6,.3,1) both}
@keyframes coche-pop{0%{transform:scale(.4)}60%{transform:scale(1.35)}100%{transform:scale(1)}}
.rail{height:10px;border-radius:5px;background:rgba(7,17,27,.6);margin:18px 0 0;overflow:hidden;border:2px solid var(--encre)}
.rail i{display:block;height:100%;border-radius:5px;background:linear-gradient(90deg,var(--turquoise),var(--lagon));transition:width .5s ease-out}
.puces{display:flex;gap:10px;margin-top:16px;flex-wrap:wrap}
.puce{display:inline-flex;align-items:center;gap:8px;height:36px;padding:0 14px;border-radius:11px;background:var(--encre);font-size:17px;font-weight:700;color:var(--craie-2);white-space:nowrap}
.puce b{font-family:var(--titre);font-weight:400;color:var(--craie);letter-spacing:.02em}
.puce.chaud{background:var(--alerte);color:var(--encre)}.puce.chaud b{color:var(--encre)}
.puce.or b{color:var(--or)}


.toast-etape{position:absolute;left:50%;top:60px;transform:translateX(-50%);display:inline-flex;align-items:center;gap:16px;height:72px;max-width:1000px;padding:0 28px 0 14px;border-radius:22px;background:linear-gradient(180deg,var(--lagon),var(--turquoise));border:3px solid var(--encre);box-shadow:var(--ombre-dure),var(--ombre-douce);color:var(--encre);font-family:var(--titre);font-size:26px;letter-spacing:.02em;white-space:nowrap}
.toast-etape .texte{overflow:hidden;text-overflow:ellipsis}
.toast-etape .coche{width:44px;height:44px;background:var(--encre)}
.toast-etape small{font-family:var(--texte);font-weight:600;font-size:18px;color:rgba(7,17,27,.75);margin-left:4px}
.toast-etape.j-toast{animation:toast-claque .5s cubic-bezier(.2,1.6,.3,1) both}
@keyframes toast-claque{0%{opacity:0;transform:translate(-50%,-40px) scale(.7)}100%{opacity:1;transform:translate(-50%,0) scale(1)}}
.toast-etape.j-toast-part{animation:toast-part .35s ease-in both}
@keyframes toast-part{from{opacity:1;transform:translate(-50%,0)}to{opacity:0;transform:translate(-50%,-30px)}}


.sms{position:absolute;right:40px;bottom:262px;width:460px;border-radius:30px;padding:16px 20px 18px;color:var(--craie)}
.sms .entete{display:flex;align-items:center;gap:12px;margin-bottom:10px}
.sms .entete .avatar{width:44px;height:44px;border-radius:12px;box-shadow:0 0 0 3px var(--acc)}
.sms .entete .qui{font-family:var(--titre);font-size:18px;letter-spacing:.04em;color:var(--acc);white-space:nowrap;overflow:hidden;text-overflow:ellipsis;min-width:0}
.sms .entete .quand{margin-left:auto;font-size:15px;font-weight:600;color:var(--craie-2);white-space:nowrap;flex:none}
.sms .bulle{background:var(--encre);border-radius:18px 18px 18px 6px;padding:14px 18px;font-size:21px;line-height:1.3;font-weight:500;word-wrap:break-word}
.sms .bulle .curseur{display:inline-block;width:3px;height:22px;margin-left:5px;background:var(--acc);vertical-align:-4px;border-radius:2px}
.sms .bulle .mot-a-dire{color:rgba(244,247,243,.38)}
.sms .appel{display:flex;align-items:center;gap:12px;margin-top:12px;font-size:16px;font-weight:700;color:var(--craie-2)}
.sms .appel .voix{margin-left:0}
.sms.j-vibre{animation:vibre .5s ease-in-out both}
@keyframes vibre{0%{transform:translateX(0)}15%{transform:translateX(-7px) rotate(-1deg)}30%{transform:translateX(7px) rotate(1deg)}45%{transform:translateX(-5px)}60%{transform:translateX(5px)}75%{transform:translateX(-2px)}100%{transform:none}}
.sms.j-part{animation:fondu-sort .35s ease-in both}


.vignette-alerte{position:absolute;left:-2000px;top:0;width:5920px;height:1080px;box-shadow:inset 0 0 260px rgba(240,106,90,.75);pointer-events:none;opacity:.45}
.vignette-alerte.bleue{box-shadow:inset 0 0 260px rgba(91,155,232,.7)}
.vignette-alerte.j-bat{animation:vignette-bat 1.4s ease-out both}
@keyframes vignette-bat{0%{opacity:0}20%{opacity:1}50%{opacity:.35}70%{opacity:1}100%{opacity:.45}}
.alerte{position:absolute;left:50%;top:150px;transform:translateX(-50%);display:flex;flex-direction:column;align-items:center;gap:18px;max-width:1100px}
.alerte.j-tombe{animation:banniere-tombe .5s cubic-bezier(.2,1.4,.3,1) both}
@keyframes banniere-tombe{from{opacity:0;transform:translate(-50%,-60px) scale(1.1)}to{opacity:1;transform:translate(-50%,0) scale(1)}}
.alerte.j-part{animation:alerte-part .35s ease-in both}
@keyframes alerte-part{from{opacity:1;transform:translate(-50%,0)}to{opacity:0;transform:translate(-50%,-40px)}}
.banniere{display:flex;align-items:center;gap:22px;padding:18px 34px 18px 22px;border-radius:24px;border:3px solid var(--encre);box-shadow:var(--ombre-dure),var(--ombre-douce);max-width:1100px}
.banniere.rouge{background:linear-gradient(180deg,#FF8A7A 0%,var(--alerte) 100%);color:var(--encre)}
.banniere.bleue{background:linear-gradient(180deg,#8DBBF5 0%,var(--police) 100%);color:var(--encre)}
.banniere .textes{min-width:0}
.banniere h2{margin:0;font-family:var(--titre);font-size:36px;line-height:1;letter-spacing:.03em;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.banniere .sous{margin-top:8px;font-size:21px;font-weight:600;color:rgba(7,17,27,.85);white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.banniere .ico{flex:none;width:64px;height:64px;border-radius:18px;background:var(--encre);display:flex;align-items:center;justify-content:center}
.banniere .ico svg{display:block}
.banniere .actions-alerte{display:flex;align-items:center;gap:12px;margin-left:16px;flex:none}
.banniere .actions-alerte .btn{height:58px;font-size:22px}
.alerte .puces{margin:0;justify-content:center}
.alerte .puces .puce{height:42px;font-size:18px;border:2px solid rgba(141,187,245,.4)}
.alerte.rouge-alerte .puces .puce{border-color:rgba(255,138,122,.4)}



.fin{position:absolute;right:73px;top:215px;width:900px;zoom:.55;padding:0 0 32px;text-align:center;color:var(--craie)}
.fin.j-vient{animation:fin-vient .6s cubic-bezier(.2,1.2,.3,1) both}
@keyframes fin-vient{from{opacity:0;transform:translateY(-40px) scale(.94)}to{opacity:1;transform:none}}
.fin.j-part{animation:fin-part .35s ease-in both}
@keyframes fin-part{from{opacity:1}to{opacity:0;transform:translateY(-30px)}}
.fin .bandeau{height:68px;margin:-3px -3px 0;border-radius:24px 24px 0 0;background:var(--acc);border:3px solid var(--encre);display:flex;align-items:center;justify-content:center;gap:14px;font-family:var(--titre);font-size:26px;letter-spacing:.1em;text-transform:uppercase;color:var(--encre);white-space:nowrap;overflow:hidden;padding:0 24px}
.fin .bandeau span{overflow:hidden;text-overflow:ellipsis}
.fin .bandeau.long{font-size:21px;letter-spacing:.06em}
.fin.ratee .bandeau{background:var(--ardoise-3);border-bottom-color:rgba(201,214,210,.15);color:var(--craie-2);font-size:22px}
.fin .ligne-montant{display:flex;align-items:center;justify-content:center;gap:30px;margin:26px 24px 6px;position:relative}
.fin .gros-montant{font-size:104px;line-height:1;margin:0;font-variant-numeric:tabular-nums}
.fin .gros-montant.long{font-size:84px}
.fin .gros-montant.j-compteur{animation:compteur-pop .5s cubic-bezier(.2,1.6,.3,1) both}
@keyframes compteur-pop{0%{transform:scale(.7)}70%{transform:scale(1.08)}100%{transform:scale(1)}}
.fin .tampon{transform:rotate(-10deg);padding:12px 20px;border-width:5px;opacity:0}
.fin .tampon.j-tampon{animation:tampon-fin .5s cubic-bezier(.2,1.6,.3,1) both}
@keyframes tampon-fin{0%{opacity:0;transform:rotate(-10deg) scale(2.2)}60%{opacity:1;transform:rotate(-12deg) scale(.96)}100%{opacity:1;transform:rotate(-10deg) scale(1)}}
.fin .tampon .gros{font-size:40px}
.fin .tampon .petit{font-size:13px}
.fin .sous-montant{font-size:20px;font-weight:600;color:var(--craie-2);margin:0 30px;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.fin .detail{display:inline-flex;align-items:stretch;margin:20px auto 0;border-radius:16px;background:var(--encre);padding:6px 8px;max-width:840px}
.fin .detail div{padding:10px 24px;font-size:18px;font-weight:600;color:var(--craie-2);border-right:2px solid rgba(201,214,210,.15);white-space:nowrap}
.fin .detail div:last-child{border-right:none}
.fin .detail b{display:block;font-family:var(--titre);font-weight:400;font-size:26px;color:var(--craie);margin-top:3px;letter-spacing:.02em}
.fin .detail .plus b{color:var(--or)}
.fin .mot{display:flex;align-items:center;justify-content:center;gap:16px;margin:22px 30px 26px;font-size:24px;font-weight:500;color:var(--craie)}
.fin .mot .bulle{padding:12px 22px;border-radius:18px 18px 18px 6px;background:rgba(7,17,27,.7);font-style:italic;text-align:left;min-width:0}
.fin .mot.j-mot{animation:rep-arrive .4s cubic-bezier(.2,1.2,.3,1) both}
.fin .actions{justify-content:center}
.fin h1{margin:30px 0 8px;font-family:var(--titre);font-size:66px;line-height:1;color:var(--craie);text-shadow:3px 3px 0 var(--encre)}
.fin .pourquoi{font-size:22px;font-weight:600;color:var(--craie-2);margin:0 40px 22px;line-height:1.3}
.fin .rien-perdu{display:flex;justify-content:center;gap:12px;margin:0 20px 24px;flex-wrap:wrap}
.fin .rien-perdu .puce{height:44px;font-size:18px;border:2px solid rgba(127,232,220,.35)}
.fin .rien-perdu .puce b{color:var(--lagon)}
.fin.ratee .avatar-petit{box-shadow:0 0 0 3px var(--craie-2)}
.pieces{position:absolute;right:288px;top:180px;width:0;height:0}   
.piece{position:absolute;left:0;top:0;width:44px;height:44px;margin:-22px 0 0 -22px;border-radius:50%;background:radial-gradient(circle at 35% 30%,#FFE9A8 0%,var(--or) 45%,var(--or-2) 100%);border:3px solid var(--encre);box-shadow:0 4px 0 rgba(0,0,0,.4);display:flex;align-items:center;justify-content:center;font-family:var(--titre);font-size:22px;color:var(--encre);animation:piece-saute 1.3s cubic-bezier(.2,.8,.4,1) both}
.piece.p{width:30px;height:30px;margin:-15px 0 0 -15px;font-size:15px}
@keyframes piece-saute{0%{opacity:0;transform:translate(0,0) scale(.3)}30%{opacity:1}100%{opacity:0;transform:translate(var(--dx,0),var(--dy,-300px)) rotate(var(--rot,0deg)) scale(1)}}


.suivi{width:350px;top:112px}
.suivi .onglet{height:28px;max-width:320px;padding:0 12px;gap:8px;font-size:12px;margin-left:16px;border-width:2px}
.suivi .onglet svg{width:16px;height:16px}
.suivi .corps{padding:10px 12px 12px}
.suivi h2,.suivi .sous{display:none}

.suivi .etapes{gap:2px}
.suivi .etape{min-height:26px;gap:8px;padding:0 8px 0 5px;border-radius:9px;font-size:14px}
.suivi .etape .texte{white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.suivi .etape .rond{width:20px;height:20px;border-width:2px;font-size:11px}
.suivi .etape .rond svg{width:12px;height:12px}
.suivi .etape.en-cours{min-height:36px;padding:4px 8px 4px 5px;font-size:16px;margin:2px 0}
.suivi .etape.en-cours .texte{white-space:normal}
.suivi .etape.en-cours .rond{width:24px;height:24px;font-size:12px}
.suivi .etape .dist{font-size:15px}
.suivi .rail{height:5px;margin-top:9px;border-width:1px}
.suivi .puces{margin-top:8px;gap:6px}
.suivi .puce{height:26px;padding:0 9px;border-radius:8px;font-size:13px;gap:6px}
.toast-etape{top:48px;height:48px;gap:10px;padding:0 18px 0 8px;border-radius:15px;font-size:18px;border-width:2px}
.toast-etape .coche{width:30px;height:30px}
.toast-etape small{font-size:14px}
.sms{width:340px;border-radius:20px;padding:10px 14px 12px}
.sms .entete{gap:8px;margin-bottom:6px}
.sms .entete .avatar{width:30px;height:30px;border-radius:8px;box-shadow:0 0 0 2px var(--acc)}
.sms .entete .qui{font-size:14px}
.sms .entete .quand{font-size:12px}
.sms .bulle{border-radius:13px 13px 13px 5px;padding:8px 12px;font-size:16px;line-height:1.25}
.sms .bulle .curseur{height:16px;width:2px}
.sms .appel{margin-top:7px;font-size:13px;gap:8px}
.alerte{top:120px;gap:12px}]==]


-- oink.industries
-- lua source: addons/kvn_tueur/lua/kvn_tueur/cl_web_004.lua

KvnTueur = KvnTueur or {}
KvnTueur.Web = KvnTueur.Web or {}
KvnTueur.Web[4] = [====[
.vide-etat.petit h3{font-size:30px}#voile{position:absolute;left:0;top:0;width:100%;height:100%;z-index:50;pointer-events:none}#voile::before,#voile::after{content:'';position:absolute;left:0;top:0;width:100%;height:100%;opacity:0;transition:opacity var(--t-sortie) var(--sortie)}#voile::before{background-image:linear-gradient(rgba(8,9,12,.56),rgba(8,9,12,.56)),var(--flou);background-size:1320px 880px;background-repeat:no-repeat}#voile::after{background:rgba(8,9,12,.20)}#voile.ouvert{pointer-events:auto}#voile.ouvert::before{opacity:1;transition-duration:var(--t-pose)}#voile.ouvert.leger::before{opacity:0}#voile.ouvert.leger::after{opacity:1;transition-duration:var(--t-pose)}#feuilles{position:absolute;left:0;top:0;width:100%;height:100%;z-index:55;pointer-events:none}.feuille{position:absolute;left:660px;top:452px;width:520px;transform:translate(-50%,-50%);pointer-events:auto;background:rgba(30,31,37,.90);border-radius:var(--r2);max-height:780px;box-shadow:inset 0 1px 0 rgba(242,238,232,.10),inset 0 0 0 1px rgba(242,238,232,.06),0 1px 2px rgba(4,6,12,.30),0 8px 16px rgba(4,6,12,.26),0 24px 56px rgba(4,6,12,.30);padding:28px 30px 26px;animation:feuille var(--t-pose) var(--glisse) both;display:flex;flex-direction:column}.feuille.sort{animation:feuille-sort var(--t-sortie) var(--sortie) both;pointer-events:none}.feuille.large{width:880px}.feuille.haute{height:760px}.feuille.photo{width:1040px;padding:12px 12px 16px}@keyframes feuille{from{opacity:0;transform:translate(-50%,-48%) scale(.97)}to{opacity:1;transform:translate(-50%,-50%)}}@keyframes feuille-sort{from{opacity:1;transform:translate(-50%,-50%)}to{opacity:0;transform:translate(-50%,-49%) scale(.985)}}.feuille.ancree{left:auto;top:auto;transform:none;transform-origin:100% 100%;animation-name:menu;background:rgba(30,31,37,.97)}.feuille.ancree.sort{animation-name:menu-sort}@keyframes menu{from{opacity:0;transform:scale(.96)}to{opacity:1;transform:none}}@keyframes menu-sort{from{opacity:1;transform:none}to{opacity:0;transform:scale(.98)}}.feuille .fermer{position:absolute;right:16px;top:16px;width:34px;height:34px;border-radius:17px;display:flex;align-items:center;justify-content:center;color:var(--ivoire-2);background:rgba(242,238,232,.08);z-index:2}.feuille .fermer:hover{color:var(--ivoire)}.feuille .fermer svg.i{width:16px;height:16px;stroke-width:2.25}.feuille h2{font-size:22px;font-weight:500;letter-spacing:-.015em;padding-right:44px}.feuille h2.serif{font-family:var(--serif);font-size:36px;font-weight:400;letter-spacing:0;line-height:1.05}.feuille .f-sous{margin-top:6px;font-size:14px;color:var(--ivoire-2);line-height:1.5;padding-right:44px}.feuille.sans-croix h2,.feuille.sans-croix .f-sous{padding-right:0}.feuille .f-pied{display:flex;justify-content:flex-end;align-items:center;gap:12px;margin-top:24px;flex:none}.feuille .f-corps{flex:1;min-height:0;margin-right:-12px;padding-right:12px}.feuille.photo .f-pied{margin-top:16px;padding:0 8px}.feuille.photo .legende-photo{margin-top:6px}.champ{margin-top:20px}.champ label{display:block;font-size:12.5px;color:var(--ivoire-2);margin-bottom:8px}.saisie{display:flex;align-items:center;height:46px;padding:0 14px;border-radius:var(--r1);background:rgba(242,238,232,.05);box-shadow:inset 0 0 0 1px var(--filet);transition:box-shadow var(--t-appui) ease-out}.saisie:focus-within{box-shadow:inset 0 0 0 1px rgba(111,211,255,.55)}.saisie input{flex:1;min-width:0;height:100%;font-size:15px}.saisie .unite{color:var(--or-2);font-size:15px;margin-left:8px}.saisie.grande{height:80px;padding:0 22px}.saisie.grande input{font-size:48px;font-weight:300;letter-spacing:-.035em;font-variant-numeric:tabular-nums;color:var(--or)}.saisie.grande .unite{font-size:34px;font-weight:300}.saisie.faux{box-shadow:inset 0 0 0 1px rgba(255,51,88,.6)}.zone-texte{width:100%;min-height:200px;padding:14px 16px;border-radius:var(--r1);background:rgba(242,238,232,.05);box-shadow:inset 0 0 0 1px var(--filet);font-size:15px;line-height:1.55;display:block}.zone-texte:focus{box-shadow:inset 0 0 0 1px rgba(111,211,255,.55)}.compte{font-size:12.5px;color:var(--ivoire-2);font-variant-numeric:tabular-nums}.raccourcis{display:flex;gap:8px;margin-top:12px}.raccourcis .btn{flex:1}.calcul{display:flex;justify-content:space-between;align-items:center;margin-top:12px;font-size:13.5px;color:var(--ivoire-2)}.calcul b{font-weight:500;color:var(--ivoire)}.erreur-champ{margin-top:8px;font-size:13px;color:var(--rouge-texte);min-height:18px}.segments{display:flex;padding:3px;border-radius:var(--r1);background:rgba(242,238,232,.05);box-shadow:inset 0 0 0 1px var(--filet)}.segments button{flex:1;height:36px;border-radius:9px;font-size:14px;color:var(--ivoire-2);text-align:center}.segments button.actif{background:rgba(242,238,232,.14);color:var(--ivoire)}.champs-ligne{display:flex;gap:16px}#avis{position:absolute;left:660px;bottom:24px;z-index:70;width:max-content;max-width:640px;display:flex;align-items:center;gap:10px;padding:11px 16px 11px 13px;border-radius:14px;background:rgba(24,25,30,.96);box-shadow:inset 0 0 0 1px var(--filet-fort),0 14px 40px rgba(0,0,0,.5);font-size:14px;font-weight:500;opacity:0;transform:translate(-50%,8px);pointer-events:none;transition:opacity var(--t-ui) ease-out,transform var(--t-ui) var(--sortie)}#avis.vu{opacity:1;transform:translate(-50%,0)}#avis.haut{top:16px;bottom:auto}#avis.terrain{bottom:48px}#avis.erreur{box-shadow:inset 0 0 0 1px rgba(255,51,88,.45),0 14px 40px rgba(0,0,0,.5)}#avis svg.i{width:18px;height:18px;stroke-width:2;color:var(--menthe)}#avis.erreur svg.i{color:var(--rouge)}#avis.info svg.i{color:var(--glacier)}.fil{flex:1;min-height:0;padding:18px 8px 12px 0;display:flex;flex-direction:column;margin-top:18px;border-top:1px solid var(--filet)}.fil .m-jour{align-self:center;font-size:12px;color:var(--ivoire-2);margin:2px 0 12px}.bulle{max-width:72%;padding:9px 14px 10px;border-radius:18px;font-size:15px;line-height:1.45;white-space:pre-wrap;overflow-wrap:break-word;word-break:break-word;margin-top:3px}.bulle.moi{align-self:flex-end;background:rgba(242,238,232,.90);color:var(--encre);border-bottom-right-radius:6px}.bulle.lui{align-self:flex-start;background:rgba(111,211,255,.13);border-bottom-left-radius:6px}.m-heure{font-size:11.5px;color:var(--ivoire-2);margin:4px 4px 10px;font-variant-numeric:tabular-nums}.m-heure.moi{align-self:flex-end}.m-heure.lui{align-self:flex-start}.m-systeme{align-self:center;max-width:76%;text-align:center;font-size:12.5px;color:var(--ivoire-2);margin:8px 0 12px;line-height:1.45}.rdv-carte{width:340px;margin-top:4px;padding:16px 18px;border-radius:18px;background:rgba(10,11,14,.6);box-shadow:inset 0 0 0 1px rgba(111,211,255,.40)}.rdv-carte.ok{box-shadow:inset 0 0 0 1px rgba(60,242,176,.45)}.rdv-carte.non{box-shadow:inset 0 0 0 1px var(--filet);opacity:.6}.rdv-carte.moi{align-self:flex-end}.rdv-carte.lui{align-self:flex-start}.rdv-carte .rc-tete{display:flex;align-items:center;gap:8px;font-size:12.5px;color:var(--glacier)}.rdv-carte.ok .rc-tete{color:var(--menthe)}.rdv-carte.non .rc-tete{color:var(--ivoire-3)}.rdv-carte .rc-tete svg.i{width:16px;height:16px;stroke-width:2.25}.rdv-carte .rc-lieu{margin-top:10px;font-family:var(--serif);font-size:26px;line-height:1.1;overflow-wrap:break-word}.rdv-carte .rc-heure{margin-top:6px;display:flex;align-items:baseline;gap:10px}.rdv-carte .rc-heure .h{font-size:30px;font-weight:300;letter-spacing:-.03em;font-variant-numeric:tabular-nums}.rdv-carte .rc-heure .d{font-size:13.5px;color:var(--ivoire-2);font-variant-numeric:tabular-nums}.rdv-carte .rc-actions{display:flex;gap:8px;margin-top:14px}.composer{flex:none;display:flex;align-items:center;gap:10px;padding-top:14px;border-top:1px solid var(--filet)}.composer .saisie{flex:1}.fil-ferme{flex:none;padding-top:14px;border-top:1px solid var(--filet);font-size:13.5px;color:var(--ivoire-2)}.carte-zone{position:absolute;left:0;right:0;top:0;bottom:0;border-radius:var(--r2);overflow:hidden;background:#000000;cursor:-webkit-grab;cursor:grab;box-shadow:inset 0 0 0 1px var(--verre-bord)}.carte-zone::after{content:'';position:absolute;left:0;top:0;width:100%;height:100%;pointer-events:none;background:radial-gradient(85% 80% at 62% 50%,rgba(0,0,0,0) 55%,rgba(0,0,0,.55) 100%)}.carte-zone.prise{cursor:-webkit-grabbing;cursor:grabbing}.carte-zone.sans-plan{background:none;box-shadow:none;cursor:default}.carte-zone.sans-plan::after{display:none}.carte-zone .vide-etat{padding-left:336px}.plan{position:absolute;left:0;top:0;transform-origin:0 0}.plan img{display:block;pointer-events:none;-webkit-filter:grayscale(1) sepia(.5) hue-rotate(178deg) saturate(.9) brightness(.66) contrast(1.42);filter:grayscale(1) sepia(.5) hue-rotate(178deg) saturate(.9) brightness(.66) contrast(1.42)}.marques{position:absolute;left:0;top:0;width:100%;height:100%;pointer-events:none;z-index:1}.plan,.marques{visibility:hidden}.plan-pret .plan,.plan-pret .marques{visibility:visible}.marque{position:absolute;left:0;top:0;width:0;height:0}.marque .m-forme{position:absolute;left:0;top:0;transform:translate(-50%,-50%)}.marque.gauche .m-nom{left:auto;right:15px}.marque .m-nom{position:absolute;left:15px;top:0;transform:translateY(-50%);white-space:nowrap;padding:4px 9px;border-radius:8px;background:rgba(10,11,14,.86);box-shadow:inset 0 0 0 1px var(--filet);font-size:12.5px}.marque .m-nom span{color:var(--ivoire-2);margin-left:7px;font-variant-numeric:tabular-nums}.m-moi svg{display:block;width:40px;height:40px}.m-balise{width:11px;height:11px;border-radius:6px;background:var(--glacier);box-shadow:0 0 0 2px #0B0B0E,0 0 10px var(--glacier-lueur)}.m-rdv svg{display:block;width:24px;height:30px;transform:translateY(-12px)}.marque.rdv .m-nom{left:15px;top:-12px}.marque.rdv.gauche .m-nom{left:auto;right:15px}.m-choix svg{display:block;width:28px;height:34px;transform:translateY(-14px)}.panneau-terrain{position:absolute;left:16px;top:16px;max-height:calc(100% - 32px);width:320px;z-index:2;display:flex;flex-direction:column;cursor:default;background:rgba(14,15,20,.80);border-radius:18px;box-shadow:inset 0 0 0 1px var(--verre-bord),0 16px 40px rgba(0,0,0,.45)}.panneau-terrain .segments{margin:14px 14px 4px}.pt-corps{flex:1;min-height:0;padding:4px 8px 12px}.pt-groupe{padding:14px 10px 4px;font-size:12.5px;color:var(--ivoire-2);display:flex;justify-content:space-between}.pt-ligne{width:100%;min-height:48px;display:flex;align-items:center;gap:12px;padding:6px 10px;border-radius:10px;text-align:left}button.pt-ligne:hover{background:var(--verre-clair)}.pt-ligne .pt-signe{width:20px;display:flex;justify-content:center;flex:none}.pt-ligne .pt-signe svg{width:20px;height:20px}.pt-ligne .pt-texte{flex:1;min-width:0;font-size:14px}.pt-ligne .pt-sous{font-size:12.5px;color:var(--ivoire-2);font-variant-numeric:tabular-nums}.pt-ligne .pt-temps{font-size:12.5px;color:var(--ivoire-2);font-variant-numeric:tabular-nums;flex:none}.pt-vide{padding:4px 10px 6px;font-size:13px;color:var(--ivoire-2)}.pt-nombre{font-size:26px;font-weight:300;letter-spacing:-.02em;font-variant-numeric:tabular-nums;flex:none;width:34px;text-align:center}.bascule{position:relative;width:42px;height:24px;border-radius:12px;background:rgba(242,238,232,.16);flex:none;transition:background-color var(--t-ui) ease-out}.bascule::after{content:'';position:absolute;left:3px;top:3px;width:18px;height:18px;border-radius:9px;background:#D8D3CB;transition:transform var(--t-ui) var(--sortie),background-color var(--t-ui) ease-out}.bascule.oui{background:rgba(60,242,176,.9)}.bascule.oui::after{transform:translateX(18px);background:#FFFFFF}.tenues{display:flex;gap:8px;padding:6px 10px 0}.tenues .btn{flex:1;padding:0 10px}.zoom{position:absolute;right:16px;bottom:16px;z-index:2;display:flex;flex-direction:column;border-radius:12px;overflow:hidden;cursor:default;background:rgba(14,15,20,.86);box-shadow:inset 0 0 0 1px var(--verre-bord)}.zoom button{width:42px;height:40px;display:flex;align-items:center;justify-content:center;color:var(--ivoire-2)}.zoom button:hover{color:var(--ivoire);background:var(--verre-clair)}.zoom button + button{border-top:1px solid var(--filet)}.zoom svg.i{width:18px;height:18px;stroke-width:2}.carte-mini{position:relative;height:360px;margin-top:18px;border-radius:var(--r1);overflow:hidden;background:#000000;box-shadow:inset 0 0 0 1px var(--filet);cursor:crosshair}.carte-mini .aide-carte{position:absolute;left:12px;bottom:12px;z-index:2;padding:5px 10px;border-radius:8px;background:rgba(10,11,14,.86);font-size:12.5px;color:var(--ivoire-2);pointer-events:none}.carnet{position:absolute;left:0;right:0;top:0;bottom:0;padding-right:10px;margin-right:-10px}.identite{display:flex;align-items:flex-end;gap:48px;height:136px;padding:4px 0 28px}.identite .id-gauche{flex:1;min-width:0}.identite .id-code{display:flex;align-items:flex-end;gap:12px;height:72px}.identite .nom-code{min-width:0;font-family:var(--serif);font-size:76px;line-height:.95}.identite .btn.crayon{width:36px;height:36px;margin-bottom:8px}.identite .btn.crayon svg.i{width:18px;height:18px;stroke-width:2}.identite .id-grade{margin-top:10px;font-size:15px;color:var(--ivoire-2)}.identite .id-grade b{color:var(--ivoire);font-weight:500}.identite .id-droite{width:360px;flex:none}.identite .barre-legende{line-height:20px}.barre-grade{height:3px;border-radius:2px;background:rgba(242,238,232,.14);position:relative}.barre-grade i{position:absolute;left:0;top:0;height:3px;border-radius:2px;background:var(--menthe)}.barre-legende{display:flex;justify-content:space-between;margin-top:10px;font-size:13px;color:var(--ivoire-2);font-variant-numeric:tabular-nums}.chiffres-ligne{display:flex;border-top:1px solid var(--filet);border-bottom:1px solid var(--filet)}.chiffre{flex:1;min-width:0;padding:16px 0 18px 24px}.chiffre:first-child{padding-left:0}.chiffre + .chiffre{border-left:1px solid var(--filet)}.chiffre .ch-val{font-size:38px;font-weight:300;letter-spacing:-.03em;line-height:1.05;font-variant-numeric:tabular-nums;display:flex;align-items:center;gap:10px}.chiffre .ch-lab{margin-top:5px;font-size:12.5px;color:var(--ivoire-2)}.titre-bloc{display:flex;justify-content:space-between;align-items:center;margin:28px 0 16px}.titre-bloc h2{font-size:18px;font-weight:500}.trophees{display:flex;flex-wrap:wrap;gap:20px 16px;padding-bottom:24px}.trophee{width:calc((100% - 64px) / 5)}.trophee .tr-nom{margin-top:10px;font-family:var(--serif);font-size:20px;line-height:1.1}.trophee .tr-bas{display:flex;align-items:center;justify-content:space-between;margin-top:4px;font-size:13px;color:var(--or);font-variant-numeric:tabular-nums}.chasse-vide h3{font-family:var(--serif);font-size:36px;line-height:1.1}.chasse-vide p{margin-top:8px;font-size:15px;color:var(--ivoire-2)}.classement-ligne{display:flex;align-items:baseline;gap:12px;padding:12px 0;border-top:1px solid var(--filet)}.classement-ligne .cl-rang{width:22px;font-size:13px;color:var(--ivoire-2);font-variant-numeric:tabular-nums;flex:none}.classement-ligne .cl-code{flex:1;min-width:0;font-family:var(--serif);font-size:22px;line-height:1.1}.classement-ligne .cl-grade{font-family:var(--grotesque);font-size:12.5px;color:var(--ivoire-2)}.classement-ligne .cl-nb{font-size:13.5px;color:var(--ivoire-2);font-variant-numeric:tabular-nums;text-align:right;flex:none}.classement-ligne.moi .cl-code,.classement-ligne.moi .cl-rang{color:var(--menthe)}.etoiles{display:inline-flex;gap:2px;flex:none}.etoiles svg{width:12px;height:12px;fill:rgba(242,238,232,.22);stroke:none}.etoiles svg.pleine{fill:var(--ivoire)}.etoiles.grandes{gap:8px}.etoiles.grandes svg{width:22px;height:22px}.etoiles.moyennes svg{width:14px;height:14px}.edition-code{max-width:800px}.edition-code .saisie{flex:1;min-width:0;position:relative;height:72px;padding:0;border-radius:0;background:none;box-shadow:none}.edition-code .saisie:focus-within,.edition-code .saisie.faux{box-shadow:none}.edition-code .saisie::after{content:'';position:absolute;left:0;right:0;bottom:-8px;height:1px;background:rgba(111,211,255,.55);pointer-events:none}.edition-code .saisie.faux::after{background:rgba(255,51,88,.60)}.edition-code .saisie input{height:72px;font:400 76px/.95 var(--serif);letter-spacing:0}.edition-code .btn{margin-bottom:8px}#argent{position:absolute;left:0;top:0;width:100%;height:100%;z-index:80;display:none;flex-direction:column;align-items:center;justify-content:center;text-align:center;background-image:radial-gradient(70% 60% at 50% 48%,rgba(8,9,12,.50) 0%,rgba(6,7,9,.88) 100%),var(--flou);background-size:1320px 880px;background-repeat:no-repeat;background-color:var(--encre)}#argent.ouvert{display:flex;animation:entree 300ms var(--glisse) both}@keyframes entree{from{opacity:0;transform:translateY(6px)}to{opacity:1;transform:none}}#argent .ar-lab{margin-top:22px;font-size:14px;color:var(--ivoire-2);font-variant-numeric:tabular-nums}#argent .ar-cible{position:relative;display:inline-block;margin-top:6px;font-family:var(--serif);font-size:44px;line-height:1.05}#argent .ar-cible i{position:absolute;left:-6px;right:-6px;top:56%;height:1px;background:var(--rouge);transform-origin:0 50%}#argent .ar-montant{position:relative;margin-top:26px;font-size:128px;font-weight:300;letter-spacing:-.05em;line-height:.9;color:var(--or);font-variant-numeric:tabular-nums;white-space:nowrap}#argent .ar-dollar{margin-left:.32em;font-size:.55em;font-weight:400;letter-spacing:0;color:var(--or-2)}#argent .ar-fantome{display:inline-block;opacity:0;color:transparent;text-shadow:0 0 2px rgba(255,193,77,.35),0 0 20px rgba(255,193,77,.20)}#argent .ar-fantome .ar-dollar{color:transparent}#argent .ar-compte{position:absolute;right:0;top:0}#argent .ar-montant.allume .ar-fantome{opacity:.8;animation:lueur-or 520ms ease-out both}@keyframes lueur-or{0%{opacity:0}23%{opacity:1}100%{opacity:.8}}#argent .ar-montant.pose{animation:pose-montant 180ms var(--sortie) 1}@keyframes pose-montant{0%{transform:none}40%{transform:scale(1.035)}100%{transform:none}}#argent .ar-detail{margin-top:16px;font-size:15px;color:var(--ivoire-2);font-variant-numeric:tabular-nums;opacity:0;transition:opacity 240ms ease-out}#argent .ar-detail.vu{opacity:1}#argent .etoiles{margin-top:26px;height:22px}#argent .etoiles svg{opacity:0}#argent .etoiles svg.tombe{animation:etoile-vide 240ms ease-out both}#argent .etoiles svg.pleine.tombe{animation:etoile 320ms cubic-bezier(.34,1.56,.64,1) both}@keyframes etoile{0%{opacity:0;transform:translateY(-12px) scale(1.25)}65%{opacity:1;transform:scale(.9)}100%{opacity:1;transform:none}}@keyframes etoile-vide{from{opacity:0}to{opacity:1}}#argent .ar-grade{margin-top:30px;width:360px;opacity:0;transition:opacity 240ms ease-out}#argent .ar-grade.vu{opacity:1}#argent .ar-grade .barre-grade i{width:100%;transform-origin:0 50%;transform:scaleX(0);transition:transform 300ms var(--sortie),box-shadow 300ms ease-out}#argent .ar-grade .barre-grade i.remplit{box-shadow:0 0 10px var(--menthe-lueur)}#argent .barre-legende.grade-neuf{animation:fondu 160ms ease-out 1}#argent .ar-gagne{margin-top:18px;opacity:0;transform:translateY(4px);transition:opacity 260ms ease-out,transform 260ms var(--sortie)}#argent .ar-gagne.vu{opacity:1;transform:none}#argent .ar-gagne .ag-lab{font-size:14px;color:var(--ivoire-2)}#argent .ar-gagne .ag-nom{margin-top:2px;font-family:var(--serif);font-size:36px;line-height:1.05;color:var(--menthe)}#argent .btn{margin-top:36px;min-width:160px}#ecran.fige #argent .etoiles svg{opacity:1}#ecran.fige #argent .ar-grade,#ecran.fige #argent .ar-gagne,#ecran.fige #argent .ar-detail{opacity:1;transform:none}#repos{position:absolute;left:0;top:0;width:100%;height:100%;z-index:40;display:none;background-image:linear-gradient(rgba(8,9,12,.30),rgba(8,9,12,.62)),var(--fond);background-size:1320px 880px}#repos.vu{display:block}</style>
</head>
<body>
<div id="ecran" class="demarrage">
<div id="barre">
<div class="g"><span id="barre-heure" class="chiffres"></span><span id="barre-jour"></span></div>
<div class="d"><span id="barre-argent" class="chiffres"></span><span id="barre-pile"></span></div>
</div>
<nav id="onglets" aria-label="Sections"></nav>
<main id="vues"></main>
<div id="voile"></div>
<div id="feuilles"></div>
<div id="avis" role="status"></div>
<div id="argent" aria-live="polite"></div>
<div id="repos"></div>
</div>
<script>(function () {
'use strict';
var KTT = window.KTT = window.KTT || {};
KTT.etat = null;            
KTT.gadgets = null;         
KTT.photos = [];
KTT.carte = null;           
KTT.moi = { nom: '', argent: null };
KTT.position = null;        
KTT.decalage = 0;           
KTT.vus = {};               
KTT.renseignements = {};    
KTT.arrivees = {};          
function el(balise, classes, contenu) {
var e = document.createElement(balise);
if (classes) e.className = classes;
ajouter(e, contenu);
return e;
}
function ajouter(e, contenu) {
if (contenu === undefined || contenu === null || contenu === false) return e;
if (typeof contenu === 'string' || typeof contenu === 'number') e.appendChild(document.createTextNode(String(contenu)));
else if (contenu.nodeType) e.appendChild(contenu);
else for (var i = 0; i < contenu.length; i++) ajouter(e, contenu[i]);
return e;
}
function vider(e) { while (e.firstChild) e.removeChild(e.firstChild); return e; }
function liste(t) {            
if (!t) return [];
if (Array.isArray(t)) return t;
if (typeof t !== 'object') return [];
var r = [], k;
for (k in t) if (Object.prototype.hasOwnProperty.call(t, k)) r.push(t[k]);
return r;
}
function nombre(v, d) { v = Number(v); return isFinite(v) ? v : (d === undefined ? 0 : d); }
function deux(n) { return n < 10 ? '0' + n : '' + n; }
function bouton(classes, contenu, action, titre) {
var b = el('button', classes, contenu);
b.type = 'button';
if (titre) b.setAttribute('aria-label', titre);
if (action) b.addEventListener('click', function (e) { e.stopPropagation(); KTT.son('clic'); action(b, e); });
return b;
}
KTT.el = el; KTT.ajouter = ajouter; KTT.vider = vider; KTT.liste = liste; KTT.nombre = nombre; KTT.bouton = bouton;
KTT.chiffres = function (n) {
return String(Math.round(Math.abs(nombre(n)))).replace(/\B(?=(\d{3})+(?!\d))/g, ' ');
};
KTT.dollars = function (n) { return KTT.chiffres(n) + ' $'; };
KTT.signe = function (n) { return (n < 0 ? '− ' : '+ ') + KTT.dollars(n); };
KTT.maintenant = function () { return Date.now() / 1000 + KTT.decalage; };
KTT.regle = function (cle, repli) {
var r = KTT.etat && KTT.etat.regles;
var v = r && typeof r === 'object' ? r[cle] : undefined;
return v === undefined || v === null ? repli : v;
};
KTT.longueur = function (cle, repli) {
var t = KTT.regle('textes', null);
var v = t && typeof t === 'object' ? nombre(t[cle], 0) : 0;
return v > 0 ? v : repli;
};
var GRADES_REPLI = [[0, 'Inconnu'], [3, 'Ombre'], [8, 'Lame'], [15, 'Spectre'], [30, 'Fantôme'], [60, 'Légende']];
KTT.grades = function () {
var l = liste(KTT.regle('grades', null)).filter(function (g) { return g && isFinite(Number(g.min)) && g.nom; });
if (!l.length) return GRADES_REPLI;
return l.map(function (g) { return [nombre(g.min), String(g.nom)]; }).sort(function (a, b) { return a[0] - b[0]; });
};
KTT.rebours = function (s) {
s = Math.max(0, Math.floor(s));
if (s >= 3600) return Math.floor(s / 3600) + ' h ' + deux(Math.floor(s % 3600 / 60));
return deux(Math.floor(s / 60)) + ':' + deux(s % 60);
};
KTT.duree = function (s) {
s = Math.max(0, Math.round(s));
var h = Math.floor(s / 3600), m = Math.round(s % 3600 / 60);
if (m === 60) { h++; m = 0; }
if (h && m) return h + ' h ' + deux(m);
if (h) return h + ' h';
return Math.max(1, m) + ' min';
};
var JOURS = ['dim.', 'lun.', 'mar.', 'mer.', 'jeu.', 'ven.', 'sam.'];
var MOIS = ['janv.', 'févr.', 'mars', 'avr.', 'mai', 'juin', 'juil.', 'août', 'sept.', 'oct.', 'nov.', 'déc.'];
KTT.heure = function (t) { var d = new Date(nombre(t) * 1000); return deux(d.getHours()) + ':' + deux(d.getMinutes()); };
KTT.jour = function (t) { var d = new Date(nombre(t) * 1000); return JOURS[d.getDay()] + ' ' + d.getDate() + ' ' + MOIS[d.getMonth()]; };
KTT.jourCourt = function (t) { var d = new Date(nombre(t) * 1000); return d.getDate() + ' ' + MOIS[d.getMonth()]; };
KTT.memeJour = function (a, b) { var x = new Date(a * 1000), y = new Date(b * 1000); return x.toDateString() === y.toDateString(); };
KTT.ilya = function (t) {
var e = KTT.maintenant() - nombre(t);
if (e < 60) return "à l'instant";
if (e < 3600) return 'il y a ' + Math.floor(e / 60) + ' min';
if (KTT.memeJour(t, KTT.maintenant())) return 'à ' + KTT.heure(t);
return KTT.jourCourt(t) + ', ' + KTT.heure(t);
};
KTT.initiales = function (nom) {
var m = String(nom || '').trim().split(/\s+/);
var a = m[0] ? m[0].charAt(0) : '', b = m.length > 1 ? m[m.length - 1].charAt(0) : '';
return (a + b).toUpperCase() || '?';
};
KTT.couleurLisible = function (hex) {
var m = /^#?([0-9a-f]{6})$/i.exec(String(hex || ''));
if (!m) return 'rgba(244, 241, 237, .68)';
var n = parseInt(m[1], 16), r = n >> 16 & 255, g = n >> 8 & 255, b = n & 255;
var l = (0.2126 * r + 0.7152 * g + 0.0722 * b) / 255;
if (l < 0.42) {
var k = Math.min(0.75, (0.42 - l) / 0.42 + 0.25);
r = Math.round(r + (244 - r) * k); g = Math.round(g + (241 - g) * k); b = Math.round(b + (237 - b) * k);
}
return 'rgb(' + r + ', ' + g + ', ' + b + ')';
};
var TRAITS = {
contrats: '<path d="M7 3.8h7.2l3.8 3.8v12.6H7z"/><path d="M14 3.8v4h4M9.8 12h5.4M9.8 15.5h3.6"/>',
dossier: '<rect x="4" y="5" width="16" height="14" rx="2.5"/><circle cx="9.5" cy="11" r="2.2"/><path d="M6.6 16.2c.5-1.7 1.6-2.6 2.9-2.6s2.4.9 2.9 2.6M14.5 10h3M14.5 13h3"/>',
messages: '<path d="M4.5 6.8a2.3 2.3 0 012.3-2.3h10.4a2.3 2.3 0 012.3 2.3v7.4a2.3 2.3 0 01-2.3 2.3H10l-4 3.3v-3.3a2.3 2.3 0 01-1.5-2.2z"/>',
carte: '<path d="M3.8 6.5l5.2-2.3 6 2.3 5.2-2.3v13.3L15 19.8l-6-2.3-5.2 2.3z"/><path d="M9 4.2v13.3M15 6.5v13.3"/>',
materiel: '<rect x="3.8" y="7.5" width="16.4" height="11.5" rx="2.3"/><path d="M9 7.5V5.8c0-.7.6-1.3 1.3-1.3h3.4c.7 0 1.3.6 1.3 1.3v1.7M3.8 12.5h16.4M11 12.5v1.8h2v-1.8"/>',
carnet: '<path d="M6.5 4h11a1.5 1.5 0 011.5 1.5v13a1.5 1.5 0 01-1.5 1.5h-11z"/><path d="M6.5 4v16M4.5 8h4M4.5 12h4M4.5 16h4"/>',
croix: '<path d="M6.5 6.5l11 11M17.5 6.5l-11 11"/>',
coche: '<path d="M5.5 12.5l4.3 4.3L18.5 8"/>',
horloge: '<circle cx="12" cy="12" r="8.3"/><path d="M12 7.6V12l3 1.9"/>',
personne: '<circle cx="12" cy="8.3" r="3.6"/><path d="M5 19.6c.6-3.5 3.4-5.4 7-5.4s6.4 1.9 7 5.4"/>',
masque: '<circle cx="12" cy="8.3" r="3.6"/><path d="M5 19.6c.6-3.5 3.4-5.4 7-5.4s6.4 1.9 7 5.4M4 4l16 16"/>',
maison: '<path d="M4.5 10.5L12 4.5l7.5 6V19.5h-15z"/><path d="M10 19.5v-5h4v5"/>',
lame: '<path d="M18.8 5.2L9.4 14.6 7.6 16.4l-1.2-1.2 1.8-1.8 9.4-9.4z"/><path d="M8.2 13.4l2.4 2.4M6.4 15.2l-2 2 2.4 2.4 2-2"/>',
oeilBarre: '<path d="M3 12s3.3-6 9-6c1.8 0 3.4.6 4.7 1.4M21 12s-3.3 6-9 6c-1.8 0-3.4-.6-4.7-1.4"/><path d="M4.5 19.5l15-15"/>',
foule: '<circle cx="8.5" cy="9" r="2.8"/><circle cx="16" cy="9.5" r="2.4"/><path d="M3.8 18.6c.5-2.8 2.4-4.4 4.7-4.4s4.2 1.6 4.7 4.4M14.2 14.4c.6-.2 1.2-.3 1.8-.3 2 0 3.6 1.4 4 3.8"/>',
viseur: '<circle cx="12" cy="12" r="7.4"/><circle cx="12" cy="12" r="1.3"/><path d="M12 2.8v3.4M12 17.8v3.4M2.8 12h3.4M17.8 12h3.4"/>',
lieu: '<path d="M12 20.5s-6-5.6-6-10.3a6 6 0 0112 0c0 4.7-6 10.3-6 10.3z"/><circle cx="12" cy="10.1" r="2.2"/>',
gps: '<path d="M20 4L4 10.8l6.6 2.6 2.6 6.6z"/>',
envoyer: '<path d="M5 12h13M12.5 6l6 6-6 6"/>',
retour: '<path d="M14.5 5.5L8 12l6.5 6.5"/>',
chevron: '<path d="M9.5 5.5L16 12l-6.5 6.5"/>',
plus: '<path d="M12 5.5v13M5.5 12h13"/>',
moins: '<path d="M5.5 12h13"/>',
viser: '<circle cx="12" cy="12" r="3"/><path d="M12 3.5v3M12 17.5v3M3.5 12h3M17.5 12h3"/>',
corbeille: '<path d="M4.5 7h15M9.5 7V4.8h5V7M6.8 7l.9 12.2h8.6L17.2 7M10.2 10.5v5.5M13.8 10.5v5.5"/>',
crayon: '<path d="M15.2 5.3l3.5 3.5L9 18.5l-4.3.8.8-4.3z"/><path d="M13.2 7.3l3.5 3.5"/>',
balise: '<circle cx="12" cy="12" r="2.4"/><path d="M7.8 7.8a6 6 0 000 8.4M16.2 7.8a6 6 0 010 8.4M5 5a10 10 0 000 14M19 5a10 10 0 010 14"/>',
micro: '<rect x="9" y="3.8" width="6" height="10.4" rx="3"/><path d="M6.2 11.2a5.8 5.8 0 0011.6 0M12 17v3.4M9 20.4h6"/>',
fiole: '<path d="M9.8 3.8h4.4M10.5 3.8v5L6.2 16.6a2.4 2.4 0 002.1 3.6h7.4a2.4 2.4 0 002.1-3.6L13.5 8.8v-5"/><path d="M8 14h8"/>',
tenue: '<path d="M8.6 4.5L4.2 7.2l1.9 3.6 1.9-.9v9.6h8v-9.6l1.9.9 1.9-3.6-4.4-2.7c-.4 1.4-1.8 2.4-3.4 2.4s-3-1-3.4-2.4z"/>',
colis: '<path d="M4.5 8l7.5-3.8L19.5 8v8.2L12 20l-7.5-3.8z"/><path d="M4.5 8L12 11.8 19.5 8M12 11.8V20"/>',
balai: '<path d="M15.6 3.6l-3.7 8.6"/><path d="M8.2 12.2h7.4l1.7 8.1H6.5z"/><path d="M11.9 15.6v4.7"/>',
photo: '<rect x="3.8" y="6.5" width="16.4" height="12.5" rx="2.5"/><circle cx="12" cy="12.7" r="3.3"/><path d="M8.6 6.5l1.2-2h4.4l1.2 2"/>',
jumelles: '<circle cx="7" cy="15.5" r="3.5"/><circle cx="17" cy="15.5" r="3.5"/><path d="M10.5 15.5h3M5 12.5l1.8-6.5h2.4l1.3 7M19 12.5L17.2 6h-2.4l-1.3 7"/>',
info: '<circle cx="12" cy="12" r="8.3"/><path d="M12 11v5.3M12 7.8v.1"/>',
alerte: '<path d="M12 4.2l8.6 15H3.4zM12 10v4.3M12 17.1v.1"/>',
cadenas: '<rect x="5.5" y="10.5" width="13" height="9.5" rx="2.5"/><path d="M8.5 10.5V8a3.5 3.5 0 017 0v2.5"/>',
trophee: '<path d="M8 4.5h8v4.8a4 4 0 01-8 0zM8 6.5H5.2c0 2.4 1.2 3.8 3 4M16 6.5h2.8c0 2.4-1.2 3.8-3 4M12 13.3v3.2M8.8 19.5h6.4M9.8 16.5h4.4v3h-4.4z"/>',
points: '<circle cx="5.5" cy="12" r="1.4"/><circle cx="12" cy="12" r="1.4"/><circle cx="18.5" cy="12" r="1.4"/>',
cible: '<circle cx="12" cy="12" r="7.6"/><circle cx="12" cy="12" r="3.2"/><path d="M12 2.6v3.2M12 18.2v3.2M2.6 12h3.2M18.2 12h3.2"/>',
ecoute: '<path d="M6 13.5v-1.8a6 6 0 0112 0v1.8"/><rect x="4.2" y="13.2" width="3.6" height="5.6" rx="1.4"/><rect x="16.2" y="13.2" width="3.6" height="5.6" rx="1.4"/>'
};
KTT.icone = function (nom, classes) {
var s = document.createElementNS('http://www.w3.org/2000/svg', 'svg');
s.setAttribute('viewBox', '0 0 24 24');
s.setAttribute('class', 'i' + (classes ? ' ' + classes : ''));
s.setAttribute('aria-hidden', 'true');
s.innerHTML = TRAITS[nom] || '';
return s;
};
var ETOILE = 'M12 3.4l2.6 5.4 5.9.8-4.3 4.1 1.1 5.8L12 16.7l-5.3 2.8 1.1-5.8-4.3-4.1 5.9-.8z';
KTT.etoiles = function (n, classes) {
n = Math.round(nombre(n));
var b = el('span', 'etoiles' + (classes ? ' ' + classes : ''));
b.setAttribute('aria-label', n + ' étoile' + (n > 1 ? 's' : '') + ' sur 5');
for (var i = 1; i <= 5; i++) {
var s = document.createElementNS('http://www.w3.org/2000/svg', 'svg');
s.setAttribute('viewBox', '0 0 24 24');
if (i <= n) s.setAttribute('class', 'pleine');
s.innerHTML = '<path d="' + ETOILE + '"/>';
b.appendChild(s);
}
return b;
};
var hotePret = false, fileHote = [], attente = {}, prochain = 1;
function versHote(f) { if (hotePret) f(); else { fileHote.push(f); if (fileHote.length > 100) fileHote.shift(); } }
function appel(nom, args) {
versHote(function () {
try {
var g = window.gmod;
if (g && typeof g[nom] === 'function') g[nom].apply(g, args || []);
} catch (e) { console.log('[tablette] gmod.' + nom + ' : ' + e); }
});
}
KTT.appel = appel;
KTT.son = function (nom) { if (hotePret) appel('son', [nom]); };
KTT.gps = function (nom, x, y, z) { appel('gps', [String(nom || 'Point'), nombre(x), nombre(y), nombre(z)]); KTT.avis('Point envoyé au GPS du téléphone.', 'gps'); };
KTT.demander = function (nom, args) {
return new Promise(function (ok, non) {
var id = prochain++;
if (prochain > 60000) prochain = 1;
attente[id] = { ok: ok, non: non, t: setTimeout(function () { delete attente[id]; non('Le serveur ne répond pas. Réessaie dans un instant.'); }, 12000) };
versHote(function () {
try { window.gmod.demander(id, nom, JSON.stringify(args || {})); }
catch (e) { reponse({ req: id, ok: false, donnees: 'Liaison avec le jeu perdue.' }); }
});
});
};
function reponse(d) {
if (!d) return;
var a = attente[d.req];
if (!a) return;
clearTimeout(a.t); delete attente[d.req];
if (d.ok === true || d.ok === 'true' || d.ok === 1) a.ok(d.donnees && typeof d.donnees === 'object' ? d.donnees : {});
else a.non(typeof d.donnees === 'string' && d.donnees ? d.donnees : 'Demande refusée.');
}
KTT.action = function (nom, args, bouton, reussite, sonOk) {
if (bouton && bouton.classList.contains('attente')) return Promise.resolve();
if (bouton) bouton.classList.add('attente');
return KTT.demander(nom, args).then(function (d) {
if (bouton) bouton.classList.remove('attente');
if (sonOk !== false) KTT.son('ok');
if (reussite) reussite(d);
KTT.rafraichir();
return d;
}, function (message) {
if (bouton) bouton.classList.remove('attente');
KTT.son('erreur');
KTT.avis(message, 'erreur');
KTT.rafraichir();
throw message;
}).catch(function (e) { if (e instanceof Error) console.log('[tablette] ' + nom + ' : ' + (e.stack || e)); });
};
KTT.hote = function () {
if (hotePret || !window.gmod) return;
hotePret = true;
var f = fileHote; fileHote = [];
try { window.gmod.pret(); } catch (e) { console.log('[tablette] gmod.pret : ' + e); }
for (var i = 0; i < f.length; i++) f[i]();
if (carteVoulue !== null) appel('carteVisible', [carteVoulue]);
};
var recepteurs = {};
KTT.ecouter = function (genre, cle, fn) {
var r = recepteurs[genre] = recepteurs[genre] || {};
if (fn) r[cle] = fn; else delete r[cle];
};
KTT.recevoir = function (genre, d) {
if (typeof d === 'string' && (d.charAt(0) === '{' || d.charAt(0) === '[')) {
try { d = JSON.parse(d); } catch (e) { console.log('[tablette] ' + genre + ' : JSON illisible'); return; }
}
try {
switch (genre) {
case 'reponse': reponse(d); return;
case 'tueur': recuEtat(d || {}); break;
case 'gadgets': KTT.gadgets = d || {}; KTT.rafraichir('gadgets'); break;
case 'photos': KTT.photos = liste(d && d.photos !== undefined ? d.photos : d); KTT.rafraichir('photos'); break;
case 'carte': KTT.carte = (d && d.url) ? d : null; KTT.rafraichir('carte'); break;
case 'moi': KTT.moi = d || {}; majBarre(); break;
case 'execute': if (KTT.argentRecu) KTT.argentRecu(d || {}); break;
case 'clavier': clavierDuJeu(d && (d.actif === true || d.actif === 'true' || d.actif === 1)); break;
case 'portrait': recuPortrait(d || {}); break;
case 'position': KTT.position = d || null; break;
case 'ecran': placerEcran(d || {}); break;
}
} catch (x) { console.log('[tablette] ' + genre + ' : ' + x); }
var r = recepteurs[genre], k;
if (r) for (k in r) { try { r[k](d); } catch (x2) { console.log('[tablette] ' + genre + ' (' + k + ') : ' + x2); } }
};
function placerEcran(d) {
var e = document.getElementById('ecran');
if (!e) return;
if (isFinite(d.x)) e.style.left = d.x + 'px';
if (isFinite(d.y)) e.style.top = d.y + 'px';
var k = nombre(d.l) > 100 ? nombre(d.l) / 1320 : 1;
e.style.transformOrigin = '0 0';
e.style.transform = Math.abs(k - 1) > 0.001 ? 'scale(' + k + ')' : '';
}
function recuEtat(d) {
var premier = KTT.etat === null;
if (d.heure) KTT.decalage = nombre(d.heure) - Date.now() / 1000;
var avant = {};
if (!premier) KTT.contrats().forEach(function (c) { avant[c.id] = true; });
KTT.etat = d;
var nouveaux = 0;
KTT.contrats().forEach(function (c) {
if (premier) KTT.vus[c.id] = true;
else if (!avant[c.id] && !c.mien) { nouveaux++; KTT.arrivees[c.id] = true; }
});
if (nouveaux) KTT.son('notif');
var e = document.getElementById('ecran');
e.classList.remove('demarrage');
majRepos();
majBarre();
if (premier && !KTT.navigue) KTT.aller(KTT.cibles && KTT.cibles().length ? 'cible' : 'contrats');
KTT.rafraichir('tueur');
}
KTT.contrats = function () { return KTT.etat ? liste(KTT.etat.contrats) : []; };
KTT.historique = function () { return KTT.etat ? liste(KTT.etat.historique) : []; };
KTT.contrat = function (id) {
var l = KTT.contrats();
for (var i = 0; i < l.length; i++) if (String(l[i].id) === String(id)) return l[i];
return null;
};
KTT.genre = function (c) {
if (!c) return 'ouvert';
if (c.mien && c.etat === 'accepte') return 'encours';
if (c.monOffre) return 'offre';
if (c.etat === 'offre') return 'negocie';
return 'ouvert';
};
KTT.total = function (c) { return nombre(c.mise) + nombre(c.bonus); };
KTT.finContrat = function (c) {
if (!c) return 0;
if (c.fin) return nombre(c.fin);
if (c.cree) return nombre(c.cree) + nombre(KTT.regle('expirationOuvert', 7200), 7200);
return 0;
};
KTT.rdvActif = function (c) {
var r = c && c.rdv;
if (!r || (r.statut !== 'propose' && r.statut !== 'accepte')) return null;
return nombre(r.heure) > KTT.maintenant() - 600 ? r : null;
};
KTT.nomClient = function (c) {
if (c.pnj) return 'La maison';
var n = c.client && c.client.nom;
return (c.anonyme || !n) ? 'Client anonyme' : n;
};
var portraits = {};        
KTT.portrait = function (cible, classes, barre) {
cible = cible || {};
var p = el('div', 'photo-f' + (classes ? ' ' + classes : '') + (barre ? ' barre' : ''), KTT.initiales(cible.nom));
if (barre) p.appendChild(el('i', 'trait'));
var modele = cible.modele ? String(cible.modele) : '';
if (!modele) return p;
var cle = modele + '|' + nombre(cible.skin) + '|' + String(cible.bg || '');
p.setAttribute('data-portrait', cle);
if (portraits[cle]) poserImage(p, portraits[cle], false);
else if (portraits[cle] === undefined) {
portraits[cle] = '';
appel('portrait', [cle, modele, nombre(cible.skin), String(cible.bg || '')]);
}
return p;
};
function poserImage(p, url, fondu) {
var img = p.querySelector('img');
if (!img) { img = el('img'); img.alt = ''; img.draggable = false; p.insertBefore(img, p.firstChild); }
if (!fondu || p.classList.contains('avec-image')) { img.src = url; p.classList.add('avec-image'); return; }
img.onload = function () {
img.onload = null;
if (document.getElementById('ecran').classList.contains('fige')) { p.classList.add('avec-image'); return; }
p.classList.add('arrive');
setTimeout(function () { p.classList.add('avec-image'); }, 200);
};
img.src = url;
}
function recuPortrait(d) {
if (!d.cle || !d.url) return;
portraits[d.cle] = d.url;
var l = document.querySelectorAll('[data-portrait]');
for (var i = 0; i < l.length; i++) if (l[i].getAttribute('data-portrait') === d.cle) poserImage(l[i], d.url, true);
}
var PILE = '<svg viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.6" fill="none" stroke="currentColor" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="15.6" height="8.2" rx="2.1" fill="currentColor"/><path d="M25 4.4v4.2c.9-.3 1.5-1.1 1.5-2.1s-.6-1.8-1.5-2.1z" fill="currentColor" fill-opacity=".5"/></svg>';
function majBarre() {
var t = KTT.maintenant();
texte(document.getElementById('barre-heure'), KTT.heure(t));
texte(document.getElementById('barre-jour'), KTT.jour(t));
var a = KTT.moi && KTT.moi.argent;
texte(document.getElementById('barre-argent'), (a === null || a === undefined) ? '' : KTT.dollars(a));
}
function texte(e, s) { if (e && e.textContent !== s) e.textContent = s; }
KTT.texte = texte;
function majRepos() {
var r = document.getElementById('repos');
var hors = KTT.etat && KTT.etat.moi && KTT.etat.moi.enService === false;
r.classList.toggle('vu', !!hors);
if (hors && !r.firstChild) {
r.appendChild(el('div', 'vide-etat centre', [
el('h3', '', 'Hors service.'),
el('p', '', 'Prends ton service de tueur à gages : tes contrats et tes dossiers reviennent ici.')
]));
}
}
var ecrans = {}, ordre = [], courant = null;
KTT.ecran = function (nom, def) {
def.nom = nom;
ecrans[nom] = def;
ordre.push(nom);
ordre.sort(function (a, b) { return (ecrans[a].ordre || 0) - (ecrans[b].ordre || 0); });
};
KTT.courant = function () { return courant; };
var ongletsSig = null, marquesAvant = {};
function dessinerOnglets(force) {
var nav = document.getElementById('onglets');
var nbs = ordre.map(function (nom) { return ecrans[nom].nb ? ecrans[nom].nb() : null; });
var sig = JSON.stringify([nbs, courant]);
if (!force && sig === ongletsSig) return;
ongletsSig = sig;
vider(nav);
ordre.forEach(function (nom, i) {
var d = ecrans[nom], nb = nbs[i];
var marque = null;
if (nb]====]


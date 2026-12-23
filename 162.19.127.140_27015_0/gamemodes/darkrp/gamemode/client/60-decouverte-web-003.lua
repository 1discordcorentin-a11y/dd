-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/60-decouverte-web-003.lua

KAVEN = KAVEN or {}
KAVEN.DecouverteWeb = KAVEN.DecouverteWeb or {}
KAVEN.DecouverteWeb[3] = [==[
dy>
<div id="voile"></div>
<div id="scene"><div id="panneau">
  <div id="logo"><div class="c1 etoile"></div><div class="c2 etoile"></div><div class="c3 etoile"></div><b>K</b><div class="s1 petite"></div><div class="s2 petite"></div></div>
  <div id="contenu">
    <div id="tete">
      <div id="surtitre"><i></i>Bienvenue en ville</div>
      <h1>Comment t'as connu KAVEN&nbsp;?</h1>
      <div id="sous">Une question, dix secondes. Ta réponse nous aide à faire venir encore plus de monde.</div>
    </div>
    <div id="grille"></div>
    <div id="precision"><label><span id="precision-titre"></span><input id="precision-champ" maxlength="40" spellcheck="false"></label></div>
    <div id="pied">
      <div id="plustard">Plus tard <kbd>Échap</kbd></div>
      <div id="prime"><div class="piece"><div class="f petite"></div><div class="d petite"></div><b>$</b></div><em id="prime-montant"></em><small>pour ta réponse</small></div>
      <button id="valider" disabled>Valider <kbd>Entrée</kbd></button>
    </div>
  </div>
  <div id="merci">
    <div id="eclats"></div>
    <div class="grand"><div class="f etoile"></div><div class="d etoile"></div><div class="e etoile"></div>
      <svg viewBox="0 0 24 24"><path d="M5 12.5l4.2 4.2L19 7" fill="none" stroke="#0F2A33" stroke-width="3.6" stroke-linecap="round" stroke-linejoin="round"/></svg></div>
    <h2>Merci&nbsp;!</h2>
    <p id="merci-texte"></p>
  </div>
</div></div>
<script>
(function(){
'use strict';
const ICONES={
 trophee:'<path d="M7 4h10v3.5a5 5 0 0 1-10 0z" fill="#F4F7F3" stroke="#0F2A33" stroke-width="2.2" stroke-linejoin="round"/><path d="M7 5.5H4.5v1.2A3.3 3.3 0 0 0 7.6 10M17 5.5h2.5v1.2A3.3 3.3 0 0 1 16.4 10" fill="none" stroke="#0F2A33" stroke-width="2.2" stroke-linecap="round"/><path d="M12 12.5v3.5M8.5 20h7l-.8-3.4H9.3z" fill="#F4F7F3" stroke="#0F2A33" stroke-width="2.2" stroke-linejoin="round"/>',
 tiktok:'<path d="M14.5 3v10.6a3.9 3.9 0 1 1-3.9-3.9" fill="none" stroke="#0F2A33" stroke-width="5" stroke-linecap="round"/><path d="M14.5 3c.4 2.6 2.2 4.3 4.9 4.6" fill="none" stroke="#0F2A33" stroke-width="5" stroke-linecap="round"/><path d="M14.5 3v10.6a3.9 3.9 0 1 1-3.9-3.9" fill="none" stroke="#F4F7F3" stroke-width="2.2" stroke-linecap="round"/><path d="M14.5 3c.4 2.6 2.2 4.3 4.9 4.6" fill="none" stroke="#F4F7F3" stroke-width="2.2" stroke-linecap="round"/>',
 youtube:'<rect x="2.5" y="5.5" width="19" height="13" rx="4.2" fill="#F4F7F3" stroke="#0F2A33" stroke-width="2.2"/><path d="M10 9.2v5.6l4.8-2.8z" fill="#0F2A33"/>',
 liste:'<rect x="3" y="4" width="13" height="3.6" rx="1.4" fill="#F4F7F3" stroke="#0F2A33" stroke-width="2"/><rect x="3" y="10.2" width="9" height="3.6" rx="1.4" fill="#F4F7F3" stroke="#0F2A33" stroke-width="2"/><rect x="3" y="16.4" width="7" height="3.6" rx="1.4" fill="#F4F7F3" stroke="#0F2A33" stroke-width="2"/><circle cx="16.8" cy="15" r="3.6" fill="#F4F7F3" stroke="#0F2A33" stroke-width="2.2"/><path d="M19.4 17.6l2.4 2.4" stroke="#0F2A33" stroke-width="2.6" stroke-linecap="round"/>',
 pote:'<circle cx="8.5" cy="8" r="3.4" fill="#F4F7F3" stroke="#0F2A33" stroke-width="2.2"/><path d="M2.8 19.5c.4-3.6 2.6-5.6 5.7-5.6s5.3 2 5.7 5.6z" fill="#F4F7F3" stroke="#0F2A33" stroke-width="2.2" stroke-linejoin="round"/><circle cx="16.2" cy="8.8" r="2.9" fill="#F4F7F3" stroke="#0F2A33" stroke-width="2.2"/><path d="M15.4 13.9c3-.4 5.2 1.4 5.8 5.6h-5.3" fill="#F4F7F3" stroke="#0F2A33" stroke-width="2.2" stroke-linejoin="round"/>',
 autre:'<path d="M12 2.8l2.1 5.6 5.9.4-4.6 3.8 1.5 5.8L12 15.2l-4.9 3.2 1.5-5.8L4 8.8l5.9-.4z" fill="#F4F7F3" stroke="#0F2A33" stroke-width="2.2" stroke-linejoin="round"/>'
};
const scene=document.getElementById('scene'),grille=document.getElementById('grille');
const precision=document.getElementById('precision'),champ=document.getElementById('precision-champ');
const valider=document.getElementById('valider');
let choix=[],choisi=null,envoye=false,prime=0;
const lua=(nom,...a)=>{if(window.kaven&&typeof window.kaven[nom]==='function')window.kaven[nom](...a);};
const rgb=h=>{h=h.replace('#','');return [parseInt(h.slice(0,2),16),parseInt(h.slice(2,4),16),parseInt(h.slice(4,6),16)];};
const rgba=(h,a)=>{const c=rgb(h);return 'rgba('+c[0]+','+c[1]+','+c[2]+','+a+')';};
const clair=h=>{const c=rgb(h).map(v=>Math.round(v+(255-v)*.22));return 'rgb('+c.join(',')+')';};
const vars=h=>'--c:'+h+';--c14:'+rgba(h,.16)+';--c18:'+rgba(h,.2)+';--c30:'+rgba(h,.3)+';--c35:'+rgba(h,.38)+';--c60:'+rgba(h,.6)+';--c70:'+rgba(h,.72)+';--cclair:'+clair(h);
const fmt=n=>String(Math.round(n)).replace(/\B(?=(\d{3})+(?!\d))/g,' ');
function redim(){const s=Math.min(innerWidth/1920,innerHeight/1080);scene.style.transform='translate('+((innerWidth-1920*s)/2)+'px,'+((innerHeight-1080*s)/2)+'px) scale('+s+')';}
function choisir(i){
 if(envoye)return;const c=choix[i];if(!c)return;
 choisi=c;lua('son','choix');
 grille.querySelectorAll('.carte').forEach((el,k)=>el.classList.toggle('choisie',k===i));
 valider.disabled=false;
 if(c.champ){precision.style.cssText=vars(c.couleur);document.getElementById('precision-titre').textContent=c.champTitre;champ.placeholder=c.champ;champ.value='';precision.classList.add('visible');setTimeout(()=>champ.focus(),60);}
 else{precision.classList.remove('visible');champ.blur();}
}
function envoyer(){
 if(envoye||!choisi)return;envoye=true;valider.disabled=true;
 lua('repondre',choisi.id,choisi.champ?champ.value.trim().slice(0,40):'');
 if(window.kaven===undefined)setTimeout(()=>merci(prime),250);
}
function merci(montant){
 const t=document.getElementById('merci-texte');
 t.innerHTML=montant>0?'<em>+'+fmt(montant)+' $</em> viennent d\'arriver sur ton compte. Bon jeu à KAVEN !':'Bon jeu à KAVEN !';
 const e=document.getElementById('eclats');e.innerHTML='';
 const couleurs=['#FFD166','#7FE8DC','#F49AC1','#4EA8F0','#22C9BE','#F4F7F3'];
 for(let k=0;k<22;k++){const i=document.createElement('i');i.style.setProperty('--a',(k*360/22+Math.random()*12)+'deg');i.style.setProperty('--d',(150+Math.random()*120)+'px');i.style.setProperty('--r',Math.random());i.style.background=couleurs[k%couleurs.length];e.appendChild(i);}
 document.body.classList.add('remercie');lua('son','merci');
 setTimeout(fermer,2900);
}
function fermer(){document.body.classList.add('ferme');setTimeout(()=>lua('fermer'),300);}
function plusTard(){if(envoye)return;envoye=true;lua('passer');fermer();}
function ouvrir(cfg){
 choix=cfg.choix||[];prime=cfg.prime||0;
 grille.innerHTML=choix.map((c,i)=>'<div class="carte" style="'+vars(c.couleur)+';--i:'+i+'" data-i="'+i+'"><div class="icone"><svg viewBox="0 0 24 24">'+(ICONES[c.icone]||ICONES.autre)+'</svg></div><div class="touche">'+(i+1)+'</div><div class="coche"><div class="f petite"></div><div class="d petite"></div><svg viewBox="0 0 24 24"><path d="M5 12.5l4.2 4.2L19 7" fill="none" stroke="#0F2A33" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/></svg></div><div class="titre"></div><div class="detail"></div></div>').join('');
 grille.querySelectorAll('.carte').forEach((el,i)=>{el.querySelector('.titre').textContent=choix[i].titre;el.querySelector('.detail').textContent=choix[i].sous;el.addEventListener('click',()=>choisir(i));el.addEventListener('mouseenter',()=>lua('son','survol'));});
 document.getElementById('prime').style.display=prime>0?'':'none';
 document.getElementById('prime-montant').textContent='+'+fmt(prime)+' $';
 redim();requestAnimationFrame(()=>requestAnimationFrame(()=>document.body.classList.add('ouvert')));
}
valider.addEventListener('click',envoyer);
document.getElementById('plustard').addEventListener('click',plusTard);
champ.addEventListener('keydown',e=>{if(e.key==='Enter'){e.preventDefault();envoyer();}else if(e.key==='Escape'){e.preventDefault();plusTard();}e.stopPropagation();});
document.addEventListener('keydown',e=>{
 if(e.key==='Enter'){e.preventDefault();envoyer();}
 else if(e.key==='Escape'){e.preventDefault();plusTard();}
 else if(/^[1-9]$/.test(e.key)){choisir(Number(e.key)-1);}
});
addEventListener('resize',redim);redim();
window.KavenDecouverte={ouvrir,merci,fermer};
if(/[?&]apercu=1/.test(location.search)){
 document.body.classList.add('apercu');
 ouvrir({prime:10000,choix:[
  {id:'topserveurs',titre:'Top-Serveurs',sous:'Le classement des serveurs',couleur:'#FFD166',icone:'trophee'},
  {id:'tiktok',titre:'TikTok',sous:"Une vidéo m'a donné envie",couleur:'#F49AC1',icone:'tiktok'},
  {id:'youtube',titre:'YouTube',sous:'Une vidéo ou un live',couleur:'#F06A5A',icone:'youtube'},
  {id:'liste',titre:'La liste des serveurs',sous:'Dans le jeu, en cherchant un serveur',couleur:'#4EA8F0',icone:'liste'},
  {id:'pote',titre:'Un pote',sous:"On m'en a parlé",couleur:'#22C9BE',icone:'pote',champ:'Son pseudo, si tu veux',champTitre:'Qui ça ?'},
  {id:'autre',titre:'Autre chose',sous:'Discord, forum, pub…',couleur:'#B78CF2',icone:'autre',champ:'Dis-nous où, si tu veux',champTitre:'Où ça ?'}]});
}
})();
</script>
</body></html>
]==]


-- oink.industries
-- lua source: addons/lp_consultations/lua/lp_consultations/sh_formats.lua
local F={}
F.types={
    {"unique","Choix unique","Une réponse parmi plusieurs propositions.","check"},
    {"multiple","Choix multiples","Plusieurs réponses, avec une limite.","notes"},
    {"oui","Oui ou non","Une décision simple.","check"},
    {"etoiles","Satisfaction","Une à cinq étoiles.","star"},
    {"note","Note sur 10","Évaluer une nouveauté.","star"},
    {"suggestion","Appel à idées","Une proposition libre ou aucune idée.","chat"},
    {"image","Vote illustré","Une photo par réponse.","eye"},
    {"rang","Classement","Ordonner ses préférences.","notes"},
    {"serie","Questionnaire","Plusieurs questions avec les mêmes choix.","notes"},
    {"avis","Avis rapide","Cinq visages, du mécontent au ravi.","chat"}
}
F.fixes={oui={"Oui","Non"},etoiles={"1 étoile","2 étoiles","3 étoiles","4 étoiles","5 étoiles"},
    note={"1","2","3","4","5","6","7","8","9","10"},avis={"Très déçu","Déçu","Neutre","Content","Ravi"}}
F.cibles={"Tout le monde","Moins de 10 h","10 h et plus","100 h et plus","VIP","Staff","Métier","Organisation","Whitelist"}
F.decisions={"Consultation informative","Proposition retenue","Proposition refusée","En réflexion","En développement","Déjà disponible"}
F.statuts={"Nouvelle","À étudier","Retenue","En développement","Réalisée","Refusée","Doublon"}
F.modeles={
    {format="etoiles",titre="Comment évalues-tu la dernière mise à jour ?"},
    {format="serie",titre="Ton expérience en ville",questions={"L’accueil était-il clair ?","As-tu trouvé ton premier métier facilement ?"},choix={"Oui","Non"}},
    {format="multiple",titre="Quels événements aimerais-tu voir en ville ?",choix={"Course","Concert","Marché","Chasse au trésor"},maximum=2},
    {format="suggestion",titre="Que pourrait-on améliorer en ville ?"}
}
function F.index(liste,val)
    for i,v in ipairs(liste) do if v==val then return i end end
end
function F.type(id)
    for _,v in ipairs(F.types) do if v[1]==id then return v end end
end
return F


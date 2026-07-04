/***************************************************************************************************
* ANALYSE ÉPIDÉMIOLOGIQUE AVEC PostgreSQL
* Compatible PostgreSQL 12+
* Auteur : MUHINDO KISUMBA Abdiel
*
* Objectifs :
* - Surveillance des maladies
* - Détection des foyers épidémiques
* - Analyse temporelle
* - Analyse géographique
* - Analyse démographique
* - Taux de mortalité
* - Taux de guérison
* - Facteurs de risque
***************************************************************************************************/


/***************************************************************************************************
1. NOMBRE TOTAL DES CAS
***************************************************************************************************/

SELECT
    COUNT(*) AS total_cas
FROM CasEpidemie;


/***************************************************************************************************
2. CAS PAR MALADIE
***************************************************************************************************/

SELECT
    maladie,
    COUNT(*) AS nombre_cas
FROM CasEpidemie
GROUP BY maladie
ORDER BY nombre_cas DESC;


/***************************************************************************************************
3. CAS PAR PROVINCE
***************************************************************************************************/

SELECT
    province,
    COUNT(*) AS cas
FROM CasEpidemie
GROUP BY province
ORDER BY cas DESC;


/***************************************************************************************************
4. CAS PAR DISTRICT SANITAIRE
***************************************************************************************************/

SELECT
    district,
    COUNT(*) AS cas
FROM CasEpidemie
GROUP BY district
ORDER BY cas DESC;


/***************************************************************************************************
5. EVOLUTION JOURNALIÈRE
***************************************************************************************************/

SELECT
    date_confirmation,
    COUNT(*) AS nouveaux_cas
FROM CasEpidemie
GROUP BY date_confirmation
ORDER BY date_confirmation;


/***************************************************************************************************
6. EVOLUTION MENSUELLE
***************************************************************************************************/

SELECT

    DATE_TRUNC('month', date_confirmation) AS mois,

    COUNT(*) AS cas

FROM CasEpidemie

GROUP BY DATE_TRUNC('month', date_confirmation)

ORDER BY mois;


/***************************************************************************************************
7. EVOLUTION ANNUELLE
***************************************************************************************************/

SELECT

EXTRACT(YEAR FROM date_confirmation) AS annee,

COUNT(*) AS cas

FROM CasEpidemie

GROUP BY annee

ORDER BY annee;


/***************************************************************************************************
8. TAUX DE MORTALITÉ
***************************************************************************************************/

SELECT

ROUND(

100.0 *

SUM(CASE WHEN statut='Décédé' THEN 1 ELSE 0 END)

/COUNT(*)

,2) AS taux_mortalite

FROM CasEpidemie;


/***************************************************************************************************
9. TAUX DE GUÉRISON
***************************************************************************************************/

SELECT

ROUND(

100.0 *

SUM(CASE WHEN statut='Guéri' THEN 1 ELSE 0 END)

/COUNT(*)

,2) AS taux_guerison

FROM CasEpidemie;


/***************************************************************************************************
10. CAS ACTIFS
***************************************************************************************************/

SELECT

COUNT(*) AS cas_actifs

FROM CasEpidemie

WHERE statut='Actif';


/***************************************************************************************************
11. RÉPARTITION HOMMES/FEMMES
***************************************************************************************************/

SELECT

sexe,

COUNT(*) AS patients

FROM CasEpidemie

GROUP BY sexe;


/***************************************************************************************************
12. PYRAMIDE D'ÂGE
***************************************************************************************************/

SELECT

CASE

WHEN age<5 THEN '0-4'

WHEN age<15 THEN '5-14'

WHEN age<25 THEN '15-24'

WHEN age<35 THEN '25-34'

WHEN age<45 THEN '35-44'

WHEN age<55 THEN '45-54'

WHEN age<65 THEN '55-64'

ELSE '65+'

END AS tranche_age,

COUNT(*) AS patients

FROM CasEpidemie

GROUP BY tranche_age

ORDER BY tranche_age;


/***************************************************************************************************
13. CAS PAR HÔPITAL
***************************************************************************************************/

SELECT

hopital,

COUNT(*) AS cas

FROM CasEpidemie

GROUP BY hopital

ORDER BY cas DESC;


/***************************************************************************************************
14. MALADIES LES PLUS MORTELLES
***************************************************************************************************/

SELECT

maladie,

COUNT(*) FILTER (WHERE statut='Décédé') AS deces,

COUNT(*) AS cas,

ROUND(

100.0*

COUNT(*) FILTER (WHERE statut='Décédé')

/

COUNT(*)

,2) AS taux_mortalite

FROM CasEpidemie

GROUP BY maladie

ORDER BY taux_mortalite DESC;


/***************************************************************************************************
15. DÉTECTION DES FOYERS ÉPIDÉMIQUES
***************************************************************************************************/

SELECT

province,

district,

COUNT(*) AS cas

FROM CasEpidemie

GROUP BY province,district

HAVING COUNT(*)>=20

ORDER BY cas DESC;


/***************************************************************************************************
16. TOP 20 ZONES LES PLUS TOUCHÉES
***************************************************************************************************/

SELECT

province,

COUNT(*) AS cas

FROM CasEpidemie

GROUP BY province

ORDER BY cas DESC

LIMIT 20;


/***************************************************************************************************
17. CAS CHEZ LES ENFANTS
***************************************************************************************************/

SELECT

COUNT(*) AS enfants

FROM CasEpidemie

WHERE age<18;


/***************************************************************************************************
18. CAS CHEZ LES PERSONNES ÂGÉES
***************************************************************************************************/

SELECT

COUNT(*) AS personnes_agees

FROM CasEpidemie

WHERE age>=60;


/***************************************************************************************************
19. MOYENNE D'ÂGE DES PATIENTS
***************************************************************************************************/

SELECT

ROUND(AVG(age),2) AS moyenne_age

FROM CasEpidemie;


/***************************************************************************************************
20. DURÉE MOYENNE D'HOSPITALISATION
***************************************************************************************************/

SELECT

ROUND(

AVG(date_sortie-date_admission)

,2)

AS duree_moyenne

FROM CasEpidemie

WHERE date_sortie IS NOT NULL;


/***************************************************************************************************
21. CAS IMPORTÉS VS LOCAUX
***************************************************************************************************/

SELECT

origine_contamination,

COUNT(*) AS cas

FROM CasEpidemie

GROUP BY origine_contamination;


/***************************************************************************************************
22. FACTEURS DE RISQUE
***************************************************************************************************/

SELECT

facteur_risque,

COUNT(*) AS patients

FROM CasEpidemie

GROUP BY facteur_risque

ORDER BY patients DESC;


/***************************************************************************************************
23. TAUX D'HOSPITALISATION
***************************************************************************************************/

SELECT

ROUND(

100.0*

COUNT(*) FILTER (WHERE hospitalise=true)

/

COUNT(*)

,2)

AS taux_hospitalisation

FROM CasEpidemie;


/***************************************************************************************************
24. CAS PAR SEMAINE
***************************************************************************************************/

SELECT

DATE_TRUNC('week',date_confirmation) AS semaine,

COUNT(*) AS cas

FROM CasEpidemie

GROUP BY semaine

ORDER BY semaine;


/***************************************************************************************************
25. PIC ÉPIDÉMIQUE
***************************************************************************************************/

SELECT

date_confirmation,

COUNT(*) AS cas

FROM CasEpidemie

GROUP BY date_confirmation

ORDER BY cas DESC

LIMIT 1;


/***************************************************************************************************
26. DÉLAI MOYEN DE GUÉRISON
***************************************************************************************************/

SELECT

ROUND(

AVG(date_guerison-date_confirmation)

,2)

AS jours

FROM CasEpidemie

WHERE date_guerison IS NOT NULL;


/***************************************************************************************************
27. CAS PAR AGENT PATHOGÈNE
***************************************************************************************************/

SELECT

agent_pathogene,

COUNT(*) AS cas

FROM CasEpidemie

GROUP BY agent_pathogene

ORDER BY cas DESC;


/***************************************************************************************************
28. RECHERCHE DES CLUSTERS
***************************************************************************************************/

SELECT

province,

district,

DATE_TRUNC('week',date_confirmation) semaine,

COUNT(*) cas

FROM CasEpidemie

GROUP BY province,district,semaine

HAVING COUNT(*)>=10

ORDER BY cas DESC;


/***************************************************************************************************
29. INCIDENCE PAR 100 000 HABITANTS
***************************************************************************************************/

SELECT

p.province,

COUNT(c.id_cas) AS cas,

p.population,

ROUND(

(COUNT(c.id_cas)::numeric

/

p.population)

*100000

,2)

AS incidence

FROM Population p

LEFT JOIN CasEpidemie c

ON p.province=c.province

GROUP BY p.province,p.population

ORDER BY incidence DESC;


/***************************************************************************************************
30. TABLEAU DE BORD NATIONAL
***************************************************************************************************/

SELECT

COUNT(*) AS total,

COUNT(*) FILTER (WHERE statut='Guéri') AS gueris,

COUNT(*) FILTER (WHERE statut='Décédé') AS deces,

COUNT(*) FILTER (WHERE statut='Actif') AS actifs,

COUNT(DISTINCT province) AS provinces,

COUNT(DISTINCT maladie) AS maladies

FROM CasEpidemie;


/***************************************************************************************************
31. TOP 10 DES HÔPITAUX AVEC LE PLUS DE CAS
***************************************************************************************************/

SELECT

hopital,

COUNT(*) AS patients

FROM CasEpidemie

GROUP BY hopital

ORDER BY patients DESC

LIMIT 10;


/***************************************************************************************************
32. ANALYSE DES CO-MORBIDITÉS
***************************************************************************************************/

SELECT

comorbidite,

COUNT(*) AS patients

FROM CasEpidemie

GROUP BY comorbidite

ORDER BY patients DESC;


/***************************************************************************************************
33. PRÉVISION SIMPLE (MOYENNE MOBILE SUR 7 JOURS)
***************************************************************************************************/

SELECT

date_confirmation,

COUNT(*) AS cas,

AVG(COUNT(*))

OVER(

ORDER BY date_confirmation

ROWS BETWEEN 6 PRECEDING AND CURRENT ROW

) AS moyenne_mobile

FROM CasEpidemie

GROUP BY date_confirmation

ORDER BY date_confirmation;


/***************************************************************************************************
34. SURVEILLANCE DES RECHUTES
***************************************************************************************************/

SELECT

patient_id,

COUNT(*) AS episodes

FROM CasEpidemie

GROUP BY patient_id

HAVING COUNT(*)>1;


/***************************************************************************************************
35. IDENTIFICATION DES MALADIES ÉMERGENTES
***************************************************************************************************/

SELECT

maladie,

MIN(date_confirmation) AS premiere_detection,

COUNT(*) AS cas

FROM CasEpidemie

GROUP BY maladie

ORDER BY premiere_detection;
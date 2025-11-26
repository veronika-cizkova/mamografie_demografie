CREATE OR REPLACE TEMPORARY TABLE "demografie_nuts" AS
SELECT *
   ,CASE
      WHEN "uzemi_kod" LIKE '19' THEN '100'
      WHEN "uzemi_kod" LIKE '3085' THEN 'CZ052'
      WHEN "uzemi_kod" LIKE '3077' THEN 'CZ051'
      WHEN "uzemi_kod" LIKE '3026' THEN 'CZ020'
      WHEN "uzemi_kod" LIKE '3018' THEN 'CZ010'
      WHEN "uzemi_kod" LIKE '3034' THEN 'CZ031'
      WHEN "uzemi_kod" LIKE '3042' THEN 'CZ032'
      WHEN "uzemi_kod" LIKE '3051' THEN 'CZ041'
      WHEN "uzemi_kod" LIKE '3069' THEN 'CZ042'
      WHEN "uzemi_kod" LIKE '3115' AND "uzemi_typ" IN ('kraj') THEN 'CZ064'
      WHEN "uzemi_kod" LIKE '3093' THEN 'CZ053'
      WHEN "uzemi_kod" LIKE '3107' AND "uzemi_typ" IN ('kraj') THEN 'CZ063'
      WHEN "uzemi_kod" LIKE '3140' THEN 'CZ080'
      WHEN "uzemi_kod" LIKE '3123' THEN 'CZ071'
      WHEN "uzemi_kod" LIKE '3131' THEN 'CZ072'
      END AS "kraj_nuts_kod"
   , CASE
        WHEN "vekove_kategorie" LIKE '%a více%' THEN '85'
        ELSE LEFT("vekove_kategorie", 5)
    END AS VEK
FROM "final_demo"
;

CREATE OR REPLACE TABLE "demografie_pocet_zen" AS
SELECT "VEK", "kraj_nuts_kod", "uzemi_txt",  "rok"
   , SUM("hodnota") AS "pocet_zen"
FROM "demografie_nuts"
GROUP BY "VEK", "kraj_nuts_kod", "uzemi_txt", "rok"
HAVING "kraj_nuts_kod" IS NOT NULL
;

CREATE OR REPLACE TEMPORARY TABLE "mamografie_group" AS
SELECT "kraj_nuts_kod", "kraj_nazev", "vek_nazev", "rok"
       , SUM("pocet_vysetrenych") AS "pocet_vysetreni"
       , SUM("populace") AS "populace"
       , SUM("pocet_vysetreni01") AS "pocet_vysetreni_01"
       , SUM ("pocet_vysetreni03") AS "pocet_vysetreni_03"
       , SUM ("pocet_vysetreni_doplnujici") AS "pocet_vysetreni_doplnujici"
       , SUM ("pocet_uz") AS "pocet_uz"
       , SUM ("pocet_mamografii05") AS "pocet_mamografii05"
FROM "final_mamograficky_screening"
GROUP BY "kraj_nuts_kod", "vek_nazev", "rok", "kraj_nazev"
;

CREATE OR REPLACE TEMPORARY TABLE "mamografie_group_populace" AS
SELECT *
    , ("pocet_vysetreni"/"populace") * 100000 AS "pocet_vysetreni_na_100000_zen"
FROM "mamografie_group"
;

CREATE OR REPLACE TABLE "mamograficky_screening_demografie" AS
SELECT MG.*, DPZ."pocet_zen"
FROM "mamografie_group_populace" AS MG
LEFT JOIN "demografie_pocet_zen" AS DPZ ON DPZ."rok" = MG."rok" AND DPZ."kraj_nuts_kod" = MG."kraj_nuts_kod" AND DPZ.VEK = MG."vek_nazev"
;

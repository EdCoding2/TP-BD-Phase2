-- Eduola
-- Tests des vues, fonctions, declencheurs et procedures de la base Starplayers
-- A executer apres Donnees.sql. Le resultat attendu est en commentaire sous chaque test.
-- Les tests sont dans l'ordre : certains declencheurs et procedures modifient les donnees.

USE Starplayers;
GO





/* Vues */

PRINT '--- V1 : competitions de l''annee courante ---';
SELECT * FROM vCompetitionsAnneeCourante;
-- attendu en 2026 : 12 competitions (1 a 8 et 11 a 14). Les competitions 9 et 10 (2025) n'y sont pas.
-- (si execute en 2027 : competitions 15 et 16)

PRINT '--- V2 : joueurs sans equipe ---';
SELECT * FROM vJoueursSansEquipe;
-- attendu : 9 joueurs (11, 14, 15, 16, 17, 18, 19, 20, 21)

PRINT '--- V3 : equipes inscrites a aucune competition ---';
SELECT * FROM vEquipesNonInscrites;
-- attendu : Tokyo Ronin

PRINT '--- V4 : tournois avec plus de 3 competitions ---';
SELECT * FROM vTournoisPlusDe3Competitions;
-- attendu : Montreal Esports Open 2026 (5) et Classique des Fetes 2026 (4)
-- Coupe de Quebec 2026 a exactement 3 competitions, elle n'y est pas
GO





/* Fonctions scalaires */

PRINT '--- F1 : nombre de joueurs inscrits pendant une annee ---';
SELECT dbo.fnNbJoueursInscrits(2026) AS NbJoueurs2026;
-- attendu : 17 (10 joueurs des equipes 1, 2 et 3 + 7 joueurs inscrits seulement en solo)
-- Zephyr (2), Lynx (6) et Sabre (8) sont inscrits en solo ET avec leur equipe : comptes une seule fois
SELECT dbo.fnNbJoueursInscrits(2025) AS NbJoueurs2025;
-- attendu : 9

PRINT '--- F2 : moyenne d''inscriptions par competition ---';
SELECT dbo.fnMoyenneInscriptionsEquipes(0) AS MoyenneSolo;
-- attendu : 2.44 (22 inscriptions / 9 competitions solo)
SELECT dbo.fnMoyenneInscriptionsEquipes(1) AS MoyenneEquipe;
-- attendu : 1.43 (10 inscriptions / 7 competitions en equipe; les competitions 5 et 16 comptent pour 0)

PRINT '--- F3 : tournoi avec le plus d''inscriptions ---';
SELECT dbo.fnTournoiPlusInscriptions(2026) AS Tournoi2026;
-- attendu : Montreal Esports Open 2026 (13 inscriptions, contre 9 et 5 pour les autres)
SELECT dbo.fnTournoiPlusInscriptions(2025) AS Tournoi2025;
-- attendu : Paris Games Week Cup 2025
GO





/* Fonctions de table */

PRINT '--- F4 : membres d''une equipe ---';
SELECT * FROM fnMembresEquipe('Nordiques Esports');
-- attendu : Kraken, Zephyr, Nova, Blitz
SELECT * FROM fnMembresEquipe('Bleus de Paris');
-- attendu : Sabre, Mistral, Faucon

PRINT '--- F5 : nombre d''inscriptions d''un tournoi ---';
SELECT * FROM fnInscriptionsParTournoi(1);
-- attendu : Montreal Esports Open 2026, 13
SELECT * FROM fnInscriptionsParTournoi(5);
-- attendu : Tournoi d'hiver 2027, 0 (tournoi sans inscription)
GO





/* Declencheurs */

-- D3 : statistiques des inscriptions solo
PRINT '--- D3 : avant ---';
SELECT * FROM StatistiqueInscription;
-- attendu : 2025 = 3, 2026 = 19 (inscriptions solo de Donnees.sql)

-- 3 inscriptions en une seule instruction :
-- solo en 2026 (l'annee existe deja), solo en 2027 (nouvelle annee), equipe (ne compte pas)
INSERT INTO Inscription (CompetitionID, JoueurID, EquipeID)
VALUES
    (12, 15, NULL),
    (15, 11, NULL),
    (16, NULL, 4);

PRINT '--- D3 : apres ---';
SELECT * FROM StatistiqueInscription;
-- attendu : 2025 = 3, 2026 = 20, 2027 = 1
GO


-- D2 : changement de date d'une competition
PRINT '--- D2 : avant ---';
SELECT CompetitionID, COUNT(*) AS NbInscriptions
FROM Inscription
WHERE CompetitionID IN (6, 7, 8)
GROUP BY CompetitionID;
-- attendu : 6 = 4, 7 = 2, 8 = 3

-- une seule instruction, deux competitions :
-- la 6 change de date (2026-06-20 -> 2026-06-21), la 8 garde la meme date (2026-06-21)
UPDATE Competition
SET CompetitionDate = '2026-06-21'
WHERE CompetitionID IN (6, 8);

PRINT '--- D2 : apres ---';
SELECT CompetitionID, COUNT(*) AS NbInscriptions
FROM Inscription
WHERE CompetitionID IN (6, 7, 8)
GROUP BY CompetitionID;
-- attendu : 7 = 2, 8 = 3 (les inscriptions de la 6 sont retirees, celles de la 8 restent)
GO


-- D1 : suppression d'un joueur
PRINT '--- D1 : avant ---';
SELECT JoueurID, JoueurPseudo, EquipeID FROM Joueur WHERE JoueurID IN (4, 13);
-- attendu : Blitz (equipe 1) et Kitsune (equipe 4)

-- deux joueurs en une seule instruction
DELETE FROM Joueur WHERE JoueurID IN (4, 13);

PRINT '--- D1 : apres ---';
SELECT JoueurID, JoueurPseudo, EquipeID FROM Joueur WHERE JoueurID IN (4, 13);
-- attendu : aucune ligne
SELECT * FROM fnMembresEquipe('Nordiques Esports');
-- attendu : Kraken, Zephyr, Nova
GO

-- refuse : Kraken (1) est chef des Nordiques Esports
PRINT '--- D1 : suppression d''un chef (refuse) ---';
BEGIN TRY
    DELETE FROM Joueur WHERE JoueurID = 1;
END TRY
BEGIN CATCH
    PRINT 'Erreur : ' + ERROR_MESSAGE();
END CATCH;
GO

SELECT JoueurID, JoueurPseudo, EquipeID FROM Joueur WHERE JoueurID = 1;
-- attendu : Kraken est toujours la
GO





/* Procedures stockees */

-- psInscrireJoueurCompetition (joueur, competition)

-- accepte : Junior (18) est mineur avant le 2026-12-15, mais majeur le jour de la competition 11 (2026-12-19)
PRINT '--- P1 : accepte (Junior, competition 11) ---';
EXEC psInscrireJoueurCompetition 18, 11;
GO

-- accepte : Maverick (17) est deja inscrit le 2026-12-20, mais il est libre le 2026-12-19
PRINT '--- P1 : accepte (Maverick, competition 11) ---';
EXEC psInscrireJoueurCompetition 17, 11;
GO

-- refuse : le joueur n'existe pas
PRINT '--- P1.1 : joueur inexistant ---';
BEGIN TRY
    EXEC psInscrireJoueurCompetition 999, 11;
END TRY
BEGIN CATCH
    PRINT 'Erreur : ' + ERROR_MESSAGE();
END CATCH;
GO

-- refuse : la competition n'existe pas
PRINT '--- P1.1 : competition inexistante ---';
BEGIN TRY
    EXEC psInscrireJoueurCompetition 18, 999;
END TRY
BEGIN CATCH
    PRINT 'Erreur : ' + ERROR_MESSAGE();
END CATCH;
GO

-- refuse : la competition 13 (Valorant) est une competition en equipe
PRINT '--- P1.1 : competition en equipe ---';
BEGIN TRY
    EXEC psInscrireJoueurCompetition 18, 13;
END TRY
BEGIN CATCH
    PRINT 'Erreur : ' + ERROR_MESSAGE();
END CATCH;
GO

-- refuse : Recrue (19) a 17 ans le 2026-12-20, elle aura 18 ans le lendemain
PRINT '--- P1.2 : joueur mineur ---';
BEGIN TRY
    EXEC psInscrireJoueurCompetition 19, 12;
END TRY
BEGIN CATCH
    PRINT 'Erreur : ' + ERROR_MESSAGE();
END CATCH;
GO

-- refuse : Ghost (21) est deja inscrit en solo a la competition 12, le meme jour
PRINT '--- P1.3 : conflit d''horaire (solo) ---';
BEGIN TRY
    EXEC psInscrireJoueurCompetition 21, 14;
END TRY
BEGIN CATCH
    PRINT 'Erreur : ' + ERROR_MESSAGE();
END CATCH;
GO

-- refuse : l'equipe d'Orca (5), les Harfangs, est inscrite a la competition 13, le meme jour
PRINT '--- P1.3 : conflit d''horaire (equipe) ---';
BEGIN TRY
    EXEC psInscrireJoueurCompetition 5, 12;
END TRY
BEGIN CATCH
    PRINT 'Erreur : ' + ERROR_MESSAGE();
END CATCH;
GO

-- refuse : Banni (20) a recu un bannissement en 2026
PRINT '--- P1.4 : joueur banni ---';
BEGIN TRY
    EXEC psInscrireJoueurCompetition 20, 11;
END TRY
BEGIN CATCH
    PRINT 'Erreur : ' + ERROR_MESSAGE();
END CATCH;
GO

-- refuse : Tengu (14) n'a pas de machine enregistree pour le tournoi 4
PRINT '--- P1.5 : aucune machine ---';
BEGIN TRY
    EXEC psInscrireJoueurCompetition 14, 11;
END TRY
BEGIN CATCH
    PRINT 'Erreur : ' + ERROR_MESSAGE();
END CATCH;
GO

PRINT '--- P1 : inscriptions solo du tournoi 4 ---';
SELECT CompetitionID, JoueurID
FROM Inscription
WHERE CompetitionID IN (11, 12, 13, 14) AND JoueurID IS NOT NULL
ORDER BY CompetitionID, JoueurID;
-- attendu : 11 = 15, 17, 18 / 12 = 15, 16, 21 / 14 = 17 (aucun des cas refuses n'a ete ajoute)
GO


-- psAjouterJoueurEquipe (joueur, equipe)

-- accepte : Rafale (11, France) dans les Bleus de Paris (France), aucune competition le meme jour
PRINT '--- P2 : accepte (Rafale, Bleus de Paris) ---';
EXEC psAjouterJoueurEquipe 11, 3;
GO

-- refuse : le joueur n'existe pas
PRINT '--- P2.1 : joueur inexistant ---';
BEGIN TRY
    EXEC psAjouterJoueurEquipe 999, 3;
END TRY
BEGIN CATCH
    PRINT 'Erreur : ' + ERROR_MESSAGE();
END CATCH;
GO

-- refuse : l'equipe n'existe pas
PRINT '--- P2.1 : equipe inexistante ---';
BEGIN TRY
    EXEC psAjouterJoueurEquipe 16, 999;
END TRY
BEGIN CATCH
    PRINT 'Erreur : ' + ERROR_MESSAGE();
END CATCH;
GO

-- refuse : Sabre (8) fait deja partie des Bleus de Paris
PRINT '--- P2.1 : deja membre ---';
BEGIN TRY
    EXEC psAjouterJoueurEquipe 8, 3;
END TRY
BEGIN CATCH
    PRINT 'Erreur : ' + ERROR_MESSAGE();
END CATCH;
GO

-- refuse : Phoenix (15) vient de la Coree du Sud, Tokyo Ronin est une equipe du Japon
PRINT '--- P2.2 : nationalite differente ---';
BEGIN TRY
    EXEC psAjouterJoueurEquipe 15, 4;
END TRY
BEGIN CATCH
    PRINT 'Erreur : ' + ERROR_MESSAGE();
END CATCH;
GO

-- refuse : Ghost (21) est inscrit a la competition 12 le 2026-12-20,
-- les Harfangs (2) sont inscrits a la competition 13 le meme jour
PRINT '--- P2.3 : conflit d''horaire ---';
BEGIN TRY
    EXEC psAjouterJoueurEquipe 21, 2;
END TRY
BEGIN CATCH
    PRINT 'Erreur : ' + ERROR_MESSAGE();
END CATCH;
GO

PRINT '--- P2 : equipes apres les tests ---';
SELECT * FROM fnMembresEquipe('Bleus de Paris');
-- attendu : Sabre, Mistral, Faucon, Rafale
SELECT JoueurID, JoueurPseudo, EquipeID FROM Joueur WHERE JoueurID IN (15, 21);
-- attendu : EquipeID NULL pour les deux (refuses)
GO





/* Resultats finaux */

PRINT '--- Statistiques a la fin ---';
SELECT * FROM StatistiqueInscription;
-- attendu : 2025 = 3, 2026 = 22, 2027 = 1 (19 + 1 du test D3 + 2 de la procedure)

PRINT '--- Joueurs sans equipe a la fin ---';
SELECT * FROM vJoueursSansEquipe;
-- attendu : 8 joueurs (Rafale a maintenant une equipe)

PRINT '--- Inscriptions du tournoi 4 a la fin ---';
SELECT * FROM fnInscriptionsParTournoi(4);
-- attendu : Classique des Fetes 2026, 8
GO

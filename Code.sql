-- Eduola
-- Date de remise: 2 décembre.



/* 1 Creation de la base de donnees */

USE master;
GO

-- Voir si la BD existe deja; si elle existe, la supprimer.
-- SINGLE_USER : si la BD est en cours d'utilisation, la suppression echouerait.
IF EXISTS(
    SELECT 1
    FROM sys.databases
    WHERE name = N'Starplayers'
)
BEGIN
    ALTER DATABASE Starplayers
        SET SINGLE_USER
        WITH ROLLBACK IMMEDIATE;
    DROP DATABASE Starplayers;
END
GO


-- Dossier de l'instance plutot qu'un chemin ecrit en dur : le script fonctionne
-- sur n'importe quel serveur et les fichiers .mdf/.ldf sont supprimes avec la BD.
DECLARE @dossier NVARCHAR(260) =
    CAST(SERVERPROPERTY('InstanceDefaultDataPath') AS NVARCHAR(260));

DECLARE @sql NVARCHAR(MAX) = N'
CREATE DATABASE [Starplayers]
ON PRIMARY
(
    NAME = N''Starplayers'',
    FILENAME = N''' + @dossier + N'Starplayers.mdf'',
    SIZE = 8192KB,
    MAXSIZE = 512MB,
    FILEGROWTH = 8192KB
)
LOG ON
(
    NAME = N''Starplayers_log'',
    FILENAME = N''' + @dossier + N'Starplayers_log.ldf'',
    SIZE = 8192KB,
    MAXSIZE = 256MB,
    FILEGROWTH = 8192KB
);';

EXEC (@sql);
GO

USE Starplayers;
GO





/* 2 Creation des tables */

-- 1. Pays
CREATE TABLE Pays
(
    PaysID SMALLINT IDENTITY(1,1),
    PaysNom VARCHAR(100) NOT NULL,
    PaysCodeIso CHAR(2) NOT NULL
);
GO


-- 2. Entraineur
CREATE TABLE Entraineur
(
    EntraineurID INT IDENTITY(1,1),
    EntraineurNom VARCHAR(100) NOT NULL,
    EntraineurPrenom VARCHAR(100) NOT NULL
);
GO


-- 3. Organisateur
CREATE TABLE Organisateur
(
    OrganisateurID INT IDENTITY(1,1),
    OrganisateurNom VARCHAR(100) NOT NULL,
    OrganisateurPrenom VARCHAR(100) NOT NULL,
    OrganisateurCourriel VARCHAR(255) NOT NULL,
    OrganisateurTelephone VARCHAR(15) NULL
);
GO


-- 4. TypeEtablissement
CREATE TABLE TypeEtablissement
(
    TypeEtablissementID TINYINT IDENTITY(1,1),
    TypeEtablissementNom VARCHAR(100) NOT NULL
);
GO


-- 5. TypeJeu
CREATE TABLE TypeJeu
(
    TypeJeuID TINYINT IDENTITY(1,1),
    TypeJeuNom VARCHAR(100) NOT NULL
);
GO


-- 6. Compagnie (studio, editeur, fournisseur, commanditaire)
CREATE TABLE Compagnie
(
    CompagnieID INT IDENTITY(1,1),
    CompagnieNom VARCHAR(100) NOT NULL,
    PaysID SMALLINT NOT NULL
);
GO


-- 7. Joueur : le pays du joueur donne sa nationalite; EquipeID = son equipe
CREATE TABLE Joueur
(
    JoueurID INT IDENTITY(1,1),
    JoueurPseudo VARCHAR(100) NOT NULL,
    JoueurNom VARCHAR(100) NOT NULL,
    JoueurPrenom VARCHAR(100) NOT NULL,
    JoueurDateNaissance DATE NOT NULL,
    JoueurCourriel VARCHAR(255) NOT NULL,
    PaysID SMALLINT NOT NULL,
    EquipeID INT NULL
);
GO


-- 8. Equipe; La nationalite d'une equipe est celle de ses joueurs (pas de pays dans Equipe)
CREATE TABLE Equipe
(
    EquipeID INT IDENTITY(1,1),
    EquipeNom VARCHAR(100) NOT NULL,
    ChefID INT NOT NULL,
    EntraineurID INT NOT NULL,
    SponsorID INT NULL
);
GO


-- 9. Etablissement
CREATE TABLE Etablissement
(
    EtablissementID INT IDENTITY(1,1),
    EtablissementNom VARCHAR(100) NOT NULL,
    EtablissementAdresse VARCHAR(100) NOT NULL,
    EtablissementVille VARCHAR(100) NOT NULL,
    PaysID SMALLINT NOT NULL,
    TypeEtablissementID TINYINT NOT NULL
);
GO


-- 10. Tournoi
CREATE TABLE Tournoi
(
    TournoiID INT IDENTITY(1,1),
    TournoiNom VARCHAR(100) NOT NULL,
    TournoiDateDebut DATE NOT NULL,
    TournoiDateFin DATE NOT NULL,
    EtablissementID INT NOT NULL,
    OrganisateurID INT NOT NULL
);
GO


-- 11. Jeu : JeuEstEnEquipe = 1 (jeu d'equipe) ou 0 (jeu solo). Le type d'une competition (solo/equipe) se deduit de son jeu.
CREATE TABLE Jeu
(
    JeuID INT IDENTITY(1,1),
    JeuNom VARCHAR(100) NOT NULL,
    JeuAnneeParution SMALLINT NOT NULL,
    JeuEstEnEquipe BIT NOT NULL,
    TypeJeuID TINYINT NOT NULL,
    StudioID INT NOT NULL,
    EditeurID INT NOT NULL,
    FournisseurID INT NULL
);
GO


-- 12. Competition (une seule journee = une seule date)
CREATE TABLE Competition
(
    CompetitionID INT IDENTITY(1,1),
    CompetitionDate DATE NOT NULL,
    TournoiID INT NOT NULL,
    JeuID INT NOT NULL,
    LocalID INT NOT NULL
);
GO


-- 13. Local
CREATE TABLE [Local]
(
    LocalID INT IDENTITY(1,1),
    LocalNom VARCHAR(50) NOT NULL,
    LocalCapacite SMALLINT NULL,
    EtablissementID INT NOT NULL
);
GO


-- 14. Machine (numero de serie au format SP-0000-0000)
CREATE TABLE Machine
(
    MachineID INT IDENTITY(1,1),
    MachineNumeroSerie CHAR(12) NOT NULL,
    MachineProcesseur VARCHAR(35) NOT NULL,
    MachineGraphique VARCHAR(35) NOT NULL,
    MachineMemoire SMALLINT NOT NULL, -- en Go
    MachineSystemeExploitation VARCHAR(25) NOT NULL
);
GO


-- 15. EnregistrementMachine : machine enregistree par un joueur pour un tournoi
CREATE TABLE EnregistrementMachine
(
    TournoiID INT NOT NULL,
    JoueurID INT NOT NULL,
    MachineID INT NOT NULL
);
GO


-- 16. Infraction : avertissement, sanction (1 a 5 points) ou bannissement
CREATE TABLE Infraction
(
    InfractionID INT IDENTITY(1,1),
    InfractionDate DATE NOT NULL,
    InfractionDescription VARCHAR(200) NOT NULL,
    InfractionType VARCHAR(20) NOT NULL,
    InfractionPoints TINYINT NOT NULL,
    JoueurID INT NOT NULL,
    EquipeID INT NULL,
    CompetitionID INT NOT NULL
);
GO


-- 17. Inscription : solo (JoueurID) OU equipe (EquipeID).
CREATE TABLE Inscription
(
    InscriptionID INT IDENTITY(1,1),
    InscriptionDate DATE NOT NULL,
    InscriptionRangFinal SMALLINT NULL,
    CompetitionID INT NOT NULL,
    JoueurID INT NULL,
    EquipeID INT NULL
);
GO


-- 18. StatistiqueInscription : nombre d'inscriptions solo par annee (mise a jour par trStatsInscriptions)
CREATE TABLE StatistiqueInscription
(
    Annee SMALLINT NOT NULL,
    NbInscriptions INT NOT NULL
);
GO





/* 3 Ajout des contraintes et des relations */

-- Pays
ALTER TABLE Pays ADD
    CONSTRAINT PK_Pays PRIMARY KEY (PaysID),
    CONSTRAINT UQ_Pays_Nom UNIQUE (PaysNom),
    CONSTRAINT UQ_Pays_CodeIso UNIQUE (PaysCodeIso);

-- Entraineur
ALTER TABLE Entraineur ADD
    CONSTRAINT PK_Entraineur PRIMARY KEY (EntraineurID);

-- Organisateur
ALTER TABLE Organisateur ADD
    CONSTRAINT PK_Organisateur PRIMARY KEY (OrganisateurID),
    CONSTRAINT UQ_Organisateur_Courriel UNIQUE (OrganisateurCourriel);

-- TypeEtablissement
ALTER TABLE TypeEtablissement ADD
    CONSTRAINT PK_TypeEtablissement PRIMARY KEY (TypeEtablissementID);

-- TypeJeu
ALTER TABLE TypeJeu ADD
    CONSTRAINT PK_TypeJeu PRIMARY KEY (TypeJeuID);

-- Compagnie
ALTER TABLE Compagnie ADD
    CONSTRAINT PK_Compagnie PRIMARY KEY (CompagnieID),
    CONSTRAINT FK_Compagnie_Pays FOREIGN KEY (PaysID) REFERENCES Pays(PaysID);

-- Joueur
ALTER TABLE Joueur ADD
    CONSTRAINT PK_Joueur PRIMARY KEY (JoueurID),
    CONSTRAINT UQ_Joueur_Courriel UNIQUE (JoueurCourriel),
    CONSTRAINT CK_Joueur_DateNaissance CHECK (JoueurDateNaissance <= CAST(GETDATE() AS DATE)),
    CONSTRAINT FK_Joueur_Pays FOREIGN KEY (PaysID) REFERENCES Pays(PaysID);

-- Equipe
ALTER TABLE Equipe ADD
    CONSTRAINT PK_Equipe PRIMARY KEY (EquipeID),
    CONSTRAINT UQ_Equipe_Nom UNIQUE (EquipeNom),
    CONSTRAINT UQ_Equipe_Chef UNIQUE (ChefID),
    CONSTRAINT FK_Equipe_Chef FOREIGN KEY (ChefID) REFERENCES Joueur(JoueurID),
    CONSTRAINT FK_Equipe_Entraineur FOREIGN KEY (EntraineurID) REFERENCES Entraineur(EntraineurID),
    CONSTRAINT FK_Equipe_Sponsor FOREIGN KEY (SponsorID) REFERENCES Compagnie(CompagnieID);

-- Joueur -> Equipe
-- ajoutee ici car Joueur et Equipe se referencent l'une l'autre
ALTER TABLE Joueur ADD
    CONSTRAINT FK_Joueur_Equipe FOREIGN KEY (EquipeID) REFERENCES Equipe(EquipeID);

-- Etablissement
ALTER TABLE Etablissement ADD
    CONSTRAINT PK_Etablissement PRIMARY KEY (EtablissementID),
    CONSTRAINT FK_Etablissement_Pays FOREIGN KEY (PaysID) REFERENCES Pays(PaysID),
    CONSTRAINT FK_Etablissement_Type FOREIGN KEY (TypeEtablissementID) REFERENCES TypeEtablissement(TypeEtablissementID);

-- Tournoi
ALTER TABLE Tournoi ADD
    CONSTRAINT PK_Tournoi PRIMARY KEY (TournoiID),
    CONSTRAINT CK_Tournoi_Dates CHECK (TournoiDateFin >= TournoiDateDebut),
    CONSTRAINT FK_Tournoi_Etablissement FOREIGN KEY (EtablissementID) REFERENCES Etablissement(EtablissementID),
    CONSTRAINT FK_Tournoi_Organisateur FOREIGN KEY (OrganisateurID) REFERENCES Organisateur(OrganisateurID);

-- Jeu
ALTER TABLE Jeu ADD
    CONSTRAINT PK_Jeu PRIMARY KEY (JeuID),
    CONSTRAINT DF_Jeu_EstEnEquipe DEFAULT 0 FOR JeuEstEnEquipe,
    CONSTRAINT CK_Jeu_AnneeParution CHECK (JeuAnneeParution BETWEEN 1950 AND YEAR(GETDATE())),
    CONSTRAINT FK_Jeu_TypeJeu FOREIGN KEY (TypeJeuID) REFERENCES TypeJeu(TypeJeuID),
    CONSTRAINT FK_Jeu_Studio FOREIGN KEY (StudioID) REFERENCES Compagnie(CompagnieID),
    CONSTRAINT FK_Jeu_Editeur FOREIGN KEY (EditeurID) REFERENCES Compagnie(CompagnieID),
    CONSTRAINT FK_Jeu_Fournisseur FOREIGN KEY (FournisseurID) REFERENCES Compagnie(CompagnieID);

-- Local
ALTER TABLE [Local] ADD
    CONSTRAINT PK_Local PRIMARY KEY (LocalID),
    CONSTRAINT UQ_Local_Etablissement_Nom UNIQUE (EtablissementID, LocalNom),
    CONSTRAINT CK_Local_Capacite CHECK (LocalCapacite > 0),
    CONSTRAINT FK_Local_Etablissement FOREIGN KEY (EtablissementID) REFERENCES Etablissement(EtablissementID);

-- Competition
ALTER TABLE Competition ADD
    CONSTRAINT PK_Competition PRIMARY KEY (CompetitionID),
    CONSTRAINT FK_Competition_Tournoi FOREIGN KEY (TournoiID) REFERENCES Tournoi(TournoiID),
    CONSTRAINT FK_Competition_Jeu FOREIGN KEY (JeuID) REFERENCES Jeu(JeuID),
    CONSTRAINT FK_Competition_Local FOREIGN KEY (LocalID) REFERENCES [Local](LocalID);

-- Machine
ALTER TABLE Machine ADD
    CONSTRAINT PK_Machine PRIMARY KEY (MachineID),
    CONSTRAINT UQ_Machine_NumeroSerie UNIQUE (MachineNumeroSerie),
    CONSTRAINT CK_Machine_NumeroSerie CHECK (MachineNumeroSerie LIKE 'SP-[0-9][0-9][0-9][0-9]-[0-9][0-9][0-9][0-9]'),
    CONSTRAINT CK_Machine_Memoire CHECK (MachineMemoire > 0);

-- EnregistrementMachine; la cle composee (tournoi, joueur) = une seule machine par joueur et par tournoi
ALTER TABLE EnregistrementMachine ADD
    CONSTRAINT PK_EnregistrementMachine PRIMARY KEY (TournoiID, JoueurID),
    CONSTRAINT FK_EnregistrementMachine_Tournoi FOREIGN KEY (TournoiID) REFERENCES Tournoi(TournoiID),
    CONSTRAINT FK_EnregistrementMachine_Joueur FOREIGN KEY (JoueurID) REFERENCES Joueur(JoueurID),
    CONSTRAINT FK_EnregistrementMachine_Machine FOREIGN KEY (MachineID) REFERENCES Machine(MachineID);

-- Infraction; avertissement, sanction (1 a 5 points) ou bannissement
ALTER TABLE Infraction ADD
    CONSTRAINT PK_Infraction PRIMARY KEY (InfractionID),
    CONSTRAINT DF_Infraction_Date DEFAULT GETDATE() FOR InfractionDate,
    CONSTRAINT DF_Infraction_Points DEFAULT 0 FOR InfractionPoints,
    CONSTRAINT CK_Infraction_Type CHECK (InfractionType IN ('Avertissement', 'Sanction', 'Bannissement')),
    CONSTRAINT CK_Infraction_Points CHECK (
        (InfractionType = 'Sanction' AND InfractionPoints BETWEEN 1 AND 5)
        OR (InfractionType <> 'Sanction' AND InfractionPoints = 0)),
    CONSTRAINT FK_Infraction_Joueur FOREIGN KEY (JoueurID) REFERENCES Joueur(JoueurID),
    CONSTRAINT FK_Infraction_Equipe FOREIGN KEY (EquipeID) REFERENCES Equipe(EquipeID),
    CONSTRAINT FK_Infraction_Competition FOREIGN KEY (CompetitionID) REFERENCES Competition(CompetitionID);

-- Inscription; une inscription est soit solo (JoueurID), soit d'equipe (EquipeID)
ALTER TABLE Inscription ADD
    CONSTRAINT PK_Inscription PRIMARY KEY (InscriptionID),
    CONSTRAINT DF_Inscription_Date DEFAULT GETDATE() FOR InscriptionDate,
    CONSTRAINT CK_Inscription_JoueurOuEquipe CHECK (
        (JoueurID IS NOT NULL AND EquipeID IS NULL)
        OR (JoueurID IS NULL AND EquipeID IS NOT NULL)),
    CONSTRAINT CK_Inscription_Rang CHECK (InscriptionRangFinal > 0),
    CONSTRAINT FK_Inscription_Competition FOREIGN KEY (CompetitionID) REFERENCES Competition(CompetitionID),
    CONSTRAINT FK_Inscription_Joueur FOREIGN KEY (JoueurID) REFERENCES Joueur(JoueurID),
    CONSTRAINT FK_Inscription_Equipe FOREIGN KEY (EquipeID) REFERENCES Equipe(EquipeID);

-- StatistiqueInscription
ALTER TABLE StatistiqueInscription ADD
    CONSTRAINT PK_StatistiqueInscription PRIMARY KEY (Annee),
    CONSTRAINT DF_StatistiqueInscription_Nb DEFAULT 0 FOR NbInscriptions;

-- un joueur (ou une equipe) ne s'inscrit qu'une fois a la meme competition
-- (index filtres : un UNIQUE normal accepterait un seul NULL)
CREATE UNIQUE INDEX UQ_Inscription_Competition_Joueur
    ON Inscription(CompetitionID, JoueurID) WHERE JoueurID IS NOT NULL;
CREATE UNIQUE INDEX UQ_Inscription_Competition_Equipe
    ON Inscription(CompetitionID, EquipeID) WHERE EquipeID IS NOT NULL;
GO





/* 4 Vues */

-- V1 : toutes les competitions ayant lieu pendant l'annee courante
CREATE VIEW vCompetitionsAnneeCourante AS
SELECT
    c.CompetitionID,
    c.CompetitionDate,
    t.TournoiNom,
    j.JeuNom,
    l.LocalNom
FROM Competition AS c
INNER JOIN Tournoi AS t ON t.TournoiID = c.TournoiID
INNER JOIN Jeu AS j ON j.JeuID = c.JeuID
INNER JOIN [Local] AS l ON l.LocalID = c.LocalID
WHERE YEAR(c.CompetitionDate) = YEAR(GETDATE());
GO

-- V2 : tous les joueurs qui ne font partie d'aucune equipe
CREATE VIEW vJoueursSansEquipe AS
SELECT
    JoueurID,
    JoueurPseudo,
    JoueurNom,
    JoueurPrenom,
    JoueurCourriel
FROM Joueur
WHERE EquipeID IS NULL;
GO

-- V3 : toutes les equipes qui ne sont inscrites a aucune competition
CREATE VIEW vEquipesNonInscrites AS
SELECT
    e.EquipeID,
    e.EquipeNom
FROM Equipe AS e
WHERE NOT EXISTS
(
    SELECT 1
    FROM Inscription AS i
    WHERE i.EquipeID = e.EquipeID
);
GO

-- V4 : tous les tournois qui comprennent plus de trois competitions
CREATE VIEW vTournoisPlusDe3Competitions AS
SELECT
    t.TournoiID,
    t.TournoiNom,
    COUNT(*) AS NbCompetitions
FROM Tournoi AS t
INNER JOIN Competition AS c ON c.TournoiID = t.TournoiID
GROUP BY t.TournoiID, t.TournoiNom
HAVING COUNT(*) > 3;
GO





/* 5 Fonctions scalaires */
   
-- F1 : nombre de joueurs distincts inscrits a au moins une competition (en solo ou au sein d'une equipe) pendant l'annee recue
CREATE FUNCTION fnNbJoueursInscrits (@Annee INT)
RETURNS INT
AS
BEGIN
    DECLARE @resultat INT;

    SELECT @resultat = COUNT(*)
    FROM
    (
        -- joueurs inscrits en solo
        SELECT i.JoueurID
        FROM Inscription AS i
        INNER JOIN Competition AS c ON c.CompetitionID = i.CompetitionID
        WHERE i.JoueurID IS NOT NULL
          AND YEAR(c.CompetitionDate) = @Annee

        UNION   -- sans ALL : enleve les doublons

        -- joueurs inscrits par leur equipe
        SELECT j.JoueurID
        FROM Inscription AS i
        INNER JOIN Competition AS c ON c.CompetitionID = i.CompetitionID
        INNER JOIN Joueur AS j ON j.EquipeID = i.EquipeID
        WHERE i.EquipeID IS NOT NULL
          AND YEAR(c.CompetitionDate) = @Annee
    ) AS joueurs;

    RETURN @resultat;
END;
GO


-- F2 : moyenne du nombre d'inscriptions par competition, pour les competitions solo (0) ou en equipe (1).
-- Une competition sans inscription compte pour 0 (elle est comptee dans le nombre de competitions).
CREATE FUNCTION fnMoyenneInscriptionsEquipes (@EnEquipe BIT) -- 0 : solo; 1 : equipe
RETURNS DECIMAL(6,2)
AS
BEGIN
    DECLARE @nbCompetitions INT;
    DECLARE @nbInscriptions INT;
    DECLARE @resultat DECIMAL(6,2);

    -- nombre de competitions du type demande (avec ou sans inscriptions)
    SELECT @nbCompetitions = COUNT(*)
    FROM Competition AS c
    INNER JOIN Jeu AS j ON j.JeuID = c.JeuID
    WHERE j.JeuEstEnEquipe = @EnEquipe;

    -- nombre d'inscriptions a ces competitions
    SELECT @nbInscriptions = COUNT(*)
    FROM Inscription AS i
    INNER JOIN Competition AS c ON c.CompetitionID = i.CompetitionID
    INNER JOIN Jeu AS j ON j.JeuID = c.JeuID
    WHERE j.JeuEstEnEquipe = @EnEquipe;

    IF @nbCompetitions = 0
        SET @resultat = 0;
    ELSE
        -- CAST en decimal pour eviter la division entiere
        SET @resultat = CAST(@nbInscriptions AS DECIMAL(6,2)) / @nbCompetitions;

    RETURN @resultat;
END;
GO


-- F3 : nom du tournoi qui a le plus d'inscriptions pendant l'annee recue
-- (solo + equipes; une equipe compte pour une inscription)
CREATE FUNCTION fnTournoiPlusInscriptions (@Annee INT)
RETURNS VARCHAR(100)
AS
BEGIN
    DECLARE @resultat VARCHAR(100);

    SELECT TOP 1 @resultat = t.TournoiNom
    FROM Tournoi AS t
    INNER JOIN Competition AS c ON c.TournoiID = t.TournoiID
    INNER JOIN Inscription AS i ON i.CompetitionID = c.CompetitionID
    WHERE YEAR(c.CompetitionDate) = @Annee
    GROUP BY t.TournoiID, t.TournoiNom
    ORDER BY COUNT(*) DESC;

    RETURN @resultat;
END;
GO





/* 6 Fonctions de table */

-- F4 : les joueurs membres de l'equipe dont le nom est recu
CREATE FUNCTION fnMembresEquipe (@EquipeNom VARCHAR(100))
RETURNS TABLE
AS
RETURN
(
    SELECT j.JoueurID, j.JoueurPseudo, j.JoueurNom, j.JoueurPrenom, j.JoueurCourriel, e.EquipeNom
    FROM Joueur AS j
    INNER JOIN Equipe AS e ON e.EquipeID = j.EquipeID
    WHERE e.EquipeNom = @EquipeNom
);
GO


-- F5 : pour le tournoi recu (son id), son nom et son nombre d'inscriptions (0 si aucune inscription)
-- LEFT JOIN + COUNT(i.InscriptionID) : un tournoi sans inscription retourne 0 au lieu de rien
CREATE FUNCTION fnInscriptionsParTournoi (@TournoiID INT)
RETURNS TABLE
AS
RETURN
(
    SELECT t.TournoiID, t.TournoiNom, COUNT(i.InscriptionID) AS NombreInscriptions
    FROM Tournoi AS t
    LEFT JOIN Competition AS c ON c.TournoiID = t.TournoiID
    LEFT JOIN Inscription AS i ON i.CompetitionID = c.CompetitionID
    WHERE t.TournoiID = @TournoiID
    GROUP BY t.TournoiID, t.TournoiNom
);
GO





/* 7 Declencheurs */

-- D1 : lorsqu'un joueur est supprime, il est d'abord retire de son equipe, puis supprime.
-- INSTEAD OF : un AFTER DELETE ne s'execute pas si une cle etrangere bloque la suppression.
-- Un chef d'equipe est refuse : ChefID est obligatoire dans Equipe, il faut d'abord changer de chef.
CREATE TRIGGER trSupprimerJoueur
ON Joueur
INSTEAD OF DELETE
AS
BEGIN
    IF EXISTS (SELECT 1 FROM Equipe WHERE ChefID IN (SELECT JoueurID FROM deleted))
    BEGIN
        ROLLBACK TRANSACTION;
        THROW 50001, 'Impossible de supprimer un chef d''equipe. Il faut d''abord nommer un autre chef.', 1;
    END;

    -- retirer les joueurs de leur equipe
    UPDATE Joueur
    SET EquipeID = NULL
    WHERE JoueurID IN (SELECT JoueurID FROM deleted);

    -- supprimer les joueurs
    DELETE FROM Joueur
    WHERE JoueurID IN (SELECT JoueurID FROM deleted);
END;
GO


-- D2 : lorsque la date d'une competition est modifiee, toutes ses inscriptions (solo et equipes) sont retirees.
-- Aucun effet si la date reste la meme (on compare inserted et deleted).
-- Fonctionne aussi si plusieurs competitions sont modifiees en une seule instruction.
CREATE TRIGGER trModifierDateCompetition
ON Competition
AFTER UPDATE
AS
BEGIN
    DELETE FROM Inscription
    WHERE CompetitionID IN
    (
        SELECT i.CompetitionID
        FROM inserted AS i
        INNER JOIN deleted AS d ON d.CompetitionID = i.CompetitionID
        WHERE i.CompetitionDate <> d.CompetitionDate
    );
END;
GO


-- D3 : lorsqu'une inscription solo est ajoutee, le nombre d'inscriptions de l'annee
-- de la competition est augmente dans StatistiqueInscription (la ligne de l'annee est creee au besoin).
-- Fonctionne aussi si plusieurs inscriptions sont ajoutees en une seule instruction.
CREATE TRIGGER trStatsInscriptions
ON Inscription
AFTER INSERT
AS
BEGIN
    -- creer la ligne de l'annee si elle n'existe pas encore (NbInscriptions = 0 par defaut)
    INSERT INTO StatistiqueInscription (Annee)
    SELECT DISTINCT YEAR(c.CompetitionDate)
    FROM inserted AS i
    INNER JOIN Competition AS c ON c.CompetitionID = i.CompetitionID
    WHERE i.JoueurID IS NOT NULL
      AND YEAR(c.CompetitionDate) NOT IN (SELECT Annee FROM StatistiqueInscription);

    -- ajouter les nouvelles inscriptions solo au total de leur annee
    UPDATE StatistiqueInscription
    SET NbInscriptions = NbInscriptions +
    (
        SELECT COUNT(*)
        FROM inserted AS i
        INNER JOIN Competition AS c ON c.CompetitionID = i.CompetitionID
        WHERE i.JoueurID IS NOT NULL
          AND YEAR(c.CompetitionDate) = StatistiqueInscription.Annee
    )
    WHERE Annee IN
    (
        SELECT YEAR(c.CompetitionDate)
        FROM inserted AS i
        INNER JOIN Competition AS c ON c.CompetitionID = i.CompetitionID
        WHERE i.JoueurID IS NOT NULL
    );
END;
GO


	
/* 8 Procedures stockees */

-- P1 : inscrit un joueur a une competition solo.
-- Toutes les validations sont faites avant l'insertion; en cas de refus, THROW arrete la procedure.
CREATE PROCEDURE psInscrireJoueurCompetition
    @IdJoueur INT,
    @IdCompetition INT
AS
BEGIN
    DECLARE @Pseudo VARCHAR(100);
    DECLARE @DateNaissance DATE;
    DECLARE @EquipeID INT;
    DECLARE @DateCompetition DATE;
    DECLARE @TournoiID INT;
    DECLARE @EnEquipe BIT;

    -- 1. le joueur et la competition existent, et la competition est solo
    IF NOT EXISTS (SELECT 1 FROM Joueur WHERE JoueurID = @IdJoueur)
        THROW 50101, 'Inscription refusee : le joueur n''existe pas.', 1;

    IF NOT EXISTS (SELECT 1 FROM Competition WHERE CompetitionID = @IdCompetition)
        THROW 50102, 'Inscription refusee : la competition n''existe pas.', 1;

    SELECT @Pseudo = JoueurPseudo, @DateNaissance = JoueurDateNaissance, @EquipeID = EquipeID
    FROM Joueur
    WHERE JoueurID = @IdJoueur;

    SELECT @DateCompetition = c.CompetitionDate, @TournoiID = c.TournoiID, @EnEquipe = j.JeuEstEnEquipe
    FROM Competition AS c
    INNER JOIN Jeu AS j ON j.JeuID = c.JeuID
    WHERE c.CompetitionID = @IdCompetition;

    IF @EnEquipe = 1
        THROW 50103, 'Inscription refusee : cette competition est une competition en equipe.', 1;

    -- 2. le joueur a 18 ans le jour de la competition (date d'anniversaire exacte)
    IF DATEADD(YEAR, 18, @DateNaissance) > @DateCompetition
        THROW 50104, 'Inscription refusee : le joueur n''est pas majeur a la date de la competition.', 1;

    -- 3. conflit d'horaire : deja inscrit a la meme date, en solo ou avec son equipe
    IF EXISTS
    (
        SELECT 1
        FROM Inscription AS i
        INNER JOIN Competition AS c ON c.CompetitionID = i.CompetitionID
        WHERE c.CompetitionDate = @DateCompetition
          AND (i.JoueurID = @IdJoueur OR i.EquipeID = @EquipeID)
    )
        THROW 50105, 'Inscription refusee : le joueur est deja inscrit a une competition a cette date.', 1;

    -- 4. le joueur n'est pas banni pour l'annee de la competition
    IF EXISTS
    (
        SELECT 1
        FROM Infraction
        WHERE JoueurID = @IdJoueur
          AND InfractionType = 'Bannissement'
          AND YEAR(InfractionDate) = YEAR(@DateCompetition)
    )
        THROW 50106, 'Inscription refusee : le joueur est banni pour l''annee de la competition.', 1;

    -- 5. le joueur a une machine enregistree pour le tournoi de la competition
    IF NOT EXISTS
    (
        SELECT 1
        FROM EnregistrementMachine
        WHERE JoueurID = @IdJoueur
          AND TournoiID = @TournoiID
    )
        THROW 50107, 'Inscription refusee : le joueur n''a pas de machine enregistree pour ce tournoi.', 1;

    -- toutes les validations sont reussies
    INSERT INTO Inscription (CompetitionID, JoueurID)
    VALUES (@IdCompetition, @IdJoueur);

    PRINT 'Inscription reussie : ' + @Pseudo + ' est inscrit a la competition '
        + CAST(@IdCompetition AS VARCHAR(10)) + ' du ' + CONVERT(VARCHAR(10), @DateCompetition, 120) + '.';
END;
GO
   
-- P2 : ajoute un joueur a une equipe.
-- La nationalite de l'equipe est celle de ses joueurs (on prend le pays de son chef).
CREATE PROCEDURE psAjouterJoueurEquipe
    @IdJoueur INT,
    @IdEquipe INT
AS
BEGIN
    DECLARE @Pseudo VARCHAR(100);
    DECLARE @PaysJoueur SMALLINT;
    DECLARE @EquipeActuelle INT;
    DECLARE @EquipeNom VARCHAR(100);
    DECLARE @PaysEquipe SMALLINT;
    DECLARE @CompetitionDateSolo DATE;
    

    -- 1. le joueur et l'equipe existent, et le joueur n'est pas deja membre de l'equipe
    IF NOT EXISTS (SELECT 1 FROM Joueur WHERE JoueurID = @IdJoueur)
        THROW 50201, 'Ajout refuse : le joueur n''existe pas.', 1;

    IF NOT EXISTS (SELECT 1 FROM Equipe WHERE EquipeID = @IdEquipe)
        THROW 50202, 'Ajout refuse : l''equipe n''existe pas.', 1;

    SELECT @Pseudo = JoueurPseudo, @PaysJoueur = PaysID, @EquipeActuelle = EquipeID
    FROM Joueur
    WHERE JoueurID = @IdJoueur;

    IF @EquipeActuelle = @IdEquipe
        THROW 50203, 'Ajout refuse : le joueur fait deja partie de cette equipe.', 1;

    -- 2. le joueur a la meme nationalite que l'equipe
    SELECT @EquipeNom = e.EquipeNom, @PaysEquipe = j.PaysID
    FROM Equipe AS e
    INNER JOIN Joueur AS j ON j.JoueurID = e.ChefID
    WHERE e.EquipeID = @IdEquipe;

    IF @PaysJoueur <> @PaysEquipe
        THROW 50204, 'Ajout refuse : le joueur n''a pas la meme nationalite que l''equipe.', 1;

    -- 3. conflit d'horaire : une competition de l'equipe a lieu a une date ou le joueur est deja inscrit (en solo ou avec une autre equipe)
    SELECT @CompetitionDateSolo = c.CompetitionDate
    FROM Inscription AS i
    INNER JOIN Competition AS c ON c.CompetitionID = i.CompetitionID
    WHERE i.JoueurID = @IdJoueur
        OR i.EquipeID = @EquipeActuelle
    
    IF EXISTS
    (
        SELECT 1
        FROM Inscription AS ie
        INNER JOIN Competition AS ce ON ce.CompetitionID = ie.CompetitionID
        WHERE ie.EquipeID = @IdEquipe
          AND ce.CompetitionDate IN ( @CompetitionDateSolo )
    )
        THROW 50205, 'Ajout refuse : conflit d''horaire entre les competitions de l''equipe et celles du joueur.', 1;

    -- toutes les validations sont reussies
    UPDATE Joueur
    SET EquipeID = @IdEquipe
    WHERE JoueurID = @IdJoueur;

    PRINT 'Ajout reussi : ' + @Pseudo + ' fait maintenant partie de l''equipe ' + @EquipeNom + '.';
END;
GO





/* 9 Elements de securite */

-- Les connexions sont des objets du serveur : elles se gerent dans master.
USE master;
GO

-- Supprimer les connexions si elles existent deja (script reexecutable).
-- Les utilisateurs de la base ont deja ete supprimes avec l'ancienne base Starplayers.
IF EXISTS (SELECT 1 FROM sys.server_principals WHERE name = N'sp_Concepteur')
    DROP LOGIN sp_Concepteur;

IF EXISTS (SELECT 1 FROM sys.server_principals WHERE name = N'sp_Lecteur')
    DROP LOGIN sp_Lecteur;
GO

-- Connexions
CREATE LOGIN sp_Concepteur
    WITH PASSWORD = 'Sp_Conception1',
    DEFAULT_DATABASE = Starplayers;

CREATE LOGIN sp_Lecteur
    WITH PASSWORD = 'Sp_Lecture1',
    DEFAULT_DATABASE = Starplayers;
GO


-- sp_Concepteur : creer des bases de donnees sur le serveur (droit de niveau serveur)
GRANT CREATE ANY DATABASE TO sp_Concepteur;
GO


USE Starplayers;
GO

-- Utilisateurs de la base Starplayers
CREATE USER sp_Concepteur FOR LOGIN sp_Concepteur;
CREATE USER sp_Lecteur FOR LOGIN sp_Lecteur;
GO

-- sp_Concepteur : creer des tables dans Starplayers
-- (SQL Server demande aussi le droit ALTER sur le schema dans lequel la table est creee)
GRANT CREATE TABLE TO sp_Concepteur;
GRANT ALTER ON SCHEMA::dbo TO sp_Concepteur;

-- sp_Lecteur : consulter les vues (SELECT)
GRANT SELECT ON dbo.vCompetitionsAnneeCourante TO sp_Lecteur;
GRANT SELECT ON dbo.vJoueursSansEquipe TO sp_Lecteur;
GRANT SELECT ON dbo.vEquipesNonInscrites TO sp_Lecteur;
GRANT SELECT ON dbo.vTournoisPlusDe3Competitions TO sp_Lecteur;

-- sp_Lecteur : utiliser les fonctions scalaires (EXECUTE)
GRANT EXECUTE ON dbo.fnNbJoueursInscrits TO sp_Lecteur;
GRANT EXECUTE ON dbo.fnMoyenneInscriptionsEquipes TO sp_Lecteur;
GRANT EXECUTE ON dbo.fnTournoiPlusInscriptions TO sp_Lecteur;

-- sp_Lecteur : utiliser les fonctions de table (SELECT)
GRANT SELECT ON dbo.fnMembresEquipe TO sp_Lecteur;
GRANT SELECT ON dbo.fnInscriptionsParTournoi TO sp_Lecteur;
GO

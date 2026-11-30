-- Eduola
-- Saisie de donnees pour tester la base Starplayers
-- A executer apres le script de creation (la base doit etre vide, les ID commencent a 1)

USE Starplayers;
GO


-- Pays
INSERT INTO Pays (PaysNom, PaysCodeIso)
VALUES
    ('Canada', 'CA'),           -- 1
    ('France', 'FR'),           -- 2
    ('Japon', 'JP'),            -- 3
    ('Etats-Unis', 'US'),       -- 4
    ('Coree du Sud', 'KR');     -- 5


-- TypeEtablissement
INSERT INTO TypeEtablissement (TypeEtablissementNom)
VALUES
    ('Centre des congres'),     -- 1
    ('Arena'),                  -- 2
    ('Hotel');                  -- 3


-- TypeJeu
INSERT INTO TypeJeu (TypeJeuNom)
VALUES
    ('Tir a la premiere personne'),     -- 1
    ('MOBA'),                           -- 2
    ('Combat'),                         -- 3
    ('Strategie en temps reel'),        -- 4
    ('Sport');                          -- 5


-- Entraineur
INSERT INTO Entraineur (EntraineurNom, EntraineurPrenom)
VALUES
    ('Tremblay', 'Marc'),       -- 1
    ('Dubois', 'Claire'),       -- 2
    ('Tanaka', 'Kenji'),        -- 3
    ('Gagnon', 'Luc');          -- 4


-- Organisateur
INSERT INTO Organisateur (OrganisateurNom, OrganisateurPrenom, OrganisateurCourriel, OrganisateurTelephone)
VALUES
    ('Lavoie', 'Sophie', 'sophie.lavoie@starplayers.ca', '514-555-0101'),     -- 1
    ('Martin', 'Julien', 'julien.martin@starplayers.ca', NULL),               -- 2
    ('Roy', 'Isabelle', 'isabelle.roy@starplayers.ca', '418-555-0123');       -- 3


-- Compagnie (studios, editeurs, fournisseurs et commanditaires)
INSERT INTO Compagnie (CompagnieNom, PaysID)
VALUES
    ('Riot Games', 4),              -- 1
    ('Capcom', 3),                  -- 2
    ('Blizzard Entertainment', 4),  -- 3
    ('Psyonix', 4),                 -- 4
    ('Valve', 4),                   -- 5
    ('Epic Games', 4),              -- 6
    ('Bell', 1),                    -- 7
    ('Samsung', 5),                 -- 8
    ('Ubisoft', 2);                 -- 9


-- Jeu (JeuEstEnEquipe : 0 = solo, 1 = equipe)
INSERT INTO Jeu (JeuNom, JeuAnneeParution, JeuEstEnEquipe, TypeJeuID, StudioID, EditeurID, FournisseurID)
VALUES
    ('Street Fighter 6', 2023, 0, 3, 2, 2, 5),      -- 1 solo
    ('StarCraft II', 2010, 0, 4, 3, 3, NULL),       -- 2 solo
    ('Valorant', 2020, 1, 1, 1, 1, NULL),           -- 3 equipe
    ('League of Legends', 2009, 1, 2, 1, 1, NULL),  -- 4 equipe
    ('Rocket League', 2015, 1, 5, 4, 4, 6);         -- 5 equipe


-- Etablissement
INSERT INTO Etablissement (EtablissementNom, EtablissementAdresse, EtablissementVille, PaysID, TypeEtablissementID)
VALUES
    ('Palais des congres de Montreal', '1001 Place Jean-Paul-Riopelle', 'Montreal', 1, 1),     -- 1
    ('Centre Videotron', '250 Boulevard Wilfrid-Hamel', 'Quebec', 1, 2),                        -- 2
    ('Paris Expo Porte de Versailles', '1 Place de la Porte de Versailles', 'Paris', 2, 1);    -- 3


-- Local
INSERT INTO [Local] (LocalNom, LocalCapacite, EtablissementID)
VALUES
    ('Salle 210', 200, 1),      -- 1
    ('Salle 220', 150, 1),      -- 2
    ('Grand hall', 1500, 1),    -- 3
    ('Parterre', 5000, 2),      -- 4
    ('Salle VIP', 80, 2),       -- 5
    ('Hall 1', 3000, 3),        -- 6
    ('Hall 2', NULL, 3);        -- 7


-- Tournoi
INSERT INTO Tournoi (TournoiNom, TournoiDateDebut, TournoiDateFin, EtablissementID, OrganisateurID)
VALUES
    ('Montreal Esports Open 2026', '2026-03-13', '2026-03-15', 1, 1),   -- 1 (5 competitions)
    ('Coupe de Quebec 2026', '2026-06-20', '2026-06-21', 2, 2),         -- 2 (3 competitions)
    ('Paris Games Week Cup 2025', '2025-10-31', '2025-11-01', 3, 3),    -- 3 (annee 2025)
    ('Classique des Fetes 2026', '2026-12-19', '2026-12-20', 1, 1),     -- 4 (pour les procedures)
    ('Tournoi d''hiver 2027', '2027-01-16', '2027-01-17', 2, 2);        -- 5 (aucune inscription)


-- Competition
INSERT INTO Competition (CompetitionDate, TournoiID, JeuID, LocalID)
VALUES
    -- tournoi 1
    ('2026-03-13', 1, 1, 1),    -- 1  Street Fighter 6 (solo)
    ('2026-03-13', 1, 3, 3),    -- 2  Valorant (equipe)
    ('2026-03-14', 1, 2, 2),    -- 3  StarCraft II (solo)
    ('2026-03-14', 1, 4, 3),    -- 4  League of Legends (equipe)
    ('2026-03-15', 1, 5, 3),    -- 5  Rocket League (equipe) - aucune inscription
    -- tournoi 2
    ('2026-06-20', 2, 1, 5),    -- 6  Street Fighter 6 (solo)
    ('2026-06-20', 2, 4, 4),    -- 7  League of Legends (equipe)
    ('2026-06-21', 2, 2, 5),    -- 8  StarCraft II (solo)
    -- tournoi 3
    ('2025-10-31', 3, 1, 6),    -- 9  Street Fighter 6 (solo)
    ('2025-11-01', 3, 3, 7),    -- 10 Valorant (equipe)
    -- tournoi 4
    ('2026-12-19', 4, 1, 1),    -- 11 Street Fighter 6 (solo)
    ('2026-12-20', 4, 2, 2),    -- 12 StarCraft II (solo)
    ('2026-12-20', 4, 3, 3),    -- 13 Valorant (equipe)
    ('2026-12-20', 4, 1, 1),    -- 14 Street Fighter 6 (solo)
    -- tournoi 5
    ('2027-01-16', 5, 1, 4),    -- 15 Street Fighter 6 (solo)
    ('2027-01-17', 5, 4, 4);    -- 16 League of Legends (equipe)


-- Machine
INSERT INTO Machine (MachineNumeroSerie, MachineProcesseur, MachineGraphique, MachineMemoire, MachineSystemeExploitation)
VALUES
    ('SP-1001-0001', 'Intel Core i7-13700K', 'NVIDIA RTX 4070', 32, 'Windows 11'),        -- 1
    ('SP-1001-0002', 'Intel Core i9-13900K', 'NVIDIA RTX 4080', 32, 'Windows 11'),        -- 2
    ('SP-1001-0003', 'AMD Ryzen 7 7800X3D', 'NVIDIA RTX 4070 Ti', 32, 'Windows 11'),      -- 3
    ('SP-1001-0004', 'AMD Ryzen 5 7600X', 'AMD Radeon RX 7800 XT', 16, 'Windows 11'),     -- 4
    ('SP-1001-0005', 'Intel Core i5-13600K', 'NVIDIA RTX 4060', 16, 'Windows 10'),        -- 5
    ('SP-1001-0006', 'AMD Ryzen 9 7950X', 'NVIDIA RTX 4090', 64, 'Windows 11'),           -- 6
    ('SP-1002-0001', 'Intel Core i7-12700K', 'NVIDIA RTX 3080', 32, 'Windows 10'),        -- 7
    ('SP-1002-0002', 'AMD Ryzen 7 5800X', 'AMD Radeon RX 6800', 16, 'Windows 10');        -- 8


-- Joueur (sans equipe pour l'instant : Equipe a besoin d'un chef qui existe deja)
INSERT INTO Joueur (JoueurPseudo, JoueurNom, JoueurPrenom, JoueurDateNaissance, JoueurCourriel, PaysID)
VALUES
    ('Kraken', 'Bouchard', 'Alexis', '1998-04-12', 'alexis.bouchard@mail.com', 1),      -- 1  chef Nordiques
    ('Zephyr', 'Pelletier', 'Maxime', '2000-09-03', 'maxime.pelletier@mail.com', 1),    -- 2
    ('Nova', 'Cote', 'Emilie', '2001-01-25', 'emilie.cote@mail.com', 1),                -- 3
    ('Blitz', 'Morin', 'Samuel', '1999-07-30', 'samuel.morin@mail.com', 1),             -- 4
    ('Orca', 'Gauthier', 'Felix', '1997-11-02', 'felix.gauthier@mail.com', 1),          -- 5  chef Harfangs
    ('Lynx', 'Fortin', 'Jade', '2002-05-18', 'jade.fortin@mail.com', 1),                -- 6
    ('Pixel', 'Belanger', 'Olivier', '2003-02-14', 'olivier.belanger@mail.com', 1),     -- 7
    ('Sabre', 'Lefebvre', 'Hugo', '1999-03-21', 'hugo.lefebvre@mail.fr', 2),            -- 8
    ('Mistral', 'Moreau', 'Lea', '1998-08-09', 'lea.moreau@mail.fr', 2),                -- 9  chef Bleus de Paris
    ('Faucon', 'Girard', 'Lucas', '2000-12-01', 'lucas.girard@mail.fr', 2),             -- 10
    ('Rafale', 'Bernard', 'Chloe', '2001-06-06', 'chloe.bernard@mail.fr', 2),           -- 11 sans equipe
    ('Ronin', 'Sato', 'Haruto', '1996-10-10', 'haruto.sato@mail.jp', 3),                -- 12 chef Tokyo Ronin
    ('Kitsune', 'Suzuki', 'Yui', '1999-04-04', 'yui.suzuki@mail.jp', 3),                -- 13
    ('Tengu', 'Takahashi', 'Ren', '2000-01-15', 'ren.takahashi@mail.jp', 3),            -- 14 sans equipe
    ('Phoenix', 'Kim', 'Minjun', '1997-02-27', 'minjun.kim@mail.kr', 5),                -- 15 sans equipe
    ('Tigre', 'Lee', 'Seoyeon', '2002-08-19', 'seoyeon.lee@mail.kr', 5),                -- 16 sans equipe
    ('Maverick', 'Smith', 'Jake', '1995-12-12', 'jake.smith@mail.com', 4),              -- 17 sans equipe
    ('Junior', 'Lapointe', 'Thomas', '2008-12-15', 'thomas.lapointe@mail.com', 1),      -- 18 18 ans le 2026-12-15
    ('Recrue', 'Ouellet', 'Mia', '2008-12-21', 'mia.ouellet@mail.com', 1),              -- 19 18 ans le 2026-12-21
    ('Banni', 'Caron', 'Vincent', '1999-05-05', 'vincent.caron@mail.com', 1),           -- 20 banni en 2026
    ('Ghost', 'Paquette', 'Nathan', '2000-03-08', 'nathan.paquette@mail.com', 1);       -- 21 sans equipe


-- Equipe
INSERT INTO Equipe (EquipeNom, ChefID, EntraineurID, SponsorID)
VALUES
    ('Nordiques Esports', 1, 1, 7),     -- 1 (Canada)
    ('Les Harfangs', 5, 4, NULL),       -- 2 (Canada)
    ('Bleus de Paris', 9, 2, 9),        -- 3 (France)
    ('Tokyo Ronin', 12, 3, NULL);       -- 4 (Japon) - inscrite a aucune competition


-- Membres des equipes
UPDATE Joueur SET EquipeID = 1 WHERE JoueurID IN (1, 2, 3, 4);
UPDATE Joueur SET EquipeID = 2 WHERE JoueurID IN (5, 6, 7);
UPDATE Joueur SET EquipeID = 3 WHERE JoueurID IN (8, 9, 10);
UPDATE Joueur SET EquipeID = 4 WHERE JoueurID IN (12, 13);


-- EnregistrementMachine (une machine par joueur et par tournoi)
INSERT INTO EnregistrementMachine (TournoiID, JoueurID, MachineID)
VALUES
    -- tournoi 1
    (1, 6, 1), (1, 14, 2), (1, 15, 3), (1, 16, 4), (1, 17, 5), (1, 20, 6),
    -- tournoi 2
    (2, 2, 1), (2, 8, 2), (2, 12, 3), (2, 14, 4), (2, 15, 5), (2, 16, 6), (2, 17, 7),
    -- tournoi 3
    (3, 1, 1), (3, 14, 2), (3, 17, 3),
    -- tournoi 4 (le joueur 14 n'a pas de machine pour ce tournoi)
    (4, 5, 1), (4, 15, 2), (4, 16, 3), (4, 17, 4), (4, 18, 5), (4, 19, 6), (4, 20, 7), (4, 21, 8),
    -- tournoi 5
    (5, 11, 1);


-- Inscription solo (JoueurID)
-- un joueur n'a jamais deux competitions le meme jour (solo ou avec son equipe)
INSERT INTO Inscription (InscriptionDate, InscriptionRangFinal, CompetitionID, JoueurID)
VALUES
    -- competition 1 (2026-03-13)
    ('2026-02-10', 1, 1, 15), ('2026-02-11', 2, 1, 17), ('2026-02-12', 3, 1, 14), ('2026-02-15', 4, 1, 20),
    -- competition 3 (2026-03-14)
    ('2026-02-10', 1, 3, 16), ('2026-02-14', 2, 3, 6), ('2026-02-16', 3, 3, 15), ('2026-02-20', 4, 3, 20),
    -- competition 6 (2026-06-20)
    ('2026-05-01', 1, 6, 17), ('2026-05-02', 2, 6, 8), ('2026-05-03', 3, 6, 12), ('2026-05-10', 4, 6, 14),
    -- competition 8 (2026-06-21)
    ('2026-05-05', 1, 8, 2), ('2026-05-06', 2, 8, 16), ('2026-05-08', 3, 8, 15),
    -- competition 9 (2025-10-31)
    ('2025-09-15', 1, 9, 14), ('2025-09-20', 2, 9, 1), ('2025-10-01', 3, 9, 17),
    -- competitions du tournoi 4 (pas encore jouees, pas de rang)
    ('2026-11-15', NULL, 11, 15),
    ('2026-11-16', NULL, 12, 21), ('2026-11-18', NULL, 12, 16),
    ('2026-11-20', NULL, 14, 17);


-- Inscription d'equipe (EquipeID)
INSERT INTO Inscription (InscriptionDate, InscriptionRangFinal, CompetitionID, EquipeID)
VALUES
    -- competition 2 (Valorant, 2026-03-13)
    ('2026-02-01', 1, 2, 1), ('2026-02-02', 2, 2, 3), ('2026-02-05', 3, 2, 2),
    -- competition 4 (League of Legends, 2026-03-14)
    ('2026-02-03', 1, 4, 3), ('2026-02-04', 2, 4, 1),
    -- competition 7 (League of Legends, 2026-06-20)
    ('2026-05-01', 1, 7, 2), ('2026-05-04', 2, 7, 1),
    -- competition 10 (Valorant, 2025-11-01)
    ('2025-09-10', 1, 10, 3), ('2025-09-12', 2, 10, 2),
    -- competition 13 (Valorant, 2026-12-20)
    ('2026-11-10', NULL, 13, 2);


-- Infraction (1re = avertissement, 2e = sanction de 1 a 5 points, 3e = bannissement)
INSERT INTO Infraction (InfractionDate, InfractionDescription, InfractionType, InfractionPoints, JoueurID, EquipeID, CompetitionID)
VALUES
    ('2026-03-13', 'Comportement antisportif envers un adversaire', 'Avertissement', 0, 20, NULL, 1),
    ('2026-03-14', 'Utilisation d''un logiciel non autorise', 'Sanction', 3, 20, NULL, 3),
    ('2026-03-14', 'Recidive : triche pendant la competition', 'Bannissement', 0, 20, NULL, 3),
    ('2026-03-13', 'Retard au debut du match', 'Avertissement', 0, 7, 2, 2),
    ('2025-10-31', 'Langage inapproprie dans le clavardage', 'Avertissement', 0, 17, NULL, 9);
GO

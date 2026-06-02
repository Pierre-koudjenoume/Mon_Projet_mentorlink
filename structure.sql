-- ========================================================
-- NETTOYAGE DES TABLES (Ordre inverse des clés étrangères)
-- ========================================================
DROP TABLE IF EXISTS Messages;
DROP TABLE IF EXISTS Offres_Demandes;
DROP TABLE IF EXISTS Lacunes_Mentores;
DROP TABLE IF EXISTS Competences_Mentors;
DROP TABLE IF EXISTS Matieres;
DROP TABLE IF EXISTS Utilisateurs;

-- ========================================================
-- CRÉATION DES TABLES
-- ========================================================

-- 1. Table des Utilisateurs (Étudiants de l'IFRI)
CREATE TABLE IF NOT EXISTS Utilisateurs (
    id INT PRIMARY KEY AUTO_INCREMENT,
    nom VARCHAR(100) NOT NULL,
    prenom VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,  --email unique et obligatoire       
    telephone VARCHAR(20) UNIQUE NOT NULL,  --Numero de telephone unique et obligatoire   
    mot_de_passe VARCHAR(255) NOT NULL,   --mot de passe obligatoire (eventualite de meme mot de passe pour differents users)     
    filiere VARCHAR(100) NOT NULL,             
    niveau_etudes VARCHAR(50) NOT NULL,        
    photo_profil VARCHAR(255) DEFAULT NULL,    
    biographie TEXT DEFAULT NULL,              
    date_inscription TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 2. Table des Matières / Compétences académiques
CREATE TABLE IF NOT EXISTS Matieres (
    id INT PRIMARY KEY AUTO_INCREMENT,
    nom_matiere VARCHAR(100) NOT NULL UNIQUE   -- Évite qu'une matiere soit répétée
);

-- 3. Table de jointure pour avoir les compétences (Points forts des Mentors)
CREATE TABLE IF NOT EXISTS Competences_Mentors (
    id_utilisateur INT,
    id_matiere INT,
    PRIMARY KEY (id_utilisateur, id_matiere),
    CONSTRAINT fk_competences_utilisateur
        FOREIGN KEY (id_utilisateur) REFERENCES Utilisateurs(id)
        ON DELETE CASCADE                      -- Si l'utilisateur est supprimé, ses compétences aussi
        ON UPDATE CASCADE,                     --Pareil pour une modification
    CONSTRAINT fk_competences_matiere
        FOREIGN KEY (id_matiere) REFERENCES Matieres(id)
        ON DELETE CASCADE                      -- Si la matière est supprimée, la liaison disparaît
        ON UPDATE CASCADE                      --Pareil pour une modification
);

-- 4. Table de jointure pour avoir les lacunes (Besoins d'aide des Mentorés) Même principe que la table precedente
CREATE TABLE IF NOT EXISTS Lacunes_Mentores (
    id_utilisateur INT,
    id_matiere INT,
    PRIMARY KEY (id_utilisateur, id_matiere),
    CONSTRAINT fk_lacunes_utilisateur
        FOREIGN KEY (id_utilisateur) REFERENCES Utilisateurs(id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT fk_lacunes_matiere
        FOREIGN KEY (id_matiere) REFERENCES Matieres(id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

-- 5. Table des Offres et Demandes de Mentorat
CREATE TABLE IF NOT EXISTS Offres_Demandes (
    id INT PRIMARY KEY AUTO_INCREMENT,
    id_auteur INT NOT NULL,
    id_matiere INT NOT NULL,
    type_annonce ENUM('OFFRE', 'DEMANDE') NOT NULL, -- Seulement deux choix possibles
    disponibilites VARCHAR(255) NOT NULL,           -- Plage horaire
    format_mentorat ENUM('PRESENTIEL', 'EN_LIGNE', 'LES_DEUX') NOT NULL,      --Seulement trois possibilités
    date_publication TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_annonces_auteur
        FOREIGN KEY (id_auteur) REFERENCES Utilisateurs(id)
        ON DELETE CASCADE          --Si l'utilisateur est suprimmé, la demande ou l'offre aussi.
        ON UPDATE CASCADE,         --Pareil en cas de modifications
    CONSTRAINT fk_annonces_matiere
        FOREIGN KEY (id_matiere) REFERENCES Matieres(id)
        ON DELETE CASCADE       --Si la matiere est suprimmé, la demande ou l'offre aussi.
        ON UPDATE CASCADE       --Idem en cas de mdification
);

-- 6. Table de la Messagerie Instantanée
CREATE TABLE IF NOT EXISTS Messages (
    id INT PRIMARY KEY AUTO_INCREMENT,
    id_expediteur INT NULL,                    -- Devient NULL si le membre supprime son compte
    id_destinataire INT NULL,                  -- Permet de garder le message visible pour l'autre participant
    contenu_message TEXT NOT NULL,
    date_envoi TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_messages_expediteur
        FOREIGN KEY (id_expediteur) REFERENCES Utilisateurs(id)
        ON DELETE SET NULL                     -- Sécurité : Conserve le texte mais anonymise l'auteur supprimé
        ON UPDATE CASCADE,
    CONSTRAINT fk_messages_destinataire
        FOREIGN KEY (id_destinataire) REFERENCES Utilisateurs(id)
        ON DELETE SET NULL
        ON UPDATE CASCADE
);
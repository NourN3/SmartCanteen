CREATE TABLE utilisateur (
                             id BIGINT AUTO_INCREMENT PRIMARY KEY,
                             nom VARCHAR(100) NOT NULL,
                             email VARCHAR(150) NOT NULL UNIQUE,
                             mot_de_passe VARCHAR(255) NOT NULL,
                             user_role VARCHAR(20) NOT NULL,
                             actif BOOLEAN NOT NULL DEFAULT TRUE,
                             date_creation TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
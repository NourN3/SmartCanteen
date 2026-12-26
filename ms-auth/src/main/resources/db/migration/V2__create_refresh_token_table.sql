CREATE TABLE refresh_token (
                               id BIGINT AUTO_INCREMENT PRIMARY KEY,
                               token VARCHAR(500) NOT NULL UNIQUE,
                               utilisateur_id BIGINT NOT NULL UNIQUE,
                               date_expiration DATETIME NOT NULL,
                               revoked BOOLEAN NOT NULL DEFAULT FALSE,

                               CONSTRAINT fk_refresh_token_utilisateur
                                   FOREIGN KEY (utilisateur_id)
                                       REFERENCES utilisateur(id)
                                       ON DELETE CASCADE
);
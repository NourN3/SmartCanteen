CREATE TABLE disponibilite (
                               id BIGINT AUTO_INCREMENT PRIMARY KEY,
                               plat_id BIGINT NOT NULL,
                               date DATE NOT NULL,
                               quantite_prevue INT NOT NULL,
                               quantite_reservee INT NOT NULL DEFAULT 0,
                               quantite_validee INT NOT NULL,
                               quantite_preparee INT NOT NULL,

                               CONSTRAINT uk_disponibilite_plat_date
                                   UNIQUE (plat_id, date),

                               CONSTRAINT chk_quantite_prevue
                                   CHECK (quantite_prevue >= 0),

                               CONSTRAINT chk_quantite_reservee
                                   CHECK (quantite_reservee >= 0),

                               CONSTRAINT chk_quantite_validee
                                   CHECK (quantite_validee >= 0),

                               CONSTRAINT chk_quantite_preparee
                                   CHECK (quantite_preparee >= 0)
);

CREATE TABLE mouvement_disponibilite (
                                         id BIGINT AUTO_INCREMENT PRIMARY KEY,
                                         disponibilite_id BIGINT NOT NULL,
                                         type_mouvement VARCHAR(30) NOT NULL,
                                         quantite INT NOT NULL,
                                         date_mouvement DATETIME NOT NULL,

                                         CONSTRAINT fk_mouvement_disponibilite
                                             FOREIGN KEY (disponibilite_id)
                                                 REFERENCES disponibilite(id),

                                         CONSTRAINT chk_mouvement_quantite
                                             CHECK (quantite > 0)
);
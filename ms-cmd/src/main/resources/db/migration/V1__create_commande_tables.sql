CREATE TABLE commande (
                          id BIGINT AUTO_INCREMENT PRIMARY KEY,
                          client_id BIGINT NOT NULL,
                          date_commande DATETIME NOT NULL,
                          date_retrait DATE NOT NULL,
                          statut VARCHAR(20) NOT NULL,
                          montant_total DECIMAL(10,2) NOT NULL
);

CREATE TABLE ligne_commande (
                                id BIGINT AUTO_INCREMENT PRIMARY KEY,
                                commande_id BIGINT NOT NULL,
                                plat_id BIGINT NOT NULL,
                                nom_plat VARCHAR(255) NOT NULL,
                                prix_unitaire DECIMAL(10,2) NOT NULL,
                                quantite INT NOT NULL,

                                CONSTRAINT fk_ligne_commande
                                    FOREIGN KEY (commande_id)
                                        REFERENCES commande(id)
                                        ON DELETE CASCADE
);

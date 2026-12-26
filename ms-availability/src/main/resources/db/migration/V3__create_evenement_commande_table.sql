-- Table permettant de conserver les événements de commandes
-- reçus de manière asynchrone via RabbitMQ.

CREATE TABLE evenement_commande (
                                    id BIGINT AUTO_INCREMENT PRIMARY KEY,
                                    commande_id BIGINT NOT NULL,
                                    client_id BIGINT NOT NULL,
                                    date_retrait DATE NOT NULL,
                                    date_reception DATETIME NOT NULL
);
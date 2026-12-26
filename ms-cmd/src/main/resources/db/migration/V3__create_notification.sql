CREATE TABLE notification (
                              id BIGINT NOT NULL AUTO_INCREMENT,
                              client_id BIGINT NOT NULL,
                              menu_id BIGINT NOT NULL,
                              message VARCHAR(500) NOT NULL,
                              date_creation DATETIME NOT NULL,
                              lu BOOLEAN NOT NULL DEFAULT FALSE,

                              PRIMARY KEY (id)
);
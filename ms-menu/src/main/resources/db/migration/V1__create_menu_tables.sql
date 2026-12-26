
CREATE TABLE plat (
                      id BIGINT AUTO_INCREMENT PRIMARY KEY,
                      nom VARCHAR(100) NOT NULL,
                      description VARCHAR(500),
                      prix DECIMAL(10, 2) NOT NULL,
                      image VARCHAR(255),
                      actif BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE menu (
                      id BIGINT AUTO_INCREMENT PRIMARY KEY,
                      date DATE NOT NULL,
                      titre VARCHAR(100) NOT NULL,
                      statut VARCHAR(20) NOT NULL
);

CREATE TABLE menu_plat (
                           id BIGINT AUTO_INCREMENT PRIMARY KEY,
                           menu_id BIGINT NOT NULL,
                           plat_id BIGINT NOT NULL,

                           CONSTRAINT fk_menu_plat_menu
                               FOREIGN KEY (menu_id) REFERENCES menu(id),

                           CONSTRAINT fk_menu_plat_plat
                               FOREIGN KEY (plat_id) REFERENCES plat(id),

                           CONSTRAINT uk_menu_plat
                               UNIQUE (menu_id, plat_id)
);

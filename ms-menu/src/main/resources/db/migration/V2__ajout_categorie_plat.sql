ALTER TABLE plat
    ADD COLUMN categorie VARCHAR(30) NOT NULL DEFAULT 'PLAT_PRINCIPAL';

-- Vérifier les valeurs autorisées
ALTER TABLE plat
    ADD CONSTRAINT chk_plat_categorie
        CHECK (categorie IN (
                             'PLAT_PRINCIPAL',
                             'DESSERT',
                             'BOISSON',
                             'ACCOMPAGNEMENT'
            ));

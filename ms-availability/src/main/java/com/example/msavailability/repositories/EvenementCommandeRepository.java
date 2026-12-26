package com.example.msavailability.repositories;

import com.example.msavailability.entities.EvenementCommande;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface EvenementCommandeRepository
        extends JpaRepository<EvenementCommande, Long> {

    // Récupère les événements associés à une commande.
    List<EvenementCommande> findByCommandeId(Long commandeId);
}
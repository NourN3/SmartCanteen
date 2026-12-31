package com.example.mscmd.repositories;


import com.example.mscmd.entities.Commande;
import com.example.mscmd.entities.StatutCommande;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.time.LocalDate;
import java.util.List;

public interface CommandeRepository extends JpaRepository<Commande, Long> {

    List<Commande> findByClientId(Long clientId);

    List<Commande> findByDateRetrait(LocalDate dateRetrait);

    List<Commande> findByStatut(StatutCommande statut);

    List<Commande> findByClientIdAndDateRetrait(Long clientId, LocalDate dateRetrait);
    @Query("SELECT DISTINCT c.clientId FROM Commande c WHERE c.menuId = :menuId")
    List<Long> findDistinctClientIdsByMenuId(@Param("menuId") Long menuId);

    List<Commande> findByMenuIdAndStatut(Long menuId, StatutCommande statut);
}


package com.example.mscmd.repositories;


import com.example.mscmd.entities.LigneCommande;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface LigneCommandeRepository extends JpaRepository<LigneCommande, Long> {

    List<LigneCommande> findByCommande_Id(Long commandeId);
}

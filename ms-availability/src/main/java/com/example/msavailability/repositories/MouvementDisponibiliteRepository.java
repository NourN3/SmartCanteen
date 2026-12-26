package com.example.msavailability.repositories;

import com.example.msavailability.entities.MouvementDisponibilite;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface MouvementDisponibiliteRepository
        extends JpaRepository<MouvementDisponibilite, Long> {

    List<MouvementDisponibilite> findByDisponibilite_Id(Long disponibiliteId);
}
package com.example.msmenu.repositories;

import com.example.msmenu.entities.Menu;
import com.example.msmenu.entities.StatutMenu;
import org.springframework.data.jpa.repository.JpaRepository;

import java.time.LocalDate;
import java.util.List;
import java.util.Optional;

public interface MenuRepository extends JpaRepository<Menu, Long> {

    Optional<Menu> findByDate(LocalDate date);

    List<Menu> findByStatut(StatutMenu statut);
    boolean existsByDateAndIdNotAndStatutNot(
            LocalDate date,
            Long id,
            StatutMenu statut
    );

    boolean existsByDateAndStatutNot(
            LocalDate date,
            StatutMenu statut
    );}
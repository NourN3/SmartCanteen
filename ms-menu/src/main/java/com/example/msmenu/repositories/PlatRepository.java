package com.example.msmenu.repositories;

import com.example.msmenu.entities.Plat;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface PlatRepository extends JpaRepository<Plat, Long> {

    List<Plat> findByActifTrue();

    boolean existsByNomIgnoreCase(String nom);
}

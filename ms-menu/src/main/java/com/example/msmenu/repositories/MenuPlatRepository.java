package com.example.msmenu.repositories;

import com.example.msmenu.entities.MenuPlat;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface MenuPlatRepository extends JpaRepository<MenuPlat, Long> {

    List<MenuPlat> findByMenu_Id(Long menuId);

    boolean existsByMenu_IdAndPlat_Id(Long menuId, Long platId);

    void deleteByMenu_IdAndPlat_Id(Long menuId, Long platId);
}

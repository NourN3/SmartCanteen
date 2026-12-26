
package com.example.msmenu.services;

import com.example.msmenu.dto.MenuRequestDTO;
import com.example.msmenu.dto.MenuResponseDTO;

import java.time.LocalDate;
import java.util.List;

public interface MenuService {

    MenuResponseDTO creerMenu(MenuRequestDTO dto);

    List<MenuResponseDTO> getAllMenus();

    MenuResponseDTO getMenuById(Long id);

    MenuResponseDTO getMenuByDate(LocalDate date);

    MenuResponseDTO modifierMenu(Long id, MenuRequestDTO dto);

    MenuResponseDTO ajouterPlatAuMenu(Long menuId, Long platId);

    void retirerPlatDuMenu(Long menuId, Long platId);

    MenuResponseDTO publierMenu(Long id);

    MenuResponseDTO annulerMenu(Long id);

    void supprimerMenu(Long id);
}

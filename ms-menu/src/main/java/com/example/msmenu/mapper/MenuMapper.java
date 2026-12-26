package com.example.msmenu.mapper;

import com.example.msmenu.dto.MenuResponseDTO;
import com.example.msmenu.dto.PlatResponseDTO;
import com.example.msmenu.entities.Menu;
import com.example.msmenu.entities.MenuPlat;

import java.util.List;

public class MenuMapper {

    public static MenuResponseDTO toDTO(Menu menu, List<MenuPlat> menuPlats) {

        List<PlatResponseDTO> plats = menuPlats.stream()
                .map(menuPlat -> PlatMapper.toDTO(menuPlat.getPlat()))
                .toList();

        MenuResponseDTO dto = new MenuResponseDTO();

        dto.setId(menu.getId());
        dto.setDate(menu.getDate());
        dto.setTitre(menu.getTitre());
        dto.setStatut(menu.getStatut());
        dto.setPlats(plats);

        return dto;
    }
}

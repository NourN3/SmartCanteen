package com.example.msmenu.mapper;


import com.example.msmenu.dto.PlatResponseDTO;
import com.example.msmenu.entities.Plat;

public class PlatMapper {

    public static PlatResponseDTO toDTO(Plat plat) {

        PlatResponseDTO dto = new PlatResponseDTO();

        dto.setId(plat.getId());
        dto.setNom(plat.getNom());
        dto.setDescription(plat.getDescription());
        dto.setPrix(plat.getPrix());
        dto.setImage(plat.getImage());
        dto.setActif(plat.isActif());
        dto.setCategorie(plat.getCategorie());
        return dto;
    }
}


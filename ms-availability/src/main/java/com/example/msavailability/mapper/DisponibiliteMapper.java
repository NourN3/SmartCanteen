package com.example.msavailability.mapper;

import com.example.msavailability.dto.DisponibiliteRequestDTO;
import com.example.msavailability.dto.DisponibiliteResponseDTO;
import com.example.msavailability.entities.Disponibilite;

public class DisponibiliteMapper {

    // Convertir le DTO de creation en entite
    public static Disponibilite toEntity(DisponibiliteRequestDTO dto) {

        Disponibilite disponibilite = new Disponibilite();

        disponibilite.setPlatId(dto.getPlatId());
        disponibilite.setDate(dto.getDate());
        disponibilite.setQuantitePrevue(dto.getQuantitePrevue());

        // Valeurs initialisees automatiquement
        disponibilite.setQuantiteReservee(0);
        disponibilite.setQuantiteValidee(0);

        return disponibilite;
    }

    // Convertir l'entite en DTO de reponse
    public static DisponibiliteResponseDTO toDTO(Disponibilite disponibilite) {

        DisponibiliteResponseDTO dto = new DisponibiliteResponseDTO();

        dto.setId(disponibilite.getId());
        dto.setPlatId(disponibilite.getPlatId());
        dto.setDate(disponibilite.getDate());
        dto.setQuantitePrevue(disponibilite.getQuantitePrevue());
        dto.setQuantiteReservee(disponibilite.getQuantiteReservee());
        dto.setQuantiteValidee(disponibilite.getQuantiteValidee());

        return dto;
    }
}
package com.example.mscmd.mapper;


import com.example.mscmd.dto.LigneCommandeResponseDTO;
import com.example.mscmd.entities.LigneCommande;

import java.math.BigDecimal;

public class LigneCommandeMapper {

    public static LigneCommandeResponseDTO toDTO(LigneCommande ligne) {

        BigDecimal sousTotal = ligne.getPrixUnitaire()
                .multiply(BigDecimal.valueOf(ligne.getQuantite()));

        LigneCommandeResponseDTO dto = new LigneCommandeResponseDTO();

        dto.setId(ligne.getId());
        dto.setPlatId(ligne.getPlatId());
        dto.setNomPlat(ligne.getNomPlat());
        dto.setPrixUnitaire(ligne.getPrixUnitaire());
        dto.setQuantite(ligne.getQuantite());
        dto.setSousTotal(sousTotal);

        return dto;
    }
}

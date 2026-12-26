package com.example.mscmd.mapper;


import com.example.mscmd.dto.CommandeResponseDTO;
import com.example.mscmd.entities.Commande;

import java.util.stream.Collectors;

public class CommandeMapper {

    public static CommandeResponseDTO toDTO(Commande commande) {

        CommandeResponseDTO dto = new CommandeResponseDTO();

        dto.setId(commande.getId());
        dto.setClientId(commande.getClientId());
        dto.setDateCommande(commande.getDateCommande());
        dto.setDateRetrait(commande.getDateRetrait());
        dto.setStatut(commande.getStatut());
        dto.setMontantTotal(commande.getMontantTotal());

        dto.setLignes(
                commande.getLignes()
                        .stream()
                        .map(LigneCommandeMapper::toDTO)
                        .collect(Collectors.toList())
        );

        return dto;
    }
}

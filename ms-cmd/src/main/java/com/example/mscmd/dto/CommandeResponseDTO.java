package com.example.mscmd.dto;

import com.example.mscmd.entities.StatutCommande;
import lombok.Getter;
import lombok.Setter;
import lombok.NoArgsConstructor;
import lombok.AllArgsConstructor;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
public class CommandeResponseDTO {

    private Long id;
    private Long clientId;
    private LocalDateTime dateCommande;
    private LocalDate dateRetrait;
    private StatutCommande statut;
    private BigDecimal montantTotal;
    private List<LigneCommandeResponseDTO> lignes;
}

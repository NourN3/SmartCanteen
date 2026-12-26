package com.example.msavailability.dto;

import lombok.Getter;
import lombok.Setter;
import lombok.NoArgsConstructor;
import lombok.AllArgsConstructor;

import java.time.LocalDate;

// Represente les donnees retournees au frontend
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
public class DisponibiliteResponseDTO {

    private Long id;
    private Long platId;
    private LocalDate date;
    private Integer quantitePrevue;
    private Integer quantiteReservee;
    private Integer quantiteValidee;
}
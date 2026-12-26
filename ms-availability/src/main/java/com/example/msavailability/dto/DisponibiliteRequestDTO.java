package com.example.msavailability.dto;

import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotNull;
import lombok.Getter;
import lombok.Setter;
import lombok.NoArgsConstructor;
import lombok.AllArgsConstructor;

import java.time.LocalDate;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
public class DisponibiliteRequestDTO {

    @NotNull(message = "L'identifiant du plat est obligatoire")
    private Long platId;

    @NotNull(message = "La date est obligatoire")
    private LocalDate date;

    @NotNull(message = "La quantité prévue est obligatoire")
    @Min(value = 0, message = "La quantité prévue doit être positive ou nulle")
    private Integer quantitePrevue;
}
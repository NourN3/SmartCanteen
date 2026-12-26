package com.example.msmenu.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import jakarta.validation.constraints.Future;
import lombok.Getter;
import lombok.Setter;

import java.time.LocalDate;

@Getter
@Setter
public class MenuRequestDTO {

    @NotNull(message = "La date du menu est obligatoire")
    @Future(message = "La date du menu doit être ultérieure à aujourd'hui")
    private LocalDate date;

    @NotBlank(message = "Le titre du menu est obligatoire")
    @Size(max = 100, message = "Le titre ne doit pas dépasser 100 caractères")
    private String titre;
}

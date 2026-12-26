package com.example.msmenu.dto;


import com.example.msmenu.entities.CategoriePlat;
import jakarta.validation.constraints.*;
import lombok.Getter;
import lombok.Setter;

import java.math.BigDecimal;

@Getter
@Setter
public class PlatRequestDTO {

    @NotBlank(message = "Le nom est obligatoire")
    @Size(max = 100, message = "Le nom ne doit pas dépasser 100 caractères")
    private String nom;

    @Size(max = 500, message = "La description ne doit pas dépasser 500 caractères")
    private String description;

    @NotNull(message = "Le prix est obligatoire")
    @DecimalMin(value = "0.01", message = "Le prix doit être supérieur à zéro")
    @Digits(integer = 8, fraction = 2)
    private BigDecimal prix;

    private String image;

    private Boolean actif;
    @NotNull(message = "La catégorie est obligatoire")
    private CategoriePlat categorie;
}


package com.example.msmenu.dto;

import com.example.msmenu.entities.CategoriePlat;
import lombok.Getter;
import lombok.Setter;
import lombok.NoArgsConstructor;
import lombok.AllArgsConstructor;

import java.math.BigDecimal;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
public class PlatResponseDTO {

    private Long id;
    private String nom;
    private String description;
    private BigDecimal prix;
    private String image;
    private boolean actif;
    private CategoriePlat categorie;

}

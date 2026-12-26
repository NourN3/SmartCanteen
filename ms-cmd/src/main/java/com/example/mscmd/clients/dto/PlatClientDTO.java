package com.example.mscmd.clients.dto;


import lombok.Getter;
import lombok.Setter;
import lombok.NoArgsConstructor;
import lombok.AllArgsConstructor;

import java.math.BigDecimal;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
public class PlatClientDTO {

    private Long id;
    private String nom;
    private BigDecimal prix;
    private Boolean actif;
}

package com.example.mscmd.dto;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotEmpty;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Positive;
import lombok.Getter;
import lombok.Setter;
import lombok.NoArgsConstructor;
import lombok.AllArgsConstructor;

import java.util.List;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
public class CommandeRequestDTO {

    @NotNull(message = "Le menu est obligatoire")
    @Positive(message = "L'identifiant du menu doit être positif")
    private Long menuId;

    @NotEmpty(message = "La commande doit contenir au moins un plat")
    private List<@Valid LigneCommandeRequestDTO> lignes;
}

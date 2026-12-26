package com.example.msmenu.dto;

import com.example.msmenu.entities.StatutMenu;
import lombok.Getter;
import lombok.Setter;
import lombok.NoArgsConstructor;
import lombok.AllArgsConstructor;

import java.time.LocalDate;
import java.util.List;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
public class MenuResponseDTO {

    private Long id;
    private LocalDate date;
    private String titre;
    private StatutMenu statut;
    private List<PlatResponseDTO> plats;
}

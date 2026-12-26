package com.example.msavailability.events;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.time.LocalDate;
import java.util.List;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
public class CommandeCreeeEvent {

    private Long commandeId;
    private Long clientId;
    private LocalDate dateRetrait;
    private List<LigneCommandeEvent> lignes;
}

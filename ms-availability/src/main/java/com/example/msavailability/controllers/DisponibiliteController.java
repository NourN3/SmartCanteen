package com.example.msavailability.controllers;

import com.example.msavailability.dto.DisponibiliteRequestDTO;
import com.example.msavailability.dto.DisponibiliteResponseDTO;
import com.example.msavailability.entities.MouvementDisponibilite;
import com.example.msavailability.services.DisponibiliteService;

import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;

import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDate;
import java.util.List;

@RestController
@RequestMapping("/api/availabilities")
@RequiredArgsConstructor
public class DisponibiliteController {

    private final DisponibiliteService disponibiliteService;

    // Creer une disponibilite
    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public DisponibiliteResponseDTO creerDisponibilite(
            @Valid @RequestBody DisponibiliteRequestDTO dto) {
        return disponibiliteService.creerDisponibilite(dto);
    }

    // Modifier la quantité prévue
    @PutMapping("/{id}/quantite-prevue")
    public DisponibiliteResponseDTO modifierQuantitePrevue(
            @PathVariable Long id,
            @RequestParam Integer quantitePrevue) {

        return disponibiliteService.modifierQuantitePrevue(
                id, quantitePrevue
        );
    }

    // Recuperer toutes les disponibilites
    @GetMapping
    public List<DisponibiliteResponseDTO> getAllDisponibilites() {
        return disponibiliteService.getAllDisponibilites();
    }

    // Recuperer une disponibilite par ID
    @GetMapping("/{id}")
    public DisponibiliteResponseDTO getDisponibiliteById(@PathVariable Long id) {
        return disponibiliteService.getDisponibiliteById(id);
    }

    // Recuperer les disponibilites par date
    @GetMapping("/date/{date}")
    public List<DisponibiliteResponseDTO> getDisponibilitesByDate(
            @PathVariable LocalDate date) {
        return disponibiliteService.getDisponibilitesByDate(date);
    }

    // Recuperer les disponibilites d'un plat
    @GetMapping("/plat/{platId}")
    public List<DisponibiliteResponseDTO> getDisponibilitesByPlat(
            @PathVariable Long platId) {
        return disponibiliteService.getDisponibilitesByPlat(platId);
    }

    // Recuperer la disponibilite d'un plat a une date precise
    @GetMapping("/plat/{platId}/date/{date}")
    public DisponibiliteResponseDTO getDisponibiliteByPlatAndDate(
            @PathVariable Long platId,
            @PathVariable LocalDate date) {
        return disponibiliteService.getDisponibiliteByPlatAndDate(platId, date);
    }

    // Valider la quantite prevue
    @PatchMapping("/{id}/validate")
    public DisponibiliteResponseDTO validerDisponibilite(
            @PathVariable Long id,
            @RequestParam Integer quantiteValidee) {
        return disponibiliteService.validerDisponibilite(id, quantiteValidee);
    }
    @GetMapping("/{id}/history")
    public List<MouvementDisponibilite> getHistorique(@PathVariable Long id) {
        return disponibiliteService.getHistorique(id);
    }
    //Réserver une quantité
    @PostMapping("/reserve")
    public DisponibiliteResponseDTO reserverDisponibilite(
            @RequestParam Long platId,
            @RequestParam LocalDate date,
            @RequestParam Integer quantite) {

        return disponibiliteService.reserverDisponibilite(
                platId, date, quantite
        );
    }
    //Restituer une quantité après annulation
    @PutMapping("/cancel-reservation")
    public DisponibiliteResponseDTO annulerReservation(
            @RequestParam Long platId,
            @RequestParam LocalDate date,
            @RequestParam Integer quantite) {

        return disponibiliteService.annulerReservation(
                platId, date, quantite
        );
    }
}
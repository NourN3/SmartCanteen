package com.example.msavailability.services;

import com.example.msavailability.dto.DisponibiliteRequestDTO;
import com.example.msavailability.dto.DisponibiliteResponseDTO;
import com.example.msavailability.entities.MouvementDisponibilite;

import java.time.LocalDate;
import java.util.List;

public interface DisponibiliteService {

    DisponibiliteResponseDTO creerDisponibilite(DisponibiliteRequestDTO dto);

    List<DisponibiliteResponseDTO> getAllDisponibilites();

    DisponibiliteResponseDTO getDisponibiliteById(Long id);

    List<DisponibiliteResponseDTO> getDisponibilitesByDate(LocalDate date);

    List<DisponibiliteResponseDTO> getDisponibilitesByPlat(Long platId);

    DisponibiliteResponseDTO getDisponibiliteByPlatAndDate(Long platId, LocalDate date);

    DisponibiliteResponseDTO validerDisponibilite(Long id, Integer quantiteValidee);

    List<MouvementDisponibilite> getHistorique(Long disponibiliteId);
    DisponibiliteResponseDTO reserverDisponibilite(Long platId, LocalDate date, Integer quantite);
    DisponibiliteResponseDTO annulerReservation(Long platId, LocalDate date, Integer quantite);
    DisponibiliteResponseDTO modifierQuantitePrevue(Long id, Integer quantitePrevue);
}
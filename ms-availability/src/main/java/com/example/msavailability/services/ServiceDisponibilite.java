package com.example.msavailability.services;

import com.example.msavailability.dto.DisponibiliteRequestDTO;
import com.example.msavailability.dto.DisponibiliteResponseDTO;
import com.example.msavailability.entities.Disponibilite;
import com.example.msavailability.entities.MouvementDisponibilite;
import com.example.msavailability.entities.TypeMouvement;
import com.example.msavailability.exceptions.BusinessException;
import com.example.msavailability.exceptions.ResourceNotFoundException;
import com.example.msavailability.mapper.DisponibiliteMapper;
import com.example.msavailability.repositories.DisponibiliteRepository;
import com.example.msavailability.repositories.MouvementDisponibiliteRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.util.List;

@Service
@RequiredArgsConstructor
@Transactional
public class ServiceDisponibilite implements DisponibiliteService {

    private final DisponibiliteRepository disponibiliteRepository;
    private final MouvementDisponibiliteRepository mouvementDisponibiliteRepository;

    @Override
    public DisponibiliteResponseDTO creerDisponibilite(DisponibiliteRequestDTO dto) {

        if (disponibiliteRepository.existsByPlatIdAndDate(dto.getPlatId(), dto.getDate())) {
            throw new BusinessException(
                    "Une disponibilité existe déjà pour ce plat à cette date."
            );
        }

        Disponibilite disponibilite = DisponibiliteMapper.toEntity(dto);
        Disponibilite saved = disponibiliteRepository.save(disponibilite);

        MouvementDisponibilite mouvement = new MouvementDisponibilite();
        mouvement.setDisponibilite(saved);
        mouvement.setTypeMouvement(TypeMouvement.INITIALISATION);
        mouvement.setQuantite(saved.getQuantitePrevue());

        mouvementDisponibiliteRepository.save(mouvement);

        return DisponibiliteMapper.toDTO(saved);
    }
    @Override
    @Transactional
    public DisponibiliteResponseDTO modifierQuantitePrevue(
            Long id, Integer quantitePrevue) {

        Disponibilite disponibilite = disponibiliteRepository
                .findByIdForUpdate(id)
                .orElseThrow(() -> new ResourceNotFoundException(
                        "Disponibilité introuvable."
                ));

        if (quantitePrevue == null || quantitePrevue < 0) {
            throw new BusinessException(
                    "La quantité prévue doit être positive ou nulle."
            );
        }

        if (quantitePrevue < disponibilite.getQuantiteReservee()) {
            throw new BusinessException(
                    "La quantité prévue ne peut pas être inférieure aux quantités réservées."
            );
        }

        disponibilite.setQuantitePrevue(quantitePrevue);

        Disponibilite saved = disponibiliteRepository.save(disponibilite);

        MouvementDisponibilite mouvement = new MouvementDisponibilite();
        mouvement.setDisponibilite(saved);
        mouvement.setTypeMouvement(TypeMouvement.AJUSTEMENT);
        mouvement.setQuantite(quantitePrevue);

        mouvementDisponibiliteRepository.save(mouvement);

        return DisponibiliteMapper.toDTO(saved);
    }
    @Override
    @Transactional(readOnly = true)
    public List<DisponibiliteResponseDTO> getAllDisponibilites() {
        return disponibiliteRepository.findAll()
                .stream()
                .map(DisponibiliteMapper::toDTO)
                .toList();
    }

    @Override
    @Transactional(readOnly = true)
    public DisponibiliteResponseDTO getDisponibiliteById(Long id) {

        Disponibilite disponibilite = disponibiliteRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException(
                        "Disponibilité introuvable."
                ));

        return DisponibiliteMapper.toDTO(disponibilite);
    }

    @Override
    @Transactional(readOnly = true)
    public List<DisponibiliteResponseDTO> getDisponibilitesByDate(LocalDate date) {
        return disponibiliteRepository.findByDate(date)
                .stream()
                .map(DisponibiliteMapper::toDTO)
                .toList();
    }

    @Override
    @Transactional(readOnly = true)
    public List<DisponibiliteResponseDTO> getDisponibilitesByPlat(Long platId) {
        return disponibiliteRepository.findByPlatId(platId)
                .stream()
                .map(DisponibiliteMapper::toDTO)
                .toList();
    }

    @Override
    @Transactional(readOnly = true)
    public DisponibiliteResponseDTO getDisponibiliteByPlatAndDate(
            Long platId, LocalDate date) {

        Disponibilite disponibilite = disponibiliteRepository
                .findByPlatIdAndDate(platId, date)
                .orElseThrow(() -> new ResourceNotFoundException(
                        "Disponibilité introuvable pour ce plat et cette date."
                ));

        return DisponibiliteMapper.toDTO(disponibilite);
    }


    @Override
    @Transactional
    public DisponibiliteResponseDTO validerDisponibilite(
            Long id, Integer quantiteValidee) {

        Disponibilite disponibilite = disponibiliteRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException(
                        "Disponibilité introuvable."
                ));

        if (quantiteValidee == null || quantiteValidee < 0) {
            throw new BusinessException(
                    "La quantité validée doit être positive ou nulle."
            );
        }

        if (quantiteValidee < disponibilite.getQuantiteReservee()) {
            throw new BusinessException(
                    "La quantité validée ne peut pas être inférieure aux quantités déjà réservées."
            );
        }

        disponibilite.setQuantiteValidee(quantiteValidee);

        Disponibilite saved = disponibiliteRepository.save(disponibilite);

        MouvementDisponibilite mouvement = new MouvementDisponibilite();
        mouvement.setDisponibilite(saved);
        mouvement.setTypeMouvement(TypeMouvement.AJUSTEMENT);
        mouvement.setQuantite(quantiteValidee);

        mouvementDisponibiliteRepository.save(mouvement);

        return DisponibiliteMapper.toDTO(saved);
    }

    @Override
    @Transactional(readOnly = true)
    public List<MouvementDisponibilite> getHistorique(Long disponibiliteId) {

        if (!disponibiliteRepository.existsById(disponibiliteId)) {
            throw new ResourceNotFoundException(
                    "Disponibilité introuvable."
            );
        }

        return mouvementDisponibiliteRepository
                .findByDisponibilite_Id(disponibiliteId);
    }


    @Override
    @Transactional
    public DisponibiliteResponseDTO reserverDisponibilite(
            Long platId, LocalDate date, Integer quantite) {

        if (quantite == null || quantite <= 0) {
            throw new BusinessException(
                    "La quantité doit être supérieure à zéro."
            );
        }

        // Récupérer la disponibilité avec un verrouillage en base
        Disponibilite disponibilite = disponibiliteRepository
                .findByPlatIdAndDateForUpdate(platId, date)
                .orElseThrow(() -> new ResourceNotFoundException(
                        "Disponibilité introuvable."
                ));

        // Vérifier la quantité réellement disponible
        int quantiteDisponible = disponibilite.getQuantitePrevue()
                - disponibilite.getQuantiteReservee();

        if (quantite > quantiteDisponible) {
            throw new BusinessException(
                    "Quantité insuffisante. Quantité disponible : "
                            + quantiteDisponible
            );
        }

        // Mettre à jour la quantité réservée
        disponibilite.setQuantiteReservee(
                disponibilite.getQuantiteReservee() + quantite
        );

        Disponibilite saved = disponibiliteRepository.save(disponibilite);

        // Enregistrer le mouvement de réservation
        MouvementDisponibilite mouvement = new MouvementDisponibilite();
        mouvement.setDisponibilite(saved);
        mouvement.setTypeMouvement(TypeMouvement.RESERVATION);
        mouvement.setQuantite(quantite);

        mouvementDisponibiliteRepository.save(mouvement);

        return DisponibiliteMapper.toDTO(saved);
    }


    @Override
    @Transactional
    public DisponibiliteResponseDTO annulerReservation(
            Long platId, LocalDate date, Integer quantite) {

        if (quantite == null || quantite <= 0) {
            throw new BusinessException(
                    "La quantité doit être supérieure à zéro."
            );
        }

        // Verrouiller la disponibilité pendant la transaction
        Disponibilite disponibilite = disponibiliteRepository
                .findByPlatIdAndDateForUpdate(platId, date)
                .orElseThrow(() -> new ResourceNotFoundException(
                        "Disponibilité introuvable."
                ));

        // Vérifier que la quantité à annuler est bien réservée
        if (quantite > disponibilite.getQuantiteReservee()) {
            throw new BusinessException(
                    "Impossible d'annuler : quantité supérieure à la quantité réservée."
            );
        }

        // Diminuer la quantité réservée
        disponibilite.setQuantiteReservee(
                disponibilite.getQuantiteReservee() - quantite
        );

        Disponibilite saved = disponibiliteRepository.save(disponibilite);

        // Enregistrer le mouvement d'annulation
        MouvementDisponibilite mouvement = new MouvementDisponibilite();
        mouvement.setDisponibilite(saved);
        mouvement.setTypeMouvement(TypeMouvement.ANNULATION);
        mouvement.setQuantite(quantite);

        mouvementDisponibiliteRepository.save(mouvement);

        return DisponibiliteMapper.toDTO(saved);
    }

}

package com.example.mscmd.services;

import com.example.mscmd.clients.AvailabilityClient;
import com.example.mscmd.clients.MenuClient;
import com.example.mscmd.clients.dto.DisponibiliteClientDTO;
import com.example.mscmd.clients.dto.MenuClientDTO;
import com.example.mscmd.clients.dto.PlatClientDTO;
import com.example.mscmd.dto.CommandeRequestDTO;
import com.example.mscmd.dto.CommandeResponseDTO;
import com.example.mscmd.dto.LigneCommandeRequestDTO;
import com.example.mscmd.entities.Commande;
import com.example.mscmd.entities.LigneCommande;
import com.example.mscmd.entities.StatutCommande;
import com.example.mscmd.events.CommandeCreeeEvent;
import com.example.mscmd.events.CommandeEventPublisher;
import com.example.mscmd.events.LigneCommandeEvent;
import com.example.mscmd.exceptions.BusinessException;
import com.example.mscmd.exceptions.ResourceNotFoundException;
import com.example.mscmd.mapper.CommandeMapper;
import com.example.mscmd.repositories.CommandeRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.util.ArrayList;
import java.util.List;
import java.util.stream.Collectors;
@Slf4j
@Service
@RequiredArgsConstructor
public class ServiceCommande implements CommandeService {

    private final CommandeRepository commandeRepository;
    private final MenuClient menuClient;
    private final AvailabilityClient availabilityClient;
    private final CommandeEventPublisher commandeEventPublisher;


    // Annulation automatique des commandes après annulation d'un menu
    @Override
    @Transactional
    public List<Long> annulerCommandesParMenu(Long menuId) {

        log.info("=== ANNULATION DU MENU {} ===", menuId);

        List<Commande> commandes =
                commandeRepository.findByMenuIdAndStatut(
                        menuId,
                        StatutCommande.CONFIRMEE
                );

        log.info("Nombre de commandes trouvées : {}", commandes.size());

        List<Long> clients = new ArrayList<>();

        for (Commande commande : commandes) {

            log.info("Commande trouvée : ID={}, MenuID={}, Statut={}",
                    commande.getId(),
                    commande.getMenuId(),
                    commande.getStatut());

            for (LigneCommande ligne : commande.getLignes()) {
                availabilityClient.annulerReservation(
                        ligne.getPlatId(),
                        commande.getDateRetrait(),
                        ligne.getQuantite()
                );
            }

            commande.setStatut(StatutCommande.ANNULEE);
            commandeRepository.save(commande);

            log.info("Commande {} passée au statut ANNULEE", commande.getId());

            if (!clients.contains(commande.getClientId())) {
                clients.add(commande.getClientId());
            }
        }

        log.info("=== FIN ANNULATION MENU {} ===", menuId);

        return clients;
    }
    // Récupérer une commande par son ID
    @Override
    @Transactional(readOnly = true)
    public CommandeResponseDTO getCommandeById(
            Long id, Long userId, String role) {

        Commande commande = commandeRepository.findById(id)
                .orElseThrow(() ->
                        new ResourceNotFoundException("Commande introuvable"));

        if ("CLIENT".equals(role)
                && !commande.getClientId().equals(userId)) {
            throw new BusinessException(
                    "Vous n'êtes pas autorisé à consulter cette commande");
        }

        return CommandeMapper.toDTO(commande);
    }

    // Récupérer les commandes d'un client
    @Override
    @Transactional(readOnly = true)
    public List<CommandeResponseDTO> getCommandesByClient(
            Long clientId, Long userId, String role) {

        if ("CLIENT".equals(role) && !clientId.equals(userId)) {
            throw new BusinessException(
                    "Vous n'êtes pas autorisé à consulter ces commandes");
        }

        return commandeRepository.findByClientId(clientId)
                .stream()
                .map(CommandeMapper::toDTO)
                .collect(Collectors.toList());
    }

    // Récupérer toutes les commandes
    @Override
    @Transactional(readOnly = true)
    public List<CommandeResponseDTO> getAllCommandes() {

        return commandeRepository.findAll()
                .stream()
                .map(CommandeMapper::toDTO)
                .collect(Collectors.toList());
    }

    // Récupérer et vérifier le menu par son ID
    private MenuClientDTO verifierMenu(Long menuId) {

        MenuClientDTO menu = menuClient.getMenuById(menuId);

        if (menu == null) {
            throw new ResourceNotFoundException("Menu introuvable");
        }

        if (!"PUBLIE".equals(menu.getStatut())) {
            throw new BusinessException("Le menu n'est pas publié");
        }

        if (menu.getDate() == null) {
            throw new BusinessException(
                    "La date du menu n'est pas définie");
        }

        return menu;
    }

    // Vérifier que le plat appartient au menu et qu'il est actif
    private PlatClientDTO verifierPlat(
            MenuClientDTO menu, Long platId) {

        return menu.getPlats()
                .stream()
                .filter(plat -> plat.getId().equals(platId))
                .filter(plat -> Boolean.TRUE.equals(plat.getActif()))
                .findFirst()
                .orElseThrow(() ->
                        new BusinessException(
                                "Le plat " + platId
                                        + " n'existe pas dans le menu ou est désactivé"));
    }

    // Vérifier la disponibilité d'un plat
    private void verifierDisponibilite(
            Long platId, LocalDate date, Integer quantiteDemandee) {

        DisponibiliteClientDTO disponibilite =
                availabilityClient.getDisponibilite(platId, date);

        if (disponibilite == null) {
            throw new BusinessException(
                    "Aucune disponibilité configurée pour ce plat");
        }

        int quantiteDisponible =
                disponibilite.getQuantitePrevue()
                        - disponibilite.getQuantiteReservee();

        if (quantiteDemandee > quantiteDisponible) {
            throw new BusinessException(
                    "Quantité insuffisante pour le plat " + platId);
        }
    }

    // Créer une commande à partir d'un menu

    @Override
    @Transactional
    public CommandeResponseDTO creerCommande(
            Long clientId, CommandeRequestDTO request) {

        System.out.println("========== DEBUT CREATION COMMANDE ==========");
        System.out.println("Client ID : " + clientId);
        System.out.println("Menu ID : " + request.getMenuId());

        // 1. Récupérer le menu
        System.out.println("ETAPE 1 : Recuperation du menu");

        MenuClientDTO menu = verifierMenu(request.getMenuId());

        System.out.println("ETAPE 1 OK : Menu = " + menu.getTitre());

        // 2. Récupérer la date du menu
        LocalDate dateRetrait = menu.getDate();

        System.out.println("Date de retrait : " + dateRetrait);

        // 3. Vérifier le délai de commande
        System.out.println("ETAPE 2 : Verification du delai");

        LocalDateTime deadline = dateRetrait
                .minusDays(1)
                .atTime(LocalTime.of(18, 0));

        if (!LocalDateTime.now().isBefore(deadline)) {
            throw new BusinessException(
                    "La période de commande est terminée pour cette date.");
        }

        System.out.println("ETAPE 2 OK");

        // 4. Préparer la commande
        Commande commande = new Commande();

        commande.setClientId(clientId);
        commande.setMenuId(request.getMenuId());
        commande.setDateCommande(LocalDateTime.now());
        commande.setDateRetrait(dateRetrait);
        commande.setStatut(StatutCommande.CONFIRMEE);

        BigDecimal montantTotal = BigDecimal.ZERO;

        List<LigneCommande> reservationsEffectuees = new ArrayList<>();

        try {

            for (LigneCommandeRequestDTO ligneDTO : request.getLignes()) {

                System.out.println("------------------------------------");
                System.out.println("Traitement du plat : " + ligneDTO.getPlatId());
                System.out.println("Quantite : " + ligneDTO.getQuantite());

                // 5. Vérifier que le plat appartient au menu
                System.out.println("ETAPE 3 : Verification du plat");

                PlatClientDTO plat = verifierPlat(
                        menu, ligneDTO.getPlatId());

                System.out.println("ETAPE 3 OK : " + plat.getNom());

                // 6. Vérifier la disponibilité
                System.out.println("ETAPE 4 : Verification disponibilite");

                verifierDisponibilite(
                        plat.getId(),
                        dateRetrait,
                        ligneDTO.getQuantite()
                );

                System.out.println("ETAPE 4 OK");

                // 7. Réserver dans ms-availability
                System.out.println("ETAPE 5 : Reservation disponibilite");

                availabilityClient.reserver(
                        plat.getId(),
                        dateRetrait,
                        ligneDTO.getQuantite()
                );

                System.out.println("ETAPE 5 OK");

                // 8. Créer la ligne de commande
                LigneCommande ligne = new LigneCommande();

                ligne.setCommande(commande);
                ligne.setPlatId(plat.getId());
                ligne.setNomPlat(plat.getNom());
                ligne.setPrixUnitaire(plat.getPrix());
                ligne.setQuantite(ligneDTO.getQuantite());

                commande.getLignes().add(ligne);

                reservationsEffectuees.add(ligne);

                BigDecimal sousTotal = plat.getPrix()
                        .multiply(BigDecimal.valueOf(
                                ligneDTO.getQuantite()));

                montantTotal = montantTotal.add(sousTotal);
            }

            commande.setMontantTotal(montantTotal);

            // 9. Enregistrer la commande
            System.out.println("ETAPE 6 : Sauvegarde commande");

            Commande commandeEnregistree =
                    commandeRepository.save(commande);

            System.out.println("ETAPE 6 OK : ID = "
                    + commandeEnregistree.getId());

            // 10. Construire l'événement RabbitMQ
            System.out.println("ETAPE 7 : Construction evenement");

            List<LigneCommandeEvent> lignesEvent =
                    commandeEnregistree.getLignes().stream()
                            .map(ligne -> new LigneCommandeEvent(
                                    ligne.getPlatId(),
                                    ligne.getQuantite()
                            ))
                            .toList();

            CommandeCreeeEvent event = new CommandeCreeeEvent(
                    commandeEnregistree.getId(),
                    commandeEnregistree.getClientId(),
                    commandeEnregistree.getDateRetrait(),
                    lignesEvent
            );

            // 11. Publier l'événement
            System.out.println("ETAPE 8 : Publication RabbitMQ");

            commandeEventPublisher.publierCommandeCreee(event);

            System.out.println("ETAPE 8 OK");

            System.out.println("========== COMMANDE CREEE AVEC SUCCES ==========");

            return CommandeMapper.toDTO(commandeEnregistree);

        } catch (RuntimeException e) {

            System.err.println("========== ERREUR CREATION COMMANDE ==========");
            e.printStackTrace();

            // Compensation des réservations déjà effectuées
            for (LigneCommande ligne : reservationsEffectuees) {

                try {
                    System.out.println(
                            "Annulation reservation du plat : "
                                    + ligne.getPlatId());

                    availabilityClient.annulerReservation(
                            ligne.getPlatId(),
                            dateRetrait,
                            ligne.getQuantite()
                    );

                } catch (RuntimeException compensationException) {
                    e.addSuppressed(compensationException);
                    compensationException.printStackTrace();
                }
            }

            throw e;
        }
    }


    // Annuler une commande
    @Override
    @Transactional
    public CommandeResponseDTO annulerCommande(
            Long id, Long userId, String role) {

        Commande commande = commandeRepository.findById(id)
                .orElseThrow(() ->
                        new ResourceNotFoundException("Commande introuvable"));

        // Vérifier que le client annule uniquement sa commande
        if ("CLIENT".equals(role)
                && !commande.getClientId().equals(userId)) {

            throw new BusinessException(
                    "Vous n'êtes pas autorisé à annuler cette commande");
        }

        // Vérifier le statut
        if (commande.getStatut() != StatutCommande.CONFIRMEE) {
            throw new BusinessException(
                    "Cette commande ne peut pas être annulée");
        }

        // Vérifier le délai d'annulation : la veille à 18h
        LocalDateTime deadline = commande.getDateRetrait()
                .minusDays(1)
                .atTime(LocalTime.of(18, 0));

        if (LocalDateTime.now().isAfter(deadline)) {
            throw new BusinessException(
                    "Le délai d'annulation est dépassé. "
                            + "Vous ne pouvez plus annuler cette commande.");
        }

        // Restituer les quantités réservées
        for (LigneCommande ligne : commande.getLignes()) {

            availabilityClient.annulerReservation(
                    ligne.getPlatId(),
                    commande.getDateRetrait(),
                    ligne.getQuantite()
            );
        }

        commande.setStatut(StatutCommande.ANNULEE);

        return CommandeMapper.toDTO(
                commandeRepository.save(commande));
    }

    // Vérifier si un menu accepte encore les commandes
    @Override
    @Transactional(readOnly = true)
    public boolean estCommandable(Long menuId) {

        MenuClientDTO menu = verifierMenu(menuId);

        LocalDateTime deadline = menu.getDate()
                .minusDays(1)
                .atTime(LocalTime.of(18, 0));

        return LocalDateTime.now().isBefore(deadline);
    }
}

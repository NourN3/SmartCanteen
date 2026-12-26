package com.example.mscmd.services;


import com.example.mscmd.entities.Commande;
import com.example.mscmd.entities.StatutCommande;
import com.example.mscmd.repositories.CommandeRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.time.LocalTime;
import java.util.List;

@Component
@RequiredArgsConstructor
@Slf4j
public class CommandeScheduler {

    private final CommandeRepository commandeRepository;

    // Vérifier les commandes chaque 5mins
    @Scheduled(fixedRate = 300000)
    @Transactional
    public void cloturerCommandesExpirees() {

        List<Commande> commandes = commandeRepository
                .findByStatut(StatutCommande.CONFIRMEE);

        LocalDateTime maintenant = LocalDateTime.now();
        log.info("Vérification automatique des commandes à : {}", maintenant);

        for (Commande commande : commandes) {

            LocalDateTime deadline = commande.getDateRetrait()
                    .minusDays(1)
                    .atTime(LocalTime.of(18, 0));

            if (maintenant.isAfter(deadline)) {

                commande.setStatut(StatutCommande.CLOTUREE);

                log.info("Commande {} clôturée automatiquement",
                        commande.getId());
            }
        }

        commandeRepository.saveAll(commandes);
    }
}

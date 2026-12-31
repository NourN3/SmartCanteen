package com.example.msavailability.events;

import com.example.msavailability.entities.EvenementCommande;
import com.example.msavailability.repositories.EvenementCommandeRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.amqp.rabbit.annotation.RabbitListener;
import org.springframework.stereotype.Component;

import java.time.LocalDateTime;

@Component
@Slf4j
@RequiredArgsConstructor
public class CommandeEventListener {

    private final EvenementCommandeRepository evenementCommandeRepository;


    @RabbitListener(queues = "commande.creee.queue")
    public void recevoirCommandeCreee(CommandeCreeeEvent event) {

        // Création de l'enregistrement à partir du message reçu.
        EvenementCommande evenement = new EvenementCommande();

        evenement.setCommandeId(event.getCommandeId());
        evenement.setClientId(event.getClientId());
        evenement.setDateRetrait(event.getDateRetrait());
        evenement.setDateReception(LocalDateTime.now());

        // Persistance de l'événement dans MySQL.
        evenementCommandeRepository.save(evenement);

        log.info("Événement de commande enregistré avec succès. ID commande : {}",
                event.getCommandeId());
    }
}
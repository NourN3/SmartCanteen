package com.example.mscmd.events;

import com.example.mscmd.config.RabbitMQConfig;
import com.example.mscmd.entities.Notification;
import com.example.mscmd.repositories.NotificationRepository;
import com.example.mscmd.services.CommandeService;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;

import org.springframework.amqp.rabbit.annotation.RabbitListener;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.List;

@Component
@Slf4j
@RequiredArgsConstructor
public class MenuAnnuleListener {

    private final CommandeService commandeService;
    private final NotificationRepository notificationRepository;

    @RabbitListener(queues = RabbitMQConfig.MENU_ANNULE_QUEUE)
    @Transactional
    public void recevoirMenuAnnule(MenuAnnuleEvent event) {

        log.info("Réception de l'annulation du menu {}", event.getMenuId());

        // 1. Annuler les commandes et libérer les disponibilités
        List<Long> clients =
                commandeService.annulerCommandesParMenu(event.getMenuId());

        // 2. Créer une notification pour chaque client concerné
        for (Long clientId : clients) {

            Notification notification = new Notification();

            notification.setClientId(clientId);
            notification.setMenuId(event.getMenuId());

            notification.setMessage(
                    "Le menu \"" + event.getTitre()
                            + "\" prévu le " + event.getDate()
                            + " a été annulé. Votre commande a également été annulée."
            );

            notification.setDateCreation(LocalDateTime.now());
            notification.setLu(false);

            notificationRepository.save(notification);
        }

        log.info(
                "{} commande(s) client(s) concernée(s) par l'annulation du menu {}",
                clients.size(),
                event.getMenuId()
        );
    }
}

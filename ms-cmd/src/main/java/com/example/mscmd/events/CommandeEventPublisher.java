package com.example.mscmd.events;


import com.example.mscmd.config.RabbitMQConfig;
import lombok.RequiredArgsConstructor;
import org.springframework.amqp.rabbit.core.RabbitTemplate;
import org.springframework.stereotype.Component;

@Component
@RequiredArgsConstructor
public class CommandeEventPublisher {

    private final RabbitTemplate rabbitTemplate;

    public void publierCommandeCreee(CommandeCreeeEvent event) {

        rabbitTemplate.convertAndSend(
                RabbitMQConfig.COMMANDE_QUEUE,
                event
        );
    }
}
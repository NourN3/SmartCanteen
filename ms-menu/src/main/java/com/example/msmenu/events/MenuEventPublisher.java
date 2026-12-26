
package com.example.msmenu.events;

import com.example.msmenu.config.RabbitMQConfig;
import lombok.RequiredArgsConstructor;
import org.springframework.amqp.rabbit.core.RabbitTemplate;
import org.springframework.stereotype.Component;

@Component
@RequiredArgsConstructor
public class MenuEventPublisher {

    private final RabbitTemplate rabbitTemplate;

    public void publierMenuAnnule(MenuAnnuleEvent event) {
        rabbitTemplate.convertAndSend(
                RabbitMQConfig.MENU_ANNULE_QUEUE,
                event
        );
    }
}

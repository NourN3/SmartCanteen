package com.example.mscmd.config;

import org.springframework.amqp.core.Queue;
import org.springframework.amqp.support.converter.JacksonJsonMessageConverter;
import org.springframework.amqp.support.converter.MessageConverter;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

@Configuration
public class RabbitMQConfig {

    public static final String COMMANDE_QUEUE = "commande.creee.queue";
    public static final String MENU_ANNULE_QUEUE = "menu.annule.queue";

    @Bean
    public Queue commandeQueue() {
        return new Queue(COMMANDE_QUEUE, true);
    }

    @Bean
    public Queue menuAnnuleQueue() {
        return new Queue(MENU_ANNULE_QUEUE, true);
    }

    @Bean
    public MessageConverter messageConverter() {
        return new JacksonJsonMessageConverter();
    }
}
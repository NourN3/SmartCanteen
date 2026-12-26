package com.example.mscmd;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.scheduling.annotation.EnableScheduling;

@SpringBootApplication
@EnableScheduling
public class MsCmdApplication {

    public static void main(String[] args) {
        SpringApplication.run(MsCmdApplication.class, args);
    }

}

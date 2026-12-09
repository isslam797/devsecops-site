package com.example.democyber;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

/**
 * Point d'entrée de l'application.
 * Aucun secret n'est écrit dans le code : tout passe par les secrets GitHub.
 */
@SpringBootApplication
public class DemocyberApplication {

    public static void main(String[] args) {
        SpringApplication.run(DemocyberApplication.class, args);
    }
}

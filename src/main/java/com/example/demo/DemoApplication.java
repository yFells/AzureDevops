package com.example.demo;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

@SpringBootApplication
public class DemoApplication {

    public static void main(String[] args) {
        SpringApplication.run(DemoApplication.class, args);
        System.out.println("==================================================");
        System.out.println("Aplicação Spring Boot iniciada com sucesso!");
        System.out.println("API disponível em: http://localhost:8080/api/products");
        System.out.println("==================================================");
    }
}

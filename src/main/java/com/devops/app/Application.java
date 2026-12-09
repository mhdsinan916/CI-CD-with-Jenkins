package com.devops.app;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

@SpringBootApplication
@RestController
public class Application {

    public static void main(String[] args) {
        SpringApplication.run(Application.class, args);
    }

    @GetMapping("/")
    public String home() {
        return "Enterprise CI/CD Pipeline with Jenkins";
    }

    @GetMapping("/version")
    public String version() {
        return System.getenv()
                .getOrDefault("APP_VERSION", "development");
    }
}

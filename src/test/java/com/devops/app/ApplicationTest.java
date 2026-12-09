package com.devops.app;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;

class ApplicationTest {

    @Test
    void testHomeEndpoint() {

        Application app = new Application();

        assertEquals(
            "Enterprise CI/CD Pipeline with Jenkins",
            app.home()
        );
    }
}

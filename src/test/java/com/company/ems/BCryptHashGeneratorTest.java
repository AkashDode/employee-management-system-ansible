
package com.company.ems;

import org.junit.jupiter.api.Test;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;

class BCryptHashGeneratorTest {

    @Test
    void generatePasswordHash() {

        String password = System.getenv("ADMIN_RESET_PASSWORD");

        if (password == null || password.isBlank()) {
            throw new IllegalStateException(
                "ADMIN_RESET_PASSWORD is not configured"
            );
        }

        String hash = new BCryptPasswordEncoder().encode(password);

        System.out.println("BCrypt password hash: " + hash);
    }
}

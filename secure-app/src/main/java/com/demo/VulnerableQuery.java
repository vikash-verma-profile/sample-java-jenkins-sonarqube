package com.demo;

/**
 * Lab 2 optional exercise: uncomment or use to trigger quality gate failure
 * (SQL injection / injection vulnerability).
 */
public class VulnerableQuery {

    public static String buildQuery(String userInput) {
        // Intentionally vulnerable for SonarQube quality gate demo
        return "SELECT * FROM users WHERE id='" + userInput + "'";
    }
}

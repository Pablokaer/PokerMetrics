package com.pokermetrics.exception;

public class NotFoundException extends RuntimeException {
    public NotFoundException(String message) {
        super(message);
    }

    public static NotFoundException tournament(java.util.UUID id) {
        return new NotFoundException("Tournament not found: " + id);
    }

    public static NotFoundException user(String email) {
        return new NotFoundException("User not found: " + email);
    }

    public static NotFoundException settings() {
        return new NotFoundException("User settings not found");
    }
}

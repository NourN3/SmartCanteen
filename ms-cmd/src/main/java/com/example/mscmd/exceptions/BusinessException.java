package com.example.mscmd.exceptions;


public class BusinessException extends RuntimeException {

    public BusinessException(String message) {
        super(message);
    }
}
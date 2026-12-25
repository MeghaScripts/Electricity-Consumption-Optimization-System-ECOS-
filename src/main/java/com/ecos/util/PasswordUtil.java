package com.ecos.util;

import java.math.BigInteger;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;

/**
 * PasswordUtil - MD5 hashing to match MySQL MD5() function used in seed data.
 * For production, replace with BCrypt.
 */
public class PasswordUtil {

    public static String md5(String input) {
        try {
            MessageDigest md = MessageDigest.getInstance("MD5");
            byte[] hash = md.digest(input.getBytes());
            BigInteger num = new BigInteger(1, hash);
            String hex = num.toString(16);
            while (hex.length() < 32) hex = "0" + hex;
            return hex;
        } catch (NoSuchAlgorithmException e) {
            throw new RuntimeException("MD5 not available", e);
        }
    }

    public static boolean verify(String plain, String hashed) {
        return md5(plain).equalsIgnoreCase(hashed);
    }
}

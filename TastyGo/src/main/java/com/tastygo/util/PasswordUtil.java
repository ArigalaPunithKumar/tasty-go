package com.tastygo.util;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.security.SecureRandom;
import java.util.Base64;

/**
 * Salted SHA-256 password hashing and verification utility using standard JDK APIs.
 * Supports seeded "PLAIN:" demo entries as well as salted "SHA256:" hashes.
 */
public class PasswordUtil {

	private static final SecureRandom RANDOM = new SecureRandom();
	private static final String HASH_PREFIX = "SHA256:";
	private static final String PLAIN_PREFIX = "PLAIN:";

	private PasswordUtil() {
	}

	public static String hashPassword(String plainPassword) {
		if (plainPassword == null) {
			return "";
		}
		byte[] salt = new byte[16];
		RANDOM.nextBytes(salt);
		String saltB64 = Base64.getEncoder().encodeToString(salt);
		String digestB64 = sha256(salt, plainPassword);
		return HASH_PREFIX + saltB64 + ":" + digestB64;
	}

	public static boolean checkPassword(String plainPassword, String storedPassword) {
		if (plainPassword == null || storedPassword == null || storedPassword.isEmpty()) {
			return false;
		}
		if (storedPassword.startsWith(HASH_PREFIX)) {
			String[] parts = storedPassword.substring(HASH_PREFIX.length()).split(":", 2);
			if (parts.length != 2) {
				return false;
			}
			byte[] salt = Base64.getDecoder().decode(parts[0]);
			String expectedHash = sha256(salt, plainPassword);
			return MessageDigest.isEqual(
					expectedHash.getBytes(StandardCharsets.UTF_8),
					parts[1].getBytes(StandardCharsets.UTF_8));
		}
		if (storedPassword.startsWith(PLAIN_PREFIX)) {
			String raw = storedPassword.substring(PLAIN_PREFIX.length());
			return raw.equals(plainPassword) || storedPassword.equals(plainPassword);
		}
		return storedPassword.equals(plainPassword);
	}

	private static String sha256(byte[] salt, String plainPassword) {
		try {
			MessageDigest md = MessageDigest.getInstance("SHA-256");
			md.update(salt);
			byte[] hashed = md.digest(plainPassword.getBytes(StandardCharsets.UTF_8));
			return Base64.getEncoder().encodeToString(hashed);
		} catch (NoSuchAlgorithmException e) {
			throw new IllegalStateException("SHA-256 algorithm unavailable", e);
		}
	}
}

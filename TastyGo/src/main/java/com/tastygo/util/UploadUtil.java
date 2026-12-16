package com.tastygo.util;

import java.io.File;
import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.util.Set;
import java.util.UUID;

import jakarta.servlet.ServletContext;
import jakarta.servlet.http.Part;

/**
 * Handles complaint proof image uploads safely for support tickets.
 */
public class UploadUtil {

	private static final Set<String> ALLOWED_EXT = Set.of(".jpg", ".jpeg", ".png", ".webp", ".gif");
	private static final String WORKSPACE_UPLOAD_DIR = "D:\\Food delivery Apllication\\TastyGo\\uploads\\tickets";

	private UploadUtil() {
	}

	public static Path resolveUploadDir(ServletContext ctx) {
		Path primary = Paths.get(WORKSPACE_UPLOAD_DIR);
		if (Files.exists(primary.getParent()) || primary.toFile().mkdirs()) {
			return primary;
		}
		String real = (ctx != null) ? ctx.getRealPath("/uploads/tickets") : null;
		Path fallback = Paths.get(real != null ? real : System.getProperty("java.io.tmpdir"), "tastygo-ticket-proofs");
		fallback.toFile().mkdirs();
		return fallback;
	}

	public static String saveTicketProof(Part filePart, ServletContext ctx) throws IOException {
		if (filePart == null || filePart.getSize() <= 0) {
			return null;
		}
		String submitted = filePart.getSubmittedFileName();
		if (submitted == null || submitted.trim().isEmpty()) {
			return null;
		}
		String baseName = Paths.get(submitted).getFileName().toString().toLowerCase();
		String ext = ".jpg";
		int dot = baseName.lastIndexOf('.');
		if (dot >= 0) {
			String candidate = baseName.substring(dot);
			if (!ALLOWED_EXT.contains(candidate)) {
				return null;
			}
			ext = candidate;
		}

		String safeFilename = "proof-" + System.currentTimeMillis() + "-"
				+ UUID.randomUUID().toString().substring(0, 8) + ext;
		Path uploadDir = resolveUploadDir(ctx);
		File dirFile = uploadDir.toFile();
		if (!dirFile.exists()) {
			dirFile.mkdirs();
		}
		Path target = uploadDir.resolve(safeFilename);
		try (InputStream in = filePart.getInputStream()) {
			Files.copy(in, target, StandardCopyOption.REPLACE_EXISTING);
		}
		return "ticket-proof?file=" + safeFilename;
	}
}

package com.tastygo.controllers;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;

import com.tastygo.util.UploadUtil;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/ticket-proof")
public class TicketProofServlet extends HttpServlet {

	private static final long serialVersionUID = 1L;

	@Override
	protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		String fileName = req.getParameter("file");
		if (fileName == null || fileName.contains("..") || fileName.contains("/") || fileName.contains("\\")) {
			resp.sendError(HttpServletResponse.SC_BAD_REQUEST);
			return;
		}

		Path uploadDir = UploadUtil.resolveUploadDir(getServletContext());
		Path filePath = uploadDir.resolve(fileName).normalize();
		if (!filePath.startsWith(uploadDir) || !Files.exists(filePath) || !Files.isRegularFile(filePath)) {
			resp.sendError(HttpServletResponse.SC_NOT_FOUND);
			return;
		}

		String contentType = Files.probeContentType(filePath);
		if (contentType == null) {
			contentType = "image/jpeg";
		}
		resp.setContentType(contentType);
		resp.setHeader("Cache-Control", "public, max-age=86400");
		Files.copy(filePath, resp.getOutputStream());
	}
}

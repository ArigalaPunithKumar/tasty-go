package com.tastygo.util;

import java.io.BufferedReader;
import java.io.BufferedWriter;
import java.io.IOException;
import java.io.InputStreamReader;
import java.io.OutputStreamWriter;
import java.net.InetSocketAddress;
import java.net.Socket;
import java.nio.charset.StandardCharsets;
import java.util.Base64;
import javax.net.ssl.SSLSocket;
import javax.net.ssl.SSLSocketFactory;

/**
 * Pure-JDK SMTP TLS email sender for TastyGo password resets.
 * Reads configuration from environment variables or .env via DBConnection.getConfig(...).
 */
public class EmailUtil {

	private EmailUtil() {
	}

	public static boolean isConfigured() {
		String user = DBConnection.getConfig("TASTYGO_SMTP_USER", "SMTP_USER", "MAIL_USERNAME");
		String pass = DBConnection.getConfig("TASTYGO_SMTP_PASSWORD", "SMTP_PASSWORD", "MAIL_PASSWORD");
		return user != null && pass != null;
	}

	public static void sendPasswordResetEmail(String toEmail, String userName, String resetLink) throws IOException {
		String user = DBConnection.getConfig("TASTYGO_SMTP_USER", "SMTP_USER", "MAIL_USERNAME");
		String pass = DBConnection.getConfig("TASTYGO_SMTP_PASSWORD", "SMTP_PASSWORD", "MAIL_PASSWORD");
		if (user == null || pass == null) {
			throw new IOException("Email service is not configured yet (set TASTYGO_SMTP_USER and TASTYGO_SMTP_PASSWORD in Render Environment or .env).");
		}

		String host = DBConnection.getConfig("TASTYGO_SMTP_HOST", "SMTP_HOST", "MAIL_HOST");
		if (host == null) {
			host = user.toLowerCase().endsWith("@gmail.com") ? "smtp.gmail.com" : "smtp.gmail.com";
		}
		String portStr = DBConnection.getConfig("TASTYGO_SMTP_PORT", "SMTP_PORT", "MAIL_PORT");
		int port = 587;
		if (portStr != null) {
			try {
				port = Integer.parseInt(portStr);
			} catch (NumberFormatException ignored) {
			}
		}
		String from = DBConnection.getConfig("TASTYGO_SMTP_FROM", "SMTP_FROM");
		if (from == null) {
			from = user;
		}

		String safeName = (userName != null && !userName.trim().isEmpty()) ? userName.trim() : "TastyGo User";
		String subject = "Reset your TastyGo password";
		String htmlBody = "<div style=\"font-family:Inter,Arial,sans-serif;max-width:520px;margin:0 auto;padding:24px;border:1px solid #EAE1D8;border-radius:16px;background:#FFFBF7;\">"
				+ "<h2 style=\"margin:0 0 12px;color:#D9381E;\">TastyGo Password Reset</h2>"
				+ "<p style=\"color:#231A16;font-size:15px;line-height:1.5;\">Hi " + escapeHtml(safeName) + ",</p>"
				+ "<p style=\"color:#5E5049;font-size:14px;line-height:1.55;\">We received a request to reset the password for your TastyGo account. Click the button below to choose a new password (valid for 30 minutes):</p>"
				+ "<p style=\"margin:22px 0;\"><a href=\"" + escapeHtml(resetLink) + "\" style=\"display:inline-block;padding:12px 22px;border-radius:10px;background:#D9381E;color:#FFFFFF;font-weight:700;text-decoration:none;\">Reset Password</a></p>"
				+ "<p style=\"color:#6F625C;font-size:12px;line-height:1.5;\">Or paste this link into your browser:<br>" + escapeHtml(resetLink) + "</p>"
				+ "<p style=\"color:#8A7D76;font-size:12px;margin-top:18px;\">If you did not request this, you can safely ignore this email.</p>"
				+ "</div>";

		sendSmtpHtml(host, port, user, pass, from, toEmail, subject, htmlBody);
	}

	private static void sendSmtpHtml(String host, int port, String user, String pass, String from,
			String to, String subject, String htmlBody) throws IOException {
		boolean directSsl = (port == 465);
		Socket rawSocket = null;
		SSLSocket sslSocket = null;
		try {
			if (directSsl) {
				SSLSocketFactory factory = (SSLSocketFactory) SSLSocketFactory.getDefault();
				sslSocket = (SSLSocket) factory.createSocket();
				sslSocket.connect(new InetSocketAddress(host, port), 10000);
				sslSocket.setSoTimeout(12000);
				sslSocket.startHandshake();
				driveSmtpSession(sslSocket, host, user, pass, from, to, subject, htmlBody, false);
			} else {
				rawSocket = new Socket();
				rawSocket.connect(new InetSocketAddress(host, port), 10000);
				rawSocket.setSoTimeout(12000);
				BufferedReader in = new BufferedReader(new InputStreamReader(rawSocket.getInputStream(), StandardCharsets.UTF_8));
				BufferedWriter out = new BufferedWriter(new OutputStreamWriter(rawSocket.getOutputStream(), StandardCharsets.UTF_8));

				expectCode(in, 220);
				writeCmd(out, "EHLO localhost");
				expectCode(in, 250);
				writeCmd(out, "STARTTLS");
				expectCode(in, 220);

				SSLSocketFactory factory = (SSLSocketFactory) SSLSocketFactory.getDefault();
				sslSocket = (SSLSocket) factory.createSocket(rawSocket, host, port, true);
				sslSocket.setSoTimeout(12000);
				sslSocket.startHandshake();
				driveSmtpSession(sslSocket, host, user, pass, from, to, subject, htmlBody, true);
			}
		} finally {
			if (sslSocket != null) {
				try { sslSocket.close(); } catch (IOException ignored) {}
			}
			if (rawSocket != null) {
				try { rawSocket.close(); } catch (IOException ignored) {}
			}
		}
	}

	private static void driveSmtpSession(SSLSocket sock, String host, String user, String pass, String from,
			String to, String subject, String htmlBody, boolean alreadyGreetedBeforeTls) throws IOException {
		BufferedReader in = new BufferedReader(new InputStreamReader(sock.getInputStream(), StandardCharsets.UTF_8));
		BufferedWriter out = new BufferedWriter(new OutputStreamWriter(sock.getOutputStream(), StandardCharsets.UTF_8));

		if (!alreadyGreetedBeforeTls) {
			expectCode(in, 220);
		}
		writeCmd(out, "EHLO " + host);
		expectCode(in, 250);

		writeCmd(out, "AUTH LOGIN");
		expectCode(in, 334);
		writeCmd(out, Base64.getEncoder().encodeToString(user.getBytes(StandardCharsets.UTF_8)));
		expectCode(in, 334);
		writeCmd(out, Base64.getEncoder().encodeToString(pass.getBytes(StandardCharsets.UTF_8)));
		expectCode(in, 235);

		writeCmd(out, "MAIL FROM:<" + from + ">");
		expectCode(in, 250);
		writeCmd(out, "RCPT TO:<" + to + ">");
		expectCode(in, 250, 251);
		writeCmd(out, "DATA");
		expectCode(in, 354);

		StringBuilder msg = new StringBuilder();
		msg.append("From: TastyGo <").append(from).append(">\r\n");
		msg.append("To: <").append(to).append(">\r\n");
		msg.append("Subject: ").append(subject).append("\r\n");
		msg.append("MIME-Version: 1.0\r\n");
		msg.append("Content-Type: text/html; charset=UTF-8\r\n");
		msg.append("\r\n");
		msg.append(dotStuff(htmlBody)).append("\r\n.\r\n");
		out.write(msg.toString());
		out.flush();
		expectCode(in, 250);

		writeCmd(out, "QUIT");
	}

	private static String dotStuff(String body) {
		return body.replace("\r\n.", "\r\n..").replace("\n.", "\n..");
	}

	private static void writeCmd(BufferedWriter out, String cmd) throws IOException {
		out.write(cmd);
		out.write("\r\n");
		out.flush();
	}

	private static void expectCode(BufferedReader in, int... expectedCodes) throws IOException {
		String line;
		String lastLine = null;
		int code = -1;
		while ((line = in.readLine()) != null) {
			lastLine = line;
			if (line.length() >= 3 && Character.isDigit(line.charAt(0))
					&& Character.isDigit(line.charAt(1)) && Character.isDigit(line.charAt(2))) {
				code = Integer.parseInt(line.substring(0, 3));
				if (line.length() == 3 || line.charAt(3) != '-') {
					break;
				}
			}
		}
		for (int ok : expectedCodes) {
			if (code == ok) {
				return;
			}
		}
		throw new IOException("SMTP error (" + code + "): " + (lastLine != null ? lastLine : "No response"));
	}

	private static String escapeHtml(String s) {
		if (s == null) return "";
		return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;");
	}
}

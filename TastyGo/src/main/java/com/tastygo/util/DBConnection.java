package com.tastygo.util;

import java.io.BufferedReader;
import java.io.IOException;
import java.net.URISyntaxException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.util.HashMap;
import java.util.Map;

/**
 * JDBC Connection utility class for TastyGo.
 * Reads configuration from JVM system properties, OS environment variables, or the project's .env file.
 */
public class DBConnection {

	private static final String DRIVER = "com.mysql.cj.jdbc.Driver";

	private static volatile Path cachedEnvPath;
	private static volatile long cachedLastModified = -1L;
	private static volatile Map<String, String> cachedDotEnv = new HashMap<>();

	private DBConnection() {
		// Utility class; prevent direct instantiation
	}

	private static synchronized Map<String, String> getDotEnvMap() {
		Path envPath = locateEnvFile();
		if (envPath == null) {
			return new HashMap<>();
		}
		try {
			long modified = Files.getLastModifiedTime(envPath).toMillis();
			if (envPath.equals(cachedEnvPath) && modified == cachedLastModified) {
				return cachedDotEnv;
			}
			Map<String, String> parsed = parseEnvFile(envPath);
			cachedEnvPath = envPath;
			cachedLastModified = modified;
			cachedDotEnv = parsed;
			return parsed;
		} catch (IOException e) {
			return cachedDotEnv;
		}
	}

	private static Path locateEnvFile() {
		String explicit = trimOrNull(System.getProperty("tastygo.env.path"));
		if (explicit == null) {
			explicit = trimOrNull(System.getenv("TASTYGO_ENV_PATH"));
		}
		if (explicit != null) {
			Path p = Paths.get(explicit);
			if (Files.isRegularFile(p)) {
				return p;
			}
		}

		Path found = searchAncestorsForEnv(Paths.get("").toAbsolutePath(), 6);
		if (found != null) {
			return found;
		}

		String catalinaBase = trimOrNull(System.getProperty("catalina.base"));
		if (catalinaBase != null) {
			found = searchAncestorsForEnv(Paths.get(catalinaBase).toAbsolutePath(), 8);
			if (found != null) {
				return found;
			}
		}

		try {
			Path codeLoc = Paths.get(DBConnection.class.getProtectionDomain().getCodeSource().getLocation().toURI());
			found = searchAncestorsForEnv(codeLoc.toAbsolutePath(), 8);
			if (found != null) {
				return found;
			}
		} catch (URISyntaxException | SecurityException ignored) {
		}

		return null;
	}

	private static Path searchAncestorsForEnv(Path start, int maxLevels) {
		Path curr = start;
		for (int i = 0; i <= maxLevels && curr != null; i++) {
			Path direct = curr.resolve(".env");
			if (Files.isRegularFile(direct)) {
				return direct;
			}
			Path nested = curr.resolve("TastyGo").resolve(".env");
			if (Files.isRegularFile(nested)) {
				return nested;
			}
			curr = curr.getParent();
		}
		return null;
	}

	private static Map<String, String> parseEnvFile(Path path) throws IOException {
		Map<String, String> map = new HashMap<>();
		try (BufferedReader reader = Files.newBufferedReader(path, StandardCharsets.UTF_8)) {
			String line;
			while ((line = reader.readLine()) != null) {
				String trimmed = line.trim();
				if (trimmed.isEmpty() || trimmed.startsWith("#")) {
					continue;
				}
				if (trimmed.startsWith("export ")) {
					trimmed = trimmed.substring(7).trim();
				}
				int eq = trimmed.indexOf('=');
				if (eq <= 0) {
					continue;
				}
				String key = trimmed.substring(0, eq).trim();
				String val = trimmed.substring(eq + 1).trim();
				if (val.length() >= 2 && ((val.startsWith("\"") && val.endsWith("\""))
						|| (val.startsWith("'") && val.endsWith("'")))) {
					val = val.substring(1, val.length() - 1);
				}
				map.put(key, val);
			}
		}
		return map;
	}

	private static String getConfig(String key) {
		String sysVal = trimOrNull(System.getProperty(key));
		if (sysVal != null) {
			return sysVal;
		}
		String envVal = trimOrNull(System.getenv(key));
		if (envVal != null) {
			return envVal;
		}
		return trimOrNull(getDotEnvMap().get(key));
	}

	private static String resolveJdbcUrl() {
		String explicitUrl = getConfig("TASTYGO_DB_URL");
		if (explicitUrl != null && !explicitUrl.contains("<HOST>") && !explicitUrl.contains("<DB_NAME>")) {
			return explicitUrl;
		}
		String host = getConfig("TASTYGO_DB_HOST");
		String name = getConfig("TASTYGO_DB_NAME");
		if (host != null && name != null) {
			String port = getConfig("TASTYGO_DB_PORT");
			String sslMode = getConfig("TASTYGO_DB_SSL_MODE");
			String resolvedPort = (port != null) ? port : "3306";
			StringBuilder sb = new StringBuilder();
			sb.append("jdbc:mysql://").append(host).append(":").append(resolvedPort).append("/").append(name);
			sb.append("?serverTimezone=UTC&allowPublicKeyRetrieval=true");
			if ("REQUIRED".equalsIgnoreCase(sslMode) || "VERIFY_CA".equalsIgnoreCase(sslMode)
					|| "VERIFY_IDENTITY".equalsIgnoreCase(sslMode)) {
				sb.append("&useSSL=true&sslMode=").append(sslMode);
			} else {
				sb.append("&useSSL=false");
			}
			return sb.toString();
		}
		return null;
	}

	private static String trimOrNull(String val) {
		if (val == null) {
			return null;
		}
		String trimmed = val.trim();
		return trimmed.isEmpty() ? null : trimmed;
	}

	/**
	 * Loads the MySQL JDBC driver and returns an active Connection configured via .env or environment variables.
	 *
	 * @return active JDBC Connection
	 * @throws SQLException if configuration, driver loading, or connection fails
	 */
	public static Connection getConnection() throws SQLException {
		try {
			Class.forName(DRIVER);
		} catch (ClassNotFoundException e) {
			throw new SQLException("MySQL JDBC Driver not found. Ensure mysql-connector-j JAR is in WEB-INF/lib.", e);
		}

		String url = resolveJdbcUrl();
		String user = getConfig("TASTYGO_DB_USER");
		String password = getConfig("TASTYGO_DB_PASSWORD");
		if (password == null) {
			password = "";
		}

		if (url == null || user == null) {
			throw new SQLException(
					"Database configuration missing. Set TASTYGO_DB_URL (or TASTYGO_DB_HOST/TASTYGO_DB_NAME), TASTYGO_DB_USER, and TASTYGO_DB_PASSWORD in TastyGo/.env or environment variables.");
		}
		return DriverManager.getConnection(url, user, password);
	}
}

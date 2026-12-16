package com.tastygo.util;

import java.io.BufferedReader;
import java.io.IOException;
import java.net.URI;
import java.net.URISyntaxException;
import java.net.URLDecoder;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.HashMap;
import java.util.Map;

/**
 * JDBC Connection utility class for TastyGo.
 * Reads configuration from JVM system properties, OS/Render environment variables, or the project's .env file.
 * Supports both JDBC URLs (jdbc:mysql://...) and cloud Service URIs (mysql://user:pass@host:port/db?ssl-mode=REQUIRED).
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

	private static String getConfig(String... keys) {
		for (String key : keys) {
			String sysVal = trimOrNull(System.getProperty(key));
			if (sysVal != null) {
				return sysVal;
			}
			String envVal = trimOrNull(System.getenv(key));
			if (envVal != null) {
				return envVal;
			}
		}
		Map<String, String> dotEnv = getDotEnvMap();
		for (String key : keys) {
			String fileVal = trimOrNull(dotEnv.get(key));
			if (fileVal != null) {
				return fileVal;
			}
		}
		return null;
	}

	private static ResolvedDbConfig resolveConfig() {
		String user = getConfig("TASTYGO_DB_USER", "DB_USER", "MYSQLUSER", "MYSQL_USER");
		String password = getConfig("TASTYGO_DB_PASSWORD", "DB_PASSWORD", "MYSQLPASSWORD", "MYSQL_PASSWORD");
		String rawUrl = getConfig("TASTYGO_DB_URL", "MYSQL_URL", "DATABASE_URL", "DB_URL");

		String host = getConfig("TASTYGO_DB_HOST", "DB_HOST", "MYSQLHOST", "MYSQL_HOST");
		String port = getConfig("TASTYGO_DB_PORT", "DB_PORT", "MYSQLPORT", "MYSQL_PORT");
		String name = getConfig("TASTYGO_DB_NAME", "DB_NAME", "MYSQLDATABASE", "MYSQL_DATABASE");
		String sslMode = getConfig("TASTYGO_DB_SSL_MODE", "DB_SSL_MODE");

		if (rawUrl != null) {
			String normalized = rawUrl.trim();
			if (normalized.contains("TASTYGO_DB_HOST") && host != null) {
				normalized = normalized.replace("${TASTYGO_DB_HOST}", host).replace("TASTYGO_DB_HOST", host);
			}
			if (normalized.contains("TASTYGO_DB_PORT") && port != null) {
				normalized = normalized.replace("${TASTYGO_DB_PORT}", port).replace("TASTYGO_DB_PORT", port);
			}
			if (normalized.contains("TASTYGO_DB_NAME") && name != null) {
				normalized = normalized.replace("${TASTYGO_DB_NAME}", name).replace("TASTYGO_DB_NAME", name);
			}

			boolean hasUnresolvedPlaceholder = normalized.contains("<HOST>") || normalized.contains("<PORT>")
					|| normalized.contains("<DB_NAME>") || normalized.contains("TASTYGO_DB_HOST")
					|| normalized.contains("TASTYGO_DB_PORT") || normalized.contains("TASTYGO_DB_NAME");

			if (!hasUnresolvedPlaceholder) {
				if (normalized.startsWith("mysql://") || normalized.startsWith("mysqls://")) {
					return parseServiceUri(normalized, user, password);
				}
				if (normalized.startsWith("jdbc:mysql://")) {
					String afterPrefix = normalized.substring("jdbc:".length());
					if (afterPrefix.contains("@")) {
						return parseServiceUri(afterPrefix, user, password);
					}
					String fixedParams = normalizeJdbcParams(normalized);
					return new ResolvedDbConfig(fixedParams, user, password != null ? password : "");
				}
				return new ResolvedDbConfig(normalizeJdbcParams(normalized), user, password != null ? password : "");
			}
		}

		if (host != null && name != null) {
			String resolvedPort = (port != null) ? port : "3306";
			StringBuilder sb = new StringBuilder();
			sb.append("jdbc:mysql://").append(host).append(":").append(resolvedPort).append("/").append(name);
			sb.append("?serverTimezone=UTC&allowPublicKeyRetrieval=true");
			if (sslMode != null && !sslMode.equalsIgnoreCase("DISABLED")) {
				sb.append("&useSSL=true&sslMode=").append(sslMode);
			} else {
				sb.append("&useSSL=false");
			}
			return new ResolvedDbConfig(sb.toString(), user, password != null ? password : "");
		}
		return new ResolvedDbConfig(null, user, password != null ? password : "");
	}

	private static ResolvedDbConfig parseServiceUri(String uriText, String explicitUser, String explicitPass) {
		try {
			String normalizedScheme = uriText.startsWith("mysqls://")
					? "mysql://" + uriText.substring("mysqls://".length())
					: uriText;
			URI uri = new URI(normalizedScheme);
			String host = uri.getHost();
			int port = uri.getPort() > 0 ? uri.getPort() : 3306;
			String path = uri.getPath();
			String dbName = (path != null && path.startsWith("/")) ? path.substring(1) : (path != null ? path : "");

			String parsedUser = explicitUser;
			String parsedPass = explicitPass;
			String userInfo = uri.getRawUserInfo();
			if (userInfo != null && !userInfo.isEmpty()) {
				int colon = userInfo.indexOf(':');
				if (colon >= 0) {
					if (parsedUser == null) {
						parsedUser = URLDecoder.decode(userInfo.substring(0, colon), StandardCharsets.UTF_8);
					}
					if (parsedPass == null) {
						parsedPass = URLDecoder.decode(userInfo.substring(colon + 1), StandardCharsets.UTF_8);
					}
				} else if (parsedUser == null) {
					parsedUser = URLDecoder.decode(userInfo, StandardCharsets.UTF_8);
				}
			}

			StringBuilder jdbc = new StringBuilder();
			jdbc.append("jdbc:mysql://").append(host).append(":").append(port).append("/").append(dbName);
			String query = uri.getRawQuery();
			if (query != null && !query.isEmpty()) {
				jdbc.append("?").append(query);
			}
			return new ResolvedDbConfig(normalizeJdbcParams(jdbc.toString()), parsedUser,
					parsedPass != null ? parsedPass : "");
		} catch (URISyntaxException e) {
			return new ResolvedDbConfig("jdbc:" + uriText, explicitUser, explicitPass != null ? explicitPass : "");
		}
	}

	private static String normalizeJdbcParams(String jdbcUrl) {
		String out = jdbcUrl.replace("ssl-mode=", "sslMode=");
		String sep = out.contains("?") ? "&" : "?";
		if (!out.contains("serverTimezone=")) {
			out += sep + "serverTimezone=UTC";
			sep = "&";
		}
		if (!out.contains("allowPublicKeyRetrieval=")) {
			out += sep + "allowPublicKeyRetrieval=true";
		}
		return out;
	}

	private static String trimOrNull(String val) {
		if (val == null) {
			return null;
		}
		String trimmed = val.trim();
		return trimmed.isEmpty() ? null : trimmed;
	}

	/**
	 * Loads the MySQL JDBC driver and returns an active Connection configured via environment variables or .env.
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

		ResolvedDbConfig cfg = resolveConfig();
		if (cfg.url == null || cfg.user == null) {
			throw new SQLException(
					"Database configuration missing. Set TASTYGO_DB_URL (or TASTYGO_DB_HOST and TASTYGO_DB_NAME), TASTYGO_DB_USER, and TASTYGO_DB_PASSWORD in Render Environment Variables or TastyGo/.env.");
		}
		return DriverManager.getConnection(cfg.url, cfg.user, cfg.password);
	}

	/**
	 * Safe connectivity summary for diagnostics (never returns passwords or full credentials).
	 */
	public static Map<String, Object> getHealthSummary() {
		Map<String, Object> info = new HashMap<>();
		ResolvedDbConfig cfg = resolveConfig();
		info.put("hasUrl", cfg.url != null);
		info.put("hasUser", cfg.user != null);
		info.put("urlTarget", sanitizeUrlForDisplay(cfg.url));
		info.put("connected", false);
		info.put("tablesReady", false);

		try (Connection con = getConnection()) {
			info.put("connected", true);
			try (Statement st = con.createStatement();
				 ResultSet rs = st.executeQuery("SELECT COUNT(*) FROM USER_ACCOUNT")) {
				if (rs.next()) {
					info.put("userCount", rs.getInt(1));
					info.put("tablesReady", true);
				}
			} catch (SQLException tableErr) {
				info.put("error", tableErr.getMessage());
			}
		} catch (SQLException e) {
			info.put("error", e.getMessage());
		}
		return info;
	}

	private static String sanitizeUrlForDisplay(String url) {
		if (url == null) {
			return null;
		}
		int q = url.indexOf('?');
		return q > 0 ? url.substring(0, q) : url;
	}

	private static class ResolvedDbConfig {
		final String url;
		final String user;
		final String password;

		ResolvedDbConfig(String url, String user, String password) {
			this.url = url;
			this.user = user;
			this.password = password;
		}
	}
}

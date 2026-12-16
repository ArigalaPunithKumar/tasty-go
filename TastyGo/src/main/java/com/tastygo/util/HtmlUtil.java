package com.tastygo.util;

/**
 * Simple HTML escaping utility for traditional JSP expression output.
 */
public class HtmlUtil {

	private HtmlUtil() {
	}

	public static String esc(String input) {
		if (input == null) {
			return "";
		}
		return input
				.replace("&", "&amp;")
				.replace("<", "&lt;")
				.replace(">", "&gt;")
				.replace("\"", "&quot;")
				.replace("'", "&#39;");
	}
}

package util;

import javax.servlet.http.HttpSession;
import java.util.UUID;

public final class FormTokens {
    private FormTokens() {}

    public static String get(HttpSession session, String key) {
        synchronized (session) {
            String token = (String) session.getAttribute(key);
            if (token == null) {
                token = UUID.randomUUID().toString();
                session.setAttribute(key, token);
            }
            return token;
        }
    }

    public static boolean matches(HttpSession session, String key, String value) {
        return value != null && value.equals(session.getAttribute(key));
    }

    public static boolean isUuid(String value) {
        try {
            return value != null && UUID.fromString(value).toString().equals(value);
        } catch (IllegalArgumentException e) {
            return false;
        }
    }
}

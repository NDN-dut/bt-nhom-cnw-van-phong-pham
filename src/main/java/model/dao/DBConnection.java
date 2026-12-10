package model.dao;

import java.io.IOException;
import java.io.InputStream;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.util.Properties;

/**
 * Quan ly ket noi JDBC den MySQL / MariaDB.
 * Thu tu uu tien cau hinh:
 * 1. Bien moi truong (DB_URL, DB_USERNAME, DB_PASSWORD) neu duoc thiet lap
 * 2. File db.local.properties (khong commit len Git, moi thanh vien tu cau hinh rieng)
 * 3. File db.properties mac dinh (XAMPP localhost:3306, user root, mat khau rong)
 */
public final class DBConnection {
    private static final String DEFAULT_DRIVER = "com.mysql.cj.jdbc.Driver";
    private static final String DEFAULT_URL =
            "jdbc:mysql://localhost:3306/van_phong_pham?useUnicode=true&characterEncoding=UTF-8&serverTimezone=Asia/Ho_Chi_Minh&useSSL=false&allowPublicKeyRetrieval=true";

    private static String driver;
    private static String url;
    private static String username;
    private static String password;

    static {
        Properties props = new Properties();
        loadFromClasspath(props, "db.properties");
        loadFromClasspath(props, "db.local.properties");

        driver = resolve("DB_DRIVER", props.getProperty("db.driver", DEFAULT_DRIVER));
        url = resolve("DB_URL", props.getProperty("db.url", DEFAULT_URL));
        username = resolve("DB_USERNAME", props.getProperty("db.username", "root"));
        password = resolve("DB_PASSWORD", props.getProperty("db.password", ""));

        try {
            Class.forName(driver);
        } catch (ClassNotFoundException e) {
            throw new ExceptionInInitializerError("Khong tim thay MySQL JDBC Driver: " + driver + " - " + e.getMessage());
        }
    }

    private DBConnection() {
    }

    private static void loadFromClasspath(Properties target, String resourceName) {
        try (InputStream in = DBConnection.class.getClassLoader().getResourceAsStream(resourceName)) {
            if (in != null) {
                target.load(in);
            }
        } catch (IOException e) {
            System.err.println("Khong the doc file cau hinh " + resourceName + ": " + e.getMessage());
        }
    }

    private static String resolve(String envKey, String fallback) {
        String envVal = System.getenv(envKey);
        if (envVal != null && !envVal.isEmpty()) {
            return envVal;
        }
        return fallback != null ? fallback : "";
    }

    public static Connection getConnection() throws SQLException {
        return DriverManager.getConnection(url, username, password);
    }
}

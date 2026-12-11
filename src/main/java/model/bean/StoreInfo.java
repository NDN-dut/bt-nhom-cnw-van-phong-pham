package model.bean;

import java.io.InputStream;
import java.io.InputStreamReader;
import java.nio.charset.StandardCharsets;
import java.util.Properties;

public final class StoreInfo {
    public static final StoreInfo INSTANCE = new StoreInfo();
    private final Properties values = new Properties();

    private StoreInfo() {
        try (InputStream stream = StoreInfo.class.getClassLoader().getResourceAsStream("store.properties")) {
            if (stream == null) {
                throw new IllegalStateException("Missing store.properties");
            }
            values.load(new InputStreamReader(stream, StandardCharsets.UTF_8));
        } catch (java.io.IOException e) {
            throw new IllegalStateException("Cannot load store information", e);
        }
    }

    public String getName() { return values.getProperty("store.name"); }
    public String getAddress() { return values.getProperty("store.address"); }
    public String getPhone() { return values.getProperty("store.phone"); }
    public String getEmail() { return values.getProperty("store.email"); }
    public String getHours() { return values.getProperty("store.hours"); }
}

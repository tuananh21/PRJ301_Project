package utils;

import java.sql.Date;
import java.text.ParseException;
import java.text.SimpleDateFormat;

public class DateUtils {

    public static Date parseDate(String dateStr) {
        if (dateStr == null || dateStr.trim().isEmpty()) {
            return new Date(System.currentTimeMillis());
        }
        
        // Try dd/MM/yyyy first (Vietnamese standard)
        try {
            SimpleDateFormat sdf = new SimpleDateFormat("dd/MM/yyyy");
            sdf.setLenient(false);
            java.util.Date parsed = sdf.parse(dateStr);
            return new Date(parsed.getTime());
        } catch (ParseException e) {
            // Fallback to yyyy-MM-dd (HTML5 date input default)
            try {
                return Date.valueOf(dateStr);
            } catch (IllegalArgumentException ex) {
                // Fallback to other variants
                try {
                    SimpleDateFormat sdf2 = new SimpleDateFormat("yyyy-MM-dd");
                    java.util.Date parsed = sdf2.parse(dateStr);
                    return new Date(parsed.getTime());
                } catch (Exception ex2) {
                    // Default to current date if completely unparseable
                    return new Date(System.currentTimeMillis());
                }
            }
        }
    }

    public static String formatDate(Date date) {
        if (date == null) return "";
        SimpleDateFormat sdf = new SimpleDateFormat("dd/MM/yyyy");
        return sdf.format(date);
    }
}

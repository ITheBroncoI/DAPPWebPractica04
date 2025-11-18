package utils;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class ConexionDB {

    private static final String URL = "jdbc:postgresql://localhost:5432/agenda";
    private static final String USER = "postgres";
    private static final String PASSWORD = "ABRIL3004";

    private ConexionDB() { 
    }   

    public static Connection getConnection() throws SQLException {
        try {
            // Carga el driver solo una vez
            Class.forName("org.postgresql.Driver");
        } catch (ClassNotFoundException e) {
            System.out.println("Error al cargar el driver de PostgreSQL: ");
            throw new SQLException("No se pudo cargar el driver de PostgreSQL", e);
        }
        return DriverManager.getConnection(URL, USER, PASSWORD);
    }
}

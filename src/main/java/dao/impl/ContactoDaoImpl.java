package dao.impl;

import java.sql.Connection;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

import dao.ContactoDAO;
import model.Contacto;
import utils.ConexionDB;

public class ContactoDaoImpl implements ContactoDAO {
    
    @Override
    public Long guardar(Contacto contacto) throws SQLException {
        String sql = "INSERT INTO contactos (nombre, direccion, telefono) VALUES (?, ?, ?) RETURNING id";
        try (Connection conn = ConexionDB.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, contacto.getNombre());
            ps.setString(2, contacto.getDireccion());
            ps.setString(3, contacto.getTelefono());

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getLong(1);
                }
            }
        }
        return null;
    }

    @Override
    public Contacto obtenerPorId(Long id) throws SQLException {
        String sql = "SELECT * FROM contactos WHERE id = ?";
        try (Connection conn = ConexionDB.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setLong(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return new Contacto(
                        rs.getLong("id"),
                        rs.getString("nombre"),
                        rs.getString("direccion"),
                        rs.getString("telefono")
                    );
                }
            }
        }
        return null;
    }

    @Override
    public boolean actualizar(Contacto contacto) throws SQLException {
        String sql = "UPDATE contactos SET nombre = ?, direccion = ?, telefono = ? WHERE id = ?";
        try (Connection conn = ConexionDB.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, contacto.getNombre());
            ps.setString(2, contacto.getDireccion());
            ps.setString(3, contacto.getTelefono());
            ps.setLong(4, contacto.getId());

            return ps.executeUpdate() > 0;
        }
    }

    @Override
    public boolean eliminar(Long id) throws SQLException {
        String sql = "DELETE FROM contactos WHERE id = ?";
        try (Connection conn = ConexionDB.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setLong(1, id);
            return ps.executeUpdate() > 0;
        }
    }

    @Override
    public List<Contacto> buscar(String termino) throws SQLException {
        List<Contacto> contactos = new ArrayList<>();
        String sql = "SELECT * FROM contactos WHERE nombre ILIKE ? OR direccion ILIKE ? OR telefono ILIKE ? ORDER BY id";
        try (Connection conn = ConexionDB.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            String likeTermino = "%" + termino + "%";
            ps.setString(1, likeTermino);
            ps.setString(2, likeTermino);
            ps.setString(3, likeTermino);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    contactos.add(new Contacto(
                        rs.getLong("id"),
                        rs.getString("nombre"),
                        rs.getString("direccion"),
                        rs.getString("telefono")
                    ));
                }
            }
        }
        return contactos;
    }

    @Override
    public List<Contacto> obtenerTodos() throws SQLException {
        List<Contacto> contactos = new ArrayList<>();
        String sql = "SELECT * FROM contactos ORDER BY id";
        try (Connection conn = ConexionDB.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql)) {
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    contactos.add(new Contacto(
                        rs.getLong("id"),
                        rs.getString("nombre"),
                        rs.getString("direccion"),
                        rs.getString("telefono")
                    ));
                }
            }
        }
        return contactos;
    }
}

package dao;

import java.sql.SQLException;
import java.util.List;

import model.Contacto;

public interface ContactoDAO {

    /**
     * Guarda un nuevo contacto en la base de datos
     * @param contacto El contacto a guardar
     * @return El ID del contacto guardado
     * @throws SQLException Si ocurre un error al interactuar con la base de datos
     */
    Long guardar(Contacto contacto) throws SQLException;
    
    /**
     * Busca un contacto por su ID
     * @param id El ID del contacto a buscar
     * @return El objeto Contacto si se encuentra, null si no
     * @trhrows SQLException Si ocurre un error al interactuar con la base de datos
     */
    Contacto obtenerPorId(Long id) throws SQLException;

    /**
     * Actualiza la informacion de un contacto existente
     * @param contacto El contacto con la informacion actualizada
     * @return true si la actualizacion fue exitosa, false si no
     * @throws SQLException Si ocurre un error al interactuar con la base de datos
     */
    boolean actualizar(Contacto contacto) throws SQLException;

    /**
     * Elimina un contacto de la base de datos
     * @param id El ID del contacto a eliminar
     * @return true si la eliminacion fue exitosa, false si no
     * @throws SQLException Si ocurre un error al interactuar con la base de datos
     */
    boolean eliminar(Long id) throws SQLException;

    /**
     * Busca contactos segun un termino de busqueda
     * @param termino El termino de busqueda (nombre, email o telefono)
     * @return Una lista de objetos Contacto
     * @throws SQLException Si ocurre un error al interactuar con la base de datos
     */
     List<Contacto> buscar(String termino) throws SQLException;

    /**
     * Obtiene todos los contactos de la base de datos
     * @return Una lista de todos los contactos
     * @throws SQLException Si ocurre un error al interactuar con la base de datos
     */
    List<Contacto> obtenerTodos() throws SQLException;
} 

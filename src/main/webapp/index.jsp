<%@ page import="model.Contacto" %>
<%@ page import="dao.ContactoDAO" %>
<%@ page import="dao.impl.ContactoDaoImpl" %>
<%@ page import="java.util.ArrayList" %>  <%@ page import="java.util.List" %>
<%@ page import="java.util.Optional" %>
<%@ page import="java.sql.SQLException" %>
<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%!
// Ahora solo tenemos las funciones de utilidad que no tocan la BD.
// pad3: ceros a la izquierda
private String pad3(long id) {
    String s = Long.toString(id);
    if (s.length()==1) return "00"+s;
    if (s.length()==2) return "0"+s;
    return s;
}

// escapador básico de HTML
private String esc(String s){
    if (s == null) return "";
    return s.replace("&","&amp;")
            .replace("<","&lt;")
            .replace(">","&gt;")
            .replace("\"","&quot;")
            .replace("'","&#x27;");
}
%>

<!DOCTYPE html>
<html lang="es">
<head>
<meta charset="utf-8">
<title>CRUD MVC JSP Refactorizado</title>
<style>
  body{font-family:system-ui,Arial;margin:24px;max-width:960px}
  a.btn,button.btn{display:inline-block;padding:10px 16px;margin:6px;border:1px solid #ccc;border-radius:6px;text-decoration:none;background:#fff;cursor:pointer}
  a.btn:hover,button.btn:hover{background:#f5f5f5}
  form{display:grid;gap:12px;max-width:480px;margin-top:12px}
  input,button{padding:8px}
  table{border-collapse:collapse;margin-top:12px;width:100%}
  th,td{border:1px solid #ddd;padding:6px;text-align:left}
  th{background:#f0f0f0}
  .msg{padding:10px;margin:10px 0;border-radius:6px}
  .ok{background:#e8f7e9;border:1px solid #a7e1aa}
  .err{background:#fde8e8;border:1px solid #f5b5b5}
</style>
</head>
<body>
<%
  request.setCharacterEncoding("UTF-8");
  String action = request.getParameter("action");
  if (action == null) action = "menu";

  // Aquí es donde aplicamos una forma simple de Inyección de Dependencias
  // El JSP obtiene la instancia del DAO que necesita para operar.
  ContactoDAO contactoDAO = new ContactoDaoImpl();
%>

<% if ("menu".equals(action)) { %>
  <h1>CRUD de Contactos </h1>
  <a class="btn" href="?action=guardar">Guardar Contacto</a>
  <a class="btn" href="?action=consultar">Consultar Contacto</a>
  <a class="btn" href="?action=actualizar">Modificar Contacto</a>
  <a class="btn" href="?action=eliminar">Eliminar Contacto</a>

<% } else if ("guardar".equals(action)) { %>
  <h1>Guardar Contacto</h1>
  <%
    if ("POST".equalsIgnoreCase(request.getMethod())) {
      String n = request.getParameter("nombre");
      String d = request.getParameter("direccion");
      String t = request.getParameter("telefono");
      if (n!=null && !n.isBlank() && d!=null && !d.isBlank() && t!=null && !t.isBlank()) {
        try {
          // Usamos el POJO para encapsular los datos
          Contacto nuevoContacto = new Contacto(null, n.trim(), d.trim(), t.trim());
          // Usamos el DAO para guardar
          Long newId = contactoDAO.guardar(nuevoContacto);
          out.println("<div class='msg ok'>Guardado con ID "+ pad3(newId) +"</div>");
        } catch (SQLException e) {
          out.println("<div class='msg err'>Error: "+ e.getMessage() +"</div>");
        }
      } else {
        out.println("<div class='msg err'>Todos los campos son obligatorios</div>");
      }
    }
  %>
  <form method="post" action="?action=guardar">
    <label>Nombre <input type="text" name="nombre" required></label>
    <label>Dirección <input type="text" name="direccion" required></label>
    <label>Teléfono <input type="text" name="telefono" required></label>
    <button type="submit" class="btn">Guardar</button>
  </form>
  <a class="btn" href="?action=menu">Volver al menú</a>

<% } else if ("consultar".equals(action)) { %>
  <h1>Consultar Contactos</h1>
  <form method="get">
    <input type="hidden" name="action" value="consultar">
    <input type="text" name="q" placeholder="Buscar..."
           value="<%= esc( Optional.ofNullable(request.getParameter("q")).orElse("") ) %>">
    <button type="submit" class="btn">Buscar</button>
  </form>
  <%
    String q = Optional.ofNullable(request.getParameter("q")).orElse("").trim();
    List<Contacto> contactos;
    try {
      // Usamos el DAO para buscar o listar todos
      contactos = q.isEmpty()
        ? contactoDAO.obtenerTodos()
        : contactoDAO.buscar(q);
    } catch (SQLException e) {
      out.println("<div class='msg err'>Error: "+ e.getMessage() +"</div>");
      contactos = new ArrayList<>(); // Para evitar NullPointerException
    }
  %>
  <table>
    <tr><th>ID</th><th>Nombre</th><th>Dirección</th><th>Teléfono</th></tr>
    <% for (Contacto c : contactos) { %>
      <tr>
        <td><%= pad3(c.getId()) %></td>
        <td><%= esc(c.getNombre()) %></td>
        <td><%= esc(c.getDireccion()) %></td>
        <td><%= esc(c.getTelefono()) %></td>
      </tr>
    <% } %>
  </table>
  <a class="btn" href="?action=menu">Volver al menú</a>

<% } else if ("actualizar".equals(action)) { %>
  <h1>Modificar Contacto</h1>
  <%
    if ("POST".equalsIgnoreCase(request.getMethod()) && request.getParameter("__update") != null) {
      long id = 0;
      try { id = Long.parseLong(Optional.ofNullable(request.getParameter("id")).orElse("0")); } catch(Exception ignore){}
      String n = Optional.ofNullable(request.getParameter("nombre")).orElse("").trim();
      String d = Optional.ofNullable(request.getParameter("direccion")).orElse("").trim();
      String t = Optional.ofNullable(request.getParameter("telefono")).orElse("").trim();
      if (id>0 && !n.isEmpty() && !d.isEmpty() && !t.isEmpty()) {
        try {
          // Creamos el POJO con los datos del formulario
          Contacto contactoActualizado = new Contacto(id, n, d, t);
          // Usamos el DAO para actualizar
          boolean actualizado = contactoDAO.actualizar(contactoActualizado);
          if (actualizado) out.println("<div class='msg ok'>Contacto "+ pad3(id) +" actualizado</div>");
          else out.println("<div class='msg err'>No se pudo actualizar</div>");
        } catch (SQLException e) {
          out.println("<div class='msg err'>Error: "+ e.getMessage() +"</div>");
        }
      } else {
        out.println("<div class='msg err'>Datos inválidos</div>");
      }
    }

    Contacto contactoEncontrado = null;
    if (request.getParameter("id") != null) {
      long id = 0; try { id = Long.parseLong(request.getParameter("id")); } catch(Exception ignore){}
      try {
        // Usamos el DAO para buscar
        contactoEncontrado = contactoDAO.obtenerPorId(id);
        if (contactoEncontrado == null) {
          out.println("<div class='msg err'>ID no encontrado</div>");
        }
      } catch (SQLException e) {
        out.println("<div class='msg err'>Error: "+ e.getMessage() +"</div>");
      }
    }
  %>

  <% if (contactoEncontrado != null) { %>
    <form method="post" action="?action=actualizar">
      <input type="hidden" name="__update" value="1">
      <input type="hidden" name="id" value="<%= contactoEncontrado.getId() %>">
      <label>Nombre
        <input type="text" name="nombre" required value="<%= esc(contactoEncontrado.getNombre()) %>">
      </label>
      <label>Dirección
        <input type="text" name="direccion" required value="<%= esc(contactoEncontrado.getDireccion()) %>">
      </label>
      <label>Teléfono
        <input type="text" name="telefono" required value="<%= esc(contactoEncontrado.getTelefono()) %>">
      </label>
      <button type="submit" class="btn">Actualizar</button>
    </form>
  <% } %>

  <form method="get" style="margin-top:16px">
    <input type="hidden" name="action" value="actualizar">
    <label>ID <input type="number" name="id" placeholder="Ej. 1 para 001"></label>
    <button type="submit" class="btn">Buscar</button>
  </form>

  <%
    List<Contacto> todosLosContactos;
    try {
      todosLosContactos = contactoDAO.obtenerTodos();
    } catch (SQLException e) {
      out.println("<div class='msg err'>Error: "+ e.getMessage() +"</div>");
      todosLosContactos = new ArrayList<>();
    }
  %>
  <table>
    <tr><th>ID</th><th>Nombre</th><th>Dirección</th><th>Teléfono</th><th>Acción</th></tr>
    <% for (Contacto c : todosLosContactos) {
         String idStr = pad3(c.getId());
    %>
      <tr>
        <td><%= idStr %></td>
        <td><%= esc(c.getNombre()) %></td>
        <td><%= esc(c.getDireccion()) %></td>
        <td><%= esc(c.getTelefono()) %></td>
        <td><a class="btn" href="?action=actualizar&id=<%= c.getId() %>">Editar</a></td>
      </tr>
    <% } %>
  </table>
  <a class="btn" href="?action=menu">Volver al menú</a>

<% } else if ("eliminar".equals(action)) { %>
  <h1>Eliminar Contacto</h1>
  <%
    if ("POST".equalsIgnoreCase(request.getMethod())) {
      long id = 0;
      try { id = Long.parseLong(Optional.ofNullable(request.getParameter("id")).orElse("0")); } catch(Exception ignore){}
      if (id>0) {
        try {
          // Usamos el DAO para eliminar
          boolean eliminado = contactoDAO.eliminar(id);
          if (eliminado) out.println("<div class='msg ok'>Contacto "+ pad3(id) +" eliminado</div>");
          else out.println("<div class='msg err'>No existe ese ID</div>");
        } catch (SQLException e) {
          out.println("<div class='msg err'>Error: "+ e.getMessage() +"</div>");
        }
      }
    }
    List<Contacto> listaEliminar;
    try {
      listaEliminar = contactoDAO.obtenerTodos();
    } catch (SQLException e) {
      out.println("<div class='msg err'>Error: "+ e.getMessage() +"</div>");
      listaEliminar = new ArrayList<>();
    }
  %>
  <table>
    <tr><th>ID</th><th>Nombre</th><th>Teléfono</th><th>Acción</th></tr>
    <% for (Contacto c : listaEliminar) {
         String idStr = pad3(c.getId());
    %>
      <tr>
        <td><%= idStr %></td>
        <td><%= esc(c.getNombre()) %></td>
        <td><%= esc(c.getTelefono()) %></td>
        <td>
          <form method="post" action="?action=eliminar" style="display:inline"
                onsubmit="return confirm('¿Eliminar <%= idStr %>?');">
            <input type="hidden" name="id" value="<%= c.getId() %>">
            <button type="submit" class="btn">Eliminar</button>
          </form>
        </td>
      </tr>
    <% } %>
  </table>
  <a class="btn" href="?action=menu">Volver al menú</a>

<% } else { %>
  <h1>Acción no reconocida</h1>
  <a class="btn" href="?action=menu">Volver al menú</a>
<% } %>
</body>
</html>

package ec.edu.unl.deportes;

import java.util.*;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.dao.DataAccessException;
import org.springframework.dao.DuplicateKeyException;
import org.springframework.http.ResponseEntity;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.*;

@SpringBootApplication
@RestController
@RequestMapping("/api")
public class App {
    private final JdbcTemplate db;

    public App(JdbcTemplate db) { this.db = db; }

    public static void main(String[] args) { SpringApplication.run(App.class, args); }

    record Inscripcion(int idCarrera, int idCategoria, String cedula,
                       String nombre, String apellidos, String genero) {}

    @GetMapping("/carreras")
    public List<Map<String, Object>> carreras() {
        return db.queryForList("SELECT id_carrera AS id, nombre FROM carrera ORDER BY nombre");
    }

    @GetMapping("/categorias")
    public List<Map<String, Object>> categorias() {
        return db.queryForList("""
            SELECT dc.id_disciplina_categoria AS id,
                   CONCAT(d.nombre, ' - ', dc.categoria_genero) AS nombre
            FROM disciplina_categoria dc JOIN disciplina d USING (id_disciplina)
            ORDER BY nombre""");
    }

    @GetMapping("/nomina")
    public List<Map<String, Object>> nomina() {
        return db.queryForList("SELECT * FROM vw_nomina ORDER BY carrera, disciplina, jugador");
    }

    // Si el trigger rechaza al jugador, @Transactional deshace todo
    @PostMapping("/inscripciones")
    @Transactional
    public Map<String, String> inscribir(@RequestBody Inscripcion x) {
        var ids = db.queryForList("SELECT id_estudiante FROM estudiante WHERE cedula = ?",
                Integer.class, x.cedula());
        int estudiante;
        if (ids.isEmpty()) {
            estudiante = db.queryForObject(
                    "SELECT COALESCE(MAX(id_estudiante),0)+1 FROM estudiante", Integer.class);
            db.update("INSERT INTO estudiante (id_estudiante, cedula, nombre, apellidos, genero) VALUES (?,?,?,?,?)",
                    estudiante, x.cedula(), x.nombre(), x.apellidos(), x.genero());
        } else {
            estudiante = ids.get(0);
        }
        db.update("INSERT IGNORE INTO hoja_inscripcion (id_carrera, id_disciplina_categoria, fecha_inscripcion) VALUES (?,?,CURDATE())",
                x.idCarrera(), x.idCategoria());
        int inscripcion = db.queryForObject(
                "SELECT id_inscripcion FROM hoja_inscripcion WHERE id_carrera=? AND id_disciplina_categoria=?",
                Integer.class, x.idCarrera(), x.idCategoria());
        db.update("INSERT INTO inscripcion_jugador VALUES (?,?)", inscripcion, estudiante);
        return Map.of("mensaje", "Jugador inscrito");
    }

    record Pago(int idCarrera, int idCategoria, double monto) {}

    @PostMapping("/confirmar")
    public ResponseEntity<Map<String, String>> confirmar(@RequestBody Pago x) {
        int n = db.update("UPDATE hoja_inscripcion SET estado='Confirmada', monto_pagado=? "
                + "WHERE id_carrera=? AND id_disciplina_categoria=?",
                x.monto(), x.idCarrera(), x.idCategoria());
        return n == 0
                ? ResponseEntity.badRequest().body(Map.of("mensaje", "Ese equipo no tiene inscripción"))
                : ResponseEntity.ok(Map.of("mensaje", "Inscripción confirmada"));
    }

    @ExceptionHandler(DataAccessException.class)
    public ResponseEntity<Map<String, String>> error(DataAccessException e) {
        String m = e instanceof DuplicateKeyException ? "Ese jugador ya está inscrito"
                : e.getMostSpecificCause().getMessage().replaceFirst("^\\(conn=\\d+\\)\\s*", "");
        return ResponseEntity.badRequest().body(Map.of("mensaje", m));
    }
}

# Riwi Community

## Recursos o tecnologias a emplear
- HTML & CSS
- JavaScript
- PostgreSQL
- Tecnologia para trabajar con formato PDF
- Api o sistema que conecte el perfil del coder a LinkedIn

## Funcionalidades

### Sistema de puntajes
Recibir insignias y puntos por participar en eventos o completar distintos retos.

### Lista retos semanales
Lista la cual los coders podran acceder a distintos retos de programación, resolución de problemas y pequeños proyectos.

### Perfil dinamico
Sección la cual mostrara en tiempo real las habilidades y tecnologias aprendidas por parte del coder, teniendo la capacida de descargar el perfil en formato PDF, a su vez, podiendo compartirse en LinkedIn.

### Grupos sociales (Clanes)
El coder tiene la posibilidad de crear clanes o grupos sociales con otros coders, estos mismos tambien tienen la posibilidad a futuro de participar en hackatones, estos grupos tienen un maximo de 6 integrantes. 

### Hackatones 
Eventos que se realizarán en ciertos periodos de tiempo, creados y organizados por los TL's, en estos mismos los coders podran compertir tanto de forma individual como en equipo (grupos sociales). Las hackatones tendrán una seccion de clasificacion donde se clasifiquen cada grupo o participantes en base a un sistema de puntajes puestos por los TL's. Cada coder tiene la opcion de poder inscribirse y participar en solo una Hackaton.

### Exposicion de los proyectos
Muestra o expone los proyectos mejores calificados tanto por los TL's como por la comunidad, este ultimo sirviendo de manera similar a facebook, likes, comentarios y compartidos.

### Agendamiento de tutorias / Habilidades para la vida
Proporciona una vista que permite agendar citas tanto para tutoria como para el apartado de habilidades para la vida, evitando el uso de formularios.

### Manejo de proyectos
Seccion la cual se encargará de guardar los proyectos que el coder realice, dando la posibilidad de compartirlos para que la comunidad los vea.

### Funcionalidades especiales por roles
- Coder: Puede crear grupos, crear proyectos, participar en eventos, compartir proyectos.
- Tutor: Tiene todas las del coder, pero puede tener un manejo de sus tutorias.
- Team Leader: Todas las del tutor, y pudiendo tener un manejo medio de la plataforma (eliminar proyectos compartidos, cerrar inscripciones de hackatones, abrir inscripciones, crear una hackaton nueva).
- Administrador: Tienen el control absoluto de la plataforma y de los usuarios.

<!-- ## Entidades
- Usuarios
- Roles
- Citas
- Grupos Sociales
- Hackatones
- Tecnologias
- Generos -->

## Entidades del Modelo Relacional

### Usuario
- id_usuario  
- nombre  
- email  
- contraseña  
- foto  
- bio

### Rol
- id_rol  
- nombre  

### AreaTeamLeader
- id_area  
- nombre (Comercio, Desarrollo, Habilidades de vida, etc.)  

### UsuarioRol
- id_usuario (FK)  
- id_rol (FK)  
- id_area (FK, nullable → solo aplica si el rol es TL)  

### Perfil
- id_perfil  
- id_usuario (FK)  
- habilidades  
- tecnologias  
- nivel  

### Insignia
- id_insignia  
- nombre  
- descripcion  
- puntos  

### UsuarioInsignia
- id_usuario (FK)  
- id_insignia (FK)  
- fecha  

### Reto
- id_reto  
- titulo  
- descripcion  
- dificultad  
- categoria  

### RetoUsuario
- id_reto (FK)  
- id_usuario (FK)  
- estado  
- puntaje  

### Grupo (Clan)
- id_grupo  
- nombre  
- descripcion  
- id_creador (FK)  
- fecha_creacion  

### MiembroGrupo
- id_usuario (FK)  
- id_grupo (FK)  
- rol (líder, miembro)  
- fecha_ingreso  

### Hackaton
- id_hackaton  
- nombre  
- descripcion  
- fecha_inicio  
- fecha_fin  
- estado  
- creado_por (FK a Usuario que sea TL)  

### ParticipanteHackaton
- id_hackaton (FK)  
- id_usuario / id_grupo (FK)  
- puntaje  

### Proyecto
- id_proyecto  
- titulo  
- descripcion  
- link_repo  
- fecha  
- id_usuario / id_grupo (FK)  

### ReaccionProyecto
- id_reaccion  
- id_proyecto (FK)  
- id_usuario (FK)  
- tipo (like, comentario, compartir)  
- comentario  
- fecha  

### Evento (Tutoría / Habilidades para la vida)
- id_evento  
- tipo  
- fecha  
- hora  
- id_tutor (FK a Usuario con rol Tutor/TL)  
- id_participante (FK a Usuario)  
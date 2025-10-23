Sistema de Votación Electoral - Smart Contract Solidity
Descripción del Proyecto
Objetivo:
Desarrollar un contrato inteligente en Solidity que gestione un proceso electoral seguro, transparente y auditable de principio a fin. El sistema reproduce el flujo real de una elección: registro, votación y publicación de resultados.

Características Principales
Administrador Electoral: El creador del contrato controla el flujo de la elección.

Ciclo de vida: Tres fases lógicas: Preparación, Votación y Finalizada.

Control de Acceso: Solo el administrador puede añadir candidatos, autorizar votantes, iniciar y finalizar la votación.

Votantes Autorizados: Solo las direcciones aprobadas pueden votar y su voto es único.

Transparencia: Todos pueden consultar candidatos y resultados.

Seguridad: Modificadores previenen acciones indebidas (doble voto, votar fuera de fase, etc).

Eventos: Notifican externamente el avance del proceso y cambios clave.

Diseño y Decisiones
enum FaseElectoral
Mejora el control del ciclo de vida y simplifica el código evitando errores de fase.

struct Candidato y Votante
Facilitan el agrupamiento y gestión de información relevante para cada entidad del sistema.

Modifiers

soloAdministrador: Limita funciones críticas como protección contra acciones no autorizadas.

enFase: Garantiza que cada acción solo se ejecute en la fase correspondiente.

votanteAutorizado: Asegura que solo votantes aprobados emitan voto.

Eventos
Emite logs en blockchain para que cualquier front-end pueda reaccionar ante nuevos candidatos, votos o fases sin “polling”.

Funciones públicas de consulta
Transparencia al permitir verificar en cualquier momento la lista de candidatos, el ganador y las estadísticas básicas del sistema.

Cómo Probar el Contrato
Puedes usar Remix IDE:

1. Desplegar el Contrato
Compila Vota.sol usando Solidity 0.8.x o superior.

Selecciona “Injected Provider - MetaMask” y una cuenta a desplegar.

Deploy.

2. Agregar Candidatos (fase de Preparación)
Usa la función agregarCandidato('Nombre') para registrar candidatos.

3. Autorizar Votantes
Llama a autorizarVotante(direccion) tantas veces como requieras.

4. Iniciar Votación
Llama a iniciarVotacion(). Se bloquea el registro.

5. Emitir Voto
Cambia a una cuenta de votante autorizado.

Llama a votar(ID) (ID corresponde al índice del candidato).

6. Finalizar Elección
Como admin, llama a finalizarEleccion().

7. Consultar Ganador y Resultados
Usa obtenerGanador() o obtenerTodosCandidatos().

Puedes consultar cualquier función “view” para visualizar el estado.

Explicación Línea por Línea
Cada función y variable en el contrato contiene comentarios /// @notice explicativos en el código fuente, pero aquí tienes el resumen de funciones clave:

constructor: Establece al msg.sender como admin, y comienza en la fase de Preparación.

agregarCandidato: Solo admin, solo en Preparación. Agrega nuevo candidato.

autorizarVotante/autorizarMultiplesVotantes: Solo admin, solo en Preparación. Habilita a uno o varios votantes.

iniciarVotacion: Solo admin, solo en Preparación. Cambia a fase de Votación.

votar: Solo votantes autorizados, solo en Votación, solo una vez por votante.

finalizarEleccion: Solo admin, solo en Votación. Determina el ganador y termina la elección.

obtenerGanador, obtenerTodosCandidatos, obtenerEstadisticas, puedeVotar: Lecturas públicas para transparencia y auditoría.

Dirección de Contrato en Sepolia
0x4501bAc7f95Af0f1229ae689F62245DF7EfcC0E
Consulta y verifica aquí:
https://eth-sepolia.blockscout.com/address/0x4501bAc7f95Af0f1229ae689F62245DF7EfcC0E

Ejemplo de Flujo Básico
[Preparación]

Administrador agrega candidato.

Admin autoriza votantes.

[Votación]

Admin llama a iniciarVotacion.

Votantes emiten su voto.

[Finalización]

Admin finaliza la elección.

Se pueden consultar resultados y ganador.

Seguridad
Sin doble voto ni votos desde cuentas no autorizadas.

Acciones críticas con control de acceso y validaciones.

Transparencia garantizada por diseño.

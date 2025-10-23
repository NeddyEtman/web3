// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/// @title Sistema de Votación Electoral Descentralizado
/// @notice Contrato para gestionar un proceso electoral completo y transparente
contract SistemaVotacion {
    
    // ===== ESTRUCTURAS DE DATOS =====
    
    /// @notice Estados posibles del ciclo electoral
    enum FaseElectoral {
        Preparacion,      // Fase inicial: registro de candidatos y votantes
        Votacion,         // Fase activa: los votantes pueden emitir su voto
        Finalizada        // Fase final: elección cerrada, resultados disponibles
    }
    
    /// @notice Estructura que representa a un candidato
    struct Candidato {
        uint256 id;           // Identificador único del candidato
        string nombre;        // Nombre del candidato
        uint256 votos;        // Contador de votos recibidos
        bool existe;          // Verifica si el candidato existe
    }
    
    /// @notice Estructura que representa a un votante
    struct Votante {
        bool autorizado;      // Si está autorizado para votar
        bool yaVoto;          // Si ya emitió su voto
        uint256 candidatoVotado; // ID del candidato por quien votó
    }
    
    // ===== VARIABLES DE ESTADO =====
    
    address public administrador;           // Dirección del administrador electoral
    FaseElectoral public faseActual;        // Fase actual de la elección
    
    mapping(uint256 => Candidato) public candidatos;  // Mapeo de ID a candidato
    mapping(address => Votante) public votantes;      // Mapeo de dirección a votante
    
    uint256 public totalCandidatos;         // Contador de candidatos registrados
    uint256 public totalVotos;              // Contador de votos emitidos
    uint256 public candidatoGanadorId;      // ID del candidato ganador
    
    // ===== EVENTOS =====
    
    /// @notice Se emite cuando se añade un nuevo candidato
    event CandidatoRegistrado(uint256 indexed id, string nombre);
    
    /// @notice Se emite cuando se autoriza a un votante
    event VotanteAutorizado(address indexed votante);
    
    /// @notice Se emite cuando la fase electoral cambia
    event FaseCambiada(FaseElectoral nuevaFase);
    
    /// @notice Se emite cuando se emite un voto
    event VotoEmitido(address indexed votante, uint256 indexed candidatoId);
    
    /// @notice Se emite cuando se finaliza la elección
    event EleccionFinalizada(uint256 indexed ganadorId, string ganadorNombre, uint256 votos);
    
    // ===== MODIFICADORES =====
    
    /// @notice Restringe el acceso solo al administrador
    modifier soloAdministrador() {
        require(msg.sender == administrador, "Solo el administrador puede ejecutar esta funcion");
        _;
    }
    
    /// @notice Verifica que la elección esté en una fase específica
    modifier enFase(FaseElectoral _fase) {
        require(faseActual == _fase, "La eleccion no esta en la fase correcta");
        _;
    }
    
    /// @notice Verifica que el votante esté autorizado
    modifier votanteAutorizado() {
        require(votantes[msg.sender].autorizado, "No estas autorizado para votar");
        _;
    }
    
    // ===== CONSTRUCTOR =====
    
    /// @notice Inicializa el contrato y establece al creador como administrador
    constructor() {
        administrador = msg.sender;
        faseActual = FaseElectoral.Preparacion;
        totalCandidatos = 0;
        totalVotos = 0;
    }
    
    // ===== FUNCIONES DE ADMINISTRACIÓN =====
    
    /// @notice Añade un nuevo candidato a la elección
    /// @param _nombre Nombre del candidato
    function agregarCandidato(string memory _nombre) 
        public 
        soloAdministrador 
        enFase(FaseElectoral.Preparacion) 
    {
        require(bytes(_nombre).length > 0, "El nombre del candidato no puede estar vacio");
        
        totalCandidatos++;
        candidatos[totalCandidatos] = Candidato({
            id: totalCandidatos,
            nombre: _nombre,
            votos: 0,
            existe: true
        });
        
        emit CandidatoRegistrado(totalCandidatos, _nombre);
    }
    
    /// @notice Autoriza a una dirección para votar
    /// @param _votante Dirección del votante a autorizar
    function autorizarVotante(address _votante) 
        public 
        soloAdministrador 
        enFase(FaseElectoral.Preparacion) 
    {
        require(_votante != address(0), "Direccion invalida");
        require(!votantes[_votante].autorizado, "El votante ya esta autorizado");
        
        votantes[_votante].autorizado = true;
        votantes[_votante].yaVoto = false;
        
        emit VotanteAutorizado(_votante);
    }
    
    /// @notice Autoriza múltiples votantes de una vez
    /// @param _votantes Array de direcciones a autorizar
    function autorizarMultiplesVotantes(address[] memory _votantes) 
        public 
        soloAdministrador 
        enFase(FaseElectoral.Preparacion) 
    {
        for (uint256 i = 0; i < _votantes.length; i++) {
            if (_votantes[i] != address(0) && !votantes[_votantes[i]].autorizado) {
                votantes[_votantes[i]].autorizado = true;
                votantes[_votantes[i]].yaVoto = false;
                emit VotanteAutorizado(_votantes[i]);
            }
        }
    }
    
    /// @notice Inicia el período de votación
    function iniciarVotacion() 
        public 
        soloAdministrador 
        enFase(FaseElectoral.Preparacion) 
    {
        require(totalCandidatos > 0, "Debe haber al menos un candidato registrado");
        
        faseActual = FaseElectoral.Votacion;
        emit FaseCambiada(FaseElectoral.Votacion);
    }
    
    /// @notice Finaliza la elección y determina el ganador
    function finalizarEleccion() 
        public 
        soloAdministrador 
        enFase(FaseElectoral.Votacion) 
    {
        faseActual = FaseElectoral.Finalizada;
        
        // Determinar el ganador
        uint256 maxVotos = 0;
        uint256 ganadorId = 0;
        
        for (uint256 i = 1; i <= totalCandidatos; i++) {
            if (candidatos[i].votos > maxVotos) {
                maxVotos = candidatos[i].votos;
                ganadorId = i;
            }
        }
        
        candidatoGanadorId = ganadorId;
        
        emit FaseCambiada(FaseElectoral.Finalizada);
        
        if (ganadorId > 0) {
            emit EleccionFinalizada(
                ganadorId, 
                candidatos[ganadorId].nombre, 
                candidatos[ganadorId].votos
            );
        }
    }
    
    // ===== FUNCIONES DE VOTACIÓN =====
    
    /// @notice Permite a un votante autorizado emitir su voto
    /// @param _candidatoId ID del candidato por quien se vota
    function votar(uint256 _candidatoId) 
        public 
        votanteAutorizado 
        enFase(FaseElectoral.Votacion) 
    {
        require(!votantes[msg.sender].yaVoto, "Ya has emitido tu voto");
        require(_candidatoId > 0 && _candidatoId <= totalCandidatos, "Candidato no existe");
        require(candidatos[_candidatoId].existe, "Candidato invalido");
        
        // Registrar el voto
        votantes[msg.sender].yaVoto = true;
        votantes[msg.sender].candidatoVotado = _candidatoId;
        
        // Incrementar contador de votos
        candidatos[_candidatoId].votos++;
        totalVotos++;
        
        emit VotoEmitido(msg.sender, _candidatoId);
    }
    
    // ===== FUNCIONES DE CONSULTA PÚBLICA =====
    
    /// @notice Obtiene la información de un candidato
    /// @param _candidatoId ID del candidato
    /// @return nombre Nombre del candidato
    /// @return votos Número de votos recibidos
    function obtenerCandidato(uint256 _candidatoId) 
        public 
        view 
        returns (string memory nombre, uint256 votos) 
    {
        require(_candidatoId > 0 && _candidatoId <= totalCandidatos, "Candidato no existe");
        require(candidatos[_candidatoId].existe, "Candidato invalido");
        
        Candidato memory candidato = candidatos[_candidatoId];
        return (candidato.nombre, candidato.votos);
    }
    
    /// @notice Obtiene la lista completa de candidatos con sus votos
    /// @return Una lista de todos los candidatos
    function obtenerTodosCandidatos() 
        public 
        view 
        returns (Candidato[] memory) 
    {
        Candidato[] memory listaCandidatos = new Candidato[](totalCandidatos);
        
        for (uint256 i = 1; i <= totalCandidatos; i++) {
            listaCandidatos[i - 1] = candidatos[i];
        }
        
        return listaCandidatos;
    }
    
    /// @notice Obtiene el ganador de la elección
    /// @return ganadorId ID del ganador
    /// @return ganadorNombre Nombre del ganador
    /// @return ganadorVotos Número de votos del ganador
    function obtenerGanador() 
        public 
        view 
        enFase(FaseElectoral.Finalizada) 
        returns (uint256 ganadorId, string memory ganadorNombre, uint256 ganadorVotos) 
    {
        require(candidatoGanadorId > 0, "No hay ganador determinado");
        
        Candidato memory ganador = candidatos[candidatoGanadorId];
        return (ganador.id, ganador.nombre, ganador.votos);
    }
    
    /// @notice Verifica si una dirección puede votar
    /// @param _votante Dirección a verificar
    /// @return Verdadero si puede votar, falso en caso contrario
    function puedeVotar(address _votante) 
        public 
        view 
        returns (bool) 
    {
        return votantes[_votante].autorizado && 
               !votantes[_votante].yaVoto && 
               faseActual == FaseElectoral.Votacion;
    }
    
    /// @notice Obtiene estadísticas generales de la elección
    /// @return Fase actual, total de candidatos, total de votos
    function obtenerEstadisticas() 
        public 
        view 
        returns (FaseElectoral, uint256, uint256) 
    {
        return (faseActual, totalCandidatos, totalVotos);
    }
}

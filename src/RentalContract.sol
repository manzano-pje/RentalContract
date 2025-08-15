// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

/**
 * @title RentalContract
 * @dev Smart contract para gerenciamento de locação de imóveis
 * @author Paulo Manzano
 */
contract RentalContract {

    ////////// Estruturas de dados //////////

    // Propriedade //
    struct Property {
        uint256 id;             // id imóvel
        string title;           // título do imóvel
        string description;     // descrição
        string imageUrl;         // url foto imóvel
        uint256 dailyRate;      // Valor por dia em wei
        address owner;          // proprietário
        uint256 availableDays;  // dias disponíveis
        uint256 createdAt;      // data de cadastro
        bool isAvailable;       // dispoibilidade
    }

    // Locação 
    struct Rental {
        uint256 propertyId;     // id propriedade
        address tenant;         // endereço locador
        uint256 startDate;      // data início locação
        uint256 rentalDays;     // data final locação
        uint256 totalAmount;    // valor da locação
        bool isActive;          // disponibilidade
    }

    ////////// Variáveis de estado //////////
    
    uint256 private propertyCounter;             // contador de proprieddes cadastradas
    uint256 private rentalCounter;               // contados de propriedades locadas
    uint256 public constant platformFeePercentage = 2;   // 2% de comissão da plataforma
    uint256 public plataformEarnings;           // saldo da plataforma
    address public platformOwner;               // endereço do proprietário da plataforma
    

    ////////// Mapeamentos //////////
    
    mapping(uint256 => Property) public properties;         // mapeamento de propriedades por id
    mapping(uint256 => Rental) public rentals;              // mapeamento de locação por id
    mapping(address => bool) public registeredUsers;        // mapeamento booleano se usuário está registrado
    mapping(address => uint256[]) public ownerProprieties;  // propriedades do locador
    
    ////////// Eventos //////////

    event UserRegistered(address indexed user);     // mensagem quando usuário for registrado
    event PropertyRegistered(uint256 indexed propertyId, address indexed owner, string title, uint256 dailyRate); // mensagem quando propriedade for cadastrada
    event PropertyRented(uint256 indexed propertyId, uint256 indexed rentalId,  address indexed tenant); // mensagem quando propriedade for locada 
    event RentalCompleted(uint256 indexed rentalId, uint256 indexed propertyId); // mensagem quando locação for finalizada
    event PlatformFeeWithdrawn(address indexed platformOwner, uint256 amount);   // mensagem quando plataforma retirar comissão
    
    ////////// Modificadores //////////

    modifier onlyRegisteredUser() {
        require(registeredUsers[msg.sender], "Usuario nao registrado");
        _;
    }
    
    modifier onlyPropertyOwner(uint256 _propertyId) {
        require(properties[_propertyId].owner == msg.sender, "Apenas o proprietario pode executar esta acao");
        _;
    }
    
    modifier propertyExists(uint256 _propertyId) {
            require(_propertyId > 0 &&
            _propertyId <= propertyCounter, 
            "Imovel nao existe");
        _;
    }
    
    modifier propertyAvailable(uint256 _propertyId) {
        require(properties[_propertyId].isAvailable, "Imovel nao esta disponivel");
        _;
    }
    
    modifier onlyPlatformOwner() {
        require(msg.sender == platformOwner, "Apenas o dono da plataforma pode executar esta acao");
        _;
    }
    
    ////////// Construtor //////////

    constructor() {
        platformOwner = msg.sender;
        registeredUsers[msg.sender] = true;
    }
    

    /**
     * @dev Registra um novo usuário na plataforma
     */
    function registerUser() external {
        require(!registeredUsers[msg.sender], "Usuario ja registrado");
        registeredUsers[msg.sender] = true;
        emit UserRegistered(msg.sender);
    }
    
    
    /**
     * @dev Registra um novo imóvel para locação
     * @param _title Título do imóvel
     * @param _description Descrição do imóvel
     * @param _imageUrl Endereço da imagem
     * @param _dailyRate Valor diário em wei
     * @param _availableDays Número de dias disponíveis para locação
     */
    function registerProperty(
        string memory _title,
        string memory _description,
        string memory _imageUrl,
        uint256 _dailyRate,
        uint256 _availableDays
    ) external onlyRegisteredUser returns(uint256) {
        require(_dailyRate > 0, "Valor diario deve ser maior que zero");
        require(_availableDays > 0, "Dias disponiveis deve ser maior que zero");
        
        propertyCounter ++;
        uint256 newPropertyId = propertyCounter;
        
        properties[propertyCounter] = Property({
            id: newPropertyId,
            owner: msg.sender,
            title: _title,
            description: _description,
            imageUrl: _imageUrl,
            dailyRate: _dailyRate,            
            availableDays: _availableDays,
            createdAt: block.timestamp,
            isAvailable: true
        });
        
        ownerProprieties[msg.sender].push(newPropertyId);
        rentalCounter = newPropertyId;

        emit PropertyRegistered(newPropertyId, msg.sender, _title, _dailyRate);
        return newPropertyId;
    }
    
    /**
     * @dev Aluga um imóvel
     * @param _propertyId ID do imóvel
     * @param _days Número de dias para locação
     */
    function rentProperty(uint256 _propertyId, uint256 _days) 
        external 
        payable 
        onlyRegisteredUser 
        propertyExists(_propertyId) 
        propertyAvailable(_propertyId) 
    {
        Property storage property = properties[_propertyId];
        
        // Verificações
        
        require(msg.sender != property.owner, "Proprietario nao pode alugar seu proprio imovel");
        require(_days > 0 && _days <= property.availableDays, "Periodo de locacao invalido");
       

    // Transações financeiras
        uint256 totalCost = property.dailyRate * _days;
        uint256 platformFee = (totalCost * platformFeePercentage) / 100;
        uint256 ownerAmount = totalCost - platformFee;
        
        require(msg.value >= totalCost, "Valor insuficiente para locacao");

    // Criar locação
        rentalCounter++;
        rentals[rentalCounter] = Rental({
            propertyId: _propertyId,
            tenant: msg.sender,
            startDate: block.timestamp,
            rentalDays: _days,
            totalAmount: totalCost,
            isActive: true
        });
                   
        plataformEarnings += platformFee;
        property.isAvailable = false;
        property.availableDays = 0; // Atualizar dias disponíveis

    // Transferir para o proprietário        
        payable(property.owner).transfer(ownerAmount);
        
    // Reembolsar excesso se houver
        if (msg.value > totalCost) {
            payable(msg.sender).transfer(msg.value - totalCost);
        }
        
        emit PropertyRented(_propertyId, rentalCounter,  msg.sender);
    }
    
    /**
     * @dev Finaliza uma locação (pode ser chamado pelo proprietário ou locatário)
     * @param _propertyId ID da locação
     */
    function completeRental(uint256 _propertyId) external returns(uint256){
        Rental storage rental = rentals[_propertyId];
        require(rental.isActive, "Locacao nao esta ativa");
        require(
            msg.sender == rental.tenant || 
            msg.sender == properties[rental.propertyId].owner,
            "Apenas locatario ou proprietario podem finalizar a locacao"
        );
        
        rental.isActive = false;
        
        // Atualizar disponibilidade do imóvel
        Property storage property = properties[rental.propertyId];
        property.isAvailable = true;
        property.availableDays = 30; // Restaurar dias disponíveis (pode ser configurável)
        
        emit RentalCompleted(_propertyId, rental.propertyId);
        return _propertyId;
    }
    
    /**
     * @dev Permite ao proprietário atualizar a disponibilidade do imóvel
     * @param _propertyId ID do imóvel
     * @param _availableDays Novos dias disponíveis
     */
    function updatePropertyAvailability(uint256 _propertyId, uint256 _availableDays, bool _isAvailable) 
        external 
        onlyPropertyOwner(_propertyId) 
        propertyExists(_propertyId) 
        returns(uint256)
    {
        require(_availableDays >= 0, "Dias disponiveis invalido");
        
        Property storage property = properties[_propertyId];
        property.availableDays = _availableDays;
        property.isAvailable = _isAvailable;

        return _propertyId;
    }
        
    /**
     * @dev Permite ao dono da plataforma sacar as comissões
     */
    function withdrawPlatformFees() external onlyPlatformOwner {
        uint256 balance = address(this).balance;
        require(balance > 0, "Nenhuma comissao disponivel para saque");
        
        payable(platformOwner).transfer(balance);
        emit PlatformFeeWithdrawn(platformOwner, balance);
    }
    
    /**
     * @dev Retorna informações de um imóvel
     * @param _propertyId ID do imóvel
     */
    function getProperty(uint256 _propertyId) 
        external 
        view 
        propertyExists(_propertyId)
        returns (
            uint256 id,
            string memory title,
            string memory description,
            string memory imageUrl,
            uint256 dailyRate,
            address owner,
            uint256 availableDays,
            uint256 createdAt,
            bool isAvailable
        ) 
    {
        Property storage property = properties[_propertyId];
              
        return (
            property.id,
            property.title,
            property.description,
            property.imageUrl,
            property.dailyRate,
            property.owner,
            property.availableDays,
            property.createdAt,
            property.isAvailable
        );
    }
    
    /**
     * @dev Retorna informações de uma locação
     * @param _rentalId ID da locação
     */
    function getRental(uint256 _rentalId) 
        external 
        view 
        returns (
            uint256 propertyId,
            address tenant,
            uint256 startDate,
            uint256 endDate,
            uint256 totalAmount,
            bool isActive
        ) 
    {
        Rental storage rental = rentals[_rentalId];
        require(rental.propertyId != 0, "Locacao nao existe");
        
        return (
            rental.propertyId,
            rental.tenant,
            rental.startDate,
            rental.startDate + (rental.rentalDays * 1 days),
            rental.totalAmount,
            rental.isActive
        );
    }
    
    /**
     * @dev Verifica se um usuário está registrado
     * @param _user Endereço do usuário
     */
    function isUserRegistered(address _user) external view returns (bool) {
        return registeredUsers[_user];
    }
    
    /**
     * @dev Remove um imóvel (apenas o proprietário pode remover)
     * @param _propertyId ID do imóvel
     */
    function removeProperty(uint256 _propertyId) 
        external 
        onlyPropertyOwner(_propertyId) 
        propertyExists(_propertyId) 
    {
        require(properties[_propertyId].isAvailable, "Nao e possivel remover imovel alugado");
        delete properties[_propertyId];
    }
    
    /**
     * @dev Retorna o saldo da plataforma
     */
    function getPlatformBalance() external view returns (uint256) {
        return address(this).balance;
    }
    
    /**
     * @dev Retorna todos os imóveis disponíveis
     */
    function getAvailableProperties() external view returns (uint256[] memory) {
        uint256[] memory available = new uint256[](propertyCounter);
        uint256 count = 0;
        
        for (uint256 i = 1; i <= propertyCounter; i++) {
            if (properties[i].isAvailable) {
                available[count] = i;
                count++;
            }
        }
        
        // Redimensionar array para o tamanho correto
        uint256[] memory result = new uint256[](count);
        for (uint256 i = 0; i < count; i++) {
            result[i] = available[i];
        }
        
        return result;
    }
    
    /**
     * @dev Calcula o custo de uma locação
     * @param _propertyId ID do imóvel
     * @param _days Número de dias
     */
    function calculateRentalCost(uint256 _propertyId, uint256 _days) 
        external 
        view 
        propertyExists(_propertyId) 
        returns (uint256) 
    {
        return properties[_propertyId].dailyRate * _days;
    }
    
    /**
     * @dev Retorna as locações ativas de um usuário
     * @param _user Endereço do usuário
     */
    function getUserActiveRentals(address _user) external view returns (uint256[] memory) {
        uint256[] memory active = new uint256[](rentalCounter);
        uint256 count = 0;
        
        for (uint256 i = 1; i <= rentalCounter; i++) {
            if (rentals[i].tenant == _user && rentals[i].isActive) {
                active[count] = i;
                count++;
            }
        }
        
        // Redimensionar array para o tamanho correto
        uint256[] memory result = new uint256[](count);
        for (uint256 i = 0; i < count; i++) {
            result[i] = active[i];
        }
        
        return result;
    }
    
    /**
     * @dev Retorna estatísticas da plataforma
     */
    function getPlatformStats() external view returns (
        uint256 totalProperties,
        uint256 totalRentals,
        uint256 totalUsers,
        uint256 platformBalance
    ) {
        // Simplificado - na prática seria melhor ter um contador de usuários
        // Por enquanto, retornamos apenas as propriedades como estimativa
        return (
            propertyCounter,
            rentalCounter,
            propertyCounter, // Estimativa simplificada
            address(this).balance
        );
    }
}


